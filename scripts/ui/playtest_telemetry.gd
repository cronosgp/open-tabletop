extends RefCounted
## Local-only playtest UX friction telemetry (industry item #6).
## Opt-in (disabled by default): enabled only via the Settings toggle or the
## OT_PLAYTEST_TELEMETRY=1 environment flag set by tools/run_playtest.py.
## Records are buffered and flushed to user://playtest-telemetry/*.jsonl.
## Strictly local: no network transmission, no PII fields are accepted.

const DEFAULT_ROOT := "user://playtest-telemetry"
const ENV_FLAG := "OT_PLAYTEST_TELEMETRY"
const FLUSH_THRESHOLD := 50

# Allowlisted fields per record kind (everything else is dropped).
const KIND_FIELDS := {
	"phase_transition": ["round", "phase", "duration_ms", "clicks"],
	"illegal_action_attempt": ["action_kind", "reason_code", "phase"],
	"decision_cancelled": ["window_kind", "dwell_ms"],
	"preview_inspected": ["weapon_id", "chip_count"],
	"batch_move": ["phase", "requested", "moved", "blocked"],
	"reaction_autopass": ["mode", "source", "phase"],
}

var enabled := false
var root_dir := DEFAULT_ROOT
var session_path := ""
var _buffer: Array = []


static func enabled_from_environment() -> bool:
	return OS.get_environment(ENV_FLAG) == "1"


func configure(p_enabled: bool, p_root_dir: String = "") -> void:
	enabled = p_enabled
	if not p_root_dir.is_empty():
		root_dir = p_root_dir
	if enabled and session_path.is_empty():
		var stamp := Time.get_datetime_string_from_system().replace(":", "-").replace("T", "-")
		session_path = root_dir.path_join("session-%s.jsonl" % stamp)


func is_enabled() -> bool:
	return enabled


func pending_count() -> int:
	return _buffer.size()


func entries() -> Array:
	return _buffer.duplicate(true)


func record(kind: String, fields: Dictionary = {}) -> void:
	if not enabled:
		return
	var allowed: Array = KIND_FIELDS.get(kind, [])
	var entry: Dictionary = {
		"kind": kind,
		"unix_ms": int(Time.get_unix_time_from_system() * 1000.0),
	}
	for key: Variant in allowed:
		if fields.has(key):
			entry[str(key)] = fields[key]
	# The outer record kind always wins over an inner field of the same name.
	entry["kind"] = kind
	_buffer.append(entry)
	if _buffer.size() >= FLUSH_THRESHOLD:
		flush()


func phase_transition(round_number: int, phase: String, duration_ms: int, clicks: int) -> void:
	record("phase_transition", {"round": round_number, "phase": phase, "duration_ms": duration_ms, "clicks": clicks})


func illegal_action_attempt(action_kind: String, reason_code: String, phase: String) -> void:
	record("illegal_action_attempt", {"action_kind": action_kind, "reason_code": reason_code, "phase": phase})


func decision_cancelled(window_kind: String, dwell_ms: int) -> void:
	record("decision_cancelled", {"window_kind": window_kind, "dwell_ms": dwell_ms})


func preview_inspected(weapon_id: String, chip_count_value: int) -> void:
	record("preview_inspected", {"weapon_id": weapon_id, "chip_count": chip_count_value})


func batch_move(phase: String, requested: int, moved: int, blocked: int) -> void:
	record("batch_move", {"phase": phase, "requested": requested, "moved": moved, "blocked": blocked})


func reaction_autopass(mode: String, kind: String, phase: String) -> void:
	# Stored as "source" so the decision-source kind cannot clobber the record kind.
	record("reaction_autopass", {"mode": mode, "source": kind, "phase": phase})


## Returns "" on success or an error string. Clears the buffer on success.
func flush() -> String:
	if _buffer.is_empty():
		return ""
	if session_path.is_empty():
		configure(true)
	var dir_err := DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(root_dir))
	if dir_err != OK:
		return error_string(dir_err)
	var file := FileAccess.open(session_path, FileAccess.READ_WRITE)
	if file == null:
		file = FileAccess.open(session_path, FileAccess.WRITE)
		if file == null:
			return error_string(FileAccess.get_open_error())
	file.seek_end()
	for entry: Variant in _buffer:
		file.store_line(JSON.stringify(entry))
	file.close()
	_buffer.clear()
	return ""
