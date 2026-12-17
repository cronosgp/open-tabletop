extends RefCounted
## Alternating unit placement for the custom prepared-training scenario.
const BaseGeometry = preload("res://scripts/edition_11/base_geometry.gd")
const DeploymentGeometry = preload("res://scripts/edition_11/deployment_geometry.gd")
const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const Terrain = preload("res://scripts/edition_11/terrain.gd")
const ScoutMoves = preload("res://scripts/edition_11/scout_moves.gd")
const TransportRules = preload("res://scripts/edition_11/transport_rules.gd")
const NecronConvergence = preload("res://scripts/edition_11/necron_convergence_of_dominion.gd")
const EPSILON := 0.001

static func begin(state: Dictionary) -> void:
	var half: Vector2 = state.board_size / 2.0
	var order: Array[int] = []
	var sides := {1: [], 2: []}
	for squad: int in state.squads:
		if not state.get("unit_abilities", {}).get("reserves", {}).has(squad) and not TransportRules.squad_embarked(state, squad): sides[state.squads[squad].owner].append(squad)
	sides[1].sort()
	sides[2].sort()
	var defender: int = state.get("mission", {}).get("defender", 1)
	if defender not in [1, 2]: defender = 1
	for index in range(maxi(sides[1].size(), sides[2].size())):
		for owner in [defender, 3 - defender]:
			if index < sides[owner].size(): order.append(sides[owner][index])
	state.deployment = {"order": order, "index": 0, "placed": {}, "committed": [],
		"zones": {1: Rect2(-half.x, -half.y, 11, half.y * 2), 2: Rect2(half.x - 11, -half.y, 11, half.y * 2)}, "complete": false}
	if state.get("mission", {}).get("id", "") == "ca-2026-27-dominance-hammer-fixed-v1" and state.mission.defender > 0:
		var custom_zones: Variant = state.mission.get("deployment_zones", {})
		if custom_zones is Dictionary and custom_zones.has("attacker") and custom_zones.has("defender"):
			state.deployment.zones = {state.mission.attacker: custom_zones.attacker, state.mission.defender: custom_zones.defender}
		else:
			state.deployment.zones = {state.mission.attacker: Rect2(-30, -22, 18, 44), state.mission.defender: Rect2(12, -22, 18, 44)}
	state.phase = "deployment"

static func current(state: Dictionary) -> int:
	var setup: Dictionary = state.get("deployment", {})
	if setup.is_empty() or setup.complete or setup.order.is_empty(): return -1
	return int(setup.order[setup.index])

static func actor(state: Dictionary) -> int:
	var squad := current(state)
	return int(state.squads[squad].owner) if squad >= 0 else int(state.active)

static func command_error(state: Dictionary, player: int, revision: int) -> String:
	if state.get("mission", {}).get("stage", "formations") in ["force-disposition-p1", "force-disposition-p2", "force-disposition-sealed", "twist-mirrored-world", "terrain", "tempting-target-p1", "tempting-target-p2", "roles-roll", "roles-choice", "battle-ready"]: return "Resolve mission preparation before deployment."
	if not state.get("awakened_dynasty", {}).get("pending", []).is_empty(): return "Finish Overlord attachment declarations before deployment."
	if state.get("unit_abilities", {}).get("implementation", "") != "" and state.unit_abilities.get("setup_players", []).size() < 2: return "Finish both players unit ability preparations before deployment."
	if state.get("phase", "") != "deployment" or current(state) < 0: return "No deployment is pending."
	if player != actor(state): return "Wait for the other player's deployment."
	if revision != state.revision: return "State changed; refresh deployment before trying again."
	return ""

static func position_error(state: Dictionary, model: int, position: Vector2, facing_override: float = NAN) -> String:
	if not position.is_finite(): return "Invalid deployment coordinates."
	if not state.units.has(model) or state.units[model].squad != current(state) or state.units[model].wounds <= 0:
		return "Select a living model from the unit currently deploying."
	var unit: Dictionary = state.units[model]
	var target_facing := float(unit.get("facing", 0.0)) if is_nan(facing_override) else wrapf(facing_override, -PI, PI)
	var placed_unit := unit.duplicate(false)
	placed_unit.position = position
	placed_unit.facing = target_facing
	var zone: Variant = state.deployment.zones[unit.owner]
	var inside_zone := DeploymentGeometry.fits_inside_zone(placed_unit, zone, EPSILON)
	if not inside_zone:
		if not Terrain.Detection.infiltrators(state, unit.squad): return "The entire base must fit inside your deployment zone."
		var board_rect := Rect2(-state.board_size / 2.0, state.board_size)
		if not BaseGeometry.fits_inside_rect(placed_unit, board_rect, EPSILON): return "The entire base must fit on the battlefield."
		var enemy_zone: Variant = state.deployment.zones[3 - unit.owner]
		if DeploymentGeometry.distance_to_zone(placed_unit, enemy_zone) <= 8.0 + EPSILON: return "Infiltrators must be more than 8 inches from the enemy deployment zone."
		for enemy: int in state.units:
			var other: Dictionary = state.units[enemy]
			if other.owner == unit.owner or other.wounds <= 0 or not other.get("on_battlefield", true): continue
			if other.squad not in state.deployment.committed and not state.deployment.placed.has(enemy): continue
			if BaseGeometry.edge_distance(placed_unit, other) <= 8.0 + EPSILON: return "Infiltrators must be more than 8 inches from deployed enemy units."
	for id: int in state.units:
		if id == model or state.units[id].wounds <= 0 or not state.units[id].get("on_battlefield", true): continue
		if state.units[id].squad not in state.deployment.committed and not state.deployment.placed.has(id): continue
		if BaseGeometry.overlaps(placed_unit, state.units[id], EPSILON):
			return "Deployment bases cannot overlap."
	# Placement has no movement path or distance budget; check only its endpoint.
	var original_position: Vector2 = unit.position
	var had_facing := unit.has("facing")
	var original_facing: float = float(unit.get("facing", 0.0))
	unit.position = position
	unit.facing = target_facing
	var path_error := Terrain.path_error(state, model, position, -1.0, target_facing)
	unit.position = original_position
	if had_facing:
		unit.facing = original_facing
	else:
		unit.erase("facing")
	return path_error

## Candidate legal-ish relocation points for a model whose preview position
## fails deployment validation (e.g. a large oval base centered on the zone
## edge): the position clamped inside the owner's zone inset by the base
## radius, lateral offsets along the zone, and ring nudges. Callers still
## validate every candidate with position_error before placing.
static func nudge_points(state: Dictionary, player: int, model: int) -> Array[Vector2]:
	var points: Array[Vector2] = []
	if not state.get("units", {}).has(model):
		return points
	var unit: Dictionary = state.units[model]
	var pos := Vector2(unit.get("position", Vector2.ZERO))
	var zone_value: Variant = state.get("deployment", {}).get("zones", {}).get(player, null) \
		if state.get("deployment", {}).get("zones", null) is Dictionary else null
	var zone := Rect2()
	var has_zone := false
	if zone_value is Rect2:
		zone = zone_value
		has_zone = true
	elif zone_value is Array and not (zone_value as Array).is_empty() and (zone_value as Array)[0] is Rect2:
		zone = (zone_value as Array)[0]
		has_zone = true
	elif zone_value is Dictionary:
		zone = DeploymentGeometry.zone_bounds(zone_value)
		has_zone = true
	if has_zone and zone.size.x > 0.0 and zone.size.y > 0.0:
		var inset := float(unit.get("radius", 0.63)) + 0.1
		if zone.size.x > inset * 2.0 and zone.size.y > inset * 2.0:
			var clamped := Vector2(
				clampf(pos.x, zone.position.x + inset, zone.position.x + zone.size.x - inset),
				clampf(pos.y, zone.position.y + inset, zone.position.y + zone.size.y - inset))
			points.append(clamped)
			for dy: float in [-6.0, -4.0, -2.0, 2.0, 4.0, 6.0]:
				points.append(Vector2(clamped.x, clampf(pos.y + dy, zone.position.y + inset, zone.position.y + zone.size.y - inset)))
			for dx: float in [-4.0, 4.0]:
				points.append(Vector2(clampf(pos.x + dx, zone.position.x + inset, zone.position.x + zone.size.x - inset), clamped.y))
			var step := maxf(0.75, inset * 0.5 + 0.5)
			var min_x := zone.position.x + inset
			var max_x := zone.end.x - inset
			var min_y := zone.position.y + inset
			var max_y := zone.end.y - inset
			var rows := int(floor((max_y - min_y) / step)) + 1
			var cols := int(floor((max_x - min_x) / step)) + 1
			if rows > 0 and cols > 0:
				var span_x := float(cols - 1) * step
				var span_y := float(rows - 1) * step
				var origin_x := (min_x + max_x - span_x) * 0.5
				var origin_y := (min_y + max_y - span_y) * 0.5
				for row in range(rows):
					for column in range(cols):
						points.append(Vector2(origin_x + float(column) * step, origin_y + float(row) * step))
				for row2 in range(rows):
					for column2 in range(cols):
						var ox := origin_x + float(column2) * step + (step * 0.5 if column2 < cols - 1 else -step * 0.5)
						var oy := origin_y + float(row2) * step + (step * 0.5 if row2 < rows - 1 else -step * 0.5)
						points.append(Vector2(ox, oy))
	for step_idx: int in range(8):
		for dist: float in [1.0, 2.0, 3.0, 5.0, 8.0]:
			points.append(pos + Vector2.from_angle(TAU * float(step_idx) / 8.0) * dist)
	return points


static func place(state: Dictionary, player: int, model: int, position: Vector2, revision: int, facing_override: float = NAN) -> String:
	var error := command_error(state, player, revision)
	if error.is_empty(): error = position_error(state, model, position, facing_override)
	if not error.is_empty(): return error
	state.units[model].position = position
	if not is_nan(facing_override):
		state.units[model].facing = wrapf(facing_override, -PI, PI)
	state.deployment.placed[model] = true
	_event(state, "Player %d placed model %d for deployment." % [player, model])
	return ""

static func place_batch_result(state: Dictionary, player: int, placements: Array, revision: int, allow_partial: bool = true) -> Dictionary:
	var error := command_error(state, player, revision)
	if not error.is_empty():
		return {"valid": false, "code": "command_blocked", "reason": error, "recovery": "Resolve the current decision before placing models.", "details": [], "primary_model": -1, "moved": [], "blocked": []}
	if placements.is_empty():
		return {"valid": false, "code": "empty_batch", "reason": "Select at least one miniature to place.", "recovery": "Drag a selection box over models in the deploying unit.", "details": [], "primary_model": -1, "moved": [], "blocked": []}
	var squad := current(state)
	var normalized: Array[Dictionary] = []
	var seen := {}
	var delta_sum := Vector2.ZERO
	for raw: Variant in placements:
		if not raw is Dictionary:
			return {"valid": false, "code": "invalid_placement", "reason": "Invalid batch placement entry.", "recovery": "Select miniatures again before placing.", "details": [], "primary_model": -1, "moved": [], "blocked": []}
		var entry: Dictionary = raw
		var id := int(entry.get("model", -1))
		if seen.has(id):
			return {"valid": false, "code": "duplicate_model", "reason": "Duplicate model %d in batch placement." % id, "recovery": "Reselect the unit and try again.", "details": [], "primary_model": id, "moved": [], "blocked": []}
		seen[id] = true
		if not state.units.has(id) or int(state.units[id].get("wounds", 0)) <= 0 or not bool(state.units[id].get("on_battlefield", true)):
			return {"valid": false, "code": "model_unavailable", "reason": "Model %d is unavailable for deployment." % id, "recovery": "Select living models on the battlefield.", "details": [], "primary_model": id, "moved": [], "blocked": []}
		if int(state.units[id].get("squad", -1)) != squad:
			return {"valid": false, "code": "wrong_squad", "reason": "All batch-placed models must belong to the unit currently deploying.", "recovery": "Select models from %s." % str(state.squads.get(squad, {}).get("name", "the active unit")), "details": [], "primary_model": id, "moved": [], "blocked": []}
		var dest_val: Variant = entry.get("destination", Vector2.ZERO)
		if not dest_val is Vector2 or not (dest_val as Vector2).is_finite():
			return {"valid": false, "code": "invalid_destination", "reason": "Invalid destination for model %d." % id, "recovery": "Choose points inside your deployment zone.", "details": [], "primary_model": id, "moved": [], "blocked": []}
		var dest := dest_val as Vector2
		var facing := float(entry.get("facing", NAN))
		normalized.append({"model": id, "destination": dest, "facing": facing})
		delta_sum += dest - (state.units[id].position as Vector2)
	var avg_dir := delta_sum.normalized() if delta_sum.length() > 0.001 else Vector2.RIGHT
	normalized.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var pa := state.units[int(a.model)].position as Vector2
		var pb := state.units[int(b.model)].position as Vector2
		var da := pa.dot(avg_dir)
		var db := pb.dot(avg_dir)
		return int(a.model) < int(b.model) if is_equal_approx(da, db) else da > db
	)
	var working: Dictionary = state.duplicate(true)
	var moved: Array[int] = []
	var blocked: Array[Dictionary] = []
	for entry: Dictionary in normalized:
		var id := int(entry.model)
		var dest := entry.destination as Vector2
		var facing := float(entry.facing)
		var err := position_error(working, id, dest, facing)
		if err.is_empty():
			working.units[id].position = dest
			if not is_nan(facing):
				working.units[id].facing = wrapf(facing, -PI, PI)
			working.deployment.placed[id] = true
			moved.append(id)
		else:
			blocked.append({"model": id, "destination": dest, "destination_elevation": -1.0, "code": "deployment_blocked", "reason": err, "recovery": "Choose another deployment position."})
	var details: Array[String] = []
	for b: Dictionary in blocked:
		details.append("Model %d: %s" % [int(b.model), str(b.reason)])
	if (not allow_partial and not blocked.is_empty()) or moved.is_empty():
		var first: Dictionary = blocked[0] if not blocked.is_empty() else {"model": -1, "code": "deployment_blocked", "reason": "Deployment placement failed.", "recovery": "Choose another deployment position."}
		return {"valid": false, "code": str(first.code), "reason": str(first.reason), "recovery": str(first.recovery), "details": details, "primary_model": int(first.model), "moved": [], "blocked": blocked}
	state.clear()
	state.merge(working, true)
	var note := " (%d blocked)" % blocked.size() if not blocked.is_empty() else ""
	_event(state, "Player %d placed %d/%d models for deployment%s." % [player, moved.size(), normalized.size(), note])
	return {"valid": true, "code": "valid", "reason": "", "recovery": "", "details": details, "primary_model": -1 if blocked.is_empty() else int(blocked[0].model), "moved": moved, "blocked": blocked}

static func preset(state: Dictionary, player: int, revision: int) -> String:
	var error := command_error(state, player, revision)
	if not error.is_empty(): return error
	var candidate := state.duplicate(true)
	for id: int in Geometry.alive(candidate, current(candidate)): candidate.deployment.placed[id] = true
	# Setup attachment merges squads but deliberately does not move their models.
	# Offer a legal neighbouring preview for an attached Character left at its
	# standalone formation position; never weaken the confirmation gate.
	if not Geometry.coherent(candidate, current(candidate)):
		for id: int in Geometry.alive(candidate, current(candidate)):
			if str(candidate.units[id].get("attachment_role", "")) not in ["leader", "support"]: continue
			var placed := false
			for anchor: int in Geometry.alive(candidate, current(candidate)):
				if anchor == id or str(candidate.units[anchor].get("attachment_role", "")) != "bodyguard": continue
				var separation := float(candidate.units[id].radius) + float(candidate.units[anchor].radius) + 0.15
				for step in range(16):
					var point: Vector2 = candidate.units[anchor].position + Vector2.from_angle(TAU * step / 16.0) * separation
					if not position_error(candidate, id, point).is_empty(): continue
					var previous: Vector2 = candidate.units[id].position
					candidate.units[id].position = point
					if Geometry.coherent(candidate, current(candidate)):
						placed = true
						break
					candidate.units[id].position = previous
				if placed: break
	for id: int in Geometry.alive(candidate, current(candidate)):
		error = position_error(candidate, id, candidate.units[id].position)
		if not error.is_empty(): return error
	for id: int in Geometry.alive(candidate, current(candidate)): state.units[id].position = candidate.units[id].position
	state.deployment.placed = candidate.deployment.placed
	_event(state, "Player %d accepted the current unit's preview positions." % player)
	return ""

static func suggested_error(state: Dictionary, player: int, revision: int) -> String:
	var candidate := state.duplicate(true)
	var error := preset(candidate, player, revision)
	if not error.is_empty(): return error
	return confirm_error(candidate)

static func deploy_suggested(state: Dictionary, player: int, revision: int) -> String:
	var candidate := state.duplicate(true)
	var error := preset(candidate, player, revision)
	if not error.is_empty(): return error
	error = confirm_error(candidate)
	if not error.is_empty(): return error
	error = preset(state, player, revision)
	if not error.is_empty(): return error
	return confirm(state, player, state.revision)

static func confirm_error(state: Dictionary) -> String:
	var squad := current(state)
	if squad < 0: return "No deployment is pending."
	for id: int in Geometry.alive(state, squad):
		if not state.deployment.placed.has(id): return "Place every model, or accept the unit's preview positions first."
		var error := position_error(state, id, state.units[id].position)
		if not error.is_empty(): return error
	for id: int in state.units:
		if str(state.units[id].get("definition_id", "")).get_slice(":", 3) == "vulkan-hestan" and state.units[id].get("on_battlefield", true) and state.deployment.placed.has(id) and state.get("unit_abilities", {}).get("implementation", "") != "" and not state.unit_abilities.get("seeker_objectives", {}).has(id): return "Resolve Vulkan He’stan’s Seeker of the Unfound objective choice before confirming deployment."
	var convergence_setup := NecronConvergence.setup_error(state, squad)
	if not convergence_setup.is_empty(): return convergence_setup
	if NecronConvergence.uses_separated_setup(state, squad): return ""
	if not Geometry.coherent(state, squad): return "Restore unit coherency before confirming deployment."
	return ""

static func confirm(state: Dictionary, player: int, revision: int) -> String:
	var error := command_error(state, player, revision)
	if error.is_empty(): error = confirm_error(state)
	if not error.is_empty(): return error
	var squad := current(state)
	NecronConvergence.split_after_setup(state, squad)
	state.deployment.committed.append(squad)
	state.deployment.index += 1
	if state.deployment.index == state.deployment.order.size():
		state.deployment.complete = true
		state.phase = "mission_first_turn" if state.get("mission", {}).get("id", "") == "ca-2026-27-dominance-hammer-fixed-v1" else "pre_battle"
		if state.phase == "pre_battle": ScoutMoves.begin(state)
	_event(state, "Deployment complete. Roll off for first turn." if state.phase == "mission_first_turn" else "Deployment complete. Player 1 starts round 1." if state.deployment.complete else "Unit deployed; player %d places the next unit." % actor(state))
	return ""

static func _event(state: Dictionary, message: String) -> void:
	state.revision += 1
	state.events.append({"revision": state.revision, "message": message})
	if state.events.size() > 30: state.events.pop_front()
