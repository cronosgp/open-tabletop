class_name HealthPips
extends HBoxContainer
## Renders readable per-wound / per-model health pips with numeric fallback for large pools.

const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiTheme = preload("res://scripts/ui/theme/ui_theme.gd")

const MAX_PIPS := 10

var _pips_row: HBoxContainer
var _label: Label


func _init(current: int = 0, maximum: int = 0, accent: Color = UiTokens.OK) -> void:
	add_theme_constant_override(&"separation", 6)
	_pips_row = HBoxContainer.new()
	_pips_row.add_theme_constant_override(&"separation", 2)
	_pips_row.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	add_child(_pips_row)

	_label = Label.new()
	add_child(_label)
	set_values(current, maximum, accent)


func set_values(current: int, maximum: int, accent: Color = UiTokens.OK, suffix: String = "W") -> void:
	for child: Node in _pips_row.get_children():
		child.queue_free()
	var safe_max := maxi(1, maximum)
	var safe_cur := clampi(current, 0, safe_max)
	var ratio := float(safe_cur) / float(safe_max)
	var fill_color := accent
	if safe_cur <= 0:
		fill_color = UiTokens.INK_MUTED
	elif ratio <= 0.34:
		fill_color = UiTokens.DANGER
	elif ratio <= 0.67:
		fill_color = UiTokens.WARN

	if safe_max <= MAX_PIPS:
		_pips_row.visible = true
		for i in range(safe_max):
			var pip := ColorRect.new()
			pip.custom_minimum_size = Vector2(7, 9)
			pip.color = fill_color if i < safe_cur else Color(0.18, 0.23, 0.32, 0.85)
			_pips_row.add_child(pip)
	else:
		_pips_row.visible = false

	_label.text = "%d/%d %s" % [safe_cur, safe_max, suffix]
	UiTheme.apply_text_style(_label, UiTokens.TEXT_MICRO, "semibold", UiTokens.INK_SECONDARY if safe_cur > 0 else UiTokens.INK_MUTED)
