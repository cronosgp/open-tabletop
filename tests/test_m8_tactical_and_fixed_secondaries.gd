extends SceneTree

const P = preload("res://scripts/edition_11/prepared_training.gd")
const C = preload("res://scripts/edition_11/combat_scenario.gd")
const M = C.Mission
const F = preload("res://tests/all_units_fixture.gd")
const MissionDeck = preload("res://scripts/edition_11/mission_deck.gd")
const MatchCommandService = preload("res://scripts/edition_11/match_command_service.gd")
const PendingDecisions = preload("res://scripts/edition_11/pending_decision_registry.gd")
const PhaseResolution = preload("res://scripts/edition_11/phase_resolution.gd")

func _submit_choice(s: Dictionary, player: int, selected: Dictionary) -> Dictionary:
	var payload := selected
	var decision := PendingDecisions.current(s, ["mission-preparation", "unit-actions"])
	if not decision.is_empty():
		for option: Dictionary in decision.get("legal_options", []):
			if str(option.get("action", "")) == str(selected.get("action", "")) and int(option.get("model", -1)) == int(selected.get("model", -1)) and int(option.get("target", -1)) == int(selected.get("target", -1)) and str(option.get("value", "")) == str(selected.get("value", "")):
				payload = {"_decision_type": MatchCommandService.UNIT_CHOICE_ENVELOPE, "decision_id": str(decision.get("decision_id", "")), "option_id": str(option.get("id", "")), "choice": selected}
				break
	return MatchCommandService.execute(s, player, {"kind": MatchCommandService.SELECT_UNIT_CHOICE, "choice": payload, "point": Vector2.ZERO, "revision": int(s.revision)}, func() -> int: return 3)

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error("FAIL: " + message)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func _base_ca_options() -> Dictionary:
	return {
		"official_mission": true,
		"checked_rosters": false,
		"unit_abilities": true,
		"combat_doctrines": true,
		"reanimation_protocols": true,
		"awakened_dynasty": true,
		"core_stratagems": true,
		"terrain_layout": M.DEFAULT_TERRAIN_LAYOUT,
	}

func run() -> void:
	# 1. Fixed arbitrary 2-card combos & legacy hash compatibility
	var legacy_state := P.initial_state(_base_ca_options(), F.selections())
	check(not legacy_state.has("error"), "Legacy CA default options initialize cleanly")
	check(not legacy_state.match_manifest.has("secondary_mode") and not legacy_state.match_manifest.has("mission_twist") and not legacy_state.match_manifest.has("underdog_bonus"), "Legacy manifest omits M8 optional keys to preserve backward compatibility")

	var dup_opts := _base_ca_options()
	dup_opts["secondary_cards"] = ["no-prisoners", "no-prisoners"]
	var dup_state := P.initial_state(dup_opts, F.selections())
	check(dup_state.has("error"), "Duplicate custom Fixed secondary cards are rejected")

	var custom_opts := _base_ca_options()
	custom_opts["secondary_cards"] = ["no-prisoners", "behind-enemy-lines"]
	var custom_state := P.initial_state(custom_opts, F.selections())
	check(not custom_state.has("error"), "Arbitrary legal 2-card Fixed combination initializes cleanly: %s" % str(custom_state.get("error", "")))
	if not custom_state.has("error"):
		check(M.secondary_cards_for_player(custom_state, 1) == ["no-prisoners", "behind-enemy-lines"], "Player 1 receives custom Fixed secondary pair")
		check(M.secondary_pair_id(custom_state) == "custom:no-prisoners+behind-enemy-lines", "Canonical custom pair ID is recorded")

	# 2. Tactical Secondary Deck initialization, Round-1 defend-stronghold deferral & no-target redraw
	var tac_opts := _base_ca_options()
	tac_opts["secondary_mode"] = "tactical"
	tac_opts["tactical_deck_seed"] = 42
	var tac_state := P.initial_state(tac_opts, F.selections())
	check(not tac_state.has("error"), "Tactical secondary match initializes: %s" % str(tac_state.get("error", "")))
	if not tac_state.has("error"):
		var seed_copy := P.initial_state(tac_opts, F.selections())
		check(tac_state.mission.tactical_decks[1].draw_pile == seed_copy.mission.tactical_decks[1].draw_pile, "Tactical deck shuffle is deterministic for a fixed host seed")
		tac_state.mission.stage = "battle"
		tac_state.unit_abilities.setup_players = [1, 2]
		if tac_state.has("awakened_dynasty") and tac_state.awakened_dynasty is Dictionary:
			tac_state.awakened_dynasty.pending = []
		tac_state.phase = "command"
		tac_state.combat_doctrines.selected_turn[1] = 1
		tac_state.round = 1
		tac_state.turn = 1
		tac_state.active = 1
		tac_state.cp = {1: 2, 2: 2}
		# Force top of draw_pile: defend-stronghold (deferred R1), bring-it-down (no W10+ enemy), no-prisoners, secure-no-mans-land
		for uid: Variant in tac_state.units:
			if int(tac_state.units[uid].owner) == 2 and int(tac_state.units[uid].max_wounds) >= 10:
				tac_state.units[uid].max_wounds = 4
				tac_state.units[uid].wounds = 4
		tac_state.mission.tactical_decks[1].draw_pile = ["defend-stronghold", "bring-it-down", "no-prisoners", "secure-no-mans-land", "assassination"]
		tac_state.mission.tactical_decks[1].active = []
		tac_state.mission.tactical_decks[1].discard_pile = []
		var notices := M.start_command_tactical(tac_state)
		check(not notices.is_empty(), "Command-start Tactical draw produces notices")
		check(M.secondary_cards_for_player(tac_state, 1) == ["no-prisoners", "secure-no-mans-land"], "Round 1 defers defend-stronghold and redraws ineligible bring-it-down")
		check("defend-stronghold" in tac_state.mission.tactical_decks[1].draw_pile, "Deferred Round-1 defend-stronghold goes back into draw_pile")
		check("bring-it-down" in tac_state.mission.tactical_decks[1].discard_pile, "Ineligible no-target card is discarded")

		# 3. public_state redacts draw_pile order
		var guest_view := M.public_state(tac_state, 2)
		check(guest_view.mission.tactical_decks[1].draw_pile.is_empty(), "public_state redacts Tactical draw_pile order")
		check(int(guest_view.mission.tactical_decks[1].draw_pile_count) == tac_state.mission.tactical_decks[1].draw_pile.size(), "public_state preserves draw_pile_count")

		# 4. New Orders (1 CP once per battle) + A Tempting Target draw decision
		tac_state.mission.tactical_decks[1].draw_pile = ["a-tempting-target", "outflank"]
		var new_order_choices := C.unit_choices(tac_state, 1)
		var no_choice: Dictionary = {}
		for ch: Dictionary in new_order_choices:
			if str(ch.get("action", "")) == "mission-new-orders" and str(ch.get("value", "")) == "no-prisoners":
				no_choice = ch
				break
		check(not no_choice.is_empty(), "Command phase exposes optional New Orders choice for active Tactical cards")
		var res_no := MatchCommandService.execute(tac_state, 1, {"kind": MatchCommandService.SELECT_UNIT_CHOICE, "choice": no_choice, "point": Vector2.ZERO, "revision": int(tac_state.revision)}, func() -> int: return 3)
		check(str(res_no.get("error", "")).is_empty(), "New Orders executes cleanly: %s" % str(res_no.get("error", "")))
		check(int(tac_state.cp[1]) == 1, "New Orders deducts 1 CP")
		check("a-tempting-target" in M.secondary_cards_for_player(tac_state, 1), "New Orders drew A Tempting Target")
		check(not tac_state.mission.tactical_tempting_target_pending.is_empty(), "Drawing A Tempting Target opens opponent target selection")
		# Opponent P2 picks a non-home objective
		var tt_choices := C.unit_choices(tac_state, 2)
		check(not tt_choices.is_empty(), "Opponent receives Tempting Target selection choices")
		var res_tt := _submit_choice(tac_state, 2, tt_choices[0]) if not tt_choices.is_empty() else {"error": "No Tempting Target choices"}
		check(str(res_tt.get("error", "")).is_empty(), "Opponent resolves Tempting Target choice: %s" % str(res_tt.get("error", "")))
		# Second New Orders attempt fails once-per-battle check
		var second_no := {"action": "mission-new-orders", "value": "secure-no-mans-land", "model": -1, "target": -1, "label": "Retry"}
		check(not M.apply(tac_state, 1, second_no, Callable()).is_empty(), "New Orders cannot be used a second time in the same battle")

		# 5. End-of-turn Tactical score+discard, and end-of-turn voluntary discard for +1 CP
		var chosen_target := str(tac_state.mission.tempting_targets[1])
		var target_pos := Vector2.ZERO
		for obj: Dictionary in tac_state.mission.objectives:
			if str(obj.get("name", "")) == chosen_target:
				obj.controller = 1
				target_pos = (obj.bounds as Rect2).get_center() if obj.get("bounds", null) is Rect2 else obj.get("position", Vector2.ZERO)
			else:
				obj.controller = 0
		# Place one P1 squad coherently on the target objective (and move enemies coherently away)
		var p1_sq := -1
		var p1_i := 0
		var p2_by_sq: Dictionary = {}
		for uid: int in tac_state.units:
			var u: Dictionary = tac_state.units[uid]
			if int(u.owner) == 1 and int(u.wounds) > 0:
				if p1_sq < 0:
					p1_sq = int(u.squad)
				if int(u.squad) == p1_sq:
					u.position = target_pos + Vector2(float(p1_i % 5) * 0.9, float(p1_i / 5) * 0.9)
					u.on_battlefield = true
					p1_i += 1
			elif int(u.owner) == 2:
				var sq2 := int(u.squad)
				var p2_i := int(p2_by_sq.get(sq2, 0))
				p2_by_sq[sq2] = p2_i + 1
				u.position = Vector2(28.0 - float(p2_i % 5) * 0.9, 20.0 - float(p2_i / 5) * 0.9)
				u.on_battlefield = true
		tac_state.phase = "end_turn"
		var hook := {"event": func(_s: Dictionary, _m: String): pass, "begin_fights": func(_s: Dictionary): pass}
		var err_end := PhaseResolution.advance_after_admission(tac_state, func() -> int: return 3, hook)
		check(err_end.is_empty(), "End-turn PhaseResolution handles Tactical scoring & discard window: %s" % err_end)
		check(int(tac_state.mission.secondary[1]) == 5, "Tactical A Tempting Target awarded 5 VP")
		check("a-tempting-target" not in M.secondary_cards_for_player(tac_state, 1), "Scored Tactical card was automatically discarded")
		check(tac_state.phase == "end_turn" and not tac_state.mission.tactical_discard_pending.is_empty(), "End-turn pauses for optional discard of remaining active Tactical card for +1 CP")
		var disc_choice: Dictionary = {}
		for ch: Dictionary in C.unit_choices(tac_state, 1):
			if str(ch.get("action", "")) == "mission-tactical-discard":
				disc_choice = ch
				break
		check(not disc_choice.is_empty(), "End-turn discard option is offered")
		var cp_before := int(tac_state.cp[1])
		var res_disc := _submit_choice(tac_state, 1, disc_choice)
		check(str(res_disc.get("error", "")).is_empty(), "Tactical end-turn discard executes cleanly: %s" % str(res_disc.get("error", "")))
		check(int(tac_state.cp[1]) == cp_before + 1, "Voluntary Tactical discard grants +1 CP")
		check(M.secondary_cards_for_player(tac_state, 1).is_empty(), "Discarded Tactical card removed from active hand")
		# Advancing end_turn again now completes turn without re-opening discard
		var err_end2 := PhaseResolution.advance_after_admission(tac_state, func() -> int: return 3, hook)
		check(err_end2.is_empty() and tac_state.active == 2, "End-turn advances to Player 2 after Tactical discard resolution")

	print("M8 Tactical & Fixed secondaries checks: %d failures" % failures)
	quit(0 if failures == 0 else 1)
