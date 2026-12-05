extends RefCounted
## `_layout_ui` extracted from main.gd; the host owns controls and state.

static func layout_ui(host) -> void:
	var viewport_size: Vector2 = host.get_viewport().get_visible_rect().size
	if host.match_tabs != null:
		host.match_tabs.tabs_visible = not host.combat_enabled
		for tab_index: int in range(host.match_tabs.get_tab_count()):
			host.match_tabs.set_tab_hidden(tab_index, tab_index not in [0, 1] or (host.combat_enabled and tab_index == 0))
	var workspace_tab: Variant = host.match_tabs != null and host.match_tabs.current_tab in [2, 3]
	var mission_preparation: Variant = host.combat_enabled and host.Combat.Mission.actor(host.state) > 0
	var army_preparation: Variant = host.combat_enabled and not mission_preparation and host.Combat.UnitActions.setup_actor(host.state) > 0
	var entering_army_preparation: Variant = army_preparation and not host.army_preparation_layout_initialized
	if entering_army_preparation:
		host.army_preparation_layout_initialized = true
		host.army_panel_open = false
		host.compact_army_override = false
	elif not army_preparation:
		host.army_preparation_layout_initialized = false
	var sidebar_width := clampf(viewport_size.x * (0.43 if workspace_tab else 0.22), 350.0 if not workspace_tab else 520.0, 420.0 if not workspace_tab else 860.0)
	if workspace_tab:
		sidebar_width = minf(1160.0, maxf(240.0, viewport_size.x - 64.0))
	else:
		sidebar_width = minf(sidebar_width, maxf(240.0, viewport_size.x - 32.0))
	host.sidebar_panel.position = Vector2(16, 118)
	if workspace_tab: host.sidebar_panel.position.x = (viewport_size.x - sidebar_width) / 2
	host.sidebar_panel.size = Vector2(sidebar_width, maxf(300, viewport_size.y - 134))
	if host.home_nav_button != null: host.home_nav_button.visible = not host.combat_enabled and not workspace_tab
	if host.sidebar_title != null: host.sidebar_title.visible = not host.combat_enabled and not workspace_tab
	if workspace_tab and host.action_groups.has("phase"): host.action_groups.phase.container.visible = false
	var replay_active: bool = host.replay_controller != null and host.replay_controller.active
	var workspace_modal_open: bool = host.model_showcase != null or host.battlefield_editor != null
	if host.gameplay_scroll != null and host.command_panel_body != null and host.match_tabs != null:
		if host.combat_enabled and not replay_active and not workspace_modal_open:
			host._fit_command_panel()
			host.command_panel.visible = host.command_panel_open and (host.main_menu == null or not host.main_menu.visible) and host.tactical_overlay_content == null
		else:
			host.command_panel.visible = false
		host._place_selection_card()
		if host.army_panel != null:
			var army_width := clampf(viewport_size.x * 0.24, 248.0, 304.0)
			host.army_panel.position = Vector2(16, host._board_top())
			host.army_panel.size.x = army_width
			var crowded: Variant = host.command_panel_open and viewport_size.x - army_width - host.command_panel.size.x - 48.0 < 480.0
			host.army_panel.visible = not workspace_modal_open and not replay_active and host.army_panel_open and (not crowded or host.compact_army_override) and host.combat_enabled and (host.main_menu == null or not host.main_menu.visible) and host.tactical_overlay_content == null
			if host.combat_hud != null:
				host.combat_hud.set_army_open(host.army_panel.visible)
		if host.command_panel != null and host.combat_hud != null: host.combat_hud.set_command_panel_open(host.command_panel_open)
		host.call_deferred("_sync_gameplay_workspace")
	host.sidebar_panel.visible = not workspace_modal_open and not host.combat_enabled and host.main_menu != null and not host.main_menu.visible
	if host.combat_hud != null: host.combat_hud.visible = not workspace_modal_open and host.combat_enabled and (host.main_menu == null or not host.main_menu.visible)
	sync_lan_banner(host)
	if host.guide_panel != null:
		host.guide_panel.visible = not workspace_modal_open and host.combat_enabled and not workspace_tab and (host.main_menu == null or not host.main_menu.visible) and viewport_size.x >= 1600.0 and not host.command_panel_open
		var guide_x := 16.0
		if host.army_panel != null and host.army_panel.visible:
			guide_x = host.army_panel.position.x + host.army_panel.size.x + 12.0
		host.guide_panel.position = Vector2(guide_x, host._board_top())
		var guide_width := 280.0
		var guide_height: Variant = minf(220.0, maxf(120.0, viewport_size.y - host._board_top() - 32.0))
		host.guide_panel.custom_minimum_size = Vector2(0, 0)
		host.guide_panel.size = Vector2(guide_width, guide_height)
		if host.guide_label != null: host.guide_label.custom_minimum_size.x = 0
	if host.main_menu != null:
		host.main_menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		host.main_menu.set_in_match_mode(host.combat_enabled)
	if host.tactical_overlay != null:
		host.tactical_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		host.tactical_overlay.visible = host.tactical_overlay_content != null
		host._layout_tactical_overlay()
		if host.tactical_overlay_content == host.history_scroll and host.history_panel != null: host.history_panel.visible = true
	if army_preparation:
		host.call_deferred("_fit_preparation_board_to_layout", entering_army_preparation)
	else:
		host.preparation_camera_layout_area = Rect2()
	if host.auto_frame_toggle != null: host.call_deferred("_refresh_decision_camera")
	host._layout_combat_tray()
	if host.replay_controls_bar != null:
		host.replay_controls_bar.visible = replay_active and (host.main_menu == null or not host.main_menu.visible) and host.tactical_overlay_content == null
		if host.replay_controls_bar.visible:
			var bar_width := minf(680.0, maxf(320.0, viewport_size.x - 32.0))
			var bar_height: float = host.replay_controls_bar.get_combined_minimum_size().y
			host.replay_controls_bar.size = Vector2(bar_width, bar_height)
			host.replay_controls_bar.position = Vector2((viewport_size.x - bar_width) * 0.5, maxf(host._board_top(), viewport_size.y - bar_height - 16.0))
	sync_lan_banner(host)
	host._layout_board_annotations()

static func sync_lan_banner(host) -> void:
	if host.lan_status_banner == null: return
	var viewport_size: Vector2 = host.get_viewport().get_visible_rect().size
	var menu_open: bool = host.main_menu != null and host.main_menu.visible
	var overlay_open: bool = host.tactical_overlay_content != null
	host.lan_status_banner.sync_state(host.mode, host.guest_id, not host.host_session.get("token", "").is_empty(), host._selected_lan_port(), host.reconnect_coordinator.has_target(), host.reconnect_coordinator.endpoint_label(), host.combat_enabled, menu_open, overlay_open)
	if host.lan_status_banner.visible:
		var banner_top: float = host._board_top()
		if host.combat_hud != null and host.combat_hud.header_panel != null and host.combat_hud.visible:
			banner_top = maxf(banner_top, host.combat_hud.header_panel.get_global_rect().end.y + 8.0)
		var banner_left: float = float(host.army_panel.position.x + host.army_panel.size.x + 12.0) if host.army_panel != null and host.army_panel.visible else 16.0
		var banner_right: float = float(host.command_panel.position.x - 12.0) if host.command_panel != null and host.command_panel.visible else viewport_size.x - 16.0
		if host.guide_panel != null and host.guide_panel.visible:
			banner_right = minf(banner_right, float(host.guide_panel.position.x - 12.0))
		var banner_width := maxf(320.0, banner_right - banner_left)
		host.lan_status_banner.position = Vector2(banner_left, banner_top)
		host.lan_status_banner.custom_minimum_size = Vector2(banner_width, 0.0)
		host.lan_status_banner.size = Vector2(banner_width, host.lan_status_banner.get_combined_minimum_size().y)

static func fit_command_panel(host) -> void:
	if not host.combat_enabled: return
	var viewport_size: Vector2 = host.get_viewport().get_visible_rect().size
	var mission_preparation: Variant = host.Combat.Mission.actor(host.state) > 0
	var army_preparation: Variant = not mission_preparation and host.Combat.UnitActions.setup_actor(host.state) > 0
	var panel_width := clampf(viewport_size.x * (0.29 if army_preparation else 0.40), 312.0 if army_preparation else 330.0, 420.0 if army_preparation else 420.0)
	if army_preparation: panel_width = minf(panel_width, maxf(240.0, viewport_size.x - 32.0))
	var top: Variant = host._board_top()
	host.command_panel.position = Vector2(viewport_size.x - panel_width - 16.0, top)
	var available_height := maxf(300.0, viewport_size.y - top - 16.0)
	var panel_height := available_height
	if army_preparation:
		panel_height = minf(available_height, 500.0) if not host.setup_equipment_open else available_height
	host.command_panel.size = Vector2(panel_width, panel_height)

static func layout_combat_tray(host) -> void:
	if host.combat_tray == null or not host.combat_tray.is_inside_tree(): return
	var viewport_size: Vector2 = host.get_viewport().get_visible_rect().size
	var command_open: Variant = host.command_panel != null and host.command_panel.visible
	# The current decision keeps an action rail; optional roster/dice surfaces yield board space.
	var right: Variant = host.command_panel.position.x - 16.0 if command_open else viewport_size.x - 16.0
	var left: Variant = host.army_panel.position.x + host.army_panel.size.x + 12.0 if host.army_panel != null and host.army_panel.visible else 16.0
	host.combat_hud.fit_asset_toast(left, right)
	# Stay inside the open board gap. A fixed 280px floor overlaps the command rail when the roster is forced open at a small scale.
	var tray_width := minf(640.0, maxf(0.0, right - left))
	host.combat_tray.size = Vector2(tray_width, 0)
	var tray_style: Variant = host.combat_tray.get_theme_stylebox("panel")
	var tray_horizontal := 0.0
	if tray_style != null:
		tray_horizontal = tray_style.get_content_margin(SIDE_LEFT) + tray_style.get_content_margin(SIDE_RIGHT)
	host.combat_tray.body.custom_minimum_size.x = maxf(0.0, tray_width - tray_horizontal)
	# A width change can wrap labels and increase minimum height after the previous layout.
	var preferred_height: Variant = host.combat_tray.content_height()
	var tray_height: Variant = minf(preferred_height, maxf(180.0, viewport_size.y - host._board_top() - 32.0))
	host.combat_tray.custom_minimum_size = Vector2(tray_width, 0)
	host.combat_tray.size = Vector2(tray_width, tray_height)
	host.combat_tray.position = Vector2(left, maxf(host._board_top(), viewport_size.y - tray_height - 32.0))
	host._fit_army_panel_height()

static func fit_army_panel_height(host) -> void:
	if host.army_panel == null or not host.army_panel.is_visible_in_tree(): return
	var bottom: float = host.get_viewport().get_visible_rect().end.y - 16.0
	var tray_open: Variant = host.combat_tray.is_visible_in_tree()
	if tray_open: bottom = minf(bottom, host.combat_tray.position.y - 12.0)
	host.army_panel.size.y = maxf(180.0 if tray_open else 220.0, bottom - host.army_panel.position.y)

static func layout_tactical_overlay(host) -> void:
	if host.tactical_overlay == null: return
	var size: Vector2 = host.get_viewport().get_visible_rect().size
	var frame: Variant = host.tactical_overlay.get_node_or_null("TacticalScreen") as PanelContainer
	if frame == null: return
	var workspace: Variant = host.tactical_overlay_content in [host.workshop_scroll, host.tools_scroll, host.new_match_scroll]
	var maximum_width := 1840.0 if workspace else 1160.0
	if host.tactical_overlay_content == host.mission_overview_scroll: maximum_width = 900.0
	var width := minf(maximum_width, size.x - (16.0 if workspace else 48.0))
	var height := size.y - (16.0 if workspace else 40.0) if workspace else minf(800.0, size.y - 40.0)
	frame.offset_left = -width / 2.0
	frame.offset_right = width / 2.0
	frame.offset_top = -height / 2.0
	frame.offset_bottom = height / 2.0
