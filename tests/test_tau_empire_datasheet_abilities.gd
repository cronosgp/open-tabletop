extends SceneTree
## Focused checks for the T'au Empire datasheet unit-ability layer.
const Abilities = preload("res://scripts/edition_11/tau_empire_unit_abilities.gd")
const Rules = preload("res://scripts/edition_11/tau_empire_rules.gd")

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
		"round": 1,
		"battle_round": 1,
		"active": 1,
		"cp": {1: 5, 2: 5},
		"mission": {"objectives": []},
		"tau_empire": {"enabled": true},
	}

func _add(state: Dictionary, id: int, squad: int, owner: int, slug: String, position: Vector2, keywords: Array, wounds: int = 1, movement: int = 6, role: String = "") -> void:
	state.units[id] = {
		"definition_id": "40kdc:11e:tau-empire:" + slug,
		"squad": squad,
		"owner": owner,
		"wounds": wounds,
		"max_wounds": wounds,
		"position": position,
		"base": {"radius_inches": 1.0},
		"keywords": keywords,
		"movement": movement,
		"melee_weapons": [{"id": "test-blade"}],
	}
	if not role.is_empty():
		state.units[id]["attachment_role"] = role
	if not state.squads.has(squad):
		state.squads[squad] = {
			"owner": owner, "starting_strength": 1, "attached": false, "name": slug,
			"battle_shocked": false, "shot": false, "fought": true,
		}

func _attach(state: Dictionary, squad: int) -> void:
	state.squads[squad]["attached"] = true
	state.squads[squad]["starting_strength"] = 2

func run() -> void:
	_test_coldstar_and_ethereal()
	_test_character_wound_bonuses()
	_test_stratagem_discounts()
	_test_observer_layers()
	_test_shooting_rerolls()
	_test_weapon_profile_bonuses()
	_test_defensive_abilities()
	_test_marks_and_phase_helpers()
	_test_rules_delegation()
	print("T'au Empire datasheet ability checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)

func _test_coldstar_and_ethereal() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "commander-in-coldstar-battlesuit", Vector2.ZERO, ["T'AU EMPIRE", "CHARACTER", "BATTLESUIT"], 6, 10, "leader")
	_add(state, 2, 1, 1, "crisis-fireknife-battlesuits", Vector2(2, 0), ["T'AU EMPIRE", "BATTLESUIT"], 3, 10, "bodyguard")
	_attach(state, 1)
	check(Abilities.move_bonus(state, 1) == 2.0, "Coldstar Commander sets the led unit to Move 12")
	var profile := {"attacks": 2, "keywords": {}}
	Abilities.apply_weapon_bonuses(state, 1, 2, 3, false, profile)
	check(bool(profile.keywords.get("assault", false)), "Coldstar Commander grants [ASSAULT] to the led unit")

	state = _state()
	_add(state, 1, 1, 1, "ethereal", Vector2.ZERO, ["T'AU EMPIRE", "CHARACTER", "INFANTRY"], 4, 6)
	state.units[1]["tau_primary"] = true
	check(Abilities.move_bonus(state, 1) == 4.0, "Hover Drone sets the Ethereal bearer to Move 10")

	state = _state()
	_add(state, 1, 1, 1, "ethereal", Vector2.ZERO, ["T'AU EMPIRE", "CHARACTER"], 4, 6, "leader")
	_add(state, 2, 1, 1, "strike-team", Vector2(2, 0), ["T'AU EMPIRE", "INFANTRY"], 1, 6, "bodyguard")
	_attach(state, 1)
	var fnp: Array = Abilities.feels_no_pain_for_unit(state, state.units[2])
	check(fnp.size() == 1 and int(fnp[0].target) == 5, "Failure Is Not an Option grants Feel No Pain 5+")
	state.phase = "command"
	var roll := Abilities.coordinated_leadership_cp(state, 1, func() -> int: return 4)
	check(int(roll.get("cp", 0)) == 1, "Coordinated Leadership gains 1CP on a 4+")

func _test_character_wound_bonuses() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "commander-farsight", Vector2.ZERO, ["T'AU EMPIRE", "CHARACTER"], 8, 10, "leader")
	_add(state, 2, 1, 1, "crisis-sunforge-battlesuits", Vector2(2, 0), ["T'AU EMPIRE", "BATTLESUIT"], 3, 10, "bodyguard")
	_add(state, 3, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	_attach(state, 1)
	check(Abilities.attacker_wound_modifier(state, 1, 2, 2, false) == 1, "Way of the Short Blade adds +1 Wound within 9\"")
	state.units[3].position = Vector2(14, 0)
	check(Abilities.attacker_wound_modifier(state, 1, 2, 2, false) == 0, "Way of the Short Blade does not reach 10\"")

	state = _state()
	_add(state, 1, 1, 1, "cadre-fireblade", Vector2.ZERO, ["T'AU EMPIRE", "CHARACTER"], 3, 6, "leader")
	_add(state, 2, 1, 1, "strike-team", Vector2(2, 0), ["T'AU EMPIRE", "INFANTRY"], 1, 6, "bodyguard")
	_attach(state, 1)
	var profile := {"attacks": 2, "keywords": {}}
	Abilities.apply_weapon_bonuses(state, 1, 2, 3, false, profile)
	check(int(profile.attacks) == 3, "Volley Fire adds +1 Attack to ranged weapons")

	state = _state()
	_add(state, 1, 1, 1, "darkstrider", Vector2.ZERO, ["T'AU EMPIRE", "CHARACTER"], 4, 7, "leader")
	_add(state, 2, 1, 1, "pathfinder-team", Vector2(2, 0), ["T'AU EMPIRE", "INFANTRY"], 1, 7, "bodyguard")
	_attach(state, 1)
	check(Abilities.attacker_wound_modifier(state, 1, 2, 3, false) == 1, "Structural Analyser adds +1 Wound for ranged attacks")
	check(Abilities.attacker_wound_modifier(state, 1, 2, 3, true) == 0, "Structural Analyser does not affect melee attacks")

func _test_stratagem_discounts() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "commander-farsight", Vector2.ZERO, ["T'AU EMPIRE", "CHARACTER"], 8)
	check(Abilities.stratagem_cp_discount(state, 1, 1, "focused-fire") == 1, "Puretide's Teachings reduces one Stratagem by 1CP")
	Abilities.consume_stratagem_cp_discount(state, 1, 1, "focused-fire")
	check(Abilities.stratagem_cp_discount(state, 1, 1, "focused-fire") == 0, "Puretide's Teachings is once per battle round")
	state.battle_round = 2
	state.round = 2
	check(Abilities.stratagem_cp_discount(state, 1, 1, "focused-fire") == 1, "Puretide's Teachings refreshes next battle round")

	state = _state()
	_add(state, 1, 1, 1, "kroot-war-shaper", Vector2.ZERO, ["T'AU EMPIRE", "KROOT", "CHARACTER"], 4)
	check(Abilities.stratagem_cp_discount(state, 1, 1, "a-tempting-trap") == 1, "War Leader reduces a Stratagem by 1CP")
	Abilities.consume_stratagem_cp_discount(state, 1, 1, "a-tempting-trap")
	check(Abilities.stratagem_cp_discount(state, 1, 1, "a-tempting-trap") == 0, "War Leader is once per battle round")

func _test_observer_layers() -> void:
	var state := _state()
	Abilities.ensure_state(state)
	_add(state, 1, 1, 1, "stealth-battlesuits", Vector2.ZERO, ["T'AU EMPIRE", "INFANTRY", "BATTLESUIT"], 2, 8)
	_add(state, 2, 2, 1, "strike-team", Vector2(2, 0), ["T'AU EMPIRE", "INFANTRY"], 1, 6)
	_add(state, 3, 3, 2, "intercessor-squad", Vector2(14, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(Abilities.hit_reroll(state, 2, 2, 3, false) == "none", "No Forward Observers re-roll before the target is Spotted")
	Rules.enable(state, {1: "kauyon"})
	check(bool(Rules.spot_enemy(state, 1, 1, 3, false).get("ok", false)), "Stealth Battlesuits can Spot a target")
	check(Abilities.hit_reroll(state, 2, 2, 3, false) == "ones", "Forward Observers re-rolls Hit rolls of 1 for Guided units")
	check(Abilities.wound_reroll(state, 2, 2, 3, false) == "ones", "Forward Observers re-rolls Wound rolls of 1 for Guided units")

	state = _state()
	_add(state, 1, 1, 1, "pathfinder-team", Vector2.ZERO, ["T'AU EMPIRE", "INFANTRY"], 1, 7)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "kauyon"})
	check(bool(Rules.spot_enemy(state, 1, 1, 2, false).get("ok", false)), "Pathfinders can Spot a target")
	check(Abilities.hit_bonus(state, 1, 1, 2, false) == 1, "Target Uploaded improves BS by 1 against their Spotted unit")
	check(Abilities.ignores_cover(state, 1, 2, false), "Target Uploaded grants [IGNORES COVER] against their Spotted unit")

func _test_shooting_rerolls() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "sky-ray-gunship", Vector2.ZERO, ["T'AU EMPIRE", "VEHICLE", "FLY"], 12)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "INFANTRY", "FLY"])
	check(Abilities.hit_reroll(state, 1, 1, 2, false) == "failed", "Velocity Tracker re-rolls the Hit roll against FLY")
	state.units[2].keywords = ["ADEPTUS ASTARTES", "INFANTRY"]
	check(Abilities.hit_reroll(state, 1, 1, 2, false) == "none", "Velocity Tracker does not apply against non-FLY")

	state = _state()
	_add(state, 1, 1, 1, "hammerhead-gunship", Vector2.ZERO, ["T'AU EMPIRE", "VEHICLE"], 12)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "VEHICLE"])
	check(Abilities.hit_bonus(state, 1, 1, 2, false) == 1, "Armour Hunter adds +1 Hit against VEHICLE")
	state.units[2].keywords = ["ADEPTUS ASTARTES", "INFANTRY"]
	check(Abilities.hit_bonus(state, 1, 1, 2, false) == 0, "Armour Hunter does not add +1 Hit against INFANTRY")

	state = _state()
	_add(state, 1, 1, 1, "razorshark-strike-fighter", Vector2.ZERO, ["T'AU EMPIRE", "VEHICLE", "AIRCRAFT", "FLY"], 12)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(Abilities.hit_bonus(state, 1, 1, 2, false) == 1, "Ground Strike Fighter adds +1 Hit against a non-FLY target")

	state = _state()
	_add(state, 1, 1, 1, "crisis-sunforge-battlesuits", Vector2.ZERO, ["T'AU EMPIRE", "BATTLESUIT"], 3)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "VEHICLE"])
	check(Abilities.wound_reroll(state, 1, 1, 2, false) == "failed", "Sunforge re-rolls the Wound roll against VEHICLE")
	check(Abilities.free_damage_reroll(state, 1, 2, false), "Sunforge re-rolls the Damage roll against VEHICLE")
	state.units[2].keywords = ["ADEPTUS ASTARTES", "INFANTRY"]
	check(Abilities.wound_reroll(state, 1, 1, 2, false) == "none", "Sunforge does not re-roll against INFANTRY")
	check(not Abilities.free_damage_reroll(state, 1, 2, false), "Sunforge does not re-roll Damage against INFANTRY")

	state = _state()
	_add(state, 1, 1, 1, "crisis-fireknife-battlesuits", Vector2.ZERO, ["T'AU EMPIRE", "BATTLESUIT"], 3)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(Abilities.hit_reroll(state, 1, 1, 2, false) == "failed", "Fireknife re-rolls all failed Hit rolls against a full-strength unit")
	state.units[2].wounds = 0
	check(Abilities.hit_reroll(state, 1, 1, 2, false) == "ones", "Fireknife falls back to Hit rolls of 1 against a reduced unit")

func _test_weapon_profile_bonuses() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "crisis-starscythe-battlesuits", Vector2.ZERO, ["T'AU EMPIRE", "BATTLESUIT"], 3)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	var profile := {"ap": -1, "keywords": {}}
	Abilities.apply_weapon_bonuses(state, 1, 1, 2, false, profile)
	check(int(profile.ap) == -2, "Starscythe improves AP by 1 against non-MONSTER/VEHICLE")
	state.units[2].keywords = ["ADEPTUS ASTARTES", "VEHICLE"]
	profile = {"ap": -1, "keywords": {}}
	Abilities.apply_weapon_bonuses(state, 1, 1, 2, false, profile)
	check(int(profile.ap) == -1, "Starscythe does not improve AP against VEHICLE")

	state = _state()
	_add(state, 1, 1, 1, "the-twin-lance", Vector2.ZERO, ["T'AU EMPIRE", "VEHICLE"], 12)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(8, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	_add(state, 3, 3, 2, "intercessor-squad", Vector2(30, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	profile = {"ap": 0, "keywords": {}}
	Abilities.apply_weapon_bonuses(state, 1, 1, 2, false, profile)
	check(int(profile.keywords.get("sustained-hits", 0)) == 1, "Exemplars of Mont'ka grants Sustained Hits 1 to the closest target")
	check(Abilities.ignores_cover(state, 1, 2, false), "Exemplars of Mont'ka grants [IGNORES COVER] to the closest target")

	state = _state()
	_add(state, 1, 1, 1, "kroot-farstalkers", Vector2.ZERO, ["T'AU EMPIRE", "KROOT", "INFANTRY"], 2)
	state.units[1]["tau_wargear"] = ["pechra"]
	check(Abilities.ignores_cover(state, 1, 3, false), "Pech'ra grants [IGNORES COVER] to the bearer's unit")

	state = _state()
	_add(state, 1, 1, 1, "kroot-farstalkers", Vector2.ZERO, ["T'AU EMPIRE", "KROOT", "INFANTRY"], 2)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(bool(Abilities.set_bounty_hunters_target(state, 1, 2).get("ok", false)), "Bounty Hunters records the chosen enemy unit")
	profile = {"ap": 0, "keywords": {}}
	Abilities.apply_weapon_bonuses(state, 1, 1, 2, false, profile)
	check(bool(profile.keywords.get("lethal-hits", false)) and bool(profile.keywords.get("precision", false)), "Bounty Hunters grants Lethal Hits and Precision")

	state = _state()
	_add(state, 1, 1, 1, "riptide-battlesuit", Vector2.ZERO, ["T'AU EMPIRE", "VEHICLE", "BATTLESUIT"], 14)
	check(bool(Abilities.activate_nova_charge(state, 1, "heavy-burst-cannon").get("ok", false)), "Nova Charge activates once per battle")
	var charged := {"id": "heavy-burst-cannon", "keywords": {}}
	Abilities.apply_weapon_bonuses(state, 1, 1, 2, false, charged)
	check(bool(charged.keywords.get("devastating-wounds", false)), "Nova Charge grants Devastating Wounds to the chosen weapon")
	var other := {"id": "twin-plasma-rifle", "keywords": {}}
	Abilities.apply_weapon_bonuses(state, 1, 1, 2, false, other)
	check(not bool(other.keywords.get("devastating-wounds", false)), "Nova Charge does not affect another weapon")

	state = _state()
	_add(state, 1, 1, 1, "kroot-flesh-shaper", Vector2.ZERO, ["T'AU EMPIRE", "KROOT", "CHARACTER"], 4, 7, "leader")
	_add(state, 2, 1, 1, "kroot-carnivores", Vector2(2, 0), ["T'AU EMPIRE", "KROOT", "INFANTRY"], 1, 7, "bodyguard")
	_attach(state, 1)
	profile = {"keywords": {}}
	Abilities.apply_weapon_bonuses(state, 1, 2, 3, true, profile)
	check(int(profile.keywords.get("sustained-hits", 0)) == 1, "Ritual Butchery grants melee Sustained Hits 1")

func _test_defensive_abilities() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "broadside-battlesuits", Vector2.ZERO, ["T'AU EMPIRE", "VEHICLE"], 8)
	var fnp: Array = Abilities.feels_no_pain_for_unit(state, state.units[1])
	check(fnp.size() == 1 and int(fnp[0].target) == 4 and str(fnp[0].against) == "mortal", "Advanced Armour grants Feel No Pain 4+ against mortal wounds")

	state = _state()
	_add(state, 1, 1, 1, "commander-shadowsun", Vector2.ZERO, ["T'AU EMPIRE", "CHARACTER", "BATTLESUIT"], 8)
	check(Abilities.defender_wound_modifier(state, 1, 5, 4, false) == -1, "Advanced Guardian Drone subtracts 1 from ranged Wound rolls")

	state = _state()
	_add(state, 1, 1, 1, "commander-in-enforcer-battlesuit", Vector2.ZERO, ["T'AU EMPIRE", "CHARACTER", "BATTLESUIT"], 6, 6, "leader")
	_add(state, 2, 1, 1, "crisis-fireknife-battlesuits", Vector2(2, 0), ["T'AU EMPIRE", "BATTLESUIT"], 3, 10, "bodyguard")
	_attach(state, 1)
	check(Abilities.defender_ap_adjustment(state, 1, -2) == -1, "Enforcer Commander worsens incoming AP by 1")

	state = _state()
	_add(state, 1, 1, 1, "kroot-hounds", Vector2.ZERO, ["T'AU EMPIRE", "KROOT"], 1)
	_add(state, 2, 2, 2, "tidewall-shieldline", Vector2(2, 0), ["T'AU EMPIRE", "FORTIFICATION"], 11)
	check(Abilities.defender_hit_modifier(state, 1, false) == -1, "Fortification imposes -1 Hit on attacks against a unit engaged only with it")

	state = _state()
	_add(state, 1, 1, 1, "tidewall-shieldline", Vector2.ZERO, ["T'AU EMPIRE", "FORTIFICATION"], 11)
	state.units[1]["tau_primary"] = true
	check(Abilities.tidewall_defence_platform_wounds(state, 1) == 15, "Tidewall Defence Platform has 15 Wounds")

func _test_marks_and_phase_helpers() -> void:
	var state := _state()
	state.phase = "command"
	_add(state, 1, 1, 1, "kroot-hounds", Vector2.ZERO, ["T'AU EMPIRE", "KROOT"], 1)
	_add(state, 2, 2, 1, "kroot-carnivores", Vector2(4, 0), ["T'AU EMPIRE", "KROOT", "INFANTRY"], 1)
	check(bool(Abilities.activate_loping_pounce(state, 1).get("ok", false)), "Loping Pounce activates near Kroot Infantry")
	check(Abilities.charge_after_advance(state, 1), "Loping Pounce allows a charge after Advancing")
	state.phase = "shooting"
	check(not bool(Abilities.activate_loping_pounce(state, 1).get("ok", false)), "Loping Pounce is a Command-phase effect")

	state = _state()
	_add(state, 1, 1, 1, "strike-team", Vector2.ZERO, ["T'AU EMPIRE", "INFANTRY"], 1)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(8, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "kauyon"})
	check(bool(Abilities.apply_suppression_volley(state, 1, 2).get("ok", false)), "Suppression Volley marks an INFANTRY unit")
	check(Abilities.hit_bonus(state, 2, 3, 1, false) == -1, "A suppressed unit subtracts 1 from its Hit rolls")
	check(Rules.hit_bonus(state, 2, 3, 1, false) == -1, "Suppression reaches a non-T'au attacker through the faction hook")
	check(not Abilities.is_suppressed(state, 1), "Suppression Volley does not suppress the shooter")

	state = _state()
	_add(state, 1, 1, 1, "strike-team", Vector2.ZERO, ["T'AU EMPIRE", "INFANTRY"], 1)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(8, 0), ["ADEPTUS ASTARTES", "VEHICLE"])
	check(not bool(Abilities.apply_suppression_volley(state, 1, 2).get("ok", false)), "Suppression Volley cannot mark a VEHICLE")

	state = _state()
	state.phase = "movement"
	_add(state, 1, 1, 1, "strike-team", Vector2.ZERO, ["T'AU EMPIRE", "INFANTRY"], 1)
	check(bool(Abilities.activate_ds8_support_turret(state, 1).get("ok", false)), "DS8 Support Turret activates after remaining stationary")
	check(Abilities.ds8_support_turret_active(state, 1), "DS8 Support Turret lasts through the opponent's turn")
	state.turn = 3
	check(not Abilities.ds8_support_turret_active(state, 1), "DS8 Support Turret expires at the start of the next turn")

	state = _state()
	state.phase = "charge"
	_add(state, 1, 1, 1, "the-twin-lance", Vector2.ZERO, ["T'AU EMPIRE", "VEHICLE"], 12)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(8, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(bool(Abilities.apply_neocapacitor_shields(state, 1, 2).get("ok", false)), "Neocapacitor Shields marks a non-MONSTER/VEHICLE unit")
	check(Abilities.charge_modifier(state, 2) == -1, "Neocapacitor Shields subtracts 1 from the marked unit's Charge rolls")
	state.units[2].keywords = ["ADEPTUS ASTARTES", "VEHICLE"]
	check(not bool(Abilities.apply_neocapacitor_shields(state, 1, 2).get("ok", false)), "Neocapacitor Shields cannot mark a VEHICLE")

	state = _state()
	state.phase = "shooting"
	state.active = 2
	_add(state, 1, 1, 1, "vespid-stingwings", Vector2.ZERO, ["T'AU EMPIRE", "INFANTRY", "FLY"], 1)
	for index: int in range(9):
		_add(state, 10 + index, 1, 1, "vespid-stingwings", Vector2(0.4 * index, 0), ["T'AU EMPIRE", "INFANTRY", "FLY"], 1)
	check(bool(Abilities.activate_oversight_drone(state, 1).get("ok", false)), "Oversight Drone activates for a 10-model unit")
	check(Abilities.ignores_cover(state, 1, 2, false), "Oversight Drone grants [IGNORES COVER] until the end of the phase")
	Abilities.end_turn(state)
	check(not Abilities.ignores_cover(state, 1, 2, false), "Oversight Drone expires at the end of the turn")

	state = _state()
	_add(state, 1, 1, 1, "ghostkeel-battlesuit", Vector2.ZERO, ["T'AU EMPIRE", "VEHICLE"], 12)
	check(Abilities.stealth_drones_remaining(state, 1) == 2, "Stealth Drones start with two tokens")
	var zero := Abilities.stealth_drone_zero_damage(state, 1)
	check(int(zero.get("damage", -1)) == 0 and int(zero.get("remaining", -1)) == 1, "Stealth Drones change an allocated attack's Damage to 0")

	state = _state()
	_add(state, 1, 1, 1, "strike-team", Vector2.ZERO, ["T'AU EMPIRE", "INFANTRY"], 1)
	state.units[1]["tau_loadout"] = "homing-beacon"
	check(Abilities.homing_beacon_available(state, 1), "Homing Beacon is available while unused")
	check(bool(Abilities.designate_homing_beacon_target(state, 1, 1, 9).get("ok", false)), "Homing Beacon designates a beneficiary")
	check(Abilities.rapid_ingress_cp_cost(state, 1, 9, 1) == 0, "The designated beneficiary uses Rapid Ingress for 0CP")
	check(Abilities.consume_rapid_ingress_override(state, 1, 9), "Rapid Ingress consumes the Homing Beacon override")
	check(Abilities.rapid_ingress_cp_cost(state, 1, 9, 1) == 1, "The Homing Beacon discount is once per battle")

	state = _state()
	_add(state, 1, 1, 1, "krootox-rampagers", Vector2.ZERO, ["T'AU EMPIRE", "KROOT", "INFANTRY"], 3)
	_add(state, 2, 1, 1, "krootox-rampagers", Vector2(0.5, 0), ["T'AU EMPIRE", "KROOT", "INFANTRY"], 3)
	_add(state, 3, 1, 1, "krootox-rampagers", Vector2(1.0, 0), ["T'AU EMPIRE", "KROOT", "INFANTRY"], 3)
	_add(state, 4, 2, 2, "intercessor-squad", Vector2(2, 0), ["ADEPTUS ASTARTES", "INFANTRY"], 5)
	var attack := Abilities.kroot_linebreakers_mortal_wounds(state, 1, 2, func() -> int: return 4, func() -> int: return 3)
	check(int(attack.get("mortal_wounds", 0)) == 9 and bool(attack.get("battle_shock_required", false)), "Kroot Linebreakers rolls D3 per engaged model on a 4+")

	state = _state()
	_add(state, 1, 1, 1, "sun-shark-bomber", Vector2.ZERO, ["T'AU EMPIRE", "VEHICLE", "AIRCRAFT", "FLY"], 12)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "INFANTRY"], 5)
	check(Abilities.pulse_bombs_mortal_wounds(state, 1, 2, func() -> int: return 4) == 6, "Pulse Bombs rolls six D6 for the target unit")

	state = _state()
	state.phase = "movement"
	state.active = 1
	_add(state, 1, 1, 1, "piranhas", Vector2.ZERO, ["T'AU EMPIRE", "VEHICLE"], 6)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(8, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(bool(Abilities.apply_drone_harassment(state, 1, 2).get("battle_shock_required", false)), "Drone Harassment forces a Battle-shock test within 12\"")

	state = _state()
	_add(state, 1, 1, 1, "kroot-carnivores", Vector2.ZERO, ["T'AU EMPIRE", "KROOT", "INFANTRY"], 1)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	state.mission.objectives = [{"kind": "marker", "position": Vector2(20, 0), "elevation": 0.0, "controller": 1, "secured": 0}]
	check(Abilities.wound_reroll(state, 1, 1, 2, false) == "none", "Breach and Clear requires a Breacher Team")
	state.units[1].definition_id = "40kdc:11e:tau-empire:breacher-team"
	check(Abilities.wound_reroll(state, 1, 1, 2, false) == "failed", "Breach and Clear re-rolls Wounds against an objective holder")

func _test_rules_delegation() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "strike-team", Vector2.ZERO, ["T'AU EMPIRE", "INFANTRY"], 1)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "kauyon"})
	check(state.tau_empire.has("nova_charge") and state.tau_empire.has("used_once"), "Rules.enable prepares the datasheet ability state")
	check(Rules.hit_reroll(state, 1, 1, 2, false, {}) == "none", "Faction hooks delegate datasheet Hit re-rolls")
	check(not Rules.can_reroll_advance(state, 1), "No T'au datasheet ability grants an Advance re-roll")
	check(Rules.leadership_override(state, 1, 7) == 7, "No T'au datasheet ability overrides Leadership")
	check(not Rules.unit_has_stealth(state, 2), "Core Stealth stays with the core ability layer")
	var ethereal_state := _state()
	_add(ethereal_state, 1, 1, 1, "ethereal", Vector2.ZERO, ["T'AU EMPIRE", "CHARACTER"], 4, 6, "leader")
	_add(ethereal_state, 2, 1, 1, "breacher-team", Vector2(2, 0), ["T'AU EMPIRE", "INFANTRY"], 1, 6, "bodyguard")
	_attach(ethereal_state, 1)
	Rules.enable(ethereal_state, {1: "kauyon"})
	var fnp: Array = Rules.feels_no_pain_for_unit(ethereal_state, ethereal_state.units[2])
	check(fnp.size() == 1 and int(fnp[0].target) == 5, "Faction hooks delegate datasheet Feel No Pain")
