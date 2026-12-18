extends RefCounted
## One-shot UI construction extracted from main.gd.
## The host is the main scene node; every control and handler stays owned by it.
const ClassicBattlesDialog = preload("res://scripts/ui/classic_battles_dialog.gd")
const UiText = preload("res://scripts/ui/ui_text.gd")

static func build(host) -> void:
	var layer := CanvasLayer.new()
	host.add_child(layer)
	var WorkspaceTheme := preload("res://scripts/ui/workspace_theme.gd")
	var panel := PanelContainer.new()
	host.sidebar_panel = panel
	panel.position = Vector2(16, 16)
	panel.custom_minimum_size = Vector2(384, 0)
	panel.theme = host.UiTheme.build()
	panel.add_theme_stylebox_override("panel", host.UiTheme.make_box(host.UiTokens.SURFACE_BASE, host.UiTokens.border_default(), host.UiTokens.RADIUS_LG, 1, 14.0, 12.0, 12))
	layer.add_child(panel)
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 10)
	panel.add_child(margin)
	var header := VBoxContainer.new()
	header.add_theme_constant_override("separation", 8)
	margin.add_child(header)
	host.sidebar_title = Label.new()
	host.sidebar_title.text = "MATCH CONTROLS"
	host.UiTheme.apply_display_font(host.sidebar_title, 22, true)
	header.add_child(host.sidebar_title)
	host.home_nav_button = host._button(header, "Return to title screen", host._open_home, "menu")
	host.home_nav_button.custom_minimum_size.y = 34
	host.combat_hud = host.CombatHud.new()
	layer.add_child(host.combat_hud)
	host.marquee_overlay = preload("res://scripts/ui/marquee_selection_overlay.gd").new()
	layer.add_child(host.marquee_overlay)
	layer.move_child(host.marquee_overlay, 0)
	host.decision_label = host.combat_hud.decision_label
	host.objective_summary = host.combat_hud.objective_label
	host.combat_hud.menu_requested.connect(host._open_home)
	host.combat_hud.focus_requested.connect(host._focus_selected_unit)
	host.combat_hud.overview_requested.connect(host._focus_board_overview)
	host.combat_hud.active_action_requested.connect(host._focus_active_action)
	host.combat_hud.tools_opening.connect(func():
		host.combat_hud.active_action_available = not host._decision_camera_subject().get("models", []).is_empty()
	)
	host.combat_hud.side_requested.connect(host._look_from_player_side)
	host.combat_hud.army_requested.connect(host._show_army_panel)
	host.combat_hud.help_requested.connect(host._open_help_screen)
	host.combat_hud.diagnostics_requested.connect(host._open_match_diagnostics)
	host.combat_hud.datasheet_requested.connect(host._open_selected_datasheet)
	host.combat_hud.history_requested.connect(host._open_history_screen)
	host.combat_hud.mission_requested.connect(host._open_mission_overview)
	host.combat_hud.command_panel_requested.connect(host._toggle_command_panel)
	host.combat_hud.tape_toggled.connect(func():
		host.tabletop_aids.tape_active = host.combat_hud.tape_active
		if not host.tabletop_aids.tape_active: host.tabletop_aids.clear_tape()
	)
	host.combat_hud.screening_rings_toggled.connect(func():
		host.tabletop_aids.show_screening_rings = host.combat_hud.screening_rings_active
		host.tabletop_aids.sync_rings(host.state, host.selected)
	)
	host.combat_hud.threat_rings_toggled.connect(func():
		host.tabletop_aids.show_threat_rings = host.combat_hud.threat_rings_active
		host.tabletop_aids.sync_rings(host.state, host.selected)
	)
	host.combat_hud.los_checker_toggled.connect(func():
		host.tabletop_aids.los_checker_active = host.combat_hud.los_checker_active
		if not host.tabletop_aids.los_checker_active: host.tabletop_aids.clear_los()
	)
	host.combat_hud.mission_zones_toggled.connect(func():
		host.tabletop_aids.show_mission_zones = host.combat_hud.mission_zones_active
		host.tabletop_aids.sync_mission_zones(host.state)
	)
	host.combat_hud.chat_requested.connect(func():
		if host.m11_session != null: host.m11_session.open_chat_screen(host)
	)
	host.combat_hud.ping_mode_toggled.connect(func():
		if host.m11_session != null: host.m11_session.toggle_ping_mode(host)
	)
	host.combat_hud.yield_mode_cycled.connect(func():
		host._cycle_yield_mode()
	)
	host.combat_hud.seat_yield_mode_cycled.connect(func(player: int):
		host._cycle_yield_mode(player)
	)
	host.match_tabs = TabContainer.new()
	host.match_tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	header.add_child(host.match_tabs)
	host.match_tabs.tab_changed.connect(func(tab: int):
		var tab_ctrl: Control = host.match_tabs.get_tab_control(tab)
		if (tab_ctrl != null and tab_ctrl == host.models_scroll) or (tab == 2 and tab_ctrl != null and tab_ctrl == host.workshop_scroll):
			if host.workshop_scroll != null:
				# workshop_scroll is reparented into the tactical overlay while
				# the Army Workshop screen is open; only query its tab index
				# while it is still a direct TabContainer child.
				var w_idx := -1
				if host.workshop_scroll.get_parent() == host.match_tabs:
					w_idx = host.match_tabs.get_tab_idx_from_control(host.workshop_scroll)
				if w_idx >= 0:
					host.match_tabs.set_tab_hidden(w_idx, false)
					if host.match_tabs.current_tab != w_idx:
						host.match_tabs.current_tab = w_idx
			if host.workshop_tabs != null:
				host.workshop_tabs.current_tab = 1
			host._layout_ui()
			return
		if tab != 1: host.attack_feedback.clear()
		host._layout_ui()
		if tab == 1 and not host.action_groups.is_empty(): host._refresh()
	)
	var setup: Variant = host._scroll_column(host.match_tabs, "New match")
	host.new_match_scroll = setup.get_parent() as ScrollContainer
	host.match_tabs.set_tab_title(0, "New match")
	setup.add_theme_constant_override("separation", 12)
	var column: Variant = host._scroll_column(host.match_tabs, "Play")
	host.match_result_panel = preload("res://scripts/ui/match_result_panel.gd").new()
	host.match_result_panel.visible = false
	column.add_child(host.match_result_panel)
	host.match_result_panel.rematch_requested.connect(func(): host._rematch_local())
	host.match_result_panel.copy_requested.connect(host._copy_final_result)
	host.match_result_panel.save_requested.connect(func(): host._save_final_result())
	host.match_result_panel.export_replay_requested.connect(func(): host._export_match_replay())
	host.match_result_panel.menu_requested.connect(host._open_home)
	host.match_result_panel.folder_requested.connect(host._open_result_folder)
	host.gameplay_scroll = column.get_parent() as ScrollContainer
	var models: Variant = host._scroll_column(host.match_tabs, "Models")
	host.models_scroll = models.get_parent() as ScrollContainer
	host.match_tabs.set_tab_title(2, "Models / Import")
	host.model_imports = host.ModelImports.new()
	host.model_imports.preview_motion_enabled = host._board_motion_enabled
	host.model_imports.selected_definition = func():
		if host.combat_enabled and host.state.units.has(host.selected):
			return str(host.state.units[host.selected].get("definition_id", ""))
		if host.army_builder != null and not host.army_builder.preview_entry.is_empty(): return str(host.army_builder.preview_entry.unit_id)
		return str(host.state.units[host.selected].get("definition_id", "")) if host.state.units.has(host.selected) else ""
	host.model_imports.selected_radius = func():
		if host.combat_enabled and host.state.units.has(host.selected):
			return float(host.state.units[host.selected].radius)
		if host.army_builder != null and not host.army_builder.preview_entry.is_empty(): return 0.0
		return float(host.state.units[host.selected].radius) if host.state.units.has(host.selected) else 0.0
	host.model_imports.selected_label = func():
		if host.combat_enabled and host.state.units.has(host.selected):
			return host._model_role_label(host.selected)
		return str(host.army_builder.preview_entry.name) if host.army_builder != null and not host.army_builder.preview_entry.is_empty() else host.model_imports._definition()
	host.model_imports.mappings_changed.connect(func():
		host._spawn_pieces()
		if host.army_builder != null and not host.army_builder.preview_entry.is_empty(): host.army_builder._preview_entry(host.army_builder.preview_entry, host.army_builder.preview_slot)
		host._refresh()
	)
	models.add_child(host.model_imports)
	var armies: Variant = host._scroll_column(host.match_tabs, "Armies")
	host.workshop_scroll = armies.get_parent() as ScrollContainer
	host.army_builder = host.ArmyBuilder.new()
	host.army_builder.model_imports = host.model_imports
	host.army_builder.is_auto_download_enabled = func() -> bool:
		return host.auto_models != null and host.auto_models.button_pressed
	host.model_imports.variants_changed.connect(func(_definition: String):
		host.army_builder._render_visual_slots()
		if not host.army_builder.preview_entry.is_empty(): host.army_builder._preview_entry(host.army_builder.preview_entry, host.army_builder.preview_slot)
		host._spawn_pieces()
		host._refresh()
	)
	host.model_imports.automatic_status.connect(host._model_preparation_status)
	host.model_imports.automatic_finished.connect(host._model_preparation_finished)
	host.model_imports.automatic_cancelled.connect(host._model_preparation_cancelled)
	armies.add_child(host.army_builder)
	host.match_tabs.set_tab_title(3, "Army & Models")
	host.match_tabs.set_tab_hidden(2, true)
	var workshop_header := HBoxContainer.new()
	armies.add_child(workshop_header)
	workshop_header.visible = false
	armies.move_child(workshop_header, 0)
	host._button(workshop_header, "← Return to menu", host._close_tactical_screen, "close")
	host.workshop_tabs = TabContainer.new()
	host.workshop_tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	armies.add_child(host.workshop_tabs)
	host.workshop_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	host.workshop_tabs.tab_changed.connect(func(index: int):
		host.workshop_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO if index == 1 or not host.army_builder.editor.visible else ScrollContainer.SCROLL_MODE_DISABLED
		if index == 1 and host.model_imports != null and host.model_imports.has_method("refresh_browser_context"):
			host.model_imports.refresh_browser_context()
	)
	host.army_builder.editor.visibility_changed.connect(func(): host.workshop_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED if host.army_builder.editor.visible and host.workshop_tabs.current_tab == 0 else ScrollContainer.SCROLL_MODE_AUTO)
	var roster_page := VBoxContainer.new()
	roster_page.name = "Armies"
	roster_page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	roster_page.size_flags_vertical = Control.SIZE_EXPAND_FILL
	armies.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	armies.size_flags_vertical = Control.SIZE_EXPAND_FILL
	host.workshop_tabs.add_child(roster_page)
	host.army_builder.reparent(roster_page)
	var import_page := VBoxContainer.new()
	import_page.name = "Miniatures & import"
	import_page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	import_page.size_flags_vertical = Control.SIZE_EXPAND_FILL
	host.workshop_tabs.add_child(import_page)
	host.model_imports.reparent(import_page)
	host.model_imports.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	host.model_imports.size_flags_vertical = Control.SIZE_EXPAND_FILL
	host.model_imports.custom_minimum_size.x = 0
	host.model_imports.linked_unit_requested.connect(func(): host.workshop_tabs.current_tab = 0)
	host.model_imports.has_roster_context = func(): return not host.army_builder.preview_entry.is_empty()
	host.model_imports.saved_army_definitions = func() -> Array[String]:
		var seen: Dictionary = {}
		var defs: Array[String] = []
		if host.army_builder != null and host.army_builder.store != null:
			var profile: Dictionary = host.army_builder.store.active()
			for list_val: Variant in profile.get("lists", []):
				if not list_val is Dictionary: continue
				for entry_val: Variant in (list_val as Dictionary).get("entries", []):
					if not entry_val is Dictionary: continue
					var uid := str((entry_val as Dictionary).get("unit_id", "")).strip_edges()
					if not uid.is_empty() and not seen.has(uid):
						seen[uid] = true
						defs.append(uid)
		if host.army_builder != null and host.army_builder.draft is Dictionary:
			for draft_val: Variant in host.army_builder.draft.get("entries", []):
				if not draft_val is Dictionary: continue
				var uid := str((draft_val as Dictionary).get("unit_id", "")).strip_edges()
				if not uid.is_empty() and not seen.has(uid):
					seen[uid] = true
					defs.append(uid)
		return defs
	host.army_builder.library_changed.connect(func():
		if host.model_imports != null and host.model_imports.has_method("refresh_browser_context"):
			host.model_imports.refresh_browser_context()
	)
	host.model_imports.refresh_browser_context()
	host.army_builder.import_requested.connect(func(): host.workshop_tabs.current_tab = 1)
	host.army_builder.new_match_requested.connect(host._open_new_match_workspace)
	var history: Variant = host._scroll_column(host.match_tabs, "History")
	history.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var tools: Variant = host._scroll_column(host.match_tabs, "Tools")
	host.tools_scroll = tools.get_parent() as ScrollContainer
	var showcase_card: Variant = host.MainScreenFlow.setup_section(host, tools, "MODEL SHOWCASE", "Review the current Space Marine miniature catalog on two sides of a table.")
	var showcase_description := Label.new()
	showcase_description.text = "Prepare all 161 standard Space Marine datasheets, then inspect one representative miniature per datasheet for Player 1 and Player 2. Visual preview only; this does not create a playable or rules-legal army."
	showcase_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	showcase_card.add_child(showcase_description)
	host.showcase_button = host._button(showcase_card, "Prepare all 161 models and open the table", host._start_model_showcase, "miniatures")
	host.showcase_button.custom_minimum_size.y = 42
	var open_cached_showcase: Variant = host._button(showcase_card, "Open table with models already downloaded", host._open_model_showcase)
	open_cached_showcase.tooltip_text = "Opens the table without starting any downloads. Models not already prepared are marked."
	host.showcase_cancel_button = host._button(showcase_card, "Cancel model preparation", host._cancel_model_showcase_preparation)
	host.showcase_cancel_button.visible = false
	host.showcase_progress = ProgressBar.new()
	host.showcase_progress.min_value = 0.0
	host.showcase_progress.max_value = 161.0
	host.showcase_progress.show_percentage = true
	host.showcase_progress.visible = false
	showcase_card.add_child(host.showcase_progress)
	host.showcase_status = Label.new()
	host.showcase_status.text = "Models are prepared only after you press the button. Existing valid downloads are reused."
	host.showcase_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	showcase_card.add_child(host.showcase_status)
	host.history_scroll = history.get_parent() as ScrollContainer
	host.history_panel = host.MatchHistoryPanel.new()
	host.history_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	history.add_child(host.history_panel)
	host.history_panel.page_requested.connect(host._history_page)
	host.history_panel.export_replay_requested.connect(func(): host._export_match_replay())
	host.history_panel.watch_replay_requested.connect(func(): host._watch_latest_replay())
	host.history_panel.visibility_changed.connect(func():
		if host.history_panel.is_visible_in_tree() and host.tactical_overlay != null and host.tactical_overlay.visible: host._history_page(-1))
	host.army_builder.library_changed.connect(host._refresh_army_choices)
	var lobby_cols := HBoxContainer.new()
	lobby_cols.name = "LobbyColumns"
	lobby_cols.add_theme_constant_override(&"separation", 16)
	lobby_cols.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	setup.add_child(lobby_cols)
	var lobby_left := VBoxContainer.new()
	lobby_left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lobby_left.add_theme_constant_override(&"separation", 12)
	lobby_cols.add_child(lobby_left)
	var lobby_right := VBoxContainer.new()
	lobby_right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lobby_right.add_theme_constant_override(&"separation", 12)
	lobby_cols.add_child(lobby_right)
	var overview: Variant = host.MainScreenFlow.setup_section(host, lobby_right, "TACTICAL TRAINING", "Jump into a guided tabletop training battle right away.")
	host.scope_label = Label.new()
	host.scope_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(host.scope_label)
	var guided_intro := Label.new()
	guided_intro.text = "Gladius tactical training • Captain, Intercessors & Hellblasters vs Chaplain, Assault Intercessors & Bladeguard. Contextual tips enabled; local ForceOrg sculpts prepare automatically."
	guided_intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	overview.add_child(guided_intro)
	host.training_swap_choice = CheckBox.new()
	host.training_swap_choice.text = "Swap training sides (Player 1: Close Assault)"
	overview.add_child(host.training_swap_choice)
	host.training_swap_choice.toggled.connect(host._set_training_swap)
	var guided_start: Button = host._button(overview, "Start tactical training", host._start_guided_first_session, "start_training")
	host.tactical_start_button = guided_start
	guided_start.custom_minimum_size.y = 42
	guided_start.tooltip_text = "Free play with contextual tips, current unit abilities and Core/Gladius stratagems. Selected ForceOrg visuals, including matched Intercessor Sergeant loadouts, prepare locally before play. You control both players locally. Review list points below; full army legality and competitive balance are not certified."
	host.UiTheme.apply_primary(guided_start)
	var local_match: Variant = host.MainScreenFlow.setup_section(host, lobby_left, "LOCAL MATCH · SAVED ARMIES", "Choose both sides from your consolidated lists, then launch Quick or Configured rules.")
	for owner in [1, 2]:
		var owner_row := HBoxContainer.new()
		owner_row.add_theme_constant_override("separation", 8)
		local_match.add_child(owner_row)
		var pal: Dictionary = host.UiTokens.player_theme(owner)
		var owner_label := Label.new()
		owner_label.text = "Player %d" % owner
		owner_label.custom_minimum_size.x = 64
		host.UiTheme.apply_text_style(owner_label, host.UiTokens.TEXT_CAPTION, "semibold", pal.bright)
		owner_row.add_child(owner_label)
		var picker := OptionButton.new()
		picker.fit_to_longest_item = false
		picker.clip_text = true
		picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		picker.custom_minimum_size.x = 220
		owner_row.add_child(picker)
		host.saved_army_pickers[owner] = picker
		picker.item_selected.connect(func(_index: int): host._review_saved_armies())
		var det_picker := OptionButton.new()
		det_picker.fit_to_longest_item = false
		det_picker.clip_text = true
		det_picker.visible = false
		det_picker.custom_minimum_size.x = 165
		det_picker.tooltip_text = "Select the implemented detachment for this saved list's faction."
		owner_row.add_child(det_picker)
		host.faction_detachment_pickers[owner] = det_picker
		det_picker.item_selected.connect(func(_index: int): host._review_saved_armies())
		var model_status := Label.new()
		model_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		host.UiTheme.apply_text_style(model_status, host.UiTokens.TEXT_CAPTION, "regular", host.UiTokens.INK_SECONDARY)
		model_status.tooltip_text = "Local links describe this computer only. Preview validates files; a saved link does not guarantee that the asset is still available. Missing visuals use placeholders."
		local_match.add_child(model_status)
		host.saved_army_model_status[owner] = model_status
	var local_summary := Label.new()
	local_summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	local_match.add_child(local_summary)
	host.saved_army_review = local_summary
	if host.m11_session != null:
		host.m11_session.build_solo_ai_toggle(host, local_match)
	var browse_classic_button: Button = host._button(local_match, UiText.t("UI_CLASSIC_BROWSE", "Browse Classic Battles & Starters…"), Callable(host, "_open_classic_battles_dialog").bind(0, ""), "guide")
	browse_classic_button.name = "BrowseClassicBattlesButton"
	browse_classic_button.tooltip_text = UiText.t("UI_CLASSIC_BROWSE_TOOLTIP", "Launch a curated starter skirmish or classic incursion battle, or assign any faction formation to a player.")
	browse_classic_button.custom_minimum_size.y = 38
	host.classic_battles_browse_button = browse_classic_button
	var local_launch_buttons := HBoxContainer.new()
	local_launch_buttons.add_theme_constant_override("separation", 8)
	local_match.add_child(local_launch_buttons)
	host.saved_army_quick_button = host._button(local_launch_buttons, "Quick Match", host._start_quick_match, "play")
	host.saved_army_quick_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	host.saved_army_quick_button.custom_minimum_size.y = 42
	host.saved_army_quick_button.tooltip_text = "Use the selected current-catalog armies, saved Warlords and attachments, implemented current unit abilities, default terrain, and no optional mission or training modules. Local partial-rules support; full army legality is not certified."
	host.saved_army_start_button = host._button(local_launch_buttons, "Start configured match", host._start_saved_match, "play")
	host.saved_army_start_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	host.saved_army_start_button.custom_minimum_size.y = 42
	host.UiTheme.apply_primary(host.saved_army_start_button)
	host.local_match_status = Label.new()
	host.local_match_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.local_match_status.text = "Choose two current-catalog lists to review this match."
	local_match.add_child(host.local_match_status)
	host.saved_army_details_button = host._button(local_match, "Review readiness details", host._toggle_saved_army_details, "inspect")
	host.saved_army_details_button.custom_minimum_size.y = 34
	host.saved_army_details = Label.new()
	host.saved_army_details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.UiTheme.apply_text_style(host.saved_army_details, host.UiTokens.TEXT_CAPTION, "regular", host.UiTokens.INK_SECONDARY)
	host.saved_army_details.visible = false
	local_match.add_child(host.saved_army_details)
	host.saved_army_review_button = host._button(local_match, "Open Army Workshop", host._open_saved_army_workshop, "edit")
	host.saved_army_review_button.visible = false
	host.saved_army_review_button.tooltip_text = "Open the Army Workshop to correct the selected saved list, then return to this match setup."
	host.local_match_preparation_caption = Label.new()
	host.local_match_preparation_caption.text = "Selected miniatures · preparation starts before launch"
	host.UiTheme.apply_text_style(host.local_match_preparation_caption, host.UiTokens.TEXT_CAPTION, "regular", host.UiTokens.INK_SECONDARY)
	host.local_match_preparation_caption.visible = false
	local_match.add_child(host.local_match_preparation_caption)
	host.local_match_preparation_progress = ProgressBar.new()
	host.local_match_preparation_progress.min_value = 0.0
	host.local_match_preparation_progress.max_value = 1.0
	host.local_match_preparation_progress.show_percentage = false
	host.local_match_preparation_progress.custom_minimum_size.y = 10
	host.local_match_preparation_progress.add_theme_stylebox_override("background", host._preparation_progress_style(host.UiTokens.SURFACE_WELL))
	host.local_match_preparation_progress.add_theme_stylebox_override("fill", host._preparation_progress_style(host.UiTokens.GOLD))
	host.local_match_preparation_progress.visible = false
	local_match.add_child(host.local_match_preparation_progress)
	var launch: Variant = host.MainScreenFlow.make_setup_foldout(host, lobby_right, "More ways to play", "Local training modes with different levels of setup and rules scope.")
	var network: Variant = host.MainScreenFlow.make_setup_foldout(host, lobby_left, "Play over LAN", "Use the lists selected above, accept the training scope, then Host or Join.")
	var lan_panel: Control = preload("res://scripts/ui/lan_connection_panel.gd").new()
	network.add_child(lan_panel)
	host.lan_panel = lan_panel
	host.address = lan_panel.address_input
	host.host_button = lan_panel.host_button
	host.join_button = lan_panel.join_button
	lan_panel.host_requested.connect(host._host)
	lan_panel.join_requested.connect(host._join)
	lan_panel.spectate_requested.connect(func():
		if host.m11_session != null: host.m11_session.join_as_spectator(host)
	)
	lan_panel.discovery_refresh_requested.connect(func():
		if host.m11_session != null: host.m11_session.scan_lan_hosts(host)
	)
	lan_panel.clock_preset_changed.connect(func(minutes: float):
		if host.m11_session != null: host.m11_session.set_clock_preset(host, minutes)
	)
	lan_panel.online_host_requested.connect(host._host_online)
	lan_panel.online_join_requested.connect(host._join_online)
	lan_panel.online_spectate_requested.connect(host._spectate_online)
	lan_panel.online_cancel_requested.connect(host._cancel_online)
	if host.network_extensions != null:
		host.network_extensions.online_status_changed.connect(func(state: String, detail: String):
			if host.lan_panel != null:
				host.lan_panel.apply_online_status(state, detail)
				if state == "retrying_relay" or state == "punching" or state == "punching_relay":
					host.status.text = detail
		)
		host.network_extensions.online_room_ready.connect(func(oid: String):
			if host.lan_panel != null:
				host.lan_panel.apply_online_room(oid)
				host.lan_panel.set_online_connecting(false)
				host.lan_panel.apply_online_status("room_ready", "Room code ready: %s" % oid)
			host.status.text = "Online room %s registered. Share the room code." % oid
		)
		host.network_extensions.online_transport_mode_changed.connect(func(transport_mode: String):
			if host.lan_panel != null:
				host.lan_panel.set_online_transport_mode(transport_mode)
		)
		host.network_extensions.online_failed.connect(func(reason: String):
			host.status.text = reason
			if host.lan_panel != null:
				host.lan_panel.set_online_connecting(false)
				host.lan_panel.apply_online_status("failed", reason)
		)
	var recovery: Variant = host.MainScreenFlow.make_setup_foldout(host, lobby_right, "Resume a match", "Save or continue a match on this computer.")
	host._button(recovery, "Save match now", host._save_match, "save")
	host._button(recovery, "Resume last match locally", host._load_match, "load")
	host._button(recovery, "Resume last match as LAN host", func(): host._load_match(true), "host")
	var advanced: Variant = host.MainScreenFlow.make_setup_foldout(host, lobby_right, "Advanced match options", "Optional rules for the next match. In LAN games, both players must choose the same options.")
	host.defender_choice = CheckBox.new()
	host.defender_choice.text = "Next match: defender chooses damage recipients"
	advanced.add_child(host.defender_choice)
	host.equipment_choice = CheckBox.new()
	host.equipment_choice.text = "Next match: varied training equipment"
	advanced.add_child(host.equipment_choice)
	host.checked_rosters_choice = CheckBox.new()
	host.checked_rosters_choice.text = "Next prepared match: saved Incursion rosters (legacy prices)"
	host.checked_rosters_choice.tooltip_text = "Checked Incursion setup supports Gladius or the bounded Black Templars Fist profile against Awakened Dynasty; Fist offers Take and Hold only. Existing saved rosters retain their MFM 1.6 price snapshot from 17 October and fixed loadouts. Wahapedia 11e is the rules source; implemented datasheets and effects remain partial, and full army legality is not certified."
	advanced.add_child(host.checked_rosters_choice)
	host.auto_advance_empty_phases_choice = CheckBox.new()
	host.auto_advance_empty_phases_choice.button_pressed = true
	host.auto_advance_empty_phases_choice.text = "Auto-advance empty Start of Turn / Charge / Fight / End of Turn phases"
	host.auto_advance_empty_phases_choice.tooltip_text = "Automatically skip empty Start of Turn (straight into Command), Charge when zero units can legally charge, Fight when zero units can fight (and base-locked Pile-in/Consolidation steps), and empty End of Turn steps. Never skips start-of-turn choices, reactions, Fight-start Battle-shock, coherency removals, Tactical discard, or pending decisions."
	advanced.add_child(host.auto_advance_empty_phases_choice)
	host.checked_rosters_choice.toggled.connect(func(active: bool):
		if active:
			host.official_mission_choice.button_pressed = true
			host.stratagem_choice.button_pressed = true
			host.reroll_choice.button_pressed = true
			host.attack_reroll_choice.button_pressed = true
			host.save_reroll_choice.button_pressed = true
			host.damage_reroll_choice.button_pressed = true
			host.hazard_reroll_choice.button_pressed = true
			host.count_reroll_choice.button_pressed = true
			host.escape_reroll_choice.button_pressed = true
			host._apply_official_primary_matchup_defaults()
		host._refresh_army_choices()
		host._refresh_official_layout_controls())
	host.official_mission_choice = CheckBox.new()
	host.official_mission_choice.text = "Next prepared match: Chapter Approved 2026-27 mission"
	host.official_mission_choice.tooltip_text = "11th-edition mission with one supported primary per player, Hammer and Anvil, selected Event Companion terrain and a fixed secondary pair. Checked rosters support Gladius or the bounded Black Templars Fist profile against Awakened Dynasty: Fist offers Take and Hold only; Gladius and Awakened Dynasty offer Take and Hold or Priority Assets. Primary cards default from the matchup and can be overridden directly. In local play with both defaults on, players lock choices one at a time and reveal the matchup after both lock; direct overrides and LAN setup remain visible. Ten current primary cards are implemented; current abilities are required, and reference points do not certify army legality."
	advanced.add_child(host.official_mission_choice)
	host.official_mission_choice.toggled.connect(func(active: bool):
		if active: host.unit_abilities_choice.button_pressed = true
		if active: host._apply_official_primary_matchup_defaults()
		host._refresh_setup_option_controls()
		host._refresh_official_layout_controls()
		host._review_saved_armies())
	host.official_force_disposition_heading = Label.new()
	host.official_force_disposition_heading.text = "Force Disposition · Player 1"
	host.official_force_disposition_heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	advanced.add_child(host.official_force_disposition_heading)
	host.official_force_disposition_choice_p1 = OptionButton.new()
	host._populate_official_force_disposition_choice(host.official_force_disposition_choice_p1, 1)
	host.official_force_disposition_choice_p1.item_selected.connect(func(index: int):
		host.official_force_disposition_choices[1] = str(host.official_force_disposition_choice_p1.get_item_metadata(index))
		host._apply_official_primary_matchup_defaults()
		host._refresh_force_disposition_help()
		host._refresh_primary_mission_help(1)
		host._refresh_primary_mission_help(2))
	advanced.add_child(host.official_force_disposition_choice_p1)
	host.official_force_disposition_heading_p2 = Label.new()
	host.official_force_disposition_heading_p2.text = "Force Disposition · Player 2"
	host.official_force_disposition_heading_p2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	advanced.add_child(host.official_force_disposition_heading_p2)
	host.official_force_disposition_choice_p2 = OptionButton.new()
	host._populate_official_force_disposition_choice(host.official_force_disposition_choice_p2, 2)
	host.official_force_disposition_choice_p2.item_selected.connect(func(index: int):
		host.official_force_disposition_choices[2] = str(host.official_force_disposition_choice_p2.get_item_metadata(index))
		host._apply_official_primary_matchup_defaults()
		host._refresh_force_disposition_help()
		host._refresh_primary_mission_help(1)
		host._refresh_primary_mission_help(2))
	advanced.add_child(host.official_force_disposition_choice_p2)
	host.official_force_disposition_help = Label.new()
	host.official_force_disposition_help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	advanced.add_child(host.official_force_disposition_help)
	host._refresh_force_disposition_help()
	host.official_primary_heading = Label.new()
	host.official_primary_heading.text = "11e Primary Mission · Player 1"
	host.official_primary_heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	advanced.add_child(host.official_primary_heading)
	host.official_primary_matchup_default_p1 = CheckBox.new()
	host.official_primary_matchup_default_p1.text = "Use Force Disposition matchup default"
	host.official_primary_matchup_default_p1.set_pressed_no_signal(true)
	host.official_primary_matchup_default_p1.toggled.connect(func(use_default: bool):
		host.official_primary_matchup_defaults[1] = use_default
		if use_default: host._apply_official_primary_matchup_defaults()
		host._refresh_force_disposition_help()
		host._refresh_primary_mission_help(1)
		host._refresh_official_layout_controls())
	advanced.add_child(host.official_primary_matchup_default_p1)
	host.official_primary_choice = OptionButton.new()
	for primary_id: String in host.Combat.Mission.PRIMARY_MISSIONS:
		host.official_primary_choice.add_item(str(host.Combat.Mission.PRIMARY_MISSIONS[primary_id].name))
		host.official_primary_choice.set_item_metadata(host.official_primary_choice.item_count - 1, primary_id)
	host.official_primary_choice.item_selected.connect(func(_index: int):
		host.official_primary_matchup_defaults[1] = false
		host.official_primary_matchup_default_p1.set_pressed_no_signal(false)
		host._refresh_force_disposition_help()
		host._refresh_primary_mission_help(1)
		host._refresh_official_layout_controls())
	advanced.add_child(host.official_primary_choice)
	host.official_primary_help = Label.new()
	host.official_primary_help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	advanced.add_child(host.official_primary_help)
	host.official_primary_heading_p2 = Label.new()
	host.official_primary_heading_p2.text = "11e Primary Mission · Player 2"
	host.official_primary_heading_p2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	advanced.add_child(host.official_primary_heading_p2)
	host.official_primary_matchup_default_p2 = CheckBox.new()
	host.official_primary_matchup_default_p2.text = "Use Force Disposition matchup default"
	host.official_primary_matchup_default_p2.set_pressed_no_signal(true)
	host.official_primary_matchup_default_p2.toggled.connect(func(use_default: bool):
		host.official_primary_matchup_defaults[2] = use_default
		if use_default: host._apply_official_primary_matchup_defaults()
		host._refresh_force_disposition_help()
		host._refresh_primary_mission_help(2)
		host._refresh_official_layout_controls())
	advanced.add_child(host.official_primary_matchup_default_p2)
	host.official_primary_choice_p2 = OptionButton.new()
	for primary_id: String in host.Combat.Mission.PRIMARY_MISSIONS:
		host.official_primary_choice_p2.add_item(str(host.Combat.Mission.PRIMARY_MISSIONS[primary_id].name))
		host.official_primary_choice_p2.set_item_metadata(host.official_primary_choice_p2.item_count - 1, primary_id)
	host.official_primary_choice_p2.item_selected.connect(func(_index: int):
		host.official_primary_matchup_defaults[2] = false
		host.official_primary_matchup_default_p2.set_pressed_no_signal(false)
		host._refresh_force_disposition_help()
		host._refresh_primary_mission_help(2)
		host._refresh_official_layout_controls())
	advanced.add_child(host.official_primary_choice_p2)
	host.official_primary_help_p2 = Label.new()
	host.official_primary_help_p2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	advanced.add_child(host.official_primary_help_p2)
	host._refresh_primary_mission_help(1)
	host._refresh_primary_mission_help(2)
	host.official_secondary_heading = Label.new()
	host.official_secondary_heading.text = "11e Secondary Missions"
	host.official_secondary_heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	advanced.add_child(host.official_secondary_heading)
	var secondary_mode_choice := OptionButton.new()
	secondary_mode_choice.add_item("Fixed Missions (2 chosen cards)")
	secondary_mode_choice.set_item_metadata(0, "fixed")
	secondary_mode_choice.add_item("Tactical Missions (Shuffled Deck)")
	secondary_mode_choice.set_item_metadata(1, "tactical")
	secondary_mode_choice.select(0)
	secondary_mode_choice.item_selected.connect(func(_index: int):
		host._refresh_secondary_mission_help()
		host._refresh_official_layout_controls())
	advanced.add_child(secondary_mode_choice)
	host.official_mission_ui["secondary_mode_choice"] = secondary_mode_choice
	host.official_secondary_choice = OptionButton.new()
	for pair_id: String in host.Combat.Mission.SECONDARY_PAIRS:
		host.official_secondary_choice.add_item(str(host.Combat.Mission.SECONDARY_PAIRS[pair_id].label))
		host.official_secondary_choice.set_item_metadata(host.official_secondary_choice.item_count - 1, pair_id)
	host.official_secondary_choice.item_selected.connect(func(_index: int): host._refresh_secondary_mission_help())
	advanced.add_child(host.official_secondary_choice)
	var custom_secondary_toggle := CheckBox.new()
	custom_secondary_toggle.text = "Custom 2-card Fixed combination"
	custom_secondary_toggle.toggled.connect(func(_pressed: bool):
		host._refresh_secondary_mission_help()
		host._refresh_official_layout_controls())
	advanced.add_child(custom_secondary_toggle)
	host.official_mission_ui["custom_secondary_toggle"] = custom_secondary_toggle
	var secondary_card_a := OptionButton.new()
	var secondary_card_b := OptionButton.new()
	for card_id: String in host.Combat.Mission.MissionDeck.ALL_SECONDARY_CARDS:
		var card_name := str(host.Combat.Mission.SECONDARY_CARD_NAMES.get(card_id, card_id))
		secondary_card_a.add_item(card_name)
		secondary_card_a.set_item_metadata(secondary_card_a.item_count - 1, card_id)
		secondary_card_b.add_item(card_name)
		secondary_card_b.set_item_metadata(secondary_card_b.item_count - 1, card_id)
	secondary_card_a.select(8 if secondary_card_a.item_count > 8 else 0)
	secondary_card_b.select(2 if secondary_card_b.item_count > 2 else 0)
	secondary_card_a.item_selected.connect(func(_index: int): host._refresh_secondary_mission_help())
	secondary_card_b.item_selected.connect(func(_index: int): host._refresh_secondary_mission_help())
	advanced.add_child(secondary_card_a)
	advanced.add_child(secondary_card_b)
	host.official_mission_ui["secondary_card_a"] = secondary_card_a
	host.official_mission_ui["secondary_card_b"] = secondary_card_b
	var tactical_seed_label := Label.new()
	tactical_seed_label.text = "Tactical Deck Seed (Host deterministic shuffle)"
	advanced.add_child(tactical_seed_label)
	host.official_mission_ui["tactical_seed_label"] = tactical_seed_label
	var tactical_seed_input := SpinBox.new()
	tactical_seed_input.min_value = 1
	tactical_seed_input.max_value = 999999
	tactical_seed_input.step = 1
	tactical_seed_input.value = 1
	advanced.add_child(tactical_seed_input)
	host.official_mission_ui["tactical_seed_input"] = tactical_seed_input
	host.official_secondary_help = Label.new()
	host.official_secondary_help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	advanced.add_child(host.official_secondary_help)
	var twist_heading := Label.new()
	twist_heading.text = "11e Mission Deck Twist & Catch-Up"
	advanced.add_child(twist_heading)
	host.official_mission_ui["twist_heading"] = twist_heading
	var twist_choice := OptionButton.new()
	for twist_id: String in host.Combat.Mission.MissionTwists.TWISTS:
		twist_choice.add_item(str(host.Combat.Mission.MissionTwists.TWISTS[twist_id].name))
		twist_choice.set_item_metadata(twist_choice.item_count - 1, twist_id)
	twist_choice.item_selected.connect(func(_index: int): host._refresh_official_layout_controls())
	advanced.add_child(twist_choice)
	host.official_mission_ui["twist_choice"] = twist_choice
	var twist_help := Label.new()
	twist_help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	advanced.add_child(twist_help)
	host.official_mission_ui["twist_help"] = twist_help
	var underdog_choice := CheckBox.new()
	underdog_choice.text = "Enable Underdog bonus (+1 CP in Rounds 3–5 when trailing by 6+ VP)"
	advanced.add_child(underdog_choice)
	host.official_mission_ui["underdog_choice"] = underdog_choice
	var sealed_simultaneous_choice := CheckBox.new()
	sealed_simultaneous_choice.text = "Simultaneous sealed Force Disposition lock (LAN / split view)"
	advanced.add_child(sealed_simultaneous_choice)
	host.official_mission_ui["sealed_simultaneous_choice"] = sealed_simultaneous_choice
	host._select_official_primary_missions({1: "battlefield-dominance", 2: "battlefield-dominance"})
	host._select_official_secondary_pair(host.Combat.Mission.DEFAULT_SECONDARY_PAIR)
	host.official_layout_heading = Label.new()
	host.official_layout_heading.text = "11e Event Companion official terrain · 16-piece Armageddon polygons"
	host.official_layout_heading.tooltip_text = "All 52 Event Companion 11e Battlefields: Armageddon layouts (15 mirror pairs, 30 asymmetric cross-pairs, 6 single-map defaults and 1 43x43 Skirmish board) with arbitrary-angle convex polygons, per-feature Dense/Light categories and Terrain Objectives bound to their enclosing areas. Legacy v1 proxy layouts stay selectable for old saves."
	host.official_layout_heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	advanced.add_child(host.official_layout_heading)
	host.official_layout_choice = OptionButton.new()
	host.official_layout_choice.item_selected.connect(func(_index: int):
		host.official_layout_manual_override = true
		host.official_terrain_layout = host._selected_official_terrain_layout()
		host._refresh_official_layout_preview()
		host._refresh_force_disposition_help()
		host._review_saved_armies()
	)
	advanced.add_child(host.official_layout_choice)
	host._refresh_official_terrain_choices()
	host.official_recommended_layout_row = HBoxContainer.new()
	host.official_recommended_layout_row.add_theme_constant_override("separation", 8)
	host.official_recommended_layout_row.visible = false
	advanced.add_child(host.official_recommended_layout_row)
	host.official_use_layout_a_button = host._button(host.official_recommended_layout_row, UiText.t("UI_CLASSIC_USE_LAYOUT_A", "Use Layout A"), Callable(host, "_use_recommended_layout_a"))
	host.official_use_layout_a_button.tooltip_text = "Select the recommended Event Companion Layout A board for the selected Force Disposition matchup."
	host.official_random_layout_button = host._button(host.official_recommended_layout_row, UiText.t("UI_CLASSIC_RANDOM_LAYOUT", "Random A/B/C"), Callable(host, "_random_recommended_layout"))
	host.official_random_layout_button.tooltip_text = "Pick one of the three recommended Event Companion Layout A/B/C boards at random."
	var open_editor_btn: Button = host._button(advanced, "Open Battlefield Editor…", host._open_battlefield_editor, "tools")
	open_editor_btn.tooltip_text = "Author, validate, save, and export custom 11e battlefields (.otmap)."
	host.official_layout_preview = TextureRect.new()
	host.official_layout_preview.custom_minimum_size = Vector2(300, 205)
	host.official_layout_preview.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	host.official_layout_preview.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	host.official_layout_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	advanced.add_child(host.official_layout_preview)
	host.official_layout_preview_status = Label.new()
	host.official_layout_preview_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	advanced.add_child(host.official_layout_preview_status)
	host.official_layout_choice.select(0)
	host._refresh_official_layout_controls()
	host.unit_abilities_choice = CheckBox.new()
	host.unit_abilities_choice.text = "Next prepared match: implemented Wahapedia e11 unit abilities (partial)"
	host.unit_abilities_choice.tooltip_text = "Enables implemented 11th-edition abilities for admitted fixed profiles, including supported reserves and Leaders. Wahapedia 11e is the rules source. Historical Hail of Bolts and Objective Secured are incompatible; faction coverage and full army legality remain incomplete."
	advanced.add_child(host.unit_abilities_choice)
	host.unit_abilities_choice.toggled.connect(func(active: bool):
		if active:
			host.equipment_choice.button_pressed = false
			host.implacable_eradication_choice.button_pressed = false
			host.hail_of_bolts_choice.button_pressed = false
			host.objective_secured_choice.button_pressed = false
			host.oath_of_moment_choice.button_pressed = false
			host.reanimation_protocols_choice.button_pressed = true
			host.combat_doctrines_choice.button_pressed = true
			host.awakened_dynasty_choice.button_pressed = true
			host.stratagem_choice.button_pressed = true
		host._refresh_setup_option_controls()
		host._review_saved_armies())
	host.awakened_dynasty_choice = CheckBox.new()
	host.awakened_dynasty_choice.text = "Next prepared match: 11e Awakened Dynasty"
	host.awakened_dynasty_choice.tooltip_text = "Command Protocols: +1 to hit for a unit led by a living Necron Character. Declare admitted Overlords standalone or attached to Warriors/Immortals before deployment. Supports Reanimation for admitted Overlord attachments; surviving leaders retain the bonus after bodyguard losses. Other detachment rules and full army legality remain pending. Both LAN players must agree."
	advanced.add_child(host.awakened_dynasty_choice)
	host.awakened_dynasty_choice.toggled.connect(func(_enabled: bool): host._review_saved_armies())
	host.combat_doctrines_choice = CheckBox.new()
	host.combat_doctrines_choice.text = "Next prepared match: 11e Combat Doctrines + Space Marine detachment"
	host.combat_doctrines_choice.tooltip_text = "Enables the 11e army rule and a locally implemented detachment effect. Gladius adds one shared extra doctrine use; Adept of the Codex adds Tactical Doctrine to an eligible Captain, Artificer Armour gives its bearer Save 2+ and Feel No Pain 5+, Laurels of Triumph improves its bearer's melee Strength/AP, and Standard of the Emperor Ascendant improves an Ancient's OC/Leadership and grants Feel No Pain 5+, with a once-per-battle +1 melee Attack for its unit. Stormlance gives eligible Mounted and Speeder units +2 inches Movement. Ironclad Champions lets friendly Adeptus Astartes Dreadnought units re-roll hit rolls of 1 and implements all three stratagems and both enhancements. Local checks for these new Gladius and Ironclad paths, and full army legality, remain pending. Both LAN players must agree."
	advanced.add_child(host.combat_doctrines_choice)
	var marine_detachment_heading_p1 := Label.new()
	marine_detachment_heading_p1.text = "Player 1 Space Marine detachment"
	advanced.add_child(marine_detachment_heading_p1)
	host.marine_detachment_choice = OptionButton.new()
	host.marine_detachment_choice.add_item("Gladius Task Force — Codex Discipline")
	host.marine_detachment_choice.set_item_metadata(0, "gladius")
	host.marine_detachment_choice.add_item("Stormlance Task Force — Lightning-fast Strike")
	host.marine_detachment_choice.set_item_metadata(1, "stormlance")
	host.marine_detachment_choice.add_item("Ironclad Champions — Enduring Vengeance")
	host.marine_detachment_choice.set_item_metadata(2, "ironclad-champions")
	host.marine_detachment_choice.add_item("Assault Brethren — Assault Mastery")
	host.marine_detachment_choice.set_item_metadata(3, "assault-brethren")
	host.marine_detachment_choice.add_item("Tactical Brethren — Tactical Mastery")
	host.marine_detachment_choice.set_item_metadata(4, "tactical-brethren")
	host.marine_detachment_choice.add_item("Devastator Brethren — Devastator Mastery")
	host.marine_detachment_choice.set_item_metadata(5, "devastator-brethren")
	host.marine_detachment_choice.add_item("Terminator Storm Force — Death Blow")
	host.marine_detachment_choice.set_item_metadata(6, "terminator-storm-force")
	host.marine_detachment_choice.add_item("Tacticus Firestorm Force — Codex Fire-patterns")
	host.marine_detachment_choice.set_item_metadata(7, "tacticus-firestorm-force")
	host.marine_detachment_choice.add_item("Tacticus Attack Force — Wrath of the Chapter")
	host.marine_detachment_choice.set_item_metadata(8, "tacticus-attack-force")
	host.marine_detachment_choice.add_item("Gravis Linebreaker Force — Walking Fortress")
	host.marine_detachment_choice.set_item_metadata(9, "gravis-linebreaker-force")
	host.marine_detachment_choice.add_item("Gravis Siege Force — Indomitable Defence")
	host.marine_detachment_choice.set_item_metadata(10, "gravis-siege-force")
	host.marine_detachment_choice.add_item("Wrath of the Rock — Dutiful Tenacity")
	host.marine_detachment_choice.set_item_metadata(11, "wrath-of-the-rock")
	host.marine_detachment_choice.add_item("Spearpoint Task Force — Storm-swift Onslaught")
	host.marine_detachment_choice.set_item_metadata(12, "spearpoint-task-force")
	host.marine_detachment_choice.add_item("Ironstorm Spearhead — Ironstorm Auto-targeters")
	host.marine_detachment_choice.set_item_metadata(13, "ironstorm-spearhead")
	host.marine_detachment_choice.add_item("Phobos Shock Force — 3 Stratagems + 2 Enhancements (partial)")
	host.marine_detachment_choice.set_item_metadata(14, "phobos-shock-force")
	host.marine_detachment_choice.add_item("Darkflight Pursuit — Black-winged Vigilance")
	host.marine_detachment_choice.set_item_metadata(15, "darkflight-pursuit")
	host.marine_detachment_choice.add_item("Inner Circle Task Force — Vowed Target + Champion + Singular Will (partial)")
	host.marine_detachment_choice.set_item_metadata(16, "inner-circle-task-force")
	host.marine_detachment_choice.add_item("Medusa's Wrath — Methodical Brutality, Unbowed Conviction + other effects (partial)")
	host.marine_detachment_choice.set_item_metadata(host.marine_detachment_choice.item_count - 1, "medusa-wrath")
	host.marine_detachment_choice.add_item("Blade of Ultramar — Mastered Doctrines (partial)")
	host.marine_detachment_choice.set_item_metadata(host.marine_detachment_choice.item_count - 1, "blade-of-ultramar")
	host.marine_detachment_choice.add_item("Gauntlet Task Force — Combined Deployment + 3 Stratagems (partial)")
	host.marine_detachment_choice.set_item_metadata(host.marine_detachment_choice.item_count - 1, "gauntlet-task-force")
	host.marine_detachment_choice.add_item("Phobos Shadow Force — partial")
	host.marine_detachment_choice.set_item_metadata(host.marine_detachment_choice.item_count - 1, "phobos-shadow-force")
	host.marine_detachment_choice.add_item("Fist of the God-Emperor — Oathbound only (partial)")
	host.marine_detachment_choice.set_item_metadata(host.marine_detachment_choice.item_count - 1, "fist-of-the-god-emperor")
	host.marine_detachment_choice.add_item("Vow-sworn Crusaders — Templar Vows (partial)")
	host.marine_detachment_choice.set_item_metadata(host.marine_detachment_choice.item_count - 1, "vow-sworn-crusaders")
	host.marine_detachment_choice.tooltip_text = "Select a Space Marine detachment with locally implemented effects. Detachments marked partial expose only the effects listed here; other effects remain unavailable. Vanguard Ambushers is blocked pending focused local validation and does not activate. Remaining Phobos Shock Force rules, local checks and full army legality remain pending. Ironstorm Auto-targeters lets a friendly Adeptus Astartes Vehicle unit other than a Walker optionally re-roll one Hit roll and one Wound roll during each ranged attack activation. Ironstorm also supports Redoubtable Machine Spirit (25 points: 5+ invulnerable save and heal 1 at Command end) and Gunnery Honours (15 points: ranged attacks gain Heavy) on eligible non-Transport, non-Fly, non-Walker vehicles. Gladius supports Adept of the Codex, Artificer Armour, Laurels of Triumph and Standard of the Emperor Ascendant on eligible units; the roster identifies the bearer for model-only enhancements. Ironclad Champions implements Enduring Vengeance, all three stratagems and both enhancements. Assault, Tactical and Devastator Brethren each allow their named Combat Doctrine one additional time per battle. Terminator Storm Force gives Adeptus Astartes Terminator units +1 to Charge rolls; Champion of the First Company (20 points) grants Lethal Hits to all melee attacks in its export-eligible bearer's unit while the bearer lives. Corporeum Reliquary (25 points) lets an export-eligible Terminator unit ingress in its owner's first Movement phase of battle round 1; it does not enable opponent-turn Rapid Ingress. Merciless Veterans costs 1 CP when an eligible Terminator unit is selected to shoot and gives its ranged attacks Lethal Hits and Sustained Hits 1 for the phase. Tacticus Firestorm Force grants Rapid Fire at any distance within maximum range for Tacticus units. Tacticus Attack Force lets Tacticus units re-roll Advance rolls. Gravis Linebreaker Force lets Gravis units that made a Normal move fire without Heavy and with +1 to Hit. Wrath of the Rock worsens Wound rolls by 1 against Astartes Infantry/Mounted targets when Strength exceeds Toughness. Spearpoint allows one extra Assault or Tactical Doctrine selection per battle and gives +1 to Advance rolls to friendly Adeptus Astartes Mounted/Speeder units. At Fight-phase end, if Suboden Khan's unit was eligible to fight this phase, it can make a Normal Move while unengaged or a Fall Back move while engaged, using the models' Movement characteristics. Selecting Spearpoint enables current unit abilities for that movement workflow. The White Scars-only chapter restriction is enforced for current runtime profiles. Other detachment rules, interactions and full army legality remain pending."
	host.marine_detachment_choice.tooltip_text += " Gravis Siege Force gives friendly Gravis units within objective range -1 to incoming Wound rolls when attack Strength exceeds their Toughness. Immovable Conquerors adds +1 OC to an eligible Gravis unit for 15 points. Narthecis Gauntlet (20 points) is available to an export-eligible Apothecary Biologis and heals its unit D3+1 wounds in the Command phase. Gravis Linebreaker offers Indefatigable Fortitude and Relentless Advance (20 points each; -1 to Wound against stronger attacks or Scouts 5 for the unit), available to export-eligible Apothecary Biologis and Captain in Gravis Armour bearers. Gravis Linebreaker and Gravis Siege offer Annihilating Force at attack declaration (1 CP, Lethal Hits for the phase); Gravis Linebreaker also offers Purgation Push after a shot (1 CP, move up to 5 inches and end within objective range; no Charge or embark this turn) and Armoured Impact after a charge (1 CP, one mortal wound for each 3+ on a D6 per engaged model). Gravis Siege offers Stand Unyielding at Movement-phase end (1 CP, secure one objective controlled by an eligible Gravis unit) and Suppression Volleys after a Gravis shooting activation hits (1 CP, one hit enemy takes Battle-shock at -1). Focused local checks remain pending."
	host.marine_detachment_choice.tooltip_text += " Darkflight Pursuit implements Black-winged Vigilance and the 15-point Thundercowl Turbines ingress exception for eligible current Ravenwing FLY/MOUNTED profiles. It requires current unit abilities and Dark Angels Chapter context. Wings of Shadow is selectable as a 1 CP defender reaction that grants Stealth before dice when an enemy targets eligible Ravenwing FLY/MOUNTED units in its Shooting phase. We Are Vengeance is selectable after an enemy Shooting activation targets an unengaged Ravenwing FLY unit and allows a Normal Move up to D3+3 inches. Skyborne Surveillance is selectable after a Ravenwing FLY unit shoots and grants +3 detection to visible enemy units within 6 inches through the end of the Shooting phase. Nightforged Battery remains unsupported; focused checks and full army legality remain pending."
	host.marine_detachment_choice.tooltip_text += " Inner Circle Task Force implements Vowed Target, the 20-point Champion of the Deathwing and Singular Will enhancements. Vowed Target prompts at Command entry to choose or skip one objective; eligible Deathwing Infantry attacks gain +1 to Wound against enemies in its range until the next Command phase. Champion is selectable for five current-catalog Deathwing bearer profiles and grants the bearer unit Sustained Hits 1 against enemies within range of its active Vowed objective. Current unit abilities and Dark Angels Chapter context are required. Singular Will (20 points) is selectable for five source-linked Deathwing profiles and lets the unit consolidate up to D3+3 inches. Duty Unto Death now offers its 1 CP Fight reaction to a targeted Deathwing unit before it fights, with +1 to the retention roll when engaged with an enemy unit that has a living model within the active Vowed objective range. Relic Teleportarium (1 CP) permits eligible Deathwing Deep Strike reserves to ingress more than 6 inches from enemies in the normal timing window and blocks Charge for the turn; focused checks remain pending. Full army legality is uncertified."
	host.marine_detachment_choice.tooltip_text += " Medusa's Wrath implements Methodical Brutality, Unbowed Conviction, Ancient Fury, Spirits of Iron, Vengeful Animus, Power of the Machine Spirit and Armoured Wrath for bounded local scopes. Methodical Brutality costs 1 CP when a friendly Adeptus Astartes unit is selected to attack and grants Sustained Hits 1; Vehicle units also gain +1 to Wound for the phase. Unbowed Conviction costs 1 CP in your Command phase for a friendly Adeptus Astartes unit below Starting Strength; until your next Command phase, it ignores modifiers to BS/WS and Hit/Wound rolls. Spirits of Iron costs 1 CP when a friendly Adeptus Astartes unit suffers a mortal wound and grants Feel No Pain 5+ against mortal wounds for the phase. Vengeful Animus costs 1 CP when a friendly Adeptus Astartes Vehicle is destroyed, before Deadly Demise, and changes all its Deadly Demise rolls to unmodified 6s. These effects require current unit abilities and Iron Hands Chapter context. Power of the Machine Spirit is a 1 CP reaction after an enemy shoots an unengaged friendly Astartes Vehicle; it returns fire only at that enemy, using Snap shooting above half-strength and normal shooting at half-strength or below. Armoured Wrath permits one attack re-roll for a selected Astartes unit, or one Hit, Wound and Damage re-roll each within 6 inches of friendly Iron Father Feirros. The Flesh is Weak costs 15 points and is selectable for 23 source-matched current profiles; its bearer gains +1 Toughness and Feel No Pain 5+. Target Augury Web costs 30 points and is selectable for the source-matched Techmarine profile; at the start or end of its unit's Movement-phase move, it can select one friendly Adeptus Astartes Vehicle model within 3 inches of any model in the bearer unit. That model gains Lethal Hits for ranged and melee attacks until the start of your next Command phase. Master of the Machine War costs 25 points and is selectable for 23 source-linked current profiles; in your Movement phase the bearer selects one visible friendly Adeptus Astartes Vehicle unit within 6 inches and chooses Devastator or Tactical Doctrine for it until your next Command phase. The choice uses the shared doctrine usage limit. Adept of the Omnissiah costs 25 points and is available to the Techmarine; once per battle round per army, when an enemy targets a friendly Adeptus Astartes Vehicle within 6 inches of the bearer unit, it can gain Feel No Pain 5+ until that enemy finishes attacking. Focused checks and full army legality remain pending."
	host.marine_detachment_choice.tooltip_text += " Ancient Fury costs 1 CP in your Command phase for a friendly Adeptus Astartes Dreadnought; it gains +1 M, T, Ld, OC and Hit rolls until your next Command phase."
	host.marine_detachment_choice.tooltip_text += " Phobos Shock Force offers Strike from the Shadows at attack declaration (1 CP; a hidden PHOBOS unit gains +1 Strength and Lethal Hits for its attack), Transhuman Reactions after an enemy move ends within 8 inches (1 CP; an unengaged PHOBOS unit makes a Normal Move up to D6 inches, or up to 6 inches with Tactical Doctrine), Umbral Evasion when an enemy ranged attack targets a PHOBOS unit (1 CP; -1 to Hit against that unit for the phase), the 15-point Seal of Shrouding for four export-linked PHOBOS bearers (blocks Snap Shooting target selection), and the 15-point Venator Omni-auspex for the same four bearers. Against fully hidden targets, Venator re-rolls natural Wound 1s; in Assault Doctrine it also re-rolls failed natural 2s and offers successful natural 2s as optional free choices. Focused checks remain pending."
	host.marine_detachment_choice.tooltip_text += " Blade of Ultramar implements Mastered Doctrines: if the army includes Marneus Calgar, each Combat Doctrine can be selected one additional time per battle. It requires current unit abilities and Ultramarines Chapter context. Student of the Codex (20 points) is selectable for six current-catalog Captain profiles; it keeps Tactical Doctrine active for the enhanced unit alongside its other doctrine. Armour of Antoninus (15 points) is selectable for 23 source-linked current-catalog Character profiles; its bearer has Save 2+ and Feel No Pain 5+. Oath of Macragge (20 points) is selectable for 23 source-linked current-catalog Character profiles; its bearer's melee attacks gain +1 Strength and AP, or +2 Strength and AP while Assault Doctrine is active. Veteran of Behemoth (20 points) is selectable for 23 source-linked current-catalog Character profiles; the bearer unit's ranged attacks gain Sustained Hits 1. All four enhancements, Armour of Contempt, Courage and Honour!, Exemplary Vigilance, Ultramarian Adaptivity, and Practical Tactics have local runtime paths. Courage costs 1 CP and grants Lance to the selected unit’s melee attacks; Exemplary Vigilance costs 1 CP and grants ranged Ignores Cover; Ultramarian Adaptivity costs 1 CP and assigns a Combat Doctrine to one friendly unit until your next Command phase; Practical Tactics costs 1 CP and offers a D3+3-inch Normal Move after an enemy move ends nearby; Tactical Foresight costs 1 CP when an enemy targets a friendly Astartes unit in the opponent's Shooting or Fight phase and gives that enemy's attacks -1 to Wound when Strength exceeds Toughness. All six stratagems have local runtime paths; focused local checks, current official rule locators and full army legality remain pending."
	host.marine_detachment_choice.tooltip_text += " Gauntlet Task Force is partial: after a friendly Adeptus Astartes Transport shoots, choose one enemy unit it hit or pass. That unit is Assailed until end of turn; friendly Adeptus Astartes units that disembarked this turn gain Sustained Hits 1 against it. Linebreaker Onslaught (20 points) lets its enhanced unit re-roll Charge rolls and prevents Snap Shooting targeting if it disembarked this turn; 21 current-catalog Infantry bearers are source-linked. Damocles-class Uplink (15 points) is selectable for six Captain profiles; while its bearer unit is embarked, assign one unused doctrine in your Movement phase to nearby Infantry with Combat Doctrines, until your next Command phase. Storm and Secure (1 CP) lets a friendly Astartes Transport carrying Astartes Battleline secure an objective it controls at the end of your Movement phase. Duty is Never Done (1 CP, end of the Fight phase) lets an unengaged friendly Astartes Infantry unit that was eligible to fight embark in a friendly eligible Transport when every model is within 6 inches. Aggressive Disembarkation (1 CP) is available for current Movement-phase disembark choices; each model may be set up within, rather than wholly within, the Transport's set-up distance. Emergency Disembark now offers an optional pre-Hazard use of Aggressive Disembarkation; models may be set up within (not wholly within) 6 inches and must still be placed as close as possible. Before each mandatory Drop Pod Assault Rapid Disembark, the pre-placement choice is available after arrival, including after Rapid Ingress during the opponent's Movement phase; the more-than-8-inch enemy restriction remains. Other out-of-phase selection contexts remain unsupported; focused checks remain pending."
	host.marine_detachment_choice.tooltip_text += " Phobos Shadow Force is partial. After a friendly PHOBOS or SCOUT SQUAD shoots in its own Shooting phase, Shadow Masters offers Hidden preservation for the turn or a Normal Move up to D6 inches that blocks Charge until turn end. Strike from the Shadows (1 CP) grants hidden PHOBOS attacks +1 Strength and Lethal Hits; Tactical Withdrawal (1 CP) can place an unengaged PHOBOS or SCOUT SQUAD in Strategic Reserves at the opponent's Fight-phase end; Mortis Snares (1 CP) arms controlled objectives at Movement-phase end and can inflict D6 mortal wounds when an enemy move ends within range and the owner's roll is 2+. Venator Omni-auspex (15 points) grants Wound rerolls against fully hidden targets, with successful natural 2s optional in Assault Doctrine; Execute and Redeploy (25 points) offers an unengaged post-shot Normal Move up to 6 inches and blocks Charge until turn end. Both enhancements are limited to four export-linked PHOBOS bearers. Shadow Masters remains limited to the owner's Shooting phase. Focused checks, network validation and full army legality remain pending."
	host.marine_detachment_choice.tooltip_text += " Fist of the God-Emperor is partial: Oathbound Exemplar (10 points) is selectable for source-linked Adeptus Astartes Infantry units. It removes only the Advance/Fall Back restriction from starting an otherwise eligible action. Purge and Sanctify, Righteous Fervour and the three detachment stratagems remain unavailable; current checks, network validation and full army legality remain pending."
	host.marine_detachment_choice.tooltip_text += " Vow-sworn Crusaders is partial: at the start of the first battle round, choose one of three Vows. Abhor the Witch grants Precision and Lance to current-reference Adeptus Astartes melee attacks against Psykers; Accept Any Challenge adds +1 to Wound when the target's Toughness exceeds the weapon's Strength; Uphold secures objectives controlled by current-reference Adeptus Astartes Infantry and lets those units start otherwise eligible actions after Advancing. Consecrating Aura (20 points) is selectable for 23 export-linked current-catalog bearer profiles and gives its unit a 5+ invulnerable save while preserving better existing saves. Incendiary Animus (25 points) is selectable for five export-linked Chaplain or Judiciar profiles and gives its unit +1 Strength on melee attacks. Zealous Vanguard (25 points) gives 23 source-linked bearer profiles' units Scouts 6 through the shared pre-battle move or Reserve set-up. Augury Servo-host (20 points) lets the unit select one visible enemy within 18 inches that cannot benefit from cover for the phase. Pious Enmity (1 CP) is offered when a friendly Chaplain/Judiciar unit is selected to fight; choose melee Hit rerolls of 1, or Hit and Wound rerolls of 1 against MONSTER/VEHICLE targets. The other five stratagems and 2 DP Force Disposition enforcement remain unavailable or pending; focused checks, network validation and full army legality also remain pending. Current unit abilities and Black Templars Chapter context are required."
	host.marine_detachment_choice.tooltip_text += " The selected detachment applies only when Combat Doctrines is enabled."
	advanced.add_child(host.marine_detachment_choice)
	host.marine_detachment_choice.item_selected.connect(func(_index: int):
		host.marine_detachment = host._selected_marine_detachment()
		host.marine_detachments = host._selected_marine_detachments()
		if host.marine_detachment in ["spearpoint-task-force", "darkflight-pursuit", "inner-circle-task-force", "medusa-wrath", "blade-of-ultramar", "fist-of-the-god-emperor", "vow-sworn-crusaders"] and host.unit_abilities_choice != null: host.unit_abilities_choice.button_pressed = true
		host._refresh_setup_option_controls()
		host._populate_official_force_disposition_choice(host.official_force_disposition_choice_p1, 1)
		host._apply_official_primary_matchup_defaults()
		host._refresh_force_disposition_help()
		host._review_saved_armies())
	var marine_detachment_heading_p2 := Label.new()
	marine_detachment_heading_p2.text = "Player 2 Space Marine detachment"
	advanced.add_child(marine_detachment_heading_p2)
	host.marine_detachment_choice_p2 = OptionButton.new()
	for index in host.marine_detachment_choice.item_count:
		host.marine_detachment_choice_p2.add_item(host.marine_detachment_choice.get_item_text(index))
		host.marine_detachment_choice_p2.set_item_metadata(index, host.marine_detachment_choice.get_item_metadata(index))
	host.marine_detachment_choice_p2.tooltip_text = "Choose Player 2's detachment independently. Gravis Siege Force gives Gravis units within objective range -1 to incoming Wound rolls when attack Strength exceeds Toughness; Immovable Conquerors adds +1 OC to an eligible Gravis unit for 15 points. Narthecis Gauntlet (20 points) is available to an export-eligible Apothecary Biologis and heals its unit D3+1 wounds in the Command phase. Gravis Linebreaker offers Indefatigable Fortitude and Relentless Advance (20 points each; -1 to Wound against stronger attacks or Scouts 5 for the unit), available to export-eligible Apothecary Biologis and Captain in Gravis Armour bearers. Gravis Linebreaker and Gravis Siege offer Annihilating Force at attack declaration (1 CP, Lethal Hits for the phase); Gravis Linebreaker also offers Purgation Push after a shot (1 CP, move up to 5 inches and end within objective range; no Charge or embark this turn) and Armoured Impact after a charge (1 CP, one mortal wound for each 3+ on a D6 per engaged model). Gravis Siege offers Stand Unyielding at Movement-phase end (1 CP, secure one objective controlled by an eligible Gravis unit) and Suppression Volleys after a Gravis shooting activation hits (1 CP, one hit enemy takes Battle-shock at -1). Terminator Storm Force also supports Champion of the First Company, Corporeum Reliquary and Merciless Veterans for their bounded local scopes. Focused local checks remain pending. LAN peers must use the same per-player selections."
	host.marine_detachment_choice_p2.tooltip_text += " Darkflight Pursuit implements Black-winged Vigilance and the 15-point Thundercowl Turbines ingress exception for eligible current Ravenwing FLY/MOUNTED profiles. It requires current unit abilities and Dark Angels Chapter context. Wings of Shadow is selectable as a 1 CP defender reaction that grants Stealth before dice when an enemy targets eligible Ravenwing FLY/MOUNTED units in its Shooting phase. We Are Vengeance is selectable after an enemy Shooting activation targets an unengaged Ravenwing FLY unit and allows a Normal Move up to D3+3 inches. Skyborne Surveillance is selectable after a Ravenwing FLY unit shoots and grants +3 detection to visible enemy units within 6 inches through the end of the Shooting phase. Nightforged Battery remains unsupported; focused checks and full army legality remain pending."
	host.marine_detachment_choice_p2.tooltip_text += " Inner Circle Task Force implements Vowed Target, the 20-point Champion of the Deathwing and Singular Will enhancements. Vowed Target prompts at Command entry to choose or skip one objective; eligible Deathwing Infantry attacks gain +1 to Wound against enemies in its range until the next Command phase. Champion is selectable for five current-catalog Deathwing bearer profiles and grants the bearer unit Sustained Hits 1 against enemies within range of its active Vowed objective. Current unit abilities and Dark Angels Chapter context are required. Singular Will (20 points) is selectable for five source-linked Deathwing profiles and lets the unit consolidate up to D3+3 inches. Duty Unto Death now offers its 1 CP Fight reaction to a targeted Deathwing unit before it fights, with +1 to the retention roll when engaged with an enemy unit that has a living model within the active Vowed objective range. Relic Teleportarium (1 CP) permits eligible Deathwing Deep Strike reserves to ingress more than 6 inches from enemies in the normal timing window and blocks Charge for the turn; focused checks remain pending. Full army legality is uncertified."
	host.marine_detachment_choice_p2.tooltip_text += " Medusa's Wrath implements Methodical Brutality, Unbowed Conviction, Ancient Fury, Spirits of Iron, Vengeful Animus, Power of the Machine Spirit and Armoured Wrath for bounded local scopes. Methodical Brutality costs 1 CP when a friendly Adeptus Astartes unit is selected to attack and grants Sustained Hits 1; Vehicle units also gain +1 to Wound for the phase. Unbowed Conviction costs 1 CP in your Command phase for a friendly Adeptus Astartes unit below Starting Strength; until your next Command phase, it ignores modifiers to BS/WS and Hit/Wound rolls. Spirits of Iron costs 1 CP when a friendly Adeptus Astartes unit suffers a mortal wound and grants Feel No Pain 5+ against mortal wounds for the phase. Vengeful Animus costs 1 CP when a friendly Adeptus Astartes Vehicle is destroyed, before Deadly Demise, and changes all its Deadly Demise rolls to unmodified 6s. These effects require current unit abilities and Iron Hands Chapter context. Power of the Machine Spirit is a 1 CP reaction after an enemy shoots an unengaged friendly Astartes Vehicle; it returns fire only at that enemy, using Snap shooting above half-strength and normal shooting at half-strength or below. Armoured Wrath permits one attack re-roll for a selected Astartes unit, or one Hit, Wound and Damage re-roll each within 6 inches of friendly Iron Father Feirros. The Flesh is Weak costs 15 points and is selectable for 23 source-matched current profiles; its bearer gains +1 Toughness and Feel No Pain 5+. Target Augury Web costs 30 points and is selectable for the source-matched Techmarine profile; at the start or end of its unit's Movement-phase move, it can select one friendly Adeptus Astartes Vehicle model within 3 inches of any model in the bearer unit. That model gains Lethal Hits for ranged and melee attacks until the start of your next Command phase. Master of the Machine War costs 25 points and is selectable for 23 source-linked current profiles; in your Movement phase the bearer selects one visible friendly Adeptus Astartes Vehicle unit within 6 inches and chooses Devastator or Tactical Doctrine for it until your next Command phase. The choice uses the shared doctrine usage limit. Adept of the Omnissiah costs 25 points and is available to the Techmarine; once per battle round per army, when an enemy targets a friendly Adeptus Astartes Vehicle within 6 inches of the bearer unit, it can gain Feel No Pain 5+ until that enemy finishes attacking. Focused checks and full army legality remain pending."
	host.marine_detachment_choice_p2.tooltip_text += " Ancient Fury costs 1 CP in your Command phase for a friendly Adeptus Astartes Dreadnought; it gains +1 M, T, Ld, OC and Hit rolls until your next Command phase."
	host.marine_detachment_choice_p2.tooltip_text += " Gauntlet Task Force is partial: after a friendly Adeptus Astartes Transport shoots, choose one enemy unit it hit or pass. That unit is Assailed until end of turn; friendly Adeptus Astartes units that disembarked this turn gain Sustained Hits 1 against it. Linebreaker Onslaught (20 points) lets its enhanced unit re-roll Charge rolls and prevents Snap Shooting targeting if it disembarked this turn; 21 current-catalog Infantry bearers are source-linked. Damocles-class Uplink (15 points) is selectable for six Captain profiles; while its bearer unit is embarked, assign one unused doctrine in your Movement phase to nearby Infantry with Combat Doctrines, until your next Command phase. Storm and Secure (1 CP) lets a friendly Astartes Transport carrying Astartes Battleline secure an objective it controls at the end of your Movement phase. Duty is Never Done (1 CP, end of the Fight phase) lets an unengaged friendly Astartes Infantry unit that was eligible to fight embark in a friendly eligible Transport when every model is within 6 inches. Aggressive Disembarkation (1 CP) is available for current Movement-phase disembark choices; each model may be set up within, rather than wholly within, the Transport's set-up distance. Emergency Disembark now offers an optional pre-Hazard use of Aggressive Disembarkation; models may be set up within (not wholly within) 6 inches and must still be placed as close as possible. Before each mandatory Drop Pod Assault Rapid Disembark, the pre-placement choice is available after arrival, including after Rapid Ingress during the opponent's Movement phase; the more-than-8-inch enemy restriction remains. Other out-of-phase selection contexts remain unsupported; focused checks remain pending."
	host.marine_detachment_choice_p2.tooltip_text += " Blade of Ultramar implements Mastered Doctrines: if the army includes Marneus Calgar, each Combat Doctrine can be selected one additional time per battle. It requires current unit abilities and Ultramarines Chapter context. Student of the Codex (20 points) is selectable for six current-catalog Captain profiles; it keeps Tactical Doctrine active for the enhanced unit alongside its other doctrine. Armour of Antoninus (15 points) is selectable for 23 source-linked current-catalog Character profiles; its bearer has Save 2+ and Feel No Pain 5+. Oath of Macragge (20 points) is selectable for 23 source-linked current-catalog Character profiles; its bearer's melee attacks gain +1 Strength and AP, or +2 Strength and AP while Assault Doctrine is active. Veteran of Behemoth (20 points) is selectable for 23 source-linked current-catalog Character profiles; the bearer unit's ranged attacks gain Sustained Hits 1. All four enhancements, Armour of Contempt, Courage and Honour!, Exemplary Vigilance, Ultramarian Adaptivity, and Practical Tactics have local runtime paths. Courage costs 1 CP and grants Lance to the selected unit’s melee attacks; Exemplary Vigilance costs 1 CP and grants ranged Ignores Cover; Ultramarian Adaptivity costs 1 CP and assigns a Combat Doctrine to one friendly unit until your next Command phase; Practical Tactics costs 1 CP and offers a D3+3-inch Normal Move after an enemy move ends nearby; Tactical Foresight costs 1 CP when an enemy targets a friendly Astartes unit in the opponent's Shooting or Fight phase and gives that enemy's attacks -1 to Wound when Strength exceeds Toughness. All six stratagems have local runtime paths; focused local checks, current official rule locators and full army legality remain pending."
	host.marine_detachment_choice_p2.tooltip_text += " Phobos Shadow Force is partial. Shadow Masters offers Hidden preservation or a D6-inch Normal Move after an eligible unit shoots, and the 15-point Venator Omni-auspex plus 25-point Execute and Redeploy enhancements are selectable for four export-linked PHOBOS bearers. Strike from the Shadows, Tactical Withdrawal and Mortis Snares have bounded local paths. Shadow Masters remains limited to the owner's Shooting phase; focused checks, network validation and full army legality remain pending."
	host.marine_detachment_choice_p2.tooltip_text += " Fist of the God-Emperor is partial: Oathbound Exemplar (10 points) is selectable for source-linked Adeptus Astartes Infantry units. It removes only the Advance/Fall Back restriction from starting an otherwise eligible action. Purge and Sanctify, Righteous Fervour and the three detachment stratagems remain unavailable; current checks, network validation and full army legality remain pending."
	host.marine_detachment_choice_p2.tooltip_text += " Vow-sworn Crusaders is partial: at the start of the first battle round, choose one of three Vows. Abhor the Witch grants Precision and Lance to current-reference Adeptus Astartes melee attacks against Psykers; Accept Any Challenge adds +1 to Wound when the target's Toughness exceeds the weapon's Strength; Uphold secures objectives controlled by current-reference Adeptus Astartes Infantry and lets those units start otherwise eligible actions after Advancing. Consecrating Aura (20 points) is selectable for 23 export-linked current-catalog bearer profiles and gives its unit a 5+ invulnerable save while preserving better existing saves. Incendiary Animus (25 points) is selectable for five export-linked Chaplain or Judiciar profiles and gives its unit +1 Strength on melee attacks. Zealous Vanguard (25 points) gives 23 source-linked bearer profiles' units Scouts 6 through the shared pre-battle move or Reserve set-up. Augury Servo-host (20 points) lets the unit select one visible enemy within 18 inches that cannot benefit from cover for the phase. Pious Enmity (1 CP) is offered when a friendly Chaplain/Judiciar unit is selected to fight; choose melee Hit rerolls of 1, or Hit and Wound rerolls of 1 against MONSTER/VEHICLE targets. The other five stratagems and 2 DP Force Disposition enforcement remain unavailable or pending; focused checks, network validation and full army legality also remain pending. Current unit abilities and Black Templars Chapter context are required."
	host.marine_detachment_choice_p2.tooltip_text += " The selected detachment applies only when Combat Doctrines is enabled."
	advanced.add_child(host.marine_detachment_choice_p2)
	host.marine_detachment_choice_p2.item_selected.connect(func(_index: int):
		host.marine_detachment_p2 = host._selected_marine_detachment_for(host.marine_detachment_choice_p2)
		host.marine_detachments = host._selected_marine_detachments()
		if host.marine_detachment_p2 in ["spearpoint-task-force", "darkflight-pursuit", "inner-circle-task-force", "medusa-wrath", "blade-of-ultramar", "fist-of-the-god-emperor", "vow-sworn-crusaders"] and host.unit_abilities_choice != null: host.unit_abilities_choice.button_pressed = true
		host._refresh_setup_option_controls()
		host._review_saved_armies())
	var marine_chapter_heading_p1 := Label.new()
	marine_chapter_heading_p1.text = "Player 1 Chapter context"
	advanced.add_child(marine_chapter_heading_p1)
	host.marine_chapter_choice_p1 = OptionButton.new()
	host._populate_marine_chapter_choice(host.marine_chapter_choice_p1)
	host.marine_chapter_choice_p1.tooltip_text = "Choose the Chapter for generic current-reference Adeptus Astartes profiles, or infer it from named Chapter profiles and the selected detachment. Dark Angels grants the conditional DEATHWING and RAVENWING keywords. Conflicting roster or detachment contexts are rejected. Both LAN players must use matching selections."
	advanced.add_child(host.marine_chapter_choice_p1)
	host.marine_chapter_choice_p1.tooltip_text += " Chapter context applies only when implemented unit abilities are enabled."
	host.marine_chapter_choice_p1.item_selected.connect(func(_index: int):
		host.marine_chapters = host._selected_marine_chapters()
		host._review_saved_armies())
	var marine_chapter_heading_p2 := Label.new()
	marine_chapter_heading_p2.text = "Player 2 Chapter context"
	advanced.add_child(marine_chapter_heading_p2)
	host.marine_chapter_choice_p2 = OptionButton.new()
	host._populate_marine_chapter_choice(host.marine_chapter_choice_p2)
	host.marine_chapter_choice_p2.tooltip_text = host.marine_chapter_choice_p1.tooltip_text
	advanced.add_child(host.marine_chapter_choice_p2)
	host.marine_chapter_choice_p2.item_selected.connect(func(_index: int):
		host.marine_chapters = host._selected_marine_chapters()
		host._review_saved_armies())
	host.combat_doctrines_choice.toggled.connect(func(active: bool):
		host.marine_detachment = host._selected_marine_detachment() if active else "none"
		host.marine_detachments = host._selected_marine_detachments() if active else {1: "none", 2: "none"}
		host._review_saved_armies()
		host._refresh_setup_option_controls())
	host.reanimation_protocols_choice = CheckBox.new()
	host.reanimation_protocols_choice.text = "Next prepared match: Reanimation Protocols"
	host.reanimation_protocols_choice.tooltip_text = "Necrons App v1.2 faction rule: Warriors, Immortals, Flayed Ones, Skorpekh Destroyers, Scarab Swarms, Wraiths, Lokhust Destroyers, Lokhust Heavy Destroyers, Ghost Arks, Canoptek Doomstalkers, Doomsday Arks, Monoliths, Triarch Stalkers, Ophydian Destroyers, living Catacomb Command Barges, Hexmark Destroyers, Overlords/Royal Wardens and admitted Warriors/Immortals attachments. Only source-listed unit sizes are supported. End of own Command: roll D3 per living unit; heal the one supported wounded survivor, preview returned models, then confirm. Multiple wounded survivors and slain Characters are unsupported. Resurrection Orb and other datasheet abilities require the current unit abilities option. Both LAN players must agree."
	advanced.add_child(host.reanimation_protocols_choice)
	host.oath_of_moment_choice = CheckBox.new()
	host.oath_of_moment_choice.text = "Legacy training option: Oath of Moment (June 2026 profile)"
	host.oath_of_moment_choice.tooltip_text = "Isolated historical training rule: select an enemy at the start of your Command phase. Marine attacks against it re-roll failed hits and use the recorded +1 wound condition. This is not current Wahapedia 11e support. Other detachment rules are disabled. Both LAN players must agree."
	advanced.add_child(host.oath_of_moment_choice)
	host.hail_of_bolts_choice = CheckBox.new()
	host.hail_of_bolts_choice.text = "Next prepared match: Intercessor Hail of Bolts"
	host.hail_of_bolts_choice.tooltip_text = "In your Shooting phase, choose one visible enemy in the attack plan. Bolt rifles attacking that unit gain +2 attacks. Both LAN players must choose the same option."
	advanced.add_child(host.hail_of_bolts_choice)
	host.hail_of_bolts_choice.toggled.connect(func(_enabled: bool): host._review_saved_armies())
	host.implacable_eradication_choice = CheckBox.new()
	host.implacable_eradication_choice.text = "Next prepared match: Immortals Implacable Eradication (reference)"
	host.implacable_eradication_choice.tooltip_text = "Training reference: automatically re-roll wound rolls of 1; re-roll failed wounds against units in objective range. Successful rolls are kept. Both LAN players must agree."
	advanced.add_child(host.implacable_eradication_choice)
	host.implacable_eradication_choice.toggled.connect(func(_enabled: bool): host._review_saved_armies())
	host.objective_secured_choice = CheckBox.new()
	host.objective_secured_choice.text = "Next prepared match: Intercessor Objective Secured"
	host.objective_secured_choice.tooltip_text = "At the end of your Command phase, Intercessors secure objectives they control. Both LAN players must choose the same option."
	advanced.add_child(host.objective_secured_choice)
	host.objective_secured_choice.toggled.connect(func(_enabled: bool): host._review_saved_armies())
	host.stratagem_choice = CheckBox.new()
	host.stratagem_choice.text = "Next prepared match: Insane Bravery"
	host.stratagem_choice.tooltip_text = "Opens decisions before Battle-shock tests in prepared matches and saved-army matches. Both players must choose the same option."
	advanced.add_child(host.stratagem_choice)
	host.reroll_choice = CheckBox.new()
	host.reroll_choice.text = "Next match: Command Re-roll Advance/Charge"
	host.reroll_choice.tooltip_text = "Also enables Insane Bravery. Advance: one new D6; Charge: two new D6. Each player can use Command Re-roll once per phase."
	host.reroll_choice.toggled.connect(func(enabled: bool):
		if enabled: host.stratagem_choice.button_pressed = true)
	host.stratagem_choice.toggled.connect(func(enabled: bool):
		if not enabled: host.reroll_choice.button_pressed = false)
	advanced.add_child(host.reroll_choice)
	host.attack_reroll_choice = CheckBox.new()
	host.attack_reroll_choice.text = "Next match: Hit/Wound re-roll"
	host.attack_reroll_choice.tooltip_text = "Choose one D6 before rolling the next step. Save re-rolls use a separate option. Damage, Hazardous, and attack-count re-rolls each use separate options. Desperate Escape is not included."
	host.attack_reroll_choice.toggled.connect(func(enabled: bool):
		if enabled: host.stratagem_choice.button_pressed = true)
	host.stratagem_choice.toggled.connect(func(enabled: bool):
		if not enabled: host.attack_reroll_choice.button_pressed = false)
	advanced.add_child(host.attack_reroll_choice)
	host.save_reroll_choice = CheckBox.new()
	host.save_reroll_choice.text = "Next match: Save re-roll"
	host.save_reroll_choice.tooltip_text = "The defender can replace one D6 before ordering saves and resolving damage. Costs 1 CP and shares the phase limit."
	host.save_reroll_choice.toggled.connect(func(enabled: bool):
		if enabled: host.stratagem_choice.button_pressed = true)
	host.stratagem_choice.toggled.connect(func(enabled: bool):
		if not enabled: host.save_reroll_choice.button_pressed = false)
	advanced.add_child(host.save_reroll_choice)
	host.damage_reroll_choice = CheckBox.new()
	host.damage_reroll_choice.text = "Next match: Damage re-roll"
	host.damage_reroll_choice.tooltip_text = "The attacker can replace one random damage die before prevention and casualties. Costs 1 CP and shares the phase limit. Fixed damage does not open a decision. Synthetic labs start with 2 CP per player."
	host.damage_reroll_choice.toggled.connect(func(enabled: bool):
		if enabled: host.stratagem_choice.button_pressed = true)
	host.stratagem_choice.toggled.connect(func(enabled: bool):
		if not enabled: host.damage_reroll_choice.button_pressed = false)
	advanced.add_child(host.damage_reroll_choice)
	host.escape_reroll_choice = CheckBox.new()
	host.escape_reroll_choice.text = "Next match: Desperate Escape re-roll"
	host.escape_reroll_choice.tooltip_text = "Replace one escape hazard D6 before mortal wounds and movement. Costs 1 CP, shares the phase limit and cannot target Battle-shocked units."
	host.escape_reroll_choice.toggled.connect(func(enabled: bool):
		if enabled: host.stratagem_choice.button_pressed = true)
	host.stratagem_choice.toggled.connect(func(enabled: bool):
		if not enabled: host.escape_reroll_choice.button_pressed = false)
	advanced.add_child(host.escape_reroll_choice)
	host.hazard_reroll_choice = CheckBox.new()
	host.hazard_reroll_choice.text = "Next match: Hazardous re-roll"
	host.hazard_reroll_choice.tooltip_text = "Replace one weapon Hazardous D6 before allocating mortal wounds. Use varied equipment and supercharged plasma. Desperate Escape is not included."
	host.hazard_reroll_choice.toggled.connect(func(enabled: bool):
		if enabled: host.stratagem_choice.button_pressed = true)
	host.stratagem_choice.toggled.connect(func(enabled: bool):
		if not enabled: host.hazard_reroll_choice.button_pressed = false)
	advanced.add_child(host.hazard_reroll_choice)
	host.count_reroll_choice = CheckBox.new()
	host.count_reroll_choice.text = "Next match: Attack-count re-roll"
	host.count_reroll_choice.tooltip_text = "Replace one random attack-count die before rolling hits. In the lab, choose the random-A rifle; each player starts with 2 CP. Bonuses and other dice are preserved."
	host.count_reroll_choice.toggled.connect(func(enabled: bool):
		if enabled: host.stratagem_choice.button_pressed = true)
	host.stratagem_choice.toggled.connect(func(enabled: bool):
		if not enabled: host.count_reroll_choice.button_pressed = false)
	advanced.add_child(host.count_reroll_choice)
	host.combat_button = host._button(launch, "Start 3D combat • Marines vs. Necrons", host._toggle_combat, "play")
	host.objective_button = host._button(launch, "Objective training • 5 rounds", host._start_objectives, "mission")
	host.multi_button = host._button(launch, "Expanded training • 2 units per player", func(): host._start_objectives(2), "mission")
	var multi_storey_button: Variant = host._button(launch, "Multi-storey objective practice · 3 in / 6 in", func(): host._start_objectives(1, host.Combat.Terrain.MULTI_STOREY_PRACTICE_LAYOUT), "mission")
	multi_storey_button.tooltip_text = "Move eligible models onto the 3-inch or 6-inch surfaces along the ruin wall. Vertical distance counts toward movement. Attacks from either surface can use Plunging Fire if the target is visible and contains a ground-level model. Project-authored exercise geometry, not an Event Companion layout."
	host.prepared_button = host._button(launch, "Prepare match • deployment + 5 rounds", host._start_prepared_match, "new_match")
	for primary: Button in [host.combat_button, host.objective_button, multi_storey_button, host.prepared_button]:
		primary.custom_minimum_size.y = 42
		host.UiTheme.apply_primary(primary)
	var saved_lists: Variant = host.MainScreenFlow.make_setup_foldout(host, lobby_right, "Advanced · models and local preparation", "Choose saved lists for local or LAN training. This uses partial rules; official army legality is not certified.")
	host._button(saved_lists, "Refresh profile lists", host._refresh_army_choices, "reload")
	var saved_lists_help := Label.new()
	saved_lists_help.text = "Choose lists on the New match screen. This section contains LAN consent and model-download options."
	saved_lists_help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	saved_lists.add_child(saved_lists_help)
	for owner in [1, 2]:
		host._button(saved_lists, "Save a copy of player %d's list to my profile" % owner, func(): host._save_selected_army(owner))
	host.auto_models = CheckBox.new()
	host.auto_models.text = "Download and link ForceOrg models automatically"
	host.auto_models.tooltip_text = "Controls other local matches. Tactical training prepares its selected ForceOrg miniatures before play, including every matched Intercessor Sergeant loadout."
	host.auto_models.button_pressed = true
	host.auto_models.toggled.connect(host._on_model_download_toggled)
	saved_lists.add_child(host.auto_models)
	host.local_model_status = Label.new()
	host.local_model_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.local_model_status.text = "Models: Compatible ForceOrg models download when a local match starts. Saved links are reused."
	saved_lists.add_child(host.local_model_status)
	host.model_play_notice = Label.new()
	host.model_play_notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.model_play_notice.max_lines_visible = -1
	host.model_play_notice.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	host.model_play_notice.visible = false
	column.add_child(host.model_play_notice)
	host.model_imports.automatic_status.connect(func(message: String):
		host.local_model_status.text = message
		host.model_play_notice.text = message
		host.model_play_notice.visible = not message.is_empty()
	)
	host._button(saved_lists, "Configure ForceOrg catalog / model variants", func(): host.match_tabs.current_tab = 2)
	host._button(saved_lists, "Retry automatic models for current match", func(): host._prepare_local_models(true))
	host._button(saved_lists, "Cancel automatic models", func(): host.model_imports.cancel_automatic())
	host.setup_notice = Label.new()
	host.setup_notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	saved_lists.add_child(host.setup_notice)
	host.saved_training_consent = CheckBox.new()
	host.saved_training_consent.text = "LAN: accept partial training rules"
	network.add_child(host.saved_training_consent)
	# Current-catalog lists cannot start until implemented unit abilities are on.
	host.unit_abilities_choice.button_pressed = true
	host._refresh_army_choices()
	host.match_tabs.set_tab_title(5, "Tools")
	var practice: Variant = host.MainScreenFlow.setup_section(host, tools, "TACTICAL TRAINING", "Practice with two local forces, contextual tips and the currently supported rules. You control both sides.")
	tools.move_child(practice.get_parent(), 0)
	host._button(practice, "Start tactical training", host._start_guided_first_session, "start_training")
	var labs: Variant = host.MainScreenFlow.make_setup_foldout(host, tools, "Advanced practice labs", "Optional rules exercises and local development tools.")
	host._button(labs, "Rules lab • mixed defense / Precision", host._start_allocation_practice, "lab")
	host._button(labs, "Local preview / disconnect", func(): host._offline("Local preview: control both sides."), "connection")
	host._button(labs, "11th edition attack sequence lab", func():
		host.session_transport.reset()
		host.get_tree().change_scene_to_file("res://scenes/attack_lab.tscn")
	)
	host.action_unit_picker = OptionButton.new()
	host.action_unit_picker.fit_to_longest_item = false
	host.action_unit_picker.custom_minimum_size.y = 36
	host.action_unit_picker.item_selected.connect(func(index: int): host.BoardRefreshPresenter.choose_action_unit(host, index))
	column.add_child(host.action_unit_picker)
	var selected_card := PanelContainer.new()
	selected_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	host.selection_panel = selected_card
	var selected_style: StyleBoxFlat = host.UiTheme.make_box(host.UiTokens.SURFACE_WELL, host.UiTokens.border_default(), host.UiTokens.RADIUS_MD, 1, 10.0, 8.0)
	selected_card.add_theme_stylebox_override("panel", selected_style)
	column.add_child(selected_card)
	host.selection_home = column
	host.selection_home_index = selected_card.get_index()
	var selected_content := VBoxContainer.new()
	selected_content.add_theme_constant_override("separation", 5)
	selected_card.add_child(selected_content)
	host.selection_card = Label.new()
	host.selection_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	host.selection_card.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.selection_card.max_lines_visible = -1
	host.selection_card.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	host.UiTheme.apply_text_style(host.selection_card, host.UiTokens.TEXT_BODY, "semibold", host.UiTokens.INK_PRIMARY)
	selected_content.add_child(host.selection_card)
	host.selection_health = ProgressBar.new()
	host.selection_health.show_percentage = false
	host.selection_health.custom_minimum_size.y = 6
	var health_fill := StyleBoxFlat.new()
	health_fill.bg_color = host.UiTokens.OK
	health_fill.set_corner_radius_all(3)
	host.selection_health.add_theme_stylebox_override("fill", health_fill)
	host.selection_health.visible = false
	selected_content.add_child(host.selection_health)
	host.selection_stats = GridContainer.new()
	host.selection_stats.visible = false
	selected_content.add_child(host.selection_stats)
	host.facing_controls = VBoxContainer.new()
	host.facing_controls.visible = false
	host.facing_controls.add_theme_constant_override("separation", 4)
	selected_content.add_child(host.facing_controls)
	host.facing_label = Label.new()
	host.facing_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.facing_label.max_lines_visible = -1
	host.facing_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	host.facing_label.add_theme_color_override("font_color", Color("d7e2e7"))
	host.facing_controls.add_child(host.facing_label)
	var facing_row := HBoxContainer.new()
	facing_row.add_theme_constant_override("separation", 6)
	host.facing_controls.add_child(facing_row)
	host.rotate_left_button = host._button(facing_row, "Rotate -15° (Shift+Q)", func(): host._rotate_preview_facing(-15.0))
	host.rotate_left_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	host.rotate_left_button.tooltip_text = "Rotate placement preview counter-clockwise by 15° (Shift+Q; plain Q spins camera). Right-click the board to place or pivot in place."
	host.rotate_right_button = host._button(facing_row, "Rotate +15° (Shift+E)", func(): host._rotate_preview_facing(15.0))
	host.rotate_right_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	host.rotate_right_button.tooltip_text = "Rotate placement preview clockwise by 15° (Shift+E; plain E spins camera). Non-circular bases pay their 11e Pivot Value once per move."
	host.reset_facing_button = host._button(facing_row, "Reset", host._reset_preview_facing)
	host.reset_facing_button.tooltip_text = "Reset preview facing to the model's current orientation."
	host.datasheet_button = Button.new()
	host.datasheet_button.text = "Datasheet"
	host.datasheet_button.tooltip_text = "Inspect the selected match profile."
	host.datasheet_button.custom_minimum_size.y = 40
	host.datasheet_button.visible = false
	host.datasheet_button.pressed.connect(host._open_selected_datasheet)
	preload("res://scripts/ui/workspace_theme.gd").decorate_button(host.datasheet_button, "datasheet")
	selected_content.add_child(host.datasheet_button)
	host.datasheet_details = ScrollContainer.new()
	host.datasheet_details.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	host.datasheet_details.focus_mode = Control.FOCUS_ALL
	host.datasheet_details.visible = false
	selected_content.add_child(host.datasheet_details)
	host.datasheet_view = host.UnitDatasheet.new()
	host.datasheet_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	host.datasheet_view.reference_folder_requested.connect(host._open_local_ability_reference_folder)
	host.datasheet_view.reference_reload_requested.connect(host._reload_local_ability_reference)
	host.datasheet_view.reference_folder_copy_requested.connect(host._copy_local_ability_reference_folder_path)
	host.datasheet_details.add_child(host.datasheet_view)
	host._build_army_panel(layer)
	host.contact_flow = preload("res://scripts/ui/decision_steps.gd").new()
	host.contact_flow.visible = false
	column.add_child(host.contact_flow)
	host.first_session_panel = PanelContainer.new()
	host.first_session_panel.visible = false
	var FirstTheme := preload("res://scripts/ui/workspace_theme.gd")
	host.first_session_panel.add_theme_stylebox_override("panel", FirstTheme.box(FirstTheme.ELEVATED, FirstTheme.GOLD, 12, 2, 2))
	column.add_child(host.first_session_panel)
	var first_session_content := VBoxContainer.new()
	first_session_content.add_theme_constant_override("separation", 7)
	host.first_session_panel.add_child(first_session_content)
	host.first_session_heading = Label.new()
	host.first_session_heading.add_theme_color_override("font_color", FirstTheme.GOLD_HIGHLIGHT)
	first_session_content.add_child(host.first_session_heading)
	host.first_session_progress = ProgressBar.new()
	host.first_session_progress.min_value = 0
	host.first_session_progress.max_value = 10
	host.first_session_progress.show_percentage = false
	host.first_session_progress.custom_minimum_size.y = 8
	first_session_content.add_child(host.first_session_progress)
	host.first_session_guide = Label.new()
	host.first_session_guide.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.first_session_guide.max_lines_visible = -1
	host.first_session_guide.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	first_session_content.add_child(host.first_session_guide)
	host.first_session_boundary = RichTextLabel.new()
	host.first_session_boundary.bbcode_enabled = true
	host.first_session_boundary.fit_content = true
	host.first_session_boundary.scroll_active = false
	first_session_content.add_child(host.first_session_boundary)
	host.first_session_experiments = Label.new()
	host.first_session_experiments.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.first_session_experiments.max_lines_visible = -1
	host.first_session_experiments.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	host.first_session_experiments.add_theme_font_size_override("font_size", 11)
	host.first_session_experiments.add_theme_color_override("font_color", Color("b7c8d2"))
	host.first_session_experiments.visible = false
	first_session_content.add_child(host.first_session_experiments)
	var keyword_heading := Label.new()
	keyword_heading.visible = false
	first_session_content.add_child(keyword_heading)
	host.first_session_terms = HFlowContainer.new()
	host.first_session_terms.add_theme_constant_override("h_separation", 6)
	host.first_session_terms.add_theme_constant_override("v_separation", 4)
	first_session_content.add_child(host.first_session_terms)
	host.decision_details = Label.new()
	host.decision_details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.decision_details.max_lines_visible = -1
	host.decision_details.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	column.add_child(host.decision_details)
	host.technical_toggle = CheckButton.new()
	host.technical_toggle.text = "Show equipment and technical details"
	host.technical_toggle.toggled.connect(func(expanded: bool): host.details.visible = expanded)
	column.add_child(host.technical_toggle)
	host.details = Label.new()
	host.details.visible = false
	host.details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.details.max_lines_visible = -1
	host.details.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	column.add_child(host.details)
	host.reanimation_help = Label.new()
	host.reanimation_help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.reanimation_help.max_lines_visible = -1
	host.reanimation_help.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	host.reanimation_help.tooltip_text = "Return within 2 inches of a surviving model present at Command entry, and within 9 inches of every unit member. Returned models cannot extend the anchor chain or create engagement with a new enemy unit. Purple previews do not restore wounds or capture objectives until confirmed."
	column.add_child(host.reanimation_help)
	host.reanimation_squad = OptionButton.new()
	column.add_child(host.reanimation_squad)
	host.reanimation_roll = host._button(column, "Roll selected unit's Reanimation D3", host._request_reanimation.bind("roll"))
	host.reanimation_model = OptionButton.new()
	column.add_child(host.reanimation_model)
	host.reanimation_model.item_selected.connect(host._reanimation_model_selected)
	host.reanimation_x = SpinBox.new()
	host.reanimation_z = SpinBox.new()
	for coordinate in [host.reanimation_x, host.reanimation_z]:
		coordinate.min_value = -50
		coordinate.max_value = 50
		coordinate.step = 0.05
		column.add_child(coordinate)
	host.reanimation_x.prefix = "Base centre X: "
	host.reanimation_z.prefix = "Base centre Z: "
	host.reanimation_place = host._button(column, "Preview model at X/Z (or right-click board)", host._request_reanimation.bind("place"))
	host.reanimation_suggest = host._button(column, "Suggest return positions", host._request_reanimation.bind("suggest"))
	host.reanimation_failure = host._button(column, "Declare selected model cannot be placed", host._request_reanimation.bind("unplaceable"))
	host.reanimation_failure.tooltip_text = "Controller declaration, recorded in the match. This does not prove that no legal position exists. The model remains destroyed."
	host.reanimation_reset = host._button(column, "Reset preview (keep original D3)", host._request_reanimation.bind("reset"))
	host.reanimation_confirm = host._button(column, "Confirm this unit's Reanimation", host._request_reanimation.bind("confirm"))
	host.awakened_help = Label.new()
	host.awakened_help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.awakened_help.max_lines_visible = -1
	host.awakened_help.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	column.add_child(host.awakened_help)
	host.awakened_target = OptionButton.new()
	host.awakened_target.fit_to_longest_item = false
	column.add_child(host.awakened_target)
	host.unit_action_help = Label.new()
	host.unit_action_help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.unit_action_help.max_lines_visible = -1
	host.unit_action_help.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	column.add_child(host.unit_action_help)
	host.unit_details_button = host._button(column, "Details for this choice", func(): host.MainScreenFlow.open_unit_choice_help(host))
	host.unit_action_picker = OptionButton.new()
	host.unit_action_picker.fit_to_longest_item = false
	host.unit_action_picker.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.unit_action_picker.clip_text = false
	host.unit_action_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	host.unit_action_picker.custom_minimum_size.x = 0
	host.unit_action_picker.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	host.unit_action_picker.item_selected.connect(func(_index: int):
		host.BoardRefreshPresenter.refresh_unit_actions(host)
		host.call_deferred("_refresh_decision_camera")
	)
	column.add_child(host.unit_action_picker)
	host.unit_action_surface_choice = OptionButton.new()
	host.unit_action_surface_choice.tooltip_text = "Choose the destination surface for this Surge placement. Vertical travel counts unless this model's rules ignore it."
	host.unit_action_surface_choice.item_selected.connect(func(_index: int): host._refresh())
	column.add_child(host.unit_action_surface_choice)
	host.doctrine_action_panel = preload("res://scripts/ui/doctrine_choice.gd").new()
	host.doctrine_action_panel.visible = false
	column.add_child(host.doctrine_action_panel)
	host.doctrine_action_panel.choice_selected.connect(func(choice: Dictionary):
		for index in range(host.unit_action_picker.item_count):
			if host.unit_action_picker.get_item_metadata(index) == choice:
				host.unit_action_picker.select(index)
				host.BoardRefreshPresenter.refresh_unit_actions(host)
				break
	)
	host.unit_action_x = SpinBox.new()
	host.unit_action_x.min_value = -100
	host.unit_action_x.max_value = 100
	host.unit_action_x.step = 0.1
	host.unit_action_x.prefix = "Ability X: "
	column.add_child(host.unit_action_x)
	host.unit_action_z = SpinBox.new()
	host.unit_action_z.min_value = -100
	host.unit_action_z.max_value = 100
	host.unit_action_z.step = 0.1
	host.unit_action_z.prefix = "Ability Z: "
	column.add_child(host.unit_action_z)
	host.unit_action_button = host._button(column, "Use ability / confirm choice", func(): host.MainCommandActions.request_unit_action(host))
	host.unit_action_button.custom_minimum_size.y = 44
	preload("res://scripts/ui/workspace_theme.gd").decorate_button(host.unit_action_button, "confirm", true)
	host.network_army_status = Label.new()
	host.network_army_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.network_army_status.max_lines_visible = -1
	host.network_army_status.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	column.add_child(host.network_army_status)
	host.network_army_picker = OptionButton.new()
	host.network_army_picker.fit_to_longest_item = false
	host.network_army_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	host.network_army_picker.custom_minimum_size.x = 0
	host.network_army_picker.clip_text = true
	host.network_army_picker.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	host.network_army_picker.item_selected.connect(host._network_army_selected)
	column.add_child(host.network_army_picker)
	host.network_army_submit = host._button(column, "Submit my army list", host._submit_saved_army)
	host.network_army_submit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	host.network_army_submit.custom_minimum_size.x = 0
	host.network_army_submit.clip_text = true
	host.network_army_submit.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	host.network_army_submit.custom_minimum_size.y = 42
	host.setup_preparation_status = Label.new()
	host.setup_preparation_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.setup_preparation_status.max_lines_visible = -1
	host.setup_preparation_status.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	host.setup_preparation_status.add_theme_color_override("font_color", Color("f2df83"))
	host.setup_preparation_status.add_theme_font_size_override("font_size", 18)
	column.add_child(host.setup_preparation_status)
	host.setup_readiness_status = Label.new()
	host.setup_readiness_status.add_theme_font_size_override("font_size", 12)
	host.setup_readiness_status.add_theme_color_override("font_color", WorkspaceTheme.MUTED)
	column.add_child(host.setup_readiness_status)
	host.setup_readiness_progress = ProgressBar.new()
	host.setup_readiness_progress.min_value = 0.0
	host.setup_readiness_progress.max_value = 1.0
	host.setup_readiness_progress.show_percentage = false
	host.setup_readiness_progress.custom_minimum_size.y = 9
	host.setup_readiness_progress.add_theme_stylebox_override("background", host._preparation_progress_style(host.UiTokens.SURFACE_WELL))
	host.setup_readiness_progress.add_theme_stylebox_override("fill", host._preparation_progress_style(host.UiTokens.GOLD))
	column.add_child(host.setup_readiness_progress)
	host.setup_required_status = Label.new()
	host.setup_required_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.setup_required_status.max_lines_visible = -1
	host.setup_required_status.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	column.add_child(host.setup_required_status)
	host.setup_saved_loadouts_status = Label.new()
	host.setup_saved_loadouts_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.setup_saved_loadouts_status.max_lines_visible = -1
	host.setup_saved_loadouts_status.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	host.setup_saved_loadouts_status.add_theme_font_size_override("font_size", host.UiTokens.TEXT_CAPTION)
	host.setup_saved_loadouts_status.add_theme_color_override("font_color", WorkspaceTheme.MUTED)
	host.setup_saved_loadouts_status.visible = false
	column.add_child(host.setup_saved_loadouts_status)
	host.setup_required_divider = host._new_setup_divider()
	column.add_child(host.setup_required_divider)
	host.setup_feedback_status = Label.new()
	host.setup_feedback_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.setup_feedback_status.max_lines_visible = -1
	host.setup_feedback_status.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	host.setup_feedback_status.add_theme_color_override("font_color", Color("8ad9a7"))
	column.add_child(host.setup_feedback_status)
	host.setup_finish_button = host._button(column, "Finish army preparations", func(): host.MainScreenFlow.request_setup_finish(host))
	host.setup_finish_button.custom_minimum_size.y = 44
	preload("res://scripts/ui/workspace_theme.gd").decorate_button(host.setup_finish_button, "confirm", true)
	host.setup_decisions_heading = Label.new()
	host.setup_decisions_heading.text = "Choose a required declaration"
	host.setup_decisions_heading.add_theme_font_size_override("font_size", 13)
	host.setup_decisions_heading.add_theme_color_override("font_color", Color("e3b75c"))
	column.add_child(host.setup_decisions_heading)
	host.setup_optional_divider = host._new_setup_divider()
	column.add_child(host.setup_optional_divider)
	host.setup_equipment_toggle = Button.new()
	host.setup_equipment_toggle.text = "OPTIONAL EQUIPMENT  ▸"
	host.setup_equipment_toggle.custom_minimum_size.y = 44
	host.setup_equipment_toggle.clip_text = true
	host.setup_equipment_toggle.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	host.setup_equipment_toggle.pressed.connect(func():
		host.setup_equipment_open = not host.setup_equipment_open
		host.setup_equipment_toggle.text = "OPTIONAL EQUIPMENT  ▾" if host.setup_equipment_open else "OPTIONAL EQUIPMENT  ▸"
		host.BoardRefreshPresenter.refresh_unit_actions(host)
		host._layout_ui()
	)
	preload("res://scripts/ui/workspace_theme.gd").decorate_button(host.setup_equipment_toggle, "settings")
	column.add_child(host.setup_equipment_toggle)
	host.setup_equipment_list = VBoxContainer.new()
	host.setup_equipment_list.add_theme_constant_override("separation", 8)
	column.add_child(host.setup_equipment_list)
	host.setup_finish_divider = host._new_setup_divider()
	column.add_child(host.setup_finish_divider)
	host.awakened_confirm = host._button(column, "Confirm Overlord attachment / standalone", func(): host.MainCommandActions.submit_awakened_attachment(host))
	host.vowed_help = Label.new()
	host.vowed_help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.vowed_help.max_lines_visible = -1
	host.vowed_help.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	column.add_child(host.vowed_help)
	host.vowed_objective = OptionButton.new()
	host.vowed_objective.fit_to_longest_item = false
	column.add_child(host.vowed_objective)
	host.vowed_confirm = host._button(column, "Confirm Vowed objective / skip", host._request_vowed_objective)
	host.doctrine_help = Label.new()
	host.doctrine_help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.doctrine_help.max_lines_visible = -1
	host.doctrine_help.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	column.add_child(host.doctrine_help)
	host.doctrine_choice = OptionButton.new()
	host.doctrine_choice.fit_to_longest_item = false
	host.doctrine_choice.item_selected.connect(func(_index: int):
		host._refresh_doctrine()
		host._promote_primary_actions()
	)
	column.add_child(host.doctrine_choice)
	host.doctrine_confirm = host._button(column, "Continue without a doctrine", host._request_combat_doctrine)
	host.doctrine_skip = host._button(column, "Continue without a doctrine", host._request_skip_combat_doctrine)
	host.doctrine_skip.visible = false
	host.oath_help = Label.new()
	host.oath_help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.oath_help.max_lines_visible = -1
	host.oath_help.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	column.add_child(host.oath_help)
	host.oath_target = OptionButton.new()
	host.oath_target.fit_to_longest_item = false
	column.add_child(host.oath_target)
	host.oath_confirm = host._button(column, "Confirm Oath of Moment target", host._request_oath_target)
	host.reaction_help = Label.new()
	host.reaction_help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.reaction_help.max_lines_visible = -1
	host.reaction_help.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	column.add_child(host.reaction_help)
	host.reaction_dice_hint = Label.new()
	host.reaction_dice_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.reaction_dice_hint.max_lines_visible = -1
	host.reaction_dice_hint.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	column.add_child(host.reaction_dice_hint)
	host.reaction_dice = HFlowContainer.new()
	host.reaction_dice.add_theme_constant_override("h_separation", 6)
	host.reaction_dice.add_theme_constant_override("v_separation", 6)
	column.add_child(host.reaction_dice)
	host.reaction_die = OptionButton.new()
	host.reaction_die.fit_to_longest_item = false
	host.reaction_die.item_selected.connect(func(_index: int): host._refresh())
	column.add_child(host.reaction_die)
	host.reaction_squad = OptionButton.new()
	host.reaction_squad.item_selected.connect(func(_index: int): host._refresh())
	column.add_child(host.reaction_squad)
	host.reaction_roll = host._button(column, "Keep result · 0 CP", func(): host._request_command_reaction(""))
	host.reaction_use_row = HBoxContainer.new()
	host.reaction_use_row.add_theme_constant_override("separation", 6)
	column.add_child(host.reaction_use_row)
	host.reaction_use_icon = host.CombatSymbol.new()
	host.reaction_use_icon.kind = "Reroll"
	host.reaction_use_row.add_child(host.reaction_use_icon)
	host.reaction_use = host._button(host.reaction_use_row, "Command Re-roll · 1 CP", host._request_use_reaction)
	host.reaction_use.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.reaction_use.clip_text = false
	host.reaction_use.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	host.reaction_roll.custom_minimum_size.y = 44
	host.reaction_use.custom_minimum_size.y = 44
	host.reaction_sudden_row = HBoxContainer.new()
	host.reaction_sudden_row.add_theme_constant_override("separation", 6)
	column.add_child(host.reaction_sudden_row)
	host.reaction_sudden_icon = host.CombatSymbol.new()
	host.reaction_sudden_icon.kind = "Reroll"
	host.reaction_sudden_row.add_child(host.reaction_sudden_icon)
	host.reaction_sudden = host._button(host.reaction_sudden_row, "Sudden Storm: re-roll Advance • 0 CP", func():
		var window: Variant = host.Combat.Stratagems.pending(host.state)
		var reroll_source := "sudden-storm"
		if window.get("valour", false): reroll_source = "unstoppable-valour"
		elif window.get("master_shadows", false): reroll_source = "master-shadows"
		elif window.get("supercharged", false): reroll_source = "supercharged-engines"
		elif window.get("stormseers_wisdom", false): reroll_source = "stormseers-wisdom"
		elif window.get("honour_vigilance", false): reroll_source = "honour-of-vigilance"
		elif window.get("wrath_chapter", false): reroll_source = "wrath-of-the-chapter"
		host._request_command_reaction(reroll_source)
	)
	host.reaction_sudden.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.reaction_sudden.clip_text = false
	host.reaction_sudden.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	host.movement_choice = OptionButton.new()
	var movement_options := [
		{"label": "Normal move", "type": "normal"},
		{"label": "Advance (D6)", "type": "advance"},
		{"label": "Fall Back: Ordered Retreat", "type": "ordered_retreat"},
		{"label": "Fall Back: Desperate Escape", "type": "desperate_escape"},
		{"label": "Remain stationary", "type": "stationary"},
		{"label": "Transdimensional Displacement", "type": "transdimensional_advance"}
	]
	for option: Dictionary in movement_options:
		host.movement_choice.add_item(str(option.label))
		host.movement_choice.set_item_tooltip(host.movement_choice.item_count - 1, host.KeywordGlossary.describe_move_type(str(option.type)))
	host.movement_choice.tooltip_text = "Choose a move type. Hover an option for its eligibility and consequences under Core Rules §09."
	host.movement_choice.item_selected.connect(func(_index: int): host._refresh())
	column.add_child(host.movement_choice)
	host.movement_elevation_choice = OptionButton.new()
	host.movement_elevation_choice.fit_to_longest_item = false
	host.movement_elevation_choice.tooltip_text = "Choose the height for right-click placement. Without Take to the Skies, ordinary terrain access and vertical distance apply to FLY models too. Take to the Skies lets FLY models pass through all models and terrain while ignoring vertical distance, with a 2-inch maximum-move reduction unless the unit has HOVER."
	host.movement_elevation_choice.item_selected.connect(func(_index: int): host._refresh())
	column.add_child(host.movement_elevation_choice)
	host.sudden_onslaught_choice = CheckBox.new()
	host.sudden_onslaught_choice.text = "Sudden Onslaught • spend 1 CP to set Advance to 6"
	host.sudden_onslaught_choice.tooltip_text = "Stormlance Task Force Stratagem. Declare it when this Mounted/Speeder unit is selected to Advance; replace its Advance D6 with 6 before other modifiers. It uses the unit's one stratagem for this phase."
	host.sudden_onslaught_choice.toggled.connect(func(_active: bool): host._refresh())
	column.add_child(host.sudden_onslaught_choice)
	host.take_to_skies_choice = CheckBox.new()
	host.take_to_skies_choice.text = "Take to the Skies • FLY unit"
	host.take_to_skies_choice.tooltip_text = "Declare before moving (and before rolling Advance). FLY models can move through all models and terrain. Maximum move is reduced by 2 inches unless the unit has HOVER."
	host.take_to_skies_choice.toggled.connect(func(_active: bool): host._refresh())
	column.add_child(host.take_to_skies_choice)
	host.movement_choices = preload("res://scripts/ui/movement_choices.gd").new()
	column.add_child(host.movement_choices)
	host.movement_choices.choice_selected.connect(func(index: int): host.movement_choice.select(index); host._refresh())
	host.select_squad_button = host._button(column, "Select whole squad", host._toggle_select_whole_squad)
	host.select_squad_button.tooltip_text = "Select all living models in the selected squad for formation movement (or double-click / drag a box over models)."
	host.select_squad_button.visible = false
	host.begin_move_button = host._button(column, "Begin move", host._request_begin_movement)
	host.begin_move_button.tooltip_text = "Start the selected move for the unit. Review any roll or required decision before placing models; positions are committed only when you confirm squad movement."
	host.escape_wound_button = host._button(column, "Allocate escape wound to selected model", host._request_escape_wound)
	host.finish_move_button = host._button(column, "Confirm move", func(): host._request_finish_movement(false))
	host.finish_move_button.tooltip_text = "Confirm the current model positions for this move. The movement validator checks distance, placement and coherency before applying them."
	host.cancel_move_button = host._button(column, "Cancel pending movement", func(): host._request_finish_movement(true))
	host.abandon_move_button = host._button(column, "Abandon Fall Back (retain casualties)", host._request_abandon_fall_back)
	host.coherency_button = host._button(column, "Remove selected model for coherency", host._request_coherency_removal)
	host.allocate_button = host._button(column, "Allocate next damaging attack to selected model", host._request_allocate_damage)
	host.allocate_button.custom_minimum_size.y = 40
	host.allocate_button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.precision_skip = host._button(column, "Do not use Precision", host._request_skip_precision)
	host.precision_skip.custom_minimum_size.y = 40
	host.defense_steps = Label.new()
	host.defense_steps.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.defense_steps.max_lines_visible = -1
	host.defense_steps.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	column.add_child(host.defense_steps)
	host.defense_picker = OptionButton.new()
	host.defense_picker.fit_to_longest_item = false
	host.defense_picker.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.defense_picker.clip_text = false
	host.defense_picker.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	host.defense_picker.item_selected.connect(func(index: int):
		if host._ui_refresh_depth > 0: return
		host.selected = host.defense_picker.get_item_id(index)
		host._refresh()
	)
	column.add_child(host.defense_picker)
	host.action_objective = OptionButton.new()
	column.add_child(host.action_objective)
	host.action_button = host._button(column, "Start Secure Ground (custom action)", host._request_action)
	host.end_button = host._button(column, "End turn", host._confirm_or_request_end)
	host.end_button.set_meta("is_phase_end", true)
	host.UiTheme.apply_phase_end(host.end_button)
	host.charge_button = host._button(column, "Roll charge (2D6)", host._request_charge_roll)
	host.charge_button.tooltip_text = host.KeywordGlossary.describe_charge_roll()
	host.take_to_skies_charge_choice = CheckBox.new()
	host.take_to_skies_charge_choice.text = "Take to the Skies • FLY unit"
	host.take_to_skies_charge_choice.tooltip_text = "Declare before rolling the charge. FLY models can move through all models and terrain while resolving this move. Reduce maximum charge distance by 2 inches unless the unit has HOVER."
	host.take_to_skies_charge_choice.toggled.connect(func(_active: bool): host._refresh())
	column.add_child(host.take_to_skies_charge_choice)
	host.charge_targets = VBoxContainer.new()
	host.charge_targets.visible = false
	column.add_child(host.charge_targets)
	host.charge_target_notes = Label.new()
	host.charge_target_notes.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.charge_target_notes.max_lines_visible = -1
	host.charge_target_notes.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	host.charge_target_notes.add_theme_color_override("font_color", Color("f2b1a0"))
	host.charge_target_notes.visible = false
	host.charge_targets.add_child(host.charge_target_notes)
	host.begin_contact_button = host._button(column, "Begin contact movement", host._request_begin_contact)
	host.tactical_focus_button = host._button(column, "Tactical Focus (1 CP) and begin consolidation", host._request_tactical_focus_contact)
	host.tactical_focus_button.visible = false
	host.devout_push_button = host._button(column, "Devout Push (1 CP) and begin pile-in", host._request_devout_push_contact)
	host.devout_push_button.visible = false
	host.consolidation_objective = OptionButton.new()
	column.add_child(host.consolidation_objective)
	host.contact_enemy = OptionButton.new()
	column.add_child(host.contact_enemy)
	host.contact_elevation_choice = OptionButton.new()
	host.contact_elevation_choice.tooltip_text = "Choose the surface for this model's contact move. Vertical distance counts unless this FLY model is taking to the skies or has Reiver Grapnel Launchers."
	host.contact_elevation_choice.item_selected.connect(func(_index: int): host._refresh())
	column.add_child(host.contact_elevation_choice)
	host.confirm_contact_button = host._button(column, "Confirm contact movement", func(): host._request_finish_contact(false))
	host.cancel_contact_button = host._button(column, "Cancel contact placement (retain roll)", func(): host._request_finish_contact(true))
	host.lethal_choice = CheckBox.new()
	host.lethal_choice.text = "Use Lethal Hits automatic wounds"
	host.lethal_choice.tooltip_text = host.KeywordGlossary.describe_lethal_choice()
	host.lethal_choice.button_pressed = true
	column.add_child(host.lethal_choice)
	host.plan_begin = host._button(column, "Plan attacks", host._begin_attack_plan)
	host.shooting_complete = Label.new()
	host.shooting_complete.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.shooting_complete.max_lines_visible = -1
	host.shooting_complete.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	host.shooting_complete.text = "✓ Shooting complete"
	column.add_child(host.shooting_complete)
	host.plan_steps = Label.new()
	host.plan_steps.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.plan_steps.max_lines_visible = -1
	host.plan_steps.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	column.add_child(host.plan_steps)
	host.plan_assignment_status = Label.new()
	host.plan_assignment_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.plan_assignment_status.max_lines_visible = -1
	host.plan_assignment_status.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	host.plan_assignment_status.add_theme_font_size_override("font_size", 12)
	host.plan_assignment_status.add_theme_color_override("font_color", Color("d6e0e4"))
	column.add_child(host.plan_assignment_status)
	host.plan_hail = OptionButton.new()
	host.plan_hail.fit_to_longest_item = false
	host.plan_hail.tooltip_text = "Optional Hail of Bolts target, selected before confirming all attacks. Only bolt rifles assigned to this unit gain +2 attacks."
	host.plan_hail.item_selected.connect(func(index: int):
		if host.attack_draft.is_empty(): return
		host.attack_draft.hail_target = -1 if index == 0 else host.plan_hail.get_item_id(index)
		host._refresh())
	column.add_child(host.plan_hail)
	host.indirect_choice = CheckBox.new()
	host.indirect_choice.text = "Use Indirect Shooting"
	host.indirect_choice.tooltip_text = "For an unengaged unit that did not Advance and has an Indirect Fire weapon: indirect attacks grant cover, cannot re-roll hits, and unmodified 1–5 fail (1–3 if stationary and a friendly unit sees the target)."
	host.indirect_choice.toggled.connect(func(value: bool):
		if host.attack_draft.is_empty(): return
		host.attack_draft.indirect_shooting = value
		host._refresh())
	column.add_child(host.indirect_choice)
	host.plan_weapon = OptionButton.new()
	host.plan_weapon.fit_to_longest_item = false
	host.plan_weapon.tooltip_text = "Hover a weapon profile to read explanations for its listed 11e abilities. Only the mechanics enabled by this match are resolved."
	host.plan_weapon.item_selected.connect(func(_index: int): host._refresh())
	column.add_child(host.plan_weapon)
	host.plan_target = OptionButton.new()
	host.plan_target.fit_to_longest_item = false
	host.plan_target.tooltip_text = host.KeywordGlossary.describe_attack_target()
	host.plan_target.item_selected.connect(func(_index: int): host._refresh())
	column.add_child(host.plan_target)
	host.plan_amount = SpinBox.new()
	host.plan_amount.min_value = 1
	host.plan_amount.step = 1
	column.add_child(host.plan_amount)
	host.plan_add = host._button(column, "Assign", host._assign_attack)
	host.plan_assign_all = host._button(column, "Assign all ready models to target", host._assign_all_attack)
	host.plan_assign_all.tooltip_text = "Assign every not-yet-assigned living model with a legal weapon for the selected target. Split-fire adjustments stay available per model afterwards."
	host.plan_clear = host._button(column, "Clear this model", host._clear_attack_model)
	host.plan_summary = Label.new()
	host.plan_summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.plan_summary.max_lines_visible = -1
	host.plan_summary.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	host.plan_summary.add_theme_color_override("font_color", Color("d8e3e7"))
	column.add_child(host.plan_summary)
	var CombatPreviewStrip := preload("res://scripts/ui/combat_preview_strip.gd")
	host.combat_preview_strip = CombatPreviewStrip.new()
	column.add_child(host.combat_preview_strip)
	host.damage_preview = Label.new()
	host.damage_preview.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.damage_preview.max_lines_visible = -1
	host.damage_preview.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	host.damage_preview.add_theme_color_override("font_color", Color("f2c879"))
	column.add_child(host.damage_preview)
	host.plan_confirm = host._button(column, "Confirm attacks", host._confirm_attack_plan)
	host.plan_cancel = host._button(column, "Cancel plan", func(): host.attack_draft = {}; host._refresh())
	host.status = Label.new()
	host.status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	host.status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.status.max_lines_visible = -1
	host.status.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	host.status.text = "Local preview: control both sides."
	column.add_child(host.status)
	column.move_child(host.status, 0)

	host.controls_help = Label.new()
	host.controls_help.text = "Left: select miniature • Right: move / target\nWheel: zoom • Middle drag: orbit"
	column.add_child(host.controls_help)
	host.result_summary = Label.new()
	host.result_summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.result_summary.max_lines_visible = -1
	host.result_summary.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	host.result_summary.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_child(host.result_summary)
	host.health_overlay_toggle = CheckButton.new()
	host.health_overlay_toggle.text = "Show Wounds and status above models"
	host.health_overlay_toggle.tooltip_text = "W means Wounds; each tag shows current/maximum Wounds plus a bar. Green means over 50%, amber means over 25% through 50%, and red means 25% or less. A Battle-shocked model reads Shocked above it even when this overlay is hidden. The selected model also shows OC and Moved status in its wound tag."
	host.health_overlay_toggle.button_pressed = true
	host.health_overlay_toggle.toggled.connect(func(_enabled: bool): host._refresh_health_tags())
	column.add_child(host.health_overlay_toggle)
	host.board_feedback_toggle = CheckButton.new()
	host.board_feedback_toggle.text = "Animate board and camera"
	host.board_feedback_toggle.button_pressed = true
	host.board_feedback_toggle.tooltip_text = "Animate camera focus, models and attack links. A gold line marks a pending attack's weapon and target. After the result, a warm line means damage was applied and a cool line means no damage. These are schematic cues, not projectile paths or visibility checks."
	host.board_feedback_toggle.toggled.connect(func(enabled: bool):
		if not enabled:
			host._stop_camera_motion()
			host.attack_feedback.clear()
			host._finish_casualty_feedback()
			host._clear_board_feedback()
	)
	column.add_child(host.board_feedback_toggle)
	host.auto_frame_toggle = CheckButton.new()
	host.auto_frame_toggle.text = "Auto-frame decisions"
	host.auto_frame_toggle.button_pressed = true
	host.auto_frame_toggle.tooltip_text = "Frame the unit involved in supported decisions. Pan, orbit or zoom takes manual control until the next decision. Camera only."
	host.auto_frame_toggle.toggled.connect(func(enabled: bool):
		host._stop_camera_motion()
		if enabled:
			host.last_camera_key = ""
			host.call_deferred("_refresh_decision_camera")
	)
	column.add_child(host.auto_frame_toggle)
	host.dice_toggle = CheckButton.new()
	host.dice_toggle.text = "Show attack details"
	host.dice_toggle.tooltip_text = "Open the recorded attack breakdown and final D6 faces. This does not generate a new roll."
	host.dice_toggle.visible = false
	host.dice_toggle.toggled.connect(host._set_dice_details_visible)
	preload("res://scripts/ui/workspace_theme.gd").decorate_button(host.dice_toggle, "dice")
	column.add_child(host.dice_toggle)
	host.dice_visual = VBoxContainer.new()
	host.dice_visual.add_theme_constant_override("separation", 5)
	column.add_child(host.dice_visual)
	var dice_heading := Label.new()
	dice_heading.text = "RECORDED D6"
	host.dice_visual.add_child(dice_heading)
	var dice_explanation := Label.new()
	dice_explanation.text = "Final faces used by the attack. The brief reveal shows these saved values; it does not roll again."
	dice_explanation.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dice_explanation.max_lines_visible = -1
	dice_explanation.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	dice_explanation.add_theme_color_override("font_color", Color("aeb9c0"))
	host.dice_visual.add_child(dice_explanation)
	host.dice_audit_label = Label.new()
	host.dice_audit_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.dice_audit_label.max_lines_visible = -1
	host.dice_audit_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	host.dice_audit_label.visible = false
	var dice_audit_toggle := CheckButton.new()
	dice_audit_toggle.text = "Show dice record"
	dice_audit_toggle.tooltip_text = "Show where these faces were recorded. Entry numbers and chain text are not a rule and do not change the result."
	dice_audit_toggle.toggled.connect(func(expanded: bool): host.dice_audit_label.visible = expanded)
	host.dice_visual.add_child(dice_audit_toggle)
	host.dice_visual.add_child(host.dice_audit_label)
	host.dice_animation_toggle = CheckButton.new()
	host.dice_animation_toggle.text = "Animate dice reveals"
	host.dice_animation_toggle.button_pressed = true
	host.dice_animation_toggle.tooltip_text = "Briefly reveal each final face already rolled by the game. This does not generate or change dice."
	host.dice_visual.add_child(host.dice_animation_toggle)
	host.combat_audio_toggle = CheckButton.new()
	host.combat_audio_toggle.text = "Combat sound cues"
	host.combat_audio_toggle.button_pressed = true
	host.combat_audio_toggle.toggled.connect(func(enabled: bool):
		host.combat_tray.sound_enabled = enabled
		if not enabled:
			host.combat_tray.sound.stop()
			host.combat_tray.confirm_sound.stop()
			host.combat_tray.impact_sound.stop()
	)
	host.dice_visual.add_child(host.combat_audio_toggle)
	var tray := PanelContainer.new()
	var tray_style := StyleBoxFlat.new()
	tray_style.bg_color = Color("191d21")
	tray_style.border_color = Color("756646")
	tray_style.set_border_width_all(1)
	tray_style.set_corner_radius_all(10)
	tray_style.content_margin_left = 9
	tray_style.content_margin_right = 9
	tray_style.content_margin_top = 9
	tray_style.content_margin_bottom = 9
	tray_style.shadow_color = Color(0, 0, 0, 0.28)
	tray_style.shadow_size = 3
	tray_style.shadow_offset = Vector2(0, 2)
	tray.add_theme_stylebox_override("panel", tray_style)
	host.dice_visual.add_child(tray)
	host.dice_visual_rolls = HFlowContainer.new()
	host.dice_visual_rolls.add_theme_constant_override("h_separation", 4)
	host.dice_visual_rolls.add_theme_constant_override("v_separation", 4)
	host.dice_visual_rolls.custom_minimum_size = Vector2(0, 64)
	host.dice_visual_rolls.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tray.add_child(host.dice_visual_rolls)
	host.log_toggle = CheckButton.new()
	host.log_toggle.text = "Show combat history"
	host.log_toggle.toggled.connect(func(expanded: bool): host.event_log.visible = host.combat_enabled and expanded)
	preload("res://scripts/ui/workspace_theme.gd").decorate_button(host.log_toggle, "history")
	column.add_child(host.log_toggle)
	host.event_log = RichTextLabel.new()
	host.event_log.visible = false
	host.event_log.custom_minimum_size = Vector2(0, 130)
	host.event_log.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_child(host.event_log)
	host.deployment_card = PanelContainer.new()
	column.add_child(host.deployment_card)
	host.deployment_help = Label.new()
	host.deployment_help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.deployment_help.max_lines_visible = -1
	host.deployment_help.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	host.deployment_card.add_child(host.deployment_help)
	host.deployment_suggested_button = host._button(column, "Deploy suggested positions", host._request_deployment_suggested)
	host.deployment_preset_button = host._button(column, "Use preview positions", host._request_deployment_preset)
	host.deployment_confirm_button = host._button(column, "Confirm deployment", host._request_end)
	host.blockers_button = host._button(column, "Why unavailable?", host._open_blockers_help)
	host.waiting_unit_picker = OptionButton.new()
	host.waiting_unit_picker.fit_to_longest_item = false
	host.waiting_unit_picker.tooltip_text = "Inspect your units while the other player decides. Selection and Focus are local only; no action is submitted."
	host.waiting_unit_picker.item_selected.connect(host._inspect_waiting_unit)
	column.add_child(host.waiting_unit_picker)
	host.waiting_activity = VBoxContainer.new()
	column.add_child(host.waiting_activity)
	var activity_heading := Label.new()
	activity_heading.text = "Last recorded"
	activity_heading.add_theme_color_override("font_color", Color("a5afb5"))
	host.waiting_activity.add_child(activity_heading)
	host.waiting_activity_text = Label.new()
	host.waiting_activity_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.waiting_activity_text.max_lines_visible = -1
	host.waiting_activity_text.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	host.waiting_activity.add_child(host.waiting_activity_text)
	host._button(host.waiting_activity, "View history", host._open_waiting_history)
	host._build_action_groups(column)
	var FactionActionsPanel := preload("res://scripts/ui/faction_actions_panel.gd")
	host.faction_actions_panel = FactionActionsPanel.new()
	host.faction_actions_panel.action_requested.connect(func(descriptor: Dictionary): host.MainCommandActions.apply_faction_interactive_action(host, descriptor))
	host.faction_actions_panel.placement_requested.connect(func(descriptor: Dictionary): host.BoardViewController.begin_pending_placement(host, descriptor))
	host.faction_actions_panel.placement_auto_requested.connect(func(descriptor: Dictionary):
		host.BoardViewController.clear_pending_placement(host)
		host.MainCommandActions.apply_faction_interactive_action(host, descriptor))
	host.faction_actions_panel.placement_cancel_requested.connect(func(): host.BoardViewController.clear_pending_placement(host))
	column.add_child(host.faction_actions_panel)
	column.move_child(host.status, 0)
	# Keep the current decision separate from reference material and preferences.
	var reference: Variant = host._scroll_column(host.match_tabs, "Help")
	host.help_scroll = reference.get_parent() as ScrollContainer
	host.first_session_panel.reparent(reference)
	var diagnostics: Variant = host._scroll_column(host.match_tabs, "Diagnostics")
	host.diagnostics_scroll = diagnostics.get_parent() as ScrollContainer
	var asset_status: Variant = host.MainScreenFlow.setup_section(host, diagnostics, "Asset status", "Local miniature preparation and technical details.")
	host.model_play_notice.reparent(asset_status)
	var field_guide := RichTextLabel.new()
	field_guide.bbcode_enabled = true
	field_guide.fit_content = true
	field_guide.scroll_active = false
	field_guide.text = "[color=#e3b75c][b]TURN RAIL[/b][/color]\nThe gold phase is active. R# and P# show the round and active player; the decision line identifies who has priority now.\n\n[color=#e3b75c][b]CURRENT ACTION[/b][/color]\nThe banner below the rail names who acts and the next required task. Follow the available controls in the Command panel; phase progression stays gated while required choices remain.\n\n[color=#e3b75c][b]ARMY LIST[/b][/color]\nThe left panel keeps the selected model and the active player's units. Each model is named by its place in the unit, such as Intercessor Sergeant and Intercessor 1. Other squads use their unit names too; a Sergeant label appears only when that unit has a sergeant model. Rows show wounds or Destroyed/Reserves, and the unit row shows Steady or Battle-shocked. Choosing a row selects that model and frames it. The arrow beside a unit hides its models. Models folds or expands every unit. Hide closes the panel. Choose Army in Tools to reopen it.\n\n[color=#e3b75c][b]TABLE CONTROLS[/b][/color]\nLeft-click a miniature to select it. Right-click to place a move or choose a target. Use the wheel to zoom, middle-drag to orbit and the camera pan keys shown in Settings to pan. In Tools, Selected unit centers the selected unit. Player 1 side and Player 2 side return the camera to that player's table edge. The P1 and P2 marks stay on those edges.\n\n[color=#e3b75c][b]PANEL NAVIGATION[/b][/color]\nWhen a panel opens, focus moves to its first available control. Use Tab or the arrow keys to move between controls and Enter/Space to activate. Escape/Cancel closes a tactical overlay. From the match board or local-player handoff it opens the match menu; Escape in that menu returns to the match. The handoff prompt returns without revealing the pending decision.\n\n[color=#e3b75c][b]SQUAD FORMATION MOVEMENT[/b][/color]\nIn Movement or Deployment, left-drag a box over your models to select several at once, then right-click the destination to place the whole formation. Double-click a model or press G to toggle between selecting the whole squad and a single model; the Select whole squad button does the same. Shift+Click adds or removes one model from the current selection. Shift+Q/E rotates the formation preview before placing. If some models are blocked, the ready models stage, the blocked ones stay selected, and you can right-click a new destination for the remaining stragglers.\n\n[color=#e3b75c][b]REACTION AUTO-PASS (YIELD)[/b][/color]\nOptional 0 CP reaction and keep-roll prompts never spend CP and never skip a mandatory choice. Press Y, use the Yield chip in the top bar, or choose Player 1/2 auto-pass in Tools to cycle Off, Phase, or Round for the current seat. While armed, eligible optional prompts are declined automatically until the phase or round ends.\n\n[color=#e3b75c][b]READ-ONLY PANELS[/b][/color]\nThe army list, Help, Settings and the battle log are local screens. Reading them does not submit a gameplay action. LAN matches continue while they are open."
	reference.add_child(field_guide)
	reference.add_child(host.WeaponKeywordHelp.new())
	var inspector_btn: Button = host._button(reference, "Capability Provenance Inspector…", func():
		var CapInspector := preload("res://scripts/ui/capability_inspector.gd")
		var ThemeRes := preload("res://scripts/ui/workspace_theme.gd")
		var cap_existing: AcceptDialog = host.get_node_or_null("HelpCapabilityInspectorDialog") as AcceptDialog
		if cap_existing != null:
			var body_panel: Node = cap_existing.get_node_or_null("CapabilityInspector")
			if body_panel != null and body_panel.has_method("refresh"):
				body_panel.call("refresh", host.state)
			cap_existing.popup_centered(Vector2i(860, 560))
			return
		var cap_dlg := AcceptDialog.new()
		cap_dlg.name = "HelpCapabilityInspectorDialog"
		cap_dlg.title = "11e Capability Provenance Inspector"
		cap_dlg.theme = ThemeRes.create()
		var cap_panel := CapInspector.new()
		cap_panel.name = "CapabilityInspector"
		cap_panel.custom_minimum_size = Vector2(820, 480)
		cap_panel.match_state = host.state
		cap_dlg.add_child(cap_panel)
		host.add_child(cap_dlg)
		cap_dlg.popup_centered(Vector2i(860, 560))
	)
	inspector_btn.tooltip_text = "Inspect supported, blocked, source-checked, and runtime-enabled 11e capabilities."
	host.blockers_reference = Label.new()
	host.blockers_reference.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.blockers_reference.max_lines_visible = -1
	host.blockers_reference.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	reference.add_child(host.blockers_reference)
	host.blockers_rules_toggle = CheckButton.new()
	host.blockers_rules_toggle.text = "Show rule references"
	reference.add_child(host.blockers_rules_toggle)
	host.blockers_rules = Label.new()
	host.blockers_rules.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.blockers_rules.max_lines_visible = -1
	host.blockers_rules.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	host.blockers_rules.visible = false
	reference.add_child(host.blockers_rules)
	host.blockers_rules_toggle.toggled.connect(func(expanded: bool): host.blockers_rules.visible = expanded)
	host.unit_choice_reference = Label.new()
	host.unit_choice_reference.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.unit_choice_reference.max_lines_visible = -1
	host.unit_choice_reference.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	reference.add_child(host.unit_choice_reference)
	host.reaction_reference = Label.new()
	host.reaction_reference.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.reaction_reference.max_lines_visible = -1
	host.reaction_reference.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	reference.add_child(host.reaction_reference)
	host.reaction_die.reparent(reference)
	host.defense_reference = Label.new()
	host.defense_reference.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.defense_reference.max_lines_visible = -1
	host.defense_reference.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	reference.add_child(host.defense_reference)
	host.contact_reference = Label.new()
	host.contact_reference.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.contact_reference.max_lines_visible = -1
	host.contact_reference.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	reference.add_child(host.contact_reference)
	host.movement_reference = Label.new()
	host.movement_reference.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.movement_reference.max_lines_visible = -1
	host.movement_reference.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	reference.add_child(host.movement_reference)
	host.attack_reference = Label.new()
	host.attack_reference.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.attack_reference.max_lines_visible = -1
	host.attack_reference.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	host.attack_reference.text = "Attacks: select a model, choose its weapon and target, then Assign. Repeat for other models. Review the assignments before confirming. Cancel discards the draft."
	reference.add_child(host.attack_reference)
	for control: Control in [host.technical_toggle, host.details]: control.reparent(diagnostics)
	for control: Control in [host.decision_details, host.health_overlay_toggle, host.board_feedback_toggle, host.auto_frame_toggle, host.log_toggle, host.event_log, host.controls_help]:
		control.reparent(reference)
	host.tutorial_details_toggle = host._button(first_session_content, "Show help and rule terms", func():
		host.tutorial_extra.visible = not host.tutorial_extra.visible
		host.tutorial_details_toggle.text = "Hide help and rule terms" if host.tutorial_extra.visible else "Show help and rule terms"
	)
	host.tutorial_extra = VBoxContainer.new()
	host.tutorial_extra.add_theme_constant_override("separation", 6)
	first_session_content.add_child(host.tutorial_extra)
	host.tutorial_extra.visible = false
	for control: Control in [host.first_session_boundary, host.first_session_experiments, host.first_session_terms]: control.reparent(host.tutorial_extra)
	# Keep the current instruction in the command panel; optional explanation stays collapsed.
	host.first_session_guide.add_theme_font_size_override("font_size", 17)
	host.first_session_guide.custom_minimum_size.x = 0
	host.first_session_guide.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# A required choice may be long; phase navigation must not scroll out of reach.
	host.action_groups.phase.container.reparent(host.command_panel_phase_slot if host.command_panel_phase_slot != null else header)
	host.end_button.custom_minimum_size.y = 40
	host.UiTheme.apply_phase_end(host.end_button)
	host.match_tabs.current_tab = 0
	setup.get_parent().visible = true
	host.guide_panel = PanelContainer.new()
	host.guide_panel.theme = host.UiTheme.build()
	host.guide_panel.add_theme_stylebox_override("panel", host.UiTheme.make_box(host.UiTokens.SURFACE_BASE, host.UiTokens.border_default(), host.UiTokens.RADIUS_MD, 1, 10.0, 10.0, 8))
	layer.add_child(host.guide_panel)
	var guide_margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]: guide_margin.add_theme_constant_override("margin_" + side, 12)
	host.guide_panel.add_child(guide_margin)
	var guide_column := VBoxContainer.new()
	guide_margin.add_child(guide_column)
	host.guides_toggle = CheckBox.new()
	host.guides_toggle.text = "Show tactical ranges"
	host.guides_toggle.button_pressed = true
	host.guides_toggle.toggled.connect(func(enabled: bool):
		host.guides.visible = enabled
		host._update_guides()
	)
	guide_column.add_child(host.guides_toggle)
	var guide_scroll := ScrollContainer.new()
	guide_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	guide_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	guide_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	guide_scroll.custom_minimum_size = Vector2(0, 72)
	guide_column.add_child(guide_scroll)
	host.guide_label = Label.new()
	host.guide_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.guide_label.max_lines_visible = -1
	host.guide_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	host.guide_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	guide_scroll.add_child(host.guide_label)
	host._build_command_panel(layer)
	var menu_layer := CanvasLayer.new()
	menu_layer.layer = 10
	host.add_child(menu_layer)
	host.main_menu = host.MainMenuScene.instantiate()
	menu_layer.add_child(host.main_menu)
	host.main_menu.start_guided_requested.connect(host._menu_start_guided)
	host.main_menu.training_summary.text = host.TrainingRoster.Tactical.summary()
	host.main_menu.refresh_training_presentation()
	host.main_menu.training_sides_changed.connect(host._set_training_swap)
	host.main_menu.resume_requested.connect(host._menu_resume)
	host.main_menu.recovery_browse_requested.connect(host._open_saved_matches)
	host.main_menu.recovery_dismiss_requested.connect(host._dismiss_recovery_notice)
	host.main_menu.new_match_requested.connect(host._open_new_match_workspace)
	host.main_menu.exit_match_requested.connect(host._exit_match_to_title_screen)
	host.main_menu.exit_application_requested.connect(func(): host.get_tree().quit())
	host.main_menu.section_requested.connect(host._open_menu_section)
	host.main_menu.help_requested.connect(host._open_title_field_guide)
	host.main_menu.settings_requested.connect(host._open_settings_screen)
	host.main_menu.saved_results_requested.connect(host._open_saved_results)
	host.main_menu.history_requested.connect(host._open_history_screen)
	host.main_menu.save_requested.connect(host._save_from_match_menu)
	host.main_menu.battlefield_editor_requested.connect(host._open_battlefield_editor)
	host.main_menu.classic_battles_requested.connect(Callable(host, "_open_classic_battles_dialog").bind(0, ""))
	var classic_dialog: ClassicBattlesDialog = ClassicBattlesDialog.new()
	host.classic_battles_dialog = classic_dialog
	menu_layer.add_child(classic_dialog)
	classic_dialog.launch_battle_requested.connect(Callable(host, "_launch_classic_battle"))
	classic_dialog.load_battle_setup_requested.connect(Callable(host, "_apply_classic_battle_to_setup"))
	classic_dialog.assign_formation_requested.connect(Callable(host, "_assign_classic_formation"))
	classic_dialog.clone_formation_requested.connect(Callable(host, "_clone_classic_formation_to_builder"))
	host.army_builder.formation_templates_requested.connect(Callable(host, "_open_classic_formations_for_faction"))
	host._build_tactical_overlay()
	if host.m11_session != null:
		host.m11_session.build_chat_panel(host)
	host.saved_matches_browser.load_requested.connect(host._load_saved_match_slot)
	host.saved_matches_browser.save_requested.connect(host._save_current_match_to_slot)
	host.main_menu.visible = true
	host.main_menu.focus_primary_action()
	host.sidebar_panel.visible = false
	host.guide_panel.visible = false
	host.combat_hud.visible = false
	var perf_layer := CanvasLayer.new()
	perf_layer.layer = 30
	host.add_child(perf_layer)
	host.perf_overlay = host.PerfOverlay.new()
	host.perf_overlay.metrics = host.perf_metrics
	perf_layer.add_child(host.perf_overlay)
