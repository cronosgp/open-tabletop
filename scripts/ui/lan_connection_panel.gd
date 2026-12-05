extends VBoxContainer
## Setup panel for direct peer-to-peer LAN hosting, joining, port selection, and NAT guidance.

const LanInfo = preload("res://scripts/network/lan_connection_info.gd")
const WorkspaceTheme = preload("res://scripts/ui/workspace_theme.gd")

signal host_requested
signal join_requested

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

func _ready() -> void:
	add_theme_constant_override("separation", 8)
	_build()
	refresh_local_addresses()

func _build() -> void:
	var endpoint_row := HBoxContainer.new()
	endpoint_row.add_theme_constant_override("separation", 6)
	add_child(endpoint_row)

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
	add_child(action_row)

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

	var ip_row := HBoxContainer.new()
	ip_row.add_theme_constant_override("separation", 6)
	add_child(ip_row)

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
	add_child(feedback_label)

	var recovery_help := Label.new()
	recovery_help.text = "Joining reserves your seat on this computer. To return after a disconnect or host restart, choose the same setup options, then select Join."
	recovery_help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	recovery_help.max_lines_visible = -1
	recovery_help.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	recovery_help.add_theme_font_size_override("font_size", 13)
	add_child(recovery_help)

	nat_toggle = CheckButton.new()
	nat_toggle.text = "LAN & NAT connection guide"
	nat_toggle.tooltip_text = "Show firewall, router port-forwarding, and VPN notes for direct two-player matches."
	nat_toggle.toggled.connect(func(expanded: bool):
		nat_guidance_label.visible = expanded
	)
	add_child(nat_toggle)

	nat_guidance_label = Label.new()
	nat_guidance_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nat_guidance_label.max_lines_visible = -1
	nat_guidance_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	nat_guidance_label.add_theme_font_size_override("font_size", 13)
	nat_guidance_label.add_theme_color_override("font_color", WorkspaceTheme.TEXT)
	nat_guidance_label.visible = false
	add_child(nat_guidance_label)
	_refresh_nat_copy_and_ip()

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
