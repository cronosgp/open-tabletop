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
const ClassicFormations = preload("res://scripts/edition_11/classic_formations.gd")
const AttackPlan = preload("res://scripts/edition_11/attack_plan.gd")
const ChapterRules = preload("res://scripts/edition_11/chapter_rules.gd")
const MarineProfiles = preload("res://scripts/edition_11/current_reference_marine_profiles.gd")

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


## Atomic results flush: write a `.tmp` sibling, then rename over the
## destination, so a killed worker never leaves a truncated results file.
func _flush_results(out_path: String, results: Array) -> String:
	if out_path.is_empty():
		return ""
	var tmp_path := out_path + ".tmp"
	var werr := _write_json(tmp_path, {"matches": results})
	if not werr.is_empty():
		return werr
	var rerr := DirAccess.rename_absolute(tmp_path, out_path)
	if rerr != OK:
		DirAccess.remove_absolute(out_path)
		rerr = DirAccess.rename_absolute(tmp_path, out_path)
	if rerr != OK:
		return error_string(rerr)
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
	var out_path := str(args.get("out", ""))
	for spec_var: Variant in job.get("matches", []):
		var spec: Dictionary = spec_var
		# Named before the match runs so a hard worker timeout identifies
		# the exact in-flight match from the streamed log alone.
		print("soak-start %s seed=%d %s/%s vs %s/%s" % [
			str(spec.get("match_id", "?")), int(spec.get("seed", 0)),
			str(spec.get("faction_a", "?")), str(spec.get("detachment_a", "?")),
			str(spec.get("faction_b", "?")), str(spec.get("detachment_b", "?"))])
		var result := _run_match(spec, catalog_node, str(job.get("failures_dir", "")))
		results.append(result)
		print("soak %s: %s steps=%d" % [str(result.get("match_id", "?")), str(result.get("status", "?")), int(result.get("steps", 0))])
		# Flush after every match: a hang in match N+1 keeps N results.
		var ferr := _flush_results(out_path, results)
		if not ferr.is_empty():
			push_error("soak incremental results write failed: " + ferr)
	var werr2 := _flush_results(out_path, results)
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


func _selection_for(catalog_node, faction: String, detachment: String, seed: int = 0, side: int = 1, roster_mode: String = "cheapest") -> Dictionary:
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
		# Space Marine chapter discipline: chapter-specific datasheets are
		# only fielded when the detachment requires that chapter (or when
		# no chapter has been accepted yet — mixing chapters is rejected
		# again in _try_accept), mirroring ChapterRules roster semantics.
		var unit_chapters: Array = MarineProfiles.chapter_keywords_for(kws) if faction == "Space Marines" else []
		if faction == "Space Marines" and not unit_chapters.is_empty():
			var required_chapter := ChapterRules.required_chapter_for_detachment(detachment)
			if not required_chapter.is_empty() and required_chapter not in unit_chapters:
				continue
		candidates.append({
			"definition_id": str(unit.get("id", "")),
			"models": int(cheapest.get("models", 1)),
			"copies": 1,
			"cost": int(cheapest.get("cost", 0)),
			"battleline": upper_kws.has("BATTLELINE") or str(unit.get("role", "")) == "Battleline",
			"chapter": str(unit_chapters[0]) if not unit_chapters.is_empty() else "",
			"aircraft": upper_kws.has("AIRCRAFT"),
			"keywords": upper_kws,
			"radius": _base_radius(faction, str(unit.get("id", ""))),
		})
	var entries: Array = []
	var accepted_meta: Array = []
	var total := 0
	if roster_mode == "diverse":
		var diverse := _diverse_entries(candidates, faction, detachment, seed, side)
		entries = diverse.get("entries", [])
		accepted_meta = diverse.get("meta", [])
		total = int(diverse.get("total", 0))
	if entries.is_empty():
		candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			if bool(a.battleline) != bool(b.battleline):
				return bool(a.battleline)
			return int(a.cost) < int(b.cost))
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


## Tries one candidate against the current trial entries (points, predicted
## formation overlap, training admission). Returns updated state on success.
func _try_accept(cand: Dictionary, entries: Array, accepted_meta: Array, total: int, faction: String, detachment: String) -> Dictionary:
	var out := {"ok": false, "entries": entries, "meta": accepted_meta, "total": total}
	if total + int(cand.cost) > 1000:
		return out
	# Never mix Space Marine chapters in one roster.
	var cand_chapter := str(cand.get("chapter", ""))
	if not cand_chapter.is_empty():
		for meta_var: Variant in accepted_meta:
			if meta_var is Dictionary:
				var accepted_chapter := str((meta_var as Dictionary).get("chapter", ""))
				if not accepted_chapter.is_empty() and accepted_chapter != cand_chapter:
					return out
	# Mandatory Aircraft reserves may not exceed half the points limit.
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


func _diverse_bucket(cand: Dictionary) -> String:
	var kws: Array = cand.get("keywords", [])
	if kws.has("FORTIFICATION"):
		return ""
	if kws.has("CHARACTER"):
		return "character"
	if kws.has("BATTLELINE") or kws.has("INFANTRY"):
		return "core"
	for specialty: String in ["VEHICLE", "MONSTER", "WALKER", "MOUNTED", "PSYKER"]:
		if kws.has(specialty):
			return "specialty"
	return ""


## Diverse roster: seeded Fisher-Yates shuffle of the faction catalog, then
## 1 CHARACTER + 1 BATTLELINE/INFANTRY + up to 2 specialty units under
## 1000 pts, topped up to 3 entries from the shuffled remainder. Empty
## result falls back to the cheapest selection in the caller.
func _diverse_entries(candidates: Array, faction: String, detachment: String, seed: int, side: int) -> Dictionary:
	var shuffled := candidates.duplicate()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed * 97 + side * 389
	for i: int in range(shuffled.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp: Variant = shuffled[i]
		shuffled[i] = shuffled[j]
		shuffled[j] = tmp
	var entries: Array = []
	var accepted_meta: Array = []
	var total := 0
	var chosen: Dictionary = {}
	var caps := {"character": 1, "core": 1, "specialty": 2}
	var counts := {"character": 0, "core": 0, "specialty": 0}
	for bucket: String in ["character", "core", "specialty"]:
		for cand_var: Variant in shuffled:
			if int(counts[bucket]) >= int(caps[bucket]):
				break
			var cand: Dictionary = cand_var
			var def_id := str(cand.definition_id)
			if chosen.has(def_id) or _diverse_bucket(cand) != bucket:
				continue
			var attempt := _try_accept(cand, entries, accepted_meta, total, faction, detachment)
			if bool(attempt.ok):
				entries = attempt.entries
				accepted_meta = attempt.meta
				total = int(attempt.total)
				chosen[def_id] = true
				counts[bucket] = int(counts[bucket]) + 1
	for cand_var2: Variant in shuffled:
		if entries.size() >= 3:
			break
		var cand2: Dictionary = cand_var2
		var def_id2 := str(cand2.definition_id)
		if chosen.has(def_id2):
			continue
		var attempt2 := _try_accept(cand2, entries, accepted_meta, total, faction, detachment)
		if bool(attempt2.ok):
			entries = attempt2.entries
			accepted_meta = attempt2.meta
			total = int(attempt2.total)
			chosen[def_id2] = true
	return {"entries": entries, "meta": accepted_meta, "total": total}


func _base_radius(faction: String, definition_id: String) -> float:
	var resolved: Dictionary = PreparedTraining.Training.Capabilities.resolve(faction, definition_id, faction != "Necrons")
	var unit: Variant = resolved.get("unit", null)
	if unit is Dictionary:
		var base: Variant = unit.get("base", null)
		if base is Dictionary and base.has("radius_inches"):
			return float(base.radius_inches)
	return 0.63


## Mirrors PreparedTraining._materialize_mixed placement: squads are
## centered 7" apart on the owner's edge column, formations centered on
## the models fielded. Returns true when any predicted model base would
## overlap or sit outside the battlefield bounds (+/-22.5 oracle limit).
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
		"battle_id": str(spec.get("battle_id", "")), "tier": str(spec.get("tier", "")),
		"terrain_layout": "", "board": "",
		"faction_a": str(spec.get("faction_a", "")), "faction_b": str(spec.get("faction_b", "")),
		"detachment_a": str(spec.get("detachment_a", "")), "detachment_b": str(spec.get("detachment_b", "")),
		"bot_a": str(spec.get("bot_a", "heuristic")), "bot_b": str(spec.get("bot_b", "heuristic")),
		"status": "setup_error", "steps": 0, "seconds": 0.0, "winner": 0, "round": 0,
		"illegal_attempts": 0, "illegal_commands": 0,
		"command_kinds": {}, "phases": {}, "triggered_capabilities": [],
		"admitted_capabilities": [], "interactive_capabilities": [], "passive_capabilities": [],
		"roster_mode": str(spec.get("roster_mode", "cheapest")),
		"rostered_datasheets": [], "rostered_datasheets_a": [], "rostered_datasheets_b": [],
		"interactive_action_counts": {}, "interactive_action_counts_a": {}, "interactive_action_counts_b": {},
		"modifier_sources": [],
		"violations": [], "determinism": {}, "error": "", "repro_path": "", "final_hash": "",
	}
	var roster_mode := str(spec.get("roster_mode", "cheapest"))
	var state: Dictionary = {}
	var battle_id := str(spec.get("battle_id", ""))
	if not battle_id.is_empty():
		var config: Dictionary = ClassicFormations.battle_launch_config(battle_id, bool(spec.get("swapped", false)))
		if not str(config.get("error", "")).is_empty():
			result.error = str(config.get("error", ""))
			return result
		var battle: Dictionary = config.get("battle", {}) if config.get("battle", {}) is Dictionary else {}
		result.tier = str(battle.get("tier", result.tier))
		result.terrain_layout = str(config.get("terrain_layout", ""))
		result.board = result.terrain_layout
		var formation_ids: Dictionary = config.get("formation_ids", {}) if config.get("formation_ids", {}) is Dictionary else {}
		var formation_a: Dictionary = ClassicFormations.formation_by_id(str(formation_ids.get(1, "")))
		var formation_b: Dictionary = ClassicFormations.formation_by_id(str(formation_ids.get(2, "")))
		result.faction_a = str(formation_a.get("faction", ""))
		result.faction_b = str(formation_b.get("faction", ""))
		result.detachment_a = str(formation_a.get("detachment_id", ""))
		result.detachment_b = str(formation_b.get("detachment_id", ""))
		var config_lists: Dictionary = config.get("lists", {}) if config.get("lists", {}) is Dictionary else {}
		for owner: int in [1, 2]:
			var owner_list: Dictionary = config_lists.get(owner, {}) if config_lists.get(owner, {}) is Dictionary else {}
			for entry_var: Variant in owner_list.get("entries", []):
				if entry_var is Dictionary:
					var unit_id := str((entry_var as Dictionary).get("unit_id", ""))
					if owner == 1:
						result.rostered_datasheets_a.append(unit_id)
					else:
						result.rostered_datasheets_b.append(unit_id)
		result.rostered_datasheets = (result.rostered_datasheets_a as Array) + (result.rostered_datasheets_b as Array)
		state = PreparedTraining.initial_state(config.get("options", {}), config.get("selections", {}))
		if state.has("error"):
			result.error = str(state.error)
			return result
	else:
		var sel_a := _selection_for(catalog_node, result.faction_a, result.detachment_a, seed, 1, roster_mode)
		var sel_b := _selection_for(catalog_node, result.faction_b, result.detachment_b, seed, 2, roster_mode)
		if sel_a.has("error") or sel_b.has("error"):
			result.error = str(sel_a.get("error", sel_b.get("error", "")))
			return result
		for entry_var2: Variant in sel_a.get("entries", []):
			if entry_var2 is Dictionary:
				result.rostered_datasheets_a.append(str((entry_var2 as Dictionary).get("definition_id", "")))
		for entry_var3: Variant in sel_b.get("entries", []):
			if entry_var3 is Dictionary:
				result.rostered_datasheets_b.append(str((entry_var3 as Dictionary).get("definition_id", "")))
		result.rostered_datasheets = (result.rostered_datasheets_a as Array) + (result.rostered_datasheets_b as Array)
		state = PreparedTraining.initial_state(_options_for(spec), {1: sel_a, 2: sel_b})
		if state.has("error"):
			result.error = str(state.error)
			return result
		result.terrain_layout = str(state.get("terrain", {}).get("id", ""))
		result.board = result.terrain_layout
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
	var max_match_seconds := int(spec.get("max_match_seconds", 180))
	var match_start_ms := Time.get_ticks_msec()
	var det_wanted := bool(spec.get("determinism_check", false))
	var det_done := false
	var det_result: Dictionary = {}
	var history: Array = []
	var triggered: Dictionary = {}
	AttackPlan.reset_modifier_source_telemetry()
	var side_activation_counts := {1: {}, 2: {}}
	var prev_summary := _prev_summary(state)
	var steps := 0
	var status := "max_steps"
	var violations: Array[String] = []
	while steps < max_steps:
		if max_match_seconds > 0 and Time.get_ticks_msec() - match_start_ms > max_match_seconds * 1000:
			status = "match_timeout"
			result.error = "match exceeded %ds wall clock at step %d" % [max_match_seconds, steps]
			break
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
			var telemetry_snapshot := AttackPlan.snapshot_modifier_source_telemetry()
			det_result = _determinism_checkpoint(state, spec, int(rng.state))
			AttackPlan.restore_modifier_source_telemetry(telemetry_snapshot)
			result.determinism = det_result
			if not str(det_result.get("error", "")).is_empty():
				status = "determinism_error"
				result.error = str(det_result.error)
				break
		var bot: RefCounted = bots[actor]
		var uses_before := _uses_size(state)
		var activations_before: Dictionary = (state.get("capability_activations", {}) as Dictionary).duplicate() \
			if state.get("capability_activations", null) is Dictionary else {}
		dice_log.clear()
		var step_res: Dictionary = bot.step(state, actor, roller)
		if state.get("capability_activations", null) is Dictionary:
			var activations_now: Dictionary = state.capability_activations
			var side_counts: Dictionary = side_activation_counts[actor]
			for action_id_var: Variant in activations_now.keys():
				var action_id := str(action_id_var)
				var delta := int(activations_now[action_id_var]) - int(activations_before.get(action_id_var, 0))
				if delta > 0:
					side_counts[action_id] = int(side_counts.get(action_id, 0)) + delta
			side_activation_counts[actor] = side_counts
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
	result.seconds = round(float(Time.get_ticks_msec() - match_start_ms) / 1000.0 * 10.0) / 10.0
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
	result.interactive_action_counts = activations.duplicate()
	result.interactive_action_counts_a = (side_activation_counts[1] as Dictionary).duplicate()
	result.interactive_action_counts_b = (side_activation_counts[2] as Dictionary).duplicate()
	result.modifier_sources = AttackPlan.modifier_source_telemetry()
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
	var bundle_name := str(result.get("match_id", "failure")).replace(":", "_").replace("/", "_").replace("\\", "_")
	var dir := failures_dir.path_join(bundle_name)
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
		"roster_mode": str(spec.get("roster_mode", "cheapest")),
		"battle_id": str(result.get("battle_id", "")),
		"tier": str(result.get("tier", "")),
		"terrain_layout": str(result.get("terrain_layout", "")),
		"swapped": bool(spec.get("swapped", false)),
		"rostered_datasheets": result.get("rostered_datasheets", []),
		"determinism_check": bool(spec.get("determinism_check", false)),
		"max_steps": int(spec.get("max_steps", 1500)),
		"max_match_seconds": int(spec.get("max_match_seconds", 180)),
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
