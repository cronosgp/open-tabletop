extends SceneTree
## Deterministic promotion of soak failure match-0036-seed1036
## (Imperial Agents vs Leagues of Votann, Round 4 Fight phase stall).
## Rebuilds the exact training roster/seed and drives both heuristic bots
## through MatchCommandService until completion, asserting no Fight-phase stall.

const Combat = preload("res://scripts/edition_11/combat_scenario.gd")
const PreparedTraining = preload("res://scripts/edition_11/prepared_training.gd")
const FactionRegistry = preload("res://scripts/edition_11/faction_registry.gd")
const SoloAi = preload("res://scripts/ai/solo_ai_controller.gd")
const CatalogScript = preload("res://scripts/implemented_army_catalog.gd")
const Determinism = preload("res://scripts/edition_11/determinism_checker.gd")

const SEED := 1036
const FACTION_A := "Imperial Agents"
const DETACHMENT_A := "ordo-xenos-alien-hunters"
const FACTION_B := "Leagues of Votann"
const DETACHMENT_B := "persecution-prospect"

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error("FAIL: " + message)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func _cheapest_selection(catalog_node, faction: String, detachment: String) -> Dictionary:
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
		var chapter := ""
		var chapter_module: Variant = load("res://scripts/edition_11/current_reference_marine_profiles.gd")
		if faction == "Space Marines" and chapter_module != null and chapter_module.has_method("chapter_keywords_for"):
			var chapters: Array = chapter_module.call("chapter_keywords_for", kws)
			if not chapters.is_empty():
				chapter = str(chapters[0])
		candidates.append({
			"definition_id": str(unit.get("id", "")),
			"models": int(cheapest.get("models", 1)),
			"cost": int(cheapest.get("cost", 0)),
			"battleline": upper_kws.has("BATTLELINE") or str(unit.get("role", "")) == "Battleline",
			"keywords": upper_kws,
			"chapter": chapter,
		})
	candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if bool(a.battleline) != bool(b.battleline):
			return bool(a.battleline)
		if int(a.cost) != int(b.cost):
			return int(a.cost) < int(b.cost)
		return str(a.definition_id) < str(b.definition_id)
	)
	var entries: Array = []
	var total := 0
	for cand_var: Variant in candidates:
		if entries.size() >= 3:
			break
		var cand: Dictionary = cand_var
		if total + int(cand.cost) > 1000:
			continue
		var trial := entries.duplicate(true)
		trial.append({"definition_id": str(cand.definition_id), "models": int(cand.models), "copies": 1})
		var selection := {"schema_version": 2, "faction": faction, "category": "incursion", "points_limit": 1000, "entries": trial}
		var context := {"marine_detachment": detachment if faction == "Space Marines" else "", "detachment_id": detachment}
		var report: Dictionary = PreparedTraining.Training.admit(selection, context, true)
		if str(report.get("error", "")).is_empty():
			entries = trial
			total += int(cand.cost)
	if entries.is_empty():
		return {"error": "no admissible training entries for faction %s" % faction}
	return {"schema_version": 2, "faction": faction, "category": "incursion", "points_limit": 1000, "entries": entries}

func _options_for() -> Dictionary:
	var opts: Dictionary = {"manual_allocation": false, "unit_abilities": true, "core_stratagems": true}
	for pair: Array in [[FACTION_A, DETACHMENT_A], [FACTION_B, DETACHMENT_B]]:
		var key := FactionRegistry.detachment_option_key(str(pair[0]))
		if not key.is_empty():
			opts[key] = str(pair[1])
	return opts

func run() -> void:
	var catalog_node = CatalogScript.new()
	catalog_node.select_edition("11e")
	var sel_a := _cheapest_selection(catalog_node, FACTION_A, DETACHMENT_A)
	var sel_b := _cheapest_selection(catalog_node, FACTION_B, DETACHMENT_B)
	check(not sel_a.has("error") and not sel_b.has("error"), "Selections build for match-0036")
	if sel_a.has("error") or sel_b.has("error"):
		catalog_node.free()
		_finish()
		return
	var datasheets_a: Array[String] = []
	for entry_a: Dictionary in sel_a.entries:
		datasheets_a.append(str(entry_a.definition_id))
	var datasheets_b: Array[String] = []
	for entry_b: Dictionary in sel_b.entries:
		datasheets_b.append(str(entry_b.definition_id))
	check(datasheets_a.has("40kdc:11e:imperial-agents:vigilant-squad") and datasheets_b.has("40kdc:11e:leagues-of-votann:hearthkyn-warriors"), "Cheapest roster matches the retained match-0036 datasheets")
	var state := PreparedTraining.initial_state(_options_for(), {1: sel_a, 2: sel_b})
	catalog_node.free()
	check(not state.has("error"), "PreparedTraining builds match-0036 state: %s" % str(state.get("error", "")))
	if state.has("error"):
		_finish()
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	var roller := func() -> int: return rng.randi_range(1, 6)
	var bots := {1: SoloAi.new(), 2: SoloAi.new()}
	var steps := 0
	var failure := ""
	var saw_fight_round_four := false
	while steps < 1500:
		if int(state.get("test_winner", 0)) != 0 or int(state.get("round", 1)) > 5:
			break
		if str(state.get("phase", "")) == "fight" and int(state.get("round", 1)) >= 4:
			saw_fight_round_four = true
		var actor := Combat.actor(state)
		if actor not in [1, 2]:
			failure = "no valid actor at step %d" % steps
			break
		var bot: RefCounted = bots[actor]
		var step_result: Dictionary = bot.step(state, actor, roller)
		steps += 1
		if not bool(step_result.get("acted", false)):
			failure = str(step_result.get("error", "stalled without an error"))
			break
	check(failure.is_empty(), "match-0036 completes without a Fight-phase heuristic stall (step %d): %s" % [steps, failure])
	check(steps > 215 and int(state.get("round", 1)) > 4 or int(state.get("test_winner", 0)) != 0, "match-0036 advances past the previously stalled step 215 into later rounds/finish")
	check(saw_fight_round_four or int(state.get("round", 1)) > 4, "match-0036 exercised the Round 4 Fight phase")
	var digest := Determinism.canonical_hash(state)
	check(digest.length() == 64, "Final deterministic state hash computed: %s" % digest.substr(0, 12))
	_finish()

func _finish() -> void:
	if failures == 0:
		print("SOAK REGRESSION FIGHT STALL: PASS")
	else:
		print("SOAK REGRESSION FIGHT STALL: FAIL (%d failures)" % failures)
	quit(1 if failures > 0 else 0)
