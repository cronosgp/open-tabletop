extends Node3D
## M10-C Combat & Board Visual Feedback: ranged tracers, melee clashes,
## Deadly Demise pulses, floating damage/save callouts, and 3D squad status badges.
## Strictly obeys reduced_motion (disables flashes, motion tweens, and burst geometry).

var reduced_motion := false
var tracers_spawned := 0
var clashes_spawned := 0
var demises_spawned := 0
var callouts_spawned := 0
var status_badges_count := 0

var _fx_root: Node3D
var _badges_root: Node3D

func _ready() -> void:
	_ensure_roots()

func _ensure_roots() -> void:
	if _fx_root == null:
		_fx_root = Node3D.new()
		_fx_root.name = "CombatFxLayer"
		add_child(_fx_root)
	if _badges_root == null:
		_badges_root = Node3D.new()
		_badges_root.name = "StatusBadgesLayer"
		add_child(_badges_root)

func clear_all() -> void:
	if _fx_root != null:
		for c in _fx_root.get_children():
			_fx_root.remove_child(c)
			c.queue_free()
	if _badges_root != null:
		for c in _badges_root.get_children():
			_badges_root.remove_child(c)
			c.queue_free()
	status_badges_count = 0

func spawn_ranged_tracer(start: Vector3, end: Vector3, damaged: bool) -> void:
	_ensure_roots()
	if reduced_motion:
		return
	var color := Color("f4b06a") if damaged else Color("8fd0e0")
	var beam := Node3D.new()
	var mesh := ImmediateMesh.new()
	var mat := _fx_material()
	mesh.surface_begin(Mesh.PRIMITIVE_LINES, mat)
	mesh.surface_set_color(color)
	mesh.surface_add_vertex(start + Vector3(0, 0.35, 0))
	mesh.surface_add_vertex(end + Vector3(0, 0.35, 0))
	mesh.surface_end()
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	beam.add_child(mi)
	_fx_root.add_child(beam)
	tracers_spawned += 1
	var tw := beam.create_tween()
	tw.tween_method(func(alpha: float): mat.albedo_color.a = alpha, 1.0, 0.0, 0.35)
	tw.tween_callback(beam.queue_free)

func spawn_melee_clash(pos: Vector3, damaged: bool) -> void:
	_ensure_roots()
	if reduced_motion:
		return
	var color := Color("ff8b78") if damaged else Color("f2df83")
	var burst := Node3D.new()
	burst.position = pos + Vector3(0, 0.45, 0)
	var mesh := ImmediateMesh.new()
	var mat := _fx_material()
	mesh.surface_begin(Mesh.PRIMITIVE_LINES, mat)
	mesh.surface_set_color(color)
	for offset: Vector3 in [Vector3(-0.6, -0.25, -0.6), Vector3(0.6, 0.25, 0.6), Vector3(-0.6, 0.25, 0.6), Vector3(0.6, -0.25, -0.6)]:
		mesh.surface_add_vertex(offset)
	mesh.surface_end()
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	burst.add_child(mi)
	_fx_root.add_child(burst)
	clashes_spawned += 1
	burst.scale = Vector3(0.7, 0.7, 0.7)
	var tw := burst.create_tween()
	tw.tween_property(burst, "scale", Vector3(1.25, 1.25, 1.25), 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_method(func(alpha: float): mat.albedo_color.a = alpha, 1.0, 0.0, 0.32)
	tw.tween_callback(burst.queue_free)

func spawn_deadly_demise(pos: Vector3, mortal_wounds: int) -> void:
	_ensure_roots()
	spawn_floating_callout(pos + Vector3(0, 0.7, 0), "DEADLY DEMISE -%d MW" % mortal_wounds, Color("ff6b5c"))
	if reduced_motion:
		return
	var ring := Node3D.new()
	ring.position = pos + Vector3(0, 0.16, 0)
	var mesh := ImmediateMesh.new()
	var mat := _fx_material()
	mesh.surface_begin(Mesh.PRIMITIVE_LINES, mat)
	mesh.surface_set_color(Color("ff7359"))
	for i in 32:
		var a1 := TAU * float(i) / 32.0
		var a2 := TAU * float(i + 1) / 32.0
		mesh.surface_add_vertex(Vector3(cos(a1) * 1.2, 0.0, sin(a1) * 1.2))
		mesh.surface_add_vertex(Vector3(cos(a2) * 1.2, 0.0, sin(a2) * 1.2))
	mesh.surface_end()
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	ring.add_child(mi)
	_fx_root.add_child(ring)
	demises_spawned += 1
	var tw := ring.create_tween()
	tw.tween_property(ring, "scale", Vector3(3.0, 1.0, 3.0), 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_method(func(alpha: float): mat.albedo_color.a = alpha, 1.0, 0.0, 0.4)
	tw.tween_callback(ring.queue_free)

func spawn_floating_callout(pos: Vector3, text: String, color: Color = Color("f2df83")) -> void:
	_ensure_roots()
	var label := Label3D.new()
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.pixel_size = 0.011
	label.font_size = 40
	label.outline_size = 8
	label.outline_modulate = Color("10161b")
	label.modulate = color
	label.text = text
	label.position = pos + Vector3(0, 0.6, 0)
	_fx_root.add_child(label)
	callouts_spawned += 1
	var tw := label.create_tween()
	if not reduced_motion:
		tw.tween_property(label, "position:y", label.position.y + 0.75, 0.55).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(label, "modulate:a", 0.0, 0.55)
	else:
		tw.tween_interval(0.55)
	tw.tween_callback(label.queue_free)

func sync_status_badges(state: Dictionary, enabled: bool) -> void:
	_ensure_roots()
	for c in _badges_root.get_children():
		_badges_root.remove_child(c)
		c.queue_free()
	status_badges_count = 0
	if not enabled:
		return
	var squads: Dictionary = state.get("squads", {})
	var units: Dictionary = state.get("units", {})
	for sq_var: Variant in squads:
		var sq := int(sq_var)
		var sq_rec: Dictionary = squads[sq_var]
		var tags: Array[String] = []
		if bool(sq_rec.get("battle_shocked", false)): tags.append("SHOCKED")
		if bool(sq_rec.get("charged", false)): tags.append("CHARGED")
		if bool(sq_rec.get("advanced", false)): tags.append("ADV")
		elif bool(sq_rec.get("fell_back", false)): tags.append("FB")
		if tags.is_empty():
			continue
		var center := Vector3.ZERO
		var count := 0
		for u_var: Variant in units:
			var u: Dictionary = units[u_var]
			if int(u.get("squad", -1)) == sq and int(u.get("wounds", 0)) > 0 and bool(u.get("on_battlefield", true)):
				center += Vector3(float(u.position.x), float(u.get("elevation", 0.0)) + 1.25, float(u.position.y))
				count += 1
		if count == 0:
			continue
		var badge := Label3D.new()
		badge.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		badge.no_depth_test = true
		badge.pixel_size = 0.0085
		badge.font_size = 34
		badge.outline_size = 7
		badge.outline_modulate = Color("10161b")
		badge.modulate = Color("ff8073") if "SHOCKED" in tags else Color("8fd0e0")
		badge.text = "[%s]" % " · ".join(tags)
		badge.position = center / float(count)
		_badges_root.add_child(badge)
		status_badges_count += 1

func _fx_material() -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.vertex_color_use_as_albedo = true
	mat.no_depth_test = true
	return mat
