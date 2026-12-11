extends RefCounted
const UnitPrevention = preload("res://scripts/edition_11/unit_prevention.gd")
const UnitAbilities = preload("res://scripts/edition_11/unit_abilities.gd")
const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const Terrain = preload("res://scripts/edition_11/terrain.gd")
const Traits = preload("res://scripts/edition_11/weapon_traits.gd")
const MarineEnhancements = preload("res://scripts/edition_11/stormlance_enhancements.gd")
const AncientFury = preload("res://scripts/edition_11/medusa_ancient_fury.gd")
const ChaplainGrimaldus = preload("res://scripts/edition_11/chaplain_grimaldus.gd")
const OrksWaaagh = preload("res://scripts/edition_11/orks_waaagh.gd")
const ChaosKnightsRules = preload("res://scripts/edition_11/chaos_knights_rules.gd")
const ImperialKnightsRules = preload("res://scripts/edition_11/imperial_knights_rules.gd")
const VotannRules = preload("res://scripts/edition_11/votann_rules.gd")
const StratagemEffects = preload("res://scripts/edition_11/stratagem_effects.gd")
const DrukhariRules = preload("res://scripts/edition_11/drukhari_rules.gd")
const EmperorsChildrenRules = preload("res://scripts/edition_11/emperors_children_rules.gd")
const GenestealerCultsRules = preload("res://scripts/edition_11/genestealer_cults_rules.gd")
const AdeptusCustodesRules = preload("res://scripts/edition_11/adeptus_custodes_rules.gd")
const GreenTide = preload("res://scripts/edition_11/green_tide.gd")
const LordsOfDread = preload("res://scripts/edition_11/lords_of_dread.gd")
const FactionRegistry = preload("res://scripts/edition_11/faction_registry.gd")

static func character(model: Dictionary) -> bool:
	for keyword: Variant in model.get("keywords", []):
		if str(keyword).strip_edges().to_upper() == "CHARACTER": return true
	return false

static func profile(state: Dictionary, model: int, melee: bool = false) -> Dictionary:
	var unit: Dictionary = state.units[model]
	if unit.has("attachment_role") and unit.attachment_role not in ["bodyguard", "leader", "support"]: return {"error": "Unresolved attachment role."}
	var stats: Dictionary = state.squads[unit.squad].stats
	var overrides: Variant = unit.get("defense", {})
	if not overrides is Dictionary: return {"error": "Invalid model defense profile."}
	for key: Variant in overrides:
		if key not in ["toughness", "save_target", "invulnerable_target", "melee_invulnerable_target"]: return {"error": "Unsupported model defense characteristic."}
	var result := {"error": "", "wounds_per_model": unit.max_wounds, "toughness": overrides.get("toughness", stats.toughness), "save_target": overrides.get("save_target", stats.save_target), "invulnerable_target": overrides.get("invulnerable_target", stats.get("invulnerable_target", 0)), "melee_invulnerable_target": overrides.get("melee_invulnerable_target", stats.get("melee_invulnerable_target", 0))}
	var toughness_bonus := AncientFury.toughness_bonus(state, int(unit.squad))
	if ChaplainGrimaldus.active_relic(state, int(unit.squad), "toughness"): toughness_bonus += 1
	if UnitAbilities.has(state, int(unit.squad), "blood-chalice"): toughness_bonus += 1
	var registry_toughness := FactionRegistry.hook_toughness_bonus(state, int(unit.squad))
	if toughness_bonus + registry_toughness > 0 and (result.toughness is int or result.toughness is float): result.toughness += toughness_bonus + registry_toughness
	if MarineEnhancements.flesh_is_weak_bearer(state, model) and (result.toughness is int or result.toughness is float): result.toughness += 1
	if MarineEnhancements.artificer_armour_bearer(state, model) or MarineEnhancements.armour_of_antoninus_bearer(state, model): result.save_target = mini(2, int(result.save_target))
	var gt_save := GreenTide.ardboyz_save_override(state, model)
	if gt_save > 0: result.save_target = mini(gt_save, int(result.save_target))
	var lod_save := LordsOfDread.save_override(unit)
	if lod_save > 0: result.save_target = mini(lod_save, int(result.save_target))
	if MarineEnhancements.redoubtable_machine_spirit_active(state, int(unit.squad)):
		result.invulnerable_target = 5 if int(result.invulnerable_target) == 0 else mini(5, int(result.invulnerable_target))
	if MarineEnhancements.consecrating_aura_active(state, int(unit.squad)):
		result.invulnerable_target = 5 if int(result.invulnerable_target) == 0 else mini(5, int(result.invulnerable_target))
	if UnitAbilities.enabled(state) and UnitAbilities.identity(unit) == "vanguard-veteran-squad-with-jump-packs" and unit.get("combat_shield", false): result.invulnerable_target = 5
	if UnitAbilities.enabled(state) and UnitAbilities.identity(unit) == "vanguard-veteran-squad" and unit.get("vanguard_veteran_squad_loadout", "bolt-pistol") == "storm-shield": result.invulnerable_target = 4
	if UnitAbilities.enabled(state) and UnitAbilities.identity(unit) in ["venerable-dreadnought", "wulfen-dreadnought"] and unit.get("space_wolves_blizzard_shield", false): result.invulnerable_target = 4 if int(result.invulnerable_target) == 0 else mini(4, int(result.invulnerable_target))
	if UnitAbilities.enabled(state) and UnitAbilities.identity(unit) == "deathwatch-veterans" and unit.get("deathwatch_veteran_storm_shield", false): result.invulnerable_target = 4 if int(result.invulnerable_target) == 0 else mini(4, int(result.invulnerable_target))
	if UnitAbilities.enabled(state) and UnitAbilities.identity(unit) == "thunderwolf-cavalry" and unit.get("thunderwolf_cavalry_storm_shield", false): result.invulnerable_target = 4 if int(result.invulnerable_target) == 0 else mini(4, int(result.invulnerable_target))
	if UnitAbilities.enabled(state) and UnitAbilities.identity(unit) in ["impulsor", "black-templars-impulsor"] and unit.get("impulsor_system", "none") == "shield-dome": result.invulnerable_target = 5 if int(result.invulnerable_target) == 0 else mini(5, int(result.invulnerable_target))
	if UnitAbilities.enabled(state) and UnitAbilities.identity(unit) == "lychguard" and bool(unit.get("lychguard_dispersion_shield", false)): result.invulnerable_target = 4 if int(result.invulnerable_target) == 0 else mini(4, int(result.invulnerable_target))
	var force_dome: Dictionary = state.get("unit_abilities", {}).get("force_dome", {}).get(int(unit.squad), {})
	if UnitAbilities.enabled(state) and int(force_dome.get("expires_turn", -1)) > int(state.turn):
		result.invulnerable_target = 4 if int(result.invulnerable_target) == 0 else mini(4, int(result.invulnerable_target))
	if UnitAbilities.enabled(state) and UnitAbilities.leading(state, int(unit.squad), "master-chronomancer"):
		result.invulnerable_target = 4 if int(result.invulnerable_target) == 0 else mini(4, int(result.invulnerable_target))
	if UnitAbilities.rampart_active(state, model):
		result.invulnerable_target = mini(2, int(result.invulnerable_target)) if int(result.invulnerable_target) > 0 else 2
	var riled_up_invuln := OrksWaaagh.riled_up_invulnerable(state, int(unit.get("squad", -1)))
	if riled_up_invuln > 0:
		result.invulnerable_target = riled_up_invuln if int(result.invulnerable_target) == 0 else mini(riled_up_invuln, int(result.invulnerable_target))
	var ck_invuln := ChaosKnightsRules.invulnerable_save_override(unit, melee)
	if ck_invuln > 0:
		result.invulnerable_target = ck_invuln if int(result.invulnerable_target) == 0 else mini(ck_invuln, int(result.invulnerable_target))
	var ik_invuln := ImperialKnightsRules.invulnerable_save_override(state, unit, melee)
	if ik_invuln > 0:
		result.invulnerable_target = ik_invuln if int(result.invulnerable_target) == 0 else mini(ik_invuln, int(result.invulnerable_target))
	var lov_invuln := VotannRules.invulnerable_save_override(state, unit, melee)
	if lov_invuln > 0:
		result.invulnerable_target = lov_invuln if int(result.invulnerable_target) == 0 else mini(lov_invuln, int(result.invulnerable_target))
	var generic_invuln := StratagemEffects.invuln_override(state, unit, melee)
	if generic_invuln > 0:
		result.invulnerable_target = generic_invuln if int(result.invulnerable_target) == 0 else mini(generic_invuln, int(result.invulnerable_target))
	if DrukhariRules.is_drukhari_model(unit):
		var dru_invuln := DrukhariRules.invulnerable_save_override(state, unit, melee)
		if dru_invuln == 0 and str(unit.get("definition_id", "")).get_slice(":", 3) == "archon":
			result.invulnerable_target = 0
		elif dru_invuln > 0:
			result.invulnerable_target = dru_invuln if int(result.invulnerable_target) == 0 else mini(dru_invuln, int(result.invulnerable_target))
	if GenestealerCultsRules.is_genestealer_cults_model(unit):
		var gsc_invuln := GenestealerCultsRules.invulnerable_save_override(state, unit, melee)
		if gsc_invuln > 0:
			result.invulnerable_target = gsc_invuln if int(result.invulnerable_target) == 0 else mini(gsc_invuln, int(result.invulnerable_target))
	if AdeptusCustodesRules.is_adeptus_custodes_model(unit):
		var ac_invuln := AdeptusCustodesRules.invulnerable_save_override(state, unit, melee)
		if ac_invuln > 0:
			result.invulnerable_target = ac_invuln if int(result.invulnerable_target) == 0 else mini(ac_invuln, int(result.invulnerable_target))
	var reg_invuln := FactionRegistry.hook_invulnerable_save_override(state, unit, melee)
	if reg_invuln > 0:
		result.invulnerable_target = reg_invuln if int(result.invulnerable_target) == 0 else mini(reg_invuln, int(result.invulnerable_target))
	if result.invulnerable_target == null: result.invulnerable_target = 0
	for key in ["wounds_per_model", "toughness", "save_target", "invulnerable_target", "melee_invulnerable_target"]:
		var value: Variant = result[key]
		if not (value is int or value is float) or not is_finite(value) or value != floor(value) or value < (0 if key in ["invulnerable_target", "melee_invulnerable_target"] else 1) or value > 10000: return {"error": "Invalid model defense characteristic: " + key}
	if result.melee_invulnerable_target not in [0, 2, 3, 4, 5, 6]: return {"error": "Invalid conditional model saving throw."}
	if result.save_target < 2 or result.save_target > 7 or result.invulnerable_target not in [0, 2, 3, 4, 5, 6]: return {"error": "Invalid model saving throw."}
	if not unit.wounds is int or unit.wounds < 0 or unit.wounds > result.wounds_per_model: return {"error": "Invalid model remaining wounds."}
	if melee and result.melee_invulnerable_target > 0:
		result.invulnerable_target = mini(result.invulnerable_target, result.melee_invulnerable_target) if result.invulnerable_target > 0 else result.melee_invulnerable_target
	return result

static func groups(state: Dictionary, squad: int, melee: bool = false) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var ids: Dictionary = {}
	for model: int in Geometry.alive(state, squad):
		var stats := profile(state, model, melee)
		if not stats.error.is_empty(): continue
		var is_character := character(state.units[model])
		var key := "character:%d" % model if is_character else str([stats.wounds_per_model, stats.save_target, stats.invulnerable_target])
		if not ids.has(key):
			ids[key] = result.size()
			result.append({"models": [], "character": is_character, "profile": stats})
		result[ids[key]].models.append(model)
	return result

static func defender(state: Dictionary, squad: int, melee: bool = false) -> Dictionary:
	var alive := Geometry.alive(state, squad)
	alive.sort_custom(func(a: int, b: int): return state.units[a].wounds < state.units[b].wounds if state.units[a].wounds != state.units[b].wounds else a < b)
	var wounds: Array[int] = []
	var prevention: Array = []
	var maximum := 1
	var toughness := 1
	var bodyguard_toughness := 0
	for model: int in alive:
		var stats := profile(state, model, melee)
		if not stats.error.is_empty(): return stats
		wounds.append(state.units[model].wounds)
		prevention.append(UnitPrevention.rules(state, model))
		maximum = maxi(maximum, stats.wounds_per_model)
		toughness = maxi(toughness, stats.toughness)
		var role: String = state.units[model].get("attachment_role", "leader" if character(state.units[model]) else "bodyguard")
		if role == "bodyguard": bodyguard_toughness = maxi(bodyguard_toughness, stats.toughness)
	if state.squads[squad].get("attached", false) and bodyguard_toughness > 0: toughness = bodyguard_toughness
	var allocation := groups(state, squad, melee)
	var first: Dictionary = allocation[0].profile if not allocation.is_empty() else {"save_target": 7, "invulnerable_target": 0}
	return {"error": "", "models": alive, "remaining_wounds": wounds, "prevention": prevention, "wounds_per_model": maximum, "toughness": toughness, "save_target": first.save_target, "invulnerable_target": first.invulnerable_target, "mixed": allocation.size() > 1}

static func living_group(state: Dictionary, group: Dictionary) -> Array[int]:
	var result: Array[int] = []
	for model: int in group.models:
		if state.units[model].wounds > 0: result.append(model)
	return result

static func wounded_first(state: Dictionary, models: Array) -> Array[int]:
	var wounded: Array[int] = []
	var alive: Array[int] = []
	for model: int in models:
		if state.units[model].wounds <= 0: continue
		alive.append(model)
		if state.units[model].wounds < state.units[model].max_wounds: wounded.append(model)
	return wounded if not wounded.is_empty() else alive

static func order_choices(state: Dictionary, current: Dictionary) -> Array[int]:
	var result: Array[int] = []
	var priority := 10
	for index in range(current.groups.size()):
		if index in current.order: continue
		var group: Dictionary = current.groups[index]
		var alive := living_group(state, group)
		if alive.is_empty(): continue
		var rank := 2 if group.character else 0
		var wounded := false
		for model: int in alive:
			if state.units[model].wounds < state.units[model].max_wounds: wounded = true
		if not wounded: rank += 1
		if rank < priority:
			priority = rank
			result.clear()
		if rank == priority: result.append_array(alive)
	return result

static func choose_order(current: Dictionary, model: int) -> void:
	for index in range(current.groups.size()):
		if model in current.groups[index].models:
			current.order.append(index)
			return

static func current_models(state: Dictionary, current: Dictionary, mortal: bool = false) -> Array[int]:
	var precision: int = current.get("precision", -1)
	if precision >= 0 and state.units[precision].wounds > 0: return [precision]
	if mortal:
		var ordinary: Array[int] = []
		var characters: Array[int] = []
		for model: int in Geometry.alive(state, current.target):
			if character(state.units[model]): characters.append(model)
			else: ordinary.append(model)
		return wounded_first(state, ordinary if not ordinary.is_empty() else characters)
	for index: int in current.order:
		var models := living_group(state, current.groups[index])
		if not models.is_empty(): return wounded_first(state, models)
	return []

static func precision_candidates(state: Dictionary, batch: Dictionary) -> Array[int]:
	var result: Array[int] = []
	if not batch.weapon.keywords.get("precision", false): return result
	for model: int in Geometry.alive(state, batch.target):
		if not character(state.units[model]): continue
		for source: Dictionary in batch.context.get("attack_sources", []):
			if state.units.has(source.model) and Terrain.pair(state, source.model, model).visible:
				result.append(model)
				break
	return result
