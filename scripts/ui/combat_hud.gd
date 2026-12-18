extends Control

signal menu_requested
signal focus_requested
signal overview_requested
signal active_action_requested
signal help_requested
signal diagnostics_requested
signal datasheet_requested
signal history_requested
signal command_panel_requested
signal side_requested(player: int)
signal tools_opening
signal army_requested
signal mission_requested
signal layout_changed
signal tape_toggled
signal screening_rings_toggled
signal threat_rings_toggled
signal los_checker_toggled
signal mission_zones_toggled
signal chat_requested
signal ping_mode_toggled
signal yield_mode_cycled
signal seat_yield_mode_cycled(player: int)

const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiTheme = preload("res://scripts/ui/theme/ui_theme.gd")
const WorkspaceTheme = preload("res://scripts/ui/workspace_theme.gd")
const DataslateIcons = preload("res://scripts/ui/dataslate_icons.gd")
const UiText = preload("res://scripts/ui/ui_text.gd")

const ASSET_TOAST_WIDTH := 320.0

enum Tool {
	CONNECTION, OVERVIEW, FOCUS, ACTIVE_ACTION, PLAYER_1_SIDE, PLAYER_2_SIDE,
	DATASHEET, ARMY, MISSION, TAPE_MEASURE, SCREENING_RINGS, THREAT_RINGS, LOS_CHECKER, MISSION_ZONES,
	CHAT, BOARD_PING, YIELD_P1, YIELD_P2, GUIDE, HISTORY, DIAGNOSTICS, GUIDE_PROGRESS,
}

const TOOL_ICONS := {
	Tool.CONNECTION: "connection",
	Tool.OVERVIEW: "camera",
	Tool.FOCUS: "focus",
	Tool.ACTIVE_ACTION: "actions",
	Tool.PLAYER_1_SIDE: "armies",
	Tool.PLAYER_2_SIDE: "armies",
	Tool.DATASHEET: "datasheet",
	Tool.ARMY: "armies",
	Tool.MISSION: "mission",
	Tool.GUIDE: "guide",
	Tool.HISTORY: "history",
	Tool.DIAGNOSTICS: "diagnostics",
	Tool.GUIDE_PROGRESS: "guide",
}

const STEP_ORDER: Array[String] = ["command", "movement", "shooting", "charge", "fight"]
const STEP_LABELS := {
	"command": "Command",
	"movement": "Move",
	"shooting": "Shoot",
	"charge": "Charge",
	"fight": "Fight",
}

var owner_label: Label
var owner_caption := ""
var tools_button: MenuButton
var asset_badge: Label
var asset_toast: PanelContainer
var asset_toast_text: Label
var asset_toast_timer: Timer
var score_text := ""
var active_step := -1
var _active_player := 1
var _decision_player := 1
var result_recorded := false
var connection_summary := ""
var connection_details := ""
var guide_progress := ""
var focus_available := false
var active_action_available := false
var army_open := true
var mission_available := false
var tape_active := false
var screening_rings_active := false
var threat_rings_active := false
var los_checker_active := false
var mission_zones_active := false
var ping_mode_active := false
var spectator_mode := false
var focus_binding := ""
var yield_mode := "off"
var yield_prefix := ""
var yield_p1_label := "Off"
var yield_p2_label := "Off"
var yield_button: Button
var round_label: Label
var clock_label: Label
var decision_label: Label
var objective_label: Label
var menu_button: Button
var command_panel_button: Button
var step_labels: Dictionary = {}
var step_panels: Dictionary = {}
var header_panel: PanelContainer
var turn_panel: PanelContainer
var decision_panel: PanelContainer
var decision_stripe: ColorRect
var p1_score_chip: PanelContainer
var p1_score_label: Label
var p2_score_chip: PanelContainer
var p2_score_label: Label
var quick_tool_rail: PanelContainer
var _quick_buttons: Dictionary = {}
var _quick_suppressed := false
var _last_clock_text := ""
var _last_clock_flagged := false
var _clock_initialized := false
var _hud_style_cache: Dictionary = {}
var _last_step_visual_key := ""
var _last_decision_visual_key := ""
var _last_score_key := ""


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	theme = UiTheme.build()
	_build()
	get_viewport().size_changed.connect(_fit_hud)
	_fit_hud()


func _build() -> void:
	var bar := PanelContainer.new()
	header_panel = bar
	bar.name = "HudTopBar"
	bar.anchor_right = 1.0
	bar.offset_left = 12
	bar.offset_top = 10
	bar.offset_right = -12
	bar.offset_bottom = 60
	bar.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(bar)

	var top_row := HBoxContainer.new()
	top_row.name = "HudTopRow"
	top_row.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top_row.add_theme_constant_override(&"separation", 10)
	bar.add_child(top_row)

	var steps := HFlowContainer.new()
	steps.name = "HudPhaseTrack"
	steps.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	steps.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	steps.add_theme_constant_override(&"h_separation", 6)
	steps.add_theme_constant_override(&"v_separation", 4)
	top_row.add_child(steps)

	turn_panel = PanelContainer.new()
	turn_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	turn_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	steps.add_child(turn_panel)

	round_label = Label.new()
	round_label.size_flags_horizontal = Control.SIZE_SHRINK_END
	round_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	round_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	round_label.clip_text = false
	round_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	UiTheme.apply_display_font(round_label, 16, true)
	turn_panel.add_child(round_label)

	for step_id: String in STEP_ORDER:
		var chip_panel := PanelContainer.new()
		chip_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		chip_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		steps.add_child(chip_panel)
		var chip := Label.new()
		chip.text = STEP_LABELS[step_id]
		chip.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		chip.clip_text = false
		chip.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
		chip.tooltip_text = "Turn phase %d of %d" % [STEP_ORDER.find(step_id) + 1, STEP_ORDER.size()]
		UiTheme.apply_text_style(chip, UiTokens.TEXT_CAPTION, "semibold", UiTokens.INK_MUTED)
		chip_panel.add_child(chip)
		step_labels[step_id] = chip
		step_panels[step_id] = chip_panel

	var utility := HBoxContainer.new()
	utility.name = "HudUtilityRow"
	utility.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	utility.add_theme_constant_override(&"separation", 6)
	top_row.add_child(utility)

	objective_label = Label.new()
	objective_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	objective_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	objective_label.size_flags_horizontal = Control.SIZE_SHRINK_END
	objective_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	objective_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	objective_label.clip_text = false
	objective_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	UiTheme.apply_text_style(objective_label, UiTokens.TEXT_CAPTION, "semibold", UiTokens.INK_PRIMARY)
	utility.add_child(objective_label)

	var score_pills := HBoxContainer.new()
	score_pills.name = "ScorePills"
	score_pills.mouse_filter = Control.MOUSE_FILTER_IGNORE
	score_pills.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	score_pills.add_theme_constant_override(&"separation", 6)
	objective_label.add_child(score_pills)

	p1_score_chip = PanelContainer.new()
	p1_score_chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	p1_score_chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p1_score_chip.visible = false
	p1_score_label = Label.new()
	p1_score_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p1_score_chip.add_child(p1_score_label)
	score_pills.add_child(p1_score_chip)

	p2_score_chip = PanelContainer.new()
	p2_score_chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	p2_score_chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p2_score_chip.visible = false
	p2_score_label = Label.new()
	p2_score_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p2_score_chip.add_child(p2_score_label)
	score_pills.add_child(p2_score_chip)

	clock_label = Label.new()
	clock_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	clock_label.size_flags_horizontal = Control.SIZE_SHRINK_END
	clock_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	clock_label.visible = false
	UiTheme.apply_text_style(clock_label, UiTokens.TEXT_CAPTION, "semibold", UiTokens.GOLD_BRIGHT)
	utility.add_child(clock_label)

	yield_button = Button.new()
	yield_button.name = "YieldModeButton"
	yield_button.text = UiText.t("UI_YIELD_BUTTON", "%sYield: %s", ["", UiText.t("UI_YIELD_OFF", "Off")])
	yield_button.focus_mode = Control.FOCUS_ALL
	yield_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	yield_button.custom_minimum_size = Vector2(78, 32)
	yield_button.tooltip_text = "Auto-pass 0 CP optional reactions & keep-roll prompts (Off → Phase → Round). Never spends CP or skips mandatory choices."
	yield_button.pressed.connect(func(): yield_mode_cycled.emit())
	UiTheme.apply_toolbar(yield_button)
	utility.add_child(yield_button)

	command_panel_button = Button.new()
	command_panel_button.text = UiText.t("UI_HUD_SHOW_PANEL", "Show panel")
	command_panel_button.focus_mode = Control.FOCUS_ALL
	command_panel_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	command_panel_button.custom_minimum_size = Vector2(88, 32)
	command_panel_button.tooltip_text = "Show or hide the right command panel."
	command_panel_button.pressed.connect(func(): command_panel_requested.emit())
	UiTheme.apply_toolbar(command_panel_button)
	DataslateIcons.apply(command_panel_button, "actions")
	utility.add_child(command_panel_button)

	tools_button = MenuButton.new()
	tools_button.text = UiText.t("UI_HUD_TOOLS", "Tools")
	tools_button.focus_mode = Control.FOCUS_ALL
	tools_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tools_button.flat = false
	tools_button.custom_minimum_size = Vector2(84, 32)
	tools_button.tooltip_text = "Camera, army, mission, guide and history tools."
	DataslateIcons.apply(tools_button, "tools")
	utility.add_child(tools_button)

	menu_button = Button.new()
	menu_button.text = UiText.t("UI_HUD_MENU", "Menu")
	menu_button.focus_mode = Control.FOCUS_ALL
	menu_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	menu_button.custom_minimum_size = Vector2(78, 32)
	menu_button.tooltip_text = "Open the match menu (Escape)."
	menu_button.pressed.connect(func(): menu_requested.emit())
	UiTheme.apply_ghost(menu_button)
	DataslateIcons.apply(menu_button, "menu")
	utility.add_child(menu_button)

	yield_button.focus_neighbor_right = yield_button.get_path_to(command_panel_button)
	command_panel_button.focus_neighbor_left = command_panel_button.get_path_to(yield_button)
	command_panel_button.focus_neighbor_right = command_panel_button.get_path_to(tools_button)
	tools_button.focus_neighbor_left = tools_button.get_path_to(command_panel_button)
	tools_button.focus_neighbor_right = tools_button.get_path_to(menu_button)
	menu_button.focus_neighbor_left = menu_button.get_path_to(tools_button)

	asset_badge = Label.new()
	asset_badge.text = "!"
	asset_badge.custom_minimum_size = Vector2(18, 16)
	asset_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	asset_badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	UiTheme.apply_text_style(asset_badge, UiTokens.TEXT_CAPTION, "semibold", UiTokens.WARN)
	asset_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	asset_badge.anchor_left = 1.0
	asset_badge.anchor_right = 1.0
	asset_badge.offset_left = -16.0
	asset_badge.offset_top = 0.0
	asset_badge.hide()
	tools_button.add_child(asset_badge)

	tools_button.about_to_popup.connect(_refresh_tools_menu)
	var popup := tools_button.get_popup()
	popup.add_theme_constant_override(&"icon_max_width", 16)
	popup.add_theme_constant_override(&"item_start_padding", 8)
	popup.add_theme_constant_override(&"item_end_padding", 10)
	popup.add_theme_constant_override(&"h_separation", 8)
	popup.id_pressed.connect(_activate_tool)
	popup.popup_hide.connect(func():
		if tools_button != null and tools_button.is_visible_in_tree() and get_viewport().gui_get_focus_owner() == null:
			tools_button.call_deferred("grab_focus")
	)

	# Floating player-tinted DecisionBanner below header bar
	decision_panel = PanelContainer.new()
	decision_panel.name = "DecisionBanner"
	decision_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(decision_panel)

	var decision_hbox := HBoxContainer.new()
	decision_hbox.add_theme_constant_override(&"separation", 8)
	decision_panel.add_child(decision_hbox)

	decision_stripe = ColorRect.new()
	decision_stripe.custom_minimum_size = Vector2(4, 0)
	decision_stripe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	decision_hbox.add_child(decision_stripe)

	var decision_row := VBoxContainer.new()
	decision_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	decision_row.add_theme_constant_override(&"separation", 2)
	decision_hbox.add_child(decision_row)

	owner_label = Label.new()
	owner_label.text = "PLAYER 1 DECIDES"
	owner_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	owner_label.max_lines_visible = -1
	owner_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	owner_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UiTheme.apply_text_style(owner_label, UiTokens.TEXT_MICRO, "semibold", UiTokens.GOLD_BRIGHT)
	decision_row.add_child(owner_label)

	decision_label = Label.new()
	decision_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	decision_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	decision_label.max_lines_visible = -1
	decision_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	UiTheme.apply_text_style(decision_label, UiTokens.TEXT_BODY, "medium", UiTokens.INK_PRIMARY)
	decision_row.add_child(decision_label)

	var help_btn := Button.new()
	help_btn.text = "Help"
	help_btn.tooltip_text = "Open rules guide & blocker details"
	help_btn.custom_minimum_size = Vector2(52, 28)
	help_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	help_btn.focus_mode = Control.FOCUS_ALL
	UiTheme.apply_ghost(help_btn)
	help_btn.pressed.connect(func() -> void: help_requested.emit())
	decision_hbox.add_child(help_btn)

	# Bottom-center quick board tool dock
	_build_quick_tool_rail()

	header_panel.minimum_size_changed.connect(func():
		_sync_header_height()
		_position_asset_toast()
		_position_decision_fallback()
		layout_changed.emit()
	)
	header_panel.resized.connect(func():
		call_deferred("_sync_header_height")
	)
	decision_panel.minimum_size_changed.connect(func():
		if decision_panel == null:
			return
		var min_h := decision_panel.get_combined_minimum_size().y
		if absf(decision_panel.size.y - min_h) > 0.5:
			decision_panel.size.y = min_h
			layout_changed.emit()
	)

	asset_toast = PanelContainer.new()
	asset_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	asset_toast.offset_right = ASSET_TOAST_WIDTH
	add_child(asset_toast)
	asset_toast_text = Label.new()
	asset_toast_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	asset_toast_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	asset_toast.add_child(asset_toast_text)
	asset_toast.hide()

	asset_toast_timer = Timer.new()
	asset_toast_timer.one_shot = true
	asset_toast_timer.wait_time = 3.2
	asset_toast_timer.timeout.connect(asset_toast.hide)
	add_child(asset_toast_timer)

	apply_theme_tokens()


func _build_quick_tool_rail() -> void:
	quick_tool_rail = PanelContainer.new()
	quick_tool_rail.name = "BoardQuickToolRail"
	quick_tool_rail.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(quick_tool_rail)

	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 4)
	quick_tool_rail.add_child(row)

	_add_quick_btn(row, "tape", "Tape", "Toggle measuring tape [M]", true, func() -> void:
		tape_active = not tape_active
		tape_toggled.emit()
		_sync_quick_buttons()
	)
	_add_quick_btn(row, "rings", "Threat", "Toggle move & charge rings", true, func() -> void:
		threat_rings_active = not threat_rings_active
		threat_rings_toggled.emit()
		_sync_quick_buttons()
	)
	_add_quick_btn(row, "screen", "9″", "Toggle 9-inch Reserves exclusion rings", true, func() -> void:
		screening_rings_active = not screening_rings_active
		screening_rings_toggled.emit()
		_sync_quick_buttons()
	)
	_add_quick_btn(row, "los", "LOS", "Toggle 3D line-of-sight checker", true, func() -> void:
		los_checker_active = not los_checker_active
		los_checker_toggled.emit()
		_sync_quick_buttons()
	)
	_add_quick_btn(row, "zones", "Zones", "Toggle mission scoring zones (Quarters, 6\" Center, 6\" Edges)", true, func() -> void:
		mission_zones_active = not mission_zones_active
		mission_zones_toggled.emit()
		_sync_quick_buttons()
	)
	row.add_child(VSeparator.new())
	_add_quick_btn(row, "overview", "Overview", "Reset camera to battlefield overview [1]", false, func() -> void:
		overview_requested.emit()
	)
	_add_quick_btn(row, "mission", "Mission", "View mission score and objectives", false, func() -> void:
		if mission_available: mission_requested.emit()
	)
	_add_quick_btn(row, "log", "Log", "Open battle log [L]", false, func() -> void:
		history_requested.emit()
	)
	_add_quick_btn(row, "chat", "Chat", "Open match chat & pings", false, func() -> void:
		chat_requested.emit()
	)


func _add_quick_btn(parent: HBoxContainer, id: String, text: String, tip: String, toggle: bool, callback: Callable) -> void:
	var btn := Button.new()
	btn.text = text
	btn.tooltip_text = tip
	btn.toggle_mode = toggle
	btn.focus_mode = Control.FOCUS_NONE
	btn.custom_minimum_size = Vector2(0, 28)
	UiTheme.apply_toolbar(btn)
	btn.pressed.connect(callback)
	parent.add_child(btn)
	_quick_buttons[id] = btn


func _sync_quick_buttons() -> void:
	var states := {
		"tape": tape_active,
		"rings": threat_rings_active,
		"screen": screening_rings_active,
		"los": los_checker_active,
		"zones": mission_zones_active,
	}
	for id: String in states:
		var btn := _quick_buttons.get(id) as Button
		if btn != null:
			btn.set_pressed_no_signal(bool(states[id]))
	var mission_btn := _quick_buttons.get("mission") as Button
	if mission_btn != null:
		mission_btn.visible = mission_available
	var zones_btn := _quick_buttons.get("zones") as Button
	if zones_btn != null:
		zones_btn.visible = mission_available


func set_quick_rail_suppressed(suppressed: bool) -> void:
	_quick_suppressed = suppressed
	if quick_tool_rail != null:
		quick_tool_rail.visible = not suppressed


func apply_theme_tokens() -> void:
	theme = UiTheme.build()
	if header_panel != null:
		header_panel.add_theme_stylebox_override(&"panel", UiTheme.make_box(UiTokens.SURFACE_BAR, UiTokens.border_default(), UiTokens.RADIUS_MD, 1, 12.0, 6.0, 8))
	if quick_tool_rail != null:
		quick_tool_rail.add_theme_stylebox_override(&"panel", UiTheme.make_box(UiTokens.SURFACE_MODAL, UiTokens.border_default(), UiTokens.RADIUS_PILL, 1, 10.0, 4.0, 10))
	if asset_toast != null:
		asset_toast.add_theme_stylebox_override(&"panel", UiTheme.make_box(UiTokens.SURFACE_MODAL, UiTokens.WARN, UiTokens.RADIUS_MD, 1, 12.0, 8.0, 10))
	if tools_button != null:
		var normal := UiTheme.make_box(UiTokens.SURFACE_RAISED, UiTokens.border_default(), UiTokens.RADIUS_SM, 1, 10.0, 5.0)
		var hover := UiTheme.make_box(UiTokens.SURFACE_CARD, UiTokens.border_emphasis(), UiTokens.RADIUS_SM, 1, 10.0, 5.0)
		tools_button.add_theme_stylebox_override(&"normal", normal)
		tools_button.add_theme_stylebox_override(&"hover", hover)
		tools_button.add_theme_stylebox_override(&"pressed", UiTheme.make_box(UiTokens.SURFACE_ACTIVE, UiTokens.GOLD, UiTokens.RADIUS_SM, 1, 10.0, 5.0))
		tools_button.add_theme_stylebox_override(&"focus", UiTheme.focus_box(UiTokens.RADIUS_SM))
		tools_button.add_theme_stylebox_override(&"disabled", UiTheme.make_box(UiTokens.SURFACE_WELL, UiTokens.BORDER_SUBTLE, UiTokens.RADIUS_SM, 1, 10.0, 5.0))
	_sync_yield_button()
	_refresh_step_visuals()
	_refresh_decision_visuals()
	_format_score()


func set_asset_warning(message: String) -> void:
	asset_badge.visible = not message.is_empty()
	asset_toast_timer.stop()
	asset_toast.hide()
	if message.is_empty():
		return
	asset_toast_text.text = message
	_position_asset_toast()
	asset_toast.show()
	asset_toast_timer.start()


func _position_asset_toast() -> void:
	if asset_toast == null or header_panel == null:
		return
	asset_toast.offset_top = header_panel.get_rect().end.y + 58.0
	asset_toast.offset_bottom = asset_toast.offset_top + asset_toast.get_combined_minimum_size().y


func fit_asset_toast(left: float, right: float) -> void:
	if asset_toast == null:
		return
	var centered := (left + right - ASSET_TOAST_WIDTH) * 0.5
	asset_toast.offset_left = maxf(16.0, minf(centered, right - ASSET_TOAST_WIDTH))
	asset_toast.offset_right = asset_toast.offset_left + ASSET_TOAST_WIDTH
	_fit_quick_rail(left, right)


func _position_decision_fallback() -> void:
	if decision_panel == null or header_panel == null:
		return
	var vp := get_viewport_rect().size
	fit_decision_banner(16.0, vp.x - 16.0)
	_fit_quick_rail(16.0, vp.x - 16.0)


func _sync_header_height() -> void:
	if header_panel == null:
		return
	var min_h := header_panel.get_combined_minimum_size().y
	header_panel.offset_bottom = header_panel.offset_top + min_h


func fit_decision_banner(left: float, right: float) -> void:
	if decision_panel == null or header_panel == null:
		return
	_sync_header_height()
	var gap := maxf(260.0, right - left)
	var width := minf(680.0, maxf(260.0, gap))
	var x := left + maxf(0.0, (gap - width) * 0.5)
	var y := header_panel.offset_top + maxf(header_panel.size.y, header_panel.get_combined_minimum_size().y) + 6.0
	decision_panel.position = Vector2(x, y)
	decision_panel.custom_minimum_size = Vector2(width, 0.0)
	var min_h := decision_panel.get_combined_minimum_size().y
	decision_panel.size = Vector2(width, min_h)


func _fit_quick_rail(left: float, right: float) -> void:
	if quick_tool_rail == null:
		return
	var vp := get_viewport_rect().size
	var gap := maxf(280.0, right - left)
	var w := minf(quick_tool_rail.get_combined_minimum_size().x + 8.0, gap - 12.0)
	var h := maxf(34.0, quick_tool_rail.get_combined_minimum_size().y)
	quick_tool_rail.size = Vector2(w, h)
	quick_tool_rail.position = Vector2(left + maxf(0.0, (gap - w) * 0.5), maxf(100.0, vp.y - h - 10.0))


func set_round(text: String) -> void:
	round_label.text = text
	_fit_round_label()


func _fit_round_label() -> void:
	round_label.custom_minimum_size.x = 0
	round_label.custom_minimum_size.x = round_label.get_minimum_size().x


func set_steps(phase: String, round_number: int, active_player: int, decision_player: int = -1) -> void:
	result_recorded = false
	_active_player = active_player
	if decision_player < 0:
		decision_player = active_player
	_decision_player = decision_player
	var mapped := phase
	if phase in ["start_turn", "command"]:
		mapped = "command"
	elif phase == "end_turn":
		mapped = "fight"
	var current_index := STEP_ORDER.find(mapped)
	if phase.is_empty():
		current_index = -1
	elif current_index < 0:
		_show_turn_owner(round_number, active_player, decision_player, true)
	else:
		_show_turn_owner(round_number, active_player, decision_player, false)
	active_step = current_index
	_refresh_step_visuals()
	_format_step_captions(get_viewport_rect().size.x < 1280.0)


func _cached_box(key: String, builder: Callable) -> StyleBoxFlat:
	if _hud_style_cache.has(key):
		return _hud_style_cache[key] as StyleBoxFlat
	var box: StyleBoxFlat = builder.call()
	_hud_style_cache[key] = box
	return box


func _refresh_step_visuals() -> void:
	var visual_key := "%d|%d|%s|%s|%d" % [_active_player, active_step, UiTokens.player_palette_id, str(UiTokens.high_contrast_borders), UiTokens.scaled_font_size(15)]
	if visual_key == _last_step_visual_key:
		return
	_last_step_visual_key = visual_key
	if turn_panel != null and round_label != null:
		var turn_pal := UiTokens.player_theme(_active_player)
		var turn_key := "turn:%d:%s:%s" % [_active_player, UiTokens.player_palette_id, str(UiTokens.high_contrast_borders)]
		turn_panel.add_theme_stylebox_override(&"panel", _cached_box(turn_key, func(): return UiTheme.make_box(turn_pal.bg, turn_pal.primary, UiTokens.RADIUS_PILL, 1, 10.0, 4.0)))
		UiTheme.apply_display_font(round_label, 15, true)
		round_label.add_theme_color_override(&"font_color", turn_pal.bright)
	var pal := UiTokens.player_theme(_active_player)
	for index in STEP_ORDER.size():
		var step_id: String = STEP_ORDER[index]
		var chip: Label = step_labels.get(step_id)
		var chip_panel: PanelContainer = step_panels.get(step_id)
		if chip == null or chip_panel == null:
			continue
		var color := UiTokens.INK_MUTED
		var background: StyleBoxFlat
		if active_step >= 0 and index < active_step:
			color = UiTokens.INK_SECONDARY
			background = _cached_box("step:done:%s" % str(UiTokens.high_contrast_borders), func(): return UiTheme.make_box(UiTokens.OK_BG, UiTokens.border_default(), UiTokens.RADIUS_PILL, 1, 8.0, 3.0))
		elif index == active_step:
			color = UiTokens.GOLD_BRIGHT
			background = _cached_box("step:active:%d:%s:%s" % [_active_player, UiTokens.player_palette_id, str(UiTokens.high_contrast_borders)], func(): return UiTheme.make_box(pal.bg, UiTokens.GOLD_BRIGHT, UiTokens.RADIUS_PILL, 1, 10.0, 3.0))
		else:
			background = _cached_box("step:todo:%s" % str(UiTokens.high_contrast_borders), func(): return UiTheme.make_box(UiTokens.SURFACE_WELL, UiTokens.border_default(), UiTokens.RADIUS_PILL, 1, 8.0, 3.0))
		chip_panel.add_theme_stylebox_override(&"panel", background)
		chip.add_theme_color_override(&"font_color", color)


func _format_step_captions(compact: bool) -> void:
	for index in STEP_ORDER.size():
		var step_id := STEP_ORDER[index]
		var caption: String = STEP_LABELS[step_id]
		if not result_recorded:
			if active_step >= 0 and index < active_step:
				caption = "✓ " + caption
			elif not compact:
				caption = "%d %s" % [index + 1, caption]
				if index == active_step:
					caption += " · NOW"
		step_labels[step_id].text = caption


func _show_turn_owner(round_number: int, active_player: int, decision_player: int, setup: bool) -> void:
	_decision_player = decision_player
	var caption := UiText.t("UI_HUD_SETUP_TURN", "Setup · P%d turn", [active_player]) if setup else UiText.t("UI_HUD_ROUND_TURN", "R%d · P%d turn", [round_number, active_player])
	owner_caption = UiText.t("UI_HUD_PLAYER_DECIDES", "PLAYER %d DECIDES", [decision_player]) if decision_player in [1, 2] else UiText.t("UI_HUD_WAITING", "WAITING")
	set_decision_kind("")
	owner_label.tooltip_text = "Turn ownership and the current decision owner are separate."
	round_label.text = caption
	round_label.tooltip_text = "Round %d · Player %d's turn · Player %d decides" % [round_number, active_player, decision_player]
	_fit_round_label()
	_refresh_decision_visuals()


func _refresh_decision_visuals() -> void:
	if decision_panel == null or owner_label == null:
		return
	var owner_p := _decision_player if _decision_player in [1, 2] else _active_player
	var other_decides := _decision_player > 0 and _active_player > 0 and _decision_player != _active_player
	var dec_key := "%d|%s|%s|%s" % [owner_p, str(other_decides), UiTokens.player_palette_id, str(UiTokens.high_contrast_borders)]
	if dec_key == _last_decision_visual_key:
		return
	_last_decision_visual_key = dec_key
	var pal := UiTokens.player_theme(owner_p)
	var border_col: Color = UiTokens.WARN if other_decides else pal.primary
	decision_panel.add_theme_stylebox_override(&"panel", _cached_box("dec:" + dec_key, func(): return UiTheme.make_box(UiTokens.SURFACE_MODAL, border_col, UiTokens.RADIUS_MD, 1, 10.0, 5.0, 8)))
	if decision_stripe != null:
		decision_stripe.color = border_col
	owner_label.add_theme_color_override(&"font_color", UiTokens.WARN if other_decides else pal.bright)


func set_decision_kind(kind: String) -> void:
	var target_text := owner_caption if kind.is_empty() else "%s · %s" % [kind.to_upper(), owner_caption]
	if owner_label.text != target_text:
		owner_label.text = target_text


func set_connection(summary: String, details: String) -> void:
	connection_summary = summary
	connection_details = details


func set_clock_text(text: String, flagged: bool = false) -> void:
	if clock_label == null:
		return
	if _clock_initialized and text == _last_clock_text and flagged == _last_clock_flagged:
		return
	_clock_initialized = true
	_last_clock_text = text
	_last_clock_flagged = flagged
	var should_show := not text.is_empty()
	if clock_label.visible != should_show:
		clock_label.visible = should_show
	if clock_label.text != text:
		clock_label.text = text
	clock_label.add_theme_color_override(&"font_color", UiTokens.DANGER if flagged else UiTokens.GOLD_BRIGHT)


func set_yield_status(mode_id: String, prefix: String, p1_label: String, p2_label: String) -> void:
	yield_mode = mode_id
	yield_prefix = prefix
	yield_p1_label = p1_label
	yield_p2_label = p2_label
	_sync_yield_button()


func _sync_yield_button() -> void:
	if yield_button == null:
		return
	var compact := get_viewport_rect().size.x < 1280.0
	var mode_cap := UiText.t("UI_YIELD_OFF", "Off") if yield_mode == "off" else ("Ph" if compact and yield_mode == "phase" else ("Rd" if compact and yield_mode == "round" else (UiText.t("UI_YIELD_PHASE", "Phase") if yield_mode == "phase" else UiText.t("UI_YIELD_ROUND", "Round"))))
	yield_button.text = UiText.t("UI_YIELD_BUTTON", "%sYield: %s", [yield_prefix, mode_cap])
	if yield_mode == "off":
		UiTheme.apply_toolbar(yield_button)
	else:
		yield_button.add_theme_stylebox_override(&"normal", UiTheme.make_box(UiTokens.SURFACE_ACTIVE, UiTokens.GOLD, UiTokens.RADIUS_SM, 1, 10.0, 5.0))
		yield_button.add_theme_stylebox_override(&"hover", UiTheme.make_box(UiTokens.SURFACE_CARD, UiTokens.GOLD_BRIGHT, UiTokens.RADIUS_SM, 1, 10.0, 5.0))
		yield_button.add_theme_stylebox_override(&"pressed", UiTheme.make_box(UiTokens.SURFACE_ACTIVE, UiTokens.GOLD_BRIGHT, UiTokens.RADIUS_SM, 1, 10.0, 5.0))
		yield_button.add_theme_color_override(&"font_color", UiTokens.GOLD_BRIGHT)
		yield_button.add_theme_color_override(&"font_hover_color", UiTokens.GOLD_BRIGHT)


func set_spectator_mode(enabled: bool) -> void:
	spectator_mode = enabled
	if enabled and owner_label != null:
		owner_label.text = UiText.t("UI_HUD_SPECTATOR", "SPECTATOR · READ-ONLY")


func set_complete(round_number: int) -> void:
	result_recorded = true
	owner_label.text = UiText.t("UI_HUD_RECORDED_RESULT", "RECORDED RESULT")
	round_label.text = UiText.t("UI_HUD_RESULT", "Result")
	round_label.tooltip_text = "Recorded result · round %d" % round_number
	_fit_round_label()
	for step: String in STEP_ORDER:
		var chip: Label = step_labels[step]
		chip.text = STEP_LABELS[step]
		chip.add_theme_color_override(&"font_color", UiTokens.INK_MUTED)
		chip.remove_theme_stylebox_override(&"normal")


func set_focus_available(available: bool) -> void:
	focus_available = available


func set_focus_binding_label(key_label: String) -> void:
	focus_binding = key_label


func set_army_open(open: bool) -> void:
	army_open = open


func set_mission_available(available: bool) -> void:
	mission_available = available
	_sync_quick_buttons()


func set_command_panel_open(open: bool) -> void:
	command_panel_button.set_meta("panel_open", open)
	command_panel_button.text = UiText.t("UI_HUD_HIDE_PANEL", "Hide panel") if open else UiText.t("UI_HUD_SHOW_PANEL", "Show panel")
	command_panel_button.tooltip_text = "Hide the command panel." if open else "Show the command panel."


func apply_localization() -> void:
	if menu_button != null:
		menu_button.text = UiText.t("UI_HUD_MENU", "Menu")
	if tools_button != null:
		tools_button.text = UiText.t("UI_HUD_TOOLS", "Tools")
	if command_panel_button != null:
		var panel_open := bool(command_panel_button.get_meta("panel_open", false))
		command_panel_button.text = UiText.t("UI_HUD_HIDE_PANEL", "Hide panel") if panel_open else UiText.t("UI_HUD_SHOW_PANEL", "Show panel")
	_fit_hud()


func set_guide_progress(active: bool, step: int = 0, total: int = 10) -> void:
	guide_progress = "GUIDE %d/%d" % [step, total] if active else ""


func set_score_text(text: String) -> void:
	score_text = text
	_format_score()


func _format_score() -> void:
	if objective_label == null:
		return
	var trimmed := score_text.strip_edges()
	var score_key := "%s|%s|%s|%d" % [trimmed, UiTokens.player_palette_id, str(UiTokens.high_contrast_borders), UiTokens.scaled_font_size(UiTokens.TEXT_CAPTION)]
	if score_key == _last_score_key:
		return
	_last_score_key = score_key
	var split_parts := trimmed.split("   ", false)
	if split_parts.size() == 2 and p1_score_chip != null and p2_score_chip != null:
		var p1_pal := UiTokens.player_theme(1)
		var p2_pal := UiTokens.player_theme(2)
		p1_score_chip.visible = true
		p2_score_chip.visible = true
		p1_score_chip.add_theme_stylebox_override(&"panel", _cached_box("score:1:%s:%s" % [UiTokens.player_palette_id, str(UiTokens.high_contrast_borders)], func(): return UiTheme.make_box(p1_pal.bg, p1_pal.primary, UiTokens.RADIUS_PILL, 1, 9.0, 3.0)))
		UiTheme.apply_text_style(p1_score_label, UiTokens.TEXT_CAPTION, "semibold", p1_pal.bright)
		p1_score_label.text = split_parts[0].strip_edges()
		p2_score_chip.add_theme_stylebox_override(&"panel", _cached_box("score:2:%s:%s" % [UiTokens.player_palette_id, str(UiTokens.high_contrast_borders)], func(): return UiTheme.make_box(p2_pal.bg, p2_pal.primary, UiTokens.RADIUS_PILL, 1, 9.0, 3.0)))
		UiTheme.apply_text_style(p2_score_label, UiTokens.TEXT_CAPTION, "semibold", p2_pal.bright)
		p2_score_label.text = split_parts[1].strip_edges()
		objective_label.visible = true
		objective_label.self_modulate = Color(1.0, 1.0, 1.0, 0.0)
		objective_label.text = trimmed
		var pills_row := p1_score_chip.get_parent() as Control
		if pills_row != null:
			objective_label.custom_minimum_size = pills_row.get_combined_minimum_size()
		return
	if p1_score_chip != null:
		p1_score_chip.visible = false
	if p2_score_chip != null:
		p2_score_chip.visible = false
	objective_label.custom_minimum_size = Vector2.ZERO
	objective_label.self_modulate = Color.WHITE
	objective_label.visible = not trimmed.is_empty()
	objective_label.text = trimmed


func _refresh_tools_menu() -> void:
	tools_opening.emit()
	_sync_quick_buttons()
	tools_button.get_popup().clear()
	if not connection_summary.is_empty():
		_add_tool(Tool.CONNECTION, connection_summary, false, connection_details)
	_add_tool(Tool.OVERVIEW, UiText.t("UI_HUD_BOARD_OVERVIEW", "Board overview"))
	var focus_hint := "Center the camera on the selected unit."
	if not focus_binding.is_empty():
		focus_hint += " Shortcut: %s." % focus_binding
	_add_tool(Tool.FOCUS, UiText.t("UI_HUD_SELECTED_UNIT", "Selected unit"), focus_available, focus_hint)
	_add_tool(Tool.ACTIVE_ACTION, UiText.t("UI_HUD_ACTIVE_ACTION", "Active action"), active_action_available)
	_add_tool(Tool.PLAYER_1_SIDE, UiText.t("UI_HUD_PLAYER_SIDE", "Player %d side", [1]))
	_add_tool(Tool.PLAYER_2_SIDE, UiText.t("UI_HUD_PLAYER_SIDE", "Player %d side", [2]))
	_add_tool(Tool.DATASHEET, UiText.t("UI_HUD_SELECTED_DATASHEET", "Selected datasheet"), focus_available)
	if not army_open:
		_add_tool(Tool.ARMY, UiText.t("UI_HUD_ARMY", "Army"), true, "Show the army list and the selected model card.")
	if mission_available:
		_add_tool(Tool.MISSION, UiText.t("UI_HUD_MISSION", "Mission"), true, "Read the mission score, objectives and latest resolved control values.")
	_add_tool(Tool.TAPE_MEASURE, ("✓ " if tape_active else "") + UiText.t("UI_HUD_TAPE_MEASURE", "Measuring tape"), true, "Toggle 3D tabletop measuring tape between points or model bases.")
	_add_tool(Tool.SCREENING_RINGS, ("✓ " if screening_rings_active else "") + UiText.t("UI_HUD_SCREENING_RINGS", "9″ screening rings"), true, "Toggle 9-inch Deep Strike / Reserves exclusion rings around enemy models.")
	_add_tool(Tool.THREAT_RINGS, ("✓ " if threat_rings_active else "") + UiText.t("UI_HUD_THREAT_RINGS", "Move & charge rings"), true, "Toggle Movement, Advance, and Charge reach rings around the selected unit.")
	_add_tool(Tool.LOS_CHECKER, ("✓ " if los_checker_active else "") + UiText.t("UI_HUD_LOS_CHECKER", "3D LOS checker"), true, "Preview exact 3D line of sight from the selected model to hovered units.")
	if mission_available:
		_add_tool(Tool.MISSION_ZONES, ("✓ " if mission_zones_active else "") + UiText.t("UI_HUD_MISSION_ZONES", "Mission scoring zones"), true, "Show table quarters, 6-inch center circle, 3-inch center, and 6-inch edge bands.")
	_add_tool(Tool.CHAT, UiText.t("UI_HUD_CHAT", "Match chat"), true, "Open the match chat log and board ping controls.")
	_add_tool(Tool.BOARD_PING, ("✓ " if ping_mode_active else "") + UiText.t("UI_HUD_PING", "Board ping"), not spectator_mode, "Click the 3D board to place a temporary ping for players.")
	_add_tool(Tool.YIELD_P1, UiText.t("UI_YIELD_TOOL_P1", "Player 1 auto-pass: %s", [yield_p1_label]), not spectator_mode, "Cycle Player 1 auto-pass for 0 CP optional reactions (Off → Phase → Round).")
	_add_tool(Tool.YIELD_P2, UiText.t("UI_YIELD_TOOL_P2", "Player 2 auto-pass: %s", [yield_p2_label]), not spectator_mode, "Cycle Player 2 auto-pass for 0 CP optional reactions (Off → Phase → Round).")
	_add_tool(Tool.GUIDE, UiText.t("UI_HUD_GUIDE", "Guide"), true, "Open the field guide and full explanations.")
	_add_tool(Tool.HISTORY, UiText.t("UI_HUD_LOG", "Log"), true, "Open the battle log.")
	_add_tool(Tool.DIAGNOSTICS, UiText.t("UI_HUD_DIAGNOSTICS_WARNING", "Diagnostics · Model warning") if asset_badge.visible else UiText.t("UI_HUD_DIAGNOSTICS", "Diagnostics"))
	if not guide_progress.is_empty():
		_add_tool(Tool.GUIDE_PROGRESS, guide_progress, false, "Guided sample progress. The decision banner shows the current action.")


func _add_tool(id: Tool, caption: String, enabled: bool = true, hint: String = "") -> void:
	var popup := tools_button.get_popup()
	popup.add_item(caption, id)
	var index := popup.item_count - 1
	popup.set_item_disabled(index, not enabled)
	if not hint.is_empty():
		popup.set_item_tooltip(index, hint)
	var icon_key := str(TOOL_ICONS.get(id, ""))
	if not icon_key.is_empty():
		var icon := DataslateIcons.texture(icon_key)
		if icon != null:
			popup.set_item_icon(index, icon)


func _activate_tool(id: int) -> void:
	match id:
		Tool.OVERVIEW: overview_requested.emit()
		Tool.FOCUS:
			if focus_available: focus_requested.emit()
		Tool.ACTIVE_ACTION:
			if active_action_available: active_action_requested.emit()
		Tool.PLAYER_1_SIDE: side_requested.emit(1)
		Tool.PLAYER_2_SIDE: side_requested.emit(2)
		Tool.DATASHEET:
			if focus_available: datasheet_requested.emit()
		Tool.ARMY:
			if not army_open: army_requested.emit()
		Tool.MISSION:
			if mission_available: mission_requested.emit()
		Tool.TAPE_MEASURE:
			tape_active = not tape_active
			tape_toggled.emit()
			_sync_quick_buttons()
		Tool.SCREENING_RINGS:
			screening_rings_active = not screening_rings_active
			screening_rings_toggled.emit()
			_sync_quick_buttons()
		Tool.THREAT_RINGS:
			threat_rings_active = not threat_rings_active
			threat_rings_toggled.emit()
			_sync_quick_buttons()
		Tool.LOS_CHECKER:
			los_checker_active = not los_checker_active
			los_checker_toggled.emit()
			_sync_quick_buttons()
		Tool.MISSION_ZONES:
			mission_zones_active = not mission_zones_active
			mission_zones_toggled.emit()
			_sync_quick_buttons()
		Tool.CHAT: chat_requested.emit()
		Tool.BOARD_PING:
			if not spectator_mode: ping_mode_toggled.emit()
		Tool.YIELD_P1:
			if not spectator_mode: seat_yield_mode_cycled.emit(1)
		Tool.YIELD_P2:
			if not spectator_mode: seat_yield_mode_cycled.emit(2)
		Tool.GUIDE: help_requested.emit()
		Tool.HISTORY: history_requested.emit()
		Tool.DIAGNOSTICS: diagnostics_requested.emit()


func _fit_hud() -> void:
	if objective_label == null:
		return
	var compact := get_viewport_rect().size.x < 1280.0
	objective_label.add_theme_font_size_override(&"font_size", 12 if compact else 13)
	for index in STEP_ORDER.size():
		var chip: Label = step_labels[STEP_ORDER[index]]
		chip.add_theme_font_size_override(&"font_size", 12 if compact else 13)
	_format_step_captions(compact)
	round_label.add_theme_font_size_override(&"font_size", 14 if compact else 15)
	for button: Control in [command_panel_button, tools_button, menu_button]:
		button.custom_minimum_size.x = 0
	var utility_button_width := maxf(command_panel_button.get_combined_minimum_size().x, maxf(tools_button.get_combined_minimum_size().x, menu_button.get_combined_minimum_size().x))
	for button: Control in [command_panel_button, tools_button, menu_button]:
		button.custom_minimum_size.x = utility_button_width
	_format_score()
	_sync_yield_button()
	_sync_header_height()
	_position_decision_fallback()
	layout_changed.emit()
