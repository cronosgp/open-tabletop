extends RefCounted
## `_refresh_model_download_status` extracted from main.gd; the host owns controls and state.
const ClassicFormations = preload("res://scripts/edition_11/classic_formations.gd")
const TrainingRoster = preload("res://scripts/edition_11/training_roster.gd")

static func refresh_model_download_status(host) -> void:
	if host.local_model_status == null or host.auto_models == null: return
	if host.auto_models.button_pressed:
		host.local_model_status.text = "Models: ForceOrg miniatures download for local matches; tactical training prepares selected units and matched Intercessor Sergeant loadouts before play. Saved links are reused."
	else:
		host.local_model_status.text = "Models: Automatic downloads are off. Matches use already-available local visuals or built-in miniatures."

static func refresh_local_handoff(host) -> void:
	if host.local_player_handoff == null: return
	if (host.m11_session != null and host.m11_session.solo_ai_enabled) or (host.network_extensions != null and host.network_extensions.spectator_mode):
		host.local_handoff_last_owner = 0
		host.local_player_handoff.visible = false
		return
	if host.mode != "local" or not host.combat_enabled or host.state.get("phase", "") == "army_selection" or int(host.state.get("test_winner", 0)) != 0:
		host.local_handoff_last_owner = 0
		host.local_player_handoff.visible = false
		return
	if host.main_menu == null or host.main_menu.visible:
		host.local_player_handoff.visible = false
		return
	var actor: Variant = host._match_actor()
	if actor not in [1, 2]:
		host.local_player_handoff.visible = false
		return
	if host.local_handoff_last_owner == 0:
		# Treat Player 1 as the seat that opened a local match. If a resumed
		# host.state already belongs to Player 2, cover it with the handoff prompt.
		host.local_handoff_last_owner = 1
	if actor == host.local_handoff_last_owner:
		host.local_player_handoff.visible = false
		return
	if host.reaction_autopass != null and host.reaction_autopass.will_autopass_handoff(host):
		host.local_player_handoff.visible = false
		return
	# Public transitions (phase advances, reaction returns) need no cover
	# screen: no private choice is pending for the incoming actor, so
	# showing one would only add a click. Private pending decisions keep
	# the full handoff so the other seat never sees preselected options.
	var pending: Dictionary = host._pending_ui_decision(host.MatchDecisionView.SOURCES)
	var private_pending: bool = not pending.is_empty() and int(pending.get("priority_player_id", -1)) == actor
	if not private_pending and str(host.state.get("phase", "")) not in ["deployment", "army_selection"]:
		host.local_handoff_last_owner = actor
		host.local_player_handoff.visible = false
		return
	if host.local_player_handoff.visible and host.local_player_handoff.receiving_player == actor: return
	var phase: String = str(host.state.get("phase", "")).replace("_", " ").capitalize()
	var round_number: Variant = int(host.state.get("round", 0))
	var context := "Round %d · %s" % [round_number, phase] if round_number > 0 else phase
	host.local_player_handoff.show_for_player(actor, context)

static func refresh_mission_overview(host) -> void:
	if host.mission_overview_view == null: return
	var previous_scroll: Variant = host.mission_overview_scroll.scroll_vertical
	host.mission_overview_view.present(host._mission_overview_view_model())
	host.mission_overview_scroll.scroll_vertical = previous_scroll

static func refresh_control_hints(host) -> void:
	var bindings: Variant = host._read_control_bindings_from_input_map()
	var inspect_key: Variant = host._control_key_label(int(bindings.get(host.INPUT_INSPECT_DATASHEET, KEY_I)))
	var focus_key: Variant = host._control_key_label(int(bindings.get(host.INPUT_FOCUS_SELECTED_UNIT, KEY_F)))
	var pan_up: Variant = host._control_key_label(int(bindings.get(host.INPUT_CAMERA_PAN_UP, KEY_W)))
	var pan_down: Variant = host._control_key_label(int(bindings.get(host.INPUT_CAMERA_PAN_DOWN, KEY_S)))
	var pan_left: Variant = host._control_key_label(int(bindings.get(host.INPUT_CAMERA_PAN_LEFT, KEY_A)))
	var pan_right: Variant = host._control_key_label(int(bindings.get(host.INPUT_CAMERA_PAN_RIGHT, KEY_D)))
	var orbit_left: Variant = host._control_key_label(int(bindings.get(host.INPUT_CAMERA_ORBIT_LEFT, KEY_Q)))
	var orbit_right: Variant = host._control_key_label(int(bindings.get(host.INPUT_CAMERA_ORBIT_RIGHT, KEY_E)))
	if host.datasheet_button != null:
		host.datasheet_button.tooltip_text = "Inspect the selected match profile. Keyboard shortcut: %s." % inspect_key
	if host.combat_hud != null and host.combat_hud.has_method("set_focus_binding_label"):
		host.combat_hud.set_focus_binding_label(focus_key)
	if host.controls_help != null:
		host.controls_help.text = "Left: select miniature • Right: move / target\nWheel: zoom • Middle drag or %s/%s: orbit table\nPan: %s/%s/%s/%s (Arrows) • Shift+%s/%s: rotate base\nFocus %s • Datasheet %s • Perf %s" % [orbit_left, orbit_right, pan_up, pan_left, pan_down, pan_right, orbit_left, orbit_right, focus_key, inspect_key, "F3"]

static func refresh_action_groups(host) -> void:
	host.ActionFlowPresenter.refresh_action_groups(host)

static func refresh_unit_choices(host) -> void:
	var visible_now: bool = host.combat_enabled and ((host.state.phase == "movement" and host.begin_move_button.visible and host.action_groups.movement.container.visible) or (host.state.phase == "shooting" and (host.plan_begin.visible or host.shooting_complete.visible) and host.action_groups.attack.container.visible) or (host.state.phase == "charge" and host.state.pending_charge.is_empty() and host.action_groups.contact.container.visible) or (host.state.phase == "fight" and host.state.pending_contact.is_empty() and host.attack_draft.is_empty() and (host.action_groups.contact.container.visible or host.action_groups.attack.container.visible)))
	host.action_unit_picker.visible = visible_now
	if not visible_now:
		return
	var player: Variant = host._local_player()
	var is_disabled: bool = host._match_actor() != player or host.state.test_winner != 0 or (host.mode == "host" and host.guest_id == 0)
	host.action_unit_picker.disabled = is_disabled
	if is_disabled:
		host.action_unit_picker.visible = false
		return
	var selected_squad: int = host.state.units[host.selected].squad if host.state.units.has(host.selected) else -1
	var cache_key := "%d|%s|%s|%d|%d|%d|%d|%d" % [
		int(host.state.get("revision", -1)),
		str(host.state.get("phase", "")),
		str(host.state.get("fight_step", "")),
		int(player),
		int(host._match_actor()),
		int(host.state.get("squads", {}).size()),
		int(not host.state.get("pending_charge", {}).is_empty()),
		int(not host.state.get("pending_contact", {}).is_empty()),
	]
	var prev_match: bool = host.action_unit_picker.has_meta("_unit_choices_state") and host.action_unit_picker.has_meta("_unit_choices_key")
	if prev_match and is_same(host.action_unit_picker.get_meta("_unit_choices_state"), host.state) and str(host.action_unit_picker.get_meta("_unit_choices_key")) == cache_key and host.action_unit_picker.item_count > 0:
		var item_squads: Array = host.action_unit_picker.get_meta("_unit_choices_squads") if host.action_unit_picker.has_meta("_unit_choices_squads") else []
		var match_idx := item_squads.find(selected_squad)
		var target_idx := match_idx if match_idx >= 0 else 0
		host.action_unit_picker.select(target_idx)
		if target_idx == 0:
			var ready_cached := int(host.action_unit_picker.get_meta("_unit_choices_ready")) if host.action_unit_picker.has_meta("_unit_choices_ready") else 0
			host.action_unit_picker.set_item_text(0, "Choose a unit (%d)" % ready_cached)
		else:
			host.action_unit_picker.set_item_text(0, "Choose a unit…")
		return
	host.action_unit_picker.clear()
	host.action_unit_picker.add_item("Choose a unit…", -1)
	var item_squads: Array[int] = [-1]
	var seen: Dictionary = {}
	var ready := 0
	for model: int in host.state.units:
		var unit: Dictionary = host.state.units[model]
		var sq_id := int(unit.squad)
		if unit.owner != player or unit.wounds <= 0 or not unit.get("on_battlefield", true) or seen.has(sq_id): continue
		seen[sq_id] = true
		var error: Variant = host.MainScreenFlow.unit_choice_error(host, model)
		var name: String = "%s · #%d" % [host.state.squads[unit.squad].name, sq_id]
		host.action_unit_picker.add_item(name + (" · unavailable" if not error.is_empty() else ""), model)
		var index: Variant = host.action_unit_picker.item_count - 1
		item_squads.append(sq_id)
		host.action_unit_picker.set_item_disabled(index, not error.is_empty())
		host.action_unit_picker.set_item_tooltip(index, error if not error.is_empty() else "Select this unit. No move or attack is committed.")
		if error.is_empty(): ready += 1
		if sq_id == selected_squad: host.action_unit_picker.select(index)
	if host.action_unit_picker.selected <= 0:
		host.action_unit_picker.set_item_text(0, "Choose a unit (%d)" % ready)
		# Charge: preselect the first eligible unit so Roll charge is actionable
		# without hunting through the dropdown; selection commits nothing.
		if str(host.state.get("phase", "")) == "charge" and ready > 0:
			for idx: int in range(1, host.action_unit_picker.item_count):
				if not host.action_unit_picker.is_item_disabled(idx):
					host.action_unit_picker.select(idx)
					choose_action_unit(host, idx)
					break
	host.action_unit_picker.tooltip_text = "Select a unit here or click a miniature. Unavailable entries explain their validator restriction."
	host.action_unit_picker.set_meta("_unit_choices_state", host.state)
	host.action_unit_picker.set_meta("_unit_choices_key", cache_key)
	host.action_unit_picker.set_meta("_unit_choices_squads", item_squads)
	host.action_unit_picker.set_meta("_unit_choices_ready", ready)

static func refresh_unit_action_surface_options(host) -> void:
	if host.unit_action_surface_choice == null: return
	var previous_model: Variant = host.unit_action_surface_model
	var previous_elevation := -1.0
	if host.unit_action_surface_choice.selected >= 0:
		var previous_value: Variant = host.unit_action_surface_choice.get_item_metadata(host.unit_action_surface_choice.selected)
		if previous_value is int or previous_value is float: previous_elevation = float(previous_value)
	host.unit_action_surface_choice.clear()
	host.unit_action_surface_choice.visible = false
	host.unit_action_surface_model = -1
	if not host.combat_enabled or host.unit_action_picker.selected < 0: return
	var choice: Variant = host.unit_action_picker.get_selected_metadata()
	if not choice is Dictionary or str(choice.get("action", "")) not in ["heresy-retribution-place", "crusader-surge-place"]: return
	var model := int(choice.get("model", -1))
	if not host.state.get("units", {}).has(model): return
	var preferred: Variant = float(host.state.units[model].get("elevation", 0.0))
	if previous_model == model and previous_elevation >= 0.0: preferred = previous_elevation
	var options: Array[Dictionary] = host.Combat.Terrain.movement_surface_options(host.state, host.state.units[model])
	var selected_index := 0
	for option: Dictionary in options:
		host.unit_action_surface_choice.add_item("Destination surface: %s · %s in" % [str(option.get("name", "Surface")), host._stat_text(option.get("elevation", 0.0))])
		var index: Variant = host.unit_action_surface_choice.item_count - 1
		host.unit_action_surface_choice.set_item_metadata(index, float(option.get("elevation", 0.0)))
		host.unit_action_surface_choice.set_item_tooltip(index, "Preview this model's Surge destination on %s. Vertical distance counts unless its movement rules ignore it." % str(option.get("name", "surface")))
		if absf(float(option.get("elevation", 0.0)) - preferred) <= 0.001: selected_index = index
	host.unit_action_surface_choice.select(selected_index)
	host.unit_action_surface_choice.visible = options.size() > 1 and int(host.state.units[model].get("owner", -1)) == host._local_player()
	host.unit_action_surface_choice.disabled = host._match_actor() != host._local_player() or (host.mode == "host" and host.guest_id == 0)
	host.unit_action_surface_model = model

static func refresh_contact_elevation_options(host) -> void:
	if host.contact_elevation_choice == null: return
	var preferred: Variant = float(host.state.units[host.selected].get("elevation", 0.0)) if host.state.units.has(host.selected) else 0.0
	if host.contact_elevation_model == host.selected and host.contact_elevation_choice.selected >= 0:
		var selected_value: Variant = host.contact_elevation_choice.get_item_metadata(host.contact_elevation_choice.selected)
		if selected_value is int or selected_value is float: preferred = float(selected_value)
	host.contact_elevation_choice.clear()
	var move: Dictionary = host.state.get("pending_contact", {})
	if not host.combat_enabled or move.is_empty() or not host.state.units.has(host.selected) or not move.get("origins", {}).has(host.selected):
		host.contact_elevation_choice.visible = false
		host.contact_elevation_model = -1
		return
	var options: Array[Dictionary] = host.Combat.Terrain.movement_surface_options(host.state, host.state.units[host.selected])
	var selected_index := 0
	for option: Dictionary in options:
		host.contact_elevation_choice.add_item("%s · %s in" % [str(option.name), host._stat_text(option.elevation)])
		var index: Variant = host.contact_elevation_choice.item_count - 1
		host.contact_elevation_choice.set_item_metadata(index, float(option.elevation))
		host.contact_elevation_choice.set_item_tooltip(index, "End this model's contact move at %s. Vertical travel counts unless this move ignores vertical distance." % str(option.name))
		if absf(float(option.elevation) - preferred) <= 0.001: selected_index = index
	host.contact_elevation_choice.select(selected_index)
	host.contact_elevation_choice.visible = options.size() > 1 and host.state.units[host.selected].owner == host._local_player()
	host.contact_elevation_choice.disabled = host._match_actor() != host._local_player() or (host.mode == "host" and host.guest_id == 0)
	host.contact_elevation_model = host.selected

static func refresh_movement_elevation_options(host) -> void:
	if host.movement_elevation_choice == null: return
	var preferred := 0.0
	if host.movement_elevation_model == host.selected and host.movement_elevation_choice.selected >= 0:
		var selected_value: Variant = host.movement_elevation_choice.get_item_metadata(host.movement_elevation_choice.selected)
		if selected_value is int or selected_value is float: preferred = float(selected_value)
	elif host.state.units.has(host.selected):
		preferred = float(host.state.units[host.selected].get("elevation", 0.0))
	host.movement_elevation_choice.clear()
	if not host.combat_enabled or not host.state.units.has(host.selected):
		host.movement_elevation_choice.visible = false
		host.movement_elevation_model = host.selected
		return
	var options: Array[Dictionary] = host.Combat.Terrain.movement_surface_options(host.state, host.state.units[host.selected])
	var selected_index := 0
	for option: Dictionary in options:
		host.movement_elevation_choice.add_item("Floor · %s · %s in" % [str(option.name), host._stat_text(option.elevation)])
		var index: Variant = host.movement_elevation_choice.item_count - 1
		host.movement_elevation_choice.set_item_metadata(index, float(option.elevation))
		host.movement_elevation_choice.set_item_tooltip(index, "End this model's movement at %s. Vertical distance counts toward its movement." % str(option.name))
		if absf(float(option.elevation) - preferred) <= 0.001: selected_index = index
	host.movement_elevation_choice.select(selected_index)
	host.movement_elevation_choice.visible = host.state.phase == "movement" and options.size() > 1 and host.state.units[host.selected].owner == host._local_player()
	host.movement_elevation_choice.disabled = host._match_actor() != host._local_player() or (host.mode == "host" and host.guest_id == 0)
	host.movement_elevation_model = host.selected

static func refresh_movement_choices(host) -> void:
	host.movement_reference.visible = host.combat_enabled and host.state.phase == "movement"
	host.attack_reference.visible = host.combat_enabled and host.state.phase in ["shooting", "fight"]
	var pending_move: Dictionary = host.state.get("pending_move", {})
	if not host.combat_enabled or (host.state.phase != "movement" and pending_move.is_empty()):
		host.movement_elevation_choice.visible = false
		host.take_to_skies_choice.visible = false
		host.take_to_skies_choice.set_pressed_no_signal(false)
		host.sudden_onslaught_choice.visible = false
		host.sudden_onslaught_choice.set_pressed_no_signal(false)
		return
	host._refresh_movement_elevation_options()
	var errors: Array[String] = []
	var references: Array[String] = []
	var reference_lines: Array[String] = ["MOVEMENT OPTIONS"]
	# Every movement type shares the same command window, revision and pending
	# decision gate. Evaluate that authoritative gate once, then only perform
	# the move-type-specific checks for each reference row.
	var command_error: Variant = host._ui_command_error(host._local_player())
	if host.mode == "host" and host.guest_id == 0: command_error = "Waiting for player 2 to connect."
	for move_type: String in host.MOVE_TYPES:
		var error: Variant = host.Combat.movement_choice_error_after_command(host.state, host._local_player(), host.selected, move_type, command_error)
		errors.append(error)
		var reference: Variant = host.KeywordGlossary.describe_move_type(move_type)
		references.append(reference)
		reference_lines.append(reference + ("\nUnavailable now: " + error if not error.is_empty() else "\nAvailable for the selected unit."))
	var choosing: bool = host.state.pending_move.is_empty()
	var own_model: bool = host.state.units.has(host.selected) and host.state.units[host.selected].owner == host._local_player() and host.state.units[host.selected].wounds > 0 and host.state.units[host.selected].get("on_battlefield", true)
	var selected_move: String = host.MOVE_TYPES[host.movement_choice.selected] if host.movement_choice.selected >= 0 and host.movement_choice.selected < host.MOVE_TYPES.size() else ""
	var selected_squad: Variant = int(host.state.units[host.selected].get("squad", -1)) if own_model else -1
	var take_skies_draft: Variant = host._movement_take_to_skies_draft(selected_squad) if own_model else {}
	var pending_take_skies: bool = not take_skies_draft.is_empty()
	var take_skies_available := false
	var selected_move_index: Variant = host.MOVE_TYPES.find(selected_move)
	if own_model and host.state.phase == "movement" and choosing and command_error.is_empty() and selected_move_index >= 0 and selected_move_index < errors.size():
		take_skies_available = errors[selected_move_index].is_empty() and host.Combat.Terrain.squad_can_fly(host.state, selected_squad) and selected_move in ["normal", "advance", "ordered_retreat", "desperate_escape", "transdimensional_advance"]
	host.take_to_skies_choice.visible = take_skies_available or pending_take_skies
	host.take_to_skies_choice.disabled = not take_skies_available or host._match_actor() != host._local_player() or (host.mode == "host" and host.guest_id == 0)
	if pending_take_skies:
		host.take_to_skies_choice.set_pressed_no_signal(true)
	elif not take_skies_available:
		host.take_to_skies_choice.set_pressed_no_signal(false)
	var declaration_text := ""
	if pending_take_skies:
		var unlimited_transdimensional: bool = take_skies_draft.get("transdimensional_displacement", false)
		declaration_text = "TAKE TO THE SKIES DECLARED • " + ("unlimited Advance cap remains" if unlimited_transdimensional else ("HOVER: no movement reduction" if float(take_skies_draft.get("take_to_skies_penalty", 0.0)) == 0.0 else "maximum move reduced by 2 inches")) + " • FLY models pass through all models and terrain"
		reference_lines.append(declaration_text)
	host.movement_reference.text = "\n\n".join(reference_lines)
	var sudden_available := false
	if own_model and host.state.phase == "movement" and choosing and selected_move == "advance":
		sudden_available = host.Combat.DetachmentStratagems.error(host.state, host._local_player(), host.state.units[host.selected].squad, host.Combat.DetachmentStratagems.SUDDEN_ONSLAUGHT).is_empty()
	host.sudden_onslaught_choice.visible = sudden_available
	host.sudden_onslaught_choice.disabled = host.mode == "host" and host.guest_id == 0
	if not sudden_available: host.sudden_onslaught_choice.set_pressed_no_signal(false)
	var stage := 1 if own_model else 0
	var message := "Choose a model in the army list or click a miniature."
	if host.state.phase == "movement" and choosing and not host.state.units.has(host.selected):
		host.selection_card.get_parent().visible = false
		host.begin_move_button.visible = false
		host.action_groups.movement.reason.visible = false
	if own_model: message = "Choose a move, then Begin move. Unavailable choices list the reason below."
	if own_model and choosing and not errors.has(""):
		stage = 0
		message = "No move available for this selection. Choose another unit or continue."
		if host.state.squads[host.state.units[host.selected].squad].moved:
			stage = 4
			choosing = false
			message = "Move complete. Choose another unit or continue to Shooting."
			host.begin_move_button.visible = false
			host.action_groups.movement.reason.visible = false
	if not host.state.pending_move.is_empty():
		stage = 2
		message = "Select each model; right-click its destination."
		if not host.state.pending_move.get("spent", {}).is_empty() and not host.finish_move_button.disabled:
			stage = 3
			message = "Review the preview. Confirm move, or keep adjusting models."
	if host._match_actor() != host._local_player():
		message = "Waiting for player %d to resolve movement." % host._match_actor()
		host.movement_choices.visible = false
		host.begin_move_button.visible = false
		host.sudden_onslaught_choice.visible = false
		host.take_to_skies_choice.visible = false
		host.action_groups.phase.reason.visible = false
	host.movement_choices.configure(host.movement_choice.selected, errors, references, stage, choosing and own_model, message)

static func refresh_contact_flow(host) -> void:
	host.CombatFlowPresenter.refresh_contact_flow(host)

static func refresh_blockers_help(host) -> void:
	var sections: Array[String] = []
	var references: Array[String] = []
	for key: String in host.action_groups:
		var group: Dictionary = host.action_groups[key]
		if not group.container.visible or group.reason.text.is_empty(): continue
		var blocked := false
		for control: Control in group.controls:
			if control is BaseButton and control.visible and control.disabled: blocked = true
		if not blocked: continue
		var heading: String = group.container.get_child(0).text
		var entry := heading + "\n" + str(group.reason.text)
		var rule: Variant = host.KeywordGlossary.describe_action_group_reference(key, str(host.state.get("phase", "")))
		if not rule.is_empty() and rule not in references: references.append(rule)
		sections.append(entry)
	host.blockers_button.visible = host.combat_enabled and not sections.is_empty() and int(host.state.get("test_winner", 0)) == 0
	host.blockers_reference.visible = host.combat_enabled and not sections.is_empty()
	host.blockers_rules_toggle.visible = host.combat_enabled and not references.is_empty()
	host.blockers_rules.visible = host.blockers_rules_toggle.visible and host.blockers_rules_toggle.button_pressed
	host.blockers_rules.text = "\n\n".join(references)
	host.blockers_reference.text = "CURRENT UNAVAILABLE ACTIONS\n\n" + "\n\n".join(sections) if not sections.is_empty() else "No current action blockers to explain. Select an action in the Command panel to inspect its available choices."

static func refresh_force_disposition_help(host) -> void:
	if host.official_force_disposition_help == null: return
	var recommended: Array[Dictionary] = host.MainScreenFlow.recommended_layouts_for_host(host)
	host.MainScreenFlow.update_recommended_layout_labels(host, recommended)
	host.MainScreenFlow.update_recommended_layout_actions(host, recommended)
	var base_text := ""
	if host._mission_force_disposition_reveal_pending():
		base_text = "Player %d is locking a Force Disposition. The first choice stays hidden until both players have locked theirs." % host.Combat.Mission.actor(host.state)
	elif host._sealed_force_disposition_reveal_available():
		base_text = "In local play, each player locks a Force Disposition after the match starts. The matchup and primary cards appear only after both choices are locked. Direct primary overrides use the visible setup controls instead."
	elif host.checked_rosters_choice == null or not host.checked_rosters_choice.button_pressed:
		base_text = "Force Dispositions cover all 5 Chapter Approved stances (Take and Hold, Purge the Foe, Reconnaissance, Disruption, Priority Assets) across a 5x5 matchup matrix. Without a checked roster, use the direct primary selections below."
	else:
		var p1_disposition: Variant = str(host.Combat.Mission.FORCE_DISPOSITIONS.get(host._selected_official_force_disposition(1), "Unknown"))
		var p2_disposition: Variant = str(host.Combat.Mission.FORCE_DISPOSITIONS.get(host._selected_official_force_disposition(2), "Unknown"))
		var p1_default: Variant = host.Combat.Mission.default_primary_mission(host._selected_official_force_disposition(1), host._selected_official_force_disposition(2))
		var p2_default: Variant = host.Combat.Mission.default_primary_mission(host._selected_official_force_disposition(2), host._selected_official_force_disposition(1))
		var p1_default_name: Variant = str(host.Combat.Mission.PRIMARY_MISSIONS.get(p1_default, {}).get("name", "Battlefield Dominance"))
		var p2_default_name: Variant = str(host.Combat.Mission.PRIMARY_MISSIONS.get(p2_default, {}).get("name", "Battlefield Dominance"))
		var p1_mode: Variant = "matchup default" if bool(host.official_primary_matchup_defaults.get(1, true)) else "direct override"
		var p2_mode: Variant = "matchup default" if bool(host.official_primary_matchup_defaults.get(2, true)) else "direct override"
		var p1_detachment: Dictionary = host.Combat.RosterValidation.detachment_for("Space Marines", host._selected_marine_detachment())
		var p2_detachment: Dictionary = host.Combat.RosterValidation.detachment_for("Necrons")
		var p1_detachment_name := str(p1_detachment.get("name", "unsupported detachment"))
		var p2_detachment_name := str(p2_detachment.get("name", "unsupported detachment"))
		var p1_available_names: Array[String] = []
		var p2_available_names: Array[String] = []
		for disposition_id: Variant in p1_detachment.get("force_dispositions", []):
			p1_available_names.append(str(host.Combat.Mission.FORCE_DISPOSITIONS.get(str(disposition_id), disposition_id)))
		for disposition_id: Variant in p2_detachment.get("force_dispositions", []):
			p2_available_names.append(str(host.Combat.Mission.FORCE_DISPOSITIONS.get(str(disposition_id), disposition_id)))
		base_text = "Available from selected detachments — P1 %s: %s; P2 %s: %s. Choices: P1 %s; P2 %s. Matchup defaults: P1 %s; P2 %s. Current primary modes: P1 %s; P2 %s. Turn each default checkbox off to override or back on to restore the matchup card." % [p1_detachment_name, ", ".join(PackedStringArray(p1_available_names)), p2_detachment_name, ", ".join(PackedStringArray(p2_available_names)), p1_disposition, p2_disposition, p1_default_name, p2_default_name, p1_mode, p2_mode]
	if not recommended.is_empty():
		base_text += "\n" + host.MainScreenFlow.recommended_layouts_text(recommended)
	host.official_force_disposition_help.text = base_text
	host.MainScreenFlow.auto_select_recommended_layout(host, recommended)

static func refresh_secondary_mission_help(host) -> void:
	if host.official_secondary_help == null: return
	var ui: Dictionary = host.official_mission_ui
	var mode_picker: OptionButton = ui.get("secondary_mode_choice", null)
	if mode_picker != null and mode_picker.selected >= 0 and str(mode_picker.get_item_metadata(mode_picker.selected)) == "tactical":
		host.official_secondary_help.text = "Tactical Missions: each player draws up to 2 cards from a deterministic host-shuffled deck at Command start (Defend Stronghold is deferred in Round 1; impossible targets are redrawn). Spend 1 CP once per battle for New Orders, or discard an unscored active card at turn end for +1 CP."
		return
	var custom_toggle: CheckBox = ui.get("custom_secondary_toggle", null)
	if custom_toggle != null and custom_toggle.button_pressed:
		var picker_a: OptionButton = ui.get("secondary_card_a", null)
		var picker_b: OptionButton = ui.get("secondary_card_b", null)
		var card_a := str(picker_a.get_item_metadata(picker_a.selected)) if picker_a != null and picker_a.selected >= 0 else ""
		var card_b := str(picker_b.get_item_metadata(picker_b.selected)) if picker_b != null and picker_b.selected >= 0 else ""
		if card_a == card_b:
			host.official_secondary_help.text = "Choose two distinct Secondary Mission cards for a custom Fixed combination."
			return
		var name_a := str(host.Combat.Mission.SECONDARY_CARD_NAMES.get(card_a, card_a))
		var name_b := str(host.Combat.Mission.SECONDARY_CARD_NAMES.get(card_b, card_b))
		host.official_secondary_help.text = "Custom Fixed pair: %s + %s (20 VP max per card)." % [name_a, name_b]
		return
	match host._selected_official_secondary_pair():
		"engage-assassination": host.official_secondary_help.text = "Engage on All Fronts + Assassination. Both players use this fixed pair."
		"engage-bring-it-down": host.official_secondary_help.text = "Engage on All Fronts + Bring It Down. Score 4VP for each enemy model with 10+ Wounds destroyed this turn (max 20VP per card); both armies need an eligible target."
		"engage-grievous-blow": host.official_secondary_help.text = "Engage on All Fronts + A Grievous Blow. Score 4VP per enemy unit with a starting strength of 13+ destroyed this turn, up to 5VP; both armies need an eligible unit."
		"engage-secure-no-mans-land": host.official_secondary_help.text = "Engage on All Fronts + Secure No Man's Land. Score 5VP at the end of your turn if you control at least two objectives outside both deployment zones."
		"engage-no-prisoners": host.official_secondary_help.text = "Engage on All Fronts + No Prisoners. At the end of each turn, score 2VP for each enemy unit destroyed that turn, up to 5VP."
		"engage-behind-enemy-lines": host.official_secondary_help.text = "Engage on All Fronts + Behind Enemy Lines. Score 3VP for each friendly unit wholly within the opponent's deployment zone at the end of your turn, up to 5VP; Aircraft and Battle-shocked units do not count."
		"engage-centre-ground": host.official_secondary_help.text = "Engage on All Fronts + Centre Ground. At the end of your turn, score 5VP if a friendly unit is within 3 inches of the battlefield centre and no enemy unit is within 6 inches; score 3VP instead if no enemy unit is within 3 inches. Aircraft and Battle-shocked units cannot establish friendly presence."
		"engage-display-of-might": host.official_secondary_help.text = "Engage on All Fronts + Display of Might. Score 2VP at the end of your turn or 5VP at the end of your opponent's turn if you have more eligible units wholly in No Man's Land. Aircraft and Battle-shocked units do not count."
		"engage-overwhelming-force": host.official_secondary_help.text = "Engage on All Fronts + Overwhelming Force. Score 3VP for each enemy unit destroyed this turn that was within range of an objective at turn start, up to 5VP."
		"engage-outflank": host.official_secondary_help.text = "Engage on All Fronts + Outflank. Score 3VP for an eligible unit near a battlefield edge and outside your territory, or 5VP for units near opposite edges when at least one is outside your territory. Aircraft and Battle-shocked units do not count."
		"engage-forward-position": host.official_secondary_help.text = "Engage on All Fronts + Forward Position. Score 5VP for controlling the opponent's home objective and 5VP for each expansion objective you control at the end of your turn."
		"engage-defend-stronghold": host.official_secondary_help.text = "Engage on All Fronts + Defend Stronghold. From battle round two, score 3VP at the end of your opponent's turn if you control your home objective, plus 2VP if no enemy units are within your deployment zone."
		"engage-tempting-target": host.official_secondary_help.text = "Engage on All Fronts + A Tempting Target. After the central objectives are rolled, each opponent chooses one central or expansion objective for the other player. Score 5VP at the end of your turn if you control your chosen target."

static func refresh_official_layout_controls(host) -> void:
	if host.official_layout_heading == null: return
	var active: Variant = host.official_mission_choice.button_pressed
	var sealed_reveal: Variant = host._sealed_force_disposition_reveal_available()
	var hidden_reveal_pending: Variant = host._mission_force_disposition_reveal_pending()
	var show_force_disposition_controls: Variant = active and host.checked_rosters_choice.button_pressed and not sealed_reveal
	if host.combat_enabled and host.Combat.Mission.enabled(host.state) and not hidden_reveal_pending:
		var revealed_dispositions: Variant = host.Combat.Mission.force_disposition_assignments(host.state)
		if revealed_dispositions.size() == 2 and revealed_dispositions != host.official_force_disposition_choices:
			host._select_official_force_dispositions(revealed_dispositions)
	host.official_force_disposition_heading.visible = show_force_disposition_controls
	host.official_force_disposition_choice_p1.visible = show_force_disposition_controls
	host.official_force_disposition_heading_p2.visible = show_force_disposition_controls
	host.official_force_disposition_choice_p2.visible = show_force_disposition_controls
	host.official_force_disposition_help.visible = active
	host.official_force_disposition_choice_p1.disabled = not show_force_disposition_controls or host.mode != "local"
	host.official_force_disposition_choice_p2.disabled = not show_force_disposition_controls or host.mode != "local"
	host._refresh_force_disposition_help()
	host.official_primary_heading.visible = active
	host.official_primary_matchup_default_p1.visible = active and host.checked_rosters_choice.button_pressed and not hidden_reveal_pending
	host.official_primary_choice.visible = active and not sealed_reveal
	host.official_primary_help.visible = active
	host.official_primary_heading_p2.visible = active
	host.official_primary_matchup_default_p2.visible = active and host.checked_rosters_choice.button_pressed and not hidden_reveal_pending
	host.official_primary_choice_p2.visible = active and not sealed_reveal
	host.official_primary_help_p2.visible = active
	var has_matchup_defaults: Variant = host._selected_official_force_dispositions().size() == 2
	host.official_primary_matchup_default_p1.disabled = not active or not host.checked_rosters_choice.button_pressed or host.mode != "local" or hidden_reveal_pending
	host.official_primary_matchup_default_p2.disabled = not active or not host.checked_rosters_choice.button_pressed or host.mode != "local" or hidden_reveal_pending
	host.official_primary_choice.disabled = not active or host.mode != "local" or sealed_reveal or (has_matchup_defaults and host.official_primary_matchup_default_p1.button_pressed)
	host.official_primary_choice_p2.disabled = not active or host.mode != "local" or sealed_reveal or (has_matchup_defaults and host.official_primary_matchup_default_p2.button_pressed)
	var ui: Dictionary = host.official_mission_ui
	var mode_picker: OptionButton = ui.get("secondary_mode_choice", null)
	var is_tactical := mode_picker != null and mode_picker.selected >= 0 and str(mode_picker.get_item_metadata(mode_picker.selected)) == "tactical"
	var custom_toggle: CheckBox = ui.get("custom_secondary_toggle", null)
	var is_custom_fixed := not is_tactical and custom_toggle != null and custom_toggle.button_pressed
	var can_edit: bool = bool(active) and str(host.mode) == "local"
	if mode_picker != null:
		mode_picker.visible = active
		mode_picker.disabled = not can_edit
	host.official_secondary_heading.visible = active
	host.official_secondary_choice.visible = active and not is_tactical and not is_custom_fixed
	host.official_secondary_help.visible = active
	host.official_secondary_choice.disabled = not can_edit or is_tactical or is_custom_fixed
	if custom_toggle != null:
		custom_toggle.visible = active and not is_tactical
		custom_toggle.disabled = not can_edit
	for key: String in ["secondary_card_a", "secondary_card_b"]:
		var card_picker: OptionButton = ui.get(key, null)
		if card_picker != null:
			card_picker.visible = active and is_custom_fixed
			card_picker.disabled = not can_edit
	var seed_label: Label = ui.get("tactical_seed_label", null)
	var seed_input: SpinBox = ui.get("tactical_seed_input", null)
	if seed_label != null: seed_label.visible = active and is_tactical
	if seed_input != null:
		seed_input.visible = active and is_tactical
		seed_input.editable = can_edit
	var twist_heading: Label = ui.get("twist_heading", null)
	var twist_choice: OptionButton = ui.get("twist_choice", null)
	var twist_help: Label = ui.get("twist_help", null)
	if twist_heading != null: twist_heading.visible = active
	if twist_choice != null:
		twist_choice.visible = active
		twist_choice.disabled = not can_edit
		if twist_help != null:
			twist_help.visible = active
			var twist_id := str(twist_choice.get_item_metadata(twist_choice.selected)) if twist_choice.selected >= 0 else "none"
			twist_help.text = host.Combat.Mission.MissionTwists.twist_summary(twist_id)
	var underdog_box: CheckBox = ui.get("underdog_choice", null)
	if underdog_box != null:
		underdog_box.visible = active
		underdog_box.disabled = not can_edit
	var sealed_sim_box: CheckBox = ui.get("sealed_simultaneous_choice", null)
	if sealed_sim_box != null:
		sealed_sim_box.visible = active and sealed_reveal
		sealed_sim_box.disabled = not active or (host.mode not in ["local", "host"]) or host.combat_enabled
	var selected_layout: String = host._selected_official_terrain_layout()
	var mirrored_primary: Variant = host._selected_official_primary_mission(1) == "battlefield-dominance" and host._selected_official_primary_mission(2) == "battlefield-dominance"
	if host.Combat.Terrain.is_custom_layout_id(selected_layout):
		host.official_layout_heading.text = "Custom battlefield · validated local gameplay terrain"
		host.official_layout_heading.tooltip_text = "Authoritative geometry compiled from the project-owned Map-Object Library; cosmetic props never alter rules."
	else:
		host.official_layout_heading.text = "11e Event Companion official terrain · 16-piece Armageddon polygons" if host.Combat.Terrain.is_official_board_layout(selected_layout) else "11e Event Companion terrain · [Legacy Proxy] 6-area bounded training proxy"
		host.official_layout_heading.tooltip_text = "All 52 Event Companion 11e Battlefields: Armageddon layouts (15 mirror pairs, 30 asymmetric cross-pairs, 6 single-map defaults and 1 43x43 Skirmish board) with arbitrary-angle convex polygons, per-feature Dense/Light categories and Terrain Objectives bound to their enclosing areas. Legacy v1 proxy layouts stay selectable for old saves."
	host.official_layout_heading.visible = active
	host.official_layout_choice.visible = active
	host.official_layout_preview.visible = active
	host.official_layout_preview_status.visible = active
	if active: host._refresh_official_layout_preview()

static func refresh_official_layout_preview(host) -> void:
	if host.official_layout_choice == null or host.official_layout_preview == null or host.official_layout_preview_status == null: return
	var layout_id: String = host._selected_official_terrain_layout()
	var rel_image: String = host.Combat.Terrain.event_layout_image_path(layout_id)
	host.official_layout_preview.texture = null
	if host.Combat.Terrain.is_custom_layout_id(layout_id):
		var custom: Dictionary = host.official_custom_maps.get(layout_id, {})
		var map_name := str(custom.get("name", layout_id))
		var obj_count: int = custom.get("objects", []).size()
		var dep := str(custom.get("deployment_map_id", "hammer-and-anvil"))
		host.official_layout_preview_status.text = "Custom battlefield '%s' (%s, %d object(s)). Authoritative terrain geometry is embedded in the match manifest and shared with LAN guests." % [map_name, dep, obj_count]
		return
	if host.Combat.Terrain.is_official_board_layout(layout_id):
		var official: Dictionary = host.Combat.Terrain.layout(layout_id)
		var official_areas: Array = official.get("areas", []) if official.get("areas", []) is Array else []
		var dep_map_id: String = str(host.Combat.Terrain.deployment_map_for_layout(layout_id))
		var dep_name := str(host.Combat.Mission.deployment_map_spec(dep_map_id).get("name", dep_map_id))
		host.official_layout_preview_status.text = "Official 11e Event Companion 16-piece board (%d polygon Terrain Areas). %s deployment map auto-selected. Terrain Objectives bind directly to their enclosing areas." % [official_areas.size(), dep_name]
		return
	if not rel_image.is_empty():
		var cache_path: Variant = ProjectSettings.globalize_path("res://" + rel_image)
		if FileAccess.file_exists(cache_path):
			var image := Image.new()
			if image.load(cache_path) == OK:
				host.official_layout_preview.texture = ImageTexture.create_from_image(image)
				host.official_layout_preview_status.text = "[Legacy Proxy] Terrain preview only. Mission, objectives, deployment and scoring stay unchanged. Runtime terrain uses bounded 6-area wall and first-floor proxies; choose an official v2 board for 16-piece Armageddon geometry."
				return
	var dep_map_id2: String = str(host.Combat.Terrain.deployment_map_for_layout(layout_id))
	if dep_map_id2 != "hammer-and-anvil":
		var dep_name2 := str(host.Combat.Mission.deployment_map_spec(dep_map_id2).get("name", dep_map_id2))
		host.official_layout_preview_status.text = "[Legacy Proxy] %s deployment map: bounded 6-area Event Companion proxy terrain and 5 objectives across a 60 x 44 board." % dep_name2
		return
	host.official_layout_preview_status.text = "[Legacy Proxy] The 11th-edition source diagram is not cached on this computer. The preset remains playable with bounded wall and first-floor proxies."

static func refresh_army_choices(host) -> void:
	if host.saved_army_pickers.is_empty(): return
	var checked_rosters: bool = host.checked_rosters_choice.button_pressed
	var presets: Variant = host.TrainingRoster.presets(checked_rosters)
	if not checked_rosters:
		presets.append_array(TrainingRoster.classic_presets())
	for owner: int in host.saved_army_pickers:
		var picker: OptionButton = host.saved_army_pickers[owner]
		var previous := ""
		if picker.item_count > 0 and picker.get_selected_metadata() is Dictionary: previous = str(picker.get_selected_metadata().get("id", ""))
		picker.clear()
		picker.add_item("Player %d: choose a saved list" % owner)
		picker.set_item_metadata(0, {})
		for list: Dictionary in presets:
			if not str(list.get("preset_formation_id", "")).is_empty():
				var classic_total := int(ClassicFormations.formation_total(str(list.get("preset_formation_id", ""))))
				var preset_tier := str(list.get("preset_tier", ""))
				var tier_label := "Starter" if preset_tier == "starter" else ("Strike Force" if preset_tier == "strike_force" else "Classic")
				var tier_points_label := "%d pts" % classic_total
				if preset_tier == "strike_force":
					var strike_detachments: Array = list.get("detachments", []) if list.get("detachments", []) is Array else []
					tier_points_label += " · %d detachments" % strike_detachments.size()
					if bool(list.get("allow_allies", false)):
						tier_points_label += " · allies"
				picker.add_item("P%d • [%s] %s — %s • %s" % [owner, tier_label, list.faction, list.name, tier_points_label])
			else:
				var report: Variant = host.Combat.RosterValidation.inspect(list) if str(list.get("id", "")).begins_with("preset:checked-mfm16") else host.TrainingRoster.inspect(list)
				picker.add_item("P%d • %s • %d/%d pts" % [owner, list.name, report.total, list.points_limit])
			picker.set_item_metadata(picker.item_count - 1, list.duplicate(true))
			if list.id == previous or (previous.is_empty() and str(list.id) == "reference:core-v2:Space Marines"): picker.select(picker.item_count - 1)
		for profile: Dictionary in host.army_builder.store.data.profiles:
			for list: Dictionary in profile.lists:
				picker.add_item("%s / %s" % [profile.name, list.name])
				picker.set_item_metadata(picker.item_count - 1, list.duplicate(true))
				if list.id == previous: picker.select(picker.item_count - 1)
		if checked_rosters and (previous.is_empty() or previous.begins_with("preset:") or previous.begins_with("reference:")):
			for index in range(picker.item_count):
				var candidate: Variant = picker.get_item_metadata(index)
				if candidate is Dictionary and candidate.get("id", "") == "preset:checked-mfm16:" + ("Space Marines" if owner == 1 else "Necrons"): picker.select(index)
	host._review_saved_armies()

static func refresh_side_anchors(host) -> void:
	if host.side_anchor_root == null: return
	var seat: Variant = host._table_seat() if host.combat_enabled else 0
	var half: Vector2 = host.Rules.half_board(host.state)
	var key: Variant = "%s:%s:%s:%s:%s" % [host.combat_enabled, seat, half, host._player_outward(1), host._player_outward(2)]
	if key == host.side_anchor_key: return
	host.side_anchor_key = key
	for child in host.side_anchor_root.get_children():
		host.side_anchor_root.remove_child(child)
		child.queue_free()
	if not host.combat_enabled: return
	for player: int in [1, 2]:
		var outward: Vector2 = host._player_outward(player)
		if outward.length_squared() < 0.01:
			outward = Vector2(-1, 0) if player == 1 else Vector2(1, 0)
		var direction := outward.normalized()
		var reach_x: float = half.x / absf(direction.x) if absf(direction.x) > 0.001 else INF
		var reach_z: float = half.y / absf(direction.y) if absf(direction.y) > 0.001 else INF
		var edge := direction * minf(reach_x, reach_z) * 0.9
		var marker := Label3D.new()
		marker.text = "P%d" % player
		marker.font_size = 30
		marker.pixel_size = 0.011
		marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		marker.position = Vector3(edge.x, 0.35, edge.y)
		var pt: Dictionary = host.UiTokens.player_theme(player)
		var p_color: Color = pt.bright
		marker.modulate = p_color if player == seat else p_color.lerp(Color("6c7c8d"), 0.45)
		marker.outline_size = 6
		marker.outline_modulate = Color("0d121a")
		host.side_anchor_root.add_child(marker)

static func refresh_decision_camera(host) -> void:
	if host.auto_frame_toggle == null or not host.auto_frame_toggle.button_pressed: return
	# Gameplay is reparented out of the workshop tabs during a match.
	if not host.combat_enabled or host.main_menu == null or host.main_menu.visible or host.tactical_overlay_content != null: return
	# Phase start: frame the acting army broadly regardless of any stale
	# selection carried over from the previous phase. Declaration/defense/
	# reaction close-ups keep priority and do not consume the phase start;
	# the overview applies at the first ordinary framing of the phase.
	var phase_now := str(host.state.get("phase", ""))
	var subject: Variant = host._decision_camera_subject()
	var subject_key := str(subject.get("key", ""))
	if str(host.get_meta("_camera_phase_seen", "")) != phase_now and (subject_key.begins_with("unit:") or subject_key.begins_with("army:")):
		subject = host._decision_camera_subject(-1)
		host.set_meta("_camera_phase_seen", phase_now)
	var key := str(subject.get("key", ""))
	var board_area: Variant = host._camera_board_area()
	if key.is_empty(): return
	if key == host.last_camera_key and (host.camera_manual_override or host.last_camera_area.is_equal_approx(board_area)): return
	var plan: Variant = host.DecisionCamera.plan(host.camera, host.pivot, host.state, subject.models, board_area, host.angle, bool(subject.get("overview", false)))
	if plan.is_empty(): return
	if key != host.last_camera_key: host.camera_manual_override = false
	host.last_camera_key = key
	host.last_camera_area = board_area
	host._apply_camera_plan(plan)

static func refresh_tactical_opportunity_cue(host) -> void:
	if host.tactical_opportunity_label == null: return
	var cue := ""
	if host.combat_enabled and host.guided_first_session and host.saved_army_mode and int(host.state.get("test_winner", 0)) == 0 and host.TrainingRoster.Tactical.matches(host.state):
		var actor: Variant = host._match_actor()
		if actor > 0:
			cue = host.TrainingRoster.Tactical.opportunity_status(host._available_unit_choices(actor))
			if not cue.is_empty() and host.mode != "local" and actor != host._local_player():
				cue = "WAITING — Player %d: %s" % [actor, cue]
		if not host.state.get("manual_allocation", false):
			cue = "Automatic allocation assist is active. Start new tactical training for defender choices." + ("\n" + cue if not cue.is_empty() else "")
	host.tactical_opportunity_label.add_theme_color_override("font_color", Color("e8bd73") if host.combat_enabled and not host.state.get("manual_allocation", false) else Color("8ad9a7"))
	host.tactical_opportunity_label.text = cue
	host.tactical_opportunity_label.tooltip_text = cue
	host.tactical_opportunity_label.visible = not cue.is_empty()

static func refresh_decision(host) -> void:
	host.CombatFlowPresenter.refresh_decision(host)

static func refresh_first_session_guide(host) -> void:
	host.GuidedSessionPresenter.refresh(host)

static func refresh_army_roster(host) -> void:
	if host.army_roster == null or not host.combat_enabled:
		return
	var shown_player: Variant = host._match_actor()
	if shown_player <= 0:
		shown_player = int(host.state.get("active", 1))
	host.army_roster.present(host.state, host.selected, shown_player)

static func refresh_selection_card(host) -> void:
	host._refresh_army_roster()
	host.selection_stats.visible = false
	host.selection_health.visible = false
	if not host.state.units.has(host.selected):
		var setup_context: bool = host.combat_enabled and (host.state.get("phase", "") == "army_selection" or host.Combat.UnitActions.setup_actor(host.state) > 0 or host.Combat.UnitActions.battle_actor(host.state) > 0 or host.Combat.Mission.actor(host.state) > 0)
		host.selection_card.get_parent().visible = not setup_context
		host.selection_card.text = "No model selected. Click a miniature."
		host.datasheet_button.visible = false
		host.datasheet_details.visible = false
		return
	var unit: Dictionary = host.state.units[host.selected]
	if not host.combat_enabled:
		host.selection_card.text = "Model %d\n%s" % [host.selected, "Moved" if unit.moved else "Ready to move"]
		host.datasheet_button.visible = false
		host.datasheet_details.visible = false
		return
	var squad: Dictionary = host.state.squads[unit.squad]
	host.datasheet_button.visible = true
	host.datasheet_details.visible = host.tactical_overlay_content == host.datasheet_details
	if host.datasheet_details.visible:
		if host.datasheet_presented_model_id != host.selected:
			host.datasheet_details.scroll_vertical = 0
			host.datasheet_details.scroll_horizontal = 0
			host.datasheet_presented_model_id = host.selected
		host.datasheet_view.present(host._selected_datasheet_model(unit, squad))
	host.selection_card.get_parent().visible = true
	var owner_id := int(unit.get("owner", 1))
	var owner_pal: Dictionary = host.UiTokens.player_theme(owner_id)
	if host.selection_panel != null:
		host.selection_panel.visible = true
		var panel_key := "%d|%s|%s" % [owner_id, host.UiTokens.player_palette_id, str(host.UiTokens.high_contrast_borders)]
		if host._selection_panel_key != panel_key:
			host._selection_panel_key = panel_key
			var box: StyleBoxFlat
			if host._selection_style_cache.has("panel:" + panel_key):
				box = host._selection_style_cache["panel:" + panel_key]
			else:
				box = host.UiTheme.make_accent_bar_box(host.UiTokens.SURFACE_WELL, owner_pal.primary, "left", 3, host.UiTokens.border_default(), host.UiTokens.RADIUS_MD, 10.0, 8.0)
				host._selection_style_cache["panel:" + panel_key] = box
			host.selection_panel.add_theme_stylebox_override(&"panel", box)
	host.selection_card.text = "%s\n%s · W %d/%d" % [squad.name, host.ArmyList.model_label(host.state, host.selected), unit.wounds, unit.max_wounds]
	host.selection_health.visible = true
	host.selection_health.max_value = maxi(1, int(unit.max_wounds))
	host.selection_health.value = unit.wounds
	var hp_ratio := float(unit.wounds) / float(maxi(1, int(unit.max_wounds)))
	var hp_tier := "ok" if hp_ratio > 0.6 else ("warn" if hp_ratio > 0.3 else "danger")
	if host._selection_health_key != hp_tier:
		host._selection_health_key = hp_tier
		var hp_fill: StyleBoxFlat
		if host._selection_style_cache.has("hp:" + hp_tier):
			hp_fill = host._selection_style_cache["hp:" + hp_tier]
		else:
			hp_fill = StyleBoxFlat.new()
			hp_fill.bg_color = host.UiTokens.OK if hp_tier == "ok" else (host.UiTokens.WARN if hp_tier == "warn" else host.UiTokens.DANGER)
			hp_fill.set_corner_radius_all(3)
			host._selection_style_cache["hp:" + hp_tier] = hp_fill
		host.selection_health.add_theme_stylebox_override(&"fill", hp_fill)
	var profile: Variant = host._selected_datasheet_model(unit, squad, false)
	var quick_stats: Array = profile.attributes if profile.attributes.size() <= 6 else [profile.attributes[0], profile.attributes[1], profile.attributes[2], profile.attributes[3], profile.attributes[4], profile.attributes[5]]
	var stats_key := var_to_str(quick_stats)
	if host.selection_stats_key != stats_key:
		host.UnitDatasheet.fill_stats(host.selection_stats, quick_stats, mini(6, maxi(1, quick_stats.size())))
		host.selection_stats_key = stats_key
	host.selection_stats.visible = true
	if not unit.get("on_battlefield", true): host.selection_card.text += "\nStrategic Reserves"
	elif unit.wounds <= 0: host.selection_card.text += "\nDestroyed"
	elif squad.battle_shocked: host.selection_card.text += "\nBattle-shocked"
	if host.state.phase == "movement" and unit.wounds > 0 and unit.get("on_battlefield", true):
		var unlimited_transdimensional_move: bool = host.state.pending_move.get("squad", -1) == unit.squad and host.state.pending_move.get("transdimensional_displacement", false)
		host.selection_card.text += "\nMove remaining: no maximum distance" if unlimited_transdimensional_move else "\nMove remaining %.1f\"" % host.Combat.movement_remaining(host.state, host.selected)
	elif not host.state.get("pending_contact", {}).is_empty() and host.state.pending_contact.get("origins", {}).has(host.selected) and unit.wounds > 0:
		host.selection_card.text += "\nContact remaining %.1f\"" % host.Combat.ContactActions.remaining(host.state, host.selected)
	elif not squad.get("action", {}).is_empty(): host.selection_card.text += "\nSecure Ground in progress"
	if host.Combat.UnitActions.TargetAuguryWeb.active(host.state, host.selected): host.selection_card.text += "\nTarget Augury Web · Lethal Hits until Player %d's next Command phase" % int(unit.get("owner", -1))
	var machine_war_doctrine: Variant = host.Combat.Doctrines.master_machine_war_doctrine(host.state, int(unit.get("squad", -1)))
	if not machine_war_doctrine.is_empty(): host.selection_card.text += "\nMaster of the Machine War · %s Doctrine until Player %d's next Command phase" % ["Devastator" if machine_war_doctrine == "devastator" else "Tactical", int(unit.get("owner", -1))]
	var adept_effect: Dictionary = host.state.get("marine_enhancements", {}).get("adept_active", {})
	if int(adept_effect.get("target", -1)) == int(unit.get("squad", -2)):
		var attacker_squad := int(adept_effect.get("attacker_squad", -1))
		var attacker_name: Variant = str(host.state.squads.get(attacker_squad, {}).get("name", "the attacking enemy"))
		host.selection_card.text += "\nAdept of the Omnissiah · Feel No Pain 5+ against %s until it finishes attacking" % attacker_name
	var prevention_rules: Variant = host.Combat.UnitPrevention.rules(host.state, host.selected)
	host.selection_card.tooltip_text = "Feel No Pain: " + host.Combat.Attacks.Prevention.describe(prevention_rules) if prevention_rules is Array and not prevention_rules.is_empty() else "Selected model. Open its datasheet for weapons and ability references."

static func refresh_command_panel_title(host) -> void:
	if host.command_panel_title == null: return
	if not host.combat_enabled:
		host.command_panel_title.text = "ACTIONS"
	elif int(host.state.get("test_winner", 0)) != 0:
		host.command_panel_title.text = "MATCH RESULT"
	elif host.Combat.UnitActions.setup_actor(host.state) > 0:
		host.command_panel_title.text = "ARMY PREPARATION"
	else:
		var phase: Variant = str(host.state.get("phase", ""))
		host.command_panel_title.text = {"army_selection": "ARMY SELECTION", "start_turn": "START OF TURN", "end_turn": "END OF TURN"}.get(phase, phase.replace("_", " ").to_upper())
		if host.command_panel_title.text.is_empty(): host.command_panel_title.text = "ACTIONS"

static func refresh_for_selection(host) -> void:
	host._selection_refresh = true
	host._refresh()
	host._selection_refresh = false

static func refresh_setup_option_controls(host) -> void:
	var local_setup: Variant = host.mode == "local"
	if host.marine_detachment_choice != null: host.marine_detachment_choice.disabled = not local_setup
	if host.marine_detachment_choice_p2 != null: host.marine_detachment_choice_p2.disabled = not local_setup
	if host.marine_chapter_choice_p1 != null: host.marine_chapter_choice_p1.disabled = not local_setup
	if host.marine_chapter_choice_p2 != null: host.marine_chapter_choice_p2.disabled = not local_setup

static func refresh_choice_ownership(host) -> void:
	host._refresh_waiting_inspection()
	if not host.combat_enabled or host.mode == "local" or host._match_actor() == host._local_player(): return
	var own_unit_choices: Variant = not host._available_unit_choices(host._local_player()).is_empty()
	for key: String in host.action_groups:
		if key != "unit" or not own_unit_choices: host.action_groups[key].container.visible = false
	host.action_unit_picker.visible = false
	if host.reaction_die != null: host.reaction_die.visible = false
	host.reaction_reference.visible = false
	host.defense_reference.visible = false
	if host.state.units.has(host.selected) and host.state.units[host.selected].owner == host._local_player():
		host._refresh_selection_card()

static func refresh_waiting_inspection(host) -> void:
	host.waiting_unit_picker.clear()
	host.waiting_unit_picker.visible = host.combat_enabled and host.mode != "local" and host._match_actor() != host._local_player() and int(host.state.get("test_winner", 0)) == 0 and host.state.phase != "army_selection"
	host._refresh_waiting_activity(host.waiting_unit_picker.visible)
	if not host.waiting_unit_picker.visible: return
	host.waiting_unit_picker.add_item("Inspect your units…", -1)
	var seen: Array[int] = []
	for id: int in host.state.units:
		var unit: Dictionary = host.state.units[id]
		if unit.owner != host._local_player() or unit.wounds <= 0 or not unit.get("on_battlefield", true) or int(unit.squad) in seen: continue
		seen.append(int(unit.squad))
		host.waiting_unit_picker.add_item("Inspect · " + str(host.state.squads[unit.squad].name), id)
		host.waiting_unit_picker.set_item_tooltip(host.waiting_unit_picker.item_count - 1, "%s · Player %d · inspection only" % [host.state.squads[unit.squad].name, unit.owner])
		if host.state.units.has(host.selected) and host.state.units[host.selected].squad == unit.squad: host.waiting_unit_picker.select(host.waiting_unit_picker.item_count - 1)
	host.waiting_unit_picker.disabled = host.waiting_unit_picker.item_count <= 1

static func refresh_match_result(host) -> void:
	var replay_active: bool = host.replay_controller != null and host.replay_controller.active
	host.match_result_panel.visible = not replay_active and host.combat_enabled and int(host.state.get("test_winner", 0)) in [-1, 1, 2]
	host.match_result_panel.set_workshop_available(not host.combat_enabled)
	host.match_result_panel.set_replay_export_available(host.mode != "client" and not replay_active)
	if not host.match_result_panel.visible: return
	var record: Variant = host.MatchResult.build(host.state, host.journal.checkpoint())
	if host.displayed_result_id != record.id:
		host.match_result_panel.show_notice("")
		host.match_result_panel.show_saved("")
		host.displayed_result_id = record.id
	var reason: Variant = "" if host.mode == "local" else "LAN rematch is not available yet. Return to the menu to arrange the next match."
	host.match_result_panel.show_result(record, host.mode == "local", reason)
	for group: Dictionary in host.action_groups.values(): group.container.visible = false
	for control: Control in [host.first_session_panel, host.selection_card.get_parent(), host.action_unit_picker, host.contact_flow, host.result_summary, host.dice_toggle, host.dice_visual, host.status]: control.visible = false
	var column: Node = host.match_result_panel.get_parent()
	column.move_child(host.match_result_panel, 0)
	host.combat_hud.set_complete(int(host.state.round))

static func refresh_result_summary(host) -> void:
	if host.combat_tray.is_inside_tree():
		host.combat_tray.sync(host.state, host.Combat.Stratagems.pending(host.state) if host.combat_enabled else {}, host.dice_animation_toggle.button_pressed, host.combat_enabled and not host.main_menu.visible and host.tactical_overlay_content == null)
		host._layout_combat_tray()
	host.attack_feedback.sync(host.state, host.combat_enabled and host._board_motion_enabled(), not host.main_menu.visible and host.tactical_overlay_content == null)
	if host.combat_vfx != null:
		host.combat_vfx.reduced_motion = host.reduced_motion_enabled
		host.combat_vfx.sync_status_badges(host.state, host.combat_enabled and not host.main_menu.visible and host.tactical_overlay_content == null)
	if host.tabletop_aids != null:
		host.tabletop_aids.sync_rings(host.state, host.selected)
		host.tabletop_aids.sync_mission_zones(host.state)
	host.result_summary.visible = host.combat_enabled and host.state.has("last_attack")
	host.health_overlay_toggle.visible = host.combat_enabled
	host.dice_toggle.visible = host.result_summary.visible
	if not host.result_summary.visible:
		host.result_summary.text = ""
		host.dice_visual.visible = false
		host.dice_toggle.button_pressed = false
		return
	var last: Dictionary = host.state.last_attack
	host._refresh_dice_visual(last)
	host.result_summary.text = "Last completed attack"
	if not host.state.get("pending_attack", {}).is_empty() or not host.state.get("pending_hazard", {}).is_empty(): host.result_summary.text += " • another attack is pending"
	host.result_summary.text += "\n" + str(last.get("message", ""))
	var targets: Dictionary = {}
	var prevented := 0
	var discarded := 0
	for pool: Dictionary in last.get("pools", []):
		var target_id: int = pool.get("target_squad", -1)
		if not targets.has(target_id): targets[target_id] = {"attacks": 0, "damage": 0, "destroyed": 0}
		targets[target_id].attacks += int(pool.get("attacks", 0))
		targets[target_id].damage += int(pool.get("damage_applied", 0))
		targets[target_id].destroyed += int(pool.get("models_destroyed", 0))
		prevented += int(pool.get("prevented_wounds", 0))
		discarded += int(pool.get("excess_damage_discarded", 0))
	for target_id: int in targets:
		var target_name: String = host.state.squads[target_id].name if host.state.squads.has(target_id) else "Target"
		var totals: Dictionary = targets[target_id]
		host.result_summary.text += "\n%s: %d attacks • %d damage applied • %d models destroyed" % [target_name, totals.attacks, totals.damage, totals.destroyed]
	if prevented > 0: host.result_summary.text += "\nFeel No Pain: %d wounds prevented" % prevented
	if discarded > 0: host.result_summary.text += "\nExcess damage discarded: %d" % discarded
	var hazard: Dictionary = last.get("hazardous", {})
	var hazard_lost := 0
	var hazard_prevented := 0
	if int(hazard.get("total", 0)) > 0:
		for prevention: Dictionary in hazard.get("prevention", []):
			hazard_lost += int(prevention.get("lost", 0))
			hazard_prevented += int(prevention.get("prevented", 0))
		host.result_summary.text += "\nHazardous (attacking unit): %d wounds lost • %d prevented" % [hazard_lost, hazard_prevented]
		if int(hazard.get("discarded", 0)) > 0: host.result_summary.text += " • %d unallocated wounds discarded" % hazard.discarded
	var full_result: Variant = host.result_summary.text
	host.result_summary.tooltip_text = full_result
	var compact_lines: Array[String] = ["Last completed attack"]
	for target_id: int in targets:
		var target_name: String = host.state.squads[target_id].name if host.state.squads.has(target_id) else "Target"
		var totals: Dictionary = targets[target_id]
		compact_lines.append("%s · %d attacks · %d damage · %d destroyed" % [target_name, totals.attacks, totals.damage, totals.destroyed])
	if prevented > 0: compact_lines.append("Feel No Pain prevented %d wounds" % prevented)
	if discarded > 0: compact_lines.append("Excess damage discarded: %d" % discarded)
	if int(hazard.get("total", 0)) > 0:
		var hazard_line := "Hazardous · %d wounds lost · %d prevented" % [hazard_lost, hazard_prevented]
		if int(hazard.get("discarded", 0)) > 0: hazard_line += " · %d unallocated wounds discarded" % int(hazard.discarded)
		compact_lines.append(hazard_line)
	if not host.state.get("pending_attack", {}).is_empty() or not host.state.get("pending_hazard", {}).is_empty(): compact_lines.append("Another attack is still pending")
	host.result_summary.text = "\n".join(compact_lines)

static func refresh_attack_plan(host) -> void:
	host.ActionFlowPresenter.refresh_attack_plan(host)

static func refresh_damage_preview(host) -> void:
	if host.combat_preview_strip != null:
		host.combat_preview_strip.hide_preview()
	host.damage_preview.text = "Conditional raw damage if every generated attack becomes one unsaved wound:"
	if host.attack_draft.entries.is_empty():
		host.damage_preview.text += "\nAssign attacks to see each weapon's damage range."
		return
	var preview_state: Variant = host.state
	if not host.attack_draft.melee and host.Combat.DetachmentStratagems.point_blank_brutality_available(host.state, host._local_player(), host.attack_draft.squad):
		preview_state = host.state.duplicate(true)
		preview_state._point_blank_legality_preview = true
	var prepared: Variant = host.Combat.AttackPlan.prepare(preview_state, host.attack_draft.squad, host.attack_draft.melee, host.attack_draft.entries, host.lethal_choice.button_pressed, host.attack_draft.get("hail_target", -1), host.attack_draft.get("indirect_shooting", false))
	if not prepared.get("error", "").is_empty():
		host.damage_preview.text += "\nComplete a valid assignment to calculate the profile values."
		return
	if host.combat_preview_strip != null and host.Combat.AttackPlan.has_method("preview_from_batch"):
		var previews: Array = []
		for preview_batch: Dictionary in prepared.get("batches", []):
			previews.append(host.Combat.AttackPlan.preview_from_batch(preview_state, preview_batch, host.attack_draft.melee))
		host.combat_preview_strip.show_previews(previews)
		var telemetry: Variant = host.get("playtest_telemetry")
		if telemetry != null and bool(host.get("playtest_telemetry_enabled")) and not previews.is_empty() and previews[0] is Dictionary:
			var first_weapon: Variant = (previews[0] as Dictionary).get("weapon", {})
			var weapon_name := str(first_weapon.get("name", "")) if first_weapon is Dictionary else ""
			telemetry.preview_inspected(weapon_name, host.combat_preview_strip.chip_count())
	var total_minimum := 0
	var total_maximum := 0
	for batch: Dictionary in prepared.get("batches", []):
		var damage: Variant = host.Combat.Attacks.RandomStat.spec(batch.weapon.damage)
		if not damage.get("error", "").is_empty(): continue
		var attack_minimum := 0
		var attack_maximum := 0
		var sources: Array = batch.get("context", {}).get("attack_sources", [])
		if sources.is_empty():
			var low_pool: Variant = host.Combat.Attacks.generate_attacks(batch.weapon, batch.get("context", {}).duplicate(true), func(): return 1)
			var high_pool: Variant = host.Combat.Attacks.generate_attacks(batch.weapon, batch.get("context", {}).duplicate(true), func(): return 6)
			if not low_pool.get("error", "").is_empty() or not high_pool.get("error", "").is_empty(): continue
			attack_minimum = int(low_pool.count)
			attack_maximum = int(high_pool.count)
		else:
			for source: Dictionary in sources:
				var generated: Variant = host.Combat.Attacks.RandomStat.spec(source.expression)
				if not generated.get("error", "").is_empty(): continue
				var fixed_bonus := int(source.get("bonus", 0))
				attack_minimum += int(generated.minimum) + fixed_bonus
				attack_maximum += int(generated.maximum) + fixed_bonus
		var low := attack_minimum * int(damage.minimum)
		var high := attack_maximum * int(damage.maximum)
		total_minimum += low
		total_maximum += high
		var target_name: String = host.state.squads[batch.target].name if host.state.squads.has(batch.target) else "Target"
		var attack_range := str(attack_minimum) if attack_minimum == attack_maximum else "%d–%d" % [attack_minimum, attack_maximum]
		host.damage_preview.text += "\n%s → %s: %s generated attacks × %s = %d–%d raw damage" % [", ".join(batch.get("labels", [batch.weapon.get("name", "Weapon")])), target_name, attack_range, str(batch.weapon.damage), low, high]
	if total_maximum > 0:
		host.damage_preview.text += "\nAll pools: %d–%d in this conditional scenario." % [total_minimum, total_maximum]
	host.damage_preview.text += "\nAttack/wound rolls, critical or extra hits, saves and damage prevention can change applied damage. This is not a prediction."

static func refresh_command_reaction(host) -> void:
	host.ActionFlowPresenter.refresh_command_reaction(host)

static func refresh_oath(host) -> void:
	var pending: bool = host.combat_enabled and host.Combat.OathOfMoment.needs_choice(host.state)
	for control in [host.oath_help, host.oath_target, host.oath_confirm]: control.visible = pending
	if not pending: return
	var previous: Variant = host.oath_target.get_selected_id()
	host.oath_target.clear()
	for target: int in host.Combat.OathOfMoment.targets(host.state, host.state.active): host.oath_target.add_item(host.state.squads[target].name, target)
	host.oath_target.select(maxi(0, host.oath_target.get_item_index(previous)))
	var waiting: bool = host._local_player() != host.state.active or (host.mode == "host" and host.guest_id == 0)
	host.oath_target.disabled = waiting
	host.oath_confirm.disabled = waiting or host.oath_target.item_count == 0
	host.oath_help.text = "Player %d: choose one enemy, then Confirm." % host.state.active
	host.oath_help.tooltip_text = "Until your next Command phase, Marine attacks against that enemy re-roll failed hits and may gain the Codex +1 wound bonus. No CP."

static func refresh_vowed_target(host) -> void:
	var pending: bool = host.combat_enabled and host.Combat.VowedTarget.needs_choice(host.state)
	if pending:
		var active_decision: Variant = host._pending_ui_decision(["awakened-attachment", "mission-preparation", "unit-actions", "combat-doctrines", "oath-of-moment", "vowed-target", "reanimation", "stratagems", "damage-allocation"])
		pending = str(active_decision.get("source", "")) == "vowed-target"
	for control in [host.vowed_help, host.vowed_objective, host.vowed_confirm]: control.visible = pending
	if not pending: return
	host.end_button.disabled = true
	var previous: Variant = host.vowed_objective.get_selected_id()
	host.vowed_objective.clear()
	for index in host.Combat.VowedTarget.objective_indices(host.state):
		var objective: Dictionary = host.state.mission.objectives[index]
		host.vowed_objective.add_item(str(objective.get("name", "Objective %d" % (index + 1))), index)
	host.vowed_objective.add_item("Do not use Vowed Target this Command phase", -2)
	host.vowed_objective.select(maxi(0, host.vowed_objective.get_item_index(previous)))
	var waiting: bool = host._local_player() != host.state.active or (host.mode == "host" and host.guest_id == 0)
	host.vowed_objective.disabled = waiting
	host.vowed_confirm.disabled = waiting or host.vowed_objective.item_count == 0
	host.vowed_help.text = "Player %d: choose an objective or skip now. Deathwing Infantry attacks against enemies in its range gain +1 to Wound until your next Command phase." % host.state.active
	host.vowed_help.tooltip_text = "The local prompt appears at Command entry. The selected objective can be controlled by either player. Objective range follows the current mission geometry."

static func refresh_reanimation(host) -> void:
	var window: Dictionary = host.Combat.Reanimation.pending(host.state) if host.combat_enabled else {}
	var controls: Variant = [host.reanimation_help, host.reanimation_squad, host.reanimation_roll, host.reanimation_model, host.reanimation_x, host.reanimation_z, host.reanimation_place, host.reanimation_suggest, host.reanimation_failure, host.reanimation_reset, host.reanimation_confirm]
	for control in controls: control.visible = not window.is_empty()
	if window.is_empty(): return
	host.end_button.disabled = true
	var waiting: bool = host._local_player() != window.player or (host.mode == "host" and host.guest_id == 0)
	var current: Dictionary = window.current
	if current.get("reroll_pending", false):
		for control in [host.reanimation_squad, host.reanimation_roll, host.reanimation_model, host.reanimation_x, host.reanimation_z, host.reanimation_place, host.reanimation_suggest, host.reanimation_failure, host.reanimation_reset, host.reanimation_confirm]: control.visible = false
		host.reanimation_help.text = "Their Number is Legion: choose keep or re-roll in the unit ability controls."
		return
	var choosing := current.is_empty()
	var previous: Variant = host.reanimation_squad.get_selected_id()
	host.reanimation_squad.clear()
	for squad: int in window.remaining: host.reanimation_squad.add_item(host.state.squads[squad].name, squad)
	host.reanimation_squad.select(maxi(0, host.reanimation_squad.get_item_index(previous)))
	host.reanimation_squad.visible = choosing
	host.reanimation_roll.visible = choosing
	host.reanimation_squad.disabled = waiting
	host.reanimation_roll.disabled = waiting
	for control in [host.reanimation_model, host.reanimation_x, host.reanimation_z, host.reanimation_place, host.reanimation_suggest, host.reanimation_failure, host.reanimation_reset, host.reanimation_confirm]:
		control.visible = not choosing
		if control is BaseButton or control is OptionButton: control.disabled = waiting
		if control is SpinBox: control.editable = not waiting
	if choosing:
		host.reanimation_help.text = "Player %d: choose the next unit and roll D3. Intact units still activate. Living models heal before troops return; destroyed units and Characters do not return. %d units remaining." % [window.player, window.remaining.size()]
		return
	previous = host.reanimation_model.get_selected_id()
	host.reanimation_model.clear()
	for model: int in host.Combat.Reanimation.returnable(host.state):
		var suffix := " [preview]" if current.placements.has(model) else " [declared unplaceable]" if model in current.unplaced else ""
		host.reanimation_model.add_item("Model %d%s" % [model, suffix], model)
	host.reanimation_model.select(maxi(0, host.reanimation_model.get_item_index(previous)))
	host._reanimation_model_selected(0)
	host.reanimation_confirm.disabled = waiting or not host.Combat.Reanimation.confirm_error(host.state).is_empty()
	host.reanimation_help.text = "%s • D6 %d → %s %d\nReturn attempts %d/%d. Purple = preview. Living-model healing is reserved first.\nChoose a destroyed model, set X/Z or right-click, then confirm. Return within 2 inches of a Command-entry survivor. Equipment is preserved." % [host.state.squads[current.squad].name, current.raw_roll, current.get("healing_die", "D3"), current.budget, current.placements.size() + current.unplaced.size(), current.slots]

static func refresh_doctrine(host) -> void:
	var pending: bool = host.combat_enabled and host.Combat.Doctrines.needs_choice(host.state)
	for control in [host.doctrine_help, host.doctrine_choice, host.doctrine_confirm]: control.visible = pending
	if not pending:
		host.doctrine_skip.visible = false
		return
	host.end_button.disabled = true
	var waiting: bool = host._local_player() != host.state.active or (host.mode == "host" and host.guest_id == 0)
	host.DoctrinePanel.present(host.state, host.Combat.Doctrines, host.doctrine_choice, host.doctrine_confirm, host.doctrine_skip, host.doctrine_help, waiting)

static func refresh_awakened(host) -> void:
	var pending: bool = host.combat_enabled and host.Combat.Mission.actor(host.state) < 0 and host.Combat.Awakened.needs_setup(host.state)
	for control in [host.awakened_help, host.awakened_target, host.awakened_confirm]: control.visible = pending
	if not pending: return
	host.end_button.disabled = true
	var previous: Variant = host.awakened_target.get_selected_id()
	host.awakened_target.clear()
	host.awakened_target.add_item("Leave Overlord standalone (no Command Protocols bonus)", 0)
	for squad: int in host.Combat.Awakened.candidates(host.state): host.awakened_target.add_item("Lead " + host.state.squads[squad].name, squad)
	host.awakened_target.select(maxi(0, host.awakened_target.get_item_index(previous)))
	var owner: Variant = host.Combat.Awakened.setup_actor(host.state)
	var waiting: bool = host._local_player() != owner or (host.mode == "host" and host.guest_id == 0)
	host.awakened_target.disabled = waiting
	host.awakened_confirm.disabled = waiting
	host.awakened_help.text = "Player %d: attach %s or leave it standalone, then Confirm." % [owner, host.state.squads[host.state.awakened_dynasty.pending[0]].name]
	host.awakened_help.tooltip_text = "A led unit receives +1 to hit while its Necron Character and bodyguards survive."
	if host.Combat.Reanimation.enabled(host.state): host.awakened_help.tooltip_text += " Reanimation heals survivors first, then returns destroyed troops. Destroyed Characters do not return."

static func refresh_unit_actions(host) -> void:
	host.UnitActionPresenter.refresh(host)
	if host.get("faction_actions_panel") != null:
		var selected_squad := -1
		var selected_model := int(host.get("selected"))
		var units: Dictionary = host.state.get("units", {}) if host.get("state") is Dictionary else {}
		if units.has(selected_model):
			selected_squad = int(units[selected_model].get("squad", -1))
		host.faction_actions_panel.refresh_actions(host.state, host._local_player(), selected_squad)


static func has_no_enabled_unit_choices(host) -> bool:
	for index in range(1, host.action_unit_picker.item_count):
		if not host.action_unit_picker.is_item_disabled(index):
			return false
	return true


static func choose_action_unit(host, index: int) -> void:
	if host.action_unit_picker.disabled or not host.action_unit_picker.visible or index <= 0: return
	if index >= host.action_unit_picker.item_count or host.action_unit_picker.is_item_disabled(index): return
	var model: int = host.action_unit_picker.get_item_id(index)
	if not host.MainScreenFlow.unit_choice_error(host, model).is_empty():
		host._refresh()
		return
	host.selected = model
	host._set_command_panel_open(true)
	host._refresh_for_selection()
