extends PanelContainer
## In-match LAN status and reconnect/seat-release banner shown only when host is paused or guest dropped.

const LanInfo = preload("res://scripts/network/lan_connection_info.gd")
const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiTheme = preload("res://scripts/ui/theme/ui_theme.gd")
const WorkspaceTheme = preload("res://scripts/ui/workspace_theme.gd")

signal reconnect_requested
signal dismiss_reconnect_requested
signal release_seat_requested

var title_label: Label
var detail_label: Label
var copy_button: Button
var release_button: Button
var reconnect_button: Button
var dismiss_button: Button
var release_dialog: ConfirmationDialog
var current_endpoint := ""

func _ready() -> void:
	theme = UiTheme.build()
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_theme_stylebox_override("panel", UiTheme.make_accent_bar_box(UiTokens.SURFACE_MODAL, UiTokens.WARN, "left", 3, UiTokens.border_emphasis(), UiTokens.RADIUS_MD, 12.0, 8.0))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	add_child(row)

	var text_col := VBoxContainer.new()
	text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_col.add_theme_constant_override("separation", 2)
	row.add_child(text_col)

	title_label = Label.new()
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_label.max_lines_visible = -1
	title_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	title_label.add_theme_font_size_override("font_size", 15)
	title_label.add_theme_color_override("font_color", WorkspaceTheme.GOLD_HIGHLIGHT)
	text_col.add_child(title_label)

	detail_label = Label.new()
	detail_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_label.max_lines_visible = -1
	detail_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	detail_label.add_theme_font_size_override("font_size", 13)
	detail_label.add_theme_color_override("font_color", WorkspaceTheme.TEXT)
	text_col.add_child(detail_label)

	copy_button = _button(row, "Copy LAN address", "Copy this host's IP:Port for Player 2.", "copy", false)
	copy_button.pressed.connect(func():
		if not current_endpoint.is_empty():
			DisplayServer.clipboard_set(current_endpoint)
			detail_label.text = "Copied %s. Player 2 can join on this endpoint." % current_endpoint
	)
	release_button = _button(row, "Release reserved seat", "Clear the current Seat 2 reservation so a different computer or profile can join.", "connection", false)
	release_button.pressed.connect(func():
		if release_dialog != null:
			release_dialog.popup_centered()
	)
	reconnect_button = _button(row, "Reconnect", "Reconnect to the last host using your saved seat credential.", "join", true)
	reconnect_button.pressed.connect(func(): reconnect_requested.emit())
	dismiss_button = _button(row, "Stay offline", "Dismiss reconnect and remain in offline preview.", "close", false)
	dismiss_button.pressed.connect(func(): dismiss_reconnect_requested.emit())

	release_dialog = ConfirmationDialog.new()
	release_dialog.title = "Release reserved seat"
	release_dialog.ok_button_text = "Release seat"
	release_dialog.dialog_text = "Allow a different guest profile or computer to claim Seat 2?\n\nThe previous guest credential will no longer authenticate for this hosted match."
	release_dialog.confirmed.connect(func(): release_seat_requested.emit())
	add_child(release_dialog)
	visible = false

func sync_state(mode: String, guest_id: int, seat_claimed: bool, port: int, has_reconnect_target: bool, reconnect_endpoint: String, in_match: bool, menu_visible: bool, overlay_open: bool) -> void:
	if menu_visible or overlay_open:
		visible = false
		return
	if mode == "host" and guest_id == 0 and in_match:
		current_endpoint = LanInfo.format_endpoint(LanInfo.primary_lan_address(), port)
		visible = true
		title_label.text = "LAN MATCH PAUSED — WAITING FOR PLAYER 2" if seat_claimed else "HOSTING LAN — WAITING FOR PLAYER 2"
		detail_label.text = (
			"Player 2's seat remains reserved. Share %s (UDP %d) so they can reconnect, or release the seat if they lost their local credential." % [current_endpoint, port]
			if seat_claimed else
			"Share %s (UDP %d) with Player 2. Allow inbound UDP %d in your firewall." % [current_endpoint, port, port]
		)
		copy_button.visible = true
		release_button.visible = seat_claimed
		reconnect_button.visible = false
		dismiss_button.visible = false
		return
	if mode == "local" and has_reconnect_target:
		current_endpoint = ""
		visible = true
		title_label.text = "HOST CONNECTION LOST"
		detail_label.text = "Disconnected from %s. Reconnect to restore the live match with your saved seat credential." % reconnect_endpoint
		copy_button.visible = false
		release_button.visible = false
		reconnect_button.visible = true
		dismiss_button.visible = true
		return
	visible = false

func _button(parent: Node, text: String, tip: String, icon_key: String, primary: bool) -> Button:
	var button := Button.new()
	button.text = text
	button.tooltip_text = tip
	button.custom_minimum_size = Vector2(0, 36)
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	WorkspaceTheme.decorate_button(button, icon_key, primary)
	parent.add_child(button)
	return button
