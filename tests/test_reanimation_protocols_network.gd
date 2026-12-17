extends SceneTree
const P = preload("res://scripts/edition_11/prepared_training.gd")
const C = P.Combat
const R = C.Reanimation
var game
func _initialize() -> void: call_deferred("run")
func make_game() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game.auto_models.button_pressed = false
	game.reanimation_protocols_choice.button_pressed = true
	game._start_prepared_match()
func legion_keep() -> bool:
	for attempt in range(20):
		var decision: Dictionary = C.UnitActions.pending_decision(game.state)
		for option: Dictionary in decision.get("legal_options", []):
			if str(option.get("action", "")) != "legion-keep": continue
			var keep_choice: Dictionary = {}
			for raw_choice: Dictionary in C.UnitActions.choices(game.state, 2):
				if str(raw_choice.get("action", "")) == "legion-keep":
					keep_choice = raw_choice.duplicate(true)
					break
			if keep_choice.is_empty(): continue
			var keep_payload: Dictionary = {"_decision_type": "unit-choice-v1", "decision_id": str(decision.get("decision_id", "")), "option_id": str(option.get("id", "")), "choice": keep_choice}
			var rev_before: int = game.state.revision
			game.request_unit_action.rpc_id(1, keep_payload, Vector2.ZERO, rev_before)
			for retry in range(10):
				await create_timer(0.1).timeout
				if game.state.revision > rev_before: return true
		await create_timer(0.1).timeout
	return false
func wait_for(predicate: Callable, label: String) -> bool:
	for attempt in range(180):
		if predicate.call(): return true
		await create_timer(0.05).timeout
	push_error("Reanimation network timeout: " + label + ": " + game.status.text)
	return false
func run() -> void:
	var host: bool = "--host-test" in OS.get_cmdline_user_args()
	make_game()
	if host:
		if "--restored-host" not in OS.get_cmdline_user_args():
			game._host()
			if not await wait_for(func(): return game.guest_id != 0, "guest authentication"): quit(1); return
			game.state.phase = "start_turn"
			game.state.active = 2
			game.state.turn = 2
			game.state.revision = 0
			game.state.terrain.areas = []
			game.state.units[201].wounds = 0
			assert(C.advance_phase(game.state, 2, 0).is_empty())
			assert(C.advance_phase(game.state, 2, 1, game._d6).is_empty())
			game._reset_history()
			game._broadcast()
			if not await wait_for(func(): return game.state.revision == 5, "rolled preview"): quit(1); return
			assert(game.state.units[201].wounds == 0 and R.pending(game.state).current.placements.has(201))
			if not await wait_for(func(): return game.guest_id == 0, "disconnect"): quit(1); return
			game.multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
			game.free()
			await create_timer(0.4).timeout
			var output: Array = []
			var args: Array[String] = ["--headless", "--path", ProjectSettings.globalize_path("res://"), "--script", "res://tests/test_reanimation_protocols_network.gd", "--log-file", ProjectSettings.globalize_path("res://.tools/reanimation-restored-host.log"), "--", "--host-test", "--restored-host"]
			var code := OS.execute(OS.get_executable_path(), args, output, true)
			for line in output: print(line)
			quit(code)
			return
		game._set_active_save_slot(1)
		game._load_match(true)
		assert(game.mode == "host" and game.reanimation_protocols and game.state.revision == 5 and R.pending(game.state).current.placements.has(201))
		var predicted: Dictionary = game.state.duplicate(true)
		var rng := RandomNumberGenerator.new()
		rng.state = game.rng.state
		assert(C.resolve_reanimation(predicted, 2, "confirm", -1, -1, Vector2.ZERO, 5).is_empty())
		assert(C.resolve_reanimation(predicted, 2, "roll", 4, -1, Vector2.ZERO, 6, func() -> int: return rng.randi_range(1, 6)).is_empty())
		var predicted_keep: Dictionary = {}
		for predicted_choice: Dictionary in C.UnitActions.choices(predicted, 2):
			if str(predicted_choice.get("action", "")) == "legion-keep":
				predicted_keep = predicted_choice
				break
		assert(not predicted_keep.is_empty() and C.unit_action(predicted, 2, predicted_keep, Vector2.ZERO, predicted.revision, func() -> int: return rng.randi_range(1, 6)).is_empty())
		if not R.pending(predicted).is_empty():
			assert(C.resolve_reanimation(predicted, 2, "suggest", -1, -1, Vector2.ZERO, predicted.revision).is_empty())
			assert(C.resolve_reanimation(predicted, 2, "confirm", -1, -1, Vector2.ZERO, predicted.revision).is_empty())
		else:
			assert(C.advance_phase(predicted, 2, predicted.revision, func() -> int: return rng.randi_range(1, 6)).is_empty())
		if not await wait_for(func(): return game.state.revision == predicted.revision, "confirmed after restart"): quit(1); return
		assert(game.state == predicted and game.rng.state == rng.state and game.state.phase == "movement" and game.state.units[201].wounds == 1)
		var dice_count := 0
		for entry: Dictionary in game.journal.entries: dice_count += entry.dice.size()
		assert(dice_count == 2 and game.state.cp == {1: 1, 2: 1})
		print("REANIMATION HOST: PASS")
		await create_timer(0.8).timeout
		quit()
		return
	game._join()
	if not await wait_for(func(): return game.state.revision == 2 and not R.pending(game.state).is_empty(), "Reanimation window"): quit(1); return
	var pending_squad: int = int(R.pending(game.state).get("current", {}).get("squad", -1))
	game.request_reanimation.rpc_id(1, game._reanimation_choice_payload("roll", pending_squad, 1), Vector2.ZERO, 2)
	game.request_reanimation.rpc_id(1, game._reanimation_choice_payload("roll", pending_squad, -1), Vector2.ZERO, 1)
	await create_timer(0.15).timeout
	assert(game.state.revision == 2)
	game._request_reanimation("roll")
	if not await wait_for(func(): return game.state.revision == 3, "D3"): quit(1); return
	if not await legion_keep(): quit(1); return
	if not await wait_for(func(): return game.state.revision == 4, "Legion keep"): quit(1); return
	game._request_reanimation("suggest")
	if not await wait_for(func(): return game.state.revision == 5, "return preview"): quit(1); return
	assert(game.pieces[201].visible and game.state.units[201].wounds == 0)
	var preview: Dictionary = R.pending(game.state).duplicate(true)
	game._offline("Testing Reanimation after host restart")
	game.free()
	await create_timer(1.1).timeout
	make_game()
	var restored_synced := false
	for join_attempt in range(12):
		game._join()
		for wait_attempt in range(40):
			await create_timer(0.1).timeout
			if game.state.revision == 5:
				restored_synced = true
				break
		if restored_synced: break
		game._offline("Retry restored join")
	assert(restored_synced, "restored preview sync")
	assert(R.pending(game.state) == preview and game.pieces[201].visible and game.state.units[201].wounds == 0)
	pending_squad = int(R.pending(game.state).get("current", {}).get("squad", -1))
	game.request_reanimation.rpc_id(1, game._reanimation_choice_payload("roll", pending_squad, 2), Vector2.ZERO, 5)
	game.request_reanimation.rpc_id(1, game._reanimation_choice_payload("confirm", pending_squad, -1), Vector2.ZERO, 4)
	await create_timer(0.15).timeout
	assert(game.state.revision == 5)
	game._request_reanimation("confirm")
	if not await wait_for(func(): return game.state.revision == 6, "confirmed return"): quit(1); return
	for roll_attempt in range(20):
		if game.state.revision >= 7: break
		game._request_reanimation("roll")
		await create_timer(0.25).timeout
	if not await wait_for(func(): return game.state.revision == 7, "Legion roll"): quit(1); return
	var legion_decision: Dictionary = C.UnitActions.pending_decision(game.state)
	var legion_kept := false
	for legion_option: Dictionary in legion_decision.get("legal_options", []):
		if str(legion_option.get("action", "")) != "legion-keep": continue
		var keep_choice: Dictionary = {}
		for raw_choice: Dictionary in C.UnitActions.choices(game.state, 2):
			if str(raw_choice.get("action", "")) == "legion-keep":
				keep_choice = raw_choice.duplicate(true)
				break
		if keep_choice.is_empty(): continue
		var keep_payload: Dictionary = {"_decision_type": "unit-choice-v1", "decision_id": str(legion_decision.get("decision_id", "")), "option_id": str(legion_option.get("id", "")), "choice": keep_choice}
		game.request_unit_action.rpc_id(1, keep_payload, Vector2.ZERO, game.state.revision)
		legion_kept = true
		break
	assert(legion_kept, "legion-keep offered")
	if not await wait_for(func(): return game.state.revision == 8, "Legion keep"): quit(1); return
	if not R.pending(game.state).is_empty():
		game._request_reanimation("suggest")
		if not await wait_for(func(): return game.state.revision == 9, "return preview"): quit(1); return
		game._request_reanimation("confirm")
		if not await wait_for(func(): return game.state.revision == 10, "Command complete"): quit(1); return
	else:
		game._request_end()
		if not await wait_for(func(): return game.state.revision == 9 and game.state.phase == "movement", "Command complete"): quit(1); return
	assert(game.state.phase == "movement" and game.state.units[201].wounds == 1 and game.state.cp == {1: 1, 2: 1})
	print("REANIMATION CLIENT: PASS")
	quit()
