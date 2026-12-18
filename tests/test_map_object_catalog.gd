extends SceneTree

const Catalog = preload("res://scripts/edition_11/map_object_catalog.gd")
const BattlefieldMap = preload("res://scripts/edition_11/battlefield_map.gd")

var failures := 0

func check(ok: bool, msg: String) -> void:
	if not ok:
		push_error("FAIL: " + msg)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var entries := Catalog.all_entries()
	check(entries.size() >= 25, "Catalog loads at least 25 reusable map objects")
	for new_id: String in ["munitorum-container-5x2_5", "crater-field-6x4", "gothic-archway-6x4", "promethium-silos-6x4"]:
		check(Catalog.has_entry(new_id), "Catalog includes new aesthetic piece '%s'" % new_id)
		var new_compiled := Catalog.compile_placement({"uid": "chk-" + new_id, "catalog_id": new_id, "position": [0, 0], "rotation_deg": 45, "visual_style": "sector_mechanicus"})
		check(str(new_compiled.get("error", "")).is_empty(), "New piece '%s' compiles cleanly at 45 deg" % new_id)
		check(not (new_compiled.area as Dictionary).has("visual_style"), "Compiled area for '%s' excludes visual_style" % new_id)
	check(Catalog.entries_by_group("ruins").size() >= 5, "Catalog provides >= 5 ruins")
	check(Catalog.entries_by_group("barricades").size() >= 3, "Catalog provides >= 3 barricades")
	check(Catalog.entries_by_group("wreckage").size() >= 3, "Catalog provides >= 3 wreckage/rubble objects")
	check(Catalog.entries_by_group("objectives").size() >= 1, "Catalog provides >= 1 objective object")

	# Verify 90-degree incremental rotation composition returns exact identity after 4 steps.
	var sample := Rect2(-3.5, -2.5, 5.5, 0.35)
	var r90 := Catalog.rotate_local_rect(sample, 90)
	var r180 := Catalog.rotate_local_rect(sample, 180)
	var r270 := Catalog.rotate_local_rect(sample, 270)
	var r360 := Catalog.rotate_local_rect(r270, 90)
	check(r90.is_equal_approx(Rect2(2.15, -3.5, 0.35, 5.5)), "90-degree rotation transforms North wall to East wall")
	check(r180.is_equal_approx(Rect2(-2.0, 2.15, 5.5, 0.35)), "180-degree rotation transforms North wall to South wall")
	check(r270.is_equal_approx(Rect2(-2.5, -2.0, 0.35, 5.5)), "270-degree rotation transforms North wall to West wall")
	check(r360.is_equal_approx(sample), "Four 90-degree rotations return exact original rect")

	# Verify strict separation between gameplay area and decorative visual_props.
	var compiled := Catalog.compile_placement({
		"uid": "ruin-test",
		"catalog_id": "ruin-l-medium",
		"position": [10.0, -5.0],
		"rotation_deg": 90,
		"label": "East Fortress",
		"visual_style": "forged_iron",
	})
	check(str(compiled.get("error", "")).is_empty(), "Valid placement compiles cleanly")
	var area: Dictionary = compiled.area
	check(not area.has("visual_props") and not area.has("visual_style"), "Compiled gameplay area excludes visual_props and visual_style")
	check(area.bounds.is_equal_approx(Rect2(7.5, -8.5, 5.0, 7.0)), "90-deg 7x5 ruin swaps footprint to 5x7 centered at (10,-5)")
	check(area.surfaces.size() == 1 and absf(float(area.surfaces[0].elevation) - 3.0) < 0.01, "Compiled area includes 3-inch first-floor surface")
	var props: Array = compiled.visual_props
	check(props.size() >= 3, "Compiled placement emits decorative visual_props")
	for prop: Dictionary in props:
		check(prop.get("affects_rules", true) == false, "Every compiled visual_prop enforces affects_rules=false")

	check(not str(Catalog.compile_placement({"uid": "bad", "catalog_id": "missing-id", "position": [0, 0], "rotation_deg": 0}).error).is_empty(), "Unknown catalog_id fails closed")
	# Arbitrary-angle rotations are accepted and normalized into [0, 360) at 0.5-degree precision.
	var angled := Catalog.compile_placement({"uid": "angled", "catalog_id": "ruin-l-medium", "position": [0, 0], "rotation_deg": 30})
	check(str(angled.get("error", "")).is_empty(), "Arbitrary 30-degree rotation compiles cleanly")
	if str(angled.get("error", "")).is_empty():
		check(absf(float(angled.area.get("rotation_deg", -1.0)) - 30.0) < 0.01, "Compiled placement preserves rotation_deg")
		check(angled.area.has("polygon") and (angled.area.polygon as PackedVector2Array).size() == 4, "Compiled placement emits a convex polygon footprint")
		check(str(Catalog.compile_placement({"catalog_id": "ruin-l-medium", "position": [0, 0], "rotation_deg": 372.5}).get("error", "")) == "" and absf(float(Catalog.normalize_rotation(372.5)) - 12.5) < 0.01, "Angles normalize modulo 360 at 0.5 degree precision")
	check(not str(Catalog.compile_placement({"uid": "bad-rot", "catalog_id": "ruin-l-medium", "position": [0, 0], "rotation_deg": "ninety"}).error).is_empty(), "Non-numeric rotation fails closed")

	# Symmetry partner checks.
	var sym := BattlefieldMap.symmetry_partner(Vector2(-15.0, 8.0), 90, "rotational_180")
	check(sym.position.is_equal_approx(Vector2(15.0, -8.0)) and int(sym.rotation_deg) == 270, "180-deg rotational symmetry mirrors position and adds 180 deg")

	print("MAP OBJECT CATALOG: %s" % ("PASS" if failures == 0 else "FAIL (%d)" % failures))
	quit(0 if failures == 0 else 1)
