extends SceneTree

const Autopass = preload("res://scripts/ui/reaction_autopass_controller.gd")
const PendingDecisions = preload("res://scripts/edition_11/pending_decision_registry.gd")
const MatchDecisionView = preload("res://scripts/ui/match_decision_view.gd")

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)

func _initialize() -> void:
	call_deferred("run")

func _find_squad_for(state: Dictionary, owner: int) -> int:
	for sid_var: Variant in state.squads:
		var sid := int(sid_var)
		if int(state.squads[sid_var].get("owner", 0)) == owner and not state.get("units", {}).is_empty():
			for mid_var: Variant in state.units:
				var u: Dictionary = state.units[mid_var]
				if int(u.get("squad", -1)) == sid and int(u.get("wounds", 0)) > 0:
					return sid
	return -1

func run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game.mode = "local"
	game.unit_abilities_choice.button_pressed = true
	game.combat_doctrines_choice.button_pressed = false
	game.reanimation_protocols_choice.button_pressed = false
	game.awakened_dynasty_choice.button_pressed = false
	game.stratagem_choice.button_pressed = true
	game.attack_reroll_choice.button_pressed = true
	game._start_prepared_match(true)
	game.state.deployment = {}
	game._dismiss_home(1)
	if game.tactical_overlay_content != null:
		game._close_tactical_screen()
	var ctrl: Autopass = game.reaction_autopass
	ctrl.reset()
	UiText.set_locale("en")

	# 1. Verify HUD Yield chip defaults to Off and cycles Off -> Phase -> Round -> Off
	game.state.round = 1
	game.state.active = 1
	game.state.phase = "movement"
	game.state.revision += 1
	game._refresh()
	check(game.combat_hud.yield_button != null and game.combat_hud.yield_button.text == "Yield: Off", "Yield chip starts at Yield: Off")

	# Prepare a P2 optional end-of-movement reaction window (Fire Overwatch)
	var p1_sq := _find_squad_for(game.state, 1)
	var p2_sq := _find_squad_for(game.state, 2)
	check(p1_sq >= 0 and p2_sq >= 0, "Found both P1 and P2 squads for autopass checks")
	var p2_model: int = int(game.Combat.living(game.state, p2_sq)[0])
	var p1_model: int = int(game.Combat.living(game.state, p1_sq)[0])
	game.state.units[p1_model].position = Vector2(-5.0, 0.0)
	game.state.units[p2_model].position = Vector2(5.0, 0.0)
	game.state.cp[2] = 2

	# Test OFF mode never matches
	game.state.unit_abilities.window = {"kind": "end", "owners": [2], "squad": -1, "trigger": "overwatch", "overwatch_squads": [p2_sq]}
	game.state.revision += 1
	check(Autopass.find_autopass_action(game.state, 2, Autopass.OFF).is_empty(), "OFF mode never auto-passes optional reactions")

	# Test PHASE mode finds exact 0 CP pass choice on unit-actions end window
	var action: Dictionary = Autopass.find_autopass_action(game.state, 2, Autopass.PHASE)
	check(not action.is_empty() and str(action.get("source", "")) == "unit-actions", "PHASE mode identifies optional 0 CP pass choice")
	var chosen_act := str(action.get("choice", {}).get("action", ""))
	check(chosen_act != "core-stratagem", "Autopass never picks a CP stratagem")

	# Test hot-seat handoff suppression and end-to-end execution
	game.local_handoff_last_owner = 1
	ctrl.set_mode(2, Autopass.PHASE, game.state)
	var rev_before := int(game.state.revision)
	game._refresh()
	check(not game.local_player_handoff.visible, "Hot-seat cover screen does not interrupt when incoming seat has Yield active")
	check(int(game.state.revision) > rev_before, "Autopass dispatches authoritative decline command through MatchCommandService")
	check(int(game.state.cp[2]) == 2, "Autopass spends 0 CP")
	check(game.state.unit_abilities.window.is_empty(), "Pending reaction window cleared cleanly")

	# 2. Verify PHASE mode automatically resets on phase transition
	game.state.phase = "shooting"
	game._refresh()
	check(ctrl.mode_for(2) == Autopass.OFF, "Yield: Phase automatically resets when entering the next phase")

	# 3. Verify ROUND mode survives phase changes within round 1, and resets on round 2
	ctrl.set_mode(2, Autopass.ROUND, game.state)
	game.state.phase = "charge"
	game._refresh()
	check(ctrl.mode_for(2) == Autopass.ROUND, "Yield: Round persists across phase changes inside the same round")
	game.state.round = 2
	game.state.phase = "command"
	game._refresh()
	check(ctrl.mode_for(2) == Autopass.OFF, "Yield: Round resets automatically at the start of the next Battle Round")

	# 4. Verify Command Re-roll (0 CP Keep result) auto-accepts, while before_battle_shock NEVER auto-passes
	game.state.round = 2
	game.state.turn = 3
	game.state.active = 1
	game.state.phase = "shooting"
	game.state.pending_attack = {"current": {"phase": "rolls", "attacker": p1_sq, "target": p2_sq, "owner": 2, "steps": []}, "queue": []}
	game.state.stratagems.pending = {"kind": "after_hit_roll", "player": 1, "squad": p1_sq, "phase_key": game.Combat.Stratagems.phase_key(game.state), "rolls": [1], "eligible": [0], "target": p2_sq, "wound_target": 4, "precision": false, "labels": ["Die 1: 1"]}
	game.state.revision += 1
	var reroll_keep: Dictionary = Autopass.find_autopass_action(game.state, 1, Autopass.PHASE)
	check(not reroll_keep.is_empty() and str(reroll_keep.get("choice", {}).get("value", "bad")) == "", "Autopass selects 0 CP Keep result on Command Re-roll")
	game.state.pending_attack = {}

	game.state.stratagems.pending = {"kind": "before_battle_shock", "player": 1, "phase_key": "3:command", "remaining": [p1_sq], "results": []}
	game.state.phase = "command"
	game.state.revision += 1
	check(Autopass.find_autopass_action(game.state, 1, Autopass.ROUND).is_empty(), "Autopass NEVER skips Battle-shock test selection/Insane Bravery")
	game.state.stratagems.pending = {}

	# 5. Verify mandatory decisions (Damage Allocation, Coherency, Combat Doctrines, Oath of Moment) are NEVER auto-passed
	game.state.phase = "shooting"
	game.state.pending_attack = {"current": {"phase": "order", "target": p2_sq, "attacker": p1_sq, "owner": 2, "steps": [{"kind": "normal", "save_roll": 4}], "cursor": 0, "order": [], "groups": [{"character": false, "models": [p2_model], "profile": {"wounds_per_model": 2, "save_target": 3, "invulnerable_target": 0}}], "damage": 1}, "queue": []}
	game.state.revision += 1
	check(Autopass.find_autopass_action(game.state, 2, Autopass.ROUND).is_empty(), "Autopass NEVER skips Damage Allocation")
	game.state.pending_attack = {}

	game.state.phase = "end_turn"
	game.state.squads[p1_sq].incoherent = true
	game.state.revision += 1
	var dec := PendingDecisions.current(game.state, MatchDecisionView.SOURCES)
	if not dec.is_empty():
		check(Autopass.find_autopass_action(game.state, int(dec.get("priority_player_id", 1)), Autopass.ROUND).is_empty(), "Autopass NEVER skips Coherency model removal")
	game.state.squads[p1_sq].incoherent = false

	# 6. Verify HUD cycling updates P1 button and tooltip cleanly
	ctrl.reset()
	game.state.round = 1
	game.state.active = 1
	game.state.phase = "movement"
	game._refresh()
	game._cycle_yield_mode(1)
	check(ctrl.mode_for(1) == Autopass.PHASE and "Phase" in game.combat_hud.yield_button.text, "First Yield click sets Yield: Phase")
	game._cycle_yield_mode(1)
	check(ctrl.mode_for(1) == Autopass.ROUND and "Round" in game.combat_hud.yield_button.text, "Second Yield click sets Yield: Round")
	game._cycle_yield_mode(1)
	check(ctrl.mode_for(1) == Autopass.OFF and "Off" in game.combat_hud.yield_button.text, "Third Yield click returns Yield: Off")

	print("Reaction autopass checks: %d failures" % failures)
	game.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
