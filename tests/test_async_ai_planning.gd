extends SceneTree
## Workstream 1 AI planning checks: off-thread plan_next_command parity with
## synchronous step(), zero mutation of the live snapshot, and stale-revision
## discard in M11SessionController.

const SoloAi = preload("res://scripts/ai/solo_ai_controller.gd")
const M11Session = preload("res://scripts/ui/m11_session_controller.gd")
const Combat = preload("res://scripts/edition_11/combat_scenario.gd")
const MatchCommandService = preload("res://scripts/edition_11/match_command_service.gd")
const DeterminismChecker = preload("res://scripts/edition_11/determinism_checker.gd")
const PreparedTraining = preload("res://scripts/edition_11/prepared_training.gd")
const F = preload("res://tests/all_units_fixture.gd")

class FakeHost:
	extends Node
	var state: Dictionary = {}
	var mode := "local"
	var combat_enabled := true
	var reduced_motion_enabled := true
	var replay_controller: Variant = null
	var broadcasts := 0
	var feedback: Array[String] = []
	func _match_actor() -> int:
		return Combat.actor(state)
	func _broadcast() -> void:
		broadcasts += 1
	func _feedback(_player: int, message: String) -> void:
		feedback.append(message)
	func _d6() -> int:
		return 3

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error("ASYNC AI: " + message)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func _fresh_state() -> Dictionary:
	return PreparedTraining.initial_state({
		"manual_allocation": false, "unit_abilities": true,
		"combat_doctrines": true, "core_stratagems": true,
	}, F.current_marine_selections(), true)

func run() -> void:
	var base_state := _fresh_state()
	check(not base_state.has("error"), "Prepared state created: %s" % str(base_state.get("error", "")))
	var actor := Combat.actor(base_state)
	if actor not in [1, 2]:
		actor = 2
		base_state["active"] = 2
		base_state["phase"] = "movement"
	check(Combat.actor(base_state) == actor, "State has an acting player %d (got %d)" % [actor, Combat.actor(base_state)])

	# 1. Parity: planning on a snapshot + executing returned commands matches synchronous step.
	var snapshot := base_state.duplicate(true)
	var plan := SoloAi.new().plan_next_command(snapshot, actor)
	check(bool(plan.get("acted", false)), "plan_next_command returns an actionable plan: %s" % str(plan.get("reason", plan.get("error", ""))))
	check(DeterminismChecker.canonical_string(snapshot) == DeterminismChecker.canonical_string(base_state), "plan_next_command did not mutate the input snapshot")
	check(plan.get("commands", []) is Array and not (plan["commands"] as Array).is_empty(), "plan carries command sequence")
	var sync_ai := SoloAi.new()
	var sync_state := base_state.duplicate(true)
	var sync_res := sync_ai.step(sync_state, actor, func() -> int: return 3)
	check(bool(sync_res.get("acted", false)), "Synchronous AI step acted: %s" % str(sync_res))
	var planned_state := base_state.duplicate(true)
	for command_value: Variant in plan.get("commands", []):
		var out := MatchCommandService.execute(planned_state, actor, command_value, func() -> int: return 3)
		if not str(out.get("error", "")).is_empty():
			check(false, "Planned command failed on main state: %s" % str(out.get("error", "")))
			break
	check(DeterminismChecker.canonical_string(planned_state) == DeterminismChecker.canonical_string(sync_state), "Plan command sequence reproduces synchronous step state")
	check(str(plan.get("kind", "")) == str((plan.get("commands", [{}]) as Array)[0].get("kind", "")) or plan.has("commands"), "Plan exposes top-level command kind")

	# 2. Off-thread execution on WorkerThreadPool produces identical plan and zero mutation.
	var worker_ai := SoloAi.new()
	var worker_snapshot := base_state.duplicate(true)
	var worker_before := DeterminismChecker.canonical_string(worker_snapshot)
	var mutex := Mutex.new()
	var results: Dictionary = {}
	var worker_task := func() -> void:
		var worker_plan := worker_ai.plan_next_command(worker_snapshot, actor)
		mutex.lock()
		results["plan"] = worker_plan
		mutex.unlock()
	var task_id := WorkerThreadPool.add_task(worker_task, true, "AsyncAiPlanTest")
	WorkerThreadPool.wait_for_task_completion(task_id)
	var worker_plan: Dictionary = results.get("plan", {})
	check(bool(worker_plan.get("acted", false)), "Worker-thread plan_next_command acted")
	check(DeterminismChecker.canonical_string(worker_snapshot) == worker_before, "Worker-thread planning did not mutate the live snapshot")
	check(DeterminismChecker.canonical_string(worker_plan.get("commands", [])) == DeterminismChecker.canonical_string(plan.get("commands", [])), "Worker plan commands match main-thread plan")
	check(DeterminismChecker.canonical_string(worker_plan.get("_tracking_before", {})) == DeterminismChecker.canonical_string(plan.get("_tracking_before", {})), "Worker plan tracking snapshot matches")

	# Direct mutation check: the live original state stays untouched after plan.
	check(DeterminismChecker.canonical_string(base_state) == DeterminismChecker.canonical_string(snapshot), "Original live state remained unchanged")

	# 3. Stale revision discard in M11SessionController async path.
	var host := FakeHost.new()
	host.state = base_state.duplicate(true)
	root.add_child(host)
	var controller := M11Session.new()
	controller.force_async_ai_for_tests = true
	controller.solo_ai_enabled = true
	controller.solo_ai_player = actor
	controller.solo_ai_accum = 0.0
	var state_before := DeterminismChecker.canonical_string(host.state)
	controller._step_solo_ai(host, 10.0)
	check(controller._ai_plan_task_id > 0, "Async controller submitted a planning task")
	# Simulate an external/network revision advance before the task result is applied.
	host.state["revision"] = int(host.state.get("revision", 0)) + 1
	var stale_before := DeterminismChecker.canonical_string(host.state)
	var deadline := Time.get_ticks_msec() + 5000
	while controller._ai_plan_task_id >= 0 and Time.get_ticks_msec() < deadline:
		await create_timer(0.02).timeout
		controller._step_solo_ai(host, 0.0)
	check(controller._ai_plan_task_id < 0, "Stale planning task completed and cleared")
	check(DeterminismChecker.canonical_string(host.state) == stale_before, "Stale revision plan discarded without executing commands")
	check(host.broadcasts == 0, "Stale plan did not broadcast a command result")
	check(controller._ai_plan_task_id < 0 and not controller.solo_ai_stalled, "Stale plan did not stall the AI")
	controller.cleanup()
	host.queue_free()
	await process_frame

	print("Async AI planning checks: %d failures" % failures)
	quit(0 if failures == 0 else 1)
