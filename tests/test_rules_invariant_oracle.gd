extends SceneTree
## Tool 2 unit tests: RulesInvariantOracle catches synthetic violations and
## passes clean transitions.

const Oracle = preload("res://scripts/edition_11/rules_invariant_oracle.gd")

var failures := 0


func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1


func _initialize() -> void:
	call_deferred("run")


func base_state() -> Dictionary:
	return {
		"revision": 5, "round": 1, "turn": 1, "phase": "movement", "test_winner": 0, "active": 1,
		"cp": {1: 1, 2: 1},
		"board_size": Vector2(43, 43),
		"units": {100: {"wounds": 2, "max_wounds": 3, "position": Vector2(-5, -5), "owner": 1, "squad": 1, "on_battlefield": true}},
		"squads": {1: {"owner": 1}},
		"stratagems": {"uses": [{"player": 1, "squad": 1, "stratagem": "command-re-roll", "phase_key": "1:movement", "turn": 1}]},
		"mission": {},
	}


func prev_state() -> Dictionary:
	var s := base_state()
	s.revision = 4
	return s


func has_violation(violations: Array[String], needle: String) -> bool:
	for v: String in violations:
		if needle in v:
			return true
	return false


func run() -> void:
	var ok_result := {"error": ""}
	var cmd := {"kind": "advance-phase"}

	# Clean transition passes.
	var clean := Oracle.check(prev_state(), base_state(), cmd, ok_result)
	check(clean.is_empty(), "clean transition passes oracle: %s" % str(clean))

	# Negative CP.
	var neg := base_state()
	neg.cp = {1: -1, 2: 1}
	check(has_violation(Oracle.check(prev_state(), neg, cmd, ok_result), "negative"), "negative CP flagged")

	# CP increase inside the same non-Command phase.
	var gain_prev := prev_state()
	gain_prev.cp = {1: 0, 2: 1}
	var gain := base_state()
	gain.cp = {1: 2, 2: 1}
	check(has_violation(Oracle.check(gain_prev, gain, cmd, ok_result), "increased"), "out-of-phase CP gain flagged")

	# CP gain entering Command in a new turn is the documented window.
	var cmd_prev := prev_state()
	cmd_prev.phase = "fight"
	cmd_prev.turn = 1
	cmd_prev.cp = {1: 0, 2: 1}
	var cmd_next := base_state()
	cmd_next.phase = "command"
	cmd_next.turn = 2
	cmd_next.cp = {1: 1, 2: 1}
	cmd_next.active = 2
	var cmd_violations := Oracle.check(cmd_prev, cmd_next, cmd, ok_result)
	check(not has_violation(cmd_violations, "increased"), "Command-phase CP gain allowed: %s" % str(cmd_violations))

	# Wounds above max.
	var over := base_state()
	over.units[100].wounds = 9
	check(has_violation(Oracle.check(prev_state(), over, cmd, ok_result), "exceed"), "wounds > max_wounds flagged")

	# Negative wounds.
	var under := base_state()
	under.units[100].wounds = -1
	check(has_violation(Oracle.check(prev_state(), under, cmd, ok_result), "negative wounds"), "negative wounds flagged")

	# Accepted command that does not increment revision (stall).
	var stalled := base_state()
	stalled.revision = 4
	check(has_violation(Oracle.check(prev_state(), stalled, cmd, ok_result), "revision"), "stalled revision flagged")

	# Phase regression within the same turn.
	var regress_prev := prev_state()
	regress_prev.phase = "shooting"
	check(has_violation(Oracle.check(regress_prev, base_state(), cmd, ok_result), "phase regressed"), "phase regression flagged")

	# Once-per-battle stratagem used twice in one phase.
	var dup := base_state()
	var use := {"player": 1, "squad": 1, "stratagem": "insane-bravery", "phase_key": "1:command", "turn": 1}
	dup.stratagems.uses = [use, use.duplicate(true)]
	check(has_violation(Oracle.check(prev_state(), dup, cmd, ok_result), "once-per-battle"), "duplicate once-per-battle stratagem flagged")

	# Out-of-bounds living model.
	var oob := base_state()
	oob.units[100].position = Vector2(40, 0)
	check(has_violation(Oracle.check(prev_state(), oob, cmd, ok_result), "outside battlefield"), "out-of-bounds model flagged")

	# Destroyed-but-active zombie model.
	var zombie := base_state()
	zombie.units[100].wounds = 0
	zombie.units[100].active = true
	check(has_violation(Oracle.check(prev_state(), zombie, cmd, ok_result), "active flag"), "destroyed active model flagged")

	# Sealed Force Disposition secret must not survive public_state unredacted.
	var leak := base_state()
	leak.mission = {"stage": "force-disposition-sealed", "sealed_force_disposition_choices": {1: "take-and-hold", 2: "purge-the-foe"}}
	var leak_violations := Oracle.check(prev_state(), leak, cmd, ok_result)
	check(has_violation(leak_violations, "redact") or has_violation(leak_violations, "leaks"), "unredacted sealed state flagged: %s" % str(leak_violations))

	print("RulesInvariantOracle checks: %d failures" % failures)
	quit(0 if failures == 0 else 1)
