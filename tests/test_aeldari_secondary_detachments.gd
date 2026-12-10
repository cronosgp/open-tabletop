extends SceneTree
## Focused checks for the thirteen remaining Aeldari secondary detachments.
const Rules = preload("res://scripts/edition_11/aeldari_rules.gd")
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
		"definition_id": "40kdc:11e:aeldari:" + slug,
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
	var supported := DetachmentCatalog.supported_for_faction("Aeldari")
	check(supported.size() == 15, "All 15 Aeldari detachments are supported (got %d)" % supported.size())
	for detachment_id: String in ["armoured-warhost", "spirit-conclave", "guardian-battlehost", "ghosts-of-the-webway", "devoted-of-ynnead", "seer-council", "aspect-host", "serpents-brood", "eldritch-raiders", "corsair-coterie", "fateful-performance", "path-of-the-outcast", "twilight-flickers"]:
		var found := false
		for entry: Dictionary in supported:
			if str(entry.id) == detachment_id and bool(entry.get("supported", false)):
				found = true
		check(found, "%s is supported in the catalog" % detachment_id)
	check(_count(Rules.ENHANCEMENTS, "armoured-warhost") == 2, "Armoured Warhost has 2 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "spirit-conclave") == 4, "Spirit Conclave has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "guardian-battlehost") == 4, "Guardian Battlehost has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "ghosts-of-the-webway") == 4, "Ghosts of the Webway has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "devoted-of-ynnead") == 4, "Devoted of Ynnead has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "seer-council") == 4, "Seer Council has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "aspect-host") == 4, "Aspect Host has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "serpents-brood") == 4, "Serpent's Brood has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "eldritch-raiders") == 4, "Eldritch Raiders has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "corsair-coterie") == 4, "Corsair Coterie has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "fateful-performance") == 2, "Fateful Performance has 2 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "path-of-the-outcast") == 2, "Path of the Outcast has 2 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "twilight-flickers") == 2, "Twilight Flickers has 2 Enhancements")
	check(_count(Rules.STRATAGEMS, "armoured-warhost") == 3, "Armoured Warhost has 3 Stratagems")
	check(_count(Rules.STRATAGEMS, "spirit-conclave") == 6, "Spirit Conclave has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "guardian-battlehost") == 6, "Guardian Battlehost has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "ghosts-of-the-webway") == 6, "Ghosts of the Webway has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "devoted-of-ynnead") == 6, "Devoted of Ynnead has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "seer-council") == 6, "Seer Council has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "aspect-host") == 6, "Aspect Host has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "serpents-brood") == 6, "Serpent's Brood has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "eldritch-raiders") == 6, "Eldritch Raiders has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "corsair-coterie") == 6, "Corsair Coterie has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "fateful-performance") == 3, "Fateful Performance has 3 Stratagems")
	check(_count(Rules.STRATAGEMS, "path-of-the-outcast") == 3, "Path of the Outcast has 3 Stratagems")
	check(_count(Rules.STRATAGEMS, "twilight-flickers") == 3, "Twilight Flickers has 3 Stratagems")

	# Armoured Warhost: Skilled Crews.
	var state := _state("armoured-warhost")
	_add(state, 1, 1, 1, "falcon", Vector2.ZERO, ["ASURYANI", "AELDARI", "VEHICLE"])
	check(Rules.skilled_crews_applies(state, 1), "Skilled Crews applies to Armoured Warhost vehicles")

	# Spirit Conclave: Shepherds of the Dead.
	state = _state("spirit-conclave")
	_add(state, 1, 1, 1, "wraithguard", Vector2.ZERO, ["ASURYANI", "AELDARI", "WRAITH CONSTRUCT", "INFANTRY"], "", 3)
	state.units[1]["wounds"] = 1
	check(Rules.shepherds_of_the_dead_applies(state, 1), "Shepherds of the Dead applies to Wraith units")
	check(Rules.regenerate_wraith(state, 1) == 1, "Shepherds of the Dead regenerates a Wraith wound")

	# Guardian Battlehost: Defend at All Costs.
	state = _state("guardian-battlehost")
	_add(state, 1, 1, 1, "guardian-defenders", Vector2.ZERO, ["ASURYANI", "AELDARI", "GUARDIANS", "INFANTRY"])
	check(Rules.defend_at_all_costs_applies(state, 1), "Defend at All Costs applies to Guardians")

	# Ghosts of the Webway: Acrobatic Onslaught.
	state = _state("ghosts-of-the-webway")
	_add(state, 1, 1, 1, "howling-banshees", Vector2.ZERO, ["ASURYANI", "AELDARI", "ASPECT WARRIORS", "INFANTRY"])
	check(Rules.acrobatic_onslaught_applies(state, 1), "Acrobatic Onslaught applies to Ghosts of the Webway units")
	check(Rules.charge_after_fallback(state, 1), "Acrobatic Onslaught allows a charge after Fall Back")

	# Devoted of Ynnead: Strength from Death.
	state = _state("devoted-of-ynnead")
	_add(state, 1, 1, 1, "the-yncarne", Vector2.ZERO, ["AELDARI", "YNNARI", "MONSTER", "CHARACTER"])
	check(Rules.strength_from_death_applies(state, 1), "Strength from Death applies to Ynnari units")

	# Seer Council: Strands of Fate.
	state = _state("seer-council")
	_add(state, 1, 1, 1, "farseer", Vector2.ZERO, ["ASURYANI", "AELDARI", "PSYKER", "FARSEER", "CHARACTER"])
	check(Rules.strands_of_fate_applies(state, 1), "Strands of Fate applies to Seer Council Psykers")

	# Aspect Host: Path of the Warrior.
	state = _state("aspect-host")
	_add(state, 1, 1, 1, "howling-banshees", Vector2.ZERO, ["ASURYANI", "AELDARI", "ASPECT WARRIORS", "INFANTRY"])
	check(Rules.path_of_the_warrior_applies(state, 1), "Path of the Warrior applies to Aspect Warriors")

	# Serpent's Brood: Boons of the Brood.
	state = _state("serpents-brood")
	_add(state, 1, 1, 1, "wraithguard", Vector2.ZERO, ["ASURYANI", "AELDARI", "WRAITH CONSTRUCT", "INFANTRY"])
	check(Rules.boons_of_the_brood_applies(state, 1), "Boons of the Brood applies to Wraith units")

	# Eldritch Raiders / Corsair Coterie: Veterans of the Void.
	state = _state("eldritch-raiders")
	_add(state, 1, 1, 1, "corsair-voidscarred", Vector2.ZERO, ["AELDARI", "ANHRATHE", "CORSAIR VOIDSCARRED", "INFANTRY"])
	check(Rules.veterans_of_the_void_applies(state, 1), "Veterans of the Void applies to Corsairs")
	state = _state("corsair-coterie")
	_add(state, 1, 1, 1, "corsair-voidscarred", Vector2.ZERO, ["AELDARI", "ANHRATHE", "CORSAIR VOIDSCARRED", "INFANTRY"])
	check(Rules.veterans_of_the_void_applies(state, 1), "Corsair Coterie grants Veterans of the Void")

	# Fateful Performance: Acrobatic Onslaught.
	state = _state("fateful-performance")
	_add(state, 1, 1, 1, "troupe", Vector2.ZERO, ["AELDARI", "HARLEQUINS", "TROUPE", "INFANTRY"])
	check(Rules.acrobatic_onslaught_applies(state, 1), "Acrobatic Onslaught applies to Harlequins")
	check(Rules.charge_after_advance(state, 1), "Acrobatic Onslaught allows a charge after Advance")

	# Path of the Outcast: Far-Reaching Doom.
	state = _state("path-of-the-outcast")
	_add(state, 1, 1, 1, "rangers", Vector2.ZERO, ["ASURYANI", "AELDARI", "RANGERS", "INFANTRY"])
	check(Rules.far_reaching_doom_applies(state, 1), "Far-Reaching Doom applies to Rangers")

	# Twilight Flickers: Dance of Distortion.
	state = _state("twilight-flickers")
	_add(state, 1, 1, 1, "troupe", Vector2.ZERO, ["AELDARI", "HARLEQUINS", "TROUPE", "INFANTRY"])
	check(Rules.dance_of_distortion_applies(state, 1), "Dance of Distortion applies to Harlequins")

	# Enhancement target restrictions.
	check(Rules.enhancement_allowed_for_unit("lucid-eye", "40kdc:11e:aeldari:farseer", ["ASURYANI", "AELDARI", "PSYKER", "FARSEER", "CHARACTER"]), "Lucid Eye is legal on a Farseer")
	check(not Rules.enhancement_allowed_for_unit("lucid-eye", "40kdc:11e:aeldari:autarch", ["ASURYANI", "AELDARI", "AUTARCH", "CHARACTER"]), "Lucid Eye is not legal on an Autarch")
	check(Rules.enhancement_allowed_for_unit("camouflaged-snipers", "40kdc:11e:aeldari:rangers", ["ASURYANI", "AELDARI", "RANGERS", "INFANTRY"]), "Camouflaged Snipers is legal on Rangers")
	check(Rules.enhancement_allowed_for_unit("light-of-clarity", "40kdc:11e:aeldari:wraithguard", ["ASURYANI", "AELDARI", "WRAITH CONSTRUCT", "INFANTRY"]), "Light of Clarity is legal on Wraith units")

	print("Aeldari secondary detachment checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)

func _count(table: Dictionary, detachment_id: String) -> int:
	var total := 0
	for key: Variant in table:
		if str(table[key].get("detachment", "")) == detachment_id:
			total += 1
	return total
