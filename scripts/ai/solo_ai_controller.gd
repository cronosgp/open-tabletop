extends RefCounted
## Deterministic Heuristic Solo Practice AI Opponent (M11-C).
## Never mutates state directly; submits every action strictly through MatchCommandService.

const Combat = preload("res://scripts/edition_11/combat_scenario.gd")
const Deployment = preload("res://scripts/edition_11/deployment.gd")
const FactionInteractiveActions = preload("res://scripts/edition_11/faction_interactive_actions.gd")
const MatchCommandService = preload("res://scripts/edition_11/match_command_service.gd")
const PendingDecisions = preload("res://scripts/edition_11/pending_decision_registry.gd")
const UnitActionDispatch = preload("res://scripts/edition_11/unit_action_dispatch.gd")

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
## Per-turn objective claims (objective index -> squad) so friendly squads
## spread across objectives instead of clumping on the nearest one.
var _objective_claims: Dictionary = {}
var _claims_turn_key := ""
## Charge whose contact placement was cancelled this turn: cancelling a
## charge placement restores models but keeps pending_charge for a retry â€”
## the bot must decline instead of re-beginning the same failed placement.
var _cancelled_charge_key := ""
## Off-thread planning capture state. `_planning` is only true during
## plan_next_command(); accepted commands are recorded on a private state copy.
var _planning := false
var _planned_commands: Array[Dictionary] = []

func snapshot_tracking() -> Dictionary:
	return {
		"_attempted": _attempted.duplicate(true),
		"illegal_commands": illegal_commands,
		"last_error": last_error,
		"last_command": last_command.duplicate(true),
		"_stall_key": _stall_key,
		"_stall_count": _stall_count,
		"_deploy_nudge_tried": _deploy_nudge_tried.duplicate(true),
		"_point_cache": _point_cache.duplicate(true),
		"_objective_claims": _objective_claims.duplicate(true),
		"_claims_turn_key": _claims_turn_key,
		"_cancelled_charge_key": _cancelled_charge_key,
	}

func restore_tracking(snapshot: Dictionary) -> void:
	if snapshot.is_empty():
		return
	_attempted = snapshot.get("_attempted", {}).duplicate(true)
	illegal_commands = int(snapshot.get("illegal_commands", 0))
	last_error = str(snapshot.get("last_error", ""))
	last_command = snapshot.get("last_command", {}).duplicate(true)
	_stall_key = str(snapshot.get("_stall_key", ""))
	_stall_count = int(snapshot.get("_stall_count", 0))
	_deploy_nudge_tried = snapshot.get("_deploy_nudge_tried", {}).duplicate(true)
	_point_cache = snapshot.get("_point_cache", {}).duplicate(true)
	_objective_claims = snapshot.get("_objective_claims", {}).duplicate(true)
	_claims_turn_key = str(snapshot.get("_claims_turn_key", ""))
	_cancelled_charge_key = str(snapshot.get("_cancelled_charge_key", ""))

func reset() -> void:
	_attempted.clear()
	illegal_commands = 0
	last_error = ""
	last_command = {}
	_stall_key = ""
	_stall_count = 0
	_deploy_nudge_tried.clear()
	_point_cache.clear()
	_objective_claims.clear()
	_claims_turn_key = ""
	_cancelled_charge_key = ""

func step(state: Dictionary, ai_player: int, roller: Callable = Callable()) -> Dictionary:
	if int(state.get("test_winner", 0)) != 0 or int(state.get("round", 1)) > 5:
		return {"acted": false, "reason": "match_over", "error": ""}
	var actor := Combat.actor(state)
	if actor != ai_player:
		return {"acted": false, "reason": "not_actor", "error": ""}
	_planning = false
	_planned_commands.clear()
	UnitActionDispatch.begin_choices_cache()
	Combat.Terrain.begin_visibility_scope(_visibility_signature(state))
	var res: Dictionary = _run_step_logic(state, ai_player, roller)
	Combat.Terrain.end_visibility_scope()
	UnitActionDispatch.end_choices_cache()
	return res

func _visibility_signature(state: Dictionary) -> String:
	var parts := PackedStringArray()
	parts.append("%d:%s:%d:%d" % [int(state.get("turn", 0)), str(state.get("phase", "")), int(state.get("active", -1)), int(state.get("round", 0))])
	var mission_value: Variant = state.get("mission", {})
	if mission_value is Dictionary:
		var mission_dict: Dictionary = mission_value
		parts.append(str(mission_dict.get("twist", "none")))
	var terrain_value: Variant = state.get("terrain", {})
	if terrain_value is Dictionary:
		var terrain_dict: Dictionary = terrain_value
		parts.append(str(terrain_dict.get("id", "")))
		parts.append(str(terrain_dict.get("rules_hash", "")))
	var units_value: Variant = state.get("units", {})
	if units_value is Dictionary:
		var units: Dictionary = units_value
		var unit_keys: Array = units.keys()
		unit_keys.sort()
		for unit_key: Variant in unit_keys:
			var unit: Dictionary = units[unit_key]
			parts.append("%s:%d:%d:%s:%.2f:%.2f:%.2f:%d:%d" % [str(unit_key), int(unit.get("squad", -1)), int(unit.get("owner", -1)), str(unit.get("position", Vector2.ZERO)), float(unit.get("elevation", 0.0)), float(unit.get("sight_height", 1.3)), float(unit.get("radius", 0.0)), int(unit.get("wounds", 0)), 1 if bool(unit.get("on_battlefield", true)) else 0])
			parts.append(str(unit.get("definition_id", "")))
			parts.append(str(unit.get("keywords", [])))
	var squads_value: Variant = state.get("squads", {})
	if squads_value is Dictionary:
		var squads: Dictionary = squads_value
		var squad_keys: Array = squads.keys()
		squad_keys.sort()
		for squad_key: Variant in squad_keys:
			var squad: Dictionary = squads[squad_key]
			parts.append("%s:%d:%d:%d" % [str(squad_key), int(squad.get("owner", -1)), 1 if bool(squad.get("battle_shocked", false)) else 0, int(squad.get("last_ranged_turn", -1))])
	var ua_value: Variant = state.get("unit_abilities", {})
	if ua_value is Dictionary:
		var ua_source: Dictionary = ua_value
		var ua: Dictionary = ua_source.duplicate(false)
		for volatile_ua: String in ["window", "transport_window", "placements", "reserves", "homers", "setup_players", "battle_players", "phase_key", "phase_start", "anchors", "end_done"]:
			ua.erase(volatile_ua)
		parts.append(var_to_str(ua))
	for key: String in ["detachment_stratagems", "core_reactions", "adeptus_custodes", "grey_knights", "death_guard", "marine_chapters"]:
		parts.append(var_to_str(state.get(key, {})))
	return "|".join(parts).sha256_text()

func _run_step_logic(state: Dictionary, ai_player: int, roller: Callable) -> Dictionary:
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
	return _dispatch_phase(state, ai_player, rev, roller)

func _dispatch_phase(state: Dictionary, ai_player: int, rev: int, roller: Callable) -> Dictionary:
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

## Pure read-only planning entry point (safe for WorkerThreadPool). Evaluates
## the same decision/phase logic as step() on a private copy of state_snapshot
## with a deterministic local roller, returning the command sequence the main
## thread should execute plus the controller tracking snapshot needed to roll
## back if the plan becomes stale.
func plan_next_command(state_snapshot: Dictionary, ai_player: int) -> Dictionary:
	var tracking_before := snapshot_tracking()
	if int(state_snapshot.get("test_winner", 0)) != 0 or int(state_snapshot.get("round", 1)) > 5:
		return {"acted": false, "reason": "match_over", "error": "", "revision": int(state_snapshot.get("revision", 0)), "_tracking_before": tracking_before}
	if Combat.actor(state_snapshot) != ai_player:
		return {"acted": false, "reason": "not_actor", "error": "", "revision": int(state_snapshot.get("revision", 0)), "_tracking_before": tracking_before}
	var work_state: Dictionary = state_snapshot.duplicate(true)
	var plan_revision := int(state_snapshot.get("revision", 0))
	_planning = true
	_planned_commands.clear()
	var stub_roller := func() -> int: return 3
	UnitActionDispatch.begin_choices_cache()
	Combat.Terrain.begin_visibility_scope(_visibility_signature(work_state))
	var res: Dictionary = _run_step_logic(work_state, ai_player, stub_roller)
	Combat.Terrain.end_visibility_scope()
	UnitActionDispatch.end_choices_cache()
	_planning = false
	if _planned_commands.is_empty():
		var reason := str(res.get("reason", ""))
		var error := str(res.get("error", ""))
		if reason.is_empty() and error.is_empty():
			reason = "no_action"
		return {"acted": false, "reason": reason, "error": error, "message": str(res.get("message", "")), "revision": plan_revision, "_tracking_before": tracking_before}
	var commands: Array = _planned_commands.duplicate(true)
	_planned_commands.clear()
	var command0: Dictionary = commands[0]
	var plan: Dictionary = command0.duplicate(true)
	plan["acted"] = true
	plan["commands"] = commands
	plan["message"] = str(res.get("message", ""))
	plan["error"] = ""
	plan["revision"] = int(command0.get("revision", plan_revision))
	plan["revision_at_plan"] = plan_revision
	plan["_tracking_before"] = tracking_before
	return plan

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
	# Cheapest descriptor that keeps the 1 CP reactive reserve (Command
	# Re-roll / Fire Overwatch class windows), unless the acting squad is
	# about to shoot or fight an in-range target with the buff up.
	var best: Dictionary = {}
	for row: Dictionary in options:
		var cost := int(row.get("cp_cost", 0))
		if not _cp_reserve_allows(cp, cost, _has_imminent_target(state, ai_player, int(row.get("squad", -1)))):
			continue
		if best.is_empty() or cost < int(best.get("cp_cost", 0)):
			best = row
	if best.is_empty():
		return {}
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
		var pc_now: Dictionary = state.get("pending_contact", {})
		if str(pc_now.get("kind", "")) == "charge":
			_cancelled_charge_key = "%d:%d:%d:%d" % [int(state.get("round", 1)), int(state.get("turn", 1)), int(pc_now.get("squad", -1)), int(float(pc_now.get("maximum", 0.0)))]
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
	if _planning:
		_planned_commands.append(command.duplicate(true))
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
	# option â€” re-placing an already-previewed model always succeeds as a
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
	# as options appear/disappear between resolutions â€” never key on id.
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
	# Optional Righteous Zeal Surge placement can invoke bounded reachability
	# certificates; the heuristic bot declines the optional Surge window to
	# keep soak turns predictable and fast.
	if source == "unit-actions":
		for surge_opt_var: Variant in options:
			if not surge_opt_var is Dictionary:
				continue
			var surge_opt: Dictionary = surge_opt_var
			if str(surge_opt.get("action", "")) == "crusader-surge-pass":
				return surge_opt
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
	var current_squad := Combat.Deployment.current(state)
	if current_squad >= 0:
		var coherent_placements := _coherent_deployment_placements(state, ai_player, current_squad)
		if not coherent_placements.is_empty():
			var batch := _exec(state, ai_player, {"kind": MatchCommandService.PLACE_MODELS_BATCH, "placements": coherent_placements, "allow_partial": false, "revision": int(state.get("revision", rev))}, roller, false)
			if bool(batch.get("acted", false)):
				return batch
	# Suggested/preset can fail when a materialized formation overlaps or sits
	# outside the zone; nudge one model to a validated nearby point instead.
	if current_squad >= 0:
		var squad_models := _living_squad_models(state, current_squad)
		var invalid_models: Array[int] = []
		var needs_placement := false
		for mid: int in squad_models:
			if not state.deployment.placed.has(mid):
				needs_placement = true
			if not Combat.Deployment.position_error(state, mid, Vector2(state.units[mid].position)).is_empty():
				invalid_models.append(mid)
				needs_placement = true
		# Phase A (simulation-validated): nearest destinations first; a
		# candidate is only placed when preset+confirm pass on a duplicate
		# with that model moved, so a nudge can never trade a zone error
		# for an overlap/coherency error and walk forever. Only worthwhile
		# when the squad has at most one invalid model.
		if needs_placement and invalid_models.size() <= 1:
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
		# Phase B (fallback): first individually-legal destination for an
		# unplaced/invalid model, respecting coherency near already-placed
		# squadmates. Capped per squad so a hopeless formation stalls
		# honestly via preset/confirm instead of walking placements forever.
		var nudge_count := int(_deploy_nudge_tried.get("count:%d" % current_squad, 0))
		if needs_placement and nudge_count < 16:
			for phase_pass: int in range(2):
				for mid2: int in squad_models:
					var mpos2 := Vector2(state.units[mid2].position)
					var owns_problem: bool = not state.deployment.placed.has(mid2) or (not invalid_models.is_empty() and mid2 in invalid_models)
					if not owns_problem:
						continue
					var candidates2: Array[Vector2] = Combat.Deployment.nudge_points(state, ai_player, mid2) \
						if phase_pass == 0 else _ring_nudge_points(mpos2)
					var placed_squadmates: Array[int] = []
					for mate: int in squad_models:
						if mate != mid2 and state.deployment.placed.has(mate):
							placed_squadmates.append(mate)
					for dest2: Vector2 in candidates2:
						if dest2.distance_to(mpos2) < 0.05:
							continue
						var dest_key2 := "fb:%d:%d:%.1f:%.1f" % [current_squad, mid2, dest2.x, dest2.y]
						if _deploy_nudge_tried.has(dest_key2):
							continue
						_deploy_nudge_tried[dest_key2] = true
						if Combat.Deployment.position_error(state, mid2, dest2).is_empty():
							if not placed_squadmates.is_empty():
								var placed_ok := false
								var candidate_unit: Dictionary = state.units[mid2].duplicate(false)
								candidate_unit.position = dest2
								for mate_id: int in placed_squadmates:
									if Combat.BaseGeometry.edge_distance(candidate_unit, state.units[mate_id]) <= 2.0 - 0.001:
										placed_ok = true
										break
								if not placed_ok:
									continue
							var placed2 := _exec(state, ai_player, {"kind": MatchCommandService.PLACE_MODEL, "model": mid2, "destination": dest2, "revision": int(state.get("revision", rev))}, roller, false)
							if bool(placed2.get("acted", false)):
								_deploy_nudge_tried["count:%d" % current_squad] = nudge_count + 1
								return placed2
	var pre := _exec(state, ai_player, {"kind": MatchCommandService.DEPLOYMENT_PRESET, "revision": rev}, roller, false)
	if bool(pre.get("acted", false)):
		var confirm_rev := int(state.get("revision", rev))
		var conf := _exec(state, ai_player, {"kind": MatchCommandService.DEPLOYMENT_CONFIRM, "revision": confirm_rev}, roller, false)
		if bool(conf.get("acted", false)):
			return conf
		return conf
	return _exec(state, ai_player, {"kind": MatchCommandService.DEPLOYMENT_CONFIRM, "revision": int(state.get("revision", rev))}, roller)

func _deployment_zone_rect(state: Dictionary, player: int) -> Rect2:
	var deployment_value: Variant = state.get("deployment", {})
	if not deployment_value is Dictionary:
		return Rect2()
	var deployment: Dictionary = deployment_value
	var zones_value: Variant = deployment.get("zones", {})
	if not zones_value is Dictionary:
		return Rect2()
	var zones: Dictionary = zones_value
	var zone_value: Variant = zones.get(player, zones.get(str(player), null))
	if zone_value == null:
		return Rect2()
	return Combat.DeploymentGeometry.zone_bounds(zone_value)

func _deployment_grid_offsets(count: int, columns: int, spacing: float) -> Array[Vector2]:
	var offsets: Array[Vector2] = []
	var cols := maxi(1, columns)
	var rows := ceili(float(count) / float(cols))
	for index in range(count):
		var column := index % cols
		var row := floori(float(index) / float(cols))
		offsets.append(Vector2((float(column) - float(cols - 1) / 2.0) * spacing, (float(row) - float(rows - 1) / 2.0) * spacing))
	return offsets

## Whole-squad fallback when preset/suggested deployment cannot resolve a
## coherent formation around terrain or a merged Leader. Returns a validated
## batch placement (or [] when no grid arrangement fits the zone).
func _coherent_deployment_placements(state: Dictionary, ai_player: int, squad: int) -> Array[Dictionary]:
	var ids: Array[int] = _living_squad_models(state, squad)
	if ids.is_empty():
		return []
	var zone := _deployment_zone_rect(state, ai_player)
	if zone.size.x <= 0.0 or zone.size.y <= 0.0:
		return []
	var max_radius := 0.63
	var centroid := Vector2.ZERO
	var radii: Array[float] = []
	for id: int in ids:
		var unit: Dictionary = state.units[id]
		var radius := float(unit.get("radius", 0.63))
		radii.append(radius)
		max_radius = maxf(max_radius, radius)
		centroid += Vector2(unit.position)
	centroid /= float(ids.size())
	var max_pair_radius := 1.26
	for first_index in range(radii.size()):
		for second_index in range(first_index + 1, radii.size()):
			max_pair_radius = maxf(max_pair_radius, radii[first_index] + radii[second_index])
	var spacing := maxf(1.5, max_pair_radius + 0.12)
	var seen_columns: Dictionary = {}
	var layouts: Array[Array] = []
	var column_candidates: Array[int] = [ceili(sqrt(float(ids.size())))]
	for candidate_columns: int in range(1, mini(ids.size(), 8) + 1):
		column_candidates.append(candidate_columns)
	for raw_columns: int in column_candidates:
		var columns := clampi(raw_columns, 1, ids.size())
		if seen_columns.has(columns):
			continue
		seen_columns[columns] = true
		var layout: Array[Vector2] = _deployment_grid_offsets(ids.size(), columns, spacing)
		layouts.append(layout)
	var inset := max_radius + 0.2
	var min_x := zone.position.x + inset
	var max_x := zone.end.x - inset
	var min_y := zone.position.y + inset
	var max_y := zone.end.y - inset
	if max_x < min_x or max_y < min_y:
		return []
	var zone_center := zone.get_center()
	var step := maxf(1.0, spacing * 0.5)
	var anchors: Array[Vector2] = []
	var y_index := 0
	while true:
		var y := zone_center.y + float(y_index) * step
		var y_offsets: Array[float] = [0.0]
		if y_index > 0:
			y_offsets.clear()
			y_offsets.append(y)
			y_offsets.append(zone_center.y - float(y_index) * step)
		for y_value: float in y_offsets:
			if y_value < min_y - 0.001 or y_value > max_y + 0.001:
				continue
			var x_index := 0
			while true:
				var x_positive := zone_center.x + float(x_index) * step
				if x_positive > max_x + 0.001 and x_index > 0:
					break
				var x_offsets: Array[float] = [0.0]
				if x_index > 0:
					x_offsets.clear()
					x_offsets.append(x_positive)
					x_offsets.append(zone_center.x - float(x_index) * step)
				for x_value: float in x_offsets:
					if x_value < min_x - 0.001 or x_value > max_x + 0.001:
						continue
					anchors.append(Vector2(x_value, y_value))
				x_index += 1
		if zone_center.y - float(y_index + 1) * step < min_y - 0.001 and zone_center.y + float(y_index + 1) * step > max_y + 0.001:
			break
		y_index += 1
	anchors.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.distance_squared_to(zone_center) < b.distance_squared_to(zone_center))
	anchors.push_front(zone_center)
	anchors.push_front(Vector2(clampf(centroid.x, min_x, max_x), clampf(centroid.y, min_y, max_y)))
	var previously_placed: Array[int] = []
	for id: int in ids:
		if state.deployment.placed.has(id):
			previously_placed.append(id)
			state.deployment.placed.erase(id)
	for raw_anchor: Vector2 in anchors:
		var anchor: Vector2 = raw_anchor
		if anchor.x < min_x or anchor.x > max_x or anchor.y < min_y or anchor.y > max_y:
			continue
		for raw_layout: Variant in layouts:
			var layout: Array = raw_layout if raw_layout is Array else []
			if layout.size() != ids.size():
				continue
			var placements: Array[Dictionary] = []
			var original_positions: Dictionary = {}
			var temporary_placed: Array[int] = []
			var valid := true
			for index in range(ids.size()):
				var id: int = ids[index]
				var destination: Vector2 = anchor + Vector2(layout[index])
				if not Deployment.position_error(state, id, destination).is_empty():
					valid = false
					break
				original_positions[id] = Vector2(state.units[id].position)
				state.units[id].position = destination
				if not state.deployment.placed.has(id):
					state.deployment.placed[id] = true
					temporary_placed.append(id)
				placements.append({"model": id, "destination": destination})
			var confirmed := valid and Deployment.confirm_error(state).is_empty()
			for restored_id: int in original_positions:
				state.units[restored_id].position = original_positions[restored_id]
			for removed_id: int in temporary_placed:
				state.deployment.placed.erase(removed_id)
			if confirmed:
				for placed_id: int in previously_placed:
					state.deployment.placed[placed_id] = true
				return placements
	for placed_id2: int in previously_placed:
		state.deployment.placed[placed_id2] = true
	return []

## CP discipline: keep a 1 CP reserve for reactive windows unless an
## offensive exception (imminent in-range target) applies.
func _cp_reserve_allows(cp: int, cost: int, offensive_exception: bool) -> bool:
	return cp - cost >= 1 or offensive_exception


func _has_imminent_target(state: Dictionary, ai_player: int, squad_hint: int) -> bool:
	var enemy := 2 if ai_player == 1 else 1
	var enemies := _living_owner_squads(state, enemy)
	if enemies.is_empty():
		return false
	var squads := _living_owner_squads(state, ai_player)
	if squad_hint >= 0 and squads.has(squad_hint):
		squads = [squad_hint]
	for sq: int in squads:
		for tgt: int in enemies:
			if _edge_distance(state, sq, tgt) <= 24.0:
				return true
	return false


## Minimum base-edge distance between two squads (INF when either is empty).
func _edge_distance(state: Dictionary, sq_a: int, sq_b: int) -> float:
	var best := INF
	for ma: int in _living_squad_models(state, sq_a):
		for mb: int in _living_squad_models(state, sq_b):
			best = minf(best, Combat.BaseGeometry.edge_distance(state.units[ma], state.units[mb]))
	return best


func _squad_has_melee(state: Dictionary, squad: int) -> bool:
	for mid: int in _living_squad_models(state, squad):
		if not (state.units[mid].get("melee_weapons", []) as Array).is_empty():
			return true
	return false


func _squad_benefits_from_melee(state: Dictionary, squad: int) -> bool:
	if _squad_has_melee(state, squad):
		return true
	for obj_var: Variant in state.get("mission", {}).get("objectives", []):
		if not obj_var is Dictionary:
			continue
		for mid: int in _living_squad_models(state, squad):
			if Combat.Objectives.in_range(state.units[mid], obj_var):
				return true
	return false


func _squad_has_assault(state: Dictionary, squad: int) -> bool:
	for mid: int in _living_squad_models(state, squad):
		for weapon_var: Variant in state.units[mid].get("ranged_weapons", []):
			if not weapon_var is Dictionary:
				continue
			var weapon: Dictionary = weapon_var
			var profiles: Dictionary = weapon.get("profiles", {})
			for profile_var: Variant in profiles.values():
				if profile_var is Dictionary and bool((profile_var as Dictionary).get("keywords", {}).get("assault", false)):
					return true
	return false


func _target_remaining_wounds(state: Dictionary, squad: int) -> int:
	var total := 0
	for mid: int in _living_squad_models(state, squad):
		total += int(state.units[mid].get("wounds", 0))
	return total


func _squad_controls_objective(state: Dictionary, squad: int) -> bool:
	var mission: Dictionary = state.get("mission", {})
	var objectives: Array = mission.get("objectives", [])
	if objectives.is_empty():
		return false
	var models := _living_squad_models(state, squad)
	if models.is_empty():
		return false
	for id: int in models:
		var unit: Dictionary = state.units[id]
		var owner := int(unit.get("owner", -1))
		for obj_var: Variant in objectives:
			if not obj_var is Dictionary:
				continue
			var obj: Dictionary = obj_var
			if int(obj.get("controller", 0)) != owner:
				continue
			if not Combat.Objectives.in_range(unit, obj):
				continue
			if int(Combat.Morale.objective_control(state, id)) > 0:
				return true
	return false


## Ranks living enemy squads for `sq` by AttackPlan.preview_breakdown:
## score = expected_damage*3 + expected_kills*6, +5 when the preview wipes
## the target's remaining wounds, +4 when the target controls an objective.
## Preview-error candidates (range/LOS) are excluded. Deterministic:
## sorted by (-score, squad id); zero RNG involved.
func _rank_targets(state: Dictionary, sq: int, enemies: Array[int], melee: bool) -> Array[int]:
	var ranked: Array = []
	var shooters := _living_squad_models(state, sq)
	if shooters.is_empty():
		return []
	var center := _squad_center(state, sq)
	var candidates: Array[int] = []
	for tgt: int in enemies:
		if _squad_center(state, tgt).distance_to(center) <= 72.0:
			candidates.append(tgt)
	candidates.sort_custom(func(a: int, b: int) -> bool:
		var da := center.distance_to(_squad_center(state, a))
		var db := center.distance_to(_squad_center(state, b))
		return a < b if is_equal_approx(da, db) else da < db)
	if candidates.size() > 6:
		candidates.resize(6)
	var fast_rank := true
	var range_limit := INF
	if not melee:
		var weapon_choice: Dictionary = Combat.AttackPlan.Equipment.select(state, shooters[0], false)
		if weapon_choice.has("error"): return []
		var weapon_stats: Dictionary = weapon_choice.get("stats", {})
		range_limit = float(weapon_stats.get("range_inches", 9999.0))
	var first_shooter: Dictionary = state.units[shooters[0]]
	for tgt: int in candidates:
		var expected_damage := 0.0
		var remaining := _target_remaining_wounds(state, tgt)
		var living := _living_squad_models(state, tgt).size()
		if fast_rank:
			if not melee and Combat.Contact.distance_to_target(state, first_shooter, tgt) > range_limit + 0.001:
				continue
			if Combat.AttackPlan.legal_targets(state, shooters[0], melee, "", "", false, false, tgt).is_empty():
				continue
			expected_damage = float(shooters.size()) * 2.5
		else:
			var preview: Dictionary = Combat.AttackPlan.preview_breakdown(state, sq, tgt, "", melee, not melee)
			if not str(preview.get("error", "")).is_empty():
				continue
			expected_damage = float(preview.get("expected_damage", 0.0))
		var avg_wounds := float(remaining) / float(maxi(1, living))
		var expected_kills := minf(float(living), expected_damage / maxf(0.1, avg_wounds))
		var score := expected_damage * 3.0 + expected_kills * 6.0
		if remaining > 0 and expected_damage >= float(remaining):
			score += 5.0
		if _squad_controls_objective(state, tgt):
			score += 4.0
		ranked.append({"squad": tgt, "score": score})
	ranked.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if is_equal_approx(float(a.score), float(b.score)):
			return int(a.squad) < int(b.squad)
		return float(a.score) > float(b.score))
	var out: Array[int] = []
	for row: Dictionary in ranked:
		out.append(int(row.squad))
	return out


func _step_movement(state: Dictionary, ai_player: int, rev: int, roller: Callable) -> Dictionary:
	var pm: Dictionary = state.get("pending_move", {})
	if not pm.is_empty():
		var sq := int(pm.get("squad", -1))
		var step_key := "move_place:%d:%d:%d" % [int(state.get("round", 1)), int(state.get("turn", 1)), sq]
		if not _was_tried(step_key):
			_mark_tried(step_key)
			var sq_models := _living_squad_models(state, sq)
			var dest_anchor := _movement_goal_for_squad(state, ai_player, sq, false)
			var centroid := _squad_center(state, sq)
			var delta_v := dest_anchor - centroid
			if delta_v.length() > 0.3 and not sq_models.is_empty():
				# Full-allowance batch first; step down when terrain blocks
				# the formation. Per-model destinations preserve offsets
				# from the squad centroid so the formation stays coherent.
				for fraction: float in [0.95, 0.75, 0.50]:
					var placements: Array = []
					for mid: int in sq_models:
						var allowance := Combat.movement_remaining(state, mid)
						var step_len := minf(delta_v.length(), allowance * fraction)
						if step_len > 0.25:
							placements.append({"model": mid, "destination": Vector2(state.units[mid].position) + delta_v.normalized() * step_len})
					if placements.is_empty():
						break
					var batch := _exec(state, ai_player, {"kind": MatchCommandService.PLACE_MODELS_BATCH, "placements": placements, "allow_partial": true, "revision": int(state.get("revision", rev))}, roller, false)
					if bool(batch.get("acted", false)):
						break
		var fin := _exec(state, ai_player, {"kind": MatchCommandService.FINISH_MOVEMENT, "cancel": false, "revision": int(state.get("revision", rev))}, roller, false)
		if bool(fin.get("acted", false)):
			return fin
		return _exec(state, ai_player, {"kind": MatchCommandService.FINISH_MOVEMENT, "cancel": true, "revision": int(state.get("revision", rev))}, roller)

	var enemy := 2 if ai_player == 1 else 1
	var enemies := _living_owner_squads(state, enemy)
	for sq: int in _living_owner_squads(state, ai_player):
		var key := "move_sq:%d:%d:%d" % [int(state.get("round", 1)), int(state.get("turn", 1)), sq]
		if _was_tried(key) or bool(state.squads[sq].get("moved", false)):
			continue
		_mark_tried(key)
		var mids := _living_squad_models(state, sq)
		if not mids.is_empty():
			var move_type := "normal"
			var goal := _movement_goal_for_squad(state, ai_player, sq, true)
			var nearest_edge := INF
			for tgt: int in enemies:
				nearest_edge = minf(nearest_edge, _edge_distance(state, sq, tgt))
			var allowance := Combat.movement_remaining(state, mids[0])
			if _squad_has_assault(state, sq) or (nearest_edge > 24.0 and _squad_center(state, sq).distance_to(goal) > allowance + 2.0):
				move_type = "advance"
			var res := _exec(state, ai_player, {"kind": MatchCommandService.BEGIN_MOVEMENT, "model": mids[0], "move_type": move_type, "revision": rev}, roller, false)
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
			var shooters := _living_squad_models(state, sq)
			if shooters.is_empty():
				continue
			var ranked_targets := _rank_targets(state, sq, enemies, false)
			for tgt: int in ranked_targets:
				var targets := _living_squad_models(state, tgt)
				if targets.is_empty():
					continue
				var res := _exec(state, ai_player, {"kind": MatchCommandService.SHOOT, "attacker": shooters[0], "target": targets[0], "use_lethal": false, "revision": int(state.get("revision", rev))}, roller, false)
				if bool(res.get("acted", false)):
					return res
	return _exec(state, ai_player, {"kind": MatchCommandService.ADVANCE_PHASE, "revision": rev}, roller)

## Contact destinations for one model: just outside base-to-base contact
## with the nearest enemy model in the target squads, fanning candidate
## approach angles (0, Â±20Â°, Â±45Â°) so a legal spot survives blockers.
## Steps are capped inside the model's remaining contact allowance.
func _contact_candidates(state: Dictionary, mid: int, target_squads: Array[int], remaining: float) -> Array[Vector2]:
	var out: Array[Vector2] = []
	if remaining <= 0.05 or not state.get("units", {}).has(mid):
		return out
	var unit: Dictionary = state.units[mid]
	var origin: Vector2 = unit.position
	var best_foe := -1
	var best_edge := INF
	for tsq: int in target_squads:
		for foe: int in _living_squad_models(state, tsq):
			var edge := Combat.BaseGeometry.edge_distance(unit, state.units[foe])
			if edge < best_edge:
				best_edge = edge
				best_foe = foe
	if best_foe < 0:
		return out
	var foe_unit: Dictionary = state.units[best_foe]
	var foe_pos: Vector2 = foe_unit.position
	var radii := Combat.BaseGeometry.bounding_radius(unit) + Combat.BaseGeometry.bounding_radius(foe_unit)
	var approach := foe_pos - origin
	if approach.length() < 0.001:
		approach = Vector2.RIGHT
	approach = approach.normalized()
	for angle_deg: float in [0.0, 25.0, -25.0, 50.0, -50.0, 75.0, -75.0, 100.0, -100.0, 135.0, -135.0, 180.0]:
		var dir := approach.rotated(deg_to_rad(angle_deg))
		var dest := foe_pos - dir * (radii + 0.05)
		var step := dest - origin
		if step.length() > remaining:
			dest = origin + step.normalized() * remaining * 0.95
		if dest.distance_to(origin) > 0.01 and not out.has(dest):
			out.append(dest)
	if out.is_empty():
		out.append(origin)
	return out


## Stages ONE contact model per call (front-to-back by nearest-enemy edge
## distance). Returns the acted result or {} when nothing can be staged.
func _stage_contact_step(state: Dictionary, ai_player: int, pc: Dictionary, rev: int, roller: Callable) -> Dictionary:
	var squad := int(pc.get("squad", -1))
	if squad < 0:
		return {}
	var kind := str(pc.get("kind", ""))
	var target_squads: Array[int] = []
	for t_var: Variant in pc.get("targets", []):
		target_squads.append(int(t_var))
	if target_squads.is_empty():
		var enemy := 2 if ai_player == 1 else 1
		target_squads = _living_owner_squads(state, enemy)
	var spent: Dictionary = pc.get("spent", {})
	var order: Array[int] = []
	for mid: int in _living_squad_models(state, squad):
		# One placement per model per contact move: a model already staged
		# (present in spent) is done, even if allowance remains â€” re-staging
		# it toward the same contact point would loop forever.
		if not spent.has(mid) and Combat.ContactActions.remaining(state, mid) > 0.05:
			order.append(mid)
	order.sort_custom(func(a: int, b: int) -> bool:
		var da := _nearest_edge_to_squads(state, a, target_squads)
		var db := _nearest_edge_to_squads(state, b, target_squads)
		return a < b if is_equal_approx(da, db) else da < db)
	var objective_index := int(pc.get("objective", -1))
	for mid: int in order:
		var step_key := "contact_stage:%d:%d:%s:%d:%d" % [int(state.get("round", 1)), int(state.get("turn", 1)), kind, squad, mid]
		if _was_tried(step_key):
			continue
		var remaining := Combat.ContactActions.remaining(state, mid)
		var candidates: Array[Vector2] = []
		if kind == "consolidate_objective" and objective_index >= 0:
			var objectives: Array = state.get("mission", {}).get("objectives", [])
			if objective_index < objectives.size():
				var goal := _objective_goal_point(state, objectives[objective_index], Vector2(state.units[mid].position))
				var origin: Vector2 = state.units[mid].position
				var to_goal := goal - origin
				if to_goal.length() > 0.01:
					candidates.append(origin + to_goal.normalized() * minf(remaining * 0.95, to_goal.length()))
		else:
			candidates = _contact_candidates(state, mid, target_squads, remaining)
		for dest: Vector2 in candidates:
			var res := _exec(state, ai_player, {"kind": MatchCommandService.STAGE_CONTACT, "model": mid, "destination": dest, "revision": int(state.get("revision", rev))}, roller, false)
			if bool(res.get("acted", false)):
				return res
		_mark_tried(step_key)
		if not spent.has(mid):
			# Model cannot legally stage anywhere reachable; leave it and
			# let the finish/cancel path resolve the move this step call
			# would loop on. Marking tried keeps progression moving.
			pass
	return {}


func _nearest_edge_to_squads(state: Dictionary, mid: int, squads: Array[int]) -> float:
	var best := INF
	if not state.get("units", {}).has(mid):
		return best
	for tsq: int in squads:
		for foe: int in _living_squad_models(state, tsq):
			best = minf(best, Combat.BaseGeometry.edge_distance(state.units[mid], state.units[foe]))
	return best


## Shared pending-contact resolution for charge/pile-in/consolidate:
## stage models one per step, then finish (cancel as the decline path).
func _resolve_pending_contact(state: Dictionary, ai_player: int, rev: int, roller: Callable) -> Dictionary:
	var pc: Dictionary = state.get("pending_contact", {})
	if pc.is_empty():
		return {}
	var staged := _stage_contact_step(state, ai_player, pc, rev, roller)
	if bool(staged.get("acted", false)):
		return staged
	var fin := _exec(state, ai_player, {"kind": MatchCommandService.FINISH_CONTACT, "cancel": false, "revision": int(state.get("revision", rev))}, roller, false)
	if bool(fin.get("acted", false)):
		return fin
	if str(pc.get("kind", "")) == "charge":
		_cancelled_charge_key = "%d:%d:%d:%d" % [int(state.get("round", 1)), int(state.get("turn", 1)), int(pc.get("squad", -1)), int(float(pc.get("maximum", 0.0)))]
	return _exec(state, ai_player, {"kind": MatchCommandService.FINISH_CONTACT, "cancel": true, "revision": int(state.get("revision", rev))}, roller)


func _step_charge(state: Dictionary, ai_player: int, rev: int, roller: Callable) -> Dictionary:
	var pc: Dictionary = state.get("pending_contact", {})
	if not pc.is_empty():
		return _resolve_pending_contact(state, ai_player, rev, roller)
	var pch: Dictionary = state.get("pending_charge", {})
	if not pch.is_empty():
		var squad := int(pch.get("squad", -1))
		var charge_key := "%d:%d:%d:%d" % [int(state.get("round", 1)), int(state.get("turn", 1)), squad, int(float(pch.get("maximum", 0.0)))]
		if charge_key == _cancelled_charge_key:
			_cancelled_charge_key = ""
			return _exec(state, ai_player, {"kind": MatchCommandService.CHARGE_ROLL, "decline": true, "revision": rev}, roller)
		var maximum := float(pch.get("maximum", 0.0))
		var selected: Array = pch.get("targets", [])
		var enemy := 2 if ai_player == 1 else 1
		var desired := -1
		var desired_edge := INF
		for tgt: int in _living_owner_squads(state, enemy):
			var edge := _edge_distance(state, squad, tgt)
			if edge <= minf(12.0, maximum) and edge < desired_edge:
				desired_edge = edge
				desired = tgt
		if desired < 0:
			return _exec(state, ai_player, {"kind": MatchCommandService.CHARGE_ROLL, "decline": true, "revision": rev}, roller)
		if selected.size() == 1 and int(selected[0]) == desired:
			var models := _living_squad_models(state, squad)
			if models.is_empty():
				return _exec(state, ai_player, {"kind": MatchCommandService.CHARGE_ROLL, "decline": true, "revision": rev}, roller)
			var begin := _exec(state, ai_player, {"kind": MatchCommandService.BEGIN_CONTACT, "model": models[0], "move_kind": "charge", "targets": selected, "revision": rev}, roller, false)
			if bool(begin.get("acted", false)):
				return begin
			return _exec(state, ai_player, {"kind": MatchCommandService.CHARGE_ROLL, "decline": true, "revision": int(state.get("revision", rev))}, roller)
		# Toggle semantics: CHARGE_TARGET adds when absent, removes when
		# present â€” select exactly the desired target, never re-submit it.
		var toggle_squad := desired if not selected.map(func(v: Variant) -> int: return int(v)).has(desired) else int(selected[0]) if int(selected[0]) != desired else int(selected[1])
		var toggle_model := _nearest_enemy_model_for(state, squad, toggle_squad)
		if toggle_model < 0:
			return _exec(state, ai_player, {"kind": MatchCommandService.CHARGE_ROLL, "decline": true, "revision": rev}, roller)
		var sel := _exec(state, ai_player, {"kind": MatchCommandService.CHARGE_TARGET, "target": toggle_model, "revision": rev}, roller, false)
		if bool(sel.get("acted", false)):
			return sel
		return _exec(state, ai_player, {"kind": MatchCommandService.CHARGE_ROLL, "decline": true, "revision": int(state.get("revision", rev))}, roller)
	var enemy := 2 if ai_player == 1 else 1
	var enemies := _living_owner_squads(state, enemy)
	for sq: int in _living_owner_squads(state, ai_player):
		var key := "charge:%d:%d:%d" % [int(state.get("round", 1)), int(state.get("turn", 1)), sq]
		if _was_tried(key):
			continue
		_mark_tried(key)
		if not _squad_benefits_from_melee(state, sq):
			continue
		var tgt := _nearest_target_squad(state, sq, enemies)
		var heroic := Combat.CoreReactions.heroic_charger(state, ai_player, sq)
		if tgt >= 0 and (heroic or _edge_distance(state, sq, tgt) <= 10.5):
			var models := _living_squad_models(state, sq)
			if models.is_empty():
				continue
			var ch := _exec(state, ai_player, {"kind": MatchCommandService.CHARGE_ROLL, "model": models[0], "decline": false, "revision": rev}, roller, false)
			if bool(ch.get("acted", false)):
				return ch
	return _exec(state, ai_player, {"kind": MatchCommandService.ADVANCE_PHASE, "revision": rev}, roller)


## Enemy model of `target_squad` nearest (edge) to any model of `squad`.
func _nearest_enemy_model_for(state: Dictionary, squad: int, target_squad: int) -> int:
	var best := -1
	var best_edge := INF
	for foe: int in _living_squad_models(state, target_squad):
		var edge := _nearest_edge_to_squads(state, foe, [squad])
		if edge < best_edge:
			best_edge = edge
			best = foe
	return best

func _step_fight(state: Dictionary, ai_player: int, rev: int, roller: Callable) -> Dictionary:
	var pc: Dictionary = state.get("pending_contact", {})
	if not pc.is_empty():
		return _resolve_pending_contact(state, ai_player, rev, roller)
	var enemy := 2 if ai_player == 1 else 1
	var enemies := _living_owner_squads(state, enemy)
	# Pile-in/consolidation steps are contact-placement steps, not attack
	# steps: FIGHT attempts there only fail on step grounds. Never burn a
	# squad's once-per-turn fight attempt during them â€” the attacks step
	# keys its own tried marks so a charged unit always gets to swing.
	var fight_step := str(state.get("fight_step", "attacks"))
	if fight_step not in ["attacks", "consolidation_reaction"]:
		return _exec(state, ai_player, {"kind": MatchCommandService.ADVANCE_PHASE, "revision": rev}, roller, false)
	# Only squads the FightQueue currently offers may fight; attempting a
	# non-selected squad fails on activation grounds, and burning its
	# once-per-turn mark then stalls the phase gate ("must fight").
	var eligible: Array[int] = Combat.FightQueue.choices(state, ai_player)
	var squads_to_try: Array[int] = eligible if not eligible.is_empty() else _living_owner_squads(state, ai_player)
	for sq: int in squads_to_try:
		var key := "fight:%d:%d:%d:%s:%d" % [int(state.get("round", 1)), int(state.get("turn", 1)), sq, fight_step, int(state.get("fight_selected", -1))]
		var engaged_sq := sq in eligible and Combat.FightQueue.engaged(state, sq)
		# Never skip a squad the engine currently offers and that is engaged:
		# the phase gate blocks advance until it fights, even if an earlier
		# attempt (e.g. before it became engaged) was marked tried
		# (match-0036 stall: stale mark + later engagement = softlock).
		if _was_tried(key) and not engaged_sq:
			continue
		var fighters := _living_squad_models(state, sq)
		if fighters.is_empty():
			continue
		var pairs := _engaged_fight_pairs(state, sq, fighters, enemies)
		var covered_targets: Dictionary = {}
		for pair: Array in pairs:
			covered_targets[int(pair[2])] = true
			var f_res := _exec(state, ai_player, {"kind": MatchCommandService.FIGHT, "attacker": int(pair[0]), "target": int(pair[1]), "revision": int(state.get("revision", rev))}, roller, false)
			if bool(f_res.get("acted", false)):
				_mark_tried(key)
				return f_res
		var ranked := _rank_targets(state, sq, enemies, true)
		if ranked.is_empty() and not engaged_sq:
			_mark_tried(key)
			continue
		for tgt: int in ranked:
			if covered_targets.has(tgt):
				continue
			var targets := _living_squad_models(state, tgt)
			if targets.is_empty():
				continue
			# Nearest attacker/target model pair for this target squad.
			var best_atk := fighters[0]
			var best_tgt := targets[0]
			var best_edge := INF
			for atk: int in fighters:
				for tmodel: int in targets:
					var edge := Combat.BaseGeometry.edge_distance(state.units[atk], state.units[tmodel])
					if edge < best_edge:
						best_edge = edge
						best_atk = atk
						best_tgt = tmodel
			var f_res2 := _exec(state, ai_player, {"kind": MatchCommandService.FIGHT, "attacker": best_atk, "target": best_tgt, "revision": int(state.get("revision", rev))}, roller, false)
			if bool(f_res2.get("acted", false)):
				_mark_tried(key)
				return f_res2
		# Every FIGHT failed (activation/selection not yet ours): leave the
		# squad unmarked so the next step retries when its activation
		# arrives instead of stalling the phase gate.
	# No squad fought this step. If an unengaged eligible fighter remains,
	# resolve its empty fight with an explicit squad selection (the engine
	# requires selected_squad when more than one choice is offered).
	for sq2: int in eligible:
		if Combat.FightQueue.engaged(state, sq2):
			continue
		var models2 := _living_squad_models(state, sq2)
		if models2.is_empty():
			continue
		return _exec(state, ai_player, {"kind": MatchCommandService.ADVANCE_PHASE, "model": models2[0], "revision": rev}, roller, false)
	return _exec(state, ai_player, {"kind": MatchCommandService.ADVANCE_PHASE, "revision": rev}, roller)


## Engaged attacker/target model pairs for one squad, nearest edge first.
## Returns [attacker_model, target_model, target_squad] rows (capped).
func _engaged_fight_pairs(state: Dictionary, sq: int, fighters: Array[int], enemies: Array[int]) -> Array:
	var pairs: Array = []
	for tgt: int in enemies:
		for atk: int in fighters:
			for tmodel: int in _living_squad_models(state, tgt):
				if Combat.Contact.within_engagement(state.units[atk], state.units[tmodel]):
					pairs.append([atk, tmodel, tgt, Combat.BaseGeometry.edge_distance(state.units[atk], state.units[tmodel])])
	pairs.sort_custom(func(a: Array, b: Array) -> bool:
		if is_equal_approx(float(a[3]), float(b[3])):
			return int(a[0]) < int(b[0]) or (int(a[0]) == int(b[0]) and int(a[1]) < int(b[1]))
		return float(a[3]) < float(b[3]))
	if pairs.size() > 12:
		pairs.resize(12)
	return pairs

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

func _objective_goal_point(state: Dictionary, obj: Dictionary, origin: Vector2) -> Vector2:
	if str(obj.get("kind", "")) == "terrain" and obj.get("bounds", null) is Rect2:
		var bounds: Rect2 = obj.bounds
		return Vector2(clampf(origin.x, bounds.position.x, bounds.end.x), clampf(origin.y, bounds.position.y, bounds.end.y))
	if obj.has("position"):
		return Vector2(obj.position)
	return origin


## Movement goal: hold a controlled objective with enemies in range;
## otherwise claim the nearest unheld objective not already claimed by a
## friendly squad this turn (spread, don't clump). Terrain objectives use
## their bounds, never ignored. register_claim marks the claim when the
## squad's move actually begins.
func _movement_goal_for_squad(state: Dictionary, ai_player: int, sq: int, register_claim: bool) -> Vector2:
	var origin := _squad_center(state, sq)
	var turn_key := "%d:%d:%d" % [int(state.get("round", 1)), int(state.get("turn", 1)), ai_player]
	if _claims_turn_key != turn_key:
		_claims_turn_key = turn_key
		_objective_claims.clear()
	var enemy := 2 if ai_player == 1 else 1
	var enemies := _living_owner_squads(state, enemy)
	if _squad_controls_objective(state, sq):
		var nearest_edge := INF
		for tgt: int in enemies:
			nearest_edge = minf(nearest_edge, _edge_distance(state, sq, tgt))
		if nearest_edge <= 36.0:
			return origin
	var objectives: Array = state.get("mission", {}).get("objectives", [])
	var best_index := -1
	var best_key := Vector2(INF, INF)
	for idx in range(objectives.size()):
		var obj: Dictionary = objectives[idx]
		if int(obj.get("controller", 0)) == ai_player:
			continue
		var point := _objective_goal_point(state, obj, origin)
		var claimed_by_other := _objective_claims.has(idx) and int(_objective_claims[idx]) != sq
		var key := Vector2(1.0 if claimed_by_other else 0.0, origin.distance_to(point))
		if key.x < best_key.x or (key.x == best_key.x and key.y < best_key.y):
			best_key = key
			best_index = idx
	if best_index >= 0:
		if register_claim:
			_objective_claims[best_index] = sq
		return _objective_goal_point(state, objectives[best_index], origin)
	var tgt := _nearest_target_squad(state, sq, enemies)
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


