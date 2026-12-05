extends SceneTree

const BaseGeometry = preload("res://scripts/edition_11/base_geometry.gd")

var _failed := 0

func _initialize() -> void:
	_test_footprint_normalization_and_pivot()
	_test_circle_and_oval_distances()
	_test_hull_distances_and_rotation()
	_test_rect_fit_and_overlap()
	_test_swept_translation_and_pivot()
	_test_visibility_samples_and_cover_hull()
	if _failed > 0:
		push_error("BASE GEOMETRY: %d check(s) failed." % _failed)
		quit(1)
		return
	print("BASE GEOMETRY: PASS")
	quit(0)

func _check(cond: bool, label: String) -> void:
	if not cond:
		_failed += 1
		push_error("FAIL: " + label)

func _near(a: float, b: float, tol: float, label: String) -> void:
	if absf(a - b) > tol:
		_failed += 1
		push_error("FAIL %s: expected %.5f, got %.5f" % [label, b, a])

func _test_footprint_normalization_and_pivot() -> void:
	var legacy := {"position": Vector2(1.0, 2.0), "radius": 0.7874}
	var fp := BaseGeometry.footprint(legacy)
	_check(fp.shape == "circle", "legacy dict normalizes to circle")
	_near(fp.radius_inches, 0.7874, 0.0001, "legacy radius preserved")
	_check(BaseGeometry.is_circular(legacy), "legacy is circular")
	_near(BaseGeometry.pivot_cost(legacy, 0.0, PI * 0.5), 0.0, 0.0001, "circular base pivot is 0")

	var outrider_base := BaseGeometry.base_from_mm([90, 52], ["MOUNTED"])
	var outrider := {"position": Vector2.ZERO, "facing": 0.0, "keywords": ["MOUNTED"], "base": outrider_base, "radius": outrider_base.radius_inches}
	_check(outrider_base.shape == "oval", "90x52 parses to oval")
	_near(outrider_base.half_length_inches, 45.0 / 25.4, 0.0001, "outrider half_length")
	_near(outrider_base.half_width_inches, 26.0 / 25.4, 0.0001, "outrider half_width")
	_near(BaseGeometry.pivot_cost(outrider, 0.0, 0.0), 0.0, 0.0001, "no rotation costs 0 pivot")
	_near(BaseGeometry.pivot_cost(outrider, 0.0, 0.5), 1.0, 0.0001, "non-vehicle oval pivot is 1 inch")

	var knight_base := BaseGeometry.base_from_mm("170 x 109mm", ["VEHICLE"])
	var knight := {"position": Vector2.ZERO, "facing": 0.0, "keywords": ["VEHICLE"], "base": knight_base, "radius": knight_base.radius_inches}
	_near(BaseGeometry.pivot_cost(knight, 0.0, 1.0), 2.0, 0.0001, "vehicle oval pivot is 2 inches")

	var aircraft_base := BaseGeometry.base_from_mm([120, 92], ["VEHICLE", "AIRCRAFT", "FLY"])
	var aircraft := {"position": Vector2.ZERO, "facing": 0.0, "keywords": ["VEHICLE", "AIRCRAFT", "FLY"], "base": aircraft_base, "radius": aircraft_base.radius_inches}
	_near(BaseGeometry.pivot_cost(aircraft, 0.0, 1.0), 0.0, 0.0001, "aircraft pivot is 0")

	var skimmer_base := BaseGeometry.base_from_mm(60, ["VEHICLE", "FLY"], true)
	var skimmer := {"position": Vector2.ZERO, "facing": 0.0, "keywords": ["VEHICLE", "FLY"], "base": skimmer_base}
	_near(BaseGeometry.pivot_cost(skimmer, 0.0, 1.0), 2.0, 0.0001, "60mm flying base vehicle pivot is 2 inches")

func _test_circle_and_oval_distances() -> void:
	# 90 x 52 mm oval: half_length ~ 1.77165", half_width ~ 1.02362"
	var oval_base := BaseGeometry.base_from_mm([90, 52], ["MOUNTED"])
	var a := {"position": Vector2(0.0, 0.0), "facing": 0.0, "base": oval_base, "radius": oval_base.radius_inches}
	var c := {"position": Vector2(3.0, 0.0), "radius": 0.5}
	# Along major axis (+X): edge at 1.77165, circle edge at 2.5 => gap = 0.72835
	_near(BaseGeometry.edge_distance(a, c), 3.0 - 0.5 - (45.0 / 25.4), 0.001, "oval-circle major axis distance")
	# Rotate oval 90 deg so minor axis points +X: edge at 1.02362, circle edge at 2.5 => gap = 1.47638
	a.facing = PI * 0.5
	_near(BaseGeometry.edge_distance(a, c), 3.0 - 0.5 - (26.0 / 25.4), 0.001, "oval-circle minor axis distance")

	# Two identical ovals side-by-side at 0 deg: center distance 2.5 along Y -> gap = 2.5 - 2*half_width
	var b := {"position": Vector2(0.0, 2.5), "facing": 0.0, "base": oval_base, "radius": oval_base.radius_inches}
	a.facing = 0.0
	_near(BaseGeometry.edge_distance(a, b), 2.5 - 52.0 / 25.4, 0.002, "oval-oval parallel distance")
	_check(not BaseGeometry.overlaps(a, b), "parallel ovals separated by gap do not overlap")
	# Touching exactly at 52/25.4 should NOT overlap (EPSILON margin)
	b.position = Vector2(0.0, 52.0 / 25.4)
	_check(not BaseGeometry.overlaps(a, b), "touching ovals do not overlap")
	# Intersecting by 0.05" SHOULD overlap
	b.position = Vector2(0.0, 52.0 / 25.4 - 0.05)
	_check(BaseGeometry.overlaps(a, b), "intersecting ovals overlap")

	# Oval vs Hull at non-axis-aligned angles
	var hull_base := {"shape": "hull", "half_length_inches": 2.0, "half_width_inches": 1.0, "radius_inches": sqrt(5.0)}
	var h := {"position": Vector2(4.0, 0.0), "facing": 0.0, "base": hull_base, "radius": hull_base.radius_inches}
	a.facing = PI * 0.25
	var d_oh := BaseGeometry.edge_distance(a, h)
	var expected_aabb := BaseGeometry.aabb_half_extents(a)
	_near(d_oh, 4.0 - 2.0 - expected_aabb.x, 0.002, "45-deg oval vs axis-aligned hull distance")
	_check(not BaseGeometry.overlaps(a, h), "separated 45-deg oval and hull do not overlap")
	h.position = Vector2(2.0 + expected_aabb.x - 0.05, 0.0)
	_check(BaseGeometry.overlaps(a, h), "touching-inside 45-deg oval and hull overlap")

func _test_hull_distances_and_rotation() -> void:
	# 4" x 2" hull (half_length = 2.0, half_width = 1.0)
	var hull_base := {"shape": "hull", "half_length_inches": 2.0, "half_width_inches": 1.0, "radius_inches": sqrt(5.0), "pivot_inches": 2.0}
	var h1 := {"position": Vector2(0.0, 0.0), "facing": 0.0, "base": hull_base, "radius": hull_base.radius_inches}
	var h2 := {"position": Vector2(5.0, 0.0), "facing": 0.0, "base": hull_base, "radius": hull_base.radius_inches}
	_near(BaseGeometry.edge_distance(h1, h2), 1.0, 0.001, "axis-aligned hull-hull distance")
	# Rotate h2 by 90 deg: now its half_width (1.0) faces h1's half_length (2.0), gap = 5 - 2 - 1 = 2.0
	h2.facing = PI * 0.5
	_near(BaseGeometry.edge_distance(h1, h2), 2.0, 0.001, "90-deg rotated hull-hull distance")
	# Rotate h1 by 45 deg: local circle center is (2*sqrt(2), -2*sqrt(2)), box is [-2,2]x[-1,1]
	# Closest point in local frame is (2, -1); distance minus r=0.5 is sqrt((2*sqrt(2)-2)^2 + (2*sqrt(2)-1)^2) - 0.5
	h1.facing = PI * 0.25
	var c := {"position": Vector2(4.0, 0.0), "radius": 0.5}
	var expected_45 := Vector2(2.0 * sqrt(2.0) - 2.0, 2.0 * sqrt(2.0) - 1.0).length() - 0.5
	_near(BaseGeometry.edge_distance(h1, c), expected_45, 0.002, "45-deg hull-circle corner distance")

func _test_rect_fit_and_overlap() -> void:
	var hull_base := {"shape": "hull", "half_length_inches": 2.0, "half_width_inches": 1.0, "radius_inches": sqrt(5.0)}
	var zone := Rect2(-5.0, -5.0, 10.0, 10.0)
	var h := {"position": Vector2(3.5, 0.0), "facing": 0.0, "base": hull_base, "radius": hull_base.radius_inches}
	# Right edge at 3.5 + 2.0 = 5.5 > 5.0 -> does NOT fit at 0 deg
	_check(not BaseGeometry.fits_inside_rect(h, zone), "hull at 0 deg overhangs rect")
	# Rotate 90 deg: right edge at 3.5 + 1.0 = 4.5 <= 5.0 -> FITS!
	h.facing = PI * 0.5
	_check(BaseGeometry.fits_inside_rect(h, zone), "hull rotated 90 deg fits rect")

	var wall := Rect2(2.0, -1.0, 0.25, 2.0)
	h.position = Vector2(0.5, 0.0)
	h.facing = 0.0 # extends to x = 2.5 -> overlaps wall [2.0, 2.25]
	_check(BaseGeometry.overlaps_rect(h, wall), "hull overlaps wall along length")
	h.facing = PI * 0.5 # extends to x = 1.5 -> clear of wall [2.0, 2.25]
	_check(not BaseGeometry.overlaps_rect(h, wall), "rotated hull clears wall")

func _test_swept_translation_and_pivot() -> void:
	var hull_base := {"shape": "hull", "half_length_inches": 2.0, "half_width_inches": 1.0, "radius_inches": sqrt(5.0)}
	var mover := {"position": Vector2(-5.0, 0.0), "facing": 0.0, "base": hull_base, "radius": hull_base.radius_inches}
	var pillar := Rect2(-0.5, 1.5, 1.0, 1.0) # y in [1.5, 2.5], mover at facing=0 has y in [-1, 1] -> clear!
	_check(not BaseGeometry.swept_overlaps_rect(mover, Vector2(5.0, 0.0), 0.0, pillar), "narrow side passes below pillar")
	var pillar_mid := Rect2(-0.5, -0.5, 1.0, 1.0)
	_check(BaseGeometry.swept_overlaps_rect(mover, Vector2(5.0, 0.0), 0.0, pillar_mid), "swept hull hits central pillar")
	var blocker := {"position": Vector2(0.0, 1.5), "radius": 0.6} # y bottom = 0.9 < mover top 1.0 -> overlaps!
	_check(BaseGeometry.swept_overlaps_model(mover, Vector2(5.0, 0.0), 0.0, blocker), "swept hull hits circle slightly overlapping corridor")
	mover.facing = PI * 0.5 # wait: if rotated 90 deg at start, half_width along Y is 2.0; at 0 deg half_width along Y is 1.0
	blocker.position = Vector2(0.0, 1.7) # y bottom = 1.1 > 1.0 -> clear at facing 0!
	mover.facing = 0.0
	_check(not BaseGeometry.swept_overlaps_model(mover, Vector2(5.0, 0.0), 0.0, blocker), "swept hull clears circle outside width")

func _test_visibility_samples_and_cover_hull() -> void:
	var hull_base := {"shape": "hull", "half_length_inches": 2.0, "half_width_inches": 1.0, "radius_inches": sqrt(5.0)}
	var target := {"position": Vector2(10.0, 0.0), "facing": 0.0, "base": hull_base, "radius": hull_base.radius_inches}
	var obs := Vector2(0.0, 0.0)
	var wall_between := Rect2(5.0, -0.5, 0.3, 1.0)
	var wall_side := Rect2(5.0, 2.0, 0.3, 1.0)
	_check(BaseGeometry.hull_hits_rect(obs, target, wall_between), "cover hull detects wall between observer and target")
	_check(not BaseGeometry.hull_hits_rect(obs, target, wall_side), "cover hull ignores distant wall")
