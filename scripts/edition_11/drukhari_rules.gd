extends RefCounted
## Drukhari 11e faction rules (Power from Pain 000008507), Skysplinter Assault
## (000000831) Rain of Cruelty / 4 Enhancements / 6 Stratagems, and datasheet helpers.

const Capabilities = preload("res://scripts/edition_11/capabilities.gd")
const CurrentDrukhari = preload("res://scripts/edition_11/current_reference_drukhari_profiles.gd")
const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const DatasheetAbilities = preload("res://scripts/edition_11/drukhari_unit_abilities.gd")
const Objectives = preload("res://scripts/edition_11/objectives.gd")
const Traits = preload("res://scripts/edition_11/weapon_traits.gd")
const DetachmentStateScript = preload("res://scripts/edition_11/detachment_state.gd")

const ID := "drukhari-power-from-pain-skysplinter-2026-10-v1"
const FACTION := "Drukhari"
const DETACHMENT_ID := "skysplinter-assault"
const SOURCE_BOOK_ID := "000000031"
const SOURCE_BOOK_VERSION := "1.2"
const ABILITY_POWER_FROM_PAIN_ID := "000008507"
const DETACHMENT_SKYSPLINTER_ID := "000000831"

const DETACHMENTS := {
	"skysplinter-assault": {
		"id": "skysplinter-assault",
		"source_id": "000000831",
		"name": "Skysplinter Assault",
		"dp": 2,
		"force_dispositions": ["reconnaissance"],
		"rule_name": "Rain of Cruelty",
		"supported": true,
	},
	"reapers-wager": {
		"id": "reapers-wager",
		"source_id": "000000993",
		"name": "Reaper’s Wager",
		"dp": 3,
		"force_dispositions": ["purge-the-foe", "priority-assets"],
		"rule_name": "Callous Competition",
		"supported": true,
	},
	"realspace-raiders": {
		"id": "realspace-raiders",
		"source_id": "000000804",
		"name": "Realspace Raiders",
		"dp": 2,
		"force_dispositions": ["priority-assets"],
		"rule_name": "Alliance of Agony",
		"supported": true,
	},
	"spectacle-of-spite": {
		"id": "spectacle-of-spite",
		"source_id": "000001113",
		"name": "Spectacle of Spite",
		"dp": 2,
		"force_dispositions": ["purge-the-foe"],
		"rule_name": "Combat Drugs",
		"supported": true,
	},
	"covenite-coterie": {
		"id": "covenite-coterie",
		"source_id": "000001114",
		"name": "Covenite Coterie",
		"dp": 2,
		"force_dispositions": ["take-and-hold"],
		"rule_name": "Stitchflesh Abominations",
		"supported": true,
	},
	"kabalite-cartel": {
		"id": "kabalite-cartel",
		"source_id": "000001115",
		"name": "Kabalite Cartel",
		"dp": 2,
		"force_dispositions": ["disruption"],
		"rule_name": "Murderous Agenda",
		"supported": true,
	},
	"exhibition-of-slaughter": {
		"id": "exhibition-of-slaughter",
		"source_id": "000001185",
		"name": "Exhibition of Slaughter",
		"dp": 1,
		"force_dispositions": ["reconnaissance"],
		"rule_name": "Exacting Cruelty",
		"supported": true,
	},
	"kabalite-agonysts": {
		"id": "kabalite-agonysts",
		"source_id": "000001186",
		"name": "Kabalite Agonysts",
		"dp": 1,
		"force_dispositions": ["disruption"],
		"rule_name": "Contracted Harvest",
		"supported": true,
	},
	"tools-of-torment": {
		"id": "tools-of-torment",
		"source_id": "000001187",
		"name": "Tools of Torment",
		"dp": 1,
		"force_dispositions": ["take-and-hold"],
		"rule_name": "Darkest Artifice",
		"supported": true,
	},
}

const ENHANCEMENT_ELIGIBLE_SLUGS := ["archon", "succubus", "haemonculus"]

const SUPPORTED_DETACHMENT_CAPABILITIES := [
	"skysplinter-assault", "reapers-wager", "realspace-raiders", "spectacle-of-spite",
	"covenite-coterie", "kabalite-cartel", "exhibition-of-slaughter",
	"kabalite-agonysts", "tools-of-torment",
]

const ENHANCEMENTS := {
	"phantasmal-smoke": {
		"id": "000010576002",
		"name": "Phantasmal Smoke",
		"cost": 15,
		"detachment": DETACHMENT_ID,
		"allowed_slugs": ENHANCEMENT_ELIGIBLE_SLUGS,
		"description": "DRUKHARI model only. While wholly within 6\" of a friendly Drukhari Transport, models in the bearer's unit have Stealth and Benefit of Cover against ranged attacks.",
	},
	"sadistic-fulcrum": {
		"id": "000010576003",
		"name": "Sadistic Fulcrum",
		"cost": 15,
		"detachment": DETACHMENT_ID,
		"allowed_slugs": ENHANCEMENT_ELIGIBLE_SLUGS,
		"description": "DRUKHARI model only. When you spend 1 Pain token to Empower the bearer's unit in the Shooting phase, select one friendly Drukhari Transport within 6\"; until end of phase, it re-rolls Hit rolls.",
	},
	"spiteful-raider": {
		"id": "000010576004",
		"name": "Spiteful Raider",
		"cost": 10,
		"detachment": DETACHMENT_ID,
		"allowed_slugs": ENHANCEMENT_ELIGIBLE_SLUGS,
		"description": "DRUKHARI model only. Each time the bearer's unit destroys an enemy unit in the Fight phase while that enemy unit was within range of an objective marker, gain 1 additional Pain token.",
	},
	"nightmare-shroud": {
		"id": "000010576005",
		"name": "Nightmare Shroud",
		"cost": 20,
		"detachment": DETACHMENT_ID,
		"allowed_slugs": ENHANCEMENT_ELIGIBLE_SLUGS,
		"description": "DRUKHARI model only. When the bearer's unit disembarks from a Transport, until end of turn enemy units cannot use Fire Overwatch against it.",
	},
	"dark-vitality": {
		"id": "000010574002",
		"name": "Dark Vitality",
		"cost": 20,
		"detachment": "realspace-raiders",
		"allowed_slugs": ENHANCEMENT_ELIGIBLE_SLUGS,
		"description": "DRUKHARI model only. Bearer's unit is always Empowered without spending Pain tokens.",
	},
	"labyrinthine-cunning": {
		"id": "000010574003",
		"name": "Labyrinthine Cunning",
		"cost": 25,
		"detachment": "realspace-raiders",
		"allowed_slugs": ["archon"],
		"description": "Archon only. Start of your Command phase: spend 1 Pain token for 1CP, or roll D6 (4+: gain 1CP).",
	},
	"eye-of-spite": {
		"id": "000010574004",
		"name": "Eye of Spite",
		"cost": 15,
		"detachment": "realspace-raiders",
		"allowed_slugs": ["succubus"],
		"description": "Succubus only. +1 Attacks and AP to bearer's melee weapons (+2 instead if spending 1 Pain token when fighting).",
	},
	"crucible-of-malediction": {
		"id": "000010574005",
		"name": "Crucible of Malediction",
		"cost": 15,
		"detachment": "realspace-raiders",
		"allowed_slugs": ["haemonculus"],
		"description": "Haemonculus only. Once per battle in Shooting, force Battle-shock within 12\" (-1 if spending 1 Pain token; 3 MW on failed PSYKER).",
	},
	"archraider": {
		"id": "000009781002",
		"name": "Archraider",
		"cost": 15,
		"detachment": "reapers-wager",
		"allowed_slugs": ENHANCEMENT_ELIGIBLE_SLUGS,
		"description": "Harlequins or Drukhari model only. In the Declare Battle Formations step, if the bearer starts the battle embarked within a Dedicated Transport, that DEDICATED TRANSPORT has the Scouts 9\" ability.",
	},
	"webway-walker": {
		"id": "000009781003",
		"name": "Webway Walker",
		"cost": 15,
		"detachment": "reapers-wager",
		"allowed_slugs": ENHANCEMENT_ELIGIBLE_SLUGS,
		"description": "Harlequins or Drukhari model only. Models in the bearer’s unit have the Deep Strike ability. Each time the bearer’s unit is set up on the battlefield using the Deep Strike ability, if that unit is currently losing the wager, until the end of the turn, you can re-roll Charge rolls made for that unit.",
	},
	"conductor-of-torment": {
		"id": "000009781005",
		"name": "Conductor of Torment",
		"cost": 20,
		"detachment": "reapers-wager",
		"allowed_slugs": ENHANCEMENT_ELIGIBLE_SLUGS,
		"description": "Drukhari model only. In your Command phase, you can do one of the following: If your DRUKHARI units are currently losing the wager, you can gain 1 Pain token. If you do, DRUKHARI units from your army are now winning the wager.If your DRUKHARI units are currently winning the wager, you can discard 1 Pain token. If you do, Harlequins units from your army are now winning the wager.",
	},
	"pharmacophex": {
		"id": "000010580002",
		"name": "Pharmacophex",
		"cost": 15,
		"detachment": "spectacle-of-spite",
		"allowed_slugs": ["succubus"],
		"description": "Succubus model only. At the start of your Command phase, after selecting which Combat Drugs will be active for your army, roll one D6 and consult the Combat Drugs list. The result rolled applies to the bearer’s unit until the start of your next Command phase in addition to any other Combat Drugs that are active for your army. If you randomly select one that is already active for your army, it has no additional effect.",
	},
	"chronoshard": {
		"id": "000010580003",
		"name": "Chronoshard",
		"cost": 15,
		"detachment": "spectacle-of-spite",
		"allowed_slugs": ["succubus"],
		"description": "Succubus model only. Once per battle, at the start of the Fight phase, the bearer can use this Enhancement. If it does, until the end of the phase, models in the bearer’s unit have the Fights First ability.",
	},
	"periapt-of-torments": {
		"id": "000010580004",
		"name": "Periapt of Torments",
		"cost": 25,
		"detachment": "spectacle-of-spite",
		"allowed_slugs": ["succubus"],
		"description": "Succubus model only. Enemy units cannot use the Fire Overwatch Stratagem to shoot at the bearer’s unit.",
	},
	"morghennas-curse": {
		"id": "000010580005",
		"name": "Morghenna’s Curse",
		"cost": 20,
		"detachment": "spectacle-of-spite",
		"allowed_slugs": ["succubus"],
		"description": "Succubus model only. Improve the Armour Penetration and Damage characteristics of the bearers melee weapons by 1.",
	},
	"master-regenesist": {
		"id": "000010584002",
		"name": "Master Regenesist",
		"cost": 25,
		"detachment": "covenite-coterie",
		"allowed_slugs": ["haemonculus"],
		"description": "Haemonculus model only. Each time the bearer uses its Fleshcraft ability, you can return up to D3+3 destroyed Bodyguard models to the bearer’s unit instead of D3+1.",
	},
	"master-nemesine": {
		"id": "000010584003",
		"name": "Master Nemesine",
		"cost": 5,
		"detachment": "covenite-coterie",
		"allowed_slugs": ["haemonculus"],
		"description": "Haemonculus model only. The bearer’s weapons have the [anti-beast 2+] and [anti-monster 4+] abilities.",
	},
	"master-artisan": {
		"id": "000010584004",
		"name": "Master Artisan",
		"cost": 20,
		"detachment": "covenite-coterie",
		"allowed_slugs": ["haemonculus"],
		"description": "Haemonculus model only. Add 1 to the bearers Wounds characteristic and add 1 to the Toughness characteristic of models in the bearer’s unit.",
	},
	"master-repugnomancer-aura": {
		"id": "000010584005",
		"name": "Master Repugnomancer (Aura)",
		"cost": 15,
		"detachment": "covenite-coterie",
		"allowed_slugs": ["haemonculus"],
		"description": "Haemonculus model only. Add 3\" to the range of the bearer’s Fear Incarnate ability, and each time a friendly Drukhari unit within 9\" of the bearer fails a Battle-shock test or is destroyed, roll one D6: on a 4+, you gain 1 Pain token.",
	},
	"leechbite-plate": {
		"id": "000010588002",
		"name": "Leechbite Plate",
		"cost": 5,
		"detachment": "kabalite-cartel",
		"allowed_slugs": ["archon"],
		"description": "Archon model only. The bearer has a Save characteristic of 3+. At the start of either player’s Command phase, you can spend 1 Pain token: if you do, the bearer regains all of its lost wounds.",
	},
	"webway-awl": {
		"id": "000010588003",
		"name": "Webway Awl",
		"cost": 25,
		"detachment": "kabalite-cartel",
		"allowed_slugs": ["archon"],
		"description": "Archon model only. Models in the bearer’s unit have the Deep Strike ability, and you can target the bearer’s unit with the Rapid Ingress Stratagem for 0CP.",
	},
	"informant-network": {
		"id": "000010588004",
		"name": "Informant Network",
		"cost": 30,
		"detachment": "kabalite-cartel",
		"allowed_slugs": ["archon"],
		"description": "Archon model only. At the start of the Declare Battle Formations step, select up to three Kabalite Warriors and/or Hand of the Archon units from your army; those units gain the Infiltrators ability.",
	},
	"towering-arrogance": {
		"id": "000010588005",
		"name": "Towering Arrogance",
		"cost": 20,
		"detachment": "kabalite-cartel",
		"allowed_slugs": ["archon"],
		"description": "Archon model only. While the bearer is leading a unit, improve the Leadership and Objective Control characteristics of models in that unit by 1.",
	},
	"periapt-of-torments-exhibition-of-slaughter": {
		"id": "000011032002",
		"name": "Periapt of Torments",
		"cost": 20,
		"detachment": "exhibition-of-slaughter",
		"allowed_slugs": ["succubus"],
		"description": "SUCCUBUS model only. Enemy units cannot target this unit with snap shooting attacks.",
	},
	"hyperstimm-trafficker": {
		"id": "000011032003",
		"name": "Hyperstimm Trafficker",
		"cost": 20,
		"detachment": "exhibition-of-slaughter",
		"allowed_slugs": ["succubus"],
		"description": "SUCCUBUS model only. This unit has +1 T.",
	},
	"towering-arrogance-kabalite-agonysts": {
		"id": "000011036002",
		"name": "Towering Arrogance",
		"cost": 15,
		"detachment": "kabalite-agonysts",
		"allowed_slugs": ["archon"],
		"description": "ARCHON model only. This unit has: +1 Ld and OC.",
	},
	"contempt-for-rivals": {
		"id": "000011036003",
		"name": "Contempt for Rivals",
		"cost": 20,
		"detachment": "kabalite-agonysts",
		"allowed_slugs": ["archon"],
		"description": "ARCHON model only. This unit’s attacks have [PRECISION].",
	},
	"gnarlskin-experimentor": {
		"id": "000011040002",
		"name": "Gnarlskin Experimentor",
		"cost": 20,
		"detachment": "tools-of-torment",
		"allowed_slugs": ["haemonculus"],
		"description": "HAEMONCULUS model only. Attacks that target this unit with a S greater than your unit’s T have -1 to wound rolls.",
	},
	"elixir-of-the-corpse-courts": {
		"id": "000011040003",
		"name": "Elixir of the Corpse Courts",
		"cost": 15,
		"detachment": "tools-of-torment",
		"allowed_slugs": ["cronos", "talos"],
		"description": "CRONOS/TALOS unit only. This unit has 5+ InSv.",
	},
}

const STRATAGEMS := {
	"vicious-blades": {
		"id": "000010577002",
		"name": "Vicious Blades",
		"cost": 1,
		"type": "Strategic Ploy",
		"phase": "fight",
		"detachment": DETACHMENT_ID,
	},
	"wraithlike-retreat": {
		"id": "000010577003",
		"name": "Wraithlike Retreat",
		"cost": 1,
		"type": "Strategic Ploy",
		"phase": "fight",
		"detachment": DETACHMENT_ID,
	},
	"pounce-on-the-prey": {
		"id": "000010577004",
		"name": "Pounce on the Prey",
		"cost": 1,
		"type": "Strategic Ploy",
		"phase": "movement",
		"detachment": DETACHMENT_ID,
	},
	"skyborne-annihilation": {
		"id": "000010577005",
		"name": "Skyborne Annihilation",
		"cost": 1,
		"type": "Battle Tactic",
		"phase": "shooting",
		"detachment": DETACHMENT_ID,
	},
	"swooping-mockery": {
		"id": "000010577006",
		"name": "Swooping Mockery",
		"cost": 1,
		"type": "Strategic Ploy",
		"phase": "movement",
		"detachment": DETACHMENT_ID,
	},
	"night-shield": {
		"id": "000010577007",
		"name": "Night Shield",
		"cost": 1,
		"type": "Wargear",
		"phase": "shooting",
		"detachment": DETACHMENT_ID,
	},
	"insensible-to-pain": {
		"id": "000010575002",
		"name": "INSENSIBLE TO PAIN",
		"cost": 2,
		"type": "Battle Tactic",
		"phase": "shooting_or_fight",
		"detachment": "realspace-raiders",
	},
	"instinctive-spite": {
		"id": "000010575004",
		"name": "INSTINCTIVE SPITE",
		"cost": 1,
		"type": "Battle Tactic",
		"phase": "shooting_or_fight",
		"detachment": "realspace-raiders",
	},
	"eager-for-the-kill": {
		"id": "000010575006",
		"name": "EAGER FOR THE KILL",
		"cost": 1,
		"type": "Strategic Ploy",
		"phase": "movement",
		"detachment": "realspace-raiders",
	},
	"fighting-shadows": {
		"id": "000010575003",
		"name": "FIGHTING SHADOWS",
		"cost": 1,
		"type": "Strategic Ploy",
		"phase": "shooting_or_fight",
		"detachment": "realspace-raiders",
	},
	"dark-harvest": {
		"id": "000010575005",
		"name": "DARK HARVEST",
		"cost": 1,
		"type": "Battle Tactic",
		"phase": "fight",
		"detachment": "realspace-raiders",
	},
	"raid-and-fade": {
		"id": "000010575007",
		"name": "RAID AND FADE",
		"cost": 2,
		"type": "Strategic Ploy",
		"phase": "shooting",
		"detachment": "realspace-raiders",
	},
	"murderers-circus": {
		"id": "000009782004",
		"name": "MURDERER’S CIRCUS",
		"cost": 1,
		"type": "Reaper’s Wager – Battle Tactic Stratagem",
		"phase": "fight",
		"detachment": "reapers-wager",
	},
	"malicious-frenzy": {
		"id": "000009782002",
		"name": "MALICIOUS FRENZY",
		"cost": 1,
		"type": "Reaper’s Wager – Battle Tactic Stratagem",
		"phase": "shooting",
		"detachment": "reapers-wager",
	},
	"shorten-the-odds": {
		"id": "000009782005",
		"name": "SHORTEN THE ODDS",
		"cost": 1,
		"type": "Reaper’s Wager – Strategic Ploy Stratagem",
		"phase": "movement",
		"detachment": "reapers-wager",
	},
	"dance-macabre": {
		"id": "000009782007",
		"name": "DANCE MACABRE",
		"cost": 2,
		"type": "Reaper’s Wager – Strategic Ploy Stratagem",
		"phase": "movement",
		"detachment": "reapers-wager",
	},
	"scintillating-tempo": {
		"id": "000009782006",
		"name": "SCINTILLATING TEMPO",
		"cost": 1,
		"type": "Reaper’s Wager – Strategic Ploy Stratagem",
		"phase": "movement",
		"detachment": "reapers-wager",
	},
	"fateful-role": {
		"id": "000009782003",
		"name": "FATEFUL ROLE",
		"cost": 1,
		"type": "Reaper’s Wager – Strategic Ploy Stratagem",
		"phase": "fight",
		"detachment": "reapers-wager",
	},
	"a-challenge-met": {
		"id": "000010581006",
		"name": "A CHALLENGE MET",
		"cost": 2,
		"type": "Spectacle of Spite – Battle Tactic Stratagem",
		"phase": "movement",
		"detachment": "spectacle-of-spite",
	},
	"acrobatic-display": {
		"id": "000010581007",
		"name": "ACROBATIC DISPLAY",
		"cost": 1,
		"type": "Spectacle of Spite – Battle Tactic Stratagem",
		"phase": "shooting",
		"detachment": "spectacle-of-spite",
	},
	"deadly-debut": {
		"id": "000010581003",
		"name": "DEADLY DEBUT",
		"cost": 1,
		"type": "Spectacle of Spite – Battle Tactic Stratagem",
		"phase": "fight",
		"detachment": "spectacle-of-spite",
	},
	"preternatural-agility": {
		"id": "000010581005",
		"name": "PRETERNATURAL AGILITY",
		"cost": 1,
		"type": "Spectacle of Spite – Strategic Ploy Stratagem",
		"phase": "movement",
		"detachment": "spectacle-of-spite",
	},
	"feigned-weakness": {
		"id": "000010581004",
		"name": "FEIGNED WEAKNESS",
		"cost": 1,
		"type": "Spectacle of Spite – Strategic Ploy Stratagem",
		"phase": "movement",
		"detachment": "spectacle-of-spite",
	},
	"berserk-fugue": {
		"id": "000010581002",
		"name": "BERSERK FUGUE",
		"cost": 2,
		"type": "Spectacle of Spite – Strategic Ploy Stratagem",
		"phase": "fight",
		"detachment": "spectacle-of-spite",
	},
	"connoisseurs-of-pain": {
		"id": "000010585006",
		"name": "CONNOISSEURS OF PAIN",
		"cost": 1,
		"type": "Covenite Coterie – Battle Tactic Stratagem",
		"phase": "shooting",
		"detachment": "covenite-coterie",
	},
	"poisoners-art": {
		"id": "000010585004",
		"name": "POISONER’S ART",
		"cost": 1,
		"type": "Covenite Coterie – Epic Deed Stratagem",
		"phase": "fight",
		"detachment": "covenite-coterie",
	},
	"symphony-of-suffering": {
		"id": "000010585003",
		"name": "SYMPHONY OF SUFFERING",
		"cost": 1,
		"type": "Covenite Coterie – Epic Deed Stratagem",
		"phase": "fight",
		"detachment": "covenite-coterie",
	},
	"postmortality": {
		"id": "000010585002",
		"name": "POSTMORTALITY",
		"cost": 1,
		"type": "Covenite Coterie – Epic Deed Stratagem",
		"phase": "any",
		"detachment": "covenite-coterie",
	},
	"enfolding-nightmare": {
		"id": "000010585007",
		"name": "ENFOLDING NIGHTMARE",
		"cost": 1,
		"type": "Covenite Coterie – Strategic Ploy Stratagem",
		"phase": "shooting",
		"detachment": "covenite-coterie",
	},
	"distillers-of-fear": {
		"id": "000010585005",
		"name": "DISTILLERS OF FEAR",
		"cost": 2,
		"type": "Covenite Coterie – Strategic Ploy Stratagem",
		"phase": "fight",
		"detachment": "covenite-coterie",
	},
	"taken-alive": {
		"id": "000010589003",
		"name": "TAKEN ALIVE",
		"cost": 1,
		"type": "Kabalite Cartel – Battle Tactic Stratagem",
		"phase": "fight",
		"detachment": "kabalite-cartel",
	},
	"making-a-point": {
		"id": "000010589006",
		"name": "MAKING A POINT",
		"cost": 1,
		"type": "Kabalite Cartel – Battle Tactic Stratagem",
		"phase": "shooting",
		"detachment": "kabalite-cartel",
	},
	"tailored-toxins": {
		"id": "000010589004",
		"name": "TAILORED TOXINS",
		"cost": 1,
		"type": "Kabalite Cartel – Epic Deed Stratagem",
		"phase": "shooting",
		"detachment": "kabalite-cartel",
	},
	"enemies-without-number": {
		"id": "000010589005",
		"name": "ENEMIES WITHOUT NUMBER",
		"cost": 1,
		"type": "Kabalite Cartel – Epic Deed Stratagem",
		"phase": "command",
		"detachment": "kabalite-cartel",
	},
	"double-cross": {
		"id": "000010589002",
		"name": "DOUBLE-CROSS",
		"cost": 1,
		"type": "Kabalite Cartel – Strategic Ploy Stratagem",
		"phase": "fight",
		"detachment": "kabalite-cartel",
	},
	"deadly-deceivers": {
		"id": "000010589007",
		"name": "DEADLY DECEIVERS",
		"cost": 1,
		"type": "Kabalite Cartel – Strategic Ploy Stratagem",
		"phase": "shooting",
		"detachment": "kabalite-cartel",
	},
	"acrobatic-display-exhibition-of-slaughter": {
		"id": "000011033004",
		"name": "ACROBATIC DISPLAY",
		"cost": 1,
		"type": "Exhibition of Slaughter Stratagem",
		"phase": "shooting",
		"detachment": "exhibition-of-slaughter",
	},
	"planned-strikes": {
		"id": "000011033002",
		"name": "PLANNED STRIKES",
		"cost": 1,
		"type": "Exhibition of Slaughter Stratagem",
		"phase": "fight",
		"detachment": "exhibition-of-slaughter",
	},
	"sculpting-the-stage": {
		"id": "000011033003",
		"name": "SCULPTING THE STAGE",
		"cost": 1,
		"type": "Exhibition of Slaughter Stratagem",
		"phase": "movement",
		"detachment": "exhibition-of-slaughter",
	},
	"prioritised-victim": {
		"id": "000011037002",
		"name": "PRIORITISED VICTIM",
		"cost": 1,
		"type": "Kabalite Agonysts Stratagem",
		"phase": "shooting",
		"detachment": "kabalite-agonysts",
	},
	"killers-from-the-dark-spires": {
		"id": "000011037004",
		"name": "KILLERS FROM THE DARK SPIRES",
		"cost": 1,
		"type": "Kabalite Agonysts Stratagem",
		"phase": "shooting",
		"detachment": "kabalite-agonysts",
	},
	"shadows-reach": {
		"id": "000011037003",
		"name": "SHADOWS’ REACH",
		"cost": 1,
		"type": "Kabalite Agonysts Stratagem",
		"phase": "shooting",
		"detachment": "kabalite-agonysts",
	},
	"urgent-metamorphosis": {
		"id": "000011041004",
		"name": "URGENT METAMORPHOSIS",
		"cost": 1,
		"type": "Tools of Torment Stratagem",
		"phase": "movement",
		"detachment": "tools-of-torment",
	},
	"salting-the-wound": {
		"id": "000011041002",
		"name": "SALTING THE WOUND",
		"cost": 1,
		"type": "Tools of Torment Stratagem",
		"phase": "fight",
		"detachment": "tools-of-torment",
	},
	"dividends-of-agony": {
		"id": "000011041003",
		"name": "DIVIDENDS OF AGONY",
		"cost": 1,
		"type": "Tools of Torment Stratagem",
		"phase": "fight",
		"detachment": "tools-of-torment",
	},
}

const PAIN_TIMINGS := {
	"command": ["haemonculus"],
	"movement": ["venom", "reavers", "scourges-with-shardcarbines"],
	"shooting": [
		"archon", "kabalite-warriors", "raider", "razorwing-jetfighter",
		"voidraven-bomber", "scourges-with-heavy-weapons", "cronos",
		"ravager", "lady-malys", "hand-of-the-archon",
	],
	"charge": ["succubus", "wyches"],
	"fight": [
		"archon", "lelith-hesperax", "drazhar", "kabalite-warriors",
		"incubi", "mandrakes", "wracks", "hellions", "talos", "cronos",
		"lady-malys", "hand-of-the-archon",
	],
}

static func is_drukhari_model(unit: Dictionary) -> bool:
	var def_id := str(unit.get("definition_id", ""))
	if def_id.begins_with("40kdc:11e:drukhari:"):
		return true
	for kw: Variant in unit.get("keywords", []):
		if str(kw).strip_edges().to_upper() == "DRUKHARI":
			return true
	return false

static func is_drukhari_player(state: Dictionary, player: int) -> bool:
	var found_drukhari := false
	for model: int in state.get("units", {}):
		var unit: Dictionary = state.units[model]
		if int(unit.get("owner", -1)) != player:
			continue
		if is_drukhari_model(unit):
			found_drukhari = true
		else:
			return false
	return found_drukhari

static func _model_slug(unit: Dictionary) -> String:
	return str(unit.get("definition_id", "")).get_slice(":", 3)

static func _living_squad_models(state: Dictionary, squad: int, battlefield_only: bool = false) -> Array[int]:
	var result: Array[int] = []
	for model: int in state.get("units", {}):
		var unit: Dictionary = state.units[model]
		if int(unit.get("squad", -1)) != squad or int(unit.get("wounds", 0)) <= 0:
			continue
		if battlefield_only and (not bool(unit.get("on_battlefield", true)) or int(unit.get("embarked_transport", -1)) >= 0):
			continue
		result.append(model)
	result.sort()
	return result

static func _squad_has_slug(state: Dictionary, squad: int, slug: String) -> bool:
	for model: int in _living_squad_models(state, squad):
		if _model_slug(state.units[model]) == slug:
			return true
	return false

static func _squad_has_keyword(state: Dictionary, squad: int, keyword: String) -> bool:
	var expected := keyword.strip_edges().to_upper()
	for model: int in _living_squad_models(state, squad):
		for kw: Variant in state.units[model].get("keywords", []):
			if str(kw).strip_edges().to_upper() == expected:
				return true
	return false

static func _model_has_keyword(unit: Dictionary, keyword: String) -> bool:
	var expected := keyword.strip_edges().to_upper()
	for kw: Variant in unit.get("keywords", []):
		if str(kw).strip_edges().to_upper() == expected:
			return true
	return false

static func _phase_key(state: Dictionary) -> String:
	return "%d:%s" % [int(state.get("turn", 0)), str(state.get("phase", ""))]

static func enhancement_allowed_for_unit(enhancement_id: String, definition_id: String, keywords: Array = []) -> bool:
	if not ENHANCEMENTS.has(enhancement_id):
		return false
	var slug := definition_id.get_slice(":", 3) if definition_id.contains(":") else definition_id
	var rec: Dictionary = ENHANCEMENTS[enhancement_id]
	var allowed: Variant = rec.get("allowed_slugs", ENHANCEMENT_ELIGIBLE_SLUGS)
	if allowed is Array and slug not in allowed:
		return false
	if allowed is Array and ("cronos" in allowed or "talos" in allowed):
		return true
	var upper_kws: Array[String] = []
	for kw: Variant in keywords:
		upper_kws.append(str(kw).strip_edges().to_upper())
	if not upper_kws.is_empty():
		if "EPIC HERO" in upper_kws or "CHARACTER" not in upper_kws:
			return false
	return true

static func _squad_has_enhancement(state: Dictionary, squad: int, enhancement_id: String) -> bool:
	if not state.get("squads", {}).has(squad):
		return false
	if str(state.squads[squad].get("enhancement_id", "")) == enhancement_id:
		return not _living_squad_models(state, squad).is_empty()
	for model: int in _living_squad_models(state, squad):
		if str(state.units[model].get("enhancement_id", "")) == enhancement_id:
			return true
	return false

static func _squad_owner(state: Dictionary, squad: int) -> int:
	return int(state.get("squads", {}).get(squad, {}).get("owner", -1))

# ---------------------------------------------------------------------------
# Secondary detachments (Track B)
# ---------------------------------------------------------------------------

static func set_wager_winner(state: Dictionary, owner: int, winner: String) -> Dictionary:
	if not enabled(state) or not has_detachment(state, owner, "reapers-wager"):
		return {"error": "Callous Competition requires Reaper's Wager."}
	if winner not in ["drukhari", "harlequins"]:
		return {"error": "Wager winner must be drukhari or harlequins."}
	var dr := _ensure_state(state)
	dr["wager"] = dr.get("wager", {})
	dr.wager[owner] = winner
	return {"ok": true, "winner": winner}

static func wager_winner(state: Dictionary, owner: int) -> String:
	return str(state.get("drukhari_rules", {}).get("wager", {}).get(owner, "drukhari"))

static func wager_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "reapers-wager")

static func select_combat_drug(state: Dictionary, owner: int, drug: String) -> Dictionary:
	if not enabled(state) or not has_detachment(state, owner, "spectacle-of-spite"):
		return {"error": "Combat Drugs require the Spectacle of Spite detachment."}
	if drug not in ["adrenalight", "hypex", "serpentin", "painbringer", "grave-lotus", "splintermind"]:
		return {"error": "Unknown Combat Drug: %s" % drug}
	var dr := _ensure_state(state)
	dr["combat_drugs"] = dr.get("combat_drugs", {})
	dr.combat_drugs[owner] = drug
	return {"ok": true, "drug": drug}

static func combat_drug_active(state: Dictionary, owner: int, drug: String) -> bool:
	return str(state.get("drukhari_rules", {}).get("combat_drugs", {}).get(owner, "")) == drug

static func stitchflesh_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "covenite-coterie") \
		and _squad_has_keyword(state, squad, "HAEMONCULUS COVENS")

static func select_contract(state: Dictionary, owner: int, contract: String, target_squad: int) -> Dictionary:
	if not enabled(state) or not has_detachment(state, owner, "kabalite-cartel"):
		return {"error": "Murderous Agenda requires the Kabalite Cartel detachment."}
	if contract not in ["trophy-hunters", "sow-fear-and-terror", "show-of-strength"]:
		return {"error": "Unknown Contract: %s" % contract}
	var dr := _ensure_state(state)
	dr["contract"] = dr.get("contract", {})
	dr.contract[owner] = {"contract": contract, "target": target_squad}
	return {"ok": true, "contract": contract, "target": target_squad}

static func contract_active(state: Dictionary, owner: int) -> String:
	var record: Variant = state.get("drukhari_rules", {}).get("contract", {}).get(owner, null)
	return str(record.get("contract", "")) if record is Dictionary else ""

static func exacting_cruelty_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "exhibition-of-slaughter") \
		and _squad_has_keyword(state, squad, "WYCH CULT")

static func contracted_harvest_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "kabalite-agonysts") \
		and (_squad_has_keyword(state, squad, "BLADES FOR HIRE") or _squad_has_keyword(state, squad, "KABAL"))

static func darkest_artifice_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "tools-of-torment") \
		and (_squad_has_keyword(state, squad, "CRONOS") or _squad_has_keyword(state, squad, "TALOS"))

static func _ensure_subdict(parent: Dictionary, key: String) -> Dictionary:
	var val: Variant = parent.get(key)
	if not val is Dictionary:
		parent[key] = {}
	return parent[key]

static func _ensure_state(state: Dictionary) -> Dictionary:
	var raw: Variant = state.get("drukhari_rules")
	var dr: Dictionary = raw if raw is Dictionary else {}
	if not dr.has("implementation"):
		dr["implementation"] = ID
	for key: String in [
		"detachments", "pain_tokens", "empowered", "disembarked",
		"sadistic_fulcrum", "skyborne_annihilation", "pounce_on_the_prey",
		"vicious_blades", "night_shield", "wraithlike_retreat", "swooping_mockery",
		"nowhere_to_run", "nowhere_to_hide", "agonising_suppression",
		"murderous_crossfire", "thrilling_spectacle", "soul_trap_empowered",
		"shadowfield_broken", "devious_mastermind_used_round", "overlord_used",
		"mind_like_steel_trap_used_turn", "experimental_enhancements",
		"command_awarded_turn", "pain_adept_rolled_turn", "alliance_of_agony_awarded",
	]:
		_ensure_subdict(dr, key)
	if not (dr.get("owners") is Array):
		dr["owners"] = []
	if not (dr.get("stratagem_uses") is Array):
		dr["stratagem_uses"] = []
	if not (dr.get("events") is Array):
		dr["events"] = []
	state["drukhari_rules"] = dr
	return dr

static func enable(state: Dictionary, detachments_by_owner: Dictionary = {}) -> Dictionary:
	if state.has("error"):
		return state
	var dr := _ensure_state(state)
	var owners: Array[int] = []
	for existing: Variant in dr.get("owners", []):
		if int(existing) not in owners:
			owners.append(int(existing))
	for player in [1, 2]:
		if detachments_by_owner.has(player) or is_drukhari_player(state, player):
			if player not in owners:
				owners.append(player)
			var raw_req: Variant = detachments_by_owner.get(player, detachments_by_owner.get(str(player), dr.detachments.get(player, DETACHMENT_ID)))
			var req_ids: Array[String] = DetachmentStateScript.normalize_ids(raw_req)
			var chosen: String = req_ids[0] if not req_ids.is_empty() else str(raw_req)
			if chosen.is_empty() or not DETACHMENTS.has(chosen):
				chosen = DETACHMENT_ID
			if req_ids.size() > 1:
				DetachmentStateScript.register_owner_detachments(state, player, req_ids)
			dr.detachments[player] = chosen
			if not dr.pain_tokens.has(player):
				dr.pain_tokens[player] = 0
			var all_dets := DetachmentStateScript.owner_detachments(state, player, chosen)
			for det_id: String in all_dets:
				if SUPPORTED_DETACHMENT_CAPABILITIES.has(det_id) and DETACHMENTS.has(det_id):
					Capabilities.admit(state, det_id, str(DETACHMENTS[det_id].get("source_id", ID)))
			if "realspace-raiders" in all_dets:
				if not bool(dr.alliance_of_agony_awarded.get(player, false)):
					dr.alliance_of_agony_awarded[player] = true
					var bonus_pain := _alliance_of_agony_bonus(state, player)
					if bonus_pain > 0:
						dr.pain_tokens[player] = maxi(0, int(dr.pain_tokens.get(player, 0)) + bonus_pain)
	owners.sort()
	dr["owners"] = owners
	DatasheetAbilities.admit_all(state)
	return state

static func _player_has_unit_match(state: Dictionary, player: int, slug: String, keyword: String) -> bool:
	for model: int in state.get("units", {}):
		var u: Dictionary = state.units[model]
		if int(u.get("owner", -1)) != player or int(u.get("wounds", 0)) <= 0:
			continue
		if _model_slug(u) == slug or _model_has_keyword(u, keyword):
			return true
	return false

static func _alliance_of_agony_bonus(state: Dictionary, player: int) -> int:
	var tokens := 0
	if _player_has_unit_match(state, player, "archon", "ARCHON") and _player_has_unit_match(state, player, "kabalite-warriors", "KABALITE WARRIORS"):
		tokens += 2
	if _player_has_unit_match(state, player, "succubus", "SUCCUBUS") and _player_has_unit_match(state, player, "wyches", "WYCHES"):
		tokens += 2
	if _player_has_unit_match(state, player, "haemonculus", "HAEMONCULUS") and _player_has_unit_match(state, player, "wracks", "WRACKS"):
		tokens += 2
	return tokens

static func realspace_raiders_active(state: Dictionary, player: int) -> bool:
	return player_enabled(state, player) and has_detachment(state, player, "realspace-raiders")

static func enabled(state: Dictionary) -> bool:
	var dr: Variant = state.get("drukhari_rules")
	return dr is Dictionary and str(dr.get("implementation", "")) == ID

static func player_enabled(state: Dictionary, player: int) -> bool:
	if not enabled(state):
		return false
	return player in state.drukhari_rules.get("owners", []) or is_drukhari_player(state, player)

static func detachment_for(state: Dictionary, player: int) -> String:
	if not enabled(state):
		return ""
	return str(state.drukhari_rules.get("detachments", {}).get(player, DETACHMENT_ID))

static func detachments_for(state: Dictionary, player: int) -> Array[String]:
	var primary := detachment_for(state, player)
	if primary.is_empty():
		return []
	return DetachmentStateScript.owner_detachments(state, player, primary)

static func has_detachment(state: Dictionary, player: int, detachment_id: String) -> bool:
	var primary := detachment_for(state, player)
	if primary.is_empty():
		return false
	return DetachmentStateScript.has_detachment(state, player, detachment_id, primary)

static func skysplinter_active(state: Dictionary, player: int) -> bool:
	return player_enabled(state, player) and has_detachment(state, player, DETACHMENT_ID)

static func pain_tokens(state: Dictionary, player: int) -> int:
	if not enabled(state):
		return 0
	return maxi(0, int(state.drukhari_rules.get("pain_tokens", {}).get(player, 0)))

static func add_pain_tokens(state: Dictionary, player: int, delta: int) -> int:
	var dr := _ensure_state(state)
	var current := maxi(0, int(dr.pain_tokens.get(player, 0)))
	var updated := maxi(0, current + delta)
	dr.pain_tokens[player] = updated
	return updated

static func _record_event(state: Dictionary, message: String) -> void:
	var dr := _ensure_state(state)
	dr.events.append(message)

static func _distance_between_squads(state: Dictionary, left: int, right: int) -> float:
	var best := INF
	for m1: int in _living_squad_models(state, left, true):
		for m2: int in _living_squad_models(state, right, true):
			best = minf(best, Geometry.edge(state.units[m1], state.units[m2]))
	return best

static func _near_any_objective(state: Dictionary, squad: int) -> bool:
	var objectives: Array = state.get("mission", {}).get("objectives", [])
	for objective: Dictionary in objectives:
		for model: int in _living_squad_models(state, squad, true):
			if Objectives.in_range(state.units[model], objective):
				return true
	return false

static func _within_range_of_drukhari_transport(state: Dictionary, squad: int, player: int, max_distance: float = 6.0) -> bool:
	var living := _living_squad_models(state, squad, true)
	if living.is_empty():
		return false
	for transport_model: int in state.get("units", {}):
		var transport: Dictionary = state.units[transport_model]
		if int(transport.get("owner", -1)) != player or int(transport.get("wounds", 0)) <= 0:
			continue
		if not bool(transport.get("on_battlefield", true)) or int(transport.get("embarked_transport", -1)) >= 0:
			continue
		if not (is_drukhari_model(transport) and _model_has_keyword(transport, "TRANSPORT")):
			continue
		var all_wholly := true
		for m: int in living:
			var dist := Geometry.edge(state.units[m], transport)
			var base_diam := float(state.units[m].get("radius", 0.0)) * 2.0
			if dist + base_diam > max_distance + Geometry.EPSILON:
				all_wholly = false
				break
		if all_wholly:
			return true
	return false

static func _nearby_cronos_pain_engine(state: Dictionary, target_squad: int, player: int) -> Array[int]:
	var cronos_squads: Array[int] = []
	for squad_id_raw: Variant in state.get("squads", {}):
		var sq := int(squad_id_raw)
		if int(state.squads[sq].get("owner", -1)) != player:
			continue
		if not _squad_has_slug(state, sq, "cronos"):
			continue
		var in_range := false
		for cm: int in _living_squad_models(state, sq, true):
			for tm: int in _living_squad_models(state, target_squad, true):
				if Geometry.edge(state.units[cm], state.units[tm]) <= 9.0 + Geometry.EPSILON:
					in_range = true
					break
			if in_range:
				break
		if in_range:
			cronos_squads.append(sq)
	return cronos_squads

static func _cronos_has_model_without_vortex(state: Dictionary, cronos_squad: int) -> bool:
	for cm: int in _living_squad_models(state, cronos_squad, true):
		if _model_slug(state.units[cm]) == "cronos" and not bool(state.units[cm].get("drukhari_spirit_vortex", false)):
			return true
	return false

static func squad_pain_slugs(state: Dictionary, squad: int) -> Array[String]:
	var result: Array[String] = []
	for model: int in _living_squad_models(state, squad):
		var slug := _model_slug(state.units[model])
		if slug not in result:
			result.append(slug)
	return result

static func can_empower(state: Dictionary, player: int, squad: int, phase_override: String = "") -> String:
	if not player_enabled(state, player):
		return "Power from Pain is not enabled for this player."
	if not state.get("squads", {}).has(squad) or int(state.squads[squad].get("owner", -1)) != player:
		return "Select a friendly Drukhari unit."
	if _living_squad_models(state, squad).is_empty():
		return "Destroyed units cannot be Empowered."
	if not _squad_has_keyword(state, squad, "DRUKHARI"):
		return "Only DRUKHARI units can be Empowered."
	if pain_tokens(state, player) < 1:
		return "Not enough Pain tokens in your Pain token pool."
	var phase := str(state.get("phase", "")) if phase_override.is_empty() else phase_override
	var pkey := "%d:%s" % [int(state.get("turn", 0)), phase]
	if str(state.drukhari_rules.get("empowered", {}).get(squad, {}).get("phase_key", "")) == pkey:
		return "This unit is already Empowered this phase."
	var phase_slugs: Array = PAIN_TIMINGS.get(phase, [])
	var matching := false
	for slug: String in squad_pain_slugs(state, squad):
		if slug in phase_slugs:
			matching = true
			break
	if not matching:
		return "No Pain ability on this unit applies in the %s phase." % phase
	return ""

static func empower(state: Dictionary, player: int, squad: int, options: Dictionary = {}, roller: Callable = Callable()) -> Dictionary:
	var dr := _ensure_state(state)
	var phase := str(options.get("phase", state.get("phase", "")))
	var err := can_empower(state, player, squad, phase)
	if not err.is_empty():
		return {"error": err}
	var slugs := squad_pain_slugs(state, squad)
	var wracks_mode := str(options.get("experimental_enhancements", "three"))
	if "wracks" in slugs and phase == "fight" and wracks_mode not in ["three", "four_hazardous"]:
		return {"error": "Experimental Enhancements requires choosing 3 Attacks ('three') or 4 Attacks with Hazardous ('four_hazardous')."}
	var malys_mode := str(options.get("poisoned_tongue", "sustained-hits"))
	if "lady-malys" in slugs and phase in ["shooting", "fight"] and malys_mode not in ["sustained-hits", "lethal-hits"]:
		return {"error": "Archon of the Poisoned Tongue requires choosing 'sustained-hits' or 'lethal-hits'."}

	add_pain_tokens(state, player, -1)
	var pkey := "%d:%s" % [int(state.get("turn", 0)), phase]
	dr.empowered[squad] = {"phase_key": pkey, "owner": player, "slugs": slugs}
	if "wracks" in slugs and phase == "fight":
		dr.experimental_enhancements[squad] = {"phase_key": pkey, "mode": wracks_mode}
	if "lady-malys" in slugs and phase in ["shooting", "fight"]:
		dr.empowered[squad]["poisoned_tongue"] = malys_mode

	# Sadistic Fulcrum Enhancement: Empowering bearer's unit in Shooting also buffs 1 Transport within 6".
	if phase == "shooting" and _squad_has_enhancement(state, squad, "sadistic-fulcrum"):
		var target_transport := int(options.get("sadistic_fulcrum_transport", -1))
		if target_transport < 0:
			for cand_sq: Variant in state.get("squads", {}):
				var tsq := int(cand_sq)
				if int(state.squads[tsq].get("owner", -1)) != player:
					continue
				if _squad_has_keyword(state, tsq, "DRUKHARI") and _squad_has_keyword(state, tsq, "TRANSPORT") and _distance_between_squads(state, squad, tsq) <= 6.0 + Geometry.EPSILON:
					target_transport = tsq
					break
		if target_transport >= 0 and state.squads.has(target_transport) and _distance_between_squads(state, squad, target_transport) <= 6.0 + Geometry.EPSILON:
			dr.sadistic_fulcrum[target_transport] = {"phase_key": pkey, "owner": player}

	# Cronos Pain Engine (Aura): on 5+ (+1 if >=1 Cronos lacks Spirit Vortex) when Empowering within 9", gain 1 Pain token.
	var pain_engine_refunded := 0
	var pain_engine_roll := 0
	var cronos_units := _nearby_cronos_pain_engine(state, squad, player)
	if not cronos_units.is_empty() and roller.is_valid():
		var die: Variant = roller.call()
		if die is int and die >= 1 and die <= 6:
			var bonus := 1 if _cronos_has_model_without_vortex(state, cronos_units[0]) else 0
			pain_engine_roll = die
			if die + bonus >= 5:
				add_pain_tokens(state, player, 1)
				pain_engine_refunded = 1

	_record_event(state, "%s Empowered through Power from Pain." % str(state.squads[squad].get("name", "Drukhari unit")))
	return {
		"error": "",
		"tokens": pain_tokens(state, player),
		"pain_engine_roll": pain_engine_roll,
		"pain_engine_refunded": pain_engine_refunded,
	}

static func is_empowered(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	var rec: Dictionary = state.drukhari_rules.get("empowered", {}).get(squad, {})
	return not rec.is_empty() and str(rec.get("phase_key", "")) == _phase_key(state)

static func start_command_phase(state: Dictionary, owner: int, roller: Callable = Callable()) -> Dictionary:
	if not player_enabled(state, owner):
		return {"error": "", "gained": 0}
	var dr := _ensure_state(state)
	var turn := int(state.get("turn", 0))
	var gained := 0
	if int(dr.command_awarded_turn.get(owner, -1)) != turn:
		dr.command_awarded_turn[owner] = turn
		add_pain_tokens(state, owner, 1)
		gained += 1
		_record_event(state, "Player %d gains 1 Pain token at the start of their Command phase." % owner)
	# Haemonculus Pain Adept: 4+ on D6 grants +1 Pain token if living on battlefield
	var has_pain_adept := false
	for model: int in state.get("units", {}):
		var u: Dictionary = state.units[model]
		if int(u.get("owner", -1)) == owner and _model_slug(u) == "haemonculus" and int(u.get("wounds", 0)) > 0 and bool(u.get("on_battlefield", true)) and int(u.get("embarked_transport", -1)) < 0:
			has_pain_adept = true
			break
	var pain_adept_roll := 0
	if has_pain_adept and int(dr.pain_adept_rolled_turn.get(owner, -1)) != turn and roller.is_valid():
		var die: Variant = roller.call()
		if die is int and die >= 1 and die <= 6:
			dr.pain_adept_rolled_turn[owner] = turn
			pain_adept_roll = die
			if die >= 4:
				add_pain_tokens(state, owner, 1)
				gained += 1
				_record_event(state, "Pain Adept (%d) grants Player %d +1 Pain token." % [die, owner])
	# Clear expired debuffs/effects whose owner just started Command phase
	return {"error": "", "gained": gained, "pain_adept_roll": pain_adept_roll, "tokens": pain_tokens(state, owner)}

static func end_command(state: Dictionary) -> void:
	if not enabled(state):
		return
	var current_turn := int(state.get("turn", 0))
	var current_owner := int(state.get("active", -1))
	for target_key: Variant in state.drukhari_rules.get("nowhere_to_run", {}).keys():
		var entry: Dictionary = state.drukhari_rules.nowhere_to_run[target_key]
		if int(entry.get("owner", -1)) == current_owner and int(entry.get("turn", -1)) < current_turn:
			state.drukhari_rules.nowhere_to_run.erase(target_key)
	for target_key: Variant in state.drukhari_rules.get("agonising_suppression", {}).keys():
		var entry: Dictionary = state.drukhari_rules.agonising_suppression[target_key]
		if int(entry.get("owner", -1)) == current_owner and int(entry.get("turn", -1)) < current_turn:
			state.drukhari_rules.agonising_suppression.erase(target_key)

static func end_turn(state: Dictionary) -> void:
	if not enabled(state):
		return
	var current_turn := int(state.get("turn", 0))
	for key: Variant in state.drukhari_rules.get("disembarked", {}).keys():
		if int(state.drukhari_rules.disembarked[key].get("turn", -1)) <= current_turn:
			state.drukhari_rules.disembarked.erase(key)

static func record_enemy_destroyed(state: Dictionary, killer_owner: int, killer_squad: int = -1, target_squad: int = -1, target_on_objective: bool = false) -> int:
	if not player_enabled(state, killer_owner):
		return 0
	var gained := 1
	if killer_squad >= 0:
		if _squad_has_slug(state, killer_squad, "talos"):
			gained += 1
		if str(state.get("phase", "")) == "fight" and _squad_has_enhancement(state, killer_squad, "spiteful-raider"):
			var near_obj := target_on_objective or (target_squad >= 0 and _near_any_objective(state, target_squad))
			if near_obj:
				gained += 1
	add_pain_tokens(state, killer_owner, gained)
	_record_event(state, "Player %d gains %d Pain token(s) for destroying an enemy unit." % [killer_owner, gained])
	return gained

static func record_enemy_battle_shock_failed(state: Dictionary, shocked_squad: int) -> int:
	if not enabled(state) or not state.get("squads", {}).has(shocked_squad):
		return 0
	var shocked_owner := int(state.squads[shocked_squad].get("owner", -1))
	var awarded := 0
	for player in [1, 2]:
		if player != shocked_owner and player_enabled(state, player):
			add_pain_tokens(state, player, 1)
			awarded += 1
			_record_event(state, "Player %d gains 1 Pain token from enemy failed Battle-shock test." % player)
	return awarded

static func mark_disembarked(state: Dictionary, squad: int, transport_model: int = -1, shock: bool = false, assault: bool = false) -> void:
	if not state.get("squads", {}).has(squad):
		return
	var owner := int(state.squads[squad].get("owner", -1))
	if not player_enabled(state, owner):
		return
	var dr := _ensure_state(state)
	dr.disembarked[squad] = {
		"turn": int(state.get("turn", 0)),
		"owner": owner,
		"transport_model": transport_model,
		"shock": shock,
		"assault": assault,
	}

static func has_disembarked_this_turn(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	var current_turn := int(state.get("turn", 0))
	var rec: Dictionary = state.drukhari_rules.get("disembarked", {}).get(squad, {})
	if not rec.is_empty() and int(rec.get("turn", -1)) == current_turn:
		return true
	return int(state.get("squads", {}).get(squad, {}).get("disembarked_turn", -1)) == current_turn

static func rain_of_cruelty_active(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not state.get("squads", {}).has(squad):
		return false
	var owner := int(state.squads[squad].get("owner", -1))
	if not skysplinter_active(state, owner):
		return false
	return _squad_has_keyword(state, squad, "DRUKHARI") and has_disembarked_this_turn(state, squad)

static func blocks_fire_overwatch(state: Dictionary, target_squad: int) -> bool:
	if not enabled(state) or not state.get("squads", {}).has(target_squad):
		return false
	return has_disembarked_this_turn(state, target_squad) and _squad_has_enhancement(state, target_squad, "nightmare-shroud")

static func phantasmal_smoke_active(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not state.get("squads", {}).has(squad):
		return false
	if not _squad_has_enhancement(state, squad, "phantasmal-smoke"):
		return false
	var owner := int(state.squads[squad].get("owner", -1))
	return _within_range_of_drukhari_transport(state, squad, owner, 6.0)

static func unit_has_stealth(state: Dictionary, squad: int) -> bool:
	return phantasmal_smoke_active(state, squad)

static func unit_has_cover(state: Dictionary, squad: int) -> bool:
	return phantasmal_smoke_active(state, squad)

static func skyborne_annihilation_level(state: Dictionary, squad: int) -> int:
	if not enabled(state):
		return 0
	var rec: Dictionary = state.drukhari_rules.get("skyborne_annihilation", {}).get(squad, {})
	if rec.is_empty() or str(rec.get("phase_key", "")) != _phase_key(state):
		return 0
	return int(rec.get("level", 1))

static func can_reroll_advance(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	return (is_empowered(state, squad) and _squad_has_slug(state, squad, "succubus")) or (_squad_has_slug(state, squad, "raider") and _raider_has_passengers(state, squad))

static func can_reroll_charge(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	return (is_empowered(state, squad) and _squad_has_slug(state, squad, "succubus")) or (_squad_has_slug(state, squad, "raider") and _raider_has_passengers(state, squad))

static func _raider_has_passengers(state: Dictionary, raider_squad: int) -> bool:
	for m: int in _living_squad_models(state, raider_squad, true):
		for passenger: Dictionary in state.get("units", {}).values():
			if int(passenger.get("embarked_transport", -1)) == m and int(passenger.get("wounds", 0)) > 0:
				return true
	return false

static func matchless_swiftness_advance_bonus(state: Dictionary, squad: int) -> int:
	if is_empowered(state, squad) and _squad_has_slug(state, squad, "reavers"):
		return 8
	return 0

static func charge_after_advance(state: Dictionary, squad: int) -> bool:
	return is_empowered(state, squad) and _squad_has_slug(state, squad, "wyches")

static func charge_after_fallback(state: Dictionary, squad: int) -> bool:
	return is_empowered(state, squad) and _squad_has_slug(state, squad, "wyches")

static func swooping_descent_deep_strike_range(state: Dictionary, squad: int) -> float:
	if is_empowered(state, squad) and _squad_has_slug(state, squad, "scourges-with-shardcarbines"):
		return 6.0
	return 8.0

static func fights_first(state: Dictionary, squad: int) -> bool:
	if _living_squad_models(state, squad, true).is_empty():
		return false
	return _squad_has_slug(state, squad, "lelith-hesperax")

static func drazhar_pile_in_distance(state: Dictionary, squad: int) -> float:
	if state.get("squads", {}).get(squad, {}).get("attached", false) and _squad_has_slug(state, squad, "drazhar"):
		return 6.0
	return 3.0

static func invulnerable_save_override(state: Dictionary, unit: Dictionary, melee: bool) -> int:
	if not is_drukhari_model(unit):
		return 0
	var squad := int(unit.get("squad", -1))
	var slug := _model_slug(unit)
	var model_id := int(unit.get("id", -1))
	if model_id < 0:
		for candidate_id: int in state.get("units", {}):
			if is_same(state.units[candidate_id], unit):
				model_id = candidate_id
				break
	if model_id < 0:
		for candidate_id: int in state.get("units", {}):
			if state.units[candidate_id] == unit:
				model_id = candidate_id
				break
	if slug == "archon":
		var broken: Dictionary = state.get("drukhari_rules", {}).get("shadowfield_broken", {})
		if model_id >= 0 and bool(broken.get(model_id, false)):
			return 0
		return 2
	if slug == "lelith-hesperax" and model_id >= 0:
		var ts: Dictionary = state.get("drukhari_rules", {}).get("thrilling_spectacle", {}).get(model_id, {})
		if str(ts.get("phase_key", "")) == _phase_key(state) and str(state.get("phase", "")) == "fight":
			return 3
	if enabled(state):
		var ns: Dictionary = state.drukhari_rules.get("night_shield", {}).get(squad, {})
		if str(ns.get("phase_key", "")) == _phase_key(state) and str(state.get("phase", "")) == "shooting":
			return 4
	if slug == "wyches" and melee:
		return 4
	if enabled(state) and _squad_has_enhancement(state, squad, "elixir-of-the-corpse-courts"):
		return 5
	return 0

static func record_archon_wound_lost(state: Dictionary, model_id: int, is_mortal: bool = false) -> bool:
	if is_mortal or not state.get("units", {}).has(model_id):
		return false
	if _model_slug(state.units[model_id]) != "archon":
		return false
	var dr := _ensure_state(state)
	dr.shadowfield_broken[model_id] = true
	return true

static func activate_thrilling_spectacle(state: Dictionary, model_id: int) -> String:
	if not state.get("units", {}).has(model_id) or _model_slug(state.units[model_id]) != "lelith-hesperax":
		return "Thrilling Spectacle requires Lelith Hesperax."
	if str(state.get("phase", "")) != "fight":
		return "Thrilling Spectacle is used at the start of the Fight phase."
	var dr := _ensure_state(state)
	var prev: Dictionary = dr.thrilling_spectacle.get(model_id, {})
	if bool(prev.get("used", false)):
		return "Lelith Hesperax has already used Thrilling Spectacle this battle."
	dr.thrilling_spectacle[model_id] = {"used": true, "phase_key": _phase_key(state)}
	return ""

static func record_archon_melee_kill(state: Dictionary, model_id: int) -> void:
	if state.get("units", {}).has(model_id) and bool(state.units[model_id].get("drukhari_archon_soul_trap", false)):
		var dr := _ensure_state(state)
		dr.soul_trap_empowered[model_id] = true

static func nowhere_to_run_move_penalty(state: Dictionary, squad: int) -> int:
	if not enabled(state):
		return 0
	var rec: Dictionary = state.drukhari_rules.get("nowhere_to_run", {}).get(squad, {})
	return -2 if not rec.is_empty() else 0

static func nowhere_to_run_charge_penalty(state: Dictionary, squad: int) -> int:
	if not enabled(state):
		return 0
	var rec: Dictionary = state.drukhari_rules.get("nowhere_to_run", {}).get(squad, {})
	return -2 if not rec.is_empty() else 0

static func mark_nowhere_to_run(state: Dictionary, shooter_owner: int, target_squad: int) -> void:
	var dr := _ensure_state(state)
	dr.nowhere_to_run[target_squad] = {"owner": shooter_owner, "turn": int(state.get("turn", 0))}

static func mark_nowhere_to_hide(state: Dictionary, target_squad: int) -> void:
	var dr := _ensure_state(state)
	dr.nowhere_to_hide[target_squad] = {"phase_key": _phase_key(state)}

static func ignores_cover_for_target(state: Dictionary, target_squad: int) -> bool:
	if not enabled(state):
		return false
	var rec: Dictionary = state.drukhari_rules.get("nowhere_to_hide", {}).get(target_squad, {})
	return not rec.is_empty() and str(rec.get("phase_key", "")) == _phase_key(state)

static func mark_agonising_suppression(state: Dictionary, shooter_owner: int, target_squad: int) -> void:
	var dr := _ensure_state(state)
	dr.agonising_suppression[target_squad] = {"owner": shooter_owner, "turn": int(state.get("turn", 0))}

static func mark_murderous_crossfire(state: Dictionary, owner: int, target_squad: int) -> String:
	var dr := _ensure_state(state)
	var prev: Dictionary = dr.murderous_crossfire.get(target_squad, {})
	if int(prev.get("turn", -1)) == int(state.get("turn", 0)):
		return "This target was already affected by Murderous Crossfire this turn."
	dr.murderous_crossfire[target_squad] = {"owner": owner, "phase_key": _phase_key(state), "turn": int(state.get("turn", 0))}
	return ""

static func hit_bonus(state: Dictionary, squad: int, _model: int, target: int, melee: bool) -> int:
	if not enabled(state):
		return 0
	var mod := 0
	# Agonising Suppression penalty on attacking squad
	if not state.drukhari_rules.get("agonising_suppression", {}).get(squad, {}).is_empty():
		mod -= 1
	# Incubi Tormentors (+1 melee Hit vs Battle-shocked target)
	if melee and _squad_has_slug(state, squad, "incubi") and state.get("squads", {}).get(target, {}).get("battle_shocked", false):
		mod += 1
	# Razorwing Jetfighter Ground Attack Craft (+1 ranged Hit vs non-FLY)
	if not melee and _squad_has_slug(state, squad, "razorwing-jetfighter") and not _squad_has_keyword(state, target, "FLY"):
		mod += 1
	return mod

static func _target_below_starting_strength(state: Dictionary, target: int) -> bool:
	var sq: Dictionary = state.get("squads", {}).get(target, {})
	var start := int(sq.get("starting_strength", 0))
	if start <= 0:
		return false
	var alive_count := _living_squad_models(state, target).size()
	if start == 1:
		for m: int in _living_squad_models(state, target):
			return int(state.units[m].get("wounds", 0)) < int(state.units[m].get("max_wounds", 1))
	return alive_count < start

static func _target_at_starting_strength(state: Dictionary, target: int) -> bool:
	return not _target_below_starting_strength(state, target)

static func _target_below_half_strength(state: Dictionary, target: int) -> bool:
	var sq: Dictionary = state.get("squads", {}).get(target, {})
	var start := int(sq.get("starting_strength", 0))
	if start <= 0:
		return false
	var alive := _living_squad_models(state, target)
	if start == 1:
		for m: int in alive:
			return int(state.units[m].get("wounds", 0)) < float(state.units[m].get("max_wounds", 1)) / 2.0
	return float(alive.size()) < float(start) / 2.0

static func hit_reroll(state: Dictionary, squad: int, model: int, target: int, melee: bool, weapon_keywords: Dictionary = {}) -> String:
	if not enabled(state):
		return "none"
	var empowered_now := is_empowered(state, squad)
	if empowered_now and _squad_has_slug(state, squad, "archon"):
		return "all"
	if not melee and empowered_now and _squad_has_slug(state, squad, "scourges-with-heavy-weapons"):
		return "all"
	if not melee and empowered_now and _squad_has_slug(state, squad, "raider") and _raider_has_passengers(state, squad):
		for kw: Variant in weapon_keywords:
			if str(kw).begins_with("anti-"):
				return "all"
	if not melee:
		var sf: Dictionary = state.drukhari_rules.get("sadistic_fulcrum", {}).get(squad, {})
		if not sf.is_empty() and str(sf.get("phase_key", "")) == _phase_key(state):
			return "all"
	if _squad_has_slug(state, squad, "ravager") and _target_at_starting_strength(state, target):
		return "all"
	if state.get("units", {}).has(model):
		var mslug := _model_slug(state.units[model])
		if melee and mslug == "succubus" and _squad_has_keyword(state, target, "CHARACTER"):
			return "all"
		if mslug == "drazhar" and _target_below_starting_strength(state, target):
			return "all"
	if wager_applies(state, squad):
		return "ones"
	return "none"

static func wound_reroll(state: Dictionary, squad: int, model: int, target: int, melee: bool) -> String:
	if not enabled(state):
		return "none"
	if is_empowered(state, squad) and _squad_has_slug(state, squad, "kabalite-warriors"):
		return "all" if _near_any_objective(state, target) else "ones"
	if state.get("units", {}).has(model):
		var mslug := _model_slug(state.units[model])
		if melee and mslug == "succubus" and _squad_has_keyword(state, target, "CHARACTER"):
			return "all"
		if mslug == "drazhar" and _target_below_half_strength(state, target):
			return "all"
	return "none"

static func attacker_wound_modifier(state: Dictionary, squad: int, melee: bool) -> int:
	if not enabled(state):
		return 0
	if melee and is_empowered(state, squad) and _squad_has_slug(state, squad, "drazhar"):
		return 1
	return 0

static func melee_attack_bonus(state: Dictionary, model_id: int, weapon: Dictionary) -> int:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return 0
	var unit: Dictionary = state.units[model_id]
	if not is_drukhari_model(unit) or (weapon.get("attacks") is String):
		return 0
	var base_attacks := int(weapon.get("attacks", 0))
	var squad := int(unit.get("squad", -1))
	var mslug := _model_slug(unit)
	var bonus := 0
	if mslug == "lelith-hesperax" and str(state.get("phase", "")) == "fight":
		var ts: Dictionary = state.drukhari_rules.get("thrilling_spectacle", {}).get(model_id, {})
		if str(ts.get("phase_key", "")) == _phase_key(state):
			return 12 - base_attacks
	if mslug == "archon" and bool(unit.get("drukhari_archon_soul_trap", false)):
		bonus += 2 if bool(state.drukhari_rules.get("soul_trap_empowered", {}).get(model_id, false)) else 1
	if is_empowered(state, squad) and str(state.get("phase", "")) == "fight":
		if _squad_has_slug(state, squad, "wracks") and not _model_has_keyword(unit, "CHARACTER"):
			var ee: Dictionary = state.drukhari_rules.get("experimental_enhancements", {}).get(squad, {})
			if str(ee.get("phase_key", "")) == _phase_key(state):
				if str(ee.get("mode", "")) == "four_hazardous":
					return (4 - base_attacks) + bonus
				if str(ee.get("mode", "")) == "three":
					return (3 - base_attacks) + bonus
		if _squad_has_slug(state, squad, "hellions"):
			bonus += 1
	if combat_drug_active(state, int(unit.get("owner", -1)), "adrenalight") \
			and _squad_has_keyword(state, squad, "WYCH CULT"):
		bonus += 1
	return bonus

static func apply_weapon_bonuses(state: Dictionary, squad: int, model: int, target: int, melee: bool, profile: Dictionary) -> void:
	if not enabled(state) or not state.get("units", {}).has(model):
		return
	var unit: Dictionary = state.units[model]
	if not is_drukhari_model(unit):
		return
	var mslug := _model_slug(unit)
	var owner := int(unit.get("owner", -1))
	var empowered_now := is_empowered(state, squad)
	var kw: Dictionary = profile.get("keywords", {})
	var weapon_name := str(profile.get("name", "")).to_lower()

	# Rain of Cruelty (Skysplinter Assault disembarked this turn)
	if rain_of_cruelty_active(state, squad):
		if not melee:
			kw["ignores-cover"] = true
		else:
			kw["lance"] = true

	# Skyborne Annihilation (Shooting stratagem)
	if not melee:
		var sa_level := skyborne_annihilation_level(state, squad)
		if sa_level > 0:
			kw["sustained-hits"] = maxi(int(kw.get("sustained-hits", 0)), sa_level)

	# Murderous Crossfire debuff on target (+1 AP on friendly Drukhari ranged attacks)
	if not melee:
		var mc: Dictionary = state.drukhari_rules.get("murderous_crossfire", {}).get(target, {})
		if not mc.is_empty() and int(mc.get("owner", -1)) == owner and str(mc.get("phase_key", "")) == _phase_key(state):
			profile["ap"] = int(profile.get("ap", 0)) - 1

	# Lelith Brides of Death (Empowered Fight)
	if melee and empowered_now and _squad_has_slug(state, squad, "lelith-hesperax"):
		profile["strength"] = int(profile.get("strength", 0)) + 1
		profile["ap"] = int(profile.get("ap", 0)) - 1

	# Lelith Thrilling Spectacle
	if melee and mslug == "lelith-hesperax":
		var ts: Dictionary = state.drukhari_rules.get("thrilling_spectacle", {}).get(model, {})
		if str(ts.get("phase_key", "")) == _phase_key(state):
			profile["attacks"] = 12

	# Succubus Storm of Blades (while leading a unit)
	if melee and state.get("squads", {}).get(squad, {}).get("attached", false) and _squad_has_slug(state, squad, "succubus"):
		kw["sustained-hits"] = maxi(int(kw.get("sustained-hits", 0)), 1)

	# Archon Soul Trap (+1 A/+1 S, +2 A/+2 S after first melee kill)
	if melee and mslug == "archon" and bool(unit.get("drukhari_archon_soul_trap", false)):
		var trap_bonus := 2 if bool(state.drukhari_rules.get("soul_trap_empowered", {}).get(model, false)) else 1
		if not (profile.get("attacks") is String):
			profile["attacks"] = int(profile.get("attacks", 0)) + trap_bonus
		profile["strength"] = int(profile.get("strength", 0)) + trap_bonus

	# Incubi Decapitating Strikes (Empowered Fight vs INFANTRY)
	if melee and empowered_now and _squad_has_slug(state, squad, "incubi") and _squad_has_keyword(state, target, "INFANTRY"):
		kw["devastating-wounds"] = true

	# Wracks Experimental Enhancements (Empowered Fight, non-CHARACTER models)
	if melee and empowered_now and _squad_has_slug(state, squad, "wracks") and not _model_has_keyword(unit, "CHARACTER"):
		var ee: Dictionary = state.drukhari_rules.get("experimental_enhancements", {}).get(squad, {})
		if str(ee.get("phase_key", "")) == _phase_key(state):
			if str(ee.get("mode", "")) == "four_hazardous":
				profile["attacks"] = 4
				kw["hazardous"] = true
			elif str(ee.get("mode", "")) == "three":
				profile["attacks"] = 3

	# Hellions Battlefield Butchery (Empowered Fight)
	if melee and empowered_now and _squad_has_slug(state, squad, "hellions"):
		if not (profile.get("attacks") is String):
			profile["attacks"] = int(profile.get("attacks", 0)) + 1
		profile["strength"] = int(profile.get("strength", 0)) + 1

	# Talos Devoted to Pain (2 macro-scalpels -> Twin-linked)
	if melee and mslug == "talos" and weapon_name.begins_with("macro-scalpel") and bool(unit.get("drukhari_talos_two_scalpels", false)):
		kw["twin-linked"] = true

	# Reavers Grav-talon (AP -2 and Lethal Hits on bearer's melee weapons)
	if melee and mslug == "reavers" and bool(unit.get("drukhari_grav_talon", false)):
		profile["ap"] = mini(int(profile.get("ap", 0)), -2)
		kw["lethal-hits"] = true

	# Lady Malys Archon of the Poisoned Tongue (Empowered Shooting or Fight)
	if empowered_now and _squad_has_slug(state, squad, "lady-malys"):
		var mode := str(state.drukhari_rules.empowered.get(squad, {}).get("poisoned_tongue", "sustained-hits"))
		if mode == "lethal-hits":
			kw["lethal-hits"] = true
		else:
			kw["sustained-hits"] = maxi(int(kw.get("sustained-hits", 0)), 1)

	# Hand of the Archon Assassins' Poisons (Empowered Shooting or Fight, excl. blast pistol/blaster/dark lance)
	if empowered_now and _squad_has_slug(state, squad, "hand-of-the-archon"):
		if not (weapon_name.begins_with("blast pistol") or weapon_name == "blaster" or weapon_name.begins_with("dark lance")):
			kw["lethal-hits"] = true
			kw["precision"] = true

	if melee and combat_drug_active(state, owner, "grave-lotus") and _squad_has_keyword(state, squad, "WYCH CULT"):
		profile["strength"] = int(profile.get("strength", 0)) + 1
	if melee and exacting_cruelty_applies(state, squad) \
			and not _squad_has_keyword(state, target, "MONSTER") and not _squad_has_keyword(state, target, "VEHICLE"):
		kw["lethal-hits"] = true
	if not melee and contracted_harvest_applies(state, squad) \
			and not _squad_has_keyword(state, target, "MONSTER") and not _squad_has_keyword(state, target, "VEHICLE"):
		kw["sustained-hits"] = maxi(int(kw.get("sustained-hits", 0)), 1)

	profile["keywords"] = kw

static func move_bonus(state: Dictionary, squad: int) -> float:
	if not enabled(state):
		return 0.0
	var owner := _squad_owner(state, squad)
	if combat_drug_active(state, owner, "hypex") and _squad_has_keyword(state, squad, "WYCH CULT"):
		return 2.0
	return 0.0

static func defender_wound_modifier(state: Dictionary, target_squad: int, strength: int, _toughness: int, _melee: bool) -> int:
	if not enabled(state):
		return 0
	if stitchflesh_applies(state, target_squad) or darkest_artifice_applies(state, target_squad):
		return -1 if strength > _toughness else 0
	return 0

static func stratagem_cp_discount(state: Dictionary, player: int, squad: int) -> int:
	if not player_enabled(state, player):
		return 0
	if not _squad_has_slug(state, squad, "archon"):
		return 0
	var last_round := int(state.drukhari_rules.get("devious_mastermind_used_round", {}).get(player, -1))
	return 1 if last_round != int(state.get("round", 0)) else 0

static func consume_stratagem_cp_discount(state: Dictionary, player: int, squad: int) -> void:
	if stratagem_cp_discount(state, player, squad) > 0:
		var dr := _ensure_state(state)
		dr.devious_mastermind_used_round[player] = int(state.get("round", 0))

static func can_use_stratagem(state: Dictionary, player: int, squad: int, stratagem_id: String, target_squad: int = -1) -> String:
	if not player_enabled(state, player):
		return "Drukhari rules are not enabled for this player."
	if not STRATAGEMS.has(stratagem_id):
		return "Unknown Drukhari stratagem."
	var spec: Dictionary = STRATAGEMS[stratagem_id]
	var wanted_detachment := str(spec.get("detachment", ""))
	if not wanted_detachment.is_empty() and not has_detachment(state, player, wanted_detachment):
		return "Stratagem requires the %s detachment." % wanted_detachment.capitalize()
	if not state.get("squads", {}).has(squad) or int(state.squads[squad].get("owner", -1)) != player:
		return "Select a valid friendly unit."
	if bool(state.squads[squad].get("battle_shocked", false)):
		return "A Battle-shocked unit cannot be targeted by friendly stratagems."
	var phase := str(state.get("phase", ""))
	if phase != str(spec.phase):
		return "%s can only be used in the %s phase." % [str(spec.name), str(spec.phase).capitalize()]
	var active := int(state.get("active", -1))
	if stratagem_id in ["pounce-on-the-prey", "skyborne-annihilation"] and active != player:
		return "%s can only be used in your own turn." % str(spec.name)
	if stratagem_id in ["swooping-mockery", "night-shield"] and active == player:
		return "%s can only be used in your opponent's turn." % str(spec.name)

	var pkey := _phase_key(state)
	for use: Dictionary in state.drukhari_rules.get("stratagem_uses", []):
		if int(use.get("player", -1)) == player and str(use.get("phase_key", "")) == pkey:
			if str(use.get("stratagem", "")) == stratagem_id:
				return "%s has already been used this phase." % str(spec.name)
			if int(use.get("squad", -1)) == squad:
				return "This unit has already been targeted by a Drukhari stratagem this phase."

	var cp_cost := maxi(0, int(spec.cost) - stratagem_cp_discount(state, player, squad))
	if int(state.get("cp", {}).get(player, 0)) < cp_cost:
		return "Not enough CP (%d required)." % cp_cost

	if stratagem_id == "vicious-blades":
		if not (_squad_has_keyword(state, squad, "DRUKHARI") and _squad_has_keyword(state, squad, "TRANSPORT")):
			return "Vicious Blades targets a DRUKHARI TRANSPORT unit."
		if target_squad >= 0 and (not state.squads.has(target_squad) or int(state.squads[target_squad].get("owner", -1)) == player):
			return "Select an enemy target."
	elif stratagem_id == "wraithlike-retreat":
		if not (_squad_has_keyword(state, squad, "DRUKHARI") and _squad_has_keyword(state, squad, "INFANTRY")):
			return "Wraithlike Retreat targets a DRUKHARI INFANTRY unit."
	elif stratagem_id == "pounce-on-the-prey":
		if not (_squad_has_keyword(state, squad, "DRUKHARI") and _squad_has_keyword(state, squad, "INFANTRY")):
			return "Pounce on the Prey targets a DRUKHARI INFANTRY unit."
		if not has_disembarked_this_turn(state, squad):
			return "Target unit must have disembarked from a Transport this phase."
	elif stratagem_id == "skyborne-annihilation":
		if not _squad_has_keyword(state, squad, "DRUKHARI"):
			return "Skyborne Annihilation targets a DRUKHARI unit."
		if not has_disembarked_this_turn(state, squad) or bool(state.squads[squad].get("shot", false)):
			return "Skyborne Annihilation requires an unshot Drukhari unit that disembarked this turn."
	elif stratagem_id == "swooping-mockery":
		if not (_squad_has_keyword(state, squad, "DRUKHARI") and _squad_has_keyword(state, squad, "TRANSPORT")):
			return "Swooping Mockery targets a DRUKHARI TRANSPORT."
		if target_squad >= 0 and _distance_between_squads(state, squad, target_squad) > 8.0 + Geometry.EPSILON:
			return "Enemy unit must be within 8\" of the Transport."
	elif stratagem_id == "night-shield":
		if not (_squad_has_keyword(state, squad, "DRUKHARI") and _squad_has_keyword(state, squad, "VEHICLE")):
			return "Night Shield targets a DRUKHARI VEHICLE unit."
	return ""

static func activate_stratagem(state: Dictionary, player: int, squad: int, stratagem_id: String, target_squad: int = -1, roller: Callable = Callable()) -> Dictionary:
	var err := can_use_stratagem(state, player, squad, stratagem_id, target_squad)
	if not err.is_empty():
		return {"error": err}
	var dr := _ensure_state(state)
	var spec: Dictionary = STRATAGEMS[stratagem_id]
	var discount := stratagem_cp_discount(state, player, squad)
	var cp_cost := maxi(0, int(spec.cost) - discount)
	state.cp[player] = int(state.get("cp", {}).get(player, 0)) - cp_cost
	if discount > 0 and int(spec.cost) > 0:
		consume_stratagem_cp_discount(state, player, squad)
	var pkey := _phase_key(state)
	dr.stratagem_uses.append({"player": player, "squad": squad, "stratagem": stratagem_id, "phase_key": pkey, "turn": int(state.get("turn", 0))})
	# Persistent per-squad bucket consumed by StratagemEffects for cards mapped
	# to shared combat/movement primitives (phase_key keeps stale phases inert).
	if not dr.get("active_stratagems") is Dictionary:
		dr["active_stratagems"] = {}
	var active_stratagems: Dictionary = dr.active_stratagems
	if not active_stratagems.get(squad) is Dictionary:
		active_stratagems[squad] = {}
	active_stratagems[squad][stratagem_id] = {"turn": int(state.get("turn", 0)), "phase": str(state.get("phase", "")), "phase_key": pkey}
	dr.active_stratagems = active_stratagems

	var result := {"error": "", "cost_paid": cp_cost, "mortal_wounds": 0, "rolls": []}
	if stratagem_id == "skyborne-annihilation":
		var level := 2 if (_squad_has_slug(state, squad, "kabalite-warriors") or _squad_has_slug(state, squad, "hand-of-the-archon")) else 1
		dr.skyborne_annihilation[squad] = {"phase_key": pkey, "owner": player, "level": level}
	elif stratagem_id == "pounce-on-the-prey":
		dr.pounce_on_the_prey[squad] = {"phase_key": pkey, "owner": player}
		if dr.disembarked.has(squad):
			dr.disembarked[squad]["assault"] = true
		if str(state.squads[squad].get("move_type", "")) != "emergency-disembark":
			state.squads[squad].erase("cannot_charge_until_turn")
	elif stratagem_id == "night-shield":
		dr.night_shield[squad] = {"phase_key": pkey, "owner": player}
	elif stratagem_id == "swooping-mockery":
		dr.swooping_mockery[squad] = {"phase_key": pkey, "owner": player}
	elif stratagem_id == "wraithlike-retreat":
		dr.wraithlike_retreat[squad] = {"phase_key": pkey, "owner": player}
	elif stratagem_id == "vicious-blades":
		dr.vicious_blades[squad] = {"phase_key": pkey, "owner": player, "target": target_squad}
		var embarked_models: Array[Dictionary] = []
		for tm: int in _living_squad_models(state, squad, true):
			for passenger: Dictionary in state.get("units", {}).values():
				if int(passenger.get("embarked_transport", -1)) == tm and int(passenger.get("wounds", 0)) > 0:
					embarked_models.append(passenger)
		if roller.is_valid() and not embarked_models.is_empty():
			var rolls: Array[int] = []
			var mws := 0
			for pmodel: Dictionary in embarked_models:
				var die: Variant = roller.call()
				if die is int and die >= 1 and die <= 6:
					rolls.append(die)
					var bonus := 1 if _model_slug(pmodel) == "wracks" else 0
					if die + bonus >= 5:
						mws += 1
			mws = mini(6, mws)
			result["rolls"] = rolls
			result["mortal_wounds"] = mws
	return result

## Generic consuming layer (StratagemEffects) for detachment stratagems whose
## verified Wahapedia 11e card text maps to supported primitives.
const STRATAGEM_EFFECTS := {
	"insensible-to-pain": {"damage_reduction": 1},
	"fighting-shadows": {"hit_modifier_against": -1},
	"murderers-circus": {"hit_modifier_against": -1},
	"dark-harvest": {"keywords": ["lethal-hits"], "melee_only": true},
	"acrobatic-display": {"invuln": 5},
	"acrobatic-display-exhibition-of-slaughter": {"invuln": 5},
	"deadly-debut": {"keywords": ["lethal-hits"], "melee_only": true},
	"connoisseurs-of-pain": {"worsen_ap": 1},
	"taken-alive": {"hit_modifier": 1},
	"making-a-point": {"ap_improve": 1, "ranged_only": true},
	"tailored-toxins": {"crit_threshold": 5},
	"planned-strikes": {"keywords": ["lethal-hits"], "melee_only": true},
	"killers-from-the-dark-spires": {"keywords": ["ignores-cover"], "ranged_only": true},
	"salting-the-wound": {"keywords": ["devastating-wounds"]},
}

const STRATAGEM_FLAGS := {
	"shorten-the-odds": {"shoot_after_advance": true, "charge_after_advance": true, "duration": "turn"},
	"feigned-weakness": {"shoot_after_fallback": true, "charge_after_fallback": true, "duration": "turn"},
}

const STRATAGEM_IMMEDIATES := {
	"raid-and-fade": {"move_allowance": "6", "move_no_charge": true},
	"enfolding-nightmare": {"move_allowance": "D6"},
	"dance-macabre": {"move_allowance": "D6"},
}
