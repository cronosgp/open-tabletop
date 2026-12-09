extends SceneTree
const Seat = preload("res://scripts/session_seat.gd")
var game

func _initialize() -> void: call_deferred("run")

func wait_for(predicate: Callable, description: String, timeout: float = 15.0) -> bool:
	var deadline := Time.get_ticks_msec() + int(timeout * 1000.0)
	while Time.get_ticks_msec() < deadline:
		if predicate.call(): return true
		await create_timer(0.1).timeout
	push_error("Session recovery timeout: " + description + ": " + game.status.text)
	return false

func new_game() -> bool:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game.unit_abilities_choice.set_pressed_no_signal(false)
	game._start_prepared_match()
	if game.prepared_match: return true
	push_error("Could not start the prepared session fixture: " + game.status.text)
	quit(1)
	return false

func run() -> void:
	if not new_game(): return
	var host: bool = "--host-test" in OS.get_cmdline_user_args()
	if host:
		if "--restored-host" not in OS.get_cmdline_user_args():
			game._host()
			if not await wait_for(func(): return game.guest_id != 0, "first guest"): quit(1); return
			game._request_deployment_preset()
			game._request_end()
			if not await wait_for(func(): return game.guest_id == 0, "first guest disconnect"): quit(1); return
			var saved_slot: int = game.active_save_slot
			game.session_transport.reset()
			game.free()
			await create_timer(0.4).timeout
			# The replacement host is a fresh engine process with the same user://,
			# not a scene retaining credentials or game state in memory.
			var log_path := ProjectSettings.globalize_path("res://.tools/restarted-host.engine.log")
			var args := ["--headless", "--path", ProjectSettings.globalize_path("res://"),
				"--script", "res://tests/test_session_recovery_network.gd",
				"--log-file", log_path,
				"--", "--host-test", "--restored-host", "--saved-slot=%d" % saved_slot]
			var pid := OS.create_process(OS.get_executable_path(), args)
			if pid <= 0:
				push_error("Failed to launch restored host process.")
				quit(1)
				return
			var deadline := Time.get_ticks_msec() + 150000
			while OS.is_process_running(pid) and Time.get_ticks_msec() < deadline:
				await create_timer(0.2).timeout
			if OS.is_process_running(pid):
				OS.kill(pid)
				push_error("Restored host process timed out.\n" + (FileAccess.get_file_as_string(log_path) if FileAccess.file_exists(log_path) else "NO LOG"))
				quit(1)
				return
			var log_text := FileAccess.get_file_as_string(log_path) if FileAccess.file_exists(log_path) else ""
			if not log_text.contains("SESSION RECOVERY HOST: PASS"):
				push_error("Restored host did not pass:\n" + log_text)
				quit(1)
				return
			print(log_text)
			quit(0)
			return
		var saved_slot := 0
		for argument: String in OS.get_cmdline_user_args():
			if argument.begins_with("--saved-slot="): saved_slot = int(argument.trim_prefix("--saved-slot="))
		if not game._set_active_save_slot(saved_slot):
			push_error("The restored host requires a valid recorded slot.")
			quit(1)
			return
		var saved := Seat.Save.read(game.match_save_path)
		if saved.has("error"):
			push_error("The restored host cannot read its recorded slot: " + str(saved.error))
			quit(1)
			return
		var session: Dictionary = saved.session
		var snapshot: Dictionary = saved.state
		var random_state: int = saved.rng_state
		game._load_match(true)
		if game.mode != "host":
			push_error("Restored host failed to enter host mode: status=%s" % game.status.text)
			quit(1)
			return
		if game.host_session != session or game.state != snapshot:
			push_error("Restored host session or state mismatch.")
			quit(1)
			return
		if game.journal.checkpoint() != saved.journal or game.journal.entries.size() < 2:
			push_error("Restored host journal mismatch: size=%d" % game.journal.entries.size())
			quit(1)
			return
		# Intruder attempts a command and a forged credential before the real guest.
		if not await wait_for(func(): return game.guest_id != 0, "restored authorized guest", 90.0): quit(1); return
		assert(game.host_session == session and game.rng.state == random_state)
		# Receiving the published snapshot and sending the next command may both
		# finish between two polling frames on the host.
		assert(game.state.revision in [snapshot.revision, snapshot.revision + 1])
		if game.state.revision == snapshot.revision: assert(game.state == snapshot)
		if not await wait_for(func(): return game.state.revision == snapshot.revision + 1, "authorized deployment"): quit(1); return
		print("SESSION RECOVERY HOST: PASS")
		await create_timer(1.0).timeout
		quit()
		return
	game._join()
	if not await wait_for(func(): return game.state.revision == 2, "initial deployment"): quit(1); return
	var seats: Dictionary = Seat.credentials().seats
	assert(seats.size() == 1)
	var id: String = seats.keys()[0]
	var token: String = seats[id]
	assert(token not in var_to_str(game.state))
	game._offline("Testing restart")
	game.free()
	# Allow the restarted host process time to cold-boot before probing it,
	# avoiding a 30s ENet connection_failed stall on the first attempt.
	await create_timer(25.0).timeout
	# A different installation with no matching credential must not take the seat.
	assert(Seat.Save.write({}, {}, 0, {}, Seat.PATH).is_empty())
	if not new_game(): return
	for _attempt in range(6):
		game._join()
		if not await wait_for(func(): return game.mode == "local", "missing credential rejection", 45.0): quit(1); return
		if game.status.text != "Connection failed.": break
		await create_timer(1.0).timeout
	assert(game.status.text != "Connection failed.")
	assert(game.state.revision == 0)
	assert(game.history_panel.total == 0)
	game.free()
	await create_timer(0.5).timeout
	assert(Seat.remember(id, Seat.secret()).is_empty())
	if not new_game(): return
	game.multiplayer.connected_to_server.connect(func():
		game.request_deployment_preset.rpc_id(1, 2)
		game.request_history_page.rpc_id(1, 0), CONNECT_ONE_SHOT)
	game._join()
	if not await wait_for(func(): return game.mode == "local", "forged credential rejection", 45.0): quit(1); return
	assert(game.state.revision == 0)
	assert(game.history_panel.total == 0)
	assert(Seat.remember(id, token).is_empty())
	game.free()
	await create_timer(0.5).timeout
	if not new_game(): return
	game._join()
	if not await wait_for(func(): return game.state.revision == 2, "restored snapshot", 45.0): quit(1); return
	assert(token not in var_to_str(game.state))
	game.request_history_page.rpc_id(1, 0)
	if not await wait_for(func(): return game.history_panel.total >= 2, "authorized history page"): quit(1); return
	assert(token not in var_to_str(game.history_panel.items))
	assert(not game.history_panel.items[0].has("patch"))
	game._request_deployment_preset()
	if not await wait_for(func(): return game.state.revision == 3, "resumed command"): quit(1); return
	print("SESSION RECOVERY CLIENT: PASS")
	await create_timer(0.6).timeout
	quit()
