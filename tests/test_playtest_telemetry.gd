extends SceneTree
const TelemetryScript = preload("res://scripts/ui/playtest_telemetry.gd")
var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _initialize() -> void:
	var telemetry = TelemetryScript.new()
	check(not telemetry.is_enabled(), "telemetry disabled by default")
	telemetry.phase_transition(1, "movement", 1200, 4)
	check(telemetry.pending_count() == 0, "disabled telemetry records nothing")

	var root_dir := "user://playtest-telemetry-test-%d" % Time.get_ticks_usec()
	telemetry.configure(true, root_dir)
	check(telemetry.is_enabled(), "telemetry enabled after configure")
	check(not telemetry.session_path.is_empty(), "session path assigned")
	telemetry.phase_transition(2, "shooting", 3400, 7)
	telemetry.illegal_action_attempt("shoot", "out_of_range", "shooting")
	telemetry.decision_cancelled("attack-plan", 850)
	telemetry.preview_inspected("bolt-rifle", 3)
	telemetry.record("phase_transition", {"round": 2, "phase": "shooting", "duration_ms": 10, "clicks": 1, "password": "must-not-persist"})
	telemetry.batch_move("movement", 6, 5, 1)
	telemetry.reaction_autopass("phase", "unit-actions", "movement")
	check(telemetry.pending_count() == 7, "seven records buffered")
	var entries := telemetry.entries()
	check(str(entries[0].get("kind", "")) == "phase_transition", "record kind preserved")
	check(str(entries[1].get("action_kind", "")) == "shoot", "illegal attempt stores action_kind without clobbering record kind")
	check(not entries[4].has("password"), "non-allowlisted fields are dropped")
	check(str(entries[5].get("kind", "")) == "batch_move" and int(entries[5].get("moved", -1)) == 5 and int(entries[5].get("blocked", -1)) == 1, "batch_move record keeps allowlisted counts")
	check(str(entries[6].get("kind", "")) == "reaction_autopass" and str(entries[6].get("mode", "")) == "phase" and str(entries[6].get("source", "")) == "unit-actions" and str(entries[6].get("phase", "")) == "movement", "reaction_autopass record keeps mode/source/phase")
	var flush_error := telemetry.flush()
	check(flush_error.is_empty(), "flush succeeds: %s" % flush_error)
	check(telemetry.pending_count() == 0, "buffer cleared after flush")
	check(FileAccess.file_exists(telemetry.session_path), "session jsonl written")
	var text := FileAccess.get_file_as_string(telemetry.session_path)
	var lines := text.strip_edges().split("\n")
	check(lines.size() == 7, "jsonl has seven lines, got %d" % lines.size())
	for line: String in lines:
		var parsed: Variant = JSON.parse_string(line)
		check(parsed is Dictionary, "jsonl line parses as object")
	check(text.contains("out_of_range"), "reason code persisted")
	check(not text.contains("must-not-persist"), "PII-ish extra field never persisted")

	print("Playtest telemetry checks: %d failures" % failures)
	quit(0 if failures == 0 else 1)
