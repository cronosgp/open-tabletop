extends RefCounted
## Pure 2D footprint geometry for circular bases, oriented oval bases, and oriented rectangular hulls.
## Zero UI, Node, or external edition_11 dependencies so it sits at the base of the rules DAG.

const EPSILON := 0.001
const MM_PER_INCH := 25.4
const GJK_MAX_ITERATIONS := 32
const GJK_TOLERANCE := 0.000001
const OVERRIDES_PATH := "res://data/edition_11/base_footprint_overrides.json"
static var _overrides_cache: Dictionary = {}

static func _load_overrides() -> Dictionary:
	if not _overrides_cache.is_empty():
		return _overrides_cache
	var file := FileAccess.open(OVERRIDES_PATH, FileAccess.READ)
	if file == null:
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if parsed is Dictionary:
		_overrides_cache = parsed
	return _overrides_cache

static func resolve_profile_base(slug: String, profile: Dictionary, role: String = "") -> Dictionary:
	var table := _load_overrides()
	var override: Dictionary = {}
	if not role.is_empty():
		var role_key := "%s:%s" % [slug, role]
		var role_map: Variant = table.get("role_overrides", {})
		if role_map is Dictionary and role_map.has(role_key) and role_map[role_key] is Dictionary:
			override = role_map[role_key]
	if override.is_empty():
		var unit_map: Variant = table.get("overrides", {})
		if unit_map is Dictionary and unit_map.has(slug) and unit_map[slug] is Dictionary:
			override = unit_map[slug]
	var keywords: Array = profile.get("keywords", [])
	if not override.is_empty():
		var shape := str(override.get("shape", "circle"))
		if shape == "hull":
			return base_from_mm(0.0, keywords, false, Vector2(float(override.get("length_mm", 0.0)), float(override.get("width_mm", 0.0))), str(override.get("dimensions_source", "curated_hull_proxy")))
		if shape == "oval":
			var length_mm := float(override.get("length_mm", 0.0))
			var width_mm := float(override.get("width_mm", 0.0))
			var result := base_from_mm([length_mm, width_mm], keywords, bool(override.get("flying_stem_or_hover_stand", false)), Vector2.ZERO, str(override.get("dimensions_source", "wahapedia_11e_exact")))
			if bool(override.get("flying_stem_or_hover_stand", false)):
				result["flying_stem_or_hover_stand"] = true
			return result
		if shape == "circle" and bool(override.get("flying_stem_or_hover_stand", false)):
			var diameter_mm := float(override.get("diameter_mm", 0.0))
			var radius_in := diameter_mm / (2.0 * MM_PER_INCH) if diameter_mm > 0.0 else float(profile.get("base_radius_inches", 0.0))
			var dummy := {"keywords": keywords, "base": {"shape": "circle", "radius_inches": radius_in, "flying_stem_or_hover_stand": true}}
			return {"shape": "circle", "radius_inches": radius_in, "flying_stem_or_hover_stand": true, "pivot_inches": _inferred_pivot(dummy, "circle", true)}
	var oval_mm := parse_oval_mm(profile.get("base_size_source_mm"))
	if oval_mm.x > 0.0 and oval_mm.y > 0.0:
		return base_from_mm([oval_mm.x, oval_mm.y], keywords, false, Vector2.ZERO, "wahapedia_11e_exact")
	return {"shape": "circle", "radius_inches": float(profile.get("base_radius_inches", 0.0))}

static func apply_unit_base(unit: Dictionary, base_dict: Dictionary) -> void:
	unit["base"] = base_dict.duplicate(true)
	unit["radius"] = bounding_radius(unit)
	if not unit.has("facing"):
		unit["facing"] = 0.0 if int(unit.get("owner", 1)) == 1 else PI

## Normalized footprint descriptor for any unit dictionary or lightweight test proxy.
static func footprint(model: Dictionary, position_override: Variant = null, facing_override: float = NAN) -> Dictionary:
	var pos: Vector2 = position_override if position_override is Vector2 else model.get("position", Vector2.ZERO)
	var theta := float(model.get("facing", 0.0)) if is_nan(facing_override) else facing_override
	var raw_base: Variant = model.get("base", {})
	var base: Dictionary = raw_base if raw_base is Dictionary else {}
	var shape := str(base.get("shape", "circle")).to_lower()
	var pivot := float(base.get("pivot_inches", 0.0))
	if shape in ["oval", "hull"]:
		var hl := maxf(0.0, float(base.get("half_length_inches", model.get("radius", 0.0))))
		var hw := maxf(0.0, float(base.get("half_width_inches", hl)))
		var bound := maxf(hl, hw) if shape == "oval" else sqrt(hl * hl + hw * hw)
		if pivot <= 0.0 and not base.has("pivot_inches"):
			pivot = _inferred_pivot(model, shape, false)
		return {
			"shape": shape,
			"position": pos,
			"facing": wrapf(theta, -PI, PI),
			"half_length_inches": hl,
			"half_width_inches": hw,
			"radius_inches": bound,
			"dimensions_source": str(base.get("dimensions_source", "wahapedia_11e_exact" if shape == "oval" else "curated_hull_proxy")),
			"pivot_inches": pivot,
		}
	var radius := maxf(0.0, float(base.get("radius_inches", model.get("radius", 0.0))))
	if pivot <= 0.0 and not base.has("pivot_inches"):
		pivot = _inferred_pivot(model, "circle", bool(base.get("flying_stem_or_hover_stand", false)))
	return {
		"shape": "circle",
		"position": pos,
		"facing": wrapf(theta, -PI, PI),
		"half_length_inches": radius,
		"half_width_inches": radius,
		"radius_inches": radius,
		"dimensions_source": str(base.get("dimensions_source", "wahapedia_11e_exact")),
		"pivot_inches": pivot,
	}

static func _inferred_pivot(model: Dictionary, shape: String, flying_stem_or_hover_stand: bool) -> float:
	if _has_keyword(model, "AIRCRAFT"):
		return 0.0
	var is_monster_or_vehicle := _has_keyword(model, "MONSTER") or _has_keyword(model, "VEHICLE")
	if shape == "circle":
		var radius := maxf(0.0, float(model.get("base", {}).get("radius_inches", model.get("radius", 0.0))))
		if flying_stem_or_hover_stand and _has_keyword(model, "VEHICLE") and radius * 2.0 * MM_PER_INCH > 32.0 + EPSILON:
			return 2.0
		return 0.0
	return 2.0 if is_monster_or_vehicle else 1.0

static func _has_keyword(record: Dictionary, target: String) -> bool:
	var upper := target.to_upper()
	for value: Variant in record.get("keywords", []):
		if str(value).strip_edges().to_upper() == upper:
			return true
	return false

static func is_circular(model: Dictionary) -> bool:
	var raw_base: Variant = model.get("base", {})
	if not raw_base is Dictionary:
		return true
	return str(raw_base.get("shape", "circle")).to_lower() == "circle"

static func bounding_radius(model: Dictionary) -> float:
	return float(footprint(model).radius_inches)

static func inscribed_radius(model: Dictionary) -> float:
	var fp := footprint(model)
	return float(fp.radius_inches) if fp.shape == "circle" else minf(float(fp.half_length_inches), float(fp.half_width_inches))

static func pivot_cost(model: Dictionary, old_facing: float, new_facing: float) -> float:
	if is_nan(new_facing):
		return 0.0
	if absf(angle_difference(old_facing, new_facing)) <= EPSILON:
		return 0.0
	return float(footprint(model).pivot_inches)

static func base_from_mm(base_mm: Variant, keywords: Array = [], flying_stem_or_hover_stand: bool = false, hull_dims_mm: Vector2 = Vector2.ZERO, dimensions_source: String = "") -> Dictionary:
	var dummy := {"keywords": keywords}
	if hull_dims_mm.x > 0.0 and hull_dims_mm.y > 0.0:
		var hl := hull_dims_mm.x / (2.0 * MM_PER_INCH)
		var hw := hull_dims_mm.y / (2.0 * MM_PER_INCH)
		var bound := sqrt(hl * hl + hw * hw)
		return {
			"shape": "hull",
			"half_length_inches": hl,
			"half_width_inches": hw,
			"radius_inches": bound,
			"dimensions_source": dimensions_source if not dimensions_source.is_empty() else "curated_hull_proxy",
			"pivot_inches": _inferred_pivot(dummy, "hull", false),
		}
	var oval_mm := parse_oval_mm(base_mm)
	if oval_mm.x > 0.0 and oval_mm.y > 0.0:
		var hl := maxf(oval_mm.x, oval_mm.y) / (2.0 * MM_PER_INCH)
		var hw := minf(oval_mm.x, oval_mm.y) / (2.0 * MM_PER_INCH)
		return {
			"shape": "oval",
			"half_length_inches": hl,
			"half_width_inches": hw,
			"radius_inches": hl,
			"dimensions_source": dimensions_source if not dimensions_source.is_empty() else "wahapedia_11e_exact",
			"pivot_inches": _inferred_pivot(dummy, "oval", false),
		}
	var diameter := 0.0
	if base_mm is int or base_mm is float:
		diameter = float(base_mm)
	var radius := maxf(0.0, diameter / (2.0 * MM_PER_INCH))
	dummy["base"] = {"shape": "circle", "radius_inches": radius, "flying_stem_or_hover_stand": flying_stem_or_hover_stand}
	return {
		"shape": "circle",
		"radius_inches": radius,
		"flying_stem_or_hover_stand": flying_stem_or_hover_stand,
		"dimensions_source": dimensions_source if not dimensions_source.is_empty() else "wahapedia_11e_exact",
		"pivot_inches": _inferred_pivot(dummy, "circle", flying_stem_or_hover_stand),
	}

static func parse_oval_mm(value: Variant) -> Vector2:
	if value is Array and value.size() == 2 and (value[0] is int or value[0] is float) and (value[1] is int or value[1] is float):
		var a := float(value[0])
		var b := float(value[1])
		if a > 0.0 and b > 0.0 and absf(a - b) > 0.01:
			return Vector2(maxf(a, b), minf(a, b))
	if value is String:
		var raw_str: String = value
		var cleaned := raw_str.to_lower().replace("flying base", "").replace("mm", "").strip_edges()
		if "x" in cleaned:
			var parts := cleaned.split("x", false)
			if parts.size() == 2 and parts[0].strip_edges().is_valid_float() and parts[1].strip_edges().is_valid_float():
				var a := parts[0].strip_edges().to_float()
				var b := parts[1].strip_edges().to_float()
				if a > 0.0 and b > 0.0:
					return Vector2(maxf(a, b), minf(a, b))
	return Vector2.ZERO

static func aabb_half_extents(model: Dictionary, facing_override: float = NAN) -> Vector2:
	var fp := footprint(model, null, facing_override)
	if fp.shape == "circle":
		return Vector2(fp.radius_inches, fp.radius_inches)
	var c := absf(cos(float(fp.facing)))
	var s := absf(sin(float(fp.facing)))
	var a := float(fp.half_length_inches)
	var b := float(fp.half_width_inches)
	if fp.shape == "hull":
		return Vector2(a * c + b * s, a * s + b * c)
	return Vector2(sqrt(a * a * c * c + b * b * s * s), sqrt(a * a * s * s + b * b * c * c))

static func fits_inside_rect(model: Dictionary, rect: Rect2, margin: float = EPSILON, position_override: Variant = null, facing_override: float = NAN) -> bool:
	var pos: Vector2 = position_override if position_override is Vector2 else model.get("position", Vector2.ZERO)
	if not pos.is_finite():
		return false
	var ext := aabb_half_extents(model, facing_override)
	return (
		pos.x - ext.x >= rect.position.x - margin
		and pos.x + ext.x <= rect.end.x + margin
		and pos.y - ext.y >= rect.position.y - margin
		and pos.y + ext.y <= rect.end.y + margin
	)

static func _rect_footprint(rect: Rect2) -> Dictionary:
	var half := rect.size * 0.5
	return {
		"shape": "hull",
		"position": rect.get_center(),
		"facing": 0.0,
		"half_length_inches": maxf(0.0, half.x),
		"half_width_inches": maxf(0.0, half.y),
		"radius_inches": half.length(),
	}

static func _shrink_footprint(fp: Dictionary, inset: float) -> Dictionary:
	if inset <= 0.0:
		return fp
	var copy := fp.duplicate()
	copy.half_length_inches = maxf(0.0, float(fp.half_length_inches) - inset)
	copy.half_width_inches = maxf(0.0, float(fp.half_width_inches) - inset)
	copy.radius_inches = maxf(0.0, float(fp.radius_inches) - inset)
	return copy

static func _support(fp: Dictionary, dir: Vector2) -> Vector2:
	var pos: Vector2 = fp.position
	if fp.shape == "circle":
		var len_sq := dir.length_squared()
		if len_sq <= 1e-12:
			return pos
		return pos + dir * (float(fp.radius_inches) / sqrt(len_sq))
	var theta := float(fp.facing)
	var local_dir := dir.rotated(-theta)
	var a := float(fp.half_length_inches)
	var b := float(fp.half_width_inches)
	var local_support := Vector2.ZERO
	if fp.shape == "hull":
		local_support = Vector2(a if local_dir.x >= 0.0 else -a, b if local_dir.y >= 0.0 else -b)
	else:
		var denom := sqrt(a * a * local_dir.x * local_dir.x + b * b * local_dir.y * local_dir.y)
		if denom > 1e-12:
			local_support = Vector2(a * a * local_dir.x / denom, b * b * local_dir.y / denom)
	return pos + local_support.rotated(theta)

static func _point_distance_fp(fp: Dictionary, point: Vector2) -> float:
	var delta: Vector2 = point - Vector2(fp.position)
	if fp.shape == "circle":
		return maxf(0.0, delta.length() - float(fp.radius_inches))
	var local_p := delta.rotated(-float(fp.facing))
	var a := float(fp.half_length_inches)
	var b := float(fp.half_width_inches)
	if fp.shape == "hull":
		var q := Vector2(absf(local_p.x) - a, absf(local_p.y) - b)
		return Vector2(maxf(q.x, 0.0), maxf(q.y, 0.0)).length()
	if a <= 1e-9 or b <= 1e-9:
		return local_p.length()
	var px := absf(local_p.x)
	var py := absf(local_p.y)
	if (px * px) / (a * a) + (py * py) / (b * b) <= 1.0:
		return 0.0
	var closest := _closest_point_on_first_quadrant_ellipse(a, b, px, py)
	return Vector2(px - closest.x, py - closest.y).length()

static func _point_signed_distance_fp(fp: Dictionary, point: Vector2) -> float:
	var delta: Vector2 = point - Vector2(fp.position)
	if fp.shape == "circle":
		return delta.length() - float(fp.radius_inches)
	var local_p := delta.rotated(-float(fp.facing))
	var a := float(fp.half_length_inches)
	var b := float(fp.half_width_inches)
	if fp.shape == "hull":
		var q := Vector2(absf(local_p.x) - a, absf(local_p.y) - b)
		return Vector2(maxf(q.x, 0.0), maxf(q.y, 0.0)).length() + minf(maxf(q.x, q.y), 0.0)
	if a <= 1e-9 or b <= 1e-9:
		return local_p.length()
	var px := absf(local_p.x)
	var py := absf(local_p.y)
	var inside := (px * px) / (a * a) + (py * py) / (b * b) <= 1.0
	var closest := _closest_point_on_first_quadrant_ellipse(a, b, px, py)
	var dist := Vector2(px - closest.x, py - closest.y).length()
	return -dist if inside else dist

static func _closest_point_on_first_quadrant_ellipse(a: float, b: float, px: float, py: float) -> Vector2:
	# Eberly's robust bisection for closest point on ellipse (x/a)^2 + (y/b)^2 = 1 for px >= 0, py >= 0.
	if py <= 1e-12:
		if px * a <= a * a - b * b and a > b:
			var x := a * a * px / (a * a - b * b)
			var y := b * sqrt(maxf(0.0, 1.0 - (x / a) * (x / a)))
			return Vector2(x, y)
		return Vector2(a, 0.0)
	if px <= 1e-12:
		if py * b <= b * b - a * a and b > a:
			var y := b * b * py / (b * b - a * a)
			var x := a * sqrt(maxf(0.0, 1.0 - (y / b) * (y / b)))
			return Vector2(x, y)
		return Vector2(0.0, b)
	var z0 := px / a
	var z1 := py / b
	var g0 := z0 * z0 + z1 * z1 - 1.0
	if absf(g0) <= 1e-9:
		return Vector2(px, py)
	var r0 := (a / b) * (a / b) if a >= b else (b / a) * (b / a)
	var t0 := (b * py - b * b) if a >= b else (a * px - a * a)
	var t1 := 0.0
	if g0 < 0.0:
		t1 = 0.0
	else:
		t0 = maxf(-minf(a * a, b * b), t0)
		t1 = Vector2(a * px, b * py).length() - minf(a * a, b * b)
	if t0 > t1:
		var tmp := t0
		t0 = t1
		t1 = tmp
	# Safe bracket around the unique root in (-min(a^2, b^2), +inf):
	var min_sq := minf(a * a, b * b)
	var low := -min_sq + maxf(a * px, b * py) * 1e-7 if g0 < 0.0 else 0.0
	var high := 0.0 if g0 < 0.0 else Vector2(a * px, b * py).length()
	if g0 < 0.0:
		while _ellipse_g(a, b, px, py, low) <= 0.0 and low > -min_sq + 1e-12:
			low = 0.5 * (low - min_sq)
	else:
		while _ellipse_g(a, b, px, py, high) > 0.0:
			high = maxf(1.0, high * 2.0)
	for _iter in range(40):
		var mid := 0.5 * (low + high)
		if mid == low or mid == high:
			break
		if _ellipse_g(a, b, px, py, mid) > 0.0:
			low = mid
		else:
			high = mid
	var t := 0.5 * (low + high)
	return Vector2(a * a * px / (t + a * a), b * b * py / (t + b * b))

static func _ellipse_g(a: float, b: float, px: float, py: float, t: float) -> float:
	var u := a * px / (t + a * a)
	var v := b * py / (t + b * b)
	return u * u + v * v - 1.0

static func _triple_product(a: Vector2, b: Vector2, c: Vector2) -> Vector2:
	# (a x b) x c in 2D = b * (a . c) - a * (b . c)
	return b * a.dot(c) - a * b.dot(c)

static func _closest_point_on_segment(a: Vector2, b: Vector2) -> Dictionary:
	var ab := b - a
	var len_sq := ab.length_squared()
	if len_sq <= 1e-12:
		return {"point": a, "keep": [a]}
	var t := clampf(-a.dot(ab) / len_sq, 0.0, 1.0)
	if t <= 1e-9:
		return {"point": a, "keep": [a]}
	if t >= 1.0 - 1e-9:
		return {"point": b, "keep": [b]}
	return {"point": a + ab * t, "keep": [a, b]}

static func _point_in_triangle_2d(p: Vector2, a: Vector2, b: Vector2, c: Vector2) -> bool:
	var ab := b - a
	var bc := c - b
	var ca := a - c
	var c1 := ab.cross(p - a)
	var c2 := bc.cross(p - b)
	var c3 := ca.cross(p - c)
	return (c1 >= -1e-10 and c2 >= -1e-10 and c3 >= -1e-10) or (c1 <= 1e-10 and c2 <= 1e-10 and c3 <= 1e-10)

static func _gjk_distance_fps(fp_a: Dictionary, fp_b: Dictionary) -> float:
	var d: Vector2 = Vector2(fp_b.position) - Vector2(fp_a.position)
	if d.length_squared() <= 1e-12:
		d = Vector2.RIGHT
	var a0 := _support(fp_a, d) - _support(fp_b, -d)
	if a0.length_squared() <= 1e-12:
		return 0.0
	var simplex: Array[Vector2] = [a0]
	d = -a0
	for _iter in range(GJK_MAX_ITERATIONS):
		var p := _support(fp_a, d) - _support(fp_b, -d)
		var current_closest := simplex[0]
		if simplex.size() == 2:
			current_closest = _closest_point_on_segment(simplex[0], simplex[1]).point
		if simplex.size() == 1 and p.is_equal_approx(simplex[0]):
			return current_closest.length()
		var d_len := d.length()
		if d_len <= 1e-12:
			return 0.0
		# Progress along search direction d / |d|
		if p.dot(d) - current_closest.dot(d) <= GJK_TOLERANCE * d_len:
			return current_closest.length()
		if simplex.size() == 1:
			var seg := _closest_point_on_segment(simplex[0], p)
			var pt: Vector2 = seg.point
			if pt.length_squared() <= 1e-12:
				return 0.0
			simplex.assign(seg.keep)
			d = -pt
		else:
			var s0 := simplex[0]
			var s1 := simplex[1]
			if _point_in_triangle_2d(Vector2.ZERO, s0, s1, p):
				return 0.0
			var seg0 := _closest_point_on_segment(s0, p)
			var seg1 := _closest_point_on_segment(s1, p)
			var pt0: Vector2 = seg0.point
			var pt1: Vector2 = seg1.point
			if pt0.length_squared() <= pt1.length_squared():
				simplex.assign(seg0.keep)
				d = -pt0
			else:
				simplex.assign(seg1.keep)
				d = -pt1
			if d.length_squared() <= 1e-12:
				return 0.0
	if simplex.size() == 1:
		return simplex[0].length()
	return _closest_point_on_segment(simplex[0], simplex[1]).point.length()

static func _gjk_intersects_fps(fp_a: Dictionary, fp_b: Dictionary) -> bool:
	return _gjk_distance_fps(fp_a, fp_b) <= 1e-7

static func _edge_distance_fps(fp_a: Dictionary, fp_b: Dictionary) -> float:
	if fp_a.shape == "circle" and fp_b.shape == "circle":
		return maxf(0.0, Vector2(fp_a.position).distance_to(Vector2(fp_b.position)) - float(fp_a.radius_inches) - float(fp_b.radius_inches))
	if fp_a.shape == "circle":
		return maxf(0.0, _point_distance_fp(fp_b, Vector2(fp_a.position)) - float(fp_a.radius_inches))
	if fp_b.shape == "circle":
		return maxf(0.0, _point_distance_fp(fp_a, Vector2(fp_b.position)) - float(fp_b.radius_inches))
	return _gjk_distance_fps(fp_a, fp_b)

static func _overlaps_fps(fp_a: Dictionary, fp_b: Dictionary, margin: float = EPSILON) -> bool:
	if fp_a.shape == "circle" and fp_b.shape == "circle":
		return Vector2(fp_a.position).distance_to(Vector2(fp_b.position)) < float(fp_a.radius_inches) + float(fp_b.radius_inches) - margin
	if Vector2(fp_a.position).distance_to(Vector2(fp_b.position)) >= float(fp_a.radius_inches) + float(fp_b.radius_inches) - margin:
		return false
	if fp_a.shape == "circle":
		return _point_signed_distance_fp(fp_b, Vector2(fp_a.position)) < float(fp_a.radius_inches) - margin
	if fp_b.shape == "circle":
		return _point_signed_distance_fp(fp_a, Vector2(fp_b.position)) < float(fp_b.radius_inches) - margin
	if margin <= 0.0:
		return _gjk_intersects_fps(fp_a, fp_b)
	var half_margin := margin * 0.5
	return _gjk_intersects_fps(_shrink_footprint(fp_a, half_margin), _shrink_footprint(fp_b, half_margin))

static func edge_distance(first: Dictionary, second: Dictionary) -> float:
	return _edge_distance_fps(footprint(first), footprint(second))

static func overlaps(first: Dictionary, second: Dictionary, margin: float = EPSILON) -> bool:
	return _overlaps_fps(footprint(first), footprint(second), margin)

static func distance_to_point(model: Dictionary, point: Vector2) -> float:
	return _point_distance_fp(footprint(model), point)

static func distance_to_rect(model: Dictionary, rect: Rect2) -> float:
	var fp := footprint(model)
	if fp.shape == "circle":
		var pos: Vector2 = fp.position
		return maxf(0.0, pos.distance_to(pos.clamp(rect.position, rect.end)) - float(fp.radius_inches))
	return _edge_distance_fps(fp, _rect_footprint(rect))

static func wholly_within_distance(model: Dictionary, anchor: Dictionary, limit: float, margin: float = EPSILON) -> bool:
	var fp_m := footprint(model)
	var fp_a := footprint(anchor)
	if fp_m.shape == "circle" and fp_a.shape == "circle":
		return Vector2(fp_m.position).distance_to(Vector2(fp_a.position)) + float(fp_m.radius_inches) - float(fp_a.radius_inches) <= limit + margin
	var pts: Array[Vector2] = []
	var pos: Vector2 = fp_m.position
	if fp_m.shape == "hull":
		var ux := Vector2.RIGHT.rotated(float(fp_m.facing)) * float(fp_m.half_length_inches)
		var uy := Vector2.DOWN.rotated(float(fp_m.facing)) * float(fp_m.half_width_inches)
		pts = [pos + ux + uy, pos + ux - uy, pos - ux + uy, pos - ux - uy]
	else:
		var ux := Vector2.RIGHT.rotated(float(fp_m.facing)) * float(fp_m.half_length_inches)
		var uy := Vector2.DOWN.rotated(float(fp_m.facing)) * float(fp_m.half_width_inches)
		for idx in range(16):
			var ang := idx * TAU / 16.0
			pts.append(pos + ux * cos(ang) + uy * sin(ang))
	for pt: Vector2 in pts:
		if _point_distance_fp(fp_a, pt) > limit + margin:
			return false
	return true

static func overlaps_rect(model: Dictionary, rect: Rect2, margin: float = EPSILON) -> bool:
	var fp := footprint(model)
	if fp.shape == "circle":
		var pos: Vector2 = fp.position
		return pos.distance_to(pos.clamp(rect.position, rect.end)) < float(fp.radius_inches) - margin
	return _overlaps_fps(fp, _rect_footprint(rect), margin)

static func within_rect(model: Dictionary, rect: Rect2, tolerance: float = EPSILON) -> bool:
	return distance_to_rect(model, rect) <= tolerance

static func _swept_hull_support(fp_start: Dictionary, fp_end: Dictionary, dir: Vector2) -> Vector2:
	var s0 := _support(fp_start, dir)
	var s1 := _support(fp_end, dir)
	return s1 if s1.dot(dir) > s0.dot(dir) else s0

static func _gjk_swept_intersects(fp_start: Dictionary, fp_end: Dictionary, fp_obs: Dictionary) -> bool:
	var mid_pos: Vector2 = (Vector2(fp_start.position) + Vector2(fp_end.position)) * 0.5
	var d: Vector2 = Vector2(fp_obs.position) - mid_pos
	if d.length_squared() <= 1e-12:
		d = Vector2.RIGHT
	var a0 := _swept_hull_support(fp_start, fp_end, d) - _support(fp_obs, -d)
	if a0.length_squared() <= 1e-12:
		return true
	var simplex: Array[Vector2] = [a0]
	d = -a0
	for _iter in range(GJK_MAX_ITERATIONS):
		var p := _swept_hull_support(fp_start, fp_end, d) - _support(fp_obs, -d)
		var current_closest := simplex[0]
		if simplex.size() == 2:
			current_closest = _closest_point_on_segment(simplex[0], simplex[1]).point
		if simplex.size() == 1 and p.is_equal_approx(simplex[0]):
			return current_closest.length_squared() <= 1e-12
		var d_len := d.length()
		if d_len <= 1e-12:
			return true
		if p.dot(d) - current_closest.dot(d) <= GJK_TOLERANCE * d_len:
			return current_closest.length_squared() <= 1e-12
		if simplex.size() == 1:
			var seg := _closest_point_on_segment(simplex[0], p)
			var pt: Vector2 = seg.point
			if pt.length_squared() <= 1e-12:
				return true
			simplex.assign(seg.keep)
			d = -pt
		else:
			var s0 := simplex[0]
			var s1 := simplex[1]
			if _point_in_triangle_2d(Vector2.ZERO, s0, s1, p):
				return true
			var seg0 := _closest_point_on_segment(s0, p)
			var seg1 := _closest_point_on_segment(s1, p)
			var pt0: Vector2 = seg0.point
			var pt1: Vector2 = seg1.point
			if pt0.length_squared() <= pt1.length_squared():
				simplex.assign(seg0.keep)
				d = -pt0
			else:
				simplex.assign(seg1.keep)
				d = -pt1
			if d.length_squared() <= 1e-12:
				return true
	return false

static func _swept_segment_hits_fp(fp_mover: Dictionary, destination: Vector2, dest_facing: float, fp_obs: Dictionary, margin: float) -> bool:
	var start_pos: Vector2 = fp_mover.position
	var start_facing := float(fp_mover.facing)
	var target_facing := start_facing if is_nan(dest_facing) else wrapf(dest_facing, -PI, PI)
	if fp_mover.shape == "circle" and fp_obs.shape == "circle":
		var closest := Geometry2D.get_closest_point_to_segment(Vector2(fp_obs.position), start_pos, destination)
		return closest.distance_to(Vector2(fp_obs.position)) < float(fp_mover.radius_inches) + float(fp_obs.radius_inches) - margin
	var shrunk_obs := _shrink_footprint(fp_obs, margin * 0.5)
	var shrunk_start := _shrink_footprint(fp_mover, margin * 0.5)
	var shrunk_dest := shrunk_start.duplicate()
	shrunk_dest.position = destination
	shrunk_dest.facing = target_facing
	if _gjk_intersects_fps(shrunk_dest, shrunk_obs):
		return true
	if absf(angle_difference(start_facing, target_facing)) <= EPSILON:
		var dest_same_rot := shrunk_start.duplicate()
		dest_same_rot.position = destination
		return _gjk_swept_intersects(shrunk_start, dest_same_rot, shrunk_obs)
	# A single pivot can occur either at the start (pivot then translate with target_facing)
	# or at the end (translate with start_facing then pivot at destination).
	var end_start_rot := shrunk_start.duplicate()
	end_start_rot.position = destination
	var clear_end_pivot := not _gjk_swept_intersects(shrunk_start, end_start_rot, shrunk_obs)
	if clear_end_pivot:
		return false
	var start_dest_rot := shrunk_start.duplicate()
	start_dest_rot.facing = target_facing
	var clear_start_pivot := not _gjk_intersects_fps(start_dest_rot, shrunk_obs) and not _gjk_swept_intersects(start_dest_rot, shrunk_dest, shrunk_obs)
	return not clear_start_pivot

static func swept_overlaps_model(mover: Dictionary, destination: Vector2, dest_facing: float, other: Dictionary, margin: float = EPSILON) -> bool:
	return _swept_segment_hits_fp(footprint(mover), destination, dest_facing, footprint(other), margin)

static func swept_overlaps_rect(mover: Dictionary, destination: Vector2, dest_facing: float, rect: Rect2, margin: float = EPSILON) -> bool:
	var fp_mover := footprint(mover)
	if fp_mover.shape == "circle":
		var expanded := rect.grow(maxf(0.0, float(fp_mover.radius_inches) - margin))
		if expanded.has_point(fp_mover.position) or expanded.has_point(destination):
			return true
		var corners: Array[Vector2] = [expanded.position, Vector2(expanded.end.x, expanded.position.y), expanded.end, Vector2(expanded.position.x, expanded.end.y)]
		for idx in range(4):
			if Geometry2D.segment_intersects_segment(fp_mover.position, destination, corners[idx], corners[(idx + 1) % 4]) != null:
				return true
		return false
	return _swept_segment_hits_fp(fp_mover, destination, dest_facing, _rect_footprint(rect), margin)

static func visibility_sample_points(model: Dictionary, side: Vector2 = Vector2.UP) -> Array[Vector2]:
	var fp := footprint(model)
	var pos: Vector2 = fp.position
	if fp.shape == "circle":
		var r := float(fp.radius_inches)
		return [pos, pos - side * r, pos + side * r]
	var theta := float(fp.facing)
	var a := float(fp.half_length_inches)
	var b := float(fp.half_width_inches)
	var ux := Vector2.RIGHT.rotated(theta)
	var uy := Vector2.DOWN.rotated(theta)
	if fp.shape == "hull":
		return [
			pos,
			pos + ux * a + uy * b,
			pos + ux * a - uy * b,
			pos - ux * a + uy * b,
			pos - ux * a - uy * b,
			pos + ux * a,
			pos - ux * a,
			pos + uy * b,
			pos - uy * b,
		]
	var pts: Array[Vector2] = [pos]
	for idx in range(8):
		var angle := idx * TAU / 8.0
		pts.append(pos + ux * (a * cos(angle)) + uy * (b * sin(angle)))
	return pts

static func hull_hits_rect(observer: Vector2, target: Dictionary, rect: Rect2) -> bool:
	var fp := footprint(target)
	if fp.shape == "circle":
		var radius := float(fp.radius_inches)
		var pos: Vector2 = fp.position
		if pos.distance_to(pos.clamp(rect.position, rect.end)) <= radius:
			return true
		var delta: Vector2 = observer - pos
		var square := delta.length_squared()
		if square <= radius * radius:
			return false
		var foot: Vector2 = pos + delta * radius * radius / square
		var offset: Vector2 = delta.orthogonal() * radius * sqrt(square - radius * radius) / square
		var triangle: Array[Vector2] = [observer, foot + offset, foot - offset]
		for corner in [rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)]:
			if Geometry2D.is_point_in_polygon(corner, PackedVector2Array(triangle)):
				return true
		for index in range(3):
			if _segment_hits_rect(triangle[index], triangle[(index + 1) % 3], rect):
				return true
		return false
	if overlaps_rect(target, rect, 0.0):
		return true
	var pts := visibility_sample_points(target)
	if _point_distance_fp(fp, observer) <= EPSILON:
		return false
	# Find extreme left/right angular tangents from observer to target's silhouette points.
	var best_left := pts[0]
	var best_right := pts[0]
	var max_left := -INF
	var max_right := -INF
	var base_dir := (Vector2(fp.position) - observer).normalized()
	for p: Vector2 in pts:
		var ang := base_dir.angle_to((p - observer).normalized())
		if ang > max_left:
			max_left = ang
			best_left = p
		if -ang > max_right:
			max_right = -ang
			best_right = p
	var tri := PackedVector2Array([observer, best_left, best_right])
	for corner in [rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)]:
		if Geometry2D.is_point_in_polygon(corner, tri):
			return true
	for index in range(3):
		if _segment_hits_rect(tri[index], tri[(index + 1) % 3], rect):
			return true
	return false

static func _segment_hits_rect(first: Vector2, last: Vector2, rect: Rect2) -> bool:
	if rect.has_point(first) or rect.has_point(last):
		return true
	var corners: Array[Vector2] = [rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)]
	for index in range(4):
		if Geometry2D.segment_intersects_segment(first, last, corners[index], corners[(index + 1) % 4]) != null:
			return true
	return false
