extends SceneTree

const Profiles = preload("res://scripts/edition_11/current_reference_thousand_sons_profiles.gd")
const Rules = preload("res://scripts/edition_11/thousand_sons_rules.gd")
const Equipment = preload("res://scripts/edition_11/thousand_sons_saved_equipment.gd")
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
	check(Profiles.SOURCE_BOOK_ID == "000000027" and Profiles.SNAPSHOT_ID == "20261031T053336Z", "Provenance records Thousand Sons 000000027")
	check(Profiles.SOURCE_FILE_SHA256.size() == 22, "All 22 Thousand Sons CSV SHA-256 hashes recorded")
	var cat := Profiles.catalog()
	check(cat.size() == 34, "All 34 TS self-faction standard datasheets present (got %d)" % cat.size())
	var dets := DetachmentCatalog.all_for_faction("Thousand Sons")
	var sup := DetachmentCatalog.supported_for_faction("Thousand Sons")
	check(dets.size() == 9 and sup.size() == 1 and str(sup[0].id) == "grand-coven", "All 9 non-BA Thousand Sons detachments registered")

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
		check(bool(unit.get("thousand_sons_saved_equipment_locked", false)), "Equipment.prepare locks %s" % slug)

	check(Rules.enhancement_allowed_for_unit("incandaeum", Equipment.EXALTED_SORCERER, ["THOUSAND SONS", "CHARACTER"]), "Exalted Sorcerer eligible for Incandaeum")
	check(not Rules.enhancement_allowed_for_unit("incandaeum", Equipment.SORCERER, ["THOUSAND SONS", "CHARACTER"]), "Regular Sorcerer ineligible for Incandaeum")

	var rubric_models := int(cat["rubric-marines"].models)
	var selection := {
		"schema_version": 2,
		"faction": "Thousand Sons",
		"category": "incursion",
		"points_limit": 1000,
		"entries": [
			{"definition_id": Equipment.PREFIX + "exalted-sorcerer", "models": 1, "copies": 1, "enhancement_id": "eldritch-vortex-of-etaph"},
			{"definition_id": Equipment.PREFIX + "rubric-marines", "models": rubric_models, "copies": 1},
		],
	}
	var leg := ArmyLegality.evaluate_selection(selection, {"detachment_id": "grand-coven"})
	check(bool(leg.get("valid", false)), "Thousand Sons roster passes ArmyLegality: " + str(leg.get("errors", [])))
	check((Equipment.PREFIX + "rubric-marines") in LeaderCatalog.ATTACHMENTS.get(Equipment.PREFIX + "exalted-sorcerer", []), "Exalted Sorcerer leads Rubric Marines")

	var state := PreparedTraining.initial_state(
		{"combat_doctrines": true, "unit_abilities": true, "thousand_sons_detachment": "grand-coven"},
		{1: selection, 2: selection}
	)
	check(not state.has("error") and Rules.enabled(state), "PreparedTraining enables Thousand Sons rules")
	if not state.has("error"):
		check(bool(Rules.select_kindred_sorcery(state, 1, "imbued-manifestation").get("ok", false)), "Kindred Sorcery activates Imbued Manifestation")
		check(not bool(Rules.select_kindred_sorcery(state, 1, "imbued-manifestation").get("ok", false)), "Kindred Sorcery cannot repeat the same doctrine")
		var ts_sq := -1
		var opp_sq := -1
		for sq: int in state.squads:
			if int(state.squads[sq].owner) == 1 and ts_sq < 0: ts_sq = sq
			elif int(state.squads[sq].owner) == 2 and opp_sq < 0: opp_sq = sq
		check(bool(Rules.apply_ritual_effect(state, 1, "destinys-ruin", opp_sq, 10).get("manifested", false)), "Destiny's Ruin manifests on 10+")
		check(FactionRegistry.hook_hit_reroll(state, ts_sq, 0, opp_sq, false, {}) == "all", "Enhanced Destiny's Ruin grants full Hit rerolls via FactionRegistry")

	print("Thousand Sons checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)
