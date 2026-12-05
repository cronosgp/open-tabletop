extends SceneTree

const Profiles = preload("res://scripts/edition_11/current_reference_imperial_agents_profiles.gd")
const Rules = preload("res://scripts/edition_11/imperial_agents_rules.gd")
const Equipment = preload("res://scripts/edition_11/imperial_agents_saved_equipment.gd")
const SavedEquipment = preload("res://scripts/edition_11/saved_equipment_profiles.gd")
const ArmyCapabilities = preload("res://scripts/edition_11/army_capabilities.gd")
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
	check(Profiles.SOURCE_BOOK_ID == "000000259" and Profiles.SNAPSHOT_ID == "20261031T053336Z", "Provenance records Imperial Agents 000000259 snapshot 20261031T053336Z")
	check(Profiles.SOURCE_FILE_SHA256.size() == 22, "All 22 Wahapedia Imperial Agents slice CSV SHA-256 hashes recorded")
	var cat := Profiles.catalog()
	check(cat.size() == 29, "All 29 standard Imperial Agents datasheets present (got %d)" % cat.size())

	var dets := DetachmentCatalog.all_for_faction("Imperial Agents")
	var sup_dets := DetachmentCatalog.supported_for_faction("Imperial Agents")
	check(dets.size() == 5 and sup_dets.size() == 1 and str(sup_dets[0].id) == "imperialis-fleet", "All 5 non-BA Imperial Agents detachments registered and Imperialis Fleet supported")

	# All 16 option-bearing datasheets validate defaults and prepare without missing weapons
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
		check(bool(unit.get("imperial_agents_saved_equipment_locked", false)), "Equipment.prepare locks %s" % slug)

	# Wargear point premium checks: Immolator Twin multi-melta (+15 pts), GKT Psycannon (+5 pts)
	check(Equipment.points(Equipment.SOB_IMMOLATOR, {Equipment.IMMOLATOR_PRIMARY_FIELD: "twin-multi-melta", Equipment.IMMOLATOR_HK_FIELD: false}, 1) == 15, "Immolator Twin multi-melta adds 15 pts")
	var gkt_loadout: Array = []
	for idx: int in range(5):
		gkt_loadout.append(Equipment.defaults_for_model(Equipment.GK_TERMINATORS, 5, idx))
	gkt_loadout[0][Equipment.GKT_LOADOUT_FIELD] = "psycannon"
	check(Equipment.points(Equipment.GK_TERMINATORS, gkt_loadout, 5) == 5, "Grey Knights Terminator Psycannon adds 5 pts")

	# Primary Imperial Agents roster legality + enhancement + leader links + PreparedTraining
	var selection := {
		"schema_version": 2,
		"faction": "Imperial Agents",
		"category": "incursion",
		"points_limit": 1000,
		"entries": [
			{"definition_id": Equipment.PREFIX + "rogue-trader-entourage", "models": 4, "copies": 1, "enhancement_id": "fleetmaster"},
			{"definition_id": Equipment.PREFIX + "imperial-navy-breachers", "models": 10, "copies": 1},
			{"definition_id": Equipment.PREFIX + "vindicare-assassin", "models": 1, "copies": 1},
		],
	}
	var leg := ArmyLegality.evaluate_selection(selection, {"detachment_id": "imperialis-fleet"})
	check(bool(leg.get("valid", false)), "Primary Imperial Agents roster passes ArmyLegality: " + str(leg.get("errors", [])))
	var primary_vind := ArmyCapabilities.resolve("Imperial Agents", Equipment.PREFIX + "vindicare-assassin")
	check(int(primary_vind.get("cost", 0)) == 110, "Primary Imperial Agents Vindicare uses 110 pts detachment price (got %d)" % int(primary_vind.get("cost", 0)))

	check((Equipment.PREFIX + "imperial-navy-breachers") in LeaderCatalog.ATTACHMENTS.get(Equipment.PREFIX + "rogue-trader-entourage", []), "Rogue Trader Entourage leads Imperial Navy Breachers")

	var state := PreparedTraining.initial_state(
		{"combat_doctrines": true, "unit_abilities": true, "imperial_agents_detachment": "imperialis-fleet"},
		{1: selection, 2: selection}
	)
	check(not state.has("error") and Rules.enabled(state), "PreparedTraining enables Imperial Agents rules cleanly: " + str(state.get("error", "")))
	if not state.has("error"):
		var target_sq := -1
		var ia_sq := -1
		for m_id: int in state.units:
			var u: Dictionary = state.units[m_id]
			if int(u.get("owner", -1)) == 1 and str(u.get("definition_id", "")).ends_with(":rogue-trader-entourage"):
				ia_sq = int(u.get("squad", -1))
			elif int(u.get("owner", -1)) == 2 and target_sq < 0:
				target_sq = int(u.get("squad", -1))
		var res := Rules.select_at_all_costs(state, 1, "eliminate", target_sq)
		check(bool(res.get("ok", false)) and FactionRegistry.hook_hit_bonus(state, ia_sq, 0, target_sq, false) == 1, "Eliminate At All Costs grants +1 Hit via FactionRegistry")
		var fleet_cost := FactionRegistry.hook_stratagem_cp_discount(state, 1, ia_sq, "violent-acquisition")
		check(fleet_cost == 2, "Fleetmaster discounts Violent Acquisition by 2 CP (got %d)" % fleet_cost)

	print("Imperial Agents checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)
