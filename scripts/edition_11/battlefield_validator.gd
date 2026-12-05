extends RefCounted
## Deterministic validation for custom battlefield maps.
## Enforces playable bounds, wall overlaps, objective clearance, and deployment access.

const BattlefieldMap = preload("res://scripts/edition_11/battlefield_map.gd")
const DeploymentGeometry = preload("res://scripts/edition_11/deployment_geometry.gd")

const EPSILON := 0.01
const CORRIDOR_WARN_INCHES := 4.5
const MAX_DEPLOYMENT_BLOCK_RATIO := 0.60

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
	var board_rect := Rect2(-board_size * 0.5, board_size)
	var dep_id := str(normalized.deployment_map_id)
	var dep_spec: Dictionary = BattlefieldMap.deployment_spec(dep_id)
	var areas: Array = compiled.areas

	var dense_area_total := 0.0
	var light_area_total := 0.0
	var surface_count := 0

	for i in range(areas.size()):
		var area: Dictionary = areas[i]
		var uid := str(area.get("uid", ""))
		var label := str(area.get("name", uid))
		var bounds: Rect2 = area.bounds
		surface_count += area.get("surfaces", []).size()
		if str(area.get("category", "")) == "dense":
			dense_area_total += bounds.get_area()
		elif str(area.get("category", "")) == "light":
			light_area_total += bounds.get_area()

		if not _rect_inside(bounds, board_rect):
			errors.append({
				"code": "out_of_bounds",
				"severity": "error",
				"message": "'%s' extends outside the %dx%d\" battlefield." % [label, int(board_size.x), int(board_size.y)],
				"uids": [uid],
			})

		for point: Vector2 in dep_spec.get("objective_points", []):
			var obj_rect := Rect2(point - Vector2(3.0, 2.0), Vector2(6.0, 4.0))
			for feature: Dictionary in area.get("features", []):
				if not bool(feature.get("blocks_end", true)):
					continue
				if _rects_overlap(feature.bounds, obj_rect):
					errors.append({
						"code": "objective_blocked",
						"severity": "error",
						"message": "'%s' wall or barricade overlaps an objective zone at (%.0f, %.0f)." % [label, point.x, point.y],
						"uids": [uid],
					})
					break

	for i in range(areas.size()):
		var a: Dictionary = areas[i]
		var uid_a := str(a.get("uid", ""))
		for j in range(i + 1, areas.size()):
			var b: Dictionary = areas[j]
			var uid_b := str(b.get("uid", ""))
			if str(a.get("category", "")) == "dense" and str(b.get("category", "")) == "dense" and _rects_overlap(a.bounds, b.bounds):
				errors.append({
					"code": "dense_overlap",
					"severity": "error",
					"message": "Dense ruins '%s' and '%s' overlap." % [str(a.name), str(b.name)],
					"uids": [uid_a, uid_b],
				})
			var wall_hit := false
			for fa: Dictionary in a.get("features", []):
				if not bool(fa.get("blocks_end", true)): continue
				for fb: Dictionary in b.get("features", []):
					if not bool(fb.get("blocks_end", true)): continue
					if _rects_overlap(fa.bounds, fb.bounds):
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

	for zone_key in ["attacker_zone", "defender_zone"]:
		var zone: Variant = dep_spec[zone_key]
		var zone_area := maxf(1.0, DeploymentGeometry.zone_area(zone))
		var blocked_area := 0.0
		var zone_uids: Array[String] = []
		for area: Dictionary in areas:
			for feature: Dictionary in area.get("features", []):
				if not bool(feature.get("blocks_end", true)): continue
				var feat_blocked := DeploymentGeometry.blocked_zone_area(zone, feature.bounds)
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
	var is_symmetric := _check_symmetry(normalized.objects, sym_mode)
	if sym_mode != "none" and not is_symmetric and not normalized.objects.is_empty():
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
	if not normalized.objects.is_empty() and total_pct < 8.0:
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
			"object_count": normalized.objects.size(),
			"dense_coverage_pct": snappedf(dense_pct, 0.1),
			"light_coverage_pct": snappedf(light_pct, 0.1),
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
			"elevated_surface_count": 0,
			"min_corridor_inches": -1.0,
			"symmetric": true,
		},
	}

static func _rect_inside(inner: Rect2, outer: Rect2) -> bool:
	return inner.position.x >= outer.position.x - EPSILON \
		and inner.position.y >= outer.position.y - EPSILON \
		and inner.end.x <= outer.end.x + EPSILON \
		and inner.end.y <= outer.end.y + EPSILON

static func _rects_overlap(a: Rect2, b: Rect2) -> bool:
	var inter := a.intersection(b)
	return inter.size.x > EPSILON and inter.size.y > EPSILON

static func _rect_gap(a: Rect2, b: Rect2) -> float:
	var dx := maxf(0.0, maxf(a.position.x - b.end.x, b.position.x - a.end.x))
	var dz := maxf(0.0, maxf(a.position.y - b.end.y, b.position.y - a.end.y))
	return Vector2(dx, dz).length()

static func _blocking_gap(a: Dictionary, b: Dictionary) -> float:
	var best := INF
	for fa: Dictionary in a.get("features", []):
		if not bool(fa.get("blocks_end", true)) or float(fa.get("height", 0.0)) <= 2.0:
			continue
		for fb: Dictionary in b.get("features", []):
			if not bool(fb.get("blocks_end", true)) or float(fb.get("height", 0.0)) <= 2.0:
				continue
			best = minf(best, _rect_gap(fa.bounds, fb.bounds))
	return best

static func _check_symmetry(objects: Array, symmetry_mode: String) -> bool:
	if symmetry_mode == "none" or objects.is_empty():
		return true
	for obj: Dictionary in objects:
		var pos := Vector2(float(obj.position[0]), float(obj.position[1]))
		if pos.length() <= 0.15:
			continue
		var partner := BattlefieldMap.symmetry_partner(pos, int(obj.rotation_deg), symmetry_mode)
		if partner.is_empty():
			return false
		var target_pos: Vector2 = partner.position
		var target_rot: int = int(partner.rotation_deg)
		var matched := false
		for other: Dictionary in objects:
			if str(other.catalog_id) != str(obj.catalog_id):
				continue
			var other_pos := Vector2(float(other.position[0]), float(other.position[1]))
			if other_pos.distance_to(target_pos) <= 0.05 and int(other.rotation_deg) == target_rot:
				matched = true
				break
		if not matched:
			return false
	return true
