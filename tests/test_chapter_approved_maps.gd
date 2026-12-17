extends SceneTree

const F = preload("res://tests/all_units_fixture.gd")
const P = F.P
const C = F.C
const M = C.Mission
const Terrain = C.Terrain
const Deployment = preload("res://scripts/edition_11/deployment.gd")
const MatchCommandService = preload("res://scripts/edition_11/match_command_service.gd")
const PendingDecisions = preload("res://scripts/edition_11/pending_decision_registry.gd")

var failures := 0
var dice: Array[int] = [6, 5, 2, 6, 4]

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error("FAIL: " + message)
		failures += 1

func die() -> int:
	return dice.pop_front() if not dice.is_empty() else 6

func _act(s: Dictionary, player: int, action: String, model: int = -2, target: int = -2) -> String:
	for selected: Dictionary in C.unit_choices(s, player):
		if selected.action == action and (model == -2 or selected.model == model) and (target == -2 or selected.target == target):
			var decision := PendingDecisions.current(s, ["mission-preparation", "unit-actions"])
			var payload := selected
			if not decision.is_empty():
				for option: Dictionary in decision.get("legal_options", []):
					if str(option.get("action", "")) == str(selected.get("action", "")) and int(option.get("model", -1)) == int(selected.get("model", -1)) and int(option.get("target", -1)) == int(selected.get("target", -1)):
						payload = {"_decision_type": MatchCommandService.UNIT_CHOICE_ENVELOPE, "decision_id": str(decision.get("decision_id", "")), "option_id": str(option.get("id", "")), "choice": selected}
						break
			var res := MatchCommandService.execute(s, player, {"kind": MatchCommandService.SELECT_UNIT_CHOICE, "choice": payload, "point": Vector2.ZERO, "revision": int(s.revision)}, die)
			return str(res.get("error", ""))
	return "Missing choice: " + action

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	# 1. Verify Dawn of War terrain layout geometry & non-overlapping objectives
	var dow_layout := Terrain.layout("ca-2026-27-dawn-of-war-a-v1")
	check(not dow_layout.has("error") and dow_layout.areas.size() == 6, "Dawn of War layout defines 6 bounded areas")
	var dow_obj_rects: Array[Rect2] = [
		Rect2(-3, -18, 6, 4), Rect2(-3, 14, 6, 4),
		Rect2(-23, -2, 6, 4), Rect2(17, -2, 6, 4),
		Rect2(-3, -2, 6, 4), Rect2(-9, -2, 6, 4), Rect2(3, -2, 6, 4)
	]
	for area: Dictionary in dow_layout.get("areas", []):
		var b: Rect2 = area.bounds
		check(Rect2(-30, -22, 60, 44).encloses(b), "Dawn of War area fits 60x44 board: " + str(area.name))
		for ob: Rect2 in dow_obj_rects:
			check(not b.intersects(ob), "Dawn of War area does not intersect objective bounds: " + str(area.name))

	# 2. Initialize full Chapter Approved match on Dawn of War via PreparedTraining
	var dow := P.initial_state({
		"official_mission": true,
		"deployment_map_id": "dawn-of-war",
		"primary_mission": "battlefield-dominance",
		"secondary_pair": "engage-assassination",
		"unit_abilities": true,
		"combat_doctrines": true,
		"reanimation_protocols": true,
		"awakened_dynasty": true,
		"core_stratagems": true,
		"legacy_necron_reference": true,
	}, F.selections())
	check(not dow.has("error"), "PreparedTraining initializes Dawn of War mission cleanly: " + str(dow.get("error", "")))
	if dow.has("error"):
		quit(1)
		return

	check(str(dow.mission.get("deployment_map_id", "")) == "dawn-of-war", "Mission records deployment_map_id='dawn-of-war'")
	check(str(dow.mission.get("deployment", "")) == "Dawn of War", "Mission records deployment name='Dawn of War'")
	check(str(dow.match_manifest.get("deployment_map_id", "")) == "dawn-of-war", "MatchManifest freezes deployment_map_id='dawn-of-war'")
	check(str(dow.terrain.get("id", "")) == "ca-2026-27-dawn-of-war-official-v2", "Dawn of War pairs with ca-2026-27-dawn-of-war-official-v2 terrain")

	# 3. Walk mission preparation & verify Dawn of War deployment zones (12" long edge)
	check(_act(dow, 1, "mission-terrain").is_empty(), "Dawn of War terrain roll accepted")
	check(_act(dow, 1, "mission-roles").is_empty(), "Dawn of War roles roll accepted")
	check(_act(dow, int(dow.mission.roll_winner), "mission-side", -1, int(dow.mission.roll_winner)).is_empty(), "Dawn of War attacker/defender selection accepted")
	check(_act(dow, 1, "mission-ready", -1, 1).is_empty(), "P1 Battle Ready accepted")
	check(_act(dow, 2, "mission-ready", -1, 0).is_empty(), "P2 Battle Ready accepted")

	Deployment.begin(dow)
	var att := int(dow.mission.attacker)
	var def := int(dow.mission.defender)
	check(dow.deployment.zones[att] == Rect2(-30, -22, 60, 12), "Attacker Dawn of War zone is 60x12 along south edge")
	check(dow.deployment.zones[def] == Rect2(-30, 10, 60, 12), "Defender Dawn of War zone is 60x12 along north edge")

	# 4. Verify Y-split No Man's Land predicate on Dawn of War
	var sq1 := -1
	var sq2 := -1
	for sq_id: int in dow.squads:
		if dow.squads[sq_id].owner == 1 and sq1 < 0: sq1 = sq_id
		if dow.squads[sq_id].owner == 2 and sq2 < 0: sq2 = sq_id
	for u_id: int in dow.units:
		var u: Dictionary = dow.units[u_id]
		if u.squad == sq1: u.position = Vector2(-5.0, 0.0) # In Dawn of War NML (y in [-10, 10])
		elif u.squad == sq2: u.position = Vector2(5.0, 15.0) # In Defender zone (not NML)
		elif int(u.owner) == 1: u.position = Vector2(-20.0, -16.0)
		elif int(u.owner) == 2: u.position = Vector2(20.0, 16.0)
	var nml_counts := M._no_mans_land_unit_counts(dow)
	check(int(nml_counts[1]) >= 1 and int(nml_counts[2]) == 0, "Y-split Dawn of War counts NML units accurately: " + str(nml_counts))

	# 5. Play all 5 battle rounds of scoring on Dawn of War & verify summary / end battle
	dow.first_player = 1
	dow.mission.stage = "battle"
	for rnd in range(1, 6):
		dow.round = rnd
		for actor_p in [1, 2]:
			dow.active = actor_p
			dow.turn = (rnd - 1) * 2 + actor_p
			dow.phase = "command"
			if rnd >= 2:
				dow.mission.objectives[4].controller = actor_p # Control central objective
			M.score(dow)
			dow.phase = "end_turn"
			M.score(dow)
	check(str(dow.mission.get("stage", "")) == "complete", "Dawn of War 5-round mission completes cleanly")
	check(int(dow.mission.scores[1]) > int(dow.mission.scores[2]) or int(dow.mission.primary[1]) > 0, "Dawn of War accumulates Primary/Battle Ready VP across 5 rounds")
	check("Dawn of War" in M.summary(dow), "Mission summary reports Dawn of War map name")

	# 6. Verify serialization round-trip preserves deployment_map_id and zones
	var encoded := var_to_str(dow)
	var restored: Dictionary = str_to_var(encoded)
	check(str(restored.mission.get("deployment_map_id", "")) == "dawn-of-war" and restored.deployment.zones[att] == Rect2(-30, -22, 60, 12), "Save/restore round-trip preserves Dawn of War deployment_map_id and zones")

	# 7. Verify Hammer and Anvil remains selectable & accurate alongside Dawn of War
	var ha := P.initial_state({
		"official_mission": true,
		"deployment_map_id": "hammer-and-anvil",
		"unit_abilities": true,
		"combat_doctrines": true,
		"reanimation_protocols": true,
		"awakened_dynasty": true,
		"core_stratagems": true,
		"legacy_necron_reference": true,
	}, F.selections())
	check(not ha.has("error") and str(ha.mission.get("deployment_map_id", "")) == "hammer-and-anvil" and "Hammer and Anvil" in M.summary(ha), "Hammer and Anvil remains clean and selectable")

	if failures == 0:
		print("CHAPTER APPROVED MAPS: PASS")
	else:
		print("CHAPTER APPROVED MAPS: FAIL (%d failures)" % failures)
	quit(1 if failures > 0 else 0)
