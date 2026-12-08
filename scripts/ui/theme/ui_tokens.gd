class_name UiTokens
extends RefCounted
## Central design tokens for Open Tabletop's night-mode UI shell and player palettes.
## Separates calm cool blue-black surfaces from scarce metallic gold primary accents
## and distinct Player 1 / Player 2 identity colors.

const PALETTE_BLUE_RED := "blue_red"
const PALETTE_BLUE_YELLOW := "blue_yellow"
const PALETTE_CYAN_ORANGE := "cyan_orange"

const PLAYER_PALETTES := {
	PALETTE_BLUE_RED: {
		"id": PALETTE_BLUE_RED,
		"label": "Blue / Red · Default",
		"p1": Color("#4DA3FF"),
		"p1_bright": Color("#7CC0FF"),
		"p1_deep": Color("#132A46"),
		"p1_bg": Color(0.302, 0.639, 1.0, 0.18),
		"p1_3d": Color("#3B8DF0"),
		"p1_name": "Blue",
		"p2": Color("#E85D4A"),
		"p2_bright": Color("#FF8372"),
		"p2_deep": Color("#3B1615"),
		"p2_bg": Color(0.910, 0.365, 0.290, 0.18),
		"p2_3d": Color("#E04E3B"),
		"p2_name": "Red",
	},
	PALETTE_BLUE_YELLOW: {
		"id": PALETTE_BLUE_YELLOW,
		"label": "Blue / Yellow · Colorblind Safe",
		"p1": Color("#4C8DFF"),
		"p1_bright": Color("#82B3FF"),
		"p1_deep": Color("#13264A"),
		"p1_bg": Color(0.298, 0.553, 1.0, 0.18),
		"p1_3d": Color("#3D7EEB"),
		"p1_name": "Blue",
		"p2": Color("#F2C94C"),
		"p2_bright": Color("#FFE07D"),
		"p2_deep": Color("#3B3110"),
		"p2_bg": Color(0.949, 0.788, 0.302, 0.18),
		"p2_3d": Color("#EBBE38"),
		"p2_name": "Yellow",
	},
	PALETTE_CYAN_ORANGE: {
		"id": PALETTE_CYAN_ORANGE,
		"label": "Cyan / Orange · Classic",
		"p1": Color("#52B9D1"),
		"p1_bright": Color("#7FD2E6"),
		"p1_deep": Color("#132E38"),
		"p1_bg": Color(0.322, 0.725, 0.820, 0.18),
		"p1_3d": Color("#47B3CC"),
		"p1_name": "Cyan",
		"p2": Color("#E68D5C"),
		"p2_bright": Color("#F5AE87"),
		"p2_deep": Color("#382115"),
		"p2_bg": Color(0.902, 0.553, 0.361, 0.18),
		"p2_3d": Color("#DB7D4B"),
		"p2_name": "Orange",
	},
}

# Night-mode surface ladder (deep midnight blue-black, low eye-strain contrast)
const BG_DEEPEST := Color("#070B11")
const SURFACE_BAR := Color(0.043, 0.063, 0.098, 0.94)
const SURFACE_BASE := Color(0.055, 0.078, 0.118, 0.95)
const SURFACE_BASE_SOLID := Color("#0E141E")
const SURFACE_WELL := Color("#0A0F17")
const SURFACE_RAISED := Color("#151E2C")
const SURFACE_CARD := Color("#1B2638")
const SURFACE_ACTIVE := Color("#243248")
const SURFACE_MODAL := Color(0.063, 0.090, 0.137, 0.97)
const BACKDROP_DIM := Color(0.025, 0.035, 0.055, 0.84)

# Subtle structural borders (slate-blue hairlines, gold reserved strictly for focus/primary)
const BORDER_SUBTLE := Color("#273549")
const BORDER_STRONG := Color("#394B66")
const BORDER_HIGH_CONTRAST := Color("#748CAE")

# Typography & Ink hierarchy
const INK_PRIMARY := Color("#EDF2F8")
const INK_SECONDARY := Color("#A3B1C6")
const INK_MUTED := Color("#6E7E96")
const INK_ON_GOLD := Color("#0A0E14")
const INK_ON_COLOR := Color("#F7FAFF")

# Scarce primary accent (active state, focus rings, Primary CTA only)
const GOLD := Color("#D4AF37")
const GOLD_BRIGHT := Color("#E8C547")
const GOLD_PRESSED := Color("#B59024")
const GOLD_DIM := Color("#705E28")
const GOLD_BG := Color(0.831, 0.686, 0.216, 0.14)

# Semantic status colors
const OK := Color("#3EC97A")
const OK_BG := Color(0.243, 0.788, 0.478, 0.15)
const WARN := Color("#E8B038")
const WARN_BG := Color(0.910, 0.690, 0.220, 0.16)
const DANGER := Color("#E85D4A")
const DANGER_BG := Color(0.910, 0.365, 0.290, 0.17)
const DANGER_SURFACE := Color("#2A1519")
const INFO := Color("#5BA8FF")
const INFO_BG := Color(0.357, 0.659, 1.000, 0.15)

# Spacing & Shape scales
const SPACE_XXS := 4
const SPACE_XS := 6
const SPACE_SM := 8
const SPACE_MD := 12
const SPACE_LG := 16
const SPACE_XL := 24
const SPACE_XXL := 32

const RADIUS_SM := 6
const RADIUS_MD := 8
const RADIUS_LG := 12
const RADIUS_PILL := 999

const CONTROL_HEIGHT_SM := 30
const CONTROL_HEIGHT := 36
const CONTROL_HEIGHT_LG := 42
const HUD_BAR_HEIGHT := 48
const TOOL_RAIL_WIDTH := 56

# Type ramp (base pixels before text_scale)
const TEXT_HERO := 40
const TEXT_H1 := 24
const TEXT_H2 := 18
const TEXT_H3 := 15
const TEXT_BODY := 14
const TEXT_CAPTION := 12
const TEXT_MICRO := 11

# Live accessibility state (updated by SettingsController)
static var player_palette_id: String = PALETTE_BLUE_RED
static var text_scale: float = 1.0
static var high_contrast_borders: bool = false


static func palette_ids() -> Array[String]:
	return [PALETTE_BLUE_RED, PALETTE_BLUE_YELLOW, PALETTE_CYAN_ORANGE]


static func palette_entry(palette_id: String = "") -> Dictionary:
	var key := player_palette_id if palette_id.is_empty() else palette_id
	return PLAYER_PALETTES.get(key, PLAYER_PALETTES[PALETTE_BLUE_RED])


static func set_player_palette(palette_id: String) -> void:
	player_palette_id = palette_id if PLAYER_PALETTES.has(palette_id) else PALETTE_BLUE_RED


static func set_text_scale(scale: float) -> void:
	text_scale = clampf(scale, 0.85, 1.50)


static func scaled_font_size(base_px: int) -> int:
	return maxi(10, int(round(float(base_px) * text_scale)))


static func player_theme(player: int, palette_id: String = "") -> Dictionary:
	var pal := palette_entry(palette_id)
	if player == 2:
		return {
			"player": 2,
			"primary": pal.p2,
			"bright": pal.p2_bright,
			"deep": pal.p2_deep,
			"bg": pal.p2_bg,
			"board": pal.p2_3d,
			"name": pal.p2_name,
		}
	if player == 1:
		return {
			"player": 1,
			"primary": pal.p1,
			"bright": pal.p1_bright,
			"deep": pal.p1_deep,
			"bg": pal.p1_bg,
			"board": pal.p1_3d,
			"name": pal.p1_name,
		}
	return {
		"player": 0,
		"primary": INK_SECONDARY,
		"bright": INK_PRIMARY,
		"deep": SURFACE_RAISED,
		"bg": Color(0.15, 0.20, 0.29, 0.35),
		"board": BORDER_STRONG,
		"name": "Neutral",
	}


static func player_color(player: int, palette_id: String = "") -> Color:
	return player_theme(player, palette_id).primary


static func player_bright(player: int, palette_id: String = "") -> Color:
	return player_theme(player, palette_id).bright


static func player_bg(player: int, palette_id: String = "") -> Color:
	return player_theme(player, palette_id).bg


static func border_default() -> Color:
	return BORDER_HIGH_CONTRAST if high_contrast_borders else BORDER_SUBTLE


static func border_emphasis() -> Color:
	return GOLD_BRIGHT if high_contrast_borders else BORDER_STRONG
