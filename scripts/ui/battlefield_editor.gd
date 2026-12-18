extends Node3D
## Standalone 3D Battlefield Editor workspace.
## Uses the shared TerrainRenderer and authoritative BattlefieldValidator so editor previews
## match live gameplay geometry 1:1 without coupling to main.gd's match state.

signal close_requested
signal maps_changed

const TableCameraMotion = preload("res://scripts/ui/table_camera_motion.gd")
const BaseGeometry = preload("res://scripts/edition_11/base_geometry.gd")
const BoardPrimitives = preload("res://scripts/ui/board_primitives.gd")
const BoardSurfaceBuilder = preload("res://scripts/ui/board_surface_builder.gd")
const TerrainRenderer = preload("res://scripts/ui/terrain_renderer.gd")
const EditorPanel = preload("res://scripts/ui/battlefield_editor_panel.gd")
const Catalog = preload("res://scripts/edition_11/map_object_catalog.gd")
const BattlefieldMap = preload("res://scripts/edition_11/battlefield_map.gd")
const BattlefieldValidator = preload("res://scripts/edition_11/battlefield_validator.gd")
const BattlefieldLibrary = preload("res://scripts/battlefield_library.gd")
const ChapterApproved = preload("res://scripts/edition_11/chapter_approved.gd")
const TabletopLighting = preload("res://scripts/ui/tabletop_lighting.gd")

const MAX_UNDO := 50
const EDITOR_LAYER := 4

var motion_enabled := true
var library_directory := BattlefieldLibrary.DEFAULT_DIR

var map_data: Dictionary = {}
var validation: Dictionary = {}
var selected_uid := ""
var placing_catalog_id := ""
var placing_rotation := 0.0
var snap_step := 0.5
var show_geometry_overlay := false
var show_decorations := true
var grid_opacity := -1.0

var _undo_stack: Array[Dictionary] = []
var _redo_stack: Array[Dictionary] = []
var _dragging := false
var _drag_start_map: Dictionary = {}
var _drag_changed := false
var _hover_world := Vector2.ZERO
var _hover_valid := false
var _uid_counter := 1

var angle := 0.0
var zoom := 48.0
var pitch := atan(0.95)
var zoom_goal := 48.0
var pivot_goal := Vector3.ZERO
var zoom_anchor: Variant = null
var camera_target := Vector3.ZERO
var orbiting := false

var camera: Camera3D
var board_root: Node3D
var _lighting_rig: Dictionary = {}
var terrain_root: Node3D
var ghost_root: Node3D
var panel: EditorPanel
var _active_dialog: FileDialog

func _ready() -> void:
	_build_environment()
	panel = EditorPanel.new()
	add_child(panel)
	panel.build(self)
	if map_data.is_empty():
		map_data = BattlefieldMap.from_builtin_preset("ca-2026-27-take-and-hold-mirror-a-v2", "Custom Take and Hold A")
	_sync_uid_counter()
	_refresh_saved_maps()
	_revalidate_and_render("Ready. Place, drag, or inspect terrain pieces.")
	_update_camera(true)

func _build_environment() -> void:
	_lighting_rig = TabletopLighting.configure_board_environment(self, EDITOR_LAYER, Color("141c22"), 120.0, true)

	board_root = Node3D.new()
	board_root.name = "EditorBoardRoot"
	add_child(board_root)

	terrain_root = Node3D.new()
	terrain_root.name = "EditorTerrainRoot"
	add_child(terrain_root)

	ghost_root = Node3D.new()
	ghost_root.name = "EditorGhostRoot"
	add_child(ghost_root)

	camera = Camera3D.new()
	camera.cull_mask = EDITOR_LAYER
	camera.current = true
	add_child(camera)

func _process(delta: float) -> void:
	var pan := Vector2.ZERO
	if not _text_input_focused():
		if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP): pan.y -= 1.0
		if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN): pan.y += 1.0
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): pan.x -= 1.0
		if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): pan.x += 1.0
	if pan != Vector2.ZERO:
		var forward := Vector3(-sin(angle), 0.0, -cos(angle))
		var right := Vector3(cos(angle), 0.0, -sin(angle))
		var step := (right * pan.x - forward * pan.y).normalized() * delta * maxf(18.0, zoom * 0.72)
		pivot_goal += step
		var half := _board_size() * 0.5 + Vector2(6.0, 6.0)
		pivot_goal.x = clampf(pivot_goal.x, -half.x, half.x)
		pivot_goal.z = clampf(pivot_goal.z, -half.y, half.y)
	_update_camera(false, delta)

func _update_camera(immediate: bool = false, delta: float = 0.016) -> void:
	if camera == null: return
	if immediate or not motion_enabled:
		zoom = zoom_goal
		camera_target = pivot_goal
	else:
		zoom = lerpf(zoom, zoom_goal, TableCameraMotion.zoom_weight(delta, true))
		camera_target = camera_target.lerp(pivot_goal, TableCameraMotion.pan_weight(delta, true))
	var offset := TableCameraMotion.offset(angle, pitch, zoom)
	camera.position = camera_target + offset
	camera.look_at(camera_target, Vector3.UP)

func _text_input_focused() -> bool:
	var focus := get_viewport().gui_get_focus_owner() if get_viewport() != null else null
	return focus is LineEdit or focus is TextEdit

func handle_input(event: InputEvent) -> void:
	if _active_dialog != null and is_instance_valid(_active_dialog):
		return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			zoom_goal = clampf(zoom_goal - 3.0, 14.0, 95.0)
			return
		if mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			zoom_goal = clampf(zoom_goal + 3.0, 14.0, 95.0)
			return
		if mb.button_index == MOUSE_BUTTON_MIDDLE:
			orbiting = mb.pressed
			return
		if mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed:
			if not placing_catalog_id.is_empty():
				cancel_placement()
			return
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				var hit: Variant = _raycast_board(mb.position)
				if hit is Vector2:
					var pt := _snap_vec(hit)
					if not placing_catalog_id.is_empty():
						place_object_at(placing_catalog_id, pt, placing_rotation)
					else:
						var hit_uid := _pick_object_at(hit)
						if not hit_uid.is_empty():
							select_object(hit_uid)
							_dragging = true
							_drag_changed = false
							_drag_start_map = map_data.duplicate(true)
						else:
							select_object("")
			else:
				if _dragging:
					_dragging = false
					if _drag_changed:
						_push_undo(_drag_start_map)
						_drag_changed = false
	elif event is InputEventMouseMotion:
		var mm: InputEventMouseMotion = event
		if orbiting:
			angle -= mm.relative.x * 0.006
			pitch = clampf(pitch + mm.relative.y * 0.005, 0.35, 1.38)
			return
		var hit: Variant = _raycast_board(mm.position)
		if hit is Vector2:
			_hover_world = _snap_vec(hit)
			_hover_valid = true
			if _dragging and not selected_uid.is_empty():
				_move_selected_live(_hover_world)
			elif not placing_catalog_id.is_empty():
				_render_ghost()
		else:
			_hover_valid = false
			_clear_ghost()
	elif event is InputEventKey:
		var kev: InputEventKey = event
		if kev.pressed and not kev.echo and not _text_input_focused():
			if kev.ctrl_pressed and kev.keycode == KEY_Z:
				if kev.shift_pressed: redo()
				else: undo()
			elif kev.ctrl_pressed and kev.keycode == KEY_Y:
				redo()
			elif kev.keycode == KEY_Q:
				rotate_active(-90.0 if kev.shift_pressed else -15.0)
			elif kev.keycode == KEY_E or kev.keycode == KEY_R:
				rotate_active(90.0 if kev.shift_pressed else 15.0)
			elif kev.keycode == KEY_DELETE or kev.keycode == KEY_BACKSPACE:
				delete_selected()

func _raycast_board(screen_pos: Vector2) -> Variant:
	if camera == null: return null
	var hit: Variant = TableCameraMotion.ground_anchor(camera, screen_pos, 0.0)
	if not hit is Vector3: return null
	var v: Vector3 = hit
	var half := _board_size() * 0.5
	if absf(v.x) > half.x + 2.0 or absf(v.z) > half.y + 2.0:
		return null
	return Vector2(v.x, v.z)

func _snap_vec(pt: Vector2) -> Vector2:
	return Vector2(snappedf(pt.x, snap_step), snappedf(pt.y, snap_step))

func _board_size() -> Vector2:
	var arr: Array = map_data.get("board_size", [60.0, 44.0])
	return Vector2(float(arr[0]), float(arr[1]))

func _pick_object_at(point: Vector2) -> String:
	var compiled: Dictionary = validation.get("compiled", {})
	var areas: Array = compiled.get("areas", [])
	# Search in reverse draw order so top-most/newest overlaps win.
	for i in range(areas.size() - 1, -1, -1):
		var area: Dictionary = areas[i]
		if area.has("polygon"):
			if BaseGeometry.point_in_convex_polygon(point, area.polygon, 0.0):
				return str(area.get("uid", ""))
		elif area.bounds.has_point(point):
			return str(area.get("uid", ""))
	return ""

func _sync_uid_counter() -> void:
	var max_num := 0
	for obj: Dictionary in map_data.get("objects", []):
		var uid := str(obj.get("uid", ""))
		if uid.begins_with("obj-"):
			var tail := uid.substr(4)
			if tail.is_valid_int():
				max_num = maxi(max_num, tail.to_int())
	_uid_counter = max_num + 1

func _next_uid() -> String:
	var uid := "obj-%03d" % _uid_counter
	_uid_counter += 1
	return uid

func _push_undo(snapshot: Dictionary) -> void:
	_undo_stack.append(snapshot.duplicate(true))
	if _undo_stack.size() > MAX_UNDO:
		_undo_stack.remove_at(0)
	_redo_stack.clear()

func undo() -> void:
	if _undo_stack.is_empty(): return
	_redo_stack.append(map_data.duplicate(true))
	map_data = _undo_stack.pop_back()
	if _find_object_index(selected_uid) < 0:
		selected_uid = ""
	_revalidate_and_render("Undid last change.")

func redo() -> void:
	if _redo_stack.is_empty(): return
	_undo_stack.append(map_data.duplicate(true))
	map_data = _redo_stack.pop_back()
	if _find_object_index(selected_uid) < 0:
		selected_uid = ""
	_revalidate_and_render("Redid change.")

func begin_place_object(catalog_id: String) -> void:
	if not Catalog.has_entry(catalog_id): return
	placing_catalog_id = catalog_id
	_render_ghost()
	_sync_panel("Click on the board to place '%s'." % str(Catalog.entry(catalog_id).name))

func cancel_placement() -> void:
	placing_catalog_id = ""
	_clear_ghost()
	_sync_panel("Placement cancelled.")

func place_object_at(catalog_id: String, pos: Vector2, rot: float = 0.0) -> String:
	if not Catalog.has_entry(catalog_id): return ""
	if map_data.get("objects", []).size() >= BattlefieldMap.MAX_OBJECTS:
		_sync_panel("Object limit (%d) reached." % BattlefieldMap.MAX_OBJECTS)
		return ""
	_push_undo(map_data)
	var spec := Catalog.entry(catalog_id)
	var snapped := _snap_vec(pos)
	var normalized_rot := Catalog.normalize_rotation(rot)
	var uid := _next_uid()
	var objects: Array = map_data.objects
	var active_theme := str(map_data.get("board_theme", "ferrocrete_ruins"))
	var default_style := "imperial_stone"
	match active_theme:
		"tactical_slate": default_style = "forged_iron"
		"ash_wastes": default_style = "ashen_ruin"
		"desert_outpost": default_style = "desert_sandstone"
		"tomb_world": default_style = "tomb_world"
	objects.append({
		"uid": uid,
		"catalog_id": catalog_id,
		"position": [snapped.x, snapped.y],
		"rotation_deg": normalized_rot,
		"label": str(spec.get("name", catalog_id)),
		"visual_style": default_style,
	})
	var sym := str(map_data.get("symmetry_mode", "none"))
	if sym != "none" and snapped.length() > 0.15 and objects.size() < BattlefieldMap.MAX_OBJECTS:
		var partner := BattlefieldMap.symmetry_partner(snapped, normalized_rot, sym)
		if not partner.is_empty():
			var partner_pos: Vector2 = partner.position
			objects.append({
				"uid": _next_uid(),
				"catalog_id": catalog_id,
				"position": [partner_pos.x, partner_pos.y],
				"rotation_deg": float(partner.rotation_deg),
				"label": "%s (Mirror)" % str(spec.get("name", catalog_id)),
				"visual_style": default_style,
			})
	selected_uid = uid
	_revalidate_and_render("Placed %s." % str(spec.get("name", catalog_id)))
	return uid

func select_object(uid: String) -> void:
	selected_uid = uid
	_revalidate_and_render()

func _find_object_index(uid: String) -> int:
	if uid.is_empty(): return -1
	var objects: Array = map_data.get("objects", [])
	for i in range(objects.size()):
		if str(objects[i].get("uid", "")) == uid:
			return i
	return -1

func _selected_object() -> Dictionary:
	var idx := _find_object_index(selected_uid)
	return map_data.objects[idx] if idx >= 0 else {}

func _move_selected_live(pos: Vector2) -> void:
	var idx := _find_object_index(selected_uid)
	if idx < 0: return
	var cur: Array = map_data.objects[idx].position
	if absf(float(cur[0]) - pos.x) < 0.01 and absf(float(cur[1]) - pos.y) < 0.01:
		return
	map_data.objects[idx].position = [pos.x, pos.y]
	_drag_changed = true
	_revalidate_and_render()

func update_selected_position(pos: Vector2) -> void:
	var idx := _find_object_index(selected_uid)
	if idx < 0: return
	_push_undo(map_data)
	map_data.objects[idx].position = [snappedf(pos.x, 0.05), snappedf(pos.y, 0.05)]
	_revalidate_and_render()

func rotate_active(delta_deg: float) -> void:
	if not placing_catalog_id.is_empty():
		placing_rotation = Catalog.normalize_rotation(placing_rotation + delta_deg)
		_render_ghost()
		_sync_panel("Placement rotation: %s°." % str(placing_rotation))
		return
	var idx := _find_object_index(selected_uid)
	if idx < 0: return
	_push_undo(map_data)
	var next_rot := Catalog.normalize_rotation(float(map_data.objects[idx].rotation_deg) + delta_deg)
	map_data.objects[idx].rotation_deg = next_rot
	_revalidate_and_render("Rotated to %s°." % str(next_rot))

func set_selected_rotation(rot_deg: float) -> void:
	var idx := _find_object_index(selected_uid)
	if idx < 0: return
	_push_undo(map_data)
	map_data.objects[idx].rotation_deg = Catalog.normalize_rotation(rot_deg)
	_revalidate_and_render()

func update_selected_label(new_label: String) -> void:
	var idx := _find_object_index(selected_uid)
	if idx < 0: return
	var clean := new_label.strip_edges().left(64)
	if clean.is_empty() or clean == str(map_data.objects[idx].get("label", "")): return
	_push_undo(map_data)
	map_data.objects[idx].label = clean
	_revalidate_and_render()

func update_selected_visual_style(style: String) -> void:
	var idx := _find_object_index(selected_uid)
	if idx < 0 or style == str(map_data.objects[idx].get("visual_style", "")): return
	_push_undo(map_data)
	map_data.objects[idx].visual_style = style
	_revalidate_and_render("Updated cosmetic style (rules hash unchanged).")

func apply_visual_style_to_all(style: String) -> void:
	if style not in BattlefieldMap.VALID_VISUAL_STYLES:
		return
	var objects: Array = map_data.get("objects", [])
	if objects.is_empty():
		return
	_push_undo(map_data)
	for obj_var: Variant in objects:
		if obj_var is Dictionary:
			var obj_dict: Dictionary = obj_var
			obj_dict["visual_style"] = style
	_revalidate_and_render("Applied '%s' style to all objects (rules hash unchanged)." % style.replace("_", " ").capitalize())

func set_board_theme(theme_id: String) -> void:
	if theme_id not in BattlefieldMap.VALID_BOARD_THEMES:
		return
	if theme_id == str(map_data.get("board_theme", "ferrocrete_ruins")):
		return
	_push_undo(map_data)
	map_data["board_theme"] = theme_id
	_revalidate_and_render("Updated battle mat theme (rules hash unchanged).")

func grid_opacity_mode_label() -> String:
	if grid_opacity < 0.0:
		return "Std"
	if grid_opacity <= 0.001:
		return "Off"
	return "Subtle"

func cycle_grid_opacity() -> void:
	if grid_opacity < 0.0:
		grid_opacity = 0.08
	elif grid_opacity > 0.001:
		grid_opacity = 0.0
	else:
		grid_opacity = -1.0
	_render_board_and_terrain()
	_sync_panel("Grid: %s." % ("Standard" if grid_opacity < 0.0 else ("Off" if grid_opacity <= 0.001 else "Subtle")))

## Configurable multi-storey platform height (3"/6"/9" in the inspector).
## The override is part of the canonical rules geometry, so BattlefieldMap
## recompiles it into the rules_hash and the validator rechecks clearance.
func update_selected_surface_elevation(surface_index: int, elevation: float) -> void:
	var idx := _find_object_index(selected_uid)
	if idx < 0 or surface_index < 0 or not is_finite(elevation) or elevation < 1.0 or elevation > 12.0: return
	var spec := Catalog.entry(str(map_data.objects[idx].get("catalog_id", "")))
	var surf_defs: Array = spec.get("gameplay", {}).get("surfaces", [])
	if surface_index >= surf_defs.size(): return
	var existing: Variant = map_data.objects[idx].get("surface_elevations", [])
	var heights: Array = []
	for s_idx in range(surf_defs.size()):
		var default_value := float(surf_defs[s_idx].get("elevation", 3.0))
		if existing is Array and s_idx < (existing as Array).size() and ((existing as Array)[s_idx] is int or (existing as Array)[s_idx] is float):
			default_value = float((existing as Array)[s_idx])
		heights.append(default_value)
	if absf(float(heights[surface_index]) - elevation) <= 0.001: return
	_push_undo(map_data)
	heights[surface_index] = snappedf(elevation, 0.001)
	map_data.objects[idx]["surface_elevations"] = heights
	_revalidate_and_render("Updated platform height to %.1f\" (rules geometry)." % elevation)

func duplicate_selected() -> void:
	var obj := _selected_object()
	if obj.is_empty(): return
	var pos := Vector2(float(obj.position[0]), float(obj.position[1])) + Vector2(2.0, 2.0)
	var new_uid := place_object_at(str(obj.catalog_id), pos, float(obj.rotation_deg))
	var new_idx := _find_object_index(new_uid)
	if new_idx >= 0 and obj.get("surface_elevations", null) is Array:
		map_data.objects[new_idx]["surface_elevations"] = (obj.surface_elevations as Array).duplicate()
		_revalidate_and_render()

func delete_selected() -> void:
	var idx := _find_object_index(selected_uid)
	if idx < 0: return
	_push_undo(map_data)
	map_data.objects.remove_at(idx)
	selected_uid = ""
	_revalidate_and_render("Removed selected object.")

func set_map_name(new_name: String) -> void:
	var clean := new_name.strip_edges().left(64)
	if clean.is_empty() or clean == str(map_data.get("name", "")): return
	_push_undo(map_data)
	map_data.name = clean
	map_data.id = BattlefieldMap.slugify(clean)
	_revalidate_and_render()

func set_deployment_map(dep_id: String) -> void:
	if dep_id == str(map_data.get("deployment_map_id", "")): return
	_push_undo(map_data)
	var spec := BattlefieldMap.deployment_spec(dep_id)
	var sz: Vector2 = spec.board_size
	map_data.deployment_map_id = dep_id
	map_data.board_size = [sz.x, sz.y]
	_revalidate_and_render("Switched board to %s." % str(spec.name))

func set_symmetry_mode(mode_id: String) -> void:
	if mode_id == str(map_data.get("symmetry_mode", "")): return
	_push_undo(map_data)
	map_data.symmetry_mode = mode_id
	_revalidate_and_render("Symmetry: %s." % mode_id)

func set_snap_step(step: float) -> void:
	snap_step = maxf(0.25, step)

func set_geometry_overlay(active: bool) -> void:
	show_geometry_overlay = active
	_render_board_and_terrain()

func set_show_decorations(active: bool) -> void:
	show_decorations = active
	_render_board_and_terrain()

func create_blank_map() -> void:
	_push_undo(map_data)
	map_data = BattlefieldMap.new_blank("Untitled Battlefield", str(map_data.get("deployment_map_id", "hammer-and-anvil")))
	selected_uid = ""
	placing_catalog_id = ""
	_sync_uid_counter()
	_revalidate_and_render("Started a new blank battlefield.")

func clone_builtin_preset(preset_id: String) -> void:
	_push_undo(map_data)
	map_data = BattlefieldMap.from_builtin_preset(preset_id)
	selected_uid = ""
	placing_catalog_id = ""
	_sync_uid_counter()
	_revalidate_and_render("Cloned built-in preset into editable custom map.")

func save_current_map() -> Dictionary:
	var result := BattlefieldLibrary.save_map(map_data, library_directory)
	if not str(result.get("error", "")).is_empty():
		_sync_panel("Save failed: " + str(result.error))
		return result
	map_data = result.map
	_refresh_saved_maps()
	maps_changed.emit()
	var msg := "Saved '%s' (%s)." % [str(map_data.name), "playable" if bool(result.validation.valid) else "fix errors before play"]
	_revalidate_and_render(msg)
	return result

func load_saved_map(path_or_slug: String) -> Dictionary:
	var result := BattlefieldLibrary.load_map(path_or_slug, library_directory)
	if not str(result.get("error", "")).is_empty():
		_sync_panel("Load failed: " + str(result.error))
		return result
	_push_undo(map_data)
	map_data = result.map
	selected_uid = ""
	placing_catalog_id = ""
	_sync_uid_counter()
	_revalidate_and_render("Loaded '%s'." % str(map_data.name))
	return result

func delete_saved_map(slug: String) -> Dictionary:
	var result := BattlefieldLibrary.delete_map(slug, library_directory)
	if not str(result.get("error", "")).is_empty():
		_sync_panel(str(result.error))
		return result
	_refresh_saved_maps()
	maps_changed.emit()
	_sync_panel("Deleted saved map '%s'." % slug)
	return result

func prompt_export_otmap() -> void:
	if not bool(validation.get("valid", false)):
		_sync_panel("Fix all validation errors before exporting a playable .otmap.")
		return
	_open_file_dialog(FileDialog.FILE_MODE_SAVE_FILE, "Export .otmap", func(path: String):
		var out_path := path if path.ends_with(".otmap") else path + ".otmap"
		var res := BattlefieldLibrary.export_otmap(map_data, out_path)
		_sync_panel("Exported .otmap to %s." % out_path if str(res.get("error", "")).is_empty() else str(res.error))
	)

func prompt_import_otmap() -> void:
	_open_file_dialog(FileDialog.FILE_MODE_OPEN_FILE, "Import .otmap", func(path: String):
		var res := BattlefieldLibrary.import_otmap(path, library_directory)
		if not str(res.get("error", "")).is_empty():
			_sync_panel("Import failed: " + str(res.error))
			return
		_push_undo(map_data)
		map_data = res.map
		selected_uid = ""
		_sync_uid_counter()
		_refresh_saved_maps()
		maps_changed.emit()
		_revalidate_and_render("Imported '%s'." % str(map_data.name))
	)

func _open_file_dialog(mode: FileDialog.FileMode, title_text: String, on_selected: Callable) -> void:
	if _active_dialog != null and is_instance_valid(_active_dialog):
		_active_dialog.queue_free()
	var dialog := FileDialog.new()
	_active_dialog = dialog
	dialog.title = title_text
	dialog.access = FileDialog.ACCESS_FILESYSTEM
	dialog.file_mode = mode
	dialog.filters = PackedStringArray(["*.otmap ; Open Tabletop Battlefield Map"])
	dialog.current_file = str(map_data.get("id", "battlefield")) + ".otmap"
	dialog.file_selected.connect(func(path: String):
		dialog.queue_free()
		_active_dialog = null
		on_selected.call(path)
	)
	dialog.canceled.connect(func():
		dialog.queue_free()
		_active_dialog = null
	)
	add_child(dialog)
	dialog.popup_centered_ratio(0.6)

func focus_issue(issue: Dictionary) -> void:
	var uids: Array = issue.get("uids", [])
	if uids.is_empty(): return
	var target_uid := str(uids[0])
	var idx := _find_object_index(target_uid)
	if idx < 0: return
	selected_uid = target_uid
	var pos: Array = map_data.objects[idx].position
	pivot_goal = Vector3(float(pos[0]), 0.0, float(pos[1]))
	_revalidate_and_render(str(issue.get("message", "")))

func request_close() -> void:
	close_requested.emit()

func _refresh_saved_maps() -> void:
	if panel != null:
		panel.sync_saved_maps(BattlefieldLibrary.list_maps(library_directory))

func _revalidate_and_render(status_text: String = "") -> void:
	validation = BattlefieldValidator.validate(map_data)
	_render_board_and_terrain()
	_render_ghost()
	_sync_panel(status_text)

func _sync_panel(status_text: String = "") -> void:
	if panel != null:
		panel.sync_state(map_data, validation, _selected_object(), placing_catalog_id, not _undo_stack.is_empty(), not _redo_stack.is_empty(), status_text)

func _render_board_and_terrain() -> void:
	var board_theme := str(map_data.get("board_theme", "ferrocrete_ruins"))
	if board_root != null:
		BoardSurfaceBuilder.build(board_root, _board_size(), board_theme, grid_opacity, EDITOR_LAYER)
	TabletopLighting.apply_board_theme_lighting(_lighting_rig, board_theme)

	var dep_id := str(map_data.get("deployment_map_id", "hammer-and-anvil"))
	var dep_spec := BattlefieldMap.deployment_spec(dep_id)
	var zones := {1: dep_spec.attacker_zone, 2: dep_spec.defender_zone}
	var compiled: Dictionary = validation.get("compiled", {})
	var areas: Array = compiled.get("areas", [])
	var objective_points: Array = []
	if ChapterApproved.DEPLOYMENT_MAPS.has(dep_id):
		var ca_spec: Dictionary = ChapterApproved.DEPLOYMENT_MAPS[dep_id]
		for item: Dictionary in ca_spec.get("fixed_objectives", []):
			objective_points.append({"name": str(item.get("name", "Objective")), "point": item.point, "role": str(item.get("role", ""))})
		var central_points: Array = ca_spec.get("central_single", [])
		for index in range(central_points.size()):
			objective_points.append({"name": "Central %d" % (0 if central_points.size() == 1 else index * 12), "point": central_points[index], "role": "central"})
	var objectives: Array = []
	if not objective_points.is_empty():
		var binding := ChapterApproved.resolve_terrain_objectives(objective_points, areas)
		objectives = binding.get("objectives", [])
	var surfaces: Array = []
	for a_idx in range(areas.size()):
		var area: Dictionary = areas[a_idx]
		for s: Dictionary in area.get("surfaces", []):
			surfaces.append(s)

	var error_uids: Array = []
	for err: Dictionary in validation.get("errors", []):
		for uid: String in err.get("uids", []):
			if uid not in error_uids:
				error_uids.append(uid)

	TerrainRenderer.sync(terrain_root, {
		"areas": areas,
		"area_styles": compiled.get("area_styles", {}),
		"surfaces": surfaces,
		"objectives": objectives,
		"deployment_zones": zones,
		"show_deployment_zones": true,
		"label_deployment_zones": true,
		"territory_line": dep_spec.get("territory_line", {}),
		"board_size": _board_size(),
		"visual_props": compiled.get("visual_props", []),
		"show_decorations": show_decorations,
		"show_geometry_overlay": show_geometry_overlay,
		"highlighted_uids": [selected_uid] if not selected_uid.is_empty() else [],
		"error_uids": error_uids,
		"render_layer": EDITOR_LAYER,
	})

func _build_grid(_parent: Node3D, _size: Vector2) -> void:
	# Grid lines are rendered procedurally by battle_mat.gdshader in BoardSurfaceBuilder.
	pass

func _clear_ghost() -> void:
	if ghost_root == null: return
	for child in ghost_root.get_children():
		ghost_root.remove_child(child)
		child.queue_free()

func _render_ghost() -> void:
	_clear_ghost()
	if placing_catalog_id.is_empty() or not _hover_valid: return
	_render_ghost_instance(placing_catalog_id, _hover_world, placing_rotation, Color("57c6e0"))
	var sym := str(map_data.get("symmetry_mode", "none"))
	if sym != "none" and _hover_world.length() > 0.15:
		var partner := BattlefieldMap.symmetry_partner(_hover_world, placing_rotation, sym)
		if not partner.is_empty():
			_render_ghost_instance(placing_catalog_id, partner.position, float(partner.rotation_deg), Color("e68d5c"))

func _render_ghost_instance(catalog_id: String, pos: Vector2, rot: float, tint: Color) -> void:
	var compiled := Catalog.compile_placement({"uid": "ghost", "catalog_id": catalog_id, "position": [pos.x, pos.y], "rotation_deg": rot})
	if not str(compiled.get("error", "")).is_empty(): return
	var area: Dictionary = compiled.area
	var b: Rect2 = area.bounds
	var c := b.get_center()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(tint.r, tint.g, tint.b, 0.42)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 0.8
	if area.has("polygon"):
		var pad := TerrainRenderer.add_polygon_prism(ghost_root, area.polygon, 0.0, 0.06, tint)
		if pad != null:
			pad.material_override = mat
			pad.layers = EDITOR_LAYER
	else:
		var pad := MeshInstance3D.new()
		var pad_box := BoxMesh.new()
		pad_box.size = Vector3(b.size.x, 0.06, b.size.y)
		pad.mesh = pad_box
		pad.position = Vector3(c.x, 0.05, c.y)
		pad.material_override = mat
		pad.layers = EDITOR_LAYER
		ghost_root.add_child(pad)
	for f: Dictionary in area.get("features", []):
		var fb: Rect2 = f.get("bounds", Rect2())
		var fc := fb.get_center()
		var h := float(f.get("height", 1.0))
		var wall := MeshInstance3D.new()
		var wall_size := fb.size
		var local_size_variant: Variant = f.get("local_size", null)
		if local_size_variant is Vector2 and (local_size_variant as Vector2).x > 0.0 and (local_size_variant as Vector2).y > 0.0:
			wall_size = local_size_variant
		var wbox := BoxMesh.new()
		wbox.size = Vector3(wall_size.x, h, wall_size.y)
		wall.mesh = wbox
		wall.position = Vector3(fc.x, h * 0.5, fc.y)
		wall.rotation.y = -deg_to_rad(float(f.get("rotation_deg", 0.0)))
		wall.material_override = mat
		wall.layers = EDITOR_LAYER
		ghost_root.add_child(wall)
