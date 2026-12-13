extends SceneTree
const Hud = preload("res://scripts/ui/combat_hud.gd")

var failures := 0
func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game._start_objectives(1, game.Combat.Terrain.DEFAULT_LAYOUT, true)
	game._dismiss_home(1)
	game.board_feedback_toggle.button_pressed = false
	game.state.phase = "movement"
	for id in game.state.units:
		if game.state.units[id].owner == 1: game.state.units[id].position = Vector2(18, 8 + (id % 100) * 1.2)
	game.selected = 100
	var before := var_to_str(game.state)
	game._refresh()
	for i in 8: await process_frame
	var subject: Dictionary = game._decision_camera_subject()
	check(not subject.get("models", []).is_empty(), "Movement has a camera subject")
	var area: Rect2 = game._camera_board_area().grow(-24)
	for point in game.DecisionCamera.points(game.state, subject.models):
		check(area.has_point(game.camera.unproject_position(point)), "Selected unit fits between panels")
	check(var_to_str(game.state) == before and game.selected == 100, "Framing preserves match and selection")
	var pose: Vector3 = game.pivot.position
	var transform: Transform3D = game.camera.transform
	var plan: Dictionary = game.DecisionCamera.plan(game.camera, game.pivot, game.state, subject.models, game._camera_board_area(), game.angle)
	check(not plan.is_empty() and game.pivot.position == pose and game.camera.transform == transform, "Projection probe restores the original camera")
	game._manual_camera_control()
	game.pivot.position += Vector3(3, 0, 2)
	pose = game.pivot.position
	game._refresh()
	for i in 4: await process_frame
	check(game.pivot.position == pose, "Repeated refresh preserves manual camera ownership")
	game.selected = 101
	game._refresh()
	for i in 4: await process_frame
	check(game.pivot.position == pose, "Selecting another model in the same unit does not reframe")
	game.auto_frame_toggle.button_pressed = false
	game.state.phase = "shooting"
	game._refresh()
	for i in 4: await process_frame
	check(game.pivot.position == pose, "Opt-out preserves camera across decisions")
	game._focus_selected_unit()
	check(game.pivot.position != pose, "Manual focus still works with automatic framing disabled")
	var camera_state := var_to_bytes(game.state)
	game.combat_hud._refresh_tools_menu()
	var tools_menu: PopupMenu = game.combat_hud.tools_button.get_popup()
	tools_menu.id_pressed.emit(Hud.Tool.OVERVIEW)
	var half: Vector2 = game.Rules.half_board(game.state)
	var overview_area: Rect2 = game._camera_board_area()
	for x: float in [-half.x, half.x]:
		for z: float in [-half.y, half.y]:
			check(overview_area.has_point(game.camera.unproject_position(Vector3(x, 0.0, z))), "The overview fits all four board corners")
	var overview_zoom: float = game.zoom
	tools_menu.id_pressed.emit(Hud.Tool.ACTIVE_ACTION)
	check(game.zoom < overview_zoom and var_to_bytes(game.state) == camera_state and game.selected == 101, "Active Action reframes the unit without changing state or selection")
	game.combat_hud._refresh_tools_menu()
	var side_ids := [Hud.Tool.PLAYER_1_SIDE, Hud.Tool.PLAYER_2_SIDE]
	for player: int in [1, 2]:
		var id: int = side_ids[player - 1]
		check(tools_menu.get_item_index(id) >= 0, "The player-side camera is listed in Tools")
		tools_menu.id_pressed.emit(id)
		check(is_equal_approx(game.angle, game._table_angle_for(player)), "The side preset frames the requested player")
	check(var_to_bytes(game.state) == camera_state, "Both player perspectives are accessible and read-only")
	var attacker: int = game.state.units[100].squad
	var defender: int = game.state.units[200].squad
	var attack: Dictionary = game.DecisionCamera.subject(game.state, 100, {"squad": attacker}, {"attack": true, "attack_target": defender})
	check(attack.models.has(100) and attack.models.has(200), "Attack framing includes attacking and defending units")
	var plan_no_target: Dictionary = game.DecisionCamera.subject(game.state, 100, {"squad": attacker, "entries": []}, {"attack": true})
	var plan_has_enemy := false
	for mid: int in plan_no_target.models:
		if int(game.state.units[mid].get("owner", 0)) == 2: plan_has_enemy = true
	check(plan_no_target.models.has(100) and plan_has_enemy, "Open attack plan without a target frames the shooter and nearest enemy")
	game.state.phase = "shooting"
	var ordinary: Dictionary = game.DecisionCamera.subject(game.state, 100, {}, {"ordinary": true})
	check(ordinary.models.has(100) and ordinary.models.has(200) and not bool(ordinary.get("overview", false)), "Ordinary shooting selection frames shooter and nearest enemy")
	game.state.squads[int(game.state.units[100].squad)].shot = true
	var acted_shoot: Dictionary = game.DecisionCamera.subject(game.state, 100, {}, {"ordinary": true})
	check(bool(acted_shoot.get("overview", false)), "Acted shooter pulls back to the acting army overview")
	game.state.squads[int(game.state.units[100].squad)].shot = false
	game.state.phase = "movement"
	var fallback: Dictionary = game.DecisionCamera.subject(game.state, 200, {}, {"ordinary": true})
	check(not str(fallback.get("key", "")).is_empty() and fallback.models.has(100), "No valid selection falls back to the acting army")
	var army_plan: Dictionary = game.DecisionCamera.plan(game.camera, game.pivot, game.state, fallback.models, game._camera_board_area(), game.angle)
	check(not army_plan.is_empty(), "Acting-army fallback subject fits the board area")
	check(bool(fallback.get("overview", false)), "Acting-army fallback requests overview framing")
	var overview_plan: Dictionary = game.DecisionCamera.plan(game.camera, game.pivot, game.state, fallback.models, game._camera_board_area(), game.angle, true)
	var zoom_cap: float = game.DecisionCamera.max_zoom(game.state)
	check(not overview_plan.is_empty() and float(overview_plan.get("zoom", 0.0)) >= float(army_plan.get("zoom", 0.0)) and float(overview_plan.get("zoom", 0.0)) <= zoom_cap + 0.001, "Overview framing fits within max_zoom and at least as wide as close framing")
	var tray_area := Rect2(16, 111, 871, 266)
	var tray_overview_plan: Dictionary = game.DecisionCamera.plan(game.camera, game.pivot, game.state, fallback.models, tray_area, game.angle, true)
	check(not tray_overview_plan.is_empty() and float(tray_overview_plan.get("zoom", 0.0)) <= zoom_cap + 0.001, "Tray-occluded overview framing stays within max_zoom instead of zooming into orbit")
	game.auto_frame_toggle.button_pressed = true
	game.last_camera_key = ""
	game.set_meta("_camera_phase_seen", "shooting")
	game._refresh_decision_camera()
	check(str(game.get_meta("_camera_phase_seen")) == "movement" and str(game.last_camera_key).begins_with("army:movement"), "Phase start frames the acting army overview")
	var unacted: Dictionary = game.DecisionCamera.subject(game.state, 101, {}, {"ordinary": true})
	check(bool(unacted.get("overview", false)), "Movement selection frames the acting army overview")
	game.state.squads[int(game.state.units[101].squad)].moved = true
	var acted: Dictionary = game.DecisionCamera.subject(game.state, 101, {}, {"ordinary": true})
	check(bool(acted.get("overview", false)), "Acted selected squad pulls back to the army overview")
	game.state.squads[int(game.state.units[101].squad)].moved = false
	game.auto_frame_toggle.button_pressed = true
	game.board_feedback_toggle.button_pressed = true
	game.last_camera_key = ""
	game._refresh_decision_camera()
	game._manual_camera_control()
	pose = game.pivot.position
	await create_timer(0.4).timeout
	check(game.pivot.position == pose, "Manual control cancels an animated focus")
	game.pivot.position = Vector3.ZERO
	game.zoom = 30.0
	game._update_camera()
	var anchor := Vector3(4.0, 0.0, 3.0)
	var anchor_screen: Vector2 = game.camera.unproject_position(anchor)
	game.wheel_zoom_target = 20.0
	game.wheel_zoom_anchor = anchor
	for sample in 8:
		game._advance_wheel_zoom(1.0 / 60.0)
		check(game.camera.unproject_position(anchor).distance_to(anchor_screen) < 0.1, "Wheel zoom keeps the board anchor at the cursor")
		var model_world: Vector3 = game.pieces[100].global_position
		check(game._pick_model_from_screen(game.camera.unproject_position(model_world)) == 100, "Picking uses the displayed camera during zoom")
	var frame_zooms: Array[float] = []
	for fps: int in [30, 60, 120]:
		game.zoom = 30.0
		game.pivot.position = Vector3.ZERO
		game.wheel_zoom_target = 20.0
		game.wheel_zoom_anchor = anchor
		for sample in fps / 10:
			game._advance_wheel_zoom(1.0 / float(fps))
		frame_zooms.append(game.zoom)
	check(is_equal_approx(frame_zooms[0], frame_zooms[1]) and is_equal_approx(frame_zooms[1], frame_zooms[2]), "Wheel easing is consistent at 30, 60 and 120 FPS")
	game.board_feedback_toggle.button_pressed = false
	game.wheel_zoom_target = 20.0
	game._advance_wheel_zoom(0.0)
	check(game.zoom == 20.0 and game.wheel_zoom_target == 0.0, "Reduced motion applies wheel zoom immediately")
	print("Decision camera checks: %d failures" % failures)
	quit(0 if failures == 0 else 1)
