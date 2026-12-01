extends RefCounted
## Reusable 3D board primitives extracted from main.gd.
## Pure mesh/material construction with no match-state or UI dependencies.

static var _material_cache: Dictionary = {}

static func material(color: Color) -> StandardMaterial3D:
	var key := color.to_rgba32()
	if _material_cache.has(key):
		return _material_cache[key]
	var result := StandardMaterial3D.new()
	result.albedo_color = color
	result.roughness = 0.85
	_material_cache[key] = result
	return result

static func box(host: Node3D, size: Vector3, at: Vector3, color: Color, parent: Node3D = null) -> void:
	var mesh := MeshInstance3D.new()
	var shape := BoxMesh.new()
	shape.size = size
	mesh.mesh = shape
	mesh.position = at
	mesh.material_override = material(color)
	if parent == null:
		host.add_child(mesh)
	else:
		parent.add_child(mesh)

static func add_batched_boxes(host: Node3D, boxes: Array[Dictionary], color: Color, parent: Node3D) -> void:
	if boxes.is_empty(): return
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for entry: Dictionary in boxes:
		var box_size: Vector3 = entry.size
		var at: Vector3 = entry.at
		var hx := box_size.x * 0.5
		var hy := box_size.y * 0.5
		var hz := box_size.z * 0.5
		var min_p := at - Vector3(hx, hy, hz)
		var max_p := at + Vector3(hx, hy, hz)
		# Top (+Y)
		st.set_normal(Vector3.UP)
		st.add_vertex(Vector3(min_p.x, max_p.y, min_p.z))
		st.add_vertex(Vector3(max_p.x, max_p.y, min_p.z))
		st.add_vertex(Vector3(max_p.x, max_p.y, max_p.z))
		st.add_vertex(Vector3(min_p.x, max_p.y, min_p.z))
		st.add_vertex(Vector3(max_p.x, max_p.y, max_p.z))
		st.add_vertex(Vector3(min_p.x, max_p.y, max_p.z))
		# Sides (front/back/left/right) for thin elevation legibility
		st.set_normal(Vector3.FORWARD)
		st.add_vertex(Vector3(max_p.x, min_p.y, min_p.z))
		st.add_vertex(Vector3(min_p.x, min_p.y, min_p.z))
		st.add_vertex(Vector3(min_p.x, max_p.y, min_p.z))
		st.add_vertex(Vector3(max_p.x, min_p.y, min_p.z))
		st.add_vertex(Vector3(min_p.x, max_p.y, min_p.z))
		st.add_vertex(Vector3(max_p.x, max_p.y, min_p.z))
		st.set_normal(Vector3.BACK)
		st.add_vertex(Vector3(min_p.x, min_p.y, max_p.z))
		st.add_vertex(Vector3(max_p.x, min_p.y, max_p.z))
		st.add_vertex(Vector3(max_p.x, max_p.y, max_p.z))
		st.add_vertex(Vector3(min_p.x, min_p.y, max_p.z))
		st.add_vertex(Vector3(max_p.x, max_p.y, max_p.z))
		st.add_vertex(Vector3(min_p.x, max_p.y, max_p.z))
		st.set_normal(Vector3.LEFT)
		st.add_vertex(Vector3(min_p.x, min_p.y, min_p.z))
		st.add_vertex(Vector3(min_p.x, min_p.y, max_p.z))
		st.add_vertex(Vector3(min_p.x, max_p.y, max_p.z))
		st.add_vertex(Vector3(min_p.x, min_p.y, min_p.z))
		st.add_vertex(Vector3(min_p.x, max_p.y, max_p.z))
		st.add_vertex(Vector3(min_p.x, max_p.y, min_p.z))
		st.set_normal(Vector3.RIGHT)
		st.add_vertex(Vector3(max_p.x, min_p.y, max_p.z))
		st.add_vertex(Vector3(max_p.x, min_p.y, min_p.z))
		st.add_vertex(Vector3(max_p.x, max_p.y, min_p.z))
		st.add_vertex(Vector3(max_p.x, min_p.y, max_p.z))
		st.add_vertex(Vector3(max_p.x, max_p.y, min_p.z))
		st.add_vertex(Vector3(max_p.x, max_p.y, max_p.z))
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.mesh = st.commit()
	mesh_instance.material_override = material(color)
	mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mesh_instance)
