extends SceneTree
## Tool 4 targeted micro-arenas (RosettaStone-style): compact scenarios that
## force hard-to-reach rules paths under RulesInvariantOracle +
## DeterminismChecker, reusing the proven fixture patterns of the existing
## suites (all_units_fixture, mixed_defenders, movement_types, Ballistus).

const Combat = preload("res://scripts/edition_11/combat_scenario.gd")
const PendingDecisions = preload("res://scripts/edition_11/pending_decision_registry.gd")
const MatchCommands = preload("res://scripts/edition_11/match_command_service.gd")
const SoloAi = preload("res://scripts/ai/solo_ai_controller.gd")
const ChaosAi = preload("res://scripts/ai/chaos_ai_controller.gd")
const Oracle = preload("res://scripts/edition_11/rules_invariant_oracle.gd")
const Determinism = preload("res://scripts/edition_11/determinism_checker.gd")
const Demise = preload("res://scripts/edition_11/deadly_demise.gd")
const Abilities = preload("res://scripts/edition_11/unit_abilities.gd")
const PreparedTraining = preload("res://scripts/edition_11/prepared_training.gd")
const F = preload("res://tests/all_units_fixture.gd")
const FIA = preload("res://scripts/edition_11/faction_interactive_actions.gd")
const MD = preload("res://tests/fixtures/mixed_defenders.gd")

var failures := 0
var dice_values: Array[int] = []


func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1


func _initialize() -> void:
	call_deferred("run")


func roll_die() -> int:
	return dice_values.pop_front() if not dice_values.is_empty() else 1


func _prev_summary(state: Dictionary) -> Dictionary:
	return {
		"revision": int(state.get("revision", 0)),
		"cp": (state.get("cp", {}) as Dictionary).duplicate(true),
		"round": int(state.get("round", 1)),
		"turn": int(state.get("turn", 1)),
		"phase": str(state.get("phase", "")),
	}


func run() -> void:
	_arena_oracle_clean_play()
	_arena_determinism_mid_decision()
	_arena_desperate_escape()
	_arena_deadly_demise_chain()
	_arena_reserves_declaration()
	_arena_mixed_defenders_devastating()
	_arena_chaos_enumeration()
	_arena_stratagem_effect_consumption()
	_arena_immobile_movement_gate()
	_arena_chaos_multi_model_fight()
	print("Rules micro-arenas: %d failures" % failures)
	quit(0 if failures == 0 else 1)


func _good_state() -> Dictionary:
	# Same construction the M11 SoloAi suite proves completes full matches.
	return PreparedTraining.initial_state({
		"manual_allocation": false,
		"unit_abilities": true,
		"combat_doctrines": true,
		"core_stratagems": true,
	}, F.current_marine_selections(), true)


## Arena A: 250 oracle-checked heuristic steps on a real training match.
func _arena_oracle_clean_play() -> void:
	var state := _good_state()
	check(not state.has("error"), "arena A state builds: %s" % str(state.get("error", "")))
	if state.has("error"):
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	var roller := func() -> int: return rng.randi_range(1, 6)
	var bot = SoloAi.new()
	var prev := _prev_summary(state)
	var acted := 0
	var violations_total := 0
	for _i: int in range(250):
		if int(state.get("test_winner", 0)) != 0 or int(state.get("round", 1)) > 5:
			break
		var actor := Combat.actor(state)
		if actor not in [1, 2]:
			break
		var res: Dictionary = bot.step(state, actor, roller)
		if not bool(res.get("acted", false)):
			break
		acted += 1
		var violations := Oracle.check(prev, state, res.get("command", {}), {"error": ""})
		violations_total += violations.size()
		if not violations.is_empty():
			check(false, "arena A oracle violation at step %d: %s" % [acted, violations[0]])
			break
		prev = _prev_summary(state)
	check(acted >= 50, "arena A progressed beyond deployment (acted=%d)" % acted)
	check(violations_total == 0, "arena A oracle stayed clean (%d violations)" % violations_total)


## Arena B: mid-decision MatchSave round-trip + branched continuation equality.
func _arena_determinism_mid_decision() -> void:
	var state := _good_state()
	check(not state.has("error"), "arena B state builds")
	if state.has("error"):
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = 777
	var roller := func() -> int: return rng.randi_range(1, 6)
	var bot = SoloAi.new()
	for _i: int in range(30):
		var actor := Combat.actor(state)
		if actor not in [1, 2]:
			break
		var res: Dictionary = bot.step(state, actor, roller)
		if not bool(res.get("acted", false)):
			break
	var snap_rng := int(rng.state)
	var rt := Determinism.roundtrip(state.duplicate(true), snap_rng)
	check(str(rt.get("error", "")).is_empty(), "arena B roundtrip succeeds: %s" % str(rt.get("error", "")))
	if not str(rt.get("error", "")).is_empty():
		return
	check(Determinism.canonical_hash(state) == Determinism.canonical_hash(rt.state),
		"arena B round-trip hash equals live hash (divergence=%s)" % Determinism.first_divergence(state, rt.state))
	var branch_a := _branch(state.duplicate(true), snap_rng)
	var branch_b := _branch(rt.state, snap_rng)
	check(Determinism.canonical_hash(branch_a) == Determinism.canonical_hash(branch_b),
		"arena B branched continuations converge (divergence=%s)" % Determinism.first_divergence(branch_a, branch_b))


func _branch(state_in: Dictionary, rng_state: int) -> Dictionary:
	var state := state_in
	var rng := RandomNumberGenerator.new()
	rng.state = rng_state
	var roller := func() -> int: return rng.randi_range(1, 6)
	var bot = SoloAi.new()
	for _i: int in range(8):
		if int(state.get("test_winner", 0)) != 0 or int(state.get("round", 1)) > 5:
			break
		var actor := Combat.actor(state)
		if actor not in [1, 2]:
			break
		var res: Dictionary = bot.step(state, actor, roller)
		if not bool(res.get("acted", false)):
			break
	return state


## Arena C: Desperate Escape hazard allocation (pattern from test_movement_types).
func _arena_desperate_escape() -> void:
	var state := Combat.initial_state("legacy-solid-v1")
	state.phase = "movement"
	for id: int in state.units:
		if id not in [100, 101, 200]:
			state.units[id].wounds = 0
	state.units[100].position = Vector2(-10, -8)
	state.units[101].position = Vector2(-10, -6.5)
	state.units[200].position = Vector2(-8.5, -8)
	dice_values = [2, 3]
	check(Combat.begin_movement(state, 1, 100, "desperate_escape", 0, roll_die) == "", "arena C Desperate Escape begins engaged")
	var decision := PendingDecisions.current(state, ["escape-wounds"])
	check(not decision.is_empty(), "arena C escape-wound decision projected")
	var option_id := ""
	for option: Dictionary in decision.get("legal_options", []):
		if int(option.get("model", -1)) == 101:
			option_id = str(option.get("id", ""))
			break
	check(not option_id.is_empty(), "arena C model 101 is an escape allocation option")
	var result := MatchCommands.execute(state, 1, {"kind": MatchCommands.ALLOCATE_ESCAPE_WOUND, "choice": {"_decision_type": MatchCommands.ESCAPE_WOUND_DECISION_ENVELOPE, "decision_id": str(decision.get("decision_id", "")), "option_id": option_id, "choice": {"action": "allocate-escape-mortal-wound", "model": 101}}, "revision": state.revision}, roll_die)
	check(str(result.get("error", "")).is_empty(), "arena C escape allocation accepted: %s" % str(result.get("error", "")))
	check(int(state.units[101].wounds) == 1, "arena C chosen model took the hazard wound (wounds=%d)" % int(state.units[101].wounds))
	check(Oracle.check_state(state).is_empty(), "arena C oracle clean after allocation: %s" % str(Oracle.check_state(state)))


## Arena D: Deadly Demise chain (two-phase pattern from test_ballistus_dreadnought).
func _arena_deadly_demise_chain() -> void:
	const BALLISTUS_ID := "40kdc:11e:adeptus-astartes:ballistus-dreadnought"
	var state := {"units": {
		100: {"definition_id": BALLISTUS_ID, "squad": 1, "owner": 1, "wounds": 0, "max_wounds": 12, "position": Vector2.ZERO, "radius": 0.1, "on_battlefield": true, "keywords": ["VEHICLE"]},
		200: {"definition_id": "fixture:enemy", "squad": 2, "owner": 2, "wounds": 6, "max_wounds": 6, "position": Vector2(5, 0), "radius": 0.1, "on_battlefield": true, "keywords": []},
		300: {"definition_id": "fixture:friendly", "squad": 3, "owner": 1, "wounds": 6, "max_wounds": 6, "position": Vector2(5.5, 0), "radius": 0.1, "on_battlefield": true, "keywords": []},
		400: {"definition_id": "fixture:outside", "squad": 4, "owner": 2, "wounds": 6, "max_wounds": 6, "position": Vector2(7, 0), "radius": 0.1, "on_battlefield": true, "keywords": []}},
		"squads": {1: {"owner": 1, "name": "Ballistus"}, 2: {"owner": 2, "name": "Enemy"}, 3: {"owner": 1, "name": "Friendly"}, 4: {"owner": 2, "name": "Outside"}},
		"unit_abilities": {"implementation": Abilities.ID, "window": {}}, "pending_attack": {}, "awakened_dynasty": {"owners": []}, "detachment_stratagems": {"destroyed": [], "revived": []}}
	dice_values = [6, 1, 6]
	var started := Demise.begin(state, [100], roll_die)
	check(str(started.get("error", "")).is_empty() and not bool(started.get("complete", true)) and state.pending_deadly_demise.packets.size() == 2, "arena D demise creates a packet per unit in range")
	_run_demise_packets(state, false)
	check(int(state.units[200].wounds) == 5 and int(state.units[300].wounds) == 3, "arena D first explosion damage splits per-packet (200=%d, 300=%d)" % [int(state.units[200].wounds), int(state.units[300].wounds)])
	# Phase 2: the enemy is itself a Ballistus at 1 wound — chain explosion.
	var chain_state: Dictionary = state.duplicate(true)
	chain_state.units[200].definition_id = BALLISTUS_ID
	chain_state.units[200].wounds = 1
	chain_state.units[200].max_wounds = 12
	chain_state.pending_attack = {"deadly_demise_checked": true}
	dice_values = [6, 1, 6, 6, 1]
	started = Demise.begin(chain_state, [100], roll_die)
	check(str(started.get("error", "")).is_empty() and not bool(started.get("complete", true)), "arena D chain explosion begins")
	var resumed := _run_demise_packets(chain_state, true)
	check(resumed, "arena D chained Ballistus explodes in sequence and resumes the pending attack")
	check(int(chain_state.units[300].wounds) == 0 and int(chain_state.units[400].wounds) == 5 and chain_state.last_deadly_demise.events.size() == 2,
		"arena D chain damage lands only in range (300=%d, 400=%d, events=%d)" % [int(chain_state.units[300].wounds), int(chain_state.units[400].wounds), chain_state.last_deadly_demise.events.size()])


func _run_demise_packets(state: Dictionary, want_resume: bool) -> bool:
	var resumed := false
	var guard := 12
	while not state.get("pending_deadly_demise", {}).is_empty() and guard > 0:
		guard -= 1
		var packet: Dictionary = state.pending_deadly_demise.packets[state.pending_deadly_demise.packet_cursor]
		var options := Demise.choices(state, int(packet.owner))
		check(not options.is_empty(), "arena D packet owner receives allocation choices")
		if options.is_empty():
			break
		var allocation := Demise.allocate(state, int(packet.owner), options[0], roll_die)
		check(str(allocation.get("error", "")).is_empty(), "arena D allocation resolves: %s" % str(allocation.get("error", "")))
		if bool(allocation.get("resume_attack", false)):
			resumed = true
		check(Oracle.check_state(state).is_empty(), "arena D oracle clean during chain: %s" % str(Oracle.check_state(state)))
	check(guard > 0, "arena D packets complete without an allocation loop")
	if want_resume:
		check(resumed, "arena D resume_attack fires after chain")
	return resumed


## Arena E: deployment reserve/deep-strike declaration projected and accepted.
## Reserve declarations arrive as pending unit-actions decision options during
## setup, so step the heuristic bot while scanning each decision window.
func _arena_reserves_declaration() -> void:
	var state := _good_state()
	check(not state.has("error"), "arena E state builds")
	if state.has("error"):
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = 3141
	var roller := func() -> int: return rng.randi_range(1, 6)
	var bot = SoloAi.new()
	var found := false
	var actions_seen: Array[String] = []
	for _step: int in range(16):
		var actor := Combat.actor(state)
		if actor not in [1, 2]:
			break
		var decision := PendingDecisions.current(state, ["unit-actions", "mission-preparation"])
		if not decision.is_empty() and int(decision.get("priority_player_id", -1)) == actor:
			for opt_var: Variant in decision.get("legal_options", []):
				var opt: Dictionary = opt_var
				var act := str(opt.get("action", ""))
				actions_seen.append(act)
				if "reserve" in act or "deep" in act or "ingress" in act:
					var raw := _match_raw_choice(state, actor, opt)
					var env := {"_decision_type": MatchCommands.UNIT_CHOICE_ENVELOPE, "decision_id": str(decision.get("decision_id", "")), "option_id": str(opt.get("id", "")), "choice": raw}
					var pt := Vector2.ZERO
					if act == "ingress-place":
						pt = _ingress_point(state, int(opt.get("model", -1)))
					var result := MatchCommands.execute(state, actor, {"kind": MatchCommands.SELECT_UNIT_CHOICE, "choice": env, "point": pt, "revision": int(state.get("revision", 0))}, roller)
					check(str(result.get("error", "")).is_empty(), "arena E %s accepted: %s" % [act, str(result.get("error", ""))])
					found = str(result.get("error", "")).is_empty()
					break
			if found:
				break
		var res: Dictionary = bot.step(state, actor, roller)
		if not bool(res.get("acted", false)):
			break
	check(found, "arena E a reserve/deep-strike choice is projected and accepted (actions=%s)" % str(actions_seen))
	check(Oracle.check_state(state).is_empty(), "arena E oracle clean: %s" % str(Oracle.check_state(state)))


func _match_raw_choice(state: Dictionary, player: int, opt: Dictionary) -> Dictionary:
	for c_var: Variant in Combat.unit_choices(state, player):
		if not c_var is Dictionary:
			continue
		var c: Dictionary = c_var
		if str(c.get("action", "")) == str(opt.get("action", "")) and int(c.get("model", -1)) == int(opt.get("model", -1)) and int(c.get("target", -1)) == int(opt.get("target", -1)) and str(c.get("value", "")) == str(opt.get("value", "")):
			return c
	return {"action": str(opt.get("action", "")), "model": int(opt.get("model", -1)), "target": int(opt.get("target", -1)), "value": str(opt.get("value", ""))}


func _ingress_point(state: Dictionary, model: int) -> Vector2:
	if model < 0 or not state.get("units", {}).has(model):
		return Vector2.ZERO
	var half := Vector2(state.get("board_size", Vector2(43, 43))) * 0.5
	var t := -half.x + 2.0
	while t <= half.x - 2.0:
		for pt: Vector2 in [Vector2(t, -half.y + 2.0), Vector2(t, half.y - 2.0)]:
			if Combat.UnitActions.UnitActionDispatch.ingress_position_error(state, model, pt).is_empty():
				return pt
		t += 3.0
	return Vector2.ZERO


## Arena F: multi-model defender allocation with Devastating Wounds.
## Uses the proven fixture pattern from test_mixed_defenders: model-to-model
## Combat.shoot, then Combat.allocate_damage over Allocation.eligible().
func _arena_mixed_defenders_devastating() -> void:
	var state: Dictionary = MD.state(false, true, true)
	var before := 0
	for mid: int in [200, 201, 202, 203]:
		before += int(state.units[mid].wounds)
	dice_values = [6, 6, 6, 6, 3, 3, 6, 6, 6, 6, 3, 3]
	var shot: Dictionary = Combat.shoot(state, 1, 100, 200, 0, true, roll_die)
	check(str(shot.get("error", "")).is_empty(), "arena F shooting resolves into allocation: %s" % str(shot.get("error", "")))
	var guard := 24
	while not state.get("pending_attack", {}).is_empty() and guard > 0:
		guard -= 1
		var eligible := Combat.Allocation.eligible(state)
		check(not eligible.is_empty(), "arena F allocation group is always declared")
		if eligible.is_empty():
			break
		var err := Combat.allocate_damage(state, 2, int(eligible[0]), int(state.get("revision", 0)), roll_die)
		check(err.is_empty(), "arena F allocation accepted: %s" % err)
		if not err.is_empty():
			break
		check(Oracle.check_state(state).is_empty(), "arena F oracle clean during allocation: %s" % str(Oracle.check_state(state)))
	check(guard > 0, "arena F allocation completes (%d rounds left)" % guard)
	var after := 0
	for mid2: int in [200, 201, 202, 203]:
		after += int(state.units[mid2].wounds)
		check(int(state.units[mid2].wounds) >= 0 and int(state.units[mid2].wounds) <= int(state.units[mid2].max_wounds), "arena F defender wounds stay in bounds")
	check(after < before, "arena F devastating wounds bypass saves and damage defenders (%d -> %d)" % [before, after])


## Arena H: live faction stratagem activation -> generic StratagemEffects
## consumption for previously bucket-only cards (stratagem category), plus
## immediate heal consumption. Keeps the high-priority zero-hit coverage
## categories exercised by a focused, deterministic micro-scenario.
func _arena_stratagem_effect_consumption() -> void:
	var state: Dictionary = {
		"phase": "shooting", "active": 2, "turn": 2, "round": 2, "revision": 0,
		"test_winner": 0, "cp": {1: 5, 2: 5}, "board_size": Vector2(60, 44),
		"detachments": {2: "plague-legion"},
		"chaos_daemons": {"enabled": true, "detachments": {2: "plague-legion"}, "active_stratagems": {}, "used_once": {}},
		"squads": {10: {"id": 10, "owner": 2, "faction": "Chaos Daemons", "name": "Plaguebearers"}},
		"units": {
			100: {"squad": 10, "owner": 2, "wounds": 1, "max_wounds": 3, "position": Vector2.ZERO, "on_battlefield": true, "definition_id": "40kdc:11e:chaos-daemons:plaguebearers", "keywords": ["DAEMON", "NURGLE", "INFANTRY"]},
		},
	}
	var effects := load("res://scripts/edition_11/stratagem_effects.gd")
	var offered := false
	for row: Dictionary in FIA.available_actions(state, 2):
		if str(row.get("action_id", "")) == "fever-visions":
			offered = true
			break
	check(offered, "arena H Fever Visions offered to the active Chaos Daemons player")
	var result := MatchCommands.execute(state, 2, {"kind": MatchCommands.FACTION_INTERACTIVE_ACTION, "action_id": "fever-visions", "squad": 10, "revision": 0}, func(): return 6)
	check(str(result.get("error", "")).is_empty(), "arena H Fever Visions executes: %s" % str(result.get("error", "")))
	check(int(effects.call("hit_modifier", state, 10, false)) == 1, "arena H Fever Visions +1 Hit is consumed live from the stratagem bucket")
	check(int(effects.call("hit_modifier", state, 10, true)) == 1, "arena H Fever Visions applies in melee too (shooting/fight card)")
	# Immediate heal consumption: Daemonic Infestation heals 3 wounds.
	state.phase = "command"
	state.active = 2
	state.turn = 2
	state.detachments = {2: "warptide"}
	state.chaos_daemons.detachments = {2: "warptide"}
	state.chaos_daemons.active_stratagems = {}
	state.faction_action_uses = {}
	state.capability_activations = {}
	state.units[100].wounds = 1
	state.units[100].max_wounds = 5
	var heal_result := MatchCommands.execute(state, 2, {"kind": MatchCommands.FACTION_INTERACTIVE_ACTION, "action_id": "daemonic-infestation", "squad": 10, "revision": int(state.get("revision", 0))}, func(): return 6)
	check(str(heal_result.get("error", "")).is_empty(), "arena H Daemonic Infestation executes: %s" % str(heal_result.get("error", "")))
	check(int(state.units[100].wounds) == 4, "arena H Daemonic Infestation heals 3 wounds immediately (wounds=%d)" % int(state.get("units", {}).get(100, {}).get("wounds", -1)))
	# Immediate movement consumption: Drukhari Raid and Fade with explicit direction.
	var dru_state: Dictionary = {
		"phase": "shooting", "active": 2, "turn": 2, "round": 2, "revision": 0,
		"test_winner": 0, "cp": {1: 5, 2: 5}, "board_size": Vector2(60, 44),
		"detachments": {2: "realspace-raiders"},
		"drukhari_rules": {"implementation": "drukhari-power-from-pain-skysplinter-2026-10-v1", "owners": [2], "detachments": {2: "realspace-raiders"}, "pain_tokens": {2: 0}, "active_stratagems": {}},
		"squads": {20: {"id": 20, "owner": 2, "faction": "Drukhari", "name": "Kabalite Warriors"}},
		"units": {
			200: {"squad": 20, "owner": 2, "wounds": 1, "max_wounds": 1, "position": Vector2.ZERO, "on_battlefield": true, "definition_id": "40kdc:11e:drukhari:kabalite-warriors", "keywords": ["DRUKHARI", "KABAL", "INFANTRY"]},
		},
	}
	var raid_result := MatchCommands.execute(dru_state, 2, {"kind": MatchCommands.FACTION_INTERACTIVE_ACTION, "action_id": "raid-and-fade", "squad": 20, "params": {"direction": Vector2(0, 1)}, "revision": 0}, func(): return 6)
	check(str(raid_result.get("error", "")).is_empty(), "arena H Raid and Fade executes: %s" % str(raid_result.get("error", "")))
	check(Vector2(dru_state.units[200].position).y > 5.0, "arena H Raid and Fade translates the unit in the explicit direction (pos=%s)" % str(dru_state.units[200].position))
	check(int(dru_state.squads[20].get("cannot_charge_until_turn", -1)) == 2, "arena H Raid and Fade records the no-charge restriction")


## Arena G: ChaosAi legal_actions enumerates pending-decision breadth.
func _arena_chaos_enumeration() -> void:
	var state := F.fresh()
	check(not state.has("error"), "arena G state builds")
	if state.has("error"):
		return
	var chaos = ChaosAi.new()
	chaos.configure(1234)
	var actor := Combat.actor(state)
	var actions := chaos.legal_actions(state, actor)
	check(not actions.is_empty(), "arena G chaos enumerates legal actions at deployment (actor=%d)" % actor)
	var kinds: Dictionary = {}
	for row: Dictionary in actions:
		kinds[str(row.get("tag", "")).split(":")[0]] = true
	check(kinds.has("deploy-suggested") or kinds.has("decision"), "arena G deployment actions tagged (tags=%s)" % str(kinds.keys()))


## Arena I: Immobile units (M=0) cannot enter non-stationary moves even when engaged.
func _arena_immobile_movement_gate() -> void:
	var state := Combat.initial_state("legacy-solid-v1")
	state.phase = "movement"
	for id: int in state.units:
		if id not in [100, 101, 200]:
			state.units[id].wounds = 0
		else:
			state.units[id].movement = 0
	if state.squads[1].has("stats"):
		state.squads[1].stats.movement_inches = 0
	state.units[100].position = Vector2(-10.0, -8.0)
	state.units[101].position = Vector2(-11.5, -8.0)
	state.units[200].position = Vector2(-8.5, -8.0)
	for move_kind: String in ["normal", "advance", "ordered_retreat", "desperate_escape"]:
		var err := Combat.begin_movement(state, 1, 100, move_kind, int(state.revision), roll_die)
		check(not err.is_empty() and state.pending_move.is_empty(), "arena I immobile unit rejects %s (err=%s)" % [move_kind, err])
	var chaos = ChaosAi.new()
	chaos.configure(901)
	var offered := chaos._movement_actions(state, 1, int(state.revision))
	var non_stationary := offered.filter(func(row: Dictionary) -> bool:
		var cmd: Dictionary = row.get("command", {})
		return str(cmd.get("kind", "")) == MatchCommands.BEGIN_MOVEMENT and str(cmd.get("move_type", "")) != "stationary")
	check(non_stationary.is_empty(), "arena I ChaosAi does not offer non-stationary moves for immobile units")
	var stat_err := Combat.begin_movement(state, 1, 100, "stationary", int(state.revision), roll_die)
	check(stat_err.is_empty() and bool(state.squads[1].moved), "arena I immobile unit still resolves stationary cleanly: %s" % stat_err)


## Arena J: ChaosAi pairs the actual engaged model rather than assuming model[0].
func _arena_chaos_multi_model_fight() -> void:
	var state := Combat.initial_state("legacy-solid-v1")
	for id: int in state.units:
		if id not in [100, 101, 200]:
			state.units[id].wounds = 0
	state.units[100].position = Vector2(-2.0, 0.0)
	state.units[101].position = Vector2(0.0, 0.0)
	state.units[200].position = Vector2(1.5, 0.0)
	state.phase = "fight"
	state.active = 1
	state.turn = 2
	Combat._start_fights(state)
	var chaos = ChaosAi.new()
	chaos.configure(77)
	var roller := func() -> int: return 4
	var res: Dictionary = chaos.step(state, 1, roller)
	check(bool(res.get("acted", false)), "arena J ChaosAi resolves multi-model engaged fight without stalling: %s" % str(res.get("error", "")))
	check(str(res.get("command", {}).get("kind", "")) == MatchCommands.FIGHT, "arena J ChaosAi chooses fight command (got %s)" % str(res.get("command", {})))
