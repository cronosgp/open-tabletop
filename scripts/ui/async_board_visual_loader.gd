extends Node
## Generation-stamped asynchronous loader for local miniature visuals on the
## live board. Match start spawns bases and procedural silhouettes immediately;
## raw mesh/texture/baked-cache work runs on WorkerThreadPool tasks and the
## main thread streams finalize/attach work under a small per-frame budget.
##
## Headless runs keep the deterministic synchronous path unless a test forces
## async mode explicitly via `force_async_for_tests`.

signal completed(generation: int)

const LocalModels = preload("res://scripts/local_models.gd")
const MainScreenFlow = preload("res://scripts/ui/main_screen_flow.gd")

const MAX_ATTACH_PER_FRAME := 4
const MAX_FINALIZE_PER_FRAME := 2
const FRAME_BUDGET_USEC := 4000
const MAX_CONCURRENT_WORKERS := 4

var host: Node
var force_async_for_tests := false
var generation := 0

var _active := false
var _model_jobs: Array[Dictionary] = []
var _pending_attach: Array[Dictionary] = []
var _asset_jobs: Dictionary = {}
var _asset_order: Array[String] = []
var _active_tasks: Dictionary = {}
var _worker_results: Dictionary = {}
var _result_mutex := Mutex.new()
var _token_counter := 0
var _total := 0
var _completed := 0
var _assets_total := 0
var _assets_completed := 0
var _badge_layer: CanvasLayer
var _badge: Label
## Test hooks: override asset loading / attachment without touching the scene.
var test_asset_loader: Callable = Callable()
var test_attach: Callable = Callable()

static func should_use_async(host_node: Node) -> bool:
	if host_node == null:
		return false
	if bool(host_node.get("async_visual_loading_enabled") == false):
		return false
	if host_node.get("model_imports") == null:
		return false
	return DisplayServer.get_name() != "headless"

func max_workers() -> int:
	if OS.get_processor_count() <= 1:
		return 1
	return maxi(1, mini(MAX_CONCURRENT_WORKERS, OS.get_processor_count() - 1))

func _as_array(value: Variant) -> Array:
	if value is Array:
		var result: Array = value
		return result
	return []

func _as_dictionary(value: Variant) -> Dictionary:
	if value is Dictionary:
		var result: Dictionary = value
		return result
	return {}

func _panel_node() -> Node:
	if not is_instance_valid(host):
		return null
	var value: Variant = host.get("model_imports")
	if value is Node:
		var node: Node = value
		return node
	return null

func _panel_dictionary(panel: Node, property: String) -> Dictionary:
	if panel == null:
		return {}
	return _as_dictionary(panel.get(property))

func begin_batch(jobs: Array) -> void:
	cancel_all()
	generation += 1
	_model_jobs.clear()
	_pending_attach.clear()
	_asset_jobs.clear()
	_asset_order.clear()
	_worker_results.clear()
	_active_tasks.clear()
	_total = jobs.size()
	_completed = 0
	_assets_total = 0
	_assets_completed = 0
	if _total <= 0:
		_active = false
		return
	var panel_node: Node = _panel_node()
	if panel_node == null:
		_active = false
		return
	var variant_mappings: Dictionary = _panel_dictionary(panel_node, "variant_mappings")
	var default_mappings: Dictionary = _panel_dictionary(panel_node, "mappings")
	for raw_job: Variant in jobs:
		if not raw_job is Dictionary:
			continue
		var job_input: Dictionary = raw_job
		var model_id := int(job_input.get("model_id", -1))
		var appearance_index := int(job_input.get("appearance_index", -2))
		if model_id < 0:
			continue
		var request: Dictionary = MainScreenFlow.resolve_visual_request(host, model_id, appearance_index)
		if request.is_empty():
			# Let the synchronous path decide (missing model/piece state).
			_pending_attach.append({
				"model_id": model_id,
				"appearance_index": appearance_index,
				"request": {},
				"asset_keys": [],
			})
			continue
		var asset_keys: Array[String] = []
		var fetch_ids: Array = _as_array(request.get("variant_fetch_ids", []))
		for identity_value: Variant in fetch_ids:
			var identity := str(identity_value)
			var mapping_value: Variant = variant_mappings.get(identity, null)
			if not mapping_value is Dictionary:
				continue
			var mapping_dict: Dictionary = mapping_value
			var key := _register_asset_job(mapping_dict, {"cache": "variant", "id": identity})
			if key not in asset_keys:
				asset_keys.append(key)
		var default_definition := str(request.get("default_fetch_definition", ""))
		if not default_definition.is_empty():
			var default_mapping: Variant = default_mappings.get(default_definition, null)
			if default_mapping is Dictionary:
				var default_dict: Dictionary = default_mapping
				var key := _register_asset_job(default_dict, {"cache": "default", "id": default_definition})
				if key not in asset_keys:
					asset_keys.append(key)
		_pending_attach.append({
			"model_id": model_id,
			"appearance_index": appearance_index,
			"request": request,
			"asset_keys": asset_keys,
		})
	_assets_total = _asset_jobs.size()
	_active = not _pending_attach.is_empty()
	if _active:
		_ensure_badge()
		_update_badge()
	else:
		_hide_badge()
		completed.emit(generation)

func _mapping_asset_key(mapping: Dictionary) -> String:
	return LocalModels.baked_mapping_key(mapping)

func _register_asset_job(mapping: Dictionary, consumer: Dictionary) -> String:
	var key := _mapping_asset_key(mapping)
	var job_value: Variant = _asset_jobs.get(key, null)
	if job_value is Dictionary:
		var job: Dictionary = job_value
		var consumers: Array = _as_array(job.get("consumers", []))
		# Deduplicate identical cache consumers across models sharing a sculpt.
		var consumer_cache := str(consumer.get("cache", ""))
		var consumer_id := str(consumer.get("id", ""))
		for existing_value: Variant in consumers:
			if existing_value is Dictionary:
				var existing: Dictionary = existing_value
				if str(existing.get("cache", "")) == consumer_cache and str(existing.get("id", "")) == consumer_id:
					return key
		consumers.append(consumer)
		job["consumers"] = consumers
		return key
	_asset_jobs[key] = {
		"key": key,
		"mapping": mapping.duplicate(true),
		"consumers": [consumer],
		"state": "queued",
		"task_id": -1,
		"token": -1,
		"from_baked": false,
		"manifest": {},
		"scn_res_path": "",
		"result": {},
	}
	_asset_order.append(key)
	return key

func progress() -> Dictionary:
	var pending := maxi(0, _total - _completed)
	return {
		"pending": pending,
		"completed": _completed,
		"total": _total,
		"active": _active,
		"assets_pending": maxi(0, _assets_total - _assets_completed),
		"assets_completed": _assets_completed,
		"assets_total": _assets_total,
		"generation": generation,
	}

func cancel_all() -> void:
	generation += 1
	for token: Variant in _active_tasks.keys():
		var meta: Dictionary = _active_tasks[token]
		var task_id := int(meta.get("task_id", -1))
		if task_id >= 0:
			WorkerThreadPool.wait_for_task_completion(task_id)
	_active_tasks.clear()
	_result_mutex.lock()
	_worker_results.clear()
	_result_mutex.unlock()
	_model_jobs.clear()
	_pending_attach.clear()
	_asset_jobs.clear()
	_asset_order.clear()
	_total = 0
	_completed = 0
	_assets_total = 0
	_assets_completed = 0
	_active = false
	_hide_badge()

func _exit_tree() -> void:
	cancel_all()

func _process(_delta: float) -> void:
	if not _active:
		return
	if not is_instance_valid(host):
		cancel_all()
		return
	_poll_worker_tasks()
	_poll_threaded_loads()
	_fill_worker_slots()
	_process_finalize_jobs()
	_attach_ready_models()
	_update_badge()
	if _pending_attach.is_empty() and _all_asset_jobs_done():
		_finish_batch()

func _all_asset_jobs_done() -> bool:
	for key: String in _asset_order:
		var job: Dictionary = _asset_jobs.get(key, {})
		if str(job.get("state", "")) != "done":
			return false
	return true

func _finish_batch() -> void:
	_active = false
	_hide_badge()
	if is_instance_valid(host) and host.has_method("_update_lan_visual_readiness"):
		host.call("_update_lan_visual_readiness")
	completed.emit(generation)

func _fill_worker_slots() -> void:
	var limit := max_workers()
	while _active_tasks.size() < limit:
		var started := false
		for key: String in _asset_order:
			var job: Dictionary = _asset_jobs[key]
			var state := str(job.get("state", ""))
			if state == "queued":
				_start_worker_task(key, job, "verify")
				started = true
				break
		if started:
			continue
		for key: String in _asset_order:
			var job: Dictionary = _asset_jobs[key]
			if str(job.get("state", "")) == "load_queued":
				_start_worker_task(key, job, "load")
				started = true
				break
		if not started:
			break

func _start_worker_task(key: String, job: Dictionary, mode: String) -> void:
	_token_counter += 1
	var token := _token_counter
	job["token"] = token
	job["state"] = mode + "_running"
	var mapping_value: Variant = job.get("mapping", {})
	var mapping_copy: Dictionary = {}
	if mapping_value is Dictionary:
		var mapping_dict: Dictionary = mapping_value
		mapping_copy = mapping_dict.duplicate(true)
	var callable := Callable(self, "_worker_task").bind(token, mode, mapping_copy)
	var task_id := WorkerThreadPool.add_task(callable, false, "BoardVisual_" + mode)
	if task_id < 0:
		job["state"] = "load_queued" if mode == "verify" else "queued"
		return
	job["task_id"] = task_id
	_active_tasks[token] = {"task_id": task_id, "job_key": key, "mode": mode, "generation": generation}

func _worker_task(token: int, mode: String, mapping: Dictionary) -> void:
	var result: Dictionary
	if mode == "verify":
		result = LocalModels.verify_baked_manifest(mapping)
	else:
		if test_asset_loader.is_valid():
			var loaded: Variant = test_asset_loader.call(mapping)
			result = loaded if loaded is Dictionary else {"error": "Invalid test asset result."}
		else:
			result = LocalModels.load_mapping_asset_for_worker(mapping)
	_result_mutex.lock()
	_worker_results[token] = result
	_result_mutex.unlock()

func _poll_worker_tasks() -> void:
	var finished_tokens: Array = []
	for token: Variant in _active_tasks.keys():
		var meta: Dictionary = _active_tasks[token]
		var task_id := int(meta.get("task_id", -1))
		if task_id < 0 or not WorkerThreadPool.is_task_completed(task_id):
			continue
		finished_tokens.append(token)
	for token: Variant in finished_tokens:
		var meta: Dictionary = _active_tasks[token]
		var task_id := int(meta.get("task_id", -1))
		if task_id >= 0:
			WorkerThreadPool.wait_for_task_completion(task_id)
		_active_tasks.erase(token)
		if int(meta.get("generation", -1)) != generation:
			continue
		_result_mutex.lock()
		var result: Variant = _worker_results.get(token, null)
		_worker_results.erase(token)
		_result_mutex.unlock()
		var key := str(meta.get("job_key", ""))
		var job_value: Variant = _asset_jobs.get(key, null)
		if not job_value is Dictionary:
			continue
		var job: Dictionary = job_value
		var mode := str(meta.get("mode", ""))
		var result_dict: Dictionary = {}
		if result is Dictionary:
			result_dict = result
		elif mode != "verify":
			result_dict = {"error": "Local model loading returned an invalid result."}
		if mode == "verify":
			_handle_verify_result(job, result_dict)
		else:
			_handle_load_result(job, result_dict)

func _handle_verify_result(job: Dictionary, verification: Dictionary) -> void:
	if bool(verification.get("valid", false)):
		job["from_baked"] = true
		job["manifest"] = verification.get("manifest", {})
		job["scn_res_path"] = str(verification.get("scn_res_path", ""))
		var err := ResourceLoader.load_threaded_request(str(job["scn_res_path"]), "PackedScene", true)
		if err == OK:
			job["task_id"] = -1
			job["state"] = "threaded_request"
			return
	job["task_id"] = -1
	job["state"] = "load_queued"

func _handle_load_result(job: Dictionary, asset: Dictionary) -> void:
	job["task_id"] = -1
	job["result"] = asset
	job["state"] = "finalize"

func _poll_threaded_loads() -> void:
	for key: String in _asset_order:
		var job: Dictionary = _asset_jobs[key]
		if str(job.get("state", "")) != "threaded_request":
			continue
		var path := str(job.get("scn_res_path", ""))
		var status := ResourceLoader.load_threaded_get_status(path)
		if status == ResourceLoader.THREAD_LOAD_LOADED:
			var packed := ResourceLoader.load_threaded_get(path) as PackedScene
			var asset := LocalModels.baked_asset_from_scene(job.get("mapping", {}), job.get("manifest", {}), packed)
			if asset.is_empty():
				job["from_baked"] = false
				job["state"] = "load_queued"
			else:
				job["result"] = asset
				job["state"] = "finalize"
		elif status == ResourceLoader.THREAD_LOAD_FAILED or status == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			job["from_baked"] = false
			job["state"] = "load_queued"

func _process_finalize_jobs() -> void:
	var finalized := 0
	var panel: Node = _panel_node()
	for key: String in _asset_order:
		if finalized >= MAX_FINALIZE_PER_FRAME:
			break
		var job: Dictionary = _asset_jobs[key]
		if str(job.get("state", "")) != "finalize":
			continue
		var asset: Dictionary = job.get("result", {})
		if not str(asset.get("error", "")).is_empty():
			# Keep the error cached exactly like the synchronous loader path.
			_inject_asset(job, panel, asset)
			job["state"] = "done"
			_assets_completed += 1
			finalized += 1
			continue
		asset = LocalModels.finalize_pending_textures(asset)
		if str(asset.get("error", "")).is_empty() and not bool(job.get("from_baked", false)):
			var mapping: Dictionary = job.get("mapping", {})
			var expected_fp := str(mapping.get("fingerprint", ""))
			if expected_fp.is_empty() or str(asset.get("fingerprint", "")) == expected_fp:
				LocalModels.save_baked_mapping_asset(mapping, asset)
		job["result"] = asset
		_inject_asset(job, panel, asset)
		job["state"] = "done"
		_assets_completed += 1
		finalized += 1

func _inject_asset(job: Dictionary, panel: Node, asset: Dictionary) -> void:
	if panel == null:
		return
	var consumers: Array = _as_array(job.get("consumers", []))
	for consumer_var: Variant in consumers:
		if not consumer_var is Dictionary:
			continue
		var consumer: Dictionary = consumer_var
		var cache_kind := str(consumer.get("cache", ""))
		var id := str(consumer.get("id", ""))
		if cache_kind == "variant":
			var variant_cache_value: Variant = panel.get("variant_cache")
			if variant_cache_value is Dictionary:
				var variant_cache: Dictionary = variant_cache_value
				variant_cache[id] = asset
		elif cache_kind == "default":
			var cache_value: Variant = panel.get("cache")
			if cache_value is Dictionary:
				var default_cache: Dictionary = cache_value
				default_cache[id] = asset

func _model_assets_ready(model_job: Dictionary) -> bool:
	var asset_keys: Array = _as_array(model_job.get("asset_keys", []))
	for key_value: Variant in asset_keys:
		var key := str(key_value)
		var job_value: Variant = _asset_jobs.get(key, null)
		if not job_value is Dictionary:
			return false
		var job: Dictionary = job_value
		if str(job.get("state", "")) != "done":
			return false
	return true

func _attach_ready_models() -> void:
	var attached := 0
	var started_usec := Time.get_ticks_usec()
	var index := 0
	while index < _pending_attach.size():
		if attached >= MAX_ATTACH_PER_FRAME:
			break
		if attached > 0 and Time.get_ticks_usec() - started_usec >= FRAME_BUDGET_USEC:
			break
		var model_job: Dictionary = _pending_attach[index]
		if not _model_assets_ready(model_job):
			index += 1
			continue
		_pending_attach.remove_at(index)
		_completed += 1
		attached += 1
		if not is_instance_valid(host):
			continue
		var model_id := int(model_job.get("model_id", -1))
		var appearance_index := int(model_job.get("appearance_index", -2))
		var pieces_value: Variant = host.get("pieces")
		if pieces_value is Dictionary:
			var pieces: Dictionary = pieces_value
			if not pieces.has(model_id):
				continue
		if test_attach.is_valid():
			test_attach.call(model_id, appearance_index)
		elif host.has_method("_sync_local_model_visual"):
			host.call("_sync_local_model_visual", model_id, appearance_index)

func _ensure_badge() -> void:
	if _badge_layer != null and is_instance_valid(_badge_layer):
		return
	if not is_inside_tree():
		return
	_badge_layer = CanvasLayer.new()
	_badge_layer.name = "BoardVisualLoadingLayer"
	_badge_layer.layer = 18
	add_child(_badge_layer)
	_badge = Label.new()
	_badge.name = "BoardVisualLoadingBadge"
	_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_badge.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_badge.offset_left = -180.0
	_badge.offset_right = 180.0
	_badge.offset_top = -54.0
	_badge.offset_bottom = -28.0
	_badge.add_theme_font_size_override("font_size", 14)
	_badge.add_theme_color_override("font_color", Color("cbd5dc"))
	_badge.add_theme_color_override("font_outline_color", Color("10161b"))
	_badge.add_theme_constant_override("outline_size", 6)
	_badge_layer.add_child(_badge)

func _update_badge() -> void:
	if _badge == null or not is_instance_valid(_badge):
		return
	_badge.text = "Loading miniatures: %d/%d…" % [_completed, _total]
	_badge.visible = _active

func _hide_badge() -> void:
	if _badge != null and is_instance_valid(_badge):
		_badge.visible = false
