extends SceneTree

const BattlefieldLibrary = preload("res://scripts/battlefield_library.gd")
const BattlefieldMap = preload("res://scripts/edition_11/battlefield_map.gd")

var failures := 0

func check(ok: bool, msg: String) -> void:
	if not ok:
		push_error("FAIL: " + msg)
		failures += 1

func _fits_in_viewport(ctrl: Control, vp: Vector2) -> bool:
	var r := ctrl.get_global_rect()
	return r.position.x >= -1.0 and r.position.y >= -1.0 and r.end.x <= vp.x + 1.0 and r.end.y <= vp.y + 1.0

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame

	# 1. Open Battlefield Editor from the MainMenu toolbar button.
	check(game.main_menu.battlefields_button != null, "MainMenu exposes Battlefields toolbar button")
	game.main_menu.battlefields_button.pressed.emit()
	await process_frame
	check(game.battlefield_editor != null and not game.main_menu.visible, "Clicking Battlefields opens BattlefieldEditor and hides MainMenu")

	var editor = game.battlefield_editor
	var test_dir := "user://editor_ui_test_%d" % OS.get_process_id()
	editor.library_directory = test_dir
	editor.create_blank_map()
	var official_preset_count := 0
	for preset_index in range(editor.panel.preset_picker.item_count):
		if BattlefieldMap.is_official_board_id(str(editor.panel.preset_picker.get_item_metadata(preset_index))):
			official_preset_count += 1
	check(official_preset_count == 52, "Editor preset picker exposes all 52 Wave 3 official boards (got %d)" % official_preset_count)
	editor.set_map_name("Editor Smoke Arena")
	await process_frame

	# 2. Place a ruin with 180-deg rotational symmetry (adds 2 objects), then exit placement mode.
	editor.begin_place_object("ruin-l-medium")
	editor.rotate_active(90)
	check(editor.placing_rotation == 90, "Q/E rotates placement ghost before placing")
	editor.rotate_active(-90)
	var uid: String = editor.place_object_at("ruin-l-medium", Vector2(-14.0, 8.0), 0)
	editor.cancel_placement()
	check(not uid.is_empty() and editor.map_data.objects.size() == 2, "Symmetry placement adds primary and mirrored partner")
	check(bool(editor.validation.valid), "Valid symmetrical placement passes validation")

	# 3. Rotate selected object, inspect cosmetic invariance, undo & redo.
	var hash_before := str(editor.validation.rules_hash)
	editor.update_selected_visual_style("forged_iron")
	check(str(editor.validation.rules_hash) == hash_before, "Cosmetic visual_style change in inspector preserves rules_hash")
	editor.set_board_theme("desert_outpost")
	check(str(editor.validation.rules_hash) == hash_before and str(editor.map_data.get("board_theme", "")) == "desert_outpost", "Cosmetic board_theme change preserves rules_hash")
	editor.apply_visual_style_to_all("tomb_world")
	check(str(editor.validation.rules_hash) == hash_before and str(editor.map_data.objects[1].get("visual_style", "")) == "tomb_world", "Apply visual style to all updates all objects without changing rules_hash")
	editor.cycle_grid_opacity()
	check(is_equal_approx(editor.grid_opacity, 0.08) and "Subtle" in editor.panel.grid_button.text, "Grid opacity click 1 switches Standard -> Subtle")
	editor.cycle_grid_opacity()
	check(is_equal_approx(editor.grid_opacity, 0.0) and "Off" in editor.panel.grid_button.text, "Grid opacity click 2 switches Subtle -> Off")
	editor.cycle_grid_opacity()
	check(editor.grid_opacity < 0.0 and "Std" in editor.panel.grid_button.text, "Grid opacity click 3 wraps Off -> Standard")
	editor.rotate_active(90)
	var hash_rotated := str(editor.validation.rules_hash)
	check(hash_rotated != hash_before, "90-degree rotation updates compiled rules_hash")
	editor.undo()
	check(str(editor.validation.rules_hash) == hash_before, "Undo restores prior rotation and rules_hash")
	editor.redo()
	check(str(editor.validation.rules_hash) == hash_rotated, "Redo reapplies rotation")

	# 4. Trigger an out-of-bounds error, verify badge turns BLOCKED, then undo.
	editor.update_selected_position(Vector2(-29.0, 0.0))
	check(not bool(editor.validation.valid) and "BLOCKED" in editor.panel.validation_badge.text, "Out-of-bounds edit updates validation badge to BLOCKED")
	editor.undo()
	check(bool(editor.validation.valid) and ("VALID" in editor.panel.validation_badge.text or "PLAYABLE" in editor.panel.validation_badge.text), "Undoing error restores playable validation badge")

	# 5. Toggle Rules Overlay & Decorations without error.
	editor.panel.geometry_overlay_toggle.button_pressed = true
	editor.panel.decorations_toggle.button_pressed = false
	await process_frame
	check(editor.show_geometry_overlay and not editor.show_decorations, "Overlay and Decorations toggles update editor state")

	# 5b. Configurable multi-storey platform height in the Inspector updates canonical rules hash.
	editor.update_selected_surface_elevation(0, 6.0)
	var height_hash := str(editor.validation.rules_hash)
	check(height_hash != hash_before and (editor.map_data.objects[0].get("surface_elevations", []) as Array) == [6.0],
		"Platform height change updates surface_elevations and rules_hash")
	check(editor.panel.surface_height_rows != null and editor.panel.surface_height_rows.visible, "Inspector exposes surface height controls for elevated objects")
	editor.undo()
	check(str(editor.validation.rules_hash) == hash_rotated, "Undo restores the original platform height and rules_hash")

	# 6. Responsive layout check across 1280x720 @ 100%, 1280x720 @ 120%, and 1920x1080.
	for spec: Array in [
		[Vector2i(1280, 720), 1.0],
		[Vector2i(1280, 720), 1.2],
		[Vector2i(1920, 1080), 1.0],
	]:
		root.size = spec[0]
		root.content_scale_factor = float(spec[1])
		await process_frame
		await process_frame
		var vp: Vector2 = editor.panel.top_bar.get_viewport_rect().size
		check(_fits_in_viewport(editor.panel.top_bar, vp), "Top bar fits inside viewport at %s @ %.1fx" % [spec[0], spec[1]])
		check(_fits_in_viewport(editor.panel.left_dock, vp), "Left dock fits inside viewport at %s @ %.1fx" % [spec[0], spec[1]])
		check(_fits_in_viewport(editor.panel.right_dock, vp), "Right dock fits inside viewport at %s @ %.1fx" % [spec[0], spec[1]])
		check(not editor.panel.left_dock.get_global_rect().intersects(editor.panel.right_dock.get_global_rect()), "Left and right docks do not overlap at %s @ %.1fx" % [spec[0], spec[1]])
		check(not editor.panel.top_bar.get_global_rect().intersects(editor.panel.left_dock.get_global_rect()), "Top bar does not overlap left dock at %s @ %.1fx" % [spec[0], spec[1]])
		check(not game.sidebar_panel.visible and not game.command_panel.visible and not game.combat_hud.visible, "Match sidebar/HUD stays hidden while editor is open at %s @ %.1fx" % [spec[0], spec[1]])
	root.content_scale_factor = 1.0
	root.size = Vector2i(1280, 800)

	# 7. Save & Close back to MainMenu cleanly.
	var save_res: Dictionary = editor.save_current_map()
	check(str(save_res.get("error", "")).is_empty(), "Editor saves map cleanly")
	editor.panel.close_button.pressed.emit()
	await process_frame
	check(game.battlefield_editor == null and game.main_menu.visible, "Closing editor restores MainMenu cleanly")

	for item: Dictionary in BattlefieldLibrary.list_maps(test_dir):
		BattlefieldLibrary.delete_map(str(item.id), test_dir)
	var abs_d := ProjectSettings.globalize_path(test_dir)
	if DirAccess.dir_exists_absolute(abs_d):
		DirAccess.remove_absolute(abs_d)
	game.free()
	await process_frame

	print("BATTLEFIELD EDITOR UI: %s" % ("PASS" if failures == 0 else "FAIL (%d)" % failures))
	quit(0 if failures == 0 else 1)
