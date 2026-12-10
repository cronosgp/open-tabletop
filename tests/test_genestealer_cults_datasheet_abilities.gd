extends SceneTree
## Focused checks for the Genestealer Cults datasheet unit-ability layer (Track A).
const Abilities = preload("res://scripts/edition_11/genestealer_cults_unit_abilities.gd")
const Rules = preload("res://scripts/edition_11/genestealer_cults_rules.gd")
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
		"definition_id": "40kdc:11e:genestealer-cults:" + slug, "squad": squad, "owner": owner,
		"wounds": wounds, "max_wounds": wounds, "position": position, "radius": 1.0,
		"keywords": keywords, "attachment_role": "leader" if attached else "bodyguard",
	}
	if not state.squads.has(squad):
		state.squads[squad] = {"owner": owner, "starting_strength": 1, "attached": attached, "name": slug, "leadership": 7}

func run() -> void:
	for capability: String in Abilities.DATASHEET_CAPABILITIES:
		check(Capabilities.known(capability) and Capabilities.supported(capability), "Registry supports %s" % capability)
		check(Abilities.owner_of(capability) in ["datasheet", "faction-rules"], "Ownership declared for %s" % capability)
	check(Abilities.DATASHEET_CAPABILITIES.size() == 46, "All 46 admitted Genestealer Cults datasheet abilities are listed")

	var state := _state()
	_add(state, 1, 1, 1, "patriarch", Vector2.ZERO, ["GENESTEALER CULTS", "INFANTRY", "PSYKER", "CHARACTER"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(4, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	_add(state, 3, 3, 2, "assault-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "host-of-ascension"})
	check(Abilities.enabled(state), "Datasheet layer enables with Genestealer Cults rules")
	check(Capabilities.enabled(state, "cosmic-horror"), "Enabling Genestealer Cults admits the datasheet ability")
	check(Abilities.cosmic_horror_targets(state, 1, 1) == [2], "Cosmic Horror targets enemies within 6\"")
	check(bool(Abilities.use_psychic_familiar(state, 1).get("ok", false)), "Psychic Familiar extends Cosmic Horror once")
	check(Abilities.psychic_familiar_available(state, 1, 1) == false, "Psychic Familiar is spent after use")

	state = _state()
	_add(state, 1, 1, 1, "clamavus", Vector2.ZERO, ["GENESTEALER CULTS", "INFANTRY", "CHARACTER"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	_add(state, 3, 3, 2, "assault-squad", Vector2(30, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "host-of-ascension"})
	check(Abilities.voice_of_new_truths_available(state, 1, 2).is_empty(), "Voice of New Truths accepts a target within 18\"")
	check(not Abilities.voice_of_new_truths_available(state, 1, 3).is_empty(), "Voice of New Truths rejects a distant target")
	var voice := Abilities.resolve_voice_of_new_truths(state, 1, 2, func() -> int: return 3)
	check(bool(voice.get("ok", false)) and bool(state.squads[2].get("battle_shocked", false)), "Voice of New Truths forces a Battle-shock test")

	state = _state()
	_add(state, 1, 1, 1, "acolyte-hybrids-with-autopistols", Vector2.ZERO, ["GENESTEALER CULTS", "INFANTRY", "BATTLELINE"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(30, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "host-of-ascension"})
	var claimed := Abilities.resolve_claimed_for_the_cult(state, 1, 1, 2, func() -> int: return 4)
	check(bool(claimed.get("ok", false)) and int(claimed.get("cp", 0)) == 1, "Claimed for the Cult gains 1CP on a 4+")

	state = _state()
	_add(state, 1, 1, 1, "neophyte-hybrids", Vector2.ZERO, ["GENESTEALER CULTS", "INFANTRY", "BATTLELINE"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(30, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "host-of-ascension"})
	check(bool(Abilities.sticky_objective(state, 1, 1, 0).get("ok", false)), "A Plan Generations in the Making sticks an objective")
	check(Abilities.objective_is_sticky(state, 0, 1), "A Plan Generations in the Making is recorded")
	state.units[1]["gsc_cult_icon"] = true
	_add(state, 9, 1, 1, "neophyte-hybrids", Vector2(0.5, 0), ["GENESTEALER CULTS", "INFANTRY"], 0)
	var icon := Abilities.resolve_cult_icon(state, 1, false, func() -> int: return 2)
	check(bool(icon.get("ok", false)) and int(icon.get("returned", 0)) == 1, "Cult Icon returns one destroyed model")

	state = _state()
	_add(state, 1, 1, 1, "abominant", Vector2.ZERO, ["GENESTEALER CULTS", "INFANTRY", "CHARACTER"], 0)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(30, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "host-of-ascension"})
	var gene := Abilities.regenerating_gene_mass(state, 1, 1, func() -> int: return 3)
	check(bool(gene.get("ok", false)) and bool(gene.get("returned", false)), "Regenerating Gene-mass returns the Abominant on a 2+")
	check(not Abilities.regenerating_gene_mass(state, 1, 1, func() -> int: return 3).get("ok", false), "Regenerating Gene-mass is once per battle")

	state = _state()
	_add(state, 1, 1, 1, "reductus-saboteur", Vector2.ZERO, ["GENESTEALER CULTS", "INFANTRY", "CHARACTER"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(5, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "host-of-ascension"})
	var mine := Abilities.planted_explosives(state, 1, 1, 2, func() -> int: return 3, func() -> int: return 2)
	check(bool(mine.get("ok", false)) and int(mine.get("mortal_wounds", 0)) == 5, "Planted Explosives deals D3+3 on a 2+")

	state = _state()
	_add(state, 1, 1, 1, "jackal-alphus", Vector2.ZERO, ["GENESTEALER CULTS", "MOUNTED", "CHARACTER"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	_add(state, 3, 3, 2, "assault-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "host-of-ascension"})
	check(bool(Abilities.set_priority_target(state, 1, 1, 2).get("ok", false)), "Priority Target records its mark")
	check(Abilities.priority_target_for(state, 1) == 2, "Priority Target is readable")

	state = _state()
	_add(state, 1, 1, 1, "sanctus", Vector2.ZERO, ["GENESTEALER CULTS", "INFANTRY", "CHARACTER"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(6, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "host-of-ascension"})
	check(bool(Abilities.set_psychic_spoor(state, 1, 2).get("ok", false)) and Abilities.psychic_spoor_prey(state, 1) == 2, "Psychic Spoor records its prey")
	check(Abilities.creeping_shadow_available(state, 1, 2), "Creeping Shadow reacts to a nearby enemy")
	check(Abilities.cloaked_assassin_applies(state, 1), "Cloaked Assassin is a Sanctus ability")

	state = _state()
	_add(state, 1, 1, 1, "atalan-jackals", Vector2.ZERO, ["GENESTEALER CULTS", "MOUNTED"])
	_add(state, 2, 1, 1, "atalan-jackals", Vector2(1, 0), ["GENESTEALER CULTS", "MOUNTED"])
	_add(state, 3, 3, 2, "intercessor-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	state.squads[1]["starting_strength"] = 2
	Rules.enable(state, {1: "host-of-ascension"})
	check(Abilities.demolition_run_mortals(state, 1, func() -> int: return 4) == 2, "Demolition Run rolls one D6 per model")

	state = _state()
	_add(state, 1, 1, 1, "goliath-rockgrinder", Vector2.ZERO, ["GENESTEALER CULTS", "VEHICLE", "TRANSPORT"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(1, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	state.squads[2]["battle_shocked"] = true
	Rules.enable(state, {1: "host-of-ascension"})
	check(Abilities.grinding_line_breaker_penalty(state, 2) == -1, "Grinding Line-breaker penalises Desperate Escape tests")

	state = _state()
	_add(state, 1, 1, 1, "aberrants", Vector2.ZERO, ["GENESTEALER CULTS", "INFANTRY"], 2, false)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	state.squads[1]["attached"] = true
	Rules.enable(state, {1: "host-of-ascension"})
	check(Abilities.hulking_bodyguards_applies(state, 1), "Hulking Bodyguards applies to a led Aberrants unit")

	state = _state()
	_add(state, 1, 1, 1, "acolyte-hybrids-with-hand-flamers", Vector2.ZERO, ["GENESTEALER CULTS", "INFANTRY", "BATTLELINE"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(1, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "host-of-ascension"})
	check(Abilities.industrialised_destruction(state, 1, 2) == 2, "Industrialised Destruction re-rolls the Wound roll near an objective")

	print("Genestealer Cults datasheet ability checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)
