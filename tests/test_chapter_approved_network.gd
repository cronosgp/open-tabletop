extends SceneTree
const F = preload("res://tests/all_units_fixture.gd")
const C = F.C
const MatchCommands = preload("res://scripts/edition_11/match_command_service.gd")
const PendingDecisions = preload("res://scripts/edition_11/pending_decision_registry.gd")
var game
func _initialize() -> void: call_deferred("run")
func make_game() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game.auto_models.button_pressed = false
	game.official_mission_choice.button_pressed = true
	var fixture_owner: int = 1 if "--host-test" in OS.get_cmdline_user_args() else 2
	F.populate(game, fixture_owner)
	# Persist through the army store so picker refreshes keep the fixture list.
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
		if candidate is Dictionary and str(candidate.get("id", "")) == "all-units-fixture-%d" % owner:
			picker.select(index)
			if game.network_army_picker != null and index < game.network_army_picker.item_count:
				game.network_army_picker.select(index)
			return
func wait_for(predicate: Callable, label: String) -> bool:
	for attempt in range(500):
		if predicate.call(): return true
		await create_timer(0.05).timeout
	push_error("CA network timeout: " + label + ": " + game.status.text)
	return false
func pick(s: Dictionary, player: int, action: String, model: int = -2, target: int = -2) -> Dictionary:
	for selected: Dictionary in C.unit_choices(s, player):
		if selected.action == action and (model == -2 or selected.model == model) and (target == -2 or selected.target == target): return selected
	return {}
func act(player: int, action: String, model: int = -2, target: int = -2) -> void:
	var selected := pick(game.state, player, action, model, target)
	assert(not selected.is_empty(), action)
	assert(C.unit_action(game.state, player, selected, Vector2.ZERO, game.state.revision, game._d6).is_empty(), action)
	game._broadcast()
func guest_action(action: String, model: int = -2, target: int = -2) -> bool:
	# Host broadcasts may advance the decision between pick and receipt;
	# re-pick from the freshest synced state until the host accepts.
	for attempt in range(40):
		var revision: int = game.state.revision
		var selected := pick(game.state, 2, action, model, target)
		if selected.is_empty():
			await create_timer(0.1).timeout
			continue
		var payload: Dictionary = selected
		var decision: Dictionary = PendingDecisions.current(game.state, ["mission-preparation", "unit-actions"])
		if not decision.is_empty():
			for option: Dictionary in decision.get("legal_options", []):
				if str(option.get("action", "")) != str(selected.get("action", "")): continue
				if model != -2 and int(option.get("model", -1)) != model: continue
				if target != -2 and int(option.get("target", -1)) != target: continue
				var envelope_choice: Dictionary = selected.duplicate(true)
				if option.has("details") and option.details is Dictionary:
					envelope_choice["details"] = (option.details as Dictionary).duplicate(true)
				payload = {"_decision_type": MatchCommands.UNIT_CHOICE_ENVELOPE, "decision_id": str(decision.get("decision_id", "")), "option_id": str(option.get("id", "")), "choice": envelope_choice}
				break
		game.request_unit_action.rpc_id(1, payload, Vector2.ZERO, revision)
		for retry in range(10):
			await create_timer(0.1).timeout
			if game.state.revision > revision: return true
	return await wait_for(func(): return false, action)
func run() -> void:
	var host: bool = "--host-test" in OS.get_cmdline_user_args()
	make_game()
	if host:
		if "--restored-host" not in OS.get_cmdline_user_args():
			game._host()
			select_fixture_list(1)
			game._submit_saved_army()
			if not await wait_for(func(): return game.guest_id != 0 and game.state.phase == "deployment", "authenticated lists"): quit(1); return
			var probe := RandomNumberGenerator.new()
			for seed_value in range(10000):
				probe.seed = seed_value
				probe.randi_range(1,6)
				var one := probe.randi_range(1,6)
				var two := probe.randi_range(1,6)
				var first_one := probe.randi_range(1,6)
				var first_two := probe.randi_range(1,6)
				if two > one and first_two > first_one: game.rng.seed = seed_value; break
			act(1, "mission-terrain")
			act(1, "mission-roles")
			if not await wait_for(func(): return game.state.mission.stage == "battle-ready", "guest role choice"): quit(1); return
			act(1, "mission-ready", -2, 0)
			if not await wait_for(func(): return game.state.mission.stage == "formations", "guest battle ready"): quit(1); return
			assert(C.select_awakened_attachment(game.state, 2, -1, game.state.revision).is_empty())
			act(1, "attach", 900, 1)
			act(1, "warlord", 300)
			act(1, "reserve", -2, 11)
			act(1, "setup-done")
			if not await wait_for(func(): return game.state.unit_abilities.get("setup_players", []).size() == 2, "formations reveal"): quit(1); return
			while game.state.phase == "deployment":
				var owner := C.Deployment.actor(game.state)
				assert(C.Deployment.preset(game.state, owner, game.state.revision).is_empty())
				assert(C.Deployment.confirm(game.state, owner, game.state.revision).is_empty())
			game._broadcast()
			if not await wait_for(func(): return game.guest_id == 0, "disconnect before first-turn roll"): quit(1); return
			game.multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
			game.free()
			await create_timer(0.4).timeout
			var output: Array = []
			var args: Array[String] = ["--headless", "--path", ProjectSettings.globalize_path("res://"), "--script", "res://tests/test_chapter_approved_network.gd", "--log-file", ProjectSettings.globalize_path("res://.tools/ca-restored-host.log"), "--", "--host-test", "--restored-host"]
			var code := OS.execute(OS.get_executable_path(), args, output, true)
			for line in output: print(line)
			quit(code)
			return
		game._load_match(true)
		assert(game.mode == "host" and game.official_mission and game.state.phase == "mission_first_turn")
		var predicted: Dictionary = game.state.duplicate(true)
		var rng := RandomNumberGenerator.new()
		rng.state = game.rng.state
		assert(C.unit_action(predicted, 1, pick(predicted, 1, "mission-first"), Vector2.ZERO, predicted.revision, func() -> int: return rng.randi_range(1,6)).is_empty())
		if not await wait_for(func(): return game.guest_id != 0, "authenticated rejoin"): quit(1); return
		# Give the rejoined client time to validate the pending checkpoint and stale request.
		await create_timer(0.6).timeout
		act(1, "mission-first")
		assert(game.state == predicted and game.rng.state == rng.state and game.state.active == 2 and game.state.first_player == 2)
		var dice_count := 0
		for entry: Dictionary in game.journal.entries: dice_count += entry.dice.size()
		assert(dice_count == 5)
		print("CHAPTER APPROVED HOST: PASS")
		await create_timer(1.0).timeout
		quit()
		return
	game._join()
	if not await wait_for(func(): return game.status.text == "State synchronized with host.", "initial snapshot"): quit(1); return
	select_fixture_list(2)
	game._submit_saved_army()
	if not await wait_for(func(): return game.state.get("mission", {}).get("stage", "") == "roles-choice", "role choice"): quit(1); return
	var selected := pick(game.state, 2, "mission-side", -2, 2)
	var revision: int = game.state.revision
	game.request_unit_action.rpc_id(1, selected, Vector2.ZERO, revision - 1)
	await create_timer(0.1).timeout
	assert(game.state.revision == revision)
	if not await guest_action("mission-side", -2, 2): quit(1); return
	if not await wait_for(func(): return C.Mission.actor(game.state) == 2, "Battle Ready declaration"): quit(1); return
	if not await guest_action("mission-ready", -2, 0): quit(1); return
	if not await wait_for(func(): return C.UnitActions.setup_actor(game.state) == 2, "guest formations"): quit(1); return
	assert(not game.state.unit_abilities.reserves.has(11) and game.state.units[1100].on_battlefield and 11 in game.state.deployment.order)
	if not await guest_action("warlord", 600): quit(1); return
	if not await guest_action("setup-done"): quit(1); return
	assert(game.state.unit_abilities.reserves.has(11) and not game.state.units[1100].on_battlefield)
	if not await wait_for(func(): return game.state.phase == "mission_first_turn", "deployment complete"): quit(1); return
	var preview: Dictionary = game.state.duplicate(true)
	game._offline("CA host restart")
	game.free()
	await create_timer(1.1).timeout
	make_game()
	game._join()
	if not await wait_for(func(): return game.state.phase == "mission_first_turn", "restored first-turn roll"): quit(1); return
	assert(game.state == preview and game.official_mission)
	selected = C.unit_choices(game.state, 1)[0]
	game.request_unit_action.rpc_id(1, selected, Vector2.ZERO, game.state.revision)
	await create_timer(0.1).timeout
	# Host prediction and the five-dice journal verify this foreign request did not roll.
	if not await wait_for(func(): return game.state.phase == "start_turn", "resolved first turn"): quit(1); return
	assert(game.state.active == 2 and game.state.first_player == 2 and game.state.round == 1 and game.state.cp == {1:0,2:0})
	print("CHAPTER APPROVED CLIENT: PASS")
	quit()
