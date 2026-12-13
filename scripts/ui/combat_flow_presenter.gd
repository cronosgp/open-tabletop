extends RefCounted
## `_refresh_contact_flow` extracted from main.gd; the host owns controls and state.

static func refresh_contact_flow(host) -> void:
	host.contact_reference.visible = host.combat_enabled and host.state.phase in ["charge", "fight"]
	host.contact_flow.visible = host.contact_reference.visible and (host.action_groups.contact.container.visible or host.action_groups.attack.container.visible or host.action_groups.phase.container.visible)
	if not host.contact_reference.visible: return
	var pending: bool = not host.state.pending_contact.is_empty()
	var steps: Array[String] = ["Unit", "Roll", "Targets", "Place", "Confirm"]
	var stage := 0
	var message := "Choose a unit, then Roll charge."
	if host.state.phase == "charge":
		host.action_groups.contact.container.get_child(0).text = "Charge"
		host.contact_reference.text = host.KeywordGlossary.describe_charge_roll() + "\n\n" + host.KeywordGlossary.describe_contact_action("charge")
		if host.state.units.has(host.selected) and host.Combat.charge_declaration_error(host.state, host._local_player(), host.selected, host.state.revision).is_empty(): stage = 1
		var charge_squad: Variant = int(host.state.units[host.selected].get("squad", -1)) if host.state.units.has(host.selected) else int(host.state.pending_charge.get("squad", -1))
		var charge_take_draft: Variant = host._charge_take_to_skies_draft(charge_squad)
		var charge_take_pending: bool = not charge_take_draft.is_empty()
		var charge_take_available: bool = host.state.units.has(host.selected) and host.state.units[host.selected].owner == host._local_player() and host.state.pending_charge.is_empty() and host.state.pending_contact.is_empty() and host.Combat.Terrain.squad_can_fly(host.state, charge_squad) and host.Combat.charge_declaration_error(host.state, host._local_player(), host.selected, host.state.revision).is_empty()
		if not charge_take_pending and charge_squad != host.take_to_skies_charge_draft_squad: host.take_to_skies_charge_choice.set_pressed_no_signal(false)
		host.take_to_skies_charge_draft_squad = charge_squad
		var charge_has_hover: Variant = host.Combat.Terrain.squad_has_hover(host.state, charge_squad)
		host.take_to_skies_charge_choice.text = "Take to the Skies • HOVER (no −2 in)" if charge_has_hover else "Take to the Skies • −2 in max Charge"
		host.take_to_skies_charge_choice.visible = charge_take_available or charge_take_pending
		host.take_to_skies_charge_choice.disabled = not charge_take_available or host._match_actor() != host._local_player() or (host.mode == "host" and host.guest_id == 0)
		if charge_take_pending:
			host.take_to_skies_charge_choice.set_pressed_no_signal(true)
			var charge_penalty: Variant = float(charge_take_draft.get("take_to_skies_penalty", host.Combat.Terrain.take_to_skies_penalty(host.state, charge_squad, true)))
			host.contact_reference.text += "\n\nTAKE TO THE SKIES DECLARED • " + ("HOVER: no maximum-distance reduction" if charge_penalty == 0.0 else "maximum distance reduced by 2 inches") + " • FLY models pass through models and terrain"
		elif charge_take_available and host.take_to_skies_charge_choice.button_pressed:
			host.contact_reference.text += "\n\nREADY TO DECLARE TAKE TO THE SKIES • " + ("HOVER: no maximum-distance reduction" if charge_has_hover else "maximum Charge distance reduced by 2 inches for every model")
		elif not charge_take_available:
			host.take_to_skies_charge_choice.set_pressed_no_signal(false)
		if not host.state.pending_charge.is_empty():
			stage = 2
			message = "%d\" rolled · mark targets, then Begin placement." % int(host.state.pending_charge.maximum)
			if not host.state.pending_charge.targets.is_empty(): stage = 3
			var seen: Array[int] = []
			var blocked_targets: Dictionary = {}
			for model: int in host.state.units:
				var unit: Dictionary = host.state.units[model]
				if unit.owner == host._match_actor() or unit.wounds <= 0 or not unit.get("on_battlefield", true) or int(unit.squad) in seen: continue
				var squad := int(unit.squad)
				seen.append(squad)
				if not host.charge_target_buttons.has(squad):
					var button := CheckButton.new()
					button.clip_text = false
					button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
					button.custom_minimum_size.y = 36
					host.charge_targets.add_child(button)
					button.toggled.connect(func(_checked: bool): host._request_charge_target(int(button.get_meta("model"))))
					host.charge_target_buttons[squad] = button
				var button: CheckButton = host.charge_target_buttons[squad]
				button.set_meta("model", model)
				button.visible = true
				var error: Variant = host.Combat.charge_target_error(host.state, host._local_player(), model, host.state.revision)
				button.disabled = not error.is_empty() or (host.mode == "host" and host.guest_id == 0)
				button.text = "%s · #%d" % [host.state.squads[squad].name, squad]
				button.set_pressed_no_signal(squad in host.state.pending_charge.targets)
				button.tooltip_text = button.text + "\n" + (error if not error.is_empty() else "Toggle this charge target. Final placement still requires validation.")
				if not error.is_empty():
					if not blocked_targets.has(error): blocked_targets[error] = []
					blocked_targets[error].append(host.state.squads[squad].name)
				host.contact_reference.text += "\n\n%s: %s" % [button.text, error if not error.is_empty() else ("Selected" if button.button_pressed else "Available to select")]
			for squad: int in host.charge_target_buttons:
				if squad not in seen: host.charge_target_buttons[squad].visible = false
			var target_notes: Array[String] = []
			for error: String in blocked_targets:
				target_notes.append("%s · %s" % [", ".join(blocked_targets[error]), error])
			host.charge_target_notes.text = "\n".join(target_notes)
			host.charge_target_notes.tooltip_text = host.charge_target_notes.text
			host.charge_target_notes.visible = not target_notes.is_empty()
			host.charge_targets.move_child(host.charge_target_notes, -1)
	else:
		host.charge_target_notes.visible = false
		host.take_to_skies_charge_choice.visible = false
		host.take_to_skies_charge_choice.set_pressed_no_signal(false)
		host.take_to_skies_charge_draft_squad = -1
		steps = ["Unit", "Pile-in", "Attacks", "Consolidate"]
		var titles := {"pile_in": "Pile-in", "attacks": "Melee attacks", "consolidation_reaction": "Reaction attacks", "consolidate": "Consolidation", "complete": "Fight complete"}
		var title: String = titles.get(str(host.state.fight_step), "Fight")
		host.action_groups.contact.container.get_child(0).text = title
		stage = {"pile_in": 1, "attacks": 2, "consolidation_reaction": 2, "consolidate": 3, "complete": 4}.get(str(host.state.fight_step), 0)
		if host.state.fight_step != "complete" and not pending and host.attack_draft.is_empty() and not host.MainScreenFlow.unit_choice_error(host, host.selected).is_empty(): stage = 0
		message = title + ": choose a unit in the current priority queue."
		if host.state.fight_step in ["pile_in", "consolidate"]: message = "Choose a unit and begin placement, or decline this optional step."
		elif host.state.fight_step in ["attacks", "consolidation_reaction"]: message = "Choose a unit, then Plan attacks."
		elif host.state.fight_step == "complete": message = "Fight complete. Continue to the next step."
		if host.state.fight_step in ["attacks", "consolidation_reaction"] and host.end_button.disabled and host.action_groups.attack.container.visible:
			host.action_groups.phase.container.visible = false
		host.contact_reference.text = host.KeywordGlossary.describe_phase("fight", str(host.state.fight_step)) + "\n\n" + host.KeywordGlossary.describe_contact_action("fight", str(host.state.fight_step))
	if pending:
		if host.state.phase == "charge": stage = 3
		message = "Select each model, choose its destination height, then right-click. Confirm when every model is placed."
		var vertical_ignored: bool = (str(host.state.pending_contact.get("kind", "")) == "charge" and bool(host.state.pending_contact.get("take_to_skies", false)) and host.state.units.has(host.selected) and host.Combat.Terrain.has_keyword(host.state.units[host.selected], ["fly"])) or (host.state.units.has(host.selected) and bool(host.state.squads.get(int(host.state.units[host.selected].get("squad", -1)), {}).get("reiver_grapnel_launchers", false)))
		host.contact_reference.text += "\n\nDESTINATION HEIGHT • " + ("vertical distance is ignored for this model" if vertical_ignored else "vertical distance and supported wall access apply")
		var contact_locked: Variant = host.state.pending_contact.get("locked", {})
		if contact_locked.has(host.selected):
			var locked_reason := "Model %d is locked in base contact — select an unlocked model or Confirm." % host.selected
			host._action_reason("contact", locked_reason)
			host.contact_reference.text += "\n\n" + locked_reason
		var error: Variant = host.Combat.ContactActions.final_error(host.state)
		host.confirm_contact_button.disabled = host.confirm_contact_button.disabled or not error.is_empty()
		if not error.is_empty():
			host._action_reason("contact", error)
			host.contact_reference.text += "\n\nPlacement blocked: " + error
		else:
			if host.state.phase == "charge": stage = 4
			message = "Preview valid. Confirm placement, or keep adjusting models."
		host.charge_button.visible = false
	if host.mode != "local" and host._match_actor() != host._local_player():
		message = "Waiting for player %d to resolve this step." % host._match_actor()
		host.charge_targets.visible = false
	host.contact_flow.configure(steps, stage, message)

static func refresh_defense_steps(host, allocating: bool, hazard: bool, eligible_models: Array[int]) -> void:
	# Selection can rebuild this list from a child's pressed signal. Detach now,
	# but let the emitter finish before its subtree is destroyed.
	for card: Node in host.recipient_cards.get_children():
		host.recipient_cards.remove_child(card)
		card.queue_free()
	host.recipient_scroll.visible = allocating
	host.defense_reference.visible = allocating
	host.defense_steps.visible = allocating
	host.defense_picker.visible = allocating
	host.defense_picker.clear()
	if not allocating: return
	host.defense_picker.add_item("Choose an eligible model…", -1)
	# OptionButton auto-assigns -1 IDs; explicitly set the prompt's sentinel.
	host.defense_picker.set_item_id(0, -1)
	var eligible := eligible_models
	var equipment_hints: Variant = host._distinctive_model_equipment(eligible)
	var desired_card_height := 0.0
	for model: int in eligible:
		var unique_equipment: Array[String] = equipment_hints.get(model, [])
		desired_card_height += 60.0 if not unique_equipment.is_empty() else 44.0
	host.recipient_scroll.custom_minimum_size.y = minf(132.0, maxf(44.0, desired_card_height))
	for model: int in eligible:
		host.defense_picker.add_item(host._model_choice_label(model), model)
		host.defense_picker.set_item_tooltip(host.defense_picker.item_count - 1, host._model_choice_label(model))
		if model == host.selected: host.defense_picker.select(host.defense_picker.item_count - 1)
		var card_text: Variant = "%s%s · %d/%d wounds" % ["✓ " if model == host.selected else "", host._model_role_label(model), int(host.state.units[model].wounds), int(host.state.units[model].max_wounds)]
		var consequence := ""
		if model == host.selected and not hazard and str(host.state.get("pending_attack", {}).get("current", {}).get("phase", "")) == "damage":
			consequence = host._allocation_consequence(host._damage_allocation_preview(model, host.state.pending_attack.current))
			if not consequence.is_empty(): card_text += "\n" + consequence
		var unique_equipment: Array[String] = equipment_hints.get(model, [])
		if not unique_equipment.is_empty():
			var visible_equipment: Array[String] = []
			for index in range(mini(2, unique_equipment.size())): visible_equipment.append(unique_equipment[index])
			if unique_equipment.size() > visible_equipment.size(): visible_equipment.append("+%d more" % (unique_equipment.size() - visible_equipment.size()))
			card_text += "\nUnique: " + " · ".join(visible_equipment)
		var card_row := HBoxContainer.new()
		card_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card_row.add_theme_constant_override("separation", 8)
		host.recipient_cards.add_child(card_row)
		var wound_mark: Variant = host.CombatSymbol.new()
		var wounds_remaining: Variant = int(host.state.units[model].wounds)
		var wounds_maximum: Variant = maxi(1, int(host.state.units[model].max_wounds))
		wound_mark.kind = "Wounds remaining"
		wound_mark.remaining = wounds_remaining
		wound_mark.maximum = wounds_maximum
		wound_mark.tooltip_text = "%d of %d wounds remaining." % [wounds_remaining, wounds_maximum]
		if wounds_maximum > 6: wound_mark.tooltip_text += " The mark shows the proportion; the numbers are exact."
		wound_mark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		card_row.add_child(wound_mark)
		var card_revision: Variant = int(host.state.revision)
		var card_actor: Variant = host._match_actor()
		var card: Variant = host._button(card_row, card_text, func():
			if int(host.state.revision) != card_revision or host._match_actor() != card_actor or host._local_player() != card_actor: return
			var current_eligible: Array[int] = host.Combat.Hazard.eligible(host.state) if hazard else host.Combat.Allocation.eligible(host.state)
			if model not in current_eligible: return
			host.selected = model
			host._refresh()
		)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.custom_minimum_size.y = (78 if not consequence.is_empty() else 60) if not unique_equipment.is_empty() else (62 if not consequence.is_empty() else 44)
		card.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		card.tooltip_text = host._model_choice_label(model) + ("\nUnique equipment: " + ", ".join(unique_equipment) if not unique_equipment.is_empty() else "") + ("\n" + consequence if not consequence.is_empty() else "") + "\nSelect this recipient, then confirm allocation."
		card.disabled = host._match_actor() != host._local_player() or (host.mode == "host" and host.guest_id == 0)
	host.defense_picker.disabled = host._match_actor() != host._local_player() or (host.mode == "host" and host.guest_id == 0)
	var stage: Variant = "Allocate Hazardous wounds" if hazard else str(host.state.pending_attack.current.phase)
	var instruction := "Choose an eligible model, then confirm one damaging attack. The listed models reflect current allocation priority."
	if stage == "precision":
		stage = "1 • Optional Precision"
		instruction = "Attacker: choose a visible character and confirm, or decline Precision."
	elif stage == "order":
		stage = "2 • Defense group order"
		instruction = "Defender: choose a model from the next group. Confirm each group before saves are rolled."
	elif not hazard:
		stage = "3 • Allocate damage"
		if host.state.pending_attack.current.steps[host.state.pending_attack.current.cursor].kind == "devastating": instruction = "Choose an eligible recipient for Devastating Wounds. This packet allows no save; listed models reflect current allocation priority."
	else: instruction = "Choose and confirm one Hazardous mortal wound recipient. Priority: wounded non-Characters, other non-Characters, wounded Characters, then other Characters."
	host.defense_steps.text = "%s\nPlayer %d decides. %s" % [stage, host._match_actor(), instruction]
	host.defense_steps.text += "\nSelected: " + (host._model_choice_label(host.selected) if host.selected in eligible else "no eligible model")
	if not hazard: host.defense_steps.text += "\nTarget unit: " + host.state.squads[host.state.pending_attack.current.target].name
	host.defense_reference.text = host.defense_steps.text
	var compact_stage: String = str(stage).trim_prefix("1 • ").trim_prefix("2 • ").trim_prefix("3 • ")
	var compact_instruction := "Choose a recipient, then confirm."
	if stage == "1 • Optional Precision": compact_instruction = "Choose a character, or skip Precision."
	elif stage == "2 • Defense group order": compact_instruction = "Choose the next group before saves."
	elif hazard: compact_instruction = "Choose a recipient for 1 mortal wound."
	elif stage == "3 • Allocate damage" and host.state.pending_attack.current.steps[host.state.pending_attack.current.cursor].kind == "devastating": compact_instruction = "No save · choose a recipient."
	host.defense_steps.text = "%s\nPlayer %d decides. %s" % [compact_stage, host._match_actor(), compact_instruction]
	if not hazard: host.defense_steps.text += "\n" + host.state.squads[host.state.pending_attack.current.target].name
	if host.selected in eligible: host.defense_steps.text += "\nSelected: " + host._model_choice_label(host.selected)
	if host.selected in eligible and not hazard and host.state.pending_attack.current.phase == "damage":
		var preview: Variant = host._damage_allocation_preview(host.selected, host.state.pending_attack.current)
		host.defense_steps.text += "\n" + preview
		host.defense_reference.text += "\n" + preview

static func refresh_dice_visual(host, last: Dictionary) -> void:
	host._refresh_dice_audit()
	var signature := str(hash(var_to_str(last)))
	if signature == host.dice_visual_signature: return
	host.dice_visual_signature = signature
	host.dice_toggle.set_pressed_no_signal(false)
	host.dice_visual.visible = false
	for child in host.dice_visual_rolls.get_children():
		host.dice_visual_rolls.remove_child(child)
		child.queue_free()
	host.dice_visual_omitted = 0
	var shown := 0
	for pool: Dictionary in last.get("pools", []):
		for record: Dictionary in pool.get("attack_generation", []):
			for value: int in record.get("rolls", []):
				shown += host._add_die_tile("A D6", value, Color("7654a3"), shown)
			var attack_note := "A %s → %d attacks" % [str(record.get("expression", "?")), int(record.get("total", record.get("value", 0)))]
			if not record.get("rolls", []).is_empty(): attack_note = "A %s: D6 %s → %d attacks" % [str(record.get("expression", "?")), str(record.rolls), int(record.get("total", record.get("value", 0)))]
			if int(record.get("bonus", 0)) > 0: attack_note += " (%d + %d bonus)" % [int(record.get("value", 0)), int(record.bonus)]
			host._add_die_note(attack_note)
		if pool.has("final_hit_rolls"):
			var final_hits: Array = pool.final_hit_rolls
			for index in range(final_hits.size()):
				var value: int = int(final_hits[index])
				var outcome: Variant = host._recorded_roll_outcome(pool, "hit_outcomes", index, value)
				if outcome.is_empty(): shown += host._add_die_tile("HIT", value, Color("327c96"), shown)
				else:
					var hit: Variant = host._roll_outcome_visual("hit", outcome)
					shown += host._add_die_tile(str(hit.label), value, hit.color, shown, str(hit.symbol))
		else:
			for value: int in pool.get("hit_rolls", []): shown += host._add_die_tile("HIT", value, Color("327c96"), shown)
		if pool.has("final_wound_rolls"):
			var final_wounds: Array = pool.final_wound_rolls
			for index in range(final_wounds.size()):
				var value: int = int(final_wounds[index])
				var outcome: Variant = host._recorded_roll_outcome(pool, "wound_outcomes", index, value)
				if outcome.is_empty(): shown += host._add_die_tile("WOUND", value, Color("8a6635"), shown)
				else:
					var wound: Variant = host._roll_outcome_visual("wound", outcome)
					shown += host._add_die_tile(str(wound.label), value, wound.color, shown, str(wound.symbol))
		else:
			for value: int in pool.get("wound_rolls", []): shown += host._add_die_tile("WOUND", value, Color("8a6635"), shown)
		var saves: Array = pool.get("save_rolls", [])
		for index in range(saves.size()):
			var value: int = int(saves[index])
			var outcome: Variant = host._recorded_roll_outcome(pool, "save_outcomes", index, value)
			if outcome.is_empty(): shown += host._add_die_tile("SAVE", value, Color("526d52"), shown)
			else:
				var save_visual: Variant = host._roll_outcome_visual("save", outcome)
				shown += host._add_die_tile(str(save_visual.label), value, save_visual.color, shown, str(save_visual.symbol), not bool(outcome.get("success", false)))
		for record: Dictionary in pool.get("damage_rolls", []):
			for value: int in record.get("rolls", []):
				shown += host._add_die_tile("D6", value, Color("9a4d45"), shown)
			var damage_note := "Damage %s → %d" % [str(record.get("expression", "?")), int(record.get("value", 0))]
			if not record.get("rolls", []).is_empty(): damage_note = "Damage %s: D6 %s → %d" % [str(record.get("expression", "?")), str(record.rolls), int(record.get("value", 0))]
			host._add_die_note(damage_note)
		for prevention: Dictionary in pool.get("prevention_rolls", []):
			var prevention_rolls: Array = prevention.get("rolls", [])
			for index in range(prevention_rolls.size()):
				var value: int = int(prevention_rolls[index])
				var outcome: Variant = host._recorded_roll_outcome(prevention, "roll_outcomes", index, value)
				if outcome.is_empty(): shown += host._add_die_tile("FNP", value, Color("526d52"), shown)
				else:
					var prevention_visual: Variant = host._roll_outcome_visual("prevention", outcome)
					shown += host._add_die_tile(str(prevention_visual.label), value, prevention_visual.color, shown, str(prevention_visual.symbol))
			if not prevention.get("rolls", []).is_empty(): host._add_die_note(host._prevention_roll_note(prevention))
	var hazard: Dictionary = last.get("hazardous", {})
	for value: int in hazard.get("rolls", []): shown += host._add_die_tile("HAZ", value, Color("7654a3"), shown)
	if not hazard.get("rolls", []).is_empty(): host._add_die_note("Hazardous: %s → %d mortal wounds" % [str(hazard.rolls), int(hazard.get("total", 0))])
	for prevention: Dictionary in hazard.get("prevention", []):
		var prevention_rolls: Array = prevention.get("rolls", [])
		for index in range(prevention_rolls.size()):
			var value: int = int(prevention_rolls[index])
			var outcome: Variant = host._recorded_roll_outcome(prevention, "roll_outcomes", index, value)
			if outcome.is_empty(): shown += host._add_die_tile("FNP", value, Color("526d52"), shown)
			else:
				var prevention_visual: Variant = host._roll_outcome_visual("prevention", outcome)
				shown += host._add_die_tile(str(prevention_visual.label), value, prevention_visual.color, shown, str(prevention_visual.symbol))
		if not prevention.get("rolls", []).is_empty(): host._add_die_note(host._prevention_roll_note(prevention))
	if host.dice_visual_omitted > 0: host._add_die_note("Showing the first %d faces. %d more are in the combat tray." % [shown, host.dice_visual_omitted])
	if shown == 0:
		var none := Label.new()
		none.text = "No rolled dice in this result (for example, Torrent attacks)."
		host.dice_visual_rolls.add_child(none)

static func refresh_decision(host) -> void:
	host.decision_view = {}
	host._refresh_tactical_opportunity_cue()
	host.decision_label.visible = true
	host.decision_label.tooltip_text = host.KeywordGlossary.describe_phase(str(host.state.get("phase", "")), str(host.state.get("fight_step", ""))) if host.combat_enabled else "Local movement preview. Choose a combat exercise to see the supported 11e phase flow."
	if host.combat_enabled:
		var pending_state_error: Variant = host.Combat.MatchActor.pending_state_error(host.state)
		if not pending_state_error.is_empty():
			host.objective_summary.visible = false
			host.combat_hud.set_mission_available(false)
			host.decision_label.text = "MATCH STATE INVALID • resume a valid save or start a new match."
			host.decision_label.tooltip_text = pending_state_error
			host.combat_hud.set_steps(str(host.state.get("phase", "")), int(host.state.get("round", 0)), int(host.state.get("active", 1)), -1)
			return
	if host.combat_enabled != host.ui_combat_enabled:
		host.match_tabs.current_tab = 1 if host.combat_enabled else 0
		host.ui_combat_enabled = host.combat_enabled
		if host.combat_enabled: host.command_panel_open = true
	host.objective_summary.visible = host.combat_enabled and (host.Combat.Objectives.training(host.state) or host.Combat.Mission.enabled(host.state)) and host.state.phase != "army_selection"
	host.combat_hud.set_mission_available(host.objective_summary.visible)
	if host.objective_summary.visible:
		host.combat_hud.set_score_text("P1 %d VP · %d CP   P2 %d VP · %d CP" % [host.state.mission.scores[1], int(host.state.get("cp", {}).get(1, 0)), host.state.mission.scores[2], int(host.state.get("cp", {}).get(2, 0))])
		host.objective_summary.tooltip_text = host._mission_overview_copy()
		if host.tactical_overlay_content == host.mission_overview_scroll: host._refresh_mission_overview()
	if host.round_receipt_panel != null:
		var phase_name := str(host.state.get("phase", ""))
		var stratagems_pending: Variant = host.Combat.Stratagems.pending(host.state)
		var pending_attack_value: Variant = host.state.get("pending_attack", {})
		var pending_hazard_value: Variant = host.state.get("pending_hazard", {})
		var show_receipt: bool = host.objective_summary.visible \
			and phase_name in ["start_turn", "command"] \
			and int(host.Combat.UnitActions.setup_actor(host.state)) <= 0 \
			and stratagems_pending.is_empty() \
			and (typeof(pending_attack_value) != TYPE_DICTIONARY or (pending_attack_value as Dictionary).is_empty()) \
			and (typeof(pending_hazard_value) != TYPE_DICTIONARY or (pending_hazard_value as Dictionary).is_empty())
		if show_receipt: host.round_receipt_panel.present(host.MissionPresenter.round_receipt(host.state, host.Combat))
		else: host.round_receipt_panel.visible = false
	if not host.combat_enabled:
		host.combat_hud.set_round("Preview")
		host.combat_hud.set_steps("", 0, 0)
		host.decision_label.text = "Choose a mode from the title screen to begin."
		host.decision_label.tooltip_text = "No exercise is running. Choose a mode from the title screen to begin."
		return
	var setup_owner: Variant = host.Combat.UnitActions.setup_actor(host.state)
	host.combat_hud.set_steps("setup" if setup_owner > 0 else str(host.state.phase), int(host.state.round), int(host.state.get("active", 1)), host._match_actor())
	if host.state.phase == "army_selection":
		host.match_tabs.current_tab = 0
		host.decision_label.text = "ARMY SELECTION • choose and submit your list."
		host.decision_label.tooltip_text = "Choose and submit your own list in the command panel. The readiness line shows which player is waiting; an admission error explains any rejected selection."
		return
	if host.state.test_winner != 0:
		host.decision_label.text = "EXERCISE COMPLETE • " + ("Draw" if host.state.test_winner == -1 else "Player %d wins" % host.state.test_winner)
		host.decision_label.tooltip_text = "The exercise is complete. Start another exercise from Match setup."
		return
	if host.mode == "host" and host.guest_id == 0:
		host.decision_label.text = "WAITING FOR PLAYER 2"
		host.decision_label.tooltip_text = "Both players must select the same exercise."
		return
	var actor: Variant = host._match_actor()
	var projection: Dictionary = {}
	for source: String in host.MatchDecisionView.SOURCES:
		var candidate: Variant = host._pending_ui_decision([source])
		if not candidate.is_empty() and int(candidate.get("priority_player_id", 0)) == actor:
			projection = candidate
			break
	var described: Variant = host.DecisionCopy.build_decision(
		host.state,
		actor,
		host.mode,
		host._local_player(),
		host.selected,
		host.Combat,
		projection,
		host.state.phase == "shooting" and host.attack_draft.is_empty() and host._selected_shooting_complete()
	)
	host.decision_view = described.view
	var instruction: Variant = str(host.decision_view.instruction)
	host.combat_hud.set_decision_kind(str(host.decision_view.kind))
	host.decision_label.text = instruction
	host.decision_label.visible = not instruction.is_empty()
	host.decision_label.tooltip_text = "%s\n%s\n%s" % [str(described.owner_text), host.KeywordGlossary.describe_phase(str(host.state.phase), str(host.state.get("fight_step", ""))), instruction]
