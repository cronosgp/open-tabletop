extends RefCounted
const UnitAbilities = preload("res://scripts/edition_11/unit_abilities.gd")
## Core eligibility/lifecycle plus one explicitly custom training action.
const Morale = preload("res://scripts/edition_11/morale.gd")
const Terrain = preload("res://scripts/edition_11/terrain.gd")
const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const Objectives = preload("res://scripts/edition_11/objectives.gd")
const AncientFury = preload("res://scripts/edition_11/medusa_ancient_fury.gd")
const Scarabs = preload("res://scripts/edition_11/canoptek_scarab_swarms.gd")
const MarineEnhancements = preload("res://scripts/edition_11/stormlance_enhancements.gd")
const TemplarVows = preload("res://scripts/edition_11/templar_vows.gd")
const AdeptusCustodesRules = preload("res://scripts/edition_11/adeptus_custodes_rules.gd")
const FactionRegistry = preload("res://scripts/edition_11/faction_registry.gd")
const MissionTwists = preload("res://scripts/edition_11/mission_twists.gd")
const SECURE := "training-secure"
const SECURE_ASSET := "secure-asset"
const SABOTAGE := "sabotage"
const BOOBY_TRAP := "booby-trap"
const DECOY := "decoy"
const SENSOR_SWEEP := "sensor-sweep"
const TRIANGULATE := "triangulate"
const SURVEIL := "surveil-the-foe"
const EXTRACT_INTELLIGENCE := "extract-intelligence"
const MAINTAIN_CONTROL := "maintain-control"
const VANGUARD_OPERATION := "vanguard-operation"
## Objective-targeted Chapter Approved mission actions (Death Trap, Smoke
## and Mirrors, Locate and Deny, Triangulation, Gather Intel, Vital Link,
## Extract Relic, Vanguard Operation). Surveil the Foe targets enemy units
## and is offered separately by the dispatch layer.
const MISSION_ACTION_IDS: Array[String] = [SECURE_ASSET, SABOTAGE, BOOBY_TRAP, DECOY, SENSOR_SWEEP, TRIANGULATE, EXTRACT_INTELLIGENCE, MAINTAIN_CONTROL, VANGUARD_OPERATION]
const MISSION_ACTION_NAMES := {
	SECURE_ASSET: "Secure Asset", SABOTAGE: "Sabotage", BOOBY_TRAP: "Booby Trap",
	DECOY: "Decoy", SENSOR_SWEEP: "Sensor Sweep", TRIANGULATE: "Triangulate",
	EXTRACT_INTELLIGENCE: "Extract Intelligence", MAINTAIN_CONTROL: "Maintain Control",
	VANGUARD_OPERATION: "Vanguard Operation",
}
## Actions usable by multiple units per turn (each on a different objective).
const UNLIMITED_TARGET_ACTIONS: Array[String] = [SABOTAGE, BOOBY_TRAP, DECOY, EXTRACT_INTELLIGENCE]
const MARKER_STORES: Array[String] = ["trapped", "decoyed", "triangulated", "intel_markers", "link_markers", "locate_markers", "consecrated"]


static func _ensure_marker_store(state: Dictionary) -> void:
	if not state.get("mission", {}).get("trapped", null) is Dictionary: state.mission.trapped = {1: [], 2: []}
	for store: String in MARKER_STORES:
		if not state.mission.get(store, null) is Dictionary:
			state.mission[store] = {1: [], 2: []}
	if not state.mission.get("mission_action_started", null) is Dictionary: state.mission.mission_action_started = {}
	if not state.mission.get("surveilled", null) is Dictionary: state.mission.surveilled = {1: [], 2: []}
	if not state.mission.get("vanguard_completed", null) is Dictionary: state.mission.vanguard_completed = {1: [], 2: []}
	if not state.mission.get("sensor_swept_turn", null) is Dictionary: state.mission.sensor_swept_turn = {1: -1, 2: -1}


static func marker_count(state: Dictionary, player: int) -> int:
	_ensure_marker_store(state)
	var total := 0
	for store: String in MARKER_STORES:
		total += (state.mission[store].get(player, state.mission[store].get(str(player), [])) as Array).size()
	return total


static func remove_one_marker(state: Dictionary, prefer_player: int) -> bool:
	_ensure_marker_store(state)
	for owner: int in [prefer_player, 3 - prefer_player]:
		for store: String in MARKER_STORES:
			var markers: Array = state.mission[store].get(owner, state.mission[store].get(str(owner), []))
			if not markers.is_empty():
				markers.pop_front()
				state.mission[store][owner] = markers
				return true
	return false

static func keyword(state: Dictionary, squad: int, names: Array[String]) -> bool:
	for id: int in Morale.living(state, squad):
		if Terrain.has_keyword(state.units[id], names): return true
	return false

static func on_field(state: Dictionary, squad: int) -> bool:
	for id: int in Morale.living(state, squad):
		if state.units[id].get("on_battlefield", true): return true
	return false

static func engaged(state: Dictionary, squad: int) -> bool:
	for id: int in Morale.living(state, squad):
		for enemy: int in state.units:
			if state.units[enemy].wounds > 0 and state.units[enemy].get("on_battlefield", true) and state.units[enemy].owner != state.squads[squad].owner and Geometry.within_engagement(state.units[id], state.units[enemy]): return true
	return false

static func eligibility_error(state: Dictionary, squad: int) -> String:
	if not state.squads.has(squad) or not on_field(state, squad): return "The unit must be on the battlefield."
	var unit: Dictionary = state.squads[squad]
	if keyword(state, squad, ["aircraft", "fortification"]): return "Aircraft and Fortifications cannot start actions."
	if unit.battle_shocked and not UnitAbilities.has(state, squad, "tactical-mainstay") and not AdeptusCustodesRules.conservai_active(state, squad) and not FactionRegistry.hook_allows_action_override(state, squad): return "Battle-shocked units cannot start actions."
	var objective_control := int(unit.stats.objective_control) + AncientFury.objective_control_bonus(state, squad)
	if Scarabs.cryptek_sets_unit_oc(state, squad): objective_control = maxi(objective_control, 1)
	var lion_will: Dictionary = state.get("detachment_stratagems", {}).get("lion_will", {}).get(squad, {})
	if int(lion_will.get("turn", -1)) == int(state.get("turn", -2)) and int(lion_will.get("owner", -1)) == int(unit.get("owner", -2)): objective_control += 1
	var for_the_emperor: Dictionary = state.get("detachment_stratagems", {}).get("for_the_emperor", {}).get(squad, {})
	if int(for_the_emperor.get("turn", -1)) == int(state.get("turn", -2)) and int(for_the_emperor.get("owner", -1)) == int(unit.get("owner", -2)): objective_control += 1
	if objective_control <= 0: return "The unit needs positive OC to start an action."
	if engaged(state, squad) and not UnitAbilities.has(state, squad, "tactical-mainstay") and not AdeptusCustodesRules.conservai_active(state, squad) and not FactionRegistry.hook_allows_action_override(state, squad) and not keyword(state, squad, ["titanic"]): return "Engaged units cannot start actions."
	var action_movement_exception := UnitAbilities.has(state, squad, "flexible-asset") or MarineEnhancements.oathbound_exemplar_active(state, squad) or FactionRegistry.hook_allows_action_override(state, squad)
	var martial_pride_battleline := MissionTwists.is_active(state, "martial-pride") and keyword(state, squad, ["battleline"])
	if unit.fell_back and not action_movement_exception: return "Units that Fell Back cannot start actions this turn."
	if unit.advanced and not action_movement_exception and not martial_pride_battleline and not TemplarVows.advance_action_allowed(state, squad): return "Units that Advanced cannot start actions this turn."
	if unit.get("started_action_turn", -1) == state.turn: return "This unit already started an action this turn."
	if str(unit.get("overwatch_block", "")) == "%d:%s" % [state.turn, state.phase]: return "A unit that fired Overwatch cannot start an action until this phase ends."
	if str(unit.get("indirect_shooting_block", "")) == "%d:%s" % [state.turn, state.phase]: return "A unit that used Indirect Shooting cannot start an action until this phase ends."
	return ""

static func shooting_blocked(state: Dictionary, squad: int) -> bool:
	if int(state.squads[squad].get("firing_deck_blocked_until_turn", -1)) == int(state.get("turn", -2)): return true
	if MissionTwists.is_active(state, "martial-pride") and keyword(state, squad, ["battleline"]): return false
	return state.squads[squad].get("started_action_turn", -1) == state.turn and not UnitAbilities.has(state, squad, "tactical-mainstay") and not AdeptusCustodesRules.conservai_active(state, squad) and not keyword(state, squad, ["titanic"])

static func charge_blocked(state: Dictionary, squad: int) -> bool:
	return state.squads[squad].get("started_action_turn", -1) == state.turn or state.squads[squad].get("cannot_charge_until_turn", -1) == state.turn or state.get("unit_abilities", {}).get("used", {}).get("purgation-charge-block:%d:%d" % [squad, int(state.turn)], false)

static func targets(state: Dictionary, squad: int) -> Array[int]:
	var result: Array[int] = []
	var objectives: Array = state.get("mission", {}).get("objectives", [])
	for index in range(objectives.size()):
		if objectives[index].controller == state.squads[squad].owner and squad in Objectives.controlling_squads(state, objectives[index], Callable(Morale, "objective_control")): result.append(index)
	return result

static func mission_actions(state: Dictionary, player: int) -> Array:
	var mission: Dictionary = state.get("mission", {})
	var by_player: Variant = mission.get("actions_by_player", {})
	if by_player is Dictionary and (by_player.has(player) or by_player.has(str(player))):
		var selected: Variant = by_player.get(player, by_player.get(str(player), []))
		return selected if selected is Array else []
	return mission.get("actions", [])

static func has_mission_action(state: Dictionary, player: int, action_id: String) -> bool:
	return action_id in mission_actions(state, player)

static func _mission_action_for_squad(state: Dictionary, squad: int) -> String:
	var owner := int(state.get("squads", {}).get(squad, {}).get("owner", -1))
	for action_id: String in MISSION_ACTION_IDS:
		if has_mission_action(state, owner, action_id): return action_id
	return SECURE

static func action_targets(state: Dictionary, squad: int) -> Array[int]:
	var result: Array[int] = []
	if not state.get("squads", {}).has(squad): return result
	var owner := int(state.squads[squad].get("owner", -1))
	if _mission_action_for_squad(state, squad) == SECURE_ASSET or _mission_action_for_squad(state, squad) == SECURE: return targets(state, squad)
	var objectives: Array = state.get("mission", {}).get("objectives", [])
	var home_role := "attacker" if owner == int(state.get("mission", {}).get("attacker", 0)) else "defender"
	for index in range(objectives.size()):
		if str(objectives[index].get("role", "")) == home_role: continue
		for model: int in Morale.living(state, squad):
			if Objectives.in_range(state.units[model], objectives[index]):
				result.append(index)
				break
	return result

static func start_error(state: Dictionary, squad: int, objective: int) -> String:
	var error := eligibility_error(state, squad)
	if not error.is_empty(): return error
	var owner := int(state.squads[squad].owner)
	var action_id := _mission_action_for_squad(state, squad)
	if not has_mission_action(state, owner, action_id): return "This mission does not offer this action."
	if action_id in MISSION_ACTION_IDS:
		var objectives: Array = state.get("mission", {}).get("objectives", [])
		if objective < 0 or objective >= objectives.size(): return "Select a valid objective."
		var home_role := "attacker" if owner == int(state.mission.get("attacker", 0)) else "defender"
		if str(objectives[objective].get("role", "")) == home_role: return "This mission action cannot target your home objective."
	if state.phase != "shooting" or state.squads[squad].owner != state.active: return "Start this action during your Shooting phase."
	if not state.pending_move.is_empty() or not state.pending_contact.is_empty(): return "Finish pending placement first."
	if state.squads[squad].shot: return "A unit that has already shot this phase cannot start an action."
	if action_id not in UNLIMITED_TARGET_ACTIONS:
		for other: int in state.squads:
			if state.squads[other].owner == state.active and state.squads[other].get("started_action_turn", -1) == state.turn:
				return "This action can start once per army per turn."
	if objective not in action_targets(state, squad):
		return "Select a controlled objective within range of this unit." if action_id == SECURE_ASSET else "Select an objective within range of this unit."
	if action_id == SENSOR_SWEEP and marker_count(state, 1) + marker_count(state, 2) <= 1:
		return "Sensor Sweep cannot start when only one operation marker is on the battlefield."
	if action_id in UNLIMITED_TARGET_ACTIONS:
		_ensure_marker_store(state)
		var starts: Dictionary = state.mission.get("mission_action_started", {}).get(action_id, {})
		var player_starts: Dictionary = starts.get(owner, starts.get(str(owner), {}))
		if int(player_starts.get("turn", -1)) == int(state.turn) and objective in player_starts.get("objectives", []):
			return "Each unit that starts %s this phase must be within range of a different objective." % str(MISSION_ACTION_NAMES.get(action_id, action_id))
		if action_id == SABOTAGE:
			var sab_starts: Dictionary = state.get("mission", {}).get("sabotage_started_objectives", {})
			var sab_player: Dictionary = sab_starts.get(owner, sab_starts.get(str(owner), {}))
			if int(sab_player.get("turn", -1)) == int(state.turn) and objective in sab_player.get("objectives", []):
				return "Each unit that starts Sabotage this phase must be within range of a different objective."
	return ""

static func start(state: Dictionary, squad: int, objective: int) -> void:
	state.squads[squad].started_action_turn = state.turn
	var action_id := _mission_action_for_squad(state, squad)
	state.squads[squad].action = {"id": action_id, "objective": objective, "turn": state.turn}
	_ensure_marker_store(state)
	if action_id in UNLIMITED_TARGET_ACTIONS:
		var owner0 := int(state.squads[squad].owner)
		var all_starts: Dictionary = state.mission.mission_action_started
		var by_action: Dictionary = all_starts.get(action_id, {})
		var p_starts: Dictionary = by_action.get(owner0, by_action.get(str(owner0), {"turn": -1, "objectives": []}))
		if int(p_starts.get("turn", -1)) != int(state.turn): p_starts = {"turn": int(state.turn), "objectives": []}
		var objs: Array = p_starts.get("objectives", []).duplicate()
		if objective not in objs: objs.append(objective)
		by_action[owner0] = {"turn": int(state.turn), "objectives": objs}
		all_starts[action_id] = by_action
		state.mission.mission_action_started = all_starts
	if action_id == BOOBY_TRAP:
		# Booby Trap completes immediately: the terrain area (objective) is trapped.
		var booby_owner := int(state.squads[squad].owner)
		var trapped: Array = state.mission.trapped.get(booby_owner, state.mission.trapped.get(str(booby_owner), []))
		trapped.append({"turn": int(state.turn), "objective": objective})
		state.mission.trapped[booby_owner] = trapped
		state.squads[squad].last_action = {"id": action_id, "objective": objective, "turn": state.turn, "status": "completed"}
		state.squads[squad].action = {}
	if action_id == SABOTAGE:
		if not state.mission.get("sabotage_started_objectives", null) is Dictionary: state.mission.sabotage_started_objectives = {}
		var starts: Dictionary = state.mission.sabotage_started_objectives
		var owner := int(state.squads[squad].owner)
		var player_starts: Dictionary = starts.get(owner, starts.get(str(owner), {"turn": -1, "objectives": []}))
		if int(player_starts.get("turn", -1)) != int(state.turn): player_starts = {"turn": int(state.turn), "objectives": []}
		var selected_objectives: Array = player_starts.get("objectives", []).duplicate()
		if objective not in selected_objectives: selected_objectives.append(objective)
		starts[owner] = {"turn": int(state.turn), "objectives": selected_objectives}

## Surveil the Foe (objective action with immediate completion): select one
## enemy unit within 18" and visible to the acting unit that has not been
## surveilled this turn.
static func surveil_error(state: Dictionary, player: int, actor_squad: int, enemy_squad: int) -> String:
	if not has_mission_action(state, player, SURVEIL): return "This mission does not offer Surveil the Foe."
	if not state.squads.has(actor_squad) or int(state.squads[actor_squad].get("owner", -1)) != player: return "Select one of your units to surveil with."
	if state.phase != "shooting" or state.active != player: return "Surveil the Foe starts in your Shooting phase."
	_ensure_marker_store(state)
	for record: Dictionary in state.mission.surveilled.get(player, state.mission.surveilled.get(str(player), [])):
		if int(record.get("turn", -1)) == int(state.turn) and int(record.get("squad", -1)) == enemy_squad:
			return "That enemy unit has already been surveilled this turn."
	if not state.squads.has(enemy_squad) or int(state.squads[enemy_squad].get("owner", -1)) == player: return "Select an enemy unit."
	var seen := false
	for model: int in Morale.living(state, actor_squad):
		var sight: Dictionary = Terrain.targeting(state, model, enemy_squad)
		if bool(sight.get("visible", false)) and float(sight.get("distance", 999.0)) <= 18.001:
			seen = true
			break
	if not seen: return "Surveil requires an enemy unit within 18 inches and visible to your unit."
	return ""


static func record_surveil(state: Dictionary, player: int, actor_squad: int, enemy_squad: int) -> void:
	_ensure_marker_store(state)
	var records: Array = state.mission.surveilled.get(player, state.mission.surveilled.get(str(player), []))
	records.append({"turn": int(state.turn), "squad": enemy_squad, "by": actor_squad})
	state.mission.surveilled[player] = records


static func interrupt(state: Dictionary, squad: int, reason: String) -> void:
	var action: Dictionary = state.squads[squad].get("action", {})
	if action.is_empty(): return
	state.squads[squad].last_action = {"id": action.id, "objective": action.objective, "turn": action.turn, "status": "failed", "reason": reason}
	state.squads[squad].action = {}
	state.events.append({"revision": state.revision + 1, "message": "%s action failed: %s." % [state.squads[squad].name, reason]})

static func reconcile(state: Dictionary) -> void:
	for squad: int in state.squads:
		if state.squads[squad].get("action", {}).is_empty(): continue
		if not on_field(state, squad): interrupt(state, squad, "unit destroyed or left battlefield")
		elif state.squads[squad].battle_shocked and not UnitAbilities.has(state, squad, "tactical-mainstay"): interrupt(state, squad, "unit became battle-shocked")

static func complete_end_turn(state: Dictionary) -> void:
	reconcile(state)
	for squad: int in state.squads:
		var action: Dictionary = state.squads[squad].get("action", {})
		if action.is_empty() or action.turn != state.turn: continue
		var owner_now := int(state.squads[squad].owner)
		if str(action.id) == VANGUARD_OPERATION:
			# Completes at end of turn if no enemy units are within the terrain area.
			var enemy_inside := false
			for enemy_model: int in state.units:
				var enemy_unit: Dictionary = state.units[enemy_model]
				if int(enemy_unit.get("owner", -1)) == owner_now or int(enemy_unit.get("wounds", 0)) <= 0 or not bool(enemy_unit.get("on_battlefield", true)): continue
				if Objectives.in_range(enemy_unit, state.mission.objectives[int(action.objective)]):
					enemy_inside = true
					break
			if enemy_inside:
				interrupt(state, squad, "enemy units remain within the chosen terrain area")
				continue
			_ensure_marker_store(state)
			var vanguard_done: Array = state.mission.vanguard_completed.get(owner_now, state.mission.vanguard_completed.get(str(owner_now), []))
			vanguard_done.append({"turn": int(state.turn), "objective": int(action.objective), "squad": squad})
			state.mission.vanguard_completed[owner_now] = vanguard_done
			state.squads[squad].last_action = {"id": action.id, "objective": action.objective, "turn": action.turn, "status": "completed"}
			state.squads[squad].action = {}
			state.events.append({"revision": state.revision + 1, "message": "%s completed Vanguard Operation at %s." % [state.squads[squad].name, state.mission.objectives[int(action.objective)].name]})
			continue
		if action.objective not in targets(state, squad):
			interrupt(state, squad, "unit no longer controls the chosen objective from within range")
			continue
		if str(action.id) == SECURE_ASSET:
			state.mission.asset_secured_turn[state.squads[squad].owner] = state.turn
		elif str(action.id) in [DECOY, TRIANGULATE, EXTRACT_INTELLIGENCE, MAINTAIN_CONTROL]:
			_ensure_marker_store(state)
			var store_name: String = {DECOY: "decoyed", TRIANGULATE: "triangulated", EXTRACT_INTELLIGENCE: "intel_markers", MAINTAIN_CONTROL: "link_markers"}[str(action.id)]
			var markers: Array = state.mission[store_name].get(owner_now, state.mission[store_name].get(str(owner_now), []))
			if str(action.id) == EXTRACT_INTELLIGENCE:
				markers.append({"turn": int(state.turn), "objective": int(action.objective)})
				state.mission[store_name][owner_now] = markers
			elif int(action.objective) not in markers:
				markers.append(int(action.objective))
				state.mission[store_name][owner_now] = markers
		elif str(action.id) == SENSOR_SWEEP:
			_ensure_marker_store(state)
			remove_one_marker(state, 3 - owner_now)
			state.mission.sensor_swept_turn[owner_now] = int(state.turn)
		elif str(action.id) == SABOTAGE:
			if not state.mission.get("sabotage_committed_units", null) is Dictionary: state.mission.sabotage_committed_units = {1: [], 2: []}
			var owner := int(state.squads[squad].owner)
			var committed: Array = state.mission.sabotage_committed_units.get(owner, state.mission.sabotage_committed_units.get(str(owner), []))
			committed.append({"turn": int(state.turn), "squad": squad})
			state.mission.sabotage_committed_units[owner] = committed
		else:
			var error := Objectives.secure(state, action.objective, state.squads[squad].owner)
			if not error.is_empty():
				interrupt(state, squad, error)
				continue
		state.squads[squad].last_action = {"id": action.id, "objective": action.objective, "turn": action.turn, "status": "completed"}
		state.squads[squad].action = {}
		var action_name: String = MISSION_ACTION_NAMES.get(str(action.id), "Secure Ground")
		state.events.append({"revision": state.revision + 1, "message": "%s completed %s at %s." % [state.squads[squad].name, action_name, state.mission.objectives[action.objective].name]})
