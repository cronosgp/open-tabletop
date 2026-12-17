extends SceneTree
## Wave 1 parity gate: promoted authoritative descriptors produce the same
## numeric results as the imperative rules and are applied exactly once.

const EffectsEngine = preload("res://scripts/edition_11/effect_descriptor_engine.gd")
const Combat = preload("res://scripts/edition_11/combat_scenario.gd")
const Morale = preload("res://scripts/edition_11/morale.gd")
const UnitPrevention = preload("res://scripts/edition_11/unit_prevention.gd")
const AdMechRules = preload("res://scripts/edition_11/adeptus_mechanicus_rules.gd")
const ImperialKnightsSecondary = preload("res://scripts/edition_11/imperial_knights_secondary_detachments.gd")
const ChaosSpaceMarinesRules = preload("res://scripts/edition_11/chaos_space_marines_rules.gd")
const ImperialAgentsRules = preload("res://scripts/edition_11/imperial_agents_rules.gd")
const TyranidsRules = preload("res://scripts/edition_11/tyranids_rules.gd")
const LordsOfDread = preload("res://scripts/edition_11/lords_of_dread.gd")
const TauEmpireRules = preload("res://scripts/edition_11/tau_empire_rules.gd")
const GreyKnightsRules = preload("res://scripts/edition_11/grey_knights_rules.gd")
const EmperorsChildrenRules = preload("res://scripts/edition_11/emperors_children_rules.gd")
const OrksRules = preload("res://scripts/edition_11/orks_rules.gd")
const ThousandSonsRules = preload("res://scripts/edition_11/thousand_sons_rules.gd")
const ChaosDaemonsRules = preload("res://scripts/edition_11/chaos_daemons_rules.gd")
const AeldariRules = preload("res://scripts/edition_11/aeldari_rules.gd")

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error("DECLARATIVE PARITY: " + message)
		failures += 1

func fired(rows: Array, descriptor_id: String) -> bool:
	for row: Variant in rows:
		if row is Dictionary and str((row as Dictionary).get("id", "")) == descriptor_id:
			return true
	return false

func _admech_state(detachment: String) -> Dictionary:
	var state := {
		"units": {}, "squads": {}, "turn": 1, "phase": "movement", "active": 1,
		"cp": {1: 2, 2: 2}, "mission": {"objectives": []}, "terrain": {"areas": []},
		"pending_move": {}, "pending_attack": {},
	}
	AdMechRules.enable(state, {1: detachment, 2: detachment})
	return state

func _add_admech(state: Dictionary, id: int, squad: int, owner: int, slug: String, keywords: Array) -> void:
	state.units[id] = {
		"definition_id": "40kdc:11e:adeptus-mechanicus:" + slug,
		"owner": owner, "squad": squad, "wounds": 1, "max_wounds": 1,
		"on_battlefield": true, "position": Vector2(0 if owner == 1 else 8, 0),
		"base": {"radius_inches": 1.0}, "base_radius_inches": 1.0,
		"keywords": keywords, "movement": 6, "objective_control": 2,
		"feel_no_pain": [],
		"melee_weapons": [], "ranged_weapons": [],
	}
	if not state.squads.has(squad):
		state.squads[squad] = {
			"owner": owner, "starting_strength": 1, "attached": false,
			"name": slug, "objectives": [], "battle_shocked": false,
			"moved": false, "advanced": false, "moved_distance": 0.0,
			"keywords": keywords, "detachment_id": "",
			"stats": {"objective_control": 2, "wounds_per_model": 1},
		}

func _combat_state() -> Dictionary:
	return {
		"units": {}, "squads": {}, "turn": 1, "phase": "shooting", "battle_round": 1,
		"active": 1, "cp": {1: 3, 2: 3}, "mission": {"objectives": []}, "terrain": {"areas": []},
		"pending_move": {}, "pending_attack": {},
	}

func _add_combat_unit(state: Dictionary, id: int, squad: int, owner: int, prefix: String, slug: String, keywords: Array, position: Vector2, wounds: int = 1, max_wounds: int = -1) -> void:
	var maximum := wounds if max_wounds < 0 else max_wounds
	state.units[id] = {
		"id": id, "definition_id": prefix + slug, "owner": owner, "squad": squad,
		"wounds": wounds, "max_wounds": maximum, "on_battlefield": true, "position": position,
		"base": {"radius_inches": 1.0}, "base_radius_inches": 1.0, "radius": 1.0,
		"keywords": keywords, "movement": 6, "objective_control": 2, "feel_no_pain": [],
		"melee_weapons": [], "ranged_weapons": [],
	}
	if not state.squads.has(squad):
		state.squads[squad] = {
			"owner": owner, "starting_strength": 1, "attached": false, "name": slug,
			"keywords": keywords, "battle_shocked": false, "moved_distance": 0.0,
			"stats": {"objective_control": 2, "wounds_per_model": maximum},
		}

func _initialize() -> void:
	EffectsEngine.clear_cache()
	var errors: Array[String] = EffectsEngine.validate_all(EffectsEngine.load_descriptors(true))
	check(errors.is_empty(), "catalog validates: %s" % str(errors))
	check(EffectsEngine.is_authoritative("cyberpsalm-move") and EffectsEngine.is_authoritative("cyberpsalm-oc") and EffectsEngine.is_authoritative("techpriest-fnp") and EffectsEngine.is_authoritative("freeblade-fnp"), "promoted authoritative descriptors are active without opt-in flag")

	# Cohort Cybernetica: authoritative +2" Move applied once through movement_remaining.
	var cyber := _admech_state("cohort-cybernetica")
	_add_admech(cyber, 1, 1, 1, "kastelan-robots", ["ADEPTUS MECHANICUS", "LEGIO CYBERNETICA", "VEHICLE"])
	_add_admech(cyber, 2, 2, 2, "intercessor-squad", ["ADEPTUS ASTARTES", "INFANTRY"])
	var declared_move := float(EffectsEngine.passive_total_for_state("move_bonus", cyber, 1, 1))
	check(is_equal_approx(declared_move, 2.0), "cyberpsalm-move authoritative descriptor evaluates +2 (got %.2f)" % declared_move)
	check(is_equal_approx(AdMechRules.move_bonus(cyber, 1), 2.0), "AdMech move_bonus delegates to authoritative descriptor once")
	check(is_equal_approx(Combat.movement_remaining(cyber, 1), 8.0), "movement_remaining applies Cyber-Psalm +2 once (got %.2f)" % Combat.movement_remaining(cyber, 1))
	var non_cyber := _admech_state("cohort-cybernetica")
	_add_admech(non_cyber, 1, 1, 1, "skitarii-rangers", ["ADEPTUS MECHANICUS", "SKITARII", "INFANTRY"])
	check(is_equal_approx(Combat.movement_remaining(non_cyber, 1), 6.0), "non-Legio Cybernetica unit does not receive Cyber-Psalm move bonus")

	# Cyber-Psalm OC applies once through Rules.oc_bonus and Morale.objective_control.
	check(AdMechRules.oc_bonus(cyber, 1) == 1, "AdMech oc_bonus delegates to authoritative descriptor once")
	check(Morale.objective_control(cyber, 1) == 3, "objective_control applies Cyber-Psalm +1 OC once over base 2 (got %d)" % Morale.objective_control(cyber, 1))
	cyber.squads[1]["battle_shocked"] = true
	check(Morale.objective_control(cyber, 1) == 0, "battle-shocked unit gets no OC bonus")
	cyber.squads[1]["battle_shocked"] = false

	# War-Form Mantles: authoritative FNP appears once through Rule helper and UnitPrevention.
	var forge := _admech_state("lords-of-the-forge")
	_add_admech(forge, 1, 1, 1, "tech-priest-dominus", ["ADEPTUS MECHANICUS", "TECH-PRIEST", "CHARACTER", "CULT MECHANICUS"])
	_add_admech(forge, 2, 2, 2, "intercessor-squad", ["ADEPTUS ASTARTES", "INFANTRY"])
	var rules_fnp := AdMechRules.feels_no_pain_for_unit(forge, forge.units[1])
	check(rules_fnp.size() == 1 and int(rules_fnp[0].get("target", 0)) == 5, "War-Form Mantles FNP returned once by imperative helper: %s" % str(rules_fnp))
	var prevention_fnp: Variant = UnitPrevention.rules(forge, 1)
	var target_five := 0
	if prevention_fnp is Array:
		for rule_value: Variant in prevention_fnp:
			if rule_value is Dictionary and int((rule_value as Dictionary).get("target", 0)) == 5 and str((rule_value as Dictionary).get("against", "")) == "any":
				target_five += 1
	check(target_five == 1, "War-Form Mantles FNP appears exactly once in UnitPrevention.rules (got %d)" % target_five)

	# Freeblade Company: authoritative FNP 6+ appears once in UnitPrevention.
	var free_state := {
		"units": {}, "squads": {}, "turn": 1, "phase": "command", "battle_round": 1,
		"active": 1, "cp": {1: 3, 2: 3}, "mission": {"objectives": []}, "terrain": {"areas": []},
		"pending_move": {}, "pending_attack": {},
	}
	ImperialKnightsSecondary.enable(free_state, {1: "freeblade-company"})
	free_state.units[1] = {
		"id": 1, "definition_id": "40kdc:11e:imperial-knights:knight-errant", "owner": 1, "squad": 1,
		"wounds": 20, "max_wounds": 26, "on_battlefield": true, "position": Vector2.ZERO,
		"base": {"radius_inches": 1.0}, "base_radius_inches": 1.0, "radius": 1.0,
		"keywords": ["IMPERIAL KNIGHTS", "CHARACTER", "TITANIC"], "movement": 10,
		"objective_control": 5, "feel_no_pain": [], "melee_weapons": [], "ranged_weapons": [],
	}
	free_state.units[2] = {
		"id": 2, "definition_id": "40kdc:11e:adeptus-astartes:intercessor-squad", "owner": 2, "squad": 2,
		"wounds": 2, "max_wounds": 2, "on_battlefield": true, "position": Vector2(8, 0),
		"base": {"radius_inches": 1.0}, "base_radius_inches": 1.0, "radius": 1.0,
		"keywords": ["ADEPTUS ASTARTES", "INFANTRY"], "movement": 6,
		"objective_control": 2, "feel_no_pain": [], "melee_weapons": [], "ranged_weapons": [],
	}
	free_state.squads[1] = {"owner": 1, "starting_strength": 1, "attached": false, "name": "knight-errant", "keywords": ["IMPERIAL KNIGHTS", "CHARACTER", "TITANIC"]}
	free_state.squads[2] = {"owner": 2, "starting_strength": 1, "attached": false, "name": "intercessor-squad", "keywords": ["ADEPTUS ASTARTES", "INFANTRY"]}
	var free_rules_fnp := ImperialKnightsSecondary.feels_no_pain_for_unit(free_state, free_state.units[1])
	check(free_rules_fnp.size() == 1, "Freeblade Company helper returns one FNP 6+ entry: %s" % str(free_rules_fnp))
	var free_prevention: Variant = UnitPrevention.rules(free_state, 1)
	var free_sixes := 0
	if free_prevention is Array:
		for rule_value: Variant in free_prevention:
			if rule_value is Dictionary and int((rule_value as Dictionary).get("target", 0)) == 6 and str((rule_value as Dictionary).get("against", "")) == "any":
				free_sixes += 1
	check(free_sixes == 1, "Freeblade Company FNP 6+ appears exactly once in UnitPrevention.rules (got %d)" % free_sixes)

	# Non-authoritative descriptors remain inert without opt-in flag (synthetic
	# descriptor proves the pilot gate still works for future entries).
	var pilot_descriptor := {"id": "test-pilot-reroll", "source_id": "test-pilot-reroll", "trigger": "hit_reroll", "value": "ones", "status": "pilot"}
	var pilot_state := free_state.duplicate(true)
	var pilot_ctx := {}
	var pilot_fired := EffectsEngine.apply_to_combat(pilot_state, 1, 2, 1, false, pilot_ctx, {"keywords": {}}, [pilot_descriptor])
	check(not pilot_fired.any(func(row: Dictionary) -> bool: return str(row.get("id", "")) == "test-pilot-reroll") and str(pilot_ctx.get("hit_reroll", "none")) == "none", "pilot descriptor does not fire without declarative_effects_enabled")
	pilot_state["declarative_effects_enabled"] = true
	var enabled_ctx := {}
	var enabled_fired := EffectsEngine.apply_to_combat(pilot_state, 1, 2, 1, false, enabled_ctx, {"keywords": {}}, [pilot_descriptor])
	check(enabled_fired.any(func(row: Dictionary) -> bool: return str(row.get("id", "")) == "test-pilot-reroll") and str(enabled_ctx.get("hit_reroll", "none")) == "ones", "pilot descriptor fires with declarative_effects_enabled")

	# Renegade Raiders AP: legacy branch guarded, authoritative descriptor applies once.
	var csm := _combat_state()
	ChaosSpaceMarinesRules.enable(csm, {1: "renegade-raiders", 2: ""})
	csm.mission["objectives"] = [{"kind": "marker", "position": Vector2.ZERO}]
	_add_combat_unit(csm, 1, 1, 1, "40kdc:11e:chaos-space-marines:", "legionaries", ["HERETIC ASTARTES", "INFANTRY"], Vector2(1, 0))
	_add_combat_unit(csm, 2, 2, 2, "40kdc:11e:adeptus-astartes:", "intercessor-squad", ["ADEPTUS ASTARTES", "INFANTRY"], Vector2(1, 1))
	var csm_profile := {"ap": -1, "keywords": {}}
	ChaosSpaceMarinesRules.apply_weapon_bonuses(csm, 1, 1, 2, false, csm_profile)
	check(int(csm_profile["ap"]) == -1, "Renegade Raiders legacy AP branch is guarded after promotion")
	var csm_ctx := {}
	var csm_fired := EffectsEngine.apply_to_combat(csm, 1, 2, 1, false, csm_ctx, csm_profile)
	check(int(csm_profile["ap"]) == -2 and csm_fired.any(func(row: Dictionary) -> bool: return str(row.get("id", "")) == "renegade-raiders-ap"), "Renegade Raiders authoritative descriptor applies AP -1 once vs objective-range target")

	# Destroy the Daemonic: corrected detachment id and model-level eligibility.
	var agents := _combat_state()
	ImperialAgentsRules.enable(agents, {1: "ordo-malleus-daemon-hunters", 2: ""})
	_add_combat_unit(agents, 1, 1, 1, "40kdc:11e:imperial-agents:", "inquisitor", ["AGENTS OF THE IMPERIUM", "INQUISITOR", "CHARACTER"], Vector2.ZERO)
	_add_combat_unit(agents, 2, 2, 2, "40kdc:11e:chaos-daemons:", "bloodletters", ["DAEMON", "INFANTRY"], Vector2(2, 0))
	check(ImperialAgentsRules.hit_reroll(agents, 1, 1, 2, false) == "none" and ImperialAgentsRules.wound_reroll(agents, 1, 1, 2, false) == "none", "Destroy the Daemonic legacy re-roll branches are guarded after promotion")
	var agents_ctx := {}
	var agents_fired := EffectsEngine.apply_to_combat(agents, 1, 2, 1, false, agents_ctx, {"keywords": {}})
	check(str(agents_ctx.get("hit_reroll", "none")) == "ones" and str(agents_ctx.get("wound_reroll", "none")) == "ones", "Destroy the Daemonic authoritative descriptors re-roll Hit/Wound 1s once")
	check(agents_fired.any(func(row: Dictionary) -> bool: return str(row.get("id", "")) == "destroy-daemonic-hit-reroll") and agents_fired.any(func(row: Dictionary) -> bool: return str(row.get("id", "")) == "destroy-daemonic-wound-reroll"), "Destroy the Daemonic descriptors are attributed")

	# Crusher Stampede: authoritative Hit/Wound/OC descriptors with single-model strength gates.
	var nids := _combat_state()
	TyranidsRules.enable(nids, {1: "crusher-stampede", 2: ""})
	_add_combat_unit(nids, 1, 1, 1, "40kdc:11e:tyranids:", "carnifexes", ["TYRANIDS", "MONSTER"], Vector2.ZERO, 4, 10)
	_add_combat_unit(nids, 2, 2, 2, "40kdc:11e:adeptus-astartes:", "intercessor-squad", ["ADEPTUS ASTARTES", "INFANTRY"], Vector2(4, 0))
	check(TyranidsRules.hit_bonus(nids, 1, 1, 2, true) == 0 and TyranidsRules.attacker_wound_modifier(nids, 1, 1, 2, true) == 0, "Crusher Stampede legacy Hit/Wound branches are guarded after promotion")
	var nids_ctx := {}
	var nids_fired := EffectsEngine.apply_to_combat(nids, 1, 2, 1, true, nids_ctx, {"keywords": {}})
	check(int(nids_ctx.get("hit_modifier", 0)) == 1 and int(nids_ctx.get("wound_modifier", 0)) == 1, "Crusher Stampede authoritative descriptors apply +1 Hit and +1 Wound once")
	check(nids_fired.any(func(row: Dictionary) -> bool: return str(row.get("id", "")) == "crusher-hit") and nids_fired.any(func(row: Dictionary) -> bool: return str(row.get("id", "")) == "crusher-wound"), "Crusher Stampede combat descriptors are attributed")
	check(TyranidsRules.oc_bonus(nids, 1) == 0, "Crusher Stampede OC descriptor does not fire below starting strength")
	nids.units[1]["wounds"] = 10
	check(TyranidsRules.oc_bonus(nids, 1) == 2, "Crusher Stampede OC authoritative descriptor grants +2 OC at starting strength once")
	nids.squads[1]["battle_shocked"] = true
	check(TyranidsRules.oc_bonus(nids, 1) == 0, "Crusher Stampede OC descriptor is suppressed while Battle-shocked")

	# Ceramite Sentinels: authoritative Wound re-roll for Astartes within a terrain area.
	var marines := _combat_state()
	marines["combat_doctrines"] = {"detachments": {1: "ceramite-sentinels", 2: "none"}, "owners": [1]}
	marines.terrain = {"areas": [{"name": "Ruin", "category": "light", "bounds": Rect2(-4, -4, 8, 8), "features": []}]}
	_add_combat_unit(marines, 1, 1, 1, "40kdc:11e:adeptus-astartes:", "intercessor-squad", ["ADEPTUS ASTARTES", "INFANTRY"], Vector2.ZERO)
	_add_combat_unit(marines, 2, 2, 2, "40kdc:11e:tyranids:", "termagants", ["TYRANIDS", "INFANTRY"], Vector2(6, 0))
	var marine_ctx := {}
	var marine_fired := EffectsEngine.apply_to_combat(marines, 1, 2, 1, false, marine_ctx, {"keywords": {}})
	check(str(marine_ctx.get("wound_reroll", "none")) == "ones" and marine_fired.any(func(row: Dictionary) -> bool: return str(row.get("id", "")) == "ceramite-wound-reroll"), "Ceramite Sentinels authoritative descriptor re-rolls Wound 1s in terrain once")

	# Tyrannical Court: authoritative OC with allied-unit exclusion.
	var knights := _combat_state()
	LordsOfDread.enable(knights, {1: "lords-of-dread"})
	_add_combat_unit(knights, 1, 1, 1, "40kdc:11e:chaos-knights:", "knight-abominant", ["CHAOS KNIGHTS", "CHARACTER", "VEHICLE"], Vector2.ZERO)
	check(LordsOfDread.oc_bonus(knights, knights.units[1]) == 2, "Tyrannical Court authoritative descriptor grants +2 OC once")
	knights.units[1]["allied_unit"] = true
	check(LordsOfDread.oc_bonus(knights, knights.units[1]) == 0, "Tyrannical Court descriptor excludes allied units")

	# Retaliation Cadre Bonded Heroes: model-level T'au Battlesuit Strength/AP exact clauses.
	var tau := _combat_state()
	TauEmpireRules.enable(tau, {1: "retaliation-cadre", 2: ""})
	_add_combat_unit(tau, 1, 1, 1, "40kdc:11e:tau-empire:", "crisis-battlesuits", ["T’AU EMPIRE", "BATTLESUIT"], Vector2.ZERO)
	_add_combat_unit(tau, 2, 2, 2, "40kdc:11e:adeptus-astartes:", "intercessor-squad", ["ADEPTUS ASTARTES", "INFANTRY"], Vector2(7, 0))
	var tau_profile := {"strength": 4, "ap": 0, "damage": 1, "attacks": 2, "keywords": {}}
	TauEmpireRules.apply_weapon_bonuses(tau, 1, 1, 2, false, tau_profile)
	check(int(tau_profile["strength"]) == 4 and int(tau_profile["ap"]) == 0, "Bonded Heroes legacy branch is guarded after promotion")
	var tau_ctx := {}
	var tau_fired := EffectsEngine.apply_to_combat(tau, 1, 2, 1, false, tau_ctx, tau_profile)
	check(int(tau_profile["strength"]) == 5 and int(tau_profile["ap"]) == -1 and fired(tau_fired, "retaliation-strength") and fired(tau_fired, "retaliation-ap"), "Bonded Heroes authoritative descriptors grant +1 Strength and AP within 8\"")
	tau.units[2]["position"] = Vector2(11, 0)
	var tau_mid := {"strength": 4, "ap": 0, "damage": 1, "attacks": 2, "keywords": {}}
	var tau_mid_fired := EffectsEngine.apply_to_combat(tau, 1, 2, 1, false, {}, tau_mid)
	check(int(tau_mid["strength"]) == 5 and int(tau_mid["ap"]) == 0 and fired(tau_mid_fired, "retaliation-strength") and not fired(tau_mid_fired, "retaliation-ap"), "Bonded Heroes authoritative Strength extends to 12\" without AP beyond 8\"")

	# Brotherhood Strike Fury of Titan: Deep Strike arrival flag, not any reserve set-up.
	var fury := _combat_state()
	_add_combat_unit(fury, 1, 1, 1, "40kdc:11e:grey-knights:", "interceptor-squad", ["GREY KNIGHTS", "INFANTRY"], Vector2.ZERO)
	_add_combat_unit(fury, 2, 2, 2, "40kdc:11e:adeptus-astartes:", "intercessor-squad", ["ADEPTUS ASTARTES", "INFANTRY"], Vector2(6, 0))
	GreyKnightsRules.enable(fury, {1: "brotherhood-strike", 2: ""})
	fury.squads[1]["set_up_this_turn"] = true
	var no_ds_ctx := {}
	var no_ds_fired := EffectsEngine.apply_to_combat(fury, 1, 2, 1, false, no_ds_ctx, {"keywords": {}})
	check(str(no_ds_ctx.get("hit_reroll", "none")) == "none" and str(no_ds_ctx.get("wound_reroll", "none")) == "none" and no_ds_fired.is_empty(), "Fury of Titan ignores non-Deep-Strike set-up")
	fury.squads[1]["set_up_with_deep_strike"] = true
	var fury_ctx := {}
	var fury_fired := EffectsEngine.apply_to_combat(fury, 1, 2, 1, false, fury_ctx, {"keywords": {}})
	check(str(fury_ctx.get("hit_reroll", "none")) == "ones" and str(fury_ctx.get("wound_reroll", "none")) == "ones" and fired(fury_fired, "brotherhood-hit-reroll") and fired(fury_fired, "brotherhood-wound-reroll"), "Fury of Titan authoritative descriptors re-roll Hit and Wound 1s after Deep Strike")
	check(GreyKnightsRules.hit_reroll(fury, 1, 1, 2, false) == "none" and GreyKnightsRules.wound_reroll(fury, 1, 1, 2, false) == "none", "Fury of Titan legacy re-roll branches are guarded after promotion")

	# Warpbane Task Force Hallowed Ground: visible ranged/melee, Purifier or wholly Hallowed Ground.
	var hallowed := _combat_state()
	hallowed["deployment"] = {"zones": {1: Rect2(-30, -22, 18, 44), 2: Rect2(12, -22, 18, 44)}}
	_add_combat_unit(hallowed, 1, 1, 1, "40kdc:11e:grey-knights:", "interceptor-squad", ["GREY KNIGHTS", "INFANTRY"], Vector2(-20, 0))
	_add_combat_unit(hallowed, 2, 2, 2, "40kdc:11e:adeptus-astartes:", "intercessor-squad", ["ADEPTUS ASTARTES", "INFANTRY"], Vector2(0, 0))
	GreyKnightsRules.enable(hallowed, {1: "warpbane-task-force", 2: ""})
	var hallowed_ctx := {}
	var hallowed_fired := EffectsEngine.apply_to_combat(hallowed, 1, 2, 1, false, hallowed_ctx, {"keywords": {}})
	check(str(hallowed_ctx.get("hit_reroll", "none")) == "all" and fired(hallowed_fired, "warpbane-hit-reroll-full") and not fired(hallowed_fired, "warpbane-hit-reroll"), "Warpbane wholly within own deployment Hallowed Ground grants full Hit re-roll once")
	hallowed.units[1]["position"] = Vector2(0, 0)
	var hallowed_base_ctx := {}
	var hallowed_base_fired := EffectsEngine.apply_to_combat(hallowed, 1, 2, 1, false, hallowed_base_ctx, {"keywords": {}})
	check(str(hallowed_base_ctx.get("hit_reroll", "none")) == "ones" and fired(hallowed_base_fired, "warpbane-hit-reroll") and not fired(hallowed_base_fired, "warpbane-hit-reroll-full"), "Warpbane visible target outside Hallowed Ground grants Hit 1 re-roll once")
	var unhidden_ctx := {"target_visible": false}
	var unhidden_fired := EffectsEngine.apply_to_combat(hallowed, 1, 2, 1, false, unhidden_ctx, {"keywords": {}})
	check(str(unhidden_ctx.get("hit_reroll", "none")) == "none" and unhidden_fired.is_empty(), "Warpbane ranged attacks against non-visible targets do not re-roll")
	var hallowed_melee_ctx := {"target_visible": false}
	var hallowed_melee_fired := EffectsEngine.apply_to_combat(hallowed, 1, 2, 1, true, hallowed_melee_ctx, {"keywords": {}})
	check(str(hallowed_melee_ctx.get("hit_reroll", "none")) == "ones" and fired(hallowed_melee_fired, "warpbane-hit-reroll"), "Warpbane melee attacks re-roll Hit 1s regardless of visibility")
	hallowed.units[1]["definition_id"] = "40kdc:11e:grey-knights:purifier-squad"
	hallowed.units[1]["keywords"] = ["GREY KNIGHTS", "PURIFIER SQUAD", "INFANTRY"]
	var purifier_ctx := {}
	var purifier_fired := EffectsEngine.apply_to_combat(hallowed, 1, 2, 1, false, purifier_ctx, {"keywords": {}})
	check(str(purifier_ctx.get("hit_reroll", "none")) == "all" and fired(purifier_fired, "warpbane-hit-reroll-full"), "Warpbane Purifier Squad gains full Hit re-roll from Hallowed Ground")

	# Walking Fortress: Normal move flag only and Gravis ranged clause.
	var gravis := _combat_state()
	gravis["combat_doctrines"] = {"detachment": "gravis-linebreaker-force", "detachments": {1: "gravis-linebreaker-force"}, "owners": [1]}
	_add_combat_unit(gravis, 1, 1, 1, "40kdc:11e:adeptus-astartes:", "aggressor-squad", ["ADEPTUS ASTARTES", "INFANTRY", "GRAVIS"], Vector2.ZERO)
	_add_combat_unit(gravis, 2, 2, 2, "40kdc:11e:adeptus-astartes:", "intercessor-squad", ["ADEPTUS ASTARTES", "INFANTRY"], Vector2(6, 0))
	gravis.squads[1]["moved_distance"] = 4.0
	var not_normal_ctx := {}
	var not_normal_fired := EffectsEngine.apply_to_combat(gravis, 1, 2, 1, false, not_normal_ctx, {"keywords": {}})
	check(int(not_normal_ctx.get("hit_modifier", 0)) == 0 and not fired(not_normal_fired, "gravis-hit"), "Walking Fortress does not fire for Advance/Fall Back style movement")
	gravis.squads[1]["normal_moved_this_turn"] = true
	var gravis_ctx := {}
	var gravis_fired := EffectsEngine.apply_to_combat(gravis, 1, 2, 1, false, gravis_ctx, {"keywords": {}})
	check(int(gravis_ctx.get("hit_modifier", 0)) == 1 and fired(gravis_fired, "gravis-hit"), "Walking Fortress authoritative descriptor grants +1 ranged Hit after a Normal move")
	var gravis_melee_ctx := {}
	var gravis_melee_fired := EffectsEngine.apply_to_combat(gravis, 1, 2, 1, true, gravis_melee_ctx, {"keywords": {}})
	check(int(gravis_melee_ctx.get("hit_modifier", 0)) == 0 and not fired(gravis_melee_fired, "gravis-hit"), "Walking Fortress does not apply to melee attacks")

	# Power Matrix: baseline Hit 1s outside, full re-roll wholly within.
	var matrix := _combat_state()
	matrix["detachments"] = {1: "canoptek-court"}
	matrix["deployment"] = {"zones": {1: Rect2(-30, -22, 18, 44), 2: Rect2(12, -22, 18, 44)}}
	_add_combat_unit(matrix, 1, 1, 1, "40kdc:11e:necrons:", "canoptek-wraiths", ["NECRONS", "CANOPTEK"], Vector2(-20, 0))
	_add_combat_unit(matrix, 2, 2, 2, "40kdc:11e:adeptus-astartes:", "intercessor-squad", ["ADEPTUS ASTARTES", "INFANTRY"], Vector2(0, 0))
	var matrix_full_ctx := {}
	var matrix_full_fired := EffectsEngine.apply_to_combat(matrix, 1, 2, 1, false, matrix_full_ctx, {"keywords": {}})
	check(str(matrix_full_ctx.get("hit_reroll", "none")) == "all" and fired(matrix_full_fired, "canoptek-hit-reroll-full") and not fired(matrix_full_fired, "canoptek-hit-reroll"), "Power Matrix wholly within own deployment grants full Hit re-roll once")
	matrix.units[1]["position"] = Vector2(0, 0)
	var matrix_base_ctx := {}
	var matrix_base_fired := EffectsEngine.apply_to_combat(matrix, 1, 2, 1, false, matrix_base_ctx, {"keywords": {}})
	check(str(matrix_base_ctx.get("hit_reroll", "none")) == "ones" and fired(matrix_base_fired, "canoptek-hit-reroll") and not fired(matrix_base_fired, "canoptek-hit-reroll-full"), "Power Matrix outside active areas grants Hit 1 re-roll once")

	# Loci of Power: Legionnaire Character excluding Monster.
	var loci := _combat_state()
	ChaosDaemonsRules.enable(loci, {1: "lords-of-the-warp", 2: ""})
	_add_combat_unit(loci, 1, 1, 1, "40kdc:11e:chaos-daemons:", "changecaster", ["LEGIONES DAEMONICA", "CHARACTER", "INFANTRY"], Vector2.ZERO)
	_add_combat_unit(loci, 2, 2, 1, "40kdc:11e:chaos-daemons:", "lord-of-change", ["LEGIONES DAEMONICA", "CHARACTER", "MONSTER"], Vector2(2, 0))
	_add_combat_unit(loci, 3, 3, 1, "40kdc:11e:chaos-daemons:", "bloodletters", ["LEGIONES DAEMONICA", "INFANTRY"], Vector2(4, 0))
	check(ChaosDaemonsRules.oc_bonus(loci, 1) == 1, "Loci of Power authoritative descriptor grants +1 OC to a non-Monster Legionnaire Character")
	check(ChaosDaemonsRules.oc_bonus(loci, 2) == 0 and ChaosDaemonsRules.oc_bonus(loci, 3) == 0, "Loci of Power excludes MONSTER and non-Character models")

	# Wreckas: Shooting-phase objective range for the three named datasheets.
	var wreckas := _combat_state()
	wreckas["detachments"] = {1: "wreckas"}
	_add_combat_unit(wreckas, 1, 1, 1, "40kdc:11e:orks:", "flash-gitz", ["ORKS", "INFANTRY"], Vector2.ZERO)
	_add_combat_unit(wreckas, 2, 2, 2, "40kdc:11e:adeptus-astartes:", "intercessor-squad", ["ADEPTUS ASTARTES", "INFANTRY"], Vector2(10, 0))
	wreckas.mission["objectives"] = [{"kind": "circle", "position": Vector2.ZERO, "zone": "nml", "radius": 3.0}]
	wreckas.phase = "shooting"
	var wreckas_ctx := {}
	var wreckas_fired := EffectsEngine.apply_to_combat(wreckas, 1, 2, 1, false, wreckas_ctx, {"keywords": {}})
	check(str(wreckas_ctx.get("hit_reroll", "none")) == "ones" and fired(wreckas_fired, "wreckas-hit-reroll"), "Wreckin' and Lootin' authoritative descriptor re-rolls Hit 1s when the unit is in objective range during Shooting")
	wreckas.phase = "fight"
	var wreckas_wrong_phase := {}
	var wreckas_wrong_phase_fired := EffectsEngine.apply_to_combat(wreckas, 1, 2, 1, false, wreckas_wrong_phase, {"keywords": {}})
	check(str(wreckas_wrong_phase.get("hit_reroll", "none")) == "none" and not fired(wreckas_wrong_phase_fired, "wreckas-hit-reroll"), "Wreckin' and Lootin' does not fire outside the Shooting phase")
	wreckas.phase = "shooting"
	wreckas.units[1]["position"] = Vector2(20, 0)
	wreckas.units[2]["position"] = Vector2(25, 0)
	var wreckas_far_ctx := {}
	var wreckas_far_fired := EffectsEngine.apply_to_combat(wreckas, 1, 2, 1, false, wreckas_far_ctx, {"keywords": {}})
	check(str(wreckas_far_ctx.get("hit_reroll", "none")) == "none" and not fired(wreckas_far_fired, "wreckas-hit-reroll"), "Wreckin' and Lootin' does not fire when neither unit is in objective range")

	# Flow of Magic: Psychic Attack switch between Wound re-roll 1s and +1 Wound.
	var flow := _combat_state()
	ThousandSonsRules.enable(flow, {1: "hexwarp-thrallband", 2: ""})
	_add_combat_unit(flow, 1, 1, 1, "40kdc:11e:thousand-sons:", "thousand-sons-sorcerer", ["THOUSAND SONS", "PSYKER", "INFANTRY"], Vector2(5, 5))
	_add_combat_unit(flow, 2, 2, 1, "40kdc:11e:thousand-sons:", "thousand-sons-sorcerer", ["THOUSAND SONS", "PSYKER", "INFANTRY"], Vector2(30, 5))
	_add_combat_unit(flow, 3, 3, 2, "40kdc:11e:adeptus-astartes:", "intercessor-squad", ["ADEPTUS ASTARTES", "INFANTRY"], Vector2(30, 10))
	var psychic_profile := {"strength": 4, "ap": -1, "damage": 1, "keywords": {"psychic": true}}
	var flow_in_ctx := {}
	var flow_in_fired := EffectsEngine.apply_to_combat(flow, 1, 3, 1, false, flow_in_ctx, psychic_profile)
	check(int(flow_in_ctx.get("wound_modifier", 0)) == 1 and str(flow_in_ctx.get("wound_reroll", "none")) == "none" and fired(flow_in_fired, "flow-wound-bonus") and not fired(flow_in_fired, "flow-wound-reroll"), "Flow of Magic grants +1 Wound instead of re-roll 1s within Flow of Magic")
	var flow_out_ctx := {}
	var flow_out_fired := EffectsEngine.apply_to_combat(flow, 2, 3, 2, false, flow_out_ctx, psychic_profile)
	check(int(flow_out_ctx.get("wound_modifier", 0)) == 0 and str(flow_out_ctx.get("wound_reroll", "none")) == "ones" and fired(flow_out_fired, "flow-wound-reroll") and not fired(flow_out_fired, "flow-wound-bonus"), "Flow of Magic re-rolls Wound 1s for Psychic Attacks outside Flow of Magic")
	var mundane_profile := {"strength": 4, "ap": -1, "damage": 1, "keywords": {}}
	var flow_mundane_ctx := {}
	var flow_mundane_fired := EffectsEngine.apply_to_combat(flow, 1, 3, 1, false, flow_mundane_ctx, mundane_profile)
	check(int(flow_mundane_ctx.get("wound_modifier", 0)) == 0 and str(flow_mundane_ctx.get("wound_reroll", "none")) == "none" and flow_mundane_fired.is_empty(), "Flow of Magic does not affect non-Psychic Attacks")
	check(ThousandSonsRules.wound_reroll(flow, 2, 2, 3, false) == "none" and ThousandSonsRules.attacker_wound_modifier(flow, 1, 1, 3, false) == 0, "Flow of Magic legacy branches are guarded after promotion")

	# Defend at All Costs: named Aeldari models and attacker-or-target objective range.
	var defend := _combat_state()
	AeldariRules.enable(defend, {1: "guardian-battlehost", 2: ""})
	_add_combat_unit(defend, 1, 1, 1, "40kdc:11e:aeldari:", "guardian-defenders", ["AELDARI", "GUARDIANS", "INFANTRY"], Vector2.ZERO)
	_add_combat_unit(defend, 2, 2, 2, "40kdc:11e:adeptus-astartes:", "intercessor-squad", ["ADEPTUS ASTARTES", "INFANTRY"], Vector2(10, 0))
	defend.mission["objectives"] = [{"kind": "marker", "position": Vector2.ZERO}]
	var defend_ctx := {}
	var defend_fired := EffectsEngine.apply_to_combat(defend, 1, 2, 1, false, defend_ctx, {"keywords": {}})
	check(int(defend_ctx.get("hit_modifier", 0)) == 1 and fired(defend_fired, "defend-hit"), "Defend at All Costs authoritative descriptor adds +1 Hit when the attacking unit is in objective range")
	defend.units[1]["position"] = Vector2(20, 0)
	defend.units[2]["position"] = Vector2.ZERO
	var defend_target_ctx := {}
	var defend_target_fired := EffectsEngine.apply_to_combat(defend, 1, 2, 1, false, defend_target_ctx, {"keywords": {}})
	check(int(defend_target_ctx.get("hit_modifier", 0)) == 1 and fired(defend_target_fired, "defend-hit"), "Defend at All Costs authoritative descriptor adds +1 Hit when the target unit is in objective range")
	defend.units[2]["position"] = Vector2(25, 0)
	var defend_far_ctx := {}
	var defend_far_fired := EffectsEngine.apply_to_combat(defend, 1, 2, 1, false, defend_far_ctx, {"keywords": {}})
	check(int(defend_far_ctx.get("hit_modifier", 0)) == 0 and not fired(defend_far_fired, "defend-hit"), "Defend at All Costs does not fire when neither unit is in objective range")
	defend.units[1]["definition_id"] = "40kdc:11e:aeldari:windriders"
	defend.units[1]["keywords"] = ["AELDARI", "MOUNTED"]
	defend.units[2]["position"] = Vector2.ZERO
	var defend_wrong_ctx := {}
	var defend_wrong_fired := EffectsEngine.apply_to_combat(defend, 1, 2, 1, false, defend_wrong_ctx, {"keywords": {}})
	check(int(defend_wrong_ctx.get("hit_modifier", 0)) == 0 and not fired(defend_wrong_fired, "defend-hit"), "Defend at All Costs excludes models outside the named datasheets")

	# Mechanised Murder: Emperor's Children model that is a Transport or disembarked this turn.
	var mechanised := _combat_state()
	_add_combat_unit(mechanised, 1, 1, 1, "40kdc:11e:emperors-children:", "chaos-rhino", ["EMPEROR'S CHILDREN", "TRANSPORT", "VEHICLE"], Vector2.ZERO)
	_add_combat_unit(mechanised, 2, 2, 2, "40kdc:11e:adeptus-astartes:", "intercessor-squad", ["ADEPTUS ASTARTES", "INFANTRY"], Vector2(6, 0))
	EmperorsChildrenRules.enable(mechanised, {1: "rapid-evisceration", 2: ""})
	var mech_ctx := {}
	var mech_fired := EffectsEngine.apply_to_combat(mechanised, 1, 2, 1, false, mech_ctx, {"keywords": {}})
	check(str(mech_ctx.get("hit_reroll", "none")) == "ones" and str(mech_ctx.get("wound_reroll", "none")) == "ones" and fired(mech_fired, "mechanised-hit-reroll") and fired(mech_fired, "mechanised-wound-reroll"), "Mechanised Murder authoritative descriptors re-roll Hit/Wound 1s for Transport models")
	var mech_infantry := _combat_state()
	_add_combat_unit(mech_infantry, 1, 1, 1, "40kdc:11e:emperors-children:", "noise-marines", ["EMPEROR'S CHILDREN", "INFANTRY"], Vector2.ZERO)
	_add_combat_unit(mech_infantry, 2, 2, 2, "40kdc:11e:adeptus-astartes:", "intercessor-squad", ["ADEPTUS ASTARTES", "INFANTRY"], Vector2(6, 0))
	EmperorsChildrenRules.enable(mech_infantry, {1: "rapid-evisceration", 2: ""})
	mech_infantry.squads[1]["disembarked_this_turn"] = true
	var mech_disembark_ctx := {}
	var mech_disembark_fired := EffectsEngine.apply_to_combat(mech_infantry, 1, 2, 1, false, mech_disembark_ctx, {"keywords": {}})
	check(str(mech_disembark_ctx.get("hit_reroll", "none")) == "ones" and str(mech_disembark_ctx.get("wound_reroll", "none")) == "ones" and fired(mech_disembark_fired, "mechanised-hit-reroll") and fired(mech_disembark_fired, "mechanised-wound-reroll"), "Mechanised Murder authoritative descriptors apply to units disembarked this turn")
	mech_infantry.squads[1]["disembarked_this_turn"] = false
	var mech_none_ctx := {}
	var mech_none_fired := EffectsEngine.apply_to_combat(mech_infantry, 1, 2, 1, false, mech_none_ctx, {"keywords": {}})
	check(str(mech_none_ctx.get("hit_reroll", "none")) == "none" and str(mech_none_ctx.get("wound_reroll", "none")) == "none" and not fired(mech_none_fired, "mechanised-hit-reroll"), "Mechanised Murder does not fire for non-Transport units that did not disembark")

	# Murdertalon Raiders Prey on the Weak: exact keyword conjunction and at-or-below half-strength.
	var prey := _combat_state()
	_add_combat_unit(prey, 1, 1, 1, "40kdc:11e:chaos-space-marines:", "raptors", ["HERETIC ASTARTES", "INFANTRY", "FLY"], Vector2.ZERO)
	_add_combat_unit(prey, 2, 2, 2, "40kdc:11e:adeptus-astartes:", "intercessor-squad", ["ADEPTUS ASTARTES", "INFANTRY"], Vector2(6, 0))
	ChaosSpaceMarinesRules.enable(prey, {1: "murdertalon-raiders", 2: ""})
	prey.squads[2]["battle_shocked"] = true
	var prey_shocked_ctx := {}
	var prey_shocked_fired := EffectsEngine.apply_to_combat(prey, 1, 2, 1, false, prey_shocked_ctx, {"keywords": {}})
	check(str(prey_shocked_ctx.get("hit_reroll", "none")) == "ones" and fired(prey_shocked_fired, "murdertalon-hit-battleshocked") and not fired(prey_shocked_fired, "murdertalon-hit-belowhalf"), "Prey on the Weak authoritative descriptor re-rolls Hit 1s against Battle-shocked targets once")
	prey.squads[2]["battle_shocked"] = false
	prey.squads[2]["starting_strength"] = 2
	var prey_half_ctx := {}
	var prey_half_fired := EffectsEngine.apply_to_combat(prey, 1, 2, 1, false, prey_half_ctx, {"keywords": {}})
	check(str(prey_half_ctx.get("hit_reroll", "none")) == "ones" and fired(prey_half_fired, "murdertalon-hit-belowhalf") and not fired(prey_half_fired, "murdertalon-hit-battleshocked"), "Prey on the Weak authoritative descriptor re-rolls Hit 1s at or below half-strength once")
	_add_combat_unit(prey, 3, 2, 2, "40kdc:11e:adeptus-astartes:", "intercessor-squad", ["ADEPTUS ASTARTES", "INFANTRY"], Vector2(7, 0))
	prey.squads[2]["starting_strength"] = 2
	var prey_full_ctx := {}
	var prey_full_fired := EffectsEngine.apply_to_combat(prey, 1, 2, 1, false, prey_full_ctx, {"keywords": {}})
	check(str(prey_full_ctx.get("hit_reroll", "none")) == "none" and not fired(prey_full_fired, "murdertalon-hit-belowhalf"), "Prey on the Weak does not fire above half-strength")
	prey.squads[2]["battle_shocked"] = true
	prey.units[1]["keywords"] = ["HERETIC ASTARTES", "INFANTRY"]
	var prey_conjunction_ctx := {}
	var prey_conjunction_fired := EffectsEngine.apply_to_combat(prey, 1, 2, 1, false, prey_conjunction_ctx, {"keywords": {}})
	check(str(prey_conjunction_ctx.get("hit_reroll", "none")) == "none" and not fired(prey_conjunction_fired, "murdertalon-hit-battleshocked"), "Prey on the Weak requires HERETIC ASTARTES INFANTRY FLY conjunction")

	print("Declarative parity checks: %d failures" % failures)
	quit(0 if failures == 0 else 1)
