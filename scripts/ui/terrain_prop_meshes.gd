extends RefCounted
## Cached procedural 3D architectural meshes for terrain walls, obstacles,
## all 19 decorative visual_prop kinds, and diegetic objective/mission markers.
## Purely visual; never alters gameplay footprints or battlefield_rules_hash.

const BoardPrimitives = preload("res://scripts/ui/board_primitives.gd")
const TerrainMaterials = preload("res://scripts/ui/terrain_materials.gd")

static var _mesh_cache: Dictionary = {}


static func _deterministic_hash(text: String) -> int:
	var h := 2166136261
	for i in range(text.length()):
		h = int((h ^ text.unicode_at(i)) * 16777619) & 0x7fffffff
	return h


static func _seeded_unit(seed_val: int, salt: int) -> float:
	var x := int((seed_val + salt * 7919) * 2654435761) & 0x7fffffff
	return float(x % 10000) / 10000.0


static func _add_mesh(parent: Node3D, mesh: Mesh, pos: Vector3, rot_y: float, mat: Material, shadows: bool = true) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.rotation.y = rot_y
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


static func _tapered_prism_mesh(bottom_x: float, bottom_z: float, top_x: float, top_z: float, height: float) -> ArrayMesh:
	var key := "tp:%d:%d:%d:%d:%d" % [roundi(bottom_x * 1000.0), roundi(bottom_z * 1000.0), roundi(top_x * 1000.0), roundi(top_z * 1000.0), roundi(height * 1000.0)]
	if _mesh_cache.has(key):
		var cached: Variant = _mesh_cache[key]
		if cached is ArrayMesh:
			var typed_mesh: ArrayMesh = cached
			return typed_mesh
	var bhw := bottom_x * 0.5
	var bhd := bottom_z * 0.5
	var thw := top_x * 0.5
	var thd := top_z * 0.5
	var b0 := Vector3(-bhw, 0.0, -bhd)
	var b1 := Vector3(bhw, 0.0, -bhd)
	var b2 := Vector3(bhw, 0.0, bhd)
	var b3 := Vector3(-bhw, 0.0, bhd)
	var t0 := Vector3(-thw, height, -thd)
	var t1 := Vector3(thw, height, -thd)
	var t2 := Vector3(thw, height, thd)
	var t3 := Vector3(-thw, height, thd)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_quad(st, t0, t1, t2, t3) # Top
	_quad(st, b3, b2, b1, b0) # Bottom
	_quad(st, b0, b1, t1, t0) # -Z
	_quad(st, b1, b2, t2, t1) # +X
	_quad(st, b2, b3, t3, t2) # +Z
	_quad(st, b3, b0, t0, t3) # -X
	st.generate_normals()
	var built := st.commit()
	_mesh_cache[key] = built
	return built


static func _octa_prism_mesh(bottom_r: float, top_r: float, height: float, sides: int = 8) -> ArrayMesh:
	var key := "oct:%d:%d:%d:%d" % [roundi(bottom_r * 1000.0), roundi(top_r * 1000.0), roundi(height * 1000.0), sides]
	if _mesh_cache.has(key):
		var cached: Variant = _mesh_cache[key]
		if cached is ArrayMesh:
			var typed_mesh: ArrayMesh = cached
			return typed_mesh
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var top_c := Vector3(0.0, height, 0.0)
	var bot_c := Vector3.ZERO
	for i in range(sides):
		var a0 := float(i) * TAU / float(sides) + PI / float(sides)
		var a1 := float(i + 1) * TAU / float(sides) + PI / float(sides)
		var b0 := Vector3(cos(a0) * bottom_r, 0.0, sin(a0) * bottom_r)
		var b1 := Vector3(cos(a1) * bottom_r, 0.0, sin(a1) * bottom_r)
		var t0 := Vector3(cos(a0) * top_r, height, sin(a0) * top_r)
		var t1 := Vector3(cos(a1) * top_r, height, sin(a1) * top_r)
		_tri(st, top_c, t0, t1)
		_tri(st, bot_c, b1, b0)
		_quad(st, b0, b1, t1, t0)
	st.generate_normals()
	var built := st.commit()
	_mesh_cache[key] = built
	return built


static func _hollow_ring_mesh(inner_r: float, outer_r: float, height: float, sides: int = 24) -> ArrayMesh:
	var key := "ring:%d:%d:%d:%d" % [roundi(inner_r * 1000.0), roundi(outer_r * 1000.0), roundi(height * 1000.0), sides]
	if _mesh_cache.has(key):
		var cached: Variant = _mesh_cache[key]
		if cached is ArrayMesh:
			var typed_mesh: ArrayMesh = cached
			return typed_mesh
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(sides):
		var a0 := float(i) * TAU / float(sides)
		var a1 := float(i + 1) * TAU / float(sides)
		var ib0 := Vector3(cos(a0) * inner_r, 0.0, sin(a0) * inner_r)
		var ib1 := Vector3(cos(a1) * inner_r, 0.0, sin(a1) * inner_r)
		var ob0 := Vector3(cos(a0) * outer_r, 0.0, sin(a0) * outer_r)
		var ob1 := Vector3(cos(a1) * outer_r, 0.0, sin(a1) * outer_r)
		var it0 := ib0 + Vector3(0.0, height, 0.0)
		var it1 := ib1 + Vector3(0.0, height, 0.0)
		var ot0 := ob0 + Vector3(0.0, height, 0.0)
		var ot1 := ob1 + Vector3(0.0, height, 0.0)
		_quad(st, it0, ot0, ot1, it1)
		_quad(st, ob0, ob1, ot1, ot0)
		_quad(st, ib1, ib0, it0, it1)
	st.generate_normals()
	var built := st.commit()
	_mesh_cache[key] = built
	return built


static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)


static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	_tri(st, a, b, c)
	_tri(st, a, c, d)


## Builds architectural wall/obstacle mesh + optional decorative reliefs inside the
## exact rules feature bounds so silhouette and shadows read cleanly without altering rules.
static func build_feature(
	parent: Node3D,
	center: Vector2,
	local_size: Vector2,
	rotation_deg: float,
	height: float,
	category: String,
	style: String,
	catalog_id: String,
	state_flag: String,
	show_decorations: bool,
	seed_key: String
) -> void:
	if parent == null or local_size.x <= 0.0 or local_size.y <= 0.0 or height <= 0.0:
		return
	var rot_y := -deg_to_rad(rotation_deg)
	var base_pos := Vector3(center.x, 0.0, center.y)
	var is_pipe := "pipe" in catalog_id or "conduit" in catalog_id
	var is_generator := "generator" in catalog_id or "silo" in catalog_id
	var is_wreck := "wrecked" in catalog_id
	var is_crater := "crater" in catalog_id

	if show_decorations and is_pipe and height >= 1.0:
		_build_pipeline_feature(parent, base_pos, local_size, rot_y, height, category, style, state_flag)
		return
	if show_decorations and is_generator and height >= 2.0:
		_build_generator_feature(parent, base_pos, local_size, rot_y, height, style, state_flag)
		return
	if show_decorations and is_wreck:
		_build_wreck_feature(parent, base_pos, local_size, rot_y, height, style, state_flag)
		return
	if show_decorations and is_crater and height < 0.5:
		_build_crater_feature(parent, base_pos, local_size, rot_y, height, style, state_flag, seed_key)
		return

	var wall_mat := TerrainMaterials.terrain_material(style, 0 if category != "exposed" else 4, category, state_flag)
	var trim_mat := TerrainMaterials.prop_material(style, "metal_trim", state_flag)
	var stone_trim_mat := TerrainMaterials.prop_material(style, "stone_trim", state_flag)

	if show_decorations and category == "light" and height >= 0.6 and height <= 1.8 and minf(local_size.x, local_size.y) <= 0.65:
		# Beveled concrete jersey/aegis barrier profile
		var top_x := maxf(0.14, local_size.x - (0.06 if local_size.x < local_size.y else 0.0))
		var top_z := maxf(0.14, local_size.y - (0.06 if local_size.y <= local_size.x else 0.0))
		var barrier_mesh := _tapered_prism_mesh(local_size.x, local_size.y, top_x * 0.94, top_z * 0.80, height)
		_add_mesh(parent, barrier_mesh, base_pos, rot_y, wall_mat, true)
		return

	# Main core wall/obstacle volume
	_add_mesh(parent, BoardPrimitives.box_mesh(Vector3(local_size.x, height, local_size.y)), base_pos + Vector3(0.0, height * 0.5, 0.0), rot_y, wall_mat, true)

	if not show_decorations or height < 2.2:
		return

	# Architectural footing plinth + pilaster ribs + crenellated parapet along long span
	var footing_h := 0.16
	_add_mesh(parent, BoardPrimitives.box_mesh(Vector3(local_size.x + 0.08, footing_h, local_size.y + 0.08)), base_pos + Vector3(0.0, footing_h * 0.5, 0.0), rot_y, stone_trim_mat, true)

	var along_x := local_size.x >= local_size.y
	var span := local_size.x if along_x else local_size.y
	var thick := local_size.y if along_x else local_size.x
	var dir_x := cos(rot_y)
	var dir_z := -sin(rot_y)
	var axis := Vector3(dir_x, 0.0, dir_z) if along_x else Vector3(sin(rot_y), 0.0, cos(rot_y))

	if span >= 2.2:
		var rib_count := clampi(int(floor(span / 2.2)), 1, 4)
		for idx in range(rib_count):
			var frac := (float(idx + 1) / float(rib_count + 1)) - 0.5
			var offset_pos := base_pos + axis * (frac * span)
			var rib_w := 0.24 if along_x else thick + 0.10
			var rib_d := thick + 0.10 if along_x else 0.24
			_add_mesh(parent, BoardPrimitives.box_mesh(Vector3(rib_w, height * 0.96, rib_d)), offset_pos + Vector3(0.0, height * 0.48, 0.0), rot_y, stone_trim_mat, true)

	# Broken/crenellated top parapet merlons (deterministic per uid/feature)
	var seed_val := _deterministic_hash(seed_key)
	var merlon_step := 1.15
	var slots := clampi(int(floor(span / merlon_step)), 2, 7)
	for s_idx in range(slots):
		if _seeded_unit(seed_val, s_idx + 11) < 0.34:
			continue
		var frac := ((float(s_idx) + 0.5) / float(slots)) - 0.5
		var m_pos := base_pos + axis * (frac * (span - 0.3))
		var m_len := minf(0.68, (span / float(slots)) * 0.62)
		var m_h := 0.22 + _seeded_unit(seed_val, s_idx + 37) * 0.24
		var mw := m_len if along_x else thick * 0.92
		var md := thick * 0.92 if along_x else m_len
		_add_mesh(parent, BoardPrimitives.box_mesh(Vector3(mw, m_h, md)), m_pos + Vector3(0.0, height + m_h * 0.5, 0.0), rot_y, trim_mat if s_idx % 3 == 0 else stone_trim_mat, true)


static func _build_pipeline_feature(parent: Node3D, base_pos: Vector3, local_size: Vector2, rot_y: float, height: float, _category: String, style: String, state_flag: String) -> void:
	var pipe_mat := TerrainMaterials.terrain_material(style, 3, "dense", state_flag)
	var collar_mat := TerrainMaterials.prop_material(style, "brass_accent", state_flag)
	var support_mat := TerrainMaterials.prop_material(style, "metal_trim", state_flag)
	var along_x := local_size.x >= local_size.y
	var span := maxf(local_size.x, local_size.y)
	var width := minf(local_size.x, local_size.y)
	var pipe_r := clampf(minf(width * 0.42, height * 0.30), 0.16, 0.52)
	var lower_y := pipe_r + 0.16
	var upper_y := maxf(lower_y + pipe_r * 1.45, height - pipe_r)

	# Concrete saddle cradles
	var saddle_count := clampi(int(floor(span / 2.2)), 2, 4)
	var axis := Vector3(cos(rot_y), 0.0, -sin(rot_y)) if along_x else Vector3(sin(rot_y), 0.0, cos(rot_y))
	for i in range(saddle_count):
		var frac := (float(i) / float(maxi(1, saddle_count - 1))) - 0.5
		var s_pos := base_pos + axis * (frac * (span - 0.6))
		var sw := 0.36 if along_x else width * 0.92
		var sd := width * 0.92 if along_x else 0.36
		_add_mesh(parent, BoardPrimitives.box_mesh(Vector3(sw, lower_y, sd)), s_pos + Vector3(0.0, lower_y * 0.5, 0.0), rot_y, support_mat, true)

	# Horizontal pipe barrels (rotated cylinder)
	var cyl := BoardPrimitives.cylinder_mesh(pipe_r, pipe_r, span * 0.98)
	var y_levels: Array[float] = [lower_y]
	if height >= 2.0:
		y_levels.append(upper_y)
	for py: float in y_levels:
		var mi := MeshInstance3D.new()
		mi.mesh = cyl
		mi.position = base_pos + Vector3(0.0, py, 0.0)
		var basis := Basis(Vector3.UP, rot_y) * Basis(Vector3.FORWARD if along_x else Vector3.RIGHT, PI * 0.5)
		mi.basis = basis
		mi.material_override = pipe_mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		parent.add_child(mi)

		# Flanged end/center collars
		var collar_mesh := BoardPrimitives.cylinder_mesh(pipe_r * 1.18, pipe_r * 1.18, 0.16)
		for frac: float in [-0.42, 0.0, 0.42]:
			var cmi := MeshInstance3D.new()
			cmi.mesh = collar_mesh
			cmi.position = base_pos + axis * (frac * span) + Vector3(0.0, py, 0.0)
			cmi.basis = basis
			cmi.material_override = collar_mat
			cmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			parent.add_child(cmi)


static func _build_generator_feature(parent: Node3D, base_pos: Vector3, local_size: Vector2, rot_y: float, height: float, style: String, state_flag: String) -> void:
	var body_mat := TerrainMaterials.terrain_material(style, 3, "dense", state_flag)
	var stone_mat := TerrainMaterials.terrain_material(style, 0, "dense", state_flag)
	var brass_mat := TerrainMaterials.prop_material(style, "brass_accent", state_flag)
	var glow_mat := TerrainMaterials.glow_material(Color("56c8e8"), 0.85, 1.0)
	var r := minf(local_size.x, local_size.y) * 0.48
	# Plinth base
	_add_mesh(parent, BoardPrimitives.box_mesh(Vector3(local_size.x, 0.35, local_size.y)), base_pos + Vector3(0.0, 0.175, 0.0), rot_y, stone_mat, true)
	# Octagonal main turbine drum
	_add_mesh(parent, _octa_prism_mesh(r, r * 0.92, height - 0.5, 8), base_pos + Vector3(0.0, 0.35, 0.0), rot_y, body_mat, true)
	# Glowing plasma coil ring near upper third
	_add_mesh(parent, _hollow_ring_mesh(r * 0.62, r * 0.96, 0.24, 16), base_pos + Vector3(0.0, height * 0.68, 0.0), rot_y, glow_mat, false)
	# Top brass cap ring
	_add_mesh(parent, _octa_prism_mesh(r * 0.95, r * 0.72, 0.28, 8), base_pos + Vector3(0.0, height - 0.28, 0.0), rot_y, brass_mat, true)


static func _build_wreck_feature(parent: Node3D, base_pos: Vector3, local_size: Vector2, rot_y: float, height: float, style: String, state_flag: String) -> void:
	var hull_mat := TerrainMaterials.terrain_material(style, 3, "light", state_flag)
	var trim_mat := TerrainMaterials.prop_material(style, "rusted_steel", state_flag)
	var hull_mesh := _tapered_prism_mesh(local_size.x, local_size.y, local_size.x * 0.84, local_size.y * 0.78, height * 0.85)
	_add_mesh(parent, hull_mesh, base_pos, rot_y, hull_mat, true)
	# Upper armored engine deck
	_add_mesh(parent, BoardPrimitives.box_mesh(Vector3(local_size.x * 0.52, height * 0.20, local_size.y * 0.64)), base_pos + Vector3(0.0, height * 0.90, 0.0), rot_y, trim_mat, true)


static func _build_crater_feature(parent: Node3D, base_pos: Vector3, local_size: Vector2, rot_y: float, height: float, style: String, state_flag: String, seed_key: String) -> void:
	var rim_mat := TerrainMaterials.terrain_material(style, 4, "exposed", state_flag)
	var r_outer := minf(local_size.x, local_size.y) * 0.95
	var r_inner := r_outer * 0.52
	_add_mesh(parent, _hollow_ring_mesh(r_inner, r_outer, maxf(0.16, height), 14), base_pos, rot_y, rim_mat, true)
	var seed_val := _deterministic_hash(seed_key)
	for i in range(4):
		var ang := float(i) * PI * 0.5 + _seeded_unit(seed_val, i) * 0.6
		var dist := r_inner + (r_outer - r_inner) * 0.5
		var chunk_pos := base_pos + Vector3(cos(ang) * dist, 0.08, sin(ang) * dist)
		_add_mesh(parent, _tapered_prism_mesh(0.45, 0.38, 0.22, 0.18, 0.18), chunk_pos, rot_y + ang, rim_mat, true)


## Builds architectural dressing on elevated floors (underside structural joists + perimeter rim).
static func build_surface_dressing(parent: Node3D, center: Vector2, local_size: Vector2, rotation_deg: float, elevation: float, style: String) -> void:
	if parent == null or local_size.x <= 0.0 or local_size.y <= 0.0:
		return
	var rot_y := -deg_to_rad(rotation_deg)
	var beam_mat := TerrainMaterials.prop_material(style, "metal_trim")
	var axis := Vector3(cos(rot_y), 0.0, -sin(rot_y))
	var beam_count := clampi(int(floor(local_size.x / 2.4)), 2, 4)
	for i in range(beam_count):
		var frac := (float(i) / float(maxi(1, beam_count - 1))) - 0.5
		var b_pos := Vector3(center.x, elevation - 0.14, center.y) + axis * (frac * (local_size.x - 0.45))
		_add_mesh(parent, BoardPrimitives.box_mesh(Vector3(0.16, 0.14, local_size.y * 0.96)), b_pos, rot_y, beam_mat, true)


## Dispatches all 19 decorative visual_props kinds from map_object_catalog.json
## into distinct procedural 3D meshes.
static func build_prop(parent: Node3D, prop: Dictionary, state_flag: String = "") -> void:
	if parent == null:
		return
	var bounds: Rect2 = prop.get("bounds", Rect2())
	var center := bounds.get_center()
	var height := float(prop.get("height", 0.2))
	var y_base := float(prop.get("y_base", 0.0))
	var style_name := str(prop.get("visual_style", "imperial_stone"))
	var role := str(prop.get("color_role", "stone_trim"))
	var kind := str(prop.get("kind", "trim")).to_lower()
	var rot_y := -deg_to_rad(float(prop.get("rotation_deg", 0.0)))
	var local_size_var: Variant = prop.get("local_size", null)
	var lsize := bounds.size
	if local_size_var is Vector2:
		var local_vec: Vector2 = local_size_var
		if local_vec.x > 0.0 and local_vec.y > 0.0:
			lsize = local_vec
	var mat := TerrainMaterials.prop_material(style_name, role, state_flag)
	var base_pos := Vector3(center.x, y_base, center.y)

	match kind:
		"buttress":
			var mesh := _tapered_prism_mesh(lsize.x, lsize.y, lsize.x * 0.62, lsize.y * 0.62, height)
			_add_mesh(parent, mesh, base_pos, rot_y, mat, true)
		"pillar":
			var r := minf(lsize.x, lsize.y) * 0.5
			var plinth_h := minf(0.35, height * 0.14)
			var cap_h := minf(0.28, height * 0.12)
			var shaft_h := maxf(0.2, height - plinth_h - cap_h)
			_add_mesh(parent, BoardPrimitives.box_mesh(Vector3(lsize.x * 1.06, plinth_h, lsize.y * 1.06)), base_pos + Vector3(0.0, plinth_h * 0.5, 0.0), rot_y, mat, true)
			_add_mesh(parent, _octa_prism_mesh(r * 0.92, r * 0.84, shaft_h, 8), base_pos + Vector3(0.0, plinth_h, 0.0), rot_y, mat, true)
			_add_mesh(parent, _tapered_prism_mesh(lsize.x * 0.85, lsize.y * 0.85, lsize.x * 1.12, lsize.y * 1.12, cap_h), base_pos + Vector3(0.0, plinth_h + shaft_h, 0.0), rot_y, mat, true)
		"aquila_beam":
			_add_mesh(parent, BoardPrimitives.box_mesh(Vector3(lsize.x, height * 0.55, lsize.y)), base_pos + Vector3(0.0, height * 0.275, 0.0), rot_y, mat, true)
			_add_mesh(parent, _tapered_prism_mesh(lsize.x * 0.72, lsize.y * 1.35, lsize.x * 0.36, lsize.y * 1.35, height * 0.45), base_pos + Vector3(0.0, height * 0.55, 0.0), rot_y, mat, true)
		"gantry_rail", "catwalk_rail":
			var along_x := lsize.x >= lsize.y
			var span := maxf(lsize.x, lsize.y)
			var thick := clampf(minf(lsize.x, lsize.y), 0.05, 0.10)
			var rail_h := maxf(0.18, height * 1.65)
			var axis := Vector3(cos(rot_y), 0.0, -sin(rot_y)) if along_x else Vector3(sin(rot_y), 0.0, cos(rot_y))
			var posts := clampi(int(ceil(span / 1.4)) + 1, 2, 7)
			for p_i in range(posts):
				var frac := (float(p_i) / float(posts - 1)) - 0.5
				var p_pos := base_pos + axis * (frac * (span - thick))
				_add_mesh(parent, BoardPrimitives.box_mesh(Vector3(thick, rail_h, thick)), p_pos + Vector3(0.0, rail_h * 0.5, 0.0), rot_y, mat, false)
			var rw := span if along_x else thick * 0.85
			var rd := thick * 0.85 if along_x else span
			_add_mesh(parent, BoardPrimitives.box_mesh(Vector3(rw, 0.045, rd)), base_pos + Vector3(0.0, rail_h, 0.0), rot_y, mat, false)
			_add_mesh(parent, BoardPrimitives.box_mesh(Vector3(rw, 0.035, rd)), base_pos + Vector3(0.0, rail_h * 0.5, 0.0), rot_y, mat, false)
		"catwalk_support":
			var r := minf(lsize.x, lsize.y) * 0.52
			_add_mesh(parent, BoardPrimitives.box_mesh(Vector3(lsize.x * 1.6, 0.12, lsize.y * 1.6)), base_pos + Vector3(0.0, 0.06, 0.0), rot_y, mat, true)
			_add_mesh(parent, BoardPrimitives.cylinder_mesh(r * 0.85, r, height), base_pos + Vector3(0.0, height * 0.5, 0.0), rot_y, mat, true)
		"floor_lip":
			_add_mesh(parent, _tapered_prism_mesh(lsize.x, lsize.y, lsize.x, lsize.y * 0.65, height), base_pos, rot_y, mat, false)
		"post":
			var r := minf(lsize.x, lsize.y) * 0.55
			_add_mesh(parent, _octa_prism_mesh(r * 1.1, r * 0.82, height, 6), base_pos, rot_y, mat, true)
		"bastion_cap":
			_add_mesh(parent, _tapered_prism_mesh(lsize.x, lsize.y, lsize.x * 0.76, lsize.y * 0.72, height), base_pos, rot_y, mat, true)
		"reactor_stack":
			var r := minf(lsize.x, lsize.y) * 0.5
			_add_mesh(parent, BoardPrimitives.cylinder_mesh(r * 0.82, r, height), base_pos + Vector3(0.0, height * 0.5, 0.0), rot_y, mat, true)
			_add_mesh(parent, _hollow_ring_mesh(r * 0.55, r * 0.92, 0.14, 14), base_pos + Vector3(0.0, height, 0.0), rot_y, TerrainMaterials.glow_material(Color("e89e47"), 0.75), false)
		"pipe_manifold", "pipe_joint", "manifold":
			var r := minf(lsize.x, lsize.y) * 0.48
			_add_mesh(parent, BoardPrimitives.cylinder_mesh(r, r, height * 0.85), base_pos + Vector3(0.0, height * 0.425, 0.0), rot_y, mat, true)
			_add_mesh(parent, _hollow_ring_mesh(r * 0.4, r * 1.18, 0.10, 12), base_pos + Vector3(0.0, height * 0.82, 0.0), rot_y, mat, true)
		"hull_turret":
			var r := minf(lsize.x, lsize.y) * 0.52
			_add_mesh(parent, _octa_prism_mesh(r, r * 0.78, height, 8), base_pos, rot_y, mat, true)
			var barrel_pos := base_pos + Vector3(cos(rot_y) * (r + 0.28), height * 0.55, -sin(rot_y) * (r + 0.28))
			var bmi := MeshInstance3D.new()
			bmi.mesh = BoardPrimitives.cylinder_mesh(0.07, 0.08, 0.65)
			bmi.position = barrel_pos
			bmi.basis = Basis(Vector3.UP, rot_y) * Basis(Vector3.FORWARD, PI * 0.5)
			bmi.material_override = mat
			bmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			parent.add_child(bmi)
		"hull_track":
			_add_mesh(parent, _tapered_prism_mesh(lsize.x, lsize.y, lsize.x * 0.88, lsize.y, height), base_pos, rot_y, mat, true)
		"scatter_stone", "rubble", "debris_block":
			var seed_val := _deterministic_hash("%s|%d|%d" % [str(prop.get("uid", "")), roundi(center.x * 10.0), roundi(center.y * 10.0)])
			var chunks := 5
			for c_i in range(chunks):
				var ox := (_seeded_unit(seed_val, c_i * 3) - 0.5) * lsize.x * 0.75
				var oz := (_seeded_unit(seed_val, c_i * 3 + 1) - 0.5) * lsize.y * 0.75
				var scale_f := 0.55 + _seeded_unit(seed_val, c_i * 3 + 2) * 0.65
				var cw := maxf(0.18, minf(lsize.x, lsize.y) * 0.45 * scale_f)
				var ch := maxf(0.10, height * scale_f)
				var rotated_offset := Vector2(ox, oz).rotated(-rot_y)
				var chunk_mesh := _tapered_prism_mesh(cw, cw * 0.82, cw * 0.55, cw * 0.48, ch)
				_add_mesh(parent, chunk_mesh, base_pos + Vector3(rotated_offset.x, 0.0, rotated_offset.y), rot_y + float(c_i) * 0.9, mat, true)
		"beacon_plinth":
			var r := maxf(0.32, minf(lsize.x, lsize.y) * 0.55)
			_add_mesh(parent, _octa_prism_mesh(r, r * 0.78, height, 8), base_pos, rot_y, mat, true)
			_add_mesh(parent, _hollow_ring_mesh(r * 0.42, r * 0.66, 0.05, 16), base_pos + Vector3(0.0, height + 0.01, 0.0), rot_y, TerrainMaterials.glow_material(Color("e8c547"), 0.8), false)
		_:
			_add_mesh(parent, BoardPrimitives.box_mesh(Vector3(lsize.x, height, lsize.y)), base_pos + Vector3(0.0, height * 0.5, 0.0), rot_y, mat, false)


## Low-profile diegetic tabletop objective plinth + glowing controller ring +
## optional Tempting Target / mission-marker cues. Never taller than 0.24" so
## miniatures standing on top remain clear and unobstructed.
static func build_objective_beacon(
	parent: Node3D,
	center: Vector2,
	tint: Color,
	is_tempting_target: bool = false,
	tempting_color: Color = Color("f2df83"),
	marker_badges: Array[String] = []
) -> void:
	if parent == null:
		return
	var base_pos := Vector3(center.x, 0.02, center.y)
	var dais_mat := TerrainMaterials.prop_material("forged_iron", "metal_trim")
	_add_mesh(parent, _octa_prism_mesh(0.54, 0.44, 0.10, 8), base_pos, 0.0, dais_mat, false)
	var ring_mat := TerrainMaterials.pulse_glow_material(tint, 0.95, 0.92, 2.0, 0.22)
	_add_mesh(parent, _hollow_ring_mesh(0.26, 0.40, 0.04, 16), base_pos + Vector3(0.0, 0.10, 0.0), 0.0, ring_mat, false)
	_add_mesh(parent, BoardPrimitives.cylinder_mesh(0.09, 0.12, 0.14), base_pos + Vector3(0.0, 0.17, 0.0), 0.0, ring_mat, false)

	if is_tempting_target:
		var target_mat := TerrainMaterials.pulse_glow_material(tempting_color, 1.15, 0.95, 3.2, 0.35)
		_add_mesh(parent, _hollow_ring_mesh(0.68, 0.82, 0.05, 24), base_pos + Vector3(0.0, 0.06, 0.0), 0.0, target_mat, false)
		for ang: float in [0.0, PI * 0.5, PI, PI * 1.5]:
			var tick_pos := base_pos + Vector3(cos(ang) * 0.92, 0.08, sin(ang) * 0.92)
			_add_mesh(parent, BoardPrimitives.box_mesh(Vector3(0.32, 0.05, 0.08)), tick_pos, -ang, target_mat, false)

	if not marker_badges.is_empty():
		for idx in range(mini(marker_badges.size(), 4)):
			var ang := float(idx) * PI * 0.5 + PI * 0.25
			var pip_pos := base_pos + Vector3(cos(ang) * 0.58, 0.10, sin(ang) * 0.58)
			var pip_color := _badge_color(marker_badges[idx])
			_add_mesh(parent, BoardPrimitives.cylinder_mesh(0.09, 0.11, 0.14), pip_pos, 0.0, TerrainMaterials.glow_material(pip_color, 0.9), false)


static func _badge_color(badge: String) -> Color:
	var lower := badge.to_lower()
	if "trap" in lower:
		return Color("e0584f")
	if "decoy" in lower:
		return Color("a87be8")
	if "sabotag" in lower:
		return Color("e89a47")
	if "secur" in lower:
		return Color("56c8e8")
	return Color("82d6bc")
