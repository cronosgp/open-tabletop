extends RefCounted
## Data-driven classic formations and curated battles built only from the
## consolidated local Wahapedia 11e runtime catalog. Pure rules-layer module:
## zero UI or Node dependencies and an acyclic preload graph (the training
## roster is lazy-loaded inside functions because it preloads this module).
const Capabilities = preload("res://scripts/edition_11/army_capabilities.gd")
const Roster = preload("res://scripts/army_roster.gd")
const FactionRegistry = preload("res://scripts/edition_11/faction_registry.gd")
const DetachmentCatalog = preload("res://scripts/edition_11/detachment_catalog.gd")
const LeaderCatalog = preload("res://scripts/edition_11/leader_catalog.gd")
const Supports = preload("res://scripts/edition_11/support_attachments.gd")
const CurrentMarines = preload("res://scripts/edition_11/current_reference_marine_profiles.gd")
const SavedEquipment = preload("res://scripts/edition_11/saved_equipment_profiles.gd")
const ArmyLegality = preload("res://scripts/edition_11/army_legality.gd")
const Terrain = preload("res://scripts/edition_11/terrain.gd")
const CATALOG_PATH := "res://data/edition_11/classic_formations.json"
const CATALOG_ID := "classic-formations-11e-v1"
static var _catalog_cache: Dictionary = {}
static var _catalog_loaded := false
static var _built_lists: Dictionary = {}
static var _total_cache: Dictionary = {}

static func _catalog() -> Dictionary:
	if _catalog_loaded:
		return _catalog_cache
	_catalog_loaded = true
	var file := FileAccess.open(CATALOG_PATH, FileAccess.READ)
	if file == null:
		return _catalog_cache
	var document: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if document is Dictionary:
		var doc: Dictionary = document
		if str(doc.get("catalog_id", "")) == CATALOG_ID and int(doc.get("schema_version", 0)) == 1:
			_catalog_cache = doc
	return _catalog_cache

static func _raw_formations() -> Array:
	var raw: Variant = _catalog().get("formations", [])
	return raw if raw is Array else []

static func _raw_battles() -> Array:
	var raw: Variant = _catalog().get("battles", [])
	return raw if raw is Array else []

static func all_formations(tier: String = "", faction: String = "") -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for raw: Variant in _raw_formations():
		if not raw is Dictionary:
			continue
		var formation: Dictionary = raw
		if not tier.is_empty() and str(formation.get("tier", "")) != tier:
			continue
		if not faction.is_empty() and str(formation.get("faction", "")) != faction:
			continue
		result.append(formation.duplicate(true))
	return result

static func formation_by_id(formation_id: String) -> Dictionary:
	for raw: Variant in _raw_formations():
		if raw is Dictionary:
			var formation: Dictionary = raw
			if str(formation.get("id", "")) == formation_id:
				return formation.duplicate(true)
	return {}

static func all_battles(tier: String = "") -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for raw: Variant in _raw_battles():
		if not raw is Dictionary:
			continue
		var battle: Dictionary = raw
		if not tier.is_empty() and str(battle.get("tier", "")) != tier:
			continue
		result.append(battle.duplicate(true))
	return result

static func battle_by_id(battle_id: String) -> Dictionary:
	for raw: Variant in _raw_battles():
		if raw is Dictionary:
			var battle: Dictionary = raw
			if str(battle.get("id", "")) == battle_id:
				return battle.duplicate(true)
	return {}

static func chapter_keyword_for_slug(chapter_slug: String) -> String:
	if chapter_slug.is_empty():
		return ""
	var keyword := chapter_slug.replace("-", " ").to_upper()
	return keyword if CurrentMarines.CHAPTER_KEYWORD_NAMES.has(keyword) else ""

static func _default_composition_choice(faction: String, slug: String, models: int) -> Dictionary:
	var profile: Dictionary = FactionRegistry.profile(faction, slug)
	if not profile.has("composition_options"):
		return {}
	var defaults: Dictionary = profile.get("default_composition_choice_ids", {}) if profile.get("default_composition_choice_ids", {}) is Dictionary else {}
	var default_id := str(defaults.get(models, defaults.get(str(models), profile.get("default_composition_choice_id", ""))))
	var options: Array = profile.get("composition_options", []) if profile.get("composition_options", []) is Array else []
	for raw: Variant in options:
		if raw is Dictionary:
			var option: Dictionary = raw
			if int(option.get("models", -1)) == models and str(option.get("id", "")) == default_id:
				return option.duplicate(true)
	return {}

static func _attachment_is_legal(leader_definition: String, target_definition: String, leader_slug: String, target_slug: String) -> bool:
	if LeaderCatalog.ATTACHMENTS.has(leader_definition):
		var targets: Array = LeaderCatalog.ATTACHMENTS[leader_definition]
		if target_definition in targets:
			return true
	if Supports.BODYGUARDS.has(leader_slug) and target_slug in Supports.links(leader_slug):
		return true
	return false

static func _find_entry_copy(entries: Array, slug: String, models_filter: int, used_copy_ids: Dictionary) -> Dictionary:
	for raw: Variant in entries:
		if not raw is Dictionary:
			continue
		var entry: Dictionary = raw
		if str(entry.get("unit_id", "")).get_slice(":", 3) != slug:
			continue
		if models_filter > 0 and int(entry.get("models", 0)) != models_filter:
			continue
		var copy_ids: Array = entry.get("copy_instance_ids", []) if entry.get("copy_instance_ids", []) is Array else []
		for copy_index in range(copy_ids.size()):
			var copy_id := str(copy_ids[copy_index])
			if not used_copy_ids.has(copy_id):
				return {"entry": entry, "copy_index": copy_index, "copy_id": copy_id}
	return {}

static func _build_list(formation: Dictionary) -> Dictionary:
	var faction := str(formation.get("faction", ""))
	var folder := FactionRegistry.folder_for(faction)
	var formation_id := str(formation.get("id", ""))
	var category := str(formation.get("category", "incursion"))
	var points_limit := int(formation.get("points_limit", 1000))
	var primary_detachment := str(formation.get("detachment_id", ""))
	var detachment_ids: Array[String] = []
	var raw_detachment_ids: Variant = formation.get("detachment_ids", null)
	if raw_detachment_ids is Array:
		for item: Variant in raw_detachment_ids:
			var det_id := str(item).strip_edges()
			if not det_id.is_empty() and det_id not in detachment_ids:
				detachment_ids.append(det_id)
	if primary_detachment.is_empty() and not detachment_ids.is_empty():
		primary_detachment = detachment_ids[0]
	if detachment_ids.is_empty() and not primary_detachment.is_empty():
		detachment_ids.append(primary_detachment)
	if folder.is_empty() or DetachmentCatalog.detachment_for(faction, primary_detachment).is_empty():
		return {"error": "Classic formation %s references an unknown detachment for %s." % [formation_id, faction]}
	for listed_detachment: String in detachment_ids:
		if DetachmentCatalog.detachment_for(faction, listed_detachment).is_empty():
			return {"error": "Classic formation %s references an unknown detachment '%s' for %s." % [formation_id, listed_detachment, faction]}
	var allow_allies := bool(formation.get("allow_allies", false))
	var list: Dictionary = Roster.new_list("11e", faction, category, points_limit)
	list.id = formation_id
	list.name = str(formation.get("name", formation_id))
	list.pricing_source = CATALOG_ID
	list.catalog_digest = Capabilities.current_reference_digest(faction)
	list.notes = "%s Focus: %s 11e Local Catalog · Legality Checked (local validation, not official certification)." % [str(formation.get("briefing", "")), str(formation.get("focus", ""))]
	list.detachments = detachment_ids.duplicate()
	list.allow_allies = allow_allies
	var built_entries: Array[Dictionary] = []
	var seen_copy_ids: Dictionary = {}
	var raw_entries: Array = formation.get("entries", []) if formation.get("entries", []) is Array else []
	for entry_index in range(raw_entries.size()):
		var raw: Variant = raw_entries[entry_index]
		if not raw is Dictionary:
			return {"error": "Classic formation %s has an invalid entry." % formation_id}
		var spec: Dictionary = raw
		var slug := str(spec.get("slug", ""))
		var models := int(spec.get("models", 0))
		var copies := int(spec.get("copies", 1))
		var entry_faction := str(spec.get("faction", faction)).strip_edges()
		if entry_faction.is_empty():
			entry_faction = faction
		var entry_folder := FactionRegistry.folder_for(entry_faction)
		if entry_folder.is_empty():
			return {"error": "Classic formation %s: %s references unknown faction '%s'." % [formation_id, slug, entry_faction]}
		var canonical := "40kdc:11e:%s:%s" % [entry_folder, slug]
		var resolved: Dictionary = Capabilities.resolve(entry_faction, canonical, true)
		if not str(resolved.get("error", "")).is_empty():
			return {"error": "Classic formation %s: %s" % [formation_id, str(resolved.error)]}
		var choice_unit: Dictionary = {}
		var resolved_unit: Variant = resolved.get("unit", {})
		if resolved_unit is Dictionary:
			var unit_dict: Dictionary = resolved_unit
			choice_unit = unit_dict.duplicate(true)
		choice_unit["id"] = canonical
		choice_unit["edition"] = "11e"
		choice_unit["faction"] = entry_faction
		choice_unit["role"] = Roster.role(choice_unit.get("keywords", []) if choice_unit.get("keywords", []) is Array else [])
		var choice: Dictionary = Capabilities.current_catalog_choice(choice_unit)
		if choice.is_empty():
			return {"error": "Classic formation %s: %s is not in the consolidated local construction catalog." % [formation_id, slug]}
		var options: Array = choice.get("options", []) if choice.get("options", []) is Array else []
		var option_index := -1
		for index in range(options.size()):
			var option_variant: Variant = options[index]
			if option_variant is Dictionary:
				var option_dict: Dictionary = option_variant
				if int(option_dict.get("models", -1)) == models:
					option_index = index
					break
		if option_index < 0:
			return {"error": "Classic formation %s: %s (%d models) is not a supported construction size." % [formation_id, slug, models]}
		var entry: Dictionary = Roster.entry(choice, option_index, copies, _default_composition_choice(entry_faction, slug, models))
		var copy_ids: Array[String] = []
		for copy_index in range(copies):
			copy_ids.append("%s:%s:%d:%d" % [formation_id, slug, entry_index, copy_index])
		entry["copy_instance_ids"] = copy_ids
		Roster.normalize_copy_instance_ids_with_seen(entry, seen_copy_ids)
		Roster.normalize_model_equipment(entry, true)
		if SavedEquipment.supports_unit(canonical):
			Roster.normalize_unit_equipment(entry)
		built_entries.append(entry)
	list.entries = built_entries
	var warlord_slug := str(formation.get("warlord_slug", ""))
	if not warlord_slug.is_empty():
		var found: Dictionary = _find_entry_copy(built_entries, warlord_slug, 0, {})
		if not found.is_empty():
			var warlord_entry: Dictionary = found.entry
			list.warlord_model_id = Roster.model_instance_id(warlord_entry, 0, 0)
	var assignments: Array[Dictionary] = []
	var used_targets: Dictionary = {}
	var used_leaders: Dictionary = {}
	var raw_attachments: Array = formation.get("leader_attachments", []) if formation.get("leader_attachments", []) is Array else []
	for raw_attachment: Variant in raw_attachments:
		if not raw_attachment is Dictionary:
			continue
		var attachment: Dictionary = raw_attachment
		var leader_slug := str(attachment.get("leader_slug", ""))
		var target_slug := str(attachment.get("target_slug", ""))
		var target_models := int(attachment.get("target_models", 0))
		var leader_definition := "40kdc:11e:%s:%s" % [folder, leader_slug]
		var target_definition := "40kdc:11e:%s:%s" % [folder, target_slug]
		if not _attachment_is_legal(leader_definition, target_definition, leader_slug, target_slug):
			continue
		var leader_found: Dictionary = _find_entry_copy(built_entries, leader_slug, 0, used_leaders)
		var target_found: Dictionary = _find_entry_copy(built_entries, target_slug, target_models, used_targets)
		if leader_found.is_empty() or target_found.is_empty():
			continue
		var leader_entry: Dictionary = leader_found.entry
		var leader_model_id := Roster.model_instance_id(leader_entry, int(leader_found.get("copy_index", 0)), 0)
		if leader_model_id.is_empty() or used_leaders.has(leader_model_id):
			continue
		used_leaders[leader_model_id] = true
		used_targets[str(target_found.get("copy_id", ""))] = true
		assignments.append({"leader_model_id": leader_model_id, "target_copy_id": str(target_found.get("copy_id", ""))})
	list.leader_assignments = assignments
	Roster.normalize_formation_assignments(list)
	var validation_error := Roster.validate(list)
	if not validation_error.is_empty():
		return {"error": "Classic formation %s: %s" % [formation_id, validation_error]}
	list["preset_detachment_id"] = primary_detachment
	list["preset_detachment_ids"] = detachment_ids.duplicate()
	list["preset_chapter_id"] = str(formation.get("chapter_id", ""))
	list["preset_tier"] = str(formation.get("tier", ""))
	list["preset_formation_id"] = formation_id
	return list

static func _built_list(formation_id: String) -> Dictionary:
	if _built_lists.has(formation_id):
		var cached: Variant = _built_lists[formation_id]
		if cached is Dictionary:
			var cached_dict: Dictionary = cached
			return cached_dict.duplicate(true)
		return {}
	var formation: Dictionary = formation_by_id(formation_id)
	if formation.is_empty():
		return {"error": "Unknown classic formation: " + formation_id}
	var built: Dictionary = _build_list(formation)
	if str(built.get("error", "")).is_empty():
		_built_lists[formation_id] = built.duplicate(true)
	return built

static func to_roster_list(formation_id: String, as_editable_copy: bool = false) -> Dictionary:
	var built: Dictionary = _built_list(formation_id)
	if not str(built.get("error", "")).is_empty():
		return built
	if not as_editable_copy:
		return built
	var editable: Dictionary = built.duplicate(true)
	editable.id = ""
	editable.erase("preset_detachment_id")
	editable.erase("preset_detachment_ids")
	editable.erase("preset_chapter_id")
	editable.erase("preset_tier")
	editable.erase("preset_formation_id")
	return editable

static func formation_total(formation_id: String) -> int:
	if _total_cache.has(formation_id):
		return int(_total_cache[formation_id])
	var total := -1
	var list: Dictionary = _built_list(formation_id)
	if str(list.get("error", "")).is_empty():
		var training: Object = load("res://scripts/edition_11/training_roster.gd")
		if training != null:
			var report: Dictionary = training.call("inspect", list, {}, true)
			if str(report.get("error", "")).is_empty():
				total = int(report.get("total", -1))
	_total_cache[formation_id] = total
	return total

static func battle_launch_config(battle_id: String, swapped: bool = false) -> Dictionary:
	var battle: Dictionary = battle_by_id(battle_id)
	if battle.is_empty():
		return {"error": "Unknown classic battle: " + battle_id}
	var tier := str(battle.get("tier", ""))
	if tier not in ["skirmish", "classic", "strike_force"]:
		return {"error": "Battle %s has an unsupported tier." % battle_id}
	var is_skirmish := tier == "skirmish"
	var official_mission := not is_skirmish
	var terrain_layout := str(battle.get("terrain_layout", "skirmish-incursion-dense-v2" if is_skirmish else ""))
	if terrain_layout.is_empty():
		return {"error": "Battle %s does not declare a terrain layout." % battle_id}
	var terrain_profile: Dictionary = Terrain.layout(terrain_layout)
	if terrain_profile.has("error"):
		return {"error": "Battle %s: %s" % [battle_id, str(terrain_profile.error)]}
	var deployment_map_id := str(battle.get("deployment_map_id", ""))
	if official_mission:
		if not Terrain.is_official_board_layout(terrain_layout):
			return {"error": "Classic battle %s must use an official 16-piece v2 board." % battle_id}
		var board_map_id := Terrain.deployment_map_for_layout(terrain_layout)
		if deployment_map_id.is_empty():
			deployment_map_id = board_map_id
		if deployment_map_id != board_map_id:
			return {"error": "Battle %s deployment '%s' does not match board '%s' ('%s')." % [battle_id, deployment_map_id, terrain_layout, board_map_id]}
	var primary_mission := str(battle.get("primary_mission", "battlefield-dominance"))
	var secondary_pair := str(battle.get("secondary_pair", "engage-assassination"))
	var first_id := str(battle.get("player1_formation_id", ""))
	var second_id := str(battle.get("player2_formation_id", ""))
	if swapped:
		var tmp := first_id
		first_id = second_id
		second_id = tmp
	var formation_ids := {1: first_id, 2: second_id}
	var training: Object = load("res://scripts/edition_11/training_roster.gd")
	if training == null:
		return {"error": "Training roster admission is unavailable for classic battles."}
	var options: Dictionary = {
		"manual_allocation": true,
		"varied_equipment": false,
		"core_stratagems": true,
		"movement_rerolls": true,
		"attack_rerolls": true,
		"save_rerolls": true,
		"damage_rerolls": true,
		"hazard_rerolls": true,
		"count_rerolls": true,
		"escape_rerolls": true,
		"objective_secured": false,
		"implacable_eradication": false,
		"hail_of_bolts": false,
		"oath_of_moment": false,
		"reanimation_protocols": true,
		"combat_doctrines": true,
		"awakened_dynasty": true,
		"unit_abilities": true,
		"official_mission": official_mission,
		"checked_rosters": false,
		"marine_detachment": "none",
		"marine_detachments": {1: "none", 2: "none"},
		"marine_chapters": {1: "", 2: ""},
		"terrain_layout": terrain_layout,
	}
	if official_mission:
		options["deployment_map_id"] = deployment_map_id
		options["primary_mission"] = primary_mission
		options["primary_missions"] = {1: primary_mission, 2: primary_mission}
		options["primary_overrides"] = {1: true, 2: true}
		options["secondary_pair"] = secondary_pair
	# NOTE: legality_mode is deliberately not a PreparedTraining option here.
	# Setting it would flip state.enforce_full_legality and make the deployment
	# seal reject Dedicated Transports that start empty, which the Solo AI
	# heuristic cannot embark around. Formation legality is instead asserted
	# directly against ArmyLegality with matched_play (see config below).
	var lists: Dictionary = {}
	var selections: Dictionary = {}
	var declarations: Dictionary = {}
	var detachments_by_owner: Dictionary = {}
	var multi_detachments: Dictionary = {}
	var detachment_options_by_owner: Dictionary = {}
	var marine_detachments: Dictionary = {1: "none", 2: "none"}
	var marine_chapters: Dictionary = {1: "", 2: ""}
	for owner: int in [1, 2]:
		var fid := str(formation_ids[owner])
		var formation: Dictionary = formation_by_id(fid)
		if formation.is_empty():
			return {"error": "Battle %s references unknown formation %s." % [battle_id, fid]}
		var list: Dictionary = to_roster_list(fid)
		if not str(list.get("error", "")).is_empty():
			return {"error": "Player %d: %s" % [owner, str(list.error)]}
		var report: Dictionary = training.call("admit_current_catalog", list)
		if not str(report.get("error", "")).is_empty():
			return {"error": "Player %d: %s" % [owner, str(report.error)]}
		var faction := str(formation.get("faction", ""))
		var detachment_id := str(formation.get("detachment_id", ""))
		var detachment_ids := [detachment_id]
		var raw_detachment_ids: Variant = formation.get("detachment_ids", null)
		if raw_detachment_ids is Array:
			var raw_detachment_list: Array = raw_detachment_ids
			if not raw_detachment_list.is_empty():
				detachment_ids = raw_detachment_list.duplicate()
		var legality_context: Dictionary = {"detachment_id": detachment_id, "detachments": detachment_ids, "legality_mode": "matched_play"}
		var legality: Dictionary = ArmyLegality.evaluate_selection(report, legality_context)
		if not bool(legality.get("valid", false)):
			var errors_value: Variant = legality.get("errors", [])
			var legality_errors: Array = errors_value if errors_value is Array else []
			var first_error := str(legality_errors[0]) if not legality_errors.is_empty() else str(legality.get("error", "unknown legality error"))
			return {"error": "Player %d formation %s failed matched-play legality: %s" % [owner, fid, first_error]}
		lists[owner] = list
		selections[owner] = report.get("selection", {})
		detachments_by_owner[owner] = detachment_id
		multi_detachments[owner] = detachment_ids.duplicate()
		var player_detachment_options: Dictionary = {}
		player_detachment_options["detachment_ids"] = detachment_ids.duplicate()
		if faction == "Space Marines":
			marine_detachments[owner] = detachment_id
			marine_chapters[owner] = chapter_keyword_for_slug(str(formation.get("chapter_id", "")))
			player_detachment_options["marine_detachment"] = detachment_id
			player_detachment_options["marine_detachments"] = {owner: detachment_id}
		else:
			var option_key := FactionRegistry.detachment_option_key(faction)
			if not option_key.is_empty():
				options[option_key] = detachment_id
				player_detachment_options[option_key] = detachment_id
		detachment_options_by_owner[owner] = player_detachment_options
		var refs: Dictionary = training.call("stable_model_refs", list, report.get("selection", {}))
		if not str(refs.get("error", "")).is_empty():
			return {"error": "Player %d: %s" % [owner, str(refs.error)]}
		var mapped: Dictionary = training.call("stable_formation_declaration", list, refs)
		if not str(mapped.get("error", "")).is_empty():
			return {"error": "Player %d: %s" % [owner, str(mapped.error)]}
		var declaration: Dictionary = mapped.get("declaration", {}) if mapped.get("declaration", {}) is Dictionary else {}
		if not declaration.is_empty():
			declarations[owner] = declaration
	options["detachments"] = multi_detachments
	options["marine_detachments"] = marine_detachments
	options["marine_chapters"] = marine_chapters
	options["marine_detachment"] = str(marine_detachments[1]) if str(marine_detachments[1]) != "none" else str(marine_detachments[2])
	options["army_declarations"] = declarations
	return {
		"error": "",
		"legality_mode": "matched_play",
		"battle": battle,
		"swapped": swapped,
		"formation_ids": formation_ids,
		"lists": lists,
		"selections": selections,
		"options": options,
		"detachments_by_owner": detachments_by_owner,
		"detachment_options": detachment_options_by_owner,
		"marine_detachments": marine_detachments,
		"marine_chapters": marine_chapters,
		"terrain_layout": terrain_layout,
		"deployment_map_id": deployment_map_id,
		"official_mission": official_mission,
		"primary_mission": primary_mission if official_mission else "",
		"secondary_pair": secondary_pair if official_mission else "",
	}
