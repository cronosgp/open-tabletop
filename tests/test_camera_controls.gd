extends SceneTree
## Verifies smooth WASD table panning, Q/E camera orbit, Shift+Q/E miniature facing,
## stale OptionButton focus handling, device=-1 InputMap bindings, and F3 PerfOverlay.

const PerfMetrics = preload("res://scripts/ui/perf_metrics.gd")
const ControlBindings = preload("res://scripts/ui/control_bindings.gd")

var _failed := false


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failed = true
		push_error("FAIL: " + message)


func _key_event(keycode: Key, pressed: bool, shift: bool = false) -> InputEventKey:
	var ev := InputEventKey.new()
	ev.device = 0
	ev.keycode = keycode
	ev.physical_keycode = keycode
	ev.pressed = pressed
	ev.shift_pressed = shift
	return ev


func _run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	for _i in 3:
		await process_frame

	# 1. InputMap actions & device = -1 normalization
	for action: String in game.REBINDABLE_ACTIONS:
		_check(InputMap.has_action(action), "InputMap must define action " + action)
		var events := InputMap.action_get_events(action)
		_check(not events.is_empty(), "Action must have at least one event: " + action)
		for ev in events:
			if ev is InputEventKey:
				_check((ev as InputEventKey).device == -1, "Key binding device must be -1 for " + action)

	# Start match on board
	if game.auto_models != null:
		game.auto_models.set_pressed_no_signal(false)
	game._start_prepared_match()
	game._dismiss_home(1, false)
	for _i in 3:
		await process_frame

	# 2. OptionButton focus with closed popup must NOT block WASD/QE, while LineEdit focus DOES
	var picker := OptionButton.new()
	picker.add_item("A")
	game.add_child(picker)
	await process_frame
	picker.grab_focus()
	_check(not game._keyboard_choice_has_focus(), "Closed OptionButton focus should not block WASD/QE camera keys")
	var line_edit := LineEdit.new()
	game.add_child(line_edit)
	line_edit.grab_focus()
	_check(game._keyboard_choice_has_focus(), "Focused LineEdit should block camera hotkeys")
	line_edit.release_focus()
	picker.queue_free()
	line_edit.queue_free()
	await process_frame

	# 3. WASD smooth table panning (even if board_feedback_toggle is off, reduced_motion controls camera smoothing)
	game.reduced_motion_enabled = false
	if game.board_feedback_toggle != null:
		game.board_feedback_toggle.button_pressed = false
	var start_pivot: Vector3 = game.pivot.position
	Input.parse_input_event(_key_event(KEY_W, true))
	Input.parse_input_event(_key_event(KEY_D, true))
	for _i in 20:
		game._process(0.016)
		await process_frame
	Input.parse_input_event(_key_event(KEY_W, false))
	Input.parse_input_event(_key_event(KEY_D, false))
	_check(game.pivot.position.distance_to(start_pivot) > 0.5, "WASD should pan camera smoothly across the table")
	_check(game.pan_velocity.length() > 0.01, "WASD smoothing should retain non-zero pan velocity briefly")

	# Drain pan velocity
	for _i in 30:
		game._process(0.05)

	# 4. Plain Q / E smooth camera orbit
	var start_angle: float = game.angle
	Input.parse_input_event(_key_event(KEY_E, true))
	for _i in 20:
		game._process(0.016)
		await process_frame
	Input.parse_input_event(_key_event(KEY_E, false))
	var orbited_right := absf(angle_difference(start_angle, game.angle))
	_check(orbited_right > 0.15, "Plain E should smoothly orbit camera around the table")
	for _i in 30:
		game._process(0.05)
	var mid_angle: float = game.angle
	Input.parse_input_event(_key_event(KEY_Q, true))
	for _i in 20:
		game._process(0.016)
		await process_frame
	Input.parse_input_event(_key_event(KEY_Q, false))
	_check(absf(angle_difference(mid_angle, game.angle)) > 0.15, "Plain Q should smoothly orbit camera in the opposite direction")
	for _i in 30:
		game._process(0.05)

	# 5. Shift+Q / Shift+E rotates non-circular preview facing WITHOUT spinning camera
	if game.tactical_overlay_content != null:
		game._close_tactical_overlay()
	var oval_model := -1
	for uid_var: Variant in game.state.units:
		var uid := int(uid_var)
		var u: Dictionary = game.state.units[uid]
		if not game.BaseGeometry.is_circular(u) and int(u.get("wounds", 0)) > 0:
			oval_model = uid
			break
	if oval_model == -1 and not game.state.units.is_empty():
		oval_model = int(game.state.units.keys()[0])
		game.state.units[oval_model]["base"] = {"shape": "oval", "dimensions": Vector2(4.7, 2.95), "pivot_inches": 2.0}
	if oval_model != -1:
		var u_ref: Dictionary = game.state.units[oval_model]
		u_ref["on_battlefield"] = true
		u_ref["facing"] = 0.0
		game.state["phase"] = "movement"
		game.state["active"] = int(u_ref["owner"])
		game.state["pending_move"] = {}
		game.state["pending_contact"] = {}
		if game.state.has("unit_abilities"):
			game.state.unit_abilities["setup_pending"] = {}
			game.state.unit_abilities["battle_pending"] = {}
		if game.state.has("awakened_dynasty"):
			game.state.awakened_dynasty["pending"] = []
		game.state.squads[int(u_ref["squad"])]["moved"] = false
		game.state["revision"] = int(game.state.get("revision", 0)) + 1
		game.selected = oval_model
		game._refresh()
		await process_frame
		game._claim_manual_camera_control()
		_check(game._can_rotate_preview_facing(), "Oval/hull model in movement should allow facing preview rotation")
		var pre_shift_angle: float = game.angle
		var pre_facing: float = game._current_preview_facing(oval_model)
		Input.parse_input_event(_key_event(KEY_SHIFT, true, true))
		root.push_input(_key_event(KEY_E, true, true))
		game._process(0.016)
		await process_frame
		root.push_input(_key_event(KEY_E, false, true))
		Input.parse_input_event(_key_event(KEY_SHIFT, false, false))
		_check(absf(angle_difference(pre_facing, game._current_preview_facing(oval_model))) > 0.1, "Shift+E should rotate miniature preview facing")
		_check(absf(angle_difference(pre_shift_angle, game.angle)) < 0.01, "Shift+E must not spin camera while rotating miniature facing")

	# 6. ControlBindings rebind & device=-1 preservation
	var bound: Dictionary = ControlBindings.read_from_input_map(game.REBINDABLE_ACTIONS, game.DEFAULT_CONTROL_BINDINGS)
	_check(int(bound.get(game.INPUT_CAMERA_ORBIT_LEFT, 0)) == KEY_Q, "ControlBindings should read KEY_Q for camera_orbit_left")
	bound[game.INPUT_CAMERA_ORBIT_RIGHT] = KEY_R
	ControlBindings.apply(bound, game.REBINDABLE_ACTIONS, game.DEFAULT_CONTROL_BINDINGS)
	var restored_ev := InputMap.action_get_events(game.INPUT_CAMERA_ORBIT_RIGHT)[0] as InputEventKey
	_check(restored_ev != null and restored_ev.keycode == KEY_R and restored_ev.device == -1, "ControlBindings.apply must preserve device = -1")
	bound[game.INPUT_CAMERA_ORBIT_RIGHT] = KEY_E
	ControlBindings.apply(bound, game.REBINDABLE_ACTIONS, game.DEFAULT_CONTROL_BINDINGS)

	# 7. F3 PerfOverlay toggle & PerfMetrics summary
	_check(game.perf_overlay != null and not game.perf_overlay.visible, "PerfOverlay should start hidden")
	root.push_input(_key_event(KEY_F3, true))
	await process_frame
	root.push_input(_key_event(KEY_F3, false))
	_check(game.perf_overlay.visible, "F3 should toggle PerfOverlay visible and enable PerfMetrics")
	_check(game.perf_metrics.enabled, "F3 should enable PerfMetrics")
	for _i in 3:
		game._process(0.016)
		await process_frame
	var summary: Dictionary = game.perf_metrics.summary()
	_check(summary.has("process_time") and summary.has("monitors"), "PerfMetrics summary should populate process_time and monitors")
	root.push_input(_key_event(KEY_F3, true))
	await process_frame
	root.push_input(_key_event(KEY_F3, false))

	game.queue_free()
	await process_frame
	if _failed:
		quit(1)
	else:
		print("ALL CAMERA CONTROLS & PERF METRICS TESTS PASSED")
		quit(0)
