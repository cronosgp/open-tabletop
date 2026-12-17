extends SceneTree
## Data-free cross-machine LAN validation suite covering:
## - M11-A LanDiscovery UDP broadcast, ChessClock sync, SocialChannel chat & 3D pings
## - M11-B RpcProtocol v2 negotiation, CommandEnvelope idempotency, live Spectator read-only seat
## - M6 Custom .otmap battlefield rules_hash parity across Host, Client, Spectator & Replay
## - M4 Cold Host Process Restart with missing/forged credential rejection & .otreplay playback

const ArmyCatalog = preload("res://scripts/implemented_army_catalog.gd")
const ArmyProfiles = preload("res://scripts/army_profiles.gd")
const ArmyRoster = preload("res://scripts/army_roster.gd")
const BattlefieldMap = preload("res://scripts/edition_11/battlefield_map.gd")
const BattlefieldValidator = preload("res://scripts/edition_11/battlefield_validator.gd")
const BattlefieldLibrary = preload("res://scripts/battlefield_library.gd")
const CommandEnvelope = preload("res://scripts/network/command_envelope.gd")
const LanInfo = preload("res://scripts/network/lan_connection_info.gd")
const LanDiscovery = preload("res://scripts/network/lan_discovery.gd")
const MatchReplay = preload("res://scripts/match_replay.gd")
const MatchSave = preload("res://scripts/match_save.gd")
const Seat = preload("res://scripts/session_seat.gd")
const UnitActions = preload("res://scripts/edition_11/unit_actions.gd")
const CheckpointBarrier = preload("res://tests/network_checkpoint_barrier.gd")

const P1_LIST_ID := "test-lan-m11-marines"
const P2_LIST_ID := "test-lan-m11-necrons"
const CUSTOM_MAP_NAME := "Citadel Courtyard"
const CUSTOM_MAP_ID := "custom:citadel-courtyard"

var game: Node
var checkpoint_barrier: Node
var role := "client"
var cross_machine_test := false
var require_discovery := false
var protocol_results: Dictionary = {}
var discovery_observed := false
var spectator_done_seen := false
var spectator_chat_seen := false
var failures := 0


func _initialize() -> void:
	call_deferred("run")


func _arg_value(prefix: String, fallback: String = "") -> String:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with(prefix):
			var val := arg.trim_prefix(prefix).strip_edges()
			if not val.is_empty():
				return val
	return fallback


func requested_host_address() -> String:
	return _arg_value("--host-address=", "127.0.0.1")


func requested_port() -> int:
	var raw := _arg_value("--port=", str(LanInfo.DEFAULT_PORT))
	return clampi(int(raw), LanInfo.MIN_PORT, LanInfo.MAX_PORT) if raw.is_valid_int() else LanInfo.DEFAULT_PORT


func requested_export_replay() -> String:
	return _arg_value("--export-replay=", "user://matches/lan-m11-test.otreplay")


func _fail(msg: String) -> void:
	push_error("LAN M11 [%s]: %s" % [role, msg])
	failures += 1


func wait_for(predicate: Callable, label: String, timeout: float = 30.0) -> bool:
	var effective := maxf(timeout, 90.0) if cross_machine_test else timeout
	var deadline := Time.get_ticks_msec() + int(effective * 1000.0)
	var last_trace := ""
	while Time.get_ticks_msec() < deadline:
		if predicate.call():
			return true
		var cur_status := str(game.status.text) if (game != null and is_instance_valid(game) and game.status != null) else ""
		var cur_trace := "%s|%s|%d|%s" % [str(game.mode if game != null else ""), str(game.state.get("phase", "") if game != null else ""), int(game.state.get("revision", -1) if game != null else -1), cur_status]
		if cur_trace != last_trace:
			last_trace = cur_trace
			print("WAIT_TRACE [%s] (%s): %s" % [role, label, cur_trace])
		await create_timer(0.05).timeout
	var status_txt := str(game.status.text) if (game != null and is_instance_valid(game) and game.status != null) else ""
	var rev := int(game.state.get("revision", -1)) if (game != null and is_instance_valid(game)) else -1
	_fail("Timeout waiting for %s (mode=%s rev=%d status=%s)" % [label, str(game.mode if game != null else "none"), rev, status_txt])
	return false


func _build_custom_map() -> Dictionary:
	var custom := BattlefieldMap.new_blank(CUSTOM_MAP_NAME, "hammer-and-anvil", "rotational_180")
	custom.objects = [
		{"uid": "obj-001", "catalog_id": "ruin-l-medium", "position": [-10.0, 0.0], "rotation_deg": 0, "label": "West Citadel", "visual_style": "forged_iron"},
		{"uid": "obj-002", "catalog_id": "ruin-l-medium", "position": [10.0, 0.0], "rotation_deg": 180, "label": "East Citadel", "visual_style": "forged_iron"},
		{"uid": "obj-003", "catalog_id": "barricade-low-4x2", "position": [0.0, 12.0], "rotation_deg": 0, "label": "North Barricade", "visual_style": "imperial_stone"},
		{"uid": "obj-004", "catalog_id": "barricade-low-4x2", "position": [0.0, -12.0], "rotation_deg": 180, "label": "South Barricade", "visual_style": "imperial_stone"},
	]
	return custom


func _configure_game(as_host_with_custom_map: bool, start_saved_mode: bool = true) -> String:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	checkpoint_barrier = CheckpointBarrier.new()
	checkpoint_barrier.name = "NetworkCheckpointBarrier"
	checkpoint_barrier.game = game
	root.add_child(checkpoint_barrier)

	protocol_results.clear()
	spectator_done_seen = false
	spectator_chat_seen = false
	game.network_extensions.protocol_negotiated.connect(func(peer_id: int, res: Dictionary):
		protocol_results[peer_id] = res.duplicate(true)
	)
	game.network_extensions.social_chat_received.connect(func(entry: Dictionary):
		var txt := str(entry.get("text", ""))
		if txt == "SPECTATOR_HELLO":
			spectator_chat_seen = true
		elif txt == "SPECTATOR_CHECK_DONE":
			spectator_done_seen = true
	)

	game.auto_models.button_pressed = false
	game.saved_training_consent.button_pressed = true
	for option in [
		game.defender_choice, game.equipment_choice,
		game.reroll_choice, game.attack_reroll_choice,
		game.save_reroll_choice, game.damage_reroll_choice, game.hazard_reroll_choice,
		game.escape_reroll_choice, game.count_reroll_choice, game.objective_secured_choice,
		game.implacable_eradication_choice, game.hail_of_bolts_choice,
		game.oath_of_moment_choice, game.checked_rosters_choice,
	]:
		option.button_pressed = false
	game.unit_abilities_choice.button_pressed = true
	game.combat_doctrines_choice.button_pressed = true
	game.reanimation_protocols_choice.button_pressed = true
	game.awakened_dynasty_choice.button_pressed = true
	game.stratagem_choice.button_pressed = true
	game.official_mission_choice.button_pressed = true
	game.marine_detachment_choice.select(0)
	game.marine_detachment_choice_p2.select(0)
	game.lan_panel.set_port(requested_port())
	game.address.text = requested_host_address()

	var expected_map_hash := ""
	if as_host_with_custom_map:
		var custom := _build_custom_map()
		var val := BattlefieldValidator.validate(custom)
		if not bool(val.get("valid", false)):
			_fail("Custom battlefield validation failed: %s" % str(val.get("errors", [])))
			return ""
		expected_map_hash = str(val.get("rules_hash", ""))
		var save_res := BattlefieldLibrary.save_map(custom, "user://battlefields")
		if not str(save_res.get("error", "")).is_empty():
			_fail("Failed saving custom map: %s" % str(save_res.get("error", "")))
			return ""
		game._refresh_official_terrain_choices()
		game._select_official_terrain_layout(CUSTOM_MAP_ID)

	if start_saved_mode:
		var catalog := ArmyCatalog.new()
		var cat_err := catalog.select_edition("11e")
		if not cat_err.is_empty():
			_fail("Catalog open failed: %s" % cat_err)
			catalog.free()
			return ""
		var marines := ArmyRoster.new_list("11e", "Space Marines", "incursion", 1000)
		marines.id = P1_LIST_ID
		marines.name = "LAN M11 Marines"
		marines.entries.append(ArmyRoster.entry(catalog.lookup("40kdc:11e:adeptus-astartes:captain"), 0, 1))
		marines.entries.append(ArmyRoster.entry(catalog.lookup("40kdc:11e:adeptus-astartes:intercessor-squad"), 0, 1))
		marines.warlord_model_id = ArmyRoster.model_instance_id(marines.entries[0], 0, 0)
		var necrons := ArmyRoster.new_list("11e", "Necrons", "incursion", 1000)
		necrons.id = P2_LIST_ID
		necrons.name = "LAN M11 Necrons"
		necrons.entries.append(ArmyRoster.entry(catalog.lookup("40kdc:11e:necrons:royal-warden"), 0, 1))
		necrons.entries.append(ArmyRoster.entry(catalog.lookup("40kdc:11e:necrons:necron-warriors"), 0, 1))
		necrons.warlord_model_id = ArmyRoster.model_instance_id(necrons.entries[0], 0, 0)
		catalog.free()
		var profile_path := ProjectSettings.globalize_path("user://lan-m11-profiles-%d.json" % OS.get_process_id())
		game.army_builder.store = ArmyProfiles.new(profile_path)
		game.army_builder.store.data.profiles[0].lists = [marines, necrons]
		game._refresh_army_choices()
		game._start_saved_match(false)
	return expected_map_hash


func _teardown_game() -> void:
	if checkpoint_barrier != null and is_instance_valid(checkpoint_barrier):
		checkpoint_barrier.game = null
		checkpoint_barrier.set_process(false)
		checkpoint_barrier.queue_free()
		checkpoint_barrier = null
	if game != null and is_instance_valid(game):
		game.multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
		game.queue_free()
		await game.tree_exited
		await process_frame
		game = null


func _finish(code: int) -> void:
	await _teardown_game()
	quit(code)


func _select_reference_list(owner: int) -> bool:
	var wanted := P1_LIST_ID if owner == 1 else P2_LIST_ID
	var picker: OptionButton = game.saved_army_pickers[owner]
	for index in range(picker.item_count):
		var item: Variant = picker.get_item_metadata(index)
		if item is Dictionary and str(item.get("id", "")) == wanted:
			game._network_army_selected(index)
			return true
	return false


func _find_choice(owner: int, action_name: String) -> Dictionary:
	for choice: Dictionary in game.Combat.unit_choices(game.state, owner):
		if str(choice.get("action", "")) == action_name:
			return choice
	return {}


func _submit_host_choice(action_name: String) -> bool:
	var choice := _find_choice(1, action_name)
	if choice.is_empty():
		_fail("Host could not find choice '%s' in stage=%s" % [action_name, str(game.state.get("mission", {}).get("stage", ""))])
		return false
	var rev: int = int(game.state.revision)
	var payload: Dictionary = game.MainScreenFlow.unit_choice_payload(game, choice)
	game._apply_unit_action(1, payload, Vector2.ZERO, rev)
	if int(game.state.revision) <= rev:
		_fail("Host action '%s' did not advance revision (%d)" % [action_name, rev])
		return false
	return true


func _has_chat(needle: String) -> bool:
	if game == null or game.network_extensions == null:
		return false
	for m: Dictionary in game.network_extensions.social_channel.messages():
		if str(m.get("text", "")) == needle:
			return true
	return false


func _has_ping(caption: String) -> bool:
	if game == null or game.network_extensions == null:
		return false
	for p: Dictionary in game.network_extensions.social_channel.active_pings():
		if str(p.get("caption", "")) == caption:
			return true
	return false


func _probe_join_until_connected_or_rejected(max_attempts: int = 8) -> bool:
	for attempt in range(max_attempts):
		game._join()
		if not await wait_for(func():
			return game.mode == "client" and game.status.text == "State synchronized with host." or (game.mode == "local" and attempt >= 0 and game.status.text != "Connecting…"),
			"join probe attempt %d" % attempt, 25.0):
			return false
		if game.mode == "client":
			return true
		if game.status.text != "Connection failed.":
			return false
		await create_timer(1.5).timeout
	return game.mode == "client"


func _run_host() -> void:
	if "--restored-host" in OS.get_cmdline_user_args():
		await _run_restored_host()
		return
	if not MatchSave.existing_slots().is_empty():
		_fail("Run the host fixture with an isolated Godot profile and empty save slots.")
		await _finish(1)
		return

	var expected_map_hash := _configure_game(true, true)
	if expected_map_hash.is_empty():
		await _finish(1)
		return

	# Enable ChessClock preset (15 minutes) before hosting.
	game.lan_panel.clock_preset_changed.emit(15.0)
	game._host()
	if game.mode != "host":
		_fail("Host failed to start on UDP port %d: %s" % [requested_port(), game.status.text])
		await _finish(1)
		return

	if not await wait_for(func(): return game.guest_id != 0, "guest connection", 180.0):
		await _finish(1)
		return
	if not await wait_for(func():
		var r: Dictionary = protocol_results.get(game.guest_id, {})
		return bool(r.get("ok", false)) and int(r.get("version", 0)) == 2,
		"RpcProtocol v2 negotiation with guest", 30.0):
		await _finish(1)
		return

	if not _select_reference_list(1):
		_fail("Host cannot select current Space Marines reference list.")
		await _finish(1)
		return
	game._submit_saved_army()

	if not await wait_for(func(): return game.state.get("phase", "") == "deployment", "both lists admitted", 60.0):
		await _finish(1)
		return
	if str(game.state.get("terrain", {}).get("id", "")) != CUSTOM_MAP_ID or str(game.state.get("match_manifest", {}).get("battlefield_rules_hash", "")) != expected_map_hash:
		_fail("Host state missing expected custom battlefield id/hash.")
		await _finish(1)
		return

	# Spawn the Spectator as a child process (verify.py only launches
	# host/client pairs; the SSH suite launches all three externally).
	var spec_log_path := ProjectSettings.globalize_path("res://.tools/lan-m11-spectator-%d.engine.log" % OS.get_process_id())
	DirAccess.make_dir_recursive_absolute(spec_log_path.get_base_dir())
	var spec_args: Array[String] = [
		"--headless",
		"--path", ProjectSettings.globalize_path("res://"),
		"--log-file", spec_log_path,
		"--script", "res://tests/test_lan_m11_and_replay_network.gd",
		"--",
		"--spectator-test",
		"--port=%d" % requested_port(),
		"--host-address=%s" % requested_host_address(),
	]
	var spec_pid := OS.create_process(OS.get_executable_path(), spec_args)
	if spec_pid <= 0:
		_fail("Failed to spawn spectator child process.")
		await _finish(1)
		return

	# Wait for Spectator admission + social & clock roundtrip.
	if not await wait_for(func(): return game.match_session.spectators().size() >= 1, "spectator admission", 90.0):
		await _finish(1)
		return
	game.network_extensions.sync_clock_to_peers(game)
	game.m11_session.send_chat(game, "HOST_CHAT_PING_CHECK")
	game.m11_session.send_ping(game, Vector3(2.0, 0.0, -3.0), "target", "Alpha")

	if not await wait_for(func(): return _has_chat("CLIENT_CHAT_PING_CHECK") and _has_ping("Bravo"), "client chat & ping on host", 60.0):
		await _finish(1)
		return
	if not await wait_for(func(): return spectator_chat_seen and spectator_done_seen, "spectator chat & completion barrier", 60.0):
		await _finish(1)
		return
	if _has_ping("FORBIDDEN_PING"):
		_fail("Spectator ping was accepted when it must be blocked.")
		await _finish(1)
		return

	# Seed RNG deterministically so mission-roles awards roll_winner == 2 (Client).
	var probe := RandomNumberGenerator.new()
	for seed_val in range(10000):
		probe.seed = seed_val
		probe.randi_range(1, 6) # terrain die
		var p1 := probe.randi_range(1, 6)
		var p2 := probe.randi_range(1, 6)
		if p2 > p1:
			game.rng.seed = seed_val
			break

	if not _submit_host_choice("mission-terrain") or not _submit_host_choice("mission-roles"):
		await _finish(1)
		return

	# Client submits mission-side via CommandEnvelope twice (same token -> idempotent).
	if not await wait_for(func(): return str(game.state.get("mission", {}).get("stage", "")) == "battle-ready", "client CommandEnvelope mission-side", 45.0):
		await _finish(1)
		return
	checkpoint_barrier.expect("after-idem-envelope", game.state)
	if not await wait_for(func(): return checkpoint_barrier.arrived, "client verifies idempotent CommandEnvelope state", 45.0):
		await _finish(1)
		return
	checkpoint_barrier.release_guest()
	if not _submit_host_choice("mission-ready"):
		await _finish(1)
		return

	# Wait for Client to verify post-CommandEnvelope snapshot before cold host restart.
	checkpoint_barrier.expect("pre-cold-restart", game.state)
	if not await wait_for(func(): return checkpoint_barrier.arrived, "client verifies pre-cold-restart state", 45.0):
		await _finish(1)
		return
	var saved_slot := int(game.active_save_slot)
	var save_err := str(game._save_snapshot())
	if not save_err.is_empty():
		_fail("Host failed saving snapshot before cold restart: %s" % save_err)
		await _finish(1)
		return

	checkpoint_barrier.release_guest()
	await create_timer(0.4).timeout
	await _teardown_game()
	await create_timer(0.4).timeout

	var log_path := ProjectSettings.globalize_path("res://.tools/lan-m11-restored-host-%d.engine.log" % OS.get_process_id())
	DirAccess.make_dir_recursive_absolute(log_path.get_base_dir())
	var args: Array[String] = [
		"--headless",
		"--path", ProjectSettings.globalize_path("res://"),
		"--log-file", log_path,
		"--script", "res://tests/test_lan_m11_and_replay_network.gd",
		"--",
		"--host-test",
		"--restored-host",
		"--saved-slot=%d" % saved_slot,
		"--port=%d" % requested_port(),
		"--host-address=%s" % requested_host_address(),
		"--export-replay=%s" % requested_export_replay(),
	]
	if cross_machine_test:
		args.append("--cross-machine-test")

	var pid := OS.create_process(OS.get_executable_path(), args)
	if pid <= 0:
		_fail("Failed to spawn cold-restarted host child process.")
		quit(1)
		return
	var deadline := Time.get_ticks_msec() + 180000
	while OS.is_process_running(pid) and Time.get_ticks_msec() < deadline:
		await create_timer(0.2).timeout
	if OS.is_process_running(pid):
		OS.kill(pid)
		_fail("Cold-restarted host child timed out.\n%s" % (FileAccess.get_file_as_string(log_path) if FileAccess.file_exists(log_path) else ""))
		quit(1)
		return
	var log_text := FileAccess.get_file_as_string(log_path) if FileAccess.file_exists(log_path) else ""
	print(log_text)
	if not log_text.contains("LAN M11 RESTORED HOST: PASS"):
		_fail("Cold-restarted host did not pass.")
		quit(1)
		return
	quit(0)


func _run_restored_host() -> void:
	var saved_slot := int(_arg_value("--saved-slot=", "1"))
	var expected_map_hash := str(_configure_game(true, false))
	if expected_map_hash.is_empty():
		await _finish(1)
		return
	if not game._set_active_save_slot(saved_slot):
		_fail("Restored host could not select save slot %d" % saved_slot)
		await _finish(1)
		return
	var saved := MatchSave.read(game.match_save_path)
	if saved.has("error"):
		_fail("Restored host failed reading save slot: %s" % str(saved.error))
		await _finish(1)
		return
	game._load_match(true)
	if game.mode != "host" or not game.resume_succeeded:
		_fail("Restored host failed entering host mode: %s" % game.status.text)
		await _finish(1)
		return
	if game.state != saved.state or game.host_session != saved.session:
		_fail("Restored host state/session mismatch.")
		await _finish(1)
		return

	if not await wait_for(func(): return game.guest_id != 0, "authorized guest reconnect after cold host restart", 150.0):
		await _finish(1)
		return
	if not await wait_for(func(): return str(game.state.get("mission", {}).get("stage", "")) == "formations", "guest post-restart CommandEnvelope mission-ready", 60.0):
		await _finish(1)
		return
	var host_setup_deadline := Time.get_ticks_msec() + (45000 if cross_machine_test else 10000)
	while Time.get_ticks_msec() < host_setup_deadline:
		if str(game.state.get("mission", {}).get("stage", "")) != "formations":
			break
		if game.Combat.UnitActions.setup_actor(game.state) == 1:
			if not _find_choice(1, "setup-done").is_empty():
				if not _submit_host_choice("setup-done"):
					await _finish(1)
					return
			elif not _find_choice(1, "warlord").is_empty():
				if not _submit_host_choice("warlord"):
					await _finish(1)
					return
		await create_timer(0.1).timeout
	if not await wait_for(func(): return game.Combat.UnitActions.setup_actor(game.state) <= 0 and not game.Combat.Mission.secret_formations(game.state), "both sides finish formations", 60.0):
		await _finish(1)
		return

	var replay_out := requested_export_replay()
	var rep_res := MatchReplay.export_from_journal(game.journal, replay_out, replay_out.get_base_dir())
	if not str(rep_res.get("error", "")).is_empty():
		_fail("Replay export failed: %s" % str(rep_res.get("error", "")))
		await _finish(1)
		return

	checkpoint_barrier.expect("completed-m11", game.state)
	if not await wait_for(func(): return checkpoint_barrier.arrived, "client confirms final state after cold restart", 60.0):
		await _finish(1)
		return
	var final_hash := CheckpointBarrier.digest(game.state)
	checkpoint_barrier.release_guest()
	await create_timer(1.0).timeout
	print("REPLAY_EXPORTED: %s" % ProjectSettings.globalize_path(replay_out))
	print("LAN M11 RESTORED HOST: PASS; revision=%d; map_hash=%s" % [int(game.state.revision), expected_map_hash])
	print("FINAL STATE SHA-256 (canonical): %s" % final_hash)
	await _finish(0)


func _run_client() -> void:
	_configure_game(false, true)
	# 1. Real LAN discovery scan on UDP 24562 before joining.
	game.m11_session.scan_lan_hosts(game)
	var disco_deadline := Time.get_ticks_msec() + 5000
	while Time.get_ticks_msec() < disco_deadline:
		var found: Array[Dictionary] = game.network_extensions.lan_discovery.poll()
		for h: Dictionary in found:
			if int(h.get("port", 0)) == requested_port():
				discovery_observed = true
				print("DISCOVERY_BEACON_OBSERVED: address=%s port=%d mission=%s" % [str(h.get("address", "")), int(h.get("port", 0)), str(h.get("mission", ""))])
				break
		if discovery_observed:
			break
		await create_timer(0.15).timeout
	game.network_extensions.lan_discovery.stop_listening()
	if require_discovery and not discovery_observed:
		_fail("Required UDP 24562 LAN discovery beacon was not observed from host.")
		await _finish(1)
		return
	print("LAN_DISCOVERY_STATUS: observed=%s" % str(discovery_observed))

	# 2. Join Host & verify RpcProtocol v2 + custom battlefield parity.
	game._join()
	if not await wait_for(func(): return game.mode == "client" and game.status.text == "State synchronized with host.", "client initial sync", 30.0):
		await _finish(1)
		return
	if not await wait_for(func():
		var r: Dictionary = protocol_results.get(1, {})
		return bool(r.get("ok", false)) and int(r.get("version", 0)) == 2 and "command-envelope-v1" in r.get("capabilities", []) and "spectator-seat-v1" in r.get("capabilities", []),
		"RpcProtocol v2 negotiation on client", 30.0):
		await _finish(1)
		return

	if not _select_reference_list(2):
		_fail("Client cannot select reference list.")
		await _finish(1)
		return
	game._submit_saved_army()

	if not await wait_for(func(): return game.state.get("phase", "") == "deployment", "client enters deployment", 60.0):
		await _finish(1)
		return
	var map_hash := str(game.state.get("match_manifest", {}).get("battlefield_rules_hash", ""))
	if str(game.state.get("terrain", {}).get("id", "")) != CUSTOM_MAP_ID or map_hash.is_empty():
		_fail("Client did not receive valid custom battlefield rules_hash.")
		await _finish(1)
		return

	# 3. Verify ChessClock + SocialChannel sync, then reply with client chat & 3D ping.
	if not await wait_for(func(): return game.network_extensions.chess_clock.enabled and game.combat_hud.clock_label.visible, "client ChessClock sync", 60.0):
		await _finish(1)
		return
	if not await wait_for(func(): return _has_chat("HOST_CHAT_PING_CHECK") and _has_ping("Alpha"), "host chat & ping on client", 60.0):
		await _finish(1)
		return
	game.m11_session.send_chat(game, "CLIENT_CHAT_PING_CHECK")
	game.m11_session.send_ping(game, Vector3(-4.0, 0.0, 1.0), "alert", "Bravo")

	# 4. Wait for P2 mission-side stage, send CommandEnvelope TWICE with same token -> idempotency!
	if not await wait_for(func(): return str(game.state.get("mission", {}).get("stage", "")) == "roles-choice", "client roles-choice stage", 60.0):
		await _finish(1)
		return
	var side_choice := _find_choice(2, "mission-side")
	if side_choice.is_empty():
		_fail("Client missing mission-side choice.")
		await _finish(1)
		return
	var rev_before_env := int(game.state.revision)
	var side_payload: Dictionary = game.MainScreenFlow.unit_choice_payload(game, side_choice)
	var env := CommandEnvelope.create(2, rev_before_env, {"kind": "select-unit-choice", "choice": side_payload, "revision": rev_before_env}, "lan-m11-idem-side")
	game.network_extensions.request_command_envelope.rpc_id(1, env)
	game.network_extensions.request_command_envelope.rpc_id(1, env)
	if not await wait_for(func(): return str(game.state.get("mission", {}).get("stage", "")) == "battle-ready", "CommandEnvelope mission-side applied", 45.0):
		await _finish(1)
		return
	await create_timer(0.35).timeout
	if int(game.state.revision) != rev_before_env + 1:
		_fail("Duplicate CommandEnvelope advanced revision twice (%d -> %d)." % [rev_before_env, int(game.state.revision)])
		await _finish(1)
		return
	checkpoint_barrier.arrive("after-idem-envelope", game.state)
	if not await wait_for(func(): return checkpoint_barrier.released == "after-idem-envelope", "host ack after-idem-envelope", 45.0):
		await _finish(1)
		return

	if not await wait_for(func(): return game.state.get("mission", {}).get("battle_ready", {}).has(1) or game.state.get("mission", {}).get("battle_ready", {}).has("1"), "host mission-ready before cold restart", 45.0):
		await _finish(1)
		return
	checkpoint_barrier.arrive("pre-cold-restart", game.state)
	if not await wait_for(func(): return checkpoint_barrier.released == "pre-cold-restart", "host ack pre-cold-restart", 45.0):
		await _finish(1)
		return

	# Save valid Seat credentials before cold-restart intruder probes.
	var seats: Dictionary = Seat.credentials().seats
	if seats.size() != 1:
		_fail("Expected exactly 1 saved guest seat credential, got %d" % seats.size())
		await _finish(1)
		return
	var seat_id := str(seats.keys()[0])
	var valid_token := str(seats[seat_id])
	var pre_restart_rev := int(game.state.revision)

	game._offline("Cold host restart recovery probe")
	await _teardown_game()
	await create_timer(2.0).timeout
	# Wait for the cold-restarted host process to bind ENet (wake early via LanDiscovery if observed).
	if discovery_observed:
		var boot_disco := LanDiscovery.new()
		root.add_child(boot_disco)
		boot_disco.start_listening()
		var boot_deadline := Time.get_ticks_msec() + 20000
		var restarted_seen := false
		while Time.get_ticks_msec() < boot_deadline:
			for h: Dictionary in boot_disco.poll():
				if int(h.get("port", 0)) == requested_port():
					restarted_seen = true
					break
			if restarted_seen:
				break
			await create_timer(0.2).timeout
		boot_disco.stop_listening()
		boot_disco.queue_free()
		await create_timer(0.5).timeout
	else:
		await create_timer(15.0).timeout

	# Probe A: Missing credential must be rejected by restored host.
	if not Seat.Save.write({}, {}, 0, {}, Seat.PATH).is_empty():
		_fail("Could not clear Seat credentials for intruder probe.")
		quit(1)
		return
	_configure_game(false, true)
	for _probe_a in range(10):
		game._join()
		if not await wait_for(func(): return game.mode == "local" or game.status.text == "State synchronized with host.", "missing credential probe", 45.0):
			await _finish(1)
			return
		if game.mode == "client":
			_fail("Guest without seat credential was admitted by restored host.")
			await _finish(1)
			return
		if game.status.text != "Connection failed.":
			break
		await create_timer(1.5).timeout
	if int(game.state.get("revision", 0)) != 0:
		_fail("Rejected missing-credential client mutated state revision.")
		await _finish(1)
		return
	await _teardown_game()
	await create_timer(0.4).timeout

	# Probe B: Forged credential must be rejected by restored host.
	if not Seat.remember(seat_id, Seat.secret()).is_empty():
		_fail("Could not write forged seat credential.")
		quit(1)
		return
	_configure_game(false, true)
	game._join()
	if not await wait_for(func(): return game.mode == "local", "forged credential rejection", 30.0):
		await _finish(1)
		return
	if int(game.state.get("revision", 0)) != 0:
		_fail("Rejected forged-credential client mutated state revision.")
		await _finish(1)
		return
	await _teardown_game()
	await create_timer(0.4).timeout

	# Probe C: Restore valid credential, rejoin restored host, verify exact state & execute final CommandEnvelope.
	if not Seat.remember(seat_id, valid_token).is_empty():
		_fail("Could not restore valid seat credential.")
		quit(1)
		return
	_configure_game(false, true)
	if not await _probe_join_until_connected_or_rejected(8):
		_fail("Valid credential failed reconnecting to cold-restarted host: %s" % game.status.text)
		await _finish(1)
		return
	if not await wait_for(func(): return int(game.state.get("revision", -1)) == pre_restart_rev, "rejoined pre-restart revision", 45.0):
		await _finish(1)
		return
	if str(game.state.get("match_manifest", {}).get("battlefield_rules_hash", "")) != map_hash:
		_fail("Rejoined state lost custom battlefield rules_hash.")
		await _finish(1)
		return

	game.request_history_page.rpc_id(1, 0)
	if not await wait_for(func(): return game.history_panel.total > 0, "authorized history page after cold restart", 30.0):
		await _finish(1)
		return

	var ready_choice := _find_choice(2, "mission-ready")
	if ready_choice.is_empty():
		_fail("Client missing mission-ready choice after cold restart.")
		await _finish(1)
		return
	var ready_payload: Dictionary = game.MainScreenFlow.unit_choice_payload(game, ready_choice)
	var ready_env := CommandEnvelope.create(2, pre_restart_rev, {"kind": "select-unit-choice", "choice": ready_payload, "revision": pre_restart_rev}, "lan-m11-ready-after-restart")
	game.network_extensions.request_command_envelope.rpc_id(1, ready_env)
	if not await wait_for(func(): return str(game.state.get("mission", {}).get("stage", "")) == "formations", "client post-restart CommandEnvelope mission-ready", 45.0):
		await _finish(1)
		return
	var _setup_step := 0
	var client_setup_deadline := Time.get_ticks_msec() + (45000 if cross_machine_test else 10000)
	while Time.get_ticks_msec() < client_setup_deadline:
		if game.Combat.UnitActions.setup_actor(game.state) <= 0:
			break
		if game.Combat.UnitActions.setup_actor(game.state) == 2:
			var sc := _find_choice(2, "setup-done")
			if sc.is_empty():
				sc = _find_choice(2, "warlord")
			if not sc.is_empty():
				var srev := int(game.state.revision)
				var spayload: Dictionary = game.MainScreenFlow.unit_choice_payload(game, sc)
				var senv := CommandEnvelope.create(2, srev, {"kind": "select-unit-choice", "choice": spayload, "revision": srev}, "lan-m11-setup-%d-%d" % [_setup_step, srev])
				game.network_extensions.request_command_envelope.rpc_id(1, senv)
				_setup_step += 1
				if not await wait_for(func(): return int(game.state.revision) > srev, "client setup step %d" % _setup_step, 30.0):
					await _finish(1)
					return
		await create_timer(0.1).timeout
	if not await wait_for(func(): return game.Combat.UnitActions.setup_actor(game.state) <= 0 and not game.Combat.Mission.secret_formations(game.state), "client sees formations complete", 45.0):
		await _finish(1)
		return

	checkpoint_barrier.arrive("completed-m11", game.state)
	if not await wait_for(func(): return checkpoint_barrier.released == "completed-m11", "host confirms final state", 60.0):
		await _finish(1)
		return
	var final_hash := CheckpointBarrier.digest(game.state)
	print("LAN M11 CLIENT: PASS; revision=%d; map_hash=%s; discovery=%s" % [int(game.state.revision), map_hash, str(discovery_observed)])
	print("FINAL STATE SHA-256 (canonical): %s" % final_hash)
	await _finish(0)


func _run_spectator() -> void:
	_configure_game(false, false)
	for attempt in range(12):
		if not game.network_extensions.spectator_mode:
			game.m11_session.join_as_spectator(game)
		var deadline := Time.get_ticks_msec() + 10000
		while Time.get_ticks_msec() < deadline:
			if game.network_extensions.spectator_mode:
				break
			if game.mode == "local" and game.status.text == "Connection failed.":
				break
			await create_timer(0.1).timeout
		if game.network_extensions.spectator_mode:
			break
		await create_timer(1.5).timeout

	if not game.network_extensions.spectator_mode:
		_fail("Spectator failed to be admitted by host.")
		await _finish(1)
		return
	if not await wait_for(func(): return game.state.get("phase", "") == "deployment", "spectator deployment snapshot", 90.0):
		await _finish(1)
		return
	if game._local_player() != 0 or not game.combat_hud.spectator_mode:
		_fail("Spectator HUD/seat isolation not active (local_player=%d hud=%s)." % [game._local_player(), str(game.combat_hud.spectator_mode)])
		await _finish(1)
		return
	if str(game.state.get("terrain", {}).get("id", "")) != CUSTOM_MAP_ID:
		_fail("Spectator snapshot missing custom battlefield id.")
		await _finish(1)
		return

	# Check ChessClock + Host & Client social events.
	if not await wait_for(func(): return game.network_extensions.chess_clock.enabled and game.combat_hud.clock_label.visible, "spectator ChessClock sync", 60.0):
		await _finish(1)
		return
	if not await wait_for(func(): return _has_chat("HOST_CHAT_PING_CHECK") and _has_ping("Alpha"), "spectator observes host chat & ping", 60.0):
		await _finish(1)
		return
	if not await wait_for(func(): return _has_chat("CLIENT_CHAT_PING_CHECK") and _has_ping("Bravo"), "spectator observes client chat & ping", 60.0):
		await _finish(1)
		return

	# Verify Spectator read-only command rejection & ping rejection, while chat succeeds.
	var rev_before := int(game.state.revision)
	game.request_end.rpc_id(1, rev_before)
	game.network_extensions.request_command_envelope.rpc_id(1, CommandEnvelope.create(2, rev_before, {"kind": "advance-phase"}, "spec-forged"))
	game.network_extensions.request_social_event.rpc_id(1, {"kind": "ping", "pos": Vector3(1.0, 0.0, 1.0), "ping_kind": "alert", "caption": "FORBIDDEN_PING"})
	game.m11_session.send_chat(game, "SPECTATOR_HELLO")
	await create_timer(0.5).timeout
	if int(game.state.revision) != rev_before:
		_fail("Spectator forged command mutated match revision!")
		await _finish(1)
		return
	if _has_ping("FORBIDDEN_PING"):
		_fail("Spectator ping was accepted locally!")
		await _finish(1)
		return
	game.m11_session.send_chat(game, "SPECTATOR_CHECK_DONE")
	await create_timer(0.4).timeout
	print("LAN M11 SPECTATOR: PASS; map_id=%s" % str(game.state.get("terrain", {}).get("id", "")))
	await _finish(0)


func _run_verify_replay(replay_path: String) -> void:
	var expected_hash := _arg_value("--expected-hash=", "")
	var hdr := MatchReplay.read_header(replay_path)
	if hdr.has("error"):
		_fail("Replay header invalid: %s" % str(hdr.get("error", "")))
		quit(1)
		return
	var replay := MatchReplay.new()
	var load_err := replay.load_bundle(replay_path)
	if not load_err.is_empty():
		_fail("Replay load failed: %s" % load_err)
		quit(1)
		return
	if replay.count() < 2:
		_fail("Expected >= 2 replay steps, got %d" % replay.count())
		quit(1)
		return

	_configure_game(false, false)
	var open_err := str(game._open_replay_file(replay_path))
	if not open_err.is_empty():
		_fail("Failed opening replay in controller: %s" % open_err)
		await _finish(1)
		return
	if not game.replay_controller.active or not game.replay_controls_bar.visible:
		_fail("Replay controller/bar inactive during playback.")
		await _finish(1)
		return
	game.replay_controls_bar.next_button.pressed.emit()
	game.replay_controls_bar.last_button.pressed.emit()
	var playback_hash := CheckpointBarrier.digest(game.state)
	if not expected_hash.is_empty() and playback_hash != expected_hash:
		_fail("Replay playback final hash %s != expected host hash %s" % [playback_hash, expected_hash])
		await _finish(1)
		return
	if str(game.state.get("terrain", {}).get("id", "")) != CUSTOM_MAP_ID:
		_fail("Replay playback missing custom battlefield id.")
		await _finish(1)
		return
	game.replay_controls_bar.prev_button.pressed.emit()
	game.replay_controls_bar.exit_button.pressed.emit()
	if game.replay_controller.active:
		_fail("Replay controller failed to exit cleanly.")
		await _finish(1)
		return
	print("LAN M11 REPLAY PLAYBACK: PASS; entries=%d" % replay.count())
	print("FINAL STATE SHA-256 (canonical): %s" % playback_hash)
	await _finish(0)


func run() -> void:
	cross_machine_test = "--cross-machine-test" in OS.get_cmdline_user_args()
	require_discovery = "--require-discovery" in OS.get_cmdline_user_args()
	var replay_path := _arg_value("--verify-replay=", "")
	if not replay_path.is_empty():
		role = "replay"
		await _run_verify_replay(replay_path)
		return
	if "--host-test" in OS.get_cmdline_user_args():
		role = "host"
		await _run_host()
		return
	if "--spectator-test" in OS.get_cmdline_user_args():
		role = "spectator"
		await _run_spectator()
		return
	role = "client"
	await _run_client()
