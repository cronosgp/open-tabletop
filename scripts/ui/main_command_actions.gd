extends RefCounted
const Combat = preload("res://scripts/edition_11/combat_scenario.gd")
## `_toggle_army_models` extracted from main.gd; the host owns controls and state.

static func toggle_army_models(host) -> void:
	if host.army_roster == null:
		return
	host.army_roster.toggle_models()

static func apply_control_bindings(host, bindings: Dictionary) -> void:
	host.ControlBindings.apply(bindings, host.REBINDABLE_ACTIONS, host.DEFAULT_CONTROL_BINDINGS)
	host.control_draft = bindings.duplicate(true)
	host._update_control_binding_buttons()
	host._refresh_control_hints()

static func handle_pending_control_binding(host, event: InputEvent) -> bool:
	if host.pending_binding_action.is_empty():
		return false
	if event.is_action_pressed("ui_cancel"):
		host._cancel_binding_capture(true)
		return true
	if not event is InputEventKey:
		return false
	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return true
	if key_event.shift_pressed or key_event.ctrl_pressed or key_event.alt_pressed or key_event.meta_pressed:
		host.settings_notice.text = "Choose one unmodified key. Escape cancels capture."
		return true
	var keycode := int(key_event.physical_keycode)
	if keycode == 0: keycode = int(key_event.keycode)
	if not host._is_supported_control_key(keycode):
		host.settings_notice.text = "That key is reserved for menu navigation. Choose another key."
		return true
	var conflict: Variant = host._external_control_binding_conflict(keycode)
	if not conflict.is_empty():
		host.settings_notice.text = "%s is already used by %s. Choose another key." % [host._control_key_label(keycode), conflict]
		return true
	var changed_action: Variant = host.pending_binding_action
	var old_keycode: Variant = int(host.control_draft.get(changed_action, host.DEFAULT_CONTROL_BINDINGS[changed_action]))
	var other_action: Variant = host._draft_action_for_key(keycode, changed_action)
	if not other_action.is_empty():
		host.control_draft[changed_action] = keycode
		host.control_draft[other_action] = old_keycode
		host.pending_binding_action = ""
		host._update_control_binding_buttons()
		host.settings_notice.text = "%s and %s swapped (%s ↔ %s). Apply to save the new controls." % [str(host.CONTROL_BINDING_LABELS[changed_action]), str(host.CONTROL_BINDING_LABELS[other_action]), host._control_key_label(keycode), host._control_key_label(old_keycode)]
		return true
	host.control_draft[changed_action] = keycode
	host.pending_binding_action = ""
	host._update_control_binding_buttons()
	host.settings_notice.text = "%s is staged. Apply to save the new controls; Revert restores the last applied bindings." % host._control_key_label(keycode)
	return true

static func set_command_panel_open(host, open: bool) -> void:
	host.command_panel_open = open
	if host.command_panel != null: host.command_panel.visible = host.combat_enabled and host.command_panel_open and (host.main_menu == null or not host.main_menu.visible) and host.tactical_overlay_content == null
	if host.combat_hud != null: host.combat_hud.set_command_panel_open(host.command_panel_open)
	host._layout_ui()

static func apply_official_primary_matchup_defaults(host) -> void:
	var force_dispositions: Variant = host._selected_official_force_dispositions()
	if force_dispositions.size() != 2: return
	var defaults_supported := true
	for player in [1, 2]:
		var own_disposition := str(force_dispositions.get(player, force_dispositions.get(str(player), "")))
		var opponent_disposition := str(force_dispositions.get(3 - player, force_dispositions.get(str(3 - player), "")))
		var default_primary: Variant = host.Combat.Mission.default_primary_mission(own_disposition, opponent_disposition)
		if default_primary.is_empty():
			defaults_supported = false
		elif bool(host.official_primary_matchup_defaults.get(player, false)):
			host._select_official_primary_mission(default_primary, player)
	if not defaults_supported:
		for player in [1, 2]:
			host.official_primary_matchup_defaults[player] = false
			var checkbox: CheckBox = host.official_primary_matchup_default_p1 if player == 1 else host.official_primary_matchup_default_p2
			if checkbox != null: checkbox.set_pressed_no_signal(false)

static func set_training_swap(host, swapped: bool) -> void:
	host.training_swap_sides = swapped
	if host.training_swap_choice != null: host.training_swap_choice.set_pressed_no_signal(swapped)
	if host.main_menu != null: host.main_menu.training_swap_choice.set_pressed_no_signal(swapped)

static func apply_tactical_visual_palettes(host) -> void:
	if host.model_imports == null: return
	var entries: Array = host.model_imports.catalog.get("entries", [])
	var palettes: Variant = host.TrainingRoster.Tactical.visual_palettes(entries)
	if palettes.is_empty(): return
	for owner: int in [1, 2]:
		var picker: OptionButton = host.saved_army_pickers[owner]
		if picker.selected < 0: continue
		var list: Variant = host._picked_army(owner)
		var appearance: Dictionary = palettes.get(str(list.get("id", "")), {})
		var palette: Dictionary = appearance.get("palette", {})
		if palette.is_empty(): continue
		list["visual_palette"] = palette
		picker.set_item_metadata(picker.selected, list)

static func toggle_saved_army_details(host) -> void:
	host.saved_army_details_open = not host.saved_army_details_open
	if host.saved_army_details != null: host.saved_army_details.visible = host.saved_army_details_open
	if host.saved_army_details_button != null:
		host.saved_army_details_button.text = "Hide readiness details" if host.saved_army_details_open else "Review readiness details"

static func set_tactical_launch_button(host, label: String, disabled: bool, tooltip: String = "") -> void:
	for button: Button in [host.tactical_start_button, host.main_menu.guided_button if host.main_menu != null else null, host.main_menu.compact_guided_button if host.main_menu != null else null]:
		if button == null: continue
		button.text = label
		button.disabled = disabled
		if not tooltip.is_empty(): button.tooltip_text = tooltip
	if host.main_menu != null: host.main_menu.set_preparation_continue_action(label == "Start with available models")

static func set_visual_preflight_button(host, label: String, disabled: bool, tooltip: String = "") -> void:
	if host.local_visual_preflight_tactical:
		host._set_tactical_launch_button(label, disabled, tooltip)
	elif host.local_visual_preflight_quick_match and host.saved_army_quick_button != null:
		host.saved_army_quick_button.text = label
		host.saved_army_quick_button.disabled = disabled
		if not tooltip.is_empty(): host.saved_army_quick_button.tooltip_text = tooltip
	elif host.saved_army_start_button != null:
		host.saved_army_start_button.text = label
		host.saved_army_start_button.disabled = disabled
		if not tooltip.is_empty(): host.saved_army_start_button.tooltip_text = tooltip

static func apply_deployment_suggested(host, player: int, revision: int) -> void:
	if not host.combat_enabled or (host.mode == "host" and host.guest_id == 0): return
	var result: Variant = host.MatchCommandService.execute(host.state, player, {"kind": host.MatchCommandService.DEPLOYMENT_DEPLOY_SUGGESTED, "revision": revision})
	if not str(result.get("error", "")).is_empty(): host._feedback(player, result.error); return
	if host.state.phase == "deployment": host.selected = host.Combat.living(host.state, host.Deployment.current(host.state))[0]
	host._broadcast()
	host._feedback(player, result.message)

static func apply_deployment(host, player: int, revision: int, confirm: bool) -> void:
	if not host.combat_enabled or (host.mode == "host" and host.guest_id == 0): return
	var kind: Variant = host.MatchCommandService.DEPLOYMENT_CONFIRM if confirm else host.MatchCommandService.DEPLOYMENT_PRESET
	var result: Variant = host.MatchCommandService.execute(host.state, player, {"kind": kind, "revision": revision})
	if not str(result.get("error", "")).is_empty(): host._feedback(player, result.error); return
	if host.state.phase == "deployment": host.selected = host.Combat.living(host.state, host.Deployment.current(host.state))[0]
	host._broadcast()
	host._feedback(player, result.message)

static func toggle_combat(host, layout: String = Combat.Terrain.DEFAULT_LAYOUT) -> void:
	if host.mode != "local": return
	if not host.saved_army_mode: host.local_visual_armies.clear()
	var next_terrain: String = str(host.terrain_layout) if host.combat_enabled else layout
	var next_manual: Variant = host.manual_allocation if host.combat_enabled else host.defender_choice.button_pressed
	var next_varied: Variant = host.varied_equipment if host.combat_enabled else host.equipment_choice.button_pressed
	var candidate: Dictionary = host.Rules.initial_state() if host.combat_enabled else host.TestBattlefield.apply(host.Combat.initial_state(next_terrain, "elimination", 1, next_manual, next_varied))
	if candidate.has("error"):
		host.status.text = candidate.error + " Run tools/import_starter_factions.py as documented."
		return
	var save_target_notice: Variant = host._prepare_new_match_save_target() if not host.combat_enabled else ""
	host.core_stratagems = false
	host.movement_rerolls = false
	host.attack_rerolls = false
	host.save_rerolls = false
	host.damage_rerolls = false
	host.hazard_rerolls = false
	host.escape_rerolls = false
	host.count_rerolls = false
	host.objective_secured = false
	host.implacable_eradication = false
	host.hail_of_bolts = false
	host.oath_of_moment = false
	host.reanimation_protocols = false
	host.combat_doctrines = false
	host.checked_rosters = false
	host.official_mission = false
	host.unit_abilities = false
	host.awakened_dynasty = false
	host.saved_army_mode = false
	host.prepared_match = false
	host.allocation_practice = false
	host.mission_id = "elimination"
	host.squads_per_side = 1
	host.terrain_layout = next_terrain
	host.manual_allocation = next_manual
	host.varied_equipment = next_varied
	host.host_session = {}
	host.combat_enabled = not host.combat_enabled
	host.state = candidate
	host.state.auto_advance_empty_phases = host.auto_advance_empty_phases_choice == null or host.auto_advance_empty_phases_choice.button_pressed
	host._reset_history()
	if host.reaction_autopass != null: host.reaction_autopass.reset()
	host._set_single_selection(-1)
	host._spawn_pieces()
	host.status.text = "Local combat exercise ready. Advance through Start turn and Command to move." if host.combat_enabled else "Local movement preview restored."
	if not save_target_notice.is_empty(): host.status.text += " " + save_target_notice
	host._refresh()

static func apply_camera_plan(host, plan: Dictionary) -> void:
	if plan.is_empty(): return
	host._stop_camera_motion()
	if host.pivot.position.is_equal_approx(plan.position) and is_equal_approx(host.zoom, plan.zoom): return
	if not host._board_motion_enabled():
		host.pivot.position = plan.position
		host._set_focus_zoom(plan.zoom)
		return
	host.focus_tween = host.create_tween().set_parallel(true)
	host.focus_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	host.focus_tween.tween_property(host.pivot, "position", plan.position, 0.28)
	host.focus_tween.tween_method(host._set_focus_zoom, host.zoom, float(plan.zoom), 0.28)

static func handle_datasheet_scroll_key(host, event: InputEvent) -> bool:
	if not event is InputEventKey:
		return false
	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo or key_event.ctrl_pressed or key_event.alt_pressed or key_event.meta_pressed or key_event.shift_pressed:
		return false
	var focus_owner: Control = host.get_viewport().gui_get_focus_owner()
	if focus_owner != host.datasheet_details and (focus_owner == null or not host.datasheet_details.is_ancestor_of(focus_owner)):
		return false
	var page_size: Variant = maxi(24, int(host.datasheet_details.size.y * 0.75))
	var scroll_bar: Variant = host.datasheet_details.get_v_scroll_bar()
	var max_scroll := maxi(0, int(scroll_bar.max_value - scroll_bar.page))
	match key_event.keycode:
		KEY_PAGEUP:
			host.datasheet_details.scroll_vertical = maxi(0, host.datasheet_details.scroll_vertical - page_size)
		KEY_PAGEDOWN:
			host.datasheet_details.scroll_vertical = mini(max_scroll, host.datasheet_details.scroll_vertical + page_size)
		KEY_HOME:
			host.datasheet_details.scroll_vertical = 0
		KEY_END:
			host.datasheet_details.scroll_vertical = max_scroll
		_:
			return false
	return true

static func set_dice_details_visible(host, expanded: bool) -> void:
	host.dice_toggle.text = "Hide attack details" if expanded else "Show attack details"
	host.dice_visual.visible = expanded
	if expanded: host.call_deferred("_ensure_dice_details_visible")

static func apply_allocate_damage(host, player: int, model: int, revision: int, decision_id: String = "", option_id: String = "") -> void:
	if not host.combat_enabled or (host.mode == "host" and host.guest_id == 0): return
	var result: Variant = host.MatchCommandService.execute(host.state, player, {"kind": host.MatchCommandService.ALLOCATE_DAMAGE, "model": model, "revision": revision, "decision_id": decision_id, "option_id": option_id}, host._d6)
	host._present_match_command(player, result)

static func apply_attack_plan(host, player: int, attacker: int, entries: Array, revision: int, melee: bool, lethal: bool, hail_target: int = -1, indirect_shooting: bool = false) -> void:
	if not host.combat_enabled or (host.mode == "host" and host.guest_id == 0): return
	var result: Variant = host.MatchCommandService.execute(host.state, player, {"kind": host.MatchCommandService.ATTACK_PLAN, "attacker": attacker, "entries": entries, "revision": revision, "melee": melee, "use_lethal": lethal, "hail_target": hail_target, "indirect_shooting": indirect_shooting}, host._d6)
	host._present_match_command(player, result)

static func set_active_save_slot(host, slot: int) -> bool:
	var path: Variant = host.MatchSave.slot_path(slot)
	if path.is_empty(): return false
	host.active_save_slot = slot
	host.match_save_path = path
	host.match_journal_directory = host.MatchSave.journal_directory(slot)
	host.journal.storage_directory = host.match_journal_directory
	return true

static func set_no_active_save_slot(host) -> void:
	host.active_save_slot = 0
	host.match_save_path = ""
	host.match_journal_directory = "user://matches/journals/unslotted"
	host.journal.storage_directory = host.match_journal_directory

static func apply_move(host, player: int, id: int, target: Vector2, revision: int = -1, destination_elevation: float = -1.0, destination_facing: float = NAN) -> void:
	if host.mode == "host" and host.guest_id == 0:
		host.status.text = "Wait for player 2."
		return
	if host.combat_enabled:
		var result: Variant = host.MatchCommandService.execute(host.state, player, {"kind": host.MatchCommandService.PLACE_MODEL, "model": id, "destination": target, "destination_elevation": destination_elevation, "facing": destination_facing, "revision": revision})
		if str(result.get("error", "")).is_empty() and id == host.selected:
			host.preview_facing = NAN
		host._placement_result(player, id, target, str(result.get("error", "")), destination_elevation, str(result.get("error_code", "")), str(result.get("recovery", "")), result.get("details", []))
		host._present_match_command(player, result)
		return
	var validation: Dictionary = host.Rules.validate_move_result(host.state, player, id, target)
	if not bool(validation.get("valid", false)):
		var reason := str(validation.get("reason", "Movement validation failed."))
		host._placement_result(player, id, target, reason, -1.0, str(validation.get("code", "movement_blocked")), str(validation.get("recovery", "Choose another destination.")))
		host._feedback(player, reason)
		return
	host._placement_result(player, id, target, "")
	var distance: float = host.state.units[id].position.distance_to(target)
	host.state.units[id].position = target
	host.state.units[id].moved = true
	host._feedback(player, "Moved %.2f units." % distance)
	host._broadcast()

static func apply_move_batch(host, player: int, placements: Array, revision: int = -1) -> void:
	if host.mode == "host" and host.guest_id == 0:
		host.status.text = "Wait for player 2."
		return
	if host.combat_enabled:
		var result: Dictionary = host.MatchCommandService.execute(host.state, player, {"kind": host.MatchCommandService.PLACE_MODELS_BATCH, "placements": placements, "revision": revision, "allow_partial": true})
		var blocked: Array = result.get("blocked", [])
		var moved: Array = result.get("moved", [])
		if str(result.get("error", "")).is_empty():
			host.group_preview_rotation = 0.0
			host.preview_facing = NAN
			var telemetry: Variant = host.get("playtest_telemetry")
			if telemetry != null:
				telemetry.batch_move(str(host.state.get("phase", "")), placements.size(), moved.size(), blocked.size())
			if moved.size() >= 1 and host.get("audio_manager") != null:
				host.audio_manager.play_cue("ui_confirm")
			if not blocked.is_empty():
				var blocked_ids: Array[int] = []
				for b: Dictionary in blocked:
					blocked_ids.append(int(b.get("model", -1)))
				var first: Dictionary = blocked[0]
				var primary := int(first.get("model", -1))
				if player == host._local_player() and primary >= 0:
					host._set_batch_selection(blocked_ids, primary)
				host._placement_result(player, primary, first.get("destination", Vector2.ZERO), str(first.get("reason", "Model blocked.")), float(first.get("destination_elevation", -1.0)), str(first.get("code", "movement_blocked")), str(first.get("recovery", "Choose another destination for the remaining model.")), result.get("details", []))
			else:
				var clear_id: int = int(moved[0]) if not moved.is_empty() else int(host.selected)
				host._placement_result(player, clear_id, Vector2.ZERO, "")
			host._present_match_command(player, result)
		else:
			var fail_id := int(result.get("primary_model", -1))
			var fail_dest := Vector2.ZERO
			var fail_elev := -1.0
			if not blocked.is_empty():
				var first_fail: Dictionary = blocked[0]
				fail_id = int(first_fail.get("model", fail_id))
				fail_dest = first_fail.get("destination", Vector2.ZERO)
				fail_elev = float(first_fail.get("destination_elevation", -1.0))
			host._placement_result(player, fail_id, fail_dest, str(result.get("error", "")), fail_elev, str(result.get("error_code", "")), str(result.get("recovery", "")), result.get("details", []))
			host._present_match_command(player, result)
		return
	var working: Dictionary = host.state.duplicate(true)
	var delta_sum := Vector2.ZERO
	var valid_entries: Array[Dictionary] = []
	for raw: Variant in placements:
		if raw is Dictionary:
			var id := int(raw.get("model", -1))
			var dest: Vector2 = raw.get("destination", Vector2.ZERO)
			if working.units.has(id):
				valid_entries.append({"model": id, "destination": dest})
				delta_sum += dest - (working.units[id].position as Vector2)
	if valid_entries.is_empty():
		host._feedback(player, "Select at least one miniature to move.")
		return
	var avg_dir := delta_sum.normalized() if delta_sum.length() > 0.001 else Vector2.RIGHT
	valid_entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var pa := working.units[int(a.model)].position as Vector2
		var pb := working.units[int(b.model)].position as Vector2
		var da := pa.dot(avg_dir)
		var db := pb.dot(avg_dir)
		return int(a.model) < int(b.model) if is_equal_approx(da, db) else da > db
	)
	var moved_demo: Array[int] = []
	var blocked_demo: Array[Dictionary] = []
	for entry: Dictionary in valid_entries:
		var id := int(entry.model)
		var dest := entry.destination as Vector2
		var val: Dictionary = host.Rules.validate_move_result(working, player, id, dest)
		if bool(val.get("valid", false)):
			working.units[id].position = dest
			working.units[id].moved = true
			moved_demo.append(id)
		else:
			blocked_demo.append({"model": id, "destination": dest, "code": str(val.get("code", "movement_blocked")), "reason": str(val.get("reason", "Movement blocked.")), "recovery": str(val.get("recovery", "Choose another destination."))})
	if moved_demo.is_empty():
		var first_demo: Dictionary = blocked_demo[0]
		host._placement_result(player, int(first_demo.model), first_demo.destination, str(first_demo.reason), -1.0, str(first_demo.code), str(first_demo.recovery))
		host._feedback(player, str(first_demo.reason))
		return
	host.state.clear()
	host.state.merge(working, true)
	host.group_preview_rotation = 0.0
	if not blocked_demo.is_empty():
		var b_ids: Array[int] = []
		for b: Dictionary in blocked_demo: b_ids.append(int(b.model))
		host._set_batch_selection(b_ids, b_ids[0])
		host._placement_result(player, b_ids[0], blocked_demo[0].destination, str(blocked_demo[0].reason), -1.0, str(blocked_demo[0].code), str(blocked_demo[0].recovery))
		host._feedback(player, "%d/%d moved; %d blocked." % [moved_demo.size(), valid_entries.size(), blocked_demo.size()])
	else:
		host._placement_result(player, moved_demo[0], Vector2.ZERO, "")
		host._feedback(player, "Moved %d miniatures." % moved_demo.size())
	host._broadcast()

static func toggle_placement_details(host, expanded: bool) -> void:
	if host.placement_details_label == null or host.placement_details_toggle == null: return
	host.placement_details_label.visible = expanded and not host.placement_detail_entries.is_empty()
	if host.placement_details_label.visible:
		var lines: Array[String] = []
		for detail: String in host.placement_detail_entries: lines.append("• " + detail)
		host.placement_details_label.text = "\n".join(lines)
	host.placement_details_toggle.text = "Hide other affected models" if expanded else "Show other affected models"

static func apply_command_reaction(host, player: int, choice: Dictionary, revision: int) -> void:
	if not host.combat_enabled or (host.mode == "host" and host.guest_id == 0): return
	var selected: Dictionary = choice.get("choice", {})
	var squad := int(selected.get("target", -1))
	var stratagem := str(selected.get("value", ""))
	var morale: bool = host.Combat.Stratagems.pending(host.state).get("kind") == "before_battle_shock"
	var attack: bool = host.Combat.Stratagems.pending(host.state).get("kind") in ["after_hit_roll", "after_wound_roll", "after_save_roll", "after_damage_roll", "after_hazardous_roll", "after_attack_count_roll", "after_escape_roll"]
	var hazard: bool = host.Combat.Stratagems.pending(host.state).get("kind") == "after_hazardous_roll"
	var transport_hazard: bool = host.Combat.Stratagems.pending(host.state).get("kind") == "after_transport_hazard_roll"
	var escape: bool = host.Combat.Stratagems.pending(host.state).get("kind") == "after_escape_roll"
	var command_result: Variant = host.MatchCommandService.execute(host.state, player, {"kind": host.MatchCommandService.COMMAND_REACTION, "choice": choice, "revision": revision}, host._d6)
	if not str(command_result.get("error", "")).is_empty(): host._feedback(player, command_result.error); return
	host._broadcast()
	var message: String
	if morale:
		var result: Dictionary = host.state.last_morale[-1]
		message = "Insane Bravery: test passed without rolling." if not stratagem.is_empty() else "Battle-shock %s vs %d: %s." % [str(result.rolls), result.target, "passed" if result.passed else "failed"]
	else:
		message = "%s: %s → %s." % ["Unstoppable Valour" if stratagem == "unstoppable-valour" else ("Supercharged Engines" if stratagem == "supercharged-engines" else ("Stormseer's Wisdom" if stratagem == "stormseers-wisdom" else ("Honour of Vigilance" if stratagem == "honour-of-vigilance" else ("Wrath of the Chapter" if stratagem == "wrath-of-the-chapter" else ("Sudden Storm re-roll" if stratagem == "sudden-storm" else ("Command Re-roll" if not stratagem.is_empty() else "Result accepted")))))), str(host.state.last_command_roll.original_rolls), str(host.state.last_command_roll.rolls)]
		if host.state.last_command_roll.kind == "after_attack_count_roll": message += " Attack count confirmed: %d." % host.state.last_command_roll.total
		elif escape: message += " Allocate escape mortal wounds before moving." if host.state.pending_move.hazard_remaining > 0 else " Escape placement can begin."
		elif hazard: message += " Hazardous allocation is ready." if not host.state.pending_hazard.is_empty() else " Hazardous resolved; activation complete."
		elif transport_hazard:
			var transport_window: Dictionary = host.state.get("unit_abilities", {}).get("transport_window", {})
			if transport_window.is_empty(): message += " Transport Hazard resolved; no passenger models remain to place."
			elif int(transport_window.get("hazard_total", 0)) > 0:
				var hazard_wounds := int(transport_window.hazard_total)
				var wound_label := "mortal wound" if hazard_wounds == 1 else "mortal wounds"
				message += " Allocate %d transport Hazard %s before placing passengers." % [hazard_wounds, wound_label]
			else: message += " Transport Hazard resolved; place the surviving passengers."
		elif host.state.last_command_roll.kind == "after_damage_roll": message += " Damage %s: %d, before prevention." % [str(host.state.last_command_roll.expression), host.state.last_command_roll.value]
		elif attack: message += " Attack resumed at the next required decision."
		elif host.state.last_command_roll.kind == "after_charge_roll":
			message += " Charge failed; this unit cannot declare another charge this phase." if host.state.pending_charge.is_empty() else " Choose charge targets."
		else: message += " Position models within the final Advance distance."
	host._feedback(player, "%s P%d: %d CP remaining. Result recorded in match history." % [message, player, host.state.cp[player]])

static func apply_end(host, player: int, revision: int = -1, model: int = -1) -> void:
	if host.mode == "host" and host.guest_id == 0: return
	if host.combat_enabled and host.state.phase == "deployment":
		host._apply_deployment(player, revision, true)
		return
	if host.combat_enabled:
		var result: Variant = host.MatchCommandService.execute(host.state, player, {"kind": host.MatchCommandService.ADVANCE_PHASE, "revision": revision, "model": model}, host._d6)
		if not result.error.is_empty():
			host._feedback(player, result.error)
			return
		host._broadcast()
		host._feedback(player, result.message)
		return
	if player != host.state.active:
		host._feedback(player, "Wait for your turn.")
		return
	host.Rules.end_turn(host.state)
	host._broadcast()

static func apply_attack(host, player: int, attacker: int, target: int, revision: int, use_lethal: bool) -> void:
	if not host.combat_enabled: return
	if host.mode == "host" and host.guest_id == 0:
		host.status.text = "Wait for player 2."
		return
	var result: Variant = host.MatchCommandService.execute(host.state, player, {"kind": host.MatchCommandService.SHOOT, "attacker": attacker, "target": target, "revision": revision, "use_lethal": use_lethal}, host._d6)
	host._present_match_command(player, result)

static func apply_action(host, player: int, model: int, objective: int, revision: int) -> void:
	if not host.combat_enabled or (host.mode == "host" and host.guest_id == 0): return
	var result: Variant = host.MatchCommandService.execute(host.state, player, {"kind": host.MatchCommandService.START_ACTION, "model": model, "objective": objective, "revision": revision})
	host._present_match_command(player, result)

static func apply_begin_movement(host, player: int, model: int, move_type: String, revision: int, use_sudden_onslaught: bool = false, take_to_skies: bool = false) -> void:
	if not host.combat_enabled or (host.mode == "host" and host.guest_id == 0): return
	var result: Variant = host.MatchCommandService.execute(host.state, player, {"kind": host.MatchCommandService.BEGIN_MOVEMENT, "model": model, "move_type": move_type, "revision": revision, "use_sudden_onslaught": use_sudden_onslaught, "take_to_skies": take_to_skies}, host._d6)
	if not str(result.get("error", "")).is_empty(): host._feedback(player, result.error); return
	host.sudden_onslaught_choice.set_pressed_no_signal(false)
	host._broadcast()
	host._feedback(player, result.message)

static func apply_abandon_fall_back(host, player: int, revision: int) -> void:
	if not host.combat_enabled or (host.mode == "host" and host.guest_id == 0): return
	var result: Variant = host.MatchCommandService.execute(host.state, player, {"kind": host.MatchCommandService.ABANDON_FALL_BACK, "revision": revision})
	host._present_match_command(player, result)

static func apply_escape_wound(host, player: int, choice: Dictionary, revision: int) -> void:
	if not host.combat_enabled or (host.mode == "host" and host.guest_id == 0): return
	var result: Variant = host.MatchCommandService.execute(host.state, player, {"kind": host.MatchCommandService.ALLOCATE_ESCAPE_WOUND, "choice": choice, "revision": revision}, host._d6)
	host._present_match_command(player, result)

static func apply_coherency_removal(host, player: int, choice: Dictionary, revision: int) -> void:
	if not host.combat_enabled or (host.mode == "host" and host.guest_id == 0): return
	var selected_choice: Dictionary = choice.get("choice", {})
	var result: Variant = host.MatchCommandService.execute(host.state, player, {"kind": host.MatchCommandService.REMOVE_COHERENCY, "model": int(selected_choice.get("model", -1)), "decision_id": str(choice.get("decision_id", "")), "option_id": str(choice.get("option_id", "")), "revision": revision})
	host._present_match_command(player, result)

static func apply_finish_movement(host, player: int, revision: int, cancel: bool) -> void:
	if not host.combat_enabled or (host.mode == "host" and host.guest_id == 0): return
	var result: Variant = host.MatchCommandService.execute(host.state, player, {"kind": host.MatchCommandService.FINISH_MOVEMENT, "revision": revision, "cancel": cancel}, host._d6)
	if str(result.get("error", "")).is_empty():
		host.preview_facing = NAN
	var feedback_model: Variant = host.selected
	var pending_move: Dictionary = host.state.get("pending_move", {})
	if not pending_move.is_empty() and (not host.state.units.has(feedback_model) or int(host.state.units[feedback_model].get("squad", -1)) != int(pending_move.get("squad", -2))):
		feedback_model = -1
		for candidate: Variant in pending_move.get("origins", {}):
			var model := int(candidate)
			if host.state.units.has(model) and int(host.state.units[model].get("squad", -1)) == int(pending_move.get("squad", -2)):
				feedback_model = model
				break
	if host.state.units.has(feedback_model): host._placement_result(player, feedback_model, host.state.units[feedback_model].position, str(result.get("error", "")), -1.0, str(result.get("error_code", "")), str(result.get("recovery", "")), result.get("details", []))
	host._present_match_command(player, result)

static func apply_charge_roll(host, player: int, model: int, revision: int, decline: bool, take_to_skies: bool = false) -> void:
	if not host.combat_enabled or (host.mode == "host" and host.guest_id == 0): return
	var result: Variant = host.MatchCommandService.execute(host.state, player, {"kind": host.MatchCommandService.CHARGE_ROLL, "model": model, "revision": revision, "decline": decline, "take_to_skies": take_to_skies}, host._d6)
	host._present_match_command(player, result)

static func apply_charge(host, player: int, target: int, revision: int) -> void:
	if not host.combat_enabled or (host.mode == "host" and host.guest_id == 0): return
	var result: Variant = host.MatchCommandService.execute(host.state, player, {"kind": host.MatchCommandService.CHARGE_TARGET, "target": target, "revision": revision})
	host._present_match_command(player, result)

static func apply_begin_contact(host, player: int, model: int, kind: String, revision: int, objective: int = -1, targets: Array[int] = [], use_tactical_focus: bool = false, use_devout_push: bool = false) -> void:
	if not host.combat_enabled or (host.mode == "host" and host.guest_id == 0): return
	var result: Variant = host.MatchCommandService.execute(host.state, player, {"kind": host.MatchCommandService.BEGIN_CONTACT, "model": model, "move_kind": kind, "revision": revision, "targets": targets, "objective": objective, "use_tactical_focus": use_tactical_focus, "use_devout_push": use_devout_push}, host._d6)
	host._present_match_command(player, result)
	if str(result.get("error", "")).is_empty():
		var contact_window: Dictionary = host.state.get("pending_contact", {})
		var locked_models: Variant = contact_window.get("locked", {})
		if not contact_window.is_empty() and locked_models.has(host.selected):
			var candidates: Array[int] = []
			for candidate_key: Variant in contact_window.get("origins", {}):
				candidates.append(int(candidate_key))
			candidates.sort()
			for candidate: int in candidates:
				if locked_models.has(candidate):
					continue
				if host.state.units.has(candidate) and int(host.state.units[candidate].get("wounds", 0)) > 0:
					host._set_single_selection(candidate)
					host._refresh_for_selection()
					break

static func apply_contact_move(host, player: int, model: int, destination: Vector2, revision: int, destination_elevation: float = -1.0, destination_facing: float = NAN) -> void:
	if not host.combat_enabled or (host.mode == "host" and host.guest_id == 0): return
	var result: Variant = host.MatchCommandService.execute(host.state, player, {"kind": host.MatchCommandService.STAGE_CONTACT, "model": model, "destination": destination, "destination_elevation": destination_elevation, "facing": destination_facing, "revision": revision})
	if str(result.get("error", "")).is_empty() and model == host.selected:
		host.preview_facing = NAN
	host._placement_result(player, model, destination, str(result.get("error", "")), destination_elevation)
	host._present_match_command(player, result)

static func apply_finish_contact(host, player: int, revision: int, cancel: bool) -> void:
	if not host.combat_enabled or (host.mode == "host" and host.guest_id == 0): return
	var result: Variant = host.MatchCommandService.execute(host.state, player, {"kind": host.MatchCommandService.FINISH_CONTACT, "revision": revision, "cancel": cancel}, host._d6)
	if str(result.get("error", "")).is_empty():
		host.preview_facing = NAN
	var feedback_model: Variant = host.selected
	var pending_contact: Dictionary = host.state.get("pending_contact", {})
	var primary_model := int(result.get("primary_model", -1))
	if host.state.units.has(primary_model): feedback_model = primary_model
	if not pending_contact.is_empty() and (not host.state.units.has(feedback_model) or int(host.state.units[feedback_model].get("squad", -1)) != int(pending_contact.get("squad", -2))):
		feedback_model = -1
		for candidate: Variant in pending_contact.get("origins", {}):
			var model := int(candidate)
			if host.state.units.has(model) and int(host.state.units[model].get("squad", -1)) == int(pending_contact.get("squad", -2)):
				feedback_model = model
				break
	if host.state.units.has(feedback_model): host._placement_result(player, feedback_model, host.state.units[feedback_model].position, str(result.get("error", "")), -1.0, str(result.get("error_code", "")), str(result.get("recovery", "")), result.get("details", []))
	host._present_match_command(player, result)

static func apply_fight(host, player: int, attacker: int, target: int, revision: int) -> void:
	if not host.combat_enabled or (host.mode == "host" and host.guest_id == 0): return
	var result: Variant = host.MatchCommandService.execute(host.state, player, {"kind": host.MatchCommandService.FIGHT, "attacker": attacker, "target": target, "revision": revision}, host._d6)
	host._present_match_command(player, result)

static func apply_oath_target(host, player: int, target: int, revision: int, decision_id: String, option_id: String) -> void:
	if not host.combat_enabled or (host.mode == "host" and host.guest_id == 0): return
	var result: Variant = host.MatchCommandService.execute(host.state, player, {"kind": host.MatchCommandService.SELECT_OATH_TARGET, "target": target, "revision": revision, "decision_id": decision_id, "option_id": option_id})
	host._present_match_command(player, result)

static func apply_vowed_objective(host, player: int, objective_index: int, revision: int, decision_id: String, option_id: String) -> void:
	if not host.combat_enabled or (host.mode == "host" and host.guest_id == 0): return
	var result: Variant = host.MatchCommandService.execute(host.state, player, {"kind": host.MatchCommandService.SELECT_VOWED_OBJECTIVE, "target": objective_index, "revision": revision, "decision_id": decision_id, "option_id": option_id})
	host._present_match_command(player, result)

static func apply_reanimation(host, player: int, choice: Dictionary, point: Vector2, revision: int) -> void:
	if not host.combat_enabled or (host.mode == "host" and host.guest_id == 0): return
	var result: Variant = host.MatchCommandService.execute(host.state, player, {"kind": host.MatchCommandService.RESOLVE_REANIMATION, "choice": choice, "point": point, "revision": revision}, host._d6)
	host._present_match_command(player, result)

static func apply_combat_doctrine(host, player: int, doctrine: String, decision_id: String, option_id: String, revision: int) -> void:
	if not host.combat_enabled or (host.mode == "host" and host.guest_id == 0): return
	var result: Variant = host.MatchCommandService.execute(host.state, player, {"kind": host.MatchCommandService.SELECT_DOCTRINE, "doctrine": doctrine, "decision_id": decision_id, "option_id": option_id, "revision": revision})
	if not result.error.is_empty(): host._feedback(player, result.error); return
	host._broadcast()
	host._feedback(player, result.message)

static func apply_awakened_attachment(host, player: int, bodyguard: int, revision: int, decision_id: String = "", option_id: String = "") -> void:
	if not host.combat_enabled or (host.mode == "host" and host.guest_id == 0): return
	var result: Variant = host.MatchCommandService.execute(host.state, player, {"kind": host.MatchCommandService.SELECT_AWAKENED_ATTACHMENT, "bodyguard": bodyguard, "revision": revision, "decision_id": decision_id, "option_id": option_id})
	host._present_match_command(player, result)

static func apply_faction_interactive_action(host, descriptor: Dictionary, extra_params: Dictionary = {}) -> void:
	if not host.combat_enabled or (host.mode == "host" and host.guest_id == 0): return
	if not host.state.get("units", {}).is_empty() and int(host.state.get("test_winner", 0)) != 0: return
	var player: int = host._local_player()
	var command := {
		"kind": host.MatchCommandService.FACTION_INTERACTIVE_ACTION,
		"action_id": str(descriptor.get("action_id", "")),
		"squad": int(descriptor.get("squad", -1)),
		"target_squad": int(descriptor.get("target_squad", -1)),
		"option": str(descriptor.get("option", "")),
		"capability_id": str(descriptor.get("capability_id", "")),
		"faction_id": str(descriptor.get("faction_id", "")),
		"revision": int(host.state.get("revision", 0)),
	}
	# Human board placement rides the whitelisted `params` slot (position /
	# direction); empty params keep the deterministic auto-placement path.
	if not extra_params.is_empty():
		command["params"] = extra_params.duplicate(true)
	if host.mode == "client":
		host.request_faction_interactive_action.rpc_id(1, command)
		return
	var result: Variant = host.MatchCommandService.execute(host.state, player, command, host._d6)
	host._present_match_command(player, result)


static func apply_unit_action(host, player: int, choice: Dictionary, point: Vector2, revision: int, destination_elevation: float = -1.0) -> void:
	if not host.combat_enabled or (host.mode == "host" and host.guest_id == 0): return
	var result: Variant = host.MatchCommandService.execute(host.state, player, {"kind": host.MatchCommandService.SELECT_UNIT_CHOICE, "choice": choice, "point": point, "destination_elevation": destination_elevation, "revision": revision}, host._d6)
	if not result.error.is_empty(): host._feedback(player, result.error); return
	host._broadcast()
	host._feedback(player, result.message)


static func submit_setup_equipment(host, choice: Variant) -> void:
	if not choice is Dictionary or choice.is_empty():
		host._feedback(host._local_player(), "Select an equipment option before confirming.")
		return
	var submitted: Dictionary = host.MainScreenFlow.unit_choice_payload(host, choice)
	if host.mode == "client": host.request_unit_action.rpc_id(1, submitted, Vector2.ZERO, host.state.revision)
	else: host._apply_unit_action(host._local_player(), submitted, Vector2.ZERO, host.state.revision)


static func request_unit_action(host) -> void:
	if host.unit_action_picker.selected < 0: return
	var choice: Dictionary = host.unit_action_picker.get_selected_metadata()
	var submitted_choice: Dictionary = host.MainScreenFlow.unit_choice_payload(host, choice)
	var point := Vector2(host.unit_action_x.value, host.unit_action_z.value)
	var destination_elevation: float = host._selected_unit_action_elevation(int(choice.get("model", -1))) if str(choice.get("action", "")) in ["heresy-retribution-place", "crusader-surge-place"] else -1.0
	if host.mode == "client": host.request_unit_action.rpc_id(1, submitted_choice, point, host.state.revision, destination_elevation)
	else: host._apply_unit_action(host._local_player(), submitted_choice, point, host.state.revision, destination_elevation)


static func request_decline_unit_choice(host) -> void:
	if host.unit_decline_choice.is_empty(): return
	var submitted: Dictionary = host.MainScreenFlow.unit_choice_payload(host, host.unit_decline_choice)
	if host.mode == "client": host.request_unit_action.rpc_id(1, submitted, Vector2.ZERO, host.state.revision)
	else: host._apply_unit_action(host._local_player(), submitted, Vector2.ZERO, host.state.revision)


static func submit_awakened_attachment(host) -> void:
	var target: int = host.awakened_target.get_selected_id()
	if target == 0: target = -1
	var identity: Dictionary = host.MainScreenFlow.awakened_attachment_identity(host, target)
	if host.mode == "client": host.request_awakened_attachment.rpc_id(1, target, host.state.revision, str(identity.get("decision_id", "")), str(identity.get("option_id", "")))
	else: apply_awakened_attachment(host, host._local_player(), target, host.state.revision, str(identity.get("decision_id", "")), str(identity.get("option_id", "")))
