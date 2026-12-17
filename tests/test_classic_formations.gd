extends SceneTree
## Classic formations & battles: every built-in formation must pass roster
## validation, 23-faction TrainingRoster admission and matched-play legality,
## and every curated battle (both orientations) must materialize through
## PreparedTraining with Warlord/Leader declarations applied.

const Classic = preload("res://scripts/edition_11/classic_formations.gd")
const Training = preload("res://scripts/edition_11/training_roster.gd")
const Roster = preload("res://scripts/army_roster.gd")
const ArmyLegality = preload("res://scripts/edition_11/army_legality.gd")
const DetachmentCatalog = preload("res://scripts/edition_11/detachment_catalog.gd")
const BaseGeometry = preload("res://scripts/edition_11/base_geometry.gd")
const Terrain = preload("res://scripts/edition_11/terrain.gd")
const Prepared = preload("res://scripts/edition_11/prepared_training.gd")
const Combat = preload("res://scripts/edition_11/combat_scenario.gd")
const SoloAi = preload("res://scripts/ai/solo_ai_controller.gd")

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error("FAIL: " + message)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var starters: Array = Classic.all_formations("starter")
	var classics: Array = Classic.all_formations("classic")
	var strike_forces: Array = Classic.all_formations("strike_force")
	var battles: Array = Classic.all_battles()
	check(starters.size() == 8, "8 starter formations (got %d)" % starters.size())
	check(classics.size() == 27, "27 classic formations (got %d)" % classics.size())
	check(strike_forces.size() == 10, "10 Strike Force formations (got %d)" % strike_forces.size())
	check(battles.size() == 18, "18 curated battles (got %d)" % battles.size())
	check(Classic.all_battles("strike_force").size() == 5, "5 Strike Force battles (got %d)" % Classic.all_battles("strike_force").size())
	check(Training.presets().size() == 3, "Legacy presets stay exactly the original three")
	check(str(Training.presets()[0].get("id", "")) == "reference:core-v2:Space Marines", "Legacy reference preset identity unchanged")
	check(Training.classic_presets().size() == 45, "classic_presets exposes all 45 formations")
	var classic_factions: Dictionary = {}
	for formation_var: Variant in classics:
		var formation: Dictionary = formation_var
		classic_factions[str(formation.get("faction", ""))] = true
	check(classic_factions.size() == 23, "Classic tier covers all 23 factions (got %d)" % classic_factions.size())

	for formation_var: Variant in Classic.all_formations():
		var formation: Dictionary = formation_var
		var fid := str(formation.get("id", ""))
		var list: Dictionary = Classic.to_roster_list(fid)
		check(str(list.get("error", "")).is_empty(), "%s builds: %s" % [fid, str(list.get("error", ""))])
		if not str(list.get("error", "")).is_empty():
			continue
		var validation := Roster.validate(list)
		check(validation.is_empty(), "%s Roster.validate: %s" % [fid, validation])
		check(not str(list.get("warlord_model_id", "")).is_empty(), "%s pre-binds a Warlord" % fid)
		var raw_attachments: Array = formation.get("leader_attachments", []) if formation.get("leader_attachments", []) is Array else []
		check((list.get("leader_assignments", []) as Array).size() == raw_attachments.size(), "%s pre-binds every verified Leader attachment (%d/%d)" % [fid, (list.get("leader_assignments", []) as Array).size(), raw_attachments.size()])
		var report: Dictionary = Training.inspect(list, {}, true)
		check(str(report.get("error", "")).is_empty(), "%s TrainingRoster.inspect admits: %s" % [fid, str(report.get("error", ""))])
		if not str(report.get("error", "")).is_empty():
			continue
		check(int(report.get("selection", {}).get("schema_version", 0)) == 2, "%s admits as schema_version 2" % fid)
		check(int(report.get("total", 0)) <= int(formation.get("points_limit", 0)), "%s within %d pts (total %d)" % [fid, int(formation.get("points_limit", 0)), int(report.get("total", 0))])
		var admitted: Dictionary = Training.admit_current_catalog(list)
		check(str(admitted.get("error", "")).is_empty(), "%s admit_current_catalog: %s" % [fid, str(admitted.get("error", ""))])
		var formation_detachments: Array = report.get("selection", {}).get("detachments", []) if report.get("selection", {}) is Dictionary else []
		check(not formation_detachments.is_empty(), "%s selection forwards detachment list" % fid)
		var legality: Dictionary = ArmyLegality.evaluate_selection(report, {"detachment_id": str(formation.get("detachment_id", "")), "detachments": formation_detachments, "legality_mode": "matched_play"})
		check(bool(legality.get("valid", false)) and (legality.get("errors", []) as Array).is_empty(), "%s matched-play legality: %s" % [fid, str(legality.get("errors", []))])
		if str(formation.get("tier", "")) == "strike_force":
			check(str(formation.get("category", "")) == "strike_force" and int(formation.get("points_limit", 0)) == 2000, "%s uses strike_force / 2000 pts" % fid)
			var det_ids: Array = formation.get("detachment_ids", [])
			check(det_ids.size() >= 1 and det_ids.size() <= 4, "%s multi-detachment list within 4 entries" % fid)
			var dp_total := 0
			for det_id: Variant in det_ids:
				var det_record: Dictionary = DetachmentCatalog.detachment_for(str(formation.get("faction", "")), str(det_id))
				check(not det_record.is_empty(), "%s detachment %s resolves" % [fid, str(det_id)])
				dp_total += int(det_record.get("dp", 0))
			check(dp_total <= 4, "%s detachment DP total %d <= 4" % [fid, dp_total])
			var has_allies := false
			for entry_var: Variant in formation.get("entries", []):
				if entry_var is Dictionary and not str((entry_var as Dictionary).get("faction", formation.get("faction", ""))).is_empty() and str((entry_var as Dictionary).get("faction", formation.get("faction", ""))) != str(formation.get("faction", "")):
					has_allies = true
			if has_allies:
				check(bool(list.get("allow_allies", false)), "%s allied entries enable allow_allies" % fid)
				check(not (formation.get("ally_contracts", []) as Array).is_empty(), "%s declares ally contract metadata" % fid)
			check(formation.get("warlord_slug") in formation.get("entries", []).map(func(e: Variant) -> String: return str((e as Dictionary).get("slug", ""))), "%s retains its Warlord slug" % fid)
		print("FORMATION %s total=%d/%d attach=%d dets=%s" % [fid, int(report.get("total", 0)), int(formation.get("points_limit", 0)), (list.get("leader_assignments", []) as Array).size(), str(formation_detachments)])

	for battle_var: Variant in battles:
		var battle: Dictionary = battle_var
		var bid := str(battle.get("id", ""))
		var is_skirmish := str(battle.get("tier", "")) == "skirmish"
		var expected_layout := str(battle.get("terrain_layout", ""))
		var expected_deployment := str(battle.get("deployment_map_id", ""))
		for swapped: bool in [false, true]:
			var config: Dictionary = Classic.battle_launch_config(bid, swapped)
			check(str(config.get("error", "")).is_empty(), "%s config swapped=%s: %s" % [bid, str(swapped), str(config.get("error", ""))])
			if not str(config.get("error", "")).is_empty():
				continue
			check(str(config.get("terrain_layout", "")) == expected_layout, "%s config declares board %s" % [bid, expected_layout])
			check(bool(config.get("official_mission", false)) == (not is_skirmish), "%s official mission flag matches tier" % bid)
			var config_options: Dictionary = config.get("options", {}) if config.get("options", {}) is Dictionary else {}
			check(str(config_options.get("terrain_layout", "")) == expected_layout, "%s options carry terrain layout" % bid)
			check(not bool(config_options.get("checked_rosters", true)), "%s stays on current catalog options" % bid)
			for option_key: String in ["manual_allocation", "unit_abilities", "combat_doctrines", "reanimation_protocols", "awakened_dynasty", "core_stratagems", "movement_rerolls", "attack_rerolls", "save_rerolls", "damage_rerolls", "hazard_rerolls", "count_rerolls", "escape_rerolls"]:
				check(bool(config_options.get(option_key, false)), "%s enables %s" % [bid, option_key])
			var detachment_options: Dictionary = config.get("detachment_options", {}) if config.get("detachment_options", {}) is Dictionary else {}
			check(detachment_options.has(1) and detachment_options.has(2), "%s returns per-player detachment options" % bid)
			check(config_options.get("detachments", {}) is Dictionary and (config_options.get("detachments", {}) as Dictionary).has(1) and (config_options.get("detachments", {}) as Dictionary).has(2), "%s options populate multi-detachment map" % bid)
			var state: Dictionary = Prepared.initial_state(config.get("options", {}), config.get("selections", {}))
			check(not state.has("error"), "%s initial_state swapped=%s: %s" % [bid, str(swapped), str(state.get("error", ""))])
			if state.has("error"):
				continue
			check(str(state.get("terrain", {}).get("id", "")) == expected_layout, "%s state compiles board %s" % [bid, expected_layout])
			var manifest: Dictionary = state.get("match_manifest", {}) if state.get("match_manifest", {}) is Dictionary else {}
			check(str(manifest.get("terrain_layout", "")) == expected_layout, "%s manifest records board %s" % [bid, expected_layout])
			if is_skirmish:
				check(not Combat.Mission.enabled(state), "%s skirmish uses streamlined five-round scoring, not the CA deck" % bid)
				check((state.get("board_size", Vector2.ZERO) as Vector2).is_equal_approx(Vector2(43, 43)), "%s skirmish board is 43x43" % bid)
				var wall_overlaps := 0
				for model_id: int in state.units:
					var model_unit: Dictionary = state.units[model_id]
					for area_var: Variant in state.terrain.get("areas", []):
						if not area_var is Dictionary: continue
						for feature_var: Variant in (area_var as Dictionary).get("features", []):
							if not feature_var is Dictionary: continue
							var feature: Dictionary = feature_var
							if not bool(feature.get("blocks_end", false)): continue
							if BaseGeometry.overlaps_polygon(model_unit, Terrain._feature_polygon(feature), 0.005):
								wall_overlaps += 1
				check(wall_overlaps == 0, "%s skirmish preview squads spawn clear of terrain walls (overlaps %d)" % [bid, wall_overlaps])
			else:
				check(Combat.Mission.enabled(state), "%s classic battle enables Chapter Approved mission scoring" % bid)
				check((state.get("board_size", Vector2.ZERO) as Vector2).is_equal_approx(Vector2(60, 44)), "%s classic board is 60x44" % bid)
				var mission: Dictionary = state.get("mission", {}) if state.get("mission", {}) is Dictionary else {}
				check(str(mission.get("deployment_map_id", "")) == expected_deployment, "%s mission uses exact deployment map %s" % [bid, expected_deployment])
				check(str(mission.get("terrain_layout", "")) == expected_layout, "%s mission uses exact official board" % bid)
				check(int(mission.get("rounds", 0)) == 5, "%s classic mission is five battle rounds" % bid)
				var objectives: Array = mission.get("objectives", []) if mission.get("objectives", []) is Array else []
				check(objectives.size() >= 5, "%s classic mission places objectives" % bid)
			var warlords: Dictionary = state.get("unit_abilities", {}).get("warlords", {}) if state.get("unit_abilities", {}) is Dictionary else {}
			check(warlords.has(1) and warlords.has(2), "%s warlords applied swapped=%s" % [bid, str(swapped)])
			var formation_ids: Dictionary = config.get("formation_ids", {}) if config.get("formation_ids", {}) is Dictionary else {}
			for owner: int in [1, 2]:
				var expected_attachments := (Classic.formation_by_id(str(formation_ids.get(owner, ""))).get("leader_attachments", []) as Array).size()
				var attached := 0
				var squads: Dictionary = state.get("squads", {}) if state.get("squads", {}) is Dictionary else {}
				for squad_id: Variant in squads:
					var squad: Dictionary = squads[squad_id] if squads[squad_id] is Dictionary else {}
					if int(squad.get("owner", -1)) == owner and bool(squad.get("attached", false)):
						attached += 1
				check(attached == expected_attachments, "%s P%d applies %d Leader attachments (got %d)" % [bid, owner, expected_attachments, attached])
			var expected_marines: Dictionary = config.get("marine_detachments", {})
			var setup_options: Dictionary = state.get("saved_army_setup", {}).get("options", {}) if state.get("saved_army_setup", {}) is Dictionary else {}
			if expected_marines.values().any(func(v: Variant) -> bool: return str(v) != "none"):
				check(setup_options.get("marine_detachments", {}) == expected_marines, "%s marine detachments recorded swapped=%s" % [bid, str(swapped)])
			var expected_chapters: Dictionary = config.get("marine_chapters", {})
			if expected_chapters.values().any(func(v: Variant) -> bool: return not str(v).is_empty()):
				var active_chapters: Dictionary = state.get("marine_chapters", {}) if state.get("marine_chapters", {}) is Dictionary else {}
				for owner: int in [1, 2]:
					var keyword := str(expected_chapters.get(owner, ""))
					if not keyword.is_empty():
						check(str(active_chapters.get(owner, "")) == keyword, "%s P%d chapter %s active" % [bid, owner, keyword])
	print("BATTLES launched (normal+swapped)")

	# Bounded Solo AI smoke: starter skirmish and a full 16-piece classic
	# Incursion battle must clear deployment and turn transitions without
	# command errors or deadlocks (stop once round-one Movement is reached).
	for bid: String in ["battle:skirmish-pariah-nexus", "battle:classic-armageddon"]:
		var config: Dictionary = Classic.battle_launch_config(bid, false)
		check(str(config.get("error", "")).is_empty(), "%s AI smoke config" % bid)
		if not str(config.get("error", "")).is_empty():
			continue
		var state: Dictionary = Prepared.initial_state(config.get("options", {}), config.get("selections", {}))
		check(not state.has("error"), "%s AI smoke state: %s" % [bid, str(state.get("error", ""))])
		if state.has("error"):
			continue
		var rng := RandomNumberGenerator.new()
		rng.seed = 4242
		var roller := func() -> int: return rng.randi_range(1, 6)
		var bots := {1: SoloAi.new(), 2: SoloAi.new()}
		var steps := 0
		var failure := ""
		var start_revision := int(state.get("revision", 0))
		var reached_movement := false
		while steps < 200:
			if int(state.get("test_winner", 0)) != 0 or int(state.get("round", 1)) > 5:
				break
			if str(state.get("phase", "")) == "movement" and int(state.get("round", 1)) == 1:
				reached_movement = true
				break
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
		check(failure.is_empty(), "%s Solo AI smoke progresses without deadlock (step %d): %s" % [bid, steps, failure])
		check(reached_movement, "%s Solo AI smoke reaches round-one Movement (step %d, phase %s)" % [bid, steps, str(state.get("phase", ""))])
		check(int(state.get("revision", 0)) > start_revision, "%s Solo AI smoke advances revision" % bid)
		print("AI SMOKE %s steps=%d phase=%s round=%s" % [bid, steps, str(state.get("phase", "")), str(state.get("round", 1))])

	if failures == 0:
		print("CLASSIC FORMATIONS: PASS")
	else:
		print("CLASSIC FORMATIONS: FAIL (%d failures)" % failures)
	quit(1 if failures > 0 else 0)
