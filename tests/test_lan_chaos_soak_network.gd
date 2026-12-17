extends SceneTree
## WS5B (non-human verification plan): targeted two-PC LAN chaos soak.
## Host drives Player 1 and Client drives Player 2 with ChaosAiController
## over real ENet. The client never mutates its received state: it simulates
## ChaosAi.step() on a duplicate of its synchronized (public_state) copy,
## captures the resulting legal command, and submits it as a CommandEnvelope
## via NetworkExtensions.request_command_envelope. The host executes through
## MatchCommandService (inside the envelope ledger) and broadcasts.
## Optionally re-sends the identical envelope (same idempotency token) to
## prove duplicate suppression live (--duplicate-envelope-rate).
## Asserts: zero RulesInvariantOracle violations on the host, completion
## within --max-steps, and identical canonical FINAL STATE SHA-256 on both
## peers at natural match completion (coordinated via CheckpointBarrier).
##
## Match creation uses the deterministic PreparedTraining path (the same
## selection builder as tools/rules_soak_runner.gd): the host builds both
## selections from the local catalog for --faction-a/--faction-b and creates
## the match through game._try_saved_armies(), whose PreparedTraining
## admission covers all 23 factions. (The saved-list picker flow is
## Space Marines/Necrons training scope by design; see
## docs/guides/saved-army-matches.md.)

const ArmyCatalog = preload("res://scripts/implemented_army_catalog.gd")
const ChaosAi = preload("res://scripts/ai/chaos_ai_controller.gd")
const Combat = preload("res://scripts/edition_11/combat_scenario.gd")
const CommandEnvelope = preload("res://scripts/network/command_envelope.gd")
const DetachmentCatalog = preload("res://scripts/edition_11/detachment_catalog.gd")
const FactionRegistry = preload("res://scripts/edition_11/faction_registry.gd")
const LanInfo = preload("res://scripts/network/lan_connection_info.gd")
const MarineProfiles = preload("res://scripts/edition_11/current_reference_marine_profiles.gd")
const PreparedTraining = preload("res://scripts/edition_11/prepared_training.gd")
const Oracle = preload("res://scripts/edition_11/rules_invariant_oracle.gd")
const CheckpointBarrier = preload("res://tests/network_checkpoint_barrier.gd")

var game: Node
var checkpoint_barrier: Node
var role := "client"
var cross_machine_test := false
var failures := 0
var faction_a := "Space Marines"
var faction_b := "Necrons"
var match_seed := 20261214
var max_steps := 4000
var duplicate_rate := 0.0
var bot: RefCounted
var dup_rng := RandomNumberGenerator.new()
var acted_steps := 0
var rejected_steps := 0
var duplicate_sends := 0
var oracle_violations := 0
var start_revision := 0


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


func _fail(msg: String) -> void:
	push_error("LAN CHAOS SOAK [%s]: %s" % [role, msg])
	failures += 1


func wait_for(predicate: Callable, label: String, timeout: float = 30.0, quiet: bool = false) -> bool:
	var effective := maxf(timeout, 120.0) if cross_machine_test else timeout
	var deadline := Time.get_ticks_msec() + int(effective * 1000.0)
	while Time.get_ticks_msec() < deadline:
		if predicate.call():
			return true
		await create_timer(0.05).timeout
	if quiet:
		return false
	var status_txt := str(game.status.text) if (game != null and is_instance_valid(game) and game.status != null) else ""
	var rev := int(game.state.get("revision", -1)) if (game != null and is_instance_valid(game)) else -1
	_fail("Timeout waiting for %s (mode=%s rev=%d status=%s)" % [label, str(game.mode if game != null else "none"), rev, status_txt])
	return false


# --------------------------------------------------------------- setup
func _configure_game() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	checkpoint_barrier = CheckpointBarrier.new()
	checkpoint_barrier.name = "NetworkCheckpointBarrier"
	checkpoint_barrier.game = game
	root.add_child(checkpoint_barrier)

	game.auto_models.button_pressed = false
	game.saved_training_consent.button_pressed = true
	for option in [
		game.defender_choice, game.equipment_choice,
		game.reroll_choice, game.attack_reroll_choice,
		game.save_reroll_choice, game.damage_reroll_choice, game.hazard_reroll_choice,
		game.escape_reroll_choice, game.count_reroll_choice, game.objective_secured_choice,
		game.implacable_eradication_choice, game.hail_of_bolts_choice,
		game.oath_of_moment_choice, game.checked_rosters_choice,
	]:
		option.button_pressed = false
	game.unit_abilities_choice.button_pressed = true
	game.combat_doctrines_choice.button_pressed = true
	game.reanimation_protocols_choice.button_pressed = true
	game.awakened_dynasty_choice.button_pressed = true
	game.stratagem_choice.button_pressed = true
	# The CA official mission gate only admits Space Marines vs Necrons;
	# the chaos soak exercises the training scenario across all factions.
	game.official_mission_choice.button_pressed = false
	game.marine_detachment_choice.select(0)
	game.marine_detachment_choice_p2.select(0)
	game.lan_panel.set_port(requested_port())
	game.address.text = requested_host_address()
	game._start_saved_match(false)


func _detachment_for(faction: String) -> String:
	for rec: Dictionary in DetachmentCatalog.supported_for_faction(faction):
		var det_id := str(rec.get("id", rec.get("detachment_id", "")))
		if not det_id.is_empty():
			return det_id
	return FactionRegistry.default_detachment(faction)


# Selection builder ported from tools/rules_soak_runner.gd (cheapest
# roster mode): cheapest option per unit, battleline-first, admission
# trials through PreparedTraining.Training.admit, predicted formation
# overlap rejection, single-chapter discipline for Space Marines.
func _selection_for(catalog_node, faction: String, detachment: String) -> Dictionary:
	var candidates: Array = []
	for unit_var: Variant in catalog_node.catalog.get("units", []):
		var unit: Dictionary = unit_var
		if str(unit.get("faction", "")) != faction:
			continue
		var options: Array = unit.get("options", [])
		if options.is_empty():
			continue
		var cheapest: Dictionary = options[0]
		for opt_var: Variant in options:
			var opt: Dictionary = opt_var
			if int(opt.get("cost", 1 << 30)) < int(cheapest.get("cost", 1 << 30)):
				cheapest = opt
		var kws: Array = unit.get("keywords", [])
		var upper_kws: Array = []
		for kw_var: Variant in kws:
			upper_kws.append(str(kw_var).to_upper())
		var unit_chapters: Array = MarineProfiles.chapter_keywords_for(kws) if faction == "Space Marines" else []
		candidates.append({
			"definition_id": str(unit.get("id", "")),
			"models": int(cheapest.get("models", 1)),
			"cost": int(cheapest.get("cost", 0)),
			"battleline": upper_kws.has("BATTLELINE") or str(unit.get("role", "")) == "Battleline",
			"chapter": str(unit_chapters[0]) if not unit_chapters.is_empty() else "",
			"aircraft": upper_kws.has("AIRCRAFT"),
			"radius": _base_radius(faction, str(unit.get("id", ""))),
		})
	candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if bool(a.battleline) != bool(b.battleline):
			return bool(a.battleline)
		return int(a.cost) < int(b.cost))
	var entries: Array = []
	var accepted_meta: Array = []
	var total := 0
	for cand_var: Variant in candidates:
		if entries.size() >= 3:
			break
		var attempt := _try_accept(cand_var, entries, accepted_meta, total, faction, detachment)
		if bool(attempt.ok):
			entries = attempt.entries
			accepted_meta = attempt.meta
			total = int(attempt.total)
	if entries.is_empty():
		return {"error": "no admissible training entries for faction %s" % faction}
	return {"schema_version": 2, "faction": faction, "category": "incursion", "points_limit": 1000, "entries": entries}


func _try_accept(cand: Dictionary, entries: Array, accepted_meta: Array, total: int, faction: String, detachment: String) -> Dictionary:
	var out := {"ok": false, "entries": entries, "meta": accepted_meta, "total": total}
	if total + int(cand.cost) > 1000:
		return out
	var cand_chapter := str(cand.get("chapter", ""))
	if not cand_chapter.is_empty():
		for meta_var: Variant in accepted_meta:
			if meta_var is Dictionary:
				var accepted_chapter := str((meta_var as Dictionary).get("chapter", ""))
				if not accepted_chapter.is_empty() and accepted_chapter != cand_chapter:
					return out
	if bool(cand.get("aircraft", false)):
		var aircraft_spent := 0
		for meta_var2: Variant in accepted_meta:
			if meta_var2 is Dictionary and bool((meta_var2 as Dictionary).get("aircraft", false)):
				aircraft_spent += int((meta_var2 as Dictionary).get("cost", 0))
		if aircraft_spent + int(cand.cost) > 500:
			return out
	var trial_meta := accepted_meta.duplicate(true)
	trial_meta.append({"models": int(cand.models), "radius": float(cand.radius), "chapter": cand_chapter, "aircraft": bool(cand.get("aircraft", false)), "cost": int(cand.cost)})
	if _formations_overlap(trial_meta):
		return out
	var trial := entries.duplicate(true)
	trial.append({"definition_id": cand.definition_id, "models": cand.models, "copies": 1})
	var selection := {"schema_version": 2, "faction": faction, "category": "incursion", "points_limit": 1000, "entries": trial}
	var context := {"marine_detachment": detachment if faction == "Space Marines" else "", "detachment_id": detachment}
	var report: Dictionary = PreparedTraining.Training.admit(selection, context, true)
	if str(report.get("error", "")).is_empty():
		out.ok = true
		out.entries = trial
		out.meta = trial_meta
		out.total = total + int(cand.cost)
	return out


func _base_radius(faction: String, definition_id: String) -> float:
	var resolved: Dictionary = PreparedTraining.Training.Capabilities.resolve(faction, definition_id, faction != "Necrons")
	var unit: Variant = resolved.get("unit", null)
	if unit is Dictionary:
		var base: Variant = unit.get("base", null)
		if base is Dictionary and base.has("radius_inches"):
			return float(base.radius_inches)
	return 0.63


func _formations_overlap(meta_entries: Array) -> bool:
	var placed: Array = []
	var count := meta_entries.size()
	for idx: int in range(count):
		var meta: Dictionary = meta_entries[idx]
		var models := int(meta.get("models", 1))
		var radius := float(meta.get("radius", 0.63))
		var spacing := maxf(1.3, radius * 2.0 + 0.1)
		var rows := 3 if models == 5 else 5
		var rows_used := mini(rows, models)
		for model: int in range(models):
			var pos := Vector2(
				-12.0 - floori(float(model) / float(rows)) * spacing,
				(float(model % rows) - float(rows_used - 1) / 2.0) * spacing + (float(idx) - float(count - 1) / 2.0) * 7.0)
			if pos.x < -22.0 or pos.x > 22.0 or pos.y < -22.0 or pos.y > 22.0:
				return true
			for other_var: Variant in placed:
				var other: Dictionary = other_var
				if pos.distance_to(other.pos) < radius + float(other.radius) + 0.05:
					return true
			placed.append({"pos": pos, "radius": radius})
	return false


func _teardown_game() -> void:
	if checkpoint_barrier != null and is_instance_valid(checkpoint_barrier):
		checkpoint_barrier.game = null
		checkpoint_barrier.set_process(false)
		checkpoint_barrier.queue_free()
		checkpoint_barrier = null
	if game != null and is_instance_valid(game):
		game.multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
		game.queue_free()
		await game.tree_exited
		await process_frame
		game = null


func _finish(code: int) -> void:
	await _teardown_game()
	quit(code)


func _finished() -> bool:
	return int(game.state.get("test_winner", 0)) != 0 or int(game.state.get("round", 1)) > 5


func _prev_summary(state: Dictionary) -> Dictionary:
	return {
		"revision": int(state.get("revision", 0)),
		"cp": (state.get("cp", {}) as Dictionary).duplicate(true),
		"round": int(state.get("round", 1)),
		"turn": int(state.get("turn", 1)),
		"phase": str(state.get("phase", "")),
	}


func _make_bot(player: int) -> RefCounted:
	var b = ChaosAi.new()
	b.configure(match_seed * 31 + player * 7919 + 17)
	return b


# --------------------------------------------------------------- drivers
func _drive_host() -> bool:
	var prev := _prev_summary(game.state)
	var stall := 0
	while not _finished():
		if game.mode != "host":
			_fail("Host mode lost during chaos drive (rev=%d)" % int(game.state.get("revision", -1)))
			return false
		if game.guest_id == 0:
			# The client's synchronous bot sims can starve ENet on the
			# slower peer and the host drops it. Pause driving and wait
			# for the seat-credential rejoin instead of failing.
			print("CHAOS_REJOIN host guest dropped at rev=%d; waiting for rejoin" % int(game.state.get("revision", -1)))
			if not await wait_for(func(): return game.guest_id != 0, "guest rejoins after drop", 180.0, true):
				_fail("Guest never rejoined during host chaos drive (rev=%d)" % int(game.state.get("revision", -1)))
				return false
			print("CHAOS_REJOIN host guest rejoined at rev=%d" % int(game.state.get("revision", -1)))
			prev = _prev_summary(game.state)
		if acted_steps > max_steps:
			_fail("Exceeded max-steps %d without completion (rev=%d phase=%s)" % [max_steps, int(game.state.revision), str(game.state.get("phase", ""))])
			return false
		# Absorb client-acted revisions into the oracle baseline so the
		# per-step check compares consecutive revisions (as in the
		# single-process soak runner), not across the opponent's turn.
		if int(game.state.get("revision", -1)) != int(prev.get("revision", -2)):
			prev = _prev_summary(game.state)
		var actor := Combat.actor(game.state)
		if actor == 1:
			var res: Dictionary = bot.step(game.state, 1, Callable(game, "_d6"))
			if bool(res.get("acted", false)):
				acted_steps += 1
				stall = 0
				var violations: Array = Oracle.check(prev, game.state, res.get("command", {}), {"error": ""})
				if not violations.is_empty():
					oracle_violations += violations.size()
					_fail("Oracle violations after host step %d: %s" % [acted_steps, str(violations)])
					return false
				prev = _prev_summary(game.state)
				game._broadcast()
				if acted_steps % 100 == 0:
					print("CHAOS_PROGRESS host steps=%d rev=%d phase=%s round=%d" % [acted_steps, int(game.state.get("revision", 0)), str(game.state.get("phase", "")), int(game.state.get("round", 1))])
			else:
				stall += 1
				if stall > 20:
					_fail("Host Chaos bot stalled: %s" % str(res.get("error", "")))
					return false
				await create_timer(0.1).timeout
		else:
			await create_timer(0.05).timeout
	return true


func _drive_client() -> bool:
	var stall := 0
	while not _finished():
		if game.mode != "client":
			# Dropped (typically ENet starvation while this peer's
			# synchronous bot sim blocks the frame loop): rejoin with the
			# saved seat credential and resume from the host snapshot.
			print("CHAOS_REJOIN client dropped at rev=%d; rejoining" % int(game.state.get("revision", -1)))
			var rejoined := false
			for _try in range(8):
				game._join()
				if await wait_for(func(): return game.mode == "client" and game.status.text == "State synchronized with host.", "client rejoin sync", 45.0, true):
					rejoined = true
					break
				await create_timer(2.0).timeout
			if not rejoined:
				_fail("Client never rejoined during chaos drive")
				return false
			print("CHAOS_REJOIN client rejoined at rev=%d" % int(game.state.get("revision", -1)))
		if acted_steps > max_steps:
			_fail("Exceeded max-steps %d without completion (rev=%d phase=%s)" % [max_steps, int(game.state.revision), str(game.state.get("phase", ""))])
			return false
		var actor := Combat.actor(game.state)
		if actor == 2 and game.mode == "client":
			var rev_before := int(game.state.get("revision", -1))
			var sim_state: Dictionary = game.state.duplicate(true)
			var sim_rng := RandomNumberGenerator.new()
			sim_rng.seed = match_seed * 1000003 + rev_before * 131 + acted_steps
			var roller := func() -> int: return sim_rng.randi_range(1, 6)
			var res: Dictionary = bot.step(sim_state, 2, roller)
			if bool(res.get("acted", false)):
				var command: Dictionary = (res.get("command", {}) as Dictionary).duplicate(true)
				command["revision"] = rev_before
				var env := CommandEnvelope.create(2, rev_before, command, "chaos-%d-%d" % [match_seed, rev_before])
				game.network_extensions.request_command_envelope.rpc_id(1, env)
				var duplicated := false
				if duplicate_rate > 0.0 and dup_rng.randf() < duplicate_rate:
					duplicated = true
					game.network_extensions.request_command_envelope.rpc_id(1, env)
				var advanced := await wait_for(func(): return int(game.state.get("revision", -1)) > rev_before, "host applies client chaos command", 90.0 if cross_machine_test else 45.0, true)
				if not advanced:
					rejected_steps += 1
					stall += 1
					if stall > 10:
						_fail("Client chaos commands repeatedly rejected (last kind=%s tag=%s)" % [str(command.get("kind", "")), str(res.get("tag", ""))])
						return false
					continue
				stall = 0
				acted_steps += 1
				if acted_steps % 100 == 0:
					print("CHAOS_PROGRESS client steps=%d rev=%d phase=%s round=%d" % [acted_steps, int(game.state.get("revision", 0)), str(game.state.get("phase", "")), int(game.state.get("round", 1))])
				if duplicated:
					# The host bot legitimately advances revision on its own
					# turns, so duplicate suppression is only observable
					# while the actor remains the client: the replayed
					# envelope must not advance revision again.
					if Combat.actor(game.state) == 2:
						duplicate_sends += 1
						var rev_after := int(game.state.get("revision", -1))
						await create_timer(0.5).timeout
						if int(game.state.get("revision", -1)) != rev_after:
							_fail("Duplicated envelope advanced revision extra (%d -> %d)" % [rev_after, int(game.state.get("revision", -1))])
							return false
			else:
				stall += 1
				if stall > 20:
					_fail("Client Chaos bot stalled on synchronized state: %s" % str(res.get("error", "")))
					return false
				await create_timer(0.1).timeout
		else:
			await create_timer(0.05).timeout
	return true


# --------------------------------------------------------------- roles
func _run_host() -> void:
	_configure_game()
	game._host()
	if game.mode != "host":
		_fail("Host failed to start: %s" % game.status.text)
		await _finish(1)
		return
	if not await wait_for(func(): return game.guest_id != 0, "guest connection", 180.0):
		await _finish(1)
		return
	var catalog = ArmyCatalog.new()
	var cat_err := catalog.select_edition("11e")
	if not cat_err.is_empty():
		_fail("Catalog open failed: %s" % cat_err)
		catalog.free()
		await _finish(1)
		return
	var sel_a := _selection_for(catalog, faction_a, _detachment_for(faction_a))
	var sel_b := _selection_for(catalog, faction_b, _detachment_for(faction_b))
	catalog.free()
	if sel_a.has("error") or sel_b.has("error"):
		_fail("Selection failed: A=%s B=%s" % [str(sel_a.get("error", "")), str(sel_b.get("error", ""))])
		await _finish(1)
		return
	print("LAN CHAOS SOAK SELECTIONS: A=%s B=%s" % [str(sel_a.get("entries", [])), str(sel_b.get("entries", []))])
	# Normalize through gameplay_roster exactly like the saved-army
	# admission flow: _broadcast re-applies it to saved_army_setup, and the
	# client's from_setup() rebuild must resolve identically (Necron
	# loadout fields change pack_hash resolution otherwise).
	game.pending_armies = {1: game._gameplay_roster(sel_a), 2: game._gameplay_roster(sel_b)}
	game.pending_army_declarations = {}
	game._try_saved_armies()
	if game.state.has("saved_army_setup"):
		var rebuilt: Dictionary = game.PreparedTraining.from_setup(game.state.saved_army_setup)
		print("CHAOS_PACK candidate=%s rebuilt=%s rebuilt_error=%s" % [str(game.state.get("pack_hash", "")), str(rebuilt.get("pack_hash", "")), str(rebuilt.get("error", ""))])
	if not await wait_for(func(): return game.state.get("phase", "") == "deployment", "both lists admitted", 60.0):
		await _finish(1)
		return
	start_revision = int(game.state.get("revision", 0))
	bot = _make_bot(1)
	if not await _drive_host():
		await _finish(1)
		return
	checkpoint_barrier.expect("chaos-done", game.state)
	if not await wait_for(func(): return checkpoint_barrier.arrived, "client confirms final chaos state", 120.0):
		await _finish(1)
		return
	var final_hash := CheckpointBarrier.digest(game.state)
	checkpoint_barrier.release_guest()
	await create_timer(1.0).timeout
	print("CHAOS_SOAK_RESULT: steps=%d revision=%d oracle_violations=%d rejected=%d duplicates=%d" % [acted_steps, int(game.state.get("revision", 0)), oracle_violations, rejected_steps, duplicate_sends])
	print("LAN CHAOS SOAK HOST: PASS; %s vs %s seed=%d" % [faction_a, faction_b, match_seed])
	print("FINAL STATE SHA-256 (canonical): %s" % final_hash)
	await _finish(0 if failures == 0 else 1)


func _run_client() -> void:
	_configure_game()
	var joined := false
	for _attempt in range(12 if cross_machine_test else 4):
		game._join()
		if await wait_for(func(): return game.mode == "client" and game.status.text == "State synchronized with host.", "client initial sync", 45.0):
			joined = true
			break
		await create_timer(2.0).timeout
	if not joined:
		_fail("Client failed to join host: %s" % game.status.text)
		await _finish(1)
		return
	if not await wait_for(func(): return game.state.get("phase", "") == "deployment", "client enters deployment", 90.0):
		await _finish(1)
		return
	start_revision = int(game.state.get("revision", 0))
	bot = _make_bot(2)
	if not await _drive_client():
		await _finish(1)
		return
	checkpoint_barrier.arrive("chaos-done", game.state)
	if not await wait_for(func(): return checkpoint_barrier.released == "chaos-done", "host releases chaos checkpoint", 120.0):
		await _finish(1)
		return
	var final_hash := CheckpointBarrier.digest(game.state)
	print("CHAOS_SOAK_RESULT: steps=%d revision=%d oracle_violations=0 rejected=%d duplicates=%d" % [acted_steps, int(game.state.get("revision", 0)), rejected_steps, duplicate_sends])
	print("LAN CHAOS SOAK CLIENT: PASS; %s vs %s seed=%d" % [faction_a, faction_b, match_seed])
	print("FINAL STATE SHA-256 (canonical): %s" % final_hash)
	await _finish(0 if failures == 0 else 1)


func run() -> void:
	cross_machine_test = "--cross-machine-test" in OS.get_cmdline_user_args()
	faction_a = _arg_value("--faction-a=", faction_a)
	faction_b = _arg_value("--faction-b=", faction_b)
	var seed_raw := _arg_value("--seed=", str(match_seed))
	match_seed = int(seed_raw) if seed_raw.is_valid_int() else match_seed
	var steps_raw := _arg_value("--max-steps=", str(max_steps))
	max_steps = int(steps_raw) if steps_raw.is_valid_int() else max_steps
	var dup_raw := _arg_value("--duplicate-envelope-rate=", "0")
	duplicate_rate = clampf(float(dup_raw), 0.0, 1.0) if dup_raw.is_valid_float() else 0.0
	dup_rng.seed = match_seed ^ 0x5eed
	print("LAN CHAOS SOAK CONFIG: role=%s %s vs %s seed=%d max_steps=%d dup_rate=%.2f cross=%s" % [
		"host" if "--host-test" in OS.get_cmdline_user_args() else "client",
		faction_a, faction_b, match_seed, max_steps, duplicate_rate, str(cross_machine_test)])
	if "--host-test" in OS.get_cmdline_user_args():
		role = "host"
		await _run_host()
		return
	role = "client"
	await _run_client()
