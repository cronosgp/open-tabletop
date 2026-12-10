extends SceneTree
## Focused checks for the Death Guard datasheet unit-ability layer.
const Abilities = preload("res://scripts/edition_11/death_guard_unit_abilities.gd")
const Rules = preload("res://scripts/edition_11/death_guard_rules.gd")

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
		"phase": "shooting",
		"battle_round": 1,
		"active": 1,
		"death_guard": {
			"enabled": true,
			"detachments": {1: "virulent-vectorium", 2: "virulent-vectorium"},
			"plagues": {1: "rattlejoint-ague", 2: "rattlejoint-ague"},
			"active_stratagems": {},
		},
	}

func _add(
	state: Dictionary,
	id: int,
	squad: int,
	owner: int,
	slug: String,
	position: Vector2,
	keywords: Array,
	wounds: int = 1,
	movement: int = 6
) -> void:
	state.units[id] = {
		"definition_id": "40kdc:11e:death-guard:" + slug,
		"squad": squad,
		"owner": owner,
		"wounds": wounds,
		"max_wounds": wounds,
		"position": position,
		"base_radius_inches": 1.0,
		"base": {"radius_inches": 1.0},
		"keywords": keywords,
		"movement": movement,
		"melee_weapons": [],
		"attachment_role": "",
	}
	if not state.squads.has(squad):
		state.squads[squad] = {
			"owner": owner,
			"starting_strength": 1,
			"attached": false,
			"name": slug,
		}

func _attach(state: Dictionary, squad: int, slug: String, keywords: Array) -> void:
	for id: int in state.units:
		if int(state.units[id].squad) != squad:
			continue
		if str(state.units[id].definition_id).ends_with(slug):
			state.units[id].attachment_role = "leader"
			state.units[id].keywords = keywords
		else:
			state.units[id].attachment_role = "bodyguard"
	state.squads[squad].attached = true

func run() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "plague-marines", Vector2.ZERO, ["DEATH GUARD", "INFANTRY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(bool(Abilities.mark_infused_blessings(state, 1, 2).get("ok", false)), "Infused with the Blessings of Nurgle marks a target")
	check(Abilities.is_marked_afflicted(state, 2), "Infused with the Blessings of Nurgle makes the target Afflicted")
	state.phase = "fight"
	check(not bool(Abilities.mark_infused_blessings(state, 1, 2).get("ok", false)), "Infused with the Blessings of Nurgle requires the Shooting phase")

	state = _state()
	_add(state, 1, 1, 1, "death-guard-helbrute", Vector2.ZERO, ["DEATH GUARD", "VEHICLE"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(Abilities.attacker_wound_modifier(state, 1, 1, 2, true) == 0, "Diseased Malice does not apply to an Afflicted-free target")
	Abilities.mark_afflicted(state, 2)
	check(Abilities.attacker_wound_modifier(state, 1, 1, 2, true) == 1, "Diseased Malice adds +1 Wound against an Afflicted target")
	check(Rules.squad_is_afflicted(state, 2), "Rules.squad_is_afflicted sees ability-applied Afflicted marks")

	state = _state()
	_add(state, 1, 1, 1, "death-guard-helbrute", Vector2.ZERO, ["DEATH GUARD", "VEHICLE"])
	state.units[1].melee_weapons = [{"id": "fist"}, {"id": "hammer"}]
	var profile := {"attacks": 4, "strength": 6, "ap": -1, "damage": 2, "keywords": {}}
	Abilities.apply_weapon_bonuses(state, 1, 1, 2, true, profile)
	check(int(profile.attacks) == 6, "Froth-spattered Frenzy adds +2 Attacks with two melee weapons")
	state.units[1].melee_weapons = [{"id": "fist"}]
	profile = {"attacks": 4, "keywords": {}}
	Abilities.apply_weapon_bonuses(state, 1, 1, 2, true, profile)
	check(int(profile.attacks) == 4, "Froth-spattered Frenzy does not apply with one melee weapon")

	state = _state()
	_add(state, 1, 1, 1, "myphitic-blight-hauler", Vector2.ZERO, ["DEATH GUARD", "VEHICLE"])
	_add(state, 2, 2, 2, "enemy-vehicle", Vector2(10, 0), ["ADEPTUS ASTARTES", "VEHICLE"])
	_add(state, 3, 3, 2, "enemy-infantry", Vector2(10, 10), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(Abilities.hit_bonus(state, 1, 1, 2, false) == 1, "Tank Hunters adds +1 Hit against a VEHICLE")
	check(Abilities.attacker_wound_modifier(state, 1, 1, 2, false) == 1, "Tank Hunters adds +1 Wound against a VEHICLE")
	check(Abilities.hit_bonus(state, 1, 1, 3, false) == 0, "Tank Hunters does not apply to INFANTRY")

	state = _state()
	_add(state, 1, 1, 1, "typhus", Vector2.ZERO, ["DEATH GUARD", "CHARACTER"])
	_attach(state, 1, "typhus", ["DEATH GUARD", "CHARACTER"])
	_add(state, 2, 1, 1, "plague-marines", Vector2(2, 0), ["DEATH GUARD", "INFANTRY"])
	check(Abilities.defender_hit_modifier(state, 1, true) == -1, "The Destroyer Hive subtracts 1 from melee Hit rolls")
	check(Abilities.defender_hit_modifier(state, 1, false) == 0, "The Destroyer Hive does not affect ranged attacks")

	state = _state()
	_add(state, 1, 1, 1, "death-guard-chaos-rhino", Vector2.ZERO, ["DEATH GUARD", "VEHICLE"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Abilities.mark_fire_support(state, 1, 2)
	check(Abilities.wound_reroll(state, 1, 1, 2, false) == "none", "Fire Support needs a unit that disembarked this turn")
	state.squads[1]["disembarked_this_turn"] = true
	check(Abilities.wound_reroll(state, 1, 1, 2, false) == "all", "Fire Support re-rolls the Wound roll after disembarking")

	state = _state()
	_add(state, 1, 1, 1, "death-guard-chaos-predator-annihilator", Vector2.ZERO, ["DEATH GUARD", "VEHICLE"])
	_add(state, 2, 2, 2, "enemy-monster", Vector2(10, 0), ["ADEPTUS ASTARTES", "MONSTER"])
	var d3 := func() -> int: return 3
	check(Abilities.metalophagic_infection_mortal_wounds(state, 1, 2, func() -> int: return 4, d3) == 0, "Metalophagic Infection fails below 5")
	Abilities.mark_afflicted(state, 2)
	check(Abilities.metalophagic_infection_mortal_wounds(state, 1, 2, func() -> int: return 4, d3) == 3, "Metalophagic Infection adds 1 when the target is Afflicted")

	state = _state()
	_add(state, 1, 1, 1, "daemon-prince-of-nurgle", Vector2.ZERO, ["DEATH GUARD", "MONSTER"])
	_add(state, 2, 2, 1, "plague-marines", Vector2(4, 0), ["DEATH GUARD", "INFANTRY"])
	_add(state, 3, 3, 2, "intercessor-squad", Vector2(4, 4), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(Abilities.unit_has_cover(state, 2), "Miasma of Pestilence grants Cover to a friendly Death Guard unit within 6\"")
	check(not Abilities.unit_has_cover(state, 3), "Miasma of Pestilence does not grant Cover to an enemy unit")

	state = _state()
	_add(state, 1, 1, 1, "daemon-prince-of-nurgle", Vector2.ZERO, ["DEATH GUARD", "MONSTER"])
	_add(state, 2, 2, 1, "plague-marines", Vector2(6, 0), ["DEATH GUARD", "INFANTRY"])
	check(Abilities.stratagem_cp_discount(state, 1, 2, "test") == 1, "Fevered Strategist reduces a Stratagem by 1 CP")
	Abilities.consume_stratagem_cp_discount(state, 1, 2, "test")
	check(Abilities.stratagem_cp_discount(state, 1, 2, "test") == 0, "Fevered Strategist is once per battle round")

	state = _state()
	_add(state, 1, 1, 1, "deathshroud-terminators", Vector2.ZERO, ["DEATH GUARD", "INFANTRY"])
	_add(state, 2, 1, 1, "lord-of-virulence", Vector2(1, 0), ["DEATH GUARD", "CHARACTER"])
	_attach(state, 1, "lord-of-virulence", ["DEATH GUARD", "CHARACTER"])
	var fnp: Array = Abilities.feels_no_pain_for_unit(state, state.units[2])
	check(fnp.size() == 1 and int(fnp[0].get("target", 0)) == 4, "Silent Bodyguard grants the leading CHARACTER Feel No Pain 4+")
	check(Abilities.feels_no_pain_for_unit(state, state.units[1]).is_empty(), "Silent Bodyguard is not granted to the bodyguard models")

	state = _state()
	_add(state, 1, 1, 1, "death-guard-plaguebearers", Vector2.ZERO, ["DEATH GUARD", "INFANTRY"])
	state.units[1]["we_daemonic_icon"] = true
	check(Abilities.leadership_override(state, 1, 7) == 6, "Daemonic Icon sets Leadership to 6+")
	state.units[1]["we_daemonic_icon"] = false
	check(Abilities.leadership_override(state, 1, 7) == 7, "Daemonic Icon requires the wargear")
	state.units[1]["we_instrument_of_chaos"] = true
	check(Abilities.charge_modifier(state, 1) == 1, "Instrument of Chaos adds +1 to Charge rolls")

	state = _state()
	_add(state, 1, 1, 1, "noxious-blightbringer", Vector2.ZERO, ["DEATH GUARD", "CHARACTER"])
	_attach(state, 1, "noxious-blightbringer", ["DEATH GUARD", "CHARACTER"])
	_add(state, 2, 1, 1, "plague-marines", Vector2(2, 0), ["DEATH GUARD", "INFANTRY"])
	check(Abilities.move_bonus(state, 1) == 1.0, "Sickening Vitality adds 1\" Move")
	check(Abilities.can_reroll_advance(state, 1), "Sickening Vitality re-rolls Advance rolls")
	check(Abilities.can_reroll_charge(state, 1), "Sickening Vitality re-rolls Charge rolls")
	_add(state, 3, 2, 2, "enemy-psyker", Vector2(8, 0), ["ADEPTUS ASTARTES", "PSYKER"])
	state.squads[2]["starting_strength"] = 2
	check(Abilities.tocsin_of_misery_applies(state, 2), "Tocsin of Misery applies to a below-strength unit within 9\"")
	check(Abilities.tocsin_of_misery_test_modifier(state, 2) == -1, "Tocsin of Misery subtracts 1 from a PSYKER Battle-shock test")

	state = _state()
	_add(state, 1, 1, 1, "lord-of-contagion", Vector2.ZERO, ["DEATH GUARD", "CHARACTER"])
	_attach(state, 1, "lord-of-contagion", ["DEATH GUARD", "CHARACTER"])
	_add(state, 2, 1, 1, "plague-marines", Vector2(2, 0), ["DEATH GUARD", "INFANTRY"])
	profile = {"strength": 5, "ap": -1, "damage": 1, "keywords": {}}
	Abilities.apply_weapon_bonuses(state, 1, 2, 3, true, profile)
	check(int(profile.keywords.get("sustained-hits", 0)) == 1 and bool(profile.keywords.get("lance", false)), "Vector of Disease grants Sustained Hits 1 and Lance")
	profile = {"strength": 5, "ap": -1, "damage": 1, "keywords": {}}
	Abilities.apply_weapon_bonuses(state, 1, 2, 3, false, profile)
	check(not profile.keywords.has("lance"), "Vector of Disease only affects melee weapons")

	state = _state()
	_add(state, 1, 1, 1, "blightlord-terminators", Vector2.ZERO, ["DEATH GUARD", "INFANTRY"])
	state.squads[1]["starting_strength"] = 5
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Abilities.mark_afflicted(state, 2)
	profile = {"strength": 5, "ap": -1, "damage": 1, "keywords": {}}
	Abilities.apply_weapon_bonuses(state, 1, 1, 2, false, profile)
	check(int(profile.strength) == 6 and int(profile.ap) == -2, "Blistering Fusillade improves Strength and AP against an Afflicted unit")
	check(Abilities.foul_infusion_critical_hit_threshold(state, 1) == 6, "Foul Infusion requires a Biologus Putrifier")

	state = _state()
	_add(state, 1, 1, 1, "death-guard-chaos-spawn", Vector2.ZERO, ["DEATH GUARD", "BEAST"])
	check(Abilities.lethal_ichor_mortal_wounds(state, 1, func() -> int: return 4) == 6, "Lethal Ichor rolls up to six D6")
	check(Abilities.lethal_ichor_mortal_wounds(state, 1, func() -> int: return 3) == 0, "Lethal Ichor needs a 4+")

	state = _state()
	_add(state, 1, 1, 1, "foetid-bloat-drone", Vector2.ZERO, ["DEATH GUARD", "VEHICLE"])
	_add(state, 2, 2, 1, "plague-marines", Vector2(2, 0), ["DEATH GUARD", "INFANTRY"])
	check(Abilities.shoot_after_fallback(state, 1), "Hovering Death allows shooting after Falling Back")
	check(Abilities.charge_after_fallback(state, 1), "Hovering Death allows charging after Falling Back")
	check(not Abilities.shoot_after_fallback(state, 2), "Hovering Death does not apply to other datasheets")

	state = _state()
	_add(state, 1, 1, 1, "icon-bearer", Vector2.ZERO, ["DEATH GUARD", "CHARACTER"])
	_attach(state, 1, "icon-bearer", ["DEATH GUARD", "CHARACTER"])
	_add(state, 2, 1, 1, "plague-marines", Vector2(2, 0), ["DEATH GUARD", "INFANTRY"])
	check(Abilities.oc_bonus(state, 2) == 1, "Unclean Icon adds +1 Objective Control")
	state.units[2].squad = 2
	state.squads[2] = {"owner": 1, "starting_strength": 1, "attached": false, "name": "plague-marines"}
	check(Abilities.oc_bonus(state, 2) == 0, "Unclean Icon requires the Icon Bearer to lead")

	state = _state()
	state.phase = "fight"
	_add(state, 1, 1, 1, "foul-blightspawn", Vector2.ZERO, ["DEATH GUARD", "CHARACTER"])
	check(bool(Abilities.activate_blinding_spray(state, 1, 1).get("ok", false)), "Blinding Spray activates in the Fight phase")
	check(Abilities.blinding_spray_fights_first(state, 1), "Blinding Spray grants Fights First")
	check(not bool(Abilities.activate_blinding_spray(state, 1, 1).get("ok", false)), "Blinding Spray is once per model per battle")

	state = _state()
	state.phase = "command"
	_add(state, 1, 1, 1, "plague-surgeon", Vector2.ZERO, ["DEATH GUARD", "CHARACTER"])
	_attach(state, 1, "plague-surgeon", ["DEATH GUARD", "CHARACTER"])
	_add(state, 2, 1, 1, "plague-marines", Vector2(2, 0), ["DEATH GUARD", "INFANTRY"], 0)
	state.units[2].attachment_role = "bodyguard"
	check(bool(Abilities.tainted_narthecium_return_bodyguard(state, 1).get("ok", false)), "Tainted Narthecium returns a destroyed Bodyguard model")
	check(int(state.units[2].wounds) == 1, "Tainted Narthecium restores the model to the battlefield")

	state = _state()
	_add(state, 1, 1, 1, "lord-of-contagion", Vector2.ZERO, ["DEATH GUARD", "CHARACTER"], 0)
	state.units[1].max_wounds = 6
	var resilience := Abilities.unholy_resilience_return(state, 1, 1, func() -> int: return 2)
	check(bool(resilience.get("returned", false)) and int(state.units[1].wounds) == 3, "Unholy Resilience returns a destroyed model with 3 wounds")
	state.units[1].wounds = 0
	check(not bool(Abilities.unholy_resilience_return(state, 1, 1, func() -> int: return 6).get("returned", false)), "Unholy Resilience is once per model per battle")

	state = _state()
	_add(state, 1, 1, 1, "icon-bearer", Vector2.ZERO, ["DEATH GUARD", "CHARACTER"])
	_add(state, 2, 2, 1, "plague-marines", Vector2(5, 0), ["DEATH GUARD", "INFANTRY"])
	state.squads[2]["battle_shocked"] = true
	check(bool(Abilities.blessed_icon_of_disease_clear(state, 1, 2).get("ok", false)), "Blessed Icon of Disease clears Battle-shock")
	check(not bool(state.squads[2].battle_shocked), "Blessed Icon of Disease restores the unit")
	state.squads[2]["battle_shocked"] = true
	check(not bool(Abilities.blessed_icon_of_disease_clear(state, 1, 2).get("ok", false)), "Blessed Icon of Disease is once per battle")

	state = _state()
	_add(state, 1, 1, 1, "death-guard-beasts-of-nurgle", Vector2.ZERO, ["DEATH GUARD", "BEAST"], 4)
	state.units[1].wounds = 1
	check(Abilities.grotesque_regeneration(state, 1) == 1 and int(state.units[1].wounds) == 4, "Grotesque Regeneration restores all lost wounds")

	state = _state()
	_add(state, 1, 1, 1, "typhus", Vector2.ZERO, ["DEATH GUARD", "CHARACTER"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	var low := Abilities.eater_plague_mortal_wounds(state, 1, 2, func() -> int: return 1, func() -> int: return 5)
	check(int(low.get("self_mortal_wounds", 0)) == 3 and int(low.get("target_mortal_wounds", -1)) == 0, "Eater Plague hurts the Psyker on a 1")
	var mid := Abilities.eater_plague_mortal_wounds(state, 1, 2, func() -> int: return 3, func() -> int: return 5)
	check(int(mid.get("target_mortal_wounds", 0)) == 5, "Eater Plague inflicts D6 on a 2-5")
	var high := Abilities.eater_plague_mortal_wounds(state, 1, 2, func() -> int: return 6, func() -> int: return 5)
	check(int(high.get("target_mortal_wounds", 0)) == 6, "Eater Plague inflicts D3+3 on a 6")

	state = _state()
	_add(state, 1, 1, 1, "lord-of-virulence", Vector2.ZERO, ["DEATH GUARD", "CHARACTER"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(bool(Abilities.activate_blight_bombardment(state, 1, 2).get("ok", false)), "Blight Bombardment marks a target within 30\"")
	check(Abilities.hit_reroll(state, 1, 1, 2, false, {}) == "ones", "Blight Bombardment re-rolls Hit rolls of 1")
	check(Abilities.hit_reroll(state, 1, 1, 2, false, {"blast": true}) == "all", "Blight Bombardment re-rolls all Hit rolls with Blast")

	state = _state()
	_add(state, 1, 1, 1, "lord-of-poxes", Vector2.ZERO, ["DEATH GUARD", "CHARACTER"])
	_attach(state, 1, "lord-of-poxes", ["DEATH GUARD", "CHARACTER"])
	_add(state, 2, 1, 1, "plague-marines", Vector2(2, 0), ["DEATH GUARD", "INFANTRY"])
	_add(state, 3, 2, 2, "intercessor-squad", Vector2(30, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(Abilities.target_blocked(state, 2, 1, false, "shooting"), "Shroud of Disease blocks ranged targeting beyond 18\"")
	state.units[3].position = Vector2(10, 0)
	check(not Abilities.target_blocked(state, 2, 1, false, "shooting"), "Shroud of Disease allows attacks within 18\"")
	check(Abilities.contagion_range_bonus(state, 1) == 3.0, "Gift of Poxes adds 3\" to Contagion Range")

	state = _state()
	state.round = 1
	_add(state, 1, 1, 1, "lord-of-poxes", Vector2.ZERO, ["DEATH GUARD", "CHARACTER"])
	check(Rules.contagion_range_inches(state, 1) == 6.0, "Gift of Poxes extends Rules.contagion_range_inches")

	state = _state()
	_add(state, 1, 1, 1, "death-guard-nurglings", Vector2.ZERO, ["DEATH GUARD", "SWARM"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(1, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(Abilities.hit_bonus(state, 2, 2, 1, true) == -1, "Mischief Makers subtracts 1 from melee Hit rolls")

	state = _state()
	_add(state, 1, 1, 1, "death-guard-chaos-land-raider", Vector2.ZERO, ["DEATH GUARD", "VEHICLE"])
	state.squads[1]["made_normal_move"] = true
	check(Abilities.assault_ramp_allows_assault_disembark(state, 1), "Assault Ramp allows an assault disembark after a Normal move")

	state = _state()
	_add(state, 1, 1, 1, "poxwalkers", Vector2.ZERO, ["DEATH GUARD", "INFANTRY"])
	_add(state, 2, 1, 1, "poxwalkers", Vector2(1, 0), ["DEATH GUARD", "INFANTRY"], 0)
	check(bool(Abilities.curse_of_the_walking_pox_return(state, 1, 1).get("returned", false)), "Curse of the Walking Pox returns a destroyed Poxwalker")

	state = _state()
	_add(state, 1, 1, 1, "foul-blightspawn", Vector2.ZERO, ["DEATH GUARD", "CHARACTER"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(Abilities.putrefying_stink_blocks(state, 2, Vector2(5, 0), true), "Putrefying Stink blocks an Advance ending within 9\"")
	check(not Abilities.putrefying_stink_blocks(state, 2, Vector2(15, 0), true), "Putrefying Stink allows a move outside 9\"")

	state = _state()
	state.phase = "command"
	_add(state, 1, 1, 1, "biologus-putrifier", Vector2.ZERO, ["DEATH GUARD", "CHARACTER"])
	_attach(state, 1, "biologus-putrifier", ["DEATH GUARD", "CHARACTER"])
	_add(state, 2, 1, 1, "plague-marines", Vector2(2, 0), ["DEATH GUARD", "INFANTRY"])
	Abilities.record_extraction_of_fresh_disease(state, 1)
	check(Abilities.oc_bonus(state, 1) == 6, "Extraction of Fresh Disease adds +6 Objective Control")

	state = _state()
	state.phase = "command"
	_add(state, 1, 1, 1, "tallyman", Vector2.ZERO, ["DEATH GUARD", "CHARACTER"])
	check(Abilities.sevenfold_chant_cp(state, 1, [3, 4]) == 1, "Sevenfold Chant grants 1 CP on a 7+")
	check(Abilities.sevenfold_chant_cp(state, 1, [1, 1]) == 0, "Sevenfold Chant fails below 7")

	state = _state()
	_add(state, 1, 1, 1, "deathshroud-terminators", Vector2.ZERO, ["DEATH GUARD", "INFANTRY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Abilities.mark_afflicted(state, 2)
	check(Abilities.death_approaches_min_distance(state, 2) == 6.0, "Death Approaches uses 6\" against Afflicted units")
	check(not Abilities.death_approaches_setup_allowed(state, 1, Vector2(5, 0)), "Death Approaches rejects setup within 6\" of an Afflicted unit")
	check(Abilities.death_approaches_setup_allowed(state, 1, Vector2(0, 0)), "Death Approaches allows setup beyond 6\" of an Afflicted unit")

	state = _state()
	state.phase = "movement"
	_add(state, 1, 1, 1, "mortarion", Vector2.ZERO, ["DEATH GUARD", "MONSTER"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(3, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	Abilities.mark_afflicted(state, 2)
	var host := Abilities.host_of_plagues_mortal_wounds(state, 1, func() -> int: return 2, func() -> int: return 2)
	check(int(host.get("mortal_wounds", {}).get(2, 0)) == 2, "Host of Plagues inflicts D3 mortal wounds on a 3+")

	state = _state()
	state.phase = "fight"
	_add(state, 1, 1, 1, "mortarion", Vector2.ZERO, ["DEATH GUARD", "MONSTER"])
	_add(state, 2, 2, 1, "plague-marines", Vector2(3, 0), ["DEATH GUARD", "INFANTRY"])
	_add(state, 3, 3, 2, "intercessor-squad", Vector2(8, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	_add(state, 4, 2, 1, "plague-marines", Vector2(4, 0), ["DEATH GUARD", "INFANTRY"], 0)
	check(Abilities.diseased_influence_move_distance(state, 1, 2, 3) == 5.0, "Diseased Influence allows a 5\" Normal move")
	check(Abilities.boon_of_death_trigger(state, 4, func() -> int: return 2), "Boon of Death triggers on a 2+")

	state = _state()
	_add(state, 1, 1, 1, "death-guard-chaos-predator-destructor", Vector2.ZERO, ["DEATH GUARD", "VEHICLE"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(bool(Abilities.mark_hail_of_corrosive_disease(state, 1, 2).get("ok", false)), "Hail of Corrosive Disease marks a non-Monster/Vehicle target")
	profile = {"strength": 5, "ap": -1, "damage": 1, "keywords": {}}
	Abilities.apply_weapon_bonuses(state, 1, 1, 2, false, profile)
	check(int(profile.ap) == -2, "Hail of Corrosive Disease improves AP by 1")

	state = _state()
	_add(state, 1, 1, 1, "plague-marines", Vector2.ZERO, ["DEATH GUARD", "INFANTRY"])
	Abilities.diseased_cover_marker(state, 1, true)
	check(Abilities.unit_has_cover(state, 1), "Diseased Cover marker grants Benefit of Cover")

	state = _state()
	_add(state, 1, 1, 1, "miasmic-malignifier", Vector2.ZERO, ["DEATH GUARD", "FORTIFICATION"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(2, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(Abilities.fortification_engagement_active(state, 2), "Fortification engagement is detected")
	check(Abilities.fortification_hit_modifier(state, 2, false) == -1, "Fortification subtracts 1 from ranged Hit rolls")
	check(Abilities.fortification_hit_modifier(state, 2, true) == 0, "Fortification does not affect Pistols")

	state = _state()
	_add(state, 1, 1, 1, "daemon-prince-of-nurgle-with-wings", Vector2.ZERO, ["DEATH GUARD", "MONSTER"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(1, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	state.squads[1]["charged"] = true
	check(Abilities.horrifying_visage_battle_shock_modifier(state, 1, 2) == -1, "Horrifying Visage subtracts 1 from Battle-shock")
	check(Abilities.enfeebling_miasma_applies(state, 2), "Enfeebling Miasma applies to non-Monster/Vehicle units")

	state = _state()
	_add(state, 1, 1, 1, "foetid-bloat-drone-with-heavy-blight-launcher", Vector2.ZERO, ["DEATH GUARD", "VEHICLE"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(3, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	var blight := Abilities.explosive_blight_afflict(state, 1, 2, func() -> int: return 5)
	check((blight.get("afflicted", []) as Array).size() == 1, "Explosive Blight afflicts nearby enemy units on a 5+")

	state = _state()
	state.phase = "fight"
	_add(state, 1, 1, 1, "death-guard-rotigus", Vector2.ZERO, ["DEATH GUARD", "MONSTER"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(bool(Abilities.activate_virulent_blessing(state, 1, 2).get("ok", false)), "Virulent Blessing marks an enemy unit")
	profile = {"strength": 5, "ap": -1, "damage": 1, "keywords": {}}
	Abilities.apply_weapon_bonuses(state, 1, 1, 2, true, profile)
	check(int(profile.damage) == 1, "Virulent Blessing only affects Plague Legions attackers")

	state = _state()
	_add(state, 1, 1, 1, "death-guard-great-unclean-one", Vector2.ZERO, ["DEATH GUARD", "MONSTER"])
	_add(state, 2, 2, 1, "death-guard-plaguebearers", Vector2(3, 0), ["DEATH GUARD", "INFANTRY", "PLAGUE LEGIONS"])
	check(Abilities.daemon_lord_of_nurgle_toughness_bonus(state, 2) == 1, "Daemon Lord of Nurgle adds +1 Toughness within 6\"")
	state.phase = "movement"
	check(bool(Abilities.apply_nurgles_rot(state, 1, 2).get("ok", false)), "Nurgle's Rot marks an enemy unit")
	check(Abilities.nurgles_rot_toughness_modifier(state, 2) == -1, "Nurgle's Rot subtracts 1 Toughness")

	state = _state()
	_add(state, 1, 1, 1, "death-guard-great-unclean-one", Vector2.ZERO, ["DEATH GUARD", "MONSTER"])
	_add(state, 2, 2, 1, "death-guard-plaguebearers", Vector2(3, 0), ["DEATH GUARD", "INFANTRY"])
	_add(state, 3, 2, 1, "death-guard-plaguebearers", Vector2(4, 0), ["DEATH GUARD", "INFANTRY"], 0)
	check(bool(Abilities.reverberating_summons_return(state, 1, 2).get("returned", false)), "Reverberating Summons returns a destroyed Plaguebearer")

	state = _state()
	state.phase = "command"
	_add(state, 1, 1, 1, "death-guard-plaguebearers", Vector2.ZERO, ["DEATH GUARD", "INFANTRY"])
	state["mission"] = {"objectives": [{"id": 1, "kind": "marker", "position": Vector2.ZERO, "controller": 1, "secured": 0}]}
	check(bool(Abilities.mark_infected_outbreak(state, 1, 1).get("ok", false)), "Infected Outbreak secures a controlled objective")

	state = _state()
	_add(state, 1, 1, 1, "death-guard-plague-drones", Vector2.ZERO, ["DEATH GUARD", "MOUNTED"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(bool(Abilities.mark_deaths_heads(state, 1, 2).get("ok", false)), "Death's Heads marks a shot target")

	state = _state()
	_add(state, 1, 1, 1, "death-guard-defiler", Vector2.ZERO, ["DEATH GUARD", "VEHICLE"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(Abilities.scuttling_walker_move_allowed(state, 1), "Scuttling Walker allows moving through models")
	check(bool(Abilities.mark_barrage_of_filth(state, 1, 2).get("ok", false)), "Barrage of Filth marks a target")
	check(Abilities.ignores_cover(state, 1, 2, false), "Barrage of Filth denies Benefit of Cover")

	state = _state()
	_add(state, 1, 1, 1, "plague-marines", Vector2.ZERO, ["DEATH GUARD", "INFANTRY"])
	Rules.enable(state, {1: "virulent-vectorium"})
	check(state.has("death_guard_datasheets"), "Rules.enable initialises datasheet ability state")
	var rules_hit := Rules.hit_bonus(state, 1, 1, 2, false)
	check(rules_hit == Abilities.hit_bonus(state, 1, 1, 2, false), "Rules.hit_bonus delegates to the datasheet layer")

	print("Death Guard datasheet ability checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)
