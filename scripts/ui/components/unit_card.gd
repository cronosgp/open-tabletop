class_name UnitCard
extends PanelContainer
## Compact selected-unit tactical card showing player affiliation, stats, wounds, flags, and quick actions.

signal datasheet_requested
signal focus_requested

const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiTheme = preload("res://scripts/ui/theme/ui_theme.gd")
const PlayerBadge = preload("res://scripts/ui/components/player_badge.gd")
const StatStrip = preload("res://scripts/ui/components/stat_strip.gd")
const HealthPips = preload("res://scripts/ui/components/health_pips.gd")
const Icons = preload("res://scripts/ui/dataslate_icons.gd")

var _stripe: ColorRect
var _player_badge: PlayerBadge
var _title_label: Label
var _sub_label: Label
var _stat_strip: StatStrip
var _health_pips: HealthPips
var _flags_label: Label
var _focus_btn: Button
var _sheet_btn: Button


func _init() -> void:
	theme_type_variation = &"ElevatedPanel"
	var root := HBoxContainer.new()
	root.add_theme_constant_override(&"separation", 8)
	add_child(root)

	_stripe = ColorRect.new()
	_stripe.custom_minimum_size = Vector2(4, 0)
	root.add_child(_stripe)

	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override(&"separation", 6)
	root.add_child(body)

	var header := HBoxContainer.new()
	header.add_theme_constant_override(&"separation", 6)
	body.add_child(header)

	_player_badge = PlayerBadge.new(1, "P1", true)
	header.add_child(_player_badge)

	_title_label = Label.new()
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_label.clip_text = true
	UiTheme.apply_display_font(_title_label, 18, true)
	header.add_child(_title_label)

	_focus_btn = Button.new()
	_focus_btn.text = ""
	_focus_btn.tooltip_text = "Focus camera on selected unit [F]"
	_focus_btn.custom_minimum_size = Vector2(28, 28)
	Icons.apply(_focus_btn, "focus")
	UiTheme.apply_icon(_focus_btn)
	_focus_btn.pressed.connect(func() -> void: focus_requested.emit())
	header.add_child(_focus_btn)

	_sheet_btn = Button.new()
	_sheet_btn.text = ""
	_sheet_btn.tooltip_text = "Open full unit datasheet [I]"
	_sheet_btn.custom_minimum_size = Vector2(28, 28)
	Icons.apply(_sheet_btn, "datasheet")
	UiTheme.apply_icon(_sheet_btn)
	_sheet_btn.pressed.connect(func() -> void: datasheet_requested.emit())
	header.add_child(_sheet_btn)

	_sub_label = Label.new()
	_sub_label.clip_text = true
	UiTheme.apply_text_style(_sub_label, UiTokens.TEXT_CAPTION, "regular", UiTokens.INK_SECONDARY)
	body.add_child(_sub_label)

	_stat_strip = StatStrip.new()
	body.add_child(_stat_strip)

	var footer := HBoxContainer.new()
	footer.add_theme_constant_override(&"separation", 8)
	body.add_child(footer)

	_health_pips = HealthPips.new(2, 2)
	footer.add_child(_health_pips)

	_flags_label = Label.new()
	_flags_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_flags_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_flags_label.clip_text = true
	UiTheme.apply_text_style(_flags_label, UiTokens.TEXT_MICRO, "semibold", UiTokens.GOLD_BRIGHT)
	footer.add_child(_flags_label)


func set_unit(data: Dictionary) -> void:
	var owner := int(data.get("owner", 1))
	var pal := UiTokens.player_theme(owner)
	_stripe.color = pal.primary
	_player_badge.set_player(owner, "P%d" % owner if owner in [1, 2] else "?", true)
	_title_label.text = str(data.get("name", "Unit"))
	_sub_label.text = str(data.get("subtitle", ""))
	_sub_label.visible = not _sub_label.text.is_empty()
	_stat_strip.set_stats(data.get("stats", {}))
	_health_pips.set_values(int(data.get("wounds", 0)), int(data.get("max_wounds", 1)), pal.primary, "W")
	var flags: PackedStringArray = PackedStringArray(data.get("flags", []))
	_flags_label.text = " Â· ".join(flags)
	_flags_label.visible = not flags.is_empty()
