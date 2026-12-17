extends RefCounted
## Genestealer Cults App v1.1 (000000053) faction rules, Cult Ambush (000008501),
## Host of Ascension detachment (000000884), Enhancements, Stratagems, and datasheet helpers.

const Capabilities = preload("res://scripts/edition_11/capabilities.gd")
const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const Objectives = preload("res://scripts/edition_11/objectives.gd")
const RandomStat = preload("res://scripts/edition_11/random_characteristic.gd")
const EffectDescriptorEngine = preload("res://scripts/edition_11/effect_descriptor_engine.gd")

const DatasheetAbilities = preload("res://scripts/edition_11/genestealer_cults_unit_abilities.gd")
const DetachmentStateScript = preload("res://scripts/edition_11/detachment_state.gd")

const ID := "genestealer-cults-11e-host-of-ascension-v1"
const DETACHMENT_ID := "host-of-ascension"
const DEFINITION_PREFIX := "40kdc:11e:genestealer-cults:"
const FACTION_NAME := "Genestealer Cults"
const CULT_AMBUSH_ABILITY_ID := "000008501"
const SUPPORT_ABILITY_ID := "000010857"
const CULT_AMBUSH_MARKER_RADIUS_INCHES := 32.0 / 50.8

const RESURGENCE_POINTS_BY_SIZE := {
	"incursion": 6,
	"strike_force": 10,
	"onslaught": 14,
	"training": 6,
}

const RESURGENCE_COSTS := {
	"aberrants": {5: 4, 10: 8},
	"acolyte-hybrids-with-autopistols": {5: 2, 10: 4},
	"acolyte-hybrids-with-hand-flamers": {5: 2, 10: 4},
	"hybrid-metamorphs": {5: 2, 10: 4},
	"atalan-jackals": {5: 2, 9: 6, 10: 6},
	"neophyte-hybrids": {10: 3, 20: 6},
	"purestrain-genestealers": {5: 2, 10: 6},
}

const DETACHMENTS := {
	"host-of-ascension": {
		"id": "host-of-ascension",
		"source_id": "000000884",
		"name": "Host of Ascension",
		"dp": 3,
		"force_dispositions": ["take-and-hold", "reconnaissance"],
		"ability_id": "000009066",
		"ability_name": "A Perfect Ambush",
		"supported": true,
	},
	"xenocreed-congregation": {
		"id": "xenocreed-congregation",
		"source_id": "000000885",
		"name": "Xenocreed Congregation",
		"dp": 2,
		"force_dispositions": ["priority-assets"],
		"ability_id": "000009070",
		"ability_name": "Unquestioning Fanaticism",
		"supported": true,
	},
	"biosanctic-broodsurge": {
		"id": "biosanctic-broodsurge",
		"source_id": "000000886",
		"name": "Biosanctic Broodsurge",
		"dp": 2,
		"force_dispositions": ["take-and-hold"],
		"ability_id": "000009074",
		"ability_name": "Hypermorphic Fury",
		"supported": true,
	},
	"outlander-claw": {
		"id": "outlander-claw",
		"source_id": "000000887",
		"name": "Outlander Claw",
		"dp": 2,
		"force_dispositions": ["reconnaissance"],
		"ability_id": "000009078",
		"ability_name": "Rapid Takeover",
		"supported": true,
	},
	"brood-brother-auxilia": {
		"id": "brood-brother-auxilia",
		"source_id": "000000888",
		"name": "Brood Brother Auxilia",
		"dp": 2,
		"force_dispositions": ["take-and-hold"],
		"ability_id": "000009082",
		"ability_name": "Integrated Tactics",
		"supported": true,
	},
	"final-day": {
		"id": "final-day",
		"source_id": "000001002",
		"name": "Final Day",
		"dp": 2,
		"force_dispositions": ["purge-the-foe"],
		"ability_id": "000009826",
		"ability_name": "Psionic Parasitism",
		"supported": true,
	},
	"heroes-of-the-uprising": {
		"id": "heroes-of-the-uprising",
		"source_id": "000001188",
		"name": "Heroes of the Uprising",
		"dp": 1,
		"force_dispositions": ["disruption"],
		"ability_id": "000010899",
		"ability_name": "Killer Reputation",
		"supported": true,
	},
	"purestrain-broodswarm": {
		"id": "purestrain-broodswarm",
		"source_id": "000001189",
		"name": "Purestrain Broodswarm",
		"dp": 1,
		"force_dispositions": ["priority-assets"],
		"ability_id": "000010903",
		"ability_name": "Enemy Within",
		"supported": true,
	},
	"xenocult-masses": {
		"id": "xenocult-masses",
		"source_id": "000001190",
		"name": "Xenocult Masses",
		"dp": 1,
		"force_dispositions": ["reconnaissance"],
		"ability_id": "000010907",
		"ability_name": "Hordes of the Faithful",
		"supported": true,
	},
}

const ENHANCEMENTS := {
	"prowling-agitant": {
		"id": "prowling-agitant",
		"source_id": "000009067002",
		"name": "Prowling Agitant",
		"detachment": "host-of-ascension",
		"cost": 15,
	},
	"a-chink-in-their-armour": {
		"id": "a-chink-in-their-armour",
		"source_id": "000009067003",
		"name": "A Chink in Their Armour",
		"detachment": "host-of-ascension",
		"cost": 20,
	},
	"our-time-is-nigh": {
		"id": "our-time-is-nigh",
		"source_id": "000009067004",
		"name": "Our Time Is Nigh",
		"detachment": "host-of-ascension",
		"cost": 20,
	},
	"assassination-edict": {
		"id": "assassination-edict",
		"source_id": "000009067005",
		"name": "Assassination Edict",
		"detachment": "host-of-ascension",
		"cost": 15,
	},
	"predatory-instincts": {
		"id": "predatory-instincts",
		"source_id": "000009075002",
		"name": "Predatory Instincts",
		"detachment": "biosanctic-broodsurge",
		"cost": 20,
	},
	"biomorph-adaptation": {
		"id": "biomorph-adaptation",
		"source_id": "000009075003",
		"name": "Biomorph Adaptation",
		"detachment": "biosanctic-broodsurge",
		"cost": 25,
	},
	"mutagenic-regeneration": {
		"id": "mutagenic-regeneration",
		"source_id": "000009075004",
		"name": "Mutagenic Regeneration",
		"detachment": "biosanctic-broodsurge",
		"cost": 10,
	},
	"alien-majesty": {
		"id": "alien-majesty",
		"source_id": "000009075005",
		"name": "Alien Majesty",
		"detachment": "biosanctic-broodsurge",
		"cost": 15,
	},
	"gene-sires-reliquant": {
		"id": "gene-sires-reliquant",
		"source_id": "000009071002",
		"name": "Gene-sire’s Reliquant",
		"detachment": "xenocreed-congregation",
		"cost": 5,
		"allowed_slugs": ["magus", "primus", "acolyte-iconward"],
	},
	"denunciator-of-tyrants": {
		"id": "denunciator-of-tyrants",
		"source_id": "000009071003",
		"name": "Denunciator of Tyrants",
		"detachment": "xenocreed-congregation",
		"cost": 25,
		"allowed_slugs": ["magus", "primus", "acolyte-iconward"],
	},
	"deeds-that-speak-to-the-masses": {
		"id": "deeds-that-speak-to-the-masses",
		"source_id": "000009071004",
		"name": "Deeds That Speak to the Masses",
		"detachment": "xenocreed-congregation",
		"cost": 25,
		"allowed_slugs": ["magus", "primus", "acolyte-iconward"],
	},
	"incendiary-inspiration": {
		"id": "incendiary-inspiration",
		"source_id": "000009071005",
		"name": "Incendiary Inspiration",
		"detachment": "xenocreed-congregation",
		"cost": 15,
		"allowed_slugs": ["magus", "primus", "acolyte-iconward"],
	},
	"serpentine-tactics": {
		"id": "serpentine-tactics",
		"source_id": "000009079002",
		"name": "Serpentine Tactics",
		"detachment": "outlander-claw",
		"cost": 10,
		"allowed_slugs": ["jackal-alphus"],
	},
	"cartographic-data-leech": {
		"id": "cartographic-data-leech",
		"source_id": "000009079003",
		"name": "Cartographic Data-leech",
		"detachment": "outlander-claw",
		"cost": 10,
		"allowed_slugs": ENHANCEMENT_ELIGIBLE_SLUGS,
	},
	"starfall-shells": {
		"id": "starfall-shells",
		"source_id": "000009079004",
		"name": "Starfall Shells",
		"detachment": "outlander-claw",
		"cost": 10,
		"allowed_slugs": ["jackal-alphus"],
	},
	"assault-commando": {
		"id": "assault-commando",
		"source_id": "000009079005",
		"name": "Assault Commando",
		"detachment": "outlander-claw",
		"cost": 15,
		"allowed_slugs": ENHANCEMENT_ELIGIBLE_SLUGS,
	},
	"martial-espionage": {
		"id": "martial-espionage",
		"source_id": "000009084002",
		"name": "Martial Espionage",
		"detachment": "brood-brother-auxilia",
		"cost": 25,
		"allowed_slugs": ENHANCEMENT_ELIGIBLE_SLUGS,
	},
	"adaptive-reprisal": {
		"id": "adaptive-reprisal",
		"source_id": "000009084003",
		"name": "Adaptive Reprisal",
		"detachment": "brood-brother-auxilia",
		"cost": 15,
		"allowed_slugs": ENHANCEMENT_ELIGIBLE_SLUGS,
	},
	"the-hero-returned": {
		"id": "the-hero-returned",
		"source_id": "000009084004",
		"name": "The Hero Returned",
		"detachment": "brood-brother-auxilia",
		"cost": 20,
		"allowed_slugs": ENHANCEMENT_ELIGIBLE_SLUGS,
	},
	"firepoint-commander": {
		"id": "firepoint-commander",
		"source_id": "000009084005",
		"name": "Firepoint Commander",
		"detachment": "brood-brother-auxilia",
		"cost": 10,
		"allowed_slugs": ENHANCEMENT_ELIGIBLE_SLUGS,
	},
	"enraptured-damnation": {
		"id": "enraptured-damnation",
		"source_id": "000009827003",
		"name": "Enraptured Damnation",
		"detachment": "final-day",
		"cost": 10,
		"allowed_slugs": ENHANCEMENT_ELIGIBLE_SLUGS,
	},
	"inhuman-integration": {
		"id": "inhuman-integration",
		"source_id": "000009827005",
		"name": "Inhuman Integration",
		"detachment": "final-day",
		"cost": 20,
		"allowed_slugs": ENHANCEMENT_ELIGIBLE_SLUGS,
	},
	"gene-tailored-toxins": {
		"id": "gene-tailored-toxins",
		"source_id": "000010900002",
		"name": "Gene-Tailored Toxins",
		"detachment": "heroes-of-the-uprising",
		"cost": 35,
		"allowed_slugs": ["locus", "sanctus"],
	},
	"contraband-munitions": {
		"id": "contraband-munitions",
		"source_id": "000010900003",
		"name": "Contraband Munitions",
		"detachment": "heroes-of-the-uprising",
		"cost": 20,
		"allowed_slugs": ["kelermorph", "reductus-saboteur"],
	},
	"mark-of-the-star-children": {
		"id": "mark-of-the-star-children",
		"source_id": "000010904002",
		"name": "Mark of the Star Children",
		"detachment": "purestrain-broodswarm",
		"cost": 30,
		"allowed_slugs": ["purestrain-genestealers"],
	},
	"talons-of-the-sire": {
		"id": "talons-of-the-sire",
		"source_id": "000010904003",
		"name": "Talons of the Sire",
		"detachment": "purestrain-broodswarm",
		"cost": 15,
		"allowed_slugs": ["patriarch"],
	},
	"inspired-to-greatness": {
		"id": "inspired-to-greatness",
		"source_id": "000010908002",
		"name": "Inspired to Greatness",
		"detachment": "xenocult-masses",
		"cost": 15,
		"allowed_slugs": ["magus", "primus"],
	},
	"devious-disguises": {
		"id": "devious-disguises",
		"source_id": "000010908003",
		"name": "Devious Disguises",
		"detachment": "xenocult-masses",
		"cost": 15,
		"allowed_slugs": ["neophyte-hybrids"],
	},
}

const ENHANCEMENT_ELIGIBLE_SLUGS := [
	"patriarch",
	"magus",
	"primus",
	"acolyte-iconward",
	"abominant",
	"jackal-alphus",
	"clamavus",
	"locus",
	"sanctus",
	"kelermorph",
	"nexos",
	"biophagus",
	"reductus-saboteur",
	"benefictus",
]

const SUPPORTED_DETACHMENT_CAPABILITIES := [
	"host-of-ascension", "xenocreed-congregation", "biosanctic-broodsurge",
	"outlander-claw", "brood-brother-auxilia", "final-day", "heroes-of-the-uprising",
	"purestrain-broodswarm", "xenocult-masses",
]

const STRATAGEMS := {
	"coordinated-trap": {
		"id": "coordinated-trap",
		"source_id": "000009068002",
		"name": "COORDINATED TRAP",
		"detachment": "host-of-ascension",
		"cp": 2,
		"turn": "either",
		"phase": "shooting_or_fight",
		"type": "Battle Tactic",
	},
	"primed-and-readied": {
		"id": "primed-and-readied",
		"source_id": "000009068003",
		"name": "PRIMED AND READIED",
		"detachment": "host-of-ascension",
		"cp": 2,
		"turn": "either",
		"phase": "shooting_or_fight",
		"type": "Battle Tactic",
	},
	"tunnel-crawlers": {
		"id": "tunnel-crawlers",
		"source_id": "000009068004",
		"name": "TUNNEL CRAWLERS",
		"detachment": "host-of-ascension",
		"cp": 1,
		"turn": "own",
		"phase": "movement",
		"type": "Strategic Ploy",
	},
	"lying-in-wait": {
		"id": "lying-in-wait",
		"source_id": "000009068005",
		"name": "LYING IN WAIT",
		"detachment": "host-of-ascension",
		"cp": 1,
		"turn": "opponent",
		"phase": "movement",
		"type": "Strategic Ploy",
	},
	"return-to-the-shadows": {
		"id": "return-to-the-shadows",
		"source_id": "000009068006",
		"name": "RETURN TO THE SHADOWS",
		"detachment": "host-of-ascension",
		"cp": 1,
		"turn": "opponent",
		"phase": "fight",
		"type": "Strategic Ploy",
	},
	"a-deadly-snare": {
		"id": "a-deadly-snare",
		"source_id": "000009068007",
		"name": "A DEADLY SNARE",
		"detachment": "host-of-ascension",
		"cp": 1,
		"turn": "opponent",
		"phase": "charge",
		"type": "Strategic Ploy",
	},
	"stimulated-bio-surge": {
		"id": "stimulated-bio-surge",
		"source_id": "000009076006",
		"name": "STIMULATED BIO-SURGE",
		"detachment": "biosanctic-broodsurge",
		"cp": 1,
		"turn": "own",
		"phase": "charge",
		"type": "Battle Tactic",
	},
	"hyper-metabolic-vigour": {
		"id": "hyper-metabolic-vigour",
		"source_id": "000009076005",
		"name": "HYPER-METABOLIC VIGOUR",
		"detachment": "biosanctic-broodsurge",
		"cp": 1,
		"turn": "either",
		"phase": "fight",
		"type": "Strategic Ploy",
	},
	"gene-twisted-muscle": {
		"id": "gene-twisted-muscle",
		"source_id": "000009076004",
		"name": "GENE-TWISTED MUSCLE",
		"detachment": "biosanctic-broodsurge",
		"cp": 1,
		"turn": "either",
		"phase": "fight",
		"type": "Battle Tactic",
	},
	"saintly-paroxysm": {
		"id": "saintly-paroxysm",
		"source_id": "000009076003",
		"name": "SAINTLY PAROXYSM",
		"detachment": "biosanctic-broodsurge",
		"cp": 1,
		"turn": "either",
		"phase": "fight",
		"type": "Epic Deed",
	},
	"bio-horror-revelation": {
		"id": "bio-horror-revelation",
		"source_id": "000009076007",
		"name": "BIO-HORROR REVELATION",
		"detachment": "biosanctic-broodsurge",
		"cp": 1,
		"turn": "opponent",
		"phase": "shooting",
		"type": "Strategic Ploy",
	},
	"evasive-vanguard": {
		"id": "evasive-vanguard",
		"source_id": "000009076002",
		"name": "EVASIVE VANGUARD",
		"detachment": "biosanctic-broodsurge",
		"cp": 1,
		"turn": "either",
		"phase": "any",
		"type": "Strategic Ploy",
	},
	"frenzied-devotion": {
		"id": "frenzied-devotion",
		"source_id": "000009072003",
		"name": "FRENZIED DEVOTION",
		"detachment": "xenocreed-congregation",
		"cp": 1,
		"turn": "either",
		"phase": "fight",
	},
	"vengeance-for-the-martyr": {
		"id": "vengeance-for-the-martyr",
		"source_id": "000009072002",
		"name": "VENGEANCE FOR THE MARTYR!",
		"detachment": "xenocreed-congregation",
		"cp": 1,
		"turn": "either",
		"phase": "shooting",
	},
	"tireless-fervour": {
		"id": "tireless-fervour",
		"source_id": "000009072004",
		"name": "TIRELESS FERVOUR",
		"detachment": "xenocreed-congregation",
		"cp": 1,
		"turn": "own",
		"phase": "charge",
	},
	"the-downtrodden-rise": {
		"id": "the-downtrodden-rise",
		"source_id": "000009072006",
		"name": "THE DOWNTRODDEN RISE",
		"detachment": "xenocreed-congregation",
		"cp": 2,
		"turn": "opponent",
		"phase": "movement",
	},
	"the-path-of-anguish": {
		"id": "the-path-of-anguish",
		"source_id": "000009072007",
		"name": "THE PATH OF ANGUISH",
		"detachment": "xenocreed-congregation",
		"cp": 1,
		"turn": "opponent",
		"phase": "shooting",
	},
	"transcendent-celerity": {
		"id": "transcendent-celerity",
		"source_id": "000009072005",
		"name": "TRANSCENDENT CELERITY",
		"detachment": "xenocreed-congregation",
		"cp": 1,
		"turn": "own",
		"phase": "shooting",
	},
	"deft-manoeuvring": {
		"id": "deft-manoeuvring",
		"source_id": "000009080006",
		"name": "DEFT MANOEUVRING",
		"detachment": "outlander-claw",
		"cp": 1,
		"turn": "opponent",
		"phase": "shooting",
	},
	"close-range-shoot-out": {
		"id": "close-range-shoot-out",
		"source_id": "000009080004",
		"name": "CLOSE-RANGE SHOOT-OUT",
		"detachment": "outlander-claw",
		"cp": 1,
		"turn": "own",
		"phase": "shooting",
	},
	"devoted-crew": {
		"id": "devoted-crew",
		"source_id": "000009080003",
		"name": "DEVOTED CREW",
		"detachment": "outlander-claw",
		"cp": 1,
		"turn": "either",
		"phase": "shooting",
	},
	"rapid-feint": {
		"id": "rapid-feint",
		"source_id": "000009080005",
		"name": "RAPID FEINT",
		"detachment": "outlander-claw",
		"cp": 1,
		"turn": "opponent",
		"phase": "movement",
	},
	"along-shadowed-trails": {
		"id": "along-shadowed-trails",
		"source_id": "000009080002",
		"name": "ALONG SHADOWED TRAILS",
		"detachment": "outlander-claw",
		"cp": 1,
		"turn": "either",
		"phase": "any",
	},
	"encircling-the-prey": {
		"id": "encircling-the-prey",
		"source_id": "000009080007",
		"name": "ENCIRCLING THE PREY",
		"detachment": "outlander-claw",
		"cp": 1,
		"turn": "opponent",
		"phase": "fight",
	},
	"symbiotic-destruction": {
		"id": "symbiotic-destruction",
		"source_id": "000009085006",
		"name": "SYMBIOTIC DESTRUCTION",
		"detachment": "brood-brother-auxilia",
		"cp": 1,
		"turn": "own",
		"phase": "shooting",
	},
	"a-dark-network": {
		"id": "a-dark-network",
		"source_id": "000009085007",
		"name": "A DARK NETWORK",
		"detachment": "brood-brother-auxilia",
		"cp": 1,
		"turn": "opponent",
		"phase": "movement",
	},
	"divine-imperative": {
		"id": "divine-imperative",
		"source_id": "000009828005",
		"name": "DIVINE IMPERATIVE",
		"detachment": "final-day",
		"cp": 1,
		"turn": "own",
		"phase": "charge",
	},
	"hyperferocity": {
		"id": "hyperferocity",
		"source_id": "000009828002",
		"name": "HYPERFEROCITY",
		"detachment": "final-day",
		"cp": 1,
		"turn": "either",
		"phase": "fight",
	},
	"resistance-tunnels": {
		"id": "resistance-tunnels",
		"source_id": "000009828007",
		"name": "RESISTANCE TUNNELS",
		"detachment": "final-day",
		"cp": 1,
		"turn": "opponent",
		"phase": "fight",
	},
	"living-up-to-legend": {
		"id": "living-up-to-legend",
		"source_id": "000010901002",
		"name": "LIVING UP TO LEGEND",
		"detachment": "heroes-of-the-uprising",
		"cp": 1,
		"turn": "either",
		"phase": "shooting",
	},
	"surging-broodworship": {
		"id": "surging-broodworship",
		"source_id": "000010901003",
		"name": "SURGING BROODWORSHIP",
		"detachment": "heroes-of-the-uprising",
		"cp": 1,
		"turn": "either",
		"phase": "shooting",
	},
	"loyal-to-the-end": {
		"id": "loyal-to-the-end",
		"source_id": "000010901004",
		"name": "LOYAL TO THE END",
		"detachment": "heroes-of-the-uprising",
		"cp": 1,
		"turn": "either",
		"phase": "fight",
	},
	"lurk-and-strike": {
		"id": "lurk-and-strike",
		"source_id": "000010905002",
		"name": "LURK AND STRIKE",
		"detachment": "purestrain-broodswarm",
		"cp": 1,
		"turn": "own",
		"phase": "movement",
	},
	"inhuman-reactions": {
		"id": "inhuman-reactions",
		"source_id": "000010905004",
		"name": "INHUMAN REACTIONS",
		"detachment": "purestrain-broodswarm",
		"cp": 1,
		"turn": "opponent",
		"phase": "movement",
	},
	"crawling-horror": {
		"id": "crawling-horror",
		"source_id": "000010905003",
		"name": "CRAWLING HORROR",
		"detachment": "purestrain-broodswarm",
		"cp": 1,
		"turn": "opponent",
		"phase": "movement",
	},
	"slunk-from-the-underbelly": {
		"id": "slunk-from-the-underbelly",
		"source_id": "000010909004",
		"name": "SLUNK FROM THE UNDERBELLY",
		"detachment": "xenocult-masses",
		"cp": 1,
		"turn": "opponent",
		"phase": "shooting",
	},
	"eyes-of-the-cult": {
		"id": "eyes-of-the-cult",
		"source_id": "000010909002",
		"name": "EYES OF THE CULT",
		"detachment": "xenocult-masses",
		"cp": 1,
		"turn": "own",
		"phase": "shooting",
	},
	"fanatical-hail": {
		"id": "fanatical-hail",
		"source_id": "000010909003",
		"name": "FANATICAL HAIL",
		"detachment": "xenocult-masses",
		"cp": 1,
		"turn": "own",
		"phase": "shooting",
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

static func is_genestealer_cults_model(unit: Dictionary) -> bool:
	if str(unit.get("definition_id", "")).begins_with(DEFINITION_PREFIX):
		return true
	return "GENESTEALER CULTS" in _normalized_keywords(unit)

static func is_genestealer_cults_player(state: Dictionary, owner: int) -> bool:
	for squad_key: Variant in state.get("squads", {}):
		var squad: Dictionary = state.squads[squad_key]
		if int(squad.get("owner", -1)) != owner:
			continue
		if str(squad.get("definition_id", "")).begins_with(DEFINITION_PREFIX):
			return true
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("owner", -1)) == owner and is_genestealer_cults_model(unit):
			return true
	return false

static func enabled(state: Dictionary) -> bool:
	return str(state.get("genestealer_cults", {}).get("implementation", "")) == ID

static func detachment_for(state: Dictionary, owner: int) -> String:
	if not enabled(state):
		return ""
	var owners: Array = state.genestealer_cults.get("owners", [])
	var is_owner := false
	for entry_owner: Variant in owners:
		if int(entry_owner) == owner:
			is_owner = true
			break
	if not is_owner:
		return ""
	var detachments: Dictionary = state.genestealer_cults.get("detachments", {})
	if detachments.has(owner):
		return str(detachments[owner])
	if detachments.has(str(owner)):
		return str(detachments[str(owner)])
	return str(state.genestealer_cults.get("detachment", DETACHMENT_ID))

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
	var rec: Dictionary = ENHANCEMENTS[enhancement_id]
	var allowed: Variant = rec.get("allowed_slugs", ENHANCEMENT_ELIGIBLE_SLUGS)
	if allowed is Array and slug not in allowed:
		return false
	var upper_kw: Array[String] = []
	for keyword: Variant in keywords:
		upper_kw.append(str(keyword).replace("’", "'").strip_edges().to_upper())
	if "EPIC HERO" in upper_kw:
		return false
	if allowed is Array and ("purestrain-genestealers" in allowed or "neophyte-hybrids" in allowed):
		return true
	return "CHARACTER" in upper_kw and "GENESTEALER CULTS" in upper_kw

static func starting_resurgence_points(battle_size: String = "", points_limit: int = 1000) -> int:
	var key := battle_size.strip_edges().to_lower()
	if RESURGENCE_POINTS_BY_SIZE.has(key):
		return int(RESURGENCE_POINTS_BY_SIZE[key])
	if points_limit <= 1000:
		return int(RESURGENCE_POINTS_BY_SIZE["incursion"])
	if points_limit <= 2000:
		return int(RESURGENCE_POINTS_BY_SIZE["strike_force"])
	return int(RESURGENCE_POINTS_BY_SIZE["onslaught"])

static func resurgence_cost(slug: String, starting_strength: int) -> int:
	var costs: Dictionary = RESURGENCE_COSTS.get(slug, {})
	if costs.is_empty():
		return -1
	if costs.has(starting_strength):
		return int(costs[starting_strength])
	for size_key: Variant in costs:
		if int(size_key) >= starting_strength:
			return int(costs[size_key])
	return -1

static func mustering_errors(faction: String, _detachment_id: String, _category: String, _entries: Array, _warlord_slug: String = "") -> Array[String]:
	var errors: Array[String] = []
	if faction != FACTION_NAME:
		return errors
	return errors

static func enable(state: Dictionary, detachment: Variant = DETACHMENT_ID) -> void:
	var requested: Dictionary = detachment.duplicate(true) if detachment is Dictionary else {}
	var legacy_detachment := str(detachment) if not detachment is Dictionary else DETACHMENT_ID
	var owners: Array[int] = []
	var detachments: Dictionary = {}
	var resurgence: Dictionary = {}
	var battle_size := str(state.get("battle_size", ""))
	var points_limit := int(state.get("points_limit", 1000))
	var base_resurgence := starting_resurgence_points(battle_size, points_limit)
	for owner: int in [1, 2]:
		if not is_genestealer_cults_player(state, owner):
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
		resurgence[owner] = base_resurgence
	var selected_values: Array[String] = []
	for owner_key: int in owners:
		for sel_id: String in DetachmentStateScript.owner_detachments(state, owner_key, detachments.get(owner_key, null)):
			if sel_id not in selected_values:
				selected_values.append(sel_id)
	for selected: Variant in detachments.values():
		if str(selected) not in selected_values:
			selected_values.append(str(selected))
	var common_detachment := str(selected_values[0]) if selected_values.size() == 1 else ""
	state.genestealer_cults = {
		"implementation": ID,
		"owners": owners,
		"detachment": common_detachment,
		"detachments": detachments,
		"resurgence_points": resurgence,
		"cult_ambush_markers": [],
		"cult_ambush_pool": [],
		"pending_cult_ambush": {},
		"next_marker_id": 1,
		"next_replacement_squad_id": 9000,
		"next_replacement_unit_id": 90000,
		"reinforcements_buffed": {},
		"active_stratagems": {},
		"stratagem_uses": {},
		"crossfire_marked": {},
		"survey_augur_marked": {},
		"fire_support_marked": {},
		"priority_target_marked": {},
		"sanctus_prey": {},
		"biological_warfare_used": {},
		"biological_warfare_active": {},
		"alchemicus_familiar_used": {},
		"alchemicus_familiar_active": {},
		"our_time_is_nigh_used": {},
		"our_time_is_nigh_active": {},
		"nexos_discount_round": {},
		"summon_the_cult_used": {},
		"cult_icon_used": {},
		"spiritual_leader_used": {},
		"psionic_shield_used": {},
		"psionic_shield_active": {},
	}
	Capabilities.admit(state, "cult-ambush", ID)
	for selected: String in selected_values:
		if SUPPORTED_DETACHMENT_CAPABILITIES.has(selected):
			Capabilities.admit(state, selected, str(DETACHMENTS[selected].get("source_id", ID)))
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

static func _squad_owner(state: Dictionary, squad: int) -> int:
	if state.get("squads", {}).has(squad):
		return int(state.squads[squad].get("owner", -1))
	return -1

# ---------------------------------------------------------------------------
# Secondary detachments (Track B)
# ---------------------------------------------------------------------------

static func unquestioning_fanaticism_applies(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not has_detachment(state, _squad_owner(state, squad), "xenocreed-congregation"):
		return false
	if not (_squad_has_keyword(state, squad, "ACOLYTE HYBRIDS") or _squad_has_keyword(state, squad, "HYBRID METAMORPHS") or _squad_has_keyword(state, squad, "NEOPHYTE HYBRIDS")):
		return false
	return bool(state.get("squads", {}).get(squad, {}).get("attached", false))

static func rapid_takeover_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "outlander-claw") \
		and (_squad_has_keyword(state, squad, "MOUNTED") or _squad_has_keyword(state, squad, "VEHICLE"))

static func mark_overlapping_fire(state: Dictionary, enemy_squad: int) -> void:
	state.genestealer_cults["overlapping_fire"] = state.genestealer_cults.get("overlapping_fire", {})
	state.genestealer_cults.overlapping_fire[enemy_squad] = int(state.get("turn", 0))

static func overlapping_fire_applies(state: Dictionary, enemy_squad: int) -> bool:
	return int(state.get("genestealer_cults", {}).get("overlapping_fire", {}).get(enemy_squad, -1)) == int(state.get("turn", -2))

static func psionic_parasitism_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "final-day") \
		and _squad_has_keyword(state, squad, "GENESTEALER CULTS")

static func killer_reputation_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "heroes-of-the-uprising") \
		and (_squad_has_keyword(state, squad, "KELERMORPH") or _squad_has_keyword(state, squad, "LOCUS") \
			or _squad_has_keyword(state, squad, "REDUCTUS SABOTEUR") or _squad_has_keyword(state, squad, "SANCTUS"))

static func enemy_within_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "purestrain-broodswarm") \
		and _squad_has_keyword(state, squad, "PURESTRAIN GENESTEALERS")

static func hordes_of_the_faithful_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "xenocult-masses") \
		and _squad_has_keyword(state, squad, "NEOPHYTE HYBRIDS") \
		and bool(state.get("squads", {}).get(squad, {}).get("in_terrain", false))

static func heal_horde(state: Dictionary, squad: int, amount: int = 3) -> int:
	if not hordes_of_the_faithful_applies(state, squad):
		return 0
	for unit: Dictionary in _squad_units(state, squad, true):
		var max_wounds := int(unit.get("max_wounds", 1))
		if int(unit.get("wounds", 0)) < max_wounds:
			unit["wounds"] = mini(max_wounds, int(unit.get("wounds", 0)) + amount)
			return amount
	return 0

static func _stratagem_entry(state: Dictionary, strat_id: String, squad: int) -> Dictionary:
	var bucket: Dictionary = state.get("genestealer_cults", {}).get("active_stratagems", {}).get(strat_id, {})
	if bucket.has(squad):
		var v: Variant = bucket[squad]
		if v is Dictionary:
			return v
	return {}

static func _stratagem_active_on_squad(state: Dictionary, strat_id: String, squad: int) -> bool:
	var entry := _stratagem_entry(state, strat_id, squad)
	if entry.is_empty():
		return false
	if entry.has("phase") and str(entry.phase) != "" and str(entry.phase) != str(state.get("phase", "")):
		return false
	return int(entry.get("turn", -1)) == int(state.get("turn", -2))

## Cult Ambush (000008501) Resurgence points and Cult Ambush markers.
static func resurgence_points(state: Dictionary, owner: int) -> int:
	if not enabled(state):
		return 0
	var pool: Dictionary = state.genestealer_cults.get("resurgence_points", {})
	if pool.has(owner):
		return int(pool[owner])
	return int(pool.get(str(owner), 0))

static func _set_resurgence_points(state: Dictionary, owner: int, value: int) -> void:
	if not state.genestealer_cults.has("resurgence_points"):
		state.genestealer_cults.resurgence_points = {}
	state.genestealer_cults.resurgence_points[owner] = maxi(0, value)

static func _non_character_cult_ambush_info(state: Dictionary, squad: int) -> Dictionary:
	if not state.get("squads", {}).has(squad):
		return {}
	var models := _squad_units(state, squad, false)
	var non_chars: Array[Dictionary] = []
	for u: Dictionary in models:
		if "CHARACTER" in _normalized_keywords(u):
			continue
		non_chars.append(u)
	if non_chars.is_empty():
		return {}
	var slug := _unit_slug(non_chars[0])
	if not RESURGENCE_COSTS.has(slug):
		return {}
	for u: Dictionary in non_chars:
		if _unit_slug(u) != slug:
			return {}
	var strength := non_chars.size()
	var cost := resurgence_cost(slug, strength)
	if cost < 0:
		return {}
	return {"slug": slug, "starting_strength": strength, "cost": cost, "template_models": non_chars}

static func can_use_cult_ambush(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	var owner := _squad_owner(state, squad)
	if not is_genestealer_cults_player(state, owner):
		return false
	var info := _non_character_cult_ambush_info(state, squad)
	if info.is_empty():
		return false
	return resurgence_points(state, owner) >= int(info.cost)

static func place_cult_ambush_marker(state: Dictionary, owner: int, position: Vector2) -> Dictionary:
	if not enabled(state):
		return {"error": "Genestealer Cults rules are not enabled."}
	for uid: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[uid]
		if int(unit.get("owner", -1)) == owner or int(unit.get("wounds", 0)) <= 0:
			continue
		if not bool(unit.get("on_battlefield", true)):
			continue
		var upos: Vector2 = unit.get("position", Vector2.ZERO)
		var dist := position.distance_to(upos) - float(unit.get("radius", 0.0)) - CULT_AMBUSH_MARKER_RADIUS_INCHES
		if dist <= 8.0:
			return {"error": "Cult Ambush marker must be placed more than 8\" horizontally away from all enemy units."}
	var marker_id := int(state.genestealer_cults.get("next_marker_id", 1))
	state.genestealer_cults.next_marker_id = marker_id + 1
	var marker := {
		"id": marker_id,
		"owner": owner,
		"position": position,
		"radius": CULT_AMBUSH_MARKER_RADIUS_INCHES,
		"placed_turn": int(state.get("turn", 1)),
		"placed_active": int(state.get("active", owner)),
	}
	state.genestealer_cults.cult_ambush_markers.append(marker)
	return {"ok": true, "marker": marker}

static func spend_resurgence_for_destroyed_squad(state: Dictionary, squad: int, marker_position: Vector2 = Vector2.ZERO, attempt_marker: bool = true) -> Dictionary:
	if not enabled(state):
		return {"error": "Genestealer Cults rules are not enabled."}
	var owner := _squad_owner(state, squad)
	if not is_genestealer_cults_player(state, owner):
		return {"error": "Only Genestealer Cults units can use Cult Ambush."}
	var info := _non_character_cult_ambush_info(state, squad)
	if info.is_empty():
		return {"error": "This destroyed unit does not have a valid Cult Ambush Resurgence cost."}
	var cost := int(info.cost)
	var current_rp := resurgence_points(state, owner)
	if current_rp < cost:
		return {"error": "Insufficient Resurgence points (%d available, %d required)." % [current_rp, cost]}
	_set_resurgence_points(state, owner, current_rp - cost)

	var new_squad_id := int(state.genestealer_cults.get("next_replacement_squad_id", 9000))
	while state.get("squads", {}).has(new_squad_id):
		new_squad_id += 1
	state.genestealer_cults.next_replacement_squad_id = new_squad_id + 1

	var orig_squad: Dictionary = state.squads[squad]
	var new_squad := orig_squad.duplicate(true)
	new_squad.starting_strength = int(info.starting_strength)
	new_squad.definition_id = DEFINITION_PREFIX + str(info.slug)
	new_squad.in_reserves = true
	new_squad.in_cult_ambush = true
	new_squad.cult_ambush_source_squad = squad
	new_squad.moved = false
	new_squad.advanced = false
	new_squad.fell_back = false
	new_squad.shot = false
	new_squad.charged = false
	new_squad.fought = false
	state.squads[new_squad_id] = new_squad

	var new_model_ids: Array[int] = []
	var next_uid := int(state.genestealer_cults.get("next_replacement_unit_id", 90000))
	for template_unit: Dictionary in info.template_models:
		while state.get("units", {}).has(next_uid):
			next_uid += 1
		var u := template_unit.duplicate(true)
		u.squad = new_squad_id
		u.wounds = int(u.get("max_wounds", 1))
		u.on_battlefield = false
		u.in_reserves = true
		u.in_cult_ambush = true
		u.one_shot_weapons_used = {}
		state.units[next_uid] = u
		new_model_ids.append(next_uid)
		next_uid += 1
	state.genestealer_cults.next_replacement_unit_id = next_uid
	state.genestealer_cults.cult_ambush_pool.append(new_squad_id)

	var marker_result: Dictionary = {}
	if attempt_marker:
		marker_result = place_cult_ambush_marker(state, owner, marker_position)
	return {
		"ok": true,
		"spent_points": cost,
		"remaining_resurgence_points": resurgence_points(state, owner),
		"replacement_squad_id": new_squad_id,
		"replacement_model_ids": new_model_ids,
		"marker_placed": marker_result.get("ok", false),
		"marker": marker_result.get("marker", {}),
	}

static func handle_cult_ambush_destroyed(state: Dictionary, destroyed_models: Array[int]) -> Array[int]:
	if not enabled(state) or destroyed_models.is_empty():
		return []
	var candidate_squads: Dictionary = {}
	for model: int in destroyed_models:
		var u: Dictionary = state.get("units", {}).get(model, {})
		var sq := int(u.get("squad", -1))
		if sq >= 0:
			candidate_squads[sq] = true
	var newly_pending: Array[int] = []
	for sq: int in candidate_squads:
		var living := _squad_units(state, sq, true)
		if not living.is_empty():
			continue
		if can_use_cult_ambush(state, sq) and not state.genestealer_cults.pending_cult_ambush.has(sq):
			state.genestealer_cults.pending_cult_ambush[sq] = true
			newly_pending.append(sq)
	return newly_pending

static func prune_cult_ambush_markers_near_enemy(state: Dictionary) -> Array[Dictionary]:
	if not enabled(state):
		return []
	var kept: Array = []
	var removed: Array[Dictionary] = []
	for marker_raw: Variant in state.genestealer_cults.get("cult_ambush_markers", []):
		if not marker_raw is Dictionary:
			continue
		var marker: Dictionary = marker_raw
		var owner := int(marker.get("owner", -1))
		var mpos: Vector2 = marker.get("position", Vector2.ZERO)
		var mrad := float(marker.get("radius", CULT_AMBUSH_MARKER_RADIUS_INCHES))
		var triggered := false
		for uid: Variant in state.get("units", {}):
			var u: Dictionary = state.units[uid]
			if int(u.get("owner", -1)) == owner or int(u.get("wounds", 0)) <= 0:
				continue
			if not bool(u.get("on_battlefield", true)):
				continue
			if "AIRCRAFT" in _normalized_keywords(u):
				continue
			var dist := mpos.distance_to(u.get("position", Vector2.ZERO)) - float(u.get("radius", 0.0)) - mrad
			if dist <= 8.0:
				triggered = true
				break
		if triggered:
			removed.append(marker)
		else:
			kept.append(marker)
	state.genestealer_cults.cult_ambush_markers = kept
	return removed

static func relocate_marker_with_summon_the_cult(state: Dictionary, owner: int, marker_id: int, new_position: Vector2) -> Dictionary:
	if not enabled(state):
		return {"error": "Genestealer Cults rules are not enabled."}
	if bool(state.genestealer_cults.get("summon_the_cult_used", {}).get(owner, false)):
		return {"error": "Summon the Cult can only be used once per battle."}
	var has_iconward := false
	var within_12 := false
	for uid: Variant in state.get("units", {}):
		var u: Dictionary = state.units[uid]
		if int(u.get("owner", -1)) == owner and int(u.get("wounds", 0)) > 0 and bool(u.get("on_battlefield", true)) and _unit_slug(u) == "acolyte-iconward":
			has_iconward = true
			if new_position.distance_to(u.get("position", Vector2.ZERO)) <= 12.0 + float(u.get("radius", 0.0)) + CULT_AMBUSH_MARKER_RADIUS_INCHES:
				within_12 = true
	if not has_iconward or not within_12:
		return {"error": "Summon the Cult requires a living Acolyte Iconward on the battlefield within 12\" of the new marker position."}
	for uid: Variant in state.get("units", {}):
		var enemy: Dictionary = state.units[uid]
		if int(enemy.get("owner", -1)) == owner or int(enemy.get("wounds", 0)) <= 0 or not bool(enemy.get("on_battlefield", true)):
			continue
		if new_position.distance_to(enemy.get("position", Vector2.ZERO)) - float(enemy.get("radius", 0.0)) - CULT_AMBUSH_MARKER_RADIUS_INCHES <= 8.0:
			return {"error": "Relocated marker must remain more than 8\" horizontally away from all enemy units."}
	var markers: Array = state.genestealer_cults.get("cult_ambush_markers", [])
	for idx: int in range(markers.size()):
		var m: Dictionary = markers[idx]
		if int(m.get("id", -1)) == marker_id and int(m.get("owner", -1)) == owner:
			m.position = new_position
			state.genestealer_cults.summon_the_cult_used[owner] = true
			return {"ok": true, "marker": m}
	return {"error": "Cult Ambush marker %d not found." % marker_id}

static func cult_infiltration_move_marker(state: Dictionary, owner: int, marker_id: int, new_position: Vector2) -> Dictionary:
	if not enabled(state):
		return {"error": "Genestealer Cults rules are not enabled."}
	var has_nexos := false
	for uid: Variant in state.get("units", {}):
		var u: Dictionary = state.units[uid]
		if int(u.get("owner", -1)) == owner and int(u.get("wounds", 0)) > 0 and bool(u.get("on_battlefield", true)) and _unit_slug(u) == "nexos":
			has_nexos = true
			break
	if not has_nexos:
		return {"error": "Cult Infiltration requires a Nexos on the battlefield."}
	for m_raw: Variant in state.genestealer_cults.get("cult_ambush_markers", []):
		if not m_raw is Dictionary:
			continue
		var m: Dictionary = m_raw
		if int(m.get("id", -1)) == marker_id and int(m.get("owner", -1)) == owner:
			if m.get("position", Vector2.ZERO).distance_to(new_position) > 6.0 + 0.001:
				return {"error": "Cult Infiltration can move a Cult Ambush marker up to 6\"."}
			m.position = new_position
			return {"ok": true, "marker": m}
	return {"error": "Cult Ambush marker %d not found." % marker_id}

static func deploy_from_cult_ambush_marker(state: Dictionary, owner: int, marker_id: int, squad: int, model_positions: Dictionary, use_lying_in_wait: bool = false) -> Dictionary:
	if not enabled(state):
		return {"error": "Genestealer Cults rules are not enabled."}
	if not state.get("squads", {}).has(squad) or not bool(state.squads[squad].get("in_cult_ambush", false)):
		return {"error": "Selected unit is not in Cult Ambush."}
	var marker_index := -1
	var marker: Dictionary = {}
	var markers: Array = state.genestealer_cults.get("cult_ambush_markers", [])
	for idx: int in range(markers.size()):
		if int(markers[idx].get("id", -1)) == marker_id and int(markers[idx].get("owner", -1)) == owner:
			marker_index = idx
			marker = markers[idx]
			break
	if marker_index < 0:
		return {"error": "Cult Ambush marker %d is not on the battlefield." % marker_id}
	if use_lying_in_wait and not _squad_has_keyword(state, squad, "BATTLELINE"):
		return {"error": "Lying in Wait can only target a Genestealer Cults Battleline unit."}
	var mpos: Vector2 = marker.get("position", Vector2.ZERO)
	var mrad := float(marker.get("radius", CULT_AMBUSH_MARKER_RADIUS_INCHES))
	var model_ids := _squad_model_ids(state, squad, false)
	var any_base_contact := false
	for uid: int in model_ids:
		if not model_positions.has(uid):
			return {"error": "Missing deployment position for model %d." % uid}
		var pos: Vector2 = model_positions[uid]
		var u: Dictionary = state.units[uid]
		var urad := float(u.get("radius", 0.6))
		var edge_dist := pos.distance_to(mpos) - urad - mrad
		if edge_dist <= 0.05:
			any_base_contact = true
		var outer_edge_dist := pos.distance_to(mpos) + urad - mrad
		var max_range := 6.0 if use_lying_in_wait else 3.0
		if outer_edge_dist > max_range + 0.01:
			return {"error": "Cult Ambush ingress models must be wholly within %d\" of the Cult Ambush marker." % int(max_range)}
		if use_lying_in_wait:
			for enemy_id: Variant in state.get("units", {}):
				var enemy: Dictionary = state.units[enemy_id]
				if int(enemy.get("owner", -1)) == owner or int(enemy.get("wounds", 0)) <= 0 or not bool(enemy.get("on_battlefield", true)):
					continue
				if pos.distance_to(enemy.get("position", Vector2.ZERO)) - urad - float(enemy.get("radius", 0.0)) <= 1.0:
					return {"error": "Lying in Wait models cannot be set up within Engagement Range of enemy units."}
	if not use_lying_in_wait and not any_base_contact:
		return {"error": "At least one model must be set up in base contact with the Cult Ambush marker."}
	for uid: int in model_ids:
		state.units[uid].position = model_positions[uid]
		state.units[uid].on_battlefield = true
		state.units[uid].in_reserves = false
		state.units[uid].in_cult_ambush = false
	state.squads[squad].in_reserves = false
	state.squads[squad].in_cult_ambush = false
	markers.remove_at(marker_index)
	record_reinforcements_setup(state, squad)
	return {"ok": true, "squad": squad, "reinforcements_buff": reinforcements_buff_active(state, squad)}

static func rapid_ingress_allowed(state: Dictionary, squad: int) -> bool:
	if enabled(state) and bool(state.get("squads", {}).get(squad, {}).get("in_cult_ambush", false)):
		return false
	return true

static func cult_ambush_destroyed_at_round_three(state: Dictionary, squad: int) -> bool:
	if enabled(state) and bool(state.get("squads", {}).get(squad, {}).get("in_cult_ambush", false)):
		return false
	return true

static func record_reinforcements_setup(state: Dictionary, squad: int) -> void:
	if not enabled(state):
		return
	var owner := _squad_owner(state, squad)
	if not is_genestealer_cults_player(state, owner):
		return
	state.genestealer_cults.reinforcements_buffed[squad] = {
		"owner": owner,
		"turn": int(state.get("turn", 1)),
		"active": int(state.get("active", owner)),
	}

static func reinforcements_buff_active(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	var owner := _squad_owner(state, squad)
	if not has_detachment(state, owner, DETACHMENT_ID) and not has_enhancement(state, squad, "a-chink-in-their-armour"):
		return false
	return state.genestealer_cults.get("reinforcements_buffed", {}).has(squad)

static func scrambler_array_min_distance(state: Dictionary, attacker_owner: int, target_pos: Vector2, target_radius: float = 0.0) -> bool:
	if not enabled(state):
		return false
	for uid: Variant in state.get("units", {}):
		var u: Dictionary = state.units[uid]
		if int(u.get("owner", -1)) == attacker_owner or int(u.get("wounds", 0)) <= 0 or not bool(u.get("on_battlefield", true)):
			continue
		if _unit_slug(u) != "clamavus":
			continue
		var dist := target_pos.distance_to(u.get("position", Vector2.ZERO)) - float(u.get("radius", 0.0)) - target_radius
		if dist <= 12.0:
			return true
	return false

## Host of Ascension Stratagems (000009068002..007)
static func activate_stratagem(state: Dictionary, owner: int, strat_id: String, squad: int, secondary_squad: int = -1, target_enemy_squad: int = -1) -> Dictionary:
	if not enabled(state):
		return {"error": "Genestealer Cults rules are not enabled."}
	if not has_detachment(state, owner, DETACHMENT_ID) or not STRATAGEMS.has(strat_id):
		return {"error": "Unsupported Host of Ascension stratagem."}
	var strat: Dictionary = STRATAGEMS[strat_id]
	if _squad_owner(state, squad) != owner:
		return {"error": "Target unit must belong to the active Genestealer Cults player."}
	var entry := {
		"owner": owner,
		"turn": int(state.get("turn", 1)),
		"phase": str(state.get("phase", "")),
		"secondary_squad": secondary_squad,
		"target_enemy": target_enemy_squad,
	}
	if not state.genestealer_cults.active_stratagems.has(strat_id):
		state.genestealer_cults.active_stratagems[strat_id] = {}
	state.genestealer_cults.active_stratagems[strat_id][squad] = entry
	if strat_id == "coordinated-trap" and secondary_squad >= 0:
		state.genestealer_cults.active_stratagems[strat_id][secondary_squad] = entry.duplicate(true)
	if strat_id == "return-to-the-shadows":
		state.squads[squad].in_reserves = true
		for uid: int in _squad_model_ids(state, squad, true):
			state.units[uid].on_battlefield = false
			state.units[uid].in_reserves = true
	return {"ok": true, "stratagem": strat, "squad": squad}

static func can_charge_after_tunnel_crawlers(state: Dictionary, squad: int) -> bool:
	return not _stratagem_active_on_squad(state, "tunnel-crawlers", squad)

static func coordinated_trap_target_blocked(state: Dictionary, squad: int, target_squad: int) -> bool:
	if not enabled(state):
		return false
	var trap := _stratagem_entry(state, "coordinated-trap", squad)
	if trap.is_empty() or int(trap.get("turn", -1)) != int(state.get("turn", -2)):
		return false
	var locked_target := int(trap.get("target_enemy", -1))
	return locked_target >= 0 and target_squad != locked_target

static func blocks_snap_shooting(state: Dictionary, target_squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, target_squad, "sanctus")

static func stratagem_cp_discount(state: Dictionary, _owner: int, squad: int, rule: String) -> int:
	if not enabled(state):
		return 0
	if rule == "explosives" and _squad_has_slug(state, squad, "reductus-saboteur"):
		return 1
	if rule == "smokescreen":
		for unit: Dictionary in _squad_units(state, squad, true):
			if _unit_slug(unit) == "achilles-ridgerunners" and bool(unit.get("gsc_flare_launcher", false)):
				return 1
	if _squad_has_slug(state, squad, "nexos"):
		var round_num := int(state.get("round", state.get("turn", 1)))
		var owner := _squad_owner(state, squad)
		if int(state.genestealer_cults.get("nexos_discount_round", {}).get(owner, -1)) != round_num:
			return 1
	return 0

static func consume_stratagem_cp_discount(state: Dictionary, owner: int, squad: int, rule: String) -> void:
	if not enabled(state):
		return
	if rule == "explosives" and _squad_has_slug(state, squad, "reductus-saboteur"):
		return
	if rule == "smokescreen":
		for unit: Dictionary in _squad_units(state, squad, true):
			if _unit_slug(unit) == "achilles-ridgerunners" and bool(unit.get("gsc_flare_launcher", false)):
				return
	if _squad_has_slug(state, squad, "nexos"):
		var round_num := int(state.get("round", state.get("turn", 1)))
		if int(state.genestealer_cults.get("nexos_discount_round", {}).get(owner, -1)) != round_num:
			state.genestealer_cults.nexos_discount_round[owner] = round_num

## Datasheet & Detachment Combat Modifiers
static func mark_crossfire(state: Dictionary, target_enemy_squad: int) -> void:
	if not enabled(state):
		return
	state.genestealer_cults.crossfire_marked[target_enemy_squad] = int(state.get("turn", 1))

static func mark_survey_augur(state: Dictionary, target_enemy_squad: int) -> void:
	if not enabled(state):
		return
	state.genestealer_cults.survey_augur_marked[target_enemy_squad] = {"turn": int(state.get("turn", 1)), "phase": str(state.get("phase", ""))}

static func mark_fire_support(state: Dictionary, transport_model: int, target_enemy_squad: int) -> void:
	if not enabled(state):
		return
	state.genestealer_cults.fire_support_marked[target_enemy_squad] = {
		"transport_model": transport_model,
		"turn": int(state.get("turn", 1)),
		"phase": str(state.get("phase", "")),
	}

static func mark_priority_target(state: Dictionary, target_enemy_squad: int) -> void:
	if not enabled(state):
		return
	state.genestealer_cults.priority_target_marked[target_enemy_squad] = {"turn": int(state.get("turn", 1)), "phase": str(state.get("phase", ""))}

static func set_sanctus_prey(state: Dictionary, sanctus_model: int, target_enemy_squad: int) -> void:
	if not enabled(state):
		return
	state.genestealer_cults.sanctus_prey[sanctus_model] = target_enemy_squad

static func activate_our_time_is_nigh(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not has_enhancement(state, squad, "our-time-is-nigh"):
		return false
	var owner := _squad_owner(state, squad)
	if bool(state.genestealer_cults.our_time_is_nigh_used.get(owner, false)):
		return false
	state.genestealer_cults.our_time_is_nigh_used[owner] = true
	state.genestealer_cults.our_time_is_nigh_active[squad] = {"turn": int(state.get("turn", 1)), "phase": str(state.get("phase", ""))}
	return true

static func activate_biological_warfare(state: Dictionary, biophagus_model: int) -> bool:
	if not enabled(state):
		return false
	if bool(state.genestealer_cults.biological_warfare_used.get(biophagus_model, false)):
		return false
	state.genestealer_cults.biological_warfare_used[biophagus_model] = true
	state.genestealer_cults.biological_warfare_active[biophagus_model] = int(state.get("turn", 1))
	return true

static func activate_alchemicus_familiar(state: Dictionary, biophagus_model: int) -> bool:
	if not enabled(state):
		return false
	if bool(state.genestealer_cults.alchemicus_familiar_used.get(biophagus_model, false)):
		return false
	state.genestealer_cults.alchemicus_familiar_used[biophagus_model] = true
	state.genestealer_cults.alchemicus_familiar_active[biophagus_model] = int(state.get("turn", 1))
	return true

static func activate_psionic_shield(state: Dictionary, benefictus_model: int) -> bool:
	if not enabled(state):
		return false
	if bool(state.genestealer_cults.psionic_shield_used.get(benefictus_model, false)):
		return false
	state.genestealer_cults.psionic_shield_used[benefictus_model] = true
	state.genestealer_cults.psionic_shield_active[benefictus_model] = int(state.get("turn", 1))
	return true

static func invulnerable_save_override(state: Dictionary, unit: Dictionary, _melee: bool) -> int:
	if not enabled(state) or _unit_slug(unit) != "benefictus":
		return 0
	var active: Dictionary = state.genestealer_cults.get("psionic_shield_active", {})
	for uid: Variant in state.get("units", {}):
		if state.units[uid] == unit and int(active.get(uid, -1)) == int(state.get("turn", -2)):
			return 4
	return 0

static func charge_after_advance(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "purestrain-genestealers")

static func _is_biosanctic_unit(state: Dictionary, squad: int) -> bool:
	return _squad_has_slug(state, squad, "aberrants") or _squad_has_slug(state, squad, "biophagus") or _squad_has_slug(state, squad, "purestrain-genestealers") or _squad_has_keyword(state, squad, "ABERRANTS") or _squad_has_keyword(state, squad, "BIOPHAGUS") or _squad_has_keyword(state, squad, "PURESTRAIN GENESTEALERS")

static func charge_bonus(state: Dictionary, squad: int) -> int:
	if not enabled(state):
		return 0
	var bonus := 0
	var active: Variant = state.genestealer_cults.get("our_time_is_nigh_active", {}).get(squad, {})
	if active is Dictionary and int(active.get("turn", -1)) == int(state.get("turn", -2)):
		bonus += 2
	if has_detachment(state, _squad_owner(state, squad), "biosanctic-broodsurge") and _is_biosanctic_unit(state, squad):
		bonus += 1
	return bonus

static func charge_modifier(state: Dictionary, squad: int) -> int:
	return charge_bonus(state, squad)

static func fights_first(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "locus")

static func feels_no_pain_for_unit(state: Dictionary, unit: Dictionary) -> Array:
	if not enabled(state):
		return []
	var squad := int(unit.get("squad", -1))
	if squad < 0:
		return []
	var result: Array = []
	if _squad_is_attached_character(state, squad, "acolyte-iconward"):
		var target := 4 if _squad_has_keyword(state, squad, "HYBRID METAMORPHS") else 5
		result.append({"target": target, "against": "any"})
	if _squad_is_attached_character(state, squad, "locus") and _unit_slug(unit) != "locus" and "CHARACTER" in _normalized_keywords(unit):
		result.append({"target": 4, "against": "any"})
	if unquestioning_fanaticism_applies(state, squad):
		var unit_slug := _unit_slug(unit)
		if unit_slug in ["magus", "primus", "acolyte-iconward"]:
			result.append({"target": 3, "against": "any"})
	return result

static func ignores_cover(state: Dictionary, squad: int, target_squad: int, melee: bool) -> bool:
	if not enabled(state) or melee:
		return false
	var owner := _squad_owner(state, squad)
	if has_detachment(state, owner, DETACHMENT_ID) and reinforcements_buff_active(state, squad):
		return true
	var mark: Variant = state.genestealer_cults.get("survey_augur_marked", {}).get(target_squad, {})
	if mark is Dictionary and int(mark.get("turn", -1)) == int(state.get("turn", -2)) and str(mark.get("phase", "")) == str(state.get("phase", "")):
		return _squad_has_keyword(state, squad, "GENESTEALER CULTS")
	return false

static func critical_hit_target(state: Dictionary, squad: int) -> int:
	if enabled(state) and _stratagem_active_on_squad(state, "primed-and-readied", squad):
		return 5
	return 6

static func hit_bonus(state: Dictionary, squad: int, _model: int, target_squad: int, _melee: bool) -> int:
	if not enabled(state):
		return 0
	var bonus := 0
	if _squad_is_attached_character(state, squad, "primus"):
		bonus += 1
	if has_enhancement(state, squad, "assassination-edict") and _squad_has_keyword(state, target_squad, "CHARACTER"):
		bonus += 1
	if overlapping_fire_applies(state, target_squad) and _squad_has_keyword(state, squad, "GENESTEALER CULTS"):
		bonus += 1
	if has_enhancement(state, squad, "denunciator-of-tyrants") and _squad_has_keyword(state, target_squad, "CHARACTER"):
		bonus += 1
	return mini(1, bonus)

static func hit_reroll(state: Dictionary, squad: int, model: int, target_squad: int, _melee: bool, _weapon_keywords: Dictionary = {}) -> String:
	if not enabled(state):
		return "none"
	if state.get("units", {}).has(model) and _unit_slug(state.units[model]) == "sanctus":
		if int(state.genestealer_cults.get("sanctus_prey", {}).get(model, -1)) == target_squad:
			return "failed"
	if _squad_has_keyword(state, squad, "GENESTEALER CULTS"):
		var pt: Variant = state.genestealer_cults.get("priority_target_marked", {}).get(target_squad, {})
		if pt is Dictionary and int(pt.get("turn", -1)) == int(state.get("turn", -2)) and str(pt.get("phase", "")) == str(state.get("phase", "")):
			return "ones"
	if killer_reputation_applies(state, squad) and not EffectDescriptorEngine.is_authoritative("killer-hit-reroll"):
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
	if state.get("units", {}).has(model) and _unit_slug(state.units[model]) == "sanctus":
		if int(state.genestealer_cults.get("sanctus_prey", {}).get(model, -1)) == target_squad:
			return "failed"
	var fire_sup: Variant = state.genestealer_cults.get("fire_support_marked", {}).get(target_squad, {})
	if fire_sup is Dictionary and int(fire_sup.get("turn", -1)) == int(state.get("turn", -2)) and str(fire_sup.get("phase", "")) == str(state.get("phase", "")):
		var disembarked_from := int(state.get("squads", {}).get(squad, {}).get("disembarked_from_transport", -1))
		if disembarked_from >= 0 and disembarked_from == int(fire_sup.get("transport_model", -2)):
			return "failed"
	if _squad_has_slug(state, squad, "acolyte-hybrids-with-hand-flamers") and (not melee or true):
		return "failed" if _squad_near_objective(state, target_squad) else "ones"
	if killer_reputation_applies(state, squad) and not EffectDescriptorEngine.is_authoritative("killer-wound-reroll"):
		return "ones"
	return "none"

static func attacker_wound_modifier(state: Dictionary, squad: int, _model: int, target_squad: int, melee: bool) -> int:
	if not enabled(state):
		return 0
	var bonus := 0
	var trap := _stratagem_entry(state, "coordinated-trap", squad)
	if not trap.is_empty() and int(trap.get("turn", -1)) == int(state.get("turn", -2)) and int(trap.get("target_enemy", -1)) == target_squad:
		bonus += 1
	if melee and _squad_has_keyword(state, target_squad, "INFANTRY"):
		for uid: int in _squad_model_ids(state, squad, true):
			if int(state.genestealer_cults.get("alchemicus_familiar_active", {}).get(uid, -1)) == int(state.get("turn", -2)):
				bonus += 1
				break
	return mini(1, bonus)

static func defender_wound_modifier(state: Dictionary, target_squad: int, attack_strength: int, target_toughness: int, _melee: bool) -> int:
	if not enabled(state):
		return 0
	if attack_strength > target_toughness and _squad_has_slug(state, target_squad, "aberrants"):
		for unit: Dictionary in _squad_units(state, target_squad, true):
			if "CHARACTER" in _normalized_keywords(unit):
				return -1
	return 0

static func unit_has_cover(state: Dictionary, target_squad: int) -> bool:
	if not enabled(state):
		return false
	var units := _squad_units(state, target_squad, true)
	if units.is_empty():
		return false
	for unit: Dictionary in units:
		if _unit_slug(unit) not in ["jackal-alphus", "sanctus", "atalan-jackals", "reductus-saboteur"]:
			return false
	return true

static func melee_attack_bonus(state: Dictionary, model: int, weapon: Variant) -> int:
	if not enabled(state):
		return 0
	var bonus := 0
	if state.get("units", {}).has(model):
		var squad := int(state.units[model].get("squad", -1))
		if squad >= 0 and bool(state.get("squads", {}).get(squad, {}).get("charged", false)) and has_detachment(state, _squad_owner(state, squad), "biosanctic-broodsurge") and _is_biosanctic_unit(state, squad):
			bonus += 1
	var weapon_name := str(weapon.get("name", "")) if weapon is Dictionary else str(weapon)
	if weapon_name != "Injector goad" and weapon_name != "injector-goad":
		return bonus
	if int(state.genestealer_cults.get("biological_warfare_active", {}).get(model, -1)) == int(state.get("turn", -2)):
		bonus += 3
	return bonus

static func apply_weapon_bonuses(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool, profile: Dictionary) -> void:
	if not enabled(state):
		return
	var kw: Dictionary = profile.get("keywords", {})
	if not profile.has("keywords"):
		profile.keywords = kw
	var owner := _squad_owner(state, squad)
	if melee and bool(state.get("squads", {}).get(squad, {}).get("charged", false)) and has_detachment(state, owner, "biosanctic-broodsurge") and _is_biosanctic_unit(state, squad):
		profile.attacks = RandomStat.add_bonus(profile.attacks, 1)
	if has_detachment(state, owner, DETACHMENT_ID) and reinforcements_buff_active(state, squad):
		kw["sustained-hits"] = maxi(1, int(kw.get("sustained-hits", 0)))
		kw["ignores-cover"] = true
	if not melee and has_enhancement(state, squad, "a-chink-in-their-armour") and reinforcements_buff_active(state, squad):
		kw["lethal-hits"] = true
	if melee and _squad_is_attached_character(state, squad, "patriarch"):
		kw["devastating-wounds"] = true
	if not melee and _squad_is_attached_character(state, squad, "benefictus"):
		kw["lethal-hits"] = true
	if melee and _squad_is_attached_character(state, squad, "biophagus"):
		kw["lethal-hits"] = true
	if _squad_has_keyword(state, squad, "GENESTEALER CULTS") and int(state.genestealer_cults.get("crossfire_marked", {}).get(target_squad, -1)) == int(state.get("turn", -2)):
		profile.ap = int(profile.get("ap", 0)) - 1
	if melee and state.get("units", {}).has(model):
		var unit: Dictionary = state.units[model]
		if _unit_slug(unit) == "biophagus" and str(profile.get("name", "")) == "Injector goad":
			if int(state.genestealer_cults.get("biological_warfare_active", {}).get(model, -1)) == int(state.get("turn", -2)):
				profile.damage = RandomStat.add_bonus(profile.damage, 3)
	if not melee and state.get("units", {}).has(model):
		var unit: Dictionary = state.units[model]
		if _unit_slug(unit) == "achilles-ridgerunners" and str(unit.get("gsc_ridgerunner_support", "")) == "spotter":
			if int(profile.get("skill", 0)) > 0:
				profile.skill = mini(int(profile.get("skill", 4)), 3)
	if not melee and has_enhancement(state, squad, "inhuman-integration") \
			and bool(state.get("squads", {}).get(target_squad, {}).get("near_tyranids", false)):
		kw["sustained-hits"] = maxi(1, int(kw.get("sustained-hits", 0)))
	if melee and has_enhancement(state, squad, "mark-of-the-star-children"):
		profile.strength = int(profile.get("strength", 0)) + 1
	if has_enhancement(state, squad, "gene-tailored-toxins"):
		profile.damage = RandomStat.add_bonus(profile.damage, 1)
	if not melee and has_enhancement(state, squad, "contraband-munitions"):
		profile.strength = int(profile.get("strength", 0)) + 2

static func oc_bonus(state: Dictionary, model_id: int) -> int:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return 0
	var unit: Dictionary = state.units[model_id]
	var squad := int(unit.get("squad", -1))
	if rapid_takeover_applies(state, squad) and not bool(state.get("squads", {}).get(squad, {}).get("battle_shocked", false)):
		if EffectDescriptorEngine.is_authoritative("rapid-takeover-oc"):
			return EffectDescriptorEngine.passive_total_for_state("oc_bonus", state, squad, model_id)
		return 1
	return 0

static func end_command(state: Dictionary) -> void:
	if not enabled(state):
		return

static func end_turn(state: Dictionary) -> void:
	if not enabled(state):
		return
	var current_turn := int(state.get("turn", 0))
	var current_active := int(state.get("active", -1))
	if str(state.get("phase", "")) == "end_turn":
		var buffs: Dictionary = state.genestealer_cults.get("reinforcements_buffed", {})
		for sq: Variant in buffs.keys():
			if int(buffs[sq].get("owner", -2)) == current_active:
				buffs.erase(sq)
	for strat_id: Variant in state.genestealer_cults.get("active_stratagems", {}):
		var sb: Dictionary = state.genestealer_cults.active_stratagems[strat_id]
		for sq: Variant in sb.keys():
			if int(sb[sq].get("turn", -1)) <= current_turn:
				sb.erase(sq)
	for key: String in ["crossfire_marked", "biological_warfare_active", "alchemicus_familiar_active", "our_time_is_nigh_active", "psionic_shield_active"]:
		var bucket: Dictionary = state.genestealer_cults.get(key, {})
		for k: Variant in bucket.keys():
			var val: Variant = bucket[k]
			var t := int(val.get("turn", -1)) if val is Dictionary else int(val)
			if t <= current_turn:
				bucket.erase(k)
	for key: String in ["survey_augur_marked", "fire_support_marked", "priority_target_marked"]:
		var bucket2: Dictionary = state.genestealer_cults.get(key, {})
		for k: Variant in bucket2.keys():
			if int(bucket2[k].get("turn", -1)) <= current_turn:
				bucket2.erase(k)
