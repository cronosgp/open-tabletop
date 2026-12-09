extends SceneTree

const F = preload("res://tests/all_units_fixture.gd")
const BattlefieldMap = preload("res://scripts/edition_11/battlefield_map.gd")
const BattlefieldValidator = preload("res://scripts/edition_11/battlefield_validator.gd")
const BattlefieldLibrary = preload("res://scripts/battlefield_library.gd")
const PreparedTraining = preload("res://scripts/edition_11/prepared_training.gd")
const Combat = preload("res://scripts/edition_11/combat_scenario.gd")
const ArmyCatalog = preload("res://scripts/implemented_army_catalog.gd")
const ArmyRoster = preload("res://scripts/army_roster.gd")
const ArmyProfiles = preload("res://scripts/army_profiles.gd")
const MatchReplay = preload("res://scripts/match_replay.gd")

var failures := 0

func check(ok: bool, msg: String) -> void:
	if not ok:
		push_error("FAIL: " + msg)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	# 1. Build a custom map with a 3" upper-floor L-ruin and a low barricade, validate, and save.
	var custom := BattlefieldMap.new_blank("Citadel Courtyard", "hammer-and-anvil", "rotational_180")
	custom.objects = [
		{"uid": "obj-001", "catalog_id": "ruin-l-medium", "position": [-10.0, 0.0], "rotation_deg": 0, "label": "West Citadel", "visual_style": "forged_iron"},
		{"uid": "obj-002", "catalog_id": "ruin-l-medium", "position": [10.0, 0.0], "rotation_deg": 180, "label": "East Citadel", "visual_style": "forged_iron"},
		{"uid": "obj-003", "catalog_id": "barricade-low-4x2", "position": [0.0, 12.0], "rotation_deg": 0, "label": "North Barricade", "visual_style": "imperial_stone"},
		{"uid": "obj-004", "catalog_id": "barricade-low-4x2", "position": [0.0, -12.0], "rotation_deg": 180, "label": "South Barricade", "visual_style": "imperial_stone"},
	]
	var val := BattlefieldValidator.validate(custom)
	check(bool(val.valid), "Custom map validates cleanly: %s" % str(val.errors))
	var expected_hash := str(val.rules_hash)

	var saved_dir := "user://battlefields"
	var save_res := BattlefieldLibrary.save_map(custom, saved_dir)
	check(str(save_res.get("error", "")).is_empty(), "Save custom map to user://battlefields succeeds")

	# 2. Launch a PreparedTraining CA 2026-27 match using current-catalog rosters and the custom map.
	var options := {
		"manual_allocation": true,
		"varied_equipment": false,
		"core_stratagems": true,
		"unit_abilities": true,
		"combat_doctrines": true,
		"reanimation_protocols": true,
		"awakened_dynasty": true,
		"official_mission": true,
		"primary_mission": "battlefield-dominance",
		"secondary_pair": "engage-assassination",
		"terrain_layout": "custom:citadel-courtyard",
		"custom_battlefield": custom,
	}
	var state := PreparedTraining.initial_state(options, F.selections())
	check(not state.has("error"), "PreparedTraining accepts valid custom battlefield: %s" % str(state.get("error", "")))
	if state.has("error"):
		quit(1)
		return
	check(str(state.terrain.get("id", "")) == "custom:citadel-courtyard", "State terrain ID reflects custom battlefield")
	check(str(state.terrain.get("rules_hash", "")) == expected_hash, "State terrain preserves rules_hash")
	check(str(state.match_manifest.get("battlefield_rules_hash", "")) == expected_hash, "MatchManifest seals battlefield_rules_hash")
	check(state.terrain.get("visual_props", []).size() >= 4, "Visual props stored separately on state.terrain")

	# 3. Verify rules engine consumes compiled custom terrain (elevated surface + wall blocking + Plunging Fire).
	var infantry_id := -1
	var target_id := -1
	for uid: int in state.units:
		var u: Dictionary = state.units[uid]
		if int(u.owner) == 1 and "INFANTRY" in u.get("keywords", []) and infantry_id < 0:
			infantry_id = uid
		elif int(u.owner) == 2 and target_id < 0:
			target_id = uid
	check(infantry_id >= 0 and target_id >= 0, "Found test infantry and target models")
	state.phase = "movement"
	state.units[infantry_id].position = Vector2(-13.8, -0.5)
	state.units[infantry_id].elevation = 0.0
	var climb_err := Combat.Terrain.path_error(state, infantry_id, Vector2(-11.0, -0.5), 3.0)
	check(climb_err.is_empty(), "Infantry climbs onto custom ruin 3-inch first floor: %s" % climb_err)
	var wall_err := Combat.Terrain.path_error(state, infantry_id, Vector2(-10.75, -2.325), 0.0)
	check(not wall_err.is_empty(), "Custom ruin blocking wall refuses endpoint embedded inside wall")

	state.phase = "shooting"
	state.units[infantry_id].position = Vector2(-10.0, 0.0)
	state.units[infantry_id].elevation = 3.0
	state.units[target_id].position = Vector2(0.0, 15.0)
	state.units[target_id].elevation = 0.0
	var sight := Combat.Terrain.pair(state, infantry_id, target_id)
	check(bool(sight.get("visible", false)), "Elevated Infantry on custom ruin sees over 1-inch North Barricade")
	check(Combat.Terrain.plunging_fire_applies(state, infantry_id, int(state.units[target_id].squad)), "Plunging Fire applies from custom 3-inch ruin floor")

	# 4. Reject invalid custom map (fail closed).
	var bad_map := BattlefieldMap.new_blank("Broken Map", "hammer-and-anvil", "none")
	bad_map.objects = [{"uid": "bad-1", "catalog_id": "barricade-low-4x2", "position": [0.0, 0.0], "rotation_deg": 0, "label": "Center Blocker"}]
	var bad_opts := options.duplicate(true)
	bad_opts.custom_battlefield = bad_map
	bad_opts.terrain_layout = "custom:broken-map"
	var bad_state := PreparedTraining.initial_state(bad_opts, F.selections())
	check(bad_state.has("error"), "Invalid custom battlefield fails closed at match creation")

	# 5. Main scene integration: save, delete .otmap from disk, load save, and verify replay.
	var catalog := ArmyCatalog.new()
	check(catalog.select_edition("11e").is_empty(), "Current local catalog opens")
	var marines := ArmyRoster.new_list("11e", "Space Marines", "incursion", 1000)
	marines.id = "test-custom-bf-marines"
	marines.name = "Custom BF Marines"
	marines.entries.append(ArmyRoster.entry(catalog.lookup("40kdc:11e:adeptus-astartes:captain"), 0, 1))
	marines.entries.append(ArmyRoster.entry(catalog.lookup("40kdc:11e:adeptus-astartes:intercessor-squad"), 0, 1))
	marines.warlord_model_id = ArmyRoster.model_instance_id(marines.entries[0], 0, 0)
	var necrons := ArmyRoster.new_list("11e", "Necrons", "incursion", 1000)
	necrons.id = "test-custom-bf-necrons"
	necrons.name = "Custom BF Necrons"
	necrons.entries.append(ArmyRoster.entry(catalog.lookup("40kdc:11e:necrons:royal-warden"), 0, 1))
	necrons.entries.append(ArmyRoster.entry(catalog.lookup("40kdc:11e:necrons:necron-warriors"), 0, 1))
	necrons.warlord_model_id = ArmyRoster.model_instance_id(necrons.entries[0], 0, 0)

	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	var profile_path := ProjectSettings.globalize_path("user://custom-bf-profiles-%d.json" % OS.get_process_id())
	game.army_builder.store = ArmyProfiles.new(profile_path)
	game.army_builder.store.data.profiles[0].lists = [marines, necrons]
	game.auto_models.button_pressed = false
	game.unit_abilities_choice.button_pressed = true
	game.combat_doctrines_choice.button_pressed = true
	game.awakened_dynasty_choice.button_pressed = true
	game.reanimation_protocols_choice.button_pressed = true
	game.stratagem_choice.button_pressed = true
	game.official_mission_choice.button_pressed = true
	game._refresh_army_choices()
	for owner: int in [1, 2]:
		var picker: OptionButton = game.saved_army_pickers[owner]
		var wanted_id := "test-custom-bf-marines" if owner == 1 else "test-custom-bf-necrons"
		for idx in range(picker.item_count):
			var item: Variant = picker.get_item_metadata(idx)
			if item is Dictionary and str(item.get("id", "")) == wanted_id:
				picker.select(idx)
				break
	game._refresh_official_terrain_choices()
	game._select_official_terrain_layout("custom:citadel-courtyard")
	game._start_saved_match(true)
	check(game.combat_enabled and str(game.state.terrain.get("id", "")) == "custom:citadel-courtyard", "Main scene launches saved-army match with custom battlefield: " + game.status.text)
	check(game.terrain_root.get_child_count() > 5, "TerrainRenderer populated 3D terrain_root for custom battlefield")

	var snapshot_before: Dictionary = game.state.duplicate(true)
	var save_path := "user://matches/custom-bf-test-%d.save" % OS.get_process_id()
	game.match_save_path = save_path
	check(game._save_snapshot().is_empty(), "Custom battlefield match saves cleanly")

	# Remove the .otmap file to prove saved matches remain self-contained!
	check(BattlefieldLibrary.delete_map("citadel-courtyard", saved_dir).get("error", "").is_empty(), "Deleted .otmap file from local library")
	game.state = game.Rules.initial_state()
	game._load_match()
	check(game.resume_succeeded and game.state == snapshot_before, "MatchLoader resumes custom battlefield save even after .otmap deletion: %s" % game.status.text)

	# Export & open read-only .otreplay.
	var replay_dir := "user://matches/replays-custom-%d" % OS.get_process_id()
	var replay_path := replay_dir.path_join("custom.otreplay")
	check(game.journal.capture(game.state).is_empty(), "Journal captures custom battlefield state")
	var rep_res := MatchReplay.export_from_journal(game.journal, replay_path, replay_dir)
	check(str(rep_res.get("error", "")).is_empty(), "Replay export succeeds for custom battlefield")
	check(game._open_replay_file(replay_path).is_empty(), "Replay playback opens custom battlefield")
	check(str(game.state.terrain.get("rules_hash", "")) == expected_hash, "Replay preserves custom battlefield rules_hash")
	game.replay_controller.exit(game)

	for p: String in [save_path, save_path + ".bak", save_path + ".tmp", replay_path, profile_path]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	var abs_rep_dir := ProjectSettings.globalize_path(replay_dir)
	if DirAccess.dir_exists_absolute(abs_rep_dir):
		DirAccess.remove_absolute(abs_rep_dir)
	game.free()
	catalog.free()
	for _frame in range(3): await process_frame

	print("CUSTOM BATTLEFIELD MATCH: %s" % ("PASS" if failures == 0 else "FAIL (%d)" % failures))
	quit(0 if failures == 0 else 1)
