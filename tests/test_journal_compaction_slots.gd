extends SceneTree
## Verifies automatic journal compaction, retention halving, five-slot journal isolation,
## backup/unreadable-slot retention, and retired journal cleanup.

const Journal = preload("res://scripts/match_journal.gd")
const Save = preload("res://scripts/match_save.gd")
const Training = preload("res://scripts/edition_11/training_roster.gd")
const Prepared = preload("res://scripts/edition_11/prepared_training.gd")
const Launch = preload("res://tests/fixtures/controlled_model_preparer.gd")

func _initialize() -> void:
	call_deferred("run")

func _cleanup_slots() -> void:
	for slot in range(1, Save.SLOT_COUNT + 1):
		for path: String in [Save.slot_path(slot), Save.backup_path(slot), Save.slot_path(slot) + ".tmp"]:
			if FileAccess.file_exists(path):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
		var dir_path := ProjectSettings.globalize_path(Save.journal_directory(slot))
		if DirAccess.dir_exists_absolute(dir_path):
			var dir := DirAccess.open(dir_path)
			if dir != null:
				dir.list_dir_begin()
				var entry := dir.get_next()
				while not entry.is_empty():
					if not dir.current_is_dir():
						dir.remove(entry)
					entry = dir.get_next()
				dir.list_dir_end()

func run() -> void:
	_cleanup_slots()
	assert(Journal.COMPACT_TRIGGER_BYTES == 48 * 1024 * 1024)
	assert(Journal.COMPACT_TARGET_BYTES == 32 * 1024 * 1024)

	# 1. Automatic compaction trigger & halving loop
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	assert(Launch.start_tactical_with_fallbacks(game))
	var state: Dictionary = game.state.duplicate(true)
	assert(not state.has("error"), str(state.get("error", "")))
	var journal := Journal.new()
	journal.storage_directory = Save.journal_directory(1)
	journal.reset(state)
	assert(journal.capture(state).is_empty())
	var first_id: String = journal.id
	var first_path: String = journal.path()
	for step in range(8):
		state.revision += 1
		state.units[100].position.x += 0.05
		state.events.append({"revision": state.revision, "message": "Step %d" % step})
		assert(journal.capture(state).is_empty())
	var size_before_trigger := journal.offset
	# Set trigger just above current size and target tight enough to force halving if needed.
	journal.compact_trigger_bytes = size_before_trigger + 200
	journal.compact_target_bytes = maxi(8192, int(size_before_trigger * 0.85))
	var pre_compact_checkpoint: Dictionary = journal.checkpoint()
	var pre_compact_state: Dictionary = state.duplicate(true)

	state.revision += 1
	state.units[100].position.x += 0.05
	state.events.append({"revision": state.revision, "message": "Trigger compaction"})
	var append_err := journal.capture(state)
	assert(append_err.is_empty(), "Automatic compaction append failed: " + append_err)
	assert(journal.id != first_id, "Automatic compaction must rotate to a new journal ID")
	assert(journal.entries[0].kind == "checkpoint")
	assert(journal.offset <= journal.compact_target_bytes + 4096, "Compacted journal should stay bounded near target")
	assert(first_id in journal.retired_ids, "Old journal ID must be queued for safe retirement")
	assert(FileAccess.file_exists(first_path), "Retired file stays on disk until slots confirm no reference")

	# Old checkpoint still restores pre-compact state cleanly.
	var old_restored := Journal.new()
	old_restored.storage_directory = Save.journal_directory(1)
	assert(old_restored.restore(pre_compact_checkpoint, pre_compact_state).is_empty())

	# 2. Five-slot save & isolated journal copy
	assert(game._set_active_save_slot(1))
	assert(game._save_snapshot().is_empty())
	var slot1_checkpoint: Dictionary = game.journal.checkpoint()
	var slot1_id: String = str(slot1_checkpoint.id)
	var slot1_path: String = game.journal.path()
	assert(FileAccess.file_exists(slot1_path))

	# Copy/save into Slot 2 and Slot 5 -> independent journal IDs and directories.
	assert(game._save_snapshot_to_slot(2).is_empty())
	var slot2_id: String = game.journal.id
	assert(slot2_id != slot1_id)
	assert(game.journal.storage_directory == Save.journal_directory(2))
	assert(FileAccess.file_exists(Save.journal_directory(2).path_join(slot2_id + ".journal")))
	assert(game._save_snapshot_to_slot(5).is_empty())
	var slot5_id: String = game.journal.id
	assert(slot5_id != slot2_id and slot5_id != slot1_id)
	assert(game.journal.storage_directory == Save.journal_directory(5))

	# Advancing Slot 5 must never mutate Slot 1's journal.
	game._request_deployment_preset()
	assert(game._save_snapshot().is_empty())
	var slot1_saved := Save.read(Save.slot_path(1))
	assert(not slot1_saved.has("error"))
	var slot1_check := Journal.new()
	slot1_check.storage_directory = Save.journal_directory(1)
	assert(slot1_check.restore(slot1_saved.journal, slot1_saved.state).is_empty())

	# 3. Cleanup waits when an occupied slot is unreadable, then prunes unreferenced retired files.
	assert(game._set_active_save_slot(2))
	game._load_match()
	game.state.revision += 1
	assert(game._save_snapshot_to_slot(2).is_empty())
	var retired_candidate_id: String = game.journal.id
	var retired_candidate_path: String = game.journal.path()
	assert(game.journal._compact(1).is_empty())
	assert(retired_candidate_id in game.journal.retired_ids)

	# Corrupt Slot 3 temporarily -> prune must defer deleting retired_candidate_path.
	var corrupt_file := FileAccess.open(Save.slot_path(3), FileAccess.WRITE)
	corrupt_file.store_string("unreadable-slot-3")
	corrupt_file.close()
	game.journal.prune_retired_files()
	assert(FileAccess.file_exists(retired_candidate_path), "Cleanup must wait when any occupied slot cannot be read")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Save.slot_path(3)))

	# Overwrite Slot 2 primary AND backup with the compacted journal -> retired_candidate_id is now unreferenced!
	assert(game._save_snapshot_to_slot(2).is_empty())
	# First overwrite creates .bak referencing old Slot 2 journal; second overwrite rotates .bak to compacted journal.
	game.state.revision += 1
	assert(game._save_snapshot_to_slot(2).is_empty())
	assert(not FileAccess.file_exists(retired_candidate_path), "Unreferenced retired journal must be pruned after primary and backup rotate")

	game.free()
	_cleanup_slots()
	print("JOURNAL COMPACTION AND SLOTS: PASS")
	quit()
