extends SceneTree
## Focused checks for the Tyranids datasheet unit-ability layer.
const Abilities = preload("res://scripts/edition_11/tyranids_unit_abilities.gd")
const Rules = preload("res://scripts/edition_11/tyranids_rules.gd")
const FactionRegistry = preload("res://scripts/edition_11/faction_registry.gd")

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func _state() -> Dictionary:
	var state := {
		"units": {},
		"squads": {},
		"turn": 1,
		"round": 1,
		"phase": "shooting",
		"active": 1,
		"cp": {1: 0, 2: 0},
		"tyranids": {"enabled": true},
	}
	Abilities.ensure_state(state)
	return state

func _add(state: Dictionary, id: int, squad: int, owner: int, slug: String, position: Vector2, keywords: Array, wounds: int = 1, role: String = "", attached: bool = false) -> void:
	var prefix := "40kdc:11e:tyranids:" if "TYRANIDS" in keywords else "40kdc:11e:other:"
	state.units[id] = {
		"definition_id": prefix + slug,
		"squad": squad,
		"owner": owner,
		"wounds": wounds,
		"max_wounds": wounds,
		"position": position,
		"base": {"radius_inches": 0.5},
		"keywords": keywords,
		"movement": 6,
		"melee_weapons": [{"id": "test-blade"}],
		"attachment_role": role,
	}
	if not state.squads.has(squad):
		state.squads[squad] = {"owner": owner, "starting_strength": 1, "attached": attached, "name": slug}
	else:
		state.squads[squad]["attached"] = bool(state.squads[squad].get("attached", false)) or attached

func _set_squad(state: Dictionary, squad: int, values: Dictionary) -> void:
	if not state.squads.has(squad):
		state.squads[squad] = {"owner": 0, "starting_strength": 1, "attached": false, "name": "squad-%d" % squad}
	state.squads[squad].merge(values, true)

func _objective(state: Dictionary, position: Vector2, controller: int = 0) -> void:
	var objectives: Array = state.get("mission", {}).get("objectives", [])
	objectives.append({"kind": "marker", "position": position, "controller": controller, "elevation": 0.0})
	state["mission"] = {"objectives": objectives}

func run() -> void:
	_test_onslaught()
	_test_node_lash()
	_test_feeding_frenzy_and_airborne()
	_test_encephalic_diffusion()
	_test_auras()
	_test_guardian_and_norn()
	_test_shadow_and_psychic_terror()
	_test_will_of_the_hive_mind()
	_test_target_marks()
	_test_rerolls()
	_test_adaptive_and_predators()
	_test_disruption()
	_test_leadership_and_feeder()
	_test_stratagem_discounts()
	_test_hive_commander_and_neuroloids()
	_test_spirit_leech_and_paroxysm()
	_test_sphere_spawns_and_charge_block()
	_test_singular_purpose()
	_test_misc_helpers()
	_test_zero_hooks()
	_test_faction_registry_hooks()
	_test_additional_helpers()

	print("Tyranids datasheet ability checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)

func _test_onslaught() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "hive-tyrant", Vector2.ZERO, ["TYRANIDS", "MONSTER", "CHARACTER"], 12)
	_add(state, 2, 2, 1, "termagants", Vector2(3, 0), ["TYRANIDS", "INFANTRY", "BATTLELINE"])
	var near_profile := {"strength": 3, "keywords": {}}
	Abilities.apply_weapon_bonuses(state, 2, 2, 9, false, near_profile)
	check(bool(near_profile.get("keywords", {}).get("assault", false)), "Onslaught grants Assault within 6\"")
	check(bool(near_profile.get("keywords", {}).get("lethal-hits", false)), "Onslaught grants Lethal Hits within 6\"")

	state = _state()
	_add(state, 1, 1, 1, "hive-tyrant", Vector2.ZERO, ["TYRANIDS", "MONSTER", "CHARACTER"], 12)
	_add(state, 2, 2, 1, "termagants", Vector2(12, 0), ["TYRANIDS", "INFANTRY", "BATTLELINE"])
	var far_profile := {"strength": 3, "keywords": {}}
	Abilities.apply_weapon_bonuses(state, 2, 2, 9, false, far_profile)
	check(not bool(far_profile.get("keywords", {}).get("assault", false)), "Onslaught does not reach beyond 6\"")
	check(not bool(far_profile.get("keywords", {}).get("lethal-hits", false)), "Onslaught Lethal Hits is range-gated")

	state = _state()
	_add(state, 1, 1, 1, "tervigon", Vector2.ZERO, ["TYRANIDS", "MONSTER", "CHARACTER"], 10)
	_add(state, 2, 2, 1, "termagants", Vector2(3, 0), ["TYRANIDS", "INFANTRY"])
	var brood_profile := {"strength": 3, "keywords": {}}
	Abilities.apply_weapon_bonuses(state, 2, 2, 9, false, brood_profile)
	check(bool(brood_profile.get("keywords", {}).get("lethal-hits", false)), "Brood Progenitor grants Termagants Lethal Hits within 6\"")

	state = _state()
	_add(state, 1, 1, 1, "tervigon", Vector2.ZERO, ["TYRANIDS", "MONSTER", "CHARACTER"], 10)
	_add(state, 2, 2, 1, "hormagaunts", Vector2(3, 0), ["TYRANIDS", "INFANTRY"])
	var wrong_profile := {"strength": 3, "keywords": {}}
	Abilities.apply_weapon_bonuses(state, 2, 2, 9, false, wrong_profile)
	check(not bool(wrong_profile.get("keywords", {}).get("lethal-hits", false)), "Brood Progenitor only affects Termagants")

func _test_node_lash() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "neurotyrant", Vector2.ZERO, ["TYRANIDS", "PSYKER", "CHARACTER"], 8, "leader", true)
	_add(state, 2, 1, 1, "tyrant-guard", Vector2(1, 0), ["TYRANIDS", "INFANTRY"], 1, "bodyguard", true)
	_add(state, 3, 3, 2, "intercessor-squad", Vector2(5, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(Abilities.hit_bonus(state, 1, 1, 3, false) == 1, "Node Lash adds +1 Hit while the Neurotyrant leads")
	_set_squad(state, 3, {"battle_shocked": true})
	check(Abilities.attacker_wound_modifier(state, 1, 1, 3, false) == 1, "Node Lash adds +1 Wound against a Battle-shocked target")

	state = _state()
	_add(state, 1, 1, 1, "neurotyrant", Vector2.ZERO, ["TYRANIDS", "PSYKER", "CHARACTER"], 8)
	check(Abilities.hit_bonus(state, 1, 1, 3, false) == 0, "Node Lash does not apply when not leading")

func _test_feeding_frenzy_and_airborne() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "psychophage", Vector2.ZERO, ["TYRANIDS", "MONSTER"], 10)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(3, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	_add(state, 3, 2, 2, "intercessor-squad", Vector2(3, 2), ["ADEPTUS ASTARTES", "INFANTRY"])
	_set_squad(state, 2, {"starting_strength": 5})
	check(Abilities.hit_bonus(state, 1, 1, 2, true) == 1, "Feeding Frenzy adds +1 Hit against Below Starting Strength")
	check(Abilities.attacker_wound_modifier(state, 1, 1, 2, true) == 1, "Feeding Frenzy adds +1 Wound Below Half-strength")

	state = _state()
	_add(state, 1, 1, 1, "psychophage", Vector2.ZERO, ["TYRANIDS", "MONSTER"], 10)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(3, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(Abilities.hit_bonus(state, 1, 1, 2, true) == 0, "Feeding Frenzy does not apply to a full-strength target")

	state = _state()
	_add(state, 1, 1, 1, "hive-crone", Vector2.ZERO, ["TYRANIDS", "MONSTER", "FLY"], 12)
	_add(state, 2, 2, 2, "assault-marines", Vector2(9, 0), ["ADEPTUS ASTARTES", "INFANTRY", "FLY"])
	check(Abilities.hit_bonus(state, 1, 1, 2, false) == 1, "Airborne Predator adds +1 Hit against FLY")
	state.units[2]["keywords"] = ["ADEPTUS ASTARTES", "INFANTRY"]
	check(Abilities.hit_bonus(state, 1, 1, 2, false) == 0, "Airborne Predator does not apply to non-FLY")

func _test_encephalic_diffusion() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "maleceptor", Vector2.ZERO, ["TYRANIDS", "MONSTER", "PSYKER"], 12)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(3, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	_add(state, 3, 3, 2, "intercessor-squad", Vector2(3, 2), ["ADEPTUS ASTARTES", "INFANTRY"])
	_set_squad(state, 2, {"starting_strength": 3})
	check(Abilities.hit_bonus(state, 2, 2, 1, false) == -1, "Encephalic Diffusion subtracts 1 from the nearby enemy's Hit rolls")
	check(Abilities.attacker_wound_modifier(state, 2, 2, 1, false) == -1, "Encephalic Diffusion subtracts 1 from Wound rolls when Below Half-strength")
	check(Abilities.hit_bonus(state, 3, 3, 1, false) == -1, "Encephalic Diffusion reaches a second nearby enemy only")
	state.units[1]["position"] = Vector2(20, 0)
	check(Abilities.hit_bonus(state, 2, 2, 1, false) == 0, "Encephalic Diffusion ends outside 6\"")

func _test_auras() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "venomthropes", Vector2.ZERO, ["TYRANIDS", "INFANTRY"], 3)
	_add(state, 2, 2, 1, "termagants", Vector2(3, 0), ["TYRANIDS", "INFANTRY"])
	_add(state, 3, 3, 2, "intercessor-squad", Vector2(3, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(Abilities.unit_has_stealth(state, 2), "Foul Spores grants Stealth to a nearby Tyranids unit")
	check(not Abilities.unit_has_stealth(state, 3), "Foul Spores does not grant Stealth to enemies")
	state.units[2]["position"] = Vector2(12, 0)
	check(not Abilities.unit_has_stealth(state, 2), "Foul Spores ends outside 6\"")

	state = _state()
	_add(state, 1, 1, 1, "zoanthropes", Vector2.ZERO, ["TYRANIDS", "INFANTRY", "PSYKER"], 4)
	_add(state, 2, 2, 1, "termagants", Vector2(3, 0), ["TYRANIDS", "INFANTRY"])
	check(Abilities.invulnerable_save_override(state, state.units[2], false) == 6, "Warp Field grants a 6+ invulnerable save within 6\"")
	state.units[2]["position"] = Vector2(12, 0)
	check(Abilities.invulnerable_save_override(state, state.units[2], false) == 0, "Warp Field ends outside 6\"")

func _test_guardian_and_norn() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "hive-tyrant", Vector2.ZERO, ["TYRANIDS", "MONSTER", "CHARACTER"], 12, "leader", true)
	_add(state, 2, 1, 1, "tyrant-guard", Vector2(1, 0), ["TYRANIDS", "INFANTRY"], 1, "bodyguard", true)
	var guardian: Array = Abilities.feels_no_pain_for_unit(state, state.units[1])
	var found := false
	for entry: Dictionary in guardian:
		if int(entry.get("target", 0)) == 5 and str(entry.get("against", "")) == "any":
			found = true
	check(found, "Guardian Organism grants the leading Character Feel No Pain 5+")

	state = _state()
	_add(state, 1, 1, 1, "hive-tyrant", Vector2.ZERO, ["TYRANIDS", "MONSTER", "CHARACTER"], 12, "leader", true)
	var no_guard = Abilities.feels_no_pain_for_unit(state, state.units[1])
	check(no_guard.is_empty(), "Guardian Organism needs a Tyrant Guard bodyguard")

	state = _state()
	_add(state, 1, 1, 1, "norn-emissary", Vector2.ZERO, ["TYRANIDS", "MONSTER", "CHARACTER"], 20)
	var norn: Array = Abilities.feels_no_pain_for_unit(state, state.units[1])
	var mortal_fnp := false
	for entry: Dictionary in norn:
		if int(entry.get("target", 0)) == 4 and str(entry.get("against", "")) == "mortal":
			mortal_fnp = true
	check(mortal_fnp, "Unnatural Resilience grants Feel No Pain 4+ against mortal wounds")

func _test_shadow_and_psychic_terror() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "neurotyrant", Vector2.ZERO, ["TYRANIDS", "PSYKER", "CHARACTER"], 8)
	Rules.enable(state, {1: "invasion-fleet"})
	check(Abilities.psychic_terror_penalty(state, 1) == -1, "Psychic Terror adds -1 to Shadow in the Warp")
	var shadow := Rules.use_shadow_in_the_warp(state, 1)
	check(int(shadow.get("battle_shock_penalty", 0)) == -2, "Shadow in the Warp reaches -2 with Psychic Terror")

	state = _state()
	_add(state, 1, 1, 1, "hive-tyrant", Vector2.ZERO, ["TYRANIDS", "MONSTER", "CHARACTER"], 12)
	Rules.enable(state, {1: "invasion-fleet"})
	check(int(Rules.use_shadow_in_the_warp(state, 1).get("battle_shock_penalty", 0)) == -1, "Shadow in the Warp stays -1 without Psychic Terror")

func _test_will_of_the_hive_mind() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "hive-tyrant", Vector2.ZERO, ["TYRANIDS", "MONSTER", "CHARACTER"], 12)
	_add(state, 2, 2, 1, "termagants", Vector2(6, 0), ["TYRANIDS", "INFANTRY"])
	check(Abilities.stratagem_cp_discount(state, 1, 2, "rapid-ingress") == 1, "Will of the Hive Mind reduces a nearby Tyranids Stratagem by 1CP")
	Abilities.consume_stratagem_cp_discount(state, 1, 2, "rapid-ingress")
	check(Abilities.stratagem_cp_discount(state, 1, 2, "rapid-ingress") == 0, "Will of the Hive Mind is once per battle round")
	state["round"] = 2
	check(Abilities.stratagem_cp_discount(state, 1, 2, "rapid-ingress") == 1, "Will of the Hive Mind returns next battle round")

	state = _state()
	_add(state, 1, 1, 1, "hive-tyrant", Vector2.ZERO, ["TYRANIDS", "MONSTER", "CHARACTER"], 12)
	_add(state, 2, 2, 1, "termagants", Vector2(20, 0), ["TYRANIDS", "INFANTRY"])
	check(Abilities.stratagem_cp_discount(state, 1, 2, "rapid-ingress") == 0, "Will of the Hive Mind requires the unit within 12\"")

func _test_target_marks() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "pyrovores", Vector2.ZERO, ["TYRANIDS", "INFANTRY"], 3)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(9, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	_add(state, 3, 3, 2, "intercessor-squad", Vector2(12, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(bool(Abilities.apply_burning_spray(state, 1, 2).get("ok", false)), "Burning Spray marks the hit enemy unit")
	check(Abilities.ignores_cover(state, 1, 2, false), "Burning Spray removes the Benefit of Cover")
	check(not Abilities.ignores_cover(state, 1, 3, false), "Burning Spray does not affect another unit")
	check(not Abilities.ignores_cover(state, 1, 2, true), "Burning Spray is a ranged-phase effect")

	state = _state()
	_add(state, 1, 1, 1, "exocrine", Vector2.ZERO, ["TYRANIDS", "MONSTER"], 12)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(9, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(bool(Abilities.apply_symbiotic_targeting(state, 1, 2).get("ok", false)), "Symbiotic Targeting marks the hit enemy unit")
	check(Abilities.hit_reroll(state, 1, 1, 2, false) == "ones", "Symbiotic Targeting re-rolls Hit rolls of 1")
	state["phase"] = "fight"
	check(Abilities.hit_reroll(state, 1, 1, 2, false) == "none", "Symbiotic Targeting expires with the phase")

	state = _state()
	_add(state, 1, 1, 1, "psychophage", Vector2.ZERO, ["TYRANIDS", "MONSTER"], 10)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(9, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(bool(Abilities.apply_bio_stimulus(state, 1, 2).get("ok", false)), "Bio-stimulus marks the hit enemy unit")
	var melee_profile := {"strength": 4, "ap": 0, "keywords": {}}
	Abilities.apply_weapon_bonuses(state, 1, 1, 2, true, melee_profile)
	check(int(melee_profile.get("ap", 0)) == -1, "Bio-stimulus improves the AP of friendly melee attacks")

func _test_rerolls() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "genestealers", Vector2.ZERO, ["TYRANIDS", "INFANTRY"], 1)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(9, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(Abilities.hit_reroll(state, 1, 1, 2, true) == "ones", "Vanguard Predator re-rolls Hit rolls of 1")
	check(Abilities.wound_reroll(state, 1, 1, 2, true) == "none", "Vanguard Predator does not re-roll Wounds away from objectives")
	_objective(state, Vector2(9, 0))
	check(Abilities.wound_reroll(state, 1, 1, 2, true) == "ones", "Vanguard Predator re-rolls Wound rolls of 1 near an objective")

	state = _state()
	_add(state, 1, 1, 1, "old-one-eye", Vector2.ZERO, ["TYRANIDS", "MONSTER", "CHARACTER"], 10, "leader", true)
	_add(state, 2, 1, 1, "carnifexes", Vector2(1, 0), ["TYRANIDS", "MONSTER"], 9, "bodyguard", true)
	check(Abilities.hit_reroll(state, 1, 1, 3, true) == "failed", "Alpha Leader re-rolls the Hit roll while leading")

	state = _state()
	_add(state, 1, 1, 1, "old-one-eye", Vector2.ZERO, ["TYRANIDS", "MONSTER", "CHARACTER"], 10)
	check(Abilities.hit_reroll(state, 1, 1, 3, true) == "none", "Alpha Leader does not apply without a bodyguard")

func _test_adaptive_and_predators() -> void:
	var state := _state()
	state["phase"] = "fight"
	_add(state, 1, 1, 1, "tyranid-warriors-with-melee-bio-weapons", Vector2.ZERO, ["TYRANIDS", "INFANTRY"], 3)
	check(bool(Abilities.choose_adaptive_instinct(state, 1, "strength").get("ok", false)), "Adaptive Instincts selects +1 Strength")
	var profile := {"strength": 4, "keywords": {}}
	Abilities.apply_weapon_bonuses(state, 1, 1, 2, true, profile)
	check(int(profile.get("strength", 0)) == 5, "Adaptive Instincts adds +1 Strength to melee weapons")
	check(not bool(Abilities.choose_adaptive_instinct(state, 1, "toughness").get("ok", false)), "Adaptive Instincts is once per turn")

	state = _state()
	state["phase"] = "fight"
	_add(state, 1, 1, 1, "tyranid-warriors-with-melee-bio-weapons", Vector2.ZERO, ["TYRANIDS", "INFANTRY"], 3)
	check(bool(Abilities.choose_adaptive_instinct(state, 1, "toughness").get("ok", false)), "Adaptive Instincts selects +1 Toughness")
	check(Abilities.adaptive_instinct_toughness_bonus(state, 1) == 1, "Adaptive Instincts exposes the +1 Toughness helper")

	state = _state()
	_add(state, 1, 1, 1, "hormagaunts", Vector2.ZERO, ["TYRANIDS", "INFANTRY"])
	_add(state, 2, 2, 1, "termagants", Vector2.ZERO, ["TYRANIDS", "INFANTRY"])
	check(Abilities.charge_after_advance(state, 1), "Bounding Leap allows Hormagaunts to charge after Advancing")
	check(not Abilities.charge_after_advance(state, 2), "Bounding Leap is Hormagaunt-only")

	state = _state()
	_add(state, 1, 1, 1, "tyranid-warriors-with-ranged-bio-weapons", Vector2.ZERO, ["TYRANIDS", "INFANTRY"])
	_add(state, 2, 2, 1, "tyranid-warriors-with-melee-bio-weapons", Vector2.ZERO, ["TYRANIDS", "INFANTRY"])
	check(Abilities.shoot_after_fallback(state, 1) and Abilities.charge_after_fallback(state, 1), "Adaptable Predators shoots and charges after Falling Back")
	check(not Abilities.shoot_after_fallback(state, 2), "Adaptable Predators is the ranged Warriors datasheet")

func _test_disruption() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "barbgaunts", Vector2.ZERO, ["TYRANIDS", "INFANTRY"], 5)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(9, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(bool(Abilities.apply_disruption_bombardment(state, 1, 2).get("ok", false)), "Disruption Bombardment disrupts an Infantry unit")
	check(is_equal_approx(Abilities.move_penalty(state, 2), -2.0), "Disrupted units suffer -2\" Move")
	check(Abilities.charge_modifier(state, 2) == -2, "Disrupted units suffer -2 to Charge rolls")
	check(Abilities.advance_bonus(state, 2) == -2, "Disrupted units suffer -2 to Advance rolls")
	state["turn"] = 2
	check(Abilities.is_disrupted(state, 2), "Disruption lasts through the opponent's next turn")
	state["turn"] = 3
	check(not Abilities.is_disrupted(state, 2), "Disruption expires after the opponent's next turn")

func _test_leadership_and_feeder() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "deathleaper", Vector2.ZERO, ["TYRANIDS", "CHARACTER"], 5)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(3, 0), ["ADEPTUS ASTARTES", "INFANTRY", "CHARACTER"])
	_add(state, 3, 3, 1, "termagants", Vector2(3, 0), ["TYRANIDS", "INFANTRY"])
	check(Abilities.leadership_override(state, 2, 7) == 8, "Fear of the Unseen worsens nearby enemy Leadership")
	check(Abilities.leadership_override(state, 3, 7) == 7, "Fear of the Unseen does not worsen friendly Leadership")
	_set_squad(state, 2, {"starting_strength": 3})
	check(Abilities.fear_of_the_unseen_forces_test(state, 2), "Fear of the Unseen forces a Battle-shock test below Starting Strength")
	check(Abilities.feeder_tendrils_cp(state, 1, 2) == 1, "Feeder Tendrils awards 1CP against a Character")
	_add(state, 4, 4, 2, "guardsmen", Vector2(4, 0), ["ASTRA MILITARUM", "INFANTRY"])
	check(Abilities.feeder_tendrils_cp(state, 1, 4) == 0, "Feeder Tendrils does not award CP against non-Characters")

func _test_stratagem_discounts() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "von-ryans-leapers", Vector2.ZERO, ["TYRANIDS", "INFANTRY"])
	check(Abilities.stratagem_cp_discount(state, 1, 1, "heroic-intervention") == 1, "Pouncing Leap makes Heroic Intervention cost 1CP less")

	state = _state()
	_add(state, 1, 1, 1, "hyperadapted-raveners", Vector2.ZERO, ["TYRANIDS", "INFANTRY"])
	check(Abilities.stratagem_cp_discount(state, 1, 1, "rapid-ingress") == 1, "Hypersensory Array discounts Rapid Ingress once per round")
	Abilities.consume_stratagem_cp_discount(state, 1, 1, "rapid-ingress")
	check(Abilities.stratagem_cp_discount(state, 1, 1, "rapid-ingress") == 0, "Hypersensory Array is spent for the round")

	state = _state()
	_add(state, 1, 1, 1, "sporocyst", Vector2.ZERO, ["TYRANIDS", "MONSTER"], 10)
	check(Abilities.stratagem_cp_discount(state, 1, 1, "fire-overwatch") == 1, "Hive Defences makes Fire Overwatch free once per turn")
	Abilities.consume_stratagem_cp_discount(state, 1, 1, "fire-overwatch")
	check(Abilities.stratagem_cp_discount(state, 1, 1, "fire-overwatch") == 0, "Hive Defences is once per turn")

func _test_hive_commander_and_neuroloids() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "the-swarmlord", Vector2.ZERO, ["TYRANIDS", "MONSTER", "CHARACTER"], 12)
	Rules.enable(state, {1: "invasion-fleet"})
	Rules.start_command(state)
	check(int(state.cp[1]) == 1, "Hive Commander grants 1CP at the start of the Command phase")
	Rules.start_command(state)
	check(int(state.cp[1]) == 1, "Hive Commander does not repeat in the same turn")

	state = _state()
	_add(state, 1, 1, 1, "neurotyrant", Vector2.ZERO, ["TYRANIDS", "PSYKER", "CHARACTER", "SYNAPSE"], 8)
	_add(state, 2, 2, 1, "termagants", Vector2(12, 0), ["TYRANIDS", "INFANTRY"])
	state["phase"] = "command"
	check(not Rules.in_synapse_range(state, 2), "Termagants outside Synapse Range start outside it")
	check(bool(Abilities.set_neuroloids(state, 1, [2]).get("ok", false)), "Neuroloids selects a unit within 18\"")
	check(Abilities.neuroloid_active(state, 2), "Neuroloids mark the unit as active")
	check(Rules.in_synapse_range(state, 2), "Neuroloids place the unit in Synapse Range")

	state = _state()
	_add(state, 1, 1, 1, "the-swarmlord", Vector2.ZERO, ["TYRANIDS", "MONSTER", "CHARACTER", "SYNAPSE"], 12)
	_add(state, 2, 2, 1, "termagants", Vector2(8, 0), ["TYRANIDS", "INFANTRY"])
	check(Rules.in_synapse_range(state, 2), "Domination of the Hive Mind extends Synapse Range to 9\"")

func _test_spirit_leech_and_paroxysm() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "zoanthropes", Vector2.ZERO, ["TYRANIDS", "INFANTRY", "PSYKER"], 4)
	state.units[1]["model_name"] = "Neurothrope"
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(3, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	var leech := Abilities.spirit_leech_resolve(state, 1, 2, func() -> int: return 2)
	check(bool(leech.get("ok", false)) and int(leech.get("mortal_wounds", 0)) == 2, "Spirit Leech rolls D3 mortal wounds with a Neurothrope")

	state = _state()
	state["phase"] = "fight"
	_add(state, 1, 1, 1, "winged-hive-tyrant", Vector2.ZERO, ["TYRANIDS", "MONSTER", "PSYKER"], 12)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(9, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	var gaze := Abilities.paroxysm_resolve(state, 1, 2, func() -> int: return 3, func() -> int: return 2)
	check(int(gaze.get("attacks_penalty", 0)) == 1, "Paroxysm subtracts 1 from the target's Attacks on a 2+")
	var enemy_profile := {"attacks": 3, "strength": 4, "keywords": {}}
	Abilities.apply_weapon_bonuses(state, 2, 2, 1, false, enemy_profile)
	check(int(enemy_profile.get("attacks", 0)) == 2, "Paroxysm reduces the marked enemy's weapon Attacks")

	state = _state()
	state["phase"] = "fight"
	_add(state, 1, 1, 1, "winged-hive-tyrant", Vector2.ZERO, ["TYRANIDS", "MONSTER", "PSYKER"], 12)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(9, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	var miscast := Abilities.paroxysm_resolve(state, 1, 2, func() -> int: return 1, func() -> int: return 2)
	check(int(miscast.get("self_mortal_wounds", 0)) == 2 and int(miscast.get("attacks_penalty", 0)) == 0, "Paroxysm miscasts on a 1")

func _test_sphere_spawns_and_charge_block() -> void:
	var state := _state()
	state["phase"] = "fight"
	state["active"] = 2
	_add(state, 1, 1, 1, "harpy", Vector2.ZERO, ["TYRANIDS", "MONSTER", "FLY"], 12)
	var spawn := Abilities.spore_mine_cysts_spawn(state, 1, func() -> int: return 2)
	check(bool(spawn.get("ok", false)) and int(spawn.get("models", 0)) == 2, "Spore Mine Cysts spawns D3 Spore Mines")
	check(not bool(Abilities.spore_mine_cysts_spawn(state, 1, func() -> int: return 2).get("ok", false)), "Spore Mine Cysts spawns once per turn")
	check(Abilities.spore_mine_cysts_mortal_wounds(state, 1, func() -> int: return 3) == 6, "Spore Mine Cysts rolls six shots on 3+")

	state = _state()
	_add(state, 1, 1, 1, "gargoyles", Vector2.ZERO, ["TYRANIDS", "INFANTRY", "FLY"])
	check(not Abilities.charge_blocked(state, 1), "Gargoyles can charge before using Winged Swarm")
	check(bool(Abilities.use_winged_swarm(state, 1).get("ok", false)), "Winged Swarm records its free Normal move")
	check(Abilities.charge_blocked(state, 1), "Winged Swarm bars the unit from charging this turn")
	state["turn"] = 2
	check(not Abilities.charge_blocked(state, 1), "Winged Swarm charge block ends with the turn")

	state = _state()
	_add(state, 1, 1, 1, "trygon", Vector2.ZERO, ["TYRANIDS", "MONSTER"], 12)
	check(bool(Abilities.use_subterranean_tunnels(state, 1).get("ok", false)), "Subterranean Tunnels records its deep-strike setup")
	check(Abilities.charge_blocked(state, 1), "Subterranean Tunnels bars a charge until end of turn")

func _test_singular_purpose() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "norn-emissary", Vector2.ZERO, ["TYRANIDS", "MONSTER", "CHARACTER"], 20)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(9, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	_add(state, 3, 3, 2, "intercessor-squad", Vector2(12, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(bool(Abilities.set_singular_purpose(state, 1, "enemy-unit", 2).get("ok", false)), "Singular Purpose selects an enemy unit")
	check(Abilities.hit_reroll(state, 1, 1, 2, true) == "failed", "Singular Purpose re-rolls the Hit roll against the selected enemy")
	check(Abilities.wound_reroll(state, 1, 1, 2, true) == "failed", "Singular Purpose re-rolls the Wound roll against the selected enemy")
	check(Abilities.hit_reroll(state, 1, 1, 3, true) == "none", "Singular Purpose does not apply to other enemies")
	check(not bool(Abilities.set_singular_purpose(state, 1, "objective", 0).get("ok", false)), "Singular Purpose is selected once")

	state = _state()
	_add(state, 1, 1, 1, "norn-assimilator", Vector2.ZERO, ["TYRANIDS", "MONSTER", "CHARACTER"], 20)
	_objective(state, Vector2.ZERO, 1)
	check(bool(Abilities.set_singular_purpose(state, 1, "objective", 0).get("ok", false)), "Singular Purpose selects an objective")
	var fnp: Array = Abilities.feels_no_pain_for_unit(state, state.units[1])
	var objective_fnp := false
	for entry: Dictionary in fnp:
		if int(entry.get("target", 0)) == 5:
			objective_fnp = true
	check(objective_fnp, "Singular Purpose grants Feel No Pain 5+ in the selected objective's range")
	check(Abilities.singular_purpose_oc(state, 1, 3) == 15, "Singular Purpose sets Objective Control to 15 in range")

func _test_misc_helpers() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "ripper-swarms", Vector2.ZERO, ["TYRANIDS", "SWARM"], 3)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(2, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(Abilities.chitinous_horrors_halves_oc(state, 2), "Chitinous Horrors halves the OC of an engaged enemy")
	check(is_equal_approx(Abilities.chitinous_horrors_oc_multiplier(state, 2), 0.5), "Chitinous Horrors exposes the OC multiplier")

	state = _state()
	state["phase"] = "fight"
	_add(state, 1, 1, 1, "parasite-of-mortrex", Vector2.ZERO, ["TYRANIDS", "CHARACTER"], 6)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(2, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(Abilities.it_itches_target(state, 1) == 2, "It Itches! targets an enemy within Engagement Range")

	state = _state()
	state["phase"] = "command"
	_add(state, 1, 1, 1, "neurolictor", Vector2.ZERO, ["TYRANIDS", "INFANTRY"], 5)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(9, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(Abilities.neural_disruption_forces_test(state, 1, 2), "Neural Disruption targets an enemy within 12\" in the Command phase")
	check(Abilities.cannot_be_warlord(state, 1), "Hunter Organism marks the Neurolictor as unable to be Warlord")

	state = _state()
	_add(state, 1, 1, 1, "hive-guard", Vector2.ZERO, ["TYRANIDS", "INFANTRY"], 3)
	check(Abilities.defensive_stance_overwatch_threshold(state, 1) == 5, "Defensive Stance scores Overwatch hits on 5+")
	_objective(state, Vector2.ZERO, 1)
	check(Abilities.defensive_stance_overwatch_threshold(state, 1) == 4, "Defensive Stance improves to 4+ on a controlled objective")

	state = _state()
	_add(state, 1, 1, 1, "mawloc", Vector2.ZERO, ["TYRANIDS", "MONSTER"], 14)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(9, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	var terror := Abilities.terror_from_the_deep_resolve(state, 1, func() -> int: return 5, func() -> int: return 1)
	check(int(terror.get("mortal_wounds", 0)) == 3, "Terror From The Deep deals 3 mortal wounds on a 5+")

	state = _state()
	state["phase"] = "fight"
	_add(state, 1, 1, 1, "haruspex", Vector2.ZERO, ["TYRANIDS", "MONSTER"], 14)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(3, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	var spectacle := Abilities.grisly_spectacle_targets(state, 1, 1)
	check(2 in spectacle, "Grisly Spectacle forces a test on an enemy within 6\" after a kill")
	check(Abilities.grisly_spectacle_targets(state, 1, 0).is_empty(), "Grisly Spectacle does not trigger without a kill")

func _test_zero_hooks() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "termagants", Vector2.ZERO, ["TYRANIDS", "INFANTRY"])
	check(Abilities.defender_hit_modifier(state, 1, false) == 0, "No Tyranids datasheet ability penalises attacks against the unit")
	check(not Abilities.free_damage_reroll(state, 1, 2, false), "No Tyranids datasheet ability grants a free Damage re-roll")
	check(not Abilities.can_reroll_advance(state, 1), "No Tyranids datasheet ability grants an Advance re-roll")
	check(not Abilities.can_reroll_charge(state, 1), "No Tyranids datasheet ability grants a Charge re-roll")
	check(is_equal_approx(Abilities.move_bonus(state, 1), 0.0), "No Tyranids datasheet ability increases Move")
	check(not Abilities.unit_has_cover(state, 1), "No Tyranids datasheet ability grants the Benefit of Cover")
	check(Abilities.parasitic_infection_spawn_count(func() -> int: return 2) == 2, "Parasitic Infection spawns D3 Ripper Swarm models")
	check(Abilities.swallow_whole_heal(func() -> int: return 3) == 5, "Swallow Whole regains D3+2 lost wounds")

func _test_faction_registry_hooks() -> void:
	var state := _state()
	Rules.enable(state, {1: "invasion-fleet"})
	_add(state, 1, 1, 1, "neurotyrant", Vector2.ZERO, ["TYRANIDS", "PSYKER", "CHARACTER"], 8, "leader", true)
	_add(state, 2, 1, 1, "tyrant-guard", Vector2(1, 0), ["TYRANIDS", "INFANTRY"], 1, "bodyguard", true)
	_add(state, 3, 3, 2, "intercessor-squad", Vector2(9, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(FactionRegistry.hook_hit_bonus(state, 1, 1, 3, false) == 1, "FactionRegistry dispatches the Tyranids Hit hook")

	_add(state, 4, 4, 1, "venomthropes", Vector2(20, 0), ["TYRANIDS", "INFANTRY"], 3)
	_add(state, 5, 5, 1, "termagants", Vector2(21, 0), ["TYRANIDS", "INFANTRY"])
	check(FactionRegistry.hook_unit_has_stealth(state, 5), "FactionRegistry dispatches the Tyranids Stealth hook")

	_add(state, 6, 6, 1, "hive-tyrant", Vector2(30, 0), ["TYRANIDS", "MONSTER", "CHARACTER"], 12)
	_add(state, 7, 7, 1, "termagants", Vector2(31, 0), ["TYRANIDS", "INFANTRY"])
	check(FactionRegistry.hook_stratagem_cp_discount(state, 1, 7, "rapid-ingress") == 1, "FactionRegistry dispatches the Tyranids Stratagem discount hook")

	_add(state, 8, 8, 1, "barbgaunts", Vector2(40, 0), ["TYRANIDS", "INFANTRY"], 5)
	_add(state, 9, 9, 2, "intercessor-squad", Vector2(41, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	state["phase"] = "shooting"
	Abilities.apply_disruption_bombardment(state, 8, 9)
	check(FactionRegistry.hook_charge_modifier(state, 9) == -2, "FactionRegistry dispatches the Tyranids Charge modifier hook")

func _test_additional_helpers() -> void:
	check(Abilities.death_blow_resolve(func() -> int: return 4), "Death Blow fights again on a 4+")
	check(not Abilities.death_blow_resolve(func() -> int: return 3), "Death Blow fails below 4")

	var state := _state()
	_add(state, 1, 1, 1, "tyrannofex", Vector2.ZERO, ["TYRANIDS", "MONSTER"], 16)
	check(Abilities.resilient_organism_available(state, 1), "Resilient Organism starts available")
	check(bool(Abilities.use_resilient_organism(state, 1).get("ok", false)), "Resilient Organism sets the attack damage to 0")
	check(not Abilities.resilient_organism_available(state, 1), "Resilient Organism is once per battle")

	state = _state()
	state["phase"] = "command"
	_add(state, 1, 1, 1, "tervigon", Vector2.ZERO, ["TYRANIDS", "MONSTER"], 14)
	_add(state, 2, 2, 1, "termagants", Vector2(3, 0), ["TYRANIDS", "INFANTRY"])
	var spawn := Abilities.spawn_termagants(state, 1, 2, func() -> int: return 3)
	check(bool(spawn.get("ok", false)) and int(spawn.get("models", 0)) == 6, "Spawn Termagants returns D3+3 models")
	check(not bool(Abilities.spawn_termagants(state, 1, 2, func() -> int: return 3).get("ok", false)), "Spawn Termagants is once per phase for that unit")

	state = _state()
	_add(state, 1, 1, 1, "old-one-eye", Vector2.ZERO, ["TYRANIDS", "MONSTER"], 8)
	state.units[1]["max_wounds"] = 10
	check(Abilities.unstoppable_monster_heal(state, 1, func() -> int: return 3) == 2, "Unstoppable Monster regains up to the missing wounds")

	state = _state()
	_add(state, 1, 1, 1, "tyrannocyte", Vector2.ZERO, ["TYRANIDS", "MONSTER"], 10)
	check(Abilities.aerial_seeding_available(state, 1, 2), "Aerial Seeding may arrive in turn two")
	check(not Abilities.aerial_seeding_available(state, 1, 4), "Aerial Seeding may not arrive after the third turn")
	check(Abilities.aerial_seeding_reserve_exempt(state, 1), "Aerial Seeding ignores Reserve unit limits")

	state = _state()
	_add(state, 1, 1, 1, "mucolid-spores", Vector2.ZERO, ["TYRANIDS", "MONSTER"], 1)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(3, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(Abilities.bio_minefield_blocks_advance(state, 2), "Bio-minefield blocks an enemy Advance within 6\"")
	state.units[2]["position"] = Vector2(12, 0)
	check(not Abilities.bio_minefield_blocks_advance(state, 2), "Bio-minefield ends outside 6\"")

	state = _state()
	state["phase"] = "shooting"
	_add(state, 1, 1, 1, "biovores", Vector2.ZERO, ["TYRANIDS", "INFANTRY"], 2)
	_add(state, 2, 1, 1, "biovores", Vector2(1, 0), ["TYRANIDS", "INFANTRY"], 2)
	check(Abilities.seed_spore_mines_count(state, 1) == 2, "Seed Spore Mines counts one Spore Mine per Biovore")
	check(Abilities.seed_spore_mines_available(state, 1, 1), "Seed Spore Mines is available in the Shooting phase")
	check(bool(Abilities.use_seed_spore_mines(state, 1).get("ok", false)), "Seed Spore Mines spawns the unit")
	check(not Abilities.seed_spore_mines_available(state, 1, 1), "Seed Spore Mines is once per turn")

	state = _state()
	state["phase"] = "shooting"
	_add(state, 1, 1, 1, "sporocyst", Vector2.ZERO, ["TYRANIDS", "MONSTER"], 10)
	check(Abilities.hive_defences_available(state, 1, 1), "Hive Defences offers a free Fire Overwatch")
	check(Abilities.seed_mucolids_available(state, 1, 1), "Seed Mucolids is available in the Shooting phase")

	state = _state()
	state["phase"] = "fight"
	_add(state, 1, 1, 1, "the-red-terror", Vector2.ZERO, ["TYRANIDS", "MONSTER"], 12)
	check(Abilities.subterranean_hunter_available(state, 1), "Subterranean Hunter is available outside Engagement Range")
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(2, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(not Abilities.subterranean_hunter_available(state, 1), "Subterranean Hunter is blocked while engaged")

	state = _state()
	state["phase"] = "shooting"
	_add(state, 1, 1, 1, "norn-assimilator", Vector2.ZERO, ["TYRANIDS", "MONSTER", "CHARACTER"], 20)
	_add(state, 2, 2, 2, "red-dreadnought", Vector2(9, 0), ["ADEPTUS ASTARTES", "VEHICLE"])
	Abilities.mark_harpoon_hit(state, 1, 2)
	check(Abilities.harpooned_charge_modifier(state, 1, 2) == 2, "Harpooned adds +2 to a charge against the marked Monster/Vehicle")
	state.units[2]["position"] = Vector2(20, 0)
	check(Abilities.harpooned_charge_modifier(state, 1, 2) == 0, "Harpooned requires the target within 12\"")

	state = _state()
	_add(state, 1, 1, 1, "toxicrene", Vector2.ZERO, ["TYRANIDS", "MONSTER"], 14)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(2, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(Abilities.grasping_tendrils_prevents_fallback(state, 2, func() -> int: return 3), "Grasping Tendrils stops a Fall Back on a 3+")
	check(not Abilities.grasping_tendrils_prevents_fallback(state, 2, func() -> int: return 2), "Grasping Tendrils fails on a 2")

	state = _state()
	state["phase"] = "movement"
	_add(state, 1, 1, 1, "toxicrene", Vector2.ZERO, ["TYRANIDS", "MONSTER"], 14)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(3, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	var miasma := Abilities.hypertoxic_miasma_resolve(state, 1, func() -> int: return 2, func() -> int: return 1)
	check(int(miasma.get("mortal_wounds", 0)) == 1, "Hypertoxic Miasma deals 1 mortal wound on a 2-3")

	state = _state()
	_add(state, 1, 1, 1, "mucolid-spores", Vector2.ZERO, ["TYRANIDS", "MONSTER"], 1)
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(2, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	var floating := Abilities.floating_death_resolve(state, 1, func() -> int: return 2, func() -> int: return 3)
	check(int(floating.get("destroyed", 0)) == 1 and int(floating.get("mortal_wounds", 0)) == 3, "Floating Death destroys the model and rolls D3 mortal wounds")
