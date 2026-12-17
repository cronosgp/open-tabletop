extends SceneTree
## Focused checks for the seven remaining Grey Knights secondary detachments.
const Rules = preload("res://scripts/edition_11/grey_knights_rules.gd")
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
		"definition_id": "40kdc:11e:grey-knights:" + slug,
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
	var supported := DetachmentCatalog.supported_for_faction("Grey Knights")
	check(supported.size() == 9, "All 9 Grey Knights detachments are supported (got %d)" % supported.size())
	for detachment_id: String in ["hallowed-conclave", "banishers", "sanctic-spearhead", "augurium-task-force", "argent-assault", "fires-of-purgation", "immaterial-interdiction"]:
		var found := false
		for entry: Dictionary in supported:
			if str(entry.id) == detachment_id and bool(entry.get("supported", false)):
				found = true
		check(found, "%s is supported in the catalog" % detachment_id)
	check(_count(Rules.ENHANCEMENTS, "hallowed-conclave") == 4, "Hallowed Conclave has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "banishers") == 4, "Banishers has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "sanctic-spearhead") == 4, "Sanctic Spearhead has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "augurium-task-force") == 4, "Augurium Task Force has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "argent-assault") == 2, "Argent Assault has 2 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "fires-of-purgation") == 2, "Fires of Purgation has 2 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "immaterial-interdiction") == 2, "Immaterial Interdiction has 2 Enhancements")
	check(_count(Rules.STRATAGEMS, "hallowed-conclave") == 6, "Hallowed Conclave has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "banishers") == 6, "Banishers has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "sanctic-spearhead") == 6, "Sanctic Spearhead has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "augurium-task-force") == 6, "Augurium Task Force has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "argent-assault") == 3, "Argent Assault has 3 Stratagems")
	check(_count(Rules.STRATAGEMS, "fires-of-purgation") == 3, "Fires of Purgation has 3 Stratagems")
	check(_count(Rules.STRATAGEMS, "immaterial-interdiction") == 3, "Immaterial Interdiction has 3 Stratagems")

	# Hallowed Conclave: Duty Before All.
	var state := _state()
	_add(state, 1, 1, 1, "brotherhood-terminator-squad", Vector2.ZERO, ["GREY KNIGHTS", "TERMINATOR", "INFANTRY"])
	_enable(state, "hallowed-conclave")
	check(Rules.duty_before_all_applies(state, 1), "Duty Before All applies to Grey Knights Terminators")
	check(Rules.charge_after_fallback(state, 1), "Duty Before All allows a charge after Fall Back")
	check(Rules.shoot_after_fallback(state, 1), "Duty Before All allows shooting after Fall Back")

	# Banishers: Channelled Force.
	state = _state()
	_add(state, 1, 1, 1, "brotherhood-terminator-squad", Vector2.ZERO, ["GREY KNIGHTS", "TERMINATOR", "INFANTRY"])
	_enable(state, "banishers")
	check(bool(Rules.channelled_force(state, 1, "sustained-hits").get("ok", false)), "Channelled Force selects Sustained Hits")
	check(bool(Rules.channelled_force(state, 1, "lethal-hits").get("ok", false)), "Channelled Force selects Lethal Hits")

	# Sanctic Spearhead: Mailed Fist.
	state = _state()
	_add(state, 1, 1, 1, "nemesis-dreadknight", Vector2.ZERO, ["GREY KNIGHTS", "VEHICLE", "WALKER"])
	_enable(state, "sanctic-spearhead")
	check(Rules.mailed_fist_applies(state, 1), "Mailed Fist applies to Grey Knights Vehicles")
	check(Rules.advance_override(state, 1) == 6, "Mailed Fist authoritative descriptor fixes Advance at +6\" without a roll")

	# Augurium Task Force: Prescient Redeployment.
	state = _state()
	_add(state, 1, 1, 1, "brotherhood-terminator-squad", Vector2.ZERO, ["GREY KNIGHTS", "TERMINATOR", "INFANTRY"])
	_enable(state, "augurium-task-force")
	state.battle_round = 1
	check(not Rules.prescient_redeployment_applies(state, 1), "Prescient Redeployment is not available in the first battle round")
	state.battle_round = 2
	check(Rules.prescient_redeployment_applies(state, 1), "Prescient Redeployment is available from the second battle round")

	# Argent Assault: Dauntless Champions.
	state = _state()
	_add(state, 1, 1, 1, "paladin-squad", Vector2.ZERO, ["GREY KNIGHTS", "TERMINATOR", "INFANTRY", "PALADIN SQUAD"])
	_enable(state, "argent-assault")
	check(Rules.dauntless_champions_applies(state, 1), "Dauntless Champions applies to Paladin Squads")

	# Fires of Purgation: Searing Soulflame.
	state = _state()
	_add(state, 1, 1, 1, "purgation-squad", Vector2.ZERO, ["GREY KNIGHTS", "INFANTRY", "PURGATION SQUAD"])
	_enable(state, "fires-of-purgation")
	check(Rules.searing_soulflame_applies(state, 1), "Searing Soulflame applies to Purgation Squads")

	# Immaterial Interdiction: Echojump.
	state = _state()
	_add(state, 1, 1, 1, "interceptor-squad", Vector2.ZERO, ["GREY KNIGHTS", "INFANTRY", "INTERCEPTOR SQUAD"])
	_enable(state, "immaterial-interdiction")
	check(Rules.echojump_applies(state, 1), "Echojump applies to Interceptor Squads")

	# Enhancement effects.
	state = _state()
	_add(state, 1, 1, 1, "brotherhood-terminator-squad", Vector2.ZERO, ["GREY KNIGHTS", "TERMINATOR", "INFANTRY"], "sanctic-reaper")
	_enable(state, "hallowed-conclave")
	check(Rules.melee_attack_bonus(state, 1, {}) == 3, "Sanctic Reaper adds 3 melee Attacks")

	state = _state()
	_add(state, 1, 1, 1, "paladin-squad", Vector2.ZERO, ["GREY KNIGHTS", "TERMINATOR", "INFANTRY"], "psychic-celerity")
	_enable(state, "argent-assault")
	check(Rules.charge_modifier(state, 1) == 1, "Psychic Celerity adds 1 to Charge rolls")

	state = _state()
	_add(state, 1, 1, 1, "interceptor-squad", Vector2.ZERO, ["GREY KNIGHTS", "INFANTRY", "INTERCEPTOR SQUAD"], "astral-overlap")
	_enable(state, "immaterial-interdiction")
	check(Rules.unit_has_stealth(state, 1), "Astral Overlap grants Stealth")

	state = _state()
	_add(state, 1, 1, 1, "purgation-squad", Vector2.ZERO, ["GREY KNIGHTS", "INFANTRY", "PURGATION SQUAD"], "boons-of-deimos")
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	_enable(state, "fires-of-purgation")
	var profile := {"range_inches": 24.0, "strength": 4, "ap": 0, "damage": 1, "keywords": {}}
	Rules.apply_weapon_bonuses(state, 1, 1, 2, false, profile)
	check(int(profile["strength"]) == 6, "Boons of Deimos adds 2 Strength to ranged attacks")

	state = _state()
	_add(state, 1, 1, 1, "brotherhood-terminator-squad", Vector2.ZERO, ["GREY KNIGHTS", "TERMINATOR", "INFANTRY"], "the-sixty-sixth-seal")
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	_enable(state, "banishers")
	var sealed := {"range_inches": 24.0, "strength": 4, "ap": 0, "damage": 1, "keywords": {}}
	Rules.apply_weapon_bonuses(state, 1, 1, 2, false, sealed)
	check(int(sealed["ap"]) == -1, "The Sixty-sixth Seal improves AP by 1")

	state = _state()
	_add(state, 1, 1, 1, "brotherhood-terminator-squad", Vector2.ZERO, ["GREY KNIGHTS", "TERMINATOR", "INFANTRY"], "sigil-of-the-hunt")
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	_enable(state, "banishers")
	check(Rules.hit_reroll(state, 1, 1, 2, false) == "ones", "Sigil of the Hunt re-rolls Hit 1s")

	# Enhancement target restrictions.
	check(Rules.enhancement_allowed_for_unit("eye-of-the-augurium", "40kdc:11e:grey-knights:grand-master", ["GREY KNIGHTS", "CHARACTER", "TERMINATOR", "INFANTRY"]), "Eye of the Augurium is legal on a Grey Knights Character")
	check(not Rules.enhancement_allowed_for_unit("eye-of-the-augurium", "40kdc:11e:grey-knights:purgation-squad", ["GREY KNIGHTS", "INFANTRY", "PURGATION SQUAD"]), "Eye of the Augurium is not legal on a Purgation Squad")
	check(Rules.enhancement_allowed_for_unit("sanctic-reaper", "40kdc:11e:grey-knights:brotherhood-terminator-squad", ["GREY KNIGHTS", "TERMINATOR", "INFANTRY"]), "Sanctic Reaper is legal on Grey Knights Terminators")
	check(not Rules.enhancement_allowed_for_unit("sanctic-reaper", "40kdc:11e:grey-knights:purgation-squad", ["GREY KNIGHTS", "INFANTRY"]), "Sanctic Reaper is not legal on non-Terminators")
	check(Rules.enhancement_allowed_for_unit("precognicient-volleys", "40kdc:11e:grey-knights:purgation-squad", ["GREY KNIGHTS", "INFANTRY", "PURGATION SQUAD"]), "Precognicient Volleys is legal on Purgation Squads")
	check(Rules.enhancement_allowed_for_unit("predestined-coordinates", "40kdc:11e:grey-knights:interceptor-squad", ["GREY KNIGHTS", "INFANTRY", "INTERCEPTOR SQUAD"]), "Predestined Coordinates is legal on Interceptor Squads")

	print("Grey Knights secondary detachment checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)

func _count(table: Dictionary, detachment_id: String) -> int:
	var total := 0
	for key: Variant in table:
		if str(table[key].get("detachment", "")) == detachment_id:
			total += 1
	return total
