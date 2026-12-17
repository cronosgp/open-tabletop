extends RefCounted
## `_review_saved_armies` extracted from main.gd; the host owns controls and state.
const DetachmentCatalog = preload("res://scripts/edition_11/detachment_catalog.gd")
const FactionRegistry = preload("res://scripts/edition_11/faction_registry.gd")

static func _select_picker_by_metadata(picker: OptionButton, value: String) -> bool:
	if picker == null or value.is_empty():
		return false
	for index in range(picker.item_count):
		if str(picker.get_item_metadata(index)).strip_edges().to_upper() == value.strip_edges().to_upper():
			picker.select(index)
			return true
	return false

static func sync_marine_detachment_picker(host, owner: int, army: Dictionary) -> void:
	if str(army.get("faction", "")) != "Space Marines":
		return
	var det_picker: OptionButton = host.marine_detachment_choice if owner == 1 else host.marine_detachment_choice_p2
	_select_picker_by_metadata(det_picker, str(army.get("preset_detachment_id", "")))
	var chapter_picker: OptionButton = host.marine_chapter_choice_p1 if owner == 1 else host.marine_chapter_choice_p2
	var chapter_slug := str(army.get("preset_chapter_id", ""))
	if chapter_picker != null and army.has("preset_formation_id"):
		# Built-in presets always re-apply their canonical chapter context
		# (including clearing a stale one for generic rosters). User lists
		# keep their manual chapter choice untouched.
		if chapter_slug.is_empty():
			chapter_picker.select(0)
		else:
			_select_picker_by_metadata(chapter_picker, chapter_slug.replace("-", " "))

## Re-applies a picked built-in formation's canonical detachment (and Marine
## Chapter) to the lobby pickers. Called after a picker selection is set
## programmatically (classic battles/formations) and from the refresh path.
static func sync_preset_detachment(host, owner: int) -> void:
	var army: Dictionary = host._picked_army(owner)
	if army.is_empty():
		return
	if str(army.get("faction", "")) == "Space Marines":
		sync_marine_detachment_picker(host, owner, army)
		return
	refresh_faction_detachment_pickers(host)

static func refresh_faction_detachment_pickers(host) -> void:
	for owner: int in [1, 2]:
		var picker: Variant = host.faction_detachment_pickers.get(owner, null)
		if picker == null: continue
		var army: Dictionary = host._picked_army(owner)
		var faction := str(army.get("faction", ""))
		if faction == "Space Marines":
			sync_marine_detachment_picker(host, owner, army)
		var preset_detachment_id := str(army.get("preset_detachment_id", ""))
		var supported: Array = DetachmentCatalog.supported_for_faction(faction) if faction != "Space Marines" and not faction.is_empty() else []
		if supported.size() <= 1:
			picker.visible = false
			picker.clear()
			continue
		var prior_id := str(picker.get_item_metadata(picker.selected)) if picker.selected >= 0 else ""
		picker.clear()
		var selected_index := 0
		for item: Dictionary in supported:
			var det_id := str(item.get("id", ""))
			picker.add_item("%s (%d DP)" % [str(item.get("name", det_id)), int(item.get("dp", 1))])
			var idx: int = picker.item_count - 1
			picker.set_item_metadata(idx, det_id)
			if not preset_detachment_id.is_empty() and det_id == preset_detachment_id: selected_index = idx
			elif det_id == prior_id: selected_index = idx
		picker.select(selected_index)
		picker.visible = true

static func selected_faction_detachment_options(host) -> Dictionary:
	var out := {}
	var multi := {}
	for owner: int in [1, 2]:
		var army: Dictionary = host._picked_army(owner)
		var faction := str(army.get("faction", ""))
		var picker: Variant = host.faction_detachment_pickers.get(owner, null)
		var primary := ""
		if picker != null and picker.visible and picker.selected >= 0:
			primary = str(picker.get_item_metadata(picker.selected))
			var opt_key := FactionRegistry.detachment_option_key(faction)
			if not opt_key.is_empty():
				out[opt_key] = primary
		var raw_dets: Variant = army.get("detachments", army.get("preset_detachment_ids", []))
		if raw_dets is Array:
			var ids: Array[String] = []
			if not primary.is_empty():
				ids.append(primary)
			for item: Variant in raw_dets:
				var d := str(item).strip_edges()
				if not d.is_empty() and d != "none" and d not in ids:
					ids.append(d)
			if ids.size() > 1:
				multi[owner] = ids
	if not multi.is_empty():
		out["detachments"] = multi
	return out

static func review_saved_armies(host) -> void:
	if host.saved_army_review == null: return
	refresh_faction_detachment_pickers(host)
	for owner: int in host.saved_army_model_status:
		var selection: Dictionary = host.saved_army_pickers[owner].get_selected_metadata() if host.saved_army_pickers[owner].selected >= 0 else {}
		var definitions := {}
		for entry: Dictionary in selection.get("entries", []): definitions[str(entry.get("unit_id", ""))] = true
		var linked := 0
		for definition: String in definitions:
			if host.model_imports.mappings.has(definition): linked += 1
		if not definitions.is_empty():
			var looks: Variant = host._saved_appearance_readiness(selection)
			var status_text := "Local miniatures · %d/%d unit types linked" % [linked, definitions.size()]
			if int(looks.get("count", 0)) > 0:
				status_text += " · saved looks %d ready, %d need preparation, %d missing, %d failed" % [int(looks.ready), int(looks.pending), int(looks.missing), int(looks.failed)]
			else:
				status_text += " · no saved looks; automatic matching applies"
			host.saved_army_model_status[owner].text = status_text + " · fallback miniatures remain available"
		else:
			host.saved_army_model_status[owner].text = "Choose an army to review its local miniature links."
		host.saved_army_model_status[owner].tooltip_text = "Local asset status covers explicit unit and per-model appearance selections. Automatic equipment/role matches are checked during launch preparation. Missing visuals keep the saved choice and use the available local or built-in fallback."
	var lines: Array[String] = ["LOCAL MATCH CHECK • partial rules support"]
	var details: Array[String] = ["These checks cover saved-list admission and implemented setup rules only. Full army legality is not certified. Visual availability is local to this computer; placeholders are allowed.", "Saved Warlord and Leader/Support candidates are replayed through the implemented match choices when present."]
	if host.checked_rosters_choice.button_pressed:
		lines[0] = "Quick Match blocked • historical roster exercise selected"
		details[0] = "Saved Incursion rosters retain MFM 1.6 prices from 17 October, up to twelve fixed-profile units, Gladius/Awakened only, and no enhancements. This historical check cannot create a new current-catalog match."
	if host.official_mission_choice.button_pressed:
		var dep_id: String = host.Combat.Terrain.deployment_map_for_layout(host._match_terrain_layout(), host._selected_official_custom_battlefield())
		var dep_name := str(host.Combat.Mission.deployment_map_spec(dep_id).get("name", "Hammer and Anvil"))
		details.append("Configured match: CA 2026-27 %s, %s, with the selected local mission options." % [str(host.Combat.Mission.PRIMARY_MISSIONS[host._selected_official_primary_mission()].name), dep_name])
	else:
		details.append("Configured match uses the selected match options.")
	for owner in [1, 2]:
		var report: Variant = host._saved_army_report(owner)
		if not report.error.is_empty():
			lines.append("P%d roster • blocked: %s" % [owner, report.error])
		else:
			lines.append("P%d roster • %d units • %d/%d pts" % [owner, report.get("unit_count", report.selection.get("copies", 0)), report.total, report.selection.points_limit])
			var picked: Dictionary = host._picked_army(owner)
			var sel: Variant = report.get("selection", {}) if report is Dictionary else {}
			var sel_dict: Dictionary = sel if sel is Dictionary else {}
			var raw_dets: Variant = picked.get("detachments", sel_dict.get("detachments", []))
			if raw_dets is Array and (raw_dets as Array).size() > 1:
				var faction := str(picked.get("faction", sel_dict.get("faction", "")))
				var category := str(picked.get("category", sel_dict.get("category", "incursion")))
				var records: Array = []
				var det_names: Array[String] = []
				for det_id_var: Variant in (raw_dets as Array):
					var det_id := str(det_id_var).strip_edges()
					if det_id.is_empty(): continue
					var rec := DetachmentCatalog.detachment_for(faction, det_id)
					if not rec.is_empty():
						records.append(rec)
						det_names.append(str(rec.get("name", det_id)))
					else:
						det_names.append(det_id)
				if det_names.size() > 1:
					lines.append("P%d detachments • %s • %d/%d DP • active simultaneously" % [owner, " + ".join(det_names), DetachmentCatalog.total_dp(records), DetachmentCatalog.dp_allowance(category)])
	for owner in [1, 2]:
		var report: Variant = host._saved_army_report(owner)
		if report.error.is_empty():
			var owner_warnings: Array[String] = []
			for warning: String in report.get("warnings", []):
				if host.unit_abilities_choice.button_pressed: continue
				if host.objective_secured_choice.button_pressed:
					warning = warning.replace("objective-secured, ", "").replace(", objective-secured", "")
				if host.implacable_eradication_choice.button_pressed:
					warning = warning.replace("implacable-eradication, ", "").replace(", implacable-eradication", "")
					if warning.ends_with(": implacable-eradication") or warning == "implacable-eradication": continue
				if host.hail_of_bolts_choice.button_pressed:
					warning = warning.replace("target-elimination, ", "").replace(", target-elimination", "")
					if warning.ends_with(": target-elimination") or warning == "target-elimination": continue
				if not warning.is_empty(): owner_warnings.append(warning)
			if not owner_warnings.is_empty():
				lines.append("P%d rules • partial ability support" % owner)
				details.append("P%d unavailable implemented abilities: %s" % [owner, "; ".join(owner_warnings)])
	var active_options: Array[String] = []
	for item in [[host.unit_abilities_choice, "Current unit abilities"], [host.combat_doctrines_choice, "Combat Doctrines"], [host.awakened_dynasty_choice, "Awakened Dynasty"], [host.reanimation_protocols_choice, "Reanimation Protocols"], [host.stratagem_choice, "Stratagem decisions"], [host.official_mission_choice, "CA mission"]]:
		if item[0].button_pressed: active_options.append(item[1])
	details.append("Match options: " + (", ".join(active_options) if not active_options.is_empty() else "standard training rules"))
	details.append("Only the local owner chooses their own list in LAN. Both computers must use the same match options.")
	var lists_invalid := false
	var list_block_reason := ""
	for owner in [1, 2]:
		var admission_error: Variant = str(host._saved_army_report(owner).get("error", ""))
		if not admission_error.is_empty():
			lists_invalid = true
			if list_block_reason.is_empty(): list_block_reason = admission_error
	var selections: Dictionary = {}
	if not lists_invalid:
		for owner in [1, 2]:
			selections[owner] = host._saved_army_report(owner).selection
	var formation: Variant = host._selected_army_declarations() if not lists_invalid else {"error": list_block_reason}
	if not str(formation.get("error", "")).is_empty():
		lists_invalid = true
		list_block_reason = str(formation.error)
	var configured_invalid := lists_invalid
	var quick_invalid := lists_invalid
	var configured_block_reason := list_block_reason
	var quick_block_reason := list_block_reason
	if not lists_invalid and selections.size() == 2:
		var preview_options: Variant = host._saved_match_options()
		preview_options.army_declarations = formation.declarations
		var preview: Variant = host.PreparedTraining.initial_state(preview_options, selections)
		if preview.has("error"):
			configured_invalid = true
			configured_block_reason = str(preview.error)
		else:
			var effective_chapters: Dictionary = preview.get("marine_chapters", {})
			var selected_chapters: Dictionary = preview.get("marine_chapter_selections", {})
			for owner in [1, 2]:
				var chapter := str(effective_chapters.get(owner, ""))
				if chapter.is_empty():
					details.append("P%d Chapter context: none inferred." % owner)
				else:
					var origin := "selected" if not str(selected_chapters.get(owner, "")).is_empty() else "inferred"
					details.append("P%d Chapter context: %s (%s)." % [owner, host.CurrentMarineProfiles.chapter_name(chapter), origin])
		var quick_options: Variant = host.PreparedTraining.quick_match_options()
		quick_options.army_declarations = formation.declarations
		var quick_preview: Variant = host.PreparedTraining.initial_state(quick_options, selections)
		if quick_preview.has("error"):
			quick_invalid = true
			quick_block_reason = str(quick_preview.error)
	if quick_invalid:
		var quick_issue := "Quick Match blocked: " + (quick_block_reason if not quick_block_reason.is_empty() else "Choose two current-catalog lists.")
		lines.append("Quick Match • blocked: " + (quick_block_reason if not quick_block_reason.is_empty() else "Choose two current-catalog lists."))
		details.append(quick_issue)
	else:
		lines.append("Quick Match • locally ready; visuals prepare before Deployment")
	if configured_invalid:
		var configured_issue := "Configured match blocked: " + (configured_block_reason if not configured_block_reason.is_empty() else "Choose two current-catalog lists.")
		lines.append("Configured match • blocked: " + (configured_block_reason if not configured_block_reason.is_empty() else "Choose two current-catalog lists."))
		details.append(configured_issue)
	else:
		lines.append("Configured match • locally ready")
	host.saved_army_review.text = "\n".join(lines)
	host.saved_army_review.tooltip_text = "\n".join(details + lines)
	if host.saved_army_details != null:
		host.saved_army_details.text = "\n".join(details)
		host.saved_army_details.visible = host.saved_army_details_open
	if host.saved_army_details_button != null:
		host.saved_army_details_button.text = "Hide readiness details" if host.saved_army_details_open else "Review readiness details"
	if host.saved_army_start_button != null: host.saved_army_start_button.disabled = configured_invalid or host.mode != "local"
	if host.saved_army_quick_button != null:
		host.saved_army_quick_button.disabled = quick_invalid or host.mode != "local"
		host.saved_army_quick_button.tooltip_text = "Use saved army setup with current unit abilities, standard terrain and no optional modules. Partial local rules support; full army legality is not certified."
		if quick_invalid and not quick_block_reason.is_empty(): host.saved_army_quick_button.tooltip_text = quick_block_reason
	if host.local_match_status != null:
		if not quick_invalid and configured_invalid:
			host.local_match_status.text = "Quick Match is ready. " + configured_block_reason
		elif quick_invalid:
			host.local_match_status.text = quick_block_reason
		else:
			host.local_match_status.text = "Quick Match and configured match are ready."
	if host.saved_army_review_button != null:
		host.saved_army_review_button.visible = lists_invalid
		host.saved_army_review_button.disabled = host.mode != "local"
		host.saved_army_review_button.tooltip_text = list_block_reason if not list_block_reason.is_empty() else "Open the Army Workshop to review saved formation candidates."

static func start(host, local_match: bool = true, tactical_training: bool = false, quick_match: bool = false) -> void:
	if host.mode != "local": return
	if host.local_visual_preflight_pending:
		host._cancel_local_visual_preparation()
		return
	var visuals_were_prepared := false
	host.guided_first_session = false
	if host.checked_rosters_choice.button_pressed:
		host.status.text = "The saved MFM 1.6 roster check is historical; use the current local catalog to create a new match."
		return
	if not local_match and not host.saved_training_consent.button_pressed:
		host.status.text = "Review the scope and accept the partial training rules for LAN."
		return
	var selections: Dictionary = {}
	var local_reports: Dictionary = {}
	for owner in [1, 2]:
		if host._picked_army(owner).is_empty() and not local_match: continue
		var report: Variant = host._saved_army_report(owner)
		if not report.error.is_empty():
			host.status.text = report.error
			return
		local_reports[owner] = report
		selections[owner] = host._gameplay_roster(report.selection)
	if selections.is_empty():
		host.status.text = "Select at least your saved list before enabling LAN."
		return
	var options: Variant = host.PreparedTraining.quick_match_options() if quick_match else host._saved_match_options(tactical_training)
	if tactical_training: options.training_scenario_id = host.TrainingRoster.Tactical.ID
	if local_match:
		var formation: Variant = host._selected_army_declarations()
		if not str(formation.get("error", "")).is_empty():
			host.status.text = str(formation.error)
			return
		options.army_declarations = formation.declarations
	var candidate: Variant = host.PreparedTraining.initial_state(options, selections) if local_match else host.PreparedTraining.waiting(options)
	if candidate.has("error"):
		host.status.text = candidate.error
		return
	if local_match and host.auto_models != null and host.auto_models.button_pressed:
		if host.local_visuals_ready_for_launch:
			if host.local_visual_preflight_digest != host._selected_army_visual_digest():
				host.local_visuals_ready_for_launch = false
				host.local_visual_preflight_succeeded = false
				host.status.text = "Army selections changed after preparation. Start again to prepare the current miniatures."
				return
			visuals_were_prepared = true
			host.local_visuals_ready_for_launch = false
		elif not host.local_visual_preflight_pending:
			if host.model_imports == null:
				visuals_were_prepared = true
				host.local_visual_preflight_succeeded = false
			else:
				host._begin_local_visual_preparation(selections, tactical_training, quick_match)
				return
		else:
			host.status.text = "Local miniature preparation is still running. Wait or press Cancel model preparation."
			return
	host.local_visual_armies = {}
	for owner: int in selections:
		var report: Dictionary = local_reports[owner]
		var source_list: Dictionary = report.get("local_visual_source", host._picked_army(owner))
		if local_match:
			var bound_visuals: Variant = host._bind_local_visual_army(source_list, report.get("local_copy_refs", {}))
			if not str(bound_visuals.get("error", "")).is_empty():
				host.local_visual_armies = {}
				host.status.text = str(bound_visuals.error)
				return
			host.local_visual_armies[owner] = bound_visuals.army
		else:
			host.local_visual_armies[owner] = source_list.duplicate(true)
	var save_target_notice: Variant = host._prepare_new_match_save_target() if local_match else ""
	host.saved_army_mode = true
	host.core_stratagems = bool(options.get("core_stratagems", false))
	host.movement_rerolls = bool(options.get("movement_rerolls", false))
	host.attack_rerolls = bool(options.get("attack_rerolls", false))
	host.save_rerolls = bool(options.get("save_rerolls", false))
	host.damage_rerolls = bool(options.get("damage_rerolls", false))
	host.hazard_rerolls = bool(options.get("hazard_rerolls", false))
	host.escape_rerolls = bool(options.get("escape_rerolls", false))
	host.count_rerolls = bool(options.get("count_rerolls", false))
	host.objective_secured = bool(options.get("objective_secured", false))
	host.implacable_eradication = bool(options.get("implacable_eradication", false))
	host.hail_of_bolts = bool(options.get("hail_of_bolts", false))
	host.oath_of_moment = bool(options.get("oath_of_moment", false))
	host.reanimation_protocols = bool(options.get("reanimation_protocols", false))
	host.combat_doctrines = bool(options.get("combat_doctrines", false))
	host.marine_detachments = options.get("marine_detachments", {1: str(options.get("marine_detachment", "none")), 2: str(options.get("marine_detachment", "none"))}).duplicate(true)
	host.marine_detachment = str(host.marine_detachments.get(1, host.marine_detachments.get("1", options.get("marine_detachment", "none"))))
	host.marine_detachment_p2 = str(host.marine_detachments.get(2, host.marine_detachments.get("2", host.marine_detachment)))
	host.marine_chapters = options.get("marine_chapters", {1: "", 2: ""}).duplicate(true)
	host.checked_rosters = bool(options.get("checked_rosters", false))
	host.official_mission = bool(options.get("official_mission", false))
	host.unit_abilities = bool(options.get("unit_abilities", false))
	host.awakened_dynasty = bool(options.get("awakened_dynasty", false))
	host.prepared_match = true
	host.allocation_practice = false
	host.host_session = {}
	host.combat_enabled = true
	host.manual_allocation = bool(options.get("manual_allocation", true))
	host.varied_equipment = bool(options.get("varied_equipment", false))
	host.pending_armies = {}
	host.pending_army_declarations = {}
	host.submitted_army = {}
	host.submitted_army_declaration = {}
	host.validated_saved_setup = ""
	host.state = candidate
	host.state.auto_advance_empty_phases = host.auto_advance_empty_phases_choice == null or host.auto_advance_empty_phases_choice.button_pressed
	host._reset_history()
	host.attack_draft = {}
	host.selected = -1
	host._spawn_pieces()
	host._layout_ui()
	host._sync_gameplay_workspace()
	host.status.text = ("Quick Match created from the selected lists. Confirm each unit's deployment." if quick_match else ("Selected CA mission ready. Resolve mission preparation, then formations and deployment." if host.official_mission else "Saved lists accepted for partial training. Confirm each unit's deployment.")) if local_match else "Saved-list LAN mode is active. Player 1: Host; player 2: Join. Each player must select their own list."
	if not save_target_notice.is_empty(): host.status.text += " " + save_target_notice
	if local_match:
		# Create a recovery point as soon as both saved lists have passed readiness.
		# A restart before the first host.Deployment command must still resume this match.
		host._broadcast()
	else:
		host._refresh()
	if local_match:
		if host.auto_models != null and not host.auto_models.button_pressed:
			host.model_play_notice.text = "ForceOrg • Automatic downloads are off for this match. Enable them under New match to prepare miniatures."
			host.model_play_notice.visible = true
		elif not visuals_were_prepared:
			host._prepare_local_models()
	var partial_models: bool = local_match and visuals_were_prepared and host.model_imports != null and (
		host.model_imports.automatic_ready < host.model_imports.automatic_total
		or host.model_imports.automatic_appearance_ready < host.model_imports.automatic_appearance_total
	)
	if tactical_training: host._mark_tactical_training_started()
	else:
		host.local_visual_preflight_succeeded = false
		host.local_visual_preflight_tactical = false
		host.local_visual_preflight_quick_match = false
	if host.saved_army_start_button != null:
		host.saved_army_start_button.text = "Start configured match"
		host.saved_army_start_button.disabled = false
	if host.saved_army_quick_button != null:
		host.saved_army_quick_button.text = "Quick Match"
		host.saved_army_quick_button.disabled = false
	if local_match:
		if host.m11_session != null: host.m11_session.on_local_match_started(host)
		host._refresh_local_match_preparation_progress(false)
		host._dismiss_home(1, false)
	elif host.m11_session != null:
		host.m11_session.disable_solo_ai()
	if partial_models:
		host.combat_hud.set_asset_warning("Some selected visuals use shared or built-in miniatures.\nSee Tools → Diagnostics.")
