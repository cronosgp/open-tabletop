extends SceneTree
## UI screenshot capture harness for visual regression (industry item #3B).
##   godot --headless --path . --script res://tools/capture_ui_baselines.gd -- \
##       --out <dir> --width 1280 --height 720 --scale 1.0 \
##       --screens main-menu,army-builder,combat-hud,mission-overview
## Instantiates the real main scene per screen (fresh instance), applies the
## requested window size/UI scale, waits for layout + draw, and saves a PNG.
## Screens whose navigation method is absent on the main script are reported
## as not captured in manifest.json instead of silently saving a wrong screen.

const MAIN_SCENE := "res://scenes/main.tscn"

const SCREEN_METHODS := {
	"main-menu": [],
	"army-builder": ["_open_saved_army_workshop"],
	"battlefield-editor": ["_open_battlefield_editor"],
	"combat-hud": ["show_combat_hud", "open_combat_hud", "show_match_hud", "_show_combat_hud"],
	"mission-overview": ["_open_mission_overview"],
	# In-match HUD with the Faction Actions panel: entered by starting a
	# prepared match (navigation is a start method, not a show method).
	"match-hud": ["_start_match_hud_capture"],
}


func _initialize() -> void:
	call_deferred("run")


func _user_args() -> Dictionary:
	var out: Dictionary = {}
	var args := OS.get_cmdline_user_args()
	var i := 0
	while i < args.size():
		var a := str(args[i])
		if a.begins_with("--") and i + 1 < args.size():
			out[a.trim_prefix("--")] = str(args[i + 1])
			i += 2
		else:
			i += 1
	return out


func run() -> void:
	var args := _user_args()
	var out_dir := str(args.get("out", ""))
	var width := int(args.get("width", "1280"))
	var height := int(args.get("height", "720"))
	var scale := float(args.get("scale", "1.0"))
	var screens: Array = str(args.get("screens", "main-menu")).split(",", false)
	if out_dir.is_empty():
		push_error("capture_ui_baselines: --out is required")
		quit(2)
		return
	var derr := DirAccess.make_dir_recursive_absolute(out_dir)
	if derr != OK:
		push_error("capture_ui_baselines: cannot create out dir: " + error_string(derr))
		quit(2)
		return
	# The OS window must match the requested size exactly; root.size alone
	# leaves the framebuffer at the project default (1280x800).
	DisplayServer.window_set_min_size(Vector2i(0, 0))
	for _min_frame: int in range(2):
		await process_frame
	DisplayServer.window_set_size(Vector2i(width, height))
	root.size = Vector2i(width, height)
	root.content_scale_factor = scale
	for _resize_frame: int in range(4):
		await process_frame
	if DisplayServer.window_get_size() != Vector2i(width, height):
		DisplayServer.window_set_size(Vector2i(width, height))
		root.size = Vector2i(width, height)
		for _resize_frame2: int in range(4):
			await process_frame
	print("capture: starting %s (window %s)" % [str(screens), str(DisplayServer.window_get_size())])
	var packed: PackedScene = load(MAIN_SCENE)
	var captured: Dictionary = {}
	var skipped: Array = []
	for screen_var: Variant in screens:
		var screen := str(screen_var).strip_edges()
		if screen.is_empty():
			continue
		var instance = packed.instantiate()
		root.add_child(instance)
		for _frame: int in range(8):
			await process_frame
		# Scene startup may re-apply saved display settings; restore the
		# requested capture size before navigating.
		DisplayServer.window_set_size(Vector2i(width, height))
		root.size = Vector2i(width, height)
		for _frame8: int in range(2):
			await process_frame
		var methods: Array = SCREEN_METHODS.get(screen, [])
		var navigated := methods.is_empty()
		if screen == "mission-overview":
			# The overview only opens inside a match: start a real prepared
			# match first, then the generic method loop opens it for real.
			if instance.has_method("_start_prepared_match"):
				instance.call("_start_prepared_match")
				for _pre_frame: int in range(8):
					await process_frame
				if instance.has_method("_dismiss_home"):
					instance.call("_dismiss_home", 1)
		if screen == "match-hud":
			# Start a real prepared match so the in-match HUD (including the
			# Faction Actions panel in the command column) is on screen.
			if instance.get("stratagem_choice") != null:
				instance.stratagem_choice.button_pressed = true
			if instance.get("combat_doctrines_choice") != null:
				instance.combat_doctrines_choice.button_pressed = true
			if instance.has_method("_start_prepared_match"):
				instance.call("_start_prepared_match")
				navigated = true
				for _frame4: int in range(8):
					await process_frame
				if instance.has_method("_dismiss_home"):
					instance.call("_dismiss_home", 1)
				if instance.has_method("_set_command_panel_open"):
					instance.call("_set_command_panel_open", true)
				# Visual fixture only: jump the prepared state to an early
				# Shooting phase window so the Faction Actions panel lists
				# live Space Marine stratagems instead of its empty state.
				var fixture_state: Dictionary = instance.get("state")
				if not fixture_state.is_empty():
					fixture_state.phase = "shooting"
					fixture_state.active = 1
					fixture_state.cp = {1: 5, 2: 5}
				for _frame5: int in range(8):
					await process_frame
				if instance.has_method("_refresh"):
					instance.call("_refresh")
				# Scroll the command column so the Faction Actions list is in frame.
				var panel: Variant = instance.get("faction_actions_panel")
				if panel != null:
					var scroll_node: Node = panel
					while scroll_node != null and not scroll_node is ScrollContainer:
						scroll_node = scroll_node.get_parent()
					if scroll_node is ScrollContainer:
						var scroller := scroll_node as ScrollContainer
						scroller.scroll_vertical = int(scroller.get_v_scroll_bar().max_value)
		for method_var: Variant in methods:
			var method_name := str(method_var)
			if instance.has_method(method_name):
				instance.call(method_name)
				navigated = true
				break
		if navigated:
			# Some navigation paths rebuild UI after a frame; give layout time.
			for _frame2: int in range(24):
				await process_frame
			if screen == "match-hud":
				var panel2: Variant = instance.get("faction_actions_panel")
				if panel2 != null:
					var scroll_node2: Node = panel2
					while scroll_node2 != null and not scroll_node2 is ScrollContainer:
						scroll_node2 = scroll_node2.get_parent()
					if scroll_node2 is ScrollContainer:
						var scroller2 := scroll_node2 as ScrollContainer
						scroller2.scroll_vertical = int(scroller2.get_v_scroll_bar().max_value)
				for _frame6: int in range(6):
					await process_frame
			var image := root.get_texture().get_image()
			if image != null and (image.get_width() != width or image.get_height() != height):
				push_warning("capture %s size mismatch: got %dx%d want %dx%d" % [screen, image.get_width(), image.get_height(), width, height])
				skipped.append({"screen": screen, "reason": "size mismatch %dx%d != %dx%d" % [image.get_width(), image.get_height(), width, height]})
				instance.queue_free()
				for _frame7: int in range(4):
					await process_frame
				continue
			var file_name := "%s_%dx%d_scale%.0f.png" % [screen, width, height, scale * 100.0]
			var path := out_dir.path_join(file_name)
			if image != null and not image.is_empty() and image.save_png(path) == OK:
				captured[screen] = file_name
				print("captured %s -> %s" % [screen, path])
			else:
				skipped.append({"screen": screen, "reason": "empty image or savepng failed"})
				push_warning("capture failed for screen " + screen)
		else:
			skipped.append({"screen": screen, "reason": "no navigation method on main scene script"})
			print("skipped %s: no navigation method available" % screen)
		instance.queue_free()
		for _frame3: int in range(4):
			await process_frame
	var manifest := {
		"width": width,
		"height": height,
		"actual_width": DisplayServer.window_get_size().x,
		"actual_height": DisplayServer.window_get_size().y,
		"scale": scale,
		"captured": captured,
		"skipped": skipped,
	}
	var manifest_path := out_dir.path_join("manifest.json")
	var f := FileAccess.open(manifest_path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(manifest, "\t"))
		f.close()
	quit(0)
