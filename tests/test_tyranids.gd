extends SceneTree

const Profiles = preload("res://scripts/edition_11/current_reference_tyranids_profiles.gd")
const Rules = preload("res://scripts/edition_11/tyranids_rules.gd")
const Equipment = preload("res://scripts/edition_11/tyranids_saved_equipment.gd")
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
	check(Profiles.SOURCE_BOOK_ID == "000000020" and Profiles.SNAPSHOT_ID == "20261031T053336Z", "Provenance records Tyranids 000000020")
	check(Profiles.SOURCE_FILE_SHA256.size() == 22, "All 22 Tyranids CSV SHA-256 hashes recorded")
	var cat := Profiles.catalog()
	check(cat.size() == 50, "All 50 Tyranids self-faction standard datasheets present (got %d)" % cat.size())
	var dets := DetachmentCatalog.all_for_faction("Tyranids")
	var sup := DetachmentCatalog.supported_for_faction("Tyranids")
	check(dets.size() == 10 and sup.size() == 1 and str(sup[0].id) == "invasion-fleet", "All 10 non-BA Tyranids detachments registered")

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
		check(bool(unit.get("tyranids_saved_equipment_locked", false)), "Equipment.prepare locks %s" % slug)

	var tfex_loadout := {"tyr_primary": "rupture-cannon"}
	check(SavedEquipment.points_for_loadout(Equipment.TYRANNOFEX, tfex_loadout, 1) == 20, "Tyrannofex rupture-cannon adds +20 wargear pts")
	var term_models := int(cat["termagants"].models)
	var selection := {
		"schema_version": 2,
		"faction": "Tyranids",
		"category": "incursion",
		"points_limit": 1000,
		"entries": [
			{"definition_id": Equipment.HIVE_TYRANT, "models": 1, "copies": 1, "enhancement_id": "adaptive-biology"},
			{"definition_id": Equipment.TERMAGANTS, "models": term_models, "copies": 1},
			{"definition_id": Equipment.TYRANNOFEX, "models": 1, "copies": 1, "saved_model_loadouts": [tfex_loadout]},
		],
	}
	var leg := ArmyLegality.evaluate_selection(selection, {"detachment_id": "invasion-fleet"})
	check(bool(leg.get("valid", false)), "Tyranids roster passes ArmyLegality: " + str(leg.get("errors", [])))
	check((Equipment.PREFIX + "tyrant-guard") in LeaderCatalog.ATTACHMENTS.get(Equipment.HIVE_TYRANT, []), "Hive Tyrant leads Tyrant Guard")

	var state := PreparedTraining.initial_state(
		{"combat_doctrines": true, "unit_abilities": true, "tyranids_detachment": "invasion-fleet"},
		{1: selection, 2: selection}
	)
	check(not state.has("error") and Rules.enabled(state), "PreparedTraining enables Tyranids rules")
	if not state.has("error"):
		var ht_id := -1
		var term_id := -1
		var p2_inf_id := -1
		for m_id: int in state.units:
			var u: Dictionary = state.units[m_id]
			if int(u.owner) == 1:
				if str(u.definition_id).ends_with(":hive-tyrant"): ht_id = m_id
				elif str(u.definition_id).ends_with(":termagants") and term_id < 0: term_id = m_id
			elif int(u.owner) == 2 and str(u.definition_id).ends_with(":termagants") and p2_inf_id < 0:
				p2_inf_id = m_id
		var term_sq := int(state.units[term_id].squad)
		var p2_sq := int(state.units[p2_inf_id].squad)
		state.units[ht_id].position = Vector2(20.0, 20.0)
		state.units[term_id].position = Vector2(23.0, 20.0)
		check(Rules.in_synapse_range(state, term_sq), "Termagants within 6\" of Hive Tyrant are in Synapse range")
		check(int(FactionRegistry.hook_feels_no_pain_for_unit(state, state.units[ht_id])[0].target) == 5, "Adaptive Biology grants 5+ FNP")
		state.units[ht_id].wounds = int(state.units[ht_id].max_wounds) - 1
		check(int(FactionRegistry.hook_feels_no_pain_for_unit(state, state.units[ht_id])[0].target) == 4, "Damaged Adaptive Biology upgrades to 4+ FNP")
		check(bool(Rules.use_shadow_in_the_warp(state, 1).get("ok", false)), "Shadow in the Warp activates once")
		check(not bool(Rules.use_shadow_in_the_warp(state, 1).get("ok", false)), "Shadow in the Warp cannot repeat")
		check(bool(Rules.select_hyper_adaptation(state, 1, "swarming-instincts").get("ok", false)), "Swarming Instincts selected")
		var prof := {"strength": 3, "keywords": {}}
		FactionRegistry.hook_apply_weapon_bonuses(state, term_sq, term_id, p2_sq, true, prof)
		check(int(prof.strength) == 4 and int(prof.keywords.get("sustained-hits", 0)) == 1, "Synapse +1S melee & Swarming Instincts Sustained Hits 1 vs Infantry")

	print("Tyranids checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)
