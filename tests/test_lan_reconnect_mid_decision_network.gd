extends SceneTree
## Verifies live mid-decision LAN disconnect/reconnect (without restarting host),
## stale/duplicate command rejection, host seat release, and unequal local asset-cache parity.

const LanInfo = preload("res://scripts/network/lan_connection_info.gd")
const Tactical = preload("res://scripts/edition_11/tactical_training.gd")
const Stratagems = preload("res://scripts/edition_11/stratagems.gd")
const Deployment = preload("res://scripts/edition_11/deployment.gd")
const UnitActions = preload("res://scripts/edition_11/unit_actions.gd")
const CheckpointBarrier = preload("res://tests/network_checkpoint_barrier.gd")

var game: Node
var is_host := false
var cross_machine_test := false

func requested_host_address() -> String:
	for argument in OS.get_cmdline_user_args():
		if str(argument).begins_with("--host-address="):
			var address := str(argument).trim_prefix("--host-address=").strip_edges()
			if not address.is_empty():
				return address
	return "127.0.0.1"

func requested_port() -> int:
	for argument in OS.get_cmdline_user_args():
		if str(argument).begins_with("--port="):
			var raw := str(argument).trim_prefix("--port=").strip_edges()
			if raw.is_valid_int():
				return clampi(int(raw), LanInfo.MIN_PORT, LanInfo.MAX_PORT)
	return LanInfo.DEFAULT_PORT

func _initialize() -> void:
	call_deferred("run")

func wait_for(predicate: Callable, label: String, timeout: float = 25.0) -> bool:
	var effective_timeout := maxf(timeout, 60.0) if cross_machine_test else timeout
	var deadline := Time.get_ticks_msec() + int(effective_timeout * 1000.0)
	while Time.get_ticks_msec() < deadline:
		if predicate.call():
			return true
		await create_timer(0.05).timeout
	push_error("LAN reconnect test timeout (%s): role=%s mode=%s phase=%s rev=%s guest=%s ready=%s net=%s status=%s" % [
		label, "host" if is_host else "client", str(game.mode), str(game.state.get("phase", "")),
		str(game.state.get("revision", -1)), str(game.guest_id), str(game.state.get("ready_armies", [])),
		game.network_army_status.text if game.network_army_status != null else "", game.status.text,
	])
	return false

func _unit_checks() -> void:
	var parsed := LanInfo.parse_address_input("192.168.1.42:24567", 24560)
	assert(parsed.address == "192.168.1.42" and parsed.port == 24567)
	assert(LanInfo.parse_address_input("[::1]:24568", 24560).port == 24568)
	assert(not LanInfo.validate_port(80).is_empty())
	assert(LanInfo.validate_port(24560).is_empty())
	assert(not LanInfo.validate_host_address("bad host").is_empty())
	assert(LanInfo.validate_host_address("192.168.1.42").is_empty())
	assert("no central server" in LanInfo.nat_guidance_text(24560).to_lower())

func _setup_saved_army_game() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game.auto_models.button_pressed = false
	game.saved_training_consent.button_pressed = true
	game.unit_abilities_choice.set_pressed_no_signal(true)
	for option in [
		game.defender_choice, game.equipment_choice, game.combat_doctrines_choice,
		game.awakened_dynasty_choice, game.reroll_choice, game.attack_reroll_choice,
		game.save_reroll_choice, game.damage_reroll_choice, game.hazard_reroll_choice,
		game.escape_reroll_choice, game.count_reroll_choice, game.objective_secured_choice,
		game.implacable_eradication_choice, game.hail_of_bolts_choice,
		game.oath_of_moment_choice, game.official_mission_choice, game.checked_rosters_choice,
	]:
		option.set_pressed_no_signal(false)
	game.stratagem_choice.set_pressed_no_signal(true)
	game.reroll_choice.set_pressed_no_signal(true)
	game.lan_panel.set_port(requested_port())
	game.address.text = requested_host_address()
	game._start_saved_match(false)

func _select_list(owner: int) -> Dictionary:
	var wanted: String = Tactical.FIRE_ID if owner == 1 else Tactical.ASSAULT_ID
	var picker: OptionButton = game.saved_army_pickers[owner]
	for index in range(picker.item_count):
		var item: Variant = picker.get_item_metadata(index)
		if item is Dictionary and str(item.get("id", "")) == wanted:
			game._network_army_selected(index)
			return item.duplicate(true)
	return {}

func _first_living_model(owner: int) -> int:
	for id: int in game.state.get("units", {}):
		var unit: Dictionary = game.state.units[id]
		if int(unit.get("owner", 0)) == owner and int(unit.get("wounds", 0)) > 0 and bool(unit.get("on_battlefield", true)):
			return id
	return -1

func _submit_unit_action_choice(owner: int, action_name: String, revision: int) -> bool:
	for choice: Dictionary in UnitActions.choices(game.state, owner):
		var act := str(choice.get("action", ""))
		var val := str(choice.get("value", ""))
		if act != action_name and not (action_name == "pass" and (act.ends_with("-pass") or val == "pass")):
			continue
		var payload: Dictionary = game.MainScreenFlow.unit_choice_payload(game, choice)
		if game.mode == "client":
			game.request_unit_action.rpc_id(1, payload, Vector2.ZERO, revision)
		else:
			game._apply_unit_action(owner, payload, Vector2.ZERO, revision)
		return true
	return false

func _complete_setup(owner: int) -> bool:
	if not await wait_for(func(): return UnitActions.setup_actor(game.state) == owner, "setup turn P%d" % owner, 30.0):
		return false
	var leader := -1
	var target := -1
	for model: int in game.state.get("units", {}):
		var unit: Dictionary = game.state.units[model]
		if int(unit.get("owner", 0)) != owner:
			continue
		if str(unit.get("definition_id", "")).ends_with(":captain" if owner == 1 else ":chaplain"):
			leader = model
		if str(unit.get("definition_id", "")).ends_with(":intercessor-squad" if owner == 1 else ":assault-intercessor-squad"):
			target = int(unit.get("squad", -1))
	for action: String in ["warlord", "attach", "setup-done"]:
		var selected: Dictionary = {}
		for choice: Dictionary in UnitActions.choices(game.state, owner):
			if str(choice.get("action", "")) == action and (action == "setup-done" or (int(choice.get("model", -1)) == leader and (action != "attach" or int(choice.get("target", -1)) == target))):
				selected = choice
				break
		if selected.is_empty():
			push_error("Cannot find tactical setup choice %s for P%d" % [action, owner])
			return false
		var revision: int = int(game.state.revision)
		var payload: Dictionary = game.MainScreenFlow.unit_choice_payload(game, selected)
		if game.mode == "client":
			game.request_unit_action.rpc_id(1, payload, Vector2.ZERO, revision)
		else:
			game._apply_unit_action(owner, payload, Vector2.ZERO, revision)
		if not await wait_for(func(): return int(game.state.get("revision", -1)) > revision, "setup %s P%d" % [action, owner], 30.0):
			return false
	return true

func _advance_until_p2_movement(owner: int, timeout_ms: int = 60000) -> bool:
	if UnitActions.setup_actor(game.state) > 0:
		if not await _complete_setup(owner):
			return false
	var last_rev := -1
	var deadline := Time.get_ticks_msec() + timeout_ms
	while Time.get_ticks_msec() < deadline:
		var phase := str(game.state.get("phase", ""))
		var active := int(game.state.get("active", 0))
		if phase == "movement" and active == 2 and UnitActions.actor(game.state) <= 0 and UnitActions.battle_actor(game.state) <= 0:
			return true
		var rev := int(game.state.get("revision", -1))
		if rev != last_rev:
			if phase == "deployment" and UnitActions.setup_actor(game.state) <= 0 and Deployment.actor(game.state) == owner:
				last_rev = rev
				var preview_rev: int = rev
				game._request_deployment_preset()
				if not await wait_for(func(): return int(game.state.get("revision", -1)) > preview_rev, "deployment preview P%d" % owner, 30.0):
					return false
				var confirm_rev: int = int(game.state.get("revision", -1))
				last_rev = confirm_rev
				game._request_end()
				if not await wait_for(func(): return int(game.state.get("revision", -1)) > confirm_rev, "deployment confirm P%d" % owner, 30.0):
					return false
			elif UnitActions.battle_actor(game.state) == owner:
				if _submit_unit_action_choice(owner, "battle-done", rev):
					last_rev = rev
			elif UnitActions.actor(game.state) == owner:
				if _submit_unit_action_choice(owner, "pass", rev):
					last_rev = rev
			elif (phase != "deployment" or (UnitActions.setup_actor(game.state) <= 0 and Deployment.actor(game.state) <= 0)) and game._match_actor() == owner:
				last_rev = rev
				game._request_end()
		await create_timer(0.05).timeout
	return false

func _finish_game(code: int) -> void:
	if game != null and is_instance_valid(game):
		game.multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
		game.queue_free()
		await game.tree_exited
		await process_frame
	quit(code)

func run() -> void:
	is_host = "--host-test" in OS.get_cmdline_user_args()
	cross_machine_test = "--cross-machine-test" in OS.get_cmdline_user_args()
	if is_host:
		_unit_checks()
	_setup_saved_army_game()

	if is_host:
		game._host()
		game._dismiss_home(1, false)
		assert(game.lan_status_banner.visible, "Host banner must explain LAN endpoint while waiting for Player 2")
		if not await wait_for(func(): return game.guest_id != 0, "initial guest auth", 180.0 if cross_machine_test else 25.0):
			await _finish_game(1)
			return
		assert(not game.lan_status_banner.visible, "Banner hides once Player 2 authenticates")
		game.main_menu.visible = true

		# Simulate an unequal local asset cache on the host only.
		var p1_selection := _select_list(1)
		assert(not p1_selection.is_empty())
		p1_selection["visual_palette"] = {"unit": "host-only-palette"}
		game._submit_saved_army()
		var host_visual_entries: Array = []
		for sel_entry: Variant in p1_selection.get("entries", []):
			if sel_entry is Dictionary:
				host_visual_entries.append({
					"unit_id": str(sel_entry.get("unit_id", "")),
					"models": int(sel_entry.get("models", 0)),
					"copies": int(sel_entry.get("copies", 1)),
					"visual_variants": ["host-only-variant"],
				})
		game.local_visual_armies[1] = {
			"schema_version": 1,
			"faction": str(p1_selection.get("faction", "Space Marines")),
			"entries": host_visual_entries,
		}
		if not await wait_for(func(): return game.state.get("phase", "") == "deployment", "deployment starts"):
			await _finish_game(1)
			return
		assert("host-only-palette" not in var_to_str(game._gameplay_roster(p1_selection)))

		# Advance through Player 1 setup, deployment, and Turn 1 until Player 2 enters Movement.
		if not await _advance_until_p2_movement(1):
			push_error("Host failed to advance to P2 Movement: phase=%s rev=%s active=%d dep=%d setup=%d battle=%d unit=%d match=%d choices2=%s status=%s" % [
				str(game.state.get("phase", "")), str(game.state.get("revision", -1)), int(game.state.get("active", 0)),
				Deployment.actor(game.state), UnitActions.setup_actor(game.state), UnitActions.battle_actor(game.state),
				UnitActions.actor(game.state), game._match_actor(), str(UnitActions.choices(game.state, 2)), game.status.text,
			])
			await _finish_game(1)
			return

		# Wait until Player 2 opens an after_advance_roll reaction.
		if not await wait_for(func():
			return game.state.get("phase", "") == "movement" and int(game.state.get("active", 0)) == 2 and not Stratagems.pending(game.state).is_empty(),
			"pending after_advance_roll reaction"):
			await _finish_game(1)
			return

		var paused_revision: int = int(game.state.revision)
		var paused_rng: int = int(game.rng.state)
		var paused_entries: int = game.journal.entries.size()
		var paused_token: String = str(game.host_session.get("token", ""))
		assert(not paused_token.is_empty())

		# Allow ENet to deliver the pending reaction snapshot to the client before simulating a mid-decision drop.
		await create_timer(0.5).timeout
		# Drop the guest mid-decision while the host stays alive.
		game._dismiss_home(1, false)
		var drop_peer: int = game.guest_id
		game.session_transport.disconnect_peer(drop_peer)
		if not await wait_for(func(): return game.guest_id == 0, "host detects mid-decision drop"):
			await _finish_game(1)
			return
		assert(game.lan_status_banner.visible and game.lan_status_banner.release_button.visible)

		# While disconnected, host mutations must be blocked and RNG/journal must not advance.
		game._apply_command_reaction(2, {"choice": {"target": -1, "value": ""}}, paused_revision)
		game._apply_end(2, paused_revision)
		assert(int(game.state.revision) == paused_revision and int(game.rng.state) == paused_rng and game.journal.entries.size() == paused_entries)

		# Wait for the guest to reconnect via the Reconnect banner and resolve the pending reaction.
		if not await wait_for(func(): return game.guest_id != 0, "guest reconnects mid-decision"):
			await _finish_game(1)
			return
		assert(not game.lan_status_banner.visible)
		assert(int(game.state.revision) == paused_revision and int(game.rng.state) == paused_rng)
		if not await wait_for(func(): return int(game.state.revision) > paused_revision and Stratagems.pending(game.state).is_empty(), "reconnected guest resolves pending reaction"):
			await _finish_game(1)
			return
		var resolved_state_hash: String = CheckpointBarrier.digest(game.state)
		await create_timer(2.5 if cross_machine_test else 0.35).timeout

		# Verify host-confirmed seat release when paused.
		var second_drop_peer: int = game.guest_id
		game.session_transport.disconnect_peer(second_drop_peer)
		if not await wait_for(func(): return game.guest_id == 0, "host detects second disconnect"):
			await _finish_game(1)
			return
		game._release_reserved_lan_seat()
		assert(str(game.host_session.get("token", "")).is_empty(), "Releasing reserved seat clears previous guest token")
		assert(not game.lan_status_banner.release_button.visible)
		if not await wait_for(func(): return game.guest_id != 0, "guest joins fresh after seat release"):
			await _finish_game(1)
			return
		assert(str(game.host_session.get("token", "")) != paused_token, "Fresh guest claim issues a new seat token")
		assert(CheckpointBarrier.digest(game.state) == resolved_state_hash)
		print("LAN RECONNECT MID-DECISION HOST: PASS; hash=" + resolved_state_hash)
		print("FINAL STATE SHA-256 (canonical): " + resolved_state_hash)
		await create_timer(1.5 if cross_machine_test else 0.6).timeout
		await _finish_game(0)
		return

	# Client flow
	for _join_try in range(4 if cross_machine_test else 1):
		game._join()
		if await wait_for(func(): return (game.mode == "client" and game.status.text == "State synchronized with host." and game.saved_army_pickers[2].item_count > 1) or (cross_machine_test and game.mode == "local" and game.status.text == "Connection failed."), "guest ready for army selection", 45.0 if cross_machine_test else 25.0):
			if game.mode == "client":
				break
		if not cross_machine_test or _join_try == 3:
			await _finish_game(1)
			return
		await create_timer(2.0).timeout
	var p2_selection := _select_list(2)
	assert(not p2_selection.is_empty())
	game._submit_saved_army()
	if not await wait_for(func(): return game.state.get("phase", "") == "deployment", "client enters deployment"):
		await _finish_game(1)
		return
	assert("host-only-palette" not in var_to_str(game.state), "Host local visual metadata must not leak into guest state")

	if not await _advance_until_p2_movement(2):
		push_error("Client failed to advance to P2 Movement: phase=%s rev=%s" % [str(game.state.get("phase", "")), str(game.state.get("revision", -1))])
		await _finish_game(1)
		return

	if not await wait_for(func(): return str(game.state.get("phase", "")) == "movement" and int(game.state.get("active", 0)) == 2, "client enters movement"):
		await _finish_game(1)
		return
	var advance_model := _first_living_model(2)
	assert(advance_model > 0)
	game.selected = advance_model
	game.request_begin_movement.rpc_id(1, advance_model, "advance", int(game.state.revision))
	if not await wait_for(func(): return not Stratagems.pending(game.state).is_empty(), "client observes pending reaction"):
		await _finish_game(1)
		return
	var pending_rev: int = int(game.state.revision)

	# Wait for the host-triggered disconnect to put the guest into non-destructive Reconnect state.
	game._dismiss_home(1, false)
	if not await wait_for(func(): return game.mode == "local" and game.reconnect_coordinator.has_target() and game.lan_status_banner.visible and game.lan_status_banner.reconnect_button.visible, "client shows reconnect banner"):
		await _finish_game(1)
		return

	# Reconnect via the UI banner button!
	game.lan_status_banner.reconnect_button.pressed.emit()
	if not await wait_for(func(): return game.mode == "client" and int(game.state.get("revision", -1)) == pending_rev and not Stratagems.pending(game.state).is_empty(), "client restores mid-decision state"):
		await _finish_game(1)
		return

	# Stale-revision reaction must be rejected without mutating state.
	var pending_squad := int(Stratagems.pending(game.state).get("squad", -1))
	var stale_choice: Dictionary = game._stratagem_choice_payload(pending_squad, "command-re-roll", -1)
	assert(not str(stale_choice.get("option_id", "")).is_empty(), "Expected a valid legal option for command-re-roll")
	game.request_command_reaction.rpc_id(1, stale_choice, pending_rev - 1)
	await create_timer(0.25).timeout
	assert(int(game.state.revision) == pending_rev and not Stratagems.pending(game.state).is_empty(), "Stale revision command must be rejected")

	# Resolve the reaction cleanly after reconnect.
	game._request_command_reaction("command-re-roll")
	if not await wait_for(func(): return int(game.state.revision) > pending_rev and Stratagems.pending(game.state).is_empty(), "client resolves reaction after reconnect"):
		await _finish_game(1)
		return
	var client_resolved_hash: String = CheckpointBarrier.digest(game.state)

	# Wait for second disconnect + seat release, then verify Reconnect succeeds cleanly with a new token.
	if not await wait_for(func(): return game.mode == "local" and game.reconnect_coordinator.has_target(), "client observes second disconnect"):
		await _finish_game(1)
		return
	await create_timer(1.2 if cross_machine_test else 0.4).timeout
	game.lan_status_banner.reconnect_button.pressed.emit()
	if not await wait_for(func(): return game.mode == "client" and int(game.state.get("revision", -1)) > pending_rev, "client rejoins after seat release"):
		await _finish_game(1)
		return
	assert(CheckpointBarrier.digest(game.state) == client_resolved_hash)
	print("LAN RECONNECT MID-DECISION CLIENT: PASS; hash=" + client_resolved_hash)
	print("FINAL STATE SHA-256 (canonical): " + client_resolved_hash)
	await create_timer(0.3).timeout
	await _finish_game(0)
