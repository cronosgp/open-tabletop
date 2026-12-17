extends RefCounted
## Pure 2D deployment-zone geometry supporting Rect2 and polygon/exclusion zones.
## Preloads only base_geometry.gd so it stays at the bottom of the rules DAG.

const BaseGeometry = preload("res://scripts/edition_11/base_geometry.gd")
const EPSILON := 0.001

static func zone_from_value(raw: Variant) -> Dictionary:
	if raw is Rect2:
		return {"kind": "rect", "rect": raw}
	if raw is Dictionary:
		var kind := str(raw.get("kind", "")).to_lower()
		if kind == "rect" and raw.get("rect", null) is Rect2:
			return {"kind": "rect", "rect": raw.rect}
		if kind == "polygon" or raw.has("points"):
			var pts := _to_packed_points(raw.get("points", PackedVector2Array()))
			var out := {"kind": "polygon", "points": pts}
			var excl: Variant = raw.get("exclude_circle", null)
			if excl is Dictionary and float(excl.get("radius", 0.0)) > 0.0:
				out["exclude_circle"] = {
					"center": _to_vec2(excl.get("center", Vector2.ZERO)),
					"radius": float(excl.get("radius", 0.0)),
				}
			return out
	return {"kind": "rect", "rect": Rect2()}

static func _to_vec2(value: Variant) -> Vector2:
	if value is Vector2:
		return value
	if value is Array and value.size() >= 2:
		return Vector2(float(value[0]), float(value[1]))
	return Vector2.ZERO

static func _to_packed_points(raw_points: Variant) -> PackedVector2Array:
	if raw_points is PackedVector2Array:
		return raw_points
	var pts := PackedVector2Array()
	if raw_points is Array:
		for item: Variant in raw_points:
			pts.append(_to_vec2(item))
	return pts

static func is_rect_zone(raw: Variant) -> bool:
	if raw is Rect2:
		return true
	return raw is Dictionary and str(raw.get("kind", "")).to_lower() == "rect"

static func is_empty_zone(raw: Variant) -> bool:
	if raw == null:
		return true
	var zone := zone_from_value(raw)
	if str(zone.get("kind", "")) == "polygon":
		var pts_var: Variant = zone.get("points", PackedVector2Array())
		var pts: PackedVector2Array = PackedVector2Array(pts_var) if pts_var is Array or pts_var is PackedVector2Array else PackedVector2Array()
		return pts.size() < 3
	var rect: Variant = zone.get("rect", Rect2())
	if not rect is Rect2:
		return true
	var rect_value: Rect2 = rect
	return rect_value.size == Vector2.ZERO

static func _point_in_polygon_margin(point: Vector2, pts: PackedVector2Array, margin: float) -> bool:
	if pts.size() < 3:
		return false
	if Geometry2D.is_point_in_polygon(point, pts):
		return true
	return _distance_point_to_polygon_edges(point, pts) <= margin

static func _distance_point_to_polygon_edges(point: Vector2, pts: PackedVector2Array) -> float:
	if pts.size() < 2:
		return INF
	var best := INF
	for idx in range(pts.size()):
		var a := pts[idx]
		var b := pts[(idx + 1) % pts.size()]
		var closest := Geometry2D.get_closest_point_to_segment(point, a, b)
		best = minf(best, point.distance_to(closest))
	return best

static func point_in_zone(point: Vector2, zone_raw: Variant, margin: float = EPSILON) -> bool:
	if not point.is_finite():
		return false
	var zone := zone_from_value(zone_raw)
	if zone.kind == "rect":
		var rect: Rect2 = zone.rect
		if rect.size == Vector2.ZERO:
			return false
		return (
			point.x >= rect.position.x - margin
			and point.x <= rect.end.x + margin
			and point.y >= rect.position.y - margin
			and point.y <= rect.end.y + margin
		)
	var pts: PackedVector2Array = zone.get("points", PackedVector2Array())
	if not _point_in_polygon_margin(point, pts, margin):
		return false
	if zone.has("exclude_circle"):
		var excl: Dictionary = zone.exclude_circle
		if point.distance_to(excl.center) < float(excl.radius) - margin:
			return false
	return true

static func _model_perimeter_points(model: Dictionary, position_override: Variant = null, facing_override: float = NAN) -> Array[Vector2]:
	var fp := BaseGeometry.footprint(model, position_override, facing_override)
	var pos: Vector2 = fp.position
	var pts: Array[Vector2] = []
	if fp.shape == "circle":
		var r := float(fp.radius_inches)
		if r <= EPSILON:
			return [pos]
		for idx in range(16):
			pts.append(pos + Vector2.from_angle(idx * TAU / 16.0) * r)
		return pts
	var theta := float(fp.facing)
	var a := float(fp.half_length_inches)
	var b := float(fp.half_width_inches)
	var ux := Vector2.RIGHT.rotated(theta)
	var uy := Vector2.DOWN.rotated(theta)
	if fp.shape == "hull":
		return [
			pos + ux * a + uy * b,
			pos - ux * a + uy * b,
			pos - ux * a - uy * b,
			pos + ux * a - uy * b,
		]
	for idx in range(16):
		var angle := idx * TAU / 16.0
		pts.append(pos + ux * (a * cos(angle)) + uy * (b * sin(angle)))
	return pts

static func fits_inside_zone(model: Dictionary, zone_raw: Variant, margin: float = EPSILON, position_override: Variant = null, facing_override: float = NAN) -> bool:
	var zone := zone_from_value(zone_raw)
	if zone.kind == "rect":
		var rect: Rect2 = zone.rect
		if rect.size == Vector2.ZERO:
			return false
		return BaseGeometry.fits_inside_rect(model, rect, margin, position_override, facing_override)
	var pos: Vector2 = position_override if position_override is Vector2 else model.get("position", Vector2.ZERO)
	if not pos.is_finite():
		return false
	var pts: PackedVector2Array = zone.get("points", PackedVector2Array())
	if pts.size() < 3:
		return false
	if not _point_in_polygon_margin(pos, pts, margin):
		return false
	if zone.has("exclude_circle"):
		var excl: Dictionary = zone.exclude_circle
		var probe := model
		if position_override is Vector2 or not is_nan(facing_override):
			probe = model.duplicate()
			if position_override is Vector2:
				probe["position"] = position_override
			if not is_nan(facing_override):
				probe["facing"] = facing_override
		var d := BaseGeometry.distance_to_point(probe, excl.center)
		if d < float(excl.radius) - margin:
			return false
	var perimeter := _model_perimeter_points(model, position_override, facing_override)
	for p: Vector2 in perimeter:
		if not _point_in_polygon_margin(p, pts, margin):
			return false
	# Check if any model edge crosses a reflex polygon edge into the exterior.
	var n_poly := pts.size()
	var n_perim := perimeter.size()
	for i in range(n_perim):
		var b0 := perimeter[i]
		var b1 := perimeter[(i + 1) % n_perim]
		var hits: Array[float] = [0.0, 1.0]
		for j in range(n_poly):
			var p0 := pts[j]
			var p1 := pts[(j + 1) % n_poly]
			var inter: Variant = Geometry2D.segment_intersects_segment(b0, b1, p0, p1)
			if inter is Vector2:
				var seg_len := b0.distance_to(b1)
				if seg_len > 1e-6:
					hits.append(clampf(b0.distance_to(inter) / seg_len, 0.0, 1.0))
		if hits.size() > 2:
			hits.sort()
			for k in range(hits.size() - 1):
				var mid_t := 0.5 * (hits[k] + hits[k + 1])
				var mid_pt := b0.lerp(b1, mid_t)
				if not _point_in_polygon_margin(mid_pt, pts, margin):
					return false
	return true

static func overlaps_zone(model: Dictionary, zone_raw: Variant, margin: float = EPSILON) -> bool:
	var zone := zone_from_value(zone_raw)
	if zone.kind == "rect":
		var rect: Rect2 = zone.rect
		if rect.size == Vector2.ZERO:
			return false
		return BaseGeometry.within_rect(model, rect, margin)
	var pos: Vector2 = model.get("position", Vector2.ZERO)
	if not pos.is_finite():
		return false
	var pts: PackedVector2Array = zone.get("points", PackedVector2Array())
	if pts.size() < 3:
		return false
	if point_in_zone(pos, zone, margin):
		return true
	for p: Vector2 in _model_perimeter_points(model):
		if point_in_zone(p, zone, margin):
			return true
	for v: Vector2 in pts:
		if BaseGeometry.distance_to_point(model, v) <= margin:
			if not zone.has("exclude_circle") or v.distance_to(zone.exclude_circle.center) >= float(zone.exclude_circle.radius) - margin:
				return true
	# Check polygon edge to model footprint intersection via closest point on each edge.
	for j in range(pts.size()):
		var a := pts[j]
		var b := pts[(j + 1) % pts.size()]
		var closest := Geometry2D.get_closest_point_to_segment(pos, a, b)
		if BaseGeometry.distance_to_point(model, closest) <= margin:
			if not zone.has("exclude_circle") or closest.distance_to(zone.exclude_circle.center) >= float(zone.exclude_circle.radius) - margin:
				return true
	return false

static func distance_to_zone(model: Dictionary, zone_raw: Variant) -> float:
	var zone := zone_from_value(zone_raw)
	if zone.kind == "rect":
		return BaseGeometry.distance_to_rect(model, zone.rect)
	if overlaps_zone(model, zone, EPSILON):
		return 0.0
	var pts: PackedVector2Array = zone.get("points", PackedVector2Array())
	if pts.size() < 3:
		return INF
	var best := INF
	var perimeter := _model_perimeter_points(model)
	perimeter.append(model.get("position", Vector2.ZERO))
	for j in range(pts.size()):
		var a := pts[j]
		var b := pts[(j + 1) % pts.size()]
		for sample_t in [0.0, 0.25, 0.5, 0.75, 1.0]:
			var ep := a.lerp(b, sample_t)
			if zone.has("exclude_circle") and ep.distance_to(zone.exclude_circle.center) < float(zone.exclude_circle.radius) - EPSILON:
				continue
			best = minf(best, BaseGeometry.distance_to_point(model, ep))
	if zone.has("exclude_circle"):
		var excl: Dictionary = zone.exclude_circle
		var c: Vector2 = excl.center
		var r := float(excl.radius)
		for k in range(32):
			var pt := c + Vector2.from_angle(k * TAU / 32.0) * r
			if _point_in_polygon_margin(pt, pts, EPSILON):
				best = minf(best, BaseGeometry.distance_to_point(model, pt))
	for mp: Vector2 in perimeter:
		if _point_in_polygon_margin(mp, pts, EPSILON) and zone.has("exclude_circle"):
			var excl: Dictionary = zone.exclude_circle
			var excl_center: Vector2 = excl.center
			var d_center := mp.distance_to(excl_center)
			if d_center < float(excl.radius):
				var radial: Vector2 = (mp - excl_center).normalized()
				if radial == Vector2.ZERO:
					radial = Vector2.RIGHT
				var arc_pt: Vector2 = excl_center + radial * float(excl.radius)
				if _point_in_polygon_margin(arc_pt, pts, EPSILON):
					best = minf(best, BaseGeometry.distance_to_point(model, arc_pt))
		for j in range(pts.size()):
			var closest := Geometry2D.get_closest_point_to_segment(mp, pts[j], pts[(j + 1) % pts.size()])
			if not zone.has("exclude_circle") or closest.distance_to(zone.exclude_circle.center) >= float(zone.exclude_circle.radius) - EPSILON:
				best = minf(best, mp.distance_to(closest))
	return best

static func zone_bounds(zone_raw: Variant) -> Rect2:
	var zone := zone_from_value(zone_raw)
	if zone.kind == "rect":
		return zone.rect
	var pts: PackedVector2Array = zone.get("points", PackedVector2Array())
	if pts.is_empty():
		return Rect2()
	var min_pt := pts[0]
	var max_pt := pts[0]
	for p: Vector2 in pts:
		min_pt.x = minf(min_pt.x, p.x)
		min_pt.y = minf(min_pt.y, p.y)
		max_pt.x = maxf(max_pt.x, p.x)
		max_pt.y = maxf(max_pt.y, p.y)
	return Rect2(min_pt, max_pt - min_pt)

static func zone_center(zone_raw: Variant) -> Vector2:
	var zone := zone_from_value(zone_raw)
	if zone.kind == "rect":
		return zone.rect.get_center()
	var pts: PackedVector2Array = zone.get("points", PackedVector2Array())
	if pts.is_empty():
		return Vector2.ZERO
	var sum := Vector2.ZERO
	for p: Vector2 in pts:
		sum += p
	return sum / float(pts.size())

static func _polygon_area(pts: PackedVector2Array) -> float:
	if pts.size() < 3:
		return 0.0
	var acc := 0.0
	for i in range(pts.size()):
		var a := pts[i]
		var b := pts[(i + 1) % pts.size()]
		acc += a.x * b.y - b.x * a.y
	return absf(acc) * 0.5

static func zone_area(zone_raw: Variant) -> float:
	var zone := zone_from_value(zone_raw)
	if zone.kind == "rect":
		return zone.rect.get_area()
	var pts: PackedVector2Array = zone.get("points", PackedVector2Array())
	var area := _polygon_area(pts)
	if zone.has("exclude_circle"):
		var excl: Dictionary = zone.exclude_circle
		var r := float(excl.radius)
		# Approximate excluded portion inside polygon via 0.25" subgrid if circle intersects bounds.
		var bounds := zone_bounds(zone)
		if bounds.size.x > 0.0 and bounds.size.y > 0.0:
			var step := 0.5
			var nx := maxi(1, int(ceilf(bounds.size.x / step)))
			var ny := maxi(1, int(ceilf(bounds.size.y / step)))
			var cell_area := (bounds.size.x / float(nx)) * (bounds.size.y / float(ny))
			var inside_count := 0
			for ix in range(nx):
				var px := bounds.position.x + (float(ix) + 0.5) * (bounds.size.x / float(nx))
				for iy in range(ny):
					var py := bounds.position.y + (float(iy) + 0.5) * (bounds.size.y / float(ny))
					if point_in_zone(Vector2(px, py), zone, 0.0):
						inside_count += 1
			return float(inside_count) * cell_area
		area = maxf(1.0, area - 0.25 * PI * r * r)
	return area

static func blocked_zone_area_polygon(zone_raw: Variant, feature_poly: PackedVector2Array) -> float:
	if feature_poly.size() < 3:
		return 0.0
	var zone := zone_from_value(zone_raw)
	var zone_poly: PackedVector2Array
	if zone.kind == "rect":
		zone_poly = BaseGeometry.polygon_from_rect(zone.rect)
	else:
		zone_poly = zone.get("points", PackedVector2Array())
		if zone.has("exclude_circle"):
			# Subtract an excluded center circle by bounded sampling inside the polygon intersection.
			var excluded: Dictionary = zone.exclude_circle
			var intersections := Geometry2D.intersect_polygons(zone_poly, feature_poly)
			if intersections.is_empty():
				return 0.0
			var bounds := Rect2()
			var first := true
			for polygon: PackedVector2Array in intersections:
				var polygon_bounds := BaseGeometry.polygon_aabb(polygon)
				if first:
					bounds = polygon_bounds
					first = false
				else:
					bounds = bounds.merge(polygon_bounds)
			var nx := maxi(2, mini(48, int(ceilf(bounds.size.x * 2.0))))
			var ny := maxi(2, mini(48, int(ceilf(bounds.size.y * 2.0))))
			var cell_area := (bounds.size.x / float(nx)) * (bounds.size.y / float(ny))
			var blocked := 0.0
			for ix in range(nx):
				var px := bounds.position.x + (float(ix) + 0.5) * (bounds.size.x / float(nx))
				for iy in range(ny):
					var py := bounds.position.y + (float(iy) + 0.5) * (bounds.size.y / float(ny))
					var point := Vector2(px, py)
					if point.distance_to(excluded.center) < float(excluded.radius) - EPSILON:
						continue
					for polygon: PackedVector2Array in intersections:
						if BaseGeometry.point_in_convex_polygon(point, polygon, 0.0):
							blocked += cell_area
							break
			return blocked
	var intersections := Geometry2D.intersect_polygons(zone_poly, feature_poly)
	var area := 0.0
	for polygon: PackedVector2Array in intersections:
		area += BaseGeometry._polygon_area(polygon)
	return area

static func blocked_zone_area(zone_raw: Variant, feature_rect: Rect2) -> float:
	var zone := zone_from_value(zone_raw)
	if zone.kind == "rect":
		var inter: Rect2 = zone.rect.intersection(feature_rect)
		if inter.size.x > EPSILON and inter.size.y > EPSILON:
			return inter.get_area()
		return 0.0
	var bounds := zone_bounds(zone)
	var clipped := bounds.intersection(feature_rect)
	if clipped.size.x <= EPSILON or clipped.size.y <= EPSILON:
		return 0.0
	var nx := maxi(2, mini(24, int(ceilf(clipped.size.x * 2.0))))
	var ny := maxi(2, mini(24, int(ceilf(clipped.size.y * 2.0))))
	var cell_area := (clipped.size.x / float(nx)) * (clipped.size.y / float(ny))
	var blocked := 0.0
	for ix in range(nx):
		var px := clipped.position.x + (float(ix) + 0.5) * (clipped.size.x / float(nx))
		for iy in range(ny):
			var py := clipped.position.y + (float(iy) + 0.5) * (clipped.size.y / float(ny))
			if point_in_zone(Vector2(px, py), zone, 0.0):
				blocked += cell_area
	return blocked

static func zone_outline_segments(zone_raw: Variant) -> Array[Dictionary]:
	var segments: Array[Dictionary] = []
	var zone := zone_from_value(zone_raw)
	if zone.kind == "rect":
		var r: Rect2 = zone.rect
		var c0 := r.position
		var c1 := Vector2(r.end.x, r.position.y)
		var c2 := r.end
		var c3 := Vector2(r.position.x, r.end.y)
		segments.append({"a": c0, "b": c1})
		segments.append({"a": c1, "b": c2})
		segments.append({"a": c2, "b": c3})
		segments.append({"a": c3, "b": c0})
		return segments
	var pts: PackedVector2Array = zone.get("points", PackedVector2Array())
	if pts.size() < 2:
		return segments
	var has_excl := zone.has("exclude_circle")
	var c := Vector2.ZERO
	var rad := 0.0
	if has_excl:
		c = zone.exclude_circle.center
		rad = float(zone.exclude_circle.radius)
	for i in range(pts.size()):
		var a := pts[i]
		var b := pts[(i + 1) % pts.size()]
		if not has_excl:
			segments.append({"a": a, "b": b})
		else:
			var steps := 16
			for k in range(steps):
				var p0 := a.lerp(b, float(k) / float(steps))
				var p1 := a.lerp(b, float(k + 1) / float(steps))
				if p0.distance_to(c) >= rad - 0.1 and p1.distance_to(c) >= rad - 0.1:
					segments.append({"a": p0, "b": p1})
	if has_excl:
		var arc_steps := 32
		for k in range(arc_steps):
			var p0 := c + Vector2.from_angle(float(k) * TAU / float(arc_steps)) * rad
			var p1 := c + Vector2.from_angle(float(k + 1) * TAU / float(arc_steps)) * rad
			var mid := 0.5 * (p0 + p1)
			if _point_in_polygon_margin(mid, pts, 0.15):
				segments.append({"a": p0, "b": p1})
	return segments

static func in_no_mans_land(model: Dictionary, zone_a_raw: Variant, zone_b_raw: Variant, board_size: Vector2) -> bool:
	if not bool(model.get("on_battlefield", true)):
		return false
	var board_rect := Rect2(-board_size * 0.5, board_size)
	if not BaseGeometry.fits_inside_rect(model, board_rect, EPSILON):
		return false
	if overlaps_zone(model, zone_a_raw, EPSILON) or overlaps_zone(model, zone_b_raw, EPSILON):
		return false
	return true

static func _territory_line_points(territory_line: Dictionary) -> Dictionary:
	if territory_line.is_empty():
		return {}
	var raw_a: Variant = territory_line.get("a", null)
	var raw_b: Variant = territory_line.get("b", null)
	if raw_a == null or raw_b == null:
		return {}
	var a := _to_vec2(raw_a)
	var b := _to_vec2(raw_b)
	var direction := b - a
	if direction.length_squared() <= 1e-8:
		return {}
	return {"a": a, "direction": direction, "attacker_side": float(territory_line.get("attacker_side", 0.0))}

static func point_in_territory(point: Vector2, own_zone_raw: Variant, opp_zone_raw: Variant, _board_size: Vector2, territory_line: Dictionary = {}) -> bool:
	var own_zone := zone_from_value(own_zone_raw)
	var opp_zone := zone_from_value(opp_zone_raw)
	var line := _territory_line_points(territory_line)
	if not line.is_empty():
		var own_center := zone_center(own_zone)
		var line_dir: Vector2 = line.direction
		var own_side := (own_center - Vector2(line.a)).cross(line_dir)
		if absf(own_side) > EPSILON:
			var point_side := (point - Vector2(line.a)).cross(line_dir)
			if absf(point_side) <= EPSILON:
				return false
			return signf(point_side) == signf(own_side)
	if own_zone.kind == "rect" and opp_zone.kind == "rect":
		var center: Vector2 = own_zone.rect.get_center()
		var horizontal_split := absf(center.x) >= absf(center.y)
		var coord: float = point.x if horizontal_split else point.y
		var center_coord: float = center.x if horizontal_split else center.y
		if is_zero_approx(center_coord) or is_zero_approx(coord):
			return false
		return signf(coord) == signf(center_coord)
	var own_center := zone_center(own_zone)
	var opp_center := zone_center(opp_zone)
	var axis := opp_center - own_center
	if axis.length_squared() <= 1e-6:
		return false
	var midpoint := 0.5 * (own_center + opp_center)
	var proj := (point - midpoint).dot(axis.normalized())
	return proj < -EPSILON

static func model_outside_own_territory(model: Dictionary, own_zone_raw: Variant, opp_zone_raw: Variant, _board_size: Vector2, territory_line: Dictionary = {}) -> bool:
	var own_zone := zone_from_value(own_zone_raw)
	var opp_zone := zone_from_value(opp_zone_raw)
	var own_center := zone_center(own_zone)
	var opp_center := zone_center(opp_zone)
	var line := _territory_line_points(territory_line)
	if not line.is_empty():
		var line_dir: Vector2 = line.direction
		var own_side := (own_center - Vector2(line.a)).cross(line_dir)
		if absf(own_side) <= EPSILON:
			return false
		var own_sign := signf(own_side)
		for perimeter_point: Vector2 in _model_perimeter_points(model):
			var side := (perimeter_point - Vector2(line.a)).cross(line_dir)
			if side * own_sign >= -EPSILON:
				return false
		return true
	if own_zone.kind == "rect" and opp_zone.kind == "rect":
		var horizontal_split := absf(own_center.x) >= absf(own_center.y)
		var owner_on_negative := own_center.x < 0.0 if horizontal_split else own_center.y < 0.0
		if is_zero_approx(own_center.x) and is_zero_approx(own_center.y):
			return false
		var ext := BaseGeometry.aabb_half_extents(model)
		var axis_coord: float = model.position.x if horizontal_split else model.position.y
		var axis_ext: float = ext.x if horizontal_split else ext.y
		if owner_on_negative and axis_coord - axis_ext <= EPSILON:
			return false
		if not owner_on_negative and axis_coord + axis_ext >= -EPSILON:
			return false
		return true
	var axis := (opp_center - own_center)
	if axis.length_squared() <= 1e-6:
		return false
	var dir := axis.normalized()
	var midpoint := 0.5 * (own_center + opp_center)
	for p: Vector2 in _model_perimeter_points(model):
		if (p - midpoint).dot(dir) <= EPSILON:
			return false
	return true

static func model_wholly_in_territory(model: Dictionary, own_zone_raw: Variant, opp_zone_raw: Variant, _board_size: Vector2, territory_line: Dictionary = {}) -> bool:
	var own_zone := zone_from_value(own_zone_raw)
	var opp_zone := zone_from_value(opp_zone_raw)
	var own_center := zone_center(own_zone)
	var opp_center := zone_center(opp_zone)
	var line := _territory_line_points(territory_line)
	if not line.is_empty():
		var line_dir: Vector2 = line.direction
		var own_side := (own_center - Vector2(line.a)).cross(line_dir)
		if absf(own_side) <= EPSILON:
			return false
		var own_sign := signf(own_side)
		for perimeter_point: Vector2 in _model_perimeter_points(model):
			var side := (perimeter_point - Vector2(line.a)).cross(line_dir)
			if side * own_sign <= EPSILON:
				return false
		return true
	if own_zone.kind == "rect" and opp_zone.kind == "rect":
		var horizontal_split := absf(own_center.x) >= absf(own_center.y)
		var owner_on_negative := own_center.x < 0.0 if horizontal_split else own_center.y < 0.0
		if is_zero_approx(own_center.x) and is_zero_approx(own_center.y):
			return false
		var ext := BaseGeometry.aabb_half_extents(model)
		var axis_coord: float = model.position.x if horizontal_split else model.position.y
		var axis_ext: float = ext.x if horizontal_split else ext.y
		if owner_on_negative and axis_coord + axis_ext > EPSILON:
			return false
		if not owner_on_negative and axis_coord - axis_ext < -EPSILON:
			return false
		return true
	var axis := (opp_center - own_center)
	if axis.length_squared() <= 1e-6:
		return false
	var dir := axis.normalized()
	var midpoint := 0.5 * (own_center + opp_center)
	for p: Vector2 in _model_perimeter_points(model):
		if (p - midpoint).dot(dir) > EPSILON:
			return false
	return true
