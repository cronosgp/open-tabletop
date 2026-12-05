extends RefCounted
## `_organize_workshop` extracted from scripts/army_builder_panel.gd; the host owns controls and state.

static func preview_request_current(host, ticket: int) -> bool:
	return host.is_inside_tree() and ticket == host.preview_generation

static func render_summary(host) -> void:
	if host.resume_draft_button != null: host.resume_draft_button.visible = host.dirty
	var totals: Variant = host.Roster.summary(host.draft)
	var outside := 0
	for item: Dictionary in host.draft.entries:
		if not host.source.supports_size(str(item.unit_id), int(item.models)): outside += int(item.copies)
	var legacy_training: bool = host.draft.get("pricing_source", "") == "starter-training-v1"
	host.catalog_boundary.visible = outside > 0 or legacy_training
	host.catalog_boundary.text = ("%d units use the historical training profile · preserved as a legacy draft" % host.draft.entries.size()) if legacy_training else ("%d units outside the consolidated catalog/compositions · preserved as a legacy draft" % outside)
	var models := 0
	for item: Dictionary in host.draft.entries: models += int(item.models) * int(item.copies)
	host.summary_label.text = "%d / %d pts • %d units • %d models" % [totals.points, host.draft.points_limit, totals.units, models]
	if host.points_meter != null:
		host.points_meter.max_value = maxi(1, int(host.draft.points_limit))
		host.points_meter.value = totals.points
		host.points_meter.tooltip_text = "Partial total" if totals.unknown > 0 else "%d points remaining" % totals.remaining
	if host.roster_empty != null: host.roster_empty.visible = host.draft.entries.is_empty()
	if host.notice != null: host.notice.visible = not host.notice.text.strip_edges().is_empty()
	if host.library_notice != null: host.library_notice.visible = not host.library_notice.text.strip_edges().is_empty()
	if totals.unknown > 0: host.summary_label.text += "\n%d unit(s) without confirmed costs; total is partial." % totals.unknown
	elif totals.remaining < 0: host.summary_label.text += "\nOver the limit by %d pts; you can save as a draft." % -totals.remaining
	else: host.summary_label.text += "\n%d pts remaining." % totals.remaining
	if host.draft.get("pricing_source", "") == "starter-training-v1": host.summary_label.text += "\nCosts use the pinned training pack."
	elif not host.source.catalog.is_empty() and not host.draft.catalog_digest.is_empty() and host.draft.catalog_digest != host.source.catalog.digest:
		host.summary_label.text += "\nCatalog changed: explicitly recalculate to update costs."
	if host.catalog_totals != null:
		host.catalog_totals.text = host.summary_label.text
		host.catalog_totals.visible = false
	host.summary_label.tooltip_text = host.summary_label.text
	host.summary_label.text = "\n".join(Array(host.summary_label.text.split("\n")).slice(0, 2))
	var blocked: String = host.store.error if not host.store.error.is_empty() else host.Roster.validate(host.draft)
	host.save_button.disabled = not blocked.is_empty()
	host.save_button.tooltip_text = blocked if not blocked.is_empty() else "Save this list locally. Saving does not establish full army legality."
	if not blocked.is_empty():
		host.save_status.text = "Cannot save · " + blocked
	elif not host.save_error.is_empty():
		host.save_status.text = "Save failed · retry when storage is available"
	else:
		host.save_status.text = "Unsaved changes" if host.dirty or host.draft.id.is_empty() else "✓ Saved locally"
	host.save_status.tooltip_text = host.save_error if not host.save_error.is_empty() else host.save_button.tooltip_text
	host.save_status.add_theme_color_override("font_color", Color("f0b46a") if host.save_button.disabled or not host.save_error.is_empty() else (Color("f2df83") if host.dirty or host.draft.id.is_empty() else Color("82d49c")))
	if host.legality_status != null:
		var legality_view: Variant = host.ArmyLegalityPresenter.summarize_draft(host.draft, {"legality_mode": "casual_legends"})
		host.legality_status.text = str(legality_view.get("status_text", ""))
		host.legality_status.tooltip_text = str(legality_view.get("tooltip", ""))
		host.legality_status.add_theme_color_override("font_color", legality_view.get("status_color", Color("82d49c")))
	host._refresh_addition_summary()

static func render_draft(host) -> void:
	host.save_error = ""
	host.updating = true
	host.name_input.text = host.draft.name
	host.edition_picker.select(host.Roster.EDITIONS.find(host.draft.edition))
	for index in range(host.category_picker.item_count):
		if host.category_picker.get_item_metadata(index) == host.draft.category: host.category_picker.select(index)
	host.points_limit.value = host.draft.points_limit
	host.points_limit.editable = host.draft.category == "custom"
	host.allies.button_pressed = host.draft.allow_allies
	host.notes.text = host.draft.notes
	host.entries.clear()
	for index in range(host.draft.entries.size()):
		var item: Dictionary = host.draft.entries[index]
		host._ensure_visual_slots(item)
		var entry_points: Variant = host.Roster.entry_cost(host.draft.entries, index)
		var enhancement_id := str(item.get("enhancement_id", ""))
		var enhancement_suffix: Variant = " • +%d pts: %s" % [host.Roster.enhancement_cost(enhancement_id), host._enhancement_name(enhancement_id)] if enhancement_id != "" else ""
		var source_suffix := " • " + str(item.source_scope) if str(item.get("source_scope", "")) != "" else ""
		var composition_label: Variant = host._composition_label(item)
		var composition_suffix: String = " • " + composition_label if not composition_label.is_empty() else ""
		var equipment_suffix: Variant = host._sergeant_loadout_summary(item)
		host.entries.add_item("%d× %s%s • %s • %s%s%s%s" % [item.copies, item.name, source_suffix, host._model_count_label(int(item.models)) if item.models > 0 else "composition pending", "%d pts" % int(entry_points) if entry_points != null else "cost pending", composition_suffix, enhancement_suffix, equipment_suffix])
		host.entries.set_item_tooltip(index, host.entries.get_item_text(index))
	host.updating = false
	host._fill_factions()
	host._render_summary()
	if host.selected_entry_index >= host.draft.entries.size(): host.selected_entry_index = -1
	if host.selected_entry_index < 0 and not host.draft.entries.is_empty(): host.selected_entry_index = 0
	if host.selected_entry_index >= 0:
		host.entries.select(host.selected_entry_index)
		host._select_entry(host.selected_entry_index)
	else:
		host._render_sergeant_loadout_controls(0)
		host._render_visual_slots()
		if host.miniature_preview != null: host._preview_entry({})
	host._render_saved_warlord_control()
	host._render_saved_leader_controls()

static func render_saved_warlord_control(host) -> void:
	if host.warlord_picker == null: return
	host.updating = true
	host.warlord_picker.clear()
	host.warlord_picker.add_item("Choose during Battle Readiness")
	host.warlord_picker.set_item_metadata(0, "")
	var chosen: Variant = str(host.draft.get("warlord_model_id", ""))
	var selected_index := 0
	for item: Dictionary in host.draft.get("entries", []):
		var role_name := str(item.get("role", "")).to_lower()
		if "character" not in role_name and "personagem" not in role_name: continue
		var item_faction: String = host.AllyRules.faction_for_definition(str(item.get("unit_id", "")), str(item.get("faction", host.draft.get("faction", ""))))
		if str(host.draft.get("edition", "")) == "11e" and host.AllyRules.prohibits_warlord(item_faction, str(host.draft.get("faction", ""))): continue
		var copy_ids: Variant = host.Roster.normalize_copy_instance_ids(item)
		for copy_index in range(int(item.get("copies", 0))):
			for model_index in range(int(item.get("models", 0))):
				var model_id: Variant = host.Roster.model_instance_id(item, copy_index, model_index)
				host.warlord_picker.add_item("%s · Unit %d · Model %d" % [str(item.get("name", "Character")), copy_index + 1, model_index + 1])
				var option_index: Variant = host.warlord_picker.item_count - 1
				host.warlord_picker.set_item_metadata(option_index, model_id)
				if model_id == chosen: selected_index = option_index
	host.warlord_picker.select(selected_index)
	host.warlord_picker.disabled = host.warlord_picker.item_count == 1
	host.updating = false
	if chosen.is_empty():
		host.warlord_status.text = "Choose in Battle Readiness."
	else:
		host.warlord_status.text = "Rules check eligibility before battle."

static func render_saved_leader_controls(host) -> void:
	if host.leader_source_picker == null or host.leader_target_picker == null: return
	var chosen_source: Variant = str(host.leader_source_picker.get_item_metadata(host.leader_source_picker.selected)) if host.leader_source_picker.selected >= 0 else ""
	var chosen_target: Variant = str(host.leader_target_picker.get_item_metadata(host.leader_target_picker.selected)) if host.leader_target_picker.selected >= 0 else ""
	host.updating = true
	host.leader_source_picker.clear()
	host.leader_target_picker.clear()
	host.leader_source_picker.add_item("Choose a Character or Support")
	host.leader_source_picker.set_item_metadata(0, "")
	host.leader_target_picker.add_item("Choose a bodyguard unit")
	host.leader_target_picker.set_item_metadata(0, "")
	var source_items: Array[Dictionary] = []
	var targets: Array[Dictionary] = []
	for item: Dictionary in host.draft.get("entries", []):
		var copy_ids: Variant = host.Roster.normalize_copy_instance_ids(item)
		for copy_index in range(int(item.get("copies", 0))):
			var copy_id := str(copy_ids[copy_index])
			if host._entry_can_be_attached(item):
				for model_index in range(int(item.get("models", 0))):
					source_items.append({"id": host.Roster.model_instance_id(item, copy_index, model_index), "copy_id": copy_id, "name": str(item.get("name", "Character")), "copy_index": copy_index, "model_index": model_index})
			targets.append({"id": copy_id, "name": str(item.get("name", "Unit")), "copy_index": copy_index})
	var source_selected_index := 0
	for candidate: Dictionary in source_items:
		host.leader_source_picker.add_item("%s · Unit %d · Model %d" % [candidate.name, int(candidate.copy_index) + 1, int(candidate.model_index) + 1])
		var option_index: Variant = host.leader_source_picker.item_count - 1
		host.leader_source_picker.set_item_metadata(option_index, candidate.id)
		if candidate.id == chosen_source: source_selected_index = option_index
	if source_selected_index == 0 and not source_items.is_empty(): source_selected_index = 1
	host.leader_source_picker.select(source_selected_index)
	var source_copy := ""
	if source_selected_index > 0:
		for candidate: Dictionary in source_items:
			if str(candidate.id) == str(host.leader_source_picker.get_item_metadata(source_selected_index)):
				source_copy = str(candidate.copy_id)
				break
	var target_selected_index := 0
	for candidate: Dictionary in targets:
		if str(candidate.id) == source_copy: continue
		host.leader_target_picker.add_item("%s · Unit %d" % [candidate.name, int(candidate.copy_index) + 1])
		var option_index: Variant = host.leader_target_picker.item_count - 1
		host.leader_target_picker.set_item_metadata(option_index, candidate.id)
		if str(candidate.id) == chosen_target: target_selected_index = option_index
	if target_selected_index == 0 and host.leader_target_picker.item_count > 1: target_selected_index = 1
	host.leader_target_picker.select(target_selected_index)
	host.leader_source_picker.disabled = host.leader_source_picker.item_count == 1
	host.leader_target_picker.disabled = host.leader_target_picker.item_count == 1
	host.leader_assignment_button.disabled = host.leader_source_picker.disabled or host.leader_target_picker.disabled
	host.leader_assignment_view.clear()
	var assignments: Variant = host.draft.get("leader_assignments", [])
	if assignments is Array:
		for assignment: Variant in assignments:
			if not assignment is Dictionary: continue
			var leader_label: Variant = host._formation_model_label(str(assignment.get("leader_model_id", "")))
			var target_label: Variant = host._formation_copy_label(str(assignment.get("target_copy_id", "")))
			host.leader_assignment_view.add_item("%s → %s" % [leader_label, target_label])
			host.leader_assignment_view.set_item_metadata(host.leader_assignment_view.item_count - 1, assignment.duplicate(true))
		if host.leader_assignment_view.item_count > 0: host.leader_assignment_view.select(0)
	host.leader_remove_button.disabled = host.leader_assignment_view.item_count == 0
	host.leader_assignment_status.text = "Match rules verify each assignment." if host.leader_assignment_view.item_count > 0 else "No assignments saved."
	host.updating = false

static func render_profiles(host) -> void:
	if host._find_saved_list(host.selected_saved_id).is_empty(): host.selected_saved_id = ""
	host.profile_picker.clear()
	for profile: Dictionary in host.store.data.profiles:
		host.profile_picker.add_item(profile.name)
		host.profile_picker.set_item_metadata(host.profile_picker.item_count - 1, profile.id)
		if profile.id == host.store.data.active: host.profile_picker.select(host.profile_picker.item_count - 1)
	host.saved_picker.clear()
	host.saved_lists_view.clear()
	var active: Dictionary = host.store.active()
	for list: Dictionary in active.get("lists", []):
		host.saved_picker.add_item("%s • %d/%d pts" % [list.name, host.Roster.summary(list).points, list.points_limit])
		host.saved_picker.set_item_metadata(host.saved_picker.item_count - 1, list.id)
		if list.id == host.draft.id: host.saved_picker.select(host.saved_picker.item_count - 1)
		var totals: Variant = host.Roster.summary(list)
		var models := 0
		for item: Dictionary in list.entries: models += int(item.models) * int(item.copies)
		var legacy := " · legacy draft" if list.get("pricing_source", "") == "starter-training-v1" else ""
		host.saved_lists_view.add_item("%s  ·  %s  ·  %d / %d pts  ·  %d units · %d models%s" % [list.name, list.faction, totals.points, int(list.points_limit), totals.units, models, legacy])
		host.saved_lists_view.set_item_tooltip(host.saved_lists_view.item_count - 1, host.saved_lists_view.get_item_text(host.saved_lists_view.item_count - 1))
		host.saved_lists_view.set_item_metadata(host.saved_lists_view.item_count - 1, list.id)
		if list.id == host.selected_saved_id: host.saved_lists_view.select(host.saved_lists_view.item_count - 1)
	if not host.selected_saved_id.is_empty(): host._show_saved_detail(host.selected_saved_id)
	elif host.saved_lists_view.item_count == 0:
		host.saved_list_detail.text = "No saved armies in %s yet. Create one to get started." % active.get("name", "this profile")
	else:
		host.saved_list_detail.text = "Select an army to inspect its roster and saved points."

static func sergeant_loadout_copy_selected(host, index: int) -> void:
	host._render_sergeant_loadout_controls(index)
	if host.selected_entry_index < 0 or host.selected_entry_index >= host.draft.entries.size(): return
	var item: Dictionary = host.draft.entries[host.selected_entry_index]
	host._preview_entry(item, index * maxi(1, int(item.get("models", 1))))
	host._render_visual_slots()

static func sergeant_loadout_summary(host, item: Dictionary) -> String:
	var unit_id := str(item.get("unit_id", ""))
	if unit_id.ends_with(":baal-predator"):
		var first_baal: Variant = host.Roster.model_equipment(item, 0, 0)
		for copy_index in range(1, int(item.get("copies", 0))):
			if host.Roster.model_equipment(item, copy_index, 0) != first_baal: return " · Equipment varies by unit"
		var primary := str({"twin-assault-cannon": "Twin Assault Cannon", "baal-flamestorm-cannon": "Baal Flamestorm Cannon"}.get(str(first_baal.get("baal_predator_primary_cannon", "twin-assault-cannon")), "Unresolved cannon"))
		var sponsons := str({"none": "no sponsons", "heavy-bolters": "two Heavy Bolters", "heavy-flamers": "two Heavy Flamers"}.get(str(first_baal.get("baal_predator_sponson_package", "none")), "unresolved sponsons"))
		var options: Array[String] = [primary, sponsons]
		if bool(first_baal.get("baal_predator_storm_bolter", false)): options.append("Storm Bolter")
		if bool(first_baal.get("baal_predator_hunter_killer_missile", false)): options.append("Hunter-killer Missile")
		return " · " + " · ".join(options)
	if unit_id.ends_with(":sanguinary-guard"):
		var first_loadouts: Variant = host.Roster.model_equipment_loadouts(item, 0)
		for copy_index in range(1, int(item.get("copies", 0))):
			if host.Roster.model_equipment_loadouts(item, copy_index) != first_loadouts: return " · Model equipment varies by unit"
		var inferno_models: Array[String] = []
		for model_index in range(first_loadouts.size()):
			if bool(first_loadouts[model_index].get("sanguinary_guard_inferno_pistol", false)): inferno_models.append(str(model_index + 1))
		return " · Inferno Pistol: models %s" % ", ".join(inferno_models) if not inferno_models.is_empty() else ""
	if unit_id.ends_with(":predator-destructor"):
		var first_destructor: Variant = host.Roster.model_equipment(item, 0, 0)
		for copy_index in range(1, int(item.get("copies", 0))):
			if host.Roster.model_equipment(item, copy_index, 0) != first_destructor: return " · Equipment varies by unit"
		var options: Array[String] = ["two Heavy Bolters" if bool(first_destructor.get("predator_destructor_heavy_bolters", false)) else "two Lascannons"]
		if bool(first_destructor.get("predator_destructor_storm_bolter", false)): options.append("Storm Bolter")
		if bool(first_destructor.get("predator_destructor_hunter_killer_missile", false)): options.append("Hunter-killer Missile")
		return " · " + " · ".join(options)
	if unit_id.ends_with(":predator-annihilator"):
		var first_annihilator: Variant = host.Roster.model_equipment(item, 0, 0)
		for copy_index in range(1, int(item.get("copies", 0))):
			if host.Roster.model_equipment(item, copy_index, 0) != first_annihilator: return " · Equipment varies by unit"
		var options: Array[String] = ["two Heavy Bolters" if bool(first_annihilator.get("predator_annihilator_heavy_bolters", false)) else "two Lascannons"]
		if bool(first_annihilator.get("predator_annihilator_storm_bolter", false)): options.append("Storm Bolter")
		if bool(first_annihilator.get("predator_annihilator_hunter_killer_missile", false)): options.append("Hunter-killer Missile")
		return " · " + " · ".join(options)
	if unit_id.ends_with(":" + host.NecronVehicleLoadouts.ANNIHILATION_BARGE) or unit_id.ends_with(":" + host.NecronVehicleLoadouts.MONOLITH):
		var vehicle_loadouts: Variant = host.Roster.necron_vehicle_loadouts(item, 0)
		for copy_index in range(1, int(item.get("copies", 0))):
			if host.Roster.necron_vehicle_loadouts(item, copy_index) != vehicle_loadouts: return " · Weapon choice varies by unit"
		var field: Variant = "necron_annihilation_barge_loadout" if unit_id.ends_with(":" + host.NecronVehicleLoadouts.ANNIHILATION_BARGE) else "necron_monolith_loadout"
		return " · " + host.NecronVehicleLoadouts.choice_label(unit_id, str(host.Roster.model_equipment(item, 0, 0).get(field, host.NecronVehicleLoadouts.default_choice(unit_id))))
	if unit_id.ends_with(":canoptek-tomb-crawlers"):
		var first_crawlers: Variant = host.Roster.canoptek_tomb_crawlers_loadouts(item, 0)
		for copy_index in range(1, int(item.get("copies", 0))):
			if host.Roster.canoptek_tomb_crawlers_loadouts(item, copy_index) != first_crawlers: return " · Model equipment varies by unit"
		var crawler_summary: Array[String] = []
		for model_index in range(first_crawlers.size()):
			var label_text: Variant = "Twin gauss reaper" if first_crawlers[model_index] == host.CanoptekTombCrawlers.GAUSS_REAPER else "Transdimensional isolator"
			crawler_summary.append("%d: %s" % [model_index + 1, label_text])
		return " · " + " / ".join(crawler_summary)
	if unit_id.ends_with(":canoptek-spyders"):
		var first_spyders: Variant = host.Roster.canoptek_spyders_loadouts(item, 0)
		for copy_index in range(1, int(item.get("copies", 0))):
			if host.Roster.canoptek_spyders_loadouts(item, copy_index) != first_spyders: return " · Model equipment varies by unit"
		var model_summaries: Array[String] = []
		for model_index in range(first_spyders.size()):
			var equipped: Array[String] = []
			for option: String in host.CanoptekSpyders.OPTIONS:
				if bool(first_spyders[model_index].get(host.CanoptekSpyders.equipment_field(option), false)):
					equipped.append(host.CanoptekSpyders.equipment_label(option))
			model_summaries.append("%d: %s" % [model_index + 1, ", ".join(equipped) if not equipped.is_empty() else "default"])
		return " · " + " / ".join(model_summaries)
	if unit_id.ends_with(":canoptek-macrocytes"):
		var first_macrocytes: Variant = host.Roster.canoptek_macrocytes_loadouts(item, 0)
		for copy_index in range(1, int(item.get("copies", 0))):
			if host.Roster.canoptek_macrocytes_loadouts(item, copy_index) != first_macrocytes: return " · Model equipment varies by unit"
		var macrocyte_counts: Dictionary = {}
		for loadout: String in first_macrocytes: macrocyte_counts[loadout] = int(macrocyte_counts.get(loadout, 0)) + 1
		var macrocyte_summary: Array[String] = []
		for loadout: String in host.CanoptekMacrocytes.LOADOUTS:
			if int(macrocyte_counts.get(loadout, 0)) > 0: macrocyte_summary.append("%d %s" % [int(macrocyte_counts[loadout]), host.CanoptekMacrocytes.loadout_label(loadout)])
		return " · " + " / ".join(macrocyte_summary)
	if unit_id.ends_with(":necron-warriors") or unit_id.ends_with(":immortals"):
		var first_loadouts: Variant = host.Roster.necron_warrior_loadouts(item, 0) if unit_id.ends_with(":necron-warriors") else host.Roster.immortal_loadouts(item, 0)
		for copy_index in range(1, int(item.get("copies", 0))):
			var current_loadouts: Variant = host.Roster.necron_warrior_loadouts(item, copy_index) if unit_id.ends_with(":necron-warriors") else host.Roster.immortal_loadouts(item, copy_index)
			if current_loadouts != first_loadouts: return " · Model equipment varies by unit"
		var selected_counts := {"gauss-flayer": 0, "gauss-reaper": 0} if unit_id.ends_with(":necron-warriors") else {"gauss-blaster": 0, "tesla-carbine": 0}
		for choice_id: String in first_loadouts:
			if selected_counts.has(choice_id): selected_counts[choice_id] += 1
		var names: Variant = host.Roster.NECRON_WARRIOR_WEAPONS if unit_id.ends_with(":necron-warriors") else host.Roster.IMMORTAL_WEAPONS
		var counts: Array[String] = []
		for choice_id: String in names:
			if int(selected_counts.get(choice_id, 0)) > 0: counts.append("%d %s" % [int(selected_counts[choice_id]), str(names[choice_id])])
		return " · " + " / ".join(counts)
	if unit_id.ends_with(":eliminator-squad"):
		var first_equipment: Variant = str(host.Roster.model_equipment(item, 0, 0).get("eliminator_sergeant_ranged", "sniper"))
		var first_troopers: Array = host.Roster.eliminator_trooper_loadouts(item)[0] if int(item.get("copies", 0)) > 0 else []
		for copy_index in range(1, int(item.get("copies", 0))):
			var current_equipment: Variant = str(host.Roster.model_equipment(item, copy_index, 0).get("eliminator_sergeant_ranged", "sniper"))
			if current_equipment != first_equipment or host.Roster.eliminator_trooper_loadouts(item)[copy_index] != first_troopers: return " · Model equipment varies by unit"
		var summary: Variant = " · Sergeant: %s" % str(host.Roster.ELIMINATOR_SERGEANT_WEAPONS.get(first_equipment, "Bolt Sniper Rifle"))
		if not first_troopers.is_empty():
			var troop_names: Array[String] = []
			for weapon_choice: Variant in first_troopers: troop_names.append(str(host.Roster.ELIMINATOR_SERGEANT_WEAPONS.get(str(weapon_choice), "Bolt Sniper Rifle")))
			summary += " · Troopers: " + ", ".join(troop_names)
		return summary
	if unit_id.ends_with(":outrider-squad"):
		var first_outrider: Variant = host.Roster.outrider_loadout(item, 0)
		for copy_index in range(1, int(item.get("copies", 0))):
			if host.Roster.outrider_loadout(item, copy_index) != first_outrider: return " · Model equipment varies by unit"
		var sergeant_melee := str(first_outrider.get("sergeant_melee_choice", "chainsword"))
		var melee_label: String = str({"chainsword": "Chainsword", "power-weapon": "Power Weapon", "thunder-hammer": "Thunder Hammer"}.get(sergeant_melee, "Unresolved weapon"))
		var plasma_models: Array[String] = []
		var plasma_choices: Array = first_outrider.get("plasma_pistol_choices", [])
		for model_index in range(plasma_choices.size()):
			if bool(plasma_choices[model_index]): plasma_models.append(str(model_index + 1))
		var summary := " · Sergeant: %s" % melee_label
		if not plasma_models.is_empty(): summary += " · Plasma Pistols: models " + ", ".join(plasma_models)
		return summary
	if unit_id.ends_with(":ravenwing-darkshroud"):
		var first_choice: Variant = host.Roster.ravenwing_darkshroud_loadout(item, 0)
		for copy_index in range(1, int(item.get("copies", 0))):
			if host.Roster.ravenwing_darkshroud_loadout(item, copy_index) != first_choice: return " · Weapon choice varies by unit"
		return " · " + str({"heavy-bolter": "Heavy Bolter", "assault-cannon": "Assault Cannon"}.get(first_choice, "Unresolved weapon"))
	if unit_id.ends_with(":land-speeder"):
		var first_choice: Variant = str(host.Roster.model_equipment(item, 0, 0).get("land_speeder_cannon", "onslaught"))
		for copy_index in range(1, int(item.get("copies", 0))):
			if str(host.Roster.model_equipment(item, copy_index, 0).get("land_speeder_cannon", "onslaught")) != first_choice: return " · Weapon choice varies by unit"
		return " · " + str({"onslaught": "Onslaught Gatling Cannon", "pyrecannon": "Pyrecannon"}.get(first_choice, "Unresolved weapon"))
	if unit_id.ends_with(":land-speeder-vengeance"):
		var first_choice: Variant = str(host.Roster.model_equipment(item, 0, 0).get("land_speeder_vengeance_cannon", "heavy-bolter"))
		for copy_index in range(1, int(item.get("copies", 0))):
			if str(host.Roster.model_equipment(item, copy_index, 0).get("land_speeder_vengeance_cannon", "heavy-bolter")) != first_choice: return " · Weapon choice varies by unit"
		return " · " + str({"heavy-bolter": "Heavy Bolter", "assault-cannon": "Assault Cannon"}.get(first_choice, "Unresolved weapon"))
	if unit_id.ends_with(":invader-atvs"):
		var first_loadouts: Variant = host.Roster.invader_atv_loadouts(item, 0)
		for copy_index in range(1, int(item.get("copies", 0))):
			if host.Roster.invader_atv_loadouts(item, copy_index) != first_loadouts: return " · Weapon choice varies by unit"
		var multi_melta_models: Array[String] = []
		for model_index in range(first_loadouts.size()):
			if first_loadouts[model_index]: multi_melta_models.append(str(model_index + 1))
		if multi_melta_models.is_empty(): return ""
		return " · Multi-melta: model %s (+%d pts)" % [", ".join(multi_melta_models), host.Roster.equipment_points_for_copy(item, 0)]
	if unit_id.ends_with(":scout-squad"):
		var first_loadout: Variant = host.Roster.scout_loadout(item, 0)
		for copy_index in range(1, int(item.get("copies", 0))):
			if host.Roster.scout_loadout(item, copy_index) != first_loadout: return " · Equipment varies by unit"
		var parts: Array[String] = []
		var sergeant: Variant = first_loadout[0]
		if str(sergeant.get("scout_gun", "boltgun")) != "boltgun" or str(sergeant.get("scout_sergeant_blade", "combat-knife")) != "combat-knife":
			var gun_name: String = str({"boltgun": "Boltgun", "shotgun": "Shotgun"}.get(str(sergeant.get("scout_gun", "boltgun")), "Unresolved gun"))
			var blade_name: String = "Chainsword" if str(sergeant.get("scout_sergeant_blade", "combat-knife")) == "chainsword" else "Combat Knife"
			parts.append("Sergeant %s + %s" % [gun_name, blade_name])
		var counts: Dictionary = {}
		var labels := {"shotgun": "Shotgun", "sniper-rifle": "Sniper Rifle", "heavy-bolter": "Heavy Bolter", "missile-launcher": "Missile Launcher"}
		for model_index in range(1, first_loadout.size()):
			var gun := str(first_loadout[model_index].get("scout_gun", "boltgun"))
			if gun != "boltgun": counts[gun] = int(counts.get(gun, 0)) + 1
		var gun_ids := counts.keys()
		gun_ids.sort()
		for gun_id: String in gun_ids: parts.append("%d %s" % [int(counts[gun_id]), str(labels.get(gun_id, gun_id))])
		return " · " + " · ".join(parts) if not parts.is_empty() else ""
	if unit_id.ends_with(":reiver-squad"):
		var first_loadout: Variant = host.Roster.unit_equipment(item, 0)
		for copy_index in range(1, int(item.get("copies", 0))):
			if host.Roster.unit_equipment(item, copy_index) != first_loadout: return " · Squad gear varies by unit"
		var gear: Array[String] = []
		if bool(first_loadout.get("reiver_grav_chutes", false)): gear.append("Grav-chutes")
		if bool(first_loadout.get("reiver_grapnel_launchers", false)): gear.append("Grapnel Launchers")
		return " · " + " + ".join(gear) if not gear.is_empty() else ""
	if unit_id.ends_with(":aggressor-squad"):
		var first_loadouts: Variant = host.Roster.aggressor_model_loadouts(item, 0)
		if first_loadouts.is_empty(): return ""
		for copy_index in range(1, int(item.get("copies", 0))):
			if host.Roster.aggressor_model_loadouts(item, copy_index) != first_loadouts: return " · Equipment varies by unit"
		var boltstorm_models: Array[String] = []
		for model_index in range(first_loadouts.size()):
			if first_loadouts[model_index]: boltstorm_models.append(str(model_index + 1))
		return " · Boltstorm/Fragstorm: models %s" % ", ".join(boltstorm_models) if not boltstorm_models.is_empty() else ""
	if unit_id.ends_with(":inceptor-squad"):
		var first_loadouts: Variant = host.Roster.inceptor_loadouts(item, 0)
		for copy_index in range(1, int(item.get("copies", 0))):
			if host.Roster.inceptor_loadouts(item, copy_index) != first_loadouts: return " · Model equipment varies by unit"
		var weapon_names := {"assault-bolters": "Assault Bolters", "plasma-exterminators": "Plasma Exterminators"}
		var loadout_summary: Array[String] = []
		for model_index in range(first_loadouts.size()):
			loadout_summary.append("%d: %s" % [model_index + 1, str(weapon_names.get(first_loadouts[model_index], "Unresolved weapon"))])
		return " · " + " / ".join(loadout_summary)
	if unit_id.ends_with(":hellblaster-squad"):
		var first_choice: Variant = str(host.Roster.model_equipment(item, 0, 0).get("hellblaster_sergeant_pistol", "bolt-pistol"))
		for copy_index in range(1, int(item.get("copies", 0))):
			if str(host.Roster.model_equipment(item, copy_index, 0).get("hellblaster_sergeant_pistol", "bolt-pistol")) != first_choice: return " · Sergeant pistol varies by unit"
		return " · Sergeant: Plasma Pistol" if first_choice == "plasma-pistol" else ""
	if unit_id.ends_with(":assault-intercessor-squad"):
		var first_loadout: Variant = host.Roster.assault_intercessor_sergeant_loadouts(item)[0]
		for copy_index in range(1, int(item.get("copies", 0))):
			if host.Roster.assault_intercessor_sergeant_loadouts(item)[copy_index] != first_loadout: return " · Sergeant equipment varies by unit"
		var pistol_name := str({"heavy-bolt-pistol": "Heavy Bolt Pistol", "hand-flamer": "Hand Flamer", "plasma-pistol": "Plasma Pistol"}.get(str(first_loadout.pistol_choice), "Unresolved pistol"))
		var melee_name := str({"chainsword": "Chainsword", "power-fist": "Power Fist", "power-weapon": "Power Weapon", "thunder-hammer": "Thunder Hammer"}.get(str(first_loadout.melee_choice), "Unresolved melee weapon"))
		if pistol_name == "Heavy Bolt Pistol" and melee_name == "Chainsword": return ""
		return " · Sergeant: %s + %s" % [pistol_name, melee_name]
	if unit_id.ends_with(":heavy-intercessor-squad"):
		var first_loadouts: Variant = host.Roster.heavy_intercessor_bolter_loadouts(item, 0)
		for copy_index in range(1, int(item.get("copies", 0))):
			if host.Roster.heavy_intercessor_bolter_loadouts(item, copy_index) != first_loadouts: return " · Heavy Bolter choices vary by unit"
		var equipped_models: Array[String] = []
		for model_index in range(1, first_loadouts.size()):
			if first_loadouts[model_index]: equipped_models.append(str(model_index + 1))
		return " · Heavy Bolter: models %s" % ", ".join(equipped_models) if not equipped_models.is_empty() else ""
	if not unit_id.ends_with(":intercessor-squad"): return ""
	var summary_parts: Array[String] = []
	var first_sergeant: Variant = host.Roster.intercessor_sergeant_loadout(item, 0)
	var first_launchers: Variant = host.Roster.intercessor_grenade_launcher_loadouts(item, 0)
	var same_equipment := true
	for copy_index in range(1, int(item.get("copies", 0))):
		if host.Roster.intercessor_sergeant_loadout(item, copy_index) != first_sergeant or host.Roster.intercessor_grenade_launcher_loadouts(item, copy_index) != first_launchers:
			same_equipment = false
			break
	if not same_equipment:
		summary_parts.append("Equipment varies by unit")
	else:
		if str(first_sergeant.rifle_choice) != "bolt-rifle" or str(first_sergeant.melee_choice) != "knives-and-fists":
			summary_parts.append("Sergeant: %s + %s" % [str(host.Roster.INTERCESSOR_RIFLE_CHOICES[first_sergeant.rifle_choice]), str(host.Roster.INTERCESSOR_MELEE_CHOICES[first_sergeant.melee_choice])])
		var launcher_count := 0
		for equipped: bool in first_launchers:
			if equipped: launcher_count += 1
		if launcher_count > 0: summary_parts.append("%d Grenade Launcher%s" % [launcher_count, "" if launcher_count == 1 else "s"])
	return " · " + " · ".join(summary_parts) if not summary_parts.is_empty() else ""

static func render_sergeant_loadout_controls(host, preferred_copy: int = -1) -> void:
	if host.sergeant_loadout_heading == null: return
	var visible: bool = host.selected_entry_index >= 0 and host.selected_entry_index < host.draft.entries.size()
	var item: Dictionary = host.draft.entries[host.selected_entry_index] if visible else {}
	var unit_id := str(item.get("unit_id", ""))
	var is_intercessor := unit_id.ends_with(":intercessor-squad")
	var is_assault_intercessor := unit_id.ends_with(":assault-intercessor-squad")
	var is_heavy_intercessor := unit_id.ends_with(":heavy-intercessor-squad")
	var is_inceptor := unit_id.ends_with(":inceptor-squad")
	var is_invader_atv := unit_id.ends_with(":invader-atvs")
	var is_reiver := unit_id.ends_with(":reiver-squad")
	var is_aggressor := unit_id.ends_with(":aggressor-squad")
	var is_scout := unit_id.ends_with(":scout-squad")
	var is_eliminator := unit_id.ends_with(":eliminator-squad")
	var is_outrider := unit_id.ends_with(":outrider-squad")
	var is_darkshroud := unit_id.ends_with(":ravenwing-darkshroud")
	var is_land_speeder := unit_id.ends_with(":land-speeder")
	var is_land_speeder_vengeance := unit_id.ends_with(":land-speeder-vengeance")
	var is_saved_equipment: Variant = host.SavedEquipment.supports(unit_id)
	var is_baal_predator := unit_id.ends_with(":baal-predator")
	var is_predator_destructor := unit_id.ends_with(":predator-destructor")
	var is_predator_annihilator := unit_id.ends_with(":predator-annihilator")
	var is_hellblaster := unit_id.ends_with(":hellblaster-squad")
	var is_necron_warriors := unit_id.ends_with(":necron-warriors")
	var is_immortals := unit_id.ends_with(":immortals")
	var is_canoptek_macrocytes := unit_id.ends_with(":canoptek-macrocytes")
	var is_canoptek_spyders := unit_id.ends_with(":canoptek-spyders")
	var is_canoptek_tomb_crawlers := unit_id.ends_with(":canoptek-tomb-crawlers")
	var is_necron_annihilation_barge: Variant = unit_id.ends_with(":" + host.NecronVehicleLoadouts.ANNIHILATION_BARGE)
	var is_necron_monolith: Variant = unit_id.ends_with(":" + host.NecronVehicleLoadouts.MONOLITH)
	visible = visible and (is_intercessor or is_assault_intercessor or is_heavy_intercessor or is_inceptor or is_invader_atv or is_reiver or is_aggressor or is_scout or is_eliminator or is_outrider or is_darkshroud or is_land_speeder or is_land_speeder_vengeance or is_saved_equipment or is_baal_predator or is_predator_destructor or is_predator_annihilator or is_hellblaster or is_necron_warriors or is_immortals or is_canoptek_macrocytes or is_canoptek_spyders or is_canoptek_tomb_crawlers or is_necron_annihilation_barge or is_necron_monolith) and int(item.get("models", 0)) > 0
	host.sergeant_loadout_heading.visible = visible
	host.sergeant_loadout_copy_picker.get_parent().visible = visible
	host.sergeant_rifle_picker.get_parent().visible = visible and (is_intercessor or is_assault_intercessor or is_eliminator or is_outrider or is_darkshroud or is_land_speeder or is_land_speeder_vengeance or is_hellblaster)
	host.sergeant_rifle_picker.visible = visible and (is_intercessor or is_assault_intercessor or is_eliminator or is_outrider or is_darkshroud or is_land_speeder or is_land_speeder_vengeance or is_hellblaster)
	host.sergeant_rifle_picker.disabled = false
	host.sergeant_rifle_picker.tooltip_text = "Choose the Sergeant's source-listed weapon replacement."
	host.sergeant_rifle_picker.get_parent().visible = visible and (is_intercessor or is_assault_intercessor or is_eliminator or is_outrider or is_darkshroud or is_land_speeder or is_land_speeder_vengeance or is_hellblaster)
	host.sergeant_melee_picker.get_parent().visible = visible and (is_intercessor or is_assault_intercessor)
	host.sergeant_melee_picker.visible = visible and (is_intercessor or is_assault_intercessor)
	host.per_model_equipment_controls.visible = visible and (is_intercessor or is_heavy_intercessor or is_inceptor or is_invader_atv or is_reiver or is_aggressor or is_scout or is_eliminator or is_outrider or is_darkshroud or is_land_speeder or is_land_speeder_vengeance or is_saved_equipment or is_baal_predator or is_predator_destructor or is_predator_annihilator or is_necron_warriors or is_immortals or is_canoptek_macrocytes or is_canoptek_spyders or is_canoptek_tomb_crawlers or is_necron_annihilation_barge or is_necron_monolith)
	if not visible: return
	if is_saved_equipment and not host.SavedEquipment.is_model_scoped(unit_id): host.sergeant_loadout_heading.text = str(item.get("name", "Unit")).to_upper() + " EQUIPMENT"
	elif host.SavedEquipment.is_model_scoped(unit_id): host.sergeant_loadout_heading.text = str(item.get("name", "Unit")).to_upper() + " MODEL EQUIPMENT"
	elif is_intercessor: host.sergeant_loadout_heading.text = "INTERCESSOR EQUIPMENT"
	elif is_assault_intercessor: host.sergeant_loadout_heading.text = "ASSAULT INTERCESSOR SERGEANT EQUIPMENT"
	elif is_heavy_intercessor: host.sergeant_loadout_heading.text = "HEAVY INTERCESSOR MODEL EQUIPMENT"
	elif is_inceptor: host.sergeant_loadout_heading.text = "INCEPTOR MODEL EQUIPMENT"
	elif is_invader_atv: host.sergeant_loadout_heading.text = "INVADER ATV MODEL EQUIPMENT"
	elif is_reiver: host.sergeant_loadout_heading.text = "REIVER SQUAD GEAR"
	elif is_aggressor: host.sergeant_loadout_heading.text = "AGGRESSOR MODEL EQUIPMENT"
	elif is_scout: host.sergeant_loadout_heading.text = "SCOUT SQUAD MODEL EQUIPMENT"
	elif is_eliminator: host.sergeant_loadout_heading.text = "ELIMINATOR MODEL EQUIPMENT"
	elif is_outrider: host.sergeant_loadout_heading.text = "OUTRIDER MODEL EQUIPMENT"
	elif is_darkshroud: host.sergeant_loadout_heading.text = "RAVENWING DARKSHROUD WEAPON"
	elif is_land_speeder: host.sergeant_loadout_heading.text = "LAND SPEEDER CANNON"
	elif is_land_speeder_vengeance: host.sergeant_loadout_heading.text = "LAND SPEEDER VENGEANCE CANNON"
	elif is_baal_predator: host.sergeant_loadout_heading.text = "BAAL PREDATOR EQUIPMENT"
	elif is_predator_destructor: host.sergeant_loadout_heading.text = "PREDATOR DESTRUCTOR EQUIPMENT"
	elif is_predator_annihilator: host.sergeant_loadout_heading.text = "PREDATOR ANNIHILATOR EQUIPMENT"
	elif is_hellblaster: host.sergeant_loadout_heading.text = "HELLBLASTER SERGEANT PISTOL"
	elif is_necron_warriors: host.sergeant_loadout_heading.text = "NECRON WARRIOR MODEL EQUIPMENT"
	elif is_immortals: host.sergeant_loadout_heading.text = "IMMORTAL MODEL EQUIPMENT"
	elif is_canoptek_macrocytes: host.sergeant_loadout_heading.text = "CANOPTEK MACROCYTES MODEL EQUIPMENT"
	elif is_canoptek_spyders: host.sergeant_loadout_heading.text = "CANOPTEK SPYDERS MODEL EQUIPMENT"
	elif is_canoptek_tomb_crawlers: host.sergeant_loadout_heading.text = "CANOPTEK TOMB CRAWLERS MODEL EQUIPMENT"
	elif is_necron_annihilation_barge: host.sergeant_loadout_heading.text = "ANNIHILATION BARGE WEAPON"
	else: host.sergeant_loadout_heading.text = "MONOLITH WEAPONS"
	var wanted_copy: Variant = preferred_copy if preferred_copy >= 0 else maxi(0, host.sergeant_loadout_copy_picker.selected)
	host.sergeant_loadout_copy_picker.clear()
	for copy_index in range(int(item.get("copies", 0))):
		host.sergeant_loadout_copy_picker.add_item("Unit %d equipment" % (copy_index + 1))
		host.sergeant_loadout_copy_picker.set_item_metadata(copy_index, copy_index)
	var copy_index := clampi(wanted_copy, 0, maxi(0, int(item.get("copies", 0)) - 1))
	host.sergeant_loadout_copy_picker.select(copy_index)
	var old_rows: Variant = host.per_model_equipment_controls.get_children().duplicate()
	for old_row: Node in old_rows:
		host.per_model_equipment_controls.remove_child(old_row)
		old_row.queue_free()
	if is_saved_equipment:
		host.sergeant_rifle_picker.get_parent().visible = false
		for descriptor: Dictionary in host.SavedEquipment.unit_controls(unit_id):
			var checkbox := CheckBox.new()
			checkbox.text = str(descriptor.label)
			checkbox.tooltip_text = "Saved once for this unit copy; using the ability remains a match decision."
			checkbox.button_pressed = bool(host.Roster.unit_equipment(item, copy_index).get(descriptor.field, false))
			host.per_model_equipment_controls.add_child(checkbox)
			checkbox.toggled.connect(host._set_registered_unit_equipment.bind(unit_id, str(descriptor.field), copy_index))
		var model_limit: Variant = int(item.get("models", 0)) if host.SavedEquipment.is_model_scoped(unit_id) else 1
		for model_index in range(model_limit):
			var equipment: Variant = host.Roster.model_equipment(item, copy_index, model_index)
			var controls_parent: Node = host.per_model_equipment_controls
			var descriptors: Variant = host.SavedEquipment.controls_for_model(unit_id, model_index, int(item.models))
			if host.SavedEquipment.uses_stacked_model_controls(unit_id):
				var model_card := VBoxContainer.new()
				model_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				host.per_model_equipment_controls.add_child(model_card)
				var model_heading: Variant = host.label(host.SavedEquipment.model_label(unit_id, int(item.models), model_index), model_card)
				model_heading.add_theme_font_size_override("font_size", 15)
				model_heading.add_theme_color_override("font_color", Color("e8bc62"))
				var model_fields := GridContainer.new()
				model_fields.columns = mini(2, maxi(1, descriptors.size()))
				model_fields.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				model_fields.add_theme_constant_override("h_separation", 12)
				model_fields.add_theme_constant_override("v_separation", 6)
				model_card.add_child(model_fields)
				controls_parent = model_fields
				for descriptor: Dictionary in descriptors:
					var field_stack := VBoxContainer.new()
					field_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					controls_parent.add_child(field_stack)
					if descriptors.size() > 1:
						var field_label: Variant = host.label(str(descriptor.label), field_stack)
						field_label.add_theme_font_size_override("font_size", 13)
					var picker := OptionButton.new()
					picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					picker.fit_to_longest_item = false
					picker.tooltip_text = str(descriptor.label)
					for choice: Dictionary in descriptor.choices:
						picker.add_item(str(choice.label))
						picker.set_item_metadata(picker.item_count - 1, choice.id)
					host._select_equipment_choice(picker, str(equipment.get(descriptor.field, "")))
					picker.disabled = picker.item_count <= 1
					field_stack.add_child(picker)
					picker.item_selected.connect(host._set_registered_equipment.bind(unit_id, str(descriptor.field), copy_index, picker, model_index))
				continue
			if host.SavedEquipment.is_model_scoped(unit_id):
				var model_row := HBoxContainer.new()
				model_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				host.per_model_equipment_controls.add_child(model_row)
				controls_parent = model_row
				var model_name := Label.new()
				model_name.text = host.SavedEquipment.model_label(unit_id, int(item.models), model_index)
				model_name.custom_minimum_size.x = 132
				model_row.add_child(model_name)
			for descriptor: Dictionary in descriptors:
				var field_label := Label.new()
				field_label.text = str(descriptor.label)
				controls_parent.add_child(field_label)
				var picker := OptionButton.new()
				picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				picker.fit_to_longest_item = false
				picker.tooltip_text = str(descriptor.label)
				for choice: Dictionary in descriptor.choices:
					picker.add_item(str(choice.label))
					picker.set_item_metadata(picker.item_count - 1, choice.id)
				host._select_equipment_choice(picker, str(equipment.get(descriptor.field, "")))
				picker.disabled = picker.item_count <= 1
				controls_parent.add_child(picker)
				picker.item_selected.connect(host._set_registered_equipment.bind(unit_id, str(descriptor.field), copy_index, picker, model_index))
	elif is_baal_predator:
		host.sergeant_rifle_picker.get_parent().visible = false
		var baal_equipment: Variant = host.Roster.model_equipment(item, copy_index, 0)
		for choice_row: Dictionary in [
			{"label": "Primary cannon", "field": "baal_predator_primary_cannon", "options": host.BAAL_PREDATOR_PRIMARY_OPTIONS},
			{"label": "Sponson package", "field": "baal_predator_sponson_package", "options": host.BAAL_PREDATOR_SPONSON_OPTIONS}
		]:
			var row := HBoxContainer.new()
			row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			host.per_model_equipment_controls.add_child(row)
			host.label(str(choice_row.label), row)
			var picker := OptionButton.new()
			picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			picker.tooltip_text = "Choose a source-listed option from the verified local Baal Predator datasheet."
			row.add_child(picker)
			for option: Dictionary in choice_row.options:
				picker.add_item(str(option.label))
				picker.set_item_metadata(picker.item_count - 1, str(option.id))
			host._select_equipment_choice(picker, str(baal_equipment.get(str(choice_row.field), "")))
			picker.item_selected.connect(host._set_baal_predator_picker.bind(str(choice_row.field), picker))
		for optional_weapon: Dictionary in [
			{"field": "baal_predator_storm_bolter", "label": "Storm Bolter"},
			{"field": "baal_predator_hunter_killer_missile", "label": "Hunter-killer Missile"}
		]:
			var checkbox := CheckBox.new()
			checkbox.text = str(optional_weapon.label)
			checkbox.tooltip_text = "Save this source-listed optional weapon on this Baal Predator copy. Army cost follows the local current-reference profile."
			checkbox.button_pressed = bool(baal_equipment.get(str(optional_weapon.field), false))
			host.per_model_equipment_controls.add_child(checkbox)
			checkbox.toggled.connect(host._set_baal_predator_optional_weapon.bind(str(optional_weapon.field)))
	elif is_predator_destructor or is_predator_annihilator:
		host.sergeant_rifle_picker.get_parent().visible = false
		var identity := "predator-destructor" if is_predator_destructor else "predator-annihilator"
		host._render_predator_equipment(item, copy_index, identity)
	elif is_hellblaster:
		host.sergeant_rifle_picker.clear()
		host.sergeant_rifle_picker.tooltip_text = "Choose the Hellblaster Sergeant's source-listed, free Bolt Pistol replacement."
		for option: Dictionary in [{"id": "bolt-pistol", "label": "Bolt Pistol"}, {"id": "plasma-pistol", "label": "Plasma Pistol"}]:
			host.sergeant_rifle_picker.add_item(str(option.label))
			host.sergeant_rifle_picker.set_item_metadata(host.sergeant_rifle_picker.item_count - 1, str(option.id))
		var equipment: Variant = host.Roster.model_equipment(item, copy_index, 0)
		host._select_equipment_choice(host.sergeant_rifle_picker, str(equipment.get("hellblaster_sergeant_pistol", "bolt-pistol")))
		host.sergeant_melee_picker.get_parent().visible = false
	elif is_scout:
		host.sergeant_rifle_picker.get_parent().visible = false
		host.sergeant_melee_picker.get_parent().visible = false
		var helper := Label.new()
		helper.text = "One Sniper Rifle and one Heavy Bolter or Missile Launcher per five models. The Sergeant may take a Shotgun and Chainsword."
		helper.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		host.per_model_equipment_controls.add_child(helper)
		var gun_labels := {"boltgun": "Boltgun", "shotgun": "Shotgun", "sniper-rifle": "Sniper Rifle", "heavy-bolter": "Heavy Bolter", "missile-launcher": "Missile Launcher"}
		for model_index in range(int(item.get("models", 0))):
			var equipment: Variant = host.Roster.model_equipment(item, copy_index, model_index)
			var gun_row := HBoxContainer.new()
			gun_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			host.per_model_equipment_controls.add_child(gun_row)
			host.label("Sergeant ranged" if model_index == 0 else "Scout %d" % (model_index + 1), gun_row)
			var gun_picker := OptionButton.new()
			gun_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			gun_picker.tooltip_text = "Choose this model's source-listed Scout weapon. Specialist limits are checked for this unit copy."
			gun_row.add_child(gun_picker)
			for gun: String in host.Roster.scout_gun_options(item, copy_index, model_index):
				gun_picker.add_item(str(gun_labels.get(gun, gun)))
				gun_picker.set_item_metadata(gun_picker.item_count - 1, gun)
			host._select_equipment_choice(gun_picker, str(equipment.get("scout_gun", "boltgun")))
			gun_picker.item_selected.connect(host._set_scout_gun_from_controls.bind(model_index, gun_picker))
			if model_index == 0:
				var blade_row := HBoxContainer.new()
				blade_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				host.per_model_equipment_controls.add_child(blade_row)
				host.label("Sergeant melee", blade_row)
				var blade_picker := OptionButton.new()
				blade_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				blade_picker.tooltip_text = "Choose the Scout Sergeant's source-listed Combat Knife replacement."
				blade_row.add_child(blade_picker)
				for option: Dictionary in [{"id": "combat-knife", "label": "Combat Knife"}, {"id": "chainsword", "label": "Chainsword"}]:
					blade_picker.add_item(str(option.label))
					blade_picker.set_item_metadata(blade_picker.item_count - 1, str(option.id))
				host._select_equipment_choice(blade_picker, str(equipment.get("scout_sergeant_blade", "combat-knife")))
				blade_picker.item_selected.connect(host._set_scout_blade_from_controls.bind(blade_picker))
	elif is_reiver:
		host.sergeant_rifle_picker.get_parent().visible = false
		host.label("These two source-listed options apply to the whole squad.", host.per_model_equipment_controls)
		var loadout: Variant = host.Roster.unit_equipment(item, copy_index)
		for option: Dictionary in [{"field": "reiver_grav_chutes", "label": "Grav-chutes"}, {"field": "reiver_grapnel_launchers", "label": "Grapnel Launchers"}]:
			var checkbox := CheckBox.new()
			checkbox.text = str(option.label)
			checkbox.tooltip_text = "Saved for this Reiver Squad copy. Saved-list matches apply it before Deployment."
			checkbox.button_pressed = bool(loadout.get(str(option.field), false))
			host.per_model_equipment_controls.add_child(checkbox)
			checkbox.toggled.connect(host._set_reiver_equipment_from_controls.bind(str(option.field)))
	elif is_aggressor:
		host.sergeant_rifle_picker.get_parent().visible = false
		host.sergeant_melee_picker.get_parent().visible = false
		host.label("Each model may replace its Flamestorm Gauntlets with both source-listed Boltstorm weapons.", host.per_model_equipment_controls)
		for model_index in range(int(item.get("models", 0))):
			var checkbox := CheckBox.new()
			checkbox.text = "%s %d · Auto Boltstorm Gauntlets + Fragstorm Grenade Launcher" % ["Sergeant" if model_index == 0 else "Aggressor", model_index + 1]
			checkbox.tooltip_text = "Save this miniature's source-listed package for the selected Aggressor unit. Saved-list matches apply it before Deployment."
			checkbox.button_pressed = bool(host.Roster.model_equipment(item, copy_index, model_index).get("aggressor_boltstorm", false))
			host.per_model_equipment_controls.add_child(checkbox)
			checkbox.toggled.connect(host._set_aggressor_boltstorm_from_controls.bind(model_index))
	elif is_assault_intercessor:
		host.sergeant_rifle_picker.clear()
		host.sergeant_rifle_picker.tooltip_text = "Choose the Assault Intercessor Sergeant's source-listed Heavy Bolt Pistol replacement."
		for option: Dictionary in [{"id": "heavy-bolt-pistol", "label": "Heavy Bolt Pistol"}, {"id": "hand-flamer", "label": "Hand Flamer"}, {"id": "plasma-pistol", "label": "Plasma Pistol"}]:
			host.sergeant_rifle_picker.add_item(str(option.label))
			host.sergeant_rifle_picker.set_item_metadata(host.sergeant_rifle_picker.item_count - 1, str(option.id))
		host.sergeant_melee_picker.clear()
		host.sergeant_melee_picker.tooltip_text = "Choose the Assault Intercessor Sergeant's source-listed Chainsword replacement."
		for option: Dictionary in [{"id": "chainsword", "label": "Chainsword"}, {"id": "power-fist", "label": "Power Fist"}, {"id": "power-weapon", "label": "Power Weapon"}, {"id": "thunder-hammer", "label": "Thunder Hammer"}]:
			host.sergeant_melee_picker.add_item(str(option.label))
			host.sergeant_melee_picker.set_item_metadata(host.sergeant_melee_picker.item_count - 1, str(option.id))
		var equipment: Variant = host.Roster.model_equipment(item, copy_index, 0)
		host._select_equipment_choice(host.sergeant_rifle_picker, str(equipment.get("assault_intercessor_sergeant_pistol", "heavy-bolt-pistol")))
		host._select_equipment_choice(host.sergeant_melee_picker, str(equipment.get("assault_intercessor_sergeant_melee", "chainsword")))
	elif is_heavy_intercessor:
		host.sergeant_rifle_picker.get_parent().visible = false
		var loadouts: Variant = host.Roster.heavy_intercessor_bolter_loadouts(item, copy_index)
		var equipped_count := 0
		for equipped: bool in loadouts:
			if equipped: equipped_count += 1
		var limit := int(int(item.get("models", 0)) / 5.0)
		var helper := Label.new()
		helper.text = "One non-Sergeant per five models may replace its Heavy Bolt Rifle with a Heavy Bolter. %d/%d equipped." % [equipped_count, limit]
		helper.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		host.per_model_equipment_controls.add_child(helper)
		for model_index in range(1, int(item.get("models", 0))):
			var checkbox := CheckBox.new()
			checkbox.text = "Heavy Intercessor %d · Heavy Bolter" % (model_index + 1)
			checkbox.tooltip_text = "Save whether this model replaces its Heavy Bolt Rifle with a Heavy Bolter. One model per five starting models."
			checkbox.button_pressed = loadouts[model_index]
			checkbox.disabled = not checkbox.button_pressed and equipped_count >= limit
			if checkbox.disabled: checkbox.tooltip_text = "This unit has reached its Heavy Bolter limit. Remove a checked choice before choosing another model."
			host.per_model_equipment_controls.add_child(checkbox)
			checkbox.toggled.connect(host._set_heavy_intercessor_bolter_from_controls.bind(model_index))
	elif is_inceptor:
		host.sergeant_rifle_picker.get_parent().visible = false
		for model_index in range(int(item.get("models", 0))):
			var equipment_row := HBoxContainer.new()
			equipment_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			host.per_model_equipment_controls.add_child(equipment_row)
			host.label("Inceptor %d%s" % [model_index + 1, " · Sergeant" if model_index == 0 else ""], equipment_row)
			var picker := OptionButton.new()
			picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			picker.tooltip_text = "Choose this model's source-listed Assault Bolters or Plasma Exterminators."
			equipment_row.add_child(picker)
			for option: Dictionary in [{"id": "assault-bolters", "label": "Assault Bolters"}, {"id": "plasma-exterminators", "label": "Plasma Exterminators"}]:
				picker.add_item(str(option.label))
				picker.set_item_metadata(picker.item_count - 1, str(option.id))
			var equipment: Variant = host.Roster.model_equipment(item, copy_index, model_index)
			host._select_equipment_choice(picker, str(equipment.get("inceptor_weapon", "assault-bolters")))
			picker.item_selected.connect(host._set_inceptor_weapon_from_controls.bind(model_index, picker))
	elif is_invader_atv:
		host.sergeant_rifle_picker.get_parent().visible = false
		for model_index in range(int(item.get("models", 0))):
			var checkbox := CheckBox.new()
			checkbox.text = "Invader ATV %d · Multi-melta (+5 points)" % (model_index + 1)
			checkbox.tooltip_text = "Replace this model's Onslaught Gatling Cannon with a Multi-melta. The source costs 5 points for each equipped model."
			checkbox.button_pressed = bool(host.Roster.model_equipment(item, copy_index, model_index).get("invader_atv_multi_melta", false))
			host.per_model_equipment_controls.add_child(checkbox)
			checkbox.toggled.connect(host._set_invader_atv_multi_melta_from_controls.bind(model_index))
	elif is_land_speeder_vengeance:
		host.sergeant_rifle_picker.clear()
		host.sergeant_rifle_picker.tooltip_text = "Choose the Land Speeder Vengeance's source-listed Heavy Bolter replacement."
		for option: Dictionary in [{"id": "heavy-bolter", "label": "Heavy Bolter"}, {"id": "assault-cannon", "label": "Assault Cannon"}]:
			host.sergeant_rifle_picker.add_item(str(option.label))
			host.sergeant_rifle_picker.set_item_metadata(host.sergeant_rifle_picker.item_count - 1, str(option.id))
		var equipment: Variant = host.Roster.model_equipment(item, copy_index, 0)
		host._select_equipment_choice(host.sergeant_rifle_picker, str(equipment.get("land_speeder_vengeance_cannon", "heavy-bolter")))
		host.sergeant_melee_picker.get_parent().visible = false
	elif is_land_speeder:
		host.sergeant_rifle_picker.clear()
		host.sergeant_rifle_picker.tooltip_text = "Choose the Land Speeder's source-listed Onslaught Gatling Cannon replacement."
		for option: Dictionary in [{"id": "onslaught", "label": "Onslaught Gatling Cannon"}, {"id": "pyrecannon", "label": "Pyrecannon"}]:
			host.sergeant_rifle_picker.add_item(str(option.label))
			host.sergeant_rifle_picker.set_item_metadata(host.sergeant_rifle_picker.item_count - 1, str(option.id))
		var equipment: Variant = host.Roster.model_equipment(item, copy_index, 0)
		host._select_equipment_choice(host.sergeant_rifle_picker, str(equipment.get("land_speeder_cannon", "onslaught")))
		host.sergeant_melee_picker.get_parent().visible = false
	elif is_darkshroud:
		host.sergeant_rifle_picker.clear()
		host.sergeant_rifle_picker.tooltip_text = "Choose the source-listed Heavy Bolter replacement for this Darkshroud copy."
		for option: Dictionary in [{"id": "heavy-bolter", "label": "Heavy Bolter"}, {"id": "assault-cannon", "label": "Assault Cannon"}]:
			host.sergeant_rifle_picker.add_item(str(option.label))
			host.sergeant_rifle_picker.set_item_metadata(host.sergeant_rifle_picker.item_count - 1, str(option.id))
		host._select_equipment_choice(host.sergeant_rifle_picker, host.Roster.ravenwing_darkshroud_loadout(item, copy_index))
		host.sergeant_melee_picker.get_parent().visible = false
	elif is_outrider:
		host.sergeant_rifle_picker.clear()
		host.sergeant_rifle_picker.tooltip_text = "Choose the Outrider Sergeant's source-listed Chainsword replacement."
		for option: Dictionary in [{"id": "chainsword", "label": "Chainsword"}, {"id": "power-weapon", "label": "Power Weapon"}, {"id": "thunder-hammer", "label": "Thunder Hammer"}]:
			host.sergeant_rifle_picker.add_item(str(option.label))
			host.sergeant_rifle_picker.set_item_metadata(host.sergeant_rifle_picker.item_count - 1, str(option.id))
		var sergeant_equipment: Variant = host.Roster.model_equipment(item, copy_index, 0)
		host._select_equipment_choice(host.sergeant_rifle_picker, str(sergeant_equipment.get("outrider_sergeant_melee", "chainsword")))
		var plasma_count := 0
		for model_index in range(int(item.get("models", 0))):
			if bool(host.Roster.model_equipment(item, copy_index, model_index).get("outrider_plasma_pistol", false)): plasma_count += 1
		var plasma_limit := int(int(item.get("models", 0)) / 3.0)
		var helper := Label.new()
		helper.text = "Any model may replace its Heavy Bolt Pistol with a Plasma Pistol. Limit: one per three models. %d/%d equipped." % [plasma_count, plasma_limit]
		helper.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		host.per_model_equipment_controls.add_child(helper)
		for model_index in range(int(item.get("models", 0))):
			var checkbox := CheckBox.new()
			checkbox.text = "Outrider %d%s · Plasma Pistol" % [model_index + 1, " · Sergeant" if model_index == 0 else ""]
			checkbox.tooltip_text = "Save whether this model replaces its Heavy Bolt Pistol with a Plasma Pistol. One per three starting models."
			checkbox.button_pressed = bool(host.Roster.model_equipment(item, copy_index, model_index).get("outrider_plasma_pistol", false))
			checkbox.disabled = not checkbox.button_pressed and plasma_count >= plasma_limit
			if checkbox.disabled: checkbox.tooltip_text = "This unit has reached its Plasma Pistol limit. Remove a checked choice before choosing another model."
			host.per_model_equipment_controls.add_child(checkbox)
			checkbox.toggled.connect(host._set_outrider_plasma_pistol_from_controls.bind(model_index))
		host.sergeant_melee_picker.get_parent().visible = false
	elif is_eliminator:
		host.sergeant_rifle_picker.clear()
		host.sergeant_rifle_picker.tooltip_text = "Choose the Eliminator Sergeant's ranged weapon from the current local datasheet options."
		for option: Dictionary in host.ELIMINATOR_SERGEANT_OPTIONS:
			host.sergeant_rifle_picker.add_item(str(option.label))
			host.sergeant_rifle_picker.set_item_metadata(host.sergeant_rifle_picker.item_count - 1, str(option.id))
		var equipment: Variant = host.Roster.model_equipment(item, copy_index, 0)
		host._select_equipment_choice(host.sergeant_rifle_picker, str(equipment.get("eliminator_sergeant_ranged", "sniper")))
		for model_index in range(1, int(item.get("models", 0))):
			var equipment_row := HBoxContainer.new()
			equipment_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			host.per_model_equipment_controls.add_child(equipment_row)
			host.label("Eliminator %d" % model_index, equipment_row)
			var picker := OptionButton.new()
			picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			picker.tooltip_text = "Choose this miniature's ranged weapon from the current local datasheet options."
			equipment_row.add_child(picker)
			for option: Dictionary in host.ELIMINATOR_TROOPER_OPTIONS:
				picker.add_item(str(option.label))
				picker.set_item_metadata(picker.item_count - 1, str(option.id))
			var trooper_equipment: Variant = host.Roster.model_equipment(item, copy_index, model_index)
			host._select_equipment_choice(picker, str(trooper_equipment.get("eliminator_trooper_ranged", "sniper")))
			picker.item_selected.connect(host._set_eliminator_trooper_from_controls.bind(model_index, picker))
	elif is_necron_warriors or is_immortals:
		var options: Array = host.NECRON_WARRIOR_OPTIONS if is_necron_warriors else host.IMMORTAL_OPTIONS
		var role_name := "Necron Warrior" if is_necron_warriors else "Immortal"
		var default_weapon := "gauss-flayer" if is_necron_warriors else "gauss-blaster"
		host.sergeant_rifle_picker.get_parent().visible = false
		for model_index in range(int(item.get("models", 0))):
			var equipment_row := HBoxContainer.new()
			equipment_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			host.per_model_equipment_controls.add_child(equipment_row)
			host.label("%s %d" % [role_name, model_index + 1], equipment_row)
			var picker := OptionButton.new()
			picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			picker.tooltip_text = "Choose this model's source-listed ranged weapon from the local Necrons App v1.2 profile."
			equipment_row.add_child(picker)
			for option: Dictionary in options:
				picker.add_item(str(option.label))
				picker.set_item_metadata(picker.item_count - 1, str(option.id))
			var equipment: Variant = host.Roster.model_equipment(item, copy_index, model_index)
			host._select_equipment_choice(picker, str(equipment.get("necron_ranged_weapon", default_weapon)))
			picker.item_selected.connect(host._set_necron_model_weapon_from_controls.bind(model_index, picker, is_necron_warriors))
	elif is_canoptek_macrocytes:
		host.sergeant_rifle_picker.get_parent().visible = false
		for model_index in range(int(item.get("models", 0))):
			var equipment_row := HBoxContainer.new()
			equipment_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			host.per_model_equipment_controls.add_child(equipment_row)
			host.label("Canoptek Macrocyte %d" % (model_index + 1), equipment_row)
			var picker := OptionButton.new()
			picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			picker.tooltip_text = "Choose this model's source-listed equipment from the local Necrons App v1.2 profile. Specialist model limits are admission-checked."
			equipment_row.add_child(picker)
			for option: Dictionary in host.CANOPTEK_MACROCYTE_OPTIONS:
				picker.add_item(str(option.label))
				picker.set_item_metadata(picker.item_count - 1, str(option.id))
			var equipment: Variant = host.Roster.model_equipment(item, copy_index, model_index)
			host._select_equipment_choice(picker, str(equipment.get("canoptek_macrocytes_loadout", host.CanoptekMacrocytes.GAUSS_SCALPEL)))
			picker.item_selected.connect(host._set_canoptek_macrocyte_loadout.bind(model_index, picker))
	elif is_canoptek_spyders:
		host.sergeant_rifle_picker.get_parent().visible = false
		for model_index in range(int(item.get("models", 0))):
			var model_group := VBoxContainer.new()
			model_group.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			host.per_model_equipment_controls.add_child(model_group)
			host.label("Canoptek Spyder %d" % (model_index + 1), model_group)
			var equipment: Variant = host.Roster.model_equipment(item, copy_index, model_index)
			for option: String in host.CanoptekSpyders.OPTIONS:
				var checkbox := CheckBox.new()
				checkbox.text = host.CanoptekSpyders.equipment_label(option)
				checkbox.tooltip_text = "Source-listed equipment for this Canoptek Spyder. The same model can select other listed options independently."
				checkbox.button_pressed = bool(equipment.get(host.CanoptekSpyders.equipment_field(option), false))
				model_group.add_child(checkbox)
				checkbox.toggled.connect(host._set_canoptek_spyder_equipment.bind(model_index, host.CanoptekSpyders.equipment_field(option), checkbox))
	elif is_canoptek_tomb_crawlers:
		host.sergeant_rifle_picker.get_parent().visible = false
		for model_index in range(int(item.get("models", 0))):
			var equipment_row := HBoxContainer.new()
			equipment_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			host.per_model_equipment_controls.add_child(equipment_row)
			host.label("Tomb Crawler %d" % (model_index + 1), equipment_row)
			var picker := OptionButton.new()
			picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			picker.tooltip_text = "Select this miniature's source-listed ranged weapon. Only one Tomb Crawler per unit can take the transdimensional isolator."
			equipment_row.add_child(picker)
			for option: Dictionary in host.CANOPTEK_TOMB_CRAWLER_OPTIONS:
				picker.add_item(str(option.label))
				picker.set_item_metadata(picker.item_count - 1, str(option.id))
			var loadout: Variant = str(host.Roster.model_equipment(item, copy_index, model_index).get("canoptek_tomb_crawlers_loadout", host.CanoptekTombCrawlers.GAUSS_REAPER))
			host._select_equipment_choice(picker, loadout)
			picker.item_selected.connect(host._set_canoptek_tomb_crawler_loadout.bind(model_index, picker))
	elif is_necron_annihilation_barge or is_necron_monolith:
		host.sergeant_rifle_picker.get_parent().visible = false
		var options: Array = host.NECRON_ANNIHILATION_BARGE_OPTIONS if is_necron_annihilation_barge else host.NECRON_MONOLITH_OPTIONS
		var field := "necron_annihilation_barge_loadout" if is_necron_annihilation_barge else "necron_monolith_loadout"
		for model_index in range(int(item.get("models", 0))):
			var equipment_row := HBoxContainer.new()
			equipment_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			host.per_model_equipment_controls.add_child(equipment_row)
			host.label("Barge" if is_necron_annihilation_barge else "Monolith", equipment_row)
			var picker := OptionButton.new()
			picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			picker.tooltip_text = "Choose the source-listed weapon replacement for this saved Necrons App v1.2 model."
			equipment_row.add_child(picker)
			for option: Dictionary in options:
				picker.add_item(str(option.label))
				picker.set_item_metadata(picker.item_count - 1, str(option.id))
			var equipment: Variant = host.Roster.model_equipment(item, copy_index, model_index)
			host._select_equipment_choice(picker, str(equipment.get(field, host.NecronVehicleLoadouts.default_choice(str(item.unit_id)))))
			picker.item_selected.connect(host._set_necron_vehicle_loadout.bind(model_index, picker))
	else:
		host.sergeant_rifle_picker.clear()
		for option: Dictionary in host.INTERCESSOR_RIFLE_OPTIONS:
			host.sergeant_rifle_picker.add_item(str(option.label))
			host.sergeant_rifle_picker.set_item_metadata(host.sergeant_rifle_picker.item_count - 1, str(option.id))
		var loadout: Variant = host.Roster.intercessor_sergeant_loadout(item, copy_index)
		host._select_equipment_choice(host.sergeant_rifle_picker, str(loadout.rifle_choice))
		host._select_equipment_choice(host.sergeant_melee_picker, str(loadout.melee_choice))
		var launcher_loadouts: Variant = host.Roster.intercessor_grenade_launcher_loadouts(item, copy_index)
		var launcher_count := 0
		for equipped: bool in launcher_loadouts:
			if equipped: launcher_count += 1
		var launcher_limit := int(int(item.get("models", 0)) / 5.0)
		var helper := Label.new()
		helper.text = "One non-Sergeant per five models may take a Grenade Launcher. %d/%d equipped." % [launcher_count, launcher_limit]
		helper.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		host.per_model_equipment_controls.add_child(helper)
		for model_index in range(1, int(item.get("models", 0))):
			var checkbox := CheckBox.new()
			checkbox.text = "Intercessor %d · Grenade Launcher" % model_index
			checkbox.tooltip_text = "Save this miniature's Grenade Launcher choice. One model per five models may take it."
			checkbox.button_pressed = launcher_loadouts[model_index]
			checkbox.disabled = not checkbox.button_pressed and launcher_count >= launcher_limit
			if checkbox.disabled: checkbox.tooltip_text = "This unit has reached its Grenade Launcher limit. Remove a checked choice before choosing another model."
			host.per_model_equipment_controls.add_child(checkbox)
			checkbox.toggled.connect(host._set_intercessor_grenade_launcher_from_controls.bind(model_index))

static func render_predator_equipment(host, item: Dictionary, copy_index: int, identity: String) -> void:
	var prefix := identity.replace("-", "_")
	var equipment: Variant = host.Roster.model_equipment(item, copy_index, 0)
	for option: Dictionary in [
		{"field": prefix + "_heavy_bolters", "label": "Replace both sponson Lascannons with Heavy Bolters"},
		{"field": prefix + "_storm_bolter", "label": "Add Storm Bolter"},
		{"field": prefix + "_hunter_killer_missile", "label": "Add Hunter-killer Missile"}
	]:
		var checkbox := CheckBox.new()
		checkbox.text = str(option.label)
		checkbox.tooltip_text = "Update this source-listed option in the draft, then Save the army list. Points follow the local profile."
		checkbox.button_pressed = bool(equipment.get(str(option.field), false))
		host.per_model_equipment_controls.add_child(checkbox)
		checkbox.toggled.connect(host._set_predator_equipment.bind(identity, str(option.field), copy_index))

static func appearance_detail_label(host) -> Label:
	var detail := Label.new()
	detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail.add_theme_font_size_override("font_size", 11)
	detail.add_theme_color_override("font_color", Color("aab4bb"))
	return detail

static func appearance_rationale(host, variants: Array, identity: String, model_override: bool, item: Dictionary = {}, copy_index: int = 0, model_index: int = 0) -> String:
	if identity.is_empty():
		if model_override:
			return "Automatic sculpt · this miniature inherits its unit appearance. A reviewed equipment or role match may select a more specific local sculpt."
		return "Automatic unit appearance · follows the local unit match or saved army palette. Models inherit it unless given a per-model override."
	for raw_option: Variant in variants:
		if not raw_option is Dictionary: continue
		var option: Dictionary = raw_option
		if str(option.get("variant_id", "")) != identity: continue
		var description := str(option.get("name", "Visual variant"))
		description += " · Ready locally" if bool(option.get("ready", false)) else " · Needs preparation"
		var model_assessment: Variant = host._appearance_model_match_assessment(option, item, copy_index, model_index)
		var confidence := str(model_assessment.get("confidence", "unverified"))
		description += " · Match confidence: %s — %s" % [host._appearance_confidence_label(confidence), str(model_assessment.get("rationale", "No supported comparison is available."))]
		return description
	return "This saved appearance is missing from the current local catalog. Match confidence: Unverified. The assignment is preserved; an available sculpt or built-in placeholder is shown."

static func appearance_model_match_rationale(host, option: Dictionary, item: Dictionary, copy_index: int, model_index: int) -> String:
	return str(host._appearance_model_match_assessment(option, item, copy_index, model_index).get("rationale", ""))

static func appearance_confidence_label(host, confidence: String) -> String:
	match confidence:
		"strong": return "Strong"
		"partial": return "Partial"
		"role_only": return "Role only"
		"conflict": return "Conflict"
		_: return "Unverified"

static func appearance_index_for(host, item: Dictionary, copy_index: int) -> int:
	var index := copy_index
	if host.selected_entry_index < 0 or host.selected_entry_index >= host.draft.entries.size(): return index
	var definition := str(item.get("unit_id", ""))
	for entry_index in range(host.selected_entry_index):
		var previous: Dictionary = host.draft.entries[entry_index]
		if str(previous.get("unit_id", "")) == definition: index += int(previous.get("copies", 0))
	return index
