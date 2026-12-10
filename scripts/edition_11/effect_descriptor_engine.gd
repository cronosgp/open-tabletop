extends RefCounted
## Data-driven declarative effect descriptors (industry item #2).
## Low-level: preloads only leaf modules (reference_data, rule_trigger_registry,
## modifier_pipeline) so it stays at the base of the rules DAG with zero cycles.

const ReferenceData = preload("res://scripts/edition_11/reference_data.gd")
const RuleTriggerRegistry = preload("res://scripts/edition_11/rule_trigger_registry.gd")
const ModifierPipeline = preload("res://scripts/edition_11/modifier_pipeline.gd")

const DATA_PATH := "res://data/edition_11/declarative_effects.json"

const ALLOWED_TRIGGERS := [
	"hit_modifier", "wound_modifier", "ap_modifier", "grant_keyword",
	"hit_reroll", "wound_reroll", "move_bonus", "oc_bonus", "fnp_grant",
]
const ALLOWED_CONDITIONS := [
	"attacker_keywords", "target_keywords", "melee_only", "ranged_only",
	"charged_this_turn", "remained_stationary", "within_range_inches",
	"target_on_objective", "target_below_half_strength", "detachment_id",
]
const INT_TRIGGERS := ["hit_modifier", "wound_modifier", "ap_modifier", "move_bonus", "oc_bonus", "fnp_grant"]
const REROLL_TRIGGERS := ["hit_reroll", "wound_reroll"]

static var _cache: Array = []
static var _cache_loaded := false
static var _registered := false


static func load_descriptors(force_reload: bool = false) -> Array:
	if _cache_loaded and not force_reload:
		return _cache.duplicate(true)
	_cache = []
	var data: Dictionary = ReferenceData.load_dictionary(DATA_PATH)
	var effects: Variant = data.get("effects", [])
	if effects is Array:
		for entry: Variant in effects:
			if entry is Dictionary:
				_cache.append(entry)
	_cache_loaded = true
	return _cache.duplicate(true)


static func clear_cache() -> void:
	_cache = []
	_cache_loaded = false


static func validate_descriptor(descriptor: Dictionary) -> Array[String]:
	var errors: Array[String] = []
	var id := str(descriptor.get("id", ""))
	if id.is_empty():
		errors.append("descriptor missing id")
	if not ALLOWED_TRIGGERS.has(str(descriptor.get("trigger", ""))):
		errors.append("%s: unknown trigger '%s'" % [id, str(descriptor.get("trigger", ""))])
	var trigger := str(descriptor.get("trigger", ""))
	if INT_TRIGGERS.has(trigger) and not descriptor.get("value", null) is int:
		errors.append("%s: trigger %s requires an integer value" % [id, trigger])
	if REROLL_TRIGGERS.has(trigger) and not (descriptor.get("value", null) is String and str(descriptor["value"]) in ["ones", "failed", "all", "none"]):
		errors.append("%s: reroll value must be ones/failed/all/none" % id)
	if trigger == "grant_keyword" and not descriptor.get("value", null) is String:
		errors.append("%s: grant_keyword requires a string keyword value" % id)
	var conditions: Variant = descriptor.get("conditions", {})
	if conditions is Dictionary:
		for key: Variant in conditions:
			if not ALLOWED_CONDITIONS.has(str(key)):
				errors.append("%s: unknown condition '%s'" % [id, str(key)])
	elif conditions != null:
		errors.append("%s: conditions must be a dictionary" % id)
	return errors


static func validate_all(descriptors: Array) -> Array[String]:
	var errors: Array[String] = []
	var seen: Dictionary = {}
	for entry: Variant in descriptors:
		if not entry is Dictionary:
			errors.append("descriptor entry is not a dictionary")
			continue
		errors.append_array(validate_descriptor(entry))
		var id := str(entry.get("id", ""))
		if seen.has(id):
			errors.append("duplicate descriptor id '%s'" % id)
		seen[id] = true
	return errors


static func _keyword_list(ctx: Dictionary, key: String) -> Array:
	var value: Variant = ctx.get(key, [])
	return value if value is Array else []


## Keyword conditions use any-of semantics: a listed keyword array matches when
## the unit has at least one of the listed keywords (e.g. ["MONSTER", "VEHICLE"]).
static func _has_all_keywords(owned: Array, required: Variant) -> bool:
	if not required is Array:
		return str(required) in owned
	for need: Variant in required:
		if str(need) in owned:
			return true
	return false


static func conditions_match(descriptor: Dictionary, ctx: Dictionary) -> bool:
	var conditions: Variant = descriptor.get("conditions", {})
	if not conditions is Dictionary:
		return true
	var c: Dictionary = conditions
	if bool(c.get("melee_only", false)) and not bool(ctx.get("melee", false)):
		return false
	if bool(c.get("ranged_only", false)) and bool(ctx.get("melee", true)):
		return false
	if bool(c.get("charged_this_turn", false)) and not bool(ctx.get("charged_this_turn", false)):
		return false
	if bool(c.get("remained_stationary", false)) and not bool(ctx.get("remained_stationary", false)):
		return false
	if bool(c.get("target_on_objective", false)) and not bool(ctx.get("target_on_objective", false)):
		return false
	if bool(c.get("target_below_half_strength", false)) and not bool(ctx.get("target_below_half_strength", false)):
		return false
	if c.has("within_range_inches"):
		var limit := float(c["within_range_inches"])
		if not ctx.has("distance_inches") or float(ctx["distance_inches"]) > limit + 0.001:
			return false
	if c.has("detachment_id"):
		var wanted: Variant = c["detachment_id"]
		var owned: Variant = ctx.get("detachment_id", ctx.get("attacker_detachment_id", ""))
		if wanted is Array:
			if not str(owned) in wanted:
				return false
		elif str(owned) != str(wanted):
			return false
	if c.has("attacker_keywords") and not _has_all_keywords(_keyword_list(ctx, "attacker_keywords"), c["attacker_keywords"]):
		return false
	if c.has("target_keywords") and not _has_all_keywords(_keyword_list(ctx, "target_keywords"), c["target_keywords"]):
		return false
	return true


static func evaluate(descriptor: Dictionary, ctx: Dictionary) -> Dictionary:
	var applies := conditions_match(descriptor, ctx)
	var result: Dictionary = {
		"id": str(descriptor.get("id", "")),
		"source_id": str(descriptor.get("source_id", descriptor.get("id", ""))),
		"label": str(descriptor.get("label", descriptor.get("id", ""))),
		"trigger": str(descriptor.get("trigger", "")),
		"applies": applies,
		"value": descriptor.get("value", 0),
		"entries": [],
	}
	if applies:
		result["entries"] = [{
			"source_id": result["source_id"],
			"label": result["label"],
			"layer": ModifierPipeline.LAYER_ADD,
			"value": descriptor.get("value", 0),
		}]
	return result


static func collect(trigger: String, ctx: Dictionary, descriptors: Array = []) -> Array:
	var pool: Array = descriptors if not descriptors.is_empty() else load_descriptors()
	var fired: Array = []
	for entry: Variant in pool:
		if not entry is Dictionary:
			continue
		if str(entry.get("trigger", "")) != trigger:
			continue
		var outcome := evaluate(entry, ctx)
		if bool(outcome.get("applies", false)):
			fired.append(outcome)
	return fired


static func int_total(trigger: String, ctx: Dictionary, descriptors: Array = []) -> int:
	var total := 0
	for outcome: Variant in collect(trigger, ctx, descriptors):
		if outcome is Dictionary and outcome.get("value", null) is int:
			total += int(outcome["value"])
	return total


static func build_context(state: Dictionary, squad: int, target_squad: int, model: int, melee: bool) -> Dictionary:
	var squads: Dictionary = state.get("squads", {})
	var units: Dictionary = state.get("units", {})
	var attacker: Dictionary = squads.get(squad, {}) if squads.get(squad, null) is Dictionary else {}
	var target: Dictionary = squads.get(target_squad, {}) if squads.get(target_squad, null) is Dictionary else {}
	var distance := 0.0
	if units.has(model) and units[model] is Dictionary and units[model].has("position"):
		var origin: Variant = units[model]["position"]
		for other_id: Variant in units:
			var other: Variant = units[other_id]
			if other is Dictionary and int(other.get("squad", -2)) == target_squad and int(other.get("wounds", 0)) > 0 and other.has("position"):
				if origin is Vector2 and other["position"] is Vector2:
					distance = float((origin as Vector2).distance_to(other["position"] as Vector2))
				break
	var owner := int(attacker.get("owner", -1))
	var detachment := str(attacker.get("detachment_id", ""))
	if detachment.is_empty():
		var doctrines: Variant = state.get("combat_doctrines", {})
		if doctrines is Dictionary:
			var by_owner: Variant = doctrines.get(owner, doctrines.get(str(owner), null))
			if by_owner is Dictionary and by_owner.has("detachment"):
				detachment = str(by_owner["detachment"])
			elif doctrines.has("detachment"):
				detachment = str(doctrines["detachment"])
	var remained := float(attacker.get("moved_distance", 0.0)) <= 0.001 and not bool(attacker.get("advanced", false)) and not bool(attacker.get("fell_back", false)) and not bool(attacker.get("set_up_this_turn", false))
	return {
		"melee": melee,
		"attacker_keywords": _as_string_array(attacker.get("keywords", [])),
		"target_keywords": _as_string_array(target.get("keywords", [])),
		"charged_this_turn": bool(attacker.get("charged", false)),
		"remained_stationary": remained,
		"distance_inches": distance,
		"target_on_objective": bool(target.get("on_objective", false)),
		"target_below_half_strength": _below_half(state, target_squad),
		"detachment_id": detachment,
		"attacker_detachment_id": detachment,
	}


static func _as_string_array(value: Variant) -> Array:
	if value is Array:
		var out: Array = []
		for item: Variant in value:
			out.append(str(item).to_upper())
		return out
	if value is Dictionary:
		var keys: Array = []
		for key: Variant in value:
			if bool(value[key]):
				keys.append(str(key).to_upper())
		return keys
	return []


static func _below_half(state: Dictionary, target_squad: int) -> bool:
	var units: Dictionary = state.get("units", {})
	var squads: Dictionary = state.get("squads", {})
	if not squads.has(target_squad):
		return false
	var squad_info: Dictionary = squads[target_squad]
	var starting := int(squad_info.get("starting_strength", 0))
	if starting <= 0:
		return false
	var living_wounds := 0
	var living := 0
	for unit_id: Variant in units:
		var unit: Variant = units[unit_id]
		if unit is Dictionary and int(unit.get("squad", -2)) == target_squad and int(unit.get("wounds", 0)) > 0:
			living += 1
			living_wounds += int(unit["wounds"])
	var wounds_per_model := 1
	var stats: Variant = squad_info.get("stats", {})
	if stats is Dictionary and stats.has("wounds_per_model"):
		wounds_per_model = maxi(1, int(stats["wounds_per_model"]))
	var max_wounds := starting * wounds_per_model
	return max_wounds > 0 and living_wounds * 2 < max_wounds


## Applies every firing descriptor for the combat triggers into a mutable
## context/profile pair. Returns the fired outcomes for breakdown attribution.
## Only invoked by AttackPlan when the match opted in (declarative_effects_enabled),
## preserving existing GDScript numeric parity by default.
static func apply_to_combat(state: Dictionary, squad: int, target_squad: int, model: int, melee: bool, context: Dictionary, profile: Dictionary) -> Array:
	var ctx := build_context(state, squad, target_squad, model, melee)
	var fired: Array = []
	var descriptors := load_descriptors()
	for trigger_name: String in ["hit_modifier", "wound_modifier", "ap_modifier", "hit_reroll", "wound_reroll", "grant_keyword"]:
		for outcome: Variant in collect(trigger_name, ctx, descriptors):
			if not outcome is Dictionary:
				continue
			fired.append(outcome)
			var value: Variant = outcome.get("value", 0)
			match trigger_name:
				"hit_modifier":
					context["hit_modifier"] = clampi(int(context.get("hit_modifier", 0)) + int(value), -1, 1)
				"wound_modifier":
					context["wound_modifier"] = clampi(int(context.get("wound_modifier", 0)) + int(value), -1, 1)
				"ap_modifier":
					profile["ap"] = clampi(int(profile.get("ap", 0)) + int(value), -6, 0)
				"hit_reroll":
					if not bool(context.get("snap_shooting", false)) and not bool(context.get("indirect_fire", false)):
						context["hit_reroll"] = _combine_reroll(str(context.get("hit_reroll", "none")), str(value))
				"wound_reroll":
					context["wound_reroll"] = _combine_wound_reroll(str(context.get("wound_reroll", "none")), str(value))
				"grant_keyword":
					var keywords: Variant = profile.get("keywords", {})
					if keywords is Dictionary:
						keywords[str(value)] = true
						profile["keywords"] = keywords
	return fired


static func _combine_reroll(current: String, additional: String) -> String:
	if current == "all" or additional == "all":
		return "all"
	if current == "failed" or additional == "failed":
		return "failed"
	if current == "ones" or additional == "ones":
		return "ones"
	return current


static func _combine_wound_reroll(current: String, additional: String) -> String:
	if current == "all" or additional == "all":
		return "all"
	var natural_two := current in ["ones_twos", "ones_twos_or_failed"] or additional in ["ones_twos", "ones_twos_or_failed"]
	var failed := current in ["failed", "ones_twos_or_failed"] or additional in ["failed", "ones_twos_or_failed"]
	if natural_two:
		return "ones_twos_or_failed" if failed else "ones_twos"
	if failed:
		return "failed"
	if current == "ones" or additional == "ones":
		return "ones"
	return current


## Registers descriptor evaluation onto RuleTriggerRegistry (idempotent).
## Registry callbacks receive (state, squad, target_squad, model, melee) for
## int triggers; combat callers that accumulate through AttackPlan use
## apply_to_combat directly for full attribution.
static func register_all() -> void:
	if _registered:
		return
	_registered = true
	for trigger_name: String in ALLOWED_TRIGGERS:
		RuleTriggerRegistry.register(trigger_name, "declarative:" + trigger_name, Callable(_registry_int_callback).bind(trigger_name), 50)


static func _registry_int_callback(state: Dictionary, squad: int, target_squad: int, model: int, melee: bool, trigger_name: String) -> int:
	var ctx := build_context(state, squad, target_squad, model, melee)
	return int_total(trigger_name, ctx)
