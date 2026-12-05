extends SceneTree
## Verifies deterministic .otreplay bundle export, tamper detection, keyframe scrubbing,
## privacy stripping, and read-only board playback via MatchReplayController.

const MatchReplay = preload("res://scripts/match_replay.gd")
const Journal = preload("res://scripts/match_journal.gd")
const CheckpointBarrier = preload("res://tests/network_checkpoint_barrier.gd")
const Launch = preload("res://tests/fixtures/controlled_model_preparer.gd")

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	assert(Launch.start_tactical_with_fallbacks(game))
	game._request_deployment_preset()
	game._request_deployment_preset()
	# Generate > 25 journal steps across rounds/phases to exercise keyframe interval (25).
	for step in range(30):
		game.state.revision += 1
		var model_id: int = game.state.units.keys()[0]
		game.state.units[model_id].position.x += 0.02
		game.state.events.append({"revision": game.state.revision, "message": "Replay step %d" % step})
		if game.state.events.size() > 30:
			game.state.events.pop_front()
		if step % 3 == 0:
			game.journal.roll(game.state, (step % 6) + 1)
		assert(game.journal.capture(game.state).is_empty())

	var live_state_digest: String = CheckpointBarrier.digest(game.state)
	var live_rng_state: int = int(game.rng.state)
	var replay_dir := "user://matches/replays-test-%d" % OS.get_process_id()
	var replay_path := replay_dir.path_join("match-test.otreplay")
	var exported: Dictionary = MatchReplay.export_from_journal(game.journal, replay_path, replay_dir)
	assert(str(exported.get("error", "")).is_empty(), str(exported.get("error", "")))
	assert(FileAccess.file_exists(replay_path))

	# Line 1 must be a human-readable JSON summary header.
	var hdr := MatchReplay.read_header(replay_path)
	assert(not hdr.has("error") and str(hdr.get("format", "")) == "otreplay")
	assert(int(hdr.get("entry_count", 0)) == game.journal.entries.size())

	# Private session secrets and rng_state must never appear in the replay bundle.
	var raw_bytes := FileAccess.get_file_as_bytes(replay_path)
	var raw_ascii := raw_bytes.get_string_from_ascii()
	assert("host_session" not in raw_ascii and "rng_state" not in raw_ascii)

	# Load into a fresh MatchReplay and scrub across keyframes & non-keyframes.
	var replay := MatchReplay.new()
	var load_err := replay.load_bundle(replay_path)
	assert(load_err.is_empty(), load_err)
	assert(replay.count() == game.journal.entries.size())
	var check_indices := [0, 1, 10, 24, 25, 27, replay.count() - 1, 12, 0]
	for idx: int in check_indices:
		var reconstructed: Dictionary = replay.state_at(idx)
		assert(Journal.digest(reconstructed) == str(game.journal.entries[idx].get("state_hash", "")), "State hash mismatch at step %d" % idx)
	assert(CheckpointBarrier.digest(replay.state_at(replay.count() - 1)) == live_state_digest)

	# Tampered replay must fail closed.
	var tampered_path := replay_dir.path_join("tampered.otreplay")
	var tampered_bytes := raw_bytes.duplicate()
	tampered_bytes[tampered_bytes.size() - 5] = (tampered_bytes[tampered_bytes.size() - 5] + 1) % 255
	var f := FileAccess.open(tampered_path, FileAccess.WRITE)
	f.store_buffer(tampered_bytes)
	f.close()
	assert(not MatchReplay.new().load_bundle(tampered_path).is_empty(), "Tampered replay must be rejected")

	# Controller read-only playback + exit restoration.
	var open_err: String = game._open_replay_file(replay_path)
	assert(open_err.is_empty(), open_err)
	assert(game.replay_controller.active and game.replay_controls_bar.visible)
	assert(not game.command_panel.visible)
	assert(game._save_snapshot() == "Exit replay mode before saving.")
	game.replay_controls_bar.next_button.pressed.emit()
	assert(game.replay_controller.replay.current_index == 1)
	game.replay_controls_bar.last_button.pressed.emit()
	assert(game.replay_controller.replay.current_index == replay.count() - 1)
	assert(CheckpointBarrier.digest(game.state) == live_state_digest)
	game.replay_controls_bar.prev_button.pressed.emit()
	assert(game.replay_controller.replay.current_index == replay.count() - 2)
	game.replay_controls_bar.exit_button.pressed.emit()
	assert(not game.replay_controller.active and not game.replay_controls_bar.visible)
	assert(CheckpointBarrier.digest(game.state) == live_state_digest and int(game.rng.state) == live_rng_state)

	# List replays in SavedResultsBrowser
	var default_export: Dictionary = game._export_match_replay(MatchReplay.DIRECTORY.path_join("test-browser-%d.otreplay" % OS.get_process_id()))
	assert(str(default_export.get("error", "")).is_empty())
	game.saved_results_browser.refresh_records()
	assert(game.saved_results_browser.replay_items.size() >= 1)

	for cleanup: String in [replay_path, tampered_path, str(default_export.get("path", ""))]:
		if not cleanup.is_empty() and FileAccess.file_exists(cleanup):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(cleanup))
	game.free()
	print("MATCH REPLAY: PASS")
	quit()
