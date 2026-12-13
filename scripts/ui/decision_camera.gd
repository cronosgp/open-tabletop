extends RefCounted
## Camera-only subject selection and viewport fitting. Never executes a rule command.
const Combat = preload("res://scripts/edition_11/combat_scenario.gd")

static func models(state: Dictionary, squads: Array) -> Array[int]:
	var result: Array[int] = []
	for id: int in state.get("units", {}):
		var unit: Dictionary = state.units[id]
		if unit.squad in squads and unit.wounds > 0 and unit.get("on_battlefield", true): result.append(id)
	return result

static func subject(state: Dictionary, selected: int, draft: Dictionary, context: Dictionary, actor_override: int = -2) -> Dictionary:
	var squads: Array = []
	var key := ""
	var overview := false
	var actor := actor_override if actor_override >= -1 else Combat.actor(state)
	var window := Combat.UnitActions.pending(state)
	var declaration: Dictionary = window.get("declaration", {})
	if context.get("defense", false):
		var hazard: Dictionary = state.get("pending_hazard", {})
		if not hazard.is_empty():
			var ids := Combat.Hazard.eligible(state)
			return {"key": "hazard:%d:%s" % [actor, str(hazard.get("squad", ""))], "models": ids}
		var current: Dictionary = state.get("pending_attack", {}).get("current", {})
		if not current.is_empty():
			squads = [current.target]
			key = "defense:%d:%s:%d" % [current.target, str(current.phase), actor]
	elif context.get("reaction", false):
		var roll_window := Combat.Stratagems.pending(state)
		var squad := int(roll_window.get("squad", context.get("reaction_squad", -1)))
		squads = [squad]
		key = "reaction:%s:%d:%d" % [str(roll_window.get("kind", "")), squad, actor]
	elif not declaration.is_empty():
		squads = [int(declaration.get("squad", -1))]
		for entry: Dictionary in declaration.get("entries", []):
			var target := int(entry.get("target", -1))
			if target not in squads: squads.append(target)
		key = "declaration:%s:%s:%d" % [str(window.get("kind", "")), str(squads), actor]
	elif context.has("overwatch_squad"):
		squads = [int(context.overwatch_squad)]
		key = "overwatch:%d:%d" % [squads[0], actor]
	elif context.get("contact", false) and not state.get("pending_contact", {}).is_empty():
		var contact: Dictionary = state.pending_contact
		squads = [contact.squad]
		squads.append_array(contact.get("targets", []))
		key = "contact:%s:%s:%d" % [str(contact.kind), str(squads), actor]
	elif context.get("contact", false) and not state.get("pending_charge", {}).is_empty():
		squads = [state.pending_charge.squad]
		squads.append_array(state.pending_charge.get("targets", []))
		key = "charge-targets:%s:%d" % [str(squads), actor]
	elif context.get("movement", false) and not state.get("pending_move", {}).is_empty():
		squads = [state.pending_move.squad]
		key = "move:%d:%d" % [squads[0], actor]
	elif context.get("attack", false) and not draft.is_empty():
		squads = [draft.squad]
		var target := int(context.get("attack_target", -1))
		if state.squads.has(target) and target not in squads: squads.append(target)
		for entry: Dictionary in draft.get("entries", []):
			var entry_target := int(entry.get("target", -1))
			if state.squads.has(entry_target) and entry_target not in squads: squads.append(entry_target)
		if squads.size() == 1:
			var origin_id := selected if state.get("units", {}).has(selected) and int(state.units[selected].get("squad", -1)) == int(draft.squad) else -1
			if origin_id < 0:
				var draft_models := models(state, [draft.squad])
				origin_id = draft_models[0] if not draft_models.is_empty() else -1
			if origin_id >= 0:
				var nearest := _nearest_enemy_squad(state, Vector2(state.units[origin_id].position), actor)
				if nearest >= 0 and nearest not in squads: squads.append(nearest)
		key = "plan:%s:%d" % [str(squads), actor]
	elif context.get("deployment", false):
		var squad := Combat.Deployment.current(state)
		squads = [squad]
		key = "deploy:%d:%d" % [squad, actor]
	elif context.get("ordinary", false) and state.units.has(selected) and int(state.units[selected].get("owner", 0)) == actor and not _squad_acted(state, selected) and str(state.get("phase", "")) != "movement":
		# Movement selection frames the whole acting army (fallback below) so
		# every squad and destination stays visible; close-ups occur at pending-move.
		# Shooting selection frames the selected shooter and nearest enemy.
		var unit: Dictionary = state.units[selected]
		squads = [unit.squad]
		if str(state.get("phase", "")) == "shooting":
			# Frame the likeliest target too: right-click assignment needs the
			# enemy visible, not just the shooter's close-up.
			var best_squad := _nearest_enemy_squad(state, Vector2(unit.position), actor)
			if best_squad >= 0 and best_squad not in squads:
				squads.append(best_squad)
		key = "unit:%s:%s:%d" % [str(state.get("phase", "")), str(squads), actor]
	elif actor in [1, 2]:
		# No specific subject (phase start, invalid/enemy selection): frame
		# the acting army instead of leaving the previous decision's camera.
		var army_squads: Array[int] = []
		for unit_variant in state.get("units", {}).values():
			if typeof(unit_variant) != TYPE_DICTIONARY: continue
			var unit: Dictionary = unit_variant
			if int(unit.get("owner", 0)) == actor and int(unit.get("wounds", 0)) > 0 and bool(unit.get("on_battlefield", true)):
				var squad_id := int(unit.get("squad", -1))
				if squad_id >= 0 and squad_id not in army_squads:
					army_squads.append(squad_id)
		army_squads.sort()
		squads = army_squads
		if not squads.is_empty():
			if str(state.get("phase", "")) in ["start_turn", "command"]:
				key = "turn-start:%d:%d:%s" % [int(state.get("round", 0)), actor, str(squads)]
			else:
				key = "army:%s:%d:%d:%s" % [str(state.get("phase", "")), int(state.get("round", 0)), actor, str(squads)]
			overview = true
	return {"key": key, "models": models(state, squads), "overview": overview}

static func _nearest_enemy_squad(state: Dictionary, origin_pos: Vector2, actor: int) -> int:
	var best_squad := -1
	var best_dist := INF
	for other_id: int in state.get("units", {}):
		var other: Dictionary = state.units[other_id]
		if int(other.get("owner", 0)) == actor or int(other.get("wounds", 0)) <= 0 or not bool(other.get("on_battlefield", true)): continue
		var d: float = origin_pos.distance_to(Vector2(other.position))
		if d < best_dist:
			best_dist = d
			best_squad = int(other.get("squad", -1))
	return best_squad

static func _squad_acted(state: Dictionary, model: int) -> bool:
	if not state.get("units", {}).has(model):
		return false
	var squad_data: Dictionary = state.get("squads", {}).get(int(state.units[model].get("squad", -1)), {})
	if squad_data.is_empty():
		return false
	match str(state.get("phase", "")):
		"movement":
			return bool(squad_data.get("moved", false)) or bool(squad_data.get("advanced", false)) or bool(squad_data.get("fell_back", false))
		"shooting":
			return bool(squad_data.get("shot", false))
		"charge":
			return bool(squad_data.get("charged", false)) or bool(squad_data.get("charge_declared", false))
		"fight":
			return bool(squad_data.get("fought", false))
	return false

static func points(state: Dictionary, ids: Array) -> Array[Vector3]:
	var result: Array[Vector3] = []
	for id: int in ids:
		if not state.units.has(id): continue
		var unit: Dictionary = state.units[id]
		if unit.wounds <= 0 or not unit.get("on_battlefield", true): continue
		var p: Vector2 = unit.position
		var radius := float(unit.get("radius", 0.5))
		var floor_height := float(unit.get("elevation", 0.0))
		for x: float in [-radius, radius]:
			for z: float in [-radius, radius]:
				for y: float in [0.0, 2.5]: result.append(Vector3(p.x + x, floor_height + y, p.y + z))
	return result

static func max_zoom(state: Dictionary) -> float:
	var size: Vector2 = state.get("board_size", Vector2(30, 20))
	return maxf(55.0, size.length() * 1.5)

static func _orient(camera: Camera3D, pivot: Node3D, zoom: float, angle: float) -> void:
	camera.position = Vector3(sin(angle) * zoom, zoom * 0.85, cos(angle) * zoom)
	camera.look_at(pivot.global_position, Vector3.UP)
	pivot.force_update_transform()
	camera.force_update_transform()

static func plan(camera: Camera3D, pivot: Node3D, state: Dictionary, ids: Array, board_area: Rect2, angle: float, overview: bool = false) -> Dictionary:
	return plan_points(camera, pivot, state, points(state, ids), board_area, angle, overview)

static func plan_points(camera: Camera3D, pivot: Node3D, state: Dictionary, vertices: Array[Vector3], board_area: Rect2, angle: float, overview: bool = false) -> Dictionary:
	var area := board_area.grow(-24.0)
	if vertices.is_empty() or area.size.x < 100.0 or area.size.y < 100.0: return {}
	var center := Vector3.ZERO
	for point: Vector3 in vertices: center += point
	center /= vertices.size()
	center.y = 0.0
	var start_zoom := clampf(22.0, 14.0, max_zoom(state)) if overview else 14.0
	var ceiling := -1.0
	var result := _fit_vertices(camera, pivot, state, vertices, area, angle, center, start_zoom, ceiling)
	if result.is_empty() and vertices.size() > 8:
		# Partial fit: a wide subject (whole army) may never fit at max zoom.
		# Frame the largest centre-nearest subset that fits instead of
		# leaving the previous decision's camera in place.
		var sorted: Array[Vector3] = vertices.duplicate()
		sorted.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.distance_to(center) < b.distance_to(center))
		for fraction: float in [0.85, 0.7, 0.5, 0.4]:
			var keep := maxi(8, int(ceil(float(vertices.size()) * fraction)))
			var subset: Array[Vector3] = []
			for i: int in range(mini(keep, sorted.size())):
				subset.append(sorted[i])
			result = _fit_vertices(camera, pivot, state, subset, area, angle, center, start_zoom, ceiling)
			if not result.is_empty():
				break
	return result

static func _fit_vertices(camera: Camera3D, pivot: Node3D, state: Dictionary, vertices: Array[Vector3], area: Rect2, angle: float, center: Vector3, start_zoom: float = 14.0, zoom_ceiling: float = -1.0) -> Dictionary:
	var old_position := pivot.position
	var old_camera := camera.transform
	var result := {}
	var maximum := zoom_ceiling if zoom_ceiling > 0.0 else max_zoom(state)
	var candidate := clampf(start_zoom, 14.0, maximum)
	# Probe the existing projection synchronously, then restore the camera exactly.
	# No render frame or rule command occurs while probing.
	for _attempt in 32:
		pivot.position = old_position
		_orient(camera, pivot, candidate, angle)
		var hit: Variant = Plane(Vector3.UP, 0).intersects_ray(camera.project_ray_origin(area.get_center()), camera.project_ray_normal(area.get_center()))
		if hit == null: break
		pivot.position += center - Vector3(hit)
		_orient(camera, pivot, candidate, angle)
		var fits := true
		var bounds := Rect2(camera.unproject_position(vertices[0]), Vector2.ZERO)
		for point: Vector3 in vertices:
			if camera.is_position_behind(point):
				fits = false
				break
			var screen := camera.unproject_position(point)
			bounds = bounds.expand(screen)
			if not area.has_point(screen): fits = false
		if fits:
			result = {"position": pivot.position, "zoom": candidate, "bounds": bounds, "area": area}
			break
		if candidate >= maximum: break
		candidate = minf(maximum, candidate * 1.16)
	pivot.position = old_position
	camera.transform = old_camera
	pivot.force_update_transform()
	camera.force_update_transform()
	return result
