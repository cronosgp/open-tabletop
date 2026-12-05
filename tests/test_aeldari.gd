extends SceneTree

const Profiles = preload("res://scripts/edition_11/current_reference_aeldari_profiles.gd")
const Rules = preload("res://scripts/edition_11/aeldari_rules.gd")
const Equipment = preload("res://scripts/edition_11/aeldari_saved_equipment.gd")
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
	check(Profiles.SOURCE_BOOK_ID == "000000186" and Profiles.SNAPSHOT_ID == "20261031T053336Z", "Provenance records Aeldari 000000186")
	check(Profiles.SOURCE_FILE_SHA256.size() == 22, "All 22 Aeldari CSV SHA-256 hashes recorded")
	var cat := Profiles.catalog()
	check(cat.size() == 74, "All 74 Aeldari self-faction standard datasheets present (got %d)" % cat.size())
	var dets := DetachmentCatalog.all_for_faction("Aeldari")
	var sup := DetachmentCatalog.supported_for_faction("Aeldari")
	check(dets.size() == 15 and sup.size() == 1 and str(sup[0].id) == "warhost", "All 15 non-BA Aeldari detachments registered")

	var checked := 0
	for slug: String in cat:
		var def_id := Equipment.PREFIX + slug
		if not Equipment.supports(def_id): continue
		checked += 1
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
		check(bool(unit.get("aeldari_saved_equipment_locked", false)), "Equipment.prepare locks %s" % slug)
	check(checked == 47, "All 47 Aeldari option-bearing datasheets covered (got %d)" % checked)

	var wk_loadout := {"ae_primary": "heavy-wraithcannon", "ae_secondary": "heavy-wraithcannon", "ae_extra": "starcannon"}
	check(SavedEquipment.points_for_loadout(Equipment.PREFIX + "wraithknight", wk_loadout, 1) == 20, "Wraithknight twin heavy wraithcannon adds +20 wargear pts")
	var gd_models := int(cat["guardian-defenders"].models)
	var selection := {
		"schema_version": 2,
		"faction": "Aeldari",
		"category": "incursion",
		"points_limit": 1000,
		"entries": [
			{"definition_id": Equipment.PREFIX + "farseer", "models": 1, "copies": 1, "enhancement_id": "psychic-destroyer"},
			{"definition_id": Equipment.PREFIX + "guardian-defenders", "models": gd_models, "copies": 1},
			{"definition_id": Equipment.PREFIX + "wraithknight", "models": 1, "copies": 1, "saved_model_loadouts": [wk_loadout]},
		],
	}
	var leg := ArmyLegality.evaluate_selection(selection, {"detachment_id": "warhost"})
	check(bool(leg.get("valid", false)), "Aeldari roster passes ArmyLegality: " + str(leg.get("errors", [])))
	check((Equipment.PREFIX + "guardian-defenders") in LeaderCatalog.ATTACHMENTS.get(Equipment.PREFIX + "farseer", []), "Farseer leads Guardian Defenders")

	var state := PreparedTraining.initial_state(
		{"combat_doctrines": true, "unit_abilities": true, "aeldari_detachment": "warhost"},
		{1: selection, 2: selection}
	)
	check(not state.has("error") and Rules.enabled(state), "PreparedTraining enables Aeldari rules")
	if not state.has("error"):
		var f_id := -1
		var p2_id := -1
		for m_id: int in state.units:
			var u: Dictionary = state.units[m_id]
			if int(u.owner) == 1 and str(u.definition_id).ends_with(":farseer"): f_id = m_id
			elif int(u.owner) == 2 and p2_id < 0: p2_id = m_id
		var f_sq := int(state.units[f_id].squad)
		var p2_sq := int(state.units[p2_id].squad)
		check(int(state.aeldari.tokens.get(1, 0)) == 3, "Warhost grants 3 Battle Focus tokens at 1000 pts")
		check(bool(Rules.spend_manoeuvre(state, 1, f_sq, "swift-as-the-wind").get("ok", false)), "Battle Focus Agile Manoeuvre spends 1 token")
		check(int(state.aeldari.tokens.get(1, 0)) == 2, "2 tokens remain after spending 1")
		var prof := {"damage": 2, "keywords": {"psychic": true}}
		FactionRegistry.hook_apply_weapon_bonuses(state, f_sq, f_id, p2_sq, false, prof)
		check(int(prof.damage) == 3, "Psychic Destroyer adds +1 Damage to Psychic ranged weapons")

	print("Aeldari checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)
