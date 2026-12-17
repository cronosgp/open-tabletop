extends SceneTree

const P = preload("res://scripts/edition_11/prepared_training.gd")
const C = preload("res://scripts/edition_11/combat_scenario.gd")
const M = C.Mission
const F = preload("res://tests/all_units_fixture.gd")
const T = C.Terrain
const Actions = preload("res://scripts/edition_11/actions.gd")
const Morale = preload("res://scripts/edition_11/morale.gd")
const BattlefieldMap = preload("res://scripts/edition_11/battlefield_map.gd")
const BattlefieldValidator = preload("res://scripts/edition_11/battlefield_validator.gd")
const DeploymentGeometry = preload("res://scripts/edition_11/deployment_geometry.gd")
const MissionTwists = preload("res://scripts/edition_11/mission_twists.gd")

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
		"checked_rosters": false,
		"unit_abilities": true,
		"combat_doctrines": true,
		"reanimation_protocols": true,
		"awakened_dynasty": true,
		"core_stratagems": true,
		"terrain_layout": M.DEFAULT_TERRAIN_LAYOUT,
	}

func run() -> void:
	# 1. All 6 CA deployment maps, built-in presets, Event Companion layouts & zone geometry
	var expected_maps := [
		["hammer-and-anvil", "ca-2026-27-take-and-hold-mirror-a-v1", ""],
		["dawn-of-war", "ca-2026-27-dawn-of-war-a-v1", ""],
		["search-and-destroy", "ca-2026-27-search-and-destroy-a-v1", "ca-2026-27-search-and-destroy-a-v1"],
		["crucible-of-battle", "ca-2026-27-crucible-of-battle-a-v1", "ca-2026-27-crucible-of-battle-a-v1"],
		["sweeping-engagement", "ca-2026-27-sweeping-engagement-a-v1", "ca-2026-27-sweeping-engagement-a-v1"],
		["tipping-point", "ca-2026-27-tipping-point-a-v1", "ca-2026-27-tipping-point-a-v1"],
	]
	for entry: Array in expected_maps:
		var map_id := str(entry[0])
		var layout_id := str(entry[1])
		var layout := T.layout(layout_id)
		check(not layout.has("error") and layout.areas.size() == 6, "Event Companion layout '%s' exposes 6 terrain areas" % layout_id)
		var opts := _base_ca_options()
		opts["deployment_map_id"] = map_id
		opts["terrain_layout"] = layout_id
		var st := P.initial_state(opts, F.selections())
		check(not st.has("error"), "CA map '%s' initializes cleanly: %s" % [map_id, str(st.get("error", ""))])
		if not st.has("error"):
			check(st.mission.deployment_map_id == map_id and st.mission.objectives.size() == 5, "CA map '%s' records map ID and 5 objectives" % map_id)
		if not str(entry[2]).is_empty():
			var preset := BattlefieldMap.from_builtin_preset(str(entry[2]))
			var val := BattlefieldValidator.validate(preset)
			check(bool(val.get("valid", false)), "Built-in editor preset '%s' passes BattlefieldValidator" % str(entry[2]))

	# Verify Search and Destroy 9" center exclusion circle and Crucible diagonal boundary
	var sd_spec := M.deployment_map_spec("search-and-destroy")
	check(not DeploymentGeometry.point_in_zone(Vector2(-2.0, -2.0), sd_spec.attacker_zone), "Search and Destroy excludes center 9-inch circle from SW attacker zone")
	check(DeploymentGeometry.point_in_zone(Vector2(-15.0, -15.0), sd_spec.attacker_zone), "Search and Destroy includes deep SW corner in attacker zone")
	var cb_spec := M.deployment_map_spec("crucible-of-battle")
	check(DeploymentGeometry.point_in_zone(Vector2(-20.0, 0.0), cb_spec.attacker_zone), "Crucible of Battle includes NW/SW diagonal attacker half")
	check(not DeploymentGeometry.point_in_zone(Vector2(20.0, 0.0), cb_spec.attacker_zone), "Crucible of Battle excludes opposite diagonal from attacker zone")

	# 2. Twist: Mirrored World
	var mw_opts := _base_ca_options()
	mw_opts["primary_missions"] = {1: "outmanoeuvre", 2: "meatgrinder"}
	mw_opts["primary_overrides"] = {1: true, 2: true}
	mw_opts["mission_twist"] = "mirrored-world"
	var mw_state := P.initial_state(mw_opts, F.selections())
	check(not mw_state.has("error") and M.primary_assignments(mw_state) == {1: "outmanoeuvre", 2: "outmanoeuvre"}, "Mirrored World sets both players to Player 1's Primary Mission")

	# 3. Twist: Scrambled Communications
	var sc_opts := _base_ca_options()
	sc_opts["primary_missions"] = {1: "outmanoeuvre", 2: "meatgrinder"}
	sc_opts["primary_overrides"] = {1: true, 2: true}
	sc_opts["mission_twist"] = "scrambled-communications"
	var sc_state := P.initial_state(sc_opts, F.selections())
	check(not sc_state.has("error") and M.primary_assignments(sc_state) == {1: "meatgrinder", 2: "outmanoeuvre"}, "Scrambled Communications swaps P1 and P2 Primary Missions")

	# 4. Twist: Martial Pride (BATTLELINE Advance+Action & Shoot+Action)
	var mp_opts := _base_ca_options()
	mp_opts["mission_twist"] = "martial-pride"
	var mp_state := P.initial_state(mp_opts, F.selections())
	var battleline_squad := -1
	var non_battleline_squad := -1
	for sid: int in mp_state.squads:
		var has_bl := false
		for uid: int in Morale.living(mp_state, sid):
			if "BATTLELINE" in mp_state.units[uid].get("keywords", []):
				has_bl = true
				break
		if has_bl and battleline_squad < 0: battleline_squad = sid
		elif not has_bl and non_battleline_squad < 0: non_battleline_squad = sid
	if battleline_squad >= 0:
		for uid: int in Morale.living(mp_state, battleline_squad):
			mp_state.units[uid].position = Vector2(-20.0, 0.0)
			mp_state.units[uid].on_battlefield = true
		mp_state.squads[battleline_squad].advanced = true
		check(Actions.eligibility_error(mp_state, battleline_squad).is_empty(), "Martial Pride allows BATTLELINE unit to start an action after Advancing")
		mp_state.squads[battleline_squad].started_action_turn = mp_state.turn
		check(not Actions.shooting_blocked(mp_state, battleline_squad), "Martial Pride allows BATTLELINE unit to shoot after starting an action")
	if non_battleline_squad >= 0:
		for uid: int in Morale.living(mp_state, non_battleline_squad):
			mp_state.units[uid].position = Vector2(20.0, 0.0)
			mp_state.units[uid].on_battlefield = true
		mp_state.squads[non_battleline_squad].advanced = true
		check(not Actions.eligibility_error(mp_state, non_battleline_squad).is_empty(), "Martial Pride does not let non-BATTLELINE unit start an action after Advancing")
		mp_state.squads[non_battleline_squad].started_action_turn = mp_state.turn
		check(Actions.shooting_blocked(mp_state, non_battleline_squad), "Martial Pride does not grant action+shoot exemption to non-BATTLELINE units")

	# 5. Twist: Nowhere to Hide (dense footprint open, solid wall still blocks)
	var nth_opts := _base_ca_options()
	nth_opts["mission_twist"] = "nowhere-to-hide"
	var nth_state := P.initial_state(nth_opts, F.selections())
	var m1 := -1
	var m2 := -1
	for uid: int in nth_state.units:
		var u: Dictionary = nth_state.units[uid]
		if int(u.owner) == 1 and m1 < 0: m1 = uid
		elif int(u.owner) == 2 and m2 < 0: m2 = uid
	check(m1 >= 0 and m2 >= 0, "Models found for Nowhere to Hide test")
	if m1 >= 0 and m2 >= 0:
		nth_state.units[m1].position = Vector2(-10.0, 0.0)
		nth_state.units[m1].on_battlefield = true
		nth_state.units[m2].position = Vector2(10.0, 0.0)
		nth_state.units[m2].on_battlefield = true
		nth_state.terrain.erase("rules_hash")
		nth_state.terrain.areas = [
			{"name": "Dense Woods", "category": "dense", "bounds": Rect2(-2.0, -4.0, 4.0, 8.0), "features": []},
		]
		check(bool(T.pair(nth_state, m1, m2).visible), "Nowhere to Hide lets units see through dense footprint boundaries")
		nth_state.terrain.areas.append({"name": "Solid Wall", "category": "dense", "bounds": Rect2(-1.0, -4.0, 2.0, 8.0), "features": [{"bounds": Rect2(-0.2, -4.0, 0.4, 8.0), "height": 5.0, "blocks_end": true}]})
		check(not bool(T.pair(nth_state, m1, m2).visible), "Nowhere to Hide still blocks LoS with solid tall walls")

	# 6. Twist: Blood and Glory (+1 Warlord OC, +3 Primary VP once when enemy Warlord destroyed) + Underdog +1 CP
	var bg_opts := _base_ca_options()
	bg_opts["mission_twist"] = "blood-and-glory"
	bg_opts["underdog_bonus"] = true
	var bg_state := P.initial_state(bg_opts, F.selections())
	check(not bg_state.has("error"), "Blood and Glory + Underdog match initializes cleanly")
	if not bg_state.has("error"):
		var p1_warlord := MissionTwists.warlord_model_for_player(bg_state, 1)
		var p2_warlord := MissionTwists.warlord_model_for_player(bg_state, 2)
		if p1_warlord < 0:
			for mid: int in bg_state.units:
				if int(bg_state.units[mid].owner) == 1:
					bg_state.units[mid].warlord = true
					p1_warlord = mid
					break
		if p2_warlord < 0:
			for mid: int in bg_state.units:
				if int(bg_state.units[mid].owner) == 2:
					bg_state.units[mid].warlord = true
					p2_warlord = mid
					break
		check(p1_warlord >= 0 and p2_warlord >= 0, "Warlord models identified for Blood and Glory")
		var base_oc := int(bg_state.squads[int(bg_state.units[p1_warlord].squad)].stats.objective_control)
		check(Morale.objective_control(bg_state, p1_warlord) == base_oc + 1, "Blood and Glory adds +1 OC to Warlord model")
		bg_state.mission.stage = "battle"
		bg_state.round = 2
		bg_state.turn = 3
		bg_state.active = 1
		bg_state.cp = {1: 0, 2: 0}
		bg_state.mission.scores = {1: 0, 2: 10}
		M.start_command_tactical(bg_state)
		check(int(bg_state.cp[1]) == 0, "Underdog grants no CP before Round 3")
		bg_state.round = 3
		bg_state.turn = 5
		M.start_command_tactical(bg_state)
		check(int(bg_state.cp[1]) == 1, "Underdog grants +1 CP in Round 3 when trailing by 10 VP")
		bg_state.units[p2_warlord].wounds = 0
		bg_state.phase = "end_turn"
		M.score(bg_state)
		check(int(bg_state.mission.primary[1]) == 3, "Blood and Glory awards +3 Primary VP when enemy Warlord is destroyed")

	print("M8 Deployment Maps & Twists checks: %d failures" % failures)
	quit(0 if failures == 0 else 1)
