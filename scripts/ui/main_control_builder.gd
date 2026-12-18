extends RefCounted
## `_build_board` extracted from main.gd; the host owns controls and state.
const BaseGeometry = preload("res://scripts/edition_11/base_geometry.gd")
const BoardPrimitives = preload("res://scripts/ui/board_primitives.gd")
const ProceduralTokens = preload("res://scripts/ui/procedural_miniature_tokens.gd")
const TabletopLighting = preload("res://scripts/ui/tabletop_lighting.gd")

static func build_board(host) -> void:
	host.board_root = Node3D.new()
	host.add_child(host.board_root)
	host.board_lighting_rig = TabletopLighting.configure_board_environment(host, -1, Color("172027"), 120.0, true)
	host._sync_board()
	host.terrain_root = Node3D.new()
	host.add_child(host.terrain_root)
	host.side_anchor_root = Node3D.new()
	host.side_anchor_root.name = "SideAnchors"
	host.add_child(host.side_anchor_root)
	host.pivot = Node3D.new()
	host.add_child(host.pivot)
	host.camera = Camera3D.new()
	host.camera.h_offset = -7.0
	host.pivot.add_child(host.camera)
	host.camera.current = true
	host._update_camera()
	host.guides = host.TacticalGuides.new()
	host.add_child(host.guides)

static func spawn_pieces(host) -> void:
	host._finish_casualty_feedback()
	host._clear_board_feedback()
	for piece: MeshInstance3D in host.pieces.values(): piece.queue_free()
	host.pieces.clear()
	host.health_tags.clear()
	host.board_label_candidates.clear()
	host.board_label_hover = -1
	host.allocation_markers.clear()
	host.board_presentation_state.clear()
	var appearance_indices_by_squad := {}
	var visual_jobs: Array[Dictionary] = []
	for id: int in host.state.units:
		var unit_data: Dictionary = host.state.units[id]
		var fp := BaseGeometry.footprint(unit_data)
		var piece := MeshInstance3D.new()
		var shape_kind := str(fp.shape)
		var hl := float(fp.half_length_inches)
		var hw := float(fp.half_width_inches)
		var height := clampf(float(unit_data.radius) * 2.4, 1.05, 2.2)
		if shape_kind == "oval":
			height = clampf(maxf(hl, hw) * 1.6, 1.05, 2.2)
			piece.mesh = BoardPrimitives.oval_base_mesh(hl, hw, height)
			piece.set_meta("placeholder_shape", "oval")
			piece.set_meta("placeholder_height", height)
			piece.set_meta("base_half_length", hl)
			piece.set_meta("base_half_width", hw)
		elif shape_kind == "hull":
			height = clampf(maxf(hl, hw) * 0.9, 1.05, 2.2)
			piece.mesh = BoardPrimitives.box_mesh(Vector3(hl * 2.0, height, hw * 2.0))
			piece.set_meta("placeholder_shape", "hull")
			piece.set_meta("placeholder_height", height)
			piece.set_meta("base_half_length", hl)
			piece.set_meta("base_half_width", hw)
			var prow := MeshInstance3D.new()
			prow.name = "HullFacingCue"
			var prow_size := Vector3(clampf(hl * 0.22, 0.16, 0.36), 0.08, clampf(hw * 1.15, 0.24, hw * 1.6))
			prow.mesh = BoardPrimitives.box_mesh(prow_size)
			prow.position = Vector3(maxf(0.0, hl - prow_size.x * 0.55), height * 0.5 + 0.04, 0.0)
			prow.material_override = BoardPrimitives.material(Color("f2df83"))
			prow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			piece.add_child(prow)
		else:
			var top_r: float = unit_data.radius if host.combat_enabled else 0.32
			var bot_r: float = float(unit_data.radius)
			piece.mesh = BoardPrimitives.cylinder_mesh(top_r, bot_r, height)
			piece.set_meta("placeholder_shape", "circle")
			piece.set_meta("placeholder_height", height)
			piece.set_meta("placeholder_top_radius", top_r)
		if unit_data.has("facing"):
			piece.rotation.y = -float(unit_data.get("facing", 0.0))
		var token_color: Color = host.UiTokens.player_theme(int(unit_data.get("owner", 1))).board
		var silhouette := ProceduralTokens.build_silhouette(unit_data, token_color, height * 0.5, float(unit_data.get("radius", 0.32)), hl, hw)
		piece.add_child(silhouette)
		host.add_child(piece)
		host.pieces[id] = piece
		host._create_health_tag(piece, id)
		var marker := MeshInstance3D.new()
		marker.name = "EligibleRecipientMarker"
		if shape_kind == "oval":
			marker.mesh = BoardPrimitives.oval_base_mesh(hl + 0.12, hw + 0.12, 0.12)
		elif shape_kind == "hull":
			marker.mesh = BoardPrimitives.box_mesh(Vector3((hl + 0.12) * 2.0, 0.12, (hw + 0.12) * 2.0))
		else:
			var mr := float(unit_data.radius) + 0.12
			marker.mesh = BoardPrimitives.cylinder_mesh(mr, mr, 0.12)
		var marker_material := StandardMaterial3D.new()
		marker_material.albedo_color = Color("78e1ac")
		marker_material.roughness = 0.85
		marker_material.emission_enabled = true
		marker_material.emission = Color("78e1ac")
		marker_material.emission_energy_multiplier = 0.45
		marker.material_override = marker_material
		marker.visible = false
		var eligible_cue := Label3D.new()
		eligible_cue.text = "Eligible"
		eligible_cue.font_size = 28
		eligible_cue.pixel_size = 0.01
		eligible_cue.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		eligible_cue.position = Vector3(0, 0.28, 0)
		eligible_cue.modulate = Color("78e1ac")
		eligible_cue.outline_size = 8
		eligible_cue.outline_modulate = Color("10161b")
		marker.add_child(eligible_cue)
		piece.add_child(marker)
		host.allocation_markers[id] = marker
		if host.model_imports != null:
			var unit: Dictionary = host.state.units[id]
			var definition := str(unit.get("definition_id", ""))
			var squad_id := int(unit.get("squad", id))
			var appearance_key := "%d|%s" % [squad_id, definition]
			if not appearance_indices_by_squad.has(appearance_key):
				appearance_indices_by_squad[appearance_key] = host._local_unit_appearance_index(id)
			visual_jobs.append({"model_id": id, "appearance_index": int(appearance_indices_by_squad[appearance_key])})
	host._remember_player_side()
	var visual_loader_script := preload("res://scripts/ui/async_board_visual_loader.gd")
	var existing_loader: Variant = host.get("async_board_visual_loader") if host.get("async_board_visual_loader") != null else null
	var async_active: bool = existing_loader != null and is_instance_valid(existing_loader) and bool(existing_loader.get("force_async_for_tests"))
	if not async_active and visual_loader_script.should_use_async(host):
		async_active = true
		if existing_loader == null or not is_instance_valid(existing_loader):
			existing_loader = host._async_board_visual_loader()
	if async_active and existing_loader != null and is_instance_valid(existing_loader):
		existing_loader.begin_batch(visual_jobs)
	else:
		for visual_job: Dictionary in visual_jobs:
			host._sync_local_model_visual(int(visual_job.get("model_id", -1)), int(visual_job.get("appearance_index", -2)))
	_update_lan_visual_readiness(host)

static func _update_lan_visual_readiness(host) -> void:
	if host.lan_panel == null or not host.lan_panel.has_method("set_visual_readiness"):
		return
	var local_player := 2 if str(host.mode) == "client" else 1
	var opp_defs: Dictionary = {}
	var opp_imported_defs: Dictionary = {}
	for id: int in host.state.units:
		var unit: Dictionary = host.state.units[id]
		if int(unit.get("owner", 0)) == local_player:
			continue
		var def_id := str(unit.get("definition_id", ""))
		if def_id.is_empty():
			continue
		opp_defs[def_id] = true
		var piece: Variant = host.pieces.get(id)
		if piece is Node and bool((piece as Node).get_meta("imported_visual", false)):
			opp_imported_defs[def_id] = true
	if opp_defs.is_empty():
		host.lan_panel.set_visual_readiness("")
	else:
		var ready_count := opp_imported_defs.size()
		var total_count := opp_defs.size()
		var fallback_count := total_count - ready_count
		host.lan_panel.set_visual_readiness(
			"Local opponent visuals: %d/%d unit type(s) loaded from your library (%d using built-in models)." % [ready_count, total_count, fallback_count]
		)

static func create_health_tag(host, piece: MeshInstance3D, model_id: int) -> void:
	var health_root := Node3D.new()
	health_root.name = "HealthStatus"
	health_root.position = Vector3(0, 1.35, 0)
	piece.add_child(health_root)
	var back := MeshInstance3D.new()
	back.mesh = BoardPrimitives.box_mesh(Vector3(0.72, 0.065, 0.035))
	back.material_override = host._material(Color("202a30"))
	back.position.y = 0.1
	health_root.add_child(back)
	var fill := MeshInstance3D.new()
	fill.mesh = BoardPrimitives.box_mesh(Vector3(0.68, 0.04, 0.04))
	fill.position = Vector3(0, 0.1, -0.025)
	health_root.add_child(fill)
	var label := Label3D.new()
	label.name = "HealthText"
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.pixel_size = 0.009
	label.font_size = 42
	label.outline_size = 8
	label.outline_modulate = Color("10161b")
	label.modulate = Color("f1f4f5")
	label.position.y = 0.31
	label.text = "Wounds"
	health_root.add_child(label)
	var ordinal := Label3D.new()
	ordinal.name = "RosterOrdinal"
	ordinal.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	ordinal.no_depth_test = true
	ordinal.pixel_size = 0.01
	ordinal.font_size = 48
	ordinal.outline_size = 8
	ordinal.outline_modulate = Color("10161b")
	ordinal.modulate = Color("f2df83")
	ordinal.position = Vector3(0, 2.2, 0)
	ordinal.visible = false
	piece.add_child(ordinal)
	host.health_tags[model_id] = {"root": health_root, "fill": fill, "label": label, "ordinal": ordinal}

static func build_tactical_overlay(host) -> void:
	var layer := CanvasLayer.new()
	layer.layer = 20
	host.add_child(layer)
	host.tactical_overlay = Control.new()
	host.tactical_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	host.tactical_overlay.visible = false
	host.tactical_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(host.tactical_overlay)
	var dim := ColorRect.new()
	dim.name = "Backdrop"
	dim.color = host.UiTokens.BACKDROP_DIM
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			if host.combat_enabled and host.tactical_overlay_content in [host.datasheet_details, host.history_scroll, host.mission_overview_scroll, host.help_scroll, host.diagnostics_scroll]:
				host._close_tactical_screen()
	)
	host.tactical_overlay.add_child(dim)
	var frame := PanelContainer.new()
	frame.name = "TacticalScreen"
	frame.anchor_left = 0.0
	frame.anchor_top = 0.0
	frame.anchor_right = 0.0
	frame.anchor_bottom = 0.0
	frame.add_theme_stylebox_override("panel", host.UiTheme.make_box(host.UiTokens.SURFACE_MODAL, host.UiTokens.border_emphasis(), host.UiTokens.RADIUS_LG, 1, 14.0, 12.0, 14))
	frame.theme = host.UiTheme.build()
	host.tactical_overlay.add_child(frame)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	frame.add_child(column)
	var heading := HBoxContainer.new()
	column.add_child(heading)
	host.tactical_overlay_title = Label.new()
	host.tactical_overlay_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	host.UiTheme.apply_display_font(host.tactical_overlay_title, 22, true)
	heading.add_child(host.tactical_overlay_title)
	host.tactical_overlay_close_button = Button.new()
	host.tactical_overlay_close_button.text = preload("res://scripts/ui/ui_text.gd").t("UI_COMMON_CLOSE", "Close")
	host.tactical_overlay_close_button.custom_minimum_size = Vector2(96, 34)
	host.tactical_overlay_close_button.focus_mode = Control.FOCUS_ALL
	host.tactical_overlay_close_button.pressed.connect(host._close_tactical_screen)
	host.UiTheme.apply_ghost(host.tactical_overlay_close_button)
	preload("res://scripts/ui/dataslate_icons.gd").apply(host.tactical_overlay_close_button, "close")
	heading.add_child(host.tactical_overlay_close_button)
	var separator := HSeparator.new()
	column.add_child(separator)
	host.tactical_overlay_body = VBoxContainer.new()
	host.tactical_overlay_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(host.tactical_overlay_body)
	host._build_title_field_guide()
	host.saved_matches_browser = host.SavedMatchesBrowser.new()
	host.saved_matches_browser.visible = false
	host.tactical_overlay_body.add_child(host.saved_matches_browser)
	host.saved_results_browser = host.SavedResultsBrowser.new()
	host.saved_results_browser.training_requested.connect(host._menu_start_guided)
	host.saved_results_browser.replay_requested.connect(host._open_replay_file)
	host.saved_results_browser.visible = false
	host.tactical_overlay_body.add_child(host.saved_results_browser)
	host._build_mission_overview()
	host._build_settings_panel()
	host._layout_tactical_overlay()
	var handoff_layer := CanvasLayer.new()
	handoff_layer.layer = 30
	host.add_child(handoff_layer)
	var handoff_component: Control = host.LocalPlayerHandoff.new()
	handoff_component.visible = false
	handoff_component.connect("confirmed", host._on_local_handoff_confirmed)
	handoff_component.connect("menu_requested", host._open_home)
	host.local_player_handoff = handoff_component
	handoff_layer.add_child(handoff_component)
	var toast_layer := CanvasLayer.new()
	toast_layer.layer = 35
	host.add_child(toast_layer)
	host.toast_banner = host.ToastBanner.new()
	toast_layer.add_child(host.toast_banner)
	var modal_layer := CanvasLayer.new()
	modal_layer.layer = 40
	host.add_child(modal_layer)
	host.confirm_modal = host.ConfirmModal.new()
	modal_layer.add_child(host.confirm_modal)

static func build_title_field_guide(host) -> void:
	host.title_guide_scroll = ScrollContainer.new()
	host.title_guide_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	host.title_guide_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	host.title_guide_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	host.title_guide_scroll.visible = false
	host.tactical_overlay_body.add_child(host.title_guide_scroll)
	var guide := RichTextLabel.new()
	guide.bbcode_enabled = true
	guide.fit_content = true
	guide.scroll_active = false
	guide.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	guide.text = "[color=#e3b75c][b]QUICK START[/b][/color]\nStart tactical training for offline practice with two local armies and optional tips. Training prepares the selected ForceOrg miniatures before play, including every matched Intercessor Sergeant weapon sculpt. Models are cached on this computer; unsupported loadouts use the dedicated Sergeant default or built-in miniature. You control both sides. Choose New match for a saved-army exercise or LAN setup. Armies, Models and Tools open local workspaces; opening them does not start a match.\n\n[color=#e3b75c][b]READ THE TURN[/b][/color]\nThe highlighted phase and decision line show where play is and who must act. Read the instruction below the turn rail, then use the matching controls in Command. The game keeps phase progression closed while required choices remain.\n\n[color=#e3b75c][b]DICE AND RE-ROLLS[/b][/color]\nIf Command offers Keep result, it accepts the displayed dice for 0 CP. A re-roll remains optional when Keep result is available; the re-roll control shows its current CP cost and which die or dice would be replaced.\n\n[color=#e3b75c][b]TABLE CONTROLS[/b][/color]\nLeft-click a miniature to select it. Right-click to request a move or choose a target. Use the mouse wheel to zoom and middle-drag to orbit. The current keyboard bindings for camera pan, Focus and Datasheet appear in Settings. The Focus and Datasheet buttons also perform these actions. Camera shortcuts pause while a menu, handoff or reference screen is open.\n\n[color=#e3b75c][b]KEYBOARD AND GAMEPAD[/b][/color]\nThe highlighted control has focus. Use Tab or the directional buttons to move between choices, Enter/Space to activate, and Escape/Cancel to close an open panel. The title and in-match menus focus a primary action when they open.\n\n[color=#e3b75c][b]DATASHEET AND SCOPE[/b][/color]\nDatasheet shows the selected match profile. Ability Rules may include text from an optional verified local source; Implemented Scope describes behavior the game supports. Source text alone does not mean an ability is implemented.\n\n[color=#e3b75c][b]LOCAL SETTINGS[/b][/color]\nOpen Settings to choose window mode, resolution, interface size, keyboard bindings and local presentation options. Select a binding, press an unmodified key and choose Apply to save. Escape cancels key capture; Revert returns to the last applied values.\n\n[color=#e3b75c][b]MATCH STATE[/b][/color]\nReading the guide does not create a match or change saved game state. During LAN play, local reference screens do not pause the other player's match."
	var browser := preload("res://scripts/ui/guide_browser.gd").new()
	browser.source_text = guide.text
	guide.free()
	host.title_guide_scroll.add_child(browser)
	browser.add_child(host.WeaponKeywordHelp.new())

static func build_mission_overview(host) -> void:
	host.mission_overview_scroll = ScrollContainer.new()
	host.mission_overview_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	host.mission_overview_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	host.mission_overview_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	host.mission_overview_scroll.visible = false
	host.tactical_overlay_body.add_child(host.mission_overview_scroll)
	host.mission_overview_view = host.MissionOverview.new()
	host.mission_overview_view.focus_requested.connect(host._focus_mission_objective)
	host.mission_overview_scroll.add_child(host.mission_overview_view)

static func build_army_panel(host, layer: CanvasLayer) -> void:
	host.army_panel = PanelContainer.new()
	host.army_panel.name = "ArmyPanel"
	host.army_panel.visible = false
	host.army_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var WorkspaceTheme := preload("res://scripts/ui/workspace_theme.gd")
	host.army_panel.add_theme_stylebox_override("panel", host.UiTheme.make_box(host.UiTokens.SURFACE_BASE, host.UiTokens.border_default(), host.UiTokens.RADIUS_MD, 1, 10.0, 8.0, 10))
	host.army_panel.theme = host.UiTheme.build()
	layer.add_child(host.army_panel)
	host.army_panel.minimum_size_changed.connect(func(): host._fit_army_panel_height.call_deferred())
	var shell := VBoxContainer.new()
	shell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shell.size_flags_vertical = Control.SIZE_EXPAND_FILL
	shell.add_theme_constant_override("separation", 6)
	host.army_panel.add_child(shell)
	var title_row := HBoxContainer.new()
	title_row.add_theme_constant_override("separation", 6)
	shell.add_child(title_row)
	var title := Label.new()
	title.text = "ARMY"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	host.UiTheme.apply_display_font(title, 18, true)
	title.tooltip_text = "Selected model and the active player's units. Choosing a row selects that model only."
	title_row.add_child(title)
	host.army_models_button = Button.new()
	host.army_models_button.text = "Models"
	host.army_models_button.tooltip_text = "Hide the models listed under every unit."
	host.army_models_button.pressed.connect(host._toggle_army_models)
	WorkspaceTheme.decorate_button(host.army_models_button, "miniatures")
	host.UiTheme.apply_ghost(host.army_models_button)
	title_row.add_child(host.army_models_button)
	var army_hide := Button.new()
	army_hide.text = "Hide"
	army_hide.tooltip_text = "Hide the army list and the selected model card. Choose Army in Tools to bring them back."
	army_hide.pressed.connect(host._hide_army_panel)
	WorkspaceTheme.decorate_button(army_hide, "close")
	host.UiTheme.apply_ghost(army_hide)
	title_row.add_child(army_hide)
	var roster_scroll := ScrollContainer.new()
	roster_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	roster_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	roster_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	shell.add_child(roster_scroll)
	host.army_roster = host.ArmyList.new()
	host.army_roster.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	roster_scroll.add_child(host.army_roster)
	host.army_roster.model_chosen.connect(host._choose_roster_model)
	host.army_roster.folds_changed.connect(host._sync_army_models_button)
	# Selected-model inspection belongs below the scrollable army, not above it.
	host.army_card_host = VBoxContainer.new()
	host.army_card_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shell.add_child(host.army_card_host)

static func build_command_panel(host, layer: CanvasLayer) -> void:
	layer.add_child(host.placement_feedback)
	layer.add_child(host.combat_tray)
	host.combat_tray.minimum_size_changed.connect(func(): host.call_deferred("_layout_combat_tray"))
	host.combat_tray.focus_restore_requested.connect(func(): host.call_deferred("_focus_local_decision_control"))
	host.combat_hud.layout_changed.connect(func(): host.call_deferred("_layout_ui"))
	host.lan_status_banner = preload("res://scripts/ui/lan_status_banner.gd").new()
	host.lan_status_banner.reconnect_requested.connect(host._reconnect_last_lan_host)
	host.lan_status_banner.dismiss_reconnect_requested.connect(host._dismiss_lan_reconnect)
	host.lan_status_banner.release_seat_requested.connect(host._release_reserved_lan_seat)
	layer.add_child(host.lan_status_banner)
	host.replay_controls_bar = preload("res://scripts/ui/replay_controls_bar.gd").new()
	host.replay_controls_bar.step_requested.connect(func(index: int): host.replay_controller.step_to(host, index))
	host.replay_controls_bar.play_toggled.connect(func(playing: bool): host.replay_controller.set_playing(host, playing))
	host.replay_controls_bar.speed_changed.connect(func(secs: float): host.replay_controller.set_speed(secs))
	host.replay_controls_bar.exit_requested.connect(func(): host.replay_controller.exit(host))
	layer.add_child(host.replay_controls_bar)
	host.combat_tray.speed.item_selected.connect(func(index: int):
		if index == 2:
			host._stop_camera_motion()
			host.attack_feedback.clear()
			host._finish_casualty_feedback()
			host._clear_board_feedback()
		host.screen_settings.set_value("presentation", "combat_speed", index)
		var error: Variant = host.screen_settings.save(host.ui_preferences_path)
		if error != OK: host.status.text = "Presentation speed applied; local preference could not be saved."
	)
	host.command_panel = PanelContainer.new()
	host.command_panel.name = "CommandPanel"
	host.command_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	host.command_panel.add_theme_stylebox_override("panel", host.UiTheme.make_box(host.UiTokens.SURFACE_BASE, host.UiTokens.border_default(), host.UiTokens.RADIUS_MD, 1, 10.0, 10.0, 10))
	host.command_panel.theme = host.UiTheme.build()
	layer.add_child(host.command_panel)
	# Wrapped content can finish measuring after a window or scale change.
	host.command_panel.minimum_size_changed.connect(func(): host._fit_command_panel.call_deferred())
	var shell := VBoxContainer.new()
	shell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shell.size_flags_vertical = Control.SIZE_EXPAND_FILL
	shell.add_theme_constant_override("separation", 6)
	host.command_panel.add_child(shell)
	var heading := HBoxContainer.new()
	shell.add_child(heading)
	var title := Label.new()
	host.command_panel_title = title
	title.text = "ACTIONS"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.max_lines_visible = -1
	title.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	host.UiTheme.apply_display_font(title, 18, true)
	heading.add_child(title)
	var divider := HSeparator.new()
	shell.add_child(divider)
	host.command_panel_body = VBoxContainer.new()
	host.command_panel_body.custom_minimum_size = Vector2(0, 120)
	host.command_panel_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	host.command_panel_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	shell.add_child(host.command_panel_body)
	host.decision_footer = preload("res://scripts/ui/decision_footer.gd").new()
	shell.add_child(host.decision_footer)
	host.command_panel_phase_divider = HSeparator.new()
	host.command_panel_phase_divider.visible = false
	shell.add_child(host.command_panel_phase_divider)
	host.command_panel_phase_slot = VBoxContainer.new()
	host.command_panel_phase_slot.add_theme_constant_override("separation", 4)
	shell.add_child(host.command_panel_phase_slot)
	host.tactical_opportunity_label = Label.new()
	host.tactical_opportunity_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.tactical_opportunity_label.max_lines_visible = -1
	host.tactical_opportunity_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	host.tactical_opportunity_label.add_theme_font_size_override("font_size", 12)
	host.tactical_opportunity_label.add_theme_color_override("font_color", Color("8ad9a7"))
	host.tactical_opportunity_label.visible = false
	host.tactical_opportunity_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host.command_panel_body.add_child(host.tactical_opportunity_label)
	host.round_receipt_panel = host.RoundReceipt.new()
	host.round_receipt_panel.mission_requested.connect(host._open_mission_overview)
	host.command_panel_body.add_child(host.round_receipt_panel)
	host.placement_reason_row = HBoxContainer.new()
	host.placement_reason_row.add_theme_constant_override("separation", 8)
	host.placement_reason_row.visible = false
	host.placement_reason_icon = host.CombatSymbol.new()
	host.placement_reason_icon.kind = "Blocked footprint"
	host.placement_reason_icon.ink = Color("ff766d")
	host.placement_reason_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	host.placement_reason_row.add_child(host.placement_reason_icon)
	host.placement_reason = Label.new()
	host.placement_reason.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.placement_reason.max_lines_visible = -1
	host.placement_reason.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	host.placement_reason.add_theme_color_override("font_color", Color("f2b1a0"))
	host.placement_reason.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	host.placement_reason_row.add_child(host.placement_reason)
	var gameplay_column: Variant = host.status.get_parent()
	gameplay_column.add_child(host.placement_reason_row)
	gameplay_column.move_child(host.placement_reason_row, host.status.get_index() + 1)
	host.placement_details_toggle = Button.new()
	host.placement_details_toggle.text = "Show other affected models"
	host.placement_details_toggle.toggle_mode = true
	host.placement_details_toggle.custom_minimum_size.y = 40
	host.placement_details_toggle.visible = false
	host.placement_details_toggle.toggled.connect(host._toggle_placement_details)
	gameplay_column.add_child(host.placement_details_toggle)
	gameplay_column.move_child(host.placement_details_toggle, host.placement_reason_row.get_index() + 1)
	host.placement_details_label = Label.new()
	host.placement_details_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host.placement_details_label.max_lines_visible = -1
	host.placement_details_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	host.placement_details_label.add_theme_color_override("font_color", Color("e5d8ce"))
	host.placement_details_label.visible = false
	gameplay_column.add_child(host.placement_details_label)
	gameplay_column.move_child(host.placement_details_label, host.placement_details_toggle.get_index() + 1)

static func build_action_groups(host, column: VBoxContainer) -> void:
	host.unit_decline_button = host._button(column, "Continue without this ability · 0 CP", func(): host.MainCommandActions.request_decline_unit_choice(host))
	host.unit_decline_button.custom_minimum_size.y = 44
	host.unit_decline_button.visible = false
	host.recipient_scroll = ScrollContainer.new()
	host.recipient_scroll.custom_minimum_size.y = 112
	host.recipient_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	host.recipient_scroll.visible = false
	column.add_child(host.recipient_scroll)
	host.recipient_cards = VBoxContainer.new()
	host.recipient_cards.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	host.recipient_scroll.add_child(host.recipient_cards)
	var definitions := {
		"army_selection": {"title": "Choose your army", "controls": [host.network_army_status, host.network_army_picker, host.network_army_submit]},
		"reanimation": {"title": "Reanimation Protocols", "controls": [host.reanimation_help, host.reanimation_squad, host.reanimation_roll, host.reanimation_model, host.reanimation_x, host.reanimation_z, host.reanimation_place, host.reanimation_suggest, host.reanimation_failure, host.reanimation_reset, host.reanimation_confirm]},
		"awakened": {"title": "Awakened Dynasty • Overlord assignment", "controls": [host.awakened_help, host.awakened_target, host.awakened_confirm]},
		"unit": {"title": "Army preparation / unit abilities", "controls": [host.setup_preparation_status, host.setup_readiness_status, host.setup_readiness_progress, host.setup_required_status, host.setup_feedback_status, host.setup_finish_button, host.setup_saved_loadouts_status, host.setup_required_divider, host.setup_decisions_heading, host.unit_action_help, host.doctrine_action_panel, host.unit_action_picker, host.unit_action_surface_choice, host.unit_action_x, host.unit_action_z, host.unit_action_button, host.unit_details_button, host.unit_decline_button, host.setup_optional_divider, host.setup_equipment_toggle, host.setup_equipment_list, host.setup_finish_divider]},
		"doctrine": {"title": "Combat Doctrines • 11e Gladius", "controls": [host.doctrine_help, host.doctrine_choice, host.doctrine_confirm, host.doctrine_skip]},
		"oath": {"title": "Oath of Moment • June 2026", "controls": [host.oath_help, host.oath_target, host.oath_confirm]},
		"reaction": {"title": "Decision window", "controls": [host.reaction_help, host.reaction_roll, host.reaction_use_row, host.reaction_use, host.reaction_sudden_row, host.reaction_sudden, host.reaction_dice_hint, host.reaction_dice, host.reaction_squad]},
		"deployment": {"title": "Deploy", "controls": [host.deployment_card, host.deployment_suggested_button, host.deployment_preset_button, host.deployment_confirm_button]},
		"movement": {"title": "Move", "controls": [host.select_squad_button, host.movement_choice, host.movement_elevation_choice, host.sudden_onslaught_choice, host.take_to_skies_choice, host.movement_choices, host.begin_move_button, host.escape_wound_button, host.finish_move_button, host.cancel_move_button, host.abandon_move_button, host.coherency_button]},
		"contact": {"title": "Charge / fight", "controls": [host.charge_targets, host.charge_button, host.take_to_skies_charge_choice, host.begin_contact_button, host.tactical_focus_button, host.devout_push_button, host.consolidation_objective, host.contact_enemy, host.contact_elevation_choice, host.confirm_contact_button, host.cancel_contact_button]},
		"attack": {"title": "Attacks", "controls": [host.shooting_complete, host.plan_begin, host.plan_steps, host.plan_assignment_status, host.plan_weapon, host.plan_target, host.plan_amount, host.plan_add, host.plan_assign_all, host.plan_clear, host.plan_hail, host.indirect_choice, host.lethal_choice, host.plan_summary, host.damage_preview, host.plan_confirm, host.plan_cancel]},
		"defense": {"title": "Allocate", "controls": [host.defense_steps, host.defense_picker, host.recipient_scroll, host.allocate_button, host.precision_skip]},
		"objectives": {"title": "Objective", "controls": [host.action_objective, host.action_button]},
		"phase": {"title": "Continue", "controls": [host.end_button]}}
	var position_index: Variant = host.details.get_index() + 1
	for key: String in definitions:
		var group := VBoxContainer.new()
		column.add_child(group)
		column.move_child(group, position_index)
		position_index += 1
		var heading := Label.new()
		heading.text = definitions[key].title
		host.UiTheme.apply_text_style(heading, host.UiTokens.TEXT_CAPTION, "semibold", host.UiTokens.INK_SECONDARY)
		group.add_child(heading)
		var reason := Label.new()
		reason.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		reason.custom_minimum_size = Vector2(0, 0)
		reason.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		reason.max_lines_visible = -1
		reason.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
		host.UiTheme.apply_text_style(reason, host.UiTokens.TEXT_CAPTION, "medium", host.UiTokens.WARN)
		reason.visible = false
		group.add_child(reason)
		for control: Control in definitions[key].controls:
			if control.get_parent() == column: control.reparent(group)
		host.action_groups[key] = {"container": group, "reason": reason, "controls": definitions[key].controls}
		if key in ["contact", "objectives"]: group.move_child(reason, -1)
	host.action_groups.phase.container.get_child(0).visible = false
	column.move_child(host.action_groups.deployment.container, 0)
	column.move_child(host.action_groups.reaction.container, 0)
	column.move_child(host.action_groups.oath.container, 0)
	column.move_child(host.action_groups.reanimation.container, 0)
	column.move_child(host.action_groups.doctrine.container, 0)
	column.move_child(host.action_groups.unit.container, 0)
	column.move_child(host.action_groups.awakened.container, 0)
	column.move_child(host.action_groups.army_selection.container, 0)

static func fit_preparation_board_to_layout(host, force_initial_fit: bool = false) -> void:
	if not host.combat_enabled or host.Combat.Mission.actor(host.state) > 0 or host.Combat.UnitActions.setup_actor(host.state) <= 0 or (host.camera_manual_override and not force_initial_fit):
		return
	var board_area: Variant = host._camera_board_area()
	if board_area.size.x <= 0.0 or board_area.size.y <= 0.0 or board_area.is_equal_approx(host.preparation_camera_layout_area):
		return
	var half: Variant = host.Rules.half_board(host.state)
	var corners: Array[Vector3] = []
	for x: float in [-half.x, half.x]:
		for z: float in [-half.y, half.y]:
			corners.append(Vector3(x, 0.0, z))
	var plan: Variant = host.DecisionCamera.plan_points(host.camera, host.pivot, host.state, corners, board_area, host.angle)
	if not plan.is_empty():
		host._apply_camera_plan(plan)
		if force_initial_fit: host.camera_manual_override = false
		host.preparation_camera_layout_area = board_area
		host.last_camera_area = board_area

static func add_die_note(host, message: String) -> void:
	var note := Label.new()
	note.text = message
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.max_lines_visible = -1
	note.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	note.add_theme_color_override("font_color", Color("cbd5dc"))
	host.dice_visual_rolls.add_child(note)

static func add_die_tile(host, stage: String, value: int, color: Color, shown: int, marker: String = "", failed_save: bool = false) -> int:
	if shown >= 72:
		host.dice_visual_omitted += 1
		return 0
	var tile := PanelContainer.new()
	var animate: bool = host.dice_visual.is_visible_in_tree() and host.dice_animation_toggle != null and host.dice_animation_toggle.button_pressed
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#3D1B20") if failed_save else color
	style.border_color = host.UiTokens.DANGER if failed_save else host.UiTokens.border_default()
	style.set_border_width_all(2 if failed_save else 1)
	style.set_corner_radius_all(4 if failed_save else (4 if marker == "×" else (12 if marker == "★" else 8)))
	style.content_margin_left = 5
	style.content_margin_right = 5
	style.content_margin_top = 3
	style.content_margin_bottom = 3
	tile.add_theme_stylebox_override("panel", style)
	var face := Label.new()
	face.add_theme_font_size_override("font_size", 13)
	face.add_theme_color_override("font_color", Color("ffffff"))
	face.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	face.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	face.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	face.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var contents := VBoxContainer.new()
	contents.add_theme_constant_override("separation", 2)
	contents.add_child(face)
	var pips: Variant = host.DicePipFace.new()
	pips.value = clampi(value, 1, 6)
	pips.custom_minimum_size = Vector2(26, 26)
	pips.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	pips.tooltip_text = "D6 face: %d" % value
	contents.add_child(pips)
	tile.add_child(contents)
	tile.custom_minimum_size = Vector2(84, 52)
	tile.pivot_offset = Vector2(42, 26)
	tile.tooltip_text = "Recorded failed save. The face is already resolved." if failed_save else ""
	var caption := "FAILED SAVE %d" % value if failed_save else ("%s %s %d" % [marker, stage, value] if not marker.is_empty() else "%s %d" % [stage, value])
	if animate:
		face.text = "SAVE D6" if failed_save else "%s D6" % stage
		pips.value = 0
		tile.scale = Vector2(0.88, 0.88)
		tile.rotation = 0.0
	else:
		face.text = caption
	host.dice_visual_rolls.add_child(tile)
	if animate:
		var reveal: Tween = host.create_tween()
		reveal.tween_interval(minf(float(shown) * 0.006, 0.35))
		reveal.tween_property(tile, "rotation", deg_to_rad(150), 0.09).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		reveal.tween_property(tile, "rotation", deg_to_rad(-150), 0.09).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		reveal.tween_property(tile, "rotation", 0.0, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		reveal.parallel().tween_property(tile, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		reveal.tween_callback(func():
			face.text = caption
			pips.value = clampi(value, 1, 6)
			pips.queue_redraw()
		)
	return 1

static func fit_board_annotation(host, label: Label3D, board_area: Rect2, occupied: Array[Rect2]) -> void:
	var parent := label.get_parent_node_3d()
	var origin: Vector3 = label.get_meta(&"annotation_origin", label.position)
	var anchor := parent.to_global(origin)
	if host.camera.is_position_behind(anchor):
		label.hide()
		return
	var half_size: Vector2
	var measure_key := "%s|%d|%.5f" % [label.text, label.font_size, label.pixel_size]
	if str(label.get_meta(&"annotation_measure_key", "")) == measure_key:
		half_size = label.get_meta(&"annotation_half_size", Vector2.ZERO)
	else:
		var font := label.font if label.font != null else ThemeDB.fallback_font
		var width := 0.0
		var lines := label.text.split("\n")
		for line: String in lines:
			width = maxf(width, font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, label.font_size).x)
		var height := lines.size() * font.get_height(label.font_size) + (lines.size() - 1) * label.line_spacing
		half_size = (Vector2(width, height) * 0.5 + Vector2.ONE * label.outline_size) * label.pixel_size
		label.set_meta(&"annotation_measure_key", measure_key)
		label.set_meta(&"annotation_half_size", half_size)
	var basis: Variant = host.camera.global_basis
	var top_left: Variant = host.camera.unproject_position(anchor - basis.x * half_size.x + basis.y * half_size.y)
	var bottom_right: Variant = host.camera.unproject_position(anchor + basis.x * half_size.x - basis.y * half_size.y)
	var bounds := Rect2(top_left, bottom_right - top_left).abs()
	var rect := bounds.grow(3.0)
	var can_shift: bool = label.get_meta(&"annotation_can_shift", false)
	var shifts := [Vector2.ZERO]
	if can_shift and board_area.size.x >= rect.size.x and board_area.size.y >= rect.size.y:
		var shift := Vector2(
			clampf(0.0, board_area.position.x - rect.position.x, board_area.end.x - rect.end.x),
			clampf(0.0, board_area.position.y - rect.position.y, board_area.end.y - rect.end.y))
		shifts = [shift, shift + Vector2(0, -20), shift + Vector2(0, 20), shift + Vector2(0, -38), shift + Vector2(0, 38)]
	for shift: Vector2 in shifts:
		var placed := Rect2(rect.position + shift, rect.size)
		if shift.length_squared() > 40.0 * 40.0 or not board_area.encloses(placed): continue
		var overlaps := false
		for other: Rect2 in occupied:
			if other.intersects(placed):
				overlaps = true
				break
		if overlaps: continue
		if not shift.is_zero_approx() and bounds.has_area():
			label.set_meta(&"annotation_origin", origin)
			var world_shift := shift * (2.0 * half_size / bounds.size)
			label.position = parent.to_local(anchor + basis.x * world_shift.x - basis.y * world_shift.y)
		else:
			label.position = origin
		label.show()
		occupied.append(placed)
		return
	label.hide()

static func build_setup_equipment_rows(host, choices: Array[Dictionary]) -> void:
	host.MainScreenFlow.setup_clear_equipment_rows(host)
	if not host.setup_equipment_open: return
	var WorkspaceTheme := preload("res://scripts/ui/workspace_theme.gd")
	if choices.is_empty():
		var empty := Label.new()
		empty.text = "No optional equipment changes are available for this army."
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		host.setup_equipment_list.add_child(empty)
		return
	var groups: Dictionary = {}
	var squad_ids: Array[int] = []
	for choice: Dictionary in choices:
		var squad_id := int(choice.get("target", -1))
		if not groups.has(squad_id):
			groups[squad_id] = {}
			squad_ids.append(squad_id)
		var key := "%s:%d" % [str(choice.get("action", "")), int(choice.get("model", -1))]
		if not groups[squad_id].has(key): groups[squad_id][key] = []
		groups[squad_id][key].append(choice)
	squad_ids.sort()
	for squad_id: int in squad_ids:
		var squad_name: Variant = str(host.state.squads.get(squad_id, {}).get("name", "Unit %d" % squad_id))
		var heading := Label.new()
		heading.text = squad_name
		heading.add_theme_font_size_override("font_size", 14)
		heading.add_theme_color_override("font_color", Color("f2df83"))
		host.setup_equipment_list.add_child(heading)
		var slot_keys: Array = groups[squad_id].keys()
		slot_keys.sort()
		for key: String in slot_keys:
			var options: Array = groups[squad_id][key]
			if options.is_empty(): continue
			var first: Dictionary = options[0]
			var model_id := int(first.get("model", -1))
			var slot: Variant = host.MainScreenFlow.setup_equipment_slot(host, str(first.get("action", "")))
			var current: Variant = host.MainScreenFlow.setup_current_equipment(host, first)
			var card := PanelContainer.new()
			card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			card.custom_minimum_size.x = 0
			card.add_theme_stylebox_override("panel", WorkspaceTheme.box(WorkspaceTheme.ELEVATED, WorkspaceTheme.BORDER, 8, 1, 3, 8))
			host.setup_equipment_list.add_child(card)
			var content := VBoxContainer.new()
			content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			content.add_theme_constant_override("separation", 6)
			card.add_child(content)
			var title := Label.new()
			title.text = "%s · %s" % [host.MainScreenFlow.setup_equipment_model_name(host, model_id), slot]
			title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			title.add_theme_color_override("font_color", WorkspaceTheme.GOLD_HIGHLIGHT)
			content.add_child(title)
			var current_status := Label.new()
			current_status.text = "Current: %s" % current
			current_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			current_status.add_theme_font_size_override("font_size", 13)
			current_status.add_theme_color_override("font_color", WorkspaceTheme.MUTED)
			content.add_child(current_status)
			var picker := OptionButton.new()
			picker.fit_to_longest_item = false
			picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			picker.custom_minimum_size.x = 0
			picker.clip_text = true
			picker.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			for option: Dictionary in options:
				picker.add_item(host.MainScreenFlow.setup_equipment_choice_short_label(host, option))
				picker.set_item_metadata(picker.item_count - 1, option)
				picker.set_item_tooltip(picker.item_count - 1, str(option.get("label", "")))
			content.add_child(picker)
			var confirm := Button.new()
			confirm.text = "Apply change"
			confirm.custom_minimum_size.y = 40
			confirm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			confirm.pressed.connect(func(): host.MainCommandActions.submit_setup_equipment(host, picker.get_selected_metadata()))
			content.add_child(confirm)
