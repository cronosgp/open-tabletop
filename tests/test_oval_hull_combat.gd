extends SceneTree

const BaseGeometry = preload("res://scripts/edition_11/base_geometry.gd")
const ArmyCapabilities = preload("res://scripts/edition_11/army_capabilities.gd")
const Combat = preload("res://scripts/edition_11/combat_scenario.gd")
const Contact = preload("res://scripts/edition_11/contact_movement.gd")
const Deployment = preload("res://scripts/edition_11/deployment.gd")
const Terrain = preload("res://scripts/edition_11/terrain.gd")
const TransportRules = preload("res://scripts/edition_11/transport_rules.gd")
const BoardPrimitives = preload("res://scripts/ui/board_primitives.gd")
const TacticalGuides = preload("res://scripts/tactical_guides.gd")

var _failed := 0

func _initialize() -> void:
	_test_catalog_base_resolution_and_pivot_values()
	_test_movement_pivot_and_cancel_restoration()
	_test_axis_dependent_engagement_and_contact_pivot()
	_test_deployment_and_surface_orientation_fit()
	_test_disembark_wholly_within_oval_and_hull()
	_test_los_visibility_on_oriented_hull()
	_test_presentation_and_guides_smoke()
	if _failed > 0:
		push_error("OVAL HULL COMBAT: %d check(s) failed." % _failed)
		quit(1)
		return
	print("OVAL HULL COMBAT: PASS")
	quit(0)

func _check(cond: bool, label: String) -> void:
	if not cond:
		_failed += 1
		push_error("FAIL: " + label)

func _near(a: float, b: float, tol: float, label: String) -> void:
	if absf(a - b) > tol:
		_failed += 1
		push_error("FAIL %s: expected %.4f, got %.4f" % [label, b, a])

func _make_unit(id: int, owner: int, squad: int, pos: Vector2, base: Dictionary, keywords: Array, movement: int = 10, facing: float = 0.0) -> Dictionary:
	var u := {
		"id": id,
		"owner": owner,
		"squad": squad,
		"position": pos,
		"elevation": 0.0,
		"facing": facing,
		"movement": movement,
		"wounds": 4,
		"max_wounds": 4,
		"objective_control": 2,
		"leadership_target": 6,
		"keywords": keywords.duplicate(),
		"on_battlefield": true,
		"moved": false,
		"ranged_weapons": [],
		"melee_weapons": [],
		"defense": {"toughness": 5, "save_target": 3, "invulnerable_target": 0},
		"definition_id": "40kdc:11e:adeptus-astartes:test-unit-%d" % id,
	}
	BaseGeometry.apply_unit_base(u, base)
	return u

func _make_base_state(phase: String = "movement") -> Dictionary:
	return {
		"revision": 1,
		"round": 1,
		"turn": 1,
		"active": 1,
		"phase": phase,
		"test_winner": 0,
		"board_size": Vector2(60.0, 44.0),
		"terrain": {"id": Terrain.DEFAULT_LAYOUT, "areas": []},
		"deployment": {
			"zones": {
				1: Rect2(-30.0, -22.0, 18.0, 44.0),
				2: Rect2(12.0, -22.0, 18.0, 44.0),
			},
			"order": [1, 2],
			"index": 0,
			"placed": {},
			"committed": [],
			"complete": false,
		},
		"pending_move": {},
		"pending_contact": {},
		"pending_charge": {},
		"pending_attack": {},
		"pending_hazard": {},
		"pending_deadly_demise": {},
		"unit_abilities": {"implementation": "", "window": {}},
		"stratagems": {"implementation": "", "used": {}, "window": {}},
		"detachment_stratagems": {"implementation": "", "window": {}},
		"cp": {1: 2, 2: 2},
		"squads": {},
		"units": {},
		"events": [],
	}

func _test_catalog_base_resolution_and_pivot_values() -> void:
	var outrider := ArmyCapabilities.resolve("Space Marines", "40kdc:11e:adeptus-astartes:outrider-squad")
	_check(outrider.unit.base.shape == "oval", "Outrider Squad resolves as oval")
	_near(float(outrider.unit.base.pivot_inches), 1.0, 0.001, "Outrider Squad pivot is 1 inch")
	_check(outrider.unit.base.dimensions_source == "wahapedia_11e_exact", "Outrider uses exact Wahapedia dims")

	var stormtalon := ArmyCapabilities.resolve("Space Marines", "40kdc:11e:adeptus-astartes:stormtalon-gunship")
	_check(stormtalon.unit.base.shape == "oval", "Stormtalon resolves as oval")
	_near(float(stormtalon.unit.base.pivot_inches), 0.0, 0.001, "AIRCRAFT oval pivot is 0 inches")

	var spyder := ArmyCapabilities.resolve("Necrons", "40kdc:11e:necrons:canoptek-spyders")
	_check(spyder.unit.base.shape == "circle", "Canoptek Spyders resolves as circle")
	_check(bool(spyder.unit.base.get("flying_stem_or_hover_stand", false)), "Canoptek Spyders flags flying stem / hover stand")
	var monster_flyer := {"base": BaseGeometry.base_from_mm(60, ["MONSTER", "FLY"], true), "keywords": ["MONSTER", "FLY"]}
	_near(BaseGeometry.pivot_cost(monster_flyer, 0.0, 1.0), 0.0, 0.001, "MONSTER on round flying base pivot is 0 inches")
	var venom := ArmyCapabilities.resolve("Drukhari", "40kdc:11e:drukhari:venom")
	_check(venom.unit.base.shape == "circle" and bool(venom.unit.base.get("flying_stem_or_hover_stand", false)), "Venom resolves as flying base Vehicle")
	_near(float(venom.unit.base.pivot_inches), 2.0, 0.001, "Venom >32mm flying base Vehicle pivot is 2 inches")

	var raider := ArmyCapabilities.resolve("Space Marines", "40kdc:11e:adeptus-astartes:land-raider")
	_check(raider.unit.base.shape == "hull", "Land Raider resolves as curated hull proxy")
	_check(raider.unit.base.dimensions_source == "curated_hull_proxy", "Land Raider keeps curated_hull_proxy provenance")
	_near(float(raider.unit.base.pivot_inches), 2.0, 0.001, "Land Raider hull pivot is 2 inches")

	var intercessor := ArmyCapabilities.resolve("Space Marines", "40kdc:11e:adeptus-astartes:intercessor-squad")
	_check(intercessor.unit.base.shape == "circle", "Intercessors resolve as circle")
	_near(BaseGeometry.pivot_cost(intercessor.unit, 0.0, 1.0), 0.0, 0.001, "Standard circular infantry pivot is 0 inches")

func _test_movement_pivot_and_cancel_restoration() -> void:
	var state := _make_base_state("movement")
	var oval_base := BaseGeometry.base_from_mm([90, 52], ["MOUNTED"])
	var hull_base := BaseGeometry.base_from_mm(0.0, ["VEHICLE"], false, Vector2(170.0, 105.0), "curated_hull_proxy")
	var aircraft_base := BaseGeometry.base_from_mm([120, 92], ["VEHICLE", "AIRCRAFT", "FLY"])

	state.squads[1] = {"id": 1, "owner": 1, "name": "Outriders", "moved": false, "advanced": false, "fell_back": false, "action_locked": false}
	state.squads[2] = {"id": 2, "owner": 1, "name": "Raider", "moved": false, "advanced": false, "fell_back": false, "action_locked": false}
	state.squads[3] = {"id": 3, "owner": 1, "name": "Intercessors", "moved": false, "advanced": false, "fell_back": false, "action_locked": false}

	state.units[1] = _make_unit(1, 1, 1, Vector2(-10.0, -8.0), oval_base, ["MOUNTED"], 12, 0.0)
	state.units[2] = _make_unit(2, 1, 2, Vector2(-10.0, 4.0), hull_base, ["VEHICLE"], 10, 0.0)
	state.units[3] = _make_unit(3, 1, 3, Vector2(-18.0, 12.0), {"shape": "circle", "radius_inches": 32.0 / 50.8}, ["INFANTRY"], 6, 0.0)

	# 1) Outrider in-place pivot costs 1" once, then subsequent move + rotation costs 0" extra pivot.
	_check(Combat.begin_movement(state, 1, 1, "normal", state.revision).is_empty(), "Begin Outrider movement")
	var res := Combat.move_result(state, 1, 1, Vector2(-10.0, -8.0), state.revision, -1.0, PI * 0.5)
	_check(bool(res.get("valid", false)), "In-place oval pivot is valid: %s" % str(res.get("reason", "")))
	_near(Combat.movement_remaining(state, 1), 11.0, 0.001, "1\" pivot deducted from 12\" move")
	_near(float(state.units[1].facing), PI * 0.5, 0.001, "Facing updated after in-place pivot")

	var res2 := Combat.move_result(state, 1, 1, Vector2(-6.0, -8.0), state.revision, -1.0, PI)
	_check(bool(res2.get("valid", false)), "Second rotation in same move costs no additional pivot")
	_near(Combat.movement_remaining(state, 1), 7.0, 0.001, "Only 4\" translation spent on second step")

	# Cancelling movement restores facing AND clears pivoted tracking
	_check(Combat.finish_movement(state, 1, state.revision, true).is_empty(), "Cancel restores movement")
	_near(float(state.units[1].facing), 0.0, 0.001, "Cancel movement restores original facing")
	_check(state.units[1].position.is_equal_approx(Vector2(-10.0, -8.0)), "Cancel movement restores origin position")

	# 2) Vehicle hull 2" pivot cannot exceed remaining movement
	_check(Combat.begin_movement(state, 1, 2, "normal", state.revision).is_empty(), "Begin Land Raider movement")
	var too_far := Combat.validate_move_result(state, 1, 2, Vector2(-1.5, 4.0), state.revision, -1.0, PI * 0.5)
	_check(not bool(too_far.get("valid", true)), "8.5\" + 2\" pivot exceeds 10\" allowance")
	_check("pivot" in str(too_far.get("reason", "")), "Error explains pivot fee contribution")
	var exact_fit := Combat.move_result(state, 1, 2, Vector2(-2.0, 4.0), state.revision, -1.0, PI * 0.5)
	_check(bool(exact_fit.get("valid", false)), "8.0\" + 2\" pivot fits 10\" allowance exactly")
	_near(Combat.movement_remaining(state, 2), 0.0, 0.001, "Remaining allowance is 0 after 8\" + 2\" pivot")
	_check(Combat.finish_movement(state, 1, state.revision, false).is_empty(), "Confirm Land Raider move")

	# 3) Circular infantry rotates cleanly for 0" pivot + Aircraft footprint itself has 0" pivot
	_near(BaseGeometry.pivot_cost({"base": aircraft_base, "keywords": ["VEHICLE", "AIRCRAFT", "FLY"]}, 0.0, PI * 0.25), 0.0, 0.001, "Aircraft footprint pivot costs 0\"")
	_check(Combat.begin_movement(state, 1, 3, "normal", state.revision).is_empty(), "Begin circular Infantry movement")
	var inf_res := Combat.move_result(state, 1, 3, Vector2(-18.0, 12.0), state.revision, -1.0, PI * 0.25)
	_check(bool(inf_res.get("valid", false)), "Circular pivot allowed")
	_near(Combat.movement_remaining(state, 3), 6.0, 0.001, "Circular base pivot costs 0\"")

func _test_axis_dependent_engagement_and_contact_pivot() -> void:
	var state := _make_base_state("fight")
	state.fight_step = "pile_in"
	var oval_base := BaseGeometry.base_from_mm([90, 52], ["MOUNTED"]) # hl ~ 1.7717", hw ~ 1.0236"
	var circle_base := {"shape": "circle", "radius_inches": 32.0 / 50.8} # ~0.6299"
	state.squads[1] = {"id": 1, "owner": 1, "name": "Outriders", "moved": false, "advanced": false, "fell_back": false, "fought": false, "charged": false, "was_engaged": false, "fight_eligible": true}
	state.squads[2] = {"id": 2, "owner": 2, "name": "Intercessors", "moved": false, "advanced": false, "fell_back": false, "fought": false, "charged": false, "was_engaged": false, "fight_eligible": true}

	# Center separation 4.2" -> along major axis gap = 4.2 - 1.7717 - 0.6299 = 1.7984" (<= 2.0", engaged!)
	# Along minor axis gap = 4.2 - 1.0236 - 0.6299 = 2.5465" (> 2.0", not engaged!)
	state.units[1] = _make_unit(1, 1, 1, Vector2(0.0, 0.0), oval_base, ["MOUNTED"], 12, 0.0)
	state.units[2] = _make_unit(2, 2, 2, Vector2(4.2, 0.0), circle_base, ["INFANTRY"], 6, PI)

	_check(Contact.within_engagement(state.units[1], state.units[2]), "Oval engaged along major axis at 4.2\" center distance")
	state.units[1].facing = PI * 0.5
	_check(not Contact.within_engagement(state.units[1], state.units[2]), "Oval NOT engaged when broadside (minor axis) faces enemy at 4.2\"")
	state.squads[1].charged = true

	# Stage contact move (pile-in) turning from broadside (PI/2) back to nose-on (0.0), paying 1" pivot of 3" pile-in
	var pile_err := Combat.begin_contact_move(state, 1, 1, "pile_in", state.revision, [2])
	_check(pile_err.is_empty(), "Begin Outrider pile-in: %s" % pile_err)
	var contact_res := Combat.stage_contact_move_result(state, 1, 1, Vector2(0.5, 0.0), state.revision, -1.0, 0.0)
	_check(bool(contact_res.get("valid", false)), "Contact move with pivot valid: %s" % str(contact_res.get("reason", "")))
	_near(Combat.ContactActions.remaining(state, 1), 1.5, 0.001, "0.5\" move + 1\" pivot leaves 1.5\" of 3\" pile-in")
	_check(Combat.finish_contact_move(state, 1, state.revision, true).is_empty(), "Cancel contact move restores facing")
	_near(float(state.units[1].facing), PI * 0.5, 0.001, "Cancelled contact move restores pre-contact facing")

func _test_deployment_and_surface_orientation_fit() -> void:
	var state := _make_base_state("deployment")
	# Custom tight floor on terrain matching Outrider width along X or Y: 4.0" wide in X, 2.4" tall in Y
	state.terrain = {
		"id": "custom-test",
		"areas": [{
			"name": "Narrow ruin",
			"category": "dense",
			"bounds": Rect2(-22.0, -1.2, 4.0, 2.4),
			"features": [],
			"surfaces": [{"id": "narrow-floor", "name": "Narrow floor", "bounds": Rect2(-22.0, -1.2, 4.0, 2.4), "elevation": 5.0}],
		}],
	}
	var hull_base := BaseGeometry.base_from_mm(0.0, ["VEHICLE"], false, Vector2(180.0, 90.0), "curated_hull_proxy") # ~7.09" x 3.54"
	state.squads[1] = {"id": 1, "owner": 1, "name": "Tank", "moved": false, "advanced": false, "fell_back": false}
	# Deployment zone 1: x in [-30, -12], y in [-22, 22]
	# Placing at x = -14.0 (2.0" from right edge of deployment zone x=-12):
	# Along X (facing=0): half_length ~ 3.54" -> protrudes outside x=-12 -> REJECTED!
	# Rotated 90 deg (facing=PI/2): half_width ~ 1.77" -> stays inside x=-12 -> ACCEPTED!
	state.units[1] = _make_unit(1, 1, 1, Vector2(-14.0, 5.0), hull_base, ["VEHICLE"], 10, 0.0)
	var err_horizontal := Deployment.position_error(state, 1, Vector2(-14.0, 5.0), 0.0)
	_check(not err_horizontal.is_empty(), "Hull oriented horizontally overflows deployment zone edge at x=-14")
	var err_rotated := Deployment.position_error(state, 1, Vector2(-14.0, 5.0), PI * 0.5)
	_check(err_rotated.is_empty(), "Hull rotated 90 deg fits inside deployment zone at x=-14: %s" % err_rotated)
	_check(Deployment.place(state, 1, 1, Vector2(-14.0, 5.0), state.revision, PI * 0.5).is_empty(), "Deployment place persists rotated facing")
	_near(float(state.units[1].facing), PI * 0.5, 0.001, "Deployed model keeps rotated facing")

	# Upper floor fit check via Terrain.fits_surface (Outrider 3.54" x 2.05" on 4.0" x 2.4" upper floor)
	var oval_base := BaseGeometry.base_from_mm([90, 52], ["MOUNTED"])
	var bike := _make_unit(2, 1, 1, Vector2(-20.0, 0.0), oval_base, ["MOUNTED"], 12, 0.0)
	var floor_rect := Rect2(-22.0, -1.2, 4.0, 2.4)
	_check(BaseGeometry.fits_inside_rect(bike, floor_rect, 0.001), "Oval aligned with narrow floor fits inside")
	_check(not BaseGeometry.fits_inside_rect(bike, floor_rect, 0.001, null, PI * 0.5), "Oval rotated perpendicular overflows narrow floor")

func _test_disembark_wholly_within_oval_and_hull() -> void:
	var transport_base := BaseGeometry.base_from_mm(100, ["VEHICLE", "FLY", "TRANSPORT"], true) # r ~ 1.9685"
	var oval_base := BaseGeometry.base_from_mm([90, 52], ["MOUNTED"]) # length 3.54"
	var transport := _make_unit(1, 1, 1, Vector2(0.0, 0.0), transport_base, ["VEHICLE", "FLY", "TRANSPORT"], 12, 0.0)
	# Passenger center at (3.90, 0.0): nearest edge <= 3",
	# radially farthest edge = 3.90 + 1.7717 - 1.9685 = 3.703" > 3.0" (NOT wholly within 3")!
	var passenger_far := _make_unit(2, 1, 2, Vector2(3.90, 0.0), oval_base, ["MOUNTED"], 12, 0.0)
	_check(BaseGeometry.edge_distance(passenger_far, transport) <= 3.0, "Edge distance is within 3\"")
	_check(not BaseGeometry.wholly_within_distance(passenger_far, transport, 3.0, 0.001), "Oval oriented radially at 3.90\" is NOT wholly within 3\"")
	# Rotate same center perpendicular (facing = PI/2): farthest edge = 3.90 + 1.0236 - 1.9685 = 2.955" <= 3.0"!
	var passenger_tangent := _make_unit(3, 1, 2, Vector2(3.90, 0.0), oval_base, ["MOUNTED"], 12, PI * 0.5)
	_check(BaseGeometry.wholly_within_distance(passenger_tangent, transport, 3.0, 0.001), "Oval rotated tangentially at 3.90\" IS wholly within 3\"")

func _test_los_visibility_on_oriented_hull() -> void:
	var state := _make_base_state("shooting")
	# Vertical thin wall blocking x in [-0.2, 0.2], y in [-3.0, 3.0], height 10"
	state.terrain = {
		"id": "custom-los",
		"areas": [{
			"name": "Ruin wall",
			"category": "dense",
			"bounds": Rect2(-0.5, -2.2, 1.0, 4.4),
			"features": [{"bounds": Rect2(-0.2, -2.2, 0.4, 4.4), "height": 5.0, "blocks_end": true}],
		}],
	}
	state.squads[1] = {"id": 1, "owner": 1, "name": "Shooter"}
	state.squads[2] = {"id": 2, "owner": 2, "name": "Tank"}
	var inf_base := {"shape": "circle", "radius_inches": 32.0 / 50.8}
	var hull_base := BaseGeometry.base_from_mm(0.0, ["VEHICLE"], false, Vector2(180.0, 90.0), "curated_hull_proxy") # half_len ~ 3.54", half_width ~ 1.77"
	state.units[1] = _make_unit(1, 1, 1, Vector2(-8.0, 0.0), inf_base, ["INFANTRY"], 6, 0.0)
	# Tank center at (4.5, 0.0):
	# Oriented along X (width Y = ±1.77"): entire hull sits behind y in [-2.2, 2.2] ruin shadow -> blocked!
	# Oriented along Y (facing = PI/2, extent Y = ±3.54"): corners at y=±3.54 clear y=±2.2 completely -> visible!
	state.units[2] = _make_unit(2, 2, 2, Vector2(4.5, 0.0), hull_base, ["VEHICLE"], 10, 0.0)
	var pair_blocked := Terrain.pair(state, 1, 2)
	_check(not bool(pair_blocked.get("visible", true)), "Tank tucked lengthwise behind ruin wall is hidden from LOS")
	state.units[2].facing = PI * 0.5
	var pair_visible := Terrain.pair(state, 1, 2)
	_check(bool(pair_visible.get("visible", false)), "Tank rotated 90 deg exposes hull corners past ruin wall for LOS")

func _test_presentation_and_guides_smoke() -> void:
	var mesh := BoardPrimitives.oval_base_mesh(1.77, 1.02, 1.2)
	_check(mesh != null and mesh.get_surface_count() > 0, "oval_base_mesh generates valid ArrayMesh")
	var guides := TacticalGuides.new()
	var state := _make_base_state("movement")
	var oval_base := BaseGeometry.base_from_mm([90, 52], ["MOUNTED"])
	state.squads[1] = {"id": 1, "owner": 1, "name": "Outriders", "moved": false, "advanced": false, "fell_back": false, "action_locked": false}
	state.units[1] = _make_unit(1, 1, 1, Vector2(-10.0, 0.0), oval_base, ["MOUNTED"], 12, 0.0)
	guides.rebuild(state, 1, true, 1)
	guides.preview(state, 1, true, 1, Vector2(-7.0, 0.0), -1.0, PI * 0.25)
	_check(guides.hover_valid, "TacticalGuides accepts valid rotated oval preview: %s" % guides.hover_caption)
	_check("pivot" in guides.hover_caption, "TacticalGuides hover caption notes pivot fee")
	guides.free()
