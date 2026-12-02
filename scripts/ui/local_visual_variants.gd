extends RefCounted
## Read-only local visual-variant resolution extracted from main.gd.
## Callers supply match state, local army drafts and the model-import service;
## this module never mutates scene nodes or match state.

const Combat = preload("res://scripts/edition_11/combat_scenario.gd")
const ArmyBuilder = preload("res://scripts/army_builder_panel.gd")
const TrainingRoster = preload("res://scripts/edition_11/training_roster.gd")

static func canonical_definition(faction: String, unit_id: String) -> String:
	if unit_id.begins_with("40kdc:11e:"):
		return TrainingRoster.Capabilities.canonical_id(faction, unit_id)
	return Combat.RosterValidation.A.canonical_id(faction, unit_id)

static func palette_variant(state: Dictionary, armies: Dictionary, model_id: int, appearance_index: int = -2) -> String:
	var unit: Dictionary = state.units.get(model_id, {})
	var army: Dictionary = armies.get(int(unit.get("owner", 0)), {})
	if appearance_index == -2: appearance_index = unit_appearance_index(state, armies, model_id)
	if appearance_index < 0: return ""
	var palette: Dictionary = army.get("visual_palette", {})
	for definition: String in palette:
		if canonical_definition(str(army.get("faction", "")), definition) == str(unit.get("definition_id", "")):
			return ArmyBuilder.Roster.palette_variant(army, definition, appearance_index)
	return ""

static func unit_appearance_index(state: Dictionary, armies: Dictionary, model_id: int) -> int:
	if not state.has("squads") or not state.units.has(model_id): return -1
	var visual_ref := visual_copy_ref(state, armies, model_id)
	if not visual_ref.is_empty(): return int(visual_ref.get("appearance_index", -1))
	var unit: Dictionary = state.units[model_id]
	var owner := int(unit.get("owner", 0))
	var target_definition := str(unit.get("definition_id", ""))
	var squads: Array[int] = []
	for squad_id: int in state.squads:
		if int(state.squads[squad_id].get("owner", 0)) != owner: continue
		var squad_models: Array[int] = []
		for candidate_id: int in state.units:
			if int(state.units[candidate_id].get("squad", -1)) == squad_id: squad_models.append(candidate_id)
		if squad_models.is_empty(): continue
		var contains_definition := false
		for candidate_id: int in squad_models:
			if str(state.units[candidate_id].get("definition_id", "")) == target_definition:
				contains_definition = true
				break
		if contains_definition: squads.append(squad_id)
	squads.sort()
	return squads.find(int(unit.get("squad", -1)))

static func visual_copy_ref(state: Dictionary, armies: Dictionary, model_id: int) -> Dictionary:
	if not state.units.has(model_id): return {}
	var unit: Dictionary = state.units[model_id]
	var owner := int(unit.get("owner", 0))
	if not armies.has(owner): return {}
	var army: Dictionary = armies[owner]
	var original_squad := floori(float(model_id) / 100.0)
	var offset := original_squad - owner
	if offset < 0 or offset % 2 != 0: return {}
	var match_unit_index := int(offset / 2)
	var target_definition := str(unit.get("definition_id", ""))
	for entry: Dictionary in army.get("entries", []):
		if canonical_definition(str(army.get("faction", "")), str(entry.get("unit_id", ""))) != target_definition: continue
		var unit_indices: Variant = entry.get("match_unit_indices", [])
		var appearance_indices: Variant = entry.get("match_appearance_indices", [])
		if not unit_indices is Array or not appearance_indices is Array or unit_indices.size() != int(entry.get("copies", 0)) or appearance_indices.size() != unit_indices.size(): continue
		var copy_index: int = unit_indices.find(match_unit_index)
		if copy_index < 0: continue
		return {"entry": entry, "copy_index": copy_index, "appearance_index": int(appearance_indices[copy_index])}
	return {}

static func visual_variant(state: Dictionary, armies: Dictionary, model_imports: Variant, model_id: int, appearance_index: int = -2) -> String:
	var override_id := model_visual_override(state, armies, model_id, appearance_index)
	if not override_id.is_empty(): return override_id
	var role_variant := equipment_visual_variant(state, armies, model_imports, model_id, appearance_index)
	if not role_variant.is_empty(): return role_variant
	return unit_visual_variant(state, armies, model_id, appearance_index)

static func equipment_visual_variant(state: Dictionary, armies: Dictionary, model_imports: Variant, model_id: int, appearance_index: int = -2) -> String:
	var options := equipment_visual_variants(state, armies, model_imports, model_id, appearance_index)
	return options[0] if not options.is_empty() else ""

static func equipment_visual_variants(state: Dictionary, armies: Dictionary, model_imports: Variant, model_id: int, appearance_index: int = -2) -> Array[String]:
	var options: Array[String] = []
	if model_imports == null or not state.units.has(model_id): return options
	var unit: Dictionary = state.units[model_id]
	if appearance_index == -2: appearance_index = unit_appearance_index(state, armies, model_id)
	var shared_variant := unit_visual_variant(state, armies, model_id, appearance_index)
	var palette_variant_id := palette_variant(state, armies, model_id, appearance_index)
	var definition := str(unit.get("definition_id", ""))
	var family_identity := shared_variant if not shared_variant.is_empty() else palette_variant_id
	if family_identity.is_empty(): family_identity = model_imports.automatic_variant_for(definition, maxi(0, appearance_index))
	if not model_imports.visual_variant_is_ready(family_identity, definition): return options
	var family: String = model_imports.visual_family_for(family_identity, definition, maxi(0, appearance_index), family_identity.is_empty())
	if family.is_empty(): return options
	# The automatic base sculpt also establishes a family when no explicit palette
	# exists. Never pull a Sergeant or equipment sculpt from a different TTS group;
	# an unavailable matching sculpt falls back to the same unit appearance.
	return model_imports.ordered_equipment_visual_variants_for(unit, family, false)

static func visual_loadout_signature(unit: Dictionary) -> String:
	var model_roles: Dictionary = {}
	for key: Variant in unit:
		var name := str(key)
		if name == "sergeant" or name == "intercessor_grenade_launcher" or name == "intercessor_rifle_choice" or name == "intercessor_melee_choice" or name == "model_role" or name.ends_with("_role") or name.ends_with("_model"):
			model_roles[name] = unit[key]
	return JSON.stringify({
		"definition_id": str(unit.get("definition_id", "")),
		"ranged_weapons": unit.get("ranged_weapons", []),
		"melee_weapons": unit.get("melee_weapons", []),
		"model_roles": model_roles,
	}).sha256_text()

static func model_visual_override(state: Dictionary, armies: Dictionary, model_id: int, appearance_index: int = -2) -> String:
	if appearance_index == -2: appearance_index = unit_appearance_index(state, armies, model_id)
	if appearance_index < 0 or not state.units.has(model_id): return ""
	var unit: Dictionary = state.units[model_id]
	var visual_ref := visual_copy_ref(state, armies, model_id)
	if not visual_ref.is_empty():
		var mapped_entry: Dictionary = visual_ref.entry
		var mapped_model_index := posmod(model_id, 100)
		var mapped_model_id := ArmyBuilder.Roster.model_instance_id(mapped_entry, int(visual_ref.copy_index), mapped_model_index)
		return ArmyBuilder.Roster.model_visual_override_by_id(mapped_entry, mapped_model_id)
	var owner := int(unit.get("owner", 0))
	if not armies.has(owner): return ""
	var army: Dictionary = armies[owner]
	var target_definition := str(unit.get("definition_id", ""))
	var model_index := model_appearance_index(state, model_id)
	var cursor := 0
	for entry: Dictionary in army.get("entries", []):
		if canonical_definition(str(army.get("faction", "")), str(entry.get("unit_id", ""))) != target_definition: continue
		for copy_index in range(int(entry.get("copies", 1))):
			if cursor == appearance_index:
				var stable_model_id := ArmyBuilder.Roster.model_instance_id(entry, copy_index, model_index)
				return ArmyBuilder.Roster.model_visual_override_by_id(entry, stable_model_id)
			cursor += 1
	return ""

static func unit_visual_variant(state: Dictionary, armies: Dictionary, model_id: int, appearance_index: int = -2) -> String:
	if appearance_index == -2: appearance_index = unit_appearance_index(state, armies, model_id)
	if appearance_index < 0 or not state.units.has(model_id): return ""
	var unit: Dictionary = state.units[model_id]
	var visual_ref := visual_copy_ref(state, armies, model_id)
	if not visual_ref.is_empty():
		return ArmyBuilder.Roster.unit_visual_variant(visual_ref.entry, int(visual_ref.copy_index))
	var owner := int(unit.get("owner", 0))
	if not armies.has(owner): return ""
	var army: Dictionary = armies[owner]
	var target_definition := str(unit.get("definition_id", ""))
	var cursor := 0
	for entry: Dictionary in army.get("entries", []):
		if canonical_definition(str(army.get("faction", "")), str(entry.get("unit_id", ""))) != target_definition: continue
		for copy_index in range(int(entry.get("copies", 1))):
			if cursor == appearance_index: return ArmyBuilder.Roster.unit_visual_variant(entry, copy_index)
			cursor += 1
	return ""

static func model_appearance_index(state: Dictionary, model_id: int) -> int:
	if not state.units.has(model_id): return -1
	var unit: Dictionary = state.units[model_id]
	var squad_id := int(unit.get("squad", model_id))
	var definition := str(unit.get("definition_id", ""))
	var models: Array[int] = []
	for candidate_id: int in state.units:
		var candidate: Dictionary = state.units[candidate_id]
		if int(candidate.get("squad", -1)) != squad_id or str(candidate.get("definition_id", "")) != definition: continue
		models.append(candidate_id)
	models.sort()
	return models.find(model_id)
