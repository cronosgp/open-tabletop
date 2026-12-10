extends SceneTree
## Milestone C2: 11e multi-detachment DP composition, exclusivity tags,
## backward-compatible single-detachment normalization, enhancement union.
const Legality = preload("res://scripts/edition_11/army_legality.gd")
const Catalog = preload("res://scripts/edition_11/detachment_catalog.gd")
const F = preload("res://tests/awakened_fixture.gd")
var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func _necron_selection(with_enhancement: bool = false) -> Dictionary:
	var selection: Dictionary = F.selections()[2].duplicate(true)
	selection.category = "strike_force"
	selection.points_limit = 2000
	if with_enhancement:
		selection.entries[0].enhancement_id = "quantum-abacus"
	return selection

func run() -> void:
	# Legacy single detachment_id (String) still resolves and validates.
	var legacy: Dictionary = Legality.evaluate_selection(_necron_selection(), {"detachment_id": "awakened-dynasty"})
	check(bool(legacy.get("valid", false)), "legacy single detachment_id validates: %s" % str(legacy.get("errors", [])))
	# Valid multi-detachment composition within the Strike Force DP budget
	# (hand-of-the-dynasty 1 DP + cryptek-conclave 2 DP = 3 / 4).
	var multi: Dictionary = Legality.evaluate_selection(_necron_selection(), {"detachments": ["hand-of-the-dynasty", "cryptek-conclave"]})
	check(bool(multi.get("valid", false)), "multi-detachment within DP budget validates: %s" % str(multi.get("errors", [])))
	# Over-budget composition is rejected.
	var over: Dictionary = Legality.evaluate_selection(_necron_selection(), {"detachments": ["awakened-dynasty", "starshatter-arsenal"]})
	check(not bool(over.get("valid", true)), "over-budget multi-detachment rejected")
	# Duplicate detachment rejected.
	var dup: Dictionary = Legality.evaluate_selection(_necron_selection(), {"detachments": ["cryptek-conclave", "cryptek-conclave"]})
	check(not bool(dup.get("valid", true)), "duplicate detachment rejected")
	# Enhancement resolved against the union of selected detachments.
	var union_ok: Dictionary = Legality.evaluate_selection(_necron_selection(true), {"detachments": ["hand-of-the-dynasty", "cryptek-conclave"]})
	check(bool(union_ok.get("valid", false)), "enhancement from second detachment validates (union): %s" % str(union_ok.get("errors", [])))
	var union_missing: Dictionary = Legality.evaluate_selection(_necron_selection(true), {"detachments": ["hand-of-the-dynasty"]})
	check(not bool(union_missing.get("valid", true)), "enhancement without its detachment rejected")
	# Selection-level detachments array (saved rosters) resolves the same way.
	var via_selection := _necron_selection()
	via_selection.detachments = ["hand-of-the-dynasty", "cryptek-conclave"]
	var sel_result: Dictionary = Legality.evaluate_selection(via_selection, {})
	check(bool(sel_result.get("valid", false)), "selection-level detachments array validates: %s" % str(sel_result.get("errors", [])))
	# Exclusivity tags: two Imperial Knights detachments share ARMIGERS.
	var armiger_a := Catalog.detachment_for("Imperial Knights", "spearhead-at-arms")
	var armiger_b := Catalog.detachment_for("Imperial Knights", "throne-bonded-outriders")
	var plain := Catalog.detachment_for("Imperial Knights", "valourstrike-lance")
	check(not Catalog.exclusivity_error([armiger_a, armiger_b]).is_empty(), "shared ARMIGERS tag conflicts")
	check(Catalog.exclusivity_error([armiger_a, plain]).is_empty(), "untagged pairing has no exclusivity conflict")
	check(Catalog.total_dp([armiger_a, plain]) == 4, "total_dp sums selected detachments")
	print("Multi-detachment legality: %d failures" % failures)
	quit(0 if failures == 0 else 1)
