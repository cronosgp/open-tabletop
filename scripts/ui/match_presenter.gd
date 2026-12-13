extends RefCounted
## Whole-screen match presentation refresh extracted from main.gd.
## Receives the main scene as host; controls and state stay owned by it.

const PerfMetrics = preload("res://scripts/ui/perf_metrics.gd")

static func refresh(host) -> void:
	var t_refresh := PerfMetrics.scope_begin(host, &"refresh_total")
	host.hover_guides_dirty = true
	if host.reaction_autopass != null:
		host.reaction_autopass.sync_state(host.state)
		host._sync_yield_hud()
	host._sanitize_selected_models()
	var active_batch: Array[int] = host._normalized_selected_models()
	if host._ui_refresh_depth == 0 and host.decision_footer != null: host.decision_footer.restore()
	host._ui_refresh_depth += 1
	if host._ui_refresh_depth == 1:
		var reuse: Variant = host._selection_refresh and is_same(host._ui_projection_state, host.state) and host._ui_projection_revision == int(host.state.get("revision", -1))
		if not reuse:
			host._ui_projection_state = host.state
			host._ui_projection_revision = int(host.state.get("revision", -1))
			host._ui_actor = host.Combat.actor(host.state) if host.combat_enabled else int(host.state.active)
			host._cached_actor_state = host.state
			host._cached_actor_revision = host._ui_projection_revision
			host._cached_actor_key = "%s|%d|%d" % [str(host.state.get("phase", "")), int(host.state.get("active", -1)), int(host.state.get("fight_actor", -1))]
			host._cached_actor_value = host._ui_actor
			host._ui_choices.clear()
			host._ui_decisions.clear()
			host._ui_gate_errors.clear()
	var t_board := PerfMetrics.scope_begin(host, &"refresh_board_pieces")
	host._refresh_command_panel_title()
	_sync_status_banner(host)
	if not host.attack_draft.is_empty() and (not host.combat_enabled or host.attack_draft.revision != host.state.revision or host.attack_draft.get("pack_hash") != host.state.get("pack_hash")): host.attack_draft = {}
	host._sync_board()
	host._refresh_side_anchors()
	var t_terrain := PerfMetrics.scope_begin(host, &"refresh_sync_terrain")
	host._sync_terrain()
	PerfMetrics.scope_end(host, &"refresh_sync_terrain", t_terrain)
	host.MainScreenFlow.sync_ability_tokens(host)
	var hazard_pending: bool = host.combat_enabled and not host.state.get("pending_hazard", {}).is_empty()
	var allocating: bool = host.combat_enabled and host.Combat.UnitActions.pending(host.state).get("kind", "") != "wound" and host.Combat.Stratagems.pending(host.state).is_empty() and (hazard_pending or not host.state.get("pending_attack", {}).is_empty())
	var eligible_recipient_models: Array[int] = []
	if allocating:
		eligible_recipient_models = host.Combat.Hazard.eligible(host.state) if hazard_pending else host.Combat.Allocation.eligible(host.state)
	var recipient_highlights: Dictionary = {}
	for model: int in eligible_recipient_models: recipient_highlights[model] = true
	var impact_cue := false
	var match_was_presented: Variant = not host.board_presentation_state.is_empty()
	var preview_deployment_squad: Variant = host.Deployment.current(host.state) if host.combat_enabled and host.state.get("phase", "") == "deployment" else -1
	var shared_previews: Dictionary = {}
	var shared_preview_elevations: Dictionary = {}
	if host.combat_enabled:
		var pending_reanimation: Variant = host.Combat.Reanimation.pending(host.state)
		if not pending_reanimation.is_empty():
			shared_previews = pending_reanimation.get("current", {}).get("placements", {})
		else:
			var pending_unit_action: Variant = host.Combat.UnitActions.pending(host.state)
			var pending_kind := str(pending_unit_action.get("kind", ""))
			if pending_kind == "ingress":
				shared_previews = pending_unit_action.positions
			elif pending_kind == "healing":
				shared_previews = pending_unit_action.placements
			elif pending_kind in [host.Combat.UnitActions.HeresyRetribution.WINDOW, host.Combat.UnitActions.CrusaderSurge.PLACEMENT]:
				shared_previews = pending_unit_action.positions
				shared_preview_elevations = pending_unit_action.get("elevations", {})
			elif not host.state.get("unit_abilities", {}).get("transport_window", {}).is_empty():
				shared_previews = host.state.unit_abilities.transport_window.placements
	# Model-import signals respawn host.pieces and resolve their visuals. Rechecking variant catalogs here would rescan them for every model on every action.
	for id: int in host.pieces:
		var unit: Dictionary = host.state.units[id]
		var visual_piece: MeshInstance3D = host.pieces[id]
		var loadout_signature: Variant = host._local_visual_loadout_signature(unit)
		if str(visual_piece.get_meta("local_visual_loadout_signature", "")) != loadout_signature:
			host._sync_local_model_visual(id, int(visual_piece.get_meta("local_visual_appearance_index", -2)))
		var previews := shared_previews
		var preview_elevations := shared_preview_elevations
		var display_position: Vector2 = previews.get(id, unit.position)
		var elevation := float(preview_elevations.get(id, unit.get("elevation", 0.0)))
		var wounds := int(unit.get("wounds", 1))
		var on_battlefield := bool(unit.get("on_battlefield", true))
		var alive := wounds > 0 and on_battlefield
		var visible: Variant = alive or previews.has(id) or host.casualty_tweens.has(id)
		var shape_kind := str(host.pieces[id].get_meta("placeholder_shape", "circle"))
		var default_offset := clampf(float(host.pieces[id].get_meta("placeholder_height", 1.3)) * 0.5, 0.52, 1.15) if shape_kind in ["oval", "hull"] else 0.65
		var base_offset: Variant = 0.04 if host.pieces[id].get_meta("imported_visual", false) else default_offset
		var target_position := Vector3(display_position.x, elevation + base_offset, display_position.y)
		if host.allocation_markers.has(id):
			var marker: MeshInstance3D = host.allocation_markers[id]
			marker.position.y = 0.06 - base_offset
			var deployment_preview: bool = preview_deployment_squad >= 0 and unit.squad == preview_deployment_squad and not host.state.deployment.placed.has(id)
			marker.visible = visible and (recipient_highlights.has(id) or deployment_preview)
			if marker.visible:
				var tint := Color("b8a0f0") if deployment_preview else Color("78e1ac")
				var marker_material := marker.material_override as StandardMaterial3D
				marker_material.albedo_color = tint
				marker_material.emission = tint
				var cue := marker.get_child(0) as Label3D
				cue.text = "Preview" if deployment_preview else "Eligible"
				cue.modulate = tint
				cue.show()
		var previous: Dictionary = host.board_presentation_state.get(id, {})
		if match_was_presented and not previous.is_empty() and int(previous.get("wounds", wounds)) > 0 and wounds == 0:
			impact_cue = true
		var feedback_enabled: Variant = host._board_motion_enabled()
		var position_changed: bool = not previous.is_empty() and (previous.get("position", display_position) != display_position or absf(float(previous.get("elevation", elevation)) - elevation) > 0.001)
		var target_facing := float(unit.get("facing", 0.0))
		var target_rot_y := -target_facing if unit.has("facing") else 0.0
		var facing_changed: bool = not previous.is_empty() and unit.has("facing") and absf(angle_difference(float(previous.get("facing", target_facing)), target_facing)) > 0.001
		if host.combat_enabled and feedback_enabled and not previous.is_empty():
			var previous_wounds := int(previous.get("wounds", wounds))
			var previous_position: Vector2 = previous.get("position", display_position)
			var previous_elevation := float(previous.get("elevation", elevation))
			position_changed = previous_position != display_position or absf(previous_elevation - elevation) > 0.001
			if visible and (position_changed or facing_changed):
				host.pieces[id].position = Vector3(previous_position.x, previous_elevation + base_offset, previous_position.y)
				var move_tween: Variant = host.create_tween()
				move_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT).set_parallel(true)
				if position_changed:
					move_tween.tween_property(host.pieces[id], "position", target_position, 0.24)
				if facing_changed:
					var start_rot := float(host.pieces[id].rotation.y)
					var end_rot := start_rot + wrapf(target_rot_y - start_rot, -PI, PI)
					move_tween.tween_property(host.pieces[id], "rotation:y", end_rot, 0.20)
			if previous_wounds > wounds and wounds > 0:
				host._show_board_feedback(id, "%d → %d" % [previous_wounds, wounds], Color("f17969"))
			elif previous_wounds < wounds and wounds > 0:
				host._show_board_feedback(id, "%d → %d" % [previous_wounds, wounds], Color("82d49c"))
			elif previous_wounds > 0 and wounds == 0:
				host._show_board_feedback(id, "%d → 0 · Destroyed" % previous_wounds, Color("f0b46a"), 0.5)
				var piece: MeshInstance3D = host.pieces[id]
				var resting_scale := piece.scale
				var removal: Variant = host.create_tween()
				host.casualty_tweens[id] = {"tween": removal, "scale": resting_scale}
				visible = true
				removal.tween_interval(0.45)
				removal.tween_property(piece, "scale", resting_scale * 0.05, 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
				removal.tween_callback(func():
					if is_instance_valid(piece):
						piece.visible = false
						piece.scale = resting_scale
					host.casualty_tweens.erase(id)
				)
		if alive and host.casualty_tweens.has(id):
			host.casualty_tweens[id].tween.kill()
			host.pieces[id].scale = host.casualty_tweens[id].scale
			host.casualty_tweens.erase(id)
		host.pieces[id].visible = visible
		if not previous.is_empty() and position_changed and (not feedback_enabled or not host.combat_enabled):
			host.pieces[id].position = target_position
		elif previous.is_empty() or (not visible and host.pieces[id].position != target_position):
			host.pieces[id].position = target_position
		if (not previous.is_empty() and facing_changed and (not feedback_enabled or not host.combat_enabled)) or previous.is_empty() or not visible:
			host.pieces[id].rotation.y = target_rot_y
		host.board_presentation_state[id] = {"position": display_position, "elevation": elevation, "facing": target_facing, "wounds": wounds, "on_battlefield": on_battlefield}
		var color := Color("52b9d1") if unit.owner == 1 else Color("e68d5c")
		if unit.moved: color = color.darkened(0.4)
		if host.combat_enabled and host.state.units.has(host.selected) and unit.squad == host.state.units[host.selected].squad: color = color.lightened(0.12)
		if id == host.selected: color = Color("f2df83")
		elif id in active_batch: color = Color("e8d068")
		if previews.has(id): color = Color("a88fea")
		var piece_material: Variant = host._material(color)
		if host.pieces[id].material_override != piece_material:
			host.pieces[id].material_override = piece_material
	if host.combat_enabled and host.state.has("last_attack"):
		var hazard: Dictionary = host.state.last_attack.get("hazardous", {})
		var hazard_key := str(hazard.get("rolls", [])) if int(hazard.get("total", 0)) > 0 else ""
		if not match_was_presented:
			host.presented_hazard_key = hazard_key
		elif hazard_key != host.presented_hazard_key:
			host.presented_hazard_key = hazard_key
			if not hazard_key.is_empty(): impact_cue = true
	elif host.presented_hazard_key != "":
		host.presented_hazard_key = ""
	if impact_cue:
		host.combat_tray.play_impact()
		if not host.reduced_motion_enabled and host._board_motion_enabled():
			host.camera_trauma = clampf(host.camera_trauma + 0.35, 0.0, 1.0)
	PerfMetrics.scope_end(host, &"refresh_board_pieces", t_board)
	var t_dec := PerfMetrics.scope_begin(host, &"refresh_decision_hud")
	host._refresh_decision()
	host._refresh_local_handoff()
	if host.combat_enabled:
		if host._has_pending_command() and host.command_panel_pending_revision != int(host.state.get("revision", -1)):
			host.command_panel_pending_revision = int(host.state.get("revision", -1))
			host._set_command_panel_open(true)
		elif not host._has_pending_command():
			host.command_panel_pending_revision = -1
	host.combat_hud.set_focus_available(host.state.units.has(host.selected) and host.pieces.has(host.selected) and host.pieces[host.selected].visible)
	var is_spectator: bool = host.network_extensions != null and host.network_extensions.spectator_mode
	host.combat_hud.set_spectator_mode(is_spectator)
	var session_details: Variant = "Mode: %s | UDP %d | You: %s" % [host.mode, host.PORT, "Spectator (read-only)" if is_spectator else ("both sides" if host.mode == "local" else str(host._local_player()))]
	if host.combat_enabled and host.state.get("test_battlefield", "") == host.TestBattlefield.ID:
		session_details = "Incursion test • 1,000 points • 43 × 43 inches\n%s • Rosters not points-validated" % ("Spectator (read-only)" if is_spectator else ("Local: both players" if host.mode == "local" else "%s: player %d" % [host.mode, host._local_player()]))
	if host.state.has("saved_army_setup"):
		session_details += "\nSaved-list training • %d-point limit • P1 %d / P2 %d local points\n%d × %d inches • official list legality is not validated" % [host.state.points_limit, host.state.training_points[1], host.state.training_points[2], host.state.board_size.x, host.state.board_size.y]
	elif host.Combat.Mission.enabled(host.state): session_details += "\nCA 2026-27 / %s / Hammer and Anvil / fixed secondaries" % str(host.state.mission.get("name", "Battlefield Dominance"))
	elif host.state.has("match_manifest"): session_details += "\nPrepared custom mission • two units per side"
	if host.state.get("rules_practice", false): session_details += "\nSYNTHETIC RULES LAB • practice profiles"
	if host.Combat.RosterValidation.enabled(host.state):
		session_details = session_details.replace("Saved-list training", "Saved fixed rosters").replace("local points", "legacy MFM 1.6 snapshot points").replace("official list legality is not validated", "Wahapedia 11e coverage is partial; army legality is not certified")
		session_details += "\nLegacy MFM 1.6 • formations %s / %s" % ["checked" if host.state.roster_validation.armies[1].formations_verified else "pending", "checked" if host.state.roster_validation.armies[2].formations_verified else "pending"]
	var session_summary: Variant = ("LAN · SPECTATOR" if is_spectator else ("LAN • HOST" if host.mode == "host" else "LAN • PLAYER %d" % host._local_player())) if host.mode != "local" else ("LOCAL · SOLO VS AI" if (host.m11_session != null and host.m11_session.solo_ai_enabled) else "LOCAL • BOTH SIDES")
	host.combat_hud.set_connection(session_summary, session_details)
	PerfMetrics.scope_end(host, &"refresh_decision_hud", t_dec)
	var t_sel := PerfMetrics.scope_begin(host, &"refresh_selection_card")
	host._refresh_selection_card()
	PerfMetrics.scope_end(host, &"refresh_selection_card", t_sel)
	var t_det := PerfMetrics.scope_begin(host, &"refresh_details_setup")
	host.decision_details.text = ""
	host.details.text = "Turn %d • Player %d active\nSelected: %s" % [host.state.turn, host.state.active, str(host.selected) if host.selected >= 0 else "none"]
	if host.combat_enabled:
		host.details.text = "Round %d • Player %d • %s\nPlayer 1: %d models / Player 2: %d models\nCP: %d / %d" % [host.state.round, host.state.active, host.state.phase, host.Combat.living_owner(host.state, 1).size(), host.Combat.living_owner(host.state, 2).size(), host.state.cp[1], host.state.cp[2]]
		host.details.text += "\nDamage: " + ("defender choice" if host.state.get("manual_allocation", false) else "automatic allocation assist")
		if host.state.get("varied_equipment", false): host.details.text += "\nEquipment: curated varied training roster"
		if host.state.get("rules_practice", false): host.details.text += "\nSYNTHETIC RULES LAB • not an army loadout"
		var decision_start: Variant = host.details.text.length()
		if not host.state.get("pending_hazard", {}).is_empty():
			host.details.text += "\nPlayer %d: Hazardous • %d mortal wounds remaining\nHazard rolls: %s\nEligible models: %s" % [host._match_actor(), host.state.pending_hazard.remaining, str(host.state.pending_hazard.resolved.hazardous.rolls), str(host.Combat.Hazard.eligible(host.state))]
		if not host.state.get("pending_attack", {}).is_empty():
			var current: Dictionary = host.state.pending_attack.current
			if current.phase in ["rolls", "save_decision", "damage_decision"]: host.details.text += "\nAttack paused: choose Implacable Eradication in unit abilities, or resolve the indicated dice decision." if host.Combat.UnitActions.pending(host.state).get("kind", "") == "wound" else "\nAttack paused before the next step: accept or choose a die for Command Re-roll."
			elif current.phase == "precision": host.details.text += "\nPlayer %d: choose a visible CHARACTER for Precision, or decline." % host._match_actor()
			elif current.phase == "order": host.details.text += "\nPlayer %d: choose the next allocation group. Select one of its models. Saves have not been rolled.\nGroups ordered: %d/%d" % [host._match_actor(), current.order.size(), current.groups.size()]
			else:
				var step: Dictionary = current.steps[current.cursor]
				var source := "Devastating Wounds • no save" if step.kind == "devastating" else "Failed save %d" % step.save_roll
				host.details.text += "\nPlayer %d: allocate to %s\n%s • damage %s • %d remaining" % [host._match_actor(), host.state.squads[current.target].name, source, str(current.damage), current.steps.size() - current.cursor]
				if current.damage is String: host.details.text += "\nDamage rolls after the recipient is selected."
			host.details.text += "\nEligible models: " + str(host.Combat.Allocation.eligible(host.state))
			if current.phase == "order":
				for group: Dictionary in current.groups: host.details.text += "\n%s %s • W%d • Sv%d+ • InSv%s" % ["Character" if group.character else "Group", str(group.models), group.profile.wounds_per_model, group.profile.save_target, "—" if group.profile.invulnerable_target == 0 else "%d+" % group.profile.invulnerable_target]
		host.decision_details.text = host.details.text.substr(decision_start).strip_edges()
		if host.state.units.has(host.selected):
			var unit: Dictionary = host.state.units[host.selected]
			var prevention_rules: Variant = host.Combat.UnitPrevention.rules(host.state, host.selected)
			if prevention_rules is Array and not prevention_rules.is_empty(): host.details.text += "\nFeel No Pain: " + host.Combat.Attacks.Prevention.describe(prevention_rules)
			if host.state.get("varied_equipment", false):
				var gear: Array[String] = []
				for melee in [false, true]:
					for option: Dictionary in host.Combat.AttackPlan.Equipment.choices(host.state, host.selected, melee): gear.append(option.label)
				host.details.text += "\nEquipped profiles: " + ", ".join(gear)
			host.details.text += "\n%s • selected model: %d/%d wounds" % [host.state.squads[unit.squad].name, unit.wounds, unit.max_wounds]
			var ability_names: Array[String] = []
			for model_id: int in host.state.units:
				if host.state.units[model_id].squad != unit.squad or host.state.units[model_id].wounds <= 0: continue
				for ability_id: String in host.Combat.UnitAbilities.RULES.get(host.Combat.UnitAbilities.identity(host.state.units[model_id]), []):
					var ability_name := ability_id.replace("-", " ").capitalize()
					if ability_name not in ability_names: ability_names.append(ability_name)
			if not ability_names.is_empty(): host.details.text += "\nReference-pass e11 abilities: " + ", ".join(ability_names)
			elif "implacable-eradication" in host.state.squads[unit.squad].get("enabled_abilities", []): host.details.text += "\nImplacable Eradication: reference profile only; current ability is disabled."
			if host.Combat.UnitActions.DetachmentStratagems.hungry_active(host.state, unit.squad): host.details.text += "\nHungry Void: +1 melee Strength" + (", AP improved by 1 (no stacking)" if host.state.detachment_stratagems.hungry[unit.squad].led else "") + " until Fight phase ends"
			if host.Combat.Awakened.hit_bonus(host.state, unit.squad) > 0: host.details.text += "\nCommand Protocols: +1 to hit while led"
			var active_doctrines: Variant = host.Combat.Doctrines.active_doctrines_for(host.state, unit.squad)
			if not active_doctrines.is_empty():
				var doctrine_names: Array[String] = []
				for doctrine: String in active_doctrines: doctrine_names.append(host.Combat.Doctrines.NAMES[doctrine])
				host.details.text += "\n11e doctrines • " + "; ".join(doctrine_names)
			if host.Combat.OathOfMoment.enabled(host.state):
				var marked_squad: int = host.state.oath_of_moment.targets.get(host.state.squads[unit.squad].owner, -1)
				if marked_squad != -1 and host.Combat.OathOfMoment.marine_army(host.state, host.state.squads[unit.squad].owner): host.details.text += "\nOath of Moment target: " + host.state.squads[marked_squad].name
			var defense: Variant = host.Combat.Allocation.Groups.profile(host.state, host.selected)
			if defense.error.is_empty(): host.details.text += "\nT%d • Sv%d+ • InSv%s" % [defense.toughness, defense.save_target, host._invulnerable_text(defense)]
			host.details.text += "\n%s • OC %d" % ["Battle-shocked" if host.state.squads[unit.squad].battle_shocked else "Steady", host.Combat.Morale.objective_control(host.state, host.selected)]
			var squad_action: Dictionary = host.state.squads[unit.squad].get("action", {})
			if not squad_action.is_empty(): host.details.text += "\nSecure Ground: in progress; completes at end of turn."
			elif not host.state.squads[unit.squad].get("last_action", {}).is_empty():
				var last: Dictionary = host.state.squads[unit.squad].last_action
				host.details.text += "\nLast action: " + last.status + (" • " + last.reason if last.has("reason") else "")
			if host.Combat.Actions.charge_blocked(host.state, unit.squad): host.details.text += "\nAction started this turn: no charge" + (", no shooting." if host.Combat.Actions.shooting_blocked(host.state, unit.squad) else ".")
			if not host.Combat.Terrain.legacy(host.state):
				var names: Array[String] = []
				for area: Dictionary in host.Combat.Terrain.model_areas(host.state, host.selected): names.append(area.name)
				host.details.text += "\nTerrain: %s • %s" % [", ".join(names) if not names.is_empty() else "none", "Hidden" if host.Combat.Terrain.hidden(host.state, host.selected) else "Not hidden"]
			if host.state.phase == "movement":
				var unlimited_transdimensional_move: bool = host.state.pending_move.get("squad", -1) == unit.squad and host.state.pending_move.get("transdimensional_displacement", false)
				host.details.text += "\nTransdimensional Displacement: no maximum distance" if unlimited_transdimensional_move else "\nModel %d: %.2f inches remaining" % [host.selected, host.Combat.movement_remaining(host.state, host.selected)]
			if host.state.squads[unit.squad].moved: host.details.text += "\nResolved move: %s" % host.state.squads[unit.squad].move_type.replace("_", " ")
		if host.Combat.RosterValidation.enabled(host.state): host.details.text += "\n" + host.Combat.RosterValidation.summary(host.state)
		if host.Combat.Mission.enabled(host.state): host.details.text += "\n" + host.Combat.Mission.summary(host.state)
		if host.Combat.Objectives.training(host.state):
			host.details.text += "\nCUSTOM TRAINING • VP %d / %d • 5 rounds" % [host.state.mission.scores[1], host.state.mission.scores[2]]
			for objective: Dictionary in host.state.mission.objectives:
				host.details.text += "\n%s: %s • OC %d/%d%s" % [objective.name, "neutral" if objective.controller == 0 else "P%d" % objective.controller, objective.levels[1], objective.levels[2], " secured" if objective.secured != 0 else ""]
		if host.state.test_winner != 0: host.details.text += "\nExercise finished: " + ("draw" if host.state.test_winner == -1 else "player %d wins" % host.state.test_winner)
		var queue_start: Variant = host.details.text.length()
		if host.state.phase == "fight": host.details.text += "\nFight: %s • player %d acts • %s" % [host.state.fight_step, host._match_actor(), host.state.fight_priority]
		if host.state.phase == "fight" and host.state.fight_step != "complete":
			var names: Array[String] = []
			for squad: int in host.Combat.FightQueue.choices(host.state, host._match_actor()): names.append("%d: %s" % [squad, host.state.squads[squad].name])
			host.details.text += "\nEligible units: " + ", ".join(names)
			if not host.state.get("reaction_queue", []).is_empty(): host.details.text += "\nMandatory reactions: " + str(host.state.reaction_queue)
		if not host.state.pending_charge.is_empty(): host.details.text += "\nCharge rolled %d inches: choose target." % host.state.pending_charge.maximum
		if not host.state.pending_charge.is_empty():
			var target_names: Array[String] = []
			for target_squad: int in host.state.pending_charge.get("targets", []): target_names.append(host.state.squads[target_squad].name)
			host.details.text += "\nCharge targets: " + (", ".join(target_names) if not target_names.is_empty() else "none — right-click enemies to select")
		if not host.state.pending_contact.is_empty():
			host.details.text += "\nPlacing: %s" % host.state.pending_contact.kind.replace("_", " ")
			if host.state.pending_contact.origins.has(host.selected): host.details.text += " • %.2f inches left" % host.Combat.ContactActions.remaining(host.state, host.selected)
		if not host.state.pending_move.is_empty():
			host.details.text += "\nSelected move: %s" % host.state.pending_move.move_type.replace("_", " ")
			if host.state.pending_move.bonus > 0: host.details.text += " • Advance +%d inches" % host.state.pending_move.bonus
			if host.state.pending_move.hazard_remaining > 0: host.details.text += "\nAllocate %d escape mortal wounds before moving." % host.state.pending_move.hazard_remaining
		if host.state.phase == "end_turn" and host.Combat.incoherent_squad(host.state) != -1:
			host.details.text += "\nPlayer %d: select a model to remove from the incoherent squad." % host._match_actor()
		host.decision_details.text += host.details.text.substr(queue_start)
	host.decision_details.text = "\n".join(Array(host.decision_details.text.split("\n")).filter(func(line: String): return not line.begins_with("Hazard rolls:"))).strip_edges()
	host.decision_details.visible = not host.decision_details.text.is_empty()
	host.scope_label.tooltip_text = ("COMBAT INTEGRATION EXERCISE — partial 11e. " + str(host.state.get("scope", host.Combat.DISABLED))) if host.combat_enabled else "Movement demo — use the combat exercise for persistent shooting."
	host.scope_label.text = "COMBAT EXERCISE • PARTIAL 11e" if host.combat_enabled else "LOCAL MOVEMENT PREVIEW"
	host.scope_label.visible = false
	if host.controls_help != null: host.controls_help.visible = not host.combat_enabled
	host.combat_button.text = "Return to movement demo" if host.combat_enabled else "Start 3D combat exercise: Marines / Necrons"
	host.combat_button.disabled = host.mode != "local"
	host.objective_button.disabled = host.mode != "local"
	host.multi_button.disabled = host.mode != "local"
	host.defender_choice.disabled = host.mode != "local"
	host.equipment_choice.disabled = host.mode != "local"
	host.stratagem_choice.disabled = host.mode != "local"
	host.reroll_choice.disabled = host.mode != "local"
	host.attack_reroll_choice.disabled = host.mode != "local"
	host.save_reroll_choice.disabled = host.mode != "local"
	host.damage_reroll_choice.disabled = host.mode != "local"
	host.hazard_reroll_choice.disabled = host.mode != "local"
	host.escape_reroll_choice.disabled = host.mode != "local"
	host.hail_of_bolts_choice.disabled = host.mode != "local"
	host.oath_of_moment_choice.disabled = host.mode != "local"
	host.reanimation_protocols_choice.disabled = host.mode != "local"
	host.combat_doctrines_choice.disabled = host.mode != "local"
	host._refresh_setup_option_controls()
	host.checked_rosters_choice.disabled = host.mode != "local"
	host.official_mission_choice.disabled = host.mode != "local"
	host.official_primary_matchup_default_p1.disabled = host.mode != "local" or not host.official_mission_choice.button_pressed
	host.official_primary_matchup_default_p2.disabled = host.mode != "local" or not host.official_mission_choice.button_pressed
	host.official_primary_choice.disabled = host.mode != "local" or not host.official_mission_choice.button_pressed or host.official_primary_matchup_default_p1.button_pressed
	host.official_primary_choice_p2.disabled = host.mode != "local" or not host.official_mission_choice.button_pressed or host.official_primary_matchup_default_p2.button_pressed
	host.official_secondary_choice.disabled = host.mode != "local" or not host.official_mission_choice.button_pressed
	var m8_disabled: bool = host.mode != "local" or not host.official_mission_choice.button_pressed
	for m8_key: String in ["secondary_mode_choice", "custom_secondary_toggle", "secondary_card_a", "secondary_card_b", "twist_choice", "underdog_choice"]:
		var ctrl: Control = host.official_mission_ui.get(m8_key, null)
		if ctrl is BaseButton: (ctrl as BaseButton).disabled = m8_disabled
		elif ctrl is OptionButton: (ctrl as OptionButton).disabled = m8_disabled
	var m8_seed: SpinBox = host.official_mission_ui.get("tactical_seed_input", null)
	if m8_seed != null: m8_seed.editable = not m8_disabled
	var m8_sealed_sim: CheckBox = host.official_mission_ui.get("sealed_simultaneous_choice", null)
	if m8_sealed_sim != null: m8_sealed_sim.disabled = (host.mode not in ["local", "host"]) or not host.official_mission_choice.button_pressed or host.combat_enabled
	host.unit_abilities_choice.disabled = host.mode != "local"
	host.awakened_dynasty_choice.disabled = host.mode != "local"
	host.count_reroll_choice.disabled = host.mode != "local"
	host.lethal_choice.visible = host.combat_enabled and host.state.phase == "shooting"
	host.charge_button.visible = host.combat_enabled and host.state.phase == "charge"
	if not host.combat_enabled or host.state.phase != "charge": host.take_to_skies_charge_choice.visible = false
	host.charge_targets.visible = host.combat_enabled and host.state.phase == "charge" and not host.state.pending_charge.is_empty() and host.state.pending_contact.is_empty()
	var pending_move: bool = host.combat_enabled and not host.state.pending_move.is_empty()
	host.finish_move_button.visible = pending_move
	host.cancel_move_button.visible = pending_move
	var can_act: bool = not host.combat_enabled or (host._match_actor() == host._local_player() and host.state.test_winner == 0 and not (host.mode == "host" and host.guest_id == 0))
	var deploying: bool = host.combat_enabled and host.state.phase == "deployment"
	host.prepared_button.disabled = host.mode != "local"
	host.saved_training_consent.disabled = host.mode != "local"
	for owner: int in host.saved_army_pickers:
		host.saved_army_pickers[owner].disabled = host.mode != "local" and (not host.saved_army_mode or host.state.phase != "army_selection" or owner != host._local_player())
	var deploying_squad: Variant = host.Deployment.current(host.state) if deploying else -1
	host.deployment_card.visible = deploying_squad >= 0
	var deployment_error: Variant = host.Deployment.confirm_error(host.state) if host.deployment_card.visible else ""
	var suggested_error: Variant = host.Deployment.suggested_error(host.state, host._local_player(), host.state.revision) if host.deployment_card.visible else ""
	var placed := 0
	var living: Array[int] = []
	if host.deployment_card.visible:
		living = host.Combat.living(host.state, deploying_squad)
		for id: int in living:
			if host.state.deployment.placed.has(id): placed += 1
	host.deployment_suggested_button.visible = host.deployment_card.visible and placed == 0 and suggested_error.is_empty()
	host.deployment_suggested_button.disabled = not can_act
	host.deployment_preset_button.visible = host.deployment_card.visible
	host.deployment_preset_button.text = "Adjust preview positions" if host.deployment_suggested_button.visible else "Use preview positions"
	host.deployment_preset_button.disabled = not can_act
	host.deployment_confirm_button.visible = host.deployment_card.visible and not host.deployment_suggested_button.visible
	host.deployment_confirm_button.disabled = not can_act or not deployment_error.is_empty()
	host.deployment_confirm_button.tooltip_text = deployment_error
	if host.deployment_card.visible:
		var step := "Confirm to lock this unit."
		if host.deployment_suggested_button.visible:
			step = "Lavender bases mark suggested positions. Deploy in one click or adjust first."
		elif placed < living.size():
			step = "Lavender bases mark preview positions."
		elif not deployment_error.is_empty(): step = "Review the placement before confirming."
		host.deployment_help.text = "Unit %d/%d · %s\n%d/%d models placed\n%s" % [
			int(host.state.deployment.index) + 1, host.state.deployment.order.size(),
			host.state.squads[deploying_squad].name, placed, living.size(), step,
		]
	var previous_action_target: Variant = host.action_objective.get_selected_id()
	host.action_objective.clear()
	host.action_button.visible = host.combat_enabled and host.Combat.Objectives.training(host.state) and host.state.phase == "shooting"
	host.action_objective.visible = host.action_button.visible
	host.action_button.disabled = true
	if host.action_button.visible and host.state.units.has(host.selected):
		var squad: int = host.state.units[host.selected].squad
		for index: int in host.Combat.Actions.targets(host.state, squad): host.action_objective.add_item("Secure: " + host.state.mission.objectives[index].name, index)
		var old_index: Variant = host.action_objective.get_item_index(previous_action_target)
		if old_index >= 0: host.action_objective.select(old_index)
		host.action_button.disabled = not can_act or host.state.units[host.selected].owner != host._local_player() or host.state.units[host.selected].wounds <= 0 or not host.Combat.Actions.start_error(host.state, squad, host.action_objective.get_selected_id()).is_empty()
		host.action_button.tooltip_text = host.Combat.Actions.start_error(host.state, squad, host.action_objective.get_selected_id())
	host.action_objective.disabled = not can_act
	var pending_contact: bool = host.combat_enabled and not host.state.pending_contact.is_empty()
	host.tactical_focus_button.visible = false
	host.devout_push_button.visible = false
	var previous_enemy: Variant = host.contact_enemy.get_selected_id()
	host.contact_enemy.clear()
	host.contact_enemy.visible = false
	if host.combat_enabled and host.state.phase == "fight" and host.state.fight_step != "complete" and not pending_contact and host.state.units.has(host.selected):
		var squad: int = host.state.units[host.selected].squad
		if not host.Combat._engaged(host.state, squad):
			var distance: Variant = 3.0 if host.state.fight_step == "consolidate" else 5.0
			for enemy: int in host.Combat.ContactActions.enemies(host.state, squad, distance):
				host.contact_enemy.add_item("Contact target: " + host.state.squads[enemy].name, enemy)
				host.contact_enemy.set_item_tooltip(host.contact_enemy.item_count - 1, host.KeywordGlossary.describe_contact_action(str(host.state.phase), str(host.state.fight_step)))
			host.contact_enemy.visible = host.contact_enemy.item_count > 0
			var old_index: Variant = host.contact_enemy.get_item_index(previous_enemy)
			if old_index >= 0: host.contact_enemy.select(old_index)
	host.contact_enemy.disabled = not can_act
	host.begin_contact_button.visible = host.combat_enabled and not pending_contact and ((host.state.phase == "charge" and not host.state.pending_charge.is_empty()) or (host.state.phase == "fight" and host.state.fight_step != "complete"))
	var previous_objective: Variant = host.consolidation_objective.get_selected_id()
	host.consolidation_objective.clear()
	host.consolidation_objective.visible = false
	if host.combat_enabled and host.state.phase == "fight" and host.state.fight_step == "consolidate" and not pending_contact and host.state.units.has(host.selected):
		var squad: int = host.state.units[host.selected].squad
		if host.Combat.ContactActions.enemies(host.state, squad, 3.0).is_empty():
			for index: int in host.Combat.Objectives.consolidation_candidates(host.state, squad):
				host.consolidation_objective.add_item("Objective: " + host.state.mission.objectives[index].name, index)
				host.consolidation_objective.set_item_tooltip(host.consolidation_objective.item_count - 1, host.KeywordGlossary.describe_contact_action(str(host.state.phase), str(host.state.fight_step)))
			host.consolidation_objective.visible = host.consolidation_objective.item_count > 0
			var previous_index: Variant = host.consolidation_objective.get_item_index(previous_objective)
			if previous_index >= 0: host.consolidation_objective.select(previous_index)
	host.consolidation_objective.disabled = not can_act
	host.begin_contact_button.text = "Begin charge placement" if host.combat_enabled and host.state.phase == "charge" else "Begin pile-in" if host.combat_enabled and host.state.fight_step == "pile_in" else "Begin consolidation" if host.combat_enabled and host.state.fight_step == "consolidate" else "Begin overrun pile-in"
	host.begin_contact_button.tooltip_text = host.KeywordGlossary.describe_contact_action(str(host.state.get("phase", "")), str(host.state.get("fight_step", "")))
	if host.combat_enabled and host.state.phase == "fight" and host.state.fight_step == "consolidate" and host.state.units.has(host.selected):
		var consolidation_squad: Variant = int(host.state.units[host.selected].squad)
		if host.Combat.MarineEnhancements.singular_will_active(host.state, consolidation_squad):
			host.begin_contact_button.text = "Begin consolidation (Singular Will)"
			host.begin_contact_button.tooltip_text += "\n\nSingular Will: this unit can consolidate up to D3+3 inches. The roll is retained if placement is cancelled."
		var focus_error: String = host.Combat.DetachmentStratagems.error(host.state, host._local_player(), consolidation_squad, host.Combat.DetachmentStratagems.TACTICAL_FOCUS)
		if focus_error.is_empty():
			var focus_roll: Dictionary = host.Combat.DetachmentStratagems.tactical_focus_roll(host.state, host._local_player(), consolidation_squad)
			host.tactical_focus_button.visible = host.combat_enabled and not pending_contact
			host.tactical_focus_button.text = "Resume Tactical Focus (roll retained)" if not focus_roll.is_empty() else "Tactical Focus (1 CP) and begin consolidation"
			host.tactical_focus_button.tooltip_text = "Tactical Focus costs 1 CP, reduced by an eligible discount. Roll D3+3 inches, then place and confirm this unit's consolidation. A cancelled placement keeps the roll and does not charge CP again."
			host.tactical_focus_button.disabled = not can_act or host.state.units[host.selected].owner != host._local_player() or host.state.units[host.selected].wounds <= 0
			if not focus_roll.is_empty():
				host.begin_contact_button.disabled = true
				host.begin_contact_button.tooltip_text += "\n\nTactical Focus is already spent for this consolidation. Resume the saved roll to finish placement."
	host.begin_contact_button.disabled = not can_act or not host.state.units.has(host.selected)
	if host.state.units.has(host.selected): host.begin_contact_button.disabled = not can_act or host.state.units[host.selected].wounds <= 0 or host.state.units[host.selected].owner != host._local_player()
	if host.combat_enabled and host.state.phase == "fight" and host.state.units.has(host.selected) and host.state.fight_step in ["attacks", "consolidation_reaction"]:
		var squad: int = host.state.units[host.selected].squad
		if host.state.squads[squad].fought or host.state.squads[squad].overrun_used or not host.Combat._eligible_fighter(host.state, squad) or (host.Combat._engaged(host.state, squad) and host.state.squads[squad].was_engaged): host.begin_contact_button.disabled = true
	if host.combat_enabled and host.state.phase == "fight" and host.state.units.has(host.selected) and host.state.units[host.selected].squad not in host.Combat.FightQueue.choices(host.state, host._local_player()): host.begin_contact_button.disabled = true
	if host.combat_enabled and host.state.phase == "charge" and host.state.pending_charge.get("targets", []).is_empty(): host.begin_contact_button.disabled = true
	if host.combat_enabled and host.state.phase == "fight" and host.state.fight_step == "consolidate" and host.state.units.has(host.selected):
		var saved_focus_roll: Dictionary = host.Combat.DetachmentStratagems.tactical_focus_roll(host.state, host._local_player(), int(host.state.units[host.selected].squad))
		if not saved_focus_roll.is_empty(): host.begin_contact_button.disabled = true
	if host.combat_enabled and not pending_contact and host.state.phase == "fight" and host.state.fight_step in ["pile_in", "consolidate"] and host.state.units.has(host.selected):
		var devout_squad: Variant = int(host.state.units[host.selected].squad)
		var devout_error: Variant = host.Combat.DetachmentStratagems.error(host.state, host._local_player(), devout_squad, host.Combat.DetachmentStratagems.VOW_DEVOUT_PUSH)
		if devout_error.is_empty():
			var saved_devout_roll: Variant = host.Combat.DetachmentStratagems.devout_push_roll(host.state, host._local_player(), devout_squad)
			host.devout_push_button.visible = true
			host.devout_push_button.text = "Resume Devout Push (roll retained)" if not saved_devout_roll.is_empty() else ("Devout Push (1 CP) and begin pile-in" if host.state.fight_step == "pile_in" else "Devout Push (1 CP) and begin consolidation")
			host.devout_push_button.tooltip_text = "Devout Push costs 1 CP, reduced by an eligible discount. Roll D3+3 inches, then place and confirm this unit’s pile-in or consolidation. Canceling placement restores positions and retains the paid roll; resuming does not charge CP again."
			host.devout_push_button.disabled = not can_act or host.state.units[host.selected].owner != host._local_player() or host.state.units[host.selected].wounds <= 0
			if not saved_devout_roll.is_empty():
				host.begin_contact_button.disabled = true
				host.begin_contact_button.tooltip_text += "\n\nDevout Push is already paid for this contact move. Resume the saved roll to finish placement."
	if host.combat_enabled and host.state.phase == "fight" and host.state.fight_step in ["attacks", "consolidation_reaction"] and host.begin_contact_button.disabled and not pending_contact:
		host.begin_contact_button.visible = false
		host.contact_enemy.visible = false
	host.confirm_contact_button.visible = pending_contact
	host.cancel_contact_button.visible = pending_contact
	host.confirm_contact_button.tooltip_text = "Confirm this charge/pile-in/consolidation preview. Legal placement and coherency are checked before applying the move."
	host.cancel_contact_button.tooltip_text = "Discard the placement preview and restore model positions. Paid Tactical Focus or Devout Push rolls remain available to resume; Charge dice are retained too."
	host.cancel_contact_button.text = "Cancel contact placement (retain charge roll)" if pending_contact and host.state.pending_contact.kind == "charge" else "Cancel contact placement"
	host.confirm_contact_button.disabled = not can_act
	host.cancel_contact_button.disabled = not can_act
	host.movement_choice.visible = false
	host.begin_move_button.visible = host.combat_enabled and host.state.phase == "movement" and not pending_move
	host.movement_choices.visible = host.combat_enabled and host.state.phase == "movement"
	host.begin_move_button.disabled = not can_act
	if host.begin_move_button.visible:
		host.begin_move_button.disabled = not can_act or not host.Combat.movement_choice_error_after_command(host.state, host._local_player(), host.selected, host.MOVE_TYPES[host.movement_choice.selected], host._ui_command_error(host._local_player())).is_empty()
	host.movement_choice.disabled = not can_act
	host.escape_wound_button.visible = pending_move and host.state.pending_move.hazard_remaining > 0
	var escape_decision: Variant = host._pending_ui_decision(["escape-wounds"])
	var selected_escape_option := false
	for option: Dictionary in escape_decision.get("legal_options", []):
		if int(option.get("model", -1)) == host.selected:
			selected_escape_option = true
			break
	host.escape_wound_button.disabled = not can_act or not selected_escape_option
	host.finish_move_button.disabled = not can_act
	host.cancel_move_button.disabled = not can_act
	if pending_move and host.Combat.UnitActions.TargetAuguryWeb.start_decision_pending(host.state, int(host.state.pending_move.get("squad", -1))): host.finish_move_button.disabled = true
	host.cancel_move_button.text = "Reset placement (retain dice and casualties)" if pending_move and host.state.pending_move.locked else "Cancel pending movement"
	if pending_move and (not host.Combat.Contact.coherent(host.state, host.state.pending_move.squad) or host.Combat._engaged(host.state, host.state.pending_move.squad)): host.finish_move_button.disabled = true
	if host.escape_wound_button.visible: host.finish_move_button.disabled = true
	host.abandon_move_button.visible = pending_move and host.state.pending_move.move_type in ["ordered_retreat", "desperate_escape"]
	host.abandon_move_button.disabled = not can_act or host.escape_wound_button.visible
	host.coherency_button.visible = host.combat_enabled and host.state.phase == "end_turn" and host.Combat.incoherent_squad(host.state) != -1
	host.coherency_button.disabled = not can_act or not host.state.units.has(host.selected)
	if host.coherency_button.visible and host.state.units.has(host.selected):
		host.coherency_button.disabled = not can_act or host.state.units[host.selected].wounds <= 0 or host.state.units[host.selected].squad != host.Combat.incoherent_squad(host.state)
	host.charge_button.text = "Finish charge without moving" if host.combat_enabled and not host.state.pending_charge.is_empty() else "Roll charge (2D6)"
	host.charge_button.disabled = host.combat_enabled and (host._match_actor() != host._local_player() or host.state.test_winner != 0 or (host.mode == "host" and host.guest_id == 0))
	if host.combat_enabled and host.state.pending_charge.is_empty():
		if not host.state.units.has(host.selected) or host.state.units[host.selected].get("wounds", 0) <= 0 or host.state.units[host.selected].owner != host._local_player():
			host.charge_button.disabled = true
		elif host.state.squads[host.state.units[host.selected].squad].charge_declared or not host.Combat.Doctrines.charge_error(host.state, host.state.units[host.selected].squad).is_empty() or host.Combat.Actions.charge_blocked(host.state, host.state.units[host.selected].squad):
			host.charge_button.disabled = true
		if host.state.phase == "charge" and not host.Combat.charge_declaration_error(host.state, host._local_player(), host.selected, host.state.revision).is_empty(): host.charge_button.disabled = true
	host.end_button.text = "Advance phase" if host.combat_enabled else "End turn"
	if host.combat_enabled and host.state.phase == "command": host.end_button.text = "Resolve battle-shock / advance"
	if host.combat_enabled and host.state.phase == "fight":
		host.end_button.text = "Decline optional pile-in" if host.state.fight_step == "pile_in" else "Decline optional consolidation" if host.state.fight_step == "consolidate" else "Advance fight step / phase"
	host.log_toggle.visible = host.combat_enabled
	host.event_log.visible = host.combat_enabled and host.log_toggle.button_pressed
	host._refresh_result_summary()
	if host.combat_enabled:
		var log_sig := "%d|%d|%d|%d" % [
			int(host.state.get("revision", -1)),
			host.state.get("events", []).size(),
			int(host.state.has("last_attack")),
			int(hash(var_to_str(host.state.get("last_attack", {})))),
		]
		var same_log: bool = (
			host.event_log.has_meta("_log_state")
			and is_same(host.event_log.get_meta("_log_state"), host.state)
			and str(host.event_log.get_meta("_log_sig", "")) == log_sig
		)
		if not same_log:
			host.event_log.set_meta("_log_state", host.state)
			host.event_log.set_meta("_log_sig", log_sig)
		if not same_log:
			var log_text := ""
			for entry: Dictionary in host.state.events: log_text += entry.message + "\n"
			if host.state.has("last_attack"):
				var hazard: Dictionary = host.state.last_attack.get("hazardous", {})
				if not hazard.get("rolls", []).is_empty():
					log_text += "Hazardous: %s • %d mortal wounds • recipients %s\n" % [str(hazard.rolls), hazard.total, str(hazard.allocations)]
					for prevention: Dictionary in hazard.get("prevention", []):
						if prevention.target > 0: log_text += "Feel No Pain: %d+ %s • %d prevented\n" % [prevention.target, str(prevention.rolls), prevention.prevented]
				for pool: Dictionary in host.state.last_attack.pools:
					if pool.has("target_squad"): log_text += "Target: %s • %d attacks\n" % [host.state.squads[pool.target_squad].name, pool.attacks]
					if pool.has("weapon_name"): log_text += pool.weapon_name + "\n"
					if pool.get("precision_model", -1) >= 0: log_text += "Precision: selected character %d\n" % pool.precision_model
					if pool.get("allocation_groups", []).size() > 1:
						var order: Array[String] = []
						for index: int in pool.allocation_order: order.append(str(pool.allocation_groups[index].models))
						log_text += "Allocation groups: " + " → ".join(order) + "\n"
					if pool.get("hit_modifier", 0) != 0: log_text += "Hit modifier: %+d\n" % pool.hit_modifier
					if pool.get("snap_shooting", false): log_text += "Snap Shooting: hits on unmodified %d+\n" % int(pool.get("snap_hit_threshold", 6))
					if pool.get("plunging_fire", false): log_text += "Plunging Fire: BS improved by 1\n"
					for prevention: Dictionary in pool.get("prevention_rolls", []):
						if prevention.target > 0: log_text += "Feel No Pain: %d+ %s • %d prevented\n" % [prevention.target, str(prevention.rolls), prevention.prevented]
					if pool.get("devastating_wounds", 0) > 0: log_text += "Devastating Wounds: %d critical wounds • %d mortal damage • %d normal damage\n" % [pool.devastating_wounds, pool.mortal_damage_applied, pool.normal_damage_applied]
					for generated: Dictionary in pool.get("attack_generation", []):
						if generated.expression is String or generated.bonus > 0: log_text += "A %s: %s + %d = %d\n" % [str(generated.expression), str(generated.value), generated.bonus, generated.total]
					for damage: Dictionary in pool.get("damage_rolls", []):
						if damage.expression is String: log_text += "D %s: %s = %d\n" % [str(damage.expression), str(damage.rolls), damage.value]
					for retention: Dictionary in pool.get("casualty_retention_rolls", []):
						var retention_outcome := "remained on the battlefield" if bool(retention.get("kept", false)) else "was removed"
						log_text += "%s: model %d rolled D6 %d %+d = %d; %s.\n" % [str(retention.get("rule_name", "Model retention")), int(retention.get("model", -1)), int(retention.get("roll", 0)), int(retention.get("modifier", 0)), int(retention.get("total", 0)), retention_outcome]
					if pool.get("benefit_of_cover", false) and not pool.get("hit_rolls", []).is_empty(): log_text += "Cover: BS worsened to %d+.\n" % pool.effective_skill
					log_text += "Dice: hit %s / wound %s / save %s\n" % [str(pool.hit_rolls), str(pool.wound_rolls), str(pool.save_rolls)]
			if host.event_log.text != log_text:
				host.event_log.text = log_text
				if host.event_log.visible:
					host.event_log.scroll_to_line(maxi(0, host.event_log.get_line_count() - 1))
	host.status.tooltip_text = host.status.text
	host.host_button.disabled = host.mode != "local"
	host.join_button.disabled = host.mode != "local"
	host.end_button.disabled = host.mode != "local" and (host._local_player() != (host._match_actor() if host.combat_enabled else host.state.active) or (host.mode == "host" and host.guest_id == 0))
	if host.combat_enabled and not host.state.pending_charge.is_empty(): host.end_button.disabled = true
	if pending_move: host.end_button.disabled = true
	if pending_contact:
		host.end_button.text = "Confirm or cancel contact placement first"
		host.end_button.disabled = true
	if host.coherency_button.visible:
		host.end_button.text = "Resolve coherency casualties first"
		host.end_button.disabled = true
	if host.combat_enabled and host.state.phase == "fight" and host.state.fight_step in ["attacks", "consolidation_reaction"] and not pending_contact:
		var options: Variant = host.Combat.FightQueue.choices(host.state, host._match_actor())
		var squad: int = host.state.units[host.selected].squad if host.state.units.has(host.selected) else -1
		if squad not in options and options.size() == 1: squad = options[0]
		if squad in options and host.Combat._engaged(host.state, squad):
			host.end_button.text = "Required melee: select eligible unit, right-click enemy"
			host.end_button.disabled = true
	if host.combat_enabled and host.state.test_winner != 0: host.end_button.disabled = true
	if host.combat_enabled and host.state.phase == "army_selection": host.end_button.disabled = true
	if not host.Combat.Stratagems.pending(host.state).is_empty(): host.end_button.disabled = true
	PerfMetrics.scope_end(host, &"refresh_details_setup", t_det)
	var t_act := PerfMetrics.scope_begin(host, &"refresh_actions_controls")
	host._refresh_reanimation()
	host.BoardRefreshPresenter.refresh_awakened(host)
	host.BoardRefreshPresenter.refresh_unit_actions(host)
	host._refresh_unit_action_surface_options()
	if host.combat_enabled and host.Combat.UnitAbilities.enabled(host.state):
		host.lethal_choice.button_pressed = true
		host.lethal_choice.disabled = true
	host._refresh_doctrine()
	host._refresh_oath()
	host._refresh_vowed_target()
	host._refresh_command_reaction()
	host._refresh_attack_plan()
	host.allocate_button.visible = allocating
	host.allocate_button.text = "Allocate 1 Hazardous wound" if hazard_pending else "Allocate this attack"
	var precision_pending: bool = allocating and not hazard_pending and host.state.pending_attack.current.phase == "precision"
	host.precision_skip.visible = precision_pending
	host.precision_skip.disabled = not can_act
	if hazard_pending and host.selected in host.Combat.Hazard.eligible(host.state):
		host.allocate_button.text = "Allocate Hazardous wound to " + host._model_role_label(host.selected)
	if precision_pending:
		host.allocate_button.text = "Use Precision on " + host._model_role_label(host.selected) if host.selected in host.Combat.Allocation.eligible(host.state) else "Confirm Precision"
	elif allocating and not hazard_pending:
		if host.state.pending_attack.current.phase == "order": host.allocate_button.text = "Confirm allocation group next"
		elif host.selected in host.Combat.Allocation.eligible(host.state):
			var current: Dictionary = host.state.pending_attack.current
			var cursor := int(current.get("cursor", 0))
			var steps: Array = current.get("steps", [])
			if cursor < steps.size() and steps[cursor].get("kind", "") == "devastating":
				host.allocate_button.text = "Allocate Devastating Wounds to " + host._model_role_label(host.selected)
			else: host.allocate_button.text = "Allocate attack to " + host._model_role_label(host.selected)
	host.allocate_button.disabled = host.allocation_submission_in_flight or not allocating or not can_act or not (host.Combat.Hazard.choice_error(host.state, host._local_player(), host.selected) if hazard_pending else host.Combat.Allocation.choice_error(host.state, host._local_player(), host.selected)).is_empty()
	if precision_pending and host.selected < 0: host.allocate_button.disabled = true
	if allocating:
		for control in [host.end_button, host.charge_button, host.begin_contact_button, host.tactical_focus_button, host.devout_push_button, host.begin_move_button, host.action_button, host.plan_begin, host.plan_confirm, host.coherency_button, host.escape_wound_button, host.abandon_move_button, host.finish_move_button, host.cancel_move_button, host.confirm_contact_button, host.cancel_contact_button]: control.disabled = true
	host._refresh_defense_steps(allocating, hazard_pending, eligible_recipient_models)
	host._refresh_action_groups()
	host._refresh_unit_choices()
	host._refresh_movement_choices()
	host._refresh_contact_elevation_options()
	host._refresh_contact_flow()
	host._refresh_defense_presentation(allocating, hazard_pending)
	host._sync_preview_facing_selection()
	host._refresh_facing_controls()
	if host.select_squad_button != null:
		var can_squad_select: bool = host.combat_enabled and host.state.get("phase", "") in ["movement", "deployment"] and host.state.get("pending_contact", {}).is_empty() and host.state.units.has(host.selected) and int(host.state.units[host.selected].get("owner", -1)) == host._local_player() and int(host.state.units[host.selected].get("wounds", 0)) > 0 and host.Combat.UnitActions.pending(host.state).is_empty() and host.Combat.Reanimation.pending(host.state).is_empty()
		var eligible_sq: Array[int] = []
		if can_squad_select:
			var sq := int(host.state.units[host.selected].get("squad", -1))
			can_squad_select = not bool(host.state.squads.get(sq, {}).get("moved", false)) or host.state.pending_move.get("squad", -1) == sq
			if can_squad_select:
				eligible_sq = host.BoardViewController.eligible_squad_models(host, sq)
				can_squad_select = eligible_sq.size() > 1
		host.select_squad_button.visible = can_squad_select
		if can_squad_select:
			var all_selected := active_batch.size() >= eligible_sq.size()
			host.select_squad_button.text = UiText.t("UI_SELECT_SINGLE_MODEL", "Select single model") if all_selected else UiText.t("UI_SELECT_WHOLE_SQUAD", "Select whole squad") + " (%d)" % eligible_sq.size()
			host.select_squad_button.disabled = not can_act
	host._refresh_choice_ownership()
	host._refresh_blockers_help()
	if host.combat_enabled and not host.end_button.disabled and host.end_button.text == "Advance phase":
		var destinations := {"start_turn": "Command", "movement": "Shooting", "shooting": "Charge", "charge": "Fight", "end_turn": "Next player"}
		host.end_button.text = "Continue to %s →" % destinations.get(str(host.state.phase), "next phase")
	host._refresh_first_session_guide()
	host._update_guides()
	host._refresh_match_result()
	host._keep_model_card_visible()
	if host.match_tabs.current_tab == 3: host.action_groups.phase.container.visible = false
	if host.combat_enabled and host.Combat.UnitActions.battle_actor(host.state) > 0:
		host.end_button.text = "Finish start-of-battle choices first"
		host.end_button.disabled = true
		host.end_button.tooltip_text = "Place any optional Teleport Homers, then choose Finish start-of-battle declarations in the Command panel."
	if host.combat_enabled and host.state.phase == "army_selection": host.status.visible = false
	if deploying: host.status.visible = false
	if host.combat_enabled and (host._has_pending_command() or host.placement_reason.visible): host.status.visible = false
	host._promote_primary_actions()
	PerfMetrics.scope_end(host, &"refresh_actions_controls", t_act)
	host.board_label_allocating = allocating
	var t_health := PerfMetrics.scope_begin(host, &"refresh_health_tags")
	host._refresh_health_tags()
	PerfMetrics.scope_end(host, &"refresh_health_tags", t_health)
	host.LayoutController.sync_lan_banner(host)
	host.call_deferred("_refresh_decision_camera")
	host._ui_refresh_depth -= 1
	PerfMetrics.scope_end(host, &"refresh_total", t_refresh)
	if host._ui_refresh_depth == 0:
		host._process_reaction_autopass()

static func _sync_status_banner(host) -> void:
	if not host.combat_enabled:
		host.status.visible = not host.status.text.strip_edges().is_empty()
		return
	var setup_actor := int(host.Combat.UnitActions.setup_actor(host.state))
	var last_attack_value: Variant = host.state.get("last_attack", {})
	var attack_rev := int(last_attack_value.get("completion_revision", -1)) if typeof(last_attack_value) == TYPE_DICTIONARY else -1
	var key := "%s|%d|%d|%d|%d" % [
		str(host.state.get("phase", "")),
		int(host.state.get("round", 0)),
		int(host.state.get("active", 0)),
		setup_actor,
		attack_rev
	]
	var prev_mode := str(host.status.get_meta("status_mode", host.mode))
	if prev_mode == str(host.mode) and host.status.has_meta("status_phase_key") and str(host.status.get_meta("status_phase_key", "")) != key:
		if host.status.text != "State synchronized with host.":
			host.status.text = ""
	host.status.set_meta("status_mode", str(host.mode))
	host.status.set_meta("status_phase_key", key)
	host.status.visible = not host.status.text.strip_edges().is_empty()