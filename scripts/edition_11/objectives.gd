extends RefCounted
## Core control rules; scoring below belongs to an explicit custom training mission.
const BaseGeometry = preload("res://scripts/edition_11/base_geometry.gd")
const Terrain = preload("res://scripts/edition_11/terrain.gd")
const TRAINING := "objective-training-v1"
const MARKER_RADIUS := 20.0 / 25.4

static func setup(terrain: Dictionary, mission_id: String) -> Dictionary:
	if mission_id == "elimination": return {"id": mission_id, "objectives": []}
	if mission_id != TRAINING: return {"error": "Unknown mission: " + mission_id}
	var objectives: Array[Dictionary] = []
	for area: Dictionary in terrain.areas:
		objectives.append({"name": area.name, "kind": "terrain", "bounds": area.bounds, "controller": 0, "secured": 0, "levels": {1: 0, 2: 0}})
	return {"id": mission_id, "name": "Custom objective training", "rounds": 5, "points_per_objective": 1,
		"scores": {1: 0, 2: 0}, "scored_rounds": [], "objectives": objectives, "actions": ["training-secure"]}

static func _objective_polygons(objective: Dictionary) -> Array[PackedVector2Array]:
	var result: Array[PackedVector2Array] = []
	var raw_list: Variant = objective.get("polygons", null)
	if not raw_list is Array:
		return result
	for raw: Variant in raw_list:
		if raw is PackedVector2Array:
			var packed: PackedVector2Array = raw
			if packed.size() >= 3:
				result.append(packed)
		elif raw is Array:
			var raw_array: Array = raw
			if raw_array.size() < 3:
				continue
			var converted := PackedVector2Array()
			for point: Variant in raw_array:
				if point is Vector2:
					converted.append(point)
				elif point is Array:
					var point_array: Array = point
					if point_array.size() >= 2:
						converted.append(Vector2(float(point_array[0]), float(point_array[1])))
			if converted.size() >= 3:
				result.append(converted)
	return result

static func _objective_vertical_ok(model: Dictionary, objective: Dictionary) -> bool:
	var maximum_surface := float(objective.get("max_elevation", objective.get("elevation", 0.0)))
	maximum_surface = maxf(0.0, maximum_surface)
	var elevation := float(model.get("elevation", 0.0))
	return elevation >= -Terrain.EPSILON and elevation <= maximum_surface + 5.0 + Terrain.EPSILON

static func _model_within_objective_polygon(model: Dictionary, points: PackedVector2Array) -> bool:
	if model.has("polygon"):
		return BaseGeometry.overlaps_polygon(model, points, Terrain.EPSILON)
	return BaseGeometry.fits_inside_polygon(model, points, Terrain.EPSILON)

static func in_range(model: Dictionary, objective: Dictionary) -> bool:
	if model.wounds <= 0 or not model.get("on_battlefield", true): return false
	if objective.kind == "terrain":
		var polygons := _objective_polygons(objective)
		return _in_range_polygons(model, objective, polygons)
	return maxf(0.0, BaseGeometry.distance_to_point(model, objective.position) - MARKER_RADIUS) <= 3.0 + Terrain.EPSILON and absf(float(model.get("elevation", 0.0)) - float(objective.get("elevation", 0.0))) <= 5.0 + Terrain.EPSILON

static func _near_objective_bounds(model: Dictionary, bounds: Rect2) -> bool:
	if int(model.get("wounds", 0)) <= 0 or not model.get("on_battlefield", true): return false
	var pos_value: Variant = model.get("position", Vector2.ZERO)
	if not pos_value is Vector2: return true
	var pos: Vector2 = pos_value
	return pos.x >= bounds.position.x - 12.0 and pos.x <= bounds.end.x + 12.0 and pos.y >= bounds.position.y - 12.0 and pos.y <= bounds.end.y + 12.0

static func _in_range_polygons(model: Dictionary, objective: Dictionary, polygons: Array[PackedVector2Array]) -> bool:
	if model.wounds <= 0 or not model.get("on_battlefield", true): return false
	if not polygons.is_empty():
		if not _objective_vertical_ok(model, objective): return false
		for polygon: PackedVector2Array in polygons:
			if _model_within_objective_polygon(model, polygon): return true
		return false
	return Terrain.within(model, objective.bounds)

static func distance(model: Dictionary, objective: Dictionary) -> float:
	if objective.kind == "terrain":
		var polygons := _objective_polygons(objective)
		if not polygons.is_empty():
			var best := INF
			for polygon: PackedVector2Array in polygons:
				best = minf(best, BaseGeometry.distance_to_polygon(model, polygon))
			return best
		if objective.has("bounds"):
			return BaseGeometry.distance_to_rect(model, objective.bounds)
		return INF
	return maxf(0.0, BaseGeometry.distance_to_point(model, objective.position) - MARKER_RADIUS)

static func consolidation_candidates(state: Dictionary, squad: int) -> Array[int]:
	var result: Array[int] = []
	var mission: Dictionary = state.get("mission", {})
	var objectives: Array = mission.get("objectives", [])
	var units: Dictionary = state.get("units", {})
	for index in range(objectives.size()):
		for id: int in units:
			var objective: Dictionary = objectives[index]
			var unit: Dictionary = units[id]
			var vertical_distance := absf(float(unit.get("elevation", 0.0)) - float(objective.get("elevation", 0.0)))
			if unit.squad == squad and unit.wounds > 0 and unit.get("on_battlefield", true) and vertical_distance <= 5.0 + Terrain.EPSILON and distance(unit, objective) <= 3.0 + Terrain.EPSILON:
				result.append(index)
				break
	return result

static func levels(state: Dictionary, objective: Dictionary, control_value: Callable) -> Dictionary:
	var result := {1: 0, 2: 0}
	var units: Dictionary = state.get("units", {})
	var terrain_goal := str(objective.get("kind", "")) == "terrain"
	var polygons: Array[PackedVector2Array] = []
	if terrain_goal:
		polygons = _objective_polygons(objective)
	var bounds_value: Variant = objective.get("bounds", null) if terrain_goal else null
	for id: int in units:
		var unit: Dictionary = units[id]
		if bounds_value is Rect2 and not _near_objective_bounds(unit, bounds_value):
			continue
		if terrain_goal:
			if _in_range_polygons(unit, objective, polygons): result[int(unit.owner)] += int(control_value.call(state, id))
		elif in_range(unit, objective): result[int(unit.owner)] += int(control_value.call(state, id))
	return result

static func resolve_control(state: Dictionary, control_value: Callable) -> void:
	var mission: Dictionary = state.get("mission", {})
	var objectives: Array = mission.get("objectives", [])
	var units: Dictionary = state.get("units", {})
	if objectives.is_empty() or units.is_empty(): return
	var oc_values: Dictionary = {}
	for objective_variant: Variant in objectives:
		var objective: Dictionary = objective_variant
		var terrain_goal := str(objective.get("kind", "")) == "terrain"
		var polygons: Array[PackedVector2Array] = []
		if terrain_goal:
			polygons = _objective_polygons(objective)
		var bounds_value: Variant = objective.get("bounds", null) if terrain_goal else null
		var totals := {1: 0, 2: 0}
		var controlled_by_owner := {1: [], 2: []}
		for id: int in units:
			var unit: Dictionary = units[id]
			if bounds_value is Rect2 and not _near_objective_bounds(unit, bounds_value):
				continue
			var inside := _in_range_polygons(unit, objective, polygons) if terrain_goal else in_range(unit, objective)
			if not inside: continue
			var oc: Variant = oc_values.get(id, null)
			if oc == null:
				oc = int(control_value.call(state, id))
				oc_values[id] = oc
			var value := int(oc)
			if value <= 0: continue
			var owner := int(unit.owner)
			totals[owner] += value
			var squad := int(unit.squad)
			var owner_list: Array = controlled_by_owner[owner]
			if squad not in owner_list: owner_list.append(squad)
		objective.levels = totals
		var secured: int = int(objective.secured)
		if secured != 0 and int(totals[3 - secured]) <= int(totals[secured]):
			objective.controller = secured
		else:
			objective.secured = 0
			objective.controller = 1 if int(totals[1]) > int(totals[2]) else 2 if int(totals[2]) > int(totals[1]) else 0
		# Keep the squads that contributed to this phase's final control result.
		# Triggered rules can refer to a unit's control in the previous phase after
		# the unit itself has been destroyed.
		var controller := int(objective.controller)
		var controller_squads: Array = controlled_by_owner.get(controller, []) if controller in [1, 2] else []
		objective.last_controlled_squads = controller_squads.duplicate()

static func controlling_squads(state: Dictionary, objective: Dictionary, control_value: Callable) -> Array[int]:
	var result: Array[int] = []
	var units: Dictionary = state.get("units", {})
	for id: int in units:
		var model: Dictionary = units[id]
		if model.owner == objective.controller and in_range(model, objective) and int(control_value.call(state, id)) > 0 and model.squad not in result:
			result.append(model.squad)
	return result

static func record_previous_phase_control(state: Dictionary) -> void:
	# Called only after a phase's end decisions finish, so any-phase reactions in
	# the next phase can still inspect the previous phase's actual control state.
	var mission: Dictionary = state.get("mission", {})
	var objectives: Array = mission.get("objectives", [])
	for objective_variant: Variant in objectives:
		var objective: Dictionary = objective_variant
		var controlled_value: Variant = objective.get("last_controlled_squads", [])
		if controlled_value is Array:
			var controlled_array: Array = controlled_value
			objective.previous_phase_controlled_squads = controlled_array.duplicate()
		else:
			objective.previous_phase_controlled_squads = []

static func secure(state: Dictionary, index: int, player: int) -> String:
	# Internal effect for future verified ability/mission handlers, never a player command.
	var mission: Dictionary = state.get("mission", {})
	var objectives: Array = mission.get("objectives", [])
	if player not in [1, 2] or index < 0 or index >= objectives.size(): return "Invalid objective effect."
	var objective: Dictionary = objectives[index]
	if int(objective.controller) != player: return "Only a controlled objective can be secured."
	objective.secured = player
	return ""

static func secure_by_stratagem(state: Dictionary, index: int, player: int) -> String:
	# In Sacrifice, Victory can secure a marker using its own destruction trigger,
	# including a marker the destroyed squad controlled in the prior phase.
	var mission: Dictionary = state.get("mission", {})
	var objectives: Array = mission.get("objectives", [])
	if player not in [1, 2] or index < 0 or index >= objectives.size(): return "Invalid objective effect."
	var objective: Dictionary = objectives[index]
	objective.controller = player
	objective.secured = player
	return ""

static func training(state: Dictionary) -> bool:
	var mission: Dictionary = state.get("mission", {})
	return str(mission.get("id", "elimination")) == TRAINING

static func score_round(state: Dictionary) -> String:
	var mission: Dictionary = state.get("mission", {})
	var objectives: Array = mission.get("objectives", [])
	var scored_rounds: Array = mission.get("scored_rounds", [])
	var scores: Dictionary = mission.get("scores", {1: 0, 2: 0})
	var round_number := int(state.get("round", 1))
	if not training(state) or round_number in scored_rounds: return ""
	var gained := {1: 0, 2: 0}
	var points_per := int(mission.get("points_per_objective", 1))
	var scored_objectives: Array[Dictionary] = []
	for objective_variant: Variant in objectives:
		var objective: Dictionary = objective_variant
		var controller := int(objective.controller)
		if controller != 0:
			gained[controller] += points_per
			scored_objectives.append({"name": str(objective.get("name", "Objective")), "owner": controller, "points": points_per})
	for player: int in [1, 2]:
		scores[player] = int(scores.get(player, 0)) + int(gained[player])
	scored_rounds.append(round_number)
	if not mission.has("round_receipts"): mission["round_receipts"] = []
	var round_receipts: Array = mission.get("round_receipts", [])
	round_receipts.append({"round": round_number, "gained": gained.duplicate(), "totals": scores.duplicate(), "objectives": scored_objectives})
	var message := "Training round %d: +%d / +%d VP; total %d / %d." % [round_number, int(gained[1]), int(gained[2]), int(scores.get(1, 0)), int(scores.get(2, 0))]
	if round_number >= int(mission.get("rounds", 5)):
		var winner := 1 if int(scores.get(1, 0)) > int(scores.get(2, 0)) else 2 if int(scores.get(2, 0)) > int(scores.get(1, 0)) else -1
		state["test_winner"] = winner
		message += " Training finished: " + ("draw." if winner == -1 else "player %d wins." % winner)
	return message
