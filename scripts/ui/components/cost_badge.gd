class_name CostBadge
extends PanelContainer
## Compact badge for CP costs, point budgets, save values, and compact tags.

const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiTheme = preload("res://scripts/ui/theme/ui_theme.gd")

var _label: Label
var _tone: String = "gold"


func _init(text: String = "", tone: String = "gold") -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label = Label.new()
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_label)
	set_badge(text, tone)


func set_badge(text: String, tone: String = "gold") -> void:
	_tone = tone
	_label.text = text
	refresh_theme()


func refresh_theme() -> void:
	var accent := UiTokens.GOLD_BRIGHT
	var bg := UiTokens.GOLD_BG
	match _tone:
		"free", "ok":
			accent = UiTokens.OK
			bg = UiTokens.OK_BG
		"warn":
			accent = UiTokens.WARN
			bg = UiTokens.WARN_BG
		"danger":
			accent = UiTokens.DANGER
			bg = UiTokens.DANGER_BG
		"info":
			accent = UiTokens.INFO
			bg = UiTokens.INFO_BG
		"neutral":
			accent = UiTokens.INK_SECONDARY
			bg = UiTokens.SURFACE_CARD
	add_theme_stylebox_override(&"panel", UiTheme.make_box(bg, accent, UiTokens.RADIUS_SM, 1, 7.0, 2.0))
	UiTheme.apply_text_style(_label, UiTokens.TEXT_MICRO, "semibold", accent)
