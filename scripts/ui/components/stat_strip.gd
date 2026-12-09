class_name StatStrip
extends PanelContainer
## Clean 6-column miniature datasheet stat bar (M | T | Sv | W | Ld | OC).

const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiTheme = preload("res://scripts/ui/theme/ui_theme.gd")

const KEYS := ["M", "T", "Sv", "W", "Ld", "OC"]

var _value_labels: Dictionary = {}


func _init() -> void:
	add_theme_stylebox_override(&"panel", UiTheme.make_box(UiTokens.SURFACE_WELL, UiTokens.BORDER_SUBTLE, UiTokens.RADIUS_SM, 1, 8.0, 5.0))
	var grid := GridContainer.new()
	grid.columns = KEYS.size()
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override(&"h_separation", 6)
	grid.add_theme_constant_override(&"v_separation", 1)
	add_child(grid)

	for key: String in KEYS:
		var col := VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.add_theme_constant_override(&"separation", 0)
		grid.add_child(col)

		var hdr := Label.new()
		hdr.text = key
		hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiTheme.apply_text_style(hdr, 10, "semibold", UiTokens.INK_MUTED)
		col.add_child(hdr)

		var val := Label.new()
		val.text = "-"
		val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiTheme.apply_text_style(val, UiTokens.TEXT_CAPTION, "semibold", UiTokens.INK_PRIMARY)
		col.add_child(val)
		_value_labels[key] = val


func set_stats(stats: Dictionary) -> void:
	for key: String in KEYS:
		var lbl := _value_labels[key] as Label
		if lbl == null:
			continue
		var lower := key.to_lower()
		var raw: Variant = stats.get(key, stats.get(lower, "-"))
		lbl.text = "-" if raw == null or str(raw).is_empty() else str(raw)
