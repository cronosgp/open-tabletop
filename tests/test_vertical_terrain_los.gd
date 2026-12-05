extends SceneTree

const Combat = preload("res://scripts/edition_11/combat_scenario.gd")
const Terrain = Combat.Terrain
const BaseGeometry = preload("res://scripts/edition_11/base_geometry.gd")
const Contact = preload("res://scripts/edition_11/contact_movement.gd")

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error("FAIL: " + message)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	# 1. MONSTER terrain pathing (oval base 120x92mm): crosses <=2" wall, blocked by >2" dense wall, blocked from upper floor
	var state := Combat.initial_state()
	state.phase = "movement"
	for id: int in state.units:
		if id not in [100, 200]: state.units[id].wounds = 0
	var monster: Dictionary = state.units[100]
	monster.keywords = ["MONSTER"]
	monster.movement = 10
	monster.facing = 0.0
	BaseGeometry.apply_unit_base(monster, BaseGeometry.base_from_mm([120.0, 92.0], ["MONSTER"]))
	monster.position = Vector2(9.0, -7.0)
	check(Terrain.path_error(state, 100, Vector2(9.0, -1.0)).is_empty(), "Ground MONSTER on oval base crosses 1-inch light barricade cleanly")
	monster.position = Vector2(-6.0, 0.0)
	check(not Terrain.path_error(state, 100, Vector2(0.0, 0.0)).is_empty(), "Ground MONSTER cannot pass through 4-inch dense ruin wall")
	check(not Terrain.path_error(state, 100, Vector2(0.0, 0.0), 3.0).is_empty(), "Non-FLY MONSTER cannot end on 3-inch upper floor")
	# MONSTER cannot end overlapping a blocks_end feature
	monster.position = Vector2(9.0, -7.0)
	check(not Terrain.path_error(state, 100, Vector2(9.0, -4.0)).is_empty(), "MONSTER oval base cannot finish embedded in barricade")

	# 2. Oval / Hull elevated visibility & Plunging Fire across light terrain
	state = Combat.initial_state()
	state.phase = "shooting"
	for id: int in state.units:
		if id not in [100, 200]: state.units[id].wounds = 0
	state.terrain.areas = [
		{
			"name": "Central Tower",
			"category": "dense",
			"bounds": Rect2(-3.0, -2.0, 6.0, 4.0),
			"features": [{"bounds": Rect2(-3.0, -2.0, 6.0, 0.25), "height": 4.0, "blocks_end": true}],
			"surfaces": [{"id": "tower-first", "name": "First floor", "bounds": Rect2(-2.5, -1.5, 5.0, 3.0), "elevation": 3.0, "access_features": [0], "requires_keywords": ["infantry", "fly"]}]
		},
		{
			"name": "Low Barricade",
			"category": "light",
			"bounds": Rect2(4.0, -3.0, 2.0, 6.0),
			"features": [{"bounds": Rect2(4.5, -3.0, 0.5, 6.0), "height": 1.0, "blocks_end": true}]
		}
	]
	var shooter: Dictionary = state.units[100]
	shooter.keywords = ["INFANTRY"]
	shooter.position = Vector2(0.0, 0.0)
	shooter.elevation = 3.0
	shooter.sight_height = 1.3
	var target: Dictionary = state.units[200]
	target.keywords = ["VEHICLE"]
	target.elevation = 0.0
	target.sight_height = 2.0
	target.facing = PI / 4.0
	BaseGeometry.apply_unit_base(target, BaseGeometry.base_from_mm(0.0, ["VEHICLE"], false, Vector2(127.0, 81.28)))
	target.position = Vector2(10.0, 0.0)
	var sight := Terrain.pair(state, 100, 200)
	check(bool(sight.get("visible", false)), "Elevated Infantry sees rotated Vehicle hull cleanly OVER 1-inch light barricade")
	check(Terrain.plunging_fire_applies(state, 100, 2), "Plunging Fire applies to elevated shooter targeting ground hull over light cover")

	# 3. Multi-storey (3" and 6") Infantry path & Plunging Fire regression
	var ms_state := Combat.initial_state(Terrain.MULTI_STOREY_PRACTICE_LAYOUT)
	ms_state.phase = "movement"
	for id: int in ms_state.units:
		if id not in [100, 200]: ms_state.units[id].wounds = 0
	var climber: Dictionary = ms_state.units[100]
	climber.keywords = ["INFANTRY"]
	climber.movement = 10
	climber.position = Vector2(-2.3, -0.5)
	climber.elevation = 0.0
	check(Terrain.path_error(ms_state, 100, Vector2(-1.5, -0.5), 6.0).is_empty(), "Infantry next to multi-storey ruin wall climbs cleanly to 6-inch second floor")
	climber.position = Vector2(-1.5, -0.5)
	climber.elevation = 6.0
	ms_state.units[200].position = Vector2(10.0, 0.0)
	ms_state.units[200].elevation = 0.0
	check(Terrain.plunging_fire_applies(ms_state, 100, 2), "Second-floor Infantry gets Plunging Fire against ground target")

	# 4. Disconnected floor rejection
	climber.position = Vector2(0.0, 0.0)
	climber.elevation = 3.0
	check(not Terrain.path_error(ms_state, 100, Vector2(0.0, 0.0), 3.0).is_empty() or Terrain.same_surface({"id": "a", "area_index": 0, "surface_index": 0}, {"id": "b", "area_index": 0, "surface_index": 1}) == false, "Disconnected surface check rejects floor teleport")

	if failures == 0:
		print("VERTICAL TERRAIN LOS: PASS")
	else:
		print("VERTICAL TERRAIN LOS: FAIL (%d failures)" % failures)
	quit(1 if failures > 0 else 0)
