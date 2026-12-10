extends RefCounted
## `_load_match` extracted from main.gd; the host owns controls and state.

static func load(host, as_host: bool = false, validate_only: bool = false, saved_override: Dictionary = {}) -> void:
	host.resume_compatible = false
	host.resume_succeeded = false
	if host.mode != "local":
		host.status.text = "Disconnect from the LAN session before resuming a saved match."
		return
	var saved: Variant = saved_override if not saved_override.is_empty() else host.MatchSave.read(host.match_save_path)
	if saved.has("error"):
		host.status.text = saved.error
		return
	var recovered_from_backup := bool(saved.get("recovered_from_backup", false))
	var pending_state_error: Variant = host.Combat.MatchActor.pending_state_error(saved.state)
	if not pending_state_error.is_empty():
		host._report_structural_match_load_failure(saved, saved_override, as_host, validate_only, "The saved match contains an invalid pending decision state.")
		return
	var config: Dictionary = saved.config
	var current: Variant = host._save_config()
	for key in config:
		if current.has(key) and typeof(config[key]) != typeof(current[key]):
			host._report_structural_match_load_failure(saved, saved_override, as_host, validate_only, "The saved match configuration contains invalid data.")
			return
	for section_key in ["mission", "terrain", "combat_doctrines", "match_manifest", "roster_validation", "stratagems", "oath_of_moment", "hail_of_bolts", "implacable_eradication", "objective_secured", "reanimation_protocols", "unit_abilities", "awakened_dynasty", "saved_army_setup", "squads", "units"]:
		if saved.state.has(section_key) and not saved.state[section_key] is Dictionary:
			host._report_structural_match_load_failure(saved, saved_override, as_host, validate_only, "The saved state section '%s' is invalid." % str(section_key))
			return
	if bool(config.get("saved_army_mode", false)):
		var saved_setup: Variant = saved.state.get("saved_army_setup", null)
		if not saved_setup is Dictionary or saved_setup.size() != 3 or saved_setup.get("schema_version") != 1 or not saved_setup.get("options") is Dictionary or not saved_setup.get("armies") is Dictionary:
			host._report_structural_match_load_failure(saved, saved_override, as_host, validate_only, "The saved army setup is incomplete or malformed.")
			return
	if saved.has("presentation"):
		if not host.MatchSave.valid_presentation(saved.presentation):
			host._report_structural_match_load_failure(saved, saved_override, as_host, validate_only, "The local miniature appearance snapshot is invalid.")
			return
		if not bool(config.get("saved_army_mode", false)) and not saved.presentation.get("visual_armies", {}).is_empty():
			host._report_structural_match_load_failure(saved, saved_override, as_host, validate_only, "A local miniature appearance snapshot requires a saved-army match.")
			return
		var presentation_armies: Dictionary = saved.presentation.get("visual_armies", {})
		var saved_armies: Dictionary = saved.state.get("saved_army_setup", {}).get("armies", {})
		for owner: int in presentation_armies:
			if not host._visual_snapshot_matches_selection(presentation_armies[owner], saved_armies.get(owner, saved_armies.get(str(owner), {}))):
				host._report_structural_match_load_failure(saved, saved_override, as_host, validate_only, "The local miniature appearance does not match this match's frozen army selection.")
				return
	for field_spec in [
		{"section": "mission", "field": "primary_ids"},
		{"section": "combat_doctrines", "field": "detachments"},
		{"section": "match_manifest", "field": "marine_detachments"},
		{"section": "match_manifest", "field": "marine_chapter_selections"},
		{"section": "match_manifest", "field": "marine_chapters"},
	]:
		var section: Variant = saved.state.get(str(field_spec.section), {})
		if section is Dictionary and section.has(str(field_spec.field)) and not section[str(field_spec.field)] is Dictionary:
			host._report_structural_match_load_failure(saved, saved_override, as_host, validate_only, "The saved state field '%s.%s' is invalid." % [str(field_spec.section), str(field_spec.field)])
			return
	var attack_draft_error: Variant = host._saved_attack_draft_structure_error(saved.attack_draft, saved.state)
	if not attack_draft_error.is_empty():
		host._report_structural_match_load_failure(saved, saved_override, as_host, validate_only, attack_draft_error)
		return
	# Older saves predate the opt-in rule; their public host.state and hashes stay intact.
	if not config.has("core_stratagems"): config.core_stratagems = false
	if not config.has("checked_rosters"): config.checked_rosters = false
	if config.checked_rosters != host.Combat.RosterValidation.enabled(saved.state):
		host.status.text = "The saved-roster option or legacy price snapshot does not match the save."
		return
	if not config.has("official_mission"): config.official_mission = false
	if not config.has("official_primary_mission"): config.official_primary_mission = str(saved.state.get("mission", {}).get("primary_id", "battlefield-dominance"))
	if not config.has("official_primary_missions"):
		var stored_primaries: Variant = saved.state.get("mission", {}).get("primary_ids", {})
		config.official_primary_missions = stored_primaries.duplicate(true) if stored_primaries is Dictionary and not stored_primaries.is_empty() else {1: str(config.official_primary_mission), 2: str(config.official_primary_mission)}
	if not config.has("official_primary_overrides"):
		var stored_overrides: Variant = saved.state.get("mission", {}).get("primary_overrides", {1: true, 2: true})
		config.official_primary_overrides = stored_overrides.duplicate(true) if stored_overrides is Dictionary else {1: true, 2: true}
	if not config.has("official_secondary_pair"): config.official_secondary_pair = str(saved.state.get("mission", {}).get("secondary_pair_id", host.Combat.Mission.DEFAULT_SECONDARY_PAIR))
	if not config.has("official_terrain_layout"):
		config.official_terrain_layout = str(saved.state.get("mission", {}).get("terrain_layout", host.Combat.Mission.DEFAULT_TERRAIN_LAYOUT))
	var saved_terrain_id: Variant = str(saved.state.get("terrain", {}).get("id", host.Combat.Terrain.DEFAULT_LAYOUT))
	if config.official_mission:
		var layout_id := str(config.official_terrain_layout)
		var layout_supported: bool = host.Combat.Terrain.is_event_layout(layout_id) or host.Combat.Terrain.is_custom_layout_id(layout_id)
		if not layout_supported or layout_id != str(saved.state.get("mission", {}).get("terrain_layout", host.Combat.Mission.DEFAULT_TERRAIN_LAYOUT)) or layout_id != saved_terrain_id:
			host.status.text = "The selected 11th-edition terrain layout does not match the save."
			return
	if config.official_mission != host.Combat.Mission.enabled(saved.state):
		host.status.text = "The selected mission option does not match the save."
		return
	if config.official_mission:
		var saved_primaries: Variant = host.Combat.Mission.primary_assignments(saved.state)
		var configured_primaries: Variant = config.get("official_primary_missions", {})
		if not configured_primaries is Dictionary:
			host.status.text = "The saved primary mission choices are invalid."
			return
		for owner in [1, 2]:
			var selected_primary := str(configured_primaries.get(owner, configured_primaries.get(str(owner), config.get("official_primary_mission", "battlefield-dominance"))))
			if not host.Combat.Mission.PRIMARY_MISSIONS.has(selected_primary) or selected_primary != str(saved_primaries[owner]):
				host.status.text = "The selected primary mission for Player %d does not match the save." % owner
				return
		var saved_primary_overrides: Dictionary = saved.state.get("mission", {}).get("primary_overrides", {1: true, 2: true})
		var configured_primary_overrides: Variant = config.get("official_primary_overrides", {1: true, 2: true})
		if not configured_primary_overrides is Dictionary:
			host.status.text = "The saved primary selection modes are invalid."
			return
		for owner in [1, 2]:
			var configured_override: Variant = configured_primary_overrides.get(owner, configured_primary_overrides.get(str(owner), true))
			var saved_primary_override: Variant = saved_primary_overrides.get(owner, saved_primary_overrides.get(str(owner), true))
			if typeof(configured_override) != TYPE_BOOL or typeof(saved_primary_override) != TYPE_BOOL or bool(configured_override) != bool(saved_primary_override):
				host.status.text = "The primary selection mode for Player %d does not match the save." % owner
				return
		var saved_force_dispositions: Variant = host.Combat.Mission.force_disposition_assignments(saved.state)
		if not saved_force_dispositions.is_empty():
			var configured_force_dispositions: Variant = config.get("official_force_dispositions", {})
			if not configured_force_dispositions is Dictionary:
				host.status.text = "The saved Force Disposition choices are invalid."
				return
			for owner in [1, 2]:
				var configured_disposition := str(configured_force_dispositions.get(owner, configured_force_dispositions.get(str(owner), "")))
				if configured_disposition != str(saved_force_dispositions.get(owner, saved_force_dispositions.get(str(owner), ""))):
					host.status.text = "The Force Disposition selection for Player %d does not match the save." % owner
					return
	if config.official_mission:
		var saved_pair: String = str(host.Combat.Mission.secondary_pair_id(saved.state))
		var configured_pair := str(config.official_secondary_pair)
		var is_tactical_saved := str(host.Combat.Mission.secondary_mode(saved.state)) == "tactical"
		var pair_valid: bool = is_tactical_saved or bool(host.Combat.Mission.SECONDARY_PAIRS.has(configured_pair)) or configured_pair.begins_with(str(host.Combat.Mission.MissionDeck.CUSTOM_PAIR_PREFIX))
		if not pair_valid or (not is_tactical_saved and configured_pair != saved_pair):
			host.status.text = "The selected secondary mission configuration does not match the save."
			return
	if not config.has("unit_abilities"): config.unit_abilities = false
	if config.unit_abilities != host.Combat.UnitAbilities.enabled(saved.state):
		host.status.text = "The unit abilities option does not match the save."
		return
	if not config.has("awakened_dynasty"): config.awakened_dynasty = false
	if config.awakened_dynasty != host.Combat.Awakened.enabled(saved.state):
		host.status.text = "The Awakened Dynasty option does not match the save."
		return
	if not config.has("combat_doctrines"): config.combat_doctrines = false
	if config.combat_doctrines != host.Combat.Doctrines.enabled(saved.state):
		host.status.text = "The Combat Doctrines option does not match the save."
		return
	if not config.has("marine_detachment"):
		config.marine_detachment = str(saved.state.get("combat_doctrines", {}).get("detachment", "gladius" if config.combat_doctrines else "none"))
	# Compare the saved declaration, not only the detachment effects active for Marine owners.
	var saved_detachments: Dictionary = saved.state.get("match_manifest", {}).get("marine_detachments", {})
	if saved_detachments.is_empty(): saved_detachments = saved.state.get("combat_doctrines", {}).get("detachments", {})
	if saved_detachments.is_empty():
		var legacy_detachment := str(saved.state.get("combat_doctrines", {}).get("detachment", "gladius" if config.combat_doctrines else "none"))
		saved_detachments = {1: legacy_detachment, 2: legacy_detachment}
	if not config.has("marine_detachments"): config.marine_detachments = saved_detachments.duplicate(true)
	if not host._marine_detachment_assignments_equal(config.marine_detachments, saved_detachments):
		host.status.text = "The per-player Space Marine detachment selections do not match the save."
		return
	var saved_manifest: Dictionary = saved.state.get("match_manifest", {})
	var has_saved_chapter_context: bool = saved_manifest.has("marine_chapters") and str(saved_manifest.get("marine_chapter_rules", "")) == host.ChapterRules.ID
	var saved_chapters: Dictionary = saved_manifest.get("marine_chapter_selections", saved_manifest.get("marine_chapters", {1: "", 2: ""}))
	if not config.has("marine_chapters"): config.marine_chapters = saved_chapters.duplicate(true)
	if not config.marine_chapters is Dictionary:
		host.status.text = "The saved per-player Chapter selections are invalid."
		return
	if has_saved_chapter_context:
		if not host._marine_chapter_assignments_equal(config.marine_chapters, saved_chapters):
			host.status.text = "The per-player Chapter selections do not match the save."
			return
	elif not host._marine_chapter_assignments_equal(config.marine_chapters, {1: "", 2: ""}):
		host.status.text = "The saved match does not contain the selected Chapter context."
		return
	if config.marine_detachment != str(saved.state.get("combat_doctrines", {}).get("detachment", "gladius" if config.combat_doctrines else "none")) and not str(saved.state.get("combat_doctrines", {}).get("detachment", "")).is_empty():
		host.status.text = "The Space Marine detachment selection does not match the save."
		return
	if not config.has("reanimation_protocols"): config.reanimation_protocols = false
	if config.reanimation_protocols != host.Combat.Reanimation.enabled(saved.state):
		host.status.text = "The Reanimation Protocols option does not match the save."
		return
	if not config.has("oath_of_moment"): config.oath_of_moment = false
	if config.oath_of_moment != (saved.state.get("oath_of_moment", {}).get("implementation", "") == host.Combat.OathOfMoment.ID):
		host.status.text = "The Oath of Moment option does not match the save."
		return
	if not config.has("hail_of_bolts"): config.hail_of_bolts = false
	if config.hail_of_bolts != (saved.state.get("hail_of_bolts", {}).get("implementation", "") == host.Combat.HailOfBolts.ID):
		host.status.text = "The Hail of Bolts option does not match the save."
		return
	if not config.has("implacable_eradication"): config.implacable_eradication = false
	if config.implacable_eradication != (saved.state.get("implacable_eradication", {}).get("implementation", "") == host.Combat.ImplacableEradication.ID):
		host.status.text = "The Implacable Eradication option does not match the save."
		return
	if not config.has("objective_secured"): config.objective_secured = false
	if config.objective_secured != (saved.state.get("objective_secured", {}).get("implementation", "") == host.Combat.ObjectiveSecured.ID):
		host.status.text = "The Objective Secured option does not match the save."
		return
	if not config.has("count_rerolls"): config.count_rerolls = false
	if config.count_rerolls != saved.state.get("stratagems", {}).get("count_rerolls", false):
		host.status.text = "The attack-count re-roll setting does not match the save."
		return
	if not config.has("escape_rerolls"): config.escape_rerolls = false
	if config.escape_rerolls != saved.state.get("stratagems", {}).get("escape_rerolls", false):
		host.status.text = "The Desperate Escape re-roll setting does not match the save."
		return
	if not config.has("hazard_rerolls"): config.hazard_rerolls = false
	if config.hazard_rerolls != saved.state.get("stratagems", {}).get("hazard_rerolls", false):
		host.status.text = "The Hazardous re-roll setting does not match the save."
		return
	if not config.has("damage_rerolls"): config.damage_rerolls = false
	if config.damage_rerolls != saved.state.get("stratagems", {}).get("damage_rerolls", false):
		host.status.text = "The damage re-roll setting does not match the save."
		return
	if not config.has("save_rerolls"): config.save_rerolls = false
	if config.save_rerolls != saved.state.get("stratagems", {}).get("save_rerolls", false):
		host.status.text = "The save re-roll setting does not match the save."
		return
	if not config.has("attack_rerolls"): config.attack_rerolls = false
	if config.attack_rerolls != saved.state.get("stratagems", {}).get("attack_rerolls", false):
		host.status.text = "The attack re-roll setting does not match the save."
		return
	if not config.has("movement_rerolls"): config.movement_rerolls = false
	if config.get("movement_rerolls") != saved.state.get("stratagems", {}).get("movement_rerolls", false):
		host.status.text = "The Command Re-roll setting does not match the save."
		return
	if config.get("core_stratagems") != saved.state.has("stratagems"):
		host.status.text = "The saved options do not match the current configuration."
		return
	var restored_session: Variant = saved.get("session", {})
	if not restored_session is Dictionary or (not restored_session.is_empty() and not host.MatchSession.valid_host_session(restored_session)):
		host._report_structural_match_load_failure(saved, saved_override, as_host, validate_only, "The saved seat reservation is invalid.")
		return
	if config.keys().size() != current.keys().size():
		host.status.text = "The match configuration is incompatible."
		return
	for key in current:
		if not config.has(key) or typeof(config[key]) != typeof(current[key]):
			host.status.text = "The match configuration is invalid."
			return
	var initial: Dictionary
	if config.saved_army_mode:
		initial = host.PreparedTraining.from_setup(saved.state.get("saved_army_setup", {}))
	elif config.prepared_match:
		var restore_options: Variant = host._prepared_options_for_restore(config, saved.state)
		initial = host.PreparedTraining.initial_state(restore_options)
	elif config.allocation_practice:
		initial = host.TestBattlefield.apply(host.AllocationPractice.initial_state(config.damage_rerolls, config.count_rerolls))
	elif config.combat_enabled:
		initial = host.TestBattlefield.apply(host.Combat.initial_state(config.terrain_layout, config.mission_id, config.squads_per_side, config.manual_allocation, config.varied_equipment))
	else:
		initial = host.Rules.initial_state()
	if initial.is_empty() or initial.has("error") or initial.get("pack") != saved.state.get("pack") or initial.get("pack_hash") != saved.state.get("pack_hash"):
		host.status.text = "The saved match requires a different rules version or local data pack."
		return
	for key in initial:
		if not saved.state.has(key) or typeof(initial[key]) != typeof(saved.state[key]):
			host._report_structural_match_load_failure(saved, saved_override, as_host, validate_only, "The saved state is incomplete or incompatible.")
			return
	if not saved.get("journal", {}) is Dictionary:
		host._report_structural_match_load_failure(saved, saved_override, as_host, validate_only, "The history reference is invalid.")
		return
	var restored_journal = host.MatchJournal.new()
	restored_journal.storage_directory = host.match_journal_directory
	var history_error: String = restored_journal.restore(saved.get("journal", {}), saved.state)
	if not history_error.is_empty():
		host._report_structural_match_load_failure(saved, saved_override, as_host, validate_only, history_error)
		return
	host.resume_compatible = true
	if validate_only:
		host.status.text = "Saved match is compatible."
		if recovered_from_backup: host.status.text += " Compatibility was checked against the previous backup because the primary save could not be used."
		return
	var presentation_error: Variant = host._restore_local_visual_presentation(saved)
	if not presentation_error.is_empty():
		host._report_structural_match_load_failure(saved, saved_override, as_host, validate_only, presentation_error)
		return
	if as_host:
		var port: int = host._selected_lan_port()
		var transport_error: String = host.session_transport.start_host(port, 1 + int(host.MatchSession.MAX_SPECTATORS))
		if not transport_error.is_empty():
			host.status.text = transport_error
			return
		if host.m11_session != null:
			host.m11_session.on_host_started(host, port)
	for key in config:
		if key in ["official_force_dispositions", "official_primary_overrides"]: continue
		host.set(key, config[key])
	host.stratagem_choice.button_pressed = host.core_stratagems
	host.reroll_choice.button_pressed = host.movement_rerolls
	host.attack_reroll_choice.button_pressed = host.attack_rerolls
	host.save_reroll_choice.button_pressed = host.save_rerolls
	host.damage_reroll_choice.button_pressed = host.damage_rerolls
	host.hazard_reroll_choice.button_pressed = host.hazard_rerolls
	host.escape_reroll_choice.button_pressed = host.escape_rerolls
	host.count_reroll_choice.button_pressed = host.count_rerolls
	host.objective_secured_choice.button_pressed = host.objective_secured
	host.implacable_eradication_choice.button_pressed = host.implacable_eradication
	host.hail_of_bolts_choice.button_pressed = host.hail_of_bolts
	host.oath_of_moment_choice.button_pressed = host.oath_of_moment
	host.reanimation_protocols_choice.button_pressed = host.reanimation_protocols
	host.combat_doctrines_choice.button_pressed = host.combat_doctrines
	host.marine_detachment = str(host.marine_detachments.get(1, host.marine_detachments.get("1", host.marine_detachment)))
	host.marine_detachment_p2 = str(host.marine_detachments.get(2, host.marine_detachments.get("2", host.marine_detachment_p2)))
	host._select_marine_detachment(host.marine_detachment_choice, host.marine_detachment)
	host._select_marine_detachment(host.marine_detachment_choice_p2, host.marine_detachment_p2)
	host.marine_chapters = host.ChapterRules.normalize_assignments(config.marine_chapters)
	host._select_marine_chapter(host.marine_chapter_choice_p1, str(host.marine_chapters[1]))
	host._select_marine_chapter(host.marine_chapter_choice_p2, str(host.marine_chapters[2]))
	host.checked_rosters_choice.set_pressed_no_signal(host.checked_rosters)
	host.official_mission_choice.set_pressed_no_signal(host.official_mission)
	var configured_force_dispositions: Variant = config.get("official_force_dispositions", {1: "take-and-hold", 2: "take-and-hold"})
	var loaded_force_dispositions: Dictionary = {}
	if configured_force_dispositions is Dictionary: loaded_force_dispositions = configured_force_dispositions.duplicate(true)
	host._select_official_force_dispositions(loaded_force_dispositions)
	host._select_official_primary_missions(config.get("official_primary_missions", {1: str(config.official_primary_mission), 2: str(config.official_primary_mission)}))
	host._select_official_primary_overrides(config.get("official_primary_overrides", {1: true, 2: true}))
	host._apply_official_primary_matchup_defaults()
	host._select_official_secondary_pair(str(config.official_secondary_pair))
	var m8_restore: Dictionary = {
		"secondary_mode": str(host.Combat.Mission.secondary_mode(saved.state)),
		"mission_twist": str(host.Combat.Mission.MissionTwists.active_twist(saved.state)),
		"underdog_bonus": bool(host.Combat.Mission.MissionTwists.underdog_enabled(saved.state)),
		"simultaneous_sealed_disposition": bool(saved.state.get("mission", {}).get("simultaneous_sealed_disposition", false)),
	}
	var saved_opts: Dictionary = saved.state.get("saved_army_setup", {}).get("options", {})
	if saved_opts.has("tactical_deck_seed"): m8_restore["tactical_deck_seed"] = int(saved_opts.tactical_deck_seed)
	if saved_opts.has("secondary_cards"): m8_restore["secondary_cards"] = saved_opts.secondary_cards
	host.MainScreenFlow.apply_official_m8_options(host, m8_restore)
	host._select_official_terrain_layout(str(config.official_terrain_layout))
	host._refresh_official_layout_controls()
	host.unit_abilities_choice.set_pressed_no_signal(host.unit_abilities)
	host.awakened_dynasty_choice.button_pressed = host.awakened_dynasty
	host.state = saved.state
	host.local_handoff_last_owner = 0
	if host.local_player_handoff != null: host.local_player_handoff.hide()
	# Seed presentation from the restored snapshot without replaying its old attack effects.
	host.attack_feedback.reset()
	host.combat_tray.reset()
	host.guided_first_session = host.TrainingRoster.Tactical.matches(host.state)
	host.journal = restored_journal
	host.autosave_error = ""
	host.match_session.start_host(restored_session)
	host.rng.state = saved.rng_state
	host.attack_draft = saved.attack_draft
	host.selected = -1
	host.pending_armies = {}
	host.pending_army_declarations = {}
	host.submitted_army = {}
	host.submitted_army_declaration = {}
	host.validated_saved_setup = ""
	if as_host:
		host.mode = "host"
	host._spawn_pieces()
	host._refresh()
	host.status.text = "Match resumed; waiting for player 2 on LAN." if as_host else "Match resumed with decisions and dice preserved."
	if host.history_panel.is_visible_in_tree(): host._history_page(-1)
	if as_host and not host.host_session.token.is_empty(): host.status.text += " The original guest's seat stays reserved."
	if recovered_from_backup: host.status.text += " Restored from the previous backup because the primary save could not be used."
	host.resume_succeeded = true
	if not as_host:
		if host.recovery_offer.has("pid") and int(host.recovery_offer.get("slot", 0)) == host.active_save_slot:
			host.MatchRecovery.dismiss(int(host.recovery_offer.pid))
			host.recovery_offer = {}
			host.main_menu.set_recovery_notice("")
		host.MatchRecovery.mark(host.active_save_slot, host.journal.id, int(host.state.revision))
