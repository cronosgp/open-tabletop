extends Control
## Lightweight 2D screen-space marquee box overlay for selecting multiple models of a unit.

const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiTheme = preload("res://scripts/ui/theme/ui_theme.gd")

var active := false
var selection_rect := Rect2()
var caption := ""
var _pill: PanelContainer
var _pill_label: Label


func _ready() -> void:
	name = "MarqueeSelectionOverlay"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false

	_pill = PanelContainer.new()
	_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pill.add_theme_stylebox_override(&"panel", UiTheme.make_box(UiTokens.SURFACE_MODAL, UiTokens.GOLD_BRIGHT, UiTokens.RADIUS_PILL, 1, 10.0, 4.0, 8))
	_pill.visible = false
	add_child(_pill)

	_pill_label = Label.new()
	_pill_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiTheme.apply_text_style(_pill_label, UiTokens.TEXT_CAPTION, "semibold", UiTokens.GOLD_BRIGHT)
	_pill.add_child(_pill_label)


func update_box(p_active: bool, p_rect: Rect2, p_caption: String = "") -> void:
	active = p_active
	selection_rect = p_rect.abs()
	caption = p_caption
	visible = active
	if _pill != null and _pill_label != null:
		var show_pill := active and not caption.strip_edges().is_empty()
		_pill.visible = show_pill
		if show_pill:
			_pill_label.text = caption
			var pill_size := _pill.get_combined_minimum_size()
			var vp_size := get_viewport_rect().size
			var px := clampf(selection_rect.end.x + 8.0, 8.0, maxf(8.0, vp_size.x - pill_size.x - 8.0))
			var py := clampf(selection_rect.end.y + 8.0, 8.0, maxf(8.0, vp_size.y - pill_size.y - 8.0))
			_pill.position = Vector2(px, py)
	queue_redraw()


func _draw() -> void:
	if not active or selection_rect.size.x < 1.0 or selection_rect.size.y < 1.0:
		return
	var fill := UiTokens.GOLD
	fill.a = 0.14
	var border := UiTokens.GOLD_BRIGHT
	border.a = 0.92
	draw_rect(selection_rect, fill, true)
	draw_rect(selection_rect, border, false, 2.0)
