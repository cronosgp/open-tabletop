extends RefCounted
## `_refresh_first_session_guide` extracted from main.gd; the host owns controls and state.

static func first_session_keyword(term: String, explanation: String) -> PanelContainer:
	var chip := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color("263746")
	style.border_color = Color("607b91")
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)
	style.content_margin_left = 7
	style.content_margin_right = 7
	style.content_margin_top = 3
	style.content_margin_bottom = 3
	chip.add_theme_stylebox_override("panel", style)
	chip.tooltip_text = explanation
	var label := Label.new()
	label.text = term
	label.add_theme_color_override("font_color", Color("e3edf5"))
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chip.add_child(label)
	return chip

static func refresh(host) -> void:
	if host.first_session_panel == null: return
	var guide_active: Variant = host.guided_first_session and host.combat_enabled and host.saved_army_mode
	var overlay_open: bool = host.tactical_overlay_content == host.help_scroll
	host.first_session_panel.visible = guide_active and overlay_open
	if not guide_active:
		host.first_session_guide.visible = false
		host.first_session_boundary.visible = false
		host.first_session_experiments.visible = false
		host.first_session_terms.visible = false
		if host.combat_hud != null: host.combat_hud.set_guide_progress(false)
		return
	var guide_phase := str(host.state.get("phase", ""))
	var incoherent_id: int = int(host.Combat.incoherent_squad(host.state)) if guide_phase == "end_turn" else -1
	var moved_any := false
	if guide_phase == "movement":
		var acting_for_move := int(host.state.get("active", 0))
		for squad_dict: Dictionary in host.state.get("squads", {}).values():
			if int(squad_dict.get("owner", -1)) == acting_for_move and bool(squad_dict.get("moved", false)):
				moved_any = true
				break
	var guide_key := "%d|%s|%s|%d|%d|%d|%d|%d|%d|%d|%d|%d|%d|%d" % [
		int(host.state.get("revision", -1)),
		guide_phase,
		str(host.state.get("fight_step", "")),
		int(host.state.get("turn", 1)),
		int(host.state.get("test_winner", 0)),
		int(host.state.has("last_attack")),
		int(overlay_open),
		int(host.state.get("active", 0)),
		int(incoherent_id),
		int(host.Combat.Mission.actor(host.state)),
		int(host.Combat.UnitActions.setup_actor(host.state)),
		int(host.Combat.UnitActions.battle_actor(host.state)),
		int(host.Combat.Awakened.needs_setup(host.state)),
		int(moved_any),
	]
	if host.first_session_panel.has_meta("_fs_state") and host.first_session_panel.has_meta("_fs_key") and is_same(host.first_session_panel.get_meta("_fs_state"), host.state) and str(host.first_session_panel.get_meta("_fs_key")) == guide_key:
		return
	host.first_session_panel.set_meta("_fs_state", host.state)
	host.first_session_panel.set_meta("_fs_key", guide_key)
	host.first_session_guide.visible = true
	host.first_session_boundary.visible = true
	host.first_session_experiments.visible = false
	host.first_session_terms.visible = true
	var heading := "FOLLOW THE STEPS"
	var instruction := "Resolve the highlighted choice in the Command panel. The decision banner shows whose turn it is and what is required."
	var boundary := "CAN DO: follow the highlighted controls.  •  WAIT: phase progression stays unavailable while a required choice is open."
	var step_number := 1
	var terms: Array[Dictionary] = []
	if host.state.test_winner != 0:
		var phase_steps := {"deployment": 3, "start_turn": 4, "command": 5, "movement": 6, "shooting": 7, "charge": 8, "fight": 9, "end_turn": 10}
		step_number = 10 if int(host.state.get("turn", 1)) > 1 else int(phase_steps.get(str(host.state.phase), 1))
		heading = "MATCH ENDED"
		instruction = "The recorded match has ended. Review the result and history, or start another exercise in Match setup."
		boundary = "This sample uses bounded local training lists. It does not certify full army legality or every game rule."
		terms = [{"name": "Result", "help": "The current sample has reached its end condition. You can keep exploring the board or start a different exercise."}]
	elif int(host.state.get("turn", 1)) > 1:
		step_number = 10
		heading = "FIRST TURN COMPLETE • 10 OF 10"
		instruction = "The first player's turn is complete. Continue following the phase rail through the local sample."
		boundary = "CAN DO: continue the match or review recorded actions and dice."
		terms = [{"name": "Turn", "help": "A player's turn proceeds through Command, Movement, Shooting, Charge and Fight."}, {"name": "Phase rail", "help": "The rail marks the current phase and the player's next step."}]
	elif host.Combat.Mission.actor(host.state) > 0:
		step_number = 1
		heading = "STEP 1 OF 10 • MISSION SETUP"
		instruction = "In the Command panel, resolve the highlighted mission roll-off or declaration. Repeat tied roll-offs, then continue to army choices."
		boundary = "CAN DO: use the highlighted mission control.  •  WAIT: deployment and turn actions are not available until preparation is complete."
		terms = [{"name": "Roll-off", "help": "Both players roll as directed by the selected mission. A tie asks for another roll."}, {"name": "Attacker / Defender", "help": "Mission roles determine setup responsibilities and are recorded before deployment."}]
	elif host.Combat.Awakened.needs_setup(host.state) or host.Combat.UnitActions.setup_actor(host.state) > 0:
		step_number = 2
		heading = "STEP 2 OF 10 • ARMY PREPARATION"
		instruction = "Declare each army's Warlord and Leader attachment in the Command panel. In tactical training, attach the Captain to Intercessors and the Chaplain to Assault Intercessors, then finish preparation. Keep default equipment."
		boundary = "CAN DO: make each listed declaration and review its highlighted control.  •  WAIT: deployment begins after required army choices are confirmed."
		terms = [{"name": "Leader", "help": "A Character attachment must be declared with its bodyguard unit during army setup."}, {"name": "Warlord", "help": "Declare the required Warlord before deployment."}, {"name": "Reserve", "help": "Declare the supported unit's reserve choice when the army preparation step requests it."}]
	elif host.state.phase == "deployment":
		step_number = 3
		heading = "STEP 3 OF 10 • DEPLOYMENT"
		instruction = "Place the current unit's models inside its marked zone, or accept the suggested preview positions, then confirm the unit. Repeat for each unit."
		boundary = "CAN DO: place models in the marked zone or accept the preview.  •  CANNOT: confirm a unit while its deployment is incomplete or invalid."
		terms = [{"name": "Deployment zone", "help": "The shaded area on your side of the battlefield where your models must be placed during setup."}, {"name": "Preview", "help": "Suggested positions are not final until you accept and confirm the unit's deployment."}]
	elif host.Combat.UnitActions.battle_actor(host.state) > 0:
		step_number = 4
		heading = "STEP 4 OF 10 • OPTIONAL BATTLE-START SETUP"
		instruction = "Select a Terminator unit's optional Teleport Homer, set its X/Z position and confirm, or skip it. Then choose Finish start-of-battle declarations to continue."
		boundary = "OPTIONAL: place markers for later Teleport Homer ingress.  •  REQUIRED: finish start-of-battle choices before continuing to Command."
		terms = [{"name": "Teleport Homer", "help": "An optional marker for a Terminator unit. Its supported Teleport Homer ingress choice can later use this location."}, {"name": "X/Z", "help": "Set the marker's battlefield position. Confirm the selected choice to place it."}]
	elif host.state.phase in ["start_turn", "command"]:
		step_number = 5
		heading = "STEP 5 OF 10 • COMMAND"
		instruction = "Resolve the highlighted Command choices. When ready, use Phase progression to enter Movement."
		boundary = "CAN DO: make available Command choices.  •  WAIT: do not skip an open required decision."
		terms = [{"name": "Command", "help": "The first phase of a turn. It can include mission and unit ability decisions."}, {"name": "Phase progression", "help": "The next-step control is enabled when the current phase has no unresolved required decision."}]
	elif host.state.phase == "movement":
		step_number = 6
		var acting_player: Variant = int(host.state.active)
		var moved := false
		for squad: Dictionary in host.state.squads.values():
			if squad.owner == acting_player and squad.moved: moved = true
		heading = "STEP 6 OF 10 • MOVEMENT"
		instruction = ("Select a Player %d model, choose Normal move, begin, right-click its new position and confirm the squad." % acting_player) if not moved else "Your movement is confirmed. Use Phase progression when ready to enter Shooting."
		boundary = "CAN DO: move an eligible friendly unit and confirm its new positions.  •  CANNOT: place models beyond the move allowed by the selected action."
		terms = [{"name": "Normal move", "help": "A standard move action. The interface previews legal movement distance and checks placement before confirmation."}, {"name": "Confirm squad", "help": "Records the planned positions for the unit. Review them before confirming."}]
	elif host.state.phase == "shooting" and not host.state.has("last_attack"):
		step_number = 7
		heading = "STEP 7 OF 10 • SHOOTING"
		instruction = "Select an eligible friendly unit, plan attacks against an eligible enemy, review the assignments and confirm the plan."
		boundary = "CAN DO: assign attacks the interface marks eligible, then review and confirm.  •  CANNOT: submit an incomplete attack plan."
		terms = [{"name": "Eligible target", "help": "A target the selected unit can attack under the current visibility and range checks."}, {"name": "Attack plan", "help": "A draft of weapon, target and model assignments. It resolves only after you review and confirm it."}]
	elif host.state.phase == "shooting" and host.state.has("last_attack"):
		step_number = 7
		heading = "STEP 7 OF 10 • REVIEW SHOOTING"
		instruction = "Your attack result is recorded. Choose another eligible unit or continue to Charge when ready."
		boundary = "CAN DO: review the result, inspect the board or continue when eligible units have finished shooting."
		terms = [{"name": "Combat history", "help": "Expand the history panel to review recorded actions and dice."}, {"name": "Phase progression", "help": "Continue when the shooting phase has no unresolved required choice."}]
	elif host.state.phase == "charge":
		step_number = 8
		heading = "STEP 8 OF 10 • CHARGE"
		instruction = "Choose an eligible unit, select its charge targets, roll 2D6 and resolve any placement step."
		boundary = "CAN DO: declare an available charge or continue when ready.  •  WAIT: required target and placement choices must be resolved first."
		terms = [{"name": "Charge targets", "help": "Select the eligible enemy units this charge will attempt to reach."}, {"name": "Charge roll", "help": "The 2D6 result is checked against the selected targets before placement."}]
	elif host.state.phase == "fight":
		step_number = 9
		var fight_step: Variant = str(host.state.get("fight_step", ""))
		var fight_label: String = {"pile_in": "PILE-IN", "attacks": "FIGHT", "consolidation_reaction": "REACTION", "consolidate": "CONSOLIDATE", "complete": "COMPLETE"}.get(fight_step, "FIGHT")
		heading = "STEP 9 OF 10 • %s" % fight_label
		instruction = {"pile_in": "Choose an eligible unit for pile-in, or continue if the optional step can be skipped.", "attacks": "Choose a unit in the fight order and plan its melee attacks.", "consolidation_reaction": "Resolve the available reaction attacks, then follow the fight order.", "consolidate": "Choose an eligible unit for consolidation, or continue if the optional step can be skipped.", "complete": "Fight actions are resolved. Use Phase progression to reach the end of the turn."}.get(fight_step, "Follow the highlighted Fight choice, then continue through the fight order.")
		boundary = "CAN DO: follow the current Fight step.  •  WAIT: resolve required attacks and placement before continuing."
		terms = [{"name": "Pile-in", "help": "An eligible unit can make its supported pile-in move before its melee attacks."}, {"name": "Consolidation", "help": "After fighting, an eligible unit can make its supported consolidation move."}]
	elif host.state.phase == "end_turn":
		step_number = 10
		heading = "STEP 10 OF 10 • END TURN"
		var incoherent_squad: Variant = host.Combat.incoherent_squad(host.state)
		if incoherent_squad != -1:
			var incoherent_name: Variant = str(host.state.squads.get(incoherent_squad, {}).get("name", "the incoherent unit"))
			instruction = "Select a living model from %s and use Remove selected model for coherency. The choice is required before the turn can close." % incoherent_name
			boundary = "CAN DO: choose one eligible model from the highlighted unit.  •  WAIT: Phase progression remains locked until coherency is restored."
			terms = [{"name": "Coherency", "help": "Models in a unit must remain within the supported distance of another model in that unit. At End of Turn, the owning player removes a living model when the unit is incoherent."}, {"name": "Casualty choice", "help": "The current decision lists the legal living models. Removing one is recorded and can pass the pending close to the other player."}]
		else:
			instruction = "Your phases are resolved. Use Phase progression to start the other player's turn."
			boundary = "CAN DO: inspect the board and history before continuing."
			terms = [{"name": "End turn", "help": "The turn advances to the other player after required effects and choices are resolved."}, {"name": "Phase progression", "help": "The next-step control applies the existing phase-close checks."}]
	host.first_session_heading.text = heading
	host.first_session_progress.value = step_number
	var tactical_lists: Variant = host.TrainingRoster.Tactical.matches(host.state)
	if tactical_lists and host.state.test_winner == 0:
		instruction += "\n\nTACTICAL TIP: " + host.TrainingRoster.Tactical.tip(str(host.state.phase))
		host.first_session_experiments.visible = true
		var current_window: Variant = host.TrainingRoster.Tactical.experiment_window(host.state)
		var opportunity_status := ""
		var opportunity_actor: Variant = host._match_actor()
		if opportunity_actor > 0:
			opportunity_status = host.TrainingRoster.Tactical.opportunity_status(host._available_unit_choices(opportunity_actor))
		var opportunity_line := ("\n" + opportunity_status) if not opportunity_status.is_empty() else ""
		var experiment_count: Variant = host.TrainingRoster.Tactical.experiment_count(host.state)
		host.first_session_experiments.text = "OPTIONAL EXPERIMENTS\nPROGRESS: %d / 4 observed\nDONE = observed • OPEN = available\nCURRENT WINDOW: " % experiment_count + current_window + opportunity_line + "\n" + "\n".join(host.TrainingRoster.Tactical.experiment_lines(host.state).map(func(item: String): return "• " + item))
	host.first_session_guide.text = instruction
	host.first_session_boundary.text = boundary.replace("CAN DO:", "[color=#8ad9a7]CAN DO:[/color]").replace("WAIT:", "[color=#f2df83]WAIT:[/color]").replace("CANNOT:", "[color=#f08c8c]CANNOT:[/color]").replace("OPTIONAL:", "[color=#8ad9a7]OPTIONAL:[/color]")
	host.first_session_boundary.visible = true
	host.first_session_guide.tooltip_text = instruction + "\n" + boundary
	# The guide is rebuilt synchronously during each host.state refresh. Free the
	# previous keyword cards immediately so repeated headless refreshes do not
	# accumulate queued controls until the next frame.
	var terms_sig := ""
	for term: Dictionary in terms:
		terms_sig += str(term.get("name", "")) + "|"
	if not host.first_session_terms.has_meta("_terms_sig") or str(host.first_session_terms.get_meta("_terms_sig")) != terms_sig:
		host.first_session_terms.set_meta("_terms_sig", terms_sig)
		for child in host.first_session_terms.get_children(): child.free()
		for term: Dictionary in terms:
			host.first_session_terms.add_child(host._first_session_keyword(str(term.name), str(term.help)))
	if host.combat_hud != null: host.combat_hud.set_guide_progress(true, step_number)
