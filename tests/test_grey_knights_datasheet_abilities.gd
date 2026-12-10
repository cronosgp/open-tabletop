extends SceneTree
## Focused checks for the Grey Knights datasheet unit-ability layer (Track A).
const Abilities = preload("res://scripts/edition_11/grey_knights_unit_abilities.gd")
const Rules = preload("res://scripts/edition_11/grey_knights_rules.gd")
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
		"units": {}, "squads": {}, "turn": 1, "phase": "command", "battle_round": 1,
		"active": 1, "cp": {1: 1}, "mission": {"objectives": [{"position": Vector2.ZERO, "radius": 3.0}]},
	}

func _add(state: Dictionary, id: int, squad: int, owner: int, slug: String, position: Vector2, keywords: Array, wounds: int = 2, attached: bool = false) -> void:
	state.units[id] = {
		"definition_id": "40kdc:11e:grey-knights:" + slug, "squad": squad, "owner": owner,
		"wounds": wounds, "max_wounds": wounds, "position": position, "radius": 1.0,
		"keywords": keywords, "attachment_role": "leader" if attached else "bodyguard",
	}
	if not state.squads.has(squad):
		state.squads[squad] = {"owner": owner, "starting_strength": 1, "attached": attached, "name": slug, "leadership": 6}

func run() -> void:
	for capability: String in Abilities.DATASHEET_CAPABILITIES:
		check(Capabilities.known(capability) and Capabilities.supported(capability), "Registry supports %s" % capability)
		check(Abilities.owner_of(capability) in ["datasheet", "faction-rules"], "Ownership declared for %s" % capability)
	check(Abilities.DATASHEET_CAPABILITIES.size() == 34, "All 34 admitted Grey Knights datasheet abilities are listed")

	var state := _state()
	_add(state, 1, 1, 1, "strike-squad", Vector2.ZERO, ["GREY KNIGHTS", "INFANTRY", "BATTLELINE"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "brotherhood-strike"})
	check(Abilities.enabled(state), "Datasheet layer enables with Grey Knights rules")
	check(Capabilities.enabled(state, "sanctifying-ritual"), "Enabling Grey Knights admits the datasheet ability")
	check(bool(Abilities.sticky_objective(state, 1, 1, 0).get("ok", false)), "Sanctifying Ritual sticks an objective")
	check(Abilities.objective_is_sticky(state, 0, 1), "Sanctifying Ritual is recorded")

	state = _state()
	_add(state, 1, 1, 1, "castellan-crowe", Vector2.ZERO, ["GREY KNIGHTS", "INFANTRY", "CHARACTER"], 2, true)
	_add(state, 2, 1, 1, "purifier-squad", Vector2(1, 0), ["GREY KNIGHTS", "INFANTRY"])
	_add(state, 3, 3, 2, "intercessor-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "brotherhood-strike"})
	check(Abilities.champion_of_purifiers_bonus(state, 1) == 1, "Champion of the Order of Purifiers adds 1 Attack while leading")
	check(Abilities.foresight_applies(state, 1, 3) == false, "Foresight requires a CHARACTER target")

	state = _state()
	_add(state, 1, 1, 1, "grey-knights-rhino", Vector2.ZERO, ["GREY KNIGHTS", "VEHICLE", "TRANSPORT"])
	_add(state, 2, 2, 1, "strike-squad", Vector2(2, 0), ["GREY KNIGHTS", "INFANTRY"])
	_add(state, 3, 3, 2, "intercessor-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "brotherhood-strike"})
	check(Abilities.truesilver_aegis_applies(state, 2), "Truesilver Aegis reaches Grey Knights units within 6\"")

	state = _state()
	_add(state, 1, 1, 1, "brotherhood-librarian", Vector2.ZERO, ["GREY KNIGHTS", "INFANTRY", "CHARACTER"], 2, true)
	_add(state, 2, 1, 1, "paladin-squad", Vector2(1, 0), ["GREY KNIGHTS", "INFANTRY"])
	_add(state, 3, 3, 2, "intercessor-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "brotherhood-strike"})
	check(Abilities.haloed_in_soulfire_range(state, 1) == 18.0, "Haloed in Soulfire limits ranged targeting to 18\"")
	check(Abilities.sanctic_hood_applies(state, 1), "Sanctic Hood applies while the Librarian leads")

	state = _state()
	_add(state, 1, 1, 1, "brother-captain", Vector2.ZERO, ["GREY KNIGHTS", "INFANTRY", "CHARACTER"], 2, true)
	_add(state, 2, 1, 1, "strike-squad", Vector2(1, 0), ["GREY KNIGHTS", "INFANTRY"])
	_add(state, 3, 3, 2, "intercessor-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "brotherhood-strike"})
	check(Abilities.hammerhand_applies(state, 1), "Hammerhand applies while leading")
	check(Abilities.eye_of_judgement_applies(state, 1), "Eye of Judgement names the Brother-Captain squad")

	state = _state()
	_add(state, 1, 1, 1, "brotherhood-champion", Vector2.ZERO, ["GREY KNIGHTS", "INFANTRY", "CHARACTER"], 2, true)
	_add(state, 2, 1, 1, "strike-squad", Vector2(1, 0), ["GREY KNIGHTS", "INFANTRY"])
	_add(state, 3, 3, 2, "intercessor-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "brotherhood-strike"})
	check(Abilities.clarion_of_haste_applies(state, 1), "Clarion of Haste applies while leading")

	state = _state()
	_add(state, 1, 1, 1, "paladin-squad", Vector2.ZERO, ["GREY KNIGHTS", "INFANTRY"])
	_add(state, 2, 2, 3, "intercessor-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	state.squads[1]["charged"] = true
	Rules.enable(state, {1: "brotherhood-strike"})
	check(Abilities.attuned_onslaught_applies(state, 1), "Attuned Onslaught applies after a Charge move")
	check(Abilities.sanctity_of_purpose_applies(state, 1) == false, "Sanctity of Purpose requires a Purifier Squad")

	state = _state()
	_add(state, 1, 1, 1, "grand-master-in-nemesis-dreadknight", Vector2.ZERO, ["GREY KNIGHTS", "VEHICLE", "CHARACTER"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	_add(state, 3, 3, 2, "devastator-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "VEHICLE"])
	Rules.enable(state, {1: "brotherhood-strike"})
	check(Abilities.surge_of_wrath_applies(state, 1, 3), "Surge of Wrath applies against MONSTER/VEHICLE")
	check(not Abilities.surge_of_wrath_applies(state, 1, 2), "Surge of Wrath excludes other targets")

	state = _state()
	_add(state, 1, 1, 1, "grey-knights-stormhawk-interceptor", Vector2.ZERO, ["GREY KNIGHTS", "VEHICLE", "AIRCRAFT"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "INFANTRY", "FLY"])
	Rules.enable(state, {1: "brotherhood-strike"})
	check(Abilities.interceptor_applies(state, 1, 2), "Interceptor adds +1 Hit against FLY")

	state = _state()
	_add(state, 1, 1, 1, "brotherhood-techmarine", Vector2.ZERO, ["GREY KNIGHTS", "INFANTRY", "CHARACTER"])
	_add(state, 2, 2, 1, "grey-knights-rhino", Vector2(2, 0), ["GREY KNIGHTS", "VEHICLE", "TRANSPORT"])
	_add(state, 3, 3, 2, "intercessor-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "brotherhood-strike"})
	check(Abilities.techmarine_lone_operative(state, 1), "Techmarine has Lone Operative near a Grey Knights Vehicle")

	print("Grey Knights datasheet ability checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)
