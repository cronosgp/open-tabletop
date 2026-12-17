extends RefCounted
## `receive_state` extracted from main.gd; the host owns controls and state.

static func receive(host, snapshot: Dictionary) -> void:
	if host.mode != "client": return
	var pending_state_error: Variant = host.Combat.MatchActor.pending_state_error(snapshot)
	if not pending_state_error.is_empty():
		host._offline("The host sent an invalid pending decision state.")
		return
	var expected: Dictionary = host.state
	var is_spectator: bool = (host.network_extensions != null and host.network_extensions.spectator_mode) or (host.m11_session != null and host.m11_session.spectator_requested)
	var setup_digest := JSON.stringify(snapshot.get("saved_army_setup", {})).sha256_text()
	if is_spectator and snapshot.has("saved_army_setup"):
		host.saved_army_mode = true
		host.combat_enabled = true
		expected = host.PreparedTraining.from_setup(snapshot.saved_army_setup)
		if expected.has("error"):
			host._offline("The received list configuration is incompatible with the local data pack.")
			return
	elif is_spectator and not snapshot.has("saved_army_setup") and str(snapshot.get("phase", "")) == "army_selection":
		host.saved_army_mode = true
		host.combat_enabled = true
		expected = snapshot
	elif host.saved_army_mode and snapshot.has("saved_army_setup") and (setup_digest != host.validated_saved_setup or snapshot.get("pack_hash") != host.state.get("pack_hash")):
		if snapshot.saved_army_setup.get("options", {}).get("checked_rosters", false) != host.checked_rosters:
			host._offline("Players have different roster-validation settings.")
			return
		if snapshot.saved_army_setup.get("options", {}).get("official_mission", false) != host.official_mission:
			host._offline("Players have different mission settings.")
			return
		if host.official_mission:
			var host_primary_ids: Variant = snapshot.saved_army_setup.get("options", {}).get("primary_missions", {})
			if not host_primary_ids is Dictionary:
				host._offline("The host sent invalid per-player primary mission settings.")
				return
			for owner in [1, 2]:
				var host_primary: Variant = str(host_primary_ids.get(owner, host_primary_ids.get(str(owner), "battlefield-dominance")))
				if host_primary != host._selected_official_primary_mission(owner):
					host._offline("Players have different primary mission choices.")
					return
		if host.official_mission and str(snapshot.saved_army_setup.get("options", {}).get("secondary_pair", host.Combat.Mission.DEFAULT_SECONDARY_PAIR)) != host._selected_official_secondary_pair():
			host._offline("Players have different fixed secondary pair settings.")
			return
		if host.official_mission:
			var remote_m8: Dictionary = host.MainScreenFlow.selected_official_m8_options(host)
			var remote_opts: Dictionary = snapshot.saved_army_setup.get("options", {})
			if str(remote_opts.get("secondary_mode", "fixed")) != str(remote_m8.get("secondary_mode", "fixed")):
				host._offline("Players have different secondary mission mode settings.")
				return
			if str(remote_opts.get("mission_twist", "none")) != str(remote_m8.get("mission_twist", "none")):
				host._offline("Players have different Mission Twist settings.")
				return
			if bool(remote_opts.get("underdog_bonus", false)) != bool(remote_m8.get("underdog_bonus", false)):
				host._offline("Players have different Underdog bonus settings.")
				return
		if snapshot.saved_army_setup.get("options", {}).get("unit_abilities", false) != host.unit_abilities:
			host._offline("Players have different current unit ability settings.")
			return
		if snapshot.saved_army_setup.get("options", {}).get("awakened_dynasty", false) != host.awakened_dynasty:
			host._offline("Players have different Awakened Dynasty settings.")
			return
		if snapshot.saved_army_setup.get("options", {}).get("combat_doctrines", false) != host.combat_doctrines:
			host._offline("Players have different Combat Doctrines settings.")
			return
		var remote_detachments: Dictionary = snapshot.saved_army_setup.get("options", {}).get("marine_detachments", {1: snapshot.saved_army_setup.get("options", {}).get("marine_detachment", "gladius" if host.combat_doctrines else "none"), 2: snapshot.saved_army_setup.get("options", {}).get("marine_detachment", "gladius" if host.combat_doctrines else "none")})
		var local_detachments: Dictionary = host._selected_marine_detachments() if host.combat_doctrines else {1: "none", 2: "none"}
		if not host._marine_detachment_assignments_equal(remote_detachments, local_detachments):
			host._offline("Players have different Space Marine detachment selections.")
			return
		var remote_chapters: Dictionary = snapshot.saved_army_setup.get("options", {}).get("marine_chapters", {1: "", 2: ""})
		var local_chapters: Dictionary = host._selected_marine_chapters()
		if not host._marine_chapter_assignments_equal(remote_chapters, local_chapters):
			host._offline("Players have different Space Marine Chapter selections.")
			return
		if snapshot.saved_army_setup.get("options", {}).get("reanimation_protocols", false) != host.reanimation_protocols:
			host._offline("Players have different Reanimation Protocols settings.")
			return
		if snapshot.saved_army_setup.get("options", {}).get("oath_of_moment", false) != host.oath_of_moment:
			host._offline("Players have different Oath of Moment settings.")
			return
		if snapshot.saved_army_setup.get("options", {}).get("hail_of_bolts", false) != host.hail_of_bolts:
			host._offline("Players have different Hail of Bolts settings.")
			return
		if snapshot.saved_army_setup.get("options", {}).get("implacable_eradication", false) != host.implacable_eradication:
			host._offline("Players have different Implacable Eradication settings.")
			return
		if snapshot.saved_army_setup.get("options", {}).get("objective_secured", false) != host.objective_secured:
			host._offline("Players have different Objective Secured settings.")
			return
		if snapshot.saved_army_setup.get("options", {}).get("count_rerolls", false) != host.count_rerolls:
			host._offline("Players have different attack-count re-roll settings.")
			return
		if snapshot.saved_army_setup.get("options", {}).get("escape_rerolls", false) != host.escape_rerolls:
			host._offline("Players have different Desperate Escape re-roll settings.")
			return
		if snapshot.saved_army_setup.get("options", {}).get("hazard_rerolls", false) != host.hazard_rerolls:
			host._offline("Players have different Hazardous re-roll settings.")
			return
		if snapshot.saved_army_setup.get("options", {}).get("damage_rerolls", false) != host.damage_rerolls:
			host._offline("Players have different damage re-roll settings.")
			return
		if snapshot.saved_army_setup.get("options", {}).get("save_rerolls", false) != host.save_rerolls:
			host._offline("Players have different save re-roll settings.")
			return
		if snapshot.saved_army_setup.get("options", {}).get("attack_rerolls", false) != host.attack_rerolls:
			host._offline("Players have different attack re-roll settings.")
			return
		if snapshot.saved_army_setup.get("options", {}).get("movement_rerolls", false) != host.movement_rerolls:
			host._offline("The received Command Re-roll option differs from the selected settings.")
			return
		if snapshot.saved_army_setup.get("options", {}).get("core_stratagems", false) != host.core_stratagems:
			host._offline("The received stratagem option differs from the selected settings. Choose the same option as the host.")
			return
		var remote_layout := str(snapshot.saved_army_setup.get("options", {}).get("terrain_layout", ""))
		if host.Combat.Terrain.is_custom_layout_id(remote_layout) and snapshot.saved_army_setup.get("options", {}).get("custom_battlefield", {}).is_empty():
			host._offline("The host sent an incomplete custom battlefield configuration.")
			return
		expected = host.PreparedTraining.from_setup(snapshot.saved_army_setup)
		if expected.has("error"):
			host._offline("The received list configuration is incompatible with the local data pack.")
			return
		if not host.submitted_army.is_empty():
			if host._selection_digest(expected.saved_army_setup.armies[2]) != host._selection_digest(host.submitted_army):
				host._offline("The host changed its army selection; connection closed.")
				return
			var expected_declarations: Variant = expected.saved_army_setup.get("options", {}).get("army_declarations", {})
			var expected_guest_declaration: Variant = expected_declarations.get(2, expected_declarations.get("2", {})) if expected_declarations is Dictionary else null
			if not expected_guest_declaration is Dictionary or expected_guest_declaration != host.submitted_army_declaration:
				host._offline("The host's saved Warlord or Leader assignments do not match your submitted army profile.")
				return
	if snapshot.get("pack") != expected.get("pack") or snapshot.get("pack_hash") != expected.get("pack_hash"):
		host._offline("Incompatible rules pack.")
		return
	var replace_pieces: bool = snapshot.get("pack_hash") != host.state.get("pack_hash")
	if host.saved_army_mode and snapshot.has("saved_army_setup"): host.validated_saved_setup = setup_digest
	if host.awaiting_initial_authoritative_snapshot:
		# The first host snapshot is a baseline; its recorded attack is not a new impact.
		host.attack_feedback.reset()
		host.combat_tray.reset()
		host._finish_casualty_feedback()
		host._clear_board_feedback()
		host.board_presentation_state.clear()
		host.awaiting_initial_authoritative_snapshot = false
	host.state = snapshot
	if host.reconnect_coordinator != null:
		host.reconnect_coordinator.mark_snapshot_received(host.submitted_army, host.submitted_army_declaration)
	if replace_pieces: host._spawn_pieces()
	host.status.text = "State synchronized with host."
	host._refresh()
	if host.history_panel.is_visible_in_tree(): host._history_page(-1)
