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
	"army-builder": ["show_army_builder", "open_army_builder", "toggle_army_builder", "_show_army_builder"],
	"combat-hud": ["show_combat_hud", "open_combat_hud", "show_match_hud", "_show_combat_hud"],
	"mission-overview": ["show_mission_overview", "open_mission_overview", "show_objectives", "_show_mission_overview"],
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
	root.size = Vector2i(width, height)
	root.content_scale_factor = scale
	print("capture: starting %s" % str(screens))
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
		var methods: Array = SCREEN_METHODS.get(screen, [])
		var navigated := methods.is_empty()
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
			var image := root.get_texture().get_image()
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
