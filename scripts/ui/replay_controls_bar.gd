extends PanelContainer
## Read-only replay playback HUD bar for stepping, scrubbing, and auto-playing a verified replay bundle.

const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiTheme = preload("res://scripts/ui/theme/ui_theme.gd")
const WorkspaceTheme = preload("res://scripts/ui/workspace_theme.gd")

signal step_requested(index: int)
signal play_toggled(playing: bool)
signal speed_changed(seconds_per_step: float)
signal exit_requested

var status_label: Label
var event_label: Label
var scrubber: HSlider
var first_button: Button
var prev_button: Button
var play_button: Button
var next_button: Button
var last_button: Button
var speed_picker: OptionButton
var exit_button: Button
var _ignore_slider := false
var _playing := false

func _ready() -> void:
	theme = UiTheme.build()
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_theme_stylebox_override("panel", UiTheme.make_box(UiTokens.SURFACE_MODAL, UiTokens.border_emphasis(), UiTokens.RADIUS_LG, 1, 14.0, 10.0, 12))
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	add_child(column)

	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 8)
	column.add_child(top_row)

	status_label = Label.new()
	status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.max_lines_visible = -1
	status_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	status_label.add_theme_font_size_override("font_size", 15)
	status_label.add_theme_color_override("font_color", WorkspaceTheme.GOLD_HIGHLIGHT)
	top_row.add_child(status_label)

	exit_button = Button.new()
	exit_button.text = "Exit Replay"
	exit_button.tooltip_text = "Leave read-only replay mode without modifying any match or save."
	exit_button.custom_minimum_size = Vector2(118, 34)
	exit_button.pressed.connect(func(): exit_requested.emit())
	WorkspaceTheme.decorate_button(exit_button, "exit")
	top_row.add_child(exit_button)

	event_label = Label.new()
	event_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	event_label.max_lines_visible = 2
	event_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	event_label.add_theme_font_size_override("font_size", 13)
	event_label.add_theme_color_override("font_color", WorkspaceTheme.TEXT)
	column.add_child(event_label)

	scrubber = HSlider.new()
	scrubber.min_value = 0
	scrubber.max_value = 0
	scrubber.step = 1
	scrubber.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scrubber.value_changed.connect(func(val: float):
		if not _ignore_slider:
			step_requested.emit(int(val))
	)
	column.add_child(scrubber)

	var controls := HBoxContainer.new()
	controls.add_theme_constant_override("separation", 6)
	column.add_child(controls)

	first_button = _button(controls, "First", "Jump to the starting record.", "previous", func(): step_requested.emit(0))
	prev_button = _button(controls, "Prev", "Step back one record.", "previous", func(): step_requested.emit(int(scrubber.value) - 1))
	play_button = _button(controls, "Play", "Play or pause automatic step playback.", "play", func():
		_playing = not _playing
		_sync_play_button()
		play_toggled.emit(_playing)
	)
	next_button = _button(controls, "Next", "Step forward one record.", "next", func(): step_requested.emit(int(scrubber.value) + 1))
	last_button = _button(controls, "Last", "Jump to the final record.", "next", func(): step_requested.emit(int(scrubber.max_value)))

	speed_picker = OptionButton.new()
	speed_picker.add_item("0.5x", 0)
	speed_picker.set_item_metadata(0, 1.4)
	speed_picker.add_item("1x", 1)
	speed_picker.set_item_metadata(1, 0.75)
	speed_picker.add_item("2x", 2)
	speed_picker.set_item_metadata(2, 0.35)
	speed_picker.select(1)
	speed_picker.custom_minimum_size = Vector2(82, 34)
	speed_picker.item_selected.connect(func(idx: int):
		speed_changed.emit(float(speed_picker.get_item_metadata(idx)))
	)
	controls.add_child(speed_picker)
	visible = false

func sync_view(meta: Dictionary, playing: bool) -> void:
	_playing = playing
	_sync_play_button()
	var idx := int(meta.get("index", 0))
	var total := int(meta.get("total", 0))
	var round_num := int(meta.get("round", 0))
	var active_p := int(meta.get("active", 1))
	var phase := str(meta.get("phase", "")).replace("_", " ").capitalize()
	status_label.text = "REPLAY (READ-ONLY) · Step %d / %d · Round %d · %s · P%d" % [idx + 1 if total > 0 else 0, total, round_num, phase, active_p]

	var messages: Array = meta.get("messages", [])
	var dice: Array = meta.get("dice", [])
	var headline := str(messages[-1]) if not messages.is_empty() else ("State checkpoint" if str(meta.get("kind", "")) == "checkpoint" else "Match state recorded")
	if not dice.is_empty():
		var rolls: Array[String] = []
		for d: Variant in dice:
			if d is Dictionary:
				rolls.append(str(d.get("value", "")))
		headline += " · D6: [%s]" % ", ".join(rolls)
	event_label.text = headline

	_ignore_slider = true
	scrubber.max_value = maxi(0, total - 1)
	scrubber.value = idx
	_ignore_slider = false

	first_button.disabled = idx <= 0
	prev_button.disabled = idx <= 0
	next_button.disabled = total <= 0 or idx >= total - 1
	last_button.disabled = total <= 0 or idx >= total - 1

func _sync_play_button() -> void:
	if play_button != null:
		play_button.text = "Pause" if _playing else "Play"

func _button(parent: Node, label: String, tip: String, icon_key: String, handler: Callable) -> Button:
	var btn := Button.new()
	btn.text = label
	btn.tooltip_text = tip
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.custom_minimum_size.y = 34
	btn.pressed.connect(handler)
	WorkspaceTheme.decorate_button(btn, icon_key, false)
	parent.add_child(btn)
	return btn
