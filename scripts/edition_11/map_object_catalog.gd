extends RefCounted
## Data-driven reusable map-object library and orthogonal 90-degree placement compiler.
## Strictly separates authoritative gameplay terrain geometry from cosmetic visual_props.

const CATALOG_PATH := "res://data/battlefields/map_object_catalog.json"
const FORMAT_ID := "opentabletop-map-object-catalog-v1"
const VALID_CATEGORIES := ["dense", "light", "exposed"]
const VALID_PALETTE_GROUPS := ["ruins", "barricades", "wreckage", "objectives"]
const VALID_ROTATIONS := [0, 90, 180, 270]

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

static func normalize_rotation(rotation_deg: int) -> int:
	var normalized := ((rotation_deg % 360) + 360) % 360
	return normalized

static func is_valid_rotation(rotation_deg: int) -> bool:
	return rotation_deg in VALID_ROTATIONS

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

static func rotate_local_rect(local_rect: Rect2, rotation_deg: int) -> Rect2:
	var x := local_rect.position.x
	var z := local_rect.position.y
	var w := local_rect.size.x
	var d := local_rect.size.y
	match normalize_rotation(rotation_deg):
		90:
			return Rect2(-(z + d), x, d, w)
		180:
			return Rect2(-(x + w), -(z + d), w, d)
		270:
			return Rect2(z, -(x + w), d, w)
		_:
			return local_rect

static func transform_rect(local_rect: Rect2, world_pos: Vector2, rotation_deg: int) -> Rect2:
	var rotated := rotate_local_rect(local_rect, rotation_deg)
	return Rect2(rotated.position + world_pos, rotated.size)

static func compile_placement(placement: Dictionary) -> Dictionary:
	_ensure_loaded()
	var catalog_id := str(placement.get("catalog_id", "")).strip_edges()
	if catalog_id.is_empty() or not _by_id.has(catalog_id):
		return {"error": "Unknown map object '%s'." % catalog_id}
	var raw_rot: Variant = placement.get("rotation_deg", 0)
	if typeof(raw_rot) not in [TYPE_INT, TYPE_FLOAT]:
		return {"error": "Object rotation must be 0, 90, 180, or 270 degrees."}
	var rotation_deg := int(raw_rot)
	if float(raw_rot) != float(rotation_deg) or rotation_deg not in VALID_ROTATIONS:
		return {"error": "Object rotation must be 0, 90, 180, or 270 degrees."}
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
	if local_bounds == null:
		return {"error": "Catalog object '%s' has invalid gameplay bounds." % catalog_id}
	var world_bounds := transform_rect(local_bounds, world_pos, rotation_deg)
	var label := str(placement.get("label", "")).strip_edges()
	if label.is_empty():
		label = str(spec.get("name", catalog_id))
	var uid := str(placement.get("uid", "")).strip_edges()

	var features: Array[Dictionary] = []
	for raw_feature: Variant in gameplay.get("features", []):
		if not raw_feature is Dictionary:
			continue
		var feature_rect: Variant = rect_from_array(raw_feature.get("bounds", null))
		if feature_rect == null:
			continue
		features.append({
			"bounds": transform_rect(feature_rect, world_pos, rotation_deg),
			"height": float(raw_feature.get("height", 1.0)),
			"blocks_end": bool(raw_feature.get("blocks_end", true)),
		})

	var surfaces: Array[Dictionary] = []
	for raw_surface: Variant in gameplay.get("surfaces", []):
		if not raw_surface is Dictionary:
			continue
		var surface_rect: Variant = rect_from_array(raw_surface.get("bounds", null))
		if surface_rect == null:
			continue
		var id_suffix := str(raw_surface.get("id_suffix", "surface"))
		var name_suffix := str(raw_surface.get("name_suffix", "surface"))
		var surface_id := "%s-%s" % [uid if not uid.is_empty() else catalog_id, id_suffix]
		var req_keywords: Array[String] = []
		for kw: Variant in raw_surface.get("requires_keywords", []):
			req_keywords.append(str(kw).to_lower())
		var access_indices: Array[int] = []
		for idx: Variant in raw_surface.get("access_features", []):
			access_indices.append(int(idx))
		surfaces.append({
			"id": surface_id,
			"name": "%s · %s" % [label, name_suffix],
			"bounds": transform_rect(surface_rect, world_pos, rotation_deg),
			"elevation": float(raw_surface.get("elevation", 3.0)),
			"access_features": access_indices,
			"requires_keywords": req_keywords,
		})

	var area := {
		"name": label,
		"category": str(gameplay.get("category", "light")),
		"bounds": world_bounds,
		"features": features,
		"catalog_id": catalog_id,
		"uid": uid,
	}
	if not surfaces.is_empty():
		area["surfaces"] = surfaces

	var visual_style := str(placement.get("visual_style", "imperial_stone")).strip_edges()
	if visual_style.is_empty():
		visual_style = "imperial_stone"
	var visual_props: Array[Dictionary] = []
	for raw_prop: Variant in spec.get("visual_props", []):
		if not raw_prop is Dictionary:
			continue
		var prop_rect: Variant = rect_from_array(raw_prop.get("bounds", null))
		if prop_rect == null:
			continue
		visual_props.append({
			"affects_rules": false,
			"uid": uid,
			"kind": str(raw_prop.get("kind", "trim")),
			"bounds": transform_rect(prop_rect, world_pos, rotation_deg),
			"y_base": float(raw_prop.get("y_base", 0.0)),
			"height": float(raw_prop.get("height", 0.2)),
			"color_role": str(raw_prop.get("color_role", "stone_trim")),
			"visual_style": visual_style,
		})

	return {
		"error": "",
		"area": area,
		"visual_props": visual_props,
		"palette_group": str(spec.get("palette_group", "ruins")),
	}
