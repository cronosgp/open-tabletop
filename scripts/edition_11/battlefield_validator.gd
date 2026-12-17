extends RefCounted
## Deterministic validation for custom battlefield maps and official 11e boards.
## Enforces playable bounds, wall overlaps, objective clearance, and deployment access.
## Supports arbitrary-angle convex polygons, merged area groups, and terrain objectives.

const BaseGeometry = preload("res://scripts/edition_11/base_geometry.gd")
const BattlefieldMap = preload("res://scripts/edition_11/battlefield_map.gd")
const DeploymentGeometry = preload("res://scripts/edition_11/deployment_geometry.gd")

const EPSILON := 0.01
const CORRIDOR_WARN_INCHES := 4.5
const MAX_DEPLOYMENT_BLOCK_RATIO := 0.60
const OBJECTIVE_CLEARANCE_RADIUS := 1.5

static func validate(raw: Variant) -> Dictionary:
	var normalized := BattlefieldMap.normalize_map(raw)
	if normalized.has("error"):
		return _failure("schema_invalid", str(normalized.error))
	var compiled := BattlefieldMap.compile_terrain(normalized)
	if compiled.has("error"):
		return _failure("compile_error", str(compiled.error))

	var errors: Array[Dictionary] = []
	var warnings: Array[Dictionary] = []
	var board_size: Vector2 = compiled.board_size
	var half_board := board_size * 0.5
	var dep_id := str(normalized.deployment_map_id)
	var dep_spec: Dictionary = BattlefieldMap.deployment_spec(dep_id)
	var areas: Array = compiled.areas
	var object_list: Array = normalized.objects

	var dense_area_total := 0.0
	var light_area_total := 0.0
	var surface_count := 0

	for i in range(areas.size()):
		var area: Dictionary = areas[i]
		var uid := str(area.get("uid", ""))
		var label := str(area.get("name", uid))
		var polygon := _area_polygon(area)
		var area_size := BaseGeometry._polygon_area(polygon)
		var area_surfaces: Array = area.get("surfaces", [])
		surface_count += area_surfaces.size()
		if str(area.get("category", "")) == "dense":
			dense_area_total += area_size
		elif str(area.get("category", "")) == "light":
			light_area_total += area_size

		if not _polygon_inside_board(polygon, half_board):
			errors.append({
				"code": "out_of_bounds",
				"severity": "error",
				"message": "'%s' extends outside the %dx%d\" battlefield." % [label, int(board_size.x), int(board_size.y)],
				"uids": [uid],
			})

		for point: Vector2 in dep_spec.get("objective_points", []):
			for feature: Dictionary in area.get("features", []):
				if not bool(feature.get("blocks_end", true)):
					continue
				var feature_polygon := _feature_polygon(feature)
				if _polygon_overlaps_circle(feature_polygon, point, OBJECTIVE_CLEARANCE_RADIUS):
					errors.append({
						"code": "objective_blocked",
						"severity": "error",
						"message": "'%s' wall or barricade overlaps the %.1f\" objective clearance at (%.0f, %.0f)." % [label, OBJECTIVE_CLEARANCE_RADIUS, point.x, point.y],
						"uids": [uid],
					})
					break

	for i in range(areas.size()):
		var a: Dictionary = areas[i]
		var uid_a := str(a.get("uid", ""))
		var poly_a := _area_polygon(a)
		for j in range(i + 1, areas.size()):
			var b: Dictionary = areas[j]
			var uid_b := str(b.get("uid", ""))
			var poly_b := _area_polygon(b)
			var group_a := str(a.get("area_group_id", "")).strip_edges()
			var group_b := str(b.get("area_group_id", "")).strip_edges()
			var shared_group := not group_a.is_empty() and group_a == group_b
			if str(a.get("category", "")) == "dense" and str(b.get("category", "")) == "dense" and not shared_group and _polygon_overlap_area(poly_a, poly_b) > EPSILON:
				errors.append({
					"code": "dense_overlap",
					"severity": "error",
					"message": "Dense ruins '%s' and '%s' overlap." % [str(a.name), str(b.name)],
					"uids": [uid_a, uid_b],
				})
			var wall_hit := false
			for fa: Dictionary in a.get("features", []):
				if not bool(fa.get("blocks_end", true)): continue
				var fa_poly := _feature_polygon(fa)
				for fb: Dictionary in b.get("features", []):
					if not bool(fb.get("blocks_end", true)): continue
					if _polygon_overlap_area(fa_poly, _feature_polygon(fb)) > EPSILON:
						wall_hit = true
						break
				if wall_hit: break
			if wall_hit:
				errors.append({
					"code": "feature_overlap",
					"severity": "error",
					"message": "Solid walls of '%s' and '%s' intersect." % [str(a.name), str(b.name)],
					"uids": [uid_a, uid_b],
				})

	for zone_key: String in ["attacker_zone", "defender_zone"]:
		var zone: Variant = dep_spec[zone_key]
		var zone_area := maxf(1.0, DeploymentGeometry.zone_area(zone))
		var blocked_area := 0.0
		var zone_uids: Array[String] = []
		for area: Dictionary in areas:
			for feature: Dictionary in area.get("features", []):
				if not bool(feature.get("blocks_end", true)): continue
				var feature_polygon := _feature_polygon(feature)
				var feat_blocked := DeploymentGeometry.blocked_zone_area_polygon(zone, feature_polygon)
				if feat_blocked > EPSILON:
					blocked_area += feat_blocked
					var uid := str(area.get("uid", ""))
					if uid not in zone_uids: zone_uids.append(uid)
		if blocked_area / zone_area > MAX_DEPLOYMENT_BLOCK_RATIO:
			errors.append({
				"code": "deployment_obstructed",
				"severity": "error",
				"message": "Too much of the %s is blocked by solid terrain." % zone_key.replace("_", " "),
				"uids": zone_uids,
			})

	var min_corridor := INF
	for i in range(areas.size()):
		var a: Dictionary = areas[i]
		for j in range(i + 1, areas.size()):
			var b: Dictionary = areas[j]
			var gap := _blocking_gap(a, b)
			if gap < min_corridor:
				min_corridor = gap
			if gap > EPSILON and gap < CORRIDOR_WARN_INCHES:
				warnings.append({
					"code": "tight_corridor",
					"severity": "warning",
					"message": "Narrow %.1f\" corridor between '%s' and '%s' (< 4.5\" vehicle clearance)." % [gap, str(a.name), str(b.name)],
					"uids": [str(a.uid), str(b.uid)],
				})

	var sym_mode := str(normalized.symmetry_mode)
	var is_symmetric := _check_symmetry(object_list, sym_mode)
	if sym_mode != "none" and not is_symmetric and not object_list.is_empty():
		warnings.append({
			"code": "asymmetric_layout",
			"severity": "warning",
			"message": "Objects do not match the selected '%s' symmetry mode." % sym_mode,
			"uids": [],
		})

	var board_area := maxf(1.0, board_size.x * board_size.y)
	var dense_pct := (dense_area_total / board_area) * 100.0
	var light_pct := (light_area_total / board_area) * 100.0
	var total_pct := dense_pct + light_pct
	if not object_list.is_empty() and total_pct < 8.0:
		warnings.append({
			"code": "low_coverage",
			"severity": "warning",
			"message": "Terrain covers %.1f%% of the board; standard 11e tables typically aim for 12-30%%." % total_pct,
			"uids": [],
		})
	elif total_pct > 45.0:
		warnings.append({
			"code": "high_coverage",
			"severity": "warning",
			"message": "Terrain covers %.1f%% of the board (> 45%%), which may restrict large models." % total_pct,
			"uids": [],
		})

	return {
		"valid": errors.is_empty(),
		"errors": errors,
		"warnings": warnings,
		"rules_hash": str(compiled.rules_hash),
		"compiled": compiled,
		"metrics": {
			"object_count": object_list.size(),
			"dense_coverage_pct": snappedf(dense_pct, 0.1),
			"light_coverage_pct": snappedf(light_pct, 0.1),
			"coverage_pct": snappedf(total_pct, 0.1),
			"elevated_surface_count": surface_count,
			"min_corridor_inches": -1.0 if min_corridor == INF else snappedf(min_corridor, 0.1),
			"symmetric": is_symmetric,
		},
	}

static func _failure(code: String, message: String) -> Dictionary:
	return {
		"valid": false,
		"errors": [{"code": code, "severity": "error", "message": message, "uids": []}],
		"warnings": [],
		"rules_hash": "",
		"compiled": {},
		"metrics": {
			"object_count": 0,
			"dense_coverage_pct": 0.0,
			"light_coverage_pct": 0.0,
			"coverage_pct": 0.0,
			"elevated_surface_count": 0,
			"min_corridor_inches": -1.0,
			"symmetric": true,
		},
	}

static func _area_polygon(area: Dictionary) -> PackedVector2Array:
	var raw: Variant = area.get("polygon", null)
	if raw is PackedVector2Array:
		var packed: PackedVector2Array = raw
		if packed.size() >= 3:
			return packed
	if raw is Array:
		var raw_array: Array = raw
		if raw_array.size() >= 3:
			var converted := PackedVector2Array()
			for point: Variant in raw_array:
				if point is Vector2:
					converted.append(point)
				elif point is Array:
					var point_array: Array = point
					if point_array.size() >= 2:
						converted.append(Vector2(float(point_array[0]), float(point_array[1])))
			if converted.size() >= 3:
				return converted
	if area.get("bounds", null) is Rect2:
		return BaseGeometry.polygon_from_rect(area.bounds)
	return PackedVector2Array()

static func _feature_polygon(feature: Dictionary) -> PackedVector2Array:
	var raw: Variant = feature.get("polygon", null)
	if raw is PackedVector2Array:
		var packed: PackedVector2Array = raw
		if packed.size() >= 3:
			return packed
	if feature.get("bounds", null) is Rect2:
		return BaseGeometry.polygon_from_rect(feature.bounds)
	return PackedVector2Array()

static func _polygon_inside_board(polygon: PackedVector2Array, half_board: Vector2) -> bool:
	if polygon.is_empty():
		return false
	for point: Vector2 in polygon:
		if absf(point.x) > half_board.x + EPSILON or absf(point.y) > half_board.y + EPSILON:
			return false
	return true

static func _polygon_overlap_area(first: PackedVector2Array, second: PackedVector2Array) -> float:
	if first.size() < 3 or second.size() < 3:
		return 0.0
	var intersections := Geometry2D.intersect_polygons(first, second)
	var area := 0.0
	for polygon: PackedVector2Array in intersections:
		area += BaseGeometry._polygon_area(polygon)
	return area

static func _polygon_overlaps_circle(polygon: PackedVector2Array, center: Vector2, radius: float) -> bool:
	if polygon.size() < 3:
		return false
	if BaseGeometry.point_in_convex_polygon(center, polygon, 0.0):
		return true
	return BaseGeometry._point_to_polygon_edges_distance(center, polygon) < radius - EPSILON

static func _polygon_gap(first: PackedVector2Array, second: PackedVector2Array) -> float:
	if first.size() < 3 or second.size() < 3:
		return INF
	if not Geometry2D.intersect_polygons(first, second).is_empty():
		return 0.0
	var best := INF
	for point: Vector2 in first:
		if BaseGeometry.point_in_convex_polygon(point, second, 0.0):
			return 0.0
		best = minf(best, BaseGeometry._point_to_polygon_edges_distance(point, second))
	for point: Vector2 in second:
		if BaseGeometry.point_in_convex_polygon(point, first, 0.0):
			return 0.0
		best = minf(best, BaseGeometry._point_to_polygon_edges_distance(point, first))
	return best

static func _blocking_gap(a: Dictionary, b: Dictionary) -> float:
	var group_a := str(a.get("area_group_id", "")).strip_edges()
	var group_b := str(b.get("area_group_id", "")).strip_edges()
	if not group_a.is_empty() and group_a == group_b:
		return INF
	var best := INF
	for fa: Dictionary in a.get("features", []):
		if not bool(fa.get("blocks_end", true)) or float(fa.get("height", 0.0)) <= 2.0:
			continue
		var fa_poly := _feature_polygon(fa)
		for fb: Dictionary in b.get("features", []):
			if not bool(fb.get("blocks_end", true)) or float(fb.get("height", 0.0)) <= 2.0:
				continue
			best = minf(best, _polygon_gap(fa_poly, _feature_polygon(fb)))
	return best

static func _rotations_match(first: float, second: float) -> bool:
	var normalized_first := fposmod(first, 360.0)
	var normalized_second := fposmod(second, 360.0)
	var diff := absf(normalized_first - normalized_second)
	return diff <= 0.5 + 0.0001 or absf(diff - 360.0) <= 0.5 + 0.0001

static func _check_symmetry(objects: Array, symmetry_mode: String) -> bool:
	if symmetry_mode == "none" or objects.is_empty():
		return true
	for obj: Dictionary in objects:
		var pos := Vector2(float(obj.position[0]), float(obj.position[1]))
		if pos.length() <= 0.15:
			continue
		var partner := BattlefieldMap.symmetry_partner(pos, float(obj.rotation_deg), symmetry_mode)
		if partner.is_empty():
			return false
		var target_pos: Vector2 = partner.position
		var target_rot: float = float(partner.rotation_deg)
		var matched := false
		for other: Dictionary in objects:
			if str(other.catalog_id) != str(obj.catalog_id):
				continue
			var other_pos := Vector2(float(other.position[0]), float(other.position[1]))
			if other_pos.distance_to(target_pos) <= 0.05 and _rotations_match(float(other.rotation_deg), target_rot):
				matched = true
				break
		if not matched:
			return false
	return true
