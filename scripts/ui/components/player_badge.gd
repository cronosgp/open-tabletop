class_name PlayerBadge
extends PanelContainer
## Compact color-coded badge identifying Player 1, Player 2, or Neutral ownership.

const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiTheme = preload("res://scripts/ui/theme/ui_theme.gd")

var _row: HBoxContainer
var _dot: ColorRect
var _label: Label
var _player: int = 1
var _custom_label: String = ""
var _compact: bool = false


func _init(player: int = 1, label_text: String = "", compact: bool = false) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_row = HBoxContainer.new()
	_row.add_theme_constant_override(&"separation", 6)
	_row.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(_row)

	_dot = ColorRect.new()
	_dot.custom_minimum_size = Vector2(9, 9)
	_dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_row.add_child(_dot)

	_label = Label.new()
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_row.add_child(_label)

	set_player(player, label_text, compact)


func set_player(player: int, label_text: String = "", compact: bool = false) -> void:
	_player = player
	_custom_label = label_text
	_compact = compact
	refresh_theme()


func refresh_theme() -> void:
	var pal := UiTokens.player_theme(_player)
	var accent: Color = pal.primary
	var pad_h := 8.0 if _compact else 11.0
	var pad_v := 3.0 if _compact else 4.0
	var box := UiTheme.make_box(pal.bg, accent, UiTokens.RADIUS_PILL, 1, pad_h, pad_v)
	add_theme_stylebox_override(&"panel", box)
	_dot.color = pal.bright
	_dot.custom_minimum_size = Vector2(7, 7) if _compact else Vector2(9, 9)
	if _custom_label.is_empty():
		_label.text = ("P%d" % _player if _compact else "PLAYER %d" % _player) if _player in [1, 2] else "NEUTRAL"
	else:
		_label.text = _custom_label
	UiTheme.apply_text_style(_label, UiTokens.TEXT_MICRO if _compact else UiTokens.TEXT_CAPTION, "semibold", pal.bright)
