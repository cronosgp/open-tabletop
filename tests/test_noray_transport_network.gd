extends SceneTree
## Online P2P (Noray) transport verification suite.
## Runs as host / client role processes against tools/mock_noray_server.py:
##   --host-test / --client-test [--expect-mode=direct|relay] [--room-file=...]
## Registration, direct NAT punch, forced UDP relay fallback, spectator join
## and reconnect flows use the real main scene and unchanged @rpc paths.

const LanInfo = preload("res://scripts/network/lan_connection_info.gd")
const Tactical = preload("res://scripts/edition_11/tactical_training.gd")
const NorayClientScript = preload("res://scripts/network/noray_client.gd")
const MatchSave = preload("res://scripts/match_save.gd")

var game: Node
var failures := 0
var result_file := ""
var mock_pid := -1

func _initialize() -> void:
	call_deferred("run")

func _arg_value(prefix: String, fallback: String = "") -> String:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with(prefix):
			var value := arg.trim_prefix(prefix).strip_edges()
			if not value.is_empty():
				return value
	return fallback

func check(ok: bool, message: String) -> void:
	if not ok:
		_trace("CHECK FAIL: " + message)
		push_error("NORAY TEST: " + message)
		failures += 1

func wait_for(predicate: Callable, label: String, timeout: float = 20.0) -> bool:
	var deadline := Time.get_ticks_msec() + int(timeout * 1000.0)
	while Time.get_ticks_msec() < deadline:
		if predicate.call():
			return true
		await create_timer(0.05).timeout
	push_error("NORAY TEST timeout (%s): mode=%s online=%s detail=%s status=%s" % [
		label,
		str(game.mode),
		str(game.network_extensions.online_status) if game.network_extensions != null else "",
		str(game.network_extensions.online_status_detail) if game.network_extensions != null else "",
		game.status.text,
	])
	failures += 1
	return false

func _setup_game() -> void:
	MatchSave.set_storage_dir_override("user://test-isolated/noray-%d" % OS.get_process_id())
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game.auto_models.button_pressed = false
	game.network_extensions.online_nat_timeout = 1.0
	game.network_extensions.online_relay_timeout = 4.0
	game.network_extensions.online_host_punch_duration = 1.2
	game.network_extensions.online_punch_interval = 0.05
	game.lan_panel.set_mode("online")
	game.lan_panel.set_online_server("127.0.0.1:8890")

func _unit_checks() -> void:
	var parsed: Dictionary = NorayClientScript.parse_server_address("relay.example.com:8890")
	check(str(parsed.get("error", "")).is_empty() and str(parsed.address) == "relay.example.com" and int(parsed.port) == 8890, "Noray server address parses host:port")
	check(not str(NorayClientScript.parse_server_address("").get("error", "")).is_empty(), "Empty Noray server address rejected")
	check(not str(NorayClientScript.parse_server_address("bad host").get("error", "")).is_empty(), "Invalid Noray server host rejected")
	check(not str(NorayClientScript.parse_server_address("127.0.0.1:99999").get("error", "")).is_empty(), "Out-of-range Noray port rejected")
	var room_tooltip: String = str(game.lan_panel.online_self_host_label.text).to_lower()
	check("docker" in room_tooltip and "noray" in room_tooltip, "Online panel includes self-host guidance tooltip")

func _unit_checks_async() -> void:
	_unit_checks()
	var temp_client: Node = NorayClientScript.new()
	root.add_child(temp_client)
	var fail_reasons: Array[String] = []
	temp_client.failed.connect(func(reason: String): fail_reasons.append(reason))
	var invalid_error: String = temp_client.connect_to_host("bad host", 8890)
	check(not invalid_error.is_empty() and str(temp_client.state_name) == "failed" and not fail_reasons.is_empty(), "Invalid/unreachable Noray configuration reports an explicit failure")
	temp_client.queue_free()

	var cancel_client: Node = NorayClientScript.new()
	root.add_child(cancel_client)
	var cancel_error: String = cancel_client.connect_to_host("127.0.0.1", 8890)
	check(cancel_error.is_empty(), "Connection to mock Noray server starts")
	var connect_deadline := Time.get_ticks_msec() + 3000
	while not cancel_client.is_connected_to_host() and Time.get_ticks_msec() < connect_deadline:
		await create_timer(0.05).timeout
	cancel_client.cancel()
	check(str(cancel_client.state_name) == "cancelled" and int(cancel_client.state) == int(NorayClientScript.State.IDLE), "cancel() resets an in-flight Noray connection cleanly")
	cancel_client.queue_free()
	await process_frame

func _read_room_file(path: String) -> String:
	if not FileAccess.file_exists(path):
		return ""
	return FileAccess.get_file_as_string(path).strip_edges()

func _write_room_file(path: String, oid: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file != null:
		file.store_string(oid)
		file.close()

func _trace(text: String) -> void:
	var path := _arg_value("--trace=", "")
	if path.is_empty():
		return
	var file := FileAccess.open(path, FileAccess.READ_WRITE)
	if file == null:
		file = FileAccess.open(path, FileAccess.WRITE)
	if file != null:
		file.seek_end()
		file.store_line(text)
		file.close()

func _ensure_mock_server() -> void:
	if _wait_tcp(8890, 0.3):
		return
	var python := OS.get_environment("PYTHON")
	if python.is_empty():
		python = "python"
	var script_path := ProjectSettings.globalize_path("res://tools/mock_noray_server.py")
	mock_pid = OS.create_process(python, PackedStringArray([script_path]))
	if mock_pid > 0:
		if not _wait_tcp(8890, 8.0):
			push_error("NORAY TEST: could not start mock server")

func _finish(code: int) -> void:
	if mock_pid > 0 and OS.is_process_running(mock_pid):
		OS.kill(mock_pid)
		mock_pid = -1
	if not result_file.is_empty():
		var result_handle := FileAccess.open(result_file, FileAccess.WRITE)
		if result_handle != null:
			result_handle.store_string(str(code))
			result_handle.close()
	if game != null and is_instance_valid(game):
		if game.mode == "client" or game.mode == "host":
			game.multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
		game.queue_free()
		await game.tree_exited
		await process_frame
	quit(code)

func _wait_tcp(port: int, timeout: float) -> bool:
	var deadline := Time.get_ticks_msec() + int(timeout * 1000.0)
	while Time.get_ticks_msec() < deadline:
		var probe := StreamPeerTCP.new()
		probe.connect_to_host("127.0.0.1", port)
		var started := Time.get_ticks_msec()
		while Time.get_ticks_msec() - started < 150:
			probe.poll()
			if probe.get_status() == StreamPeerTCP.STATUS_CONNECTED:
				probe.disconnect_from_host()
				return true
			if probe.get_status() == StreamPeerTCP.STATUS_ERROR:
				break
			OS.delay_msec(10)
		probe.disconnect_from_host()
		OS.delay_msec(50)
	return false

func _run_network_pair(host_args: Array, client_args: Array, label: String, timeout: float) -> bool:
	var temp_dir := OS.get_temp_dir()
	var room_file := temp_dir.path_join("ot_noray_room_%s.txt" % label)
	var host_result := temp_dir.path_join("ot_noray_host_%s.result" % label)
	var client_result := temp_dir.path_join("ot_noray_client_%s.result" % label)
	for path in [room_file, host_result, client_result]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	var godot := OS.get_executable_path()
	var project_dir := ProjectSettings.globalize_path("res://")
	var host_trace := temp_dir.path_join("ot_noray_host_%s.trace" % label)
	var client_trace := temp_dir.path_join("ot_noray_client_%s.trace" % label)
	for path in [host_trace, client_trace]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	var full_host_args: Array = ["--headless", "--path", project_dir, "--script", "res://tests/test_noray_transport_network.gd", "--", "--host-test", "--room-file=" + room_file, "--result-file=" + host_result, "--trace=" + host_trace]
	full_host_args.append_array(host_args)
	var full_client_args: Array = ["--headless", "--path", project_dir, "--script", "res://tests/test_noray_transport_network.gd", "--", "--client-test", "--room-file=" + room_file, "--result-file=" + client_result, "--trace=" + client_trace]
	full_client_args.append_array(client_args)
	var host_pid := OS.create_process(godot, PackedStringArray(full_host_args))
	OS.delay_msec(700)
	var client_pid := OS.create_process(godot, PackedStringArray(full_client_args))
	var deadline := Time.get_ticks_msec() + int(timeout * 1000.0)
	while Time.get_ticks_msec() < deadline:
		if FileAccess.file_exists(host_result) and FileAccess.file_exists(client_result):
			break
		OS.delay_msec(100)
	var passed := false
	if FileAccess.file_exists(host_result) and FileAccess.file_exists(client_result):
		passed = FileAccess.get_file_as_string(host_result).strip_edges() == "0" and FileAccess.get_file_as_string(client_result).strip_edges() == "0"
	else:
		push_error("NORAY ORCHESTRATOR: %s timed out" % label)
	for pid in [host_pid, client_pid]:
		if pid > 0 and OS.is_process_running(pid):
			OS.kill(pid)
	if not passed:
		for trace_path in [temp_dir.path_join("ot_noray_host_%s.trace" % label), temp_dir.path_join("ot_noray_client_%s.trace" % label)]:
			if FileAccess.file_exists(trace_path):
				push_error("TRACE %s:\n%s" % [trace_path.get_file(), FileAccess.get_file_as_string(trace_path)])
	print("NORAY SCENARIO %s: %s" % [label, "PASS" if passed else "FAIL"])
	return passed

func _start_mock(force_relay: bool) -> int:
	var python := OS.get_environment("PYTHON")
	if python.is_empty():
		python = "python"
	var args: Array = ["tools/mock_noray_server.py"]
	if force_relay:
		args.append("--force-relay")
	var pid := OS.create_process(python, PackedStringArray(args))
	if not _wait_tcp(8890, 6.0):
		push_error("NORAY ORCHESTRATOR: mock Noray server did not start")
	return pid

func _run_orchestrator() -> void:
	var ok := true
	var mock_pid := _start_mock(false)
	if mock_pid > 0:
		ok = await _run_network_pair(["--expect-mode=direct"], ["--expect-mode=direct"], "direct", 90.0) and ok
		ok = await _run_network_pair(["--expect-mode=direct", "--scenario=spectator"], ["--expect-mode=direct", "--scenario=spectator", "--online-role=spectator"], "spectator", 90.0) and ok
		ok = await _run_network_pair(["--expect-mode=direct", "--scenario=reconnect"], ["--expect-mode=direct", "--scenario=reconnect"], "reconnect", 100.0) and ok
		if OS.is_process_running(mock_pid):
			OS.kill(mock_pid)
	OS.delay_msec(500)
	if ok:
		mock_pid = _start_mock(true)
		if mock_pid > 0:
			ok = await _run_network_pair(["--expect-mode=relay"], ["--expect-mode=relay"], "relay", 100.0) and ok
			if OS.is_process_running(mock_pid):
				OS.kill(mock_pid)
	print("NORAY TRANSPORT SUITE: ", "PASS" if ok else "FAIL")
	quit(0 if ok else 1)

func run() -> void:
	var host_role: bool = "--host-test" in OS.get_cmdline_user_args()
	var client_role: bool = "--client-test" in OS.get_cmdline_user_args()
	if not host_role and not client_role:
		await _run_orchestrator()
		return
	var room_file := _arg_value("--room-file=", OS.get_temp_dir().path_join("opentabletop_noray_room.txt"))
	var expect_mode := _arg_value("--expect-mode=", "direct")
	var scenario := _arg_value("--scenario=", "player")
	var role := _arg_value("--online-role=", "player")
	result_file = _arg_value("--result-file=", "")
	_trace("role h=%s c=%s scenario=%s" % [str(host_role), str(client_role), scenario])
	_setup_game()
	_trace("setup done")
	if host_role:
		_ensure_mock_server()
		await _unit_checks_async()
		_trace("unit checks done")
		if FileAccess.file_exists(room_file):
			DirAccess.remove_absolute(room_file)
		game.lan_panel.set_online_server("127.0.0.1:8890")
		game._host_online()
		if not await wait_for(func(): return game.mode == "host" and not str(game.network_extensions.online_room_oid).is_empty() and str(game.network_extensions.online_status) == "room_ready", "host room registration", 15.0):
			await _finish(1)
			return
		var oid := str(game.network_extensions.online_room_oid)
		check(oid.begins_with("OT-"), "Host receives a copyable room code: %s" % oid)
		_write_room_file(room_file, oid)
		if scenario == "spectator":
			if not await wait_for(func(): return game.match_session.spectators().size() > 0, "spectator admission", 25.0):
				await _finish(1)
				return
			check(str(game.network_extensions.online_connected_mode) == expect_mode, "Host spectator mode is %s (got %s)" % [expect_mode, str(game.network_extensions.online_connected_mode)])
			print("NORAY HOST SPECTATOR: ", "PASS" if failures == 0 else "FAIL")
			await create_timer(1.0).timeout
			await _finish(0 if failures == 0 else 1)
			return
		if not await wait_for(func(): return game.guest_id != 0, "guest authentication", 25.0):
			await _finish(1)
			return
		check(str(game.network_extensions.online_connected_mode) == expect_mode, "Host transport mode is %s (got %s)" % [expect_mode, str(game.network_extensions.online_connected_mode)])
		if scenario == "reconnect":
			_trace("host reconnect: guest authenticated")
			game._dismiss_home(1, false)
			await create_timer(1.0).timeout
			var state_revision_before := int(game.state.get("revision", -1))
			var drop_peer: int = game.guest_id
			game.session_transport.disconnect_peer(drop_peer)
			_trace("host dropped peer " + str(drop_peer))
			if not await wait_for(func(): return game.guest_id == 0, "host detects online guest drop", 10.0):
				await _finish(1)
				return
			await process_frame
			await process_frame
			_trace("host saw guest drop; banner=" + str(game.lan_status_banner.visible) + " online_active=" + str(game.network_extensions.online_active))
			check(bool(game.network_extensions.online_active) and game.mode == "host", "Host keeps the online room available while the guest reconnects")
			if not await wait_for(func(): return game.guest_id != 0, "online guest reconnect via Room Code", 25.0):
				_trace("host reconnect timeout; online=" + str(game.network_extensions.online_status) + "/" + str(game.network_extensions.online_status_detail) + " status=" + game.status.text)
				await _finish(1)
				return
			_trace("host saw guest reconnect")
			check(int(game.state.get("revision", -1)) == state_revision_before, "State revision unchanged across online reconnect")
			print("NORAY HOST RECONNECT: ", "PASS" if failures == 0 else "FAIL")
			await create_timer(1.0).timeout
			await _finish(0 if failures == 0 else 1)
			return
		# Give the client time to receive the initial snapshot before advancing.
		await create_timer(0.8).timeout
		game._apply_end(1)
		if not await wait_for(func(): return int(game.state.get("turn", 0)) >= 3, "host phase/host command round-trip", 15.0):
			await _finish(1)
			return
		var passed: bool = game.state.units[21].position == Vector2(7, 0) and int(game.state.active) == 1 and int(game.state.turn) == 3
		check(passed, "Host observed guest move + host advance round-trip (turn=%d pos=%s)" % [int(game.state.get("turn", 0)), str(game.state.units[21].position)])
		print("NORAY HOST: ", "PASS" if failures == 0 else "FAIL")
		await create_timer(1.0).timeout
		await _finish(0 if failures == 0 else 1)
		return
	if client_role:
		var oid := ""
		var room_deadline := Time.get_ticks_msec() + 15000
		while oid.is_empty() and Time.get_ticks_msec() < room_deadline:
			oid = _read_room_file(room_file)
			if oid.is_empty():
				await create_timer(0.05).timeout
		if oid.is_empty():
			push_error("NORAY TEST: room file from host not written")
			await _finish(1)
			return
		game.lan_panel.set_online_room_code(oid)
		game._join_online() if role == "player" else game._spectate_online()
		if scenario == "spectator":
			if not await wait_for(func(): return game.network_extensions != null and bool(game.network_extensions.spectator_mode), "spectator admission", 25.0):
				await _finish(1)
				return
			check(str(game.network_extensions.online_connected_mode) == expect_mode, "Spectator transport mode is %s (got %s)" % [expect_mode, str(game.network_extensions.online_connected_mode)])
			check(game.state.get("units", {}).size() > 0, "Spectator receives authoritative snapshot")
			print("NORAY SPECTATOR: ", "PASS" if failures == 0 else "FAIL")
			await create_timer(1.0).timeout
			await _finish(0 if failures == 0 else 1)
			return
		if not await wait_for(func(): return game.status.text == "State synchronized with host.", "client initial snapshot", 25.0):
			await _finish(1)
			return
		check(str(game.network_extensions.online_connected_mode) == expect_mode, "Client transport mode is %s (got %s)" % [expect_mode, str(game.network_extensions.online_connected_mode)])
		if scenario == "reconnect":
			_trace("client initial snapshot received; mode=" + game.mode + " status=" + game.status.text)
			game._dismiss_home(1, false)
			if not await wait_for(func(): return game.mode == "local" and game.reconnect_coordinator.has_target() and game.lan_status_banner.visible and game.lan_status_banner.reconnect_button.visible, "client shows online reconnect banner", 15.0):
				_trace("client banner wait failed: mode=" + game.mode + " has_target=" + str(game.reconnect_coordinator.has_target()) + " banner=" + str(game.lan_status_banner.visible) + " target=" + str(game.reconnect_coordinator.snapshot_target()))
				await _finish(1)
				return
			_trace("client shows reconnect banner; target=" + str(game.reconnect_coordinator.snapshot_target()))
			var target: Dictionary = game.reconnect_coordinator.snapshot_target()
			check(str(target.get("connection_mode", "")) == "noray" and str(target.get("host_oid", "")) == oid, "ReconnectCoordinator records Noray mode, server and host room code")
			game.lan_status_banner.reconnect_button.pressed.emit()
			_trace("client pressed reconnect; online=" + str(game.network_extensions.online_status) + "/" + str(game.network_extensions.online_status_detail) + " status=" + game.status.text)
			if not await wait_for(func(): return game.mode == "client" and game.status.text == "State synchronized with host.", "client reconnects via Room Code", 25.0):
				_trace("client reconnect wait failed: mode=" + game.mode + " online=" + str(game.network_extensions.online_status) + "/" + str(game.network_extensions.online_status_detail) + " status=" + game.status.text)
				await _finish(1)
				return
			_trace("client reconnected")
			check(str(game.network_extensions.online_connected_mode) == expect_mode, "Reconnected transport mode is %s (got %s)" % [expect_mode, str(game.network_extensions.online_connected_mode)])
			_trace("client reconnected state rev=%s units=%d phase=%s" % [str(game.state.get("revision", -1)), game.state.get("units", {}).size(), str(game.state.get("phase", ""))])
			check(game.state.get("units", {}).size() > 0 and game.state.get("units", {}).has(21), "Reconnected client restores authoritative state")
			print("NORAY CLIENT RECONNECT: ", "PASS" if failures == 0 else "FAIL")
			await create_timer(1.0).timeout
			await _finish(0 if failures == 0 else 1)
			return
		game.request_move.rpc_id(1, 21, Vector2(7, 0))
		await create_timer(0.2).timeout
		if int(game.state.get("active", 0)) == 1:
			check(game.state.units[21].position != Vector2(7, 0), "Guest cannot move a host model out of turn")
		if not await wait_for(func(): return int(game.state.get("active", 0)) == 2, "server turn handoff to player 2", 10.0):
			await _finish(1)
			return
		game.request_move.rpc_id(1, 11, Vector2(-7, 0))
		game.request_move.rpc_id(1, 21, Vector2(7, 0))
		if not await wait_for(func(): return game.state.units[21].position == Vector2(7, 0), "guest command envelope round-trip", 10.0):
			await _finish(1)
			return
		var moved: bool = game.state.units[21].position == Vector2(7, 0) and game.state.units[11].position == Vector2(-12, 0)
		check(moved, "Guest move applied and host-only model unchanged")
		game.request_end.rpc_id(1)
		if not await wait_for(func(): return int(game.state.get("turn", 0)) >= 3 and int(game.state.get("active", 0)) == 1, "guest end phase round-trip", 10.0):
			await _finish(1)
			return
		print("NORAY CLIENT: ", "PASS" if failures == 0 else "FAIL")
		await create_timer(1.5).timeout
		await _finish(0 if failures == 0 else 1)
		return
	push_error("Specify --host-test or --client-test")
	await _finish(1)
