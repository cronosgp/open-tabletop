extends SceneTree

const BattlefieldMap = preload("res://scripts/edition_11/battlefield_map.gd")
const BattlefieldLibrary = preload("res://scripts/battlefield_library.gd")

var failures := 0

func check(ok: bool, msg: String) -> void:
	if not ok:
		push_error("FAIL: " + msg)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var test_dir := "user://test_battlefields_%d" % OS.get_process_id()
	var export_path := "user://test_export_%d.otmap" % OS.get_process_id()
	var bad_path := "user://test_bad_%d.otmap" % OS.get_process_id()

	# 1. Save, list, load, and rules_hash invariance under cosmetic changes.
	var map_a := BattlefieldMap.from_builtin_preset("ca-2026-27-take-and-hold-mirror-a-v1", "Iron Foundry")
	var saved_a := BattlefieldLibrary.save_map(map_a, test_dir)
	check(str(saved_a.get("error", "")).is_empty(), "Save valid custom map succeeds")
	var hash_a := str(saved_a.validation.rules_hash)
	check(hash_a.length() == 64, "rules_hash is a 64-char SHA-256 hex digest")

	var cosmetic_copy: Dictionary = map_a.duplicate(true)
	cosmetic_copy.author = "Different Painter"
	cosmetic_copy.description = "Pure cosmetic edit"
	cosmetic_copy.board_theme = "tomb_world"
	cosmetic_copy.objects[0].visual_style = "tomb_world"
	var compiled_cosmetic := BattlefieldMap.compile_terrain(cosmetic_copy)
	check(str(compiled_cosmetic.rules_hash) == hash_a, "Cosmetic edits (author, description, board_theme, visual_style) preserve exact rules_hash")
	check(str(compiled_cosmetic.get("board_theme", "")) == "tomb_world", "Compiled terrain preserves cosmetic board_theme")

	var listed := BattlefieldLibrary.list_playable_maps(test_dir)
	check(listed.size() == 1 and str(listed[0].layout_id) == "custom:iron-foundry", "list_playable_maps returns saved map with custom: layout ID")

	# 2. Corrupt primary falls back to .bak cleanly.
	var map_b := map_a.duplicate(true)
	map_b.objects[0].label = "Updated NW Ruin"
	check(str(BattlefieldLibrary.save_map(map_b, test_dir).get("error", "")).is_empty(), "Second save creates .bak")
	var primary_file := FileAccess.open(saved_a.path, FileAccess.WRITE)
	primary_file.store_string("{corrupt json")
	primary_file.close()
	var recovered := BattlefieldLibrary.load_map("custom:iron-foundry", test_dir)
	check(str(recovered.get("error", "")).is_empty() and bool(recovered.get("recovered_from_backup", false)), "Corrupt .otmap falls back to .bak")

	# 3. Export and import round-trip.
	var exp_res := BattlefieldLibrary.export_otmap(map_b, export_path)
	check(str(exp_res.get("error", "")).is_empty(), "Playable map exports to .otmap")
	var import_dir := test_dir + "_import"
	var imp_res := BattlefieldLibrary.import_otmap(export_path, import_dir)
	check(str(imp_res.get("error", "")).is_empty() and str(imp_res.validation.rules_hash) == hash_a, "Imported .otmap preserves exact rules_hash")

	# 4. Reject invalid/malformed .otmap on import.
	var bad_file := FileAccess.open(bad_path, FileAccess.WRITE)
	bad_file.store_string('{"format":"wrong-format","schema_version":1,"objects":[]}')
	bad_file.close()
	check(not str(BattlefieldLibrary.import_otmap(bad_path, import_dir).get("error", "")).is_empty(), "Invalid format .otmap fails closed on import")

	# Cleanup temporary files.
	for dir_path: String in [test_dir, import_dir]:
		for item: Dictionary in BattlefieldLibrary.list_maps(dir_path):
			BattlefieldLibrary.delete_map(str(item.id), dir_path)
		var abs_d := ProjectSettings.globalize_path(dir_path)
		if DirAccess.dir_exists_absolute(abs_d):
			DirAccess.remove_absolute(abs_d)
	for f: String in [export_path, bad_path]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(f))

	print("BATTLEFIELD LIBRARY IO: %s" % ("PASS" if failures == 0 else "FAIL (%d)" % failures))
	quit(0 if failures == 0 else 1)
