extends SceneTree
## WS5 (non-human verification plan): automated two-PC LAN GUI checklist
## suite exercising every Section 2 control of
## docs/verification/lan-validation-checklist.md through the real widgets:
## LanConnectionPanel (copy address / scan / host / join), unequal local
## ForceOrg cache, LanStatusBanner (paused + blocked mutations + reconnect),
## ConfirmationDialog seat release, and ReplayControlsBar export/scrubbing.
## Roles: --host-test / --client-test (pair; also runnable as a loopback
## pair), --capture-dir=<dir> (windowed host screenshots; skipped headless),
## --export-replay=<path> (copy of the UI-exported .otreplay),
## --verify-replay-ui=<path> (standalone read-only replay scrubbing role).

const LanInfo = preload("res://scripts/network/lan_connection_info.gd")
const Tactical = preload("res://scripts/edition_11/tactical_training.gd")
const Stratagems = preload("res://scripts/edition_11/stratagems.gd")
const Deployment = preload("res://scripts/edition_11/deployment.gd")
const UnitActions = preload("res://scripts/edition_11/unit_actions.gd")
const MatchReplay = preload("res://scripts/match_replay.gd")
const MatchJournal = preload("res://scripts/match_journal.gd")
const CheckpointBarrier = preload("res://tests/network_checkpoint_barrier.gd")

var game: Node
var is_host := false
var cross_machine_test := false
var capture_dir := ""
var failures := 0


func _initialize() -> void:
	call_deferred("run")


func _arg_value(prefix: String, fallback: String = "") -> String:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with(prefix):
			var val := arg.trim_prefix(prefix).strip_edges()
			if not val.is_empty():
				return val
	return fallback


func requested_host_address() -> String:
	return _arg_value("--host-address=", "127.0.0.1")


func requested_port() -> int:
	var raw := _arg_value("--port=", str(LanInfo.DEFAULT_PORT))
	return clampi(int(raw), LanInfo.MIN_PORT, LanInfo.MAX_PORT) if raw.is_valid_int() else LanInfo.DEFAULT_PORT


func check(ok: bool, message: String) -> void:
	if not ok:
		push_error("LAN GUI CHECKLIST: " + message)
		failures += 1


func wait_for(predicate: Callable, label: String, timeout: float = 25.0) -> bool:
	var effective_timeout := maxf(timeout, 90.0) if cross_machine_test else timeout
	var deadline := Time.get_ticks_msec() + int(effective_timeout * 1000.0)
	while Time.get_ticks_msec() < deadline:
		if predicate.call():
			return true
		await create_timer(0.05).timeout
	push_error("LAN GUI checklist timeout (%s): role=%s mode=%s phase=%s rev=%s guest=%s status=%s" % [
		label, "host" if is_host else "client", str(game.mode), str(game.state.get("phase", "")),
		str(game.state.get("revision", -1)), str(game.guest_id), game.status.text,
	])
	failures += 1
	return false


func _capture(stage: String) -> void:
	if capture_dir.is_empty():
		return
	if DisplayServer.get_name() == "headless":
		print("CAPTURE_SKIPPED stage=%s reason=headless" % stage)
		return
	await process_frame
	await process_frame
	await process_frame
	var dir := ProjectSettings.globalize_path(capture_dir)
	if DirAccess.make_dir_recursive_absolute(dir) != OK:
		print("CAPTURE_FAILED stage=%s reason=mkdir" % stage)
		return
	var path := dir.path_join(stage + ".png")
	var img := root.get_texture().get_image()
	if img == null or img.save_png(path) != OK:
		print("CAPTURE_FAILED stage=%s path=%s" % [stage, path])
		return
	print("CAPTURE_SAVED stage=%s path=%s" % [stage, path])


# ------------------------------------------------------------ shared setup
func _setup_game() -> void:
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
			failures += 1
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


func _advance_until_p2_movement(owner: int, timeout_ms: int = 90000) -> bool:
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


# ------------------------------------------------------------ host role
func _run_host() -> void:
	_setup_game()
	# LanConnectionPanel widgets: copy-address feedback, then Host LAN.
	check(game.lan_panel.copy_button != null and game.lan_panel.host_button != null, "LanConnectionPanel exposes copy/host buttons")
	game.lan_panel.copy_button.pressed.emit()
	await process_frame
	check(game.lan_panel.feedback_label.visible and "Copied" in game.lan_panel.feedback_label.text, "Copy address button writes endpoint feedback (text=%s)" % game.lan_panel.feedback_label.text)
	game.lan_panel.host_button.pressed.emit()
	await process_frame
	check(game.mode == "host", "Host LAN button starts hosting (mode=%s status=%s)" % [game.mode, game.status.text])
	await _capture("01-hosting-waiting-for-guest")
	game._dismiss_home(1, false)
	check(game.lan_status_banner.visible, "Host banner explains LAN endpoint while waiting for Player 2")
	if not await wait_for(func(): return game.guest_id != 0, "initial guest auth", 180.0 if cross_machine_test else 60.0):
		await _finish_game(1)
		return
	check(not game.lan_status_banner.visible, "Banner hides once Player 2 authenticates")
	game.main_menu.visible = true
	await _capture("02-guest-authenticated-army-selection")

	# Unequal local asset cache on the host only (Section 2 step 1).
	var p1_selection := _select_list(1)
	check(not p1_selection.is_empty(), "Host selects Player 1 list")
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
	check("host-only-palette" not in var_to_str(game._gameplay_roster(p1_selection)), "Host-only visual palette stripped from gameplay roster")
	await _capture("03-deployment")

	if not await _advance_until_p2_movement(1):
		push_error("Host failed to advance to P2 Movement: phase=%s rev=%s status=%s" % [str(game.state.get("phase", "")), str(game.state.get("revision", -1)), game.status.text])
		await _finish_game(1)
		return
	if not await wait_for(func():
		return game.state.get("phase", "") == "movement" and int(game.state.get("active", 0)) == 2 and not Stratagems.pending(game.state).is_empty(),
		"pending reaction"):
		await _finish_game(1)
		return
	var paused_revision: int = int(game.state.revision)
	var paused_rng: int = int(game.rng.state)
	var paused_entries: int = game.journal.entries.size()
	var paused_token: String = str(game.host_session.get("token", ""))
	check(not paused_token.is_empty(), "Reserved seat token issued before drop")
	await create_timer(0.5).timeout
	await _capture("04-pending-reaction")

	# Mid-decision drop (transport-level, as in the reconnect suite; a real
	# GUI session drops via the network adapter with the same host effect).
	game._dismiss_home(1, false)
	game.session_transport.disconnect_peer(game.guest_id)
	if not await wait_for(func(): return game.guest_id == 0, "host detects mid-decision drop"):
		await _finish_game(1)
		return
	check(game.lan_status_banner.visible, "LanStatusBanner shows while guest disconnected")
	check(game.lan_status_banner.title_label.text.begins_with("LAN MATCH PAUSED"), "Banner title shows LAN MATCH PAUSED (text=%s)" % game.lan_status_banner.title_label.text)
	check(game.lan_status_banner.release_button.visible, "Release reserved seat button visible while paused")
	check(game.lan_status_banner.detail_label.text.contains(":"), "Banner detail shows host endpoint (text=%s)" % game.lan_status_banner.detail_label.text)
	# Mutation buttons/requests are blocked while guest_id == 0.
	game._request_end()
	game._apply_command_reaction(2, {"choice": {"target": -1, "value": ""}}, paused_revision)
	game._apply_end(2, paused_revision)
	await process_frame
	check(int(game.state.revision) == paused_revision and int(game.rng.state) == paused_rng and game.journal.entries.size() == paused_entries, "Phase/action mutations blocked while guest_id == 0")
	await _capture("05-lan-match-paused")

	if not await wait_for(func(): return game.guest_id != 0, "guest reconnects mid-decision"):
		await _finish_game(1)
		return
	check(not game.lan_status_banner.visible, "Banner hides after guest reconnect")
	check(int(game.state.revision) == paused_revision and int(game.rng.state) == paused_rng, "Reconnect restores exact paused revision/RNG")
	if not await wait_for(func(): return int(game.state.revision) > paused_revision and Stratagems.pending(game.state).is_empty(), "reconnected guest resolves pending reaction"):
		await _finish_game(1)
		return
	var resolved_hash: String = CheckpointBarrier.digest(game.state)
	var resolved_entries: int = game.journal.entries.size()
	await create_timer(2.5 if cross_machine_test else 0.35).timeout
	await _capture("06-reconnected-resolved")

	# Second drop -> release through the actual ConfirmationDialog widget.
	game.session_transport.disconnect_peer(game.guest_id)
	if not await wait_for(func(): return game.guest_id == 0, "host detects second disconnect"):
		await _finish_game(1)
		return
	game.lan_status_banner.release_button.pressed.emit()
	await process_frame
	await process_frame
	await process_frame
	check(game.lan_status_banner.release_dialog.visible, "Release button opens ConfirmationDialog")
	await _capture("07-seat-release-confirmation")
	game.lan_status_banner.release_dialog.get_ok_button().pressed.emit()
	await process_frame
	await process_frame
	check(not game.lan_status_banner.release_dialog.visible, "Confirming dialog closes it")
	check(str(game.host_session.get("token", "")).is_empty(), "Seat release clears previous guest token")
	check(not game.lan_status_banner.release_button.visible, "Release button hides after seat release")
	if not await wait_for(func(): return game.guest_id != 0, "guest joins fresh after seat release"):
		await _finish_game(1)
		return
	check(str(game.host_session.get("token", "")) != paused_token, "Fresh guest claim issues a new seat token")
	check(CheckpointBarrier.digest(game.state) == resolved_hash, "Fresh claim restores resolved state digest")
	check(game.journal.entries.size() == resolved_entries, "Reconnect/release added no duplicate journal entries")
	await _capture("08-fresh-guest-claimed")

	# Export .otreplay through the Battle Log UI button.
	check(game.history_panel != null and game.history_panel.export_replay_button != null, "Battle log exposes Export replay button")
	game.history_panel.export_replay_button.pressed.emit()
	await process_frame
	await process_frame
	var replay_dir := ProjectSettings.globalize_path("user://matches/replays")
	var found := ""
	var found_mtime := -1
	if DirAccess.dir_exists_absolute(replay_dir):
		for fname in DirAccess.get_files_at(replay_dir):
			if not str(fname).ends_with(".otreplay"):
				continue
			var full := replay_dir.path_join(str(fname))
			var mt := FileAccess.get_modified_time(full)
			if mt > found_mtime:
				found_mtime = mt
				found = full
	check(not found.is_empty(), "UI Export replay button writes a .otreplay bundle")
	if not found.is_empty():
		print("REPLAY_EXPORTED: %s" % found)
		var hdr := MatchReplay.read_header(found)
		check(not hdr.has("error"), "Exported replay header valid (%s)" % str(hdr.get("error", "")))
		var want_copy := _arg_value("--export-replay=", "")
		if not want_copy.is_empty():
			var dest := ProjectSettings.globalize_path(want_copy) if want_copy.begins_with("user://") else want_copy
			DirAccess.make_dir_recursive_absolute(dest.get_base_dir())
			var bytes := FileAccess.get_file_as_bytes(found)
			var out := FileAccess.open(dest, FileAccess.WRITE)
			var stored: bool = out != null and out.store_buffer(bytes)
			check(stored, "Replay copied to runner path %s" % dest)
			if out != null:
				out.close()
	await _capture("09-replay-exported")

	print("LAN GUI CHECKLIST HOST: %s" % ("PASS" if failures == 0 else "FAIL (%d)" % failures))
	print("FINAL STATE SHA-256 (canonical): " + resolved_hash)
	await create_timer(1.5 if cross_machine_test else 0.6).timeout
	await _finish_game(0 if failures == 0 else 1)


# ------------------------------------------------------------ client role
func _run_client() -> void:
	_setup_game()
	check(not game.auto_models.button_pressed, "Client continues without models (auto-download off)")
	# Scan LAN via the panel button before joining manually.
	game.lan_panel.refresh_hosts_button.pressed.emit()
	var discovery_observed := false
	var scan_deadline := Time.get_ticks_msec() + (20000 if cross_machine_test else 8000)
	while Time.get_ticks_msec() < scan_deadline:
		if game.lan_panel.discovered_picker.item_count > 1:
			discovery_observed = true
			break
		await create_timer(0.25).timeout
	print("LAN_DISCOVERY_STATUS: observed=%s" % str(discovery_observed))
	if cross_machine_test:
		check(discovery_observed, "LanDiscovery scan finds the host via Scan LAN button")

	# Type the endpoint into the panel (IP:Port), let focus loss normalize
	# it, then press Join.
	game.lan_panel.address_input.text = "%s:%d" % [requested_host_address(), requested_port()]
	game.lan_panel.address_input.focus_exited.emit()
	await process_frame
	check(game.lan_panel.address_input.text == requested_host_address() and game.lan_panel.selected_port() == requested_port(), "Address input normalizes IP:Port (text=%s port=%d)" % [game.lan_panel.address_input.text, game.lan_panel.selected_port()])
	var joined := false
	for _try in range(4 if cross_machine_test else 1):
		game.lan_panel.join_button.pressed.emit()
		if await wait_for(func(): return (game.mode == "client" and game.status.text == "State synchronized with host.") or (cross_machine_test and game.mode == "local" and game.status.text == "Connection failed."), "guest ready for army selection", 45.0):
			if game.mode == "client":
				joined = true
				break
		await create_timer(2.0).timeout
	check(joined, "Join button connects client to host")
	if not joined:
		await _finish_game(1)
		return
	var p2_selection := _select_list(2)
	check(not p2_selection.is_empty(), "Client selects Player 2 list")
	game._submit_saved_army()
	if not await wait_for(func(): return game.state.get("phase", "") == "deployment", "client enters deployment"):
		await _finish_game(1)
		return
	check("host-only-palette" not in var_to_str(game.state), "Host local visual metadata must not leak into guest state")

	if not await _advance_until_p2_movement(2):
		push_error("Client failed to advance to P2 Movement: phase=%s rev=%s" % [str(game.state.get("phase", "")), str(game.state.get("revision", -1))])
		await _finish_game(1)
		return
	if not await wait_for(func(): return str(game.state.get("phase", "")) == "movement" and int(game.state.get("active", 0)) == 2, "client enters movement"):
		await _finish_game(1)
		return
	var advance_model := _first_living_model(2)
	check(advance_model > 0, "Client finds a model to advance")
	game.selected = advance_model
	game.request_begin_movement.rpc_id(1, advance_model, "advance", int(game.state.revision))
	if not await wait_for(func(): return not Stratagems.pending(game.state).is_empty(), "client observes pending reaction"):
		await _finish_game(1)
		return
	var pending_rev: int = int(game.state.revision)
	game._dismiss_home(1, false)
	if not await wait_for(func(): return game.mode == "local" and game.reconnect_coordinator.has_target() and game.lan_status_banner.visible and game.lan_status_banner.reconnect_button.visible, "client shows reconnect banner"):
		await _finish_game(1)
		return
	check(game.lan_status_banner.release_button.visible == false, "Guest banner hides host-only release button")
	# Reconnect through the banner button widget.
	game.lan_status_banner.reconnect_button.pressed.emit()
	if not await wait_for(func(): return game.mode == "client" and int(game.state.get("revision", -1)) == pending_rev and not Stratagems.pending(game.state).is_empty(), "client restores mid-decision state"):
		await _finish_game(1)
		return
	game._request_command_reaction("command-re-roll")
	if not await wait_for(func(): return int(game.state.revision) > pending_rev and Stratagems.pending(game.state).is_empty(), "client resolves reaction after reconnect"):
		await _finish_game(1)
		return
	var client_hash: String = CheckpointBarrier.digest(game.state)

	if not await wait_for(func(): return game.mode == "local" and game.reconnect_coordinator.has_target(), "client observes second disconnect"):
		await _finish_game(1)
		return
	await create_timer(1.2 if cross_machine_test else 0.4).timeout
	game.lan_status_banner.reconnect_button.pressed.emit()
	if not await wait_for(func(): return game.mode == "client" and int(game.state.get("revision", -1)) > pending_rev, "client rejoins after seat release"):
		await _finish_game(1)
		return
	check(CheckpointBarrier.digest(game.state) == client_hash, "Fresh rejoin restores resolved digest")
	print("LAN GUI CHECKLIST CLIENT: %s" % ("PASS" if failures == 0 else "FAIL (%d)" % failures))
	print("FINAL STATE SHA-256 (canonical): " + client_hash)
	await create_timer(0.3).timeout
	await _finish_game(0 if failures == 0 else 1)


# ------------------------------------------------------------ replay UI role
func _run_verify_replay_ui(replay_path: String) -> void:
	var expected_hash := _arg_value("--expected-hash=", "")
	var hdr := MatchReplay.read_header(replay_path)
	check(not hdr.has("error"), "Replay header valid (%s)" % str(hdr.get("error", "")))
	if hdr.has("error"):
		quit(1)
		return
	var replay = MatchReplay.new()
	var load_err := replay.load_bundle(replay_path)
	check(load_err.is_empty(), "Replay bundle loads (%s)" % load_err)
	check(replay.count() >= 2, "Replay has >= 2 steps (got %d)" % replay.count())
	if failures > 0:
		quit(1)
		return
	# Two digest schemes exist: the replay header stores Journal.digest
	# (order-sensitive var_to_bytes of the patch reconstruction), while the
	# LAN FINAL STATE line is CheckpointBarrier's order-insensitive
	# canonical digest. Compare each scheme against its own counterpart.
	var header_journal_hash := str(hdr.get("final_state_sha256", ""))

	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	var open_err := str(game._open_replay_file(replay_path))
	check(open_err.is_empty(), "Watch replay UI entry opens bundle (%s)" % open_err)
	check(game.replay_controller.active and game.replay_controls_bar.visible, "Replay controller/bar active during playback")
	var bar = game.replay_controls_bar
	var total: int = replay.count()
	# Scrubber drag to the middle step.
	var mid := maxi(1, total / 2)
	bar.scrubber.value = float(mid)
	bar.scrubber.value_changed.emit(float(mid))
	await process_frame
	await process_frame
	check(game.replay_controller.replay.current_index == mid, "Scrubber seeks to middle step (index=%d want=%d)" % [game.replay_controller.replay.current_index, mid])
	check(_scrubber_matches(bar, mid), "Scrubber thumb reflects middle step")
	# Step buttons.
	bar.next_button.pressed.emit()
	await process_frame
	check(game.replay_controller.replay.current_index == mid + 1, "Next button advances one step")
	bar.prev_button.pressed.emit()
	await process_frame
	check(game.replay_controller.replay.current_index == mid, "Prev button steps back")
	bar.first_button.pressed.emit()
	await process_frame
	check(game.replay_controller.replay.current_index == 0, "First button jumps to start")
	bar.last_button.pressed.emit()
	await process_frame
	await process_frame
	check(game.replay_controller.replay.current_index == total - 1, "Last button jumps to final step")
	var final_hash := CheckpointBarrier.digest(game.state)
	check(MatchJournal.digest(game.state) == header_journal_hash, "Replay playback Journal.digest matches header final_state_sha256")
	if not expected_hash.is_empty():
		check(final_hash == expected_hash, "Replay final canonical digest matches host (%s vs %s)" % [final_hash, expected_hash])
	# Read-only guards: save refusal + mutation attempts change nothing
	# durable (journal/RNG untouched; re-scrub restores the bundle state).
	var journal_size: int = game.journal.entries.size()
	var rng_state: int = int(game.rng.state)
	var save_err := str(game._save_snapshot())
	check("Exit replay mode" in save_err, "Save refused during replay (%s)" % save_err)
	game._request_end()
	await process_frame
	bar.last_button.pressed.emit()
	await process_frame
	check(CheckpointBarrier.digest(game.state) == final_hash, "Mutation attempt during replay leaves final state intact")
	check(game.journal.entries.size() == journal_size and int(game.rng.state) == rng_state, "Replay attempts leave journal and RNG untouched")
	# Play/pause auto-advance.
	bar.first_button.pressed.emit()
	await process_frame
	bar.play_button.pressed.emit()
	await create_timer(1.8).timeout
	var played_index: int = game.replay_controller.replay.current_index
	check(played_index > 0, "Play button auto-advances replay (index=%d)" % played_index)
	bar.play_button.pressed.emit()
	await process_frame
	bar.last_button.pressed.emit()
	await process_frame
	check(CheckpointBarrier.digest(game.state) == final_hash and MatchJournal.digest(game.state) == header_journal_hash, "Replay final digest still matches after play/pause")
	# Exit through the bar button.
	bar.exit_button.pressed.emit()
	await process_frame
	await process_frame
	check(not game.replay_controller.active and not bar.visible, "Exit Replay button leaves replay mode cleanly")
	print("LAN GUI REPLAY UI: %s; entries=%d" % ["PASS" if failures == 0 else "FAIL (%d)" % failures, total])
	print("FINAL STATE SHA-256 (canonical): " + final_hash)
	if game != null and is_instance_valid(game):
		game.queue_free()
		await process_frame
	quit(0 if failures == 0 else 1)


func _scrubber_matches(bar, idx: int) -> bool:
	return int(bar.scrubber.value) == idx


func run() -> void:
	is_host = "--host-test" in OS.get_cmdline_user_args()
	cross_machine_test = "--cross-machine-test" in OS.get_cmdline_user_args()
	capture_dir = _arg_value("--capture-dir=", "")
	var replay_ui_path := _arg_value("--verify-replay-ui=", "")
	if not replay_ui_path.is_empty():
		await _run_verify_replay_ui(replay_ui_path)
		return
	if is_host:
		await _run_host()
		return
	await _run_client()
