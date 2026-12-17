extends RefCounted
## Adeptus Custodes App (000000024) faction rules: Martial Ka'tah (000008391),
## Aegis of the Emperor (000011234), Daughters of the Abyss (000011230),
## Aquila Commander (000011233), Lions of the Emperor (000001029),
## Enhancements, Stratagems, and datasheet helpers.

const Capabilities = preload("res://scripts/edition_11/capabilities.gd")
const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const Objectives = preload("res://scripts/edition_11/objectives.gd")
const RandomStat = preload("res://scripts/edition_11/random_characteristic.gd")
const AbilityCatalog = preload("res://scripts/edition_11/unit_ability_catalog.gd")
const EffectDescriptorEngine = preload("res://scripts/edition_11/effect_descriptor_engine.gd")

const DatasheetAbilities = preload("res://scripts/edition_11/adeptus_custodes_unit_abilities.gd")
const DetachmentStateScript = preload("res://scripts/edition_11/detachment_state.gd")

const ID := "adeptus-custodes-11e-lions-of-the-emperor-v1"
const DETACHMENT_ID := "lions-of-the-emperor"
const DEFINITION_PREFIX := "40kdc:11e:adeptus-custodes:"
const FACTION_NAME := "Adeptus Custodes"

const MARTIAL_KATAH_ABILITY_ID := "000008391"
const AEGIS_OF_THE_EMPEROR_ABILITY_ID := "000011234"
const DAUGHTERS_OF_THE_ABYSS_ABILITY_ID := "000011230"
const AQUILA_COMMANDER_ABILITY_ID := "000011233"

const KATAH_STANCES := [
	"conservai",
	"calistus",
	"salvus",
	"dacatarai",
	"kaptaris",
	"rendax",
]

const DETACHMENTS := {
	"lions-of-the-emperor": {
		"id": "lions-of-the-emperor",
		"source_id": "000001029",
		"name": "Lions of the Emperor",
		"dp": 1,
		"force_dispositions": ["disruption"],
		"ability_id": "000009986",
		"ability_name": "On Gilded Wings",
		"supported": true,
	},
	"null-maiden-vigil": {
		"id": "null-maiden-vigil",
		"source_id": "000000862",
		"name": "Null Maiden Vigil",
		"dp": 1,
		"force_dispositions": ["disruption"],
		"ability_id": "000008924",
		"ability_name": "Silent Sisterhood",
		"supported": true,
	},
	"auric-champions": {
		"id": "auric-champions",
		"source_id": "000000863",
		"name": "Auric Champions",
		"dp": 1,
		"force_dispositions": ["purge-the-foe"],
		"ability_id": "000008929",
		"ability_name": "Assemblage of Might",
		"supported": true,
	},
	"might-of-the-moritoi": {
		"id": "might-of-the-moritoi",
		"source_id": "000001164",
		"name": "Might of the Moritoi",
		"dp": 1,
		"force_dispositions": ["take-and-hold"],
		"ability_id": "000010991",
		"ability_name": "Moritoi Ancients",
		"supported": true,
	},
	"shadowkeepers": {
		"id": "shadowkeepers",
		"source_id": "000001245",
		"name": "Shadowkeepers",
		"dp": 1,
		"force_dispositions": ["purge-the-foe"],
		"ability_id": "000011236",
		"ability_name": "Wardens of the Dark Cells",
		"supported": true,
	},
	"guardians-of-the-throne": {
		"id": "guardians-of-the-throne",
		"source_id": "000001246",
		"name": "Guardians of the Throne",
		"dp": 3,
		"force_dispositions": ["priority-assets", "purge-the-foe"],
		"ability_id": "000011240",
		"ability_name": "Martial Mastery",
		"supported": true,
	},
	"honoured-companions": {
		"id": "honoured-companions",
		"source_id": "000001247",
		"name": "Honoured Companions",
		"dp": 1,
		"force_dispositions": ["take-and-hold"],
		"ability_id": "000011244",
		"ability_name": "Companion’s Watch",
		"supported": true,
	},
	"solar-watch": {
		"id": "solar-watch",
		"source_id": "000001248",
		"name": "Solar Watch",
		"dp": 1,
		"force_dispositions": ["reconnaissance"],
		"ability_id": "000011248",
		"ability_name": "Talon Sortie",
		"supported": true,
	},
	"emperors-chosen": {
		"id": "emperors-chosen",
		"source_id": "000001249",
		"name": "Emperor’s Chosen",
		"dp": 1,
		"force_dispositions": ["priority-assets"],
		"ability_id": "000011252",
		"ability_name": "Magna Imperator",
		"supported": true,
	},
	"emissaries-imperatus": {
		"id": "emissaries-imperatus",
		"source_id": "000001250",
		"name": "Emissaries Imperatus",
		"dp": 1,
		"force_dispositions": ["priority-assets"],
		"ability_id": "000011256",
		"ability_name": "Heralds of the Throne",
		"supported": true,
	},
	"aquilan-shield": {
		"id": "aquilan-shield",
		"source_id": "000001251",
		"name": "Aquilan Shield",
		"dp": 1,
		"force_dispositions": ["take-and-hold"],
		"ability_id": "000011260",
		"ability_name": "Gilded Guardians",
		"supported": true,
	},
	"grav-assault-force": {
		"id": "grav-assault-force",
		"source_id": "000001252",
		"name": "Grav-Assault Force",
		"dp": 1,
		"force_dispositions": ["reconnaissance"],
		"ability_id": "000011264",
		"ability_name": "Flare Shields",
		"supported": true,
	},
	"dread-host": {
		"id": "dread-host",
		"source_id": "000001253",
		"name": "Dread Host",
		"dp": 1,
		"force_dispositions": ["purge-the-foe"],
		"ability_id": "000011268",
		"ability_name": "Instruments of the Emperor’s Wrath",
		"supported": true,
	},
}

## Exact Enhancements from Enhancements.csv for Lions of the Emperor (000001029).
## CSV defines 2 Enhancements (both restricted to Shield-Captain in Allarus Terminator Armour).
const ENHANCEMENTS := {
	"lightning-descent": {
		"id": "lightning-descent",
		"source_id": "000009987002",
		"name": "Lightning Descent",
		"detachment": "lions-of-the-emperor",
		"cost": 20,
	},
	"leonine-ferocity": {
		"id": "leonine-ferocity",
		"source_id": "000009987003",
		"name": "Leonine Ferocity",
		"detachment": "lions-of-the-emperor",
		"cost": 20,
	},
	"shroud-of-the-hidden-blade": {
		"id": "shroud-of-the-hidden-blade",
		"source_id": "000008930002",
		"name": "Shroud of the Hidden Blade",
		"detachment": "auric-champions",
		"cost": 20,
	},
	"superior-creation": {
		"id": "superior-creation",
		"source_id": "000008930003",
		"name": "Superior Creation",
		"detachment": "auric-champions",
		"cost": 30,
	},
	"inspirational-exemplar": {
		"id": "inspirational-exemplar",
		"source_id": "000008930004",
		"name": "Inspirational Exemplar",
		"detachment": "auric-champions",
		"cost": 10,
	},
	"oblivion-knight": {
		"id": "oblivion-knight",
		"source_id": "000008926002",
		"name": "Oblivion Knight",
		"detachment": "null-maiden-vigil",
		"cost": 15,
		"allowed_slugs": ["knight-centura", "prosecutor-squad", "witchseeker-squad", "vigilator-squad"],
	},
	"huntress-eye": {
		"id": "huntress-eye",
		"source_id": "000008926003",
		"name": "Huntress' Eye",
		"detachment": "null-maiden-vigil",
		"cost": 10,
		"allowed_slugs": ["knight-centura", "prosecutor-squad", "witchseeker-squad", "vigilator-squad"],
	},
	"memento-moritoi": {
		"id": "memento-moritoi",
		"source_id": "000010992002",
		"name": "Memento Moritoi (one per army)",
		"detachment": "might-of-the-moritoi",
		"cost": 30,
		"allowed_slugs": ["contemptor-achillus-dreadnought", "telemon-heavy-dreadnought", "contemptor-galatus-dreadnought"],
	},
	"augury-uplink": {
		"id": "augury-uplink",
		"source_id": "000010992003",
		"name": "Augury Uplink (one per army)",
		"detachment": "might-of-the-moritoi",
		"cost": 30,
		"allowed_slugs": ["contemptor-achillus-dreadnought", "telemon-heavy-dreadnought", "contemptor-galatus-dreadnought"],
	},
	"unstoppable-destroyer": {
		"id": "unstoppable-destroyer",
		"source_id": "000011237002",
		"name": "Unstoppable Destroyer",
		"detachment": "shadowkeepers",
		"cost": 25,
		"allowed_slugs": CUSTODES_CHARACTER_SLUGS,
	},
	"genalchemic-warding": {
		"id": "genalchemic-warding",
		"source_id": "000011237003",
		"name": "Genalchemic Warding",
		"detachment": "shadowkeepers",
		"cost": 30,
		"allowed_slugs": CUSTODES_CHARACTER_SLUGS,
	},
	"bane-of-abominations": {
		"id": "bane-of-abominations",
		"source_id": "000011241002",
		"name": "Bane of Abominations",
		"detachment": "guardians-of-the-throne",
		"cost": 20,
		"allowed_slugs": CUSTODES_CHARACTER_SLUGS,
	},
	"emperors-light": {
		"id": "emperors-light",
		"source_id": "000011241003",
		"name": "Emperor's Light",
		"detachment": "guardians-of-the-throne",
		"cost": 15,
		"allowed_slugs": CUSTODES_CHARACTER_SLUGS,
	},
	"castellans-mark": {
		"id": "castellans-mark",
		"source_id": "000011241004",
		"name": "Castellan's Mark",
		"detachment": "guardians-of-the-throne",
		"cost": 25,
		"allowed_slugs": CUSTODES_CHARACTER_SLUGS,
	},
	"eagles-eye": {
		"id": "eagles-eye",
		"source_id": "000011241005",
		"name": "Eagle's Eye",
		"detachment": "guardians-of-the-throne",
		"cost": 30,
		"allowed_slugs": CUSTODES_CHARACTER_SLUGS,
	},
	"arae-shrike": {
		"id": "arae-shrike",
		"source_id": "000011245002",
		"name": "Arae-Shrike",
		"detachment": "honoured-companions",
		"cost": 20,
		"allowed_slugs": CUSTODES_CHARACTER_SLUGS,
	},
	"celeritous-sentries": {
		"id": "celeritous-sentries",
		"source_id": "000011245003",
		"name": "Celeritous Sentries",
		"detachment": "honoured-companions",
		"cost": 15,
		"allowed_slugs": ["custodian-guard-sodality", "sentinel-guard-sodality", "custodian-wardens"],
	},
	"sally-forth": {
		"id": "sally-forth",
		"source_id": "000011249002",
		"name": "Sally Forth",
		"detachment": "solar-watch",
		"cost": 30,
		"allowed_slugs": ["shield-captain", "shield-captain-in-allarus-terminator-armour", "shield-captain-on-dawneagle-jetbike"],
	},
	"auric-eagle": {
		"id": "auric-eagle",
		"source_id": "000011249003",
		"name": "Auric Eagle",
		"detachment": "solar-watch",
		"cost": 15,
		"allowed_slugs": CUSTODES_CHARACTER_SLUGS,
	},
	"from-the-hall-of-armouries": {
		"id": "from-the-hall-of-armouries",
		"source_id": "000011253002",
		"name": "From the Hall of Armouries",
		"detachment": "emperors-chosen",
		"cost": 15,
		"allowed_slugs": CUSTODES_CHARACTER_SLUGS,
	},
	"radiant-mantle": {
		"id": "radiant-mantle",
		"source_id": "000011253003",
		"name": "Radiant Mantle",
		"detachment": "emperors-chosen",
		"cost": 40,
		"allowed_slugs": CUSTODES_CHARACTER_SLUGS,
	},
	"edge-of-the-blade": {
		"id": "edge-of-the-blade",
		"source_id": "000011257002",
		"name": "Edge of the Blade",
		"detachment": "emissaries-imperatus",
		"cost": 15,
		"allowed_slugs": CUSTODES_CHARACTER_SLUGS,
	},
	"auriferous-orb": {
		"id": "auriferous-orb",
		"source_id": "000011257003",
		"name": "Auriferous Orb",
		"detachment": "emissaries-imperatus",
		"cost": 20,
		"allowed_slugs": CUSTODES_CHARACTER_SLUGS,
	},
	"not-a-shell-wasted": {
		"id": "not-a-shell-wasted",
		"source_id": "000011261002",
		"name": "Not a Shell Wasted",
		"detachment": "aquilan-shield",
		"cost": 10,
		"allowed_slugs": CUSTODES_CHARACTER_SLUGS,
	},
	"pareldors-caducatrix": {
		"id": "pareldors-caducatrix",
		"source_id": "000011261003",
		"name": "Pareldor's Caducatrix",
		"detachment": "aquilan-shield",
		"cost": 30,
		"allowed_slugs": CUSTODES_CHARACTER_SLUGS,
	},
	"anti-gravitic-mobility": {
		"id": "anti-gravitic-mobility",
		"source_id": "000011265002",
		"name": "Anti-gravitic Mobility",
		"detachment": "grav-assault-force",
		"cost": 15,
		"allowed_slugs": ["caladius-grav-tank", "caladius-annihilator-grav-tank", "coronus-grav-carrier", "pallas-grav-attack"],
	},
	"combat-deployment": {
		"id": "combat-deployment",
		"source_id": "000011265003",
		"name": "Combat Deployment",
		"detachment": "grav-assault-force",
		"cost": 20,
		"allowed_slugs": ["coronus-grav-carrier"],
	},
	"flawless-bladework": {
		"id": "flawless-bladework",
		"source_id": "000011269002",
		"name": "Flawless Bladework",
		"detachment": "dread-host",
		"cost": 15,
		"allowed_slugs": CUSTODES_CHARACTER_SLUGS,
	},
	"auric-exemplar": {
		"id": "auric-exemplar",
		"source_id": "000011269003",
		"name": "Auric Exemplar",
		"detachment": "dread-host",
		"cost": 15,
		"allowed_slugs": CUSTODES_CHARACTER_SLUGS,
	},
}

const ENHANCEMENT_ELIGIBLE_SLUGS := [
	"shield-captain-in-allarus-terminator-armour",
]

const CUSTODES_CHARACTER_SLUGS := [
	"shield-captain",
	"shield-captain-in-allarus-terminator-armour",
	"shield-captain-on-dawneagle-jetbike",
	"blade-champion",
	"knight-centura",
]

const SUPPORTED_DETACHMENT_CAPABILITIES := [
	"lions-of-the-emperor", "auric-champions", "null-maiden-vigil", "might-of-the-moritoi",
	"shadowkeepers", "guardians-of-the-throne", "honoured-companions", "solar-watch",
	"emperors-chosen", "emissaries-imperatus", "aquilan-shield", "grav-assault-force",
	"dread-host",
]

## Exact Stratagems from Stratagems.csv for Lions of the Emperor (000001029).
## CSV defines 3 Stratagems for this 1 DP detachment.
const STRATAGEMS := {
	"fury-of-the-emperor": {
		"id": "fury-of-the-emperor",
		"source_id": "000009988004",
		"name": "FURY OF THE EMPEROR",
		"detachment": "lions-of-the-emperor",
		"cp": 1,
		"turn": "own",
		"phase": "charge",
		"type": "Lions of the Emperor Stratagem",
	},
	"unleash-the-lions": {
		"id": "unleash-the-lions",
		"source_id": "000009988003",
		"name": "UNLEASH THE LIONS",
		"detachment": "lions-of-the-emperor",
		"cp": 1,
		"turn": "own",
		"phase": "command",
		"type": "Lions of the Emperor Stratagem",
	},
	"vigil-unending": {
		"id": "vigil-unending",
		"source_id": "000009988002",
		"name": "VIGIL UNENDING",
		"detachment": "lions-of-the-emperor",
		"cp": 2,
		"turn": "either",
		"phase": "shooting_or_fight",
		"type": "Lions of the Emperor Stratagem",
	},
	"duty-unto-death": {
		"id": "duty-unto-death",
		"source_id": "000008931003",
		"name": "DUTY UNTO DEATH",
		"detachment": "auric-champions",
		"cp": 1,
		"turn": "either",
		"phase": "fight",
		"type": "Auric Champions Stratagem",
	},
	"gilded-champion": {
		"id": "gilded-champion",
		"source_id": "000008931002",
		"name": "GILDED CHAMPION",
		"detachment": "auric-champions",
		"cp": 1,
		"turn": "either",
		"phase": "any",
		"type": "Auric Champions Stratagem",
	},
	"psy-chaff-volley": {
		"id": "psy-chaff-volley",
		"source_id": "000008927003",
		"name": "PSY-CHAFF VOLLEY",
		"detachment": "null-maiden-vigil",
		"cp": 1,
		"turn": "own",
		"phase": "shooting",
	},
	"purgation-sweep": {
		"id": "purgation-sweep",
		"source_id": "000008927004",
		"name": "PURGATION SWEEP",
		"detachment": "null-maiden-vigil",
		"cp": 1,
		"turn": "own",
		"phase": "shooting",
	},
	"anathema-blademastery": {
		"id": "anathema-blademastery",
		"source_id": "000008927002",
		"name": "ANATHEMA BLADEMASTERY",
		"detachment": "null-maiden-vigil",
		"cp": 1,
		"turn": "either",
		"phase": "fight",
	},
	"unstoppable-momentum": {
		"id": "unstoppable-momentum",
		"source_id": "000010993004",
		"name": "UNSTOPPABLE MOMENTUM",
		"detachment": "might-of-the-moritoi",
		"cp": 1,
		"turn": "own",
		"phase": "movement",
	},
	"honoured-interred": {
		"id": "honoured-interred",
		"source_id": "000010993002",
		"name": "HONOURED INTERRED",
		"detachment": "might-of-the-moritoi",
		"cp": 1,
		"turn": "either",
		"phase": "shooting",
	},
	"unceasing-onslaught": {
		"id": "unceasing-onslaught",
		"source_id": "000010993003",
		"name": "UNCEASING ONSLAUGHT",
		"detachment": "might-of-the-moritoi",
		"cp": 1,
		"turn": "own",
		"phase": "movement",
	},
	"indomitable-guardians": {
		"id": "indomitable-guardians",
		"source_id": "000011238004",
		"name": "INDOMITABLE GUARDIANS",
		"detachment": "shadowkeepers",
		"cp": 1,
		"turn": "opponent",
		"phase": "fight",
	},
	"no-escape": {
		"id": "no-escape",
		"source_id": "000011238003",
		"name": "NO ESCAPE",
		"detachment": "shadowkeepers",
		"cp": 2,
		"turn": "opponent",
		"phase": "movement",
	},
	"grim-responsibility": {
		"id": "grim-responsibility",
		"source_id": "000011238002",
		"name": "GRIM RESPONSIBILITY",
		"detachment": "shadowkeepers",
		"cp": 1,
		"turn": "either",
		"phase": "fight",
	},
	"superhuman-focus": {
		"id": "superhuman-focus",
		"source_id": "000011242003",
		"name": "SUPERHUMAN FOCUS",
		"detachment": "guardians-of-the-throne",
		"cp": 1,
		"turn": "either",
		"phase": "any",
	},
	"shield-of-honour": {
		"id": "shield-of-honour",
		"source_id": "000011242002",
		"name": "SHIELD OF HONOUR",
		"detachment": "guardians-of-the-throne",
		"cp": 1,
		"turn": "either",
		"phase": "fight",
	},
	"unlimited-endurance": {
		"id": "unlimited-endurance",
		"source_id": "000011242006",
		"name": "UNLIMITED ENDURANCE",
		"detachment": "guardians-of-the-throne",
		"cp": 1,
		"turn": "own",
		"phase": "movement",
	},
	"swift-as-the-eagle": {
		"id": "swift-as-the-eagle",
		"source_id": "000011242007",
		"name": "SWIFT AS THE EAGLE",
		"detachment": "guardians-of-the-throne",
		"cp": 1,
		"turn": "opponent",
		"phase": "movement",
	},
	"in-auramite-clad": {
		"id": "in-auramite-clad",
		"source_id": "000011242004",
		"name": "IN AURAMITE CLAD",
		"detachment": "guardians-of-the-throne",
		"cp": 1,
		"turn": "either",
		"phase": "shooting",
	},
	"prime-target": {
		"id": "prime-target",
		"source_id": "000011242005",
		"name": "PRIME TARGET",
		"detachment": "guardians-of-the-throne",
		"cp": 1,
		"turn": "own",
		"phase": "shooting",
	},
	"avenge-the-fallen": {
		"id": "avenge-the-fallen",
		"source_id": "000011246003",
		"name": "AVENGE THE FALLEN",
		"detachment": "honoured-companions",
		"cp": 1,
		"turn": "either",
		"phase": "fight",
	},
	"emperors-domain": {
		"id": "emperors-domain",
		"source_id": "000011246002",
		"name": "EMPEROR'S DOMAIN",
		"detachment": "honoured-companions",
		"cp": 1,
		"turn": "either",
		"phase": "fight",
	},
	"swift-as-the-eagle-honoured-companions": {
		"id": "swift-as-the-eagle-honoured-companions",
		"source_id": "000011246004",
		"name": "SWIFT AS THE EAGLE",
		"detachment": "honoured-companions",
		"cp": 1,
		"turn": "opponent",
		"phase": "movement",
	},
	"at-spears-length": {
		"id": "at-spears-length",
		"source_id": "000011250003",
		"name": "AT SPEAR'S LENGTH",
		"detachment": "solar-watch",
		"cp": 1,
		"turn": "own",
		"phase": "movement",
	},
	"gravimetric-grenade": {
		"id": "gravimetric-grenade",
		"source_id": "000011250004",
		"name": "GRAVIMETRIC GRENADE",
		"detachment": "solar-watch",
		"cp": 1,
		"turn": "opponent",
		"phase": "charge",
	},
	"inexorable": {
		"id": "inexorable",
		"source_id": "000011250002",
		"name": "INEXORABLE",
		"detachment": "solar-watch",
		"cp": 1,
		"turn": "own",
		"phase": "movement",
	},
	"impenetrable-bastion": {
		"id": "impenetrable-bastion",
		"source_id": "000011254004",
		"name": "IMPENETRABLE BASTION",
		"detachment": "emperors-chosen",
		"cp": 1,
		"turn": "own",
		"phase": "movement",
	},
	"in-auramite-clad-emperors-chosen": {
		"id": "in-auramite-clad-emperors-chosen",
		"source_id": "000011254002",
		"name": "IN AURAMITE CLAD",
		"detachment": "emperors-chosen",
		"cp": 1,
		"turn": "either",
		"phase": "shooting",
	},
	"superhuman-focus-emperors-chosen": {
		"id": "superhuman-focus-emperors-chosen",
		"source_id": "000011254003",
		"name": "SUPERHUMAN FOCUS",
		"detachment": "emperors-chosen",
		"cp": 1,
		"turn": "either",
		"phase": "any",
	},
	"bearers-of-his-light": {
		"id": "bearers-of-his-light",
		"source_id": "000011258002",
		"name": "BEARERS OF HIS LIGHT",
		"detachment": "emissaries-imperatus",
		"cp": 1,
		"turn": "either",
		"phase": "fight",
	},
	"slayers-of-nightmares": {
		"id": "slayers-of-nightmares",
		"source_id": "000011258003",
		"name": "SLAYERS OF NIGHTMARES",
		"detachment": "emissaries-imperatus",
		"cp": 1,
		"turn": "either",
		"phase": "fight",
	},
	"selfless-service": {
		"id": "selfless-service",
		"source_id": "000011258004",
		"name": "SELFLESS SERVICE",
		"detachment": "emissaries-imperatus",
		"cp": 1,
		"turn": "opponent",
		"phase": "charge",
	},
	"rapid-reactions": {
		"id": "rapid-reactions",
		"source_id": "000011262004",
		"name": "RAPID REACTIONS",
		"detachment": "aquilan-shield",
		"cp": 1,
		"turn": "opponent",
		"phase": "movement",
	},
	"manoeuvre-and-fire": {
		"id": "manoeuvre-and-fire",
		"source_id": "000011262002",
		"name": "MANOEUVRE AND FIRE",
		"detachment": "aquilan-shield",
		"cp": 1,
		"turn": "own",
		"phase": "movement",
	},
	"tip-of-the-talon": {
		"id": "tip-of-the-talon",
		"source_id": "000011262003",
		"name": "TIP OF THE TALON",
		"detachment": "aquilan-shield",
		"cp": 1,
		"turn": "own",
		"phase": "shooting",
	},
	"advanced-stabilisers": {
		"id": "advanced-stabilisers",
		"source_id": "000011266003",
		"name": "ADVANCED STABILISERS",
		"detachment": "grav-assault-force",
		"cp": 1,
		"turn": "own",
		"phase": "shooting",
	},
	"victory-before-death": {
		"id": "victory-before-death",
		"source_id": "000011266002",
		"name": "VICTORY BEFORE DEATH",
		"detachment": "grav-assault-force",
		"cp": 1,
		"turn": "either",
		"phase": "any",
	},
	"inevitable-annihilation": {
		"id": "inevitable-annihilation",
		"source_id": "000011266004",
		"name": "INEVITABLE ANNIHILATION",
		"detachment": "grav-assault-force",
		"cp": 1,
		"turn": "own",
		"phase": "shooting",
	},
	"golden-light-of-the-moiraides": {
		"id": "golden-light-of-the-moiraides",
		"source_id": "000011270003",
		"name": "GOLDEN LIGHT OF THE MOIRAIDES",
		"detachment": "dread-host",
		"cp": 2,
		"turn": "own",
		"phase": "movement",
	},
	"preternatural-rapidity": {
		"id": "preternatural-rapidity",
		"source_id": "000011270004",
		"name": "PRETERNATURAL RAPIDITY",
		"detachment": "dread-host",
		"cp": 1,
		"turn": "own",
		"phase": "movement",
	},
	"lightning-wrath": {
		"id": "lightning-wrath",
		"source_id": "000011270002",
		"name": "LIGHTNING WRATH",
		"detachment": "dread-host",
		"cp": 1,
		"turn": "either",
		"phase": "fight",
	},
}

static func _normalized_keywords(unit: Dictionary) -> Array[String]:
	var result: Array[String] = []
	for keyword: Variant in unit.get("keywords", []):
		var norm := str(keyword).replace("’", "'").replace("_", " ").replace("-", " ").strip_edges().to_upper()
		if not norm.is_empty() and norm not in result:
			result.append(norm)
	return result

static func _unit_slug(unit: Dictionary) -> String:
	return str(unit.get("definition_id", "")).get_slice(":", 3)

static func is_adeptus_custodes_model(unit: Dictionary) -> bool:
	if str(unit.get("definition_id", "")).begins_with(DEFINITION_PREFIX):
		return true
	return "ADEPTUS CUSTODES" in _normalized_keywords(unit)

static func is_anathema_psykana_model(unit: Dictionary) -> bool:
	return "ANATHEMA PSYKANA" in _normalized_keywords(unit)

static func is_adeptus_custodes_player(state: Dictionary, owner: int) -> bool:
	for squad_key: Variant in state.get("squads", {}):
		var squad: Dictionary = state.squads[squad_key]
		if int(squad.get("owner", -1)) != owner:
			continue
		if str(squad.get("definition_id", "")).begins_with(DEFINITION_PREFIX):
			return true
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("owner", -1)) == owner and is_adeptus_custodes_model(unit):
			return true
	return false

static func enabled(state: Dictionary) -> bool:
	return str(state.get("adeptus_custodes", {}).get("implementation", "")) == ID

static func detachment_for(state: Dictionary, owner: int) -> String:
	if not enabled(state):
		return ""
	var owners: Array = state.adeptus_custodes.get("owners", [])
	var is_owner := false
	for entry_owner: Variant in owners:
		if int(entry_owner) == owner:
			is_owner = true
			break
	if not is_owner:
		return ""
	var detachments: Dictionary = state.adeptus_custodes.get("detachments", {})
	if detachments.has(owner):
		return str(detachments[owner])
	if detachments.has(str(owner)):
		return str(detachments[str(owner)])
	return str(state.adeptus_custodes.get("detachment", DETACHMENT_ID))

static func detachments_for(state: Dictionary, owner: int) -> Array[String]:
	var primary := detachment_for(state, owner)
	if primary.is_empty():
		return []
	return DetachmentStateScript.owner_detachments(state, owner, primary)

static func has_detachment(state: Dictionary, owner: int, detachment_id: String) -> bool:
	var primary := detachment_for(state, owner)
	if primary.is_empty():
		return false
	return DetachmentStateScript.has_detachment(state, owner, detachment_id, primary)

static func enhancement_allowed_for_unit(enhancement_id: String, identity: String, keywords: Array) -> bool:
	if not ENHANCEMENTS.has(enhancement_id):
		return false
	var upper_kw: Array[String] = []
	for keyword: Variant in keywords:
		upper_kw.append(str(keyword).replace("’", "'").strip_edges().to_upper())
	if "EPIC HERO" in upper_kw or "ADEPTUS CUSTODES" not in upper_kw:
		return false
	var slug := identity.get_slice(":", 3) if identity.count(":") >= 3 else identity
	var rec: Dictionary = ENHANCEMENTS[enhancement_id]
	var allowed: Variant = rec.get("allowed_slugs", [])
	if allowed is Array and not allowed.is_empty():
		return slug in allowed
	if "CHARACTER" not in upper_kw:
		return false
	var det := str(rec.get("detachment", ""))
	if det == "lions-of-the-emperor":
		return slug in ENHANCEMENT_ELIGIBLE_SLUGS
	if enhancement_id in ["superior-creation", "inspirational-exemplar"]:
		return "INFANTRY" in upper_kw
	return true

static func enable(state: Dictionary, detachment: Variant = DETACHMENT_ID) -> void:
	var requested: Dictionary = detachment.duplicate(true) if detachment is Dictionary else {}
	var legacy_detachment := str(detachment) if not detachment is Dictionary else DETACHMENT_ID
	var owners: Array[int] = []
	var detachments: Dictionary = {}
	for owner: int in [1, 2]:
		if not is_adeptus_custodes_player(state, owner):
			continue
		owners.append(owner)
		var raw_req: Variant = requested.get(owner, requested.get(str(owner), legacy_detachment))
		var req_ids: Array[String] = DetachmentStateScript.normalize_ids(raw_req)
		var selected: String = req_ids[0] if not req_ids.is_empty() else DETACHMENT_ID
		if selected.is_empty():
			selected = DETACHMENT_ID
		detachments[owner] = selected
		if req_ids.size() > 1:
			DetachmentStateScript.register_owner_detachments(state, owner, req_ids)
	var selected_values: Array[String] = []
	for owner_key: int in owners:
		for sel_id: String in DetachmentStateScript.owner_detachments(state, owner_key, detachments.get(owner_key, null)):
			if sel_id not in selected_values:
				selected_values.append(sel_id)
	for selected: Variant in detachments.values():
		if str(selected) not in selected_values:
			selected_values.append(str(selected))
	var common_detachment := str(selected_values[0]) if selected_values.size() == 1 else ""
	state.adeptus_custodes = {
		"implementation": ID,
		"owners": owners,
		"detachment": common_detachment,
		"detachments": detachments,
		"readied": {},
		"active_katah": {},
		"master_of_katahs_round": {},
		"aquila_commander_round": {},
		"ingress_setup": {},
		"active_stratagems": {},
		"moment_shackle_used": {},
		"moment_shackle_active": {},
		"blade_champion_mark": {},
		"vengeful_surge_used": {},
		"teleport_shunter_used": {},
		"sweeping_advance_used": {},
		"cascade_mine_used": {},
		"mobile_hunter_active": {},
		"detected_targets": {},
		"leonine_ferocity_used": {},
		"swift_ruin_used": {},
		"dreadful_foe": {},
	}
	Capabilities.admit(state, "martial-katah", ID)
	Capabilities.admit(state, "aegis-of-the-emperor", ID)
	Capabilities.admit(state, "daughters-of-the-abyss", ID)
	Capabilities.admit(state, "aquila-commander", ID)
	for selected: String in selected_values:
		if SUPPORTED_DETACHMENT_CAPABILITIES.has(selected):
			Capabilities.admit(state, selected, str(DETACHMENTS[selected].get("source_id", ID)))
	DatasheetAbilities.admit_all(state)

static func set_dreadful_foe(state: Dictionary, owner: int, target_squad: int) -> void:
	if not enabled(state):
		return
	var map: Dictionary = state.adeptus_custodes.get("dreadful_foe", {})
	map[owner] = target_squad
	state.adeptus_custodes["dreadful_foe"] = map

static func _squad_units(state: Dictionary, squad: int, only_living: bool = true) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for unit_id: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_id]
		if int(unit.get("squad", -1)) != squad:
			continue
		if only_living and int(unit.get("wounds", 0)) <= 0:
			continue
		result.append(unit)
	return result

static func _squad_model_ids(state: Dictionary, squad: int, only_living: bool = true) -> Array[int]:
	var result: Array[int] = []
	for unit_id: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_id]
		if int(unit.get("squad", -1)) != squad:
			continue
		if only_living and int(unit.get("wounds", 0)) <= 0:
			continue
		result.append(int(unit_id))
	result.sort()
	return result

static func _squad_owner(state: Dictionary, squad: int) -> int:
	if state.get("squads", {}).has(squad):
		return int(state.squads[squad].get("owner", -1))
	return -1

static func _squad_has_keyword(state: Dictionary, squad: int, keyword: String) -> bool:
	var target := keyword.replace("’", "'").strip_edges().to_upper()
	for unit: Dictionary in _squad_units(state, squad, true):
		if target in _normalized_keywords(unit):
			return true
	return false

static func _squad_has_slug(state: Dictionary, squad: int, slug: String) -> bool:
	for unit: Dictionary in _squad_units(state, squad, true):
		if _unit_slug(unit) == slug:
			return true
	return false

static func _squad_has_enhancement(state: Dictionary, squad: int, enhancement_id: String) -> bool:
	for unit: Dictionary in _squad_units(state, squad, true):
		if str(unit.get("enhancement_id", "")) == enhancement_id:
			return true
	return false

# ---------------------------------------------------------------------------
# Secondary detachments (Track B)
# ---------------------------------------------------------------------------

static func silent_sisterhood_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "null-maiden-vigil") \
		and _squad_has_keyword(state, squad, "ANATHEMA PSYKANA")

static func moritoi_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "might-of-the-moritoi") \
		and _squad_has_keyword(state, squad, "DREADNOUGHT")

static func wardens_of_dark_cells_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "shadowkeepers") \
		and _squad_has_keyword(state, squad, "ADEPTUS CUSTODES") \
		and not _squad_has_keyword(state, squad, "MONSTER") and not _squad_has_keyword(state, squad, "VEHICLE")

static func martial_mastery_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "guardians-of-the-throne") \
		and _squad_has_keyword(state, squad, "ADEPTUS CUSTODES")

static func companions_watch_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "honoured-companions") \
		and _squad_has_keyword(state, squad, "TRUSTED SENTINEL")

static func talon_sortie_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "solar-watch") \
		and _squad_has_keyword(state, squad, "ADEPTUS CUSTODES")

static func magna_imperator_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "emperors-chosen") \
		and _squad_has_keyword(state, squad, "ADEPTUS CUSTODES")

static func heralds_of_the_throne_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "emissaries-imperatus") \
		and _squad_has_keyword(state, squad, "ADEPTUS CUSTODES")

static func gilded_guardians_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "aquilan-shield") \
		and _squad_has_keyword(state, squad, "ADEPTUS CUSTODES") \
		and not _squad_has_keyword(state, squad, "MONSTER") and not _squad_has_keyword(state, squad, "VEHICLE")

static func flare_shields_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "grav-assault-force") \
		and _squad_has_keyword(state, squad, "GRAV ASSAULT")

static func instruments_of_wrath_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "dread-host") \
		and _squad_has_keyword(state, squad, "ADEPTUS CUSTODES")

static func _squad_has_ability(state: Dictionary, squad: int, rule_slug: String) -> bool:
	var units := _squad_units(state, squad, true)
	if units.is_empty():
		return false
	for u: Dictionary in units:
		var slug := _unit_slug(u)
		if rule_slug in AbilityCatalog.RULES.get(slug, []):
			return true
	return false

static func _all_models_have_ability(state: Dictionary, squad: int, rule_slug: String) -> bool:
	var units := _squad_units(state, squad, true)
	if units.is_empty():
		return false
	for u: Dictionary in units:
		var slug := _unit_slug(u)
		if rule_slug not in AbilityCatalog.RULES.get(slug, []):
			return false
	return true

static func has_enhancement(state: Dictionary, squad: int, enhancement_id: String) -> bool:
	if not enabled(state) or not state.get("squads", {}).has(squad):
		return false
	for unit: Dictionary in _squad_units(state, squad, true):
		if str(unit.get("enhancement_id", "")) == enhancement_id:
			return true
		if enhancement_id in unit.get("enhancements", []):
			return true
	return str(state.squads[squad].get("enhancement_id", "")) == enhancement_id

static func _phase_key(state: Dictionary) -> String:
	return "%d:%s" % [int(state.get("turn", 0)), str(state.get("phase", ""))]

static func _stratagem_entry(state: Dictionary, strat_id: String, squad: int) -> Dictionary:
	var bucket: Dictionary = state.get("adeptus_custodes", {}).get("active_stratagems", {}).get(strat_id, {})
	if bucket.has(squad):
		var v: Variant = bucket[squad]
		if v is Dictionary:
			return v
	return {}

static func _stratagem_active_on_squad(state: Dictionary, strat_id: String, squad: int, ignore_phase: bool = false) -> bool:
	var entry := _stratagem_entry(state, strat_id, squad)
	if entry.is_empty():
		return false
	if not ignore_phase and entry.has("phase") and str(entry.phase) != "" and str(entry.phase) != str(state.get("phase", "")):
		return false
	return int(entry.get("turn", -1)) == int(state.get("turn", -2))

static func _squad_in_engagement(state: Dictionary, squad: int) -> bool:
	var owner := _squad_owner(state, squad)
	var own_units := _squad_units(state, squad, true)
	for uid: Variant in state.get("units", {}):
		var enemy: Dictionary = state.units[uid]
		if int(enemy.get("owner", -1)) == owner or int(enemy.get("wounds", 0)) <= 0:
			continue
		if not bool(enemy.get("on_battlefield", true)):
			continue
		for own: Dictionary in own_units:
			if bool(own.get("on_battlefield", true)) and Geometry.within_engagement(own, enemy):
				return true
	return false

static func _squad_near_objective(state: Dictionary, squad: int) -> bool:
	for objective: Variant in state.get("mission", {}).get("objectives", []):
		if not objective is Dictionary:
			continue
		for unit: Dictionary in _squad_units(state, squad, true):
			if Objectives.in_range(unit, objective):
				return true
	return false

## Aquila Commander (000011233): at start of battle round, +1 CP if Warlord has this ability.
static func start_battle_round(state: Dictionary) -> void:
	if not enabled(state):
		return
	var round_num := int(state.get("round", 1))
	var warlords: Dictionary = state.get("unit_abilities", {}).get("warlords", {})
	for owner_var: Variant in state.adeptus_custodes.get("owners", []):
		var owner := int(owner_var)
		if int(state.adeptus_custodes.aquila_commander_round.get(owner, -1)) == round_num:
			continue
		var warlord_id := int(warlords.get(owner, -1))
		var qualifies := false
		if warlord_id >= 0 and state.get("units", {}).has(warlord_id):
			var wunit: Dictionary = state.units[warlord_id]
			if int(wunit.get("wounds", 0)) > 0 and "aquila-commander" in AbilityCatalog.RULES.get(_unit_slug(wunit), []):
				qualifies = true
		else:
			for u: Dictionary in state.get("units", {}).values():
				if int(u.get("owner", -1)) == owner and bool(u.get("warlord", false)) and int(u.get("wounds", 0)) > 0 and "aquila-commander" in AbilityCatalog.RULES.get(_unit_slug(u), []):
					qualifies = true
					break
		if qualifies:
			state.adeptus_custodes.aquila_commander_round[owner] = round_num
			if state.has("cp") and owner in [1, 2]:
				state.cp[owner] = int(state.cp.get(owner, 0)) + 1

## Martial Ka'tah (000008391)
static func start_command(state: Dictionary) -> void:
	if not enabled(state):
		return
	var active := int(state.get("active", -1))
	for sq_var: Variant in state.get("squads", {}):
		var sq := int(sq_var)
		if _squad_owner(state, sq) != active:
			continue
		if _squad_units(state, sq, true).is_empty():
			continue
		if _squad_has_ability(state, sq, "martial-katah"):
			state.adeptus_custodes.readied[sq] = true

static func is_readied(state: Dictionary, squad: int) -> bool:
	return enabled(state) and bool(state.adeptus_custodes.get("readied", {}).get(squad, false))

static func use_master_of_katahs(state: Dictionary, model_id: int) -> Dictionary:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return {"error": "Adeptus Custodes rules are not enabled."}
	var unit: Dictionary = state.units[model_id]
	if int(unit.get("wounds", 0)) <= 0 or "master-of-katahs" not in AbilityCatalog.RULES.get(_unit_slug(unit), []):
		return {"error": "Master of Ka'tahs requires a living Shield-Captain model."}
	var squad := int(unit.get("squad", -1))
	if is_readied(state, squad):
		return {"error": "This unit is already readied."}
	var round_num := int(state.get("round", 1))
	if int(state.adeptus_custodes.master_of_katahs_round.get(model_id, -1)) == round_num:
		return {"error": "Master of Ka'tahs has already been used this battle round."}
	state.adeptus_custodes.master_of_katahs_round[model_id] = round_num
	state.adeptus_custodes.readied[squad] = true
	return {"ok": true, "squad": squad}

static func select_katah(state: Dictionary, owner: int, squad: int, stance: String) -> Dictionary:
	if not enabled(state):
		return {"error": "Adeptus Custodes rules are not enabled."}
	if stance not in KATAH_STANCES:
		return {"error": "Unsupported Martial Ka'tah stance: %s" % stance}
	if _squad_owner(state, squad) != owner or _squad_units(state, squad, true).is_empty():
		return {"error": "Target unit must belong to the Adeptus Custodes player."}
	if not _squad_has_ability(state, squad, "martial-katah"):
		return {"error": "Target unit does not have Martial Ka'tah."}
	if not is_readied(state, squad):
		return {"error": "Target unit is not readied for Martial Ka'tah."}
	state.adeptus_custodes.readied[squad] = false
	state.adeptus_custodes.active_katah[squad] = {
		"stance": stance,
		"owner": owner,
		"turn": int(state.get("turn", 1)),
		"phase": str(state.get("phase", "")),
	}
	return {"ok": true, "squad": squad, "stance": stance}

static func active_katah_stance(state: Dictionary, squad: int) -> String:
	if not enabled(state):
		return ""
	var entry: Variant = state.adeptus_custodes.get("active_katah", {}).get(squad, {})
	if not entry is Dictionary or entry.is_empty():
		return ""
	if int(entry.get("turn", -1)) != int(state.get("turn", -2)):
		return ""
	var stance := str(entry.get("stance", ""))
	if stance == "conservai":
		return stance
	if stance == "calistus" and str(state.get("phase", "")) == "movement":
		return stance
	if stance == "salvus" and str(state.get("phase", "")) == "shooting":
		return stance
	if stance in ["dacatarai", "kaptaris", "rendax"] and str(state.get("phase", "")) == "fight":
		return stance
	return ""

static func conservai_active(state: Dictionary, squad: int) -> bool:
	return active_katah_stance(state, squad) == "conservai"

static func can_move_through_models(state: Dictionary, squad: int) -> bool:
	return active_katah_stance(state, squad) == "calistus"

static func ignores_bs_modifiers(state: Dictionary, squad: int, melee: bool) -> bool:
	return not melee and active_katah_stance(state, squad) == "salvus"

static func ignores_hit_wound_modifiers(state: Dictionary, squad: int, melee: bool) -> bool:
	return not melee and active_katah_stance(state, squad) == "salvus"

## Aegis of the Emperor (000011234) & Daughters of the Abyss (000011230)
static func feels_no_pain_for_unit(state: Dictionary, unit: Dictionary) -> Array:
	if not enabled(state):
		return []
	var slug := _unit_slug(unit)
	var rules: Array = AbilityCatalog.RULES.get(slug, [])
	var owner := int(unit.get("owner", -1))
	var result: Array = []
	if "aegis-of-the-emperor" in rules:
		result.append({"target": 5, "against": "mortal"})
	if "daughters-of-the-abyss" in rules and is_anathema_psykana_model(unit):
		result.append({"target": 3, "against": "psychic"})
	if is_adeptus_custodes_model(unit):
		for uid: Variant in state.get("units", {}):
			var source: Dictionary = state.units[uid]
			if int(source.get("owner", -2)) != owner or int(source.get("wounds", 0)) <= 0 or not bool(source.get("on_battlefield", true)):
				continue
			if not is_anathema_psykana_model(source):
				continue
			if "daughters-of-the-abyss" not in AbilityCatalog.RULES.get(_unit_slug(source), []):
				continue
			if Geometry.edge(unit, source) <= 6.001:
				result.append({"target": 5, "against": "psychic"})
				break
	var squad := int(unit.get("squad", -1))
	if _squad_has_enhancement(state, squad, "augury-uplink") or _squad_has_enhancement(state, squad, "genalchemic-warding"):
		result.append({"target": 5, "against": "any"})
	return result

## Lions of the Emperor (000001029): On Gilded Wings (000009986), Lightning Descent, Leonine Ferocity, Stratagems
static func _is_ac_terminator_squad(state: Dictionary, squad: int) -> bool:
	return _squad_has_keyword(state, squad, "ADEPTUS CUSTODES") and _squad_has_keyword(state, squad, "TERMINATOR")

static func _place_squad_in_strategic_reserves(state: Dictionary, squad: int, source_tag: String) -> void:
	state.squads[squad].in_reserves = true
	for uid: int in _squad_model_ids(state, squad, true):
		state.units[uid].on_battlefield = false
		state.units[uid].in_reserves = true
	if state.has("unit_abilities") and state.unit_abilities.has("reserves"):
		var cost := int(state.squads[squad].get("training_cost", 0))
		state.unit_abilities.reserves[squad] = {
			"cost": cost,
			"source": source_tag,
			"deep_strike": _all_models_have_ability(state, squad, "deep-strike"),
		}

static func eligible_on_gilded_wings_squads(state: Dictionary, owner: int) -> Array[int]:
	var result: Array[int] = []
	if not enabled(state) or not has_detachment(state, owner, DETACHMENT_ID):
		return result
	for sq_var: Variant in state.get("squads", {}):
		var sq := int(sq_var)
		if _squad_owner(state, sq) != owner or not _is_ac_terminator_squad(state, sq):
			continue
		var on_board := false
		for u: Dictionary in _squad_units(state, sq, true):
			if bool(u.get("on_battlefield", true)) and int(u.get("embarked_transport", -1)) < 0:
				on_board = true
				break
		if not on_board or _squad_in_engagement(state, sq):
			continue
		result.append(sq)
	result.sort()
	return result

static func use_on_gilded_wings(state: Dictionary, owner: int, squad_ids: Array) -> Dictionary:
	if not enabled(state):
		return {"error": "Adeptus Custodes rules are not enabled."}
	if not has_detachment(state, owner, DETACHMENT_ID):
		return {"error": "On Gilded Wings requires the Lions of the Emperor detachment."}
	var eligible := eligible_on_gilded_wings_squads(state, owner)
	var placed: Array[int] = []
	for raw_id: Variant in squad_ids:
		var sq := int(raw_id)
		if sq not in eligible:
			return {"error": "Unit %d is not eligible for On Gilded Wings." % sq}
		if sq not in placed:
			placed.append(sq)
	for sq: int in placed:
		_place_squad_in_strategic_reserves(state, sq, "on-gilded-wings")
	return {"ok": true, "selected": placed}

static func allows_first_turn_ingress(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_enhancement(state, squad, "lightning-descent")

static func rapid_ingress_bypasses_limit(state: Dictionary, owner: int, squad: int) -> bool:
	if not enabled(state) or _squad_owner(state, squad) != owner:
		return false
	var pk := _phase_key(state)
	if has_enhancement(state, squad, "leonine-ferocity") and str(state.adeptus_custodes.leonine_ferocity_used.get(owner, "")) != pk:
		return true
	if _squad_has_ability(state, squad, "swift-ruin") and str(state.adeptus_custodes.swift_ruin_used.get(owner, "")) != pk:
		return true
	return false

static func rapid_ingress_cp_cost(state: Dictionary, owner: int, squad: int, base_cost: int = 1) -> int:
	if rapid_ingress_bypasses_limit(state, owner, squad):
		return maxi(0, base_cost - 1)
	return base_cost

static func consume_rapid_ingress_override(state: Dictionary, owner: int, squad: int) -> bool:
	if not enabled(state) or _squad_owner(state, squad) != owner:
		return false
	var pk := _phase_key(state)
	if has_enhancement(state, squad, "leonine-ferocity") and str(state.adeptus_custodes.leonine_ferocity_used.get(owner, "")) != pk:
		state.adeptus_custodes.leonine_ferocity_used[owner] = pk
		return true
	if _squad_has_ability(state, squad, "swift-ruin") and str(state.adeptus_custodes.swift_ruin_used.get(owner, "")) != pk:
		state.adeptus_custodes.swift_ruin_used[owner] = pk
		return true
	return false

static func record_ingress_setup(state: Dictionary, squad: int) -> void:
	if not enabled(state) or not state.get("squads", {}).has(squad):
		return
	var owner := _squad_owner(state, squad)
	if not is_adeptus_custodes_player(state, owner):
		return
	state.adeptus_custodes.ingress_setup[squad] = {"owner": owner, "turn": int(state.get("turn", 1))}

static func ingress_setup_this_turn(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not state.get("squads", {}).has(squad):
		return false
	var rec: Variant = state.adeptus_custodes.get("ingress_setup", {}).get(squad, {})
	if rec is Dictionary and not rec.is_empty():
		return int(rec.get("turn", -1)) == int(state.get("turn", -2))
	return bool(state.squads[squad].get("set_up_this_turn", false)) and str(state.squads[squad].get("move_type", "")) == "ingress"

static func activate_stratagem(state: Dictionary, owner: int, strat_id: String, squad: int) -> Dictionary:
	if not enabled(state):
		return {"error": "Adeptus Custodes rules are not enabled."}
	if not has_detachment(state, owner, DETACHMENT_ID) or not STRATAGEMS.has(strat_id):
		return {"error": "Unsupported Lions of the Emperor stratagem."}
	if _squad_owner(state, squad) != owner or _squad_units(state, squad, true).is_empty():
		return {"error": "Target unit must belong to the Adeptus Custodes player."}
	var strat: Dictionary = STRATAGEMS[strat_id]
	if strat_id == "fury-of-the-emperor":
		if not _is_ac_terminator_squad(state, squad) or not ingress_setup_this_turn(state, squad):
			return {"error": "Fury of the Emperor targets an Adeptus Custodes Terminator unit that made an ingress move this turn."}
	elif strat_id == "unleash-the-lions":
		var living_ids := _squad_model_ids(state, squad, true)
		if not _is_ac_terminator_squad(state, squad) or living_ids.size() < 2:
			return {"error": "Unleash the Lions requires an Adeptus Custodes Terminator unit with 2+ models."}
		return _apply_unleash_the_lions(state, owner, squad, living_ids, strat)
	elif strat_id == "vigil-unending":
		if not _is_ac_terminator_squad(state, squad):
			return {"error": "Vigil Unending targets an Adeptus Custodes Terminator unit."}
	var entry := {
		"owner": owner,
		"turn": int(state.get("turn", 1)),
		"phase": str(state.get("phase", "")),
	}
	if not state.adeptus_custodes.active_stratagems.has(strat_id):
		state.adeptus_custodes.active_stratagems[strat_id] = {}
	state.adeptus_custodes.active_stratagems[strat_id][squad] = entry
	return {"ok": true, "stratagem": strat, "squad": squad}

static func _apply_unleash_the_lions(state: Dictionary, _owner: int, squad: int, living_ids: Array[int], strat: Dictionary) -> Dictionary:
	var orig_sq: Dictionary = state.squads[squad]
	var max_sq := 0
	for sq_var: Variant in state.squads:
		max_sq = maxi(max_sq, int(sq_var))
	var created_squads: Array[int] = [squad]
	orig_sq.starting_strength = 1
	orig_sq.attached = false
	for i: int in range(1, living_ids.size()):
		max_sq += 1
		var uid := living_ids[i]
		var copy_sq := orig_sq.duplicate(true)
		copy_sq.starting_strength = 1
		copy_sq.attached = false
		state.squads[max_sq] = copy_sq
		state.units[uid].squad = max_sq
		if state.adeptus_custodes.get("readied", {}).has(squad):
			state.adeptus_custodes.readied[max_sq] = bool(state.adeptus_custodes.readied[squad])
		created_squads.append(max_sq)
	return {"ok": true, "stratagem": strat, "squads": created_squads}

## Datasheet Combat Helpers
static func activate_moment_shackle(state: Dictionary, model_id: int, mode: String) -> Dictionary:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return {"error": "Adeptus Custodes rules are not enabled."}
	var unit: Dictionary = state.units[model_id]
	if _unit_slug(unit) != "trajann-valoris" or int(unit.get("wounds", 0)) <= 0:
		return {"error": "Moment Shackle requires a living Trajann Valoris model."}
	if mode not in ["attacks", "invuln"]:
		return {"error": "Moment Shackle mode must be 'attacks' or 'invuln'."}
	var owner := int(unit.get("owner", -1))
	if bool(state.adeptus_custodes.moment_shackle_used.get(owner, false)):
		return {"error": "Moment Shackle can only be used once per battle, per army."}
	state.adeptus_custodes.moment_shackle_used[owner] = true
	state.adeptus_custodes.moment_shackle_active[model_id] = {
		"mode": mode,
		"turn": int(state.get("turn", 1)),
		"phase": str(state.get("phase", "")),
	}
	return {"ok": true, "model": model_id, "mode": mode}

static func invulnerable_save_override(state: Dictionary, unit: Dictionary, _melee: bool) -> int:
	if not enabled(state):
		return 0
	var squad := int(unit.get("squad", -1))
	if not _melee and flare_shields_applies(state, squad):
		return 4
	if _unit_slug(unit) != "trajann-valoris":
		return 0
	for uid: Variant in state.adeptus_custodes.get("moment_shackle_active", {}):
		if state.get("units", {}).get(int(uid)) == unit:
			var rec: Dictionary = state.adeptus_custodes.moment_shackle_active[uid]
			if str(rec.get("mode", "")) == "invuln" and int(rec.get("turn", -1)) == int(state.get("turn", -2)) and str(rec.get("phase", "")) == str(state.get("phase", "")):
				return 3
	return 0

static func select_blade_champion_mark(state: Dictionary, model_id: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not state.get("units", {}).has(model_id) or not state.get("squads", {}).has(target_squad):
		return {"error": "Invalid Blade Champion mark target."}
	if _unit_slug(state.units[model_id]) != "blade-champion":
		return {"error": "Sword of the Throne requires a Blade Champion model."}
	if _squad_owner(state, target_squad) == int(state.units[model_id].get("owner", -1)):
		return {"error": "Sword of the Throne mark must be an enemy unit."}
	state.adeptus_custodes.blade_champion_mark[model_id] = target_squad
	return {"ok": true, "model": model_id, "target": target_squad}

static func use_archeotech_teleport_shunter(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not state.get("squads", {}).has(squad):
		return {"error": "Adeptus Custodes rules are not enabled."}
	var source_id := -1
	for uid: int in _squad_model_ids(state, squad, true):
		if _unit_slug(state.units[uid]) == "shield-captain-in-allarus-terminator-armour":
			source_id = uid
			break
	if source_id < 0 or _squad_in_engagement(state, squad):
		return {"error": "Archeotech Teleport-shunter requires an unengaged Shield-Captain in Allarus Terminator Armour."}
	if bool(state.adeptus_custodes.teleport_shunter_used.get(source_id, false)):
		return {"error": "Archeotech Teleport-shunter can only be used once per battle."}
	state.adeptus_custodes.teleport_shunter_used[source_id] = true
	_place_squad_in_strategic_reserves(state, squad, "archeotech-teleport-shunter")
	return {"ok": true, "squad": squad}

static func mark_mobile_hunter(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "pallas-grav-attack"):
		return {"error": "Mobile Hunter requires a Pallas Grav-Attack unit."}
	state.adeptus_custodes.mobile_hunter_active[squad] = int(state.get("turn", 1))
	return {"ok": true, "squad": squad}

static func mark_purity_of_execution_detected(state: Dictionary, owner: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not state.get("squads", {}).has(target_squad):
		return {"error": "Invalid Purity of Execution target."}
	state.adeptus_custodes.detected_targets[target_squad] = {
		"owner": owner,
		"turn": int(state.get("turn", 1)),
		"phase": str(state.get("phase", "")),
	}
	return {"ok": true, "target": target_squad}

static func is_detected(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	var rec: Variant = state.adeptus_custodes.get("detected_targets", {}).get(squad, {})
	if rec is Dictionary and not rec.is_empty():
		return int(rec.get("turn", -1)) == int(state.get("turn", -2)) and str(rec.get("phase", "")) == str(state.get("phase", ""))
	return false

static func eligible_take_wing_squads(state: Dictionary, owner: int) -> Array[int]:
	var result: Array[int] = []
	if not enabled(state):
		return result
	for sq_var: Variant in state.get("squads", {}):
		var sq := int(sq_var)
		if _squad_owner(state, sq) != owner or not _squad_has_ability(state, sq, "take-wing"):
			continue
		var on_board := false
		for u: Dictionary in _squad_units(state, sq, true):
			if bool(u.get("on_battlefield", true)) and int(u.get("embarked_transport", -1)) < 0:
				on_board = true
				break
		if not on_board or _squad_in_engagement(state, sq):
			continue
		result.append(sq)
	result.sort()
	return result

static func use_take_wing(state: Dictionary, owner: int, squad_ids: Array) -> Dictionary:
	if not enabled(state):
		return {"error": "Adeptus Custodes rules are not enabled."}
	var eligible := eligible_take_wing_squads(state, owner)
	var placed: Array[int] = []
	for raw_id: Variant in squad_ids:
		var sq := int(raw_id)
		if sq not in eligible:
			return {"error": "Unit %d is not eligible for Take Wing." % sq}
		if sq not in placed:
			placed.append(sq)
	for sq: int in placed:
		_place_squad_in_strategic_reserves(state, sq, "take-wing")
	return {"ok": true, "selected": placed}

static func resolve_neutronium_cascade_mine(state: Dictionary, squad: int, target_squad: int, roller: Callable) -> Dictionary:
	if not enabled(state) or not _squad_has_ability(state, squad, "neutronium-cascade-mine"):
		return {"error": "Neutronium Cascade Mine requires a Venatari unit."}
	if bool(state.adeptus_custodes.cascade_mine_used.get(squad, false)):
		return {"error": "Neutronium Cascade Mine can only be used once per battle."}
	if not roller.is_valid():
		return {"error": "Neutronium Cascade Mine requires host dice."}
	var within_range := false
	for u: Dictionary in _squad_units(state, squad, true):
		if Geometry.distance_to_target(state, u, target_squad) <= 3.001:
			within_range = true
			break
	if not within_range:
		return {"error": "Target must be within 3\" of the Venatari unit."}
	var die_res := RandomStat.roll("D6", roller)
	if not str(die_res.get("error", "")).is_empty():
		return die_res
	state.adeptus_custodes.cascade_mine_used[squad] = true
	var r := int(die_res.value)
	var mw := 0
	if r >= 2:
		var is_mv := _squad_has_keyword(state, target_squad, "MONSTER") or _squad_has_keyword(state, target_squad, "VEHICLE")
		var mw_res := RandomStat.roll("2D3" if is_mv else "D3", roller)
		if not str(mw_res.get("error", "")).is_empty():
			return mw_res
		mw = int(mw_res.value)
	return {"ok": true, "target": target_squad, "roll": r, "mortal_wounds": mw}

static func sanctified_flames_battleshock_modifier(state: Dictionary, target_squad: int) -> int:
	if not enabled(state):
		return 0
	return -1 if _squad_has_keyword(state, target_squad, "PSYKER") else 0

static func forces_desperate_escape(state: Dictionary, falling_back_squad: int) -> bool:
	if not enabled(state) or not state.get("squads", {}).has(falling_back_squad):
		return false
	if _squad_has_keyword(state, falling_back_squad, "MONSTER") or _squad_has_keyword(state, falling_back_squad, "VEHICLE"):
		return false
	var owner := _squad_owner(state, falling_back_squad)
	var fb_units := _squad_units(state, falling_back_squad, true)
	for uid: Variant in state.get("units", {}):
		var u: Dictionary = state.units[uid]
		if int(u.get("owner", -1)) == owner or int(u.get("wounds", 0)) <= 0 or not bool(u.get("on_battlefield", true)):
			continue
		var usq := int(u.get("squad", -1))
		if not _squad_has_ability(state, usq, "corner-the-quarry"):
			continue
		for fb: Dictionary in fb_units:
			if bool(fb.get("on_battlefield", true)) and Geometry.within_engagement(u, fb):
				return true
	return false

static func charge_blocked(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	return int(state.adeptus_custodes.get("mobile_hunter_active", {}).get(squad, -1)) == int(state.get("turn", -2))

static func charge_modifier(state: Dictionary, squad: int) -> int:
	if not enabled(state):
		return 0
	var modifier := 0
	if _stratagem_active_on_squad(state, "fury-of-the-emperor", squad):
		modifier = 2
	if _squad_has_enhancement(state, squad, "auric-eagle"):
		modifier += 1
	return modifier

static func fights_first(state: Dictionary, squad: int) -> bool:
	return heralds_of_the_throne_applies(state, squad)

static func charge_after_fallback(state: Dictionary, squad: int) -> bool:
	return talon_sortie_applies(state, squad)

static func can_reroll_advance(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	return _squad_has_ability(state, squad, "swift-onslaught") or _squad_has_ability(state, squad, "seekers-instincts")

static func can_reroll_charge(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	return _squad_has_ability(state, squad, "swift-onslaught") or _squad_has_ability(state, squad, "seekers-instincts")

static func move_bonus(state: Dictionary, squad: int) -> float:
	if not enabled(state):
		return 0.0
	if _squad_has_ability(state, squad, "seekers-instincts"):
		return 2.0
	return 0.0

static func oc_bonus(state: Dictionary, model_id: int) -> int:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return 0
	var squad := int(state.units[model_id].get("squad", -1))
	if squad < 0:
		return 0
	var bonus := 0
	for u: Dictionary in _squad_units(state, squad, true):
		if bool(u.get("ac_vexilla", false)):
			bonus += 1
			break
	if moritoi_applies(state, squad):
		if EffectDescriptorEngine.is_authoritative("moritoi-oc"):
			bonus += EffectDescriptorEngine.passive_total_for_state("oc_bonus", state, squad, model_id)
		else:
			var alive := _squad_units(state, squad, true).size()
			var start := int(state.get("squads", {}).get(squad, {}).get("starting_strength", alive))
			if alive >= start:
				bonus += 2
	return bonus

static func ignores_leadership_modifiers(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	for u: Dictionary in _squad_units(state, squad, true):
		if bool(u.get("ac_vexilla", false)):
			return true
	return false

static func damage_reduction(state: Dictionary, model: int, damage_kind: String) -> int:
	if not enabled(state) or damage_kind != "normal" or not state.get("units", {}).has(model):
		return 0
	var unit: Dictionary = state.units[model]
	var squad := int(unit.get("squad", -1))
	var reduction := 0
	if bool(unit.get("ac_praesidium_shield", false)):
		reduction += 1
	if squad >= 0 and _stratagem_active_on_squad(state, "vigil-unending", squad, true):
		reduction += 1
	var is_melee := bool(state.get("pending_attack", {}).get("melee", str(state.get("phase", "")) == "fight"))
	if not is_melee and _unit_slug(unit) == "telemon-heavy-dreadnought":
		reduction += 1
	return reduction

static func defender_ap_adjustment(state: Dictionary, target_squad: int, ap: int) -> int:
	if not enabled(state) or ap >= 0:
		return ap
	if _squad_has_ability(state, target_squad, "living-fortress"):
		return mini(0, ap + 1)
	return ap

static func defender_hit_modifier(state: Dictionary, target_squad: int, melee: bool) -> int:
	if not enabled(state) or not melee:
		return 0
	if active_katah_stance(state, target_squad) == "kaptaris" or _squad_has_ability(state, target_squad, "deft-parry"):
		return -1
	return 0

static func defender_wound_modifier(state: Dictionary, target_squad: int, attack_strength: int, target_toughness: int, melee: bool) -> int:
	if not enabled(state) or attack_strength <= target_toughness:
		return 0
	if _squad_has_ability(state, target_squad, "unyielding-ancient") or _squad_has_slug(state, target_squad, "sentinel-guard-sodality"):
		return -1
	if melee and wardens_of_dark_cells_applies(state, target_squad):
		return -1
	if not melee and gilded_guardians_applies(state, target_squad):
		return -1
	return 0

static func attacker_wound_modifier(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool) -> int:
	if not enabled(state):
		return 0
	var bonus := 0
	if melee and _squad_has_ability(state, squad, "slayer-of-tyrants"):
		var own_t := int(state.get("squads", {}).get(squad, {}).get("stats", {}).get("toughness", 0))
		var target_t := int(state.get("squads", {}).get(target_squad, {}).get("stats", {}).get("toughness", 0))
		if target_t > own_t:
			bonus += 1
	if state.get("units", {}).has(model) and _unit_slug(state.units[model]) == "blade-champion":
		if int(state.adeptus_custodes.get("blade_champion_mark", {}).get(model, -1)) == target_squad:
			bonus += 1
	var owner := _squad_owner(state, squad)
	if has_detachment(state, owner, "auric-champions") and int(state.adeptus_custodes.get("dreadful_foe", {}).get(owner, -1)) == target_squad and state.get("units", {}).has(model):
		var atk_kws := _normalized_keywords(state.units[model])
		if "ADEPTUS CUSTODES" in atk_kws and "CHARACTER" in atk_kws:
			bonus += 1
	return bonus

static func _near_trajann_captain_general(state: Dictionary, squad: int) -> bool:
	if _squad_has_keyword(state, squad, "MONSTER") or _squad_has_keyword(state, squad, "VEHICLE"):
		return false
	if not _squad_has_keyword(state, squad, "ADEPTUS CUSTODES"):
		return false
	var owner := _squad_owner(state, squad)
	var units := _squad_units(state, squad, true)
	for uid: Variant in state.get("units", {}):
		var source: Dictionary = state.units[uid]
		if int(source.get("owner", -2)) != owner or int(source.get("wounds", 0)) <= 0 or not bool(source.get("on_battlefield", true)):
			continue
		if _unit_slug(source) != "trajann-valoris":
			continue
		for u: Dictionary in units:
			if bool(u.get("on_battlefield", true)) and Geometry.edge(u, source) <= 6.001:
				return true
	return false

static func hit_reroll(state: Dictionary, squad: int, _model: int, target_squad: int, melee: bool, _weapon_keywords: Dictionary = {}) -> String:
	if not enabled(state):
		return "none"
	if not melee and str(state.get("phase", "")) == "shooting" and _squad_has_ability(state, squad, "strike-from-the-skies") and ingress_setup_this_turn(state, squad):
		return "all"
	var ones := false
	if melee and active_katah_stance(state, squad) == "dacatarai":
		if not _squad_has_keyword(state, target_squad, "MONSTER") and not _squad_has_keyword(state, target_squad, "VEHICLE"):
			ones = true
	if _near_trajann_captain_general(state, squad):
		ones = true
	if _squad_has_ability(state, squad, "reap-a-terrible-tally") and _squad_has_keyword(state, target_squad, "INFANTRY"):
		ones = true
	if moritoi_applies(state, squad) and not EffectDescriptorEngine.is_authoritative("moritoi-hit-reroll"):
		var alive := _squad_units(state, squad, true).size()
		var start := int(state.get("squads", {}).get(squad, {}).get("starting_strength", alive))
		if alive < start:
			ones = true
	if magna_imperator_applies(state, squad):
		ones = true
	return "ones" if ones else "none"

static func wound_reroll(state: Dictionary, squad: int, _model: int, target_squad: int, _melee: bool) -> String:
	if not enabled(state):
		return "none"
	if _near_trajann_captain_general(state, squad):
		return "ones"
	if _squad_has_ability(state, squad, "reap-a-terrible-tally") and _squad_has_keyword(state, target_squad, "INFANTRY"):
		return "ones"
	if companions_watch_applies(state, squad) and _squad_near_objective(state, squad) \
			and not EffectDescriptorEngine.is_authoritative("honoured-wound-reroll"):
		return "ones"
	if moritoi_applies(state, squad) and not EffectDescriptorEngine.is_authoritative("moritoi-wound-reroll"):
		var living := _squad_units(state, squad, true)
		var squads: Dictionary = state.get("squads", {})
		var squad_info: Dictionary = squads.get(squad, {})
		var start := int(squad_info.get("starting_strength", living.size()))
		if start == 1 and living.size() == 1:
			if int(living[0].get("wounds", 1)) * 2 < int(living[0].get("max_wounds", 1)):
				return "ones"
		elif living.size() * 2 < start:
			return "ones"
	return "none"

static func free_damage_reroll(state: Dictionary, model: int, target_squad: int, melee: bool) -> bool:
	if not enabled(state) or melee or not state.get("units", {}).has(model):
		return false
	if _unit_slug(state.units[model]) == "caladius-annihilator-grav-tank":
		return _squad_has_keyword(state, target_squad, "MONSTER") or _squad_has_keyword(state, target_squad, "VEHICLE")
	return false

static func melee_attack_bonus(state: Dictionary, model: int, weapon: Variant) -> int:
	if not enabled(state) or not state.get("units", {}).has(model):
		return 0
	if _unit_slug(state.units[model]) == "trajann-valoris":
		var rec: Variant = state.adeptus_custodes.get("moment_shackle_active", {}).get(model, {})
		if rec is Dictionary and str(rec.get("mode", "")) == "attacks" and int(rec.get("turn", -1)) == int(state.get("turn", -2)) and str(rec.get("phase", "")) == str(state.get("phase", "")):
			var wname := str(weapon.get("name", "")) if weapon is Dictionary else str(weapon)
			if "watcher" in wname.to_lower():
				return 3
	return 0

static func apply_weapon_bonuses(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool, profile: Dictionary) -> void:
	if not enabled(state):
		return
	var kw: Dictionary = profile.get("keywords", {})
	if not profile.has("keywords"):
		profile.keywords = kw
	if melee and active_katah_stance(state, squad) == "rendax":
		kw["lethal-hits-monster-vehicle"] = true
	if _squad_has_ability(state, squad, "impenetrable-defence") and (_squad_near_objective(state, squad) or _squad_near_objective(state, target_squad)):
		kw["sustained-hits-non-monster-vehicle"] = maxi(1, int(kw.get("sustained-hits-non-monster-vehicle", 0)))
	if _squad_has_ability(state, squad, "stand-vigil") and (_squad_near_objective(state, squad) or _squad_near_objective(state, target_squad)):
		kw["lethal-hits-non-monster-vehicle"] = true
	if melee and _squad_has_ability(state, squad, "quicksilver-execution") and bool(state.get("squads", {}).get(squad, {}).get("charged", false)):
		kw["sustained-hits"] = maxi(1, int(kw.get("sustained-hits", 0)))
	var target_is_mv := _squad_has_keyword(state, target_squad, "MONSTER") or _squad_has_keyword(state, target_squad, "VEHICLE")
	if not melee and not target_is_mv and state.get("units", {}).has(model) and _unit_slug(state.units[model]) == "caladius-grav-tank":
		profile.ap = int(profile.get("ap", 0)) - 1
	if melee and not target_is_mv and _squad_has_ability(state, squad, "dread-foe"):
		profile.ap = int(profile.get("ap", 0)) - 1
	if melee and _squad_has_ability(state, squad, "death-blow") and bool(state.get("squads", {}).get(squad, {}).get("charged", false)):
		profile.ap = int(profile.get("ap", 0)) - 1
	if melee and martial_mastery_applies(state, squad):
		kw["sustained-hits"] = maxi(1, int(kw.get("sustained-hits", 0)))
	if melee and _squad_has_enhancement(state, squad, "from-the-hall-of-armouries"):
		kw["devastating-wounds"] = true
	if melee and _squad_has_enhancement(state, squad, "flawless-bladework"):
		kw["sustained-hits"] = maxi(1, int(kw.get("sustained-hits", 0)))
	if not melee and _squad_has_enhancement(state, squad, "not-a-shell-wasted"):
		profile["attacks"] = int(profile.get("attacks", 1)) + 1

static func end_command(state: Dictionary) -> void:
	if not enabled(state):
		return
	var current_turn := int(state.get("turn", 0))
	var shackle: Dictionary = state.adeptus_custodes.get("moment_shackle_active", {})
	for k: Variant in shackle.keys():
		if int(shackle[k].get("turn", -1)) <= current_turn and str(shackle[k].get("phase", "")) == "command":
			shackle.erase(k)

static func end_turn(state: Dictionary) -> void:
	if not enabled(state):
		return
	var current_turn := int(state.get("turn", 0))
	for strat_id: Variant in state.adeptus_custodes.get("active_stratagems", {}):
		var sb: Dictionary = state.adeptus_custodes.active_stratagems[strat_id]
		for sq: Variant in sb.keys():
			if int(sb[sq].get("turn", -1)) <= current_turn:
				sb.erase(sq)
	for key: String in ["active_katah", "ingress_setup", "moment_shackle_active", "mobile_hunter_active", "detected_targets"]:
		var bucket: Dictionary = state.adeptus_custodes.get(key, {})
		for k: Variant in bucket.keys():
			var val: Variant = bucket[k]
			var t := int(val.get("turn", -1)) if val is Dictionary else int(val)
			if t <= current_turn:
				bucket.erase(k)
