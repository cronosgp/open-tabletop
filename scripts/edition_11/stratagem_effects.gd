extends RefCounted
## Consuming layer for module stratagem activations (Milestone C follow-up).
## Reads each faction module's recorded active_stratagems bucket plus its
## STRATAGEM_EFFECTS table (derived from verified Wahapedia 11e card texts)
## and exposes the combat primitives AttackPlan / DefenderGroups /
## UnitPrevention / UnitAbilities already model: hit/wound modifiers,
## rerolls, critical-hit thresholds, weapon keywords/profile modifiers,
## Feel No Pain entries, damage reduction, invulnerable saves, AP worsening.
## Leaf module: faction scripts are loaded by path at runtime (no preload
## cycle with FactionRegistry or the ten consumer modules).

const MODULES := {
	"Tyranids": ["tyranids", "res://scripts/edition_11/tyranids_rules.gd"],
	"T'au Empire": ["tau_empire", "res://scripts/edition_11/tau_empire_rules.gd"],
	"Chaos Space Marines": ["chaos_space_marines", "res://scripts/edition_11/chaos_space_marines_rules.gd"],
	"Thousand Sons": ["thousand_sons", "res://scripts/edition_11/thousand_sons_rules.gd"],
	"Adepta Sororitas": ["adepta_sororitas", "res://scripts/edition_11/adepta_sororitas_rules.gd"],
	"Adeptus Mechanicus": ["adeptus_mechanicus", "res://scripts/edition_11/adeptus_mechanicus_rules.gd"],
	"Aeldari": ["aeldari", "res://scripts/edition_11/aeldari_rules.gd"],
	"Astra Militarum": ["astra_militarum", "res://scripts/edition_11/astra_militarum_rules.gd"],
	"Death Guard": ["death_guard", "res://scripts/edition_11/death_guard_rules.gd"],
	"World Eaters": ["world_eaters", "res://scripts/edition_11/world_eaters_rules.gd"],
	"Chaos Daemons": ["chaos_daemons", "res://scripts/edition_11/chaos_daemons_rules.gd"],
	"Drukhari": ["drukhari_rules", "res://scripts/edition_11/drukhari_rules.gd"],
	"Imperial Agents": ["imperial_agents", "res://scripts/edition_11/imperial_agents_rules.gd"],
	"Necrons": ["necron_rules", "res://scripts/edition_11/necron_rules.gd"],
	"Leagues of Votann Secondary": ["votann", "res://scripts/edition_11/votann_secondary_detachments.gd"],
}

static var _table_cache: Dictionary = {}


static func _table_for(path: String, const_name: String = "STRATAGEM_EFFECTS") -> Dictionary:
	var cache_key := path + "|" + const_name
	if _table_cache.has(cache_key):
		return _table_cache[cache_key]
	var result: Dictionary = {}
	var script: Variant = load(path)
	if script != null and script.has_method("get_script_constant_map"):
		var constants: Variant = script.call("get_script_constant_map")
		if constants is Dictionary:
			var table: Variant = (constants as Dictionary).get(const_name, {})
			if table is Dictionary:
				result = table
	_table_cache[cache_key] = result
	return result


static func _duration_ok(effect: Dictionary, entry: Dictionary, state: Dictionary) -> bool:
	match str(effect.get("duration", "phase")):
		"battle":
			return true
		"turn":
			return int(entry.get("turn", -1)) == int(state.get("turn", 1))
		_:
			var phase_key := str(entry.get("phase_key", ""))
			if not phase_key.is_empty():
				return phase_key == "%d:%s" % [int(state.get("turn", 1)), str(state.get("phase", ""))]
			return int(entry.get("turn", -1)) == int(state.get("turn", 1)) and str(entry.get("phase", "")) == str(state.get("phase", ""))


static func _melee_ok(effect: Dictionary, melee: bool) -> bool:
	if bool(effect.get("melee_only", false)):
		return melee
	if bool(effect.get("ranged_only", false)):
		return not melee
	return true


## All live effect dicts for a squad from every module bucket.
static func effects_for(state: Dictionary, squad: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if squad < 0 or not state.get("squads", {}).has(squad):
		return out
	for faction: String in MODULES:
		var info: Array = MODULES[faction]
		var state_key: String = info[0]
		var bucket_root: Variant = state.get(state_key, null)
		if not bucket_root is Dictionary:
			continue
		var bucket: Variant = (bucket_root as Dictionary).get("active_stratagems", null)
		if not bucket is Dictionary:
			continue
		var entries: Variant = (bucket as Dictionary).get(squad, (bucket as Dictionary).get(str(squad), {}))
		if not entries is Dictionary:
			continue
		var table := _table_for(str(info[1]))
		for stratagem_id_var: Variant in (entries as Dictionary).keys():
			var stratagem_id := str(stratagem_id_var)
			var effect: Variant = table.get(stratagem_id, null)
			if not effect is Dictionary:
				continue
			var entry: Dictionary = (entries as Dictionary)[stratagem_id_var]
			if _duration_ok(effect, entry, state):
				out.append(effect)
	return out


static func _sum_int(state: Dictionary, squad: int, field: String, melee: bool) -> int:
	var total := 0
	for effect: Dictionary in effects_for(state, squad):
		if _melee_ok(effect, melee):
			total += int(effect.get(field, 0))
	return total


static func hit_modifier(state: Dictionary, squad: int, melee: bool) -> int:
	return _sum_int(state, squad, "hit_modifier", melee)


static func wound_modifier(state: Dictionary, squad: int, melee: bool) -> int:
	return _sum_int(state, squad, "wound_modifier", melee)


static func _sum_int_once(state: Dictionary, squad: int, field: String) -> int:
	var total := 0
	for effect: Dictionary in effects_for(state, squad):
		if effect.has(field):
			total += int(effect[field])
	return total


static func hit_modifier_against(state: Dictionary, target_squad: int) -> int:
	return _sum_int_once(state, target_squad, "hit_modifier_against")


static func wound_modifier_against(state: Dictionary, target_squad: int) -> int:
	return _sum_int_once(state, target_squad, "wound_modifier_against")


## Set-stage skill readers (11e §04: Set applies before Add/Sub). Returns 0
## when no live effect sets the characteristic; multiple Sets take the best
## (lowest target), matching crit_threshold's deterministic override rule.
static func _set_skill(state: Dictionary, squad: int, field: String, melee: bool) -> int:
	var result := 0
	for effect: Dictionary in effects_for(state, squad):
		if _melee_ok(effect, melee) and effect.has(field):
			var candidate := int(effect[field])
			if candidate > 0 and (result == 0 or candidate < result):
				result = candidate
	return result


static func set_ballistic_skill(state: Dictionary, squad: int, melee: bool) -> int:
	return _set_skill(state, squad, "set_ballistic_skill", melee)


static func set_weapon_skill(state: Dictionary, squad: int, melee: bool) -> int:
	return _set_skill(state, squad, "set_weapon_skill", melee)


static func crit_threshold(state: Dictionary, squad: int, melee: bool, current: int = 6) -> int:
	var result := current
	for effect: Dictionary in effects_for(state, squad):
		if _melee_ok(effect, melee) and effect.has("crit_threshold"):
			result = mini(result, int(effect.crit_threshold))
	return result


static func _combine(current: String, additional: String) -> String:
	if current == "all" or additional == "all":
		return "all"
	if current == "ones" or additional == "ones":
		return "ones"
	return current


static func hit_reroll_mode(state: Dictionary, squad: int, melee: bool) -> String:
	var result := "none"
	for effect: Dictionary in effects_for(state, squad):
		if _melee_ok(effect, melee) and effect.has("hit_reroll"):
			result = _combine(result, str(effect.hit_reroll))
	return result


static func wound_reroll_mode(state: Dictionary, squad: int, melee: bool) -> String:
	var result := "none"
	for effect: Dictionary in effects_for(state, squad):
		if _melee_ok(effect, melee) and effect.has("wound_reroll"):
			result = _combine(result, str(effect.wound_reroll))
	return result


static func apply_to_profile(state: Dictionary, squad: int, profile: Dictionary, melee: bool, target_squad: int = -1) -> void:
	for effect: Dictionary in effects_for(state, squad):
		if not _melee_ok(effect, melee):
			continue
		for kw_var: Variant in effect.get("keywords", []):
			var kw := str(kw_var)
			if kw.begins_with("sustained-hits:"):
				profile.keywords["sustained-hits"] = maxi(int(profile.keywords.get("sustained-hits", 0)), int(kw.trim_prefix("sustained-hits:")))
			elif kw == "sustained-hits":
				profile.keywords["sustained-hits"] = maxi(int(profile.keywords.get("sustained-hits", 0)), 1)
			else:
				profile.keywords[kw] = true
		if effect.has("ap_improve"):
			profile.ap = int(profile.get("ap", 0)) - int(effect.ap_improve)
		if effect.has("strength_modifier") and profile.get("strength", null) is int:
			profile.strength = int(profile.strength) + int(effect.strength_modifier)
		if effect.has("damage_modifier"):
			if profile.get("damage", null) is int:
				profile.damage = maxi(0, int(profile.damage) + int(effect.damage_modifier))
		if effect.has("attacks_modifier") and profile.get("attacks", null) is int:
			profile.attacks = maxi(0, int(profile.attacks) + int(effect.attacks_modifier))
	if target_squad >= 0:
		var worsen := 0
		for effect2: Dictionary in effects_for(state, target_squad):
			worsen += int(effect2.get("worsen_ap", 0))
		if worsen != 0:
			profile.ap = int(profile.get("ap", 0)) + worsen


static func worsen_ap(state: Dictionary, target_squad: int) -> int:
	return _sum_int_once(state, target_squad, "worsen_ap")


static func fnp_entries(state: Dictionary, model_id: int) -> Array:
	var out: Array = []
	if not state.get("units", {}).has(model_id):
		return out
	var squad := int(state.units[model_id].get("squad", -1))
	for effect: Dictionary in effects_for(state, squad):
		if effect.has("fnp"):
			var entry := {"target": int(effect.fnp), "against": "mortal" if bool(effect.get("fnp_mortal_only", false)) else "any"}
			if entry not in out:
				out.append(entry)
	return out


static func damage_reduction(state: Dictionary, model_id: int, _damage_kind: String = "normal") -> int:
	if not state.get("units", {}).has(model_id):
		return 0
	var squad := int(state.units[model_id].get("squad", -1))
	return _sum_int_once(state, squad, "damage_reduction")


## Movement/eligibility flags from STRATAGEM_FLAGS tables (same buckets).
static func flags_for(state: Dictionary, squad: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if squad < 0 or not state.get("squads", {}).has(squad):
		return out
	for faction: String in MODULES:
		var info: Array = MODULES[faction]
		var state_key: String = info[0]
		var bucket_root: Variant = state.get(state_key, null)
		if not bucket_root is Dictionary:
			continue
		var bucket: Variant = (bucket_root as Dictionary).get("active_stratagems", null)
		if not bucket is Dictionary:
			continue
		var entries: Variant = (bucket as Dictionary).get(squad, (bucket as Dictionary).get(str(squad), {}))
		if not entries is Dictionary:
			continue
		var table := _table_for(str(info[1]), "STRATAGEM_FLAGS")
		if table.is_empty():
			continue
		for stratagem_id_var: Variant in (entries as Dictionary).keys():
			var flag_entry: Variant = table.get(str(stratagem_id_var), null)
			if flag_entry is Dictionary and _duration_ok(flag_entry, (entries as Dictionary)[stratagem_id_var], state):
				out.append(flag_entry)
	return out


static func _flag_bool(state: Dictionary, squad: int, field: String) -> bool:
	for flag_entry: Dictionary in flags_for(state, squad):
		if bool(flag_entry.get(field, false)):
			return true
	return false


static func allows_shoot_after_fallback(state: Dictionary, squad: int) -> bool:
	return _flag_bool(state, squad, "shoot_after_fallback")


static func allows_charge_after_fallback(state: Dictionary, squad: int) -> bool:
	return _flag_bool(state, squad, "charge_after_fallback")


static func allows_charge_after_advance(state: Dictionary, squad: int) -> bool:
	return _flag_bool(state, squad, "charge_after_advance")


static func allows_shoot_after_advance(state: Dictionary, squad: int) -> bool:
	return _flag_bool(state, squad, "shoot_after_advance")


static func move_bonus(state: Dictionary, squad: int) -> int:
	var total := 0
	for flag_entry: Dictionary in flags_for(state, squad):
		total += int(flag_entry.get("move_bonus", 0))
	return total


static func has_battleshock_flag(state: Dictionary, squad: int, stratagem_id: String) -> Dictionary:
	for faction: String in MODULES:
		var info: Array = MODULES[faction]
		var bucket_root: Variant = state.get(str(info[0]), null)
		if not bucket_root is Dictionary:
			continue
		var bucket: Variant = (bucket_root as Dictionary).get("active_stratagems", null)
		if not bucket is Dictionary:
			continue
		var entries: Variant = (bucket as Dictionary).get(squad, (bucket as Dictionary).get(str(squad), {}))
		if not entries is Dictionary or not (entries as Dictionary).has(stratagem_id):
			continue
		var table := _table_for(str(info[1]), "STRATAGEM_FLAGS")
		var flag_entry: Variant = table.get(stratagem_id, null)
		if flag_entry is Dictionary and bool((flag_entry as Dictionary).get("battleshock_enemy", false)):
			return flag_entry
	return {}


const EFFECT_METADATA_KEYS := ["duration", "melee_only", "ranged_only"]


static func _effect_has_gameplay_payload(effect: Variant) -> bool:
	if not effect is Dictionary:
		return false
	for key: Variant in (effect as Dictionary).keys():
		if str(key) not in EFFECT_METADATA_KEYS:
			return true
	return false


static func is_generic_bucket_module(module_path: String) -> bool:
	if module_path.is_empty():
		return false
	for faction: String in MODULES:
		if faction in ["Necrons", "Leagues of Votann Secondary"]:
			continue
		if str(MODULES[faction][1]) == module_path:
			return true
	return false


static func has_entry(module_path: String, stratagem_id: String) -> bool:
	if module_path.is_empty() or stratagem_id.is_empty():
		return false
	var effect: Variant = _table_for(module_path, "STRATAGEM_EFFECTS").get(stratagem_id, null)
	if _effect_has_gameplay_payload(effect):
		return true
	var flags: Variant = _table_for(module_path, "STRATAGEM_FLAGS").get(stratagem_id, null)
	if flags is Dictionary and not (flags as Dictionary).is_empty():
		return true
	var immediate: Variant = _table_for(module_path, "STRATAGEM_IMMEDIATES").get(stratagem_id, null)
	return immediate is Dictionary and not (immediate as Dictionary).is_empty()


## Immediate-effect table lookup by capability id (any module), regardless
## of bucket state — used by the dispatcher before/after activation.
static func immediate_for_capability(capability_id: String) -> Dictionary:
	for faction: String in MODULES:
		var info: Array = MODULES[faction]
		var table := _table_for(str(info[1]), "STRATAGEM_IMMEDIATES")
		var entry: Variant = table.get(capability_id, null)
		if entry is Dictionary:
			return entry
	return {}


## Additional consolidation allowance (inches) from a live bucket entry
## with consolidate_bonus (Overrun class): engaged squads gain the bonus;
## unengaged squads gain up to consolidate_normal_move total instead when
## the owning module reports the squad in Synapse Range (Tyranids). The
## return value is always the *additional* amount over the base 3".
static func consolidate_allowance_bonus(state: Dictionary, squad: int, engaged: bool) -> float:
	var bonus := 0.0
	if squad < 0 or not state.get("squads", {}).has(squad):
		return bonus
	for faction: String in MODULES:
		var info: Array = MODULES[faction]
		var bucket_root: Variant = state.get(str(info[0]), null)
		if not bucket_root is Dictionary:
			continue
		var bucket: Variant = (bucket_root as Dictionary).get("active_stratagems", null)
		if not bucket is Dictionary:
			continue
		var entries: Variant = (bucket as Dictionary).get(squad, (bucket as Dictionary).get(str(squad), {}))
		if not entries is Dictionary:
			continue
		var table := _table_for(str(info[1]))
		for stratagem_id_var: Variant in (entries as Dictionary).keys():
			var effect: Variant = table.get(str(stratagem_id_var), null)
			if not effect is Dictionary:
				continue
			var entry: Dictionary = (entries as Dictionary)[stratagem_id_var]
			if not _duration_ok(effect, entry, state):
				continue
			if engaged and (effect as Dictionary).has("consolidate_bonus"):
				bonus = maxf(bonus, float((effect as Dictionary).get("consolidate_bonus", 0)))
			elif not engaged and (effect as Dictionary).has("consolidate_normal_move"):
				var mod_script: Variant = load(str(info[1]))
				if mod_script != null and mod_script.has_method("in_synapse_range") and bool(mod_script.call("in_synapse_range", state, squad)):
					bonus = maxf(bonus, float((effect as Dictionary).get("consolidate_normal_move", 3)) - 3.0)
	return bonus


static func invuln_override(state: Dictionary, unit: Dictionary, melee: bool) -> int:
	var squad := int(unit.get("squad", -1))
	var best := 0
	for effect: Dictionary in effects_for(state, squad):
		if effect.has("invuln"):
			var value := int(effect.invuln)
			best = value if best == 0 else mini(best, value)
	return best
