extends SceneTree
## Focused checks for the Astra Militarum datasheet unit-ability layer.
const Abilities = preload("res://scripts/edition_11/astra_militarum_unit_abilities.gd")
const Rules = preload("res://scripts/edition_11/astra_militarum_rules.gd")
const Capabilities = preload("res://scripts/edition_11/capabilities.gd")

const REFERENCE_PATH := "res://data/edition_11/astra_militarum_reference_profiles.json"

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func _state() -> Dictionary:
	return {
		"units": {},
		"squads": {},
		"turn": 1,
		"phase": "shooting",
		"battle_round": 1,
		"active": 1,
		"astra_militarum": {"enabled": true, "orders": {}},
	}

func _add(state: Dictionary, id: int, squad: int, owner: int, slug: String, position: Vector2,
		keywords: Array, wounds: int = 1, movement: int = 6) -> void:
	state.units[id] = {
		"definition_id": "40kdc:11e:astra-militarum:" + slug,
		"squad": squad,
		"owner": owner,
		"wounds": wounds,
		"max_wounds": wounds,
		"position": position,
		"base": {"radius_inches": 1.0},
		"keywords": keywords,
		"movement": movement,
		"melee_weapons": [{"id": "test-blade"}],
		"ranged_weapons": [{"id": "test-gun"}],
	}
	if not state.squads.has(squad):
		state.squads[squad] = {
			"owner": owner, "starting_strength": 1, "attached": false, "name": slug,
		}

func _astra() -> Array:
	return ["ASTRA MILITARUM", "INFANTRY"]

func run() -> void:
	test_capability_source_parity()
	test_order_range_and_limit()
	test_daring_recon_and_flak_battery()
	test_wyvern_suppression()
	test_earthshaker_and_shooting_reset()
	test_sentinel_and_jungle_fighters()
	test_armoured_spearhead()
	test_shadowsword_and_punisher()
	test_bullgryn_and_regimental_standard()
	test_primaris_psyker()
	test_kasrkin_melta_mine()
	test_summary_execution()
	test_called_shots_and_deathstrike()
	test_scions_storm_troopers()
	test_aegis_defence_line()
	test_final_duty_and_tough_to_kill()
	test_rules_delegation()
	print("Astra Militarum datasheet ability checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)

func test_capability_source_parity() -> void:
	var document: Variant = JSON.parse_string(FileAccess.get_file_as_string(REFERENCE_PATH))
	check(document is Dictionary, "Reference profiles load")
	var profiles: Dictionary = (document as Dictionary).get("profiles", {})
	var source_slugs := {}
	for key: Variant in profiles:
		var profile: Dictionary = profiles[key]
		for rule: Variant in profile.get("supported_rule_ids", []):
			source_slugs[str(rule)] = true
	var seen := {}
	for capability: String in Rules.DATASHEET_CAPABILITIES:
		check(not seen.has(capability), "Datasheet capability is unique: %s" % capability)
		seen[capability] = true
		check(source_slugs.has(capability), "Datasheet capability is in the source profile: %s" % capability)
	check(Rules.DATASHEET_CAPABILITIES.size() >= 100, "Every non-core datasheet slug is listed")
	check(Capabilities.supported("voice-of-command"), "Voice of Command remains registry-supported")

func test_order_range_and_limit() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "leman-russ-commander", Vector2.ZERO, ["ASTRA MILITARUM", "VEHICLE", "OFFICER"])
	check(Abilities.order_range_inches(state, 1) == 12.0, "Vox-net extends Orders to 12\"")
	_add(state, 2, 2, 1, "cadian-command-squad", Vector2(2, 0), ["ASTRA MILITARUM", "INFANTRY", "OFFICER"])
	check(Abilities.order_range_inches(state, 2) == 24.0, "Master Vox extends Orders to 24\"")
	_add(state, 3, 3, 1, "militarum-tempestus-command-squad", Vector2(4, 0), ["ASTRA MILITARUM", "INFANTRY", "OFFICER"])
	check(Abilities.order_limit(state, 3, 1) == 2, "Command Rod allows two Orders")
	state = _state()
	_add(state, 1, 1, 1, "krieg-command-squad", Vector2.ZERO, ["ASTRA MILITARUM", "INFANTRY", "OFFICER"])
	check(Abilities.servo_scribes_available(state, 1), "Servo-scribes starts available")
	check(bool(Abilities.servo_scribes_extra_order(state, 1).get("ok", false)), "Servo-scribes grants one extra Order")
	check(not Abilities.servo_scribes_available(state, 1), "Servo-scribes is once per battle")
	state = _state()
	_add(state, 1, 1, 1, "kasrkin", Vector2.ZERO, _astra())
	check(bool(Abilities.warrior_elite_order(state, 1, "take-aim").get("ok", false)), "Warrior Elite grants a free Order")
	Rules.start_command(state)
	check(Abilities.warrior_elite_active_order(state, 1) == "", "Warrior Elite expires at the next Command phase")
	state = _state()
	_add(state, 1, 1, 1, "cadian-recon-squad", Vector2.ZERO, _astra())
	check(bool(Abilities.set_up_vox_relay_beacon(state, 1, Vector2(2, 0)).get("ok", false)), "Vox-relay Beacon can be set up")
	check(Abilities.vox_relay_beacon_in_range(state, 1), "A Regiment unit within 6\" of a Beacon is in range")
	_add(state, 2, 2, 2, "ork-boys", Vector2(2, 0), ["ORK", "INFANTRY"])
	Abilities.end_phase(state)
	check(not Abilities.vox_relay_beacon_in_range(state, 1), "A contested Beacon is removed at the end of a phase")

func test_daring_recon_and_flak_battery() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "scout-sentinels", Vector2.ZERO, ["ASTRA MILITARUM", "VEHICLE"])
	_add(state, 2, 2, 1, "cadian-shock-troops", Vector2(1, 0), _astra())
	_add(state, 3, 3, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(bool(Abilities.daring_recon_mark(state, 1, 3).get("ok", false)), "Daring Recon marks a visible target within 18\"")
	check(Abilities.hit_reroll(state, 2, 2, 3, false, {}) == "ones", "Daring Recon re-rolls Hit rolls of 1 for friendly Astra Militarum")
	state = _state()
	_add(state, 1, 1, 1, "hydra", Vector2.ZERO, ["ASTRA MILITARUM", "VEHICLE"])
	_add(state, 2, 2, 2, "jump-squad", Vector2(12, 0), ["ADEPTUS ASTARTES", "INFANTRY", "FLY"])
	check(Abilities.hit_reroll(state, 1, 1, 2, false, {}) == "failed", "Flak Battery re-rolls the Hit roll against FLY")

func test_wyvern_suppression() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "wyvern", Vector2.ZERO, ["ASTRA MILITARUM", "VEHICLE"])
	_add(state, 2, 2, 2, "ork-boys", Vector2(12, 0), ["ORK", "INFANTRY"])
	check(bool(Abilities.suppression_bombardment(state, 1, 2).get("ok", false)), "Suppression Bombardment marks an Infantry target")
	check(Abilities.is_suppressed(state, 2), "Suppressed state is recorded")
	check(Abilities.defender_hit_modifier(state, 2, false) == -1, "Suppressed targets suffer -1 to Hit")
	state = _state()
	_add(state, 1, 1, 1, "wyvern", Vector2.ZERO, ["ASTRA MILITARUM", "VEHICLE"])
	_add(state, 2, 2, 2, "battlewagon", Vector2(12, 0), ["ORK", "VEHICLE"])
	check(not bool(Abilities.suppression_bombardment(state, 1, 2).get("ok", false)), "Suppression Bombardment rejects VEHICLE")

func test_earthshaker_and_shooting_reset() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "basilisk", Vector2.ZERO, ["ASTRA MILITARUM", "VEHICLE"])
	_add(state, 2, 2, 2, "ork-boys", Vector2(20, 0), ["ORK", "INFANTRY"])
	check(bool(Abilities.earthshaker_rounds(state, 1, 2).get("ok", false)), "Earthshaker Rounds shakes Infantry")
	check(Abilities.move_penalty(state, 2) == -2.0, "Shaken units subtract 2\" from Move")
	check(Abilities.charge_modifier(state, 2) == -2, "Shaken units subtract 2 from Charge rolls")
	Abilities.start_shooting_phase(state, 1)
	check(not Abilities.is_shaken(state, 2), "Shaken clears at the start of the next Shooting phase")
	check(Abilities.move_penalty(state, 2) == 0.0, "Cleared Shaken no longer affects Move")

func test_sentinel_and_jungle_fighters() -> void:
	var state := _state()
	state.phase = "fight"
	_add(state, 1, 1, 1, "armoured-sentinels", Vector2.ZERO, ["ASTRA MILITARUM", "VEHICLE"])
	_add(state, 2, 2, 2, "dreadnought", Vector2(12, 0), ["ADEPTUS ASTARTES", "VEHICLE"])
	check(Abilities.wound_reroll(state, 1, 1, 2, false) == "failed", "Mobile Hunter-killers re-rolls Wounds vs VEHICLE")
	state = _state()
	state.phase = "fight"
	_add(state, 1, 1, 1, "catachan-jungle-fighters", Vector2.ZERO, ["ASTRA MILITARUM", "INFANTRY"])
	state.squads[1]["charged"] = true
	_add(state, 2, 2, 2, "ork-boys", Vector2(2, 0), ["ORK", "INFANTRY"])
	check(Abilities.attacker_wound_modifier(state, 1, 1, 2, true) == 1, "Jungle Fighters add +1 to Wound after a Charge")

func test_armoured_spearhead() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "leman-russ-battle-tank", Vector2.ZERO, ["ASTRA MILITARUM", "VEHICLE"])
	_add(state, 2, 2, 2, "ork-boys", Vector2(10, 0), ["ORK", "INFANTRY"])
	check(Abilities.hit_reroll(state, 1, 1, 2, false, {}) == "ones", "Armoured Spearhead re-rolls Hit rolls of 1")
	state.mission = {"objectives": [{"kind": "marker", "position": Vector2(10, 0), "controller": 2}]}
	check(Abilities.hit_reroll(state, 1, 1, 2, false, {}) == "failed", "Armoured Spearhead re-rolls the Hit roll at an objective you do not control")

func test_shadowsword_and_punisher() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "shadowsword", Vector2.ZERO, ["ASTRA MILITARUM", "VEHICLE", "TITANIC"])
	_add(state, 2, 2, 2, "dreadnought", Vector2(24, 0), ["ADEPTUS ASTARTES", "VEHICLE"])
	var volcano := {"name": "Volcano cannon", "strength": 16, "ap": -5, "damage": 12, "keywords": {}}
	Abilities.apply_weapon_bonuses(state, 1, 1, 2, false, volcano)
	check(bool(volcano.keywords.get("devastating-wounds", false)), "Titan-killer grants Devastating Wounds vs VEHICLE")
	var state2 := _state()
	_add(state2, 1, 1, 1, "leman-russ-punisher", Vector2.ZERO, ["ASTRA MILITARUM", "VEHICLE"])
	_add(state2, 2, 2, 2, "ork-boys", Vector2(24, 0), ["ORK", "INFANTRY"])
	var gatling := {"name": "Punisher gatling cannon", "strength": 5, "ap": 0, "damage": 1, "keywords": {}}
	Abilities.apply_weapon_bonuses(state2, 1, 1, 2, false, gatling)
	check(bool(gatling.keywords.get("devastating-wounds", false)), "Mow Down the Enemy grants Devastating Wounds vs Infantry")

func test_bullgryn_and_regimental_standard() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "bullgryn-squad", Vector2.ZERO, ["ASTRA MILITARUM", "INFANTRY"])
	state.units[1]["am_secondary"] = "brute-shield"
	check(Abilities.invulnerable_save_override(state, state.units[1], false) == 4, "Brute Shield grants a 4+ invulnerable save")
	check(Abilities.damage_reduction(state, 1, "normal") == 1, "Wall of Muscle subtracts 1 Damage")
	state.units[1]["am_secondary"] = "slabshield"
	check(Abilities.slabshield_wounds(state, 1) == 4, "Slabshield sets Bullgryn Wounds to 4")
	state = _state()
	_add(state, 1, 1, 1, "cadian-command-squad", Vector2.ZERO, ["ASTRA MILITARUM", "INFANTRY", "OFFICER"])
	check(Abilities.oc_bonus(state, 1) == 1, "Regimental Standard adds 1 Objective Control")

func test_primaris_psyker() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "primaris-psyker", Vector2.ZERO, ["ASTRA MILITARUM", "INFANTRY", "PSYKER", "OFFICER"])
	_add(state, 2, 1, 1, "cadian-shock-troops", Vector2(2, 0), _astra())
	state.squads[1]["attached"] = true
	state.units[1]["attachment_role"] = "leader"
	state.units[2]["attachment_role"] = "bodyguard"
	var fnp: Array = Abilities.feels_no_pain_for_unit(state, state.units[2])
	check(fnp.size() == 1 and int(fnp[0].get("target", 0)) == 4 and str(fnp[0].get("against", "")) == "psychic", "Malign Wardings grants Feel No Pain 4+ against Psychic Attacks")
	state.phase = "shooting"
	state.active = 2
	var failed := Abilities.psychic_barrier(state, 1, func() -> int: return 3, func() -> int: return 1)
	check(int(failed.get("mortal_wounds", 0)) == 3, "Psychic Barrier inflicts D3 mortal wounds on a 1")
	state = _state()
	_add(state, 1, 1, 1, "primaris-psyker", Vector2.ZERO, ["ASTRA MILITARUM", "INFANTRY", "PSYKER", "OFFICER"])
	state.phase = "shooting"
	state.active = 2
	var passed := Abilities.psychic_barrier(state, 1, func() -> int: return 1, func() -> int: return 2)
	check(int(passed.get("invulnerable", 0)) == 4, "Psychic Barrier grants a 4+ invulnerable save on a 2+")
	check(Abilities.invulnerable_save_override(state, state.units[1], false) == 4, "Psychic Barrier is exposed through the save hook")

func test_kasrkin_melta_mine() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "kasrkin", Vector2.ZERO, _astra())
	_add(state, 2, 2, 2, "battlewagon", Vector2(2, 0), ["ORK", "VEHICLE"])
	var result := Abilities.melta_mine(state, 1, 2, func() -> int: return 2)
	check(int(result.get("mortal_wounds", 0)) == 4, "Melta Mine inflicts 2D3 mortal wounds on a VEHICLE")
	var again := Abilities.melta_mine(state, 1, 2, func() -> int: return 2)
	check(not bool(again.get("ok", false)), "Melta Mine is once per battle")

func test_summary_execution() -> void:
	var state := _state()
	state.phase = "command"
	_add(state, 1, 1, 1, "commissar", Vector2.ZERO, ["ASTRA MILITARUM", "INFANTRY", "CHARACTER", "OFFICER"])
	_add(state, 2, 2, 1, "cadian-shock-troops", Vector2(2, 0), _astra(), 2)
	state.squads[2]["starting_strength"] = 2
	state.squads[2]["battle_shocked"] = true
	check(bool(Abilities.summary_execution(state, 1, 2).get("ok", false)), "Summary Execution resolves on a Battle-shocked Infantry unit")
	check(not bool(state.squads[2].get("battle_shocked", true)), "Summary Execution clears Battle-shock")
	state.squads[2]["battle_shocked"] = true
	check(not bool(Abilities.summary_execution(state, 1, 2).get("ok", false)), "Summary Execution is once per battle round")

func test_called_shots_and_deathstrike() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "rogal-dorn-commander", Vector2.ZERO, ["ASTRA MILITARUM", "VEHICLE", "OFFICER"])
	var called := Abilities.called_shots(state, 1)
	check(bool(called.get("ok", false)), "Called Shots activates when selected to shoot")
	check(Abilities.free_damage_reroll(state, 1, 2, false), "Called Shots exposes one damage re-roll")
	check(int(called.get("wound_rerolls", 0)) == 1, "Called Shots exposes one Wound re-roll")
	state = _state()
	_add(state, 1, 1, 1, "deathstrike", Vector2.ZERO, ["ASTRA MILITARUM", "VEHICLE"])
	check(bool(Abilities.designate_deathstrike_target(state, 1, Vector2(30, 0)).get("ok", false)), "Deathstrike Missile places a target marker")
	_add(state, 2, 2, 2, "ork-boys", Vector2(30, 0), ["ORK", "INFANTRY"])
	state.turn = 2
	state.squads[1]["move_type"] = "stationary"
	check(2 in Abilities.plasma_warhead_targets(state, 1), "Plasma Warhead resolves against units near the marker")

func test_scions_storm_troopers() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "tempestus-scions", Vector2.ZERO, ["ASTRA MILITARUM", "INFANTRY"])
	_add(state, 2, 2, 2, "ork-boys", Vector2(10, 0), ["ORK", "INFANTRY"])
	state.mission = {"objectives": [{"kind": "marker", "position": Vector2(10, 0), "controller": 2}]}
	check(Abilities.wound_reroll(state, 1, 1, 2, false) == "failed", "Storm Troopers re-roll the Wound roll vs objective holders")

func test_aegis_defence_line() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "aegis-defence-line", Vector2.ZERO, ["ASTRA MILITARUM", "FORTIFICATION"])
	_add(state, 2, 2, 1, "cadian-shock-troops", Vector2(20, 0), _astra())
	_add(state, 3, 3, 2, "ork-boys", Vector2(3, 2), ["ORK", "INFANTRY"])
	check(Abilities.emplacement_platform_allows(state, 2), "Emplacement Platform allows Astra Militarum Infantry")
	check(Abilities.reinforced_cover_applies(state, 2, "aegis-defence-line"), "Reinforced Cover applies from the Aegis")
	check(Abilities.defence_line_invulnerable_save(state, 2, "aegis-defence-line") == 4, "Defence Line grants a 4+ invulnerable save")
	check(Abilities.fortification_engagement_penalty(state, 3, false, false) == -1, "Fortification imposes -1 to ranged Hit rolls")
	check(Abilities.fortification_engagement_penalty(state, 3, false, true) == 0, "Pistols ignore the Fortification penalty")

func test_final_duty_and_tough_to_kill() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "krieg-heavy-weapons-squad", Vector2.ZERO, ["ASTRA MILITARUM", "INFANTRY"])
	_add(state, 2, 1, 1, "krieg-heavy-weapons-squad", Vector2(2, 0), ["ASTRA MILITARUM", "INFANTRY"])
	state.units[2]["model_role"] = "Fire Coordinator"
	var duty := Abilities.final_duty(state, 1, 1, func() -> int: return 3)
	check(bool(duty.get("shoot", false)), "Final Duty lets a destroyed gunner shoot on a 3+")
	state = _state()
	_add(state, 1, 1, 1, "lord-marshal-dreir", Vector2.ZERO, ["ASTRA MILITARUM", "INFANTRY", "CHARACTER"], 0)
	var revived := Abilities.tough_to_kill(state, 1, func() -> int: return 2, func() -> int: return 3)
	check(bool(revived.get("returned", false)) and int(state.units[1].wounds) == 3, "Tough to Kill returns the model with D3 wounds")

func test_rules_delegation() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "scout-sentinels", Vector2.ZERO, ["ASTRA MILITARUM", "VEHICLE"])
	_add(state, 2, 2, 1, "cadian-shock-troops", Vector2(1, 0), _astra())
	_add(state, 3, 3, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Abilities.daring_recon_mark(state, 1, 3)
	check(Rules.hit_reroll(state, 2, 2, 3, false, {}) == "ones", "Rules delegate hit re-rolls to the datasheet module")
	state = _state()
	_add(state, 1, 1, 1, "shadowsword", Vector2.ZERO, ["ASTRA MILITARUM", "VEHICLE"])
	_add(state, 2, 2, 2, "dreadnought", Vector2(24, 0), ["ADEPTUS ASTARTES", "VEHICLE"])
	var volcano := {"name": "Volcano cannon", "keywords": {}}
	Rules.apply_weapon_bonuses(state, 1, 1, 2, false, volcano)
	check(bool(volcano.keywords.get("devastating-wounds", false)), "Rules delegate weapon bonuses to the datasheet module")
	state = _state()
	_add(state, 1, 1, 1, "cadian-shock-troops", Vector2.ZERO, _astra())
	Rules.enable(state, {1: "combined-arms"})
	check(bool(state.get("astra_militarum", {}).get("enabled", false)), "Rules enable establishes the faction bucket")
	check(int(state.astra_militarum.get("used_once", {}).size()) == 0, "Datasheet state is initialised on enable")
	check(Abilities.ID == "astra-militarum-11e-datasheet-abilities-v1", "Datasheet module records its implementation id")
