extends RefCounted
## Board camera, hover picking, facing preview, and 3D health/annotation layout extracted from main.gd.

const TableCameraMotion = preload("res://scripts/ui/table_camera_motion.gd")
const DecisionCamera = preload("res://scripts/ui/decision_camera.gd")
const Rules = preload("res://scripts/rules.gd")
const ArmyList = preload("res://scripts/ui/army_roster.gd")
const BaseGeometry = preload("res://scripts/edition_11/base_geometry.gd")
const PerfMetrics = preload("res://scripts/ui/perf_metrics.gd")

static func look_from_player_side(host, player: int = 0, manual: bool = true) -> void:
	if host.camera == null or host.pivot == null: return
	if manual:
		host._manual_camera_control()
	else:
		host._stop_camera_motion()
		host.camera_manual_override = false
	host.angle = host._table_angle_for(player if player in [1, 2] else host._table_seat())
	host.orbit_angle_target = host.angle
	host.orbit_angle_active = false
	host.zoom = host._opening_zoom()
	host.pivot.position = Vector3.ZERO
	host._update_camera()

static func camera_board_area(host) -> Rect2:
	var viewport_size: Vector2 = host.get_viewport().get_visible_rect().size
	var left := 16.0
	var right: float = viewport_size.x - 16.0
	var bottom: float = viewport_size.y - 16.0
	if host.sidebar_panel.is_visible_in_tree(): left = host.sidebar_panel.get_global_rect().end.x + 16.0
	if host.army_panel != null and host.army_panel.is_visible_in_tree(): left = maxf(left, host.army_panel.get_global_rect().end.x + 16.0)
	if host.command_panel != null and host.command_panel.is_visible_in_tree():
		var command_rect: Rect2 = host.command_panel.get_global_rect()
		if command_rect.position.y <= host._board_top() + 8.0: right = command_rect.position.x - 16.0
		else: bottom = minf(bottom, command_rect.position.y - 16.0)
	if host.guide_panel.is_visible_in_tree(): left = maxf(left, host.guide_panel.get_global_rect().end.x + 16.0)
	if host.combat_tray != null and host.combat_tray.is_visible_in_tree(): bottom = minf(bottom, host.combat_tray.position.y - 16.0)
	return Rect2(Vector2(left, host._board_top()), Vector2(maxf(0, right - left), maxf(0, bottom - host._board_top())))

static func decision_camera_subject(host, selected_override: int = -999) -> Dictionary:
	if not host.combat_enabled or host.action_groups.is_empty() or int(host.state.get("test_winner", 0)) != 0: return {}
	var context := {
		"defense": host.action_groups.defense.container.visible,
		"reaction": host.action_groups.reaction.container.visible,
		"reaction_squad": host.reaction_squad.get_selected_id(),
		"contact": host.action_groups.contact.container.visible,
		"movement": host.action_groups.movement.container.visible,
		"attack": host.action_groups.attack.container.visible,
		"attack_target": host.plan_target.get_selected_id(),
		"deployment": host.action_groups.deployment.container.visible,
		"ordinary": host.action_groups.movement.container.visible or host.action_groups.attack.container.visible or host.action_groups.contact.container.visible}
	if host.action_groups.unit.container.visible and host.unit_action_picker.visible and host.unit_action_picker.selected >= 0:
		var choice: Variant = host.unit_action_picker.get_selected_metadata()
		if choice is Dictionary and choice.get("action", "") == "core-stratagem" and choice.get("value", "") == "fire-overwatch":
			context.overwatch_squad = int(choice.get("target", -1))
	var subject_selected: int = host.selected if selected_override == -999 else selected_override
	return DecisionCamera.subject(host.state, subject_selected, host.attack_draft, context, host._match_actor())

static func process(host, delta: float) -> void:
	if host.replay_controller != null: host.replay_controller.tick(host, delta)
	if not host.placement_feedback.message.is_empty() and host.state.units.has(host.placement_feedback.model):
		host.placement_feedback.visible = host.main_menu != null and not host.main_menu.visible and host.tactical_overlay_content == null
		host.placement_feedback.place(host.camera, camera_board_area(host))
	if host.setup_notice != null and host.status != null:
		var notice: String = host.status.text
		if not host.autosave_error.is_empty() and host.state.get("phase") != "army_selection": notice += "\nAutosave failed: " + host.autosave_error
		if host.setup_notice.text != notice: host.setup_notice.text = notice
	if host.main_menu != null and host.main_menu.visible:
		if not host.combat_enabled and host.tactical_overlay_content == null and host.camera != null and host.pivot != null:
			var dt_idle := minf(maxf(delta, 0.0), 0.05)
			if host.reduced_motion_enabled:
				if absf(host.angle) < 0.05:
					host.angle = 0.55
				host.zoom = minf(host.zoom, 17.5)
			else:
				host.angle += dt_idle * 0.055
				host.zoom = lerpf(host.zoom, 17.5, minf(1.0, dt_idle * 2.0))
			host._update_camera(false)
		return
	if host.local_player_handoff != null and host.local_player_handoff.visible: return
	if host.tactical_overlay_content != null: return
	var camera_smooth: bool = host._camera_smoothing_enabled()
	var dt := minf(maxf(delta, 0.0), 0.05)
	var camera_moving := false
	var t_cam := PerfMetrics.scope_begin(host, &"camera_update")
	if host.wheel_zoom_target > 0.0:
		camera_moving = true
		advance_wheel_zoom(host, delta)
	var block_camera_keys: bool = host._keyboard_choice_has_focus()
	var orbit_input := 0.0
	if not block_camera_keys and not (Input.is_key_pressed(KEY_SHIFT) and host._can_rotate_preview_facing()):
		orbit_input = Input.get_axis(host.INPUT_CAMERA_ORBIT_LEFT, host.INPUT_CAMERA_ORBIT_RIGHT)
	if not is_zero_approx(orbit_input):
		host.orbit_angle_active = false
		host._claim_manual_camera_control(false)
	var target_orbit_velocity := orbit_input * 1.85
	if not camera_smooth:
		host.orbit_velocity = target_orbit_velocity
	else:
		host.orbit_velocity = lerpf(host.orbit_velocity, target_orbit_velocity, TableCameraMotion.orbit_velocity_weight(dt, true))
		if is_zero_approx(orbit_input) and absf(host.orbit_velocity) < 0.001:
			host.orbit_velocity = 0.0
	if not is_zero_approx(host.orbit_velocity):
		camera_moving = true
		host.angle = wrapf(host.angle + host.orbit_velocity * dt, -PI, PI)
		host._update_camera(true)
		host.camera_annotations_dirty = true
	if host.orbit_angle_active:
		camera_moving = true
		var diff: float = angle_difference(host.angle, host.orbit_angle_target)
		if not camera_smooth or absf(diff) < 0.0005:
			host.angle = wrapf(host.orbit_angle_target, -PI, PI)
			host.orbit_angle_active = false
		else:
			host.angle = wrapf(host.angle + diff * TableCameraMotion.orbit_weight(dt, true), -PI, PI)
		host._update_camera(true)
		host.camera_annotations_dirty = true
	var direction := Vector3.ZERO
	if not block_camera_keys:
		var pan_x := Input.get_axis(host.INPUT_CAMERA_PAN_LEFT, host.INPUT_CAMERA_PAN_RIGHT)
		var pan_z := Input.get_axis(host.INPUT_CAMERA_PAN_UP, host.INPUT_CAMERA_PAN_DOWN)
		if is_zero_approx(pan_x) and is_zero_approx(pan_z) and host.get_viewport().gui_get_focus_owner() == null:
			pan_x = float(int(Input.is_key_pressed(KEY_RIGHT)) - int(Input.is_key_pressed(KEY_LEFT)))
			pan_z = float(int(Input.is_key_pressed(KEY_DOWN)) - int(Input.is_key_pressed(KEY_UP)))
		direction = Vector3(pan_x, 0.0, pan_z)
	if direction != Vector3.ZERO:
		host._claim_manual_camera_control(false)
	var pan_speed := clampf(host.zoom * 0.72, 4.0, 32.0)
	if Input.is_key_pressed(KEY_SHIFT):
		pan_speed *= 1.65
	var target_velocity := direction.limit_length().rotated(Vector3.UP, host.angle) * pan_speed if direction != Vector3.ZERO else Vector3.ZERO
	if not camera_smooth:
		host.pan_velocity = target_velocity
	else:
		host.pan_velocity = host.pan_velocity.lerp(target_velocity, TableCameraMotion.pan_weight(dt, true))
		if target_velocity == Vector3.ZERO and host.pan_velocity.length_squared() < 0.0001:
			host.pan_velocity = Vector3.ZERO
	if host.pan_velocity != Vector3.ZERO:
		camera_moving = true
		host.pivot.position += host.pan_velocity * dt
		var limit: Vector2 = Rules.half_board(host.state) + Vector2(12, 12)
		host.pivot.position.x = clampf(host.pivot.position.x, -limit.x, limit.x)
		host.pivot.position.z = clampf(host.pivot.position.z, -limit.y, limit.y)
		host.camera_annotations_dirty = true
	PerfMetrics.scope_end(host, &"camera_update", t_cam)
	if host.camera != null:
		if host.m11_session != null and host.combat_enabled:
			var t_sess := PerfMetrics.scope_begin(host, &"m11_session")
			host.m11_session.process_frame(host, dt)
			PerfMetrics.scope_end(host, &"m11_session", t_sess)
		elif host.network_extensions != null and host.combat_enabled:
			host.network_extensions.chess_clock.sync_active_actor(host._match_actor())
			host.network_extensions.chess_clock.tick(dt)
			host.network_extensions.social_channel.tick_pings(dt)
		if host.reduced_motion_enabled or not host._board_motion_enabled():
			host.camera_trauma = 0.0
		if host.camera_shake_applied != Vector2.ZERO:
			host.camera.h_offset -= host.camera_shake_applied.x
			host.camera.v_offset -= host.camera_shake_applied.y
			host.camera_shake_applied = Vector2.ZERO
		if host.camera_trauma > 0.0:
			host.camera_shake_time += dt
			host.camera_trauma = TableCameraMotion.next_trauma(host.camera_trauma, dt)
			var offset := TableCameraMotion.shake_offset(host.camera_trauma, host.camera_shake_time, Vector2(0.32, 0.22), host.reduced_motion_enabled)
			host.camera_shake_applied = Vector2(offset.x, offset.y)
			host.camera.h_offset += host.camera_shake_applied.x
			host.camera.v_offset += host.camera_shake_applied.y
	if host.camera_annotations_dirty:
		host.camera_annotation_cooldown -= delta
		if not camera_moving or host.camera_annotation_cooldown <= 0.0:
			host.camera_annotation_cooldown = 0.04
			host.camera_annotations_dirty = false
			var t_ann := PerfMetrics.scope_begin(host, &"annotations_layout")
			layout_board_annotations(host)
			PerfMetrics.scope_end(host, &"annotations_layout", t_ann)
	host.hover_time += delta
	var hover_cadence := 0.12 if camera_moving else 0.05
	if host.hover_time >= hover_cadence and not Input.is_mouse_button_pressed(MOUSE_BUTTON_MIDDLE):
		var viewport: Viewport = host.get_viewport()
		var mouse: Vector2 = viewport.get_mouse_position()
		var over_board := viewport.gui_get_hovered_control() == null
		var camera_changed: bool = host.pivot.position != host.last_hover_pivot or not is_equal_approx(host.zoom, host.last_hover_zoom) or not is_equal_approx(host.angle, host.last_hover_angle)
		var over_board_changed: bool = over_board != host.last_hover_over_board
		var board_mouse_moved: bool = over_board and mouse.distance_squared_to(host.last_hover_mouse) >= 9.0
		if host.hover_guides_dirty or over_board_changed or board_mouse_moved or (over_board and camera_changed):
			host.hover_time = 0.0
			host.hover_guides_dirty = false
			host.last_hover_mouse = mouse
			host.last_hover_over_board = over_board
			host.last_hover_pivot = host.pivot.position
			host.last_hover_zoom = host.zoom
			host.last_hover_angle = host.angle
			var t_hover := PerfMetrics.scope_begin(host, &"hover_guides")
			host._update_hover_guides()
			update_board_annotation_hover(host)
			PerfMetrics.scope_end(host, &"hover_guides", t_hover)

static func advance_wheel_zoom(host, delta: float) -> void:
	if host.wheel_zoom_target <= 0.0: return
	var next := lerpf(host.zoom, host.wheel_zoom_target, TableCameraMotion.zoom_weight(delta, host._board_motion_enabled()))
	if absf(next - host.wheel_zoom_target) < 0.005:
		next = host.wheel_zoom_target
		host.wheel_zoom_target = 0.0
	var anchor: Variant = host.wheel_zoom_anchor
	# The camera has a horizontal projection offset for the command panel.
	var lens_offset: Vector3 = host.camera.global_basis.x * host.camera.h_offset
	host.pivot.position = TableCameraMotion.anchored_pivot(host.pivot.position + lens_offset, anchor, next / host.zoom) - lens_offset
	var limit: Vector2 = Rules.half_board(host.state) + Vector2(12, 12)
	host.pivot.position.x = clampf(host.pivot.position.x, -limit.x, limit.x)
	host.pivot.position.z = clampf(host.pivot.position.z, -limit.y, limit.y)
	host.zoom = next
	host._update_camera(host.wheel_zoom_target > 0.0)

static func pick_model_from_screen(host, screen_position: Vector2) -> int:
	var nearest := -1
	var best_ratio := INF
	for id: int in host.state.units:
		if not host.pieces.has(id) or not host.pieces[id].visible: continue
		var unit: Dictionary = host.state.units[id]
		if unit.get("wounds", 1) <= 0 or not unit.get("on_battlefield", true): continue
		var world: Vector3 = host.pieces[id].global_position
		if host.camera.is_position_behind(world): continue
		var center: Vector2 = host.camera.unproject_position(world)
		var radius: float = float(unit.get("radius", 0.5))
		var radius_x := center.distance_to(host.camera.unproject_position(world + Vector3(radius, 0, 0)))
		var radius_z := center.distance_to(host.camera.unproject_position(world + Vector3(0, 0, radius)))
		var hit_radius := maxf(radius_x, radius_z) + 8.0
		var ratio := screen_position.distance_to(center) / maxf(hit_radius, 1.0)
		if ratio <= 1.0 and ratio < best_ratio:
			best_ratio = ratio
			nearest = id
	return nearest

static func can_rotate_preview_facing(host) -> bool:
	if not host.combat_enabled or not host.state.units.has(host.selected): return false
	if host._match_actor() != host._local_player() or int(host.state.get("test_winner", 0)) != 0 or (host.mode == "host" and host.guest_id == 0): return false
	var unit: Dictionary = host.state.units[host.selected]
	if int(unit.get("owner", -1)) != host._local_player() or int(unit.get("wounds", 0)) <= 0 or not bool(unit.get("on_battlefield", true)): return false
	if not host.Combat.UnitActions.pending(host.state).is_empty() or not host.Combat.Reanimation.pending(host.state).is_empty(): return false
	if BaseGeometry.is_circular(unit) and float(unit.get("base", {}).get("pivot_inches", 0.0)) <= 0.0: return false
	if host.state.phase == "deployment":
		return host.Combat.Deployment.current(host.state) == int(unit.get("squad", -1))
	if not host.state.pending_contact.is_empty():
		return host.state.pending_contact.get("origins", {}).has(host.selected) and not host.state.pending_contact.get("locked", {}).has(host.selected)
	if host.state.phase == "movement":
		if not host.state.pending_move.is_empty():
			return int(host.state.pending_move.get("squad", -1)) == int(unit.get("squad", -2))
		return not bool(host.state.squads.get(unit.get("squad", -1), {}).get("moved", true))
	return false

static func refresh_facing_controls(host) -> void:
	if host.facing_controls == null: return
	var visible_now := can_rotate_preview_facing(host)
	host.facing_controls.visible = visible_now
	if not visible_now: return
	var unit: Dictionary = host.state.units[host.selected]
	var committed_facing := float(unit.get("facing", 0.0))
	var active_facing: float = host._current_preview_facing(host.selected)
	var degrees_text := "%+.0f°" % rad_to_deg(active_facing)
	var fp := BaseGeometry.footprint(unit)
	var pivot_cost := BaseGeometry.pivot_cost(unit, committed_facing, active_facing)
	var already_pivoted := false
	if not host.state.pending_move.is_empty():
		already_pivoted = bool(host.state.pending_move.get("pivoted", {}).get(host.selected, false))
	elif not host.state.pending_contact.is_empty():
		already_pivoted = bool(host.state.pending_contact.get("pivoted", {}).get(host.selected, false))
	var pivot_val := float(fp.pivot_inches)
	var pivot_note := "0\" pivot" if pivot_val <= 0.0 else ("pivoted (0\" extra)" if already_pivoted else ("Pivot %.0f\" fee applied" % pivot_val if pivot_cost > 0.0 else "Pivot %.0f\" on first rotation" % pivot_val))
	if host.state.phase == "deployment": pivot_note = "Free in deployment"
	var proxy_prefix := "Curated hull proxy · " if fp.dimensions_source == "curated_hull_proxy" else ""
	host.facing_label.text = "%sFacing %s · %s" % [proxy_prefix, degrees_text, pivot_note]
	host.reset_facing_button.disabled = absf(angle_difference(committed_facing, active_facing)) <= 0.001

static func update_board_annotation_hover(host) -> void:
	var hovered := -1
	if host.combat_enabled and host.board_label_zoom != host.BoardLabelZoom.WIDE and not host.board_label_allocating and host.get_viewport().gui_get_hovered_control() == null:
		var point: Vector2 = host.get_viewport().get_mouse_position()
		if camera_board_area(host).has_point(point): hovered = pick_model_from_screen(host, point)
	if hovered != host.board_label_hover:
		host.board_label_hover = hovered
		refresh_health_tags(host)
	update_tabletop_aids_hover(host)

static func update_tabletop_aids_hover(host) -> void:
	if host.tabletop_aids == null:
		return
	if host.combat_enabled and host.tabletop_aids.los_checker_active and host.state.units.has(host.selected) and host.state.units.has(host.board_label_hover) and host.board_label_hover != host.selected:
		host.tabletop_aids.set_los_preview(host.state, host.selected, host.board_label_hover)
	elif not host.tabletop_aids.los_checker_active:
		host.tabletop_aids.clear_los()
	if host.tabletop_aids.tape_active and host.get_viewport().gui_get_hovered_control() == null:
		var anchor: Variant = TableCameraMotion.ground_anchor(host.camera, host.get_viewport().get_mouse_position(), 0.0)
		if anchor is Vector3:
			var end_pt: Vector3 = anchor
			var label := ""
			if host.tabletop_aids.has_tape_anchor():
				var start_pt: Vector3 = host.tabletop_aids.get_tape_anchor()
				var m: Dictionary = host.tabletop_aids.measure_points(Vector2(start_pt.x, start_pt.z), Vector2(end_pt.x, end_pt.z))
				label = "%.1f\"" % float(m.total)
				host.tabletop_aids.set_tape_points(start_pt, end_pt, label)
			elif host.state.units.has(host.selected):
				var sel: Dictionary = host.state.units[host.selected]
				var start_pt := Vector3(sel.position.x, float(sel.get("elevation", 0.0)), sel.position.y)
				if host.state.units.has(host.board_label_hover) and host.board_label_hover != host.selected:
					var tgt: Dictionary = host.state.units[host.board_label_hover]
					end_pt = Vector3(tgt.position.x, float(tgt.get("elevation", 0.0)), tgt.position.y)
					var mm: Dictionary = host.tabletop_aids.measure_models(host.state, host.selected, host.board_label_hover)
					label = "%.1f\" base" % float(mm.get("edge", 0.0))
				else:
					var mp: Dictionary = host.tabletop_aids.measure_model_to_point(host.state, host.selected, Vector2(end_pt.x, end_pt.z))
					label = "%.1f\" edge" % float(mp.get("edge", 0.0))
				host.tabletop_aids.set_tape_points(start_pt, end_pt, label)
	elif not host.tabletop_aids.tape_active:
		host.tabletop_aids.clear_tape()

static func refresh_health_tags(host) -> void:
	host.board_label_candidates.clear()
	if host.health_tags.is_empty(): return
	var near: bool = host.board_label_zoom == host.BoardLabelZoom.NEAR
	var wide: bool = host.board_label_zoom == host.BoardLabelZoom.WIDE
	var show_health: bool = host.health_overlay_toggle != null and host.health_overlay_toggle.button_pressed
	var active_models: Array = decision_camera_subject(host).get("models", []) if host.combat_enabled else []
	var active_squads := {}
	for model: int in active_models: active_squads[host.state.units[model].squad] = true
	var selected_squad := int(host.state.units.get(host.selected, {}).get("squad", -1))
	var hovered_squad := int(host.state.units.get(host.board_label_hover, {}).get("squad", -1)) if not wide else -1
	var represented := {}
	var ids: Array = host.health_tags.keys()
	ids.sort()
	var priorities: Array[Array] = [[], [], [], [], []]
	for model: int in ids:
		var tag: Dictionary = host.health_tags[model]
		var ordinal: Label3D = tag.ordinal
		var label: Label3D = tag.label
		tag.root.hide()
		ordinal.hide()
		var unit: Dictionary = host.state.units.get(model, {})
		if not host.combat_enabled or int(unit.get("wounds", 0)) <= 0 or not unit.get("on_battlefield", true): continue
		var squad := int(unit.squad)
		var is_selected: bool = model == host.selected
		var is_hovered: bool = not wide and model == host.board_label_hover
		var is_active := active_squads.has(squad)
		var eligible: bool = host.board_label_allocating and host.allocation_markers[model].visible
		if host.board_label_allocating and not eligible: continue
		var squad_marker := not represented.has(squad) and squad != selected_squad and squad != hovered_squad
		var name := ""
		if is_selected or (near and is_hovered):
			name = ArmyList.model_label(host.state, model)
		elif not wide and ((is_hovered and squad != selected_squad) or (squad_marker and is_active)):
			name = str(host.state.squads[squad].name)
		elif wide and squad_marker:
			name = "◆"
		if squad_marker and not name.is_empty(): represented[squad] = true
		var priority := 0 if is_selected else (2 if is_active and not name.is_empty() else (3 if is_hovered else 4))
		if eligible:
			priorities[1].append(host.allocation_markers[model].get_child(0))
		var injured := int(unit.wounds) < maxi(1, int(unit.get("max_wounds", int(unit.wounds))))
		var show_wounds: bool = show_health and not wide and (is_selected or is_hovered or (near and not host.board_label_allocating and (injured or squad == selected_squad)))
		if show_wounds:
			var remaining := int(unit.wounds)
			var maximum := maxi(1, int(unit.get("max_wounds", remaining)))
			var ratio := clampf(float(remaining) / float(maximum), 0.0, 1.0)
			var fill: MeshInstance3D = tag.fill
			fill.scale.x = ratio
			fill.position.x = -0.34 + 0.34 * ratio
			var tint := Color("5ebd80") if ratio > 0.5 else (Color("e3ad52") if ratio > 0.25 else Color("dd665e"))
			if fill.material_override == null or fill.material_override.albedo_color != tint:
				fill.material_override = host._material(tint)
			var detail := "W %d/%d" % [remaining, maximum]
			if bool(host.state.squads[squad].get("battle_shocked", false)): detail += " · Shocked"
			if is_selected and near:
				detail += " · OC %d" % host.Combat.Morale.objective_control(host.state, model)
				if unit.get("moved", false): detail += " · Moved"
			var next_text := detail if name.is_empty() else "%s\n%s" % [name, detail]
			var next_pixel := 0.009 if near else 0.015
			var next_modulate := Color("f2df83") if is_selected else Color("f1f4f5")
			if label.text != next_text: label.text = next_text
			if not is_equal_approx(label.pixel_size, next_pixel): label.pixel_size = next_pixel
			label.set_meta(&"annotation_origin", Vector3(0, 0.31 if name.is_empty() else (0.47 if near else 0.76), 0))
			label.set_meta(&"annotation_can_shift", is_selected or priority == 2)
			if label.modulate != next_modulate: label.modulate = next_modulate
			priorities[priority].append(label)
		elif not name.is_empty():
			var ord_pixel := 0.022 if name == "◆" else (0.010 if near else 0.016)
			var ord_modulate := Color("f2df83") if is_selected else (Color("78cfe3") if unit.owner == 1 else Color("ffb38d"))
			if ordinal.text != name: ordinal.text = name
			if not is_equal_approx(ordinal.pixel_size, ord_pixel): ordinal.pixel_size = ord_pixel
			if ordinal.modulate != ord_modulate: ordinal.modulate = ord_modulate
			ordinal.set_meta(&"annotation_can_shift", is_selected or (not wide and priority == 2))
			priorities[priority].append(ordinal)
	for priority: Array in priorities:
		host.board_label_candidates.append_array(priority)
	layout_board_annotations(host)

static func layout_board_annotations(host) -> void:
	if host.camera == null or host.sidebar_panel == null or host.guide_panel == null: return
	if not host.combat_enabled:
		for label: Label3D in host.terrain_annotations: label.show()
		return
	var board_area := camera_board_area(host)
	var occupied: Array[Rect2] = []
	for label: Label3D in host.board_label_candidates:
		host._fit_board_annotation(label, board_area, occupied)
		if label.name == &"HealthText": label.get_parent().visible = label.visible
	for label: Label3D in host.terrain_annotations:
		if host.board_label_zoom == host.BoardLabelZoom.NEAR: host._fit_board_annotation(label, board_area, occupied)
		else: label.hide()
