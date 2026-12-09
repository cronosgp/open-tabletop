class_name PhaseTrack
extends HBoxContainer
## Compact single-row horizontal phase stepper highlighting active phase in player colors.

const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiTheme = preload("res://scripts/ui/theme/ui_theme.gd")

const PHASE_STEPS := [
	{"id": "command", "short": "CMD", "full": "Command"},
	{"id": "movement", "short": "MOVE", "full": "Movement"},
	{"id": "shooting", "short": "SHOOT", "full": "Shooting"},
	{"id": "charge", "short": "CHG", "full": "Charge"},
	{"id": "fight", "short": "FIGHT", "full": "Fight"},
]

var _chips: Dictionary = {}
var _deploy_chip: PanelContainer
var _phase_key: String = "command"
var _active_player: int = 1
var _compact: bool = false


func _init() -> void:
	add_theme_constant_override(&"separation", 4)
	_deploy_chip = _create_chip("DEPLOY", "Deployment")
	_deploy_chip.visible = false
	add_child(_deploy_chip)

	for i in range(PHASE_STEPS.size()):
		var spec: Dictionary = PHASE_STEPS[i]
		var chip := _create_chip(str(spec.short), str(spec.full))
		_chips[str(spec.id)] = chip
		add_child(chip)


func _create_chip(short_text: String, tip_text: String) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_PASS
	panel.tooltip_text = tip_text
	var lbl := Label.new()
	lbl.name = &"Label"
	lbl.text = short_text
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(lbl)
	return panel


func set_phase(phase_key: String, active_player: int, compact: bool = false) -> void:
	_phase_key = phase_key
	_active_player = active_player
	_compact = compact
	var is_deploy := phase_key == "deployment"
	_deploy_chip.visible = is_deploy
	var pal := UiTokens.player_theme(active_player)
	var active_index := -1
	for i in range(PHASE_STEPS.size()):
		if str(PHASE_STEPS[i].id) == phase_key:
			active_index = i
			break

	if is_deploy:
		_style_chip(_deploy_chip, "active", pal, "DEPLOY")
	for i in range(PHASE_STEPS.size()):
		var spec: Dictionary = PHASE_STEPS[i]
		var id := str(spec.id)
		var chip: PanelContainer = _chips[id]
		var state := "pending"
		if id == phase_key:
			state = "active"
		elif not is_deploy and active_index >= 0 and i < active_index:
			state = "done"
		var caption: String = str(spec.short) if compact else str(spec.full).to_upper()
		_style_chip(chip, state, pal, caption)


func _style_chip(chip: PanelContainer, state: String, pal: Dictionary, caption: String) -> void:
	var lbl := chip.get_node(&"Label") as Label
	lbl.text = caption
	var pad_h := 7.0 if _compact else 10.0
	if state == "active":
		chip.add_theme_stylebox_override(&"panel", UiTheme.make_box(pal.bg, UiTokens.GOLD_BRIGHT, UiTokens.RADIUS_PILL, 1, pad_h, 4.0))
		UiTheme.apply_text_style(lbl, UiTokens.TEXT_MICRO if _compact else UiTokens.TEXT_CAPTION, "semibold", UiTokens.GOLD_BRIGHT)
	elif state == "done":
		chip.add_theme_stylebox_override(&"panel", UiTheme.make_box(Color(0.24, 0.78, 0.48, 0.10), UiTokens.BORDER_SUBTLE, UiTokens.RADIUS_PILL, 1, pad_h, 4.0))
		UiTheme.apply_text_style(lbl, UiTokens.TEXT_MICRO if _compact else UiTokens.TEXT_CAPTION, "medium", UiTokens.INK_SECONDARY)
	else:
		chip.add_theme_stylebox_override(&"panel", UiTheme.make_box(UiTokens.SURFACE_WELL, UiTokens.BORDER_SUBTLE, UiTokens.RADIUS_PILL, 1, pad_h, 4.0))
		UiTheme.apply_text_style(lbl, UiTokens.TEXT_MICRO if _compact else UiTokens.TEXT_CAPTION, "regular", UiTokens.INK_MUTED)
