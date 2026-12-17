extends SceneTree
## Focused checks for the eight remaining Emperor's Children secondary detachments.
const Rules = preload("res://scripts/edition_11/emperors_children_rules.gd")
const EffectDescriptorEngine = preload("res://scripts/edition_11/effect_descriptor_engine.gd")
const DetachmentCatalog = preload("res://scripts/edition_11/detachment_catalog.gd")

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
		"phase": "command",
		"battle_round": 1,
		"active": 1,
		"mission": {"objectives": []},
	}

func _add(state: Dictionary, id: int, squad: int, owner: int, slug: String, position: Vector2, keywords: Array, enhancement: String = "", wounds: int = 1) -> void:
	state.units[id] = {
		"definition_id": "40kdc:11e:emperors-children:" + slug,
		"owner": owner,
		"squad": squad,
		"wounds": wounds,
		"max_wounds": wounds,
		"position": position,
		"base": {"radius_inches": 1.0},
		"base_radius_inches": 1.0,
		"keywords": keywords,
		"movement": 6,
		"enhancement_id": enhancement,
		"melee_weapons": [{"id": "test-blade"}],
		"ranged_weapons": [{"id": "test-rifle"}],
	}
	if not state.squads.has(squad):
		state.squads[squad] = {"owner": owner, "starting_strength": 1, "attached": false, "name": slug, "objectives": []}

func _enable(state: Dictionary, detachment: String) -> void:
	Rules.enable(state, {1: detachment, 2: detachment})

func run() -> void:
	var supported := DetachmentCatalog.supported_for_faction("Emperor's Children")
	check(supported.size() == 10, "All 10 Emperor's Children detachments are supported (got %d)" % supported.size())
	for detachment_id: String in ["rapid-evisceration", "carnival-of-excess", "coterie-of-the-conceited", "slaaneshs-chosen", "court-of-the-phoenician", "elegant-brutes", "frenzied-host", "spectacle-of-slaughter"]:
		var found := false
		for entry: Dictionary in supported:
			if str(entry.id) == detachment_id and bool(entry.get("supported", false)):
				found = true
		check(found, "%s is supported in the catalog" % detachment_id)
	check(_count(Rules.ENHANCEMENTS, "rapid-evisceration") == 4, "Rapid Evisceration has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "carnival-of-excess") == 4, "Carnival of Excess has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "coterie-of-the-conceited") == 4, "Coterie of the Conceited has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "slaaneshs-chosen") == 4, "Slaanesh's Chosen has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "court-of-the-phoenician") == 4, "Court of the Phoenician has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "elegant-brutes") == 2, "Elegant Brutes has 2 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "frenzied-host") == 2, "Frenzied Host has 2 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "spectacle-of-slaughter") == 2, "Spectacle of Slaughter has 2 Enhancements")
	check(_count(Rules.STRATAGEMS, "rapid-evisceration") == 6, "Rapid Evisceration has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "carnival-of-excess") == 6, "Carnival of Excess has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "coterie-of-the-conceited") == 6, "Coterie of the Conceited has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "slaaneshs-chosen") == 6, "Slaanesh's Chosen has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "court-of-the-phoenician") == 6, "Court of the Phoenician has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "elegant-brutes") == 3, "Elegant Brutes has 3 Stratagems")
	check(_count(Rules.STRATAGEMS, "frenzied-host") == 3, "Frenzied Host has 3 Stratagems")
	check(_count(Rules.STRATAGEMS, "spectacle-of-slaughter") == 3, "Spectacle of Slaughter has 3 Stratagems")

	# Rapid Evisceration: Mechanised Murder.
	var state := _state()
	_add(state, 1, 1, 1, "chaos-rhino", Vector2.ZERO, ["EMPEROR'S CHILDREN", "TRANSPORT", "VEHICLE"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	_enable(state, "rapid-evisceration")
	check(Rules.mechanised_murder_applies(state, 1), "Mechanised Murder applies to Transports")
	var mechanised_ctx := {}
	var mechanised_fired := EffectDescriptorEngine.apply_to_combat(state, 1, 2, 1, false, mechanised_ctx, {"keywords": {}})
	check(Rules.hit_reroll(state, 1, 1, 2, false, {}) == "none" and str(mechanised_ctx.get("hit_reroll", "none")) == "ones" and str(mechanised_ctx.get("wound_reroll", "none")) == "ones" and mechanised_fired.any(func(row: Dictionary) -> bool: return str(row.get("id", "")) == "mechanised-hit-reroll") and mechanised_fired.any(func(row: Dictionary) -> bool: return str(row.get("id", "")) == "mechanised-wound-reroll"), "Mechanised Murder authoritative descriptors re-roll Hit/Wound 1s once")

	# Carnival of Excess: Daemonic Empowerment.
	state = _state()
	_add(state, 1, 1, 1, "noise-marines", Vector2.ZERO, ["EMPEROR'S CHILDREN", "INFANTRY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	_enable(state, "carnival-of-excess")
	check(Rules.daemonic_empowerment_applies(state, 1), "Daemonic Empowerment applies to Emperor's Children units")
	var empowered := {"name": "test rifle", "range_inches": 24.0, "attacks": 2, "strength": 4, "ap": 0, "damage": 1, "keywords": {}}
	Rules.apply_weapon_bonuses(state, 1, 1, 2, false, empowered)
	check(int(empowered["keywords"].get("sustained-hits", 0)) >= 1, "Daemonic Empowerment grants Sustained Hits 1")

	# Coterie of the Conceited: Pledges to the Dark Prince.
	state = _state()
	_add(state, 1, 1, 1, "lord-exultant", Vector2.ZERO, ["EMPEROR'S CHILDREN", "CHARACTER", "INFANTRY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	_enable(state, "coterie-of-the-conceited")
	check(Rules.add_pledge_points(state, 1, 3) == 3, "Pact points accumulate")
	check(Rules.pledge_points(state, 1) == 3, "Pact points are recorded")
	check(Rules.wound_reroll(state, 1, 1, 2, false) == "ones", "Three Pact points re-roll Wound 1s")

	# Slaanesh's Chosen: Internal Rivalries.
	state = _state()
	_add(state, 1, 1, 1, "lord-exultant", Vector2.ZERO, ["EMPEROR'S CHILDREN", "CHARACTER", "INFANTRY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	_enable(state, "slaaneshs-chosen")
	Rules.set_favoured_champions(state, 1, 1)
	check(Rules.favoured_champions(state, 1) == 1, "Favoured Champions is recorded")
	check(Rules.wound_reroll(state, 1, 1, 2, false) == "all", "Favoured Champions re-rolls Wound rolls")

	# Court of the Phoenician: Sensational Performance.
	state = _state()
	_add(state, 1, 1, 1, "noise-marines", Vector2.ZERO, ["EMPEROR'S CHILDREN", "INFANTRY"])
	_enable(state, "court-of-the-phoenician")
	state.squads[1]["charged"] = true
	check(Rules.sensational_performance_applies(state, 1), "Sensational Performance applies after a Charge")

	# Elegant Brutes: Eager to Kill.
	state = _state()
	_add(state, 1, 1, 1, "chaos-terminators", Vector2.ZERO, ["EMPEROR'S CHILDREN", "TERMINATOR", "INFANTRY"])
	_enable(state, "elegant-brutes")
	check(Rules.eager_to_kill_applies(state, 1), "Eager to Kill applies to Terminators")
	check(Rules.charge_modifier(state, 1) == 1, "Eager to Kill adds 1 to Charge rolls")

	# Frenzied Host: Frantic Focus.
	state = _state()
	_add(state, 1, 1, 1, "tormentors", Vector2.ZERO, ["EMPEROR'S CHILDREN", "BATTLELINE", "INFANTRY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	_enable(state, "frenzied-host")
	state.squads[1]["advanced_this_turn"] = true
	check(Rules.frantic_focus_applies(state, 1), "Frantic Focus applies after an Advance")
	var frantic := {"name": "test rifle", "range_inches": 24.0, "attacks": 2, "strength": 4, "ap": 0, "damage": 1, "keywords": {}}
	Rules.apply_weapon_bonuses(state, 1, 1, 2, false, frantic)
	check(int(frantic["keywords"].get("sustained-hits", 0)) >= 1, "Frantic Focus grants Sustained Hits 1")

	# Spectacle of Slaughter: Entitled to Victory.
	state = _state()
	_add(state, 1, 1, 1, "flawless-blades", Vector2.ZERO, ["EMPEROR'S CHILDREN", "FLAWLESS BLADES", "INFANTRY"])
	_enable(state, "spectacle-of-slaughter")
	check(Rules.entitled_to_victory_applies(state, 1), "Entitled to Victory applies to Flawless Blades")
	check(Rules.fights_first(state, 1), "Entitled to Victory grants Fights First")

	# Enhancement effects and target restrictions.
	state = _state()
	_add(state, 1, 1, 1, "lord-exultant", Vector2.ZERO, ["EMPEROR'S CHILDREN", "CHARACTER", "INFANTRY"], "dark-blessings")
	_enable(state, "carnival-of-excess")
	state.emperors_children["dark_blessings"] = {1: {"turn": 1}}
	check(Rules.invulnerable_save_override(state, state.units[1], false) == 3, "Dark Blessings grants a 3+ invulnerable save")
	check(Rules.enhancement_allowed_for_unit("possessed-blade", "40kdc:11e:emperors-children:lord-exultant", ["EMPEROR'S CHILDREN", "CHARACTER", "INFANTRY"]), "Possessed Blade is legal on a Lord Exultant")
	check(not Rules.enhancement_allowed_for_unit("possessed-blade", "40kdc:11e:emperors-children:flawless-blades", ["EMPEROR'S CHILDREN", "FLAWLESS BLADES", "INFANTRY"]), "Possessed Blade is not legal on Flawless Blades")
	check(Rules.enhancement_allowed_for_unit("frenzied-ferocity", "40kdc:11e:emperors-children:chaos-terminators", ["EMPEROR'S CHILDREN", "TERMINATOR", "INFANTRY"]), "Frenzied Ferocity is legal on Terminators")
	check(Rules.enhancement_allowed_for_unit("eager-patrons", "40kdc:11e:emperors-children:flawless-blades", ["EMPEROR'S CHILDREN", "FLAWLESS BLADES", "INFANTRY"]), "Eager Patrons is legal on Flawless Blades")

	print("Emperor's Children secondary detachment checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)

func _count(table: Dictionary, detachment_id: String) -> int:
	var total := 0
	for key: Variant in table:
		if str(table[key].get("detachment", "")) == detachment_id:
			total += 1
	return total
