extends RefCounted
## Compatibility facade delegating workspace chrome to UiTokens + UiTheme.
## Presentation only; no rules or state ownership.
const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiTheme = preload("res://scripts/ui/theme/ui_theme.gd")
const Icons = preload("res://scripts/ui/dataslate_icons.gd")

const BASE := UiTokens.BG_DEEPEST
const SURFACE := UiTokens.SURFACE_BASE_SOLID
const ELEVATED := UiTokens.SURFACE_RAISED
const HOVER := UiTokens.SURFACE_CARD
const GOLD := UiTokens.GOLD
const GOLD_HIGHLIGHT := UiTokens.GOLD_BRIGHT
const TEXT := UiTokens.INK_PRIMARY
const MUTED := UiTokens.INK_SECONDARY
const BORDER := UiTokens.BORDER_SUBTLE
const EXIT_ACCENT := UiTokens.DANGER

const BUTTON_PAD_H := 14
const BUTTON_PAD_V := 8


static func box(color: Color, border: Color = BORDER, padding_h: int = 10, border_width: int = 1, radius: int = UiTokens.RADIUS_MD, padding_v: int = -1) -> StyleBoxFlat:
	var vertical := float(padding_h if padding_v < 0 else padding_v)
	return UiTheme.make_box(color, border, radius, border_width, float(padding_h), vertical)


static func button_box(color: Color, border: Color, border_width: int = 1) -> StyleBoxFlat:
	return box(color, border, BUTTON_PAD_H, border_width, UiTokens.RADIUS_SM, BUTTON_PAD_V)


static func create() -> Theme:
	return UiTheme.build()


static func apply_action(button: Button) -> void:
	UiTheme.apply_action(button)


static func apply_primary(button: Button) -> void:
	UiTheme.apply_primary(button)


static func primary(button: Button) -> void:
	apply_primary(button)


static func heading(parent: Node, text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.theme_type_variation = &"SectionHeader"
	UiTheme.apply_text_style(label, UiTokens.TEXT_CAPTION, "semibold", UiTokens.INK_SECONDARY)
	parent.add_child(label)
	return label


static func decorate_button(button: BaseButton, icon_key: String = "", make_primary: bool = false) -> void:
	if button == null:
		return
	if button is Button and not (button is MenuButton) and not (button is OptionButton) and not (button is CheckButton):
		if make_primary:
			apply_primary(button as Button)
		else:
			apply_action(button as Button)
	if not icon_key.is_empty():
		Icons.apply(button, icon_key)
