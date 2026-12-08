extends RefCounted
## Visual gallery and preview helpers extracted from scripts/army_builder_panel.gd; the host owns controls and state.

const LocalVisualVariants = preload("res://scripts/ui/local_visual_variants.gd")
const Assets = preload("res://scripts/local_models.gd")
const ModelDownloadScript = preload("res://scripts/model_download.gd")

static func equipment_variants_for_preview(host, role_unit: Dictionary, source_family: String) -> Array[String]:
	if host.model_imports == null or role_unit.is_empty(): return []
	var mode := str(host.model_imports.visual_matching_mode()) if host.model_imports.has_method("visual_matching_mode") else "cohesive_squad"
	if mode == "unit_only":
		return []
	var allow_other := bool(host.model_imports.allows_cross_family_equipment_swaps()) if host.model_imports.has_method("allows_cross_family_equipment_swaps") else false
	if not allow_other and source_family.strip_edges().is_empty():
		return []
	if host.model_imports.has_method("ordered_equipment_visual_variants_for"):
		return host.model_imports.ordered_equipment_visual_variants_for(role_unit, source_family, allow_other)
	var chosen: String = host.model_imports.equipment_variant_for(role_unit, source_family)
	return [chosen] if not chosen.is_empty() else []

static func equipment_variant_for_preview(host, role_unit: Dictionary, source_family: String) -> String:
	var ordered := equipment_variants_for_preview(host, role_unit, source_family)
	return ordered[0] if not ordered.is_empty() else ""


static func preview_entry(host, item: Dictionary, slot: int = 0) -> void:
	host.preview_generation += 1
	var ticket: Variant = host.preview_generation
	var current: Variant = host._preview_request_current.bind(ticket)
	host.candidate_preview = false
	host.preview_entry = item.duplicate(true)
	host._update_inspector_mode()
	var model_count := maxi(1, int(item.get("models", 0)))
	var total := mini(20000, int(item.get("models", 0)) * int(item.get("copies", 0)))
	slot = clampi(slot, 0, maxi(0, total - 1))
	host.preview_slot = slot
	var selected_copy_index := floori(float(slot) / float(model_count))
	if host.visual_copy_picker != null and selected_copy_index >= 0 and selected_copy_index < host.visual_copy_picker.item_count:
		host.visual_copy_picker.select(selected_copy_index)
	if host.preview_model_input != null:
		host.preview_model_input.set_block_signals(true)
		host.preview_model_input.max_value = model_count
		host.preview_model_input.value = posmod(slot, model_count) + 1
		host.preview_model_input.visible = total > 0
		host.preview_model_input.set_block_signals(false)
	if host.miniature_preview == null: return
	host.preview_busy = true
	host.miniature_preview.show_model(item, null, false)
	host.miniature_preview.title.text = "Roster · " + str(item.get("name", "Select a unit"))
	host.miniature_preview.caption.text = "Loading local miniature…" if not item.is_empty() else "Select a roster unit to preview its appearance."
	host.miniature_preview.surface.visible = false
	host.miniature_preview.camera_controls.visible = false
	var visual: Node3D = null
	var missing_variant := false
	var role_variant_missing := false
	var role_loadout_fallback := false
	var manual_override_blocks_equipment := false
	var model_override := ""
	var preview_role_unit: Dictionary = {}
	if host.model_imports != null:
		var models := maxi(1, int(item.get("models", 1)))
		var copy_index := floori(float(slot) / float(models))
		var model_index := posmod(slot, models)
		var appearance_index: Variant = host._appearance_index_for(item, copy_index)
		model_override = str(host.Roster.model_visual_override(item, copy_index, model_index))
		var unit_choice: Variant = host.Roster.unit_visual_variant(item, copy_index)
		var palette_choice: Variant = host.Roster.palette_variant(host.draft, str(item.get("unit_id", "")), appearance_index)
		var appearance_choice: String = unit_choice if not unit_choice.is_empty() else palette_choice
		var source_family: String = host.model_imports.visual_family_for(appearance_choice, str(item.get("unit_id", "")), appearance_index, appearance_choice.is_empty())
		var unit_id := str(item.get("unit_id", ""))
		preview_role_unit = LocalVisualVariants.build_roster_model_role_unit(item, copy_index, model_index)
		var role_variants: Array[String] = []
		var role_choice := ""
		var mode := str(host.model_imports.visual_matching_mode()) if host.model_imports.has_method("visual_matching_mode") else "cohesive_squad"
		var allow_other := bool(host.model_imports.allows_cross_family_equipment_swaps()) if host.model_imports.has_method("allows_cross_family_equipment_swaps") else false
		if mode != "unit_only":
			if unit_id.ends_with(":intercessor-squad") and model_index == 0:
				var loadout: Variant = host.Roster.intercessor_sergeant_loadout(item, copy_index)
				role_choice = host.ForceOrgMatcher.intercessor_sergeant_visual_role(preview_role_unit)
				if allow_other or not source_family.is_empty():
					var same_sgt := str(host.model_imports.visual_role_variant_for(role_choice, source_family, false))
					if not same_sgt.is_empty(): role_variants.append(same_sgt)
				for eq_id: String in equipment_variants_for_preview(host, preview_role_unit, source_family):
					if eq_id not in role_variants: role_variants.append(eq_id)
				if allow_other:
					var any_sgt := str(host.model_imports.visual_role_variant_for(role_choice, source_family, true))
					if not any_sgt.is_empty() and any_sgt not in role_variants: role_variants.append(any_sgt)
				role_variant_missing = role_choice != host.ForceOrgMatcher.INTERCESSOR_SERGEANT_DEFAULT_ROLE and role_variants.is_empty()
				role_loadout_fallback = role_choice == host.ForceOrgMatcher.INTERCESSOR_SERGEANT_DEFAULT_ROLE and (str(loadout.rifle_choice) != "bolt-rifle" or str(loadout.melee_choice) != "knives-and-fists") and role_variants.is_empty()
			elif unit_id.ends_with(":intercessor-squad") and model_index > 0:
				if bool(preview_role_unit.get("intercessor_grenade_launcher", false)):
					role_variants = equipment_variants_for_preview(host, preview_role_unit, source_family)
					var family_flags: Array[bool] = [false, true] if allow_other else ([false] if not source_family.is_empty() else [])
					for family_flag: bool in family_flags:
						var gl_role := str(host.model_imports.visual_role_variant_for(host.ForceOrgMatcher.INTERCESSOR_GRENADIER_ROLE, source_family, family_flag))
						if not gl_role.is_empty() and gl_role not in role_variants: role_variants.append(gl_role)
					role_variant_missing = role_variants.is_empty()
					role_loadout_fallback = role_variant_missing
			elif not preview_role_unit.is_empty():
				role_variants = equipment_variants_for_preview(host, preview_role_unit, source_family)
				var equipment_customized := _is_equipment_customized(host, item, unit_id, copy_index, model_index)
				role_variant_missing = equipment_customized and role_variants.is_empty()
				role_loadout_fallback = role_variant_missing
		var definition_id_str := unit_id
		var prefer_user_default := bool(host.model_imports.has_user_linked_mapping(definition_id_str)) if host.model_imports.has_method("has_user_linked_mapping") else false
		var suppress_automatic := bool(host.model_imports.prefers_builtin(definition_id_str)) if host.model_imports.has_method("prefers_builtin") else false
		var candidates: Array[String] = []
		if not model_override.is_empty():
			candidates.append(model_override)
			manual_override_blocks_equipment = not role_variants.is_empty() and role_variants[0] != model_override
		elif not suppress_automatic:
			for rv: String in role_variants:
				if rv not in candidates: candidates.append(rv)
		for identity: String in [unit_choice, palette_choice]:
			if not identity.is_empty() and identity not in candidates: candidates.append(identity)
		var explicit_choice: bool = not model_override.is_empty() or not unit_choice.is_empty()
		for identity: String in candidates:
			visual = await host.model_imports.preview_variant_for_async(identity, current)
			if visual != null: break
		if visual == null and not role_variants.is_empty() and not suppress_automatic: role_variant_missing = true
		missing_variant = (explicit_choice or not palette_choice.is_empty()) and visual == null
		var explicit_saved: bool = not model_override.is_empty() or not unit_choice.is_empty() or not palette_choice.is_empty()
		if visual == null and prefer_user_default and not definition_id_str.is_empty():
			visual = await host.model_imports.preview_visual_for_async(definition_id_str, current)
		if visual == null and not suppress_automatic and not explicit_saved and host.model_imports.has_method("automatic_variants_for"):
			for automatic_choice: String in host.model_imports.automatic_variants_for(definition_id_str, appearance_index, source_family):
				visual = await host.model_imports.preview_variant_for_async(automatic_choice, current)
				if visual != null: break
		if visual == null and not prefer_user_default and not suppress_automatic and not definition_id_str.is_empty() and not explicit_saved:
			visual = await host.model_imports.preview_visual_for_async(definition_id_str, current)
		if not current.call():
			if visual != null: visual.free()
			return
		if model_override.is_empty() and not suppress_automatic and not preview_role_unit.is_empty() and host.has_method("_queue_equipment_visual_preparation"):
			var has_same_family_ready := false
			if not source_family.is_empty() and host.model_imports.has_method("equipment_variants_for"):
				has_same_family_ready = not host.model_imports.equipment_variants_for(preview_role_unit, source_family).is_empty()
			elif source_family.is_empty():
				has_same_family_ready = not role_variants.is_empty()
			if not has_same_family_ready:
				host._queue_equipment_visual_preparation(preview_role_unit, source_family)
		host._update_palette_status(item, slot)
	if not current.call():
		if visual != null: visual.free()
		return
	host.preview_busy = false
	host.miniature_preview.show_model(_enrich_preview_item(host, item, preview_role_unit), visual, visual != null)
	if not item.is_empty(): host.miniature_preview.title.text = "Roster · " + str(item.name)
	if total > 0:
		var model_index := slot % int(item.models)
		var role_copy_index := floori(float(slot) / float(maxi(1, int(item.models))))
		host.miniature_preview.caption.text += "\nUnit %d · %s" % [role_copy_index + 1, host._visual_model_role_label(item, model_index, role_copy_index)]
		if str(item.get("unit_id", "")).ends_with(":intercessor-squad") and model_index == 0:
			var loadout: Variant = host.Roster.intercessor_sergeant_loadout(item, floori(float(slot) / float(maxi(1, int(item.models)))))
			host.miniature_preview.caption.text += "\nSergeant · %s + %s" % [str(host.Roster.INTERCESSOR_RIFLE_CHOICES[loadout.rifle_choice]), str(host.Roster.INTERCESSOR_MELEE_CHOICES[loadout.melee_choice])]
			if role_variant_missing: host.miniature_preview.caption.text += "\nMatching weapon sculpt prepares before a local match; fallback shown for now."
			elif role_loadout_fallback: host.miniature_preview.caption.text += "\nNo exact local sculpt for this combination; the default Sergeant sculpt will be used."
		elif str(item.get("unit_id", "")).ends_with(":eliminator-squad"):
			var copy_index := floori(float(slot) / float(maxi(1, int(item.models))))
			var model_equipment: Variant = host.Roster.model_equipment(item, copy_index, model_index)
			var choice_id := str(model_equipment.get("eliminator_sergeant_ranged", "sniper")) if model_index == 0 else str(model_equipment.get("eliminator_trooper_ranged", "sniper"))
			var weapon_label: Variant = str(host.Roster.ELIMINATOR_SERGEANT_WEAPONS.get(choice_id, "Bolt Sniper Rifle"))
			host.miniature_preview.caption.text += "\n%s · %s" % [host._visual_model_role_label(item, model_index, copy_index), weapon_label]
			if role_loadout_fallback: host.miniature_preview.caption.text += "\nNo exact local weapon sculpt is ready; the default miniature remains visible."
		elif str(item.get("unit_id", "")).ends_with(":inceptor-squad"):
			if role_variant_missing: host.miniature_preview.caption.text += "\nNo exact Plasma Exterminator sculpt is ready; the selected appearance remains visible."
		elif str(item.get("unit_id", "")).ends_with(":invader-atvs"):
			var copy_index := floori(float(slot) / float(maxi(1, int(item.models))))
			var multi_melta: Variant = bool(host.Roster.model_equipment(item, copy_index, model_index).get("invader_atv_multi_melta", false))
			if role_variant_missing and multi_melta: host.miniature_preview.caption.text += "\nNo exact Multi-melta sculpt is ready; the selected appearance remains visible."
		elif str(item.get("unit_id", "")).ends_with(":scout-squad"):
			if role_loadout_fallback: host.miniature_preview.caption.text += "\nNo exact local loadout sculpt is linked; the selected equipment remains saved."
		elif str(item.get("unit_id", "")).ends_with(":necron-warriors") or str(item.get("unit_id", "")).ends_with(":immortals"):
			var copy_index := floori(float(slot) / float(maxi(1, int(item.models))))
			var equipment: Variant = host.Roster.model_equipment(item, copy_index, model_index)
			var is_warrior := str(item.get("unit_id", "")).ends_with(":necron-warriors")
			var default_weapon := "gauss-flayer" if is_warrior else "gauss-blaster"
			var choice_id := str(equipment.get("necron_ranged_weapon", default_weapon))
			var weapon_options: Variant = host.Roster.NECRON_WARRIOR_WEAPONS if is_warrior else host.Roster.IMMORTAL_WEAPONS
			host.miniature_preview.caption.text += "\n%s · %s" % [host._visual_model_role_label(item, model_index, copy_index), str(weapon_options.get(choice_id, "Unresolved ranged weapon"))]
			if role_loadout_fallback: host.miniature_preview.caption.text += "\nNo exact local weapon sculpt is ready; the default miniature remains visible."
		elif str(item.get("unit_id", "")).ends_with(":canoptek-macrocytes"):
			var copy_index := floori(float(slot) / float(maxi(1, int(item.models))))
			var equipment: Variant = host.Roster.model_equipment(item, copy_index, model_index)
			var loadout: Variant = str(equipment.get("canoptek_macrocytes_loadout", host.CanoptekMacrocytes.GAUSS_SCALPEL))
			host.miniature_preview.caption.text += "\n%s · %s" % [host._visual_model_role_label(item, model_index, copy_index), host.CanoptekMacrocytes.loadout_label(loadout)]
			if role_loadout_fallback: host.miniature_preview.caption.text += "\nNo exact local equipment sculpt is ready; the default miniature remains visible."
		elif str(item.get("unit_id", "")).ends_with(":canoptek-spyders"):
			var copy_index := floori(float(slot) / float(maxi(1, int(item.models))))
			var equipment: Variant = host.Roster.model_equipment(item, copy_index, model_index)
			var selected_options: Array[String] = []
			for option: String in host.CanoptekSpyders.OPTIONS:
				if bool(equipment.get(host.CanoptekSpyders.equipment_field(option), false)):
					selected_options.append(host.CanoptekSpyders.equipment_label(option))
			host.miniature_preview.caption.text += "\nCanoptek Spyder %d · %s" % [model_index + 1, ", ".join(selected_options) if not selected_options.is_empty() else "Automaton Claws"]
			if role_loadout_fallback: host.miniature_preview.caption.text += "\nNo exact local equipment sculpt is ready; the default miniature remains visible."
		elif str(item.get("unit_id", "")).ends_with(":canoptek-tomb-crawlers"):
			var copy_index := floori(float(slot) / float(maxi(1, int(item.models))))
			var loadout: Variant = str(host.Roster.model_equipment(item, copy_index, model_index).get("canoptek_tomb_crawlers_loadout", host.CanoptekTombCrawlers.GAUSS_REAPER))
			var loadout_name: Variant = "Twin gauss reaper" if loadout == host.CanoptekTombCrawlers.GAUSS_REAPER else "Transdimensional isolator"
			host.miniature_preview.caption.text += "\nCanoptek Tomb Crawler %d · %s" % [model_index + 1, loadout_name]
			if role_loadout_fallback: host.miniature_preview.caption.text += "\nNo exact local equipment sculpt is ready; the default miniature remains visible."
		elif str(item.get("unit_id", "")).ends_with(":" + host.NecronVehicleLoadouts.ANNIHILATION_BARGE) or str(item.get("unit_id", "")).ends_with(":" + host.NecronVehicleLoadouts.MONOLITH):
			var copy_index := floori(float(slot) / float(maxi(1, int(item.models))))
			var definition_id := str(item.unit_id)
			var equipment: Variant = host.Roster.model_equipment(item, copy_index, model_index)
			var field: Variant = "necron_annihilation_barge_loadout" if definition_id.ends_with(":" + host.NecronVehicleLoadouts.ANNIHILATION_BARGE) else "necron_monolith_loadout"
			var loadout: Variant = str(equipment.get(field, host.NecronVehicleLoadouts.default_choice(definition_id)))
			var unit_name: Variant = "Annihilation Barge" if definition_id.ends_with(":" + host.NecronVehicleLoadouts.ANNIHILATION_BARGE) else "Monolith"
			host.miniature_preview.caption.text += "\n%s · %s" % [unit_name, host.NecronVehicleLoadouts.choice_label(definition_id, loadout)]
			if role_loadout_fallback: host.miniature_preview.caption.text += "\nNo exact local weapon sculpt is ready; the default miniature remains visible."
		elif role_loadout_fallback:
			host.miniature_preview.caption.text += "\nEquipment saved · no matching local weapon sculpt is ready (showing base model)."
		if manual_override_blocks_equipment:
			host.miniature_preview.caption.text += "\nManual look override active · clear in Appearance to follow equipment."
		elif not model_override.is_empty():
			host.miniature_preview.caption.text += "\nManual per-model look override active."
	elif not item.is_empty(): host.miniature_preview.caption.text += "\nComposition pending · representative visual"
	if missing_variant: host.miniature_preview.caption.text += "\nAssigned variant unavailable · fallback shown"
	host.miniature_preview.caption.tooltip_text = host.miniature_preview.caption.text


static func _is_equipment_customized(host, item: Dictionary, unit_id: String, copy_index: int, model_index: int) -> bool:
	var equipment: Variant = host.Roster.model_equipment(item, copy_index, model_index)
	if host.SavedEquipment.supports(unit_id):
		return equipment != host.SavedEquipment.defaults(unit_id)
	if unit_id.ends_with(":assault-intercessor-squad") and model_index == 0:
		return str(equipment.get("assault_intercessor_sergeant_pistol", "heavy-bolt-pistol")) != "heavy-bolt-pistol" or str(equipment.get("assault_intercessor_sergeant_melee", "chainsword")) != "chainsword"
	if unit_id.ends_with(":heavy-intercessor-squad") and model_index > 0:
		return bool(equipment.get("heavy_intercessor_bolter", false))
	if unit_id.ends_with(":aggressor-squad"):
		return bool(equipment.get("aggressor_boltstorm", false))
	if unit_id.ends_with(":hellblaster-squad") and model_index == 0:
		return str(equipment.get("hellblaster_sergeant_pistol", "bolt-pistol")) == "plasma-pistol"
	if unit_id.ends_with(":eliminator-squad"):
		var choice_id := str(equipment.get("eliminator_sergeant_ranged", "sniper")) if model_index == 0 else str(equipment.get("eliminator_trooper_ranged", "sniper"))
		return choice_id != "sniper"
	if unit_id.ends_with(":outrider-squad"):
		var melee_choice := str(equipment.get("outrider_sergeant_melee", "chainsword")) if model_index == 0 else "chainsword"
		return bool(equipment.get("outrider_plasma_pistol", false)) or melee_choice != "chainsword"
	if unit_id.ends_with(":ravenwing-darkshroud"):
		return str(equipment.get("ravenwing_darkshroud_cannon", "heavy-bolter")) != "heavy-bolter"
	if unit_id.ends_with(":land-speeder"):
		return str(equipment.get("land_speeder_cannon", "onslaught")) == "pyrecannon"
	if unit_id.ends_with(":land-speeder-vengeance"):
		return str(equipment.get("land_speeder_vengeance_cannon", "heavy-bolter")) == "assault-cannon"
	if unit_id.ends_with(":baal-predator"):
		return str(equipment.get("baal_predator_primary_cannon", "twin-assault-cannon")) != "twin-assault-cannon" or str(equipment.get("baal_predator_sponson_package", "none")) != "none" or bool(equipment.get("baal_predator_storm_bolter", false)) or bool(equipment.get("baal_predator_hunter_killer_missile", false))
	if unit_id.ends_with(":predator-destructor"):
		return bool(equipment.get("predator_destructor_heavy_bolters", false)) or bool(equipment.get("predator_destructor_hunter_killer_missile", false)) or bool(equipment.get("predator_destructor_storm_bolter", false))
	if unit_id.ends_with(":predator-annihilator"):
		return bool(equipment.get("predator_annihilator_heavy_bolters", false)) or bool(equipment.get("predator_annihilator_hunter_killer_missile", false)) or bool(equipment.get("predator_annihilator_storm_bolter", false))
	if unit_id.ends_with(":inceptor-squad"):
		return str(equipment.get("inceptor_weapon", "assault-bolters")) == "plasma-exterminators"
	if unit_id.ends_with(":invader-atvs"):
		return bool(equipment.get("invader_atv_multi_melta", false))
	if unit_id.ends_with(":scout-squad"):
		return str(equipment.get("scout_gun", "boltgun")) != "boltgun" or (model_index == 0 and str(equipment.get("scout_sergeant_blade", "combat-knife")) != "combat-knife")
	if unit_id.ends_with(":necron-warriors") or unit_id.ends_with(":immortals"):
		var default_weapon := "gauss-flayer" if unit_id.ends_with(":necron-warriors") else "gauss-blaster"
		return str(equipment.get("necron_ranged_weapon", default_weapon)) != default_weapon
	if unit_id.ends_with(":canoptek-macrocytes"):
		return str(equipment.get("canoptek_macrocytes_loadout", host.CanoptekMacrocytes.GAUSS_SCALPEL)) != host.CanoptekMacrocytes.GAUSS_SCALPEL
	if unit_id.ends_with(":canoptek-spyders"):
		for field: String in host.CanoptekSpyders.EQUIPMENT_FIELDS:
			if bool(equipment.get(field, false)): return true
		return false
	if unit_id.ends_with(":canoptek-tomb-crawlers"):
		return str(equipment.get("canoptek_tomb_crawlers_loadout", host.CanoptekTombCrawlers.GAUSS_REAPER)) == host.CanoptekTombCrawlers.ISOLATOR
	if unit_id.ends_with(":" + host.NecronVehicleLoadouts.ANNIHILATION_BARGE) or unit_id.ends_with(":" + host.NecronVehicleLoadouts.MONOLITH):
		var field := "necron_annihilation_barge_loadout" if unit_id.ends_with(":" + host.NecronVehicleLoadouts.ANNIHILATION_BARGE) else "necron_monolith_loadout"
		return str(equipment.get(field, host.NecronVehicleLoadouts.default_choice(unit_id))) != host.NecronVehicleLoadouts.default_choice(unit_id)
	return false

static func _base_profile_for_definition(host, definition: String) -> Dictionary:
	return LocalVisualVariants.base_profile_for_definition(definition)

static func _enrich_preview_item(host, item: Dictionary, role_unit: Dictionary = {}) -> Dictionary:
	if item.is_empty(): return item
	var enriched := item.duplicate(true)
	var definition := str(enriched.get("unit_id", enriched.get("id", "")))
	if not definition.is_empty():
		var profile := _base_profile_for_definition(host, definition)
		if not profile.is_empty():
			if not enriched.has("keywords") and profile.has("keywords"):
				enriched["keywords"] = profile.get("keywords", []).duplicate(true)
			if not enriched.has("base_geometry") and profile.has("base_geometry"):
				enriched["base_geometry"] = profile.get("base_geometry", "round")
	for key: String in ["sergeant", "model_role", "ranged_weapons", "melee_weapons", "keywords", "base_geometry", "intercessor_grenade_launcher", "intercessor_rifle_choice", "intercessor_melee_choice"]:
		if role_unit.has(key):
			var value: Variant = role_unit[key]
			enriched[key] = value.duplicate(true) if value is Array or value is Dictionary else value
	return enriched

static func necron_visual_weapon(host, source: String, weapon_id: String) -> Dictionary:
	var profile: Dictionary = host.FactionRegistry.profile("Necrons", source)
	for weapon: Variant in profile.get("ranged", []):
		if weapon is Dictionary and str(weapon.get("id", "")) == weapon_id: return weapon.duplicate(true)
	var alternatives: Variant = profile.get("additional_weapon_profiles", {}).get("ranged", [])
	if alternatives is Array:
		for weapon: Variant in alternatives:
			if weapon is Dictionary and str(weapon.get("id", "")) == weapon_id: return weapon.duplicate(true)
	return {}


static func update_palette_status(host, item: Dictionary, slot: int) -> void:
	if host.palette_button == null: return
	var palette: Dictionary = host.draft.get("visual_palette", {})
	var choices: Array = palette.get(str(item.get("unit_id", "")), [])
	var models := maxi(1, int(item.get("models", 1)))
	var chosen: Variant = host.Roster.unit_visual_variant(item, floori(float(slot) / float(models)))
	host.palette_button.disabled = chosen.is_empty() or (choices.size() >= 16 and chosen not in choices)
	host.palette_button.text = "Remove from palette" if chosen in choices else "Add to palette"
	host.palette_prepare_button.visible = not palette.is_empty()
	host.palette_prepare_button.disabled = palette.is_empty() or host.model_imports == null
	host.palette_notice.visible = not palette.is_empty()
	host.palette_notice.text = "Army palette · %d unit type(s) configured · %d choices for this type. Unit copies can use different choices; models inherit their unit choice unless given a sculpt override." % [palette.size(), choices.size()]


static func render_visual_slots(host) -> void:
	if host.visual_models == null or host.editor_tabs == null or not host.editor.visible or host.editor_tabs.current_tab != 2: return
	host.appearance_generation += 1
	var ticket: Variant = host.appearance_generation
	var wanted_copy: Variant = host.visual_copy_picker.selected
	for child in host.visual_models.get_children():
		host.visual_models.remove_child(child)
		child.queue_free()
	host.visual_gallery_buttons.clear()
	host.visual_gallery_context.clear()
	host.visual_gallery_variants.clear()
	host.visual_gallery_grid = null
	host.visual_gallery_scroll = null
	host.visual_gallery_search = null
	host.visual_gallery_ready_only = null
	host.visual_gallery_collection = null
	host.visual_gallery_converter_button = null
	host.visual_gallery_detail = null
	host.visual_gallery_unit_target = null
	host.visual_gallery_model_target = null
	host.visual_gallery_apply_similar_button = null
	host.visual_copy_picker.clear()
	host.visual_download_button.disabled = true
	if host.selected_entry_index < 0 or host.selected_entry_index >= host.draft.entries.size(): return
	var item: Dictionary = host.draft.entries[host.selected_entry_index]
	for copy in range(int(item.copies)):
		host.visual_copy_picker.add_item("Unit %d appearance" % (copy + 1))
		host.visual_copy_picker.set_item_metadata(copy, copy)
	var copy_index := clampi(wanted_copy, 0, maxi(0, int(item.copies) - 1))
	host.visual_copy_picker.select(copy_index)
	host.visual_copy_picker.visible = int(item.copies) > 1
	var definition := str(item.unit_id)
	var entry_index: Variant = host.selected_entry_index
	var current: Variant = func() -> bool: return host.is_inside_tree() and ticket == host.appearance_generation and host.editor.visible and host.editor_tabs.current_tab == 2 and host.selected_entry_index == entry_index
	var loading := Label.new()
	loading.text = "Loading local appearances…"
	host.visual_models.add_child(loading)
	var variants: Array = []
	if host.model_imports != null: variants = await host.model_imports.variants_for_async(definition, current)
	if not current.call(): return
	loading.queue_free()
	host.visual_download_button.disabled = true
	if host.model_imports != null: host.visual_download_button.disabled = not host.model_imports.has_method("download_variants_for")
	var models := maxi(1, int(item.get("models", 1)))
	var model_index: Variant = posmod(host.preview_slot, models)
	var role_label: Variant = host._visual_model_role_label(item, model_index, copy_index)
	var is_intercessor_sergeant: bool = str(item.get("unit_id", "")).ends_with(":intercessor-squad") and model_index == 0
	host.visual_gallery_context = {"entry_index": host.selected_entry_index, "copy_index": copy_index, "model_index": model_index, "item": item}
	host.visual_gallery_variants = variants.duplicate(true)
	var target_row := HBoxContainer.new()
	host.visual_models.add_child(target_row)
	host.visual_gallery_unit_target = Button.new()
	host.visual_gallery_unit_target.text = "Unit look"
	host.visual_gallery_unit_target.toggle_mode = true
	host.visual_gallery_unit_target.clip_text = true
	host.visual_gallery_unit_target.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	host.visual_gallery_unit_target.custom_minimum_size.y = 32
	host.visual_gallery_unit_target.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	host.visual_gallery_unit_target.tooltip_text = "Choose the shared appearance used by all models in this unit copy."
	target_row.add_child(host.visual_gallery_unit_target)
	host.visual_gallery_unit_target.pressed.connect(host._set_visual_gallery_target.bind(0))
	host.visual_gallery_model_target = Button.new()
	host.visual_gallery_model_target.text = "Model %d" % (model_index + 1)
	host.visual_gallery_model_target.toggle_mode = true
	host.visual_gallery_model_target.clip_text = true
	host.visual_gallery_model_target.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	host.visual_gallery_model_target.custom_minimum_size.y = 32
	host.visual_gallery_model_target.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	host.visual_gallery_model_target.tooltip_text = "Choose an optional sculpt override for only %s. Rules equipment stays unchanged." % role_label
	host.visual_gallery_model_target.visible = models > 1
	if models <= 1:
		host.visual_gallery_target = 0
	target_row.add_child(host.visual_gallery_model_target)
	host.visual_gallery_model_target.pressed.connect(host._set_visual_gallery_target.bind(1))
	host.visual_gallery_apply_similar_button = Button.new()
	host.visual_gallery_apply_similar_button.custom_minimum_size.y = 30
	host.visual_gallery_apply_similar_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	host.visual_gallery_apply_similar_button.visible = false
	host.visual_gallery_apply_similar_button.pressed.connect(host._apply_visual_override_to_similar_models)
	host.visual_models.add_child(host.visual_gallery_apply_similar_button)
	host.visual_gallery_search = LineEdit.new()
	host.visual_gallery_search.placeholder_text = "Search local looks"
	host.visual_gallery_search.clear_button_enabled = true
	host.visual_gallery_search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var gallery_controls := HFlowContainer.new()
	gallery_controls.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gallery_controls.add_theme_constant_override("h_separation", 8)
	gallery_controls.add_theme_constant_override("v_separation", 4)
	host.visual_gallery_search.custom_minimum_size = Vector2(150, 0)
	gallery_controls.add_child(host.visual_gallery_search)
	host.visual_gallery_ready_only = CheckBox.new()
	host.visual_gallery_ready_only.text = "Ready only"
	host.visual_gallery_ready_only.tooltip_text = "Show only local looks whose files are ready on this computer. Automatic and saved choices stay visible."
	host.visual_gallery_ready_only.button_pressed = host.visual_gallery_ready_only_preference
	gallery_controls.add_child(host.visual_gallery_ready_only)
	host.visual_gallery_same_family = CheckBox.new()
	host.visual_gallery_same_family.text = UiText.t("UI_MODEL_SAME_FAMILY_GALLERY", "Same paint family")
	host.visual_gallery_same_family.tooltip_text = UiText.t("UI_MODEL_SAME_FAMILY_GALLERY_TIP", "Show only variants that match this squad's base paint/chapter family so unit colors never clash.")
	host.visual_gallery_same_family.button_pressed = host.visual_gallery_same_family_preference
	gallery_controls.add_child(host.visual_gallery_same_family)
	host.visual_gallery_collection = OptionButton.new()
	host.visual_gallery_collection.fit_to_longest_item = false
	host.visual_gallery_collection.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	host.visual_gallery_collection.custom_minimum_size = Vector2(160, 0)
	host.visual_gallery_collection.tooltip_text = UiText.t("UI_MODEL_COLLECTION_FILTER_TIP", "Filter miniatures by their ForceOrg faction tile, TTS bag collection, or paint family.")
	_populate_gallery_collection_filter(host.visual_gallery_collection, variants, host.visual_gallery_collection_preference)
	gallery_controls.add_child(host.visual_gallery_collection)
	var has_bundle_variant := false
	for raw_v: Variant in variants:
		if raw_v is Dictionary and str((raw_v as Dictionary).get("kind", "")) == "CustomAssetbundle":
			has_bundle_variant = true
			break
	if has_bundle_variant and not ModelDownloadScript.has_bundle_converter() and host.model_imports != null and host.model_imports.has_method("start_bundle_converter_install"):
		host.visual_gallery_converter_button = Button.new()
		host.visual_gallery_converter_button.text = UiText.t("UI_MODEL_INSTALL_CONVERTER_BTN", "Install Converter")
		host.visual_gallery_converter_button.tooltip_text = UiText.t("UI_MODEL_INSTALL_CONVERTER_TIP", "Install optional local UnityPy converter so Unity bundle variants can be prepared.")
		host.visual_gallery_converter_button.pressed.connect(func():
			host.model_imports.start_bundle_converter_install()
			if host.visual_gallery_converter_button != null:
				host.visual_gallery_converter_button.disabled = true
				host.visual_gallery_converter_button.text = "Installing Converter…"
		)
		gallery_controls.add_child(host.visual_gallery_converter_button)
	host.visual_models.add_child(gallery_controls)
	host.visual_gallery_detail = host._appearance_detail_label()
	host.visual_gallery_detail.max_lines_visible = 2
	host.visual_gallery_detail.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	host.visual_models.add_child(host.visual_gallery_detail)
	host.visual_gallery_scroll = ScrollContainer.new()
	host.visual_gallery_scroll.custom_minimum_size.y = 160
	host.visual_gallery_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	host.visual_gallery_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	host.visual_gallery_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	host.visual_models.add_child(host.visual_gallery_scroll)
	host.visual_gallery_grid = GridContainer.new()
	host.visual_gallery_grid.columns = 2
	host.visual_gallery_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	host.visual_gallery_grid.add_theme_constant_override("h_separation", 8)
	host.visual_gallery_grid.add_theme_constant_override("v_separation", 8)
	host.visual_gallery_scroll.add_child(host.visual_gallery_grid)
	host.visual_gallery_search.text_changed.connect(func(_text: String):
		var ctx_entry := int(host.visual_gallery_context.get("entry_index", entry_index))
		var ctx_copy := int(host.visual_gallery_context.get("copy_index", copy_index))
		var ctx_model := int(host.visual_gallery_context.get("model_index", model_index))
		host._build_visual_gallery(ctx_entry, ctx_copy, ctx_model))
	host.visual_gallery_ready_only.toggled.connect(func(pressed: bool):
		var ctx_entry := int(host.visual_gallery_context.get("entry_index", entry_index))
		var ctx_copy := int(host.visual_gallery_context.get("copy_index", copy_index))
		var ctx_model := int(host.visual_gallery_context.get("model_index", model_index))
		host._toggle_visual_gallery_ready_only(pressed, ctx_entry, ctx_copy, ctx_model))
	host.visual_gallery_same_family.toggled.connect(func(pressed: bool):
		host.visual_gallery_same_family_preference = pressed
		var ctx_entry := int(host.visual_gallery_context.get("entry_index", entry_index))
		var ctx_copy := int(host.visual_gallery_context.get("copy_index", copy_index))
		var ctx_model := int(host.visual_gallery_context.get("model_index", model_index))
		host._build_visual_gallery(ctx_entry, ctx_copy, ctx_model))
	host.visual_gallery_collection.item_selected.connect(func(idx: int):
		if host.visual_gallery_collection != null and idx >= 0 and idx < host.visual_gallery_collection.item_count:
			host.visual_gallery_collection_preference = str(host.visual_gallery_collection.get_item_metadata(idx))
		var ctx_entry := int(host.visual_gallery_context.get("entry_index", entry_index))
		var ctx_copy := int(host.visual_gallery_context.get("copy_index", copy_index))
		var ctx_model := int(host.visual_gallery_context.get("model_index", model_index))
		host._build_visual_gallery(ctx_entry, ctx_copy, ctx_model))
	host._build_visual_gallery(host.selected_entry_index, copy_index, model_index)
	if variants.is_empty():
		host.visual_notice.text = "No local variants are listed yet. The built-in miniature remains available; preparing models is optional."
	elif is_intercessor_sergeant:
		host.visual_notice.text = "%d catalog variants. Unit %d shares its base appearance; the Sergeant follows its saved equipment sculpt when available, then this fallback." % [variants.size(), copy_index + 1]
	else:
		host.visual_notice.text = "%d local variants. Unit %d shares a base appearance; %s can use an optional sculpt override." % [variants.size(), copy_index + 1, role_label]

	host.reveal_appearance_when_ready = false


static func refresh_for_inspected_model(host, copy_index: int, model_index: int) -> void:
	if host.visual_models == null or host.editor_tabs == null or not host.editor.visible or host.editor_tabs.current_tab != 2:
		return
	if host.visual_gallery_grid == null or host.visual_gallery_context.is_empty() \
		or int(host.visual_gallery_context.get("entry_index", -1)) != host.selected_entry_index \
		or int(host.visual_gallery_context.get("copy_index", -1)) != copy_index \
		or host.selected_entry_index < 0 or host.selected_entry_index >= host.draft.entries.size():
		render_visual_slots(host)
		return
	var item: Dictionary = host.draft.entries[host.selected_entry_index]
	var models := maxi(1, int(item.get("models", 1)))
	var clamped_model := clampi(model_index, 0, models - 1)
	var role_label: String = host._visual_model_role_label(item, clamped_model, copy_index)
	host.visual_gallery_context["model_index"] = clamped_model
	host.visual_gallery_context["item"] = item
	if host.visual_gallery_model_target != null:
		host.visual_gallery_model_target.visible = models > 1
		if models <= 1:
			host.visual_gallery_target = 0
	if host.visual_notice != null:
		var is_intercessor_sergeant := str(item.get("unit_id", "")).ends_with(":intercessor-squad") and clamped_model == 0
		if host.visual_gallery_variants.is_empty():
			host.visual_notice.text = "No local variants are listed yet. The built-in miniature remains available; preparing models is optional."
		elif is_intercessor_sergeant:
			host.visual_notice.text = "%d catalog variants. Unit %d shares its base appearance; the Sergeant follows its saved equipment sculpt when available, then this fallback." % [host.visual_gallery_variants.size(), copy_index + 1]
		else:
			host.visual_notice.text = "%d local variants. Unit %d shares a base appearance; %s can use an optional sculpt override." % [host.visual_gallery_variants.size(), copy_index + 1, role_label]
	build_visual_gallery(host, host.selected_entry_index, copy_index, clamped_model)


static func _populate_gallery_collection_filter(picker: OptionButton, variants: Array, previous: String = "") -> void:
	picker.clear()
	var counts: Dictionary = {}
	for raw_option: Variant in variants:
		if not raw_option is Dictionary: continue
		var fam := Assets.family_display_label(raw_option as Dictionary).strip_edges()
		if not fam.is_empty():
			counts[fam] = int(counts.get(fam, 0)) + 1
	picker.add_item("%s (%d)" % [UiText.t("UI_MODEL_ALL_COLLECTIONS", "All Collections"), variants.size()])
	picker.set_item_metadata(0, "")
	var names: Array = counts.keys()
	names.sort_custom(func(a: Variant, b: Variant) -> bool: return str(a).to_lower() < str(b).to_lower())
	var restore_idx := 0
	for fam_name: Variant in names:
		var fam_str := str(fam_name)
		picker.add_item("%s (%d)" % [fam_str, int(counts[fam_name])])
		var item_idx := picker.item_count - 1
		picker.set_item_metadata(item_idx, fam_str)
		if fam_str == previous:
			restore_idx = item_idx
	picker.select(restore_idx)


static func build_visual_gallery(host, entry_index: int, copy_index: int, model_index: int) -> void:
	if host.visual_gallery_grid == null or entry_index != host.selected_entry_index or host.visual_gallery_context.is_empty(): return
	for child in host.visual_gallery_grid.get_children():
		host.visual_gallery_grid.remove_child(child)
		child.queue_free()
	host.visual_gallery_buttons.clear()
	var default_button: Variant = host._visual_gallery_card("Automatic", "Local recommendation", "", entry_index, copy_index, model_index)
	host.visual_gallery_grid.add_child(default_button)
	host.visual_gallery_buttons.append(default_button)
	var item: Dictionary = host.visual_gallery_context.get("item", {})
	var saved_identities: Variant = [host.Roster.unit_visual_variant(item, copy_index), host.Roster.model_visual_override(item, copy_index, model_index)]
	var active_source_family := ""
	if host.model_imports != null and not item.is_empty():
		var appearance_index: Variant = host._appearance_index_for(item, copy_index)
		var unit_choice := str(host.Roster.unit_visual_variant(item, copy_index))
		var palette_choice := str(host.Roster.palette_variant(host.draft, str(item.get("unit_id", "")), appearance_index))
		var appearance_choice := unit_choice if not unit_choice.is_empty() else palette_choice
		active_source_family = str(host.model_imports.visual_family_for(appearance_choice, str(item.get("unit_id", "")), appearance_index, appearance_choice.is_empty())).strip_edges().to_lower()
	var selected_collection := ""
	if host.visual_gallery_collection != null and host.visual_gallery_collection.selected > 0 and host.visual_gallery_collection.selected < host.visual_gallery_collection.item_count:
		selected_collection = str(host.visual_gallery_collection.get_item_metadata(host.visual_gallery_collection.selected))
	var same_family_only: bool = selected_collection.is_empty() and host.visual_gallery_same_family != null and host.visual_gallery_same_family.button_pressed and not active_source_family.is_empty()
	var listed_identities: Dictionary = {}
	var ready_options: Array[Dictionary] = []
	var pending_options: Array[Dictionary] = []
	var ready_total := 0
	var listed_total := 0
	var hidden_other_family := 0
	for variant_index in range(host.visual_gallery_variants.size()):
		var raw_option: Variant = host.visual_gallery_variants[variant_index]
		if not raw_option is Dictionary: continue
		var option: Dictionary = raw_option
		var identity := str(option.get("variant_id", ""))
		if identity.is_empty(): continue
		listed_identities[identity] = true
		listed_total += 1
		var is_ready: Variant = host._visual_gallery_option_ready(option)
		if is_ready: ready_total += 1
		if not selected_collection.is_empty() and not saved_identities.has(identity):
			if Assets.family_display_label(option).strip_edges() != selected_collection:
				hidden_other_family += 1
				continue
		if same_family_only and not saved_identities.has(identity):
			var opt_family := Assets.visual_family_hint(option).to_lower()
			if not opt_family.is_empty() and opt_family != active_source_family:
				hidden_other_family += 1
				continue
		if not host._visual_gallery_matches_search(option): continue
		if is_ready: ready_options.append(option)
		else: pending_options.append(option)
	if host.visual_gallery_ready_only != null:
		host.visual_gallery_ready_only.text = "Ready only · %d of %d" % [ready_total, listed_total]
	var ready_only: Variant = host._visual_gallery_ready_only_active()
	var hidden_pending := 0
	var visible_rows: Array[Dictionary] = []
	var assessments_by_id: Dictionary = {}
	var confidence_rank := {"strong": 0, "possible": 1, "unverified": 2, "conflict": 3}
	for ready_pass in [true, false]:
		var source_options: Array[Dictionary] = ready_options if ready_pass else pending_options
		var pass_rows: Array[Dictionary] = []
		for option: Dictionary in source_options:
			var identity := str(option.get("variant_id", ""))
			if not ready_pass and ready_only and not saved_identities.has(identity):
				hidden_pending += 1
				continue
			var assessment: Variant = host._appearance_model_match_assessment(option, item, copy_index, model_index)
			assessments_by_id[identity] = assessment
			var confidence := str(assessment.get("confidence", "unverified"))
			pass_rows.append({
				"option": option,
				"selected_rank": 0 if saved_identities.has(identity) else 1,
				"confidence_rank": int(confidence_rank.get(confidence, 2)),
				"name": str(option.get("name", "")).to_lower(),
			})
		pass_rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			if int(a.selected_rank) != int(b.selected_rank):
				return int(a.selected_rank) < int(b.selected_rank)
			if int(a.confidence_rank) != int(b.confidence_rank):
				return int(a.confidence_rank) < int(b.confidence_rank)
			return str(a.name) < str(b.name)
		)
		for row: Dictionary in pass_rows:
			visible_rows.append(row.option)
	for option: Dictionary in visible_rows:
		var identity := str(option.get("variant_id", ""))
		var display_name := Assets.clean_display_name(str(option.get("name", "Visual variant")))
		if display_name.length() > 34: display_name = display_name.substr(0, 31) + "…"
		if bool(option.get("paint_alternative", false)):
			display_name += " · Texture %d" % int(option.get("paint_index", 0))
		var family_badge := Assets.family_display_label(option)
		var availability_state := str(option.get("availability", "ready" if bool(option.get("ready", false)) else "download_pending"))
		var availability := "✓ Ready locally"
		match availability_state:
			"downloading": availability = "Downloading now · fallback shown"
			"download_pending": availability = "Click to download · fallback shown"
			"conversion_failed": availability = "Click to retry download · fallback shown"
			"missing": availability = "Click to download · fallback shown"
		if not family_badge.is_empty():
			availability = "%s · %s" % [family_badge, availability]
		var state_key := str(option.get("state_key", "base")).strip_edges()
		if not state_key.is_empty() and state_key != "base":
			availability += " · State %s" % state_key
		var availability_reason := str(option.get("availability_reason", ""))
		if not family_badge.is_empty():
			var fam_prefix := UiText.t("UI_MODEL_FAMILY_LABEL", "Paint / army family") + ": " + family_badge
			availability_reason = fam_prefix if availability_reason.is_empty() else (fam_prefix + "\n" + availability_reason)
		var assessment: Variant = assessments_by_id.get(identity, host._appearance_model_match_assessment(option, item, copy_index, model_index))
		var card: Variant = host._visual_gallery_card(display_name, availability, identity, entry_index, copy_index, model_index, availability_reason, str(assessment.get("confidence", "unverified")), str(assessment.get("rationale", "")))
		host.visual_gallery_grid.add_child(card)
		host.visual_gallery_buttons.append(card)
	for saved_identity: Variant in saved_identities:
		var identity := str(saved_identity)
		if identity.is_empty() or listed_identities.has(identity): continue
		listed_identities[identity] = true
		var unavailable: Variant = host._visual_gallery_card("Saved appearance unavailable", "Preserved · fallback shown", identity, entry_index, copy_index, model_index, "This saved choice is preserved; its local asset is unavailable. Choose another look or prepare the asset again.", "unverified", "The saved candidate is missing from the local catalog.")
		host.visual_gallery_grid.add_child(unavailable)
		host.visual_gallery_buttons.append(unavailable)
	host._update_visual_gallery_selection()
	var search_active: Variant = host.visual_gallery_search != null and not host.visual_gallery_search.text.strip_edges().is_empty()
	if visible_rows.is_empty() and (search_active or hidden_pending > 0 or hidden_other_family > 0):
		var empty_result := Label.new()
		if hidden_pending > 0:
			empty_result.text = "%d candidate%s need local preparation and are hidden. Clear \"Ready only\" to browse them." % [hidden_pending, "s" if hidden_pending != 1 else ""]
		elif hidden_other_family > 0:
			empty_result.text = "%d look%s from other paint families are hidden. Clear \"Same paint family\" to view all chapters." % [hidden_other_family, "s" if hidden_other_family != 1 else ""]
		else:
			empty_result.text = "No local looks match this search. Clear the search to browse all candidates."
		empty_result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		host.visual_gallery_grid.add_child(empty_result)
		host.visual_gallery_grid.columns = 1
	else:
		host.visual_gallery_grid.columns = 2


static func visual_gallery_option_ready(host, option: Dictionary) -> bool:
	if bool(option.get("ready", false)): return true
	return str(option.get("availability", "download_pending")) == "ready"


static func visual_gallery_ready_only_active(host) -> bool:
	return host.visual_gallery_ready_only != null and host.visual_gallery_ready_only.button_pressed


static func toggle_visual_gallery_ready_only(host, pressed: bool, entry_index: int, copy_index: int, model_index: int) -> void:
	host.visual_gallery_ready_only_preference = pressed
	host._build_visual_gallery(entry_index, copy_index, model_index)


static func visual_gallery_matches_search(host, option: Dictionary) -> bool:
	if host.visual_gallery_search == null: return true
	var query_text: Variant = host.visual_gallery_search.text.strip_edges().to_lower()
	if query_text.is_empty(): return true
	var searchable := str(option.get("name", "")) + " " + str(option.get("visual_role", "")) + " " + str(option.get("visual_model_role", ""))
	var weapons: Variant = option.get("visual_weapons", [])
	if weapons is Array:
		for weapon: Variant in weapons: searchable += " " + str(weapon)
	return query_text in searchable.to_lower()


static func visual_gallery_card(host, title: String, status: String, identity: String, entry_index: int, copy_index: int, model_index: int, status_reason: String = "", confidence: String = "", confidence_reason: String = "") -> Button:
	var card := Button.new()
	card.toggle_mode = true
	card.text = "%s\n%s" % [title, status]
	if not confidence.is_empty(): card.text += "\nMatch: " + host._appearance_confidence_label(confidence)
	card.custom_minimum_size = Vector2(140, 68)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	var tooltip_parts: Array[String] = [status_reason if not status_reason.is_empty() else status]
	if not confidence_reason.is_empty():
		tooltip_parts.append("Match confidence: %s — %s This rates local metadata, not exact sculpt parity." % [host._appearance_confidence_label(confidence), confidence_reason])
	card.tooltip_text = "\n".join(tooltip_parts)
	card.set_meta("visual_variant_id", identity)
	card.pressed.connect(host._apply_visual_gallery_choice.bind(identity, entry_index, copy_index, model_index))
	if not identity.is_empty() and host.model_imports != null and host.model_imports.has_method("request_thumbnail_for_variant") and visual_gallery_variant_ready(host, identity):
		card.expand_icon = true
		card.add_theme_constant_override("icon_max_width", 44)
		var card_ref: WeakRef = weakref(card)
		var tex: Variant = host.model_imports.request_thumbnail_for_variant(identity, func(rendered: Texture2D):
			var btn_obj: Variant = card_ref.get_ref()
			if btn_obj != null and is_instance_valid(btn_obj):
				(btn_obj as Button).icon = rendered
		)
		if tex is Texture2D:
			card.icon = tex as Texture2D
	return card


static func set_visual_gallery_target(host, target: int) -> void:
	host.visual_gallery_target = clampi(target, 0, 1)
	host._update_visual_gallery_selection()


static func visual_gallery_variant_ready(host, identity: String) -> bool:
	if identity.is_empty(): return true
	for raw_option: Variant in host.visual_gallery_variants:
		if raw_option is Dictionary and str(raw_option.get("variant_id", "")) == identity:
			return host._visual_gallery_option_ready(raw_option)
	if host.model_imports != null and host.model_imports.has_method("visual_variant_is_ready"):
		return host.model_imports.visual_variant_is_ready(identity)
	return false


static func apply_visual_gallery_choice(host, identity: String, entry_index: int, copy_index: int, model_index: int) -> void:
	if host.selected_entry_index != entry_index or entry_index < 0 or entry_index >= host.draft.entries.size(): return
	var item: Dictionary = host.draft.entries[entry_index]
	var models := maxi(1, int(item.get("models", 1)))
	if copy_index < 0 or copy_index >= int(item.get("copies", 0)) or model_index < 0 or model_index >= models: return
	if host.visual_gallery_target == 0:
		host._set_visual_slot(copy_index * models, identity)
	else:
		host._set_model_visual_override(copy_index * models + model_index, identity)
	host._update_visual_gallery_selection()
	if not identity.is_empty() and not host._visual_gallery_variant_ready(identity) and host.model_imports != null and host.model_imports.has_method("download_variants_for"):
		var started := bool(host.model_imports.download_variants_for(str(item.unit_id), identity))
		if started:
			if host.visual_gallery_detail != null:
				host.visual_gallery_detail.text = "Downloading selected miniature… preview refreshes automatically when ready."
			if host.notice != null:
				host.notice.text = "Downloading selected miniature for %s…" % str(item.get("name", "unit"))
				host.notice.visible = true
		else:
			var status_msg: String = str(host.model_imports.download_status.text) if host.model_imports.download_status != null else "Model download busy or catalog unavailable."
			if status_msg.is_empty(): status_msg = "Could not start miniature download."
			if host.visual_gallery_detail != null:
				host.visual_gallery_detail.text = status_msg
			if host.visual_notice != null:
				host.visual_notice.text = status_msg
				host.visual_notice.visible = true
			if host.notice != null:
				host.notice.text = status_msg
				host.notice.visible = true


static func update_visual_gallery_selection(host) -> void:
	if host.visual_gallery_context.is_empty() or host.visual_gallery_detail == null: return
	var item: Dictionary = host.visual_gallery_context.get("item", {})
	var copy_index: Variant = int(host.visual_gallery_context.get("copy_index", 0))
	var model_index: Variant = int(host.visual_gallery_context.get("model_index", 0))
	var mode: Variant = host.Roster.model_visual_selection_mode(item, copy_index, model_index)
	if host.visual_gallery_unit_target != null: host.visual_gallery_unit_target.button_pressed = host.visual_gallery_target == 0
	if host.visual_gallery_model_target != null:
		host.visual_gallery_model_target.button_pressed = host.visual_gallery_target == 1
		host.visual_gallery_model_target.text = "Model %d · %s" % [model_index + 1, "Manual" if mode == "manual" else "Auto"]
		host.visual_gallery_model_target.tooltip_text = "Optional sculpt override for %s (%s). Rules equipment stays unchanged." % [host._visual_model_role_label(item, model_index, copy_index), "Manual" if mode == "manual" else "Auto"]
	var identity: Variant = host.Roster.unit_visual_variant(item, copy_index) if host.visual_gallery_target == 0 else host.Roster.model_visual_override(item, copy_index, model_index)
	for card: Button in host.visual_gallery_buttons:
		card.button_pressed = str(card.get_meta("visual_variant_id", "")) == identity
	if host.visual_gallery_target == 0:
		if not host.visual_gallery_buttons.is_empty(): host.visual_gallery_buttons[0].text = "Automatic\nLocal recommendation"
		host.visual_gallery_detail.text = host._appearance_rationale(host.visual_gallery_variants, identity, false, item, copy_index, model_index)
	else:
		if not host.visual_gallery_buttons.is_empty(): host.visual_gallery_buttons[0].text = "Use unit look\nAllow role match"
		host.visual_gallery_detail.text = host._appearance_rationale(host.visual_gallery_variants, identity, true, item, copy_index, model_index)
	host.visual_gallery_detail.tooltip_text = host._model_visual_mode_summary(item, copy_index, model_index) + "\n" + host.visual_gallery_detail.text + "\nAppearance does not change saved equipment, points, rules or match state."
	host._update_visual_gallery_apply_button()


static func model_visual_mode_summary(host, item: Dictionary, copy_index: int, model_index: int) -> String:
	if host.Roster.model_visual_selection_mode(item, copy_index, model_index) == "manual":
		return "Manual model appearance is saved. If its local asset is unavailable, the game keeps this choice and shows a fallback."
	return "Automatic model appearance is saved. The resolver follows the unit look, equipment/role matches and local fallback order."


static func update_visual_gallery_apply_button(host) -> void:
	if host.visual_gallery_apply_similar_button == null: return
	host.visual_gallery_apply_similar_button.visible = false
	if host.visual_gallery_target != 1 or host.visual_gallery_context.is_empty(): return
	var entry_index: Variant = int(host.visual_gallery_context.get("entry_index", -1))
	if entry_index < 0 or entry_index >= host.draft.entries.size(): return
	var item: Dictionary = host.draft.entries[entry_index]
	var copy_index: Variant = int(host.visual_gallery_context.get("copy_index", -1))
	var model_index: Variant = int(host.visual_gallery_context.get("model_index", -1))
	var similar: Variant = host._similar_visual_model_indices(item, copy_index, model_index)
	if similar.is_empty(): return
	var current_override: Variant = host.Roster.model_visual_override(item, copy_index, model_index)
	var plural := "" if similar.size() == 1 else "s"
	if current_override.is_empty():
		host.visual_gallery_apply_similar_button.text = "Reset %d matching model%s in this copy to unit look" % [similar.size(), plural]
	else:
		host.visual_gallery_apply_similar_button.text = "Apply this look to %d matching model%s in this copy" % [similar.size(), plural]
	host.visual_gallery_apply_similar_button.tooltip_text = "Matches the same model role and saved equipment; equipment stays unchanged."
	host.visual_gallery_apply_similar_button.visible = true


static func similar_visual_model_indices(host, item: Dictionary, copy_index: int, model_index: int) -> Array[int]:
	var result: Array[int] = []
	var models := int(item.get("models", 0))
	if copy_index < 0 or copy_index >= int(item.get("copies", 0)) or model_index < 0 or model_index >= models: return result
	var selected_key: Variant = host._visual_similarity_key(item, copy_index, model_index)
	if selected_key.is_empty(): return result
	for candidate_index in range(models):
		if candidate_index == model_index: continue
		if host._visual_similarity_key(item, copy_index, candidate_index) == selected_key:
			result.append(candidate_index)
	return result


static func visual_similarity_key(host, item: Dictionary, copy_index: int, model_index: int) -> String:
	var definition := str(item.get("unit_id", ""))
	var role: Variant = host.Roster.model_equipment_role(item, copy_index, model_index)
	if role.is_empty(): return ""
	var equipment: Variant = host.Roster.model_equipment(item, copy_index, model_index)
	if equipment.is_empty(): return ""
	var equipment_keys: Array = equipment.keys()
	equipment_keys.sort()
	var parts: Array[String] = [definition, role]
	for key: Variant in equipment_keys:
		parts.append("%s=%s" % [str(key), str(equipment[key])])
	return "|".join(parts)


static func apply_visual_override_to_similar_models(host) -> void:
	if host.visual_gallery_target != 1 or host.visual_gallery_context.is_empty(): return
	var entry_index: Variant = int(host.visual_gallery_context.get("entry_index", -1))
	if entry_index < 0 or entry_index >= host.draft.entries.size(): return
	var item: Dictionary = host.draft.entries[entry_index]
	var copy_index: Variant = int(host.visual_gallery_context.get("copy_index", -1))
	var model_index: Variant = int(host.visual_gallery_context.get("model_index", -1))
	var similar: Variant = host._similar_visual_model_indices(item, copy_index, model_index)
	if similar.is_empty(): return
	var models := int(item.get("models", 0))
	var visual_id: Variant = host.Roster.model_visual_override(item, copy_index, model_index)
	var changed := false
	for similar_model_index: int in similar:
		if host.Roster.model_visual_override(item, copy_index, similar_model_index) == visual_id: continue
		host.Roster.set_model_visual_override(item, copy_index, similar_model_index, visual_id)
		changed = true
	if not changed: return
	host.save_error = ""
	host.dirty = true
	host._preview_entry(item, copy_index * models + model_index)
	host._render_summary()
	host._update_visual_gallery_selection()


static func appearance_model_match_assessment(host, option: Dictionary, item: Dictionary, copy_index: int, model_index: int) -> Dictionary:
	if item.is_empty(): return host._visual_match_assessment("unverified", "No saved unit and model context is available for comparison.")
	var definition := str(item.get("unit_id", ""))
	var role_unit := LocalVisualVariants.build_roster_model_role_unit(item, copy_index, model_index)
	if host.SavedEquipment.supports(definition):
		return host._equipment_match_assessment(option, definition, role_unit, "Saved equipment", "source-listed weapon package")
	var catalog_role := str(option.get("visual_role", ""))
	if catalog_role.is_empty(): catalog_role = str(option.get("visual_model_role", ""))
	if definition.ends_with(":intercessor-squad") and model_index == 0:
		var expected_role: Variant = host.ForceOrgMatcher.intercessor_sergeant_visual_role(role_unit)
		if catalog_role == expected_role:
			return host._visual_match_assessment("strong", "reviewed visual role matches this Sergeant's saved equipment")
		if catalog_role.begins_with("intercessor-sergeant:"):
			return host._visual_match_assessment("conflict", "reviewed Sergeant visual mapping is for a different saved loadout")
		if not option.get("visual_weapons", []).is_empty() or str(option.get("visual_model_role", "")) == "sergeant":
			return host._equipment_match_assessment(option, definition, role_unit, "Intercessor Sergeant", "saved equipment")
		return host._visual_match_assessment("unverified", "this Sergeant's saved rifle and melee combination has no matching role recorded here")
	if definition.ends_with(":hellblaster-squad") and model_index == 0:
		var choice_id: Variant = str(host.Roster.model_equipment(item, copy_index, model_index).get("hellblaster_sergeant_pistol", "bolt-pistol"))
		var weapon_name := "Plasma Pistol" if choice_id == "plasma-pistol" else "Bolt Pistol"
		return host._equipment_match_assessment(option, definition, role_unit, "Hellblaster Sergeant", weapon_name)
	if definition.ends_with(":assault-intercessor-squad") and model_index == 0:
		var equipment: Variant = host.Roster.model_equipment(item, copy_index, model_index)
		var pistol_choice := str(equipment.get("assault_intercessor_sergeant_pistol", "heavy-bolt-pistol"))
		var melee_choice := str(equipment.get("assault_intercessor_sergeant_melee", "chainsword"))
		var pistol_name: String = str({"heavy-bolt-pistol": "Heavy Bolt Pistol", "hand-flamer": "Hand Flamer", "plasma-pistol": "Plasma Pistol"}.get(pistol_choice, "Unresolved pistol"))
		var melee_name: String = str({"chainsword": "Chainsword", "power-fist": "Power Fist", "power-weapon": "Power Weapon", "thunder-hammer": "Thunder Hammer"}.get(melee_choice, "Unresolved melee weapon"))
		return host._equipment_match_assessment(option, definition, role_unit, "Assault Intercessor Sergeant", "%s and %s" % [pistol_name, melee_name])
	if definition.ends_with(":heavy-intercessor-squad") and model_index > 0:
		var equipped := bool(host.Roster.model_equipment(item, copy_index, model_index).get("heavy_intercessor_bolter", false))
		var weapon_name := "Heavy Bolter" if equipped else "Heavy Bolt Rifle"
		return host._equipment_match_assessment(option, definition, role_unit, "Heavy Intercessor", weapon_name)
	if definition.ends_with(":intercessor-squad") and model_index > 0:
		var equipment: Variant = host.Roster.model_equipment(item, copy_index, model_index)
		if not bool(equipment.get("intercessor_grenade_launcher", false)):
			return host._equipment_match_assessment(option, definition, role_unit, "Intercessor", "saved equipment")
		if catalog_role == host.ForceOrgMatcher.INTERCESSOR_GRENADIER_ROLE:
			return host._visual_match_assessment("strong", "reviewed visual role matches this miniature's saved Grenade Launcher")
		if catalog_role.begins_with("intercessor-model:"):
			return host._visual_match_assessment("conflict", "reviewed Intercessor role mapping does not match this miniature's saved Grenade Launcher")
		if not option.get("visual_weapons", []).is_empty():
			return host._equipment_match_assessment(option, definition, role_unit, "Intercessor Grenadier", "Grenade Launcher")
		return host._visual_match_assessment("unverified", "this miniature's saved Grenade Launcher has no matching role recorded here")
	if definition.ends_with(":eliminator-squad"):
		var equipment: Variant = host.Roster.model_equipment(item, copy_index, model_index)
		var choice_id := str(equipment.get("eliminator_sergeant_ranged", "sniper")) if model_index == 0 else str(equipment.get("eliminator_trooper_ranged", "sniper"))
		var weapon_label: Variant = str(host.Roster.ELIMINATOR_SERGEANT_WEAPONS.get(choice_id, "Bolt Sniper Rifle"))
		return host._equipment_match_assessment(option, definition, role_unit, "Eliminator model", weapon_label)
	if definition.ends_with(":outrider-squad"):
		return host._equipment_match_assessment(option, definition, role_unit, "Outrider", "saved weapon package")
	if definition.ends_with(":ravenwing-darkshroud"):
		var cannon_choice: Variant = host.Roster.ravenwing_darkshroud_loadout(item, copy_index)
		var weapon_name := "Assault Cannon" if cannon_choice == "assault-cannon" else "Heavy Bolter"
		return host._equipment_match_assessment(option, definition, role_unit, "Darkshroud", weapon_name)
	if definition.ends_with(":land-speeder"):
		var cannon_choice: Variant = str(host.Roster.model_equipment(item, copy_index, model_index).get("land_speeder_cannon", "onslaught"))
		var weapon_name := "Pyrecannon" if cannon_choice == "pyrecannon" else "Onslaught Gatling Cannon"
		return host._equipment_match_assessment(option, definition, role_unit, "Land Speeder", weapon_name)
	if definition.ends_with(":land-speeder-vengeance"):
		var cannon_choice: Variant = str(host.Roster.model_equipment(item, copy_index, model_index).get("land_speeder_vengeance_cannon", "heavy-bolter"))
		var weapon_name := "Assault Cannon" if cannon_choice == "assault-cannon" else "Heavy Bolter"
		return host._equipment_match_assessment(option, definition, role_unit, "Land Speeder Vengeance", weapon_name)
	if definition.ends_with(":baal-predator"):
		var equipment: Variant = host.Roster.model_equipment(item, copy_index, model_index)
		var primary := str(equipment.get("baal_predator_primary_cannon", "twin-assault-cannon"))
		var sponsons := str(equipment.get("baal_predator_sponson_package", "none"))
		var storm_bolter := bool(equipment.get("baal_predator_storm_bolter", false))
		var missile := bool(equipment.get("baal_predator_hunter_killer_missile", false))
		if role_unit.get("ranged_weapons", []).is_empty(): return host._visual_match_assessment("unverified", "The saved Baal Predator package does not resolve to the local weapon profiles.")
		var loadout := "%s; %s%s%s" % [primary, sponsons, "; Storm Bolter" if storm_bolter else "", "; Hunter-killer Missile" if missile else ""]
		return host._equipment_match_assessment(option, definition, role_unit, "Baal Predator", loadout)
	if definition.ends_with(":predator-destructor"):
		var equipment: Variant = host.Roster.model_equipment(item, copy_index, model_index)
		var heavy_bolters := bool(equipment.get("predator_destructor_heavy_bolters", false))
		var missile := bool(equipment.get("predator_destructor_hunter_killer_missile", false))
		var storm_bolter := bool(equipment.get("predator_destructor_storm_bolter", false))
		var loadout := "%s%s%s" % ["two Heavy Bolters" if heavy_bolters else "two Lascannons", "; Storm Bolter" if storm_bolter else "", "; Hunter-killer Missile" if missile else ""]
		return host._equipment_match_assessment(option, definition, role_unit, "Predator Destructor", loadout)
	if definition.ends_with(":predator-annihilator"):
		var equipment: Variant = host.Roster.model_equipment(item, copy_index, model_index)
		var heavy_bolters := bool(equipment.get("predator_annihilator_heavy_bolters", false))
		var missile := bool(equipment.get("predator_annihilator_hunter_killer_missile", false))
		var storm_bolter := bool(equipment.get("predator_annihilator_storm_bolter", false))
		var loadout := "%s%s%s" % ["two Heavy Bolters" if heavy_bolters else "two Lascannons", "; Storm Bolter" if storm_bolter else "", "; Hunter-killer Missile" if missile else ""]
		return host._equipment_match_assessment(option, definition, role_unit, "Predator Annihilator", loadout)
	if definition.ends_with(":invader-atvs"):
		var multi_melta: Variant = bool(host.Roster.model_equipment(item, copy_index, model_index).get("invader_atv_multi_melta", false))
		var weapon_name := "Multi-melta" if multi_melta else "Onslaught Gatling Cannon"
		return host._equipment_match_assessment(option, definition, role_unit, "Invader ATV", weapon_name)
	if definition.ends_with(":inceptor-squad"):
		var weapon_choice: Variant = str(host.Roster.model_equipment(item, copy_index, model_index).get("inceptor_weapon", "assault-bolters"))
		var weapon_name := "Plasma Exterminators" if weapon_choice == "plasma-exterminators" else "Assault Bolters"
		if role_unit.get("ranged_weapons", []).is_empty(): return host._visual_match_assessment("unverified", "The selected %s profile is not available in the local source." % weapon_name)
		return host._equipment_match_assessment(option, definition, role_unit, "Inceptor", weapon_name)
	if not role_unit.is_empty():
		return host._equipment_match_assessment(option, definition, role_unit, str(item.get("name", "Unit")), "saved equipment")
	return host._visual_match_assessment("unverified", "No supported model/loadout comparison is available for this candidate.")


static func equipment_match_assessment(host, option: Dictionary, definition: String, unit: Dictionary, subject: String, loadout: String) -> Dictionary:
	var assessment: Variant = host.ForceOrgMatcher.equipment_visual_assessment(option, definition, unit)
	var confidence := str(assessment.get("confidence", "unverified"))
	var matched_list: Variant = assessment.get("matched_weapons", [])
	var configured_list: Variant = assessment.get("configured_weapons", [])
	var matched: int = matched_list.size() if matched_list is Array else 0
	var configured: int = configured_list.size() if configured_list is Array else 0
	var rationale := ""
	match confidence:
		"strong": rationale = "catalog equipment hints match this %s's saved %s (%d/%d configured weapon labels)" % [subject, loadout, matched, configured]
		"partial": rationale = "catalog equipment hints match this %s's saved %s in part (%d/%d configured weapon labels)" % [subject, loadout, matched, configured]
		"role_only": rationale = "model-role hint matches this %s; its saved %s is not confirmed by weapon hints" % [subject, loadout]
		"conflict": rationale = "recorded role or equipment hints conflict with this %s's saved %s" % [subject, loadout]
		_: rationale = "this %s's saved %s has no matching catalog hint" % [subject, loadout]
	assessment.rationale = rationale
	return assessment


static func visual_match_assessment(host, confidence: String, rationale: String) -> Dictionary:
	return {"confidence": confidence, "rationale": rationale, "coverage": 0.0, "matched_weapons": [], "configured_weapons": []}


static func set_visual_slot(host, slot: int, variant_id: String) -> void:
	if host.selected_entry_index < 0 or host.selected_entry_index >= host.draft.entries.size(): return
	var item: Dictionary = host.draft.entries[host.selected_entry_index]
	host._ensure_visual_slots(item)
	var models := int(item.get("models", 0))
	if models <= 0 or slot < 0 or slot >= item.visual_variants.size(): return
	host.Roster.set_unit_visual_variant(item, floori(float(slot) / float(models)), variant_id)
	host.save_error = ""
	host._preview_entry(item, slot)
	host.dirty = true
	host._render_summary()


static func set_model_visual_override(host, slot: int, variant_id: String) -> void:
	if host.selected_entry_index < 0 or host.selected_entry_index >= host.draft.entries.size(): return
	var item: Dictionary = host.draft.entries[host.selected_entry_index]
	host._ensure_visual_slots(item)
	if slot < 0 or slot >= item.visual_model_overrides.size(): return
	var models := int(item.get("models", 0))
	if models <= 0: return
	host.Roster.set_model_visual_override(item, floori(float(slot) / float(models)), posmod(slot, models), variant_id)
	host.save_error = ""
	host._preview_entry(item, slot)
	host.dirty = true
	host._render_summary()


static func download_unit_variants(host) -> void:
	if host.selected_entry_index < 0 or host.selected_entry_index >= host.draft.entries.size() or host.model_imports == null: return
	var item: Dictionary = host.draft.entries[host.selected_entry_index]
	var models := maxi(1, int(item.get("models", 1)))
	var copy_index: Variant = floori(float(host.preview_slot) / float(models))
	var model_index: Variant = posmod(host.preview_slot, models)
	var selected: Variant = host.Roster.model_visual_override(item, copy_index, model_index)
	if selected.is_empty(): selected = host.Roster.unit_visual_variant(item, copy_index)
	if selected.is_empty():
		selected = host.Roster.palette_variant(host.draft, str(item.unit_id), host._appearance_index_for(item, copy_index))
	host.model_imports.download_variants_for(str(item.unit_id), selected)
