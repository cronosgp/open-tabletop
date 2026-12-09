extends RefCounted
## Responsive safe-area layout coordinator extracted from main.gd.
## Keeps >=60% of the live 3D battlefield visible while preventing panel collisions across
## 1280x800, 1920x1080, 2560x1080, and UI scale settings.

const UIRouter = preload("res://scripts/ui/router/ui_router.gd")
const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiTheme = preload("res://scripts/ui/theme/ui_theme.gd")


static func sync_match_tabs_visibility(host, keep_remaining_for_reparent: bool = false) -> void:
	if host.match_tabs == null:
		return
	var tab_count: int = host.match_tabs.get_tab_count()
	if tab_count <= 0:
		return
	var active_tab_ctrl: Control = host.match_tabs.get_current_tab_control()
	var workspace_tab: bool = active_tab_ctrl != null and (active_tab_ctrl == host.workshop_scroll or active_tab_ctrl == host.models_scroll)
	var hidden_flags: Array[bool] = []
	var fallback_visible := -1
	var first_visible := -1
	for tab_index: int in range(tab_count):
		var ctrl: Control = host.match_tabs.get_tab_control(tab_index)
		var is_primary: bool = ctrl == host.new_match_scroll or ctrl == host.gameplay_scroll
		var keep_active_workspace: bool = workspace_tab and ctrl == active_tab_ctrl
		var hide_tab: bool = (not is_primary and not keep_active_workspace) or (host.combat_enabled and ctrl == host.new_match_scroll)
		if keep_remaining_for_reparent and ctrl == host.gameplay_scroll:
			hide_tab = true
		hidden_flags.append(hide_tab)
		if not hide_tab and first_visible < 0:
			first_visible = tab_index
		if fallback_visible < 0 and ctrl != host.gameplay_scroll:
			fallback_visible = tab_index
	if first_visible < 0:
		var keep_index: int = fallback_visible if fallback_visible >= 0 else 0
		hidden_flags[keep_index] = false
		first_visible = keep_index
	var was_blocked: bool = host.match_tabs.is_blocking_signals()
	host.match_tabs.set_block_signals(true)
	for tab_index: int in range(tab_count):
		if not hidden_flags[tab_index]:
			host.match_tabs.set_tab_hidden(tab_index, false)
	var current_idx: int = host.match_tabs.current_tab
	if current_idx < 0 or current_idx >= tab_count or hidden_flags[current_idx]:
		host.match_tabs.current_tab = first_visible
	for tab_index: int in range(tab_count):
		if hidden_flags[tab_index]:
			host.match_tabs.set_tab_hidden(tab_index, true)
	host.match_tabs.set_block_signals(was_blocked)


static func layout_ui(host) -> void:
	var vp: Viewport = host.get_viewport()
	if vp == null:
		return
	var safe := UIRouter.safe_viewport_rect(vp, 12.0)
	var active_tab_ctrl: Control = host.match_tabs.get_current_tab_control() if host.match_tabs != null else null
	var workspace_tab: bool = active_tab_ctrl != null and (active_tab_ctrl == host.workshop_scroll or active_tab_ctrl == host.models_scroll)
	if host.match_tabs != null:
		host.match_tabs.tabs_visible = not host.combat_enabled
		sync_match_tabs_visibility(host)
	var mission_preparation: bool = host.combat_enabled and host.Combat.Mission.actor(host.state) > 0
	var army_preparation: bool = host.combat_enabled and not mission_preparation and host.Combat.UnitActions.setup_actor(host.state) > 0
	var entering_army_preparation: bool = army_preparation and not host.army_preparation_layout_initialized
	if entering_army_preparation:
		host.army_preparation_layout_initialized = true
		host.army_panel_open = false
		host.compact_army_override = false
	elif not army_preparation:
		host.army_preparation_layout_initialized = false

	var sidebar_width := clampf(safe.size.x * (0.44 if workspace_tab else 0.24), 340.0 if not workspace_tab else 540.0, 420.0 if not workspace_tab else 860.0)
	if workspace_tab:
		sidebar_width = minf(1220.0, safe.size.x - 16.0)
	else:
		sidebar_width = minf(sidebar_width, safe.size.x - 16.0)
	host.sidebar_panel.position = Vector2(safe.position.x if not workspace_tab else safe.position.x + (safe.size.x - sidebar_width) * 0.5, safe.position.y + 6.0)
	host.sidebar_panel.size = Vector2(sidebar_width, maxf(320.0, safe.size.y - 12.0))
	if host.home_nav_button != null:
		host.home_nav_button.visible = not host.combat_enabled and not workspace_tab
	if host.sidebar_title != null:
		host.sidebar_title.visible = not host.combat_enabled and not workspace_tab
	if workspace_tab and host.action_groups.has("phase"):
		host.action_groups.phase.container.visible = false

	var replay_active: bool = host.replay_controller != null and host.replay_controller.active
	var workspace_modal_open: bool = host.model_showcase != null or host.battlefield_editor != null
	if host.combat_hud != null:
		host.combat_hud.visible = not workspace_modal_open and host.combat_enabled and (host.main_menu == null or not host.main_menu.visible)
		if host.combat_hud.visible:
			host.combat_hud.fit_decision_banner(safe.position.x, safe.end.x)

	if host.gameplay_scroll != null and host.command_panel_body != null and host.match_tabs != null:
		if host.combat_enabled and not replay_active and not workspace_modal_open:
			host._fit_command_panel()
			host.command_panel.visible = host.command_panel_open and (host.main_menu == null or not host.main_menu.visible) and host.tactical_overlay_content == null
		else:
			host.command_panel.visible = false
		host._place_selection_card()
		if host.army_panel != null:
			var army_width := clampf(safe.size.x * 0.20, 224.0, 276.0)
			var board_top: float = maxf(safe.position.y, host._board_top())
			host.army_panel.position = Vector2(safe.position.x, board_top)
			host.army_panel.size.x = army_width
			var cmd_w: float = float(host.command_panel.size.x) if host.command_panel_open else 0.0
			var open_center := safe.size.x - army_width - cmd_w - 24.0
			var crowded: bool = bool(host.command_panel_open) and open_center < 520.0
			host.army_panel.visible = not workspace_modal_open and not replay_active and host.army_panel_open and (not crowded or host.compact_army_override) and host.combat_enabled and (host.main_menu == null or not host.main_menu.visible) and host.tactical_overlay_content == null
			if host.combat_hud != null:
				host.combat_hud.set_army_open(host.army_panel.visible)
		if host.command_panel != null and host.combat_hud != null:
			host.combat_hud.set_command_panel_open(host.command_panel_open)
		host.call_deferred("_sync_gameplay_workspace")

	host.sidebar_panel.visible = not workspace_modal_open and not host.combat_enabled and host.main_menu != null and not host.main_menu.visible
	sync_lan_banner(host)
	if host.guide_panel != null:
		host.guide_panel.visible = not workspace_modal_open and host.combat_enabled and not workspace_tab and (host.main_menu == null or not host.main_menu.visible) and safe.size.x >= 1600.0 and not host.command_panel_open
		var guide_x := safe.position.x
		if host.army_panel != null and host.army_panel.visible:
			guide_x = host.army_panel.position.x + host.army_panel.size.x + 12.0
		var g_top: float = maxf(safe.position.y, host._board_top())
		host.guide_panel.position = Vector2(guide_x, g_top)
		var guide_width := 272.0
		var guide_height := minf(210.0, maxf(120.0, safe.end.y - g_top - 16.0))
		host.guide_panel.custom_minimum_size = Vector2(0, 0)
		host.guide_panel.size = Vector2(guide_width, guide_height)
		if host.guide_label != null:
			host.guide_label.custom_minimum_size.x = 0

	if host.main_menu != null:
		host.main_menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		host.main_menu.set_in_match_mode(host.combat_enabled)
	if host.tactical_overlay != null:
		host.tactical_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		host.tactical_overlay.visible = host.tactical_overlay_content != null
		host._layout_tactical_overlay()
		if host.tactical_overlay_content == host.history_scroll and host.history_panel != null:
			host.history_panel.visible = true

	if army_preparation:
		host.call_deferred("_fit_preparation_board_to_layout", entering_army_preparation)
	else:
		host.preparation_camera_layout_area = Rect2()
	if host.auto_frame_toggle != null:
		host.call_deferred("_refresh_decision_camera")
	host._layout_combat_tray()
	if host.replay_controls_bar != null:
		host.replay_controls_bar.visible = replay_active and (host.main_menu == null or not host.main_menu.visible) and host.tactical_overlay_content == null
		if host.replay_controls_bar.visible:
			var bar_width := minf(680.0, maxf(320.0, safe.size.x - 16.0))
			var bar_height: float = host.replay_controls_bar.get_combined_minimum_size().y
			host.replay_controls_bar.size = Vector2(bar_width, bar_height)
			host.replay_controls_bar.position = Vector2(safe.position.x + (safe.size.x - bar_width) * 0.5, maxf(host._board_top(), safe.end.y - bar_height - 4.0))
	if host.combat_hud != null and host.combat_hud.has_method("set_quick_rail_suppressed"):
		var tray_blocking: bool = host.combat_tray != null and host.combat_tray.visible
		var drawer_blocking: bool = host.tactical_overlay_content != null
		host.combat_hud.set_quick_rail_suppressed(tray_blocking or replay_active or workspace_modal_open or drawer_blocking or not host.combat_enabled)
	sync_lan_banner(host)
	layout_toast_banner(host)
	host._layout_board_annotations()


static func layout_toast_banner(host) -> void:
	if host.get("toast_banner") == null or not host.toast_banner.visible:
		return
	var safe := UIRouter.safe_viewport_rect(host.get_viewport(), 12.0)
	var min_s: Vector2 = host.toast_banner.get_combined_minimum_size()
	var w := clampf(min_s.x + 12.0, 220.0, minf(520.0, safe.size.x - 32.0))
	var top := maxf(safe.position.y + 8.0, host._board_top() + 6.0)
	host.toast_banner.size = Vector2(w, maxf(32.0, min_s.y))
	host.toast_banner.position = Vector2(safe.position.x + (safe.size.x - w) * 0.5, top)


static func sync_lan_banner(host) -> void:
	if host.lan_status_banner == null:
		return
	var safe := UIRouter.safe_viewport_rect(host.get_viewport(), 12.0)
	var menu_open: bool = host.main_menu != null and host.main_menu.visible
	var overlay_open: bool = host.tactical_overlay_content != null
	host.lan_status_banner.sync_state(host.mode, host.guest_id, not host.host_session.get("token", "").is_empty(), host._selected_lan_port(), host.reconnect_coordinator.has_target(), host.reconnect_coordinator.endpoint_label(), host.combat_enabled, menu_open, overlay_open)
	if host.lan_status_banner.visible:
		var banner_top: float = maxf(safe.position.y, host._board_top())
		if host.combat_hud != null and host.combat_hud.header_panel != null and host.combat_hud.visible:
			banner_top = maxf(banner_top, host.combat_hud.header_panel.get_global_rect().end.y + 8.0)
		var banner_left: float = float(host.army_panel.position.x + host.army_panel.size.x + 12.0) if host.army_panel != null and host.army_panel.visible else safe.position.x
		var banner_right: float = float(host.command_panel.position.x - 12.0) if host.command_panel != null and host.command_panel.visible else safe.end.x
		if host.guide_panel != null and host.guide_panel.visible:
			banner_right = minf(banner_right, float(host.guide_panel.position.x - 12.0))
		var banner_width := maxf(300.0, banner_right - banner_left)
		host.lan_status_banner.position = Vector2(banner_left, banner_top)
		host.lan_status_banner.custom_minimum_size = Vector2(banner_width, 0.0)
		host.lan_status_banner.size = Vector2(banner_width, host.lan_status_banner.get_combined_minimum_size().y)


static func fit_command_panel(host) -> void:
	if not host.combat_enabled:
		return
	var safe := UIRouter.safe_viewport_rect(host.get_viewport(), 12.0)
	if host.gameplay_scroll != null:
		host.gameplay_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var mission_preparation: bool = host.Combat.Mission.actor(host.state) > 0
	var army_preparation: bool = not mission_preparation and host.Combat.UnitActions.setup_actor(host.state) > 0
	var panel_width := clampf(safe.size.x * (0.26 if army_preparation else 0.29), 300.0 if army_preparation else 326.0, 396.0)
	if army_preparation:
		panel_width = minf(panel_width, maxf(240.0, safe.size.x - 16.0))
	var top: float = maxf(safe.position.y, host._board_top())
	var effective_width: float = maxf(panel_width, float(host.command_panel.get_combined_minimum_size().x))
	effective_width = minf(effective_width, maxf(280.0, safe.size.x - 16.0))
	host.command_panel.position = Vector2(maxf(safe.position.x, safe.end.x - effective_width), top)
	var available_height := maxf(280.0, safe.end.y - top)
	host.command_panel.size = Vector2(effective_width, available_height)


static func layout_combat_tray(host) -> void:
	if host.combat_tray == null or not host.combat_tray.is_inside_tree():
		return
	var safe := UIRouter.safe_viewport_rect(host.get_viewport(), 12.0)
	var command_open: bool = host.command_panel != null and host.command_panel.visible
	var right: float = host.command_panel.position.x - 16.0 if command_open else safe.end.x
	var left: float = host.army_panel.position.x + host.army_panel.size.x + 12.0 if host.army_panel != null and host.army_panel.visible else safe.position.x
	host.combat_hud.fit_asset_toast(left, right)
	var gap := maxf(0.0, right - left)
	var tray_width := minf(640.0, gap)
	host.combat_tray.size = Vector2(tray_width, 0)
	var tray_style: StyleBox = host.combat_tray.get_theme_stylebox("panel")
	var tray_horizontal := 0.0
	if tray_style != null:
		tray_horizontal = tray_style.get_content_margin(SIDE_LEFT) + tray_style.get_content_margin(SIDE_RIGHT)
	host.combat_tray.body.custom_minimum_size.x = maxf(0.0, tray_width - tray_horizontal)
	var preferred_height: float = host.combat_tray.content_height()
	var tray_height := minf(preferred_height, maxf(180.0, safe.end.y - host._board_top() - 8.0))
	host.combat_tray.custom_minimum_size = Vector2(tray_width, 0)
	host.combat_tray.size = Vector2(tray_width, tray_height)
	# Center inside the open board gap while guaranteeing >=12px clearance from both rails
	var centered_x := left + maxf(0.0, (gap - tray_width) * 0.5)
	host.combat_tray.position = Vector2(centered_x, maxf(host._board_top(), safe.end.y - tray_height - 12.0))
	host._fit_army_panel_height()


static func fit_army_panel_height(host) -> void:
	if host.army_panel == null or not host.army_panel.is_visible_in_tree():
		return
	var safe := UIRouter.safe_viewport_rect(host.get_viewport(), 12.0)
	var bottom := safe.end.y
	var tray_open: bool = host.combat_tray.is_visible_in_tree()
	if tray_open:
		bottom = minf(bottom, host.combat_tray.position.y - 10.0)
	host.army_panel.size.y = maxf(180.0 if tray_open else 220.0, bottom - host.army_panel.position.y)


static func layout_tactical_overlay(host) -> void:
	if host.tactical_overlay == null:
		return
	var safe := UIRouter.safe_viewport_rect(host.get_viewport(), 12.0)
	var frame := host.tactical_overlay.get_node_or_null("TacticalScreen") as PanelContainer
	if frame == null:
		return
	var backdrop := host.tactical_overlay.get_node_or_null("Backdrop") as ColorRect
	var content: Control = host.tactical_overlay_content
	var is_drawer: bool = host.combat_enabled and content in [
		host.datasheet_details,
		host.history_scroll,
		host.mission_overview_scroll,
		host.help_scroll,
		host.diagnostics_scroll,
	]
	var is_workspace: bool = content in [host.workshop_scroll, host.tools_scroll, host.new_match_scroll]
	if backdrop != null:
		backdrop.color = Color(0.025, 0.035, 0.055, 0.34) if is_drawer else UiTokens.BACKDROP_DIM

	frame.anchor_left = 0.0
	frame.anchor_top = 0.0
	frame.anchor_right = 0.0
	frame.anchor_bottom = 0.0
	if is_drawer:
		var drawer_w := clampf(safe.size.x * 0.42, 420.0, minf(560.0, safe.size.x - 16.0))
		var top: float = maxf(safe.position.y, host._board_top())
		var h := maxf(280.0, safe.end.y - top)
		frame.position = Vector2(safe.end.x - drawer_w, top)
		frame.size = Vector2(drawer_w, h)
		var box := UiTheme.make_box(UiTokens.SURFACE_MODAL, UiTokens.border_emphasis(), UiTokens.RADIUS_LG, 1, 14.0, 12.0, 14)
		box.corner_radius_top_right = 0
		box.corner_radius_bottom_right = 0
		frame.add_theme_stylebox_override(&"panel", box)
		return

	frame.add_theme_stylebox_override(&"panel", UiTheme.make_box(UiTokens.SURFACE_MODAL, UiTokens.border_emphasis(), UiTokens.RADIUS_LG, 1, 14.0, 12.0, 14))
	var max_w := 1680.0 if is_workspace else 960.0
	if content == host.mission_overview_scroll:
		max_w = 880.0
	var width := minf(max_w, safe.size.x - (8.0 if is_workspace else 32.0))
	var height := safe.size.y if is_workspace else minf(780.0, safe.size.y - 16.0)
	frame.position = Vector2(safe.position.x + (safe.size.x - width) * 0.5, safe.position.y + (safe.size.y - height) * 0.5)
	frame.size = Vector2(width, height)
