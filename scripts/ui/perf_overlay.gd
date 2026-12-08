extends PanelContainer
## Toggleable in-game performance overlay (F3).
## Updates at 4 Hz with pre-created labels so telemetry never adds layout churn.

const PerfMetrics = preload("res://scripts/ui/perf_metrics.gd")
const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiTheme = preload("res://scripts/ui/theme/ui_theme.gd")

var metrics: PerfMetrics
var _header_label: Label
var _budget_label: Label
var _monitors_label: Label
var _scopes_label: Label
var _status_label: Label
var _refresh_accum := 0.0
var _forced_metrics_active := false


func _ready() -> void:
	name = "PerfOverlay"
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_TOP_RIGHT)
	offset_left = -356.0
	offset_top = 74.0
	offset_right = -16.0
	offset_bottom = 0.0
	custom_minimum_size = Vector2(340.0, 0.0)

	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.05, 0.07, 0.10, 0.90)
	box.border_color = Color(0.28, 0.36, 0.45, 0.85)
	box.set_border_width_all(1)
	box.set_corner_radius_all(8)
	box.content_margin_left = 10.0
	box.content_margin_right = 10.0
	box.content_margin_top = 8.0
	box.content_margin_bottom = 8.0
	add_theme_stylebox_override(&"panel", box)

	var col := VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_theme_constant_override(&"separation", 4)
	add_child(col)

	_header_label = _make_label(13, UiTokens.GOLD_BRIGHT, "PERF TELEMETRY (F3)")
	_budget_label = _make_label(12, UiTokens.INK_PRIMARY, "Collecting samples…")
	_monitors_label = _make_label(11, UiTokens.INK_SECONDARY, "")
	_scopes_label = _make_label(11, UiTokens.INK_SECONDARY, "")
	_status_label = _make_label(10, UiTokens.OK, "")
	_status_label.visible = false
	col.add_child(_header_label)
	col.add_child(_budget_label)
	col.add_child(_monitors_label)
	col.add_child(_scopes_label)
	col.add_child(_status_label)

	var btn_row := HBoxContainer.new()
	btn_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn_row.add_theme_constant_override(&"separation", 6)
	col.add_child(btn_row)

	var save_btn := Button.new()
	save_btn.text = "Save JSON"
	save_btn.focus_mode = Control.FOCUS_NONE
	save_btn.custom_minimum_size.y = 26
	save_btn.pressed.connect(_on_save_pressed)
	btn_row.add_child(save_btn)

	var reset_btn := Button.new()
	reset_btn.text = "Reset"
	reset_btn.focus_mode = Control.FOCUS_NONE
	reset_btn.custom_minimum_size.y = 26
	reset_btn.pressed.connect(_on_reset_pressed)
	btn_row.add_child(reset_btn)


func _make_label(size: int, color: Color, initial: String) -> Label:
	var lbl := Label.new()
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.text = initial
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.add_theme_font_size_override(&"font_size", size)
	lbl.add_theme_color_override(&"font_color", color)
	return lbl


func toggle() -> void:
	visible = not visible
	if metrics != null:
		if visible:
			_forced_metrics_active = metrics.enabled
			metrics.set_enabled(true)
			_refresh_accum = 0.25
			refresh_now()
		elif not _forced_metrics_active:
			metrics.set_enabled(false)


func tick(delta: float) -> void:
	if not visible or metrics == null:
		return
	_refresh_accum += delta
	if _refresh_accum >= 0.25:
		_refresh_accum = 0.0
		refresh_now()


func refresh_now() -> void:
	if metrics == null:
		return
	var s: Dictionary = metrics.summary()
	var ft: Dictionary = s.get("frame_time", {})
	var pt: Dictionary = s.get("process_time", {})
	var il: Dictionary = s.get("input_latency", {})
	var mon: Dictionary = s.get("monitors", {})
	var p95 := float(ft.get("p95_ms", 0.0))
	var budget_color := UiTokens.OK if p95 <= 16.67 else (UiTokens.WARN if p95 <= 33.33 else UiTokens.DANGER)
	_budget_label.add_theme_color_override(&"font_color", budget_color)
	_budget_label.text = "FPS %.0f | Frame avg %.2f / p95 %.2f / max %.2f ms\n_process avg %.2f / p95 %.2f ms | Input p95 %.2f ms" % [
		float(mon.get("fps", 0.0)),
		float(ft.get("avg_ms", 0.0)), p95, float(ft.get("max_ms", 0.0)),
		float(pt.get("avg_ms", 0.0)), float(pt.get("p95_ms", 0.0)),
		float(il.get("p95_ms", 0.0)),
	]
	_monitors_label.text = "Draws: %d | Prims: %d | Nodes: %d | Mem: %.1f MB" % [
		int(mon.get("draw_calls", 0)),
		int(mon.get("primitives", 0)),
		int(mon.get("node_count", 0)),
		float(mon.get("static_mem_mb", 0.0)),
	]
	var scopes: Dictionary = s.get("scopes", {})
	var rows: Array[Dictionary] = []
	for k: String in scopes:
		var st: Dictionary = scopes[k]
		if int(st.get("samples", 0)) > 0:
			rows.append({"name": k, "p95": float(st.get("p95_ms", 0.0)), "avg": float(st.get("avg_ms", 0.0)), "calls": int(st.get("calls", 0))})
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a.p95) > float(b.p95))
	var lines: Array[String] = []
	for i in mini(rows.size(), 6):
		var r: Dictionary = rows[i]
		lines.append("%s: avg %.2f / p95 %.2f ms (%d)" % [r.name, r.avg, r.p95, r.calls])
	_scopes_label.text = "\n".join(lines) if not lines.is_empty() else "No scoped events yet."


func _on_save_pressed() -> void:
	if metrics == null:
		return
	var res: Dictionary = metrics.export_snapshot("overlay")
	_status_label.visible = true
	if bool(res.get("ok", false)):
		_status_label.add_theme_color_override(&"font_color", UiTokens.OK)
		_status_label.text = "Saved: " + str(res.get("global_path", res.get("path", "")))
	else:
		_status_label.add_theme_color_override(&"font_color", UiTokens.DANGER)
		_status_label.text = str(res.get("error", "Export failed."))


func _on_reset_pressed() -> void:
	if metrics != null:
		metrics.reset()
		_status_label.visible = false
		refresh_now()
