extends RefCounted
## Stateless per-step state invariant oracle for headless soak runs (Tool 2).
## `check(prev, next, command, result)` returns violation strings; empty = valid.
## Missing optional keys in synthetic/minimal states are skipped fail-soft so
## unit tests can probe one invariant at a time, while real match states
## (which carry every key) are checked exhaustively.

const MatchActor = preload("res://scripts/edition_11/match_actor.gd")
const ChapterApproved = preload("res://scripts/edition_11/chapter_approved.gd")
const Stratagems = preload("res://scripts/edition_11/stratagems.gd")

# Canonical phase progression within one (round, turn). Command-phase entry is
# the documented CP-gain window; end_turn -> next turn resets the index.
const PHASE_ORDER := {
	"army_selection": 0, "deployment": 1, "start_turn": 2, "command": 3,
	"movement": 4, "shooting": 5, "charge": 6, "fight": 7, "end_turn": 8,
}
const CP_GAIN_PHASES := ["command", "start_turn"]


static func check(prev: Dictionary, next: Dictionary, command: Dictionary = {}, result: Dictionary = {}) -> Array[String]:
	var violations: Array[String] = []
	if next.is_empty():
		return ["state is empty"]
	_check_cp(prev, next, violations)
	_check_units(next, violations)
	_check_bounds(next, violations)
	_check_progression(prev, next, command, result, violations)
	_check_stratagem_uses(next, violations)
	_check_redaction(next, violations)
	return violations


static func check_state(state: Dictionary) -> Array[String]:
	return check({}, state)


static func _check_cp(prev: Dictionary, next: Dictionary, violations: Array[String]) -> void:
	var cp: Variant = next.get("cp", null)
	if not cp is Dictionary:
		return
	for player: int in [1, 2]:
		if not (cp as Dictionary).has(player):
			continue
		var value := int(cp[player])
		if value < 0:
			violations.append("player %d CP is negative (%d)" % [player, value])
		var prev_cp: Variant = prev.get("cp", null)
		if prev_cp is Dictionary and (prev_cp as Dictionary).has(player):
			var before := int(prev_cp[player])
			if value > before:
				var same_phase := str(prev.get("phase", "")) == str(next.get("phase", ""))
				var gained_phase := str(next.get("phase", "")) in CP_GAIN_PHASES
				if same_phase and not gained_phase:
					violations.append(
						"player %d CP increased %d->%d outside Command phase (phase=%s)"
						% [player, before, value, str(next.get("phase", ""))])


static func _check_units(state: Dictionary, violations: Array[String]) -> void:
	var units: Variant = state.get("units", null)
	if not units is Dictionary:
		return
	for mid: Variant in units:
		var unit: Variant = units[mid]
		if not unit is Dictionary:
			violations.append("unit %s is not a dictionary" % str(mid))
			continue
		var wounds := int(unit.get("wounds", 0))
		if wounds < 0:
			violations.append("unit %s has negative wounds (%d)" % [str(mid), wounds])
		if unit.has("max_wounds"):
			var max_wounds := int(unit.max_wounds)
			if wounds > max_wounds:
				violations.append("unit %s wounds %d exceed max_wounds %d" % [str(mid), wounds, max_wounds])
		if wounds <= 0 and bool(unit.get("active", false)):
			violations.append("destroyed unit %s still carries the active flag" % str(mid))


static func _check_bounds(state: Dictionary, violations: Array[String]) -> void:
	var units: Variant = state.get("units", null)
	var board: Variant = state.get("board_size", null)
	if not units is Dictionary or not (board is Vector2 or board is Vector2i):
		return
	var size := Vector2(board)
	var half := size * 0.5 + Vector2(1.0, 1.0)
	for mid: Variant in units:
		var unit: Variant = units[mid]
		if not unit is Dictionary:
			continue
		if int(unit.get("wounds", 0)) <= 0 or not bool(unit.get("on_battlefield", true)):
			continue
		if not unit.get("position") is Vector2:
			continue
		var pos: Vector2 = unit.position
		if pos.x < -half.x or pos.x > half.x or pos.y < -half.y or pos.y > half.y:
			violations.append("unit %s at %s is outside battlefield bounds +/-%s" % [str(mid), str(pos), str(half)])


static func _check_progression(prev: Dictionary, next: Dictionary, command: Dictionary, result: Dictionary, violations: Array[String]) -> void:
	if prev.is_empty():
		return
	var accepted := str(result.get("error", "")).is_empty()
	var prev_rev := int(prev.get("revision", 0))
	var next_rev := int(next.get("revision", 0))
	if accepted and next_rev <= prev_rev:
		violations.append("accepted command did not increment revision (%d -> %d, kind=%s)" % [prev_rev, next_rev, str(command.get("kind", ""))])
	if next_rev < prev_rev:
		violations.append("revision regressed (%d -> %d)" % [prev_rev, next_rev])
	var prev_round := int(prev.get("round", 1))
	var next_round := int(next.get("round", 1))
	if next_round < prev_round:
		violations.append("round regressed (%d -> %d)" % [prev_round, next_round])
	if next_round == prev_round and int(prev.get("turn", 1)) == int(next.get("turn", 1)):
		var prev_phase := str(prev.get("phase", ""))
		var next_phase := str(next.get("phase", ""))
		if PHASE_ORDER.has(prev_phase) and PHASE_ORDER.has(next_phase) and int(PHASE_ORDER[next_phase]) < int(PHASE_ORDER[prev_phase]):
			violations.append("phase regressed within turn (%s -> %s)" % [prev_phase, next_phase])
	if int(next.get("test_winner", 0)) == 0 and next_round <= 5 and next.has("phase"):
		var actor := MatchActor.player(next)
		if actor not in [1, 2]:
			violations.append("no valid match actor (%d) while match is active (phase=%s, round=%d)" % [actor, str(next.get("phase", "")), next_round])


static func _check_stratagem_uses(state: Dictionary, violations: Array[String]) -> void:
	var stratagems: Variant = state.get("stratagems", null)
	if not stratagems is Dictionary:
		return
	var uses: Variant = stratagems.get("uses", null)
	if not uses is Array:
		return
	var per_phase: Dictionary = {}
	var per_battle: Dictionary = {}
	for use_var: Variant in uses:
		if not use_var is Dictionary:
			continue
		var use: Dictionary = use_var
		var player := int(use.get("player", 0))
		var name := str(use.get("stratagem", ""))
		if name.is_empty():
			continue
		var phase_key := str(use.get("phase_key", ""))
		var key := "%d|%s|%s" % [player, name, phase_key]
		per_phase[key] = int(per_phase.get(key, 0)) + 1
		# Re-rolls share one spec entry but are legitimately spent several
		# times per phase, so only the once-per-battle core stratagem
		# (Insane Bravery) is phase-uniqueness-checked here; the per-battle
		# count below covers every spec with once_per_battle=true.
		if per_phase[key] > 1 and name == "insane-bravery":
			violations.append("once-per-battle stratagem %s used %d times in one phase (player %d)" % [name, int(per_phase[key]), player])
		var battle_key := "%d|%s" % [player, name]
		per_battle[battle_key] = int(per_battle.get(battle_key, 0)) + 1
		var spec2: Dictionary = Stratagems.SUPPORTED.get(name, {})
		if bool(spec2.get("once_per_battle", false)) and int(per_battle[battle_key]) > 1:
			violations.append("once-per-battle stratagem %s used %d times (player %d)" % [name, int(per_battle[battle_key]), player])


static func _check_redaction(state: Dictionary, violations: Array[String]) -> void:
	var mission: Variant = state.get("mission", null)
	if not mission is Dictionary:
		return
	var stage := str(mission.get("stage", ""))
	var tactical := false
	var mode_var: Variant = mission.get("secondary_mode", null)
	if mode_var != null:
		tactical = str(mode_var) == "tactical"
	var has_sealed := stage == "force-disposition-sealed"
	if not has_sealed and not tactical:
		return
	var sealed: Variant = mission.get("sealed_force_disposition_choices", null)
	for player: int in [1, 2]:
		var pub: Dictionary = ChapterApproved.public_state(state, player)
		var opponent := 2 if player == 1 else 1
		if sealed is Dictionary and (sealed as Dictionary).has(opponent):
			var secret: Variant = sealed[opponent]
			if secret != null and str(secret) != "":
				var pub_mission: Variant = pub.get("mission", {})
				var pub_sealed: Variant = pub_mission.get("sealed_force_disposition_choices", {}) if pub_mission is Dictionary else {}
				if pub_sealed is Dictionary and str(pub_sealed.get(opponent, "")) == str(secret):
					violations.append("public_state for player %d leaks opponent sealed Force Disposition choice" % player)
		if pub == state:
			violations.append("public_state for player %d returned the unredacted state while secrets are pending" % player)
