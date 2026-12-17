extends SceneTree
const F = preload("res://tests/awakened_fixture.gd")
const C = F.C
const R = C.Reanimation
var game
func _initialize() -> void: call_deferred("run")
func make_game() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game.auto_models.button_pressed = false
	game.reanimation_protocols_choice.button_pressed = true
	game.awakened_dynasty_choice.button_pressed = true
	var host: bool = "--host-test" in OS.get_cmdline_user_args()
	var fixture_owner: int = 1 if host else 2
	F.populate(game, fixture_owner)
	var fixture_list: Dictionary = game.saved_army_pickers[fixture_owner].get_selected_metadata()
	var saved_fixture: Dictionary = game.army_builder.store.save_list(fixture_list)
	game._refresh_army_choices()
	var fixture_picker: OptionButton = game.saved_army_pickers[fixture_owner]
	for fixture_index in range(fixture_picker.item_count):
		var fixture_candidate: Variant = fixture_picker.get_item_metadata(fixture_index)
		if fixture_candidate is Dictionary and str(fixture_candidate.get("id", "")) == str(saved_fixture.get("id", fixture_list.get("id", ""))):
			fixture_picker.select(fixture_index)
			break
	game.saved_training_consent.button_pressed = true
	game._start_saved_match(false)
func select_fixture_list(owner: int) -> void:
	var picker: OptionButton = game.saved_army_pickers[owner]
	for index in range(picker.item_count):
		var candidate: Variant = picker.get_item_metadata(index)
		if candidate is Dictionary and str(candidate.get("id", "")) == "awakened-fixture-%d" % owner:
			picker.select(index)
			if game.network_army_picker != null and index < game.network_army_picker.item_count:
				game.network_army_picker.select(index)
			return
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
			select_fixture_list(1)
			game._submit_saved_army()
			if not await wait_for(func(): return game.guest_id != 0 and game.state.phase == "deployment", "guest authentication and list admission"): quit(1); return
			assert(C.select_awakened_attachment(game.state, 2, 2, game.state.revision).is_empty())
			game.state.revision = 0
			F.combat(game.state)
			game.state.cp = {1: 0, 2: 0}
			for id in range(400, 410): game.state.units[id].position += Vector2(0, 10)
			game.state.units[600].wounds = 5
			# Select a seed whose first D3 can both heal and return a troop.
			var probe := RandomNumberGenerator.new()
			for seed_value in range(100):
				probe.seed = seed_value
				if probe.randi_range(1, 6) >= 3:
					game.rng.seed = seed_value
					break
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
			if not await wait_for(func(): return game.state.revision == 4, "rolled preview"): quit(1); return
			assert(game.state.units[201].wounds == 0 and game.state.units[600].wounds == 5 and R.pending(game.state).current.healed == {600: 1} and R.pending(game.state).current.placements.has(201))
			if not await wait_for(func(): return game.guest_id == 0, "disconnect"): quit(1); return
			game.multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
			game.free()
			await create_timer(0.4).timeout
			var output: Array = []
			var args: Array[String] = ["--headless", "--path", ProjectSettings.globalize_path("res://"), "--script", "res://tests/test_attached_reanimation_network.gd", "--log-file", ProjectSettings.globalize_path("res://.tools/attached-reanimation-restored-host.log"), "--", "--host-test", "--restored-host"]
			var code := OS.execute(OS.get_executable_path(), args, output, true)
			for line in output: print(line)
			quit(code)
			return
		game._load_match(true)
		assert(game.mode == "host" and game.reanimation_protocols and game.state.revision == 4 and R.pending(game.state).current.placements.has(201))
		var predicted: Dictionary = game.state.duplicate(true)
		var rng := RandomNumberGenerator.new()
		rng.state = game.rng.state
		assert(C.resolve_reanimation(predicted, 2, "confirm", -1, -1, Vector2.ZERO, 4).is_empty())
		assert(C.resolve_reanimation(predicted, 2, "roll", 4, -1, Vector2.ZERO, 5, func() -> int: return rng.randi_range(1, 6)).is_empty())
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
		assert(game.state == predicted and game.rng.state == rng.state and game.state.phase == "movement" and game.state.units[201].wounds == 1 and game.state.units[600].wounds == 6)
		var dice_count := 0
		for entry: Dictionary in game.journal.entries: dice_count += entry.dice.size()
		assert(dice_count == 2 and game.state.cp == {1: 1, 2: 1})
		print("ATTACHED REANIMATION HOST: PASS")
		await create_timer(0.8).timeout
		quit()
		return
	game._join()
	if not await wait_for(func(): return game.status.text == "State synchronized with host.", "initial snapshot"): quit(1); return
	select_fixture_list(2)
	game._submit_saved_army()
	if not await wait_for(func(): return game.state.revision == 2 and not R.pending(game.state).is_empty(), "Reanimation window"): quit(1); return
	var pending_squad: int = int(R.pending(game.state).get("current", {}).get("squad", -1))
	game.request_reanimation.rpc_id(1, game._reanimation_choice_payload("roll", pending_squad, 1), Vector2.ZERO, 2)
	game.request_reanimation.rpc_id(1, game._reanimation_choice_payload("roll", pending_squad, -1), Vector2.ZERO, 1)
	await create_timer(0.15).timeout
	assert(game.state.revision == 2)
	game._request_reanimation("roll")
	if not await wait_for(func(): return game.state.revision == 3, "D3"): quit(1); return
	game._request_reanimation("suggest")
	if not await wait_for(func(): return game.state.revision == 4, "return preview"): quit(1); return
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
			if game.state.revision == 4:
				restored_synced = true
				break
		if restored_synced: break
		game._offline("Retry restored join")
	assert(restored_synced, "restored preview sync")
	assert(R.pending(game.state) == preview and game.pieces[201].visible and game.state.units[201].wounds == 0)
	pending_squad = int(R.pending(game.state).get("current", {}).get("squad", -1))
	game.request_reanimation.rpc_id(1, game._reanimation_choice_payload("roll", pending_squad, 2), Vector2.ZERO, 4)
	game.request_reanimation.rpc_id(1, game._reanimation_choice_payload("confirm", pending_squad, -1), Vector2.ZERO, 3)
	await create_timer(0.15).timeout
	assert(game.state.revision == 4)
	game._request_reanimation("confirm")
	if not await wait_for(func(): return game.state.revision == 5, "confirmed return"): quit(1); return
	for roll_attempt in range(20):
		if game.state.revision >= 6: break
		game._request_reanimation("roll")
		await create_timer(0.25).timeout
	if not await wait_for(func(): return game.state.revision == 6, "Legion roll"): quit(1); return
	# Their Number is Legion keep/re-roll is a UnitActions decision; submit
	# the keep option through the projected-decision envelope.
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
		if legion_option.has("details") and legion_option.details is Dictionary and not keep_choice.has("details"):
			keep_choice["details"] = (legion_option.details as Dictionary).duplicate(true)
		var keep_payload: Dictionary = {"_decision_type": "unit-choice-v1", "decision_id": str(legion_decision.get("decision_id", "")), "option_id": str(legion_option.get("id", "")), "choice": keep_choice}
		game.request_unit_action.rpc_id(1, keep_payload, Vector2.ZERO, game.state.revision)
		legion_kept = true
		break
	assert(legion_kept, "legion-keep offered")
	if not await wait_for(func(): return game.state.revision == 7, "Legion keep"): quit(1); return
	if not R.pending(game.state).is_empty():
		game._request_reanimation("suggest")
		if not await wait_for(func(): return game.state.revision == 8, "return preview"): quit(1); return
		game._request_reanimation("confirm")
		if not await wait_for(func(): return game.state.revision == 9, "Command complete"): quit(1); return
	else:
		game._request_end()
		if not await wait_for(func(): return game.state.revision == 8 and game.state.phase == "movement", "Command complete"): quit(1); return
	assert(game.state.phase == "movement" and game.state.units[201].wounds == 1 and game.state.cp == {1: 1, 2: 1})
	print("ATTACHED REANIMATION CLIENT: PASS")
	quit()
