extends RefCounted
## One-click bug report bundle export (industry item #7).
## Builds a .zip (ZIPPacker) containing ONLY allowlisted diagnostics:
## manifest.json, match.otreplay, snapshot.json, godot_log_tail.txt,
## telemetry.jsonl. Third-party content is never read or packed:
## .tools/wahapedia/, user://rules/wahapedia/, ForceOrg.json and
## user://baked-models/ are explicitly forbidden (enforced on output path
## and by construction: only the five fixed entry names above are written).

const FORBIDDEN_MARKERS := ["wahapedia", "baked-models", "ForceOrg.json", "forceorg"]
const ENTRY_MANIFEST := "manifest.json"
const ENTRY_REPLAY := "match.otreplay"
const ENTRY_SNAPSHOT := "snapshot.json"
const ENTRY_LOG := "godot_log_tail.txt"
const ENTRY_TELEMETRY := "telemetry.jsonl"
const DEFAULT_DIR := "user://bug-reports"
const LOG_TAIL_LINES := 500


static func contains_forbidden_marker(path: String) -> bool:
	var lower := path.to_lower()
	for marker: String in FORBIDDEN_MARKERS:
		if lower.contains(marker):
			return true
	return false


static func default_output_path() -> String:
	var stamp := Time.get_datetime_string_from_system().replace(":", "-").replace("T", "-")
	return DEFAULT_DIR.path_join("ot-bug-%s.zip" % stamp)


static func build_manifest(context: Dictionary = {}) -> Dictionary:
	var manifest: Dictionary = {
		"app_version": str(context.get("app_version", ProjectSettings.get_setting("application/config/version", "unknown"))),
		"git_revision": str(context.get("git_revision", "unknown")),
		"os": OS.get_name(),
		"godot_version": str(Engine.get_version_info().get("string", "")),
		"window_size": str(context.get("window_size", "")),
		"ui_scale": context.get("ui_scale", 1.0),
		"locale": str(context.get("locale", "")),
		"factions": context.get("factions", []),
		"detachments": context.get("detachments", []),
		"capability_summary": context.get("capability_summary", {}),
		"created_unix_ms": int(Time.get_unix_time_from_system() * 1000.0),
	}
	return manifest


static func sanitize_log_tail(text: String, max_lines: int = LOG_TAIL_LINES) -> String:
	var lines := text.split("\n")
	var start := maxi(0, lines.size() - max_lines)
	var kept: Array[String] = []
	var home_pattern := RegEx.new()
	home_pattern.compile("(?i)[A-Za-z]:\\\\Users\\\\[^\\\\/]+")
	var unix_pattern := RegEx.new()
	unix_pattern.compile("/home/[^/\\s]+")
	for i: int in range(start, lines.size()):
		var line := lines[i]
		line = home_pattern.sub(line, "<home>", true)
		line = unix_pattern.sub(line, "<home>", true)
		kept.append(line)
	return "\n".join(kept)


## bundle: {manifest: Dictionary, replay_bytes: PackedByteArray,
##          snapshot_text: String, log_text: String, telemetry_text: String}
static func export_bundle(out_path: String, bundle: Dictionary) -> Dictionary:
	if contains_forbidden_marker(out_path):
		return {"error": "refusing to write bug bundle into a forbidden third-party path: " + out_path, "path": "", "files": []}
	var dir := out_path.get_base_dir()
	if not dir.is_empty():
		var dir_err := DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
		if dir_err != OK:
			return {"error": "cannot create bundle directory: " + error_string(dir_err), "path": "", "files": []}
	var zip := ZIPPacker.new()
	var open_err := zip.open(out_path)
	if open_err != OK:
		return {"error": "cannot open zip: " + error_string(open_err), "path": "", "files": []}
	var files: Array[String] = []
	var entries: Array = [
		[ENTRY_MANIFEST, JSON.stringify(bundle.get("manifest", {}), "\t").to_utf8_buffer()],
	]
	var replay_bytes: Variant = bundle.get("replay_bytes", PackedByteArray())
	if replay_bytes is PackedByteArray and not (replay_bytes as PackedByteArray).is_empty():
		entries.append([ENTRY_REPLAY, replay_bytes])
	var snapshot_text := str(bundle.get("snapshot_text", ""))
	if not snapshot_text.is_empty():
		entries.append([ENTRY_SNAPSHOT, snapshot_text.to_utf8_buffer()])
	entries.append([ENTRY_LOG, sanitize_log_tail(str(bundle.get("log_text", ""))).to_utf8_buffer()])
	var telemetry_text := str(bundle.get("telemetry_text", ""))
	if not telemetry_text.is_empty():
		entries.append([ENTRY_TELEMETRY, telemetry_text.to_utf8_buffer()])
	for entry: Variant in entries:
		if not entry is Array or (entry as Array).size() != 2:
			continue
		var name := str(entry[0])
		var data: PackedByteArray = entry[1]
		var start_err := zip.start_file(name)
		if start_err != OK:
			zip.close()
			return {"error": "cannot start zip entry %s: %s" % [name, error_string(start_err)], "path": "", "files": []}
		var write_err := zip.write_file(data)
		if write_err != OK:
			zip.close()
			return {"error": "cannot write zip entry %s: %s" % [name, error_string(write_err)], "path": "", "files": []}
		zip.close_file()
		files.append(name)
	zip.close()
	return {"error": "", "path": out_path, "files": files}


static func read_log_tail(path: String = "user://logs/godot.log") -> String:
	if not FileAccess.file_exists(path):
		return ""
	return FileAccess.get_file_as_string(path)
