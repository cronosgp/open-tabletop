extends RefCounted
## Shared 3D tabletop surface, procedural battle mat, and beveled frame builder.
## Used identically by live matches (MainScreenFlow) and the Battlefield Editor.

const BoardPrimitives = preload("res://scripts/ui/board_primitives.gd")
const TerrainMaterials = preload("res://scripts/ui/terrain_materials.gd")


static func build(
	board_root: Node3D,
	size: Vector2,
	theme_id: String = "ferrocrete_ruins",
	grid_opacity: float = -1.0,
	render_layer: int = 1
) -> void:
	if board_root == null:
		return
	for child: Node in board_root.get_children():
		board_root.remove_child(child)
		child.queue_free()

	var safe_size := Vector2(maxf(12.0, size.x), maxf(12.0, size.y))
	var spec := TerrainMaterials.board_theme_spec(theme_id)

	# 1. Playable tabletop mat (top face flush at y = 0.0)
	var mat_slab := MeshInstance3D.new()
	mat_slab.name = "BattleMat"
	mat_slab.mesh = BoardPrimitives.box_mesh(Vector3(safe_size.x, 0.28, safe_size.y))
	mat_slab.position = Vector3(0.0, -0.14, 0.0)
	mat_slab.material_override = TerrainMaterials.battle_mat_material(theme_id, safe_size, grid_opacity)
	mat_slab.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	board_root.add_child(mat_slab)

	# 2. Outer tabletop bevel frame (recessed slightly below y = 0.0 so mat edges stay sharp)
	var frame_color: Color = spec.get("frame_color", Color("1b2026"))
	var frame_mat := StandardMaterial3D.new()
	frame_mat.albedo_color = frame_color
	frame_mat.roughness = 0.78
	frame_mat.metallic = 0.12
	var frame := MeshInstance3D.new()
	frame.name = "TableFrame"
	frame.mesh = BoardPrimitives.box_mesh(Vector3(safe_size.x + 1.8, 0.34, safe_size.y + 1.8))
	frame.position = Vector3(0.0, -0.21, 0.0)
	frame.material_override = frame_mat
	frame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	board_root.add_child(frame)

	# 3. Playable perimeter rim rails + metallic corner brackets
	var major_col_val: Variant = spec.get("major_grid_color", Color("7d94a6"))
	var major_col: Color = major_col_val if major_col_val is Color else Color("7d94a6")
	var rim_color: Color = major_col.darkened(0.18)
	var border_boxes: Array[Dictionary] = []
	var hx := safe_size.x * 0.5
	var hz := safe_size.y * 0.5
	for side: float in [-1.0, 1.0]:
		border_boxes.append({"size": Vector3(0.06, 0.03, safe_size.y + 0.06), "at": Vector3(side * (hx + 0.03), -0.005, 0.0)})
		border_boxes.append({"size": Vector3(safe_size.x + 0.06, 0.03, 0.06), "at": Vector3(0.0, -0.005, side * (hz + 0.03))})
	BoardPrimitives.add_batched_boxes(board_root, border_boxes, rim_color, board_root)

	var bracket_color: Color = spec.get("bracket_color", Color("8f7642"))
	var bracket_mat := StandardMaterial3D.new()
	bracket_mat.albedo_color = bracket_color
	bracket_mat.metallic = 0.78
	bracket_mat.roughness = 0.38
	var bracket_boxes: Array[Dictionary] = []
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			bracket_boxes.append({"size": Vector3(1.5, 0.055, 0.24), "at": Vector3(sx * (hx + 0.12), -0.025, sz * (hz + 0.72))})
			bracket_boxes.append({"size": Vector3(0.24, 0.055, 1.5), "at": Vector3(sx * (hx + 0.72), -0.025, sz * (hz + 0.12))})
	BoardPrimitives.add_batched_boxes(board_root, bracket_boxes, bracket_color, board_root)
	# Upgrade the last child (corner brackets) to metallic finish
	if board_root.get_child_count() > 0:
		var last_child := board_root.get_child(board_root.get_child_count() - 1)
		if last_child is MeshInstance3D:
			(last_child as MeshInstance3D).material_override = bracket_mat

	if render_layer != 1:
		_apply_render_layer(board_root, render_layer)


static func _apply_render_layer(node: Node, render_layer: int) -> void:
	for child: Node in node.get_children():
		if child is VisualInstance3D:
			(child as VisualInstance3D).layers = render_layer
		_apply_render_layer(child, render_layer)
