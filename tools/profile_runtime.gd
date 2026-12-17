extends SceneTree
## Reproducible runtime performance benchmark for Open Tabletop.
## Exercises match start, UI button hover, board hover, unit clicks, and WASD/QE camera motion.

var _label := "run"
var _out_path := ""


func _initialize() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--label="):
			_label = arg.trim_prefix("--label=")
		elif arg.begins_with("--out="):
			_out_path = arg.trim_prefix("--out=")
	call_deferred("_run")


func _make_motion(pos: Vector2, rel: Vector2 = Vector2.ZERO) -> InputEventMouseMotion:
	var ev := InputEventMouseMotion.new()
	ev.position = pos
	ev.global_position = pos
	ev.relative = rel
	return ev


func _make_click(pos: Vector2, button: MouseButton = MOUSE_BUTTON_LEFT) -> InputEventMouseButton:
	var ev := InputEventMouseButton.new()
	ev.button_index = button
	ev.pressed = true
	ev.position = pos
	ev.global_position = pos
	return ev


func _make_key(keycode: Key, pressed: bool) -> InputEventKey:
	var ev := InputEventKey.new()
	ev.device = 0
	ev.keycode = keycode
	ev.physical_keycode = keycode
	ev.pressed = pressed
	return ev


func _start_realistic_match(game) -> void:
	if game.auto_models != null:
		game.auto_models.set_pressed_no_signal(false)
	game._refresh_army_choices()
	var selected_tactical := true
	for owner: int in [1, 2]:
		var wanted: String = game.TrainingRoster.Tactical.FIRE_ID if owner == 1 else game.TrainingRoster.Tactical.ASSAULT_ID
		var picker: OptionButton = game.saved_army_pickers.get(owner, null)
		var found := false
		if picker != null:
			for index in range(picker.item_count):
				var list: Variant = picker.get_item_metadata(index)
				if list is Dictionary and str(list.get("id", "")) == wanted:
					picker.select(index)
					found = true
					break
		if not found:
			selected_tactical = false
	if selected_tactical:
		game._start_saved_match(true, true)
	if not game.combat_enabled:
		game._start_prepared_match()
		game._dismiss_home(1, false)


func _run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	for _i in 3:
		await process_frame

	game.perf_metrics.set_enabled(true)
	var report := {
		"label": _label,
		"timestamp_utc": Time.get_datetime_string_from_system(true),
		"renderer": str(ProjectSettings.get_setting("rendering/renderer/rendering_method", "")),
		"headless": DisplayServer.get_name() == "headless",
		"scenarios": {},
	}

	# 1. Match Start
	game.perf_metrics.reset()
	var start_usec := Time.get_ticks_usec()
	_start_realistic_match(game)
	var match_start_ms := float(Time.get_ticks_usec() - start_usec) * 0.001
	var visual_ready_frames := 0
	var visual_ready_ms := match_start_ms
	var visual_loader: Variant = game.get("async_board_visual_loader")
	if visual_loader != null and is_instance_valid(visual_loader):
		while bool(visual_loader.progress().get("active", false)) and visual_ready_frames < 900:
			await process_frame
			visual_ready_frames += 1
		visual_ready_ms = float(Time.get_ticks_usec() - start_usec) * 0.001
	for _i in 20:
		await process_frame
	var start_summary: Dictionary = game.perf_metrics.summary()
	start_summary["match_start_sync_ms"] = match_start_ms
	start_summary["match_start_first_frame_ms"] = match_start_ms
	start_summary["time_to_all_visuals_attached_ms"] = visual_ready_ms
	start_summary["visuals_ready_frames"] = visual_ready_frames
	start_summary["unit_count"] = game.state.get("units", {}).size()
	report["scenarios"]["match_start"] = start_summary

	# Put units on battlefield in movement phase for realistic in-match hover/clicks/camera
	var model_ids: Array[int] = []
	for uid_var: Variant in game.state.units:
		var uid := int(uid_var)
		var u: Dictionary = game.state.units[uid]
		u["on_battlefield"] = true
		if int(u.get("wounds", 0)) > 0:
			model_ids.append(uid)
	model_ids.sort()
	game.state["phase"] = "movement"
	game.state["active"] = 1
	if not model_ids.is_empty():
		game.selected = model_ids[0]
	game._refresh()
	for _i in 5:
		await process_frame

	# 2. UI Button Hover Sweep
	var hover_targets: Array[Vector2] = []
	for ctrl: Control in [game.combat_hud.tools_button, game.combat_hud.menu_button, game.combat_hud.command_panel_button, game.end_button, game.datasheet_button]:
		if ctrl != null and ctrl.is_visible_in_tree():
			hover_targets.append(ctrl.get_global_rect().get_center())
	if hover_targets.is_empty():
		hover_targets.append(Vector2(200, 120))
	game.perf_metrics.reset()
	var prev_pos: Vector2 = hover_targets[0]
	for i in 90:
		var target := hover_targets[i % hover_targets.size()] + Vector2(float(i % 7) - 3.0, float((i * 3) % 5) - 2.0)
		root.warp_mouse(target)
		root.push_input(_make_motion(target, target - prev_pos))
		prev_pos = target
		await process_frame
	report["scenarios"]["ui_button_hover"] = game.perf_metrics.summary()

	# 3. Board Hover Sweep (Movement phase)
	var board_rect: Rect2 = game._camera_board_area()
	if board_rect.size.x < 40.0 or board_rect.size.y < 40.0:
		board_rect = Rect2(Vector2(420, 120), Vector2(400, 400))
	game.perf_metrics.reset()
	for i in 90:
		var t := float(i) / 89.0
		var pos := Vector2(
			lerpf(board_rect.position.x + 24.0, board_rect.end.x - 24.0, 0.5 + 0.45 * sin(t * TAU * 2.0)),
			lerpf(board_rect.position.y + 24.0, board_rect.end.y - 24.0, 0.5 + 0.45 * cos(t * TAU * 1.5))
		)
		root.warp_mouse(pos)
		root.push_input(_make_motion(pos, pos - prev_pos))
		prev_pos = pos
		await process_frame
	report["scenarios"]["board_hover_movement"] = game.perf_metrics.summary()

	# 4. Rapid Unit Selection Clicks
	game.perf_metrics.reset()
	var click_count := mini(20, model_ids.size())
	for i in maxi(1, click_count):
		var mid := model_ids[i % model_ids.size()]
		var world_pos: Vector3 = game.pieces[mid].global_position if game.pieces.has(mid) else Vector3.ZERO
		if not game.camera.is_position_behind(world_pos):
			var screen_pos: Vector2 = game.camera.unproject_position(world_pos)
			root.push_input(_make_click(screen_pos, MOUSE_BUTTON_LEFT))
		else:
			game._choose_roster_model(mid)
		await process_frame
	report["scenarios"]["rapid_selection_clicks"] = game.perf_metrics.summary()

	# 5. WASD Pan + QE Orbit Camera Stress
	game.reduced_motion_enabled = false
	if game.board_feedback_toggle != null:
		game.board_feedback_toggle.button_pressed = true
	var start_pivot: Vector3 = game.pivot.position
	var start_angle: float = game.angle
	game.perf_metrics.reset()
	Input.parse_input_event(_make_key(KEY_W, true))
	Input.parse_input_event(_make_key(KEY_D, true))
	Input.parse_input_event(_make_key(KEY_E, true))
	for _i in 60:
		await process_frame
	Input.parse_input_event(_make_key(KEY_W, false))
	Input.parse_input_event(_make_key(KEY_D, false))
	Input.parse_input_event(_make_key(KEY_E, false))
	for _i in 15:
		await process_frame
	var cam_summary: Dictionary = game.perf_metrics.summary()
	cam_summary["pan_distance"] = game.pivot.position.distance_to(start_pivot)
	cam_summary["orbit_radians"] = absf(angle_difference(start_angle, game.angle))
	report["scenarios"]["camera_wasd_qe"] = cam_summary

	if _out_path.is_empty():
		_out_path = "user://perf/benchmark-%s.json" % _label
	var abs_out := ProjectSettings.globalize_path(_out_path) if _out_path.begins_with("user://") or _out_path.begins_with("res://") else _out_path
	DirAccess.make_dir_recursive_absolute(abs_out.get_base_dir())
	var f := FileAccess.open(abs_out, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(report, "\t"))
		f.close()
	print("PERF_BENCHMARK_JSON=" + abs_out)
	for name: String in ["match_start", "ui_button_hover", "board_hover_movement", "rapid_selection_clicks", "camera_wasd_qe"]:
		var sc: Dictionary = report["scenarios"][name]
		var ft: Dictionary = sc.get("frame_time", {})
		var pt: Dictionary = sc.get("process_time", {})
		var il: Dictionary = sc.get("input_latency", {})
		var mon: Dictionary = sc.get("monitors", {})
		print("[%s] frame avg=%.2f p95=%.2f max=%.2f ms | _proc avg=%.2f p95=%.2f | input p95=%.2f | draws=%d prims=%d nodes=%d" % [
			name,
			float(ft.get("avg_ms", 0.0)), float(ft.get("p95_ms", 0.0)), float(ft.get("max_ms", 0.0)),
			float(pt.get("avg_ms", 0.0)), float(pt.get("p95_ms", 0.0)),
			float(il.get("p95_ms", 0.0)),
			int(mon.get("draw_calls", 0)), int(mon.get("primitives", 0)), int(mon.get("node_count", 0))
		])
	print("[camera_delta] pan_distance=%.2f orbit_radians=%.3f" % [float(cam_summary["pan_distance"]), float(cam_summary["orbit_radians"])])
	game.queue_free()
	await process_frame
	quit(0)
