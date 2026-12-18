extends Node3D
## 3D Tabletop Measurement & Tactical Overlays (M10-B).
## Free-form measuring tape, 9" Deep Strike screening rings, movement/charge
## threat rings, and 3D true-LOS checker matching terrain.gd / base_geometry.gd 1:1.

const BaseGeometry = preload("res://scripts/edition_11/base_geometry.gd")
const DeploymentGeometry = preload("res://scripts/edition_11/deployment_geometry.gd")
const Terrain = preload("res://scripts/edition_11/terrain.gd")

var tape_active := false
var show_screening_rings := false
var show_threat_rings := false
var los_checker_active := false
var show_mission_zones := false
var aura_radius_inches := 0.0

var _tape_root: Node3D
var _rings_root: Node3D
var _los_root: Node3D
var _mission_zones_root: Node3D
var _tape_start := Vector3.ZERO
var _tape_has_start := false

static func measure_points(a: Vector2, b: Vector2, elev_a: float = 0.0, elev_b: float = 0.0) -> Dictionary:
	var horiz := a.distance_to(b)
	var vert := absf(elev_a - elev_b)
	var total := sqrt(horiz * horiz + vert * vert)
	return {"horizontal": horiz, "vertical": vert, "total": total, "mode": "point_to_point"}

static func measure_models(state: Dictionary, model_a: int, model_b: int) -> Dictionary:
	var units: Dictionary = state.get("units", {})
	if not units.has(model_a) or not units.has(model_b):
		return {}
	var u_a: Dictionary = units[model_a]
	var u_b: Dictionary = units[model_b]
	var edge := BaseGeometry.edge_distance(u_a, u_b)
	var center := Vector2(u_a.position).distance_to(Vector2(u_b.position))
	var vert := absf(float(u_a.get("elevation", 0.0)) - float(u_b.get("elevation", 0.0)))
	return {"edge": edge, "center": center, "vertical": vert, "total": edge, "mode": "base_edge"}

static func measure_model_to_point(state: Dictionary, model_id: int, point: Vector2) -> Dictionary:
	var units: Dictionary = state.get("units", {})
	if not units.has(model_id):
		return {}
	var u: Dictionary = units[model_id]
	var dist := BaseGeometry.distance_to_point(u, point)
	return {"edge": dist, "total": dist, "mode": "base_to_point"}

static func screening_ring_spec(model: Dictionary, screen_inches: float = 9.0) -> Dictionary:
	return {
		"center": Vector2(model.get("position", Vector2.ZERO)),
		"elevation": float(model.get("elevation", 0.0)),
		"radius": BaseGeometry.bounding_radius(model) + screen_inches,
		"screen_inches": screen_inches,
	}

static func threat_ring_specs(model: Dictionary, phase: String = "movement") -> Array[Dictionary]:
	var center := Vector2(model.get("position", Vector2.ZERO))
	var elev := float(model.get("elevation", 0.0))
	var base_r := BaseGeometry.bounding_radius(model)
	var move_stat := float(model.get("stats", {}).get("move", 6.0))
	var out: Array[Dictionary] = [
		{"kind": "move", "center": center, "elevation": elev, "radius": base_r + move_stat, "label": "Move %.0f\"" % move_stat, "color": Color("66c7e8")},
		{"kind": "advance_max", "center": center, "elevation": elev, "radius": base_r + move_stat + 6.0, "label": "Adv Max %.0f\"" % (move_stat + 6.0), "color": Color("8cd98e")},
	]
	var charge_reach := (move_stat + 12.0) if phase == "movement" else 12.0
	out.append({"kind": "charge_max", "center": center, "elevation": elev, "radius": base_r + charge_reach, "label": "Charge %.0f\"" % charge_reach, "color": Color("f0a478")})
	return out

static func check_true_los(state: Dictionary, observer_id: int, target_id: int) -> Dictionary:
	var units: Dictionary = state.get("units", {})
	if not units.has(observer_id) or not units.has(target_id):
		return {}
	var obs: Dictionary = units[observer_id]
	var tgt: Dictionary = units[target_id]
	var res := Terrain.pair(state, observer_id, target_id)
	var obs_h := float(obs.get("elevation", 0.0)) + maxf(0.25, float(obs.get("sight_height", 1.3)) * 0.75)
	var tgt_h := float(tgt.get("elevation", 0.0)) + maxf(0.25, float(tgt.get("sight_height", 1.3)) * 0.75)
	var visible := bool(res.get("visible", false))
	var fully := bool(res.get("fully_visible", false))
	var is_hidden := bool(res.get("hidden", false))
	var distance := float(res.get("distance", BaseGeometry.edge_distance(obs, tgt)))
	var status := "blocked"
	var color := Color("e0584f")
	if visible and fully:
		status = "clear"
		color = Color("5ebd80")
	elif visible:
		status = "partial"
		color = Color("e3ad52")
	elif is_hidden:
		status = "hidden"
		color = Color("78a6e8")
	return {
		"visible": visible,
		"fully_visible": fully,
		"hidden": is_hidden,
		"detection": float(res.get("detection", 15.0)),
		"gone_to_ground": bool(res.get("gone_to_ground", false)),
		"distance": distance,
		"status": status,
		"color": color,
		"observer_pos3": Vector3(obs.position.x, obs_h, obs.position.y),
		"target_pos3": Vector3(tgt.position.x, tgt_h, tgt.position.y),
	}

func clear_tape() -> void:
	_tape_has_start = false
	if _tape_root != null:
		_tape_root.queue_free()
		_tape_root = null

func clear_los() -> void:
	if _los_root != null:
		_los_root.queue_free()
		_los_root = null

func clear_rings() -> void:
	if _rings_root != null:
		_rings_root.queue_free()
		_rings_root = null

func clear_mission_zones() -> void:
	if _mission_zones_root != null:
		if _mission_zones_root.get_parent() == self:
			remove_child(_mission_zones_root)
		_mission_zones_root.queue_free()
		_mission_zones_root = null

func clear_all() -> void:
	clear_tape()
	clear_los()
	clear_rings()
	clear_mission_zones()

func set_tape_anchor(world_point: Vector3) -> void:
	_tape_start = world_point
	_tape_has_start = true

func has_tape_anchor() -> bool:
	return _tape_has_start

func get_tape_anchor() -> Vector3:
	return _tape_start

func set_tape_points(start_world: Vector3, end_world: Vector3, label_text: String = "") -> void:
	clear_tape()
	_tape_root = Node3D.new()
	_tape_root.name = "MeasuringTape"
	var mesh := ImmediateMesh.new()
	var mat := _line_material()
	var color := Color("f2df83")
	var start := start_world + Vector3(0, 0.14, 0)
	var end := end_world + Vector3(0, 0.14, 0)
	mesh.surface_begin(Mesh.PRIMITIVE_LINES, mat)
	mesh.surface_set_color(color)
	mesh.surface_add_vertex(start)
	mesh.surface_add_vertex(end)
	var diff := end - start
	var total := diff.length()
	if total > 0.05:
		var dir := diff / total
		var side := dir.cross(Vector3.UP)
		side = Vector3.RIGHT if side.length_squared() < 0.001 else side.normalized()
		var inches := int(floor(total))
		for step in range(1, mini(inches + 1, 72)):
			var tick := start + dir * float(step)
			var half_w := 0.28 if step % 6 == 0 else 0.14
			mesh.surface_add_vertex(tick - side * half_w)
			mesh.surface_add_vertex(tick + side * half_w)
	mesh.surface_end()
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	_tape_root.add_child(mi)
	var caption := label_text if not label_text.is_empty() else "%.1f\"" % Vector2(start.x, start.z).distance_to(Vector2(end.x, end.z))
	_tape_root.add_child(_make_label((start + end) * 0.5 + Vector3(0, 0.55, 0), caption, color))
	add_child(_tape_root)

func set_los_preview(state: Dictionary, observer_id: int, target_id: int) -> Dictionary:
	clear_los()
	var res := check_true_los(state, observer_id, target_id)
	if res.is_empty():
		return res
	_los_root = Node3D.new()
	_los_root.name = "LosPreview"
	var p1: Vector3 = res.observer_pos3
	var p2: Vector3 = res.target_pos3
	var color: Color = res.color
	var mesh := ImmediateMesh.new()
	var mat := _line_material()
	mesh.surface_begin(Mesh.PRIMITIVE_LINES, mat)
	mesh.surface_set_color(color)
	mesh.surface_add_vertex(p1)
	mesh.surface_add_vertex(p2)
	mesh.surface_end()
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	_los_root.add_child(mi)
	var prefix := "Clear LOS" if res.status == "clear" else ("Cover / Partial" if res.status == "partial" else ("Hidden (> %.0f\")" % float(res.detection) if res.status == "hidden" else "Blocked LOS"))
	_los_root.add_child(_make_label((p1 + p2) * 0.5 + Vector3(0, 0.65, 0), "%s · %.1f\"" % [prefix, float(res.distance)], color))
	add_child(_los_root)
	return res

func sync_rings(state: Dictionary, selected_model: int) -> void:
	clear_rings()
	if not show_screening_rings and not show_threat_rings and aura_radius_inches <= 0.0:
		return
	_rings_root = Node3D.new()
	_rings_root.name = "TacticalRings"
	var mesh := ImmediateMesh.new()
	var mat := _line_material()
	var units: Dictionary = state.get("units", {})
	var drawn := false
	mesh.surface_begin(Mesh.PRIMITIVE_LINES, mat)
	if show_screening_rings:
		var viewer_owner := int(units.get(selected_model, {}).get("owner", int(state.get("active", 1))))
		for id_var: Variant in units:
			var u: Dictionary = units[id_var]
			if int(u.get("wounds", 0)) <= 0 or not bool(u.get("on_battlefield", true)):
				continue
			if int(u.get("owner", -1)) == viewer_owner:
				continue
			var spec := screening_ring_spec(u, 9.0)
			_draw_circle(mesh, Vector3(spec.center.x, float(spec.elevation) + 0.08, spec.center.y), float(spec.radius), Color("d96b66"))
			drawn = true
	if units.has(selected_model) and int(units[selected_model].get("wounds", 0)) > 0:
		var sel: Dictionary = units[selected_model]
		if show_threat_rings:
			for spec: Dictionary in threat_ring_specs(sel, str(state.get("phase", "movement"))):
				_draw_circle(mesh, Vector3(spec.center.x, float(spec.elevation) + 0.09, spec.center.y), float(spec.radius), spec.color)
				drawn = true
		if aura_radius_inches > 0.0:
			var a_r := BaseGeometry.bounding_radius(sel) + aura_radius_inches
			_draw_circle(mesh, Vector3(sel.position.x, float(sel.get("elevation", 0.0)) + 0.1, sel.position.y), a_r, Color("c9a227"))
			drawn = true
	mesh.surface_end()
	if drawn:
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		_rings_root.add_child(mi)
	add_child(_rings_root)

func sync_mission_zones(state: Dictionary) -> void:
	clear_mission_zones()
	var raw_squads: Variant = state.get("squads", {})
	var squads: Dictionary = raw_squads if raw_squads is Dictionary else {}
	var raw_units: Variant = state.get("units", {})
	var units: Dictionary = raw_units if raw_units is Dictionary else {}
	var active_action_squads: Array[Dictionary] = []
	for squad_id: Variant in squads:
		var sq_var: Variant = squads[squad_id]
		if not sq_var is Dictionary:
			continue
		var sq: Dictionary = sq_var
		var action_val: Variant = sq.get("action", null)
		if action_val is Dictionary:
			var action_dict: Dictionary = action_val
			if not action_dict.is_empty():
				var centroid := Vector2.ZERO
				var max_r := 0.6
				var count := 0
				for unit_id: Variant in units:
					var u_var: Variant = units[unit_id]
					if not u_var is Dictionary: continue
					var u: Dictionary = u_var
					if int(u.get("squad", -1)) == int(squad_id) and int(u.get("wounds", 0)) > 0 and bool(u.get("on_battlefield", true)):
						centroid += Vector2(u.get("position", Vector2.ZERO))
						count += 1
				if count > 0:
					centroid /= float(count)
					for unit_id: Variant in units:
						var u_var2: Variant = units[unit_id]
						if not u_var2 is Dictionary: continue
						var u2: Dictionary = u_var2
						if int(u2.get("squad", -1)) == int(squad_id) and int(u2.get("wounds", 0)) > 0 and bool(u2.get("on_battlefield", true)):
							max_r = maxf(max_r, centroid.distance_to(Vector2(u2.get("position", Vector2.ZERO))) + BaseGeometry.bounding_radius(u2) + 0.35)
					active_action_squads.append({
						"center": centroid,
						"radius": max_r,
						"label": str(action_dict.get("id", "Action")).replace("-", " ").capitalize(),
					})
	if not show_mission_zones and active_action_squads.is_empty():
		return
	_mission_zones_root = Node3D.new()
	_mission_zones_root.name = "MissionZonesOverlay"
	var mesh := ImmediateMesh.new()
	var mat := _line_material()
	mesh.surface_begin(Mesh.PRIMITIVE_LINES, mat)
	var board_size_var: Variant = state.get("board_size", Vector2(60.0, 44.0))
	var bsize: Vector2 = board_size_var if board_size_var is Vector2 else Vector2(60.0, 44.0)
	var hx := bsize.x * 0.5
	var hz := bsize.y * 0.5
	if show_mission_zones:
		var quarter_col := Color("66c7e8")
		# Table Quarters (X = 0 and Z = 0)
		mesh.surface_set_color(quarter_col)
		mesh.surface_add_vertex(Vector3(0.0, 0.08, -hz))
		mesh.surface_add_vertex(Vector3(0.0, 0.08, hz))
		mesh.surface_add_vertex(Vector3(-hx, 0.08, 0.0))
		mesh.surface_add_vertex(Vector3(hx, 0.08, 0.0))
		# 6" Center exclusion circle (Engage on All Fronts / Recon Sweep)
		_draw_circle(mesh, Vector3(0.0, 0.09, 0.0), 6.0, Color("e8c468"))
		# 3" Center ring (Centre Ground)
		_draw_circle(mesh, Vector3(0.0, 0.09, 0.0), 3.0, Color("f2df83"))
		# 6" Battlefield Edge inset (Outflank)
		var edge_col := Color("a88ce8")
		mesh.surface_set_color(edge_col)
		var ix := maxf(1.0, hx - 6.0)
		var iz := maxf(1.0, hz - 6.0)
		var corners := [Vector3(-ix, 0.08, -iz), Vector3(ix, 0.08, -iz), Vector3(ix, 0.08, iz), Vector3(-ix, 0.08, iz)]
		for c_i in range(4):
			mesh.surface_add_vertex(corners[c_i])
			mesh.surface_add_vertex(corners[(c_i + 1) % 4])
		_mission_zones_root.add_child(_make_label(Vector3(0.0, 0.55, 6.4), "6\" Center", Color("e8c468")))
		_mission_zones_root.add_child(_make_label(Vector3(-ix + 2.5, 0.55, -iz + 1.0), "6\" Edge Band", edge_col))
		# No Man's Land inner deployment boundaries (Display of Might / Secure No Man's Land)
		var dep_var: Variant = state.get("deployment", {})
		var dep_dict: Dictionary = dep_var if dep_var is Dictionary else {}
		var zones_var: Variant = dep_dict.get("zones", {})
		var zones_dict: Dictionary = zones_var if zones_var is Dictionary else {}
		if not zones_dict.is_empty():
			var nml_col := Color("56c8a8")
			mesh.surface_set_color(nml_col)
			var nml_drawn := false
			for zone_key: Variant in [1, 2, "1", "2"]:
				if not zones_dict.has(zone_key):
					continue
				for seg: Dictionary in DeploymentGeometry.zone_outline_segments(zones_dict[zone_key]):
					var a: Vector2 = seg.get("a", Vector2.ZERO)
					var b: Vector2 = seg.get("b", Vector2.ZERO)
					var on_edge_x := absf(a.x - b.x) < 0.05 and absf(absf(a.x) - hx) < 0.05
					var on_edge_z := absf(a.y - b.y) < 0.05 and absf(absf(a.y) - hz) < 0.05
					if on_edge_x or on_edge_z:
						continue
					mesh.surface_add_vertex(Vector3(a.x, 0.095, a.y))
					mesh.surface_add_vertex(Vector3(b.x, 0.095, b.y))
					nml_drawn = true
			if nml_drawn:
				var z1: Variant = zones_dict.get(1, zones_dict.get("1", null))
				var z2: Variant = zones_dict.get(2, zones_dict.get("2", null))
				var label_pt := Vector2(0.0, -8.5)
				for cand: Vector2 in [Vector2(8.0, -8.0), Vector2(-8.0, 8.0), Vector2(0.0, -8.5), Vector2(0.0, 0.0)]:
					var in_z1 := z1 != null and DeploymentGeometry.point_in_zone(cand, z1, 0.0)
					var in_z2 := z2 != null and DeploymentGeometry.point_in_zone(cand, z2, 0.0)
					if not in_z1 and not in_z2:
						label_pt = cand
						break
				_mission_zones_root.add_child(_make_label(Vector3(label_pt.x, 0.55, label_pt.y), "No Man's Land", nml_col))
	for act_item: Dictionary in active_action_squads:
		var act_center: Vector2 = act_item.center
		_draw_circle(mesh, Vector3(act_center.x, 0.10, act_center.y), float(act_item.radius), Color("f2df83"))
		_mission_zones_root.add_child(_make_label(Vector3(act_center.x, 1.35, act_center.y), "Action: %s" % str(act_item.label), Color("f2df83")))
	mesh.surface_end()
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	_mission_zones_root.add_child(mi)
	add_child(_mission_zones_root)

func _draw_circle(mesh: ImmediateMesh, center: Vector3, radius: float, color: Color) -> void:
	mesh.surface_set_color(color)
	var segments := 48
	for i in segments:
		var a1 := TAU * float(i) / float(segments)
		var a2 := TAU * float(i + 1) / float(segments)
		mesh.surface_add_vertex(center + Vector3(cos(a1) * radius, 0.0, sin(a1) * radius))
		mesh.surface_add_vertex(center + Vector3(cos(a2) * radius, 0.0, sin(a2) * radius))

func _line_material() -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.vertex_color_use_as_albedo = true
	mat.no_depth_test = true
	return mat

func _make_label(pos: Vector3, caption: String, color: Color) -> Label3D:
	var label := Label3D.new()
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.pixel_size = 0.01
	label.font_size = 40
	label.outline_size = 8
	label.outline_modulate = Color("10161b")
	label.modulate = color
	label.text = caption
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.position = pos
	return label
