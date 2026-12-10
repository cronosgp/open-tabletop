extends SceneTree
## Focused checks for the Emperor's Children datasheet unit-ability layer (Track A).
const Abilities = preload("res://scripts/edition_11/emperors_children_unit_abilities.gd")
const Rules = preload("res://scripts/edition_11/emperors_children_rules.gd")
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
		"units": {}, "squads": {}, "turn": 1, "phase": "shooting", "battle_round": 1,
		"active": 1, "cp": {1: 1}, "mission": {"objectives": [{"position": Vector2.ZERO, "radius": 3.0}]},
	}

func _add(state: Dictionary, id: int, squad: int, owner: int, slug: String, position: Vector2, keywords: Array, wounds: int = 2, attached: bool = false) -> void:
	state.units[id] = {
		"definition_id": "40kdc:11e:emperors-children:" + slug, "squad": squad, "owner": owner,
		"wounds": wounds, "max_wounds": wounds, "position": position, "radius": 1.0,
		"keywords": keywords, "attachment_role": "leader" if attached else "bodyguard",
	}
	if not state.squads.has(squad):
		state.squads[squad] = {"owner": owner, "starting_strength": 1, "attached": attached, "name": slug, "leadership": 7}

func run() -> void:
	for capability: String in Abilities.DATASHEET_CAPABILITIES:
		check(Capabilities.known(capability) and Capabilities.supported(capability), "Registry supports %s" % capability)
		check(Abilities.owner_of(capability) in ["datasheet", "faction-rules"], "Ownership declared for %s" % capability)
	check(Abilities.DATASHEET_CAPABILITIES.size() == 41, "All 41 admitted Emperor's Children datasheet abilities are listed")

	var state := _state()
	_add(state, 1, 1, 1, "tormentors", Vector2.ZERO, ["EMPEROR'S CHILDREN", "INFANTRY", "BATTLELINE"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "mercurial-host"})
	check(Abilities.enabled(state), "Datasheet layer enables with Emperor's Children rules")
	check(Capabilities.enabled(state, "objective-defiled"), "Enabling Emperor's Children admits the datasheet ability")
	state.phase = "command"
	check(bool(Abilities.sticky_objective(state, 1, 1, 0).get("ok", false)), "Objective Defiled sticks an objective")
	check(Abilities.objective_defiled(state, 0, 1), "Objective Defiled is recorded")

	state = _state()
	_add(state, 1, 1, 1, "chaos-terminators", Vector2.ZERO, ["EMPEROR'S CHILDREN", "INFANTRY", "TERMINATOR"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "mercurial-host"})
	check(bool(Abilities.set_lethal_obsession(state, 1, 2).get("ok", false)), "Lethal Obsession records its charge target")
	check(Abilities.lethal_obsession_target(state, 1) == 2, "Lethal Obsession is readable for the charge")
	AddNone(state)

	state = _state()
	_add(state, 1, 1, 1, "lord-kakophonist", Vector2.ZERO, ["EMPEROR'S CHILDREN", "INFANTRY", "CHARACTER"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "mercurial-host"})
	var siren := Abilities.resolve_doom_siren(state, 1, func() -> int: return 4)
	check(bool(siren.get("ok", false)) and int(siren.get("mortal_wounds", 0)) == 3, "Doom Siren scores a mortal wound on each 4+")
	check(bool(siren.get("battle_shock", false)), "Doom Siren forces a Battle-shock test when it wounds")

	state = _state()
	_add(state, 1, 1, 1, "sorcerer", Vector2.ZERO, ["EMPEROR'S CHILDREN", "INFANTRY", "CHARACTER"], 2, true)
	_add(state, 2, 1, 1, "tormentors", Vector2(1, 0), ["EMPEROR'S CHILDREN", "INFANTRY"])
	_add(state, 3, 3, 2, "intercessor-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "mercurial-host"})
	check(Abilities.warped_interference_cover(state, 1), "Warped Interference grants Cover while the Sorcerer leads")

	state = _state()
	_add(state, 1, 1, 1, "daemon-prince-of-slaanesh", Vector2.ZERO, ["EMPEROR'S CHILDREN", "MONSTER", "CHARACTER"])
	_add(state, 2, 2, 1, "infractors", Vector2(3, 0), ["EMPEROR'S CHILDREN", "INFANTRY"])
	state.squads[2]["charged"] = true
	_add(state, 3, 3, 2, "intercessor-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "mercurial-host"})
	check(Abilities.excessive_vigour_ap_bonus(state, 2) == 1, "Excessive Vigour improves melee AP for a charging unit in the aura")

	state = _state()
	_add(state, 1, 1, 1, "maulerfiend", Vector2.ZERO, ["EMPEROR'S CHILDREN", "VEHICLE"], 10)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	state.squads[1]["starting_strength"] = 1
	state.units[1]["wounds"] = 4
	Rules.enable(state, {1: "mercurial-host"})
	var glutton := Abilities.glutton_for_punishment(state, 1)
	check(int(glutton.get("hit", 0)) == 1 and int(glutton.get("wound", 0)) == 1, "Glutton for Punishment scales with damage taken")

	state = _state()
	_add(state, 1, 1, 1, "lucius-the-eternal", Vector2.ZERO, ["EMPEROR'S CHILDREN", "INFANTRY", "CHARACTER"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "mercurial-host"})
	state.phase = "fight"
	check(Abilities.duellists_hubris_active(state, 1), "Duellist's Hubris grants Fights First while not leading")

	state = _state()
	_add(state, 1, 1, 1, "daemon-prince-of-slaanesh", Vector2.ZERO, ["EMPEROR'S CHILDREN", "MONSTER"], 1)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "mercurial-host"})
	check(Abilities.ecstatic_death_returns(state, 1, func() -> int: return 2), "Ecstatic Death fights back on a 2+")

	state = _state()
	_add(state, 1, 1, 1, "daemon-prince-of-slaanesh-with-wings", Vector2.ZERO, ["EMPEROR'S CHILDREN", "MONSTER"], 5)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "mercurial-host"})
	check(Abilities.daemonic_destruction_mortals(state, 1, func() -> int: return 4) == 5, "Daemonic Destruction rolls one D6 per remaining wound")
	state.units[1]["wounds"] = 10
	check(Abilities.daemonic_destruction_mortals(state, 1, func() -> int: return 4) == 6, "Daemonic Destruction caps at 6 mortal wounds")

	state = _state()
	_add(state, 1, 1, 1, "chaos-spawn", Vector2.ZERO, ["EMPEROR'S CHILDREN", "BEAST"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(6, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "mercurial-host"})
	check(Abilities.scuttling_horrors_available(state, 1, 2), "Scuttling Horrors reacts to a nearby enemy move")

	state = _state()
	_add(state, 1, 1, 1, "heldrake", Vector2.ZERO, ["EMPEROR'S CHILDREN", "VEHICLE", "FLY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(6, 0), ["ADEPTUS ASTARTES", "INFANTRY", "FLY"])
	Rules.enable(state, {1: "mercurial-host"})
	check(Abilities.airborne_predator_mortals(state, 1, 2, func() -> int: return 3, func() -> int: return 2) == 4, "Airborne Predator adds 1 against FLY")

	state = _state()
	_add(state, 1, 1, 1, "shalaxi-helbane", Vector2.ZERO, ["LEGIONS OF EXCESS", "MONSTER", "CHARACTER"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "mercurial-host"})
	check(Abilities.can_reroll_advance_and_charge(state, 1), "No Prey Can Evade re-rolls Advance and Charge")

	state = _state()
	_add(state, 1, 1, 1, "daemonettes", Vector2.ZERO, ["LEGIONS OF EXCESS", "INFANTRY", "SLAANESH"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(1, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	state.squads[2]["starting_strength"] = 3
	state.squads[2]["hazard"] = true
	state.units[2]["wounds"] = 1
	Rules.enable(state, {1: "mercurial-host"})
	state.phase = "fight"
	var targets := Abilities.horrifying_beauty_targets(state, 1)
	check(targets.size() == 1 and int(targets[0]) == 2, "Horrifying Beauty targets engaged enemy units")
	check(Abilities.horrifying_beauty_modifier(state, 2) == -1, "Horrifying Beauty penalises a Below Half-strength target")

	state = _state()
	_add(state, 1, 1, 1, "daemonettes", Vector2.ZERO, ["LEGIONS OF EXCESS", "INFANTRY"])
	state.units[1]["ec_instrument_of_chaos"] = true
	state.units[1]["ec_daemonic_icon"] = true
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "mercurial-host"})
	check(Abilities.instrument_of_chaos_bonus(state, 1) == 1, "Instrument of Chaos adds 1 to Charge rolls")
	check(Abilities.daemonic_icon_leadership(state, 1) == 6, "Daemonic Icon sets Leadership 6+")

	state = _state()
	_add(state, 1, 1, 1, "fiends", Vector2.ZERO, ["LEGIONS OF EXCESS", "BEAST"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(1, 0), ["SLAANESH", "INFANTRY"])
	state.squads[2]["battle_shocked"] = true
	Rules.enable(state, {1: "mercurial-host"})
	check(Abilities.soporific_musk_penalty(state, 2) == -1, "Soporific Musk penalises Desperate Escape tests")

	print("Emperor's Children datasheet ability checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)

func AddNone(_state: Dictionary) -> void:
	pass
