extends SceneTree
var game
func _initialize() -> void: call_deferred("run")
func wait_for(predicate: Callable, label: String) -> bool:
	for step in range(180):
		if predicate.call(): return true
		await create_timer(0.05).timeout
	push_error("Combined abilities network timeout: " + label + " / " + game.status.text)
	return false
func run() -> void:
	var host: bool = "--host-test" in OS.get_cmdline_user_args()
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game.auto_models.button_pressed = false
	game.objective_secured_choice.button_pressed = true
	game.implacable_eradication_choice.button_pressed = true
	# Historical profiles run on prepared (legacy) rosters; current
	# datasheets cannot combine with them.
	game.unit_abilities_choice.button_pressed = false
	game.combat_doctrines_choice.button_pressed = false
	game.reanimation_protocols_choice.button_pressed = false
	game._start_prepared_match()
	if host:
		game._host()
		if not await wait_for(func(): return game.guest_id != 0, "guest authenticated"): quit(1); return
		game.state.phase = "command"
		game.state.active = 1
		game.state.turn = 2
		for id: int in game.Combat.living(game.state, 1): game.state.units[id].position = Vector2(-9, 4)
		# Prepared defaults field no Immortals squad; convert the first P2
		# squad so the Implacable Eradication grant can attach.
		for id2: int in game.Combat.living(game.state, 2):
			if game.state.units[id2].squad != 2: continue
			game.state.units[id2].definition_id = "40kdc:11e:necrons:immortals"
		game.Combat.ImplacableEradication.enable(game.state)
		game._reset_history()
		game._broadcast()
		await create_timer(0.5).timeout
		game._apply_end(1, game.state.revision)
		if not await wait_for(func(): return game.state.phase == "movement", "guest phase command"): quit(1); return
		var implacable_enabled := false
		for squad_id: int in game.state.squads:
			if (game.state.squads[squad_id].get("enabled_abilities", []) as Array).has("implacable-eradication"):
				implacable_enabled = true
				break
		var passed: bool = game.state.mission.objectives[1].secured == 1 and game.state.mission.objectives[1].controller == 1 and game.state.match_manifest.objective_secured == game.Combat.ObjectiveSecured.ID and game.state.match_manifest.implacable_eradication == game.Combat.ImplacableEradication.ID and implacable_enabled
		if not await wait_for(func(): return game.guest_id == 0, "guest disconnect"): quit(1); return
		if not await wait_for(func(): return game.guest_id != 0, "authenticated guest rejoin"): quit(1); return
		await create_timer(0.6).timeout
		print("COMBINED UNIT ABILITIES HOST: ", "PASS" if passed else "FAIL")
		quit(0 if passed else 1)
		return
	game._join()
	if not await wait_for(func(): return str(game.state.get("phase", "")) == "command" or str(game.state.get("phase", "")) == "movement", "Command snapshot"): quit(1); return
	var identity: String = game.state.pack_hash
	if not await wait_for(func(): return game.state.phase == "movement" and game.state.mission.objectives[1].secured == 1, "secured snapshot"): quit(1); return
	var passed: bool = game.state.mission.objectives[1].controller == 1 and game.state.mission.objectives[1].secured == 1 and game.state.pack_hash == identity
	game._offline("Rejoin Combined Abilities match")
	await create_timer(0.4).timeout
	var restored_synced := false
	for join_attempt in range(12):
		game._join()
		for wait_attempt in range(40):
			await create_timer(0.1).timeout
			if game.mode == "client" and str(game.state.get("phase", "")) == "movement":
				restored_synced = true
				break
		if restored_synced: break
		game._offline("Retry restored join")
	assert(restored_synced, "restored objective sync")
	passed = passed and game.state.mission.objectives[1].secured == 1 and game.state.pack_hash == identity and game.state.units.size() == 30 and game.state.has("implacable_eradication") and game.implacable_eradication
	print("COMBINED UNIT ABILITIES CLIENT: ", "PASS" if passed else "FAIL")
	quit(0 if passed else 1)
