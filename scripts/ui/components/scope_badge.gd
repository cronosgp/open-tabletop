class_name ScopeBadge
extends PanelContainer
## Explicit semantic status/provenance pill (Supported, Partial, Legacy Draft, Blocked).

const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiTheme = preload("res://scripts/ui/theme/ui_theme.gd")

var _label: Label
var _tone: String = "info"


func _init(text: String = "", tone: String = "info", tip: String = "") -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	_label = Label.new()
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_label)
	set_scope(text, tone, tip)


func set_scope(text: String, tone: String = "info", tip: String = "") -> void:
	_tone = tone
	_label.text = text
	tooltip_text = tip
	refresh_theme()


func refresh_theme() -> void:
	var accent := UiTokens.INFO
	var bg := UiTokens.INFO_BG
	match _tone:
		"ok", "supported":
			accent = UiTokens.OK
			bg = UiTokens.OK_BG
		"warn", "partial":
			accent = UiTokens.WARN
			bg = UiTokens.WARN_BG
		"danger", "blocked":
			accent = UiTokens.DANGER
			bg = UiTokens.DANGER_BG
		"gold", "active":
			accent = UiTokens.GOLD_BRIGHT
			bg = UiTokens.GOLD_BG
		"neutral", "muted":
			accent = UiTokens.INK_SECONDARY
			bg = Color(0.14, 0.19, 0.27, 0.72)
	add_theme_stylebox_override(&"panel", UiTheme.make_box(bg, accent, UiTokens.RADIUS_PILL, 1, 9.0, 3.0))
	UiTheme.apply_text_style(_label, UiTokens.TEXT_MICRO, "semibold", accent)
