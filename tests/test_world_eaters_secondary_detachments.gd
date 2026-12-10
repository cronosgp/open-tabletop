extends SceneTree
## Focused checks for the six World Eaters secondary detachments.
const Rules = preload("res://scripts/edition_11/world_eaters_rules.gd")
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

func _add(state: Dictionary, id: int, squad: int, owner: int, slug: String, position: Vector2, keywords: Array, role: String = "", enhancement: String = "") -> void:
	state.units[id] = {
		"definition_id": "40kdc:11e:world-eaters:" + slug,
		"squad": squad,
		"owner": owner,
		"wounds": 1,
		"max_wounds": 1,
		"position": position,
		"base": {"radius_inches": 1.0},
		"base_radius_inches": 1.0,
		"keywords": keywords,
		"movement": 6,
		"attachment_role": role,
		"enhancement_id": enhancement,
		"melee_weapons": [{"id": "test-blade"}],
	}
	if not state.squads.has(squad):
		state.squads[squad] = {"owner": owner, "starting_strength": 1, "attached": role != "", "name": slug}

func run() -> void:
	var supported := DetachmentCatalog.supported_for_faction("World Eaters")
	check(supported.size() == 8, "All 8 World Eaters detachments are supported (got %d)" % supported.size())
	for detachment_id: String in ["cult-of-blood", "khorne-daemonkin", "possessed-slaughterband", "goretrack-onslaught", "brazen-engines", "butchers-of-khorne"]:
		var rec: Dictionary = {}
		for entry: Dictionary in supported:
			if str(entry.id) == detachment_id:
				rec = entry
		check(not rec.is_empty() and bool(rec.get("supported", false)), "%s is supported in the catalog" % detachment_id)
	check(_count(Rules.ENHANCEMENTS, "cult-of-blood") == 4, "Cult of Blood has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "khorne-daemonkin") == 4, "Khorne Daemonkin has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "possessed-slaughterband") == 4, "Possessed Slaughterband has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "goretrack-onslaught") == 4, "Goretrack Onslaught has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "brazen-engines") == 2, "Brazen Engines has 2 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "butchers-of-khorne") == 2, "Butchers of Khorne has 2 Enhancements")
	check(_count(Rules.STRATAGEMS, "cult-of-blood") == 6, "Cult of Blood has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "khorne-daemonkin") == 6, "Khorne Daemonkin has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "possessed-slaughterband") == 6, "Possessed Slaughterband has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "goretrack-onslaught") == 6, "Goretrack Onslaught has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "brazen-engines") == 3, "Brazen Engines has 3 Stratagems")
	check(_count(Rules.STRATAGEMS, "butchers-of-khorne") == 3, "Butchers of Khorne has 3 Stratagems")

	# Cult of Blood: Idols of Khorne.
	var state := _state("cult-of-blood")
	_add(state, 1, 1, 1, "daemon-prince-of-khorne", Vector2.ZERO, ["WORLD EATERS", "MONSTER", "CHARACTER"])
	_add(state, 2, 2, 1, "jakhals", Vector2(3, 0), ["WORLD EATERS", "JAKHALS", "INFANTRY"])
	_add(state, 3, 3, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	var idol := Rules.select_idol_of_khorne(state, 1, "infinite-rage")
	check(bool(idol.get("ok", false)), "Cult of Blood selects an Idol of Khorne")
	check(Rules.hit_bonus(state, 2, 2, 3, false) == 1, "Idol of Infinite Rage adds +1 Hit to Jakhals in the aura")
	check(Rules.attacker_wound_modifier(state, 2, 2, 3, false) == 1, "Idol of Infinite Rage adds +1 Wound to Jakhals in the aura")
	check(not Rules.select_idol_of_khorne(state, 1, "infinite-rage").get("ok", false), "Each Idol can only be selected once per battle")
	state.turn = 2
	state.phase = "command"
	check(bool(Rules.select_idol_of_khorne(state, 1, "burning-wrath").get("ok", false)), "A second Idol can be selected in a later Command phase")
	check(is_equal_approx(Rules.move_bonus(state, 2), 1.0) and Rules.advance_bonus(state, 2) == 1 and Rules.charge_modifier(state, 2) >= 1, "Idol of Burning Wrath adds Move, Advance and Charge")

	# Khorne Daemonkin: Blood Tithe.
	state = _state("khorne-daemonkin")
	_add(state, 1, 1, 1, "world-eaters-bloodletters", Vector2.ZERO, ["BLOOD LEGIONS", "INFANTRY", "DAEMON"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	var tithe := Rules.gain_blood_tithe(state, 1, func() -> int: return 3)
	check(int(tithe.get("points", 0)) == 1, "Blood Tithe gains a point on a 3+")
	check(int(Rules.gain_blood_tithe(state, 1, func() -> int: return 2).get("gained", 1)) == 0, "Blood Tithe does not gain on a 1-2")
	state.world_eaters.blood_tithe[1] = 2
	check(bool(Rules.spend_blood_tithe(state, 1, "enraged-abjuration").get("ok", false)), "Enraged Abjuration spends 2 BTP")
	var fnp: Array = Rules.feels_no_pain_for_unit(state, state.units[1])
	check(fnp.any(func(entry: Variant) -> bool: return entry is Dictionary and int(entry.get("target", 0)) == 5 and str(entry.get("against", "")) == "psychic"), "Enraged Abjuration grants FNP 5+ vs Psychic")
	state.world_eaters.blood_tithe[1] = 5
	check(bool(Rules.spend_blood_tithe(state, 1, "might-of-khorne").get("ok", false)), "Might of Khorne spends 5 BTP")
	check(Rules.has_blessing(state, 1, "warp-blades", 1), "Might of Khorne grants Blood Legions the Blessings of Khorne")
	var profile := {"strength": 4, "damage": 1, "ap": 0, "attacks": 2, "keywords": {}}
	state.world_eaters.blood_tithe[1] = 3
	Rules.spend_blood_tithe(state, 1, "daemonic-rage")
	Rules.apply_weapon_bonuses(state, 1, 1, 2, true, profile)
	check(bool(profile.keywords.get("lance", false)), "Daemonic Rage grants Lance to Blood Legions melee weapons")
	check(Rules.blood_tithe_ally_limit("incursion") == 500 and Rules.blood_tithe_ally_limit("strike_force") == 1000, "Blood Tithe ally point caps match the snapshot")

	# Possessed Slaughterband: Brazen Fury.
	state = _state("possessed-slaughterband")
	_add(state, 1, 1, 1, "eightbound", Vector2.ZERO, ["WORLD EATERS", "POSSESSED", "INFANTRY"])
	check(Rules.brazen_fury_distance(state, 1, func() -> int: return 4) == 4, "Brazen Fury moves D6 inches")
	_add(state, 2, 1, 1, "slaughterbound", Vector2(1, 0), ["WORLD EATERS", "POSSESSED", "CHARACTER"], "leader", "malicious-vigour")
	check(Rules.brazen_fury_distance(state, 1, func() -> int: return 1) == 6, "Malicious Vigour treats Brazen Fury as a 6")

	# Goretrack Onslaught: Rush to the Fray.
	state = _state("goretrack-onslaught")
	_add(state, 1, 1, 1, "khorne-berzerkers", Vector2.ZERO, ["WORLD EATERS", "INFANTRY"])
	Rules.mark_disembarked(state, 1)
	check(Rules.charge_modifier(state, 1) >= 1, "Rush to the Fray adds +1 to Charge rolls after disembarking")
	var rush_profile := {"strength": 4, "damage": 1, "ap": 0, "attacks": 2, "keywords": {}}
	Rules.apply_weapon_bonuses(state, 1, 1, 2, true, rush_profile)
	check(bool(rush_profile.keywords.get("lance", false)), "Rush to the Fray grants Lance after disembarking")

	# Brazen Engines: Rampaging Terrors.
	state = _state("brazen-engines")
	state.phase = "fight"
	_add(state, 1, 1, 1, "world-eaters-defiler", Vector2.ZERO, ["WORLD EATERS", "VEHICLE", "DAEMON"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(2, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(Rules.terror_of_khorne_applies(state, 1), "Terror of Khorne applies to a Daemon Vehicle")
	var terror := Rules.select_terror_of_khorne_target(state, 1, 2)
	check(bool(terror.get("ok", false)) and int(terror.get("battle_shock_modifier", 0)) == -1, "Terror of Khorne forces a Battle-shock test at -1")
	check(not Rules.select_terror_of_khorne_target(state, 1, 2).get("ok", false), "Terror of Khorne cannot target the same unit twice in a phase")
	check(Rules.terror_of_khorne_test_modifier(state, 2) == -1, "Terror of Khorne test modifier is recorded")

	# Butchers of Khorne: Adamantine Avalanche.
	state = _state("butchers-of-khorne")
	state.phase = "fight"
	_add(state, 1, 1, 1, "world-eaters-chaos-terminators", Vector2.ZERO, ["WORLD EATERS", "TERMINATOR", "TERMINATOR SQUAD", "INFANTRY"])
	var avalanche := Rules.activate_adamantine_avalanche(state, 1, "martial-excellence", 1)
	check(bool(avalanche.get("ok", false)), "Adamantine Avalanche activates a Blessing for Terminators")
	check(Rules.has_blessing(state, 1, "martial-excellence", 1), "Adamantine Avalanche blessing is active for the Terminator Squad")
	check(not Rules.has_blessing(state, 1, "martial-excellence", 2), "Adamantine Avalanche does not leak to non-Terminator squads")

	# Enhancement eligibility spot checks.
	check(Rules.enhancement_allowed_for_unit("talons-of-butchery", "40kdc:11e:world-eaters:world-eaters-maulerfiend", ["WORLD EATERS", "VEHICLE"]), "Talons of Butchery is legal on a Maulerfiend")
	check(not Rules.enhancement_allowed_for_unit("talons-of-butchery", "40kdc:11e:world-eaters:khorne-berzerkers", ["WORLD EATERS", "INFANTRY"]), "Talons of Butchery is not legal on Berzerkers")
	check(Rules.enhancement_allowed_for_unit("sanctified-in-slaughter", "40kdc:11e:world-eaters:world-eaters-chaos-terminators", ["WORLD EATERS", "TERMINATOR"]), "Sanctified in Slaughter is legal on Terminators")
	check(Rules.enhancement_allowed_for_unit("malicious-vigour", "40kdc:11e:world-eaters:slaughterbound", ["WORLD EATERS", "DAEMON", "CHARACTER"]), "Malicious Vigour is legal on a Slaughterbound")
	check(Rules.enhancement_allowed_for_unit("murder-forged-entity", "40kdc:11e:world-eaters:world-eaters-defiler", ["WORLD EATERS", "VEHICLE"]), "Murder-Forged Entity is legal on a Vehicle")

	print("World Eaters secondary detachment checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)

func _count(table: Dictionary, detachment_id: String) -> int:
	var total := 0
	for key: Variant in table:
		if str(table[key].get("detachment", "")) == detachment_id:
			total += 1
	return total
