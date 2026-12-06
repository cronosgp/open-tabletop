extends RefCounted
## Upgraded procedural 3D miniature silhouettes (M12-B) for users without local ForceOrg.json meshes.
## Purely visual child overlays attached inside the footprint without altering rules base geometry.

const BoardPrimitives = preload("res://scripts/ui/board_primitives.gd")

static var _mesh_cache: Dictionary = {}

static func role_kind(unit_data: Dictionary) -> String:
	var keywords := str(unit_data.get("keywords", [])).to_upper()
	var def_id := str(unit_data.get("definition_id", unit_data.get("unit_id", ""))).to_lower()
	var fp_shape := str(unit_data.get("base_geometry", ""))
	if "VEHICLE" in keywords or "MONSTER" in keywords or "TITANIC" in keywords or fp_shape == "hull":
		return "vehicle"
	if "TERMINATOR" in keywords or "MEGA" in keywords or "terminat" in def_id:
		return "terminator"
	if "CHARACTER" in keywords or bool(unit_data.get("warlord", false)) or "captain" in def_id or "overlord" in def_id or "chaplain" in def_id or "warboss" in def_id:
		return "character"
	return "infantry"

static func build_silhouette(unit_data: Dictionary, player_color: Color, base_top_y: float, radius: float, hl: float, hw: float) -> Node3D:
	var kind := role_kind(unit_data)
	var root := Node3D.new()
	root.name = "ProceduralSilhouette"
	root.set_meta("silhouette_kind", kind)

	var body_color := player_color.lerp(Color("d6dee5"), 0.12)
	var trim_color := Color("e8bc62") if kind == "character" else player_color.darkened(0.28)
	var metal_color := Color("8b98a6")
	var accent_color := player_color.lightened(0.24)
	var s := clampf(minf(hl, hw) if hw > 0.0 else radius, 0.25, 1.45)

	match kind:
		"vehicle":
			var chassis := _box_node(Vector3(hl * 1.45, 0.28 * s, hw * 1.3), Vector3(0.0, base_top_y + 0.14 * s, 0.0), body_color)
			var turret := _box_node(Vector3(hl * 0.68, 0.20 * s, hw * 0.72), Vector3(-hl * 0.08, base_top_y + 0.34 * s, 0.0), accent_color)
			var barrel := _cyl_node(0.05 * s, 0.05 * s, hl * 0.78, Vector3(hl * 0.42, base_top_y + 0.35 * s, 0.0), metal_color, Vector3(0.0, 0.0, -PI * 0.5))
			root.add_child(chassis)
			root.add_child(turret)
			root.add_child(barrel)
		"character":
			var torso := _cyl_node(0.22 * s, 0.27 * s, 0.56 * s, Vector3(0.0, base_top_y + 0.28 * s, 0.0), body_color)
			var halo := _box_node(Vector3(0.06 * s, 0.30 * s, 0.36 * s), Vector3(-0.14 * s, base_top_y + 0.62 * s, 0.0), trim_color)
			var crest := _cyl_node(0.11 * s, 0.13 * s, 0.18 * s, Vector3(0.0, base_top_y + 0.65 * s, 0.0), accent_color)
			var blade := _box_node(Vector3(0.05 * s, 0.52 * s, 0.08 * s), Vector3(0.18 * s, base_top_y + 0.48 * s, 0.26 * s), Color("e5eef6"))
			blade.rotation.x = -0.25
			root.add_child(torso)
			root.add_child(halo)
			root.add_child(crest)
			root.add_child(blade)
		"terminator":
			var armor := _box_node(Vector3(0.42 * s, 0.52 * s, 0.58 * s), Vector3(0.0, base_top_y + 0.26 * s, 0.0), body_color)
			var hood := _box_node(Vector3(0.26 * s, 0.20 * s, 0.42 * s), Vector3(0.0, base_top_y + 0.58 * s, 0.0), accent_color)
			var cannon := _box_node(Vector3(0.48 * s, 0.14 * s, 0.16 * s), Vector3(0.24 * s, base_top_y + 0.34 * s, -0.32 * s), metal_color)
			root.add_child(armor)
			root.add_child(hood)
			root.add_child(cannon)
		_:
			var torso := _cyl_node(0.19 * s, 0.24 * s, 0.48 * s, Vector3(0.0, base_top_y + 0.24 * s, 0.0), body_color)
			var helm := _cyl_node(0.11 * s, 0.12 * s, 0.16 * s, Vector3(0.0, base_top_y + 0.56 * s, 0.0), accent_color)
			var pack := _box_node(Vector3(0.16 * s, 0.26 * s, 0.26 * s), Vector3(-0.18 * s, base_top_y + 0.30 * s, 0.0), trim_color)
			var rifle := _box_node(Vector3(0.42 * s, 0.08 * s, 0.08 * s), Vector3(0.22 * s, base_top_y + 0.30 * s, 0.16 * s), metal_color)
			root.add_child(torso)
			root.add_child(helm)
			root.add_child(pack)
			root.add_child(rifle)

	# Sergeant / leader accent pip
	if bool(unit_data.get("sergeant", false)) and kind != "character":
		var banner := _box_node(Vector3(0.04 * s, 0.24 * s, 0.16 * s), Vector3(-0.12 * s, base_top_y + 0.66 * s, 0.0), Color("e8bc62"))
		root.add_child(banner)

	return root

static func _box_node(sz: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
	var key := "box:%s" % var_to_str(sz.snapped(Vector3(0.01, 0.01, 0.01)))
	var mesh: BoxMesh
	if _mesh_cache.has(key):
		mesh = _mesh_cache[key]
	else:
		mesh = BoxMesh.new()
		mesh.size = sz
		_mesh_cache[key] = mesh
	var inst := MeshInstance3D.new()
	inst.mesh = mesh
	inst.position = pos
	inst.material_override = BoardPrimitives.material(color)
	inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return inst

static func _cyl_node(r_top: float, r_bot: float, h: float, pos: Vector3, color: Color, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var key := "cyl:%.2f:%.2f:%.2f" % [r_top, r_bot, h]
	var mesh: CylinderMesh
	if _mesh_cache.has(key):
		mesh = _mesh_cache[key]
	else:
		mesh = CylinderMesh.new()
		mesh.top_radius = r_top
		mesh.bottom_radius = r_bot
		mesh.height = h
		mesh.radial_segments = 12
		_mesh_cache[key] = mesh
	var inst := MeshInstance3D.new()
	inst.mesh = mesh
	inst.position = pos
	inst.rotation = rot
	inst.material_override = BoardPrimitives.material(color)
	inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return inst
