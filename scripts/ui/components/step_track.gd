class_name StepTrack
extends HBoxContainer
## Horizontal numbered breadcrumb for multi-step workflows (Attack Plan, Charge, Fight, Setup).

const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiTheme = preload("res://scripts/ui/theme/ui_theme.gd")

var _steps: Array[Dictionary] = []
var _active_index: int = 0
var _accent: Color = UiTokens.GOLD_BRIGHT


func _init() -> void:
	add_theme_constant_override(&"separation", 4)


func set_steps(steps: Array[Dictionary], active_index: int, accent_color: Color = UiTokens.GOLD_BRIGHT) -> void:
	_steps = steps
	_active_index = active_index
	_accent = accent_color
	for child: Node in get_children():
		child.queue_free()
	for i in range(steps.size()):
		if i > 0:
			var arrow := Label.new()
			arrow.text = "â€º"
			UiTheme.apply_text_style(arrow, UiTokens.TEXT_CAPTION, "semibold", UiTokens.INK_MUTED)
			add_child(arrow)
		var spec: Dictionary = steps[i]
		var pill := PanelContainer.new()
		pill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var done := bool(spec.get("done", i < active_index))
		var current := i == active_index
		var bg := UiTokens.GOLD_BG if current else (UiTokens.OK_BG if done else UiTokens.SURFACE_WELL)
		var border := _accent if current else (UiTokens.OK if done else UiTokens.BORDER_SUBTLE)
		pill.add_theme_stylebox_override(&"panel", UiTheme.make_box(bg, border, UiTokens.RADIUS_SM, 1, 7.0, 4.0))
		var lbl := Label.new()
		var prefix := "âœ“ " if done and not current else "%d. " % (i + 1)
		lbl.text = prefix + str(spec.get("label", ""))
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.clip_text = true
		lbl.tooltip_text = str(spec.get("tip", lbl.text))
		var fg := _accent if current else (UiTokens.OK if done else UiTokens.INK_MUTED)
		UiTheme.apply_text_style(lbl, UiTokens.TEXT_MICRO, "semibold" if current else "medium", fg)
		pill.add_child(lbl)
		add_child(pill)
