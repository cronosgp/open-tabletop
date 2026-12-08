class_name SlideDrawer
extends PanelContainer
## Non-blocking edge drawer keeping the 3D battlefield open alongside reference/mission/log views.

signal closed

const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiTheme = preload("res://scripts/ui/theme/ui_theme.gd")

var title_label: Label
var subtitle_label: Label
var close_button: Button
var toolbar_slot: HBoxContainer
var body_vbox: VBoxContainer
var scroll: ScrollContainer


func _init(drawer_title: String = "Details", side: String = "right") -> void:
	theme_type_variation = &"ElevatedPanel"
	visible = false
	var border_box := UiTheme.make_box(UiTokens.SURFACE_MODAL, UiTokens.border_emphasis(), UiTokens.RADIUS_LG, 1, 14.0, 12.0, 14)
	if side == "left":
		border_box.corner_radius_top_left = 0
		border_box.corner_radius_bottom_left = 0
	else:
		border_box.corner_radius_top_right = 0
		border_box.corner_radius_bottom_right = 0
	add_theme_stylebox_override(&"panel", border_box)

	var root := VBoxContainer.new()
	root.add_theme_constant_override(&"separation", 10)
	add_child(root)

	var header := HBoxContainer.new()
	header.add_theme_constant_override(&"separation", 8)
	root.add_child(header)

	var titles := VBoxContainer.new()
	titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titles.add_theme_constant_override(&"separation", 2)
	header.add_child(titles)

	title_label = Label.new()
	title_label.text = drawer_title
	UiTheme.apply_display_font(title_label, 22, true)
	titles.add_child(title_label)

	subtitle_label = Label.new()
	subtitle_label.visible = false
	UiTheme.apply_text_style(subtitle_label, UiTokens.TEXT_CAPTION, "regular", UiTokens.INK_SECONDARY)
	titles.add_child(subtitle_label)

	close_button = Button.new()
	close_button.text = "Close"
	close_button.focus_mode = Control.FOCUS_ALL
	UiTheme.apply_ghost(close_button)
	close_button.pressed.connect(func() -> void: close_drawer())
	header.add_child(close_button)

	toolbar_slot = HBoxContainer.new()
	toolbar_slot.visible = false
	toolbar_slot.add_theme_constant_override(&"separation", 6)
	root.add_child(toolbar_slot)

	root.add_child(HSeparator.new())

	scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)

	body_vbox = VBoxContainer.new()
	body_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body_vbox.add_theme_constant_override(&"separation", 10)
	scroll.add_child(body_vbox)


func open_drawer(drawer_title: String = "", subtitle: String = "") -> void:
	if not drawer_title.is_empty():
		title_label.text = drawer_title
	subtitle_label.text = subtitle
	subtitle_label.visible = not subtitle.is_empty()
	visible = true


func close_drawer() -> void:
	if not visible:
		return
	visible = false
	closed.emit()
