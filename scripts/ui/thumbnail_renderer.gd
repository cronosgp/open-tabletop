class_name ThumbnailRenderer
extends Node
## Lazy offscreen SubViewport thumbnail baker for miniature previews (128x128 PNG).
## Purely visual presentation cache; never touches gameplay state or runs headless renders.

const THUMB_DIR := "user://model-thumbnails"
const THUMB_SIZE := 128
const MAX_QUEUE := 64

const TabletopLighting = preload("res://scripts/ui/tabletop_lighting.gd")

static var _memory_cache: Dictionary = {}

var _queue: Array[Dictionary] = []
var _queued_keys: Dictionary = {}
var _rendering := false
var _frame_cooldown := 0
var _viewport: SubViewport = null
var _stage: Node3D = null
var _camera: Camera3D = null


static func cache_key(variant_id: String, fingerprint: String = "") -> String:
	var raw := variant_id if fingerprint.is_empty() else (variant_id + "|" + fingerprint)
	return raw.sha256_text()


static func thumbnail_file_path(key: String) -> String:
	return ProjectSettings.globalize_path(THUMB_DIR).path_join(key + ".png")


static func load_cached_thumbnail(key: String) -> Texture2D:
	if key.is_empty():
		return null
	if _memory_cache.has(key):
		var ref: Variant = _memory_cache[key]
		if ref is WeakRef and ref.get_ref() is Texture2D:
			return ref.get_ref() as Texture2D
		_memory_cache.erase(key)
	var file_path := thumbnail_file_path(key)
	if not FileAccess.file_exists(file_path):
		return null
	var img := Image.load_from_file(file_path)
	if img == null or img.is_empty():
		return null
	var tex := ImageTexture.create_from_image(img)
	_remember_texture(key, tex)
	return tex


static func _remember_texture(key: String, tex: Texture2D) -> void:
	if _memory_cache.size() >= 256:
		for old_key: Variant in _memory_cache.keys():
			var ref: Variant = _memory_cache[old_key]
			if not ref is WeakRef or ref.get_ref() == null:
				_memory_cache.erase(old_key)
			if _memory_cache.size() < 192:
				break
	if _memory_cache.size() >= 256:
		_memory_cache.erase(_memory_cache.keys()[0])
	_memory_cache[key] = weakref(tex)


func request_thumbnail(key: String, builder: Callable, on_ready: Callable) -> Texture2D:
	var cached := load_cached_thumbnail(key)
	if cached != null:
		return cached
	if DisplayServer.get_name() == "headless" or not builder.is_valid():
		return null
	if _queued_keys.has(key):
		var entry: Dictionary = _queued_keys[key]
		var callbacks: Array = entry.callbacks
		if on_ready.is_valid():
			callbacks.append(on_ready)
		return null
	if _queue.size() >= MAX_QUEUE:
		return null
	var item := {"key": key, "builder": builder, "callbacks": [on_ready] if on_ready.is_valid() else []}
	_queued_keys[key] = item
	_queue.append(item)
	return null


func clear_queue() -> void:
	_queue.clear()
	_queued_keys.clear()


func _ensure_rig() -> bool:
	if _viewport != null and is_instance_valid(_viewport):
		return true
	if not is_inside_tree():
		return false
	_viewport = SubViewport.new()
	_viewport.name = "ThumbnailSubViewport"
	_viewport.size = Vector2i(THUMB_SIZE, THUMB_SIZE)
	_viewport.own_world_3d = true
	_viewport.transparent_bg = true
	_viewport.msaa_3d = Viewport.MSAA_4X
	_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_viewport)
	var rig_root := Node3D.new()
	_viewport.add_child(rig_root)
	TabletopLighting.configure_board_environment(rig_root, -1, Color(0.11, 0.14, 0.18, 0.0), 20.0, false)
	_camera = Camera3D.new()
	_camera.fov = 34.0
	_camera.near = 0.05
	_camera.far = 100.0
	rig_root.add_child(_camera)
	_stage = Node3D.new()
	rig_root.add_child(_stage)
	return true


func _process(_delta: float) -> void:
	if _rendering or _queue.is_empty():
		return
	if _frame_cooldown > 0:
		_frame_cooldown -= 1
		return
	if DisplayServer.get_name() == "headless" or not _ensure_rig():
		return
	var next_item: Dictionary = _queue.pop_front()
	_queued_keys.erase(str(next_item.get("key", "")))
	_render_item(next_item)


func _render_item(item: Dictionary) -> void:
	_rendering = true
	var key := str(item.get("key", ""))
	var builder: Callable = item.get("builder", Callable())
	if not builder.is_valid() or key.is_empty():
		_rendering = false
		return
	var visual: Variant = builder.call()
	if not (visual is Node3D) or not is_instance_valid(visual):
		_rendering = false
		return
	var node := visual as Node3D
	for old_child: Node in _stage.get_children():
		_stage.remove_child(old_child)
		old_child.free()
	_stage.add_child(node)
	_frame_camera_to_node(node)
	_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	if not is_instance_valid(self) or not is_instance_valid(_viewport):
		return
	var img := _viewport.get_texture().get_image()
	for old_child: Node in _stage.get_children():
		_stage.remove_child(old_child)
		old_child.free()
	if img != null and not img.is_empty():
		var dir := ProjectSettings.globalize_path(THUMB_DIR)
		if DirAccess.make_dir_recursive_absolute(dir) == OK:
			var file_path := thumbnail_file_path(key)
			if img.save_png(file_path) == OK:
				var tex := ImageTexture.create_from_image(img)
				_remember_texture(key, tex)
				for cb: Variant in item.get("callbacks", []):
					if cb is Callable and (cb as Callable).is_valid():
						(cb as Callable).call(tex)
	_frame_cooldown = 1
	_rendering = false


func _frame_camera_to_node(root: Node3D) -> void:
	var combined := AABB()
	var has_bounds := false
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var cur := stack.pop_back() as Node
		if cur is MeshInstance3D and (cur as MeshInstance3D).mesh != null:
			var world_xform := root.global_transform.inverse() * (cur as MeshInstance3D).global_transform
			var local_bounds: AABB = (cur as MeshInstance3D).mesh.get_aabb()
			var transformed := world_xform * local_bounds
			combined = transformed if not has_bounds else combined.merge(transformed)
			has_bounds = true
		for child: Node in cur.get_children():
			stack.append(child)
	if not has_bounds or combined.size.length() < 0.001:
		combined = AABB(Vector3(-0.5, 0.0, -0.5), Vector3(1.0, 1.5, 1.0))
	var center := combined.get_center()
	var radius := maxf(0.45, combined.size.length() * 0.5)
	var dist := (radius / sin(deg_to_rad(_camera.fov * 0.5))) * 1.12
	var dir := Vector3(0.55, 0.42, 0.72).normalized()
	_camera.position = center + dir * dist
	_camera.look_at(center, Vector3.UP)


func _exit_tree() -> void:
	clear_queue()
	if _viewport != null and is_instance_valid(_viewport):
		_viewport.queue_free()
	_viewport = null
