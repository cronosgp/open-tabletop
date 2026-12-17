extends RefCounted
## Board camera, hover picking, facing preview, and 3D health/annotation layout extracted from main.gd.

const TableCameraMotion = preload("res://scripts/ui/table_camera_motion.gd")
const DecisionCamera = preload("res://scripts/ui/decision_camera.gd")
const Rules = preload("res://scripts/rules.gd")
const ArmyList = preload("res://scripts/ui/army_roster.gd")
const BaseGeometry = preload("res://scripts/edition_11/base_geometry.gd")
const PerfMetrics = preload("res://scripts/ui/perf_metrics.gd")

## Pending human placement for an interactive immediate stratagem whose
## descriptor carries a placement_mode. Static (single app host) so the
## pending state lives outside main.gd's line budget; cleared on submit,
## Auto-place, or Esc before any command is sent (no CP spent on cancel).
static var pending_faction_action: Dictionary = {}


static func pending_placement() -> Dictionary:
	return pending_faction_action.duplicate(true)


static func begin_pending_placement(host, descriptor: Dictionary) -> void:
	pending_faction_action = descriptor.duplicate(true)
	if host.faction_actions_panel != null and host.faction_actions_panel.has_method("show_placement_prompt"):
		host.faction_actions_panel.show_placement_prompt(descriptor)


static func clear_pending_placement(host) -> void:
	pending_faction_action = {}
	if host != null and host.faction_actions_panel != null and host.faction_actions_panel.has_method("clear_placement_prompt"):
		host.faction_actions_panel.clear_placement_prompt()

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

static func marquee_allowed(host) -> bool:
	if (host.replay_controller != null and host.replay_controller.active) or (host.network_extensions != null and host.network_extensions.spectator_mode):
		return false
	if not host.combat_enabled:
		return true
	var actor: int = int(host._match_actor())
	if actor != int(host._local_player()) or int(host.state.get("test_winner", 0)) != 0:
		return false
	if host.mode == "host" and host.guest_id == 0:
		return false
	if not host.Combat.UnitActions.pending(host.state).is_empty() or not host.Combat.Reanimation.pending(host.state).is_empty():
		return false
	if host.Combat.OathOfMoment.needs_choice(host.state) or host.Combat.VowedTarget.needs_choice(host.state) or host.Combat.Doctrines.needs_choice(host.state) or host.Combat.Awakened.needs_setup(host.state) or not host.Combat.Stratagems.pending(host.state).is_empty():
		return false
	var phase := str(host.state.get("phase", ""))
	if phase == "deployment":
		return host.Deployment.current(host.state) >= 0
	return phase == "movement" and host.state.get("pending_contact", {}).is_empty()

static func eligible_squad_models(host, squad_id: int) -> Array[int]:
	var models: Array[int] = []
	var owner := int(host._local_player())
	for id_val: Variant in host.state.get("units", {}):
		var id := int(id_val)
		var unit: Dictionary = host.state.units[id_val]
		if int(unit.get("squad", -1)) != squad_id:
			continue
		if int(unit.get("wounds", 0)) <= 0 or not bool(unit.get("on_battlefield", true)):
			continue
		if host.combat_enabled and int(unit.get("owner", 0)) != owner:
			continue
		models.append(id)
	models.sort()
	return models

static func normalized_selected_models(host) -> Array[int]:
	var clean: Array[int] = []
	if host.state.is_empty():
		return clean
	var units: Dictionary = host.state.get("units", {})
	if host.selected >= 0 and units.has(host.selected):
		var sel_u: Dictionary = units[host.selected]
		if int(sel_u.get("wounds", 0)) > 0 and bool(sel_u.get("on_battlefield", true)):
			var sel_sq := int(sel_u.get("squad", -1))
			for id_val: Variant in host.selected_models:
				var id := int(id_val)
				if clean.has(id) or not units.has(id): continue
				var u: Dictionary = units[id]
				if int(u.get("wounds", 0)) <= 0 or not bool(u.get("on_battlefield", true)): continue
				if int(u.get("squad", -2)) != sel_sq: continue
				clean.append(id)
			if not clean.has(host.selected):
				clean.clear()
				clean.append(host.selected)
	return clean

static func sanitize_selected_models(host) -> void:
	host.selected_models = normalized_selected_models(host)
	if host.selected_models.size() <= 1:
		host.group_preview_rotation = 0.0

static func set_single_selection(host, model_id: int) -> void:
	host.selected = model_id
	host.selected_models.clear()
	if model_id >= 0:
		host.selected_models.append(model_id)
	host.group_preview_rotation = 0.0

static func set_batch_selection(host, models: Array[int], primary: int = -1) -> void:
	host.selected_models.clear()
	var seen := {}
	for id: int in models:
		if not seen.has(id) and host.state.get("units", {}).has(id):
			seen[id] = true
			host.selected_models.append(id)
	if host.selected_models.is_empty():
		host.selected = -1
	elif primary >= 0 and host.selected_models.has(primary):
		host.selected = primary
	else:
		host.selected = host.selected_models[0]
	host.group_preview_rotation = 0.0

static func toggle_select_whole_squad(host) -> void:
	if not host.state.get("units", {}).has(host.selected):
		return
	var sq := int(host.state.units[host.selected].get("squad", -1))
	var eligible: Array[int] = eligible_squad_models(host, sq)
	if eligible.is_empty():
		return
	var current := normalized_selected_models(host)
	if current.size() >= eligible.size() and eligible.size() > 1:
		set_single_selection(host, host.selected)
	else:
		set_batch_selection(host, eligible, host.selected)
	host._refresh_for_selection()

static func choose_roster_model(host, model_id: int) -> void:
	if not host.state.units.has(model_id):
		return
	host.get_viewport().set_input_as_handled()
	host._clear_placement_feedback()
	set_single_selection(host, model_id)
	host._set_command_panel_open(true)
	host._finish_roster_choice()

static func finish_roster_choice(host) -> void:
	host._refresh_for_selection()
	host._focus_selected_unit()

static func pick_model(host, point: Vector2) -> int:
	var nearest := -1
	var closest := 1.0
	for id: int in host.state.units:
		var preview: Dictionary = host.Combat.UnitActions.pending(host.state).get("positions", {}) if host.combat_enabled else {}
		if host.combat_enabled and host.Combat.UnitActions.pending(host.state).get("kind", "") == "healing": preview = host.Combat.UnitActions.pending(host.state).placements
		if (host.state.units[id].get("wounds", 1) <= 0 or not host.state.units[id].get("on_battlefield", true)) and not preview.has(id): continue
		var distance: float = point.distance_to(preview.get(id, host.state.units[id].position))
		if distance < closest:
			closest = distance
			nearest = id
	return nearest

static func place_selection_card(host) -> void:
	if host.selection_panel == null:
		return
	if host.combat_enabled and host.army_card_host != null:
		if host.selection_panel.get_parent() != host.army_card_host:
			host.selection_panel.reparent(host.army_card_host)
	elif host.selection_home != null and host.selection_panel.get_parent() != host.selection_home:
		host.selection_panel.reparent(host.selection_home)
		host.selection_home.move_child(host.selection_panel, mini(host.selection_home_index, host.selection_home.get_child_count() - 1))

static func keep_model_card_visible(host) -> void:
	if host.selection_card == null:
		return
	place_selection_card(host)
	var content: Node = host.selection_card.get_parent()
	if content == null:
		return
	if int(host.state.get("test_winner", 0)) != 0:
		content.visible = false
		return
	if host.state.units.has(host.selected):
		content.visible = true
		if host.selection_panel != null:
			host.selection_panel.visible = true

static func models_in_screen_rect(host, rect: Rect2, owner: int, restricted_squad: int = -1) -> Dictionary:
	var abs_rect := rect.abs()
	var center_pt := abs_rect.get_center()
	var by_squad: Dictionary = {}
	var screen_dist: Dictionary = {}
	for id_val: Variant in host.state.get("units", {}):
		var id := int(id_val)
		if not host.pieces.has(id) or not host.pieces[id].visible:
			continue
		var unit: Dictionary = host.state.units[id_val]
		if int(unit.get("wounds", 0)) <= 0 or not bool(unit.get("on_battlefield", true)):
			continue
		if host.combat_enabled and int(unit.get("owner", -1)) != owner:
			continue
		var sq := int(unit.get("squad", -1))
		if restricted_squad >= 0 and sq != restricted_squad:
			continue
		var world: Vector3 = host.pieces[id].global_position
		if host.camera.is_position_behind(world):
			continue
		var center: Vector2 = host.camera.unproject_position(world)
		var radius: float = float(unit.get("radius", 0.5))
		var rx := center.distance_to(host.camera.unproject_position(world + Vector3(radius, 0, 0)))
		var rz := center.distance_to(host.camera.unproject_position(world + Vector3(0, 0, radius)))
		var pad := maxf(rx, rz) * 0.5
		var clamped := Vector2(clampf(center.x, abs_rect.position.x, abs_rect.end.x), clampf(center.y, abs_rect.position.y, abs_rect.end.y))
		if abs_rect.has_point(center) or center.distance_to(clamped) <= pad:
			if not by_squad.has(sq):
				by_squad[sq] = []
			(by_squad[sq] as Array).append(id)
			screen_dist[id] = center.distance_squared_to(center_pt)
	if by_squad.is_empty():
		return {"squad": -1, "models": [], "primary": -1}
	var current_sq := int(host.state.units[host.selected].get("squad", -1)) if host.state.units.has(host.selected) else -1
	var winning_sq := -1
	var best_count := -1
	for sq_val: Variant in by_squad:
		var sq := int(sq_val)
		var count: int = (by_squad[sq] as Array).size()
		if count > best_count:
			best_count = count
			winning_sq = sq
		elif count == best_count:
			if sq == current_sq:
				winning_sq = sq
			elif winning_sq != current_sq and sq < winning_sq:
				winning_sq = sq
	var chosen: Array[int] = []
	for id_val: Variant in by_squad[winning_sq]:
		chosen.append(int(id_val))
	chosen.sort()
	var primary := chosen[0]
	var best_d := INF
	for id: int in chosen:
		var d := float(screen_dist.get(id, INF))
		if d < best_d:
			best_d = d
			primary = id
	return {"squad": winning_sq, "models": chosen, "primary": primary}

static func marquee_restricted_squad(host) -> int:
	if not host.combat_enabled:
		return -1
	if str(host.state.get("phase", "")) == "deployment":
		return host.Deployment.current(host.state)
	var pending_move: Dictionary = host.state.get("pending_move", {})
	if not pending_move.is_empty():
		return int(pending_move.get("squad", -1))
	return -1

static func sync_marquee_overlay(host) -> void:
	if host.marquee_overlay == null:
		return
	if not host._marquee_dragging:
		host.marquee_overlay.update_box(false, Rect2(), "")
		return
	var rect := Rect2(host._marquee_start, host._marquee_current - host._marquee_start).abs()
	var restricted := marquee_restricted_squad(host)
	var picked := models_in_screen_rect(host, rect, int(host._local_player()), restricted)
	var models: Array = picked.get("models", [])
	var caption := ""
	if not models.is_empty():
		var sq := int(picked.get("squad", -1))
		var sq_name := str(host.state.get("squads", {}).get(sq, {}).get("name", "Squad"))
		caption = "%d model%s · %s" % [models.size(), "" if models.size() == 1 else "s", sq_name]
	else:
		caption = "No movable models in box"
	host.marquee_overlay.update_box(true, rect, caption)

static func formation_placements(host, target: Vector2, target_elevation: float, rotation_rad: float) -> Array[Dictionary]:
	var models: Array[int] = host._normalized_selected_models()
	var placements: Array[Dictionary] = []
	if models.is_empty():
		return placements
	var centroid := Vector2.ZERO
	for id: int in models:
		centroid += host.state.units[id].position as Vector2
	centroid /= float(models.size())
	var override_elev := false
	var sel_elev := float(host.state.units.get(host.selected, {}).get("elevation", 0.0))
	if host.movement_elevation_choice != null and host.movement_elevation_choice.visible and host.movement_elevation_choice.selected >= 0 and target_elevation >= 0.0:
		if absf(target_elevation - sel_elev) > 0.001:
			override_elev = true
	var rotating := absf(rotation_rad) > 0.001
	for id: int in models:
		var unit: Dictionary = host.state.units[id]
		var rel := (unit.position as Vector2) - centroid
		var dest := target + (rel.rotated(rotation_rad) if rotating else rel)
		var facing := NAN
		if rotating and (not BaseGeometry.is_circular(unit) or float(unit.get("base", {}).get("pivot_inches", 0.0)) > 0.0):
			facing = wrapf(float(unit.get("facing", 0.0)) + rotation_rad, -PI, PI)
		var dest_elev := target_elevation if override_elev else -1.0
		placements.append({"model": id, "destination": dest, "destination_elevation": dest_elev, "facing": facing})
	return placements

static func can_rotate_preview_facing(host) -> bool:
	if not host.combat_enabled or not host.state.units.has(host.selected): return false
	if host._match_actor() != host._local_player() or int(host.state.get("test_winner", 0)) != 0 or (host.mode == "host" and host.guest_id == 0): return false
	var unit: Dictionary = host.state.units[host.selected]
	if int(unit.get("owner", -1)) != host._local_player() or int(unit.get("wounds", 0)) <= 0 or not bool(unit.get("on_battlefield", true)): return false
	if not host.Combat.UnitActions.pending(host.state).is_empty() or not host.Combat.Reanimation.pending(host.state).is_empty(): return false
	var multi: bool = host._normalized_selected_models().size() > 1
	if not multi and BaseGeometry.is_circular(unit) and float(unit.get("base", {}).get("pivot_inches", 0.0)) <= 0.0: return false
	if host.state.phase == "deployment":
		return host.Combat.Deployment.current(host.state) == int(unit.get("squad", -1))
	if not host.state.pending_contact.is_empty():
		return not multi and host.state.pending_contact.get("origins", {}).has(host.selected) and not host.state.pending_contact.get("locked", {}).has(host.selected)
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
	var multi_count: int = host._normalized_selected_models().size()
	if multi_count > 1:
		var rot_deg := "%+.0f°" % rad_to_deg(wrapf(float(host.group_preview_rotation), -PI, PI))
		host.facing_label.text = "Formation · %s (%d models)" % [rot_deg, multi_count]
		host.reset_facing_button.disabled = absf(float(host.group_preview_rotation)) <= 0.001
		return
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
