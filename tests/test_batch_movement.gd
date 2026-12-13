extends SceneTree

const MatchSave = preload("res://scripts/match_save.gd")
const MatchReplay = preload("res://scripts/match_replay.gd")
const Journal = preload("res://scripts/match_journal.gd")

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game.mode = "local"
	game._start_objectives(1, game.Combat.Terrain.DEFAULT_LAYOUT, true)
	game._dismiss_home(1)
	UiText.set_locale("en")
	if game.tactical_overlay_content != null:
		game._close_tactical_screen()
	game.state.phase = "movement"
	game.state.active = 1
	# Locate a multi-model P1 squad and arrange a tight 2-rank formation where back rank enters front rank's previous spots.
	var squad_id := -1
	var squad_models: Array[int] = []
	for sid_var: Variant in game.state.squads:
		var sid := int(sid_var)
		var sq: Dictionary = game.state.squads[sid_var]
		if int(sq.get("owner", 0)) != 1:
			continue
		var living: Array[int] = game.Combat.living(game.state, sid)
		if living.size() >= 4:
			squad_id = sid
			squad_models = living
			break
	check(squad_id >= 0 and squad_models.size() >= 4, "Multi-model P1 squad present for batch movement test")
	if squad_id < 0:
		quit(1)
		return
	for idx in range(squad_models.size()):
		var mid := squad_models[idx]
		var col := idx % 3
		var row := idx / 3
		game.state.units[mid].position = Vector2(-10.0 + float(col) * 1.4, -10.0 - float(row) * 1.4)
		game.state.units[mid].elevation = 0.0
	game.state.pending_move = {}
	game.state.squads[squad_id].moved = false
	game.state.revision += 1
	game._set_single_selection(squad_models[0])
	game._refresh()
	game._sync_gameplay_workspace()

	# 1. Select whole squad button toggles multi-selection
	check(game.select_squad_button.visible, "Select whole squad button is visible in Movement for multi-model unit")
	game._toggle_select_whole_squad()
	check(game._normalized_selected_models().size() == squad_models.size(), "Select whole squad selects all %d living models" % squad_models.size())
	check("Select single model" in game.select_squad_button.text, "Button label updates cleanly when whole squad selected")

	# 2. Screen-space marquee box selection picks the squad models
	await process_frame
	var min_pt := Vector2(INF, INF)
	var max_pt := Vector2(-INF, -INF)
	var projected_ok := 0
	for mid: int in squad_models:
		if game.pieces.has(mid):
			var w: Vector3 = game.pieces[mid].global_position
			if not game.camera.is_position_behind(w):
				var sp: Vector2 = game.camera.unproject_position(w)
				min_pt = min_pt.min(sp)
				max_pt = max_pt.max(sp)
				projected_ok += 1
	check(projected_ok == squad_models.size(), "All squad models project in front of camera for marquee test")
	var marquee_rect := Rect2(min_pt - Vector2(24, 24), (max_pt - min_pt) + Vector2(48, 48))
	var picked: Dictionary = game.BoardViewController.models_in_screen_rect(game, marquee_rect, 1, -1)
	check(int(picked.get("squad", -1)) == squad_id and picked.get("models", []).size() == squad_models.size(), "Marquee box captures all models of the squad")

	# 3. Formation translation where rear rank steps onto front rank's previous positions (+1.4 on Z)
	var rev_before: int = int(game.state.revision)
	var step_delta := Vector2(0.0, 1.4)
	var centroid := Vector2.ZERO
	for mid: int in squad_models:
		centroid += game.state.units[mid].position as Vector2
	centroid /= float(squad_models.size())
	var placements: Array[Dictionary] = game.BoardViewController.formation_placements(game, centroid + step_delta, -1.0, 0.0)
	check(placements.size() == squad_models.size(), "Formation generates placement for each selected model")
	game.guides.preview_batch(game.state, placements, true, 1)
	check(game.guides.hover_valid and game.guides.hover_error.is_empty(), "Batch preview validates front-to-back formation overlap shift")
	game._apply_move_batch(1, placements, rev_before)
	check(int(game.state.revision) == rev_before + 1, "Batch move increments revision exactly once")
	check(is_equal_approx((game.state.units[squad_models[squad_models.size() - 1]].position as Vector2).y, (game.state.pending_move.origins[squad_models[squad_models.size() - 1]] as Vector2).y + 1.4), "Rear rank model stepped cleanly into vacated front position")

	# 4. Cross-squad rejection leaves state untouched
	var other_p1_model := -1
	for id_var: Variant in game.state.units:
		var u: Dictionary = game.state.units[id_var]
		if int(u.get("owner", 0)) == 1 and int(u.get("squad", -1)) != squad_id and int(u.get("wounds", 0)) > 0:
			other_p1_model = int(id_var)
			break
	if other_p1_model >= 0:
		var rev_mix: int = int(game.state.revision)
		var mix_res: Dictionary = game.Combat.move_batch_result(game.state, 1, [
			{"model": squad_models[0], "destination": game.state.units[squad_models[0]].position + Vector2(0.5, 0)},
			{"model": other_p1_model, "destination": game.state.units[other_p1_model].position + Vector2(0.5, 0)},
		], rev_mix)
		check(not bool(mix_res.get("valid", true)) and int(game.state.revision) == rev_mix, "Mixed-squad batch move is rejected without mutating state")

	# 5. Confirm / Cancel round-trip preserves valid movement and restores positions cleanly
	var rev_cancel: int = int(game.state.revision)
	game._apply_finish_movement(1, rev_cancel, true)
	check(game.state.pending_move.is_empty(), "Cancel movement clears pending_move after batch staging")

	# 6. Partial move with one out-of-bounds/over-range flank model leaves only that straggler blocked & selected
	var rev_partial: int = int(game.state.revision)
	var half: Vector2 = game.Rules.half_board(game.state)
	var blocked_id := squad_models[squad_models.size() - 1]
	game.state.units[blocked_id].position = Vector2(-4.0, -10.0)
	game.state.revision += 1
	rev_partial = int(game.state.revision)
	var partial_placements: Array[Dictionary] = []
	for idx in range(squad_models.size()):
		var mid := squad_models[idx]
		var origin: Vector2 = game.state.units[mid].position
		var dest := origin + Vector2(0.0, 2.0)
		if mid == blocked_id:
			dest = Vector2(half.x + 4.0, origin.y) # Deliberately off-board flank so only this model blocks cleanly
		partial_placements.append({"model": mid, "destination": dest, "destination_elevation": -1.0, "facing": NAN})
	game._apply_move_batch(1, partial_placements, rev_partial)
	check(int(game.state.revision) == rev_partial + 1, "Partial batch move commits valid models in one revision")
	check(not game.state.pending_move.is_empty(), "Pending move opened for valid models")
	check(game.selected == blocked_id and game._normalized_selected_models() == [blocked_id], "Blocked straggler becomes the active selection for immediate manual adjustment (got selected=%d, batch=%s)" % [game.selected, str(game._normalized_selected_models())])
	check(game.placement_reason.visible, "Placement reason explains why the straggler did not move")

	# Tuck the blocked straggler legally within coherency and confirm the squad
	var valid_tuck: Vector2 = Vector2(-5.4, -8.0)
	game._apply_move(1, blocked_id, valid_tuck, int(game.state.revision), -1.0, NAN)
	var confirm_rev := int(game.state.revision)
	game._apply_finish_movement(1, confirm_rev, false)
	check(game.state.pending_move.is_empty() and bool(game.state.squads[squad_id].moved), "Confirm movement succeeds after tucking the straggler")

	# 6b. Save/load and .otreplay export/playback round-trip after the batch move:
	# model coordinates and the state hash survive an isolated-storage save and
	# a read-only replay reconstruction of the journaled batch move.
	var live_digest := Journal.digest(game.state)
	var live_positions: Dictionary = {}
	for mid: int in squad_models:
		live_positions[mid] = game.state.units[mid].position as Vector2
	var save_root := "user://batch-movement-test-%d" % OS.get_process_id()
	MatchSave.set_storage_dir_override(save_root)
	var save_path := MatchSave.slot_path(3)
	var write_error := MatchSave.write(game.state.duplicate(true), {}, int(game.rng.state), {}, save_path)
	check(write_error.is_empty(), "Batch-move state writes to isolated save storage: %s" % write_error)
	var loaded: Dictionary = MatchSave.read(save_path)
	check(not loaded.has("error"), "Batch-move save reads back without error")
	var loaded_state: Dictionary = loaded.get("state", {})
	var loaded_positions_ok := not loaded_state.is_empty()
	for mid: int in squad_models:
		if not loaded_state.get("units", {}).has(mid):
			loaded_positions_ok = false
			break
		if not (loaded_state.units[mid].position as Vector2).is_equal_approx(live_positions[mid]):
			loaded_positions_ok = false
			break
	check(loaded_positions_ok, "Loaded save preserves every batch-moved model position")
	check(Journal.digest(loaded_state) == live_digest, "Loaded save preserves the live state hash")
	var replay_dir := save_root.path_join("replays")
	var replay_path := replay_dir.path_join("batch-move.otreplay")
	var exported: Dictionary = MatchReplay.export_from_journal(game.journal, replay_path, replay_dir)
	check(str(exported.get("error", "")).is_empty() and FileAccess.file_exists(replay_path), "Batch-move journal exports a .otreplay bundle: %s" % str(exported.get("error", "")))
	var replay = MatchReplay.new()
	var replay_err: String = replay.load_bundle(replay_path)
	check(replay_err.is_empty(), "Exported .otreplay loads for read-only playback: %s" % replay_err)
	if replay_err.is_empty() and replay.count() > 0:
		var reconstructed: Dictionary = replay.state_at(replay.count() - 1)
		check(Journal.digest(reconstructed) == live_digest, "Replay reconstruction preserves the batch-move state hash")
		var replay_positions_ok := true
		for mid: int in squad_models:
			if not reconstructed.get("units", {}).has(mid) or not (reconstructed.units[mid].position as Vector2).is_equal_approx(live_positions[mid]):
				replay_positions_ok = false
				break
		check(replay_positions_ok, "Replay reconstruction preserves every batch-moved model position")
	MatchSave.clear_storage_dir_override()
	for cleanup_path: String in [save_path, replay_path]:
		if FileAccess.file_exists(cleanup_path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(cleanup_path))

	# 7. Non-circular model facing rotation in batch move charges Pivot cost cleanly
	var oval_model := -1
	for id_var: Variant in game.state.units:
		var u: Dictionary = game.state.units[id_var]
		if int(u.get("owner", 0)) == 1 and int(u.get("wounds", 0)) > 0 and not game.Combat.BaseGeometry.is_circular(u):
			oval_model = int(id_var)
			break
	if oval_model >= 0:
		var ov_sq := int(game.state.units[oval_model].squad)
		game.state.squads[ov_sq].moved = false
		game.state.pending_move = {}
		var ov_rev := int(game.state.revision)
		var ov_res: Dictionary = game.Combat.move_batch_result(game.state, 1, [{
			"model": oval_model,
			"destination": (game.state.units[oval_model].position as Vector2) + Vector2(1.0, 0.0),
			"destination_elevation": -1.0,
			"facing": float(game.state.units[oval_model].get("facing", 0.0)) + PI * 0.5,
		}], ov_rev)
		check(bool(ov_res.get("valid", false)) and bool(game.state.pending_move.get("pivoted", {}).get(oval_model, false)), "Batch move handles rotated facing and records Pivot cost")

	print("Batch movement checks: %d failures" % failures)
	game.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
