extends RefCounted
## Data-driven reusable map-object library and arbitrary-angle convex-polygon placement compiler.
## Strictly separates authoritative gameplay terrain geometry from cosmetic visual_props.

const BaseGeometry = preload("res://scripts/edition_11/base_geometry.gd")
const CATALOG_PATH := "res://data/battlefields/map_object_catalog.json"
const FORMAT_ID := "opentabletop-map-object-catalog-v1"
const VALID_CATEGORIES := ["dense", "light", "exposed"]
const VALID_PALETTE_GROUPS := ["ruins", "barricades", "wreckage", "objectives", "armageddon"]
const ROTATION_PRECISION := 0.5

static var _cache: Array[Dictionary] = []
static var _by_id: Dictionary = {}
static var _loaded := false

static func reload() -> void:
	_loaded = false
	_cache.clear()
	_by_id.clear()
	_ensure_loaded()

static func _ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	var file := FileAccess.open(CATALOG_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not parsed is Dictionary:
		return
	if str(parsed.get("format", "")) != FORMAT_ID:
		return
	var items: Variant = parsed.get("objects", [])
	if not items is Array:
		return
	for raw: Variant in items:
		if not raw is Dictionary:
			continue
		var entry: Dictionary = raw.duplicate(true)
		var id := str(entry.get("id", "")).strip_edges()
		if id.is_empty() or _by_id.has(id):
			continue
		_cache.append(entry)
		_by_id[id] = entry

static func all_entries() -> Array[Dictionary]:
	_ensure_loaded()
	var out: Array[Dictionary] = []
	for item: Dictionary in _cache:
		out.append(item.duplicate(true))
	return out

static func entries_by_group(group: String) -> Array[Dictionary]:
	_ensure_loaded()
	var out: Array[Dictionary] = []
	var target := group.strip_edges().to_lower()
	for item: Dictionary in _cache:
		if target.is_empty() or str(item.get("palette_group", "")).to_lower() == target:
			out.append(item.duplicate(true))
	return out

static func has_entry(id: String) -> bool:
	_ensure_loaded()
	return _by_id.has(id)

static func entry(id: String) -> Dictionary:
	_ensure_loaded()
	if not _by_id.has(id):
		return {}
	return _by_id[id].duplicate(true)

## Any finite angle is accepted; normalized into [0, 360) at 0.5-degree
## precision so canonical rules hashes stay deterministic and compact.
static func normalize_rotation(rotation_deg: float) -> float:
	if not is_finite(rotation_deg):
		return 0.0
	var normalized := snappedf(fposmod(rotation_deg, 360.0), ROTATION_PRECISION)
	if normalized >= 360.0 or normalized <= -0.0:
		normalized = 0.0
	return normalized

static func is_valid_rotation(rotation_deg: float) -> bool:
	return is_finite(rotation_deg)

static func rect_from_array(raw: Variant) -> Variant:
	if not raw is Array or raw.size() != 4:
		return null
	for v: Variant in raw:
		if typeof(v) not in [TYPE_INT, TYPE_FLOAT] or not is_finite(float(v)):
			return null
	var w := float(raw[2])
	var d := float(raw[3])
	if w <= 0.0 or d <= 0.0:
		return null
	return Rect2(float(raw[0]), float(raw[1]), w, d)

static func rotate_local_rect(local_rect: Rect2, rotation_deg: float) -> Rect2:
	var x := local_rect.position.x
	var z := local_rect.position.y
	var w := local_rect.size.x
	var d := local_rect.size.y
	match int(roundf(normalize_rotation(rotation_deg))):
		90:
			return Rect2(-(z + d), x, d, w)
		180:
			return Rect2(-(x + w), -(z + d), w, d)
		270:
			return Rect2(z, -(x + w), d, w)
		_:
			return local_rect

static func transform_rect(local_rect: Rect2, world_pos: Vector2, rotation_deg: float) -> Rect2:
	var rotated := rotate_local_rect(local_rect, rotation_deg)
	return Rect2(rotated.position + world_pos, rotated.size)

static func _parse_local_polygon(raw_polygon: Variant) -> PackedVector2Array:
	var points := PackedVector2Array()
	if not raw_polygon is Array or (raw_polygon as Array).size() < 3:
		return points
	for raw_point: Variant in raw_polygon:
		if not raw_point is Array or (raw_point as Array).size() != 2:
			return PackedVector2Array()
		var px: Variant = (raw_point as Array)[0]
		var pz: Variant = (raw_point as Array)[1]
		if typeof(px) not in [TYPE_INT, TYPE_FLOAT] or typeof(pz) not in [TYPE_INT, TYPE_FLOAT]:
			return PackedVector2Array()
		if not is_finite(float(px)) or not is_finite(float(pz)):
			return PackedVector2Array()
		points.append(Vector2(float(px), float(pz)))
	return points

static func _local_polygon_from_spec(raw: Dictionary, rect: Variant) -> PackedVector2Array:
	if raw.has("polygon"):
		var declared := _parse_local_polygon(raw.get("polygon", null))
		if declared.size() >= 3:
			return declared
	if rect != null:
		return BaseGeometry.polygon_from_rect(rect as Rect2)
	return PackedVector2Array()

static func transform_polygon(local_polygon: PackedVector2Array, world_pos: Vector2, rotation_deg: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	var theta := deg_to_rad(rotation_deg)
	for point: Vector2 in local_polygon:
		out.append(world_pos + point.rotated(theta))
	return out

static func _local_size(raw: Dictionary, rect: Variant, polygon: PackedVector2Array) -> Vector2:
	if rect != null:
		return (rect as Rect2).size
	if raw.has("size"):
		var raw_size: Variant = raw.get("size")
		if raw_size is Array and (raw_size as Array).size() == 2:
			return Vector2(float((raw_size as Array)[0]), float((raw_size as Array)[1]))
	if polygon.size() >= 3:
		return BaseGeometry.polygon_aabb(polygon).size
	return Vector2.ZERO

static func compile_placement(placement: Dictionary) -> Dictionary:
	_ensure_loaded()
	var catalog_id := str(placement.get("catalog_id", "")).strip_edges()
	if catalog_id.is_empty() or not _by_id.has(catalog_id):
		return {"error": "Unknown map object '%s'." % catalog_id}
	var raw_rot: Variant = placement.get("rotation_deg", 0)
	if typeof(raw_rot) not in [TYPE_INT, TYPE_FLOAT]:
		return {"error": "Object rotation must be a finite angle in degrees."}
	if not is_finite(float(raw_rot)):
		return {"error": "Object rotation must be a finite angle in degrees."}
	var rotation_deg := normalize_rotation(float(raw_rot))
	var raw_pos: Variant = placement.get("position", null)
	var world_pos := Vector2.ZERO
	if raw_pos is Vector2:
		world_pos = raw_pos
	elif raw_pos is Array and raw_pos.size() == 2 and typeof(raw_pos[0]) in [TYPE_INT, TYPE_FLOAT] and typeof(raw_pos[1]) in [TYPE_INT, TYPE_FLOAT]:
		world_pos = Vector2(float(raw_pos[0]), float(raw_pos[1]))
	else:
		return {"error": "Object position must be a finite [x, z] coordinate pair."}
	if not world_pos.is_finite():
		return {"error": "Object position must be finite."}

	var spec: Dictionary = _by_id[catalog_id]
	var gameplay: Dictionary = spec.get("gameplay", {})
	var local_bounds: Variant = rect_from_array(gameplay.get("bounds", null))
	var local_polygon := _local_polygon_from_spec(gameplay, local_bounds)
	if local_polygon.size() < 3:
		return {"error": "Catalog object '%s' has invalid gameplay bounds." % catalog_id}
	var world_polygon := transform_polygon(local_polygon, world_pos, rotation_deg)
	var world_bounds := BaseGeometry.polygon_aabb(world_polygon)
	var area_local_size := _local_size(gameplay, local_bounds, local_polygon)
	var label := str(placement.get("label", "")).strip_edges()
	if label.is_empty():
		label = str(spec.get("name", catalog_id))
	var uid := str(placement.get("uid", "")).strip_edges()
	var area_category := str(gameplay.get("category", "light")).strip_edges().to_lower()
	if area_category not in VALID_CATEGORIES:
		area_category = "light"

	var features: Array[Dictionary] = []
	for raw_feature: Variant in gameplay.get("features", []):
		if not raw_feature is Dictionary:
			continue
		var feature_dict: Dictionary = raw_feature
		var feature_rect: Variant = rect_from_array(feature_dict.get("bounds", null))
		var feature_local_polygon := _local_polygon_from_spec(feature_dict, feature_rect)
		if feature_local_polygon.size() < 3:
			continue
		var feature_polygon := transform_polygon(feature_local_polygon, world_pos, rotation_deg)
		var feature_category := str(feature_dict.get("category", area_category)).strip_edges().to_lower()
		if feature_category not in VALID_CATEGORIES:
			feature_category = area_category
		features.append({
			"bounds": BaseGeometry.polygon_aabb(feature_polygon),
			"polygon": feature_polygon,
			"height": float(feature_dict.get("height", 1.0)),
			"blocks_end": bool(feature_dict.get("blocks_end", true)),
			"category": feature_category,
			"rotation_deg": rotation_deg,
			"local_size": _local_size(feature_dict, feature_rect, feature_local_polygon),
		})

	var surface_elevation_overrides: Variant = placement.get("surface_elevations", [])
	if surface_elevation_overrides != null and not surface_elevation_overrides is Array:
		return {"error": "Object surface_elevations must be a list of heights."}
	var surfaces: Array[Dictionary] = []
	var surface_index := 0
	for raw_surface: Variant in gameplay.get("surfaces", []):
		if not raw_surface is Dictionary:
			continue
		var surface_dict: Dictionary = raw_surface
		var surface_rect: Variant = rect_from_array(surface_dict.get("bounds", null))
		var surface_local_polygon := _local_polygon_from_spec(surface_dict, surface_rect)
		if surface_local_polygon.size() < 3:
			continue
		var surface_polygon := transform_polygon(surface_local_polygon, world_pos, rotation_deg)
		var id_suffix := str(surface_dict.get("id_suffix", "surface"))
		var name_suffix := str(surface_dict.get("name_suffix", "surface"))
		var surface_id := "%s-%s" % [uid if not uid.is_empty() else catalog_id, id_suffix]
		var req_keywords: Array[String] = []
		for kw: Variant in surface_dict.get("requires_keywords", []):
			req_keywords.append(str(kw).to_lower())
		var access_indices: Array[int] = []
		for idx: Variant in surface_dict.get("access_features", []):
			access_indices.append(int(idx))
		var elevation := float(surface_dict.get("elevation", 3.0))
		if surface_elevation_overrides is Array and surface_index < (surface_elevation_overrides as Array).size():
			var override_value: Variant = (surface_elevation_overrides as Array)[surface_index]
			if typeof(override_value) not in [TYPE_INT, TYPE_FLOAT] or not is_finite(float(override_value)) or float(override_value) < 1.0 or float(override_value) > 12.0:
				return {"error": "Object surface elevation must be between 1 and 12 inches."}
			elevation = snappedf(float(override_value), 0.001)
		surfaces.append({
			"id": surface_id,
			"name": "%s · %s" % [label, name_suffix],
			"bounds": BaseGeometry.polygon_aabb(surface_polygon),
			"polygon": surface_polygon,
			"elevation": elevation,
			"access_features": access_indices,
			"requires_keywords": req_keywords,
			"rotation_deg": rotation_deg,
			"local_size": _local_size(surface_dict, surface_rect, surface_local_polygon),
		})
		surface_index += 1
	if surface_elevation_overrides is Array and (surface_elevation_overrides as Array).size() > surfaces.size():
		return {"error": "Object surface_elevations has more entries than the catalog object's surfaces."}

	var area := {
		"name": label,
		"category": area_category,
		"bounds": world_bounds,
		"polygon": world_polygon,
		"position": world_pos,
		"rotation_deg": rotation_deg,
		"local_size": area_local_size,
		"features": features,
		"catalog_id": catalog_id,
		"uid": uid,
	}
	var area_group_id := str(placement.get("area_group_id", gameplay.get("area_group_id", ""))).strip_edges()
	if not area_group_id.is_empty():
		area["area_group_id"] = area_group_id
	if not surfaces.is_empty():
		area["surfaces"] = surfaces

	var visual_style := str(placement.get("visual_style", "imperial_stone")).strip_edges()
	if visual_style.is_empty():
		visual_style = "imperial_stone"
	var visual_props: Array[Dictionary] = []
	for raw_prop: Variant in spec.get("visual_props", []):
		if not raw_prop is Dictionary:
			continue
		var prop_dict: Dictionary = raw_prop
		var prop_rect: Variant = rect_from_array(prop_dict.get("bounds", null))
		var prop_local_polygon := _local_polygon_from_spec(prop_dict, prop_rect)
		if prop_local_polygon.size() < 3:
			continue
		var prop_polygon := transform_polygon(prop_local_polygon, world_pos, rotation_deg)
		visual_props.append({
			"affects_rules": false,
			"uid": uid,
			"kind": str(prop_dict.get("kind", "trim")),
			"bounds": BaseGeometry.polygon_aabb(prop_polygon),
			"polygon": prop_polygon,
			"rotation_deg": rotation_deg,
			"local_size": _local_size(prop_dict, prop_rect, prop_local_polygon),
			"y_base": float(prop_dict.get("y_base", 0.0)),
			"height": float(prop_dict.get("height", 0.2)),
			"color_role": str(prop_dict.get("color_role", "stone_trim")),
			"visual_style": visual_style,
		})

	return {
		"error": "",
		"area": area,
		"visual_props": visual_props,
		"visual_style": visual_style,
		"palette_group": str(spec.get("palette_group", "ruins")),
	}
