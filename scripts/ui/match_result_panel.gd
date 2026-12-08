extends PanelContainer
const MatchResult = preload("res://scripts/match_result.gd")
const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiTheme = preload("res://scripts/ui/theme/ui_theme.gd")
const WorkspaceTheme = preload("res://scripts/ui/workspace_theme.gd")
const UiText = preload("res://scripts/ui/ui_text.gd")

signal rematch_requested
signal copy_requested
signal save_requested
signal export_replay_requested
signal armies_requested
signal menu_requested
signal folder_requested(path: String)

var title: Label
var scores: Label
var scenario: Label
var rematch_button: Button
var rematch_note: Label
var details: Label
var notice: Label
var folder_button: Button
var armies_button: Button
var export_replay_button: Button
var copy_button: Button
var save_button: Button
var menu_button: Button
var details_toggle: CheckButton
var _last_record: Dictionary = {}
var result_path := ""

func _ready() -> void:
	theme = UiTheme.build()
	add_theme_stylebox_override("panel", UiTheme.make_box(UiTokens.SURFACE_MODAL, UiTokens.border_emphasis(), UiTokens.RADIUS_LG, 1, 16.0, 14.0, 14))
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	add_child(column)
	title = _label(column, 28)
	UiTheme.apply_display_font(title, 28, true)
	title.add_theme_color_override("font_color", UiTokens.GOLD_BRIGHT)
	scores = _label(column, 22)
	UiTheme.apply_display_font(scores, 22, true)
	scenario = _label(column, 14)
	UiTheme.apply_text_style(scenario, UiTokens.TEXT_CAPTION, "regular", UiTokens.INK_SECONDARY)
	rematch_button = _button(column, UiText.t("UI_RESULT_REMATCH", "Rematch · same armies"), func(): rematch_requested.emit(), "rematch", true)
	rematch_button.custom_minimum_size.y = 44
	rematch_button.tooltip_text = "Uses the admitted starting armies and match options. Mission setup, army declarations and deployment start again; in-match choices are not copied."
	rematch_note = _label(column, 14)
	var actions := GridContainer.new()
	actions.columns = 2
	actions.add_theme_constant_override("h_separation", 6)
	actions.add_theme_constant_override("v_separation", 6)
	column.add_child(actions)
	copy_button = _button(actions, UiText.t("UI_RESULT_COPY", "Copy result"), func(): copy_requested.emit(), "copy")
	save_button = _button(actions, UiText.t("UI_RESULT_SAVE", "Save result"), func(): save_requested.emit(), "save")
	export_replay_button = _button(actions, UiText.t("UI_RESULT_EXPORT_REPLAY", "Export replay"), func(): export_replay_requested.emit(), "history")
	armies_button = _button(actions, UiText.t("UI_RESULT_REVIEW_ARMIES", "Review armies"), func(): armies_requested.emit(), "armies")
	armies_button.visible = false
	menu_button = _button(actions, UiText.t("UI_RESULT_MAIN_MENU", "Main menu"), func(): menu_requested.emit(), "menu")
	details_toggle = CheckButton.new()
	details_toggle.text = UiText.t("UI_RESULT_DETAILS", "Result details")
	column.add_child(details_toggle)
	details = _label(column, 13)
	details.visible = false
	details_toggle.toggled.connect(func(expanded: bool): details.visible = expanded)
	notice = _label(column, 14)
	notice.visible = false
	folder_button = _button(column, UiText.t("UI_RESULT_OPEN_FOLDER", "Open result folder"), func(): folder_requested.emit(result_path), "folder")
	folder_button.visible = false

func _label(parent: Node, font_size: int) -> Label:
	var label := Label.new()
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.max_lines_visible = -1
	label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	label.custom_minimum_size.x = 100
	label.add_theme_font_size_override("font_size", font_size)
	parent.add_child(label)
	return label

func _button(parent: Node, text: String, callback: Callable, icon_key: String = "", make_primary: bool = false) -> Button:
	var button := Button.new()
	button.text = text
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.clip_text = false
	button.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	button.custom_minimum_size.y = 36
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(callback)
	WorkspaceTheme.decorate_button(button, icon_key, make_primary)
	parent.add_child(button)
	return button

func show_result(record: Dictionary, can_rematch: bool, reason: String) -> void:
	_last_record = record.duplicate(true)
	var winner := int(record.get("winner", -1))
	var win_pal := UiTokens.player_theme(winner if winner in [1, 2] else 0)
	var accent: Color = UiTokens.GOLD_BRIGHT if winner == -1 else win_pal.primary
	add_theme_stylebox_override(&"panel", UiTheme.make_accent_bar_box(UiTokens.SURFACE_MODAL, accent, "top", 4, UiTokens.border_emphasis(), UiTokens.RADIUS_LG, 16.0, 14.0))
	title.add_theme_color_override(&"font_color", UiTokens.GOLD_BRIGHT if winner == -1 else win_pal.bright)
	title.text = UiText.t("UI_RESULT_DRAW", "DRAW") if winner == -1 else UiText.t("UI_RESULT_PLAYER_WINS", "PLAYER %d WINS", [winner])
	scores.visible = not record.scores.is_empty()
	if scores.visible: scores.text = "P1  %d VP   ·   P2  %d VP" % [record.scores.P1, record.scores.P2]
	scenario.text = "%s · Round %d" % [record.scenario, record.round]
	rematch_button.disabled = not can_rematch
	rematch_button.text = UiText.t("UI_RESULT_RESTART_LAB", "Restart this lab") if record.scenario == "Synthetic rules lab" else UiText.t("UI_RESULT_REMATCH", "Rematch · same armies")
	rematch_note.text = reason
	rematch_note.visible = not reason.is_empty()
	details.text = MatchResult.details_text(record)

func apply_localization() -> void:
	if copy_button != null: copy_button.text = UiText.t("UI_RESULT_COPY", "Copy result")
	if save_button != null: save_button.text = UiText.t("UI_RESULT_SAVE", "Save result")
	if export_replay_button != null: export_replay_button.text = UiText.t("UI_RESULT_EXPORT_REPLAY", "Export replay")
	if armies_button != null: armies_button.text = UiText.t("UI_RESULT_REVIEW_ARMIES", "Review armies")
	if menu_button != null: menu_button.text = UiText.t("UI_RESULT_MAIN_MENU", "Main menu")
	if details_toggle != null: details_toggle.text = UiText.t("UI_RESULT_DETAILS", "Result details")
	if folder_button != null: folder_button.text = UiText.t("UI_RESULT_OPEN_FOLDER", "Open result folder")
	if not _last_record.is_empty():
		title.text = UiText.t("UI_RESULT_DRAW", "DRAW") if _last_record.winner == -1 else UiText.t("UI_RESULT_PLAYER_WINS", "PLAYER %d WINS", [_last_record.winner])
		rematch_button.text = UiText.t("UI_RESULT_RESTART_LAB", "Restart this lab") if _last_record.scenario == "Synthetic rules lab" else UiText.t("UI_RESULT_REMATCH", "Rematch · same armies")
	elif rematch_button != null:
		rematch_button.text = UiText.t("UI_RESULT_REMATCH", "Rematch · same armies")

func show_notice(message: String) -> void:
	notice.text = message
	notice.visible = not message.is_empty()

func show_saved(path: String) -> void:
	result_path = path
	folder_button.visible = not path.is_empty()
	folder_button.tooltip_text = path

func set_workshop_available(available: bool) -> void:
	if armies_button != null: armies_button.visible = available

func set_replay_export_available(available: bool) -> void:
	if export_replay_button != null: export_replay_button.visible = available
