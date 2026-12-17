extends RefCounted
## Grey Knights App v1.1 (000000013) faction rules, Gate of Infinity (000010345),
## Brotherhood Strike detachment (000001081), Enhancements, Stratagems, and datasheet helpers.

const Capabilities = preload("res://scripts/edition_11/capabilities.gd")
const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const Objectives = preload("res://scripts/edition_11/objectives.gd")
const RandomStat = preload("res://scripts/edition_11/random_characteristic.gd")
const AbilityCatalog = preload("res://scripts/edition_11/unit_ability_catalog.gd")
const EffectDescriptorEngine = preload("res://scripts/edition_11/effect_descriptor_engine.gd")

const DatasheetAbilities = preload("res://scripts/edition_11/grey_knights_unit_abilities.gd")
const DetachmentStateScript = preload("res://scripts/edition_11/detachment_state.gd")

const ID := "grey-knights-11e-brotherhood-strike-v1"
const DETACHMENT_ID := "brotherhood-strike"
const DEFINITION_PREFIX := "40kdc:11e:grey-knights:"
const FACTION_NAME := "Grey Knights"
const GATE_OF_INFINITY_ABILITY_ID := "000010345"
const GATE_OF_INFINITY_LIMIT_BY_SIZE := {
	"incursion": 2,
	"strike_force": 3,
	"onslaught": 4,
	"training": 2,
}

const DETACHMENTS := {
	"brotherhood-strike": {
		"id": "brotherhood-strike",
		"source_id": "000001081",
		"name": "Brotherhood Strike",
		"dp": 2,
		"force_dispositions": ["purge-the-foe"],
		"ability_id": "000010347",
		"ability_name": "Fury of Titan",
		"supported": true,
	},
	"warpbane-task-force": {
		"id": "warpbane-task-force",
		"source_id": "000000992",
		"name": "Warpbane Task Force",
		"dp": 3,
		"force_dispositions": ["take-and-hold", "purge-the-foe"],
		"ability_id": "000009776",
		"ability_name": "Hallowed Ground",
		"supported": true,
	},
	"hallowed-conclave": {
		"id": "hallowed-conclave",
		"source_id": "000001082",
		"name": "Hallowed Conclave",
		"dp": 2,
		"force_dispositions": ["take-and-hold"],
		"ability_id": "000010351",
		"ability_name": "Duty Before All",
		"supported": true,
	},
	"banishers": {
		"id": "banishers",
		"source_id": "000001083",
		"name": "Banishers",
		"dp": 2,
		"force_dispositions": ["disruption"],
		"ability_id": "000010355",
		"ability_name": "Channelled Force",
		"supported": true,
	},
	"sanctic-spearhead": {
		"id": "sanctic-spearhead",
		"source_id": "000001084",
		"name": "Sanctic Spearhead",
		"dp": 2,
		"force_dispositions": ["priority-assets"],
		"ability_id": "000010359",
		"ability_name": "Mailed Fist",
		"supported": true,
	},
	"augurium-task-force": {
		"id": "augurium-task-force",
		"source_id": "000001085",
		"name": "Augurium Task Force",
		"dp": 2,
		"force_dispositions": ["reconnaissance"],
		"ability_id": "000010363",
		"ability_name": "Prescient Redeployment",
		"supported": true,
	},
	"argent-assault": {
		"id": "argent-assault",
		"source_id": "000001216",
		"name": "Argent Assault",
		"dp": 1,
		"force_dispositions": ["priority-assets"],
		"ability_id": "000010919",
		"ability_name": "Dauntless Champions",
		"supported": true,
	},
	"fires-of-purgation": {
		"id": "fires-of-purgation",
		"source_id": "000001217",
		"name": "Fires of Purgation",
		"dp": 1,
		"force_dispositions": ["disruption"],
		"ability_id": "000010923",
		"ability_name": "Searing Soulflame",
		"supported": true,
	},
	"immaterial-interdiction": {
		"id": "immaterial-interdiction",
		"source_id": "000001218",
		"name": "Immaterial Interdiction",
		"dp": 1,
		"force_dispositions": ["reconnaissance"],
		"ability_id": "000010927",
		"ability_name": "Echojump",
		"supported": true,
	},
}

const ENHANCEMENTS := {
	"banishing-wave": {
		"id": "banishing-wave",
		"source_id": "000010348002",
		"name": "Banishing Wave (Psychic)",
		"detachment": "brotherhood-strike",
		"cost": 20,
	},
	"blinding-aura": {
		"id": "blinding-aura",
		"source_id": "000010348003",
		"name": "Blinding Aura",
		"detachment": "brotherhood-strike",
		"cost": 10,
	},
	"purity-of-purpose": {
		"id": "purity-of-purpose",
		"source_id": "000010348004",
		"name": "Purity of Purpose",
		"detachment": "brotherhood-strike",
		"cost": 15,
	},
	"tome-of-forbidden-ways": {
		"id": "tome-of-forbidden-ways",
		"source_id": "000010348005",
		"name": "Tome of Forbidden Ways",
		"detachment": "brotherhood-strike",
		"cost": 25,
	},
	"mandulian-reliquary": {
		"id": "mandulian-reliquary",
		"source_id": "000009777002",
		"name": "Mandulian Reliquary",
		"detachment": "warpbane-task-force",
		"cost": 20,
	},
	"radiant-champion": {
		"id": "radiant-champion",
		"source_id": "000009777003",
		"name": "Radiant Champion",
		"detachment": "warpbane-task-force",
		"cost": 15,
	},
	"phial-of-the-abyss": {
		"id": "phial-of-the-abyss",
		"source_id": "000009777004",
		"name": "Phial of the Abyss",
		"detachment": "warpbane-task-force",
		"cost": 15,
	},
	"paragon-of-sanctity": {
		"id": "paragon-of-sanctity",
		"source_id": "000009777005",
		"name": "Paragon of Sanctity",
		"detachment": "warpbane-task-force",
		"cost": 10,
	},
	"eye-of-the-augurium": {
		"id": "eye-of-the-augurium",
		"source_id": "000010352002",
		"name": "Eye of the Augurium",
		"detachment": "hallowed-conclave",
		"cost": 25,
	},
	"inescapable-judgement-psychic": {
		"id": "inescapable-judgement-psychic",
		"source_id": "000010352003",
		"name": "Inescapable Judgement (Psychic)",
		"detachment": "hallowed-conclave",
		"cost": 20,
	},
	"sanctic-reaper": {
		"id": "sanctic-reaper",
		"source_id": "000010352004",
		"name": "Sanctic Reaper",
		"detachment": "hallowed-conclave",
		"cost": 15,
		"target": "terminator",
	},
	"nemesis-rounds": {
		"id": "nemesis-rounds",
		"source_id": "000010352005",
		"name": "Nemesis Rounds",
		"detachment": "hallowed-conclave",
		"cost": 10,
		"target": "terminator",
	},
	"sigil-of-the-hunt": {
		"id": "sigil-of-the-hunt",
		"source_id": "000010356002",
		"name": "Sigil of the Hunt",
		"detachment": "banishers",
		"cost": 10,
	},
	"the-ephemeral-tome": {
		"id": "the-ephemeral-tome",
		"source_id": "000010356003",
		"name": "The Ephemeral Tome",
		"detachment": "banishers",
		"cost": 15,
	},
	"the-sixty-sixth-seal": {
		"id": "the-sixty-sixth-seal",
		"source_id": "000010356004",
		"name": "The Sixty-sixth Seal",
		"detachment": "banishers",
		"cost": 25,
	},
	"pyresoul-psychic": {
		"id": "pyresoul-psychic",
		"source_id": "000010356005",
		"name": "Pyresoul (Psychic)",
		"detachment": "banishers",
		"cost": 20,
	},
	"driven-by-duty": {
		"id": "driven-by-duty",
		"source_id": "000010360002",
		"name": "Driven by Duty",
		"detachment": "sanctic-spearhead",
		"cost": 10,
		"target": "walker",
	},
	"quickening-foci": {
		"id": "quickening-foci",
		"source_id": "000010360003",
		"name": "Quickening Foci",
		"detachment": "sanctic-spearhead",
		"cost": 15,
	},
	"sigil-of-exigence": {
		"id": "sigil-of-exigence",
		"source_id": "000010360004",
		"name": "Sigil of Exigence",
		"detachment": "sanctic-spearhead",
		"cost": 30,
	},
	"spiritus-machina": {
		"id": "spiritus-machina",
		"source_id": "000010360005",
		"name": "Spiritus Machina",
		"detachment": "sanctic-spearhead",
		"cost": 25,
	},
	"grimoire-of-conjunctions": {
		"id": "grimoire-of-conjunctions",
		"source_id": "000010364002",
		"name": "Grimoire of Conjunctions",
		"detachment": "augurium-task-force",
		"cost": 10,
	},
	"shield-of-prophecy": {
		"id": "shield-of-prophecy",
		"source_id": "000010364003",
		"name": "Shield of Prophecy",
		"detachment": "augurium-task-force",
		"cost": 20,
	},
	"one-foot-in-the-future": {
		"id": "one-foot-in-the-future",
		"source_id": "000010364004",
		"name": "One Foot in the Future",
		"detachment": "augurium-task-force",
		"cost": 15,
	},
	"doomseers-amulet": {
		"id": "doomseers-amulet",
		"source_id": "000010364005",
		"name": "Doomseer’s Amulet",
		"detachment": "augurium-task-force",
		"cost": 25,
	},
	"psychic-celerity": {
		"id": "psychic-celerity",
		"source_id": "000010920002",
		"name": "Psychic Celerity",
		"detachment": "argent-assault",
		"cost": 15,
		"target": "terminator",
	},
	"vigilance-of-titan": {
		"id": "vigilance-of-titan",
		"source_id": "000010920003",
		"name": "Vigilance of Titan",
		"detachment": "argent-assault",
		"cost": 20,
		"target": "terminator",
	},
	"precognicient-volleys": {
		"id": "precognicient-volleys",
		"source_id": "000010924002",
		"name": "Precognicient Volleys",
		"detachment": "fires-of-purgation",
		"cost": 10,
		"target": "purgation-squad",
	},
	"boons-of-deimos": {
		"id": "boons-of-deimos",
		"source_id": "000010924003",
		"name": "Boons of Deimos",
		"detachment": "fires-of-purgation",
		"cost": 20,
		"target": "purgation-squad",
	},
	"predestined-coordinates": {
		"id": "predestined-coordinates",
		"source_id": "000010928002",
		"name": "Predestined Coordinates",
		"detachment": "immaterial-interdiction",
		"cost": 10,
		"target": "interceptor-squad",
	},
	"astral-overlap": {
		"id": "astral-overlap",
		"source_id": "000010928003",
		"name": "Astral Overlap",
		"detachment": "immaterial-interdiction",
		"cost": 10,
		"target": "interceptor-squad",
	},
}

const ENHANCEMENT_ELIGIBLE_SLUGS := [
	"grand-master",
	"brother-captain",
	"brotherhood-champion",
	"brotherhood-techmarine",
	"grey-knights-venerable-dreadnought",
	"grand-master-in-nemesis-dreadknight",
	"brotherhood-librarian",
	"brotherhood-chaplain",
]

const SUPPORTED_DETACHMENT_CAPABILITIES := [
	"brotherhood-strike", "warpbane-task-force", "hallowed-conclave", "banishers",
	"sanctic-spearhead", "augurium-task-force", "argent-assault", "fires-of-purgation",
	"immaterial-interdiction",
]

const STRATAGEMS := {
	"purgation-pattern": {
		"id": "purgation-pattern",
		"source_id": "000010349004",
		"name": "PURGATION PATTERN",
		"detachment": "brotherhood-strike",
		"cp": 1,
		"turn": "own",
		"phase": "shooting",
		"type": "Battle Tactic",
	},
	"shining-veil": {
		"id": "shining-veil",
		"source_id": "000010349006",
		"name": "SHINING VEIL",
		"detachment": "brotherhood-strike",
		"cp": 1,
		"turn": "opponent",
		"phase": "shooting",
		"type": "Battle Tactic",
	},
	"combat-manifestation": {
		"id": "combat-manifestation",
		"source_id": "000010349003",
		"name": "COMBAT MANIFESTATION",
		"detachment": "brotherhood-strike",
		"cp": 1,
		"turn": "own",
		"phase": "movement",
		"type": "Epic Deed",
	},
	"duty-unending": {
		"id": "duty-unending",
		"source_id": "000010349005",
		"name": "DUTY UNENDING",
		"detachment": "brotherhood-strike",
		"cp": 1,
		"turn": "opponent",
		"phase": "movement",
		"type": "Strategic Ploy",
	},
	"expeditious-exit": {
		"id": "expeditious-exit",
		"source_id": "000010349007",
		"name": "EXPEDITIOUS EXIT",
		"detachment": "brotherhood-strike",
		"cp": 2,
		"turn": "opponent",
		"phase": "fight",
		"type": "Strategic Ploy",
	},
	"truesilver-channelling": {
		"id": "truesilver-channelling",
		"source_id": "000010349002",
		"name": "TRUESILVER CHANNELLING",
		"detachment": "brotherhood-strike",
		"cp": 2,
		"turn": "either",
		"phase": "fight",
		"type": "Strategic Ploy",
	},
	"aegis-eternal": {
		"id": "aegis-eternal",
		"source_id": "000009778006",
		"name": "AEGIS ETERNAL",
		"detachment": "warpbane-task-force",
		"cp": 1,
		"turn": "opponent",
		"phase": "shooting",
		"type": "Battle Tactic",
	},
	"fires-of-covenant": {
		"id": "fires-of-covenant",
		"source_id": "000009778005",
		"name": "FIRES OF COVENANT",
		"detachment": "warpbane-task-force",
		"cp": 1,
		"turn": "opponent",
		"phase": "movement",
		"type": "Strategic Ploy",
	},
	"hallowed-beacon": {
		"id": "hallowed-beacon",
		"source_id": "000009778004",
		"name": "HALLOWED BEACON",
		"detachment": "warpbane-task-force",
		"cp": 1,
		"turn": "own",
		"phase": "movement",
		"type": "Strategic Ploy",
	},
	"sanctified-kill-zone": {
		"id": "sanctified-kill-zone",
		"source_id": "000009778002",
		"name": "SANCTIFIED KILL ZONE",
		"detachment": "warpbane-task-force",
		"cp": 1,
		"turn": "either",
		"phase": "shooting_or_fight",
		"type": "Battle Tactic",
	},
	"repelling-sphere": {
		"id": "repelling-sphere",
		"source_id": "000009778007",
		"name": "REPELLING SPHERE",
		"detachment": "warpbane-task-force",
		"cp": 1,
		"turn": "opponent",
		"phase": "charge",
		"type": "Strategic Ploy",
	},
	"flames-of-sanctity": {
		"id": "flames-of-sanctity",
		"source_id": "000009778003",
		"name": "FLAMES OF SANCTITY",
		"detachment": "warpbane-task-force",
		"cp": 1,
		"turn": "either",
		"phase": "fight",
		"type": "Strategic Ploy",
	},
	"giants-of-the-battlefield": {
		"id": "giants-of-the-battlefield",
		"source_id": "000010353002",
		"name": "GIANTS OF THE BATTLEFIELD",
		"detachment": "hallowed-conclave",
		"cost": 1,
		"turn": "either",
		"phase": ["fight"],
	},
	"point-blank-purgation": {
		"id": "point-blank-purgation",
		"source_id": "000010353004",
		"name": "POINT-BLANK PURGATION",
		"detachment": "hallowed-conclave",
		"cost": 1,
		"turn": "own",
		"phase": ["shooting"],
	},
	"unending-fidelity": {
		"id": "unending-fidelity",
		"source_id": "000010353003",
		"name": "UNENDING FIDELITY",
		"detachment": "hallowed-conclave",
		"cost": 1,
		"turn": "either",
		"phase": ["shooting", "fight"],
	},
	"grind-them-underfoot": {
		"id": "grind-them-underfoot",
		"source_id": "000010353005",
		"name": "GRIND THEM UNDERFOOT",
		"detachment": "hallowed-conclave",
		"cost": 1,
		"turn": "own",
		"phase": ["charge"],
	},
	"precognitive-strategies": {
		"id": "precognitive-strategies",
		"source_id": "000010353006",
		"name": "PRECOGNITIVE STRATEGIES",
		"detachment": "hallowed-conclave",
		"cost": 1,
		"turn": "opponent",
		"phase": ["movement"],
	},
	"shining-resolve": {
		"id": "shining-resolve",
		"source_id": "000010353007",
		"name": "SHINING RESOLVE",
		"detachment": "hallowed-conclave",
		"cost": 1,
		"turn": "opponent",
		"phase": ["shooting"],
	},
	"hexwrought-reprisal": {
		"id": "hexwrought-reprisal",
		"source_id": "000010357002",
		"name": "HEXWROUGHT REPRISAL",
		"detachment": "banishers",
		"cost": 1,
		"turn": "either",
		"phase": ["any"],
	},
	"warding-chant": {
		"id": "warding-chant",
		"source_id": "000010357003",
		"name": "WARDING CHANT",
		"detachment": "banishers",
		"cost": 1,
		"turn": "either",
		"phase": ["shooting", "fight"],
	},
	"chaos-bane": {
		"id": "chaos-bane",
		"source_id": "000010357004",
		"name": "CHAOS BANE",
		"detachment": "banishers",
		"cost": 1,
		"turn": "own",
		"phase": ["shooting"],
	},
	"celerity": {
		"id": "celerity",
		"source_id": "000010357005",
		"name": "CELERITY",
		"detachment": "banishers",
		"cost": 1,
		"turn": "own",
		"phase": ["charge"],
	},
	"circle-of-sanctuary": {
		"id": "circle-of-sanctuary",
		"source_id": "000010357006",
		"name": "CIRCLE OF SANCTUARY",
		"detachment": "banishers",
		"cost": 1,
		"turn": "opponent",
		"phase": ["movement"],
	},
	"shadow-of-anarch": {
		"id": "shadow-of-anarch",
		"source_id": "000010357007",
		"name": "SHADOW OF ANARCH",
		"detachment": "banishers",
		"cost": 1,
		"turn": "opponent",
		"phase": ["movement"],
	},
	"abominus-class-targets": {
		"id": "abominus-class-targets",
		"source_id": "000010361003",
		"name": "ABOMINUS-CLASS TARGETS",
		"detachment": "sanctic-spearhead",
		"cost": 1,
		"turn": "either",
		"phase": ["shooting", "fight"],
	},
	"truesilver-will": {
		"id": "truesilver-will",
		"source_id": "000010361002",
		"name": "TRUESILVER WILL",
		"detachment": "sanctic-spearhead",
		"cost": 1,
		"turn": "either",
		"phase": ["any"],
	},
	"redoubled-assault": {
		"id": "redoubled-assault",
		"source_id": "000010361005",
		"name": "REDOUBLED ASSAULT",
		"detachment": "sanctic-spearhead",
		"cost": 1,
		"turn": "own",
		"phase": ["movement"],
	},
	"argent-wrath": {
		"id": "argent-wrath",
		"source_id": "000010361007",
		"name": "ARGENT WRATH",
		"detachment": "sanctic-spearhead",
		"cost": 1,
		"turn": "own",
		"phase": ["charge"],
	},
	"force-wave": {
		"id": "force-wave",
		"source_id": "000010361006",
		"name": "FORCE WAVE",
		"detachment": "sanctic-spearhead",
		"cost": 1,
		"turn": "own",
		"phase": ["movement", "charge"],
	},
	"armoured-aegis": {
		"id": "armoured-aegis",
		"source_id": "000010361004",
		"name": "ARMOURED AEGIS",
		"detachment": "sanctic-spearhead",
		"cost": 1,
		"turn": "own",
		"phase": ["command"],
	},
	"aggressive-anticipation": {
		"id": "aggressive-anticipation",
		"source_id": "000010365002",
		"name": "AGGRESSIVE ANTICIPATION",
		"detachment": "augurium-task-force",
		"cost": 1,
		"turn": "either",
		"phase": ["shooting", "fight"],
	},
	"appointed-hour": {
		"id": "appointed-hour",
		"source_id": "000010365003",
		"name": "APPOINTED HOUR",
		"detachment": "augurium-task-force",
		"cost": 1,
		"turn": "either",
		"phase": ["shooting", "fight"],
	},
	"forewarned-evasion": {
		"id": "forewarned-evasion",
		"source_id": "000010365004",
		"name": "FOREWARNED EVASION",
		"detachment": "augurium-task-force",
		"cost": 1,
		"turn": "either",
		"phase": ["shooting", "fight"],
	},
	"necessary-end": {
		"id": "necessary-end",
		"source_id": "000010365005",
		"name": "NECESSARY END",
		"detachment": "augurium-task-force",
		"cost": 1,
		"turn": "either",
		"phase": ["fight"],
	},
	"redirected-strike": {
		"id": "redirected-strike",
		"source_id": "000010365006",
		"name": "REDIRECTED STRIKE",
		"detachment": "augurium-task-force",
		"cost": 1,
		"turn": "own",
		"phase": ["command"],
	},
	"mirage-of-echoes": {
		"id": "mirage-of-echoes",
		"source_id": "000010365007",
		"name": "MIRAGE OF ECHOES",
		"detachment": "augurium-task-force",
		"cost": 1,
		"turn": "opponent",
		"phase": ["movement"],
	},
	"truesilver-aegis": {
		"id": "truesilver-aegis",
		"source_id": "000010921002",
		"name": "TRUESILVER AEGIS",
		"detachment": "argent-assault",
		"cost": 1,
		"turn": "either",
		"phase": ["any"],
	},
	"a-threat-ended": {
		"id": "a-threat-ended",
		"source_id": "000010921003",
		"name": "A THREAT ENDED",
		"detachment": "argent-assault",
		"cost": 1,
		"turn": "either",
		"phase": ["fight"],
	},
	"aura-of-vengeance": {
		"id": "aura-of-vengeance",
		"source_id": "000010921004",
		"name": "AURA OF VENGEANCE",
		"detachment": "argent-assault",
		"cost": 1,
		"turn": "either",
		"phase": ["fight"],
	},
	"focused-immolation": {
		"id": "focused-immolation",
		"source_id": "000010925003",
		"name": "FOCUSED IMMOLATION",
		"detachment": "fires-of-purgation",
		"cost": 1,
		"turn": "own",
		"phase": ["shooting"],
	},
	"spiritsear": {
		"id": "spiritsear",
		"source_id": "000010925004",
		"name": "SPIRITSEAR",
		"detachment": "fires-of-purgation",
		"cost": 1,
		"turn": "own",
		"phase": ["shooting"],
	},
	"soul-locked": {
		"id": "soul-locked",
		"source_id": "000010925002",
		"name": "SOUL-LOCKED",
		"detachment": "fires-of-purgation",
		"cost": 1,
		"turn": "own",
		"phase": ["movement"],
	},
	"blades-from-the-beyond": {
		"id": "blades-from-the-beyond",
		"source_id": "000010929002",
		"name": "BLADES FROM THE BEYOND",
		"detachment": "immaterial-interdiction",
		"cost": 1,
		"turn": "either",
		"phase": ["fight"],
	},
	"responsive-displacement": {
		"id": "responsive-displacement",
		"source_id": "000010929004",
		"name": "RESPONSIVE DISPLACEMENT",
		"detachment": "immaterial-interdiction",
		"cost": 1,
		"turn": "opponent",
		"phase": ["movement"],
	},
	"by-thought-alone": {
		"id": "by-thought-alone",
		"source_id": "000010929003",
		"name": "BY THOUGHT ALONE",
		"detachment": "immaterial-interdiction",
		"cost": 1,
		"turn": "own",
		"phase": ["shooting"],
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

static func is_grey_knights_model(unit: Dictionary) -> bool:
	if str(unit.get("definition_id", "")).begins_with(DEFINITION_PREFIX):
		return true
	return "GREY KNIGHTS" in _normalized_keywords(unit)

static func is_grey_knights_player(state: Dictionary, owner: int) -> bool:
	for squad_key: Variant in state.get("squads", {}):
		var squad: Dictionary = state.squads[squad_key]
		if int(squad.get("owner", -1)) != owner:
			continue
		if str(squad.get("definition_id", "")).begins_with(DEFINITION_PREFIX):
			return true
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("owner", -1)) == owner and is_grey_knights_model(unit):
			return true
	return false

static func enabled(state: Dictionary) -> bool:
	return str(state.get("grey_knights", {}).get("implementation", "")) == ID

static func detachment_for(state: Dictionary, owner: int) -> String:
	if not enabled(state):
		return ""
	var owners: Array = state.grey_knights.get("owners", [])
	var is_owner := false
	for entry_owner: Variant in owners:
		if int(entry_owner) == owner:
			is_owner = true
			break
	if not is_owner:
		return ""
	var detachments: Dictionary = state.grey_knights.get("detachments", {})
	if detachments.has(owner):
		return str(detachments[owner])
	if detachments.has(str(owner)):
		return str(detachments[str(owner)])
	return str(state.grey_knights.get("detachment", DETACHMENT_ID))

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
	var slug := identity.get_slice(":", 3) if identity.count(":") >= 3 else identity
	var upper_kw: Array[String] = []
	for keyword: Variant in keywords:
		upper_kw.append(str(keyword).replace("’", "'").strip_edges().to_upper())
	var rec: Dictionary = ENHANCEMENTS[enhancement_id]
	var target := str(rec.get("target", ""))
	if target == "":
		if slug not in ENHANCEMENT_ELIGIBLE_SLUGS:
			return false
		return "CHARACTER" in upper_kw and "EPIC HERO" not in upper_kw and "GREY KNIGHTS" in upper_kw
	if "GREY KNIGHTS" not in upper_kw or "EPIC HERO" in upper_kw:
		return false
	match target:
		"grey-knights":
			return "CHARACTER" in upper_kw
		"terminator":
			return "TERMINATOR" in upper_kw
		"walker":
			return "WALKER" in upper_kw
		"infantry":
			return "INFANTRY" in upper_kw
		"purgation-squad":
			return slug == "purgation-squad" or "PURGATION SQUAD" in upper_kw
		"interceptor-squad":
			return slug == "interceptor-squad" or "INTERCEPTOR SQUAD" in upper_kw
	return false

static func enable(state: Dictionary, detachment: Variant = DETACHMENT_ID) -> void:
	var requested: Dictionary = detachment.duplicate(true) if detachment is Dictionary else {}
	var legacy_detachment := str(detachment) if not detachment is Dictionary else DETACHMENT_ID
	var owners: Array[int] = []
	var detachments: Dictionary = {}
	for owner: int in [1, 2]:
		if not is_grey_knights_player(state, owner):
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
	state.grey_knights = {
		"implementation": ID,
		"owners": owners,
		"detachment": common_detachment,
		"detachments": detachments,
		"deep_strike_setup": {},
		"gate_of_infinity_reserves": {},
		"active_stratagems": {},
		"personal_teleporters_moved": {},
		"righteous_persecution_pinned": {},
		"fire_focus_marked": {},
		"guidance_of_the_ancients_marked": {},
		"blessing_of_the_omnissiah_active": {},
		"blessing_of_the_omnissiah_used": {},
		"might_of_titan_used": {},
		"might_of_titan_active": {},
		"warrior_strategist_round": {},
		"exemplar_character_kills": {},
		"litanies_of_sanctity_used": {},
		"narthecium_used_turn": {},
		"sticky_objectives": {},
		"hallowed_ground_override": {},
	}
	Capabilities.admit(state, "gate-of-infinity", ID)
	for selected: String in selected_values:
		if SUPPORTED_DETACHMENT_CAPABILITIES.has(selected):
			Capabilities.admit(state, selected, ID)
	DatasheetAbilities.admit_all(state)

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

static func duty_before_all_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "hallowed-conclave") \
		and _squad_has_keyword(state, squad, "TERMINATOR") and _squad_has_keyword(state, squad, "GREY KNIGHTS")

static func channelled_force(state: Dictionary, squad: int, mode: String) -> Dictionary:
	if not enabled(state) or not has_detachment(state, _squad_owner(state, squad), "banishers"):
		return {"error": "Channelled Force requires the Banishers detachment."}
	if not _squad_has_keyword(state, squad, "GREY KNIGHTS"):
		return {"error": "Channelled Force requires a Grey Knights unit."}
	if mode not in ["sustained-hits", "lethal-hits"]:
		return {"error": "Channelled Force must be sustained-hits or lethal-hits."}
	return {"ok": true, "mode": mode}

static func mailed_fist_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "sanctic-spearhead") \
		and _squad_has_keyword(state, squad, "VEHICLE") and _squad_has_keyword(state, squad, "GREY KNIGHTS")

static func advance_override(state: Dictionary, squad: int) -> int:
	if not enabled(state):
		return 0
	if EffectDescriptorEngine.is_authoritative("sanctic-move"):
		return EffectDescriptorEngine.passive_total_for_state("move_bonus", state, squad, -1, {"advanced_this_turn": true})
	return 6 if mailed_fist_applies(state, squad) else 0

static func prescient_redeployment_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "augurium-task-force") \
		and _squad_has_keyword(state, squad, "GREY KNIGHTS") and int(state.get("battle_round", 1)) >= 2

static func dauntless_champions_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "argent-assault") \
		and (_squad_has_keyword(state, squad, "PALADIN SQUAD") or _squad_has_slug(state, squad, "paladin-squad"))

static func searing_soulflame_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "fires-of-purgation") \
		and (_squad_has_keyword(state, squad, "PURGATION SQUAD") or _squad_has_slug(state, squad, "purgation-squad"))

static func echojump_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "immaterial-interdiction") \
		and (_squad_has_keyword(state, squad, "INTERCEPTOR SQUAD") or _squad_has_slug(state, squad, "interceptor-squad"))

static func _target_has_keyword(state: Dictionary, target_squad: int, keyword: String) -> bool:
	return _squad_has_keyword(state, target_squad, keyword)

static func _squad_is_attached_character(state: Dictionary, squad: int, character_slug: String) -> bool:
	var has_char := false
	var has_other := false
	for unit: Dictionary in _squad_units(state, squad, true):
		if _unit_slug(unit) == character_slug:
			has_char = true
		else:
			has_other = true
	return has_char and has_other

static func has_enhancement(state: Dictionary, squad: int, enhancement_id: String) -> bool:
	if not enabled(state) or not state.get("squads", {}).has(squad):
		return false
	for unit: Dictionary in _squad_units(state, squad, true):
		if str(unit.get("enhancement_id", "")) == enhancement_id:
			return true
		if enhancement_id in unit.get("enhancements", []):
			return true
	return str(state.squads[squad].get("enhancement_id", "")) == enhancement_id

static func _stratagem_entry(state: Dictionary, strat_id: String, squad: int) -> Dictionary:
	var bucket: Dictionary = state.get("grey_knights", {}).get("active_stratagems", {}).get(strat_id, {})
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

## Gate of Infinity (000010345) & Tome of Forbidden Ways (000010348005)
static func gate_of_infinity_limit(state: Dictionary, owner: int) -> int:
	if not enabled(state) or not is_grey_knights_player(state, owner):
		return 0
	var size_key := str(state.get("battle_size", "")).strip_edges().to_lower()
	var base := 0
	if GATE_OF_INFINITY_LIMIT_BY_SIZE.has(size_key):
		base = int(GATE_OF_INFINITY_LIMIT_BY_SIZE[size_key])
	else:
		var pts := int(state.get("points_limit", 1000))
		base = 2 if pts <= 1000 else (3 if pts <= 2000 else 4)
	var tome_bonus := 0
	for sq_var: Variant in state.get("squads", {}):
		var sq := int(sq_var)
		if _squad_owner(state, sq) != owner:
			continue
		if not has_enhancement(state, sq, "tome-of-forbidden-ways"):
			continue
		var bearer_available := false
		for u: Dictionary in _squad_units(state, sq, true):
			if int(u.get("embarked_transport", -1)) >= 0:
				continue
			if bool(u.get("on_battlefield", true)) or bool(u.get("in_reserves", false)) or bool(state.squads[sq].get("in_reserves", false)) or state.get("unit_abilities", {}).get("reserves", {}).has(sq):
				bearer_available = true
				break
		if bearer_available:
			tome_bonus += 1
	return base + tome_bonus

static func unit_has_gate_of_infinity(state: Dictionary, squad: int) -> bool:
	var units := _squad_units(state, squad, true)
	if units.is_empty():
		return false
	for u: Dictionary in units:
		var slug := _unit_slug(u)
		if "gate-of-infinity" not in AbilityCatalog.RULES.get(slug, []):
			return false
	return true

static func unit_has_deep_strike(state: Dictionary, squad: int) -> bool:
	var units := _squad_units(state, squad, true)
	if units.is_empty():
		return false
	for u: Dictionary in units:
		var slug := _unit_slug(u)
		if "deep-strike" not in AbilityCatalog.RULES.get(slug, []):
			return false
	return true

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

static func eligible_gate_of_infinity_squads(state: Dictionary, owner: int) -> Array[int]:
	var result: Array[int] = []
	if not enabled(state) or not is_grey_knights_player(state, owner):
		return result
	for sq_var: Variant in state.get("squads", {}):
		var sq := int(sq_var)
		if _squad_owner(state, sq) != owner:
			continue
		if not unit_has_gate_of_infinity(state, sq):
			continue
		var on_board := false
		for u: Dictionary in _squad_units(state, sq, true):
			if bool(u.get("on_battlefield", true)) and int(u.get("embarked_transport", -1)) < 0:
				on_board = true
				break
		if not on_board:
			continue
		if _squad_in_engagement(state, sq):
			continue
		result.append(sq)
	result.sort()
	return result

static func _place_squad_in_strategic_reserves(state: Dictionary, squad: int, allow_turn_one_ingress: bool) -> void:
	state.squads[squad].in_reserves = true
	for uid: int in _squad_model_ids(state, squad, true):
		state.units[uid].on_battlefield = false
		state.units[uid].in_reserves = true
	if state.has("unit_abilities") and state.unit_abilities.has("reserves"):
		var cost := int(state.squads[squad].get("training_cost", 0))
		state.unit_abilities.reserves[squad] = {
			"cost": cost,
			"source": "gate-of-infinity" if allow_turn_one_ingress else "strategic-reserves",
			"deep_strike": unit_has_deep_strike(state, squad),
			"first_turn_ingress": allow_turn_one_ingress,
		}
	if allow_turn_one_ingress:
		state.grey_knights.gate_of_infinity_reserves[squad] = int(state.get("turn", 1))

static func use_gate_of_infinity(state: Dictionary, owner: int, squad_ids: Array) -> Dictionary:
	if not enabled(state):
		return {"error": "Grey Knights rules are not enabled."}
	if not is_grey_knights_player(state, owner):
		return {"error": "Gate of Infinity requires a Grey Knights army."}
	var limit := gate_of_infinity_limit(state, owner)
	if squad_ids.size() > limit:
		return {"error": "Gate of Infinity can select at most %d units for this battle size." % limit}
	var eligible := eligible_gate_of_infinity_squads(state, owner)
	var unique_ids: Array[int] = []
	for raw_id: Variant in squad_ids:
		var sq := int(raw_id)
		if sq not in eligible:
			return {"error": "Unit %d is not eligible for Gate of Infinity." % sq}
		if sq not in unique_ids:
			unique_ids.append(sq)
	for sq: int in unique_ids:
		_place_squad_in_strategic_reserves(state, sq, true)
	return {"ok": true, "selected": unique_ids, "limit": limit}

static func allows_first_turn_ingress(state: Dictionary, squad: int) -> bool:
	return enabled(state) and state.grey_knights.get("gate_of_infinity_reserves", {}).has(squad)

## Deep Strike setup tracking (Fury of Titan, Blinding Aura, Purity of Purpose, Purgation Pattern)
static func record_deep_strike_setup(state: Dictionary, squad: int) -> void:
	if not enabled(state) or not state.get("squads", {}).has(squad):
		return
	var owner := _squad_owner(state, squad)
	if not is_grey_knights_player(state, owner):
		return
	state.grey_knights.deep_strike_setup[squad] = {
		"owner": owner,
		"turn": int(state.get("turn", 1)),
		"active": int(state.get("active", owner)),
	}
	state.squads[squad].set_up_this_turn = true
	state.squads[squad].set_up_with_deep_strike = true

static func deep_strike_setup_this_turn(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not state.get("squads", {}).has(squad):
		return false
	var rec: Variant = state.grey_knights.get("deep_strike_setup", {}).get(squad, {})
	if rec is Dictionary and not rec.is_empty():
		return int(rec.get("turn", -1)) == int(state.get("turn", -2))
	var sq: Dictionary = state.squads[squad]
	return bool(sq.get("set_up_this_turn", false)) and bool(sq.get("set_up_with_deep_strike", false))

static func record_ingress_setup(state: Dictionary, squad: int) -> void:
	if not enabled(state) or not state.get("squads", {}).has(squad):
		return
	if bool(state.squads[squad].get("set_up_with_deep_strike", false)):
		record_deep_strike_setup(state, squad)

static func fury_of_titan_active(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	var owner := _squad_owner(state, squad)
	if not has_detachment(state, owner, DETACHMENT_ID):
		return false
	return deep_strike_setup_this_turn(state, squad)

static func resolve_banishing_wave(state: Dictionary, squad: int, roller: Callable) -> Dictionary:
	if not enabled(state) or not has_enhancement(state, squad, "banishing-wave"):
		return {"error": "Banishing Wave requires a living bearer in this unit."}
	if not roller.is_valid():
		return {"error": "Banishing Wave requires host dice."}
	var owner := _squad_owner(state, squad)
	var bearers := _squad_units(state, squad, true)
	var bearer := bearers[0]
	for u: Dictionary in bearers:
		if str(u.get("enhancement_id", "")) == "banishing-wave" or "CHARACTER" in _normalized_keywords(u):
			bearer = u
			break
	var results: Array[Dictionary] = []
	for enemy_sq_var: Variant in state.get("squads", {}):
		var enemy_sq := int(enemy_sq_var)
		if _squad_owner(state, enemy_sq) == owner:
			continue
		if _squad_units(state, enemy_sq, true).is_empty():
			continue
		if Geometry.distance_to_target(state, bearer, enemy_sq) > 12.001:
			continue
		var die_res := RandomStat.roll("D6", roller)
		if not str(die_res.get("error", "")).is_empty():
			return die_res
		var roll := int(die_res.value)
		var mw := 0
		if roll >= 2 and roll <= 5:
			mw = 1
		elif roll == 6:
			var d3_res := RandomStat.roll("D3", roller)
			if not str(d3_res.get("error", "")).is_empty():
				return d3_res
			mw = int(d3_res.value)
		results.append({"target": enemy_sq, "roll": roll, "mortal_wounds": mw})
	return {"ok": true, "results": results}

static func blocks_fire_overwatch(state: Dictionary, target_squad: int) -> bool:
	if not enabled(state) or not state.get("squads", {}).has(target_squad):
		return false
	return has_enhancement(state, target_squad, "blinding-aura") and deep_strike_setup_this_turn(state, target_squad)

static func can_reroll_charge(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not state.get("squads", {}).has(squad):
		return false
	if _squad_is_attached_character(state, squad, "brotherhood-chaplain"):
		return true
	if has_enhancement(state, squad, "purity-of-purpose") and deep_strike_setup_this_turn(state, squad):
		return true
	return false

## Brotherhood Strike Stratagems (000010349002..007)
static func activate_stratagem(state: Dictionary, owner: int, strat_id: String, squad: int) -> Dictionary:
	if not enabled(state):
		return {"error": "Grey Knights rules are not enabled."}
	if not has_detachment(state, owner, DETACHMENT_ID) or not STRATAGEMS.has(strat_id):
		return {"error": "Unsupported Brotherhood Strike stratagem."}
	if _squad_owner(state, squad) != owner or _squad_units(state, squad, true).is_empty():
		return {"error": "Target unit must belong to the active Grey Knights player."}
	var strat: Dictionary = STRATAGEMS[strat_id]
	if strat_id == "purgation-pattern" and not deep_strike_setup_this_turn(state, squad):
		return {"error": "Purgation Pattern targets a unit set up using Deep Strike this turn."}
	if strat_id == "duty-unending":
		if _squad_in_engagement(state, squad) or not unit_has_deep_strike(state, squad):
			return {"error": "Duty Unending requires an unengaged Grey Knights unit with Deep Strike."}
	if strat_id == "expeditious-exit":
		if not _squad_has_keyword(state, squad, "PSYKER") or not _squad_has_keyword(state, squad, "INFANTRY") or not unit_has_deep_strike(state, squad):
			return {"error": "Expeditious Exit requires a Grey Knights Psyker Infantry unit with Deep Strike."}
	if strat_id == "truesilver-channelling" and not _squad_has_keyword(state, squad, "INFANTRY"):
		return {"error": "Truesilver Channelling requires a Grey Knights Infantry unit."}
	var entry := {
		"owner": owner,
		"turn": int(state.get("turn", 1)),
		"phase": str(state.get("phase", "")),
	}
	if not state.grey_knights.active_stratagems.has(strat_id):
		state.grey_knights.active_stratagems[strat_id] = {}
	state.grey_knights.active_stratagems[strat_id][squad] = entry
	if strat_id in ["duty-unending", "expeditious-exit"]:
		_place_squad_in_strategic_reserves(state, squad, false)
	return {"ok": true, "stratagem": strat, "squad": squad}

static func charge_blocked(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	if _stratagem_active_on_squad(state, "combat-manifestation", squad, true):
		return true
	var pt_turn := int(state.grey_knights.get("personal_teleporters_moved", {}).get(squad, -1))
	return pt_turn == int(state.get("turn", -2))

static func charge_after_advance(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	if _squad_is_attached_character(state, squad, "brotherhood-champion"):
		return true
	return _squad_has_slug(state, squad, "nemesis-dreadknight")

static func charge_after_fallback(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	if duty_before_all_applies(state, squad):
		return true
	return _squad_has_slug(state, squad, "nemesis-dreadknight")

static func shoot_after_advance(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "nemesis-dreadknight")

static func shoot_after_fallback(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	if duty_before_all_applies(state, squad):
		return true
	return _squad_has_slug(state, squad, "nemesis-dreadknight")

## Datasheet & Detachment Combat Helpers
static func unit_has_stealth(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	if _squad_has_slug(state, squad, "grand-master-voldus"):
		return true
	if _squad_has_enhancement(state, squad, "astral-overlap"):
		return true
	return _stratagem_active_on_squad(state, "shining-veil", squad)

static func defender_hit_modifier(state: Dictionary, target_squad: int, melee: bool) -> int:
	if not enabled(state):
		return 0
	if melee and _squad_has_slug(state, target_squad, "grand-master-voldus"):
		return -1
	return 0

static func resolve_hammer_aflame(state: Dictionary, squad: int, target_squad: int, roller: Callable) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "grand-master-voldus"):
		return {"error": "Hammer Aflame requires Grand Master Voldus in the fighting unit."}
	if not roller.is_valid():
		return {"error": "Hammer Aflame requires host dice."}
	var roll_res := RandomStat.roll("D6", roller)
	if not str(roll_res.get("error", "")).is_empty():
		return roll_res
	var r := int(roll_res.value)
	var mw := 0
	if r in [2, 3]:
		mw = 1
	elif r in [4, 5]:
		var d3 := RandomStat.roll("D3", roller)
		if not str(d3.get("error", "")).is_empty():
			return d3
		mw = int(d3.value)
	elif r == 6:
		var d3_plus := RandomStat.roll("D3+3", roller)
		if not str(d3_plus.get("error", "")).is_empty():
			return d3_plus
		mw = int(d3_plus.value)
	return {"ok": true, "target": target_squad, "roll": r, "mortal_wounds": mw}

static func activate_might_of_titan(state: Dictionary, model_id: int) -> bool:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return false
	if _unit_slug(state.units[model_id]) != "grand-master":
		return false
	if bool(state.grey_knights.might_of_titan_used.get(model_id, false)):
		return false
	state.grey_knights.might_of_titan_used[model_id] = true
	state.grey_knights.might_of_titan_active[model_id] = {"turn": int(state.get("turn", 1)), "phase": "fight"}
	return true

static func record_exemplar_character_kill(state: Dictionary, model_id: int) -> int:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return 0
	if _unit_slug(state.units[model_id]) != "brotherhood-champion":
		return 0
	var prev := int(state.grey_knights.exemplar_character_kills.get(model_id, 0))
	state.grey_knights.exemplar_character_kills[model_id] = prev + 1
	var owner := int(state.units[model_id].get("owner", -1))
	if state.has("cp") and owner in [1, 2]:
		state.cp[owner] = int(state.cp.get(owner, 0)) + 1
	return prev + 1

static func mark_personal_teleporters_moved(state: Dictionary, squad: int) -> void:
	if not enabled(state) or not _squad_has_slug(state, squad, "interceptor-squad"):
		return
	state.grey_knights.personal_teleporters_moved[squad] = int(state.get("turn", 1))

static func mark_righteous_persecution_pinned(state: Dictionary, owner: int, target_squad: int) -> bool:
	if not enabled(state) or not state.get("squads", {}).has(target_squad):
		return false
	if _squad_has_keyword(state, target_squad, "MONSTER") or _squad_has_keyword(state, target_squad, "VEHICLE"):
		return false
	state.grey_knights.righteous_persecution_pinned[target_squad] = {"owner": owner, "turn": int(state.get("turn", 1))}
	return true

static func is_pinned(state: Dictionary, squad: int) -> bool:
	return enabled(state) and not state.grey_knights.get("righteous_persecution_pinned", {}).get(squad, {}).is_empty()

static func move_penalty(state: Dictionary, squad: int) -> float:
	return -2.0 if is_pinned(state, squad) else 0.0

static func charge_modifier(state: Dictionary, squad: int) -> int:
	var modifier := -2 if is_pinned(state, squad) else 0
	if enabled(state) and _squad_has_enhancement(state, squad, "psychic-celerity"):
		modifier += 1
	return modifier

static func mark_fire_focus(state: Dictionary, owner: int, target_squad: int) -> void:
	if not enabled(state):
		return
	state.grey_knights.fire_focus_marked[target_squad] = {"owner": owner, "turn": int(state.get("turn", 1))}

static func mark_guidance_of_the_ancients(state: Dictionary, owner: int, target_squad: int) -> void:
	if not enabled(state):
		return
	state.grey_knights.guidance_of_the_ancients_marked[target_squad] = {
		"owner": owner,
		"turn": int(state.get("turn", 1)),
		"phase": str(state.get("phase", "")),
	}

static func activate_blessing_of_the_omnissiah(state: Dictionary, techmarine_model: int, vehicle_model: int, roller: Callable) -> Dictionary:
	if not enabled(state) or not state.get("units", {}).has(techmarine_model) or not state.get("units", {}).has(vehicle_model):
		return {"error": "Invalid Blessing of the Omnissiah models."}
	var tm: Dictionary = state.units[techmarine_model]
	var veh: Dictionary = state.units[vehicle_model]
	if _unit_slug(tm) != "brotherhood-techmarine" or int(tm.get("owner", -1)) != int(veh.get("owner", -2)):
		return {"error": "Blessing of the Omnissiah requires a Brotherhood Techmarine and a friendly Vehicle."}
	if not is_grey_knights_model(veh) or "VEHICLE" not in _normalized_keywords(veh):
		return {"error": "Target must be a friendly Grey Knights Vehicle model."}
	if Geometry.edge(tm, veh) > 3.001:
		return {"error": "Target Vehicle must be within 3\" of the Brotherhood Techmarine."}
	var turn := int(state.get("turn", 1))
	var used_key := "%d:%d" % [vehicle_model, turn]
	if bool(state.grey_knights.blessing_of_the_omnissiah_used.get(used_key, false)):
		return {"error": "This Vehicle has already been selected for Blessing of the Omnissiah this turn."}
	if not roller.is_valid():
		return {"error": "Blessing of the Omnissiah requires host dice."}
	var heal_res := RandomStat.roll("D3", roller)
	if not str(heal_res.get("error", "")).is_empty():
		return heal_res
	var healed := int(heal_res.value)
	var max_w := int(veh.get("max_wounds", veh.get("wounds", 1)))
	veh.wounds = mini(max_w, int(veh.get("wounds", 0)) + healed)
	state.grey_knights.blessing_of_the_omnissiah_used[used_key] = true
	state.grey_knights.blessing_of_the_omnissiah_active[vehicle_model] = {"owner": int(tm.owner), "turn": turn}
	return {"ok": true, "healed": healed, "wounds": int(veh.wounds)}

static func use_litanies_of_sanctity(state: Dictionary, chaplain_model: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not state.get("units", {}).has(chaplain_model) or not state.get("squads", {}).has(target_squad):
		return {"error": "Invalid Litanies of Sanctity target."}
	var chap: Dictionary = state.units[chaplain_model]
	if _unit_slug(chap) != "brotherhood-chaplain" or int(chap.get("wounds", 0)) <= 0:
		return {"error": "Litanies of Sanctity requires a living Brotherhood Chaplain."}
	if bool(state.grey_knights.litanies_of_sanctity_used.get(chaplain_model, false)):
		return {"error": "Litanies of Sanctity can only be used once per battle."}
	if _squad_owner(state, target_squad) != int(chap.get("owner", -1)) or not _squad_has_keyword(state, target_squad, "GREY KNIGHTS"):
		return {"error": "Target must be a friendly Grey Knights unit."}
	if not bool(state.squads[target_squad].get("battle_shocked", false)):
		return {"error": "Target unit is not Battle-shocked."}
	if Geometry.distance_to_target(state, chap, target_squad) > 12.001:
		return {"error": "Target unit must be within 12\" of the Brotherhood Chaplain."}
	state.grey_knights.litanies_of_sanctity_used[chaplain_model] = true
	state.squads[target_squad].battle_shocked = false
	return {"ok": true, "squad": target_squad}

static func use_narthecium(state: Dictionary, squad: int, return_model_id: int = -1) -> Dictionary:
	if not enabled(state) or not state.get("squads", {}).has(squad):
		return {"error": "Invalid squad for Apothecary's Narthecium."}
	var has_narthecium := false
	for u: Dictionary in _squad_units(state, squad, true):
		if bool(u.get("gk_narthecium", false)):
			has_narthecium = true
			break
	if not has_narthecium:
		return {"error": "This unit does not have a living Apothecary's Narthecium bearer."}
	var turn := int(state.get("turn", 1))
	if int(state.grey_knights.narthecium_used_turn.get(squad, -1)) == turn:
		return {"error": "Apothecary's Narthecium has already returned a model this Command phase."}
	var candidates: Array[int] = []
	for uid: int in _squad_model_ids(state, squad, false):
		var u: Dictionary = state.units[uid]
		if int(u.get("wounds", 0)) <= 0 and "CHARACTER" not in _normalized_keywords(u):
			candidates.append(uid)
	if candidates.is_empty():
		return {"error": "No destroyed non-Character model to return."}
	var chosen := return_model_id if return_model_id in candidates else candidates[0]
	state.units[chosen].wounds = int(state.units[chosen].get("max_wounds", 1))
	state.units[chosen].on_battlefield = true
	state.grey_knights.narthecium_used_turn[squad] = turn
	return {"ok": true, "returned_model": chosen}

static func oc_bonus(state: Dictionary, model_id: int) -> int:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return 0
	var unit: Dictionary = state.units[model_id]
	var squad := int(unit.get("squad", -1))
	if squad < 0:
		return 0
	for u: Dictionary in _squad_units(state, squad, true):
		if bool(u.get("gk_ancients_banner", false)):
			return 1
	return 0

static func damage_reduction(state: Dictionary, model: int, damage_kind: String) -> int:
	if not enabled(state) or damage_kind != "normal" or not state.get("units", {}).has(model):
		return 0
	if _unit_slug(state.units[model]) == "stormraven-gunship":
		return 1
	return 0

static func _near_friendly_gk_vehicle(state: Dictionary, model_id: int, max_dist: float) -> bool:
	if not state.get("units", {}).has(model_id):
		return false
	var bearer: Dictionary = state.units[model_id]
	var owner := int(bearer.get("owner", -1))
	for uid: Variant in state.get("units", {}):
		var cid := int(uid)
		if cid == model_id:
			continue
		var candidate: Dictionary = state.units[cid]
		if int(candidate.get("owner", -2)) != owner or int(candidate.get("wounds", 0)) <= 0 or not bool(candidate.get("on_battlefield", true)):
			continue
		if is_grey_knights_model(candidate) and "VEHICLE" in _normalized_keywords(candidate):
			if Geometry.edge(bearer, candidate) <= max_dist + 0.001:
				return true
	return false

static func lone_operative_active(state: Dictionary, model_id: int) -> bool:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return false
	var unit: Dictionary = state.units[model_id]
	var squad := int(unit.get("squad", -1))
	var slug := _unit_slug(unit)
	if slug == "brotherhood-techmarine":
		if state.get("squads", {}).get(squad, {}).get("attached", false):
			return false
		return _near_friendly_gk_vehicle(state, model_id, 3.0)
	if squad >= 0 and _squad_is_attached_character(state, squad, "brotherhood-librarian"):
		return true
	return false

static func lone_operative_range(state: Dictionary, model_id: int) -> float:
	if not lone_operative_active(state, model_id):
		return 0.0
	var squad := int(state.units[model_id].get("squad", -1))
	if squad >= 0 and _squad_is_attached_character(state, squad, "brotherhood-librarian"):
		return 18.0
	return 12.0

static func feels_no_pain_for_unit(state: Dictionary, unit: Dictionary) -> Array:
	if not enabled(state):
		return []
	var squad := int(unit.get("squad", -1))
	var owner := int(unit.get("owner", -1))
	var result: Array = []
	if squad >= 0 and _squad_is_attached_character(state, squad, "brotherhood-librarian"):
		result.append({"target": 4, "against": "psychic"})
	if is_grey_knights_model(unit) and squad >= 0:
		for uid: Variant in state.get("units", {}):
			var rhino: Dictionary = state.units[uid]
			if int(rhino.get("owner", -2)) != owner or int(rhino.get("wounds", 0)) <= 0 or not bool(rhino.get("on_battlefield", true)):
				continue
			if _unit_slug(rhino) != "grey-knights-rhino":
				continue
			var wholly_within := true
			for member: Dictionary in _squad_units(state, squad, true):
				if Geometry.edge(member, rhino) > 6.001:
					wholly_within = false
					break
			if wholly_within:
				result.append({"target": 6, "against": "mortal"})
				break
	return result

static func guardians_of_the_machine_eligible(state: Dictionary, player: int, squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "brotherhood-techmarine"):
		return false
	for tech: Dictionary in _squad_units(state, squad, true):
		if _unit_slug(tech) != "brotherhood-techmarine":
			continue
		for uid: Variant in state.get("units", {}):
			var veh: Dictionary = state.units[uid]
			if int(veh.get("owner", -2)) != player or int(veh.get("wounds", 0)) <= 0 or not bool(veh.get("on_battlefield", true)):
				continue
			if not is_grey_knights_model(veh) or "VEHICLE" not in _normalized_keywords(veh):
				continue
			if Geometry.edge(tech, veh) > 6.001:
				continue
			var veh_sq := int(veh.get("squad", -1))
			if _squad_in_engagement(state, veh_sq):
				return true
	return false

static func stratagem_cp_discount(state: Dictionary, owner: int, squad: int, rule: String) -> int:
	if not enabled(state):
		return 0
	if rule == "heroic-intervention" and guardians_of_the_machine_eligible(state, owner, squad):
		return 1
	if _squad_has_slug(state, squad, "grand-master") or _squad_has_slug(state, squad, "grand-master-in-nemesis-dreadknight"):
		var round_num := int(state.get("round", state.get("turn", 1)))
		if int(state.grey_knights.get("warrior_strategist_round", {}).get(owner, -1)) != round_num:
			return 1
	return 0

static func consume_stratagem_cp_discount(state: Dictionary, owner: int, squad: int, rule: String) -> void:
	if not enabled(state):
		return
	if rule == "heroic-intervention" and guardians_of_the_machine_eligible(state, owner, squad):
		return
	if _squad_has_slug(state, squad, "grand-master") or _squad_has_slug(state, squad, "grand-master-in-nemesis-dreadknight"):
		var round_num := int(state.get("round", state.get("turn", 1)))
		if int(state.grey_knights.get("warrior_strategist_round", {}).get(owner, -1)) != round_num:
			state.grey_knights.warrior_strategist_round[owner] = round_num

static func hit_bonus(state: Dictionary, squad: int, model: int, target_squad: int, _melee: bool) -> int:
	if not enabled(state):
		return 0
	var bonus := 0
	var bless: Variant = state.grey_knights.get("blessing_of_the_omnissiah_active", {}).get(model, {})
	if bless is Dictionary and not bless.is_empty():
		bonus += 1
	if _squad_has_keyword(state, squad, "GREY KNIGHTS"):
		var guid: Variant = state.grey_knights.get("guidance_of_the_ancients_marked", {}).get(target_squad, {})
		if guid is Dictionary and int(guid.get("turn", -1)) == int(state.get("turn", -2)) and str(guid.get("phase", "")) == str(state.get("phase", "")):
			bonus += 1
	return mini(1, bonus)

static func in_hallowed_ground(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	return EffectDescriptorEngine.wholly_in_hallowed_ground(state, squad)

static func hit_reroll(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool, _weapon_keywords: Dictionary = {}) -> String:
	if not enabled(state):
		return "none"
	if state.get("units", {}).has(model):
		var mslug := _unit_slug(state.units[model])
		if mslug == "castellan-crowe" and _squad_has_keyword(state, target_squad, "CHARACTER"):
			return "all"
		if melee and mslug == "grand-master-in-nemesis-dreadknight" and (_squad_has_keyword(state, target_squad, "MONSTER") or _squad_has_keyword(state, target_squad, "VEHICLE")):
			return "all"
	var owner := _squad_owner(state, squad)
	if has_detachment(state, owner, "warpbane-task-force") and _squad_has_keyword(state, squad, "GREY KNIGHTS") \
			and not EffectDescriptorEngine.is_authoritative("warpbane-hit-reroll") \
			and not EffectDescriptorEngine.is_authoritative("warpbane-hit-reroll-full"):
		return "all" if (_squad_has_slug(state, squad, "purifier-squad") or in_hallowed_ground(state, squad)) else "ones"
	if fury_of_titan_active(state, squad) and not EffectDescriptorEngine.is_authoritative("brotherhood-hit-reroll"):
		return "ones"
	if _squad_has_enhancement(state, squad, "sigil-of-the-hunt"):
		return "ones"
	return "none"

static func _squad_near_objective(state: Dictionary, squad: int) -> bool:
	for objective: Variant in state.get("mission", {}).get("objectives", []):
		if not objective is Dictionary:
			continue
		for unit: Dictionary in _squad_units(state, squad, true):
			if Objectives.in_range(unit, objective):
				return true
	return false

static func wound_reroll(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool) -> String:
	if not enabled(state):
		return "none"
	if state.get("units", {}).has(model):
		var mslug := _unit_slug(state.units[model])
		if mslug == "brother-captain":
			return "all"
		if melee and mslug == "grand-master-in-nemesis-dreadknight" and (_squad_has_keyword(state, target_squad, "MONSTER") or _squad_has_keyword(state, target_squad, "VEHICLE")):
			return "all"
	if _squad_has_slug(state, squad, "purifier-squad"):
		return "all" if _squad_near_objective(state, target_squad) else "ones"
	if fury_of_titan_active(state, squad) and not EffectDescriptorEngine.is_authoritative("brotherhood-wound-reroll"):
		return "ones"
	return "none"

static func free_damage_reroll(state: Dictionary, model: int, target_squad: int, melee: bool) -> bool:
	if not enabled(state) or not melee or not state.get("units", {}).has(model):
		return false
	if _unit_slug(state.units[model]) == "grand-master-in-nemesis-dreadknight":
		return _squad_has_keyword(state, target_squad, "MONSTER") or _squad_has_keyword(state, target_squad, "VEHICLE")
	return false

static func melee_attack_bonus(state: Dictionary, model: int, weapon: Variant) -> int:
	if not enabled(state) or not state.get("units", {}).has(model):
		return 0
	var slug := _unit_slug(state.units[model])
	if slug == "grand-master":
		var mot: Variant = state.grey_knights.get("might_of_titan_active", {}).get(model, {})
		if mot is Dictionary and int(mot.get("turn", -1)) == int(state.get("turn", -2)) and str(state.get("phase", "")) == "fight":
			return 3
	if slug == "brotherhood-champion":
		var wname := str(weapon.get("name", "")) if weapon is Dictionary else str(weapon)
		if wname.to_lower().begins_with("nemesis force weapon"):
			return int(state.grey_knights.get("exemplar_character_kills", {}).get(model, 0))
	var squad := int(state.units[model].get("squad", -1))
	if _squad_has_enhancement(state, squad, "sanctic-reaper"):
		return 3
	return 0

static func weapon_adjustments(state: Dictionary, model: int, melee: bool, profile: Dictionary) -> void:
	if not enabled(state) or not state.get("units", {}).has(model):
		return
	var unit: Dictionary = state.units[model]
	var squad := int(unit.get("squad", -1))
	if not melee and _unit_slug(unit) == "nemesis-dreadknight":
		if not profile.has("keywords"):
			profile.keywords = {}
		profile.keywords["assault"] = true
	if not melee and str(profile.get("name", "")).to_lower().begins_with("purifying flame") and squad >= 0 and _squad_is_attached_character(state, squad, "castellan-crowe"):
		profile.attacks = RandomStat.add_bonus(profile.attacks, 1)

static func apply_weapon_bonuses(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool, profile: Dictionary) -> void:
	if not enabled(state):
		return
	var kw: Dictionary = profile.get("keywords", {})
	if not profile.has("keywords"):
		profile.keywords = kw
	if not melee and _stratagem_active_on_squad(state, "purgation-pattern", squad):
		kw["sustained-hits"] = maxi(1, int(kw.get("sustained-hits", 0)))
	if melee and _stratagem_active_on_squad(state, "truesilver-channelling", squad) and bool(kw.get("psychic", false)):
		kw["devastating-wounds"] = true
	if melee and _squad_is_attached_character(state, squad, "brother-captain"):
		kw["lethal-hits"] = true
	if melee and _squad_has_slug(state, squad, "brotherhood-terminator-squad"):
		if not _squad_has_keyword(state, target_squad, "MONSTER") and not _squad_has_keyword(state, target_squad, "VEHICLE"):
			profile.ap = int(profile.get("ap", 0)) - 1
	if melee and state.get("units", {}).has(model):
		var unit: Dictionary = state.units[model]
		if _unit_slug(unit) == "paladin-squad" and bool(state.get("squads", {}).get(squad, {}).get("charged", false)):
			profile.damage = RandomStat.add_bonus(profile.damage, 1)
		if _unit_slug(unit) == "grand-master":
			var mot: Variant = state.grey_knights.get("might_of_titan_active", {}).get(model, {})
			if mot is Dictionary and int(mot.get("turn", -1)) == int(state.get("turn", -2)) and str(state.get("phase", "")) == "fight":
				profile.strength = int(profile.get("strength", 0)) + 3
	if not melee and _squad_has_enhancement(state, squad, "boons-of-deimos"):
		profile["strength"] = int(profile.get("strength", 0)) + 2
	if not melee and _squad_has_enhancement(state, squad, "the-sixty-sixth-seal"):
		profile["ap"] = int(profile.get("ap", 0)) - 1
	if melee and _squad_has_enhancement(state, squad, "grimoire-of-conjunctions"):
		profile["strength"] = int(profile.get("strength", 0)) + 4
	if _squad_has_keyword(state, squad, "GREY KNIGHTS"):
		var ff: Variant = state.grey_knights.get("fire_focus_marked", {}).get(target_squad, {})
		if ff is Dictionary and int(ff.get("turn", -1)) == int(state.get("turn", -2)):
			var disembarked := int(state.get("squads", {}).get(squad, {}).get("disembarked_turn", -1))
			if disembarked == int(state.get("turn", -2)) or int(state.get("squads", {}).get(squad, {}).get("disembarked_from_transport", -1)) >= 0:
				profile.ap = int(profile.get("ap", 0)) - 1

static func end_command(state: Dictionary) -> void:
	if not enabled(state):
		return
	var active := int(state.get("active", -1))
	var current_turn := int(state.get("turn", 0))
	var pinned: Dictionary = state.grey_knights.get("righteous_persecution_pinned", {})
	for k: Variant in pinned.keys():
		if int(pinned[k].get("owner", -2)) == active and int(pinned[k].get("turn", 0)) < current_turn:
			pinned.erase(k)
	var bless: Dictionary = state.grey_knights.get("blessing_of_the_omnissiah_active", {})
	for k: Variant in bless.keys():
		if int(bless[k].get("owner", -2)) == active and int(bless[k].get("turn", 0)) < current_turn:
			bless.erase(k)

static func end_turn(state: Dictionary) -> void:
	if not enabled(state):
		return
	var current_turn := int(state.get("turn", 0))
	for strat_id: Variant in state.grey_knights.get("active_stratagems", {}):
		var sb: Dictionary = state.grey_knights.active_stratagems[strat_id]
		for sq: Variant in sb.keys():
			if int(sb[sq].get("turn", -1)) <= current_turn:
				sb.erase(sq)
	for key: String in ["deep_strike_setup", "fire_focus_marked", "guidance_of_the_ancients_marked", "might_of_titan_active", "personal_teleporters_moved"]:
		var bucket: Dictionary = state.grey_knights.get(key, {})
		for k: Variant in bucket.keys():
			var val: Variant = bucket[k]
			var t := int(val.get("turn", -1)) if val is Dictionary else int(val)
			if t <= current_turn:
				bucket.erase(k)
	var goi: Dictionary = state.grey_knights.get("gate_of_infinity_reserves", {})
	for k: Variant in goi.keys():
		if int(goi[k]) < current_turn:
			goi.erase(k)
