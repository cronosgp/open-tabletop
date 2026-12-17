extends RefCounted
const BaseGeometry = preload("res://scripts/edition_11/base_geometry.gd")
const Terrain = preload("res://scripts/edition_11/terrain.gd")
const BattlefieldMap = preload("res://scripts/edition_11/battlefield_map.gd")
const BattlefieldValidator = preload("res://scripts/edition_11/battlefield_validator.gd")
const MissionDeck = preload("res://scripts/edition_11/mission_deck.gd")
const MissionTwists = preload("res://scripts/edition_11/mission_twists.gd")
const SavedEquipment = preload("res://scripts/edition_11/saved_equipment_profiles.gd")
## Versioned custom setup; does not claim legal official army construction.
const Combat = preload("res://scripts/edition_11/combat_scenario.gd")
const Battlefield = preload("res://scripts/edition_11/test_battlefield.gd")
const Deployment = preload("res://scripts/edition_11/deployment.gd")
const Training = preload("res://scripts/edition_11/training_roster.gd")
const MatchManifest = preload("res://scripts/edition_11/match_manifest.gd")
const CurrentMarineProfiles = preload("res://scripts/edition_11/current_reference_marine_profiles.gd")
const CurrentNecronProfiles = preload("res://scripts/edition_11/current_reference_necron_profiles.gd")
const CanoptekMacrocytes = preload("res://scripts/edition_11/canoptek_macrocytes.gd")
const CanoptekSpyders = preload("res://scripts/edition_11/canoptek_spyders.gd")
const CanoptekTombCrawlers = preload("res://scripts/edition_11/canoptek_tomb_crawlers.gd")
const SilentKing = preload("res://scripts/edition_11/silent_king.gd")
const NecronVehicleLoadouts = preload("res://scripts/edition_11/necron_vehicle_loadouts.gd")
const ChapterRules = preload("res://scripts/edition_11/chapter_rules.gd")
const StormlanceEnhancements = preload("res://scripts/edition_11/stormlance_enhancements.gd")
const WarHorde = preload("res://scripts/edition_11/war_horde.gd")
const OrksRules = preload("res://scripts/edition_11/orks_rules.gd")
const ChaosKnightsRules = preload("res://scripts/edition_11/chaos_knights_rules.gd")
const ImperialKnightsRules = preload("res://scripts/edition_11/imperial_knights_rules.gd")
const VotannRules = preload("res://scripts/edition_11/votann_rules.gd")
const DrukhariRules = preload("res://scripts/edition_11/drukhari_rules.gd")
const EmperorsChildrenRules = preload("res://scripts/edition_11/emperors_children_rules.gd")
const GenestealerCultsRules = preload("res://scripts/edition_11/genestealer_cults_rules.gd")
const GreyKnightsRules = preload("res://scripts/edition_11/grey_knights_rules.gd")
const AdeptusCustodesRules = preload("res://scripts/edition_11/adeptus_custodes_rules.gd")
const ArmyLegality = preload("res://scripts/edition_11/army_legality.gd")
const FactionRegistry = preload("res://scripts/edition_11/faction_registry.gd")
const DetachmentStateScript = preload("res://scripts/edition_11/detachment_state.gd")
const CanoptekCourt = preload("res://scripts/edition_11/canoptek_court.gd")
const NecronRules = preload("res://scripts/edition_11/necron_rules.gd")
const GreenTide = preload("res://scripts/edition_11/green_tide.gd")
const SpearheadAtArms = preload("res://scripts/edition_11/spearhead_at_arms.gd")
const LordsOfDread = preload("res://scripts/edition_11/lords_of_dread.gd")
const OrksWaaagh = preload("res://scripts/edition_11/orks_waaagh.gd")
const ID := "prepared-objective-training-v2"

static func quick_match_options() -> Dictionary:
	return {
		"manual_allocation": false,
		"varied_equipment": false,
		"core_stratagems": false,
		"movement_rerolls": false,
		"attack_rerolls": false,
		"save_rerolls": false,
		"damage_rerolls": false,
		"hazard_rerolls": false,
		"escape_rerolls": false,
		"count_rerolls": false,
		"objective_secured": false,
		"implacable_eradication": false,
		"hail_of_bolts": false,
		"oath_of_moment": false,
		"reanimation_protocols": false,
		"combat_doctrines": false,
		"marine_detachment": "none",
		"marine_detachments": {1: "none", 2: "none"},
		"marine_chapters": {1: "", 2: ""},
		"awakened_dynasty": false,
		"unit_abilities": true,
		"official_mission": false,
		"primary_mission": "battlefield-dominance",
		"primary_missions": {1: "battlefield-dominance", 2: "battlefield-dominance"},
		"primary_overrides": {1: true, 2: true},
		"force_dispositions": {},
		"secondary_pair": Combat.Mission.DEFAULT_SECONDARY_PAIR,
		"terrain_layout": Combat.Terrain.DEFAULT_LAYOUT,
		"checked_rosters": false,
	}

static func force_disposition_error(reports: Dictionary, force_dispositions: Dictionary) -> String:
	if force_dispositions.is_empty(): return ""
	if force_dispositions.size() != 2: return "Select one available Force Disposition for each checked roster."
	for owner: int in [1, 2]:
		var report: Variant = reports.get(owner, {})
		var roster_detachments: Array = []
		if report is Dictionary:
			var report_dict: Dictionary = report
			var construction_value: Variant = report_dict.get("construction", {})
			var construction: Dictionary = construction_value if construction_value is Dictionary else {}
			var construction_detachments: Variant = construction.get("detachments", [])
			if construction_detachments is Array:
				var raw_construction_detachments: Array = construction_detachments
				roster_detachments = raw_construction_detachments.duplicate()
			var selection_value: Variant = report_dict.get("selection", {})
			if roster_detachments.is_empty() and selection_value is Dictionary:
				var selection: Dictionary = selection_value
				var faction := str(selection.get("faction", ""))
				var selected_value: Variant = selection.get("detachments", null)
				if selected_value is Array:
					var selected_list: Array = selected_value
					for det_id_variant: Variant in selected_list:
						if det_id_variant is Dictionary:
							roster_detachments.append(det_id_variant)
						elif det_id_variant is String:
							var resolved_det: Dictionary = Combat.RosterValidation.detachment_for(faction, str(det_id_variant))
							if not resolved_det.is_empty(): roster_detachments.append(resolved_det)
				elif str(selection.get("detachment_id", "")) != "":
					var single_det: Dictionary = Combat.RosterValidation.detachment_for(faction, str(selection.detachment_id))
					if not single_det.is_empty(): roster_detachments.append(single_det)
		var available: Array = []
		for det_record: Variant in roster_detachments:
			if not det_record is Dictionary:
				continue
			var det_dict: Dictionary = det_record
			var det_dispositions: Variant = det_dict.get("force_dispositions", [])
			if not det_dispositions is Array:
				continue
			var det_disposition_list: Array = det_dispositions
			for disposition: Variant in det_disposition_list:
				var disposition_id := str(disposition)
				if not disposition_id.is_empty() and disposition_id not in available: available.append(disposition_id)
		var selected := str(force_dispositions.get(owner, force_dispositions.get(str(owner), "")))
		if selected not in available: return "Player %d's Force Disposition is not available from the selected checked-roster detachment." % owner
	return ""

static func initial_state(options: Dictionary = {}, selections: Dictionary = {}, current_marine_templates: bool = false, defer_secondary_target_check: bool = false) -> Dictionary:
	var marine_detachment := str(options.get("marine_detachment", "gladius" if options.get("combat_doctrines", false) else "none"))
	var marine_detachments: Dictionary = options.get("marine_detachments", {}).duplicate(true)
	if marine_detachments.is_empty(): marine_detachments = {1: marine_detachment, 2: marine_detachment}
	var multi_detachments: Dictionary = {}
	if options.has("detachments"):
		if not options.detachments is Dictionary: return {"error": "Multi-detachment selections must be a per-player map."}
		for raw_det_owner: Variant in options.detachments:
			var det_owner := int(raw_det_owner)
			if det_owner not in [1, 2]: return {"error": "Select detachments for Player 1 or Player 2."}
			multi_detachments[det_owner] = DetachmentStateScript.normalize_ids(options.detachments[raw_det_owner])
	var marine_chapter_selections := {1: "", 2: ""}
	if options.has("marine_chapters"):
		if not options.marine_chapters is Dictionary: return {"error": "Chapter selections must be a per-player map."}
		for owner: Variant in options.marine_chapters:
			if int(owner) not in [1, 2]: return {"error": "Choose a Chapter context for Player 1 or Player 2."}
		marine_chapter_selections = ChapterRules.normalize_assignments(options.marine_chapters)
		for owner in [1, 2]:
			var chapter := str(marine_chapter_selections[owner])
			if not chapter.is_empty() and not CurrentMarineProfiles.CHAPTER_KEYWORD_NAMES.has(chapter):
				return {"error": "Choose a recognized Space Marine Chapter for Player %d." % owner}
			if not chapter.is_empty() and not options.get("unit_abilities", false):
				return {"error": "Chapter context requires current unit abilities to be enabled."}
	for owner: Variant in marine_detachments:
		if int(owner) not in [1, 2] or str(marine_detachments[owner]) not in Combat.Doctrines.DETACHMENTS: return {"error": "Choose a supported Space Marine detachment for each player."}
	for owner in [1, 2]:
		if not marine_detachments.has(owner) and not marine_detachments.has(str(owner)): marine_detachments[owner] = marine_detachment
	var terrain_layout := str(options.get("terrain_layout", Combat.Terrain.DEFAULT_LAYOUT))
	var custom_battlefield_val: Variant = options.get("custom_battlefield", {})
	if options.has("custom_battlefield") and not custom_battlefield_val is Dictionary:
		return {"error": "Custom battlefield option must be a dictionary."}
	var custom_battlefield: Dictionary = custom_battlefield_val.duplicate(true) if custom_battlefield_val is Dictionary else {}
	var has_custom_battlefield := not custom_battlefield.is_empty()
	var custom_validation: Dictionary = {}
	if has_custom_battlefield:
		custom_validation = BattlefieldValidator.validate(custom_battlefield)
		if not bool(custom_validation.get("valid", false)):
			var errs: Array = custom_validation.get("errors", [])
			return {"error": str(errs[0].message) if not errs.is_empty() else "Custom battlefield failed validation."}
		var compiled_custom: Dictionary = custom_validation.compiled
		terrain_layout = str(compiled_custom.id)
		custom_battlefield = compiled_custom.battlefield_map.duplicate(true)
	var deployment_map_id := str(options.get("deployment_map_id", ""))
	if options.get("official_mission", false) and not has_custom_battlefield and not options.has("terrain_layout") and not deployment_map_id.is_empty():
		terrain_layout = str(Combat.Mission.deployment_map_spec(deployment_map_id).get("default_terrain_layout", Combat.Terrain.DEFAULT_LAYOUT))
	var primary_mission := str(options.get("primary_mission", "battlefield-dominance"))
	var primary_missions := {1: primary_mission, 2: primary_mission}
	if options.has("primary_missions"):
		if not options.primary_missions is Dictionary: return {"error": "Primary missions must be selected for Player 1 and Player 2."}
		for raw_owner: Variant in options.primary_missions:
			var owner := int(raw_owner)
			var selected_primary := str(options.primary_missions[raw_owner])
			if owner not in [1, 2]: return {"error": "Choose a primary mission for Player 1 or Player 2."}
			if not Combat.Mission.PRIMARY_MISSIONS.has(selected_primary): return {"error": "Select a supported 11th-edition primary mission for Player %d." % owner}
			primary_missions[owner] = selected_primary
		primary_mission = str(primary_missions[1])
	var primary_overrides := {1: true, 2: true}
	if options.has("primary_overrides"):
		if not options.primary_overrides is Dictionary: return {"error": "Primary override modes must be selected for Player 1 and Player 2."}
		for raw_owner: Variant in options.primary_overrides:
			var owner := int(raw_owner)
			if owner not in [1, 2] or typeof(options.primary_overrides[raw_owner]) != TYPE_BOOL: return {"error": "Each primary override mode must be a Boolean for Player 1 or Player 2."}
			primary_overrides[owner] = bool(options.primary_overrides[raw_owner])
	var secondary_pair := str(options.get("secondary_pair", Combat.Mission.DEFAULT_SECONDARY_PAIR))
	var secondary_mode := str(options.get("secondary_mode", MissionDeck.MODE_FIXED))
	if secondary_mode not in [MissionDeck.MODE_FIXED, MissionDeck.MODE_TACTICAL]:
		return {"error": "Secondary mission mode must be 'fixed' or 'tactical'."}
	var secondary_cards: Variant = options.get("secondary_cards", null)
	if secondary_cards != null:
		if secondary_cards is Array:
			var cards_err := MissionDeck.validate_fixed_cards(secondary_cards, Combat.Mission.SECONDARY_CARD_NAMES)
			if not cards_err.is_empty(): return {"error": cards_err}
		elif secondary_cards is Dictionary:
			for raw_owner: Variant in secondary_cards:
				if int(raw_owner) not in [1, 2]: return {"error": "Fixed secondary cards must be keyed by Player 1 or Player 2."}
				var owner_cards_err := MissionDeck.validate_fixed_cards(secondary_cards[raw_owner], Combat.Mission.SECONDARY_CARD_NAMES)
				if not owner_cards_err.is_empty(): return {"error": owner_cards_err}
		else:
			return {"error": "Fixed secondary cards must be a two-card array or a per-player dictionary."}
	if options.has("tactical_deck_seed") and typeof(options.get("tactical_deck_seed")) != TYPE_INT:
		return {"error": "Tactical deck seed must be an integer."}
	var mission_twist := str(options.get("mission_twist", MissionTwists.DEFAULT_TWIST))
	if not MissionTwists.is_valid(mission_twist):
		return {"error": "Select a supported Chapter Approved Mission Twist."}
	var underdog_bonus := bool(options.get("underdog_bonus", false))
	var simultaneous_sealed := bool(options.get("simultaneous_sealed_disposition", false))
	var force_dispositions: Dictionary = {}
	if options.has("force_dispositions"):
		if not options.force_dispositions is Dictionary: return {"error": "Force Dispositions must be selected for Player 1 and Player 2."}
		force_dispositions = options.force_dispositions.duplicate(true)
	var sealed_force_disposition_reveal: Variant = options.get("sealed_force_disposition_reveal", false)
	if typeof(sealed_force_disposition_reveal) != TYPE_BOOL: return {"error": "Sealed Force Disposition reveal must be a Boolean match option."}
	if sealed_force_disposition_reveal and (not options.get("official_mission", false) or not options.get("checked_rosters", false) or not force_dispositions.is_empty() or primary_overrides != {1: false, 2: false}):
		return {"error": "Sealed Force Disposition reveal requires the checked Chapter Approved profile, no preselected Force Dispositions and matchup defaults for both players."}
	if simultaneous_sealed and not sealed_force_disposition_reveal:
		return {"error": "Simultaneous sealed Force Disposition requires Sealed Force Disposition reveal."}
	if not force_dispositions.is_empty() and (not options.get("official_mission", false) or not options.get("checked_rosters", false)):
		return {"error": "Force Disposition choices require the checked Chapter Approved roster profile."}
	var terrain_profile: Dictionary = custom_validation.compiled if has_custom_battlefield else Combat.Terrain.layout(terrain_layout)
	if terrain_profile.has("error"): return {"error": str(terrain_profile.error)}
	if options.get("official_mission", false):
		if has_custom_battlefield:
			var custom_dep := str(custom_battlefield.get("deployment_map_id", ""))
			if custom_dep not in BattlefieldMap.ca_deployment_map_ids():
				return {"error": "Custom map '%s' uses '%s'; Chapter Approved missions require a supported 60x44\" CA deployment map." % [str(custom_battlefield.get("name", terrain_layout)), custom_dep]}
		elif not Combat.Terrain.is_event_layout(terrain_layout):
			return {"error": "Select a supported 11th-edition Event Companion terrain layout."}
	if options.get("official_mission", false):
		for owner in [1, 2]:
			if not Combat.Mission.PRIMARY_MISSIONS.has(str(primary_missions[owner])): return {"error": "Select a supported 11th-edition Chapter Approved primary mission for Player %d." % owner}
	if options.get("official_mission", false) and secondary_mode == MissionDeck.MODE_FIXED and secondary_cards == null:
		var custom_pair_ok := false
		if secondary_pair.begins_with(MissionDeck.CUSTOM_PAIR_PREFIX):
			var parts := secondary_pair.substr(MissionDeck.CUSTOM_PAIR_PREFIX.length()).split("+", false)
			custom_pair_ok = parts.size() == 2 and MissionDeck.validate_fixed_cards([parts[0], parts[1]], Combat.Mission.SECONDARY_CARD_NAMES).is_empty()
		if not Combat.Mission.SECONDARY_PAIRS.has(secondary_pair) and not custom_pair_ok:
			return {"error": "Select a supported 11th-edition fixed secondary pair."}
	if marine_detachment not in Combat.Doctrines.DETACHMENTS: return {"error": "Unsupported Space Marine detachment: " + marine_detachment}
	if not options.get("combat_doctrines", false) and marine_detachments.values().any(func(value: Variant) -> bool: return str(value) != "none"): return {"error": "Select Space Marine detachments only with 11e Combat Doctrines enabled."}
	var all_marine_detachments: Array[String] = []
	for selected_det_val: Variant in marine_detachments.values():
		var sd := str(selected_det_val)
		if sd not in all_marine_detachments: all_marine_detachments.append(sd)
	for det_owner_key: Variant in multi_detachments:
		var sel_owner := int(det_owner_key)
		var is_marine_owner := false
		if selections.get(sel_owner, null) is Dictionary:
			is_marine_owner = str((selections[sel_owner] as Dictionary).get("faction", "")) == "Space Marines"
		elif selections.is_empty():
			is_marine_owner = options.get("combat_doctrines", false)
		if is_marine_owner:
			for m_det: String in multi_detachments[det_owner_key]:
				if m_det not in Combat.Doctrines.DETACHMENTS: return {"error": "Choose a supported Space Marine detachment for each player."}
				if m_det not in all_marine_detachments: all_marine_detachments.append(m_det)
	for selected_detachment: Variant in all_marine_detachments:
		if selected_detachment == "fist-of-the-god-emperor" and not options.get("unit_abilities", false): return {"error": "Fist of the God-Emperor requires current unit abilities enabled for Crusader Squad's Righteous Zeal Surge and the Purge and Sanctify rule."}
		if selected_detachment == "vow-sworn-crusaders" and not options.get("unit_abilities", false): return {"error": "Vow-sworn Crusaders requires current unit abilities enabled for its bounded Templar Vows implementation and Black Templars Chapter context."}
		if selected_detachment == "spearpoint-task-force" and not options.get("unit_abilities", false): return {"error": "Spearpoint Task Force requires current unit abilities enabled for Suboden Khan's end-of-Fight-phase move."}
		if selected_detachment == "darkflight-pursuit" and not options.get("unit_abilities", false): return {"error": "Darkflight Pursuit requires current unit abilities enabled for its Dark Angels Chapter context and conditional Ravenwing keywords."}
		if selected_detachment == "inner-circle-task-force" and not options.get("unit_abilities", false): return {"error": "Inner Circle Task Force requires current unit abilities enabled for its Dark Angels Chapter context and conditional Deathwing keywords."}
		if selected_detachment == "medusa-wrath" and not options.get("unit_abilities", false): return {"error": "Medusa's Wrath requires current unit abilities enabled for its Iron Hands Chapter context."}
		if selected_detachment == "blade-of-ultramar" and not options.get("unit_abilities", false): return {"error": "Blade of Ultramar requires current unit abilities enabled for its Ultramarines Chapter context and Marneus Calgar rule."}
		if options.get("checked_rosters", false) and selected_detachment not in ["gladius", "fist-of-the-god-emperor", "vow-sworn-crusaders"]: return {"error": "The checked-roster snapshot supports Gladius and bounded Black Templars Fist/Vow-sworn profiles only."}
		if options.get("checked_rosters", false) and options.get("official_mission", false) and selected_detachment not in ["gladius", "fist-of-the-god-emperor", "vow-sworn-crusaders"]: return {"error": "This Space Marine detachment is not reconciled for the selected checked CA mission profile."}
	if options.get("combat_doctrines", false) and options.get("oath_of_moment", false): return {"error": "11e Combat Doctrines replaces the historical Oath of Moment profile; these options cannot be combined."}
	for key: Variant in options:
		var is_det_option := false
		for fname: String in FactionRegistry.faction_names():
			if str(key) == FactionRegistry.detachment_option_key(fname):
				is_det_option = true
				break
		if is_det_option or key in ["detachments", "marine_detachment", "marine_detachments", "marine_chapters", "necron_detachment", "ork_detachment", "imperial_knights_detachment", "chaos_knights_detachment", "votann_detachment", "drukhari_detachment", "emperors_children_detachment", "genestealer_cults_detachment", "grey_knights_detachment", "adeptus_custodes_detachment", "deployment_map_id", "terrain_layout", "custom_battlefield", "primary_mission", "primary_missions", "primary_overrides", "secondary_pair", "secondary_mode", "secondary_cards", "tactical_deck_seed", "mission_twist", "force_dispositions", "sealed_force_disposition_reveal", "training_scenario_id", "army_declarations", "legality_mode"]: continue
		if key not in ["manual_allocation", "varied_equipment", "core_stratagems", "movement_rerolls", "attack_rerolls", "save_rerolls", "damage_rerolls", "hazard_rerolls", "count_rerolls", "objective_secured", "implacable_eradication", "escape_rerolls", "hail_of_bolts", "oath_of_moment", "reanimation_protocols", "combat_doctrines", "awakened_dynasty", "unit_abilities", "official_mission", "checked_rosters", "legacy_necron_reference", "enforce_full_legality", "underdog_bonus", "simultaneous_sealed_disposition"]: return {"error": "Unsupported match option: " + str(key)}
		if not options[key] is bool: return {"error": "Match options must be boolean: " + str(key)}
	if options.get("unit_abilities", false) and (options.get("hail_of_bolts", false) or options.get("objective_secured", false) or options.get("oath_of_moment", false)): return {"error": "Current datasheets cannot combine with historical Hail of Bolts, Objective Secured or Oath profiles."}
	if options.get("official_mission", false):
		for required in ["unit_abilities", "combat_doctrines", "reanimation_protocols", "awakened_dynasty", "core_stratagems"]:
			if not options.get(required, false) and not (required == "core_stratagems" and options.get("checked_rosters", false)):
				return {"error": "The CA mission requires current unit, faction and core stratagem options."}
	if options.get("checked_rosters", false) and not options.get("official_mission", false): return {"error": "Checked rosters require the selected current CA mission."}
	if options.get("checked_rosters", false) and selections.is_empty(): selections = Combat.RosterValidation.defaults()
	var manual: bool = options.get("manual_allocation", true)
	var varied: bool = options.get("varied_equipment", false)
	if varied and options.get("unit_abilities", false): return {"error": "Current unit abilities use the documented fixed loadouts."}
	var core: bool = options.get("core_stratagems", false)
	var movement_rerolls: bool = options.get("movement_rerolls", false)
	var attack_rerolls: bool = options.get("attack_rerolls", false)
	var save_rerolls: bool = options.get("save_rerolls", false)
	var damage_rerolls: bool = options.get("damage_rerolls", false)
	var hazard_rerolls: bool = options.get("hazard_rerolls", false)
	var count_rerolls: bool = options.get("count_rerolls", false)
	var escape_rerolls: bool = options.get("escape_rerolls", false)
	if options.get("checked_rosters", false):
		core = true
		movement_rerolls = true
		attack_rerolls = true
		save_rerolls = true
		damage_rerolls = true
		hazard_rerolls = true
		count_rerolls = true
		escape_rerolls = true
	if (movement_rerolls or attack_rerolls or save_rerolls or damage_rerolls or hazard_rerolls or count_rerolls or escape_rerolls) and not core: return {"error": "Command Re-roll requires the core stratagems option."}
	var reports: Dictionary = {}
	if not selections.is_empty():
		if selections.size() != 2 or not selections.has(1) or not selections.has(2): return {"error": "Select both armies."}
		if varied: return {"error": "Saved lists use this training mode's fixed default weapons."}
		for owner in [1, 2]:
			var detachment_id := str(marine_detachments.get(owner, marine_detachments.get(str(owner), marine_detachment))) if options.get("combat_doctrines", false) else "none"
			var sel_dict: Dictionary = selections[owner] if selections[owner] is Dictionary else {}
			var sel_faction := str(sel_dict.get("faction", ""))
			var is_marine_roster := sel_faction == "Space Marines"
			var owner_dets: Array[String] = DetachmentStateScript.normalize_ids(multi_detachments.get(owner, sel_dict.get("detachments", [])))
			if not owner_dets.is_empty():
				multi_detachments[owner] = owner_dets
			var active_detachment := owner_dets[0] if not owner_dets.is_empty() else (detachment_id if is_marine_roster else str(options.get(FactionRegistry.detachment_option_key(sel_faction), FactionRegistry.default_detachment(sel_faction))))
			var roster_context := {"marine_detachment": active_detachment if is_marine_roster else detachment_id, "detachment_id": active_detachment}
			if owner_dets.size() > 1:
				roster_context["detachments"] = owner_dets.duplicate()
			var is_legacy_necron_roster: bool = bool(options.get("legacy_necron_reference", false)) and sel_faction == "Necrons"
			var prefer_current_reference: bool = not is_legacy_necron_roster
			var report := Combat.RosterValidation.admit(selections[owner], detachment_id if is_marine_roster else "") if options.get("checked_rosters", false) else Training.admit(selections[owner], roster_context, prefer_current_reference)
			if not report.error.is_empty(): return report
			if bool(options.get("enforce_full_legality", false)) or str(options.get("legality_mode", "")) == "matched_play":
				var r_faction := str(report.selection.get("faction", ""))
				var legality_detachment := detachment_id if is_marine_roster else str(options.get(FactionRegistry.detachment_option_key(r_faction), FactionRegistry.default_detachment(r_faction)))
				var legality_ctx := {"detachment_id": legality_detachment, "legality_mode": str(options.get("legality_mode", "matched_play"))}
				if owner_dets.size() > 1:
					legality_ctx["detachments"] = owner_dets.duplicate()
				var legality := ArmyLegality.evaluate_selection(report, legality_ctx)
				if not bool(legality.get("valid", false)):
					return {"error": str(legality.get("error", "Roster failed 11e army legality validation."))}
			for resolved: Dictionary in report.definitions.values() if report.has("definitions") else []:
				if resolved.get("requires_current_abilities", false) and not options.get("unit_abilities", false): return {"error": "This current datasheet requires unit abilities to be enabled."}
			reports[owner] = report
			if is_marine_roster and owner_dets.size() > 1:
				for m_det: String in owner_dets:
					if m_det not in Combat.Doctrines.DETACHMENTS: return {"error": "Choose a supported Space Marine detachment for each player."}
					if m_det not in all_marine_detachments: all_marine_detachments.append(m_det)
			var assigned_marine_dets: Array[String] = []
			if is_marine_roster and not owner_dets.is_empty():
				assigned_marine_dets = owner_dets
			else:
				assigned_marine_dets.append(str(marine_detachments.get(owner, marine_detachments.get(str(owner), "none"))))
			if options.get("combat_doctrines", false) and report.selection.faction == "Space Marines" and assigned_marine_dets == ["none"]: return {"error": "11e Combat Doctrines requires a declared detachment for each Space Marine army."}
			for entry: Dictionary in report.selection.get("entries", []):
				var enhancement_id := str(entry.get("enhancement_id", ""))
				if enhancement_id != "":
					var enhancement_owner := FactionRegistry.enhancement_owner(enhancement_id)
					if not enhancement_owner.is_empty() and enhancement_owner != "Space Marines" and enhancement_owner == report.selection.faction:
						continue
					var enhancement: Dictionary = StormlanceEnhancements.RECORDS.get(enhancement_id, {})
					if enhancement.is_empty() or str(enhancement.get("detachment", "")) not in assigned_marine_dets:
						return {"error": "The selected enhancement requires its matching Space Marine detachment in the match setup."}
		if reports[1].selection.category != reports[2].selection.category or reports[1].selection.points_limit != reports[2].selection.points_limit:
			return {"error": "Players must choose the same category and points limit."}
	if options.get("checked_rosters", false) and options.get("official_mission", false) and not reports.is_empty():
		if reports[1].selection.faction != "Space Marines" or reports[2].selection.faction != "Necrons" or reports[1].selection.points_limit != 1000 or reports[1].selection.category != "incursion": return {"error": "This selected CA mission admits Space Marines P1 vs Necrons P2 with a 1000-point Incursion limit; prices and army legality remain reference data."}
	var disposition_error := force_disposition_error(reports, force_dispositions)
	if not disposition_error.is_empty(): return {"error": disposition_error}
	if force_dispositions.values().any(func(value: Variant) -> bool: return str(value) == "purge-the-foe") and primary_overrides != {1: true, 2: true}:
		return {"error": "Purge the Foe requires direct primary-mission selections for both players; its matchup defaults are not implemented."}
	var use_current_templates := current_marine_templates or _current_reference_setup(selections, bool(options.get("legacy_necron_reference", false)))
	var state := Battlefield.apply(Combat.initial_state(terrain_layout, Combat.Objectives.TRAINING, 2, manual, varied, use_current_templates, custom_battlefield))
	if state.has("error"): return state
	if has_custom_battlefield:
		state.board_size = terrain_profile.board_size
		state.test_battlefield = str(terrain_profile.id)
	if core: Combat.Stratagems.enable(state, movement_rerolls, attack_rerolls, save_rerolls, damage_rerolls, hazard_rerolls, count_rerolls, escape_rerolls)
	var had_mixed_materialization := false
	if not reports.is_empty():
		var original := state.duplicate(true)
		state.units = {}
		state.squads = {}
		for owner in [1, 2]:
			var report: Dictionary = reports[owner]
			var selection: Dictionary = report.selection
			if selection.schema_version == 2:
				_materialize_mixed(state, original, report, owner)
				had_mixed_materialization = true
				continue
			for index in range(selection.copies):
				var squad: int = owner + index * 2
				state.squads[squad] = original.squads[report.template].duplicate(true)
				state.squads[squad].owner = owner
				state.squads[squad].name += " %d" % (index + 1)
				for model in range(selection.models):
					var unit: Dictionary = original.units[report.template * 100 + model].duplicate(true)
					unit.owner = owner
					unit.squad = squad
					unit.position = Vector2((-12.0 - floori(model / 5.0) * 1.5) if owner == 1 else (12.0 + floori(model / 5.0) * 1.5), (model % 5 - 2) * 1.3 + (-4.0 + index * 8.0 if selection.copies == 2 else 0.0))
					state.units[squad * 100 + model] = unit
		state.points_limit = reports[1].selection.points_limit
		state.battle_size = "Custom training"
		state.test_battlefield = "saved-army-training-43x43-v1"
		state.training_points = {1: reports[1].total, 2: reports[2].total}
		state.saved_army_setup = {"schema_version": 1, "options": {"manual_allocation": manual, "varied_equipment": false, "terrain_layout": terrain_layout},
			"armies": {1: reports[1].selection, 2: reports[2].selection}}
		if has_custom_battlefield:
			state.saved_army_setup.options.custom_battlefield = custom_battlefield.duplicate(true)
		if options.has("army_declarations"):
			if not options.army_declarations is Dictionary: return {"error": "Saved army declarations must be a per-player map."}
			state.saved_army_setup.options.army_declarations = options.army_declarations.duplicate(true)
		if options.get("legacy_necron_reference", false): state.saved_army_setup.options.legacy_necron_reference = true
		state.saved_army_setup.options.marine_detachments = marine_detachments.duplicate(true)
		if marine_detachments.get(1, "") == marine_detachments.get(2, "") and marine_detachments.get(1, "") != "none": state.saved_army_setup.options.marine_detachment = marine_detachment
		if options.get("detachments", null) is Dictionary: state.saved_army_setup.options.detachments = (options.detachments as Dictionary).duplicate(true)
		if options.get("unit_abilities", false) and options.has("marine_chapters"): state.saved_army_setup.options.marine_chapters = marine_chapter_selections.duplicate(true)
		if core: state.saved_army_setup.options.core_stratagems = true
		if movement_rerolls: state.saved_army_setup.options.movement_rerolls = true
		if attack_rerolls: state.saved_army_setup.options.attack_rerolls = true
		if save_rerolls: state.saved_army_setup.options.save_rerolls = true
		if damage_rerolls: state.saved_army_setup.options.damage_rerolls = true
		if hazard_rerolls: state.saved_army_setup.options.hazard_rerolls = true
		if escape_rerolls: state.saved_army_setup.options.escape_rerolls = true
		if count_rerolls: state.saved_army_setup.options.count_rerolls = true
	if not reports.is_empty():
		if had_mixed_materialization:
			_snap_all_preview_squads_clear_of_terrain(state)
	if options.get("objective_secured", false):
		Combat.ObjectiveSecured.enable(state)
		if not reports.is_empty(): state.saved_army_setup.options.objective_secured = true
	if options.get("implacable_eradication", false):
		Combat.ImplacableEradication.enable(state)
		if not reports.is_empty(): state.saved_army_setup.options.implacable_eradication = true
	if options.get("hail_of_bolts", false):
		Combat.HailOfBolts.enable(state)
		if not reports.is_empty(): state.saved_army_setup.options.hail_of_bolts = true
	if options.get("oath_of_moment", false):
		Combat.OathOfMoment.enable(state)
		if not reports.is_empty(): state.saved_army_setup.options.oath_of_moment = true
	if options.get("reanimation_protocols", false):
		Combat.Reanimation.enable(state)
		if not reports.is_empty(): state.saved_army_setup.options.reanimation_protocols = true
	var marine_doctrine_input: Dictionary = marine_detachments.duplicate(true)
	for owner in [1, 2]:
		var m_list: Array[String] = DetachmentStateScript.normalize_ids(multi_detachments.get(owner, []))
		if m_list.size() > 1 and (reports.is_empty() or str(reports[owner].selection.get("faction", "")) == "Space Marines"):
			marine_doctrine_input[owner] = m_list
	var active_marine_values: Array[String] = []
	for owner in [1, 2]:
		for item_det: String in DetachmentStateScript.normalize_ids(marine_doctrine_input.get(owner, marine_doctrine_input.get(str(owner), []))):
			if item_det not in active_marine_values: active_marine_values.append(item_det)
	if options.get("combat_doctrines", false):
		Combat.Doctrines.enable(state, marine_doctrine_input)
		if not reports.is_empty():
			state.saved_army_setup.options.combat_doctrines = true
			state.saved_army_setup.options.marine_detachments = marine_detachments.duplicate(true)
			if not multi_detachments.is_empty(): state.saved_army_setup.options.detachments = multi_detachments.duplicate(true)
			if marine_detachments.get(1, "") == marine_detachments.get(2, ""): state.saved_army_setup.options.marine_detachment = marine_detachment
		if "gauntlet-task-force" in active_marine_values:
			Combat.DetachmentStratagems.enable_gauntlet(state)
	var necron_multi_all := false
	for owner in [1, 2]:
		var n_multi := DetachmentStateScript.normalize_ids(multi_detachments.get(owner, []))
		if "canoptek-court" in n_multi and n_multi.size() > 1:
			necron_multi_all = true
	if options.get("awakened_dynasty", false) and (str(options.get("necron_detachment", "awakened-dynasty")) != "canoptek-court" or necron_multi_all):
		Combat.Awakened.enable(state)
		if not reports.is_empty(): state.saved_army_setup.options.awakened_dynasty = true
	if options.get("unit_abilities", false):
		var loadout_error := _current_loadouts(state, reports)
		if not loadout_error.is_empty(): return {"error": loadout_error}
		Combat.UnitAbilities.enable(state)
		if not reports.is_empty(): state.saved_army_setup.options.unit_abilities = true
		var needs_chapter_context := options.has("marine_chapters") or ChapterRules.has_current_reference_marines(state) or active_marine_values.any(func(value: Variant) -> bool: return ChapterRules.requires_chapter_context(str(value)))
		if needs_chapter_context:
			var chapter_result := ChapterRules.resolve_and_apply(state, marine_doctrine_input, marine_chapter_selections)
			if not str(chapter_result.get("error", "")).is_empty(): return {"error": str(chapter_result.error)}
			if not reports.is_empty(): state.saved_army_setup.options.marine_chapters = chapter_result.selections.duplicate(true)
		if "inner-circle-task-force" in active_marine_values:
			for owner in [1, 2]:
				var owner_m := DetachmentStateScript.normalize_ids(marine_doctrine_input.get(owner, marine_doctrine_input.get(str(owner), "none")))
				if "inner-circle-task-force" in owner_m and not Combat.OathOfMoment.marine_army(state, owner):
					return {"error": "Inner Circle Task Force currently requires a current-reference Space Marine roster for its selected player."}
			Combat.VowedTarget.enable(state)
		var unique_detachments: Array[String] = active_marine_values.duplicate()
		for selected_detachment: String in unique_detachments:
			if selected_detachment == "gladius": Combat.DetachmentStratagems.enable_gladius(state)
			if selected_detachment == "fist-of-the-god-emperor": Combat.DetachmentStratagems.enable_fist(state)
			if selected_detachment == "assault-brethren": Combat.DetachmentStratagems.enable_assault_brethren(state)
			if selected_detachment == "tactical-brethren": Combat.DetachmentStratagems.enable_tactical_brethren(state)
			if selected_detachment == "devastator-brethren": Combat.DetachmentStratagems.enable_devastator_brethren(state)
			if selected_detachment == "stormlance": Combat.DetachmentStratagems.enable_stormlance(state)
			if selected_detachment == "ironclad-champions": Combat.DetachmentStratagems.enable_ironclad(state)
			if selected_detachment == "ironstorm-spearhead": Combat.DetachmentStratagems.enable_ironstorm(state)
			if selected_detachment == "spearpoint-task-force": Combat.DetachmentStratagems.enable_spearpoint(state)
			if selected_detachment == "wrath-of-the-rock": Combat.DetachmentStratagems.enable_wrath_of_the_rock(state)
			if selected_detachment == "inner-circle-task-force": Combat.DetachmentStratagems.enable_inner_circle(state)
			if selected_detachment == "medusa-wrath": Combat.DetachmentStratagems.enable_medusa_wrath(state)
			if selected_detachment == "vow-sworn-crusaders": Combat.DetachmentStratagems.enable_vow_sworn(state)
			if selected_detachment == "blade-of-ultramar": Combat.DetachmentStratagems.enable_blade_of_ultramar(state)
			if selected_detachment == "darkflight-pursuit": Combat.DetachmentStratagems.enable_darkflight(state)
			if selected_detachment == "terminator-storm-force": Combat.DetachmentStratagems.enable_terminator_storm(state)
			if selected_detachment == "tacticus-firestorm-force": Combat.DetachmentStratagems.enable_firestorm(state)
			if selected_detachment == "phobos-shock-force": Combat.DetachmentStratagems.enable_phobos_shock(state)
			if selected_detachment == "phobos-shadow-force": Combat.DetachmentStratagems.enable_phobos_shadow(state)
			if selected_detachment in ["gravis-linebreaker-force", "gravis-siege-force"]: Combat.DetachmentStratagems.enable_gravis(state, selected_detachment)
	if not options.get("unit_abilities", false) and ChapterRules.has_current_reference_marines(state):
		var resolved_chapter_result := ChapterRules.resolve_and_apply(state, marine_doctrine_input, marine_chapter_selections)
		if not str(resolved_chapter_result.get("error", "")).is_empty(): return {"error": str(resolved_chapter_result.error)}
		if not reports.is_empty(): state.saved_army_setup.options.marine_chapters = resolved_chapter_result.selections.duplicate(true)
	for owner in [1, 2]:
		var owner_assigned := DetachmentStateScript.normalize_ids(marine_doctrine_input.get(owner, marine_doctrine_input.get(str(owner), "none")))
		if owner_assigned.is_empty(): owner_assigned = ["none"]
		for assigned: String in owner_assigned:
			var chapter_error := Combat.Doctrines.chapter_restriction_error(state, assigned, owner)
			if not chapter_error.is_empty(): return {"error": chapter_error}
	if options.get("official_mission", false):
		var mission_extra := {
			"secondary_mode": secondary_mode,
			"tactical_deck_seed": int(options.get("tactical_deck_seed", 1)),
			"mission_twist": mission_twist,
			"underdog_bonus": underdog_bonus,
			"simultaneous_sealed_disposition": simultaneous_sealed,
		}
		if secondary_cards != null: mission_extra["secondary_cards"] = secondary_cards
		var requested_map := str(options.get("deployment_map_id", ""))
		Combat.Mission.enable(state, terrain_layout, primary_mission, secondary_pair, primary_missions, force_dispositions, primary_overrides, bool(sealed_force_disposition_reveal), requested_map, custom_battlefield, mission_extra)
		if secondary_mode == MissionDeck.MODE_FIXED and not defer_secondary_target_check:
			for owner in [1, 2]:
				var owner_cards := Combat.Mission.secondary_cards_for_player(state, owner)
				if "bring-it-down" in owner_cards and not Combat.Mission.has_bring_it_down_roster_target(state, owner):
					return {"error": "Bring It Down requires each opposing roster to include at least one model with 10 or more Wounds."}
				if "a-grievous-blow" in owner_cards and not Combat.Mission.has_grievous_blow_roster_target(state, owner):
					return {"error": "A Grievous Blow requires each opposing roster to include at least one unit with a starting strength of 13 or more models."}
		if not reports.is_empty():
			state.saved_army_setup.options.official_mission = true
			state.saved_army_setup.options.deployment_map_id = str(state.mission.get("deployment_map_id", Combat.Mission.DEFAULT_DEPLOYMENT_MAP))
			state.saved_army_setup.options.terrain_layout = str(state.mission.get("terrain_layout", terrain_layout))
			state.saved_army_setup.options.primary_mission = primary_mission
			state.saved_army_setup.options.primary_missions = primary_missions.duplicate(true)
			state.saved_army_setup.options.primary_overrides = state.mission.primary_overrides.duplicate(true)
			if not force_dispositions.is_empty(): state.saved_army_setup.options.force_dispositions = force_dispositions.duplicate(true)
			if sealed_force_disposition_reveal: state.saved_army_setup.options.sealed_force_disposition_reveal = true
			if simultaneous_sealed: state.saved_army_setup.options.simultaneous_sealed_disposition = true
			state.saved_army_setup.options.secondary_pair = str(state.mission.get("secondary_pair", secondary_pair))
			if secondary_mode != MissionDeck.MODE_FIXED: state.saved_army_setup.options.secondary_mode = secondary_mode
			if secondary_cards != null: state.saved_army_setup.options.secondary_cards = secondary_cards.duplicate(true)
			if options.has("tactical_deck_seed"): state.saved_army_setup.options.tactical_deck_seed = int(options.tactical_deck_seed)
			if mission_twist != MissionTwists.DEFAULT_TWIST: state.saved_army_setup.options.mission_twist = mission_twist
			if underdog_bonus: state.saved_army_setup.options.underdog_bonus = true
	if options.get("checked_rosters", false):
		Combat.RosterValidation.enable(state, reports)
		state.saved_army_setup.options.checked_rosters = true
	if bool(options.get("enforce_full_legality", false)) or str(options.get("legality_mode", "")) == "matched_play":
		state.enforce_full_legality = true
	var manifest_options := {
		"manual_allocation": manual, "varied_equipment": varied, "core_stratagems": core,
		"movement_rerolls": movement_rerolls, "attack_rerolls": attack_rerolls,
		"save_rerolls": save_rerolls, "damage_rerolls": damage_rerolls,
		"hazard_rerolls": hazard_rerolls, "escape_rerolls": escape_rerolls,
		"count_rerolls": count_rerolls, "terrain_layout": terrain_layout,
		"legacy_necron_reference": bool(options.get("legacy_necron_reference", false))
	}
	if options.has("training_scenario_id"):
		if options.training_scenario_id != Training.Tactical.ID or not Training.Tactical.matches(state): return {"error": "The tactical scenario requires its versioned current Marine formations."}
		state.saved_army_setup.options.training_scenario_id = Training.Tactical.ID
	Combat.Doctrines.apply_detachment_roster_keywords(state)
	for multi_owner: Variant in multi_detachments:
		var multi_list: Array[String] = DetachmentStateScript.normalize_ids(multi_detachments[multi_owner])
		if multi_list.size() > 1:
			DetachmentStateScript.register_owner_detachments(state, int(multi_owner), multi_list)
	var votann_detachments: Dictionary = {}
	var requested_lov := str(options.get("votann_detachment", "needgaard-oathband"))
	for owner in [1, 2]:
		if VotannRules.is_votann_player(state, owner):
			var v_dets: Array[String] = DetachmentStateScript.normalize_ids(multi_detachments.get(owner, [requested_lov]))
			votann_detachments[owner] = v_dets[0] if not v_dets.is_empty() else requested_lov
	if not votann_detachments.is_empty():
		VotannRules.enable(state, votann_detachments)
	var drukhari_detachments: Dictionary = {}
	var requested_dru := str(options.get("drukhari_detachment", "skysplinter-assault"))
	for owner in [1, 2]:
		if DrukhariRules.is_drukhari_player(state, owner):
			var d_dets: Array[String] = DetachmentStateScript.normalize_ids(multi_detachments.get(owner, [requested_dru]))
			drukhari_detachments[owner] = d_dets[0] if not d_dets.is_empty() else requested_dru
	if not drukhari_detachments.is_empty():
		DrukhariRules.enable(state, drukhari_detachments)
	var ec_detachments: Dictionary = {}
	var requested_ec := str(options.get("emperors_children_detachment", "mercurial-host"))
	for owner: int in [1, 2]:
		if EmperorsChildrenRules.is_emperors_children_player(state, owner):
			var ec_dets: Array[String] = DetachmentStateScript.normalize_ids(multi_detachments.get(owner, [requested_ec]))
			ec_detachments[owner] = ec_dets[0] if not ec_dets.is_empty() else requested_ec
	if not ec_detachments.is_empty():
		EmperorsChildrenRules.enable(state, ec_detachments)
	var gsc_detachments: Dictionary = {}
	var requested_gsc := str(options.get("genestealer_cults_detachment", "host-of-ascension"))
	for owner: int in [1, 2]:
		if GenestealerCultsRules.is_genestealer_cults_player(state, owner):
			var gsc_dets: Array[String] = DetachmentStateScript.normalize_ids(multi_detachments.get(owner, [requested_gsc]))
			gsc_detachments[owner] = gsc_dets[0] if not gsc_dets.is_empty() else requested_gsc
	if not gsc_detachments.is_empty():
		GenestealerCultsRules.enable(state, gsc_detachments)
	var gk_detachments: Dictionary = {}
	var requested_gk := str(options.get("grey_knights_detachment", "brotherhood-strike"))
	for owner: int in [1, 2]:
		if GreyKnightsRules.is_grey_knights_player(state, owner):
			var gk_dets: Array[String] = DetachmentStateScript.normalize_ids(multi_detachments.get(owner, [requested_gk]))
			gk_detachments[owner] = gk_dets[0] if not gk_dets.is_empty() else requested_gk
	if not gk_detachments.is_empty():
		GreyKnightsRules.enable(state, gk_detachments)
	var ac_detachments: Dictionary = {}
	var requested_ac := str(options.get("adeptus_custodes_detachment", "lions-of-the-emperor"))
	for owner: int in [1, 2]:
		if AdeptusCustodesRules.is_adeptus_custodes_player(state, owner):
			var ac_dets: Array[String] = DetachmentStateScript.normalize_ids(multi_detachments.get(owner, [requested_ac]))
			ac_detachments[owner] = ac_dets[0] if not ac_dets.is_empty() else requested_ac
	if not ac_detachments.is_empty():
		AdeptusCustodesRules.enable(state, ac_detachments)
	var necron_det := str(options.get("necron_detachment", "awakened-dynasty"))
	var necron_owners := {}
	var canoptek_owners := {}
	for owner: int in [1, 2]:
		if Combat.Reanimation.necron_army(state, owner):
			var n_dets: Array[String] = DetachmentStateScript.normalize_ids(multi_detachments.get(owner, [necron_det]))
			if n_dets.is_empty(): n_dets = [necron_det]
			necron_owners[owner] = n_dets[0]
			if CanoptekCourt.DETACHMENT_ID in n_dets:
				canoptek_owners[owner] = CanoptekCourt.DETACHMENT_ID
	if not necron_owners.is_empty():
		NecronRules.enable(state, necron_owners)
	if not canoptek_owners.is_empty():
		CanoptekCourt.enable(state, canoptek_owners)
	var ork_det := str(options.get("ork_detachment", "war-horde"))
	var ork_owners := {}
	var green_tide_owners := {}
	for owner: int in [1, 2]:
		for sq_id: Variant in state.get("squads", {}):
			if int(state.squads[sq_id].get("owner", -1)) == owner and not bool(state.squads[sq_id].get("allied_unit", false)) and OrksWaaagh.is_ork_squad(state, int(sq_id)):
				var o_dets: Array[String] = DetachmentStateScript.normalize_ids(multi_detachments.get(owner, [ork_det]))
				if o_dets.is_empty(): o_dets = [ork_det]
				ork_owners[owner] = o_dets[0]
				if GreenTide.DETACHMENT_ID in o_dets:
					green_tide_owners[owner] = GreenTide.DETACHMENT_ID
				break
	if not ork_owners.is_empty():
		OrksRules.enable(state, ork_owners)
	if not green_tide_owners.is_empty():
		GreenTide.enable(state, green_tide_owners)
	var ik_det := str(options.get("imperial_knights_detachment", "valourstrike-lance"))
	var ik_owners := {}
	for owner: int in [1, 2]:
		for sq_id: Variant in state.get("squads", {}):
			if int(state.squads[sq_id].get("owner", -1)) == owner and not bool(state.squads[sq_id].get("allied_unit", false)) and ImperialKnightsRules.is_imperial_knights_squad(state, int(sq_id)):
				var ik_dets: Array[String] = DetachmentStateScript.normalize_ids(multi_detachments.get(owner, [ik_det]))
				if SpearheadAtArms.DETACHMENT_ID in ik_dets:
					ik_owners[owner] = SpearheadAtArms.DETACHMENT_ID
				break
	if not ik_owners.is_empty():
		SpearheadAtArms.enable(state, ik_owners)
	var ck_det := str(options.get("chaos_knights_detachment", "traitoris-lance"))
	var ck_owners := {}
	for owner: int in [1, 2]:
		for sq_id: Variant in state.get("squads", {}):
			if int(state.squads[sq_id].get("owner", -1)) == owner and not bool(state.squads[sq_id].get("allied_unit", false)) and ChaosKnightsRules.is_chaos_knights_squad(state, int(sq_id)):
				var ck_dets: Array[String] = DetachmentStateScript.normalize_ids(multi_detachments.get(owner, [ck_det]))
				if LordsOfDread.DETACHMENT_ID in ck_dets:
					ck_owners[owner] = LordsOfDread.DETACHMENT_ID
				break
	if not ck_owners.is_empty():
		LordsOfDread.enable(state, ck_owners)
	var registry_options := options.duplicate(true)
	if not multi_detachments.is_empty():
		registry_options["detachments"] = multi_detachments.duplicate(true)
	FactionRegistry.enable_faction_rules(state, registry_options)
	MatchManifest.seal(state, options, reports, manifest_options, ID)
	Deployment.begin(state)
	var saved_declaration_error := _apply_saved_warlords(state, options.get("army_declarations", {}))
	if not saved_declaration_error.is_empty(): return {"error": saved_declaration_error}
	Combat.Awakened.begin_setup(state)
	return state

static func _apply_saved_warlords(state: Dictionary, declarations: Variant) -> String:
	if not declarations is Dictionary: return "Saved army declarations must be a per-player map."
	if declarations.is_empty(): return ""
	if not Combat.UnitAbilities.enabled(state): return "Saved Warlord or attachment choices require current unit abilities in this match."
	for raw_owner: Variant in declarations:
		var owner := int(raw_owner)
		if owner not in [1, 2]: return "Saved Warlord declarations must belong to Player 1 or Player 2."
		var declaration: Variant = declarations[raw_owner]
		if not declaration is Dictionary or declaration.is_empty() or declaration.size() > 2:
			return "Player %d has invalid saved army declarations." % owner
		for declaration_key: Variant in declaration:
			if str(declaration_key) not in ["warlord", "attachments"]: return "Player %d has an unsupported saved army declaration." % owner
		if declaration.has("warlord") and not declaration.warlord is Dictionary: return "Player %d's saved Warlord reference is invalid." % owner
		var attachments: Variant = declaration.get("attachments", [])
		if not attachments is Array or attachments.size() > 100: return "Player %d's saved Leader assignments are invalid." % owner
		var setup_players: Array = state.unit_abilities.get("setup_players", []).duplicate()
		state.unit_abilities.setup_players = [1] if owner == 2 else []
		var harmless_roll := func(_count: int) -> int: return 1
		for attachment: Variant in attachments:
			if not attachment is Dictionary or attachment.size() != 2 or not attachment.get("leader", null) is Dictionary or not attachment.get("target_unit_index", null) is int:
				return "Player %d has an invalid saved Leader assignment." % owner
			var leader_ref: Dictionary = attachment.leader
			if leader_ref.size() != 2 or not leader_ref.get("unit_index", null) is int or not leader_ref.get("model_index", null) is int:
				return "Player %d's saved Leader miniature reference is invalid." % owner
			var leader_unit_index := int(leader_ref.unit_index)
			var leader_model_index := int(leader_ref.model_index)
			var target_unit_index := int(attachment.target_unit_index)
			if min(leader_unit_index, leader_model_index, target_unit_index) < 0: return "Player %d's saved Leader assignment is outside the selected army." % owner
			var leader_squad := owner + leader_unit_index * 2
			var leader_model := leader_squad * 100 + leader_model_index
			var target_squad := owner + target_unit_index * 2
			if not state.squads.has(leader_squad) or not state.units.has(leader_model) or not state.squads.has(target_squad) or int(state.units[leader_model].get("owner", -1)) != owner:
				return "Player %d's saved Leader assignment no longer maps to the selected army." % owner
			var attach_choice: Dictionary = {}
			for candidate: Dictionary in Combat.UnitActions.choices(state, owner):
				if str(candidate.get("action", "")) == "attach" and int(candidate.get("model", -1)) == leader_model and int(candidate.get("target", -1)) == target_squad:
					attach_choice = candidate
					break
			if attach_choice.is_empty(): return "Player %d's saved Leader or Support assignment is not legal under the current army rules. Review the Battle Formation tab." % owner
			var attachment_result: Dictionary = Combat.UnitActions.apply(state, owner, attach_choice, Vector2.ZERO, harmless_roll)
			if not str(attachment_result.get("error", "")).is_empty(): return "Player %d's saved Leader assignment could not be applied: %s" % [owner, str(attachment_result.error)]
		if declaration.has("warlord"):
			var reference: Dictionary = declaration.warlord
			if reference.size() != 2 or not reference.get("unit_index", null) is int or not reference.get("model_index", null) is int:
				return "Player %d's saved Warlord reference is invalid." % owner
			var unit_index := int(reference.unit_index)
			var model_index := int(reference.model_index)
			if unit_index < 0 or model_index < 0: return "Player %d's saved Warlord reference is outside the selected army." % owner
			var squad := owner + unit_index * 2
			var model := squad * 100 + model_index
			if not state.units.has(model) or int(state.units[model].get("owner", -1)) != owner:
				return "Player %d's saved Warlord no longer maps to the selected army." % owner
			var choice: Dictionary = {}
			for candidate: Dictionary in Combat.UnitActions.choices(state, owner):
				if str(candidate.get("action", "")) == "warlord" and int(candidate.get("model", -1)) == model:
					choice = candidate
					break
			if choice.is_empty(): return "Player %d's saved Warlord is not available under the current army rules. Review the army before starting." % owner
			var applied: Dictionary = Combat.UnitActions.apply(state, owner, choice, Vector2.ZERO, harmless_roll)
			if not str(applied.get("error", "")).is_empty(): return "Player %d's saved Warlord could not be applied: %s" % [owner, str(applied.error)]
		state.unit_abilities.setup_players = setup_players
	return ""

static func waiting(options: Dictionary) -> Dictionary:
	var lobby_options := options.duplicate(true)
	lobby_options.erase("custom_battlefield")
	if Combat.Terrain.is_custom_layout_id(str(lobby_options.get("terrain_layout", ""))):
		lobby_options["terrain_layout"] = Combat.Mission.DEFAULT_TERRAIN_LAYOUT if bool(lobby_options.get("official_mission", false)) else Combat.Terrain.DEFAULT_LAYOUT
	var state := initial_state(lobby_options, {}, true, true)
	if state.has("error"): return state
	if options.get("checked_rosters", false): state.erase("saved_army_setup")
	state.phase = "army_selection"
	state.pack_hash = (str(state.pack_hash) + ":saved-army-lobby-v1").sha256_text()
	state.ready_armies = []
	return state

static func from_setup(setup: Variant) -> Dictionary:
	if not setup is Dictionary or setup.size() != 3 or setup.get("schema_version") != 1 or not setup.get("options") is Dictionary or not setup.get("armies") is Dictionary: return {"error": "Invalid public training setup."}
	return initial_state(setup.options, setup.armies)

static func _faction_for_definition(definition_id: String) -> String:
	return FactionRegistry.faction_for_definition(definition_id, "Space Marines")

static func _saved_equipment_lock_key(faction: String) -> String:
	return FactionRegistry.saved_equipment_lock_key(faction)

static func _current_reference_setup(selections: Dictionary, legacy_necron_reference: bool = false) -> bool:
	if selections.size() != 2: return false
	var has_necrons := false
	for owner in [1, 2]:
		var selection: Variant = selections.get(owner, selections.get(str(owner), {}))
		if not selection is Dictionary: return false
		var selection_dict: Dictionary = selection
		if int(selection_dict.get("schema_version", 0)) != 2: return false
		var faction: String = str(selection_dict.get("faction", ""))
		if faction == "Necrons":
			has_necrons = true
		elif not FactionRegistry.has_faction(faction):
			return false
	if has_necrons and legacy_necron_reference: return false
	return true

static func _materialize_mixed(state: Dictionary, original: Dictionary, report: Dictionary, owner: int) -> void:
	var index := 0
	var priced_counts: Dictionary = {}
	var formation_unit_count: int = int(report.get("unit_count", 1))
	for entry: Dictionary in report.selection.entries:
		var resolved: Dictionary = report.definitions[entry.definition_id]
		var configuration_key := Training.Capabilities.configuration_key(entry)
		resolved = report.get("configurations", {}).get(configuration_key, resolved)
		var spec: Dictionary = resolved.spec
		for copy in range(entry.copies):
			var squad := owner + index * 2
			var group: Dictionary = original.squads[spec.template].duplicate(true)
			group.name = resolved.unit.name + " %d" % (copy + 1)
			group.training_cost = resolved.cost
			var pricing: Dictionary = report.get("configuration_pricing", {}).get(configuration_key, {})
			if not pricing.is_empty():
				group.training_cost = Training.Roster.tiered_cost(pricing.standard, pricing.third_plus, 1, int(priced_counts.get(entry.definition_id, 0)), pricing.fourth_plus, pricing.second_plus)
				group.training_cost_from_roster = true
			priced_counts[entry.definition_id] = int(priced_counts.get(entry.definition_id, 0)) + 1
			group.enhancement_id = str(entry.get("enhancement_id", ""))
			group.owner = owner
			var entry_faction := _faction_for_definition(str(entry.definition_id))
			var is_allied := entry_faction != str(report.selection.faction)
			group.faction = entry_faction
			group.allied_unit = is_allied
			group.starting_strength = int(entry.models)
			group.stats = resolved.unit.stats.duplicate(true)
			group.weapon = resolved.weapons.gun.duplicate(true)
			group.melee_weapon = resolved.weapons.blade.duplicate(true)
			group.disabled_abilities = resolved.unsupported_abilities.duplicate()
			if entry.definition_id == "40kdc:11e:adeptus-astartes:reiver-squad" and entry.has("reiver_loadouts"):
				var reiver_loadout: Dictionary = entry.reiver_loadouts[copy]
				group.reiver_grav_chutes = bool(reiver_loadout.get("reiver_grav_chutes", false))
				group.reiver_grapnel_launchers = bool(reiver_loadout.get("reiver_grapnel_launchers", false))
				group.reiver_loadout_locked = true
			if entry.has("saved_unit_loadouts"):
				group.saved_unit_equipment = entry.saved_unit_loadouts[copy].duplicate(true)
				group.saved_unit_definition_id = str(entry.definition_id)
			state.squads[squad] = group
			var spacing: float = maxf(1.3, float(resolved.unit.base.radius_inches) * 2.0 + 0.1)
			if entry.definition_id == "40kdc:11e:adeptus-astartes:wolf-scouts": spacing = maxf(spacing, 60.0 / 25.4 + 0.1)
			var rows := 3 if int(entry.models) == 5 else 5
			for model in range(entry.models):
				var unit: Dictionary = original.units[int(spec.template) * 100].duplicate(true)
				unit.owner = owner
				unit.squad = squad
				unit.definition_id = entry.definition_id
				unit.allied_unit = is_allied
				unit.enhancement_id = group.enhancement_id if model == 0 else ""
				if spec.get("current_reference", false): unit.sergeant = model == 0 and entry.definition_id not in ["40kdc:11e:adeptus-astartes:company-heroes", "40kdc:11e:adeptus-astartes:victrix-honour-guard", "40kdc:11e:adeptus-astartes:crusader-squad", "40kdc:11e:adeptus-astartes:sword-brethren-squad", "40kdc:11e:adeptus-astartes:fortis-kill-team", "40kdc:11e:adeptus-astartes:spectrus-kill-team", "40kdc:11e:adeptus-astartes:indomitor-kill-team", "40kdc:11e:adeptus-astartes:decimus-kill-team", "40kdc:11e:adeptus-astartes:talonstrike-kill-team", "40kdc:11e:adeptus-astartes:wolf-scouts"]
				if entry.definition_id == "40kdc:11e:adeptus-astartes:intercessor-squad" and unit.get("sergeant", false):
					unit.intercessor_rifle_choice = str(entry.get("intercessor_rifle_choice", "bolt-rifle"))
					unit.intercessor_melee_choice = str(entry.get("intercessor_melee_choice", "knives-and-fists"))
				if entry.definition_id == "40kdc:11e:adeptus-astartes:intercessor-squad":
					unit.intercessor_grenade_launcher = false
					var launcher_loadouts: Variant = entry.get("intercessor_grenade_launcher_loadouts", [])
					if launcher_loadouts is Array and copy < launcher_loadouts.size() and launcher_loadouts[copy] is Array and model < launcher_loadouts[copy].size():
						unit.intercessor_grenade_launcher = bool(launcher_loadouts[copy][model])
				if entry.definition_id == "40kdc:11e:adeptus-astartes:eliminator-squad" and model == 0 and entry.has("eliminator_sergeant_loadouts"):
					var eliminator_loadouts: Array = entry.eliminator_sergeant_loadouts
					unit.eliminator_sergeant_weapon_choice = str(eliminator_loadouts[copy])
				if entry.definition_id == "40kdc:11e:adeptus-astartes:eliminator-squad" and model > 0 and entry.has("eliminator_trooper_loadouts"):
					var trooper_loadouts: Array = entry.eliminator_trooper_loadouts[copy]
					unit.eliminator_trooper_weapon_choice = str(trooper_loadouts[model - 1])
				if entry.definition_id == "40kdc:11e:adeptus-astartes:outrider-squad" and entry.has("outrider_loadouts"):
					var outrider_loadouts: Array = entry.outrider_loadouts
					var outrider_loadout: Dictionary = outrider_loadouts[copy]
					var plasma_choices: Array = outrider_loadout.plasma_pistol_choices
					unit.outrider_plasma_pistol = bool(plasma_choices[model])
					if model == 0: unit.outrider_melee_choice = str(outrider_loadout.sergeant_melee_choice)
					unit.outrider_loadout_locked = true
				if entry.definition_id == "40kdc:11e:adeptus-astartes:ravenwing-darkshroud" and entry.has("ravenwing_darkshroud_loadouts"):
					var darkshroud_loadouts: Array = entry.ravenwing_darkshroud_loadouts
					unit.ravenwing_darkshroud_assault_cannon = str(darkshroud_loadouts[copy]) == "assault-cannon"
					unit.ravenwing_darkshroud_loadout_locked = true
				if entry.definition_id == "40kdc:11e:adeptus-astartes:land-speeder" and entry.has("land_speeder_loadouts"):
					var land_speeder_loadouts: Array = entry.land_speeder_loadouts
					unit.land_speeder_pyrecannon = str(land_speeder_loadouts[copy]) == "pyrecannon"
					unit.land_speeder_loadout_locked = true
				if entry.has("saved_model_loadouts"):
					unit.saved_equipment_model_index = model
					var saved_copy_loadout: Variant = entry.saved_model_loadouts[copy]
					if saved_copy_loadout is Array and model < saved_copy_loadout.size() and saved_copy_loadout[model] is Dictionary:
						unit.saved_model_equipment = saved_copy_loadout[model].duplicate(true)
					elif saved_copy_loadout is Dictionary:
						unit.saved_model_equipment = saved_copy_loadout.duplicate(true)
				if entry.definition_id == "40kdc:11e:adeptus-astartes:land-speeder-vengeance" and entry.has("land_speeder_vengeance_loadouts"):
					var vengeance_loadouts: Array = entry.land_speeder_vengeance_loadouts
					unit.land_speeder_vengeance_assault_cannon = str(vengeance_loadouts[copy]) == "assault-cannon"
					unit.land_speeder_vengeance_loadout_locked = true
				if entry.definition_id == "40kdc:11e:adeptus-astartes:baal-predator" and entry.has("baal_predator_loadouts"):
					var baal_loadouts: Array = entry.baal_predator_loadouts
					var baal_loadout: Dictionary = baal_loadouts[copy]
					unit.baal_predator_primary_cannon = str(baal_loadout.get("baal_predator_primary_cannon", "twin-assault-cannon"))
					unit.baal_predator_sponson_package = str(baal_loadout.get("baal_predator_sponson_package", "none"))
					unit.baal_predator_storm_bolter = bool(baal_loadout.get("baal_predator_storm_bolter", false))
					unit.baal_predator_hunter_killer_missile = bool(baal_loadout.get("baal_predator_hunter_killer_missile", false))
					unit.baal_predator_loadout_locked = true
				if entry.definition_id == "40kdc:11e:adeptus-astartes:predator-destructor" and entry.has("predator_destructor_loadouts"):
					var destructor_loadouts: Array = entry.predator_destructor_loadouts
					var destructor_loadout: Dictionary = destructor_loadouts[copy]
					unit.predator_destructor_heavy_bolters = bool(destructor_loadout.get("predator_destructor_heavy_bolters", false))
					unit.predator_destructor_hunter_killer_missile = bool(destructor_loadout.get("predator_destructor_hunter_killer_missile", false))
					unit.predator_destructor_storm_bolter = bool(destructor_loadout.get("predator_destructor_storm_bolter", false))
					unit.predator_destructor_loadout_locked = true
				if entry.definition_id == "40kdc:11e:adeptus-astartes:predator-annihilator" and entry.has("predator_annihilator_loadouts"):
					var annihilator_loadouts: Array = entry.predator_annihilator_loadouts
					var annihilator_loadout: Dictionary = annihilator_loadouts[copy]
					unit.predator_annihilator_heavy_bolters = bool(annihilator_loadout.get("predator_annihilator_heavy_bolters", false))
					unit.predator_annihilator_hunter_killer_missile = bool(annihilator_loadout.get("predator_annihilator_hunter_killer_missile", false))
					unit.predator_annihilator_storm_bolter = bool(annihilator_loadout.get("predator_annihilator_storm_bolter", false))
					unit.predator_annihilator_loadout_locked = true
				if entry.definition_id == "40kdc:11e:adeptus-astartes:hellblaster-squad" and entry.has("hellblaster_sergeant_pistol_loadouts") and model == 0:
					unit.hellblaster_sergeant_pistol_choice = str(entry.hellblaster_sergeant_pistol_loadouts[copy])
					unit.hellblaster_loadout_locked = true
				if entry.definition_id == "40kdc:11e:adeptus-astartes:assault-intercessor-squad" and entry.has("assault_intercessor_sergeant_loadouts") and model == 0:
					var assault_intercessor_loadouts: Array = entry.assault_intercessor_sergeant_loadouts
					var assault_intercessor_loadout: Dictionary = assault_intercessor_loadouts[copy]
					unit.assault_intercessor_sergeant_pistol_choice = str(assault_intercessor_loadout.pistol_choice)
					unit.assault_intercessor_sergeant_melee_choice = str(assault_intercessor_loadout.melee_choice)
					unit.assault_intercessor_loadout_locked = true
				if entry.definition_id == "40kdc:11e:adeptus-astartes:heavy-intercessor-squad" and entry.has("heavy_intercessor_bolter_loadouts"):
					var heavy_intercessor_loadouts: Array = entry.heavy_intercessor_bolter_loadouts
					var heavy_intercessor_choices: Array = heavy_intercessor_loadouts[copy]
					unit.heavy_intercessor_saved_bolter_choice = bool(heavy_intercessor_choices[model])
				if entry.definition_id == "40kdc:11e:adeptus-astartes:inceptor-squad" and entry.has("inceptor_loadouts"):
					var inceptor_loadouts: Array = entry.inceptor_loadouts[copy]
					unit.inceptor_plasma_exterminators = str(inceptor_loadouts[model]) == "plasma-exterminators"
					unit.inceptor_loadout_locked = true
				if entry.definition_id == "40kdc:11e:adeptus-astartes:invader-atvs" and entry.has("invader_atv_loadouts"):
					var invader_atv_loadouts: Array = entry.invader_atv_loadouts[copy]
					unit.invader_atv_multi_melta = bool(invader_atv_loadouts[model])
					unit.invader_atv_loadout_locked = true
				if entry.definition_id == "40kdc:11e:adeptus-astartes:aggressor-squad" and entry.has("aggressor_loadouts"):
					var aggressor_loadouts: Array = entry.aggressor_loadouts[copy]
					unit.aggressor_saved_boltstorm_choice = bool(aggressor_loadouts[model])
					unit.aggressor_loadout_locked = true
				if entry.definition_id == "40kdc:11e:adeptus-astartes:scout-squad" and entry.has("scout_loadouts"):
					var scout_model_loadout: Dictionary = entry.scout_loadouts[copy][model]
					unit.scout_saved_gun_choice = str(scout_model_loadout.get("scout_gun", "boltgun"))
					if model == 0: unit.scout_saved_blade_choice = str(scout_model_loadout.get("scout_sergeant_blade", "combat-knife"))
					unit.scout_loadout_locked = true
				if entry.definition_id == "40kdc:11e:necrons:necron-warriors" and entry.has("necron_warrior_loadouts"):
					var warrior_loadouts: Array = entry.necron_warrior_loadouts[copy]
					unit.necron_warrior_weapon_choice = str(warrior_loadouts[model])
					unit.necron_warrior_loadout_locked = true
				if entry.definition_id == "40kdc:11e:necrons:immortals" and entry.has("immortal_loadouts"):
					var immortal_loadouts: Array = entry.immortal_loadouts[copy]
					unit.immortal_weapon_choice = str(immortal_loadouts[model])
					unit.immortal_loadout_locked = true
				if entry.definition_id == "40kdc:11e:necrons:canoptek-macrocytes" and entry.has("canoptek_macrocytes_loadouts"):
					var macrocyte_loadouts: Array = entry.canoptek_macrocytes_loadouts[copy]
					unit.canoptek_macrocytes_loadout = str(macrocyte_loadouts[model])
					unit.canoptek_macrocytes_loadout_locked = true
				if entry.definition_id == "40kdc:11e:necrons:canoptek-spyders" and entry.has("canoptek_spyders_loadouts"):
					var spyder_loadouts: Array = entry.canoptek_spyders_loadouts[copy]
					var spyder_equipment: Dictionary = spyder_loadouts[model]
					for equipment_field: Variant in spyder_equipment:
						unit[str(equipment_field)] = bool(spyder_equipment[equipment_field])
					unit.canoptek_spyders_loadout_locked = true
				if entry.definition_id == "40kdc:11e:necrons:canoptek-tomb-crawlers" and entry.has("canoptek_tomb_crawlers_loadouts"):
					var tomb_crawler_loadouts: Array = entry.canoptek_tomb_crawlers_loadouts[copy]
					var tomb_crawler_equipment: Dictionary = tomb_crawler_loadouts[model]
					unit.canoptek_tomb_crawlers_loadout = str(tomb_crawler_equipment.get("canoptek_tomb_crawlers_loadout", CanoptekTombCrawlers.GAUSS_REAPER))
					unit.canoptek_tomb_crawlers_loadout_locked = true
				if entry.definition_id == "40kdc:11e:necrons:annihilation-barge" and entry.has("necron_annihilation_barge_loadouts"):
					var barge_loadouts: Array = entry.necron_annihilation_barge_loadouts[copy]
					var barge_choice := str(barge_loadouts[model])
					var barge_error := NecronVehicleLoadouts.prepare_model(unit, entry.definition_id, barge_choice)
					if not barge_error.is_empty(): state.setup_error = barge_error
				if entry.definition_id == "40kdc:11e:necrons:monolith" and entry.has("necron_monolith_loadouts"):
					var monolith_loadouts: Array = entry.necron_monolith_loadouts[copy]
					var monolith_choice := str(monolith_loadouts[model])
					var monolith_error := NecronVehicleLoadouts.prepare_model(unit, entry.definition_id, monolith_choice)
					if not monolith_error.is_empty(): state.setup_error = monolith_error
				if entry.definition_id == "40kdc:11e:adeptus-astartes:company-heroes": unit.company_heroes_model = model
				if entry.definition_id == "40kdc:11e:adeptus-astartes:grey-hunters": unit.grey_hunters_model = model
				if entry.definition_id == "40kdc:11e:adeptus-astartes:spectrus-kill-team": unit.spectrus_kill_team_model = model
				if entry.definition_id == "40kdc:11e:adeptus-astartes:fortis-kill-team":
					unit.fortis_kill_team_model = model
					unit.sergeant = model == 1
				if entry.definition_id == "40kdc:11e:adeptus-astartes:talonstrike-kill-team":
					unit.talonstrike_kill_team_model = model
					unit.sergeant = model == 0
					unit.talonstrike_sergeant_melee = "chainsword"
					unit.talonstrike_sergeant_ranged = "heavy-bolt-pistol"
					unit.talonstrike_intercessor_plasma_pistol = false
					unit.talonstrike_plasma_exterminator = false
				if entry.definition_id == "40kdc:11e:adeptus-astartes:decimus-kill-team":
					var decimus_roles: Array = resolved.get("decimus_roles", [])
					unit.decimus_kill_team_model = model
					unit.decimus_kill_team_role = str(decimus_roles[model]) if model < decimus_roles.size() else ""
					unit.sergeant = unit.decimus_kill_team_role == "sergeant"
				if entry.definition_id == "40kdc:11e:adeptus-astartes:indomitor-kill-team": unit.indomitor_kill_team_model = model
				if entry.definition_id == "40kdc:11e:adeptus-astartes:chaplain-grimaldus": unit.chaplain_grimaldus_model = model
				if entry.definition_id == "40kdc:11e:adeptus-astartes:victrix-honour-guard":
					unit.victrix_honour_guard_model = model
					var role_choices: Array = resolved.get("victrix_roles", [])
					if role_choices.is_empty():
						role_choices = ["chapter-ancient", "chapter-champion"]
						while role_choices.size() < int(entry.models): role_choices.append("victrix-honour-guard")
					if model < role_choices.size(): unit.victrix_honour_guard_role = str(role_choices[model])
				if entry.definition_id == "40kdc:11e:adeptus-astartes:wardens-of-ultramar": unit.wardens_model = model
				if entry.definition_id == "40kdc:11e:adeptus-astartes:crusader-squad": unit.crusader_squad_model = model
				if entry.definition_id == "40kdc:11e:adeptus-astartes:sword-brethren-squad": unit.sword_brethren_model = model
				if entry.definition_id == "40kdc:11e:adeptus-astartes:ravenwing-command-squad": unit.ravenwing_command_squad_model = model
				if entry.definition_id == "40kdc:11e:adeptus-astartes:wolf-scouts": unit.wolf_scouts_model = model
				if entry.definition_id == "40kdc:11e:adeptus-astartes:wolf-guard-headtakers":
					var headtaker_roles: Array = resolved.get("wolf_guard_headtaker_roles", [])
					unit.wolf_guard_headtaker_model = model
					unit.wolf_guard_headtaker_role = str(headtaker_roles[model]) if model < headtaker_roles.size() else ""
					unit.wolf_guard_headtaker_storm_shield = false
				if entry.definition_id.contains(":leagues-of-votann:") or entry.definition_id.contains(":drukhari:") or entry.definition_id.contains(":emperors-children:"):
					unit.saved_equipment_model_index = model
				unit.keywords = resolved.unit.keywords.duplicate()
				unit.movement = group.stats.movement_inches
				unit.wounds = int(group.stats.wounds)
				unit.max_wounds = int(group.stats.wounds)
				BaseGeometry.apply_unit_base(unit, resolved.unit.base)
				# Center the formation on the models actually fielded: using
				# the full row count for 1-2 model units offset lone large
				# bases by -2*spacing, which could push them off-board.
				var rows_used := mini(rows, int(entry.models))
				unit.position = Vector2((-12.0 - floori(float(model) / rows) * spacing) if owner == 1 else (12.0 + floori(float(model) / rows) * spacing), (model % rows - (rows_used - 1) / 2.0) * spacing + (index - (formation_unit_count - 1) / 2.0) * (7.0 if formation_unit_count <= 5 else 28.0 / float(maxi(1, formation_unit_count - 1))))
				if model == 0 and resolved.weapons.has("sergeant"):
					unit.melee_weapons = [{"id": "sergeant-power-weapon", "profiles": {"standard": resolved.weapons.sergeant.duplicate(true)}}]
				state.units[squad * 100 + model] = unit
			index += 1

static var _preview_offsets_cache: Array[Vector2] = []

static func _snap_all_preview_squads_clear_of_terrain(state: Dictionary) -> void:
	for owner: int in [1, 2]:
		var squads_for_owner: Dictionary = {}
		var units_value: Variant = state.get("units", {})
		if not units_value is Dictionary:
			continue
		var units_dict: Dictionary = units_value
		var unit_ids: Array = units_dict.keys()
		unit_ids.sort()
		for id_variant: Variant in unit_ids:
			var model_id := int(id_variant)
			var unit: Variant = units_dict.get(model_id, null)
			if not unit is Dictionary:
				continue
			var unit_dict: Dictionary = unit
			if int(unit_dict.get("owner", -1)) != owner or int(unit_dict.get("wounds", 0)) <= 0 or not bool(unit_dict.get("on_battlefield", true)):
				continue
			var squad_id := int(unit_dict.get("squad", -1))
			if not squads_for_owner.has(squad_id):
				squads_for_owner[squad_id] = []
			var squad_list: Array = squads_for_owner[squad_id]
			squad_list.append(model_id)
		var squad_keys: Array = squads_for_owner.keys()
		squad_keys.sort()
		for squad_key: Variant in squad_keys:
			var squad_models_value: Variant = squads_for_owner[squad_key]
			var squad_models: Array = squad_models_value if squad_models_value is Array else []
			_snap_preview_squad_clear_of_terrain(state, owner, squad_models)

static func _preview_offsets() -> Array[Vector2]:
	if not _preview_offsets_cache.is_empty():
		return _preview_offsets_cache
	var offsets: Array[Vector2] = []
	var steps := 32
	for ix in range(-steps, steps + 1):
		for iy in range(-steps, steps + 1):
			offsets.append(Vector2(float(ix), float(iy)) * 0.5)
	offsets.sort_custom(func(a: Vector2, b: Vector2) -> bool:
		var da := a.length_squared()
		var db := b.length_squared()
		if absf(da - db) > 1e-9:
			return da < db
		if absf(a.x - b.x) > 1e-9:
			return a.x < b.x
		return a.y < b.y)
	_preview_offsets_cache = offsets
	return _preview_offsets_cache

static func _preview_terrain_obstacles(state: Dictionary, model_id: int) -> Array[PackedVector2Array]:
	var obstacles: Array[PackedVector2Array] = []
	var seen: Dictionary = {}
	var terrain_value: Variant = state.get("terrain", {})
	var terrain_dict: Dictionary = terrain_value if terrain_value is Dictionary else {}
	var areas_value: Variant = terrain_dict.get("areas", [])
	var areas_list: Array = areas_value if areas_value is Array else []
	for area_var: Variant in areas_list:
		if not area_var is Dictionary:
			continue
		var area_dict: Dictionary = area_var
		var features_value: Variant = area_dict.get("features", [])
		var features_list: Array = features_value if features_value is Array else []
		for feature_var: Variant in features_list:
			if not feature_var is Dictionary:
				continue
			var feature: Dictionary = feature_var
			if not bool(feature.get("blocks_end", false)):
				continue
			var polygon: PackedVector2Array = Terrain._feature_polygon(feature)
			if polygon.size() < 3:
				continue
			var key := "%d:%s" % [polygon.size(), str(polygon)]
			if not seen.has(key):
				seen[key] = true
				obstacles.append(polygon)
	for record: Dictionary in Terrain.movement_obstacle_records(state, model_id):
		var obstacle_polygon: Variant = record.get("polygon", PackedVector2Array())
		if obstacle_polygon is PackedVector2Array:
			var obstacle_poly: PackedVector2Array = obstacle_polygon
			if obstacle_poly.size() >= 3:
				var key2 := "%d:%s" % [obstacle_poly.size(), str(obstacle_poly)]
				if not seen.has(key2):
					seen[key2] = true
					obstacles.append(obstacle_poly)
	return obstacles

static func _preview_squad_position_clear(state: Dictionary, owner: int, unit_ids: Array, offset: Vector2, obstacles_by_model: Dictionary, board_rect: Rect2) -> bool:
	for id_variant2: Variant in unit_ids:
		var model_id := int(id_variant2)
		var unit: Dictionary = state.units[model_id]
		var candidate: Dictionary = unit.duplicate(false)
		var candidate_base: Vector2 = unit.get("position", Vector2.ZERO)
		var candidate_pos: Vector2 = candidate_base + offset
		candidate.position = candidate_pos
		if owner == 1 and candidate_pos.x > 0.0:
			return false
		if owner == 2 and candidate_pos.x < 0.0:
			return false
		if not BaseGeometry.fits_inside_rect(candidate, board_rect, 0.0):
			return false
		var obstacles_value: Variant = obstacles_by_model.get(model_id, [])
		var obstacles: Array = obstacles_value if obstacles_value is Array else []
		for obstacle_variant: Variant in obstacles:
			if obstacle_variant is PackedVector2Array and BaseGeometry.overlaps_polygon(candidate, obstacle_variant, 0.02):
				return false
	return true

static func _snap_preview_squad_clear_of_terrain(state: Dictionary, owner: int, unit_ids: Array) -> void:
	if unit_ids.is_empty():
		return
	var board_size_value: Variant = state.get("board_size", Vector2(60.0, 44.0))
	var board_size: Vector2 = board_size_value if board_size_value is Vector2 else Vector2(60.0, 44.0)
	var board_rect := Rect2(-board_size * 0.5, board_size)
	var obstacles_by_model: Dictionary = {}
	for id_variant: Variant in unit_ids:
		var model_id := int(id_variant)
		if state.units.has(model_id):
			obstacles_by_model[model_id] = _preview_terrain_obstacles(state, model_id)
	if _preview_squad_position_clear(state, owner, unit_ids, Vector2.ZERO, obstacles_by_model, board_rect):
		return
	var checked := 0
	for offset: Vector2 in _preview_offsets():
		if offset == Vector2.ZERO:
			continue
		checked += 1
		if checked > 800:
			break
		if not _preview_squad_position_clear(state, owner, unit_ids, offset, obstacles_by_model, board_rect):
			continue
		for id_variant2: Variant in unit_ids:
			var model_id2 := int(id_variant2)
			if state.units.has(model_id2):
				var unit: Dictionary = state.units[model_id2]
				var unit_position: Vector2 = unit.get("position", Vector2.ZERO)
				unit.position = unit_position + offset
		return

static func _current_loadouts(state: Dictionary, reports: Dictionary = {}) -> String:
	var cache: Dictionary = {}
	var admitted_definitions: Dictionary = {}
	var current_reference_digests: Dictionary = {}
	var marine_profiles_used := false
	for owner in [1, 2]:
		var report: Dictionary = reports.get(owner, {})
		var definitions: Dictionary = report.get("definitions", {})
		for identity: String in definitions:
			admitted_definitions["%d:%s" % [owner, identity]] = definitions[identity]
	for model: int in state.units:
		var unit: Dictionary = state.units[model]
		var source := Combat.UnitAbilities.identity(unit)
		if source not in Combat.UnitAbilities.RULES: return "Unsupported current unit profile: " + source
		if str(unit.get("definition_id", "")).begins_with("40kdc:11e:adeptus-astartes:"):
			var marine_profile := CurrentMarineProfiles.profile(source)
			if marine_profile.is_empty(): return "No current-reference fixed loadout is recorded for " + source
			var squad: int = unit.squad
			state.squads[squad].stats = marine_profile.stats.duplicate(true)
			if marine_profile.has("points") and not bool(state.squads[squad].get("training_cost_from_roster", false)): state.squads[squad].training_cost = int(marine_profile.get("points_by_models", {}).get(state.squads[squad].starting_strength, marine_profile.points))
			if not marine_profile.ranged.is_empty():
				var ranged_profiles: Dictionary = marine_profile.ranged[0].profiles
				state.squads[squad].weapon = ranged_profiles.values()[0].duplicate(true)
			else:
				state.squads[squad].weapon = {}
			if not marine_profile.melee.is_empty():
				var melee_profiles: Dictionary = marine_profile.melee[0].profiles
				state.squads[squad].melee_weapon = melee_profiles.values()[0].duplicate(true)
			else:
				state.squads[squad].melee_weapon = {}
			unit.keywords = marine_profile.keywords.duplicate()
			unit.movement = int(marine_profile.stats.movement_inches)
			unit.wounds = int(marine_profile.stats.wounds)
			unit.max_wounds = int(marine_profile.stats.wounds)
			BaseGeometry.apply_unit_base(unit, BaseGeometry.resolve_profile_base(source, marine_profile))
			unit.ranged_weapons = marine_profile.ranged.duplicate(true)
			unit.melee_weapons = marine_profile.melee.duplicate(true)
			if source == "inceptor-squad":
				var inceptor_plasma := bool(unit.get("inceptor_plasma_exterminators", false))
				var inceptor_default: Array = marine_profile.get("ranged", [])
				var inceptor_alternatives: Array = marine_profile.get("additional_weapon_profiles", {}).get("ranged", [])
				if inceptor_default.size() != 1 or str(inceptor_default[0].get("id", "")) != "assault-bolters": return "Inceptor Squad requires its source-listed Assault Bolters default profile."
				if inceptor_plasma:
					if inceptor_alternatives.size() != 1 or str(inceptor_alternatives[0].get("id", "")) != "plasma-exterminators": return "Inceptor Plasma Exterminators require their complete source-listed weapon profiles."
					unit.ranged_weapons = [inceptor_alternatives[0].duplicate(true)]
				else:
					unit.ranged_weapons = [inceptor_default[0].duplicate(true)]
				unit.inceptor_plasma_exterminators = inceptor_plasma
			if source == "aggressor-squad" and unit.has("aggressor_saved_boltstorm_choice"):
				var boltstorm := bool(unit.aggressor_saved_boltstorm_choice)
				var aggressor_ranged := CurrentMarineProfiles.aggressor_ranged(boltstorm)
				if boltstorm:
					if aggressor_ranged.size() != 2 or str(aggressor_ranged[0].get("id", "")) != "auto-boltstorm-gauntlets" or str(aggressor_ranged[1].get("id", "")) != "fragstorm-grenade-launcher": return "Aggressor Boltstorm/Fragstorm requires its complete source-listed weapon package."
				else:
					if aggressor_ranged.size() != 1 or str(aggressor_ranged[0].get("id", "")) != "flamestorm-gauntlets": return "Aggressor Squad requires its complete source-listed Flamestorm default profile."
				unit.ranged_weapons = aggressor_ranged.duplicate(true)
				if bool(unit.get("sergeant", false)): state.squads[squad].weapon = aggressor_ranged[0].profiles.values()[0].duplicate(true)
			if source == "land-speeder":
				var land_speeder_pyrecannon := bool(unit.get("land_speeder_pyrecannon", false))
				var land_speeder_ranged: Array = marine_profile.get("ranged", []).duplicate(true)
				var land_speeder_additional: Array = marine_profile.get("additional_weapon_profiles", {}).get("ranged", [])
				if land_speeder_ranged.size() != 3 or not land_speeder_ranged.any(func(weapon: Dictionary) -> bool: return str(weapon.get("id", "")) == "onslaught-gatling-cannon"):
					return "Land Speeder requires its complete source-listed Onslaught Gatling Cannon default profile."
				if land_speeder_pyrecannon:
					if land_speeder_additional.size() != 1 or str(land_speeder_additional[0].get("id", "")) != "pyrecannon":
						return "Land Speeder Pyrecannon requires its complete source-listed replacement profile."
					land_speeder_ranged = land_speeder_ranged.filter(func(weapon: Dictionary) -> bool: return str(weapon.get("id", "")) != "onslaught-gatling-cannon")
					land_speeder_ranged.append(land_speeder_additional[0].duplicate(true))
				if land_speeder_ranged.size() != 3 or land_speeder_ranged.any(func(weapon: Dictionary) -> bool: return str(weapon.get("id", "")) == "onslaught-gatling-cannon") == land_speeder_pyrecannon:
					return "Land Speeder saved cannon choice did not resolve to its source-listed weapon package."
				unit.ranged_weapons = land_speeder_ranged
				unit.land_speeder_pyrecannon = land_speeder_pyrecannon
			if source == "land-speeder-vengeance":
				var vengeance_assault_cannon := bool(unit.get("land_speeder_vengeance_assault_cannon", false))
				var vengeance_ranged: Array = marine_profile.get("ranged", []).duplicate(true)
				var vengeance_additional: Array = marine_profile.get("additional_weapon_profiles", {}).get("ranged", [])
				if vengeance_ranged.size() != 2 or not vengeance_ranged.any(func(weapon: Dictionary) -> bool: return str(weapon.get("id", "")) == "heavy-bolter"):
					return "Land Speeder Vengeance requires its source-listed Heavy Bolter default profile."
				if vengeance_assault_cannon:
					if vengeance_additional.size() != 1 or str(vengeance_additional[0].get("id", "")) != "assault-cannon":
						return "Land Speeder Vengeance Assault Cannon requires its complete source-listed replacement profile."
					vengeance_ranged = vengeance_ranged.filter(func(weapon: Dictionary) -> bool: return str(weapon.get("id", "")) != "heavy-bolter")
					vengeance_ranged.append(vengeance_additional[0].duplicate(true))
				if vengeance_ranged.size() != 2 or vengeance_ranged.any(func(weapon: Dictionary) -> bool: return str(weapon.get("id", "")) == "heavy-bolter") == vengeance_assault_cannon:
					return "Land Speeder Vengeance saved cannon choice did not resolve to its source-listed weapon package."
				unit.ranged_weapons = vengeance_ranged
				unit.land_speeder_vengeance_assault_cannon = vengeance_assault_cannon
			if source == "baal-predator" and unit.has("baal_predator_primary_cannon"):
				var baal_weapons := CurrentMarineProfiles.baal_predator_weapons(
					str(unit.get("baal_predator_primary_cannon", "twin-assault-cannon")),
					str(unit.get("baal_predator_sponson_package", "none")),
					bool(unit.get("baal_predator_storm_bolter", false)),
					bool(unit.get("baal_predator_hunter_killer_missile", false)))
				if baal_weapons.is_empty(): return "Baal Predator equipment does not resolve to a complete source-listed weapon package."
				unit.ranged_weapons = baal_weapons
				unit.baal_predator_loadout_locked = true
			if source == "predator-destructor" and unit.has("predator_destructor_heavy_bolters"):
				var destructor_weapons := CurrentMarineProfiles.predator_destructor_weapons(
					bool(unit.get("predator_destructor_heavy_bolters", false)),
					bool(unit.get("predator_destructor_hunter_killer_missile", false)),
					bool(unit.get("predator_destructor_storm_bolter", false)))
				if destructor_weapons.is_empty(): return "Predator Destructor equipment does not resolve to a complete source-listed weapon package."
				unit.ranged_weapons = destructor_weapons.ranged
				unit.melee_weapons = destructor_weapons.melee
				unit.predator_destructor_loadout_locked = true
			if source == "predator-annihilator" and unit.has("predator_annihilator_heavy_bolters"):
				var annihilator_weapons := CurrentMarineProfiles.predator_annihilator_weapons(
					bool(unit.get("predator_annihilator_heavy_bolters", false)),
					bool(unit.get("predator_annihilator_hunter_killer_missile", false)),
					bool(unit.get("predator_annihilator_storm_bolter", false)))
				if annihilator_weapons.is_empty(): return "Predator Annihilator equipment does not resolve to a complete source-listed weapon package."
				unit.ranged_weapons = annihilator_weapons.ranged
				unit.melee_weapons = annihilator_weapons.melee
				unit.predator_annihilator_loadout_locked = true
			if source == "hellblaster-squad" and unit.get("sergeant", false) and unit.has("hellblaster_sergeant_pistol_choice"):
				var pistol_choice := str(unit.hellblaster_sergeant_pistol_choice)
				if pistol_choice not in ["bolt-pistol", "plasma-pistol"]: return "Hellblaster Sergeant pistol choice is outside the local source-listed options."
				if unit.ranged_weapons.size() != 2 or str(unit.ranged_weapons[1].get("id", "")) != "bolt-pistol": return "Hellblaster Squad requires its complete local Bolt Pistol default profile."
				var pistol := CurrentMarineProfiles.hellblaster_pistol(pistol_choice == "plasma-pistol")
				if pistol.is_empty() or str(pistol.get("id", "")) != pistol_choice: return "The selected Hellblaster Sergeant pistol profile is missing from the verified local source."
				unit.ranged_weapons[1] = pistol
				unit.plasma_pistol = pistol_choice == "plasma-pistol"
				unit.hellblaster_loadout_locked = true
			if source == "assault-intercessor-squad" and unit.get("sergeant", false) and unit.has("assault_intercessor_sergeant_pistol_choice"):
				var pistol_choice := str(unit.assault_intercessor_sergeant_pistol_choice)
				var melee_choice := str(unit.assault_intercessor_sergeant_melee_choice)
				if pistol_choice not in ["heavy-bolt-pistol", "hand-flamer", "plasma-pistol"] or melee_choice not in ["chainsword", "power-fist", "power-weapon", "thunder-hammer"]: return "Assault Intercessor Sergeant equipment is outside the local source-listed options."
				if unit.ranged_weapons.size() != 1 or str(unit.ranged_weapons[0].get("id", "")) != "heavy-bolt-pistol" or unit.melee_weapons.size() != 1 or str(unit.melee_weapons[0].get("id", "")) != "chainsword": return "Assault Intercessor Sergeant requires its complete local default weapon profiles."
				var pistol := CurrentMarineProfiles.assault_intercessor_sergeant_pistol(pistol_choice)
				var melee := CurrentMarineProfiles.assault_intercessor_sergeant_melee(melee_choice)
				if pistol.is_empty() or str(pistol.get("id", "")) != pistol_choice or melee.is_empty() or str(melee.get("id", "")) != melee_choice: return "The selected Assault Intercessor Sergeant weapon profile is missing from the verified local source."
				unit.ranged_weapons = [pistol]
				unit.melee_weapons = [melee]
				unit.assault_intercessor_loadout_locked = true
			if source == "eliminator-squad" and unit.get("sergeant", false) and unit.has("eliminator_sergeant_weapon_choice"):
				var resolved_eliminator_weapon := CurrentMarineProfiles.eliminator_gun(str(unit.eliminator_sergeant_weapon_choice))
				if resolved_eliminator_weapon.is_empty(): return "Eliminator Sergeant weapon choice is not present in the verified current profile."
				unit.ranged_weapons[0] = resolved_eliminator_weapon
				unit.eliminator_sergeant_loadout_locked = true
			if source == "eliminator-squad" and not unit.get("sergeant", false) and unit.has("eliminator_trooper_weapon_choice"):
				var resolved_trooper_weapon := CurrentMarineProfiles.eliminator_gun(str(unit.eliminator_trooper_weapon_choice))
				if resolved_trooper_weapon.is_empty(): return "Eliminator trooper weapon choice is not present in the verified current profile."
				unit.ranged_weapons[0] = resolved_trooper_weapon
				unit.eliminator_trooper_loadout_locked = true
				if source == "eliminator-squad" and unit.get("sergeant", false) and unit.has("eliminator_sergeant_weapon_choice"):
					var eliminator_gun := CurrentMarineProfiles.eliminator_gun(str(unit.eliminator_sergeant_weapon_choice))
					if eliminator_gun.is_empty(): return "Eliminator Sergeant weapon choice is not present in the verified current profile."
					unit.ranged_weapons[0] = eliminator_gun
					unit.eliminator_sergeant_loadout_locked = true
			if source == "cerberus":
				unit.cerberus_optional_weapon = "none"
				unit.cerberus_optional_pair = "none"
			if source == "dreadnought":
				unit.dreadnought_primary = "assault-cannon"
				unit.dreadnought_melee_package = "dreadnought-fist"
				unit.dreadnought_secondary = "none"
			if source == "venerable-dreadnought-legends":
				unit.venerable_dreadnought_legends_primary = "assault-cannon"
				unit.venerable_dreadnought_legends_package = "fist-and-storm-bolter"
				var venerable_weapons := CurrentMarineProfiles.venerable_dreadnought_legends_weapons()
				if venerable_weapons.is_empty(): return "Venerable Dreadnought Legends requires its source-listed default weapon package."
				unit.ranged_weapons = venerable_weapons.ranged
				unit.melee_weapons = venerable_weapons.melee
			if source == "typhon":
				unit.typhon_sponsons = "none"
				unit.typhon_hull_weapon = "none"
				var typhon_weapons := CurrentMarineProfiles.typhon_weapons()
				if typhon_weapons.is_empty(): return "Typhon requires its source-listed default weapon package."
				unit.ranged_weapons = typhon_weapons.ranged
				unit.melee_weapons = typhon_weapons.melee
			if source in ["death-company-marines", "death-company-marines-with-jump-packs"]:
				unit.death_company_melee_package = "chainsword"
				unit.death_company_pistol_package = "heavy-bolt-pistol"
				unit.death_company_grenade_launcher = false
				var death_company_loadout := CurrentMarineProfiles.death_company_model_weapons(source)
				if death_company_loadout.is_empty(): return "No source-listed default loadout is recorded for " + source
				unit.ranged_weapons = death_company_loadout.ranged
				unit.melee_weapons = death_company_loadout.melee
			if marine_profile.has("transport"):
				unit.transport_profile = marine_profile.transport.duplicate(true)
			if marine_profile.has("core_abilities"):
				unit.core_abilities = marine_profile.core_abilities.duplicate(true)
			if source == "sternguard-veteran-squad" and unit.get("sergeant", false): unit.melee_weapons = [CurrentMarineProfiles.sternguard_melee("chain")]
			if source == "scout-squad":
				var scout_gun := str(unit.get("scout_saved_gun_choice", "boltgun"))
				var scout_blade := str(unit.get("scout_saved_blade_choice", "combat-knife")) if unit.get("sergeant", false) else "combat-knife"
				var scout_ranged := CurrentMarineProfiles.scout_ranged(scout_gun)
				var scout_melee := CurrentMarineProfiles.scout_melee(scout_blade)
				if scout_ranged.is_empty() or scout_melee.is_empty(): return "Scout saved equipment does not resolve to the verified local weapon profiles."
				unit.scout_gun = scout_gun
				unit.scout_blade = scout_blade
				unit.ranged_weapons = scout_ranged
				unit.melee_weapons = scout_melee
				unit.scout_loadout_locked = unit.has("scout_saved_gun_choice")
			if source == "intercessor-squad":
				unit.intercessor_melee_choice = str(unit.get("intercessor_melee_choice", "knives-and-fists"))
				unit.intercessor_rifle_choice = str(unit.get("intercessor_rifle_choice", "bolt-rifle"))
				Combat.UnitActions._intercessor_weapons(unit)
			if source == "deathwatch-veterans":
				unit.deathwatch_veteran_loadout = "default"
				unit.deathwatch_sergeant_ranged_loadout = "boltgun"
				unit.deathwatch_sergeant_melee_loadout = "power-weapon"
				unit.deathwatch_veteran_storm_shield = false
				var deathwatch_weapons := CurrentMarineProfiles.deathwatch_veteran_weapons(bool(unit.get("sergeant", false)))
				if deathwatch_weapons.is_empty(): return "Deathwatch Veterans requires its verified source-listed default loadout."
				unit.ranged_weapons = deathwatch_weapons.ranged
				unit.melee_weapons = deathwatch_weapons.melee
			if source == "blood-claws" and unit.get("sergeant", false):
				unit.blood_claws_pack_leader_pistol = "bolt-pistol"
				unit.blood_claws_pack_leader_melee = "chainsword"
				var blood_claws_weapons := CurrentMarineProfiles.blood_claws_pack_leader_weapons()
				if blood_claws_weapons.is_empty(): return "Blood Claws requires its source-listed Pack Leader default equipment."
				unit.ranged_weapons = blood_claws_weapons.ranged
				unit.melee_weapons = blood_claws_weapons.melee
			if source == "grey-hunters" and unit.get("sergeant", false):
				unit.grey_hunters_pack_leader_pistol = "bolt-pistol"
				unit.grey_hunters_pack_leader_melee = "chainsword"
				var grey_hunters_weapons := CurrentMarineProfiles.grey_hunters_pack_leader_weapons()
				if grey_hunters_weapons.is_empty(): return "Grey Hunters requires its source-listed Pack Leader default equipment."
				unit.ranged_weapons = grey_hunters_weapons.ranged
				unit.melee_weapons = grey_hunters_weapons.melee
			if source == "deathwatch-terminator-squad":
				unit.deathwatch_terminator_melee_package = "power-fist"
				unit.deathwatch_terminator_storm_shield = false
				unit.terminator_special_weapon = ""
			if source == "wolf-guard-terminators":
				unit.wolf_guard_terminator_loadout = "default"
				unit.wolf_guard_terminator_storm_shield = false
				var wolf_guard_weapons := CurrentMarineProfiles.wolf_guard_terminator_weapons()
				if wolf_guard_weapons.is_empty(): return "Wolf Guard Terminators requires its source-listed default equipment."
				unit.ranged_weapons = wolf_guard_weapons.ranged
				unit.melee_weapons = wolf_guard_weapons.melee
			if source == "thunderwolf-cavalry":
				unit.thunderwolf_cavalry_loadout = "default"
				unit.thunderwolf_cavalry_storm_shield = false
				var thunderwolf_weapons := CurrentMarineProfiles.thunderwolf_cavalry_weapons()
				if thunderwolf_weapons.is_empty(): return "Thunderwolf Cavalry requires its source-listed default equipment."
				unit.ranged_weapons = thunderwolf_weapons.ranged
				unit.melee_weapons = thunderwolf_weapons.melee
			if source in ["wulfen", "wulfen-with-storm-shields"]:
				var wulfen_loadout := "death-totem" if source == "wulfen" else "stormfrag-auto-launcher"
				unit.wulfen_loadout = wulfen_loadout
				unit.wulfen_death_totem = source == "wulfen"
				var wulfen_weapons := CurrentMarineProfiles.wulfen_weapons(wulfen_loadout) if source == "wulfen" else CurrentMarineProfiles.wulfen_storm_shields_weapons(wulfen_loadout)
				if wulfen_weapons.is_empty(): return "%s requires its source-listed default equipment." % marine_profile.name
				unit.ranged_weapons = wulfen_weapons.ranged
				unit.melee_weapons = wulfen_weapons.melee
			if source == "wolf-scouts":
				unit.wolf_scouts_loadout = "default"
				unit.wolf_scouts_haywire_mine = false
				var wolf_scout_model := int(unit.get("wolf_scouts_model", -1))
				var wolf_scout_count := int(state.squads[squad].get("starting_strength", 0))
				var wolf_scout_loadout := CurrentMarineProfiles.wolf_scouts_model_loadout(wolf_scout_model, wolf_scout_count)
				if wolf_scout_loadout.is_empty(): return "Wolf Scouts requires a source-priced 6- or 12-model mixed composition."
				unit.wolf_scouts_role = str(wolf_scout_loadout.role)
				var wolf_scout_stats: Dictionary = wolf_scout_loadout.stats
				unit.ranged_weapons = wolf_scout_loadout.ranged.duplicate(true)
				unit.melee_weapons = wolf_scout_loadout.melee.duplicate(true)
				unit.movement = int(wolf_scout_stats.movement_inches)
				unit.max_wounds = int(wolf_scout_stats.wounds)
				unit.wounds = unit.max_wounds
				unit.objective_control = int(wolf_scout_stats.objective_control)
				unit.leadership_target = int(wolf_scout_stats.leadership_target)
				unit.defense = {"toughness": wolf_scout_stats.toughness, "save_target": wolf_scout_stats.save_target, "invulnerable_target": wolf_scout_stats.invulnerable_target}
				BaseGeometry.apply_unit_base(unit, BaseGeometry.resolve_profile_base(source, wolf_scout_loadout, str(unit.wolf_scouts_role)))
			if source == "wolf-guard-headtakers":
				var headtaker_role := str(unit.get("wolf_guard_headtaker_role", ""))
				var headtaker_loadout := CurrentMarineProfiles.wolf_guard_headtaker_model_loadout(headtaker_role)
				if headtaker_loadout.is_empty(): return "Wolf Guard Headtakers requires the source-priced 3+3 or 6+6 model composition."
				unit.ranged_weapons = headtaker_loadout.ranged.duplicate(true)
				unit.melee_weapons = headtaker_loadout.melee.duplicate(true)
				unit.movement = int(headtaker_loadout.stats.movement_inches)
				unit.max_wounds = int(headtaker_loadout.stats.wounds)
				unit.wounds = unit.max_wounds
				unit.objective_control = int(headtaker_loadout.stats.objective_control)
				unit.leadership_target = int(headtaker_loadout.stats.leadership_target)
				unit.defense = {"toughness": headtaker_loadout.stats.toughness, "save_target": headtaker_loadout.stats.save_target, "invulnerable_target": headtaker_loadout.stats.invulnerable_target}
				BaseGeometry.apply_unit_base(unit, BaseGeometry.resolve_profile_base(source, headtaker_loadout, headtaker_role))
			if source == "fortis-kill-team":
				unit.fortis_kill_team_sergeant_melee = "knives-and-fists"
				unit.fortis_kill_team_sergeant_ranged = "deathwatch-bolt-rifle"
				unit.fortis_kill_team_grenade_launcher = false
				unit.fortis_kill_team_plasma_pistol = false
				unit.fortis_kill_team_rocket_launcher = "superfrag"
			if source == "spectrus-kill-team":
				unit.spectrus_sniper_weapon = "bolt-sniper-rifle"
				unit.spectrus_knife_replaced = false
				unit.spectrus_helix_gauntlet = false
			if source == "decimus-kill-team":
				unit.decimus_gravis_weapon = "infernus-heavy-bolter"
				unit.decimus_storm_shield = false
				unit.decimus_plasma_incinerator = false
			if source == "indomitor-kill-team":
				unit.indomitor_auto_boltstorm = false
				unit.indomitor_heavy_bolter = false
				unit.indomitor_multi_melta = false
			if source in ["terminator-squad", "deathwing-terminator-squad"]:
				unit.terminator_melee_choice = "power-fist"
				unit.terminator_special_weapon = ""
				if source == "deathwing-terminator-squad": state.squads[squad].deathwing_terminator_watcher_equipped = false
			if source == "terminator-assault-squad":
				unit.terminator_assault_storm_shield = false
				unit.melee_weapons = [marine_profile.melee[0].duplicate(true)]
			if source == "deathwing-knights":
				var melee_choice := "great-weapon-of-the-unforgiven" if unit.get("sergeant", false) else "mace-of-absolution"
				var melee_weapon := CurrentMarineProfiles.deathwing_knight_melee_weapon(melee_choice)
				if melee_weapon.is_empty(): return "Deathwing Knights requires a source-listed melee profile for every model role."
				unit.deathwing_knight_melee = melee_choice
				unit.ranged_weapons = []
				unit.melee_weapons = [melee_weapon]
				state.squads[squad].deathwing_knights_watcher_equipped = false
			if source == "captain-on-bike":
				unit.captain_bike_plasma_pistol = false
				unit.captain_bike_thunder_hammer = false
				var bike_weapons := CurrentMarineProfiles.captain_bike_weapons()
				unit.ranged_weapons = bike_weapons.ranged
				unit.melee_weapons = bike_weapons.melee
			if source == "captain":
				unit.captain_ranged_loadout = "default"
				unit.captain_power_fist = false
				unit.relic_shield = false
				unit.max_wounds = 5
				var captain_weapons := CurrentMarineProfiles.captain_weapons()
				unit.ranged_weapons = captain_weapons.ranged
				unit.melee_weapons = captain_weapons.melee
			if source == "blood-angels-captain":
				unit.blood_angels_captain_pistol_package = "heavy-bolt-pistol"
				unit.blood_angels_captain_melee_package = "master-crafted-chainsword"
				var blood_angels_weapons := CurrentMarineProfiles.blood_angels_captain_weapons()
				unit.ranged_weapons = blood_angels_weapons.ranged
				unit.melee_weapons = blood_angels_weapons.melee
			if source == "lieutenant":
				unit.lieutenant_weapon_package = "default"
				unit.lieutenant_fists_replacement = "ceramite-fists"
				unit.lieutenant_storm_shield = false
				unit.erase("defense")
				var lieutenant_weapons := CurrentMarineProfiles.lieutenant_weapons()
				unit.ranged_weapons = lieutenant_weapons.ranged
				unit.melee_weapons = lieutenant_weapons.melee
			if source == "invader-atvs":
				var has_saved_invader_atv_loadout := bool(unit.get("invader_atv_loadout_locked", false))
				var invader_atv_multi_melta := bool(unit.get("invader_atv_multi_melta", false)) if has_saved_invader_atv_loadout else false
				unit.invader_atv_multi_melta = invader_atv_multi_melta
				unit.invader_atv_loadout_locked = has_saved_invader_atv_loadout
				unit.ranged_weapons = CurrentMarineProfiles.invader_atv_weapons(invader_atv_multi_melta)
				if has_saved_invader_atv_loadout and not bool(state.squads[unit.squad].get("training_cost_from_roster", false)):
					var equipped_count := 0
					for member: int in state.units:
						if int(state.units[member].get("squad", -1)) == int(unit.squad) and str(state.units[member].get("definition_id", "")).ends_with(":invader-atvs") and bool(state.units[member].get("invader_atv_multi_melta", false)): equipped_count += 1
					var atv_profile := CurrentMarineProfiles.profile("invader-atvs")
					var base_cost := int(atv_profile.get("points_by_models", {}).get(int(state.squads[unit.squad].get("starting_strength", 1)), atv_profile.get("points", 0)))
					state.squads[unit.squad].training_cost = base_cost + equipped_count * int(atv_profile.get("wargear_costs", {}).get("multi-melta", 0))
			if source == "company-heroes":
				var model_index := int(unit.get("company_heroes_model", -1))
				var heroes_loadouts: Array = marine_profile.get("model_loadouts", [])
				if model_index < 0 or model_index >= heroes_loadouts.size(): return "Company Heroes requires one of its four source-defined model roles."
				var heroes_loadout: Dictionary = heroes_loadouts[model_index]
				unit.ranged_weapons = heroes_loadout.ranged
				unit.melee_weapons = heroes_loadout.melee
				unit.keywords = heroes_loadout.keywords
			if source == "talonstrike-kill-team":
				var talonstrike_index := int(unit.get("talonstrike_kill_team_model", -1))
				var talonstrike_loadout := CurrentMarineProfiles.talonstrike_kill_team_model_loadout(
					talonstrike_index,
					str(unit.get("talonstrike_sergeant_melee", "chainsword")),
					str(unit.get("talonstrike_sergeant_ranged", "heavy-bolt-pistol")),
					bool(unit.get("talonstrike_intercessor_plasma_pistol", false)),
					bool(unit.get("talonstrike_plasma_exterminator", false)))
				if talonstrike_loadout.is_empty(): return "Talonstrike Kill Team requires its source-defined Sergeant, Heavy Intercessors and Intercessors."
				var talonstrike_stats: Dictionary = talonstrike_loadout.stats
				unit.ranged_weapons = talonstrike_loadout.ranged
				unit.melee_weapons = talonstrike_loadout.melee
				unit.keywords = talonstrike_loadout.keywords
				unit.movement = int(talonstrike_stats.movement_inches)
				unit.max_wounds = int(talonstrike_stats.wounds)
				unit.wounds = unit.max_wounds
				BaseGeometry.apply_unit_base(unit, {"shape": "circle", "radius_inches": float(talonstrike_loadout.base_radius_inches)})
				unit.leadership_target = int(talonstrike_stats.leadership_target)
				unit.objective_control = int(talonstrike_stats.objective_control)
				unit.defense = {"toughness": talonstrike_stats.toughness, "save_target": talonstrike_stats.save_target, "invulnerable_target": talonstrike_stats.invulnerable_target}
			if source == "fortis-kill-team":
				var fortis_index := int(unit.get("fortis_kill_team_model", -1))
				var fortis_loadout := CurrentMarineProfiles.fortis_kill_team_model_loadout(fortis_index)
				if fortis_loadout.is_empty(): return "Fortis Kill Team requires its ten source-defined model roles and default wargear."
				unit.ranged_weapons = fortis_loadout.ranged
				unit.melee_weapons = fortis_loadout.melee
				unit.keywords = fortis_loadout.keywords
			if source == "decimus-kill-team":
				var decimus_role := str(unit.get("decimus_kill_team_role", ""))
				var decimus_loadout := CurrentMarineProfiles.decimus_kill_team_model_loadout(decimus_role, str(unit.get("decimus_gravis_weapon", "infernus-heavy-bolter")), bool(unit.get("decimus_storm_shield", false)), bool(unit.get("decimus_plasma_incinerator", false)))
				if decimus_loadout.is_empty(): return "Decimus Kill Team requires a supported source-defined role and loadout."
				var decimus_stats: Dictionary = decimus_loadout.stats
				unit.ranged_weapons = decimus_loadout.ranged
				unit.melee_weapons = decimus_loadout.melee
				unit.keywords = decimus_loadout.keywords
				unit.movement = int(decimus_stats.movement_inches)
				unit.max_wounds = int(decimus_stats.wounds)
				unit.wounds = unit.max_wounds
				BaseGeometry.apply_unit_base(unit, {"shape": "circle", "radius_inches": float(decimus_loadout.base_radius_inches)})
				unit.leadership_target = int(decimus_stats.leadership_target)
				unit.objective_control = int(decimus_stats.objective_control)
				unit.defense = {"toughness": decimus_stats.toughness, "save_target": decimus_stats.save_target, "invulnerable_target": 4 if decimus_loadout.storm_shield else decimus_stats.invulnerable_target}
			if source == "indomitor-kill-team":
				var indomitor_index := int(unit.get("indomitor_kill_team_model", -1))
				var indomitor_loadout := CurrentMarineProfiles.indomitor_kill_team_model_loadout(indomitor_index)
				if indomitor_loadout.is_empty(): return "Indomitor Kill Team requires its ten source-defined Heavy Intercessor models."
				var indomitor_stats: Dictionary = indomitor_loadout.stats
				unit.ranged_weapons = indomitor_loadout.ranged
				unit.melee_weapons = indomitor_loadout.melee
				unit.keywords = indomitor_loadout.keywords
				unit.movement = int(indomitor_stats.movement_inches)
				unit.max_wounds = int(indomitor_stats.wounds)
				unit.wounds = unit.max_wounds
				BaseGeometry.apply_unit_base(unit, {"shape": "circle", "radius_inches": float(indomitor_loadout.base_radius_inches)})
				unit.leadership_target = int(indomitor_stats.leadership_target)
				unit.objective_control = int(indomitor_stats.objective_control)
				unit.defense = {"toughness": indomitor_stats.toughness, "save_target": indomitor_stats.save_target, "invulnerable_target": indomitor_stats.invulnerable_target}
			if source == "spectrus-kill-team":
				var spectrus_index := int(unit.get("spectrus_kill_team_model", -1))
				var spectrus_loadout := CurrentMarineProfiles.spectrus_kill_team_model_loadout(spectrus_index, str(unit.get("spectrus_sniper_weapon", "bolt-sniper-rifle")), bool(unit.get("spectrus_knife_replaced", false)), bool(unit.get("spectrus_helix_gauntlet", false)))
				if spectrus_loadout.is_empty(): return "Spectrus Kill Team requires its ten source-defined Infiltrator roles and supported equipment."
				unit.ranged_weapons = spectrus_loadout.ranged
				unit.melee_weapons = spectrus_loadout.melee
				unit.keywords = spectrus_loadout.keywords
				unit.movement = int(spectrus_loadout.stats.movement_inches)
				unit.max_wounds = int(spectrus_loadout.stats.wounds)
				unit.wounds = unit.max_wounds
				BaseGeometry.apply_unit_base(unit, {"shape": "circle", "radius_inches": float(spectrus_loadout.base_radius_inches)})
				unit.leadership_target = int(spectrus_loadout.stats.leadership_target)
				unit.objective_control = int(spectrus_loadout.stats.objective_control)
				unit.defense = {"toughness": spectrus_loadout.stats.toughness, "save_target": spectrus_loadout.stats.save_target, "invulnerable_target": spectrus_loadout.stats.invulnerable_target}
				unit.helix_gauntlet = bool(spectrus_loadout.helix_gauntlet)
			if source == "chaplain-grimaldus":
				var grimaldus_index := int(unit.get("chaplain_grimaldus_model", -1))
				var grimaldus_loadouts: Array = marine_profile.get("model_loadouts", [])
				if grimaldus_index < 0 or grimaldus_index >= grimaldus_loadouts.size(): return "Chaplain Grimaldus requires one Chaplain and three source-defined Cenobyte Servitors."
				var grimaldus_loadout: Dictionary = grimaldus_loadouts[grimaldus_index]
				var grimaldus_stats: Dictionary = grimaldus_loadout.stats
				unit.chaplain_grimaldus_role = "chaplain" if grimaldus_index == 0 else "cenobyte"
				unit.keywords = grimaldus_loadout.keywords.duplicate()
				unit.ranged_weapons = grimaldus_loadout.ranged.duplicate(true)
				unit.melee_weapons = grimaldus_loadout.melee.duplicate(true)
				BaseGeometry.apply_unit_base(unit, {"shape": "circle", "radius_inches": float(grimaldus_loadout.base_radius_inches)})
				unit.movement = int(grimaldus_stats.movement_inches)
				unit.max_wounds = int(grimaldus_stats.wounds)
				unit.wounds = unit.max_wounds
				unit.leadership_target = int(grimaldus_stats.leadership_target)
				unit.objective_control = int(grimaldus_stats.objective_control)
				unit.defense = {"toughness": grimaldus_stats.toughness, "save_target": grimaldus_stats.save_target, "invulnerable_target": grimaldus_stats.invulnerable_target}
			if source == "victrix-honour-guard":
				var role := str(unit.get("victrix_honour_guard_role", ""))
				var guard_loadouts: Array = marine_profile.get("model_loadouts", [])
				var loadout_index: int = int({"chapter-ancient": 0, "chapter-champion": 1, "victrix-honour-guard": 2}.get(role, -1))
				if loadout_index < 0 or loadout_index >= guard_loadouts.size(): return "Victrix Honour Guard requires a supported source-defined model role."
				var guard_loadout: Dictionary = guard_loadouts[loadout_index]
				unit.ranged_weapons = guard_loadout.ranged
				unit.melee_weapons = guard_loadout.melee
				unit.keywords = guard_loadout.keywords
				unit.victrix_honour_guard_role = guard_loadout.role
			if source == "wardens-of-ultramar":
				var model_index := int(unit.get("wardens_model", -1))
				var wardens_loadouts: Array = marine_profile.get("model_loadouts", [])
				if model_index < 0 or model_index >= wardens_loadouts.size(): return "Wardens of Ultramar requires all six source-defined models."
				var wardens_loadout: Dictionary = wardens_loadouts[model_index]
				var wardens_stats: Dictionary = wardens_loadout.stats
				unit.ranged_weapons = wardens_loadout.ranged.duplicate(true)
				unit.melee_weapons = wardens_loadout.melee.duplicate(true)
				BaseGeometry.apply_unit_base(unit, {"shape": "circle", "radius_inches": float(wardens_loadout.base_radius_inches)})
				for keyword: String in wardens_loadout.get("keywords", []):
					if keyword not in unit.keywords: unit.keywords.append(keyword)
				unit.max_wounds = int(wardens_stats.wounds)
				unit.wounds = unit.max_wounds
				unit.objective_control = int(wardens_stats.objective_control)
				unit.leadership_target = int(wardens_stats.leadership_target)
				unit.defense = {"toughness": wardens_stats.toughness, "save_target": wardens_stats.save_target, "invulnerable_target": wardens_stats.invulnerable_target}
			if source == "crusader-squad":
				var crusader_model := int(unit.get("crusader_squad_model", -1))
				var crusader_loadout := CurrentMarineProfiles.crusader_squad_model_loadout(crusader_model, int(state.squads[squad].starting_strength))
				if crusader_loadout.is_empty(): return "Crusader Squad requires its source-defined 10- or 20-model Sword Brother, Neophyte and Initiate composition."
				var crusader_stats: Dictionary = crusader_loadout.stats
				unit.crusader_squad_role = crusader_loadout.role
				unit.crusader_squad_loadout = "default"
				unit.ranged_weapons = crusader_loadout.ranged.duplicate(true)
				unit.melee_weapons = crusader_loadout.melee.duplicate(true)
				unit.defense = {"toughness": crusader_stats.toughness, "save_target": crusader_stats.save_target, "invulnerable_target": crusader_stats.invulnerable_target}
			if source == "sword-brethren-squad":
				var sword_brethren_model := int(unit.get("sword_brethren_model", -1))
				var sword_brethren_loadout := CurrentMarineProfiles.sword_brethren_model_loadout(sword_brethren_model, int(state.squads[squad].starting_strength))
				if sword_brethren_loadout.is_empty(): return "Sword Brethren Squad requires a source-priced 4-, 5-, 9- or 10-model size."
				unit.sword_brethren_loadout = "default"
				unit.ranged_weapons = sword_brethren_loadout.ranged.duplicate(true)
				unit.melee_weapons = sword_brethren_loadout.melee.duplicate(true)
			if source == "execrator":
				unit.execrator_pistol_package = "absolvor-bolt-pistol"
				unit.execrator_mastercrafted_power_weapon = false
				var execrator_weapons := CurrentMarineProfiles.execrator_weapons()
				if execrator_weapons.is_empty(): return "Execrator requires a source-listed default weapon package."
				unit.ranged_weapons = execrator_weapons.ranged
				unit.melee_weapons = execrator_weapons.melee
			if source == "outrider-squad":
				var outrider_plasma_pistol := bool(unit.get("outrider_plasma_pistol", false))
				var outrider_melee_choice := str(unit.get("outrider_melee_choice", "chainsword")) if unit.get("sergeant", false) else "chainsword"
				unit.outrider_plasma_pistol = outrider_plasma_pistol
				unit.outrider_melee_choice = outrider_melee_choice
				var outrider_weapons := CurrentMarineProfiles.outrider_weapons(outrider_plasma_pistol, outrider_melee_choice)
				if outrider_weapons.is_empty(): return "Outrider equipment choice is not present in the verified current profile."
				unit.ranged_weapons = outrider_weapons.ranged
				unit.melee_weapons = outrider_weapons.melee
			if source == "scout-bike-squad":
				unit.scout_bike_grenade_launcher = false
				unit.scout_bike_sergeant_option = "bolt-pistol"
				var scout_bike_weapons := CurrentMarineProfiles.scout_bike_squad_weapons()
				if scout_bike_weapons.is_empty(): return "Scout Bike Squad requires its source-listed default wargear."
				unit.ranged_weapons = scout_bike_weapons.ranged
				unit.melee_weapons = scout_bike_weapons.melee
			if source == "ravenwing-black-knights":
				unit.black_knight_grenade_launcher = false
				var black_knight_weapons := CurrentMarineProfiles.ravenwing_black_knight_weapons()
				unit.ranged_weapons = black_knight_weapons.ranged
				unit.melee_weapons = black_knight_weapons.melee
			if source == "ravenwing-command-squad":
				var role_index := int(unit.get("ravenwing_command_squad_model", -1))
				var command_loadouts: Array = marine_profile.get("model_loadouts", [])
				if role_index < 0 or role_index >= command_loadouts.size(): return "Ravenwing Command Squad requires its three source-defined Ancient, Apothecary and Champion roles."
				var command_loadout: Dictionary = command_loadouts[role_index]
				unit.ravenwing_command_role = str(command_loadout.get("role", ""))
				unit.ravenwing_command_grenade_launcher = false
				unit.ranged_weapons = command_loadout.ranged.duplicate(true)
				unit.melee_weapons = command_loadout.melee.duplicate(true)
			if source == "ravenwing-darkshroud":
				var darkshroud_assault_cannon := bool(unit.get("ravenwing_darkshroud_assault_cannon", false))
				var darkshroud_profile := CurrentMarineProfiles.profile("ravenwing-darkshroud")
				var darkshroud_ranged: Array = darkshroud_profile.get("ranged", []).duplicate(true)
				var additional_darkshroud_ranged: Array = darkshroud_profile.get("additional_weapon_profiles", {}).get("ranged", [])
				if darkshroud_ranged.size() != 1 or str(darkshroud_ranged[0].get("id", "")) != "heavy-bolter" or (darkshroud_assault_cannon and additional_darkshroud_ranged.size() != 1):
					return "Ravenwing Darkshroud requires its complete local Heavy Bolter and Assault Cannon weapon profiles."
				if darkshroud_assault_cannon:
					darkshroud_ranged = darkshroud_ranged.filter(func(weapon: Dictionary) -> bool: return str(weapon.get("id", "")) != "heavy-bolter")
					darkshroud_ranged.append(additional_darkshroud_ranged[0].duplicate(true))
					if darkshroud_ranged.size() != 1 or str(darkshroud_ranged[0].get("id", "")) != "assault-cannon":
						return "Ravenwing Darkshroud Assault Cannon replacement did not resolve to its source-listed weapon."
				unit.ravenwing_darkshroud_assault_cannon = darkshroud_assault_cannon
				unit.ranged_weapons = darkshroud_ranged
			if source == "heavy-intercessor-squad":
				var heavy_intercessor_profile := CurrentMarineProfiles.profile("heavy-intercessor-squad")
				var heavy_intercessor_ranged: Array = heavy_intercessor_profile.get("ranged", []).duplicate(true)
				var heavy_intercessor_melee: Array = heavy_intercessor_profile.get("melee", []).duplicate(true)
				if heavy_intercessor_ranged.size() != 2 or not heavy_intercessor_ranged.any(func(weapon: Dictionary) -> bool: return str(weapon.get("id", "")) == "heavy-bolt-rifle") or not heavy_intercessor_ranged.any(func(weapon: Dictionary) -> bool: return str(weapon.get("id", "")) == "bolt-pistol") or heavy_intercessor_melee.size() != 1:
					return "Heavy Intercessor requires its complete source-listed default weapon profiles."
				var selected_heavy_bolter := bool(unit.get("heavy_intercessor_saved_bolter_choice", false)) and not bool(unit.get("sergeant", false))
				if selected_heavy_bolter:
					var heavy_intercessor_additional: Array = heavy_intercessor_profile.get("additional_weapon_profiles", {}).get("ranged", [])
					if heavy_intercessor_additional.size() != 1 or str(heavy_intercessor_additional[0].get("id", "")) != "heavy-bolter": return "Heavy Intercessor Heavy Bolter requires its complete source-listed replacement profile."
					heavy_intercessor_ranged = heavy_intercessor_ranged.filter(func(weapon: Dictionary) -> bool: return str(weapon.get("id", "")) != "heavy-bolt-rifle")
					heavy_intercessor_ranged.append(heavy_intercessor_additional[0].duplicate(true))
					if heavy_intercessor_ranged.size() != 2 or heavy_intercessor_ranged.any(func(weapon: Dictionary) -> bool: return str(weapon.get("id", "")) == "heavy-bolt-rifle") or not heavy_intercessor_ranged.any(func(weapon: Dictionary) -> bool: return str(weapon.get("id", "")) == "heavy-bolter"):
						return "Heavy Intercessor saved Heavy Bolter choice did not resolve to its source-listed weapon package."
				unit.ranged_weapons = heavy_intercessor_ranged
				unit.melee_weapons = heavy_intercessor_melee
				unit.heavy_intercessor_heavy_bolter = selected_heavy_bolter
				unit.heavy_intercessor_loadout_locked = unit.has("heavy_intercessor_saved_bolter_choice")
				unit.erase("heavy_intercessor_saved_bolter_choice")
			if source == "brutalis-dreadnought":
				unit.brutalis_talons = false
				unit.brutalis_multi_melta = false
				var brutalis_weapons := CurrentMarineProfiles.brutalis_weapons()
				unit.ranged_weapons = brutalis_weapons.ranged
				unit.melee_weapons = brutalis_weapons.melee
			if source == "death-company-dreadnought":
				unit.death_company_twin_multi_melta = false
				unit.death_company_blood_talons = false
				var death_company_weapons := CurrentMarineProfiles.death_company_dreadnought_weapons()
				if death_company_weapons.is_empty(): return "Death Company Dreadnought requires its source-listed default weapon package."
				unit.ranged_weapons = death_company_weapons.ranged
				unit.melee_weapons = death_company_weapons.melee
			if source == "invictor-tactical-warsuit":
				unit.invictor_autocannon = bool(unit.get("invictor_autocannon", false))
				unit.ranged_weapons = CurrentMarineProfiles.invictor_weapons(unit.invictor_autocannon)
			if source == "desolation-squad":
				unit.desolation_rocket = "superfrag"
				unit.ranged_weapons = CurrentMarineProfiles.desolation_weapons()
			if source == "vanguard-veteran-squad-with-jump-packs":
				unit.vanguard_pistol = "heavy-bolt-pistol"
				unit.vanguard_melee = "default"
				unit.combat_shield = false
				var weapons := CurrentMarineProfiles.vanguard_veteran_weapons(unit.get("sergeant", false))
				unit.ranged_weapons = weapons.ranged
				unit.melee_weapons = weapons.melee
				if unit.get("sergeant", false): unit.vanguard_melee = "relic-blade"
			if source == "vanguard-veteran-squad":
				unit.vanguard_veteran_squad_loadout = "bolt-pistol"
				var veteran_weapons := CurrentMarineProfiles.vanguard_veteran_squad_weapons()
				if veteran_weapons.is_empty(): return "Vanguard Veteran Squad requires its source-listed default equipment."
				unit.ranged_weapons = veteran_weapons.ranged
				unit.melee_weapons = veteran_weapons.melee
			if unit.has("saved_model_equipment"):
				SavedEquipment.prepare(unit, "40kdc:11e:adeptus-astartes:" + source, unit.saved_model_equipment, int(state.squads[squad].starting_strength), int(unit.get("saved_equipment_model_index", unit.get("wolf_scouts_model", unit.get("wolf_guard_headtaker_model", -1)))))
			marine_profiles_used = true
			continue
		var owner_source_key := "%d:%s" % [int(unit.get("owner", -1)), str(unit.get("definition_id", ""))]
		if not cache.has(owner_source_key):
			var admitted: Dictionary = admitted_definitions.get(owner_source_key, {})
			if not admitted.is_empty():
				cache[owner_source_key] = admitted
			else:
				var inferred_faction: String = _faction_for_definition(str(unit.get("definition_id", "")))
				# The fixed scenario and legacy training rosters stay on their historical pack unless admission supplied a current profile.
				cache[owner_source_key] = Training.Capabilities.resolve(inferred_faction, unit.definition_id, inferred_faction == "Space Marines")
			if not cache[owner_source_key].get("error", "").is_empty(): return cache[owner_source_key].error
		var resolved: Dictionary = cache[owner_source_key]
		if resolved.get("requires_current_abilities", false):
			current_reference_digests[str(resolved.spec.faction)] = str(resolved.get("pack_hash", ""))
		var definition_id: String = str(unit.get("definition_id", ""))
		var unit_faction: String = _faction_for_definition(definition_id)
		if unit_faction != "Space Marines" and unit_faction != "Necrons" and bool(resolved.get("uses_current_reference", false)):
			var current_profile: Dictionary = Training.Capabilities.current_reference_profile(unit_faction, source)
			if current_profile.is_empty():
				return "Missing verified 11e local profile for %s (%s)." % [source, unit_faction]
			var profile_ranged: Variant = current_profile.get("ranged", [])
			unit.ranged_weapons = profile_ranged.duplicate(true) if profile_ranged is Array else []
			var profile_melee: Variant = current_profile.get("melee", [])
			unit.melee_weapons = profile_melee.duplicate(true) if profile_melee is Array else []
			var profile_keywords: Variant = current_profile.get("keywords", [])
			if profile_keywords is Array:
				unit.keywords = profile_keywords.duplicate(true)
			var profile_transport: Variant = current_profile.get("transport", {})
			if profile_transport is Dictionary and not profile_transport.is_empty():
				unit.transport_profile = profile_transport.duplicate(true)
			var profile_core: Variant = current_profile.get("core_abilities", [])
			if profile_core is Array:
				unit.core_abilities = profile_core.duplicate(true)
			var profile_fnp: Variant = current_profile.get("stats", {}).get("feel_no_pain", [])
			if profile_fnp is Array and not profile_fnp.is_empty():
				unit.feel_no_pain = profile_fnp.duplicate(true)
			if unit_faction == "Leagues of Votann" and source in ["grimnyr", "brokhyr-iron-master"]:
				var votann_loadouts: Array = current_profile.get("model_loadouts", [])
				var votann_index := int(unit.get("saved_equipment_model_index", model % 100))
				if votann_index >= 0 and votann_index < votann_loadouts.size():
					var ml: Dictionary = votann_loadouts[votann_index]
					var mstats: Dictionary = ml.stats
					unit.votann_model_role = str(ml.get("role", ""))
					unit.keywords = ml.keywords.duplicate()
					unit.ranged_weapons = ml.ranged.duplicate(true)
					unit.melee_weapons = ml.melee.duplicate(true)
					BaseGeometry.apply_unit_base(unit, {"shape": "circle", "radius_inches": float(ml.base_radius_inches)})
					unit.movement = int(mstats.movement_inches)
					unit.max_wounds = int(mstats.wounds)
					unit.wounds = mini(int(unit.wounds), int(mstats.wounds))
					unit.leadership_target = int(mstats.leadership_target)
					unit.objective_control = int(mstats.objective_control)
					unit.defense = {"toughness": mstats.toughness, "save_target": mstats.save_target, "invulnerable_target": mstats.invulnerable_target}
				continue
			if (unit.has("saved_model_equipment") or unit_faction in ["Imperial Knights", "Leagues of Votann", "Drukhari", "Emperor's Children", "Genestealer Cults", "Grey Knights", "Adeptus Custodes"]) and SavedEquipment.supports(definition_id):
				var saved_squad_id: int = int(unit.get("squad", -1))
				var saved_squad_raw: Variant = state.squads.get(saved_squad_id, {})
				var saved_model_count: int = int(saved_squad_raw.get("starting_strength", 0)) if saved_squad_raw is Dictionary else 0
				var saved_model_index := int(unit.get("saved_equipment_model_index", model % 100 if unit_faction in ["Leagues of Votann", "Drukhari", "Emperor's Children", "Genestealer Cults", "Grey Knights", "Adeptus Custodes"] else (0 if unit_faction == "Imperial Knights" else -1)))
				var equip_payload: Dictionary = unit.saved_model_equipment if unit.has("saved_model_equipment") else SavedEquipment.defaults_for_model(definition_id, saved_model_count, saved_model_index)
				SavedEquipment.prepare(unit, definition_id, equip_payload, saved_model_count, saved_model_index)
				if source == "atalan-jackals":
					BaseGeometry.apply_unit_base(unit, BaseGeometry.resolve_profile_base(source, current_profile, str(unit.get("gsc_atalan_role", ""))))
				var lock_key: String = _saved_equipment_lock_key(unit_faction)
				if not lock_key.is_empty() and not bool(unit.get(lock_key, false)):
					return "The saved %s weapon choice is missing from the matching local datasheet profile." % unit_faction
			continue
		if source == "canoptek-macrocytes":
			unit.canoptek_macrocytes_loadout = str(unit.get("canoptek_macrocytes_loadout", CanoptekMacrocytes.GAUSS_SCALPEL))
			var macrocyte_weapons := CanoptekMacrocytes.weapons(str(unit.canoptek_macrocytes_loadout))
			if macrocyte_weapons.is_empty(): return "Canoptek Macrocytes requires a source-listed local equipment profile."
			unit.ranged_weapons = macrocyte_weapons.ranged
			unit.melee_weapons = macrocyte_weapons.melee
			continue
		if source == "canoptek-spyders":
			var spyder_error := CanoptekSpyders.prepare_model(unit)
			if not spyder_error.is_empty(): return spyder_error
			continue
		if source == "canoptek-tomb-crawlers":
			var crawler_error := CanoptekTombCrawlers.prepare_model(unit)
			if not crawler_error.is_empty(): return crawler_error
			continue
		var profiles := {"standard": resolved.weapons.gun.duplicate(true)}
		var has_ranged: bool = resolved.weapons.gun is Dictionary and resolved.weapons.gun.has("name")
		if source == "intercessor-squad":
			for weapon: Dictionary in resolved.unit.source_weapon_definitions:
				if weapon.id != resolved.spec.gun[0]: continue
				profiles = {}
				for profile: Dictionary in weapon.profiles:
					profiles[profile.name.to_snake_case()] = Training.Capabilities.weapon(resolved.unit, [weapon.id, profile.name])
		unit.ranged_weapons = [{"id": "primary", "profiles": profiles}] if has_ranged else []
		if source in ["necron-warriors", "immortals"]:
			var is_warrior := source == "necron-warriors"
			var choice_key := "necron_warrior_weapon_choice" if is_warrior else "immortal_weapon_choice"
			if unit.has(choice_key):
				if not resolved.get("uses_current_reference", false) or str(resolved.get("pack_hash", "")) != CurrentNecronProfiles.digest(): return "Saved Necron model equipment requires the matching verified 11e local profile."
				var selected_weapon := _necron_model_weapon(CurrentNecronProfiles.profile(source), str(unit[choice_key]))
				if selected_weapon.is_empty(): return "The saved Necron model weapon is not present in the current local datasheet profile."
				unit.ranged_weapons = [selected_weapon]
		var fixed_ranged: Array = resolved.unit.get("fixed_ranged_weapons", [])
		if not fixed_ranged.is_empty():
			unit.ranged_weapons = []
			for fixed_weapon: Dictionary in fixed_ranged:
				unit.ranged_weapons.append({"id": str(fixed_weapon.get("id", "")), "profiles": fixed_weapon.get("profiles", {}).duplicate(true)})
		var secondary: Array = []
		match source:
			"captain": secondary = ["heavy-bolt-pistol-captain", "Heavy Bolt Pistol"]
			"lieutenant": secondary = ["bolt-pistol-lieutenant", "Bolt Pistol"]
			"heavy-intercessor-squad": secondary = ["bolt-pistol-heavy-intercessor-squad", "Bolt Pistol"]
			"intercessor-squad": secondary = ["bolt-pistol-intercessor-squad", "Bolt Pistol"]
		if not secondary.is_empty():
			var pistol := Training.Capabilities.weapon(resolved.unit, secondary)
			if pistol.is_empty(): return "Missing default pistol for " + source
			if source == "lieutenant": pistol.strength = 5
			unit.ranged_weapons.append({"id": "pistol", "profiles": {"standard": pistol}})
		unit.melee_weapons = [{"id": "melee", "profiles": {"standard": resolved.weapons.blade.duplicate(true)}}]
		var current_necron_profile := CurrentNecronProfiles.profile(source) if resolved.get("uses_current_reference", false) and str(unit.get("definition_id", "")).contains(":necrons:") else {}
		if current_necron_profile.has("transport"):
			unit.transport_profile = current_necron_profile.transport.duplicate(true)
		if source == "the-silent-king" and not current_necron_profile.is_empty():
			SilentKing.prepare_model(unit, int(unit.get("saved_equipment_model_index", model % 100)), current_necron_profile)
		if resolved.get("uses_current_reference", false) and source in ["overlord", "overlord-with-translocation-shroud", "lychguard", "skorpekh-lord", "lokhust-lord", "orikan-the-diviner", "plasmancer", "technomancer", "psychomancer", "chronomancer", "imotekh-the-stormlord", "illuminor-szeras"]:
			var necron_profile := CurrentNecronProfiles.profile(source)
			unit.ranged_weapons = necron_profile.get("ranged", []).duplicate(true)
			unit.melee_weapons = necron_profile.get("melee", []).duplicate(true)
			if source == "overlord-with-translocation-shroud":
				unit.wargear = ["resurrection-orb"]
			elif source == "overlord" and not unit.has("overlord_resurrection_orb"):
				unit.wargear = []
				unit.overlord_resurrection_orb = false
			elif source == "lokhust-lord" and not unit.has("lokhust_lord_wargear"):
				unit.wargear = []
				unit.lokhust_lord_wargear = "none"
		if definition_id.begins_with("40kdc:11e:necrons:") and unit.has("saved_model_equipment") and SavedEquipment.supports(definition_id):
			if not resolved.get("uses_current_reference", false) or str(resolved.get("pack_hash", "")) != CurrentNecronProfiles.digest():
				return "Saved Necron model equipment requires the matching verified 11e local profile."
			var saved_squad_id := int(unit.get("squad", -1))
			var saved_model_count := int(state.squads.get(saved_squad_id, {}).get("starting_strength", 0))
			SavedEquipment.prepare(unit, definition_id, unit.saved_model_equipment, saved_model_count, int(unit.get("saved_equipment_model_index", -1)))
			if not bool(unit.get("necron_saved_equipment_locked", false)):
				return "The saved Necron weapon choice is missing from the matching local datasheet profile."
	for squad: Dictionary in state.get("squads", {}).values():
		if squad.has("saved_unit_equipment"): SavedEquipment.prepare_unit(squad, str(squad.get("saved_unit_definition_id", "")), squad.saved_unit_equipment)
	if marine_profiles_used:
		state.pack_hash = str(state.get("pack_hash", "")) + ":" + CurrentMarineProfiles.ID + ":" + CurrentMarineProfiles.digest()
	for faction: String in current_reference_digests:
		if faction == "Space Marines": continue
		state.pack_hash = str(state.get("pack_hash", "")) + ":" + Training.Capabilities.ID + ":" + faction + ":" + current_reference_digests[faction]
	return ""

static func _necron_model_weapon(profile: Dictionary, weapon_id: String) -> Dictionary:
	for weapon: Dictionary in profile.get("ranged", []):
		if str(weapon.get("id", "")) == weapon_id: return weapon.duplicate(true)
	var additional: Variant = profile.get("additional_weapon_profiles", {}).get("ranged", [])
	if additional is Array:
		for weapon: Variant in additional:
			if weapon is Dictionary and str(weapon.get("id", "")) == weapon_id: return weapon.duplicate(true)
	return {}
