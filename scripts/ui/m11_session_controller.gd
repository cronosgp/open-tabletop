extends RefCounted
## M11 live UI/session orchestration: Solo Practice AI, LAN discovery, Spectator seats,
## Chess Clock HUD sync, RpcProtocol negotiation, and Social Chat / 3D Board Pings.

const SoloAi = preload("res://scripts/ai/solo_ai_controller.gd")
const MatchCommandService = preload("res://scripts/edition_11/match_command_service.gd")
const LanInfo = preload("res://scripts/network/lan_connection_info.gd")
const RpcProtocol = preload("res://scripts/network/rpc_protocol.gd")
const WorkspaceTheme = preload("res://scripts/ui/workspace_theme.gd")
const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiTheme = preload("res://scripts/ui/theme/ui_theme.gd")
const UiText = preload("res://scripts/ui/ui_text.gd")
const PerfMetrics = preload("res://scripts/ui/perf_metrics.gd")

const AI_STEP_INTERVAL := 0.25
const CLOCK_NET_SYNC_INTERVAL := 1.0
const PING_COLORS := {
	"alert": "f2df83",
	"target": "e0584f",
	"move": "66c7e8",
	"defend": "5ebd80",
}

var solo_ai := SoloAi.new()
var solo_ai_enabled := false
var solo_ai_player := 2
var solo_ai_stalled := false
var solo_ai_accum := 0.0
var async_ai_planning_enabled := true
var force_async_ai_for_tests := false
var _ai_plan_task_id := -1
var _ai_plan_token := 0
var _ai_plan_active_token := 0
var _ai_plan_revision := -1
var _ai_plan_player := 2
var _ai_plan_phase := ""
var _ai_plan_turn := -1
var _ai_plan_results: Dictionary = {}
var _ai_plan_mutex := Mutex.new()

var clock_preset_minutes := 0.0
var _clock_sync_accum := 0.0
var spectator_requested := false
var ping_mode_active := false

var solo_ai_choice: CheckBox
var chat_panel: VBoxContainer
var chat_log: RichTextLabel
var chat_input: LineEdit
var chat_send_button: Button
var ping_kind_picker: OptionButton
var ping_board_button: Button
var ping_root: Node3D
var _last_ping_signature := ""
var _bound := false

func bind(host) -> void:
	if ping_root == null and is_instance_valid(host):
		ping_root = Node3D.new()
		ping_root.name = "BoardPingsLayer"
		host.add_child(ping_root)
	if _bound:
		return
	var ext: Node = host.get("network_extensions")
	if ext == null:
		return
	_bound = true
	ext.protocol_negotiated.connect(_on_protocol_negotiated.bind(host))
	ext.spectator_status_changed.connect(_on_spectator_status_changed.bind(host))
	ext.social_chat_received.connect(_on_social_chat_received.bind(host))
	ext.social_history_received.connect(_on_social_history_received.bind(host))
	ext.social_ping_received.connect(_on_social_ping_received.bind(host))
	ext.chess_clock_synced.connect(_on_chess_clock_synced.bind(host))
	if ext.lan_discovery != null:
		ext.lan_discovery.hosts_changed.connect(_on_discovered_hosts_changed.bind(host))

func cleanup() -> void:
	_cancel_async_plan()
	solo_ai_choice = null
	chat_panel = null
	chat_log = null
	chat_input = null
	chat_send_button = null
	ping_kind_picker = null
	ping_root = null
	_last_ping_signature = ""

func build_solo_ai_toggle(host, parent: Control) -> CheckBox:
	solo_ai_choice = CheckBox.new()
	solo_ai_choice.text = UiText.t("UI_MATCH_SOLO_AI", "Solo vs AI (Player 2)")
	solo_ai_choice.tooltip_text = UiText.t("UI_MATCH_SOLO_AI_TIP", "Have a deterministic local AI opponent play Player 2 using legal match commands.")
	solo_ai_choice.toggled.connect(func(pressed: bool):
		if host.mode == "local":
			solo_ai_enabled = pressed
			solo_ai_stalled = false
	)
	parent.add_child(solo_ai_choice)
	return solo_ai_choice

func build_chat_panel(host) -> void:
	if chat_panel != null or host.tactical_overlay_body == null:
		return
	chat_panel = VBoxContainer.new()
	chat_panel.name = "MatchChatPanel"
	chat_panel.add_theme_constant_override("separation", 8)
	chat_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chat_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	chat_panel.visible = false
	host.tactical_overlay_body.add_child(chat_panel)

	chat_log = RichTextLabel.new()
	chat_log.bbcode_enabled = false
	chat_log.scroll_following = true
	chat_log.selection_enabled = true
	chat_log.custom_minimum_size = Vector2(0, 260)
	chat_log.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chat_log.size_flags_vertical = Control.SIZE_EXPAND_FILL
	chat_log.add_theme_stylebox_override("normal", UiTheme.make_box(UiTokens.SURFACE_WELL, UiTokens.border_default(), UiTokens.RADIUS_MD, 1, 10, 8))
	chat_log.add_theme_color_override("default_color", UiTokens.INK_PRIMARY)
	chat_panel.add_child(chat_log)

	var chat_row := HBoxContainer.new()
	chat_row.add_theme_constant_override("separation", 8)
	chat_panel.add_child(chat_row)
	chat_input = LineEdit.new()
	chat_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chat_input.placeholder_text = UiText.t("UI_CHAT_PLACEHOLDER", "Message players or spectators…")
	chat_input.text_submitted.connect(func(msg: String):
		send_chat(host, msg)
		if chat_input != null:
			chat_input.text = ""
	)
	chat_row.add_child(chat_input)
	chat_send_button = Button.new()
	chat_send_button.text = UiText.t("UI_CHAT_SEND", "Send")
	WorkspaceTheme.decorate_button(chat_send_button, "actions", true)
	chat_send_button.pressed.connect(func():
		if chat_input == null:
			return
		send_chat(host, chat_input.text)
		chat_input.text = ""
	)
	chat_row.add_child(chat_send_button)

	var ping_row := HBoxContainer.new()
	ping_row.add_theme_constant_override("separation", 8)
	chat_panel.add_child(ping_row)
	ping_kind_picker = OptionButton.new()
	for kind: String in ["alert", "target", "move", "defend"]:
		ping_kind_picker.add_item(kind.capitalize())
		ping_kind_picker.set_item_metadata(ping_kind_picker.item_count - 1, kind)
	ping_row.add_child(ping_kind_picker)
	ping_board_button = Button.new()
	ping_board_button.text = UiText.t("UI_PING_PLACE", "Place 3D ping on board")
	WorkspaceTheme.decorate_button(ping_board_button, "focus", false)
	ping_board_button.pressed.connect(func():
		host._close_tactical_screen()
		if not ping_mode_active:
			toggle_ping_mode(host)
	)
	ping_row.add_child(ping_board_button)

func apply_localization() -> void:
	if solo_ai_choice != null:
		solo_ai_choice.text = UiText.t("UI_MATCH_SOLO_AI", "Solo vs AI (Player 2)")
		solo_ai_choice.tooltip_text = UiText.t("UI_MATCH_SOLO_AI_TIP", "Have a deterministic local AI opponent play Player 2 using legal match commands.")
	if chat_input != null:
		chat_input.placeholder_text = UiText.t("UI_CHAT_PLACEHOLDER", "Message players or spectators…")
	if chat_send_button != null:
		chat_send_button.text = UiText.t("UI_CHAT_SEND", "Send")
	if ping_board_button != null:
		ping_board_button.text = UiText.t("UI_PING_PLACE", "Place 3D ping on board")

func open_chat_screen(host) -> void:
	if not host.combat_enabled:
		return
	if chat_panel == null:
		build_chat_panel(host)
	_refresh_chat_log(host)
	if ping_board_button != null:
		var is_spec: bool = host.network_extensions != null and host.network_extensions.spectator_mode
		ping_board_button.disabled = is_spec
	host._show_tactical_screen(chat_panel, UiText.t("UI_CHAT_TITLE", "MATCH CHAT & BOARD PINGS"))

func toggle_ping_mode(host) -> void:
	if not host.combat_enabled:
		return
	if host.network_extensions != null and host.network_extensions.spectator_mode:
		host.status.text = UiText.t("UI_SPECTATOR_PING_BLOCKED", "Spectators cannot place 3D board pings.")
		ping_mode_active = false
		if host.combat_hud != null:
			host.combat_hud.ping_mode_active = false
		return
	ping_mode_active = not ping_mode_active
	if host.combat_hud != null:
		host.combat_hud.ping_mode_active = ping_mode_active
	if ping_mode_active:
		host.status.text = UiText.t("UI_PING_ARMED", "Click the 3D board to place a ping.")

func selected_ping_kind() -> String:
	if ping_kind_picker == null or ping_kind_picker.selected < 0:
		return "alert"
	var kind_var: Variant = ping_kind_picker.get_item_metadata(ping_kind_picker.selected)
	return str(kind_var) if kind_var is String else "alert"

func handle_board_ping_click(host, screen_pos: Vector2) -> bool:
	if not ping_mode_active or not host.combat_enabled or host.camera == null:
		return false
	var anchor: Variant = host.TableCameraMotion.ground_anchor(host.camera, screen_pos, 0.0)
	if not anchor is Vector3:
		return false
	send_ping(host, anchor as Vector3, selected_ping_kind())
	ping_mode_active = false
	if host.combat_hud != null:
		host.combat_hud.ping_mode_active = false
	return true

func send_chat(host, text: String) -> void:
	if host.network_extensions == null:
		return
	var clean := text.strip_edges()
	if clean.is_empty():
		return
	var seat := 0 if host.network_extensions.spectator_mode else (2 if host.mode == "client" else 1)
	var label := "Spectator" if seat == 0 else ("Player %d" % seat)
	var payload := {"kind": "chat", "label": label, "text": clean}
	if host.mode == "client":
		host.network_extensions.request_social_event.rpc_id(1, payload)
	else:
		host.network_extensions.post_host_social_event(payload)

func send_ping(host, world_pos: Vector3, kind: String = "alert", caption: String = "") -> void:
	if host.network_extensions == null:
		return
	var payload := {"kind": "ping", "pos": world_pos, "ping_kind": kind, "caption": caption}
	if host.mode == "client":
		host.network_extensions.request_social_event.rpc_id(1, payload)
	else:
		host.network_extensions.post_host_social_event(payload)
		sync_ping_visuals(host)

func on_local_match_started(host) -> void:
	_cancel_async_plan()
	solo_ai.reset()
	solo_ai_stalled = false
	solo_ai_accum = 0.0
	spectator_requested = false
	ping_mode_active = false
	if host.combat_hud != null:
		host.combat_hud.ping_mode_active = false
	solo_ai_enabled = host.mode == "local" and solo_ai_choice != null and solo_ai_choice.button_pressed
	if host.network_extensions != null:
		host.network_extensions.reset_match_network_state()
		_configure_and_start_clock(host)

func disable_solo_ai(uncheck: bool = true) -> void:
	_cancel_async_plan()
	solo_ai_enabled = false
	solo_ai_stalled = false
	solo_ai_accum = 0.0
	if uncheck and solo_ai_choice != null:
		solo_ai_choice.set_pressed_no_signal(false)

func on_host_started(host, port: int) -> void:
	disable_solo_ai()
	spectator_requested = false
	ping_mode_active = false
	if host.combat_hud != null:
		host.combat_hud.ping_mode_active = false
	if host.network_extensions != null:
		host.network_extensions.reset_match_network_state()
		_configure_and_start_clock(host)
		if host.network_extensions.lan_discovery != null:
			host.network_extensions.lan_discovery.start_advertising({
				"port": port,
				"host_name": "OpenTabletop Host",
				"mission": str(host.state.get("mission", {}).get("name", "Match")),
				"players": 1,
				"spectators": 0,
				"allow_spectators": host.match_session.allow_spectators,
			})

func on_connected_to_server(host) -> void:
	if host.network_extensions == null:
		return
	host.network_extensions.request_protocol_manifest.rpc_id(1, RpcProtocol.local_manifest())
	if spectator_requested:
		host.network_extensions.request_spectator_seat.rpc_id(1)

func on_host_broadcast(host) -> void:
	if host.network_extensions == null:
		return
	if host.network_extensions.lan_discovery != null:
		host.network_extensions.lan_discovery.update_advertised_info({
			"port": host._selected_lan_port(),
			"host_name": "OpenTabletop Host",
			"mission": str(host.state.get("mission", {}).get("name", "Match")),
			"players": 2 if host.guest_id != 0 else 1,
			"spectators": host.match_session.spectators().size(),
			"allow_spectators": host.match_session.allow_spectators,
		})
	host.network_extensions.broadcast_to_spectators(host)
	host.network_extensions.sync_clock_to_peers(host)

func scan_lan_hosts(host) -> void:
	if host.network_extensions == null or host.network_extensions.lan_discovery == null:
		return
	var err: int = host.network_extensions.lan_discovery.start_listening()
	var hosts: Array[Dictionary] = host.network_extensions.lan_discovery.poll()
	if host.lan_panel != null:
		host.lan_panel.set_discovered_hosts(hosts)
		if err != OK:
			host.lan_panel.set_feedback("LAN scan bound warning: %s" % error_string(err), true)
		else:
			host.lan_panel.set_feedback("Scanning local network for hosted matches…" if hosts.is_empty() else "Found %d hosted LAN match(es)." % hosts.size(), false)

func set_clock_preset(host, minutes: float) -> void:
	clock_preset_minutes = maxf(0.0, minutes)
	if host.network_extensions != null and host.mode != "client" and not host.combat_enabled:
		host.network_extensions.chess_clock.configure(clock_preset_minutes, 0.0, clock_preset_minutes > 0.0)
	sync_clock_hud(host)

func join_as_spectator(host) -> void:
	disable_solo_ai()
	var parsed: Dictionary = LanInfo.parse_address_input(host.address.text, host._selected_lan_port())
	var target_address := str(parsed.address)
	var target_port := int(parsed.port)
	if target_address != host.address.text:
		host.address.text = target_address
	if host.lan_panel != null and target_port != host._selected_lan_port():
		host.lan_panel.set_port(target_port)
	var address_error: String = LanInfo.validate_host_address(target_address)
	if not address_error.is_empty():
		host.status.text = address_error
		return
	var port_error: String = LanInfo.validate_port(target_port)
	if not port_error.is_empty():
		host.status.text = port_error
		return
	var transport_error: String = host.session_transport.start_client(target_address, target_port)
	if not transport_error.is_empty():
		host.status.text = transport_error
		return
	spectator_requested = true
	host.mode = "client"
	host.awaiting_initial_authoritative_snapshot = true
	if host.reconnect_coordinator != null:
		host.reconnect_coordinator.clear()
	host.selected = -1
	host.status.text = UiText.t("UI_LAN_SPECTATING_CONNECT", "Connecting as read-only Spectator…")
	host._refresh()

func reset(host) -> void:
	_cancel_async_plan()
	spectator_requested = false
	ping_mode_active = false
	solo_ai_stalled = false
	solo_ai_accum = 0.0
	_clock_sync_accum = 0.0
	if host.combat_hud != null:
		host.combat_hud.ping_mode_active = false
		host.combat_hud.set_clock_text("", false)
	if host.network_extensions != null:
		if host.network_extensions.lan_discovery != null:
			host.network_extensions.lan_discovery.stop_advertising()
			host.network_extensions.lan_discovery.stop_listening()
		host.network_extensions.reset_match_network_state()
	_clear_ping_visuals()

func process_frame(host, dt: float) -> void:
	if host.network_extensions != null and host.combat_enabled:
		var clock = host.network_extensions.chess_clock
		if clock.enabled:
			if host.mode == "host" and host.guest_id == 0:
				clock.pause()
			elif host.mode != "client":
				clock.resume()
			if host.mode != "client":
				var t_actor := PerfMetrics.scope_begin(host, &"actor_eval")
				clock.sync_active_actor(host._match_actor())
				PerfMetrics.scope_end(host, &"actor_eval", t_actor)
			clock.tick(dt)
			if host.mode == "host":
				_clock_sync_accum += dt
				if _clock_sync_accum >= CLOCK_NET_SYNC_INTERVAL:
					_clock_sync_accum = 0.0
					host.network_extensions.sync_clock_to_peers(host)
		host.network_extensions.social_channel.tick_pings(dt)
		var t_hud := PerfMetrics.scope_begin(host, &"hud_sync")
		sync_clock_hud(host)
		PerfMetrics.scope_end(host, &"hud_sync", t_hud)
		sync_ping_visuals(host)
	_step_solo_ai(host, dt)

func sync_clock_hud(host) -> void:
	if host.combat_hud == null or host.network_extensions == null:
		return
	var clock = host.network_extensions.chess_clock
	if not host.combat_enabled or not clock.enabled:
		host.combat_hud.set_clock_text("", false)
		return
	var caption := "P1 %s · P2 %s" % [clock.formatted_time(1), clock.formatted_time(2)]
	if clock.flagged_player in [1, 2]:
		caption += " · P%d FLAG" % clock.flagged_player
	host.combat_hud.set_clock_text(caption, clock.flagged_player in [1, 2])

func sync_ping_visuals(host) -> void:
	if ping_root == null or host.network_extensions == null:
		return
	var pings: Array[Dictionary] = host.network_extensions.social_channel.active_pings()
	var sig := ""
	for p: Dictionary in pings:
		sig += "%d:%s;" % [int(p.get("id", 0)), str(p.get("kind", ""))]
	if sig == _last_ping_signature:
		return
	_last_ping_signature = sig
	for c in ping_root.get_children():
		ping_root.remove_child(c)
		c.queue_free()
	for p: Dictionary in pings:
		var pos_var: Variant = p.get("pos", Vector3.ZERO)
		if not pos_var is Vector3:
			continue
		var pos: Vector3 = pos_var
		var kind := str(p.get("kind", "alert"))
		var color := Color(str(PING_COLORS.get(kind, "f2df83")))
		var marker := Node3D.new()
		marker.position = Vector3(pos.x, 0.12, pos.z)
		var label := Label3D.new()
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.no_depth_test = true
		label.pixel_size = 0.011
		label.font_size = 38
		label.outline_size = 8
		label.outline_modulate = Color("10161b")
		label.modulate = color
		var caption := str(p.get("caption", ""))
		label.text = "[P%d %s]%s" % [int(p.get("seat", 1)), kind.to_upper(), ("\n" + caption) if not caption.is_empty() else ""]
		label.position = Vector3(0, 1.15, 0)
		marker.add_child(label)
		var mesh := ImmediateMesh.new()
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.vertex_color_use_as_albedo = true
		mat.no_depth_test = true
		mesh.surface_begin(Mesh.PRIMITIVE_LINES, mat)
		mesh.surface_set_color(color)
		mesh.surface_add_vertex(Vector3.ZERO)
		mesh.surface_add_vertex(Vector3(0, 1.0, 0))
		for i in 24:
			var a1 := TAU * float(i) / 24.0
			var a2 := TAU * float(i + 1) / 24.0
			mesh.surface_add_vertex(Vector3(cos(a1) * 0.75, 0.0, sin(a1) * 0.75))
			mesh.surface_add_vertex(Vector3(cos(a2) * 0.75, 0.0, sin(a2) * 0.75))
		mesh.surface_end()
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		marker.add_child(mi)
		ping_root.add_child(marker)

func _async_ai_planning_active() -> bool:
	if not async_ai_planning_enabled:
		return false
	return DisplayServer.get_name() != "headless" or force_async_ai_for_tests

func _cancel_async_plan() -> void:
	if _ai_plan_task_id >= 0:
		WorkerThreadPool.wait_for_task_completion(_ai_plan_task_id)
		_ai_plan_task_id = -1
	_ai_plan_token += 1
	_ai_plan_active_token = 0
	_ai_plan_mutex.lock()
	_ai_plan_results.clear()
	_ai_plan_mutex.unlock()

func _run_ai_plan_task(token: int, snapshot: Dictionary, player: int) -> void:
	var plan: Dictionary = solo_ai.plan_next_command(snapshot, player)
	_ai_plan_mutex.lock()
	_ai_plan_results[token] = plan
	_ai_plan_mutex.unlock()

func _report_solo_ai_result(host, res: Dictionary) -> void:
	if bool(res.get("acted", false)):
		host._broadcast()
		host._feedback(solo_ai_player, "AI (Player %d): %s" % [solo_ai_player, str(res.get("message", "Action completed."))])
	else:
		var reason := str(res.get("error", res.get("reason", "")))
		if reason != "not_actor" and reason != "match_over":
			solo_ai_stalled = true
			host._feedback(solo_ai_player, "Solo AI paused: %s" % (reason if not reason.is_empty() else "no legal action"))

func _submit_ai_plan(host) -> void:
	_ai_plan_token += 1
	_ai_plan_active_token = _ai_plan_token
	_ai_plan_player = solo_ai_player
	_ai_plan_revision = int(host.state.get("revision", -1))
	_ai_plan_phase = str(host.state.get("phase", ""))
	_ai_plan_turn = int(host.state.get("turn", 1))
	var snapshot: Dictionary = host.state.duplicate(true)
	var callable := Callable(self, "_run_ai_plan_task").bind(_ai_plan_active_token, snapshot, solo_ai_player)
	var task_id := WorkerThreadPool.add_task(callable, true, "SoloAiPlan")
	if task_id < 0:
		_ai_plan_active_token = 0
		var res: Dictionary = solo_ai.step(host.state, solo_ai_player, Callable(host, "_d6"))
		_report_solo_ai_result(host, res)
		return
	_ai_plan_task_id = task_id

func _step_solo_ai_async(host, dt: float) -> void:
	if _ai_plan_task_id >= 0:
		if not WorkerThreadPool.is_task_completed(_ai_plan_task_id):
			return
		WorkerThreadPool.wait_for_task_completion(_ai_plan_task_id)
		_ai_plan_task_id = -1
		var token := _ai_plan_active_token
		_ai_plan_mutex.lock()
		var plan_value: Variant = _ai_plan_results.get(token, null)
		_ai_plan_results.erase(token)
		_ai_plan_mutex.unlock()
		var plan: Dictionary = plan_value if plan_value is Dictionary else {"acted": false, "error": "AI planning returned an invalid result."}
		var revision_now := int(host.state.get("revision", -1))
		var stale: bool = (
			revision_now != _ai_plan_revision
			or host._match_actor() != _ai_plan_player
			or str(host.state.get("phase", "")) != _ai_plan_phase
			or int(host.state.get("turn", 1)) != _ai_plan_turn
		)
		if stale:
			var tracking: Variant = plan.get("_tracking_before", {})
			solo_ai.restore_tracking(tracking if tracking is Dictionary else {})
			solo_ai_accum = 0.0 if host.reduced_motion_enabled else AI_STEP_INTERVAL
			return
		if bool(plan.get("acted", false)):
			var commands_value: Variant = plan.get("commands", [])
			var commands: Array = commands_value if commands_value is Array else []
			if commands.is_empty():
				commands = [plan]
			var last_message := ""
			var failed := ""
			for command_var: Variant in commands:
				if not command_var is Dictionary or not (command_var as Dictionary).has("kind"):
					failed = "AI planned an invalid command."
					break
				var out: Dictionary = MatchCommandService.execute(host.state, _ai_plan_player, command_var, Callable(host, "_d6"))
				var err := str(out.get("error", ""))
				if not err.is_empty():
					failed = err
					break
				last_message = str(out.get("message", ""))
			if not failed.is_empty():
				var tracking_before: Variant = plan.get("_tracking_before", {})
				solo_ai.restore_tracking(tracking_before if tracking_before is Dictionary else {})
				solo_ai.last_error = failed
				_report_solo_ai_result(host, {"acted": false, "error": failed})
				return
			var last_cmd: Variant = commands[commands.size() - 1]
			if last_cmd is Dictionary:
				solo_ai.last_command = (last_cmd as Dictionary).duplicate(true)
			_report_solo_ai_result(host, {"acted": true, "message": last_message})
		else:
			_report_solo_ai_result(host, plan)
		return
	var interval := 0.0 if host.reduced_motion_enabled else AI_STEP_INTERVAL
	solo_ai_accum += dt
	if solo_ai_accum < interval:
		return
	solo_ai_accum = 0.0
	_submit_ai_plan(host)

func _step_solo_ai(host, dt: float) -> void:
	if not solo_ai_enabled or solo_ai_stalled or host.mode != "local" or not host.combat_enabled:
		if _ai_plan_task_id >= 0:
			_cancel_async_plan()
		return
	if host.replay_controller != null and host.replay_controller.active:
		if _ai_plan_task_id >= 0:
			_cancel_async_plan()
		return
	if int(host.state.get("test_winner", 0)) != 0 or int(host.state.get("round", 1)) > 5:
		if _ai_plan_task_id >= 0:
			_cancel_async_plan()
		return
	if str(host.state.get("phase", "")) == "army_selection":
		if _ai_plan_task_id >= 0:
			_cancel_async_plan()
		return
	if host._match_actor() != solo_ai_player:
		solo_ai_accum = 0.0
		if _ai_plan_task_id >= 0:
			_cancel_async_plan()
		return
	if _async_ai_planning_active():
		_step_solo_ai_async(host, dt)
		return
	if _ai_plan_task_id >= 0:
		_cancel_async_plan()
	var interval := 0.0 if host.reduced_motion_enabled else AI_STEP_INTERVAL
	solo_ai_accum += dt
	if solo_ai_accum < interval:
		return
	solo_ai_accum = 0.0
	var res: Dictionary = solo_ai.step(host.state, solo_ai_player, Callable(host, "_d6"))
	_report_solo_ai_result(host, res)

func _configure_and_start_clock(host) -> void:
	if host.network_extensions == null:
		return
	var minutes := clock_preset_minutes
	if host.lan_panel != null and host.lan_panel.selected_clock_minutes() > 0.0:
		minutes = host.lan_panel.selected_clock_minutes()
	host.network_extensions.chess_clock.configure(minutes, 0.0, minutes > 0.0)
	if host.network_extensions.chess_clock.enabled:
		host.network_extensions.chess_clock.start(host._match_actor())
	sync_clock_hud(host)

func _clear_ping_visuals() -> void:
	_last_ping_signature = ""
	if ping_root == null:
		return
	for c in ping_root.get_children():
		ping_root.remove_child(c)
		c.queue_free()

func _refresh_chat_log(host) -> void:
	if chat_log == null or host.network_extensions == null:
		return
	var lines: Array[String] = []
	for m: Dictionary in host.network_extensions.social_channel.messages():
		lines.append("[%s] %s" % [str(m.get("label", "Player")), str(m.get("text", ""))])
	chat_log.text = "\n".join(lines) if not lines.is_empty() else UiText.t("UI_CHAT_EMPTY", "No match messages yet.")

func _on_protocol_negotiated(peer_id: int, result: Dictionary, host) -> void:
	if not bool(result.get("ok", false)) and host.status != null:
		host.status.text = str(result.get("error", "Incompatible RPC protocol version."))
		if host.mode == "client":
			host._offline(host.status.text)
	elif host.status != null and peer_id == 1:
		if spectator_requested:
			host.status.text = UiText.t("UI_LAN_PROTOCOL_OK", "RPC protocol v%d negotiated.", [int(result.get("version", 2))])

func _on_spectator_status_changed(admitted: bool, reason: String, host) -> void:
	if admitted:
		spectator_requested = false
		if host.status != null:
			host.status.text = reason
		host._refresh()
	elif spectator_requested:
		spectator_requested = false
		host._offline(reason)

func _on_social_chat_received(_entry: Dictionary, host) -> void:
	_refresh_chat_log(host)

func _on_social_history_received(_messages: Array, host) -> void:
	_refresh_chat_log(host)

func _on_social_ping_received(_ping: Dictionary, host) -> void:
	sync_ping_visuals(host)

func _on_chess_clock_synced(_snap: Dictionary, host) -> void:
	sync_clock_hud(host)

func _on_discovered_hosts_changed(hosts: Array[Dictionary], host) -> void:
	if host.lan_panel != null:
		host.lan_panel.set_discovered_hosts(hosts)
