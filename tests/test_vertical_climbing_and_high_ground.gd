extends SceneTree
## Focused headless coverage for vertical terrain, multi-waypoint climbing,
## floor-to-floor/catwalk traversal, Plunging Fire adjudication, sub-volume
## hull proxies and custom multi-storey .otmap serialization.

const Combat = preload("res://scripts/edition_11/combat_scenario.gd")
const Terrain = Combat.Terrain
const BaseGeometry = preload("res://scripts/edition_11/base_geometry.gd")
const ContactActions = preload("res://scripts/edition_11/contact_actions.gd")
const AttackPlan = preload("res://scripts/edition_11/attack_plan.gd")
const Attacks = Combat.Attacks
const BattlefieldMap = preload("res://scripts/edition_11/battlefield_map.gd")
const BattlefieldValidator = preload("res://scripts/edition_11/battlefield_validator.gd")
const BattlefieldLibrary = preload("res://scripts/battlefield_library.gd")
const Catalog = preload("res://scripts/edition_11/map_object_catalog.gd")

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error("FAIL: " + message)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func _base_state(layout: String) -> Dictionary:
	var state := Combat.initial_state(layout)
	state.phase = "movement"
	state.active = 1
	for id: int in state.units:
		if id not in [100, 200]:
			state.units[id].wounds = 0
	var mover: Dictionary = state.units[100]
	mover.keywords = ["INFANTRY"]
	mover.movement = 10
	mover.facing = 0.0
	BaseGeometry.apply_unit_base(mover, {"shape": "circle", "radius_inches": 0.25})
	var target: Dictionary = state.units[200]
	target.keywords = ["INFANTRY"]
	target.position = Vector2(24.0, 18.0)
	target.elevation = 0.0
	BaseGeometry.apply_unit_base(target, {"shape": "circle", "radius_inches": 0.25})
	return state

func _test_multi_waypoint_climbing() -> void:
	var state := _base_state(Terrain.MULTI_STOREY_PRACTICE_LAYOUT)
	var mover: Dictionary = state.units[100]
	mover.position = Vector2(0.0, 0.0)
	mover.elevation = 0.0
	mover.movement = 9
	check(not Terrain.path_error(state, 100, Vector2(0.0, 0.0), 3.0).is_empty(),
		"Direct single-segment vertical move away from the wall remains rejected")
	check(Combat.begin_movement(state, 1, 100, "normal", state.revision).is_empty(), "Begin movement")
	var validation := Combat.validate_move_result(state, 1, 100, Vector2(0.0, 0.0), state.revision, 3.0)
	check(bool(validation.get("valid", false)), "Movement walks to wall, climbs 3 in, and traverses platform: %s" % str(validation.get("reason", "")))
	check(bool(validation.get("used_pathfinder", false)), "Blocked straight elevation move delegated to multi-waypoint pathfinder")
	check(float(validation.get("vertical_cost", 0.0)) >= 3.0 - 0.001, "Route cost includes the 3-inch climb")
	var moved := Combat.move_result(state, 1, 100, Vector2(0.0, 0.0), state.revision, 3.0)
	check(bool(moved.get("valid", false)) and absf(float(state.units[100].elevation) - 3.0) < 0.001, "Staged move lands on 3-inch floor")
	check(Combat.movement_remaining(state, 100) < 9.0 - 4.0, "Spent budget reflects full horizontal + vertical route")
	# Budget below the required route is rejected.
	state = _base_state(Terrain.MULTI_STOREY_PRACTICE_LAYOUT)
	state.units[100].position = Vector2(0.0, 0.0)
	state.units[100].elevation = 0.0
	state.units[100].movement = 4
	Combat.begin_movement(state, 1, 100, "normal", state.revision)
	check(not bool(Combat.validate_move_result(state, 1, 100, Vector2(0.0, 0.0), state.revision, 3.0).get("valid", true)),
		"Insufficient movement rejects a long climb-and-traverse route")
	# Contact/Charge segment uses the same multi-waypoint route.
	var contact_state := _base_state(Terrain.MULTI_STOREY_PRACTICE_LAYOUT)
	contact_state.phase = "charge"
	contact_state.units[100].position = Vector2(0.0, 0.0)
	contact_state.units[100].elevation = 0.0
	contact_state.pending_contact = {
		"squad": 1, "kind": "charge", "targets": [2], "maximum": 9.0,
		"origins": {100: Vector2(0.0, 0.0)}, "origin_elevations": {100: 0.0}, "origin_facings": {100: 0.0},
		"pivoted": {}, "spent": {}, "engaged": {100: []}, "locked": {},
	}
	var segment := ContactActions.validate_segment_result(contact_state, 100, Vector2(0.0, 0.0), 3.0)
	check(bool(segment.get("valid", false)), "Contact/Charge segment climbs via wall access: %s" % str(segment.get("reason", "")))

func _test_floor_to_floor_and_connected_surfaces() -> void:
	var state := _base_state(Terrain.MULTI_STOREY_PRACTICE_LAYOUT)
	var mover: Dictionary = state.units[100]
	# On the 3-inch floor near the wall, climbing to the 6-inch floor is legal.
	mover.position = Vector2(-2.0, 0.0)
	mover.elevation = 3.0
	check(Terrain.path_error(state, 100, Vector2(-1.8, 0.0), 6.0).is_empty(), "3in -> 6in shared wall access allows direct floor-to-floor climb")
	# Across the floor far from the wall, the pathfinder routes to the access wall, climbs, then walks.
	mover.position = Vector2(1.5, 0.5)
	mover.elevation = 3.0
	mover.movement = 10
	state.squads[1].moved = false
	state.revision += 1
	check(Combat.begin_movement(state, 1, 100, "normal", state.revision).is_empty(), "Begin 3in -> 6in movement")
	var route := Combat.validate_move_result(state, 1, 100, Vector2(1.2, 0.5), state.revision, 6.0)
	check(bool(route.get("valid", false)), "Floor-to-floor movement without ground detour: %s" % str(route.get("reason", "")))
	# Disconnected same-elevation platforms are rejected.
	var disconnected := _base_state(Terrain.DEFAULT_LAYOUT)
	disconnected.terrain.areas = [
		{"name": "West deck", "category": "dense", "bounds": Rect2(-10, -2, 4, 4),
			"features": [{"bounds": Rect2(-10, -2, 4, 0.25), "height": 4.0, "blocks_end": true}],
			"surfaces": [{"id": "west-floor", "name": "West floor", "bounds": Rect2(-9.75, -1.75, 3.5, 3.5), "elevation": 3.0, "access_features": [0], "requires_keywords": ["infantry"]}]},
		{"name": "East deck", "category": "dense", "bounds": Rect2(2, -2, 4, 4),
			"features": [{"bounds": Rect2(2, -2, 4, 0.25), "height": 4.0, "blocks_end": true}],
			"surfaces": [{"id": "east-floor", "name": "East floor", "bounds": Rect2(2.25, -1.75, 3.5, 3.5), "elevation": 3.0, "access_features": [0], "requires_keywords": ["infantry"]}]},
	]
	disconnected.units[100].position = Vector2(-8.0, 0.0)
	disconnected.units[100].elevation = 3.0
	check(not Terrain.path_error(disconnected, 100, Vector2(4.0, 0.0), 3.0).is_empty(), "Disconnected elevated decks reject horizontal teleport")
	# Touching/catwalk-connected custom surfaces traverse at the same height.
	var custom := BattlefieldMap.new_blank("Catwalk Test", "hammer-and-anvil", "none")
	custom.objects = [
		{"uid": "west", "catalog_id": "ruin-l-medium", "position": [-8.0, 0.0], "rotation_deg": 0, "label": "West ruin", "visual_style": "imperial_stone"},
		{"uid": "east", "catalog_id": "ruin-l-medium", "position": [8.0, 0.0], "rotation_deg": 0, "label": "East ruin", "visual_style": "imperial_stone"},
		{"uid": "bridge-1", "catalog_id": "catwalk-bridge-6x2", "position": [-2.0, 0.0], "rotation_deg": 0, "label": "Bridge W", "visual_style": "forged_iron"},
		{"uid": "bridge-2", "catalog_id": "catwalk-bridge-6x2", "position": [2.0, 0.0], "rotation_deg": 0, "label": "Bridge E", "visual_style": "forged_iron"},
	]
	check(Catalog.has_entry("catwalk-bridge-6x2"), "Catalog exposes catwalk bridge connector")
	var validation := BattlefieldValidator.validate(custom)
	check(bool(validation.get("valid", false)), "Catwalk map validates: %s" % str(validation.get("errors", [])))
	check(int(validation.get("metrics", {}).get("elevated_surface_count", 0)) == 4, "Catwalk surfaces count toward elevated surfaces")
	var compiled := BattlefieldMap.compile_terrain(custom)
	var custom_state := _base_state(Terrain.DEFAULT_LAYOUT)
	custom_state.terrain = compiled
	custom_state.units[100].position = Vector2(-8.0, 0.0)
	custom_state.units[100].elevation = 3.0
	custom_state.units[100].movement = 20
	custom_state.squads[1].moved = false
	custom_state.revision += 1
	check(Terrain.path_error(custom_state, 100, Vector2(8.0, 0.0), 3.0).is_empty(), "Connected ruin-catwalk-ruin surfaces allow same-height traversal")
	check(Combat.begin_movement(custom_state, 1, 100, "normal", custom_state.revision).is_empty(), "Begin catwalk traversal")
	var traversed := Combat.validate_move_result(custom_state, 1, 100, Vector2(8.0, 0.0), custom_state.revision, 3.0)
	check(bool(traversed.get("valid", false)), "Movement crosses connected catwalk surfaces: %s" % str(traversed.get("reason", "")))
	# Gap without connector rejects traversal.
	var separated := BattlefieldMap.new_blank("Catwalk Gap", "hammer-and-anvil", "none")
	separated.objects = [
		{"uid": "west", "catalog_id": "ruin-l-medium", "position": [-8.0, 0.0], "rotation_deg": 0, "label": "West ruin", "visual_style": "imperial_stone"},
		{"uid": "east", "catalog_id": "ruin-l-medium", "position": [8.0, 0.0], "rotation_deg": 0, "label": "East ruin", "visual_style": "imperial_stone"},
	]
	var separated_state := _base_state(Terrain.DEFAULT_LAYOUT)
	separated_state.terrain = BattlefieldMap.compile_terrain(separated)
	separated_state.units[100].position = Vector2(-8.0, 0.0)
	separated_state.units[100].elevation = 3.0
	check(not Terrain.path_error(separated_state, 100, Vector2(8.0, 0.0), 3.0).is_empty(), "Separated ruin floors reject crossing without a connector")

func _test_vertical_exemptions_and_pivot() -> void:
	var state := _base_state(Terrain.MULTI_STOREY_PRACTICE_LAYOUT)
	var unit: Dictionary = state.units[100]
	unit.position = Vector2(-4.5, 0.0)
	unit.elevation = 0.0
	unit.movement = 5
	unit.keywords = ["INFANTRY", "FLY"]
	state.squads[1].moved = false
	state.revision += 1
	check(Combat.begin_movement(state, 1, 100, "normal", state.revision, Callable(), false, false, true).is_empty(), "Declare Take to the Skies")
	var taken := Combat.validate_move_result(state, 1, 100, Vector2(-1.5, 0.0), state.revision, 3.0)
	# Reduced allowance: 5 - 2 penalty = 3; horizontal 3.0 + ignored vertical = 3.0 fits.
	check(bool(taken.get("valid", false)), "Take to the Skies ignores vertical cost: %s" % str(taken.get("reason", "")))
	check(bool(taken.get("ignores_vertical", false)) and absf(float(taken.get("vertical_cost", 1.0))) < 0.001, "Breakdown reports vertical ignored")
	# HOVER removes the 2-inch penalty.
	state = _base_state(Terrain.MULTI_STOREY_PRACTICE_LAYOUT)
	state.units[100].position = Vector2(-4.5, 0.0)
	state.units[100].elevation = 0.0
	state.units[100].movement = 6
	state.units[100].keywords = ["INFANTRY", "FLY"]
	state.units[100].core_abilities = ["Hover"]
	state.squads[1].moved = false
	state.revision += 1
	check(Combat.begin_movement(state, 1, 100, "normal", state.revision, Callable(), false, false, true).is_empty(), "Declare Take to the Skies with HOVER")
	check(absf(Combat.movement_remaining(state, 100) - 6.0) < 0.001, "HOVER keeps full allowance")
	# Grapnel Launchers ignore vertical cost while retaining wall access.
	state = _base_state(Terrain.MULTI_STOREY_PRACTICE_LAYOUT)
	state.units[100].position = Vector2(-2.0, 0.0)
	state.units[100].elevation = 0.0
	state.units[100].movement = 5
	state.squads[1].reiver_grapnel_launchers = true
	state.squads[1].moved = false
	state.revision += 1
	Combat.begin_movement(state, 1, 100, "normal", state.revision)
	var grapnel := Combat.validate_move_result(state, 1, 100, Vector2(-1.6, 0.0), state.revision, 3.0)
	check(bool(grapnel.get("valid", false)) and bool(grapnel.get("ignores_vertical", false)), "Grapnel Launchers ignore vertical distance on a wall-access climb")
	check(absf(float(grapnel.get("vertical_cost", 1.0))) < 0.001, "Grapnel climb reports zero vertical cost")
	# Oval base pays pivot + vertical + horizontal in the same budget.
	state = _base_state(Terrain.MULTI_STOREY_PRACTICE_LAYOUT)
	var bike: Dictionary = state.units[100]
	bike.keywords = ["INFANTRY", "MOUNTED"]
	bike.position = Vector2(-2.0, 0.0)
	bike.elevation = 0.0
	bike.facing = 0.0
	bike.movement = 8
	BaseGeometry.apply_unit_base(bike, BaseGeometry.base_from_mm([90.0, 52.0], ["INFANTRY"]))
	state.squads[1].moved = false
	state.revision += 1
	Combat.begin_movement(state, 1, 100, "normal", state.revision)
	var pivot_validation := Combat.validate_move_result(state, 1, 100, Vector2(-0.9, 0.0), state.revision, 3.0, PI * 0.5)
	check(bool(pivot_validation.get("valid", false)), "Oval unit pays horizontal + vertical + pivot: %s" % str(pivot_validation.get("reason", "")))
	var expected_pivot := BaseGeometry.pivot_cost(bike, 0.0, PI * 0.5)
	check(expected_pivot > 0.5 and absf(float(pivot_validation.get("pivot_fee", 0.0)) - expected_pivot) < 0.001, "Pivot Value is included in the route validation")

func _shooting_state() -> Dictionary:
	var state := Combat.initial_state(Terrain.DEFAULT_LAYOUT)
	state.phase = "shooting"
	state.active = 1
	for id: int in state.units:
		if id not in [100, 200]:
			state.units[id].wounds = 0
	var shooter: Dictionary = state.units[100]
	shooter.keywords = ["INFANTRY"]
	shooter.position = Vector2(0.0, 0.0)
	shooter.elevation = 3.0
	shooter.sight_height = 1.3
	var target: Dictionary = state.units[200]
	target.keywords = ["INFANTRY"]
	target.position = Vector2(6.0, 0.0)
	target.elevation = 0.0
	target.sight_height = 1.3
	return state

func _test_plunging_fire() -> void:
	var state := _shooting_state()
	var details := Terrain.plunging_fire_details(state, 100, 2)
	check(bool(details.get("applies", false)), "Elevated attacker qualifies for Plunging Fire")
	check(details.has("reason") and details.has("attacker_elevation") and details.has("towering_within_12") and details.has("target_has_ground_model"), "Structured Plunging Fire details expose required keys")
	check(absf(float(details.attacker_elevation) - 3.0) < 0.001 and bool(details.target_has_ground_model), "Details report attacker elevation and ground target")
	# Wholly elevated target does not qualify.
	state.units[200].elevation = 3.0
	state.units[200].position = Vector2(2.0, 0.0)
	var no_ground := Terrain.plunging_fire_details(state, 100, 2)
	check(not bool(no_ground.get("applies", true)) and "ground level" in str(no_ground.get("reason", "")), "Wholly elevated target explains Plunging Fire non-application: %s" % str(no_ground))
	# TOWERING within 12" qualifies from ground; beyond 12" does not.
	state = _shooting_state()
	state.units[100].elevation = 0.0
	state.units[100].position = Vector2(-6.0, -6.0)
	state.units[100].keywords = ["TOWERING"]
	state.units[200].position = Vector2(-1.0, -6.0)
	var towering := Terrain.plunging_fire_details(state, 100, 2)
	check(bool(towering.get("applies", false)) and bool(towering.get("towering_within_12", false)), "TOWERING within 12 in qualifies from ground")
	state.units[200].position = Vector2(9.0, -6.0)
	var far := Terrain.plunging_fire_details(state, 100, 2)
	check(not bool(far.get("applies", true)) and "12" in str(far.get("reason", "")), "TOWERING beyond 12 in explains non-application: %s" % str(far))
	# AIRCRAFT exclusion.
	state = _shooting_state()
	state.units[100].keywords = ["AIRCRAFT", "FLY"]
	var aircraft_shooter := Terrain.plunging_fire_details(state, 100, 2)
	check(not bool(aircraft_shooter.get("applies", true)) and bool(aircraft_shooter.get("aircraft_excluded", false)), "AIRCRAFT attacker is excluded")
	state = _shooting_state()
	state.units[200].keywords = ["AIRCRAFT"]
	var aircraft_target := Terrain.plunging_fire_details(state, 100, 2)
	check(not bool(aircraft_target.get("applies", true)) and bool(aircraft_target.get("aircraft_excluded", false)), "AIRCRAFT target is excluded")
	# AttackPlan modifier attribution.
	state = _shooting_state()
	var preview := AttackPlan.preview_breakdown(state, 1, 2, "", false, true)
	check(str(preview.get("error", "missing")).is_empty(), "Elevated ranged preview prepares: %s" % str(preview.get("error", "")))
	if str(preview.get("error", "missing")).is_empty():
		var breakdown: Dictionary = preview.get("modifier_breakdown", {})
		var pf: Variant = breakdown.get("plunging_fire", {})
		check(pf is Dictionary and bool((pf as Dictionary).get("applies", false)), "AttackPlan breakdown attributes Plunging Fire")
		check(bool(preview.get("context", {}).get("plunging_fire", false)), "AttackPlan context marks plunging_fire")
	# Non-applied detail is also surfaced in the breakdown for explanation.
	state = _shooting_state()
	state.units[100].elevation = 0.0
	state.units[100].position = Vector2(-5.0, 0.0)
	state.units[200].position = Vector2(5.0, 0.0)
	var ground_preview := AttackPlan.preview_breakdown(state, 1, 2, "", false, true)
	if str(ground_preview.get("error", "missing")).is_empty():
		var gpf: Variant = ground_preview.get("modifier_breakdown", {}).get("plunging_fire", {})
		check(gpf is Dictionary and not bool((gpf as Dictionary).get("applies", true)) and not str((gpf as Dictionary).get("reason", "")).is_empty(), "AttackPlan breakdown explains why Plunging Fire did not apply")
	# Elevated cover check: shooter above a 1-inch barricade should not grant spurious cover.
	var cover_state := Combat.initial_state(Terrain.DEFAULT_LAYOUT)
	cover_state.phase = "shooting"
	for id: int in cover_state.units:
		if id not in [100, 200]:
			cover_state.units[id].wounds = 0
	cover_state.terrain.areas = [
		{"name": "Shooter deck", "category": "dense", "bounds": Rect2(-3.0, -2.0, 6.0, 4.0),
			"features": [], "surfaces": [{"id": "deck", "name": "Deck", "bounds": Rect2(-2.5, -1.5, 5.0, 3.0), "elevation": 3.0, "access_features": [], "requires_keywords": ["infantry"]}]},
		{"name": "Low wall", "category": "light", "bounds": Rect2(4.0, -3.0, 2.0, 6.0),
			"features": [{"bounds": Rect2(4.4, -3.0, 0.3, 6.0), "height": 1.0, "blocks_end": true}]},
	]
	cover_state.units[100].position = Vector2(0.0, 0.0)
	cover_state.units[100].elevation = 3.0
	cover_state.units[100].sight_height = 1.3
	cover_state.units[200].keywords = ["VEHICLE"]
	cover_state.units[200].position = Vector2(9.0, 0.0)
	cover_state.units[200].elevation = 0.0
	cover_state.units[200].facing = PI * 0.25
	cover_state.units[200].sight_height = 2.0
	BaseGeometry.apply_unit_base(cover_state.units[200], BaseGeometry.base_from_mm(0.0, ["VEHICLE"], false, Vector2(127.0, 81.28)))
	var elevated_sight := Terrain.pair(cover_state, 100, 200)
	check(bool(elevated_sight.get("visible", false)) and bool(elevated_sight.get("fully_visible", false)), "Elevated shooter over 1-inch barricade resolves fully visible in 3D")
	check(not Terrain.benefit_of_cover(cover_state, 100, 2), "Elevated shooter over 1-inch barricade does not grant spurious cover")
	# Snap Shooting still requires an unmodified 6 regardless of BS modifiers.
	var weapon := {"attacks": 1, "skill": 3, "strength": 4, "ap": 0, "damage": 1, "keywords": {}}
	var defender := {"toughness": 4, "save_target": 4, "wounds_per_model": 1, "remaining_wounds": [1]}
	var snap_rolls: Array[int] = [5]
	var snap_miss := Attacks.resolve(weapon, defender, {"snap_shooting": true, "plunging_fire": true}, func() -> int: return snap_rolls.pop_front() if not snap_rolls.is_empty() else 1)
	check(str(snap_miss.get("error", "")).is_empty() and int(snap_miss.get("hits", -1)) == 0, "Snap Shooting misses on unmodified 5 despite BS modifiers: %s" % str(snap_miss))
	var snap_hit_rolls: Array[int] = [6, 4, 1, 1]
	var snap_hit := Attacks.resolve(weapon, defender, {"snap_shooting": true, "plunging_fire": true}, func() -> int: return snap_hit_rolls.pop_front() if not snap_hit_rolls.is_empty() else 1)
	check(str(snap_hit.get("error", "")).is_empty() and int(snap_hit.get("hits", -1)) == 1, "Snap Shooting hits on unmodified 6: %s" % str(snap_hit))

func _test_sub_volumes() -> void:
	var resolved := BaseGeometry.resolve_profile_base("land-raider", {"keywords": ["VEHICLE"], "base_radius_inches": 1.0})
	check(resolved.get("sub_volumes", []) is Array and (resolved.sub_volumes as Array).size() >= 2, "Land Raider resolves deterministic chassis+turret sub_volumes")
	var model := {"base": resolved, "keywords": ["VEHICLE"], "position": Vector2(4.0, 1.0), "facing": PI * 0.5}
	var samples := BaseGeometry.visibility_sub_volume_points(model)
	check(samples.size() >= 10, "Sub-volume visibility sampler emits deterministic hull points")
	var heights: Dictionary = {}
	for sample: Dictionary in samples:
		heights[snappedf(float(sample.height_offset), 0.01)] = true
	check(heights.size() >= 2, "Sub-volume samples span chassis and turret heights")

func _test_custom_otmap_multistorey_roundtrip() -> void:
	var custom := BattlefieldMap.new_blank("Vertical Depot", "hammer-and-anvil", "none")
	custom.objects = [
		{"uid": "ruin-1", "catalog_id": "ruin-l-large", "position": [-10.0, 0.0], "rotation_deg": 0, "label": "Depot ruin", "visual_style": "imperial_stone", "surface_elevations": [3.0, 9.0]},
		{"uid": "bridge-1", "catalog_id": "catwalk-bridge-6x2", "position": [-3.5, 0.0], "rotation_deg": 0, "label": "Depot bridge", "visual_style": "forged_iron", "surface_elevations": [9.0]},
	]
	var validation := BattlefieldValidator.validate(custom)
	check(bool(validation.get("valid", false)), "Custom multi-storey .otmap validates: %s" % str(validation.get("errors", [])))
	var compiled: Dictionary = validation.get("compiled", {})
	var heights: Array[float] = []
	for area: Dictionary in compiled.get("areas", []):
		for surface: Dictionary in area.get("surfaces", []):
			heights.append(float(surface.get("elevation", 0.0)))
	heights.sort()
	check(heights == [3.0, 9.0, 9.0], "Per-object surface_elevations compile into rules geometry: %s" % str(heights))
	var hash_before := str(validation.get("rules_hash", ""))
	var changed := custom.duplicate(true)
	(changed.objects[0].surface_elevations as Array)[1] = 6.0
	var changed_validation := BattlefieldValidator.validate(changed)
	check(str(changed_validation.get("rules_hash", "")) != hash_before, "Changing platform height updates canonical rules_hash")
	var invalid := custom.duplicate(true)
	invalid.objects[0].surface_elevations = [3.0, 99.0]
	check(not bool(BattlefieldValidator.validate(invalid).get("valid", true)), "Out-of-range platform height fails validation")
	var library_dir := "user://vertical_depot_test_%d" % OS.get_process_id()
	var saved := BattlefieldLibrary.save_map(custom, library_dir)
	check(str(saved.get("error", "")).is_empty(), "Multi-storey map saves: %s" % str(saved.get("error", "")))
	var export_path := library_dir.path_join("vertical-depot.otmap")
	var exported := BattlefieldLibrary.export_otmap(custom, export_path)
	check(str(exported.get("error", "")).is_empty(), "Multi-storey map exports .otmap: %s" % str(exported.get("error", "")))
	var imported := BattlefieldLibrary.import_otmap(export_path, library_dir)
	check(str(imported.get("error", "")).is_empty(), "Exported .otmap imports cleanly: %s" % str(imported.get("error", "")))
	if str(imported.get("error", "")).is_empty():
		var loaded_map: Dictionary = imported.map
		check((loaded_map.objects[0].get("surface_elevations", []) as Array) == [3.0, 9.0], "Surface elevation overrides survive .otmap round-trip")
		check(str(imported.validation.get("rules_hash", "")) == hash_before, "Round-trip preserves canonical rules_hash")
	for entry: Dictionary in BattlefieldLibrary.list_maps(library_dir):
		BattlefieldLibrary.delete_map(str(entry.id), library_dir)
	var abs_dir := ProjectSettings.globalize_path(library_dir)
	if DirAccess.dir_exists_absolute(abs_dir):
		DirAccess.remove_absolute(abs_dir)

func run() -> void:
	_test_multi_waypoint_climbing()
	_test_floor_to_floor_and_connected_surfaces()
	_test_vertical_exemptions_and_pivot()
	_test_plunging_fire()
	_test_sub_volumes()
	_test_custom_otmap_multistorey_roundtrip()
	if failures == 0:
		print("VERTICAL CLIMBING AND HIGH GROUND: PASS")
	else:
		print("VERTICAL CLIMBING AND HIGH GROUND: FAIL (%d failures)" % failures)
	quit(1 if failures > 0 else 0)
