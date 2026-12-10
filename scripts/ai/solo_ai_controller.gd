extends RefCounted
## Deterministic Heuristic Solo Practice AI Opponent (M11-C).
## Never mutates state directly; submits every action strictly through MatchCommandService.

const Combat = preload("res://scripts/edition_11/combat_scenario.gd")
const MatchCommandService = preload("res://scripts/edition_11/match_command_service.gd")
const PendingDecisions = preload("res://scripts/edition_11/pending_decision_registry.gd")

var _attempted: Dictionary = {}
var illegal_commands := 0
var last_error := ""
var last_command: Dictionary = {}

func reset() -> void:
	_attempted.clear()
	illegal_commands = 0
	last_error = ""
	last_command = {}

func step(state: Dictionary, ai_player: int, roller: Callable = Callable()) -> Dictionary:
	if int(state.get("test_winner", 0)) != 0 or int(state.get("round", 1)) > 5:
		return {"acted": false, "reason": "match_over", "error": ""}
	var actor := Combat.actor(state)
	if actor != ai_player:
		return {"acted": false, "reason": "not_actor", "error": ""}
	var rev := int(state.get("revision", 0))

	# 1. Projected decision windows in MatchActor precedence order
	var win := _handle_pending_decisions(state, ai_player, rev, roller)
	if not win.is_empty():
		return win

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
			if not raw_choices.is_empty():
				var picked_raw: Dictionary = _pick_raw_choice(raw_choices)
				return _exec(state, ai_player, {"kind": MatchCommandService.SELECT_UNIT_CHOICE, "choice": picked_raw, "point": Vector2.ZERO, "revision": rev}, roller)
		return {}
	if int(decision.get("priority_player_id", -1)) != ai_player:
		return {}
	var options: Array = decision.get("legal_options", [])
	if options.is_empty():
		return {}
	var source := str(decision.get("source", ""))
	var dec_id := str(decision.get("decision_id", ""))
	var chosen: Dictionary = _pick_option(source, options, dec_id)
	var opt_id := str(chosen.get("id", ""))
	_mark_tried("opt:%s:%s" % [dec_id, opt_id])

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
			var st_env := {"_decision_type": MatchCommandService.STRATAGEM_DECISION_ENVELOPE, "decision_id": dec_id, "option_id": opt_id, "choice": _option_to_choice(chosen)}
			return _exec(state, ai_player, {"kind": MatchCommandService.COMMAND_REACTION, "choice": st_env, "revision": rev}, roller)
		"reanimation":
			var re_env := {"_decision_type": MatchCommandService.REANIMATION_DECISION_ENVELOPE, "decision_id": dec_id, "option_id": opt_id, "choice": _option_to_choice(chosen)}
			var re_pt := Vector2.ZERO
			var re_sq := int(chosen.get("target", -1))
			if re_sq >= 0 and state.get("squads", {}).has(re_sq) and not _living_squad_models(state, re_sq).is_empty():
				re_pt = _squad_center(state, re_sq) + Vector2(1.0, 0.0)
			return _exec(state, ai_player, {"kind": MatchCommandService.RESOLVE_REANIMATION, "choice": re_env, "point": re_pt, "revision": rev}, roller)
		"mission-preparation", "unit-actions":
			var raw_choices := Combat.unit_choices(state, ai_player)
			var matched_choice := _match_unit_choice_in(raw_choices, chosen)
			var u_env := {"_decision_type": MatchCommandService.UNIT_CHOICE_ENVELOPE, "decision_id": dec_id, "option_id": opt_id, "choice": matched_choice}
			var u_pt := Vector2.ZERO
			if str(chosen.get("action", "")) == "ingress-place":
				u_pt = _ingress_point(state, int(chosen.get("model", -1)))
			var u_res := _exec(state, ai_player, {"kind": MatchCommandService.SELECT_UNIT_CHOICE, "choice": u_env, "point": u_pt, "revision": rev}, roller, options.size() <= 1)
			if bool(u_res.get("acted", false)) or options.size() <= 1:
				return u_res
			var setup_err := str(u_res.get("error", ""))
			var candidates := _ordered_setup_fallbacks(state, ai_player, options, dec_id, setup_err)
			for alt: Dictionary in candidates:
				var alt_id := str(alt.get("id", ""))
				_mark_tried("opt:%s:%s" % [dec_id, alt_id])
				if str(alt.get("action", "")) == "attach":
					_mark_tried("attach:%d:%d" % [ai_player, int(alt.get("model", -1))])
				var alt_choice := _match_unit_choice_in(raw_choices, alt)
				var alt_env := {"_decision_type": MatchCommandService.UNIT_CHOICE_ENVELOPE, "decision_id": dec_id, "option_id": alt_id, "choice": alt_choice}
				var alt_res := _exec(state, ai_player, {"kind": MatchCommandService.SELECT_UNIT_CHOICE, "choice": alt_env, "point": Vector2.ZERO, "revision": rev}, roller, false)
				if bool(alt_res.get("acted", false)):
					return alt_res
			illegal_commands += 1
			return u_res
	return {}

func _ordered_setup_fallbacks(state: Dictionary, ai_player: int, options: Array, dec_id: String, setup_err: String) -> Array:
	var prioritized: Array = []
	var remainder: Array = []
	var need_warlord := "Warlord" in setup_err
	var need_attach := "Support" in setup_err or "attach" in setup_err.to_lower()
	var need_reserves := "Reserve" in setup_err or "Drop Pod" in setup_err or "Aircraft" in setup_err
	for alt_var: Variant in options:
		var alt: Dictionary = alt_var
		var alt_id := str(alt.get("id", ""))
		var alt_act := str(alt.get("action", ""))
		var alt_key := "attach:%d:%d" % [ai_player, int(alt.get("model", -1))] if alt_act == "attach" else "opt:%s:%s" % [dec_id, alt_id]
		if _was_tried(alt_key):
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
		elif alt_act != "setup-done":
			remainder.append(alt)
	prioritized.append_array(remainder)
	return prioritized

func _pick_option(source: String, options: Array, dec_id: String) -> Dictionary:
	var fallback: Dictionary = options[0]
	for opt_var: Variant in options:
		var opt: Dictionary = opt_var
		var oid := str(opt.get("id", ""))
		if _was_tried("opt:%s:%s" % [dec_id, oid]):
			continue
		var act := str(opt.get("action", ""))
		var val := str(opt.get("value", ""))
		if source in ["stratagems", "unit-actions"] and (act.ends_with("-pass") or act.ends_with("-decline") or act.ends_with("-skip") or act == "pass" or act == "setup-done" or val in ["decline", "none", "skip", "setup-done"]):
			return opt
		if source == "reanimation" and ("heal" in val or act.ends_with("-pass") or val == "pass"):
			return opt
		if fallback == options[0] and _was_tried("opt:%s:%s" % [dec_id, str(fallback.get("id", ""))]):
			fallback = opt
	for opt_var: Variant in options:
		var opt: Dictionary = opt_var
		if not _was_tried("opt:%s:%s" % [dec_id, str(opt.get("id", ""))]):
			return opt
	return fallback

func _pick_raw_choice(choices: Array) -> Dictionary:
	for c_var: Variant in choices:
		if not c_var is Dictionary:
			continue
		var c: Dictionary = c_var
		var act := str(c.get("action", ""))
		var val := str(c.get("value", ""))
		if act.ends_with("-pass") or act.ends_with("-decline") or act.ends_with("-skip") or act == "pass" or act == "setup-done" or val in ["decline", "none", "skip", "setup-done"]:
			return c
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

func _step_deployment(state: Dictionary, ai_player: int, rev: int, roller: Callable) -> Dictionary:
	var sug := _exec(state, ai_player, {"kind": MatchCommandService.DEPLOYMENT_DEPLOY_SUGGESTED, "revision": rev}, roller, false)
	if bool(sug.get("acted", false)):
		return sug
	# Suggested/preset can fail when a materialized formation overlaps or sits
	# outside the zone; nudge one model to a validated nearby point instead.
	var current_squad := Combat.Deployment.current(state)
	if current_squad >= 0:
		for mid: int in _living_squad_models(state, current_squad):
			var mpos := Vector2(state.units[mid].position)
			for step_idx: int in range(8):
				var dest := mpos + Vector2.from_angle(TAU * float(step_idx) / 8.0) * 2.0
				if Combat.Deployment.position_error(state, mid, dest).is_empty():
					var placed := _exec(state, ai_player, {"kind": MatchCommandService.PLACE_MODEL, "model": mid, "destination": dest, "revision": int(state.get("revision", rev))}, roller, false)
					if bool(placed.get("acted", false)):
						return placed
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
		if tgt >= 0 and _squad_center(state, sq).distance_to(_squad_center(state, tgt)) <= 9.0:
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
