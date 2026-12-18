extends VBoxContainer
## Setup panel for direct LAN and Online (Noray Room Code) hosting/joining.

const LanInfo = preload("res://scripts/network/lan_connection_info.gd")
const NorayClientScript = preload("res://scripts/network/noray_client.gd")
const WorkspaceTheme = preload("res://scripts/ui/workspace_theme.gd")
const UiText = preload("res://scripts/ui/ui_text.gd")
const SETTINGS_PATH := "user://ui_settings.cfg"

signal host_requested
signal join_requested
signal spectate_requested
signal discovery_refresh_requested
signal clock_preset_changed(minutes: float)
signal online_host_requested
signal online_join_requested
signal online_spectate_requested
signal online_cancel_requested
signal mode_changed(mode: String)

var mode_picker: OptionButton
var mode := "direct"
var mode_row: HBoxContainer
var mode_label: Label
var direct_content: VBoxContainer
var online_content: VBoxContainer

var address_input: LineEdit
var port_spin: SpinBox
var host_button: Button
var join_button: Button
var copy_button: Button
var refresh_ip_button: Button
var lan_ip_label: Label
var feedback_label: Label
var nat_toggle: CheckButton
var nat_guidance_label: Label
var spectate_button: Button
var clock_picker: OptionButton
var discovered_picker: OptionButton
var refresh_hosts_button: Button
var visual_readiness_label: Label

var online_server_label: Label
var online_server_input: LineEdit
var online_self_host_label: Label
var online_host_button: Button
var online_room_input: LineEdit
var online_join_button: Button
var online_spectate_button: Button
var online_cancel_button: Button
var online_room_label: Label
var online_copy_code_button: Button
var online_status_label: Label
var online_transport_label: Label
var online_fallback_label: Label
var _online_state := "idle"
var _online_detail := ""
var _online_transport_mode := ""
var _online_room_oid := ""
var _online_connecting := false
var settings_path := SETTINGS_PATH

func _ready() -> void:
	add_theme_constant_override("separation", 8)
	_build()
	refresh_local_addresses()

func _load_saved_online_server() -> String:
	var settings := ConfigFile.new()
	if settings.load(settings_path) != OK:
		return ""
	return str(settings.get_value("online", "noray_server", ""))

func _save_online_server(text: String) -> void:
	var parent_dir := settings_path.get_base_dir()
	if not parent_dir.is_empty() and not DirAccess.dir_exists_absolute(parent_dir):
		DirAccess.make_dir_recursive_absolute(parent_dir)
	var settings := ConfigFile.new()
	settings.load(settings_path)
	settings.set_value("online", "noray_server", text.strip_edges())
	settings.save(settings_path)

func _build() -> void:
	mode_row = HBoxContainer.new()
	mode_row.add_theme_constant_override("separation", 6)
	add_child(mode_row)
	mode_label = Label.new()
	mode_label.text = UiText.t("UI_NETWORK_MODE_LABEL", "Connection mode")
	mode_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	mode_label.add_theme_font_size_override("font_size", 13)
	mode_label.add_theme_color_override("font_color", WorkspaceTheme.MUTED)
	mode_row.add_child(mode_label)
	mode_picker = OptionButton.new()
	mode_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mode_picker.add_item(UiText.t("UI_NETWORK_MODE_DIRECT", "Direct LAN"))
	mode_picker.set_item_metadata(0, "direct")
	mode_picker.add_item(UiText.t("UI_NETWORK_MODE_ONLINE", "Online (Room Code · Experimental)"))
	mode_picker.set_item_metadata(1, "online")
	mode_picker.item_selected.connect(func(index: int):
		var metadata: Variant = mode_picker.get_item_metadata(index)
		var next_mode := str(metadata) if metadata is String else "direct"
		if next_mode == mode:
			return
		mode = next_mode
		_sync_mode_visibility()
		mode_changed.emit(mode)
	)
	mode_row.add_child(mode_picker)

	direct_content = VBoxContainer.new()
	direct_content.add_theme_constant_override("separation", 8)
	add_child(direct_content)
	online_content = VBoxContainer.new()
	online_content.add_theme_constant_override("separation", 8)
	online_content.visible = false
	add_child(online_content)

	_build_direct_controls()
	_build_online_controls()
	_sync_mode_visibility()
	_refresh_nat_copy_and_ip()

func _build_direct_controls() -> void:
	var endpoint_row := HBoxContainer.new()
	endpoint_row.add_theme_constant_override("separation", 6)
	direct_content.add_child(endpoint_row)

	address_input = LineEdit.new()
	address_input.text = "127.0.0.1"
	address_input.placeholder_text = "Host IP or IP:Port"
	address_input.tooltip_text = "Enter the host's LAN IPv4 address (or IP:Port). Use 127.0.0.1 for local loopback testing."
	address_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	address_input.custom_minimum_size = Vector2(150, 36)
	address_input.text_submitted.connect(func(_text: String): _normalize_address_input())
	address_input.focus_exited.connect(_normalize_address_input)
	endpoint_row.add_child(address_input)

	var port_label := Label.new()
	port_label.text = "UDP"
	port_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	port_label.add_theme_font_size_override("font_size", 13)
	port_label.add_theme_color_override("font_color", WorkspaceTheme.MUTED)
	endpoint_row.add_child(port_label)

	port_spin = SpinBox.new()
	port_spin.min_value = LanInfo.MIN_PORT
	port_spin.max_value = LanInfo.MAX_PORT
	port_spin.step = 1
	port_spin.value = LanInfo.DEFAULT_PORT
	port_spin.custom_minimum_size = Vector2(88, 36)
	port_spin.tooltip_text = "UDP port for ENet direct connections (%d–%d, default %d)." % [LanInfo.MIN_PORT, LanInfo.MAX_PORT, LanInfo.DEFAULT_PORT]
	port_spin.value_changed.connect(func(_val: float): _refresh_nat_copy_and_ip())
	endpoint_row.add_child(port_spin)

	var action_row := HBoxContainer.new()
	action_row.add_theme_constant_override("separation", 6)
	direct_content.add_child(action_row)

	host_button = _make_button(action_row, "Host LAN", "Start hosting this match directly on your machine.", "host", false)
	host_button.pressed.connect(func():
		_normalize_address_input()
		host_requested.emit()
	)
	join_button = _make_button(action_row, "Join", "Connect to the host IP and UDP port above.", "join", false)
	join_button.pressed.connect(func():
		_normalize_address_input()
		join_requested.emit()
	)
	spectate_button = _make_button(action_row, UiText.t("UI_LAN_SPECTATE", "Spectate"), "Connect as a read-only Spectator.", "focus", false)
	spectate_button.pressed.connect(func():
		_normalize_address_input()
		spectate_requested.emit()
	)

	var discovery_row := HBoxContainer.new()
	discovery_row.add_theme_constant_override("separation", 6)
	direct_content.add_child(discovery_row)
	discovered_picker = OptionButton.new()
	discovered_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	discovered_picker.add_item(UiText.t("UI_LAN_DISCOVERED_GAMES", "Discovered LAN games (%d)", [0]), -1)
	discovered_picker.item_selected.connect(func(idx: int):
		var meta: Variant = discovered_picker.get_item_metadata(idx)
		if meta is Dictionary and address_input != null:
			address_input.text = str(meta.get("address", "127.0.0.1"))
			set_port(int(meta.get("port", LanInfo.DEFAULT_PORT)))
	)
	discovery_row.add_child(discovered_picker)
	refresh_hosts_button = _make_button(discovery_row, UiText.t("UI_LAN_SCAN", "Scan LAN"), "Scan local network for hosted matches.", "reload", false)
	refresh_hosts_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	refresh_hosts_button.custom_minimum_size = Vector2(98, 34)
	refresh_hosts_button.pressed.connect(func(): discovery_refresh_requested.emit())

	var clock_row := HBoxContainer.new()
	clock_row.add_theme_constant_override("separation", 6)
	direct_content.add_child(clock_row)
	var clock_lbl := Label.new()
	clock_lbl.name = "ClockLabel"
	clock_lbl.text = UiText.t("UI_LAN_CHESS_CLOCK", "Chess clock")
	clock_lbl.add_theme_font_size_override("font_size", 13)
	clock_row.add_child(clock_lbl)
	clock_picker = OptionButton.new()
	clock_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for entry: Dictionary in [{"label": UiText.t("UI_LAN_CLOCK_OFF", "Off"), "min": 0}, {"label": "15 min", "min": 15}, {"label": "30 min", "min": 30}, {"label": "60 min", "min": 60}, {"label": "90 min", "min": 90}]:
		clock_picker.add_item(str(entry.label), int(entry.min))
	clock_picker.item_selected.connect(func(_idx: int): clock_preset_changed.emit(float(clock_picker.get_selected_id())))
	clock_row.add_child(clock_picker)

	var ip_row := HBoxContainer.new()
	ip_row.add_theme_constant_override("separation", 6)
	direct_content.add_child(ip_row)

	lan_ip_label = Label.new()
	lan_ip_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lan_ip_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lan_ip_label.max_lines_visible = -1
	lan_ip_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	lan_ip_label.add_theme_font_size_override("font_size", 13)
	lan_ip_label.add_theme_color_override("font_color", WorkspaceTheme.MUTED)
	ip_row.add_child(lan_ip_label)

	copy_button = _make_button(ip_row, "Copy address", "Copy this computer's LAN IP:Port for Player 2.", "copy", false)
	copy_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	copy_button.custom_minimum_size = Vector2(124, 34)
	copy_button.pressed.connect(_copy_primary_endpoint)

	refresh_ip_button = _make_button(ip_row, "Refresh IP", "Re-scan local network interfaces.", "reload", false)
	refresh_ip_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	refresh_ip_button.custom_minimum_size = Vector2(104, 34)
	refresh_ip_button.pressed.connect(refresh_local_addresses)

	feedback_label = Label.new()
	feedback_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	feedback_label.max_lines_visible = -1
	feedback_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	feedback_label.add_theme_font_size_override("font_size", 13)
	feedback_label.add_theme_color_override("font_color", Color("9cc8a8"))
	feedback_label.visible = false
	direct_content.add_child(feedback_label)

	var recovery_help := Label.new()
	recovery_help.text = "Joining reserves your seat on this computer. To return after a disconnect or host restart, choose the same setup options, then select Join."
	recovery_help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	recovery_help.max_lines_visible = -1
	recovery_help.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	recovery_help.add_theme_font_size_override("font_size", 13)
	direct_content.add_child(recovery_help)

	visual_readiness_label = Label.new()
	visual_readiness_label.text = UiText.t("UI_LAN_VISUAL_NOTE", "3D models stay strictly local to each PC; only unit types and loadout IDs travel over LAN.")
	visual_readiness_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	visual_readiness_label.max_lines_visible = -1
	visual_readiness_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	visual_readiness_label.add_theme_font_size_override("font_size", 12)
	visual_readiness_label.add_theme_color_override("font_color", WorkspaceTheme.MUTED)
	direct_content.add_child(visual_readiness_label)

	nat_toggle = CheckButton.new()
	nat_toggle.text = "LAN & NAT connection guide"
	nat_toggle.tooltip_text = "Show firewall, router port-forwarding, and VPN notes for direct two-player matches."
	nat_toggle.toggled.connect(func(expanded: bool):
		nat_guidance_label.visible = expanded
	)
	direct_content.add_child(nat_toggle)

	nat_guidance_label = Label.new()
	nat_guidance_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nat_guidance_label.max_lines_visible = -1
	nat_guidance_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	nat_guidance_label.add_theme_font_size_override("font_size", 13)
	nat_guidance_label.add_theme_color_override("font_color", WorkspaceTheme.TEXT)
	nat_guidance_label.visible = false
	direct_content.add_child(nat_guidance_label)
	_refresh_nat_copy_and_ip()

func _build_online_controls() -> void:
	online_server_label = Label.new()
	online_server_label.text = UiText.t("UI_ONLINE_SERVER_LABEL", "Relay / Noray Server")
	online_server_label.add_theme_font_size_override("font_size", 13)
	online_server_label.add_theme_color_override("font_color", WorkspaceTheme.MUTED)
	online_content.add_child(online_server_label)
	online_server_input = LineEdit.new()
	online_server_input.text = _load_saved_online_server()
	online_server_input.placeholder_text = UiText.t("UI_ONLINE_SERVER_PLACEHOLDER", "relay.example.com:8890")
	online_server_input.tooltip_text = UiText.t("UI_ONLINE_SERVER_TOOLTIP", "Noray server host:port. Leave blank until you have a relay server or self-host guide configured.")
	online_server_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	online_server_input.custom_minimum_size = Vector2(180, 36)
	online_server_input.text_submitted.connect(func(_text: String): _commit_online_server())
	online_server_input.focus_exited.connect(_commit_online_server)
	online_content.add_child(online_server_input)

	online_self_host_label = Label.new()
	online_self_host_label.text = UiText.t("UI_ONLINE_SELF_HOST_TIP", "Experimental: no default server is bundled. Enter a Noray relay or self-host: docker run -p 8890:8890 -p 8809:8809/udp ... ghcr.io/foxssake/noray:main")
	online_self_host_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	online_self_host_label.max_lines_visible = -1
	online_self_host_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	online_self_host_label.add_theme_font_size_override("font_size", 12)
	online_self_host_label.add_theme_color_override("font_color", WorkspaceTheme.MUTED)
	online_content.add_child(online_self_host_label)

	var host_row := HBoxContainer.new()
	host_row.add_theme_constant_override("separation", 6)
	online_content.add_child(host_row)
	online_host_button = _make_button(host_row, UiText.t("UI_ONLINE_HOST_BUTTON", "Host Online"), UiText.t("UI_ONLINE_HOST_TIP", "Register a room code and wait for an online player or spectator."), "host", true)
	online_host_button.pressed.connect(_on_online_host_pressed)

	var room_row := HBoxContainer.new()
	room_row.add_theme_constant_override("separation", 6)
	online_content.add_child(room_row)
	online_room_input = LineEdit.new()
	online_room_input.placeholder_text = UiText.t("UI_ONLINE_ROOM_PLACEHOLDER", "Room code (e.g. OT-7K3M-9P2X)")
	online_room_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	online_room_input.custom_minimum_size = Vector2(160, 36)
	online_room_input.text_submitted.connect(func(_text: String): _on_online_join_pressed())
	room_row.add_child(online_room_input)

	var join_actions := HBoxContainer.new()
	join_actions.add_theme_constant_override("separation", 6)
	online_content.add_child(join_actions)
	online_join_button = _make_button(join_actions, UiText.t("UI_ONLINE_JOIN_BUTTON", "Join Online"), "Join the host using the room code above.", "join", false)
	online_join_button.pressed.connect(_on_online_join_pressed)
	online_spectate_button = _make_button(join_actions, UiText.t("UI_ONLINE_SPECTATE_BUTTON", "Spectate Online"), "Spectate the online room using the room code above.", "focus", false)
	online_spectate_button.pressed.connect(func():
		if _validate_online_inputs(false):
			online_spectate_requested.emit()
	)
	online_cancel_button = _make_button(join_actions, UiText.t("UI_ONLINE_CANCEL_BUTTON", "Cancel"), "Cancel the pending online connection attempt.", "close", false)
	online_cancel_button.visible = false
	online_cancel_button.pressed.connect(func(): online_cancel_requested.emit())

	online_room_label = Label.new()
	online_room_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	online_room_label.max_lines_visible = -1
	online_room_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	online_room_label.add_theme_font_size_override("font_size", 14)
	online_room_label.add_theme_color_override("font_color", Color("f2df83"))
	online_room_label.visible = false
	online_content.add_child(online_room_label)

	online_copy_code_button = _make_button(online_content, UiText.t("UI_ONLINE_COPY_CODE_BUTTON", "Copy Code"), "Copy the room code to the clipboard.", "copy", false)
	online_copy_code_button.visible = false
	online_copy_code_button.pressed.connect(_copy_room_code)

	online_transport_label = Label.new()
	online_transport_label.text = UiText.t("UI_ONLINE_TRANSPORT_PENDING", "Transport pending")
	online_transport_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	online_transport_label.max_lines_visible = -1
	online_transport_label.add_theme_font_size_override("font_size", 13)
	online_transport_label.add_theme_color_override("font_color", Color("8ad9a7"))
	online_transport_label.visible = false
	online_content.add_child(online_transport_label)

	online_status_label = Label.new()
	online_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	online_status_label.max_lines_visible = -1
	online_status_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	online_status_label.add_theme_font_size_override("font_size", 13)
	online_status_label.add_theme_color_override("font_color", Color("9cc8a8"))
	online_status_label.visible = false
	online_content.add_child(online_status_label)

	online_fallback_label = Label.new()
	online_fallback_label.text = UiText.t("UI_ONLINE_FALLBACK_HELP", "If the relay is unavailable, use Direct LAN or a VPN with a port-forwarded host.")
	online_fallback_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	online_fallback_label.max_lines_visible = -1
	online_fallback_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	online_fallback_label.add_theme_font_size_override("font_size", 12)
	online_fallback_label.add_theme_color_override("font_color", WorkspaceTheme.MUTED)
	online_content.add_child(online_fallback_label)

func _sync_mode_visibility() -> void:
	if direct_content != null:
		direct_content.visible = mode == "direct"
	if online_content != null:
		online_content.visible = mode == "online"
	if mode_picker != null:
		mode_picker.select(0 if mode == "direct" else 1)

func _commit_online_server() -> void:
	if online_server_input == null:
		return
	var text := online_server_input.text.strip_edges()
	_save_online_server(text)
	if not text.is_empty():
		var parsed: Dictionary = NorayClientScript.parse_server_address(text)
		if not str(parsed.get("error", "")).is_empty():
			_set_online_feedback(str(parsed.error), true)
		elif _online_state == "failed" or _online_state == "idle":
			_set_online_feedback("", false)

func _validate_online_inputs(require_room: bool) -> bool:
	var server_text := online_server_text()
	if server_text.strip_edges().is_empty():
		_set_online_feedback(UiText.t("UI_ONLINE_SERVER_REQUIRED", "Enter a Relay / Noray Server address first."), true)
		return false
	var parsed: Dictionary = NorayClientScript.parse_server_address(server_text)
	if not str(parsed.get("error", "")).is_empty():
		_set_online_feedback(str(parsed.error), true)
		return false
	if require_room and online_room_code().strip_edges().is_empty():
		_set_online_feedback(UiText.t("UI_ONLINE_ROOM_REQUIRED", "Enter a room code first."), true)
		return false
	_save_online_server(server_text)
	return true

func _on_online_host_pressed() -> void:
	if _validate_online_inputs(false):
		online_host_requested.emit()

func _on_online_join_pressed() -> void:
	if _validate_online_inputs(true):
		online_join_requested.emit()

func _copy_room_code() -> void:
	if _online_room_oid.is_empty():
		return
	DisplayServer.clipboard_set(_online_room_oid)
	_set_online_feedback(UiText.t("UI_ONLINE_COPIED", "Copied room code %s.", [_online_room_oid]), false)

func _set_online_feedback(text: String, is_error: bool) -> void:
	if online_status_label == null:
		return
	online_status_label.text = text
	online_status_label.visible = not text.is_empty()
	online_status_label.add_theme_color_override("font_color", Color("e68a8a") if is_error else Color("9cc8a8"))

func apply_online_status(state: String, detail: String) -> void:
	_online_state = state
	_online_detail = detail
	var message := detail
	var is_error := state == "failed"
	match state:
		"idle", "cancelled":
			message = UiText.t("UI_ONLINE_CANCELLED", "Online connection cancelled.")
		"registering_host", "registering_remote":
			message = UiText.t("UI_ONLINE_REGISTERING", "Registering with Noray…")
		"connecting", "connecting_room", "connecting_nat", "connecting_relay":
			message = UiText.t("UI_ONLINE_CONNECTING", "Connecting via room code…")
		"retrying_relay":
			message = UiText.t("UI_ONLINE_RETRYING_RELAY", "NAT punch failed — retrying via UDP Relay…")
		"room_ready":
			message = UiText.t("UI_ONLINE_WAITING_PLAYER", "Share this room code. Waiting for a player or spectator…")
		"failed":
			if detail.is_empty():
				message = UiText.t("UI_ONLINE_UNREACHABLE", "Could not reach the Relay / Noray server. Check the address or self-host guide.")
		_:
			pass
	if state == "failed" or state == "retrying_relay":
		online_transport_label.visible = state == "retrying_relay" or not _online_transport_mode.is_empty()
		if state == "failed":
			online_transport_label.visible = false
	_set_online_feedback(message, is_error)
	if state == "idle" or state == "cancelled":
		set_online_connecting(false)

func apply_online_room(oid: String) -> void:
	_online_room_oid = oid
	if online_room_label != null:
		online_room_label.text = UiText.t("UI_ONLINE_ROOM_LABEL", "Room Code: %s", [oid])
		online_room_label.visible = not oid.is_empty()
	if online_copy_code_button != null:
		online_copy_code_button.visible = not oid.is_empty()

func set_online_room(oid: String) -> void:
	apply_online_room(oid)

func set_online_transport_mode(transport_mode: String) -> void:
	_online_transport_mode = transport_mode
	if online_transport_label == null:
		return
	if transport_mode == "direct":
		online_transport_label.text = UiText.t("UI_ONLINE_TRANSPORT_DIRECT", "Direct P2P")
		online_transport_label.visible = true
	elif transport_mode == "relay":
		online_transport_label.text = UiText.t("UI_ONLINE_TRANSPORT_RELAY", "UDP Relay")
		online_transport_label.visible = true
	else:
		online_transport_label.text = UiText.t("UI_ONLINE_TRANSPORT_PENDING", "Transport pending")
		online_transport_label.visible = false

func set_online_connecting(connecting: bool) -> void:
	_online_connecting = connecting
	if online_cancel_button != null:
		online_cancel_button.visible = connecting
	if online_host_button != null:
		online_host_button.disabled = connecting
	if online_join_button != null:
		online_join_button.disabled = connecting
	if online_spectate_button != null:
		online_spectate_button.disabled = connecting
	if online_server_input != null:
		online_server_input.editable = not connecting
	if online_room_input != null:
		online_room_input.editable = not connecting

func selected_mode() -> String:
	return mode

func set_mode(next_mode: String) -> void:
	mode = next_mode if next_mode in ["direct", "online"] else "direct"
	_sync_mode_visibility()

func online_server_text() -> String:
	return online_server_input.text if online_server_input != null else ""

func set_online_server(text: String) -> void:
	if online_server_input != null:
		online_server_input.text = text

func online_room_code() -> String:
	return online_room_input.text.strip_edges() if online_room_input != null else ""

func set_online_room_code(text: String) -> void:
	if online_room_input != null:
		online_room_input.text = text

func set_online_status(state: String, detail: String = "") -> void:
	apply_online_status(state, detail)

func set_feedback(text: String, is_error: bool = false) -> void:
	if feedback_label == null:
		return
	feedback_label.text = text
	feedback_label.visible = not text.is_empty()
	feedback_label.add_theme_color_override("font_color", Color("e68a8a") if is_error else Color("9cc8a8"))

func set_discovered_hosts(hosts: Array[Dictionary]) -> void:
	if discovered_picker == null:
		return
	discovered_picker.clear()
	discovered_picker.add_item(UiText.t("UI_LAN_DISCOVERED_GAMES", "Discovered LAN games (%d)", [hosts.size()]), -1)
	for i in hosts.size():
		var h: Dictionary = hosts[i]
		discovered_picker.add_item("%s · %s (%s:%d)" % [str(h.get("host_name", "Host")), str(h.get("mission", "Match")), str(h.get("address", "127.0.0.1")), int(h.get("port", LanInfo.DEFAULT_PORT))], i)
		discovered_picker.set_item_metadata(discovered_picker.item_count - 1, h)

func apply_localization() -> void:
	if mode_label != null:
		mode_label.text = UiText.t("UI_NETWORK_MODE_LABEL", "Connection mode")
	if mode_picker != null and mode_picker.item_count >= 2:
		mode_picker.set_item_text(0, UiText.t("UI_NETWORK_MODE_DIRECT", "Direct LAN"))
		mode_picker.set_item_text(1, UiText.t("UI_NETWORK_MODE_ONLINE", "Online (Room Code · Experimental)"))
	if online_server_label != null:
		online_server_label.text = UiText.t("UI_ONLINE_SERVER_LABEL", "Relay / Noray Server")
	if online_server_input != null:
		online_server_input.placeholder_text = UiText.t("UI_ONLINE_SERVER_PLACEHOLDER", "relay.example.com:8890")
		online_server_input.tooltip_text = UiText.t("UI_ONLINE_SERVER_TOOLTIP", "Noray server host:port. Leave blank until you have a relay server or self-host guide configured.")
	if online_self_host_label != null:
		online_self_host_label.text = UiText.t("UI_ONLINE_SELF_HOST_TIP", "Experimental: no default server is bundled. Enter a Noray relay or self-host: docker run -p 8890:8890 -p 8809:8809/udp ... ghcr.io/foxssake/noray:main")
	if online_host_button != null:
		online_host_button.text = UiText.t("UI_ONLINE_HOST_BUTTON", "Host Online")
		online_host_button.tooltip_text = UiText.t("UI_ONLINE_HOST_TIP", "Register a room code and wait for an online player or spectator.")
	if online_room_input != null:
		online_room_input.placeholder_text = UiText.t("UI_ONLINE_ROOM_PLACEHOLDER", "Room code (e.g. OT-7K3M-9P2X)")
	if online_join_button != null:
		online_join_button.text = UiText.t("UI_ONLINE_JOIN_BUTTON", "Join Online")
	if online_spectate_button != null:
		online_spectate_button.text = UiText.t("UI_ONLINE_SPECTATE_BUTTON", "Spectate Online")
	if online_cancel_button != null:
		online_cancel_button.text = UiText.t("UI_ONLINE_CANCEL_BUTTON", "Cancel")
	if online_copy_code_button != null:
		online_copy_code_button.text = UiText.t("UI_ONLINE_COPY_CODE_BUTTON", "Copy Code")
	if online_fallback_label != null:
		online_fallback_label.text = UiText.t("UI_ONLINE_FALLBACK_HELP", "If the relay is unavailable, use Direct LAN or a VPN with a port-forwarded host.")
	if online_room_label != null and not _online_room_oid.is_empty():
		online_room_label.text = UiText.t("UI_ONLINE_ROOM_LABEL", "Room Code: %s", [_online_room_oid])
	if online_transport_label != null:
		set_online_transport_mode(_online_transport_mode)
	if _online_state != "idle" or not _online_detail.is_empty():
		apply_online_status(_online_state, _online_detail)
	if spectate_button != null:
		spectate_button.text = UiText.t("UI_LAN_SPECTATE", "Spectate")
	if refresh_hosts_button != null:
		refresh_hosts_button.text = UiText.t("UI_LAN_SCAN", "Scan LAN")
	var clock_lbl := get_node_or_null("ClockLabel") as Label
	if clock_lbl == null:
		for child in direct_content.get_children():
			if child is HBoxContainer:
				var maybe := child.get_node_or_null("ClockLabel") as Label
				if maybe != null:
					clock_lbl = maybe
					break
	if clock_lbl != null:
		clock_lbl.text = UiText.t("UI_LAN_CHESS_CLOCK", "Chess clock")
	if clock_picker != null and clock_picker.item_count > 0:
		clock_picker.set_item_text(0, UiText.t("UI_LAN_CLOCK_OFF", "Off"))
	if discovered_picker != null and discovered_picker.item_count > 0:
		discovered_picker.set_item_text(0, UiText.t("UI_LAN_DISCOVERED_GAMES", "Discovered LAN games (%d)", [maxi(0, discovered_picker.item_count - 1)]))

func selected_clock_minutes() -> float:
	if clock_picker == null:
		return 0.0
	return float(maxi(0, clock_picker.get_selected_id()))

func selected_port() -> int:
	if port_spin == null:
		return LanInfo.DEFAULT_PORT
	return clampi(int(port_spin.value), LanInfo.MIN_PORT, LanInfo.MAX_PORT)

func set_port(port: int) -> void:
	if port_spin != null:
		port_spin.value = clampi(port, LanInfo.MIN_PORT, LanInfo.MAX_PORT)
	_refresh_nat_copy_and_ip()

func refresh_local_addresses() -> void:
	_refresh_nat_copy_and_ip()

func set_visual_readiness(text: String) -> void:
	if visual_readiness_label == null:
		return
	visual_readiness_label.text = text if not text.is_empty() else UiText.t("UI_LAN_VISUAL_NOTE", "3D models stay strictly local to each PC; only unit types and loadout IDs travel over LAN.")

func _normalize_address_input() -> void:
	if address_input == null:
		return
	var parsed := LanInfo.parse_address_input(address_input.text, selected_port())
	if str(parsed.address) != address_input.text:
		address_input.text = str(parsed.address)
	if int(parsed.port) != selected_port():
		set_port(int(parsed.port))

func _refresh_nat_copy_and_ip() -> void:
	var port := selected_port()
	var addresses := LanInfo.local_lan_ipv4_addresses()
	if lan_ip_label != null:
		if addresses.is_empty():
			lan_ip_label.text = "No LAN IPv4 detected · Loopback 127.0.0.1:%d" % port
		else:
			var formatted: Array[String] = []
			for ip: String in addresses:
				formatted.append(LanInfo.format_endpoint(ip, port))
			lan_ip_label.text = "This PC LAN address: " + " · ".join(formatted)
	if nat_guidance_label != null:
		nat_guidance_label.text = LanInfo.nat_guidance_text(port)

func _copy_primary_endpoint() -> void:
	var endpoint := LanInfo.format_endpoint(LanInfo.primary_lan_address(), selected_port())
	DisplayServer.clipboard_set(endpoint)
	if feedback_label != null:
		feedback_label.text = "Copied %s to clipboard." % endpoint
		feedback_label.visible = true

func _make_button(parent: Node, label: String, tip: String, icon_key: String, primary: bool) -> Button:
	var button := Button.new()
	button.text = label
	button.tooltip_text = tip
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size.y = 36
	button.clip_text = false
	button.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	WorkspaceTheme.decorate_button(button, icon_key, primary)
	parent.add_child(button)
	return button
