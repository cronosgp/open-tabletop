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
const EffectDescriptorEngine = preload("res://scripts/edition_11/effect_descriptor_engine.gd")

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
	_test_prepared_training_match()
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
	check(CKRules.wound_bonus(state, 1, 2) == 0, "Doom legacy Wound branch is guarded after declarative promotion")
	var doom_ctx := {}
	var doom_fired := EffectDescriptorEngine.apply_to_combat(state, 1, 2, 10, false, doom_ctx, {"keywords": {}})
	check(int(doom_ctx.get("wound_modifier", 0)) == 1 and doom_fired.any(func(row: Dictionary) -> bool: return str(row.get("id", "")) == "harbingers-wound"), "Harbingers of Dread Doom authoritative descriptor grants +1 Wound against Battle-shocked target once")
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
	var ability_catalog: Script = preload("res://scripts/edition_11/unit_ability_catalog.gd")
	var pt: Script = preload("res://scripts/edition_11/prepared_training.gd")
	var combat: Script = preload("res://scripts/edition_11/combat_scenario.gd")
	var ork_equip: Script = preload("res://scripts/edition_11/ork_saved_equipment.gd")
	var deployment: Script = preload("res://scripts/edition_11/deployment.gd")
	var equipment: Script = preload("res://scripts/edition_11/equipment.gd")
	var groups: Script = preload("res://scripts/edition_11/defender_groups.gd")
	var attack_plan: Script = preload("res://scripts/edition_11/attack_plan.gd")

	var expected_ck_rules: Dictionary = {
		"knight-despoiler": ["deadly-demise-d6", "super-heavy-walker", "harbingers-of-dread", "damaged-9", "fearsome-aura"],
		"knight-tyrant": ["deadly-demise-d6-plus-two", "super-heavy-walker", "harbingers-of-dread", "damaged-10", "infernal-aegis", "bastion-of-corruption"],
		"knight-desecrator": ["deadly-demise-d6", "super-heavy-walker", "harbingers-of-dread", "damaged-9", "taskmaster", "obsessive-ruthlessness"],
		"knight-rampager": ["deadly-demise-d6", "super-heavy-walker", "harbingers-of-dread", "damaged-9", "frenzied-rampage", "bloodlust"],
		"knight-abominant": ["deadly-demise-d6", "super-heavy-walker", "harbingers-of-dread", "damaged-9", "warp-storms", "vortex-terrors"],
		"knight-ruinator": ["deadly-demise-d6", "super-heavy-walker", "harbingers-of-dread", "damaged-9", "methodical-destruction", "intimidating-haze"],
		"war-dog-executioner": ["deadly-demise-d3", "harbingers-of-dread", "damaged-5", "ck-executioner"],
		"war-dog-stalker": ["deadly-demise-d3", "harbingers-of-dread", "damaged-5", "scouts-6", "stalker"],
		"war-dog-karnivore": ["deadly-demise-d3", "harbingers-of-dread", "damaged-5", "karnivore"],
		"war-dog-brigand": ["deadly-demise-d3", "harbingers-of-dread", "damaged-5", "brigand"],
		"war-dog-huntsman": ["deadly-demise-d3", "harbingers-of-dread", "damaged-5", "daemonic-hunger"],
	}
	for slug: String in expected_ck_rules.keys():
		var actual_raw: Variant = ability_catalog.RULES.get(slug, [])
		var actual: Array = actual_raw if actual_raw is Array else []
		check(actual == expected_ck_rules[slug], "AbilityCatalog lists expected Chaos Knights rules for %s" % slug)

	var p1_selection: Dictionary = {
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
					"ck_despoiler_pintle": "diabolus-heavy-stubber",
					"ck_despoiler_left_arm": "despoiler-gatling-heavy-darkflamer",
					"ck_despoiler_right_arm": "despoiler-battle-heavy-stubber",
					"ck_despoiler_carapace": "ruinspear-rocket-pod",
				}],
			},
			{
				"definition_id": CKEquipment.WAR_DOG_KARNIVORE,
				"models": 1,
				"copies": 1,
				"saved_model_loadouts": [{"ck_karnivore_pintle": "havoc-multi-launcher"}],
			},
			{
				"definition_id": CKEquipment.WAR_DOG_BRIGAND,
				"models": 1,
				"copies": 1,
				"saved_model_loadouts": [{"ck_brigand_pintle": "havoc-multi-launcher"}],
			},
		],
	}
	var boyz_loadouts: Array = [
		{"ork_boyz_nob_loadout": "power-klaw-kombi-rokkit"},
		{"ork_boyz_ranged": "rokkit-launcha"},
	]
	for _i in 8:
		boyz_loadouts.append({"ork_boyz_ranged": "shoota"})
	var p2_selection: Dictionary = {
		"schema_version": 2,
		"faction": "Orks",
		"category": "incursion",
		"points_limit": 1000,
		"entries": [
			{
				"definition_id": ork_equip.BOYZ,
				"models": 10,
				"copies": 1,
				"saved_model_loadouts": [boyz_loadouts],
			},
			{
				"definition_id": ork_equip.TRUKK,
				"models": 1,
				"copies": 1,
				"saved_model_loadouts": [{"ork_trukk_ranged": "rokkit-launcha", "ork_trukk_melee": "grabbin-klaw"}],
			},
			{
				"definition_id": ork_equip.WARBOSS,
				"models": 1,
				"copies": 1,
				"saved_model_loadouts": [{"ork_warboss_melee": "power-klaw", "ork_warboss_ranged": "kombi-skorcha"}],
			},
		],
	}

	check(pt._current_reference_setup({1: p1_selection, 2: p2_selection}, true), "_current_reference_setup recognizes Chaos Knights vs Orks schema v2 pair")
	check(not pt._current_reference_setup({1: p1_selection, 2: {"schema_version": 2, "faction": "Necrons", "entries": []}}, true), "_current_reference_setup preserves legacy_necron_reference=true gate")

	var options: Dictionary = {
		"unit_abilities": true,
		"core_stratagems": true,
		"army_declarations": {
			1: {"warlord": {"unit_index": 0, "model_index": 0}},
			2: {
				"warlord": {"unit_index": 2, "model_index": 0},
				"attachments": [{"leader": {"unit_index": 2, "model_index": 0}, "target_unit_index": 0}],
			},
		},
	}
	var state: Dictionary = pt.initial_state(options, {1: p1_selection, 2: p2_selection}, true)
	var init_err: String = str(state.get("error", ""))
	check(init_err.is_empty(), "Data-free PreparedTraining.initial_state succeeds for Chaos Knights vs Orks (%s)" % init_err)
	if not init_err.is_empty():
		return

	var content_hash: String = str(state.get("match_manifest", {}).get("content_hash", ""))
	check(content_hash.contains(":Chaos Knights:") and content_hash.contains(":Orks:"), "PreparedTraining match_manifest content_hash tracks Chaos Knights and Orks current capabilities")

	var despoiler_id := -1
	var karnivore_id := -1
	var brigand_id := -1
	var warboss_id := -1
	var trukk_id := -1
	var boyz_ids: Array = []
	var units_dict: Dictionary = state.get("units", {})
	for model_key: Variant in units_dict.keys():
		var model_id: int = int(model_key)
		var unit: Dictionary = units_dict[model_key]
		var def_id: String = str(unit.get("definition_id", ""))
		if def_id == CKEquipment.KNIGHT_DESPOILER:
			despoiler_id = model_id
		elif def_id == CKEquipment.WAR_DOG_KARNIVORE:
			karnivore_id = model_id
		elif def_id == CKEquipment.WAR_DOG_BRIGAND:
			brigand_id = model_id
		elif def_id == ork_equip.WARBOSS:
			warboss_id = model_id
		elif def_id == ork_equip.TRUKK:
			trukk_id = model_id
		elif def_id == ork_equip.BOYZ:
			boyz_ids.append(model_id)

	check(despoiler_id > 0 and karnivore_id > 0 and brigand_id > 0, "Chaos Knights units materialize cleanly in data-free PreparedTraining")
	check(warboss_id > 0 and trukk_id > 0 and boyz_ids.size() == 10, "Orks Warboss, 10 Boyz, and Trukk materialize cleanly in data-free PreparedTraining")

	var despoiler: Dictionary = units_dict[despoiler_id]
	var karnivore: Dictionary = units_dict[karnivore_id]
	var brigand: Dictionary = units_dict[brigand_id]
	var warboss: Dictionary = units_dict[warboss_id]
	var trukk: Dictionary = units_dict[trukk_id]

	check(bool(despoiler.get("chaos_knights_saved_equipment_locked", false)), "Knight Despoiler sets chaos_knights_saved_equipment_locked")
	check(bool(karnivore.get("chaos_knights_saved_equipment_locked", false)), "War Dog Karnivore sets chaos_knights_saved_equipment_locked")
	check(bool(brigand.get("chaos_knights_saved_equipment_locked", false)), "War Dog Brigand sets chaos_knights_saved_equipment_locked")
	check(bool(warboss.get("ork_saved_equipment_locked", false)), "Ork Warboss sets ork_saved_equipment_locked")
	check(bool(trukk.get("ork_saved_equipment_locked", false)), "Ork Trukk sets ork_saved_equipment_locked")

	var boyz_all_locked := true
	var boy_nob_ok := false
	var boy_rokkit_ok := false
	var boy_shoota_count := 0
	for boy_id: int in boyz_ids:
		var boy: Dictionary = units_dict[boy_id]
		if not bool(boy.get("ork_saved_equipment_locked", false)):
			boyz_all_locked = false
		if boy.get("ranged_weapons", []).is_empty() or boy.get("melee_weapons", []).is_empty():
			boyz_all_locked = false
		var saved_eq: Dictionary = boy.get("saved_model_equipment", {})
		var idx: int = int(boy.get("saved_equipment_model_index", -1))
		if idx == 0 and str(saved_eq.get("ork_boyz_nob_loadout", "")) == "power-klaw-kombi-rokkit":
			boy_nob_ok = true
		elif idx == 1 and str(saved_eq.get("ork_boyz_ranged", "")) == "rokkit-launcha":
			boy_rokkit_ok = true
		elif idx >= 2 and str(saved_eq.get("ork_boyz_ranged", "")) == "shoota":
			boy_shoota_count += 1
	check(boyz_all_locked and boy_nob_ok and boy_rokkit_ok and boy_shoota_count == 8, "Boyz preserve per-model saved_model_equipment, lock flags, and weapon arrays")

	var despoiler_ranged_ids: Array = []
	for w_raw: Variant in equipment.inventory(state, despoiler_id, false):
		if w_raw is Dictionary:
			despoiler_ranged_ids.append(str(w_raw.get("id", "")))
	check(despoiler_ranged_ids.has("despoiler-gatling-cannon") and despoiler_ranged_ids.has("despoiler-battle-cannon") and despoiler_ranged_ids.has("ruinspear-rocket-pod") and despoiler_ranged_ids.has("diabolus-heavy-stubber"), "Despoiler materializes chosen saved wargear (%s)" % str(despoiler_ranged_ids))
	check(int(groups.profile(state, despoiler_id, false).get("invulnerable_target", 0)) == 4 and int(groups.profile(state, despoiler_id, true).get("invulnerable_target", 0)) == 5, "Veil of Medrengard grants 4++ ranged and 5++ melee invulnerable save on prepared Despoiler")
	check(not despoiler.get("melee_weapons", []).is_empty() and karnivore.get("ranged_weapons", []).size() == 1 and brigand.get("ranged_weapons", []).size() == 3, "Chaos Knights melee and ranged counts match saved wargear")
	check(not warboss.get("ranged_weapons", []).is_empty() and not warboss.get("melee_weapons", []).is_empty(), "Warboss materializes Orks ranged and melee weapons")
	check(not trukk.get("ranged_weapons", []).is_empty() and not trukk.get("melee_weapons", []).is_empty(), "Trukk materializes Orks ranged and melee weapons")

	var squads_dict: Dictionary = state.get("squads", {})
	var warboss_squad_id: int = int(warboss.get("squad", -1))
	var boyz_squad_id: int = int(units_dict[boyz_ids[0]].get("squad", -1))
	var boyz_squad: Dictionary = squads_dict.get(boyz_squad_id, {})
	check(warboss_squad_id == boyz_squad_id and str(warboss.get("attachment_role", "")) == "leader" and bool(boyz_squad.get("attached", false)), "Warboss army declaration attaches Warboss to Boyz squad")

	var setup_err: String = _finish_setup_phase(combat, state)
	check(setup_err.is_empty(), "Setup phase completes cleanly (%s)" % setup_err)
	check(int(state.get("unit_abilities", {}).get("setup_players", []).size()) == 2, "Both players are marked setup-complete before deployment")

	var p1_xs: Array = [-16.0, -14.5, -17.5, -19.0]
	var p1_ys: Array = [-18.0, -12.0, -6.0, 0.0, 6.0, 12.0, 18.0]
	var p2_xs: Array = [14.0, 16.0, 18.0, 19.5]
	var p2_ys: Array = [-18.0, -14.0, -10.0, -6.0, -2.0, 2.0, 6.0, 10.0, 14.0, 18.0]
	var mob_offsets: Array = [
		Vector2(0.0, 0.0), Vector2(1.85, 0.0), Vector2(3.7, 0.0), Vector2(5.55, 0.0),
		Vector2(0.0, 1.85), Vector2(1.85, 1.85), Vector2(3.7, 1.85), Vector2(5.55, 1.85),
		Vector2(0.0, 3.7), Vector2(1.85, 3.7), Vector2(3.7, 3.7),
	]
	for _deploy_turn in 16:
		if str(state.get("phase", "")) != "deployment":
			break
		var deploy_player: int = deployment.actor(state)
		var current_squad: int = deployment.current(state)
		if current_squad < 0:
			break
		var squad_models: Array = []
		for m_key: Variant in state.get("units", {}).keys():
			var m_id: int = int(m_key)
			if int(state.units[m_key].get("squad", -1)) == current_squad and int(state.units[m_key].get("wounds", 0)) > 0:
				squad_models.append(m_id)
		squad_models.sort()
		if current_squad == boyz_squad_id:
			var anchor: Vector2 = Vector2(13.0, -14.0)
			var anchor_found := false
			for ax: float in [12.0, 13.0, 14.0, 15.0]:
				for ay_int: int in range(-19, 17, 2):
					var ay: float = float(ay_int)
					var probe_state := state.duplicate(true)
					var ok := true
					for idx: int in squad_models.size():
						var cand: Vector2 = Vector2(ax, ay) + mob_offsets[idx]
						if not deployment.place(probe_state, deploy_player, squad_models[idx], cand, int(probe_state.get("revision", 0))).is_empty():
							ok = false
							break
					if ok:
						anchor = Vector2(ax, ay)
						anchor_found = true
						break
				if anchor_found:
					break
			check(anchor_found, "Found valid non-overlapping coherent anchor for Boyz+Warboss")
			for idx: int in squad_models.size():
				var place_err: String = deployment.place(state, deploy_player, squad_models[idx], anchor + mob_offsets[idx], int(state.get("revision", 0)))
				check(place_err.is_empty(), "Boyz+Warboss model %d deploys cleanly (%s)" % [squad_models[idx], place_err])
		else:
			var xs: Array = p1_xs if deploy_player == 1 else p2_xs
			var ys: Array = p1_ys if deploy_player == 1 else p2_ys
			for m_id: int in squad_models:
				var pos: Vector2 = _find_clear_deploy_pos(deployment, state, deploy_player, m_id, xs, ys)
				var place_err: String = deployment.place(state, deploy_player, m_id, pos, int(state.get("revision", 0)))
				check(place_err.is_empty(), "Model %d deploys cleanly (%s)" % [m_id, place_err])
		var confirm_err: String = deployment.confirm(state, deploy_player, int(state.get("revision", 0)))
		check(confirm_err.is_empty(), "Deployment confirm succeeds for player %d squad %d (%s)" % [deploy_player, current_squad, confirm_err])
	check(str(state.get("phase", "")) in ["pre_battle", "start_turn", "command"], "Confirmed deployment transitions cleanly out of deployment (%s)" % str(state.get("phase", "")))

	var fixed_roller: Callable = func() -> int: return 5
	var shoot_phase_err: String = _advance_to_shooting(combat, state, 1, fixed_roller)
	check(shoot_phase_err.is_empty(), "Turn 1 advances cleanly to Player 1 Shooting phase (%s)" % shoot_phase_err)
	if not shoot_phase_err.is_empty():
		return

	# Ensure clear unobstructed sightline and weapon range for the shooting attack check.
	state.units[despoiler_id].position = Vector2(-12.0, -20.0)
	state.units[trukk_id].position = Vector2(12.0, -20.0)
	var shoot_err: String = combat.attack_window_error(state, 1, despoiler_id, int(state.get("revision", 0)), false)
	check(shoot_err.is_empty(), "Knight Despoiler satisfies Shooting attack window (%s)" % shoot_err)
	var shoot_result: Dictionary = combat.shoot(state, 1, despoiler_id, trukk_id, int(state.get("revision", 0)), true, fixed_roller)
	check(str(shoot_result.get("error", "")).is_empty(), "Despoiler resolves ranged attack against Ork Trukk (%s)" % str(shoot_result.get("error", "")))
	check(not shoot_result.get("pools", []).is_empty(), "Despoiler ranged attack produces resolved weapon pools")

	# Put Warboss and Brigand in engagement range on a scratch copy to validate Orks AttackPlan weapon resolution cleanly.
	var melee_state: Dictionary = state.duplicate(true)
	melee_state.phase = "fight"
	melee_state.active = 2
	melee_state.units[warboss_id].position = Vector2(0.0, 0.0)
	melee_state.units[brigand_id].position = Vector2(3.0, 0.0)
	var warboss_melee: Dictionary = warboss.melee_weapons[0]
	var warboss_profile_key: String = str(warboss_melee.profiles.keys()[0])
	var warboss_profile: Dictionary = warboss_melee.profiles[warboss_profile_key]
	var warboss_attacks: int = int(warboss_profile.get("attacks", 1)) if str(warboss_profile.get("attacks", 1)).is_valid_int() else 1
	var ork_plan: Dictionary = attack_plan.prepare(melee_state, warboss_squad_id, true, [{
		"model": warboss_id,
		"target": int(melee_state.units[brigand_id].squad),
		"amount": warboss_attacks,
		"weapon": str(warboss_melee.id),
		"profile": warboss_profile_key,
	}], false)
	check(str(ork_plan.get("error", "")).is_empty(), "Ork Warboss AttackPlan resolves materialized melee profile against War Dog Brigand (%s)" % str(ork_plan.get("error", "")))
