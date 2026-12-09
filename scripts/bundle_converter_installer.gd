class_name BundleConverterInstaller
extends Node
## Installs and verifies the optional local Unity AssetBundle converter (UnityPy)
## inside an isolated user://forceorg-converter/venv directory. Runs only when
## explicitly triggered by the player.

const CONVERTER_DIR := "user://forceorg-converter"
const READY_MARKER := "user://forceorg-converter/converter-installed.json"
const SOURCE_SCRIPT := "res://scripts/converter/forceorg_bundle_to_obj.py"
const SOURCE_REQUIREMENTS := "res://scripts/converter/requirements.txt"

signal progress(stage_text: String)
signal finished(result: Dictionary)

var busy := false
var _step := ""
var _pid := -1
var _stdio: FileAccess = null
var _stderr: FileAccess = null
var _python_cmd: Dictionary = {}
var _python_version := ""
var _log_tail: Array[String] = []


static func converter_root() -> String:
	return ProjectSettings.globalize_path(CONVERTER_DIR)


static func venv_python_path() -> String:
	var root := converter_root()
	if OS.get_name() == "Windows":
		return root.path_join("venv/Scripts/python.exe")
	var py3 := root.path_join("venv/bin/python3")
	return py3 if FileAccess.file_exists(py3) else root.path_join("venv/bin/python")


static func runtime_script_path() -> String:
	return converter_root().path_join("forceorg_bundle_to_obj.py")


static func runtime_requirements_path() -> String:
	return converter_root().path_join("requirements.txt")


static func has_ready_marker() -> bool:
	return FileAccess.file_exists(ProjectSettings.globalize_path(READY_MARKER))


static func sync_runtime_script() -> bool:
	var root := converter_root()
	if DirAccess.make_dir_recursive_absolute(root) != OK:
		return false
	for pair: Array in [[SOURCE_SCRIPT, runtime_script_path()], [SOURCE_REQUIREMENTS, runtime_requirements_path()]]:
		var src := str(pair[0])
		var dst := str(pair[1])
		if not FileAccess.file_exists(src):
			continue
		var in_file := FileAccess.open(src, FileAccess.READ)
		if in_file == null:
			continue
		var content := in_file.get_as_text()
		in_file.close()
		if FileAccess.file_exists(dst):
			var existing := FileAccess.open(dst, FileAccess.READ)
			if existing != null:
				var prev := existing.get_as_text()
				existing.close()
				if prev == content:
					continue
		var out_file := FileAccess.open(dst, FileAccess.WRITE)
		if out_file == null:
			return false
		out_file.store_string(content)
		out_file.close()
	return FileAccess.file_exists(runtime_script_path())


static func find_system_python() -> Dictionary:
	var candidates: Array = []
	if OS.get_name() == "Windows":
		candidates = [
			{"executable": "python", "prefix": []},
			{"executable": "py", "prefix": ["-3"]},
			{"executable": "python3", "prefix": []},
		]
	else:
		candidates = [
			{"executable": "python3", "prefix": []},
			{"executable": "python", "prefix": []},
		]
	var rx := RegEx.new()
	rx.compile("Python\\s+(\\d+)\\.(\\d+)(?:\\.(\\d+))?")
	for candidate: Dictionary in candidates:
		var args := PackedStringArray()
		for arg: String in candidate.prefix:
			args.append(arg)
		args.append("--version")
		var out: Array = []
		var exit_code := OS.execute(str(candidate.executable), args, out, true)
		if exit_code != 0:
			continue
		var text := "\n".join(out).strip_edges()
		var m := rx.search(text)
		if m == null:
			continue
		var major := int(m.get_string(1))
		var minor := int(m.get_string(2))
		if major == 3 and minor >= 10:
			return {
				"ok": true,
				"executable": str(candidate.executable),
				"prefix": candidate.prefix.duplicate(),
				"version": text,
			}
	return {
		"ok": false,
		"error": "Python 3.10+ was not found on PATH. Install Python 3 from python.org (check 'Add Python to PATH') or place a compiled forceorg-bundle-converter binary in user://forceorg-converter.",
	}


func start() -> String:
	if busy:
		return "Bundle converter installation is already running."
	var py := find_system_python()
	if not bool(py.get("ok", false)):
		var err := str(py.get("error", "Python 3.10+ not found."))
		finished.emit({"ok": false, "error": err, "python_version": ""})
		return err
	if not sync_runtime_script():
		var err := "Could not stage converter script in user://forceorg-converter."
		finished.emit({"ok": false, "error": err, "python_version": str(py.get("version", ""))})
		return err
	var marker_abs := ProjectSettings.globalize_path(READY_MARKER)
	if FileAccess.file_exists(marker_abs):
		DirAccess.remove_absolute(marker_abs)
	_python_cmd = py
	_python_version = str(py.get("version", ""))
	_log_tail.clear()
	var venv_dir := converter_root().path_join("venv")
	var args := PackedStringArray()
	for arg: String in py.get("prefix", []):
		args.append(arg)
	args.append_array(["-m", "venv", venv_dir])
	if not _launch_step("venv", str(py.executable), args):
		var err := "Could not launch Python venv creation."
		finished.emit({"ok": false, "error": err, "python_version": _python_version})
		return err
	busy = true
	progress.emit("Creating isolated Python environment…")
	return ""


func cancel() -> void:
	if not busy:
		return
	_kill_active_process()
	busy = false
	_step = ""
	finished.emit({"ok": false, "error": "Bundle converter installation cancelled.", "cancelled": true, "python_version": _python_version})


func _launch_step(step_name: String, executable: String, args: PackedStringArray) -> bool:
	var launched: Dictionary = OS.execute_with_pipe(executable, args, false)
	if not launched.has("pid") or int(launched.get("pid", -1)) <= 0:
		return false
	_step = step_name
	_pid = int(launched.pid)
	_stdio = launched.get("stdio")
	_stderr = launched.get("stderr")
	return true


func _drain_pipes() -> void:
	for pipe: FileAccess in [_stdio, _stderr]:
		if pipe == null:
			continue
		var avail := pipe.get_length()
		if avail > 0:
			var chunk := pipe.get_buffer(mini(avail, 8192)).get_string_from_utf8()
			for line: String in chunk.split("\n", false):
				var trimmed := line.strip_edges()
				if not trimmed.is_empty():
					_log_tail.append(trimmed)
					if _log_tail.size() > 12:
						_log_tail.remove_at(0)


func _kill_active_process() -> void:
	if _pid > 0 and OS.is_process_running(_pid):
		OS.kill(_pid)
	_pid = -1
	if _stdio != null:
		_stdio.close()
		_stdio = null
	if _stderr != null:
		_stderr.close()
		_stderr = null


func _process(_delta: float) -> void:
	if not busy or _pid <= 0:
		return
	_drain_pipes()
	if OS.is_process_running(_pid):
		return
	var completed_pid := _pid
	var exit_code := OS.get_process_exit_code(completed_pid)
	_pid = -1
	if _stdio != null:
		_stdio.close()
		_stdio = null
	if _stderr != null:
		_stderr.close()
		_stderr = null
	if exit_code != 0:
		busy = false
		var detail := _log_tail[-1] if not _log_tail.is_empty() else "Check internet access and Python venv support."
		var failed_step := _step
		_step = ""
		finished.emit({
			"ok": false,
			"error": "Converter step '%s' failed (exit %d): %s" % [failed_step, exit_code, detail],
			"python_version": _python_version,
		})
		return
	if _step == "venv":
		var vpy := venv_python_path()
		var req := runtime_requirements_path()
		if not FileAccess.file_exists(vpy):
			busy = false
			_step = ""
			finished.emit({"ok": false, "error": "Python virtual environment did not produce a python binary.", "python_version": _python_version})
			return
		var pip_args := PackedStringArray(["-m", "pip", "install", "--disable-pip-version-check", "--no-input", "-r", req])
		if not _launch_step("pip", vpy, pip_args):
			busy = false
			_step = ""
			finished.emit({"ok": false, "error": "Could not start pip install inside converter venv.", "python_version": _python_version})
			return
		progress.emit("Installing UnityPy 1.25.4 into isolated environment (this takes ~30s)…")
	elif _step == "pip":
		var vpy := venv_python_path()
		var verify_args := PackedStringArray(["-c", "import UnityPy, PIL; print(UnityPy.__version__)"])
		if not _launch_step("verify", vpy, verify_args):
			busy = false
			_step = ""
			finished.emit({"ok": false, "error": "Could not verify UnityPy installation.", "python_version": _python_version})
			return
		progress.emit("Verifying UnityPy installation…")
	elif _step == "verify":
		var marker_abs := ProjectSettings.globalize_path(READY_MARKER)
		var unitypy_ver := _log_tail[-1] if not _log_tail.is_empty() else "1.25.4"
		var marker_file := FileAccess.open(marker_abs, FileAccess.WRITE)
		if marker_file == null:
			busy = false
			_step = ""
			finished.emit({"ok": false, "error": "Could not write converter installation marker.", "python_version": _python_version})
			return
		marker_file.store_string(JSON.stringify({
			"version": 1,
			"python": _python_version,
			"unitypy": unitypy_ver,
			"script_sha256": FileAccess.get_sha256(runtime_script_path()),
		}))
		marker_file.close()
		busy = false
		_step = ""
		finished.emit({"ok": true, "error": "", "python_version": _python_version, "unitypy": unitypy_ver})


func _exit_tree() -> void:
	_kill_active_process()
	busy = false
