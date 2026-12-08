class_name DecisionBanner
extends PanelContainer
## Floating player-colored callout telling both players who owns the current decision and why.

signal help_requested

const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiTheme = preload("res://scripts/ui/theme/ui_theme.gd")
const PlayerBadge = preload("res://scripts/ui/components/player_badge.gd")

var owner_badge: PlayerBadge
var title_label: Label
var detail_label: Label
var help_button: Button
var _accent_bar: ColorRect


func _init() -> void:
	theme_type_variation = &"ElevatedPanel"
	mouse_filter = Control.MOUSE_FILTER_STOP
	var root_box := HBoxContainer.new()
	root_box.add_theme_constant_override(&"separation", 10)
	add_child(root_box)

	_accent_bar = ColorRect.new()
	_accent_bar.custom_minimum_size = Vector2(4, 0)
	_accent_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_box.add_child(_accent_bar)

	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override(&"separation", 2)
	root_box.add_child(content)

	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override(&"separation", 8)
	content.add_child(top_row)

	owner_badge = PlayerBadge.new(1, "PLAYER 1", true)
	top_row.add_child(owner_badge)

	title_label = Label.new()
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	top_row.add_child(title_label)

	help_button = Button.new()
	help_button.text = "?"
	help_button.tooltip_text = "Explain current rules decision"
	help_button.custom_minimum_size = Vector2(28, 28)
	help_button.focus_mode = Control.FOCUS_ALL
	UiTheme.apply_ghost(help_button)
	help_button.pressed.connect(func() -> void: help_requested.emit())
	top_row.add_child(help_button)

	detail_label = Label.new()
	detail_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	detail_label.visible = false
	content.add_child(detail_label)


func present_decision(owner_player: int, title_text: String, detail_text: String = "", owner_label: String = "", urgent: bool = false, waiting: bool = false) -> void:
	var pal := UiTokens.player_theme(owner_player)
	var border: Color = UiTokens.WARN if urgent else (pal.primary if owner_player in [1, 2] else UiTokens.BORDER_STRONG)
	var bg := UiTokens.SURFACE_MODAL
	add_theme_stylebox_override(&"panel", UiTheme.make_box(bg, border, UiTokens.RADIUS_MD, 1, 10.0, 7.0, 10))
	_accent_bar.color = UiTokens.WARN if urgent else pal.primary
	owner_badge.set_player(owner_player, owner_label, true)
	title_label.text = title_text
	UiTheme.apply_text_style(title_label, UiTokens.TEXT_BODY, "semibold", UiTokens.WARN if urgent else UiTokens.INK_PRIMARY)
	detail_label.text = detail_text
	detail_label.visible = not detail_text.strip_edges().is_empty()
	UiTheme.apply_text_style(detail_label, UiTokens.TEXT_CAPTION, "regular", UiTokens.INK_SECONDARY if not waiting else UiTokens.INK_MUTED)
