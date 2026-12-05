extends SceneTree

const Profiles = preload("res://scripts/edition_11/current_reference_tau_empire_profiles.gd")
const Rules = preload("res://scripts/edition_11/tau_empire_rules.gd")
const Equipment = preload("res://scripts/edition_11/tau_empire_saved_equipment.gd")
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
	check(Profiles.SOURCE_BOOK_ID == "000000028" and Profiles.SNAPSHOT_ID == "20261031T053336Z", "Provenance records T'au Empire 000000028")
	check(Profiles.SOURCE_FILE_SHA256.size() == 22, "All 22 T'au Empire CSV SHA-256 hashes recorded")
	var cat := Profiles.catalog()
	check(cat.size() == 39, "All 39 T'au self-faction standard datasheets present (got %d)" % cat.size())
	var dets := DetachmentCatalog.all_for_faction("T'au Empire")
	var sup := DetachmentCatalog.supported_for_faction("T'au Empire")
	check(dets.size() == 7 and sup.size() == 1 and str(sup[0].id) == "kauyon", "All 7 non-BA T'au Empire detachments registered")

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
		check(bool(unit.get("tau_empire_saved_equipment_locked", false)), "Equipment.prepare locks %s" % slug)

	var rip_loadout := {"tau_primary": "ion-accelerator", "tau_secondary": "twin-plasma-rifle", "tau_drone": 0}
	check(SavedEquipment.points_for_loadout(Equipment.RIPTIDE, rip_loadout, 1) == 25, "Riptide ion-accelerator adds +25 wargear pts")
	var strike_models := int(cat["strike-team"].models)
	var sun_models := int(cat["crisis-sunforge-battlesuits"].models)
	var selection := {
		"schema_version": 2,
		"faction": "T'au Empire",
		"category": "incursion",
		"points_limit": 1000,
		"entries": [
			{"definition_id": Equipment.COLDSTAR, "models": 1, "copies": 1, "enhancement_id": "exemplar-of-the-kauyon"},
			{"definition_id": Equipment.SUNFORGE, "models": sun_models, "copies": 1},
			{"definition_id": Equipment.STRIKE_TEAM, "models": strike_models, "copies": 1},
		],
	}
	var leg := ArmyLegality.evaluate_selection(selection, {"detachment_id": "kauyon"})
	check(bool(leg.get("valid", false)), "T'au Empire roster passes ArmyLegality: " + str(leg.get("errors", [])))
	var bad_enh := {
		"schema_version": 2,
		"faction": "T'au Empire",
		"category": "incursion",
		"points_limit": 1000,
		"entries": [
			{"definition_id": Equipment.WAR_SHAPER, "models": 1, "copies": 1, "enhancement_id": "exemplar-of-the-kauyon"},
		],
	}
	check(not bool(ArmyLegality.evaluate_selection(bad_enh, {"detachment_id": "kauyon"}).get("valid", false)), "Exemplar of the Kauyon excludes Kroot Shaper models")
	check((Equipment.SUNFORGE) in LeaderCatalog.ATTACHMENTS.get(Equipment.COLDSTAR, []), "Coldstar Commander leads Crisis Sunforge Battlesuits")

	var state := PreparedTraining.initial_state(
		{"combat_doctrines": true, "unit_abilities": true, "tau_empire_detachment": "kauyon"},
		{1: selection, 2: selection}
	)
	check(not state.has("error") and Rules.enabled(state), "PreparedTraining enables T'au Empire rules")
	if not state.has("error"):
		var cold_id := -1
		var strike_id := -1
		var p2_id := -1
		for m_id: int in state.units:
			var u: Dictionary = state.units[m_id]
			if int(u.owner) == 1:
				if str(u.definition_id).ends_with(":commander-in-coldstar-battlesuit"): cold_id = m_id
				elif str(u.definition_id).ends_with(":strike-team") and strike_id < 0: strike_id = m_id
			elif p2_id < 0:
				p2_id = m_id
		var cold_sq := int(state.units[cold_id].squad)
		var strike_sq := int(state.units[strike_id].squad)
		var p2_sq := int(state.units[p2_id].squad)
		check(bool(Rules.spot_enemy(state, 1, strike_sq, p2_sq, true).get("ok", false)), "Strike Team spots target with Markerlight")
		check(FactionRegistry.hook_hit_bonus(state, cold_sq, cold_id, p2_sq, false) == 1, "FTGG Guided unit gains +1 BS vs Spotted target")
		check(FactionRegistry.hook_ignores_cover(state, cold_sq, p2_sq, false), "Markerlight Observer grants Ignores Cover")
		state["round"] = 2
		var prof := {"keywords": {}}
		FactionRegistry.hook_apply_weapon_bonuses(state, cold_sq, cold_id, p2_sq, false, prof)
		check(int(prof.keywords.get("sustained-hits", 0)) == 2, "Exemplar of the Kauyon + Guided grants Sustained Hits 2 from battle round 2")

	print("T'au Empire checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)
