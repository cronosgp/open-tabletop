extends SceneTree

const RpcProtocol = preload("res://scripts/network/rpc_protocol.gd")
const CommandEnvelope = preload("res://scripts/network/command_envelope.gd")
const MatchSession = preload("res://scripts/network/match_session.gd")
const ChessClock = preload("res://scripts/network/chess_clock.gd")
const SocialChannel = preload("res://scripts/network/social_channel.gd")
const LanDiscovery = preload("res://scripts/network/lan_discovery.gd")
const SoloAi = preload("res://scripts/ai/solo_ai_controller.gd")
const F = preload("res://tests/all_units_fixture.gd")
const PreparedTraining = preload("res://scripts/edition_11/prepared_training.gd")

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	# 1. M11-B RpcProtocol manifest negotiation
	var host_man := RpcProtocol.local_manifest()
	var peer_man := {
		"protocol_version": 2,
		"min_version": 1,
		"capabilities": ["command-envelope-v1", "idempotency-v1", "spectator-seat-v1"],
	}
	var neg_ok := RpcProtocol.negotiate(host_man, peer_man)
	check(bool(neg_ok.ok) and int(neg_ok.version) == 2 and "command-envelope-v1" in neg_ok.capabilities, "RpcProtocol negotiates matching version and capability intersection")
	var neg_bad := RpcProtocol.negotiate(host_man, {"protocol_version": 99, "min_version": 99})
	check(not bool(neg_bad.ok), "RpcProtocol rejects incompatible version fail-closed")

	# 2. M11-B CommandEnvelope validation & idempotency replay
	var env := CommandEnvelope.create(2, 4, {"kind": "advance-phase", "revision": 4}, "tok-abc-1")
	check(CommandEnvelope.validate(env).is_empty(), "Valid CommandEnvelope passes validation")
	check(not CommandEnvelope.validate({"envelope_version": 9, "seat": 3}).is_empty(), "Invalid CommandEnvelope rejected")
	var ledger := CommandEnvelope.new()
	var exec_count := [0]
	var exec_cb := func(e: Dictionary) -> Dictionary:
		exec_count[0] = int(exec_count[0]) + 1
		return {"error": "", "message": "Applied token " + str(e.token)}
	var r1 := ledger.admit_or_replay(env, exec_cb)
	var r2 := ledger.admit_or_replay(env, exec_cb)
	check(bool(r1.ok) and not bool(r1.replayed) and bool(r2.ok) and bool(r2.replayed) and int(exec_count[0]) == 1, "Duplicate token replays cached outcome with zero re-execution")

	# 3. M11-B MatchSession Spectator seat + read-only command isolation
	var sess := MatchSession.new()
	sess.start_host()
	sess.admit(10)
	check(sess.accepts_guest_command(10), "Admitted Player 2 peer accepted")
	var sp := sess.admit_spectator(25)
	check(bool(sp.ok) and sess.is_spectator(25) and not sess.accepts_guest_command(25), "Spectator admitted as read-only and blocked from commands")
	var sp_dup := sess.admit_spectator(10)
	check(not bool(sp_dup.ok), "Active Player 2 cannot also be admitted as spectator")
	var disc := sess.peer_disconnected(25)
	check(bool(disc.spectator) and not sess.is_spectator(25), "Spectator disconnect cleans spectator list")

	# 4. M11-A ChessClock
	var clock := ChessClock.new()
	clock.configure(10.0, 5.0, true)
	clock.start(1)
	clock.tick(12.0)
	check(clock.formatted_time(1) == "09:48", "ChessClock ticks Player 1 down accurately")
	clock.sync_active_actor(2) # Reaction or turn handoff credits 5s increment to P1
	check(absf(float(clock.remaining_seconds[1]) - 593.0) < 0.01 and clock.active_player == 2, "ChessClock switches actor and adds increment")
	clock.pause()
	clock.tick(50.0)
	check(absf(float(clock.remaining_seconds[2]) - 600.0) < 0.01, "Paused clock does not tick")
	clock.resume()
	clock.tick(605.0)
	check(clock.flagged_player == 2 and not clock.running, "ChessClock flags player when time expires")

	# 5. M11-A SocialChannel chat + 3D board pings
	var social := SocialChannel.new()
	check(bool(social.post_chat(0, "Watcher", "glhf!").ok), "Spectator can post chat messages")
	check(not bool(social.post_ping(0, Vector3.ZERO, "alert").ok), "Spectator cannot place 3D board pings")
	check(bool(social.post_ping(1, Vector3(4, 0, 2), "target", "Focus here").ok), "Player 1 can place 3D board ping")
	check(social.active_pings().size() == 1, "Active ping present before expiry")
	social.tick_pings(5.0)
	check(social.active_pings().is_empty(), "Ping expires cleanly after lifetime")

	# 6. M11-A LanDiscovery codec & stale pruning
	var disco := LanDiscovery.new()
	root.add_child(disco)
	var raw := LanDiscovery.encode_beacon({"port": 24560, "host_name": "P1 Test", "mission": "Take and Hold", "players": 1, "spectators": 1})
	var dec := LanDiscovery.decode_beacon(raw)
	check(int(dec.port) == 24560 and str(dec.host_name) == "P1 Test" and int(dec.spectators) == 1, "LAN discovery beacon codec roundtrips")
	disco.inject_discovered_for_test("192.168.1.50", dec, 1000)
	check(disco.poll(2000).size() == 1 and disco.poll(9000).is_empty(), "LAN discovery retains fresh hosts and prunes stale hosts")
	disco.queue_free()

	# 7. M11-C SoloAiController completes full 5-round tactical match cleanly (data-free current-catalog mirror)
	var ai_state := PreparedTraining.initial_state({
		"manual_allocation": false,
		"unit_abilities": true,
		"combat_doctrines": true,
		"core_stratagems": true,
	}, F.current_marine_selections(), true)
	check(not ai_state.has("error"), "PreparedTraining initial_state created cleanly for Solo AI: %s" % str(ai_state.get("error", "")))
	var ai := SoloAi.new()
	var dice_seq := [6, 3, 5, 2, 4, 1]
	var roller := func() -> int:
		var v := int(dice_seq.pop_front())
		dice_seq.append(v)
		return v
	var summary := ai.play_full_match(ai_state, roller, 1500)
	check(bool(summary.completed) and int(summary.illegal_commands) == 0, "Solo AI completes full 5-round match cleanly without deadlocks or illegal commands (steps=%d, round=%d, turn=%d, phase=%s, stage=%s, winner=%d, cmd=%s, err=%s)" % [int(summary.steps), int(summary.round), int(ai_state.get("turn", 0)), str(ai_state.get("phase", "")), str(ai_state.get("mission", {}).get("stage", "")), int(summary.winner), str(ai.last_command), str(summary.last_error)])

	# 7. Track 5 Solo AI tactics: real charge placement, ranked shooting
	# fallback, batch movement, objective spreading, CP reserve.
	check(not ai._cp_reserve_allows(1, 1, false) and ai._cp_reserve_allows(2, 1, false) and ai._cp_reserve_allows(1, 1, true), "CP reserve keeps 1 CP unless the offensive exception applies")
	var charge_run_a := _run_solo_charge_scenario()
	var charge_run_b := _run_solo_charge_scenario()
	check(charge_run_a.has("engaged") and bool(charge_run_a.engaged), "Solo AI charge completes into Engagement Range: kinds=%s" % str(charge_run_a.get("kinds", [])))
	check(charge_run_a.get("kinds", []).has("begin-contact") and charge_run_a.get("kinds", []).has("stage-contact"), "Solo AI opens BEGIN_CONTACT and stages models instead of instant-finishing")
	check(charge_run_a.get("positions", []) == charge_run_b.get("positions", []), "Solo AI charge placement is deterministic across identical runs")
	var shoot_run := _run_solo_shooting_scenario()
	check(shoot_run.get("ranked_first", -1) == shoot_run.get("open_enemy", -2), "Shooting ranking falls back past the LOS-blocked nearest enemy to the open target: %s" % str(shoot_run))
	# Movement: batch placement under a real movement phase.
	var move_state := PreparedTraining.initial_state({
		"manual_allocation": false, "unit_abilities": true, "combat_doctrines": true, "core_stratagems": true,
	}, F.current_marine_selections(), true)
	if not move_state.has("error"):
		_battle_ready(move_state, "movement", 1)
		var m_a := _solo_squad_for(move_state, 1)
		var m_idx := 0
		for mid: int in _solo_living(move_state, m_a):
			move_state.units[mid].position = Vector2(-18.0 + float(m_idx % 3) * 1.2, float(m_idx / 3) * 1.2 - 1.2)
			move_state.units[mid].elevation = 0.0
			m_idx += 1
		var move_ai := SoloAi.new()
		var move_starts := {}
		for mid: int in _solo_living(move_state, m_a):
			move_starts[mid] = Vector2(move_state.units[mid].position)
		var move_kinds: Array[String] = []
		for _step_i in range(40):
			var move_res := move_ai.step(move_state, 1, func() -> int: return 3)
			if not str(move_ai.last_command.get("kind", "")).is_empty():
				move_kinds.append(str(move_ai.last_command.get("kind", "")))
			if str(move_state.get("phase", "")) != "movement":
				break
			if not bool(move_res.get("acted", false)) and move_state.get("pending_move", {}).is_empty():
				break
		var move_displacement := 0.0
		for mid: int in _solo_living(move_state, m_a):
			move_displacement = maxf(move_displacement, (Vector2(move_state.units[mid].position) - Vector2(move_starts.get(mid, Vector2.ZERO))).length())
		check(move_displacement > 1.0, "Solo AI batch movement actually displaces models toward goals (max %.2f\", kinds=%s)" % [move_displacement, str(move_kinds)])
	else:
		check(false, "Solo movement scenario prepares: %s" % str(move_state.get("error", "")))
	# Objective goal spreading incl. terrain objectives (unit-level).
	var goal_state := {
		"round": 1, "turn": 1, "phase": "movement",
		"squads": {1: {"owner": 1}, 2: {"owner": 1}, 3: {"owner": 2}},
		"units": {
			10: {"squad": 1, "owner": 1, "wounds": 2, "max_wounds": 2, "position": Vector2(0, 0), "on_battlefield": true, "keywords": ["INFANTRY"]},
			20: {"squad": 2, "owner": 1, "wounds": 2, "max_wounds": 2, "position": Vector2(0, 4), "on_battlefield": true, "keywords": ["INFANTRY"]},
			30: {"squad": 3, "owner": 2, "wounds": 2, "max_wounds": 2, "position": Vector2(40, 0), "on_battlefield": true, "keywords": ["INFANTRY"]},
		},
		"mission": {"objectives": [
			{"kind": "terrain", "bounds": Rect2(8, -2, 4, 4), "controller": 0},
			{"kind": "marker", "position": Vector2(20, 0), "controller": 0},
		]},
		"terrain": {"areas": []},
	}
	var goal_ai := SoloAi.new()
	var goal_one: Vector2 = goal_ai._movement_goal_for_squad(goal_state, 1, 1, true)
	var goal_two: Vector2 = goal_ai._movement_goal_for_squad(goal_state, 1, 2, true)
	check(goal_one.x >= 8.0 and goal_one.x <= 12.0 and goal_one.y >= -2.0 and goal_one.y <= 2.0, "First squad claims the nearer terrain objective inside its bounds: %s" % str(goal_one))
	check(goal_two == Vector2(20, 0), "Second squad spreads to the unclaimed marker instead of clumping: %s" % str(goal_two))

	await process_frame
	await _test_live_main_scene_wiring()
	print("M11 LAN, social, RPC & Solo AI checks: %d failures" % failures)
	quit(0 if failures == 0 else 1)

func _solo_living(state: Dictionary, squad: int) -> Array[int]:
	var out: Array[int] = []
	for mid_var: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[mid_var]
		if int(unit.get("squad", -1)) == squad and int(unit.get("wounds", 0)) > 0 and bool(unit.get("on_battlefield", true)):
			out.append(int(mid_var))
	out.sort()
	return out


func _solo_squad_for(state: Dictionary, owner: int) -> int:
	var squads: Array[int] = []
	for sq_var: Variant in state.get("squads", {}):
		if int(state.squads[sq_var].get("owner", -1)) == owner and not _solo_living(state, int(sq_var)).is_empty():
			squads.append(int(sq_var))
	squads.sort()
	return squads[0] if not squads.is_empty() else -1


func _battle_ready(state: Dictionary, phase: String, active: int) -> void:
	var combat: Variant = PreparedTraining.Combat
	state.phase = phase
	state.active = active
	state.turn = 3
	state.round = 2
	state.deployment.complete = true
	state.mission.stage = "battle"
	if state.get("unit_abilities", null) is Dictionary:
		state.unit_abilities.setup_done = true
		state.unit_abilities.setup_players = [1, 2]
		state.unit_abilities.battle_players = [1, 2]
		state.unit_abilities.window = {}
		state.unit_abilities.phase_key = combat.UnitActions.key(state)
	state.pending_move = {}
	state.pending_contact = {}
	state.pending_attack = {}
	state.resolution_frames = []
	state.cp[1] = 3
	state.cp[2] = 3


func _grid_positions(state: Dictionary, squad: int, origin: Vector2) -> void:
	var idx := 0
	for mid: int in _solo_living(state, squad):
		state.units[mid].position = origin + Vector2(float(idx % 3) * 1.2 - 1.2, float(idx / 3) * 1.2 - 1.2)
		state.units[mid].elevation = 0.0
		idx += 1


func _run_solo_charge_scenario() -> Dictionary:
	var state := PreparedTraining.initial_state({
		"manual_allocation": false, "unit_abilities": true, "combat_doctrines": true, "core_stratagems": true,
	}, F.current_marine_selections(), true)
	if state.has("error"):
		return {"engaged": false, "kinds": [], "positions": []}
	_battle_ready(state, "charge", 1)
	var a_squad := _solo_squad_for(state, 1)
	var b_squad := _solo_squad_for(state, 2)
	_grid_positions(state, a_squad, Vector2(0, 0))
	_grid_positions(state, b_squad, Vector2(7, 0))
	var ai := SoloAi.new()
	var kinds: Array[String] = []
	for _i in range(80):
		var res := ai.step(state, 1, func() -> int: return 6)
		if not str(ai.last_command.get("kind", "")).is_empty():
			kinds.append(str(ai.last_command.get("kind", "")))
		if str(state.get("phase", "")) != "charge":
			break
		if not bool(res.get("acted", false)) and state.get("pending_charge", {}).is_empty() and state.get("pending_contact", {}).is_empty():
			break
	var engaged := false
	var positions: Array = []
	for ma: int in _solo_living(state, a_squad):
		positions.append(Vector2(state.units[ma].position))
		for mb: int in _solo_living(state, b_squad):
			if PreparedTraining.Combat.BaseGeometry.edge_distance(state.units[ma], state.units[mb]) <= 1.01:
				engaged = true
	return {"engaged": engaged, "kinds": kinds, "positions": positions}


func _run_solo_shooting_scenario() -> Dictionary:
	var state := PreparedTraining.initial_state({
		"manual_allocation": false, "unit_abilities": true, "combat_doctrines": true, "core_stratagems": true,
	}, F.current_marine_selections(), true)
	if state.has("error"):
		return {}
	_battle_ready(state, "shooting", 1)
	var a_squad := _solo_squad_for(state, 1)
	var enemies: Array[int] = []
	for sq_var: Variant in state.get("squads", {}):
		if int(state.squads[sq_var].get("owner", -1)) == 2 and not _solo_living(state, int(sq_var)).is_empty():
			enemies.append(int(sq_var))
	enemies.sort()
	if enemies.size() < 2:
		return {}
	var blocked_enemy: int = enemies[0]
	var open_enemy: int = enemies[1]
	_grid_positions(state, a_squad, Vector2(0, 0))
	_grid_positions(state, blocked_enemy, Vector2(10, 0))
	_grid_positions(state, open_enemy, Vector2(8, 12))
	state["terrain"] = {"id": "solo-shooting-wall", "areas": [{"name": "Wall", "category": "legacy", "bounds": Rect2(-16, -22, 32, 44), "features": [{"bounds": Rect2(4, -6, 0.5, 12), "height": 6.0, "blocks_end": true}]}]}
	var ai := SoloAi.new()
	var ranked := ai._rank_targets(state, a_squad, [blocked_enemy, open_enemy], false)
	return {"ranked_first": ranked[0] if not ranked.is_empty() else -1, "open_enemy": open_enemy, "ranked": ranked}


func _test_live_main_scene_wiring() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame

	check(game.m11_session != null and game.m11_session.solo_ai_choice != null, "Live main scene exposes Solo vs AI setup checkbox")
	check(not game.lan_panel.spectate_requested.get_connections().is_empty(), "LanConnectionPanel spectate_requested signal is connected")
	check(not game.lan_panel.discovery_refresh_requested.get_connections().is_empty(), "LanConnectionPanel discovery_refresh_requested signal is connected")
	check(not game.lan_panel.clock_preset_changed.get_connections().is_empty(), "LanConnectionPanel clock_preset_changed signal is connected")

	game.lan_panel.clock_preset_changed.emit(15.0)
	check(game.network_extensions.chess_clock.enabled and absf(game.network_extensions.chess_clock.initial_seconds - 900.0) < 0.01, "Clock preset configures host ChessClock")

	game.reduced_motion_enabled = true
	game.m11_session.solo_ai_choice.button_pressed = true
	game.m11_session.solo_ai_choice.toggled.emit(true)
	game._start_guided_first_session()
	for _wait in range(300):
		if game.combat_enabled or game.local_visuals_ready_for_launch:
			break
		await process_frame
	if not game.combat_enabled and game.local_visual_preflight_pending:
		game.model_imports.automatic_finished.emit(0, 0, "Test baseline.")
		for _wait in range(180):
			if game.combat_enabled or game.local_visuals_ready_for_launch:
				break
			await process_frame
	if not game.combat_enabled and game.local_visuals_ready_for_launch:
		game._start_saved_match(true, true)
		for _wait in range(180):
			if game.combat_enabled:
				break
			await process_frame

	check(game.combat_enabled and game.m11_session.solo_ai_enabled, "Live tactical match starts with Solo vs AI enabled")
	if game.combat_enabled:
		await process_frame
		check(game.combat_hud.clock_label.visible, "CombatHud shows active ChessClock readout")
		check(not game.local_player_handoff.visible, "Solo AI suppresses local hot-seat handoff dialog")

		# Drive P1 past setup/deployment so AI (P2) gets an actor turn and executes a legal command
		var p1_driver := SoloAi.new()
		var guard := 0
		while guard < 16 and int(game.state.get("test_winner", 0)) == 0 and game._match_actor() == 1:
			var step_res := p1_driver.step(game.state, 1, Callable(game, "_d6"))
			if bool(step_res.get("acted", false)):
				game._broadcast()
			else:
				break
			await process_frame
			guard += 1

		check(game._match_actor() == 2, "P1 setup/deployment hands priority to AI (Player 2) (actor=%d, phase=%s)" % [game._match_actor(), str(game.state.get("phase", ""))])
		var rev_before_ai := int(game.state.get("revision", 0))
		for _f in range(12):
			await process_frame
			if int(game.state.get("revision", 0)) > rev_before_ai:
				break
		check(int(game.state.get("revision", 0)) > rev_before_ai, "Solo AI steps Player 2 automatically during live frames (rev %d -> %d)" % [rev_before_ai, int(game.state.get("revision", 0))])

		# Chat & 3D Board Ping live wiring
		game.m11_session.open_chat_screen(game)
		await process_frame
		check(game.tactical_overlay.visible and game.tactical_overlay_content == game.m11_session.chat_panel, "Match chat opens inside tactical overlay")
		game.m11_session.send_chat(game, "Ready for turn 1")
		check("Ready for turn 1" in game.m11_session.chat_log.text, "Chat message appears in live chat log")
		game._close_tactical_screen()
		await process_frame
		game.m11_session.send_ping(game, Vector3(3.0, 0.0, -2.0), "target", "Center")
		check(game.m11_session.ping_root.get_child_count() == 1, "3D board ping spawns marker in BoardPingsLayer")

		# Spectator read-only mode wiring
		game.mode = "client"
		game.network_extensions.receive_spectator_status(true, "Admitted as read-only Spectator.")
		check(game._local_player() == 0 and game.combat_hud.spectator_mode, "Spectator status sets read-only seat 0 and HUD spectator badge")

	if game.model_imports != null:
		var pending_worker: Variant = game.model_imports.preview_worker
		if pending_worker != null and pending_worker.is_started(): pending_worker.wait_to_finish()
		game.model_imports.preview_worker = null
		game.model_imports.visual_preparation_busy = false
		await process_frame
	game.free()
	await process_frame
