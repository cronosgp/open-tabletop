class_name ActionPanelFrame
extends PanelContainer
## Structured right-hand tactical panel shell with header, scrollable steps, inline reason,
## fixed primary CTA footer, and cleanly separated End-Phase footer.

const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiTheme = preload("res://scripts/ui/theme/ui_theme.gd")
const StepTrack = preload("res://scripts/ui/components/step_track.gd")

var header_label: Label
var step_track: StepTrack
var scroll: ScrollContainer
var body_vbox: VBoxContainer
var blocker_pill: PanelContainer
var blocker_label: Label
var primary_slot: VBoxContainer
var phase_divider: HSeparator
var phase_slot: VBoxContainer


func _init() -> void:
	theme_type_variation = &"ElevatedPanel"
	var root := VBoxContainer.new()
	root.add_theme_constant_override(&"separation", 8)
	add_child(root)

	header_label = Label.new()
	header_label.text = "TACTICAL ACTIONS"
	UiTheme.apply_display_font(header_label, 19, true)
	root.add_child(header_label)

	step_track = StepTrack.new()
	step_track.visible = false
	root.add_child(step_track)

	root.add_child(HSeparator.new())

	scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)

	body_vbox = VBoxContainer.new()
	body_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body_vbox.add_theme_constant_override(&"separation", 8)
	scroll.add_child(body_vbox)

	blocker_pill = PanelContainer.new()
	blocker_pill.visible = false
	blocker_pill.add_theme_stylebox_override(&"panel", UiTheme.make_box(UiTokens.WARN_BG, UiTokens.WARN, UiTokens.RADIUS_SM, 1, 9.0, 6.0))
	root.add_child(blocker_pill)

	blocker_label = Label.new()
	blocker_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UiTheme.apply_text_style(blocker_label, UiTokens.TEXT_CAPTION, "medium", UiTokens.WARN)
	blocker_pill.add_child(blocker_label)

	primary_slot = VBoxContainer.new()
	primary_slot.add_theme_constant_override(&"separation", 6)
	root.add_child(primary_slot)

	phase_divider = HSeparator.new()
	root.add_child(phase_divider)

	phase_slot = VBoxContainer.new()
	phase_slot.add_theme_constant_override(&"separation", 4)
	root.add_child(phase_slot)


func set_blocker(message: String, severity: String = "warn") -> void:
	var trimmed := message.strip_edges()
	blocker_pill.visible = not trimmed.is_empty()
	if trimmed.is_empty():
		return
	blocker_label.text = trimmed
	var accent := UiTokens.DANGER if severity == "danger" else (UiTokens.INFO if severity == "info" else UiTokens.WARN)
	var bg := UiTokens.DANGER_BG if severity == "danger" else (UiTokens.INFO_BG if severity == "info" else UiTokens.WARN_BG)
	blocker_pill.add_theme_stylebox_override(&"panel", UiTheme.make_box(bg, accent, UiTokens.RADIUS_SM, 1, 9.0, 6.0))
	UiTheme.apply_text_style(blocker_label, UiTokens.TEXT_CAPTION, "medium", accent)
