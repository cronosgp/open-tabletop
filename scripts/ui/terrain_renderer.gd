extends RefCounted
## Shared 3D terrain renderer for live matches, replays, and the Battlefield Editor.
## Renders authoritative gameplay areas/features/surfaces identically everywhere while
## keeping optional visual decorations strictly separate from rules geometry.

const BoardPrimitives = preload("res://scripts/ui/board_primitives.gd")
const DeploymentGeometry = preload("res://scripts/edition_11/deployment_geometry.gd")
const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")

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

	var areas: Array = options.get("areas", [])
	var surfaces: Array = options.get("surfaces", [])
	var objectives: Array = options.get("objectives", [])
	var visual_props: Array = options.get("visual_props", [])
	var show_decorations := bool(options.get("show_decorations", true))
	var show_geometry_overlay := bool(options.get("show_geometry_overlay", false))
	var show_annotations := bool(options.get("show_annotations", true))
	var highlighted_uids: Array = options.get("highlighted_uids", [])
	var error_uids: Array = options.get("error_uids", [])
	var annotations_out = options.get("annotations_out", null)
	var stat_formatter: Callable = options.get("stat_formatter", Callable())

	for area: Dictionary in areas:
		var uid := str(area.get("uid", ""))
		var category := str(area.get("category", "light"))
		var is_error := not uid.is_empty() and uid in error_uids
		var is_selected := not uid.is_empty() and uid in highlighted_uids
		var tint := Color("596b73") if category == "dense" else Color("72714a") if category == "light" else Color("6f5e4d")
		if is_error:
			tint = Color("b5433b")
		elif is_selected:
			tint = tint.lightened(0.24)
		var bounds: Rect2 = area.bounds
		var center := bounds.get_center()
		var max_feature_height := 0.0
		for feature: Dictionary in area.get("features", []):
			var shape: Rect2 = feature.bounds
			var point := shape.get_center()
			var height := float(feature.get("height", 1.0))
			max_feature_height = maxf(max_feature_height, height)
			var wall_color := tint.lightened(0.15)
			if is_error:
				wall_color = Color("d95b50")
			elif is_selected:
				wall_color = wall_color.lerp(Color("e8c547"), 0.25)
			_queue_box(boxes_by_color, box_colors, Vector3(shape.size.x, height, shape.size.y), Vector3(point.x, height / 2.0, point.y), wall_color)
			if show_geometry_overlay:
				_queue_outline_rect(boxes_by_color, box_colors, shape, height + 0.04, 0.06, 0.08, Color("e8c547") if bool(feature.get("blocks_end", true)) else Color("66c7e8"))
		if category != "legacy":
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
					annotations_out.append(label)
		if show_geometry_overlay and category != "legacy":
			_queue_outline_rect(boxes_by_color, box_colors, bounds, 0.08, 0.05, 0.07, Color("e0584f") if is_error else (Color("f2df83") if is_selected else Color("67d4a8")))
		elif is_error or is_selected:
			_queue_outline_rect(boxes_by_color, box_colors, bounds, 0.11, 0.07, 0.11, Color("f05b50") if is_error else Color("e8c547"))

	for surface: Dictionary in surfaces:
		var bounds: Rect2 = surface.bounds
		var center := bounds.get_center()
		var elevation := float(surface.get("elevation", 3.0))
		_queue_box(boxes_by_color, box_colors, Vector3(bounds.size.x, 0.08, bounds.size.y), Vector3(center.x, elevation - 0.04, center.y), Color("73858b"))
		if show_geometry_overlay:
			_queue_outline_rect(boxes_by_color, box_colors, bounds, elevation + 0.04, 0.05, 0.07, Color("67d4a8"))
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
				annotations_out.append(label)

	if show_decorations:
		for prop: Dictionary in visual_props:
			if bool(prop.get("affects_rules", true)):
				continue
			var bounds: Rect2 = prop.bounds
			var center := bounds.get_center()
			var height := float(prop.get("height", 0.2))
			var y_base := float(prop.get("y_base", 0.0))
			var style_name := str(prop.get("visual_style", "imperial_stone"))
			var palette: Dictionary = STYLE_PALETTES.get(style_name, STYLE_PALETTES["imperial_stone"])
			var role := str(prop.get("color_role", "stone_trim"))
			var prop_color: Color = palette.get(role, Color("829096"))
			_queue_box(boxes_by_color, box_colors, Vector3(bounds.size.x, height, bounds.size.y), Vector3(center.x, y_base + height * 0.5, center.y), prop_color)

	for objective: Dictionary in objectives:
		var bounds: Rect2 = objective.bounds
		var controller := int(objective.get("controller", 0))
		var tint: Color = UiTokens.player_theme(controller).board if controller in [1, 2] else UiTokens.GOLD_BRIGHT
		_queue_outline_rect(boxes_by_color, box_colors, bounds, 0.10, 0.06, 0.08, tint)

	for key: int in boxes_by_color:
		var batch: Array[Dictionary] = boxes_by_color[key]
		BoardPrimitives.add_batched_boxes(terrain_root, batch, box_colors[key], terrain_root)

	var render_layer := int(options.get("render_layer", 1))
	if render_layer != 1:
		_apply_render_layer(terrain_root, render_layer)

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
	(boxes_by_color[key] as Array[Dictionary]).append({"size": size, "at": at})


static func _queue_outline_rect(boxes_by_color: Dictionary, box_colors: Dictionary, rect: Rect2, y: float, height: float, thickness: float, color: Color) -> void:
	var center := rect.get_center()
	for offset in [-1.0, 1.0]:
		_queue_box(boxes_by_color, box_colors, Vector3(rect.size.x, height, thickness), Vector3(center.x, y, center.y + offset * rect.size.y / 2.0), color)
		_queue_box(boxes_by_color, box_colors, Vector3(thickness, height, rect.size.y), Vector3(center.x + offset * rect.size.x / 2.0, y, center.y), color)


static func _outline_rect(parent: Node3D, rect: Rect2, y: float, height: float, thickness: float, color: Color) -> void:
	var center := rect.get_center()
	for offset in [-1.0, 1.0]:
		BoardPrimitives.box(parent, Vector3(rect.size.x, height, thickness), Vector3(center.x, y, center.y + offset * rect.size.y / 2.0), color, parent)
		BoardPrimitives.box(parent, Vector3(thickness, height, rect.size.y), Vector3(center.x + offset * rect.size.x / 2.0, y, center.y), color, parent)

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
