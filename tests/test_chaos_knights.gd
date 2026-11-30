extends SceneTree
## Focused local checks for Chaos Knights 11e profiles (11/11), Harbingers of Dread,
## Traitoris Lance, saved equipment + Despoiler gun surcharges, RandomStat Rapid Fire,
## Anti-Titanic, combat modifiers, and 11e army legality.
const Catalog = preload("res://scripts/implemented_army_catalog.gd")
const Capabilities = preload("res://scripts/edition_11/army_capabilities.gd")
const CKProfiles = preload("res://scripts/edition_11/current_reference_chaos_knights_profiles.gd")
const CKEquipment = preload("res://scripts/edition_11/chaos_knights_saved_equipment.gd")
const CKRules = preload("res://scripts/edition_11/chaos_knights_rules.gd")
const SavedEquipment = preload("res://scripts/edition_11/saved_equipment_profiles.gd")
const ArmyLegality = preload("res://scripts/edition_11/army_legality.gd")
const DetachmentCatalog = preload("res://scripts/edition_11/detachment_catalog.gd")
const Attacks = preload("res://scripts/edition_11/attack_sequence.gd")
const Groups = preload("res://scripts/edition_11/defender_groups.gd")
const Stratagems = preload("res://scripts/edition_11/stratagems.gd")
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
	_test_dread_and_traitoris_lance()
	_test_attack_rules_and_abilities()
	_test_chaos_knights_legality()
	print("Chaos Knights 11e checks: %d failures" % failures)
	quit(0 if failures == 0 else 1)

func _test_catalog_and_pricing() -> void:
	var catalog := Catalog.new()
	check(catalog.select_edition("11e").is_empty(), "11e catalog selects cleanly with Chaos Knights")
	var ck_units: Array = catalog.catalog.units.filter(func(u: Dictionary) -> bool: return u.get("faction", "") == "Chaos Knights")
	check(ck_units.size() == 11, "All 11 Chaos Knights App v1.2 datasheets are admitted (got %d)" % ck_units.size())
	catalog.free()

	var two_despoilers := {
		"schema_version": 2,
		"faction": "Chaos Knights",
		"category": "incursion",
		"points_limit": 1000,
		"entries": [{"definition_id": CKEquipment.KNIGHT_DESPOILER, "models": 1, "copies": 2}],
	}
	var rep := Capabilities.admit(two_despoilers, Capabilities.MATCH_UNIT_CAP)
	check(rep.error.is_empty() and int(rep.get("total", 0)) == 750, "Despoiler tiered pricing charges 360 + 390 = 750 pts (got %d, err=%s)" % [int(rep.get("total", 0)), str(rep.error)])

func _test_saved_equipment_and_surcharges() -> void:
	var gatling_battle := {
		CKEquipment.DESPOILER_PINTLE_FIELD: "diabolus-heavy-stubber",
		CKEquipment.DESPOILER_LEFT_FIELD: "despoiler-gatling-heavy-darkflamer",
		CKEquipment.DESPOILER_RIGHT_FIELD: "despoiler-battle-heavy-stubber",
		CKEquipment.DESPOILER_CARAPACE_FIELD: "ruinspear-rocket-pod",
	}
	check(SavedEquipment.supports(CKEquipment.KNIGHT_DESPOILER), "SavedEquipment recognizes Chaos Knights")
	check(SavedEquipment.valid_saved_loadout(CKEquipment.KNIGHT_DESPOILER, gatling_battle, 1), "Validates Despoiler double-gun carapace loadout")
	check(SavedEquipment.points_for_loadout(CKEquipment.KNIGHT_DESPOILER, gatling_battle, 1) == 35, "Despoiler charges +25 gatling + +10 battle cannon = 35 pts")

	var list := Roster.new_list("11e", "Chaos Knights", "incursion", 1000)
	list.name = "CK Test"
	list.entries.append({
		"unit_id": CKEquipment.KNIGHT_DESPOILER,
		"name": "Knight Despoiler",
		"edition": "11e",
		"faction": "Chaos Knights",
		"role": "Other units",
		"models": 1,
		"cost": 360,
		"copies": 1,
		"copy_instance_ids": ["copy-0"],
		"source_digest": CKProfiles.digest(),
		"model_equipment_by_id": {"copy-0:model:0": gatling_battle},
	})
	var res := ArmyLegality.evaluate_draft(list, {"detachment_id": "traitoris-lance"})
	check(bool(res.get("valid", false)) and int(res.get("report", {}).get("total", 0)) == 395, "Draft evaluation applies Despoiler +35 wargear surcharge (360+35=395)")

	var unit_probe := {"keywords": ["CHAOS KNIGHTS", "TITANIC"]}
	SavedEquipment.prepare(unit_probe, CKEquipment.KNIGHT_DESPOILER, gatling_battle, 1, 0)
	check(bool(unit_probe.get("chaos_knights_saved_equipment_locked", false)) and unit_probe.get("ranged_weapons", []).size() == 6 and unit_probe.get("melee_weapons", []).size() == 1, "Prepare materializes exact configured Despoiler ranged/melee weapons and lock flag")

func _test_dread_and_traitoris_lance() -> void:
	var state := {
		"turn": 1,
		"phase": "command",
		"detachments": {0: CKRules.DETACHMENT_ID},
		"squads": {
			1: {"owner": 0, "starting_strength": 1, "battle_shocked": false, "stats": {"toughness": 11, "save_target": 3, "invulnerable_target": 5}},
			2: {"owner": 1, "starting_strength": 5, "battle_shocked": true},
		},
		"units": {
			10: {"owner": 0, "squad": 1, "definition_id": CKEquipment.KNIGHT_DESPOILER, "position": Vector2.ZERO, "radius": 3.346, "wounds": 26, "max_wounds": 26, "on_battlefield": true, "keywords": ["CHAOS KNIGHTS", "CHARACTER", "TITANIC"], "enhancement": "veil-of-medrengard"},
			20: {"owner": 1, "squad": 2, "definition_id": "40kdc:11e:adeptus-astartes:intercessor-squad", "position": Vector2(10.0, 0.0), "radius": 0.63, "wounds": 2, "max_wounds": 2, "on_battlefield": true, "keywords": ["INFANTRY"]},
		},
	}
	check(CKRules.active_dread_abilities(state, 0) == ["deathly-terror"], "Deathly Terror starts active from turn 1")
	check(CKRules.enemy_leadership_penalty(state, 2) == 1, "Deathly Terror worsens enemy Leadership by 1 within 9 inches")
	check(CKRules.select_dread_ability(state, 0, "dominion", 1).get("error", "").is_empty(), "Selects Dominion Dread in Battle Round 1")
	check(CKRules.select_dread_ability(state, 0, "despair", 1).get("error", "").is_empty(), "Paragons/Dread stacks Despair")
	check(CKRules.enemy_leadership_penalty(state, 2) == 2, "Despair + Dominion extends 12 inch range and stacks -2 Leadership")
	check(CKRules.select_dread_ability(state, 0, "doom", 1).get("error", "").is_empty(), "Selects Doom Dread")
	check(CKRules.wound_bonus(state, 1, 2) == 1, "Doom grants +1 Wound against Battle-shocked target")
	check(Groups.profile(state, 10, false).invulnerable_target == 4 and Groups.profile(state, 10, true).invulnerable_target == 5, "Veil of Medrengard grants 4++ ranged and 5++ melee")

func _test_attack_rules_and_abilities() -> void:
	# Rapid Fire D6+3 + Anti-Titanic 4+
	var battle_cannon: Dictionary = CKProfiles.profile("knight-despoiler").ranged[5].profiles.standard
	var rf_res := Attacks.generate_attacks(battle_cannon, {"rapid_fire_active": true, "weapon_count": 1, "distance_inches": 12.0, "target_model_count": 5}, func() -> int: return 4)
	check(rf_res.get("error", "").is_empty() and int(rf_res.get("count", 0)) == 15, "Despoiler battle cannon evaluates Rapid Fire D6+3 + Blast cleanly (4+3 + 4+3 + 1 = 15)")

	var gheiststrike: Dictionary = CKProfiles.profile("knight-tyrant").ranged[4].profiles.standard
	var val_err := Attacks._validate(gheiststrike, {"toughness": 11, "save_target": 3, "invulnerable_target": 5, "wounds_per_model": 26, "remaining_wounds": [26]}, {"weapon_count": 1, "target_keywords": ["TITANIC", "VEHICLE"], "target_model_count": 1, "distance_inches": 24.0, "benefit_of_cover": false})
	check(val_err.is_empty(), "Gheiststrike Missile Anti-Titanic 4+ validates cleanly: " + val_err)

	var state := {
		"phase": "movement",
		"turn": 1,
		"squads": {
			1: {"owner": 0, "starting_strength": 1, "charged": true},
			2: {"owner": 1, "starting_strength": 1},
		},
		"units": {
			10: {"owner": 0, "squad": 1, "definition_id": CKEquipment.WAR_DOG_KARNIVORE, "position": Vector2.ZERO, "radius": 1.968, "wounds": 14, "max_wounds": 14, "on_battlefield": true, "keywords": ["CHAOS KNIGHTS", "WAR DOG", "VEHICLE", "WALKER"]},
			11: {"owner": 0, "squad": 1, "definition_id": "40kdc:11e:chaos-knights:knight-rampager", "position": Vector2(4.0, 0.0), "radius": 3.346, "wounds": 26, "max_wounds": 26, "on_battlefield": true, "keywords": ["CHAOS KNIGHTS", "TITANIC", "CHARACTER"]},
			20: {"owner": 1, "squad": 2, "definition_id": "40kdc:11e:adeptus-astartes:gladiator-lancer", "position": Vector2(18.0, 0.0), "radius": 2.0, "wounds": 12, "max_wounds": 12, "on_battlefield": true, "keywords": ["VEHICLE"]},
		},
	}
	check(Stratagems.open_roll(state, 0, 1, "after_charge_roll", [2, 2]), "Karnivore opens Charge re-roll window")
	check(CKRules.bloodlust_devastating_wounds(state, 1, true), "Knight Rampager Bloodlust grants melee Devastating Wounds on Charge")
	state.units[10].definition_id = CKEquipment.WAR_DOG_HUNTSMAN
	check(CKRules.wound_reroll(state, 1, 2) == "all", "War Dog Huntsman re-rolls Wounds against Vehicle")

func _test_chaos_knights_legality() -> void:
	var det := DetachmentCatalog.detachment_for("Chaos Knights", "traitoris-lance")
	check(det.get("id", "") == "traitoris-lance" and int(det.get("dp", 0)) == 2 and det.get("force_dispositions", []) == ["purge-the-foe"], "DetachmentCatalog exposes Traitoris Lance (2 DP, Purge the Foe)")

	var valid_ck := {
		"schema_version": 2,
		"faction": "Chaos Knights",
		"category": "incursion",
		"points_limit": 1000,
		"entries": [
			{"definition_id": CKEquipment.KNIGHT_DESPOILER, "models": 1, "copies": 1, "enhancement_id": "veil-of-medrengard"},
			{"definition_id": CKEquipment.WAR_DOG_KARNIVORE, "models": 1, "copies": 2},
			{"definition_id": CKEquipment.WAR_DOG_BRIGAND, "models": 1, "copies": 2},
		],
	}
	var res := ArmyLegality.evaluate_selection(valid_ck, {"detachment_id": "traitoris-lance"})
	check(bool(res.get("valid", false)), "Valid Chaos Knights Incursion list (Despoiler + Veil + 4 War Dogs = 955 pts) passes: %s" % str(res.get("errors", [])))

	var war_dogs_only := {
		"schema_version": 2,
		"faction": "Chaos Knights",
		"category": "incursion",
		"points_limit": 1000,
		"entries": [{"definition_id": CKEquipment.WAR_DOG_STALKER, "models": 1, "copies": 2}],
	}
	var no_char := ArmyLegality.evaluate_selection(war_dogs_only, {"detachment_id": "traitoris-lance"})
	check(not bool(no_char.get("valid", false)), "Chaos Knights list without a Character Titanic Knight fails Warlord check")
