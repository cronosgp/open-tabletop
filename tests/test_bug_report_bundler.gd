extends SceneTree
const Bundler = preload("res://scripts/bug_report_bundler.gd")
var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _zip_names(reader: ZIPReader) -> Array[String]:
	var names: Array[String] = []
	for name: String in reader.get_files():
		names.append(name)
	return names

func _initialize() -> void:
	# Log sanitization: home paths redacted, tail limited.
	var raw_log := "C:\\Users\\someone\\AppData\\Roaming\\Godot\\log line\n/home/someone/project/file\nnormal line"
	var sanitized := Bundler.sanitize_log_tail(raw_log)
	check(not sanitized.contains("someone"), "home paths redacted from log tail")
	check(sanitized.contains("<home>"), "redaction marker present")
	check(sanitized.contains("normal line"), "ordinary log content preserved")
	var many := ""
	for i: int in range(600):
		many += "line-%d\n" % i
	var tail := Bundler.sanitize_log_tail(many, 500)
	check(tail.split("\n").size() == 500, "log tail limited to 500 lines")

	var manifest := Bundler.build_manifest({
		"git_revision": "abc123",
		"factions": ["Space Marines"],
		"detachments": ["gladius"],
		"window_size": "1280x720",
		"ui_scale": 1.0,
		"locale": "en",
	})
	check(str(manifest.get("git_revision", "")) == "abc123", "manifest keeps git revision")
	check(not str(manifest.get("godot_version", "")).is_empty(), "manifest has godot version")
	check(not str(manifest.get("os", "")).is_empty(), "manifest has OS")

	var stamp := Time.get_ticks_usec()
	var out_path := "user://bug-reports-test-%d/bundle.zip" % stamp
	var result := Bundler.export_bundle(out_path, {
		"manifest": manifest,
		"replay_bytes": "OTREPLAYDATA".to_utf8_buffer(),
		"snapshot_text": "{\"turn\": 1}",
		"log_text": raw_log,
		"telemetry_text": "{\"kind\": \"phase_transition\"}\n",
	})
	check(str(result.get("error", "missing")).is_empty(), "export succeeds: %s" % str(result.get("error", "")))
	check(FileAccess.file_exists(out_path), "zip file exists")
	var reader := ZIPReader.new()
	check(reader.open(out_path) == OK, "zip opens")
	var names := _zip_names(reader)
	check(names.has("manifest.json"), "zip has manifest")
	check(names.has("match.otreplay"), "zip has replay")
	check(names.has("snapshot.json"), "zip has snapshot")
	check(names.has("godot_log_tail.txt"), "zip has log tail")
	check(names.has("telemetry.jsonl"), "zip has telemetry")
	var bad := false
	for name: String in names:
		if Bundler.contains_forbidden_marker(name):
			bad = true
	check(not bad, "no forbidden entries in zip")
	var log_bytes := reader.read_file("godot_log_tail.txt")
	check(not log_bytes.get_string_from_utf8().contains("someone"), "zipped log redacted")
	reader.close()

	# Forbidden output paths are refused outright.
	var forbidden := Bundler.export_bundle("user://rules/wahapedia/evil.zip", {"manifest": {}})
	check(not str(forbidden.get("error", "")).is_empty(), "wahapedia output path refused")
	var forbidden2 := Bundler.export_bundle("user://baked-models/evil.zip", {"manifest": {}})
	check(not str(forbidden2.get("error", "")).is_empty(), "baked-models output path refused")

	print("Bug report bundler checks: %d failures" % failures)
	quit(0 if failures == 0 else 1)
