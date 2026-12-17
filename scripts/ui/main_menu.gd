extends Control
## Imperial Dataslate title and in-match menu shell. Presentation only.

signal start_guided_requested
signal training_sides_changed(swapped: bool)
signal resume_requested
signal new_match_requested
signal exit_match_requested
signal exit_application_requested
signal section_requested(tab_index: int)
signal help_requested
signal settings_requested
signal saved_results_requested
signal history_requested
signal save_requested
signal recovery_browse_requested
signal recovery_dismiss_requested
signal battlefield_editor_requested
signal classic_battles_requested

const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiTheme = preload("res://scripts/ui/theme/ui_theme.gd")
const ScopeBadge = preload("res://scripts/ui/components/scope_badge.gd")
const MenuTheme = preload("res://scripts/ui/menu_theme.gd")
const UiText = preload("res://scripts/ui/ui_text.gd")
const ICON_DIR := "res://assets/ui/icons/dataslate/"

var resume_button: Button
var resume_action_available := false
var _resume_icon_gold: Texture2D
var _resume_icon_on_gold: Texture2D
var _guided_icon_gold: Texture2D
var _guided_icon_on_gold: Texture2D
var resume_note: Label
var recovery_actions: VBoxContainer
var recovery_note: Label
var recovery_browse: Button
var status_label: Label
var preparation_progress_label: Label
var preparation_progress_bar: ProgressBar
var preparation_continue_button: Button
var preparation_continue_pending := false
var guided_button: Button
var compact_actions: VBoxContainer
var compact_resume_button: Button
var compact_guided_button: Button
var compact_new_match_button: Button
var compact_settings_button: Button
var classic_battles_button: Button
var compact_classic_battles_button: Button
var training_swap_choice: CheckBox
var training_summary: Label
var training_teaser: Label
var training_details: VBoxContainer
var training_details_button: Button
var new_match_button: Button
var army_builder_button: Button
var title_settings_button: Button
var title_identity: Control
var title_sections: Control
var match_section: VBoxContainer
var match_status: Label
var menu_frame: PanelContainer
var menu_body: HBoxContainer
var main_content: MarginContainer
var left_panel: PanelContainer
var left_margin: MarginContainer
var left_vbox: VBoxContainer
var right_margin: MarginContainer
var title_label: Label
var subtitle_label: Label
var hint_label: Label
var actions_heading: Label
var match_title: Label
var nav_heading: Label
var footer_label: Label
var exit_application_button: Button
var history_button: Button
var settings_button: Button
var save_button: Button
var exit_match_button: Button
var recovery_dismiss_button: Button
var toolbar_section_buttons: Dictionary = {}
var results_button: Button
var guide_button: Button
var battlefields_button: Button
var _in_match_mode := false
var _last_resume_live := false
var _last_save_count := 1
var _last_resume_explanation := ""
var first_run_model_setup: Control
var bottom_bar: PanelContainer
var left_stack: VBoxContainer
var right_actions: VBoxContainer
var right_card: PanelContainer
var board_showcase_spacer: Control
var pause_dim: ColorRect
var title_scrim: TextureRect
var scope_badge: ScopeBadge
var edition_label: Label

func _emit_classic_battles_requested() -> void:
	classic_battles_requested.emit()

func _ready() -> void:
	theme = UiTheme.build()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()
	get_viewport().size_changed.connect(_apply_responsive_layout)
	call_deferred("_apply_responsive_layout")

func _build() -> void:
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.34, 0.56, 1.0])
	grad.colors = PackedColorArray([
		Color(0.032, 0.047, 0.075, 0.94),
		Color(0.032, 0.047, 0.075, 0.62),
		Color(0.032, 0.047, 0.075, 0.12),
		Color(0.032, 0.047, 0.075, 0.0),
	])
	var grad_tex := GradientTexture2D.new()
	grad_tex.gradient = grad
	grad_tex.fill_from = Vector2(0.0, 0.5)
	grad_tex.fill_to = Vector2(1.0, 0.5)
	grad_tex.width = 256
	grad_tex.height = 4
	title_scrim = TextureRect.new()
	title_scrim.name = "Background"
	title_scrim.texture = grad_tex
	title_scrim.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	title_scrim.stretch_mode = TextureRect.STRETCH_SCALE
	title_scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	title_scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(title_scrim)

	pause_dim = ColorRect.new()
	pause_dim.name = "PauseDim"
	pause_dim.color = Color(0.025, 0.035, 0.055, 0.76)
	pause_dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	pause_dim.visible = false
	add_child(pause_dim)

	main_content = MarginContainer.new()
	main_content.name = "MainContent"
	main_content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	main_content.offset_bottom = -78.0
	for side in ["left", "right", "top", "bottom"]:
		main_content.add_theme_constant_override("margin_" + side, 36)
	main_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(main_content)
	_resume_icon_gold = _load_icon("saved_matches.svg")
	_resume_icon_on_gold = _load_icon("saved_matches_on_gold.svg")
	_guided_icon_gold = _load_icon("start_training.svg")
	_guided_icon_on_gold = _load_icon("start_training_on_gold.svg")
	var main_hbox := HBoxContainer.new()
	main_hbox.name = "MainHBox"
	menu_body = main_hbox
	main_hbox.add_theme_constant_override("separation", 24)
	main_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_content.add_child(main_hbox)
	left_stack = VBoxContainer.new()
	left_stack.name = "LeftCommandColumn"
	left_stack.add_theme_constant_override("separation", 12)
	left_stack.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	left_stack.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	main_hbox.add_child(left_stack)
	_build_left_panel(left_stack)
	_build_right_actions(left_stack)
	board_showcase_spacer = Control.new()
	board_showcase_spacer.name = "BoardShowcaseWindow"
	board_showcase_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board_showcase_spacer.size_flags_stretch_ratio = 1.0
	board_showcase_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	main_hbox.add_child(board_showcase_spacer)
	_build_bottom_bar()

func _build_left_panel(parent: BoxContainer) -> void:
	left_panel = PanelContainer.new()
	left_panel.name = "LeftPanel"
	menu_frame = left_panel
	left_panel.custom_minimum_size = Vector2(390, 0)
	left_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_panel.add_theme_stylebox_override(&"panel", UiTheme.make_box(UiTokens.SURFACE_BASE, UiTokens.border_default(), UiTokens.RADIUS_LG, 1, 18.0, 14.0, 14))
	parent.add_child(left_panel)
	left_margin = MarginContainer.new()
	left_margin.name = "LeftMargin"
	for side in ["left", "right", "top", "bottom"]:
		left_margin.add_theme_constant_override("margin_" + side, 2)
	left_panel.add_child(left_margin)
	left_vbox = VBoxContainer.new()
	left_vbox.name = "LeftVBox"
	title_identity = left_vbox
	left_vbox.add_theme_constant_override("separation", 8)
	left_vbox.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	left_margin.add_child(left_vbox)
	var badge_row := HBoxContainer.new()
	badge_row.add_theme_constant_override("separation", 8)
	left_vbox.add_child(badge_row)
	scope_badge = ScopeBadge.new("11TH EDITION", "gold", "Wahapedia 11e deterministic core & army catalog")
	badge_row.add_child(scope_badge)
	edition_label = Label.new()
	edition_label.name = "EditionLabel"
	edition_label.text = UiText.t("UI_MENU_EDITION", "COMMAND BRIEFING  /  11TH EDITION")
	UiTheme.apply_text_style(edition_label, UiTokens.TEXT_CAPTION, "semibold", UiTokens.INK_SECONDARY)
	badge_row.add_child(edition_label)
	title_label = Label.new()
	title_label.name = "TitleLabel"
	title_label.text = "OPEN TABLETOP"
	UiTheme.apply_display_font(title_label, 42, true)
	title_label.add_theme_color_override(&"font_color", UiTokens.INK_PRIMARY)
	title_label.add_theme_constant_override(&"line_spacing", -4)
	left_vbox.add_child(title_label)
	var divider := ColorRect.new()
	divider.name = "Divider"
	divider.color = UiTokens.GOLD
	divider.custom_minimum_size = Vector2(96, 2)
	divider.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	left_vbox.add_child(divider)
	subtitle_label = Label.new()
	subtitle_label.name = "TaglineLabel"
	subtitle_label.text = UiText.t("UI_MENU_TAGLINE", "A GRIM DARK IMPERIAL TABLETOP EXPERIENCE")
	UiTheme.apply_text_style(subtitle_label, UiTokens.TEXT_CAPTION, "semibold", UiTokens.INK_SECONDARY)
	subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	left_vbox.add_child(subtitle_label)
	hint_label = Label.new()
	hint_label.name = "FlavorLabel"
	hint_label.text = UiText.t("UI_MENU_FLAVOR", "Command armies across a living battlefield.\nBuild your forces, then decide every action.\nOnly victory endures.")
	hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UiTheme.apply_text_style(hint_label, UiTokens.TEXT_CAPTION, "regular", UiTokens.INK_SECONDARY)
	hint_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	left_vbox.add_child(hint_label)
	status_label = Label.new()
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UiTheme.apply_text_style(status_label, UiTokens.TEXT_CAPTION, "medium", UiTokens.GOLD_BRIGHT)
	status_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	left_vbox.add_child(status_label)
	preparation_progress_label = Label.new()
	UiTheme.apply_text_style(preparation_progress_label, UiTokens.TEXT_CAPTION, "regular", UiTokens.INK_SECONDARY)
	preparation_progress_label.visible = false
	left_vbox.add_child(preparation_progress_label)
	preparation_progress_bar = ProgressBar.new()
	preparation_progress_bar.min_value = 0.0
	preparation_progress_bar.max_value = 1.0
	preparation_progress_bar.show_percentage = false
	preparation_progress_bar.custom_minimum_size.y = 10
	preparation_progress_bar.add_theme_stylebox_override("background", _progress_style(UiTokens.SURFACE_WELL))
	preparation_progress_bar.add_theme_stylebox_override("fill", _progress_style(UiTokens.GOLD))
	preparation_progress_bar.visible = false
	left_vbox.add_child(preparation_progress_bar)
	preparation_continue_button = _action_button(left_vbox, UiText.t("UI_MENU_START_AVAILABLE", "Start with available models"), "Continue with the available unit defaults.", false, false, _guided_icon_gold)
	preparation_continue_button.name = "PreparationContinueButton"
	preparation_continue_button.visible = false
	preparation_continue_button.pressed.connect(func(): start_guided_requested.emit())
	compact_actions = VBoxContainer.new()
	compact_actions.name = "CompactActions"
	compact_actions.add_theme_constant_override("separation", 8)
	compact_actions.visible = false
	left_vbox.add_child(compact_actions)
	compact_resume_button = _action_button(compact_actions, UiText.t("UI_MENU_SAVED_MATCHES", "Saved matches"), "Resume or inspect a local saved match.", false, true, _resume_icon_gold)
	compact_resume_button.name = "CompactSavedMatchesButton"
	compact_resume_button.pressed.connect(func(): resume_requested.emit())
	compact_guided_button = _action_button(compact_actions, UiText.t("UI_MENU_START_TRAINING", "Start tactical training"), "Fire and Manoeuvre vs Close Assault. Select this to continue with available model visuals.", false, true, _guided_icon_gold)
	compact_guided_button.name = "CompactStartTrainingButton"
	compact_guided_button.pressed.connect(func(): start_guided_requested.emit())
	compact_classic_battles_button = _action_button(compact_actions, UiText.t("UI_MENU_CLASSIC_BATTLES", "Classic battles & starters"), "Curated starter skirmishes and classic incursion battles across all 23 factions.", false, true, _load_icon("dice.svg"))
	compact_classic_battles_button.name = "CompactClassicBattlesButton"
	compact_classic_battles_button.pressed.connect(Callable(self, "_emit_classic_battles_requested"))
	compact_new_match_button = _action_button(compact_actions, UiText.t("UI_MENU_NEW_MATCH", "New match"), "Choose a local exercise, saved armies or LAN setup.", false, true, _load_icon("new_match.svg"))
	compact_new_match_button.name = "CompactNewMatchButton"
	compact_new_match_button.pressed.connect(func(): new_match_requested.emit())
	compact_settings_button = _action_button(compact_actions, UiText.t("UI_MENU_SETTINGS", "Settings"), "Adjust local display and presentation options before starting.", false, true, _load_icon("settings.svg"))
	compact_settings_button.name = "CompactSettingsButton"
	compact_settings_button.pressed.connect(func(): settings_requested.emit())
	match_status = Label.new()
	match_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UiTheme.apply_text_style(match_status, UiTokens.TEXT_CAPTION, "medium", UiTokens.INK_SECONDARY)
	match_status.visible = false
	left_vbox.add_child(match_status)
	footer_label = Label.new()
	footer_label.text = "Saved games & models stay local · Icons by Lorc (game-icons.net, CC BY 3.0) · Barlow Font (OFL)."
	footer_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UiTheme.apply_text_style(footer_label, UiTokens.TEXT_MICRO, "regular", UiTokens.INK_MUTED)
	left_vbox.add_child(footer_label)

func _build_right_actions(parent: BoxContainer) -> void:
	right_margin = MarginContainer.new()
	right_margin.name = "RightMargin"
	right_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_margin.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for side in ["left", "right", "top", "bottom"]:
		right_margin.add_theme_constant_override("margin_" + side, 0)
	parent.add_child(right_margin)
	right_card = PanelContainer.new()
	right_card.name = "RightActionsCard"
	right_card.custom_minimum_size = Vector2(390, 0)
	right_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_card.add_theme_stylebox_override(&"panel", UiTheme.make_box(UiTokens.SURFACE_MODAL, UiTokens.border_emphasis(), UiTokens.RADIUS_LG, 1, 18.0, 14.0, 14))
	right_margin.add_child(right_card)
	var right_vbox := VBoxContainer.new()
	right_vbox.name = "RightVBox"
	right_actions = right_vbox
	right_vbox.add_theme_constant_override("separation", 8)
	right_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	right_card.add_child(right_vbox)
	actions_heading = Label.new()
	actions_heading.text = UiText.t("UI_MENU_ENTER_BATTLEFIELD", "ENTER THE BATTLEFIELD")
	actions_heading.add_theme_font_size_override("font_size", 18)
	actions_heading.add_theme_color_override("font_color", MenuTheme.GOLD_HIGHLIGHT)
	actions_heading.add_theme_constant_override("letter_spacing", 2)
	right_vbox.add_child(actions_heading)
	var heading_rule := ColorRect.new()
	heading_rule.color = MenuTheme.GOLD.darkened(0.25)
	heading_rule.custom_minimum_size = Vector2(0, 1)
	heading_rule.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_vbox.add_child(heading_rule)
	resume_button = _action_button(right_vbox, UiText.t("UI_MENU_SAVED_MATCHES_COUNT", "Saved matches (%d)", [0]), "Resume or inspect a local saved match.", true, false, _resume_icon_on_gold)
	resume_button.name = "SavedMatchesButton"
	resume_button.pressed.connect(func(): resume_requested.emit())
	resume_note = Label.new()
	resume_note.text = UiText.t("UI_MENU_NO_SAVED_MATCH", "No compatible saved match found.")
	resume_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	resume_note.add_theme_color_override("font_color", MenuTheme.TEXT_SECONDARY)
	right_vbox.add_child(resume_note)
	recovery_actions = VBoxContainer.new()
	recovery_actions.visible = false
	recovery_actions.add_theme_constant_override("separation", 8)
	right_vbox.add_child(recovery_actions)
	recovery_note = Label.new()
	recovery_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	recovery_note.add_theme_color_override("font_color", MenuTheme.GOLD)
	recovery_actions.add_child(recovery_note)
	recovery_browse = _action_button(recovery_actions, UiText.t("UI_MENU_BROWSE_SAVED", "Browse saved matches"), "Open the saved-match slots.", false, true)
	recovery_browse.pressed.connect(func(): recovery_browse_requested.emit())
	recovery_dismiss_button = _action_button(recovery_actions, UiText.t("UI_MENU_DISMISS_RECOVERY", "Dismiss recovery notice"), "Keep the checkpoint in its saved-match slot.", false, true)
	recovery_dismiss_button.pressed.connect(func(): recovery_dismiss_requested.emit())
	guided_button = _action_button(right_vbox, UiText.t("UI_MENU_START_TRAINING", "Start tactical training"), "Fire and Manoeuvre vs Close Assault. Gladius abilities and stratagems; free play with tips.", false, false, _guided_icon_gold)
	guided_button.name = "StartTrainingButton"
	guided_button.pressed.connect(func(): start_guided_requested.emit())
	# Training details button and teaser omitted; keep only the side-swap directly under Start training.
	training_details_button = null
	training_teaser = null
	training_details = VBoxContainer.new()
	training_details.name = "TrainingSummary"
	training_details.add_theme_constant_override("separation", 0)
	right_vbox.add_child(training_details)
	var training_indent := MarginContainer.new()
	training_indent.add_theme_constant_override("margin_left", 8)
	training_indent.add_theme_constant_override("margin_right", 4)
	training_indent.add_theme_constant_override("margin_bottom", 0)
	training_details.add_child(training_indent)
	var training_column := VBoxContainer.new()
	training_column.add_theme_constant_override("separation", 0)
	training_indent.add_child(training_column)
	training_summary = Label.new()
	training_summary.visible = false
	training_summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	training_summary.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	training_column.add_child(training_summary)
	training_swap_choice = CheckBox.new()
	training_swap_choice.text = UiText.t("UI_MENU_SWAP_SIDES", "Swap training sides")
	training_swap_choice.tooltip_text = "Player 1 commands Close Assault instead of Fire and Manoeuvre."
	training_swap_choice.focus_mode = Control.FOCUS_ALL
	training_swap_choice.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	training_swap_choice.custom_minimum_size = Vector2(0, 28)
	training_swap_choice.add_theme_font_size_override("font_size", 13)
	MenuTheme.apply_subtle_check(training_swap_choice)
	training_column.add_child(training_swap_choice)
	training_swap_choice.toggled.connect(func(swapped: bool): training_sides_changed.emit(swapped))
	classic_battles_button = _action_button(right_vbox, UiText.t("UI_MENU_CLASSIC_BATTLES", "Classic battles & starters"), "Curated starter skirmishes and classic incursion battles across all 23 factions. Launch solo vs AI, hot-seat, or load into match setup.", false, false, _load_icon("dice.svg"))
	classic_battles_button.name = "ClassicBattlesButton"
	classic_battles_button.pressed.connect(Callable(self, "_emit_classic_battles_requested"))
	new_match_button = _action_button(right_vbox, UiText.t("UI_MENU_NEW_MATCH", "New match"), "Choose a local exercise, saved armies or LAN setup.", false, false, _load_icon("new_match.svg"))
	new_match_button.name = "NewMatchButton"
	new_match_button.pressed.connect(func(): new_match_requested.emit())
	# Army Builder stays on the bottom Armies / Miniatures toolbar, not in the primary stack.
	army_builder_button = null
	title_settings_button = _action_button(right_vbox, UiText.t("UI_MENU_SETTINGS", "Settings"), "Adjust local display and presentation options before starting.", false, false, _load_icon("settings.svg"))
	title_settings_button.name = "SettingsButton"
	title_settings_button.pressed.connect(func(): settings_requested.emit())
	match_section = VBoxContainer.new()
	match_section.add_theme_constant_override("separation", 10)
	match_section.visible = false
	right_vbox.add_child(match_section)
	match_title = Label.new()
	match_title.text = UiText.t("UI_MENU_MATCH_TITLE", "MATCH MENU")
	match_title.add_theme_font_size_override("font_size", 14)
	match_title.add_theme_color_override("font_color", MenuTheme.GOLD)
	match_section.add_child(match_title)
	history_button = _action_button(match_section, UiText.t("UI_MENU_BATTLE_LOG", "Battle log"), "Review match events and recorded D6 rolls.", false, false, _load_icon("history.svg"))
	history_button.pressed.connect(func(): history_requested.emit())
	settings_button = _action_button(match_section, UiText.t("UI_MENU_SETTINGS", "Settings"), "Adjust local display and presentation options.", false, false, _load_icon("settings.svg"))
	settings_button.pressed.connect(func(): settings_requested.emit())
	save_button = _action_button(match_section, UiText.t("UI_MENU_SAVE_TO_SLOT", "Save match to slot"), "Choose one of five local slots for this match.", false, false, _load_icon("save.svg"))
	save_button.pressed.connect(func(): save_requested.emit())
	exit_match_button = _action_button(match_section, UiText.t("UI_MENU_EXIT_MATCH", "Exit match to title screen"), "End this match session and return to the title screen.", false, false, _load_icon("exit.svg"))
	exit_match_button.pressed.connect(func(): exit_match_requested.emit())

func _build_bottom_bar() -> void:
	bottom_bar = PanelContainer.new()
	bottom_bar.name = "BottomBar"
	bottom_bar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bottom_bar.offset_top = -68.0
	bottom_bar.offset_bottom = 0.0
	bottom_bar.add_theme_stylebox_override(&"panel", UiTheme.make_box(UiTokens.SURFACE_BAR, UiTokens.border_default(), 0, 1, 18.0, 10.0))
	add_child(bottom_bar)
	var bottom_margin := MarginContainer.new()
	bottom_margin.name = "BottomMargin"
	for side in ["left", "right"]:
		bottom_margin.add_theme_constant_override("margin_" + side, 18)
	bottom_margin.add_theme_constant_override("margin_top", 2)
	bottom_margin.add_theme_constant_override("margin_bottom", 2)
	bottom_bar.add_child(bottom_margin)
	var bottom_hbox := HBoxContainer.new()
	bottom_hbox.name = "BottomHBox"
	title_sections = bottom_hbox
	nav_heading = null
	bottom_hbox.add_theme_constant_override("separation", 10)
	bottom_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom_margin.add_child(bottom_hbox)
	for entry: Dictionary in [
		{"key": "UI_MENU_ARMIES", "label": "Armies", "tab": 3, "icon": "armies.svg"},
		{"key": "UI_MENU_MINIATURES", "label": "Miniatures", "tab": 2, "icon": "miniatures.svg"},
		{"key": "UI_MENU_TRAINING_TOOLS", "label": "Training Tools", "tab": 5, "icon": "training_tools.svg"}
	]:
		var button := _toolbar_button(bottom_hbox, UiText.t(str(entry.key), str(entry.label)), "Open " + str(entry.label) + ".", false, _load_icon(str(entry.icon)))
		var tab_index := int(entry.tab)
		button.pressed.connect(func(): section_requested.emit(tab_index))
		toolbar_section_buttons[str(entry.key)] = {"button": button, "fallback": str(entry.label)}
	results_button = _toolbar_button(bottom_hbox, UiText.t("UI_MENU_RESULTS", "Results"), "Review match-result summaries saved on this computer.", false, _load_icon("results.svg"))
	results_button.pressed.connect(func(): saved_results_requested.emit())
	battlefields_button = _toolbar_button(bottom_hbox, UiText.t("UI_MENU_BATTLEFIELDS", "Battlefields"), "Author, validate, and export custom 11e battlefields (.otmap).", false, _load_icon("tools.svg"))
	battlefields_button.name = "BattlefieldsButton"
	battlefields_button.pressed.connect(func(): battlefield_editor_requested.emit())
	guide_button = _toolbar_button(bottom_hbox, UiText.t("UI_MENU_GUIDE", "Guide"), "Read controls and match flow before starting.", false, _load_icon("guide.svg"))
	guide_button.pressed.connect(func(): help_requested.emit())
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom_hbox.add_child(spacer)
	exit_application_button = _toolbar_button(bottom_hbox, UiText.t("UI_MENU_EXIT", "Exit"), "Close Open Tabletop.", true, _load_icon("exit.svg"))
	exit_application_button.name = "ExitButton"
	exit_application_button.pressed.connect(func(): exit_application_requested.emit())

func refresh_training_presentation() -> void:
	var full := training_summary.text if training_summary != null else ""
	if guided_button != null and not full.is_empty():
		guided_button.tooltip_text = full
	if training_swap_choice != null and not full.is_empty():
		training_swap_choice.tooltip_text = "Player 1 commands Close Assault instead of Fire and Manoeuvre.\n\n%s" % full

func set_resume_state(available: bool, explanation: String = "", live_match: bool = false, save_count: int = 1) -> void:
	_last_resume_live = live_match
	_last_save_count = save_count
	_last_resume_explanation = explanation
	resume_action_available = available
	resume_button.visible = available
	var backup_recovery := available and explanation.contains("previous backup")
	resume_note.visible = not available or backup_recovery
	resume_note.add_theme_color_override("font_color", Color("e5a394") if backup_recovery else MenuTheme.TEXT_SECONDARY)
	if live_match:
		resume_button.text = UiText.t("UI_MENU_RETURN_MATCH", "Return to current match")
	elif save_count > 1:
		resume_button.text = UiText.t("UI_MENU_SAVED_MATCHES_COUNT", "Saved matches (%d)", [save_count])
	else:
		resume_button.text = UiText.t("UI_MENU_CONTINUE_SAVED", "Continue saved match")
	resume_button.tooltip_text = explanation if not explanation.is_empty() else "Resume or inspect a local saved match."
	resume_note.text = _resume_note_text(explanation)
	resume_note.tooltip_text = explanation if not explanation.is_empty() else UiText.t("UI_MENU_NO_SAVED_MATCH", "No compatible saved match found.")
	_sync_compact_actions()
	_apply_responsive_layout()
	focus_primary_action()

func focus_primary_action() -> void:
	if not visible or not is_inside_tree():
		return
	var target: Control = null
	if preparation_continue_button != null and preparation_continue_button.is_visible_in_tree():
		target = preparation_continue_button
	elif preparation_continue_pending and compact_guided_button != null and compact_guided_button.is_visible_in_tree():
		target = compact_guided_button
	elif compact_resume_button != null and compact_resume_button.is_visible_in_tree():
		target = compact_resume_button
	elif compact_guided_button != null and compact_guided_button.is_visible_in_tree():
		target = compact_guided_button
	elif match_section != null and match_section.visible and resume_button != null and resume_button.is_visible_in_tree():
		target = resume_button
	elif resume_button != null and resume_button.is_visible_in_tree():
		target = resume_button
	elif guided_button != null and guided_button.is_visible_in_tree():
		target = guided_button
	elif new_match_button != null and new_match_button.is_visible_in_tree():
		target = new_match_button
	if target != null and target.is_inside_tree() and target.is_visible_in_tree():
		target.grab_focus()

func set_recovery_notice(message: String, browse_available: bool = false, diagnostic: String = "") -> void:
	recovery_note.text = message
	recovery_note.tooltip_text = diagnostic
	recovery_actions.visible = not message.is_empty() and not match_section.visible
	recovery_browse.visible = browse_available
	if recovery_actions.visible:
		resume_action_available = true
		resume_button.text = "Resume recovered match"
		resume_button.tooltip_text = message
		resume_note.visible = false
	_apply_responsive_layout()

func _resume_note_text(explanation: String) -> String:
	if explanation == "The saved match requires a different rules version or local data pack.":
		return "Previous save unavailable for this rules/data pack. Start a new match or tactical training."
	if explanation.contains("previous backup"):
		return "Primary save unreadable. Continue will use its previous backup."
	return explanation if not explanation.is_empty() else UiText.t("UI_MENU_NO_SAVED_MATCH", "No compatible saved match found.")

func show_status(message: String) -> void:
	clear_preparation_progress()
	status_label.text = message
	status_label.visible = not match_section.visible and not message.is_empty()
	if match_section.visible:
		match_status.text = message if not message.is_empty() else "The match stays active while this local menu is open."
		match_status.visible = true

func show_preparation_progress(message: String, ready: int, total: int, unit_ready: int, unit_total: int, variant_ready: int, variant_total: int, preparation_finished: bool = false) -> void:
	status_label.text = message
	status_label.visible = not match_section.visible and not message.is_empty()
	if match_section.visible:
		match_status.text = message
		match_status.visible = not message.is_empty()
	preparation_progress_label.text = "Checking selected model sources…" if total <= 0 else "%d/%d visual assets · unit types %d/%d · appearances %d/%d" % [clampi(ready, 0, total), total, clampi(unit_ready, 0, unit_total), unit_total, clampi(variant_ready, 0, variant_total), variant_total]
	preparation_progress_label.tooltip_text = "This counts local visual files for selected unit types and weapon appearances, not battlefield miniatures."
	preparation_progress_label.visible = not match_section.visible
	preparation_progress_bar.max_value = float(maxi(1, total))
	preparation_progress_bar.value = float(maxi(1, total)) if preparation_finished else clampf(float(ready), 0.0, float(maxi(1, total)))
	preparation_progress_bar.indeterminate = total <= 0
	preparation_progress_bar.visible = not match_section.visible

func clear_preparation_progress() -> void:
	if preparation_progress_label != null: preparation_progress_label.visible = false
	if preparation_progress_bar != null:
		preparation_progress_bar.visible = false
		preparation_progress_bar.indeterminate = false
	set_preparation_continue_action(false)

func set_preparation_continue_action(available: bool) -> void:
	preparation_continue_pending = available
	if is_inside_tree(): _apply_responsive_layout()

func _progress_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(5)
	style.content_margin_left = 0
	style.content_margin_right = 0
	style.content_margin_top = 0
	style.content_margin_bottom = 0
	return style

func show_first_run_model_setup(choose: Callable, skip: Callable) -> void:
	if first_run_model_setup != null and is_instance_valid(first_run_model_setup):
		first_run_model_setup.visible = true
		return
	var overlay := Control.new()
	first_run_model_setup = overlay
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 100
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(overlay)
	var shade := ColorRect.new()
	shade.color = UiTokens.BACKDROP_DIM
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(center)
	var frame := PanelContainer.new()
	frame.custom_minimum_size.x = minf(680.0, get_viewport_rect().size.x - 48.0)
	frame.add_theme_stylebox_override(&"panel", UiTheme.make_box(UiTokens.SURFACE_MODAL, UiTokens.border_emphasis(), UiTokens.RADIUS_LG, 1, 24.0, 22.0, 14))
	center.add_child(frame)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 14)
	frame.add_child(content)
	var eyebrow := Label.new()
	eyebrow.text = "LOCAL MINIATURES"
	UiTheme.apply_text_style(eyebrow, UiTokens.TEXT_CAPTION, "semibold", UiTokens.GOLD_BRIGHT)
	content.add_child(eyebrow)
	var heading := Label.new()
	heading.text = "Choose how miniatures render"
	UiTheme.apply_display_font(heading, 28, true)
	heading.add_theme_color_override(&"font_color", UiTokens.INK_PRIMARY)
	content.add_child(heading)
	var cards := HBoxContainer.new()
	cards.add_theme_constant_override("separation", 12)
	content.add_child(cards)
	for opt: Array in [
		["Custom 3D Miniatures", "Import ForceOrg.json to download & render detailed 3D unit sculpts locally (no rules change).", UiTokens.GOLD],
		["Built-In Tokens (Instant)", "Start playing immediately with clean 3D bases & silhouettes. Add ForceOrg.json any time later.", UiTokens.INFO],
	]:
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override(&"panel", UiTheme.make_accent_bar_box(UiTokens.SURFACE_RAISED, opt[2], "top", 3, UiTokens.border_default(), UiTokens.RADIUS_MD, 12.0, 10.0))
		cards.add_child(card)
		var cc := VBoxContainer.new()
		cc.add_theme_constant_override("separation", 4)
		card.add_child(cc)
		var ct := Label.new()
		ct.text = str(opt[0])
		UiTheme.apply_text_style(ct, UiTokens.TEXT_BODY, "semibold", UiTokens.INK_PRIMARY)
		cc.add_child(ct)
		var cb := Label.new()
		cb.text = str(opt[1])
		cb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		UiTheme.apply_text_style(cb, UiTokens.TEXT_CAPTION, "regular", UiTokens.INK_SECONDARY)
		cc.add_child(cb)
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 10)
	content.add_child(actions)
	var choose_button := _action_button(actions, "Choose ForceOrg.json", "Select and validate a local model catalog.", true)
	var skip_button := _action_button(actions, "Continue without models", "Keep using default miniatures.", false)
	choose_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	skip_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	choose_button.pressed.connect(choose)
	skip_button.pressed.connect(skip)
	choose_button.call_deferred("grab_focus")

func hide_first_run_model_setup() -> void:
	if first_run_model_setup != null and is_instance_valid(first_run_model_setup):
		first_run_model_setup.queue_free()
	first_run_model_setup = null

func set_in_match_mode(active: bool) -> void:
	_in_match_mode = active
	if pause_dim != null:
		pause_dim.visible = active
	if title_scrim != null:
		title_scrim.visible = not active
	if board_showcase_spacer != null:
		board_showcase_spacer.visible = not active
	match_section.visible = active
	match_status.visible = active
	status_label.visible = not active and not status_label.text.is_empty()
	if title_identity != null:
		title_identity.visible = true
	if title_sections != null:
		title_sections.visible = not active
	if bottom_bar != null:
		bottom_bar.visible = not active
	if footer_label != null:
		footer_label.visible = not active
	if guided_button != null:
		guided_button.visible = not active
	if training_swap_choice != null:
		training_swap_choice.visible = not active
	if training_summary != null:
		training_summary.visible = false
	if training_details != null:
		training_details.visible = not active
	if new_match_button != null:
		new_match_button.visible = not active
	if classic_battles_button != null:
		classic_battles_button.visible = not active
	if army_builder_button != null:
		army_builder_button.visible = not active
	if title_settings_button != null:
		title_settings_button.visible = not active
	if actions_heading != null:
		actions_heading.visible = not active
	if title_label != null:
		title_label.text = "MATCH MENU" if active else "OPEN TABLETOP"
		title_label.add_theme_font_size_override("font_size", 36 if active else 42)
	if subtitle_label != null:
		subtitle_label.text = "YOUR BATTLE STAYS IN PLAY" if active else UiText.t("UI_MENU_TAGLINE", "A GRIM DARK IMPERIAL TABLETOP EXPERIENCE")
	if hint_label != null:
		hint_label.text = "Return when ready. Review the battle log, save, or adjust local settings." if active else UiText.t("UI_MENU_FLAVOR", "Command armies across a living battlefield.\nBuild your forces, then decide every action.\nOnly victory endures.")
	if match_title != null:
		match_title.text = "LOCAL OPTIONS" if active else UiText.t("UI_MENU_MATCH_TITLE", "MATCH MENU")
	recovery_actions.visible = not active and not recovery_note.text.is_empty()
	if active:
		resume_button.text = UiText.t("UI_MENU_RETURN_MATCH", "Return to current match")
	elif recovery_actions.visible:
		resume_button.text = UiText.t("UI_MENU_RESUME_RECOVERED", "Resume recovered match")
	resume_button.visible = active or resume_button.visible
	resume_note.visible = not active and not recovery_actions.visible and (not resume_button.visible or resume_note.tooltip_text.contains("previous backup"))
	if active:
		resume_action_available = true
		match_status.text = "The match stays active while this local menu is open."
		_set_emphasis(resume_button, true)
	_apply_responsive_layout()
	focus_primary_action()

func apply_localization() -> void:
	if edition_label != null:
		edition_label.text = UiText.t("UI_MENU_EDITION", "COMMAND BRIEFING  /  11TH EDITION")
	if subtitle_label != null and not _in_match_mode:
		subtitle_label.text = UiText.t("UI_MENU_TAGLINE", "A GRIM DARK IMPERIAL TABLETOP EXPERIENCE")
	if hint_label != null and not _in_match_mode:
		hint_label.text = UiText.t("UI_MENU_FLAVOR", "Command armies across a living battlefield.\nBuild your forces, then decide every action.\nOnly victory endures.")
	if actions_heading != null:
		actions_heading.text = UiText.t("UI_MENU_ENTER_BATTLEFIELD", "ENTER THE BATTLEFIELD")
	if preparation_continue_button != null:
		preparation_continue_button.text = UiText.t("UI_MENU_START_AVAILABLE", "Start with available models")
	if compact_resume_button != null:
		compact_resume_button.text = UiText.t("UI_MENU_SAVED_MATCHES", "Saved matches")
	if compact_guided_button != null:
		compact_guided_button.text = UiText.t("UI_MENU_START_TRAINING", "Start tactical training")
	if compact_classic_battles_button != null:
		compact_classic_battles_button.text = UiText.t("UI_MENU_CLASSIC_BATTLES", "Classic battles & starters")
	if compact_new_match_button != null:
		compact_new_match_button.text = UiText.t("UI_MENU_NEW_MATCH", "New match")
	if compact_settings_button != null:
		compact_settings_button.text = UiText.t("UI_MENU_SETTINGS", "Settings")
	if recovery_browse != null:
		recovery_browse.text = UiText.t("UI_MENU_BROWSE_SAVED", "Browse saved matches")
	if recovery_dismiss_button != null:
		recovery_dismiss_button.text = UiText.t("UI_MENU_DISMISS_RECOVERY", "Dismiss recovery notice")
	if guided_button != null:
		guided_button.text = UiText.t("UI_MENU_START_TRAINING", "Start tactical training")
	if training_swap_choice != null:
		training_swap_choice.text = UiText.t("UI_MENU_SWAP_SIDES", "Swap training sides")
	if new_match_button != null:
		new_match_button.text = UiText.t("UI_MENU_NEW_MATCH", "New match")
	if classic_battles_button != null:
		classic_battles_button.text = UiText.t("UI_MENU_CLASSIC_BATTLES", "Classic battles & starters")
	if title_settings_button != null:
		title_settings_button.text = UiText.t("UI_MENU_SETTINGS", "Settings")
	if history_button != null:
		history_button.text = UiText.t("UI_MENU_BATTLE_LOG", "Battle log")
	if settings_button != null:
		settings_button.text = UiText.t("UI_MENU_SETTINGS", "Settings")
	if save_button != null:
		save_button.text = UiText.t("UI_MENU_SAVE_TO_SLOT", "Save match to slot")
	if exit_match_button != null:
		exit_match_button.text = UiText.t("UI_MENU_EXIT_MATCH", "Exit match to title screen")
	for key: String in toolbar_section_buttons:
		var entry: Dictionary = toolbar_section_buttons[key]
		(entry.button as Button).text = UiText.t(key, str(entry.fallback))
	if results_button != null:
		results_button.text = UiText.t("UI_MENU_RESULTS", "Results")
	if battlefields_button != null:
		battlefields_button.text = UiText.t("UI_MENU_BATTLEFIELDS", "Battlefields")
	if guide_button != null:
		guide_button.text = UiText.t("UI_MENU_GUIDE", "Guide")
	if exit_application_button != null:
		exit_application_button.text = UiText.t("UI_MENU_EXIT", "Exit")
	if resume_button != null:
		if _in_match_mode or _last_resume_live:
			resume_button.text = UiText.t("UI_MENU_RETURN_MATCH", "Return to current match")
		elif recovery_actions != null and recovery_actions.visible:
			resume_button.text = UiText.t("UI_MENU_RESUME_RECOVERED", "Resume recovered match")
		elif _last_save_count > 1:
			resume_button.text = UiText.t("UI_MENU_SAVED_MATCHES_COUNT", "Saved matches (%d)", [_last_save_count])
		else:
			resume_button.text = UiText.t("UI_MENU_CONTINUE_SAVED", "Continue saved match")
	if resume_note != null:
		resume_note.text = _resume_note_text(_last_resume_explanation)

func _apply_responsive_layout() -> void:
	if main_content == null or left_panel == null or right_margin == null: return
	var vp_rect_width := get_viewport_rect().size.x
	var viewport_width := vp_rect_width if vp_rect_width > 0.0 else float(get_window().size.x)
	var compact := viewport_width < 1000.0
	var horizontal_margin := 12 if compact else 28
	var vertical_margin := 12 if compact else 20
	for side: String in ["left", "right"]:
		main_content.add_theme_constant_override("margin_" + side, horizontal_margin)
	for side: String in ["top", "bottom"]:
		main_content.add_theme_constant_override("margin_" + side, vertical_margin)
	main_content.offset_bottom = 0.0 if _in_match_mode else -68.0
	menu_body.alignment = BoxContainer.ALIGNMENT_CENTER if _in_match_mode else BoxContainer.ALIGNMENT_BEGIN
	menu_body.add_theme_constant_override("separation", 12 if compact else 20)
	var col_w := minf(420.0, maxf(0.0, viewport_width - horizontal_margin * 2)) if compact else 400.0
	if left_stack != null:
		left_stack.custom_minimum_size.x = col_w
	left_panel.custom_minimum_size.x = col_w
	if right_card != null:
		right_card.custom_minimum_size.x = col_w
	for side: String in ["left", "right", "top", "bottom"]:
		left_margin.add_theme_constant_override("margin_" + side, 4 if compact else 2)
	left_vbox.add_theme_constant_override("separation", 6 if compact or preparation_continue_pending else 8)
	right_margin.visible = not compact
	if board_showcase_spacer != null:
		board_showcase_spacer.visible = not compact and not _in_match_mode
	if hint_label != null: hint_label.visible = false
	if footer_label != null: footer_label.visible = not compact and not match_section.visible
	if compact_actions != null: compact_actions.visible = compact and not match_section.visible
	if preparation_continue_button != null: preparation_continue_button.visible = preparation_continue_pending and not compact and not match_section.visible
	if guided_button != null: guided_button.visible = not compact and not preparation_continue_pending and not match_section.visible
	if classic_battles_button != null: classic_battles_button.visible = not compact and not match_section.visible
	if edition_label != null: UiTheme.apply_text_style(edition_label, UiTokens.TEXT_CAPTION, "semibold", UiTokens.INK_SECONDARY)
	if subtitle_label != null: UiTheme.apply_text_style(subtitle_label, UiTokens.TEXT_CAPTION, "semibold", UiTokens.INK_SECONDARY)
	if status_label != null: UiTheme.apply_text_style(status_label, UiTokens.TEXT_CAPTION, "medium", UiTokens.GOLD_BRIGHT)
	if preparation_progress_label != null: UiTheme.apply_text_style(preparation_progress_label, UiTokens.TEXT_CAPTION, "regular", UiTokens.INK_SECONDARY)
	if preparation_continue_button != null: preparation_continue_button.add_theme_font_size_override("font_size", 16)
	if compact_actions != null:
		for action: Node in compact_actions.get_children():
			if action is Button: action.add_theme_font_size_override("font_size", 15)
	if title_label != null:
		var title_size := 34 if match_section.visible else (36 if compact else 42)
		UiTheme.apply_display_font(title_label, title_size, true)
	_sync_compact_actions()
	if preparation_continue_pending:
		_set_emphasis(resume_button, false)
		_set_emphasis(compact_resume_button, false)
		_set_emphasis(guided_button, false)
		_set_emphasis(compact_guided_button, true)
		_set_emphasis(preparation_continue_button, true)
	else:
		_set_emphasis(resume_button, resume_action_available)
		_set_emphasis(compact_resume_button, resume_action_available)
		_set_emphasis(guided_button, not resume_action_available)
		_set_emphasis(compact_guided_button, not resume_action_available)
	call_deferred("focus_primary_action")

func _sync_compact_actions() -> void:
	if compact_guided_button == null or guided_button == null: return
	compact_resume_button.text = resume_button.text
	compact_resume_button.visible = resume_button.visible
	compact_resume_button.disabled = resume_button.disabled
	compact_resume_button.tooltip_text = resume_button.tooltip_text
	compact_guided_button.text = guided_button.text
	compact_guided_button.disabled = guided_button.disabled
	compact_guided_button.tooltip_text = guided_button.tooltip_text
	compact_new_match_button.text = new_match_button.text
	compact_new_match_button.disabled = new_match_button.disabled
	compact_new_match_button.tooltip_text = new_match_button.tooltip_text
	compact_settings_button.text = title_settings_button.text
	compact_settings_button.disabled = title_settings_button.disabled
	compact_settings_button.tooltip_text = title_settings_button.tooltip_text
	if classic_battles_button != null and compact_classic_battles_button != null:
		compact_classic_battles_button.text = classic_battles_button.text
		compact_classic_battles_button.visible = classic_battles_button.visible
		compact_classic_battles_button.disabled = classic_battles_button.disabled
		compact_classic_battles_button.tooltip_text = classic_battles_button.tooltip_text

func _set_emphasis(button: Button, emphasized: bool) -> void:
	if button == null:
		return
	if emphasized:
		MenuTheme.apply_primary(button)
	else:
		MenuTheme.apply_action(button)
		button.remove_theme_color_override("font_color")
		button.remove_theme_color_override("font_hover_color")
		button.remove_theme_color_override("font_focus_color")
		button.remove_theme_color_override("font_pressed_color")
	if button == resume_button:
		button.icon = _resume_icon_on_gold if emphasized else _resume_icon_gold
	elif button == guided_button or button == compact_guided_button:
		button.icon = _guided_icon_on_gold if emphasized else _guided_icon_gold
	elif button == compact_resume_button:
		button.icon = _resume_icon_on_gold if emphasized else _resume_icon_gold

func _load_icon(file_name: String) -> Texture2D:
	var path := ICON_DIR + file_name
	if not ResourceLoader.exists(path):
		return null
	return load(path) as Texture2D

func _apply_icon(button: Button, icon: Texture2D) -> void:
	if button == null or icon == null:
		return
	button.icon = icon
	button.expand_icon = false
	button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.alignment = HORIZONTAL_ALIGNMENT_CENTER

func _action_button(parent: Node, caption: String, tip: String, primary: bool, compact: bool = false, icon: Texture2D = null) -> Button:
	var button := Button.new()
	button.text = caption
	button.tooltip_text = tip
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size.y = 38 if compact else 42
	button.add_theme_font_size_override("font_size", 14 if compact else 15)
	button.alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.clip_text = false
	button.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	_apply_icon(button, icon)
	if primary:
		MenuTheme.apply_primary(button)
	else:
		MenuTheme.apply_action(button)
	parent.add_child(button)
	return button

func _toolbar_button(parent: Node, caption: String, tip: String, exit_style: bool = false, icon: Texture2D = null) -> Button:
	var button := Button.new()
	button.text = caption
	button.tooltip_text = tip
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size = Vector2(96, 44)
	button.add_theme_font_size_override("font_size", 14)
	button.clip_text = false
	button.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	_apply_icon(button, icon)
	if exit_style:
		MenuTheme.apply_exit(button)
	else:
		MenuTheme.apply_toolbar(button)
	parent.add_child(button)
	return button
