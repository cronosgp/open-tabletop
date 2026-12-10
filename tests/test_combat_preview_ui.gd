extends SceneTree
const StripScript = preload("res://scripts/ui/combat_preview_strip.gd")
const TrayScript = preload("res://scripts/ui/combat_tray.gd")
const Pipeline = preload("res://scripts/edition_11/modifier_pipeline.gd")
var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func _preview(hit_delta: int) -> Dictionary:
	var hit_pipe := Pipeline.hit_pipe()
	if hit_delta != 0:
		Pipeline.add_entry(hit_pipe, "heavy", "Heavy", Pipeline.LAYER_ADD, hit_delta)
	var hit_result := Pipeline.evaluate(hit_pipe)
	return {
		"error": "",
		"attacks": 4,
		"hit_target": clampi(3 - hit_delta, 2, 6),
		"wound_target": 4,
		"save_target": 3,
		"invulnerable_target": 0,
		"expected_hits": 2.7,
		"expected_wounds": 1.3,
		"expected_damage": 2.6,
		"modifier_breakdown": {
			"hit": hit_result,
			"wound": Pipeline.evaluate(Pipeline.wound_pipe()),
			"ap": Pipeline.evaluate(Pipeline.ap_pipe(-1)),
			"save": {"save_target": 3, "cover": true},
			"keywords": ["lethal-hits"],
			"rerolls": {"hit_reroll": "ones", "wound_reroll": "none"},
			"declarative_effects": [],
		},
	}

func run() -> void:
	var strip = StripScript.new()
	root.add_child(strip)
	for _i: int in range(4):
		await process_frame
	check(strip.chip_count() == 0, "strip starts without chips")
	strip.show_previews([_preview(1)])
	await process_frame
	check(strip.visible, "strip visible after preview")
	check("Hit 2+" in strip.odds_label.text, "odds line shows Hit 2+ for +1 modifier: %s" % strip.odds_label.text)
	check("67%" in strip.odds_label.text or "83%" in strip.odds_label.text, "odds line shows percentage: %s" % strip.odds_label.text)
	check("Wound 4+" in strip.odds_label.text, "odds line shows Wound 4+: %s" % strip.odds_label.text)
	check("Exp. dmg 2.6" in strip.odds_label.text, "odds line shows expected damage: %s" % strip.odds_label.text)
	check("Lethal" in strip.odds_label.text, "odds line calls out Lethal: %s" % strip.odds_label.text)
	check(strip.chip_count() >= 2, "modifier chips rendered: %d" % strip.chip_count())
	# Negative modifier chip uses warn tone text with minus sign.
	strip.show_previews([_preview(-1)])
	await process_frame
	check("-1" in strip.odds_label.text or "Hit 4+" in strip.odds_label.text, "negative hit preview shows worse threshold: %s" % strip.odds_label.text)
	# Empty/error previews hide the strip.
	strip.show_previews([{"error": "nope"}])
	await process_frame
	check(not strip.visible, "strip hidden after error preview")
	strip.show_previews([])
	check(not strip.visible, "strip hidden after empty preview")

	# CombatTray embeds a strip and delegates show_preview.
	var tray = TrayScript.new()
	root.add_child(tray)
	for _j: int in range(6):
		await process_frame
	check(tray.preview_strip != null, "combat tray owns a preview strip")
	tray.show_preview(_preview(1))
	await process_frame
	check(tray.preview_strip.visible, "tray strip visible after show_preview")
	check(tray.preview_strip.chip_count() >= 1, "tray strip chips present")

	print("Combat preview UI checks: %d failures" % failures)
	quit(0 if failures == 0 else 1)
