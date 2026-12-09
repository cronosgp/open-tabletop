extends SceneTree
## Verifies deterministic save-version migration (v1 -> v2), legacy v0 rejection,
## future-version refusal without .bak rollback, and corrupt-primary fallback to v1 .bak.

const Save = preload("res://scripts/match_save.gd")
const Migrations = preload("res://scripts/match_save_migrations.gd")
const Launch = preload("res://tests/fixtures/controlled_model_preparer.gd")

func _initialize() -> void:
	call_deferred("run")

func _write_raw_save(path: String, payload: Dictionary) -> void:
	var bytes := var_to_bytes(payload)
	var dir := ProjectSettings.globalize_path(path.get_base_dir())
	assert(DirAccess.make_dir_recursive_absolute(dir) == OK)
	var file := FileAccess.open(path, FileAccess.WRITE)
	assert(file != null)
	file.store_buffer(bytes.hex_encode().sha256_text().to_ascii_buffer())
	file.store_buffer(bytes)
	file.close()

func run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	assert(Launch.start_tactical_with_fallbacks(game))
	game._request_deployment_preset()
	var state: Dictionary = game.state.duplicate(true)
	var full_config: Dictionary = game._save_config()
	var rng_state := 987654321
	var journal_checkpoint: Dictionary = game.journal.checkpoint()

	# Build a v1 save missing newer optional config booleans (simulating older build).
	var v1_config := full_config.duplicate(true)
	for omitted_key: String in ["core_stratagems", "checked_rosters", "official_mission", "movement_rerolls", "attack_rerolls"]:
		v1_config.erase(omitted_key)
	var v1_payload := {
		"version": 1,
		"state": state,
		"config": v1_config,
		"rng_state": rng_state,
		"attack_draft": {},
		"session": {},
		"journal": journal_checkpoint,
	}

	var v1_path := "user://matches/migration-v1-%d.save" % OS.get_process_id()
	_write_raw_save(v1_path, v1_payload)
	var migrated_read := Save.read(v1_path)
	assert(not migrated_read.has("error"), "Valid v1 save must migrate cleanly: " + str(migrated_read.get("error", "")))
	assert(int(migrated_read.get("version", 0)) == Save.VERSION)
	assert(int(migrated_read.get("migrated_from_version", 0)) == 1)
	assert(migrated_read.get("schema_migrations", []) == [1])
	assert(migrated_read.state == state, "Migration must not alter gameplay state or invalidate journal hashes")
	assert(int(migrated_read.rng_state) == rng_state)
	assert(migrated_read.journal == journal_checkpoint)
	assert(migrated_read.config.get("core_stratagems") == full_config.get("core_stratagems"))
	assert(migrated_read.config.get("attack_rerolls") == full_config.get("attack_rerolls"))
	assert(migrated_read.config.get("movement_rerolls") == full_config.get("movement_rerolls"))
	assert(migrated_read.config.get("checked_rosters") == full_config.get("checked_rosters"))
	assert(migrated_read.config.get("official_mission") == full_config.get("official_mission"))

	# Full end-to-end MatchLoader resume from the migrated v1 file.
	game.match_save_path = v1_path
	game.state = game.Rules.initial_state()
	game.rng.randomize()
	game._load_match()
	assert(game.resume_succeeded, "Migrated v1 save must resume through MatchLoader: " + game.status.text)
	assert(game.state == state and game.rng.state == rng_state)

	# Corrupt primary with valid v1 .bak -> recovers from .bak and migrates to v2!
	assert(DirAccess.copy_absolute(ProjectSettings.globalize_path(v1_path), ProjectSettings.globalize_path(v1_path + ".bak")) == OK)
	var corrupt := FileAccess.open(v1_path, FileAccess.WRITE)
	corrupt.store_string("corrupt-primary")
	corrupt.close()
	var recovered := Save.read(v1_path)
	assert(not recovered.has("error") and bool(recovered.get("recovered_from_backup", false)))
	assert(int(recovered.get("version", 0)) == Save.VERSION and int(recovered.get("migrated_from_version", 0)) == 1)

	# Future primary version (VERSION + 1) refuses to load AND refuses to roll back to valid .bak.
	var future_payload := v1_payload.duplicate(true)
	future_payload["version"] = Save.VERSION + 1
	_write_raw_save(v1_path, future_payload)
	var future_read := Save.read(v1_path)
	assert(future_read.get("error", "") == "Incompatible save version.")
	assert(not bool(future_read.get("recovered_from_backup", false)))

	# Unsupported v0 fails closed.
	var v0_res := Migrations.migrate({"version": 0, "state": {}, "config": {}, "rng_state": 0, "attack_draft": {}})
	assert(v0_res.get("error", "") == "Incompatible save version.")

	for cleanup_path: String in [v1_path, v1_path + ".bak", v1_path + ".tmp"]:
		if FileAccess.file_exists(cleanup_path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(cleanup_path))
	game.free()
	print("SAVE MIGRATION: PASS")
	quit()
