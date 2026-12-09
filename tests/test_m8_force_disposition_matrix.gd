extends SceneTree

const P = preload("res://scripts/edition_11/prepared_training.gd")
const C = preload("res://scripts/edition_11/combat_scenario.gd")
const M = C.Mission
const V = C.RosterValidation
const MatchCommandService = preload("res://scripts/edition_11/match_command_service.gd")

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error("FAIL: " + message)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func _base_ca_options() -> Dictionary:
	return {
		"official_mission": true,
		"checked_rosters": true,
		"unit_abilities": true,
		"combat_doctrines": true,
		"reanimation_protocols": true,
		"awakened_dynasty": true,
		"core_stratagems": true,
		"terrain_layout": M.DEFAULT_TERRAIN_LAYOUT,
	}

func run() -> void:
	# 1. Verify full 5x5 Force Disposition Matrix + provenance + Unstoppable Force primary
	var expected_dispositions := ["take-and-hold", "purge-the-foe", "reconnaissance", "disruption", "priority-assets"]
	check(M.FORCE_DISPOSITIONS.size() == 5, "FORCE_DISPOSITIONS exposes all 5 stances")
	for disp_a: String in expected_dispositions:
		check(M.FORCE_DISPOSITIONS.has(disp_a), "FORCE_DISPOSITIONS includes " + disp_a)
		for disp_b: String in expected_dispositions:
			var primary_id := M.default_primary_mission(disp_a, disp_b)
			check(M.PRIMARY_MISSIONS.has(primary_id), "Matrix cell %s x %s maps to supported primary '%s'" % [disp_a, disp_b, primary_id])
			var prov_key := "%s:%s" % [disp_a, disp_b]
			var prov := str(M.FORCE_DISPOSITION_PROVENANCE.get(prov_key, ""))
			check(prov in ["exact", "bounded_proxy"], "Matrix cell %s records provenance '%s'" % [prov_key, prov])
	check(M.PRIMARY_MISSIONS.has("unstoppable-force"), "PRIMARY_MISSIONS registers Unstoppable Force")

	# 2. Verify Unstoppable Force end-turn and end-battle scoring
	var uf_opts := _base_ca_options()
	uf_opts["primary_missions"] = {1: "unstoppable-force", 2: "battlefield-dominance"}
	uf_opts["primary_overrides"] = {1: true, 2: true}
	var uf_state := P.initial_state(uf_opts, V.defaults())
	check(not uf_state.has("error"), "Unstoppable Force match state initializes: %s" % str(uf_state.get("error", "")))
	if not uf_state.has("error"):
		uf_state.mission.stage = "battle"
		uf_state.phase = "start_turn"
		uf_state.round = 5
		uf_state.turn = 9
		uf_state.active = 1
		uf_state.first_player = 1
		uf_state.mission.attacker = 1
		uf_state.mission.defender = 2
		# Set an objective to enemy-held before start_turn snapshot
		var non_home_idx := -1
		for idx in range(uf_state.mission.objectives.size()):
			var obj: Dictionary = uf_state.mission.objectives[idx]
			if str(obj.get("role", "")) == "central":
				obj.controller = 2
				non_home_idx = idx
				break
		check(non_home_idx >= 0, "Found central objective for Unstoppable Force test")
		M.start_turn(uf_state)
		# Capture objective + destroy one enemy squad during P1 turn
		uf_state.mission.objectives[non_home_idx].controller = 1
		var p2_squad := -1
		for sid: int in uf_state.squads:
			if int(uf_state.squads[sid].owner) == 2:
				p2_squad = sid
				break
		for mid: int in uf_state.units:
			if int(uf_state.units[mid].squad) == p2_squad:
				uf_state.units[mid].wounds = 0
		uf_state.phase = "end_turn"
		M.score(uf_state)
		# Expect +3 (destroyed enemy unit) +3 (controls non-home) +4 (captured from opponent) = 10 primary VP
		check(int(uf_state.mission.primary[1]) == 10, "Unstoppable Force awards 10 VP for kill + non-home control + capture from enemy (got %d)" % int(uf_state.mission.primary[1]))
		# End of battle on P2 turn 10 should award +5 end-battle VP to P1 (1 non-home > 0)
		uf_state.active = 2
		uf_state.turn = 10
		uf_state.phase = "end_turn"
		M.score(uf_state)
		check(int(uf_state.mission.primary[1]) == 25 or int(uf_state.mission.primary[1]) == 15, "Unstoppable Force end-battle adds +5 primary VP (total primary %d)" % int(uf_state.mission.primary[1]))
		check(int(uf_state.mission.primary[1]) == 15, "Unstoppable Force end-battle +5 VP totals 15 VP for P1")

	# 3. Verify Simultaneous Sealed Force Disposition + public_state redaction + non-actor LAN admission
	var sim_opts := _base_ca_options()
	sim_opts["primary_overrides"] = {1: false, 2: false}
	sim_opts["sealed_force_disposition_reveal"] = true
	sim_opts["simultaneous_sealed_disposition"] = true
	var sim_state := P.initial_state(sim_opts, V.defaults())
	check(not sim_state.has("error"), "Simultaneous sealed Force Disposition setup succeeds: %s" % str(sim_state.get("error", "")))
	if not sim_state.has("error"):
		check(str(sim_state.mission.stage) == "force-disposition-sealed", "Simultaneous sealed starts in 'force-disposition-sealed'")
		# Player 2 (non-actor while M.actor == 1) submits Priority Assets first via MatchCommandService
		var p2_choices := C.unit_choices(sim_state, 2)
		var p2_pick: Dictionary = {}
		for ch: Dictionary in p2_choices:
			if str(ch.get("action", "")) == "mission-force-disposition" and str(ch.get("value", "")) == "priority-assets":
				p2_pick = ch
				break
		check(not p2_pick.is_empty(), "Player 2 sees Priority Assets in simultaneous sealed choices")
		var res_p2 := MatchCommandService.execute(sim_state, 2, {"kind": MatchCommandService.SELECT_UNIT_CHOICE, "choice": p2_pick, "point": Vector2.ZERO, "revision": int(sim_state.revision)}, func() -> int: return 4)
		check(str(res_p2.get("error", "")).is_empty(), "Non-actor P2 simultaneous submission succeeds: %s" % str(res_p2.get("error", "")))
		check(str(sim_state.mission.stage) == "force-disposition-sealed", "Stage remains sealed after only P2 locks")
		# Check LAN redaction: P1 public_state must hide P2's choice while reporting P2 is locked
		var p1_view := M.public_state(sim_state, 1)
		check(not p1_view.mission.sealed_force_disposition_choices.has(2) and not p1_view.mission.sealed_force_disposition_choices.has("2"), "P1 public_state redacts P2's sealed choice")
		check(2 in p1_view.mission.get("sealed_force_disposition_locked_players", []), "P1 public_state exposes locked status for P2")
		var p2_view := M.public_state(sim_state, 2)
		check(str(p2_view.mission.sealed_force_disposition_choices.get(2, "")) == "priority-assets", "P2 public_state preserves P2's own sealed choice")
		# Reject duplicate P2 submission
		var res_dup := MatchCommandService.execute(sim_state, 2, {"kind": MatchCommandService.SELECT_UNIT_CHOICE, "choice": p2_pick, "point": Vector2.ZERO, "revision": int(sim_state.revision)}, func() -> int: return 4)
		check(not str(res_dup.get("error", "")).is_empty(), "Duplicate sealed submission by P2 is rejected")
		# Now P1 submits Take and Hold -> reveals matchup defaults and transitions to terrain
		var p1_choices := C.unit_choices(sim_state, 1)
		var p1_pick: Dictionary = {}
		for ch: Dictionary in p1_choices:
			if str(ch.get("action", "")) == "mission-force-disposition" and str(ch.get("value", "")) == "take-and-hold":
				p1_pick = ch
				break
		var res_p1 := MatchCommandService.execute(sim_state, 1, {"kind": MatchCommandService.SELECT_UNIT_CHOICE, "choice": p1_pick, "point": Vector2.ZERO, "revision": int(sim_state.revision)}, func() -> int: return 4)
		check(str(res_p1.get("error", "")).is_empty(), "P1 completing simultaneous sealed submission succeeds: %s" % str(res_p1.get("error", "")))
		check(str(sim_state.mission.stage) == "terrain", "Match advances to 'terrain' once both lock")
		check(sim_state.mission.primary_ids == {1: "inescapable-dominion", 2: "secure-asset"}, "Revealed 5x5 defaults assign Inescapable Dominion / Secure Asset")

	print("M8 Force Disposition matrix checks: %d failures" % failures)
	quit(0 if failures == 0 else 1)
