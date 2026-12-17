extends Node3D
## Local-only distance guides. Host validation remains authoritative.

const Combat = preload("res://scripts/edition_11/combat_scenario.gd")
const BaseGeometry = preload("res://scripts/edition_11/base_geometry.gd")
const Rules = preload("res://scripts/rules.gd")
const Contact = preload("res://scripts/edition_11/contact_movement.gd")
const Terrain = preload("res://scripts/edition_11/terrain.gd")
const FactionInteractiveActions = preload("res://scripts/edition_11/faction_interactive_actions.gd")
const GREEN := Color(0.2, 0.95, 0.65, 0.9)
const BLUE := Color(0.25, 0.65, 1.0, 0.9)
const ORANGE := Color(1.0, 0.6, 0.18, 0.9)
const RED := Color(1.0, 0.25, 0.3, 0.9)
const WHITE := Color(1.0, 0.95, 0.7, 1.0)
const RING_SEGMENTS := 64
var board := PackedVector2Array()
var _board_half := Vector2.ZERO
var static_mesh := ImmediateMesh.new()
var hover_mesh := ImmediateMesh.new()
var material := StandardMaterial3D.new()
var caption := "Select a miniature to see its ranges."
var hover_caption := ""
var hover_error := ""
var hover_error_code := ""
var hover_recovery := ""
var current_range := 0.0
var hover_valid := false
var targets: Dictionary = {}
var static_vertices := 0
var _buffered_hover := false
var _hover_tris: PackedVector3Array = PackedVector3Array()
var _hover_cols: PackedColorArray = PackedColorArray()

func _ready() -> void:
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.vertex_color_use_as_albedo = true
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	for mesh: ImmediateMesh in [static_mesh, hover_mesh]:
		var instance := MeshInstance3D.new()
		instance.mesh = mesh
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(instance)

func _polygon(mesh: ImmediateMesh, points: PackedVector2Array, color: Color, height: float = 0.045) -> void:
	for clipped: PackedVector2Array in Geometry2D.intersect_polygons(points, board):
		var indices := Geometry2D.triangulate_polygon(clipped)
		for i in range(0, indices.size() - 2, 3):
			_emit_tri(mesh, clipped[indices[i]], clipped[indices[i + 1]], clipped[indices[i + 2]], color, height)

func _emit_tri(mesh: ImmediateMesh, a: Vector2, b: Vector2, c: Vector2, color: Color, height: float) -> void:
	if _buffered_hover and mesh == hover_mesh:
		_hover_cols.append(color)
		_hover_tris.append(Vector3(a.x, height, a.y))
		_hover_tris.append(Vector3(b.x, height, b.y))
		_hover_tris.append(Vector3(c.x, height, c.y))
		return
	mesh.surface_set_color(color)
	mesh.surface_set_normal(Vector3.UP)
	mesh.surface_add_vertex(Vector3(a.x, height, a.y))
	mesh.surface_add_vertex(Vector3(b.x, height, b.y))
	mesh.surface_add_vertex(Vector3(c.x, height, c.y))
	if mesh == static_mesh: static_vertices += 3

func _inside_board(point: Vector2) -> bool:
	return absf(point.x) <= _board_half.x and absf(point.y) <= _board_half.y

func _disk(mesh: ImmediateMesh, center: Vector2, radius: float, color: Color, height: float = 0.045) -> void:
	if radius <= 0.001: return
	if absf(center.x) + radius <= _board_half.x and absf(center.y) + radius <= _board_half.y:
		var prev := center + Vector2(radius, 0.0)
		for index in range(1, RING_SEGMENTS + 1):
			var next := center + Vector2.from_angle(index * TAU / float(RING_SEGMENTS)) * radius
			_emit_tri(mesh, center, prev, next, color, height)
			prev = next
		return
	var points := PackedVector2Array()
	for index in range(RING_SEGMENTS): points.append(center + Vector2.from_angle(index * TAU / float(RING_SEGMENTS)) * radius)
	_polygon(mesh, points, color, height)

func _ring(mesh: ImmediateMesh, center: Vector2, radius: float, color: Color, width: float = 0.06, height: float = 0.06) -> void:
	if radius <= 0.001: return
	var inner := maxf(0.0, radius - width)
	for index in range(RING_SEGMENTS):
		var a := Vector2.from_angle(index * TAU / float(RING_SEGMENTS))
		var b := Vector2.from_angle((index + 1) * TAU / float(RING_SEGMENTS))
		var p0 := center + a * radius
		var p1 := center + b * radius
		var p2 := center + b * inner
		var p3 := center + a * inner
		if _inside_board(p0) and _inside_board(p1) and _inside_board(p2) and _inside_board(p3):
			_emit_tri(mesh, p0, p1, p2, color, height)
			_emit_tri(mesh, p0, p2, p3, color, height)
			continue
		if (p0.x < -_board_half.x and p1.x < -_board_half.x and p2.x < -_board_half.x and p3.x < -_board_half.x) or (p0.x > _board_half.x and p1.x > _board_half.x and p2.x > _board_half.x and p3.x > _board_half.x) or (p0.y < -_board_half.y and p1.y < -_board_half.y and p2.y < -_board_half.y and p3.y < -_board_half.y) or (p0.y > _board_half.y and p1.y > _board_half.y and p2.y > _board_half.y and p3.y > _board_half.y):
			continue
		_polygon(mesh, PackedVector2Array([p0, p1, p2, p3]), color, height)

func _line(mesh: ImmediateMesh, first: Vector2, second: Vector2, color: Color, width: float = 0.055, height: float = 0.07) -> void:
	if first.distance_to(second) < 0.001: return
	var normal := (second - first).normalized().orthogonal() * width / 2.0
	var p0 := first + normal
	var p1 := second + normal
	var p2 := second - normal
	var p3 := first - normal
	if _inside_board(p0) and _inside_board(p1) and _inside_board(p2) and _inside_board(p3):
		_emit_tri(mesh, p0, p1, p2, color, height)
		_emit_tri(mesh, p0, p2, p3, color, height)
		return
	_polygon(mesh, PackedVector2Array([p0, p1, p2, p3]), color, height)

func _range(center: Vector2, distance: float, color: Color) -> void:
	var fill := color
	fill.a = 0.14
	_disk(static_mesh, center, distance, fill)
	_ring(static_mesh, center, distance, color)

func _footprint_points(fp: Dictionary, growth: float = 0.0) -> PackedVector2Array:
	var pos: Vector2 = fp.position
	var shape := str(fp.shape)
	if shape == "circle":
		var r := maxf(0.0, float(fp.radius_inches) + growth)
		var pts := PackedVector2Array()
		for idx in range(RING_SEGMENTS):
			pts.append(pos + Vector2.from_angle(idx * TAU / float(RING_SEGMENTS)) * r)
		return pts
	var theta := float(fp.facing)
	var hl := maxf(0.0, float(fp.half_length_inches) + growth)
	var hw := maxf(0.0, float(fp.half_width_inches) + growth)
	if shape == "oval":
		var segs := 48
		var pts := PackedVector2Array()
		for idx in range(segs):
			var ang := idx * TAU / float(segs)
			pts.append(pos + Vector2(hl * cos(ang), hw * sin(ang)).rotated(theta))
		return pts
	if growth <= 0.001:
		var base_hl := maxf(0.0, float(fp.half_length_inches) + growth)
		var base_hw := maxf(0.0, float(fp.half_width_inches) + growth)
		return PackedVector2Array([
			pos + Vector2(base_hl, base_hw).rotated(theta),
			pos + Vector2(-base_hl, base_hw).rotated(theta),
			pos + Vector2(-base_hl, -base_hw).rotated(theta),
			pos + Vector2(base_hl, -base_hw).rotated(theta),
		])
	var core_hl := float(fp.half_length_inches)
	var core_hw := float(fp.half_width_inches)
	var corner_centers: Array[Vector2] = [Vector2(core_hl, core_hw), Vector2(-core_hl, core_hw), Vector2(-core_hl, -core_hw), Vector2(core_hl, -core_hw)]
	var corner_starts: Array[float] = [0.0, PI * 0.5, PI, PI * 1.5]
	var arc_steps := 6
	var pts := PackedVector2Array()
	for c_idx in range(4):
		var c: Vector2 = corner_centers[c_idx]
		var a0: float = corner_starts[c_idx]
		for s in range(arc_steps + 1):
			var ang := a0 + (PI * 0.5) * float(s) / float(arc_steps)
			pts.append(pos + (c + Vector2.from_angle(ang) * growth).rotated(theta))
	return pts

func _footprint_disk(mesh: ImmediateMesh, model: Dictionary, color: Color, height: float = 0.045, growth: float = 0.0) -> void:
	var fp := BaseGeometry.footprint(model)
	if fp.shape == "circle":
		_disk(mesh, fp.position, maxf(0.0, float(fp.radius_inches) + growth), color, height)
		return
	var pts := _footprint_points(fp, growth)
	if pts.size() < 3: return
	var all_inside := true
	for pt: Vector2 in pts:
		if not _inside_board(pt):
			all_inside = false
			break
	if all_inside:
		var c: Vector2 = fp.position
		for i in range(pts.size()):
			_emit_tri(mesh, c, pts[i], pts[(i + 1) % pts.size()], color, height)
	else:
		_polygon(mesh, pts, color, height)

func _footprint_ring(mesh: ImmediateMesh, model: Dictionary, color: Color, width: float = 0.06, height: float = 0.06, growth: float = 0.0) -> void:
	var fp := BaseGeometry.footprint(model)
	if fp.shape == "circle":
		_ring(mesh, fp.position, maxf(0.0, float(fp.radius_inches) + growth), color, width, height)
		return
	var outer := _footprint_points(fp, growth)
	var inner := _footprint_points(fp, growth - width)
	var n := outer.size()
	if n < 3 or inner.size() != n: return
	for i in range(n):
		var next := (i + 1) % n
		var p0 := outer[i]
		var p1 := outer[next]
		var p2 := inner[next]
		var p3 := inner[i]
		if _inside_board(p0) and _inside_board(p1) and _inside_board(p2) and _inside_board(p3):
			_emit_tri(mesh, p0, p1, p2, color, height)
			_emit_tri(mesh, p0, p2, p3, color, height)
			continue
		if (p0.x < -_board_half.x and p1.x < -_board_half.x and p2.x < -_board_half.x and p3.x < -_board_half.x) or (p0.x > _board_half.x and p1.x > _board_half.x and p2.x > _board_half.x and p3.x > _board_half.x) or (p0.y < -_board_half.y and p1.y < -_board_half.y and p2.y < -_board_half.y and p3.y < -_board_half.y) or (p0.y > _board_half.y and p1.y > _board_half.y and p2.y > _board_half.y and p3.y > _board_half.y):
			continue
		_polygon(mesh, PackedVector2Array([p0, p1, p2, p3]), color, height)

func _facing_chevron(mesh: ImmediateMesh, model: Dictionary, color: Color, height: float = 0.075) -> void:
	var fp := BaseGeometry.footprint(model)
	if fp.shape == "circle": return
	var pos: Vector2 = fp.position
	var dir := Vector2.RIGHT.rotated(float(fp.facing))
	var perp := dir.orthogonal()
	var hl := float(fp.half_length_inches)
	var hw := float(fp.half_width_inches)
	var tip := pos + dir * (hl + 0.24)
	var base := pos + dir * maxf(0.0, hl - 0.05)
	var wing := clampf(hw * 0.4, 0.14, 0.28)
	var a := base + perp * wing
	var b := base - perp * wing
	if _inside_board(tip) and _inside_board(a) and _inside_board(b):
		_emit_tri(mesh, tip, a, b, color, height)

func _range_for_model(model: Dictionary, distance: float, color: Color) -> void:
	if BaseGeometry.is_circular(model):
		_range(model.position, distance + float(model.radius), color)
		return
	var fill := color
	fill.a = 0.14
	_footprint_disk(static_mesh, model, fill, 0.045, distance)
	_footprint_ring(static_mesh, model, color, 0.06, 0.06, distance)

func _set_board(state: Dictionary) -> void:
	var half := Rules.half_board(state)
	_board_half = half
	board = PackedVector2Array([Vector2(-half.x, -half.y), Vector2(half.x, -half.y), half, Vector2(-half.x, half.y)])

func rebuild(state: Dictionary, selected: int, combat: bool, player: int, selected_models: Array[int] = []) -> void:
	_set_board(state)
	static_mesh.clear_surfaces()
	hover_mesh.clear_surfaces()
	static_vertices = 0
	current_range = 0.0
	targets.clear()
	hover_caption = ""
	hover_error = ""
	hover_error_code = ""
	hover_recovery = ""
	caption = "Select a miniature to see its ranges."
	if combat and Combat.Mission.actor(state) > 0:
		caption = "Mission preparation: resolve the roll or declaration in Play before continuing."
		return
	if combat and Combat.UnitActions.actor(state) > 0:
		caption = "Unit ability decision: resolve or decline in Play. Placement previews must be confirmed as a whole unit."
		if Combat.UnitActions.pending(state).get("kind", "") == "wound": caption = "Implacable Eradication: choose free wound rerolls in Play, then keep the remaining rolls to continue to saves."
		return
	if combat and not Combat.Reanimation.pending(state).is_empty():
		caption = "Reanimation: choose a destroyed model and preview its return in Play."
		return
	if combat and Combat.Awakened.needs_setup(state):
		caption = "Awakened Dynasty: declare Overlord attachments in Play before deployment."
		return
	if combat and Combat.Doctrines.needs_choice(state):
		caption = "Combat Doctrines: choose a doctrine or no doctrine in Play."
		return
	if combat and Combat.OathOfMoment.needs_choice(state):
		caption = "Oath of Moment: choose an enemy unit in Play before continuing Command."
		return
	if combat and not Combat.Stratagems.pending(state).is_empty():
		caption = "Decision pending • player %d\nResolve the decision in Play to unlock the next action step." % Combat.actor(state)
		return
	if not state.units.has(selected) or state.units[selected].get("wounds", 1) <= 0: return
	var unit: Dictionary = state.units[selected]
	if not unit.get("on_battlefield", true):
		caption = "This unit is in strategic reserves. Use an ingress choice in Play to enter the battlefield."
		return
	static_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES, material)
	_footprint_ring(static_mesh, unit, WHITE, 0.10, 0.06, 0.16)
	_facing_chevron(static_mesh, unit, WHITE, 0.075)
	for extra_id: int in selected_models:
		if extra_id == selected or not state.units.has(extra_id): continue
		var extra_unit: Dictionary = state.units[extra_id]
		if int(extra_unit.get("wounds", 0)) <= 0 or not bool(extra_unit.get("on_battlefield", true)): continue
		_footprint_ring(static_mesh, extra_unit, Color(1.0, 0.88, 0.42, 0.95), 0.08, 0.06, 0.14)
		_facing_chevron(static_mesh, extra_unit, Color(1.0, 0.88, 0.42, 0.95), 0.075)
	if not combat:
		current_range = 0.0 if unit.moved else float(unit.movement)
		_range(unit.position, current_range, GREEN)
		caption = "Model %d • movement %.2f units\nGreen: distance limit. Destination still checks terrain and bases." % [selected, current_range]
	elif state.phase == "deployment":
		caption = "Deployment • player %d\nPlace the selected unit inside its outlined zone; bases must fit and cannot overlap. Confirm each coherent unit before the next one deploys." % Combat.actor(state)
	elif not state.get("pending_hazard", {}).is_empty():
		caption = "Hazardous mortal wounds\nSelect an eligible model in your unit, then allocate one wound. The weapon bearer is not required."
		for id: int in Combat.Hazard.eligible(state): _footprint_ring(static_mesh, state.units[id], GREEN, 0.09, 0.06, 0.18)
	elif not state.get("pending_attack", {}).is_empty():
		caption = "Defender damage allocation\nSelect an eligible model, then use the allocation button. Wounded models must receive damage first."
		var current: Dictionary = state.pending_attack.current
		if current.phase == "precision": caption = "Precision\nAttacker: select a visible character, or decline Precision."
		elif current.phase == "order": caption = "Defender allocation order\nSelect one model from the group you want next. Wounded non-character groups go first; characters go last."
		elif current.steps[current.cursor].kind == "devastating": caption = "Devastating Wounds • no save\nChoose one eligible model for this critical wound. Excess mortal wounds from this attack are discarded."
		for id: int in Combat.Allocation.eligible(state): _footprint_ring(static_mesh, state.units[id], GREEN, 0.09, 0.06, 0.18)
	elif not state.pending_contact.is_empty():
		current_range = Combat.ContactActions.remaining(state, selected)
		_range(unit.position, current_range, ORANGE)
		caption = "%s • model %d • %.2f inches remaining\nPlace models individually, then confirm.\nFinal approach, engagement and coherency are checked on confirmation." % [state.pending_contact.kind.replace("_", " "), selected, current_range]
		if state.pending_contact.locked.has(selected): caption += "\nThis model is locked in base contact."
		if state.pending_contact.kind == "consolidate_objective": caption += "\nObjective: " + state.mission.objectives[state.pending_contact.objective].name + "; finish unengaged and within range."
	else:
		var phase: String = state.phase
		var squad: Dictionary = state.squads[unit.squad]
		if phase == "movement":
			current_range = Combat.movement_remaining(state, selected)
			var unlimited_transdimensional_move: bool = state.pending_move.get("squad", -1) == unit.squad and state.pending_move.get("transdimensional_displacement", false)
			if not unlimited_transdimensional_move: _range(unit.position, current_range, GREEN)
			var spent: float = state.pending_move.get("spent", {}).get(selected, 0.0) if state.pending_move.get("squad", -1) == unit.squad else 0.0
			var maximum := current_range + spent
			var take_to_skies_penalty: float = state.pending_move.get("take_to_skies_penalty", 0.0) if state.pending_move.get("squad", -1) == unit.squad else 0.0
			var take_to_skies_note := "\nTake to the Skies: -2 inches." if take_to_skies_penalty > 0.0 else ("\nTake to the Skies: HOVER ignores the 2-inch reduction." if state.pending_move.get("squad", -1) == unit.squad and state.pending_move.get("take_to_skies", false) else "")
			caption = "Model %d • no maximum movement distance\nTerrain, board edges and bases are checked at the cursor.\nPlace the model, then confirm the squad." % selected if unlimited_transdimensional_move else "Model %d • %.2f / %.2f inches remaining\nGreen: movement limit • links: coherency.\nTerrain and bases are checked at the cursor.%s\nPlace miniatures, then confirm the squad." % [selected, current_range, maximum, take_to_skies_note]
			if unlimited_transdimensional_move:
				caption += "\nFinish more than 8 inches horizontally from every enemy unit."
				if state.pending_move.get("take_to_skies", false): caption += "\nTake to the Skies: FLY models can also pass through terrain."
			if state.pending_move.get("move_type", "") == "desperate_escape": caption += "\nDesperate Escape permits crossing enemy bases; destinations must be free."
			var coherent := Contact.coherent(state, unit.squad)
			caption += "\nSquad coherency: " + ("ready" if coherent else "needs repositioning before confirmation")
			for id: int in Combat.living(state, unit.squad):
				var nearest := -1
				var closest := INF
				for other: int in Combat.living(state, unit.squad):
					if id == other: continue
					var distance := Contact.edge(state.units[id], state.units[other])
					if distance < closest:
						closest = distance
						nearest = other
				if nearest >= 0: _line(static_mesh, state.units[id].position, state.units[nearest].position, GREEN if closest <= 2.001 else RED)
				if id != selected and Contact.edge(unit, state.units[id]) > 9.001: _line(static_mesh, unit.position, state.units[id].position, RED)
			if not state.pending_move.is_empty() and state.pending_move.origins.has(selected):
				var origin_ghost := unit.duplicate(false)
				origin_ghost.position = state.pending_move.origins[selected]
				var origin_facings: Dictionary = state.pending_move.get("origin_facings", {})
				if origin_facings.has(selected):
					origin_ghost.facing = float(origin_facings[selected])
				_footprint_ring(static_mesh, origin_ghost, Color(1, 1, 1, 0.5))
		elif phase in ["shooting", "charge", "fight"]:
			var color := BLUE if phase == "shooting" else ORANGE
			var equipped := Combat.AttackPlan.Equipment.select(state, selected, false)
			current_range = float(equipped.stats.range_inches) if phase == "shooting" and not equipped.has("error") else 12.0 if phase == "charge" else 2.0
			if phase == "charge" and not state.pending_charge.is_empty() and state.pending_charge.squad == unit.squad:
				current_range = minf(12.0, state.pending_charge.maximum)
			_range_for_model(unit, current_range, color)
			caption = "Model %d • %s range %.2f inches from base\n" % [selected, phase, current_range]
			if phase == "shooting" and state.get("varied_equipment", false): caption += "Default equipped profile. Use the planner to select another weapon/profile.\n"
			if phase == "shooting" and Combat.Actions.shooting_blocked(state, unit.squad): caption += "Action started: shooting unavailable until turn end.\n"
			if phase == "charge" and Combat.Actions.charge_blocked(state, unit.squad): caption += "Action started: charges unavailable until turn end.\n"
			caption += "Blue: weapon reach from this miniature.\nGreen target: visible and in range.\nRed target: blocked or beyond range.\nThe squad fires with all eligible models." if phase == "shooting" else "Orange: target-distance guide.\nTargets use the whole squad's distance.\nCharge placement must also be valid." if phase == "charge" else "Orange: engagement reach.\nOnly engaged models contribute attacks.\nFollow the acting-player window."
			for id: int in state.units:
				var target: Dictionary = state.units[id]
				if target.owner == unit.owner or target.wounds <= 0: continue
				var distance := Contact.edge(unit, target)
				if phase == "charge":
					distance = INF
					for member: int in Combat.living(state, unit.squad): distance = minf(distance, Contact.edge(state.units[member], target))
				var in_range: bool = distance <= current_range + 0.001
				var visibility: Dictionary = Combat.Terrain.pair(state, selected, id) if phase == "shooting" else {}
				var clear: bool = phase != "shooting" or visibility.visible
				var cover: bool = phase == "shooting" and Combat.Terrain.benefit_of_cover(state, selected, target.squad)
				targets[id] = {"in_range": in_range, "clear_line": clear, "distance": distance, "cover": cover, "hidden": visibility.get("hidden", false), "detection": visibility.get("detection", 15.0)}
				var tint := GREEN if in_range and clear else RED
				if phase == "charge" and in_range: tint = ORANGE
				if (phase == "shooting" and Combat.Actions.shooting_blocked(state, unit.squad)) or (phase == "charge" and Combat.Actions.charge_blocked(state, unit.squad)): tint = RED
				_footprint_ring(static_mesh, target, tint, 0.08, 0.06, 0.12)
		else:
			caption = "Model %d selected. Range guides appear in Movement, Shooting, Charge and Fight." % selected
		if unit.owner != player: caption += "\nInspecting the opponent's miniature."
		if selected_models.size() > 1:
			var sq_name := str(state.get("squads", {}).get(int(unit.get("squad", -1)), {}).get("name", "Squad"))
			caption = "Formation (%d models · %s): hover to preview, right-click to move.\nShift+Click toggles models · Shift+Q/E rotates formation.\n" % [selected_models.size(), sq_name] + caption
	static_mesh.surface_end()

func _highlight_landing_surfaces(mesh: ImmediateMesh, state: Dictionary, model: Dictionary, target_elevation: float) -> void:
	if target_elevation <= Terrain.EPSILON: return
	var eligible: Array[Dictionary] = []
	for surface: Dictionary in Terrain.surfaces(state):
		if absf(float(surface.get("elevation", 0.0)) - target_elevation) > Terrain.EPSILON: continue
		if not Terrain.can_end_on_surface(model, surface): continue
		eligible.append(surface)
	if eligible.is_empty(): return
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES, material)
	for surface: Dictionary in eligible:
		var bounds: Rect2 = surface.get("bounds", Rect2())
		var elevation := float(surface.get("elevation", target_elevation))
		var fill := GREEN
		fill.a = 0.16
		_polygon(mesh, PackedVector2Array([bounds.position, Vector2(bounds.end.x, bounds.position.y), bounds.end, Vector2(bounds.position.x, bounds.end.y)]), fill, elevation + 0.055)
		var corners: Array[Vector2] = [bounds.position, Vector2(bounds.end.x, bounds.position.y), bounds.end, Vector2(bounds.position.x, bounds.end.y)]
		for index in range(4):
			_line(mesh, corners[index], corners[(index + 1) % 4], GREEN, 0.07, elevation + 0.07)
	mesh.surface_end()

func _vertical_breakdown(origin: Vector2, origin_elevation: float, destination: Vector2, target_elevation: float, ignores_vertical: bool, pivot_fee: float, horizontal_override: float = -1.0) -> String:
	var horizontal := origin.distance_to(destination) if horizontal_override < 0.0 else horizontal_override
	var vertical := absf(target_elevation - origin_elevation)
	var pivot := " + %.0f\" pivot" % pivot_fee if pivot_fee > 0.001 else ""
	if ignores_vertical and vertical > 0.001:
		var total_ignored := horizontal + pivot_fee
		return "%.2f\" horiz + vertical ignored (Take to the Skies / ability)%s = %.2f\"" % [horizontal, pivot, total_ignored]
	if vertical > 0.001:
		var total := horizontal + vertical + pivot_fee
		return "%.2f\" horiz + %.2f\" climb%s = %.2f\"" % [horizontal, vertical, pivot, total]
	var total_flat := horizontal + pivot_fee
	return "%.2f\" horiz%s = %.2f\"" % [horizontal, pivot, total_flat]

func preview(state: Dictionary, selected: int, combat: bool, player: int, destination: Variant, destination_elevation: float = -1.0, destination_facing: float = NAN) -> void:
	_set_board(state)
	hover_mesh.clear_surfaces()
	hover_valid = false
	hover_caption = ""
	hover_error = ""
	hover_error_code = ""
	hover_recovery = ""
	if combat and Combat.UnitActions.actor(state) > 0: return
	if combat and not Combat.Reanimation.pending(state).is_empty(): return
	if combat and Combat.Awakened.needs_setup(state): return
	if combat and Combat.Doctrines.needs_choice(state): return
	if combat and Combat.OathOfMoment.needs_choice(state): return
	if combat and not Combat.Stratagems.pending(state).is_empty(): return
	if destination == null or not destination is Vector2 or not state.units.has(selected): return
	var unit: Dictionary = state.units[selected]
	if unit.get("wounds", 1) <= 0 or not unit.get("on_battlefield", true): return
	if combat and destination_elevation >= 0.0 and (str(state.get("phase", "")) == "movement" or not state.get("pending_contact", {}).is_empty()):
		_highlight_landing_surfaces(hover_mesh, state, unit, destination_elevation)
	var current_facing := float(unit.get("facing", 0.0))
	var target_facing := current_facing if is_nan(destination_facing) else wrapf(destination_facing, -PI, PI)
	var facing_changed := absf(angle_difference(current_facing, target_facing)) > 0.001
	var preview_model := unit.duplicate(false)
	preview_model.position = destination
	preview_model.facing = target_facing
	if combat and state.phase == "deployment":
		var error := Combat.Deployment.command_error(state, player, state.revision)
		if error.is_empty(): error = Combat.Deployment.position_error(state, selected, destination, target_facing)
		hover_valid = error.is_empty()
		hover_error = error
		hover_error_code = "valid" if hover_valid else "deployment_blocked"
		hover_recovery = "" if hover_valid else "Choose another deployment position."
		if not hover_valid and hover_error.is_empty(): hover_error = "Deployment validation did not complete."
		hover_caption = "Valid deployment position" if hover_valid else error
		var half := Rules.half_board(state)
		var extents := BaseGeometry.aabb_half_extents(preview_model)
		if not destination.is_finite() or absf(destination.x) >= half.x + extents.x - 0.001 or absf(destination.y) >= half.y + extents.y - 0.001: return
		hover_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES, material)
		var deploy_tint := GREEN if hover_valid else RED
		_footprint_ring(hover_mesh, preview_model, deploy_tint)
		_facing_chevron(hover_mesh, preview_model, deploy_tint, 0.075)
		hover_mesh.surface_end()
		return
	if combat and (not state.get("pending_attack", {}).is_empty() or not state.get("pending_hazard", {}).is_empty()):
		hover_caption = "Damage allocation: choose an eligible model and use the allocation button."
		return
	if combat and not state.pending_contact.is_empty():
		if unit.owner != player: return
		var error: String = Combat._command_error(state, player, state.revision)
		var contact_validation: Dictionary
		if not error.is_empty():
			contact_validation = {"valid": false, "code": "command_blocked", "reason": error, "recovery": "Resolve the current decision before placing a model."}
		else:
			contact_validation = Combat.ContactActions.validate_segment_result(state, selected, destination, destination_elevation, target_facing)
		hover_valid = bool(contact_validation.get("valid", false))
		hover_error = str(contact_validation.get("reason", "Contact validation failed."))
		hover_error_code = str(contact_validation.get("code", "contact_blocked"))
		hover_recovery = str(contact_validation.get("recovery", "Choose another destination or cancel the move."))
		if not hover_valid and hover_error.is_empty(): hover_error = "Contact validation did not complete."
		var contact_current_elevation := float(unit.get("elevation", 0.0))
		var contact_target_elevation := contact_current_elevation if destination_elevation < 0.0 else destination_elevation
		var contact_ignores_vertical := Combat.Terrain.ignores_vertical_movement(state, selected)
		var contact_pivot := BaseGeometry.pivot_cost(unit, current_facing, target_facing) if (facing_changed and not bool(state.pending_contact.get("pivoted", {}).get(selected, false))) else 0.0
		var contact_breakdown := _vertical_breakdown(unit.position, contact_current_elevation, destination, contact_target_elevation, contact_ignores_vertical, contact_pivot)
		hover_caption = "%s: %s" % [contact_breakdown, "valid contact segment; confirm the squad to check final conditions" if hover_valid else hover_error]
		var tint := ORANGE if hover_valid else RED
		hover_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES, material)
		_line(hover_mesh, unit.position, destination, tint, 0.055, (contact_current_elevation + contact_target_elevation) * 0.5 + 0.07)
		_footprint_ring(hover_mesh, preview_model, tint, 0.06, contact_target_elevation + 0.06)
		_facing_chevron(hover_mesh, preview_model, tint, contact_target_elevation + 0.075)
		hover_mesh.surface_end()
		return
	if combat and state.phase != "movement":
		var target_id := -1
		var closest := 1.0
		for id: int in targets:
			var distance: float = destination.distance_to(state.units[id].position)
			if distance < closest:
				closest = distance
				target_id = id
		if target_id < 0: return
		var info: Dictionary = targets[target_id]
		hover_valid = info.in_range and info.clear_line
		var action_blocked: bool = (state.phase == "shooting" and Combat.Actions.shooting_blocked(state, unit.squad)) or (state.phase == "charge" and Combat.Actions.charge_blocked(state, unit.squad))
		if action_blocked: hover_valid = false
		var tint := (ORANGE if state.phase == "charge" else GREEN) if hover_valid else RED
		hover_caption = "Target %d • %.2f inches • %s" % [target_id, info.distance, "distance check passed" if hover_valid else "blocked by terrain" if not info.clear_line else "beyond range"]
		if action_blocked: hover_caption = "Action started: %s unavailable until turn end." % state.phase
		if info.get("cover", false): hover_caption += "\nTarget squad has cover against this model: BS worsens by 1."
		if info.get("hidden", false): hover_caption += "\nHidden • detection %.0f inches." % info.detection
		hover_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES, material)
		_line(hover_mesh, unit.position, state.units[target_id].position, tint, 0.08)
		_footprint_ring(hover_mesh, state.units[target_id], tint, 0.10, 0.06, 0.18)
		hover_mesh.surface_end()
		return
	if unit.owner != player: return
	var movement_current_elevation := float(unit.get("elevation", 0.0))
	var movement_target_elevation := movement_current_elevation if destination_elevation < 0.0 else destination_elevation
	var movement_validation: Dictionary = Combat.validate_move_result(state, player, selected, destination, state.revision, movement_target_elevation, target_facing) if combat else Rules.validate_move_result(state, player, selected, destination)
	hover_valid = bool(movement_validation.get("valid", false))
	hover_error = str(movement_validation.get("reason", "Movement validation failed."))
	hover_error_code = str(movement_validation.get("code", "movement_blocked"))
	hover_recovery = str(movement_validation.get("recovery", "Choose another destination or cancel the move."))
	if not hover_valid and hover_error.is_empty(): hover_error = "Movement validation did not complete."
	var tint := GREEN if hover_valid else RED
	var movement_distance: float = unit.position.distance_to(destination)
	var move_pivot := 0.0
	var move_ignores_vertical := false
	var horizontal_override := -1.0
	if combat:
		move_ignores_vertical = Combat.Terrain.ignores_vertical_movement(state, selected)
		move_pivot = BaseGeometry.pivot_cost(unit, current_facing, target_facing) if (facing_changed and not bool(state.pending_move.get("pivoted", {}).get(selected, false))) else 0.0
		movement_distance = Combat.Terrain.movement_distance(unit.position, movement_current_elevation, destination, movement_target_elevation, move_ignores_vertical) + move_pivot
		if bool(movement_validation.get("used_pathfinder", false)):
			var vertical_cost := 0.0 if move_ignores_vertical else absf(movement_target_elevation - movement_current_elevation)
			var routed_horizontal := float(movement_validation.get("route_distance", movement_distance)) - move_pivot - vertical_cost
			if routed_horizontal > 0.0:
				horizontal_override = routed_horizontal
				movement_distance = float(movement_validation.get("route_distance", movement_distance))
	var movement_breakdown := _vertical_breakdown(unit.position, movement_current_elevation, destination, movement_target_elevation, move_ignores_vertical, move_pivot, horizontal_override) if combat else "%.2f inches required" % movement_distance
	hover_caption = "%s: %s" % [movement_breakdown, "valid movement segment" if hover_valid else hover_error]
	if combat and hover_valid:
		var projected := state.duplicate(false)
		var projected_units: Dictionary = state.units.duplicate(false)
		var projected_unit: Dictionary = unit.duplicate(false)
		projected_unit["position"] = destination
		projected_unit["elevation"] = movement_target_elevation
		projected_unit["facing"] = target_facing
		projected_units[selected] = projected_unit
		projected["units"] = projected_units
		if not Contact.coherent(projected, unit.squad):
			tint = ORANGE
			hover_caption += " — squad will need repositioning before confirmation"
		if Combat._engaged(projected, unit.squad):
			tint = ORANGE
			hover_caption += " — move must finish unengaged"
	hover_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES, material)
	var line_height := (movement_current_elevation + movement_target_elevation) * 0.5 + 0.07 if combat else 0.07
	var ring_height := movement_target_elevation + 0.06 if combat else 0.06
	_line(hover_mesh, unit.position, destination, tint, 0.07, line_height)
	var fill := tint
	fill.a = 0.28
	_footprint_disk(hover_mesh, preview_model, fill, ring_height - 0.015)
	_footprint_ring(hover_mesh, preview_model, tint, 0.08, ring_height)
	_facing_chevron(hover_mesh, preview_model, tint, ring_height + 0.015)
	hover_mesh.surface_end()

func preview_batch(state: Dictionary, placements: Array, combat: bool, player: int) -> void:
	_set_board(state)
	hover_mesh.clear_surfaces()
	hover_valid = false
	hover_caption = ""
	hover_error = ""
	hover_error_code = ""
	hover_recovery = ""
	if placements.is_empty(): return
	if combat and Combat.UnitActions.actor(state) > 0: return
	if combat and not Combat.Reanimation.pending(state).is_empty(): return
	if combat and Combat.Awakened.needs_setup(state): return
	if combat and Combat.Doctrines.needs_choice(state): return
	if combat and Combat.OathOfMoment.needs_choice(state): return
	if combat and not Combat.Stratagems.pending(state).is_empty(): return
	var delta_sum := Vector2.ZERO
	var valid_entries: Array[Dictionary] = []
	for raw: Variant in placements:
		if not raw is Dictionary: continue
		var entry: Dictionary = raw
		var id := int(entry.get("model", -1))
		if not state.units.has(id): continue
		var unit: Dictionary = state.units[id]
		if int(unit.get("wounds", 0)) <= 0 or not bool(unit.get("on_battlefield", true)): continue
		var dest_val: Variant = entry.get("destination", null)
		if not dest_val is Vector2 or not (dest_val as Vector2).is_finite(): continue
		valid_entries.append({"model": id, "destination": dest_val as Vector2, "destination_elevation": float(entry.get("destination_elevation", -1.0)), "facing": float(entry.get("facing", NAN))})
		delta_sum += (dest_val as Vector2) - (unit.position as Vector2)
	if valid_entries.is_empty(): return
	var avg_dir := delta_sum.normalized() if delta_sum.length() > 0.001 else Vector2.RIGHT
	valid_entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var pa := state.units[int(a.model)].position as Vector2
		var pb := state.units[int(b.model)].position as Vector2
		var da := pa.dot(avg_dir)
		var db := pb.dot(avg_dir)
		return int(a.model) < int(b.model) if is_equal_approx(da, db) else da > db
	)
	var working: Dictionary = state.duplicate(true)
	var revision := int(working.get("revision", 0))
	var moved_count := 0
	var blocked_count := 0
	var first_blocked: Dictionary = {}
	var max_dist := 0.0
	var deploying := combat and str(working.get("phase", "")) == "deployment"
	_hover_tris.clear()
	_hover_cols.clear()
	_buffered_hover = true
	for entry: Dictionary in valid_entries:
		var id := int(entry.model)
		var unit: Dictionary = working.units[id]
		var dest := entry.destination as Vector2
		var elev_req := float(entry.destination_elevation)
		var target_elev := float(unit.get("elevation", 0.0)) if elev_req < 0.0 else elev_req
		var cur_facing := float(unit.get("facing", 0.0))
		var req_facing := float(entry.facing)
		var target_facing := cur_facing if is_nan(req_facing) else wrapf(req_facing, -PI, PI)
		var ok := false
		var reason := ""
		var code := "movement_blocked"
		var recovery := "Choose another destination."
		if deploying:
			reason = Combat.Deployment.command_error(working, player, revision)
			if reason.is_empty():
				reason = Combat.Deployment.position_error(working, id, dest, target_facing)
			ok = reason.is_empty()
			if ok:
				working.units[id].position = dest
				if not is_nan(req_facing): working.units[id].facing = target_facing
				working.deployment.placed[id] = true
			else:
				code = "deployment_blocked"
		elif combat:
			var validation := Combat.validate_move_result(working, player, id, dest, revision, target_elev, req_facing)
			ok = bool(validation.get("valid", false))
			if ok:
				var ignores_v := Combat.Terrain.ignores_vertical_movement(working, id)
				var pivot_fee := BaseGeometry.pivot_cost(unit, cur_facing, target_facing) if (absf(angle_difference(cur_facing, target_facing)) > 0.001 and not bool(working.get("pending_move", {}).get("pivoted", {}).get(id, false))) else 0.0
				max_dist = maxf(max_dist, Combat.Terrain.movement_distance(unit.position, float(unit.get("elevation", 0.0)), dest, target_elev, ignores_v) + pivot_fee)
				Combat._stage_validated_move(working, id, dest, target_elev, req_facing)
			else:
				reason = str(validation.get("reason", "Movement blocked."))
				code = str(validation.get("code", "movement_blocked"))
				recovery = str(validation.get("recovery", "Choose another destination."))
		else:
			var validation := Rules.validate_move_result(working, player, id, dest)
			ok = bool(validation.get("valid", false))
			if ok:
				max_dist = maxf(max_dist, (unit.position as Vector2).distance_to(dest))
				working.units[id].position = dest
				working.units[id].moved = true
			else:
				reason = str(validation.get("reason", "Movement blocked."))
		if ok:
			moved_count += 1
		else:
			blocked_count += 1
			if first_blocked.is_empty():
				first_blocked = {"model": id, "reason": reason, "code": code, "recovery": recovery}
		var preview_model := unit.duplicate(false)
		preview_model.position = dest
		preview_model.facing = target_facing
		var tint := GREEN if ok else RED
		var half := Rules.half_board(state)
		var extents := BaseGeometry.aabb_half_extents(preview_model)
		if dest.is_finite() and absf(dest.x) < half.x + extents.x + 1.0 and absf(dest.y) < half.y + extents.y + 1.0:
			var line_h := (float(unit.get("elevation", 0.0)) + target_elev) * 0.5 + 0.07 if combat else 0.07
			var ring_h := target_elev + 0.06 if combat else 0.06
			_line(hover_mesh, unit.position, dest, tint, 0.055, line_h)
			var fill := tint
			fill.a = 0.24
			_footprint_disk(hover_mesh, preview_model, fill, ring_h - 0.015)
			_footprint_ring(hover_mesh, preview_model, tint, 0.075, ring_h)
			_facing_chevron(hover_mesh, preview_model, tint, ring_h + 0.015)
	_buffered_hover = false
	if not _hover_tris.is_empty():
		hover_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES, material)
		var tri_count: int = _hover_tris.size() / 3
		for t_idx in range(tri_count):
			var base_i: int = t_idx * 3
			hover_mesh.surface_set_color(_hover_cols[t_idx])
			hover_mesh.surface_set_normal(Vector3.UP)
			hover_mesh.surface_add_vertex(_hover_tris[base_i])
			hover_mesh.surface_add_vertex(_hover_tris[base_i + 1])
			hover_mesh.surface_add_vertex(_hover_tris[base_i + 2])
		hover_mesh.surface_end()
	_hover_tris.clear()
	_hover_cols.clear()
	hover_valid = moved_count > 0
	if blocked_count == 0:
		hover_caption = "Formation: %d/%d valid (max %.2f\") — right-click to stage." % [moved_count, valid_entries.size(), max_dist]
		if deploying:
			hover_caption = "Formation deploy: %d/%d valid — right-click to place." % [moved_count, valid_entries.size()]
	elif moved_count > 0:
		hover_caption = "Formation partial: %d/%d valid · %d blocked (Model %d: %s)" % [moved_count, valid_entries.size(), blocked_count, int(first_blocked.model), str(first_blocked.reason)]
	else:
		hover_error = str(first_blocked.get("reason", "Formation move blocked."))
		hover_error_code = str(first_blocked.get("code", "movement_blocked"))
		hover_recovery = str(first_blocked.get("recovery", "Choose another destination."))
		hover_caption = "Formation blocked (0/%d valid): %s" % [valid_entries.size(), hover_error]


## Hover preview while a human faction-action placement is pending.
## Point mode draws the destination marker plus the reach/anchor ring when
## the descriptor carries one; setup cards are tinted by the same scorer
## the backend applies on submit. Direction mode draws the surge vector
## from the acting squad's centroid. Legality is always re-decided by the
## submitted command — an illegal point auto-places deterministically.
func preview_faction_placement(state: Dictionary, descriptor: Dictionary, hit: Vector2, player: int) -> void:
	_set_board(state)
	hover_mesh.clear_surfaces()
	hover_valid = false
	hover_caption = ""
	hover_error = ""
	hover_error_code = ""
	hover_recovery = ""
	var mode := str(descriptor.get("placement_mode", ""))
	if mode.is_empty() or not hit.is_finite():
		return
	var placement_range := float(descriptor.get("placement_range", 0.0))
	var exclusion := float(descriptor.get("placement_exclusion", 0.0))
	hover_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES, material)
	if mode == "direction":
		var centroid := Vector2.ZERO
		var counted := 0
		for unit_id: Variant in state.get("units", {}):
			var unit_dict: Dictionary = state.units[unit_id]
			if int(unit_dict.get("squad", -1)) == int(descriptor.get("squad", -2)) and int(unit_dict.get("wounds", 0)) > 0:
				centroid += unit_dict.get("position", Vector2.ZERO)
				counted += 1
		if counted > 0:
			centroid /= float(counted)
			_line(hover_mesh, centroid, hit, BLUE)
		var fill := BLUE
		fill.a = 0.24
		_disk(hover_mesh, hit, 0.5, fill)
		_ring(hover_mesh, hit, 0.5, BLUE)
		hover_caption = "Move direction — right-click to move that way, or Auto-place."
	else:
		var tint := BLUE
		var score := -1.0
		if exclusion > 0.0:
			score = FactionInteractiveActions.setup_placement_score(state, player, int(descriptor.get("squad", -1)), str(descriptor.get("capability_id", "")), hit)
			if score >= 0.0:
				tint = GREEN
				hover_valid = true
			else:
				tint = RED
		var fill := tint
		fill.a = 0.24
		_disk(hover_mesh, hit, 0.5, fill)
		_ring(hover_mesh, hit, 0.5, tint)
		if placement_range > 0.001:
			_ring(hover_mesh, hit, placement_range, tint)
		if hover_valid:
			hover_caption = "Legal placement — right-click to place, or Auto-place."
		elif exclusion > 0.0:
			hover_caption = "Must stay >%.0f\" from enemy bases — right-click attempts the spot (illegal spots auto-place), or Auto-place." % exclusion
		else:
			hover_caption = "Right-click to place here, or Auto-place."
	hover_mesh.surface_end()
