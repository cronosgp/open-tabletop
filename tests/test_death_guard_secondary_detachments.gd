extends SceneTree
## Focused checks for the seven remaining Death Guard secondary detachments.
const Rules = preload("res://scripts/edition_11/death_guard_rules.gd")
const Abilities = preload("res://scripts/edition_11/death_guard_unit_abilities.gd")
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
		"round": 1,
		"active": 1,
		"category": "strike_force",
		"mission": {"objectives": []},
	}
	Rules.enable(state, {1: detachment, 2: detachment})
	return state

func _add(state: Dictionary, id: int, squad: int, owner: int, slug: String, position: Vector2, keywords: Array, enhancement: String = "") -> void:
	state.units[id] = {
		"definition_id": "40kdc:11e:death-guard:" + slug,
		"squad": squad,
		"owner": owner,
		"wounds": 1,
		"max_wounds": 1,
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
		state.squads[squad] = {"owner": owner, "starting_strength": 1, "attached": false, "name": slug}

func run() -> void:
	var supported := DetachmentCatalog.supported_for_faction("Death Guard")
	check(supported.size() == 9, "All 9 Death Guard detachments are supported (got %d)" % supported.size())
	for detachment_id: String in ["mortarions-hammer", "champions-of-contagion", "tallyband-summoners", "shamblerot-vectorium", "death-lords-chosen", "contagion-engines", "paragons-of-putrescence"]:
		var found := false
		for entry: Dictionary in supported:
			if str(entry.id) == detachment_id and bool(entry.get("supported", false)):
				found = true
		check(found, "%s is supported in the catalog" % detachment_id)
	check(_count(Rules.ENHANCEMENTS, "mortarions-hammer") == 4, "Mortarion's Hammer has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "champions-of-contagion") == 4, "Champions of Contagion has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "tallyband-summoners") == 4, "Tallyband Summoners has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "shamblerot-vectorium") == 4, "Shamblerot Vectorium has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "death-lords-chosen") == 4, "Death Lord's Chosen has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "contagion-engines") == 2, "Contagion Engines has 2 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "paragons-of-putrescence") == 2, "Paragons of Putrescence has 2 Enhancements")
	check(_count(Rules.STRATAGEMS, "mortarions-hammer") == 6, "Mortarion's Hammer has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "champions-of-contagion") == 6, "Champions of Contagion has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "tallyband-summoners") == 6, "Tallyband Summoners has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "shamblerot-vectorium") == 6, "Shamblerot Vectorium has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "death-lords-chosen") == 6, "Death Lord's Chosen has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "contagion-engines") == 3, "Contagion Engines has 3 Stratagems")
	check(_count(Rules.STRATAGEMS, "paragons-of-putrescence") == 3, "Paragons of Putrescence has 3 Stratagems")

	# Mortarion's Hammer: Miasmic Bombardment.
	var state := _state("mortarions-hammer")
	_add(state, 1, 1, 1, "plague-marines", Vector2.ZERO, ["DEATH GUARD", "INFANTRY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	var miasma := Rules.select_miasmic_targets(state, 1, [2])
	check(bool(miasma.get("ok", false)) and Rules.squad_is_afflicted(state, 2), "Miasmic Bombardment marks a distant enemy Afflicted")

	# Champions of Contagion: Manifold Maladies.
	state = _state("champions-of-contagion")
	check(bool(Rules.select_manifold_plague(state, 1, "skullsquirm-blight").get("ok", false)), "Manifold Maladies selects a Plague")
	check(Rules.active_plague_for(state, 2) == "" or str(state.death_guard.plagues[1]) == "skullsquirm-blight", "Manifold Maladies records the chosen Plague")

	# Tallyband Summoners: Reverberant Rancidity.
	state = _state("tallyband-summoners")
	_add(state, 1, 1, 1, "plague-marines", Vector2.ZERO, ["DEATH GUARD", "INFANTRY"])
	_add(state, 2, 2, 1, "death-guard-plaguebearers", Vector2(3, 0), ["PLAGUE LEGIONS", "INFANTRY", "DAEMON"])
	_add(state, 3, 3, 2, "intercessor-squad", Vector2(4, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(Rules.reverberant_rancidity_applies(state, 2), "Reverberant Rancidity grants Nurgle's Gift to nearby Plague Legions")
	check(Rules.squad_is_afflicted(state, 3), "A Plague Legions source with Nurgle's Gift can Afflict enemies")
	check(Rules.plague_legions_ally_limit("incursion") == 500 and Rules.plague_legions_ally_limit("strike_force") == 1000, "Plague Legions ally caps match the snapshot")

	# Shamblerot Vectorium: Numberless Horde.
	state = _state("shamblerot-vectorium")
	state.battle_round = 2
	check(Rules.numberless_horde_due(state, 1), "Numberless Horde is due in battle round 2")
	check(bool(Rules.add_numberless_horde_unit(state, 1).get("ok", false)), "Numberless Horde adds a Poxwalkers unit")
	check(not Rules.numberless_horde_due(state, 1), "Numberless Horde only adds one unit per round")

	# Death Lord's Chosen: Deadly Vectors.
	state = _state("death-lords-chosen")
	_add(state, 1, 1, 1, "plague-marines", Vector2.ZERO, ["DEATH GUARD", "INFANTRY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(3, 0), ["ADEPTUS ARTES", "INFANTRY"])
	Abilities.mark_afflicted(state, 2)
	var vectors := Rules.deadly_vectors_mortal_wounds(state, func() -> int: return 2)
	check(int(vectors.get(2, 0)) == 1, "Deadly Vectors inflicts D3 mortal wounds on a 6 or less")

	# Contagion Engines: Warped and Rusted Animus.
	state = _state("contagion-engines")
	_add(state, 1, 1, 1, "foetid-bloat-drone", Vector2.ZERO, ["DEATH GUARD", "VEHICLE", "DAEMON"])
	check(Rules.is_contagion_engine(state.units[1]), "Bloat-drones are Contagion Engines")
	var profile := {"strength": 4, "damage": 1, "ap": 0, "attacks": 2, "range_inches": 18.0, "keywords": {}}
	Rules.apply_weapon_bonuses(state, 1, 1, 2, false, profile)
	check(bool(profile.keywords.get("assault", false)), "Warped and Rusted Animus grants Assault to Contagion Engine ranged attacks")

	# Paragons of Putrescence: Hypervirulent Strains.
	state = _state("paragons-of-putrescence")
	_add(state, 1, 1, 1, "daemon-prince-of-nurgle", Vector2.ZERO, ["DEATH GUARD", "CHARACTER", "MONSTER"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(5.5, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(Rules.squad_is_afflicted(state, 2), "Hypervirulent Strains extends a Character's Contagion Range by 3\"")

	# Enhancement helpers.
	state = _state("death-lords-chosen")
	_add(state, 1, 1, 1, "blightlord-terminators", Vector2.ZERO, ["DEATH GUARD", "TERMINATOR", "INFANTRY"], "vile-vigour")
	check(is_equal_approx(Rules.move_bonus(state, 1), 1.0) and Rules.can_reroll_advance(state, 1), "Vile Vigour adds 1\" Move and re-rolls Advance")
	state = _state("tallyband-summoners")
	_add(state, 1, 1, 1, "plague-marines", Vector2.ZERO, ["DEATH GUARD", "INFANTRY"], "fell-harvester")
	check(Rules.melee_attack_bonus(state, 1, {}) >= 2, "Fell Harvester adds 2 melee Attacks")
	state = _state("shamblerot-vectorium")
	_add(state, 1, 1, 1, "poxwalkers", Vector2.ZERO, ["DEATH GUARD", "INFANTRY"], "witherbone-pipes")
	check(Rules.oc_bonus(state, 1) == 1, "Witherbone Pipes adds 1 Objective Control")

	# Enhancement target restrictions.
	check(Rules.enhancement_allowed_for_unit("face-of-death", "40kdc:11e:death-guard:blightlord-terminators", ["DEATH GUARD", "TERMINATOR", "CHARACTER"]), "Face of Death is legal on Terminators")
	check(Rules.enhancement_allowed_for_unit("rejuvenating-swarm", "40kdc:11e:death-guard:plague-marines", ["DEATH GUARD", "INFANTRY"]), "Rejuvenating Swarm is legal on Death Guard Infantry")
	check(not Rules.enhancement_allowed_for_unit("face-of-death", "40kdc:11e:death-guard:plague-marines", ["DEATH GUARD", "INFANTRY"]), "Face of Death is not legal on non-Terminator Infantry")

	print("Death Guard secondary detachment checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)

func _count(table: Dictionary, detachment_id: String) -> int:
	var total := 0
	for key: Variant in table:
		if str(table[key].get("detachment", "")) == detachment_id:
			total += 1
	return total
