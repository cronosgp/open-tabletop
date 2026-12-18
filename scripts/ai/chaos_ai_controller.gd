extends RefCounted
## ChaosAiController (Tool 1): OpenSpiel-inspired legal-action explorer.
## `legal_actions(state, player)` enumerates every currently projected legal
## command (pending decisions, movement modes, shooting/charge/fight targets,
## actions, advance) as {"command", "weight", "tag"} rows. `step()` picks a
## weighted-random legal action through the seeded RNG, biased toward
## under-tested mechanics (stratagem uses, reactions, Fall Back, Actions).
## Never mutates state directly; execution is strictly MatchCommandService.

const Combat = preload("res://scripts/edition_11/combat_scenario.gd")
const Pathfinder = preload("res://scripts/edition_11/movement_pathfinder.gd")
const FactionInteractiveActions = preload("res://scripts/edition_11/faction_interactive_actions.gd")
const MatchCommandService = preload("res://scripts/edition_11/match_command_service.gd")
const PendingDecisions = preload("res://scripts/edition_11/pending_decision_registry.gd")
const Deployment = preload("res://scripts/edition_11/deployment.gd")

const DECISION_ORDER := [
	"mission-preparation", "awakened-attachment", "reanimation",
	"combat-doctrines", "unit-actions", "oath-of-moment", "vowed-target",
	"stratagems", "damage-allocation", "coherency", "escape-wounds",
]
const MOVE_TYPES := ["normal", "advance", "desperate_escape", "stationary"]

var _rng := RandomNumberGenerator.new()
var illegal_attempts := 0
var legal_attempts := 0
var last_error := ""
var last_command: Dictionary = {}
var last_tag := ""
## Movement-window placement tracking (Milestone A bot-loop fix): keyed by
## round/turn/squad plus the revision at which the window was first seen, so
## a model placed once in a window is never offered another PLACE_MODEL in
## the same window. Prevents the match-0034 movement-cycling max_steps stall.
var _move_window_id := ""
var _move_window_rev := -1
var _move_placed_models: Dictionary = {}
var _move_total_placements := 0
## Consecutive movement fallbacks for the same pending move: cancel:true
## retains pending_move by design, so repeated fallbacks mean every legal
## placement/finish is failing (e.g. desperate escapes that cannot end
## unengaged along the offered lines) — the deterministic breaker then
## sweeps fanned escape translations directly instead of looping forever.
var _move_cancel_streak := 0
var _move_cancel_key := ""
## Deployment-setup options already successfully applied in the current
## setup window (action:model:target): loadout toggles otherwise flip
## forever (each toggle "succeeds") while setup-done stays unattempted.
var _setup_tried: Dictionary = {}
## Reset-style decision options already applied successfully this turn:
## resets (e.g. placement previews) succeed without consuming the
## decision window, so re-offering them loops forever (seed 1089).
var _reset_tried: Dictionary = {}
## Placement-preview options already applied successfully this turn:
## previewing the same model again succeeds without consuming the
## window, so the explorer must move on to confirm instead of looping.
var _place_tried: Dictionary = {}
## Faction interactive actions already applied successfully this
## turn+phase: repeatable successes (toggles with no once-per-phase
## ledger) otherwise loop forever (seed 1182 faction-action loop).
var _faction_tried: Dictionary = {}
## Simulated placement points by (turn, action, model, target, anchor,
## window placements): _choice_point deep-duplicates the state per
## candidate, so caching keeps multi-model placement windows affordable.
var _point_cache: Dictionary = {}
## Deployment nudge destinations already applied successfully: without
## this, individually-valid nudges ping-pong models between points while
## the formation never resolves (hundreds of deployment steps).
var _deploy_nudge_tried: Dictionary = {}


func configure(seed_value: int) -> void:
	_rng.seed = seed_value


func reset() -> void:
	illegal_attempts = 0
	legal_attempts = 0
	last_error = ""
	last_command = {}
	last_tag = ""
	_move_window_id = ""
	_move_window_rev = -1
	_move_placed_models = {}
	_move_total_placements = 0
	_setup_tried.clear()
	_reset_tried.clear()
	_place_tried.clear()
	_faction_tried.clear()
	_point_cache.clear()
	_deploy_nudge_tried.clear()


func legal_actions(state: Dictionary, ai_player: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if int(state.get("test_winner", 0)) != 0 or int(state.get("round", 1)) > 5:
		return out
	if Combat.actor(state) != ai_player:
		return out
	var rev := int(state.get("revision", 0))
	var decision := PendingDecisions.current(state, DECISION_ORDER)
	if not decision.is_empty() and int(decision.get("priority_player_id", -1)) == ai_player:
		for opt_var: Variant in decision.get("legal_options", []):
			var row := _decision_command(state, ai_player, rev, decision, opt_var)
			if not row.is_empty():
				out.append(row)
		if not out.is_empty():
			return _dedupe(out)
	# Raw legacy windows without a projected decision (mirrors SoloAi fallback).
	var hz: Dictionary = state.get("pending_hazard", {})
	if not hz.is_empty() and int(hz.get("player", -1)) == ai_player:
		var eligible := Combat.Hazard.eligible(state)
		if not eligible.is_empty():
			out.append({"command": {"kind": MatchCommandService.ALLOCATE_DAMAGE, "model": eligible[0], "revision": rev}, "weight": 2, "tag": "hazard-allocate"})
	if out.is_empty() and (
		Combat.UnitActions.actor(state) == ai_player
		or Combat.UnitActions.phase_decision_actor(state) == ai_player
		or Combat.DetachmentStratagems.shooting_reaction_actor(state) == ai_player
		or Combat.CoreReactions.actor(state) == ai_player
	):
		var raw_choices: Array = Combat.unit_choices(state, ai_player)
		if raw_choices.is_empty() and Combat.CoreReactions.actor(state) == ai_player:
			raw_choices = Combat.CoreReactions.choices(state, ai_player)
		for choice_var: Variant in raw_choices:
			if choice_var is Dictionary:
				# Placement points are resolved lazily in step() at attempt
				# time; simulating them for every enumerated row is prohibitive.
				out.append({"command": {"kind": MatchCommandService.SELECT_UNIT_CHOICE, "choice": choice_var, "point": Vector2.ZERO, "revision": rev}, "weight": 2, "tag": "raw-unit-choice"})
	if not out.is_empty():
		return _dedupe(out)
	# Live faction stratagems / interactive abilities (Milestone B): high
	# exploration weight, capped at two offers per step; the dispatcher's
	# once-per-phase ledger prevents repeat cycling.
	var interactive_all := FactionInteractiveActions.available_actions(state, ai_player)
	var interactive: Array = []
	for descriptor_var: Variant in interactive_all:
		var descriptor: Dictionary = descriptor_var
		if not _faction_tried.has(_faction_key(state, descriptor)):
			interactive.append(descriptor)
	# Rotate the two offered descriptors by revision so exploration covers
	# different stratagems over time instead of the same first entries.
	var offer_start := 0
	if interactive.size() > 2:
		offer_start = rev % interactive.size()
	for offer_i: int in range(mini(2, interactive.size())):
		var descriptor: Dictionary = interactive[(offer_start + offer_i) % interactive.size()]
		out.append({"command": {"kind": MatchCommandService.FACTION_INTERACTIVE_ACTION, "action_id": str(descriptor.get("action_id", "")), "squad": int(descriptor.get("squad", -1)), "target_squad": int(descriptor.get("target_squad", -1)), "option": str(descriptor.get("option", "")), "capability_id": str(descriptor.get("capability_id", "")), "faction_id": str(descriptor.get("faction_id", "")), "revision": rev}, "weight": 4, "tag": "faction-action"})
	var phase := str(state.get("phase", ""))
	match phase:
		"deployment":
			out.append({"command": {"kind": MatchCommandService.DEPLOYMENT_DEPLOY_SUGGESTED, "revision": rev}, "weight": 3, "tag": "deploy-suggested"})
			out.append({"command": {"kind": MatchCommandService.DEPLOYMENT_PRESET, "revision": rev}, "weight": 2, "tag": "deploy-preset"})
			out.append({"command": {"kind": MatchCommandService.DEPLOYMENT_CONFIRM, "revision": rev}, "weight": 2, "tag": "deploy-confirm"})
			# Placement nudges only when suggested deployment currently errors
			# (preview overlap/coherency): lets the explorer resolve formations
			# the preset cannot, without drowning progress commands.
			if not Deployment.suggested_error(state, ai_player, rev).is_empty():
				var current_squad := Deployment.current(state)
				if current_squad >= 0:
					# Only models whose preview position is itself illegal get
					# nudges (zone-clamped candidates first), keeping the
					# per-step attempt budget focused on fixable placements.
					var nudge_models: Array = []
					for mid: int in _living_squad_models(state, current_squad):
						if not Deployment.position_error(state, mid, Vector2(state.units[mid].position)).is_empty():
							nudge_models.append(mid)
					if nudge_models.is_empty():
						nudge_models = _living_squad_models(state, current_squad)
					# Per-step simulation budget: validating nudges for every
					# invalid model on every step made deployment loops take
					# seconds per step (soak match_timeouts). One placement
					# lands per step anyway; the next step re-evaluates.
					if nudge_models.size() > 2:
						nudge_models = nudge_models.slice(0, 2)
					for mid2: int in nudge_models:
						var mpos2 := Vector2(state.units[mid2].position)
						var sim_valid: Array[Vector2] = []
						var fallback_valid: Array[Vector2] = []
						var sorted_points := Deployment.nudge_points(state, ai_player, mid2)
						sorted_points.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.distance_to(mpos2) < b.distance_to(mpos2))
						for dest2: Vector2 in sorted_points:
							if sim_valid.size() >= 2:
								break
							if _deploy_nudge_tried.has("%d:%d:%.1f:%.1f" % [current_squad, mid2, dest2.x, dest2.y]):
								continue
							if dest2.distance_to(mpos2) < 0.05 or not Deployment.position_error(state, mid2, dest2).is_empty():
								continue
							if fallback_valid.size() < 4:
								fallback_valid.append(dest2)
							var sim: Dictionary = state.duplicate(true)
							sim.units[mid2].position = dest2
							if Deployment.preset(sim, ai_player, rev).is_empty() and Deployment.confirm_error(sim).is_empty():
								sim_valid.append(dest2)
						# Prefer simulation-validated placements (preset+confirm
						# pass with the model moved); otherwise keep a few
						# individually legal nudges for exploration.
						var offered: Array[Vector2] = sim_valid if not sim_valid.is_empty() else fallback_valid
						for dest3: Vector2 in offered:
							out.append({"command": {"kind": MatchCommandService.PLACE_MODEL, "model": mid2, "destination": dest3, "revision": rev}, "weight": 2, "tag": "deploy-place-nudge"})
		"movement":
			out.append_array(_movement_actions(state, ai_player, rev))
		"shooting":
			out.append_array(_pair_actions(state, ai_player, rev, MatchCommandService.SHOOT))
		"charge":
			out.append_array(_charge_actions(state, ai_player, rev))
		"fight":
			out.append_array(_fight_actions(state, ai_player, rev))
	if phase != "deployment":
		out.append({"command": {"kind": MatchCommandService.ADVANCE_PHASE, "revision": rev}, "weight": 1, "tag": "advance-phase"})
	return _dedupe(out)


func step(state: Dictionary, ai_player: int, roller: Callable = Callable()) -> Dictionary:
	if str(state.get("phase", "")) != "deployment":
		_setup_tried.clear()
	var actions := legal_actions(state, ai_player)
	if actions.is_empty():
		return {"acted": false, "reason": "no_legal_actions", "error": "", "attempts": 0}
	var bag: Array = []
	for row: Dictionary in actions:
		for _i: int in range(maxi(1, int(row.get("weight", 1)))):
			bag.append(row)
	# Fisher-Yates with the seeded RNG (Array.shuffle uses the global RNG,
	# which would break replay determinism).
	for i: int in range(bag.size() - 1, 0, -1):
		var j := _rng.randi_range(0, i)
		var tmp: Variant = bag[i]
		bag[i] = bag[j]
		bag[j] = tmp
	var ordered: Array[Dictionary] = []
	var seen: Dictionary = {}
	for row_var: Variant in bag:
		var row: Dictionary = row_var
		var key := var_to_str(row.get("command", {}))
		if seen.has(key):
			continue
		seen[key] = true
		ordered.append(row)
	# Deployment declarations: attempt setup-done before any random
	# reserve/toggle successes can burn the half-army reserves cap or
	# re-pick Warlord forever (setup-done only succeeds once its
	# prerequisites are met, and failed attempts fall through safely).
	if str(state.get("phase", "")) == "deployment":
		var setup_done_rows: Array[Dictionary] = []
		var rest_rows: Array[Dictionary] = []
		for row3: Dictionary in ordered:
			if _row_action(row3) == "setup-done":
				setup_done_rows.append(row3)
			else:
				rest_rows.append(row3)
		if not setup_done_rows.is_empty():
			setup_done_rows.append_array(rest_rows)
			ordered = setup_done_rows
		# Reserves are attempted last during deployment: a voluntary
		# reserve succeeding before Warlord/setup-done complete can burn
		# the half-army cap and make mandatory Aircraft placement fail
		# forever. They are only reached when everything earlier fails
		# (e.g. Drop Pod squads that genuinely must reserve).
		var reserve_rows: Array[Dictionary] = []
		var non_reserve_rows: Array[Dictionary] = []
		for row5: Dictionary in ordered:
			if _row_action(row5) == "reserve":
				reserve_rows.append(row5)
			else:
				non_reserve_rows.append(row5)
		non_reserve_rows.append_array(reserve_rows)
		ordered = non_reserve_rows
		# Drop setup options already applied successfully this window
		# (loadout toggles flip-flop and Warlord re-picks succeed forever
		# otherwise). setup-done stays available: it must be
		# re-attemptable after prerequisites land.
		var filtered_setup: Array[Dictionary] = []
		for row4: Dictionary in ordered:
			var row_act := _row_action(row4)
			if row_act in ["setup-done", "attach", "battle-done"] or not _setup_tried.has(_row_key(row4)):
				filtered_setup.append(row4)
		if not filtered_setup.is_empty():
			ordered = filtered_setup
	var attempts := 0
	for row2: Dictionary in ordered:
		if attempts >= 20:
			break
		attempts += 1
		legal_attempts += 1
		var command: Dictionary = row2.get("command", {})
		# Resolve placement points only for rows actually attempted:
		# simulating every enumerated placement row up front dominated
		# step time in placement windows (soak match_timeouts).
		if str(command.get("kind", "")) == MatchCommandService.SELECT_UNIT_CHOICE:
			var attempt_act := str(_row_choice(row2).get("action", ""))
			if attempt_act.ends_with("-place") and attempt_act != "ingress-place":
				command = command.duplicate(true)
				command["point"] = _choice_point(state, ai_player, command)
		last_command = command.duplicate(true)
		last_tag = str(row2.get("tag", ""))
		var out := MatchCommandService.execute(state, ai_player, command, roller)
		var err := str(out.get("error", ""))
		if err.is_empty():
			if str(state.get("phase", "")) == "deployment":
				var done_key := _row_key(row2)
				if not done_key.is_empty():
					_setup_tried[done_key] = true
			var acted_choice := _row_choice(row2)
			if str(acted_choice.get("action", "")).ends_with("-reset"):
				_reset_tried["%d:%s:%d:%d" % [int(state.get("turn", 1)), str(acted_choice.get("action", "")), int(acted_choice.get("model", -1)), int(acted_choice.get("target", -1))]] = true
			if str(acted_choice.get("action", "")).ends_with("-place"):
				_place_tried["%d:%s:%d:%d" % [int(state.get("turn", 1)), str(acted_choice.get("action", "")), int(acted_choice.get("model", -1)), int(acted_choice.get("target", -1))]] = true
			if str(command.get("kind", "")) == MatchCommandService.FACTION_INTERACTIVE_ACTION:
				_faction_tried[_faction_key(state, command)] = true
			if last_tag == "deploy-place-nudge" and str(command.get("kind", "")) == MatchCommandService.PLACE_MODEL:
				var nudge_dest: Vector2 = command.get("destination", Vector2.ZERO)
				_deploy_nudge_tried["%d:%d:%.1f:%.1f" % [Deployment.current(state), int(command.get("model", -1)), nudge_dest.x, nudge_dest.y]] = true
			if str(command.get("kind", "")) == MatchCommandService.PLACE_MODEL and not state.get("pending_move", {}).is_empty():
				var placed_mid := int(command.get("model", -1))
				_move_placed_models[placed_mid] = int(_move_placed_models.get(placed_mid, 0)) + 1
				_move_total_placements += 1
			_move_cancel_streak = 0
			return {"acted": true, "error": "", "command": command, "tag": last_tag, "attempts": attempts, "message": str(out.get("message", ""))}
		illegal_attempts += 1
		last_error = err
	# Movement-window fallback: if finish-movement (cancel:false) errors,
	# cancel the pending move cleanly so the window cannot cycle forever.
	if not state.get("pending_move", {}).is_empty():
		var pm_now: Dictionary = state.get("pending_move", {})
		var streak_key := "%d:%d:%d" % [int(state.get("round", 1)), int(state.get("turn", 1)), int(pm_now.get("squad", -1))]
		if streak_key == _move_cancel_key:
			_move_cancel_streak += 1
		else:
			_move_cancel_key = streak_key
			_move_cancel_streak = 1
		if _move_cancel_streak >= 5:
			var breaker := _break_movement_loop(state, ai_player, roller)
			if not breaker.is_empty():
				_move_cancel_streak = 0
				breaker["attempts"] = attempts
				return breaker
		legal_attempts += 1
		attempts += 1
		var cancel_cmd := {"kind": MatchCommandService.FINISH_MOVEMENT, "cancel": true, "revision": int(state.get("revision", 0))}
		last_command = cancel_cmd.duplicate(true)
		last_tag = "cancel-movement-fallback"
		var cancel_out := MatchCommandService.execute(state, ai_player, cancel_cmd, roller)
		if str(cancel_out.get("error", "")).is_empty():
			return {"acted": true, "error": "", "command": cancel_cmd, "tag": last_tag, "attempts": attempts, "message": str(cancel_out.get("message", ""))}
		illegal_attempts += 1
		last_error = str(cancel_out.get("error", ""))
	# Guaranteed progress fallback: advancing the phase is legal whenever no
	# decision window blocks it, so a stall here means a real gate exists.
	if str(state.get("phase", "")) != "deployment":
		legal_attempts += 1
		attempts += 1
		var adv := {"kind": MatchCommandService.ADVANCE_PHASE, "revision": int(state.get("revision", 0))}
		last_command = adv.duplicate(true)
		last_tag = "advance-phase"
		var adv_out := MatchCommandService.execute(state, ai_player, adv, roller)
		if str(adv_out.get("error", "")).is_empty():
			return {"acted": true, "error": "", "command": adv, "tag": last_tag, "attempts": attempts, "message": str(adv_out.get("message", ""))}
		illegal_attempts += 1
		last_error = str(adv_out.get("error", ""))
	return {"acted": false, "error": last_error, "command": last_command, "tag": last_tag, "attempts": attempts}


func _faction_key(state: Dictionary, row: Dictionary) -> String:
	return "%d:%s:%s:%d:%d:%s" % [int(state.get("turn", 1)), str(state.get("phase", "")), str(row.get("action_id", "")), int(row.get("squad", -1)), int(row.get("target_squad", -1)), str(row.get("option", ""))]


## Extracts the unit-choice action id from a legal-action row (decision
## envelope or raw choice), "" when the row carries no unit choice.
func _row_choice(row: Dictionary) -> Dictionary:
	var command: Variant = row.get("command", {})
	if not command is Dictionary:
		return {}
	var choice: Variant = (command as Dictionary).get("choice", {})
	if not choice is Dictionary:
		return {}
	var inner: Variant = (choice as Dictionary).get("choice", choice)
	return inner if inner is Dictionary else {}


func _row_action(row: Dictionary) -> String:
	return str(_row_choice(row).get("action", ""))


func _row_key(row: Dictionary) -> String:
	var choice := _row_choice(row)
	if choice.is_empty():
		return ""
	return "%s:%d:%d" % [str(choice.get("action", "")), int(choice.get("model", -1)), int(choice.get("target", -1))]


func _decision_command(state: Dictionary, ai_player: int, rev: int, decision: Dictionary, opt_var: Variant) -> Dictionary:
	if not opt_var is Dictionary:
		return {}
	var opt: Dictionary = opt_var
	var opt_id := str(opt.get("id", ""))
	var source := str(decision.get("source", ""))
	var dec_id := str(decision.get("decision_id", ""))
	var act := str(opt.get("action", ""))
	var val := str(opt.get("value", ""))
	var passive := act.ends_with("-pass") or act.ends_with("-decline") or act.ends_with("-skip") or act == "pass" or val in ["decline", "none", "skip", "setup-done"]
	var weight := 1
	var command: Dictionary = {}
	match source:
		"combat-doctrines":
			command = {"kind": MatchCommandService.SELECT_DOCTRINE, "doctrine": val, "decision_id": dec_id, "option_id": opt_id, "revision": rev}
		"oath-of-moment":
			command = {"kind": MatchCommandService.SELECT_OATH_TARGET, "target": int(opt.get("target", -1)), "decision_id": dec_id, "option_id": opt_id, "revision": rev}
		"vowed-target":
			command = {"kind": MatchCommandService.SELECT_VOWED_OBJECTIVE, "target": int(opt.get("target", -1)), "decision_id": dec_id, "option_id": opt_id, "revision": rev}
		"awakened-attachment":
			command = {"kind": MatchCommandService.SELECT_AWAKENED_ATTACHMENT, "bodyguard": int(opt.get("target", -1)), "decision_id": dec_id, "option_id": opt_id, "revision": rev}
		"damage-allocation":
			command = {"kind": MatchCommandService.ALLOCATE_DAMAGE, "model": int(opt.get("model", -1)), "decision_id": dec_id, "option_id": opt_id, "revision": rev}
			weight = 2
		"coherency":
			command = {"kind": MatchCommandService.REMOVE_COHERENCY, "model": int(opt.get("model", -1)), "decision_id": dec_id, "option_id": opt_id, "revision": rev}
		"escape-wounds":
			var esc_env := {"_decision_type": MatchCommandService.ESCAPE_WOUND_DECISION_ENVELOPE, "decision_id": dec_id, "option_id": opt_id, "choice": _option_to_choice(opt)}
			command = {"kind": MatchCommandService.ALLOCATE_ESCAPE_WOUND, "choice": esc_env, "revision": rev}
			weight = 3
		"stratagems":
			# Never offer a re-roll the engine will reject (wrong window,
			# CP, or unavailable faction ability); the keep-result option
			# remains and always progresses the window.
			if not val.is_empty() and not Combat.Stratagems.use_error(state, ai_player, int(opt.get("target", -1)), val, rev).is_empty():
				return {}
			var st_env := {"_decision_type": MatchCommandService.STRATAGEM_DECISION_ENVELOPE, "decision_id": dec_id, "option_id": opt_id, "choice": _option_to_choice(opt)}
			command = {"kind": MatchCommandService.COMMAND_REACTION, "choice": st_env, "revision": rev}
			weight = 1 if passive else 3
		"reanimation":
			var re_env := {"_decision_type": MatchCommandService.REANIMATION_DECISION_ENVELOPE, "decision_id": dec_id, "option_id": opt_id, "choice": _option_to_choice(opt)}
			var re_pt := Vector2.ZERO
			var re_sq := int(opt.get("target", -1))
			if re_sq >= 0 and state.get("squads", {}).has(re_sq) and not _living_squad_models(state, re_sq).is_empty():
				re_pt = _squad_center(state, re_sq) + Vector2(1.0, 0.0)
			command = {"kind": MatchCommandService.RESOLVE_REANIMATION, "choice": re_env, "point": re_pt, "revision": rev}
			weight = 1 if passive else 2
		"mission-preparation", "unit-actions":
			if act.ends_with("-reset") and _reset_tried.has("%d:%s:%d:%d" % [int(state.get("turn", 1)), act, int(opt.get("model", -1)), int(opt.get("target", -1))]):
				return {}
			if act.ends_with("-place") and _place_tried.has("%d:%s:%d:%d" % [int(state.get("turn", 1)), act, int(opt.get("model", -1)), int(opt.get("target", -1))]):
				return {}
			var raw_choices := Combat.unit_choices(state, ai_player)
			var matched_choice := _match_unit_choice_in(raw_choices, opt)
			var u_env := {"_decision_type": MatchCommandService.UNIT_CHOICE_ENVELOPE, "decision_id": dec_id, "option_id": opt_id, "choice": matched_choice}
			var u_pt := Vector2.ZERO
			if act == "ingress-place":
				u_pt = _ingress_point(state, int(opt.get("model", -1)))
			command = {"kind": MatchCommandService.SELECT_UNIT_CHOICE, "choice": u_env, "point": u_pt, "revision": rev}
			# Non-ingress placement points are resolved lazily in step().
			var explore := act.contains("reserve") or act.contains("deep") or act.contains("ingress") or act.begins_with("detachment-stratagem")
			weight = 3 if explore and not passive else (1 if passive else 2)
			# During deployment declarations, voluntary reserves must not
			# burn the half-army cap before setup-done can place mandatory
			# Aircraft/Drop Pod reserves; keep them offered, deprioritized.
			if str(state.get("phase", "")) == "deployment" and act == "reserve":
				weight = 1
		_:
			return {}
	if command.is_empty():
		return {}
	return {"command": command, "weight": weight, "tag": "decision:%s:%s" % [source, opt_id]}


## Returns true when the current movement window is exhausted for `mid`:
## the model was already placed once in this window, or total placements
## reached maxi(3, living squad count).
func _movement_window_exhausted(state: Dictionary, sq: int, mid: int) -> bool:
	var window_id := "%d:%d:%d" % [int(state.get("round", 1)), int(state.get("turn", 1)), sq]
	if window_id != _move_window_id:
		_move_window_id = window_id
		_move_window_rev = int(state.get("revision", 0))
		_move_placed_models = {}
		_move_total_placements = 0
	var living := _living_squad_models(state, sq).size()
	if int(_move_placed_models.get(mid, 0)) > 0:
		return true
	return _move_total_placements >= maxi(3, living)


## Deterministic movement-loop breaker: sweeps fanned translations of the
## whole squad (away from the nearest enemy first) at 95%/60%/35% of each
## model's remaining allowance, resetting placements via cancel between
## attempts, until one translation places every model and finishes legally.
## Returns an acted step result or {} when no translation works.
func _break_movement_loop(state: Dictionary, ai_player: int, roller: Callable) -> Dictionary:
	var pm: Dictionary = state.get("pending_move", {})
	if pm.is_empty():
		return {}
	var sq := int(pm.get("squad", -1))
	var models := _living_squad_models(state, sq)
	if sq < 0 or models.is_empty():
		return {}
	var centroid := Vector2.ZERO
	for mid: int in models:
		centroid += Vector2(state.units[mid].position)
	centroid /= float(models.size())
	var foe_pos := centroid
	var foe_best := INF
	var foe_owner := 1 if ai_player == 2 else 2
	for foe_sq: int in _living_owner_squads(state, foe_owner):
		for foe_mid: int in _living_squad_models(state, foe_sq):
			var fp := Vector2(state.units[foe_mid].position)
			if centroid.distance_to(fp) < foe_best:
				foe_best = centroid.distance_to(fp)
				foe_pos = fp
	var base_away := centroid - foe_pos
	if base_away.length() < 0.001:
		base_away = Vector2.RIGHT
	base_away = base_away.normalized()
	var half := Vector2(state.get("board_size", Vector2(43, 43))) * 0.5
	for ang: float in [0.0, 45.0, -45.0, 90.0, -90.0, 135.0, -135.0, 180.0]:
		var dir := base_away.rotated(deg_to_rad(ang))
		for factor: float in [0.95, 0.6, 0.35]:
			var reset_cmd := {"kind": MatchCommandService.FINISH_MOVEMENT, "cancel": true, "revision": int(state.get("revision", 0))}
			var reset_out: Dictionary = MatchCommandService.execute(state, ai_player, reset_cmd, roller)
			if not str(reset_out.get("error", "")).is_empty():
				continue
			var placed_all := true
			for mid in models:
				var pos := Vector2(state.units[mid].position)
				var dest := pos + dir * Combat.movement_remaining(state, mid) * factor
				dest = Vector2(clampf(dest.x, -half.x + 1.0, half.x - 1.0), clampf(dest.y, -half.y + 1.0, half.y - 1.0))
				if dest.distance_to(pos) < 0.05:
					placed_all = false
					break
				var place_cmd := {"kind": MatchCommandService.PLACE_MODEL, "model": mid, "destination": dest, "revision": int(state.get("revision", 0))}
				var place_out: Dictionary = MatchCommandService.execute(state, ai_player, place_cmd, roller)
				if not str(place_out.get("error", "")).is_empty():
					last_error = str(place_out.get("error", ""))
					placed_all = false
					break
			if not placed_all:
				continue
			var fin_cmd := {"kind": MatchCommandService.FINISH_MOVEMENT, "cancel": false, "revision": int(state.get("revision", 0))}
			var fin_out: Dictionary = MatchCommandService.execute(state, ai_player, fin_cmd, roller)
			if str(fin_out.get("error", "")).is_empty():
				last_command = fin_cmd.duplicate(true)
				last_tag = "movement-loop-breaker"
				return {"acted": true, "error": "", "command": fin_cmd, "tag": last_tag, "message": str(fin_out.get("message", ""))}
			last_error = str(fin_out.get("error", ""))
	return {}


func _movement_actions(state: Dictionary, ai_player: int, rev: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var pm: Dictionary = state.get("pending_move", {})
	if not pm.is_empty():
		var sq := int(pm.get("squad", -1))
		var goal := _movement_goal_for_squad(state, ai_player, sq)
		var any_place_offered := false
		for mid: int in _living_squad_models(state, sq):
			if _movement_window_exhausted(state, sq, mid):
				continue
			var pos := Vector2(state.units[mid].position)
			var delta := goal - pos
			if delta.length() > 0.5:
				var step_len := minf(delta.length() - 0.1, Combat.movement_remaining(state, mid) * 0.65)
				if step_len > 0.25:
					var dest := pos + delta.normalized() * step_len
					var dests: Array[Vector2] = [dest]
					# Desperate escapes must END unengaged: placing toward
					# the goal keeps the unit in combat and every finish
					# then fails ("move must end unengaged") while cancel
					# retains the pending move — an infinite loop. Escape
					# placements run away from the nearest enemy; offer
					# fanned angles at full and short distances so a legal
					# unengaged endpoint exists even when the direct line
					# is blocked by terrain or the board edge.
					if str(pm.get("move_type", "")) == "desperate_escape":
						var foe_pos := pos
						var foe_best := INF
						var foe_owner := 1 if ai_player == 2 else 2
						for foe_sq: int in _living_owner_squads(state, foe_owner):
							for foe_mid: int in _living_squad_models(state, foe_sq):
								var fp := Vector2(state.units[foe_mid].position)
								if pos.distance_to(fp) < foe_best:
									foe_best = pos.distance_to(fp)
									foe_pos = fp
						var away := pos - foe_pos
						dests = []
						if away.length() > 0.001:
							var half := Vector2(state.get("board_size", Vector2(43, 43))) * 0.5
							var remaining := Combat.movement_remaining(state, mid)
							for ang: float in [0.0, 45.0, -45.0, 90.0, -90.0]:
								for dist_factor: float in [0.95, 0.45]:
									var cand := pos + away.normalized().rotated(deg_to_rad(ang)) * remaining * dist_factor
									cand = Vector2(clampf(cand.x, -half.x + 1.0, half.x - 1.0), clampf(cand.y, -half.y + 1.0, half.y - 1.0))
									if cand.distance_to(pos) > 0.25 and not dests.has(cand):
										dests.append(cand)
						if dests.is_empty():
							dests = [dest]
					for cand_dest: Vector2 in dests:
						out.append({"command": {"kind": MatchCommandService.PLACE_MODEL, "model": mid, "destination": cand_dest, "revision": rev}, "weight": 2 if dests.size() > 1 else 1, "tag": "place-model"})
						any_place_offered = true
					# Reserves/Deep-Strike ingress must set up within 6" of a
					# battlefield edge; offer an edge-snapped variant too.
					var edge := _edge_point(state, dest)
					if edge.distance_to(dest) > 0.01 and str(pm.get("move_type", "")) != "desperate_escape":
						out.append({"command": {"kind": MatchCommandService.PLACE_MODEL, "model": mid, "destination": edge, "revision": rev}, "weight": 2, "tag": "place-model-ingress"})
		out.append({"command": {"kind": MatchCommandService.FINISH_MOVEMENT, "cancel": false, "revision": rev}, "weight": 3, "tag": "finish-movement"})
		if not any_place_offered:
			# Window exhausted: offer only the clean finish. step() falls
			# back to cancel:true only if finish-movement errors.
			return out
		out.append({"command": {"kind": MatchCommandService.FINISH_MOVEMENT, "cancel": true, "revision": rev}, "weight": 1, "tag": "cancel-movement"})
		return out
	for sq2: int in _living_owner_squads(state, ai_player):
		if bool(state.squads[sq2].get("moved", false)):
			continue
		var models := _living_squad_models(state, sq2)
		if models.is_empty():
			continue
		var best_rem := 0.0
		for mid_chk: int in models:
			best_rem = maxf(best_rem, Combat.movement_remaining(state, mid_chk))
		for move_type: String in MOVE_TYPES:
			if move_type != "stationary" and best_rem <= 0.0:
				continue
			var weight := 1
			if move_type == "desperate_escape":
				weight = 3
			elif move_type == "advance":
				weight = 2
			out.append({"command": {"kind": MatchCommandService.BEGIN_MOVEMENT, "model": models[0], "move_type": move_type, "revision": rev}, "weight": weight, "tag": "begin-movement:%s" % move_type})
	out.append_array(_action_starts(state, ai_player, rev))
	return out


func _action_starts(state: Dictionary, ai_player: int, rev: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if not bool(Combat.can_start_action(state, ai_player)):
		return out
	var objectives: Array = state.get("mission", {}).get("objectives", [])
	for sq: int in _living_owner_squads(state, ai_player):
		var models := _living_squad_models(state, sq)
		if models.is_empty():
			continue
		for idx: int in range(objectives.size()):
			out.append({"command": {"kind": MatchCommandService.START_ACTION, "model": models[0], "objective": idx, "revision": rev}, "weight": 2, "tag": "start-action"})
			break
	return out


func _pair_actions(state: Dictionary, ai_player: int, rev: int, kind: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var enemy := 2 if ai_player == 1 else 1
	var enemies := _living_owner_squads(state, enemy)
	for sq: int in _living_owner_squads(state, ai_player):
		if kind == MatchCommandService.SHOOT and bool(state.squads[sq].get("shot", false)):
			continue
		var attackers := _living_squad_models(state, sq)
		if attackers.is_empty():
			continue
		for tgt: int in enemies:
			if kind == MatchCommandService.FIGHT and not _squads_engaged(state, sq, tgt):
				continue
			if kind == MatchCommandService.SHOOT and not _squad_in_weapon_range(state, sq, tgt):
				continue
			var targets := _living_squad_models(state, tgt)
			if targets.is_empty():
				continue
			# MatchCommandService/Combat address single-target attacks by
			# model id for both attacker and target.
			out.append({"command": {"kind": kind, "attacker": attackers[0], "target": targets[0], "use_lethal": false, "revision": rev} if kind == MatchCommandService.SHOOT else {"kind": kind, "attacker": attackers[0], "target": targets[0], "revision": rev}, "weight": 1, "tag": kind})
	return out


func _min_edge_distance(state: Dictionary, a: int, b: int) -> float:
	var best := INF
	for ma: int in _living_squad_models(state, a):
		var ua: Dictionary = state.units[ma]
		for mb: int in _living_squad_models(state, b):
			var ub: Dictionary = state.units[mb]
			var d := Vector2(ua.position).distance_to(Vector2(ub.position)) - float(ua.get("radius", 0.5)) - float(ub.get("radius", 0.5))
			if d < best:
				best = d
	return best


func _squads_engaged(state: Dictionary, a: int, b: int) -> bool:
	return _min_edge_distance(state, a, b) <= 1.05


func _squad_in_weapon_range(state: Dictionary, sq: int, tgt: int) -> bool:
	var weapon: Variant = state.squads[sq].get("weapon", null)
	if not weapon is Dictionary:
		return true
	var range_var: Variant = weapon.get("range_inches", null)
	if not (range_var is float or range_var is int):
		return true
	return _min_edge_distance(state, sq, tgt) <= float(range_var)


func _charge_actions(state: Dictionary, ai_player: int, rev: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var pc: Dictionary = state.get("pending_contact", {})
	if not pc.is_empty():
		out.append({"command": {"kind": MatchCommandService.FINISH_CONTACT, "cancel": false, "revision": rev}, "weight": 2, "tag": "finish-contact"})
		out.append({"command": {"kind": MatchCommandService.FINISH_CONTACT, "cancel": true, "revision": rev}, "weight": 1, "tag": "cancel-contact"})
		return out
	var pch: Dictionary = state.get("pending_charge", {})
	if not pch.is_empty():
		for tgt_var: Variant in pch.get("targets", []):
			out.append({"command": {"kind": MatchCommandService.CHARGE_TARGET, "target": int(tgt_var), "revision": rev}, "weight": 2, "tag": "charge-target"})
		out.append({"command": {"kind": MatchCommandService.CHARGE_ROLL, "decline": true, "revision": rev}, "weight": 1, "tag": "charge-decline"})
		return out
	var enemy := 2 if ai_player == 1 else 1
	var enemies := _living_owner_squads(state, enemy)
	for sq: int in _living_owner_squads(state, ai_player):
		var models := _living_squad_models(state, sq)
		if models.is_empty():
			continue
		out.append({"command": {"kind": MatchCommandService.CHARGE_ROLL, "model": models[0], "decline": false, "revision": rev}, "weight": 1, "tag": "charge-roll"})
		out.append({"command": {"kind": MatchCommandService.CHARGE_ROLL, "decline": true, "revision": rev}, "weight": 1, "tag": "charge-decline"})
		if enemies.is_empty():
			break
	return out


func _fight_actions(state: Dictionary, ai_player: int, rev: int) -> Array[Dictionary]:
	var pc: Dictionary = state.get("pending_contact", {})
	if not pc.is_empty():
		return [
			{"command": {"kind": MatchCommandService.FINISH_CONTACT, "cancel": false, "revision": rev}, "weight": 2, "tag": "finish-contact"},
			{"command": {"kind": MatchCommandService.FINISH_CONTACT, "cancel": true, "revision": rev}, "weight": 1, "tag": "cancel-contact"},
		]
	var fight_step := str(state.get("fight_step", "attacks"))
	if fight_step not in ["attacks", "consolidation_reaction"]:
		return []
	var out: Array[Dictionary] = []
	var enemy := 2 if ai_player == 1 else 1
	var enemies := _living_owner_squads(state, enemy)
	var eligible: Array[int] = Combat.FightQueue.choices(state, ai_player)
	for sq: int in eligible:
		var attackers := _living_squad_models(state, sq)
		if attackers.is_empty():
			continue
		if Combat.FightQueue.engaged(state, sq):
			for tgt: int in enemies:
				var targets := _living_squad_models(state, tgt)
				if targets.is_empty():
					continue
				var best_atk := attackers[0]
				var best_tgt := targets[0]
				var best_edge := INF
				var target_pairs := 0
				for atk: int in attackers:
					for tmodel: int in targets:
						var edge := Combat.BaseGeometry.edge_distance(state.units[atk], state.units[tmodel])
						if Combat.Contact.within_engagement(state.units[atk], state.units[tmodel]):
							if target_pairs < 4:
								out.append({"command": {"kind": MatchCommandService.FIGHT, "attacker": atk, "target": tmodel, "revision": rev}, "weight": 3, "tag": MatchCommandService.FIGHT})
								target_pairs += 1
						if edge < best_edge:
							best_edge = edge
							best_atk = atk
							best_tgt = tmodel
				if target_pairs == 0 and best_edge <= 6.0:
					out.append({"command": {"kind": MatchCommandService.FIGHT, "attacker": best_atk, "target": best_tgt, "revision": rev}, "weight": 1, "tag": MatchCommandService.FIGHT})
		elif eligible.size() > 1:
			out.append({"command": {"kind": MatchCommandService.ADVANCE_PHASE, "model": attackers[0], "revision": rev}, "weight": 2, "tag": "advance-empty-fight"})
	return out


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


func _dedupe(rows: Array[Dictionary]) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var seen: Dictionary = {}
	for row: Dictionary in rows:
		var key := var_to_str(row.get("command", {}))
		if seen.has(key):
			continue
		seen[key] = true
		out.append(row)
	return out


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


## Per-model surge candidates: the engine's closest-reachable point, then
## per-model bearing points toward the nearest enemy model, then uniform
## squad-direction translations (longest first within each family).
func _surge_candidates(state: Dictionary, win: Dictionary, model: int, target_sq: int, squad_dir: Vector2) -> Array[Vector2]:
	var pts: Array[Vector2] = []
	var origin := Vector2((win["origins"] as Dictionary)[model])
	var mover: Dictionary = state.units[model]
	var dist_max := float(win.get("distance", 3.0))
	var routes = Pathfinder.new(state, model, dist_max, "surge")
	var best_point := Vector2.INF
	var best_remaining := INF
	for enemy_id: int in Combat.Contact.alive(state, target_sq):
		var enemy: Dictionary = state.units[enemy_id]
		var exclusions: Array = []
		for other_id: int in state.units:
			var other: Dictionary = state.units[other_id]
			if int(other.get("owner", -1)) == int(mover.get("owner", -2)): continue
			if int(other.get("squad", -1)) == target_sq: continue
			if int(other.get("wounds", 0)) <= 0 or not other.get("on_battlefield", true): continue
			if absf(float(mover.get("elevation", 0.0)) - float(other.get("elevation", 0.0))) > 5.001: continue
			exclusions.append({"center": Vector2(other.get("position", Vector2.ZERO)), "radius": float(mover.get("radius", 0.0)) + float(other.get("radius", 0.0)) + 2.001})
		var radius: float = Combat.BaseGeometry.bounding_radius(mover) + Combat.BaseGeometry.bounding_radius(enemy) + 2.01
		var closest: Dictionary = routes.closest_reachable_to_region(Rect2(Vector2(enemy.get("position", Vector2.ZERO)), Vector2.ZERO), radius, Callable(), exclusions, float(enemy.get("elevation", 0.0)))
		if is_inf(float(closest.get("distance", INF))): continue
		var projected: Dictionary = (mover as Dictionary).duplicate(false)
		projected["position"] = Vector2(closest.get("point", Vector2.ZERO))
		projected["elevation"] = float(closest.get("elevation", enemy.get("elevation", 0.0)))
		var remaining: float = Combat.Contact.distance_to_target_at_height(state, projected, target_sq)
		if remaining < best_remaining:
			best_remaining = remaining
			best_point = Vector2(closest.get("point", Vector2.ZERO))
	if best_point != Vector2.INF:
		pts.append(best_point)
	var nearest_pos := Vector2.INF
	var nearest_edge := INF
	for enemy_id2: int in Combat.Contact.alive(state, target_sq):
		var edge_d: float = Combat.Contact.edge(mover, state.units[enemy_id2])
		if edge_d < nearest_edge:
			nearest_edge = edge_d
			nearest_pos = Vector2(state.units[enemy_id2].get("position", Vector2.ZERO))
	if nearest_pos != Vector2.INF:
		var bearing := nearest_pos - origin
		if bearing.length() > 0.01:
			for scale: float in [1.0, 0.9, 0.75, 0.6, 0.45, 0.3]:
				pts.append(origin + bearing.normalized() * dist_max * scale)
	if squad_dir.length() > 0.01:
		for scale2: float in [1.0, 0.9, 0.75, 0.6, 0.45, 0.3]:
			pts.append(origin + squad_dir * dist_max * scale2)
	var deduped: Array[Vector2] = []
	for pt: Vector2 in pts:
		var dup := false
		for kept: Vector2 in deduped:
			if kept.distance_to(pt) < 0.01:
				dup = true
				break
		if not dup:
			deduped.append(pt)
	return deduped


func _joint_dfs_place_env(sim: Dictionary, ai_player: int, action: String, model: int, raw_choices: Array, confirm: bool) -> Dictionary:
	var dec := PendingDecisions.current(sim, ["unit-actions"])
	if dec.is_empty() or int(dec.get("priority_player_id", -1)) != ai_player:
		return {}
	for opt_var: Variant in dec.get("legal_options", []):
		var opt: Dictionary = opt_var
		if confirm:
			if not str(opt.get("action", "")).ends_with("-confirm"):
				continue
		elif str(opt.get("action", "")) != action or int(opt.get("model", -2)) != model:
			continue
		return {"_decision_type": MatchCommandService.UNIT_CHOICE_ENVELOPE, "decision_id": str(dec.get("decision_id", "")), "option_id": str(opt.get("id", "")), "choice": _match_unit_choice_in(raw_choices, opt)}
	return {}


func _joint_dfs(sim: Dictionary, models: Array[int], idx: int, points: Dictionary, candidates_by_model: Dictionary, ai_player: int, place_action: String, raw_choices: Array, budget: Array[int]) -> Dictionary:
	if budget[0] <= 0:
		return {}
	var sim_roller := func() -> int: return 3
	if idx >= models.size():
		var confirm_env := _joint_dfs_place_env(sim, ai_player, place_action, -1, raw_choices, true)
		if confirm_env.is_empty():
			return {}
		var confirm_sim: Dictionary = sim.duplicate(true)
		budget[0] -= 1
		var confirm_out: Dictionary = MatchCommandService.execute(confirm_sim, ai_player, {"kind": MatchCommandService.SELECT_UNIT_CHOICE, "choice": confirm_env, "point": Vector2.ZERO, "revision": int(confirm_sim.get("revision", 0))}, sim_roller)
		return points.duplicate() if str(confirm_out.get("error", "")).is_empty() else {}
	var m: int = models[idx]
	for pt_var: Variant in candidates_by_model.get(m, []):
		if budget[0] <= 0:
			return {}
		var pt: Vector2 = pt_var
		var env := _joint_dfs_place_env(sim, ai_player, place_action, m, raw_choices, false)
		if env.is_empty():
			return {}
		var branch: Dictionary = sim.duplicate(true)
		budget[0] -= 1
		var out: Dictionary = MatchCommandService.execute(branch, ai_player, {"kind": MatchCommandService.SELECT_UNIT_CHOICE, "choice": env, "point": pt, "revision": int(branch.get("revision", 0))}, sim_roller)
		if not str(out.get("error", "")).is_empty():
			continue
		var next_points: Dictionary = points.duplicate()
		next_points[m] = pt
		var res := _joint_dfs(branch, models, idx + 1, next_points, candidates_by_model, ai_player, place_action, raw_choices, budget)
		if not res.is_empty():
			return res
	return {}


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
		# Joint backtracking search first (handles overlapping closest points
		# by trying each model's candidates in formation order); the uniform
		# scale sweep below remains as a fallback.
		var candidates_by_model: Dictionary = {}
		for cm: int in models:
			candidates_by_model[cm] = _surge_candidates(state, win, cm, target_sq, dir)
		var dfs_result := _joint_dfs(state, models, 0, {}, candidates_by_model, ai_player, str(inner.get("action", "")), raw_choices, [400])
		if not dfs_result.is_empty():
			result = dfs_result
		for scale: float in [1.0, 0.9, 0.75, 0.6, 0.45, 0.3]:
			if not result.is_empty():
				break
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
## the acting model / target squad). ZERO for non-placement actions or
## when no candidate validates. Fixed-ZERO placement points stall matches
## (disembark/preview placements must sit near their anchor, not origin).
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


## First point satisfying the engine's own ingress validation (edge band for
## Strategic Reserves, enemy clearance, overlap, terrain), or ZERO.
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


func _edge_point(state: Dictionary, p: Vector2) -> Vector2:
	var half := Vector2(state.get("board_size", Vector2(43, 43))) * 0.5
	var clamped := Vector2(clampf(p.x, -half.x + 1.0, half.x - 1.0), clampf(p.y, -half.y + 1.0, half.y - 1.0))
	if absf(clamped.x) >= absf(clamped.y):
		clamped.x = signf(clamped.x if clamped.x != 0.0 else 1.0) * maxf(absf(clamped.x), half.x - 5.0)
	else:
		clamped.y = signf(clamped.y if clamped.y != 0.0 else 1.0) * maxf(absf(clamped.y), half.y - 5.0)
	return clamped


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
