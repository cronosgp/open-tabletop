extends SceneTree
const EffectsEngine = preload("res://scripts/edition_11/effect_descriptor_engine.gd")
const Registry = preload("res://scripts/edition_11/rule_trigger_registry.gd")
const Combat = preload("res://scripts/edition_11/combat_scenario.gd")
const AttackPlan = preload("res://scripts/edition_11/attack_plan.gd")
var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _initialize() -> void:
	EffectsEngine.clear_cache()
	var descriptors := EffectsEngine.load_descriptors(true)
	check(descriptors.size() >= 15, "pilot catalog has at least 15 effects, got %d" % descriptors.size())
	var errors := EffectsEngine.validate_all(descriptors)
	check(errors.is_empty(), "all descriptors schema-valid: %s" % str(errors))

	# Melee charged condition matching
	var gladius: Dictionary = {}
	for entry: Variant in descriptors:
		if entry is Dictionary and str(entry.get("id", "")) == "gladius-charge-hit":
			gladius = entry
	check(not gladius.is_empty(), "gladius descriptor present")
	var charged_ctx := {"melee": true, "charged_this_turn": true, "detachment_id": "gladius", "attacker_keywords": [], "target_keywords": [], "distance_inches": 1.0, "target_on_objective": false, "target_below_half_strength": false, "remained_stationary": false}
	var outcome := EffectsEngine.evaluate(gladius, charged_ctx)
	check(bool(outcome["applies"]) and int(outcome["value"]) == 1, "charged melee descriptor fires +1")
	var uncharged := charged_ctx.duplicate()
	uncharged["charged_this_turn"] = false
	check(not bool(EffectsEngine.evaluate(gladius, uncharged)["applies"]), "uncharged descriptor does not fire")
	var ranged := charged_ctx.duplicate()
	ranged["melee"] = false
	check(not bool(EffectsEngine.evaluate(gladius, ranged)["applies"]), "ranged descriptor does not fire melee-only effect")

	# Keyword conditions: all required keywords must be present
	var valour: Dictionary = {}
	for entry2: Variant in descriptors:
		if entry2 is Dictionary and str(entry2.get("id", "")) == "valourstrike-monster-vehicle-hit":
			valour = entry2
	var monster_ctx := {"melee": false, "attacker_keywords": [], "target_keywords": ["MONSTER"], "detachment_id": "valourstrike"}
	check(bool(EffectsEngine.evaluate(valour, monster_ctx)["applies"]), "MONSTER target matches valourstrike")
	var infantry_ctx := {"melee": false, "attacker_keywords": [], "target_keywords": ["INFANTRY"], "detachment_id": "valourstrike"}
	check(not bool(EffectsEngine.evaluate(valour, infantry_ctx)["applies"]), "INFANTRY target does not match valourstrike")

	# Range condition
	var traitoris: Dictionary = {}
	for entry3: Variant in descriptors:
		if entry3 is Dictionary and str(entry3.get("id", "")) == "traitoris-close-hunter":
			traitoris = entry3
	var close_ctx := {"melee": false, "detachment_id": "traitoris-lance", "attacker_keywords": [], "target_keywords": [], "distance_inches": 9.0}
	check(bool(EffectsEngine.evaluate(traitoris, close_ctx)["applies"]), "within 12in fires")
	var far_ctx := close_ctx.duplicate()
	far_ctx["distance_inches"] = 20.0
	check(not bool(EffectsEngine.evaluate(traitoris, far_ctx)["applies"]), "beyond 12in does not fire")

	# int_total aggregates firing descriptors only
	check(EffectsEngine.int_total("hit_modifier", charged_ctx, descriptors) >= 1, "int_total includes charged hit bonus")

	# Registry registration is idempotent and routes int modifiers
	Registry.clear_all()
	EffectsEngine.register_all()
	EffectsEngine.register_all()
	var ids := Registry.registered_ids("hit_modifier")
	check(ids.size() == 1 and str(ids[0]) == "declarative:hit_modifier", "registry has one declarative hit_modifier handler: %s" % str(ids))

	# AttackPlan opt-in parity: without the flag the legacy fixture outcome is
	# unchanged; with the flag, firing descriptors are attributed in breakdown.
	var state := Combat.initial_state("legacy-solid-v1", Combat.Objectives.TRAINING, 2)
	for id: int in state.units:
		if id not in [100, 101, 200, 400]:
			state.units[id].wounds = 0
	state.units[100].position = Vector2(-12, -8)
	state.units[101].position = Vector2(-10, -8)
	state.units[200].position = Vector2(-2, -8)
	state.units[400].position = Vector2(1, -8)
	state.phase = "shooting"
	state.squads[1]["detachment_id"] = "gladius"
	state.squads[1]["moved_distance"] = 0.0
	var plain := AttackPlan.preview_breakdown(state, 1, 2, "", false, true)
	check(str(plain.get("error", "missing")).is_empty(), "plain preview ok")
	state["declarative_effects_enabled"] = true
	var opted := AttackPlan.preview_breakdown(state, 1, 2, "", false, true)
	check(str(opted.get("error", "missing")).is_empty(), "opt-in preview ok: %s" % str(opted.get("error", "")))
	if str(plain.get("error", "missing")).is_empty() and str(opted.get("error", "missing")).is_empty():
		var plain_declarative: Array = plain["modifier_breakdown"].get("declarative_effects", [])
		check(plain_declarative.is_empty(), "descriptors inert without opt-in flag")
		var opted_declarative: Array = opted["modifier_breakdown"].get("declarative_effects", [])
		check(not opted_declarative.is_empty(), "opted-in descriptors attributed: %s" % str(opted_declarative))
		check(int(opted["modifier_breakdown"]["hit"]["final"]) == clampi(int(opted["context"].get("hit_modifier", 0)), -1, 1), "opt-in breakdown hit mirrors context")

	print("Declarative effects checks: %d failures" % failures)
	quit(0 if failures == 0 else 1)
