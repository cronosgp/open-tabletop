extends RefCounted
## Unit IDs are independent of player IDs. Choices are recomputed after casualties.
const Geometry = preload("res://scripts/edition_11/contact_movement.gd")

const Detection = preload("res://scripts/edition_11/detection_rules.gd")
const DrukhariRules = preload("res://scripts/edition_11/drukhari_rules.gd")
const EmperorsChildrenRules = preload("res://scripts/edition_11/emperors_children_rules.gd")
const GenestealerCultsRules = preload("res://scripts/edition_11/genestealer_cults_rules.gd")

static func first(state: Dictionary, squad: int) -> bool:
	if state.squads[squad].charged or state.squads[squad].get("fights_first", false): return true
	if state.get("unit_abilities", {}).get("implementation", "") != Detection.ABILITY_IMPLEMENTATION_ID: return false
	if DrukhariRules.fights_first(state, squad): return true
	if EmperorsChildrenRules.fights_first(state, squad): return true
	if GenestealerCultsRules.fights_first(state, squad): return true
	# Tempormortis grants the whole current unit Fights First while its source lives.
	for model: int in Geometry.alive(state, squad):
		if state.units[model].get("definition_id", "") == "40kdc:11e:adeptus-astartes:judiciar": return true
	return false

static func _spatial_extent(unit: Dictionary) -> float:
	var base_value: Variant = unit.get("base", {})
	if base_value is Dictionary:
		var base: Dictionary = base_value
		var shape := str(base.get("shape", "circle"))
		if base.has("half_length_inches") and shape in ["oval", "hull"]:
			var half_length := float(base.get("half_length_inches", 0.0))
			var half_width := float(base.get("half_width_inches", half_length))
			if shape == "oval": return maxf(half_length, half_width)
			return sqrt(half_length * half_length + half_width * half_width)
		if base.has("radius_inches"):
			return float(base.get("radius_inches"))
	return maxf(1.0, float(unit.get("radius", 10.0)))

static func engaged(state: Dictionary, squad: int) -> bool:
	var squad_record: Dictionary = state.squads[squad]
	var own_owner := int(squad_record.get("owner", -1))
	var own_ids := Geometry.alive(state, squad)
	if own_ids.is_empty(): return false
	for id: int in own_ids:
		var a: Dictionary = state.units[id]
		var a_pos: Vector2 = a.get("position", Vector2.ZERO)
		var a_elev := float(a.get("elevation", 0.0))
		var a_ext := _spatial_extent(a)
		for other: int in state.units:
			var b: Dictionary = state.units[other]
			if int(b.wounds) <= 0 or not b.get("on_battlefield", true) or int(b.owner) == own_owner: continue
			if absf(float(b.get("elevation", 0.0)) - a_elev) > Geometry.MAX_ENGAGEMENT_VERTICAL_DISTANCE + Geometry.EPSILON: continue
			var b_pos: Vector2 = b.get("position", Vector2.ZERO)
			var reach := a_ext + _spatial_extent(b) + 2.001 + Geometry.EPSILON
			if absf(a_pos.x - b_pos.x) > reach or absf(a_pos.y - b_pos.y) > reach: continue
			if Geometry.within_engagement(a, b): return true
	return false

static func eligible(state: Dictionary, squad: int) -> bool:
	return not Geometry.alive(state, squad).is_empty() and not state.squads[squad].fought and (engaged(state, squad) or state.squads[squad].was_engaged or state.squads[squad].charged or squad in state.get("reaction_queue", []))

static func pool(state: Dictionary) -> Array[int]:
	var result: Array[int] = []
	var priority: Array[int] = []
	for squad: int in state.squads:
		if state.fight_step == "pile_in":
			if squad not in state.get("pile_done", []) and not Geometry.alive(state, squad).is_empty() and (engaged(state, squad) or state.squads[squad].charged): result.append(squad)
		elif state.fight_step == "consolidate":
			if squad not in state.get("consolidate_done", []) and not Geometry.alive(state, squad).is_empty() and state.squads[squad].fight_eligible: result.append(squad)
		elif state.fight_step == "consolidation_reaction":
			if squad in state.get("reaction_queue", []) and eligible(state, squad): result.append(squad)
		elif eligible(state, squad):
			result.append(squad)
			if first(state, squad): priority.append(squad)
	if state.fight_step == "attacks" and not priority.is_empty(): result = priority
	var selected: int = state.get("fight_selected", -1)
	if selected in result and state.fight_step in ["attacks", "consolidation_reaction"]: result = [selected]
	result.sort()
	return result

static func choices(state: Dictionary, player: int) -> Array[int]:
	var result: Array[int] = []
	for squad: int in pool(state):
		if state.squads[squad].owner == player: result.append(squad)
	return result

static func choose_actor(state: Dictionary, preferred: int) -> bool:
	if not choices(state, preferred).is_empty(): state.fight_actor = preferred
	elif not choices(state, 3 - preferred).is_empty(): state.fight_actor = 3 - preferred
	else: return false
	return true
