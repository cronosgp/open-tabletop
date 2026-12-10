extends SceneTree
const Pipeline = preload("res://scripts/edition_11/modifier_pipeline.gd")
const Combat = preload("res://scripts/edition_11/combat_scenario.gd")
const AttackPlan = preload("res://scripts/edition_11/attack_plan.gd")
var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _initialize() -> void:
	# Layer order: Set -> Multiply -> Divide -> Add -> Clamp
	var pipe := Pipeline.create("strength", 4, 1, 99)
	Pipeline.add_entry(pipe, "b-add", "Add later source", Pipeline.LAYER_ADD, 2)
	Pipeline.add_entry(pipe, "a-set", "Set to 5", Pipeline.LAYER_SET, 5)
	Pipeline.add_entry(pipe, "c-mul", "Double", Pipeline.LAYER_MULTIPLY, 2)
	var result := Pipeline.evaluate(pipe)
	check(int(result["final"]) == 12, "Set(5) x2 +2 = 12, got %s" % str(result["final"]))
	# Deterministic tie-break:access entries sorted by layer then source_id
	check(str(result["entries"][0]["source_id"]) == "a-set" and str(result["entries"][1]["source_id"]) == "c-mul" and str(result["entries"][2]["source_id"]) == "b-add", "Entries sorted by layer then source_id")

	# Divide layer
	var div_pipe := Pipeline.create("strength", 8, 1, 99)
	Pipeline.add_entry(div_pipe, "half", "Halve", Pipeline.LAYER_DIVIDE, 2)
	Pipeline.add_entry(div_pipe, "plus", "Plus one", Pipeline.LAYER_ADD, 1)
	check(int(Pipeline.evaluate(div_pipe)["final"]) == 5, "8 /2 +1 = 5")

	# Hit net cap +/-1
	var hit := Pipeline.hit_pipe()
	Pipeline.add_entry(hit, "heavy", "Heavy", Pipeline.LAYER_ADD, 1)
	Pipeline.add_entry(hit, "command-protocols", "Command Protocols", Pipeline.LAYER_ADD, 1)
	var hit_result := Pipeline.evaluate(hit)
	check(int(hit_result["raw_delta"]) == 2 and int(hit_result["clamped_delta"]) == 1 and int(hit_result["final"]) == 1 and bool(hit_result["clamped"]), "Hit +2 raw clamps to +1 net: %s" % str(hit_result))
	var wound := Pipeline.wound_pipe()
	Pipeline.add_entry(wound, "a", "A", Pipeline.LAYER_ADD, -1)
	Pipeline.add_entry(wound, "b", "B", Pipeline.LAYER_ADD, -1)
	check(int(Pipeline.evaluate(wound)["final"]) == -1, "Wound -2 raw clamps to -1 net")

	# ignore_negative drops negative ADD entries only
	var neg := Pipeline.hit_pipe()
	Pipeline.add_entry(neg, "stealth", "Stealth", Pipeline.LAYER_ADD, -1)
	Pipeline.add_entry(neg, "heavy", "Heavy", Pipeline.LAYER_ADD, 1)
	var neg_result := Pipeline.evaluate(neg, true)
	check(int(neg_result["final"]) == 1 and int(neg_result["raw_delta"]) == 1, "ignore_negative keeps +1 and drops -1")

	# ignore_all returns base
	var ignored := Pipeline.evaluate(neg, false, true)
	check(int(ignored["final"]) == 0 and bool(ignored["ignored"]), "ignore_all returns base 0")

	# AP bounds [-6, 0]
	var ap := Pipeline.ap_pipe(-2)
	Pipeline.add_entry(ap, "melting", "Extra AP", Pipeline.LAYER_ADD, -2)
	check(int(Pipeline.evaluate(ap)["final"]) == -4, "AP -2-2=-4")
	var ap_over := Pipeline.ap_pipe(-5)
	Pipeline.add_entry(ap_over, "x", "X", Pipeline.LAYER_ADD, -3)
	var ap_result := Pipeline.evaluate(ap_over)
	check(int(ap_result["final"]) == -6 and bool(ap_result["clamped"]), "AP floors at -6")

	# Damage / Strength minimum 1
	var dmg := Pipeline.damage_pipe(2)
	Pipeline.add_entry(dmg, "shrink", "Shrink", Pipeline.LAYER_ADD, -5)
	check(int(Pipeline.evaluate(dmg)["final"]) == 1, "Damage minimum 1")
	var str_pipe := Pipeline.strength_pipe(3)
	Pipeline.add_entry(str_pipe, "weaken", "Weaken", Pipeline.LAYER_ADD, -9)
	check(int(Pipeline.evaluate(str_pipe)["final"]) == 1, "Strength minimum 1")

	# Skill clamp 2..6
	var skill := Pipeline.skill_pipe(3)
	Pipeline.add_entry(skill, "curse", "Curse", Pipeline.LAYER_ADD, 5)
	check(int(Pipeline.evaluate(skill)["final"]) == 6, "Skill clamps to 6")

	# AttackPlan breakdown + preview on the legacy training fixture
	var state := Combat.initial_state("legacy-solid-v1", Combat.Objectives.TRAINING, 2)
	for id: int in state.units:
		if id not in [100, 101, 200, 400]:
			state.units[id].wounds = 0
	state.units[100].position = Vector2(-12, -8)
	state.units[101].position = Vector2(-10, -8)
	state.units[200].position = Vector2(-2, -8)
	state.units[400].position = Vector2(1, -8)
	state.phase = "shooting"
	var preview := AttackPlan.preview_breakdown(state, 1, 2, "", false, true)
	check(str(preview.get("error", "missing")).is_empty(), "preview has no error: %s" % str(preview.get("error", "")))
	if str(preview.get("error", "missing")).is_empty():
		check(int(preview["hit_target"]) >= 2 and int(preview["hit_target"]) <= 6, "hit_target in 2..6")
		check(int(preview["wound_target"]) >= 2 and int(preview["wound_target"]) <= 6, "wound_target in 2..6")
		check(float(preview["expected_hits"]) >= 0.0 and float(preview["expected_hits"]) <= float(preview["attacks"]) + 0.001, "expected_hits within attack count")
		check(float(preview["expected_damage"]) >= 0.0, "expected_damage non-negative")
		var breakdown: Dictionary = preview["modifier_breakdown"]
		check(breakdown.has("hit") and breakdown.has("wound") and breakdown.has("ap") and breakdown.has("save"), "breakdown has hit/wound/ap/save sections")
		check(int(breakdown["hit"]["final"]) == clampi(int(preview["context"].get("hit_modifier", 0)), -1, 1), "breakdown hit final mirrors resolved hit_modifier")
		check(int(breakdown["save"]["save_target"]) == int(preview["save_target"]), "breakdown save mirrors defender")

	print("Modifier pipeline checks: %d failures" % failures)
	quit(0 if failures == 0 else 1)
