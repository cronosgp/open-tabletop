class_name ChoiceCard
extends Button
## Rich selectable option card replacing cryptic dropdown + confirm button pairs.

const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiTheme = preload("res://scripts/ui/theme/ui_theme.gd")
const CostBadge = preload("res://scripts/ui/components/cost_badge.gd")

var _title: Label
var _subtitle: Label
var _badge: CostBadge
var _stripe: ColorRect
var _selected_card: bool = false
var _accent: Color = UiTokens.GOLD_BRIGHT


func _init(card_title: String = "", card_subtitle: String = "", badge_text: String = "", badge_tone: String = "gold") -> void:
	toggle_mode = true
	focus_mode = Control.FOCUS_ALL
	custom_minimum_size = Vector2(0, 56)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var pad := MarginContainer.new()
	pad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.add_theme_constant_override(&"margin_left", 10)
	pad.add_theme_constant_override(&"margin_right", 10)
	pad.add_theme_constant_override(&"margin_top", 8)
	pad.add_theme_constant_override(&"margin_bottom", 8)
	add_child(pad)

	var hbox := HBoxContainer.new()
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_theme_constant_override(&"separation", 10)
	pad.add_child(hbox)

	_stripe = ColorRect.new()
	_stripe.custom_minimum_size = Vector2(3, 0)
	_stripe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(_stripe)

	var text_col := VBoxContainer.new()
	text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text_col.add_theme_constant_override(&"separation", 2)
	hbox.add_child(text_col)

	var head_row := HBoxContainer.new()
	head_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head_row.add_theme_constant_override(&"separation", 8)
	text_col.add_child(head_row)

	_title = Label.new()
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	head_row.add_child(_title)

	_badge = CostBadge.new("", badge_tone)
	_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head_row.add_child(_badge)

	_subtitle = Label.new()
	_subtitle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_col.add_child(_subtitle)

	toggled.connect(func(on: bool) -> void:
		set_selected_card(on)
	)
	configure(card_title, card_subtitle, badge_text, badge_tone)


func configure(card_title: String, card_subtitle: String = "", badge_text: String = "", badge_tone: String = "gold", accent: Color = UiTokens.GOLD_BRIGHT) -> void:
	_accent = accent
	_title.text = card_title
	_subtitle.text = card_subtitle
	_subtitle.visible = not card_subtitle.strip_edges().is_empty()
	_badge.set_badge(badge_text, badge_tone)
	_badge.visible = not badge_text.is_empty()
	_refresh_visual()


func set_selected_card(selected: bool) -> void:
	_selected_card = selected
	set_pressed_no_signal(selected)
	_refresh_visual()


func _refresh_visual() -> void:
	_stripe.color = _accent if _selected_card else UiTokens.BORDER_SUBTLE
	var norm := UiTheme.make_box(UiTokens.SURFACE_ACTIVE if _selected_card else UiTokens.SURFACE_RAISED, _accent if _selected_card else UiTokens.BORDER_SUBTLE, UiTokens.RADIUS_MD, 1, 10.0, 8.0)
	var hov := UiTheme.make_box(UiTokens.SURFACE_CARD, _accent if _selected_card else UiTokens.BORDER_STRONG, UiTokens.RADIUS_MD, 1, 10.0, 8.0)
	var dis := UiTheme.make_box(UiTokens.SURFACE_WELL, Color("#1A2434"), UiTokens.RADIUS_MD, 1, 10.0, 8.0)
	add_theme_stylebox_override(&"normal", norm)
	add_theme_stylebox_override(&"hover", hov)
	add_theme_stylebox_override(&"pressed", hov)
	add_theme_stylebox_override(&"hover_pressed", hov)
	add_theme_stylebox_override(&"disabled", dis)
	UiTheme.apply_text_style(_title, UiTokens.TEXT_BODY, "semibold", UiTokens.INK_MUTED if disabled else (_accent if _selected_card else UiTokens.INK_PRIMARY))
	UiTheme.apply_text_style(_subtitle, UiTokens.TEXT_CAPTION, "regular", UiTokens.INK_MUTED if disabled else UiTokens.INK_SECONDARY)
