extends SceneTree
## Focused checks for the World Eaters datasheet unit-ability layer.
const Abilities = preload("res://scripts/edition_11/world_eaters_unit_abilities.gd")
const Rules = preload("res://scripts/edition_11/world_eaters_rules.gd")
const Capabilities = preload("res://scripts/edition_11/capabilities.gd")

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
		"world_eaters": {"enabled": true},
	}

func _add(state: Dictionary, id: int, squad: int, owner: int, slug: String, position: Vector2, keywords: Array, wounds: int = 1, movement: int = 6) -> void:
	state.units[id] = {
		"definition_id": "40kdc:11e:world-eaters:" + slug,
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
	if not state.squads.has(squad):
		state.squads[squad] = {"owner": owner, "starting_strength": 1, "attached": false, "name": slug}

func run() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "world-eaters-heldrake", Vector2.ZERO, ["WORLD EATERS", "VEHICLE", "FLY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(4, 0), ["ADEPTUS ASTARTES", "INFANTRY", "FLY"])
	check(Abilities.hit_bonus(state, 1, 1, 2, false) == 1, "Airborne Predator adds +1 Hit against FLY")

	state = _state()
	_add(state, 1, 1, 1, "chaos-predator-destructor", Vector2.ZERO, ["WORLD EATERS", "VEHICLE"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(8, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	var suppression := Abilities.apply_punishing_suppression(state, 1, 2)
	check(bool(suppression.get("ok", false)) and Abilities.is_suppressed(state, 2), "Punishing Suppression marks a non-Monster/Vehicle target")
	check(Abilities.defender_hit_modifier(state, 2, false) == -1, "Suppressed targets suffer -1 Hit")

	state = _state()
	_add(state, 1, 1, 1, "world-eaters-bloodletters", Vector2.ZERO, ["WORLD EATERS", "INFANTRY", "BLOOD LEGIONS"])
	state.units[1]["we_instrument_of_chaos"] = true
	check(Abilities.charge_modifier(state, 1) == 1, "Instrument of Chaos adds +1 to Charge rolls")
	check(Abilities.feels_no_pain_for_unit(state, state.units[1]).size() == 0, "Collar of Khorne is not granted without the wargear")

	state = _state()
	_add(state, 1, 1, 1, "world-eaters-flesh-hounds", Vector2.ZERO, ["WORLD EATERS", "BEAST"])
	state.units[1]["we_collar_of_khorne"] = true
	var fnp: Array = Abilities.feels_no_pain_for_unit(state, state.units[1])
	check(fnp.size() == 1 and int(fnp[0].get("target", 0)) == 3 and str(fnp[0].get("against", "")) == "psychic", "Collar of Khorne grants Feel No Pain 3+ against Psychic Attacks")

	state = _state()
	_add(state, 1, 1, 1, "angron", Vector2.ZERO, ["WORLD EATERS", "MONSTER", "CHARACTER"], 16)
	_add(state, 2, 2, 1, "khorne-berzerkers", Vector2(3, 0), ["WORLD EATERS", "INFANTRY", "BATTLELINE"])
	check(Abilities.hit_reroll(state, 2, 2, 3, true, {}) == "ones", "Driven by Ultimate Rage re-rolls melee Hit rolls of 1 in Angron's aura")
	check(Abilities.wound_reroll(state, 2, 2, 3, true) == "ones", "Driven by Ultimate Rage re-rolls melee Wound rolls of 1 in Angron's aura")

	state = _state()
	_add(state, 1, 1, 1, "lord-invocatus", Vector2.ZERO, ["WORLD EATERS", "CHARACTER"])
	check(Abilities.bloody_stampede_mortal_wounds(state, 1, func() -> int: return 6) == 4, "Bloody Stampede rolls D3+3 on a 6")
	check(Abilities.bloody_stampede_mortal_wounds(state, 1, func() -> int: return 2) == 1, "Bloody Stampede inflicts 1 on a 2-3")

	state = _state()
	_add(state, 1, 1, 1, "world-eaters-bloodcrushers", Vector2.ZERO, ["WORLD EATERS", "MOUNTED"])
	state.squads[1]["starting_strength"] = 3
	_add(state, 2, 1, 1, "world-eaters-bloodcrushers", Vector2(1, 0), ["WORLD EATERS", "MOUNTED"])
	_add(state, 3, 1, 1, "world-eaters-bloodcrushers", Vector2(2, 0), ["WORLD EATERS", "MOUNTED"])
	var d6 := func() -> int: return 4
	var d3 := func() -> int: return 3
	check(Abilities.brass_stampede_mortal_wounds(state, 1, d6, d3) == 9, "Brass Stampede rolls D3 per 4+ for each model")

	state = _state()
	_add(state, 1, 1, 1, "khorne-berzerkers", Vector2.ZERO, ["WORLD EATERS", "INFANTRY"])
	check(Abilities.blood_surge_distance(func() -> int: return 4) == 6, "Blood Surge moves D6+2 inches")

	state = _state()
	_add(state, 1, 1, 1, "angron", Vector2.ZERO, ["WORLD EATERS", "MONSTER"], 0)
	check(bool(Abilities.reborn_in_blood(state, 1, [1, 2, 3, 4, 5, 6, 6, 6]).get("ok", false)), "Reborn in Blood accepts a triple 6")
	var again := Abilities.reborn_in_blood(state, 1, [6, 6, 6])
	check(not again.get("ok", false), "Reborn in Blood cannot be used twice")

	state = _state()
	_add(state, 1, 1, 1, "khorne-berzerkers", Vector2.ZERO, ["WORLD EATERS", "INFANTRY"])
	Rules.enable(state, {1: "berzerker-warband"})
	check(Capabilities.enabled(state, "blood-surge") and Capabilities.enabled(state, "collar-of-khorne"), "Datasheet abilities are admitted into the capability registry")
	check(str(state.capabilities.get("blood-surge", {}).get("implementation", "")) == Abilities.ID, "Admission records the datasheet implementation id")

	print("World Eaters datasheet ability checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)
