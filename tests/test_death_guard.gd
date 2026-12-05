extends SceneTree

const Profiles = preload("res://scripts/edition_11/current_reference_death_guard_profiles.gd")
const Rules = preload("res://scripts/edition_11/death_guard_rules.gd")
const Equipment = preload("res://scripts/edition_11/death_guard_saved_equipment.gd")
const SavedEquipment = preload("res://scripts/edition_11/saved_equipment_profiles.gd")
const ArmyLegality = preload("res://scripts/edition_11/army_legality.gd")
const DetachmentCatalog = preload("res://scripts/edition_11/detachment_catalog.gd")
const FactionRegistry = preload("res://scripts/edition_11/faction_registry.gd")
const LeaderCatalog = preload("res://scripts/edition_11/leader_catalog.gd")
const PreparedTraining = preload("res://scripts/edition_11/prepared_training.gd")

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	check(Profiles.SOURCE_BOOK_ID == "000000014" and Profiles.SNAPSHOT_ID == "20261031T053336Z", "Provenance records Death Guard 000000014")
	check(Profiles.SOURCE_FILE_SHA256.size() == 22, "All 22 Death Guard CSV SHA-256 hashes recorded")
	var cat := Profiles.catalog()
	check(cat.size() == 36, "All 36 DG self-faction standard datasheets present (got %d)" % cat.size())
	var dets := DetachmentCatalog.all_for_faction("Death Guard")
	var sup := DetachmentCatalog.supported_for_faction("Death Guard")
	check(dets.size() == 9 and sup.size() == 1 and str(sup[0].id) == "virulent-vectorium", "All 9 non-BA Death Guard detachments registered")

	for def_id: String in Equipment.ALL_SUPPORTED:
		var slug: String = def_id.get_slice(":", 3)
		var rec: Dictionary = cat[slug]
		var models := int(rec.models)
		var loadout: Variant = Equipment.defaults(def_id)
		if Equipment.is_model_scoped(def_id):
			var arr: Array = []
			for idx: int in range(models):
				arr.append(Equipment.defaults_for_model(def_id, models, idx))
			loadout = arr
		check(SavedEquipment.valid_saved_loadout(def_id, loadout, models), "SavedEquipment defaults valid for %s" % slug)
		var unit := {"position": Vector2.ZERO, "definition_id": def_id, "stats": rec.stats, "keywords": rec.keywords}
		var first_eq: Dictionary = loadout[0] if loadout is Array else loadout
		Equipment.prepare(unit, def_id, first_eq, models, 0)
		check(bool(unit.get("death_guard_saved_equipment_locked", false)), "Equipment.prepare locks %s" % slug)

	var pm_models := int(cat["plague-marines"].models)
	var selection := {
		"schema_version": 2,
		"faction": "Death Guard",
		"category": "incursion",
		"points_limit": 1000,
		"entries": [
			{"definition_id": Equipment.PREFIX + "lord-of-virulence", "models": 1, "copies": 1, "enhancement_id": "revolting-regeneration"},
			{"definition_id": Equipment.PREFIX + "deathshroud-terminators", "models": int(cat["deathshroud-terminators"].models), "copies": 1},
			{"definition_id": Equipment.PREFIX + "plague-marines", "models": pm_models, "copies": 1},
		],
	}
	var leg := ArmyLegality.evaluate_selection(selection, {"detachment_id": "virulent-vectorium"})
	check(bool(leg.get("valid", false)), "Death Guard roster passes ArmyLegality: " + str(leg.get("errors", [])))
	check((Equipment.PREFIX + "deathshroud-terminators") in LeaderCatalog.ATTACHMENTS.get(Equipment.PREFIX + "lord-of-virulence", []), "Lord of Virulence leads Deathshroud Terminators")

	var state := PreparedTraining.initial_state(
		{"combat_doctrines": true, "unit_abilities": true, "death_guard_detachment": "virulent-vectorium"},
		{1: selection, 2: selection}
	)
	check(not state.has("error") and Rules.enabled(state), "PreparedTraining enables Death Guard rules")
	if not state.has("error"):
		var p1_u := -1
		var p2_u := -1
		var lov: Dictionary = {}
		for m_id: int in state.units:
			var u: Dictionary = state.units[m_id]
			if int(u.owner) == 1 and str(u.definition_id).ends_with(":lord-of-virulence"):
				lov = u
				p1_u = m_id
			elif int(u.owner) == 2 and p2_u < 0:
				p2_u = m_id
		check(not FactionRegistry.hook_feels_no_pain_for_unit(state, lov).is_empty(), "Revolting Regeneration grants 5+ FNP via FactionRegistry")
		state.units[p1_u].position = Vector2(20.0, 20.0)
		state.units[p2_u].position = Vector2(22.0, 20.0)
		check(bool(Rules.select_plague(state, 1, "scabrous-soulrot").get("ok", false)), "Scabrous Soulrot Plague selected")
		check(FactionRegistry.hook_move_penalty(state, int(state.units[p2_u].squad)) == 1.0, "Contagion Range Afflicted enemy suffers -1 Move")

	print("Death Guard checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)
