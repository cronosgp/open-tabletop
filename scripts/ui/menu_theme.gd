extends RefCounted
## Compatibility facade delegating title-menu chrome to UiTokens + UiTheme.
## Presentation only; no match authority.
const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiTheme = preload("res://scripts/ui/theme/ui_theme.gd")

const BACKGROUND := UiTokens.BG_DEEPEST
const PANEL := UiTokens.SURFACE_BASE_SOLID
const BUTTON_FILL := UiTokens.SURFACE_RAISED
const BUTTON_HOVER := UiTokens.SURFACE_CARD
const GOLD := UiTokens.GOLD
const GOLD_HIGHLIGHT := UiTokens.GOLD_BRIGHT
const TEXT := UiTokens.INK_PRIMARY
const TEXT_SECONDARY := UiTokens.INK_SECONDARY
const PRIMARY_TEXT := UiTokens.INK_ON_GOLD
const EXIT_ACCENT := UiTokens.DANGER


static func box(bg: Color, border: Color, padding_h: int = 16, padding_v: int = 10, border_width: int = 1, radius: int = UiTokens.RADIUS_MD) -> StyleBoxFlat:
	return UiTheme.make_box(bg, border, radius, border_width, float(padding_h), float(padding_v))


static func create() -> Theme:
	return UiTheme.build()


static func apply_action(button: Button) -> void:
	UiTheme.apply_action(button)


static func apply_primary(button: Button) -> void:
	UiTheme.apply_primary(button)


static func apply_toolbar(button: Button) -> void:
	UiTheme.apply_toolbar(button)


static func apply_exit(button: Button) -> void:
	UiTheme.apply_exit(button)


static func apply_subtle_check(button: CheckBox) -> void:
	if button != null:
		button.theme_type_variation = &"SubtleCheck"
