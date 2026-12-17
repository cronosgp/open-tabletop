extends SceneTree
const EffectsEngine = preload("res://scripts/edition_11/effect_descriptor_engine.gd")
const Registry = preload("res://scripts/edition_11/rule_trigger_registry.gd")
const Combat = preload("res://scripts/edition_11/combat_scenario.gd")
const AttackPlan = preload("res://scripts/edition_11/attack_plan.gd")
const ModifierPipeline = preload("res://scripts/edition_11/modifier_pipeline.gd")
const PreparedTraining = preload("res://scripts/edition_11/prepared_training.gd")
const Fixture = preload("res://tests/all_units_fixture.gd")
var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _initialize() -> void:
	EffectsEngine.clear_cache()
	var descriptors := EffectsEngine.load_descriptors(true)
	check(descriptors.size() >= 42, "verified catalog has at least 42 effects, got %d" % descriptors.size())
	var errors := EffectsEngine.validate_all(descriptors)
	check(errors.is_empty(), "all descriptors schema-valid: %s" % str(errors))
	var coverage := EffectsEngine.trigger_coverage(descriptors)
	var coverage_ok := int(coverage.get("total", 0)) == descriptors.size() and (coverage.get("factions", []) as Array).size() >= 19
	for trigger_name: String in ["hit_modifier", "wound_modifier", "ap_modifier", "grant_keyword", "hit_reroll", "wound_reroll", "move_bonus", "oc_bonus", "fnp_grant"]:
		if int(coverage.get(trigger_name, 0)) < 1: coverage_ok = false
	for trigger_name: String in EffectsEngine.ALLOWED_TRIGGERS:
		if not coverage.has(trigger_name): coverage_ok = false
	check(coverage_ok, "trigger_coverage covers legacy trigger families and schema v2 triggers across >=19 factions: %s" % str(coverage))

	var by_id := func(wanted: String) -> Dictionary:
		for entry: Variant in descriptors:
			if entry is Dictionary and str(entry.get("id", "")) == wanted:
				return entry
		return {}

	# Attacker-strength condition matching (Hallowed Martyrs, verified 000008468)
	var martyrs: Dictionary = by_id.call("martyrs-hit")
	check(not martyrs.is_empty(), "martyrs-hit descriptor present")
	var below_starting_ctx := {"melee": false, "detachment_id": "hallowed-martyrs", "attacker_keywords": ["ADEPTA SORORITAS"], "target_keywords": [], "attacker_below_starting_strength": true, "attacker_below_half_strength": false}
	var outcome := EffectsEngine.evaluate(martyrs, below_starting_ctx)
	check(bool(outcome["applies"]) and int(outcome["value"]) == 1, "below-starting-strength descriptor fires +1 Hit")
	var at_starting := below_starting_ctx.duplicate()
	at_starting["attacker_below_starting_strength"] = false
	check(not bool(EffectsEngine.evaluate(martyrs, at_starting)["applies"]), "at-starting-strength descriptor does not fire")
	var wrong_detachment := below_starting_ctx.duplicate()
	wrong_detachment["detachment_id"] = "other"
	check(not bool(EffectsEngine.evaluate(martyrs, wrong_detachment)["applies"]), "wrong detachment does not fire")

	# Keyword conditions: any-of attacker/target keywords (Ambush Predators)
	var ambush: Dictionary = by_id.call("ambush-hit-reroll")
	var character_ctx := {"melee": true, "attacker_keywords": ["LICTOR"], "target_keywords": ["CHARACTER"], "detachment_id": "ambush-predators"}
	check(bool(EffectsEngine.evaluate(ambush, character_ctx)["applies"]), "LICTOR vs CHARACTER matches ambush reroll")
	var infantry_ctx := {"melee": true, "attacker_keywords": ["LICTOR"], "target_keywords": ["INFANTRY"], "detachment_id": "ambush-predators"}
	check(not bool(EffectsEngine.evaluate(ambush, infantry_ctx)["applies"]), "INFANTRY target does not match ambush reroll")

	# Range + ranged-only conditions (Farseekers Eye of the Hunt)
	var farseekers: Dictionary = by_id.call("farseekers-hit")
	var close_ctx := {"melee": false, "detachment_id": "farseekers", "attacker_keywords": ["HERNKYN"], "target_keywords": [], "distance_inches": 9.0}
	check(bool(EffectsEngine.evaluate(farseekers, close_ctx)["applies"]), "ranged within 12in fires")
	var far_ctx := close_ctx.duplicate()
	far_ctx["distance_inches"] = 20.0
	check(not bool(EffectsEngine.evaluate(farseekers, far_ctx)["applies"]), "beyond 12in does not fire")
	var melee_ctx := close_ctx.duplicate()
	melee_ctx["melee"] = true
	check(not bool(EffectsEngine.evaluate(farseekers, melee_ctx)["applies"]), "melee does not fire ranged-only descriptor")

	# int_total aggregates firing descriptors only
	check(EffectsEngine.int_total("hit_modifier", below_starting_ctx, descriptors) >= 1, "int_total includes below-starting hit bonus")

	# Schema v2: status API, indexed lookup parity, conditions, triggers and entries.
	var source_ids := EffectsEngine.active_source_ids()
	check(EffectsEngine.is_authoritative("freeblade-fnp") and EffectsEngine.is_authoritative("000010754"), "authoritative lookup accepts descriptor id and source id")
	check(EffectsEngine.is_authoritative("techpriest-fnp") and EffectsEngine.is_authoritative("cyberpsalm-move") and EffectsEngine.is_authoritative("cyberpsalm-oc"), "Wave 1 authoritative descriptors exposed")
	check(EffectsEngine.is_authoritative("martyrs-hit"), "Wave 1/2 exact descriptor is authoritative")
	check(EffectsEngine.is_authoritative("gravis-hit") and EffectsEngine.is_authoritative("warpbane-hit-reroll-full") and EffectsEngine.is_authoritative("mechanised-wound-reroll"), "Wave 3 exact descriptors are authoritative")
	check(int(coverage.get("pilot", -1)) == 0 and int(coverage.get("authoritative", 0)) == descriptors.size(), "all catalog descriptors are authoritative exact clauses")
	check(not source_ids.is_empty(), "active_source_ids returns authoritative ids")
	var indexed := EffectsEngine.collect("hit_modifier", below_starting_ctx)
	var linear := EffectsEngine.collect("hit_modifier", below_starting_ctx, descriptors)
	check(indexed.size() == linear.size(), "indexed collect matches linear scan for hit_modifier")
	var ctx_with_det := {"detachment_id": "subterranean-assault", "attacker_keywords": [], "target_keywords": [], "weapon_keywords": ["bolt-rifle"], "weapon_range_profile": "ranged", "datasheet_slug": "intercessor-squad"}
	var dt_descriptor := {"id": "test-dt", "source_id": "test-dt", "trigger": "strength_modifier", "value": 1, "status": "authoritative", "conditions": {"datasheet_slug": "intercessor-squad", "weapon_keywords": ["bolt-rifle"], "weapon_range_profile": "ranged"}}
	check(bool(EffectsEngine.evaluate(dt_descriptor, ctx_with_det)["applies"]), "schema v2 datasheet_slug + weapon_keywords + weapon_range_profile conditions match")
	var wrong_profile := ctx_with_det.duplicate()
	wrong_profile["weapon_range_profile"] = "melee"
	check(not bool(EffectsEngine.evaluate(dt_descriptor, wrong_profile)["applies"]), "weapon_range_profile condition rejects wrong profile")
	var wrong_ds := ctx_with_det.duplicate()
	wrong_ds["datasheet_slug"] = "hellblaster-squad"
	check(not bool(EffectsEngine.evaluate(dt_descriptor, wrong_ds)["applies"]), "datasheet_slug condition rejects wrong datasheet")
	var set_descriptor := {"id": "test-set", "source_id": "test-set", "trigger": "hit_modifier", "value": 1, "layer": "set", "status": "authoritative"}
	var set_eval := EffectsEngine.evaluate(set_descriptor, {})
	check(set_eval["entries"].size() == 1 and int(set_eval["entries"][0]["layer"]) == ModifierPipeline.LAYER_SET, "descriptor layer emits LAYER_SET ModifierPipeline entry")
	var parity_descriptor := {
		"id": "test-parity-conditions", "source_id": "test-parity-conditions",
		"trigger": "hit_modifier", "value": 1, "status": "pilot",
		"conditions": {
			"attacker_keywords_all": ["TYRANIDS", "MONSTER"],
			"attacker_model_tags_any": ["LICTOR", "inquisitor"],
			"attacker_not_allied": true,
			"target_within_squad_distance_inches": 9,
			"active_dread_ability": "doom",
		},
	}
	var parity_ctx := {
		"melee": false,
		"attacker_keywords": ["TYRANIDS", "MONSTER"],
		"attacker_model_keywords": ["OTHER"],
		"attacker_model_slugs": ["inquisitor"],
		"attacker_allied_unit": false,
		"squad_distance_inches": 8.5,
		"active_dread_abilities": ["DEATHLY-TERROR", "DOOM"],
	}
	check(bool(EffectsEngine.evaluate(parity_descriptor, parity_ctx)["applies"]), "exact-parity tag/all-keyword/allied/distance/dread conditions match once")
	var missing_monster := parity_ctx.duplicate(true)
	missing_monster["attacker_keywords"] = ["TYRANIDS"]
	check(not bool(EffectsEngine.evaluate(parity_descriptor, missing_monster)["applies"]), "attacker_keywords_all requires every listed keyword")
	var allied_ctx := parity_ctx.duplicate(true)
	allied_ctx["attacker_allied_unit"] = true
	check(not bool(EffectsEngine.evaluate(parity_descriptor, allied_ctx)["applies"]), "attacker_not_allied excludes allied units")
	var far_squad_ctx := parity_ctx.duplicate(true)
	far_squad_ctx["squad_distance_inches"] = 9.5
	check(not bool(EffectsEngine.evaluate(parity_descriptor, far_squad_ctx)["applies"]), "target_within_squad_distance_inches enforces the range gate")
	var no_doom_ctx := parity_ctx.duplicate(true)
	no_doom_ctx["active_dread_abilities"] = ["DEATHLY-TERROR"]
	check(not bool(EffectsEngine.evaluate(parity_descriptor, no_doom_ctx)["applies"]), "active_dread_ability requires the selected Dread ability")

	# grant_keyword sustained-hits lands as an int count, not a bool
	var sustain_state := {
		"squads": {1: {"owner": 1, "detachment_id": "war-horde", "keywords": ["ORKS"], "starting_strength": 5, "moved_distance": 0.0}, 2: {"owner": 2, "detachment_id": "", "keywords": [], "starting_strength": 5}},
		"units": {1: {"squad": 1, "wounds": 1, "position": Vector2.ZERO}, 2: {"squad": 2, "wounds": 1, "position": Vector2(2, 0)}},
		"mission": {}, "terrain": {"areas": []},
	}
	sustain_state["declarative_effects_enabled"] = true
	var sustain_profile := {"keywords": {}}
	var sustain_context := {}
	EffectsEngine.apply_to_combat(sustain_state, 1, 2, 1, true, sustain_context, sustain_profile)
	check(int((sustain_profile.get("keywords", {}) as Dictionary).get("sustained-hits", 0)) == 1, "Sustained Hits grant lands as int 1: %s" % str(sustain_profile.get("keywords", {})))

	# Passive families (move/oc/fnp) attribute through apply_to_combat, and
	# authoritative freeblade FNP runs without the pilot opt-in flag.
	var fnp_state := sustain_state.duplicate(true)
	(fnp_state["squads"][1] as Dictionary)["detachment_id"] = "freeblade-company"
	var fnp_context := {}
	var fnp_profile := {"keywords": {}}
	var fnp_fired := EffectsEngine.apply_to_combat(fnp_state, 1, 2, 1, true, fnp_context, fnp_profile)
	check(fnp_fired.any(func(row: Dictionary) -> bool: return str(row.get("trigger", "")) == "fnp_grant"), "fnp_grant descriptor attributes in combat breakdown collection")
	check(fnp_fired.any(func(row: Dictionary) -> bool: return str(row.get("id", "")) == "freeblade-fnp" and str(row.get("status", "")) == "authoritative"), "authoritative FNP descriptor runs without opt-in flag")

	# New trigger application through apply_to_combat (custom descriptor pool).
	var trigger_descriptors: Array = [
		{"id": "t-str", "source_id": "t-str", "trigger": "strength_modifier", "value": 2, "status": "pilot", "layer": "add"},
		{"id": "t-atk", "source_id": "t-atk", "trigger": "attacks_modifier", "value": 1, "status": "pilot"},
		{"id": "t-dmg", "source_id": "t-dmg", "trigger": "damage_modifier", "value": 1, "status": "pilot"},
		{"id": "t-crit", "source_id": "t-crit", "trigger": "critical_hit_threshold", "value": 5, "status": "pilot"},
		{"id": "t-defhit", "source_id": "t-defhit", "trigger": "defender_hit_modifier", "value": -1, "status": "pilot"},
		{"id": "t-defwound", "source_id": "t-defwound", "trigger": "defender_wound_modifier", "value": -1, "status": "pilot"},
		{"id": "t-defap", "source_id": "t-defap", "trigger": "defender_ap_modifier", "value": 1, "status": "pilot"},
	]
	var trigger_ctx := {"weapon_keywords": ["bolt-rifle"], "weapon_range_profile": "ranged"}
	var trigger_profile := {"strength": 4, "attacks": 1, "damage": 1, "keywords": {}}
	EffectsEngine.apply_to_combat(sustain_state, 1, 2, 1, false, trigger_ctx, trigger_profile, trigger_descriptors)
	check(int(trigger_profile["strength"]) == 6, "strength_modifier applies to profile strength: %s" % str(trigger_profile))
	check(int(trigger_ctx.get("attacks_modifier", 0)) == 1, "attacks_modifier accumulates in context")
	check(int(trigger_profile["damage"]) == 2, "damage_modifier applies to integer damage")
	check(int(trigger_ctx.get("critical_hit_threshold", 0)) == 5, "critical_hit_threshold sets context threshold")
	check(int(trigger_ctx.get("defender_hit_modifier", 0)) == -1 and int(trigger_ctx.get("defender_wound_modifier", 0)) == -1 and int(trigger_ctx.get("defender_ap_modifier", 0)) == 1, "defender-side trigger modifiers accumulate in context")

	# Registry registration is idempotent and routes int modifiers
	Registry.clear_all()
	EffectsEngine.register_all()
	EffectsEngine.register_all()
	var ids := Registry.registered_ids("hit_modifier")
	check(ids.size() == 1 and str(ids[0]) == "declarative:hit_modifier", "registry has one declarative hit_modifier handler: %s" % str(ids))

	# AttackPlan opt-in parity: authoritative descriptors run without the flag;
	# pilot descriptors stay inert until the flag is set.
	var state := PreparedTraining.initial_state({
		"manual_allocation": false, "unit_abilities": true,
		"combat_doctrines": true, "core_stratagems": true,
	}, Fixture.current_marine_selections(), true)
	check(str(state.get("error", "")).is_empty(), "current-reference training state created: %s" % str(state.get("error", "")))
	for id: int in state.units:
		if id not in [100, 200]:
			state.units[id].wounds = 0
	state.units[100].position = Vector2(-12, -8)
	state.units[200].position = Vector2(-2, -8)
	state.phase = "shooting"
	state.squads[1]["detachment_id"] = "brotherhood-strike"
	state.squads[1]["set_up_this_turn"] = true
	state.squads[1]["set_up_with_deep_strike"] = true
	state.squads[1]["moved_distance"] = 0.0
	var plain := AttackPlan.preview_breakdown(state, 1, 2, "", false, true)
	check(str(plain.get("error", "missing")).is_empty(), "plain preview ok")
	state["declarative_effects_enabled"] = true
	var opted := AttackPlan.preview_breakdown(state, 1, 2, "", false, true)
	check(str(opted.get("error", "missing")).is_empty(), "opt-in preview ok: %s" % str(opted.get("error", "")))
	if str(plain.get("error", "missing")).is_empty() and str(opted.get("error", "missing")).is_empty():
		var plain_declarative: Array = plain["modifier_breakdown"].get("declarative_effects", [])
		check(plain_declarative.any(func(row: Dictionary) -> bool: return str(row.get("id", "")) == "brotherhood-hit-reroll"), "authoritative descriptors run without opt-in flag")
		var opted_declarative: Array = opted["modifier_breakdown"].get("declarative_effects", [])
		var brotherhood_hits := plain_declarative.filter(func(row: Dictionary) -> bool: return str(row.get("id", "")) == "brotherhood-hit-reroll").size()
		check(opted_declarative.size() == plain_declarative.size() and brotherhood_hits == 1, "opt-in flag does not double-apply authoritative descriptors")
		check(str(plain["modifier_breakdown"]["rerolls"].get("hit_reroll", "none")) == "ones" and str(plain["modifier_breakdown"]["rerolls"].get("wound_reroll", "none")) == "ones", "Fury of Titan authoritative re-rolls appear once in breakdown: %s" % str(plain["modifier_breakdown"].get("rerolls", {})))
		check(int(opted["modifier_breakdown"]["hit"]["final"]) == clampi(int(opted["context"].get("hit_modifier", 0)), -1, 1), "opt-in breakdown hit mirrors context")

	print("Declarative effects checks: %d failures" % failures)
	quit(0 if failures == 0 else 1)
