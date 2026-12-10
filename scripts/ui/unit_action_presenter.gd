extends RefCounted
## `_refresh_unit_actions` extracted from main.gd; the host owns controls and state.

static func refresh(host) -> void:
	host.doctrine_action_panel.visible = false
	host.unit_decline_choice = {}
	host.unit_decline_button.visible = false
	var selecting_saved_army: bool = host.combat_enabled and host.saved_army_mode and host.state.get("phase", "") == "army_selection"
	if selecting_saved_army:
		for control in [host.setup_preparation_status, host.setup_readiness_status, host.setup_readiness_progress, host.setup_required_status, host.setup_saved_loadouts_status, host.setup_feedback_status, host.setup_finish_button, host.setup_required_divider, host.setup_decisions_heading, host.setup_optional_divider, host.setup_equipment_toggle, host.setup_equipment_list, host.setup_finish_divider, host.unit_details_button, host.unit_choice_reference, host.unit_action_help, host.unit_action_picker, host.unit_action_x, host.unit_action_z, host.unit_action_button]: control.visible = false
		host.MainScreenFlow.setup_clear_equipment_rows(host)
		host._refresh_network_army_selection()
		return
	host._refresh_network_army_selection()
	var choices: Array = host._available_unit_choices(host._local_player()) if host.combat_enabled else []
	host.MainScreenFlow.refresh_unit_decline_choice(host, choices)
	var mission_preparation: Variant = host.combat_enabled and host.Combat.Mission.actor(host.state) > 0
	var preparing: Variant = host.combat_enabled and not mission_preparation and host.Combat.UnitActions.setup_actor(host.state) > 0
	var battle_start_setup: Variant = host.combat_enabled and not mission_preparation and host.Combat.UnitActions.battle_actor(host.state) > 0
	if battle_start_setup:
		choices.sort_custom(func(a: Dictionary, b: Dictionary):
			var priority := {"homer": 0, "invictor-mark": 0, "battle-done": 1}
			var a_priority: int = int(priority.get(str(a.get("action", "")), 0))
			var b_priority: int = int(priority.get(str(b.get("action", "")), 0))
			return a_priority < b_priority if a_priority != b_priority else str(a.get("label", "")) < str(b.get("label", ""))
		)
	host.setup_preparation_status.visible = preparing
	host.setup_readiness_status.visible = preparing
	host.setup_readiness_progress.visible = preparing
	host.setup_required_status.visible = preparing
	var preparation_owner: Variant = host.Combat.UnitActions.setup_actor(host.state) if preparing else 0
	host.setup_saved_loadouts_status.text = host.SavedRosterEquipmentStatus.for_state(host.state, preparation_owner)
	host.setup_saved_loadouts_status.visible = preparing and not host.setup_saved_loadouts_status.text.is_empty()
	host.setup_feedback_status.visible = preparing and not host.setup_feedback_status.text.is_empty()
	host.setup_finish_button.visible = preparing
	host.setup_required_divider.visible = preparing
	host.setup_decisions_heading.visible = preparing and not host.setup_decision_choices.is_empty()
	host.setup_optional_divider.visible = preparing
	host.setup_equipment_toggle.visible = preparing
	host.setup_equipment_list.visible = preparing and host.setup_equipment_open
	host.setup_finish_divider.visible = preparing
	host.unit_details_button.visible = not choices.is_empty()
	host.unit_choice_reference.visible = not choices.is_empty()
	host.unit_choice_reference.text = ""
	host.unit_action_help.tooltip_text = ""
	for control in [host.unit_action_help, host.unit_action_picker, host.unit_action_x, host.unit_action_z, host.unit_action_button]: control.visible = not choices.is_empty()
	if choices.is_empty():
		host.unit_action_picker.clear()
		host.setup_decisions_heading.visible = false
		host.MainScreenFlow.setup_clear_equipment_rows(host)
		return
	var previous: int = host.unit_action_picker.selected
	var previous_choice: Variant = host.unit_action_picker.get_item_metadata(previous) if previous >= 0 and previous < host.unit_action_picker.item_count else null
	host.unit_action_picker.clear()
	host.setup_decision_choices.clear()
	var equipment_choices: Array[Dictionary] = []
	for choice: Dictionary in choices:
		if preparing and host.MainScreenFlow.is_setup_equipment_choice(choice): equipment_choices.append(choice)
		elif preparing and str(choice.get("action", "")) == "warlord" and int(choice.get("model", -2)) == int(host.state.get("unit_abilities", {}).get("warlords", {}).get(preparation_owner, -1)):
			# The current Warlord is already applied; only alternative declarations need a control.
			continue
		elif not preparing or str(choice.get("action", "")) != "setup-done": host.setup_decision_choices.append(choice)
	# A dedicated neutral action must not also occupy a picker row.
	var picker_choices: Array = host.setup_decision_choices if preparing else choices.filter(func(choice: Dictionary) -> bool: return choice != host.unit_decline_choice)
	if preparing:
		host.setup_decision_choices.sort_custom(func(a: Dictionary, b: Dictionary):
			var priority := {"warlord": 0, "attach": 1, "reserve": 2, "transport-embark-start": 3}
			var a_priority: int = int(priority.get(str(a.get("action", "")), 4))
			var b_priority: int = int(priority.get(str(b.get("action", "")), 4))
			return a_priority < b_priority if a_priority != b_priority else str(a.get("label", "")) < str(b.get("label", ""))
		)
		picker_choices = host.setup_decision_choices
	for choice: Dictionary in picker_choices:
		var display_label := str(choice.get("label", ""))
		var action := str(choice.get("action", ""))
		if action == "warlord":
			var model_id := int(choice.get("model", -1))
			if host.state.units.has(model_id):
				var model_name: Variant = host.ArmyList.model_label(host.state, model_id)
				if model_name.begins_with("Model "):
					var unit: Dictionary = host.state.units[model_id]
					var squad: Dictionary = host.state.squads.get(int(unit.get("squad", -1)), {})
					model_name = str(squad.get("name", "Unit")) + " · " + model_name
				display_label = "Warlord · " + model_name
		elif preparing:
			display_label = host.MainScreenFlow.setup_decision_short_label(host, choice)
		elif action == "armour-use":
			# Keep the closed picker short; cost and effect stay in the wrapping help and footer.
			display_label = display_label.get_slice(":", 0).strip_edges()
		host.unit_action_picker.add_item(display_label)
		host.unit_action_picker.set_item_metadata(host.unit_action_picker.item_count - 1, choice)
		host.unit_action_picker.set_item_tooltip(host.unit_action_picker.item_count - 1, str(choice.get("label", display_label)))
	var selected_index := 0
	for index in range(picker_choices.size()):
		if picker_choices[index] == previous_choice:
			selected_index = index
			break
	var previous_action := str(previous_choice.get("action", "")) if previous_choice is Dictionary else ""
	if host.selected >= 0 and previous_action in ["heresy-retribution-place", "crusader-surge-place"]:
		for index in range(picker_choices.size()):
			var row: Dictionary = picker_choices[index]
			if str(row.get("action", "")) == previous_action and int(row.get("model", -1)) == host.selected:
				selected_index = index
				break
	if picker_choices.is_empty():
		host.unit_action_picker.select(-1)
	else:
		host.unit_action_picker.select(selected_index)
	if preparing:
		host.MainControlBuilder.build_setup_equipment_rows(host, equipment_choices)
		var owner: Variant = host.Combat.UnitActions.setup_actor(host.state)
		host.setup_preparation_status.text = "PLAYER %d · BATTLE READINESS" % owner
		host.setup_preparation_status.tooltip_text = "Finish this army once its required declarations are complete. Other changes are optional."
		host.setup_required_status.text = host.MainScreenFlow.setup_required_summary(host, owner)
		var finish_choice: Variant = host.MainScreenFlow.setup_finish_choice(host, owner)
		var finish_probe: Variant = host.Combat.UnitActions.apply(host.state.duplicate(true), owner, finish_choice, Vector2.ZERO, func() -> int: return 1) if not finish_choice.is_empty() else {"error": "Army preparation is not available right now."}
		var finish_error := str(finish_probe.get("error", ""))
		var setup_ready := finish_error.is_empty()
		host.setup_decisions_heading.text = "Optional declaration changes" if setup_ready else "Choose a required declaration"
		var waiting_for_guest: Variant = host.mode == "host" and host.guest_id == 0
		host.setup_readiness_progress.value = 1.0 if setup_ready else 0.0
		host.setup_readiness_progress.add_theme_stylebox_override("fill", host._preparation_progress_style(host.UiTokens.OK if setup_ready else host.UiTokens.GOLD))
		host.setup_readiness_status.text = "DECLARATIONS CLEAR · WAITING FOR PLAYER 2" if setup_ready and waiting_for_guest else "REQUIRED CHECKS CLEAR · READY TO FINISH" if setup_ready else "REQUIRED DECLARATION · PENDING"
		host.setup_readiness_status.add_theme_color_override("font_color", host.UiTokens.OK if setup_ready else host.UiTokens.GOLD_BRIGHT)
		host.setup_finish_button.disabled = not finish_error.is_empty() or waiting_for_guest
		host.setup_finish_button.text = "Waiting for Player 2" if waiting_for_guest else "Finish Player %d's army" % owner
		host.setup_finish_button.tooltip_text = finish_error if not finish_error.is_empty() else ("Player 2 must join before the host can continue." if waiting_for_guest else "")
		host.unit_action_help.text = "Choose and confirm the declaration."
		host.unit_action_help.visible = false
		host.unit_action_picker.visible = not picker_choices.is_empty()
		host.unit_action_button.visible = not picker_choices.is_empty()
		host.unit_action_x.visible = false
		host.unit_action_z.visible = false
		host.unit_details_button.visible = false
		host.unit_action_button.text = "Apply optional change" if setup_ready else "Confirm selected choice"
		host.unit_action_button.disabled = host.mode == "host" and host.guest_id == 0
		host.setup_decisions_heading.visible = not picker_choices.is_empty()
		host.setup_equipment_toggle.text = "OPTIONAL EQUIPMENT  ▾" if host.setup_equipment_open else "OPTIONAL EQUIPMENT  ▸"
		return
	host.MainScreenFlow.setup_clear_equipment_rows(host)
	if picker_choices.is_empty():
		host.unit_action_picker.visible = false
		host.unit_action_button.visible = false
		host.unit_action_x.visible = false
		host.unit_action_z.visible = false
		host.unit_details_button.visible = false
		host.unit_choice_reference.visible = false
		host.unit_action_help.text = "Continue without this ability."
		return
	host.unit_action_help.text = "Current e11 unit abilities and enabled detachment stratagems. Choose an action; X/Z apply to placement choices. Pending phase/setup decisions must be completed or declined."
	if battle_start_setup:
		host.unit_action_help.text = "Optional: set a Teleport Homer for each Terminator unit by selecting its choice, setting X/Z and confirming. Choose Finish start-of-battle declarations when done, or to skip this option."
	if host.unit_action_picker.get_selected_metadata().get("action", "") == "helix-bearer":
		host.unit_action_help.text = "Helix Gauntlet: optional, one Infiltrator bearer per unit. Choosing a different bearer transfers it; remove to leave it unequipped. A surviving bearer heals its unit D3 in your Command phase."
	elif host.unit_action_picker.get_selected_metadata().get("action", "") == "phobos-lieutenant-gun":
		host.unit_action_help.text = "Phobos Lieutenant: the Bolt Carbine replaces the Special-issue Bolt Pistol. Monomolecular Combat Blades remain. Swap back before preparation finishes."
	elif host.unit_action_picker.get_selected_metadata().get("action", "") == "omni-scramblers":
		host.unit_action_help.text = "Omni-scramblers: select a visible enemy within 18 inches. Its detection range increases by 3 until this phase ends. Once per phase for this unit, 0 CP; repeated marks do not stack."
	elif host.unit_action_picker.get_selected_metadata().get("action", "") == "priority-target":
		host.unit_action_help.text = "Priority Target Identified: once per battle, choose one visible terrain feature in your Command phase. Enemy models within it gain +3 inches detection range until the end of this turn."
	if host.unit_action_picker.get_selected_metadata().get("action", "") == "gravis-captain-loadout":
		host.unit_action_help.text = "Gravis loadouts replace BOTH the rifle and power weapon. Choose the gauntlet plus one relic with Extra Attacks, or restore the rifle and power weapon. Swaps are reversible before preparation finishes."
	if host.unit_action_picker.get_selected_metadata().get("action", "") in ["terminator-captain-gun", "terminator-captain-blade"]:
		host.unit_action_help.text = "Terminator Captain: swap ranged and melee equipment independently. Combi-weapon has three alternative firing profiles; choose one when declaring attacks. Changes are reversible before finishing preparation."
	if host.unit_action_picker.get_selected_metadata().get("action", "") == "terminator-chaplain-shield":
		host.unit_action_help.text = "Relic Shield replaces the Storm Bolter and gives its bearer +1 W (6 total). Crozius remains. Swap back before finishing preparation to restore the bolter and 5 W."
	if host.unit_action_picker.get_selected_metadata().get("action", "") == "damocles-class-uplink":
		host.unit_action_help.text = "Damocles-class Uplink: while its living Captain bearer unit is embarked in a Transport, use this once in your Movement phase. Give one friendly Adeptus Astartes Infantry unit with Combat Doctrines within 6 inches of that Transport one available doctrine until your next Command phase."
	if host.unit_action_picker.get_selected_metadata().get("action", "") == "ancient-loadout":
		host.unit_action_help.text = "Ancient equipment: Power Weapon replaces only the Bolt Rifle. Bolt Pistol and Ceramite Fists remain. Choose again to restore the rifle. Finish Support and Warlord declarations before deployment."
	if host.Combat.UnitActions.pending(host.state).get("kind", "") == "start":
		for option: Dictionary in choices:
			if option.action == "spiritual-leader":
				host.unit_action_help.text = "Start of phase: choose an available ability or decline. Spiritual Leader removes Battle-shock from one friendly Astartes unit within 6 inches of the Chaplain. Once per battle round, 0 CP; visibility is not required."
				break
	if host.Combat.UnitActions.pending(host.state).get("kind", "") == host.Combat.DetachmentStratagems.UNSTOPPABLE_WINDOW:
		var movement_stratagem_window: Dictionary = host.Combat.UnitActions.pending(host.state)
		if movement_stratagem_window.get("action", "") == "movement" and movement_stratagem_window.get("move_type", "") in ["advance", "ordered_retreat", "desperate_escape"]:
			host.unit_action_help.text = "Before the selected Advance or Fall Back continues, choose a listed stratagem or decline. Mobile Lethality gives this unit ranged Assault and lets it shoot after Falling Back this turn."
		else:
			host.unit_action_help.text = "Before this selected move or charge continues, choose a listed stratagem or decline. Flawless Riders and Unstoppable Advance give the unit Mobile for this phase."
	if host.Combat.UnitActions.pending(host.state).get("kind", "") == "tactics":
		var tactical_move_source: Variant = "Hunter's Instincts" if host.Combat.UnitActions.pending(host.state).get("source", "") == host.Combat.DetachmentStratagems.HUNTERS_INSTINCTS else "Responsive Tactics"
		var tactical_move_record: Dictionary = host.state.get("detachment_stratagems", {}).get("tactics", {}).get(host.Combat.UnitActions.pending(host.state).get("squad", -1), {})
		host.unit_action_help.text = "%s: preview a Normal Move of up to %d inches for every model, keep the unit unengaged, then confirm." % [tactical_move_source, int(tactical_move_record.get("inches", 0))]
	if host.Combat.UnitActions.pending(host.state).get("kind", "") == host.Combat.UnitActions.TargetAuguryWeb.WINDOW:
		var augury_moment: Variant = "start" if host.Combat.UnitActions.pending(host.state).get("moment", "") == "start" else "end"
		host.unit_action_help.text = "Target Augury Web at the %s of the Techmarine unit's move: choose one friendly Adeptus Astartes Vehicle model within 3 inches of any model in that unit. That Vehicle model gains Lethal Hits for ranged and melee attacks until the start of your next Command phase. Choose a Vehicle or pass." % augury_moment
	var optics: Dictionary = host.Combat.UnitAbilities.Detection.selection(host.state)
	if not optics.is_empty():
		var effect: String = "Ignores Cover" if optics.mode == "cover" else "+6 detection on " + host.state.squads[optics.target].name
		host.unit_action_help.text = "%s active for the selected Eliminators. Shoot this unit now; other units wait." % effect
		host.unit_action_help.tooltip_text = "You may revise or cancel this preview before committing dice. The effect ends when this shooting finishes."
	if host.Combat.UnitActions.pending(host.state).get("kind", "") == "bladeguard":
		host.unit_action_help.text = "Bladeguard: +1 to your unit’s melee hit rolls OR -1 to enemy hit rolls against it, until Fight ends. Once per turn, 0 CP. Declining keeps the use. Declared attacks wait; no attack dice rolled yet."
	elif host.Combat.UnitActions.pending(host.state).get("kind", "") == "wound": host.unit_action_help.text = "Implacable Eradication: re-roll any wound dice for 0 CP, including successes, or keep the remaining rolls. Each die can only be re-rolled once. Saves wait until you finish."
	elif host.Combat.UnitActions.pending(host.state).get("kind", "") == "ingress":
		var ingress_window: Dictionary = host.Combat.UnitActions.pending(host.state)
		if bool(ingress_window.get("relic_teleportarium", false)):
			host.unit_action_help.text = "Relic Teleportarium: set up the Deathwing unit more than 6 inches horizontally from every enemy. It cannot Charge this turn. The CP is spent when selected and is not refunded if placement is canceled. Confirm only after every model fits coherently."
		else:
			host.unit_action_help.text = "Ingress: select each model and place its preview using X/Z or right-click. Confirm only after the whole unit fits coherently, more than 8 inches from enemies. Cancel preserves reserves and resources."
	elif host.Combat.UnitActions.pending(host.state).get("kind", "") == host.Combat.UnitActions.HeresyRetribution.WINDOW:
		var heresy_window: Dictionary = host.Combat.UnitActions.pending(host.state)
		var heresy_target := int(heresy_window.get("surge_target", -1))
		host.unit_action_help.text = "Heresy Begets Retribution: D6 = %d. Preview each model with X/Z or right-click. Every model moves closer; models that can reach Engagement Range must engage the selected closest enemy, and models that cannot must end as close as possible. Keep coherency and avoid engaging any other enemy, then confirm. Reset keeps the spent CP and roll." % [int(heresy_window.get("distance", 0))]
		if host.state.squads.has(heresy_target): host.unit_action_help.text += "\nSurge target: %s." % str(host.state.squads[heresy_target].get("name", "enemy unit"))
	elif host.Combat.UnitActions.pending(host.state).get("kind", "") == host.Combat.UnitActions.CrusaderSurge.WINDOW:
		host.unit_action_help.text = "Righteous Zeal: after this Crusader Squad loses a model to enemy Shooting, it can Surge once this phase. Choose to roll D6+1 inches or pass."
	elif host.Combat.UnitActions.pending(host.state).get("kind", "") == host.Combat.UnitActions.CrusaderSurge.TARGET_WINDOW:
		host.unit_action_help.text = "Righteous Zeal: roll = %d; Surge up to %d inches. Select one closest enemy, or use Purge and Sanctify to select one closest objective. Ties are selectable." % [int(host.Combat.UnitActions.pending(host.state).get("roll", {}).get("value", 0)), int(host.Combat.UnitActions.pending(host.state).get("distance", 0))]
	elif host.Combat.UnitActions.pending(host.state).get("kind", "") == host.Combat.UnitActions.CrusaderSurge.PLACEMENT:
		var crusader_window: Dictionary = host.Combat.UnitActions.pending(host.state)
		var crusader_target := int(crusader_window.get("surge_target", -1))
		var crusader_objective := int(crusader_window.get("objective", -1))
		var crusader_destination: Variant = str(host.state.squads[crusader_target].get("name", "enemy unit")) if crusader_window.get("target_type", "") == "enemy" and host.state.squads.has(crusader_target) else "Objective %d" % (crusader_objective + 1)
		host.unit_action_help.text = "Righteous Zeal: D6 = %d; move each model up to %d inches toward %s. Preview with X/Z or right-click. Preserve coherency. Engage the selected enemy if possible; otherwise end as close as possible and avoid other enemies. For an objective, enter range when possible and stay in range if already there. Confirm to finish; reset keeps the roll." % [int(crusader_window.get("roll", {}).get("value", 0)), int(crusader_window.get("distance", 0)), crusader_destination]
	elif host.Combat.UnitActions.pending(host.state).get("kind", "") in ["evade-and-survive", "evade-placement"]:
		host.unit_action_help.text = "Evade and Survive: during the opponent's Movement phase, after an enemy ends a move within 8 inches, an unengaged Lieutenant can make one normal move of D3+3 inches. Preview and confirm; the move must end unengaged."
	elif host.Combat.UnitActions.pending(host.state).get("kind", "") in ["tactical-fluidity", "tactical-fluidity-placement"]:
		if host.Combat.UnitActions.pending(host.state).get("source", "") == "storm-swift-onslaught":
			host.unit_action_help.text = "Wrath of the First Khan: if Suboden Khan's unit was eligible to fight this phase, it can make a Normal Move while unengaged or a Fall Back move while engaged. Move each model up to its Movement characteristic. Preview every model and confirm a coherent move."
		else:
			host.unit_action_help.text = "Tactical Fluidity: once per battle round for this unit, after it shoots while unengaged, move normally up to D6 inches; or at the end of the opponent's Fight phase while engaged, Fall Back up to 6 inches. Preview every model and confirm a coherent move."
	if not host.state.get("unit_abilities", {}).get("transport_window", {}).is_empty():
		var transport_window: Dictionary = host.state.unit_abilities.transport_window
		host.unit_action_help.text = "Disembark %s: place every model wholly within %s inches of the transport, without overlapping bases. Use X/Z and confirm each position; confirm the complete coherent unit when finished." % [host.state.squads[int(transport_window.passenger_squad)].name, "6" if transport_window.mode in ["combat", "emergency"] else "3"]

	if host.Combat.UnitActions.pending(host.state).get("kind", "") == "healing":
		var healing: Dictionary = host.Combat.UnitActions.pending(host.state)
		host.unit_action_help.text = "%s: %d wounds, %d left. Heal wounded survivors first; then place returned non-Characters with X/Z or right-click. Changes are previews until confirmed. Reset keeps the same roll." % [healing.get("ability_name", "Narthecium"), healing.total, healing.remaining]
	elif host.Combat.UnitActions.pending(host.state).get("kind", "") == "healing-order":
		host.unit_action_help.text = "Command: resolve available unit healing before finishing the phase. No CP cost."

	host.MainScreenFlow.update_unit_placement_controls(host)
	var selected_choice_action := str(host.unit_action_picker.get_selected_metadata().get("action", "")) if host.unit_action_picker.selected >= 0 else ""
	if host.Combat.Mission.actor(host.state) > 0:
		if str(host.state.get("mission", {}).get("stage", "")) == "force-disposition-sealed":
			host.unit_action_help.text = "CA 2026-27: simultaneous sealed Force Disposition. Both players lock privately; matchup cards stay hidden until both choices are locked."
		elif selected_choice_action in ["mission-tactical-discard", "mission-tactical-keep"]:
			host.unit_action_help.text = "End of turn (Tactical): discard one unscored active Secondary Mission card for +1 CP, or keep your active cards."
		elif selected_choice_action == "mission-tactical-tempting-target":
			host.unit_action_help.text = "A Tempting Target: choose one central or expansion objective for the active player's drawn card."
		else:
			host.unit_action_help.text = "CA 2026-27: mission preparation. Roll-offs are resolved for both players; ties require another roll. Declare Battle Ready only if applicable to your army."
	elif selected_choice_action == "mission-new-orders":
		host.unit_action_help.text = "New Orders (1 CP, once per battle in your Command phase): discard an active Tactical Secondary card and draw a replacement."
	var full_help: Variant = host.unit_action_help.text
	if not host.unit_action_help.tooltip_text.is_empty(): full_help += "\n" + host.unit_action_help.tooltip_text
	host.unit_choice_reference.text = "CURRENT CHOICE\n" + str(host.unit_action_picker.get_selected_metadata().label) + "\n\n" + full_help
	host.unit_action_help.tooltip_text = full_help
	var tactical: bool = str(host.Combat.UnitActions.pending(host.state).get("kind", "")) in ["healing", "healing-order", "ingress", "bladeguard", "wound", "evade-and-survive", "evade-placement", "tactical-fluidity", "tactical-fluidity-placement", host.Combat.DetachmentStratagems.UNSTOPPABLE_WINDOW, host.Combat.UnitActions.TargetAuguryWeb.WINDOW, host.Combat.UnitActions.HeresyRetribution.WINDOW, host.Combat.UnitActions.CrusaderSurge.WINDOW, host.Combat.UnitActions.CrusaderSurge.TARGET_WINDOW, host.Combat.UnitActions.CrusaderSurge.PLACEMENT] or not optics.is_empty() or not host.state.get("unit_abilities", {}).get("transport_window", {}).is_empty()
	if not tactical and not battle_start_setup: host.unit_action_help.text = "Choose an option, then Confirm choice."
	var opponent_reaction: Variant = not host.Combat.UnitActions.pending(host.state).is_empty() and host._match_actor() != int(host.state.active)
	var selected_choice: Variant = host.unit_action_picker.get_selected_metadata() if host.unit_action_picker.selected >= 0 else null
	var selected_label := str(selected_choice.get("label", "")) if selected_choice is Dictionary else ""
	var closed_picker_label: Variant = host.unit_action_picker.get_item_text(host.unit_action_picker.selected) if host.unit_action_picker.selected >= 0 else ""
	if host.guided_first_session or opponent_reaction or (not selected_label.is_empty() and selected_label != closed_picker_label):
		# Repeat the live label in wrapping text before the player confirms it.
		host.unit_action_help.text = selected_label
		if tactical: host.unit_action_help.text += "\n" + full_help
	host.unit_action_button.text = "Confirm mission choice" if (host.Combat.Mission.actor(host.state) > 0 or str(selected_choice.get("action", "")).begins_with("mission-")) else "Confirm choice"
	if opponent_reaction:
		host.unit_action_button.text = "Confirm reaction"
		if host.unit_decline_button.visible: host.unit_decline_button.text = "Decline reaction"
	host.unit_action_button.disabled = host.mode == "host" and host.guest_id == 0
	if host.state.get("phase", "") == "command" and not preparing and not battle_start_setup:
		var current_choice: Dictionary = host.unit_action_picker.get_selected_metadata()
		var grouped_choice: Dictionary = host.doctrine_action_panel.sync(host.state, picker_choices, current_choice, host.unit_action_button.disabled)
		if host.doctrine_action_panel.visible:
			for index in range(host.unit_action_picker.item_count):
				if host.unit_action_picker.get_item_metadata(index) == grouped_choice: host.unit_action_picker.select(index)
			host.unit_action_picker.visible = false
			if host.doctrine_action_panel.category(grouped_choice) != "other":
				host.unit_action_help.text = "Player %d · optional doctrine change" % host._local_player()
				host.unit_action_button.text = host.doctrine_action_panel.confirmation_text
				host.unit_choice_reference.text = host.doctrine_action_panel.explanation.text
				host.unit_details_button.visible = false
	host._refresh_unit_action_surface_options()
