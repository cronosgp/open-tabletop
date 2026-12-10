extends SceneTree
## Golden-master rules runner (industry item #3A).
##   godot --headless --path . --script res://tools/golden_master_runner.gd -- \
##       --job <job.json> --out <snapshots.json>
## Job JSON: {"matches": [{scenario_id, seed, faction_a, detachment_a,
##   faction_b, detachment_b, bot_a, bot_b, max_steps}]}
## Each scenario plays a fixed-seed bot-vs-bot match and records per-round
## snapshots (VP/score, CP, living models, sampled modifier-breakdown trace)
## plus the final DeterminismChecker canonical hash. tools/run_golden_masters.py
## diffs these against tests/golden/*.json baselines.

const Combat = preload("res://scripts/edition_11/combat_scenario.gd")
const PreparedTraining = preload("res://scripts/edition_11/prepared_training.gd")
const FactionRegistry = preload("res://scripts/edition_11/faction_registry.gd")
const SoloAi = preload("res://scripts/ai/solo_ai_controller.gd")
const ChaosAi = preload("res://scripts/ai/chaos_ai_controller.gd")
const Determinism = preload("res://scripts/edition_11/determinism_checker.gd")
const CatalogScript = preload("res://scripts/implemented_army_catalog.gd")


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
	var job: Dictionary = _read_json(str(args.get("job", "")))
	if job.has("error"):
		push_error("golden runner: " + str(job.error))
		quit(2)
		return
	var catalog_node = CatalogScript.new()
	catalog_node.select_edition("11e")
	var snapshots: Array = []
	for spec_var: Variant in job.get("matches", []):
		var spec: Dictionary = spec_var
		var snapshot := _run_scenario(spec, catalog_node)
		snapshots.append(snapshot)
		print("golden %s: %s steps=%d" % [str(snapshot.get("scenario_id", "?")), str(snapshot.get("status", "?")), int(snapshot.get("steps", 0))])
	var werr := _write_json(str(args.get("out", "")), {"scenarios": snapshots})
	if not werr.is_empty():
		push_error("golden write failed: " + werr)
		quit(2)
		return
	quit(0)


func _make_bot(mode: String, seed: int, player: int) -> RefCounted:
	if mode == "chaos":
		var bot = ChaosAi.new()
		bot.configure(seed * 31 + player * 7919 + 17)
		return bot
	return SoloAi.new()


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


func _options_for(spec: Dictionary) -> Dictionary:
	var fa := str(spec.get("faction_a", ""))
	var fb := str(spec.get("faction_b", ""))
	var da := str(spec.get("detachment_a", ""))
	var db := str(spec.get("detachment_b", ""))
	var opts: Dictionary = {"manual_allocation": false, "unit_abilities": true, "core_stratagems": true}
	if fa == "Space Marines" or fb == "Space Marines":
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


func _living_counts(state: Dictionary) -> Dictionary:
	var counts := {"1": 0, "2": 0}
	var squads: Dictionary = state.get("squads", {})
	var units: Dictionary = state.get("units", {})
	for unit_id: Variant in units:
		var unit: Variant = units[unit_id]
		if not unit is Dictionary or int(unit.get("wounds", 0)) <= 0:
			continue
		var squad_id := int(unit.get("squad", -1))
		if squads.has(squad_id) and squads[squad_id] is Dictionary:
			var owner := int(squads[squad_id].get("owner", 0))
			if counts.has(str(owner)):
				counts[str(owner)] = int(counts[str(owner)]) + 1
	return counts


func _breakdown_trace(state: Dictionary) -> Dictionary:
	var pending: Variant = state.get("pending_attack", {})
	if pending is Dictionary:
		var prepared: Variant = pending.get("prepared", {})
		if prepared is Dictionary:
			for batch: Variant in prepared.get("batches", []):
				if batch is Dictionary and batch.get("context", null) is Dictionary and batch["context"].has("modifier_breakdown"):
					return (batch["context"]["modifier_breakdown"] as Dictionary).duplicate(true)
	var last: Variant = state.get("last_attack", {})
	if last is Dictionary:
		for pool: Variant in last.get("pools", []):
			if pool is Dictionary and pool.has("hit_modifier"):
				return {"hit_modifier": pool["hit_modifier"], "wound_modifier": pool.get("wound_modifier", 0), "wound_target": pool.get("wound_target", 0), "weapon_name": str(pool.get("weapon_name", ""))}
	return {}


func _snapshot(state: Dictionary, label: String) -> Dictionary:
	var cp: Dictionary = {}
	var cp_state: Variant = state.get("cp", {})
	if cp_state is Dictionary:
		for key: Variant in cp_state:
			cp[str(key)] = int(cp_state[key])
	var score: Variant = state.get("score", state.get("vp", {}))
	return {
		"label": label,
		"round": int(state.get("round", 1)),
		"phase": str(state.get("phase", "")),
		"vp": score.duplicate(true) if score is Dictionary or score is Array else score,
		"cp": cp,
		"living": _living_counts(state),
		"hash": Determinism.canonical_hash(state),
		"breakdown_trace": _breakdown_trace(state),
	}


func _run_scenario(spec: Dictionary, catalog_node) -> Dictionary:
	var scenario_id := str(spec.get("scenario_id", "scenario"))
	var seed := int(spec.get("seed", 1))
	var result: Dictionary = {
		"scenario_id": scenario_id, "seed": seed,
		"faction_a": str(spec.get("faction_a", "")), "faction_b": str(spec.get("faction_b", "")),
		"detachment_a": str(spec.get("detachment_a", "")), "detachment_b": str(spec.get("detachment_b", "")),
		"bot_a": str(spec.get("bot_a", "heuristic")), "bot_b": str(spec.get("bot_b", "heuristic")),
		"status": "setup_error", "steps": 0, "winner": 0, "rounds": [],
		"error": "", "final_hash": "",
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
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var roller := func() -> int: return rng.randi_range(1, 6)
	var bots := {1: _make_bot(result.bot_a, seed, 1), 2: _make_bot(result.bot_b, seed, 2)}
	var max_steps := int(spec.get("max_steps", 1500))
	var steps := 0
	var status := "max_steps"
	var snapshots: Array = [_snapshot(state, "initial")]
	var last_round := int(state.get("round", 1))
	while steps < max_steps:
		if int(state.get("test_winner", 0)) != 0 or int(state.get("round", 1)) > 5:
			status = "pass"
			break
		var actor := Combat.actor(state)
		if actor not in [1, 2]:
			status = "stall"
			result.error = "no valid match actor (%d)" % actor
			break
		var step_res: Dictionary = bots[actor].step(state, actor, roller)
		steps += 1
		if not bool(step_res.get("acted", false)):
			status = "stall"
			result.error = str(step_res.get("error", ""))
			break
		var round_now := int(state.get("round", 1))
		if round_now != last_round:
			snapshots.append(_snapshot(state, "round-%d" % round_now))
			last_round = round_now
	if status == "max_steps" and (int(state.get("test_winner", 0)) != 0 or int(state.get("round", 1)) > 5):
		status = "pass"
	snapshots.append(_snapshot(state, "final"))
	result.status = status
	result.steps = steps
	result.winner = int(state.get("test_winner", 0))
	result.rounds = snapshots
	result.final_hash = Determinism.canonical_hash(state)
	return result
