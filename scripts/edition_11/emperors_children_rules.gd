extends RefCounted
## Emperor's Children App v1.2 (000000280) faction rules, Mercurial Host detachment,
## Enhancements, Stratagems, and datasheet ability helpers.

const Capabilities = preload("res://scripts/edition_11/capabilities.gd")
const EffectDescriptorEngine = preload("res://scripts/edition_11/effect_descriptor_engine.gd")
const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const Objectives = preload("res://scripts/edition_11/objectives.gd")

const DatasheetAbilities = preload("res://scripts/edition_11/emperors_children_unit_abilities.gd")
const DetachmentStateScript = preload("res://scripts/edition_11/detachment_state.gd")

const ID := "emperors-children-11e-mercurial-host-v1"
const DETACHMENT_ID := "mercurial-host"
const DEFINITION_PREFIX := "40kdc:11e:emperors-children:"
const FACTION_NAME := "Emperor's Children"

const THRILL_SEEKERS_ID := "000009994"
const PACT_OF_EXCESS_ID := "000009995"

const DETACHMENTS := {
	"mercurial-host": {
		"id": "mercurial-host",
		"source_id": "000001033",
		"name": "Mercurial Host",
		"dp": 2,
		"force_dispositions": ["reconnaissance"],
		"ability_id": "000009997",
		"ability_name": "Quicksilver Grace",
		"supported": true,
	},
	"peerless-bladesmen": {
		"id": "peerless-bladesmen",
		"source_id": "000001034",
		"name": "Peerless Bladesmen",
		"dp": 2,
		"force_dispositions": ["priority-assets"],
		"ability_id": "000010001",
		"ability_name": "Exquisite Swordsmanship",
		"supported": true,
	},
	"rapid-evisceration": {
		"id": "rapid-evisceration",
		"source_id": "000001035",
		"name": "Rapid Evisceration",
		"dp": 2,
		"force_dispositions": ["disruption"],
		"ability_id": "000010005",
		"ability_name": "Mechanised Murder",
		"supported": true,
	},
	"carnival-of-excess": {
		"id": "carnival-of-excess",
		"source_id": "000001036",
		"name": "Carnival of Excess",
		"dp": 3,
		"force_dispositions": ["priority-assets", "disruption"],
		"ability_id": "000010009",
		"ability_name": "Daemonic Empowerment",
		"supported": true,
	},
	"coterie-of-the-conceited": {
		"id": "coterie-of-the-conceited",
		"source_id": "000001037",
		"name": "Coterie of the Conceited",
		"dp": 3,
		"force_dispositions": ["priority-assets", "purge-the-foe"],
		"ability_id": "000010013",
		"ability_name": "Pledges to the Dark Prince",
		"supported": true,
	},
	"slaaneshs-chosen": {
		"id": "slaaneshs-chosen",
		"source_id": "000001038",
		"name": "Slaanesh's Chosen",
		"dp": 1,
		"force_dispositions": ["purge-the-foe"],
		"ability_id": "000010017",
		"ability_name": "Internal Rivalries",
		"supported": true,
	},
	"court-of-the-phoenician": {
		"id": "court-of-the-phoenician",
		"source_id": "000001125",
		"name": "Court of the Phoenician",
		"dp": 2,
		"force_dispositions": ["purge-the-foe"],
		"ability_id": "000010652",
		"ability_name": "Sensational Performance",
		"secondary_ability_id": "000010653",
		"secondary_ability_name": "Master of the Pageant",
		"supported": true,
	},
	"elegant-brutes": {
		"id": "elegant-brutes",
		"source_id": "000001180",
		"name": "Elegant Brutes",
		"dp": 1,
		"force_dispositions": ["take-and-hold"],
		"ability_id": "000010951",
		"ability_name": "Eager to Kill",
		"supported": true,
	},
	"frenzied-host": {
		"id": "frenzied-host",
		"source_id": "000001181",
		"name": "Frenzied Host",
		"dp": 1,
		"force_dispositions": ["reconnaissance"],
		"ability_id": "000010955",
		"ability_name": "Frantic Focus",
		"supported": true,
	},
	"spectacle-of-slaughter": {
		"id": "spectacle-of-slaughter",
		"source_id": "000001182",
		"name": "Spectacle of Slaughter",
		"dp": 1,
		"force_dispositions": ["disruption"],
		"ability_id": "000010959",
		"ability_name": "Entitled to Victory",
		"supported": true,
	},
}

const ENHANCEMENTS := {
	"steeped-in-suffering": {
		"id": "steeped-in-suffering",
		"source_id": "000009998002",
		"name": "Steeped in Suffering",
		"detachment": "mercurial-host",
		"cost": 20,
	},
	"intoxicating-musk": {
		"id": "intoxicating-musk",
		"source_id": "000009998003",
		"name": "Intoxicating Musk",
		"detachment": "mercurial-host",
		"cost": 20,
	},
	"tactical-perfection": {
		"id": "tactical-perfection",
		"source_id": "000009998004",
		"name": "Tactical Perfection",
		"detachment": "mercurial-host",
		"cost": 15,
	},
	"loathsome-dexterity": {
		"id": "loathsome-dexterity",
		"source_id": "000009998005",
		"name": "Loathsome Dexterity",
		"detachment": "mercurial-host",
		"cost": 10,
	},
	"faultless-opportunist": {
		"id": "faultless-opportunist",
		"source_id": "000010002002",
		"name": "Faultless Opportunist",
		"detachment": "peerless-bladesmen",
		"cost": 15,
	},
	"blinding-speed": {
		"id": "blinding-speed",
		"source_id": "000010002003",
		"name": "Blinding Speed",
		"detachment": "peerless-bladesmen",
		"cost": 25,
	},
	"distortion": {
		"id": "distortion",
		"source_id": "000010002004",
		"name": "Distortion",
		"detachment": "peerless-bladesmen",
		"cost": 25,
	},
	"rise-to-the-challenge": {
		"id": "rise-to-the-challenge",
		"source_id": "000010002005",
		"name": "Rise to the Challenge",
		"detachment": "peerless-bladesmen",
		"cost": 30,
	},
	"sublime-prescience": {
		"id": "sublime-prescience",
		"source_id": "000010006002",
		"name": "Sublime Prescience",
		"detachment": "rapid-evisceration",
		"cost": 25,
		"allowed_slugs": ENHANCEMENT_ELIGIBLE_SLUGS,
	},
	"spearhead-striker": {
		"id": "spearhead-striker",
		"source_id": "000010006003",
		"name": "Spearhead Striker",
		"detachment": "rapid-evisceration",
		"cost": 20,
		"allowed_slugs": ENHANCEMENT_ELIGIBLE_SLUGS,
	},
	"accomplished-tactician": {
		"id": "accomplished-tactician",
		"source_id": "000010006004",
		"name": "Accomplished Tactician",
		"detachment": "rapid-evisceration",
		"cost": 35,
		"allowed_slugs": ENHANCEMENT_ELIGIBLE_SLUGS,
	},
	"heretek-adept": {
		"id": "heretek-adept",
		"source_id": "000010006005",
		"name": "Heretek Adept",
		"detachment": "rapid-evisceration",
		"cost": 35,
		"allowed_slugs": ENHANCEMENT_ELIGIBLE_SLUGS,
	},
	"empyric-suffusion": {
		"id": "empyric-suffusion",
		"source_id": "000010010002",
		"name": "Empyric Suffusion",
		"detachment": "carnival-of-excess",
		"cost": 15,
		"allowed_slugs": ENHANCEMENT_ELIGIBLE_SLUGS,
	},
	"dark-blessings": {
		"id": "dark-blessings",
		"source_id": "000010010003",
		"name": "Dark Blessings",
		"detachment": "carnival-of-excess",
		"cost": 10,
		"allowed_slugs": ENHANCEMENT_ELIGIBLE_SLUGS,
	},
	"possessed-blade": {
		"id": "possessed-blade",
		"source_id": "000010010004",
		"name": "Possessed Blade",
		"detachment": "carnival-of-excess",
		"cost": 35,
		"allowed_slugs": ENHANCEMENT_ELIGIBLE_SLUGS,
	},
	"warp-walker": {
		"id": "warp-walker",
		"source_id": "000010010005",
		"name": "Warp Walker",
		"detachment": "carnival-of-excess",
		"cost": 35,
		"allowed_slugs": ENHANCEMENT_ELIGIBLE_SLUGS + ["keeper-of-secrets"],
	},
	"pledge-of-eternal-servitude": {
		"id": "pledge-of-eternal-servitude",
		"source_id": "000010014002",
		"name": "Pledge of Eternal Servitude",
		"detachment": "coterie-of-the-conceited",
		"cost": 25,
		"allowed_slugs": ENHANCEMENT_ELIGIBLE_SLUGS,
	},
	"pledge-of-dark-glory": {
		"id": "pledge-of-dark-glory",
		"source_id": "000010014003",
		"name": "Pledge of Dark Glory",
		"detachment": "coterie-of-the-conceited",
		"cost": 25,
		"allowed_slugs": ENHANCEMENT_ELIGIBLE_SLUGS,
	},
	"pledge-of-mortal-pain": {
		"id": "pledge-of-mortal-pain",
		"source_id": "000010014004",
		"name": "Pledge of Mortal Pain",
		"detachment": "coterie-of-the-conceited",
		"cost": 15,
		"allowed_slugs": ENHANCEMENT_ELIGIBLE_SLUGS,
	},
	"pledge-of-unholy-fortune": {
		"id": "pledge-of-unholy-fortune",
		"source_id": "000010014005",
		"name": "Pledge of Unholy Fortune",
		"detachment": "coterie-of-the-conceited",
		"cost": 30,
		"allowed_slugs": ENHANCEMENT_ELIGIBLE_SLUGS,
	},
	"eager-to-prove": {
		"id": "eager-to-prove",
		"source_id": "000010018002",
		"name": "Eager to Prove",
		"detachment": "slaaneshs-chosen",
		"cost": 15,
		"allowed_slugs": ENHANCEMENT_ELIGIBLE_SLUGS,
	},
	"repulsed-by-weakness": {
		"id": "repulsed-by-weakness",
		"source_id": "000010018003",
		"name": "Repulsed by Weakness",
		"detachment": "slaaneshs-chosen",
		"cost": 25,
		"allowed_slugs": ENHANCEMENT_ELIGIBLE_SLUGS,
	},
	"proud-and-vainglorious": {
		"id": "proud-and-vainglorious",
		"source_id": "000010018004",
		"name": "Proud and Vainglorious",
		"detachment": "slaaneshs-chosen",
		"cost": 20,
		"allowed_slugs": ENHANCEMENT_ELIGIBLE_SLUGS,
	},
	"slayer-of-champions": {
		"id": "slayer-of-champions",
		"source_id": "000010018005",
		"name": "Slayer of Champions",
		"detachment": "slaaneshs-chosen",
		"cost": 15,
		"allowed_slugs": ENHANCEMENT_ELIGIBLE_SLUGS,
	},
	"tears-of-the-phoenix": {
		"id": "tears-of-the-phoenix",
		"source_id": "000010654002",
		"name": "Tears of the Phoenix",
		"detachment": "court-of-the-phoenician",
		"cost": 25,
		"allowed_slugs": ENHANCEMENT_ELIGIBLE_SLUGS,
	},
	"exalted-patron": {
		"id": "exalted-patron",
		"source_id": "000010654003",
		"name": "Exalted Patron",
		"detachment": "court-of-the-phoenician",
		"cost": 15,
		"allowed_slugs": ["lord-exultant"],
	},
	"soulstain-made-manifest": {
		"id": "soulstain-made-manifest",
		"source_id": "000010654004",
		"name": "Soulstain Made Manifest",
		"detachment": "court-of-the-phoenician",
		"cost": 15,
		"allowed_slugs": ENHANCEMENT_ELIGIBLE_SLUGS,
	},
	"spiritsliver": {
		"id": "spiritsliver",
		"source_id": "000010654005",
		"name": "Spiritsliver",
		"detachment": "court-of-the-phoenician",
		"cost": 20,
		"allowed_slugs": ["daemon-prince-of-slaanesh", "daemon-prince-of-slaanesh-with-wings"],
	},
	"cacophonic-accompaniment": {
		"id": "cacophonic-accompaniment",
		"source_id": "000010952002",
		"name": "Cacophonic Accompaniment",
		"detachment": "elegant-brutes",
		"cost": 20,
		"allowed_slugs": ["lord-kakophonist"],
	},
	"frenzied-ferocity": {
		"id": "frenzied-ferocity",
		"source_id": "000010952003",
		"name": "Frenzied Ferocity",
		"detachment": "elegant-brutes",
		"cost": 15,
		"allowed_slugs": ["chaos-terminators"],
	},
	"euphoric-crown": {
		"id": "euphoric-crown",
		"source_id": "000010956002",
		"name": "Euphoric Crown",
		"detachment": "frenzied-host",
		"cost": 20,
		"allowed_slugs": ["lord-exultant"],
	},
	"howling-plate": {
		"id": "howling-plate",
		"source_id": "000010956003",
		"name": "Howling Plate",
		"detachment": "frenzied-host",
		"cost": 20,
		"allowed_slugs": ["lord-exultant"],
	},
	"eager-patrons": {
		"id": "eager-patrons",
		"source_id": "000010960002",
		"name": "Eager Patrons",
		"detachment": "spectacle-of-slaughter",
		"cost": 20,
		"allowed_slugs": ["flawless-blades"],
	},
	"beguiling-grotesquerie": {
		"id": "beguiling-grotesquerie",
		"source_id": "000010960003",
		"name": "Beguiling Grotesquerie",
		"detachment": "spectacle-of-slaughter",
		"cost": 15,
		"allowed_slugs": ["flawless-blades"],
	},
}

## Non-Epic-Hero Emperor's Children Character slugs eligible for Mercurial Host enhancements.
## Keeper of Secrets has LEGIONS OF EXCESS rather than EMPEROR'S CHILDREN, so it is excluded.
const ENHANCEMENT_ELIGIBLE_SLUGS := [
	"lord-exultant",
	"lord-kakophonist",
	"sorcerer",
	"daemon-prince-of-slaanesh",
	"daemon-prince-of-slaanesh-with-wings",
]

const LEGIONS_OF_EXCESS_SLUGS := [
	"shalaxi-helbane",
	"daemonettes",
	"fiends",
	"keeper-of-secrets",
	"seekers",
]

const SUPPORTED_DETACHMENT_CAPABILITIES := [
	"mercurial-host", "peerless-bladesmen", "rapid-evisceration", "carnival-of-excess",
	"coterie-of-the-conceited", "slaaneshs-chosen", "court-of-the-phoenician",
	"elegant-brutes", "frenzied-host", "spectacle-of-slaughter",
]

const PACT_OF_EXCESS_LIMITS := {
	"incursion": 500,
	"strike_force": 1000,
	"onslaught": 1500,
}

const STRATAGEMS := {
	"violent-excess": {
		"id": "violent-excess",
		"source_id": "000009999002",
		"name": "VIOLENT EXCESS",
		"detachment": "mercurial-host",
		"cp": 1,
		"turn": "either",
		"phase": "fight",
		"type": "Battle Tactic",
	},
	"combat-stimms": {
		"id": "combat-stimms",
		"source_id": "000009999003",
		"name": "COMBAT STIMMS",
		"detachment": "mercurial-host",
		"cp": 2,
		"turn": "either",
		"phase": "fight",
		"type": "Battle Tactic",
	},
	"honour-the-prince": {
		"id": "honour-the-prince",
		"source_id": "000009999004",
		"name": "HONOUR THE PRINCE",
		"detachment": "mercurial-host",
		"cp": 1,
		"turn": "own",
		"phase": "movement",
		"type": "Battle Tactic",
	},
	"dark-vigour": {
		"id": "dark-vigour",
		"source_id": "000009999005",
		"name": "DARK VIGOUR",
		"detachment": "mercurial-host",
		"cp": 1,
		"turn": "opponent",
		"phase": "movement",
		"type": "Strategic Ploy",
	},
	"capricious-reactions": {
		"id": "capricious-reactions",
		"source_id": "000009999006",
		"name": "CAPRICIOUS REACTIONS",
		"detachment": "mercurial-host",
		"cp": 1,
		"turn": "opponent",
		"phase": "shooting",
		"type": "Battle Tactic",
	},
	"cruel-raiders": {
		"id": "cruel-raiders",
		"source_id": "000009999007",
		"name": "CRUEL RAIDERS",
		"detachment": "mercurial-host",
		"cp": 1,
		"turn": "opponent",
		"phase": "fight",
		"type": "Strategic Ploy",
	},
	"incessant-violence": {
		"id": "incessant-violence",
		"source_id": "000010003004",
		"name": "INCESSANT VIOLENCE",
		"detachment": "peerless-bladesmen",
		"cp": 1,
		"turn": "either",
		"phase": "fight",
		"type": "Strategic Ploy",
	},
	"cruel-bladesman": {
		"id": "cruel-bladesman",
		"source_id": "000010003005",
		"name": "CRUEL BLADESMAN",
		"detachment": "peerless-bladesmen",
		"cp": 1,
		"turn": "either",
		"phase": "fight",
		"type": "Battle Tactic",
	},
	"deft-parry": {
		"id": "deft-parry",
		"source_id": "000010003002",
		"name": "DEFT PARRY",
		"detachment": "peerless-bladesmen",
		"cp": 1,
		"turn": "either",
		"phase": "fight",
		"type": "Battle Tactic",
	},
	"death-ecstasy": {
		"id": "death-ecstasy",
		"source_id": "000010003003",
		"name": "DEATH ECSTASY",
		"detachment": "peerless-bladesmen",
		"cp": 2,
		"turn": "either",
		"phase": "fight",
		"type": "Strategic Ploy",
	},
	"terrifying-spectacle": {
		"id": "terrifying-spectacle",
		"source_id": "000010003006",
		"name": "TERRIFYING SPECTACLE",
		"detachment": "peerless-bladesmen",
		"cp": 1,
		"turn": "opponent",
		"phase": "command",
		"type": "Strategic Ploy",
	},
	"cut-down-the-weak": {
		"id": "cut-down-the-weak",
		"source_id": "000010003007",
		"name": "CUT DOWN THE WEAK",
		"detachment": "peerless-bladesmen",
		"cp": 2,
		"turn": "opponent",
		"phase": "movement",
		"type": "Strategic Ploy",
	},
	"dynamic-breakthrough": {
		"id": "dynamic-breakthrough",
		"source_id": "000010007004",
		"name": "DYNAMIC BREAKTHROUGH",
		"detachment": "rapid-evisceration",
		"cp": 1,
		"turn": "own",
		"phase": "movement",
		"type": "Rapid Evisceration – Epic Deed Stratagem",
	},
	"outflanking-strike": {
		"id": "outflanking-strike",
		"source_id": "000010007007",
		"name": "OUTFLANKING STRIKE",
		"detachment": "rapid-evisceration",
		"cp": 1,
		"turn": "opponent",
		"phase": "fight",
		"type": "Rapid Evisceration – Strategic Ploy Stratagem",
	},
	"reactive-disembarkation": {
		"id": "reactive-disembarkation",
		"source_id": "000010007006",
		"name": "REACTIVE DISEMBARKATION",
		"detachment": "rapid-evisceration",
		"cp": 1,
		"turn": "opponent",
		"phase": "shooting",
		"type": "Rapid Evisceration – Strategic Ploy Stratagem",
	},
	"onto-the-next": {
		"id": "onto-the-next",
		"source_id": "000010007002",
		"name": "ONTO THE NEXT",
		"detachment": "rapid-evisceration",
		"cp": 1,
		"turn": "either",
		"phase": "fight",
		"type": "Rapid Evisceration – Strategic Ploy Stratagem",
	},
	"ceaseless-onslaught": {
		"id": "ceaseless-onslaught",
		"source_id": "000010007005",
		"name": "CEASELESS ONSLAUGHT",
		"detachment": "rapid-evisceration",
		"cp": 1,
		"turn": "own",
		"phase": "charge",
		"type": "Rapid Evisceration – Strategic Ploy Stratagem",
	},
	"advance-and-claim": {
		"id": "advance-and-claim",
		"source_id": "000010007003",
		"name": "ADVANCE AND CLAIM",
		"detachment": "rapid-evisceration",
		"cp": 1,
		"turn": "own",
		"phase": "command",
		"type": "Rapid Evisceration – Strategic Ploy Stratagem",
	},
	"sustained-by-agony": {
		"id": "sustained-by-agony",
		"source_id": "000010011002",
		"name": "SUSTAINED BY AGONY",
		"detachment": "carnival-of-excess",
		"cp": 1,
		"turn": "either",
		"phase": "fight",
		"type": "Carnival of Excess – Battle Tactic Stratagem",
	},
	"sycophantic-surge": {
		"id": "sycophantic-surge",
		"source_id": "000010011005",
		"name": "SYCOPHANTIC SURGE",
		"detachment": "carnival-of-excess",
		"cp": 1,
		"turn": "own",
		"phase": "charge",
		"type": "Carnival of Excess – Battle Tactic Stratagem",
	},
	"uncanny-reactions": {
		"id": "uncanny-reactions",
		"source_id": "000010011006",
		"name": "UNCANNY REACTIONS",
		"detachment": "carnival-of-excess",
		"cp": 1,
		"turn": "opponent",
		"phase": "shooting",
		"type": "Carnival of Excess – Battle Tactic Stratagem",
	},
	"ecstatic-slaughter": {
		"id": "ecstatic-slaughter",
		"source_id": "000010011003",
		"name": "ECSTATIC SLAUGHTER",
		"detachment": "carnival-of-excess",
		"cp": 1,
		"turn": "either",
		"phase": "fight",
		"type": "Carnival of Excess – Strategic Ploy Stratagem",
	},
	"violent-crescendo": {
		"id": "violent-crescendo",
		"source_id": "000010011004",
		"name": "VIOLENT CRESCENDO",
		"detachment": "carnival-of-excess",
		"cp": 2,
		"turn": "either",
		"phase": "fight",
		"type": "Carnival of Excess – Strategic Ploy Stratagem",
	},
	"dark-apparitions": {
		"id": "dark-apparitions",
		"source_id": "000010011007",
		"name": "DARK APPARITIONS",
		"detachment": "carnival-of-excess",
		"cp": 2,
		"turn": "opponent",
		"phase": "fight",
		"type": "Carnival of Excess – Strategic Ploy Stratagem",
	},
	"martial-perfection": {
		"id": "martial-perfection",
		"source_id": "000010015005",
		"name": "MARTIAL PERFECTION",
		"detachment": "coterie-of-the-conceited",
		"cp": 1,
		"turn": "either",
		"phase": "fight",
		"type": "Coterie of the Conceited – Battle Tactic Stratagem",
	},
	"unshakeable-opponents": {
		"id": "unshakeable-opponents",
		"source_id": "000010015003",
		"name": "UNSHAKEABLE OPPONENTS",
		"detachment": "coterie-of-the-conceited",
		"cp": 1,
		"turn": "either",
		"phase": "command",
		"type": "Coterie of the Conceited – Epic Deed Stratagem",
	},
	"unbound-arrogance": {
		"id": "unbound-arrogance",
		"source_id": "000010015006",
		"name": "UNBOUND ARROGANCE",
		"detachment": "coterie-of-the-conceited",
		"cp": 1,
		"turn": "either",
		"phase": "shooting",
		"type": "Coterie of the Conceited – Epic Deed Stratagem",
	},
	"protection-of-the-dark-prince": {
		"id": "protection-of-the-dark-prince",
		"source_id": "000010015002",
		"name": "PROTECTION OF THE DARK PRINCE",
		"detachment": "coterie-of-the-conceited",
		"cp": 1,
		"turn": "either",
		"phase": "any",
		"type": "Coterie of the Conceited – Strategic Ploy Stratagem",
	},
	"embrace-the-pain": {
		"id": "embrace-the-pain",
		"source_id": "000010015004",
		"name": "EMBRACE THE PAIN",
		"detachment": "coterie-of-the-conceited",
		"cp": 1,
		"turn": "either",
		"phase": "fight",
		"type": "Coterie of the Conceited – Strategic Ploy Stratagem",
	},
	"armour-of-abhorrence": {
		"id": "armour-of-abhorrence",
		"source_id": "000010015007",
		"name": "ARMOUR OF ABHORRENCE",
		"detachment": "coterie-of-the-conceited",
		"cp": 1,
		"turn": "either",
		"phase": "shooting",
		"type": "Coterie of the Conceited – Wargear Stratagem",
	},
	"refusal-to-be-outdone": {
		"id": "refusal-to-be-outdone",
		"source_id": "000010019006",
		"name": "REFUSAL TO BE OUTDONE",
		"detachment": "slaaneshs-chosen",
		"cp": 1,
		"turn": "own",
		"phase": "charge",
		"type": "Slaanesh’s Chosen – Battle Tactic Stratagem",
	},
	"heightened-jealousy": {
		"id": "heightened-jealousy",
		"source_id": "000010019004",
		"name": "HEIGHTENED JEALOUSY",
		"detachment": "slaaneshs-chosen",
		"cp": 1,
		"turn": "either",
		"phase": "shooting",
		"type": "Slaanesh’s Chosen – Battle Tactic Stratagem",
	},
	"devoted-duellists": {
		"id": "devoted-duellists",
		"source_id": "000010019002",
		"name": "DEVOTED DUELLISTS",
		"detachment": "slaaneshs-chosen",
		"cp": 1,
		"turn": "either",
		"phase": "fight",
		"type": "Slaanesh’s Chosen – Battle Tactic Stratagem",
	},
	"diabolic-majesty": {
		"id": "diabolic-majesty",
		"source_id": "000010019005",
		"name": "DIABOLIC MAJESTY",
		"detachment": "slaaneshs-chosen",
		"cp": 1,
		"turn": "either",
		"phase": "shooting",
		"type": "Slaanesh’s Chosen – Epic Deed Stratagem",
	},
	"vengeful-surge": {
		"id": "vengeful-surge",
		"source_id": "000010019007",
		"name": "VENGEFUL SURGE",
		"detachment": "slaaneshs-chosen",
		"cp": 1,
		"turn": "opponent",
		"phase": "shooting",
		"type": "Slaanesh’s Chosen – Strategic Ploy Stratagem",
	},
	"beautiful-death": {
		"id": "beautiful-death",
		"source_id": "000010019003",
		"name": "BEAUTIFUL DEATH",
		"detachment": "slaaneshs-chosen",
		"cp": 1,
		"turn": "either",
		"phase": "fight",
		"type": "Slaanesh’s Chosen – Strategic Ploy Stratagem",
	},
	"close-quarters-excruciation": {
		"id": "close-quarters-excruciation",
		"source_id": "000010655005",
		"name": "CLOSE-QUARTERS EXCRUCIATION",
		"detachment": "court-of-the-phoenician",
		"cp": 1,
		"turn": "own",
		"phase": "shooting",
		"type": "Court of the Phoenician Stratagem",
	},
	"sinuous-breach": {
		"id": "sinuous-breach",
		"source_id": "000010655004",
		"name": "SINUOUS BREACH",
		"detachment": "court-of-the-phoenician",
		"cp": 1,
		"turn": "own",
		"phase": "movement",
		"type": "Court of the Phoenician Stratagem",
	},
	"prideful-superiority": {
		"id": "prideful-superiority",
		"source_id": "000010655003",
		"name": "PRIDEFUL SUPERIORITY",
		"detachment": "court-of-the-phoenician",
		"cp": 2,
		"turn": "either",
		"phase": "fight",
		"type": "Court of the Phoenician Stratagem",
	},
	"contemptuous-disregard": {
		"id": "contemptuous-disregard",
		"source_id": "000010655002",
		"name": "CONTEMPTUOUS DISREGARD",
		"detachment": "court-of-the-phoenician",
		"cp": 1,
		"turn": "either",
		"phase": "shooting",
		"type": "Court of the Phoenician Stratagem",
	},
	"catalytic-stimulus": {
		"id": "catalytic-stimulus",
		"source_id": "000010655007",
		"name": "CATALYTIC STIMULUS",
		"detachment": "court-of-the-phoenician",
		"cp": 1,
		"turn": "opponent",
		"phase": "shooting",
		"type": "Court of the Phoenician Stratagem",
	},
	"euphoric-inspiration": {
		"id": "euphoric-inspiration",
		"source_id": "000010655006",
		"name": "EUPHORIC INSPIRATION",
		"detachment": "court-of-the-phoenician",
		"cp": 1,
		"turn": "own",
		"phase": "charge",
		"type": "Court of the Phoenician Stratagem",
	},
	"warp-plunge": {
		"id": "warp-plunge",
		"source_id": "000010953004",
		"name": "WARP PLUNGE",
		"detachment": "elegant-brutes",
		"cp": 1,
		"turn": "opponent",
		"phase": "fight",
		"type": "Elegant Brutes Stratagem",
	},
	"delight-in-agony": {
		"id": "delight-in-agony",
		"source_id": "000010953002",
		"name": "DELIGHT IN AGONY",
		"detachment": "elegant-brutes",
		"cp": 1,
		"turn": "either",
		"phase": "shooting",
		"type": "Elegant Brutes Stratagem",
	},
	"psychedelic-soulflame": {
		"id": "psychedelic-soulflame",
		"source_id": "000010953003",
		"name": "PSYCHEDELIC SOULFLAME",
		"detachment": "elegant-brutes",
		"cp": 1,
		"turn": "either",
		"phase": "shooting",
		"type": "Elegant Brutes Stratagem",
	},
	"absolute-sensory-overload": {
		"id": "absolute-sensory-overload",
		"source_id": "000010957004",
		"name": "ABSOLUTE SENSORY OVERLOAD",
		"detachment": "frenzied-host",
		"cp": 1,
		"turn": "own",
		"phase": "shooting",
		"type": "Frenzied Host Stratagem",
	},
	"agonised-cacophony": {
		"id": "agonised-cacophony",
		"source_id": "000010957003",
		"name": "AGONISED CACOPHONY",
		"detachment": "frenzied-host",
		"cp": 1,
		"turn": "own",
		"phase": "shooting",
		"type": "Frenzied Host Stratagem",
	},
	"possessive-mania": {
		"id": "possessive-mania",
		"source_id": "000010957002",
		"name": "POSSESSIVE MANIA",
		"detachment": "frenzied-host",
		"cp": 1,
		"turn": "either",
		"phase": "shooting",
		"type": "Frenzied Host Stratagem",
	},
	"honour-is-for-fools": {
		"id": "honour-is-for-fools",
		"source_id": "000010961002",
		"name": "HONOUR IS FOR FOOLS",
		"detachment": "spectacle-of-slaughter",
		"cp": 1,
		"turn": "either",
		"phase": "fight",
		"type": "Spectacle of Slaughter Stratagem",
	},
	"single-minded-strike": {
		"id": "single-minded-strike",
		"source_id": "000010961003",
		"name": "SINGLE-MINDED STRIKE",
		"detachment": "spectacle-of-slaughter",
		"cp": 1,
		"turn": "own",
		"phase": "charge",
		"type": "Spectacle of Slaughter Stratagem",
	},
	"intoxicated-by-triumph": {
		"id": "intoxicated-by-triumph",
		"source_id": "000010961004",
		"name": "INTOXICATED BY TRIUMPH",
		"detachment": "spectacle-of-slaughter",
		"cp": 1,
		"turn": "opponent",
		"phase": "movement",
		"type": "Spectacle of Slaughter Stratagem",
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

static func is_emperors_children_model(unit: Dictionary) -> bool:
	if str(unit.get("definition_id", "")).begins_with(DEFINITION_PREFIX):
		return true
	var kws := _normalized_keywords(unit)
	return "EMPEROR'S CHILDREN" in kws or "LEGIONS OF EXCESS" in kws

static func has_ec_faction_keyword(unit: Dictionary) -> bool:
	return "EMPEROR'S CHILDREN" in _normalized_keywords(unit)

static func is_legions_of_excess_model(unit: Dictionary) -> bool:
	var kws := _normalized_keywords(unit)
	return "LEGIONS OF EXCESS" in kws or _unit_slug(unit) in LEGIONS_OF_EXCESS_SLUGS

static func is_emperors_children_player(state: Dictionary, owner: int) -> bool:
	var squad_list: Dictionary = state.get("squads", {})
	for squad_key: Variant in squad_list:
		var squad: Dictionary = squad_list[squad_key]
		if int(squad.get("owner", -1)) != owner:
			continue
		if str(squad.get("definition_id", "")).begins_with(DEFINITION_PREFIX):
			return true
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("owner", -1)) == owner and is_emperors_children_model(unit):
			return true
	return false

static func enabled(state: Dictionary) -> bool:
	return str(state.get("emperors_children", {}).get("implementation", "")) == ID

static func detachment_for(state: Dictionary, owner: int) -> String:
	if not enabled(state):
		return ""
	var owners: Variant = state.emperors_children.get("owners", [])
	var has_owner := false
	if owners is Array:
		for value: Variant in owners:
			if int(value) == owner:
				has_owner = true
				break
	if not has_owner:
		return ""
	var detachments: Dictionary = state.emperors_children.get("detachments", {})
	if detachments.has(owner):
		return str(detachments[owner])
	if detachments.has(str(owner)):
		return str(detachments[str(owner)])
	return str(state.emperors_children.get("detachment", DETACHMENT_ID))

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
	if allowed is Array and ("flawless-blades" in allowed or "chaos-terminators" in allowed):
		return true
	if "CHARACTER" not in upper_kw:
		return false
	return "EMPEROR'S CHILDREN" in upper_kw or "LEGIONS OF EXCESS" in upper_kw

static func legions_of_excess_points_limit(category: String) -> int:
	return int(PACT_OF_EXCESS_LIMITS.get(category, 500))

## Validates Pact of Excess (000009995) and Carnival of Excess ally allowance (000001036).
static func mustering_errors(faction: String, detachment_id: String, category: String, entries: Array, warlord_slug: String = "") -> Array[String]:
	var errors: Array[String] = []
	if faction == "Legions of Excess":
		errors.append("Pact of Excess (000009995): you cannot select Legions of Excess as your Army Faction.")
		return errors
	if faction != FACTION_NAME:
		return errors
	var legions_points := 0
	var legions_present := false
	for entry: Variant in entries:
		if not entry is Dictionary:
			continue
		var slug := str(entry.get("slug", str(entry.get("definition_id", "")).get_slice(":", 3)))
		if slug in LEGIONS_OF_EXCESS_SLUGS:
			legions_present = true
			legions_points += int(entry.get("subtotal", entry.get("points", 0)))
	if not detachment_id.is_empty() and detachment_id != "carnival-of-excess" and legions_present:
		errors.append("Pact of Excess (000009995): Legions of Excess units can only be included in Carnival of Excess.")
	if detachment_id == "carnival-of-excess" and legions_present:
		var limit := legions_of_excess_points_limit(category)
		if legions_points > limit:
			errors.append("Carnival of Excess allows up to %d pts of Legions of Excess units for %s (got %d)." % [limit, category, legions_points])
		if not warlord_slug.is_empty() and warlord_slug in LEGIONS_OF_EXCESS_SLUGS:
			errors.append("Carnival of Excess: no Legions of Excess model can be your Warlord.")
	return errors

static func enable(state: Dictionary, detachment: Variant = DETACHMENT_ID) -> void:
	var requested: Dictionary = detachment.duplicate(true) if detachment is Dictionary else {}
	var legacy_detachment := str(detachment) if not detachment is Dictionary else DETACHMENT_ID
	var owners: Array[int] = []
	var detachments: Dictionary = {}
	for owner: int in [1, 2]:
		if not is_emperors_children_player(state, owner):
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
	state.emperors_children = {
		"implementation": ID,
		"owners": owners,
		"detachment": common_detachment,
		"detachments": detachments,
		"active_stratagems": {},
		"stratagem_uses": {},
		"turn_start_engaged": {},
		"phase_attack_targets": {},
		"phase_charge_targets": {},
		"euphoric_used": {},
		"euphoric_active": {},
		"fulgrim_mode": {},
		"daemonic_poisons": {},
		"wracking_agonies": {},
		"terrifying_crescendo": {},
		"lethal_obsession": {},
		"daemonic_patrons_active": {},
		"monarch_quarry": {},
		"icon_of_excess_used": {},
		"exquisite_swordsmanship_modes": {},
	}
	Capabilities.admit(state, "thrill-seekers", ID)
	for selected: String in selected_values:
		if SUPPORTED_DETACHMENT_CAPABILITIES.has(selected):
			Capabilities.admit(state, selected, str(DETACHMENTS[selected].get("source_id", ID)))
	record_turn_start_engagement(state)
	DatasheetAbilities.admit_all(state)

static func set_exquisite_swordsmanship_mode(state: Dictionary, squad: int, mode: String) -> void:
	if not enabled(state):
		return
	var modes: Dictionary = state.emperors_children.get("exquisite_swordsmanship_modes", {})
	modes[squad] = "lethal-hits" if mode == "lethal-hits" else "sustained-hits"
	state.emperors_children["exquisite_swordsmanship_modes"] = modes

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

static func _squad_has_ec_faction_keyword(state: Dictionary, squad: int) -> bool:
	var units := _squad_units(state, squad, true)
	if units.is_empty():
		return false
	for unit: Dictionary in units:
		if has_ec_faction_keyword(unit):
			return true
	return false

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

static func _squad_owner(state: Dictionary, squad: int) -> int:
	return int(state.get("squads", {}).get(squad, {}).get("owner", -1))

# ---------------------------------------------------------------------------
# Secondary detachments (Track B)
# ---------------------------------------------------------------------------

static func mechanised_murder_applies(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not has_detachment(state, _squad_owner(state, squad), "rapid-evisceration"):
		return false
	return _squad_has_keyword(state, squad, "TRANSPORT") \
		or bool(state.get("squads", {}).get(squad, {}).get("disembarked_this_turn", false))

static func daemonic_empowerment_applies(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not has_detachment(state, _squad_owner(state, squad), "carnival-of-excess"):
		return false
	return _squad_has_keyword(state, squad, "EMPEROR'S CHILDREN") or _squad_has_keyword(state, squad, "LEGIONS OF EXCESS")

static func add_pledge_points(state: Dictionary, owner: int, points: int) -> int:
	if not enabled(state) or not has_detachment(state, owner, "coterie-of-the-conceited"):
		return 0
	var dr: Dictionary = state.get("emperors_children", {})
	dr["pledge_points"] = dr.get("pledge_points", {})
	dr.pledge_points[owner] = int(dr.pledge_points.get(owner, 0)) + maxi(0, points)
	return int(dr.pledge_points[owner])

static func pledge_points(state: Dictionary, owner: int) -> int:
	return int(state.get("emperors_children", {}).get("pledge_points", {}).get(owner, 0))

static func set_favoured_champions(state: Dictionary, owner: int, squad: int) -> void:
	if not enabled(state) or not has_detachment(state, owner, "slaaneshs-chosen"):
		return
	var dr: Dictionary = state.get("emperors_children", {})
	dr["favoured"] = dr.get("favoured", {})
	dr.favoured[owner] = squad

static func favoured_champions(state: Dictionary, owner: int) -> int:
	return int(state.get("emperors_children", {}).get("favoured", {}).get(owner, -1))

static func sensational_performance_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "court-of-the-phoenician") \
		and _squad_has_keyword(state, squad, "EMPEROR'S CHILDREN") \
		and bool(state.get("squads", {}).get(squad, {}).get("charged", false))

static func eager_to_kill_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "elegant-brutes") \
		and _squad_has_keyword(state, squad, "TERMINATOR")

static func frantic_focus_applies(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not has_detachment(state, _squad_owner(state, squad), "frenzied-host"):
		return false
	if not _squad_has_keyword(state, squad, "BATTLELINE"):
		return false
	return bool(state.get("squads", {}).get(squad, {}).get("advanced_this_turn", false)) \
		or bool(state.get("squads", {}).get(squad, {}).get("fell_back_this_turn", false))

static func entitled_to_victory_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "spectacle-of-slaughter") \
		and _squad_has_keyword(state, squad, "FLAWLESS BLADES")

static func _squad_is_attached_leader(state: Dictionary, squad: int, leader_slug: String) -> bool:
	var has_leader := false
	var has_other := false
	for unit: Dictionary in _squad_units(state, squad, true):
		if _unit_slug(unit) == leader_slug:
			has_leader = true
		else:
			has_other = true
	return has_leader and has_other

static func has_enhancement(state: Dictionary, squad: int, enhancement_id: String) -> bool:
	if not enabled(state) or not state.get("squads", {}).has(squad):
		return false
	for unit: Dictionary in _squad_units(state, squad, true):
		if str(unit.get("enhancement_id", "")) == enhancement_id:
			return true
		if enhancement_id in unit.get("enhancements", []):
			return true
	return str(state.squads[squad].get("enhancement_id", "")) == enhancement_id

static func _below_starting_strength(state: Dictionary, squad: int) -> bool:
	var living := _squad_units(state, squad, true)
	if living.is_empty():
		return false
	var all_units := _squad_units(state, squad, false)
	var starting := maxi(all_units.size(), int(state.get("squads", {}).get(squad, {}).get("starting_strength", all_units.size())))
	if starting == 1 and living.size() == 1:
		var u: Dictionary = living[0]
		return int(u.get("wounds", 0)) < int(u.get("max_wounds", u.get("wounds", 0)))
	return living.size() < starting

static func _below_half_strength(state: Dictionary, squad: int) -> bool:
	var living := _squad_units(state, squad, true)
	if living.is_empty():
		return false
	var all_units := _squad_units(state, squad, false)
	var starting := maxi(all_units.size(), int(state.get("squads", {}).get(squad, {}).get("starting_strength", all_units.size())))
	if starting == 1 and living.size() == 1:
		var u: Dictionary = living[0]
		var max_w := maxi(1, int(u.get("max_wounds", u.get("wounds", 1))))
		return int(u.get("wounds", 0)) * 2 < max_w
	return living.size() * 2 < starting

static func thrill_seekers_applies(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not state.get("squads", {}).has(squad):
		return false
	var owner := int(state.squads[squad].get("owner", -1))
	if owner not in state.emperors_children.get("owners", []):
		return false
	return _squad_has_ec_faction_keyword(state, squad)

static func shoot_after_advance(state: Dictionary, squad: int) -> bool:
	return thrill_seekers_applies(state, squad)

static func shoot_after_fallback(state: Dictionary, squad: int) -> bool:
	return thrill_seekers_applies(state, squad)

static func charge_after_advance(state: Dictionary, squad: int) -> bool:
	return thrill_seekers_applies(state, squad)

static func charge_after_fallback(state: Dictionary, squad: int) -> bool:
	return thrill_seekers_applies(state, squad)

static func record_turn_start_engagement(state: Dictionary, turn_override: int = -1) -> void:
	if not enabled(state):
		return
	var engaged: Dictionary = {}
	var turn := int(state.get("turn", 0)) if turn_override < 0 else turn_override
	var squads: Dictionary = state.get("squads", {})
	for squad_a: Variant in squads:
		var sa := int(squad_a)
		if int(squads[sa].get("owner", -1)) not in state.emperors_children.get("owners", []):
			continue
		var enemies: Array[int] = []
		for squad_b: Variant in squads:
			var sb := int(squad_b)
			if int(squads[sb].get("owner", -1)) == int(squads[sa].get("owner", -2)):
				continue
			var is_engaged := false
			for ua: Dictionary in _squad_units(state, sa, true):
				for ub: Dictionary in _squad_units(state, sb, true):
					if Geometry.within_engagement(ua, ub):
						is_engaged = true
						break
				if is_engaged:
					break
			if is_engaged:
				enemies.append(sb)
		engaged[sa] = {"turn": turn, "targets": enemies}
	state.emperors_children.turn_start_engaged = engaged
	state.emperors_children.phase_attack_targets = {}
	state.emperors_children.phase_charge_targets = {}

static func record_phase_target(state: Dictionary, phase: String, attacker_squad: int, target_squad: int) -> void:
	if not enabled(state) or target_squad < 0:
		return
	var turn := int(state.get("turn", 0))
	var key := "phase_charge_targets" if phase == "charge" else "phase_attack_targets"
	var bucket: Dictionary = state.emperors_children.get(key, {})
	var phase_key := "%d:%s:%d" % [turn, phase, target_squad]
	var attackers: Array = bucket.get(phase_key, [])
	if attacker_squad not in attackers:
		attackers.append(attacker_squad)
	bucket[phase_key] = attackers
	state.emperors_children[key] = bucket

static func thrill_seekers_target_blocked(state: Dictionary, attacker_squad: int, target_squad: int, phase_kind: String) -> bool:
	if not thrill_seekers_applies(state, attacker_squad):
		return false
	var sq: Dictionary = state.get("squads", {}).get(attacker_squad, {})
	if not bool(sq.get("advanced", false)) and not bool(sq.get("fell_back", false)):
		return false
	var turn := int(state.get("turn", 0))
	var start_entry: Dictionary = state.emperors_children.get("turn_start_engaged", {}).get(attacker_squad, {})
	if int(start_entry.get("turn", -1)) == turn and target_squad in start_entry.get("targets", []):
		return true
	var bucket_key := "phase_charge_targets" if phase_kind == "charge" else "phase_attack_targets"
	var phase_name := "charge" if phase_kind == "charge" else str(state.get("phase", phase_kind))
	var phase_key := "%d:%s:%d" % [turn, phase_name, target_squad]
	var attackers: Array = state.emperors_children.get(bucket_key, {}).get(phase_key, [])
	for other: Variant in attackers:
		if int(other) != attacker_squad:
			return true
	return false

static func can_reroll_advance(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not state.get("squads", {}).has(squad):
		return false
	var owner := int(state.squads[squad].get("owner", -1))
	if has_detachment(state, owner, DETACHMENT_ID) and _squad_has_ec_faction_keyword(state, squad):
		return true
	return _squad_has_slug(state, squad, "shalaxi-helbane") or _squad_has_slug(state, squad, "seekers")

static func can_reroll_charge(state: Dictionary, squad: int, target_squad: int = -1) -> bool:
	if not enabled(state) or not state.get("squads", {}).has(squad):
		return false
	if _squad_has_slug(state, squad, "shalaxi-helbane") or _squad_has_slug(state, squad, "seekers"):
		return true
	if _squad_has_slug(state, squad, "chaos-terminators"):
		var obs: Variant = state.emperors_children.get("lethal_obsession", {}).get(squad, {})
		if obs is Dictionary and int(obs.get("turn", -1)) == int(state.get("turn", -2)):
			var marked := int(obs.get("target", -1))
			return marked >= 0 and (target_squad < 0 or target_squad == marked)
	return false

static func set_lethal_obsession_target(state: Dictionary, squad: int, target_squad: int) -> void:
	if not enabled(state):
		return
	state.emperors_children.lethal_obsession[squad] = {"turn": int(state.get("turn", 0)), "target": target_squad}

static func lord_of_the_host_active(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	if not _squad_is_attached_leader(state, squad, "lord-exultant"):
		return false
	for unit: Dictionary in _squad_units(state, squad, true):
		if _unit_slug(unit) == "lord-exultant":
			continue
		var kws := _normalized_keywords(unit)
		if "EMPEROR'S CHILDREN" in kws and "BATTLELINE" in kws:
			return true
	return false

static func lord_of_excess_lone_operative(state: Dictionary, model_id: int) -> bool:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return false
	var dp: Dictionary = state.units[model_id]
	if _unit_slug(dp) != "daemon-prince-of-slaanesh" or int(dp.get("wounds", 0)) <= 0:
		return false
	var owner := int(dp.get("owner", -1))
	for other_id: Variant in state.get("units", {}):
		var other: Dictionary = state.units[other_id]
		if int(other_id) == model_id or int(other.get("owner", -2)) != owner or int(other.get("wounds", 0)) <= 0:
			continue
		var kws := _normalized_keywords(other)
		if "SLAANESH" in kws and "INFANTRY" in kws:
			if Geometry.edge(dp, other) <= 3.001:
				return true
	return false

static func can_move_through_enemies(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	if has_enhancement(state, squad, "loathsome-dexterity"):
		return true
	return _squad_has_slug(state, squad, "defiler")

static func auto_pass_desperate_escape(state: Dictionary, squad: int) -> bool:
	return can_move_through_enemies(state, squad)

static func move_penalty(state: Dictionary, squad: int) -> float:
	if not enabled(state):
		return 0.0
	var wrack: Variant = state.emperors_children.get("wracking_agonies", {}).get(squad, {})
	if wrack is Dictionary and int(wrack.get("until_turn", -1)) > int(state.get("turn", 0)):
		return -2.0
	return 0.0

static func charge_bonus(state: Dictionary, squad: int) -> int:
	if not enabled(state):
		return 0
	var bonus := 0
	for unit: Dictionary in _squad_units(state, squad, true):
		if bool(unit.get("ec_instrument_of_chaos", false)):
			bonus += 1
			break
	var wrack: Variant = state.emperors_children.get("wracking_agonies", {}).get(squad, {})
	if wrack is Dictionary and int(wrack.get("until_turn", -1)) > int(state.get("turn", 0)):
		bonus -= 2
	return bonus

static func leadership_override(state: Dictionary, squad: int, base_ld: int) -> int:
	if not enabled(state):
		return base_ld
	for unit: Dictionary in _squad_units(state, squad, true):
		if bool(unit.get("ec_daemonic_icon", false)):
			return mini(base_ld, 6)
	return base_ld

static func leadership_roll_modifier(state: Dictionary, squad: int) -> int:
	if not enabled(state):
		return 0
	var crescendo: Variant = state.emperors_children.get("terrifying_crescendo", {}).get(squad, {})
	if crescendo is Dictionary and int(crescendo.get("expires_turn", -1)) >= int(state.get("turn", 0)):
		return -1
	return 0

static func apply_wracking_agonies(state: Dictionary, target_squad: int) -> void:
	if not enabled(state) or not _squad_has_keyword(state, target_squad, "INFANTRY"):
		return
	state.emperors_children.wracking_agonies[target_squad] = {"until_turn": int(state.get("turn", 0)) + 2}

static func apply_terrifying_crescendo(state: Dictionary, target_squad: int) -> void:
	if not enabled(state):
		return
	state.emperors_children.terrifying_crescendo[target_squad] = {"expires_turn": int(state.get("turn", 0)) + 2}

static func activate_euphoric_strikes(state: Dictionary, model_id: int) -> String:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return "Euphoric Strikes requires Emperor's Children rules."
	var unit: Dictionary = state.units[model_id]
	if _unit_slug(unit) != "lord-exultant" or int(unit.get("wounds", 0)) <= 0:
		return "Only a living Lord Exultant can use Euphoric Strikes."
	if str(state.get("phase", "")) != "fight":
		return "Euphoric Strikes can only be used at the start of the Fight phase."
	if bool(state.emperors_children.euphoric_used.get(model_id, false)):
		return "Euphoric Strikes can only be used once per battle."
	state.emperors_children.euphoric_used[model_id] = true
	state.emperors_children.euphoric_active[model_id] = {"turn": int(state.get("turn", 0)), "phase": "fight"}
	return ""

static func melee_attack_bonus(state: Dictionary, model_id: int, _weapon: Dictionary) -> int:
	if not enabled(state):
		return 0
	var active: Variant = state.emperors_children.get("euphoric_active", {}).get(model_id, {})
	if active is Dictionary and int(active.get("turn", -1)) == int(state.get("turn", -2)) and str(state.get("phase", "")) == "fight":
		return 3
	return 0

static func select_fulgrim_mode(state: Dictionary, squad: int, mode: String) -> String:
	if not enabled(state) or not _squad_has_slug(state, squad, "fulgrim"):
		return "Daemon Primarch of Slaanesh requires Fulgrim."
	if mode not in ["beguiling-form", "daemonic-speed", "enthralling-hypnosis"]:
		return "Unknown Daemon Primarch of Slaanesh mode: " + mode
	state.emperors_children.fulgrim_mode[squad] = mode
	return ""

static func fulgrim_mode(state: Dictionary, squad: int) -> String:
	if not enabled(state):
		return ""
	return str(state.emperors_children.get("fulgrim_mode", {}).get(squad, ""))

static func apply_daemonic_poison(state: Dictionary, target_squad: int) -> void:
	if enabled(state):
		state.emperors_children.daemonic_poisons[target_squad] = true

static func activate_daemonic_patrons(state: Dictionary, squad: int) -> String:
	if not enabled(state) or not _squad_has_slug(state, squad, "flawless-blades"):
		return "Daemonic Patrons requires a Flawless Blades unit."
	if str(state.get("phase", "")) != "fight":
		return "Daemonic Patrons is selected when fighting in the Fight phase."
	state.emperors_children.daemonic_patrons_active[squad] = {"turn": int(state.get("turn", 0))}
	return ""

static func set_monarch_quarry(state: Dictionary, shalaxi_squad: int, target_squad: int) -> void:
	if enabled(state):
		state.emperors_children.monarch_quarry[shalaxi_squad] = target_squad

static func _stratagem_active_on_squad(state: Dictionary, stratagem_id: String, squad: int) -> bool:
	if not enabled(state):
		return false
	var active: Variant = state.emperors_children.get("active_stratagems", {}).get(stratagem_id, {}).get(squad, {})
	if not active is Dictionary:
		return false
	if int(active.get("turn", -1)) != int(state.get("turn", -2)):
		return false
	return str(active.get("phase", "")) == str(state.get("phase", ""))

static func stratagem_error(state: Dictionary, player: int, squad: int, stratagem_id: String) -> String:
	if not enabled(state):
		return "Emperor's Children rules are not enabled."
	if not STRATAGEMS.has(stratagem_id):
		return "Unknown Emperor's Children stratagem."
	if not has_detachment(state, player, DETACHMENT_ID):
		return "Selected detachment is not Mercurial Host."
	if not state.get("squads", {}).has(squad) or int(state.squads[squad].get("owner", -1)) != player:
		return "Select a friendly Emperor's Children unit."
	if _squad_units(state, squad, true).is_empty():
		return "Target unit has no living models."
	if not _squad_has_ec_faction_keyword(state, squad):
		return "Target unit must have the EMPEROR'S CHILDREN faction keyword."
	var spec: Dictionary = STRATAGEMS[stratagem_id]
	var phase := str(state.get("phase", ""))
	if phase != str(spec.phase):
		return "%s can only be used in the %s phase." % [spec.name, spec.phase]
	var active_player := int(state.get("active", -1))
	if spec.turn == "own" and active_player != player:
		return "%s can only be used in your own turn." % spec.name
	if spec.turn == "opponent" and active_player == player:
		return "%s can only be used in your opponent's turn." % spec.name
	if stratagem_id in ["honour-the-prince", "combat-stimms"] and not _squad_has_keyword(state, squad, "INFANTRY"):
		return "%s requires an Emperor's Children INFANTRY unit." % spec.name
	if stratagem_id == "dark-vigour" and (_squad_has_keyword(state, squad, "BEAST") or _squad_has_keyword(state, squad, "VEHICLE")):
		return "DARK VIGOUR cannot target Beasts or Vehicles."
	if stratagem_id == "honour-the-prince" and bool(state.squads[squad].get("moved", false)):
		return "HONOUR THE PRINCE must target a unit not yet selected to move."
	var cp := int(state.get("cp", {}).get(player, 0))
	if cp < int(spec.cp):
		return "Insufficient CP for %s (%d CP required)." % [spec.name, int(spec.cp)]
	return ""

static func use_stratagem(state: Dictionary, player: int, squad: int, stratagem_id: String) -> String:
	var err := stratagem_error(state, player, squad, stratagem_id)
	if not err.is_empty():
		return err
	var spec: Dictionary = STRATAGEMS[stratagem_id]
	state.cp[player] = int(state.cp[player]) - int(spec.cp)
	if not state.emperors_children.active_stratagems.has(stratagem_id):
		state.emperors_children.active_stratagems[stratagem_id] = {}
	state.emperors_children.active_stratagems[stratagem_id][squad] = {"turn": int(state.get("turn", 0)), "phase": str(spec.phase)}
	return ""

static func honour_the_prince_advance_bonus(state: Dictionary, squad: int) -> int:
	return 6 if _stratagem_active_on_squad(state, "honour-the-prince", squad) else 0

static func _model_within_aura(state: Dictionary, squad: int, aura_slug: String, max_inches: float) -> bool:
	var allies := _squad_units(state, squad, true)
	if allies.is_empty():
		return false
	var owner := int(state.squads[squad].get("owner", -1))
	for uid: Variant in state.get("units", {}):
		var source: Dictionary = state.units[uid]
		if int(source.get("owner", -2)) != owner or int(source.get("wounds", 0)) <= 0:
			continue
		if _unit_slug(source) != aura_slug:
			continue
		for ally: Dictionary in allies:
			if Geometry.edge(source, ally) <= max_inches + 0.001:
				return true
	return false

static func hit_bonus(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool) -> int:
	if not enabled(state):
		return 0
	var mod := 0
	if has_enhancement(state, squad, "steeped-in-suffering") and _below_starting_strength(state, target_squad):
		mod += 1
	if state.get("units", {}).has(model):
		var unit: Dictionary = state.units[model]
		var slug := _unit_slug(unit)
		if slug == "maulerfiend" and _below_starting_strength(state, squad):
			mod += 1
		elif slug == "defiler" and not _below_half_strength(state, target_squad):
			mod += 1
	if _squad_has_slug(state, target_squad, "fulgrim") and fulgrim_mode(state, target_squad) == "beguiling-form":
		mod -= 1
	elif _squad_has_slug(state, target_squad, "keeper-of-secrets"):
		mod -= 1
	elif not melee and _stratagem_active_on_squad(state, "capricious-reactions", target_squad):
		mod -= 1
	return mod

static func hit_reroll(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool, _keywords: Dictionary) -> String:
	if not enabled(state) or not state.get("units", {}).has(model):
		return "none"
	var slug := _unit_slug(state.units[model])
	if slug == "lucius-the-eternal":
		if _squad_has_keyword(state, target_squad, "CHARACTER") or _squad_has_keyword(state, target_squad, "MONSTER") or _squad_has_keyword(state, target_squad, "WALKER"):
			return "failed"
	if slug == "shalaxi-helbane" and melee:
		if int(state.emperors_children.get("monarch_quarry", {}).get(squad, -1)) == target_squad:
			return "failed"
	if mechanised_murder_applies(state, squad) and not EffectDescriptorEngine.is_authoritative("mechanised-hit-reroll"):
		return "ones"
	if has_detachment(state, _squad_owner(state, squad), "coterie-of-the-conceited") and pledge_points(state, _squad_owner(state, squad)) >= 1:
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
	if not enabled(state) or not state.get("units", {}).has(model):
		return "none"
	var slug := _unit_slug(state.units[model])
	if slug == "lucius-the-eternal":
		if _squad_has_keyword(state, target_squad, "CHARACTER") or _squad_has_keyword(state, target_squad, "MONSTER") or _squad_has_keyword(state, target_squad, "WALKER"):
			return "failed"
	if slug == "shalaxi-helbane" and melee:
		if int(state.emperors_children.get("monarch_quarry", {}).get(squad, -1)) == target_squad:
			return "failed"
	if melee and _squad_has_slug(state, squad, "infractors"):
		return "failed" if _squad_near_objective(state, target_squad) else "ones"
	var owner := _squad_owner(state, squad)
	if has_detachment(state, owner, "slaaneshs-chosen") and favoured_champions(state, owner) == squad:
		return "all"
	if has_detachment(state, owner, "coterie-of-the-conceited") and pledge_points(state, owner) >= 3:
		return "ones"
	return "none"

static func attacker_wound_modifier(state: Dictionary, squad: int, model: int, target_squad: int, _melee: bool) -> int:
	if not enabled(state):
		return 0
	var bonus := 0
	if has_enhancement(state, squad, "steeped-in-suffering") and _below_half_strength(state, target_squad):
		bonus += 1
	if state.get("units", {}).has(model) and _unit_slug(state.units[model]) == "maulerfiend" and _below_half_strength(state, squad):
		bonus += 1
	return mini(1, bonus)

static func defender_wound_modifier(state: Dictionary, target_squad: int, attack_strength: int, target_toughness: int, melee: bool) -> int:
	if not enabled(state) or not melee:
		return 0
	var mod := 0
	if has_enhancement(state, target_squad, "intoxicating-musk") and attack_strength > target_toughness:
		mod -= 1
	if _stratagem_active_on_squad(state, "combat-stimms", target_squad):
		mod -= 1
	return maxi(-1, mod)

static func unit_has_cover(state: Dictionary, target_squad: int) -> bool:
	return enabled(state) and _squad_is_attached_leader(state, target_squad, "sorcerer")

static func damage_reduction(state: Dictionary, target_unit: Dictionary) -> int:
	if not enabled(state):
		return 0
	return 1 if _unit_slug(target_unit) == "daemon-prince-of-slaanesh-with-wings" else 0

static func save_target_override(state: Dictionary, unit: Dictionary, base_save: int) -> int:
	if not enabled(state):
		return base_save
	if _unit_slug(unit) == "keeper-of-secrets" and bool(unit.get("ec_shining_aegis", false)):
		return mini(base_save, 3)
	return base_save

static func fights_first(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	if entitled_to_victory_applies(state, squad):
		return true
	if _squad_has_slug(state, squad, "lucius-the-eternal") and not _squad_is_attached_leader(state, squad, "lucius-the-eternal"):
		return true
	if _squad_has_slug(state, squad, "fulgrim") and fulgrim_mode(state, squad) == "daemonic-speed":
		return true
	return false

static func charge_modifier(state: Dictionary, squad: int) -> int:
	if not enabled(state):
		return 0
	return 1 if eager_to_kill_applies(state, squad) else 0

static func move_bonus(state: Dictionary, squad: int) -> float:
	if not enabled(state):
		return 0.0
	var bonus := 0.0
	var owner := _squad_owner(state, squad)
	if _squad_has_enhancement(state, squad, "eager-to-prove") and favoured_champions(state, owner) == squad:
		bonus += 2.0
	if _squad_has_enhancement(state, squad, "eager-patrons"):
		bonus += 2.0
	return bonus

static func invulnerable_save_override(state: Dictionary, unit: Dictionary, _melee: bool) -> int:
	if not enabled(state):
		return 0
	var squad := int(unit.get("squad", -1))
	var record: Variant = state.emperors_children.get("dark_blessings", {}).get(squad, {})
	if record is Dictionary and int(record.get("turn", -1)) == int(state.get("turn", -2)):
		return 3
	return 0

static func apply_weapon_bonuses(state: Dictionary, squad: int, model: int, _target_squad: int, melee: bool, profile: Dictionary) -> void:
	if not enabled(state):
		return
	var kw: Dictionary = profile.get("keywords", {})
	if not profile.has("keywords"):
		profile.keywords = kw
	if not melee and thrill_seekers_applies(state, squad) and bool(state.squads.get(squad, {}).get("advanced", false)):
		kw["assault"] = true
	if daemonic_empowerment_applies(state, squad):
		kw["sustained-hits"] = maxi(1, int(kw.get("sustained-hits", 0)))
	if frantic_focus_applies(state, squad):
		kw["sustained-hits"] = maxi(1, int(kw.get("sustained-hits", 0)))
	if _squad_is_attached_leader(state, squad, "lord-exultant"):
		kw["lethal-hits"] = true
	if not melee and _squad_is_attached_leader(state, squad, "lord-kakophonist"):
		kw["sustained-hits"] = maxi(1, int(kw.get("sustained-hits", 0)))
	if melee and _stratagem_active_on_squad(state, "violent-excess", squad):
		kw["sustained-hits"] = maxi(1, int(kw.get("sustained-hits", 0)))
	if melee and state.get("squads", {}).has(squad) and bool(state.squads[squad].get("charged", false)) and _squad_has_ec_faction_keyword(state, squad):
		var squad_owner := int(state.squads[squad].get("owner", -1))
		if has_detachment(state, squad_owner, "peerless-bladesmen"):
			var exq_mode := str(state.emperors_children.get("exquisite_swordsmanship_modes", {}).get(squad, "sustained-hits"))
			if exq_mode == "lethal-hits":
				kw["lethal-hits"] = true
			else:
				kw["sustained-hits"] = maxi(1, int(kw.get("sustained-hits", 0)))
	if melee and state.get("units", {}).has(model):
		var euphoric: Variant = state.emperors_children.get("euphoric_active", {}).get(model, {})
		if euphoric is Dictionary and int(euphoric.get("turn", -1)) == int(state.get("turn", -2)) and str(state.get("phase", "")) == "fight":
			profile.ap = int(profile.get("ap", 0)) - 1
	if melee and bool(state.squads.get(squad, {}).get("charged", false)) and _squad_has_keyword(state, squad, "SLAANESH"):
		if _model_within_aura(state, squad, "daemon-prince-of-slaanesh", 6.0):
			profile.ap = int(profile.get("ap", 0)) - 1
	if melee and _squad_has_keyword(state, squad, "LEGIONS OF EXCESS"):
		if _model_within_aura(state, squad, "keeper-of-secrets", 6.0):
			profile.ap = int(profile.get("ap", 0)) - 1
	if melee and _squad_has_slug(state, squad, "flawless-blades"):
		var patrons: Variant = state.emperors_children.get("daemonic_patrons_active", {}).get(squad, {})
		if patrons is Dictionary and int(patrons.get("turn", -1)) == int(state.get("turn", -2)):
			for anti_key: String in ["anti-monster", "anti-vehicle", "anti-non-monster-vehicle"]:
				var current := int(kw.get(anti_key, 0))
				kw[anti_key] = mini(current, 3) if current > 0 else 3

static func end_command(state: Dictionary) -> void:
	if not enabled(state):
		return

static func end_turn(state: Dictionary) -> void:
	if not enabled(state):
		return
	var current_turn := int(state.get("turn", 0))
	for key: String in ["euphoric_active", "daemonic_patrons_active"]:
		var bucket: Dictionary = state.emperors_children.get(key, {})
		for k: Variant in bucket.keys():
			if int(bucket[k].get("turn", -1)) <= current_turn:
				bucket.erase(k)
	for strat_id: Variant in state.emperors_children.get("active_stratagems", {}):
		var sb: Dictionary = state.emperors_children.active_stratagems[strat_id]
		for sq: Variant in sb.keys():
			if int(sb[sq].get("turn", -1)) <= current_turn:
				sb.erase(sq)
	var next_turn := current_turn + (1 if str(state.get("phase", "")) == "end_turn" else 0)
	record_turn_start_engagement(state, next_turn)
