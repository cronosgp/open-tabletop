extends SceneTree
# Prepared-training setup materializes the local legacy starter at res://data/imported/starter-11e-v1.
var game

func _initialize() -> void: call_deferred("run")

func wait_until(predicate: Callable, label: String, attempts: int = 300) -> bool:
	for attempt in range(attempts):
		if predicate.call(): return true
		await create_timer(0.1).timeout
	print("DIAGPREP timeout %s phase=%s rev=%d status=%s pending_prio=%s setup_actor=%s committed=%s" % [label, str(game.state.get("phase", "")), int(game.state.get("revision", -1)), game.status.text, str(game.Combat.UnitActions.pending_decision(game.state).get("priority_player_id", -1)), str(game.Combat.UnitActions.setup_actor(game.state)), str(game.state.get("deployment", {}).get("committed", []))])
	return false

func submit_pending_choice(owner: int, is_host: bool) -> bool:
	var pending_decision: Dictionary = game.Combat.UnitActions.pending_decision(game.state)
	if pending_decision.is_empty() or int(pending_decision.get("priority_player_id", -1)) != owner: return false
	game._refresh()
	if not game.unit_decline_choice.is_empty():
		game.MainCommandActions.request_decline_unit_choice(game)
		return true
	var chosen_option: Dictionary = {}
	for pass_option: Dictionary in pending_decision.get("legal_options", []):
		if str(pass_option.get("action", "")) == "pass":
			chosen_option = pass_option
			break
	if chosen_option.is_empty() and not (pending_decision.get("legal_options", []) as Array).is_empty():
		chosen_option = (pending_decision.get("legal_options", []) as Array)[0]
	if chosen_option.is_empty(): return false
	var raw_choice: Dictionary = {}
	for candidate_choice: Dictionary in game.Combat.UnitActions.choices(game.state, owner):
		if str(candidate_choice.get("action", "")) == str(chosen_option.get("action", "")) and int(candidate_choice.get("model", -1)) == int(chosen_option.get("model", -1)) and int(candidate_choice.get("target", -1)) == int(chosen_option.get("target", -1)) and str(candidate_choice.get("value", "")) == str(chosen_option.get("value", "")):
			raw_choice = candidate_choice.duplicate(true)
			break
	if raw_choice.is_empty(): raw_choice = chosen_option.duplicate(true)
	if is_host:
		game.Combat.unit_action(game.state, owner, raw_choice, Vector2.ZERO, game.state.revision, game._d6)
		game._broadcast()
	else:
		game.request_unit_action.rpc_id(1, {"_decision_type": "unit-choice-v1", "decision_id": str(pending_decision.get("decision_id", "")), "option_id": str(chosen_option.get("id", "")), "choice": raw_choice}, Vector2.ZERO, game.state.revision)
	return true

func drain_setup(owner: int, is_host: bool) -> bool:
	for attempt in range(600):
		if game.Combat.UnitActions.setup_actor(game.state) <= 0: return true
		if not submit_pending_choice(owner, is_host):
			await create_timer(0.1).timeout
		else:
			await create_timer(0.05).timeout
	print("DIAGPREP drain_setup owner=%d phase=%s pending=%s" % [owner, str(game.state.get("phase", "")), str(game.Combat.UnitActions.pending_decision(game.state))])
	return false

func drive_committed(owner: int, is_host: bool) -> bool:
	for attempt in range(900):
		if str(game.state.get("phase", "")) != "deployment": return true
		if (game.state.get("deployment", {}).get("committed", []) as Array).has(owner): return true
		if submit_pending_choice(owner, is_host):
			await create_timer(0.05).timeout
			continue
		if game.Combat.actor(game.state) == owner:
			var rev_before := int(game.state.revision)
			game._request_deployment_preset()
			for preset_wait in range(40):
				await create_timer(0.05).timeout
				if int(game.state.revision) > rev_before: break
			if (game.state.get("deployment", {}).get("committed", []) as Array).has(owner): return true
			game._request_end()
		await create_timer(0.05).timeout
	return false

func drive_deployment_complete(owner: int, is_host: bool) -> bool:
	# After both players commit placements, each player confirms the
	# completed deployment sheet (preset + end) to leave deployment.
	for attempt in range(900):
		if str(game.state.get("phase", "")) != "deployment": return true
		if submit_pending_choice(owner, is_host):
			await create_timer(0.05).timeout
			continue
		if game.Combat.actor(game.state) == owner:
			var rev_before := int(game.state.revision)
			game._request_deployment_preset()
			for preset_wait in range(40):
				await create_timer(0.05).timeout
				if int(game.state.revision) > rev_before: break
			rev_before = int(game.state.revision)
			game._request_end()
			for end_wait in range(40):
				await create_timer(0.05).timeout
				if int(game.state.revision) > rev_before: break
		await create_timer(0.05).timeout
	return false

func drive_to_command(owner: int, is_host: bool) -> bool:
	for attempt in range(600):
		if str(game.state.get("phase", "")) == "command":
			# Command-start choices (e.g. doctrine selection) must resolve
			# before the turn CP grant lands.
			if game.Combat.Doctrines.needs_choice(game.state):
				if int(game.state.get("active", -1)) == owner:
					game._submit_combat_doctrine("none")
				await create_timer(0.1).timeout
				continue
			var pending_at_command: Dictionary = game.Combat.UnitActions.pending_decision(game.state)
			if pending_at_command.is_empty(): return true
			if int(pending_at_command.get("priority_player_id", -1)) == owner and submit_pending_choice(owner, is_host):
				await create_timer(0.05).timeout
				continue
			await create_timer(0.1).timeout
			continue
		if submit_pending_choice(owner, is_host):
			await create_timer(0.05).timeout
			continue
		if game.Combat.actor(game.state) == owner:
			game._request_end()
		await create_timer(0.1).timeout
	return false

func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game._start_prepared_match()
	if "--host-test" in OS.get_cmdline_user_args():
		game._host()
		var guest_seen: bool = await wait_until(func(): return game.guest_id != 0, "guest authenticated", 100)
		var passed: bool = guest_seen and game.state.revision == 0
		passed = await drain_setup(1, true) and passed
		passed = await drive_committed(1, true) and passed
		passed = await wait_until(func(): return (game.state.get("deployment", {}).get("committed", []) as Array).size() == 2, "both committed", 600) and passed
		passed = passed and game.state.deployment.committed == [1, 2] and game.state.units[200].position == Vector2(15, -6.6)
		passed = await drive_deployment_complete(1, true) and passed
		passed = await wait_until(func(): return str(game.state.get("phase", "")) == "start_turn", "start_turn", 300) and passed
		passed = passed and game.state.phase == "start_turn" and game.state.deployment.complete and game.state.cp == {1: 0, 2: 0}
		passed = await drive_to_command(1, true) and passed
		passed = passed and game.state.phase == "command" and game.state.cp == {1: 1, 2: 1}
		if not passed:
			print("DIAGPREP host failed phase=%s rev=%d committed=%s cp=%s status=%s needs_doctrine=%s doctrine_pending=%s cp_pending=%s test_winner=%s doctrines_enabled=%s active=%s turn=%s" % [str(game.state.get("phase", "")), game.state.revision, str(game.state.get("deployment", {}).get("committed", [])), str(game.state.get("cp", {})), game.status.text, str(game.Combat.Doctrines.needs_choice(game.state)), str(game.Combat.Doctrines.pending_decision(game.state)), str(game.state.get("combat_doctrines", {}).get("cp_pending_turn", "?")), str(game.state.get("test_winner", "?")), str(game.Combat.Doctrines.enabled(game.state)), str(game.state.get("active", "?")), str(game.state.get("turn", "?"))])
		print("PREPARED MATCH HOST: ", "PASS" if passed else "FAIL")
		await create_timer(1).timeout
		quit(0 if passed else 1)
		return
	game._join()
	var synced: bool = await wait_until(func(): return game.status.text == "State synchronized with host.", "initial sync", 300)
	var passed: bool = synced and game.mode == "client" and game.state.phase == "deployment" and game.deployment_confirm_button.disabled
	var stages := {"initial": passed}
	# Drain preparations first: the host is concurrently draining P1, so
	# illegal-action probes must run in the stable P2-actor window.
	var setup_done: bool = await drain_setup(2, false)
	stages.setup = setup_done
	passed = setup_done and passed
	var actor_seen: bool = await wait_until(func(): return game.Combat.actor(game.state) == 2, "P2 deployment actor", 600)
	stages.actor = actor_seen
	passed = actor_seen and passed
	var rev_before := int(game.state.revision)
	game.request_move.rpc_id(1, 100, Vector2(-18, 0), rev_before)
	game.request_end.rpc_id(1, rev_before, 100)
	await create_timer(0.5).timeout
	stages.illegal_probes = game.state.revision == rev_before
	passed = stages.illegal_probes and passed
	rev_before = int(game.state.revision)
	game.request_move.rpc_id(1, 200, Vector2(100, 100), rev_before) # Out-of-board placement is rejected.
	await create_timer(0.5).timeout
	stages.wrong_placement = game.state.revision == rev_before
	passed = stages.wrong_placement and passed
	rev_before = int(game.state.revision)
	game.request_move.rpc_id(1, 200, Vector2(15, -6.6), rev_before)
	var placed_seen: bool = await wait_until(func(): return int(game.state.revision) > rev_before, "placement accepted", 300)
	stages.placement = placed_seen and game.state.deployment.placed.has(200) and game.state.units[200].position == Vector2(15, -6.6)
	passed = stages.placement and passed
	game._offline("Reconnect during deployment")
	await create_timer(0.7).timeout
	var restored_synced := false
	for join_attempt in range(12):
		game._join()
		for wait_attempt in range(40):
			await create_timer(0.1).timeout
			if game.mode == "client" and game.state.deployment.placed.has(200):
				restored_synced = true
				break
		if restored_synced: break
		game._offline("Retry restored join")
	stages.restored = restored_synced and game.state.deployment.placed.has(200) and game.state.units[200].position == Vector2(15, -6.6) and game.state.pack_hash == game._initial_state().pack_hash
	passed = stages.restored and passed
	stages.committed = await drive_committed(2, false)
	passed = stages.committed and passed
	stages.complete = await drive_deployment_complete(2, false)
	passed = stages.complete and passed
	stages.command = await drive_to_command(2, false)
	passed = stages.command and passed
	stages.panel_hidden = await wait_until(func(): return not game.action_groups.deployment.container.visible, "deployment panel hidden", 100)
	passed = stages.panel_hidden and passed
	stages.final = game.state.phase == "command" and not game.action_groups.deployment.container.visible and game.state.cp == {1: 1, 2: 1}
	passed = stages.final and passed
	if not passed:
		print("DIAGPREP client failed stages=%s phase=%s rev=%d committed=%s cp=%s status=%s hash_match=%s" % [str(stages), str(game.state.get("phase", "")), game.state.revision, str(game.state.get("deployment", {}).get("committed", [])), str(game.state.get("cp", {})), game.status.text, str(game.state.pack_hash == game._initial_state().pack_hash)])
	print("PREPARED MATCH CLIENT: ", "PASS" if passed else "FAIL")
	await create_timer(0.2).timeout
	quit(0 if passed else 1)
