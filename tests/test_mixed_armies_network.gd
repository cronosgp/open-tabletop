extends SceneTree
const Training = preload("res://scripts/edition_11/training_roster.gd")
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var host: bool = "--host-test" in OS.get_cmdline_user_args()
	var owner := 1 if host else 2
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game.auto_models.button_pressed = false
	var own := Training.Capabilities.reference_army("Space Marines" if host else "Necrons")
	own.list.name = "PRIVATE REFERENCE NAME"
	own.list.notes = "PRIVATE REFERENCE NOTES"
	game.army_builder.store.path = "user://mixed-network-list.json"
	var saved: Dictionary = game.army_builder.store.save_list(own.list)
	if not saved.error.is_empty():
		push_error(saved.error)
		quit(1)
		return
	game._refresh_army_choices()
	var picker: OptionButton = game.saved_army_pickers[owner]
	for index in range(picker.item_count):
		if picker.get_item_metadata(index).get("id", "") == saved.list.id: picker.select(index)
	game.saved_training_consent.button_pressed = true
	game._start_saved_match(false)
	if host:
		game._host()
		var host_picker: OptionButton = game.saved_army_pickers[1]
		for index in range(host_picker.item_count):
			if host_picker.get_item_metadata(index) is Dictionary and str((host_picker.get_item_metadata(index) as Dictionary).get("id", "")) == str(saved.list.id):
				host_picker.select(index)
				if index < game.network_army_picker.item_count: game.network_army_picker.select(index)
				break
		game._submit_saved_army()
	else:
		game._join()
		for attempt in range(200):
			if game.status.text == "State synchronized with host.": break
			await create_timer(0.05).timeout
		var client_picker: OptionButton = game.saved_army_pickers[2]
		for index in range(client_picker.item_count):
			if client_picker.get_item_metadata(index) is Dictionary and str((client_picker.get_item_metadata(index) as Dictionary).get("id", "")) == str(saved.list.id):
				client_picker.select(index)
				if index < game.network_army_picker.item_count: game.network_army_picker.select(index)
				break
		game._submit_saved_army()
		game._submit_saved_army()
	var started := Time.get_ticks_msec()
	while game.state.phase != "deployment" and Time.get_ticks_msec() - started < 30000: await create_timer(0.05).timeout
	# Finish army preparations (setup windows) before deployment presets.
	if host:
		for setup_choice: Dictionary in game.Combat.unit_choices(game.state, 1):
			if str(setup_choice.get("action", "")) == "setup-done":
				game.Combat.unit_action(game.state, 1, setup_choice, Vector2.ZERO, game.state.revision, game._d6)
				game._broadcast()
				break
	else:
		for setup_attempt in range(60):
			var setup_decision: Dictionary = game.Combat.UnitActions.pending_decision(game.state)
			var setup_sent := false
			for setup_option: Dictionary in setup_decision.get("legal_options", []):
				if str(setup_option.get("action", "")) != "setup-done": continue
				var setup_choice: Dictionary = {}
				for raw_setup: Dictionary in game.Combat.UnitActions.choices(game.state, 2):
					if str(raw_setup.get("action", "")) == "setup-done":
						setup_choice = raw_setup.duplicate(true)
						break
				if setup_choice.is_empty(): continue
				game.request_unit_action.rpc_id(1, {"_decision_type": "unit-choice-v1", "decision_id": str(setup_decision.get("decision_id", "")), "option_id": str(setup_option.get("id", "")), "choice": setup_choice}, Vector2.ZERO, game.state.revision)
				setup_sent = true
				break
			if setup_sent: break
			await create_timer(0.1).timeout
	var passed: bool = game.state.phase == "deployment" and game.state.units.size() == 70 and game.state.squads.size() == 10 and game.state.training_points == {1: 550, 2: 470}
	var identity: String = game.state.pack_hash
	var revision := -1
	while game.state.phase == "deployment" and Time.get_ticks_msec() - started < 60000:
		if Training.Capabilities.ID != game.state.match_manifest.get("capabilities", ""): passed = false
		if game.state.revision != revision and game.Combat.actor(game.state) == owner:
			revision = game.state.revision
			game._request_deployment_preset()
			for preset_wait in range(40):
				await create_timer(0.05).timeout
				if game.state.revision > revision: break
			revision = game.state.revision
			game._request_end()
		await create_timer(0.05).timeout
	passed = passed and game.state.phase == "start_turn" and game.state.deployment.committed.size() == 10 and game.state.pack_hash == identity and "PRIVATE" not in var_to_str(game.state)
	# Drain pending phase-start ability choices (decline/pass), then end
	# the start_turn phase into Command on each owner's turn.
	for end_attempt in range(120):
		if game.state.phase == "command": break
		var pending_decision: Dictionary = game.Combat.UnitActions.pending_decision(game.state)
		if int(pending_decision.get("priority_player_id", -1)) == owner:
			game._refresh()
			if not game.unit_decline_choice.is_empty():
				game.MainCommandActions.request_decline_unit_choice(game)
			else:
				var chosen_option: Dictionary = {}
				for pass_option: Dictionary in pending_decision.get("legal_options", []):
					if str(pass_option.get("action", "")) == "pass":
						chosen_option = pass_option
						break
				if chosen_option.is_empty() and not (pending_decision.get("legal_options", []) as Array).is_empty():
					chosen_option = (pending_decision.get("legal_options", []) as Array)[0]
				if not chosen_option.is_empty():
					var raw_choice: Dictionary = {}
					for candidate_choice: Dictionary in game.Combat.UnitActions.choices(game.state, owner):
						if str(candidate_choice.get("action", "")) == str(chosen_option.get("action", "")) and int(candidate_choice.get("model", -1)) == int(chosen_option.get("model", -1)) and int(candidate_choice.get("target", -1)) == int(chosen_option.get("target", -1)) and str(candidate_choice.get("value", "")) == str(chosen_option.get("value", "")):
							raw_choice = candidate_choice.duplicate(true)
							break
					if raw_choice.is_empty(): raw_choice = chosen_option.duplicate(true)
					if host:
						game.Combat.unit_action(game.state, owner, raw_choice, Vector2.ZERO, game.state.revision, game._d6)
					else:
						game.request_unit_action.rpc_id(1, {"_decision_type": "unit-choice-v1", "decision_id": str(pending_decision.get("decision_id", "")), "option_id": str(chosen_option.get("id", "")), "choice": raw_choice}, Vector2.ZERO, game.state.revision)
		elif game.Combat.actor(game.state) == owner:
			game._request_end()
		await create_timer(0.1).timeout
	passed = passed and game.state.phase == "command"
	if not host:
		passed = passed and game.pieces.size() == 70
	if host:
		await create_timer(3.0).timeout
	if not passed: print("DETAILS: ", game.mode, " ", game.state.phase, " units=", game.state.units.size(), " revision=", game.state.revision, " committed=", game.state.get("deployment", {}).get("committed", []), " notice=", game.status.text)
	print("MIXED ARMIES ", "HOST" if host else "CLIENT", ": ", "PASS" if passed else "FAIL")
	quit(0 if passed else 1)
