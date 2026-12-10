extends SceneTree
## Focused checks for the Aeldari datasheet unit-ability layer.
const Abilities = preload("res://scripts/edition_11/aeldari_unit_abilities.gd")
const Rules = preload("res://scripts/edition_11/aeldari_rules.gd")
const Capabilities = preload("res://scripts/edition_11/capabilities.gd")

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func _state(phase: String = "movement") -> Dictionary:
	return {
		"units": {},
		"squads": {},
		"turn": 1,
		"phase": phase,
		"battle_round": 1,
		"active": 1,
		"aeldari": {"enabled": true},
	}

func _add(state: Dictionary, id: int, squad: int, owner: int, slug: String, position: Vector2,
		keywords: Array, wounds: int = 1, movement: int = 7, role: String = "") -> void:
	var unit := {
		"definition_id": "40kdc:11e:aeldari:" + slug,
		"squad": squad,
		"owner": owner,
		"wounds": wounds,
		"max_wounds": wounds,
		"position": position,
		"base": {"radius_inches": 1.0},
		"keywords": keywords,
		"movement": movement,
		"melee_weapons": [{"id": "test-blade"}],
	}
	if not role.is_empty():
		unit["attachment_role"] = role
	state.units[id] = unit
	if not state.squads.has(squad):
		state.squads[squad] = {
			"owner": owner, "starting_strength": 1, "attached": false, "name": slug,
		}

func _attach(state: Dictionary, squad: int) -> void:
	state.squads[squad]["attached"] = true

func _with_wargear(state: Dictionary, id: int, wargear: String) -> void:
	state.units[id]["aeldari_wargear"] = [wargear]

func run() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "farseer", Vector2.ZERO, ["AELDARI", "ASURYANI", "CHARACTER", "PSYKER"])
	_add(state, 2, 2, 1, "dire-avengers", Vector2(2, 0), ["AELDARI", "ASURYANI", "INFANTRY"])
	_add(state, 3, 3, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(bool(Abilities.apply_doom(state, 1, 3).get("ok", false)), "Doom marks an enemy unit within 18\"")
	check(Abilities.attacker_wound_modifier(state, 2, 2, 3, false) == 1, "Doom adds 1 to the Wound roll of friendly Aeldari attacks")
	check(bool(Abilities.apply_guide(state, 1, 3).get("ok", false)), "Guide marks an enemy unit within 18\"")
	check(Abilities.hit_bonus(state, 2, 2, 3, false) == 1, "Guide adds 1 to the Hit roll of friendly Aeldari attacks")

	state = _state()
	_add(state, 1, 1, 1, "farseer-skyrunner", Vector2.ZERO, ["AELDARI", "ASURYANI", "CHARACTER", "PSYKER"], 5, 14, "leader")
	_add(state, 2, 1, 1, "guardian-defenders", Vector2(2, 0), ["AELDARI", "ASURYANI", "INFANTRY"], 1, 7, "bodyguard")
	_add(state, 3, 3, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	_attach(state, 1)
	check(bool(Abilities.apply_misfortune(state, 1, 3).get("ok", false)), "Misfortune marks an enemy unit")
	check(Abilities.attacker_wound_modifier(state, 3, 3, 2, false) == -1, "Misfortune subtracts 1 from the marked unit's Wound rolls")

	state = _state()
	_add(state, 1, 1, 1, "warp-spiders", Vector2.ZERO, ["AELDARI", "ASURYANI", "INFANTRY"])
	check(bool(Abilities.activate_flickerjump(state, 1).get("ok", false)), "Flickerjump activates in the Movement phase")
	check(Abilities.flickerjump_active(state, 1), "Flickerjump is active for the turn")
	check(Abilities.move_bonus(state, 1) == 17.0, "Flickerjump sets the Move characteristic to 24\"")
	check(Abilities.charge_blocked(state, 1), "Flickerjump denies a charge")
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(Abilities.flickerjump_end_of_phase_mortal_wounds(state, 1, func() -> int: return 1).get("mortal_wounds", 0) == 1, "Flickerjump rolls a mortal wound on each 1")

	state = _state()
	_add(state, 1, 1, 1, "howling-banshees", Vector2.ZERO, ["AELDARI", "ASURYANI", "INFANTRY"])
	check(Abilities.charge_after_advance(state, 1) and Abilities.charge_after_fallback(state, 1), "Acrobatic allows charges after Advance and Fall Back")
	_add(state, 2, 2, 1, "wraithguard", Vector2(2, 0), ["AELDARI", "ASURYANI", "INFANTRY", "WRAITH CONSTRUCT"])
	check(Abilities.shoot_after_fallback(state, 2), "War Construct allows shooting after Fall Back")

	state = _state("shooting")
	_add(state, 1, 1, 1, "windriders", Vector2.ZERO, ["AELDARI", "ASURYANI", "MOUNTED"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(6, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(Abilities.hit_reroll(state, 1, 1, 2, false, {}) == "failed", "Swift Demise re-rolls the Hit roll against the closest target")

	state = _state("shooting")
	_add(state, 1, 1, 1, "fire-dragons", Vector2.ZERO, ["AELDARI", "ASURYANI", "INFANTRY"])
	_add(state, 2, 2, 2, "invictor-tactical-warsuit", Vector2(6, 0), ["ADEPTUS ASTARTES", "VEHICLE"])
	check(Abilities.hit_reroll(state, 1, 1, 2, false, {}) == "failed", "Assured Destruction re-rolls Hit rolls against VEHICLE")
	check(Abilities.wound_reroll(state, 1, 1, 2, false) == "failed", "Assured Destruction re-rolls Wound rolls against VEHICLE")
	check(Abilities.free_damage_reroll(state, 1, 2, false), "Assured Destruction re-rolls Damage rolls against VEHICLE")

	state = _state("shooting")
	_add(state, 1, 1, 1, "dire-avengers", Vector2.ZERO, ["AELDARI", "ASURYANI", "INFANTRY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(5, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	var profile := {"name": "Avenger shuriken catapult", "range_inches": 18.0, "attacks": 4, "strength": 4, "ap": -1, "damage": 1, "keywords": {}}
	Abilities.apply_weapon_bonuses(state, 1, 1, 2, false, profile)
	check(int(profile.keywords.get("sustained-hits", 0)) == 1, "Bladestorm grants Sustained Hits 1 within half range")

	state = _state("shooting")
	_add(state, 1, 1, 1, "wraithblades", Vector2.ZERO, ["AELDARI", "ASURYANI", "INFANTRY", "WRAITH CONSTRUCT"])
	_add(state, 2, 2, 1, "farseer", Vector2(5, 0), ["AELDARI", "ASURYANI", "CHARACTER", "PSYKER"])
	_add(state, 3, 3, 2, "intercessor-squad", Vector2(12, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(Abilities.hit_bonus(state, 1, 1, 3, false) == 1, "Psychic Guidance adds 1 to Hit within 12\" of a Psyker")
	check(Abilities.leadership_override(state, 1, 7) == 6, "Psychic Guidance sets Leadership to 6+")

	state = _state("shooting")
	_add(state, 1, 1, 1, "vypers", Vector2.ZERO, ["AELDARI", "ASURYANI", "VEHICLE", "FLY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(8, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(bool(Abilities.apply_harassment_fire(state, 1, 2).get("ok", false)), "Harassment Fire suppresses a hit unit")
	check(Abilities.hit_bonus(state, 2, 2, 1, false) == -1, "A suppressed unit subtracts 1 from its Hit rolls")

	state = _state("shooting")
	_add(state, 1, 1, 1, "night-spinner", Vector2.ZERO, ["AELDARI", "ASURYANI", "VEHICLE"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(bool(Abilities.apply_monofilament_web(state, 1, 2).get("ok", false)), "Monofilament Web pins a hit unit")
	check(Abilities.move_penalty(state, 2) == -2.0 and Abilities.charge_modifier(state, 2) == -2, "A pinned unit suffers -2\" Move and -2 to Charge rolls")

	state = _state("fight")
	_add(state, 1, 1, 1, "troupe", Vector2.ZERO, ["AELDARI", "HARLEQUINS", "INFANTRY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(3, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(bool(Abilities.set_dance_of_death(state, 1, "heroes-prowess").get("ok", false)), "Dance of Death selects a mode")
	check(Abilities.hit_reroll(state, 1, 1, 2, true, {}) == "ones", "Hero's Prowess re-rolls Hit rolls of 1")
	Abilities.set_dance_of_death(state, 1, "villains-doom")
	check(Abilities.attacker_wound_modifier(state, 1, 1, 2, true) == 1, "Villain's Doom adds 1 to the Wound roll")
	Abilities.set_dance_of_death(state, 1, "tricksters-grace")
	check(Abilities.defender_hit_modifier(state, 1, true) == -1, "Trickster's Grace subtracts 1 from Hit rolls against the unit")

	state = _state()
	_add(state, 1, 1, 1, "dire-avengers", Vector2.ZERO, ["AELDARI", "ASURYANI", "INFANTRY"])
	for index: int in range(2, 11):
		_add(state, index, 1, 1, "dire-avengers", Vector2(index, 0), ["AELDARI", "ASURYANI", "INFANTRY"])
	check(Abilities.aspect_shrine_tokens(state, 1) == 2, "Aspect Shrine tokens scale with unit size")
	check(bool(Abilities.use_aspect_shrine_token(state, 1).get("ok", false)), "An Aspect Shrine token can change a roll to an unmodified 6")
	check(Abilities.aspect_shrine_tokens(state, 1) == 1, "Using an Aspect Shrine token removes it")

	state = _state("shooting")
	_add(state, 1, 1, 2, "wave-serpent", Vector2.ZERO, ["AELDARI", "ASURYANI", "VEHICLE"])
	check(Abilities.defender_wound_modifier(state, 1, 9, 7, false) == -1, "Wave Serpent Shield subtracts 1 when Strength exceeds Toughness")
	check(Abilities.defender_wound_modifier(state, 1, 6, 7, false) == 0, "Wave Serpent Shield does not apply below Toughness")

	state = _state()
	_add(state, 1, 1, 1, "avatar-of-khaine", Vector2.ZERO, ["AELDARI", "MONSTER", "CHARACTER"], 12)
	_add(state, 2, 2, 1, "guardian-defenders", Vector2(4, 0), ["AELDARI", "ASURYANI", "INFANTRY"])
	check(Abilities.incoming_damage(state, 1, 5) == 3, "Molten Form halves incoming Damage (rounded up)")
	check(Abilities.charge_modifier(state, 2) == 1, "The Bloody-Handed aura adds 1 to Charge rolls of nearby Aeldari")
	check(Abilities.advance_bonus(state, 2) == 1, "The Bloody-Handed aura adds 1 to Advance rolls of nearby Aeldari")

	state = _state("shooting")
	_add(state, 1, 1, 1, "asurmen", Vector2.ZERO, ["AELDARI", "ASURYANI", "CHARACTER", "INFANTRY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(8, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(bool(Abilities.activate_hand_of_asuryan(state, 1).get("ok", false)), "Hand of Asuryan activates once per battle")
	var twins := {"name": "Bloody Twins", "range_inches": 18.0, "attacks": 2, "strength": 5, "ap": -1, "damage": 1, "keywords": {}}
	Abilities.apply_weapon_bonuses(state, 1, 1, 2, false, twins)
	check(int(twins.damage) == 3 and int(twins.keywords.get("anti-infantry", 0)) == 5, "Hand of Asuryan sets Damage 3 and Anti-Infantry 5+")

	state = _state("shooting")
	_add(state, 1, 1, 1, "falcon", Vector2.ZERO, ["AELDARI", "ASURYANI", "VEHICLE", "TRANSPORT"])
	_add(state, 2, 2, 1, "guardian-defenders", Vector2(4, 0), ["AELDARI", "ASURYANI", "INFANTRY"])
	_add(state, 3, 3, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Abilities.mark_disembarked(state, 2, 1)
	check(bool(Abilities.apply_fire_support(state, 1, 3).get("ok", false)), "Fire Support marks a hit enemy unit")
	check(Abilities.wound_reroll(state, 2, 2, 3, false) == "failed", "Fire Support re-rolls Wound rolls for units that disembarked")

	state = _state("shooting")
	_add(state, 1, 1, 1, "fire-prism", Vector2.ZERO, ["AELDARI", "ASURYANI", "VEHICLE"])
	var matrix := Abilities.crystal_matrix_rerolls(state, 1)
	check(bool(matrix.get("ok", false)) and int(matrix.get("hit_rerolls", 0)) == 1, "Crystal Matrix grants one Hit and one Wound re-roll")

	state = _state()
	_add(state, 1, 1, 1, "dragon-knights", Vector2.ZERO, ["AELDARI", "ASURYANI", "MOUNTED"])
	_with_wargear(state, 1, "drakolithe")
	check(Abilities.drakolithe_tokens(state, 1) == 1, "Drakolithe tokens are tracked per equipped model")
	check(int(Abilities.drakolithe_mortal_wounds(state, 1, func() -> int: return 3).get("mortal_wounds", 0)) == 1, "Drakolithe inflicts 1 mortal wound on a 3+")
	check(Abilities.drakolithe_tokens(state, 1) == 0, "Using Drakolithe removes a token")

	state = _state()
	_add(state, 1, 1, 1, "wraithlord", Vector2.ZERO, ["AELDARI", "ASURYANI", "VEHICLE", "WRAITH CONSTRUCT"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(bool(Abilities.set_fated_hero_keyword(state, 1, "INFANTRY").get("ok", false)), "Fated Hero records a keyword")
	check(Abilities.hit_reroll(state, 1, 1, 2, false, {}) == "ones", "Fated Hero re-rolls Hit rolls of 1 against the keyword")
	check(Abilities.wound_reroll(state, 1, 1, 2, false) == "ones", "Fated Hero re-rolls Wound rolls of 1 against the keyword")

	state = _state()
	_add(state, 1, 1, 1, "ynnari-archon", Vector2.ZERO, ["AELDARI", "YNNARI", "CHARACTER"], 5, 7, "leader")
	_add(state, 2, 1, 1, "ynnari-kabalite-warriors", Vector2(2, 0), ["AELDARI", "YNNARI", "INFANTRY"], 1, 7, "bodyguard")
	_add(state, 4, 1, 1, "ynnari-kabalite-warriors", Vector2(3, 0), ["AELDARI", "YNNARI", "INFANTRY"], 1, 7, "bodyguard")
	_add(state, 3, 3, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	_attach(state, 1)
	state.squads[1]["starting_strength"] = 3
	check(Abilities.wound_reroll(state, 1, 1, 3, false) == "ones", "Overlord re-rolls Wound rolls of 1 while leading")
	state.units[2]["wounds"] = 0
	check(Abilities.wound_reroll(state, 1, 1, 3, false) == "failed", "Overlord re-rolls the Wound roll below Starting Strength")

	state = _state()
	_add(state, 1, 1, 1, "warlock", Vector2.ZERO, ["AELDARI", "ASURYANI", "PSYKER", "INFANTRY"])
	check(Abilities.runes_of_fortune_charge_penalty(state, 2, [1]) == -2, "Runes of Fortune subtracts 2 from a charge against the Warlock")

	state = _state()
	_add(state, 1, 1, 1, "guardian-defenders", Vector2.ZERO, ["AELDARI", "ASURYANI", "INFANTRY"])
	_add(state, 2, 2, 1, "guardian-defenders", Vector2(2, 0), ["AELDARI", "ASURYANI", "INFANTRY"])
	Rules.enable(state, {1: "warhost"})
	check(Rules.enabled(state), "Aeldari rules enable for a Guardian Defenders army")
	state.aeldari.tokens[1] = 0
	var fade := Rules.spend_manoeuvre(state, 1, 1, "fade-back")
	check(bool(fade.get("ok", false)) and int(fade.get("token_cost", -1)) == 0, "Fleet of Foot performs Fade Back without a token")
	check(int(state.aeldari.tokens.get(1, -1)) == 0, "Fleet of Foot does not spend a token")

	state = _state("shooting")
	_add(state, 1, 1, 1, "farseer", Vector2.ZERO, ["AELDARI", "ASURYANI", "CHARACTER", "PSYKER"])
	_add(state, 2, 2, 1, "dire-avengers", Vector2(3, 0), ["AELDARI", "ASURYANI", "INFANTRY"])
	_add(state, 3, 3, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Rules.enable(state, {1: "warhost"})
	check(Rules.hit_bonus(state, 2, 2, 3, false) == 0, "Rules delegate the datasheet Hit hook without a mark")
	check(not Rules.charge_blocked(state, 2), "Rules delegate the datasheet charge-block hook")
	check(not Rules.ignores_cover(state, 2, 3, false), "Rules delegate the datasheet cover hook")
	var rules_profile := {"name": "Avenger shuriken catapult", "range_inches": 18.0, "attacks": 4,
		"strength": 4, "ap": -1, "damage": 1, "keywords": {}}
	Rules.apply_weapon_bonuses(state, 2, 2, 3, false, rules_profile)
	check(int(rules_profile.keywords.get("sustained-hits", 0)) == 1, "Rules delegate Bladestorm weapon bonuses")
	Rules.start_battle_round(state)
	check(int(state.aeldari.tokens.get(1, 0)) == 3, "Rules refresh Battle Focus tokens at the start of a battle round")
	Rules.end_turn(state)

	state = _state()
	_add(state, 1, 1, 1, "dire-avengers", Vector2.ZERO, ["AELDARI", "ASYURANI"])
	Rules.enable(state, {1: "warhost"})
	check(not Rules.DATASHEET_CAPABILITIES.is_empty(), "Rules expose the datasheet capability list")
	if Capabilities.supported("flickerjump"):
		check(Capabilities.enabled(state, "flickerjump"), "Registered datasheet capabilities are admitted")
		check(str(state.capabilities.get("flickerjump", {}).get("implementation", "")) == Abilities.ID, "Admission records the datasheet implementation id")

	var coverage := _reference_coverage()
	check(coverage.is_empty(), "Every Aeldari datasheet rule id is implemented: %s" % str(coverage))

	print("Aeldari datasheet ability checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)

func _reference_coverage() -> Array[String]:
	var missing: Array[String] = []
	var file := FileAccess.open("res://data/edition_11/aeldari_reference_profiles.json", FileAccess.READ)
	if file == null:
		missing.append("reference-profiles-unreadable")
		return missing
	var document: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not document is Dictionary:
		missing.append("reference-profiles-invalid")
		return missing
	var profiles: Variant = document.get("profiles", {})
	if not profiles is Dictionary:
		missing.append("reference-profiles-missing")
		return missing
	for slug: Variant in profiles:
		var profile: Variant = profiles[slug]
		if not profile is Dictionary:
			continue
		for rule_id: Variant in profile.get("supported_rule_ids", []):
			var key := str(rule_id)
			if key not in Rules.DATASHEET_CAPABILITIES and key not in missing:
				missing.append(key)
	return missing
