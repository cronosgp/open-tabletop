extends SceneTree

const BattlefieldMap = preload("res://scripts/edition_11/battlefield_map.gd")
const BattlefieldValidator = preload("res://scripts/edition_11/battlefield_validator.gd")

var failures := 0

func check(ok: bool, msg: String) -> void:
	if not ok:
		push_error("FAIL: " + msg)
		failures += 1

func _has_code(issues: Array, code: String) -> bool:
	for item: Dictionary in issues:
		if str(item.get("code", "")) == code:
			return true
	return false

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	# 1. Built-in preset clones validate cleanly.
	for preset_id: String in [
		"ca-2026-27-take-and-hold-mirror-a-v1",
		"ca-2026-27-take-and-hold-mirror-b-v1",
		"ca-2026-27-take-and-hold-mirror-c-v1",
		"ca-2026-27-dawn-of-war-a-v1",
	]:
		var cloned := BattlefieldMap.from_builtin_preset(preset_id)
		var res := BattlefieldValidator.validate(cloned)
		check(bool(res.valid), "Cloned preset '%s' validates cleanly: %s" % [preset_id, str(res.errors)])
		check(bool(res.metrics.symmetric), "Cloned preset '%s' preserves symmetry" % preset_id)

	# 2. Out-of-bounds rejection.
	var oob := BattlefieldMap.new_blank("OOB Test", "hammer-and-anvil", "none")
	oob.objects = [{"uid": "o1", "catalog_id": "ruin-l-medium", "position": [-29.0, 0.0], "rotation_deg": 0, "label": "Edge", "visual_style": "imperial_stone"}]
	var oob_res := BattlefieldValidator.validate(oob)
	check(not bool(oob_res.valid) and _has_code(oob_res.errors, "out_of_bounds"), "Out-of-bounds ruin fails validation")

	# 3. Objective clearance (including central_two D6=6 objective at (0, +/-6) on Hammer & Anvil).
	var obj_block := BattlefieldMap.new_blank("Obj Block", "hammer-and-anvil", "none")
	obj_block.objects = [{"uid": "o1", "catalog_id": "barricade-low-4x2", "position": [0.0, 6.0], "rotation_deg": 0, "label": "Central 12 Blocker", "visual_style": "imperial_stone"}]
	var obj_res := BattlefieldValidator.validate(obj_block)
	check(not bool(obj_res.valid) and _has_code(obj_res.errors, "objective_blocked"), "Blocking central-two objective at (0, 6) fails validation")

	# 4. Overlapping dense footprints and intersecting walls.
	var overlap := BattlefieldMap.new_blank("Overlap", "hammer-and-anvil", "none")
	overlap.objects = [
		{"uid": "o1", "catalog_id": "ruin-l-medium", "position": [-12.0, 4.0], "rotation_deg": 0, "label": "R1", "visual_style": "imperial_stone"},
		{"uid": "o2", "catalog_id": "ruin-l-medium", "position": [-11.0, 3.0], "rotation_deg": 0, "label": "R2", "visual_style": "imperial_stone"},
	]
	var ov_res := BattlefieldValidator.validate(overlap)
	check(not bool(ov_res.valid) and _has_code(ov_res.errors, "dense_overlap"), "Overlapping dense ruins fail validation")

	# 5. Tight corridor warning (< 4.5" between blocking ruins) still allows play with warning.
	var tight := BattlefieldMap.new_blank("Tight Corridor", "hammer-and-anvil", "none")
	tight.objects = [
		{"uid": "o1", "catalog_id": "ruin-corner-small", "position": [-10.0, 12.0], "rotation_deg": 0, "label": "North", "visual_style": "imperial_stone"},
		{"uid": "o2", "catalog_id": "ruin-corner-small", "position": [-10.0, 6.0], "rotation_deg": 0, "label": "South", "visual_style": "imperial_stone"},
	]
	var tight_res := BattlefieldValidator.validate(tight)
	check(bool(tight_res.valid), "Tight corridor produces a warning without hard-blocking")
	check(_has_code(tight_res.warnings, "tight_corridor"), "Tight corridor emits tight_corridor warning")

	# 6. Symmetry mismatch warning.
	var asym := BattlefieldMap.new_blank("Asym", "hammer-and-anvil", "rotational_180")
	asym.objects = [{"uid": "o1", "catalog_id": "barricade-low-4x2", "position": [-10.0, 8.0], "rotation_deg": 0, "label": "Solo", "visual_style": "imperial_stone"}]
	var asym_res := BattlefieldValidator.validate(asym)
	check(_has_code(asym_res.warnings, "asymmetric_layout"), "Unpaired object under rotational_180 triggers asymmetry warning")

	print("BATTLEFIELD VALIDATOR: %s" % ("PASS" if failures == 0 else "FAIL (%d)" % failures))
	quit(0 if failures == 0 else 1)
