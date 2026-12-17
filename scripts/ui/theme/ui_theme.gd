class_name UiTheme
extends RefCounted
## Unified Godot 4.7 Theme builder and lightweight StyleBox/Font helpers for Open Tabletop.
## Eliminates per-widget border sprawl by encoding all visual variants as Theme type variations.

const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const Icons = preload("res://scripts/ui/dataslate_icons.gd")

const FONT_BODY_PATH := "res://assets/fonts/Barlow-Regular.ttf"
const FONT_MEDIUM_PATH := "res://assets/fonts/Barlow-Medium.ttf"
const FONT_SEMIBOLD_PATH := "res://assets/fonts/Barlow-SemiBold.ttf"
const FONT_DISPLAY_PATH := "res://assets/fonts/BarlowCondensed-Bold.ttf"
const FONT_DISPLAY_SEMI_PATH := "res://assets/fonts/BarlowCondensed-SemiBold.ttf"

static var _font_cache: Dictionary = {}


static func load_font(path: String) -> Font:
	if _font_cache.has(path):
		return _font_cache[path] as Font
	if ResourceLoader.exists(path):
		var loaded := ResourceLoader.load(path) as Font
		if loaded != null:
			_font_cache[path] = loaded
			return loaded
	return null


static func display_font(bold: bool = true) -> Font:
	return load_font(FONT_DISPLAY_PATH if bold else FONT_DISPLAY_SEMI_PATH)


static func body_font(weight: String = "regular") -> Font:
	if weight == "semibold":
		return load_font(FONT_SEMIBOLD_PATH)
	if weight == "medium":
		return load_font(FONT_MEDIUM_PATH)
	return load_font(FONT_BODY_PATH)


static func apply_display_font(control: Control, base_size: int = UiTokens.TEXT_H1, bold: bool = true) -> void:
	if control == null:
		return
	var font := display_font(bold)
	if font != null:
		control.add_theme_font_override(&"font", font)
	control.add_theme_font_size_override(&"font_size", UiTokens.scaled_font_size(base_size))


static func apply_text_style(control: Control, base_size: int = UiTokens.TEXT_BODY, weight: String = "regular", color: Color = Color(-1, 0, 0, 0)) -> void:
	if control == null:
		return
	var font := body_font(weight)
	if font != null:
		control.add_theme_font_override(&"font", font)
	control.add_theme_font_size_override(&"font_size", UiTokens.scaled_font_size(base_size))
	if color.r >= 0.0:
		control.add_theme_color_override(&"font_color", color)


static func make_box(
	bg: Color,
	border: Color = Color.TRANSPARENT,
	radius: int = UiTokens.RADIUS_MD,
	border_width: int = 1,
	pad_h: float = 12.0,
	pad_v: float = 8.0,
	shadow_size: int = 0
) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = bg
	var actual_width := border_width if border.a > 0.001 else 0
	box.border_color = border
	box.set_border_width_all(actual_width)
	box.set_corner_radius_all(radius)
	box.content_margin_left = pad_h
	box.content_margin_right = pad_h
	box.content_margin_top = pad_v
	box.content_margin_bottom = pad_v
	box.anti_aliasing = true
	if shadow_size > 0:
		box.shadow_size = shadow_size
		box.shadow_color = Color(0.0, 0.0, 0.0, 0.42)
		box.shadow_offset = Vector2(0.0, 3.0)
	return box


static func make_accent_bar_box(
	bg: Color,
	accent: Color,
	edge: String = "left",
	thickness: int = 3,
	subtle_border: Color = UiTokens.BORDER_SUBTLE,
	radius: int = UiTokens.RADIUS_MD,
	pad_h: float = 12.0,
	pad_v: float = 8.0
) -> StyleBoxFlat:
	var box := make_box(bg, subtle_border, radius, 1, pad_h, pad_v)
	box.border_width_left = thickness if edge == "left" else 1
	box.border_width_right = thickness if edge == "right" else 1
	box.border_width_top = thickness if edge == "top" else 1
	box.border_width_bottom = thickness if edge == "bottom" else 1
	box.border_color = accent
	return box


static func focus_box(radius: int = UiTokens.RADIUS_MD, bg: Color = Color(0, 0, 0, 0)) -> StyleBoxFlat:
	var box := make_box(bg, UiTokens.GOLD_BRIGHT, radius, 2, 12.0, 8.0)
	box.draw_center = bg.a > 0.001
	return box


static func build() -> Theme:
	var theme := Theme.new()
	var regular := body_font("regular")
	var medium := body_font("medium")
	var semibold := body_font("semibold")
	var display_bold := display_font(true)
	if regular != null:
		theme.default_font = regular
	theme.default_font_size = UiTokens.scaled_font_size(UiTokens.TEXT_BODY)

	var subtle := UiTokens.border_default()
	var strong := UiTokens.border_emphasis()
	var focus := focus_box(UiTokens.RADIUS_MD)

	# Base typography & RichTextLabel
	for type_name: StringName in [&"Label", &"Button", &"OptionButton", &"CheckBox", &"LineEdit", &"TextEdit", &"ItemList", &"TabContainer", &"MenuButton"]:
		theme.set_color(&"font_color", type_name, UiTokens.INK_PRIMARY)
	theme.set_font_size(&"font_size", &"Label", UiTokens.scaled_font_size(UiTokens.TEXT_BODY))
	theme.set_color(&"font_shadow_color", &"Label", Color(0.0, 0.0, 0.0, 0.28))
	theme.set_color(&"default_color", &"RichTextLabel", UiTokens.INK_PRIMARY)
	theme.set_font_size(&"normal_font_size", &"RichTextLabel", UiTokens.scaled_font_size(UiTokens.TEXT_BODY))

	if display_bold != null:
		theme.set_font(&"font", &"DisplayHeading", display_bold)
	theme.set_color(&"font_color", &"DisplayHeading", UiTokens.INK_PRIMARY)
	theme.set_font_size(&"font_size", &"DisplayHeading", UiTokens.scaled_font_size(UiTokens.TEXT_H1))
	theme.set_type_variation(&"DisplayHeading", &"Label")

	if semibold != null:
		theme.set_font(&"font", &"SectionHeader", semibold)
	theme.set_color(&"font_color", &"SectionHeader", UiTokens.INK_SECONDARY)
	theme.set_font_size(&"font_size", &"SectionHeader", UiTokens.scaled_font_size(UiTokens.TEXT_CAPTION))
	theme.set_type_variation(&"SectionHeader", &"Label")

	theme.set_color(&"font_color", &"MutedCaption", UiTokens.INK_MUTED)
	theme.set_font_size(&"font_size", &"MutedCaption", UiTokens.scaled_font_size(UiTokens.TEXT_CAPTION))
	theme.set_type_variation(&"MutedCaption", &"Label")

	# Panels & Containers
	theme.set_stylebox(&"panel", &"PanelContainer", make_box(UiTokens.SURFACE_BASE, subtle, UiTokens.RADIUS_MD, 1, 10.0, 8.0))
	theme.set_stylebox(&"panel", &"Panel", make_box(UiTokens.SURFACE_BASE, subtle, UiTokens.RADIUS_MD, 1, 0.0, 0.0))

	theme.set_stylebox(&"panel", &"CardPanel", make_box(UiTokens.SURFACE_RAISED, subtle, UiTokens.RADIUS_MD, 1, 12.0, 10.0))
	theme.set_type_variation(&"CardPanel", &"PanelContainer")

	theme.set_stylebox(&"panel", &"ElevatedPanel", make_box(UiTokens.SURFACE_MODAL, strong, UiTokens.RADIUS_LG, 1, 14.0, 12.0, 12))
	theme.set_type_variation(&"ElevatedPanel", &"PanelContainer")

	theme.set_stylebox(&"panel", &"GlassBarPanel", make_box(UiTokens.SURFACE_BAR, subtle, 0, 1, 12.0, 6.0))
	theme.set_type_variation(&"GlassBarPanel", &"PanelContainer")

	theme.set_stylebox(&"panel", &"FlatPanel", make_box(UiTokens.SURFACE_WELL, Color("#1C2738"), UiTokens.RADIUS_SM, 1, 10.0, 8.0))
	theme.set_type_variation(&"FlatPanel", &"PanelContainer")

	theme.set_stylebox(&"panel", &"BadgeChip", make_box(UiTokens.SURFACE_CARD, subtle, UiTokens.RADIUS_PILL, 1, 10.0, 3.0))
	theme.set_type_variation(&"BadgeChip", &"PanelContainer")

	# Base Button + ActionButton (calm dark slate, subtle hairline border, NO gold outline sprawl)
	var btn_normal := make_box(UiTokens.SURFACE_RAISED, subtle, UiTokens.RADIUS_SM, 1, 12.0, 7.0)
	var btn_hover := make_box(UiTokens.SURFACE_CARD, strong, UiTokens.RADIUS_SM, 1, 12.0, 7.0)
	var btn_pressed := make_box(UiTokens.SURFACE_ACTIVE, UiTokens.GOLD, UiTokens.RADIUS_SM, 1, 12.0, 7.0)
	var btn_disabled := make_box(UiTokens.SURFACE_WELL, Color("#1A2434"), UiTokens.RADIUS_SM, 1, 12.0, 7.0)
	for vname: StringName in [&"Button", &"ActionButton"]:
		theme.set_stylebox(&"normal", vname, btn_normal)
		theme.set_stylebox(&"hover", vname, btn_hover)
		theme.set_stylebox(&"pressed", vname, btn_pressed)
		theme.set_stylebox(&"hover_pressed", vname, btn_pressed)
		theme.set_stylebox(&"disabled", vname, btn_disabled)
		theme.set_stylebox(&"focus", vname, focus)
		theme.set_color(&"font_color", vname, UiTokens.INK_PRIMARY)
		theme.set_color(&"font_hover_color", vname, UiTokens.INK_PRIMARY)
		theme.set_color(&"font_pressed_color", vname, UiTokens.GOLD_BRIGHT)
		theme.set_color(&"font_focus_color", vname, UiTokens.INK_PRIMARY)
		theme.set_color(&"font_disabled_color", vname, UiTokens.INK_MUTED)
		theme.set_constant(&"icon_max_width", vname, 20)
		theme.set_constant(&"h_separation", vname, 8)
		theme.set_font_size(&"font_size", vname, UiTokens.scaled_font_size(UiTokens.TEXT_BODY))
		if medium != null:
			theme.set_font(&"font", vname, medium)
	theme.set_type_variation(&"ActionButton", &"Button")

	# PrimaryButton & MatchPrimaryAction (scarce gold primary fill)
	var pri_normal := make_box(UiTokens.GOLD, UiTokens.GOLD_BRIGHT, UiTokens.RADIUS_SM, 1, 16.0, 9.0)
	var pri_hover := make_box(UiTokens.GOLD_BRIGHT, Color("#FFF0A8"), UiTokens.RADIUS_SM, 1, 16.0, 9.0)
	var pri_pressed := make_box(UiTokens.GOLD_PRESSED, UiTokens.GOLD, UiTokens.RADIUS_SM, 1, 16.0, 9.0)
	var pri_disabled := make_box(UiTokens.SURFACE_CARD, subtle, UiTokens.RADIUS_SM, 1, 16.0, 9.0)
	for pri_name: StringName in [&"PrimaryButton", &"MatchPrimaryAction"]:
		theme.set_stylebox(&"normal", pri_name, pri_normal)
		theme.set_stylebox(&"hover", pri_name, pri_hover)
		theme.set_stylebox(&"pressed", pri_name, pri_pressed)
		theme.set_stylebox(&"hover_pressed", pri_name, pri_pressed)
		theme.set_stylebox(&"disabled", pri_name, pri_disabled)
		theme.set_stylebox(&"focus", pri_name, focus_box(UiTokens.RADIUS_SM, UiTokens.GOLD_BRIGHT))
		theme.set_color(&"font_color", pri_name, UiTokens.INK_ON_GOLD)
		theme.set_color(&"font_hover_color", pri_name, UiTokens.INK_ON_GOLD)
		theme.set_color(&"font_pressed_color", pri_name, UiTokens.INK_ON_GOLD)
		theme.set_color(&"font_focus_color", pri_name, UiTokens.INK_ON_GOLD)
		theme.set_color(&"font_disabled_color", pri_name, UiTokens.INK_MUTED)
		for icon_c: StringName in [&"icon_normal_color", &"icon_hover_color", &"icon_pressed_color", &"icon_focus_color"]:
			theme.set_color(icon_c, pri_name, UiTokens.INK_ON_GOLD)
		theme.set_color(&"icon_disabled_color", pri_name, UiTokens.INK_MUTED)
		theme.set_constant(&"icon_max_width", pri_name, 20)
		theme.set_constant(&"h_separation", pri_name, 8)
		theme.set_font_size(&"font_size", pri_name, UiTokens.scaled_font_size(UiTokens.TEXT_BODY))
		if semibold != null:
			theme.set_font(&"font", pri_name, semibold)
		theme.set_type_variation(pri_name, &"Button")

	# PhaseEndButton (distinct cool-slate utility chrome for ending phase)
	theme.set_stylebox(&"normal", &"PhaseEndButton", make_box(UiTokens.SURFACE_CARD, strong, UiTokens.RADIUS_SM, 1, 14.0, 8.0))
	theme.set_stylebox(&"hover", &"PhaseEndButton", make_box(UiTokens.SURFACE_ACTIVE, UiTokens.INFO, UiTokens.RADIUS_SM, 1, 14.0, 8.0))
	theme.set_stylebox(&"pressed", &"PhaseEndButton", make_box(UiTokens.SURFACE_RAISED, UiTokens.INFO, UiTokens.RADIUS_SM, 1, 14.0, 8.0))
	theme.set_stylebox(&"disabled", &"PhaseEndButton", btn_disabled)
	theme.set_stylebox(&"focus", &"PhaseEndButton", focus)
	theme.set_color(&"font_color", &"PhaseEndButton", UiTokens.INK_PRIMARY)
	theme.set_color(&"font_hover_color", &"PhaseEndButton", UiTokens.INFO)
	theme.set_color(&"font_disabled_color", &"PhaseEndButton", UiTokens.INK_MUTED)
	theme.set_constant(&"icon_max_width", &"PhaseEndButton", 18)
	theme.set_constant(&"h_separation", &"PhaseEndButton", 8)
	if semibold != null:
		theme.set_font(&"font", &"PhaseEndButton", semibold)
	theme.set_type_variation(&"PhaseEndButton", &"Button")

	# GhostButton & IconButton
	var ghost_normal := make_box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), UiTokens.RADIUS_SM, 0, 10.0, 6.0)
	var ghost_hover := make_box(UiTokens.SURFACE_CARD, subtle, UiTokens.RADIUS_SM, 1, 10.0, 6.0)
	var ghost_pressed := make_box(UiTokens.SURFACE_ACTIVE, strong, UiTokens.RADIUS_SM, 1, 10.0, 6.0)
	for g_name: StringName in [&"GhostButton", &"IconButton"]:
		var pad := 6.0 if g_name == &"IconButton" else 10.0
		theme.set_stylebox(&"normal", g_name, make_box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), UiTokens.RADIUS_SM, 0, pad, 6.0))
		theme.set_stylebox(&"hover", g_name, ghost_hover)
		theme.set_stylebox(&"pressed", g_name, ghost_pressed)
		theme.set_stylebox(&"hover_pressed", g_name, ghost_pressed)
		theme.set_stylebox(&"disabled", g_name, ghost_normal)
		theme.set_stylebox(&"focus", g_name, focus)
		theme.set_color(&"font_color", g_name, UiTokens.INK_SECONDARY)
		theme.set_color(&"font_hover_color", g_name, UiTokens.INK_PRIMARY)
		theme.set_color(&"font_pressed_color", g_name, UiTokens.GOLD_BRIGHT)
		theme.set_color(&"font_disabled_color", g_name, UiTokens.INK_MUTED)
		theme.set_constant(&"icon_max_width", g_name, 18)
		theme.set_constant(&"h_separation", g_name, 6)
		theme.set_type_variation(g_name, &"Button")

	# ToolbarButton & SegmentedButton
	var tool_on := make_box(UiTokens.SURFACE_ACTIVE, UiTokens.GOLD, UiTokens.RADIUS_SM, 1, 10.0, 6.0)
	for t_name: StringName in [&"ToolbarButton", &"SegmentedButton"]:
		theme.set_stylebox(&"normal", t_name, make_box(UiTokens.SURFACE_WELL, subtle, UiTokens.RADIUS_SM, 1, 10.0, 6.0))
		theme.set_stylebox(&"hover", t_name, btn_hover)
		theme.set_stylebox(&"pressed", t_name, tool_on)
		theme.set_stylebox(&"hover_pressed", t_name, tool_on)
		theme.set_stylebox(&"disabled", t_name, btn_disabled)
		theme.set_stylebox(&"focus", t_name, focus)
		theme.set_color(&"font_color", t_name, UiTokens.INK_SECONDARY)
		theme.set_color(&"font_hover_color", t_name, UiTokens.INK_PRIMARY)
		theme.set_color(&"font_pressed_color", t_name, UiTokens.GOLD_BRIGHT)
		theme.set_color(&"font_disabled_color", t_name, UiTokens.INK_MUTED)
		theme.set_constant(&"icon_max_width", t_name, 18)
		theme.set_constant(&"h_separation", t_name, 6)
		theme.set_font_size(&"font_size", t_name, UiTokens.scaled_font_size(UiTokens.TEXT_CAPTION))
		theme.set_type_variation(t_name, &"Button")

	# DangerButton & ExitButton
	for d_name: StringName in [&"DangerButton", &"ExitButton"]:
		var d_norm := make_box(UiTokens.DANGER_SURFACE if d_name == &"DangerButton" else UiTokens.SURFACE_RAISED, UiTokens.DANGER if d_name == &"DangerButton" else subtle, UiTokens.RADIUS_SM, 1, 12.0, 7.0)
		theme.set_stylebox(&"normal", d_name, d_norm)
		theme.set_stylebox(&"hover", d_name, make_box(Color("#471A1D"), UiTokens.DANGER, UiTokens.RADIUS_SM, 1, 12.0, 7.0))
		theme.set_stylebox(&"pressed", d_name, make_box(Color("#5C2023"), UiTokens.DANGER, UiTokens.RADIUS_SM, 1, 12.0, 7.0))
		theme.set_stylebox(&"disabled", d_name, btn_disabled)
		theme.set_stylebox(&"focus", d_name, focus)
		theme.set_color(&"font_color", d_name, UiTokens.DANGER if d_name == &"DangerButton" else UiTokens.INK_SECONDARY)
		theme.set_color(&"font_hover_color", d_name, Color("#FFD6D0"))
		theme.set_constant(&"icon_max_width", d_name, 18)
		theme.set_constant(&"h_separation", d_name, 8)
		theme.set_type_variation(d_name, &"Button")

	# MenuButton & OptionButton
	for ob_name: StringName in [&"OptionButton", &"MenuButton"]:
		theme.set_stylebox(&"normal", ob_name, btn_normal)
		theme.set_stylebox(&"hover", ob_name, btn_hover)
		theme.set_stylebox(&"pressed", ob_name, btn_pressed)
		theme.set_stylebox(&"disabled", ob_name, btn_disabled)
		theme.set_stylebox(&"focus", ob_name, focus)
		theme.set_color(&"font_color", ob_name, UiTokens.INK_PRIMARY)
		theme.set_color(&"font_hover_color", ob_name, UiTokens.INK_PRIMARY)
		theme.set_color(&"font_disabled_color", ob_name, UiTokens.INK_MUTED)
		theme.set_constant(&"icon_max_width", ob_name, 18)
		theme.set_constant(&"h_separation", ob_name, 8)
		theme.set_font_size(&"font_size", ob_name, UiTokens.scaled_font_size(UiTokens.TEXT_BODY))

	# PopupMenu
	theme.set_stylebox(&"panel", &"PopupMenu", make_box(UiTokens.SURFACE_MODAL, strong, UiTokens.RADIUS_MD, 1, 6.0, 6.0, 10))
	theme.set_stylebox(&"hover", &"PopupMenu", make_box(UiTokens.SURFACE_ACTIVE, Color.TRANSPARENT, UiTokens.RADIUS_SM, 0, 8.0, 5.0))
	theme.set_stylebox(&"separator", &"PopupMenu", make_box(subtle, Color.TRANSPARENT, 0, 0, 0.0, 1.0))
	theme.set_color(&"font_color", &"PopupMenu", UiTokens.INK_PRIMARY)
	theme.set_color(&"font_hover_color", &"PopupMenu", UiTokens.GOLD_BRIGHT)
	theme.set_color(&"font_disabled_color", &"PopupMenu", UiTokens.INK_MUTED)

	# LineEdit, TextEdit, ItemList
	var input_norm := make_box(UiTokens.SURFACE_WELL, subtle, UiTokens.RADIUS_SM, 1, 10.0, 6.0)
	var input_focus := make_box(UiTokens.SURFACE_RAISED, UiTokens.GOLD, UiTokens.RADIUS_SM, 1, 10.0, 6.0)
	for in_name: StringName in [&"LineEdit", &"TextEdit"]:
		theme.set_stylebox(&"normal", in_name, input_norm)
		theme.set_stylebox(&"focus", in_name, input_focus)
		theme.set_stylebox(&"read_only", in_name, btn_disabled)
		theme.set_color(&"font_color", in_name, UiTokens.INK_PRIMARY)
		theme.set_color(&"font_placeholder_color", in_name, UiTokens.INK_MUTED)
		theme.set_color(&"font_selected_color", in_name, UiTokens.INK_ON_GOLD)
		theme.set_color(&"selection_color", in_name, UiTokens.GOLD)
		theme.set_color(&"caret_color", in_name, UiTokens.GOLD_BRIGHT)
	theme.set_stylebox(&"panel", &"ItemList", input_norm)
	var item_list_focus := make_box(Color.TRANSPARENT, UiTokens.GOLD, UiTokens.RADIUS_SM, 1, 10.0, 6.0)
	item_list_focus.draw_center = false
	theme.set_stylebox(&"focus", &"ItemList", item_list_focus)
	theme.set_stylebox(&"selected", &"ItemList", make_box(UiTokens.SURFACE_ACTIVE, UiTokens.GOLD, UiTokens.RADIUS_SM, 1, 8.0, 4.0))
	theme.set_stylebox(&"selected_focus", &"ItemList", make_box(UiTokens.SURFACE_ACTIVE, UiTokens.GOLD_BRIGHT, UiTokens.RADIUS_SM, 1, 8.0, 4.0))
	theme.set_stylebox(&"hovered", &"ItemList", make_box(UiTokens.SURFACE_RAISED, subtle, UiTokens.RADIUS_SM, 1, 8.0, 4.0))
	theme.set_constant(&"v_separation", &"ItemList", 8)

	# CheckBox / CheckButton / SubtleCheck with vector icons
	var checked_tex := Icons.checkbox_texture(true, false)
	var unchecked_tex := Icons.checkbox_texture(false, false)
	var checked_dis_tex := Icons.checkbox_texture(true, true)
	var unchecked_dis_tex := Icons.checkbox_texture(false, true)
	for chk: StringName in [&"CheckBox", &"SubtleCheck"]:
		theme.set_icon(&"checked", chk, checked_tex)
		theme.set_icon(&"unchecked", chk, unchecked_tex)
		theme.set_icon(&"checked_disabled", chk, checked_dis_tex)
		theme.set_icon(&"unchecked_disabled", chk, unchecked_dis_tex)
		theme.set_constant(&"h_separation", chk, 8)
		theme.set_stylebox(&"normal", chk, ghost_normal)
		theme.set_stylebox(&"hover", chk, make_box(UiTokens.SURFACE_RAISED, Color.TRANSPARENT, UiTokens.RADIUS_SM, 0, 6.0, 4.0))
		theme.set_stylebox(&"pressed", chk, ghost_normal)
		theme.set_stylebox(&"hover_pressed", chk, make_box(UiTokens.SURFACE_RAISED, Color.TRANSPARENT, UiTokens.RADIUS_SM, 0, 6.0, 4.0))
		theme.set_stylebox(&"focus", chk, focus)
		theme.set_color(&"font_color", chk, UiTokens.INK_SECONDARY if chk == &"SubtleCheck" else UiTokens.INK_PRIMARY)
		theme.set_color(&"font_hover_color", chk, UiTokens.INK_PRIMARY)
		theme.set_color(&"font_pressed_color", chk, UiTokens.INK_PRIMARY)
		theme.set_color(&"font_disabled_color", chk, UiTokens.INK_MUTED)
	theme.set_type_variation(&"SubtleCheck", &"CheckBox")
	theme.set_stylebox(&"normal", &"CheckButton", ghost_normal)
	theme.set_stylebox(&"hover", &"CheckButton", make_box(UiTokens.SURFACE_RAISED, Color.TRANSPARENT, UiTokens.RADIUS_SM, 0, 6.0, 4.0))
	theme.set_stylebox(&"focus", &"CheckButton", focus)

	# TabBar & TabContainer (clean bottom-underline active indicator)
	var tab_sel := make_box(UiTokens.SURFACE_RAISED, UiTokens.GOLD, UiTokens.RADIUS_SM, 0, 12.0, 7.0)
	tab_sel.border_width_bottom = 2
	tab_sel.corner_radius_bottom_left = 0
	tab_sel.corner_radius_bottom_right = 0
	var tab_unsel := make_box(Color(0, 0, 0, 0), Color.TRANSPARENT, UiTokens.RADIUS_SM, 0, 12.0, 7.0)
	var tab_hover := make_box(UiTokens.SURFACE_WELL, Color.TRANSPARENT, UiTokens.RADIUS_SM, 0, 12.0, 7.0)
	for tb: StringName in [&"TabBar", &"TabContainer"]:
		theme.set_stylebox(&"tab_selected", tb, tab_sel)
		theme.set_stylebox(&"tab_unselected", tb, tab_unsel)
		theme.set_stylebox(&"tab_hovered", tb, tab_hover)
		theme.set_stylebox(&"tab_focus", tb, focus)
		theme.set_color(&"font_selected_color", tb, UiTokens.INK_PRIMARY)
		theme.set_color(&"font_unselected_color", tb, UiTokens.INK_MUTED)
		theme.set_color(&"font_hovered_color", tb, UiTokens.INK_SECONDARY)
	theme.set_stylebox(&"panel", &"TabContainer", make_box(UiTokens.SURFACE_BASE, subtle, UiTokens.RADIUS_MD, 1, 10.0, 10.0))

	# ProgressBar & Slider
	theme.set_stylebox(&"background", &"ProgressBar", make_box(UiTokens.SURFACE_WELL, subtle, UiTokens.RADIUS_PILL, 1, 0.0, 0.0))
	theme.set_stylebox(&"fill", &"ProgressBar", make_box(UiTokens.GOLD, Color.TRANSPARENT, UiTokens.RADIUS_PILL, 0, 0.0, 0.0))
	theme.set_stylebox(&"slider", &"HSlider", make_box(UiTokens.SURFACE_WELL, subtle, UiTokens.RADIUS_PILL, 1, 0.0, 3.0))
	theme.set_stylebox(&"grabber_area", &"HSlider", make_box(UiTokens.GOLD, Color.TRANSPARENT, UiTokens.RADIUS_PILL, 0, 0.0, 3.0))
	theme.set_stylebox(&"grabber_area_highlight", &"HSlider", make_box(UiTokens.GOLD_BRIGHT, Color.TRANSPARENT, UiTokens.RADIUS_PILL, 0, 0.0, 3.0))

	# Separators, Tooltips, ScrollBars & Container defaults
	theme.set_stylebox(&"separator", &"HSeparator", make_box(subtle, Color.TRANSPARENT, 0, 0, 0.0, 0.5))
	theme.set_stylebox(&"separator", &"VSeparator", make_box(subtle, Color.TRANSPARENT, 0, 0, 0.5, 0.0))
	theme.set_stylebox(&"panel", &"TooltipPanel", make_box(UiTokens.SURFACE_MODAL, strong, UiTokens.RADIUS_SM, 1, 10.0, 6.0, 8))
	theme.set_color(&"font_color", &"TooltipLabel", UiTokens.INK_PRIMARY)
	theme.set_constant(&"separation", &"VBoxContainer", 10)
	theme.set_constant(&"separation", &"HBoxContainer", 8)

	var scroll_track := make_box(Color(0.03, 0.05, 0.08, 0.5), Color.TRANSPARENT, 4, 0, 2.0, 2.0)
	var scroll_grab := make_box(UiTokens.BORDER_STRONG, Color.TRANSPARENT, 4, 0, 2.0, 2.0)
	var scroll_grab_hover := make_box(UiTokens.INK_MUTED, Color.TRANSPARENT, 4, 0, 2.0, 2.0)
	for sb: StringName in [&"VScrollBar", &"HScrollBar"]:
		theme.set_stylebox(&"scroll", sb, scroll_track)
		theme.set_stylebox(&"grabber", sb, scroll_grab)
		theme.set_stylebox(&"grabber_highlight", sb, scroll_grab_hover)
		theme.set_stylebox(&"grabber_pressed", sb, make_box(UiTokens.GOLD, Color.TRANSPARENT, 4, 0, 2.0, 2.0))

	return theme


static func clear_button_overrides(button: Button) -> void:
	if button == null:
		return
	for state: String in ["normal", "hover", "pressed", "disabled", "focus"]:
		button.remove_theme_stylebox_override(state)
	for color_name: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_disabled_color"]:
		button.remove_theme_color_override(color_name)


static func apply_variation(button: Control, variation: StringName) -> void:
	if button == null:
		return
	button.theme_type_variation = variation
	if button is Button:
		clear_button_overrides(button as Button)


static func apply_action(button: Button) -> void: apply_variation(button, &"ActionButton")
static func apply_primary(button: Button) -> void: apply_variation(button, &"PrimaryButton")
static func apply_phase_end(button: Button) -> void: apply_variation(button, &"PhaseEndButton")
static func apply_ghost(button: Button) -> void: apply_variation(button, &"GhostButton")
static func apply_danger(button: Button) -> void: apply_variation(button, &"DangerButton")
static func apply_toolbar(button: Button) -> void: apply_variation(button, &"ToolbarButton")
static func apply_segmented(button: Button) -> void: apply_variation(button, &"SegmentedButton")
static func apply_icon(button: Button) -> void: apply_variation(button, &"IconButton")
static func apply_exit(button: Button) -> void: apply_variation(button, &"ExitButton")
