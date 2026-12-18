extends RefCounted
## `_build_settings_panel` extracted from main.gd; the host owns controls and state.

const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiTheme = preload("res://scripts/ui/theme/ui_theme.gd")
const UiText = preload("res://scripts/ui/ui_text.gd")
const TerrainMaterials = preload("res://scripts/ui/terrain_materials.gd")

static func build_settings_panel(host) -> void:
	var WorkspaceTheme := preload("res://scripts/ui/workspace_theme.gd")
	host.settings_panel = VBoxContainer.new()
	host.settings_panel.theme = UiTheme.build()
	host.settings_panel.add_theme_constant_override("separation", 10)
	host.settings_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	host.settings_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	host.settings_panel.visible = false
	host.tactical_overlay_body.add_child(host.settings_panel)
	host.settings_scroll = ScrollContainer.new()
	host.settings_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	host.settings_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	host.settings_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	host.settings_panel.add_child(host.settings_scroll)
	host.settings_content = VBoxContainer.new()
	host.settings_content.add_theme_constant_override("separation", 10)
	host.settings_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	host.settings_scroll.add_child(host.settings_content)
	host.control_draft = host._read_control_bindings_from_input_map()
	var intro := Label.new()
	intro.text = UiText.t("UI_SETTINGS_INTRO", "Local preferences. Changing these settings does not alter match rules or state. An open LAN match continues.")
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.settings_content.add_child(intro)
	var display_heading := Label.new()
	display_heading.text = UiText.t("UI_SETTINGS_DISPLAY", "DISPLAY")
	display_heading.add_theme_color_override("font_color", WorkspaceTheme.GOLD)
	host.settings_content.add_child(display_heading)
	var display_row := HBoxContainer.new()
	display_row.add_theme_constant_override("separation", 12)
	host.settings_content.add_child(display_row)
	host.display_mode_picker = OptionButton.new()
	host.display_mode_picker.add_item(UiText.t("UI_SETTINGS_WINDOWED", "Windowed"), Window.MODE_WINDOWED)
	host.display_mode_picker.add_item(UiText.t("UI_SETTINGS_BORDERLESS", "Borderless fullscreen"), Window.MODE_FULLSCREEN)
	host.display_mode_picker.add_item(UiText.t("UI_SETTINGS_FULLSCREEN", "Exclusive fullscreen"), Window.MODE_EXCLUSIVE_FULLSCREEN)
	host.display_mode_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	display_row.add_child(host.display_mode_picker)
	host.resolution_picker = OptionButton.new()
	for resolution: Vector2i in host._display_resolution_choices():
		host.resolution_picker.add_item("%d × %d" % [resolution.x, resolution.y], resolution.x)
	host.resolution_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	display_row.add_child(host.resolution_picker)
	var scale_row := HBoxContainer.new()
	scale_row.add_theme_constant_override("separation", 12)
	host.settings_content.add_child(scale_row)
	var scale_label := Label.new()
	scale_label.text = UiText.t("UI_SETTINGS_UI_SCALE", "Interface size")
	scale_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scale_row.add_child(scale_label)
	host.ui_scale_picker = OptionButton.new()
	host.ui_scale_picker.tooltip_text = "Scales the 2D interface, including text and controls. The 3D tabletop keeps its size."
	for percentage: int in host._ui_scale_percentages():
		host.ui_scale_picker.add_item("%d%%" % percentage, percentage)
	host.ui_scale_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scale_row.add_child(host.ui_scale_picker)
	var language_row := HBoxContainer.new()
	language_row.add_theme_constant_override("separation", 12)
	host.settings_content.add_child(language_row)
	var language_label := Label.new()
	language_label.text = UiText.t("UI_SETTINGS_LANGUAGE", "Language")
	language_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	language_row.add_child(language_label)
	host.language_picker = OptionButton.new()
	host.language_picker.tooltip_text = UiText.t("UI_SETTINGS_LANGUAGE_HINT", "Changes UI labels and navigation; Warhammer 40k game rules terms stay in English.")
	for index in range(UiText.SUPPORTED_LOCALES.size()):
		var loc: Dictionary = UiText.SUPPORTED_LOCALES[index]
		host.language_picker.add_item(str(loc.label), index)
		host.language_picker.set_item_metadata(index, str(loc.id))
	host.language_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	language_row.add_child(host.language_picker)
	var palette_row := HBoxContainer.new()
	palette_row.add_theme_constant_override("separation", 12)
	host.settings_content.add_child(palette_row)
	var palette_label := Label.new()
	palette_label.text = UiText.t("UI_SETTINGS_PLAYER_COLORS", "Player colors")
	palette_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	palette_row.add_child(palette_label)
	host.player_palette_picker = OptionButton.new()
	host.player_palette_picker.tooltip_text = "Choose Player 1 / Player 2 accent colors on HUD badges, cards, objectives, and 3D bases."
	for idx in range(UiTokens.palette_ids().size()):
		var pid: String = UiTokens.palette_ids()[idx]
		var pal: Dictionary = UiTokens.palette_entry(pid)
		host.player_palette_picker.add_item(str(pal.label), idx)
		host.player_palette_picker.set_item_metadata(idx, pid)
	host.player_palette_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	palette_row.add_child(host.player_palette_picker)
	var text_row := HBoxContainer.new()
	text_row.add_theme_constant_override("separation", 12)
	host.settings_content.add_child(text_row)
	var text_label := Label.new()
	text_label.text = UiText.t("UI_SETTINGS_TEXT_SIZE", "Text size")
	text_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_row.add_child(text_label)
	host.text_scale_picker = OptionButton.new()
	host.text_scale_picker.tooltip_text = "Scales UI typography independently from viewport scaling."
	for pct: int in [90, 100, 115, 130, 150]:
		host.text_scale_picker.add_item("%d%%" % pct, pct)
	host.text_scale_picker.select(1)
	host.text_scale_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_row.add_child(host.text_scale_picker)
	var controls_header := HBoxContainer.new()
	controls_header.add_theme_constant_override("separation", 8)
	host.settings_content.add_child(controls_header)
	var controls_heading := Label.new()
	controls_heading.text = UiText.t("UI_SETTINGS_CONTROLS", "KEYBOARD CONTROLS")
	controls_heading.add_theme_color_override("font_color", WorkspaceTheme.GOLD)
	controls_heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	controls_header.add_child(controls_heading)
	var reset_controls := Button.new()
	reset_controls.text = UiText.t("UI_SETTINGS_RESET_CONTROLS", "Reset controls")
	reset_controls.tooltip_text = "Stage the default keyboard bindings. Apply to save them."
	reset_controls.pressed.connect(host._reset_control_bindings)
	WorkspaceTheme.decorate_button(reset_controls, "reload")
	controls_header.add_child(reset_controls)
	var controls_note := Label.new()
	controls_note.text = "Choose an unmodified key. If another listed action already uses it, those two bindings swap. Apply saves; Escape cancels capture."
	controls_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	controls_note.add_theme_color_override("font_color", WorkspaceTheme.MUTED)
	host.settings_content.add_child(controls_note)
	for action: String in host.REBINDABLE_ACTIONS:
		var binding_row := HBoxContainer.new()
		binding_row.add_theme_constant_override("separation", 8)
		host.settings_content.add_child(binding_row)
		var binding_label := Label.new()
		binding_label.text = str(host.CONTROL_BINDING_LABELS[action])
		binding_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		binding_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		binding_row.add_child(binding_label)
		var binding_button := Button.new()
		binding_button.custom_minimum_size = Vector2(128, 36)
		binding_button.pressed.connect(host._start_binding_capture.bind(action))
		binding_row.add_child(binding_button)
		host.settings_binding_buttons[action] = binding_button
	host._update_control_binding_buttons()
	var options_heading := Label.new()
	options_heading.text = UiText.t("UI_SETTINGS_PRESENTATION", "BOARD + DICE PRESENTATION")
	options_heading.add_theme_color_override("font_color", WorkspaceTheme.GOLD)
	host.settings_content.add_child(options_heading)
	var board_theme_row := HBoxContainer.new()
	board_theme_row.add_theme_constant_override("separation", 12)
	host.settings_content.add_child(board_theme_row)
	var board_theme_label := Label.new()
	board_theme_label.text = UiText.t("UI_SETTINGS_BOARD_THEME", "Battle mat theme")
	board_theme_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board_theme_row.add_child(board_theme_label)
	host.board_theme_picker = OptionButton.new()
	host.board_theme_picker.tooltip_text = UiText.t("UI_SETTINGS_BOARD_THEME_TIP", "Local cosmetic battle mat theme. Match Default varies automatically by mission board.")
	for theme_entry: Array in [
		["match_default", UiText.t("UI_BOARD_THEME_MATCH_DEFAULT", "Match Default (Auto)")],
		["ferrocrete_ruins", "Ferrocrete Ruins"],
		["tactical_slate", "Tactical Slate"],
		["ash_wastes", "Ash Wastes"],
		["desert_outpost", "Desert Outpost"],
		["tomb_world", "Tomb World"],
	]:
		host.board_theme_picker.add_item(str(theme_entry[1]))
		host.board_theme_picker.set_item_metadata(host.board_theme_picker.item_count - 1, str(theme_entry[0]))
	host.board_theme_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board_theme_row.add_child(host.board_theme_picker)
	for entry: Dictionary in [
		{"key": "health", "label": "Show Wounds and status above models", "source": "health_overlay_toggle"},
		{"key": "board", "label": "Animate board and camera", "source": "board_feedback_toggle"},
		{"key": "camera", "label": "Auto-frame decisions", "source": "auto_frame_toggle"},
		{"key": "dice", "label": "Animate new dice results", "source": "dice_animation_toggle"},
		{"key": "audio", "label": "Combat sound cues", "source": "combat_audio_toggle"},
		{"key": "terrain_decorations", "label": UiText.t("UI_SETTINGS_TERRAIN_DECORATIONS", "Detailed 3D terrain architecture & props"), "source": ""},
		{"key": "confirm_end_phase", "label": UiText.t("UI_SETTINGS_CONFIRM_END_PHASE", "Confirm End Phase when units remain unacted"), "source": ""},
		{"key": "high_contrast", "label": UiText.t("UI_SETTINGS_HIGH_CONTRAST", "High-contrast panel borders"), "source": ""},
		{"key": "reduced_motion", "label": UiText.t("UI_SETTINGS_REDUCED_MOTION", "Reduced motion (disable shake and impact flashes)"), "source": ""},
		{"key": "playtest_telemetry", "label": UiText.t("UI_TELEMETRY_ENABLED", "Playtest telemetry (local only)"), "source": ""}
	]:
		var toggle := CheckButton.new()
		toggle.text = str(entry.label)
		var src_key := str(entry.source)
		if str(entry.key) == "confirm_end_phase":
			toggle.button_pressed = not bool(host.get("end_phase_confirm_disabled"))
		elif str(entry.key) == "high_contrast":
			toggle.button_pressed = UiTokens.high_contrast_borders
		elif str(entry.key) == "terrain_decorations":
			toggle.button_pressed = bool(host.get("terrain_decorations_enabled")) if host.get("terrain_decorations_enabled") != null else true
		elif str(entry.key) == "playtest_telemetry":
			toggle.button_pressed = bool(host.get("playtest_telemetry_enabled"))
		elif src_key.is_empty():
			toggle.button_pressed = bool(host.get("reduced_motion_enabled"))
		else:
			toggle.button_pressed = host._source_presentation_toggle(src_key).button_pressed
		toggle.set_meta("source_key", src_key)
		host.settings_content.add_child(toggle)
		host.settings_toggles[str(entry.key)] = toggle
	var audio_heading := Label.new()
	audio_heading.text = UiText.t("UI_SETTINGS_AUDIO", "AUDIO MIXER")
	audio_heading.add_theme_color_override("font_color", WorkspaceTheme.GOLD)
	host.settings_content.add_child(audio_heading)
	for bus_name: String in ["Master", "SFX", "UI", "Ambience"]:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		host.settings_content.add_child(row)
		var lbl := Label.new()
		lbl.text = bus_name
		lbl.custom_minimum_size = Vector2(92, 0)
		row.add_child(lbl)
		var slider := HSlider.new()
		slider.min_value = 0.0
		slider.max_value = 100.0
		slider.step = 5.0
		var audio_mgr: Variant = host.get("audio_manager")
		slider.value = roundf((audio_mgr.get_bus_volume(bus_name) if audio_mgr != null else 0.8) * 100.0)
		slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(slider)
		var pct := Label.new()
		pct.text = "%d%%" % int(slider.value)
		pct.custom_minimum_size = Vector2(46, 0)
		pct.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		row.add_child(pct)
		var mute := CheckBox.new()
		mute.text = UiText.t("UI_SETTINGS_MUTE", "Mute")
		mute.button_pressed = audio_mgr.is_bus_muted(bus_name) if audio_mgr != null else false
		row.add_child(mute)
		slider.value_changed.connect(func(val: float):
			pct.text = "%d%%" % int(val)
			var mgr: Variant = host.get("audio_manager")
			if mgr != null: mgr.set_bus_volume(bus_name, val / 100.0)
		)
		mute.toggled.connect(func(is_muted: bool):
			var mgr: Variant = host.get("audio_manager")
			if mgr != null: mgr.set_bus_muted(bus_name, is_muted)
		)
		host.settings_audio_sliders[bus_name] = slider
		host.settings_audio_pct_labels[bus_name] = pct
		host.settings_audio_mutes[bus_name] = mute
	var audio_note := Label.new()
	audio_note.text = "Combat cues are optional. The confirm tick and the destruction or Hazardous tone use this toggle, and both stay silent when reduced motion is on. Dice and outcomes remain visible when muted."
	audio_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	audio_note.add_theme_color_override("font_color", WorkspaceTheme.MUTED)
	host.settings_content.add_child(audio_note)
	var notice := Label.new()
	notice.text = ""
	notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	notice.add_theme_color_override("font_color", WorkspaceTheme.GOLD_HIGHLIGHT)
	host.settings_notice = notice
	host.settings_panel.add_child(notice)
	var actions := HBoxContainer.new()
	host.settings_panel.add_child(actions)
	var apply := Button.new()
	apply.text = UiText.t("UI_COMMON_APPLY", "Apply")
	apply.custom_minimum_size = Vector2(120, 40)
	apply.pressed.connect(host._apply_ui_preferences)
	WorkspaceTheme.decorate_button(apply, "confirm", true)
	actions.add_child(apply)
	var revert := Button.new()
	revert.text = UiText.t("UI_COMMON_REVERT", "Revert")
	revert.custom_minimum_size = Vector2(120, 40)
	revert.pressed.connect(host._revert_ui_preferences)
	WorkspaceTheme.decorate_button(revert, "reload")
	actions.add_child(revert)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	actions.add_child(spacer)
	host.settings_panel.set_meta("i18n_refs", {
		"intro": intro,
		"display_heading": display_heading,
		"scale_label": scale_label,
		"language_label": language_label,
		"palette_label": palette_label,
		"text_label": text_label,
		"board_theme_label": board_theme_label,
		"controls_heading": controls_heading,
		"reset_controls": reset_controls,
		"options_heading": options_heading,
		"apply": apply,
		"revert": revert,
	})
	host._categorize_settings()
	host._capture_applied_display()
	host._refresh_control_hints()

static func capture_applied_display(host) -> void:
	var window: Window = host.get_window()
	host.applied_display_settings = {
		"mode": window.mode,
		"size": window.size,
		"ui_scale_percent": int(round(window.content_scale_factor * 100.0)),
		"locale": UiText.current_locale(),
		"player_palette": UiTokens.player_palette_id,
		"text_scale_percent": int(round(UiTokens.text_scale * 100.0)),
		"board_theme_override": str(host.get("board_theme_override") if host.get("board_theme_override") != null else "match_default"),
		"presentation": {},
		"controls": host._read_control_bindings_from_input_map(),
	}
	for key: String in host.settings_toggles:
		var toggle: CheckButton = host.settings_toggles[key]
		var src_key := str(toggle.get_meta("source_key", ""))
		if key == "confirm_end_phase":
			host.applied_display_settings.presentation[key] = not bool(host.get("end_phase_confirm_disabled"))
		elif key == "high_contrast":
			host.applied_display_settings.presentation[key] = UiTokens.high_contrast_borders
		elif key == "terrain_decorations":
			host.applied_display_settings.presentation[key] = bool(host.get("terrain_decorations_enabled")) if host.get("terrain_decorations_enabled") != null else true
		elif key == "playtest_telemetry":
			host.applied_display_settings.presentation[key] = bool(host.get("playtest_telemetry_enabled"))
		elif src_key.is_empty():
			host.applied_display_settings.presentation[key] = bool(host.get("reduced_motion_enabled"))
		else:
			var source: Variant = host._source_presentation_toggle(src_key)
			host.applied_display_settings.presentation[key] = source.button_pressed if source != null else false
	var audio_mgr: Variant = host.get("audio_manager")
	if audio_mgr != null:
		host.applied_display_settings["audio"] = audio_mgr.export_settings()

static func sync_settings_from_applied(host) -> void:
	if host.settings_toggles.is_empty(): return
	host.display_mode_picker.select(maxi(0, host.display_mode_picker.get_item_index(int(host.applied_display_settings.get("mode", Window.MODE_WINDOWED)))))
	var size: Vector2i = host.applied_display_settings.get("size", Vector2i(1280, 800))
	if size not in host._display_resolution_choices(): size = Vector2i(1280, 800)
	host.resolution_picker.select(maxi(0, host.resolution_picker.get_item_index(size.x)))
	var scale_percent: Variant = host._supported_ui_scale_percent(host.applied_display_settings.get("ui_scale_percent", 100))
	host.ui_scale_picker.select(maxi(0, host.ui_scale_picker.get_item_index(scale_percent)))
	if host.language_picker != null:
		var applied_locale := str(host.applied_display_settings.get("locale", UiText.DEFAULT_LOCALE))
		for index in range(host.language_picker.item_count):
			if str(host.language_picker.get_item_metadata(index)) == applied_locale:
				host.language_picker.select(index)
				break
	if host.get("player_palette_picker") != null:
		var pal_id := str(host.applied_display_settings.get("player_palette", UiTokens.PALETTE_BLUE_RED))
		for idx in range(host.player_palette_picker.item_count):
			if str(host.player_palette_picker.get_item_metadata(idx)) == pal_id:
				host.player_palette_picker.select(idx)
				break
	if host.get("text_scale_picker") != null:
		var text_pct := int(host.applied_display_settings.get("text_scale_percent", 100))
		host.text_scale_picker.select(maxi(0, host.text_scale_picker.get_item_index(text_pct)))
	if host.get("board_theme_picker") != null:
		var theme_id := str(host.applied_display_settings.get("board_theme_override", "match_default"))
		for idx in range(host.board_theme_picker.item_count):
			if str(host.board_theme_picker.get_item_metadata(idx)) == theme_id:
				host.board_theme_picker.select(idx)
				break
	for key: String in host.settings_toggles:
		var default_checked := key not in ["reduced_motion", "high_contrast", "playtest_telemetry"]
		host.settings_toggles[key].set_pressed_no_signal(bool(host.applied_display_settings.get("presentation", {}).get(key, default_checked)))
	if host.applied_display_settings.has("audio") and host.get("audio_manager") != null:
		var audio_cfg: Dictionary = host.applied_display_settings.audio
		var vols: Dictionary = audio_cfg.get("volumes", {})
		var mutes: Dictionary = audio_cfg.get("mutes", {})
		for bus_name: String in host.settings_audio_sliders:
			var pct_val := roundf(float(vols.get(bus_name, 0.8)) * 100.0)
			host.settings_audio_sliders[bus_name].set_value_no_signal(pct_val)
			if host.settings_audio_pct_labels.has(bus_name):
				host.settings_audio_pct_labels[bus_name].text = "%d%%" % int(pct_val)
		for bus_name: String in host.settings_audio_mutes:
			host.settings_audio_mutes[bus_name].set_pressed_no_signal(bool(mutes.get(bus_name, false)))
	host.control_draft = host.applied_display_settings.get("controls", host.DEFAULT_CONTROL_BINDINGS).duplicate(true)
	host._update_control_binding_buttons()
	host.settings_notice.text = host.control_settings_warning

static func _refresh_localized_surfaces(host) -> void:
	if host.settings_panel != null and host.settings_panel.has_meta("i18n_refs"):
		var refs: Dictionary = host.settings_panel.get_meta("i18n_refs")
		refs.intro.text = UiText.t("UI_SETTINGS_INTRO", "Local preferences. Changing these settings does not alter match rules or state. An open LAN match continues.")
		refs.display_heading.text = UiText.t("UI_SETTINGS_DISPLAY", "DISPLAY")
		refs.scale_label.text = UiText.t("UI_SETTINGS_UI_SCALE", "Interface size")
		refs.language_label.text = UiText.t("UI_SETTINGS_LANGUAGE", "Language")
		if refs.has("palette_label"):
			refs.palette_label.text = UiText.t("UI_SETTINGS_PLAYER_COLORS", "Player colors")
		if refs.has("text_label"):
			refs.text_label.text = UiText.t("UI_SETTINGS_TEXT_SIZE", "Text size")
		if refs.has("board_theme_label"):
			refs.board_theme_label.text = UiText.t("UI_SETTINGS_BOARD_THEME", "Battle mat theme")
		if host.settings_toggles.has("terrain_decorations"):
			host.settings_toggles["terrain_decorations"].text = UiText.t("UI_SETTINGS_TERRAIN_DECORATIONS", "Detailed 3D terrain architecture & props")
		if host.settings_toggles.has("confirm_end_phase"):
			host.settings_toggles["confirm_end_phase"].text = UiText.t("UI_SETTINGS_CONFIRM_END_PHASE", "Confirm End Phase when units remain unacted")
		if host.settings_toggles.has("high_contrast"):
			host.settings_toggles["high_contrast"].text = UiText.t("UI_SETTINGS_HIGH_CONTRAST", "High-contrast panel borders")
		if host.settings_toggles.has("playtest_telemetry"):
			host.settings_toggles["playtest_telemetry"].text = UiText.t("UI_TELEMETRY_ENABLED", "Playtest telemetry (local only)")
		refs.controls_heading.text = UiText.t("UI_SETTINGS_CONTROLS", "KEYBOARD CONTROLS")
		refs.reset_controls.text = UiText.t("UI_SETTINGS_RESET_CONTROLS", "Reset controls")
		refs.options_heading.text = UiText.t("UI_SETTINGS_PRESENTATION", "BOARD + DICE PRESENTATION")
		refs.apply.text = UiText.t("UI_COMMON_APPLY", "Apply")
		refs.revert.text = UiText.t("UI_COMMON_REVERT", "Revert")
		if host.display_mode_picker != null and host.display_mode_picker.item_count >= 3:
			host.display_mode_picker.set_item_text(0, UiText.t("UI_SETTINGS_WINDOWED", "Windowed"))
			host.display_mode_picker.set_item_text(1, UiText.t("UI_SETTINGS_BORDERLESS", "Borderless fullscreen"))
			host.display_mode_picker.set_item_text(2, UiText.t("UI_SETTINGS_FULLSCREEN", "Exclusive fullscreen"))
	if host.main_menu != null and host.main_menu.has_method("apply_localization"):
		host.main_menu.apply_localization()
	if host.classic_battles_browse_button != null:
		host.classic_battles_browse_button.text = UiText.t("UI_CLASSIC_BROWSE", "Browse Classic Battles & Starters…")
		host.classic_battles_browse_button.tooltip_text = UiText.t("UI_CLASSIC_BROWSE_TOOLTIP", "Launch a curated starter skirmish or classic incursion battle, or assign any faction formation to a player.")
	if host.official_use_layout_a_button != null:
		host.official_use_layout_a_button.text = UiText.t("UI_CLASSIC_USE_LAYOUT_A", "Use Layout A")
	if host.official_random_layout_button != null:
		host.official_random_layout_button.text = UiText.t("UI_CLASSIC_RANDOM_LAYOUT", "Random A/B/C")
	var classic_dialog_value: Variant = host.classic_battles_dialog
	if classic_dialog_value is Control:
		var classic_dialog: Control = classic_dialog_value
		classic_dialog.call("apply_localization")
	if host.combat_hud != null and host.combat_hud.has_method("apply_localization"):
		host.combat_hud.apply_localization()
	if host.combat_tray != null and host.combat_tray.has_method("apply_localization"):
		host.combat_tray.apply_localization()
	if host.mission_overview_view != null and host.mission_overview_view.has_method("apply_localization"):
		host.mission_overview_view.apply_localization()
	if host.round_receipt_panel != null and host.round_receipt_panel.has_method("apply_localization"):
		host.round_receipt_panel.apply_localization()
	if host.match_result_panel != null and host.match_result_panel.has_method("apply_localization"):
		host.match_result_panel.apply_localization()
	if host.lan_panel != null and host.lan_panel.has_method("apply_localization"):
		host.lan_panel.apply_localization()
	if host.m11_session != null:
		host.m11_session.apply_localization()
	if host.model_imports != null and host.model_imports.has_method("apply_localization"):
		host.model_imports.apply_localization()
	if host.tactical_overlay_close_button != null:
		host.tactical_overlay_close_button.text = UiText.t("UI_COMMON_CLOSE", "Close")
	if host.combat_enabled:
		host._refresh()

static func apply_ui_preferences(host) -> void:
	if not host.pending_binding_action.is_empty():
		host.settings_notice.text = "Finish the key choice or press Escape before applying settings."
		return
	var validated_bindings: Variant = host._validated_control_bindings(host.control_draft)
	if validated_bindings.is_empty():
		host.settings_notice.text = "Keyboard bindings conflict with each other or menu controls. Reset controls or choose different keys."
		return
	var selected_mode: Variant = host.display_mode_picker.get_selected_id()
	var resolution_width: Variant = host.resolution_picker.get_selected_id()
	var scale_percent: Variant = host._supported_ui_scale_percent(host.ui_scale_picker.get_selected_id())
	if host.language_picker != null and host.language_picker.selected >= 0:
		UiText.set_locale(str(host.language_picker.get_item_metadata(host.language_picker.selected)))
	var palette_changed := false
	if host.get("player_palette_picker") != null and host.player_palette_picker.selected >= 0:
		var next_pal := str(host.player_palette_picker.get_item_metadata(host.player_palette_picker.selected))
		if next_pal != UiTokens.player_palette_id:
			palette_changed = true
			UiTokens.set_player_palette(next_pal)
	if host.get("text_scale_picker") != null and host.text_scale_picker.selected >= 0:
		UiTokens.set_text_scale(float(host.text_scale_picker.get_selected_id()) / 100.0)
	if host.get("board_theme_picker") != null and host.board_theme_picker.selected >= 0:
		host.board_theme_override = str(host.board_theme_picker.get_item_metadata(host.board_theme_picker.selected))
	var resolutions := {}
	for resolution: Vector2i in host._display_resolution_choices(): resolutions[resolution.x] = resolution
	var window: Window = host.get_window()
	window.mode = host._supported_display_mode(selected_mode)
	if window.mode == Window.MODE_WINDOWED: window.size = resolutions.get(resolution_width, Vector2i(1280, 800))
	window.content_scale_factor = float(scale_percent) / 100.0
	for key: String in host.settings_toggles:
		var toggle: CheckButton = host.settings_toggles[key]
		var src_key := str(toggle.get_meta("source_key", ""))
		if key == "confirm_end_phase":
			host.end_phase_confirm_disabled = not toggle.button_pressed
		elif key == "high_contrast":
			UiTokens.high_contrast_borders = toggle.button_pressed
		elif key == "terrain_decorations":
			host.terrain_decorations_enabled = toggle.button_pressed
		elif key == "playtest_telemetry":
			host.playtest_telemetry_enabled = toggle.button_pressed
			if host.get("playtest_telemetry") != null:
				host.playtest_telemetry.configure(toggle.button_pressed)
		elif key == "reduced_motion":
			host.reduced_motion_enabled = toggle.button_pressed
			if host.attack_feedback != null:
				host.attack_feedback.reduced_motion = toggle.button_pressed
			if host.combat_vfx != null:
				host.combat_vfx.reduced_motion = toggle.button_pressed
			TerrainMaterials.set_reduced_motion(toggle.button_pressed)
		elif not src_key.is_empty():
			var source: Variant = host._source_presentation_toggle(src_key)
			if source != null: source.button_pressed = toggle.button_pressed
	if palette_changed or host.has_method("_apply_unified_theme"):
		host._apply_unified_theme()
	var audio_mgr: Variant = host.get("audio_manager")
	if audio_mgr != null:
		for bus_name: String in host.settings_audio_sliders:
			audio_mgr.set_bus_volume(bus_name, float(host.settings_audio_sliders[bus_name].value) / 100.0)
		for bus_name: String in host.settings_audio_mutes:
			audio_mgr.set_bus_muted(bus_name, bool(host.settings_audio_mutes[bus_name].button_pressed))
		if host.combat_audio_toggle != null:
			audio_mgr.combat_cues_enabled = host.combat_audio_toggle.button_pressed
	host._apply_control_bindings(validated_bindings)
	host._capture_applied_display()
	var save_error: Variant = host._save_ui_preferences()
	if save_error == OK: host.control_settings_warning = ""
	_refresh_localized_surfaces(host)
	host.settings_notice.text = UiText.t("UI_SETTINGS_APPLIED_SAVED", "Applied and saved on this computer.") if save_error == OK else "Applied, but local preferences could not be saved (%s)." % error_string(save_error)
	host._layout_ui()
	host._layout_tactical_overlay()

static func revert_ui_preferences(host) -> void:
	if host.applied_display_settings.is_empty(): return
	host._cancel_binding_capture()
	var window: Window = host.get_window()
	window.mode = int(host.applied_display_settings.mode)
	window.size = host.applied_display_settings.size
	window.content_scale_factor = float(host._supported_ui_scale_percent(host.applied_display_settings.get("ui_scale_percent", 100))) / 100.0
	UiText.set_locale(str(host.applied_display_settings.get("locale", UiText.DEFAULT_LOCALE)))
	UiTokens.set_player_palette(str(host.applied_display_settings.get("player_palette", UiTokens.PALETTE_BLUE_RED)))
	UiTokens.set_text_scale(float(host.applied_display_settings.get("text_scale_percent", 100)) / 100.0)
	host.board_theme_override = str(host.applied_display_settings.get("board_theme_override", "match_default"))
	for key: String in host.settings_toggles:
		var toggle: CheckButton = host.settings_toggles[key]
		var src_key := str(toggle.get_meta("source_key", ""))
		var default_checked := key not in ["reduced_motion", "high_contrast", "playtest_telemetry"]
		var pressed: bool = bool(host.applied_display_settings.presentation.get(key, default_checked))
		toggle.set_pressed_no_signal(pressed)
		if key == "confirm_end_phase":
			host.end_phase_confirm_disabled = not pressed
		elif key == "high_contrast":
			UiTokens.high_contrast_borders = pressed
		elif key == "terrain_decorations":
			host.terrain_decorations_enabled = pressed
		elif key == "playtest_telemetry":
			host.playtest_telemetry_enabled = pressed
			if host.get("playtest_telemetry") != null:
				host.playtest_telemetry.configure(pressed)
		elif key == "reduced_motion":
			host.reduced_motion_enabled = pressed
			if host.attack_feedback != null: host.attack_feedback.reduced_motion = pressed
			if host.combat_vfx != null: host.combat_vfx.reduced_motion = pressed
			TerrainMaterials.set_reduced_motion(pressed)
		elif not src_key.is_empty():
			var source: Variant = host._source_presentation_toggle(src_key)
			if source != null: source.button_pressed = pressed
	if host.has_method("_apply_unified_theme"):
		host._apply_unified_theme()
	if host.applied_display_settings.has("audio") and host.get("audio_manager") != null:
		host.audio_manager.apply_settings(host.applied_display_settings.audio)
	host._apply_control_bindings(host.applied_display_settings.get("controls", host.DEFAULT_CONTROL_BINDINGS))
	host._sync_settings_from_applied()
	_refresh_localized_surfaces(host)
	host.settings_notice.text = UiText.t("UI_SETTINGS_REVERTED", "Reverted to the last applied preferences.")
	if not host.control_settings_warning.is_empty():
		host.settings_notice.text += " " + host.control_settings_warning
	host._layout_ui()
	host._layout_tactical_overlay()

static func save_ui_preferences(host) -> Error:
	host.screen_settings.set_value("display", "mode", int(host.get_window().mode))
	host.screen_settings.set_value("display", "width", host.get_window().size.x)
	host.screen_settings.set_value("display", "height", host.get_window().size.y)
	var ui_scale_percent: Variant = host._supported_ui_scale_percent(int(round(host.get_window().content_scale_factor * 100.0)))
	host.screen_settings.set_value("display", "ui_scale_percent", ui_scale_percent)
	host.screen_settings.set_value("display", "locale", UiText.current_locale())
	host.screen_settings.set_value("accessibility", "player_palette", UiTokens.player_palette_id)
	host.screen_settings.set_value("accessibility", "text_scale_percent", int(round(UiTokens.text_scale * 100.0)))
	host.screen_settings.set_value("accessibility", "high_contrast", UiTokens.high_contrast_borders)
	host.screen_settings.set_value("gameplay", "skip_end_phase_confirm", bool(host.get("end_phase_confirm_disabled")))
	var presentation: Dictionary = {}
	for key: String in host.settings_toggles: presentation[key] = bool(host.settings_toggles[key].button_pressed)
	host.screen_settings.set_value("presentation", "options", presentation)
	host.screen_settings.set_value("presentation", "combat_speed", host.combat_tray.speed.selected)
	host.screen_settings.set_value("presentation", "reduced_motion", bool(host.get("reduced_motion_enabled")))
	host.screen_settings.set_value("presentation", "board_theme_override", str(host.get("board_theme_override") if host.get("board_theme_override") != null else "match_default"))
	host.screen_settings.set_value("presentation", "terrain_decorations", bool(host.get("terrain_decorations_enabled")) if host.get("terrain_decorations_enabled") != null else true)
	var audio_mgr: Variant = host.get("audio_manager")
	if audio_mgr != null:
		var audio_cfg: Dictionary = audio_mgr.export_settings()
		host.screen_settings.set_value("audio", "volumes", audio_cfg.get("volumes", {}))
		host.screen_settings.set_value("audio", "mutes", audio_cfg.get("mutes", {}))
	host.screen_settings.set_value("controls", "bindings", host._read_control_bindings_from_input_map())
	return host.screen_settings.save(host.ui_preferences_path)

static func load_ui_preferences(host) -> void:
	if host.screen_settings.load(host.ui_preferences_path) != OK:
		UiText.set_locale(UiText.DEFAULT_LOCALE)
		return
	var saved_locale: Variant = host.screen_settings.get_value("display", "locale", UiText.DEFAULT_LOCALE)
	UiText.set_locale(str(saved_locale) if saved_locale is String else UiText.DEFAULT_LOCALE)
	UiTokens.set_player_palette(str(host.screen_settings.get_value("accessibility", "player_palette", UiTokens.PALETTE_BLUE_RED)))
	UiTokens.set_text_scale(float(host.screen_settings.get_value("accessibility", "text_scale_percent", 100)) / 100.0)
	UiTokens.high_contrast_borders = bool(host.screen_settings.get_value("accessibility", "high_contrast", false))
	host.end_phase_confirm_disabled = bool(host.screen_settings.get_value("gameplay", "skip_end_phase_confirm", false))
	var saved_speed: Variant = host.screen_settings.get_value("presentation", "combat_speed", 0)
	var speed_index := int(saved_speed) if typeof(saved_speed) == TYPE_INT else 0
	host.combat_tray.speed.select(clampi(speed_index, 0, 2))
	var window: Window = host.get_window()
	var mode_value: Variant = host.screen_settings.get_value("display", "mode", Window.MODE_WINDOWED)
	window.mode = host._supported_display_mode(mode_value)
	var saved_scale: Variant = host.screen_settings.get_value("display", "ui_scale_percent", 100)
	var scale_percent: Variant = host._supported_ui_scale_percent(saved_scale)
	window.content_scale_factor = float(scale_percent) / 100.0
	var saved_width: Variant = host.screen_settings.get_value("display", "width", window.size.x)
	var saved_height: Variant = host.screen_settings.get_value("display", "height", window.size.y)
	var current_size: Variant = window.size if window.size in host._display_resolution_choices() else Vector2i(1280, 800)
	var saved_size: Vector2i = current_size
	if typeof(saved_width) == TYPE_INT and typeof(saved_height) == TYPE_INT:
		var requested_size := Vector2i(int(saved_width), int(saved_height))
		if requested_size in host._display_resolution_choices(): saved_size = requested_size
	if window.mode == Window.MODE_WINDOWED: window.size = saved_size
	if host.ui_scale_picker != null:
		host.ui_scale_picker.select(maxi(0, host.ui_scale_picker.get_item_index(scale_percent)))
	if host.language_picker != null:
		for index in range(host.language_picker.item_count):
			if str(host.language_picker.get_item_metadata(index)) == UiText.current_locale():
				host.language_picker.select(index)
				break
	var saved_reduced: Variant = host.screen_settings.get_value("presentation", "reduced_motion", false)
	host.reduced_motion_enabled = bool(saved_reduced) if typeof(saved_reduced) == TYPE_BOOL else false
	var saved_theme: Variant = host.screen_settings.get_value("presentation", "board_theme_override", "match_default")
	host.board_theme_override = str(saved_theme) if saved_theme is String else "match_default"
	var saved_deco: Variant = host.screen_settings.get_value("presentation", "terrain_decorations", true)
	host.terrain_decorations_enabled = bool(saved_deco) if typeof(saved_deco) == TYPE_BOOL else true
	if host.get("board_theme_picker") != null:
		for idx in range(host.board_theme_picker.item_count):
			if str(host.board_theme_picker.get_item_metadata(idx)) == host.board_theme_override:
				host.board_theme_picker.select(idx)
				break
	if host.attack_feedback != null: host.attack_feedback.reduced_motion = host.reduced_motion_enabled
	if host.combat_vfx != null: host.combat_vfx.reduced_motion = host.reduced_motion_enabled
	TerrainMaterials.set_reduced_motion(host.reduced_motion_enabled)
	var saved_presentation: Variant = host.screen_settings.get_value("presentation", "options", {})
	var presentation: Dictionary = saved_presentation if typeof(saved_presentation) == TYPE_DICTIONARY else {}
	for key: String in host.settings_toggles:
		var default_val: bool = false if key in ["reduced_motion", "playtest_telemetry"] else host.settings_toggles[key].button_pressed
		var saved_value: Variant = presentation.get(key, host.reduced_motion_enabled if key == "reduced_motion" else default_val)
		var pressed: bool = bool(saved_value) if typeof(saved_value) == TYPE_BOOL else default_val
		host.settings_toggles[key].set_pressed_no_signal(pressed)
		var src_key := str(host.settings_toggles[key].get_meta("source_key", ""))
		if key == "reduced_motion":
			host.reduced_motion_enabled = pressed
		elif key == "terrain_decorations":
			host.terrain_decorations_enabled = pressed
		elif key == "playtest_telemetry":
			host.playtest_telemetry_enabled = pressed
			if host.get("playtest_telemetry") != null:
				host.playtest_telemetry.configure(pressed)
		elif not src_key.is_empty():
			var source: Variant = host._source_presentation_toggle(src_key)
			if source != null: source.button_pressed = pressed
	var audio_mgr: Variant = host.get("audio_manager")
	if audio_mgr != null:
		var vols: Variant = host.screen_settings.get_value("audio", "volumes", {})
		var mutes: Variant = host.screen_settings.get_value("audio", "mutes", {})
		if vols is Dictionary or mutes is Dictionary:
			audio_mgr.apply_settings({
				"volumes": vols if vols is Dictionary else {},
				"mutes": mutes if mutes is Dictionary else {},
			})
		if host.combat_audio_toggle != null:
			audio_mgr.combat_cues_enabled = host.combat_audio_toggle.button_pressed
	var has_saved_bindings: Variant = host.screen_settings.has_section_key("controls", "bindings")
	var saved_bindings: Variant = host.screen_settings.get_value("controls", "bindings", host.DEFAULT_CONTROL_BINDINGS)
	var loaded_bindings: Variant = host._validated_control_bindings(saved_bindings)
	host.control_settings_warning = ""
	if has_saved_bindings and loaded_bindings.is_empty():
		host.control_settings_warning = "Saved keyboard bindings were invalid or conflicting; defaults were loaded. Apply to save them."
	host._apply_control_bindings(loaded_bindings if not loaded_bindings.is_empty() else host.DEFAULT_CONTROL_BINDINGS)
	host._capture_applied_display()
	_refresh_localized_surfaces(host)
