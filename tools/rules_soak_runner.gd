extends SceneTree
## Headless batch soak worker (Tool 1). Invoked by tools/run_rules_soak.py:
##   godot --headless --path . --script res://tools/rules_soak_runner.gd -- \
##       --job <job.json> --out <results.json>
## Job JSON: {"matches": [{match_id, seed, faction_a, detachment_a, faction_b,
##   detachment_b, bot_a, bot_b, determinism_check, max_steps}], "failures_dir": abs}
## Also supports `--list-catalog <path>` emitting {faction: [detachments]}.
## Each match is built through PreparedTraining (training rosters, not
## checked-roster legality certification), stepped by SoloAi/ChaosAi through
## MatchCommandService, oracle-checked after every acted step, optionally
## determinism-branched at a checkpoint, and journal-recorded so failures
## export a real `.otreplay` via MatchReplay.

const Combat = preload("res://scripts/edition_11/combat_scenario.gd")
const PreparedTraining = preload("res://scripts/edition_11/prepared_training.gd")
const FactionRegistry = preload("res://scripts/edition_11/faction_registry.gd")
const DetachmentCatalog = preload("res://scripts/edition_11/detachment_catalog.gd")
const SoloAi = preload("res://scripts/ai/solo_ai_controller.gd")
const ChaosAi = preload("res://scripts/ai/chaos_ai_controller.gd")
const Oracle = preload("res://scripts/edition_11/rules_invariant_oracle.gd")
const Determinism = preload("res://scripts/edition_11/determinism_checker.gd")
const MatchReplay = preload("res://scripts/match_replay.gd")
const JournalScript = preload("res://scripts/match_journal.gd")
const CatalogScript = preload("res://scripts/implemented_army_catalog.gd")

const DETERMINISM_STEP := 30
const DETERMINISM_BRANCH_STEPS := 8


func _initialize() -> void:
	call_deferred("run")


func _user_args() -> Dictionary:
	var out: Dictionary = {}
	var args := OS.get_cmdline_user_args()
	var i := 0
	while i < args.size():
		var a := str(args[i])
		if a.begins_with("--") and i + 1 < args.size():
			out[a.trim_prefix("--")] = str(args[i + 1])
			i += 2
		else:
			i += 1
	return out


func _read_json(path: String) -> Dictionary:
	var text := FileAccess.get_file_as_string(path)
	if text.is_empty():
		return {"error": "could not read " + path}
	var parsed: Variant = JSON.parse_string(text)
	if not parsed is Dictionary:
		return {"error": "invalid JSON in " + path}
	return parsed


func _write_json(path: String, payload: Dictionary) -> String:
	var dir := ProjectSettings.globalize_path(path.get_base_dir())
	var err := DirAccess.make_dir_recursive_absolute(dir)
	if err != OK:
		return error_string(err)
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return error_string(FileAccess.get_open_error())
	f.store_string(JSON.stringify(payload, "\t"))
	f.close()
	return ""


func run() -> void:
	var args := _user_args()
	if args.has("list-catalog"):
		var catalog := catalog_dump()
		var werr := _write_json(str(args["list-catalog"]), catalog)
		if not werr.is_empty():
			push_error("list-catalog write failed: " + werr)
			quit(2)
			return
		quit(0)
		return
	var job: Dictionary = _read_json(str(args.get("job", "")))
	if job.has("error"):
		push_error("soak runner: " + str(job.error))
		quit(2)
		return
	var catalog_node = CatalogScript.new()
	catalog_node.select_edition("11e")
	var results: Array = []
	for spec_var: Variant in job.get("matches", []):
		var spec: Dictionary = spec_var
		var result := _run_match(spec, catalog_node, str(job.get("failures_dir", "")))
		results.append(result)
		print("soak %s: %s steps=%d" % [str(result.get("match_id", "?")), str(result.get("status", "?")), int(result.get("steps", 0))])
	var out_path := str(args.get("out", ""))
	var werr2 := _write_json(out_path, {"matches": results})
	if not werr2.is_empty():
		push_error("soak results write failed: " + werr2)
		quit(2)
		return
	quit(0)


static func catalog_dump() -> Dictionary:
	var factions: Dictionary = {}
	for faction: String in FactionRegistry.faction_names():
		var ids: Array[String] = []
		for rec: Dictionary in DetachmentCatalog.supported_for_faction(faction):
			var det_id := str(rec.get("id", rec.get("detachment_id", "")))
			if not det_id.is_empty() and det_id not in ids:
				ids.append(det_id)
		if ids.is_empty():
			var fallback := FactionRegistry.default_detachment(faction)
			if not fallback.is_empty():
				ids.append(fallback)
		factions[faction] = ids
	return {"factions": factions}


func _make_bot(mode: String, seed: int, player: int) -> RefCounted:
	if mode == "chaos":
		var bot = ChaosAi.new()
		bot.configure(seed * 31 + player * 7919 + 17)
		return bot
	return SoloAi.new()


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
		candidates.append({
			"definition_id": str(unit.get("id", "")),
			"models": int(cheapest.get("models", 1)),
			"copies": 1,
			"cost": int(cheapest.get("cost", 0)),
			"battleline": kws.has("BATTLELINE") or str(unit.get("role", "")) == "Battleline",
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
		var cand: Dictionary = cand_var
		if total + int(cand.cost) > 1000:
			continue
		var trial_meta := accepted_meta.duplicate(true)
		trial_meta.append({"models": int(cand.models), "radius": float(cand.radius)})
		if _formations_overlap(trial_meta):
			continue
		var trial := entries.duplicate(true)
		trial.append({"definition_id": cand.definition_id, "models": cand.models, "copies": 1})
		var selection := {"schema_version": 2, "faction": faction, "category": "incursion", "points_limit": 1000, "entries": trial}
		var context := {"marine_detachment": detachment if faction == "Space Marines" else "", "detachment_id": detachment}
		var report: Dictionary = PreparedTraining.Training.admit(selection, context, true)
		if str(report.get("error", "")).is_empty():
			entries = trial
			accepted_meta = trial_meta
			total += int(cand.cost)
	if entries.is_empty():
		return {"error": "no admissible training entries for faction %s" % faction}
	return {"schema_version": 2, "faction": faction, "category": "incursion", "points_limit": 1000, "entries": entries}


func _base_radius(faction: String, definition_id: String) -> float:
	var resolved: Dictionary = PreparedTraining.Training.Capabilities.resolve(faction, definition_id, faction != "Necrons")
	var unit: Variant = resolved.get("unit", null)
	if unit is Dictionary:
		var base: Variant = unit.get("base", null)
		if base is Dictionary and base.has("radius_inches"):
			return float(base.radius_inches)
	return 0.63


## Mirrors PreparedTraining._materialize_mixed placement (line ~872): squads
## are centered 7" apart on the owner's edge column. Returns true when any
## two predicted model bases would overlap.
func _formations_overlap(meta_entries: Array) -> bool:
	var placed: Array = []
	var count := meta_entries.size()
	for idx: int in range(count):
		var meta: Dictionary = meta_entries[idx]
		var models := int(meta.get("models", 1))
		var radius := float(meta.get("radius", 0.63))
		var spacing := maxf(1.3, radius * 2.0 + 0.1)
		var rows := 3 if models == 5 else 5
		for model: int in range(models):
			var pos := Vector2(
				-12.0 - floori(float(model) / float(rows)) * spacing,
				(float(model % rows) - float(rows - 1) / 2.0) * spacing + (float(idx) - float(count - 1) / 2.0) * 7.0)
			for other_var: Variant in placed:
				var other: Dictionary = other_var
				if pos.distance_to(other.pos) < radius + float(other.radius) + 0.05:
					return true
			placed.append({"pos": pos, "radius": radius})
	return false


func _options_for(spec: Dictionary) -> Dictionary:
	var fa := str(spec.get("faction_a", ""))
	var fb := str(spec.get("faction_b", ""))
	var da := str(spec.get("detachment_a", ""))
	var db := str(spec.get("detachment_b", ""))
	var opts: Dictionary = {"manual_allocation": false, "unit_abilities": true, "core_stratagems": true}
	var marine := fa == "Space Marines" or fb == "Space Marines"
	if marine:
		opts["combat_doctrines"] = true
		opts["marine_detachments"] = {1: da if fa == "Space Marines" else "none", 2: db if fb == "Space Marines" else "none"}
	if fa == "Necrons" or fb == "Necrons":
		opts["reanimation_protocols"] = true
		var nec_det := da if fa == "Necrons" else db
		opts["awakened_dynasty"] = nec_det != "canoptek-court"
	for pair: Array in [[fa, da], [fb, db]]:
		var key := FactionRegistry.detachment_option_key(str(pair[0]))
		if not key.is_empty():
			opts[key] = str(pair[1])
	return opts


func _run_match(spec: Dictionary, catalog_node, failures_dir: String) -> Dictionary:
	var match_id := str(spec.get("match_id", "match"))
	var seed := int(spec.get("seed", 1))
	var result: Dictionary = {
		"match_id": match_id, "seed": seed,
		"faction_a": str(spec.get("faction_a", "")), "faction_b": str(spec.get("faction_b", "")),
		"detachment_a": str(spec.get("detachment_a", "")), "detachment_b": str(spec.get("detachment_b", "")),
		"bot_a": str(spec.get("bot_a", "heuristic")), "bot_b": str(spec.get("bot_b", "heuristic")),
		"status": "setup_error", "steps": 0, "winner": 0, "round": 0,
		"illegal_attempts": 0, "illegal_commands": 0,
		"command_kinds": {}, "phases": {}, "triggered_capabilities": [],
		"admitted_capabilities": [], "interactive_capabilities": [], "passive_capabilities": [],
		"violations": [], "determinism": {}, "error": "", "repro_path": "", "final_hash": "",
	}
	var sel_a := _selection_for(catalog_node, result.faction_a, result.detachment_a)
	var sel_b := _selection_for(catalog_node, result.faction_b, result.detachment_b)
	if sel_a.has("error") or sel_b.has("error"):
		result.error = str(sel_a.get("error", sel_b.get("error", "")))
		return result
	var state := PreparedTraining.initial_state(_options_for(spec), {1: sel_a, 2: sel_b})
	if state.has("error"):
		result.error = str(state.error)
		return result
	# NOTE: PreparedTraining materializes squads on a fixed 7" grid; entry
	# selection in _selection_for already rejects combinations whose predicted
	# formations would overlap, so deployment starts from legal previews.
	var journal = JournalScript.new()
	journal.reset(state)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var dice_log: Array[int] = []
	var roller := func() -> int:
		var v := rng.randi_range(1, 6)
		dice_log.append(v)
		return v
	var bots := {1: _make_bot(result.bot_a, seed, 1), 2: _make_bot(result.bot_b, seed, 2)}
	var max_steps := int(spec.get("max_steps", 1500))
	var det_wanted := bool(spec.get("determinism_check", false))
	var det_done := false
	var det_result: Dictionary = {}
	var history: Array = []
	var triggered: Dictionary = {}
	var prev_summary := _prev_summary(state)
	var steps := 0
	var status := "max_steps"
	var violations: Array[String] = []
	while steps < max_steps:
		if int(state.get("test_winner", 0)) != 0 or int(state.get("round", 1)) > 5:
			status = "pass"
			break
		var actor := Combat.actor(state)
		if actor not in [1, 2]:
			status = "stall"
			result.error = "no valid match actor (%d)" % actor
			break
		if det_wanted and not det_done and steps >= DETERMINISM_STEP:
			det_done = true
			det_result = _determinism_checkpoint(state, spec, int(rng.state))
			result.determinism = det_result
			if not str(det_result.get("error", "")).is_empty():
				status = "determinism_error"
				result.error = str(det_result.error)
				break
		var bot: RefCounted = bots[actor]
		var uses_before := _uses_size(state)
		dice_log.clear()
		var step_res: Dictionary = bot.step(state, actor, roller)
		steps += 1
		if not bool(step_res.get("acted", false)):
			status = "stall"
			result.error = str(step_res.get("error", ""))
			break
		var command: Dictionary = step_res.get("command", {})
		var kind := str(command.get("kind", "unknown"))
		result.command_kinds[kind] = int(result.command_kinds.get(kind, 0)) + 1
		var phase_now := str(state.get("phase", ""))
		result.phases[phase_now] = int(result.phases.get(phase_now, 0)) + 1
		for use_name: String in _new_uses(state, uses_before):
			triggered[use_name] = true
		history.append({"step": steps, "player": actor, "kind": kind, "tag": str(step_res.get("tag", "")), "revision": int(state.get("revision", 0)), "phase": phase_now, "round": int(state.get("round", 1))})
		violations = Oracle.check(prev_summary, state, command, {"error": ""})
		prev_summary = _prev_summary(state)
		journal.append(state, dice_log.duplicate(), kind)
		if not violations.is_empty():
			status = "invariant_violation"
			break
	if status == "max_steps" and (int(state.get("test_winner", 0)) != 0 or int(state.get("round", 1)) > 5):
		status = "pass"
	result.status = status
	result.steps = steps
	result.winner = int(state.get("test_winner", 0))
	result.round = int(state.get("round", 1))
	result.violations = violations
	result.triggered_capabilities = triggered.keys()
	# Coverage tiers (Milestone B): admitted = registry capabilities enabled
	# for this match; interactive = fired through FactionInteractiveActions;
	# passive = triggered by hooks/uses without an interactive activation.
	var admitted: Dictionary = state.get("capabilities", {}) if state.get("capabilities", {}) is Dictionary else {}
	result.admitted_capabilities = admitted.keys()
	var activations: Dictionary = state.get("capability_activations", {}) if state.get("capability_activations", {}) is Dictionary else {}
	result.interactive_capabilities = activations.keys()
	var passive: Array = []
	for cap_name: String in triggered.keys():
		if not activations.has(cap_name):
			passive.append(cap_name)
	result.passive_capabilities = passive
	result.final_hash = Determinism.canonical_hash(state)
	for p: int in [1, 2]:
		var b: RefCounted = bots[p]
		result.illegal_attempts += int(b.get("illegal_attempts") if b.get("illegal_attempts") != null else 0)
		result.illegal_commands += int(b.get("illegal_commands") if b.get("illegal_commands") != null else 0)
	if not det_wanted:
		result.determinism = {"enabled": false}
	elif result.determinism.is_empty():
		result.determinism = {"enabled": true, "completed": false}
	if status != "pass":
		result.repro_path = _write_failure_bundle(spec, result, history, journal, failures_dir, status)
	return result


func _prev_summary(state: Dictionary) -> Dictionary:
	return {
		"revision": int(state.get("revision", 0)),
		"cp": (state.get("cp", {}) as Dictionary).duplicate(true),
		"round": int(state.get("round", 1)),
		"turn": int(state.get("turn", 1)),
		"phase": str(state.get("phase", "")),
	}


func _uses_size(state: Dictionary) -> int:
	var s: Variant = state.get("stratagems", null)
	if s is Dictionary and s.get("uses") is Array:
		return (s.uses as Array).size()
	return 0


func _new_uses(state: Dictionary, before: int) -> Array[String]:
	var out: Array[String] = []
	var s: Variant = state.get("stratagems", null)
	if s is Dictionary and s.get("uses") is Array:
		var uses: Array = s.uses
		for i: int in range(mini(before, uses.size()), uses.size()):
			if uses[i] is Dictionary:
				var n := str(uses[i].get("stratagem", ""))
				if not n.is_empty():
					out.append(n)
	return out


func _determinism_checkpoint(state: Dictionary, spec: Dictionary, rng_state: int) -> Dictionary:
	var out: Dictionary = {"enabled": true, "completed": false, "error": "", "roundtrip_equal": false, "branch_equal": false, "divergence": ""}
	var rt := Determinism.roundtrip(state.duplicate(true), rng_state)
	if not str(rt.get("error", "")).is_empty():
		out.error = str(rt.error)
		return out
	var rt_state: Dictionary = rt.state
	out.hash_before = Determinism.canonical_hash(state)
	out.hash_roundtrip = Determinism.canonical_hash(rt_state)
	out.roundtrip_equal = out.hash_before == out.hash_roundtrip
	if not bool(out.roundtrip_equal):
		out.divergence = Determinism.first_divergence(state, rt_state)
		out.error = "save/load round-trip diverged at " + str(out.divergence)
		return out
	var branch_a := _run_branch(state.duplicate(true), spec, rng_state)
	var branch_b := _run_branch(rt_state, spec, rng_state)
	out.branch_hash_a = str(branch_a.get("hash", ""))
	out.branch_hash_b = str(branch_b.get("hash", ""))
	out.branch_steps_a = int(branch_a.get("steps", 0))
	out.branch_steps_b = int(branch_b.get("steps", 0))
	out.branch_equal = out.branch_hash_a == out.branch_hash_b
	out.completed = true
	if not bool(out.branch_equal):
		out.divergence = Determinism.first_divergence(branch_a.get("state", {}), branch_b.get("state", {}))
		out.error = "determinism branches diverged at " + str(out.divergence)
	return out


func _run_branch(state_in: Dictionary, spec: Dictionary, rng_state: int) -> Dictionary:
	var state := state_in
	var seed := int(spec.get("seed", 1))
	var rng := RandomNumberGenerator.new()
	rng.state = rng_state
	var roller := func() -> int: return rng.randi_range(1, 6)
	var bots := {1: _make_bot(str(spec.get("bot_a", "heuristic")), seed, 1), 2: _make_bot(str(spec.get("bot_b", "heuristic")), seed, 2)}
	var steps := 0
	for _i: int in range(DETERMINISM_BRANCH_STEPS):
		if int(state.get("test_winner", 0)) != 0 or int(state.get("round", 1)) > 5:
			break
		var actor := Combat.actor(state)
		if actor not in [1, 2]:
			break
		var res: Dictionary = bots[actor].step(state, actor, roller)
		if not bool(res.get("acted", false)):
			break
		steps += 1
	return {"state": state, "steps": steps, "hash": Determinism.canonical_hash(state)}


func _write_failure_bundle(spec: Dictionary, result: Dictionary, history: Array, journal: RefCounted, failures_dir: String, status: String) -> String:
	if failures_dir.is_empty():
		return ""
	var dir := failures_dir.path_join(str(result.get("match_id", "failure")))
	var derr := DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	if derr != OK:
		result.error = str(result.get("error", "")) + " (bundle dir failed)"
		return ""
	var repro: Dictionary = {
		"schema_version": 1,
		"match_id": str(result.get("match_id", "")),
		"status": status,
		"seed": int(result.get("seed", 0)),
		"faction_a": str(result.get("faction_a", "")), "faction_b": str(result.get("faction_b", "")),
		"detachment_a": str(result.get("detachment_a", "")), "detachment_b": str(result.get("detachment_b", "")),
		"bot_a": str(result.get("bot_a", "")), "bot_b": str(result.get("bot_b", "")),
		"determinism_check": bool(spec.get("determinism_check", false)),
		"max_steps": int(spec.get("max_steps", 1500)),
		"steps": int(result.get("steps", 0)),
		"error": str(result.get("error", "")),
		"violations": result.get("violations", []),
		"determinism": result.get("determinism", {}),
		"final_hash": str(result.get("final_hash", "")),
		"command_history_tail": history.slice(maxi(0, history.size() - 500)),
		"otreplay_error": "",
	}
	var replay_path := dir.path_join("match.otreplay")
	var exported: Dictionary = MatchReplay.export_from_journal(journal, replay_path)
	if str(exported.get("error", "")).is_empty():
		repro["otreplay"] = "match.otreplay"
	else:
		repro["otreplay"] = ""
		repro["otreplay_error"] = str(exported.get("error", "unknown"))
	var repro_file := dir.path_join("repro.json")
	var werr := _write_json(repro_file, repro)
	if not werr.is_empty():
		return ""
	return repro_file
