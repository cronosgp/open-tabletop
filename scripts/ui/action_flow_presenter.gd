extends RefCounted
## `_refresh_action_groups` extracted from main.gd; the host owns controls and state.

static func refresh_action_groups(host) -> void:
	var mission_preparation: Variant = host.combat_enabled and host.Combat.Mission.actor(host.state) > 0
	var army_preparation: Variant = host.combat_enabled and not mission_preparation and host.Combat.UnitActions.setup_actor(host.state) > 0
	var battle_start_setup: Variant = host.combat_enabled and not mission_preparation and host.Combat.UnitActions.battle_actor(host.state) > 0
	if not host.combat_enabled and host.match_tabs != null and host.match_tabs.current_tab != 1:
		for group: Dictionary in host.action_groups.values(): group.container.visible = false
		return
	var unit_heading: Label = host.action_groups.unit.container.get_child(0) as Label
	if army_preparation:
		unit_heading.text = "Army preparation"
		unit_heading.visible = false
	elif battle_start_setup:
		unit_heading.text = "Start-of-battle choices"
		unit_heading.visible = true
	else:
		unit_heading.text = "Mission and unit choices" if host.combat_enabled and host.Combat.Mission.enabled(host.state) else "Current unit abilities"
		unit_heading.visible = true
	if host.combat_enabled and host.state.phase == "army_selection":
		for group: Dictionary in host.action_groups.values(): group.container.visible = false
		host.action_groups.army_selection.container.visible = host.saved_army_mode and host.mode != "local"
		return
	var exclusive := ""
	if host.combat_enabled:
		if host.Combat.Mission.actor(host.state) > 0: exclusive = "unit"
		elif host.Combat.Awakened.needs_setup(host.state): exclusive = "awakened"
		elif host.Combat.Doctrines.needs_choice(host.state): exclusive = "doctrine"
		elif host.Combat.UnitActions.actor(host.state) > 0 and host.Combat.Reanimation.pending(host.state).is_empty(): exclusive = "unit"
		elif host.Combat.Reanimation.pending(host.state).get("current", {}).get("reroll_pending", false): exclusive = "unit"
		elif host.state.phase == "deployment":
			var has_vulkan_objective_choice := false
			for ability: Dictionary in host._available_unit_choices(host._local_player()):
				if ability.action == "seeker-objective": has_vulkan_objective_choice = true
			exclusive = "unit" if has_vulkan_objective_choice else "deployment"
		elif not host.Combat.Reanimation.pending(host.state).is_empty(): exclusive = "reanimation"
		elif host.Combat.Doctrines.needs_choice(host.state): exclusive = "doctrine"
		elif host.Combat.OathOfMoment.needs_choice(host.state): exclusive = "oath"
		elif not host.Combat.Stratagems.pending(host.state).is_empty(): exclusive = "reaction"
		elif not host.state.get("pending_attack", {}).is_empty() or not host.state.get("pending_hazard", {}).is_empty(): exclusive = "defense"
		elif not host.state.pending_move.is_empty() or host.coherency_button.visible: exclusive = "movement"
		elif not host.state.pending_contact.is_empty() or not host.state.pending_charge.is_empty(): exclusive = "contact"
		elif not host.attack_draft.is_empty(): exclusive = "attack"
	for key: String in host.action_groups:
		var group: Dictionary = host.action_groups[key]
		var has_controls := false
		for control: Control in group.controls:
			if control.visible: has_controls = true
		group.container.visible = has_controls and (exclusive.is_empty() or exclusive == key or (key == "unit" and exclusive == "reaction" and not host._available_unit_choices(host._local_player()).is_empty()))
		group.reason.text = ""
		group.reason.visible = false
		for control: Control in group.controls:
			if control is Label: continue
			control.tooltip_text = ""
	if army_preparation:
		host.end_button.disabled = true
		host.end_button.tooltip_text = "Finish army preparations through the validated preparation control."
		host.action_groups.phase.container.visible = false
	if not host.combat_enabled: return
	var common := ""
	if host.state.test_winner != 0: common = "The exercise is complete. Start another exercise in Match setup."
	elif host.mode == "host" and host.guest_id == 0: common = "Waiting for player 2 to connect."
	elif host._match_actor() != host._local_player(): common = "Waiting for player %d to make this decision." % host._match_actor()
	if not common.is_empty():
		for key: String in host.action_groups:
			if host.action_groups[key].container.visible: host._action_reason(key, common)
		return
	if host.state.phase == "deployment":
		var objective_choice_pending := false
		for ability: Dictionary in host._available_unit_choices(host._local_player()):
			if ability.action == "seeker-objective": objective_choice_pending = true
		host._action_reason("unit" if objective_choice_pending else "deployment", host.Deployment.confirm_error(host.state))
		if not objective_choice_pending: host.action_groups.deployment.reason.visible = false
		return
	if host.plan_begin.visible and host.plan_begin.disabled:
		host._action_reason("attack", host.Combat.attack_window_error(host.state, host._local_player(), host.selected, host.state.revision, host.state.phase == "fight"))
	if not host.attack_draft.is_empty():
		var reason: Variant = host.Combat.attack_plan_error(host.state, host._local_player(), host.attack_draft.attacker, host.attack_draft.entries, host.attack_draft.revision, host.attack_draft.melee, host.lethal_choice.button_pressed, host.attack_draft.get("hail_target", -1), host.attack_draft.get("indirect_shooting", false))
		if not reason.is_empty(): host._action_reason("attack", "Cannot confirm: " + reason)
		elif host.plan_add.disabled: host._action_reason("attack", "To add an assignment, select a living model from this unit with a legal weapon target. The current plan can still be confirmed.")
	if host.begin_move_button.visible and host.begin_move_button.disabled:
		host._action_reason("movement", host.Combat.movement_choice_error_after_command(host.state, host._local_player(), host.selected, host.MOVE_TYPES[host.movement_choice.selected], host._ui_command_error(host._local_player())))
	if host.finish_move_button.visible and host.finish_move_button.disabled:
		var reason := "The unit must end movement coherent and outside enemy engagement range."
		if host.escape_wound_button.visible: reason = "Allocate the remaining escape wounds before confirming movement."
		if not host.state.pending_move.is_empty() and host.Combat.UnitActions.TargetAuguryWeb.start_decision_pending(host.state, int(host.state.pending_move.get("squad", -1))): reason = "Choose a Target Augury Web Vehicle or pass before confirming movement."
		host._action_reason("movement", reason)
	if host.coherency_button.visible and host.coherency_button.disabled:
		host._action_reason("movement", "Select a living model from %s for the coherency removal." % host.state.squads[host.Combat.incoherent_squad(host.state)].name)
	if host.escape_wound_button.visible and host.escape_wound_button.disabled:
		host._action_reason("movement", "Select a model allowed by the Mortal Wounds allocation priority.")
	if host.allocate_button.visible and host.allocate_button.disabled:
		var reason: Variant = host.Combat.Hazard.choice_error(host.state, host._local_player(), host.selected) if not host.state.get("pending_hazard", {}).is_empty() else host.Combat.Allocation.choice_error(host.state, host._local_player(), host.selected)
		if reason.is_empty(): reason = "Select a visible character for Precision, or use Do not use Precision."
		host._action_reason("defense", reason)
	if host.action_button.visible and host.action_button.disabled:
		var reason := "Select your living model to choose an objective action."
		if host.state.units.has(host.selected) and host.state.units[host.selected].owner == host._local_player() and host.state.units[host.selected].wounds > 0:
			reason = host.Combat.Actions.start_error(host.state, host.state.units[host.selected].squad, host.action_objective.get_selected_id())
		host._action_reason("objectives", reason)
	if host.charge_button.visible and host.charge_button.disabled:
		var reason := "Select your living model to declare a charge."
		if host.state.units.has(host.selected) and host.state.units[host.selected].owner == host._local_player() and host.state.units[host.selected].wounds > 0:
			var squad: Dictionary = host.state.squads[host.state.units[host.selected].squad]
			if squad.charge_declared: reason = "This unit has already declared a charge."
			elif not host.Combat.Doctrines.charge_error(host.state, host.state.units[host.selected].squad).is_empty(): reason = host.Combat.Doctrines.charge_error(host.state, host.state.units[host.selected].squad)
			elif host.Combat.Actions.charge_blocked(host.state, host.state.units[host.selected].squad): reason = "This unit started an action that prevents charging."
		host._action_reason("contact", reason)
		if host.state.pending_charge.is_empty(): host._action_reason("contact", host.Combat.charge_declaration_error(host.state, host._local_player(), host.selected, host.state.revision))
	if host.begin_contact_button.visible and host.begin_contact_button.disabled:
		var reason := "Select your living unit for the current contact step."
		if host.state.phase == "charge" and host.state.pending_charge.get("targets", []).is_empty(): reason = "Choose a charge target before beginning placement."
		elif host.state.phase == "fight" and host.state.units.has(host.selected) and host.state.units[host.selected].owner == host._local_player() and host.state.units[host.selected].wounds > 0:
			var squad: int = host.state.units[host.selected].squad
			if squad not in host.Combat.FightQueue.choices(host.state, host._local_player()): reason = "Select a unit in the current fight priority or reaction queue."
			elif host.state.squads[squad].fought: reason = "This unit has already fought."
			elif host.state.squads[squad].overrun_used: reason = "This unit has already used its overrun movement."
			elif not host.Combat._eligible_fighter(host.state, squad): reason = "This unit is not eligible to fight in the current step."
			elif host.Combat._engaged(host.state, squad) and host.state.squads[squad].was_engaged: reason = "This unit cannot use an overrun pile-in while already engaged."
		host._action_reason("contact", reason)
	if host.end_button.disabled and host.action_groups.phase.container.visible:
		host._action_reason("phase", host.end_button.text + ". Complete the required decision before advancing.")
	elif host.combat_enabled:
		host.end_button.tooltip_text = host.KeywordGlossary.describe_phase(str(host.state.phase), str(host.state.get("fight_step", "")))
	else:
		host.end_button.tooltip_text = "End the local movement preview turn. Start a combat exercise to use the supported 11e phase flow."
	if host.get("command_panel_phase_divider") != null:
		host.command_panel_phase_divider.visible = host.action_groups.phase.container.visible

static func refresh_attack_plan(host) -> void:
	var editing: Variant = not host.attack_draft.is_empty()
	host.shooting_complete.visible = host._selected_shooting_complete()
	if host.shooting_complete.visible: host.lethal_choice.visible = false
	host.plan_begin.visible = host.combat_enabled and host.state.phase in ["shooting", "fight"] and not editing and (host.state.phase != "fight" or host.state.fight_step in ["attacks", "consolidation_reaction"])
	if host.shooting_complete.visible: host.plan_begin.visible = false
	host.plan_begin.disabled = true
	if host.plan_begin.visible: host.plan_begin.disabled = not host.Combat.attack_window_error(host.state, host._local_player(), host.selected, host.state.revision, host.state.phase == "fight").is_empty() or (host.mode == "host" and host.guest_id == 0)
	for control in [host.plan_steps, host.plan_hail, host.indirect_choice, host.plan_weapon, host.plan_target, host.plan_amount, host.plan_add, host.plan_assign_all, host.plan_clear, host.plan_summary, host.plan_assignment_status, host.damage_preview, host.plan_confirm, host.plan_cancel]: control.visible = editing
	if not editing: return
	var can_indirect: bool = not host.attack_draft.melee and not host.Combat.AttackPlan.Queue.engaged(host.state, host.attack_draft.squad) and not host.state.squads[host.attack_draft.squad].advanced and host.Combat.AttackPlan._has_indirect_fire(host.state, host.attack_draft.squad)
	host.indirect_choice.visible = can_indirect
	host.indirect_choice.set_pressed_no_signal(host.attack_draft.get("indirect_shooting", false))
	host.plan_hail.visible = not host.attack_draft.melee and host.Combat.HailOfBolts.available(host.state, host.attack_draft.squad)
	host.plan_hail.clear()
	host.plan_hail.add_item("Hail of Bolts: do not use", 0)
	if host.plan_hail.visible:
		for target: int in host.Combat.HailOfBolts.targets(host.state, host.attack_draft.squad): host.plan_hail.add_item("Hail of Bolts: " + host.state.squads[target].name, target)
	host.plan_hail.select(maxi(0, host.plan_hail.get_item_index(host.attack_draft.get("hail_target", -1))))
	host.end_button.disabled = true
	host.begin_contact_button.disabled = true
	host.tactical_focus_button.disabled = true
	host.devout_push_button.disabled = true
	host.action_button.disabled = true
	var previous_target: Variant = host.plan_target.get_selected_id()
	var previous_weapon: Variant = host._plan_weapon_choice()
	host.plan_weapon.clear()
	host.plan_target.clear()
	var own_model: bool = host.state.units.has(host.selected) and host.state.units[host.selected].squad == host.attack_draft.squad and host.state.units[host.selected].wounds > 0
	if own_model:
		for option: Dictionary in host.Combat.AttackPlan.Equipment.choices(host.state, host.selected, host.attack_draft.melee):
			host.plan_weapon.add_item(option.label)
			var index: Variant = host.plan_weapon.item_count - 1
			host.plan_weapon.set_item_metadata(index, option)
			host.plan_weapon.set_item_tooltip(index, host.KeywordGlossary.describe_weapon(option))
			if index == 0: host.plan_weapon.select(0)
			if option.weapon == previous_weapon.get("weapon", "") and option.profile == previous_weapon.get("profile", ""): host.plan_weapon.select(index)
		var choice: Variant = host._plan_weapon_choice()
		if not choice.is_empty():
			var point_blank_preview: bool = not host.attack_draft.melee and host.Combat.DetachmentStratagems.point_blank_brutality_available(host.state, host._local_player(), host.attack_draft.squad)
			for target: int in host.Combat.AttackPlan.legal_targets(host.state, host.selected, host.attack_draft.melee, choice.weapon, choice.profile, host.attack_draft.get("indirect_shooting", false), point_blank_preview): host.plan_target.add_item("Target: " + host.state.squads[target].name, target)
		var index: Variant = host.plan_target.get_item_index(previous_target)
		if index >= 0: host.plan_target.select(index)
		elif host.plan_target.item_count > 0: host.plan_target.select(0)
	host.plan_amount.visible = editing and host.attack_draft.melee
	var selected_weapon: Variant = host._plan_weapon_choice()
	if not selected_weapon.is_empty(): host.plan_weapon.tooltip_text = host.KeywordGlossary.describe_weapon(selected_weapon)
	if host.attack_draft.melee and not selected_weapon.is_empty() and selected_weapon.stats.attacks is String: host.plan_amount.visible = false
	host.plan_amount.max_value = host.Combat.UnitAbilities.melee_attack_count(host.state, host.selected, selected_weapon.stats) if host.attack_draft.melee and own_model and not selected_weapon.is_empty() and not selected_weapon.stats.attacks is String else 1
	host.plan_add.disabled = not own_model or host.plan_target.item_count == 0
	host.plan_clear.disabled = not own_model
	host.plan_steps.text = "1 • Select a living model from %s.\nSelected: %s\n2 • Choose weapon/profile, target%s.\n3 • Assign; repeat for the other models/weapons.\n4 • Review the plan and confirm to roll dice. Cancel discards this draft." % [host.state.squads[host.attack_draft.squad].name, host._model_choice_label(host.selected) if own_model else "no model from the attacking unit", " and attack count" if host.attack_draft.melee else ""]
	var firing_deck_limit: Variant = host.FiringDeck.model_limit(host.state, host.attack_draft.attacker) if not host.attack_draft.melee else 0
	if firing_deck_limit > 0 and host.FiringDeck.embarked_model_count(host.state, host.attack_draft.attacker) > 0:
		host.plan_steps.text += "\nFiring Deck %d: choose up to %d embarked models, one non-One Shot ranged weapon per model. All units embarked in this transport become ineligible to shoot for the rest of the turn." % [firing_deck_limit, firing_deck_limit]
	var target_order: Array[int] = []
	var target_names: Array[String] = []
	for entry: Dictionary in host.attack_draft.entries:
		if entry.target not in target_order:
			target_order.append(entry.target)
			target_names.append(host.state.squads[entry.target].name)
	var assigned_by_model: Dictionary = {}
	for entry: Dictionary in host.attack_draft.entries:
		var model := int(entry.model)
		var target_name: String = str(host.state.squads.get(int(entry.target), {}).get("name", "Target"))
		var assignment_text := "Model %d → %s" % [model, target_name]
		var weapon_id := str(entry.get("weapon", ""))
		if not weapon_id.is_empty():
			var option: Variant = host.Combat.AttackPlan.Equipment.select(host.state, model, host.attack_draft.melee, weapon_id, str(entry.get("profile", "")))
			assignment_text += " · " + str(option.get("label", weapon_id))
		if not assigned_by_model.has(model): assigned_by_model[model] = []
		assigned_by_model[model].append(assignment_text)
	var confirmed_rows: Array[String] = []
	var unassigned_models: Array[String] = []
	var living_models := 0
	for model: int in host.state.units:
		var candidate: Dictionary = host.state.units[model]
		if int(candidate.get("squad", -1)) != host.attack_draft.squad or int(candidate.get("wounds", 0)) <= 0 or not candidate.get("on_battlefield", true): continue
		living_models += 1
		if assigned_by_model.has(model): confirmed_rows.append_array(assigned_by_model[model])
		else: unassigned_models.append("Model %d" % model)
	var assignment_lines: Array[String] = ["TARGETS DEFINED · %d/%d models" % [assigned_by_model.size(), living_models]]
	if confirmed_rows.is_empty(): assignment_lines.append("No models assigned yet.")
	else: assignment_lines.append("Assigned: " + "; ".join(confirmed_rows))
	if not unassigned_models.is_empty(): assignment_lines.append("No target yet: " + ", ".join(unassigned_models))
	host.plan_assignment_status.text = "\n".join(assignment_lines)
	var target_id := int(host.plan_target.get_selected_id())
	var ready_entries: Array[Dictionary] = host.MainMatchFlow.eligible_unassigned_entries_for_target(host, target_id)
	host.plan_assign_all.visible = not ready_entries.is_empty()
	host.plan_assign_all.disabled = host.plan_target.item_count == 0 or ready_entries.is_empty()
	if not ready_entries.is_empty():
		host.plan_assign_all.text = UiText.t("UI_ASSIGN_ALL_READY", "Assign all ready models (%d) to target", [ready_entries.size()])
	host.plan_steps.text += "\nReview: %d assignments • %d target units" % [host.attack_draft.entries.size(), target_order.size()]
	if not target_names.is_empty(): host.plan_steps.text += "\nResolution order: " + " → ".join(target_names)
	host.plan_confirm.text = "Declare melee attacks" if host.attack_draft.melee else "Declare shooting"
	host.plan_summary.text = "Declaration preview · " + host.state.squads[host.attack_draft.squad].name
	if not target_names.is_empty(): host.plan_summary.text += "\nResolve against " + " → ".join(target_names)
	if firing_deck_limit > 0 and host.FiringDeck.embarked_model_count(host.state, host.attack_draft.attacker) > 0:
		host.plan_summary.text += "\nFiring Deck %d: passenger weapons are fired by the transport. Embarked units cannot shoot for the rest of this turn." % firing_deck_limit
	if host.Combat.UnitAbilities.has(host.state, host.attack_draft.squad, "targeter-optics"):
		host.plan_summary.text += "\nTargeter Optics: visible ranged targets ignore cover."
	if host.attack_draft.get("indirect_shooting", false):
		host.plan_summary.text += "\nIndirect Fire: hidden targets allowed; target gains Cover; no hit re-rolls; unmodified 1–5 fail (1–3 if stationary and a friendly unit sees the target). After shooting this way, no action this phase."
	if host.attack_draft.get("hail_target", -1) != -1:
		host.plan_summary.text += "\nHail of Bolts: +2 attacks per bolt rifle targeting " + host.state.squads[host.attack_draft.hail_target].name
	if not host.attack_draft.melee and host.Combat.DetachmentStratagems.point_blank_brutality_available(host.state, host._local_player(), host.attack_draft.squad):
		host.plan_summary.text += "\nPoint-Blank Brutality: after confirming, choose whether to spend 1 CP; non-Blast ranged attacks gain Close-Quarters and Ignores Cover for this phase."
	if host.attack_draft.melee: host.plan_summary.text += "\nChoose one ordinary melee weapon and all eligible Extra Attacks weapons for each model."
	for entry: Dictionary in host.attack_draft.entries:
		var option: Variant = host.Combat.AttackPlan.Equipment.select(host.state, entry.model, host.attack_draft.melee, entry.get("weapon", ""), entry.get("profile", ""))
		host.plan_summary.text += "\n%s · %s → %s ×%d%s" % [host.ArmyList.model_label(host.state, entry.model), option.label, host.state.squads[entry.target].name, entry.amount, " attacks" if host.attack_draft.melee and not option.stats.attacks is String else " weapon"]
		if host.attack_draft.melee and option.stats.attacks is String: host.plan_summary.text += " (A %s generated when resolving; one target)" % option.stats.attacks
	if host.attack_draft.melee and host.Combat.UnitAbilities.melee_bonus(host.state, host.attack_draft.squad) > 0:
		host.plan_steps.text += "\nDeeds of Legend: +1 A per melee weapon while the unit is in objective range. Allocate the modified attack count, including when splitting targets."
	# Keep full instructions available without placing the manual above the controls.
	host.plan_steps.tooltip_text = host.plan_steps.text
	host.attack_reference.text = host.plan_steps.text
	host.plan_steps.text = "Select → Assign → Review\n%d assignments · %d targets" % [host.attack_draft.entries.size(), target_order.size()]
	if not own_model: host.plan_steps.text = "Select a model from %s\n%d assignments" % [host.state.squads[host.attack_draft.squad].name, host.attack_draft.entries.size()]
	if host.attack_draft.melee and host.Combat.UnitAbilities.melee_bonus(host.state, host.attack_draft.squad) > 0:
		host.plan_steps.text += "\nDeeds of Legend: allocate +1 A per weapon."
	var error: Variant = host.Combat.attack_plan_error(host.state, host._local_player(), host.attack_draft.attacker, host.attack_draft.entries, host.attack_draft.revision, host.attack_draft.melee, host.lethal_choice.button_pressed, host.attack_draft.get("hail_target", -1), host.attack_draft.get("indirect_shooting", false))
	host.plan_confirm.disabled = not error.is_empty()
	host.plan_summary.text += "\n" + ("Ready to resolve." if error.is_empty() else error)
	host._refresh_damage_preview()

static func refresh_command_reaction(host) -> void:
	var window: Variant = host.Combat.Stratagems.pending(host.state) if host.combat_enabled else {}
	host.reaction_reference.visible = not window.is_empty()
	host.reaction_dice.visible = not window.is_empty() and window.get("kind", "") != "before_battle_shock"
	host.reaction_dice_hint.visible = host.reaction_dice.visible
	for control in [host.reaction_help, host.reaction_squad, host.reaction_roll, host.reaction_use]: control.visible = not window.is_empty()
	host.reaction_use_row.visible = not window.is_empty()
	host.reaction_use_icon.visible = not window.is_empty() and window.get("kind", "") != "before_battle_shock"
	if host.reaction_sudden != null:
		host.reaction_sudden.visible = window.get("valour", false) or window.get("master_shadows", false) or (window.get("kind", "") == "after_advance_roll" and (window.get("sudden", false) or window.get("supercharged", false) or window.get("honour_vigilance", false) or window.get("wrath_chapter", false) or window.get("stormseers_wisdom", false) or window.get("righteous_fervour", false)))
		host.reaction_sudden_row.visible = host.reaction_sudden.visible
		host.reaction_sudden_icon.visible = host.reaction_sudden.visible
		host.reaction_sudden.text = host._free_movement_reroll_label(window)
	if window.is_empty():
		host.reaction_focus_key = ""
		if host.reaction_die != null: host.reaction_die.visible = false
		return
	var attack: bool = window.kind in ["after_hit_roll", "after_wound_roll", "after_save_roll", "after_damage_roll", "after_hazardous_roll", "after_attack_count_roll", "after_escape_roll"]
	var rolling: bool = window.kind != "before_battle_shock"
	if host.reaction_die == null:
		host.reaction_die = OptionButton.new()
		var reaction_column: Variant = host.reaction_use_row.get_parent()
		reaction_column.add_child(host.reaction_die)
		reaction_column.move_child(host.reaction_die, host.reaction_use_row.get_index())
	host.reaction_die.visible = attack
	host.reaction_die.tooltip_text = "Choose the eligible D6 to replace with Command Re-roll. The new result is mandatory, even if it is lower. Core Rules §15.02 (June 2026). " + host.KeywordGlossary.RULES_URL if attack else ""
	var previous_die: Variant = host.reaction_die.get_selected_id()
	host.reaction_die.clear()
	if attack:
		for index: int in window.eligible: host.reaction_die.add_item(window.labels[index] if window.has("labels") else "Die %d: %d" % [index + 1, window.rolls[index]], index)
		host.reaction_die.select(maxi(0, host.reaction_die.get_item_index(previous_die)))
	var previous: Variant = host.reaction_squad.get_selected_id()
	host.reaction_squad.clear()
	var squads: Array = [window.squad] if rolling else window.remaining
	for squad: int in squads:
		host.reaction_squad.add_item(host.state.squads[squad].name, squad)
	var chosen: Variant = host.reaction_squad.get_item_index(previous)
	host.reaction_squad.select(maxi(0, chosen))
	var player: Variant = host._local_player()
	var waiting: bool = (host.mode == "host" and host.guest_id == 0) or player != window.player
	host.reaction_die.disabled = waiting
	host.reaction_squad.disabled = waiting
	host.reaction_squad.visible = not rolling
	host.reaction_squad.tooltip_text = "Choose the unit that will take this Battle-shock test or be the target of Insane Bravery. Insane Bravery must be chosen before rolling. Core Rules §§08, 15.04. " + host.KeywordGlossary.RULES_URL if not rolling else ""
	host.reaction_roll.disabled = waiting
	var stratagem := "command-re-roll" if rolling else "insane-bravery"
	var error: Variant = host.Combat.Stratagems.use_error(host.state, player, host.reaction_squad.get_selected_id(), stratagem, host.state.revision)
	host.reaction_use.disabled = waiting or not error.is_empty()
	if host.reaction_sudden != null: host.reaction_sudden.disabled = waiting
	host.reaction_use.text = "Command Re-roll · 1 CP" if rolling else "Insane Bravery · pass · 1 CP"
	host.reaction_roll.text = "Keep result · 0 CP" if rolling else "Roll Battle-shock · 0 CP"
	host.reaction_use.tooltip_text = host.KeywordGlossary.describe_stratagem_decision(str(window.kind), error.is_empty() and not waiting, error)
	host.reaction_roll.tooltip_text = host.KeywordGlossary.describe_accept_decision(str(window.kind))
	if attack:
		host.reaction_help.text = "%s • P%d • %d CP\n%s: %s. Choose a die to replace or accept all.\nThe next step has not been rolled yet; the new result will be mandatory." % [host.state.squads[window.squad].name, window.player, host.state.cp[window.player], "Saves" if window.kind == "after_save_roll" else ("Hits" if window.kind == "after_hit_roll" else "Wounds"), str(window.rolls)]
		if window.kind == "after_attack_count_roll": host.reaction_help.text = "%s • P%d • %d CP\nAttacks: %d • A %s • D6: %s.\nChoose one die or accept the pool. Bonuses and other dice stay the same; D3 converts D6 results to 1–3. Hits have not been rolled. The new result is mandatory." % [host.state.squads[window.squad].name, window.player, host.state.cp[window.player], window.total, str(window.expression), str(window.rolls)]
		elif window.kind == "after_escape_roll":
			host.reaction_help.text = "Desperate Escape hazards: %s. Replace one D6 or accept." % str(window.rolls)
			host.reaction_help.tooltip_text = "P%d · %d CP. 1–2 fails; 3–6 passes. The new result is mandatory." % [window.player, host.state.cp[window.player]]
		elif window.kind == "after_hazardous_roll": host.reaction_help.text = "%s • P%d • %d CP\nHazardous: %s. Choose a D6 to replace or accept the pool.\n1–2 fails; 3–6 passes. The new result is mandatory, even if it is worse. Mortal wounds and prevention are waiting for this decision." % [host.state.squads[window.squad].name, window.player, host.state.cp[window.player], str(window.rolls)]
		elif window.kind == "after_damage_roll": host.reaction_help.text = "%s • P%d • %d CP\nDamage %s = %d • Original D6: %s.\nChoose a D6 to replace. For D3, each D6 converts to 1–3. Recipient %d stays fixed; prevention and casualties wait for this decision. The new result is mandatory." % [host.state.squads[window.squad].name, window.player, host.state.cp[window.player], str(window.expression), window.value, str(window.rolls), window.model]
	elif rolling:
		var total := 0
		for die: int in window.rolls: total += die
		host.reaction_help.text = "%s • P%d • %d CP\n%s: %s = %d inches.\nAccepting costs no CP. Command Re-roll replaces %s; the new result is mandatory, even if it is lower." % [host.state.squads[window.squad].name, window.player, host.state.cp[window.player], "Advance" if window.kind == "after_advance_roll" else "Charge", str(window.rolls), total, "the D6" if window.kind == "after_advance_roll" else "both D6"]
	else:
		host.reaction_help.text = "P%d • %d CP • %d pending test(s). Choose the next unit.\nRolling normally costs no CP. Insane Bravery passes the test without rolling dice." % [window.player, host.state.cp[window.player], window.remaining.size()]
	if window.get("supercharged", false): host.reaction_help.text = "%s • P%d • %d CP\nAdvance %s = %d inches.\nSupercharged Engines lets this Mounted unit re-roll its Advance roll for 0 CP. Accept or re-roll once; the new result is mandatory." % [host.state.squads[window.squad].name, window.player, host.state.cp[window.player], str(window.rolls), int(window.rolls[0])]
	elif window.get("honour_vigilance", false): host.reaction_help.text = "%s • P%d • %d CP\nAdvance %s = %d inches.\nHonour of Vigilance lets this unit re-roll its Advance roll for 0 CP while Devastator Doctrine is active. Accept or re-roll once; the new result is mandatory." % [host.state.squads[window.squad].name, window.player, host.state.cp[window.player], str(window.rolls), int(window.rolls[0])]
	elif window.get("valour", false): host.reaction_help.text = "%s • P%d • %d CP\nCharge %s = %d inches.\nUnstoppable Valour replaces BOTH D6 for 0 CP. Accept or re-roll once. The new result is mandatory, even if lower; these dice cannot be re-rolled again." % [host.state.squads[window.squad].name, window.player, host.state.cp[window.player], str(window.rolls), int(window.rolls[0]) + int(window.rolls[1])]
	elif window.get("master_shadows", false): host.reaction_help.text = "%s • P%d • %d CP\nCharge %s = %d inches.\nMaster of Shadows may re-roll both D6 for 0 CP. Accept or re-roll once; the final result is mandatory." % [host.state.squads[window.squad].name, window.player, host.state.cp[window.player], str(window.rolls), int(window.rolls[0]) + int(window.rolls[1])]
	elif window.get("wrath_chapter", false): host.reaction_help.text = "%s • P%d • %d CP\nAdvance D6 = %d inches.\nWrath of the Chapter lets this Tacticus unit re-roll its Advance roll for 0 CP. Accept or re-roll once; the new result is mandatory." % [host.state.squads[window.squad].name, window.player, host.state.cp[window.player], int(window.rolls[0])]
	if not error.is_empty() and not waiting and not window.get("valour", false) and not window.get("master_shadows", false) and not window.get("supercharged", false) and not window.get("honour_vigilance", false) and not window.get("wrath_chapter", false): host.reaction_help.text += "\n" + error
	host.reaction_reference.text = host.reaction_help.text + "\n\n" + host.reaction_use.tooltip_text + "\n\n" + host.reaction_roll.tooltip_text
	var names := {"after_hit_roll": "Hits", "after_wound_roll": "Wounds", "after_save_roll": "Saves", "after_damage_roll": "Damage", "after_hazardous_roll": "Hazardous", "after_attack_count_roll": "Attack count", "after_escape_roll": "Desperate Escape hazards", "after_advance_roll": "Advance", "after_charge_roll": "Charge", "before_battle_shock": "Battle-shock"}
	var title: String = names.get(str(window.kind), "Dice decision")
	var reaction_heading: Variant = host.action_groups.reaction.container.get_child(0) as Label
	reaction_heading.text = "%s · Player %d decides" % [title, int(window.player)]
	reaction_heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	reaction_heading.max_lines_visible = -1
	reaction_heading.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	host.reaction_help.text = "%d CP" % host.state.cp[window.player]
	host.selection_card.get_parent().visible = false
	if rolling:
		if window.kind not in ["after_advance_roll", "after_charge_roll"]: host.reaction_help.text += "\n" + host.state.squads[window.squad].name
		if window.kind in ["after_advance_roll", "after_charge_roll"]:
			var total := 0
			for value: int in window.rolls: total += value
			host.reaction_help.text += "\n%s · %d\" rolled" % [host.state.squads[window.squad].name, total]
		elif window.kind == "after_damage_roll": host.reaction_help.text += "\nDamage %s = %d · recipient %d" % [str(window.expression), int(window.value), int(window.model)]
		elif window.kind == "after_attack_count_roll": host.reaction_help.text += "\nA %s = %d attacks" % [str(window.expression), int(window.total)]
		elif window.kind == "after_escape_roll": host.reaction_help.text += "\nDesperate Escape hazards"
		host.reaction_help.text += "\nOptional: keep these dice for 0 CP. A re-roll must be kept."
		host.reaction_roll.text = "Keep result · 0 CP"
		host.reaction_use.text = "Command Re-roll · 1 CP"
	else:
		host.reaction_help.text += "\nChoose the next unit · %d tests pending" % window.remaining.size()
		host.reaction_roll.text = "Roll Battle-shock · 0 CP"
		host.reaction_use.text = "Insane Bravery · pass · 1 CP"
	if not error.is_empty() and not waiting: host.reaction_help.text += "\n%s unavailable: %s" % ["Command Re-roll" if rolling else "Insane Bravery", error]
	if waiting: host.reaction_help.text = "Waiting for player %d · %s" % [window.player, title]
	if host.reaction_sudden.visible:
		var free_label: Variant = host._free_movement_reroll_label(window)
		host.reaction_sudden.text = free_label if not free_label.is_empty() else "Re-roll both D6 · 0 CP"
		host.reaction_sudden.tooltip_text = host.reaction_reference.text
		if not free_label.is_empty() and free_label not in host.reaction_help.text:
			host.reaction_help.text += "\n" + free_label
	host._refresh_pending_dice(window, attack, waiting)
	var focus_key: Variant = str(window.get("kind", "")) + ":" + str(host.state.revision)
	if not waiting and focus_key != host.reaction_focus_key:
		host.reaction_focus_key = focus_key
		host.reaction_roll.call_deferred("grab_focus")
		host.gameplay_scroll.set_deferred("scroll_vertical", 0)
