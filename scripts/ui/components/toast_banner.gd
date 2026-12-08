class_name ToastBanner
extends PanelContainer
## Transient non-blocking feedback pill that auto-hides without stealing keyboard focus.

const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiTheme = preload("res://scripts/ui/theme/ui_theme.gd")

var _label: Label
var _timer: float = 0.0
var _reduced_motion: bool = false


func _init() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label = Label.new()
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_label)
	set_process(false)


func show_toast(message: String, tone: String = "info", duration: float = 2.8, reduced_motion: bool = false) -> void:
	if message.strip_edges().is_empty():
		return
	_reduced_motion = reduced_motion
	var accent := UiTokens.INFO
	if tone == "ok":
		accent = UiTokens.OK
	elif tone == "warn":
		accent = UiTokens.WARN
	elif tone == "danger":
		accent = UiTokens.DANGER
	add_theme_stylebox_override(&"panel", UiTheme.make_box(UiTokens.SURFACE_MODAL, accent, UiTokens.RADIUS_PILL, 1, 14.0, 6.0, 8))
	UiTheme.apply_text_style(_label, UiTokens.TEXT_CAPTION, "semibold", UiTokens.INK_PRIMARY)
	_label.text = message
	modulate = Color(1, 1, 1, 1)
	visible = true
	_timer = maxf(0.8, duration)
	set_process(true)


func _process(delta: float) -> void:
	_timer -= delta
	if _timer <= 0.0:
		visible = false
		set_process(false)
		return
	if not _reduced_motion and _timer < 0.45:
		modulate.a = clampf(_timer / 0.45, 0.0, 1.0)
