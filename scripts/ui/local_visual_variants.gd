extends RefCounted
## Read-only local visual-variant resolution extracted from main.gd.
## Callers supply match state, local army drafts and the model-import service;
## this module never mutates scene nodes or match state.

const Combat = preload("res://scripts/edition_11/combat_scenario.gd")
const Roster = preload("res://scripts/army_roster.gd")
const TrainingRoster = preload("res://scripts/edition_11/training_roster.gd")
const FactionRegistry = preload("res://scripts/edition_11/faction_registry.gd")
const SavedEquipment = preload("res://scripts/edition_11/saved_equipment_profiles.gd")
const CurrentMarines = preload("res://scripts/edition_11/current_reference_marine_profiles.gd")
const CurrentNecrons = preload("res://scripts/edition_11/current_reference_necron_profiles.gd")
const CanoptekMacrocytes = preload("res://scripts/edition_11/canoptek_macrocytes.gd")
const CanoptekSpyders = preload("res://scripts/edition_11/canoptek_spyders.gd")
const CanoptekTombCrawlers = preload("res://scripts/edition_11/canoptek_tomb_crawlers.gd")
const NecronVehicleLoadouts = preload("res://scripts/edition_11/necron_vehicle_loadouts.gd")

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
			return Roster.palette_variant(army, definition, appearance_index)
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
	var matching_mode := str(model_imports.visual_matching_mode()) if model_imports.has_method("visual_matching_mode") else "cohesive_squad"
	if matching_mode == "unit_only":
		return options
	var allow_other_families := matching_mode == "allow_mixed"
	var unit: Dictionary = state.units[model_id]
	if appearance_index == -2: appearance_index = unit_appearance_index(state, armies, model_id)
	var shared_variant := unit_visual_variant(state, armies, model_id, appearance_index)
	var palette_variant_id := palette_variant(state, armies, model_id, appearance_index)
	var definition := str(unit.get("definition_id", ""))
	var family_identity := shared_variant if not shared_variant.is_empty() else palette_variant_id
	var family := ""
	if not family_identity.is_empty():
		if model_imports.visual_variant_is_ready(family_identity, definition):
			family = model_imports.visual_family_for(family_identity, definition, maxi(0, appearance_index), false)
	else:
		var base_mapping: Dictionary = model_imports.mappings.get(definition, {}) if model_imports.get("mappings") is Dictionary else {}
		if not base_mapping.is_empty() and model_imports.has_method("_source_group_for_mapping"):
			family = str(model_imports._source_group_for_mapping(base_mapping))
		if family.is_empty() and model_imports.has_method("automatic_variant_for"):
			var auto_id := str(model_imports.automatic_variant_for(definition, maxi(0, appearance_index)))
			if not auto_id.is_empty() and model_imports.visual_variant_is_ready(auto_id, definition):
				var auto_mapping: Dictionary = model_imports.variant_mappings.get(auto_id, {}) if model_imports.get("variant_mappings") is Dictionary else {}
				var auto_entry: Dictionary = auto_mapping.get("entry", {}) if auto_mapping.get("entry") is Dictionary else {}
				var auto_role := str(auto_entry.get("visual_model_role", "")).strip_edges().to_lower()
				if auto_role.is_empty() or auto_role in ["trooper", "squad", "unit", "warrior"]:
					family = model_imports.visual_family_for(auto_id, definition, maxi(0, appearance_index), false)
	if not allow_other_families and family.is_empty():
		return options
	# Respect the configured matching mode: Cohesive Squad stays inside the
	# selected paint family; Allow Mixed opts into cross-family weapon sculpts.
	return model_imports.ordered_equipment_visual_variants_for(unit, family, allow_other_families)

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
		var mapped_model_id := Roster.model_instance_id(mapped_entry, int(visual_ref.copy_index), mapped_model_index)
		return Roster.model_visual_override_by_id(mapped_entry, mapped_model_id)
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
				var stable_model_id := Roster.model_instance_id(entry, copy_index, model_index)
				return Roster.model_visual_override_by_id(entry, stable_model_id)
			cursor += 1
	return ""

static func unit_visual_variant(state: Dictionary, armies: Dictionary, model_id: int, appearance_index: int = -2) -> String:
	if appearance_index == -2: appearance_index = unit_appearance_index(state, armies, model_id)
	if appearance_index < 0 or not state.units.has(model_id): return ""
	var unit: Dictionary = state.units[model_id]
	var visual_ref := visual_copy_ref(state, armies, model_id)
	if not visual_ref.is_empty():
		return Roster.unit_visual_variant(visual_ref.entry, int(visual_ref.copy_index))
	var owner := int(unit.get("owner", 0))
	if not armies.has(owner): return ""
	var army: Dictionary = armies[owner]
	var target_definition := str(unit.get("definition_id", ""))
	var cursor := 0
	for entry: Dictionary in army.get("entries", []):
		if canonical_definition(str(army.get("faction", "")), str(entry.get("unit_id", ""))) != target_definition: continue
		for copy_index in range(int(entry.get("copies", 1))):
			if cursor == appearance_index: return Roster.unit_visual_variant(entry, copy_index)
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

static func base_profile_for_definition(definition: String) -> Dictionary:
	var faction := FactionRegistry.faction_for_definition(definition)
	if faction.is_empty(): return {}
	return FactionRegistry.profile(faction, definition.get_slice(":", 3))

static func _necron_visual_weapon(source: String, weapon_id: String) -> Dictionary:
	var profile: Dictionary = FactionRegistry.profile("Necrons", source)
	for weapon: Variant in profile.get("ranged", []):
		if weapon is Dictionary and str(weapon.get("id", "")) == weapon_id: return weapon.duplicate(true)
	var alternatives: Variant = profile.get("additional_weapon_profiles", {}).get("ranged", [])
	if alternatives is Array:
		for weapon: Variant in alternatives:
			if weapon is Dictionary and str(weapon.get("id", "")) == weapon_id: return weapon.duplicate(true)
	return {}

static func _additional_profile_weapon(profile: Dictionary, category: String, identity: String) -> Dictionary:
	for weapon: Variant in profile.get("additional_weapon_profiles", {}).get(category, []):
		if weapon is Dictionary and str(weapon.get("id", "")) == identity: return weapon.duplicate(true)
	return {}

static func build_roster_model_role_unit(item: Dictionary, copy_index: int, model_index: int, fallback_definition: String = "") -> Dictionary:
	var unit_id := str(item.get("unit_id", fallback_definition))
	if unit_id.is_empty(): return {}
	var base_profile := base_profile_for_definition(unit_id)
	var models := maxi(1, int(item.get("models", 1)))
	var equipment: Dictionary = Roster.model_equipment(item, copy_index, model_index)
	var role_unit := {
		"definition_id": unit_id,
		"sergeant": model_index == 0 and unit_id not in ["40kdc:11e:adeptus-astartes:company-heroes", "40kdc:11e:adeptus-astartes:victrix-honour-guard", "40kdc:11e:adeptus-astartes:crusader-squad", "40kdc:11e:adeptus-astartes:sword-brethren-squad", "40kdc:11e:adeptus-astartes:fortis-kill-team", "40kdc:11e:adeptus-astartes:spectrus-kill-team", "40kdc:11e:adeptus-astartes:indomitor-kill-team", "40kdc:11e:adeptus-astartes:decimus-kill-team", "40kdc:11e:adeptus-astartes:talonstrike-kill-team", "40kdc:11e:adeptus-astartes:wolf-scouts"],
		"ranged_weapons": base_profile.get("ranged", []).duplicate(true),
		"melee_weapons": base_profile.get("melee", []).duplicate(true),
		"keywords": base_profile.get("keywords", []).duplicate(true),
		"base_geometry": str(base_profile.get("base_geometry", "round")),
	}
	var model_loadouts: Variant = base_profile.get("model_loadouts", [])
	if model_loadouts is Array and model_index >= 0 and model_index < model_loadouts.size() and model_loadouts[model_index] is Dictionary:
		var ml: Dictionary = model_loadouts[model_index]
		if not str(ml.get("role", "")).is_empty(): role_unit["model_role"] = str(ml.role)
		if ml.get("ranged") is Array and not ml.ranged.is_empty(): role_unit["ranged_weapons"] = ml.ranged.duplicate(true)
		if ml.get("melee") is Array and not ml.melee.is_empty(): role_unit["melee_weapons"] = ml.melee.duplicate(true)
		if ml.get("keywords") is Array and not ml.keywords.is_empty(): role_unit["keywords"] = ml.keywords.duplicate(true)
	if unit_id.ends_with(":intercessor-squad") and model_index == 0:
		var loadout: Dictionary = Roster.intercessor_sergeant_loadout(item, copy_index)
		var rifle_choice := str(loadout.get("rifle_choice", "bolt-rifle"))
		var melee_choice := str(loadout.get("melee_choice", "knives-and-fists"))
		role_unit["sergeant"] = true
		role_unit["intercessor_rifle_choice"] = rifle_choice
		role_unit["intercessor_melee_choice"] = melee_choice
		var ranged: Array = base_profile.get("ranged", []).duplicate(true)
		var melee: Array = base_profile.get("melee", []).duplicate(true)
		if rifle_choice != "bolt-rifle":
			ranged = ranged.filter(func(w: Dictionary) -> bool: return str(w.get("id", "")) != "bolt-rifle")
			var cat := "melee" if rifle_choice in ["chainsword", "power-weapon"] else "ranged"
			var rep := _additional_profile_weapon(base_profile, cat, rifle_choice)
			if not rep.is_empty():
				if cat == "melee": melee.append(rep)
				else: ranged.append(rep)
		if melee_choice != "knives-and-fists":
			melee = melee.filter(func(w: Dictionary) -> bool: return str(w.get("id", "")) != "knives-and-fists")
			var rep := _additional_profile_weapon(base_profile, "melee", melee_choice)
			if not rep.is_empty(): melee.append(rep)
		role_unit["ranged_weapons"] = ranged
		role_unit["melee_weapons"] = melee
	elif unit_id.ends_with(":intercessor-squad") and model_index > 0:
		var has_gl := bool(equipment.get("intercessor_grenade_launcher", false))
		role_unit["intercessor_grenade_launcher"] = has_gl
		if has_gl:
			var ranged: Array = role_unit.ranged_weapons
			for extra: Variant in base_profile.get("additional_weapon_profiles", {}).get("ranged", []):
				if extra is Dictionary and "grenade" in str(extra.get("id", "")).to_lower():
					ranged.append(extra.duplicate(true))
	elif unit_id.ends_with(":assault-intercessor-squad") and model_index == 0:
		var pistol_choice := str(equipment.get("assault_intercessor_sergeant_pistol", "heavy-bolt-pistol"))
		var melee_choice := str(equipment.get("assault_intercessor_sergeant_melee", "chainsword"))
		role_unit["ranged_weapons"] = [CurrentMarines.assault_intercessor_sergeant_pistol(pistol_choice)]
		role_unit["melee_weapons"] = [CurrentMarines.assault_intercessor_sergeant_melee(melee_choice)]
	elif unit_id.ends_with(":heavy-intercessor-squad") and model_index > 0:
		if bool(equipment.get("heavy_intercessor_bolter", false)):
			var alternatives: Array = base_profile.get("additional_weapon_profiles", {}).get("ranged", [])
			if alternatives.size() == 1 and str(alternatives[0].get("id", "")) == "heavy-bolter":
				var ranged: Array = role_unit.ranged_weapons.filter(func(w: Dictionary) -> bool: return str(w.get("id", "")) != "heavy-bolt-rifle")
				ranged.append(alternatives[0].duplicate(true))
				role_unit["ranged_weapons"] = ranged
	elif unit_id.ends_with(":aggressor-squad"):
		if bool(equipment.get("aggressor_boltstorm", false)):
			role_unit["ranged_weapons"] = base_profile.get("additional_weapon_profiles", {}).get("ranged", []).duplicate(true)
	elif unit_id.ends_with(":hellblaster-squad") and model_index == 0:
		var pistol_choice := str(equipment.get("hellblaster_sergeant_pistol", "bolt-pistol"))
		var ranged: Array = role_unit.ranged_weapons
		if ranged.size() == 2: ranged[1] = CurrentMarines.hellblaster_pistol(pistol_choice == "plasma-pistol")
	elif unit_id.ends_with(":eliminator-squad"):
		var choice_id := str(equipment.get("eliminator_sergeant_ranged", "sniper")) if model_index == 0 else str(equipment.get("eliminator_trooper_ranged", "sniper"))
		role_unit["ranged_weapons"] = [CurrentMarines.eliminator_gun(choice_id)]
		role_unit["melee_weapons"] = []
	elif unit_id.ends_with(":outrider-squad"):
		var plasma_pistol := bool(equipment.get("outrider_plasma_pistol", false))
		var melee_choice := str(equipment.get("outrider_sergeant_melee", "chainsword")) if model_index == 0 else "chainsword"
		var weapons := CurrentMarines.outrider_weapons(plasma_pistol, melee_choice)
		if not weapons.is_empty():
			role_unit["ranged_weapons"] = weapons.ranged
			role_unit["melee_weapons"] = weapons.melee
	elif unit_id.ends_with(":ravenwing-darkshroud"):
		role_unit["model_role"] = "ravenwing-darkshroud"
		if str(equipment.get("ravenwing_darkshroud_cannon", "heavy-bolter")) == "assault-cannon":
			var ranged: Array = role_unit.ranged_weapons.filter(func(w: Dictionary) -> bool: return str(w.get("id", "")) != "heavy-bolter")
			var add_r: Array = base_profile.get("additional_weapon_profiles", {}).get("ranged", [])
			if not add_r.is_empty(): ranged.append(add_r[0].duplicate(true))
			role_unit["ranged_weapons"] = ranged
	elif unit_id.ends_with(":land-speeder"):
		role_unit["model_role"] = "land-speeder"
		if str(equipment.get("land_speeder_cannon", "onslaught")) == "pyrecannon":
			var ranged: Array = role_unit.ranged_weapons.filter(func(w: Dictionary) -> bool: return str(w.get("id", "")) != "onslaught-gatling-cannon")
			var add_r: Array = base_profile.get("additional_weapon_profiles", {}).get("ranged", [])
			if add_r.size() == 1: ranged.append(add_r[0].duplicate(true))
			role_unit["ranged_weapons"] = ranged
	elif SavedEquipment.supports(unit_id):
		SavedEquipment.prepare(role_unit, unit_id, equipment, models, model_index)
	elif unit_id.ends_with(":land-speeder-vengeance"):
		role_unit["model_role"] = "land-speeder-vengeance"
		if str(equipment.get("land_speeder_vengeance_cannon", "heavy-bolter")) == "assault-cannon":
			var ranged: Array = role_unit.ranged_weapons.filter(func(w: Dictionary) -> bool: return str(w.get("id", "")) != "heavy-bolter")
			var add_r: Array = base_profile.get("additional_weapon_profiles", {}).get("ranged", [])
			if add_r.size() == 1: ranged.append(add_r[0].duplicate(true))
			role_unit["ranged_weapons"] = ranged
	elif unit_id.ends_with(":baal-predator"):
		role_unit["model_role"] = "baal-predator"
		var primary := str(equipment.get("baal_predator_primary_cannon", "twin-assault-cannon"))
		var sponsons := str(equipment.get("baal_predator_sponson_package", "none"))
		var storm_bolter := bool(equipment.get("baal_predator_storm_bolter", false))
		var missile := bool(equipment.get("baal_predator_hunter_killer_missile", false))
		var baal_ranged := CurrentMarines.baal_predator_weapons(primary, sponsons, storm_bolter, missile)
		if not baal_ranged.is_empty(): role_unit["ranged_weapons"] = baal_ranged
	elif unit_id.ends_with(":predator-destructor"):
		role_unit["model_role"] = "predator-destructor"
		var weapons := CurrentMarines.predator_destructor_weapons(bool(equipment.get("predator_destructor_heavy_bolters", false)), bool(equipment.get("predator_destructor_hunter_killer_missile", false)), bool(equipment.get("predator_destructor_storm_bolter", false)))
		if not weapons.is_empty():
			role_unit["ranged_weapons"] = weapons.ranged
			role_unit["melee_weapons"] = weapons.melee
	elif unit_id.ends_with(":predator-annihilator"):
		role_unit["model_role"] = "predator-annihilator"
		var weapons := CurrentMarines.predator_annihilator_weapons(bool(equipment.get("predator_annihilator_heavy_bolters", false)), bool(equipment.get("predator_annihilator_hunter_killer_missile", false)), bool(equipment.get("predator_annihilator_storm_bolter", false)))
		if not weapons.is_empty():
			role_unit["ranged_weapons"] = weapons.ranged
			role_unit["melee_weapons"] = weapons.melee
	elif unit_id.ends_with(":inceptor-squad"):
		var weapon_choice := str(equipment.get("inceptor_weapon", "assault-bolters"))
		var ranged_options: Array = base_profile.get("ranged", []) if weapon_choice == "assault-bolters" else base_profile.get("additional_weapon_profiles", {}).get("ranged", [])
		if ranged_options.size() == 1: role_unit["ranged_weapons"] = [ranged_options[0].duplicate(true)]
	elif unit_id.ends_with(":invader-atvs"):
		role_unit["model_role"] = "invader-atv"
		role_unit["ranged_weapons"] = CurrentMarines.invader_atv_weapons(bool(equipment.get("invader_atv_multi_melta", false)))
		role_unit["melee_weapons"] = []
	elif unit_id.ends_with(":scout-squad"):
		role_unit["model_role"] = "scout-sergeant" if model_index == 0 else "scout"
		role_unit["ranged_weapons"] = CurrentMarines.scout_ranged(str(equipment.get("scout_gun", "boltgun")))
		role_unit["melee_weapons"] = CurrentMarines.scout_melee(str(equipment.get("scout_sergeant_blade", "combat-knife")) if model_index == 0 else "combat-knife")
	elif unit_id.ends_with(":necron-warriors") or unit_id.ends_with(":immortals"):
		var is_warrior := unit_id.ends_with(":necron-warriors")
		var source := "necron-warriors" if is_warrior else "immortals"
		var default_weapon := "gauss-flayer" if is_warrior else "gauss-blaster"
		var choice_id := str(equipment.get("necron_ranged_weapon", default_weapon))
		var weapon := _necron_visual_weapon(source, choice_id)
		if not weapon.is_empty():
			role_unit["model_role"] = "necron-warrior" if is_warrior else "immortal"
			role_unit["ranged_weapons"] = [weapon]
			role_unit["melee_weapons"] = []
	elif unit_id.ends_with(":canoptek-macrocytes"):
		var loadout := str(equipment.get("canoptek_macrocytes_loadout", CanoptekMacrocytes.GAUSS_SCALPEL))
		var weapons := CanoptekMacrocytes.weapons(loadout)
		if not weapons.is_empty():
			role_unit["model_role"] = "canoptek-macrocyte"
			role_unit["ranged_weapons"] = weapons.ranged
			role_unit["melee_weapons"] = weapons.melee
	elif unit_id.ends_with(":canoptek-spyders"):
		var weapons := CanoptekSpyders.weapon_inventory(equipment)
		if not weapons.is_empty():
			role_unit["model_role"] = "canoptek-spyder"
			role_unit["ranged_weapons"] = weapons.ranged
			role_unit["melee_weapons"] = weapons.melee
	elif unit_id.ends_with(":canoptek-tomb-crawlers"):
		var loadout := str(equipment.get("canoptek_tomb_crawlers_loadout", CanoptekTombCrawlers.GAUSS_REAPER))
		var weapons := CanoptekTombCrawlers.weapons(loadout)
		if not weapons.is_empty():
			role_unit["model_role"] = "canoptek-tomb-crawler"
			role_unit["ranged_weapons"] = weapons.ranged
			role_unit["melee_weapons"] = weapons.melee
	elif unit_id.ends_with(":" + NecronVehicleLoadouts.ANNIHILATION_BARGE) or unit_id.ends_with(":" + NecronVehicleLoadouts.MONOLITH):
		var is_barge := unit_id.ends_with(":" + NecronVehicleLoadouts.ANNIHILATION_BARGE)
		var profile_id := NecronVehicleLoadouts.ANNIHILATION_BARGE if is_barge else NecronVehicleLoadouts.MONOLITH
		var field := "necron_annihilation_barge_loadout" if is_barge else "necron_monolith_loadout"
		var vehicle_choice := str(equipment.get(field, NecronVehicleLoadouts.default_choice(unit_id)))
		var ranged := NecronVehicleLoadouts.ranged_weapons(unit_id, vehicle_choice, base_profile)
		if not ranged.is_empty():
			role_unit["model_role"] = profile_id
			role_unit["ranged_weapons"] = ranged
	return role_unit
