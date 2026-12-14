extends RefCounted
## Deterministic Heuristic Solo Practice AI Opponent (M11-C).
## Never mutates state directly; submits every action strictly through MatchCommandService.

const Combat = preload("res://scripts/edition_11/combat_scenario.gd")
const FactionInteractiveActions = preload("res://scripts/edition_11/faction_interactive_actions.gd")
const MatchCommandService = preload("res://scripts/edition_11/match_command_service.gd")
const PendingDecisions = preload("res://scripts/edition_11/pending_decision_registry.gd")

var _attempted: Dictionary = {}
var illegal_commands := 0
var last_error := ""
var last_command: Dictionary = {}
## No-progress stall tracking (Milestone A): identical (turn, phase,
## revision) seen repeatedly means commands are not advancing the match
## (e.g. the Necrons round-2 command-phase loop); force clean progression.
var _stall_key := ""
var _stall_count := 0
## Deployment nudge destinations already tried this match (squad:model:x:y
## rounded): prevents placement ping-pong loops when suggested deployment
## keeps failing (e.g. coherency) and nudges alone never progress the match.
var _deploy_nudge_tried: Dictionary = {}
## Simulated placement points by (turn, action, model, target, anchor,
## window placements): _choice_point deep-duplicates the state per
## candidate, so caching keeps multi-model placement windows affordable.
var _point_cache: Dictionary = {}

func reset() -> void:
	_attempted.clear()
	illegal_commands = 0
	last_error = ""
	last_command = {}
	_stall_key = ""
	_stall_count = 0
	_deploy_nudge_tried.clear()
	_point_cache.clear()

func step(state: Dictionary, ai_player: int, roller: Callable = Callable()) -> Dictionary:
	if int(state.get("test_winner", 0)) != 0 or int(state.get("round", 1)) > 5:
		return {"acted": false, "reason": "match_over", "error": ""}
	var actor := Combat.actor(state)
	if actor != ai_player:
		return {"acted": false, "reason": "not_actor", "error": ""}
	var rev := int(state.get("revision", 0))

	# 0. No-progress guard: same turn/phase/revision three steps running
	# means the chosen commands are not advancing the match. Force clean
	# phase progression instead of looping.
	var stall_key := "%d:%s:%d:%d" % [int(state.get("turn", 1)), str(state.get("phase", "")), rev, ai_player]
	if stall_key == _stall_key:
		_stall_count += 1
	else:
		_stall_key = stall_key
		_stall_count = 1
	if _stall_count >= 3:
		_stall_count = 0
		_stall_key = ""
		return _force_progression(state, ai_player, roller)

	# 1. Projected decision windows in MatchActor precedence order
	var win := _handle_pending_decisions(state, ai_player, rev, roller)
	if not win.is_empty():
		return win

	# 1b. Selective live faction stratagem/interactive use (Milestone B):
	# at most one affordable activation per (turn, phase), preferring the
	# cheapest descriptor; failures fall through to the phase handler.
	var faction_win := _try_faction_action(state, ai_player, rev, roller)
	if not faction_win.is_empty():
		return faction_win

	# 2. Phase progression handlers
	var phase := str(state.get("phase", ""))
	if phase == "deployment":
		return _step_deployment(state, ai_player, rev, roller)
	if phase == "movement":
		return _step_movement(state, ai_player, rev, roller)
	if phase == "shooting":
		return _step_shooting(state, ai_player, rev, roller)
	if phase == "charge":
		return _step_charge(state, ai_player, rev, roller)
	if phase == "fight":
		return _step_fight(state, ai_player, rev, roller)

	return _exec(state, ai_player, {"kind": MatchCommandService.ADVANCE_PHASE, "revision": rev}, roller)

func play_full_match(state: Dictionary, roller: Callable = Callable(), max_steps: int = 1500) -> Dictionary:
	reset()
	var steps := 0
	var stalled := false
	while steps < max_steps and int(state.get("test_winner", 0)) == 0 and int(state.get("round", 1)) <= 5:
		var actor := Combat.actor(state)
		if actor not in [1, 2]:
			stalled = true
			last_error = "No valid match actor (%d)" % actor
			break
		var res := step(state, actor, roller)
		steps += 1
		if not bool(res.get("acted", false)):
			stalled = true
			break
	return {
		"completed": not stalled and (int(state.get("test_winner", 0)) != 0 or int(state.get("round", 1)) > 5),
		"steps": steps,
		"round": int(state.get("round", 1)),
		"winner": int(state.get("test_winner", 0)),
		"illegal_commands": illegal_commands,
		"last_error": last_error,
	}

## Clean progression escape hatch used by the no-progress guard: finish any
## pending movement, otherwise advance the phase. Never synthesizes a
## decision choice; if a decision window blocks progression the advance
## error surfaces through the normal _exec path.
func _try_faction_action(state: Dictionary, ai_player: int, rev: int, roller: Callable) -> Dictionary:
	var phase := str(state.get("phase", ""))
	if phase == "deployment":
		return {}
	var key := "faction-action:%d:%s:%d" % [int(state.get("turn", 1)), phase, ai_player]
	if _was_tried(key):
		return {}
	var cp := int(state.get("cp", {}).get(ai_player, state.get("cp", {}).get(str(ai_player), 0)))
	if cp < 1:
		return {}
	var options := FactionInteractiveActions.available_actions(state, ai_player)
	if options.is_empty():
		return {}
	# Cheapest descriptor first (stable order from the dispatcher).
	var best: Dictionary = options[0]
	for row: Dictionary in options:
		if int(row.get("cp_cost", 0)) < int(best.get("cp_cost", 0)):
			best = row
	_mark_tried(key)
	var command := {"kind": MatchCommandService.FACTION_INTERACTIVE_ACTION, "action_id": str(best.get("action_id", "")), "squad": int(best.get("squad", -1)), "target_squad": int(best.get("target_squad", -1)), "option": str(best.get("option", "")), "capability_id": str(best.get("capability_id", "")), "faction_id": str(best.get("faction_id", "")), "revision": rev}
	var res := _exec(state, ai_player, command, roller, false)
	if bool(res.get("acted", false)):
		return res
	return {}


func _force_progression(state: Dictionary, ai_player: int, roller: Callable) -> Dictionary:
	var rev := int(state.get("revision", 0))
	if not state.get("pending_move", {}).is_empty():
		var fin := _exec(state, ai_player, {"kind": MatchCommandService.FINISH_MOVEMENT, "cancel": false, "revision": rev}, roller, false)
		if bool(fin.get("acted", false)):
			return fin
		return _exec(state, ai_player, {"kind": MatchCommandService.FINISH_MOVEMENT, "cancel": true, "revision": int(state.get("revision", rev))}, roller, false)
	if not state.get("pending_contact", {}).is_empty():
		var fin2 := _exec(state, ai_player, {"kind": MatchCommandService.FINISH_CONTACT, "cancel": false, "revision": rev}, roller, false)
		if bool(fin2.get("acted", false)):
			return fin2
		return _exec(state, ai_player, {"kind": MatchCommandService.FINISH_CONTACT, "cancel": true, "revision": int(state.get("revision", rev))}, roller, false)
	if str(state.get("phase", "")) == "deployment":
		return _step_deployment(state, ai_player, rev, roller)
	return _exec(state, ai_player, {"kind": MatchCommandService.ADVANCE_PHASE, "revision": rev}, roller, false)


func _exec(state: Dictionary, ai_player: int, command: Dictionary, roller: Callable, count_failure_as_illegal: bool = true) -> Dictionary:
	last_command = command.duplicate(true)
	var out := MatchCommandService.execute(state, ai_player, command, roller)
	var err := str(out.get("error", ""))
	if not err.is_empty():
		last_error = err
		if count_failure_as_illegal:
			illegal_commands += 1
		return {"acted": false, "error": err, "command": command}
	return {"acted": true, "error": "", "command": command, "message": str(out.get("message", ""))}

func _handle_pending_decisions(state: Dictionary, ai_player: int, rev: int, roller: Callable) -> Dictionary:
	var decision := PendingDecisions.current(state, [
		"mission-preparation", "awakened-attachment", "reanimation",
		"combat-doctrines", "unit-actions", "oath-of-moment", "vowed-target",
		"stratagems", "damage-allocation", "coherency", "escape-wounds",
	])
	if decision.is_empty():
		# Fallback raw legacy windows without projected options
		var hz: Dictionary = state.get("pending_hazard", {})
		if not hz.is_empty() and int(hz.get("player", -1)) == ai_player:
			var hz_eligible := Combat.Hazard.eligible(state)
			if not hz_eligible.is_empty():
				return _exec(state, ai_player, {"kind": MatchCommandService.ALLOCATE_DAMAGE, "model": hz_eligible[0], "revision": rev}, roller)
		if (
			Combat.UnitActions.actor(state) == ai_player
			or Combat.UnitActions.phase_decision_actor(state) == ai_player
			or Combat.DetachmentStratagems.shooting_reaction_actor(state) == ai_player
			or Combat.CoreReactions.actor(state) == ai_player
		):
			var raw_choices: Array = Combat.unit_choices(state, ai_player)
			if raw_choices.is_empty() and Combat.CoreReactions.actor(state) == ai_player:
				# Core reaction windows (Fire Overwatch / Heroic Intervention)
				# are not always projected through unit_choices; query the
				# reaction module directly so the window cannot stall play.
				raw_choices = Combat.CoreReactions.choices(state, ai_player)
			if not raw_choices.is_empty():
				var picked_raw: Dictionary = _pick_raw_choice(raw_choices, int(state.get("turn", 1)))
				var raw_point := _choice_point(state, ai_player, {"kind": MatchCommandService.SELECT_UNIT_CHOICE, "choice": picked_raw, "point": Vector2.ZERO, "revision": rev})
				return _exec(state, ai_player, {"kind": MatchCommandService.SELECT_UNIT_CHOICE, "choice": picked_raw, "point": raw_point, "revision": rev}, roller)
		return {}
	if int(decision.get("priority_player_id", -1)) != ai_player:
		return {}
	var options: Array = decision.get("legal_options", [])
	if options.is_empty():
		return {}
	var source := str(decision.get("source", ""))
	var dec_id := str(decision.get("decision_id", ""))
	var turn_now := int(state.get("turn", 1))
	var chosen: Dictionary = _pick_option(source, options, dec_id, turn_now)
	var opt_id := str(chosen.get("id", ""))
	_mark_tried(_opt_key(turn_now, source, chosen))

	match source:
		"combat-doctrines":
			return _exec(state, ai_player, {"kind": MatchCommandService.SELECT_DOCTRINE, "doctrine": str(chosen.get("value", "none")), "decision_id": dec_id, "option_id": opt_id, "revision": rev}, roller)
		"oath-of-moment":
			return _exec(state, ai_player, {"kind": MatchCommandService.SELECT_OATH_TARGET, "target": int(chosen.get("target", -1)), "decision_id": dec_id, "option_id": opt_id, "revision": rev}, roller)
		"vowed-target":
			return _exec(state, ai_player, {"kind": MatchCommandService.SELECT_VOWED_OBJECTIVE, "target": int(chosen.get("target", -1)), "decision_id": dec_id, "option_id": opt_id, "revision": rev}, roller)
		"awakened-attachment":
			return _exec(state, ai_player, {"kind": MatchCommandService.SELECT_AWAKENED_ATTACHMENT, "bodyguard": int(chosen.get("target", -1)), "decision_id": dec_id, "option_id": opt_id, "revision": rev}, roller)
		"damage-allocation":
			return _exec(state, ai_player, {"kind": MatchCommandService.ALLOCATE_DAMAGE, "model": int(chosen.get("model", -1)), "decision_id": dec_id, "option_id": opt_id, "revision": rev}, roller)
		"coherency":
			return _exec(state, ai_player, {"kind": MatchCommandService.REMOVE_COHERENCY, "model": int(chosen.get("model", -1)), "decision_id": dec_id, "option_id": opt_id, "revision": rev}, roller)
		"escape-wounds":
			var esc_env := {"_decision_type": MatchCommandService.ESCAPE_WOUND_DECISION_ENVELOPE, "decision_id": dec_id, "option_id": opt_id, "choice": _option_to_choice(chosen)}
			return _exec(state, ai_player, {"kind": MatchCommandService.ALLOCATE_ESCAPE_WOUND, "choice": esc_env, "revision": rev}, roller)
		"stratagems":
			# Validate any paid re-roll against the engine before submitting;
			# an unavailable stratagem (CP, window flag, wrong roll kind)
			# falls back to accepting the current result instead of stalling.
			var strat_id := str(chosen.get("value", ""))
			if not strat_id.is_empty():
				var use_err := Combat.Stratagems.use_error(state, ai_player, int(chosen.get("target", -1)), strat_id, rev)
				if not use_err.is_empty():
					for fallback_var: Variant in options:
						var fallback: Dictionary = fallback_var
						if str(fallback.get("value", "")).is_empty():
							chosen = fallback
							opt_id = str(chosen.get("id", ""))
							break
			var st_env := {"_decision_type": MatchCommandService.STRATAGEM_DECISION_ENVELOPE, "decision_id": dec_id, "option_id": opt_id, "choice": _option_to_choice(chosen)}
			return _exec(state, ai_player, {"kind": MatchCommandService.COMMAND_REACTION, "choice": st_env, "revision": rev}, roller)
		"reanimation":
			return _exec_reanimation_options(state, ai_player, options, dec_id, chosen, turn_now, rev, roller)
		"mission-preparation", "unit-actions":
			var raw_choices := Combat.unit_choices(state, ai_player)
			var matched_choice := _match_unit_choice_in(raw_choices, chosen)
			var u_env := {"_decision_type": MatchCommandService.UNIT_CHOICE_ENVELOPE, "decision_id": dec_id, "option_id": opt_id, "choice": matched_choice}
			var u_pt := Vector2.ZERO
			if str(chosen.get("action", "")) == "ingress-place":
				u_pt = _ingress_point(state, int(chosen.get("model", -1)))
			elif str(chosen.get("action", "")).ends_with("-place"):
				u_pt = _choice_point(state, ai_player, {"kind": MatchCommandService.SELECT_UNIT_CHOICE, "choice": u_env, "point": Vector2.ZERO, "revision": rev})
			var u_res := _exec(state, ai_player, {"kind": MatchCommandService.SELECT_UNIT_CHOICE, "choice": u_env, "point": u_pt, "revision": rev}, roller, options.size() <= 1)
			if bool(u_res.get("acted", false)) or options.size() <= 1:
				return u_res
			var setup_err := str(u_res.get("error", ""))
			var candidates := _ordered_setup_fallbacks(state, ai_player, options, dec_id, setup_err, source)
			for alt: Dictionary in candidates:
				var alt_id := str(alt.get("id", ""))
				_mark_tried(_opt_key(turn_now, source, alt))
				if str(alt.get("action", "")) == "attach":
					_mark_tried("attach:%d:%d" % [ai_player, int(alt.get("model", -1))])
				var alt_choice := _match_unit_choice_in(raw_choices, alt)
				var alt_env := {"_decision_type": MatchCommandService.UNIT_CHOICE_ENVELOPE, "decision_id": dec_id, "option_id": alt_id, "choice": alt_choice}
				var alt_point := Vector2.ZERO
				if str(alt.get("action", "")) == "ingress-place":
					alt_point = _ingress_point(state, int(alt.get("model", -1)))
				elif str(alt.get("action", "")).ends_with("-place"):
					alt_point = _choice_point(state, ai_player, {"kind": MatchCommandService.SELECT_UNIT_CHOICE, "choice": alt_env, "point": Vector2.ZERO, "revision": rev})
				var alt_res := _exec(state, ai_player, {"kind": MatchCommandService.SELECT_UNIT_CHOICE, "choice": alt_env, "point": alt_point, "revision": rev}, roller, false)
				if bool(alt_res.get("acted", false)):
					return alt_res
			illegal_commands += 1
			return u_res
	return {}

## Reanimation resolution with fallbacks: a return placement that overlaps
## is rejected without mutating state, so try nearby free points and then
## the remaining options (pass first) instead of stalling the match.
func _exec_reanimation_options(state: Dictionary, ai_player: int, options: Array, dec_id: String, chosen: Dictionary, turn_now: int, rev: int, roller: Callable) -> Dictionary:
	# Fallbacks must make progress: same-model "unplaceable", then confirm,
	# then pass-like options. Never fall back to another model's "place"
	# option — re-placing an already-previewed model always succeeds as a
	# preview move and loops forever without consuming the decision.
	var ordered: Array = [chosen]
	var same_model_unplaceable: Array = []
	var confirm_options: Array = []
	var pass_options: Array = []
	for opt_var: Variant in options:
		var opt: Dictionary = opt_var
		if opt == chosen:
			continue
		var val := str(opt.get("value", ""))
		var act := str(opt.get("action", ""))
		if val == "unplaceable" and int(opt.get("model", -2)) == int(chosen.get("model", -1)) and int(opt.get("target", -2)) == int(chosen.get("target", -1)):
			same_model_unplaceable.append(opt)
		elif val == "confirm":
			confirm_options.append(opt)
		elif val in ["pass", "none", "decline", "skip"] or act.ends_with("-pass"):
			pass_options.append(opt)
	ordered.append_array(same_model_unplaceable)
	ordered.append_array(confirm_options)
	ordered.append_array(pass_options)
	var last_res: Dictionary = {"acted": false, "error": "Reanimation option unavailable."}
	for opt_var2: Variant in ordered:
		var opt: Dictionary = opt_var2
		_mark_tried(_opt_key(turn_now, "reanimation", opt))
		var env := {"_decision_type": MatchCommandService.REANIMATION_DECISION_ENVELOPE, "decision_id": dec_id, "option_id": str(opt.get("id", "")), "choice": _option_to_choice(opt)}
		for pt: Vector2 in _reanimation_points(state, opt):
			var res := _exec(state, ai_player, {"kind": MatchCommandService.RESOLVE_REANIMATION, "choice": env, "point": pt, "revision": int(state.get("revision", rev))}, roller, false)
			last_res = res
			if bool(res.get("acted", false)):
				return res
	return last_res


func _reanimation_points(state: Dictionary, opt: Dictionary) -> Array[Vector2]:
	var points: Array[Vector2] = [Vector2.ZERO]
	var re_sq := int(opt.get("target", -1))
	if re_sq >= 0 and state.get("squads", {}).has(re_sq) and not _living_squad_models(state, re_sq).is_empty():
		var center := _squad_center(state, re_sq)
		for step_idx: int in range(8):
			var dir := Vector2.from_angle(TAU * float(step_idx) / 8.0)
			points.append(center + dir * 1.0)
			points.append(center + dir * 2.0)
			points.append(center + dir * 3.0)
	return points


func _ordered_setup_fallbacks(state: Dictionary, ai_player: int, options: Array, dec_id: String, setup_err: String, source: String = "") -> Array:
	var prioritized: Array = []
	var remainder: Array = []
	var need_warlord := "Warlord" in setup_err
	var need_attach := "Support" in setup_err or "attach" in setup_err.to_lower()
	var need_reserves := "Reserve" in setup_err or "Drop Pod" in setup_err or "Aircraft" in setup_err
	for alt_var: Variant in options:
		var alt: Dictionary = alt_var
		var alt_id := str(alt.get("id", ""))
		var alt_act := str(alt.get("action", ""))
		var alt_key := "attach:%d:%d" % [ai_player, int(alt.get("model", -1))] if alt_act == "attach" else _opt_key(int(state.get("turn", 1)), source, alt)
		if _was_tried(alt_key) and alt_act != "setup-done":
			continue
		if need_warlord and alt_act == "warlord":
			prioritized.append(alt)
		elif need_attach and alt_act == "attach":
			var m_id := int(alt.get("model", -1))
			var unit: Dictionary = state.get("units", {}).get(m_id, {})
			if not unit.is_empty() and Combat.UnitActions.is_support_identity(state, unit):
				prioritized.push_front(alt)
			else:
				prioritized.append(alt)
		elif need_reserves and "reserve" in alt_act:
			prioritized.append(alt)
		else:
			remainder.append(alt)
	prioritized.append_array(remainder)
	return prioritized

## Tried-option key scoped by turn + option identity fields rather than the
## decision_id: regeneration of decision IDs between resolutions (e.g.
## Reanimation protocols in the Command phase) otherwise defeats tried
## tracking and the bot re-picks the same failing/no-progress option forever.
func _opt_key(turn: int, source: String, opt: Dictionary) -> String:
	# NOTE: projected option ids hash the option's list index, which shifts
	# as options appear/disappear between resolutions — never key on id.
	# Stable identity fields plus the option details (e.g. stratagem die
	# choices) distinguish genuinely different options.
	return "opt:%d:%s:%s:%d:%d:%s:%s" % [turn, source, str(opt.get("action", "")), int(opt.get("target", -1)), int(opt.get("model", -1)), str(opt.get("value", "")), var_to_str(opt.get("details", {}))]


func _pick_option(source: String, options: Array, dec_id: String, turn: int = 0) -> Dictionary:
	# Stratagem reaction windows: keeping the current result (empty value)
	# always progresses the match, so prefer it even when the tried-cache
	# already holds an identical accept from an earlier window this turn.
	if source == "stratagems":
		for opt_var0: Variant in options:
			var opt0: Dictionary = opt_var0
			if str(opt0.get("value", "")).is_empty():
				return opt0
	var fallback: Dictionary = options[0]
	var setup_source := source in ["unit-actions", "mission-preparation"]
	for opt_var: Variant in options:
		var opt: Dictionary = opt_var
		var act := str(opt.get("action", ""))
		var val := str(opt.get("value", ""))
		# setup-done prerequisites (Warlord, attachments, mandatory reserves)
		# are completed by same-step fallbacks after a failure, so allow
		# re-picking it on later steps instead of treating it as exhausted.
		if setup_source and act == "setup-done":
			return opt
		if _was_tried(_opt_key(turn, source, opt)):
			continue
		if source in ["stratagems", "unit-actions"] and (act.ends_with("-pass") or act.ends_with("-decline") or act.ends_with("-skip") or act == "pass" or act == "setup-done" or val in ["decline", "none", "skip", "setup-done"]):
			return opt
		if source == "reanimation" and ("heal" in val or act.ends_with("-pass") or val == "pass"):
			return opt
		if fallback == options[0] and _was_tried(_opt_key(turn, source, fallback)):
			fallback = opt
	for opt_var: Variant in options:
		var opt: Dictionary = opt_var
		if _was_tried(_opt_key(turn, source, opt)):
			continue
		# Voluntary reserves are a last resort during setup declarations:
		# reserving squads just because they are the first untried option
		# can exhaust the half-army cap and block mandatory Aircraft
		# placement at setup-done.
		if setup_source and str(opt.get("action", "")) == "reserve":
			continue
		return opt
	if setup_source:
		for opt_var2: Variant in options:
			var opt2: Dictionary = opt_var2
			if not _was_tried(_opt_key(turn, source, opt2)):
				return opt2
	return fallback

func _raw_choice_key(c: Dictionary, turn: int) -> String:
	return "raw:%d:%s:%d:%d:%s" % [turn, str(c.get("action", "")), int(c.get("model", -1)), int(c.get("target", -1)), str(c.get("value", ""))]


func _pick_raw_choice(choices: Array, turn: int = 1) -> Dictionary:
	# Prefer pass/decline choices, but never re-pick one already tried this
	# turn: a repeatedly failing pass choice is a no-progress loop, so fall
	# through to untried alternatives.
	for c_var: Variant in choices:
		if not c_var is Dictionary:
			continue
		var c: Dictionary = c_var
		if _was_tried(_raw_choice_key(c, turn)):
			continue
		var act := str(c.get("action", ""))
		var val := str(c.get("value", ""))
		if act.ends_with("-pass") or act.ends_with("-decline") or act.ends_with("-skip") or act == "pass" or act == "setup-done" or val in ["decline", "none", "skip", "setup-done"]:
			_mark_tried(_raw_choice_key(c, turn))
			return c
	for c_var2: Variant in choices:
		if not c_var2 is Dictionary:
			continue
		var c2: Dictionary = c_var2
		if not _was_tried(_raw_choice_key(c2, turn)):
			_mark_tried(_raw_choice_key(c2, turn))
			return c2
	return choices[0] if choices[0] is Dictionary else {}

func _match_unit_choice_in(raw_choices: Array, opt: Dictionary) -> Dictionary:
	var act := str(opt.get("action", ""))
	var m_id := int(opt.get("model", -1))
	var t_id := int(opt.get("target", -1))
	var val := str(opt.get("value", ""))
	for c_var: Variant in raw_choices:
		if not c_var is Dictionary:
			continue
		var c: Dictionary = c_var
		if str(c.get("action", "")) == act and int(c.get("model", -1)) == m_id and int(c.get("target", -1)) == t_id and str(c.get("value", "")) == val:
			return c
	return _option_to_choice(opt)

func _option_to_choice(opt: Dictionary) -> Dictionary:
	var c := {
		"action": str(opt.get("action", "")),
		"model": int(opt.get("model", -1)),
		"target": int(opt.get("target", -1)),
		"value": str(opt.get("value", "")),
	}
	var details: Variant = opt.get("details", {})
	if details is Dictionary and not (details as Dictionary).is_empty():
		c["details"] = (details as Dictionary).duplicate(true)
		if (details as Dictionary).has("die"):
			c["die"] = int(details.die)
		if (details as Dictionary).has("enemy_target"):
			c["enemy_target"] = int(details.enemy_target)
	return c

func _ring_nudge_points(mpos: Vector2) -> Array[Vector2]:
	var points: Array[Vector2] = []
	for dist: float in [1.0, 2.0]:
		for step_idx: int in range(8):
			points.append(mpos + Vector2.from_angle(TAU * float(step_idx) / 8.0) * dist)
	return points


func _step_deployment(state: Dictionary, ai_player: int, rev: int, roller: Callable) -> Dictionary:
	var sug := _exec(state, ai_player, {"kind": MatchCommandService.DEPLOYMENT_DEPLOY_SUGGESTED, "revision": rev}, roller, false)
	if bool(sug.get("acted", false)):
		return sug
	# Suggested/preset can fail when a materialized formation overlaps or sits
	# outside the zone; nudge one model to a validated nearby point instead.
	var current_squad := Combat.Deployment.current(state)
	if current_squad >= 0:
		var squad_models := _living_squad_models(state, current_squad)
		# Phase A (simulation-validated): nearest destinations first; a
		# candidate is only placed when preset+confirm pass on a duplicate
		# with that model moved, so a nudge can never trade a zone error
		# for an overlap/coherency error and walk forever.
		for invalid_only_pass: bool in [true, false]:
			for mid: int in squad_models:
				var mpos := Vector2(state.units[mid].position)
				if invalid_only_pass and Combat.Deployment.position_error(state, mid, mpos).is_empty():
					continue
				var candidates: Array[Vector2] = Combat.Deployment.nudge_points(state, ai_player, mid)
				candidates.append_array(_ring_nudge_points(mpos))
				candidates.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.distance_to(mpos) < b.distance_to(mpos))
				for dest: Vector2 in candidates:
					if dest.distance_to(mpos) < 0.05:
						continue
					var dest_key := "sim:%d:%d:%.1f:%.1f" % [current_squad, mid, dest.x, dest.y]
					if _deploy_nudge_tried.has(dest_key):
						continue
					_deploy_nudge_tried[dest_key] = true
					if not Combat.Deployment.position_error(state, mid, dest).is_empty():
						continue
					var sim: Dictionary = state.duplicate(true)
					sim.units[mid].position = dest
					if not Combat.Deployment.preset(sim, ai_player, int(sim.get("revision", rev))).is_empty():
						continue
					if not Combat.Deployment.confirm_error(sim).is_empty():
						continue
					var placed := _exec(state, ai_player, {"kind": MatchCommandService.PLACE_MODEL, "model": mid, "destination": dest, "revision": int(state.get("revision", rev))}, roller, false)
					if bool(placed.get("acted", false)):
						return placed
		# Phase B (fallback): first individually-legal destination, capped
		# per squad so a hopeless formation stalls honestly via preset/
		# confirm instead of walking placements until max_steps.
		var nudge_count := int(_deploy_nudge_tried.get("count:%d" % current_squad, 0))
		if nudge_count < 16:
			for phase_pass: int in range(2):
				for mid2: int in squad_models:
					var mpos2 := Vector2(state.units[mid2].position)
					var own_invalid2 := not Combat.Deployment.position_error(state, mid2, mpos2).is_empty()
					if phase_pass == 0 and not own_invalid2:
						continue
					var candidates2: Array[Vector2] = Combat.Deployment.nudge_points(state, ai_player, mid2) \
						if phase_pass == 0 else _ring_nudge_points(mpos2)
					for dest2: Vector2 in candidates2:
						if dest2.distance_to(mpos2) < 0.05:
							continue
						var dest_key2 := "fb:%d:%d:%.1f:%.1f" % [current_squad, mid2, dest2.x, dest2.y]
						if _deploy_nudge_tried.has(dest_key2):
							continue
						_deploy_nudge_tried[dest_key2] = true
						if Combat.Deployment.position_error(state, mid2, dest2).is_empty():
							var placed2 := _exec(state, ai_player, {"kind": MatchCommandService.PLACE_MODEL, "model": mid2, "destination": dest2, "revision": int(state.get("revision", rev))}, roller, false)
							if bool(placed2.get("acted", false)):
								_deploy_nudge_tried["count:%d" % current_squad] = nudge_count + 1
								return placed2
	var pre := _exec(state, ai_player, {"kind": MatchCommandService.DEPLOYMENT_PRESET, "revision": rev}, roller, false)
	if bool(pre.get("acted", false)):
		var conf := _exec(state, ai_player, {"kind": MatchCommandService.DEPLOYMENT_CONFIRM, "revision": int(state.get("revision", rev))}, roller, false)
		if bool(conf.get("acted", false)):
			return conf
	return _exec(state, ai_player, {"kind": MatchCommandService.DEPLOYMENT_CONFIRM, "revision": rev}, roller)

func _step_movement(state: Dictionary, ai_player: int, rev: int, roller: Callable) -> Dictionary:
	var pm: Dictionary = state.get("pending_move", {})
	if not pm.is_empty():
		var sq := int(pm.get("squad", -1))
		var step_key := "move_place:%d:%d:%d" % [int(state.get("round", 1)), int(state.get("turn", 1)), sq]
		if not _was_tried(step_key):
			_mark_tried(step_key)
			var sq_models := _living_squad_models(state, sq)
			var dest_anchor := _movement_goal_for_squad(state, ai_player, sq)
			for mid: int in sq_models:
				var u: Dictionary = state.units[mid]
				var pos := Vector2(u.position)
				var delta_v := dest_anchor - pos
				var dist := delta_v.length()
				if dist > 0.5:
					var step_len := minf(dist - 0.1, float(pm.get("allowance", 5.0)) * 0.65)
					if step_len > 0.25:
						var target_pt := pos + delta_v.normalized() * step_len
						_exec(state, ai_player, {"kind": MatchCommandService.PLACE_MODEL, "model": mid, "destination": target_pt, "revision": int(state.get("revision", rev))}, roller, false)
		var fin := _exec(state, ai_player, {"kind": MatchCommandService.FINISH_MOVEMENT, "cancel": false, "revision": int(state.get("revision", rev))}, roller, false)
		if bool(fin.get("acted", false)):
			return fin
		return _exec(state, ai_player, {"kind": MatchCommandService.FINISH_MOVEMENT, "cancel": true, "revision": int(state.get("revision", rev))}, roller)

	for sq: int in _living_owner_squads(state, ai_player):
		var key := "move_sq:%d:%d:%d" % [int(state.get("round", 1)), int(state.get("turn", 1)), sq]
		if _was_tried(key) or bool(state.squads[sq].get("moved", false)):
			continue
		_mark_tried(key)
		var mids := _living_squad_models(state, sq)
		if not mids.is_empty():
			var res := _exec(state, ai_player, {"kind": MatchCommandService.BEGIN_MOVEMENT, "model": mids[0], "move_type": "normal", "revision": rev}, roller, false)
			if bool(res.get("acted", false)):
				return res
	return _exec(state, ai_player, {"kind": MatchCommandService.ADVANCE_PHASE, "revision": rev}, roller)

func _step_shooting(state: Dictionary, ai_player: int, rev: int, roller: Callable) -> Dictionary:
	var enemy := 2 if ai_player == 1 else 1
	var enemies := _living_owner_squads(state, enemy)
	if not enemies.is_empty():
		for sq: int in _living_owner_squads(state, ai_player):
			var key := "shoot:%d:%d:%d" % [int(state.get("round", 1)), int(state.get("turn", 1)), sq]
			if _was_tried(key) or bool(state.squads[sq].get("shot", false)):
				continue
			_mark_tried(key)
			var tgt := _nearest_target_squad(state, sq, enemies)
			if tgt >= 0:
				var shooters := _living_squad_models(state, sq)
				var targets := _living_squad_models(state, tgt)
				if shooters.is_empty() or targets.is_empty():
					continue
				var res := _exec(state, ai_player, {"kind": MatchCommandService.SHOOT, "attacker": shooters[0], "target": targets[0], "use_lethal": false, "revision": rev}, roller, false)
				if bool(res.get("acted", false)):
					return res
	return _exec(state, ai_player, {"kind": MatchCommandService.ADVANCE_PHASE, "revision": rev}, roller)

func _step_charge(state: Dictionary, ai_player: int, rev: int, roller: Callable) -> Dictionary:
	var pc: Dictionary = state.get("pending_contact", {})
	if not pc.is_empty():
		var fin := _exec(state, ai_player, {"kind": MatchCommandService.FINISH_CONTACT, "cancel": false, "revision": rev}, roller, false)
		if bool(fin.get("acted", false)):
			return fin
		return _exec(state, ai_player, {"kind": MatchCommandService.FINISH_CONTACT, "cancel": true, "revision": rev}, roller)
	var pch: Dictionary = state.get("pending_charge", {})
	if not pch.is_empty():
		var targets: Array = pch.get("targets", [])
		if not targets.is_empty():
			var sel := _exec(state, ai_player, {"kind": MatchCommandService.CHARGE_TARGET, "target": int(targets[0]), "revision": rev}, roller, false)
			if bool(sel.get("acted", false)):
				return sel
		return _exec(state, ai_player, {"kind": MatchCommandService.CHARGE_ROLL, "decline": true, "revision": rev}, roller)
	var enemy := 2 if ai_player == 1 else 1
	var enemies := _living_owner_squads(state, enemy)
	for sq: int in _living_owner_squads(state, ai_player):
		var key := "charge:%d:%d:%d" % [int(state.get("round", 1)), int(state.get("turn", 1)), sq]
		if _was_tried(key):
			continue
		_mark_tried(key)
		var tgt := _nearest_target_squad(state, sq, enemies)
		var heroic := Combat.CoreReactions.heroic_charger(state, ai_player, sq)
		if tgt >= 0 and (heroic or _squad_center(state, sq).distance_to(_squad_center(state, tgt)) <= 9.0):
			var ch := _exec(state, ai_player, {"kind": MatchCommandService.CHARGE_ROLL, "model": _living_squad_models(state, sq)[0], "decline": false, "revision": rev}, roller, false)
			if bool(ch.get("acted", false)):
				return ch
	return _exec(state, ai_player, {"kind": MatchCommandService.ADVANCE_PHASE, "revision": rev}, roller)

func _step_fight(state: Dictionary, ai_player: int, rev: int, roller: Callable) -> Dictionary:
	var pc: Dictionary = state.get("pending_contact", {})
	if not pc.is_empty():
		var fin := _exec(state, ai_player, {"kind": MatchCommandService.FINISH_CONTACT, "cancel": false, "revision": rev}, roller, false)
		if bool(fin.get("acted", false)):
			return fin
		return _exec(state, ai_player, {"kind": MatchCommandService.FINISH_CONTACT, "cancel": true, "revision": rev}, roller)
	var enemy := 2 if ai_player == 1 else 1
	var enemies := _living_owner_squads(state, enemy)
	for sq: int in _living_owner_squads(state, ai_player):
		var key := "fight:%d:%d:%d" % [int(state.get("round", 1)), int(state.get("turn", 1)), sq]
		if _was_tried(key):
			continue
		_mark_tried(key)
		var fighters := _living_squad_models(state, sq)
		if fighters.is_empty():
			continue
		for tgt: int in enemies:
			var targets := _living_squad_models(state, tgt)
			if targets.is_empty():
				continue
			var f_res := _exec(state, ai_player, {"kind": MatchCommandService.FIGHT, "attacker": fighters[0], "target": targets[0], "revision": rev}, roller, false)
			if bool(f_res.get("acted", false)):
				return f_res
	return _exec(state, ai_player, {"kind": MatchCommandService.ADVANCE_PHASE, "revision": rev}, roller)

func _living_owner_squads(state: Dictionary, owner: int) -> Array[int]:
	var out: Array[int] = []
	for sq_var: Variant in state.get("squads", {}):
		var sq := int(sq_var)
		if int(state.squads[sq].get("owner", -1)) == owner and not _living_squad_models(state, sq).is_empty():
			out.append(sq)
	out.sort()
	return out

func _living_squad_models(state: Dictionary, squad: int) -> Array[int]:
	var out: Array[int] = []
	for m_var: Variant in state.get("units", {}):
		var u: Dictionary = state.units[m_var]
		if int(u.get("squad", -1)) == squad and int(u.get("wounds", 0)) > 0 and bool(u.get("on_battlefield", true)):
			out.append(int(m_var))
	out.sort()
	return out

func _squad_center(state: Dictionary, squad: int) -> Vector2:
	var sum := Vector2.ZERO
	var mids := _living_squad_models(state, squad)
	if mids.is_empty():
		return sum
	for mid: int in mids:
		sum += Vector2(state.units[mid].position)
	return sum / float(mids.size())

func _nearest_target_squad(state: Dictionary, sq: int, candidates: Array[int]) -> int:
	var origin := _squad_center(state, sq)
	var best := -1
	var best_d := INF
	for c: int in candidates:
		var d := origin.distance_to(_squad_center(state, c))
		if d < best_d:
			best_d = d
			best = c
	return best

func _movement_goal_for_squad(state: Dictionary, ai_player: int, sq: int) -> Vector2:
	var origin := _squad_center(state, sq)
	var best := origin
	var best_d := INF
	for obj: Dictionary in state.get("mission", {}).get("objectives", []):
		if int(obj.get("controller", 0)) != ai_player and obj.has("position"):
			var p := Vector2(obj.position)
			var d := origin.distance_to(p)
			if d < best_d:
				best_d = d
				best = p
	if best_d < INF:
		return best
	var enemy := 2 if ai_player == 1 else 1
	var tgt := _nearest_target_squad(state, sq, _living_owner_squads(state, enemy))
	return _squad_center(state, tgt) if tgt >= 0 else origin

## True when a placement previewed on `sim` needs no follow-up confirm, the
## placement set is still incomplete, or the matching confirm choice also
## succeeds on a further duplicate. Preview-then-confirm windows (Surge
## moves) reject confirms that do not end as close as possible to their
## target, so _choice_point keeps searching until the pair validates.
func _confirm_after_place(sim: Dictionary, ai_player: int, inner: Dictionary, raw_choices: Array) -> bool:
	# Cheap incomplete-set exit first: decision lookups per candidate are
	# the expensive part and cannot change the outcome mid-placement.
	var early_win: Dictionary = sim.get("unit_abilities", {}).get("window", {}) if sim.get("unit_abilities", null) is Dictionary else {}
	var early_transport: Dictionary = sim.get("unit_abilities", {}).get("transport_window", {}) if sim.get("unit_abilities", null) is Dictionary else {}
	var early_placed := 0
	for src_var: Variant in [early_win, early_transport]:
		var src: Dictionary = src_var
		for pkey: String in ["placements", "positions"]:
			if src.get(pkey, null) is Dictionary:
				early_placed = maxi(early_placed, (src[pkey] as Dictionary).size())
	var early_needed := 0
	if early_transport.get("models", null) is Array:
		early_needed = (early_transport["models"] as Array).size()
	elif early_win.get("models", null) is Array:
		early_needed = (early_win["models"] as Array).size()
	elif early_win.get("origins", null) is Dictionary:
		early_needed = (early_win["origins"] as Dictionary).size()
	elif int(inner.get("target", -1)) >= 0:
		early_needed = _living_squad_models(sim, int(inner.get("target", -1))).size()
	if early_needed > 0 and early_placed < early_needed:
		return true
	var confirm_env: Dictionary = {}
	# Unit-actions decisions only: confirm options for placement windows live
	# there, and scanning every decision source per candidate is prohibitive.
	var decision := PendingDecisions.current(sim, ["unit-actions"])
	if not decision.is_empty() and int(decision.get("priority_player_id", -1)) == ai_player:
		for opt_var: Variant in decision.get("legal_options", []):
			if not opt_var is Dictionary:
				continue
			var opt: Dictionary = opt_var
			if str(opt.get("action", "")).ends_with("-confirm") and int(opt.get("target", -2)) in [int(inner.get("target", -1)), -1]:
				confirm_env = {"_decision_type": MatchCommandService.UNIT_CHOICE_ENVELOPE, "decision_id": str(decision.get("decision_id", "")), "option_id": str(opt.get("id", "")), "choice": _match_unit_choice_in(raw_choices, opt)}
				break
	if confirm_env.is_empty():
		# No projected confirm (raw window): a raw confirm choice is valid.
		for c_var: Variant in Combat.unit_choices(sim, ai_player):
			if not c_var is Dictionary:
				continue
			var c: Dictionary = c_var
			if str(c.get("action", "")).ends_with("-confirm") and int(c.get("target", -2)) in [int(inner.get("target", -1)), -1]:
				confirm_env = c
				break
	if confirm_env.is_empty():
		return true
	var win: Dictionary = sim.get("unit_abilities", {}).get("window", {}) if sim.get("unit_abilities", null) is Dictionary else {}
	var placed_count := 0
	for key: String in ["placements", "positions"]:
		if win.get(key, null) is Dictionary:
			placed_count = maxi(placed_count, (win[key] as Dictionary).size())
	var needed := 0
	if win.get("models", null) is Array:
		needed = (win["models"] as Array).size()
	elif win.get("origins", null) is Dictionary:
		needed = (win["origins"] as Dictionary).size()
	elif int(inner.get("target", -1)) >= 0:
		needed = _living_squad_models(sim, int(inner.get("target", -1))).size()
	if needed > 0 and placed_count < needed:
		return true
	var confirm_sim: Dictionary = sim.duplicate(true)
	var sim_roller := func() -> int: return 3
	var out: Dictionary = MatchCommandService.execute(confirm_sim, ai_player, {"kind": MatchCommandService.SELECT_UNIT_CHOICE, "choice": confirm_env, "point": Vector2.ZERO, "revision": int(confirm_sim.get("revision", 0))}, sim_roller)
	return str(out.get("error", "")).is_empty()


## Joint surge solution: simulate placing every surge model at a uniform
## translation toward the surge target (several scales), then confirming.
## Returns {model: point} for the first scale whose full sequence confirms,
## else {}. Multi-model surge confirms validate the whole formation
## (closest-possible + coherency), which per-model previews cannot ensure.
func _joint_surge_points(state: Dictionary, ai_player: int, inner: Dictionary) -> Dictionary:
	var win: Dictionary = state.get("unit_abilities", {}).get("window", {}) if state.get("unit_abilities", null) is Dictionary else {}
	var target_sq := int(win.get("surge_target", -1))
	var own_sq := int(win.get("squad", int(inner.get("target", -1))))
	if target_sq < 0 or own_sq < 0 or not state.get("squads", {}).has(target_sq) or not state.get("squads", {}).has(own_sq):
		return {}
	if not win.get("origins", null) is Dictionary or (win["origins"] as Dictionary).is_empty():
		return {}
	var origins: Dictionary = win["origins"]
	var cache_key := "joint:%s:%s:%d" % [str(win.get("phase_key", "")), var_to_str(origins), target_sq]
	if _point_cache.has(cache_key):
		return _point_cache[cache_key]
	var result: Dictionary = {}
	var dir := _squad_center(state, target_sq) - _squad_center(state, own_sq)
	if dir.length() > 0.01:
		dir = dir.normalized()
		var dist_max := float(win.get("distance", 3.0))
		var models: Array[int] = []
		for m_var: Variant in origins.keys():
			models.append(int(m_var))
		models.sort_custom(func(a: int, b: int) -> bool: return Vector2(origins[a]).dot(dir) < Vector2(origins[b]).dot(dir))
		var raw_choices: Array = Combat.unit_choices(state, ai_player)
		var sim_roller := func() -> int: return 3
		for scale: float in [1.0, 0.9, 0.75, 0.6, 0.45, 0.3]:
			var sim: Dictionary = state.duplicate(true)
			var points: Dictionary = {}
			var ok := true
			for m: int in models:
				var pt: Vector2 = Vector2(origins[m]) + dir * dist_max * scale
				var dec := PendingDecisions.current(sim, ["unit-actions"])
				if dec.is_empty() or int(dec.get("priority_player_id", -1)) != ai_player:
					ok = false
					break
				var env: Dictionary = {}
				for opt_var: Variant in dec.get("legal_options", []):
					var opt: Dictionary = opt_var
					if str(opt.get("action", "")) == str(inner.get("action", "")) and int(opt.get("model", -2)) == m:
						env = {"_decision_type": MatchCommandService.UNIT_CHOICE_ENVELOPE, "decision_id": str(dec.get("decision_id", "")), "option_id": str(opt.get("id", "")), "choice": _match_unit_choice_in(raw_choices, opt)}
						break
				if env.is_empty():
					ok = false
					break
				var out: Dictionary = MatchCommandService.execute(sim, ai_player, {"kind": MatchCommandService.SELECT_UNIT_CHOICE, "choice": env, "point": pt, "revision": int(sim.get("revision", 0))}, sim_roller)
				if not str(out.get("error", "")).is_empty():
					ok = false
					break
				points[m] = pt
			if not ok:
				continue
			var dec2 := PendingDecisions.current(sim, ["unit-actions"])
			if dec2.is_empty():
				continue
			var confirm_env: Dictionary = {}
			for opt_var2: Variant in dec2.get("legal_options", []):
				var opt2: Dictionary = opt_var2
				if str(opt2.get("action", "")).ends_with("-confirm"):
					confirm_env = {"_decision_type": MatchCommandService.UNIT_CHOICE_ENVELOPE, "decision_id": str(dec2.get("decision_id", "")), "option_id": str(opt2.get("id", "")), "choice": _match_unit_choice_in(raw_choices, opt2)}
					break
			if confirm_env.is_empty():
				continue
			var confirm_out: Dictionary = MatchCommandService.execute(sim, ai_player, {"kind": MatchCommandService.SELECT_UNIT_CHOICE, "choice": confirm_env, "point": Vector2.ZERO, "revision": int(sim.get("revision", 0))}, sim_roller)
			if str(confirm_out.get("error", "")).is_empty():
				result = points
				break
	_point_cache[cache_key] = result
	return result


## First point that the engine itself accepts for a placement-style unit
## choice, found by simulating the choice on a duplicated state over ring
## candidates around the relevant anchor (transport for disembarks, else
## the acting model / target squad). ZERO when the choice is not a
## placement action or no candidate validates (the caller's fallbacks and
## pass/confirm options then carry progression). Submitting placement
## choices at a fixed ZERO point stalls matches (e.g. disembark placements
## must sit within inches of the transport, not the board centre).
func _choice_point(state: Dictionary, ai_player: int, command: Dictionary) -> Vector2:
	var choice: Variant = command.get("choice", {})
	if not choice is Dictionary:
		return Vector2.ZERO
	var inner: Variant = (choice as Dictionary).get("choice", choice)
	if not inner is Dictionary:
		return Vector2.ZERO
	var act := str((inner as Dictionary).get("action", ""))
	if not act.ends_with("-place"):
		return Vector2.ZERO
	var anchor := Vector2.ZERO
	var model_id := int((inner as Dictionary).get("model", -1))
	var target_id := int((inner as Dictionary).get("target", -1))
	if act.begins_with("transport-"):
		var window: Dictionary = state.get("unit_abilities", {}).get("transport_window", {}) if state.get("unit_abilities", null) is Dictionary else {}
		var transport_id := int(window.get("transport", -1))
		if transport_id >= 0 and state.get("units", {}).has(transport_id):
			anchor = Vector2(state.units[transport_id].position)
	elif model_id >= 0 and state.get("units", {}).has(model_id):
		anchor = Vector2(state.units[model_id].position)
	elif target_id >= 0 and not _living_squad_models(state, target_id).is_empty():
		anchor = _squad_center(state, target_id)
	var cache_win: Dictionary = state.get("unit_abilities", {}).get("window", {}) if state.get("unit_abilities", null) is Dictionary else {}
	var cache_transport: Dictionary = state.get("unit_abilities", {}).get("transport_window", {}) if state.get("unit_abilities", null) is Dictionary else {}
	var cache_key := "%d:%s:%d:%d:%s:%s" % [int(state.get("turn", 1)), act, model_id, target_id, var_to_str(anchor), var_to_str([cache_win.get("placements", {}), cache_win.get("positions", {}), cache_transport.get("placements", {})])]
	if _point_cache.has(cache_key):
		return _point_cache[cache_key]
	if act == "transport-disembark-place":
		# Direct engine validation per candidate is far cheaper than a
		# duplicated-state simulation per point; verify the winner with
		# one simulation (emergency closest-possible checks live there).
		var fast_transport := int(cache_transport.get("transport", -1))
		if fast_transport >= 0 and state.get("units", {}).has(fast_transport) and model_id >= 0 and state.get("units", {}).has(model_id):
			var fast_window: Dictionary = cache_transport.duplicate(true)
			if str((inner as Dictionary).get("value", "")) == "engaged":
				fast_window["allow_engaged"] = true
			var fast_anchor := Vector2(state.units[fast_transport].position)
			var fast_lower := float(state.units[fast_transport].get("radius", 0.0)) + float(state.units[model_id].get("radius", 0.0))
			var fast_radius := fast_lower
			var fast_found := Vector2.INF
			while fast_radius <= fast_lower + 6.001 and fast_found == Vector2.INF:
				for fast_deg: int in range(0, 360, 15):
					var fast_pt := fast_anchor + Vector2.from_angle(deg_to_rad(float(fast_deg))) * fast_radius
					if Combat.TransportRules._position_error(state, fast_window, model_id, fast_pt).is_empty():
						fast_found = fast_pt
						break
				fast_radius += 0.5
			if fast_found != Vector2.INF:
				var fast_sim: Dictionary = state.duplicate(true)
				var fast_cmd: Dictionary = command.duplicate(true)
				fast_cmd["point"] = fast_found
				fast_cmd["revision"] = int(fast_sim.get("revision", 0))
				var fast_out: Dictionary = MatchCommandService.execute(fast_sim, ai_player, fast_cmd, func() -> int: return 3)
				if str(fast_out.get("error", "")).is_empty():
					_point_cache[cache_key] = fast_found
					return fast_found
	var joint_points := _joint_surge_points(state, ai_player, inner as Dictionary)
	if joint_points.has(model_id):
		var joint_pt: Vector2 = joint_points[model_id]
		_point_cache[cache_key] = joint_pt
		return joint_pt
	# Seek candidates straight at surge/enemy targets: closest-possible
	# confirms need points along the target bearing, which rings rarely hit.
	# In surge windows they go first so confirm-valid points are found
	# without simulating every ring candidate.
	var seek_squads: Array[int] = []
	var win_now: Dictionary = state.get("unit_abilities", {}).get("window", {}) if state.get("unit_abilities", null) is Dictionary else {}
	for skey: String in ["surge_target", "enemy_target", "target"]:
		if int(win_now.get(skey, -1)) >= 0 and int(win_now.get(skey, -1)) not in seek_squads:
			seek_squads.append(int(win_now.get(skey, -1)))
	var inner_details: Variant = (inner as Dictionary).get("details", {})
	if inner_details is Dictionary and int((inner_details as Dictionary).get("enemy_target", -1)) >= 0 and int((inner_details as Dictionary).get("enemy_target", -1)) not in seek_squads:
		seek_squads.append(int((inner_details as Dictionary).get("enemy_target", -1)))
	var ref_squad := target_id
	if model_id >= 0 and state.get("units", {}).has(model_id):
		ref_squad = int(state.units[model_id].get("squad", -1))
	if ref_squad >= 0 and state.get("squads", {}).has(ref_squad):
		var owner_side := int(state.squads[ref_squad].get("owner", ai_player))
		var nearest_enemy := _nearest_target_squad(state, ref_squad, _living_owner_squads(state, 2 if owner_side == 1 else 1))
		if nearest_enemy >= 0 and nearest_enemy not in seek_squads:
			seek_squads.append(nearest_enemy)
	var seek_points: Array[Vector2] = []
	for seek_sq: int in seek_squads:
		if seek_sq < 0 or not state.get("squads", {}).has(seek_sq) or _living_squad_models(state, seek_sq).is_empty():
			continue
		var seek_center := _squad_center(state, seek_sq)
		var seek_delta := seek_center - anchor
		if seek_delta.length() <= 0.01:
			continue
		var seek_dists: Array[float] = [0.5, 1.0, 1.5, 2.0, 2.5, 3.0, 4.0, 5.0, 6.0]
		if int(win_now.get("surge_target", -1)) >= 0:
			# Surge confirms require ending as close as possible: longest
			# legal seek points first (over-distance ones reject cheaply).
			seek_dists.reverse()
		for dist2: float in seek_dists:
			seek_points.append(anchor + seek_delta.normalized() * dist2)
	var surge_first: bool = int(win_now.get("surge_target", -1)) >= 0
	# Uniform formation translation toward the surge target: every model
	# shifts by the same vector, preserving spacing/coherency while ending
	# as close as the surge distance allows (multi-model surge confirms
	# validate the whole formation, not per-model previews).
	var uniform_points: Array[Vector2] = []
	if surge_first and win_now.get("origins", null) is Dictionary and (win_now["origins"] as Dictionary).has(model_id):
		var surge_sq := int(win_now.get("surge_target", -1))
		var own_sq := int(win_now.get("squad", target_id))
		if surge_sq >= 0 and own_sq >= 0 and state.get("squads", {}).has(surge_sq) and state.get("squads", {}).has(own_sq):
			var u_dir := _squad_center(state, surge_sq) - _squad_center(state, own_sq)
			if u_dir.length() > 0.01:
				var u_dist := float(win_now.get("distance", 3.0))
				var u_origin := Vector2((win_now["origins"] as Dictionary)[model_id])
				for scale: float in [1.0, 0.9, 0.75, 0.6, 0.45, 0.3]:
					uniform_points.append(u_origin + u_dir.normalized() * u_dist * scale)
	var candidates: Array[Vector2] = []
	candidates.append_array(uniform_points)
	candidates.append(Vector2.ZERO)
	if surge_first:
		candidates.append_array(seek_points)
	for dist: float in [0.5, 1.0, 1.5, 2.0, 2.5, 3.0, 4.0, 5.0, 6.0]:
		for step_idx: int in range(8):
			candidates.append(anchor + Vector2.from_angle(TAU * float(step_idx) / 8.0) * dist)
	if not surge_first:
		candidates.append_array(seek_points)
	var sim_roller := func() -> int: return 3
	var first_valid := Vector2.ZERO
	var found_valid := false
	# Raw choices are state-independent labels; compute once for confirm
	# matching instead of per candidate simulation.
	var raw_choices_once: Array = Combat.unit_choices(state, ai_player)
	for pt: Vector2 in candidates:
		var sim: Dictionary = state.duplicate(true)
		var sim_command: Dictionary = command.duplicate(true)
		sim_command["point"] = pt
		sim_command["revision"] = int(sim.get("revision", 0))
		var out: Dictionary = MatchCommandService.execute(sim, ai_player, sim_command, sim_roller)
		if str(out.get("error", "")).is_empty():
			if not found_valid:
				first_valid = pt
				found_valid = true
			if _confirm_after_place(sim, ai_player, inner as Dictionary, raw_choices_once):
				_point_cache[cache_key] = pt
				return pt
	var result_point := first_valid if found_valid else Vector2.ZERO
	_point_cache[cache_key] = result_point
	return result_point


## First point satisfying the engine's own ingress validation, or ZERO.
func _ingress_point(state: Dictionary, model: int) -> Vector2:
	if model < 0 or not state.get("units", {}).has(model):
		return Vector2.ZERO
	var half := Vector2(state.get("board_size", Vector2(43, 43))) * 0.5
	var candidates: Array[Vector2] = []
	var t := -half.x + 2.0
	while t <= half.x - 2.0:
		candidates.append(Vector2(t, -half.y + 2.0))
		candidates.append(Vector2(t, half.y - 2.0))
		t += 3.0
	var t2 := -half.y + 2.0
	while t2 <= half.y - 2.0:
		candidates.append(Vector2(-half.x + 2.0, t2))
		candidates.append(Vector2(half.x - 2.0, t2))
		t2 += 3.0
	var gx := -half.x + 6.0
	while gx <= half.x - 6.0:
		var gy := -half.y + 6.0
		while gy <= half.y - 6.0:
			candidates.append(Vector2(gx, gy))
			gy += 6.0
		gx += 6.0
	for pt: Vector2 in candidates:
		if Combat.UnitActions.UnitActionDispatch.ingress_position_error(state, model, pt).is_empty():
			return pt
	return Vector2.ZERO


func _was_tried(key: String) -> bool:
	return bool(_attempted.get(key, false))

func _mark_tried(key: String) -> void:
	_attempted[key] = true
