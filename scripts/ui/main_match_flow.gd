extends RefCounted
const MatchResult = preload("res://scripts/match_result.gd")
const LocalVisualVariants = preload("res://scripts/ui/local_visual_variants.gd")
const NorayClientScript = preload("res://scripts/network/noray_client.gd")
## `_promote_primary_actions` extracted from main.gd; the host owns controls and state.

static func promote_primary_actions(host) -> void:
	if host.decision_footer == null or host._ui_refresh_depth > 1: return
	if host.combat_enabled and host.Combat.UnitActions.setup_actor(host.state) > 0:
		var no_secondary: Array[Button] = []
		host.decision_footer.present(null, no_secondary, "", host.local_player_handoff == null or not host.local_player_handoff.visible)
		return
	var primary: Button = null
	var secondary: Array[Button] = []
	var disabled_reason := ""
	var matched_key := ""
	if host.combat_enabled and int(host.state.get("test_winner", 0)) == 0:
		var unit_decision_required: bool = (
			host.Combat.UnitActions.actor(host.state) > 0
			or host.Combat.UnitActions.battle_actor(host.state) > 0
			or host.Combat.DetachmentStratagems.shooting_reaction_actor(host.state) > 0
			or host.Combat.CoreReactions.actor(host.state) > 0
			or (host.unit_decline_button != null and host.unit_decline_button.visible)
		)
		var phase_ready: bool = host.action_groups.has("phase") and host.action_groups.phase.container.visible and host.end_button != null and host.end_button.visible and not host.end_button.disabled
		for key: String in ["defense", "reaction", "doctrine", "oath", "awakened", "reanimation", "deployment", "movement", "contact", "attack", "unit", "objectives", "phase", "army_selection"]:
			if key == "unit" and not unit_decision_required and phase_ready: continue
			if not host.action_groups.has(key) or not host.action_groups[key].container.visible: continue
			var group: Dictionary = host.action_groups[key]
			var choices: Array[Button] = []
			for control: Control in group.controls:
				if not control is Button or control is OptionButton or control is CheckBox or control is CheckButton: continue
				var visible_here := control.visible
				var ancestor := control.get_parent()
				while ancestor != null and ancestor != group.container:
					if ancestor is Control and not ancestor.visible: visible_here = false
					ancestor = ancestor.get_parent()
				if visible_here: choices.append(control)
			if choices.is_empty(): continue
			# Keep existing ordering/meaning: preparation and commit controls are
			# host.selected explicitly; optional inspection is never the primary command.
			var preferred: Array = {"defense":[host.allocate_button],"reaction":[host.reaction_roll,host.reaction_use],"doctrine":[host.doctrine_confirm],"deployment":[host.deployment_suggested_button,host.deployment_confirm_button],"movement":[host.finish_move_button,host.begin_move_button,host.escape_wound_button,host.coherency_button],"contact":[host.confirm_contact_button,host.begin_contact_button,host.charge_button],"attack":[host.plan_confirm,host.plan_begin,host.plan_add],"unit":[host.unit_action_button,host.setup_finish_button],"phase":[host.end_button]}.get(key, [])
			# The footer's primary must be the *next* step: while no valid plan
			# exists, Assign-all / Assign is the actionable control; once valid,
			# Declare owns the footer so it is never hidden behind Assign-all.
			if key == "attack" and host.plan_confirm != null and host.plan_confirm.disabled:
				if host.plan_assign_all != null and host.plan_assign_all.visible and not host.plan_assign_all.disabled and host.plan_assign_all in choices:
					preferred = [host.plan_assign_all, host.plan_add, host.plan_confirm, host.plan_begin]
				elif host.plan_add in choices:
					preferred = [host.plan_add, host.plan_confirm, host.plan_begin]
			for candidate in preferred:
				if candidate in choices:
					primary = candidate
					break
			if primary == null: primary = choices[0]
			var secondary_candidates: Array = {"defense":[host.precision_skip],"reaction":[host.reaction_use,host.reaction_sudden],"doctrine":[host.doctrine_skip],"deployment":[host.deployment_preset_button],"movement":[host.cancel_move_button,host.abandon_move_button],"contact":[host.cancel_contact_button],"attack":[host.plan_cancel,host.plan_clear],"unit":[host.unit_decline_button]}.get(key, [])
			for candidate in secondary_candidates:
				if candidate in choices and candidate != primary and candidate not in secondary: secondary.append(candidate)
			disabled_reason = str(group.reason.text) if not group.reason.text.is_empty() else str(primary.tooltip_text)
			matched_key = key
			break
		if primary != null and primary.disabled and primary != host.end_button and host.action_unit_picker.visible and host.end_button.visible and not host.end_button.disabled and host.BoardRefreshPresenter.has_no_enabled_unit_choices(host):
			primary = host.end_button
			secondary.clear()
	var choice_text := ""
	if primary == host.unit_action_button and host.unit_action_picker.visible and host.unit_action_picker.selected >= 0:
		var selected_choice: Variant = host.unit_action_picker.get_selected_metadata()
		if selected_choice is Dictionary:
			var full_label := str(selected_choice.get("label", ""))
			var closed_label: Variant = host.unit_action_picker.get_item_text(host.unit_action_picker.selected)
			if str(selected_choice.get("action", "")) == "warlord":
				choice_text = closed_label
			elif full_label != closed_label or host._match_actor() != int(host.state.get("active", host._match_actor())):
				choice_text = full_label
	var show_reason_always: bool = matched_key == "attack" and not host.attack_draft.is_empty() and host.plan_confirm != null and host.plan_confirm.disabled
	host.decision_footer.present(primary, secondary, disabled_reason, host.local_player_handoff == null or not host.local_player_handoff.visible, choice_text, show_reason_always)

static func refresh_pending_dice(host, window: Dictionary, single: bool, waiting: bool) -> void:
	for button: Button in host.reaction_dice_buttons.values(): button.visible = false
	if not host.reaction_dice.visible: return
	var indices: Array = window.eligible.duplicate() if single else range(window.rolls.size())
	var shown := indices.slice(0, 12)
	var selected_die: Variant = host.reaction_die.get_selected_id() if single else -1
	if selected_die in indices and selected_die not in shown and not shown.is_empty(): shown[shown.size() - 1] = selected_die
	for die: int in shown:
		if not host.reaction_dice_buttons.has(die):
			var button := Button.new()
			button.custom_minimum_size = Vector2(64, 64)
			button.toggle_mode = true
			button.pressed.connect(host._select_reaction_die.bind(die))
			var content := VBoxContainer.new()
			content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			content.offset_left = 6
			content.offset_right = -6
			content.offset_top = 4
			content.offset_bottom = -4
			content.mouse_filter = Control.MOUSE_FILTER_IGNORE
			button.add_child(content)
			var label := Label.new()
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			label.add_theme_font_size_override("font_size", 12)
			label.mouse_filter = Control.MOUSE_FILTER_IGNORE
			content.add_child(label)
			var face: Variant = host.DicePipFace.new()
			face.custom_minimum_size = Vector2(28, 28)
			face.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			face.mouse_filter = Control.MOUSE_FILTER_IGNORE
			content.add_child(face)
			button.set_meta("label", label)
			button.set_meta("face", face)
			host.reaction_dice.add_child(button)
			host.reaction_dice_buttons[die] = button
		var button: Button = host.reaction_dice_buttons[die]
		button.visible = true
		button.disabled = waiting or not single
		button.set_pressed_no_signal(single and die == selected_die)
		var label: Label = button.get_meta("label")
		label.text = "%s#%d" % ["✓ " if single and die == selected_die else "", die + 1]
		var face: Control = button.get_meta("face")
		face.value = int(window.rolls[die])
		face.queue_redraw()
		button.tooltip_text = "D6 #%d = %d" % [die + 1, int(window.rolls[die])]
		if window.has("labels"): button.tooltip_text += "\n" + str(window.labels[die])
	host.reaction_dice_hint.text = "Select one D6 to replace." if single else "The re-roll replaces both D6." if window.kind == "after_charge_roll" else "The re-roll replaces this D6."
	if indices.size() > 12: host.reaction_dice_hint.text += " Showing %d of %d; all dice in Help." % [shown.size(), indices.size()]
	if waiting: host.reaction_dice_hint.visible = false

static func gameplay_roster(host, selection: Dictionary) -> Dictionary:
	var projected := selection.duplicate(true)
	projected.erase("visual_palette")
	var entries: Variant = projected.get("entries", [])
	if entries is Array:
		for entry: Variant in entries:
			if entry is Dictionary:
				if not entry.has("eliminator_sergeant_loadouts") and str(entry.get("unit_id", entry.get("definition_id", ""))).ends_with(":eliminator-squad"):
					entry.eliminator_sergeant_loadouts = host.ArmyBuilder.Roster.eliminator_sergeant_loadouts(entry)
				if not entry.has("eliminator_trooper_loadouts") and str(entry.get("unit_id", entry.get("definition_id", ""))).ends_with(":eliminator-squad"):
					entry.eliminator_trooper_loadouts = host.ArmyBuilder.Roster.eliminator_trooper_loadouts(entry)
				if not entry.has("necron_warrior_loadouts") and str(entry.get("unit_id", entry.get("definition_id", ""))).ends_with(":necron-warriors"):
					var warrior_loadouts: Array[Array] = []
					for copy_index in range(int(entry.get("copies", 0))): warrior_loadouts.append(host.ArmyBuilder.Roster.necron_warrior_loadouts(entry, copy_index))
					entry.necron_warrior_loadouts = warrior_loadouts
				if not entry.has("immortal_loadouts") and str(entry.get("unit_id", entry.get("definition_id", ""))).ends_with(":immortals"):
					var immortal_loadouts: Array[Array] = []
					for copy_index in range(int(entry.get("copies", 0))): immortal_loadouts.append(host.ArmyBuilder.Roster.immortal_loadouts(entry, copy_index))
					entry.immortal_loadouts = immortal_loadouts
				if not entry.has("canoptek_macrocytes_loadouts") and str(entry.get("unit_id", entry.get("definition_id", ""))).ends_with(":canoptek-macrocytes"):
					var macrocyte_loadouts: Array[Array] = []
					for copy_index in range(int(entry.get("copies", 0))): macrocyte_loadouts.append(host.ArmyBuilder.Roster.canoptek_macrocytes_loadouts(entry, copy_index))
					entry.canoptek_macrocytes_loadouts = macrocyte_loadouts
				if not entry.has("canoptek_spyders_loadouts") and str(entry.get("unit_id", entry.get("definition_id", ""))).ends_with(":canoptek-spyders"):
					var spyder_loadouts: Array[Array] = []
					for copy_index in range(int(entry.get("copies", 0))): spyder_loadouts.append(host.ArmyBuilder.Roster.canoptek_spyders_loadouts(entry, copy_index))
					entry.canoptek_spyders_loadouts = spyder_loadouts
				if not entry.has("canoptek_tomb_crawlers_loadouts") and str(entry.get("unit_id", entry.get("definition_id", ""))).ends_with(":canoptek-tomb-crawlers"):
					var tomb_crawler_loadouts: Array[Array] = []
					for copy_index in range(int(entry.get("copies", 0))): tomb_crawler_loadouts.append(host.ArmyBuilder.Roster.canoptek_tomb_crawlers_loadouts(entry, copy_index))
					entry.canoptek_tomb_crawlers_loadouts = tomb_crawler_loadouts
				if not entry.has("necron_annihilation_barge_loadouts") and str(entry.get("unit_id", entry.get("definition_id", ""))).ends_with(":annihilation-barge"):
					var barge_loadouts: Array[Array] = []
					for copy_index in range(int(entry.get("copies", 0))): barge_loadouts.append(host.ArmyBuilder.Roster.necron_vehicle_loadouts(entry, copy_index))
					entry.necron_annihilation_barge_loadouts = barge_loadouts
				if not entry.has("necron_monolith_loadouts") and str(entry.get("unit_id", entry.get("definition_id", ""))).ends_with(":monolith"):
					var monolith_loadouts: Array[Array] = []
					for copy_index in range(int(entry.get("copies", 0))): monolith_loadouts.append(host.ArmyBuilder.Roster.necron_vehicle_loadouts(entry, copy_index))
					entry.necron_monolith_loadouts = monolith_loadouts
				entry.erase("copy_instance_ids")
				entry.erase("model_equipment_by_id")
				entry.erase("visual_variants")
				entry.erase("visual_model_overrides")
				entry.erase("visual_model_overrides_by_id")
	return projected

static func prepare_local_models(host, force: bool = false) -> void:
	if host.auto_models == null or (not force and not host.auto_models.button_pressed): return
	var definitions: Array[String] = []
	var requests := {}
	var prepared_squads := {}
	var seen_equipped := {}
	for model_id: int in host.state.get("units", {}):
		var unit: Dictionary = host.state.units[model_id]
		var squad_id := int(unit.get("squad", model_id))
		var definition := str(unit.get("definition_id", ""))
		if definition.is_empty(): continue
		var appearance_key := "%d|%s" % [squad_id, definition]
		var appearance_index: Variant = host._local_unit_appearance_index(model_id)
		if not prepared_squads.has(appearance_key):
			prepared_squads[appearance_key] = true
			if definition not in definitions: definitions.append(definition)
			if not requests.has(definition): requests[definition] = {"count": 0, "manual": [], "role_families": [], "equipped_units": []}
			var request: Dictionary = requests[definition]
			# Narrow role preflight to the host.selected TTS source group; the hint alone
			# does not certify matching paint, so unknown groups fail closed.
			request["all_role_variants"] = true
			var manual: Variant = host._local_unit_visual_variant(model_id, appearance_index)
			var palette: Variant = host._local_palette_variant(model_id, appearance_index)
			var family_identity: Variant = manual if not manual.is_empty() else palette
			var family: String = host.model_imports.visual_family_for(family_identity, definition, maxi(0, appearance_index))
			if not family.is_empty() and family not in request.role_families: request.role_families.append(family)
			var needs_automatic := false
			for candidate_id: int in host.state.units:
				var candidate: Dictionary = host.state.units[candidate_id]
				if int(candidate.get("squad", -1)) != squad_id or str(candidate.get("definition_id", "")) != definition: continue
				if host._local_model_visual_override(candidate_id, appearance_index).is_empty():
					needs_automatic = true
					break
			if manual.is_empty() and palette.is_empty() and needs_automatic: request.count = int(request.count) + 1
			for choice: String in [manual, palette]:
				if not choice.is_empty() and choice not in request.manual: request.manual.append(choice)
		# A model-specific override may not be the first model in the squad. Include
		# every requested sculpt in preparation even though the unit is counted once.
		var override_id: Variant = host._local_model_visual_override(model_id, appearance_index)
		if not override_id.is_empty() and not requests[definition].manual.has(override_id):
			requests[definition].manual.append(override_id)
		elif override_id.is_empty():
			var sig := LocalVisualVariants.visual_loadout_signature(unit)
			if not seen_equipped.has(sig):
				seen_equipped[sig] = true
				requests[definition].equipped_units.append(unit.duplicate(true))
	for definition: String in requests.keys():
		if requests[definition].count <= 1 and requests[definition].manual.is_empty() and not requests[definition].get("all_role_variants", false):
			requests.erase(definition)
	host.model_imports.prepare_armies(definitions, false, false, requests)

static func visual_snapshot_matches_selection(host, snapshot: Dictionary, selection: Dictionary) -> bool:
	if not host.ArmyBuilder.Roster.valid_visual_snapshot(snapshot) or selection.is_empty(): return false
	var snapshot_entries: Array = snapshot.get("entries", []) if snapshot.get("entries", []) is Array else []
	var has_copy_bindings := int(snapshot.get("schema_version", 1)) == 2
	if int(snapshot.get("schema_version", 1)) >= 3 and not snapshot_entries.is_empty():
		has_copy_bindings = snapshot_entries[0] is Dictionary and snapshot_entries[0].has("match_unit_indices")
	if has_copy_bindings:
		var expected_by_unit_index: Dictionary = {}
		var canonical_unit_index := 0
		for entry_value: Variant in selection.get("entries", []):
			if not entry_value is Dictionary: return false
			var identity := str(entry_value.get("definition_id", ""))
			if identity.is_empty(): identity = host.TrainingRoster.Capabilities.canonical_id(str(selection.get("faction", snapshot.get("faction", ""))), str(entry_value.get("unit_id", "")))
			if identity.is_empty(): return false
			var copy_count := int(entry_value.get("copies", 0))
			var models := int(entry_value.get("models", 0))
			if copy_count <= 0 or models <= 0: return false
			for _copy_index in range(copy_count):
				expected_by_unit_index[canonical_unit_index] = "%s:%d" % [identity, models]
				canonical_unit_index += 1
		var seen_unit_indices: Dictionary = {}
		for entry: Dictionary in snapshot.get("entries", []):
			var identity: Variant = host._canonical_visual_definition(str(snapshot.get("faction", "")), str(entry.get("unit_id", "")))
			if identity.is_empty(): return false
			var actual_key := "%s:%d" % [identity, int(entry.get("models", 0))]
			for raw_unit_index: Variant in entry.get("match_unit_indices", []):
				var unit_index := int(raw_unit_index)
				if not expected_by_unit_index.has(unit_index) or str(expected_by_unit_index[unit_index]) != actual_key or seen_unit_indices.has(unit_index): return false
				seen_unit_indices[unit_index] = true
		return seen_unit_indices.size() == expected_by_unit_index.size()
	var expected: Dictionary = {}
	for entry_value: Variant in selection.get("entries", []):
		if not entry_value is Dictionary: return false
		var identity := str(entry_value.get("definition_id", ""))
		if identity.is_empty(): identity = host.TrainingRoster.Capabilities.canonical_id(str(selection.get("faction", snapshot.get("faction", ""))), str(entry_value.get("unit_id", "")))
		var key := "%s:%d" % [identity, int(entry_value.get("models", 0))]
		expected[key] = int(expected.get(key, 0)) + int(entry_value.get("copies", 0))
	var actual: Dictionary = {}
	for entry: Dictionary in snapshot.get("entries", []):
		var identity: Variant = host.TrainingRoster.Capabilities.canonical_id(str(snapshot.get("faction", "")), str(entry.get("unit_id", "")))
		if identity.is_empty(): return false
		var key := "%s:%d" % [identity, int(entry.get("models", 0))]
		actual[key] = int(actual.get(key, 0)) + int(entry.get("copies", 0))
	return actual == expected

static func damage_allocation_preview(host, model: int, current: Dictionary) -> String:
	var damage_spec: Variant = host.Combat.Attacks.RandomStat.spec(current.get("damage", 1))
	if not str(damage_spec.get("error", "")).is_empty(): return "Damage and remaining wounds are not yet known."
	var raw_minimum := int(damage_spec.get("minimum", 0))
	var raw_maximum := int(damage_spec.get("maximum", raw_minimum))
	var minimum: Variant = host.Combat.UnitAbilities.damage(host.state, model, raw_minimum)
	var maximum: Variant = host.Combat.UnitAbilities.damage(host.state, model, raw_maximum)
	var raw_range := str(raw_minimum) if raw_minimum == raw_maximum else "%d–%d" % [raw_minimum, raw_maximum]
	var effective_range := str(minimum) if minimum == maximum else "%d–%d" % [minimum, maximum]
	var preview := "Damage preview: %s" % effective_range
	if minimum != raw_minimum or maximum != raw_maximum:
		preview += " after supported damage reduction (raw %s)" % raw_range
	preview += " before prevention."
	var cursor := int(current.get("cursor", 0))
	var steps: Array = current.get("steps", [])
	if cursor >= steps.size():
		preview += " Remaining wounds are not determined yet."
		return preview
	var step: Dictionary = steps[cursor]
	var kind := "normal" if step.get("kind", "normal") == "normal" else "mortal"
	var special_kind := "psychic" if current.get("weapon", {}).get("keywords", {}).get("psychic", false) else ""
	var prevention_rules: Variant = host.Combat.UnitPrevention.rules(host.state, model)
	var prevention_error: Variant = host.Combat.Attacks.Prevention.validate(prevention_rules)
	if not prevention_error.is_empty():
		preview += " Remaining wounds are uncertain because prevention rules are unresolved."
		return preview
	var best_prevention_target := 0
	for rule: Dictionary in prevention_rules:
		if rule.against in ["any", kind, special_kind] and (best_prevention_target == 0 or rule.target < best_prevention_target):
			best_prevention_target = rule.target
	if best_prevention_target > 0:
		preview += " Best applicable Feel No Pain: %d+; final wounds depend on its rolls." % best_prevention_target
		return preview
	var before: Variant = int(host.state.units[model].wounds)
	var lowest_remaining := maxi(0, before - maximum)
	var highest_remaining := maxi(0, before - minimum)
	if lowest_remaining == highest_remaining:
		if lowest_remaining == 0: preview += " Preview: %d → 0 wounds before any post-destruction effect." % before
		else: preview += " Preview: %d → %d wounds remaining." % [before, lowest_remaining]
	else:
		preview += " Possible remaining wounds: %d–%d." % [lowest_remaining, highest_remaining]
		if lowest_remaining == 0: preview += " Destruction depends on the damage result."
	return preview

static func visual_preparation_for_selections(host, selections: Dictionary) -> Dictionary:
	var definitions: Array[String] = []
	var requests: Dictionary = {}
	var seen_equipped := {}
	for owner: int in selections:
		var army: Dictionary = host._picked_army(owner)
		var faction := str(army.get("faction", selections[owner].get("faction", "")))
		var palette: Dictionary = army.get("visual_palette", {})
		for entry: Dictionary in army.get("entries", []):
			var definition: Variant = host._canonical_visual_definition(faction, str(entry.get("unit_id", "")))
			if definition.is_empty(): continue
			if definition not in definitions: definitions.append(definition)
			if not requests.has(definition): requests[definition] = {"count": 0, "manual": [], "role_families": [], "equipped_units": []}
			var request: Dictionary = requests[definition]
			# Preflight only weapon sculpts from each host.selected copy's source group.
			request["all_role_variants"] = true
			var models := maxi(1, int(entry.get("models", 1)))
			var copies := maxi(1, int(entry.get("copies", 1)))
			for copy_index in range(copies):
				var shared_variant: Variant = host.ArmyBuilder.Roster.unit_visual_variant(entry, copy_index)
				if not shared_variant.is_empty() and shared_variant not in request.manual: request.manual.append(shared_variant)
				var palette_variant := ""
				for palette_definition: String in palette:
					if host._canonical_visual_definition(faction, palette_definition) != definition: continue
					palette_variant = host.ArmyBuilder.Roster.palette_variant(army, palette_definition, copy_index)
					if not palette_variant.is_empty() and palette_variant not in request.manual: request.manual.append(palette_variant)
					break
				var family_identity: Variant = shared_variant if not shared_variant.is_empty() else palette_variant
				var role_family: String = host.model_imports.visual_family_for(family_identity, definition, copy_index)
				if not role_family.is_empty() and role_family not in request.role_families: request.role_families.append(role_family)
				var has_shared_appearance: bool = not shared_variant.is_empty() or not palette_variant.is_empty()
				var needs_automatic := false
				for model_index in range(models):
					var override_id: Variant = host.ArmyBuilder.Roster.model_visual_override(entry, copy_index, model_index)
					if not override_id.is_empty() and override_id not in request.manual: request.manual.append(override_id)
					if override_id.is_empty():
						needs_automatic = true
						var role_unit := LocalVisualVariants.build_roster_model_role_unit(entry, copy_index, model_index, definition)
						if not role_unit.is_empty():
							var sig := LocalVisualVariants.visual_loadout_signature(role_unit)
							if not seen_equipped.has(sig):
								seen_equipped[sig] = true
								request.equipped_units.append(role_unit)
				if not has_shared_appearance and needs_automatic: request.count = mini(4, int(request.count) + 1)
	for definition: String in requests.keys():
		if int(requests[definition].get("count", 0)) <= 1 and requests[definition].get("manual", []).is_empty() and not requests[definition].get("all_role_variants", false): requests.erase(definition)
	return {"definitions": definitions, "requests": requests}

static func try_saved_armies(host) -> void:
	host.state.ready_armies = host.pending_armies.keys()
	if host.pending_armies.size() != 2:
		host._broadcast()
		return
	var local_visual_owners: Array = host.local_visual_armies.keys()
	for owner_value: Variant in local_visual_owners:
		var owner := int(owner_value)
		if not host.pending_armies.has(owner): continue
		var snapshot: Variant = host.ArmyBuilder.Roster.visual_snapshot(host.local_visual_armies[owner])
		if snapshot.is_empty() or not host._visual_snapshot_matches_selection(snapshot, host.pending_armies[owner]):
			host.local_visual_armies.erase(owner)
	var army_declarations := {}
	for owner in [1, 2]:
		var declaration: Dictionary = host.pending_army_declarations.get(owner, {})
		if not declaration.is_empty(): army_declarations[owner] = declaration.duplicate(true)
	var lan_options := {"manual_allocation": host.manual_allocation, "varied_equipment": false, "core_stratagems": host.core_stratagems, "movement_rerolls": host.movement_rerolls, "attack_rerolls": host.attack_rerolls, "save_rerolls": host.save_rerolls, "damage_rerolls": host.damage_rerolls, "hazard_rerolls": host.hazard_rerolls, "escape_rerolls": host.escape_rerolls, "count_rerolls": host.count_rerolls, "objective_secured": host.objective_secured, "implacable_eradication": host.implacable_eradication, "hail_of_bolts": host.hail_of_bolts, "oath_of_moment": host.oath_of_moment, "reanimation_protocols": host.reanimation_protocols, "combat_doctrines": host.combat_doctrines, "marine_detachment": host.marine_detachment if host.combat_doctrines else "none", "marine_detachments": host._selected_marine_detachments() if host.combat_doctrines else {1: "none", 2: "none"}, "marine_chapters": host._selected_marine_chapters(), "awakened_dynasty": host.awakened_dynasty, "unit_abilities": host.unit_abilities, "official_mission": host.official_mission, "primary_mission": host._selected_official_primary_mission(), "primary_missions": host._selected_official_primary_missions(), "primary_overrides": host._selected_official_primary_overrides(), "force_dispositions": host._selected_official_force_dispositions(), "secondary_pair": host._selected_official_secondary_pair(), "terrain_layout": host._match_terrain_layout(), "checked_rosters": host.checked_rosters, "army_declarations": army_declarations}
	var custom_map: Dictionary = host._selected_official_custom_battlefield()
	if not custom_map.is_empty(): lan_options.custom_battlefield = custom_map
	if host.official_mission:
		lan_options.merge(host.MainScreenFlow.selected_official_m8_options(host), true)
	var candidate: Variant = host.PreparedTraining.initial_state(lan_options, host.pending_armies)
	if candidate.has("error"):
		host._broadcast()
		host.status.text = candidate.error
		host._feedback(2, candidate.error)
		return
	# Newly agreed tactical formations use their own identity. Old saves still
	# reconstruct from their original setup without implicit scenario migration.
	if host.TrainingRoster.Tactical.matches(candidate) and host.unit_abilities and host.combat_doctrines and host.core_stratagems and host._selected_marine_detachments() == {1: "gladius", 2: "gladius"}:
		var tactical_setup: Dictionary = candidate.saved_army_setup.duplicate(true)
		tactical_setup.options.training_scenario_id = host.TrainingRoster.Tactical.ID
		candidate = host.PreparedTraining.from_setup(tactical_setup)
		if candidate.has("error"):
			host._feedback(2, candidate.error)
			host.status.text = candidate.error
			return
	host.state = candidate
	host.state.auto_advance_empty_phases = host.auto_advance_empty_phases_choice == null or host.auto_advance_empty_phases_choice.button_pressed
	host._reset_history()
	host.selected = -1
	host._spawn_pieces()
	host._broadcast()
	host.status.text = "Both lists passed partial training validation. Deployment started."

static func refresh_network_army_selection(host) -> void:
	if host.network_army_picker == null: return
	var selecting: bool = host.combat_enabled and host.saved_army_mode and host.state.get("phase", "") == "army_selection" and host.mode != "local"
	host.network_army_status.visible = selecting
	host.network_army_picker.visible = selecting
	host.network_army_submit.visible = selecting
	if not selecting: return
	var owner: Variant = host._local_player()
	var source: OptionButton = host.saved_army_pickers.get(owner)
	if source == null:
		host.network_army_status.text = "This connection has no army-selection seat."
		host.network_army_picker.disabled = true
		host.network_army_submit.disabled = true
		return
	var selected_id := ""
	if source.selected >= 0 and source.get_selected_metadata() is Dictionary: selected_id = str(source.get_selected_metadata().get("id", ""))
	host.network_army_picker.clear()
	var selected_index := -1
	for index in range(source.item_count):
		host.network_army_picker.add_item(source.get_item_text(index))
		var item: Variant = source.get_item_metadata(index)
		host.network_army_picker.set_item_metadata(index, item)
		if item is Dictionary and not selected_id.is_empty() and str(item.get("id", "")) == selected_id: selected_index = index
	if selected_index >= 0: host.network_army_picker.select(selected_index)
	var ready: Array = host.state.get("ready_armies", [])
	var ready_labels: Array[String] = []
	for player in [1, 2]: ready_labels.append("P%d %s" % [player, "submitted" if player in ready else "waiting"])
	host.network_army_status.text = "Player %d: choose your list and submit.\n%s" % [owner, " • ".join(ready_labels)]
	if host.mode == "client" and not host.submitted_army.is_empty():
		host.network_army_status.text = "Your list and saved formation candidates were sent to the host. Waiting for both lists to pass validation.\n%s" % " • ".join(ready_labels)
	elif host.mode == "host" and 1 in ready and 2 not in ready:
		host.network_army_status.text = "Player 1 list submitted. Waiting for Player 2.\n%s" % " • ".join(ready_labels)
	host.network_army_picker.disabled = false
	host.network_army_submit.disabled = false

static func submit_saved_army(host) -> void:
	if not host.saved_army_mode or host.state.get("phase", "") != "army_selection": return
	var owner: Variant = 2 if host.mode == "client" else 1
	if host.network_army_picker != null and host.network_army_picker.selected >= 0 and host.network_army_picker.selected < host.saved_army_pickers[owner].item_count:
		host.saved_army_pickers[owner].select(host.network_army_picker.selected)
	var report: Variant = host._saved_army_report(owner)
	if not report.error.is_empty():
		host.network_army_status.text = report.error
		host.status.text = report.error
		return
	if host.mode == "client":
		host.local_visual_armies[owner] = host._picked_army(owner)
		host.submitted_army = report.selection
		var declaration_result: Variant = host.TrainingRoster.stable_formation_declaration(host._picked_army(owner), {"models": report.local_model_refs, "copies": report.local_copy_refs})
		if not str(declaration_result.get("error", "")).is_empty():
			host.network_army_status.text = str(declaration_result.error)
			host.status.text = str(declaration_result.error)
			return
		host.submitted_army_declaration = declaration_result.declaration.duplicate(true)
		host.request_saved_army.rpc_id(1, {"packet_version": 1, "selection": host._gameplay_roster(host.submitted_army), "formation": host.submitted_army_declaration})
		host.network_army_status.text = "Your list and saved formation candidates were sent to the host. Waiting for both lists to pass validation."
	elif host.mode == "host":
		host.local_visual_armies[owner] = host._picked_army(owner)
		host.pending_armies[1] = host._gameplay_roster(report.selection)
		var declaration_result: Variant = host.TrainingRoster.stable_formation_declaration(host._picked_army(owner), {"models": report.local_model_refs, "copies": report.local_copy_refs})
		if not str(declaration_result.get("error", "")).is_empty():
			host.network_army_status.text = str(declaration_result.error)
			host.status.text = str(declaration_result.error)
			return
		host.pending_army_declarations[1] = declaration_result.declaration.duplicate(true)
		host._try_saved_armies()
		if host.state.phase == "army_selection": host.network_army_status.text = "Player 1 list submitted. Waiting for Player 2."
	host._refresh_network_army_selection()

static func saved_attack_draft_structure_error(host, draft: Dictionary, saved_state: Dictionary) -> String:
	if draft.is_empty(): return ""
	for key in ["squad", "attacker", "revision"]:
		if not draft.has(key) or not draft[key] is int: return "The saved attack plan is malformed."
	if not draft.has("melee") or not draft.melee is bool: return "The saved attack plan is malformed."
	if not draft.has("pack_hash") or not draft.pack_hash is String: return "The saved attack plan is malformed."
	if not draft.has("entries") or not draft.entries is Array: return "The saved attack plan is malformed."
	if draft.has("hail_target") and not draft.hail_target is int: return "The saved attack plan is malformed."
	if draft.has("indirect_shooting") and not draft.indirect_shooting is bool: return "The saved attack plan is malformed."
	for entry: Variant in draft.entries:
		if not entry is Dictionary: return "The saved attack assignment is malformed."
		for key in ["model", "target", "amount"]:
			if not entry.has(key) or not entry[key] is int: return "The saved attack assignment is malformed."
		for key in ["weapon", "profile"]:
			if entry.has(key) and not entry[key] is String: return "The saved attack assignment is malformed."
	var matches_saved_state: bool = int(draft.revision) == int(saved_state.get("revision", -1)) and str(draft.pack_hash) == str(saved_state.get("pack_hash", ""))
	if not matches_saved_state: return ""
	var squads: Variant = saved_state.get("squads", {})
	var units: Variant = saved_state.get("units", {})
	if not squads is Dictionary or not units is Dictionary: return "The saved attack plan references incomplete match data."
	var squad_id := int(draft.squad)
	var attacker_id := int(draft.attacker)
	if not squads.has(squad_id) or not units.has(attacker_id): return "The saved attack plan references an unknown unit."
	var attacker: Variant = units[attacker_id]
	if not attacker is Dictionary or int(attacker.get("squad", -1)) != squad_id: return "The saved attack plan references an invalid attacker."
	for entry: Dictionary in draft.entries:
		var model_id := int(entry.model)
		var target_id := int(entry.target)
		if not squads.has(target_id) or not units.has(model_id): return "The saved attack assignment references an unknown model or target."
		var model: Variant = units[model_id]
		if not model is Dictionary or int(model.get("squad", -1)) != squad_id: return "The saved attack assignment references a model outside its attacking unit."
	return ""

static func refresh_local_match_preparation_progress(host, show_progress: bool, caption: String = "", checking_sources: bool = false, preparation_finished: bool = false) -> void:
	if not show_progress:
		if host.local_match_preparation_progress != null: host.local_match_preparation_progress.visible = false
		if host.local_match_preparation_caption != null: host.local_match_preparation_caption.visible = false
		if host.main_menu != null: host.main_menu.clear_preparation_progress()
		return
	var total := 0
	var ready := 0
	var unit_total := 0
	var unit_ready := 0
	var variant_total := 0
	var variant_ready := 0
	if host.model_imports != null and not checking_sources:
		unit_total = host.model_imports.automatic_total
		unit_ready = host.model_imports.automatic_ready
		variant_total = host.model_imports.automatic_appearance_total
		variant_ready = host.model_imports.automatic_appearance_ready
		total = unit_total + variant_total
		ready = unit_ready + variant_ready
	var display_total := maxi(1, total)
	if host.local_match_preparation_progress != null:
		host.local_match_preparation_progress.max_value = float(display_total)
		host.local_match_preparation_progress.value = float(display_total) if preparation_finished else clampf(float(ready), 0.0, float(display_total))
		host.local_match_preparation_progress.indeterminate = total == 0
		host.local_match_preparation_progress.visible = true
	if caption.is_empty():
		caption = "Checking selected model sources…" if total == 0 else "Preparing selected models and weapon variants…"
	if host.local_match_preparation_caption != null:
		host.local_match_preparation_caption.text = caption
		host.local_match_preparation_caption.visible = true
	if host.main_menu != null: host.main_menu.show_preparation_progress(caption, ready, total, unit_ready, unit_total, variant_ready, variant_total, preparation_finished)

static func menu_resume(host) -> void:
	if host.combat_enabled:
		host._dismiss_home(host.menu_return_tab if host.menu_return_tab > 0 else 1, false)
		return
	if not host.recovery_offer.is_empty():
		var current: Variant = host.MatchRecovery.find()
		if current.is_empty() or current.pid != host.recovery_offer.pid or current.slot != host.recovery_offer.slot:
			host._update_main_menu_resume_state()
			return
		host._set_active_save_slot(int(current.slot))
		host._load_match(false, false, current.saved)
		if host.resume_succeeded:
			host._dismiss_home(1, false)
		else:
			host.main_menu.show_status(host.status.text)
			host._update_main_menu_resume_state()
		return
	var slots: Variant = host.MatchSave.existing_slots()
	if slots.size() != 1:
		host._open_saved_matches()
		return
	if int(slots[0]) != host.active_save_slot or not host.resume_compatible:
		host._open_saved_matches()
		return
	host._load_match()
	if host.resume_succeeded:
		host._dismiss_home(1, false)
	else:
		host.main_menu.show_status(host.status.text)
		host._update_main_menu_resume_state()

static func start_host_session(host, port_override: int = 0) -> String:
	if not host.saved_army_mode and host.saved_training_consent.button_pressed:
		host._start_saved_match(false)
		if not host.saved_army_mode or not host.combat_enabled: return "Match setup was cancelled."
	if host.saved_army_mode and not host.saved_training_consent.button_pressed:
		host.status.text = "Accept the partial rules before starting LAN training."
		return host.status.text
	var initial: Variant = host._initial_state()
	if initial.has("error"):
		host.status.text = initial.error
		return str(initial.error)
	var port: int = port_override if port_override > 0 else host._selected_lan_port()
	var port_error: String = preload("res://scripts/network/lan_connection_info.gd").validate_port(port)
	if not port_error.is_empty():
		host.status.text = port_error
		return port_error
	var max_clients := 1 + int(host.MatchSession.MAX_SPECTATORS)
	var transport_error: String = host.session_transport.start_host(port, max_clients)
	if not transport_error.is_empty():
		host.status.text = transport_error
		return transport_error
	var save_target_notice: Variant = host._prepare_new_match_save_target()
	host.mode = "host"
	host.reconnect_coordinator.clear()
	host.match_session.start_host()
	host.state = initial
	host._reset_history()
	if host.m11_session != null:
		host.m11_session.on_host_started(host, port)
	if host.saved_army_mode:
		host.pending_armies = {}
		host.pending_army_declarations = {}
		host.state.ready_armies = []
		host.saved_army_pickers[1].select(0)
	host._spawn_pieces()
	host.selected = -1
	host.status.text = "Waiting for player 2. Each player submits a saved list and any Warlord or Leader candidates."
	if not save_target_notice.is_empty(): host.status.text += " " + save_target_notice
	host._refresh()
	return ""

static func saved_appearance_readiness(host, army: Dictionary) -> Dictionary:
	var counts := {"count": 0, "ready": 0, "pending": 0, "missing": 0, "failed": 0}
	if host.model_imports == null: return counts
	var faction := str(army.get("faction", ""))
	var palette: Dictionary = army.get("visual_palette", {})
	for entry: Dictionary in army.get("entries", []):
		var definition: Variant = host._canonical_visual_definition(faction, str(entry.get("unit_id", "")))
		if definition.is_empty(): continue
		var models := maxi(0, int(entry.get("models", 0)))
		var copies := maxi(0, int(entry.get("copies", 0)))
		for copy_index in range(copies):
			var shared_identity: Variant = host.ArmyBuilder.Roster.unit_visual_variant(entry, copy_index)
			if shared_identity.is_empty():
				for palette_definition: String in palette:
					if host._canonical_visual_definition(faction, palette_definition) != definition: continue
					shared_identity = host.ArmyBuilder.Roster.palette_variant(army, palette_definition, copy_index)
					break
			for model_index in range(models):
				var identity: Variant = host.ArmyBuilder.Roster.model_visual_override(entry, copy_index, model_index)
				if identity.is_empty(): identity = shared_identity
				if identity.is_empty(): continue
				counts.count = int(counts.count) + 1
				var availability: Dictionary = host.model_imports.visual_variant_status(identity, definition)
				match str(availability.get("state", "missing")):
					"ready": counts.ready = int(counts.ready) + 1
					"download_pending", "downloading": counts.pending = int(counts.pending) + 1
					"conversion_failed": counts.failed = int(counts.failed) + 1
					_: counts.missing = int(counts.missing) + 1
	return counts

static func begin_local_visual_preparation(host, selections: Dictionary, tactical_training: bool, quick_match: bool = false) -> void:
	if host.model_imports == null:
		host.status.text = "Model preparation is unavailable. Continue with the built-in miniatures or open Models / Import."
		return
	if host.model_imports.automatic_running:
		host.status.text = "Another model preparation is already running. Wait for it to finish, then start the match again."
		return
	var preparation: Variant = host._visual_preparation_for_selections(selections)
	if preparation.definitions.is_empty() and preparation.requests.is_empty():
		# No local miniatures to prepare (clean demo / no imported models): mark the
		# preflight as satisfied and let the launcher start with built-in miniatures
		# instead of suspending on a preparation round trip that never starts.
		host.local_visual_preflight_pending = false
		host.local_visual_preflight_succeeded = false
		host.local_visuals_ready_for_launch = true
		host.local_visual_preflight_digest = host._selected_army_visual_digest()
		host._refresh_local_match_preparation_progress(false)
		host._start_saved_match(true, tactical_training, quick_match)
		return
	host.local_visual_preflight_pending = true
	host.local_visuals_ready_for_launch = false
	host.local_visual_preflight_digest = host._selected_army_visual_digest()
	host.local_visual_preflight_succeeded = false
	host.local_visual_preflight_tactical = tactical_training
	host.local_visual_preflight_quick_match = quick_match
	# Fast path: with downloads off and no local catalog/source anywhere, a
	# preparation round trip would only wait on a catalog download the player
	# declined. Start immediately with built-in miniatures instead.
	var catalog_ready: bool = not host.model_imports.catalog.is_empty() or not host.model_imports.catalog_definitions.is_empty()
	var source_exists: bool = FileAccess.file_exists("user://ForceOrg.json") or FileAccess.file_exists("res://ForceOrg.json") or FileAccess.file_exists(OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS).path_join("My Games/Tabletop Simulator/Saves/ForceOrg.json"))
	var downloads_off: bool = host.auto_models == null or not host.auto_models.button_pressed
	var any_visual_available := false
	if downloads_off:
		for definition: String in preparation.definitions:
			var saved_mapping: Variant = host.model_imports.mappings.get(definition, {})
			if saved_mapping is Dictionary and host.model_imports._mapping_files_available(saved_mapping):
				any_visual_available = true
				break
			if host.model_imports.cache.has(definition):
				any_visual_available = true
				break
	if downloads_off and (not any_visual_available or (not catalog_ready and not source_exists)):
		host.local_visual_preflight_pending = false
		host.local_visuals_ready_for_launch = true
		host._refresh_local_match_preparation_progress(false)
		host._start_saved_match(true, tactical_training, quick_match)
		return
	host._refresh_local_match_preparation_progress(true, "Preparing selected miniatures…", true)
	host._set_visual_preflight_button("Cancel model preparation", false, "Stop preparing local miniatures. The match can still use built-in miniatures.")
	if host.local_match_status != null: host.local_match_status.text = "Preparing local miniatures before the match starts…"
	await host.get_tree().process_frame
	if not is_instance_valid(host): return
	if not host.local_visual_preflight_pending: return
	var started: bool = host.model_imports.prepare_armies(preparation.definitions, false, false, preparation.requests)
	if not started:
		host.local_visual_preflight_pending = false
		host._refresh_local_match_preparation_progress(false)
		host._set_visual_preflight_button("Quick Match" if quick_match else "Start configured match", false)
		if host.main_menu != null and tactical_training:
			host._set_tactical_launch_button("Start tactical training", false)
			host.main_menu.show_status("Model preparation could not start. Wait for the current import to finish and try again.")
	elif host.local_visual_preflight_pending:
		host._refresh_local_match_preparation_progress(true)

static func refresh_dice_audit(host) -> void:
	if host.dice_audit_label == null: return
	var source: Variant = "Rolled locally" if host.mode == "local" else "Rolled by host" if host.mode == "host" else "Recorded by match host"
	if host.mode == "client":
		host.dice_audit_label.text = "Dice source: %s • see the host's match history for recorded rolls" % source
		host.dice_audit_label.tooltip_text = "In LAN play the host resolves and records dice. Host authority does not independently prove RNG fairness or unpredictability."
		return
	if host.journal.entries.is_empty():
		host.dice_audit_label.text = "Dice source: %s • no history record yet" % source
		host.dice_audit_label.tooltip_text = "The match journal is created on save or the first action that changes match state."
		return
	var roll_entry: Dictionary = {}
	for index in range(host.journal.entries.size() - 1, -1, -1):
		var candidate: Dictionary = host.journal.entries[index]
		if not candidate.get("dice", []).is_empty():
			roll_entry = candidate
			break
	var checkpoint: Dictionary = host.journal.checkpoint()
	var prefix := str(checkpoint.get("hash", ""))
	var hash_label := prefix.substr(0, 12) if prefix.length() >= 12 else prefix
	if roll_entry.is_empty():
		host.dice_audit_label.text = "Dice source: %s • no D6 recorded yet • history chain #%d • %s" % [source, int(checkpoint.get("count", 0)), hash_label]
	else:
		host.dice_audit_label.text = "Dice source: %s • latest recorded D6: entry #%d (%d dice) • chain %s" % [source, int(roll_entry.get("sequence", 0)), roll_entry.get("dice", []).size(), hash_label]
	host.dice_audit_label.tooltip_text = "The chained hash links these history records. Loading against the matching save verifies the committed prefix for changes. It does not independently prove that the host RNG was fair or unpredictable. Full chain tip: %s" % prefix
	if not host.autosave_error.is_empty():
		host.dice_audit_label.text += " • history save issue"
		host.dice_audit_label.tooltip_text += "\nCurrent save status: " + host.autosave_error

static func close_tactical_screen(host) -> void:
	if host.tactical_overlay_content == null: return
	host._cancel_binding_capture()
	var closing_content: Variant = host.tactical_overlay_content
	var return_focus: Variant = host.tactical_overlay_return_focus
	var hide_overlay_only_content: Variant = host.tactical_overlay_parent == host.tactical_overlay_body
	if closing_content != host.settings_panel and is_instance_valid(host.tactical_overlay_parent):
		closing_content.reparent(host.tactical_overlay_parent)
		if host.tactical_overlay_parent == host.match_tabs and host.tactical_overlay_index >= 0:
			host.match_tabs.move_child(closing_content, mini(host.tactical_overlay_index, host.match_tabs.get_child_count() - 1))
	elif closing_content == host.settings_panel and closing_content.get_parent() == host.tactical_overlay_body:
		# Keep the settings controls owned by the scene. Removing this subtree
		# leaves it detached when the overlay was never opened (or is closed
		# during a headless test), which leaks the entire settings UI at exit.
		host.settings_panel.visible = false
	if hide_overlay_only_content: closing_content.visible = false
	if closing_content == host.datasheet_details: host.datasheet_details.visible = false
	host.tactical_overlay_content = null
	host.tactical_overlay_parent = null
	host.tactical_overlay_index = -1
	host.tactical_overlay_return_focus = null
	host.tactical_overlay.visible = false
	if host.get("ui_router") != null:
		host.ui_router.clear_drawer(false)
		host.ui_router.clear_modal(false)
	host._layout_ui()
	# Tactical screens are read-only; commands and incoming states refresh the match when they change.
	# A keyboard-opened overlay can start without an existing GUI focus owner.
	# Always run the shared restore path so it can choose the menu or command fallback.
	host.call_deferred("_restore_tactical_overlay_focus", return_focus)

static func focus_mission_objective(host, index: int) -> void:
	var objectives: Array = host.state.get("mission", {}).get("objectives", [])
	if index < 0 or index >= objectives.size(): return
	var objective: Dictionary = objectives[index]
	var points: Array[Vector3] = []
	var bounds: Variant = objective.get("bounds", null)
	var elevation := float(objective.get("elevation", 0.0)) + 0.1
	if bounds is Rect2 and (bounds as Rect2).size.length_squared() > 0.01:
		var area := bounds as Rect2
		for corner: Vector2 in [area.position, Vector2(area.end.x, area.position.y), area.end, Vector2(area.position.x, area.end.y)]:
			points.append(Vector3(corner.x, elevation, corner.y))
	else:
		var location: Variant = objective.get("position", null)
		if location is Vector2:
			points.append(Vector3((location as Vector2).x, elevation, (location as Vector2).y))
	if points.is_empty(): return
	host._close_tactical_screen()
	await host.get_tree().process_frame
	if not is_instance_valid(host): return
	var plan: Variant = host.DecisionCamera.plan_points(host.camera, host.pivot, host.state, points, host._camera_board_area(), host.angle)
	if plan.is_empty():
		var center := Vector3.ZERO
		for point: Vector3 in points: center += point
		center /= points.size()
		center.y = 0.0
		plan = {"position": center, "zoom": clampf(host.zoom, 14.0, 24.0)}
	host._manual_camera_control()
	host._apply_camera_plan(plan)

static func refresh_primary_mission_help(host, player: int = 1) -> void:
	var help: Label = host.official_primary_help if player == 1 else host.official_primary_help_p2
	if help == null: return
	if host._mission_force_disposition_reveal_pending() or host._sealed_force_disposition_reveal_available():
		help.text = "This player's primary is determined from both Force Dispositions after both players lock their choices."
		return
	match host._selected_official_primary_mission(player):
		"battlefield-dominance": help.text = "Score from controlling objectives; the selected Event Companion terrain and secondaries remain in use."
		"unstoppable-force": help.text = "End turn: +3VP if an enemy unit was destroyed, +3VP if you control a non-home objective, and +4VP if you captured an enemy-held objective this turn. End battle: +5VP for controlling more non-home objectives."
		"meatgrinder": help.text = "Reward enemy unit destruction, objective control and taking the opponent’s home objective."
		"destroyers-wrath": help.text = "End turn: +3VP if you destroyed an enemy unit. From round two, score +4VP for a non-home objective and +6VP for controlling more objectives; end turn also scores +4VP if enemy losses exceed your previous-turn losses."
		"outmanoeuvre": help.text = "Round 1 end turn: 4VP per non-home objective. Rounds 2–3 Command: 5VP each. Rounds 4–5 end turn: 6VP each. Enemy home objective at any turn end: +10VP."
		"immovable-object": help.text = "End turn: +3VP if you control a central objective. From rounds 2–4 at Command, and round 5 at turn end, score 5VP per controlled non-home objective."
		"delaying-action": help.text = "End turn: +2VP per enemy unit destroyed. From round 2, score +4VP at the checkpoint for any objective other than either home objective, and +3VP at turn end if you control a central and an expansion objective."
		"inescapable-dominion": help.text = "End turn: +4VP if you control at least three objectives. From round 2 at the checkpoint, score +5VP if you control at least two objectives and +4VP if you control more objectives than your opponent. At battle end, score +5VP if you control the opponent's home objective."
		"sabotage": help.text = "Shooting phase: start Sabotage at a non-home objective within range; each unit starting this phase must choose a different objective. It completes at end of turn only if you control that objective. Score +3VP per completed unit, plus +2VP per such unit within range of an objective in enemy territory. From round 2 at the checkpoint, score +4VP if you control any non-home objective."
		"reconnaissance-sweep": help.text = "Score for spreading units across table quarters, destroying enemy units and controlling objectives."
		"secure-asset": help.text = "Start Secure Asset in the Shooting phase at a controlled non-home objective; hold it through end of turn."
	var force_dispositions: Variant = host._selected_official_force_dispositions()
	var default_primary := ""
	if force_dispositions.size() == 2:
		default_primary = host.Combat.Mission.default_primary_mission(str(force_dispositions.get(player, "")), str(force_dispositions.get(3 - player, "")))
	if not default_primary.is_empty() and bool(host.official_primary_matchup_defaults.get(player, false)):
		help.text += "\nThis matchup default is selected from your Force Disposition and your opponent's. The primary dropdown is disabled until you turn this option off."
	elif not force_dispositions.is_empty():
		help.text += "\nThis is a direct primary selection override for your recorded Force Disposition matchup."
	else:
		help.text += "\nEach player scores their own choice. This training setup uses direct primary selection without roster-bound Force Dispositions."

static func assign_attack(host) -> void:
	if host.attack_draft.is_empty() or not host.state.units.has(host.selected) or host.state.units[host.selected].squad != host.attack_draft.squad or host.plan_target.get_selected_id() < 0: return
	var target: Variant = host.plan_target.get_selected_id()
	var choice: Variant = host._plan_weapon_choice()
	if choice.is_empty(): return
	host.attack_draft.entries = _attack_entries_with(host, host.selected, int(target), choice, int(host.plan_amount.value) if host.attack_draft.melee else 1)
	host._refresh()

static func _preferred_weapon_choice_for_model(host, model: int, melee: bool, preferred_choice: Variant) -> Dictionary:
	var options: Array = host.Combat.AttackPlan.Equipment.choices(host.state, model, melee)
	if options.is_empty(): return {}
	if preferred_choice is Dictionary and not preferred_choice.is_empty():
		for option: Dictionary in options:
			if str(option.get("weapon", "")) == str(preferred_choice.get("weapon", "")) and str(option.get("profile", "")) == str(preferred_choice.get("profile", "")):
				return option
	return options[0]

## Returns each unassigned living model in the draft squad whose current weapon
## legally targets `target`, paired with its selected weapon choice.
static func eligible_unassigned_entries_for_target(host, target: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if host.attack_draft.is_empty() or target < 0: return result
	var melee := bool(host.attack_draft.melee)
	var assigned: Dictionary = {}
	for entry: Dictionary in host.attack_draft.entries:
		assigned[int(entry.model)] = true
	var current_choice: Variant = host._plan_weapon_choice()
	var point_blank: bool = not melee and host.Combat.DetachmentStratagems.point_blank_brutality_available(host.state, host._local_player(), host.attack_draft.squad)
	for model: int in host.state.units:
		var unit: Dictionary = host.state.units[model]
		if int(unit.squad) != int(host.attack_draft.squad) or int(unit.get("wounds", 0)) <= 0 or not bool(unit.get("on_battlefield", true)): continue
		if assigned.has(model): continue
		var chosen := _preferred_weapon_choice_for_model(host, model, melee, current_choice)
		if chosen.is_empty(): continue
		var legal: Array = host.Combat.AttackPlan.legal_targets(host.state, model, melee, str(chosen.get("weapon", "")), str(chosen.get("profile", "")), bool(host.attack_draft.get("indirect_shooting", false)), point_blank)
		if legal.has(target):
			result.append({"model": model, "choice": chosen})
	return result

## Squad-default assignment: every not-yet-assigned living model whose
## current weapon legally targets the selected target joins the draft with
## the same entry shape assign_attack produces. Per-model split assignment
## afterwards is unchanged; the authoritative plan validator still gates
## confirmation, so an ineligible model is simply skipped here.
static func assign_all_attack(host) -> void:
	if host.attack_draft.is_empty() or host.plan_target.get_selected_id() < 0: return
	var target := int(host.plan_target.get_selected_id())
	var melee := bool(host.attack_draft.melee)
	var ready_entries := eligible_unassigned_entries_for_target(host, target)
	var added := 0
	for item: Dictionary in ready_entries:
		host.attack_draft.entries = _attack_entries_with(host, int(item.model), target, item.choice, int(host.plan_amount.value) if melee else 1)
		added += 1
	if added > 0: host._refresh()

static func _attack_entries_with(host, model: int, target: int, choice, amount: int) -> Array:
	var equipped: Variant = host.Combat.AttackPlan.Equipment.explicit_loadout(host.state, model, host.attack_draft.melee)
	# Assignment replaces this model/target row; other melee targets are retained.
	var entries: Array = []
	for entry: Dictionary in host.attack_draft.entries:
		if entry.model == model:
			if equipped:
				if host.attack_draft.melee:
					var previous: Variant = host.Combat.AttackPlan.Equipment.select(host.state, model, true, entry.get("weapon", ""), entry.get("profile", ""))
					if previous.has("error"): continue
					if entry.get("weapon", "") == choice.weapon and entry.get("profile", "") != choice.profile: continue
					if not host.Combat.AttackPlan.Traits.extra(choice.stats) and not host.Combat.AttackPlan.Traits.extra(previous.stats) and entry.get("weapon", "") != choice.weapon: continue
				if entry.get("weapon", "") == choice.weapon and (not host.attack_draft.melee or entry.target == target): continue
			elif not host.attack_draft.melee or entry.target == target: continue
		entries.append(entry)
	var row: Variant = {"model": model, "target": target, "amount": amount}
	if equipped:
		row.weapon = choice.weapon
		row.profile = choice.profile
	entries.append(row)
	return entries

static func attack_assignment_lines(host, last: Dictionary) -> Array[String]:
	var lines: Array[String] = []
	for assignment: Dictionary in last.get("assignments", []):
		var model := int(assignment.get("model", -1))
		var target := int(assignment.get("target", -1))
		var model_label := "Model %d" % model
		if host.state.units.has(model):
			var unit: Dictionary = host.state.units[model]
			model_label = "%s · Model %d" % [str(host.state.squads.get(unit.get("squad", -1), {}).get("name", "Unit")), model]
		var target_label: String = str(host.state.squads.get(target, {}).get("name", "Target"))
		var row := "%s → %s" % [model_label, target_label]
		var weapon_id := str(assignment.get("weapon", ""))
		var profile_id := str(assignment.get("profile", ""))
		if not weapon_id.is_empty():
			var option := {}
			if host.state.units.has(model):
				for melee: bool in [false, true]:
					var candidate: Dictionary = host.Combat.AttackPlan.Equipment.select(host.state, model, melee, weapon_id, profile_id)
					if not candidate.has("error"):
						option = candidate
						break
			if not option.is_empty(): row += " · " + str(option.get("label", weapon_id))
			else: row += " · " + weapon_id
		if row not in lines: lines.append(row)
	return lines

static func join(host) -> void:
	if not host.saved_army_mode and host.saved_training_consent.button_pressed:
		host._start_saved_match(false)
		if not host.saved_army_mode or not host.combat_enabled: return
	if host.saved_army_mode:
		if not host.saved_training_consent.button_pressed:
			host.status.text = "Accept the partial rules before joining LAN training."
			return
		host.submitted_army = {}
		host.submitted_army_declaration = {}
		host.saved_army_pickers[2].select(0)
		host.validated_saved_setup = ""
		host.state = host._initial_state()
		host._reset_history()
		host._spawn_pieces()
	var LanInfo := preload("res://scripts/network/lan_connection_info.gd")
	var parsed: Dictionary = LanInfo.parse_address_input(host.address.text, host._selected_lan_port())
	var target_address := str(parsed.address)
	var target_port := int(parsed.port)
	if target_address != host.address.text:
		host.address.text = target_address
	if host.lan_panel != null and target_port != host._selected_lan_port():
		host.lan_panel.set_port(target_port)
	var address_error: String = LanInfo.validate_host_address(target_address)
	if not address_error.is_empty():
		host.status.text = address_error
		return
	var port_error: String = LanInfo.validate_port(target_port)
	if not port_error.is_empty():
		host.status.text = port_error
		return
	var transport_error: String = host.session_transport.start_client(target_address, target_port)
	if not transport_error.is_empty():
		host.status.text = transport_error
		return
	if host.m11_session != null:
		host.m11_session.disable_solo_ai()
		host.m11_session.spectator_requested = false
	host.mode = "client"
	host.awaiting_initial_authoritative_snapshot = true
	host.reconnect_coordinator.record_attempt(target_address, target_port, host.saved_army_mode)
	host.match_session.guest_ready()
	host.selected = -1
	host.status.text = "Connecting…"
	host._refresh()

static func _save_online_server(host, server_text: String) -> void:
	var path := str(host.ui_preferences_path) if host.get("ui_preferences_path") != null else "user://ui_settings.cfg"
	var settings := ConfigFile.new()
	settings.load(path)
	settings.set_value("online", "noray_server", server_text.strip_edges())
	settings.save(path)

static func _online_panel_error(host, message: String) -> void:
	if host.lan_panel != null:
		host.lan_panel.set_online_connecting(false)
		host.lan_panel.set_online_status("failed", message)
	host.status.text = message

static func _prepare_online_client(host) -> String:
	if not host.saved_army_mode and host.saved_training_consent.button_pressed:
		host._start_saved_match(false)
		if not host.saved_army_mode or not host.combat_enabled:
			return "Match setup was cancelled."
	if host.saved_army_mode:
		if not host.saved_training_consent.button_pressed:
			return "Accept the partial rules before joining LAN training."
		host.submitted_army = {}
		host.submitted_army_declaration = {}
		host.saved_army_pickers[2].select(0)
		host.validated_saved_setup = ""
		host.state = host._initial_state()
		host._reset_history()
		host._spawn_pieces()
	return ""

static func start_online_host(host) -> void:
	if host.network_extensions == null:
		_online_panel_error(host, "Online multiplayer is unavailable.")
		return
	var panel = host.lan_panel
	var server_text := str(panel.online_server_text()) if panel != null else ""
	var parsed: Dictionary = NorayClientScript.parse_server_address(server_text)
	if not str(parsed.get("error", "")).is_empty():
		_online_panel_error(host, str(parsed.error))
		return
	if not host.saved_army_mode and host.saved_training_consent.button_pressed:
		host._start_saved_match(false)
		if not host.saved_army_mode or not host.combat_enabled:
			return
	if host.saved_army_mode and not host.saved_training_consent.button_pressed:
		_online_panel_error(host, "Accept the partial rules before starting online training.")
		return
	var initial: Variant = host._initial_state()
	if initial.has("error"):
		_online_panel_error(host, str(initial.error))
		return
	_save_online_server(host, server_text)
	var error: String = host.network_extensions.begin_online_host(str(parsed.address), int(parsed.port))
	if not error.is_empty():
		_online_panel_error(host, error)
		return
	if panel != null:
		panel.set_online_connecting(true)
		panel.set_online_status("registering_host", "")
	host.status.text = "Registering with Noray…"

static func start_online_join(host, role: String = "player") -> void:
	if host.network_extensions == null:
		_online_panel_error(host, "Online multiplayer is unavailable.")
		return
	var panel = host.lan_panel
	var server_text := str(panel.online_server_text()) if panel != null else ""
	var parsed: Dictionary = NorayClientScript.parse_server_address(server_text)
	if not str(parsed.get("error", "")).is_empty():
		_online_panel_error(host, str(parsed.error))
		return
	var room_code := str(panel.online_room_code()) if panel != null else ""
	if room_code.strip_edges().is_empty():
		_online_panel_error(host, "Room code is required.")
		return
	var prepare_error := _prepare_online_client(host)
	if not prepare_error.is_empty():
		_online_panel_error(host, prepare_error)
		return
	_save_online_server(host, server_text)
	var error: String = host.network_extensions.begin_online_join(str(parsed.address), int(parsed.port), room_code, role)
	if not error.is_empty():
		_online_panel_error(host, error)
		return
	if panel != null:
		panel.set_online_connecting(true)
		panel.set_online_status("connecting", "")
	host.status.text = "Connecting via room code…"

static func cancel_online(host) -> void:
	if host.network_extensions != null:
		host.network_extensions.cancel_online()
	if host.lan_panel != null:
		host.lan_panel.set_online_connecting(false)
		host.lan_panel.set_online_status("cancelled", "")
	if host.mode == "host" or host.mode == "client" or host.awaiting_initial_authoritative_snapshot:
		host._offline("Online connection cancelled.")
	else:
		host.status.text = "Online connection cancelled."

static func start_online_client_transport(host, target_address: String, target_port: int, local_port: int, mode: String) -> String:
	var ext = host.network_extensions
	if ext == null:
		return "Online multiplayer is unavailable."
	var transport_error: String = host.session_transport.start_client_bound(target_address, target_port, local_port)
	if not transport_error.is_empty():
		return transport_error
	if host.m11_session != null:
		host.m11_session.disable_solo_ai()
		host.m11_session.spectator_requested = str(ext.online_role) == "spectator"
	host.mode = "client"
	host.awaiting_initial_authoritative_snapshot = true
	var target_oid := str(ext.online_pending_oid) if str(ext.online_role) != "host" else str(ext.online_room_oid)
	if host.reconnect_coordinator != null:
		host.reconnect_coordinator.record_attempt(str(ext.online_noray_host), int(ext.online_noray_port), host.saved_army_mode, {
			"connection_mode": "noray",
			"noray_host": str(ext.online_noray_host),
			"noray_port": int(ext.online_noray_port),
			"host_oid": target_oid,
			"role": str(ext.online_role),
			"transport_mode": mode,
			"address": target_address,
			"port": target_port,
		})
	host.match_session.guest_ready()
	host.selected = -1
	host.status.text = "Connecting…"
	if host.lan_panel != null:
		host.lan_panel.set_online_connecting(false)
		host.lan_panel.set_online_transport_mode(mode)
	host._refresh()
	return ""

static func reconnect_online(host, saved_target: Dictionary) -> void:
	var noray_host := str(saved_target.get("noray_host", saved_target.get("address", "")))
	var noray_port := int(saved_target.get("noray_port", 8890))
	var room_code := str(saved_target.get("host_oid", saved_target.get("room_oid", "")))
	var role := str(saved_target.get("role", "player"))
	if bool(saved_target.get("saved_army_mode", false)) and not host.saved_army_mode:
		host._start_saved_match(false)
	var prepare_error := _prepare_online_client(host)
	if not prepare_error.is_empty():
		_online_panel_error(host, prepare_error)
		return
	if host.lan_panel != null:
		host.lan_panel.set_mode("online")
		host.lan_panel.set_online_server(noray_host if noray_port == 8890 else "%s:%d" % [noray_host, noray_port])
		host.lan_panel.set_online_room_code(room_code)
		host.lan_panel.set_online_connecting(true)
	var error: String = host.network_extensions.begin_online_join(noray_host, noray_port, room_code, role)
	if not error.is_empty():
		_online_panel_error(host, error)
		return
	if host.lan_panel != null:
		host.lan_panel.set_online_status("connecting", "")
	host.status.text = "Reconnecting to online room %s…" % room_code

static func request_saved_army(host, selection: Dictionary) -> void:
	if host.mode != "host" or not host.saved_army_mode or not host.match_session.accepts_guest_command(host.multiplayer.get_remote_sender_id()): return
	var submitted_selection := selection
	var formation: Dictionary = {}
	if selection.has("packet_version") or selection.has("selection") or selection.has("formation"):
		if selection.size() != 3 or int(selection.get("packet_version", -1)) != 1 or not selection.get("selection", null) is Dictionary or not selection.get("formation", null) is Dictionary:
			host._feedback(2, "The submitted army and formation packet is invalid.")
			return
		submitted_selection = selection.selection
		formation = selection.formation.duplicate(true)
	if not host.TrainingRoster.valid_match_formation_declaration(formation):
		host._feedback(2, "The submitted Warlord or Leader references are invalid.")
		return
	var report: Variant = host.TrainingRoster.admit_current_catalog(host._gameplay_roster(submitted_selection))
	if not report.error.is_empty():
		host._feedback(2, report.error)
		return
	if host.state.phase != "army_selection":
		if host.state.has("saved_army_setup") and host._selection_digest(report.selection) == host._selection_digest(host.state.saved_army_setup.armies[2]): host._broadcast()
		else: host._feedback(2, "The list does not match this match's locked selection.")
		return
	host.pending_armies[2] = report.selection
	host.pending_army_declarations[2] = formation
	host._try_saved_armies()

static func reset_history(host) -> void:
	host.local_handoff_last_owner = 0
	if host.local_player_handoff != null: host.local_player_handoff.hide()
	host.compact_army_override = false
	host.preparation_camera_layout_area = Rect2()
	if host.combat_hud != null: host.combat_hud.set_asset_warning("")
	for record: Dictionary in host.casualty_tweens.values(): record.tween.kill()
	host.casualty_tweens.clear()
	host.attack_feedback.reset()
	host.combat_tray.reset()
	host._clear_placement_feedback()
	host._stop_camera_motion()
	host.last_camera_key = ""
	host.last_camera_area = Rect2()
	host.camera_manual_override = false
	if host.camera != null:
		host.pivot.position = Vector3.ZERO
		var board_size: Vector2 = host.Rules.half_board(host.state) * 2.0
		host.zoom = maxf(18.0, maxf(board_size.x, board_size.y) * 0.82)
		host._update_camera()
	host.journal.storage_directory = host.match_journal_directory
	host.journal.reset(host.state)
	host.autosave_error = ""
	if host.history_panel != null: host.history_panel.show_page(host.journal.page())

static func rematch_local(host, directory: String = MatchResult.DIRECTORY) -> bool:
	if host.mode != "local" or not host.combat_enabled or int(host.state.get("test_winner", 0)) not in [-1, 1, 2]: return false
	var candidate: Variant = host.MatchRestart.build(host._save_config(), host.state)
	if candidate.has("error"):
		host.match_result_panel.show_notice(candidate.error)
		return false
	var saved: Variant = host._save_final_result(directory)
	if not saved.error.is_empty(): return false
	var save_target_notice: Variant = host._prepare_new_match_save_target()
	host.state = candidate
	host.attack_draft = {}
	host.selected = -1
	host.host_session = {}
	host.board_presentation_state.clear()
	host.rng.randomize()
	host._reset_history()
	host._spawn_pieces()
	host.match_result_panel.show_notice("")
	host.status.text = "New local match · same armies and options."
	if not save_target_notice.is_empty(): host.status.text += " " + save_target_notice
	host.gameplay_scroll.scroll_vertical = 0
	host._dismiss_home(1)
	return true

static func on_server_disconnected(host) -> void:
	var preserved_target := {}
	if host.mode == "client" and not host.awaiting_initial_authoritative_snapshot and host.reconnect_coordinator.has_target():
		preserved_target = host.reconnect_coordinator.snapshot_target()
	var message := "Host disconnected. Reconnect when ready or review the local preview." if not preserved_target.is_empty() else "Host disconnected. Local preview restored."
	host._offline(message)
	if not preserved_target.is_empty():
		host.reconnect_coordinator.restore_target(preserved_target)
		host._layout_ui()

static func reconnect_last_lan_host(host) -> void:
	if not host.reconnect_coordinator.has_target():
		return
	var saved_target: Dictionary = host.reconnect_coordinator.snapshot_target()
	if str(saved_target.get("connection_mode", "direct")) == "noray":
		reconnect_online(host, saved_target)
		return
	if host.address != null:
		host.address.text = str(saved_target.get("address", "127.0.0.1"))
	if host.lan_panel != null:
		host.lan_panel.set_mode("direct")
		host.lan_panel.set_port(int(saved_target.get("port", host.PORT)))
	if bool(saved_target.get("saved_army_mode", false)) and not host.saved_army_mode:
		host._start_saved_match(false)
	host._join()

static func release_reserved_lan_seat(host) -> void:
	if host.mode != "host":
		return
	var error: String = host.match_session.release_reserved_seat(Callable(host, "_save_snapshot"), str(host.state.get("phase", "")))
	if not error.is_empty():
		host.status.text = "Could not release seat reservation: " + error
	else:
		host.status.text = "Seat 2 reservation cleared. Waiting for Player 2 to join."
	host._refresh()

static func export_match_replay(host, output_path: String = "") -> Dictionary:
	if host.mode == "client":
		var msg := "Only the local player or LAN host can export a replay bundle."
		if host.history_panel != null: host.history_panel.show_replay_status(msg, true)
		if host.match_result_panel != null and host.match_result_panel.visible: host.match_result_panel.show_notice(msg)
		return {"error": msg}
	var MatchReplay := preload("res://scripts/match_replay.gd")
	var exported: Dictionary = MatchReplay.export_from_journal(host.journal, output_path)
	var err := str(exported.get("error", ""))
	if not err.is_empty():
		if host.history_panel != null: host.history_panel.show_replay_status(err, true)
		if host.match_result_panel != null and host.match_result_panel.visible: host.match_result_panel.show_notice(err)
		return exported
	var notice := "Replay exported locally: %s" % str(exported.get("path", ""))
	if host.history_panel != null: host.history_panel.show_replay_status(notice, false)
	if host.match_result_panel != null and host.match_result_panel.visible: host.match_result_panel.show_notice(notice)
	if host.saved_results_browser != null: host.saved_results_browser.refresh_records()
	return exported

static func watch_latest_replay(host) -> String:
	var MatchReplay := preload("res://scripts/match_replay.gd")
	if host.mode == "client":
		var msg := "Exit the LAN session before launching replay playback."
		if host.history_panel != null: host.history_panel.show_replay_status(msg, true)
		return msg
	var exported: Dictionary = export_match_replay(host)
	var err := str(exported.get("error", ""))
	if not err.is_empty():
		return err
	return open_replay_file(host, str(exported.get("path", "")))

static func open_replay_file(host, path: String) -> String:
	if host.mode != "local":
		var msg := "Disconnect from LAN before launching read-only replay playback."
		host.status.text = msg
		if host.saved_results_browser != null: host.saved_results_browser.notice.text = msg
		return msg
	var err: String = host.replay_controller.open_bundle(host, path)
	if not err.is_empty():
		host.status.text = err
		if host.history_panel != null: host.history_panel.show_replay_status(err, true)
		if host.saved_results_browser != null: host.saved_results_browser.notice.text = err
		return err
	return ""
