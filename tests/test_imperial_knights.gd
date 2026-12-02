extends SceneTree
## Focused local checks for Imperial Knights 11e profiles (12/12 muster + Sir Hekhtur companion),
## Code Chivalric, Valourstrike Lance, Bondsman abilities, Canis Rex -> Sir Hekhtur,
## saved equipment + Crusader +15 surcharge, combat rules, ArmyLegality, and data-free PreparedTraining.
const Catalog = preload("res://scripts/implemented_army_catalog.gd")
const Capabilities = preload("res://scripts/edition_11/army_capabilities.gd")
const IKProfiles = preload("res://scripts/edition_11/current_reference_imperial_knights_profiles.gd")
const IKEquipment = preload("res://scripts/edition_11/imperial_knights_saved_equipment.gd")
const IKRules = preload("res://scripts/edition_11/imperial_knights_rules.gd")
const CKEquipment = preload("res://scripts/edition_11/chaos_knights_saved_equipment.gd")
const SavedEquipment = preload("res://scripts/edition_11/saved_equipment_profiles.gd")
const ArmyLegality = preload("res://scripts/edition_11/army_legality.gd")
const DetachmentCatalog = preload("res://scripts/edition_11/detachment_catalog.gd")
const Attacks = preload("res://scripts/edition_11/attack_sequence.gd")
const Groups = preload("res://scripts/edition_11/defender_groups.gd")
const Stratagems = preload("res://scripts/edition_11/stratagems.gd")
const UnitAbilities = preload("res://scripts/edition_11/unit_abilities.gd")
const AbilityCatalog = preload("res://scripts/edition_11/unit_ability_catalog.gd")
const Morale = preload("res://scripts/edition_11/morale.gd")
const Doctrines = preload("res://scripts/edition_11/combat_doctrines.gd")
const DeadlyDemise = preload("res://scripts/edition_11/deadly_demise.gd")
const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const Roster = preload("res://scripts/army_roster.gd")

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	_test_catalog_and_pricing()
	_test_saved_equipment_and_surcharges()
	_test_code_chivalric_and_valourstrike()
	_test_bondsman_and_datasheet_abilities()
	_test_canis_rex_and_sir_hekhtur()
	_test_imperial_knights_legality()
	_test_prepared_training_match()
	print("Imperial Knights 11e checks: %d failures" % failures)
	quit(0 if failures == 0 else 1)

func _test_catalog_and_pricing() -> void:
	var catalog := Catalog.new()
	check(catalog.select_edition("11e").is_empty(), "11e catalog selects cleanly with Imperial Knights")
	var ik_units: Array = catalog.catalog.units.filter(func(u: Dictionary) -> bool: return u.get("faction", "") == "Imperial Knights")
	check(ik_units.size() == 12, "All 12 Imperial Knights App v1.2 muster datasheets are admitted (got %d)" % ik_units.size())
	check(catalog.excluded.has("sir-hekhtur"), "Sir Hekhtur is excluded from standalone muster catalog")
	catalog.free()

	var hekhtur := IKProfiles.profile("sir-hekhtur")
	check(hekhtur.get("source_datasheet_id", "") == "000002770" and bool(hekhtur.get("companion_only", false)), "Sir Hekhtur runtime companion profile loads with exact datasheet ID 000002770")
	check(IKProfiles.SLICE_MANIFEST_SHA256 == "681cdc20389686dd3e59920e494580ae9bf61a2c21ca74832a5a42db87dbbc4c", "Provenance records exact slice manifest SHA-256")
	check(IKProfiles.SOURCE_BOOK_ID == "000000034" and IKProfiles.SOURCE_BOOK_VERSION == "1.2", "Provenance records Imperial Knights book 000000034 v1.2")

	var expected_ik_rules: Array[String] = [
		"knight-paladin", "knight-errant", "knight-warden", "knight-gallant",
		"knight-crusader", "armiger-helverin", "armiger-warglaive", "knight-preceptor",
		"canis-rex", "knight-castellan", "knight-valiant", "knight-defender", "sir-hekhtur",
	]
	for slug: String in expected_ik_rules:
		var rules_raw: Variant = AbilityCatalog.RULES.get(slug, [])
		check(rules_raw is Array and not rules_raw.is_empty(), "AbilityCatalog registers Imperial Knights rules for %s" % slug)

	# Reject standalone Sir Hekhtur admission
	var hekhtur_sel := {
		"schema_version": 2,
		"faction": "Imperial Knights",
		"category": "incursion",
		"points_limit": 1000,
		"entries": [{"definition_id": IKRules.SIR_HEKHTUR_DEFINITION_ID, "models": 1, "copies": 1}],
	}
	check(not Capabilities.admit(hekhtur_sel, Capabilities.MATCH_UNIT_CAP).error.is_empty(), "Capabilities.admit rejects standalone Sir Hekhtur")

	# Tiered pricing checks
	var three_paladins := {
		"schema_version": 2,
		"faction": "Imperial Knights",
		"category": "custom",
		"points_limit": 2000,
		"entries": [{"definition_id": IKEquipment.KNIGHT_PALADIN, "models": 1, "copies": 3}],
	}
	var pal_rep := Capabilities.admit(three_paladins, Capabilities.MATCH_UNIT_CAP)
	check(pal_rep.error.is_empty() and int(pal_rep.get("total", 0)) == 1140, "Knight Paladin 3rd+ tiered pricing charges 375+375+390 = 1140 pts (got %d, err=%s)" % [int(pal_rep.get("total", 0)), str(pal_rep.error)])

	var two_crusaders := {
		"schema_version": 2,
		"faction": "Imperial Knights",
		"category": "custom",
		"points_limit": 2000,
		"entries": [{"definition_id": IKEquipment.KNIGHT_CRUSADER, "models": 1, "copies": 2}],
	}
	var cru_rep := Capabilities.admit(two_crusaders, Capabilities.MATCH_UNIT_CAP)
	check(cru_rep.error.is_empty() and int(cru_rep.get("total", 0)) == 810, "Knight Crusader 2nd+ tiered pricing charges 395+415 = 810 pts (got %d, err=%s)" % [int(cru_rep.get("total", 0)), str(cru_rep.error)])

func _test_saved_equipment_and_surcharges() -> void:
	check(not SavedEquipment.supports("40kdc:11e:imperial-knights:canis-rex"), "Canis Rex has fixed wargear (not in SavedEquipment)")
	check(not SavedEquipment.supports("40kdc:11e:imperial-knights:knight-defender"), "Knight Defender has fixed wargear (not in SavedEquipment)")
	check(not SavedEquipment.supports(IKRules.SIR_HEKHTUR_DEFINITION_ID), "Sir Hekhtur has fixed wargear (not in SavedEquipment)")

	var option_sheets: Array[String] = [
		IKEquipment.KNIGHT_PALADIN, IKEquipment.KNIGHT_ERRANT, IKEquipment.KNIGHT_WARDEN,
		IKEquipment.KNIGHT_GALLANT, IKEquipment.KNIGHT_CRUSADER, IKEquipment.ARMIGER_HELVERIN,
		IKEquipment.ARMIGER_WARGLAIVE, IKEquipment.KNIGHT_PRECEPTOR, IKEquipment.KNIGHT_CASTELLAN,
		IKEquipment.KNIGHT_VALIANT,
	]
	for def_id: String in option_sheets:
		check(SavedEquipment.supports(def_id), "SavedEquipment supports %s" % def_id)
		check(not SavedEquipment.is_model_scoped(def_id), "%s is single-model schema" % def_id)
		var defs := SavedEquipment.defaults(def_id)
		check(SavedEquipment.defaults_for_model(def_id, 1, 0) == defs, "%s defaults_for_model matches defaults" % def_id)
		check(SavedEquipment.visual_model_role(def_id, 1, 0) == "model", "%s visual role is model" % def_id)
		check(not SavedEquipment.model_label(def_id, 1, 0).is_empty(), "%s model_label non-empty" % def_id)
		check(not SavedEquipment.controls(def_id).is_empty(), "%s exposes equipment controls" % def_id)
		check(SavedEquipment.controls_for_model(def_id, 0, 1) == SavedEquipment.controls(def_id), "%s controls_for_model matches controls" % def_id)
		check(SavedEquipment.valid(def_id, defs, 1) and SavedEquipment.valid_for_model(def_id, 0, defs, 1) and SavedEquipment.valid_saved_loadout(def_id, defs, 1), "%s validates defaults cleanly" % def_id)
		var unit_probe := {"keywords": ["IMPERIAL KNIGHTS"]}
		SavedEquipment.prepare(unit_probe, def_id, defs, 1, 0)
		check(bool(unit_probe.get("imperial_knights_saved_equipment_locked", false)), "%s prepare sets lock flag" % def_id)
		for w_group: Variant in unit_probe.get("ranged_weapons", []):
			for prof: Variant in w_group.get("profiles", {}).values():
				var err := Attacks._validate(prof, {"toughness": 10, "save_target": 3, "wounds_per_model": 12, "remaining_wounds": [12]}, {"weapon_count": 1, "target_keywords": ["VEHICLE"], "target_model_count": 1, "distance_inches": 18.0, "heavy_eligible": false, "benefit_of_cover": false})
				check(err.is_empty(), "%s ranged profile validates cleanly: %s" % [def_id, err])

	# Knight Crusader +15 battle cannon surcharge
	var crusader_rfbc := {
		IKEquipment.CRUSADER_PINTLE_FIELD: "questoris-heavy-stubber",
		IKEquipment.CRUSADER_PRIMARY_FIELD: "rapid-fire-battle-cannon-stubber",
		IKEquipment.CRUSADER_CARAPACE_FIELD: "stormspear-rocket-pod",
	}
	check(SavedEquipment.valid_saved_loadout(IKEquipment.KNIGHT_CRUSADER, crusader_rfbc, 1), "Validates Crusader Rapid-fire battle cannon loadout")
	check(SavedEquipment.points_for_loadout(IKEquipment.KNIGHT_CRUSADER, crusader_rfbc, 1) == 15, "Crusader Rapid-fire battle cannon charges +15 pts")

	var list := Roster.new_list("11e", "Imperial Knights", "incursion", 1000)
	list.name = "IK Crusader Surcharge Test"
	list.entries.append({
		"unit_id": IKEquipment.KNIGHT_CRUSADER,
		"name": "Knight Crusader",
		"edition": "11e",
		"faction": "Imperial Knights",
		"role": "Other units",
		"models": 1,
		"cost": 395,
		"copies": 1,
		"copy_instance_ids": ["copy-0"],
		"source_digest": IKProfiles.digest(),
		"model_equipment_by_id": {"copy-0:model:0": crusader_rfbc},
	})
	var res := ArmyLegality.evaluate_draft(list, {"detachment_id": "valourstrike-lance"})
	check(bool(res.get("valid", false)) and int(res.get("report", {}).get("total", 0)) == 410, "Draft evaluation applies Crusader +15 wargear surcharge (395+15=410)")

	var crusader_probe := {"keywords": ["IMPERIAL KNIGHTS", "TITANIC"]}
	SavedEquipment.prepare(crusader_probe, IKEquipment.KNIGHT_CRUSADER, crusader_rfbc, 1, 0)
	check(crusader_probe.get("ranged_weapons", []).size() == 6 and crusader_probe.get("melee_weapons", []).size() == 1, "Crusader prepare materializes 6 ranged weapons (incl extra stubber + carapace) and titanic feet")

	var helv_probe := {"keywords": ["IMPERIAL KNIGHTS", "ARMIGER"]}
	SavedEquipment.prepare(helv_probe, IKEquipment.ARMIGER_HELVERIN, SavedEquipment.defaults(IKEquipment.ARMIGER_HELVERIN), 1, 0)
	check(helv_probe.get("ranged_weapons", []).size() == 3, "Armiger Helverin materializes 2x autocannon + 1x stubber = 3 ranged weapons")

	var cast_probe := {"keywords": ["IMPERIAL KNIGHTS", "DOMINUS"]}
	SavedEquipment.prepare(cast_probe, IKEquipment.KNIGHT_CASTELLAN, {IKEquipment.CASTELLAN_CARAPACE_FIELD: "two-siegebreaker"}, 1, 0)
	check(cast_probe.get("ranged_weapons", []).size() == 7, "Knight Castellan materializes plasma + volcano + 2x twin-meltagun + 1x shieldbreaker + 2x siegebreaker = 7 ranged weapons")

func _test_code_chivalric_and_valourstrike() -> void:
	var all_det := DetachmentCatalog.all_for_faction("Imperial Knights")
	check(all_det.size() == 8, "DetachmentCatalog exposes all 8 non-Boarding Imperial Knights detachments (got %d)" % all_det.size())
	var valour := DetachmentCatalog.detachment_for("Imperial Knights", "valourstrike-lance")
	check(valour.get("id", "") == "valourstrike-lance" and int(valour.get("dp", 0)) == 2 and valour.get("force_dispositions", []) == ["purge-the-foe"] and bool(valour.get("supported", false)), "Valourstrike Lance has 2 DP, Purge the Foe, and supported=true")

	var state := {
		"turn": 1,
		"round": 1,
		"active": 0,
		"phase": "command",
		"terrain": {"id": "empty", "areas": []},
		"cp": {0: 1, 1: 1},
		"detachments": {0: IKRules.DETACHMENT_ID},
		"squads": {
			1: {"owner": 0, "starting_strength": 1, "battle_shocked": false, "advanced": false, "set_up_this_turn": false, "moved_distance": 0.0, "stats": {"movement_inches": 10, "toughness": 11, "save_target": 3, "invulnerable_target": 5, "leadership_target": 6, "objective_control": 10}},
			2: {"owner": 0, "starting_strength": 1, "battle_shocked": false, "advanced": false, "set_up_this_turn": false, "moved_distance": 0.0, "stats": {"movement_inches": 12, "toughness": 9, "save_target": 3, "invulnerable_target": 5, "leadership_target": 7, "objective_control": 6}},
			3: {"owner": 1, "starting_strength": 1, "battle_shocked": false, "advanced": false, "set_up_this_turn": false, "moved_distance": 0.0, "stats": {"toughness": 4, "save_target": 3, "leadership_target": 6, "objective_control": 1}},
		},
		"units": {
			10: {"owner": 0, "squad": 1, "definition_id": IKEquipment.KNIGHT_PALADIN, "position": Vector2.ZERO, "radius": 3.346, "wounds": 26, "max_wounds": 26, "on_battlefield": true, "keywords": ["IMPERIAL KNIGHTS", "CHARACTER", "TITANIC", "VEHICLE", "QUESTORIS"], "enhancement": "bearer-of-the-iron-chalice", "ranged_weapons": IKProfiles.profile("knight-paladin").ranged, "melee_weapons": IKProfiles.profile("knight-paladin").melee},
			11: {"owner": 0, "squad": 2, "definition_id": IKEquipment.ARMIGER_HELVERIN, "position": Vector2(6.0, 0.0), "radius": 1.968, "wounds": 10, "max_wounds": 14, "on_battlefield": true, "keywords": ["IMPERIAL KNIGHTS", "ARMIGER", "VEHICLE", "WALKER"], "ranged_weapons": IKProfiles.profile("armiger-helverin").ranged, "melee_weapons": IKProfiles.profile("armiger-helverin").melee},
			30: {"owner": 1, "squad": 3, "definition_id": "40kdc:11e:adeptus-astartes:captain", "position": Vector2(20.0, 0.0), "radius": 0.787, "wounds": 5, "max_wounds": 5, "on_battlefield": true, "keywords": ["INFANTRY", "CHARACTER", "ADEPTUS ASTARTES"]},
		},
	}
	UnitAbilities.enable(state)

	# Manual Oath -> +2 CP on fulfil
	check(IKRules.select_oath(state, 0, "lay-low-the-tyrants", "eager-for-the-challenge", false, 30).get("error", "").is_empty(), "Selects Lay Low the Tyrants + Eager for the Challenge")
	check(is_equal_approx(Doctrines.movement_bonus(state, 1), 2.0), "Eager for the Challenge grants +2 inch Move")
	check(UnitAbilities.advance_modifier(state, 1) == 1 and UnitAbilities.charge_modifier(state, 1) == 1, "Eager for the Challenge grants +1 Advance and +1 Charge")

	state.units[30].wounds = 0
	var fulfil_manual := IKRules.check_deed_completion(state, 0)
	check(bool(fulfil_manual.get("fulfilled", false)) and int(fulfil_manual.get("cp_gained", 0)) == 2 and IKRules.is_honoured(state, 0) and int(state.cp[0]) == 3, "Fulfilling selected Oath makes army Honoured and grants +2 CP")
	check(not bool(IKRules.check_deed_completion(state, 0).get("fulfilled", false)) and int(state.cp[0]) == 3, "Fulfilled Oath does not double-award CP")

	# Iron Chalice heals D3 (2) normally or flat 3 when Honoured
	var chal_res := IKRules.apply_iron_chalice(state, 10, 11, 1)
	check(chal_res.get("error", "").is_empty() and int(chal_res.get("healed", 0)) == 3 and int(state.units[11].wounds) == 13, "Bearer of the Iron Chalice heals 3 wounds when Honoured")

	# Random Oath -> +3 CP + Legacy Unsullied (+2 OC, Ld -1)
	var state_rand: Dictionary = state.duplicate(true)
	state_rand.cp[0] = 0
	check(IKRules.roll_oath(state_rand, 0, 3, 5).get("error", "").is_empty(), "Random Oath D6 rolls 3/5 -> Reclaim the Realm + Legacy Unsullied")
	state_rand.active = 1
	state_rand.mission = {"objectives": [{"controller": 0}, {"controller": 0}, {"controller": 1}]}
	var fulfil_rand := IKRules.check_deed_completion(state_rand, 0, {"opponent_turn_end": true})
	check(bool(fulfil_rand.get("fulfilled", false)) and int(fulfil_rand.get("cp_gained", 0)) == 3 and int(state_rand.cp[0]) == 3, "Randomly selected Oath grants +3 CP on Reclaim the Realm completion")
	check(Morale.objective_control(state_rand, 10) == 12, "Legacy Unsullied adds +2 OC (10 -> 12)")
	check(int(Morale.leadership(state_rand, 1).get("target", 0)) == 5, "Legacy Unsullied improves Leadership target by 1 (6+ -> 5+)")

	# Damaged OC penalty
	state_rand.units[10].wounds = 9
	check(Morale.objective_control(state_rand, 10) == 7, "Damaged 9 reduces Paladin OC by 5 (12 -> 7)")
	check(UnitAbilities.damaged_attack_penalty(state_rand, 10) == -1, "Damaged 9 applies -1 Hit penalty")

	# Valourstrike Bold Gallantry Assault on Advance across the army
	state.squads[1].advanced = true
	IKRules.record_advance(state, 1)
	var armed := UnitAbilities.weapon(state, 11, 30, IKProfiles.profile("armiger-helverin").ranged[0].profiles.standard, false)
	check(bool(armed.get("keywords", {}).get("assault", false)), "Valourstrike Bold Gallantry grants [ASSAULT] to other Imperial Knights units when one Advances")

	# Stratagems
	state.phase = "shooting"
	check(IKRules.activate_stratagem(state, "rotate-ion-shields", 2).get("error", "").is_empty(), "Activates Rotate Ion Shields")
	check(Groups.profile(state, 11, false).invulnerable_target == 4, "Rotate Ion Shields grants 4+ invulnerable save in Shooting")
	state.phase = "fight"
	check(IKRules.activate_stratagem(state, "thunderstomp", 1, 10).get("error", "").is_empty(), "Activates Thunderstomp on model")
	var feet: Dictionary = IKProfiles._titanic_feet().profiles.standard.duplicate(true)
	IKRules.apply_weapon_bonuses(state, 1, 10, 3, true, "titanic-feet", "standard", feet)
	check(int(feet.get("attacks", 0)) == 12 and int(feet.get("ap", 0)) == -2, "Thunderstomp sets Titanic Feet to A=12 and AP-2")

func _test_bondsman_and_datasheet_abilities() -> void:
	var attack_plan: Script = preload("res://scripts/edition_11/attack_plan.gd")
	var state := {
		"turn": 1,
		"round": 1,
		"active": 0,
		"phase": "command",
		"terrain": {"id": "empty", "areas": []},
		"detachments": {0: IKRules.DETACHMENT_ID},
		"squads": {
			1: {"owner": 0, "starting_strength": 1, "battle_shocked": false, "advanced": false, "set_up_this_turn": false, "moved_distance": 0.0, "move_type": "stationary", "stats": {"movement_inches": 10, "toughness": 11, "save_target": 3, "invulnerable_target": 5, "leadership_target": 6, "objective_control": 10}},
			2: {"owner": 0, "starting_strength": 1, "battle_shocked": false, "advanced": false, "set_up_this_turn": false, "moved_distance": 0.0, "charged": true, "stats": {"movement_inches": 12, "toughness": 9, "save_target": 3, "invulnerable_target": 5, "leadership_target": 7, "objective_control": 6}},
			3: {"owner": 1, "starting_strength": 1, "battle_shocked": false, "advanced": false, "set_up_this_turn": false, "moved_distance": 0.0, "stats": {"toughness": 10, "save_target": 3, "leadership_target": 6, "objective_control": 3}},
		},
		"units": {
			10: {"owner": 0, "squad": 1, "definition_id": "40kdc:11e:imperial-knights:knight-defender", "position": Vector2.ZERO, "radius": 3.346, "wounds": 26, "max_wounds": 26, "on_battlefield": true, "keywords": ["IMPERIAL KNIGHTS", "CHARACTER", "TITANIC", "VEHICLE", "QUESTORIS"], "ranged_weapons": IKProfiles.profile("knight-defender").ranged, "melee_weapons": IKProfiles.profile("knight-defender").melee},
			11: {"owner": 0, "squad": 2, "definition_id": IKEquipment.ARMIGER_WARGLAIVE, "position": Vector2(6.0, 0.0), "radius": 1.968, "wounds": 14, "max_wounds": 14, "on_battlefield": true, "keywords": ["IMPERIAL KNIGHTS", "ARMIGER", "VEHICLE", "WALKER"], "ranged_weapons": IKProfiles.profile("armiger-warglaive").ranged, "melee_weapons": IKProfiles.profile("armiger-warglaive").melee},
			30: {"owner": 1, "squad": 3, "definition_id": "40kdc:11e:adeptus-astartes:gladiator-lancer", "position": Vector2(28.0, 0.0), "radius": 2.0, "wounds": 12, "max_wounds": 12, "on_battlefield": true, "keywords": ["VEHICLE"]},
		},
	}
	UnitAbilities.enable(state)

	# Defender's Duty Bondsman (-1 Damage min 1)
	check(IKRules.select_bondsman(state, 10, 2).get("error", "").is_empty(), "Knight Defender applies Defender's Duty to Warglaive")
	check(UnitAbilities.damage(state, 11, 3, "normal") == 2 and UnitAbilities.damage(state, 11, 1, "normal") == 1, "Defender's Duty reduces Damage by 1 (min 1)")

	# Armiger Warglaive Impetuous Glory
	var cleaver_strike: Dictionary = IKProfiles.profile("armiger-warglaive").melee[0].profiles.strike
	var cleaver_sweep: Dictionary = IKProfiles.profile("armiger-warglaive").melee[0].profiles.sweep
	check(UnitAbilities.melee_attack_count(state, 11, cleaver_strike) == 5 and UnitAbilities.melee_attack_count(state, 11, cleaver_sweep) == 10, "Warglaive Impetuous Glory adds +1 Strike / +2 Sweep attacks on charge")

	# Knight Defender Conversion > 18" (4+ Crit Hit)
	state.phase = "shooting"
	var conv_plan: Dictionary = attack_plan.prepare(state, 1, false, [{
		"model": 10, "target": 3, "amount": 1, "weapon": "conversion-beam-obliterator", "profile": "standard"
	}], false)
	check(str(conv_plan.get("error", "")).is_empty(), "Knight Defender Conversion beam obliterator prepares cleanly (%s)" % str(conv_plan.get("error", "")))
	check(int(conv_plan.get("batches", [{}])[0].get("context", {}).get("critical_hit_threshold", 6)) == 4, "Conversion sets critical_hit_threshold=4 when target is >18 inches away")

	# Knight Castellan Titan Hunter damage reroll vs Vehicle
	state.units[10].definition_id = IKEquipment.KNIGHT_CASTELLAN
	state.units[10].ranged_weapons = IKProfiles.profile("knight-castellan").ranged
	state.units[10].melee_weapons = IKProfiles.profile("knight-castellan").melee
	var cast_plan: Dictionary = attack_plan.prepare(state, 1, false, [{
		"model": 10, "target": 3, "amount": 1, "weapon": "volcano-lance", "profile": "standard"
	}], false)
	check(bool(cast_plan.get("batches", [{}])[0].get("context", {}).get("titan_hunter_damage_reroll", false)), "Knight Castellan Titan Hunter enables damage re-roll against Vehicle")

	# Martial Valour Hit+Wound single reroll
	check(IKRules.select_oath(state, 0, "reap-a-great-tally", "martial-valour").get("error", "").is_empty(), "Selects Martial Valour Quality")
	var valour_plan: Dictionary = attack_plan.prepare(state, 1, false, [{
		"model": 10, "target": 3, "amount": 1, "weapon": "volcano-lance", "profile": "standard"
	}], false)
	check(bool(valour_plan.get("batches", [{}])[0].get("context", {}).get("machine_spirit_power", false)), "Martial Valour enables single Hit & Wound re-roll")

func _test_canis_rex_and_sir_hekhtur() -> void:
	var state := {
		"turn": 1,
		"phase": "command",
		"cp": {0: 2, 1: 1},
		"stratagems": {"implementation": Stratagems.ID, "pending": {}, "uses": [], "command_done_turn": -1, "movement_rerolls": true},
		"unit_abilities": {"implementation": AbilityCatalog.ID, "used": {}, "discounts": {}, "discount_armed": {}},
		"squads": {
			1: {"owner": 0, "name": "Canis Rex", "starting_strength": 1, "battle_shocked": false, "stats": {"movement_inches": 10, "toughness": 11, "save_target": 3, "invulnerable_target": 5, "leadership_target": 6, "objective_control": 10}},
			2: {"owner": 0, "name": "Armiger Helverin", "starting_strength": 1, "battle_shocked": true, "stats": {"movement_inches": 12, "toughness": 9, "save_target": 3, "invulnerable_target": 5, "leadership_target": 7, "objective_control": 6}},
			3: {"owner": 1, "name": "Enemy", "starting_strength": 1, "battle_shocked": false, "stats": {"toughness": 4, "save_target": 3, "leadership_target": 6, "objective_control": 1}},
		},
		"units": {
			10: {"owner": 0, "squad": 1, "definition_id": IKRules.CANIS_REX_DEFINITION_ID, "position": Vector2.ZERO, "radius": 3.346, "wounds": 26, "max_wounds": 26, "on_battlefield": true, "keywords": ["IMPERIAL KNIGHTS", "CHARACTER", "EPIC HERO", "IMPERIUM", "TITANIC", "VEHICLE", "QUESTORIS", "CANIS REX"]},
			11: {"owner": 0, "squad": 2, "definition_id": IKEquipment.ARMIGER_HELVERIN, "position": Vector2(8.0, 0.0), "radius": 1.968, "wounds": 14, "max_wounds": 14, "on_battlefield": true, "keywords": ["IMPERIAL KNIGHTS", "ARMIGER", "IMPERIUM", "VEHICLE"]},
			30: {"owner": 1, "squad": 3, "definition_id": "40kdc:11e:adeptus-astartes:captain", "position": Vector2(20.0, 0.0), "radius": 0.787, "wounds": 5, "max_wounds": 5, "on_battlefield": true, "keywords": ["INFANTRY", "CHARACTER"]},
		},
	}

	# Legendary Freeblade -1 CP once per turn
	check(UnitAbilities.discount(state, 0, 1) == 1, "Canis Rex Legendary Freeblade offers -1 CP discount")
	UnitAbilities.consume_discount(state, 0, 1)
	check(UnitAbilities.discount(state, 0, 1) == 0, "Legendary Freeblade consumes its once-per-turn discount")

	# Chainbreaker un-Battleshock
	var cb := IKRules.activate_chainbreaker(state, 10, 2)
	check(cb.get("error", "").is_empty() and not bool(state.squads[2].battle_shocked), "Canis Rex Chainbreaker removes Battle-shock from friendly IMPERIUM unit within 12 inches")
	check(not IKRules.activate_chainbreaker(state, 10, 2).get("error", "").is_empty(), "Chainbreaker is strictly once per battle")

	# Destruction -> Sir Hekhtur spawn via DeadlyDemise.begin & Tyrants Oath hold
	check(IKRules.select_oath(state, 1, "lay-low-the-tyrants", "martial-valour", false, 10).get("error", "").is_empty(), "Opponent marks Canis Rex for Lay Low the Tyrants")
	state.units[10].wounds = 0
	var demise := DeadlyDemise.begin(state, [10], func() -> int: return 1)
	check(demise.get("error", "").is_empty(), "DeadlyDemise handles Canis Rex destruction cleanly: %s" % str(demise.get("error", "")))
	var alive := Geometry.alive(state, 1)
	check(alive.size() == 1 and UnitAbilities.identity(state.units[alive[0]]) == "sir-hekhtur", "Destroying Canis Rex deploys Sir Hekhtur in the unit (Canis Rex unit not destroyed)")
	var hek_id: int = alive[0]
	check(Groups.profile(state, hek_id, false).toughness == 3 and Groups.profile(state, hek_id, false).save_target == 4 and Groups.profile(state, hek_id, false).invulnerable_target == 0, "Sir Hekhtur fights with T3, Sv4+, and no invuln")
	check(is_equal_approx(UnitAbilities.lone_operative_range(state, hek_id), 12.0), "Sir Hekhtur activates 12 inch Lone Operative")
	check(UnitAbilities.cannot_be_warlord(state, hek_id), "Sir Hekhtur cannot be Warlord")
	check(not IKRules.activate_stratagem(state, "run-them-through", 1).get("error", "").is_empty(), "Sir Hekhtur cannot be targeted by non-Core stratagems")
	check(not bool(IKRules.check_deed_completion(state, 1).get("fulfilled", false)), "Lay Low the Tyrants does not complete while Sir Hekhtur lives")
	state.units[hek_id].wounds = 0
	check(bool(IKRules.check_deed_completion(state, 1).get("fulfilled", false)), "Lay Low the Tyrants completes once Sir Hekhtur is also destroyed")

func _test_imperial_knights_legality() -> void:
	var valid_ik := {
		"schema_version": 2,
		"faction": "Imperial Knights",
		"category": "incursion",
		"points_limit": 1000,
		"entries": [
			{"definition_id": IKEquipment.KNIGHT_PALADIN, "models": 1, "copies": 1, "enhancement_id": "bearer-of-the-evanescent-ion"},
			{"definition_id": IKEquipment.ARMIGER_HELVERIN, "models": 1, "copies": 1},
			{"definition_id": IKEquipment.ARMIGER_WARGLAIVE, "models": 1, "copies": 2},
		],
	}
	var res := ArmyLegality.evaluate_selection(valid_ik, {"detachment_id": "valourstrike-lance"})
	check(bool(res.get("valid", false)), "Valid Imperial Knights Incursion list (Paladin + Evanescent Ion + 3 Armigers = 810 pts) passes: %s" % str(res.get("errors", [])))

	var armigers_only := {
		"schema_version": 2,
		"faction": "Imperial Knights",
		"category": "incursion",
		"points_limit": 1000,
		"entries": [{"definition_id": IKEquipment.ARMIGER_HELVERIN, "models": 1, "copies": 2}],
	}
	var no_char := ArmyLegality.evaluate_selection(armigers_only, {"detachment_id": "valourstrike-lance"})
	check(not bool(no_char.get("valid", false)), "Imperial Knights list without a Character Titanic Knight fails Warlord check")

func _find_clear_deploy_pos(deployment: Script, state: Dictionary, player: int, model: int, xs: Array, ys: Array) -> Vector2:
	for raw_x: Variant in xs:
		for raw_y: Variant in ys:
			var candidate := Vector2(float(raw_x), float(raw_y))
			var test_state := state.duplicate(true)
			var err: String = deployment.place(test_state, player, model, candidate, int(test_state.get("revision", 0)))
			if err.is_empty():
				return candidate
	return Vector2(float(xs[0]), float(ys[0]))

func _finish_setup_phase(combat: Script, state: Dictionary) -> String:
	for _step in 16:
		if int(state.get("unit_abilities", {}).get("setup_players", []).size()) == 2:
			return ""
		var acted := false
		for player: int in [1, 2]:
			var choices: Array = combat.unit_choices(state, player)
			if choices.is_empty():
				continue
			var chosen: Dictionary = {}
			for raw_choice: Variant in choices:
				if raw_choice is Dictionary and str(raw_choice.get("action", "")) == "setup-done":
					chosen = raw_choice
					break
			if chosen.is_empty() and choices[0] is Dictionary:
				chosen = choices[0]
			if not chosen.is_empty():
				var err: String = combat.unit_action(state, player, chosen, Vector2.ZERO, int(state.get("revision", 0)))
				if not err.is_empty():
					return err
				acted = true
				break
		if not acted:
			break
	return ""

func _advance_to_shooting(combat: Script, state: Dictionary, player: int, roller: Callable) -> String:
	for _step in 24:
		if str(state.get("phase", "")) == "shooting" and int(state.get("active", 0)) == player:
			return ""
		var err: String = combat.advance_phase(state, int(state.get("active", player)), int(state.get("revision", 0)), roller)
		if err.is_empty():
			continue
		var acted := false
		for actor: int in [int(state.get("active", player)), 1, 2]:
			var choices: Array = combat.unit_choices(state, actor)
			if choices.is_empty() or not (choices[0] is Dictionary):
				continue
			var action_err: String = combat.unit_action(state, actor, choices[0], Vector2.ZERO, int(state.get("revision", 0)), roller)
			if action_err.is_empty():
				acted = true
				break
		if not acted:
			return err
	return "Timed out waiting for shooting phase"

func _test_prepared_training_match() -> void:
	var pt: Script = preload("res://scripts/edition_11/prepared_training.gd")
	var combat: Script = preload("res://scripts/edition_11/combat_scenario.gd")
	var deployment: Script = preload("res://scripts/edition_11/deployment.gd")
	var equipment: Script = preload("res://scripts/edition_11/equipment.gd")

	var p1_selection: Dictionary = {
		"schema_version": 2,
		"faction": "Imperial Knights",
		"category": "incursion",
		"points_limit": 1000,
		"entries": [
			{
				"definition_id": IKEquipment.KNIGHT_CRUSADER,
				"models": 1,
				"copies": 1,
				"enhancement_id": "bearer-of-the-judicants-helm",
				"saved_model_loadouts": [{
					IKEquipment.CRUSADER_PINTLE_FIELD: "questoris-heavy-stubber",
					IKEquipment.CRUSADER_PRIMARY_FIELD: "rapid-fire-battle-cannon-stubber",
					IKEquipment.CRUSADER_CARAPACE_FIELD: "stormspear-rocket-pod",
				}],
			},
			{
				"definition_id": IKEquipment.ARMIGER_HELVERIN,
				"models": 1,
				"copies": 1,
				"saved_model_loadouts": [{IKEquipment.HELVERIN_PINTLE_FIELD: "meltagun"}],
			},
			{
				"definition_id": IKEquipment.ARMIGER_WARGLAIVE,
				"models": 1,
				"copies": 1,
				"saved_model_loadouts": [{IKEquipment.WARGLAIVE_PINTLE_FIELD: "questoris-heavy-stubber"}],
			},
		],
	}
	var p2_selection: Dictionary = {
		"schema_version": 2,
		"faction": "Chaos Knights",
		"category": "incursion",
		"points_limit": 1000,
		"entries": [
			{
				"definition_id": CKEquipment.KNIGHT_DESPOILER,
				"models": 1,
				"copies": 1,
				"enhancement_id": "veil-of-medrengard",
				"saved_model_loadouts": [{
					CKEquipment.DESPOILER_PINTLE_FIELD: "diabolus-heavy-stubber",
					CKEquipment.DESPOILER_LEFT_FIELD: "despoiler-gatling-heavy-darkflamer",
					CKEquipment.DESPOILER_RIGHT_FIELD: "despoiler-battle-heavy-stubber",
					CKEquipment.DESPOILER_CARAPACE_FIELD: "ruinspear-rocket-pod",
				}],
			},
			{
				"definition_id": CKEquipment.WAR_DOG_BRIGAND,
				"models": 1,
				"copies": 1,
				"saved_model_loadouts": [{CKEquipment.BRIGAND_PINTLE_FIELD: "havoc-multi-launcher"}],
			},
		],
	}

	var options: Dictionary = {
		"unit_abilities": true,
		"core_stratagems": true,
		"army_declarations": {
			1: {"warlord": {"unit_index": 2, "model_index": 0}},
			2: {"warlord": {"unit_index": 0, "model_index": 0}},
		},
	}
	var state: Dictionary = pt.initial_state(options, {1: p1_selection, 2: p2_selection}, true)
	var init_err: String = str(state.get("error", ""))
	check(init_err.is_empty(), "Data-free PreparedTraining.initial_state succeeds for Imperial Knights vs Chaos Knights (%s)" % init_err)
	if not init_err.is_empty():
		return

	var content_hash: String = str(state.get("match_manifest", {}).get("content_hash", ""))
	check(content_hash.contains(":Imperial Knights:") and content_hash.contains(":Chaos Knights:"), "PreparedTraining match_manifest content_hash tracks Imperial Knights and Chaos Knights")

	var crusader_id := -1
	var helverin_id := -1
	var warglaive_id := -1
	var despoiler_id := -1
	var brigand_id := -1
	for model_key: Variant in state.get("units", {}).keys():
		var m_id: int = int(model_key)
		var def_id: String = str(state.units[model_key].get("definition_id", ""))
		if def_id == IKEquipment.KNIGHT_CRUSADER: crusader_id = m_id
		elif def_id == IKEquipment.ARMIGER_HELVERIN: helverin_id = m_id
		elif def_id == IKEquipment.ARMIGER_WARGLAIVE: warglaive_id = m_id
		elif def_id == CKEquipment.KNIGHT_DESPOILER: despoiler_id = m_id
		elif def_id == CKEquipment.WAR_DOG_BRIGAND: brigand_id = m_id

	check(crusader_id > 0 and helverin_id > 0 and warglaive_id > 0 and despoiler_id > 0 and brigand_id > 0, "All Imperial Knights and Chaos Knights models materialize cleanly")
	check(bool(state.units[crusader_id].get("imperial_knights_saved_equipment_locked", false)), "Crusader sets imperial_knights_saved_equipment_locked")
	check(bool(state.units[helverin_id].get("imperial_knights_saved_equipment_locked", false)), "Helverin sets imperial_knights_saved_equipment_locked")

	var crusader_ranged_ids: Array = []
	for w_raw: Variant in equipment.inventory(state, crusader_id, false):
		if w_raw is Dictionary:
			crusader_ranged_ids.append(str(w_raw.get("id", "")))
	check(crusader_ranged_ids.has("rapid-fire-battle-cannon") and crusader_ranged_ids.has("stormspear-rocket-pod") and crusader_ranged_ids.has("avenger-gatling-cannon"), "Crusader materializes configured wargear (%s)" % str(crusader_ranged_ids))

	var setup_err: String = _finish_setup_phase(combat, state)
	check(setup_err.is_empty(), "Setup phase completes cleanly (%s)" % setup_err)

	var p1_xs: Array = [-16.0, -14.5, -17.5, -19.0]
	var p1_ys: Array = [-18.0, -10.0, 0.0, 10.0, 18.0]
	var p2_xs: Array = [14.0, 16.0, 18.0, 19.5]
	var p2_ys: Array = [-18.0, -10.0, 0.0, 10.0, 18.0]
	for _deploy_turn in 12:
		if str(state.get("phase", "")) != "deployment":
			break
		var deploy_player: int = deployment.actor(state)
		var current_squad: int = deployment.current(state)
		if current_squad < 0:
			break
		var xs: Array = p1_xs if deploy_player == 1 else p2_xs
		var ys: Array = p1_ys if deploy_player == 1 else p2_ys
		for m_key: Variant in state.get("units", {}).keys():
			if int(state.units[m_key].get("squad", -1)) == current_squad:
				var pos: Vector2 = _find_clear_deploy_pos(deployment, state, deploy_player, int(m_key), xs, ys)
				check(deployment.place(state, deploy_player, int(m_key), pos, int(state.get("revision", 0))).is_empty(), "Deploys model %s cleanly" % str(m_key))
		check(deployment.confirm(state, deploy_player, int(state.get("revision", 0))).is_empty(), "Deployment confirm succeeds for player %d" % deploy_player)

	var fixed_roller: Callable = func() -> int: return 5
	var shoot_err: String = _advance_to_shooting(combat, state, 1, fixed_roller)
	check(shoot_err.is_empty(), "Turn 1 advances cleanly to Player 1 Shooting phase (%s)" % shoot_err)
	if not shoot_err.is_empty():
		return

	state.units[crusader_id].position = Vector2(-12.0, -20.0)
	state.units[brigand_id].position = Vector2(12.0, -20.0)
	var win_err: String = combat.attack_window_error(state, 1, crusader_id, int(state.get("revision", 0)), false)
	check(win_err.is_empty(), "Knight Crusader satisfies Shooting attack window (%s)" % win_err)
	var shoot_res: Dictionary = combat.shoot(state, 1, crusader_id, brigand_id, int(state.get("revision", 0)), true, fixed_roller)
	check(str(shoot_res.get("error", "")).is_empty() and not shoot_res.get("pools", []).is_empty(), "Knight Crusader resolves ranged attack against War Dog Brigand (%s)" % str(shoot_res.get("error", "")))
