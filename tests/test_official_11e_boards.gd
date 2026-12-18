extends SceneTree
## Headless polygon geometry, mixed-category terrain, merged area groups,
## official 11e boards validation, Chapter Approved terrain objectives and
## tilted territory lines, rotated-ruin pathfinding, and bounded Solo AI smoke.

const BaseGeometry = preload("res://scripts/edition_11/base_geometry.gd")
const Catalog = preload("res://scripts/edition_11/map_object_catalog.gd")
const BattlefieldMap = preload("res://scripts/edition_11/battlefield_map.gd")
const BattlefieldValidator = preload("res://scripts/edition_11/battlefield_validator.gd")
const Terrain = preload("res://scripts/edition_11/terrain.gd")
const TerrainRenderer = preload("res://scripts/ui/terrain_renderer.gd")
const Objectives = preload("res://scripts/edition_11/objectives.gd")
const ChapterApproved = preload("res://scripts/edition_11/chapter_approved.gd")
const DeploymentGeometry = preload("res://scripts/edition_11/deployment_geometry.gd")
const MovementPathfinder = preload("res://scripts/edition_11/movement_pathfinder.gd")
const PreparedTraining = preload("res://scripts/edition_11/prepared_training.gd")
const Combat = preload("res://scripts/edition_11/combat_scenario.gd")
const SoloAi = preload("res://scripts/ai/solo_ai_controller.gd")
const Oracle = preload("res://scripts/edition_11/rules_invariant_oracle.gd")

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error("FAIL: " + message)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func _circle_unit(id: int, pos: Vector2, owner: int, radius: float = 0.35, keywords: Array = ["INFANTRY"], base: Dictionary = {}) -> Dictionary:
	var chosen_base: Dictionary = base if not base.is_empty() else {"shape": "circle", "radius_inches": radius}
	return {
		"owner": owner, "squad": id, "position": pos, "facing": 0.0, "elevation": 0.0,
		"keywords": keywords, "radius": radius, "base": chosen_base, "wounds": 1, "max_wounds": 1,
		"on_battlefield": true, "sight_height": 1.3,
	}

func _minimal_state(areas: Array, units: Dictionary) -> Dictionary:
	var squads := {}
	for id: Variant in units:
		var unit: Dictionary = units[id]
		squads[int(unit.squad)] = {"owner": int(unit.owner), "last_ranged_turn": -1, "shot": false, "moved": false}
	return {
		"terrain": {"id": "official-polygon-test", "areas": areas.duplicate(true)},
		"units": units.duplicate(true), "squads": squads, "pending_move": {}, "pending_contact": {},
		"board_size": Vector2(60.0, 44.0), "turn": 1, "round": 1, "phase": "movement",
		"deployment_stratagems": {}, "detachment_stratagems": {}, "unit_abilities": {"implementation": ""},
	}

func _test_base_geometry_polygons() -> void:
	var rect_polygon := BaseGeometry.polygon_from_rect(Rect2(-2, -1, 4, 2))
	check(rect_polygon.size() == 4 and BaseGeometry.polygon_aabb(rect_polygon).is_equal_approx(Rect2(-2, -1, 4, 2)), "polygon_from_rect / polygon_aabb")
	for angle in [0.0, 30.0, 45.0]:
		var obb := BaseGeometry.polygon_from_obb(Vector2(1, -2), Vector2(4, 2), angle)
		check(obb.size() == 4 and absf(BaseGeometry._polygon_area(obb) - 8.0) < 0.001, "OBB polygon area preserved at %s deg" % str(angle))
		check(BaseGeometry.point_in_convex_polygon(Vector2(1, -2), obb, 0.0), "OBB polygon contains center at %s deg" % str(angle))
		check(not BaseGeometry.point_in_convex_polygon(Vector2(5, 5), obb, 0.0), "OBB polygon rejects distant point")
	var chamfer := PackedVector2Array([Vector2(-4, -5.75), Vector2(4, -5.75), Vector2(4, 2.25), Vector2(0.5, 5.75), Vector2(-4, 5.75)])
	check(BaseGeometry.point_in_convex_polygon(Vector2(0, 0), chamfer, 0.0), "chamfer polygon contains center")
	check(not BaseGeometry.point_in_convex_polygon(Vector2(3.8, 5.0), chamfer, 0.0), "chamfer polygon excludes cut corner")
	var expanded := BaseGeometry.expand_convex_polygon(rect_polygon, 0.5)
	check(absf(BaseGeometry.polygon_aabb(expanded).get_area() - 5.0 * 3.0) < 0.01, "expand convex polygon offsets outward")
	var model := _circle_unit(100, Vector2(5, 0), 1, 0.5)
	check(absf(BaseGeometry.distance_to_polygon(model, rect_polygon) - 2.5) < 0.001, "distance_to_polygon circle to rect polygon")
	check(not BaseGeometry.overlaps_polygon(model, rect_polygon, 0.0), "circle outside polygon does not overlap")
	var inside_model := _circle_unit(101, Vector2(0, 0), 1, 0.5)
	check(BaseGeometry.within_polygon(inside_model, rect_polygon), "small circle wholly within polygon")
	check(not BaseGeometry.within_polygon(_circle_unit(102, Vector2(1.8, 0), 1, 0.5), rect_polygon), "circle overhanging polygon rejected")
	check(BaseGeometry.fits_inside_polygon(inside_model, rect_polygon, BaseGeometry.EPSILON, Vector2(1.7, 0), NAN) == false, "fits_inside_polygon respects position override")
	var rotated_polygon := BaseGeometry.polygon_from_obb(Vector2.ZERO, Vector2(4, 2), 30.0)
	var mover := _circle_unit(103, Vector2(-5, 0), 1, 0.5)
	check(BaseGeometry.swept_overlaps_polygon(mover, Vector2(5, 0), NAN, rotated_polygon), "swept circle hits 30-deg rotated polygon")
	check(not BaseGeometry.swept_overlaps_polygon(mover, Vector2(-5, 4), NAN, rotated_polygon), "swept circle clear above rotated polygon")
	var interval := BaseGeometry.clip_segment_polygon(Vector2(-2, 0), Vector2(2, 0), rect_polygon)
	check(absf(interval.x - 0.0) < 0.001 and absf(interval.y - 1.0) < 0.001, "clip segment inside polygon returns [0,1]")
	var square := BaseGeometry.polygon_from_rect(Rect2(-1, -1, 2, 2))
	var clipped := BaseGeometry.clip_segment_polygon(Vector2(-2, 0), Vector2(2, 0), square)
	check(absf(clipped.x - 0.25) < 0.001 and absf(clipped.y - 0.75) < 0.001, "clip_segment_polygon Cyrus-Beck parametric interval: %s" % str(clipped))
	check(BaseGeometry.clip_segment_polygon(Vector2(-2, 3), Vector2(2, 3), square).x < 0.0, "clip segment miss returns (-1,-1)")
	check(BaseGeometry.segment_hits_polygon(Vector2(-2, 0), Vector2(2, 0), square) and not BaseGeometry.segment_hits_polygon(Vector2(-2, 3), Vector2(2, 3), square), "segment_hits_polygon")
	var target := _circle_unit(104, Vector2(5, 0), 1, 0.5)
	check(BaseGeometry.hull_hits_polygon(Vector2(-5, 0), target, BaseGeometry.polygon_from_rect(Rect2(-0.5, -0.5, 1, 1))), "hull_hits_polygon detects obstacle between")
	check(not BaseGeometry.hull_hits_polygon(Vector2(-5, 0), target, BaseGeometry.polygon_from_rect(Rect2(-0.5, 4, 1, 1))), "hull_hits_polygon ignores distant polygon")

func _test_mixed_terrain_groups_and_visibility() -> void:
	var home := Catalog.compile_placement({"uid": "home", "catalog_id": "armageddon-home-7x11_5", "position": [0, 0], "rotation_deg": 0})
	check(str(home.get("error", "")).is_empty(), "Armageddon home mat compiles")
	var area: Dictionary = home.area
	var vehicle := _circle_unit(100, Vector2(0, 0), 1, 0.5, ["VEHICLE"], {"shape": "hull", "half_length_inches": 1.0, "half_width_inches": 0.5, "radius_inches": sqrt(1.25), "pivot_inches": 0.0})
	var state := _minimal_state([area], {100: vehicle})
	var records := Terrain.movement_obstacle_records(state, 100)
	check(records.size() == 2, "vehicle sees only Dense >2-inch walls in mixed area (got %d)" % records.size())
	var all_dense := true
	for record: Dictionary in records:
		if str(record.get("category", "")) != "dense": all_dense = false
	check(all_dense, "mixed-category movement obstacles use per-feature Dense category")
	var infantry := _circle_unit(100, Vector2(0, 0), 1, 0.4, ["INFANTRY"])
	var inf_state := _minimal_state([area], {100: infantry})
	check(Terrain.movement_obstacle_records(inf_state, 100).is_empty(), "Infantry passes all Dense/light features in mixed area")
	# Vehicle crosses a 1.2-inch Light wall but is blocked by the 4-inch Dense L wall.
	var light_cross := _minimal_state([area], {100: vehicle.duplicate(true)})
	light_cross.units[100].position = Vector2(3.0, -4.5)
	check(Terrain.path_error(light_cross, 100, Vector2(3.0, -6.0), 0.0).is_empty(), "vehicle crosses Light <2-inch wall")
	var dense_cross := _minimal_state([area], {100: vehicle.duplicate(true)})
	dense_cross.units[100].position = Vector2(0.0, -3.0)
	check(not Terrain.path_error(dense_cross, 100, Vector2(0.0, -6.5), 0.0).is_empty(), "vehicle is blocked by Dense >2-inch wall")
	# Elevated 3-inch sightline clears a Light low wall and stops on a Dense wall.
	var light_area := {
		"name": "Synthetic Light", "category": "light", "bounds": Rect2(-10, -10, 20, 20),
		"polygon": BaseGeometry.polygon_from_rect(Rect2(-10, -10, 20, 20)),
		"features": [{"bounds": Rect2(-0.3, -4, 0.6, 8), "polygon": BaseGeometry.polygon_from_rect(Rect2(-0.3, -4, 0.6, 8)), "height": 1.2, "blocks_end": true, "category": "light"}],
	}
	var observer := _circle_unit(100, Vector2(-2, 0), 1, 0.3)
	var target := _circle_unit(200, Vector2(2, 0), 2, 0.3)
	var elevated_state := _minimal_state([light_area], {100: observer, 200: target})
	check(Terrain._elevated_sightline_clear(elevated_state, observer, target, Vector2(-2, 0), Vector2(2, 0), 3.0, 3.0), "elevated 3-inch sightline clears Light 1.2-inch wall")
	var dense_area := light_area.duplicate(true)
	dense_area.category = "dense"
	dense_area.features[0].height = 4.0
	dense_area.features[0].category = "dense"
	var dense_state := _minimal_state([dense_area], {100: observer, 200: target})
	check(not Terrain._elevated_sightline_clear(dense_state, observer, target, Vector2(-2, 0), Vector2(2, 0), 3.0, 3.0), "elevated 3-inch sightline stops on Dense 4-inch wall")
	# Merged Single Terrain Area (Eye icon) sees across the shared area group;
	# separate touching areas obscure across the seam.
	var left_polygon := BaseGeometry.polygon_from_rect(Rect2(-4, -2, 4, 4))
	var right_polygon := BaseGeometry.polygon_from_rect(Rect2(0, -2, 4, 4))
	var left_area := {"name": "AB-1", "category": "light", "bounds": Rect2(-4, -2, 4, 4), "polygon": left_polygon, "features": [{"bounds": Rect2(-4, -2, 4, 0.3), "polygon": BaseGeometry.polygon_from_rect(Rect2(-4, -2, 4, 0.3)), "height": 2.0, "blocks_end": true, "category": "light"}], "area_group_id": "central-ab"}
	var right_area := {"name": "AB-2", "category": "light", "bounds": Rect2(0, -2, 4, 4), "polygon": right_polygon, "features": [{"bounds": Rect2(0, 1.7, 4, 0.3), "polygon": BaseGeometry.polygon_from_rect(Rect2(0, 1.7, 4, 0.3)), "height": 2.0, "blocks_end": true, "category": "light"}], "area_group_id": "central-ab"}
	var seen_observer := _circle_unit(100, Vector2(-2, 0), 1, 0.3)
	var seen_target := _circle_unit(200, Vector2(6, 0), 2, 0.3)
	var separate_state := _minimal_state([left_area, right_area], {100: seen_observer, 200: seen_target})
	separate_state.terrain.areas[0].erase("area_group_id")
	separate_state.terrain.areas[1].erase("area_group_id")
	check(not Terrain.pair(separate_state, 100, 200).visible, "separate touching areas obscure across the seam")
	var merged_state := _minimal_state([left_area, right_area], {100: seen_observer, 200: seen_target})
	check(Terrain.pair(merged_state, 100, 200).visible, "merged area group sees out through sibling AB-2")
	var binding := ChapterApproved.resolve_terrain_objectives([{"name": "Central", "point": Vector2(0, 0), "role": "central"}], [left_area, right_area])
	var bound_objective: Dictionary = binding.objectives[0]
	check(binding.pad_areas.is_empty() and (bound_objective.get("polygons", []) as Array).size() == 2, "merged terrain objective binds both sibling polygons")
	var separate_binding := ChapterApproved.resolve_terrain_objectives([{"name": "Central", "point": Vector2(1, 0), "role": "central"}], [left_area.duplicate(true), right_area.duplicate(true)])
	check((separate_binding.objectives[0].get("polygons", []) as Array).size() == 2, "shared group on resolved binding still links both polygons")
	var ungrouped_right := right_area.duplicate(true)
	ungrouped_right.erase("area_group_id")
	var ungrouped_left := left_area.duplicate(true)
	ungrouped_left.erase("area_group_id")
	var ungrouped_binding := ChapterApproved.resolve_terrain_objectives([{"name": "Central", "point": Vector2(1, 0), "role": "central"}], [ungrouped_left, ungrouped_right])
	check((ungrouped_binding.objectives[0].get("polygons", []) as Array).size() == 1, "separate area binds only its own polygon")
	var objective_model := _circle_unit(300, Vector2(2, 0), 1, 0.3)
	var terrain_objective := {"kind": "terrain", "polygons": [left_polygon, right_polygon], "bounds": Rect2(-4, -2, 8, 4), "max_elevation": 3.0}
	check(Objectives.in_range(objective_model, terrain_objective), "terrain objective in_range checks any polygon in merged compound")
	objective_model.position = Vector2(2, 0)
	objective_model.elevation = 8.5
	check(not Objectives.in_range(objective_model, terrain_objective), "terrain objective enforces 5-inch vertical reach above upper surfaces")
	objective_model.elevation = 8.0
	check(Objectives.in_range(objective_model, terrain_objective), "terrain objective allows 3-inch surface + 5-inch vertical reach")
	check(absf(Objectives.distance(_circle_unit(301, Vector2(6, 0), 1, 0.3), terrain_objective) - 1.7) < 0.001, "objective polygon distance")

func _test_pathfinder_rotated_ruins() -> void:
	for rotation in [30.0, 45.0]:
		var compiled := Catalog.compile_placement({"uid": "angled", "catalog_id": "armageddon-polygon-8x11_5", "position": [0, 0], "rotation_deg": rotation})
		check(str(compiled.get("error", "")).is_empty(), "rotated ruin compiles at %s deg" % str(rotation))
		var area: Dictionary = compiled.area
		var models := [
			_circle_unit(100, Vector2(-11, 0), 1, 0.4, ["INFANTRY"]),
			_circle_unit(100, Vector2(-11, 0), 1, 0.9, ["MONSTER"], BaseGeometry.base_from_mm([90, 52], ["MONSTER"])),
			_circle_unit(100, Vector2(-11, 0), 1, 1.1, ["VEHICLE"], {"shape": "hull", "half_length_inches": 1.2, "half_width_inches": 0.6, "radius_inches": sqrt(1.8), "pivot_inches": 0.0}),
		]
		for model: Dictionary in models:
			var state := _minimal_state([area], {100: model})
			var pathfinder := MovementPathfinder.new(state, 100, 40.0, "normal")
			var route := pathfinder.distance_to(Vector2(11, 0), 0.0)
			check(is_finite(route) and route < 40.0, "pathfinder routes %s around %s-deg ruin (got %s)" % [str(model.keywords), str(rotation), str(route)])
			check(route >= 22.0 - 0.01, "route cannot cut through the rotated ruin polygon")
		# Verify a straight path is blocked by the rotated polygon and a clear angled line is free.
		var tiny := _circle_unit(100, Vector2(-8, 0), 1, 0.4, ["INFANTRY"])
		check(BaseGeometry.swept_overlaps_polygon(tiny, Vector2(8, 0), NAN, area.polygon), "straight path through angled ruin is blocked")
		check(not BaseGeometry.swept_overlaps_polygon(tiny, Vector2(-8, 7), NAN, area.polygon), "angled path around ruin corner is clear")

func _test_official_boards_validation() -> void:
	var ids := BattlefieldMap.official_board_ids()
	check(ids.size() == 52, "Wave 3 ships 52 official boards (got %d)" % ids.size())
	for board_id: String in ids:
		var board := BattlefieldMap.official_board(board_id)
		var validation := BattlefieldValidator.validate(BattlefieldMap.official_board_map(board_id))
		var errors: Array = validation.get("errors", [])
		var warnings: Array = validation.get("warnings", [])
		var metrics: Dictionary = validation.get("metrics", {})
		check(bool(validation.get("valid", false)) and errors.is_empty(), "%s validates with 0 errors: %s" % [board_id, str(errors)])
		check(warnings.is_empty(), "%s has 0 validation warnings: %s" % [board_id, str(warnings)])
		var coverage := float(metrics.get("coverage_pct", 0.0))
		check(coverage >= 18.0 and coverage <= 32.0, "%s coverage within 18-32%% (got %.1f)" % [board_id, coverage])
		var corridor := float(metrics.get("min_corridor_inches", 0.0))
		check(corridor >= 4.8, "%s corridors >= 4.8 inches (got %.1f)" % [board_id, corridor])
		check(bool(metrics.get("symmetric", false)), "%s is 180-degree rotationally symmetric" % board_id)
		var expected_objects := 8 if board_id == "skirmish-incursion-dense-v2" else 16
		check((board.get("objects", []) as Array).size() == expected_objects, "%s ships %d objects" % [board_id, expected_objects])
		var layout := Terrain.layout(board_id)
		check(str(layout.get("error", "")).is_empty() and (layout.get("areas", []) as Array).size() == expected_objects, "%s compiles as terrain layout" % board_id)

func _test_wave2_matrix_and_renderers() -> void:
	var ordered := ["take-and-hold", "purge-the-foe", "disruption", "reconnaissance", "priority-assets"]
	for fd1: String in ordered:
		for fd2: String in ordered:
			var layouts := BattlefieldMap.recommended_layouts_for_dispositions(fd1, fd2)
			check(layouts.size() == 3, "recommended_layouts_for_dispositions(%s,%s) returns A/B/C" % [fd1, fd2])
			check(BattlefieldMap.canonical_disposition_pair_key(fd1, fd2) == BattlefieldMap.canonical_disposition_pair_key(fd2, fd1), "pair key is order independent")
			for index in range(layouts.size()):
				var entry: Dictionary = layouts[index]
				var slot := str(entry.get("slot", ""))
				check(slot == ["A", "B", "C"][index], "layout slot order A/B/C (%s)" % slot)
				var board_id := str(entry.get("board_id", ""))
				var board := BattlefieldMap.official_board(board_id)
				check(not board.is_empty(), "recommended board exists: %s" % board_id)
				check(str(entry.get("deployment_map_id", "")) == str(board.get("deployment_map_id", "")), "recommended deployment matches board %s" % board_id)
				check(str(entry.get("provenance", "")) == "event_companion_exact", "Wave 3 provenance is event_companion_exact for %s/%s (got %s)" % [fd1, fd2, str(entry.get("provenance", ""))])
				check(BattlefieldMap.default_layout_for_dispositions(fd1, fd2, slot) == board_id, "default_layout_for_dispositions returns %s for slot %s" % [board_id, slot])
				check(not str(entry.get("source_png", "")).is_empty(), "matrix cell records source_png")
	# Territory line clipping stays inside the board rectangle.
	var clipped := TerrainRenderer._clip_territory_line(Vector2(-100.0, -100.0), Vector2(100.0, 100.0), Vector2(60.0, 44.0))
	check(clipped.size() == 2, "territory line clips to board rect")
	if clipped.size() == 2:
		check(absf(clipped[0].x) <= 30.001 and absf(clipped[0].y) <= 22.001 and absf(clipped[1].x) <= 30.001 and absf(clipped[1].y) <= 22.001, "clipped territory line endpoints inside board")
	var outside := TerrainRenderer._clip_territory_line(Vector2(-100.0, 50.0), Vector2(100.0, 50.0), Vector2(60.0, 44.0))
	check(outside.is_empty(), "territory line wholly outside board produces no dashes")
	# Compound AB+AB objective polygons merge into one seamless outline.
	for board_id: String in BattlefieldMap.official_board_ids():
		var layout := Terrain.layout(board_id)
		var grouped: Dictionary = {}
		for area_var: Variant in layout.get("areas", []):
			if not area_var is Dictionary: continue
			var area: Dictionary = area_var
			var gid := str(area.get("area_group_id", ""))
			if gid.is_empty(): continue
			if not grouped.has(gid): grouped[gid] = []
			(grouped[gid] as Array).append(area.get("polygon", PackedVector2Array()))
		for gid: String in grouped:
			var merged: Array[PackedVector2Array] = TerrainRenderer._merged_objective_polygons(grouped[gid])
			check(merged.size() == 1, "%s %s merged contours count 1 (got %d)" % [board_id, gid, merged.size()])
	# Objective role markers render under show_annotations.
	var annotations: Array = []
	var render_root := Node3D.new()
	root.add_child(render_root)
	var layout_a := Terrain.layout("ca-2026-27-take-and-hold-mirror-a-v2")
	var central_polygons: Array = []
	for area_var2: Variant in layout_a.get("areas", []):
		if area_var2 is Dictionary and str((area_var2 as Dictionary).get("area_group_id", "")) == "central-ab":
			central_polygons.append((area_var2 as Dictionary).get("polygon", PackedVector2Array()))
	var objectives: Array = [
		{"name": "Attacker home", "bounds": Rect2(-20, -16, 8, 10), "polygons": [BaseGeometry.polygon_from_rect(Rect2(-20, -16, 8, 10))], "role": "attacker", "controller": 1},
		{"name": "Defender home", "bounds": Rect2(12, 6, 8, 10), "polygons": [BaseGeometry.polygon_from_rect(Rect2(12, 6, 8, 10))], "role": "defender", "controller": 2},
		{"name": "North expansion", "bounds": Rect2(-13, 10, 8, 12), "polygons": [BaseGeometry.polygon_from_rect(Rect2(-13, 10, 8, 12))], "role": "expansion", "controller": 0},
		{"name": "Central", "bounds": Rect2(-4, -5.75, 8, 11.5), "polygons": central_polygons, "role": "central", "controller": 0},
	]
	TerrainRenderer.sync(render_root, {
		"areas": layout_a.get("areas", []), "area_styles": layout_a.get("area_styles", {}),
		"visual_props": layout_a.get("visual_props", []), "objectives": objectives,
		"mission_markers": {"tempting_targets": {"Central": 1}, "objectives": {2: ["Decoy P2"]}, "areas": {0: ["Trapped P1"]}},
		"show_annotations": true, "annotations_out": annotations, "board_size": Vector2(60, 44),
	})
	var texts: Array[String] = []
	for child: Node in render_root.get_children():
		if child is Label3D: texts.append((child as Label3D).text)
	for marker: String in ["HOME P1", "HOME P2", "EXP", "CENTER", "TEMPTING TARGET (P1)", "Decoy P2", "Trapped P1"]:
		check(marker in texts, "terrain objective / mission role marker rendered: %s" % marker)
	var aids := (load("res://scripts/ui/tabletop_aids.gd") as GDScript).new() as Node3D
	root.add_child(aids)
	aids.set("show_mission_zones", true)
	aids.call("sync_mission_zones", {
		"board_size": Vector2(60.0, 44.0),
		"deployment": {"zones": {1: BattlefieldMap.deployment_spec("hammer-and-anvil").attacker_zone, 2: BattlefieldMap.deployment_spec("hammer-and-anvil").defender_zone}},
		"squads": {1: {"action": {"id": "sabotage"}}},
		"units": {10: {"squad": 1, "wounds": 2, "on_battlefield": true, "position": Vector2(-10.0, 5.0), "base_radius": 0.6}},
	})
	var zones_node := aids.get_node_or_null("MissionZonesOverlay")
	check(zones_node != null, "TabletopAids.sync_mission_zones renders MissionZonesOverlay")
	if zones_node != null:
		var action_labels: Array[String] = []
		for child: Node in zones_node.get_children():
			if child is Label3D:
				action_labels.append((child as Label3D).text)
		check(action_labels.any(func(t: String) -> bool: return "Sabotage" in t), "active mission action ring label rendered on squad")
		check("No Man's Land" in action_labels, "No Man's Land label rendered in MissionZonesOverlay")
	aids.set("show_mission_zones", false)
	aids.call("sync_mission_zones", {"board_size": Vector2(60.0, 44.0)})
	check(aids.get_node_or_null("MissionZonesOverlay") == null, "TabletopAids.sync_mission_zones clears overlay when disabled and no actions")
	root.remove_child(aids)
	aids.free()
	root.remove_child(render_root)
	render_root.free()

func _test_deployment_maps_and_terrain_objectives() -> void:
	var expected_fixed := {
		"hammer-and-anvil": [Vector2(-16, -12), Vector2(16, 12), Vector2(-6, 14), Vector2(6, -14)],
		"dawn-of-war": [Vector2(0, -12), Vector2(0, 12), Vector2(-20, 3), Vector2(20, -3)],
		"search-and-destroy": [Vector2(-16, -12), Vector2(16, 12), Vector2(-16, 12), Vector2(16, -12)],
		"crucible-of-battle": [Vector2(-18, -12), Vector2(18, 12), Vector2(-15, 12), Vector2(15, -12)],
		"sweeping-engagement": [Vector2(-16, -12), Vector2(16, 12), Vector2(-20, 8), Vector2(20, -8)],
		"tipping-point": [Vector2(-16, -11), Vector2(16, 11), Vector2(-6, 16), Vector2(6, -16)],
	}
	check(BattlefieldMap.deployment_spec("hammer-and-anvil").attacker_zone == Rect2(-30, -22, 18, 44), "Hammer attacker zone exact")
	check(BattlefieldMap.deployment_spec("hammer-and-anvil").defender_zone == Rect2(12, -22, 18, 44), "Hammer defender zone exact")
	check(BattlefieldMap.deployment_spec("dawn-of-war").attacker_zone == Rect2(-30, -22, 60, 12) and BattlefieldMap.deployment_spec("dawn-of-war").defender_zone == Rect2(-30, 10, 60, 12), "Dawn of War 12-inch long-edge zones exact")
	var search_spec := BattlefieldMap.deployment_spec("search-and-destroy")
	check(PackedVector2Array(search_spec.attacker_zone.points) == PackedVector2Array([Vector2(-30, -22), Vector2(0, -22), Vector2(0, 0), Vector2(-30, 0)]) and search_spec.attacker_zone.exclude_circle.radius == 9.0, "Search and Destroy attacker quarter + 9-inch center cutout exact")
	check(PackedVector2Array(search_spec.defender_zone.points) == PackedVector2Array([Vector2(0, 0), Vector2(30, 0), Vector2(30, 22), Vector2(0, 22)]), "Search and Destroy defender quarter exact")
	var crucible_spec := BattlefieldMap.deployment_spec("crucible-of-battle")
	check(PackedVector2Array(crucible_spec.attacker_zone.points) == PackedVector2Array([Vector2(-30, -22), Vector2(0, -22), Vector2(-30, 22)]) and PackedVector2Array(crucible_spec.defender_zone.points) == PackedVector2Array([Vector2(30, 22), Vector2(0, 22), Vector2(30, -22)]), "Crucible of Battle diagonal triangle zones exact")
	var sweeping_spec := BattlefieldMap.deployment_spec("sweeping-engagement")
	check(PackedVector2Array(sweeping_spec.attacker_zone.points) == PackedVector2Array([Vector2(-30, -22), Vector2(30, -22), Vector2(30, -14), Vector2(0, -14), Vector2(0, -8), Vector2(-30, -8)]), "Sweeping Engagement attacker stepped zone exact")
	check(PackedVector2Array(sweeping_spec.defender_zone.points) == PackedVector2Array([Vector2(30, 22), Vector2(-30, 22), Vector2(-30, 14), Vector2(0, 14), Vector2(0, 8), Vector2(30, 8)]), "Sweeping Engagement defender stepped zone exact")
	var tipping_spec := BattlefieldMap.deployment_spec("tipping-point")
	check(PackedVector2Array(tipping_spec.attacker_zone.points) == PackedVector2Array([Vector2(-30, -22), Vector2(-10, -22), Vector2(-10, 0), Vector2(-18, 0), Vector2(-18, 22), Vector2(-30, 22)]), "Tipping Point attacker stepped zone exact")
	check(PackedVector2Array(tipping_spec.defender_zone.points) == PackedVector2Array([Vector2(30, 22), Vector2(10, 22), Vector2(10, 0), Vector2(18, 0), Vector2(18, -22), Vector2(30, -22)]), "Tipping Point defender stepped zone exact")
	for map_id: String in expected_fixed:
		var chapter_spec: Dictionary = ChapterApproved.DEPLOYMENT_MAPS[map_id]
		var map_spec_zones: Dictionary = BattlefieldMap.deployment_spec(map_id)
		check(chapter_spec.attacker_zone == map_spec_zones.attacker_zone and chapter_spec.defender_zone == map_spec_zones.defender_zone, "%s zone specs stay aligned between Mission and BattlefieldMap" % map_id)
	for map_id: String in expected_fixed:
		var map_spec: Dictionary = ChapterApproved.DEPLOYMENT_MAPS[map_id]
		var fixed: Array = []
		for item: Dictionary in map_spec.get("fixed_objectives", []):
			fixed.append(item.point)
		check(fixed == expected_fixed[map_id], "%s fixed objectives match CA7 cards" % map_id)
		var map_territory_line: Dictionary = BattlefieldMap.deployment_spec(map_id).get("territory_line", {})
		check(not map_territory_line.is_empty() and not (map_spec.get("territory_line", {}) as Dictionary).is_empty(), "%s exposes explicit territory_line" % map_id)
		var spec := BattlefieldMap.deployment_spec(map_id)
		var attacker_center := DeploymentGeometry.zone_center(spec.attacker_zone)
		var defender_center := DeploymentGeometry.zone_center(spec.defender_zone)
		check(DeploymentGeometry.point_in_territory(attacker_center, spec.attacker_zone, spec.defender_zone, Vector2(60, 44), map_territory_line), "%s tilted territory_line identifies attacker side" % map_id)
		check(not DeploymentGeometry.point_in_territory(defender_center, spec.attacker_zone, spec.defender_zone, Vector2(60, 44), map_territory_line), "%s tilted territory_line rejects defender side" % map_id)
		var tiny_attacker := _circle_unit(100, attacker_center, 1, 0.15)
		check(DeploymentGeometry.model_wholly_in_territory(tiny_attacker, spec.attacker_zone, spec.defender_zone, Vector2(60, 44), map_territory_line), "%s model_wholly_in_territory uses territory_line" % map_id)
		check(DeploymentGeometry.model_outside_own_territory(_circle_unit(101, defender_center, 1, 0.15), spec.attacker_zone, spec.defender_zone, Vector2(60, 44), map_territory_line), "%s model_outside_own_territory uses territory_line" % map_id)
		for two: bool in [false, true]:
			var default_layout := str(map_spec.get("default_terrain_layout", ""))
			var state := {"mission": {"id": ChapterApproved.ID, "deployment_map_id": map_id, "terrain_layout": default_layout}, "terrain": {}, "board_size": Vector2(60, 44)}
			ChapterApproved.terrain(state, two, default_layout)
			var objectives: Array = state.mission.get("objectives", [])
			check((state.terrain.get("areas", []) as Array).size() == 16, "%s %s terrain keeps 16 official areas (no pad areas)" % [map_id, str(two)])
			check(objectives.size() == (6 if two else 5), "%s objectives count matches central roll" % map_id)
			for objective: Dictionary in objectives:
				check(bool(objective.get("terrain_area_bound", false)) and not (objective.get("polygons", []) as Array).is_empty(), "%s objective '%s' binds to Terrain Area polygons" % [map_id, str(objective.get("name", ""))])
	# Legacy v1 layouts still create the 6x4" light objective pads.
	var legacy_state := {"mission": {"id": ChapterApproved.ID, "deployment_map_id": "dawn-of-war", "terrain_layout": "ca-2026-27-dawn-of-war-a-v1"}, "terrain": {}, "board_size": Vector2(60, 44)}
	ChapterApproved.terrain(legacy_state, false, "ca-2026-27-dawn-of-war-a-v1")
	var legacy_objectives: Array = legacy_state.mission.get("objectives", [])
	check(legacy_objectives.size() == 5 and not bool(legacy_objectives[0].get("terrain_area_bound", false)), "legacy v1 proxy layout keeps 6x4 light pads")
	check(legacy_objectives[0].bounds.size.is_equal_approx(Vector2(6, 4)), "legacy fallback pad bounds remain 6x4")
	check((legacy_state.terrain.get("areas", []) as Array).size() == 11, "legacy v1 layout adds 5 pad areas to 6 proxy areas")

func _smoke_selections() -> Dictionary:
	return {
		1: {"schema_version": 2, "faction": "Space Marines", "category": "incursion", "points_limit": 1000, "entries": [
			{"definition_id": "40kdc:11e:adeptus-astartes:captain", "models": 1, "copies": 1},
		]},
		2: {"schema_version": 2, "faction": "Necrons", "category": "incursion", "points_limit": 1000, "entries": [
			{"definition_id": "40kdc:11e:necrons:overlord", "models": 1, "copies": 1},
		]},
	}

func _test_solo_ai_smoke() -> void:
	for board_id: String in ["ca-2026-27-take-and-hold-mirror-b-v2", "skirmish-incursion-dense-v2"]:
		var state: Dictionary = PreparedTraining.initial_state({"terrain_layout": board_id, "unit_abilities": true, "core_stratagems": true, "manual_allocation": false}, _smoke_selections())
		check(not state.has("error"), "%s smoke state initializes: %s" % [board_id, str(state.get("error", ""))])
		if state.has("error"):
			continue
		check(str(state.get("terrain", {}).get("id", "")) == board_id, "%s smoke uses selected official board" % board_id)
		var rng := RandomNumberGenerator.new()
		rng.seed = 20261216
		var roller := func() -> int: return rng.randi_range(1, 6)
		var bots := {1: SoloAi.new(), 2: SoloAi.new()}
		var steps := 0
		var failure := ""
		var violations: Array = []
		var saw_movement := false
		while steps < 75:
			var phase := str(state.get("phase", ""))
			if phase == "movement":
				saw_movement = true
			if int(state.get("test_winner", 0)) != 0 or int(state.get("round", 1)) > 5:
				break
			var actor := Combat.actor(state)
			if actor not in [1, 2]:
				failure = "no valid actor at step %d" % steps
				break
			var before := state.duplicate(true)
			var step_result: Dictionary = bots[actor].step(state, actor, roller)
			steps += 1
			if not bool(step_result.get("acted", false)):
				failure = str(step_result.get("error", step_result.get("reason", "stalled")))
				break
			for violation: String in Oracle.check(before, state, step_result.get("command", {}), step_result):
				violations.append("step %d: %s" % [steps, violation])
		check(failure.is_empty(), "%s Solo AI smoke progresses without deadlock (step %d): %s" % [board_id, steps, failure])
		check(violations.is_empty(), "%s Solo AI smoke has no invariant violations: %s" % [board_id, str(violations.slice(0, 3))])
		check(steps > 0 and int(state.get("revision", 0)) > 0, "%s Solo AI smoke advances state revision" % board_id)
		check(saw_movement, "%s Solo AI smoke reaches Movement phase across turn transition" % board_id)

func run() -> void:
	_test_base_geometry_polygons()
	_test_mixed_terrain_groups_and_visibility()
	_test_pathfinder_rotated_ruins()
	_test_official_boards_validation()
	_test_wave2_matrix_and_renderers()
	_test_deployment_maps_and_terrain_objectives()
	_test_solo_ai_smoke()
	if failures == 0:
		print("OFFICIAL 11E BOARDS: PASS")
	else:
		push_error("OFFICIAL 11E BOARDS: FAIL (%d)" % failures)
	print("OFFICIAL 11E BOARDS: %s" % ("PASS" if failures == 0 else "FAIL (%d)" % failures))
	quit(1 if failures > 0 else 0)
