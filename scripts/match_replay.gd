extends RefCounted
## Deterministic, read-only replay bundle exporter and playback reconstructor.
## Never invokes gameplay rules, random-number generators, or network RPCs.

const Save = preload("res://scripts/match_save.gd")
const Journal = preload("res://scripts/match_journal.gd")

const VERSION := 1
const DIRECTORY := "user://matches/replays"
const MAX_BYTES := 64 * 1024 * 1024
const KEYFRAME_INTERVAL := 25
const MAGIC := "OTRPLY01"

var header: Dictionary = {}
var entries: Array[Dictionary] = []
var keyframes: Dictionary = {}
var current_index := 0
var bundle_path := ""

static func export_from_journal(journal: Object, output_path: String = "", directory: String = DIRECTORY) -> Dictionary:
	if journal == null or not (journal.get("entries") is Array) or journal.entries.is_empty():
		return {"error": "No recorded battle history is available to export."}
	var sanitized_entries: Array[Dictionary] = []
	var reconstructed: Dictionary = {}
	var previous := Journal.ZERO
	var last_hash := ""
	for raw_entry: Variant in journal.entries:
		if not raw_entry is Dictionary:
			return {"error": "Match history contains an invalid record."}
		var entry: Dictionary = raw_entry.duplicate(true)
		var patch_value: Variant = entry.get("patch", null)
		var removed_value: Variant = entry.get("removed", null)
		if not patch_value is Dictionary or not removed_value is Array:
			return {"error": "Match history record is missing state patch data."}
		if patch_value.has("host_session") or patch_value.has("rng_state"):
			return {"error": "Refusing to export private session or RNG state into replay."}
		for key: Variant in removed_value:
			reconstructed.erase(key)
		for key: Variant in patch_value:
			var val: Variant = patch_value[key]
			reconstructed[key] = val.duplicate(true) if val is Dictionary or val is Array else val
		if Journal.digest(reconstructed) != str(entry.get("state_hash", "")):
			return {"error": "Match history state hash verification failed during replay export."}
		if int(entry.get("sequence", -1)) != sanitized_entries.size() + 1 or str(entry.get("previous", "")) != previous:
			return {"error": "Match history hash chain verification failed during replay export."}
		var bytes := var_to_bytes(entry)
		last_hash = bytes.hex_encode().sha256_text()
		previous = last_hash
		sanitized_entries.append(entry)

	var mission_value: Variant = reconstructed.get("mission", {})
	var mission: Dictionary = mission_value if mission_value is Dictionary else {}
	var scenario_name := str(mission.get("name", reconstructed.get("scenario", "Open Tabletop match")))
	var final_state_hash := Journal.digest(reconstructed)
	var created_utc := Time.get_datetime_string_from_system(true)
	var base_header := {
		"format": "otreplay",
		"version": VERSION,
		"created_utc": created_utc,
		"scenario": scenario_name,
		"rounds": int(reconstructed.get("round", 0)),
		"winner": int(reconstructed.get("test_winner", 0)),
		"entry_count": sanitized_entries.size(),
		"compacted_entries": int(sanitized_entries[0].get("compacted_entries", 0)),
		"tip_hash": last_hash,
		"final_state_sha256": final_state_hash,
	}
	var payload := {
		"version": VERSION,
		"header": base_header,
		"entries": sanitized_entries,
	}
	if not Save.safe(payload):
		return {"error": "Replay bundle contains an unsupported data type."}
	var payload_bytes := var_to_bytes(payload)
	var payload_sha256 := payload_bytes.hex_encode().sha256_text()
	var full_header := base_header.duplicate(true)
	full_header["payload_sha256"] = payload_sha256

	var resolved_path := output_path
	if resolved_path.is_empty():
		var safe_utc := created_utc.replace(":", "").replace("-", "").replace(" ", "_")
		resolved_path = directory.path_join("replay-%s-%s.otreplay" % [safe_utc, final_state_hash.substr(0, 8)])
	var target_dir := ProjectSettings.globalize_path(resolved_path.get_base_dir())
	var dir_err := DirAccess.make_dir_recursive_absolute(target_dir)
	if dir_err != OK:
		return {"error": "Could not create replay folder: " + error_string(dir_err)}
	var tmp_path := resolved_path + ".tmp"
	var file := FileAccess.open(tmp_path, FileAccess.WRITE)
	if file == null:
		return {"error": "Could not write replay file: " + error_string(FileAccess.get_open_error())}
	var header_line := JSON.stringify(full_header) + "\n"
	file.store_buffer(header_line.to_utf8_buffer())
	file.store_buffer(MAGIC.to_ascii_buffer())
	file.store_buffer(payload_bytes)
	file.flush()
	var write_err := file.get_error()
	file.close()
	if write_err != OK:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_path))
		return {"error": "Replay write failed: " + error_string(write_err)}
	if file_size_exceeds(resolved_path + ".tmp"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_path))
		return {"error": "Replay bundle exceeds the 64 MiB limit."}
	var rename_err := DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp_path), ProjectSettings.globalize_path(resolved_path))
	if rename_err != OK:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_path))
		return {"error": "Could not finalize replay file: " + error_string(rename_err)}
	return {"error": "", "path": resolved_path, "header": full_header}

static func file_size_exceeds(path: String) -> bool:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return false
	var length := f.get_length()
	f.close()
	return length > MAX_BYTES

static func read_header(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {"error": "Replay file could not be opened."}
	var line := file.get_line()
	file.close()
	var parsed: Variant = JSON.parse_string(line)
	if not parsed is Dictionary:
		return {"error": "Invalid replay summary header."}
	if str(parsed.get("format", "")) != "otreplay" or int(parsed.get("version", -1)) != VERSION:
		return {"error": "Unsupported replay format or version."}
	if not Journal.valid_id(parsed.get("payload_sha256")) or not Journal.valid_id(parsed.get("final_state_sha256")):
		return {"error": "Invalid replay integrity digest."}
	return parsed

static func list_replays(directory: String = DIRECTORY) -> Array[Dictionary]:
	var items: Array[Dictionary] = []
	var global_dir := ProjectSettings.globalize_path(directory)
	if not DirAccess.dir_exists_absolute(global_dir):
		return items
	var dir := DirAccess.open(global_dir)
	if dir == null:
		return items
	dir.list_dir_begin()
	var entry := dir.get_next()
	while not entry.is_empty():
		if not dir.current_is_dir() and entry.ends_with(".otreplay"):
			var full_path := directory.path_join(entry)
			var hdr := read_header(full_path)
			if not hdr.has("error"):
				hdr["path"] = full_path
				hdr["filename"] = entry
				items.append(hdr)
		entry = dir.get_next()
	dir.list_dir_end()
	items.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return str(a.get("created_utc", "")) > str(b.get("created_utc", ""))
	)
	return items

func load_bundle(path: String) -> String:
	header = {}
	entries = []
	keyframes = {}
	current_index = 0
	bundle_path = ""
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return "Replay file could not be opened."
	var total_length := file.get_length()
	if total_length > MAX_BYTES or total_length < 32:
		file.close()
		return "Invalid replay file size."
	var header_line := file.get_line()
	var parsed_header: Variant = JSON.parse_string(header_line)
	if not parsed_header is Dictionary:
		file.close()
		return "Invalid replay header."
	if str(parsed_header.get("format", "")) != "otreplay" or int(parsed_header.get("version", -1)) != VERSION:
		file.close()
		return "Unsupported replay format or version."
	if not Journal.valid_id(parsed_header.get("payload_sha256")) or not Journal.valid_id(parsed_header.get("final_state_sha256")):
		file.close()
		return "Invalid replay integrity header."
	var magic_bytes := file.get_buffer(MAGIC.length())
	if magic_bytes.get_string_from_ascii() != MAGIC:
		file.close()
		return "Replay magic header mismatch."
	var remaining := total_length - file.get_position()
	if remaining <= 0:
		file.close()
		return "Replay payload is empty."
	var payload_bytes := file.get_buffer(remaining)
	file.close()
	if payload_bytes.hex_encode().sha256_text() != str(parsed_header.get("payload_sha256", "")):
		return "Replay file is corrupted (SHA-256 mismatch)."
	var payload: Variant = bytes_to_var(payload_bytes)
	if not payload is Dictionary or not Save.safe(payload) or int(payload.get("version", -1)) != VERSION:
		return "Replay payload structure is invalid."
	var raw_entries: Variant = payload.get("entries", null)
	if not raw_entries is Array or raw_entries.is_empty() or raw_entries.size() != int(parsed_header.get("entry_count", -1)):
		return "Replay record count mismatch."

	var loaded_entries: Array[Dictionary] = []
	var built_keyframes: Dictionary = {}
	var reconstructed: Dictionary = {}
	var previous := Journal.ZERO
	var last_hash := ""
	for index in range(raw_entries.size()):
		var raw_entry: Variant = raw_entries[index]
		if not raw_entry is Dictionary:
			return "Replay contains an invalid entry."
		var entry: Dictionary = raw_entry.duplicate(true)
		var patch_value: Variant = entry.get("patch", null)
		var removed_value: Variant = entry.get("removed", null)
		if not patch_value is Dictionary or not removed_value is Array:
			return "Replay record is missing patch data."
		if patch_value.has("host_session") or patch_value.has("rng_state"):
			return "Replay contains disallowed private fields."
		if int(entry.get("sequence", -1)) != index + 1 or str(entry.get("previous", "")) != previous:
			return "Replay hash chain broken at record %d." % (index + 1)
		for key: Variant in removed_value:
			reconstructed.erase(key)
		for key: Variant in patch_value:
			var val: Variant = patch_value[key]
			reconstructed[key] = val.duplicate(true) if val is Dictionary or val is Array else val
		if Journal.digest(reconstructed) != str(entry.get("state_hash", "")):
			return "Replay state hash mismatch at record %d." % (index + 1)
		last_hash = var_to_bytes(entry).hex_encode().sha256_text()
		previous = last_hash
		loaded_entries.append(entry)
		if index % KEYFRAME_INTERVAL == 0 or index == raw_entries.size() - 1:
			built_keyframes[index] = reconstructed.duplicate(true)

	if last_hash != str(parsed_header.get("tip_hash", "")) or Journal.digest(reconstructed) != str(parsed_header.get("final_state_sha256", "")):
		return "Replay final digest does not match header."
	header = parsed_header
	entries = loaded_entries
	keyframes = built_keyframes
	current_index = 0
	bundle_path = path
	return ""

func count() -> int:
	return entries.size()

func state_at(index: int) -> Dictionary:
	if entries.is_empty():
		return {}
	var clamped := clampi(index, 0, entries.size() - 1)
	if keyframes.has(clamped):
		return (keyframes[clamped] as Dictionary).duplicate(true)
	var keyframe_index := clamped - (clamped % KEYFRAME_INTERVAL)
	while keyframe_index > 0 and not keyframes.has(keyframe_index):
		keyframe_index -= KEYFRAME_INTERVAL
	var reconstructed: Dictionary = (keyframes.get(keyframe_index, {}) as Dictionary).duplicate(true)
	for step in range(keyframe_index + 1, clamped + 1):
		var entry: Dictionary = entries[step]
		for key: Variant in entry.get("removed", []):
			reconstructed.erase(key)
		var patch: Dictionary = entry.get("patch", {})
		for key: Variant in patch:
			var val: Variant = patch[key]
			reconstructed[key] = val.duplicate(true) if val is Dictionary or val is Array else val
	return reconstructed

func entry_metadata(index: int) -> Dictionary:
	if entries.is_empty():
		return {}
	var clamped := clampi(index, 0, entries.size() - 1)
	var entry: Dictionary = entries[clamped]
	return {
		"index": clamped,
		"total": entries.size(),
		"sequence": int(entry.get("sequence", clamped + 1)),
		"round": int(entry.get("round", 0)),
		"active": int(entry.get("active", 1)),
		"phase": str(entry.get("phase", "")),
		"revision": int(entry.get("revision", 0)),
		"utc": str(entry.get("utc", "")),
		"kind": str(entry.get("kind", "")),
		"messages": entry.get("messages", []).duplicate(),
		"changes": entry.get("changes", []).duplicate(),
		"results": entry.get("results", []).duplicate(),
		"dice": entry.get("dice", []).duplicate(true),
		"compacted_entries": int(entry.get("compacted_entries", 0)),
	}
