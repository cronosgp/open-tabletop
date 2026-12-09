extends SceneTree

const FactionRegistry = preload("res://scripts/edition_11/faction_registry.gd")
const ModelShowcase = preload("res://scripts/ui/model_showcase.gd")

var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _run() -> void:
	var factions := ModelShowcase.admitted_factions()
	check(factions.size() == 23, "Expected 23 admitted factions in ModelShowcase, got %d" % factions.size())
	check("Space Marines" in factions and "Tyranids" in factions and "Astra Militarum" in factions, "Expected core and M3 factions in ModelShowcase.admitted_factions()")

	var standard := ModelShowcase.standard_profiles()
	check(standard.size() == 161, "Expected ModelShowcase.standard_profiles() to remain 161 Space Marines profiles, got %d" % standard.size())

	var all_profiles := ModelShowcase.admitted_profiles("")
	check(all_profiles.size() == 992, "Expected 992 admitted profiles across 23 factions, got %d" % all_profiles.size())

	var seen_defs: Dictionary = {}
	var seen_ds: Dictionary = {}
	var counts_by_faction: Dictionary = {}
	for row: Dictionary in all_profiles:
		var def_id := str(row.get("definition", ""))
		var ds_id := str(row.get("datasheet_id", ""))
		var faction := str(row.get("faction", ""))
		check(not def_id.is_empty() and not ds_id.is_empty() and not faction.is_empty(), "Every admitted showcase row needs definition, datasheet_id, and faction")
		check(not seen_defs.has(def_id), "Duplicate definition in ModelShowcase.admitted_profiles(): %s" % def_id)
		check(not seen_ds.has(ds_id), "Duplicate datasheet_id in ModelShowcase.admitted_profiles(): %s" % ds_id)
		seen_defs[def_id] = true
		seen_ds[ds_id] = true
		counts_by_faction[faction] = int(counts_by_faction.get(faction, 0)) + 1

	check(counts_by_faction.size() == 23, "Expected profiles from all 23 factions, got %d" % counts_by_faction.size())
	check(int(counts_by_faction.get("Space Marines", 0)) == 185, "Expected 185 Space Marines profiles")
	check(int(counts_by_faction.get("Tyranids", 0)) == 50, "Expected 50 Tyranids profiles")
	check(int(counts_by_faction.get("Astra Militarum", 0)) == 69, "Expected 69 Astra Militarum profiles")

	var tyranids := ModelShowcase.admitted_profiles("Tyranids")
	check(tyranids.size() == 50, "Filtering ModelShowcase.admitted_profiles('Tyranids') returns 50 profiles")
	check(ModelShowcase.admitted_profiles("Unknown Faction").is_empty(), "Unknown faction filter returns empty array")

	# Verify live ModelShowcase scene faction switching without local model imports.
	var showcase := ModelShowcase.new()
	root.add_child(showcase)
	await process_frame
	check(showcase.faction_picker != null and showcase.faction_picker.item_count == 25, "ModelShowcase faction_picker includes standard, all-23, and each of the 23 factions")
	check(showcase.profiles.size() == 161, "ModelShowcase initializes on Space Marines standard 161 profiles")
	var tyranids_index := -1
	for i in range(showcase.faction_picker.item_count):
		if str(showcase.faction_picker.get_item_metadata(i)) == "Tyranids":
			tyranids_index = i
			break
	check(tyranids_index >= 0, "Tyranids option exists in ModelShowcase faction_picker")
	if tyranids_index >= 0:
		showcase.faction_picker.select(tyranids_index)
		showcase._faction_selected(tyranids_index)
		await process_frame
		check(showcase.profiles.size() == 50, "Selecting Tyranids updates ModelShowcase profiles to 50")
		check("Profiles 1–24 of 50" in showcase.page_label.text, "ModelShowcase page_label updates to Tyranids count")
	showcase.queue_free()
	await process_frame
	await process_frame

	# Verify FactionRegistry module count aligns with showcase.
	check(FactionRegistry.MODULES.size() == 23, "FactionRegistry.MODULES has 23 factions")

	print("ForceOrg 23-faction parity checks: %d failures" % failures)
	quit(0 if failures == 0 else 1)
