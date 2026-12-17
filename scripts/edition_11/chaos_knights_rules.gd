extends RefCounted
## Chaos Knights 11e faction rules (Harbingers of Dread 000008512, Super-heavy Walker 000008513),
## Traitoris Lance detachment (000000806), enhancements, stratagems, and datasheet ability hooks.
const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const Terrain = preload("res://scripts/edition_11/terrain.gd")
const EffectDescriptorEngine = preload("res://scripts/edition_11/effect_descriptor_engine.gd")
const Capabilities = preload("res://scripts/edition_11/capabilities.gd")
const Secondary = preload("res://scripts/edition_11/chaos_knights_secondary_detachments.gd")
const DatasheetAbilities = preload("res://scripts/edition_11/chaos_knights_unit_abilities.gd")

const DETACHMENT_ID := "traitoris-lance"
const SOURCE_DETACHMENT_ID := "000000806"

const DREAD_OPTIONS := ["despair", "doom", "darkness", "dismay", "delirium", "dominion"]

const DETACHMENTS := Secondary.DETACHMENTS
const ENHANCEMENTS := Secondary.ENHANCEMENTS
const STRATAGEMS := Secondary.STRATAGEMS

## Datasheet unit abilities implemented by chaos_knights_unit_abilities.gd and
## the existing datasheet hooks in this file.
const DATASHEET_CAPABILITIES: Array[String] = DatasheetAbilities.DATASHEET_CAPABILITIES

static func is_faction_player(state: Dictionary, player: int) -> bool:
	return Secondary.is_faction_player(state, player)

static func enable(state: Dictionary, detachments_by_owner: Dictionary = {}) -> Dictionary:
	var result := Secondary.enable(state, detachments_by_owner)
	DatasheetAbilities.ensure_state(state)
	for capability: String in DATASHEET_CAPABILITIES:
		Capabilities.admit(state, capability, DatasheetAbilities.ID)
	return result

static func enabled(state: Dictionary) -> bool:
	return Secondary.enabled(state)

static func active_detachment(state: Dictionary) -> String:
	return Secondary.active_detachment(state)

static func enhancement_allowed_for_unit(enhancement_id: String, definition_id: String, keywords: Array = []) -> bool:
	return Secondary.enhancement_allowed_for_unit(enhancement_id, definition_id, keywords)

static func grants_battleline_for_slug(detachment_id: String, slug: String) -> bool:
	return Secondary.grants_battleline_for_slug(detachment_id, slug)

static func unit_has_battleline(state: Dictionary, squad: int) -> bool:
	return Secondary.unit_has_battleline(state, squad)

static func ensure_state(state: Dictionary) -> void:
	if not state.has("chaos_knights") or not state.chaos_knights is Dictionary:
		state.chaos_knights = {}
	if not state.chaos_knights.has("active_dread") or not state.chaos_knights.active_dread is Dictionary:
		state.chaos_knights.active_dread = {}
	if not state.chaos_knights.has("victims") or not state.chaos_knights.victims is Dictionary:
		state.chaos_knights.victims = {}
	if not state.chaos_knights.has("long_leash") or not state.chaos_knights.long_leash is Dictionary:
		state.chaos_knights.long_leash = {}

static func is_chaos_knights_squad(state: Dictionary, squad: int) -> bool:
	if not state.get("squads", {}).has(squad): return false
	for id: int in state.get("units", {}):
		var unit: Dictionary = state.units[id]
		if int(unit.get("squad", -1)) != squad or int(unit.get("wounds", 0)) <= 0: continue
		for kw: Variant in unit.get("keywords", []):
			if str(kw).strip_edges().to_upper() == "CHAOS KNIGHTS": return true
	return false

static func is_traitoris_lance(state: Dictionary, player: int) -> bool:
	var det := str(state.get("detachments", {}).get(player, ""))
	if det.is_empty():
		det = str(state.get("combat_doctrines", {}).get("detachments", {}).get(player, ""))
	return det == DETACHMENT_ID

static func _slug(unit: Dictionary) -> String:
	return str(unit.get("definition_id", "")).get_slice(":", 3)

static func _has_keyword(unit: Dictionary, target_kw: String) -> bool:
	var upper := target_kw.to_upper()
	for kw: Variant in unit.get("keywords", []):
		if str(kw).strip_edges().to_upper() == upper: return true
	return false

static func _only_allied_ck(state: Dictionary, player: int) -> bool:
	var saw_ck := false
	for u_raw: Variant in state.get("units", {}).values():
		if not u_raw is Dictionary: continue
		var u: Dictionary = u_raw
		if int(u.get("owner", -1)) != player or int(u.get("wounds", 0)) <= 0: continue
		if _has_keyword(u, "CHAOS KNIGHTS"):
			saw_ck = true
			if not bool(u.get("allied_unit", false)) and not bool(state.get("squads", {}).get(int(u.get("squad", -1)), {}).get("allied_unit", false)):
				return false
	return saw_ck

static func active_dread_abilities(state: Dictionary, player: int) -> Array[String]:
	if _only_allied_ck(state, player):
		return []
	var result: Array[String] = ["deathly-terror"]
	var saved: Variant = state.get("chaos_knights", {}).get("active_dread", {}).get(player, [])
	if saved is Array:
		for item: Variant in saved:
			var s := str(item)
			if s in DREAD_OPTIONS and s not in result:
				result.append(s)
	return result

static func has_dread(state: Dictionary, player: int, dread_id: String) -> bool:
	return dread_id in active_dread_abilities(state, player)

static func select_dread_ability(state: Dictionary, player: int, dread_id: String, battle_round: int = 1) -> Dictionary:
	if _only_allied_ck(state, player):
		return {"error": "Harbingers of Dread applies only to Chaos Knights armies, not allied Dreadblades."}
	if battle_round not in [1, 3, 5]:
		return {"error": "Dread abilities can only be selected at the start of battle rounds 1, 3, or 5."}
	if dread_id not in DREAD_OPTIONS:
		return {"error": "Unsupported Dread ability: " + dread_id}
	ensure_state(state)
	var active := active_dread_abilities(state, player)
	if dread_id in active:
		return {"error": "Dread ability already active: " + dread_id}
	if not state.chaos_knights.active_dread.has(player) or not state.chaos_knights.active_dread[player] is Array:
		state.chaos_knights.active_dread[player] = []
	state.chaos_knights.active_dread[player].append(dread_id)
	return {"error": "", "active_dread": active_dread_abilities(state, player)}

static func aura_range_for(state: Dictionary, unit: Dictionary, base_range: float) -> float:
	var owner := int(unit.get("owner", -1))
	return base_range + (3.0 if has_dread(state, owner, "dominion") else 0.0)

static func unit_has_stealth(state: Dictionary, squad: int) -> bool:
	if not is_chaos_knights_squad(state, squad): return false
	if bool(state.get("squads", {}).get(squad, {}).get("allied_unit", false)): return false
	for m_id: int in Geometry.alive(state, squad):
		var enh := str(state.units[m_id].get("enhancement", state.units[m_id].get("enhancement_id", "")))
		if enh == "blessing-of-the-dark-master": return true
	var owner := int(state.squads[squad].get("owner", -1))
	return has_dread(state, owner, "darkness")

static func enemy_leadership_penalty(state: Dictionary, target_squad: int) -> int:
	if not state.get("squads", {}).has(target_squad): return 0
	var target_owner := int(state.squads[target_squad].get("owner", -1))
	var target_models := Geometry.alive(state, target_squad)
	if target_models.is_empty(): return 0
	var best := 0
	for unit: Dictionary in state.get("units", {}).values():
		var owner := int(unit.get("owner", -1))
		if owner == target_owner or int(unit.get("wounds", 0)) <= 0: continue
		if bool(unit.get("allied_unit", false)) or bool(state.get("squads", {}).get(int(unit.get("squad", -1)), {}).get("allied_unit", false)): continue
		if not _has_keyword(unit, "CHAOS KNIGHTS"): continue
		var rng := aura_range_for(state, unit, 9.0)
		var in_range := false
		for tm: int in target_models:
			if unit.get("position", Vector2.ZERO).distance_to(state.units[tm].get("position", Vector2.ZERO)) <= rng + float(unit.get("radius", 0.0)) + float(state.units[tm].get("radius", 0.0)) + Terrain.EPSILON:
				in_range = true
				break
		if in_range:
			var penalty := 1 + (1 if has_dread(state, owner, "despair") else 0)
			best = maxi(best, penalty)
	return best

static func invulnerable_save_override(unit: Dictionary, melee: bool) -> int:
	if str(unit.get("enhancement", "")) == "veil-of-medrengard" or str(unit.get("enhancement_id", "")) == "veil-of-medrengard":
		return 5 if melee else 4
	return 0

static func can_reroll_advance_and_charge(state: Dictionary, squad: int) -> bool:
	for unit: Dictionary in state.get("units", {}).values():
		if int(unit.get("squad", -1)) == squad and int(unit.get("wounds", 0)) > 0 and _slug(unit) == "war-dog-karnivore":
			return true
	return false

static func ignores_cover(state: Dictionary, squad: int, target_squad: int, melee: bool) -> bool:
	if melee or not state.get("squads", {}).has(target_squad): return false
	for unit: Dictionary in state.get("units", {}).values():
		if int(unit.get("squad", -1)) == squad and int(unit.get("wounds", 0)) > 0 and _slug(unit) == "war-dog-brigand":
			return _squad_near_any_objective(state, target_squad)
	return false

static func hit_bonus(state: Dictionary, squad: int, target_squad: int) -> int:
	if not is_chaos_knights_squad(state, squad) or not state.get("squads", {}).has(target_squad): return 0
	for unit: Dictionary in state.get("units", {}).values():
		if int(unit.get("squad", -1)) == squad and int(unit.get("wounds", 0)) > 0 and _slug(unit) == "war-dog-executioner":
			if _below_half_strength(state, target_squad): return 1
	return 0

static func wound_bonus(state: Dictionary, squad: int, target_squad: int) -> int:
	if not is_chaos_knights_squad(state, squad) or not state.get("squads", {}).has(target_squad): return 0
	var owner := int(state.squads[squad].get("owner", -1))
	var bonus := 0
	if has_dread(state, owner, "doom") and bool(state.squads[target_squad].get("battle_shocked", false)) \
			and not EffectDescriptorEngine.is_authoritative("harbingers-wound"):
		bonus += 1
	for unit: Dictionary in state.get("units", {}).values():
		if int(unit.get("squad", -1)) == squad and int(unit.get("wounds", 0)) > 0 and _slug(unit) == "war-dog-stalker":
			if _target_isolated(state, target_squad, 6.0):
				bonus += 1
				break
	return clampi(bonus, 0, 1)

static func hit_reroll_ones_from_aura(state: Dictionary, squad: int, melee: bool) -> bool:
	if not state.get("squads", {}).has(squad): return false
	var owner := int(state.squads[squad].get("owner", -1))
	var is_war_dog := false
	var squad_pos := Vector2.ZERO
	var squad_rad := 0.0
	for unit: Dictionary in state.get("units", {}).values():
		if int(unit.get("squad", -1)) == squad and int(unit.get("wounds", 0)) > 0 and _has_keyword(unit, "WAR DOG"):
			is_war_dog = true
			squad_pos = unit.get("position", Vector2.ZERO)
			squad_rad = float(unit.get("radius", 0.0))
			break
	if not is_war_dog:
		var self_source := "knight-rampager" if melee else "knight-desecrator"
		for unit: Dictionary in state.get("units", {}).values():
			if int(unit.get("squad", -1)) == squad and int(unit.get("wounds", 0)) > 0 and _slug(unit) == self_source:
				if Secondary.masters_of_the_pack_active(state, unit):
					return true
		return false
	var source_slug := "knight-rampager" if melee else "knight-desecrator"
	for unit: Dictionary in state.get("units", {}).values():
		if int(unit.get("owner", -1)) != owner or int(unit.get("wounds", 0)) <= 0: continue
		if _slug(unit) != source_slug: continue
		var rng := aura_range_for(state, unit, 9.0)
		if unit.get("position", Vector2.ZERO).distance_to(squad_pos) <= rng + float(unit.get("radius", 0.0)) + squad_rad + Terrain.EPSILON:
			return true
	return false

static func wound_reroll(state: Dictionary, squad: int, target_squad: int) -> String:
	if not state.get("squads", {}).has(target_squad): return "none"
	var owner := int(state.squads.get(squad, {}).get("owner", -1))
	for unit: Dictionary in state.get("units", {}).values():
		if int(unit.get("squad", -1)) != squad or int(unit.get("wounds", 0)) <= 0: continue
		var s := _slug(unit)
		if s == "war-dog-huntsman" and _target_has_any_keyword(state, target_squad, ["MONSTER", "VEHICLE"]):
			return "all"
		if s == "knight-ruinator" and int(state.get("chaos_knights", {}).get("victims", {}).get(owner, -1)) == target_squad:
			return "all"
	return "none"

static func bloodlust_devastating_wounds(state: Dictionary, squad: int, melee: bool) -> bool:
	if not melee or not bool(state.get("squads", {}).get(squad, {}).get("charged", false)): return false
	for unit: Dictionary in state.get("units", {}).values():
		if int(unit.get("squad", -1)) == squad and int(unit.get("wounds", 0)) > 0 and _slug(unit) == "knight-rampager":
			return true
	return false

static func ignores_hit_wound_modifiers(state: Dictionary, squad: int, target_squad: int, melee: bool) -> bool:
	if melee or not _target_has_any_keyword(state, target_squad, ["MONSTER", "VEHICLE"]): return false
	for unit: Dictionary in state.get("units", {}).values():
		if int(unit.get("squad", -1)) == squad and int(unit.get("wounds", 0)) > 0 and _slug(unit) == "knight-desecrator":
			return true
	return false

static func close_range_killers_ap_bonus(state: Dictionary, squad: int, target_squad: int) -> int:
	if not state.get("squads", {}).has(squad) or not state.get("squads", {}).has(target_squad): return 0
	var owner := int(state.squads[squad].get("owner", -1))
	var dog_pos := Vector2.ZERO
	var dog_rad := 0.0
	var is_dog := false
	for unit: Dictionary in state.get("units", {}).values():
		if int(unit.get("squad", -1)) == squad and int(unit.get("wounds", 0)) > 0 and _has_keyword(unit, "WAR DOG"):
			is_dog = true
			dog_pos = unit.get("position", Vector2.ZERO)
			dog_rad = float(unit.get("radius", 0.0))
			break
	if not is_dog: return 0
	var near_ruinator := false
	for unit: Dictionary in state.get("units", {}).values():
		if int(unit.get("owner", -1)) == owner and int(unit.get("wounds", 0)) > 0 and _slug(unit) == "knight-ruinator":
			var rng := aura_range_for(state, unit, 9.0)
			if unit.get("position", Vector2.ZERO).distance_to(dog_pos) <= rng + float(unit.get("radius", 0.0)) + dog_rad + Terrain.EPSILON:
				near_ruinator = true
				break
	if not near_ruinator: return 0
	return 1 if _is_closest_enemy(state, owner, dog_pos, dog_rad, target_squad) else 0

static func infernal_aegis_cover(state: Dictionary, defender_squad: int) -> bool:
	if not state.get("squads", {}).has(defender_squad): return false
	var owner := int(state.squads[defender_squad].get("owner", -1))
	var dog_pos := Vector2.ZERO
	var dog_rad := 0.0
	var is_dog := false
	for unit: Dictionary in state.get("units", {}).values():
		if int(unit.get("squad", -1)) == defender_squad and int(unit.get("wounds", 0)) > 0 and _has_keyword(unit, "WAR DOG"):
			is_dog = true
			dog_pos = unit.get("position", Vector2.ZERO)
			dog_rad = float(unit.get("radius", 0.0))
			break
	if not is_dog: return false
	for unit: Dictionary in state.get("units", {}).values():
		if int(unit.get("owner", -1)) == owner and int(unit.get("wounds", 0)) > 0 and _slug(unit) == "knight-tyrant":
			var rng := aura_range_for(state, unit, 6.0)
			if unit.get("position", Vector2.ZERO).distance_to(dog_pos) <= rng + float(unit.get("radius", 0.0)) + dog_rad + Terrain.EPSILON:
				return true
	return false

static func reinforcement_denial_radius(unit: Dictionary) -> float:
	return 12.0 if _slug(unit) == "knight-tyrant" else 9.0

static func _target_has_any_keyword(state: Dictionary, squad: int, wanted: Array) -> bool:
	for unit: Dictionary in state.get("units", {}).values():
		if int(unit.get("squad", -1)) != squad or int(unit.get("wounds", 0)) <= 0: continue
		for kw: Variant in wanted:
			if _has_keyword(unit, str(kw)): return true
	return false

static func _below_half_strength(state: Dictionary, squad: int) -> bool:
	var alive := Geometry.alive(state, squad)
	if alive.is_empty(): return false
	var starting := int(state.get("squads", {}).get(squad, {}).get("starting_strength", alive.size()))
	if starting <= 1:
		var u: Dictionary = state.units[alive[0]]
		var max_w := int(u.get("max_wounds", u.get("wounds", 1)))
		return int(u.get("wounds", 0)) * 2 < max_w
	return alive.size() * 2 < starting

static func _target_isolated(state: Dictionary, target_squad: int, radius: float) -> bool:
	var target_owner := int(state.get("squads", {}).get(target_squad, {}).get("owner", -1))
	var target_models := Geometry.alive(state, target_squad)
	if target_models.is_empty(): return false
	for unit: Dictionary in state.get("units", {}).values():
		if int(unit.get("owner", -1)) != target_owner or int(unit.get("squad", -1)) == target_squad or int(unit.get("wounds", 0)) <= 0: continue
		for tm: int in target_models:
			var tu: Dictionary = state.units[tm]
			var d: float = Vector2(unit.get("position", Vector2.ZERO)).distance_to(Vector2(tu.get("position", Vector2.ZERO))) - float(unit.get("radius", 0.0)) - float(tu.get("radius", 0.0))
			if d <= radius + Terrain.EPSILON:
				return false
	return true

static func _squad_near_any_objective(state: Dictionary, target_squad: int) -> bool:
	var objectives: Array = state.get("mission", {}).get("objectives", [])
	for obj: Variant in objectives:
		if not obj is Dictionary: continue
		var pos: Vector2 = obj.get("position", Vector2.ZERO)
		var rad := float(obj.get("radius", 3.0))
		for tm: int in Geometry.alive(state, target_squad):
			var u: Dictionary = state.units[tm]
			if u.get("position", Vector2.ZERO).distance_to(pos) <= rad + float(u.get("radius", 0.0)) + Terrain.EPSILON:
				return true
	return false

static func _is_closest_enemy(state: Dictionary, attacker_owner: int, origin: Vector2, origin_rad: float, target_squad: int) -> bool:
	var target_dist := INF
	var min_enemy_dist := INF
	for unit: Dictionary in state.get("units", {}).values():
		if int(unit.get("owner", -1)) == attacker_owner or int(unit.get("wounds", 0)) <= 0 or not bool(unit.get("on_battlefield", true)): continue
		var d: float = maxf(0.0, origin.distance_to(Vector2(unit.get("position", Vector2.ZERO))) - origin_rad - float(unit.get("radius", 0.0)))
		min_enemy_dist = minf(min_enemy_dist, d)
		if int(unit.get("squad", -1)) == target_squad:
			target_dist = minf(target_dist, d)
	return target_dist < INF and target_dist <= min_enemy_dist + Terrain.EPSILON
