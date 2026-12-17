extends RefCounted
## Single registration point for standard 11e factions admitted to the runtime catalog.
## Central dispatchers query this registry by faction name instead of growing per-faction
## if/elif chains. Adding an admitted faction should require one module entry here plus its
## profile/equipment/rules slice, not edits to army legality, detachment defaults or training.
##
## Rules and datasheet facts remain owned by the faction slice files; this registry only
## carries identity, detachment defaults, enhancement ownership and equipment-adapter metadata.

const StormlanceEnhancements = preload("res://scripts/edition_11/stormlance_enhancements.gd")
const DetachmentStateScript = preload("res://scripts/edition_11/detachment_state.gd")
const RuleTriggerRegistry = preload("res://scripts/edition_11/rule_trigger_registry.gd")
const CurrentMarines = preload("res://scripts/edition_11/current_reference_marine_profiles.gd")
const CurrentNecrons = preload("res://scripts/edition_11/current_reference_necron_profiles.gd")
const CurrentOrks = preload("res://scripts/edition_11/current_reference_orks_profiles.gd")
const CurrentChaosKnights = preload("res://scripts/edition_11/current_reference_chaos_knights_profiles.gd")
const CurrentImperialKnights = preload("res://scripts/edition_11/current_reference_imperial_knights_profiles.gd")
const CurrentVotann = preload("res://scripts/edition_11/current_reference_votann_profiles.gd")
const CurrentDrukhari = preload("res://scripts/edition_11/current_reference_drukhari_profiles.gd")
const CurrentEmperorsChildren = preload("res://scripts/edition_11/current_reference_emperors_children_profiles.gd")
const CurrentGenestealerCults = preload("res://scripts/edition_11/current_reference_genestealer_cults_profiles.gd")
const CurrentGreyKnights = preload("res://scripts/edition_11/current_reference_grey_knights_profiles.gd")
const CurrentAdeptusCustodes = preload("res://scripts/edition_11/current_reference_adeptus_custodes_profiles.gd")
const CurrentImperialAgents = preload("res://scripts/edition_11/current_reference_imperial_agents_profiles.gd")
const CurrentChaosDaemons = preload("res://scripts/edition_11/current_reference_chaos_daemons_profiles.gd")
const CurrentWorldEaters = preload("res://scripts/edition_11/current_reference_world_eaters_profiles.gd")
const CurrentThousandSons = preload("res://scripts/edition_11/current_reference_thousand_sons_profiles.gd")
const CurrentDeathGuard = preload("res://scripts/edition_11/current_reference_death_guard_profiles.gd")
const CurrentAdeptaSororitas = preload("res://scripts/edition_11/current_reference_adepta_sororitas_profiles.gd")
const CurrentAdeptusMechanicus = preload("res://scripts/edition_11/current_reference_adeptus_mechanicus_profiles.gd")
const CurrentTauEmpire = preload("res://scripts/edition_11/current_reference_tau_empire_profiles.gd")
const CurrentTyranids = preload("res://scripts/edition_11/current_reference_tyranids_profiles.gd")
const CurrentChaosSpaceMarines = preload("res://scripts/edition_11/current_reference_chaos_space_marines_profiles.gd")
const CurrentAeldari = preload("res://scripts/edition_11/current_reference_aeldari_profiles.gd")
const CurrentAstraMilitarum = preload("res://scripts/edition_11/current_reference_astra_militarum_profiles.gd")
const WarHorde = preload("res://scripts/edition_11/war_horde.gd")
const OrksRules = preload("res://scripts/edition_11/orks_rules.gd")
const ChaosKnightsRules = preload("res://scripts/edition_11/chaos_knights_rules.gd")
const ImperialKnightsRules = preload("res://scripts/edition_11/imperial_knights_rules.gd")
const ChaosKnightsSecondaryDetachments = preload("res://scripts/edition_11/chaos_knights_secondary_detachments.gd")
const ChaosKnightsUnitAbilities = preload("res://scripts/edition_11/chaos_knights_unit_abilities.gd")
const ImperialKnightsSecondaryDetachments = preload("res://scripts/edition_11/imperial_knights_secondary_detachments.gd")
const ImperialKnightsUnitAbilities = preload("res://scripts/edition_11/imperial_knights_unit_abilities.gd")
const VotannRules = preload("res://scripts/edition_11/votann_rules.gd")
const VotannUnitAbilities = preload("res://scripts/edition_11/votann_unit_abilities.gd")
const DrukhariRules = preload("res://scripts/edition_11/drukhari_rules.gd")
const DrukhariUnitAbilities = preload("res://scripts/edition_11/drukhari_unit_abilities.gd")
const EmperorsChildrenRules = preload("res://scripts/edition_11/emperors_children_rules.gd")
const EmperorsChildrenUnitAbilities = preload("res://scripts/edition_11/emperors_children_unit_abilities.gd")
const GenestealerCultsRules = preload("res://scripts/edition_11/genestealer_cults_rules.gd")
const GenestealerCultsUnitAbilities = preload("res://scripts/edition_11/genestealer_cults_unit_abilities.gd")
const GreyKnightsRules = preload("res://scripts/edition_11/grey_knights_rules.gd")
const GreyKnightsUnitAbilities = preload("res://scripts/edition_11/grey_knights_unit_abilities.gd")
const AdeptusCustodesRules = preload("res://scripts/edition_11/adeptus_custodes_rules.gd")
const AdeptusCustodesUnitAbilities = preload("res://scripts/edition_11/adeptus_custodes_unit_abilities.gd")
const ImperialAgentsRules = preload("res://scripts/edition_11/imperial_agents_rules.gd")
const ChaosDaemonsRules = preload("res://scripts/edition_11/chaos_daemons_rules.gd")
const WorldEatersRules = preload("res://scripts/edition_11/world_eaters_rules.gd")
const ThousandSonsRules = preload("res://scripts/edition_11/thousand_sons_rules.gd")
const DeathGuardRules = preload("res://scripts/edition_11/death_guard_rules.gd")
const AdeptaSororitasRules = preload("res://scripts/edition_11/adepta_sororitas_rules.gd")
const AdeptusMechanicusRules = preload("res://scripts/edition_11/adeptus_mechanicus_rules.gd")
const TauEmpireRules = preload("res://scripts/edition_11/tau_empire_rules.gd")
const TyranidsRules = preload("res://scripts/edition_11/tyranids_rules.gd")
const ChaosSpaceMarinesRules = preload("res://scripts/edition_11/chaos_space_marines_rules.gd")
const AeldariRules = preload("res://scripts/edition_11/aeldari_rules.gd")
const AstraMilitarumRules = preload("res://scripts/edition_11/astra_militarum_rules.gd")
const NecronRules = preload("res://scripts/edition_11/necron_rules.gd")
const VotannSecondaryDetachments = preload("res://scripts/edition_11/votann_secondary_detachments.gd")
const GreenTide = preload("res://scripts/edition_11/green_tide.gd")
const SpearheadAtArms = preload("res://scripts/edition_11/spearhead_at_arms.gd")
const LordsOfDread = preload("res://scripts/edition_11/lords_of_dread.gd")
const NecronEquipment = preload("res://scripts/edition_11/necron_saved_equipment.gd")
const OrkEquipment = preload("res://scripts/edition_11/ork_saved_equipment.gd")
const ChaosKnightsEquipment = preload("res://scripts/edition_11/chaos_knights_saved_equipment.gd")
const ImperialKnightsEquipment = preload("res://scripts/edition_11/imperial_knights_saved_equipment.gd")
const VotannEquipment = preload("res://scripts/edition_11/votann_saved_equipment.gd")
const DrukhariEquipment = preload("res://scripts/edition_11/drukhari_saved_equipment.gd")
const EmperorsChildrenEquipment = preload("res://scripts/edition_11/emperors_children_saved_equipment.gd")
const GenestealerCultsEquipment = preload("res://scripts/edition_11/genestealer_cults_saved_equipment.gd")
const GreyKnightsEquipment = preload("res://scripts/edition_11/grey_knights_saved_equipment.gd")
const AdeptusCustodesEquipment = preload("res://scripts/edition_11/adeptus_custodes_saved_equipment.gd")
const ImperialAgentsEquipment = preload("res://scripts/edition_11/imperial_agents_saved_equipment.gd")
const ChaosDaemonsEquipment = preload("res://scripts/edition_11/chaos_daemons_saved_equipment.gd")
const WorldEatersEquipment = preload("res://scripts/edition_11/world_eaters_saved_equipment.gd")
const ThousandSonsEquipment = preload("res://scripts/edition_11/thousand_sons_saved_equipment.gd")
const DeathGuardEquipment = preload("res://scripts/edition_11/death_guard_saved_equipment.gd")
const AdeptaSororitasEquipment = preload("res://scripts/edition_11/adepta_sororitas_saved_equipment.gd")
const AdeptusMechanicusEquipment = preload("res://scripts/edition_11/adeptus_mechanicus_saved_equipment.gd")
const TauEmpireEquipment = preload("res://scripts/edition_11/tau_empire_saved_equipment.gd")
const TyranidsEquipment = preload("res://scripts/edition_11/tyranids_saved_equipment.gd")
const ChaosSpaceMarinesEquipment = preload("res://scripts/edition_11/chaos_space_marines_saved_equipment.gd")
const AeldariEquipment = preload("res://scripts/edition_11/aeldari_saved_equipment.gd")
const AstraMilitarumEquipment = preload("res://scripts/edition_11/astra_militarum_saved_equipment.gd")

static func _merge_enhancements(primary: Dictionary, secondary: Dictionary, primary_detachment: String) -> Dictionary:
	var merged := {}
	for key: Variant in primary:
		var rec: Dictionary = primary[key].duplicate(true)
		if not rec.has("detachment"): rec.detachment = primary_detachment
		merged[key] = rec
	for key: Variant in secondary:
		merged[key] = secondary[key].duplicate(true)
	return merged

static var MODULES: Dictionary = {
	"Space Marines": {
		"id": "space-marines",
		"folder": "adeptus-astartes",
		"prefix": "40kdc:11e:adeptus-astartes:",
		"display_name": "Space Marines",
		"profile_loader": CurrentMarines,
		"rules_handler": "scripts/edition_11/combat_doctrines.gd",
		"enhancement_records": StormlanceEnhancements.RECORDS,
		"detachment_id": "",
		"detachment_option_key": "marine_detachment",
		"default_detachment": "gladius",
		"enhancement_requires_character": false,
		"enhancement_excludes_epic_hero": false,
		"enhancement_eligible_slugs": [],
		"enhancement_ownership_error": "Enhancement %s is only available to Space Marines.",
		"enhancement_eligibility_error": "",
	},
	"Necrons": {
		"id": "necrons",
		"folder": "necrons",
		"prefix": "40kdc:11e:necrons:",
		"display_name": "Necrons",
		"profile_loader": CurrentNecrons,
		"rules_handler": "scripts/edition_11/necron_rules.gd",
		"rules_module": NecronRules,
		"detachments_table": NecronRules.DETACHMENTS,
		"equipment_adapter": NecronEquipment,
		"saved_equipment_lock_key": "necron_saved_equipment_locked",
		"publish_catalog_enhancements": true,
		"enhancement_records": NecronRules.ENHANCEMENTS,
		"detachment_id": "awakened-dynasty",
		"detachment_option_key": "necron_detachment",
		"default_detachment": "awakened-dynasty",
		"enhancement_requires_character": false,
		"enhancement_excludes_epic_hero": false,
		"enhancement_eligible_slugs": [],
		"enhancement_ownership_error": "Enhancement %s is only available to Necrons.",
		"enhancement_eligibility_error": "Enhancement %s is not eligible for this Necron unit.",
	},
	"Orks": {
		"id": "orks",
		"folder": "orks",
		"prefix": "40kdc:11e:orks:",
		"display_name": "Orks",
		"profile_loader": CurrentOrks,
		"rules_handler": "scripts/edition_11/orks_rules.gd",
		"rules_module": OrksRules,
		"detachments_table": OrksRules.DETACHMENTS,
		"equipment_adapter": OrkEquipment,
		"saved_equipment_lock_key": "ork_saved_equipment_locked",
		"publish_catalog_enhancements": true,
		"enhancement_records": OrksRules.ENHANCEMENTS,
		"detachment_id": WarHorde.DETACHMENT_ID,
		"detachment_option_key": "ork_detachment",
		"default_detachment": "war-horde",
		"enhancement_requires_character": false,
		"enhancement_excludes_epic_hero": true,
		"enhancement_eligible_slugs": [],
		"enhancement_ownership_error": "Enhancement %s is only available to Orks.",
		"enhancement_eligibility_error": "Enhancement %s is not eligible for this Orks unit.",
	},
	"Chaos Knights": {
		"id": "chaos-knights",
		"folder": "chaos-knights",
		"prefix": "40kdc:11e:chaos-knights:",
		"display_name": "Chaos Knights",
		"profile_loader": CurrentChaosKnights,
		"rules_handler": "scripts/edition_11/chaos_knights_rules.gd",
		"rules_module": ChaosKnightsSecondaryDetachments,
		"unit_abilities_module": ChaosKnightsUnitAbilities,
		"detachments_table": ChaosKnightsRules.DETACHMENTS,
		"equipment_adapter": ChaosKnightsEquipment,
		"saved_equipment_lock_key": "chaos_knights_saved_equipment_locked",
		"publish_catalog_enhancements": true,
		"enhancement_records": ChaosKnightsRules.ENHANCEMENTS,
		"detachment_id": ChaosKnightsRules.DETACHMENT_ID,
		"detachment_option_key": "chaos_knights_detachment",
		"default_detachment": "traitoris-lance",
		"enhancement_requires_character": false,
		"enhancement_excludes_epic_hero": false,
		"enhancement_eligible_slugs": [],
		"enhancement_ownership_error": "Enhancement %s is only available to Chaos Knights.",
		"enhancement_eligibility_error": "Enhancement %s is not eligible for this Chaos Knights unit.",
	},
	"Imperial Knights": {
		"id": "imperial-knights",
		"folder": "imperial-knights",
		"prefix": "40kdc:11e:imperial-knights:",
		"display_name": "Imperial Knights",
		"profile_loader": CurrentImperialKnights,
		"rules_handler": "scripts/edition_11/imperial_knights_rules.gd",
		"rules_module": ImperialKnightsSecondaryDetachments,
		"unit_abilities_module": ImperialKnightsUnitAbilities,
		"detachments_table": ImperialKnightsRules.DETACHMENTS,
		"equipment_adapter": ImperialKnightsEquipment,
		"saved_equipment_lock_key": "imperial_knights_saved_equipment_locked",
		"publish_catalog_enhancements": true,
		"enhancement_records": ImperialKnightsRules.ENHANCEMENTS,
		"detachment_id": ImperialKnightsRules.DETACHMENT_ID,
		"detachment_option_key": "imperial_knights_detachment",
		"default_detachment": "valourstrike-lance",
		"enhancement_requires_character": false,
		"enhancement_excludes_epic_hero": false,
		"enhancement_eligible_slugs": [],
		"enhancement_ownership_error": "Enhancement %s is only available to Imperial Knights.",
		"enhancement_eligibility_error": "Enhancement %s is not eligible for this Imperial Knights unit.",
	},
	"Leagues of Votann": {
		"id": "leagues-of-votann",
		"folder": "leagues-of-votann",
		"prefix": "40kdc:11e:leagues-of-votann:",
		"display_name": "Leagues of Votann",
		"profile_loader": CurrentVotann,
		"rules_handler": "scripts/edition_11/votann_rules.gd",
		"rules_module": VotannSecondaryDetachments,
		"unit_abilities_module": VotannUnitAbilities,
		"detachments_table": VotannRules.DETACHMENTS,
		"equipment_adapter": VotannEquipment,
		"saved_equipment_lock_key": "votann_saved_equipment_locked",
		"publish_catalog_enhancements": true,
		"enhancement_records": VotannRules.ENHANCEMENTS,
		"detachment_id": VotannRules.DETACHMENT_ID,
		"detachment_option_key": "votann_detachment",
		"default_detachment": "needgaard-oathband",
		"enhancement_requires_character": false,
		"enhancement_excludes_epic_hero": false,
		"enhancement_eligible_slugs": [],
		"enhancement_ownership_error": "Enhancement %s is only available to Leagues of Votann.",
		"enhancement_eligibility_error": "Enhancement %s is not eligible for this Leagues of Votann unit.",
	},
	"Drukhari": {
		"id": "drukhari",
		"folder": "drukhari",
		"prefix": "40kdc:11e:drukhari:",
		"display_name": "Drukhari",
		"profile_loader": CurrentDrukhari,
		"rules_handler": "scripts/edition_11/drukhari_rules.gd",
		"unit_abilities_module": DrukhariUnitAbilities,
		"equipment_adapter": DrukhariEquipment,
		"saved_equipment_lock_key": "drukhari_saved_equipment_locked",
		"default_equipment_points": true,
		"enhancement_records": DrukhariRules.ENHANCEMENTS,
		"detachment_id": DrukhariRules.DETACHMENT_ID,
		"detachment_option_key": "drukhari_detachment",
		"default_detachment": "skysplinter-assault",
		"enhancement_requires_character": true,
		"enhancement_excludes_epic_hero": true,
		"enhancement_eligible_slugs": DrukhariRules.ENHANCEMENT_ELIGIBLE_SLUGS,
		"enhancement_ownership_error": "Enhancement %s is only available to Drukhari.",
		"enhancement_eligibility_error": "Enhancement %s requires a non-Epic-Hero Drukhari Character model.",
	},
	"Emperor's Children": {
		"id": "emperors-children",
		"folder": "emperors-children",
		"prefix": "40kdc:11e:emperors-children:",
		"display_name": "Emperor's Children",
		"profile_loader": CurrentEmperorsChildren,
		"rules_handler": "scripts/edition_11/emperors_children_rules.gd",
		"unit_abilities_module": EmperorsChildrenUnitAbilities,
		"equipment_adapter": EmperorsChildrenEquipment,
		"saved_equipment_lock_key": "emperors_children_saved_equipment_locked",
		"default_equipment_points": true,
		"enhancement_records": EmperorsChildrenRules.ENHANCEMENTS,
		"detachment_id": EmperorsChildrenRules.DETACHMENT_ID,
		"detachment_option_key": "emperors_children_detachment",
		"default_detachment": "mercurial-host",
		"enhancement_requires_character": true,
		"enhancement_excludes_epic_hero": true,
		"enhancement_eligible_slugs": EmperorsChildrenRules.ENHANCEMENT_ELIGIBLE_SLUGS,
		"enhancement_ownership_error": "Enhancement %s is only available to Emperor's Children.",
		"enhancement_eligibility_error": "Enhancement %s requires a non-Epic-Hero Emperor's Children Character model.",
	},
	"Genestealer Cults": {
		"id": "genestealer-cults",
		"folder": "genestealer-cults",
		"prefix": "40kdc:11e:genestealer-cults:",
		"display_name": "Genestealer Cults",
		"profile_loader": CurrentGenestealerCults,
		"rules_handler": "scripts/edition_11/genestealer_cults_rules.gd",
		"unit_abilities_module": GenestealerCultsUnitAbilities,
		"equipment_adapter": GenestealerCultsEquipment,
		"saved_equipment_lock_key": "genestealer_cults_saved_equipment_locked",
		"default_equipment_points": true,
		"enhancement_records": GenestealerCultsRules.ENHANCEMENTS,
		"detachment_id": GenestealerCultsRules.DETACHMENT_ID,
		"detachment_option_key": "genestealer_cults_detachment",
		"default_detachment": "host-of-ascension",
		"enhancement_requires_character": true,
		"enhancement_excludes_epic_hero": true,
		"enhancement_eligible_slugs": GenestealerCultsRules.ENHANCEMENT_ELIGIBLE_SLUGS,
		"enhancement_ownership_error": "Enhancement %s is only available to Genestealer Cults.",
		"enhancement_eligibility_error": "Enhancement %s requires a non-Epic-Hero Genestealer Cults Character model.",
	},
	"Grey Knights": {
		"id": "grey-knights",
		"folder": "grey-knights",
		"prefix": "40kdc:11e:grey-knights:",
		"display_name": "Grey Knights",
		"profile_loader": CurrentGreyKnights,
		"rules_handler": "scripts/edition_11/grey_knights_rules.gd",
		"unit_abilities_module": GreyKnightsUnitAbilities,
		"equipment_adapter": GreyKnightsEquipment,
		"saved_equipment_lock_key": "grey_knights_saved_equipment_locked",
		"default_equipment_points": true,
		"enhancement_records": GreyKnightsRules.ENHANCEMENTS,
		"detachment_id": GreyKnightsRules.DETACHMENT_ID,
		"detachment_option_key": "grey_knights_detachment",
		"default_detachment": "brotherhood-strike",
		"enhancement_requires_character": true,
		"enhancement_excludes_epic_hero": true,
		"enhancement_eligible_slugs": GreyKnightsRules.ENHANCEMENT_ELIGIBLE_SLUGS,
		"enhancement_ownership_error": "Enhancement %s is only available to Grey Knights.",
		"enhancement_eligibility_error": "Enhancement %s requires a non-Epic-Hero Grey Knights Character model.",
	},
	"Adeptus Custodes": {
		"id": "adeptus-custodes",
		"folder": "adeptus-custodes",
		"prefix": "40kdc:11e:adeptus-custodes:",
		"display_name": "Adeptus Custodes",
		"profile_loader": CurrentAdeptusCustodes,
		"rules_handler": "scripts/edition_11/adeptus_custodes_rules.gd",
		"unit_abilities_module": AdeptusCustodesUnitAbilities,
		"equipment_adapter": AdeptusCustodesEquipment,
		"saved_equipment_lock_key": "adeptus_custodes_saved_equipment_locked",
		"default_equipment_points": true,
		"enhancement_records": AdeptusCustodesRules.ENHANCEMENTS,
		"detachment_id": AdeptusCustodesRules.DETACHMENT_ID,
		"detachment_option_key": "adeptus_custodes_detachment",
		"default_detachment": "lions-of-the-emperor",
		"enhancement_requires_character": true,
		"enhancement_excludes_epic_hero": true,
		"enhancement_eligible_slugs": AdeptusCustodesRules.ENHANCEMENT_ELIGIBLE_SLUGS,
		"enhancement_ownership_error": "Enhancement %s is only available to Adeptus Custodes.",
		"enhancement_eligibility_error": "Enhancement %s requires a Shield-Captain in Allarus Terminator Armour model.",
	},
	"Imperial Agents": {
		"id": "imperial-agents",
		"folder": "imperial-agents",
		"prefix": "40kdc:11e:imperial-agents:",
		"display_name": "Imperial Agents",
		"profile_loader": CurrentImperialAgents,
		"rules_handler": "scripts/edition_11/imperial_agents_rules.gd",
		"rules_module": ImperialAgentsRules,
		"detachments_table": ImperialAgentsRules.DETACHMENTS,
		"equipment_adapter": ImperialAgentsEquipment,
		"saved_equipment_lock_key": "imperial_agents_saved_equipment_locked",
		"default_equipment_points": true,
		"publish_catalog_enhancements": true,
		"enhancement_records": ImperialAgentsRules.ENHANCEMENTS,
		"detachment_id": ImperialAgentsRules.DETACHMENT_ID,
		"detachment_option_key": "imperial_agents_detachment",
		"default_detachment": ImperialAgentsRules.DETACHMENT_ID,
		"enhancement_requires_character": true,
		"enhancement_excludes_epic_hero": true,
		"enhancement_eligible_slugs": ImperialAgentsRules.ENHANCEMENT_ELIGIBLE_SLUGS,
		"enhancement_ownership_error": "Enhancement %s is only available to Imperial Agents.",
		"enhancement_eligibility_error": "Enhancement %s requires an eligible non-Epic-Hero Imperial Agents Character.",
	},
	"Chaos Daemons": {
		"id": "chaos-daemons",
		"folder": "chaos-daemons",
		"prefix": "40kdc:11e:chaos-daemons:",
		"display_name": "Chaos Daemons",
		"profile_loader": CurrentChaosDaemons,
		"rules_handler": "scripts/edition_11/chaos_daemons_rules.gd",
		"rules_module": ChaosDaemonsRules,
		"detachments_table": ChaosDaemonsRules.DETACHMENTS,
		"equipment_adapter": ChaosDaemonsEquipment,
		"saved_equipment_lock_key": "chaos_daemons_saved_equipment_locked",
		"default_equipment_points": true,
		"publish_catalog_enhancements": true,
		"enhancement_records": ChaosDaemonsRules.ENHANCEMENTS,
		"detachment_id": ChaosDaemonsRules.DETACHMENT_ID,
		"detachment_option_key": "chaos_daemons_detachment",
		"default_detachment": ChaosDaemonsRules.DETACHMENT_ID,
		"enhancement_requires_character": true,
		"enhancement_excludes_epic_hero": true,
		"enhancement_eligible_slugs": ChaosDaemonsRules.ENHANCEMENT_ELIGIBLE_SLUGS,
		"enhancement_ownership_error": "Enhancement %s is only available to Chaos Daemons.",
		"enhancement_eligibility_error": "Enhancement %s requires an eligible non-Epic-Hero Chaos Daemons Character matching the Enhancement god keyword.",
	},
	"World Eaters": {
		"id": "world-eaters",
		"folder": "world-eaters",
		"prefix": "40kdc:11e:world-eaters:",
		"display_name": "World Eaters",
		"profile_loader": CurrentWorldEaters,
		"rules_handler": "scripts/edition_11/world_eaters_rules.gd",
		"rules_module": WorldEatersRules,
		"detachments_table": WorldEatersRules.DETACHMENTS,
		"equipment_adapter": WorldEatersEquipment,
		"saved_equipment_lock_key": "world_eaters_saved_equipment_locked",
		"default_equipment_points": true,
		"publish_catalog_enhancements": true,
		"enhancement_records": WorldEatersRules.ENHANCEMENTS,
		"detachment_id": WorldEatersRules.DETACHMENT_ID,
		"detachment_option_key": "world_eaters_detachment",
		"default_detachment": WorldEatersRules.DETACHMENT_ID,
		"enhancement_requires_character": true,
		"enhancement_excludes_epic_hero": true,
		"enhancement_eligible_slugs": WorldEatersRules.ENHANCEMENT_ELIGIBLE_SLUGS,
		"enhancement_ownership_error": "Enhancement %s is only available to World Eaters.",
		"enhancement_eligibility_error": "Enhancement %s requires a non-Epic-Hero World Eaters Character model.",
	},
	"Thousand Sons": {
		"id": "thousand-sons",
		"folder": "thousand-sons",
		"prefix": "40kdc:11e:thousand-sons:",
		"display_name": "Thousand Sons",
		"profile_loader": CurrentThousandSons,
		"rules_handler": "scripts/edition_11/thousand_sons_rules.gd",
		"rules_module": ThousandSonsRules,
		"detachments_table": ThousandSonsRules.DETACHMENTS,
		"equipment_adapter": ThousandSonsEquipment,
		"saved_equipment_lock_key": "thousand_sons_saved_equipment_locked",
		"default_equipment_points": true,
		"publish_catalog_enhancements": true,
		"enhancement_records": ThousandSonsRules.ENHANCEMENTS,
		"detachment_id": ThousandSonsRules.DETACHMENT_ID,
		"detachment_option_key": "thousand_sons_detachment",
		"default_detachment": ThousandSonsRules.DETACHMENT_ID,
		"enhancement_requires_character": true,
		"enhancement_excludes_epic_hero": true,
		"enhancement_eligible_slugs": ThousandSonsRules.ENHANCEMENT_ELIGIBLE_SLUGS,
		"enhancement_ownership_error": "Enhancement %s is only available to Thousand Sons.",
		"enhancement_eligibility_error": "Enhancement %s requires an eligible non-Epic-Hero Thousand Sons Character model.",
	},
	"Death Guard": {
		"id": "death-guard",
		"folder": "death-guard",
		"prefix": "40kdc:11e:death-guard:",
		"display_name": "Death Guard",
		"profile_loader": CurrentDeathGuard,
		"rules_handler": "scripts/edition_11/death_guard_rules.gd",
		"rules_module": DeathGuardRules,
		"detachments_table": DeathGuardRules.DETACHMENTS,
		"equipment_adapter": DeathGuardEquipment,
		"saved_equipment_lock_key": "death_guard_saved_equipment_locked",
		"default_equipment_points": true,
		"publish_catalog_enhancements": true,
		"enhancement_records": DeathGuardRules.ENHANCEMENTS,
		"detachment_id": DeathGuardRules.DETACHMENT_ID,
		"detachment_option_key": "death_guard_detachment",
		"default_detachment": DeathGuardRules.DETACHMENT_ID,
		"enhancement_requires_character": true,
		"enhancement_excludes_epic_hero": true,
		"enhancement_eligible_slugs": DeathGuardRules.ENHANCEMENT_ELIGIBLE_SLUGS,
		"enhancement_ownership_error": "Enhancement %s is only available to Death Guard.",
		"enhancement_eligibility_error": "Enhancement %s requires a non-Epic-Hero Death Guard Character model.",
	},
	"Adepta Sororitas": {
		"id": "adepta-sororitas",
		"folder": "adepta-sororitas",
		"prefix": "40kdc:11e:adepta-sororitas:",
		"display_name": "Adepta Sororitas",
		"profile_loader": CurrentAdeptaSororitas,
		"rules_handler": "scripts/edition_11/adepta_sororitas_rules.gd",
		"rules_module": AdeptaSororitasRules,
		"detachments_table": AdeptaSororitasRules.DETACHMENTS,
		"equipment_adapter": AdeptaSororitasEquipment,
		"saved_equipment_lock_key": "adepta_sororitas_saved_equipment_locked",
		"default_equipment_points": true,
		"publish_catalog_enhancements": true,
		"enhancement_records": AdeptaSororitasRules.ENHANCEMENTS,
		"detachment_id": AdeptaSororitasRules.DETACHMENT_ID,
		"detachment_option_key": "adepta_sororitas_detachment",
		"default_detachment": AdeptaSororitasRules.DETACHMENT_ID,
		"enhancement_requires_character": true,
		"enhancement_excludes_epic_hero": true,
		"enhancement_eligible_slugs": AdeptaSororitasRules.ENHANCEMENT_ELIGIBLE_SLUGS,
		"enhancement_ownership_error": "Enhancement %s is only available to Adepta Sororitas.",
		"enhancement_eligibility_error": "Enhancement %s requires an eligible non-Epic-Hero Adepta Sororitas Character model.",
	},
	"Adeptus Mechanicus": {
		"id": "adeptus-mechanicus",
		"folder": "adeptus-mechanicus",
		"prefix": "40kdc:11e:adeptus-mechanicus:",
		"display_name": "Adeptus Mechanicus",
		"profile_loader": CurrentAdeptusMechanicus,
		"rules_handler": "scripts/edition_11/adeptus_mechanicus_rules.gd",
		"rules_module": AdeptusMechanicusRules,
		"detachments_table": AdeptusMechanicusRules.DETACHMENTS,
		"equipment_adapter": AdeptusMechanicusEquipment,
		"saved_equipment_lock_key": "adeptus_mechanicus_saved_equipment_locked",
		"default_equipment_points": true,
		"publish_catalog_enhancements": true,
		"enhancement_records": AdeptusMechanicusRules.ENHANCEMENTS,
		"detachment_id": AdeptusMechanicusRules.DETACHMENT_ID,
		"detachment_option_key": "adeptus_mechanicus_detachment",
		"default_detachment": AdeptusMechanicusRules.DETACHMENT_ID,
		"enhancement_requires_character": true,
		"enhancement_excludes_epic_hero": true,
		"enhancement_eligible_slugs": AdeptusMechanicusRules.ENHANCEMENT_ELIGIBLE_SLUGS,
		"enhancement_ownership_error": "Enhancement %s is only available to Adeptus Mechanicus.",
		"enhancement_eligibility_error": "Enhancement %s requires a non-Epic-Hero Adeptus Mechanicus Character model.",
	},
	"T'au Empire": {
		"id": "tau-empire",
		"folder": "tau-empire",
		"prefix": "40kdc:11e:tau-empire:",
		"display_name": "T'au Empire",
		"profile_loader": CurrentTauEmpire,
		"rules_handler": "scripts/edition_11/tau_empire_rules.gd",
		"rules_module": TauEmpireRules,
		"detachments_table": TauEmpireRules.DETACHMENTS,
		"equipment_adapter": TauEmpireEquipment,
		"saved_equipment_lock_key": "tau_empire_saved_equipment_locked",
		"default_equipment_points": true,
		"publish_catalog_enhancements": true,
		"enhancement_records": TauEmpireRules.ENHANCEMENTS,
		"detachment_id": TauEmpireRules.DETACHMENT_ID,
		"detachment_option_key": "tau_empire_detachment",
		"default_detachment": TauEmpireRules.DETACHMENT_ID,
		"enhancement_requires_character": true,
		"enhancement_excludes_epic_hero": true,
		"enhancement_eligible_slugs": TauEmpireRules.ENHANCEMENT_ELIGIBLE_SLUGS,
		"enhancement_ownership_error": "Enhancement %s is only available to T'au Empire.",
		"enhancement_eligibility_error": "Enhancement %s requires an eligible non-Epic-Hero T'au Empire Character model.",
	},
	"Tyranids": {
		"id": "tyranids",
		"folder": "tyranids",
		"prefix": "40kdc:11e:tyranids:",
		"display_name": "Tyranids",
		"profile_loader": CurrentTyranids,
		"rules_handler": "scripts/edition_11/tyranids_rules.gd",
		"rules_module": TyranidsRules,
		"detachments_table": TyranidsRules.DETACHMENTS,
		"equipment_adapter": TyranidsEquipment,
		"saved_equipment_lock_key": "tyranids_saved_equipment_locked",
		"default_equipment_points": true,
		"publish_catalog_enhancements": true,
		"enhancement_records": TyranidsRules.ENHANCEMENTS,
		"detachment_id": TyranidsRules.DETACHMENT_ID,
		"detachment_option_key": "tyranids_detachment",
		"default_detachment": TyranidsRules.DETACHMENT_ID,
		"enhancement_requires_character": true,
		"enhancement_excludes_epic_hero": true,
		"enhancement_eligible_slugs": TyranidsRules.ENHANCEMENT_ELIGIBLE_SLUGS,
		"enhancement_ownership_error": "Enhancement %s is only available to Tyranids.",
		"enhancement_eligibility_error": "Enhancement %s requires a non-Epic-Hero Tyranids Character model.",
	},
	"Chaos Space Marines": {
		"id": "chaos-space-marines",
		"folder": "chaos-space-marines",
		"prefix": "40kdc:11e:chaos-space-marines:",
		"display_name": "Chaos Space Marines",
		"profile_loader": CurrentChaosSpaceMarines,
		"rules_handler": "scripts/edition_11/chaos_space_marines_rules.gd",
		"rules_module": ChaosSpaceMarinesRules,
		"detachments_table": ChaosSpaceMarinesRules.DETACHMENTS,
		"equipment_adapter": ChaosSpaceMarinesEquipment,
		"saved_equipment_lock_key": "chaos_space_marines_saved_equipment_locked",
		"default_equipment_points": true,
		"publish_catalog_enhancements": true,
		"enhancement_records": ChaosSpaceMarinesRules.ENHANCEMENTS,
		"detachment_id": ChaosSpaceMarinesRules.DETACHMENT_ID,
		"detachment_option_key": "chaos_space_marines_detachment",
		"default_detachment": ChaosSpaceMarinesRules.DETACHMENT_ID,
		"enhancement_requires_character": true,
		"enhancement_excludes_epic_hero": true,
		"enhancement_eligible_slugs": ChaosSpaceMarinesRules.ENHANCEMENT_ELIGIBLE_SLUGS,
		"enhancement_ownership_error": "Enhancement %s is only available to Chaos Space Marines.",
		"enhancement_eligibility_error": "Enhancement %s requires a non-Epic-Hero Heretic Astartes Character model.",
	},
	"Aeldari": {
		"id": "aeldari",
		"folder": "aeldari",
		"prefix": "40kdc:11e:aeldari:",
		"display_name": "Aeldari",
		"profile_loader": CurrentAeldari,
		"rules_handler": "scripts/edition_11/aeldari_rules.gd",
		"rules_module": AeldariRules,
		"detachments_table": AeldariRules.DETACHMENTS,
		"equipment_adapter": AeldariEquipment,
		"saved_equipment_lock_key": "aeldari_saved_equipment_locked",
		"default_equipment_points": true,
		"publish_catalog_enhancements": true,
		"enhancement_records": AeldariRules.ENHANCEMENTS,
		"detachment_id": AeldariRules.DETACHMENT_ID,
		"detachment_option_key": "aeldari_detachment",
		"default_detachment": AeldariRules.DETACHMENT_ID,
		"enhancement_requires_character": true,
		"enhancement_excludes_epic_hero": true,
		"enhancement_eligible_slugs": AeldariRules.ENHANCEMENT_ELIGIBLE_SLUGS,
		"enhancement_ownership_error": "Enhancement %s is only available to Aeldari.",
		"enhancement_eligibility_error": "Enhancement %s requires a non-Epic-Hero Aeldari Character model.",
	},
	"Astra Militarum": {
		"id": "astra-militarum",
		"folder": "astra-militarum",
		"prefix": "40kdc:11e:astra-militarum:",
		"display_name": "Astra Militarum",
		"profile_loader": CurrentAstraMilitarum,
		"rules_handler": "scripts/edition_11/astra_militarum_rules.gd",
		"rules_module": AstraMilitarumRules,
		"detachments_table": AstraMilitarumRules.DETACHMENTS,
		"equipment_adapter": AstraMilitarumEquipment,
		"saved_equipment_lock_key": "astra_militarum_saved_equipment_locked",
		"default_equipment_points": true,
		"publish_catalog_enhancements": true,
		"enhancement_records": AstraMilitarumRules.ENHANCEMENTS,
		"detachment_id": AstraMilitarumRules.DETACHMENT_ID,
		"detachment_option_key": "astra_militarum_detachment",
		"default_detachment": AstraMilitarumRules.DETACHMENT_ID,
		"enhancement_requires_character": true,
		"enhancement_excludes_epic_hero": true,
		"enhancement_eligible_slugs": AstraMilitarumRules.ENHANCEMENT_ELIGIBLE_SLUGS,
		"enhancement_ownership_error": "Enhancement %s is only available to Astra Militarum.",
		"enhancement_eligibility_error": "Enhancement %s requires an eligible non-Epic-Hero Astra Militarum Character model.",
	},
}

static func faction_names() -> Array[String]:
	var names: Array[String] = []
	for faction: String in MODULES:
		names.append(faction)
	return names

static func has_faction(faction: String) -> bool:
	return MODULES.has(faction)

static func module_for(faction: String) -> Dictionary:
	return MODULES.get(faction, {})

## Reverse lookup used by interactive-action dispatch: which registered
## faction owns this rules/unit-abilities script ("" when unregistered).
static func faction_for_module(mod: Script) -> String:
	for faction: String in MODULES:
		var entry: Dictionary = MODULES[faction]
		if entry.get("rules_module", null) == mod or entry.get("unit_abilities_module", null) == mod:
			return faction
	return ""

## Live interactive actions (detachment stratagems + interactive abilities)
## for a player, via the unified dispatcher. Loaded lazily so the registry
## stays a leaf for preload-graph purposes (the dispatcher preloads this
## registry, not the other way round).
static func interactive_actions_for_player(state: Dictionary, player: int) -> Array:
	var dispatcher: Variant = load("res://scripts/edition_11/faction_interactive_actions.gd")
	if dispatcher == null:
		return []
	return dispatcher.call("available_actions", state, player)

static func equipment_adapters() -> Array:
	var adapters: Array = []
	for faction: String in MODULES:
		var adapter: Variant = module_for(faction).get("equipment_adapter")
		if adapter != null and adapter not in adapters:
			adapters.append(adapter)
	return adapters

static func equipment_adapter_for(definition: String) -> Variant:
	for adapter: Variant in equipment_adapters():
		if adapter.supports(definition):
			return adapter
	return null

static func supported_factions_phrase() -> String:
	var names := faction_names()
	if names.is_empty():
		return ""
	if names.size() == 1:
		return names[0]
	return "%s, and %s" % [", ".join(names.slice(0, names.size() - 1)), names[names.size() - 1]]

static func default_detachment(faction: String) -> String:
	return str(module_for(faction).get("default_detachment", ""))

static func detachment_option_key(faction: String) -> String:
	return str(module_for(faction).get("detachment_option_key", ""))

static func enhancement_owner(enhancement_id: String) -> String:
	for faction: String in MODULES:
		var records: Dictionary = module_for(faction).get("enhancement_records", {})
		if records.has(enhancement_id):
			return faction
	return ""

static func enhancement_detachment(faction: String, enhancement_id: String) -> String:
	var module := module_for(faction)
	var record: Dictionary = module.get("enhancement_records", {}).get(enhancement_id, {})
	if record.has("detachment"):
		return str(record.detachment)
	return str(module.get("detachment_id", ""))

static func enhancement_eligibility_error(faction: String, enhancement_id: String) -> String:
	var module := module_for(faction)
	var template := str(module.get("enhancement_eligibility_error", ""))
	if template.is_empty():
		return ""
	return template % enhancement_id

static func enhancement_ownership_error(faction: String, enhancement_id: String) -> String:
	var template := str(module_for(faction).get("enhancement_ownership_error", ""))
	if template.is_empty():
		return ""
	return template % enhancement_id

static func folder_for(faction: String) -> String:
	return str(module_for(faction).get("folder", ""))

static func faction_for_definition(definition_id: String, fallback: String = "") -> String:
	for faction: String in MODULES:
		var prefix := str(MODULES[faction].get("prefix", ""))
		if not prefix.is_empty() and definition_id.begins_with(prefix):
			return faction
	return fallback

static func profile_loader_for(faction: String) -> Variant:
	return module_for(faction).get("profile_loader", null)

static func profile(faction: String, source: String) -> Dictionary:
	var loader: Variant = profile_loader_for(faction)
	if loader != null:
		return loader.profile(source)
	return {}

static var _digest_cache: Dictionary = {}

static func digest(faction: String) -> String:
	if _digest_cache.has(faction):
		return str(_digest_cache[faction])
	var loader: Variant = profile_loader_for(faction)
	var value := str(loader.digest()) if loader != null else ""
	_digest_cache[faction] = value
	return value

static func saved_equipment_lock_key(faction: String) -> String:
	return str(module_for(faction).get("saved_equipment_lock_key", ""))

static func uses_default_equipment_points(faction: String) -> bool:
	return bool(module_for(faction).get("default_equipment_points", false))

static func detachments_for(faction: String) -> Dictionary:
	var table: Variant = module_for(faction).get("detachments_table", {})
	return table if table is Dictionary else {}

static func enhancement_cost(enhancement_id: String) -> int:
	for faction: String in MODULES:
		var records: Dictionary = MODULES[faction].get("enhancement_records", {})
		if records.has(enhancement_id):
			return int(records[enhancement_id].get("cost", 0))
	return 0

static func enhancement_check(faction: String, enhancement_id: String, identity: String, keywords: Array) -> Dictionary:
	var module := module_for(faction)
	var records: Dictionary = module.get("enhancement_records", {})
	if not records.has(enhancement_id):
		return {"known": false, "eligible": false, "cost": 0}
	var cost := int(records[enhancement_id].get("cost", 0))
	var rules_mod: Variant = module.get("rules_module", null)
	if rules_mod != null and _has_hook(rules_mod, "enhancement_allowed_for_unit"):
		return {"known": true, "eligible": bool(rules_mod.call("enhancement_allowed_for_unit", enhancement_id, identity, keywords)), "cost": cost}
	var upper_kw := str(keywords).to_upper()
	var eligible := true
	if bool(module.get("enhancement_requires_character", false)) and "CHARACTER" not in upper_kw:
		eligible = false
	if bool(module.get("enhancement_excludes_epic_hero", false)) and "EPIC HERO" in upper_kw:
		eligible = false
	var eligible_slugs: Array = module.get("enhancement_eligible_slugs", [])
	var slug := identity.get_slice(":", 3) if identity.count(":") >= 3 else identity
	if eligible and not eligible_slugs.is_empty() and slug not in eligible_slugs:
		eligible = false
	return {"known": true, "eligible": eligible, "cost": cost}

static func extra_catalog_enhancements(units: Array[Dictionary]) -> Array[Dictionary]:
	var units_by_faction: Dictionary = {}
	for u: Dictionary in units:
		var f := str(u.get("faction", ""))
		if not units_by_faction.has(f):
			units_by_faction[f] = []
		(units_by_faction[f] as Array).append(u)
	var out: Array[Dictionary] = []
	for faction: String in MODULES:
		var module := module_for(faction)
		if not bool(module.get("publish_catalog_enhancements", false)):
			continue
		var faction_units: Array = units_by_faction.get(faction, [])
		var records: Dictionary = module.get("enhancement_records", {})
		var default_det := str(module.get("detachment_id", ""))
		var rules_mod: Variant = module.get("rules_module", null)
		var has_custom := rules_mod != null and _has_hook(rules_mod, "enhancement_allowed_for_unit")
		for enh_id: Variant in records:
			var rec: Dictionary = records[enh_id]
			var datasheets: Array[String] = []
			for u: Dictionary in faction_units:
				var slug := str(u.get("source_id", ""))
				var kws: Array = u.get("keywords", [])
				var ok := false
				if has_custom:
					ok = bool(rules_mod.call("enhancement_allowed_for_unit", str(enh_id), str(u.get("id", "")), kws))
				else:
					var upper_kws := str(kws).to_upper()
					ok = "CHARACTER" in upper_kws and "EPIC HERO" not in upper_kws
				if ok:
					datasheets.append(slug)
			if not datasheets.is_empty():
				out.append({
					"id": str(enh_id),
					"name": str(rec.get("name", str(enh_id))),
					"cost": int(rec.get("cost", 0)),
					"detachment": str(rec.get("detachment", default_det)),
					"rule": "Wahapedia 11e Enhancement (%s)" % str(rec.get("detachment", default_det)),
					"datasheets": datasheets,
				})
	return out

static func all_profile_catalog_specs() -> Array[Dictionary]:
	var specs: Array[Dictionary] = []
	for faction: String in MODULES:
		var module := module_for(faction)
		var prefix := str(module.get("prefix", ""))
		var loader: Variant = module.get("profile_loader", null)
		if prefix.is_empty() or loader == null:
			continue
		specs.append({"prefix": prefix, "catalog": loader.catalog()})
		if faction == "Imperial Knights":
			specs.append({"prefix": prefix, "catalog": {"sir-hekhtur": loader.profile("sir-hekhtur")}})
	return specs

static var _hook_cache: Dictionary = {}

static func _has_hook(mod: Script, method_name: String) -> bool:
	if not _hook_cache.has(mod):
		var names := {}
		for info: Dictionary in mod.get_script_method_list():
			names[str(info.get("name", ""))] = true
		_hook_cache[mod] = names
	return bool(_hook_cache[mod].get(method_name, false))

static func rules_modules() -> Array:
	var result: Array = []
	for faction: String in MODULES:
		var mod: Variant = MODULES[faction].get("rules_module", null)
		if mod != null and mod is Script:
			result.append(mod)
	return result

## Optional Track A datasheet-ability modules. These are separate from the
## rules_module so a faction that already uses a secondary-detachment adapter can
## still publish datasheet hooks without double-applying its direct-call rules.
static func unit_abilities_modules() -> Array:
	var result: Array = []
	for faction: String in MODULES:
		var mod: Variant = MODULES[faction].get("unit_abilities_module", null)
		if mod != null and mod is Script and mod not in result:
			result.append(mod)
	return result

static func enable_faction_rules(state: Dictionary, options: Dictionary) -> void:
	for faction: String in MODULES:
		var module := module_for(faction)
		var mod: Variant = module.get("rules_module", null)
		if mod == null or not mod is Script:
			continue
		var script_mod: Script = mod
		if not _has_hook(script_mod, "is_faction_player") or not _has_hook(script_mod, "enable"):
			continue
		var det_key := str(module.get("detachment_option_key", ""))
		var default_det := str(module.get("default_detachment", ""))
		# Multi-detachment (11e): options["detachments"] may carry the full
		# per-owner list; the legacy single detachment_option_key String (or
		# Array) remains supported and normalizes to a one-element list.
		var multi: Dictionary = options.get("detachments", {}) if options.get("detachments", {}) is Dictionary else {}
		var detachments: Dictionary = {}
		for owner: int in [1, 2]:
			if not bool(script_mod.call("is_faction_player", state, owner)):
				continue
			var ids: Array[String] = []
			var raw_multi: Variant = multi.get(owner, multi.get(str(owner), null))
			if raw_multi is Array:
				for item: Variant in raw_multi:
					if item is String and not str(item).is_empty() and str(item) not in ids:
						ids.append(str(item))
			elif raw_multi is String and not str(raw_multi).is_empty():
				ids.append(str(raw_multi))
			if ids.is_empty():
				var legacy: Variant = options.get(det_key, default_det)
				if legacy is Array:
					for item2: Variant in legacy:
						if item2 is String and not str(item2).is_empty() and str(item2) not in ids:
							ids.append(str(item2))
				elif legacy is String and not str(legacy).is_empty():
					ids.append(str(legacy))
			if ids.is_empty():
				ids.append(default_det)
			detachments[owner] = ids[0]
			if ids.size() > 1:
				DetachmentStateScript.register_owner_detachments(state, owner, ids)
		if not detachments.is_empty():
			script_mod.call("enable", state, detachments)
	for mod: Script in unit_abilities_modules():
		if _has_hook(mod, "admit_all"):
			mod.call("admit_all", state)
		elif _has_hook(mod, "ensure_state"):
			mod.call("ensure_state", state)

static func any_rules_module_enabled(state: Dictionary) -> bool:
	for mod: Script in rules_modules():
		if _has_hook(mod, "enabled") and bool(mod.call("enabled", state)):
			return true
	for mod: Script in unit_abilities_modules():
		if _has_hook(mod, "enabled") and bool(mod.call("enabled", state)):
			return true
	return false

static func _active_rules_modules(state: Dictionary) -> Array[Script]:
	var active: Array[Script] = []
	for mod: Script in rules_modules():
		if _has_hook(mod, "enabled") and bool(mod.call("enabled", state)):
			active.append(mod)
	for mod: Script in unit_abilities_modules():
		if mod in active:
			continue
		if _has_hook(mod, "enabled") and bool(mod.call("enabled", state)):
			active.append(mod)
	return active

static func _call_void_hook(state: Dictionary, method_name: String) -> void:
	for mod: Script in _active_rules_modules(state):
		if _has_hook(mod, method_name):
			mod.call(method_name, state)

static func hook_start_battle_round(state: Dictionary) -> void:
	_call_void_hook(state, "start_battle_round")
	RuleTriggerRegistry.emit_phase_event("start_battle_round", state)

static func hook_start_command(state: Dictionary) -> void:
	_call_void_hook(state, "start_command")
	RuleTriggerRegistry.emit_phase_event("start_command", state)

static func hook_end_command(state: Dictionary) -> void:
	_call_void_hook(state, "end_command")
	RuleTriggerRegistry.emit_phase_event("end_command", state)

static func hook_end_movement(state: Dictionary) -> void:
	_call_void_hook(state, "end_movement")
	RuleTriggerRegistry.emit_phase_event("end_movement", state)

static func hook_end_turn(state: Dictionary) -> void:
	_call_void_hook(state, "end_turn")
	RuleTriggerRegistry.emit_phase_event("end_turn", state)

static func hook_feels_no_pain_for_unit(state: Dictionary, unit: Dictionary) -> Array:
	var result: Array = []
	for mod: Script in _active_rules_modules(state):
		if _has_hook(mod, "feels_no_pain_for_unit"):
			var entries: Variant = mod.call("feels_no_pain_for_unit", state, unit)
			if entries is Array:
				for item: Variant in entries:
					if item not in result:
						result.append(item)
	return result

static func hook_invulnerable_save_override(state: Dictionary, unit: Dictionary, melee: bool) -> int:
	var best := 0
	for mod: Script in _active_rules_modules(state):
		if _has_hook(mod, "invulnerable_save_override"):
			var v := int(mod.call("invulnerable_save_override", state, unit, melee))
			if v > 0:
				best = v if best == 0 else mini(best, v)
	return best

static func hook_oc_bonus(state: Dictionary, model_id: int) -> int:
	var total := 0
	for mod: Script in _active_rules_modules(state):
		if _has_hook(mod, "oc_bonus"):
			total += int(mod.call("oc_bonus", state, model_id))
	return total

static func hook_toughness_bonus(state: Dictionary, squad: int) -> int:
	var total := 0
	for mod: Script in _active_rules_modules(state):
		if _has_hook(mod, "toughness_bonus"):
			total += int(mod.call("toughness_bonus", state, squad))
	return total

static func hook_ignores_leadership_modifiers(state: Dictionary, squad: int) -> bool:
	for mod: Script in _active_rules_modules(state):
		if _has_hook(mod, "ignores_leadership_modifiers") and bool(mod.call("ignores_leadership_modifiers", state, squad)):
			return true
	return false

static func hook_charge_blocked(state: Dictionary, squad: int) -> bool:
	for mod: Script in _active_rules_modules(state):
		if _has_hook(mod, "charge_blocked") and bool(mod.call("charge_blocked", state, squad)):
			return true
	return false

static func hook_charge_after_advance(state: Dictionary, squad: int) -> bool:
	for mod: Script in _active_rules_modules(state):
		if _has_hook(mod, "charge_after_advance") and bool(mod.call("charge_after_advance", state, squad)):
			return true
	return false

static func hook_charge_after_fallback(state: Dictionary, squad: int) -> bool:
	for mod: Script in _active_rules_modules(state):
		if _has_hook(mod, "charge_after_fallback") and bool(mod.call("charge_after_fallback", state, squad)):
			return true
	return false

static func hook_shoot_after_fallback(state: Dictionary, squad: int) -> bool:
	for mod: Script in _active_rules_modules(state):
		if _has_hook(mod, "shoot_after_fallback") and bool(mod.call("shoot_after_fallback", state, squad)):
			return true
	return false

static func hook_move_bonus(state: Dictionary, squad: int) -> float:
	var total := 0.0
	for mod: Script in _active_rules_modules(state):
		if _has_hook(mod, "move_bonus"):
			total += float(mod.call("move_bonus", state, squad))
	return total

static func hook_move_penalty(state: Dictionary, squad: int) -> float:
	var total := 0.0
	for mod: Script in _active_rules_modules(state):
		if _has_hook(mod, "move_penalty"):
			total += float(mod.call("move_penalty", state, squad))
	return total

static func hook_advance_bonus(state: Dictionary, squad: int) -> int:
	var total := 0
	for mod: Script in _active_rules_modules(state):
		if _has_hook(mod, "advance_bonus"):
			total += int(mod.call("advance_bonus", state, squad))
	return total

static func hook_advance_override(state: Dictionary, squad: int) -> int:
	var fixed := 0
	for mod: Script in _active_rules_modules(state):
		if _has_hook(mod, "advance_override"):
			fixed = maxi(fixed, int(mod.call("advance_override", state, squad)))
	return fixed

static func hook_charge_modifier(state: Dictionary, squad: int) -> int:
	var total := 0
	for mod: Script in _active_rules_modules(state):
		if _has_hook(mod, "charge_modifier"):
			total += int(mod.call("charge_modifier", state, squad))
	return total

static func hook_can_reroll_advance(state: Dictionary, squad: int) -> bool:
	for mod: Script in _active_rules_modules(state):
		if _has_hook(mod, "can_reroll_advance") and bool(mod.call("can_reroll_advance", state, squad)):
			return true
	return false

static func hook_can_reroll_charge(state: Dictionary, squad: int) -> bool:
	for mod: Script in _active_rules_modules(state):
		if _has_hook(mod, "can_reroll_charge") and bool(mod.call("can_reroll_charge", state, squad)):
			return true
	return false

static func hook_melee_attack_bonus(state: Dictionary, model: int, weapon: Variant) -> int:
	var total := 0
	for mod: Script in _active_rules_modules(state):
		if _has_hook(mod, "melee_attack_bonus"):
			total += int(mod.call("melee_attack_bonus", state, model, weapon))
	return total

static func hook_damage_reduction(state: Dictionary, model: int, damage_kind: String) -> int:
	var total := 0
	for mod: Script in _active_rules_modules(state):
		if _has_hook(mod, "damage_reduction"):
			total += int(mod.call("damage_reduction", state, model, damage_kind))
	return total

static func hook_hit_bonus(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool) -> int:
	var total := 0
	for mod: Script in _active_rules_modules(state):
		if _has_hook(mod, "hit_bonus"):
			total += int(mod.call("hit_bonus", state, squad, model, target_squad, melee))
	return total

static func hook_defender_hit_modifier(state: Dictionary, target_squad: int, melee: bool) -> int:
	var total := 0
	for mod: Script in _active_rules_modules(state):
		if _has_hook(mod, "defender_hit_modifier"):
			total += int(mod.call("defender_hit_modifier", state, target_squad, melee))
	return total

static func hook_unit_has_stealth(state: Dictionary, target_squad: int) -> bool:
	for mod: Script in _active_rules_modules(state):
		if _has_hook(mod, "unit_has_stealth") and bool(mod.call("unit_has_stealth", state, target_squad)):
			return true
	return false

static func hook_unit_has_cover(state: Dictionary, target_squad: int) -> bool:
	for mod: Script in _active_rules_modules(state):
		if _has_hook(mod, "unit_has_cover") and bool(mod.call("unit_has_cover", state, target_squad)):
			return true
	return false

static func hook_ignores_cover(state: Dictionary, squad: int, target_squad: int, melee: bool) -> bool:
	for mod: Script in _active_rules_modules(state):
		if _has_hook(mod, "ignores_cover") and bool(mod.call("ignores_cover", state, squad, target_squad, melee)):
			return true
	return false

static func _combine_reroll_mode(current: String, incoming: String) -> String:
	if current == "all" or incoming == "all":
		return "all"
	if current == "ones" or incoming == "ones":
		return "ones"
	return "none"

static func hook_hit_reroll(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool, weapon_keywords: Dictionary = {}) -> String:
	var mode := "none"
	for mod: Script in _active_rules_modules(state):
		if _has_hook(mod, "hit_reroll"):
			mode = _combine_reroll_mode(mode, str(mod.call("hit_reroll", state, squad, model, target_squad, melee, weapon_keywords)))
	return RuleTriggerRegistry.combine_reroll("hit_reroll", mode, [state, squad, model, target_squad, melee, weapon_keywords])

static func hook_wound_reroll(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool) -> String:
	var mode := "none"
	for mod: Script in _active_rules_modules(state):
		if _has_hook(mod, "wound_reroll"):
			mode = _combine_reroll_mode(mode, str(mod.call("wound_reroll", state, squad, model, target_squad, melee)))
	return RuleTriggerRegistry.combine_reroll("wound_reroll", mode, [state, squad, model, target_squad, melee])

static func hook_free_damage_reroll(state: Dictionary, model: int, target_squad: int, melee: bool) -> bool:
	for mod: Script in _active_rules_modules(state):
		if _has_hook(mod, "free_damage_reroll") and bool(mod.call("free_damage_reroll", state, model, target_squad, melee)):
			return true
	return false

static func hook_defender_wound_modifier(state: Dictionary, target_squad: int, strength: int, toughness: int, melee: bool) -> int:
	var total := 0
	for mod: Script in _active_rules_modules(state):
		if _has_hook(mod, "defender_wound_modifier"):
			total += int(mod.call("defender_wound_modifier", state, target_squad, strength, toughness, melee))
	return total + RuleTriggerRegistry.collect_int_modifier("defender_wound_modifier", [state, target_squad, strength, toughness, melee])

static func hook_attacker_wound_modifier(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool) -> int:
	var total := 0
	for mod: Script in _active_rules_modules(state):
		if _has_hook(mod, "attacker_wound_modifier"):
			total += int(mod.call("attacker_wound_modifier", state, squad, model, target_squad, melee))
	return total + RuleTriggerRegistry.collect_int_modifier("attacker_wound_modifier", [state, squad, model, target_squad, melee])

static func hook_ignores_hit_wound_modifiers(state: Dictionary, squad: int, melee: bool) -> bool:
	for mod: Script in _active_rules_modules(state):
		if _has_hook(mod, "ignores_hit_wound_modifiers") and bool(mod.call("ignores_hit_wound_modifiers", state, squad, melee)):
			return true
	return false

static func hook_ignores_bs_modifiers(state: Dictionary, squad: int, melee: bool) -> bool:
	for mod: Script in _active_rules_modules(state):
		if _has_hook(mod, "ignores_bs_modifiers") and bool(mod.call("ignores_bs_modifiers", state, squad, melee)):
			return true
	return false

static func hook_apply_weapon_bonuses(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool, profile_dict: Dictionary) -> void:
	for mod: Script in _active_rules_modules(state):
		if _has_hook(mod, "apply_weapon_bonuses"):
			mod.call("apply_weapon_bonuses", state, squad, model, target_squad, melee, profile_dict)
	RuleTriggerRegistry.apply_weapon_bonuses(state, squad, model, target_squad, melee, profile_dict)

static func hook_defender_ap_adjustment(state: Dictionary, target_squad: int, ap: int) -> int:
	var adjusted := ap
	for mod: Script in _active_rules_modules(state):
		if _has_hook(mod, "defender_ap_adjustment"):
			adjusted = int(mod.call("defender_ap_adjustment", state, target_squad, adjusted))
	return adjusted + RuleTriggerRegistry.collect_int_modifier("defender_ap_adjustment", [state, target_squad, adjusted])

static func hook_target_blocked(state: Dictionary, squad: int, target_squad: int, melee: bool, phase: String) -> bool:
	for mod: Script in _active_rules_modules(state):
		if _has_hook(mod, "target_blocked") and bool(mod.call("target_blocked", state, squad, target_squad, melee, phase)):
			return true
	return false

static func hook_stratagem_cp_discount(state: Dictionary, player: int, squad: int, stratagem_id: String = "") -> int:
	var best := 0
	for mod: Script in _active_rules_modules(state):
		if _has_hook(mod, "stratagem_cp_discount"):
			best = maxi(best, int(mod.call("stratagem_cp_discount", state, player, squad, stratagem_id)))
	return best

static func hook_consume_stratagem_cp_discount(state: Dictionary, player: int, squad: int, stratagem_id: String = "") -> void:
	for mod: Script in _active_rules_modules(state):
		if _has_hook(mod, "stratagem_cp_discount") and int(mod.call("stratagem_cp_discount", state, player, squad, stratagem_id)) > 0:
			if _has_hook(mod, "consume_stratagem_cp_discount"):
				mod.call("consume_stratagem_cp_discount", state, player, squad, stratagem_id)
				return

static func hook_rapid_ingress_bypasses_limit(state: Dictionary, owner: int, squad: int) -> bool:
	for mod: Script in _active_rules_modules(state):
		if _has_hook(mod, "rapid_ingress_bypasses_limit") and bool(mod.call("rapid_ingress_bypasses_limit", state, owner, squad)):
			return true
	return false

static func hook_rapid_ingress_cp_cost(state: Dictionary, owner: int, squad: int, base_cost: int = 1) -> int:
	var cost := base_cost
	for mod: Script in _active_rules_modules(state):
		if _has_hook(mod, "rapid_ingress_cp_cost"):
			cost = mini(cost, int(mod.call("rapid_ingress_cp_cost", state, owner, squad, base_cost)))
	return cost

static func hook_allows_first_turn_ingress(state: Dictionary, squad: int) -> bool:
	for mod: Script in _active_rules_modules(state):
		if _has_hook(mod, "allows_first_turn_ingress") and bool(mod.call("allows_first_turn_ingress", state, squad)):
			return true
	return false

static func hook_consume_rapid_ingress_override(state: Dictionary, owner: int, squad: int) -> bool:
	for mod: Script in _active_rules_modules(state):
		if _has_hook(mod, "consume_rapid_ingress_override") and bool(mod.call("consume_rapid_ingress_override", state, owner, squad)):
			return true
	return false

static func hook_record_ingress_setup(state: Dictionary, squad: int) -> void:
	for mod: Script in _active_rules_modules(state):
		if _has_hook(mod, "record_ingress_setup"):
			mod.call("record_ingress_setup", state, squad)

static func hook_allows_action_override(state: Dictionary, squad: int) -> bool:
	for mod: Script in _active_rules_modules(state):
		if _has_hook(mod, "allows_action_override") and bool(mod.call("allows_action_override", state, squad)):
			return true
	return false
