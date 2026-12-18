extends RefCounted
## Terrain movement proxies and bounded cylindrical visibility proxies.
const BaseGeometry = preload("res://scripts/edition_11/base_geometry.gd")
const BattlefieldMap = preload("res://scripts/edition_11/battlefield_map.gd")
const Board = preload("res://scripts/rules.gd")
const Smoke = preload("res://scripts/edition_11/smokescreen.gd")
const Detection = preload("res://scripts/edition_11/detection_rules.gd")
const Fortifications = preload("res://scripts/edition_11/fortification_rules.gd")
const EPSILON := 0.001
const SIGHT_RADIUS := 0.5 / 25.4 # Half of the required 1mm sightline width.
const DEFAULT_LAYOUT := "terrain-11e-v1"
const MULTI_STOREY_PRACTICE_LAYOUT := "terrain-11e-multi-storey-practice-v1"
const TAKE_AND_HOLD_LAYOUTS := {
	"ca-2026-27-take-and-hold-mirror-a-v1": {"label": "Layout A", "image": "43_Take_and_Hold_vs_Take_and_Hold_Layout_A.png"},
	"ca-2026-27-take-and-hold-mirror-b-v1": {"label": "Layout B", "image": "44_Take_and_Hold_vs_Take_and_Hold_Layout_B.png"},
	"ca-2026-27-take-and-hold-mirror-c-v1": {"label": "Layout C", "image": "45_Take_and_Hold_vs_Take_and_Hold_Layout_C.png"}
}
const DAWN_OF_WAR_LAYOUTS := {
	"ca-2026-27-dawn-of-war-a-v1": {"label": "Dawn of War Layout A", "image": "", "deployment_map_id": "dawn-of-war"}
}
const EVENT_COMPANION_MAP_LAYOUTS := {
	"ca-2026-27-search-and-destroy-a-v1": {"label": "Search and Destroy Layout A", "image": "", "deployment_map_id": "search-and-destroy"},
	"ca-2026-27-crucible-of-battle-a-v1": {"label": "Crucible of Battle Layout A", "image": "", "deployment_map_id": "crucible-of-battle"},
	"ca-2026-27-sweeping-engagement-a-v1": {"label": "Sweeping Engagement Layout A", "image": "", "deployment_map_id": "sweeping-engagement"},
	"ca-2026-27-tipping-point-a-v1": {"label": "Tipping Point Layout A", "image": "", "deployment_map_id": "tipping-point"},
}

static func event_layout_options() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for id: String in TAKE_AND_HOLD_LAYOUTS:
		var item: Dictionary = TAKE_AND_HOLD_LAYOUTS[id].duplicate(true)
		item.id = id
		item.deployment_map_id = "hammer-and-anvil"
		result.append(item)
	return result

static func all_event_layout_options() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for board_id: String in BattlefieldMap.official_board_ids():
		var board := BattlefieldMap.official_board(board_id)
		if board.is_empty():
			continue
		result.append({
			"id": board_id,
			"label": str(board.get("name", board_id)),
			"deployment_map_id": str(board.get("deployment_map_id", "hammer-and-anvil")),
			"official": true,
			"image": str(board.get("diagram", "")),
		})
	for id: String in TAKE_AND_HOLD_LAYOUTS:
		var item: Dictionary = TAKE_AND_HOLD_LAYOUTS[id].duplicate(true)
		item.id = id
		item.deployment_map_id = "hammer-and-anvil"
		item.label = "[Legacy Proxy] " + str(item.get("label", id))
		item.legacy_proxy = true
		result.append(item)
	for id: String in DAWN_OF_WAR_LAYOUTS:
		var item: Dictionary = DAWN_OF_WAR_LAYOUTS[id].duplicate(true)
		item.id = id
		item.label = "[Legacy Proxy] " + str(item.get("label", id))
		item.legacy_proxy = true
		result.append(item)
	for id: String in EVENT_COMPANION_MAP_LAYOUTS:
		var item: Dictionary = EVENT_COMPANION_MAP_LAYOUTS[id].duplicate(true)
		item.id = id
		item.label = "[Legacy Proxy] " + str(item.get("label", id))
		item.legacy_proxy = true
		result.append(item)
	return result

static func is_event_layout(id: String) -> bool:
	return BattlefieldMap.is_official_board_id(id) or TAKE_AND_HOLD_LAYOUTS.has(id) or DAWN_OF_WAR_LAYOUTS.has(id) or EVENT_COMPANION_MAP_LAYOUTS.has(id)

static func is_official_board_layout(id: String) -> bool:
	return BattlefieldMap.is_official_board_id(id)

static func is_custom_layout_id(id: String) -> bool:
	return BattlefieldMap.is_custom_layout_id(id)

static func custom_layout(map_data: Dictionary) -> Dictionary:
	return BattlefieldMap.compile_terrain(map_data)

static func deployment_map_for_layout(id: String, custom_battlefield: Dictionary = {}) -> String:
	if is_custom_layout_id(id) and not custom_battlefield.is_empty():
		var dep := str(custom_battlefield.get("deployment_map_id", "hammer-and-anvil"))
		if dep in BattlefieldMap.ca_deployment_map_ids():
			return dep
		return "hammer-and-anvil"
	if BattlefieldMap.is_official_board_id(id):
		return str(BattlefieldMap.official_board(id).get("deployment_map_id", "hammer-and-anvil"))
	if DAWN_OF_WAR_LAYOUTS.has(id):
		return str(DAWN_OF_WAR_LAYOUTS[id].get("deployment_map_id", "dawn-of-war"))
	if EVENT_COMPANION_MAP_LAYOUTS.has(id):
		return str(EVENT_COMPANION_MAP_LAYOUTS[id].get("deployment_map_id", "hammer-and-anvil"))
	return "hammer-and-anvil"

static func event_layout_image_path(id: String) -> String:
	var image_name := ""
	if TAKE_AND_HOLD_LAYOUTS.has(id):
		image_name = str(TAKE_AND_HOLD_LAYOUTS[id].image)
	elif BattlefieldMap.is_official_board_id(id):
		image_name = str(BattlefieldMap.official_board(id).get("diagram", ""))
	if image_name.is_empty(): return ""
	return ".tools/wahapedia-cache/11e-event-layouts/" + image_name

static func _official_board_layout(id: String) -> Dictionary:
	var board := BattlefieldMap.official_board(id)
	if board.is_empty():
		return {"error": "Unknown official terrain layout: " + id}
	var map_data := BattlefieldMap.official_board_map(id)
	var compiled := BattlefieldMap.compile_terrain(map_data)
	if compiled.has("error"):
		return {"error": str(compiled.error)}
	return {
		"id": id,
		"source": "wahapedia-11e-event-companion-official-v2",
		"rules_hash": str(compiled.get("rules_hash", "")),
		"deployment_map_id": str(board.get("deployment_map_id", "hammer-and-anvil")),
		"board_size": compiled.board_size,
		"board_theme": str(compiled.get("board_theme", "ferrocrete_ruins")),
		"areas": compiled.areas,
		"area_styles": compiled.get("area_styles", {}),
		"visual_props": compiled.visual_props,
		"battlefield_map": compiled.battlefield_map,
	}

static func layout(id: String = DEFAULT_LAYOUT) -> Dictionary:
	if BattlefieldMap.is_official_board_id(id): return _official_board_layout(id)
	if is_event_layout(id): return _event_companion_layout(id)
	if id == MULTI_STOREY_PRACTICE_LAYOUT: return _multi_storey_practice_layout()
	if id == "legacy-solid-v1":
		var areas: Array[Dictionary] = []
		for index in range(Board.TERRAIN.size()):
			var bounds: Rect2 = Board.TERRAIN[index]
			areas.append({"name": "Legacy obstacle", "category": "legacy", "bounds": bounds, "features": [{"bounds": bounds, "height": 1.5, "blocks_end": true}]})
		return {"id": id, "areas": areas}
	if id != DEFAULT_LAYOUT: return {"error": "Unknown terrain layout: " + id}
	return {"id": id, "areas": [
		{"name": "Central ruin", "category": "dense", "bounds": Rect2(-3, -2, 6, 4), "features": [
			{"bounds": Rect2(-3, -2, 6, 0.25), "height": 4.0, "blocks_end": true},
			{"bounds": Rect2(-3, -2, 0.25, 4), "height": 4.0, "blocks_end": true}], "surfaces": [{
			"id": "central-ruin-first-floor", "name": "Central ruin · first floor", "bounds": Rect2(-2.75, -1.75, 5.5, 3.5), "elevation": 3.0,
			"access_features": [0, 1], "requires_keywords": ["infantry", "beasts", "swarm", "fly"]}]},
		{"name": "Rubble", "category": "exposed", "bounds": Rect2(-11, 3, 4, 2), "features": [
			{"bounds": Rect2(-10, 3.8, 2, 0.25), "height": 0.2, "blocks_end": false}]},
		{"name": "Barricade", "category": "light", "bounds": Rect2(7, -5, 4, 2), "features": [
			{"bounds": Rect2(7, -4.1, 4, 0.2), "height": 1.0, "blocks_end": true}]}
	]}

static func _multi_storey_practice_layout() -> Dictionary:
	var profile: Dictionary = layout(DEFAULT_LAYOUT)
	if profile.has("error"): return profile
	var areas: Array = profile.get("areas", []).duplicate(true)
	if areas.is_empty(): return {"error": "The multi-storey practice layout requires the central ruin."}
	var central_ruin: Dictionary = areas[0]
	var features: Array = central_ruin.get("features", []).duplicate(true)
	for index in range(features.size()):
		if features[index] is Dictionary: features[index]["height"] = 6.0
	central_ruin["features"] = features
	var surfaces: Array = central_ruin.get("surfaces", []).duplicate(true)
	surfaces.append({
		"id": "central-ruin-second-floor",
		"name": "Central ruin · second floor",
		"bounds": Rect2(-2.25, -1.25, 4.5, 2.5),
		"elevation": 6.0,
		"access_features": [0, 1],
		"requires_keywords": ["infantry", "beasts", "swarm", "fly"]
	})
	central_ruin["surfaces"] = surfaces
	areas[0] = central_ruin
	profile["areas"] = areas
	profile["id"] = MULTI_STOREY_PRACTICE_LAYOUT
	return profile

static func _event_companion_layout(id: String) -> Dictionary:
	var areas: Array[Dictionary] = []
	match id:
		"ca-2026-27-take-and-hold-mirror-a-v1":
			areas = [
				_proxy_area("Northwest ruin", "dense", Rect2(-29, 16, 7, 5), [Rect2(-29, 16, 5, 0.35), Rect2(-29, 16, 0.35, 4)]),
				_proxy_area("Southwest ruin", "dense", Rect2(-29, -21, 7, 5), [Rect2(-29, -16.35, 5, 0.35), Rect2(-22.35, -20, 0.35, 4)]),
				_proxy_area("Northeast ruin", "dense", Rect2(22, 16, 7, 5), [Rect2(24, 16, 5, 0.35), Rect2(28.65, 16, 0.35, 4)]),
				_proxy_area("Southeast ruin", "dense", Rect2(22, -21, 7, 5), [Rect2(24, -16.35, 5, 0.35), Rect2(22, -20, 0.35, 4)]),
				_proxy_area("Northwest barricade", "light", Rect2(-29, -4, 6, 2), [Rect2(-29, -3.1, 6, 0.2)]),
				_proxy_area("Southeast barricade", "light", Rect2(23, 2, 6, 2), [Rect2(23, 2.9, 6, 0.2)])]
		"ca-2026-27-take-and-hold-mirror-b-v1":
			areas = [
				_proxy_area("Northwest ruin", "dense", Rect2(-29, 16, 7, 5), [Rect2(-24.35, 16, 0.35, 4), Rect2(-29, 20.65, 5, 0.35)]),
				_proxy_area("Southwest ruin", "dense", Rect2(-29, -21, 7, 5), [Rect2(-29, -20.65, 5, 0.35), Rect2(-22.35, -20, 0.35, 4)]),
				_proxy_area("Northeast ruin", "dense", Rect2(22, 16, 7, 5), [Rect2(22, 16, 5, 0.35), Rect2(26.65, 16, 0.35, 4)]),
				_proxy_area("Southeast ruin", "dense", Rect2(22, -21, 7, 5), [Rect2(28.65, -20, 0.35, 4), Rect2(24, -16.35, 5, 0.35)]),
				_proxy_area("West barricade", "light", Rect2(-29, -3, 6, 2), [Rect2(-29, -2.1, 6, 0.2)]),
				_proxy_area("East barricade", "light", Rect2(23, 5, 6, 2), [Rect2(23, 5.9, 6, 0.2)])]
		"ca-2026-27-take-and-hold-mirror-c-v1":
			areas = [
				_proxy_area("Northwest ruin", "dense", Rect2(-29, 16, 7, 5), [Rect2(-29, 16, 0.35, 4), Rect2(-28.65, 20.65, 5, 0.35)]),
				_proxy_area("Southwest ruin", "dense", Rect2(-29, -21, 7, 5), [Rect2(-29, -20.65, 5, 0.35), Rect2(-22.35, -20, 0.35, 4)]),
				_proxy_area("Northeast ruin", "dense", Rect2(22, 16, 7, 5), [Rect2(28.65, 16, 0.35, 4), Rect2(22, 16, 5, 0.35)]),
				_proxy_area("Southeast ruin", "dense", Rect2(22, -21, 7, 5), [Rect2(22, -20, 0.35, 4), Rect2(24, -16.35, 5, 0.35)]),
				_proxy_area("Northwest barricade", "light", Rect2(-29, -3, 6, 2), [Rect2(-29, -2.1, 6, 0.2)]),
				_proxy_area("Northeast barricade", "light", Rect2(23, -3, 6, 2), [Rect2(23, -2.1, 6, 0.2)])]
		"ca-2026-27-dawn-of-war-a-v1":
			areas = [
				_proxy_area("Northwest flank ruin", "dense", Rect2(-24, 5, 6, 4), [Rect2(-24, 5, 4.5, 0.35), Rect2(-24, 5, 0.35, 3.5)]),
				_proxy_area("Northeast flank ruin", "dense", Rect2(18, 5, 6, 4), [Rect2(19.5, 5, 4.5, 0.35), Rect2(23.65, 5, 0.35, 3.5)]),
				_proxy_area("Southwest flank ruin", "dense", Rect2(-24, -9, 6, 4), [Rect2(-24, -5.35, 4.5, 0.35), Rect2(-24, -8.5, 0.35, 3.5)]),
				_proxy_area("Southeast flank ruin", "dense", Rect2(18, -9, 6, 4), [Rect2(19.5, -5.35, 4.5, 0.35), Rect2(23.65, -8.5, 0.35, 3.5)]),
				_proxy_area("West corridor barricade", "light", Rect2(-12, -8, 4, 2), [Rect2(-12, -7.1, 4, 0.2)]),
				_proxy_area("East corridor barricade", "light", Rect2(8, 6, 4, 2), [Rect2(8, 6.9, 4, 0.2)])]
		"ca-2026-27-search-and-destroy-a-v1":
			areas = [
				_proxy_area("Northwest ruin", "dense", Rect2(-29.5, 15, 10, 6), [Rect2(-29.5, 15, 7, 0.35), Rect2(-29.5, 15, 0.35, 4.5)]),
				_proxy_area("Southeast ruin", "dense", Rect2(19.5, -21, 10, 6), [Rect2(22.5, -15.35, 7, 0.35), Rect2(29.15, -19.5, 0.35, 4.5)]),
				_proxy_area("Southwest ruin", "dense", Rect2(-29.5, -21, 10, 6), [Rect2(-29.5, -15.35, 7, 0.35), Rect2(-29.5, -19.5, 0.35, 4.5)]),
				_proxy_area("Northeast ruin", "dense", Rect2(19.5, 15, 10, 6), [Rect2(22.5, 15, 7, 0.35), Rect2(29.15, 15, 0.35, 4.5)]),
				_proxy_area("West flank barricade", "light", Rect2(-13, -5, 6, 2), [Rect2(-13, -4.1, 6, 0.2)]),
				_proxy_area("East flank barricade", "light", Rect2(7, 3, 6, 2), [Rect2(7, 3.9, 6, 0.2)])]
		"ca-2026-27-crucible-of-battle-a-v1":
			areas = [
				_proxy_area("Northwest ruin", "dense", Rect2(-29, 14, 10, 6), [Rect2(-29, 14, 7, 0.35), Rect2(-29, 14, 0.35, 4.5)]),
				_proxy_area("Southeast ruin", "dense", Rect2(19, -20, 10, 6), [Rect2(22, -14.35, 7, 0.35), Rect2(28.65, -18.5, 0.35, 4.5)]),
				_proxy_area("Southwest ruin", "dense", Rect2(-29, -20, 10, 6), [Rect2(-29, -14.35, 7, 0.35), Rect2(-29, -18.5, 0.35, 4.5)]),
				_proxy_area("Northeast ruin", "dense", Rect2(19, 14, 10, 6), [Rect2(22, 14, 7, 0.35), Rect2(28.65, 14, 0.35, 4.5)]),
				_proxy_area("West corridor barricade", "light", Rect2(-13, -4, 6, 2), [Rect2(-13, -3.1, 6, 0.2)]),
				_proxy_area("East corridor barricade", "light", Rect2(7, 2, 6, 2), [Rect2(7, 2.9, 6, 0.2)])]
		"ca-2026-27-sweeping-engagement-a-v1":
			areas = [
				_proxy_area("Northwest ruin", "dense", Rect2(-29, 14, 10, 6), [Rect2(-29, 14, 7, 0.35), Rect2(-29, 14, 0.35, 4.5)]),
				_proxy_area("Southeast ruin", "dense", Rect2(19, -20, 10, 6), [Rect2(22, -14.35, 7, 0.35), Rect2(28.65, -18.5, 0.35, 4.5)]),
				_proxy_area("South flank ruin", "dense", Rect2(-11, -20, 10, 6), [Rect2(-11, -14.35, 7, 0.35), Rect2(-11, -18.5, 0.35, 4.5)]),
				_proxy_area("North flank ruin", "dense", Rect2(1, 14, 10, 6), [Rect2(4, 14, 7, 0.35), Rect2(10.65, 14, 0.35, 4.5)]),
				_proxy_area("West flank barricade", "light", Rect2(-13, 5, 6, 2), [Rect2(-13, 5.9, 6, 0.2)]),
				_proxy_area("East flank barricade", "light", Rect2(7, -7, 6, 2), [Rect2(7, -6.1, 6, 0.2)])]
		"ca-2026-27-tipping-point-a-v1":
			areas = [
				_proxy_area("Northwest ruin", "dense", Rect2(-29, 14, 10, 6), [Rect2(-29, 14, 7, 0.35), Rect2(-29, 14, 0.35, 4.5)]),
				_proxy_area("Southeast ruin", "dense", Rect2(19, -20, 10, 6), [Rect2(22, -14.35, 7, 0.35), Rect2(28.65, -18.5, 0.35, 4.5)]),
				_proxy_area("West bastion ruin", "dense", Rect2(-29, -7, 10, 6), [Rect2(-29, -1.35, 7, 0.35), Rect2(-29, -5.5, 0.35, 4.5)]),
				_proxy_area("East bastion ruin", "dense", Rect2(19, 1, 10, 6), [Rect2(22, 1, 7, 0.35), Rect2(28.65, 1, 0.35, 4.5)]),
				_proxy_area("West corridor barricade", "light", Rect2(-13, -6, 6, 2), [Rect2(-13, -5.1, 6, 0.2)]),
				_proxy_area("East corridor barricade", "light", Rect2(7, 4, 6, 2), [Rect2(7, 4.9, 6, 0.2)])]
	return {"id": id, "areas": areas}

static func _proxy_area(area_name: String, category: String, bounds: Rect2, walls: Array[Rect2]) -> Dictionary:
	var features: Array[Dictionary] = []
	var height := 4.0 if category == "dense" else 1.0
	for wall: Rect2 in walls:
		features.append({"bounds": wall, "height": height, "blocks_end": true})
	var area := {"name": area_name, "category": category, "bounds": bounds, "features": features}
	if category == "dense" and not features.is_empty():
		var access_features: Array[int] = []
		for feature_index in range(features.size()): access_features.append(feature_index)
		var surface_id := "event-%s-first-floor" % area_name.to_lower().replace(" ", "-")
		area["surfaces"] = [{
			"id": surface_id,
			"name": "%s · first floor" % area_name,
			"bounds": bounds.grow(-0.35),
			"elevation": 3.0,
			"access_features": access_features,
			"requires_keywords": ["infantry", "beasts", "swarm", "fly"]
		}]
	return area

static func _record_polygon(record: Dictionary) -> PackedVector2Array:
	var raw: Variant = record.get("polygon", null)
	if raw is PackedVector2Array and (raw as PackedVector2Array).size() >= 3:
		return raw
	if raw is Array and (raw as Array).size() >= 3:
		var converted := PackedVector2Array()
		for item: Variant in raw:
			if item is Vector2:
				converted.append(item)
			elif item is Array and (item as Array).size() >= 2:
				converted.append(Vector2(float(item[0]), float(item[1])))
		if converted.size() >= 3:
			return converted
	var bounds_variant: Variant = record.get("bounds", Rect2())
	if bounds_variant is Rect2:
		return BaseGeometry.polygon_from_rect(bounds_variant)
	return PackedVector2Array()

static func _record_expanded_polygon(record: Dictionary, margin: float) -> PackedVector2Array:
	return BaseGeometry.expand_convex_polygon(_record_polygon(record), margin)

static func _area_polygon(area: Dictionary) -> PackedVector2Array:
	return _record_polygon(area)

static func _feature_polygon(feature: Dictionary) -> PackedVector2Array:
	return _record_polygon(feature)

static func _surface_polygon(surface: Dictionary) -> PackedVector2Array:
	return _record_polygon(surface)

static func _feature_category(area: Dictionary, feature: Dictionary) -> String:
	return str(feature.get("category", area.get("category", "dense"))).to_lower()

static func _area_is_obscuring(area: Dictionary) -> bool:
	if str(area.get("category", "")).to_lower() in ["light", "dense"]:
		return true
	for feature: Dictionary in area.get("features", []):
		if _feature_category(area, feature) in ["light", "dense"]:
			return true
	return false

static func _area_is_dense(area: Dictionary) -> bool:
	if str(area.get("category", "")).to_lower() == "dense":
		return true
	for feature: Dictionary in area.get("features", []):
		if _feature_category(area, feature) == "dense":
			return true
	return false

static func within_area(model: Dictionary, area: Dictionary) -> bool:
	if area.has("polygon"):
		return BaseGeometry.fits_inside_polygon(model, _area_polygon(area), EPSILON)
	var bounds: Rect2 = area.get("bounds", Rect2())
	return within(model, bounds)

static func model_in_area_group(state: Dictionary, model: Variant, area: Dictionary) -> bool:
	var model_record: Dictionary = model if model is Dictionary else state.get("units", {}).get(int(model), {})
	if model_record.is_empty():
		return false
	if within_area(model_record, area):
		return true
	var group_id := str(area.get("area_group_id", "")).strip_edges()
	if group_id.is_empty():
		return false
	for other: Dictionary in areas(state):
		if other == area:
			continue
		if str(other.get("area_group_id", "")).strip_edges() == group_id and within_area(model_record, other):
			return true
	return false

static func _polygons_touch_or_overlap(first: PackedVector2Array, second: PackedVector2Array) -> bool:
	if first.size() < 3 or second.size() < 3:
		return false
	if not Geometry2D.intersect_polygons(first, second).is_empty():
		return true
	for point: Vector2 in first:
		if BaseGeometry.point_in_convex_polygon(point, second, EPSILON):
			return true
	for point: Vector2 in second:
		if BaseGeometry.point_in_convex_polygon(point, first, EPSILON):
			return true
	return false

static func areas(state: Dictionary) -> Array:
	if state.has("terrain"): return state.terrain.areas
	return layout("legacy-solid-v1").areas

static func surfaces(state: Dictionary) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var terrain_areas := areas(state)
	for area_index in range(terrain_areas.size()):
		var area: Dictionary = terrain_areas[area_index]
		var area_surfaces: Array = area.get("surfaces", [])
		for surface_index in range(area_surfaces.size()):
			var value: Variant = area_surfaces[surface_index]
			if not value is Dictionary: continue
			var surface: Dictionary = value.duplicate(true)
			surface["area_index"] = area_index
			surface["surface_index"] = surface_index
			surface["area_category"] = str(area.get("category", ""))
			result.append(surface)
	return result

static func same_surface(first: Dictionary, second: Dictionary) -> bool:
	if first.is_empty() or second.is_empty(): return false
	return str(first.get("id", "")) == str(second.get("id", "")) \
		and int(first.get("area_index", -1)) == int(second.get("area_index", -1)) \
		and int(first.get("surface_index", -1)) == int(second.get("surface_index", -1))

static func _surface_links(surface: Dictionary) -> Array:
	var links: Array = []
	for key in ["links", "connected_surface_ids", "surface_links"]:
		var value: Variant = surface.get(key, [])
		if value is Array:
			for item: Variant in value:
				if str(item) not in links:
					links.append(str(item))
		elif value is String and not (value as String).is_empty():
			if value not in links:
				links.append(value)
	return links

## Two supported elevated surfaces are connected for horizontal traversal when
## they share the same elevation and either declare an explicit link id or have
## touching/overlapping floor rectangles (catwalk, bridge, or adjacent decks).
static func surfaces_connected(first: Dictionary, second: Dictionary) -> bool:
	if same_surface(first, second): return true
	if first.is_empty() or second.is_empty(): return false
	if absf(float(first.get("elevation", 0.0)) - float(second.get("elevation", 0.0))) > EPSILON: return false
	var first_id := str(first.get("id", ""))
	var second_id := str(second.get("id", ""))
	if not first_id.is_empty() and first_id in _surface_links(second): return true
	if not second_id.is_empty() and second_id in _surface_links(first): return true
	if first.has("polygon") and second.has("polygon"):
		return _polygons_touch_or_overlap(_surface_polygon(first), _surface_polygon(second))
	var first_bounds: Variant = first.get("bounds", null)
	var second_bounds: Variant = second.get("bounds", null)
	if not first_bounds is Rect2 or not second_bounds is Rect2: return false
	var a: Rect2 = first_bounds
	var b: Rect2 = second_bounds
	if a.size.x <= 0.0 or a.size.y <= 0.0 or b.size.x <= 0.0 or b.size.y <= 0.0: return false
	var grown := Rect2(a.position - Vector2(EPSILON, EPSILON), a.size + Vector2(EPSILON * 2.0, EPSILON * 2.0))
	return grown.intersects(b, true)

## All same-elevation surfaces transitively connected to `seed_surface`,
## restricted to surfaces the model may legally finish on.
static func surface_component(state: Dictionary, model: Dictionary, seed_surface: Dictionary) -> Array[Dictionary]:
	var component: Array[Dictionary] = []
	if seed_surface.is_empty(): return component
	component.append(seed_surface)
	var frontier: Array[Dictionary] = [seed_surface]
	while not frontier.is_empty():
		var current: Dictionary = frontier.pop_back()
		for candidate: Dictionary in surfaces(state):
			if not can_end_on_surface(model, candidate): continue
			if not surfaces_connected(current, candidate): continue
			var known := false
			for existing: Dictionary in component:
				if same_surface(existing, candidate):
					known = true
					break
			if known: continue
			component.append(candidate)
			frontier.append(candidate)
	return component

static func surface_component_bounds(state: Dictionary, model: Dictionary, seed_surface: Dictionary) -> Rect2:
	var component := surface_component(state, model, seed_surface)
	if component.is_empty(): return Rect2()
	var bounds: Rect2 = component[0].get("bounds", Rect2())
	for index in range(1, component.size()):
		bounds = bounds.merge(component[index].get("bounds", Rect2()))
	return bounds

## Transitive same-elevation connectivity through touching/linked surfaces
## (for example, ruin floor -> catwalk bridge -> adjacent floor).
static func surfaces_linked(state: Dictionary, model: Dictionary, first: Dictionary, second: Dictionary) -> bool:
	if same_surface(first, second): return true
	if absf(float(first.get("elevation", 0.0)) - float(second.get("elevation", 0.0))) > EPSILON: return false
	for candidate: Dictionary in surface_component(state, model, first):
		if same_surface(candidate, second): return true
	return false

static func can_end_on_surface(model: Dictionary, surface: Dictionary) -> bool:
	var allowed: Array = surface.get("requires_keywords", [])
	for keyword: Variant in allowed:
		if has_keyword(model, [str(keyword)]): return true
	return false

static func surface_contains(model: Dictionary, surface: Dictionary, position: Vector2, facing_override: float = NAN) -> bool:
	if surface.has("polygon"):
		return BaseGeometry.fits_inside_polygon(model, _surface_polygon(surface), EPSILON, position, facing_override)
	var bounds: Rect2 = surface.get("bounds", Rect2())
	return BaseGeometry.fits_inside_rect(model, bounds, EPSILON, position, facing_override)

static func surface_at(state: Dictionary, model: Dictionary, position: Vector2, elevation: float, facing_override: float = NAN) -> Dictionary:
	if absf(elevation) <= EPSILON: return {"id": "ground", "name": "Ground level", "elevation": 0.0}
	for surface: Dictionary in surfaces(state):
		if absf(float(surface.get("elevation", 0.0)) - elevation) <= EPSILON and can_end_on_surface(model, surface) and surface_contains(model, surface, position, facing_override): return surface
	return {}

static func movement_surface_options(state: Dictionary, model: Dictionary) -> Array[Dictionary]:
	var options: Array[Dictionary] = [{"id": "ground", "name": "Ground level", "elevation": 0.0}]
	var surfaces_by_height: Dictionary = {}
	var surface_counts: Dictionary = {}
	for surface: Dictionary in surfaces(state):
		if not can_end_on_surface(model, surface): continue
		var elevation := float(surface.elevation)
		var height_key := roundi(elevation * 1000.0)
		surface_counts[height_key] = int(surface_counts.get(height_key, 0)) + 1
		if not surfaces_by_height.has(height_key): surfaces_by_height[height_key] = surface
	var height_keys: Array = surfaces_by_height.keys()
	height_keys.sort()
	for height_key: int in height_keys:
		var surface: Dictionary = surfaces_by_height[height_key]
		var elevation := float(surface.elevation)
		var name := str(surface.name)
		if int(surface_counts[height_key]) > 1: name = "First floor" if absf(elevation - 3.0) <= EPSILON else "Supported surface"
		options.append({"id": surface.id, "name": name, "elevation": elevation})
	return options

static func movement_distance(start: Vector2, start_elevation: float, destination: Vector2, destination_elevation: float, ignores_vertical: bool = false) -> float:
	var vertical := 0.0 if ignores_vertical else absf(destination_elevation - start_elevation)
	return start.distance_to(destination) + vertical

static func legacy(state: Dictionary) -> bool:
	return state.get("terrain", {}).get("id", "legacy-solid-v1") == "legacy-solid-v1"

static func has_keyword(model: Dictionary, keywords: Array[String]) -> bool:
	for keyword: String in model.get("keywords", []):
		if keyword.to_lower() in keywords: return true
	return false

static func squad_has_keyword(state: Dictionary, squad: int, keyword: String) -> bool:
	var members := _alive(state, squad)
	if members.is_empty(): return false
	for member: int in members:
		if has_keyword(state.units[member], [keyword.to_lower()]): return true
	return has_keyword(state.get("squads", {}).get(squad, {}), [keyword.to_lower()])

static func squad_can_fly(state: Dictionary, squad: int) -> bool:
	return squad_has_keyword(state, squad, "fly")

static func squad_has_hover(state: Dictionary, squad: int) -> bool:
	var squad_record: Dictionary = state.get("squads", {}).get(squad, {})
	if _record_has_hover(squad_record): return true
	for member: int in _alive(state, squad):
		if _record_has_hover(state.units[member]): return true
	return false

static func take_to_skies_penalty(state: Dictionary, squad: int, declared: bool) -> float:
	return 2.0 if declared and not squad_has_hover(state, squad) else 0.0

static func _record_has_hover(record: Dictionary) -> bool:
	if has_keyword(record, ["hover"]): return true
	if bool(record.get("hover", false)): return true
	for field in ["abilities", "core_abilities", "rules", "special_rules"]:
		var values: Variant = record.get(field, [])
		if values is String and values.strip_edges().to_lower() == "hover": return true
		if values is Dictionary:
			if values.has("hover") and bool(values.hover): return true
			for key: Variant in values:
				if str(key).strip_edges().to_lower() == "hover": return true
				var value: Variant = values[key]
				if value is Dictionary and str(value.get("id", value.get("name", value.get("title", "")))).strip_edges().to_lower() == "hover": return true
		if values is Array:
			for value: Variant in values:
				if value is String and value.strip_edges().to_lower() == "hover": return true
				if value is Dictionary and str(value.get("id", value.get("name", value.get("title", "")))).strip_edges().to_lower() == "hover": return true
	return false

static func take_to_skies_active(state: Dictionary, model_id: int) -> bool:
	if not state.get("units", {}).has(model_id): return false
	var model: Dictionary = state.units[model_id]
	if not has_keyword(model, ["fly"]): return false
	var squad := int(model.get("squad", -2))
	var pending_move: Dictionary = state.get("pending_move", {})
	if int(pending_move.get("squad", -1)) == squad and bool(pending_move.get("take_to_skies", false)): return true
	var pending_contact: Dictionary = state.get("pending_contact", {})
	return str(pending_contact.get("kind", "")) == "charge" and int(pending_contact.get("squad", -1)) == squad and bool(pending_contact.get("take_to_skies", false))

static func translocation_shroud_active(state: Dictionary, model_id: int) -> bool:
	if not state.get("units", {}).has(model_id): return false
	var model: Dictionary = state.units[model_id]
	var squad := int(model.get("squad", -1))
	var pending_move: Dictionary = state.get("pending_move", {})
	if int(pending_move.get("squad", -1)) != squad: return false
	if str(pending_move.get("move_type", "")) not in ["normal", "advance", "ordered_retreat", "desperate_escape"]: return false
	var AbilityCatalog = load("res://scripts/edition_11/unit_ability_catalog.gd")
	return AbilityCatalog.has(state, squad, "translocation-shroud")

static func super_heavy_walker_active(state: Dictionary, model_id: int, move_type_override: String = "") -> bool:
	if not state.get("units", {}).has(model_id): return false
	var model: Dictionary = state.units[model_id]
	var squad := int(model.get("squad", -1))
	var move_type := move_type_override
	if move_type.is_empty():
		var pending_move: Dictionary = state.get("pending_move", {})
		if int(pending_move.get("squad", -1)) != squad: return false
		move_type = str(pending_move.get("move_type", ""))
	if move_type not in ["normal", "advance", "ordered_retreat", "desperate_escape"]: return false
	var AbilityCatalog = load("res://scripts/edition_11/unit_ability_catalog.gd")
	return AbilityCatalog.has(state, squad, "super-heavy-walker")

static func ignores_vertical_movement(state: Dictionary, model_id: int) -> bool:
	if not state.get("units", {}).has(model_id): return false
	var model: Dictionary = state.units[model_id]
	if take_to_skies_active(state, model_id): return true
	var squad := int(model.get("squad", -1))
	return bool(state.get("squads", {}).get(squad, {}).get("reiver_grapnel_launchers", false))

static func mobile_unit(state: Dictionary, model: int) -> bool:
	if has_keyword(state.units[model], ["mobile"]): return true
	var squad: int = state.units[model].squad
	var mobile: Dictionary = state.get("detachment_stratagems", {}).get("mobile", {}).get(squad, {})
	if mobile.get("phase_key", "") == "%d:%s" % [state.get("turn", -1), state.get("phase", "")]: return true
	for member: int in _alive(state, squad):
		if str(state.units[member].get("definition_id", "")).ends_with(":suboden-khan"): return true
	return false

static func within(model: Dictionary, bounds: Rect2) -> bool:
	return BaseGeometry.within_rect(model, bounds, EPSILON)

static func model_areas(state: Dictionary, model: int) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	var model_record: Dictionary = state.units[model]
	for area: Dictionary in areas(state):
		if model_in_area_group(state, model_record, area): found.append(area)
	return found

static func segment_hits(first: Vector2, last: Vector2, rect: Rect2) -> bool:
	if rect.has_point(first) or rect.has_point(last): return true
	var corners: Array[Vector2] = [rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)]
	for index in range(4):
		if Geometry2D.segment_intersects_segment(first, last, corners[index], corners[(index + 1) % 4]) != null: return true
	return false

static func movement_obstacle_records(state: Dictionary, model: int) -> Array[Dictionary]:
	var blocked: Array[Dictionary] = []
	if take_to_skies_active(state, model): return blocked
	if translocation_shroud_active(state, model): return blocked
	var super_heavy := super_heavy_walker_active(state, model)
	var passes_dense := has_keyword(state.units[model], ["infantry", "beasts", "swarm"]) or mobile_unit(state, model)
	var terrain_areas := areas(state)
	for area_index in range(terrain_areas.size()):
		var area: Dictionary = terrain_areas[area_index]
		var area_category := str(area.get("category", "")).to_lower()
		var features: Array = area.get("features", [])
		for feature_index in range(features.size()):
			var feature: Dictionary = features[feature_index]
			var height := float(feature.get("height", 0.0))
			if super_heavy and height <= 4.0 + EPSILON: continue
			var feature_category := _feature_category(area, feature)
			var blocks_movement := area_category == "legacy" or (feature_category == "dense" and not passes_dense and height > 2.0)
			if not blocks_movement: continue
			blocked.append({
				"bounds": feature.get("bounds", Rect2()),
				"polygon": _feature_polygon(feature),
				"area_index": area_index,
				"feature_index": feature_index,
				"height": height,
				"category": feature_category,
			})
	return blocked

static func movement_obstacles(state: Dictionary, model: int) -> Array[Rect2]:
	var blocked: Array[Rect2] = []
	for record: Dictionary in movement_obstacle_records(state, model):
		if record.get("bounds") is Rect2:
			blocked.append(record.bounds)
	return blocked

static func _shared_vertical_access(first: Dictionary, second: Dictionary) -> bool:
	if first.is_empty() or second.is_empty(): return false
	if same_surface(first, second): return true
	if int(first.get("area_index", -1)) != int(second.get("area_index", -1)): return false
	var first_features: Array = first.get("access_features", [])
	var second_features: Array = second.get("access_features", [])
	for feature: Variant in first_features:
		var index := int(feature)
		if index < 0: continue
		for other: Variant in second_features:
			if int(other) == index: return true
	return false

static func _vertical_access_error(state: Dictionary, model: Dictionary, surface: Dictionary, destination: Vector2, destination_facing: float = NAN) -> String:
	var area_index := int(surface.get("area_index", -1))
	var terrain_areas := areas(state)
	if area_index < 0 or area_index >= terrain_areas.size(): return "This floor has no supported vertical access path."
	var area: Dictionary = terrain_areas[area_index]
	var access_features: Variant = surface.get("access_features", [])
	if not access_features is Array: return "This floor has no supported vertical access path."
	var had_usable_feature := false
	for feature_index: Variant in access_features:
		var index := int(feature_index)
		if index < 0 or index >= area.get("features", []).size(): continue
		var feature: Dictionary = area.features[index]
		if float(feature.get("height", 0.0)) <= 0.0: continue
		had_usable_feature = true
		if BaseGeometry.swept_overlaps_polygon(model, destination, destination_facing, _record_expanded_polygon(feature, 0.5), -EPSILON): return ""
	if not had_usable_feature: return "This floor has no supported vertical access path."
	return "A vertical move must stay within 1/2 inch horizontally of the ruin wall."

static func path_error(state: Dictionary, model: int, destination: Vector2, destination_elevation: float = -1.0, destination_facing: float = NAN) -> String:
	var unit: Dictionary = state.units[model]
	var current_elevation := float(unit.get("elevation", 0.0))
	var target_elevation := current_elevation if destination_elevation < 0.0 else destination_elevation
	if target_elevation < 0.0: return "Choose a supported battlefield elevation."
	var origin_surface := surface_at(state, unit, unit.position, current_elevation)
	if origin_surface.is_empty(): return "The model is not on a supported ground or terrain surface."
	var destination_surface := surface_at(state, unit, destination, target_elevation, destination_facing)
	if destination_surface.is_empty(): return "The base must finish wholly on ground level or an eligible terrain surface."
	if absf(target_elevation - current_elevation) <= EPSILON and current_elevation > EPSILON:
		if not same_surface(origin_surface, destination_surface) and not surfaces_linked(state, unit, origin_surface, destination_surface):
			return "This movement path cannot cross between disconnected upper floors."
	var vertical_access_feature_keys: Dictionary = {}
	if absf(target_elevation - current_elevation) > EPSILON and not take_to_skies_active(state, model):
		# Floor-to-floor moves use the destination floor's access features (or the
		# origin floor's when descending to ground); shared access features on a
		# multi-storey structure therefore climb directly without a mandatory
		# detour through ground.
		var access_surface: Dictionary = destination_surface if target_elevation > EPSILON else origin_surface
		var access_error := _vertical_access_error(state, unit, access_surface, destination, destination_facing)
		if not access_error.is_empty(): return access_error
		var access_area_index := int(access_surface.get("area_index", -1))
		if access_area_index >= 0:
			for feature_index: Variant in access_surface.get("access_features", []):
				vertical_access_feature_keys["%d:%d" % [access_area_index, int(feature_index)]] = true
	var model_extent := BaseGeometry.spatial_extent(unit)
	var origin_pos: Vector2 = unit.position
	var sweep_bounds := Rect2(
		Vector2(minf(origin_pos.x, destination.x) - model_extent, minf(origin_pos.y, destination.y) - model_extent),
		Vector2(absf(destination.x - origin_pos.x) + model_extent * 2.0, absf(destination.y - origin_pos.y) + model_extent * 2.0))
	for obstacle: Dictionary in movement_obstacle_records(state, model):
		var obstacle_key := "%d:%d" % [int(obstacle.get("area_index", -1)), int(obstacle.get("feature_index", -1))]
		if vertical_access_feature_keys.has(obstacle_key): continue
		var obstacle_bounds: Variant = obstacle.get("bounds", null)
		if obstacle_bounds is Rect2 and not sweep_bounds.intersects(obstacle_bounds): continue
		if BaseGeometry.swept_overlaps_polygon(unit, destination, destination_facing, obstacle.polygon, EPSILON):
			if current_elevation > EPSILON: return "This model cannot move through an obstructing terrain feature on its current floor."
			return "This model cannot pass through that terrain feature at ground level."
	var dest_unit := unit.duplicate(false)
	dest_unit.position = destination
	if not is_nan(destination_facing):
		dest_unit.facing = destination_facing
	var dest_bounds := Rect2(destination - Vector2(model_extent, model_extent), Vector2(model_extent * 2.0, model_extent * 2.0))
	for area: Dictionary in areas(state):
		for feature: Dictionary in area.get("features", []):
			if not feature.get("blocks_end", false): continue
			var feature_bounds: Variant = feature.get("bounds", null)
			if feature_bounds is Rect2 and not dest_bounds.intersects(feature_bounds): continue
			if BaseGeometry.overlaps_polygon(dest_unit, _feature_polygon(feature), EPSILON):
				return "The base cannot finish inside a terrain wall or barricade."
	return ""

static func _alive(state: Dictionary, squad: int) -> Array[int]:
	var ids: Array[int] = []
	for id: int in state.units:
		if state.units[id].squad == squad and state.units[id].wounds > 0 and state.units[id].get("on_battlefield", true): ids.append(id)
	return ids

static func hidden(state: Dictionary, model: int) -> bool:
	if legacy(state) or state.units[model].wounds <= 0: return false
	var unit: Dictionary = state.units[model]
	if not has_keyword(unit, ["infantry", "beasts", "swarm"]): return false
	var shadow_hidden_key := "phobos-shadow-hidden:%d:%d" % [int(unit.squad), int(state.turn)]
	var shadow_masters_keeps_hidden := bool(state.get("unit_abilities", {}).get("used", {}).get(shadow_hidden_key, false))
	if int(state.squads[unit.squad].get("last_ranged_turn", -1)) >= int(state.turn) - 1 and not shadow_masters_keeps_hidden: return false
	for area: Dictionary in model_areas(state, model):
		if _area_is_obscuring(area) and not area.get("features", []).is_empty(): return true
	return false

static func unit_hidden(state: Dictionary, squad: int) -> bool:
	if not state.get("squads", {}).has(squad): return false
	var models := _alive(state, squad)
	if models.is_empty(): return false
	for model: int in models:
		if not hidden(state, model): return false
	return true

static func _point_in_triangle(point: Vector2, triangle: Array[Vector2]) -> bool:
	return Geometry2D.is_point_in_polygon(point, PackedVector2Array(triangle))

static func _hull_hits(observer: Vector2, target: Dictionary, rect: Rect2) -> bool:
	return BaseGeometry.hull_hits_rect(observer, target, rect)

static func _clip_segment_axis(start: float, delta: float, low: float, high: float, interval: Vector2) -> Vector2:
	if absf(delta) <= EPSILON:
		if start < low - EPSILON or start > high + EPSILON: return Vector2(-1.0, -1.0)
		return interval
	var first_t := (low - start) / delta
	var last_t := (high - start) / delta
	if first_t > last_t:
		var temporary := first_t
		first_t = last_t
		last_t = temporary
	var clipped := Vector2(maxf(interval.x, first_t), minf(interval.y, last_t))
	return Vector2(-1.0, -1.0) if clipped.x > clipped.y + EPSILON else clipped

static func _segment_rect_interval(first: Vector2, last: Vector2, rect: Rect2) -> Vector2:
	var delta := last - first
	var interval := _clip_segment_axis(first.x, delta.x, rect.position.x, rect.end.x, Vector2(0.0, 1.0))
	if interval.x < 0.0: return interval
	return _clip_segment_axis(first.y, delta.y, rect.position.y, rect.end.y, interval)

static var _visibility_cache_by_rules: Dictionary = {}
static var _pair_cache_enabled_threads: Dictionary = {}
static var _pair_cache: Dictionary = {}
static var _hidden_cache: Dictionary = {}
static var _cover_cache: Dictionary = {}
static var _targeting_cache: Dictionary = {}
static var _visibility_scope_signature: Dictionary = {}

static func begin_visibility_scope(signature: String) -> void:
	var tid := OS.get_thread_caller_id()
	if str(_visibility_scope_signature.get(tid, "")) != signature:
		_visibility_scope_signature[tid] = signature
		_pair_cache.erase(tid)
		_hidden_cache.erase(tid)
		_cover_cache.erase(tid)
		_targeting_cache.erase(tid)
	_pair_cache_enabled_threads[tid] = true

static func end_visibility_scope() -> void:
	_pair_cache_enabled_threads.erase(OS.get_thread_caller_id())

static func _visibility_area_cache(state: Dictionary) -> Array[Dictionary]:
	var terrain_data: Dictionary = state.get("terrain", {}) if state.get("terrain", {}) is Dictionary else {}
	var terrain_areas: Array = areas(state)
	var base_rules_key := str(terrain_data.get("rules_hash", ""))
	var rules_key := "%s|%d" % [base_rules_key, terrain_areas.size()] if not base_rules_key.is_empty() else ""
	if not rules_key.is_empty():
		var cached_value: Variant = _visibility_cache_by_rules.get(rules_key, null)
		if cached_value is Array:
			return cached_value
	var cached: Array[Dictionary] = []
	for area: Dictionary in terrain_areas:
		var feature_entries: Array[Dictionary] = []
		for feature: Dictionary in area.get("features", []):
			var feature_polygon := _feature_polygon(feature)
			var expanded_feature := BaseGeometry.expand_convex_polygon(feature_polygon, SIGHT_RADIUS)
			feature_entries.append({
				"height": float(feature.get("height", 0.0)),
				"category": _feature_category(area, feature),
				"expanded": expanded_feature,
				"bounds": BaseGeometry.polygon_aabb(expanded_feature),
			})
		var area_polygon := _area_polygon(area)
		var expanded_area := BaseGeometry.expand_convex_polygon(area_polygon, SIGHT_RADIUS)
		cached.append({
			"area": area,
			"expanded": expanded_area,
			"bounds": BaseGeometry.polygon_aabb(expanded_area),
			"dense": _area_is_dense(area),
			"obscuring": _area_is_obscuring(area),
			"features": feature_entries,
		})
	if not rules_key.is_empty():
		if _visibility_cache_by_rules.size() >= 16:
			_visibility_cache_by_rules.clear()
		_visibility_cache_by_rules[rules_key] = cached
	return cached

static func _feature_blocks_sightline_poly(first: Vector2, last: Vector2, first_height: float, last_height: float, height: float, expanded_polygon: PackedVector2Array) -> bool:
	if height <= 0.0: return false
	var interval := BaseGeometry.clip_segment_polygon(first, last, expanded_polygon)
	if interval.x < 0.0: return false
	var height_at_entry := lerpf(first_height, last_height, interval.x)
	var height_at_exit := lerpf(first_height, last_height, interval.y)
	return minf(height_at_entry, height_at_exit) <= height + SIGHT_RADIUS and maxf(height_at_entry, height_at_exit) >= -SIGHT_RADIUS

static func _feature_blocks_sightline(first: Vector2, last: Vector2, first_height: float, last_height: float, feature: Dictionary) -> bool:
	var height := float(feature.get("height", 0.0))
	if height <= 0.0: return false
	return _feature_blocks_sightline_poly(first, last, first_height, last_height, height, _record_expanded_polygon(feature, SIGHT_RADIUS))

static func _nowhere_to_hide(state: Dictionary) -> bool:
	return str(state.get("mission", {}).get("twist", "none")) == "nowhere-to-hide"

static func _elevated_sightline_clear(state: Dictionary, first: Dictionary, last: Dictionary, start: Vector2, end: Vector2, start_height: float, end_height: float, visibility_cache: Array[Dictionary] = []) -> bool:
	var ignore_dense := _nowhere_to_hide(state)
	var cached_areas: Array[Dictionary] = visibility_cache if not visibility_cache.is_empty() else _visibility_area_cache(state)
	for entry: Dictionary in cached_areas:
		var area: Dictionary = entry.area
		var own_area := model_in_area_group(state, first, area) or model_in_area_group(state, last, area)
		if not ignore_dense and bool(entry.dense) and not own_area and BaseGeometry.segment_hits_polygon(start, end, entry.expanded):
			return false
		for feature_entry: Dictionary in entry.features:
			if str(feature_entry.category) == "light":
				continue
			if _feature_blocks_sightline_poly(start, end, start_height, end_height, float(feature_entry.height), feature_entry.expanded): return false
	return true

static func _elevated_pair(state: Dictionary, observer: int, target: int) -> Dictionary:
	var first: Dictionary = state.units[observer]
	var last: Dictionary = state.units[target]
	var first_elevation := float(first.get("elevation", 0.0))
	var last_elevation := float(last.get("elevation", 0.0))
	var first_surface := surface_at(state, first, first.position, first_elevation)
	var last_surface := surface_at(state, last, last.position, last_elevation)
	if first_surface.is_empty() or last_surface.is_empty():
		return {"visible": false, "fully_visible": false, "hidden": false, "detection": 15.0, "gone_to_ground": false,
			"unsupported_geometry": true, "geometry_error": "Ranged line of sight requires a supported ground or terrain surface."}
	var partially_blocked := false
	var dense_blocked := false
	var cached_areas := _visibility_area_cache(state)
	var ignore_dense := _nowhere_to_hide(state)
	# Cover / full-visibility attribution uses the same 3D vertical range as
	# the sightline witness: elevated attackers looking over a low feature
	# remain fully visible to the target instead of receiving a spurious 2D
	# partial-block from a 1-inch barricade. Dense area bounds remain
	# obscuring across their whole footprint, matching _elevated_sightline_clear.
	var first_top := first_elevation + maxf(0.0, float(first.get("sight_height", 1.3)))
	var last_top := last_elevation + maxf(0.0, float(last.get("sight_height", 1.3)))
	for entry: Dictionary in cached_areas:
		var area: Dictionary = entry.area
		var own_area := model_in_area_group(state, first, area) or model_in_area_group(state, last, area)
		if bool(entry.dense) and not ignore_dense and not own_area and BaseGeometry.hull_hits_polygon(first.position, last, entry.expanded):
			partially_blocked = true
			dense_blocked = true
		for feature_entry: Dictionary in entry.features:
			var feature_height := float(feature_entry.height)
			if feature_height <= 0.0: continue
			var feature_category := str(feature_entry.category)
			if not BaseGeometry.hull_hits_polygon(first.position, last, feature_entry.expanded): continue
			var top_ray_blocked := _feature_blocks_sightline_poly(first.position, last.position, first_top, last_top, feature_height, feature_entry.expanded)
			if feature_category == "light": continue
			if not top_ray_blocked and minf(first_elevation, last_elevation) > feature_height + EPSILON: continue
			if top_ray_blocked:
				partially_blocked = true
				if feature_category == "dense": dense_blocked = true
	var is_hidden := hidden(state, target)
	var grounded := is_hidden and dense_blocked
	var detection := Detection.detection_range(state, target, grounded)
	var distance: float = BaseGeometry.edge_distance(first, last)
	if is_hidden and distance > detection + EPSILON:
		return {"visible": false, "fully_visible": false, "hidden": true, "detection": detection, "gone_to_ground": grounded}
	var side: Vector2 = (last.position - first.position).normalized().orthogonal()
	if side == Vector2.ZERO: side = Vector2.UP
	var first_heights: Array[float] = [first_elevation, first_elevation + maxf(0.0, float(first.get("sight_height", 1.3)))]
	var last_heights: Array[float] = [last_elevation, last_elevation + maxf(0.0, float(last.get("sight_height", 1.3)))]
	var first_points := BaseGeometry.visibility_sample_points(first, side)
	var last_points := BaseGeometry.visibility_sample_points(last, side)
	var first_rays: Array[Dictionary] = []
	var last_rays: Array[Dictionary] = []
	var first_volumes := BaseGeometry.visibility_sub_volume_points(first)
	var last_volumes := BaseGeometry.visibility_sub_volume_points(last)
	if not first_volumes.is_empty():
		for sample: Dictionary in first_volumes:
			first_rays.append({"position": sample.position, "height": first_elevation + float(sample.height_offset)})
	else:
		for point: Vector2 in first_points:
			for height: float in first_heights:
				first_rays.append({"position": point, "height": height})
	if not last_volumes.is_empty():
		for sample: Dictionary in last_volumes:
			last_rays.append({"position": sample.position, "height": last_elevation + float(sample.height_offset)})
	else:
		for point: Vector2 in last_points:
			for height: float in last_heights:
				last_rays.append({"position": point, "height": height})
	var visible := false
	# A clear sampled 3D ray is a visibility witness; no witness stays conservative.
	for start_sample: Dictionary in first_rays:
		for end_sample: Dictionary in last_rays:
			if _elevated_sightline_clear(state, first, last, start_sample.position, end_sample.position, float(start_sample.height), float(end_sample.height), cached_areas):
				visible = true
				break
		if visible: break
	return {"visible": visible, "fully_visible": visible and not partially_blocked, "hidden": is_hidden,
		"detection": detection, "gone_to_ground": grounded, "distance": distance}

static func _store_pair_cache(tid: int, enabled: bool, key: String, value: Dictionary) -> void:
	if not enabled or key.is_empty():
		return
	var bucket_value: Variant = _pair_cache.get(tid, null)
	if not bucket_value is Dictionary:
		bucket_value = {}
		_pair_cache[tid] = bucket_value
	var bucket: Dictionary = bucket_value
	bucket[key] = value.duplicate(true)

static func pair(state: Dictionary, observer: int, target: int) -> Dictionary:
	var cache_tid := OS.get_thread_caller_id()
	var pair_cache_on := _pair_cache_enabled_threads.has(cache_tid)
	var pair_key := ""
	if pair_cache_on:
		pair_key = "%d|%d" % [observer, target]
		var pair_bucket_value: Variant = _pair_cache.get(cache_tid, {})
		if pair_bucket_value is Dictionary:
			var pair_bucket: Dictionary = pair_bucket_value
			var cached_pair_value: Variant = pair_bucket.get(pair_key, null)
			if cached_pair_value is Dictionary:
				var cached_pair: Dictionary = cached_pair_value
				return cached_pair.duplicate()
	var first: Dictionary = state.units[observer]
	var last: Dictionary = state.units[target]
	if absf(float(first.get("elevation", 0.0))) > EPSILON or absf(float(last.get("elevation", 0.0))) > EPSILON:
		if legacy(state):
			var legacy_elevated := {"visible": false, "fully_visible": false, "hidden": false, "detection": 15.0, "gone_to_ground": false, "unsupported_geometry": true, "geometry_error": "Elevated visibility is unavailable on this legacy terrain layout."}
			_store_pair_cache(cache_tid, pair_cache_on, pair_key, legacy_elevated)
			return legacy_elevated
		var elevated_result := _elevated_pair(state, observer, target)
		_store_pair_cache(cache_tid, pair_cache_on, pair_key, elevated_result)
		return elevated_result
	if legacy(state):
		var clear := true
		for area: Dictionary in areas(state):
			if segment_hits(first.position, last.position, area.bounds): clear = false
		var legacy_result := {"visible": clear, "fully_visible": clear, "hidden": false, "detection": 15.0, "gone_to_ground": false}
		_store_pair_cache(cache_tid, pair_cache_on, pair_key, legacy_result)
		return legacy_result
	var partially_blocked := false
	var dense_blocked := false
	var ignore_dense := _nowhere_to_hide(state)
	var cached_areas := _visibility_area_cache(state)
	var first_pos: Vector2 = first.position
	var last_pos: Vector2 = last.position
	var line_margin := 10.0
	var line_bounds := Rect2(
		Vector2(minf(first_pos.x, last_pos.x) - line_margin, minf(first_pos.y, last_pos.y) - line_margin),
		Vector2(absf(last_pos.x - first_pos.x) + line_margin * 2.0, absf(last_pos.y - first_pos.y) + line_margin * 2.0))
	var active_entries: Array[Dictionary] = []
	for entry: Dictionary in cached_areas:
		var area_in_bounds := (bool(entry.get("obscuring", false)) or bool(entry.get("dense", false))) and line_bounds.intersects(entry.bounds)
		var active_features: Array[Dictionary] = []
		for feature_entry: Dictionary in entry.features:
			if float(feature_entry.height) > 0.0 and line_bounds.intersects(feature_entry.bounds):
				active_features.append(feature_entry)
		if not area_in_bounds and active_features.is_empty(): continue
		var own_area := false
		if area_in_bounds:
			own_area = model_in_area_group(state, first, entry.area) or model_in_area_group(state, last, entry.area)
			var area_dense := bool(entry.dense)
			if bool(entry.obscuring) and not (area_dense and ignore_dense) and not own_area and BaseGeometry.hull_hits_polygon(first.position, last, entry.expanded):
				partially_blocked = true
				if area_dense: dense_blocked = true
		for feature_entry: Dictionary in active_features:
			if BaseGeometry.hull_hits_polygon(first.position, last, feature_entry.expanded):
				partially_blocked = true
				if str(feature_entry.category) == "dense": dense_blocked = true
		active_entries.append({"entry": entry, "own_area": own_area, "area_in_bounds": area_in_bounds, "features": active_features})
	var is_hidden := false
	if pair_cache_on:
		var hidden_bucket_value: Variant = _hidden_cache.get(cache_tid, null)
		if not hidden_bucket_value is Dictionary:
			hidden_bucket_value = {}
			_hidden_cache[cache_tid] = hidden_bucket_value
		var hidden_bucket: Dictionary = hidden_bucket_value
		var is_hidden_value: Variant = hidden_bucket.get(target, null)
		if is_hidden_value is bool:
			is_hidden = bool(is_hidden_value)
		else:
			is_hidden = hidden(state, target)
			hidden_bucket[target] = is_hidden
	else:
		is_hidden = hidden(state, target)
	var grounded := is_hidden and dense_blocked
	var detection := Detection.detection_range(state, target, grounded)
	var distance: float = BaseGeometry.edge_distance(first, last)
	if is_hidden and distance > detection + EPSILON:
		var hidden_result := {"visible": false, "fully_visible": false, "hidden": true, "detection": detection, "gone_to_ground": grounded}
		_store_pair_cache(cache_tid, pair_cache_on, pair_key, hidden_result)
		return hidden_result
	var side: Vector2 = (last_pos - first_pos).normalized().orthogonal()
	if side == Vector2.ZERO: side = Vector2.UP
	var visible := false
	# A clear ray is a valid witness in the proxy. No witness is
	# conservative, rather than claiming exact imported-mesh visibility.
	var ray_height := minf(float(first.get("sight_height", 1.3)), float(last.get("sight_height", 1.3)))
	var first_points := BaseGeometry.visibility_sample_points(first, side)
	var last_points := BaseGeometry.visibility_sample_points(last, side)
	if active_entries.is_empty():
		visible = true
	else:
		for start: Vector2 in first_points:
			for end: Vector2 in last_points:
				var clear := true
				for active: Dictionary in active_entries:
					var entry: Dictionary = active.entry
					var area_dense := bool(entry.dense)
					if active.area_in_bounds and bool(entry.obscuring) and not (area_dense and ignore_dense) and not bool(active.own_area) and BaseGeometry.segment_hits_polygon(start, end, entry.expanded): clear = false
					for feature_entry: Dictionary in active.features:
						if float(feature_entry.height) >= ray_height and BaseGeometry.segment_hits_polygon(start, end, feature_entry.expanded): clear = false
					if not clear: break
				if clear: visible = true
	var pair_result := {"visible": visible, "fully_visible": visible and not partially_blocked, "hidden": is_hidden, "detection": detection, "gone_to_ground": grounded}
	_store_pair_cache(cache_tid, pair_cache_on, pair_key, pair_result)
	return pair_result

static func benefit_of_cover(state: Dictionary, observer: int, squad: int) -> bool:
	if legacy(state): return false
	var cover_tid := OS.get_thread_caller_id()
	var cover_cache_on := _pair_cache_enabled_threads.has(cover_tid)
	var cover_key := ""
	if cover_cache_on:
		cover_key = "%d|%d" % [observer, squad]
		var cover_bucket_value: Variant = _cover_cache.get(cover_tid, {})
		if cover_bucket_value is Dictionary:
			var cover_bucket: Dictionary = cover_bucket_value
			var cached_cover: Variant = cover_bucket.get(cover_key, null)
			if cached_cover is bool:
				return bool(cached_cover)
	var ids := _alive(state, squad)
	if ids.is_empty(): return false
	var cover_result := false
	if Detection.stealth(state, squad) or Smoke.cover(state, observer, squad) or Fortifications.ceramite_cover(state, observer, squad):
		cover_result = true
	else:
		cover_result = true
		for id: int in ids:
			var in_area := has_keyword(state.units[id], ["infantry", "beasts", "swarm"]) and not model_areas(state, id).is_empty()
			if not in_area and pair(state, observer, id).fully_visible:
				cover_result = false
				break
	if cover_cache_on and not cover_key.is_empty():
		var cover_bucket_value: Variant = _cover_cache.get(cover_tid, null)
		if not cover_bucket_value is Dictionary:
			cover_bucket_value = {}
			_cover_cache[cover_tid] = cover_bucket_value
		var cover_bucket: Dictionary = cover_bucket_value
		cover_bucket[cover_key] = cover_result
	return cover_result

static func targeting(state: Dictionary, observer: int, squad: int) -> Dictionary:
	var target_cache_tid := OS.get_thread_caller_id()
	var target_cache_on := _pair_cache_enabled_threads.has(target_cache_tid)
	var target_key := ""
	if target_cache_on:
		target_key = "%d|%d" % [observer, squad]
		var target_bucket_value: Variant = _targeting_cache.get(target_cache_tid, {})
		if target_bucket_value is Dictionary:
			var target_bucket: Dictionary = target_bucket_value
			var cached_target: Variant = target_bucket.get(target_key, null)
			if cached_target is Dictionary:
				var cached_target_dict: Dictionary = cached_target
				return cached_target_dict.duplicate()
	var visible := false
	var unsupported_geometry := false
	var distance := INF
	for id: int in _alive(state, squad):
		distance = minf(distance, BaseGeometry.edge_distance(state.units[observer], state.units[id]))
		var target_unit: Dictionary = state.units[id]
		if visible and absf(float(target_unit.get("elevation", 0.0))) <= EPSILON:
			continue
		var sight := pair(state, observer, id)
		visible = visible or sight.visible
		unsupported_geometry = unsupported_geometry or bool(sight.get("unsupported_geometry", false))
	if unsupported_geometry: visible = false
	var target_result := {"visible": visible, "distance": distance, "cover": benefit_of_cover(state, observer, squad), "unsupported_geometry": unsupported_geometry}
	if target_cache_on and not target_key.is_empty():
		var target_bucket_write_value: Variant = _targeting_cache.get(target_cache_tid, null)
		if not target_bucket_write_value is Dictionary:
			target_bucket_write_value = {}
			_targeting_cache[target_cache_tid] = target_bucket_write_value
		var target_bucket_write: Dictionary = target_bucket_write_value
		target_bucket_write[target_key] = target_result.duplicate(true)
	return target_result

static func is_visible_within(state: Dictionary, observer: int, squad: int, max_inches: float) -> bool:
	var alive := _alive(state, squad)
	if alive.is_empty(): return false
	var distance := INF
	for id: int in alive:
		distance = minf(distance, BaseGeometry.edge_distance(state.units[observer], state.units[id]))
	if distance > max_inches + 0.001: return false
	var visible := false
	for id: int in alive:
		var sight := pair(state, observer, id)
		if bool(sight.get("unsupported_geometry", false)): return false
		if sight.visible: visible = true
	return visible

static func _record_has_keyword(record: Dictionary, keyword: String) -> bool:
	for value: Variant in record.get("keywords", []):
		if str(value).strip_edges().to_upper() == keyword.to_upper(): return true
	return false

static func squad_has_keyword_case_insensitive(state: Dictionary, squad: int, keyword: String) -> bool:
	for model: int in _alive(state, squad):
		if _record_has_keyword(state.units[model], keyword): return true
	return false

## Structured Plunging Fire adjudication (Core Rules 22.05): returns whether
## the +1 BS modifier applies plus the exact eligibility reason so attack
## previews, receipts and diagnostics can explain both application and
## non-application (limited to ground targets, excluding AIRCRAFT, and
## qualifying at >= 3" elevation or TOWERING within 12").
static func plunging_fire_details(state: Dictionary, observer: int, target: int, sight: Dictionary = {}) -> Dictionary:
	var result := {
		"applies": false,
		"reason": "",
		"attacker_elevation": 0.0,
		"towering_within_12": false,
		"target_has_ground_model": false,
		"aircraft_excluded": false,
		"visible": false,
	}
	if not state.get("units", {}).has(observer) or not state.get("squads", {}).has(target):
		result.reason = "No observer or target unit is available."
		return result
	var firing_model: Dictionary = state.units[observer]
	result.attacker_elevation = float(firing_model.get("elevation", 0.0))
	if _record_has_keyword(firing_model, "AIRCRAFT") or squad_has_keyword_case_insensitive(state, target, "AIRCRAFT"):
		result.aircraft_excluded = true
		result.reason = "AIRCRAFT units cannot use or be targeted by Plunging Fire."
		return result
	for model: int in _alive(state, target):
		if absf(float(state.units[model].get("elevation", 0.0))) <= EPSILON:
			result.target_has_ground_model = true
			break
	if not result.target_has_ground_model:
		result.reason = "The target unit has no model at ground level."
		return result
	var resolved_sight := sight if not sight.is_empty() else targeting(state, observer, target)
	result.visible = bool(resolved_sight.get("visible", false))
	if not result.visible:
		result.reason = "The target unit is not visible."
		return result
	var elevation: float = float(result.attacker_elevation)
	var surface := surface_at(state, firing_model, firing_model.position, elevation)
	var on_tall_surface: bool = elevation >= 3.0 - EPSILON and not surface.is_empty() and str(surface.get("id", "")) != "ground"
	result.towering_within_12 = _record_has_keyword(firing_model, "TOWERING") and float(resolved_sight.get("distance", INF)) <= 12.0 + EPSILON
	if on_tall_surface:
		result.applies = true
		result.reason = "Attacker is at least 3\" above ground."
		return result
	if result.towering_within_12:
		result.applies = true
		result.reason = "TOWERING attacker is within 12\" of the target."
		return result
	if _record_has_keyword(firing_model, "TOWERING"):
		result.reason = "TOWERING attacker is more than 12\" from the target and below 3\" elevation."
	else:
		result.reason = "Attacker is below 3\" elevation and is not TOWERING within 12\"."
	return result

static func plunging_fire_applies(state: Dictionary, observer: int, target: int, sight: Dictionary = {}) -> bool:
	return bool(plunging_fire_details(state, observer, target, sight).get("applies", false))

static func visible_features(state: Dictionary, observer: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if not state.units.has(observer) or state.units[observer].wounds <= 0: return result
	var terrain_areas := areas(state)
	for area_index in range(terrain_areas.size()):
		var area: Dictionary = terrain_areas[area_index]
		for feature_index in range(area.get("features", []).size()):
			if _feature_visible(state, observer, area_index, feature_index):
				result.append({"area": area_index, "feature": feature_index, "label": "%s · section %d" % [str(area.get("name", "Terrain")), feature_index + 1]})
	return result

static func _feature_visible(state: Dictionary, observer: int, area_index: int, feature_index: int) -> bool:
	var terrain_areas := areas(state)
	if area_index < 0 or area_index >= terrain_areas.size(): return false
	var area: Dictionary = terrain_areas[area_index]
	var features: Array = area.get("features", [])
	if feature_index < 0 or feature_index >= features.size(): return false
	var feature: Dictionary = features[feature_index]
	var rect: Rect2 = feature.get("bounds", Rect2())
	var center := rect.get_center()
	var samples: Array[Vector2] = [center, rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y),
		Vector2(center.x, rect.position.y), Vector2(rect.end.x, center.y), Vector2(center.x, rect.end.y), Vector2(rect.position.x, center.y)]
	for vertex: Vector2 in _feature_polygon(feature):
		if vertex not in samples: samples.append(vertex)
	var origin: Vector2 = state.units[observer].position
	for target: Vector2 in samples:
		var blocked := false
		for blocker_index in range(terrain_areas.size()):
			var blocker: Dictionary = terrain_areas[blocker_index]
			var blocker_dense := _area_is_dense(blocker)
			if blocker_index != area_index and _area_is_obscuring(blocker) and not (blocker_dense and _nowhere_to_hide(state)) and not model_in_area_group(state, state.units[observer], blocker) and BaseGeometry.segment_hits_polygon(origin, target, _record_expanded_polygon(blocker, SIGHT_RADIUS)):
				blocked = true
				break
			for other_feature_index in range(blocker.get("features", []).size()):
				if blocker_index == area_index and other_feature_index == feature_index: continue
				var other: Dictionary = blocker.features[other_feature_index]
				if float(other.get("height", 0.0)) < float(state.units[observer].get("sight_height", 1.3)): continue
				if BaseGeometry.segment_hits_polygon(origin, target, _record_expanded_polygon(other, SIGHT_RADIUS)):
					blocked = true
					break
			if blocked: break
		if not blocked: return true
	return false
