extends RefCounted
const ReferenceData = preload("res://scripts/edition_11/reference_data.gd")
## Space Marine enhancement records transcribed from the pinned local Wahapedia e11 export.
const SUPERCHARGED := "000008486002"
const AUSPEX := "000008486003"
const ARTIFICER_SARCOPHAGUS := "000011224002"
const VENERABLE_CHAMPION := "000011224003"
const ADEPT_OF_THE_CODEX := "000008353004"
const STUDENT_OF_THE_CODEX := "000010633002"
const ARMOUR_OF_ANTONINUS := "000010633003"
const OATH_OF_MACRAGGE := "000010633004"
const VETERAN_OF_BEHEMOTH := "000010633005"
const LAURELS_OF_TRIUMPH := "000008353003"
const ARTIFICER_ARMOUR := "000008353005"
const STANDARD_OF_THE_EMPEROR_ASCENDANT := "000008353002"
const IMPERIUMS_SWORD := "000011204002"
const FURIOUS_ASSAULT := "000011204003"
const LAURELS_OF_VIGILANCE := "000011220002"
const TACTICAL_INSIGHT := "000011220003"
const MASTER_FORGED_FIREARMS := "000011212002"
const HONOUR_OF_VIGILANCE := "000011212003"
const STORMSEERS_WISDOM := "000010629002"
const CHOGORIAN_HUNTMASTER := "000010629003"
const HUNTERS_EYE := "000010629004"
const SPEARPOINT_PARAGON := "000010629005"
const REDOUBTABLE_MACHINE_SPIRIT := "000008478002"
const GUNNERY_HONOURS := "000008478003"
const LORD_OF_THE_RAVENWING := "000010155003"
const TEMPERED_IN_BATTLE := "000010155002"
const DEATHWING_ASSAULT := "000010155004"
const ANCIENT_WEAPONS := "000010155005"
const SINGULAR_WILL := "000008774002"
const CHAMPION_OF_THE_DEATHWING := "000008774003"
const THUNDERCOWL_TURBINES := "000011095002"
const NIGHTFORGED_BATTERY := "000011095003"
const GAUNTLET := "gauntlet-task-force"
const LINEBREAKER_ONSLAUGHT := "000011184002"
const DAMOCLES_CLASS_UPLINK := "000011184003"
const IMMOVABLE_CONQUERORS := "000011216002"
const NARTHECIS_GAUNTLET := "000011216003"
const THE_FLESH_IS_WEAK := "000011180005"
const TARGET_AUGURY_WEB := "000011180002"
const MASTER_OF_THE_MACHINE_WAR := "000011180004"
const ADEPT_OF_THE_OMNISSIAH := "000011180003"
const CHAMPION_OF_FIRST_COMPANY := "000011200002"
const CORPOREUM_RELIQUARY := "000011200003"
const INDEFATIGABLE_FORTITUDE := "000011208002"
const RELENTLESS_ADVANCE := "000011208003"
const SPEARPOINT_WAR_LEADER := "000011192003"
const MARTIAL_PARAGON := "000011192002"
const CYBER_FAMILIAR := "000011228002"
const FIRESTORM_TEMPERED_IN_BATTLE := "000011228003"
const PHOBOS_SHOCK_SEAL := "000011196002"
const PHOBOS_SHOCK_VENATOR := "000011196003"
const PHOBOS_SHADOW_VENATOR := "000011188002"
const PHOBOS_SHADOW_EXECUTE_REDEPLOY := "000011188003"
const OATHBOUND_EXEMPLAR := "000011176003"
const AUGURY_SERVO_HOST := "000011172002"
const CONSECRATING_AURA := "000011172003"
const INCENDIARY_ANIMUS := "000011172004"
const ZEALOUS_VANGUARD := "000011172005"
const STORMLANCE := "stormlance"
const IRONCLAD := "ironclad-champions"
const GLADIUS := "gladius"
const TERMINATOR_STORM := "terminator-storm-force"
const ASSAULT_BRETHREN := "assault-brethren"
const TACTICAL_BRETHREN := "tactical-brethren"
const DEVASTATOR_BRETHREN := "devastator-brethren"
const SPEARPOINT := "spearpoint-task-force"
const IRONSTORM := "ironstorm-spearhead"
const WRATH_OF_THE_ROCK := "wrath-of-the-rock"
const DARKFLIGHT := "darkflight-pursuit"
const GRAVIS_SIEGE := "gravis-siege-force"
const GRAVIS_LINEBREAKER := "gravis-linebreaker-force"
const TACTICUS_ATTACK := "tacticus-attack-force"
const TACTICUS_FIRESTORM := "tacticus-firestorm-force"
const MEDUSA_WRATH := "medusa-wrath"
const PHOBOS_SHOCK := "phobos-shock-force"
const PHOBOS_SHADOW := "phobos-shadow-force"
const FIST_OF_THE_GOD_EMPEROR := "fist-of-the-god-emperor"
const RIGHTEOUS_FERVOUR := "000011176002"
const Current = preload("res://scripts/edition_11/current_reference_marine_profiles.gd")
const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const Sanguinor = preload("res://scripts/edition_11/sanguinor.gd")
const FightQueue = preload("res://scripts/edition_11/fight_queue.gd")
const DetachmentStateScript = preload("res://scripts/edition_11/detachment_state.gd")
## Enhancement records live in data/edition_11/stormlance_enhancement_records.json (M1-C).
## Re-export with tools/export_reference_data.gd after editing the records, then run
## tests/test_reference_data_schema.py.
const RECORDS_PATH := "res://data/edition_11/stormlance_enhancement_records.json"
static var RECORDS: Dictionary = _load_records()


static func _load_records() -> Dictionary:
	var file := FileAccess.open(RECORDS_PATH, FileAccess.READ)
	if file == null:
		return {}
	var document: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not document is Dictionary:
		return {}
	if str(document.get("reference_id", "")) != "stormlance-enhancements-e11":
		return {}
	var table: Variant = document.get("records", {})
	if not table is Dictionary:
		return {}
	return ReferenceData.normalize(table)

static func _record_matches_profile(id: String, record: Dictionary, short_id: String, profile: Dictionary) -> bool:
	if short_id in record.datasheets:
		return true
	if profile.is_empty():
		return false
	var keywords: Array = profile.get("keywords", [])
	var source_id := str(profile.get("source_datasheet_id", ""))
	var source_role := str(profile.get("source_role", ""))
	var required: Array = record.get("required_keywords", [])
	var source_eligible: bool = source_id in record.get("source_datasheet_ids", []) and source_id not in record.get("blocked_source_datasheet_ids", [])
	var named_captain := id in [ADEPT_OF_THE_CODEX, STUDENT_OF_THE_CODEX] and str(profile.get("name", "")) == "Captain"
	var named_ancient := id == STANDARD_OF_THE_EMPEROR_ASCENDANT and str(profile.get("name", "")) in ["Ancient", "Bladeguard Ancient", "Ancient in Terminator Armour"]
	var eligible: bool = source_eligible or not required.is_empty() or named_captain or named_ancient
	if record.get("source_restricted", false) and not source_eligible: eligible = false
	if source_role in record.get("excluded_source_roles", []): eligible = false
	if not record.get("required_unit_keywords", []).is_empty():
		for keyword: String in record.required_unit_keywords:
			if keyword not in keywords: eligible = false
	for group_value: Variant in record.get("required_unit_keyword_groups", []):
		if not group_value is Array:
			eligible = false
			continue
		var group_matches := false
		for keyword_value: Variant in group_value:
			if str(keyword_value) in keywords:
				group_matches = true
				break
		if not group_matches: eligible = false
	for keyword: String in required:
		if keyword not in keywords and not named_captain and not named_ancient: eligible = false
	if record.get("required_keywords", []).is_empty() and not source_eligible and not named_captain and not named_ancient: eligible = false
	for keyword: String in record.get("forbidden_keywords", []):
		if keyword in keywords: eligible = false
	return eligible

static func for_datasheet(identity: String, detachment: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var short_id := identity.get_slice(":", 3)
	var profile: Variant = null
	for id: String in RECORDS:
		var record: Dictionary = RECORDS[id]
		if str(record.detachment) != detachment: continue
		if short_id in record.datasheets:
			result.append(record.duplicate(true))
			continue
		if profile == null:
			profile = Current.profile(short_id)
		if _record_matches_profile(id, record, short_id, profile):
			result.append(record.duplicate(true))
	return result

static func valid_for(identity: String, enhancement_id: String, detachment: String) -> bool:
	if bool(RECORDS.get(enhancement_id, {}).get("admission_blocked", false)): return false
	var record: Dictionary = RECORDS.get(enhancement_id, {})
	if record.is_empty() or str(record.get("detachment", "")) != detachment: return false
	var short_id := identity.get_slice(":", 3)
	if short_id in record.datasheets: return true
	return _record_matches_profile(enhancement_id, record, short_id, Current.profile(short_id))

static func catalog_records(eligible_identities: Array) -> Array[Dictionary]:
	var marine_profiles: Array[Dictionary] = []
	for identity: String in eligible_identities:
		if not identity.begins_with("40kdc:11e:adeptus-astartes:"):
			continue
		var short_id := identity.get_slice(":", 3)
		marine_profiles.append({"short_id": short_id, "profile": Current.profile(short_id)})
	var result: Array[Dictionary] = []
	for id: String in RECORDS:
		var source_record: Dictionary = RECORDS[id]
		if source_record.get("admission_blocked", false): continue
		var record: Dictionary = source_record.duplicate(true)
		record.datasheets = []
		var source_ids: Array = record.get("source_datasheet_ids", []).duplicate()
		for item: Dictionary in marine_profiles:
			var short_id := str(item.short_id)
			var profile: Dictionary = item.profile
			if not _record_matches_profile(id, source_record, short_id, profile): continue
			record.datasheets.append(short_id)
			var source_id := str(profile.get("source_datasheet_id", ""))
			if not source_id.is_empty() and source_id not in source_ids: source_ids.append(source_id)
		record.source_datasheet_ids = source_ids
		if not record.datasheets.is_empty(): result.append(record)
	return result

static func active(state: Dictionary, squad: int, enhancement_id: String) -> bool:
	if not state.get("squads", {}).has(squad): return false
	var record: Dictionary = RECORDS.get(enhancement_id, {})
	if record.is_empty(): return false
	var owner := int(state.squads[squad].get("owner", -1))
	if not detachment_active(state, str(record.detachment), owner): return false
	if enhancement_id == FURIOUS_ASSAULT:
		if str(state.squads[squad].get("enhancement_id", "")) != FURIOUS_ASSAULT: return false
		for model: int in state.get("units", {}):
			var unit: Dictionary = state.units[model]
			if int(unit.get("squad", -1)) != squad or int(unit.get("wounds", 0)) <= 0: continue
			return valid_for(str(unit.get("definition_id", "")), FURIOUS_ASSAULT, ASSAULT_BRETHREN)
		return false
	var found := false
	var source_eligible := false
	for model: int in state.get("units", {}):
		var unit: Dictionary = state.units[model]
		if int(unit.get("squad", -1)) != squad or int(unit.get("wounds", 0)) <= 0: continue
		found = true
		if model_active(state, model, enhancement_id): source_eligible = true
		elif str(state.squads[squad].get("enhancement_id", "")) == enhancement_id and "ADEPTUS ASTARTES" in unit.get("keywords", []) and valid_for(str(unit.get("definition_id", "")), enhancement_id, str(record.detachment)): source_eligible = true
	if record.get("source_restricted", false): return found and source_eligible
	return found and (record.get("required_keywords", []).is_empty() or source_eligible)

static func model_active(state: Dictionary, model: int, enhancement_id: String) -> bool:
	if not state.get("units", {}).has(model): return false
	var unit: Dictionary = state.units[model]
	if int(unit.get("wounds", 0)) <= 0 or str(unit.get("enhancement_id", "")) != enhancement_id: return false
	var squad := int(unit.get("squad", -1))
	if not state.get("squads", {}).has(squad): return false
	var record: Dictionary = RECORDS.get(enhancement_id, {})
	if record.is_empty(): return false
	if not detachment_active(state, str(record.detachment), int(state.squads[squad].get("owner", -1))): return false
	if "ADEPTUS ASTARTES" not in unit.get("keywords", []): return false
	return valid_for(str(unit.get("definition_id", "")), enhancement_id, str(record.detachment))

static func venator_omni_auspex_active(state: Dictionary, squad: int) -> bool:
	return active(state, squad, PHOBOS_SHOCK_VENATOR) or active(state, squad, PHOBOS_SHADOW_VENATOR)

static func execute_and_redeploy_active(state: Dictionary, squad: int) -> bool:
	return active(state, squad, PHOBOS_SHADOW_EXECUTE_REDEPLOY)

static func oathbound_exemplar_active(state: Dictionary, squad: int) -> bool:
	return active(state, squad, OATHBOUND_EXEMPLAR)

static func augury_servo_host_active(state: Dictionary, squad: int) -> bool:
	return active(state, squad, AUGURY_SERVO_HOST)

static func consecrating_aura_active(state: Dictionary, squad: int) -> bool:
	return active(state, squad, CONSECRATING_AURA)

static func incendiary_animus_active(state: Dictionary, squad: int) -> bool:
	return active(state, squad, INCENDIARY_ANIMUS)

static func zealous_vanguard_active(state: Dictionary, squad: int) -> bool:
	return active(state, squad, ZEALOUS_VANGUARD)

static func linebreaker_onslaught_active(state: Dictionary, squad: int) -> bool:
	return active(state, squad, LINEBREAKER_ONSLAUGHT) and int(state.squads[squad].get("disembarked_turn", -1)) == int(state.get("turn", -2))

static func damocles_class_uplink_bearer(state: Dictionary, model: int) -> bool:
	return model_active(state, model, DAMOCLES_CLASS_UPLINK)

static func damocles_class_uplink_doctrine(state: Dictionary, squad: int) -> String:
	if not state.get("squads", {}).has(squad): return ""
	var effect: Dictionary = state.get("marine_enhancements", {}).get("damocles_doctrine_targets", {}).get(squad, {})
	if int(effect.get("owner", -1)) != int(state.squads[squad].get("owner", -2)) or int(state.get("turn", 0)) >= int(effect.get("expires_turn", -1)): return ""
	var doctrine := str(effect.get("doctrine", ""))
	return doctrine if doctrine in ["devastator", "tactical", "assault"] else ""

static func blocks_snap_shooting(state: Dictionary, squad: int) -> bool:
	return active(state, squad, PHOBOS_SHOCK_SEAL) or linebreaker_onslaught_active(state, squad) or not state.get("unit_abilities", {}).get("snap_shooting_block_targets", {}).get(squad, {}).is_empty()

static func snap_shooting_block_name(state: Dictionary, squad: int) -> String:
	if linebreaker_onslaught_active(state, squad): return "Linebreaker Onslaught"
	if active(state, squad, PHOBOS_SHOCK_SEAL): return "Seal of Shrouding"
	if not state.get("unit_abilities", {}).get("snap_shooting_block_targets", {}).get(squad, {}).is_empty(): return "Murderous Hurricane"
	return "This unit's enhancement"

static func additional_doctrines(state: Dictionary, squad: int) -> Array[String]:
	var result: Array[String] = []
	if active(state, squad, ADEPT_OF_THE_CODEX) or active(state, squad, STUDENT_OF_THE_CODEX) or active(state, squad, TACTICAL_INSIGHT): result.append("tactical")
	var machine_war_doctrine := master_machine_war_doctrine(state, squad)
	if machine_war_doctrine in ["devastator", "tactical"] and machine_war_doctrine not in result: result.append(machine_war_doctrine)
	return result

static func master_machine_war_doctrine(state: Dictionary, squad: int) -> String:
	if not state.get("squads", {}).has(squad): return ""
	var effect: Dictionary = state.get("marine_enhancements", {}).get("master_machine_war_targets", {}).get(squad, {})
	if int(effect.get("owner", -1)) != int(state.squads[squad].get("owner", -2)) or int(state.get("turn", 0)) >= int(effect.get("expires_turn", -1)): return ""
	var doctrine := str(effect.get("doctrine", ""))
	return doctrine if doctrine in ["devastator", "tactical"] else ""

static func master_forged_firearms_bearer(state: Dictionary, model: int) -> bool:
	return model_active(state, model, MASTER_FORGED_FIREARMS)

static func honour_of_vigilance_active(state: Dictionary, squad: int) -> bool:
	return active(state, squad, HONOUR_OF_VIGILANCE)

static func righteous_fervour_active(state: Dictionary, squad: int) -> bool:
	if not active(state, squad, RIGHTEOUS_FERVOUR): return false
	var chapters: Dictionary = state.get("marine_chapters", {})
	var owner := int(state.squads[squad].get("owner", -1))
	if str(chapters.get(owner, chapters.get(str(owner), ""))) != "BLACK TEMPLARS": return false
	for model: int in Geometry.alive(state, squad):
		if str(state.units[model].get("definition_id", "")).get_slice(":", 3) == "crusader-squad": return true
	return false

static func artificer_armour_bearer(state: Dictionary, model: int) -> bool:
	return model_active(state, model, ARTIFICER_ARMOUR)

static func armour_of_antoninus_bearer(state: Dictionary, model: int) -> bool:
	return model_active(state, model, ARMOUR_OF_ANTONINUS)

static func oath_of_macragge_bearer(state: Dictionary, model: int) -> bool:
	return model_active(state, model, OATH_OF_MACRAGGE)

static func veteran_of_behemoth_active(state: Dictionary, squad: int) -> bool:
	return active(state, squad, VETERAN_OF_BEHEMOTH)

static func melee_strength_ap_enhancement_bearer(state: Dictionary, model: int) -> bool:
	return laurels_bearer(state, model) or oath_of_macragge_bearer(state, model)

static func laurels_bearer(state: Dictionary, model: int) -> bool:
	return model_active(state, model, LAURELS_OF_TRIUMPH)

static func standard_bearer(state: Dictionary, model: int) -> bool:
	return model_active(state, model, STANDARD_OF_THE_EMPEROR_ASCENDANT)

static func flesh_is_weak_bearer(state: Dictionary, model: int) -> bool:
	return model_active(state, model, THE_FLESH_IS_WEAK)

static func target_augury_web_bearer(state: Dictionary, model: int) -> bool:
	return model_active(state, model, TARGET_AUGURY_WEB)

static func master_of_the_machine_war_bearer(state: Dictionary, model: int) -> bool:
	return model_active(state, model, MASTER_OF_THE_MACHINE_WAR)

static func adept_of_the_omnissiah_bearer(state: Dictionary, model: int) -> bool:
	return model_active(state, model, ADEPT_OF_THE_OMNISSIAH)

static func imperiums_sword_bearer(state: Dictionary, model: int) -> bool:
	return model_active(state, model, IMPERIUMS_SWORD)

static func furious_assault_active(state: Dictionary, squad: int) -> bool:
	return active(state, squad, FURIOUS_ASSAULT)

static func champion_of_the_deathwing_active(state: Dictionary, squad: int) -> bool:
	return active(state, squad, CHAMPION_OF_THE_DEATHWING)

static func singular_will_active(state: Dictionary, squad: int) -> bool:
	return active(state, squad, SINGULAR_WILL)

static func detachment_active(state: Dictionary, detachment: String, player: int = -1) -> bool:
	if player < 0: return active_detachment(state, detachment)
	return active_detachment(state, detachment, player)

static func laurels_vigilance_discount(state: Dictionary, player: int, target_squad: int, stratagem_id: String) -> int:
	if stratagem_id not in ["fire-overwatch", "heroic-intervention"] or not detachment_active(state, TACTICAL_BRETHREN, player): return 0
	if int(state.get("marine_enhancements", {}).get("laurels_used", {}).get(player, -1)) == int(state.get("round", -2)): return 0
	if not state.get("squads", {}).has(target_squad) or int(state.squads[target_squad].get("owner", -1)) != player: return 0
	var targets: Array[int] = []
	for target_model: int in state.get("units", {}):
		var target: Dictionary = state.units[target_model]
		if int(target.get("squad", -1)) != target_squad or int(target.get("wounds", 0)) <= 0: continue
		if "ADEPTUS ASTARTES" not in target.get("keywords", []) or "BATTLELINE" not in target.get("keywords", []): return 0
		targets.append(target_model)
	if targets.is_empty(): return 0
	for bearer: int in state.get("units", {}):
		if not model_active(state, bearer, LAURELS_OF_VIGILANCE): continue
		for target_model: int in targets:
			if Geometry.edge(state.units[bearer], state.units[target_model]) <= 12.001: return 1
	return 0

static func consume_laurels_vigilance(state: Dictionary, player: int) -> void:
	if not state.has("marine_enhancements"): state.marine_enhancements = {}
	if not state.marine_enhancements.has("laurels_used"): state.marine_enhancements.laurels_used = {}
	state.marine_enhancements.laurels_used[player] = int(state.get("round", 0))

static func standard_fight_choices(state: Dictionary, player: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if not active_detachment(state, GLADIUS, player) or state.get("test_winner", 0) != 0 or state.get("phase", "") != "fight" or int(state.get("fight_actor", -1)) != player or state.get("fight_step", "") != "attacks": return result
	if state.get("marine_enhancements", {}).get("standard_used", {}).get(player, false): return result
	for squad: int in state.get("squads", {}):
		if int(state.squads[squad].get("owner", -1)) != player or state.squads[squad].get("fought", false) or squad not in FightQueue.choices(state, player): continue
		for model: int in Geometry.alive(state, squad):
			if standard_bearer(state, model):
				result.append({"label": "Ancient Exhortation: +1 melee Attack for %s" % str(state.squads[squad].get("name", "unit")), "action": "standard-exhortation", "model": model, "target": squad, "value": ""})
				break
	return result

static func apply_standard_exhortation(state: Dictionary, player: int, selected: Dictionary) -> String:
	var model := int(selected.get("model", -1))
	var squad := int(selected.get("target", -1))
	if standard_fight_choices(state, player).is_empty(): return "Ancient Exhortation is not available for this fight selection."
	var valid_choice := false
	for option: Dictionary in standard_fight_choices(state, player):
		if int(option.model) == model and int(option.target) == squad: valid_choice = true
	if not valid_choice: return "Choose the living bearer’s unit when it is selected to fight."
	if not state.has("marine_enhancements"): state.marine_enhancements = {"standard_used": {}, "standard_active": {}}
	if not state.marine_enhancements.has("standard_used"): state.marine_enhancements.standard_used = {}
	if not state.marine_enhancements.has("standard_active"): state.marine_enhancements.standard_active = {}
	state.marine_enhancements.standard_used[player] = true
	state.marine_enhancements.standard_active[squad] = {"owner": player, "turn": int(state.turn)}
	state.fight_selected = squad
	return ""

static func active_detachment(state: Dictionary, detachment: String, player: int = -1) -> bool:
	var doctrine_state: Dictionary = state.get("combat_doctrines", {})
	if player >= 0:
		var assignments: Dictionary = doctrine_state.get("detachments", {})
		var primary := str(assignments.get(player, assignments.get(str(player), doctrine_state.get("detachment", ""))))
		return DetachmentStateScript.has_detachment(state, player, detachment, primary)
	if str(doctrine_state.get("detachment", "")) == detachment:
		return true
	for owner in [1, 2]:
		var fallback := str(doctrine_state.get("detachments", {}).get(owner, doctrine_state.get("detachments", {}).get(str(owner), "")))
		if DetachmentStateScript.has_detachment(state, owner, detachment, fallback):
			return true
	return false

static func stormseers_wisdom_active(state: Dictionary, squad: int) -> bool:
	return active(state, squad, STORMSEERS_WISDOM)

static func hunters_eye_active(state: Dictionary, squad: int) -> bool:
	return active(state, squad, HUNTERS_EYE)

static func chogorian_huntmaster_active(state: Dictionary, squad: int) -> bool:
	return active(state, squad, CHOGORIAN_HUNTMASTER)

static func ingress_round_allowed(state: Dictionary, squad: int) -> bool:
	return int(state.get("round", 0)) > 1 or chogorian_huntmaster_active(state, squad)

static func redoubtable_machine_spirit_active(state: Dictionary, squad: int) -> bool:
	return active(state, squad, REDOUBTABLE_MACHINE_SPIRIT)

static func gunnery_honours_active(state: Dictionary, squad: int) -> bool:
	return active(state, squad, GUNNERY_HONOURS)

static func lord_of_the_ravenwing_active(state: Dictionary, squad: int) -> bool:
	return active(state, squad, LORD_OF_THE_RAVENWING)

static func tempered_in_battle_active(state: Dictionary, target_squad: int) -> bool:
	if not state.get("squads", {}).has(target_squad) or Geometry.alive(state, target_squad).is_empty(): return false
	var target_owner := int(state.squads[target_squad].get("owner", -1))
	for target_model: int in Geometry.alive(state, target_squad):
		if "ADEPTUS ASTARTES" not in state.units[target_model].get("keywords", []): return false
	for bearer: int in state.get("units", {}):
		var bearer_unit: Dictionary = state.units[bearer]
		var enhancement_id := str(bearer_unit.get("enhancement_id", ""))
		if int(bearer_unit.get("owner", -1)) != target_owner or enhancement_id not in [TEMPERED_IN_BATTLE, FIRESTORM_TEMPERED_IN_BATTLE]: continue
		if not model_active(state, bearer, enhancement_id): continue
		if Geometry.distance_to_target(state, bearer_unit, target_squad) <= 6.0 + Geometry.EPSILON: return true
	return false

static func leadership_reroll_available(state: Dictionary, target_squad: int) -> bool:
	return tempered_in_battle_active(state, target_squad) or Sanguinor.aura_of_fervour_active(state, target_squad)

static func leadership_reroll_name(state: Dictionary, target_squad: int) -> String:
	var sources: Array[String] = []
	if Sanguinor.aura_of_fervour_active(state, target_squad): sources.append("Aura of Fervour")
	if tempered_in_battle_active(state, target_squad): sources.append("Tempered in Battle")
	return " / ".join(sources)

## Resolve the enhancement once at the end of its owner's Command phase.
static func ironstorm_command_healing(state: Dictionary, player: int) -> Array[Dictionary]:
	var results: Array[Dictionary] = []
	if state.get("phase", "") != "command" or int(state.get("active", -1)) != player or not active_detachment(state, IRONSTORM, player): return results
	if not state.has("marine_enhancements"): state.marine_enhancements = {}
	if not state.marine_enhancements.has("ironstorm_healed"): state.marine_enhancements.ironstorm_healed = {}
	for squad: int in state.get("squads", {}):
		if int(state.squads[squad].get("owner", -1)) != player or not redoubtable_machine_spirit_active(state, squad): continue
		var key := "%d:%d" % [int(state.get("turn", 0)), squad]
		if state.marine_enhancements.ironstorm_healed.get(key, false): continue
		state.marine_enhancements.ironstorm_healed[key] = true
		for model: int in Geometry.alive(state, squad):
			var before := int(state.units[model].get("wounds", 0))
			var maximum := int(state.units[model].get("max_wounds", before))
			state.units[model].wounds = mini(maximum, before + 1)
			var restored := int(state.units[model].wounds) - before
			if restored > 0: results.append({"squad": squad, "model": model, "restored": restored})
			break
	return results

static func spearpoint_paragon_bearer(state: Dictionary, model: int) -> bool:
	return model_active(state, model, SPEARPOINT_PARAGON)

static func martial_paragon_active(state: Dictionary, squad: int) -> bool:
	return active(state, squad, MARTIAL_PARAGON)

static func ancient_weapons_bearer(state: Dictionary, model: int) -> bool:
	return model_active(state, model, ANCIENT_WEAPONS)

static func champion_of_first_company_applies_to_unit(state: Dictionary, model: int) -> bool:
	if not state.get("units", {}).has(model): return false
	var squad := int(state.units[model].get("squad", -1))
	if not state.get("squads", {}).has(squad): return false
	for bearer_model: int in state.get("units", {}):
		if int(state.units[bearer_model].get("squad", -1)) != squad: continue
		if model_active(state, bearer_model, CHAMPION_OF_FIRST_COMPANY): return true
	return false

static func deathwing_assault_active(state: Dictionary, squad: int) -> bool:
	return active(state, squad, DEATHWING_ASSAULT)

static func deathwing_assault_bearer(state: Dictionary, model: int) -> bool:
	return model_active(state, model, DEATHWING_ASSAULT)

static func first_movement_ingress_enhancement(state: Dictionary, squad: int) -> String:
	if not state.get("squads", {}).has(squad): return ""
	if thundercowl_turbines_active(state, squad): return THUNDERCOWL_TURBINES
	for model: int in state.get("units", {}):
		if int(state.units[model].get("squad", -1)) != squad: continue
		if model_active(state, model, DEATHWING_ASSAULT): return DEATHWING_ASSAULT
		if model_active(state, model, CORPOREUM_RELIQUARY): return CORPOREUM_RELIQUARY
	return ""

static func thundercowl_turbines_bearer(state: Dictionary, model: int) -> bool:
	if not model_active(state, model, THUNDERCOWL_TURBINES): return false
	var squad := int(state.units[model].get("squad", -1))
	var owner := int(state.squads[squad].get("owner", -1))
	var chapters: Dictionary = state.get("marine_chapters", {})
	if str(chapters.get(owner, chapters.get(str(owner), ""))) != "DARK ANGELS": return false
	var keywords: Array = state.units[model].get("keywords", [])
	return "RAVENWING" in keywords and ("FLY" in keywords or "MOUNTED" in keywords)

static func thundercowl_turbines_active(state: Dictionary, squad: int) -> bool:
	if not state.get("squads", {}).has(squad): return false
	for model: int in state.get("units", {}):
		if int(state.units[model].get("squad", -1)) == squad and thundercowl_turbines_bearer(state, model): return true
	return false

static func standard_melee_attack_bonus(state: Dictionary, squad: int) -> int:
	var active_record: Dictionary = state.get("marine_enhancements", {}).get("standard_active", {}).get(squad, {})
	if active_record.is_empty() or not state.get("squads", {}).has(squad) or str(state.get("phase", "")) != "fight": return 0
	if int(active_record.get("owner", -1)) != int(state.squads[squad].get("owner", -2)) or int(active_record.get("turn", -1)) != int(state.get("turn", -2)): return 0
	return 1

static func artificer_sarcophagus_active(state: Dictionary, squad: int) -> bool:
	return active(state, squad, ARTIFICER_SARCOPHAGUS)

static func venerable_hit_reroll(state: Dictionary, squad: int) -> bool:
	if not state.get("squads", {}).has(squad): return false
	var eligible_target := false
	for model: int in Geometry.alive(state, squad):
		var keywords: Array = state.units[model].get("keywords", [])
		if "ADEPTUS ASTARTES" not in keywords: return false
		if "INFANTRY" in keywords or "MOUNTED" in keywords: eligible_target = true
	if not eligible_target: return false
	for source: int in state.squads:
		if source == squad or state.squads[source].owner != state.squads[squad].owner or not active(state, source, VENERABLE_CHAMPION): continue
		for source_model: int in Geometry.alive(state, source):
			for target_model: int in Geometry.alive(state, squad):
				if Geometry.edge(state.units[source_model], state.units[target_model]) <= 6.001: return true
	return false
