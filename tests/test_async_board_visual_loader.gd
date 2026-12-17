extends SceneTree
## Workstream 1 loader checks: deduplication, generation cancellation,
## staggered per-frame attachment budget, headless sync fallback and shutdown.

const Loader = preload("res://scripts/ui/async_board_visual_loader.gd")
const LocalModels = preload("res://scripts/local_models.gd")

class FakePanel:
	extends Node
	var mappings: Dictionary = {}
	var variant_mappings: Dictionary = {}
	var variant_cache: Dictionary = {}
	var cache: Dictionary = {}
	func visual_family_for(_identity: Variant, _definition: String, _slot: int = 0, _allow: bool = true) -> String:
		return "family-a"
	func has_user_linked_mapping(_definition: String) -> bool:
		return false
	func prefers_builtin(_definition: String) -> bool:
		return false
	func automatic_variants_for(_definition: String, _slot: int, _family: String = "") -> Array[String]:
		return []
	func visual_variant_status(_identity: String, _definition: String = "") -> Dictionary:
		return {"state": "ready", "reason": ""}
	func visual_default_status(_definition: String) -> Dictionary:
		return {"state": "ready", "reason": ""}
	func visual_matching_mode() -> String:
		return "cohesive_squad"

class FakeHost:
	extends Node
	var state: Dictionary = {"units": {}, "squads": {}}
	var pieces: Dictionary = {}
	var model_imports: FakePanel
	var async_visual_loading_enabled := true
	var async_board_visual_loader: Node = null
	var readiness_updates := 0
	func _local_unit_appearance_index(_model_id: int) -> int:
		return 0
	func _local_visual_loadout_signature(_unit: Dictionary) -> String:
		return "loadout-signature"
	func _local_model_visual_override(_model_id: int, _appearance_index: int) -> String:
		return ""
	func _local_unit_visual_variant(_model_id: int, _appearance_index: int) -> String:
		return "variant-a"
	func _local_palette_variant(_model_id: int, _appearance_index: int) -> String:
		return ""
	func _local_equipment_visual_variants(_model_id: int, _appearance_index: int) -> Array[String]:
		return []
	func _update_lan_visual_readiness() -> void:
		readiness_updates += 1

var failures := 0
var _asset_load_calls := 0
var _asset_mutex := Mutex.new()
var _attach_count := 0
var _attach_per_frame: Dictionary = {}

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error("ASYNC VISUAL LOADER: " + message)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func _fake_asset_loader(_mapping: Dictionary) -> Dictionary:
	_asset_mutex.lock()
	_asset_load_calls += 1
	_asset_mutex.unlock()
	return {
		"error": "",
		"fingerprint": "fp-a",
		"texture_fingerprint": "tf-a",
		"bounds": AABB(Vector3(-0.5, 0, -0.5), Vector3(1, 1, 1)),
		"source_pose": false,
	}

func _record_attach(_model_id: int, _appearance_index: int) -> void:
	_attach_count += 1
	var frame := Engine.get_process_frames()
	_attach_per_frame[frame] = int(_attach_per_frame.get(frame, 0)) + 1

func _asset_calls() -> int:
	_asset_mutex.lock()
	var value := _asset_load_calls
	_asset_mutex.unlock()
	return value

func _make_host(model_ids: Array[int]) -> FakeHost:
	var host := FakeHost.new()
	var panel := FakePanel.new()
	panel.name = "FakePanel"
	var mapping := {"definition": "def-a", "definitions": ["def-a"], "path": "fake.obj", "texture": "", "normal": "", "fingerprint": "fp-a", "texture_fingerprint": "tf-a"}
	panel.mappings["def-a"] = mapping.duplicate(true)
	panel.variant_mappings["variant-a"] = mapping.duplicate(true)
	host.model_imports = panel
	host.add_child(panel)
	for model_id: int in model_ids:
		host.state.units[model_id] = {"definition_id": "def-a", "squad": model_id, "owner": 1}
		host.pieces[model_id] = true
	root.add_child(host)
	return host

func _make_loader(host: FakeHost) -> Node:
	var loader: Node = Loader.new()
	loader.host = host
	loader.force_async_for_tests = true
	loader.test_asset_loader = Callable(self, "_fake_asset_loader")
	loader.test_attach = Callable(self, "_record_attach")
	host.add_child(loader)
	host.async_board_visual_loader = loader
	return loader

func _jobs(model_ids: Array[int]) -> Array:
	var jobs: Array = []
	for model_id: int in model_ids:
		jobs.append({"model_id": model_id, "appearance_index": 0})
	return jobs

func _wait_inactive(loader: Node, timeout: float = 8.0) -> bool:
	var deadline := Time.get_ticks_msec() + int(timeout * 1000.0)
	while Time.get_ticks_msec() < deadline:
		if not bool(loader.progress().get("active", false)):
			return true
		await create_timer(0.02).timeout
	return false

func run() -> void:
	# Headless guard: windowed async only unless explicitly forced.
	_asset_load_calls = 0
	_attach_count = 0
	_attach_per_frame.clear()
	var host := _make_host([10, 11, 12, 13, 14, 15])
	check(not Loader.should_use_async(host), "Headless/DisplayServer fallback keeps synchronous path by default")
	host.async_visual_loading_enabled = false
	check(not Loader.should_use_async(host), "async_visual_loading_enabled=false disables async path")
	host.async_visual_loading_enabled = true
	var loader := _make_loader(host)

	# Dedup: 6 models sharing one mapping -> one worker asset load, 6 attachments.
	loader.begin_batch(_jobs([10, 11, 12, 13, 14, 15]))
	check(bool(loader.progress().get("active", false)) and int(loader.progress().get("total", 0)) == 6, "Begin batch reports 6 pending models")
	check(await _wait_inactive(loader), "Async batch completes")
	var progress: Dictionary = loader.progress()
	check(int(progress.get("completed", 0)) == 6 and int(progress.get("pending", 0)) == 0, "Progress reports 6/6 attached: %s" % str(progress))
	check(_asset_calls() == 1, "Identical mapping assets deduplicated to one worker load (got %d)" % _asset_calls())
	check(_attach_count == 6, "All 6 model visuals attached once (got %d)" % _attach_count)
	check(host.model_imports.variant_cache.has("variant-a") and host.model_imports.cache.has("def-a"), "Finalized asset injected into variant and default caches")
	check(host.readiness_updates >= 1, "Batch completion updates LAN visual readiness")
	var max_per_frame := 0
	for frame_key: Variant in _attach_per_frame:
		max_per_frame = maxi(max_per_frame, int(_attach_per_frame[frame_key]))
	check(max_per_frame <= 4, "At most MAX_ATTACH_PER_FRAME=4 attachments per frame (got %d)" % max_per_frame)

	# Generation cancellation: superseded batch must not attach stale jobs.
	_attach_count = 0
	_attach_per_frame.clear()
	var generation_before := int(loader.progress().get("generation", 0))
	loader.begin_batch(_jobs([10, 11, 12, 13, 14, 15]))
	loader.begin_batch(_jobs([10, 11]))
	check(int(loader.progress().get("generation", 0)) > generation_before, "New batch stamps a newer generation")
	check(await _wait_inactive(loader), "Superseding batch completes")
	check(int(loader.progress().get("total", 0)) == 2 and int(loader.progress().get("completed", 0)) == 2, "Only current generation models are queued/attached")
	check(_attach_count == 2, "Stale generation jobs were discarded (attachments=%d)" % _attach_count)

	# Cancel and clean shutdown.
	_attach_count = 0
	loader.begin_batch(_jobs([10, 11, 12, 13, 14, 15]))
	loader.cancel_all()
	check(not bool(loader.progress().get("active", false)) and int(loader.progress().get("total", 0)) == 0, "cancel_all clears the active queue")
	await process_frame
	await process_frame
	check(_attach_count == 0, "cancel_all prevents any post-cancel attachments")

	# A fresh loader can be freed while idle without leaking active work.
	var loader2 := _make_loader(host)
	loader2.force_async_for_tests = true
	loader2.begin_batch(_jobs([10, 11]))
	loader2.cancel_all()
	loader2.queue_free()
	await process_frame
	check(not is_instance_valid(loader2), "Loader frees cleanly after cancel_all")

	loader.queue_free()
	host.queue_free()
	await process_frame
	print("Async visual loader checks: %d failures" % failures)
	quit(0 if failures == 0 else 1)
