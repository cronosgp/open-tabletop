extends RefCounted
## Visual gallery and preview helpers extracted from scripts/army_builder_panel.gd; the host owns controls and state.

static func equipment_variant_for_preview(host, role_unit: Dictionary, source_family: String) -> String:
	if host.model_imports == null: return ""
	var chosen: String = host.model_imports.equipment_variant_for(role_unit, source_family)
	if not chosen.is_empty(): return chosen
	if source_family.is_empty() and host.model_imports.has_method("ordered_equipment_visual_variants_for"):
		var ordered: Array[String] = host.model_imports.ordered_equipment_visual_variants_for(role_unit, "", true)
		if not ordered.is_empty(): return ordered[0]
	return ""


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
	if host.model_imports != null:
		var models := maxi(1, int(item.get("models", 1)))
		var copy_index := floori(float(slot) / float(models))
		var model_index := posmod(slot, models)
		var appearance_index: Variant = host._appearance_index_for(item, copy_index)
		var model_override: Variant = host.Roster.model_visual_override(item, copy_index, model_index)
		var unit_choice: Variant = host.Roster.unit_visual_variant(item, copy_index)
		var palette_choice: Variant = host.Roster.palette_variant(host.draft, str(item.get("unit_id", "")), appearance_index)
		var appearance_choice: String = unit_choice if not unit_choice.is_empty() else palette_choice
		var source_family: String = host.model_imports.visual_family_for(appearance_choice, str(item.get("unit_id", "")), appearance_index, appearance_choice.is_empty())
		var role_choice := ""
		var role_variant := ""
		var unit_id := str(item.get("unit_id", ""))
		var equipment_customized := false
		if unit_id.ends_with(":intercessor-squad") and model_index == 0:
			var loadout: Variant = host.Roster.intercessor_sergeant_loadout(item, copy_index)
			var role_unit := {"definition_id": unit_id, "sergeant": true, "intercessor_rifle_choice": str(loadout.rifle_choice), "intercessor_melee_choice": str(loadout.melee_choice)}
			role_choice = host.ForceOrgMatcher.intercessor_sergeant_visual_role(role_unit)
			role_variant = host.model_imports.visual_role_variant_for(role_choice, source_family, appearance_choice.is_empty())
			role_variant_missing = role_choice != host.ForceOrgMatcher.INTERCESSOR_SERGEANT_DEFAULT_ROLE and role_variant.is_empty()
			role_loadout_fallback = role_choice == host.ForceOrgMatcher.INTERCESSOR_SERGEANT_DEFAULT_ROLE and (str(loadout.rifle_choice) != "bolt-rifle" or str(loadout.melee_choice) != "knives-and-fists")
		elif unit_id.ends_with(":intercessor-squad") and model_index > 0:
			var has_gl: Variant = bool(host.Roster.model_equipment(item, copy_index, model_index).get("intercessor_grenade_launcher", false))
			if has_gl:
				equipment_customized = true
				var intercessor_profile: Variant = host.CurrentMarines.profile("intercessor-squad")
				var ranged_weapons: Array = intercessor_profile.get("ranged", []).duplicate(true)
				for extra: Variant in intercessor_profile.get("additional_weapon_profiles", {}).get("ranged", []):
					if extra is Dictionary and "grenade" in str(extra.get("id", "")).to_lower():
						ranged_weapons.append(extra.duplicate(true))
				var role_unit := {"definition_id": unit_id, "sergeant": false, "ranged_weapons": ranged_weapons, "melee_weapons": intercessor_profile.get("melee", []).duplicate(true)}
				role_variant = host._equipment_variant_for_preview(role_unit, source_family)
				if role_variant.is_empty():
					role_variant = host.model_imports.visual_role_variant_for(host.ForceOrgMatcher.INTERCESSOR_GRENADIER_ROLE, source_family, appearance_choice.is_empty())
				role_variant_missing = role_variant.is_empty()
				role_loadout_fallback = role_variant_missing
		elif unit_id.ends_with(":assault-intercessor-squad") and model_index == 0:
			var equipment: Variant = host.Roster.model_equipment(item, copy_index, model_index)
			var pistol_choice := str(equipment.get("assault_intercessor_sergeant_pistol", "heavy-bolt-pistol"))
			var melee_choice := str(equipment.get("assault_intercessor_sergeant_melee", "chainsword"))
			equipment_customized = pistol_choice != "heavy-bolt-pistol" or melee_choice != "chainsword"
			var role_unit: Variant = {"definition_id": unit_id, "sergeant": true, "ranged_weapons": [host.CurrentMarines.assault_intercessor_sergeant_pistol(pistol_choice)], "melee_weapons": [host.CurrentMarines.assault_intercessor_sergeant_melee(melee_choice)]}
			role_variant = host._equipment_variant_for_preview(role_unit, source_family)
			role_variant_missing = equipment_customized and role_variant.is_empty()
			role_loadout_fallback = role_variant_missing
		elif unit_id.ends_with(":heavy-intercessor-squad") and model_index > 0:
			var equipped: Variant = bool(host.Roster.model_equipment(item, copy_index, model_index).get("heavy_intercessor_bolter", false))
			equipment_customized = equipped
			var profile: Variant = host.CurrentMarines.profile("heavy-intercessor-squad")
			var ranged: Array = profile.get("ranged", []).duplicate(true)
			if equipped:
				var alternatives: Array = profile.get("additional_weapon_profiles", {}).get("ranged", [])
				if alternatives.size() == 1 and str(alternatives[0].get("id", "")) == "heavy-bolter":
					ranged = ranged.filter(func(weapon: Dictionary) -> bool: return str(weapon.get("id", "")) != "heavy-bolt-rifle")
					ranged.append(alternatives[0].duplicate(true))
			var role_unit := {"definition_id": unit_id, "sergeant": false, "ranged_weapons": ranged, "melee_weapons": profile.get("melee", []).duplicate(true)}
			role_variant = host._equipment_variant_for_preview(role_unit, source_family)
			role_variant_missing = equipped and role_variant.is_empty()
			role_loadout_fallback = role_variant_missing
		elif unit_id.ends_with(":aggressor-squad"):
			var boltstorm: Variant = bool(host.Roster.model_equipment(item, copy_index, model_index).get("aggressor_boltstorm", false))
			equipment_customized = boltstorm
			var profile: Variant = host.CurrentMarines.profile("aggressor-squad")
			var ranged: Array = profile.get("additional_weapon_profiles", {}).get("ranged", []).duplicate(true) if boltstorm else profile.get("ranged", []).duplicate(true)
			var role_unit := {"definition_id": unit_id, "sergeant": model_index == 0, "ranged_weapons": ranged, "melee_weapons": profile.get("melee", []).duplicate(true)}
			role_variant = host._equipment_variant_for_preview(role_unit, source_family)
			role_variant_missing = boltstorm and role_variant.is_empty()
			role_loadout_fallback = role_variant_missing
		elif unit_id.ends_with(":hellblaster-squad") and model_index == 0:
			var pistol_choice: Variant = str(host.Roster.model_equipment(item, copy_index, model_index).get("hellblaster_sergeant_pistol", "bolt-pistol"))
			var hellblaster_profile: Variant = host.CurrentMarines.profile("hellblaster-squad")
			var ranged_weapons: Array = hellblaster_profile.get("ranged", []).duplicate(true)
			if ranged_weapons.size() == 2: ranged_weapons[1] = host.CurrentMarines.hellblaster_pistol(pistol_choice == "plasma-pistol")
			var role_unit := {"definition_id": unit_id, "sergeant": true, "ranged_weapons": ranged_weapons, "melee_weapons": hellblaster_profile.get("melee", []).duplicate(true)}
			role_variant = host._equipment_variant_for_preview(role_unit, source_family)
			role_variant_missing = pistol_choice == "plasma-pistol" and role_variant.is_empty()
			role_loadout_fallback = role_variant_missing
		elif unit_id.ends_with(":eliminator-squad"):
			var equipment: Variant = host.Roster.model_equipment(item, copy_index, model_index)
			var choice_id := str(equipment.get("eliminator_sergeant_ranged", "sniper")) if model_index == 0 else str(equipment.get("eliminator_trooper_ranged", "sniper"))
			var role_unit: Variant = {"definition_id": unit_id, "sergeant": model_index == 0, "ranged_weapons": [host.CurrentMarines.eliminator_gun(choice_id)], "melee_weapons": []}
			role_variant = host._equipment_variant_for_preview(role_unit, source_family)
			role_variant_missing = choice_id != "sniper" and role_variant.is_empty()
			role_loadout_fallback = choice_id != "sniper" and role_variant.is_empty()
		elif unit_id.ends_with(":outrider-squad"):
			var equipment: Variant = host.Roster.model_equipment(item, copy_index, model_index)
			var plasma_pistol := bool(equipment.get("outrider_plasma_pistol", false))
			var melee_choice := str(equipment.get("outrider_sergeant_melee", "chainsword")) if model_index == 0 else "chainsword"
			var weapons: Variant = host.CurrentMarines.outrider_weapons(plasma_pistol, melee_choice)
			if not weapons.is_empty():
				var role_unit := {"definition_id": unit_id, "sergeant": model_index == 0, "ranged_weapons": weapons.ranged, "melee_weapons": weapons.melee}
				role_variant = host._equipment_variant_for_preview(role_unit, source_family)
			var customized := plasma_pistol or melee_choice != "chainsword"
			role_variant_missing = customized and role_variant.is_empty()
			role_loadout_fallback = role_variant_missing
		elif unit_id.ends_with(":ravenwing-darkshroud"):
			var cannon_choice: Variant = str(host.Roster.model_equipment(item, copy_index, model_index).get("ravenwing_darkshroud_cannon", "heavy-bolter"))
			var darkshroud_profile: Variant = host.CurrentMarines.profile("ravenwing-darkshroud")
			var ranged_weapons: Array = darkshroud_profile.get("ranged", []).duplicate(true)
			if cannon_choice == "assault-cannon":
				ranged_weapons = ranged_weapons.filter(func(weapon: Dictionary) -> bool: return str(weapon.get("id", "")) != "heavy-bolter")
				var additional_ranged: Array = darkshroud_profile.get("additional_weapon_profiles", {}).get("ranged", [])
				if not additional_ranged.is_empty(): ranged_weapons.append(additional_ranged[0].duplicate(true))
			var role_unit := {"definition_id": unit_id, "model_role": "ravenwing-darkshroud", "ranged_weapons": ranged_weapons, "melee_weapons": darkshroud_profile.get("melee", []).duplicate(true)}
			role_variant = host._equipment_variant_for_preview(role_unit, source_family)
			role_variant_missing = cannon_choice != "heavy-bolter" and role_variant.is_empty()
			role_loadout_fallback = role_variant_missing
		elif unit_id.ends_with(":land-speeder"):
			var cannon_choice: Variant = str(host.Roster.model_equipment(item, copy_index, model_index).get("land_speeder_cannon", "onslaught"))
			var land_speeder_profile: Variant = host.CurrentMarines.profile("land-speeder")
			var ranged_weapons: Array = land_speeder_profile.get("ranged", []).duplicate(true)
			if cannon_choice == "pyrecannon":
				ranged_weapons = ranged_weapons.filter(func(weapon: Dictionary) -> bool: return str(weapon.get("id", "")) != "onslaught-gatling-cannon")
				var additional_ranged: Array = land_speeder_profile.get("additional_weapon_profiles", {}).get("ranged", [])
				if additional_ranged.size() == 1: ranged_weapons.append(additional_ranged[0].duplicate(true))
			var role_unit := {"definition_id": unit_id, "model_role": "land-speeder", "ranged_weapons": ranged_weapons, "melee_weapons": land_speeder_profile.get("melee", []).duplicate(true)}
			role_variant = host._equipment_variant_for_preview(role_unit, source_family)
			role_variant_missing = cannon_choice == "pyrecannon" and role_variant.is_empty()
			role_loadout_fallback = role_variant_missing
		elif host.SavedEquipment.supports(unit_id):
			var slug := unit_id.get_slice(":", 3)
			var base_profile: Dictionary = host.CurrentNecrons.profile(slug) if ":necrons:" in unit_id else host.CurrentMarines.profile(slug)
			var role_unit := {
				"definition_id": unit_id,
				"sergeant": model_index == 0,
				"ranged_weapons": base_profile.get("ranged", []).duplicate(true),
				"melee_weapons": base_profile.get("melee", []).duplicate(true)
			}
			var saved_eq: Variant = host.Roster.model_equipment(item, copy_index, model_index)
			host.SavedEquipment.prepare(role_unit, unit_id, saved_eq, int(item.models), model_index)
			role_variant = host._equipment_variant_for_preview(role_unit, source_family)
			equipment_customized = saved_eq != host.SavedEquipment.defaults(unit_id)
			role_variant_missing = role_variant.is_empty()
			role_loadout_fallback = equipment_customized and role_variant_missing
		elif unit_id.ends_with(":land-speeder-vengeance"):
			var cannon_choice: Variant = str(host.Roster.model_equipment(item, copy_index, model_index).get("land_speeder_vengeance_cannon", "heavy-bolter"))
			var vengeance_profile: Variant = host.CurrentMarines.profile("land-speeder-vengeance")
			var ranged_weapons: Array = vengeance_profile.get("ranged", []).duplicate(true)
			if cannon_choice == "assault-cannon":
				ranged_weapons = ranged_weapons.filter(func(weapon: Dictionary) -> bool: return str(weapon.get("id", "")) != "heavy-bolter")
				var additional_ranged: Array = vengeance_profile.get("additional_weapon_profiles", {}).get("ranged", [])
				if additional_ranged.size() == 1: ranged_weapons.append(additional_ranged[0].duplicate(true))
			var role_unit := {"definition_id": unit_id, "model_role": "land-speeder-vengeance", "ranged_weapons": ranged_weapons, "melee_weapons": vengeance_profile.get("melee", []).duplicate(true)}
			role_variant = host._equipment_variant_for_preview(role_unit, source_family)
			role_variant_missing = cannon_choice == "assault-cannon" and role_variant.is_empty()
			role_loadout_fallback = role_variant_missing
		elif unit_id.ends_with(":baal-predator"):
			var baal_equipment: Variant = host.Roster.model_equipment(item, copy_index, model_index)
			var primary := str(baal_equipment.get("baal_predator_primary_cannon", "twin-assault-cannon"))
			var sponsons := str(baal_equipment.get("baal_predator_sponson_package", "none"))
			var storm_bolter := bool(baal_equipment.get("baal_predator_storm_bolter", false))
			var missile := bool(baal_equipment.get("baal_predator_hunter_killer_missile", false))
			var baal_profile: Variant = host.CurrentMarines.profile("baal-predator")
			var baal_ranged: Variant = host.CurrentMarines.baal_predator_weapons(primary, sponsons, storm_bolter, missile)
			if not baal_ranged.is_empty():
				var role_unit := {"definition_id": unit_id, "model_role": "baal-predator", "ranged_weapons": baal_ranged, "melee_weapons": baal_profile.get("melee", []).duplicate(true)}
				role_variant = host._equipment_variant_for_preview(role_unit, source_family)
			var customized := primary != "twin-assault-cannon" or sponsons != "none" or storm_bolter or missile
			role_variant_missing = customized and role_variant.is_empty()
			role_loadout_fallback = role_variant_missing
		elif unit_id.ends_with(":predator-destructor"):
			var equipment: Variant = host.Roster.model_equipment(item, copy_index, model_index)
			var heavy_bolters := bool(equipment.get("predator_destructor_heavy_bolters", false))
			var missile := bool(equipment.get("predator_destructor_hunter_killer_missile", false))
			var storm_bolter := bool(equipment.get("predator_destructor_storm_bolter", false))
			var weapons: Variant = host.CurrentMarines.predator_destructor_weapons(heavy_bolters, missile, storm_bolter)
			if not weapons.is_empty():
				var role_unit := {"definition_id": unit_id, "model_role": "predator-destructor", "ranged_weapons": weapons.ranged, "melee_weapons": weapons.melee}
				role_variant = host._equipment_variant_for_preview(role_unit, source_family)
			var customized := heavy_bolters or missile or storm_bolter
			role_variant_missing = customized and role_variant.is_empty()
			role_loadout_fallback = role_variant_missing
		elif unit_id.ends_with(":predator-annihilator"):
			var equipment: Variant = host.Roster.model_equipment(item, copy_index, model_index)
			var heavy_bolters := bool(equipment.get("predator_annihilator_heavy_bolters", false))
			var missile := bool(equipment.get("predator_annihilator_hunter_killer_missile", false))
			var storm_bolter := bool(equipment.get("predator_annihilator_storm_bolter", false))
			var annihilator_weapons: Variant = host.CurrentMarines.predator_annihilator_weapons(heavy_bolters, missile, storm_bolter)
			if not annihilator_weapons.is_empty():
				var role_unit := {"definition_id": unit_id, "model_role": "predator-annihilator", "ranged_weapons": annihilator_weapons.ranged, "melee_weapons": annihilator_weapons.melee}
				role_variant = host._equipment_variant_for_preview(role_unit, source_family)
			var customized := heavy_bolters or missile or storm_bolter
			role_variant_missing = customized and role_variant.is_empty()
			role_loadout_fallback = role_variant_missing
		elif unit_id.ends_with(":inceptor-squad"):
			var weapon_choice: Variant = str(host.Roster.model_equipment(item, copy_index, model_index).get("inceptor_weapon", "assault-bolters"))
			var inceptor_profile: Variant = host.CurrentMarines.profile("inceptor-squad")
			var ranged_options: Array = inceptor_profile.get("ranged", []) if weapon_choice == "assault-bolters" else inceptor_profile.get("additional_weapon_profiles", {}).get("ranged", [])
			if ranged_options.size() == 1:
				var role_unit := {"definition_id": unit_id, "sergeant": model_index == 0, "ranged_weapons": [ranged_options[0].duplicate(true)], "melee_weapons": inceptor_profile.get("melee", []).duplicate(true)}
				role_variant = host._equipment_variant_for_preview(role_unit, source_family)
			role_variant_missing = weapon_choice == "plasma-exterminators" and (ranged_options.size() != 1 or role_variant.is_empty())
			role_loadout_fallback = role_variant_missing
		elif unit_id.ends_with(":invader-atvs"):
			var multi_melta: Variant = bool(host.Roster.model_equipment(item, copy_index, model_index).get("invader_atv_multi_melta", false))
			var atv_weapons: Variant = host.CurrentMarines.invader_atv_weapons(multi_melta)
			var role_unit := {"definition_id": unit_id, "model_role": "invader-atv", "ranged_weapons": atv_weapons, "melee_weapons": []}
			role_variant = host._equipment_variant_for_preview(role_unit, source_family)
			role_variant_missing = multi_melta and role_variant.is_empty()
			role_loadout_fallback = role_variant_missing
		elif unit_id.ends_with(":scout-squad"):
			var equipment: Variant = host.Roster.model_equipment(item, copy_index, model_index)
			var scout_gun := str(equipment.get("scout_gun", "boltgun"))
			var scout_blade := str(equipment.get("scout_sergeant_blade", "combat-knife")) if model_index == 0 else "combat-knife"
			var scout_ranged: Variant = host.CurrentMarines.scout_ranged(scout_gun)
			var scout_melee: Variant = host.CurrentMarines.scout_melee(scout_blade)
			var role_unit := {"definition_id": unit_id, "model_role": "scout-sergeant" if model_index == 0 else "scout", "sergeant": model_index == 0, "ranged_weapons": scout_ranged, "melee_weapons": scout_melee}
			role_variant = host._equipment_variant_for_preview(role_unit, source_family)
			var customized := scout_gun != "boltgun" or (model_index == 0 and scout_blade != "combat-knife")
			role_variant_missing = customized and role_variant.is_empty()
			role_loadout_fallback = role_variant_missing
		elif unit_id.ends_with(":necron-warriors") or unit_id.ends_with(":immortals"):
			var is_warrior := unit_id.ends_with(":necron-warriors")
			var source := "necron-warriors" if is_warrior else "immortals"
			var equipment: Variant = host.Roster.model_equipment(item, copy_index, model_index)
			var default_weapon := "gauss-flayer" if is_warrior else "gauss-blaster"
			var choice_id := str(equipment.get("necron_ranged_weapon", default_weapon))
			var weapon: Variant = host._necron_visual_weapon(source, choice_id)
			if not weapon.is_empty():
				var role_id := "necron-warrior" if is_warrior else "immortal"
				var role_unit := {"definition_id": unit_id, "model_role": role_id, "ranged_weapons": [weapon], "melee_weapons": []}
				role_variant = host._equipment_variant_for_preview(role_unit, source_family)
			role_variant_missing = choice_id != default_weapon and role_variant.is_empty()
			role_loadout_fallback = role_variant_missing
		elif unit_id.ends_with(":canoptek-macrocytes"):
			var loadout: Variant = str(host.Roster.model_equipment(item, copy_index, model_index).get("canoptek_macrocytes_loadout", host.CanoptekMacrocytes.GAUSS_SCALPEL))
			var weapons: Variant = host.CanoptekMacrocytes.weapons(loadout)
			if not weapons.is_empty():
				var role_unit := {"definition_id": unit_id, "model_role": "canoptek-macrocyte", "ranged_weapons": weapons.ranged, "melee_weapons": weapons.melee}
				role_variant = host._equipment_variant_for_preview(role_unit, source_family)
			role_variant_missing = loadout != host.CanoptekMacrocytes.GAUSS_SCALPEL and role_variant.is_empty()
			role_loadout_fallback = role_variant_missing
		elif unit_id.ends_with(":canoptek-spyders"):
			var equipment: Variant = host.Roster.model_equipment(item, copy_index, model_index)
			var weapons: Variant = host.CanoptekSpyders.weapon_inventory(equipment)
			if not weapons.is_empty():
				var role_unit := {"definition_id": unit_id, "model_role": "canoptek-spyder", "ranged_weapons": weapons.ranged, "melee_weapons": weapons.melee}
				role_variant = host._equipment_variant_for_preview(role_unit, source_family)
			var customized := false
			for field: String in host.CanoptekSpyders.EQUIPMENT_FIELDS:
				customized = customized or bool(equipment.get(field, false))
			role_variant_missing = customized and role_variant.is_empty()
			role_loadout_fallback = role_variant_missing
		elif unit_id.ends_with(":canoptek-tomb-crawlers"):
			var loadout: Variant = str(host.Roster.model_equipment(item, copy_index, model_index).get("canoptek_tomb_crawlers_loadout", host.CanoptekTombCrawlers.GAUSS_REAPER))
			var weapons: Variant = host.CanoptekTombCrawlers.weapons(loadout)
			if not weapons.is_empty():
				var role_unit := {"definition_id": unit_id, "model_role": "canoptek-tomb-crawler", "ranged_weapons": weapons.ranged, "melee_weapons": weapons.melee}
				role_variant = host._equipment_variant_for_preview(role_unit, source_family)
			role_variant_missing = loadout == host.CanoptekTombCrawlers.ISOLATOR and role_variant.is_empty()
			role_loadout_fallback = role_variant_missing
		elif unit_id.ends_with(":" + host.NecronVehicleLoadouts.ANNIHILATION_BARGE) or unit_id.ends_with(":" + host.NecronVehicleLoadouts.MONOLITH):
			var definition_id := unit_id
			var vehicle_loadouts: Variant = host.Roster.model_equipment(item, copy_index, model_index)
			var vehicle_choice: Variant = str(vehicle_loadouts.get("necron_annihilation_barge_loadout", host.NecronVehicleLoadouts.default_choice(definition_id))) if definition_id.ends_with(":" + host.NecronVehicleLoadouts.ANNIHILATION_BARGE) else str(vehicle_loadouts.get("necron_monolith_loadout", host.NecronVehicleLoadouts.default_choice(definition_id)))
			var profile_id: Variant = host.NecronVehicleLoadouts.ANNIHILATION_BARGE if definition_id.ends_with(":" + host.NecronVehicleLoadouts.ANNIHILATION_BARGE) else host.NecronVehicleLoadouts.MONOLITH
			var source_profile: Variant = host.CurrentNecrons.profile(profile_id)
			var ranged: Variant = host.NecronVehicleLoadouts.ranged_weapons(definition_id, vehicle_choice, source_profile)
			if not ranged.is_empty():
				var role_unit := {"definition_id": definition_id, "model_role": profile_id, "ranged_weapons": ranged, "melee_weapons": source_profile.get("melee", []).duplicate(true)}
				role_variant = host._equipment_variant_for_preview(role_unit, source_family)
			role_variant_missing = vehicle_choice != host.NecronVehicleLoadouts.default_choice(definition_id) and role_variant.is_empty()
			role_loadout_fallback = role_variant_missing
		var candidates: Array[String] = []
		if not model_override.is_empty():
			candidates.append(model_override)
			manual_override_blocks_equipment = not role_variant.is_empty() and role_variant != model_override
		elif not role_variant.is_empty(): candidates.append(role_variant)
		for identity: String in [unit_choice, palette_choice]:
			if not identity.is_empty() and identity not in candidates: candidates.append(identity)
		var explicit_choice: bool = not model_override.is_empty() or not unit_choice.is_empty()
		for identity: String in candidates:
			visual = await host.model_imports.preview_variant_for_async(identity, current)
			if visual != null: break
		if visual == null and not role_variant.is_empty(): role_variant_missing = true
		missing_variant = (explicit_choice or not palette_choice.is_empty()) and visual == null
		if visual == null and candidates.is_empty() and host.model_imports.has_method("automatic_variant_for"):
			var automatic_choice: String = host.model_imports.automatic_variant_for(str(item.get("unit_id", "")), appearance_index, source_family)
			if not automatic_choice.is_empty(): visual = await host.model_imports.preview_variant_for_async(automatic_choice, current)
		if visual == null and item.has("unit_id") and model_override.is_empty() and unit_choice.is_empty() and palette_choice.is_empty():
			visual = await host.model_imports.preview_visual_for_async(str(item.unit_id), current)
		if not current.call():
			if visual != null: visual.free()
			return
		host._update_palette_status(item, slot)
	if not current.call():
		if visual != null: visual.free()
		return
	host.preview_busy = false
	host.miniature_preview.show_model(item, visual, visual != null)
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
	elif not item.is_empty(): host.miniature_preview.caption.text += "\nComposition pending · representative visual"
	if missing_variant: host.miniature_preview.caption.text += "\nAssigned variant unavailable · fallback shown"
	host.miniature_preview.caption.tooltip_text = host.miniature_preview.caption.text


static func necron_visual_weapon(host, source: String, weapon_id: String) -> Dictionary:
	var profile: Variant = host.CurrentNecrons.profile(source)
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
	host.palette_prepare_button.disabled = palette.is_empty() or host.model_imports == null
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
	var gallery_controls := HBoxContainer.new()
	gallery_controls.add_child(host.visual_gallery_search)
	host.visual_gallery_ready_only = CheckBox.new()
	host.visual_gallery_ready_only.text = "Ready only"
	host.visual_gallery_ready_only.tooltip_text = "Show only local looks whose files are ready on this computer. Automatic and saved choices stay visible."
	host.visual_gallery_ready_only.button_pressed = host.visual_gallery_ready_only_preference
	gallery_controls.add_child(host.visual_gallery_ready_only)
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
	host.visual_gallery_search.text_changed.connect(func(_text: String): host._build_visual_gallery(entry_index, copy_index, model_index))
	host.visual_gallery_ready_only.toggled.connect(func(pressed: bool): host._toggle_visual_gallery_ready_only(pressed, entry_index, copy_index, model_index))
	host._build_visual_gallery(host.selected_entry_index, copy_index, model_index)
	if variants.is_empty():
		host.visual_notice.text = "No local variants are listed yet. The built-in miniature remains available; preparing models is optional."
	elif is_intercessor_sergeant:
		host.visual_notice.text = "%d catalog variants. Unit %d shares its base appearance; the Sergeant follows its saved equipment sculpt when available, then this fallback." % [variants.size(), copy_index + 1]
	else:
		host.visual_notice.text = "%d local variants. Unit %d shares a base appearance; %s can use an optional sculpt override." % [variants.size(), copy_index + 1, role_label]

	host.reveal_appearance_when_ready = false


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
	var listed_identities: Dictionary = {}
	var ready_options: Array[Dictionary] = []
	var pending_options: Array[Dictionary] = []
	var ready_total := 0
	var listed_total := 0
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
		if not host._visual_gallery_matches_search(option): continue
		if is_ready: ready_options.append(option)
		else: pending_options.append(option)
	if host.visual_gallery_ready_only != null:
		host.visual_gallery_ready_only.text = "Ready only · %d of %d" % [ready_total, listed_total]
	var ready_only: Variant = host._visual_gallery_ready_only_active()
	var hidden_pending := 0
	var visible_options: Array[Dictionary] = []
	for option: Dictionary in ready_options: visible_options.append(option)
	for option: Dictionary in pending_options:
		if ready_only and not saved_identities.has(str(option.get("variant_id", ""))):
			hidden_pending += 1
			continue
		visible_options.append(option)
	for option: Dictionary in visible_options:
		var identity := str(option.get("variant_id", ""))
		var display_name := str(option.get("name", "Visual variant"))
		if display_name.length() > 34: display_name = display_name.substr(0, 31) + "…"
		if bool(option.get("paint_alternative", false)):
			display_name += " · Texture %d" % int(option.get("paint_index", 0))
		var availability_state := str(option.get("availability", "ready" if bool(option.get("ready", false)) else "download_pending"))
		var availability := "✓ Ready locally"
		match availability_state:
			"downloading": availability = "Downloading now · fallback shown"
			"download_pending": availability = "Click to download · fallback shown"
			"conversion_failed": availability = "Click to retry download · fallback shown"
			"missing": availability = "Click to download · fallback shown"
		var availability_reason := str(option.get("availability_reason", ""))
		var assessment: Variant = host._appearance_model_match_assessment(option, item, copy_index, model_index)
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
	if visible_options.is_empty() and (search_active or hidden_pending > 0):
		var empty_result := Label.new()
		if hidden_pending > 0:
			empty_result.text = "%d candidate%s need local preparation and are hidden. Clear \"Ready only\" to browse them." % [hidden_pending, "s" if hidden_pending != 1 else ""]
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
		host.model_imports.download_variants_for(str(item.unit_id), identity)
		if host.visual_gallery_detail != null:
			host.visual_gallery_detail.text = "Downloading selected miniature… preview refreshes automatically when ready."
		if host.notice != null:
			host.notice.text = "Downloading selected miniature for %s…" % str(item.get("name", "unit"))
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
	if host.SavedEquipment.supports(definition):
		var role_unit := {"definition_id": definition}
		host.SavedEquipment.prepare(role_unit, definition, host.Roster.model_equipment(item, copy_index, model_index), int(item.models), model_index)
		return host._equipment_match_assessment(option, definition, role_unit, "Saved equipment", "source-listed weapon package")
	var catalog_role := str(option.get("visual_role", ""))
	if catalog_role.is_empty(): catalog_role = str(option.get("visual_model_role", ""))
	if definition.ends_with(":intercessor-squad") and model_index == 0:
		var loadout: Variant = host.Roster.intercessor_sergeant_loadout(item, copy_index)
		var role_unit := {"definition_id": definition, "sergeant": true, "intercessor_rifle_choice": str(loadout.get("rifle_choice", "bolt-rifle")), "intercessor_melee_choice": str(loadout.get("melee_choice", "knives-and-fists"))}
		var expected_role: Variant = host.ForceOrgMatcher.intercessor_sergeant_visual_role(role_unit)
		if catalog_role == expected_role:
			return host._visual_match_assessment("strong", "reviewed visual role matches this Sergeant's saved equipment")
		if catalog_role.begins_with("intercessor-sergeant:"):
			return host._visual_match_assessment("conflict", "reviewed Sergeant visual mapping is for a different saved loadout")
		return host._visual_match_assessment("unverified", "this Sergeant's saved rifle and melee combination has no matching role recorded here")
	if definition.ends_with(":hellblaster-squad") and model_index == 0:
		var choice_id: Variant = str(host.Roster.model_equipment(item, copy_index, model_index).get("hellblaster_sergeant_pistol", "bolt-pistol"))
		var weapon_name := "Plasma Pistol" if choice_id == "plasma-pistol" else "Bolt Pistol"
		var profile: Variant = host.CurrentMarines.profile("hellblaster-squad")
		var ranged: Array = profile.get("ranged", []).duplicate(true)
		if ranged.size() == 2: ranged[1] = host.CurrentMarines.hellblaster_pistol(choice_id == "plasma-pistol")
		var role_unit := {"definition_id": definition, "sergeant": true, "ranged_weapons": ranged, "melee_weapons": profile.get("melee", []).duplicate(true)}
		return host._equipment_match_assessment(option, definition, role_unit, "Hellblaster Sergeant", weapon_name)
	if definition.ends_with(":assault-intercessor-squad") and model_index == 0:
		var equipment: Variant = host.Roster.model_equipment(item, copy_index, model_index)
		var pistol_choice := str(equipment.get("assault_intercessor_sergeant_pistol", "heavy-bolt-pistol"))
		var melee_choice := str(equipment.get("assault_intercessor_sergeant_melee", "chainsword"))
		var pistol_name: String = str({"heavy-bolt-pistol": "Heavy Bolt Pistol", "hand-flamer": "Hand Flamer", "plasma-pistol": "Plasma Pistol"}.get(pistol_choice, "Unresolved pistol"))
		var melee_name: String = str({"chainsword": "Chainsword", "power-fist": "Power Fist", "power-weapon": "Power Weapon", "thunder-hammer": "Thunder Hammer"}.get(melee_choice, "Unresolved melee weapon"))
		var role_unit: Variant = {"definition_id": definition, "sergeant": true, "ranged_weapons": [host.CurrentMarines.assault_intercessor_sergeant_pistol(pistol_choice)], "melee_weapons": [host.CurrentMarines.assault_intercessor_sergeant_melee(melee_choice)]}
		return host._equipment_match_assessment(option, definition, role_unit, "Assault Intercessor Sergeant", "%s and %s" % [pistol_name, melee_name])
	if definition.ends_with(":heavy-intercessor-squad") and model_index > 0:
		var equipment: Variant = host.Roster.model_equipment(item, copy_index, model_index)
		var equipped := bool(equipment.get("heavy_intercessor_bolter", false))
		var profile: Variant = host.CurrentMarines.profile("heavy-intercessor-squad")
		var ranged: Array = profile.get("ranged", []).duplicate(true)
		if equipped:
			var alternatives: Array = profile.get("additional_weapon_profiles", {}).get("ranged", [])
			if alternatives.size() == 1 and str(alternatives[0].get("id", "")) == "heavy-bolter":
				ranged = ranged.filter(func(weapon: Dictionary) -> bool: return str(weapon.get("id", "")) != "heavy-bolt-rifle")
				ranged.append(alternatives[0].duplicate(true))
		var role_unit := {"definition_id": definition, "sergeant": false, "ranged_weapons": ranged, "melee_weapons": profile.get("melee", []).duplicate(true)}
		var weapon_name := "Heavy Bolter" if equipped else "Heavy Bolt Rifle"
		return host._equipment_match_assessment(option, definition, role_unit, "Heavy Intercessor", weapon_name)
	if definition.ends_with(":intercessor-squad") and model_index > 0:
		var equipment: Variant = host.Roster.model_equipment(item, copy_index, model_index)
		if not bool(equipment.get("intercessor_grenade_launcher", false)):
			return host._visual_match_assessment("unverified", "No supported model-specific equipment comparison is available for this Intercessor.")
		if catalog_role == host.ForceOrgMatcher.INTERCESSOR_GRENADIER_ROLE:
			return host._visual_match_assessment("strong", "reviewed visual role matches this miniature's saved Grenade Launcher")
		if catalog_role.begins_with("intercessor-model:"):
			return host._visual_match_assessment("conflict", "reviewed Intercessor role mapping does not match this miniature's saved Grenade Launcher")
		return host._visual_match_assessment("unverified", "this miniature's saved Grenade Launcher has no matching role recorded here")
	if definition.ends_with(":eliminator-squad"):
		var equipment: Variant = host.Roster.model_equipment(item, copy_index, model_index)
		var choice_id := str(equipment.get("eliminator_sergeant_ranged", "sniper")) if model_index == 0 else str(equipment.get("eliminator_trooper_ranged", "sniper"))
		var weapon_label: Variant = str(host.Roster.ELIMINATOR_SERGEANT_WEAPONS.get(choice_id, "Bolt Sniper Rifle"))
		var role_unit: Variant = {"definition_id": definition, "sergeant": model_index == 0, "ranged_weapons": [host.CurrentMarines.eliminator_gun(choice_id)], "melee_weapons": []}
		return host._equipment_match_assessment(option, definition, role_unit, "Eliminator model", weapon_label)
	if definition.ends_with(":outrider-squad"):
		var equipment: Variant = host.Roster.model_equipment(item, copy_index, model_index)
		var has_plasma := bool(equipment.get("outrider_plasma_pistol", false))
		var melee_choice := str(equipment.get("outrider_sergeant_melee", "chainsword")) if model_index == 0 else "chainsword"
		var weapons: Variant = host.CurrentMarines.outrider_weapons(has_plasma, melee_choice)
		var role_unit := {"definition_id": definition, "sergeant": model_index == 0, "ranged_weapons": weapons.ranged, "melee_weapons": weapons.melee}
		return host._equipment_match_assessment(option, definition, role_unit, "Outrider", "saved weapon package")
	if definition.ends_with(":ravenwing-darkshroud"):
		var cannon_choice: Variant = host.Roster.ravenwing_darkshroud_loadout(item, copy_index)
		var profile: Variant = host.CurrentMarines.profile("ravenwing-darkshroud")
		var ranged: Array = profile.get("ranged", []).duplicate(true)
		if cannon_choice == "assault-cannon":
			ranged = ranged.filter(func(weapon: Dictionary) -> bool: return str(weapon.get("id", "")) != "heavy-bolter")
			var additional: Array = profile.get("additional_weapon_profiles", {}).get("ranged", [])
			if additional.size() == 1: ranged.append(additional[0].duplicate(true))
		var role_unit := {"definition_id": definition, "ranged_weapons": ranged, "melee_weapons": profile.get("melee", []).duplicate(true)}
		var weapon_name := "Assault Cannon" if cannon_choice == "assault-cannon" else "Heavy Bolter"
		return host._equipment_match_assessment(option, definition, role_unit, "Darkshroud", weapon_name)
	if definition.ends_with(":land-speeder"):
		var cannon_choice: Variant = str(host.Roster.model_equipment(item, copy_index, model_index).get("land_speeder_cannon", "onslaught"))
		var profile: Variant = host.CurrentMarines.profile("land-speeder")
		var ranged: Array = profile.get("ranged", []).duplicate(true)
		if cannon_choice == "pyrecannon":
			ranged = ranged.filter(func(weapon: Dictionary) -> bool: return str(weapon.get("id", "")) != "onslaught-gatling-cannon")
			var additional: Array = profile.get("additional_weapon_profiles", {}).get("ranged", [])
			if additional.size() == 1: ranged.append(additional[0].duplicate(true))
		var role_unit := {"definition_id": definition, "model_role": "land-speeder", "ranged_weapons": ranged, "melee_weapons": profile.get("melee", []).duplicate(true)}
		var weapon_name := "Pyrecannon" if cannon_choice == "pyrecannon" else "Onslaught Gatling Cannon"
		return host._equipment_match_assessment(option, definition, role_unit, "Land Speeder", weapon_name)
	if definition.ends_with(":land-speeder-vengeance"):
		var cannon_choice: Variant = str(host.Roster.model_equipment(item, copy_index, model_index).get("land_speeder_vengeance_cannon", "heavy-bolter"))
		var profile: Variant = host.CurrentMarines.profile("land-speeder-vengeance")
		var ranged: Array = profile.get("ranged", []).duplicate(true)
		if cannon_choice == "assault-cannon":
			ranged = ranged.filter(func(weapon: Dictionary) -> bool: return str(weapon.get("id", "")) != "heavy-bolter")
			var additional: Array = profile.get("additional_weapon_profiles", {}).get("ranged", [])
			if additional.size() == 1: ranged.append(additional[0].duplicate(true))
		var role_unit := {"definition_id": definition, "model_role": "land-speeder-vengeance", "ranged_weapons": ranged, "melee_weapons": profile.get("melee", []).duplicate(true)}
		var weapon_name := "Assault Cannon" if cannon_choice == "assault-cannon" else "Heavy Bolter"
		return host._equipment_match_assessment(option, definition, role_unit, "Land Speeder Vengeance", weapon_name)
	if definition.ends_with(":baal-predator"):
		var equipment: Variant = host.Roster.model_equipment(item, copy_index, model_index)
		var primary := str(equipment.get("baal_predator_primary_cannon", "twin-assault-cannon"))
		var sponsons := str(equipment.get("baal_predator_sponson_package", "none"))
		var storm_bolter := bool(equipment.get("baal_predator_storm_bolter", false))
		var missile := bool(equipment.get("baal_predator_hunter_killer_missile", false))
		var profile: Variant = host.CurrentMarines.profile("baal-predator")
		var ranged: Variant = host.CurrentMarines.baal_predator_weapons(primary, sponsons, storm_bolter, missile)
		if ranged.is_empty(): return host._visual_match_assessment("unverified", "The saved Baal Predator package does not resolve to the local weapon profiles.")
		var role_unit := {"definition_id": definition, "model_role": "baal-predator", "ranged_weapons": ranged, "melee_weapons": profile.get("melee", []).duplicate(true)}
		var loadout := "%s; %s%s%s" % [primary, sponsons, "; Storm Bolter" if storm_bolter else "", "; Hunter-killer Missile" if missile else ""]
		return host._equipment_match_assessment(option, definition, role_unit, "Baal Predator", loadout)
	if definition.ends_with(":predator-destructor"):
		var equipment: Variant = host.Roster.model_equipment(item, copy_index, model_index)
		var heavy_bolters := bool(equipment.get("predator_destructor_heavy_bolters", false))
		var missile := bool(equipment.get("predator_destructor_hunter_killer_missile", false))
		var storm_bolter := bool(equipment.get("predator_destructor_storm_bolter", false))
		var profile: Variant = host.CurrentMarines.profile("predator-destructor")
		var weapons: Variant = host.CurrentMarines.predator_destructor_weapons(heavy_bolters, missile, storm_bolter)
		if weapons.is_empty(): return host._visual_match_assessment("unverified", "The saved Predator Destructor package does not resolve to the local weapon profiles.")
		var role_unit := {"definition_id": definition, "model_role": "predator-destructor", "ranged_weapons": weapons.ranged, "melee_weapons": weapons.melee}
		var loadout := "%s%s%s" % ["two Heavy Bolters" if heavy_bolters else "two Lascannons", "; Storm Bolter" if storm_bolter else "", "; Hunter-killer Missile" if missile else ""]
		return host._equipment_match_assessment(option, definition, role_unit, "Predator Destructor", loadout)
	if definition.ends_with(":predator-annihilator"):
		var equipment: Variant = host.Roster.model_equipment(item, copy_index, model_index)
		var heavy_bolters := bool(equipment.get("predator_annihilator_heavy_bolters", false))
		var missile := bool(equipment.get("predator_annihilator_hunter_killer_missile", false))
		var storm_bolter := bool(equipment.get("predator_annihilator_storm_bolter", false))
		var profile: Variant = host.CurrentMarines.profile("predator-annihilator")
		var weapons: Variant = host.CurrentMarines.predator_annihilator_weapons(heavy_bolters, missile, storm_bolter)
		if weapons.is_empty(): return host._visual_match_assessment("unverified", "The saved Predator Annihilator package does not resolve to the local weapon profiles.")
		var role_unit := {"definition_id": definition, "model_role": "predator-annihilator", "ranged_weapons": weapons.ranged, "melee_weapons": weapons.melee}
		var loadout := "%s%s%s" % ["two Heavy Bolters" if heavy_bolters else "two Lascannons", "; Storm Bolter" if storm_bolter else "", "; Hunter-killer Missile" if missile else ""]
		return host._equipment_match_assessment(option, definition, role_unit, "Predator Annihilator", loadout)
	if definition.ends_with(":invader-atvs"):
		var multi_melta: Variant = bool(host.Roster.model_equipment(item, copy_index, model_index).get("invader_atv_multi_melta", false))
		var weapons: Variant = host.CurrentMarines.invader_atv_weapons(multi_melta)
		var role_unit := {"definition_id": definition, "model_role": "invader-atv", "ranged_weapons": weapons, "melee_weapons": []}
		var weapon_name := "Multi-melta" if multi_melta else "Onslaught Gatling Cannon"
		return host._equipment_match_assessment(option, definition, role_unit, "Invader ATV", weapon_name)
	if definition.ends_with(":inceptor-squad"):
		var weapon_choice: Variant = str(host.Roster.model_equipment(item, copy_index, model_index).get("inceptor_weapon", "assault-bolters"))
		var profile: Variant = host.CurrentMarines.profile("inceptor-squad")
		var ranged: Array = profile.get("ranged", []).duplicate(true) if weapon_choice == "assault-bolters" else profile.get("additional_weapon_profiles", {}).get("ranged", []).duplicate(true)
		var weapon_name := "Plasma Exterminators" if weapon_choice == "plasma-exterminators" else "Assault Bolters"
		if ranged.is_empty(): return host._visual_match_assessment("unverified", "The selected %s profile is not available in the local source." % weapon_name)
		var role_unit := {"definition_id": definition, "sergeant": model_index == 0, "ranged_weapons": ranged, "melee_weapons": profile.get("melee", []).duplicate(true)}
		return host._equipment_match_assessment(option, definition, role_unit, "Inceptor", weapon_name)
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
