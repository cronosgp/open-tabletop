extends SceneTree

const Profiles = preload("res://scripts/edition_11/current_reference_world_eaters_profiles.gd")
const Rules = preload("res://scripts/edition_11/world_eaters_rules.gd")
const Equipment = preload("res://scripts/edition_11/world_eaters_saved_equipment.gd")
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
	check(Profiles.SOURCE_BOOK_ID == "000000210" and Profiles.SNAPSHOT_ID == "20261031T053336Z", "Provenance records World Eaters 000000210")
	check(Profiles.SOURCE_FILE_SHA256.size() == 22, "All 22 World Eaters CSV SHA-256 hashes recorded")
	var cat := Profiles.catalog()
	check(cat.size() == 30, "All 30 WE self-faction standard datasheets present (got %d)" % cat.size())
	var dets := DetachmentCatalog.all_for_faction("World Eaters")
	var sup := DetachmentCatalog.supported_for_faction("World Eaters")
	check(dets.size() == 8 and sup.size() == 1 and str(sup[0].id) == "berzerker-warband", "All 8 non-BA World Eaters detachments registered")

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
		check(bool(unit.get("world_eaters_saved_equipment_locked", false)), "Equipment.prepare locks %s" % slug)

	check(Equipment.points(Equipment.FORGEFIEND, {Equipment.F_PRIMARY: "ectoplasma-cannon", Equipment.F_SECONDARY: "ectoplasma-cannon"}, 1) == 15, "WE Forgefiend dual+head Ectoplasma adds 15 pts")
	check(Equipment.points(Equipment.DEFILER, {Equipment.F_PRIMARY: "hades-battle-cannon", Equipment.F_SECONDARY: "excruciator-cannon", Equipment.F_TERTIARY: "hades-lascannon", Equipment.F_EXTRA: "heavy-reaper-autocannon"}, 1) == 30, "WE Defiler lascannon+autocannon adds 30 pts")

	var selection := {
		"schema_version": 2,
		"faction": "World Eaters",
		"category": "incursion",
		"points_limit": 1000,
		"entries": [
			{"definition_id": Equipment.PREFIX + "master-of-executions", "models": 1, "copies": 1, "enhancement_id": "berzerker-glaive"},
			{"definition_id": Equipment.PREFIX + "khorne-berzerkers", "models": 10, "copies": 1},
		],
	}
	var leg := ArmyLegality.evaluate_selection(selection, {"detachment_id": "berzerker-warband"})
	check(bool(leg.get("valid", false)), "World Eaters roster passes ArmyLegality: " + str(leg.get("errors", [])))
	check((Equipment.PREFIX + "khorne-berzerkers") in LeaderCatalog.ATTACHMENTS.get(Equipment.PREFIX + "master-of-executions", []), "Master of Executions leads Khorne Berzerkers")

	var state := PreparedTraining.initial_state(
		{"combat_doctrines": true, "unit_abilities": true, "world_eaters_detachment": "berzerker-warband"},
		{1: selection, 2: selection}
	)
	check(not state.has("error") and Rules.enabled(state), "PreparedTraining enables World Eaters rules")
	if not state.has("error"):
		var res := Rules.activate_blessings(state, 1, ["unbridled-bloodlust", "martial-excellence"])
		check(bool(res.get("ok", false)), "Blessings of Khorne activates 2 blessings")
		var moe_id := -1
		var moe_sq := -1
		for m_id: int in state.units:
			if int(state.units[m_id].owner) == 1 and str(state.units[m_id].definition_id).ends_with(":master-of-executions"):
				moe_id = m_id
				moe_sq = int(state.units[m_id].squad)
				break
		check(FactionRegistry.hook_charge_modifier(state, moe_sq) == 1, "Unbridled Bloodlust grants +1 Charge")
		check(FactionRegistry.hook_melee_attack_bonus(state, moe_id, {}) == 2, "Relentless Rage + Berzerker Glaive grant +2 melee attacks")

	print("World Eaters checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)
