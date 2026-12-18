extends RefCounted
## Reusable 3D board primitives extracted from main.gd.
## Pure mesh/material construction with no match-state or UI dependencies.

static var _material_cache: Dictionary = {}
static var _box_mesh_cache: Dictionary = {}
static var _cyl_mesh_cache: Dictionary = {}
static var _oval_mesh_cache: Dictionary = {}
static var _rim_mesh_cache: Dictionary = {}


static func box_mesh(size: Vector3) -> BoxMesh:
	var key := "%d:%d:%d" % [roundi(size.x * 1000.0), roundi(size.y * 1000.0), roundi(size.z * 1000.0)]
	if _box_mesh_cache.has(key):
		return _box_mesh_cache[key] as BoxMesh
	var shape := BoxMesh.new()
	shape.size = size
	_box_mesh_cache[key] = shape
	return shape


static func cylinder_mesh(top_radius: float, bottom_radius: float, height: float) -> CylinderMesh:
	var key := "%d:%d:%d" % [roundi(top_radius * 1000.0), roundi(bottom_radius * 1000.0), roundi(height * 1000.0)]
	if _cyl_mesh_cache.has(key):
		return _cyl_mesh_cache[key] as CylinderMesh
	var shape := CylinderMesh.new()
	shape.top_radius = top_radius
	shape.bottom_radius = bottom_radius
	shape.height = height
	_cyl_mesh_cache[key] = shape
	return shape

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
	mesh.mesh = box_mesh(size)
	mesh.position = at
	mesh.material_override = material(color)
	if parent == null:
		host.add_child(mesh)
	else:
		parent.add_child(mesh)

static func add_batched_boxes(host: Node3D, boxes: Array[Dictionary], color: Color, parent: Node3D, cast_shadows: bool = false, custom_material: Material = null) -> void:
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
	mesh_instance.material_override = custom_material if custom_material != null else material(color)
	mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mesh_instance)

## Unscaled elliptical prism centered vertically at y=0 (major axis +X, minor axis +Z)
## so child HealthStatus labels and imported visuals never suffer non-uniform scaling.
static func oval_base_mesh(half_length: float, half_width: float, height: float, segments: int = 40) -> ArrayMesh:
	var key := "%d:%d:%d:%d" % [roundi(half_length * 1000.0), roundi(half_width * 1000.0), roundi(height * 1000.0), segments]
	if _oval_mesh_cache.has(key):
		return _oval_mesh_cache[key] as ArrayMesh
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hy := height * 0.5
	var top_center := Vector3(0.0, hy, 0.0)
	var bot_center := Vector3(0.0, -hy, 0.0)
	for i in range(segments):
		var a0 := float(i) * TAU / float(segments)
		var a1 := float(i + 1) * TAU / float(segments)
		var p0 := Vector2(cos(a0) * half_length, sin(a0) * half_width)
		var p1 := Vector2(cos(a1) * half_length, sin(a1) * half_width)
		# Top cap (+Y)
		st.set_normal(Vector3.UP)
		st.add_vertex(top_center)
		st.add_vertex(Vector3(p0.x, hy, p0.y))
		st.add_vertex(Vector3(p1.x, hy, p1.y))
		# Bottom cap (-Y)
		st.set_normal(Vector3.DOWN)
		st.add_vertex(bot_center)
		st.add_vertex(Vector3(p1.x, -hy, p1.y))
		st.add_vertex(Vector3(p0.x, -hy, p0.y))
		# Side quad
		var t := Vector2(p1.x - p0.x, p1.y - p0.y)
		var n2 := Vector2(t.y, -t.x).normalized()
		if n2.length_squared() <= 1e-8:
			n2 = Vector2(cos(a0), sin(a0))
		var side_n := Vector3(n2.x, 0.0, n2.y)
		st.set_normal(side_n)
		st.add_vertex(Vector3(p0.x, hy, p0.y))
		st.add_vertex(Vector3(p0.x, -hy, p0.y))
		st.add_vertex(Vector3(p1.x, -hy, p1.y))
		st.set_normal(side_n)
		st.add_vertex(Vector3(p0.x, hy, p0.y))
		st.add_vertex(Vector3(p1.x, -hy, p1.y))
		st.add_vertex(Vector3(p1.x, hy, p1.y))
	var committed := st.commit()
	_oval_mesh_cache[key] = committed
	return committed


## Lightweight hollow rim band placed around an imported miniature's base edge
## to distinguish Sergeants and special-weapon bearers without altering gameplay bases.
static func role_rim_mesh(shape_kind: String, radius: float, hl: float, hw: float, band_width: float = 0.055, height: float = 0.055, segments: int = 40) -> ArrayMesh:
	var key := "%s:%d:%d:%d:%d:%d" % [shape_kind, roundi(radius * 1000.0), roundi(hl * 1000.0), roundi(hw * 1000.0), roundi(band_width * 1000.0), roundi(height * 1000.0)]
	if _rim_mesh_cache.has(key):
		return _rim_mesh_cache[key] as ArrayMesh
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var y_bot := -height * 0.5
	var y_top := height * 0.5
	if shape_kind == "hull":
		var in_x := maxf(0.1, hl) + 0.008
		var in_z := maxf(0.1, hw) + 0.008
		var out_x := in_x + band_width
		var out_z := in_z + band_width
		var inner := [Vector2(-in_x, -in_z), Vector2(in_x, -in_z), Vector2(in_x, in_z), Vector2(-in_x, in_z)]
		var outer := [Vector2(-out_x, -out_z), Vector2(out_x, -out_z), Vector2(out_x, out_z), Vector2(-out_x, out_z)]
		for i in range(4):
			var j := (i + 1) % 4
			_add_rim_quad(st, inner[i], inner[j], outer[i], outer[j], y_bot, y_top)
	else:
		var rx := (hl if shape_kind == "oval" else radius) + 0.008
		var rz := (hw if shape_kind == "oval" else radius) + 0.008
		var rx_out := rx + band_width
		var rz_out := rz + band_width
		for i in range(segments):
			var a0 := float(i) * TAU / float(segments)
			var a1 := float(i + 1) * TAU / float(segments)
			var p0_in := Vector2(cos(a0) * rx, sin(a0) * rz)
			var p1_in := Vector2(cos(a1) * rx, sin(a1) * rz)
			var p0_out := Vector2(cos(a0) * rx_out, sin(a0) * rz_out)
			var p1_out := Vector2(cos(a1) * rx_out, sin(a1) * rz_out)
			_add_rim_quad(st, p0_in, p1_in, p0_out, p1_out, y_bot, y_top)
	var committed := st.commit()
	_rim_mesh_cache[key] = committed
	return committed


static func _add_rim_quad(st: SurfaceTool, i0: Vector2, i1: Vector2, o0: Vector2, o1: Vector2, y_bot: float, y_top: float) -> void:
	# Top ring face
	st.set_normal(Vector3.UP)
	st.add_vertex(Vector3(i0.x, y_top, i0.y))
	st.add_vertex(Vector3(o0.x, y_top, o0.y))
	st.add_vertex(Vector3(o1.x, y_top, o1.y))
	st.add_vertex(Vector3(i0.x, y_top, i0.y))
	st.add_vertex(Vector3(o1.x, y_top, o1.y))
	st.add_vertex(Vector3(i1.x, y_top, i1.y))
	# Outer side wall
	var edge := o1 - o0
	var n2 := Vector2(edge.y, -edge.x).normalized()
	if n2.length_squared() <= 1e-8:
		n2 = o0.normalized()
	st.set_normal(Vector3(n2.x, 0.0, n2.y))
	st.add_vertex(Vector3(o0.x, y_top, o0.y))
	st.add_vertex(Vector3(o0.x, y_bot, o0.y))
	st.add_vertex(Vector3(o1.x, y_bot, o1.y))
	st.add_vertex(Vector3(o0.x, y_top, o0.y))
	st.add_vertex(Vector3(o1.x, y_bot, o1.y))
	st.add_vertex(Vector3(o1.x, y_top, o1.y))
