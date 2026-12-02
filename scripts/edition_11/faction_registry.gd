extends RefCounted
## Single registration point for standard 11e factions admitted to the runtime catalog.
## Central dispatchers query this registry by faction name instead of growing per-faction
## if/elif chains. Adding an admitted faction should require one module entry here plus its
## profile/equipment/rules slice, not edits to army legality, detachment defaults or training.
##
## Rules and datasheet facts remain owned by the faction slice files; this registry only
## carries identity, detachment defaults, enhancement ownership and equipment-adapter metadata.

const StormlanceEnhancements = preload("res://scripts/edition_11/stormlance_enhancements.gd")
const WarHorde = preload("res://scripts/edition_11/war_horde.gd")
const ChaosKnightsRules = preload("res://scripts/edition_11/chaos_knights_rules.gd")
const ImperialKnightsRules = preload("res://scripts/edition_11/imperial_knights_rules.gd")
const VotannRules = preload("res://scripts/edition_11/votann_rules.gd")
const DrukhariRules = preload("res://scripts/edition_11/drukhari_rules.gd")
const EmperorsChildrenRules = preload("res://scripts/edition_11/emperors_children_rules.gd")
const GenestealerCultsRules = preload("res://scripts/edition_11/genestealer_cults_rules.gd")
const GreyKnightsRules = preload("res://scripts/edition_11/grey_knights_rules.gd")
const AdeptusCustodesRules = preload("res://scripts/edition_11/adeptus_custodes_rules.gd")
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

static var MODULES: Dictionary = {
	"Space Marines": {
		"id": "space-marines",
		"display_name": "Space Marines",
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
		"display_name": "Necrons",
		"rules_handler": "scripts/edition_11/necron_rules.gd",
		"equipment_adapter": NecronEquipment,
		"enhancement_records": {},
		"detachment_id": "awakened-dynasty",
		"detachment_option_key": "necron_detachment",
		"default_detachment": "awakened-dynasty",
		"enhancement_requires_character": false,
		"enhancement_excludes_epic_hero": false,
		"enhancement_eligible_slugs": [],
		"enhancement_ownership_error": "Enhancement %s is only available to Necrons.",
		"enhancement_eligibility_error": "",
	},
	"Orks": {
		"id": "orks",
		"display_name": "Orks",
		"rules_handler": "scripts/edition_11/war_horde.gd",
		"equipment_adapter": OrkEquipment,
		"enhancement_records": WarHorde.ENHANCEMENTS,
		"detachment_id": WarHorde.DETACHMENT_ID,
		"detachment_option_key": "ork_detachment",
		"default_detachment": "war-horde",
		"enhancement_requires_character": true,
		"enhancement_excludes_epic_hero": false,
		"enhancement_eligible_slugs": [],
		"enhancement_ownership_error": "Enhancement %s is only available to Orks.",
		"enhancement_eligibility_error": "Enhancement %s requires an Orks Character model.",
	},
	"Chaos Knights": {
		"id": "chaos-knights",
		"display_name": "Chaos Knights",
		"rules_handler": "scripts/edition_11/chaos_knights_rules.gd",
		"equipment_adapter": ChaosKnightsEquipment,
		"enhancement_records": ChaosKnightsRules.ENHANCEMENTS,
		"detachment_id": ChaosKnightsRules.DETACHMENT_ID,
		"detachment_option_key": "chaos_knights_detachment",
		"default_detachment": "traitoris-lance",
		"enhancement_requires_character": true,
		"enhancement_excludes_epic_hero": false,
		"enhancement_eligible_slugs": [],
		"enhancement_ownership_error": "Enhancement %s is only available to Chaos Knights.",
		"enhancement_eligibility_error": "Enhancement %s requires a Chaos Knights Character model.",
	},
	"Imperial Knights": {
		"id": "imperial-knights",
		"display_name": "Imperial Knights",
		"rules_handler": "scripts/edition_11/imperial_knights_rules.gd",
		"equipment_adapter": ImperialKnightsEquipment,
		"enhancement_records": ImperialKnightsRules.ENHANCEMENTS,
		"detachment_id": ImperialKnightsRules.DETACHMENT_ID,
		"detachment_option_key": "imperial_knights_detachment",
		"default_detachment": "valourstrike-lance",
		"enhancement_requires_character": true,
		"enhancement_excludes_epic_hero": true,
		"enhancement_eligible_slugs": [],
		"enhancement_ownership_error": "Enhancement %s is only available to Imperial Knights.",
		"enhancement_eligibility_error": "Enhancement %s requires a non-Epic-Hero Imperial Knights Character model.",
	},
	"Leagues of Votann": {
		"id": "leagues-of-votann",
		"display_name": "Leagues of Votann",
		"rules_handler": "scripts/edition_11/votann_rules.gd",
		"equipment_adapter": VotannEquipment,
		"enhancement_records": VotannRules.ENHANCEMENTS,
		"detachment_id": VotannRules.DETACHMENT_ID,
		"detachment_option_key": "votann_detachment",
		"default_detachment": "needgaard-oathband",
		"enhancement_requires_character": true,
		"enhancement_excludes_epic_hero": true,
		"enhancement_eligible_slugs": [],
		"enhancement_ownership_error": "Enhancement %s is only available to Leagues of Votann.",
		"enhancement_eligibility_error": "Enhancement %s requires a non-Epic-Hero Leagues of Votann Character model.",
	},
	"Drukhari": {
		"id": "drukhari",
		"display_name": "Drukhari",
		"rules_handler": "scripts/edition_11/drukhari_rules.gd",
		"equipment_adapter": DrukhariEquipment,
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
		"display_name": "Emperor's Children",
		"rules_handler": "scripts/edition_11/emperors_children_rules.gd",
		"equipment_adapter": EmperorsChildrenEquipment,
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
		"display_name": "Genestealer Cults",
		"rules_handler": "scripts/edition_11/genestealer_cults_rules.gd",
		"equipment_adapter": GenestealerCultsEquipment,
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
		"display_name": "Grey Knights",
		"rules_handler": "scripts/edition_11/grey_knights_rules.gd",
		"equipment_adapter": GreyKnightsEquipment,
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
		"display_name": "Adeptus Custodes",
		"rules_handler": "scripts/edition_11/adeptus_custodes_rules.gd",
		"equipment_adapter": AdeptusCustodesEquipment,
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
