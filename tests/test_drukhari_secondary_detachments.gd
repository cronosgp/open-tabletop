extends SceneTree
## Focused checks for the seven remaining Drukhari secondary detachments.
const Rules = preload("res://scripts/edition_11/drukhari_rules.gd")
const DetachmentCatalog = preload("res://scripts/edition_11/detachment_catalog.gd")

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func _state(detachment: String) -> Dictionary:
	var state := {
		"units": {},
		"squads": {},
		"turn": 1,
		"phase": "command",
		"battle_round": 1,
		"active": 1,
		"mission": {"objectives": []},
	}
	Rules.enable(state, {1: detachment, 2: detachment})
	return state

func _add(state: Dictionary, id: int, squad: int, owner: int, slug: String, position: Vector2, keywords: Array, enhancement: String = "", wounds: int = 1) -> void:
	state.units[id] = {
		"definition_id": "40kdc:11e:drukhari:" + slug,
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

func run() -> void:
	var supported := DetachmentCatalog.supported_for_faction("Drukhari")
	check(supported.size() == 9, "All 9 Drukhari detachments are supported (got %d)" % supported.size())
	for detachment_id: String in ["reapers-wager", "spectacle-of-spite", "covenite-coterie", "kabalite-cartel", "exhibition-of-slaughter", "kabalite-agonysts", "tools-of-torment"]:
		var found := false
		for entry: Dictionary in supported:
			if str(entry.id) == detachment_id and bool(entry.get("supported", false)):
				found = true
		check(found, "%s is supported in the catalog" % detachment_id)
	check(_count(Rules.ENHANCEMENTS, "reapers-wager") == 3, "Reaper's Wager has 3 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "spectacle-of-spite") == 4, "Spectacle of Spite has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "covenite-coterie") == 4, "Covenite Coterie has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "kabalite-cartel") == 4, "Kabalite Cartel has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "exhibition-of-slaughter") == 2, "Exhibition of Slaughter has 2 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "kabalite-agonysts") == 2, "Kabalite Agonysts has 2 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "tools-of-torment") == 2, "Tools of Torment has 2 Enhancements")
	check(_count(Rules.STRATAGEMS, "reapers-wager") == 6, "Reaper's Wager has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "spectacle-of-spite") == 6, "Spectacle of Spite has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "covenite-coterie") == 6, "Covenite Coterie has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "kabalite-cartel") == 6, "Kabalite Cartel has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "exhibition-of-slaughter") == 3, "Exhibition of Slaughter has 3 Stratagems")
	check(_count(Rules.STRATAGEMS, "kabalite-agonysts") == 3, "Kabalite Agonysts has 3 Stratagems")
	check(_count(Rules.STRATAGEMS, "tools-of-torment") == 3, "Tools of Torment has 3 Stratagems")

	# Reaper's Wager: Callous Competition.
	var state := _state("reapers-wager")
	_add(state, 1, 1, 1, "kabalite-warriors", Vector2.ZERO, ["DRUKHARI", "KABAL", "INFANTRY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(bool(Rules.set_wager_winner(state, 1, "drukhari").get("ok", false)), "Reaper's Wager sets the wager winner")
	check(Rules.wager_winner(state, 1) == "drukhari", "Wager winner is recorded")
	check(Rules.wager_applies(state, 1), "Callous Competition applies to the army")
	check(Rules.hit_reroll(state, 1, 1, 2, false) == "ones", "Callous Competition re-rolls Hit 1s")

	# Spectacle of Spite: Combat Drugs.
	state = _state("spectacle-of-spite")
	_add(state, 1, 1, 1, "wyches", Vector2.ZERO, ["DRUKHARI", "WYCH CULT", "INFANTRY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(bool(Rules.select_combat_drug(state, 1, "hypex").get("ok", false)), "Spectacle of Spite selects a Combat Drug")
	check(is_equal_approx(Rules.move_bonus(state, 1), 2.0), "Hypex adds 2\" Move to Wych Cult units")
	Rules.select_combat_drug(state, 1, "adrenalight")
	check(Rules.melee_attack_bonus(state, 1, {"attacks": 2}) == 1, "Adrenalight adds 1 melee Attack")
	Rules.select_combat_drug(state, 1, "grave-lotus")
	var melee_profile := {"name": "test blade", "attacks": 2, "strength": 3, "ap": 0, "damage": 1, "keywords": {}}
	Rules.apply_weapon_bonuses(state, 1, 1, 2, true, melee_profile)
	check(int(melee_profile["strength"]) == 4, "Grave Lotus adds 1 melee Strength")

	# Covenite Coterie: Stitchflesh Abominations.
	state = _state("covenite-coterie")
	_add(state, 1, 1, 1, "wracks", Vector2.ZERO, ["DRUKHARI", "HAEMONCULUS COVENS", "INFANTRY"])
	check(Rules.stitchflesh_applies(state, 1), "Stitchflesh Abominations applies to Haemonculus Covens units")
	check(Rules.defender_wound_modifier(state, 1, 6, 4, false) == -1, "Stitchflesh Abominations subtracts 1 from high-Strength Wounds")

	# Kabalite Cartel: Murderous Agenda.
	state = _state("kabalite-cartel")
	_add(state, 1, 1, 1, "kabalite-warriors", Vector2.ZERO, ["DRUKHARI", "KABAL", "INFANTRY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(bool(Rules.select_contract(state, 1, "trophy-hunters", 2).get("ok", false)), "Kabalite Cartel selects a Contract")
	check(Rules.contract_active(state, 1) == "trophy-hunters", "Contract is recorded")

	# Exhibition of Slaughter: Exacting Cruelty.
	state = _state("exhibition-of-slaughter")
	_add(state, 1, 1, 1, "wyches", Vector2.ZERO, ["DRUKHARI", "WYCH CULT", "INFANTRY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(Rules.exacting_cruelty_applies(state, 1), "Exacting Cruelty applies to Wych Cult units")
	var cruel := {"name": "test blade", "attacks": 2, "strength": 3, "ap": 0, "damage": 1, "keywords": {}}
	Rules.apply_weapon_bonuses(state, 1, 1, 2, true, cruel)
	check(bool(cruel["keywords"].get("lethal-hits", false)), "Exacting Cruelty grants LETHAL HITS against non-Monsters/Vehicles")

	# Kabalite Agonysts: Contracted Harvest.
	state = _state("kabalite-agonysts")
	_add(state, 1, 1, 1, "kabalite-warriors", Vector2.ZERO, ["DRUKHARI", "KABAL", "INFANTRY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(Rules.contracted_harvest_applies(state, 1), "Contracted Harvest applies to Kabal units")
	var harvest := {"name": "test rifle", "range_inches": 24.0, "attacks": 2, "strength": 3, "ap": 0, "damage": 1, "keywords": {}}
	Rules.apply_weapon_bonuses(state, 1, 1, 2, false, harvest)
	check(int(harvest["keywords"].get("sustained-hits", 0)) >= 1, "Contracted Harvest grants SUSTAINED HITS 1 against non-Monsters/Vehicles")

	# Tools of Torment: Darkest Artifice.
	state = _state("tools-of-torment")
	_add(state, 1, 1, 1, "talos", Vector2.ZERO, ["DRUKHARI", "TALOS", "MONSTER"], "", 10)
	check(Rules.darkest_artifice_applies(state, 1), "Darkest Artifice applies to Cronos/Talos units")
	check(Rules.defender_wound_modifier(state, 1, 8, 6, false) == -1, "Darkest Artifice subtracts 1 from high-Strength Wounds")

	# Enhancement effects and target restrictions.
	state = _state("tools-of-torment")
	_add(state, 1, 1, 1, "talos", Vector2.ZERO, ["DRUKHARI", "TALOS", "MONSTER"], "elixir-of-the-corpse-courts", 10)
	check(Rules.invulnerable_save_override(state, state.units[1], false) == 5, "Elixir of the Corpse Courts grants a 5+ invulnerable save")
	check(Rules.enhancement_allowed_for_unit("elixir-of-the-corpse-courts", "40kdc:11e:drukhari:talos", ["DRUKHARI", "TALOS", "MONSTER"]), "Elixir of the Corpse Courts is legal on a Talos")
	check(Rules.enhancement_allowed_for_unit("leechbite-plate", "40kdc:11e:drukhari:archon", ["DRUKHARI", "ARCHON", "CHARACTER"]), "Leechbite Plate is legal on an Archon")
	check(not Rules.enhancement_allowed_for_unit("leechbite-plate", "40kdc:11e:drukhari:succubus", ["DRUKHARI", "SUCCUBUS", "CHARACTER"]), "Leechbite Plate is not legal on a Succubus")
	check(Rules.enhancement_allowed_for_unit("pharmacophex", "40kdc:11e:drukhari:succubus", ["DRUKHARI", "SUCCUBUS", "CHARACTER"]), "Pharmacophex is legal on a Succubus")

	print("Drukhari secondary detachment checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)

func _count(table: Dictionary, detachment_id: String) -> int:
	var total := 0
	for key: Variant in table:
		if str(table[key].get("detachment", "")) == detachment_id:
			total += 1
	return total
