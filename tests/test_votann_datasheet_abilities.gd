extends SceneTree
## Focused checks for the Leagues of Votann datasheet unit-ability layer (Track A).
const Abilities = preload("res://scripts/edition_11/votann_unit_abilities.gd")
const Rules = preload("res://scripts/edition_11/votann_rules.gd")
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
		"mission": {"objectives": [{"position": Vector2(0, 0), "radius": 3.0}]},
		"turn": 1,
		"phase": "movement",
		"battle_round": 1,
		"active": 1,
		"cp": {1: 2},
	}

func _add(state: Dictionary, id: int, squad: int, owner: int, slug: String, position: Vector2, keywords: Array, wounds: int = 2, attached: bool = false) -> void:
	state.units[id] = {
		"definition_id": "40kdc:11e:leagues-of-votann:" + slug,
		"squad": squad,
		"owner": owner,
		"wounds": wounds,
		"max_wounds": wounds,
		"position": position,
		"radius": 1.0,
		"keywords": keywords,
		"attachment_role": "leader" if attached else "bodyguard",
	}
	if not state.squads.has(squad):
		state.squads[squad] = {"owner": owner, "starting_strength": 1, "attached": attached, "name": slug, "leadership": 7}

func run() -> void:
	for capability: String in Abilities.DATASHEET_CAPABILITIES:
		check(Capabilities.known(capability), "Registry recognises %s" % capability)
		check(Capabilities.supported(capability), "Registry supports %s" % capability)
		check(Abilities.OWNERSHIP.has(capability), "Ownership is declared for %s" % capability)
	check(Abilities.DATASHEET_CAPABILITIES.size() == 43, "All 43 admitted Leagues of Votann datasheet abilities are listed")

	var state := _state()
	_add(state, 1, 1, 1, "uthar-the-destined", Vector2.ZERO, ["LEAGUES OF VOTANN", "INFANTRY", "CHARACTER", "EPIC HERO"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(30, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	FactionRegistry.enable_faction_rules(state, {"votann_detachment": "needgaard-oathband"})
	check(Abilities.enabled(state), "Datasheet layer enables through FactionRegistry")
	check(Capabilities.enabled(state, "ancestral-fortune"), "Enabling Leagues of Votann admits the datasheet ability")
	state.votann.yield_points[1] = 1
	var fortune := Abilities.use_ancestral_fortune(state, 1, "hit")
	check(bool(fortune.get("ok", false)) and int(fortune.get("result", 0)) == 6, "Ancestral Fortune spends 1YP for an unmodified 6")
	check(Abilities.ancestral_fortune_available(state, 1) == "Ancestral Fortune requires at least 1YP.", "Ancestral Fortune requires the YP spend")
	Abilities.end_turn(state)
	state.votann.yield_points[1] = 2
	check(Abilities.ancestral_fortune_available(state, 1).is_empty(), "Ancestral Fortune is available again on the next turn")

	state = _state()
	_add(state, 1, 1, 1, "grimnyr", Vector2.ZERO, ["LEAGUES OF VOTANN", "INFANTRY", "PSYKER", "CHARACTER"])
	_add(state, 2, 2, 1, "hearthkyn-warriors", Vector2(6, 0), ["LEAGUES OF VOTANN", "INFANTRY", "BATTLELINE"])
	_add(state, 3, 3, 2, "intercessor-squad", Vector2(40, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	state.squads[2]["battle_shocked"] = true
	Rules.enable(state, {1: "needgaard-oathband"})
	var regard := Abilities.use_grimnyrs_regard(state, 1, 2)
	check(bool(regard.get("ok", false)) and not bool(state.squads[2].get("battle_shocked", true)), "Grimnyr's Regard removes Battle-shock within 12\"")
	check(not Abilities.use_grimnyrs_regard(state, 1, 2).get("ok", false), "Grimnyr's Regard is once per battle")

	state = _state()
	_add(state, 1, 1, 1, "einhyr-champion", Vector2.ZERO, ["LEAGUES OF VOTANN", "INFANTRY", "CHARACTER", "EXOARMOUR"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(1, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	_add(state, 3, 3, 2, "assault-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "needgaard-oathband"})
	check(Abilities.mass_driver_available(state, 1, 2), "Mass Driver Accelerators needs a target in Engagement Range")
	check(not Abilities.mass_driver_available(state, 1, 3), "Mass Driver Accelerators excludes distant units")
	check(Abilities.mass_driver_mortal_wounds(state, 1, 2, func() -> int: return 6) == 6, "Mass Driver Accelerators deals D3+3 on a 6")
	check(Abilities.mass_driver_mortal_wounds(state, 1, 2, func() -> int: return 2) == 3, "Mass Driver Accelerators deals D3 on a 2-5")
	check(Abilities.mass_driver_mortal_wounds(state, 1, 2, func() -> int: return 1) == 0, "Mass Driver Accelerators deals nothing on a 1")

	state = _state()
	_add(state, 1, 1, 1, "brokhyr-iron-master", Vector2.ZERO, ["LEAGUES OF VOTANN", "INFANTRY", "CHARACTER"])
	_add(state, 2, 2, 1, "hekaton-land-fortress", Vector2(2, 0), ["LEAGUES OF VOTANN", "VEHICLE", "TRANSPORT"], 12)
	_add(state, 3, 3, 2, "intercessor-squad", Vector2(40, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	state.units[2]["wounds"] = 6
	Rules.enable(state, {1: "needgaard-oathband"})
	state.phase = "movement"
	var repair := Abilities.forgewrought_repair(state, 1, 1, 2, func() -> int: return 2)
	check(bool(repair.get("ok", false)) and int(repair.get("healed", 0)) == 2, "Forgewrought Expertise repairs D3 wounds")
	check(not Abilities.forgewrought_repair(state, 1, 1, 2, func() -> int: return 1).get("ok", false), "Forgewrought Expertise repairs each unit once per turn")
	check(Abilities.lone_operative_active(state, 1), "Brôkhyr Guild Support grants Lone Operative near a friendly Vehicle")

	state = _state()
	_add(state, 1, 1, 1, "cthonian-beserks", Vector2.ZERO, ["LEAGUES OF VOTANN", "INFANTRY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(30, 0), ["ADEPTUS ASTARTES", "INFANTRY"], 2)
	Rules.enable(state, {1: "needgaard-oathband"})
	check(Abilities.cyberstimms_returns(state, 1, 1, func() -> int: return 4), "Cyberstimms fights back on a 4+")
	check(Abilities.relentless_avalanche_discount(state, 1, 1, "heroic-intervention") == 0, "Relentless Avalanche only applies to Berehk Stornbröw")

	state = _state()
	_add(state, 1, 1, 1, "hearthkyn-warriors", Vector2.ZERO, ["LEAGUES OF VOTANN", "INFANTRY", "BATTLELINE"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(40, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "needgaard-oathband"})
	state.phase = "command"
	var sticky := Abilities.sticky_objective(state, 1, 1, 0)
	check(bool(sticky.get("ok", false)) and Abilities.objective_is_sticky(state, 0, 1), "Luck Has. Need Keeps. Toil Earns sticks an objective")

	state = _state()
	_add(state, 1, 1, 1, "hernkyn-pioneers", Vector2.ZERO, ["LEAGUES OF VOTANN", "MOUNTED"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(40, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "needgaard-oathband"})
	check(bool(Abilities.outflank_to_reserves(state, 1).get("ok", false)), "Outflanking Mag-riders returns an unengaged unit to Strategic Reserves")

	state = _state()
	_add(state, 1, 1, 1, "hernkyn-yaegirs", Vector2.ZERO, ["LEAGUES OF VOTANN", "INFANTRY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(7, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "needgaard-oathband"})
	check(Abilities.pragmatic_hunters_distance(state, 1, 2, func() -> int: return 5) == 5, "Pragmatic Hunters moves D6\" after a nearby enemy move")

	state = _state()
	_add(state, 1, 1, 1, "buri-aegnirssen", Vector2.ZERO, ["LEAGUES OF VOTANN", "INFANTRY", "CHARACTER", "EPIC HERO"], 0)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(40, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "needgaard-oathband"})
	var fortitude := Abilities.grudge_fuelled_fortitude(state, 1, 1, func() -> int: return 2)
	check(bool(fortitude.get("ok", false)) and bool(fortitude.get("returned", false)) and int(state.units[1].get("wounds", 0)) > 0, "Grudge-fuelled Fortitude returns Buri on a 2+")
	check(not Abilities.grudge_fuelled_fortitude(state, 1, 1, func() -> int: return 2).get("ok", false), "Grudge-fuelled Fortitude is once per battle")

	state = _state()
	_add(state, 1, 1, 1, "ironkin-steeljacks-with-heavy-volkanite-disintegrators", Vector2.ZERO, ["LEAGUES OF VOTANN", "INFANTRY", "IRONKIN STEELJACKS"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(40, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	state.mission.objectives = [{"position": Vector2(30, 0), "radius": 3.0}]
	_add(state, 3, 3, 2, "assault-squad", Vector2(30, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "needgaard-oathband"})
	check(Abilities.preymark_precision(state, 1, 3, true), "Preymark Crest grants Precision on a critical wound near an objective")
	check(not Abilities.preymark_precision(state, 1, 3, false), "Preymark Crest requires a critical wound")
	check(Abilities.purge_response_threshold(state, 1) == 5, "Purge Response scores overwatch hits on 5+ without Fortify Takeover")

	# No double application: the rules file already owns the Advance bonus.
	state = _state()
	_add(state, 1, 1, 1, "einhyr-champion", Vector2.ZERO, ["LEAGUES OF VOTANN", "INFANTRY", "CHARACTER", "EXOARMOUR"], 2, true)
	_add(state, 2, 1, 1, "einhyr-hearthguard", Vector2(1, 0), ["LEAGUES OF VOTANN", "INFANTRY", "EXOARMOUR"])
	_add(state, 3, 3, 2, "intercessor-squad", Vector2(40, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "needgaard-oathband"})
	check(Rules.advance_bonus(state, 1) == 1, "Exemplar of the Einhyr keeps its direct-call Advance bonus")
	check(FactionRegistry.hook_advance_bonus(state, 1) == 0, "The datasheet layer does not re-apply the Advance bonus")

	print("Leagues of Votann datasheet ability checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)
