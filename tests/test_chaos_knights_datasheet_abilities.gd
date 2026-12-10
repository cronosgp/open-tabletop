extends SceneTree
## Focused checks for the Chaos Knights datasheet unit-ability layer (Track A).
const Abilities = preload("res://scripts/edition_11/chaos_knights_unit_abilities.gd")
const Rules = preload("res://scripts/edition_11/chaos_knights_rules.gd")
const Capabilities = preload("res://scripts/edition_11/capabilities.gd")
const FactionRegistry = preload("res://scripts/edition_11/faction_registry.gd")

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
		"objectives": {},
		"turn": 1,
		"phase": "shooting",
		"battle_round": 1,
		"active": 1,
	}

func _add(state: Dictionary, id: int, squad: int, owner: int, slug: String, position: Vector2, keywords: Array, wounds: int = 10) -> void:
	state.units[id] = {
		"definition_id": "40kdc:11e:chaos-knights:" + slug,
		"squad": squad,
		"owner": owner,
		"wounds": wounds,
		"max_wounds": wounds,
		"position": position,
		"radius": 1.0,
		"keywords": keywords,
	}
	if not state.squads.has(squad):
		state.squads[squad] = {"owner": owner, "starting_strength": 1, "attached": false, "name": slug, "leadership": 7}

func run() -> void:
	# Registry coverage and ownership bookkeeping.
	for capability: String in Abilities.DATASHEET_CAPABILITIES:
		check(Capabilities.known(capability), "Registry recognises %s" % capability)
		check(Capabilities.supported(capability), "Registry supports %s" % capability)
		check(Abilities.OWNERSHIP.has(capability), "Ownership is declared for %s" % capability)
	check(Abilities.DATASHEET_CAPABILITIES.size() == 17, "All 17 admitted Chaos Knights datasheet abilities are listed")

	var state := _state()
	_add(state, 1, 1, 1, "knight-despoiler", Vector2.ZERO, ["CHAOS KNIGHTS", "VEHICLE", "TITANIC"])
	_add(state, 2, 2, 1, "war-dog-stalker", Vector2(5, 0), ["CHAOS KNIGHTS", "WAR DOG", "VEHICLE"])
	_add(state, 3, 3, 2, "intercessor-squad", Vector2(30, 0), ["ADEPTUS ASTARTES", "INFANTRY"], 2)
	FactionRegistry.enable_faction_rules(state, {"chaos_knights_detachment": "traitoris-lance"})
	check(Abilities.enabled(state), "Datasheet layer enables through FactionRegistry")
	check(Abilities.oc_bonus(state, 2) == 1, "Dread Dominion grants +1 Objective Control to a War Dog within 9\"")
	check(Abilities.oc_bonus(state, 1) == 0, "Dread Dominion never buffs the Knight Despoiler itself")
	check(FactionRegistry.hook_oc_bonus(state, 2) == 1, "Dread Dominion dispatches once through the registry hook")
	check(Capabilities.enabled(state, "dread-dominion"), "Enabling Chaos Knights admits the datasheet ability")

	state = _state()
	_add(state, 1, 1, 1, "knight-despoiler", Vector2.ZERO, ["CHAOS KNIGHTS", "VEHICLE", "TITANIC"])
	Rules.enable(state, {1: "traitoris-lance"})
	check(Abilities.seething_hatred_budget(state, 1) == 1, "Seething Hatred offers one re-roll per selection")
	check(Abilities.consume_seething_hatred(state, 1), "Seething Hatred can be consumed once")
	Abilities.start_battle_round(state)
	check(Abilities.seething_hatred_budget(state, 1) == 1, "Seething Hatred resets each battle round")

	state = _state()
	_add(state, 1, 1, 1, "war-dog-executioner", Vector2.ZERO, ["CHAOS KNIGHTS", "WAR DOG", "VEHICLE"])
	_add(state, 2, 2, 1, "knight-rampager", Vector2(20, 0), ["CHAOS KNIGHTS", "VEHICLE", "TITANIC"])
	_add(state, 3, 3, 2, "intercessor-squad", Vector2(3, 0), ["ADEPTUS ASTARTES", "INFANTRY"], 0)
	_add(state, 4, 4, 2, "assault-squad", Vector2(4, 0), ["ADEPTUS ASTARTES", "INFANTRY"], 2)
	_add(state, 5, 5, 2, "devastator-squad", Vector2(30, 0), ["ADEPTUS ASTARTES", "INFANTRY"], 2)
	state.squads[4]["leadership"] = 6
	Rules.enable(state, {1: "traitoris-lance"})
	var shock := Abilities.apply_executioner_battle_shock(state, 1, 3, func() -> int: return 6)
	check(bool(shock.get("ok", false)), "Executioner resolves the destroyed-unit Battle-shock pulse")
	var shocked: Array = shock.get("results", [])
	check(shocked.size() == 1 and int(shocked[0].get("squad", -1)) == 4, "Executioner only shocks enemy units within 3\"")
	check(not bool(state.squads[4].get("battle_shocked", false)), "Executioner passes the Battle-shock test on a 5 against Leadership 6")

	state = _state()
	_add(state, 1, 1, 1, "knight-abominant", Vector2.ZERO, ["CHAOS KNIGHTS", "PSYKER", "VEHICLE", "TITANIC"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"], 2)
	_add(state, 3, 3, 2, "assault-squad", Vector2(40, 0), ["ADEPTUS ASTARTES", "INFANTRY"], 2)
	Rules.enable(state, {1: "traitoris-lance"})
	check(Abilities.vortex_terrors_available(state, 1, 2).is_empty(), "Vortex Terrors is legal against a visible unit within 24\"")
	check(not Abilities.vortex_terrors_available(state, 1, 3).is_empty(), "Vortex Terrors rejects a target outside 24\"")
	var terrors := Abilities.apply_vortex_terrors(state, 1, 2, func() -> int: return 3)
	check(bool(terrors.get("ok", false)) and bool(state.squads[2].get("battle_shocked", false)), "Vortex Terrors forces a failed Battle-shock test")

	state = _state()
	_add(state, 1, 1, 1, "knight-abominant", Vector2.ZERO, ["CHAOS KNIGHTS", "PSYKER", "VEHICLE", "TITANIC"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(5, 0), ["ADEPTUS ASTARTES", "INFANTRY"], 2)
	_add(state, 3, 3, 2, "assault-squad", Vector2(30, 0), ["ADEPTUS ASTARTES", "INFANTRY"], 2)
	Rules.enable(state, {1: "traitoris-lance"})
	state.phase = "movement"
	var storms := Abilities.resolve_warp_storms(state, 1, func() -> int: return 4, func() -> int: return 2)
	check(bool(storms.get("ok", false)), "Warp Storms resolves for enemies within 9\"")
	var storm_results: Array = storms.get("results", [])
	check(storm_results.size() == 1 and int(storm_results[0].get("squad", -1)) == 2 and int(storm_results[0].get("mortal_wounds", 0)) == 2, "Warp Storms inflicts D3 mortal wounds on a 3+")

	state = _state()
	_add(state, 1, 1, 1, "knight-ruinator", Vector2.ZERO, ["CHAOS KNIGHTS", "VEHICLE", "TITANIC"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"], 2)
	Rules.enable(state, {1: "traitoris-lance"})
	var victim := Abilities.select_victim(state, 1, 2)
	check(bool(victim.get("ok", false)) and Abilities.victim_for(state, 1) == 2, "Methodical Destruction records a victim")
	state.units[2]["wounds"] = 0
	check(Abilities.victim_destroyed(state, 1), "Methodical Destruction notices a destroyed victim")
	Abilities.clear_destroyed_victim(state, 1)
	check(Abilities.victim_for(state, 1) == -1, "Methodical Destruction clears a destroyed victim for re-selection")

	state = _state()
	_add(state, 1, 1, 1, "war-dog-executioner", Vector2.ZERO, ["CHAOS KNIGHTS", "WAR DOG", "VEHICLE"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"], 2)
	state.squads[2]["starting_strength"] = 2
	state.squads[2]["starting_wounds"] = {"2": 2}
	Rules.enable(state, {1: "traitoris-lance"})
	check(Abilities.executioner_battle_shock_targets(state, 1, 2).is_empty(), "Executioner does not pulse while the target is alive")

	print("Chaos Knights datasheet ability checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)
