extends RefCounted
## Opt-in per-seat auto-decline controller for 0 CP optional reaction and re-roll windows.
## Never spends CP, never modifies rules state directly, and never skips mandatory decisions.

const Combat = preload("res://scripts/edition_11/combat_scenario.gd")
const PendingDecisions = preload("res://scripts/edition_11/pending_decision_registry.gd")
const MatchCommandService = preload("res://scripts/edition_11/match_command_service.gd")
const MatchDecisionView = preload("res://scripts/ui/match_decision_view.gd")

const OFF := "off"
const PHASE := "phase"
const ROUND := "round"
const ORDER: Array[String] = [OFF, PHASE, ROUND]
const KEEP_ACTIONS: Array[String] = ["legion-keep", "damage-keep", "hit-finish", "machine-spirit-finish", "wound-finish"]
const GAMEPLAY_PHASES: Array[String] = ["command", "movement", "shooting", "charge", "fight", "end_turn"]

var modes: Dictionary = {1: OFF, 2: OFF}
var armed_phase_key: Dictionary = {1: "", 2: ""}
var armed_round: Dictionary = {1: 0, 2: 0}
var _last_dispatched_key := ""
var _last_observed_round := 0


func reset() -> void:
	modes = {1: OFF, 2: OFF}
	armed_phase_key = {1: "", 2: ""}
	armed_round = {1: 0, 2: 0}
	_last_dispatched_key = ""
	_last_observed_round = 0


func mode_for(seat: int) -> String:
	return str(modes.get(seat, OFF))


static func mode_label(mode_id: String) -> String:
	match mode_id:
		PHASE: return UiText.t("UI_YIELD_PHASE", "Phase")
		ROUND: return UiText.t("UI_YIELD_ROUND", "Round")
		_: return UiText.t("UI_YIELD_OFF", "Off")


static func state_phase_key(state: Dictionary) -> String:
	return "%d|%d|%s" % [int(state.get("round", 0)), int(state.get("active", 0)), str(state.get("phase", ""))]


func set_mode(seat: int, next_mode: String, state: Dictionary = {}) -> void:
	if seat not in [1, 2]:
		return
	var normalized := next_mode if next_mode in ORDER else OFF
	modes[seat] = normalized
	armed_phase_key[seat] = state_phase_key(state) if not state.is_empty() else ""
	armed_round[seat] = int(state.get("round", 0)) if not state.is_empty() else 0
	_last_dispatched_key = ""


func cycle_mode(seat: int, state: Dictionary = {}) -> String:
	if seat not in [1, 2]:
		return OFF
	var idx := ORDER.find(mode_for(seat))
	var next_mode := ORDER[(idx + 1) % ORDER.size()] if idx >= 0 else PHASE
	set_mode(seat, next_mode, state)
	return next_mode


func sync_state(state: Dictionary) -> void:
	if state.is_empty():
		reset()
		return
	var phase := str(state.get("phase", ""))
	if phase == "army_selection" or int(state.get("test_winner", 0)) != 0:
		reset()
		return
	var cur_round := int(state.get("round", 0))
	if cur_round < _last_observed_round:
		reset()
		return
	_last_observed_round = cur_round
	var cur_phase_key := state_phase_key(state)
	for seat: int in [1, 2]:
		var m := mode_for(seat)
		if m == PHASE and cur_phase_key != str(armed_phase_key.get(seat, "")):
			modes[seat] = OFF
			armed_phase_key[seat] = ""
			armed_round[seat] = 0
		elif m == ROUND and cur_round != int(armed_round.get(seat, 0)):
			modes[seat] = OFF
			armed_phase_key[seat] = ""
			armed_round[seat] = 0


func hud_status(host) -> Dictionary:
	var local_seat := int(host._local_player())
	var active_mode := mode_for(local_seat)
	var seat_prefix := ""
	if str(host.mode) == "local":
		var p1_mode := mode_for(1)
		var p2_mode := mode_for(2)
		if local_seat in [1, 2] and mode_for(local_seat) != OFF:
			active_mode = mode_for(local_seat)
			seat_prefix = "P%d " % local_seat
		elif p2_mode != OFF and p1_mode == OFF:
			active_mode = p2_mode
			seat_prefix = "P2 "
		elif p1_mode != OFF and p2_mode == OFF:
			active_mode = p1_mode
			seat_prefix = "P1 "
		elif p1_mode != OFF and p2_mode != OFF:
			active_mode = p1_mode
			seat_prefix = "P1+P2 "
	return {
		"seat": local_seat,
		"mode": active_mode,
		"prefix": seat_prefix,
		"active": active_mode != OFF,
	}


func sync_yield_hud(host) -> void:
	if host.combat_hud == null:
		return
	var info: Dictionary = hud_status(host)
	var p1_label: String = mode_label(mode_for(1))
	var p2_label: String = mode_label(mode_for(2))
	host.combat_hud.set_yield_status(str(info.get("mode", "off")), str(info.get("prefix", "")), p1_label, p2_label)


func cycle_yield_mode(host, seat_override: int = 0) -> void:
	var target_seat := seat_override if seat_override in [1, 2] else int(host._local_player())
	if target_seat not in [1, 2]:
		return
	var next_mode: String = cycle_mode(target_seat, host.state)
	sync_yield_hud(host)
	if next_mode == OFF:
		host._show_toast(UiText.t("UI_YIELD_TOAST_OFF", "Player %d auto-pass: Off", [target_seat]), "info", 2.0)
	else:
		host._show_toast(UiText.t("UI_YIELD_TOAST_ON", "Player %d auto-pass: %s (0 CP optional reactions)", [target_seat, mode_label(next_mode)]), "info", 2.6)
	process_reaction_autopass(host)


func process_reaction_autopass(host) -> void:
	if int(host._ui_refresh_depth) > 0:
		return
	sync_state(host.state)
	sync_yield_hud(host)
	try_autopass(host)


static func find_autopass_action(state: Dictionary, actor: int, seat_mode: String) -> Dictionary:
	if actor not in [1, 2] or seat_mode not in [PHASE, ROUND]:
		return {}
	if state.is_empty() or int(state.get("test_winner", 0)) != 0:
		return {}
	if str(state.get("phase", "")) not in GAMEPLAY_PHASES:
		return {}
	if Combat.Mission.actor(state) > 0:
		return {}
	if Combat.UnitActions.setup_actor(state) > 0 or Combat.UnitActions.battle_actor(state) > 0:
		return {}
	if Combat.Awakened.needs_setup(state) or Combat.Doctrines.needs_choice(state) or Combat.OathOfMoment.needs_choice(state) or Combat.VowedTarget.needs_choice(state):
		return {}
	var reanim: Dictionary = Combat.Reanimation.pending(state)
	if not reanim.is_empty() and not bool(reanim.get("current", {}).get("reroll_pending", false)):
		return {}
	var decision := PendingDecisions.current(state, MatchDecisionView.SOURCES)
	if decision.is_empty() or int(decision.get("priority_player_id", -1)) != actor:
		return {}
	var source := str(decision.get("source", ""))
	var timing := str(decision.get("timing", ""))
	var decision_id := str(decision.get("decision_id", ""))
	if source == "stratagems":
		var window: Dictionary = Combat.Stratagems.pending(state)
		if window.is_empty() or str(window.get("kind", "")) == "before_battle_shock":
			return {}
		for opt: Dictionary in decision.get("legal_options", []):
			if str(opt.get("action", "")) == "stratagem-reaction" and str(opt.get("value", "")) == "" and int(opt.get("details", {}).get("die", -1)) == -1:
				var choice := {"action": "stratagem-reaction", "model": -1, "target": int(opt.get("target", -1)), "value": "", "die": -1}
				return {
					"source": "stratagems",
					"decision_id": decision_id,
					"option_id": str(opt.get("id", "")),
					"choice": choice,
					"payload": {"_decision_type": MatchCommandService.STRATAGEM_DECISION_ENVELOPE, "decision_id": decision_id, "option_id": str(opt.get("id", "")), "choice": choice},
					"label": "Keep result · 0 CP",
				}
		return {}
	if source == "unit-actions":
		if timing == "command-phase:battle-shock-leadership" or timing.contains("preparation") or timing.contains("battle-start") or timing.contains("deployment"):
			return {}
		var pass_allowed := bool(decision.get("pass_allowed", false))
		var raw_choices: Array = Combat.unit_choices(state, actor)
		for opt: Dictionary in decision.get("legal_options", []):
			var action := str(opt.get("action", ""))
			if action == "core-stratagem":
				continue
			var can_decline := pass_allowed and (action == "pass" or action.ends_with("-pass") or str(opt.get("value", "")) == "pass" or action == "tactics-cancel")
			var is_keep := action in KEEP_ACTIONS
			var is_explicit_zero_cp_pass := action in ["overwatch-pass", "detachment-movement-pass"]
			if not (can_decline or is_keep or is_explicit_zero_cp_pass):
				continue
			var raw_choice: Dictionary = _matching_raw_choice(raw_choices, opt)
			if raw_choice.is_empty():
				raw_choice = {"action": action, "model": int(opt.get("model", -1)), "target": int(opt.get("target", -1)), "value": str(opt.get("value", ""))}
			var option_id := str(opt.get("id", ""))
			return {
				"source": "unit-actions",
				"decision_id": decision_id,
				"option_id": option_id,
				"choice": raw_choice,
				"payload": {"_decision_type": MatchCommandService.UNIT_CHOICE_ENVELOPE, "decision_id": decision_id, "option_id": option_id, "choice": raw_choice.duplicate(true)},
				"label": str(opt.get("label", raw_choice.get("label", "Optional reaction"))),
			}
	return {}


static func _matching_raw_choice(raw_choices: Array, projected: Dictionary) -> Dictionary:
	for candidate_val: Variant in raw_choices:
		if not candidate_val is Dictionary:
			continue
		var candidate: Dictionary = candidate_val
		if str(candidate.get("action", "")) != str(projected.get("action", "")): continue
		if int(candidate.get("model", -1)) != int(projected.get("model", -1)): continue
		if int(candidate.get("target", -1)) != int(projected.get("target", -1)): continue
		if str(candidate.get("value", "")) != str(projected.get("value", "")): continue
		return candidate
	return {}


func will_autopass_handoff(host) -> bool:
	if not _environment_eligible(host):
		return false
	var actor := int(host._match_actor())
	if str(host.mode) != "local" and actor != int(host._local_player()):
		return false
	return not find_autopass_action(host.state, actor, mode_for(actor)).is_empty()


func try_autopass(host) -> bool:
	if not _environment_eligible(host):
		return false
	sync_state(host.state)
	var actor := int(host._match_actor())
	if str(host.mode) != "local" and actor != int(host._local_player()):
		return false
	var seat_mode := mode_for(actor)
	var action := find_autopass_action(host.state, actor, seat_mode)
	if action.is_empty():
		return false
	var rev := int(host.state.get("revision", -1))
	var key := "%d:%d:%s:%s" % [rev, actor, str(action.source), str(action.decision_id)]
	if key == _last_dispatched_key:
		return false
	_last_dispatched_key = key
	if str(action.source) == "stratagems":
		if str(host.mode) == "client":
			host.request_command_reaction.rpc_id(1, action.payload, rev)
		else:
			host._apply_command_reaction(actor, action.payload, rev)
	else:
		if str(host.mode) == "client":
			host.request_unit_action.rpc_id(1, action.payload, Vector2.ZERO, rev)
		else:
			host._apply_unit_action(actor, action.payload, Vector2.ZERO, rev)
	var telemetry: Variant = host.get("playtest_telemetry")
	if telemetry != null:
		telemetry.reaction_autopass(seat_mode, str(action.get("source", "")), str(host.state.get("phase", "")))
	if host.get("audio_manager") != null:
		host.audio_manager.play_cue("ui_click")
	host._show_toast(UiText.t("UI_YIELD_TOAST_PASSED", "Player %d auto-passed (%s) · Yield: %s", [actor, str(action.label), mode_label(seat_mode)]), "info", 2.8)
	return true


static func _environment_eligible(host) -> bool:
	if host == null or not bool(host.combat_enabled):
		return false
	if host.main_menu != null and host.main_menu.visible:
		return false
	if host.replay_controller != null and host.replay_controller.active:
		return false
	if host.network_extensions != null and host.network_extensions.spectator_mode:
		return false
	if str(host.mode) == "host" and int(host.guest_id) == 0:
		return false
	if host.m11_session != null and host.m11_session.solo_ai_enabled and int(host._match_actor()) == int(host.m11_session.solo_ai_player):
		return false
	return true
