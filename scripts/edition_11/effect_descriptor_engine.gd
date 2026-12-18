extends RefCounted
## Data-driven declarative effect descriptors (industry item #2).
## Low-level: preloads leaf modules (reference_data, rule_trigger_registry,
## modifier_pipeline, base_geometry, objectives, terrain) so it stays at the
## base of the rules DAG with zero cycles.

const ReferenceData = preload("res://scripts/edition_11/reference_data.gd")
const RuleTriggerRegistry = preload("res://scripts/edition_11/rule_trigger_registry.gd")
const ModifierPipeline = preload("res://scripts/edition_11/modifier_pipeline.gd")
const BaseGeometry = preload("res://scripts/edition_11/base_geometry.gd")
const DeploymentGeometry = preload("res://scripts/edition_11/deployment_geometry.gd")
const Objectives = preload("res://scripts/edition_11/objectives.gd")
const Terrain = preload("res://scripts/edition_11/terrain.gd")
const DetachmentStateScript = preload("res://scripts/edition_11/detachment_state.gd")

const DATA_PATH := "res://data/edition_11/declarative_effects.json"

const ALLOWED_TRIGGERS: Array[String] = [
	"hit_modifier", "wound_modifier", "ap_modifier", "grant_keyword",
	"hit_reroll", "wound_reroll", "move_bonus", "oc_bonus", "fnp_grant",
	"strength_modifier", "attacks_modifier", "damage_modifier",
	"critical_hit_threshold", "defender_hit_modifier",
	"defender_wound_modifier", "defender_ap_modifier",
]
const ALLOWED_CONDITIONS: Array[String] = [
	"attacker_keywords", "target_keywords", "melee_only", "ranged_only",
	"charged_this_turn", "remained_stationary", "within_range_inches",
	"target_on_objective", "target_below_half_strength", "detachment_id",
	# Attacker/squad-state conditions (all computed read-only in build_context).
	"set_up_this_turn", "advanced_this_turn", "moved_this_turn",
	"attacker_below_half_strength", "attacker_below_starting_strength",
	"attacker_at_starting_strength", "attacker_not_battle_shocked",
	"target_battle_shocked", "attacker_on_objective",
	"attacker_in_terrain_area", "target_in_terrain_area",
	# Schema v2 conditions: unit/datasheet scoped and weapon-profile scoped.
	"datasheet_slug", "target_datasheet_slug", "weapon_keywords",
	"weapon_range_profile", "target_has_keyword", "attacker_has_keyword",
	# Conjunction/tag helpers for exact imperative parity (all listed keywords
	# required, any keyword/slug tag, selected-model tags, allied-unit gate and
	# squad-wide distance matching implementation helpers).
	"attacker_keywords_all", "attacker_tags_any", "attacker_model_tags_any",
	"attacker_not_allied", "target_within_squad_distance_inches",
	"active_dread_ability",
	# Exact clause helpers: boolean conjunctions/negations, recursive any/none
	# groups, phase, selected-model/all-model keywords, attack visibility and
	# state-derived Army/Datasheet conditions used by promoted descriptors.
	"any_of", "none_of", "phase", "attacker_model_keywords_all",
	"attacker_keywords_none", "normal_moved_this_turn", "disembarked_this_turn",
	"deep_strike_setup_this_turn", "target_visible",
	"target_at_or_below_half_strength", "attacker_wholly_in_power_matrix",
	"attacker_wholly_in_hallowed_ground", "attacker_wholly_in_flow_of_magic",
]
const ALLOWED_STATUSES: Array[String] = ["pilot", "authoritative"]
const INT_TRIGGERS: Array[String] = [
	"hit_modifier", "wound_modifier", "ap_modifier", "move_bonus", "oc_bonus",
	"fnp_grant", "strength_modifier", "attacks_modifier", "damage_modifier",
	"critical_hit_threshold", "defender_hit_modifier",
	"defender_wound_modifier", "defender_ap_modifier",
]
const REROLL_TRIGGERS: Array[String] = ["hit_reroll", "wound_reroll"]
const COMBAT_TRIGGERS: Array[String] = [
	"hit_modifier", "wound_modifier", "ap_modifier", "hit_reroll",
	"wound_reroll", "grant_keyword", "strength_modifier", "attacks_modifier",
	"damage_modifier", "critical_hit_threshold", "defender_hit_modifier",
	"defender_wound_modifier", "defender_ap_modifier",
]
const PASSIVE_TRIGGERS: Array[String] = ["move_bonus", "oc_bonus", "fnp_grant"]

static var _cache: Array[Dictionary] = []
static var _cache_loaded := false
static var _registered := false
## trigger -> bucket key ("*", "detachment:<id>", "datasheet:<slug>") -> Array[Dictionary]
static var _index_by_trigger: Dictionary = {}
## descriptor id and source_id -> true for authoritative descriptors.
static var _authoritative_keys: Dictionary = {}


static func _as_dictionary(value: Variant) -> Dictionary:
	if value is Dictionary:
		var result: Dictionary = value
		return result
	return {}


static func _as_array(value: Variant) -> Array:
	if value is Array:
		var result: Array = value
		return result
	return []


static func _index_keys_for_descriptor(descriptor: Dictionary) -> Array[String]:
	var keys: Array[String] = []
	var conditions: Dictionary = _as_dictionary(descriptor.get("conditions", {}))
	for source: Dictionary in [descriptor, conditions]:
		if source.has("detachment_id"):
			var raw: Variant = source.get("detachment_id", "")
			var values: Array = _as_array(raw) if raw is Array else [raw]
			for value: Variant in values:
				var slug := str(value).strip_edges()
				if not slug.is_empty():
					var key := "detachment:" + slug
					if key not in keys:
						keys.append(key)
		if source.has("datasheet_slug"):
			var raw_slug: Variant = source.get("datasheet_slug", "")
			var slugs: Array = _as_array(raw_slug) if raw_slug is Array else [raw_slug]
			for slug_value: Variant in slugs:
				var slug_text := str(slug_value).strip_edges()
				if not slug_text.is_empty():
					var data_key := "datasheet:" + slug_text
					if data_key not in keys:
						keys.append(data_key)
	if keys.is_empty():
		keys.append("*")
	return keys


static func _rebuild_index() -> void:
	_index_by_trigger = {}
	_authoritative_keys = {}
	for descriptor: Dictionary in _cache:
		var trigger := str(descriptor.get("trigger", ""))
		if not _index_by_trigger.has(trigger):
			_index_by_trigger[trigger] = {}
		var buckets: Dictionary = _index_by_trigger[trigger]
		for key: String in _index_keys_for_descriptor(descriptor):
			if not buckets.has(key):
				buckets[key] = []
			var list: Array = buckets[key]
			list.append(descriptor)
		if descriptor_status(descriptor) == "authoritative":
			_authoritative_keys[str(descriptor.get("id", ""))] = true
			var source_id := str(descriptor.get("source_id", ""))
			if not source_id.is_empty():
				_authoritative_keys[source_id] = true


static func load_descriptors(force_reload: bool = false) -> Array[Dictionary]:
	if _cache_loaded and not force_reload:
		return _cache.duplicate(true)
	_cache = []
	var data: Dictionary = ReferenceData.load_dictionary(DATA_PATH)
	var effects: Array = _as_array(data.get("effects", []))
	for entry: Variant in effects:
		if entry is Dictionary:
			var descriptor: Dictionary = entry
			_cache.append(descriptor)
	_cache_loaded = true
	_rebuild_index()
	return _cache.duplicate(true)


static func clear_cache() -> void:
	_cache = []
	_cache_loaded = false
	_index_by_trigger = {}
	_authoritative_keys = {}


static func descriptor_status(descriptor: Dictionary) -> String:
	var status := str(descriptor.get("status", "pilot")).strip_edges().to_lower()
	return status if status in ALLOWED_STATUSES else "pilot"


static func active_source_ids() -> Dictionary:
	if not _cache_loaded:
		load_descriptors()
	return _authoritative_keys.duplicate()


static func is_authoritative(descriptor_id_or_source_id: String) -> bool:
	if descriptor_id_or_source_id.is_empty():
		return false
	if not _cache_loaded:
		load_descriptors()
	return _authoritative_keys.has(descriptor_id_or_source_id)


static func authoritative_source_ids() -> Array[String]:
	var ids: Array[String] = []
	for key_value: Variant in active_source_ids().keys():
		ids.append(str(key_value))
	ids.sort()
	return ids


static func validate_descriptor(descriptor: Dictionary) -> Array[String]:
	var errors: Array[String] = []
	var id := str(descriptor.get("id", ""))
	if id.is_empty():
		errors.append("descriptor missing id")
	var trigger := str(descriptor.get("trigger", ""))
	if not ALLOWED_TRIGGERS.has(trigger):
		errors.append("%s: unknown trigger '%s'" % [id, trigger])
	var raw_value: Variant = descriptor.get("value", null)
	if INT_TRIGGERS.has(trigger) and not raw_value is int:
		errors.append("%s: trigger %s requires an integer value" % [id, trigger])
	if REROLL_TRIGGERS.has(trigger) and not (raw_value is String and str(raw_value) in ["ones", "failed", "all", "none"]):
		errors.append("%s: reroll value must be ones/failed/all/none" % id)
	if trigger == "grant_keyword" and not raw_value is String:
		errors.append("%s: grant_keyword requires a string keyword value" % id)
	var status := str(descriptor.get("status", "pilot"))
	if not ALLOWED_STATUSES.has(status):
		errors.append("%s: unknown status '%s'" % [id, status])
	if descriptor.has("layer") and not str(descriptor.get("layer", "")) in ["add", "set", "multiply"]:
		errors.append("%s: layer must be add, set or multiply" % id)
	var conditions_value: Variant = descriptor.get("conditions", {})
	if conditions_value is Dictionary:
		var conditions: Dictionary = conditions_value
		_validate_condition_keys(id, conditions, errors)
	elif conditions_value != null:
		errors.append("%s: conditions must be a dictionary" % id)
	return errors


static func _validate_condition_keys(id: String, conditions: Dictionary, errors: Array[String]) -> void:
	for key: Variant in conditions:
		var key_name := str(key)
		if not ALLOWED_CONDITIONS.has(key_name):
			errors.append("%s: unknown condition '%s'" % [id, key_name])
			continue
		if key_name in ["any_of", "none_of"]:
			var groups_value: Variant = conditions[key]
			if not groups_value is Array:
				errors.append("%s: %s must be a non-empty array of condition groups" % [id, key_name])
				continue
			var groups: Array = _as_array(groups_value)
			if groups.is_empty():
				errors.append("%s: %s must be a non-empty array of condition groups" % [id, key_name])
				continue
			for group_value: Variant in groups:
				if not group_value is Dictionary:
					errors.append("%s: %s entries must be condition dictionaries" % [id, key_name])
					continue
				_validate_condition_keys(id, group_value, errors)


static func validate_all(descriptors: Array) -> Array[String]:
	var errors: Array[String] = []
	var seen: Dictionary = {}
	for entry_value: Variant in descriptors:
		if not entry_value is Dictionary:
			errors.append("descriptor entry is not a dictionary")
			continue
		var entry: Dictionary = entry_value
		errors.append_array(validate_descriptor(entry))
		var id := str(entry.get("id", ""))
		if seen.has(id):
			errors.append("duplicate descriptor id '%s'" % id)
		seen[id] = true
	return errors


## Per-trigger descriptor counts plus the total catalog size. Used by the
## parity tests to prove every trigger family is represented in the catalog.
static func trigger_coverage(descriptors: Array = []) -> Dictionary:
	var pool: Array = descriptors if not descriptors.is_empty() else load_descriptors()
	var coverage: Dictionary = {}
	for trigger_name: String in ALLOWED_TRIGGERS:
		coverage[trigger_name] = 0
	var factions: Array[String] = []
	var authoritative := 0
	for entry_value: Variant in pool:
		if not entry_value is Dictionary:
			continue
		var entry: Dictionary = entry_value
		var trigger := str(entry.get("trigger", ""))
		if coverage.has(trigger):
			coverage[trigger] = int(coverage[trigger]) + 1
		if descriptor_status(entry) == "authoritative":
			authoritative += 1
		var faction := str(entry.get("faction", ""))
		if not faction.is_empty() and faction not in factions:
			factions.append(faction)
	coverage["total"] = pool.size()
	coverage["factions"] = factions
	coverage["authoritative"] = authoritative
	coverage["pilot"] = pool.size() - authoritative
	return coverage


static func _keyword_list(ctx: Dictionary, key: String) -> Array:
	var value: Variant = ctx.get(key, [])
	return _string_list(value)


static func _string_list(value: Variant) -> Array[String]:
	var out: Array[String] = []
	if value is Array:
		var source: Array = value
		for item: Variant in source:
			var text := str(item).replace("’", "'").replace("‘", "'").strip_edges().to_upper()
			if not text.is_empty():
				out.append(text)
	elif value is Dictionary:
		var mapping: Dictionary = value
		for key: Variant in mapping:
			var enabled: Variant = mapping[key]
			if (enabled is bool and bool(enabled)) or (enabled is int and int(enabled) > 0):
				var mapped := str(key).replace("’", "'").replace("‘", "'").strip_edges().to_upper()
				if not mapped.is_empty():
					out.append(mapped)
	elif value is String:
		var single := str(value).replace("’", "'").replace("‘", "'").strip_edges().to_upper()
		if not single.is_empty():
			out.append(single)
	return out


## Keyword conditions use any-of semantics: a listed keyword array matches when
## the unit has at least one of the listed keywords (e.g. ["MONSTER", "VEHICLE"]).
static func _has_all_keywords(owned: Array, required: Variant) -> bool:
	if not required is Array:
		return str(required).to_upper() in owned
	var required_list: Array = required
	for need: Variant in required_list:
		if str(need).to_upper() in owned:
			return true
	return false


static func _keywords_contain_all(owned: Array, required: Variant) -> bool:
	if not required is Array:
		return str(required).to_upper() in owned
	var required_list: Array = required
	for need: Variant in required_list:
		if str(need).to_upper() not in owned:
			return false
	return true


static func _tag_present(owned_keywords: Array, owned_slugs: Array, tag: String) -> bool:
	var upper_tag := tag.to_upper()
	if upper_tag in owned_keywords:
		return true
	var lower_tag := tag.to_lower()
	for slug_value: Variant in owned_slugs:
		var slug := str(slug_value).to_lower()
		if not lower_tag.is_empty() and slug.contains(lower_tag):
			return true
	return false


static func _condition_value_matches(wanted: Variant, owned: String) -> bool:
	if wanted is Array:
		var wanted_list: Array = wanted
		for entry: Variant in wanted_list:
			if str(entry) == owned:
				return true
		return false
	return str(wanted) == owned


static func conditions_match(descriptor: Dictionary, ctx: Dictionary) -> bool:
	var conditions_value: Variant = descriptor.get("conditions", {})
	if not conditions_value is Dictionary:
		return true
	var conditions: Dictionary = conditions_value
	return _conditions_dict_match(conditions, ctx)


static func _conditions_dict_match(c: Dictionary, ctx: Dictionary) -> bool:
	if c.has("any_of"):
		var any_groups: Array = _as_array(c["any_of"])
		var any_match := false
		for group_value: Variant in any_groups:
			if group_value is Dictionary and _conditions_dict_match(group_value, ctx):
				any_match = true
				break
		if not any_match:
			return false
	if c.has("none_of"):
		var none_groups: Array = _as_array(c["none_of"])
		for group_value: Variant in none_groups:
			if group_value is Dictionary and _conditions_dict_match(group_value, ctx):
				return false
	if c.has("phase"):
		var phase_value: Variant = c["phase"]
		var owned_phase := str(ctx.get("phase", ""))
		var phase_match := false
		if phase_value is Array:
			for item: Variant in phase_value:
				if str(item) == owned_phase:
					phase_match = true
					break
		else:
			phase_match = str(phase_value) == owned_phase
		if not phase_match:
			return false
	if bool(c.get("melee_only", false)) and not bool(ctx.get("melee", false)):
		return false
	if bool(c.get("ranged_only", false)) and bool(ctx.get("melee", true)):
		return false
	for flag_name: String in [
		"charged_this_turn", "remained_stationary", "target_on_objective",
		"target_below_half_strength", "target_at_or_below_half_strength",
		"set_up_this_turn", "advanced_this_turn", "moved_this_turn",
		"normal_moved_this_turn", "disembarked_this_turn",
		"deep_strike_setup_this_turn", "target_visible",
		"attacker_below_half_strength", "attacker_below_starting_strength",
		"attacker_at_starting_strength", "attacker_not_battle_shocked",
		"target_battle_shocked", "attacker_on_objective",
		"attacker_in_terrain_area", "target_in_terrain_area",
		"attacker_wholly_in_power_matrix",
		"attacker_wholly_in_hallowed_ground",
		"attacker_wholly_in_flow_of_magic",
	]:
		if c.has(flag_name):
			var expected := bool(c[flag_name])
			if bool(ctx.get(flag_name, false)) != expected:
				return false
	if c.has("within_range_inches"):
		var limit := float(c["within_range_inches"])
		if not ctx.has("distance_inches") or float(ctx["distance_inches"]) > limit + 0.001:
			return false
	if c.has("target_within_squad_distance_inches"):
		var squad_limit := float(c["target_within_squad_distance_inches"])
		var squad_distance: Variant = ctx.get("squad_distance_inches", ctx.get("distance_inches", null))
		if squad_distance == null or float(squad_distance) > squad_limit + 0.001:
			return false
	if c.has("attacker_not_allied") and bool(c["attacker_not_allied"]) and bool(ctx.get("attacker_allied_unit", false)):
		return false
	if c.has("active_dread_ability"):
		var wanted_dread := str(c["active_dread_ability"]).to_upper()
		if not wanted_dread in _keyword_list(ctx, "active_dread_abilities"):
			return false
	if c.has("detachment_id"):
		var wanted: Variant = c["detachment_id"]
		var matched_det := false
		var attacker_ids_val: Variant = ctx.get("attacker_detachment_ids", null)
		if attacker_ids_val is Array:
			var attacker_ids: Array = attacker_ids_val
			for owned_id: Variant in attacker_ids:
				if _condition_value_matches(wanted, str(owned_id)):
					matched_det = true
					break
		if not matched_det:
			var owned := str(ctx.get("attacker_detachment_id", ctx.get("detachment_id", "")))
			matched_det = _condition_value_matches(wanted, owned)
		if not matched_det:
			var target_ids_val: Variant = ctx.get("target_detachment_ids", null)
			if target_ids_val is Array:
				var target_ids: Array = target_ids_val
				for t_owned_id: Variant in target_ids:
					if _condition_value_matches(wanted, str(t_owned_id)):
						matched_det = true
						break
		if not matched_det:
			var target_owned := str(ctx.get("target_detachment_id", ""))
			if not target_owned.is_empty():
				matched_det = _condition_value_matches(wanted, target_owned)
		if not matched_det:
			return false
	if c.has("attacker_keywords") and not _has_all_keywords(_keyword_list(ctx, "attacker_keywords"), c["attacker_keywords"]):
		return false
	if c.has("attacker_keywords_all") and not _keywords_contain_all(_keyword_list(ctx, "attacker_keywords"), c["attacker_keywords_all"]):
		return false
	if c.has("attacker_keywords_none"):
		var attacker_owned := _keyword_list(ctx, "attacker_keywords")
		var forbidden_value: Variant = c["attacker_keywords_none"]
		var forbidden_list: Array = forbidden_value if forbidden_value is Array else [forbidden_value]
		for banned: Variant in forbidden_list:
			if str(banned).to_upper() in attacker_owned:
				return false
	if c.has("attacker_model_keywords_all") and not _keywords_contain_all(_keyword_list(ctx, "attacker_model_keywords"), c["attacker_model_keywords_all"]):
		return false
	if c.has("attacker_tags_any"):
		var attacker_keywords := _keyword_list(ctx, "attacker_keywords")
		var attacker_slugs := _as_string_array(ctx.get("attacker_slugs", []))
		var attacker_value: Variant = c["attacker_tags_any"]
		var attacker_tags: Array = attacker_value if attacker_value is Array else [attacker_value]
		var attacker_tag_match := false
		for raw_tag: Variant in attacker_tags:
			if _tag_present(attacker_keywords, attacker_slugs, str(raw_tag)):
				attacker_tag_match = true
				break
		if not attacker_tag_match:
			return false
	if c.has("attacker_model_tags_any"):
		var model_keywords := _keyword_list(ctx, "attacker_model_keywords")
		var model_slugs := _as_string_array(ctx.get("attacker_model_slugs", []))
		var model_value: Variant = c["attacker_model_tags_any"]
		var model_tags: Array = model_value if model_value is Array else [model_value]
		var model_tag_match := false
		for raw_model_tag: Variant in model_tags:
			if _tag_present(model_keywords, model_slugs, str(raw_model_tag)):
				model_tag_match = true
				break
		if not model_tag_match:
			return false
	if c.has("target_keywords") and not _has_all_keywords(_keyword_list(ctx, "target_keywords"), c["target_keywords"]):
		return false
	if c.has("datasheet_slug"):
		var owned_slug := str(ctx.get("datasheet_slug", ctx.get("attacker_datasheet_slug", "")))
		if not _condition_value_matches(c["datasheet_slug"], owned_slug):
			return false
	if c.has("target_datasheet_slug"):
		var target_slug := str(ctx.get("target_datasheet_slug", ""))
		if not _condition_value_matches(c["target_datasheet_slug"], target_slug):
			return false
	if c.has("weapon_keywords"):
		var weapon_keywords := _string_list(ctx.get("weapon_keywords", []))
		if not _has_all_keywords(weapon_keywords, c["weapon_keywords"]):
			return false
	if c.has("weapon_range_profile"):
		var profile_name := str(ctx.get("weapon_range_profile", ""))
		if not _condition_value_matches(c["weapon_range_profile"], profile_name):
			return false
	if c.has("target_has_keyword"):
		var target_keywords := _keyword_list(ctx, "target_keywords")
		if not _has_all_keywords(target_keywords, c["target_has_keyword"]):
			return false
	if c.has("attacker_has_keyword"):
		var attacker_keywords := _keyword_list(ctx, "attacker_keywords")
		if not _has_all_keywords(attacker_keywords, c["attacker_has_keyword"]):
			return false
	return true


static func _trigger_layer(trigger_name: String, descriptor: Dictionary) -> int:
	var raw := str(descriptor.get("layer", "add")).strip_edges().to_lower()
	if raw == "set":
		return ModifierPipeline.LAYER_SET
	if raw == "multiply":
		return ModifierPipeline.LAYER_MULTIPLY
	if trigger_name == "critical_hit_threshold":
		return ModifierPipeline.LAYER_SET
	return ModifierPipeline.LAYER_ADD


static func evaluate(descriptor: Dictionary, ctx: Dictionary) -> Dictionary:
	var applies := conditions_match(descriptor, ctx)
	var trigger_name := str(descriptor.get("trigger", ""))
	var value: Variant = descriptor.get("value", 0)
	var result: Dictionary = {
		"id": str(descriptor.get("id", "")),
		"source_id": str(descriptor.get("source_id", descriptor.get("id", ""))),
		"label": str(descriptor.get("label", descriptor.get("id", ""))),
		"trigger": trigger_name,
		"status": descriptor_status(descriptor),
		"applies": applies,
		"value": value,
		"entries": [],
	}
	if applies:
		result["entries"] = [{
			"source_id": result["source_id"],
			"label": result["label"],
			"layer": _trigger_layer(trigger_name, descriptor),
			"value": value,
			"note": str(descriptor.get("note", "")),
		}]
	return result


static func _candidate_descriptors(trigger: String, ctx: Dictionary, descriptors: Array) -> Array:
	if not descriptors.is_empty():
		return descriptors
	if not _cache_loaded:
		load_descriptors()
	var buckets_value: Variant = _index_by_trigger.get(trigger, null)
	if not buckets_value is Dictionary:
		return []
	var buckets: Dictionary = buckets_value
	var keys: Array[String] = ["*"]
	var detachment := str(ctx.get("attacker_detachment_id", ctx.get("detachment_id", "")))
	if not detachment.is_empty():
		keys.append("detachment:" + detachment)
	var attacker_ids_val: Variant = ctx.get("attacker_detachment_ids", null)
	if attacker_ids_val is Array:
		var attacker_ids: Array = attacker_ids_val
		for det_val: Variant in attacker_ids:
			var det_key := "detachment:" + str(det_val)
			if str(det_val) != "" and det_key not in keys:
				keys.append(det_key)
	var target_detachment := str(ctx.get("target_detachment_id", ""))
	if not target_detachment.is_empty():
		var target_key := "detachment:" + target_detachment
		if target_key not in keys:
			keys.append(target_key)
	var target_ids_val: Variant = ctx.get("target_detachment_ids", null)
	if target_ids_val is Array:
		var target_ids: Array = target_ids_val
		for t_det_val: Variant in target_ids:
			var t_det_key := "detachment:" + str(t_det_val)
			if str(t_det_val) != "" and t_det_key not in keys:
				keys.append(t_det_key)
	for slug_key: String in ["datasheet_slug", "attacker_datasheet_slug", "target_datasheet_slug"]:
		var slug := str(ctx.get(slug_key, ""))
		if not slug.is_empty():
			var data_key := "datasheet:" + slug
			if data_key not in keys:
				keys.append(data_key)
	var seen: Dictionary = {}
	var candidates: Array = []
	for key: String in keys:
		if not buckets.has(key):
			continue
		var entries: Array = buckets[key]
		for entry_value: Variant in entries:
			if not entry_value is Dictionary:
				continue
			var entry: Dictionary = entry_value
			var id := str(entry.get("id", ""))
			if seen.has(id):
				continue
			seen[id] = true
			candidates.append(entry)
	return candidates


static func _collect_filtered(trigger: String, ctx: Dictionary, descriptors: Array, pilot_enabled: bool) -> Array:
	var fired: Array = []
	for entry_value: Variant in _candidate_descriptors(trigger, ctx, descriptors):
		if not entry_value is Dictionary:
			continue
		var entry: Dictionary = entry_value
		if str(entry.get("trigger", "")) != trigger:
			continue
		var is_auth := descriptor_status(entry) == "authoritative"
		if not is_auth and not pilot_enabled:
			continue
		var outcome := evaluate(entry, ctx)
		if bool(outcome.get("applies", false)):
			fired.append(outcome)
	return fired


## Returns all matching descriptors (both pilot and authoritative) regardless of
## the match opt-in flag. Kept for explicit catalog/unit tests.
static func collect(trigger: String, ctx: Dictionary, descriptors: Array = []) -> Array:
	return _collect_filtered(trigger, ctx, descriptors, true)


## Match-aware collection: authoritative descriptors always run, pilot
## descriptors only when the match carry the legacy opt-in flag.
static func collect_for_state(trigger: String, ctx: Dictionary, state: Dictionary, descriptors: Array = []) -> Array:
	var pilot_enabled := bool(state.get("declarative_effects_enabled", false))
	return _collect_filtered(trigger, ctx, descriptors, pilot_enabled)


static func int_total(trigger: String, ctx: Dictionary, descriptors: Array = []) -> int:
	return _int_total_filtered(trigger, ctx, descriptors, true)


static func int_total_for_state(trigger: String, ctx: Dictionary, state: Dictionary, descriptors: Array = []) -> int:
	var pilot_enabled := bool(state.get("declarative_effects_enabled", false))
	return _int_total_filtered(trigger, ctx, descriptors, pilot_enabled)


static func _int_total_filtered(trigger: String, ctx: Dictionary, descriptors: Array, pilot_enabled: bool) -> int:
	var total := 0
	for outcome_value: Variant in _collect_filtered(trigger, ctx, descriptors, pilot_enabled):
		if outcome_value is Dictionary:
			var outcome: Dictionary = outcome_value
			var value: Variant = outcome.get("value", null)
			if value is int:
				total += int(value)
	return total


static func collector_mode(state: Dictionary) -> String:
	return "authoritative+pilot" if bool(state.get("declarative_effects_enabled", false)) else "authoritative"


static func _squad_datasheet_slug(state: Dictionary, squad: int) -> String:
	var squads: Dictionary = _as_dictionary(state.get("squads", {}))
	if squads.has(squad):
		var squad_info: Dictionary = _as_dictionary(squads[squad])
		var explicit := str(squad_info.get("datasheet_slug", "")).strip_edges()
		if not explicit.is_empty():
			return explicit
		var definition := str(squad_info.get("definition_id", "")).strip_edges()
		if not definition.is_empty():
			return definition.get_slice(":", 3) if definition.contains(":") else definition
	var units: Dictionary = _as_dictionary(state.get("units", {}))
	for unit_id: Variant in units:
		var unit_value: Variant = units[unit_id]
		if not unit_value is Dictionary:
			continue
		var unit: Dictionary = unit_value
		if int(unit.get("squad", -2)) != squad:
			continue
		var unit_def := str(unit.get("definition_id", "")).strip_edges()
		if not unit_def.is_empty():
			return unit_def.get_slice(":", 3) if unit_def.contains(":") else unit_def
	return ""


static func _target_datasheet_slug(state: Dictionary, target_squad: int) -> String:
	if target_squad < 0:
		return ""
	return _squad_datasheet_slug(state, target_squad)


static func _detachments_for_owner(state: Dictionary, owner: int) -> Array[String]:
	if owner < 0:
		return []
	var result: Array[String] = DetachmentStateScript.owner_detachments(state, owner)
	if owner not in [1, 2]:
		for top_key: String in ["detachments_all", "detachments"]:
			var top_value: Variant = state.get(top_key, null)
			if top_value is Dictionary:
				var top_dict: Dictionary = top_value
				for det_id: String in DetachmentStateScript.normalize_ids(top_dict.get(owner, top_dict.get(str(owner), null))):
					if det_id not in result:
						result.append(det_id)
	var doctrines_value: Variant = state.get("combat_doctrines", null)
	if doctrines_value is Dictionary:
		var doctrines: Dictionary = doctrines_value
		var assignments_val: Variant = doctrines.get("detachments", null)
		if assignments_val is Dictionary:
			var assignments: Dictionary = assignments_val
			var assigned_det := str(assignments.get(owner, assignments.get(str(owner), ""))).strip_edges()
			if not assigned_det.is_empty() and assigned_det != "none" and assigned_det not in result:
				result.append(assigned_det)
		var by_owner_value: Variant = doctrines.get(owner, doctrines.get(str(owner), null))
		if by_owner_value is Dictionary:
			var by_owner: Dictionary = by_owner_value
			var owner_det := str(by_owner.get("detachment", "")).strip_edges()
			if not owner_det.is_empty() and owner_det != "none" and owner_det not in result:
				result.append(owner_det)
		var common_det := str(doctrines.get("detachment", "")).strip_edges()
		if not common_det.is_empty() and common_det != "none" and common_det not in result:
			result.append(common_det)
	for key: Variant in state:
		var container_value: Variant = state[key]
		if not container_value is Dictionary:
			continue
		var container: Dictionary = container_value
		var detachment_map_value: Variant = container.get("detachments", null)
		if detachment_map_value is Dictionary:
			var detachment_map: Dictionary = detachment_map_value
			var found := str(detachment_map.get(owner, detachment_map.get(str(owner), ""))).strip_edges()
			if not found.is_empty() and found != "none" and found not in result:
				result.append(found)
		var secondary_value: Variant = container.get("secondary", null)
		if secondary_value is Dictionary:
			var secondary: Dictionary = secondary_value
			var secondary_map_value: Variant = secondary.get("detachments", null)
			if secondary_map_value is Dictionary:
				var secondary_map: Dictionary = secondary_map_value
				var secondary_found := str(secondary_map.get(owner, secondary_map.get(str(owner), ""))).strip_edges()
				if not secondary_found.is_empty() and secondary_found != "none" and secondary_found not in result:
					result.append(secondary_found)
	var fallback_det := str(state.get("detachment_id", "")).strip_edges()
	if not fallback_det.is_empty() and fallback_det != "none" and fallback_det not in result:
		result.append(fallback_det)
	return result


static func _detachment_for_owner(state: Dictionary, owner: int) -> String:
	var all_dets := _detachments_for_owner(state, owner)
	return all_dets[0] if not all_dets.is_empty() else ""


static func _squad_units(state: Dictionary, squad: int, alive_only: bool = true) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var units: Dictionary = _as_dictionary(state.get("units", {}))
	for unit_id: Variant in units:
		var unit_value: Variant = units[unit_id]
		if not unit_value is Dictionary:
			continue
		var unit: Dictionary = unit_value
		if int(unit.get("squad", -2)) != squad:
			continue
		if alive_only and (int(unit.get("wounds", 0)) <= 0 or not bool(unit.get("on_battlefield", true))):
			continue
		result.append(unit)
	return result


static func _unit_slug(unit: Dictionary) -> String:
	var definition := str(unit.get("definition_id", "")).strip_edges()
	if definition.contains(":"):
		return definition.get_slice(":", 3)
	return definition


static func _squad_keywords(state: Dictionary, squad: int, squad_info: Dictionary) -> Array:
	var keywords: Array = []
	for unit: Dictionary in _squad_units(state, squad, true):
		for keyword: String in _string_list(unit.get("keywords", [])):
			if keyword not in keywords:
				keywords.append(keyword)
	if keywords.is_empty():
		keywords = _string_list(squad_info.get("keywords", []))
	return keywords


static func _squad_slugs(state: Dictionary, squad: int) -> Array:
	var slugs: Array = []
	for unit: Dictionary in _squad_units(state, squad, true):
		var slug := _unit_slug(unit)
		if not slug.is_empty() and slug not in slugs:
			slugs.append(slug)
	return slugs


static func _model_unit(state: Dictionary, model: int) -> Dictionary:
	var units: Dictionary = _as_dictionary(state.get("units", {}))
	if not units.has(model):
		return {}
	return _as_dictionary(units[model])


static func _squad_allied(state: Dictionary, squad: int, squad_info: Dictionary) -> bool:
	if bool(squad_info.get("allied_unit", false)):
		return true
	for unit: Dictionary in _squad_units(state, squad, true):
		if bool(unit.get("allied_unit", false)):
			return true
	return false


static func _active_dread_abilities(state: Dictionary, owner: int) -> Array:
	var abilities: Array = []
	if owner < 0:
		return abilities
	var chaos_knights: Dictionary = _as_dictionary(state.get("chaos_knights", {}))
	var saw_ck := false
	var saw_non_allied := false
	var units: Dictionary = _as_dictionary(state.get("units", {}))
	for unit_id: Variant in units:
		var unit_value: Variant = units[unit_id]
		if not unit_value is Dictionary:
			continue
		var unit: Dictionary = unit_value
		if int(unit.get("owner", -1)) != owner or int(unit.get("wounds", 0)) <= 0:
			continue
		if "CHAOS KNIGHTS" not in _string_list(unit.get("keywords", [])):
			continue
		saw_ck = true
		if not bool(unit.get("allied_unit", false)):
			saw_non_allied = true
	if saw_ck and not saw_non_allied:
		return abilities
	abilities.append("DEATHLY-TERROR")
	var active_value: Variant = chaos_knights.get("active_dread", {})
	if active_value is Dictionary:
		var active_map: Dictionary = active_value
		var selected: Variant = active_map.get(owner, active_map.get(str(owner), []))
		if selected is Array:
			for raw_ability: Variant in selected:
				var ability := str(raw_ability).strip_edges().to_upper()
				if not ability.is_empty() and ability not in abilities:
					abilities.append(ability)
	return abilities


static func build_context(state: Dictionary, squad: int, target_squad: int, model: int, melee: bool) -> Dictionary:
	var squads: Dictionary = _as_dictionary(state.get("squads", {}))
	var units: Dictionary = _as_dictionary(state.get("units", {}))
	var attacker: Dictionary = _as_dictionary(squads.get(squad, {}))
	var target: Dictionary = _as_dictionary(squads.get(target_squad, {}))
	var distance := 0.0
	var squad_distance := 0.0
	if units.has(model):
		var model_unit := _model_unit(state, model)
		if not model_unit.is_empty():
			distance = INF
			for target_unit: Dictionary in _squad_units(state, target_squad, true):
				distance = minf(distance, BaseGeometry.edge_distance(model_unit, target_unit))
			if distance == INF:
				distance = 0.0
			squad_distance = INF
			for attacker_unit: Dictionary in _squad_units(state, squad, true):
				for target_unit: Dictionary in _squad_units(state, target_squad, true):
					squad_distance = minf(squad_distance, BaseGeometry.edge_distance(attacker_unit, target_unit))
			if squad_distance == INF:
				squad_distance = 0.0
	var model_unit_keywords: Array = _string_list(_model_unit(state, model).get("keywords", []))
	var model_unit_slugs: Array = []
	var model_slug := _unit_slug(_model_unit(state, model))
	if not model_slug.is_empty():
		model_unit_slugs.append(model_slug)
	var owner := int(attacker.get("owner", -1))
	var attacker_detachment_ids: Array[String] = []
	var explicit_att_det := str(attacker.get("detachment_id", "")).strip_edges()
	if not explicit_att_det.is_empty():
		attacker_detachment_ids.append(explicit_att_det)
	for owned_det: String in _detachments_for_owner(state, owner):
		if owned_det not in attacker_detachment_ids:
			attacker_detachment_ids.append(owned_det)
	var detachment := attacker_detachment_ids[0] if not attacker_detachment_ids.is_empty() else ""
	var remained := float(attacker.get("moved_distance", 0.0)) <= 0.001 and not bool(attacker.get("advanced", false)) and not bool(attacker.get("fell_back", false)) and not bool(attacker.get("set_up_this_turn", false))
	var attacker_below_starting := _below_starting_strength(state, squad)
	var target_owner := int(target.get("owner", -1))
	var target_detachment_ids: Array[String] = []
	var explicit_tgt_det := str(target.get("detachment_id", "")).strip_edges()
	if not explicit_tgt_det.is_empty():
		target_detachment_ids.append(explicit_tgt_det)
	if target_owner >= 0:
		for owned_tgt_det: String in _detachments_for_owner(state, target_owner):
			if owned_tgt_det not in target_detachment_ids:
				target_detachment_ids.append(owned_tgt_det)
	var target_detachment := target_detachment_ids[0] if not target_detachment_ids.is_empty() else ""
	var target_visible := _target_is_visible(state, model, target_squad, melee) if "warpbane-task-force" in attacker_detachment_ids else false
	var power_matrix := wholly_in_power_matrix(state, squad) if "canoptek-court" in attacker_detachment_ids else false
	var hallowed_ground := wholly_in_hallowed_ground(state, squad) if "warpbane-task-force" in attacker_detachment_ids else false
	var flow_of_magic := wholly_in_flow_of_magic(state, squad) if "hexwarp-thrallband" in attacker_detachment_ids else false
	return {
		"melee": melee,
		"weapon_range_profile": "melee" if melee else "ranged",
		"phase": str(state.get("phase", "")),
		"attacker_keywords": _squad_keywords(state, squad, attacker),
		"attacker_slugs": _squad_slugs(state, squad),
		"attacker_model_keywords": model_unit_keywords,
		"attacker_model_slugs": model_unit_slugs,
		"attacker_allied_unit": _squad_allied(state, squad, attacker),
		"active_dread_abilities": _active_dread_abilities(state, owner),
		"target_keywords": _squad_keywords(state, target_squad, target) if target_squad >= 0 else _as_string_array(target.get("keywords", [])),
		"charged_this_turn": bool(attacker.get("charged", false)),
		"remained_stationary": remained,
		"set_up_this_turn": bool(attacker.get("set_up_this_turn", false)),
		"advanced_this_turn": bool(attacker.get("advanced", false)),
		"moved_this_turn": float(attacker.get("moved_distance", 0.0)) > 0.001,
		"normal_moved_this_turn": bool(attacker.get("normal_moved_this_turn", false)),
		"disembarked_this_turn": _attacker_disembarked_this_turn(state, squad, attacker),
		"deep_strike_setup_this_turn": _attacker_deep_strike_setup_this_turn(state, squad, attacker),
		"target_visible": target_visible,
		"attacker_below_half_strength": _below_half(state, squad),
		"attacker_below_starting_strength": attacker_below_starting,
		"attacker_at_starting_strength": not attacker_below_starting,
		"attacker_not_battle_shocked": not bool(attacker.get("battle_shocked", false)),
		"target_battle_shocked": bool(target.get("battle_shocked", false)),
		"attacker_on_objective": _squad_on_objective(state, squad),
		"attacker_in_terrain_area": _squad_in_terrain_area(state, squad),
		"target_in_terrain_area": _squad_in_terrain_area(state, target_squad),
		"attacker_wholly_in_power_matrix": power_matrix,
		"attacker_wholly_in_hallowed_ground": hallowed_ground,
		"attacker_wholly_in_flow_of_magic": flow_of_magic,
		"distance_inches": distance,
		"squad_distance_inches": squad_distance,
		"target_on_objective": _squad_on_objective(state, target_squad),
		"target_below_half_strength": _below_half(state, target_squad),
		"target_at_or_below_half_strength": _at_or_below_half(state, target_squad),
		"detachment_id": detachment,
		"attacker_detachment_id": detachment,
		"attacker_detachment_ids": attacker_detachment_ids,
		"target_detachment_id": target_detachment,
		"target_detachment_ids": target_detachment_ids,
		"datasheet_slug": _squad_datasheet_slug(state, squad),
		"attacker_datasheet_slug": _squad_datasheet_slug(state, squad),
		"target_datasheet_slug": _target_datasheet_slug(state, target_squad),
		"weapon_keywords": [],
	}


static func _as_string_array(value: Variant) -> Array:
	return _string_list(value)


static func _below_half(state: Dictionary, target_squad: int) -> bool:
	var squads: Dictionary = _as_dictionary(state.get("squads", {}))
	if not squads.has(target_squad):
		return false
	var squad_info: Dictionary = _as_dictionary(squads[target_squad])
	var starting := int(squad_info.get("starting_strength", 0))
	if starting <= 0:
		return false
	var living := _squad_units(state, target_squad, true)
	if living.is_empty():
		return false
	if starting == 1:
		var only: Dictionary = living[0]
		return int(only.get("wounds", 0)) * 2 < int(only.get("max_wounds", only.get("wounds", 1)))
	return living.size() * 2 < starting


## Living model count below the squad's starting strength (11e wording).
static func _below_starting_strength(state: Dictionary, squad: int) -> bool:
	var squads: Dictionary = _as_dictionary(state.get("squads", {}))
	if not squads.has(squad):
		return false
	var squad_info: Dictionary = _as_dictionary(squads[squad])
	var starting := int(squad_info.get("starting_strength", 0))
	if starting <= 0:
		return false
	var living := _squad_units(state, squad, true)
	if living.is_empty():
		return false
	if starting == 1:
		var only: Dictionary = living[0]
		return int(only.get("wounds", 0)) < int(only.get("max_wounds", only.get("wounds", 1)))
	return living.size() < starting


static func _squad_on_objective(state: Dictionary, squad: int) -> bool:
	var mission: Dictionary = _as_dictionary(state.get("mission", {}))
	var objectives: Array = _as_array(mission.get("objectives", []))
	if objectives.is_empty():
		return false
	for objective_var: Variant in objectives:
		if not objective_var is Dictionary:
			continue
		var objective: Dictionary = objective_var
		var check_objective: Dictionary = objective.duplicate()
		if not check_objective.has("kind"):
			check_objective["kind"] = "terrain" if check_objective.get("bounds") is Rect2 else "marker"
		if not check_objective.has("position"):
			var bounds_value: Variant = check_objective.get("bounds", null)
			if bounds_value is Rect2:
				var objective_bounds: Rect2 = bounds_value
				check_objective["position"] = objective_bounds.get_center()
			else:
				check_objective["position"] = Vector2.ZERO
		for unit: Dictionary in _squad_units(state, squad, true):
			if Objectives.in_range(unit, check_objective):
				return true
	return false


static func _squad_in_terrain_area(state: Dictionary, squad: int) -> bool:
	var units: Dictionary = _as_dictionary(state.get("units", {}))
	for unit_id: Variant in units:
		var unit_value: Variant = units[unit_id]
		if not unit_value is Dictionary:
			continue
		var unit: Dictionary = unit_value
		if int(unit.get("squad", -2)) != squad:
			continue
		if int(unit.get("wounds", 0)) <= 0 or not bool(unit.get("on_battlefield", true)):
			continue
		for area: Dictionary in Terrain.model_areas(state, int(unit_id)):
			if str(area.get("category", "")) != "legacy":
				return true
	return false


static func _valid_zone(zone: Variant) -> bool:
	if zone is Rect2:
		var rect: Rect2 = zone
		return rect.size != Vector2.ZERO
	if zone is Dictionary:
		var zone_dict: Dictionary = zone
		return not zone_dict.is_empty()
	return false


static func _deployment_zone_for_owner(state: Dictionary, owner: int) -> Variant:
	if owner not in [1, 2]:
		return null
	var deployment: Dictionary = _as_dictionary(state.get("deployment", {}))
	var zones_value: Variant = deployment.get("zones", null)
	if zones_value is Dictionary:
		var zones: Dictionary = zones_value
		if zones.has(owner):
			return zones[owner]
		if zones.has(str(owner)):
			return zones[str(owner)]
	var mission: Dictionary = _as_dictionary(state.get("mission", {}))
	var mission_zones_value: Variant = mission.get("deployment_zones", null)
	if mission_zones_value is Dictionary:
		var mission_zones: Dictionary = mission_zones_value
		var attacker := int(mission.get("attacker", 0))
		if attacker == owner and mission_zones.has("attacker"):
			return mission_zones["attacker"]
		if attacker == 3 - owner and mission_zones.has("defender"):
			return mission_zones["defender"]
	return null


static func _board_size(state: Dictionary) -> Vector2:
	var raw: Variant = state.get("board_size", null)
	if raw is Vector2:
		var board_vector: Vector2 = raw
		return board_vector
	if raw is Array:
		var items: Array = raw
		if items.size() >= 2:
			return Vector2(float(items[0]), float(items[1]))
	return Vector2(float(state.get("board_width", 60.0)), float(state.get("board_height", 44.0)))


static func _model_wholly_in_zone(model: Dictionary, zone: Variant) -> bool:
	if not _valid_zone(zone):
		return false
	return DeploymentGeometry.fits_inside_zone(model, zone, 0.001)


static func _objective_zone_for_player(state: Dictionary, objective: Dictionary, player: int) -> String:
	var raw_zone := str(objective.get("zone", "")).strip_edges().to_lower()
	if raw_zone in ["nml", "no_mans_land"]:
		return "nml"
	if raw_zone == "p1_dz":
		return "own_dz" if player == 1 else "enemy_dz"
	if raw_zone == "p2_dz":
		return "enemy_dz" if player == 1 else "own_dz"
	if raw_zone in ["own_dz", "enemy_dz"]:
		return raw_zone
	var role := str(objective.get("role", "")).strip_edges().to_lower()
	if role in ["central", "expansion"]:
		return "nml"
	if role in ["attacker", "defender"]:
		var mission_attacker := int(_as_dictionary(state.get("mission", {})).get("attacker", 0))
		if mission_attacker in [1, 2]:
			var zone_owner := mission_attacker if role == "attacker" else 3 - mission_attacker
			return "own_dz" if zone_owner == player else "enemy_dz"
	var center := Vector2.ZERO
	var bounds_value: Variant = objective.get("bounds", null)
	var position_value: Variant = objective.get("position", null)
	if bounds_value is Rect2:
		var center_bounds: Rect2 = bounds_value
		center = center_bounds.get_center()
	elif position_value is Vector2:
		var center_position: Vector2 = position_value
		center = center_position
	var own: Variant = _deployment_zone_for_owner(state, player)
	var opp: Variant = _deployment_zone_for_owner(state, 3 - player)
	if _valid_zone(own) and DeploymentGeometry.point_in_zone(center, own, 0.001):
		return "own_dz"
	if _valid_zone(opp) and DeploymentGeometry.point_in_zone(center, opp, 0.001):
		return "enemy_dz"
	if _valid_zone(own) or _valid_zone(opp):
		return "nml"
	var board_w := float(state.get("board_width", 60.0))
	var dz := float(state.get("dz_depth", 12.0))
	var own_x := (center.x <= dz + Terrain.EPSILON) if player == 1 else (center.x >= board_w - dz - Terrain.EPSILON)
	var opp_x := (center.x >= board_w - dz - Terrain.EPSILON) if player == 1 else (center.x <= dz + Terrain.EPSILON)
	if opp_x:
		return "enemy_dz"
	if own_x:
		return "own_dz"
	return "nml"


static func _model_zone_for_player(state: Dictionary, model: Dictionary, player: int, fallback_centered: bool) -> String:
	var own: Variant = _deployment_zone_for_owner(state, player)
	var opp: Variant = _deployment_zone_for_owner(state, 3 - player)
	if _valid_zone(own) and _model_wholly_in_zone(model, own):
		return "own_dz"
	if _valid_zone(opp) and _model_wholly_in_zone(model, opp):
		return "enemy_dz"
	if _valid_zone(own) and _valid_zone(opp):
		return "nml"
	var pos: Vector2 = model.get("position", Vector2.ZERO)
	if fallback_centered:
		if player == 1:
			if pos.x <= -12.0 + Terrain.EPSILON:
				return "own_dz"
			if pos.x >= 12.0 - Terrain.EPSILON:
				return "enemy_dz"
			return "nml"
		if pos.x >= 12.0 - Terrain.EPSILON:
			return "own_dz"
		if pos.x <= -12.0 + Terrain.EPSILON:
			return "enemy_dz"
		return "nml"
	var board_w := float(state.get("board_width", 60.0))
	var dz := float(state.get("dz_depth", 12.0))
	var own_x := (pos.x <= dz + Terrain.EPSILON) if player == 1 else (pos.x >= board_w - dz - Terrain.EPSILON)
	var opp_x := (pos.x >= board_w - dz - Terrain.EPSILON) if player == 1 else (pos.x <= dz + Terrain.EPSILON)
	if opp_x:
		return "enemy_dz"
	if own_x:
		return "own_dz"
	return "nml"


static func _squad_has_keyword(state: Dictionary, squad: int, keyword: String) -> bool:
	var wanted := keyword.strip_edges().to_upper()
	for unit: Dictionary in _squad_units(state, squad, true):
		for owned: String in _string_list(unit.get("keywords", [])):
			if owned == wanted:
				return true
	return false


static func _unit_is_purifier(unit: Dictionary) -> bool:
	if _unit_slug(unit) == "purifier-squad":
		return true
	for owned: String in _string_list(unit.get("keywords", [])):
		if owned == "PURIFIER SQUAD":
			return true
	return false


static func _is_canoptek_court_state(state: Dictionary, player: int) -> bool:
	if player not in [1, 2]:
		return false
	if _detachment_for_owner(state, player) == "canoptek-court":
		return true
	var court: Dictionary = _as_dictionary(state.get("canoptek_court", {}))
	for owner: Variant in _as_array(court.get("owners", [])):
		if int(owner) == player:
			return true
	return false


static func wholly_in_power_matrix(state: Dictionary, squad: int) -> bool:
	var squads: Dictionary = _as_dictionary(state.get("squads", {}))
	if not squads.has(squad):
		return false
	var owner := int(_as_dictionary(squads[squad]).get("owner", -1))
	if not _is_canoptek_court_state(state, owner):
		return false
	var models: Array[Dictionary] = _squad_units(state, squad, true)
	if models.is_empty():
		return false
	var zones := {"own_dz": true, "nml": false, "enemy_dz": false}
	var court: Dictionary = _as_dictionary(state.get("canoptek_court", {}))
	var overrides: Dictionary = _as_dictionary(court.get("zones_override", {}))
	var override_value: Variant = overrides.get(owner, overrides.get(str(owner), null))
	if override_value is Dictionary:
		var override_map: Dictionary = override_value
		for zone_key: String in ["own_dz", "nml", "enemy_dz"]:
			if override_map.has(zone_key):
				zones[zone_key] = bool(override_map[zone_key])
	else:
		var nml_total := 0
		var nml_owned := 0
		var enemy_total := 0
		var enemy_owned := 0
		var mission: Dictionary = _as_dictionary(state.get("mission", {}))
		for objective_value: Variant in _as_array(mission.get("objectives", [])):
			if not objective_value is Dictionary:
				continue
			var objective: Dictionary = objective_value
			var zone := _objective_zone_for_player(state, objective, owner)
			var controller := int(objective.get("controller", 0))
			if zone == "nml":
				nml_total += 1
				if controller == owner:
					nml_owned += 1
			elif zone == "enemy_dz":
				enemy_total += 1
				if controller == owner:
					enemy_owned += 1
		if nml_total > 0 and nml_owned * 2 >= nml_total:
			zones["nml"] = true
		if enemy_total > 0 and enemy_owned * 2 >= enemy_total:
			zones["enemy_dz"] = true
	for model: Dictionary in models:
		var zone := _model_zone_for_player(state, model, owner, true)
		if not bool(zones.get(zone, false)):
			return false
	return true


static func wholly_in_hallowed_ground(state: Dictionary, squad: int) -> bool:
	var squads: Dictionary = _as_dictionary(state.get("squads", {}))
	if not squads.has(squad):
		return false
	var attacker: Dictionary = _as_dictionary(squads[squad])
	var owner := int(attacker.get("owner", -1))
	var grey_knights: Dictionary = _as_dictionary(state.get("grey_knights", {}))
	var overrides: Dictionary = _as_dictionary(grey_knights.get("hallowed_ground_override", {}))
	if bool(overrides.get(squad, overrides.get(str(squad), false))):
		return true
	if _detachment_for_owner(state, owner) != "warpbane-task-force":
		return false
	var models: Array[Dictionary] = _squad_units(state, squad, true)
	if models.is_empty():
		return false
	var purifier_models: Array[Dictionary] = []
	var units: Dictionary = _as_dictionary(state.get("units", {}))
	for unit_id: Variant in units:
		var unit_value: Variant = units[unit_id]
		if not unit_value is Dictionary:
			continue
		var unit: Dictionary = unit_value
		if int(unit.get("owner", -2)) != owner or int(unit.get("wounds", 0)) <= 0 or not bool(unit.get("on_battlefield", true)):
			continue
		if _unit_is_purifier(unit):
			purifier_models.append(unit)
	var nml_total := 0
	var nml_owned := 0
	var opp_total := 0
	var opp_owned := 0
	var mission: Dictionary = _as_dictionary(state.get("mission", {}))
	for objective_value: Variant in _as_array(mission.get("objectives", [])):
		if not objective_value is Dictionary:
			continue
		var objective: Dictionary = objective_value
		var zone := _objective_zone_for_player(state, objective, owner)
		var controlled := int(objective.get("controller", 0)) == owner
		if zone == "nml":
			nml_total += 1
			if controlled:
				nml_owned += 1
		elif zone == "enemy_dz":
			opp_total += 1
			if controlled:
				opp_owned += 1
	var nml_active := nml_total > 0 and nml_owned * 2 >= nml_total
	var opp_active := opp_total > 0 and opp_owned * 2 >= opp_total
	var own_zone: Variant = _deployment_zone_for_owner(state, owner)
	var opp_zone: Variant = _deployment_zone_for_owner(state, 3 - owner)
	for model: Dictionary in models:
		var in_own := _model_wholly_in_zone(model, own_zone) if _valid_zone(own_zone) else _model_zone_for_player(state, model, owner, false) == "own_dz"
		if in_own:
			continue
		var near_purifier := false
		for purifier: Dictionary in purifier_models:
			if BaseGeometry.edge_distance(model, purifier) <= 6.0 + Terrain.EPSILON:
				near_purifier = true
				break
		if near_purifier:
			continue
		if opp_active:
			var in_enemy := _model_wholly_in_zone(model, opp_zone) if _valid_zone(opp_zone) else _model_zone_for_player(state, model, owner, false) == "enemy_dz"
			if in_enemy:
				continue
		if nml_active:
			var in_nml := false
			if _valid_zone(own_zone) and _valid_zone(opp_zone):
				in_nml = DeploymentGeometry.in_no_mans_land(model, own_zone, opp_zone, _board_size(state))
			else:
				in_nml = _model_zone_for_player(state, model, owner, false) == "nml"
			if in_nml:
				continue
		return false
	return true


static func wholly_in_flow_of_magic(state: Dictionary, squad: int) -> bool:
	var squads: Dictionary = _as_dictionary(state.get("squads", {}))
	if not squads.has(squad):
		return false
	var owner := int(_as_dictionary(squads[squad]).get("owner", -1))
	if not _squad_has_keyword(state, squad, "THOUSAND SONS"):
		return false
	var thousand_sons: Dictionary = _as_dictionary(state.get("thousand_sons", {}))
	var overrides: Dictionary = _as_dictionary(thousand_sons.get("flow_of_magic_override", {}))
	if bool(overrides.get(squad, overrides.get(str(squad), false))):
		return true
	var models: Array[Dictionary] = _squad_units(state, squad, true)
	if models.is_empty():
		return false
	for unit: Dictionary in models:
		if str(unit.get("enhancement_id", "")) == "noctilith-mantle":
			return true
	var board_w := float(state.get("board_width", 60.0))
	var dz := float(state.get("dz_depth", 12.0))
	var nml_total := 0
	var nml_owned := 0
	var opp_total := 0
	var opp_owned := 0
	var mission: Dictionary = _as_dictionary(state.get("mission", {}))
	for objective_value: Variant in _as_array(mission.get("objectives", [])):
		if not objective_value is Dictionary:
			continue
		var objective: Dictionary = objective_value
		var opos := Vector2.ZERO
		var bounds_value: Variant = objective.get("bounds", null)
		var pos_value: Variant = objective.get("position", null)
		if bounds_value is Rect2:
			var flow_bounds: Rect2 = bounds_value
			opos = flow_bounds.get_center()
		elif pos_value is Vector2:
			var flow_position: Vector2 = pos_value
			opos = flow_position
		var ox := opos.x
		var o_own := (ox <= dz) if owner == 1 else (ox >= board_w - dz)
		var o_opp := (ox >= board_w - dz) if owner == 1 else (ox <= dz)
		var controlled := int(objective.get("controller", -1)) == owner
		if o_opp:
			opp_total += 1
			if controlled:
				opp_owned += 1
		elif not o_own:
			nml_total += 1
			if controlled:
				nml_owned += 1
	var nml_flow := nml_total > 0 and nml_owned * 2 >= nml_total
	var opp_flow := opp_total > 0 and opp_owned * 2 >= opp_total
	for unit: Dictionary in models:
		var unit_position_value: Variant = unit.get("position", Vector2.ZERO)
		var ux := 0.0
		if unit_position_value is Vector2:
			var flow_unit_position: Vector2 = unit_position_value
			ux = float(flow_unit_position.x)
		var in_own := (ux <= dz) if owner == 1 else (ux >= board_w - dz)
		var in_opp := (ux >= board_w - dz) if owner == 1 else (ux <= dz)
		if in_own:
			continue
		if in_opp:
			if not opp_flow:
				return false
		elif not nml_flow:
			return false
	return true


static func _at_or_below_half(state: Dictionary, target_squad: int) -> bool:
	var squads: Dictionary = _as_dictionary(state.get("squads", {}))
	if not squads.has(target_squad):
		return false
	var squad_info: Dictionary = _as_dictionary(squads[target_squad])
	var starting := int(squad_info.get("starting_strength", 0))
	if starting <= 0:
		return false
	var living: Array[Dictionary] = _squad_units(state, target_squad, true)
	if living.is_empty():
		return false
	if starting == 1:
		var only: Dictionary = living[0]
		return int(only.get("wounds", 0)) * 2 <= int(only.get("max_wounds", only.get("wounds", 1)))
	return living.size() * 2 <= starting


static func _attacker_disembarked_this_turn(state: Dictionary, squad: int, attacker: Dictionary) -> bool:
	var turn := int(state.get("turn", -2))
	if bool(attacker.get("disembarked_this_turn", false)):
		return true
	var squad_disembarked: Variant = attacker.get("disembarked_turn", null)
	if squad_disembarked != null and int(squad_disembarked) == turn:
		return true
	for unit: Dictionary in _squad_units(state, squad, true):
		if bool(unit.get("disembarked_this_turn", false)):
			return true
		var unit_disembarked: Variant = unit.get("disembarked_turn", null)
		if unit_disembarked != null and int(unit_disembarked) == turn:
			return true
	return false


static func _attacker_deep_strike_setup_this_turn(state: Dictionary, squad: int, attacker: Dictionary) -> bool:
	if bool(attacker.get("set_up_this_turn", false)) and bool(attacker.get("set_up_with_deep_strike", false)):
		return true
	var grey_knights: Dictionary = _as_dictionary(state.get("grey_knights", {}))
	var records: Dictionary = _as_dictionary(grey_knights.get("deep_strike_setup", {}))
	var record_value: Variant = records.get(squad, records.get(str(squad), null))
	if record_value is Dictionary:
		var record: Dictionary = record_value
		if int(record.get("turn", -1)) == int(state.get("turn", -2)):
			return true
	return false


static func _target_is_visible(state: Dictionary, model: int, target_squad: int, melee: bool) -> bool:
	if melee:
		return true
	if target_squad < 0 or not _as_dictionary(state.get("units", {})).has(model):
		return false
	if not _as_dictionary(state.get("squads", {})).has(target_squad):
		return false
	var sight := Terrain.targeting(state, model, target_squad)
	return bool(sight.get("visible", false))


## Applies every firing descriptor for the combat triggers into a mutable
## context/profile pair. Returns the fired outcomes for breakdown attribution.
## Authoritative descriptors always run; pilot descriptors stay opt-in behind
## state["declarative_effects_enabled"].
static func apply_to_combat(state: Dictionary, squad: int, target_squad: int, model: int, melee: bool, context: Dictionary, profile: Dictionary, descriptors: Array = []) -> Array:
	var ctx := build_context(state, squad, target_squad, model, melee)
	if context.has("weapon_keywords"):
		ctx["weapon_keywords"] = _string_list(context.get("weapon_keywords", []))
	elif profile.get("keywords") is Dictionary:
		ctx["weapon_keywords"] = _string_list(profile.get("keywords", {}))
	if context.has("weapon_range_profile"):
		ctx["weapon_range_profile"] = str(context.get("weapon_range_profile", "ranged" if not melee else "melee"))
	if context.has("distance_inches"):
		ctx["distance_inches"] = context.get("distance_inches", ctx.get("distance_inches", 0.0))
	if context.has("target_visible"):
		ctx["target_visible"] = bool(context.get("target_visible", false))
	var pilot_enabled := bool(state.get("declarative_effects_enabled", false))
	var fired: Array = []
	if descriptors.is_empty():
		descriptors = load_descriptors()
	for passive_trigger: String in PASSIVE_TRIGGERS:
		fired.append_array(_collect_filtered(passive_trigger, ctx, descriptors, pilot_enabled))
	for trigger_name: String in COMBAT_TRIGGERS:
		for outcome_value: Variant in _collect_filtered(trigger_name, ctx, descriptors, pilot_enabled):
			if not outcome_value is Dictionary:
				continue
			var outcome: Dictionary = outcome_value
			fired.append(outcome)
			var value: Variant = outcome.get("value", 0)
			var int_value := int(value) if value is int else 0
			match trigger_name:
				"hit_modifier":
					context["hit_modifier"] = clampi(int(context.get("hit_modifier", 0)) + int_value, -1, 1)
				"wound_modifier":
					context["wound_modifier"] = clampi(int(context.get("wound_modifier", 0)) + int_value, -1, 1)
				"ap_modifier":
					profile["ap"] = clampi(int(profile.get("ap", 0)) + int_value, -6, 0)
				"strength_modifier":
					var base_strength := int(profile.get("strength", 0))
					if base_strength > 0:
						profile["strength"] = maxi(1, base_strength + int_value)
				"attacks_modifier":
					context["attacks_modifier"] = int(context.get("attacks_modifier", 0)) + int_value
				"damage_modifier":
					var base_damage: Variant = profile.get("damage", null)
					if base_damage is int:
						profile["damage"] = maxi(1, int(base_damage) + int_value)
					else:
						context["damage_modifier"] = int(context.get("damage_modifier", 0)) + int_value
				"critical_hit_threshold":
					var threshold := clampi(int_value, 2, 6)
					var existing_value: Variant = context.get("critical_hit_threshold", null)
					if existing_value is int:
						context["critical_hit_threshold"] = mini(int(existing_value), threshold)
					else:
						context["critical_hit_threshold"] = threshold
				"defender_hit_modifier":
					context["defender_hit_modifier"] = clampi(int(context.get("defender_hit_modifier", 0)) + int_value, -1, 1)
				"defender_wound_modifier":
					context["defender_wound_modifier"] = clampi(int(context.get("defender_wound_modifier", 0)) + int_value, -1, 1)
				"defender_ap_modifier":
					context["defender_ap_modifier"] = int(context.get("defender_ap_modifier", 0)) + int_value
				"hit_reroll":
					if not bool(context.get("snap_shooting", false)) and not bool(context.get("indirect_fire", false)):
						context["hit_reroll"] = _combine_reroll(str(context.get("hit_reroll", "none")), str(value))
				"wound_reroll":
					context["wound_reroll"] = _combine_wound_reroll(str(context.get("wound_reroll", "none")), str(value))
				"grant_keyword":
					var keywords: Dictionary = _as_dictionary(profile.get("keywords", {}))
					if str(value) == "sustained-hits":
						keywords[str(value)] = maxi(1, int(keywords.get(str(value), 0)))
					else:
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
static func register_all() -> void:
	if _registered:
		return
	_registered = true
	for trigger_name: String in ALLOWED_TRIGGERS:
		RuleTriggerRegistry.register(trigger_name, "declarative:" + trigger_name, Callable(_registry_int_callback).bind(trigger_name), 50)


static func _registry_int_callback(state: Dictionary, squad: int, target_squad: int, model: int, melee: bool, trigger_name: String) -> int:
	var ctx := build_context(state, squad, target_squad, model, melee)
	return int_total_for_state(trigger_name, ctx, state)


## Authoritative passive helper: sums active move/oc/fnp descriptors for a squad
## or model with the supplied extra context fields (weapon/keywords etc).
static func passive_total_for_state(trigger_name: String, state: Dictionary, squad: int, model: int, extra_context: Dictionary = {}) -> int:
	var ctx := build_context(state, squad, -1, model, false)
	for key: Variant in extra_context:
		ctx[key] = extra_context[key]
	return int_total_for_state(trigger_name, ctx, state)


static func passive_entries_for_state(trigger_name: String, state: Dictionary, squad: int, model: int, extra_context: Dictionary = {}) -> Array:
	var ctx := build_context(state, squad, -1, model, false)
	for key: Variant in extra_context:
		ctx[key] = extra_context[key]
	return collect_for_state(trigger_name, ctx, state)
