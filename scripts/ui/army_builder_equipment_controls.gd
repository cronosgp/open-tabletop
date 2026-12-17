extends RefCounted
## Equipment and profile controls extracted from scripts/army_builder_panel.gd; the host owns controls and state.

static func set_necron_model_weapon_from_controls(host, _selected_option: int, model_index: int, picker: OptionButton, is_warrior: bool) -> void:
	if host.updating or host.selected_entry_index < 0 or host.selected_entry_index >= host.draft.entries.size() or host.sergeant_loadout_copy_picker.selected < 0 or picker.selected < 0: return
	var item: Dictionary = host.draft.entries[host.selected_entry_index]
	var unit_id := str(item.get("unit_id", ""))
	if is_warrior != unit_id.ends_with(":necron-warriors") or (not is_warrior and not unit_id.ends_with(":immortals")): return
	var copy_index: Variant = int(host.sergeant_loadout_copy_picker.get_selected_metadata())
	var choice_id := str(picker.get_selected_metadata())
	var default_weapon := "gauss-flayer" if is_warrior else "gauss-blaster"
	var previous: Variant = str(host.Roster.model_equipment(item, copy_index, model_index).get("necron_ranged_weapon", default_weapon))
	if previous == choice_id: return
	host.Roster.set_model_equipment(item, copy_index, model_index, "necron_ranged_weapon", choice_id)
	host.dirty = true
	host.save_error = ""
	var slot: int = copy_index * maxi(1, int(item.get("models", 1))) + model_index
	host._preview_entry(item, slot)
	host._render_visual_slots()
	host._render_summary()
	if host.notice != null:
		var weapon_name: Variant = str(host.Roster.NECRON_WARRIOR_WEAPONS.get(choice_id, "Gauss flayer")) if is_warrior else str(host.Roster.IMMORTAL_WEAPONS.get(choice_id, "Gauss blaster"))
		host.notice.text = "%s %d · %s saved for this miniature and fixed for saved-list matches. Edit the saved list before starting another match." % ["Necron Warrior" if is_warrior else "Immortal", model_index + 1, weapon_name]


static func set_canoptek_macrocyte_loadout(host, _selected_option: int, model_index: int, picker: OptionButton) -> void:
	if host.updating or host.selected_entry_index < 0 or host.selected_entry_index >= host.draft.entries.size() or host.sergeant_loadout_copy_picker.selected < 0 or picker.selected < 0: return
	var item: Dictionary = host.draft.entries[host.selected_entry_index]
	if not str(item.get("unit_id", "")).ends_with(":canoptek-macrocytes"): return
	var copy_index: Variant = int(host.sergeant_loadout_copy_picker.get_selected_metadata())
	var choice_id := str(picker.get_selected_metadata())
	var previous: Variant = str(host.Roster.model_equipment(item, copy_index, model_index).get("canoptek_macrocytes_loadout", host.CanoptekMacrocytes.GAUSS_SCALPEL))
	if previous == choice_id: return
	host.Roster.set_model_equipment(item, copy_index, model_index, "canoptek_macrocytes_loadout", choice_id)
	host.dirty = true
	host.save_error = ""
	var slot: int = copy_index * maxi(1, int(item.get("models", 1))) + model_index
	host._preview_entry(item, slot)
	host._render_visual_slots()
	host._render_summary()
	if host.notice != null:
		host.notice.text = "Canoptek Macrocyte %d · %s saved for this miniature and fixed for saved-list matches. Specialist equipment limits are checked when the list is admitted." % [model_index + 1, host.CanoptekMacrocytes.loadout_label(choice_id)]


static func set_canoptek_spyder_equipment(host, toggled: bool, model_index: int, field: String, checkbox: CheckBox) -> void:
	if host.updating or host.selected_entry_index < 0 or host.selected_entry_index >= host.draft.entries.size() or host.sergeant_loadout_copy_picker.selected < 0: return
	var item: Dictionary = host.draft.entries[host.selected_entry_index]
	if not str(item.get("unit_id", "")).ends_with(":canoptek-spyders"): return
	var copy_index: Variant = int(host.sergeant_loadout_copy_picker.get_selected_metadata())
	var previous: Variant = bool(host.Roster.model_equipment(item, copy_index, model_index).get(field, false))
	if previous == toggled: return
	host.Roster.set_model_equipment(item, copy_index, model_index, field, toggled)
	host.dirty = true
	host.save_error = ""
	var slot: int = copy_index * maxi(1, int(item.get("models", 1))) + model_index
	host._preview_entry(item, slot)
	host._render_visual_slots()
	host._render_summary()
	if host.notice != null:
		var option_name := field.trim_prefix("canoptek_spyders_").replace("_", " ").capitalize()
		host.notice.text = "Canoptek Spyder %d · %s %s. Saved-list matches use this equipment without asking again." % [model_index + 1, "Equipped" if checkbox.button_pressed else "Removed", option_name]


static func set_canoptek_tomb_crawler_loadout(host, _selected_option: int, model_index: int, picker: OptionButton) -> void:
	if host.updating or host.selected_entry_index < 0 or host.selected_entry_index >= host.draft.entries.size() or host.sergeant_loadout_copy_picker.selected < 0 or picker.selected < 0: return
	var item: Dictionary = host.draft.entries[host.selected_entry_index]
	if not str(item.get("unit_id", "")).ends_with(":canoptek-tomb-crawlers"): return
	var copy_index: Variant = int(host.sergeant_loadout_copy_picker.get_selected_metadata())
	var choice_id := str(picker.get_selected_metadata())
	if choice_id == host.CanoptekTombCrawlers.ISOLATOR:
		for other_model in range(int(item.get("models", 0))):
			if other_model == model_index: continue
			var other_loadout: Variant = str(host.Roster.model_equipment(item, copy_index, other_model).get("canoptek_tomb_crawlers_loadout", host.CanoptekTombCrawlers.GAUSS_REAPER))
			if other_loadout == host.CanoptekTombCrawlers.ISOLATOR:
				host._render_sergeant_loadout_controls(copy_index)
				if host.notice != null: host.notice.text = "Only one Canoptek Tomb Crawler in this unit can take the transdimensional isolator."
				return
	var previous: Variant = str(host.Roster.model_equipment(item, copy_index, model_index).get("canoptek_tomb_crawlers_loadout", host.CanoptekTombCrawlers.GAUSS_REAPER))
	if previous == choice_id: return
	host.Roster.set_model_equipment(item, copy_index, model_index, "canoptek_tomb_crawlers_loadout", choice_id)
	host.dirty = true
	host.save_error = ""
	var slot: int = copy_index * maxi(1, int(item.get("models", 1))) + model_index
	host._preview_entry(item, slot)
	host._render_visual_slots()
	host._render_summary()
	if host.notice != null:
		var loadout_name: Variant = "Twin gauss reaper" if choice_id == host.CanoptekTombCrawlers.GAUSS_REAPER else "Transdimensional isolator"
		host.notice.text = "Canoptek Tomb Crawler %d · %s saved for this miniature and fixed for saved-list matches." % [model_index + 1, loadout_name]


static func set_necron_vehicle_loadout(host, _selected_option: int, model_index: int, picker: OptionButton) -> void:
	if host.updating or host.selected_entry_index < 0 or host.selected_entry_index >= host.draft.entries.size() or host.sergeant_loadout_copy_picker.selected < 0 or picker.selected < 0: return
	var item: Dictionary = host.draft.entries[host.selected_entry_index]
	var definition_id := str(item.get("unit_id", ""))
	if not definition_id.ends_with(":" + host.NecronVehicleLoadouts.ANNIHILATION_BARGE) and not definition_id.ends_with(":" + host.NecronVehicleLoadouts.MONOLITH): return
	var copy_index: Variant = int(host.sergeant_loadout_copy_picker.get_selected_metadata())
	var choice_id := str(picker.get_selected_metadata())
	if not host.NecronVehicleLoadouts.valid_choice(definition_id, choice_id): return
	var field: Variant = "necron_annihilation_barge_loadout" if definition_id.ends_with(":" + host.NecronVehicleLoadouts.ANNIHILATION_BARGE) else "necron_monolith_loadout"
	if str(host.Roster.model_equipment(item, copy_index, model_index).get(field, "")) == choice_id: return
	host.Roster.set_model_equipment(item, copy_index, model_index, field, choice_id)
	host.dirty = true
	host.save_error = ""
	var slot: int = copy_index * maxi(1, int(item.get("models", 1))) + model_index
	host._preview_entry(item, slot)
	host._render_visual_slots()
	host._render_summary()
	if host.notice != null:
		var vehicle_name: Variant = "Annihilation Barge" if definition_id.ends_with(":" + host.NecronVehicleLoadouts.ANNIHILATION_BARGE) else "Monolith"
		host.notice.text = "%s · %s saved for this miniature and fixed for saved-list matches." % [vehicle_name, host.NecronVehicleLoadouts.choice_label(definition_id, choice_id)]


static func set_intercessor_grenade_launcher_from_controls(host, equipped: bool, model_index: int) -> void:
	if host.updating or host.selected_entry_index < 0 or host.selected_entry_index >= host.draft.entries.size() or host.sergeant_loadout_copy_picker.selected < 0: return
	var item: Dictionary = host.draft.entries[host.selected_entry_index]
	if not str(item.get("unit_id", "")).ends_with(":intercessor-squad"): return
	var copy_index: Variant = int(host.sergeant_loadout_copy_picker.get_selected_metadata())
	if not host.Roster.set_intercessor_grenade_launcher(item, copy_index, model_index, equipped):
		if host.notice != null: host.notice.text = "The Intercessor Grenade Launcher choice was not changed. Check the squad's per-five-model limit."
		host._render_sergeant_loadout_controls(copy_index)
		return
	host.dirty = true
	host.save_error = ""
	host._preview_entry(item, copy_index * maxi(1, int(item.get("models", 1))) + model_index)
	host._render_sergeant_loadout_controls(copy_index)
	host._render_visual_slots()
	host._render_summary()
	if host.notice != null: host.notice.text = "Intercessor %d · Grenade Launcher %s for this miniature. Saved-list matches use this choice without asking again." % [model_index, "equipped" if equipped else "removed"]


static func set_heavy_intercessor_bolter_from_controls(host, equipped: bool, model_index: int) -> void:
	if host.updating or host.selected_entry_index < 0 or host.selected_entry_index >= host.draft.entries.size() or host.sergeant_loadout_copy_picker.selected < 0: return
	var item: Dictionary = host.draft.entries[host.selected_entry_index]
	if not str(item.get("unit_id", "")).ends_with(":heavy-intercessor-squad"): return
	var copy_index: Variant = int(host.sergeant_loadout_copy_picker.get_selected_metadata())
	var loadouts: Variant = host.Roster.heavy_intercessor_bolter_loadouts(item, copy_index)
	if model_index <= 0 or model_index >= loadouts.size() or loadouts[model_index] == equipped: return
	if equipped:
		var count := 0
		for current: bool in loadouts:
			if current: count += 1
		if count >= int(int(item.get("models", 0)) / 5.0):
			host._render_sergeant_loadout_controls(copy_index)
			if host.notice != null: host.notice.text = "This Heavy Intercessor unit has reached its one Heavy Bolter per five models limit."
			return
	host.Roster.set_model_equipment(item, copy_index, model_index, "heavy_intercessor_bolter", equipped)
	host.dirty = true
	host.save_error = ""
	host._preview_entry(item, copy_index * maxi(1, int(item.get("models", 1))) + model_index)
	host._render_sergeant_loadout_controls(copy_index)
	host._render_visual_slots()
	host._render_summary()
	if host.notice != null: host.notice.text = "Heavy Intercessor %d · Heavy Bolter %s for this miniature. Saved-list matches use this choice without asking again." % [model_index + 1, "equipped" if equipped else "removed"]


static func set_invader_atv_multi_melta_from_controls(host, equipped: bool, model_index: int) -> void:
	if host.updating or host.selected_entry_index < 0 or host.selected_entry_index >= host.draft.entries.size() or host.sergeant_loadout_copy_picker.selected < 0: return
	var item: Dictionary = host.draft.entries[host.selected_entry_index]
	if not str(item.get("unit_id", "")).ends_with(":invader-atvs"): return
	var copy_index: Variant = int(host.sergeant_loadout_copy_picker.get_selected_metadata())
	var current: Variant = bool(host.Roster.model_equipment(item, copy_index, model_index).get("invader_atv_multi_melta", false))
	if current == equipped: return
	host.Roster.set_model_equipment(item, copy_index, model_index, "invader_atv_multi_melta", equipped)
	host.dirty = true
	host.save_error = ""
	host._preview_entry(item, copy_index * maxi(1, int(item.get("models", 1))) + model_index)
	host._render_sergeant_loadout_controls(copy_index)
	host._render_visual_slots()
	host._render_summary()
	if host.notice != null: host.notice.text = "Invader ATV %d · %s saved for this model. This choice adds 5 points; saved-list matches apply it before Deployment." % [model_index + 1, "Multi-melta" if equipped else "Onslaught Gatling Cannon"]


static func set_reiver_equipment_from_controls(host, equipped: bool, field: String) -> void:
	if host.updating or host.selected_entry_index < 0 or host.selected_entry_index >= host.draft.entries.size() or host.sergeant_loadout_copy_picker.selected < 0: return
	var item: Dictionary = host.draft.entries[host.selected_entry_index]
	if not str(item.get("unit_id", "")).ends_with(":reiver-squad"): return
	var copy_index: Variant = int(host.sergeant_loadout_copy_picker.get_selected_metadata())
	if not host.Roster.set_unit_equipment(item, copy_index, field, equipped): return
	host.dirty = true
	host.save_error = ""
	var loadout: Variant = host.Roster.unit_equipment(item, copy_index)
	host._preview_entry(item, host.preview_slot)
	host._render_sergeant_loadout_controls(copy_index)
	host._render_visual_slots()
	host._render_summary()
	if host.notice != null:
		var gear: Array[String] = []
		if bool(loadout.reiver_grav_chutes): gear.append("Grav-chutes")
		if bool(loadout.reiver_grapnel_launchers): gear.append("Grapnel Launchers")
		var selected_gear := " + ".join(gear)
		host.notice.text = "Reiver Squad %d gear saved: %s. Saved-list matches apply it before Deployment." % [copy_index + 1, selected_gear if not selected_gear.is_empty() else "no optional gear"]


static func set_aggressor_boltstorm_from_controls(host, equipped: bool, model_index: int) -> void:
	if host.updating or host.selected_entry_index < 0 or host.selected_entry_index >= host.draft.entries.size() or host.sergeant_loadout_copy_picker.selected < 0: return
	var item: Dictionary = host.draft.entries[host.selected_entry_index]
	if not str(item.get("unit_id", "")).ends_with(":aggressor-squad"): return
	var copy_index: Variant = int(host.sergeant_loadout_copy_picker.get_selected_metadata())
	if bool(host.Roster.model_equipment(item, copy_index, model_index).get("aggressor_boltstorm", false)) == equipped: return
	host.Roster.set_model_equipment(item, copy_index, model_index, "aggressor_boltstorm", equipped)
	if bool(host.Roster.model_equipment(item, copy_index, model_index).get("aggressor_boltstorm", false)) != equipped: return
	host.dirty = true
	host.save_error = ""
	host._preview_entry(item, copy_index * maxi(1, int(item.get("models", 1))) + model_index)
	host._render_sergeant_loadout_controls(copy_index)
	host._render_visual_slots()
	host._render_summary()
	if host.notice != null:
		var package := "Auto Boltstorm Gauntlets + Fragstorm Grenade Launcher" if equipped else "Flamestorm Gauntlets"
		host.notice.text = "Aggressor %d in unit %d saved: %s. Saved-list matches apply it before Deployment." % [model_index + 1, copy_index + 1, package]


static func set_scout_gun_from_controls(host, _selected_option: int, model_index: int, picker: OptionButton) -> void:
	if host.updating or host.selected_entry_index < 0 or host.selected_entry_index >= host.draft.entries.size() or host.sergeant_loadout_copy_picker.selected < 0 or picker.selected < 0: return
	var item: Dictionary = host.draft.entries[host.selected_entry_index]
	if not str(item.get("unit_id", "")).ends_with(":scout-squad"): return
	var copy_index: Variant = int(host.sergeant_loadout_copy_picker.get_selected_metadata())
	var selected_label := picker.get_item_text(picker.selected)
	var gun := str(picker.get_item_metadata(picker.selected))
	if not host.Roster.set_scout_gun(item, copy_index, model_index, gun):
		host._render_sergeant_loadout_controls(copy_index)
		if host.notice != null: host.notice.text = "The Scout weapon was not changed. Check the one-per-five-model specialist limits."
		return
	host.dirty = true
	host.save_error = ""
	host._preview_entry(item, copy_index * maxi(1, int(item.get("models", 1))) + model_index)
	host._render_sergeant_loadout_controls(copy_index)
	host._render_visual_slots()
	host._render_summary()
	if host.notice != null: host.notice.text = "Scout %d weapon saved as %s. Saved-list matches apply it before Deployment." % [model_index + 1, selected_label]


static func set_scout_blade_from_controls(host, _selected_option: int, picker: OptionButton) -> void:
	if host.updating or host.selected_entry_index < 0 or host.selected_entry_index >= host.draft.entries.size() or host.sergeant_loadout_copy_picker.selected < 0 or picker.selected < 0: return
	var item: Dictionary = host.draft.entries[host.selected_entry_index]
	if not str(item.get("unit_id", "")).ends_with(":scout-squad"): return
	var copy_index: Variant = int(host.sergeant_loadout_copy_picker.get_selected_metadata())
	var selected_label := picker.get_item_text(picker.selected)
	var blade := str(picker.get_item_metadata(picker.selected))
	if not host.Roster.set_scout_sergeant_blade(item, copy_index, blade):
		host._render_sergeant_loadout_controls(copy_index)
		return
	host.dirty = true
	host.save_error = ""
	host._preview_entry(item, copy_index * maxi(1, int(item.get("models", 1))))
	host._render_sergeant_loadout_controls(copy_index)
	host._render_visual_slots()
	host._render_summary()
	if host.notice != null: host.notice.text = "Scout Sergeant melee weapon saved as %s. Saved-list matches apply it before Deployment." % selected_label


static func select_equipment_choice(host, picker: OptionButton, choice_id: String) -> void:
	for option_index in range(picker.item_count):
		if str(picker.get_item_metadata(option_index)) == choice_id:
			picker.select(option_index)
			return


static func set_baal_predator_picker(host, _selected_option: int, field: String, picker: OptionButton) -> void:
	if picker.selected < 0 or host.sergeant_loadout_copy_picker.selected < 0: return
	var copy_index: Variant = int(host.sergeant_loadout_copy_picker.get_selected_metadata())
	host._save_baal_predator_equipment(field, picker.get_selected_metadata(), copy_index)


static func set_baal_predator_optional_weapon(host, equipped: bool, field: String) -> void:
	if host.sergeant_loadout_copy_picker.selected < 0: return
	host._save_baal_predator_equipment(field, equipped, int(host.sergeant_loadout_copy_picker.get_selected_metadata()))


static func save_baal_predator_equipment(host, field: String, value: Variant, copy_index: int) -> void:
	if host.updating or host.selected_entry_index < 0 or host.selected_entry_index >= host.draft.entries.size(): return
	var item: Dictionary = host.draft.entries[host.selected_entry_index]
	if not str(item.get("unit_id", "")).ends_with(":baal-predator"): return
	var current: Variant = host.Roster.model_equipment(item, copy_index, 0)
	if current.get(field, null) == value: return
	host.Roster.set_model_equipment(item, copy_index, 0, field, value)
	var updated: Variant = host.Roster.model_equipment(item, copy_index, 0)
	if updated.get(field, null) != value: return
	host.dirty = true
	host.save_error = ""
	host._preview_entry(item, copy_index)
	host._render_sergeant_loadout_controls(copy_index)
	host._render_visual_slots()
	host._render_summary()
	if host.notice != null: host.notice.text = "Baal Predator equipment saved for this unit copy. Saved-list matches apply it before Deployment."


static func set_predator_equipment(host, equipped: bool, identity: String, field: String, copy_index: int) -> void:
	if host.updating or host.selected_entry_index < 0 or host.selected_entry_index >= host.draft.entries.size(): return
	if identity not in ["predator-destructor", "predator-annihilator"]: return
	var item: Dictionary = host.draft.entries[host.selected_entry_index]
	if not str(item.get("unit_id", "")).ends_with(":" + identity): return
	var current: Variant = host.Roster.model_equipment(item, copy_index, 0)
	if not current.has(field) or current[field] == equipped: return
	host.Roster.set_model_equipment(item, copy_index, 0, field, equipped)
	if host.Roster.model_equipment(item, copy_index, 0).get(field, null) != equipped: return
	host.dirty = true
	host.save_error = ""
	host._preview_entry(item, copy_index)
	host._render_sergeant_loadout_controls(copy_index)
	host._render_visual_slots()
	host._render_summary()
	if host.notice != null: host.notice.text = "Equipment updated in this draft. Save the army list to keep these changes."


static func set_sergeant_loadout_from_controls(host) -> void:
	if host.updating or host.selected_entry_index < 0 or host.selected_entry_index >= host.draft.entries.size(): return
	if host.sergeant_loadout_copy_picker.selected < 0 or host.sergeant_rifle_picker.selected < 0: return
	var item: Dictionary = host.draft.entries[host.selected_entry_index]
	var copy_index: Variant = int(host.sergeant_loadout_copy_picker.get_selected_metadata())
	var rifle_choice: Variant = str(host.sergeant_rifle_picker.get_selected_metadata())
	if str(item.get("unit_id", "")).ends_with(":ravenwing-darkshroud"):
		var prior_cannon: Variant = host.Roster.ravenwing_darkshroud_loadout(item, copy_index)
		if prior_cannon == rifle_choice: return
		host.Roster.set_model_equipment(item, copy_index, 0, "ravenwing_darkshroud_cannon", rifle_choice)
		host.dirty = true
		host.save_error = ""
		host._preview_entry(item, copy_index * maxi(1, int(item.get("models", 1))))
		host._render_visual_slots()
		host._render_summary()
		if host.notice != null: host.notice.text = "Darkshroud weapon saved for this unit copy and fixed for saved-list matches."
		return
	if str(item.get("unit_id", "")).ends_with(":land-speeder"):
		var prior_cannon: Variant = str(host.Roster.model_equipment(item, copy_index, 0).get("land_speeder_cannon", "onslaught"))
		if prior_cannon == rifle_choice: return
		host.Roster.set_model_equipment(item, copy_index, 0, "land_speeder_cannon", rifle_choice)
		host.dirty = true
		host.save_error = ""
		host._preview_entry(item, copy_index)
		host._render_visual_slots()
		host._render_summary()
		if host.notice != null: host.notice.text = "Land Speeder cannon saved for this unit copy. Saved-list matches use it without asking again."
		return
	if str(item.get("unit_id", "")).ends_with(":land-speeder-vengeance"):
		var prior_cannon: Variant = str(host.Roster.model_equipment(item, copy_index, 0).get("land_speeder_vengeance_cannon", "heavy-bolter"))
		if prior_cannon == rifle_choice: return
		host.Roster.set_model_equipment(item, copy_index, 0, "land_speeder_vengeance_cannon", rifle_choice)
		host.dirty = true
		host.save_error = ""
		host._preview_entry(item, copy_index)
		host._render_visual_slots()
		host._render_summary()
		if host.notice != null: host.notice.text = "Land Speeder Vengeance cannon saved for this unit copy. Saved-list matches use it without asking again."
		return
	if str(item.get("unit_id", "")).ends_with(":hellblaster-squad"):
		var prior_pistol: Variant = str(host.Roster.model_equipment(item, copy_index, 0).get("hellblaster_sergeant_pistol", "bolt-pistol"))
		if prior_pistol == rifle_choice: return
		host.Roster.set_model_equipment(item, copy_index, 0, "hellblaster_sergeant_pistol", rifle_choice)
		host.dirty = true
		host.save_error = ""
		host._preview_entry(item, copy_index * maxi(1, int(item.get("models", 1))))
		host._render_visual_slots()
		host._render_summary()
		if host.notice != null: host.notice.text = "Hellblaster Sergeant pistol saved for this unit copy. Saved-list matches use it without asking again."
		return
	if str(item.get("unit_id", "")).ends_with(":assault-intercessor-squad"):
		if host.sergeant_melee_picker.selected < 0: return
		var melee_choice: Variant = str(host.sergeant_melee_picker.get_selected_metadata())
		var equipment: Variant = host.Roster.model_equipment(item, copy_index, 0)
		if str(equipment.get("assault_intercessor_sergeant_pistol", "heavy-bolt-pistol")) == rifle_choice and str(equipment.get("assault_intercessor_sergeant_melee", "chainsword")) == melee_choice: return
		host.Roster.set_model_equipment(item, copy_index, 0, "assault_intercessor_sergeant_pistol", rifle_choice)
		host.Roster.set_model_equipment(item, copy_index, 0, "assault_intercessor_sergeant_melee", melee_choice)
		host.dirty = true
		host.save_error = ""
		host._preview_entry(item, copy_index * maxi(1, int(item.get("models", 1))))
		host._render_sergeant_loadout_controls(copy_index)
		host._render_visual_slots()
		host._render_summary()
		if host.notice != null: host.notice.text = "Assault Intercessor Sergeant pistol and melee equipment saved for this unit copy. Saved-list matches use both choices without asking again."
		return
	if str(item.get("unit_id", "")).ends_with(":outrider-squad"):
		var prior_melee: Variant = str(host.Roster.model_equipment(item, copy_index, 0).get("outrider_sergeant_melee", "chainsword"))
		if prior_melee == rifle_choice: return
		host.Roster.set_model_equipment(item, copy_index, 0, "outrider_sergeant_melee", rifle_choice)
		host.dirty = true
		host.save_error = ""
		host._preview_entry(item, copy_index * maxi(1, int(item.get("models", 1))))
		host._render_visual_slots()
		host._render_summary()
		if host.notice != null: host.notice.text = "Outrider Sergeant melee weapon saved for this unit copy and fixed for saved-list matches."
		return
	if str(item.get("unit_id", "")).ends_with(":eliminator-squad"):
		var prior_equipment: Variant = str(host.Roster.model_equipment(item, copy_index, 0).get("eliminator_sergeant_ranged", "sniper"))
		if prior_equipment == rifle_choice: return
		host.Roster.set_model_equipment(item, copy_index, 0, "eliminator_sergeant_ranged", rifle_choice)
		host.dirty = true
		host.save_error = ""
		host._preview_entry(item, copy_index * maxi(1, int(item.get("models", 1))))
		host._render_visual_slots()
		host._render_summary()
		if host.notice != null: host.notice.text = "Eliminator Sergeant weapon saved for this miniature. Match preparation uses it without asking again."
		return
	if host.sergeant_melee_picker.selected < 0: return
	var melee_choice: Variant = str(host.sergeant_melee_picker.get_selected_metadata())
	var prior: Variant = host.Roster.intercessor_sergeant_loadout(item, copy_index)
	if str(prior.rifle_choice) == rifle_choice and str(prior.melee_choice) == melee_choice: return
	host.Roster.set_intercessor_sergeant_loadout(item, copy_index, rifle_choice, melee_choice)
	host.dirty = true
	host.save_error = ""
	var slot: int = copy_index * maxi(1, int(item.get("models", 1)))
	host._preview_entry(item, slot)
	host._render_visual_slots()
	host._render_summary()
	if host.notice != null: host.notice.text = "Sergeant equipment saved for this unit copy and used as its match loadout. Edit the saved list before starting another match."


static func set_outrider_plasma_pistol_from_controls(host, equipped: bool, model_index: int) -> void:
	if host.updating or host.selected_entry_index < 0 or host.selected_entry_index >= host.draft.entries.size() or host.sergeant_loadout_copy_picker.selected < 0: return
	var item: Dictionary = host.draft.entries[host.selected_entry_index]
	if not str(item.get("unit_id", "")).ends_with(":outrider-squad"): return
	var copy_index: Variant = int(host.sergeant_loadout_copy_picker.get_selected_metadata())
	var current: Variant = host.Roster.model_equipment(item, copy_index, model_index)
	if bool(current.get("outrider_plasma_pistol", false)) == equipped: return
	if not host.Roster.set_outrider_plasma_pistol(item, copy_index, model_index, equipped):
		host._render_sergeant_loadout_controls(copy_index)
		if host.notice != null: host.notice.text = "This Outrider unit has reached its one Plasma Pistol per three models limit."
		return
	host.dirty = true
	host.save_error = ""
	var slot: int = copy_index * maxi(1, int(item.get("models", 1))) + model_index
	host._preview_entry(item, slot)
	host._render_visual_slots()
	host._render_sergeant_loadout_controls(copy_index)
	host._render_summary()
	if host.notice != null: host.notice.text = "Outrider %d · Plasma Pistol %s for this miniature. Saved-list matches use this choice without asking again." % [model_index + 1, "equipped" if equipped else "removed"]


static func set_eliminator_trooper_from_controls(host, _selected_option: int, model_index: int, picker: OptionButton) -> void:
	if host.updating or host.selected_entry_index < 0 or host.selected_entry_index >= host.draft.entries.size() or host.sergeant_loadout_copy_picker.selected < 0 or picker.selected < 0: return
	var item: Dictionary = host.draft.entries[host.selected_entry_index]
	var copy_index: Variant = int(host.sergeant_loadout_copy_picker.get_selected_metadata())
	var choice_id := str(picker.get_selected_metadata())
	var previous: Variant = str(host.Roster.model_equipment(item, copy_index, model_index).get("eliminator_trooper_ranged", "sniper"))
	if previous == choice_id: return
	host.Roster.set_model_equipment(item, copy_index, model_index, "eliminator_trooper_ranged", choice_id)
	host.dirty = true
	host.save_error = ""
	host._preview_entry(item, copy_index * maxi(1, int(item.get("models", 1))) + model_index)
	host._render_visual_slots()
	host._render_summary()
	if host.notice != null: host.notice.text = "Eliminator trooper weapon saved for this miniature. Match preparation uses it without asking again."


static func set_inceptor_weapon_from_controls(host, _selected_option: int, model_index: int, picker: OptionButton) -> void:
	if host.updating or host.selected_entry_index < 0 or host.selected_entry_index >= host.draft.entries.size() or host.sergeant_loadout_copy_picker.selected < 0 or picker.selected < 0: return
	var item: Dictionary = host.draft.entries[host.selected_entry_index]
	if not str(item.get("unit_id", "")).ends_with(":inceptor-squad"): return
	var copy_index: Variant = int(host.sergeant_loadout_copy_picker.get_selected_metadata())
	var choice_id := str(picker.get_selected_metadata())
	var previous: Variant = str(host.Roster.model_equipment(item, copy_index, model_index).get("inceptor_weapon", "assault-bolters"))
	if previous == choice_id: return
	host.Roster.set_model_equipment(item, copy_index, model_index, "inceptor_weapon", choice_id)
	host.dirty = true
	host.save_error = ""
	var slot: int = copy_index * maxi(1, int(item.get("models", 1))) + model_index
	host._preview_entry(item, slot)
	host._render_sergeant_loadout_controls(copy_index)
	host._render_visual_slots()
	host._render_summary()
	var weapon_name := "Plasma Exterminators" if choice_id == "plasma-exterminators" else "Assault Bolters"
	if host.notice != null: host.notice.text = "Inceptor %d · %s saved for this miniature. Saved-list matches use it without asking again." % [model_index + 1, weapon_name]


static func enhancement_name(host, identity: String) -> String:
	for enhancement: Dictionary in host.source.catalog.get("enhancements", []):
		if str(enhancement.get("id", "")) == identity: return str(enhancement.get("name", identity))
	return identity


static func refresh_enhancement_picker(host, item: Dictionary) -> void:
	if host.enhancement_picker == null: return
	host.updating = true
	host.enhancement_picker.clear()
	host.enhancement_picker.add_item("No enhancement")
	host.enhancement_picker.set_item_metadata(0, "")
	var identity := str(item.get("unit_id", "")).get_slice(":", 3)
	var item_faction: Variant = host.AllyRules.faction_for_definition(str(item.get("unit_id", "")), str(item.get("faction", host.draft.get("faction", ""))))
	var block_allied_enhancements: Variant = str(host.draft.get("edition", "")) == "11e" and host.AllyRules.prohibits_enhancements(item_faction, str(host.draft.get("faction", "")))
	for enhancement: Dictionary in ([] if block_allied_enhancements else host.source.catalog.get("enhancements", [])):
		if identity not in enhancement.get("datasheets", []): continue
		var duplicate := false
		for index in host.draft.entries.size():
			if index != host.selected_entry_index and str(host.draft.entries[index].get("enhancement_id", "")) == str(enhancement.id): duplicate = true
		var index: Variant = host.enhancement_picker.item_count
		host.enhancement_picker.add_item("%s · %d pts · %s" % [enhancement.name, int(enhancement.cost), str(enhancement.detachment).capitalize()])
		host.enhancement_picker.set_item_metadata(index, str(enhancement.id))
		host.enhancement_picker.set_item_tooltip(index, str(enhancement.get("rule", "")))
		host.enhancement_picker.set_item_disabled(index, duplicate)
	var selected := 0
	for index in host.enhancement_picker.item_count:
		if str(host.enhancement_picker.get_item_metadata(index)) == str(item.get("enhancement_id", "")): selected = index
	host.enhancement_picker.select(selected)
	host.enhancement_picker.disabled = host.enhancement_picker.item_count == 1
	host.updating = false


static func enhancement_selected(host, index: int) -> void:
	if host.updating or host.selected_entry_index < 0 or host.selected_entry_index >= host.draft.entries.size(): return
	var identity: Variant = str(host.enhancement_picker.get_item_metadata(index))
	var item: Dictionary = host.draft.entries[host.selected_entry_index]
	if identity == "": item.erase("enhancement_id")
	else:
		if int(item.copies) > 1:
			var split: Variant = host.Roster.split_copy(item, 0)
			if not str(split.get("error", "")).is_empty():
				host.notice.text = str(split.error)
				return
			var assigned: Dictionary = split.selected
			item = split.remaining
			host.draft.entries[host.selected_entry_index] = item
			host.draft.entries.insert(host.selected_entry_index + 1, assigned)
			host.selected_entry_index += 1
			item = assigned
		item.enhancement_id = identity
	host.dirty = true
	host._render_draft()
	host.entries.select(host.selected_entry_index)
	host._select_entry(host.selected_entry_index)
	if identity.is_empty():
		host.notice.text = "Enhancement removed from this unit."
	else:
		var effect_text := ""
		for enhancement: Dictionary in host.source.catalog.get("enhancements", []):
			if str(enhancement.get("id", "")) == identity:
				effect_text = str(enhancement.get("rule", ""))
				break
		host.notice.text = "Enhancement assigned to one unit. %s Verify the matching detachment when preparing the match." % effect_text


static func apply_entry_size(host) -> void:
	if host.selected_entry_index < 0 or host.selected_entry_index >= host.draft.entries.size():
		host.notice.text = "Select a unit entry first."
		return
	var item: Dictionary = host.draft.entries[host.selected_entry_index]
	host.Roster.normalize_copy_instance_ids(item)
	var next_models: Variant = int(host.entry_models_input.value)
	var next_copies: Variant = int(host.entry_copies_input.value)
	var prior_appearances: Array[String] = []
	for copy_index in range(int(item.get("copies", 0))): prior_appearances.append(host.Roster.unit_visual_variant(item, copy_index))
	var prior_models := int(item.get("models", 0))
	var had_sergeant_loadouts := item.has("intercessor_sergeant_loadouts")
	var prior_model_overrides: Array[String] = []
	for copy_index in range(int(item.get("copies", 0))):
		for model_index in range(prior_models): prior_model_overrides.append(host.Roster.model_visual_override(item, copy_index, model_index))
	if host.source.contains(str(item.unit_id)) and not host.source.supports_size(str(item.unit_id), next_models):
		host.notice.text = "This composition is outside the consolidated local profile. Choose an available model count from Add units."
		return
	var repriced_notice := ""
	if next_models != int(item.models):
		var resolved_cost: Variant = null
		if not host.source.catalog.is_empty():
			for unit: Dictionary in host.source.catalog.get("units", []):
				if str(unit.get("id", "")) == str(item.get("unit_id", "")):
					for opt: Variant in unit.get("options", []):
						if opt is Dictionary and int(opt.get("models", -1)) == next_models:
							resolved_cost = opt.get("cost")
							break
					break
		item.cost = resolved_cost
		repriced_notice = "Unit size and cost updated (%s pts)." % str(resolved_cost) if resolved_cost != null else "Unit size updated. Recalculate or confirm costs before relying on the points total."
	item.models = next_models
	if item.get("enhancement_id", "") != "" and next_copies > 1:
		var unenhanced := item.duplicate(true)
		unenhanced.copies = next_copies - 1
		unenhanced.erase("enhancement_id")
		unenhanced.erase("visual_variants")
		unenhanced.copy_instance_ids = []
		if had_sergeant_loadouts: host.Roster.normalize_intercessor_sergeant_loadouts(unenhanced)
		host.Roster.normalize_unit_equipment(unenhanced)
		item.copies = 1
		host.draft.entries.insert(host.selected_entry_index + 1, unenhanced)
	else: item.copies = next_copies
	if had_sergeant_loadouts: host.Roster.normalize_intercessor_sergeant_loadouts(item)
	host.Roster.normalize_unit_equipment(item)
	item.visual_variants = []
	for _slot in range(mini(maxi(0, int(item.models) * int(item.copies)), 20000)): item.visual_variants.append("")
	item.visual_model_overrides = []
	for _slot in range(mini(maxi(0, int(item.models) * int(item.copies)), 20000)): item.visual_model_overrides.append("")
	host._ensure_visual_slots(item)
	for copy_index in range(mini(prior_appearances.size(), int(item.copies))):
		host.Roster.set_unit_visual_variant(item, copy_index, prior_appearances[copy_index])
	for copy_index in range(mini(int(item.copies), int(prior_appearances.size()))):
		for model_index in range(mini(prior_models, int(item.models))):
			var old_slot: int = copy_index * prior_models + model_index
			var override_id := prior_model_overrides[old_slot] if old_slot < prior_model_overrides.size() else ""
			if not override_id.is_empty(): host.Roster.set_model_visual_override(item, copy_index, model_index, override_id)
	host.dirty = true
	host._render_draft()
	host.entries.select(host.selected_entry_index)
	host._select_entry(host.selected_entry_index)
	if not repriced_notice.is_empty():
		host.notice.text = repriced_notice
	elif next_models > 0:
		host.notice.text = "Unit copies updated."
	else:
		host.notice.text = "Composition is pending; this list may not pass a training check."


static func select_profile(host, index: int) -> void:
	if host.source.busy:
		host.library_notice.text = "Cancel the refresh before switching profiles."
		host._render_profiles()
		return
	host._sync()
	host.drafts[host.store.data.active] = host.draft.duplicate(true)
	var error: String = host.store.select_profile(host.profile_picker.get_item_metadata(index))
	if not error.is_empty():
		host.library_notice.text = error
		host._render_profiles()
		return
	host.draft = host.drafts.get(host.store.data.active, host.Roster.new_list(host.source.edition, "")).duplicate(true)
	host.dirty = true
	host._render_profiles()
	if host.source.edition != host.draft.edition: host.source.select_edition(host.draft.edition)
	host._render_draft()
	host.library_notice.text = "Active profile: " + host.store.active().name


static func create_profile(host) -> void:
	host._sync()
	host.drafts[host.store.data.active] = host.draft.duplicate(true)
	var error: String = host.store.create_profile(host.profile_name.text)
	if not error.is_empty():
		host.library_notice.text = error
		return
	host.profile_name.clear()
	if host.profile_create_row != null: host.profile_create_row.visible = false
	host.draft = host.Roster.new_list(host.source.edition, "")
	host.dirty = false
	host._render_profiles()
	host._render_draft()
	host.overview.visible = false
	host.editor.visible = true
	host._set_left_pane_mode(0)
	host.library_notice.text = "Local profile created."


static func load_list(host) -> void:
	if host.source.busy:
		host.notice.text = "Cancel the refresh before loading another list."
		return
	if host.saved_picker.item_count == 0: return
	host._request_editor_action(host._load_list_by_id.bind(str(host.saved_picker.get_selected_metadata())))


static func load_list_by_id(host, id: String) -> void:
	if host.source.busy:
		host.library_notice.text = "Cancel the catalog refresh before loading another army."
		return
	var list: Variant = host._find_saved_list(id)
	if list.is_empty(): return
	host.draft = list.duplicate(true)
	host.selected_saved_id = id
	host.dirty = false
	host.selected_entry_index = -1
	host.editor.visible = true
	host.overview.visible = false
	if host.source.edition != host.draft.edition: host.source.select_edition(host.draft.edition)
	host._render_draft()
	host._render_profiles()
	host.notice.text = "Army loaded with its saved costs and local appearances."


static func save(host) -> bool:
	host._sync()
	var inspected_slot: Variant = host.preview_slot
	var saved: Dictionary = host.store.save_list(host.draft)
	host.save_error = str(saved.error)
	host.notice.text = saved.error
	if not saved.error.is_empty():
		host._render_summary()
		return false
	host.draft = saved.list
	host.dirty = false
	host.selected_saved_id = host.draft.id
	host._render_profiles()
	host._render_summary()
	if host.editor.visible and host.selected_entry_index >= 0 and host.selected_entry_index < host.draft.entries.size():
		host._select_entry(host.selected_entry_index)
		host._preview_entry(host.draft.entries[host.selected_entry_index], inspected_slot)
		if host.editor_tabs.current_tab == 2: host._open_entry_appearance()
	host.notice.text = ""
	host.library_changed.emit()
	return true


static func save_copy(host) -> void:
	host._sync()
	var original_draft: Variant = host.draft.duplicate(true)
	var original_dirty: Variant = host.dirty
	var old_name: Variant = host.name_input.text
	host.draft.id = ""
	host.name_input.text = old_name.left(110) + " (copy)"
	if not host._save():
		host.draft = original_draft
		host.dirty = original_dirty
		host.name_input.text = old_name
		host._render_summary()


static func ask_delete(host) -> void:
	if host.selected_saved_id.is_empty():
		host.library_notice.text = "Select a saved army first."
		return
	host.deleting = host.selected_saved_id
	var list: Variant = host._find_saved_list(host.deleting)
	host.delete_dialog.dialog_text = "Delete '%s' from profile %s?" % [list.get("name", "this army"), host.store.active().get("name", "Local Player")]
	host.delete_dialog.popup_centered()


static func delete_list(host) -> void:
	var error: String = host.store.delete_list(host.deleting)
	if error.is_empty() and host.draft.id == host.deleting:
		host.draft.id = ""
		host.dirty = true
	if error.is_empty(): host.selected_saved_id = ""
	host.library_notice.text = "Army deleted; the open draft was kept." if error.is_empty() else error
	if host.notice != null: host.notice.text = host.library_notice.text
	host._render_profiles()
	host._render_summary()
	host.library_changed.emit()


static func category_selected(host, _index: int) -> void:
	if host.updating: return
	var category: String = host.category_picker.get_selected_metadata()
	if category != "custom": host.points_limit.value = host.Roster.LIMITS[category]
	host.points_limit.editable = category == "custom"
	host._changed()


static func edition_selected(host, index: int) -> void:
	if host.updating: return
	if not host.draft.entries.is_empty():
		host.edition_picker.select(host.Roster.EDITIONS.find(host.draft.edition))
		host.notice.text = "Create an empty list before changing the edition."
		return
	host.draft.edition = host.Roster.EDITIONS[index]
	host.draft.faction = ""
	host.draft.catalog_digest = ""
	host.dirty = true
	host.source.select_edition(host.draft.edition)


static func faction_selected(host, index: int) -> void:
	if host.updating: return
	var faction: Variant = host.faction_picker.get_item_text(index)
	for item: Dictionary in host.draft.entries:
		if not host.AllyRules.unit_allowed_in_builder(str(host.draft.get("edition", "11e")), faction, str(item.get("faction", "")), host.draft.allow_allies):
			host.notice.text = "Remove incompatible units or allow compatible allies before changing the army."
			host._fill_factions()
			return
	host.draft.faction = faction
	host.dirty = true
	host._filter_units()
	host._render_summary()


static func catalog_changed(host, message: String) -> void:
	host.catalog_status.text = message
	host.refresh_button.disabled = host.source.busy
	host.cancel_button.disabled = not host.source.busy
	host.edition_picker.disabled = host.source.busy
	host._fill_factions()
	host._render_summary()


static func fill_factions(host) -> void:
	var factions: Dictionary = {}
	for unit: Dictionary in host.source.catalog.get("units", []): factions[unit.faction] = true
	if not host.draft.faction.is_empty(): factions[host.draft.faction] = true
	var names := factions.keys()
	names.sort()
	host.faction_picker.clear()
	for faction: String in names: host.faction_picker.add_item(faction)
	if host.draft.faction.is_empty() and not names.is_empty():
		host.draft.faction = "Space Marines" if names.has("Space Marines") else names[0]
	for index in range(host.faction_picker.item_count):
		if host.faction_picker.get_item_text(index) == host.draft.faction: host.faction_picker.select(index)
	host._filter_units()


static func filter_units(host) -> void:
	host.unit_picker.clear()
	host.choice_picker.clear()
	host.selected_unit = {}
	if host.candidate_preview and host.miniature_preview != null:
		host.miniature_preview.show_model({}, null, false)
		host.miniature_preview.title.text = "Catalog · select a unit"
		host.preview_model_input.hide()
	host._refresh_construction_scope_hint()
	if host.composition_picker != null:
		host.composition_picker.clear()
		host.composition_picker.visible = false
		host.composition_hint.visible = false
	host._refresh_addition_summary()
	host.add_button.disabled = true
	var chapter_state: Variant = host._draft_chapter_state()
	host._refresh_chapter_status(chapter_state)
	for unit: Dictionary in host.source.catalog.get("units", []):
		if unit.edition != host.draft.edition or not host.AllyRules.unit_allowed_in_builder(str(host.draft.edition), str(host.draft.faction), str(unit.faction), host.allies.button_pressed, unit.get("keywords", [])): continue
		if host.draft.faction == "Space Marines":
			var unit_chapters: Variant = host.CurrentMarines.chapter_keywords(str(unit.get("source_id", "")))
			if unit_chapters.size() > 1: continue
			if not unit_chapters.is_empty() and not chapter_state.chapters.is_empty():
				if chapter_state.chapters.size() > 1 or unit_chapters[0] != chapter_state.chapters[0]: continue
		if not host.query.text.strip_edges().is_empty() and host.query.text.strip_edges().to_lower() not in unit.name.to_lower(): continue
		var roles := {1: ["Character", "Personagem"], 2: ["Battleline", "Linha de batalha"], 3: ["Dedicated transport", "Transporte dedicado"], 4: ["Other units"]}
		if host.role_picker.selected > 0 and unit.role not in roles[host.role_picker.selected]: continue
		var source_suffix := " • " + str(unit.source_scope) if str(unit.get("source_scope", "")) != "" else ""
		host.unit_picker.add_item(unit.name + source_suffix + (" • " + unit.faction if unit.faction != host.draft.faction else ""))
		host.unit_picker.set_item_metadata(host.unit_picker.item_count - 1, unit)
		host.unit_picker.set_item_tooltip(host.unit_picker.item_count - 1, str(unit.name) + "\n" + str(unit.role) + " · select to inspect available sizes and costs")


static func draft_chapter_state(host) -> Dictionary:
	var chapters: Array[String] = []
	var outside_catalog := false
	if host.draft.get("edition", "") != "11e" or host.draft.get("faction", "") != "Space Marines":
		return {"applies": false, "chapters": chapters, "outside_catalog": false}
	for entry: Dictionary in host.draft.get("entries", []):
		var unit: Dictionary = host.source.lookup(str(entry.get("unit_id", "")))
		if unit.is_empty():
			outside_catalog = true
			continue
		for chapter: String in host.CurrentMarines.chapter_keywords(str(unit.get("source_id", ""))):
			if chapter not in chapters: chapters.append(chapter)
	chapters.sort()
	return {"applies": true, "chapters": chapters, "outside_catalog": outside_catalog}


static func refresh_chapter_status(host, chapter_state: Dictionary) -> void:
	if host.chapter_status == null: return
	host.chapter_status.visible = bool(chapter_state.get("applies", false))
	if not host.chapter_status.visible: return
	var chapters: Array = chapter_state.get("chapters", [])
	if chapters.size() > 1:
		var names: Array[String] = []
		for chapter: String in chapters: names.append(host.CurrentMarines.chapter_name(chapter))
		host.chapter_status.text = "Chapter conflict · %s. Remove entries until one Chapter remains; other Chapter-specific choices are hidden." % " and ".join(names)
		host.chapter_status.add_theme_color_override("font_color", Color("f0b46a"))
	elif chapters.size() == 1:
		host.chapter_status.text = "Chapter · %s. Other Chapter-specific choices are hidden; generic Adeptus Astartes units remain available." % host.CurrentMarines.chapter_name(str(chapters[0]))
		host.chapter_status.add_theme_color_override("font_color", Color("c4ced1"))
	else:
		host.chapter_status.text = "Chapter · None selected. Current profiles from any Chapter remain available."
		host.chapter_status.add_theme_color_override("font_color", Color("c4ced1"))
	if bool(chapter_state.get("outside_catalog", false)):
		host.chapter_status.text += " Some draft entries are outside the current local catalog; this preview is partial."
		host.chapter_status.add_theme_color_override("font_color", Color("f0b46a"))


static func select_unit(host, index: int) -> void:
	host.selected_unit = host.unit_picker.get_item_metadata(index)
	var current: Variant = host.Training.Capabilities.current_catalog_choice(host.selected_unit)
	if not current.is_empty(): host.selected_unit = current
	host._refresh_construction_scope_hint()
	host.choice_picker.clear()
	for option: Dictionary in host.selected_unit.options:
		var origin := "Wahapedia e11" if not current.is_empty() else "local"
		var default_equipment_cost: Variant = host.Roster.default_equipment_points(str(host.selected_unit.id), int(option.models))
		var price_text := "%d pts" % (int(option.cost) + default_equipment_cost) if option.cost != null else "cost unconfirmed"
		if option.has("second_plus_cost") and option.cost != null and int(option.second_plus_cost) != int(option.cost): price_text += " · 2nd+ %d pts" % (int(option.second_plus_cost) + default_equipment_cost)
		if option.has("third_plus_cost") and option.cost != null and int(option.third_plus_cost) != int(option.get("second_plus_cost", option.cost)): price_text += " · 3rd+ %d pts" % (int(option.third_plus_cost) + default_equipment_cost)
		if option.has("fourth_plus_cost") and option.cost != null and int(option.fourth_plus_cost) != int(option.get("third_plus_cost", option.cost)): price_text += " · 4th+ %d pts" % (int(option.fourth_plus_cost) + default_equipment_cost)
		host.choice_picker.add_item(("%s (%s)" % [host._model_count_label(int(option.models)), origin] if option.models > 0 else "Composition not provided") + " • " + price_text)
	host.add_button.disabled = false
	host._refresh_composition_options()


static func refresh_construction_scope_hint(host) -> void:
	if host.construction_scope_hint == null: return
	var scope: Variant = str(host.selected_unit.get("construction_scope", ""))
	host.construction_scope_hint.text = scope
	host.construction_scope_hint.visible = not scope.is_empty()


static func add(host) -> void:
	host._sync()
	if host.selected_unit.is_empty() or host.choice_picker.selected < 0: return
	var allowed: Dictionary = host.source.lookup(str(host.selected_unit.id))
	if allowed.is_empty():
		host.notice.text = "This datasheet is outside the consolidated local catalog. Reload the local catalog."
		return
	var current: Variant = host.Training.Capabilities.current_catalog_choice(allowed)
	if not current.is_empty(): allowed = current
	if host.draft.faction == "Space Marines":
		var current_chapters: Array = host._draft_chapter_state().chapters
		var added_chapters: Variant = host.CurrentMarines.chapter_keywords(str(allowed.get("source_id", "")))
		if added_chapters.size() > 1:
			host.notice.text = "This current profile has conflicting Chapter keywords and cannot be added."
			return
		if not added_chapters.is_empty() and not current_chapters.is_empty():
			if current_chapters.size() > 1:
				host.notice.text = "Resolve the existing Chapter conflict before adding another Chapter-specific unit."
				return
			if added_chapters[0] != current_chapters[0]:
				host.notice.text = "This list is set to %s. Remove its Chapter-specific units before adding %s." % [host.CurrentMarines.chapter_name(str(current_chapters[0])), host.CurrentMarines.chapter_name(added_chapters[0])]
				return
	var wanted: int = host.selected_unit.options[host.choice_picker.selected].models
	var option_index := -1
	for index in allowed.options.size():
		if int(allowed.options[index].models) == wanted: option_index = index
	if option_index < 0:
		host.notice.text = "This composition is not available in the consolidated local catalog."
		return
	if host.draft.entries.size() >= 100:
		host.notice.text = "The list has reached the 100-entry limit."
		return
	var selected_composition: Dictionary = host.composition_picker.get_item_metadata(host.composition_picker.selected) if host.composition_picker.visible and host.composition_picker.selected >= 0 else {}
	host.draft.entries.append(host.Roster.entry(allowed, option_index, int(host.copies.value), selected_composition))
	host.selected_entry_index = host.draft.entries.size() - 1
	if host.draft.catalog_digest.is_empty(): host.draft.catalog_digest = host.source.catalog.digest
	host.dirty = true
	host._render_draft()
	if host.editor_tabs != null: host.editor_tabs.current_tab = 0
	host.notice.text = "Added %s. Choose appearance or add another unit." % str(host.draft.entries[host.selected_entry_index].name)
	if host.automatic_appearance_toggle.button_pressed and host.model_imports != null:
		var added: Dictionary = host.draft.entries[host.selected_entry_index]
		host.pending_appearance_units[str(added.unit_id)] = true
		host.call_deferred("_prepare_added_units")


static func remove(host) -> void:
	var selected: Variant = host.entries.get_selected_items()
	if selected.is_empty(): return
	host.draft.entries.remove_at(selected[0])
	host.dirty = true
	host._render_draft()


static func new_empty(host) -> void:
	if host.editor_tabs != null: host.editor_tabs.current_tab = 0
	host._sync()
	host.draft = host.Roster.new_list(host.source.edition, host.draft.faction, host.draft.category, int(host.draft.points_limit))
	host.selected_saved_id = ""
	host.dirty = true
	host.selected_entry_index = -1
	host.editor.visible = true
	host.overview.visible = false
	host._set_left_pane_mode(0)
	host._render_draft()
	host.notice.text = "New list created; saved lists were preserved."


static func new_standard(host) -> void:
	host._sync()
	if host.source.catalog.is_empty() or host.draft.faction.is_empty():
		host.notice.text = "Load the catalog and choose an army first."
		return
	host.draft = host.Roster.standard(host.source.catalog, host.draft.faction, host.draft.category, int(host.draft.points_limit))
	host.dirty = true
	host._render_draft()
	host.notice.text = "Editable base created: %d units. Complete it to fit your match limit and rules." % host.Roster.summary(host.draft).units


static func new_training(host) -> void:
	host._sync()
	if host.draft.edition != "11e":
		host.notice.text = "The implemented training mode uses the 11th edition pack."
		return
	var created: Variant = host.Training.template(host.draft.faction, host.draft.category, int(host.draft.points_limit))
	if not created.error.is_empty():
		host.notice.text = created.error
		return
	host.draft = created.list
	host.dirty = true
	host._render_draft()
	host.notice.text = "Training list ready. Save to use in a match."


static func check_training(host) -> void:
	host._sync()
	var report: Variant = host.Training.inspect(host.draft)
	host.notice.text = report.error if not report.error.is_empty() else "Compatible with partial training: %d/%d pts in the local pack. Default weapons are fixed; unit and faction abilities and equipment notes are not executed." % [report.total, host.draft.points_limit]


static func reprice(host) -> void:
	host._sync()
	if host.draft.get("pricing_source", "") == "starter-training-v1":
		var revised: Variant = host.Training.reprice(host.draft)
		if not revised.error.is_empty():
			host.notice.text = revised.error
			return
		host.draft = revised.list
		host.dirty = true
		host._render_draft()
		host.notice.text = "Training costs recalculated. Save to keep this revision."
		return
	if host.source.catalog.is_empty() or host.source.edition != host.draft.edition:
		host.notice.text = "Load the catalog for the list's edition."
		return
	var pricing_catalog: Dictionary = host.source.catalog.duplicate(true)
	for unit: Dictionary in host.source.catalog.units:
		var current: Variant = host.Training.Capabilities.current_catalog_choice(unit)
		if not current.is_empty(): pricing_catalog.units.append(current)
	var updated: Variant = host.Roster.reprice(host.draft, pricing_catalog)
	if not updated.error.is_empty():
		host.notice.text = updated.error
		return
	host.draft = updated.list
	host.dirty = true
	host._render_draft()
	host.notice.text = "Draft costs recalculated. Save to replace the previous costs."


static func new_reference(host) -> void:
	host._sync()
	if host.draft.edition != "11e":
		host.notice.text = "Current reference construction is available only for the local Space Marine catalog."
		return
	if host.draft.faction != "Space Marines":
		host.notice.text = "Current reference construction is available only for the local Space Marine catalog. All 23 factions are in the consolidated local catalog; build from the catalog or clone a classic formation template instead."
		return
	var result: Variant = host.Training.Capabilities.reference_army(host.draft.faction)
	if not result.error.is_empty():
		host.notice.text = result.error
		return
	host.draft = result.list
	host.draft.id = ""
	host.dirty = true
	host._render_draft()
	host.notice.text = "Space Marine reference created from the local Wahapedia profile catalog. This composition is not a complete army legality claim; save a copy to your profile."


static func set_registered_equipment(host, _index: int, definition: String, field: String, copy_index: int, picker: OptionButton, model_index: int = 0) -> void:
	if host.updating or host.selected_entry_index < 0 or host.selected_entry_index >= host.draft.entries.size(): return
	var item: Dictionary = host.draft.entries[host.selected_entry_index]
	if str(item.unit_id) != definition or not host.SavedEquipment.supports(definition): return
	var value: Variant = picker.get_selected_metadata()
	if definition == "40kdc:11e:adeptus-astartes:lieutenant" and field == "lieutenant_weapon_package" and str(value) != "neo-volkite":
		host.Roster.set_model_equipment(item, copy_index, 0, "lieutenant_storm_shield", false)
	var applied: Variant = host.Roster.set_model_equipment(item, copy_index, model_index, field, value)
	if not applied:
		host._render_sergeant_loadout_controls(copy_index)
		if host.notice != null: host.notice.text = "That equipment choice exceeds a source-listed limit or does not match this model."
		return
	host.dirty = true
	var models := maxi(1, int(item.get("models", 1)))
	host._preview_entry(item, copy_index * models + model_index)
	host._render_sergeant_loadout_controls(copy_index)
	host._render_visual_slots()
	host._render_summary()
	if host.notice != null: host.notice.text = "%s equipment updated in this draft. Save the army list to keep these changes." % str(item.get("name", "Unit"))


static func set_registered_unit_equipment(host, equipped: bool, definition: String, field: String, copy_index: int) -> void:
	if host.updating or host.selected_entry_index < 0 or host.selected_entry_index >= host.draft.entries.size(): return
	var item: Dictionary = host.draft.entries[host.selected_entry_index]
	if str(item.unit_id) != definition or not host.SavedEquipment.supports_unit(definition): return
	if not host.Roster.set_unit_equipment(item, copy_index, field, equipped): return
	host.dirty = true
	host.save_error = ""
	host._preview_entry(item, host.preview_slot)
	host._render_sergeant_loadout_controls(copy_index)
	host._render_visual_slots()
	host._render_summary()
	if host.notice != null: host.notice.text = "Unit equipment saved for this copy. Saved-list matches apply it before Deployment."
