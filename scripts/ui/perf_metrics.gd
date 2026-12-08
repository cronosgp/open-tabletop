extends RefCounted
## Lightweight runtime performance telemetry collector.
## Zero-allocation when disabled; uses fixed-size ring buffers when enabled.

const RING_SIZE := 120

var enabled := false
var _last_frame_usec := 0
var _pending_input_usec := 0
var _frame_count := 0

var _frame_ring := PackedFloat64Array()
var _frame_cursor := 0
var _frame_filled := 0

var _process_ring := PackedFloat64Array()
var _process_cursor := 0
var _process_filled := 0

var _input_ring := PackedFloat64Array()
var _input_cursor := 0
var _input_filled := 0

var _scopes: Dictionary = {}
var last_monitors: Dictionary = {}


func _init() -> void:
	_frame_ring.resize(RING_SIZE)
	_process_ring.resize(RING_SIZE)
	_input_ring.resize(RING_SIZE)


func set_enabled(active: bool) -> void:
	if enabled == active:
		return
	enabled = active
	if active:
		reset()


func reset() -> void:
	_last_frame_usec = Time.get_ticks_usec()
	_pending_input_usec = 0
	_frame_count = 0
	_frame_cursor = 0
	_frame_filled = 0
	_process_cursor = 0
	_process_filled = 0
	_input_cursor = 0
	_input_filled = 0
	_scopes.clear()
	last_monitors.clear()


func note_input(event: InputEvent) -> void:
	if not enabled:
		return
	if _pending_input_usec != 0:
		return
	if event is InputEventMouseMotion:
		_pending_input_usec = Time.get_ticks_usec()
	elif event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		_pending_input_usec = Time.get_ticks_usec()
	elif event is InputEventKey:
		var ke := event as InputEventKey
		if ke.pressed and not ke.echo:
			_pending_input_usec = Time.get_ticks_usec()


static func scope_begin(host, _scope_name: StringName) -> int:
	if host == null:
		return 0
	var pm = host.perf_metrics
	if pm == null or not pm.enabled:
		return 0
	return Time.get_ticks_usec()


static func scope_end(host, scope_name: StringName, started_usec: int) -> void:
	if started_usec <= 0 or host == null:
		return
	var pm = host.perf_metrics
	if pm == null or not pm.enabled:
		return
	pm.record_scope_ms(scope_name, float(Time.get_ticks_usec() - started_usec) * 0.001)


func record_scope_ms(scope_name: StringName, ms: float) -> void:
	if not enabled:
		return
	var entry: Dictionary
	if _scopes.has(scope_name):
		entry = _scopes[scope_name]
	else:
		var ring := PackedFloat64Array()
		ring.resize(RING_SIZE)
		entry = {"ring": ring, "cursor": 0, "filled": 0, "total_calls": 0}
		_scopes[scope_name] = entry
	var r: PackedFloat64Array = entry["ring"]
	var cursor := int(entry["cursor"])
	r[cursor] = ms
	entry["cursor"] = (cursor + 1) % RING_SIZE
	entry["filled"] = mini(int(entry["filled"]) + 1, RING_SIZE)
	entry["total_calls"] = int(entry["total_calls"]) + 1


func record_process_frame(process_started_usec: int, include_monitors: bool = true) -> void:
	if not enabled:
		return
	var now_usec := Time.get_ticks_usec()
	if _last_frame_usec > 0 and _frame_count > 0:
		var frame_ms := float(now_usec - _last_frame_usec) * 0.001
		_frame_ring[_frame_cursor] = frame_ms
		_frame_cursor = (_frame_cursor + 1) % RING_SIZE
		_frame_filled = mini(_frame_filled + 1, RING_SIZE)
	_last_frame_usec = now_usec
	_frame_count += 1

	var proc_ms := float(now_usec - process_started_usec) * 0.001
	_process_ring[_process_cursor] = proc_ms
	_process_cursor = (_process_cursor + 1) % RING_SIZE
	_process_filled = mini(_process_filled + 1, RING_SIZE)

	if _pending_input_usec > 0:
		var lat_ms := float(now_usec - _pending_input_usec) * 0.001
		_input_ring[_input_cursor] = lat_ms
		_input_cursor = (_input_cursor + 1) % RING_SIZE
		_input_filled = mini(_input_filled + 1, RING_SIZE)
		_pending_input_usec = 0

	if include_monitors:
		capture_monitors()


func capture_monitors() -> void:
	last_monitors = {
		"fps": Performance.get_monitor(Performance.TIME_FPS),
		"time_process_ms": Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
		"time_physics_ms": Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0,
		"draw_calls": int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
		"primitives": int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)),
		"node_count": int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
		"static_mem_mb": Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0,
		"video_mem_mb": Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0,
	}


static func _stats_for_ring(ring: PackedFloat64Array, filled: int) -> Dictionary:
	if filled <= 0:
		return {"avg_ms": 0.0, "p95_ms": 0.0, "max_ms": 0.0, "samples": 0}
	var vals: Array[float] = []
	vals.resize(filled)
	var sum := 0.0
	var mx := 0.0
	for i in filled:
		var v := ring[i]
		vals[i] = v
		sum += v
		if v > mx:
			mx = v
	vals.sort()
	var p95_idx := mini(filled - 1, int(floor(float(filled - 1) * 0.95)))
	return {
		"avg_ms": sum / float(filled),
		"p95_ms": vals[p95_idx],
		"max_ms": mx,
		"samples": filled,
	}


func summary() -> Dictionary:
	if last_monitors.is_empty():
		capture_monitors()
	var scopes_out := {}
	for scope_key: Variant in _scopes:
		var entry: Dictionary = _scopes[scope_key]
		var st := _stats_for_ring(entry["ring"], int(entry["filled"]))
		st["calls"] = int(entry["total_calls"])
		scopes_out[str(scope_key)] = st
	return {
		"frames": _frame_count,
		"frame_time": _stats_for_ring(_frame_ring, _frame_filled),
		"process_time": _stats_for_ring(_process_ring, _process_filled),
		"input_latency": _stats_for_ring(_input_ring, _input_filled),
		"monitors": last_monitors.duplicate(),
		"scopes": scopes_out,
	}


func export_snapshot(label: String = "manual", dir_path: String = "user://perf") -> Dictionary:
	var err := DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir_path))
	if err != OK and err != ERR_ALREADY_EXISTS:
		return {"ok": false, "error": "Failed to create directory: %s" % error_string(err)}
	var clean_label := label.strip_edges().to_lower().replace(" ", "_")
	if clean_label.is_empty():
		clean_label = "manual"
	var stamp := Time.get_datetime_string_from_system(true).replace(":", "").replace("-", "")
	var path := "%s/perf-%s-%s.json" % [dir_path.trim_suffix("/"), clean_label, stamp]
	var payload := {
		"label": clean_label,
		"timestamp_utc": Time.get_datetime_string_from_system(true),
		"godot_version": Engine.get_version_info().get("string", ""),
		"renderer": str(ProjectSettings.get_setting("rendering/renderer/rendering_method", "")),
		"summary": summary(),
	}
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return {"ok": false, "error": "Failed to write snapshot: %s" % path}
	file.store_string(JSON.stringify(payload, "\t"))
	file.close()
	return {"ok": true, "path": path, "global_path": ProjectSettings.globalize_path(path)}
