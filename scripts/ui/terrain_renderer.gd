extends RefCounted
## Shared 3D terrain renderer for live matches, replays, and the Battlefield Editor.
## Renders authoritative gameplay areas/features/surfaces identically everywhere while
## keeping optional visual decorations strictly separate from rules geometry.
## Supports arbitrary convex-polygon mats, rotated ruins, merged area groups and
## exact terrain-objective polygon outlines.

const BaseGeometry = preload("res://scripts/edition_11/base_geometry.gd")
const BoardPrimitives = preload("res://scripts/ui/board_primitives.gd")
const DeploymentGeometry = preload("res://scripts/edition_11/deployment_geometry.gd")
const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")

const DENSE_COLOR := Color("4d7f6b")
const LIGHT_COLOR := Color("d1a04f")
const EXPOSED_COLOR := Color("7b7568")
const MERGED_OUTLINE_COLOR := Color("82d6bc")
const TERRITORY_LINE_COLOR := Color("e8c468")
static var _polygon_materials: Dictionary = {}

const STYLE_PALETTES := {
	"imperial_stone": {
		"stone_trim": Color("829096"),
		"metal_trim": Color("5f6c73"),
		"brass_accent": Color("b89848"),
		"rubble": Color("7d6b57"),
		"rusted_steel": Color("735244"),
	},
	"forged_iron": {
		"stone_trim": Color("566168"),
		"metal_trim": Color("3f4c54"),
		"brass_accent": Color("c7873b"),
		"rubble": Color("544a42"),
		"rusted_steel": Color("8a4d36"),
	},
	"ashen_ruin": {
		"stone_trim": Color("65686b"),
		"metal_trim": Color("474b4f"),
		"brass_accent": Color("9b8756"),
		"rubble": Color("4d4a46"),
		"rusted_steel": Color("5c4a45"),
	},
	"desert_sandstone": {
		"stone_trim": Color("a69374"),
		"metal_trim": Color("736a5a"),
		"brass_accent": Color("c9a227"),
		"rubble": Color("8c7656"),
		"rusted_steel": Color("7d533c"),
	},
}

static func _polygon_material(color: Color) -> StandardMaterial3D:
	var key := color.to_rgba32()
	if _polygon_materials.has(key):
		var cached: Variant = _polygon_materials[key]
		if cached is StandardMaterial3D:
			return cached
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.85
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_polygon_materials[key] = mat
	return mat

static func add_polygon_prism(parent: Node3D, points: PackedVector2Array, y_base: float, height: float, color: Color) -> MeshInstance3D:
	if parent == null or points.size() < 3 or height <= 0.0:
		return null
	var top_y := y_base + height
	var indices := Geometry2D.triangulate_polygon(points)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	if indices.is_empty():
		for index in range(1, points.size() - 1):
			_append_triangle_top(st, points[0], points[index], points[index + 1], top_y)
	else:
		var triangle_index := 0
		while triangle_index + 2 < indices.size():
			_append_triangle_top(st, points[indices[triangle_index]], points[indices[triangle_index + 1]], points[indices[triangle_index + 2]], top_y)
			triangle_index += 3
	for edge_index in range(points.size()):
		var a := points[edge_index]
		var b := points[(edge_index + 1) % points.size()]
		var edge := b - a
		if edge.length_squared() <= 1e-8:
			continue
		var normal_2d := Vector2(edge.y, -edge.x).normalized()
		var normal := Vector3(normal_2d.x, 0.0, normal_2d.y)
		st.set_normal(normal)
		st.add_vertex(Vector3(a.x, y_base, a.y))
		st.add_vertex(Vector3(b.x, y_base, b.y))
		st.add_vertex(Vector3(b.x, top_y, b.y))
		st.add_vertex(Vector3(a.x, y_base, a.y))
		st.add_vertex(Vector3(b.x, top_y, b.y))
		st.add_vertex(Vector3(a.x, top_y, a.y))
	var instance := MeshInstance3D.new()
	instance.mesh = st.commit()
	instance.material_override = _polygon_material(color)
	parent.add_child(instance)
	return instance

static func _append_triangle_top(st: SurfaceTool, a: Vector2, b: Vector2, c: Vector2, y: float) -> void:
	st.set_normal(Vector3.UP)
	st.add_vertex(Vector3(a.x, y, a.y))
	st.add_vertex(Vector3(b.x, y, b.y))
	st.add_vertex(Vector3(c.x, y, c.y))

static func _add_rotated_box(parent: Node3D, bounds: Rect2, local_size: Vector2, rotation_deg: float, y_base: float, height: float, color: Color) -> void:
	if parent == null or local_size.x <= 0.0 or local_size.y <= 0.0 or height <= 0.0:
		return
	var center := bounds.get_center()
	var mesh_instance := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(local_size.x, height, local_size.y)
	mesh_instance.mesh = box
	mesh_instance.position = Vector3(center.x, y_base + height * 0.5, center.y)
	mesh_instance.rotation.y = -deg_to_rad(rotation_deg)
	mesh_instance.material_override = BoardPrimitives.material(color)
	parent.add_child(mesh_instance)

static func _polygon_segments(points: PackedVector2Array) -> Array[Dictionary]:
	var segments: Array[Dictionary] = []
	if points.size() < 2:
		return segments
	for index in range(points.size()):
		segments.append({"a": points[index], "b": points[(index + 1) % points.size()]})
	return segments

static func _record_polygon(record: Dictionary) -> PackedVector2Array:
	var raw: Variant = record.get("polygon", null)
	if raw is PackedVector2Array:
		var raw_polygon: PackedVector2Array = raw
		if raw_polygon.size() >= 3:
			return raw_polygon
	if record.get("bounds", null) is Rect2:
		return BaseGeometry.polygon_from_rect(record.bounds)
	return PackedVector2Array()

static func _category_color(category: String) -> Color:
	match category:
		"dense": return DENSE_COLOR
		"light": return LIGHT_COLOR
		_: return EXPOSED_COLOR

static func sync(terrain_root: Node3D, options: Dictionary) -> void:
	if terrain_root == null:
		return
	for child in terrain_root.get_children():
		terrain_root.remove_child(child)
		child.queue_free()

	var boxes_by_color: Dictionary = {}
	var box_colors: Dictionary = {}

	var show_zones := bool(options.get("show_deployment_zones", false))
	var deployment_zones: Dictionary = options.get("deployment_zones", {})
	if show_zones:
		for owner: Variant in deployment_zones:
			var zone: Variant = deployment_zones[owner]
			var center := DeploymentGeometry.zone_center(zone)
			var owner_int := int(owner) if typeof(owner) in [TYPE_INT, TYPE_FLOAT] else (1 if str(owner) == "attacker" else 2)
			var color: Color = UiTokens.player_theme(owner_int).board
			if DeploymentGeometry.is_rect_zone(zone):
				_queue_outline_rect(boxes_by_color, box_colors, DeploymentGeometry.zone_from_value(zone).rect, 0.12, 0.07, 0.12, color)
			else:
				_outline_segments(terrain_root, DeploymentGeometry.zone_outline_segments(zone), 0.12, 0.07, 0.12, color)
			if options.get("label_deployment_zones", false):
				var label := Label3D.new()
				label.text = "Attacker Zone" if owner_int == 1 else "Defender Zone"
				label.font_size = 36
				label.pixel_size = 0.011
				label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
				label.no_depth_test = true
				label.position = Vector3(center.x, 0.45, center.y)
				label.modulate = color
				label.outline_size = 6
				label.outline_modulate = Color("10161b")
				terrain_root.add_child(label)

	var territory_line: Dictionary = {}
	var territory_line_value: Variant = options.get("territory_line", {})
	if territory_line_value is Dictionary:
		territory_line = territory_line_value
	if not territory_line.is_empty():
		var board_size_value: Variant = options.get("board_size", Vector2(60.0, 44.0))
		var board_size: Vector2 = board_size_value if board_size_value is Vector2 else Vector2(60.0, 44.0)
		_draw_dashed_territory_line(terrain_root, territory_line, board_size)

	var areas: Array = options.get("areas", [])
	var surfaces: Array = options.get("surfaces", [])
	var objectives: Array = options.get("objectives", [])
	var visual_props: Array = options.get("visual_props", [])
	var show_decorations := bool(options.get("show_decorations", true))
	var show_geometry_overlay := bool(options.get("show_geometry_overlay", false))
	var show_annotations := bool(options.get("show_annotations", true))
	var highlighted_uids: Array = options.get("highlighted_uids", [])
	var error_uids: Array = options.get("error_uids", [])
	var annotations_out: Variant = options.get("annotations_out", null)
	var stat_formatter: Callable = options.get("stat_formatter", Callable())

	for area: Dictionary in areas:
		var uid := str(area.get("uid", ""))
		var category := str(area.get("category", "light"))
		var is_error := not uid.is_empty() and uid in error_uids
		var is_selected := not uid.is_empty() and uid in highlighted_uids
		var tint := Color("3e5b54") if category == "dense" else Color("6b6040") if category == "light" else Color("5f584d")
		if is_error:
			tint = Color("b5433b")
		elif is_selected:
			tint = tint.lightened(0.24)
		var bounds: Rect2 = area.get("bounds", Rect2())
		var center := bounds.get_center()
		var area_polygon := _record_polygon(area)
		var max_feature_height := 0.0
		for feature: Dictionary in area.get("features", []):
			var feature_category := str(feature.get("category", category))
			var shape: Rect2 = feature.get("bounds", Rect2())
			var point := shape.get_center()
			var width := shape.size.x
			var depth := shape.size.y
			var local_size_variant: Variant = feature.get("local_size", null)
			var rotation_deg := float(feature.get("rotation_deg", 0.0))
			if local_size_variant is Vector2:
				var local_size_feature: Vector2 = local_size_variant
				if local_size_feature.x > 0.0 and local_size_feature.y > 0.0:
					width = local_size_feature.x
					depth = local_size_feature.y
			var height := float(feature.get("height", 1.0))
			max_feature_height = maxf(max_feature_height, height)
			var wall_color := _category_color(feature_category)
			if is_error:
				wall_color = Color("d95b50")
			elif is_selected:
				wall_color = wall_color.lerp(Color("e8c547"), 0.25)
			if feature.has("polygon"):
				_add_rotated_box(terrain_root, shape, Vector2(width, depth), rotation_deg, 0.0, height, wall_color)
			else:
				_queue_box(boxes_by_color, box_colors, Vector3(shape.size.x, height, shape.size.y), Vector3(point.x, height * 0.5, point.y), wall_color)
			if show_geometry_overlay:
				var outline_color := Color("e8c547") if bool(feature.get("blocks_end", true)) else Color("66c7e8")
				_outline_segments(terrain_root, _polygon_segments(_record_polygon(feature)), height + 0.04, 0.06, 0.08, outline_color)
		if category != "legacy":
			if area.has("polygon"):
				add_polygon_prism(terrain_root, area_polygon, 0.0, 0.03, tint)
			else:
				_queue_box(boxes_by_color, box_colors, Vector3(bounds.size.x, 0.025, bounds.size.y), Vector3(center.x, 0.035, center.y), tint)
			if show_annotations:
				var label := Label3D.new()
				label.text = "%s • %s" % [str(area.get("name", "Terrain")), category.capitalize()]
				label.font_size = 40
				label.pixel_size = 0.009
				label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
				label.no_depth_test = true
				label.position = Vector3(center.x, maxf(0.45, max_feature_height + 0.45), center.y)
				label.modulate = Color("f4ede0")
				label.outline_size = 6
				label.outline_modulate = Color("10161b")
				terrain_root.add_child(label)
				if annotations_out is Array:
					(annotations_out as Array).append(label)
			var group_id := str(area.get("area_group_id", "")).strip_edges()
			if not group_id.is_empty():
				_outline_segments(terrain_root, _polygon_segments(area_polygon), 0.07, 0.05, 0.06, MERGED_OUTLINE_COLOR)
			if show_geometry_overlay and category != "legacy":
				var area_outline := Color("e0584f") if is_error else (Color("f2df83") if is_selected else Color("67d4a8"))
				_outline_segments(terrain_root, _polygon_segments(area_polygon), 0.08, 0.05, 0.07, area_outline)
			elif is_error or is_selected:
				var alert_outline := Color("f05b50") if is_error else Color("e8c547")
				_outline_segments(terrain_root, _polygon_segments(area_polygon), 0.11, 0.07, 0.11, alert_outline)

	for surface: Dictionary in surfaces:
		var bounds: Rect2 = surface.get("bounds", Rect2())
		var center := bounds.get_center()
		var elevation := float(surface.get("elevation", 3.0))
		if surface.has("polygon"):
			add_polygon_prism(terrain_root, _record_polygon(surface), elevation - 0.08, 0.08, Color("73858b"))
		else:
			_queue_box(boxes_by_color, box_colors, Vector3(bounds.size.x, 0.08, bounds.size.y), Vector3(center.x, elevation - 0.04, center.y), Color("73858b"))
		if show_geometry_overlay:
			_outline_segments(terrain_root, _polygon_segments(_record_polygon(surface)), elevation + 0.04, 0.05, 0.07, Color("67d4a8"))
		if show_annotations:
			var label := Label3D.new()
			var elev_text := str(stat_formatter.call(elevation)) if stat_formatter.is_valid() else (str(int(elevation)) if absf(elevation - roundf(elevation)) <= 0.01 else "%.1f" % elevation)
			label.text = "%s · %s in" % [str(surface.name), elev_text]
			label.font_size = 32
			label.pixel_size = 0.009
			label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			label.no_depth_test = true
			label.position = Vector3(center.x, elevation + 0.45, center.y)
			label.modulate = Color("f4ede0")
			label.outline_size = 6
			label.outline_modulate = Color("10161b")
			terrain_root.add_child(label)
			if annotations_out is Array:
				(annotations_out as Array).append(label)

	if show_decorations:
		for prop: Dictionary in visual_props:
			if bool(prop.get("affects_rules", true)):
				continue
			var bounds: Rect2 = prop.get("bounds", Rect2())
			var center := bounds.get_center()
			var height := float(prop.get("height", 0.2))
			var y_base := float(prop.get("y_base", 0.0))
			var style_name := str(prop.get("visual_style", "imperial_stone"))
			var palette: Dictionary = STYLE_PALETTES.get(style_name, STYLE_PALETTES["imperial_stone"])
			var role := str(prop.get("color_role", "stone_trim"))
			var prop_color: Color = palette.get(role, Color("829096"))
			var local_size_variant: Variant = prop.get("local_size", null)
			var has_prop_local_size := false
			var prop_local_size := Vector2.ZERO
			if local_size_variant is Vector2:
				prop_local_size = local_size_variant
				has_prop_local_size = prop_local_size.x > 0.0 and prop_local_size.y > 0.0
			if prop.has("polygon") and has_prop_local_size:
				_add_rotated_box(terrain_root, bounds, prop_local_size, float(prop.get("rotation_deg", 0.0)), y_base, height, prop_color)
			else:
				_queue_box(boxes_by_color, box_colors, Vector3(bounds.size.x, height, bounds.size.y), Vector3(center.x, y_base + height * 0.5, center.y), prop_color)

	for objective: Dictionary in objectives:
		var bounds: Rect2 = objective.get("bounds", Rect2())
		var controller := int(objective.get("controller", 0))
		var tint: Color = UiTokens.player_theme(controller).board if controller in [1, 2] else UiTokens.GOLD_BRIGHT
		var objective_polygons: Variant = objective.get("polygons", null)
		var merged_outlines: Array[PackedVector2Array] = []
		if objective_polygons is Array:
			merged_outlines = _merged_objective_polygons(objective_polygons)
		if not merged_outlines.is_empty():
			for outline: PackedVector2Array in merged_outlines:
				_outline_segments(terrain_root, _polygon_segments(outline), 0.10, 0.06, 0.08, tint)
		else:
			_queue_outline_rect(boxes_by_color, box_colors, bounds, 0.10, 0.06, 0.08, tint)
		if show_annotations:
			var role_label := _objective_role_label(objective)
			if not role_label.is_empty():
				var role_center := bounds.get_center() if bounds.size.x > 0.0 and bounds.size.y > 0.0 else _objective_polygon_center(merged_outlines)
				var role_marker := Label3D.new()
				role_marker.text = role_label
				role_marker.font_size = 56
				role_marker.pixel_size = 0.018
				role_marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
				role_marker.no_depth_test = true
				role_marker.position = Vector3(role_center.x, 0.9, role_center.y)
				role_marker.modulate = _objective_role_color(str(objective.get("role", "")))
				role_marker.outline_size = 12
				role_marker.outline_modulate = Color("10161b")
				terrain_root.add_child(role_marker)
				if annotations_out is Array:
					var annotation_list: Array = annotations_out
					annotation_list.append(role_marker)

	for key: int in boxes_by_color:
		var batch: Array[Dictionary] = boxes_by_color[key]
		BoardPrimitives.add_batched_boxes(terrain_root, batch, box_colors[key], terrain_root)

	var render_layer := int(options.get("render_layer", 1))
	if render_layer != 1:
		_apply_render_layer(terrain_root, render_layer)

static func _objective_role_label(objective: Dictionary) -> String:
	match str(objective.get("role", "")):
		"attacker": return "HOME P1"
		"defender": return "HOME P2"
		"expansion": return "EXP"
		"central": return "CENTER"
		_: return ""

static func _objective_role_color(role: String) -> Color:
	match role:
		"attacker": return UiTokens.player_bright(1)
		"defender": return UiTokens.player_bright(2)
		"central": return UiTokens.GOLD_BRIGHT
		_: return Color("f4ede0")

static func _objective_polygon_center(polygons: Array[PackedVector2Array]) -> Vector2:
	var total := Vector2.ZERO
	var count := 0
	for polygon: PackedVector2Array in polygons:
		for point: Vector2 in polygon:
			total += point
			count += 1
	return total / float(maxi(1, count))

static func _merged_objective_polygons(raw_polygons: Variant) -> Array[PackedVector2Array]:
	var merged: Array[PackedVector2Array] = []
	if not raw_polygons is Array:
		return merged
	for raw: Variant in raw_polygons:
		var polygon := _coerce_objective_polygon(raw)
		if polygon.size() < 3:
			continue
		var absorbed := false
		for index in range(merged.size()):
			var union := Geometry2D.merge_polygons(merged[index], polygon)
			if union.size() == 1 and (union[0] as PackedVector2Array).size() >= 3:
				merged[index] = union[0]
				absorbed = true
				break
		if not absorbed:
			merged.append(polygon)
	return merged

static func _coerce_objective_polygon(raw: Variant) -> PackedVector2Array:
	var out := PackedVector2Array()
	if raw is PackedVector2Array:
		var raw_polygon: PackedVector2Array = raw
		out = raw_polygon.duplicate()
	elif raw is Array:
		var raw_points: Array = raw
		for point_variant: Variant in raw_points:
			if point_variant is Vector2:
				var point_value: Vector2 = point_variant
				out.append(point_value)
			elif point_variant is Array:
				var pair_value: Array = point_variant
				if pair_value.size() >= 2:
					out.append(Vector2(float(pair_value[0]), float(pair_value[1])))
	return out

static func _clip_territory_line(start: Vector2, finish: Vector2, board_size: Vector2) -> Array[Vector2]:
	var board_rect := Rect2(-board_size * 0.5, board_size)
	var board_polygon := BaseGeometry.polygon_from_rect(board_rect)
	var interval := BaseGeometry.clip_segment_polygon(start, finish, board_polygon)
	if interval.x < 0.0 or interval.y < 0.0 or interval.y <= interval.x:
		return []
	var delta := finish - start
	return [start + delta * interval.x, start + delta * interval.y]

static func _draw_dashed_territory_line(parent: Node3D, territory_line: Dictionary, board_size: Vector2 = Vector2(60.0, 44.0)) -> void:
	var raw_a: Variant = territory_line.get("a", null)
	var raw_b: Variant = territory_line.get("b", null)
	if not raw_a is Vector2 or not raw_b is Vector2:
		return
	var clipped := _clip_territory_line(raw_a, raw_b, board_size)
	if clipped.size() != 2:
		return
	var start: Vector2 = clipped[0]
	var finish: Vector2 = clipped[1]
	var delta := finish - start
	var length := delta.length()
	if length <= 0.1:
		return
	var direction := delta / length
	var dash_length := 1.4
	var gap_length := 0.9
	var cursor := 0.0
	while cursor < length:
		var segment_end := minf(cursor + dash_length, length)
		_outline_segments(parent, [{"a": start + direction * cursor, "b": start + direction * segment_end}], 0.14, 0.05, 0.08, TERRITORY_LINE_COLOR)
		cursor += dash_length + gap_length

static func _apply_render_layer(node: Node, render_layer: int) -> void:
	for child: Node in node.get_children():
		if child is VisualInstance3D:
			(child as VisualInstance3D).layers = render_layer
		_apply_render_layer(child, render_layer)

static func _queue_box(boxes_by_color: Dictionary, box_colors: Dictionary, size: Vector3, at: Vector3, color: Color) -> void:
	var key := color.to_rgba32()
	if not boxes_by_color.has(key):
		var typed: Array[Dictionary] = []
		boxes_by_color[key] = typed
		box_colors[key] = color
	var bucket: Array[Dictionary] = boxes_by_color[key]
	bucket.append({"size": size, "at": at})


static func _queue_outline_rect(boxes_by_color: Dictionary, box_colors: Dictionary, rect: Rect2, y: float, height: float, thickness: float, color: Color) -> void:
	var center := rect.get_center()
	for offset: float in [-1.0, 1.0]:
		_queue_box(boxes_by_color, box_colors, Vector3(rect.size.x, height, thickness), Vector3(center.x, y, center.y + offset * rect.size.y / 2.0), color)
		_queue_box(boxes_by_color, box_colors, Vector3(thickness, height, rect.size.y), Vector3(center.x + offset * rect.size.x / 2.0, y, center.y), color)


static func _outline_rect(parent: Node3D, rect: Rect2, y: float, height: float, thickness: float, color: Color) -> void:
	_outline_segments(parent, _polygon_segments(BaseGeometry.polygon_from_rect(rect)), y, height, thickness, color)

static func _outline_segments(parent: Node3D, segments: Array[Dictionary], y: float, height: float, thickness: float, color: Color) -> void:
	var mat := BoardPrimitives.material(color)
	for seg: Dictionary in segments:
		var a: Vector2 = seg.a
		var b: Vector2 = seg.b
		var seg_len := a.distance_to(b)
		if seg_len <= 0.01:
			continue
		var mid := 0.5 * (a + b)
		var mesh := MeshInstance3D.new()
		var shape := BoxMesh.new()
		shape.size = Vector3(seg_len, height, thickness)
		mesh.mesh = shape
		mesh.position = Vector3(mid.x, y, mid.y)
		mesh.rotation.y = -atan2(b.y - a.y, b.x - a.x)
		mesh.material_override = mat
		parent.add_child(mesh)
