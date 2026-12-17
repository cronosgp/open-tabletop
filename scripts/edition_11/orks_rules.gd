extends RefCounted
## Orks 11e detachment rules module (15 standard detachments, Orks App v1.2).
##
## Source: verified local Wahapedia 11e Orks slice
## `.tools/wahapedia/11e/orks/20261031T053336Z-orks-slice` (book 000000046, App v1.2).
## The War Horde (000000852) and Green Tide (000000856) mechanics remain delegated to
## `war_horde.gd` and `green_tide.gd`; this module owns detachment identity, Enhancements,
## Stratagems and the shared FactionRegistry lifecycle/combat hooks for all detachments.
##
## Local CSV omissions resolved against the live Wahapedia Orks page
## (`/wh40k11ed/factions/orks/`, observed 2026-12-09): Wurrband's detachment rule is
## `Powers of da Waaagh!` with 3 Enhancements and 0 Stratagems; Brute Bosses has
## `'Ard as Nails`, 6 Enhancements and 0 Stratagems; Madcap Meks has
## `Unpredictable Genius`, 3 Enhancements and the single `VINDICTIVE ARTILLERISTS`
## Stratagem. See docs/data/orks-coverage.md for the recorded resolution.

const Capabilities = preload("res://scripts/edition_11/capabilities.gd")
const EffectDescriptorEngine = preload("res://scripts/edition_11/effect_descriptor_engine.gd")
const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const Objectives = preload("res://scripts/edition_11/objectives.gd")
const OrksWaaagh = preload("res://scripts/edition_11/orks_waaagh.gd")
const WarHorde = preload("res://scripts/edition_11/war_horde.gd")
const GreenTide = preload("res://scripts/edition_11/green_tide.gd")
const DetachmentStateScript = preload("res://scripts/edition_11/detachment_state.gd")

const ID := "orks-detachments-2026-12-v1"
const FACTION := "Orks"
const DETACHMENT_ID := "war-horde"
const SOURCE_BOOK_ID := "000000046"
const SOURCE_BOOK_VERSION := "1.2"
const SOURCE_SNAPSHOT_ID := "20261031T053336Z"

const SUPPORTED_DETACHMENT_CAPABILITIES := [
	"war-horde", "green-tide", "da-big-hunt", "kult-of-speed", "dread-mob", "bully-boyz",
	"taktikal-brigade", "blitz-brigade", "wreckas", "runt-swarm", "shoota-boyz",
	"madcap-meks", "brute-bosses", "flyboyz", "wurrband",
]

const DETACHMENTS := {
	"war-horde": {
		"id": "war-horde", "source_id": "000000852", "name": "War Horde", "dp": 3,
		"force_dispositions": ["take-and-hold", "purge-the-foe"],
		"rule_name": "Get Stuck In", "supported": true,
	},
	"green-tide": {
		"id": "green-tide", "source_id": "000000856", "name": "Green Tide", "dp": 1,
		"force_dispositions": ["take-and-hold"],
		"rule_name": "Mob-handed Brutality", "supported": true,
	},
	"da-big-hunt": {
		"id": "da-big-hunt", "source_id": "000000853", "name": "Da Big Hunt", "dp": 1,
		"force_dispositions": ["purge-the-foe"],
		"rule_name": "Da Hunt is On", "supported": true,
	},
	"kult-of-speed": {
		"id": "kult-of-speed", "source_id": "000000854", "name": "Kult of Speed", "dp": 1,
		"force_dispositions": ["reconnaissance"],
		"rule_name": "Adrenaline Junkies", "supported": true,
	},
	"dread-mob": {
		"id": "dread-mob", "source_id": "000000855", "name": "Dread Mob", "dp": 1,
		"force_dispositions": ["purge-the-foe"],
		"rule_name": "Try Dat Button!", "supported": true,
	},
	"bully-boyz": {
		"id": "bully-boyz", "source_id": "000000857", "name": "Bully Boyz", "dp": 1,
		"force_dispositions": ["purge-the-foe"],
		"rule_name": "Displays of Savagery", "supported": true,
	},
	"taktikal-brigade": {
		"id": "taktikal-brigade", "source_id": "000000995", "name": "Taktikal Brigade", "dp": 1,
		"force_dispositions": ["take-and-hold"],
		"rule_name": "Suspiciously Well Organised", "supported": true,
	},
	"blitz-brigade": {
		"id": "blitz-brigade", "source_id": "000001152", "name": "Blitz Brigade", "dp": 1,
		"force_dispositions": ["take-and-hold"],
		"rule_name": "Unstoppable Momentum", "supported": true,
	},
	"wreckas": {
		"id": "wreckas", "source_id": "000001222", "name": "Wreckas", "dp": 1,
		"force_dispositions": ["priority-assets"],
		"rule_name": "Wreckin' and Lootin'", "supported": true,
	},
	"runt-swarm": {
		"id": "runt-swarm", "source_id": "000001223", "name": "Runt Swarm", "dp": 1,
		"force_dispositions": ["priority-assets"],
		"rule_name": "Sneaky Little Gitz", "supported": true,
	},
	"shoota-boyz": {
		"id": "shoota-boyz", "source_id": "000001224", "name": "Shoota Boyz", "dp": 1,
		"force_dispositions": ["purge-the-foe"],
		"rule_name": "Dakka! Dakka! Dakka!", "supported": true,
	},
	"madcap-meks": {
		"id": "madcap-meks", "source_id": "000001225", "name": "Madcap Meks", "dp": 1,
		"force_dispositions": ["disruption"],
		"rule_name": "Unpredictable Genius", "supported": true,
	},
	"brute-bosses": {
		"id": "brute-bosses", "source_id": "000001226", "name": "Brute Bosses", "dp": 1,
		"force_dispositions": ["purge-the-foe"],
		"rule_name": "'Ard as Nails", "supported": true,
	},
	"flyboyz": {
		"id": "flyboyz", "source_id": "000001227", "name": "Flyboyz", "dp": 1,
		"force_dispositions": ["reconnaissance"],
		"rule_name": "Skyborne Loons", "supported": true,
	},
	"wurrband": {
		"id": "wurrband", "source_id": "000001228", "name": "Wurrband", "dp": 1,
		"force_dispositions": ["disruption"],
		"rule_name": "Powers of da Waaagh!", "supported": true,
	},
}

# Eligibility transcribed from Datasheets_enhancements.csv (datasheet -> Enhancement rows).
const ORK_CHARACTERS := [
	"warboss", "warboss-in-mega-armour", "weirdboy", "big-mek-in-mega-armour", "mek",
	"painboy", "big-mek-with-shokk-attack-gun", "deffkilla-wartrike", "beastboss",
	"beastboss-on-squigosaur", "painboss", "big-mek", "bannernob", "bigboss",
	"big-mek-dakkarig", "runtherd",
]
const WARBOSS_SLUGS := [
	"warboss", "warboss-in-mega-armour", "deffkilla-wartrike", "beastboss", "beastboss-on-squigosaur",
]
const BIG_MEK_SLUGS := [
	"big-mek-in-mega-armour", "big-mek-with-shokk-attack-gun", "big-mek", "big-mek-dakkarig",
]
const WARBOSS_INFANTRY_SLUGS := ["warboss", "warboss-in-mega-armour", "beastboss"]
const AIRCRAFT_SLUGS := ["dakkajet", "burna-bommer", "blitza-bommer", "wazbom-blastajet"]

const ENHANCEMENTS := {
	# War Horde (000000852)
	"headwoppas-killchoppa": {
		"id": "000008367002", "name": "Headwoppa's Killchoppa", "cost": 15, "detachment": "war-horde",
		"allowed_slugs": ORK_CHARACTERS,
		"description": "ORKS model only. If this unit made a charge move this turn, this model's melee attacks have +1 AP.",
	},
	"da-boss-is-watchin": {
		"id": "000008367003", "name": "Da Boss is Watchin'", "cost": 25, "detachment": "war-horde",
		"allowed_slugs": ORK_CHARACTERS,
		"description": "ORKS model only. (Once per battle, per army) In your Movement phase this unit is riled up until the start of your next turn.",
	},
	"kunnin-but-brutal": {
		"id": "000008367004", "name": "Kunnin' But Brutal", "cost": 20, "detachment": "war-horde",
		"allowed_slugs": ORK_CHARACTERS,
		"description": "ORKS model only. When this unit Falls Back, that move does not prevent it from being eligible to shoot or declare a charge.",
	},
	"follow-me-ladz": {
		"id": "000008367005", "name": "Follow Me Ladz", "cost": 20, "detachment": "war-horde",
		"allowed_slugs": ORK_CHARACTERS,
		"description": "ORKS model only. This unit has +2\" Move.",
	},
	# Green Tide (000000856)
	"ferocious-show-off": {
		"id": "000008881002", "name": "Ferocious Show-off", "cost": 15, "detachment": "green-tide",
		"allowed_slugs": ["warboss", "warboss-in-mega-armour", "weirdboy", "big-mek-in-mega-armour",
			"mek", "painboy", "big-mek-with-shokk-attack-gun", "beastboss", "painboss", "big-mek",
			"bannernob", "bigboss", "runtherd"],
		"description": "ORKS INFANTRY model only. This model's melee attacks have +1 A, or +2 A if this unit has 11+ models.",
	},
	"ardboyz": {
		"id": "000008881003", "name": "'Ardboyz", "cost": 25, "detachment": "green-tide",
		"allowed_slugs": ["boyz"],
		"description": "BOYZ unit only. This unit has a 4+ Save characteristic.",
	},
	# Da Big Hunt (000000853)
	"glory-hog": {
		"id": "000008868002", "name": "Glory Hog", "cost": 25, "detachment": "da-big-hunt",
		"allowed_slugs": ["beastboss", "beastboss-on-squigosaur", "painboss"],
		"description": "BEAST SNAGGA model only. When this unit Falls Back, that move does not prevent it from declaring a charge.",
	},
	"it-came-from-da-drops": {
		"id": "000008868003", "name": "It Came from da Drops", "cost": 20, "detachment": "da-big-hunt",
		"allowed_slugs": ["beastboss-on-squigosaur"],
		"description": "BEASTBOSS ON SQUIGOSAUR model only. This model has +1 Toughness.",
	},
	# Kult of Speed (000000854)
	"smoky-gubbinz": {
		"id": "000008872002", "name": "Smoky Gubbinz", "cost": 10, "detachment": "kult-of-speed",
		"allowed_slugs": ["trukk", "deffkoptas", "warbikers", "warbuggies", "deffkilla-wartrike",
			"wazdakka-gutsmek", "wartrakks", "rukkatrukk-squigbuggies"],
		"description": "SPEED FREEKS unit only (excluding AIRCRAFT). Attacks against a unit that is not fully visible because of this unit grant the benefit of cover.",
	},
	"competitive-streak": {
		"id": "000008872003", "name": "Competitive Streak", "cost": 15, "detachment": "kult-of-speed",
		"allowed_slugs": ["deffkilla-wartrike"],
		"description": "DEFFKILLA WARTRIKE model only. This unit can re-roll Charge rolls.",
	},
	# Dread Mob (000000855)
	"cybork-boosta": {
		"id": "000008877002", "name": "Cybork Boosta", "cost": 10, "detachment": "dread-mob",
		"allowed_slugs": BIG_MEK_SLUGS + ["mek"],
		"description": "BIG MEK/MEK model only. This model has +2\" Move.",
	},
	"dreadherder": {
		"id": "000008877003", "name": "Dreadherder", "cost": 30, "detachment": "dread-mob",
		"allowed_slugs": BIG_MEK_SLUGS,
		"description": "BIG MEK model only. While within 3\" of a friendly ORKS WALKER (excluding BIG MEK units), this model has Lone Operative; one ORKS WALKER within 3\" can re-roll Hit rolls of 1 until the end of the turn.",
	},
	# Bully Boyz (000000857)
	"wimp-kickaz": {
		"id": "000008885002", "name": "Wimp-kickaz", "cost": 15, "detachment": "bully-boyz",
		"allowed_slugs": ["nobz"],
		"description": "NOBZ unit only. An enemy unit engaged with this unit that Falls Back must use the desperate escape mode; if this unit is riled up, that enemy unit has -1 to those hazard rolls.",
	},
	"tellyporta-boss": {
		"id": "000008885003", "name": "Tellyporta Boss", "cost": 20, "detachment": "bully-boyz",
		"allowed_slugs": ["warboss-in-mega-armour", "big-mek-in-mega-armour"],
		"description": "MEGA ARMOUR model only. This unit (excluding VEHICLE units) has Deep Strike.",
	},
	# Taktikal Brigade (000000995)
	"kill-kommanda": {
		"id": "000009795002", "name": "Kill Kommanda", "cost": 20, "detachment": "taktikal-brigade",
		"allowed_slugs": ["warboss", "warboss-in-mega-armour", "big-mek-in-mega-armour",
			"big-mek-with-shokk-attack-gun", "beastboss", "big-mek", "big-mek-dakkarig"],
		"description": "BIG MEK/WARBOSS INFANTRY model only. While part of an attached unit, this model has Infiltrators and Stealth.",
	},
	"throat-slittas": {
		"id": "000009795003", "name": "Throat-slittas", "cost": 15, "detachment": "taktikal-brigade",
		"allowed_slugs": ["kommandos", "stormboyz"],
		"description": "KOMMANDOS/STORMBOYZ unit only. This unit's melee attacks have [LETHAL HITS] against non-MONSTER/VEHICLE targets.",
	},
	# Blitz Brigade (000001152)
	"targetin-gizmos": {
		"id": "000010799002", "name": "Targetin' Gizmos", "cost": 25, "detachment": "blitz-brigade",
		"allowed_slugs": ["battlewagon", "kill-rig", "hunta-rig", "gunwagon"],
		"description": "WAGON unit only. While a BIG MEK is embarked within this unit, its ranged attacks have [IGNORES COVER]; if this unit is riled up they also have [SUSTAINED HITS 1].",
	},
	"boss-boomer": {
		"id": "000010799003", "name": "Boss Boomer", "cost": 10, "detachment": "blitz-brigade",
		"allowed_slugs": ["battlewagon", "kill-rig", "hunta-rig", "gunwagon"],
		"description": "WAGON unit only. While a WARBOSS is embarked within this unit, this unit has that WARBOSS's Intimidating Motivation/Keep Huntin' ability.",
	},
	# Wreckas (000001222)
	"kaptins-hat": {
		"id": "000011132002", "name": "Kaptin's Hat", "cost": 25, "detachment": "wreckas",
		"allowed_slugs": ["warboss", "warboss-in-mega-armour", "big-mek-in-mega-armour",
			"big-mek-with-shokk-attack-gun", "beastboss", "big-mek", "big-mek-dakkarig"],
		"description": "BIG MEK/WARBOSS INFANTRY model only. After deployment, redeploy up to three friendly ORKS INFANTRY units, optionally into strategic reserves regardless of existing reserves.",
	},
	"supa-snazz-dakka": {
		"id": "000011132003", "name": "Supa-snazz Dakka", "cost": 25, "detachment": "wreckas",
		"allowed_slugs": ["flash-gitz"],
		"description": "FLASH GITZ unit only. This unit's Snazzgun weapons have [RAPID FIRE 1].",
	},
	# Runt Swarm (000001223)
	"extra-sneaky": {
		"id": "000011136002", "name": "Extra Sneaky", "cost": 10, "detachment": "runt-swarm",
		"allowed_slugs": ["gretchin"],
		"description": "GRETCHIN unit only. This unit's detection range is reduced by 3\".",
	},
	"minefield-detail": {
		"id": "000011136003", "name": "Minefield Detail", "cost": 10, "detachment": "runt-swarm",
		"allowed_slugs": ["gretchin"],
		"description": "GRETCHIN unit only. While this unit is not embarked, it has Scouts 6\".",
	},
	# Shoota Boyz (000001224)
	"supa-glowy-fing": {
		"id": "000011140002", "name": "Supa-glowy Fing", "cost": 25, "detachment": "shoota-boyz",
		"allowed_slugs": ["warboss", "warboss-in-mega-armour", "big-mek-in-mega-armour", "mek",
			"painboy", "big-mek-with-shokk-attack-gun", "beastboss", "painboss", "big-mek",
			"bannernob", "bigboss", "runtherd"],
		"description": "ORKS INFANTRY model only (excluding WEIRDBOY). This model's ranged attacks have [ANTI-INFANTRY 4+], [DEVASTATING WOUNDS] and [SUPA-HAZARDOUS] (two hazard rolls per SUPA-HAZARDOUS weapon).",
	},
	"targetin-squigs": {
		"id": "000011140003", "name": "Targetin' Squigs", "cost": 20, "detachment": "shoota-boyz",
		"allowed_slugs": ["warboss", "warboss-in-mega-armour", "big-mek-in-mega-armour",
			"ghazghkull-thraka", "big-mek-with-shokk-attack-gun", "deffkilla-wartrike", "beastboss",
			"beastboss-on-squigosaur", "big-mek", "bigboss", "big-mek-dakkarig", "nazdreg"],
		"description": "BIG MEK/BIGBOSS/WARBOSS model only. This unit's ranged attacks (excluding [TORRENT]) have +3\" Range.",
	},
	# Madcap Meks (000001225)
	"mekwaaagh-mastermind": {
		"id": "000011144002", "name": "Mekwaaagh! Mastermind", "cost": 30, "detachment": "madcap-meks",
		"allowed_slugs": BIG_MEK_SLUGS,
		"description": "BIG MEK model only. This unit is permanently riled up.",
	},
	"temperamental-shokka": {
		"id": "000011144003", "name": "Temperamental Shokka", "cost": 20, "detachment": "madcap-meks",
		"allowed_slugs": ["big-mek-with-shokk-attack-gun"],
		"description": "BIG MEK WITH SHOKK ATTACK GUN model only. In your Shooting phase, roll one D6: 1 = the Shokk Attack Gun has [TORRENT] and the model is destroyed after shooting; 2-5 = +1 A; 6 = [SUSTAINED HITS 2].",
	},
	"enhanced-runt-maw": {
		"id": "000011144004", "name": "Enhanced Runt-maw", "cost": 10, "detachment": "madcap-meks",
		"allowed_slugs": ["big-mek-with-shokk-attack-gun"],
		"description": "BIG MEK WITH SHOKK ATTACK GUN model only. After this unit shoots, one enemy unit it hit is infested with Snotlings until the start of your next turn (-1 to Leadership rolls).",
	},
	# Brute Bosses (000001226)
	"surly-as-a-squiggoth": {
		"id": "000011148002", "name": "Surly as a Squiggoth", "cost": 25, "detachment": "brute-bosses",
		"allowed_slugs": WARBOSS_INFANTRY_SLUGS,
		"description": "INFANTRY WARBOSS model only. (Once per battle, per army) At the end of a phase in which this model is destroyed, roll one D6: on a 2+, set it back up unengaged with 3 wounds remaining.",
	},
	"brutal-but-kunnin": {
		"id": "000011148003", "name": "Brutal But Kunnin'", "cost": 30, "detachment": "brute-bosses",
		"allowed_slugs": WARBOSS_SLUGS,
		"description": "WARBOSS model only. This model's melee attacks have +1 Damage.",
	},
	"blitzboss": {
		"id": "000011148004", "name": "Blitzboss", "cost": 20, "detachment": "brute-bosses",
		"allowed_slugs": WARBOSS_SLUGS,
		"description": "WARBOSS model only. A TRANSPORT (excluding WALKER) this unit is embarked within has +2\" Move and a 5+ invulnerable save.",
	},
	"proper-killy": {
		"id": "000011148005", "name": "Proper Killy", "cost": 15, "detachment": "brute-bosses",
		"allowed_slugs": WARBOSS_SLUGS,
		"description": "WARBOSS model only. This model can re-roll Hit rolls of 1.",
	},
	"morgogs-finkin-cap": {
		"id": "000011148006", "name": "Morgog's Finkin' Cap", "cost": 50, "detachment": "brute-bosses",
		"allowed_slugs": WARBOSS_SLUGS,
		"description": "WARBOSS model only. (Once per battle, per army) At the end of your opponent's Movement phase, if unengaged this unit can make a normal move of up to D6\" (re-rollable while riled up).",
	},
	"da-gobshot-thunderbuss": {
		"id": "000011148007", "name": "Da Gobshot Thunderbuss", "cost": 20, "detachment": "brute-bosses",
		"allowed_slugs": WARBOSS_SLUGS,
		"description": "WARBOSS model only. This model has the Da Gobshot Thunderbuss weapon.",
	},
	# Flyboyz (000001227)
	"flyboss": {
		"id": "000011151002", "name": "Flyboss", "cost": 20, "detachment": "flyboyz",
		"allowed_slugs": AIRCRAFT_SLUGS,
		"description": "ORKS AIRCRAFT unit only. This unit has CHARACTER; when it ends an ingress move, each friendly ORKS AIRCRAFT/DEFFKOPTAS unit within 6\" is riled up until the start of your next turn.",
	},
	"impulsive-recon": {
		"id": "000011151003", "name": "Impulsive Recon", "cost": 15, "detachment": "flyboyz",
		"allowed_slugs": AIRCRAFT_SLUGS,
		"description": "ORKS AIRCRAFT unit only. In your first Movement phase, this unit can make an ingress move.",
	},
	# Wurrband (000001228)
	"da-krunch": {
		"id": "000011155002", "name": "Da Krunch", "cost": 10, "detachment": "wurrband",
		"allowed_slugs": ["weirdboy"],
		"description": "ORKS PSYKER model only. This model has the Da Krunch weapon.",
	},
	"eadbanger": {
		"id": "000011155003", "name": "'Eadbanger", "cost": 15, "detachment": "wurrband",
		"allowed_slugs": ["weirdboy"],
		"description": "ORKS PSYKER model only. This model has the 'Eadbanger weapon.",
	},
	"warphead": {
		"id": "000011155004", "name": "Warphead", "cost": 25, "detachment": "wurrband",
		"allowed_slugs": ["weirdboy"],
		"description": "ORKS PSYKER model only. This model has psyker level 2, Deadly Demise D6 and can re-roll psychic rolls.",
	},
}

# Weapon profiles granted by Enhancements (Enhancements_wargear.csv).
const WEAPON_ENHANCEMENTS := {
	"da-gobshot-thunderbuss": {
		"name": "Da Gobshot Thunderbuss", "type": "ranged", "range_inches": 24.0,
		"attacks": 6, "skill": 4, "strength": 7, "ap": -2, "damage": 2,
		"keywords": {"lethal-hits-non-monster-vehicle": true, "rapid-fire": 6},
	},
	"da-krunch": {
		"name": "Da Krunch", "type": "ranged", "range_inches": 24.0,
		"attacks": 3, "skill": 4, "strength": 5, "ap": -1, "damage": 1,
		"keywords": {"blast": 3, "hazardous": true, "lethal-hits": true, "psychic": true},
	},
	"eadbanger": {
		"name": "'Eadbanger", "type": "ranged", "range_inches": 24.0,
		"attacks": 2, "skill": 4, "strength": 6, "ap": -3, "damage": 3,
		"keywords": {"hazardous": true, "precision": true, "psychic": true},
	},
}

const STRATAGEMS := {
	# War Horde (000000852)
	"fungus-fuel-injection": {"id": "000008366006", "name": "FUNGUS-FUEL INJECTION", "cost": 1, "phase": "movement", "type": "War Horde Stratagem", "detachment": "war-horde", "buff": "move", "value": 2},
	"breakin-heads": {"id": "000008366002", "name": "BREAKIN' HEADS", "cost": 1, "phase": "any", "type": "War Horde Stratagem", "detachment": "war-horde", "buff": "clear-shock"},
	"close-range-dakka": {"id": "000008366007", "name": "CLOSE-RANGE DAKKA", "cost": 1, "phase": "shooting", "type": "War Horde Stratagem", "detachment": "war-horde", "buff": "rapid-fire", "value": 1},
	"mow-em-down": {"id": "000008366005", "name": "MOW 'EM DOWN", "cost": 1, "phase": "charge_or_fight", "type": "War Horde Stratagem", "detachment": "war-horde", "buff": "cleave", "value": 1},
	"orks-is-never-beaten": {"id": "000008366004", "name": "ORKS IS NEVER BEATEN", "cost": 1, "phase": "fight", "type": "War Horde Stratagem", "detachment": "war-horde", "buff": "fight-on-death", "value": 4},
	"hit-em-harder": {"id": "000008366003", "name": "HIT 'EM HARDER", "cost": 1, "phase": "fight", "type": "War Horde Stratagem", "detachment": "war-horde", "buff": "lethal-hits"},
	# Green Tide (000000856)
	"unbridled-carnage": {"id": "000008882002", "name": "UNBRIDLED CARNAGE", "cost": 1, "phase": "charge_or_fight", "type": "Green Tide Stratagem", "detachment": "green-tide", "buff": "attacks", "value": 1},
	"mob-mentality": {"id": "000008882003", "name": "MOB MENTALITY", "cost": 1, "phase": "command", "type": "Green Tide Stratagem", "detachment": "green-tide", "buff": "auto-battle-shock"},
	"ere-we-go": {"id": "000008882004", "name": "'ERE WE GO", "cost": 1, "phase": "movement", "type": "Green Tide Stratagem", "detachment": "green-tide", "buff": "advance", "value": 2},
	# Da Big Hunt (000000853)
	"where-dya-fink-youre-going": {"id": "000008869002", "name": "WHERE D'YA FINK YOU'RE GOING?", "cost": 1, "phase": "movement", "type": "Da Big Hunt Stratagem", "detachment": "da-big-hunt", "buff": "desperate-escape"},
	"goaded-into-action": {"id": "000008869003", "name": "GOADED INTO ACTION", "cost": 1, "phase": "shooting", "type": "Da Big Hunt Stratagem", "detachment": "da-big-hunt", "buff": "surge"},
	"instinctive-hunters": {"id": "000008869004", "name": "INSTINCTIVE HUNTERS", "cost": 1, "phase": "fight", "type": "Da Big Hunt Stratagem", "detachment": "da-big-hunt", "buff": "reserves"},
	# Kult of Speed (000000854)
	"speediest-freeks": {"id": "000008873004", "name": "SPEEDIEST FREEKS", "cost": 1, "phase": "shooting", "type": "Kult of Speed Stratagem", "detachment": "kult-of-speed", "buff": "negate-hit-low"},
	"delicious-eating-squigs": {"id": "000008873002", "name": "DELICIOUS EATING SQUIGS", "cost": 1, "phase": "movement", "type": "Kult of Speed Stratagem", "detachment": "kult-of-speed", "buff": "heal", "value": 3},
	"dakkastorm": {"id": "000008873003", "name": "DAKKASTORM", "cost": 1, "phase": "shooting", "type": "Kult of Speed Stratagem", "detachment": "kult-of-speed", "buff": "sustained-hits", "value": 1},
	# Dread Mob (000000855)
	"dread-power": {"id": "000008878003", "name": "DREAD POWER", "cost": 1, "phase": "movement", "type": "Dread Mob Stratagem", "detachment": "dread-mob", "buff": "riled-up"},
	"crazed-rampage": {"id": "000008878002", "name": "CRAZED RAMPAGE", "cost": 1, "phase": "fight", "type": "Dread Mob Stratagem", "detachment": "dread-mob", "buff": "fight-on-death", "value": 4},
	"stomping-juggernaut": {"id": "000008878004", "name": "STOMPING JUGGERNAUT", "cost": 1, "phase": "movement_or_charge", "type": "Dread Mob Stratagem", "detachment": "dread-mob", "buff": "mobile"},
	# Bully Boyz (000000857)
	"hulking-brutes": {"id": "000011156004", "name": "HULKING BRUTES", "cost": 1, "phase": "shooting", "type": "Bully Boyz Stratagem", "detachment": "bully-boyz", "buff": "defender-wound"},
	"too-arrogant-to-die": {"id": "000011156002", "name": "TOO ARROGANT TO DIE", "cost": 1, "phase": "fight", "type": "Bully Boyz Stratagem", "detachment": "bully-boyz", "buff": "fight-on-death", "value": 4},
	"armed-to-da-teef": {"id": "000011156003", "name": "ARMED TO DA TEEF", "cost": 1, "phase": "shooting_or_fight", "type": "Bully Boyz Stratagem", "detachment": "bully-boyz", "buff": "hit-reroll"},
	# Taktikal Brigade (000000995)
	"while-their-backs-are-turned": {"id": "000009796004", "name": "WHILE THEIR BACKS ARE TURNED", "cost": 1, "phase": "movement", "type": "Taktikal Brigade Stratagem", "detachment": "taktikal-brigade", "buff": "normal-move", "value": 6},
	"mind-mostly-on-the-mission": {"id": "000009796003", "name": "MIND MOSTLY ON THE MISSION", "cost": 1, "phase": "movement", "type": "Taktikal Brigade Stratagem", "detachment": "taktikal-brigade", "buff": "action-after-move"},
	"dubious-restraint": {"id": "000009796002", "name": "DUBIOUS RESTRAINT", "cost": 1, "phase": "movement", "type": "Taktikal Brigade Stratagem", "detachment": "taktikal-brigade", "buff": "secure-objective"},
	# Blitz Brigade (000001152)
	"impending-krunch": {"id": "000010800004", "name": "IMPENDING KRUNCH", "cost": 1, "phase": "charge", "type": "Blitz Brigade Stratagem", "detachment": "blitz-brigade", "buff": "battle-shock-penalty", "value": 1},
	"keep-it-runnin": {"id": "000010800002", "name": "KEEP IT RUNNIN'", "cost": 1, "phase": "fight", "type": "Blitz Brigade Stratagem", "detachment": "blitz-brigade", "buff": "embark"},
	"readied-brawlers": {"id": "000010800003", "name": "READIED BRAWLERS", "cost": 1, "phase": "movement", "type": "Blitz Brigade Stratagem", "detachment": "blitz-brigade", "buff": "assault-disembark"},
	# Wreckas (000001222)
	"gun-crazy-show-offs": {"id": "000011133004", "name": "GUN-CRAZY SHOW-OFFS", "cost": 1, "phase": "shooting", "type": "Wreckas Stratagem", "detachment": "wreckas", "buff": "return-fire"},
	"grab-it": {"id": "000011133003", "name": "GRAB IT", "cost": 1, "phase": "shooting", "type": "Wreckas Stratagem", "detachment": "wreckas", "buff": "normal-move", "value": 6},
	"drive-by-bustin": {"id": "000011133002", "name": "DRIVE-BY BUSTIN'", "cost": 1, "phase": "shooting", "type": "Wreckas Stratagem", "detachment": "wreckas", "buff": "firing-deck-hit", "value": 1},
	# Runt Swarm (000001223)
	"grot-shields": {"id": "000011137004", "name": "GROT SHIELDS", "cost": 1, "phase": "shooting", "type": "Runt Swarm Stratagem", "detachment": "runt-swarm", "buff": "grot-shield"},
	"scarper": {"id": "000011137003", "name": "SCARPER!", "cost": 1, "phase": "movement", "type": "Runt Swarm Stratagem", "detachment": "runt-swarm", "buff": "normal-move", "value": 6},
	"infested-war-zone": {"id": "000011137002", "name": "INFESTED WAR ZONE", "cost": 2, "phase": "any", "type": "Runt Swarm Stratagem", "detachment": "runt-swarm", "buff": "respawn-gretchin"},
	# Shoota Boyz (000001224)
	"never-enough-dakka": {"id": "000011141004", "name": "NEVER ENOUGH DAKKA", "cost": 1, "phase": "shooting", "type": "Shoota Boyz Stratagem", "detachment": "shoota-boyz", "buff": "sustained-hits", "value": 1},
	"kustom-dakka": {"id": "000011141002", "name": "KUSTOM DAKKA", "cost": 1, "phase": "shooting", "type": "Shoota Boyz Stratagem", "detachment": "shoota-boyz", "buff": "wound-bonus"},
	"glowin-dakka": {"id": "000011141003", "name": "GLOWIN' DAKKA", "cost": 1, "phase": "shooting", "type": "Shoota Boyz Stratagem", "detachment": "shoota-boyz", "buff": "ap-close", "value": 1},
	# Madcap Meks (000001225)
	"vindictive-artillerists": {"id": "000011145002", "name": "VINDICTIVE ARTILLERISTS", "cost": 1, "phase": "shooting", "type": "Madcap Meks Stratagem", "detachment": "madcap-meks", "buff": "lethal-or-sustained"},
	# Flyboyz (000001227)
	"flyin-headbutt": {"id": "000011152002", "name": "FLYIN' HEADBUTT", "cost": 1, "phase": "any", "type": "Flyboyz Stratagem", "detachment": "flyboyz", "buff": "headbutt"},
	"long-uncontrolled-bursts": {"id": "000011152003", "name": "LONG, UNCONTROLLED BURSTS", "cost": 1, "phase": "shooting", "type": "Flyboyz Stratagem", "detachment": "flyboyz", "buff": "hit-reroll-fly"},
	"whirligig-evasion": {"id": "000011152004", "name": "WHIRLIGIG EVASION", "cost": 1, "phase": "movement", "type": "Flyboyz Stratagem", "detachment": "flyboyz", "buff": "normal-move", "value": 6},
}

static func is_ork_model(unit: Dictionary) -> bool:
	var def_id := str(unit.get("definition_id", ""))
	if def_id.begins_with("40kdc:11e:orks:"):
		return true
	for kw: Variant in unit.get("keywords", []):
		if str(kw).strip_edges().to_upper() == "ORKS":
			return true
	return false

static func is_faction_player(state: Dictionary, player: int) -> bool:
	var found := false
	for model: int in state.get("units", {}):
		var unit: Dictionary = state.units[model]
		if int(unit.get("owner", -1)) != player:
			continue
		var squad := int(unit.get("squad", -1))
		if bool(unit.get("allied_unit", false)) or bool(state.get("squads", {}).get(squad, {}).get("allied_unit", false)):
			continue
		if is_ork_model(unit):
			found = true
		else:
			return false
	return found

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

static func _squad_has_any_slug(state: Dictionary, squad: int, slugs: Array) -> bool:
	for model: int in _living_squad_models(state, squad):
		if _model_slug(state.units[model]) in slugs:
			return true
	return false

static func _model_has_keyword(unit: Dictionary, keyword: String) -> bool:
	var expected := keyword.strip_edges().to_upper()
	for kw: Variant in unit.get("keywords", []):
		if str(kw).strip_edges().to_upper() == expected:
			return true
	return false

static func _squad_has_keyword(state: Dictionary, squad: int, keyword: String) -> bool:
	var expected := keyword.strip_edges().to_upper()
	for model: int in _living_squad_models(state, squad):
		for kw: Variant in state.units[model].get("keywords", []):
			if str(kw).strip_edges().to_upper() == expected:
				return true
	return false

static func _squad_owner(state: Dictionary, squad: int) -> int:
	return int(state.get("squads", {}).get(squad, {}).get("owner", -1))

static func _phase_key(state: Dictionary) -> String:
	return "%d:%s" % [int(state.get("turn", 0)), str(state.get("phase", ""))]

static func _model_enhancement(unit: Dictionary) -> String:
	var value := str(unit.get("enhancement_id", ""))
	if value.is_empty():
		value = str(unit.get("enhancement", ""))
	return value

static func _squad_has_enhancement(state: Dictionary, squad: int, enhancement_id: String) -> bool:
	if not state.get("squads", {}).has(squad):
		return false
	if str(state.squads[squad].get("enhancement_id", "")) == enhancement_id:
		return not _living_squad_models(state, squad).is_empty()
	for model: int in _living_squad_models(state, squad):
		if _model_enhancement(state.units[model]) == enhancement_id:
			return true
	return false

static func _squad_enhancement_models(state: Dictionary, squad: int, enhancement_id: String) -> Array[int]:
	var result: Array[int] = []
	for model: int in _living_squad_models(state, squad):
		if _model_enhancement(state.units[model]) == enhancement_id:
			result.append(model)
	return result

static func _ensure_subdict(parent: Dictionary, key: String) -> Dictionary:
	var val: Variant = parent.get(key)
	if not val is Dictionary:
		parent[key] = {}
	return parent[key]

static func _ensure_state(state: Dictionary) -> Dictionary:
	var raw: Variant = state.get("orks_rules")
	var or_state: Dictionary = raw if raw is Dictionary else {}
	if not or_state.has("implementation"):
		or_state["implementation"] = ID
	for key: String in ["detachments", "buffs", "unpredictable_genius", "try_dat_button", "fight_on_death"]:
		_ensure_subdict(or_state, key)
	if not (or_state.get("owners") is Array):
		or_state["owners"] = []
	if not (or_state.get("stratagem_uses") is Array):
		or_state["stratagem_uses"] = []
	if not (or_state.get("events") is Array):
		or_state["events"] = []
	state["orks_rules"] = or_state
	return or_state

static func _record_event(state: Dictionary, message: String) -> void:
	var or_state := _ensure_state(state)
	or_state.events.append(message)

static func enable(state: Dictionary, detachments_by_owner: Dictionary = {}) -> Dictionary:
	if state.has("error"):
		return state
	var or_state := _ensure_state(state)
	var owners: Array[int] = []
	for existing: Variant in or_state.get("owners", []):
		if int(existing) not in owners:
			owners.append(int(existing))
	for player in [1, 2]:
		if detachments_by_owner.has(player) or detachments_by_owner.has(str(player)) or is_faction_player(state, player):
			if player not in owners:
				owners.append(player)
			var requested: Variant = detachments_by_owner.get(player, detachments_by_owner.get(str(player), or_state.detachments.get(player, DETACHMENT_ID)))
			var req_ids: Array[String] = DetachmentStateScript.normalize_ids(requested)
			var chosen: String = req_ids[0] if not req_ids.is_empty() else str(requested)
			if chosen.is_empty() or not DETACHMENTS.has(chosen):
				chosen = DETACHMENT_ID
			if req_ids.size() > 1:
				DetachmentStateScript.register_owner_detachments(state, player, req_ids)
			or_state.detachments[player] = chosen
			if not state.has("detachments") or not state.detachments is Dictionary:
				state.detachments = {}
			state.detachments[player] = chosen
			for det_id: String in DetachmentStateScript.owner_detachments(state, player, chosen):
				if det_id in SUPPORTED_DETACHMENT_CAPABILITIES and DETACHMENTS.has(det_id):
					Capabilities.admit(state, det_id, str(DETACHMENTS[det_id].get("source_id", ID)))
	owners.sort()
	or_state["owners"] = owners
	return state

static func enabled(state: Dictionary) -> bool:
	var raw: Variant = state.get("orks_rules")
	return raw is Dictionary and str(raw.get("implementation", "")) == ID

static func player_enabled(state: Dictionary, player: int) -> bool:
	if not enabled(state):
		return false
	return player in state.orks_rules.get("owners", []) or is_faction_player(state, player)

static func detachment_for(state: Dictionary, player: int) -> String:
	if not enabled(state):
		return ""
	return str(state.orks_rules.get("detachments", {}).get(player, DETACHMENT_ID))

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

static func active_detachment(state: Dictionary) -> String:
	var raw: Variant = state.get("active", 1)
	var active := int(raw) if raw is int else 1
	return detachment_for(state, active)

static func end_turn(state: Dictionary) -> void:
	if not enabled(state):
		return
	var or_state := _ensure_state(state)
	var current_turn := int(state.get("turn", 0))
	for stratagem_id: Variant in or_state.buffs.keys():
		var table: Dictionary = or_state.buffs[stratagem_id]
		for squad: Variant in table.keys():
			var rec: Dictionary = table[squad]
			if int(rec.get("turn", -1)) < current_turn:
				table.erase(squad)

# ---------------------------------------------------------------------------
# Enhancement eligibility
# ---------------------------------------------------------------------------

static func _slug_from_identity(definition_id: String) -> String:
	if definition_id.contains(":"):
		return definition_id.get_slice(":", 3)
	return definition_id

static func enhancement_allowed_for_unit(enhancement_id: String, definition_id: String, keywords: Array = []) -> bool:
	if not ENHANCEMENTS.has(enhancement_id):
		return false
	var slug := _slug_from_identity(definition_id)
	var rec: Dictionary = ENHANCEMENTS[enhancement_id]
	var allowed: Array = rec.get("allowed_slugs", [])
	if not allowed.is_empty() and slug not in allowed:
		return false
	var upper: Array[String] = []
	for kw: Variant in keywords:
		upper.append(str(kw).strip_edges().to_upper())
	if allowed.is_empty() and not upper.is_empty():
		if "ORKS" not in upper:
			return false
	if "EPIC HERO" in upper:
		return false
	return true

static func enhancement_weapons(enhancement_id: String) -> Array[Dictionary]:
	if not WEAPON_ENHANCEMENTS.has(enhancement_id):
		return []
	return [WEAPON_ENHANCEMENTS[enhancement_id].duplicate(true)]

static func granted_weapons(state: Dictionary, model: int) -> Array[Dictionary]:
	if not state.get("units", {}).has(model):
		return []
	return enhancement_weapons(_model_enhancement(state.units[model]))

# ---------------------------------------------------------------------------
# Detachment rule helpers
# ---------------------------------------------------------------------------

static func is_speed_freeks(state: Dictionary, squad: int) -> bool:
	return _squad_has_keyword(state, squad, "SPEED FREEKS")

static func is_beast_snagga(state: Dictionary, squad: int) -> bool:
	return _squad_has_keyword(state, squad, "BEAST SNAGGA")

static func is_aircraft_squad(state: Dictionary, squad: int) -> bool:
	return _squad_has_keyword(state, squad, "AIRCRAFT")

static func grants_battleline(detachment_id: String, slug: String) -> bool:
	match detachment_id:
		"kult-of-speed":
			return slug == "warbikers"
		"taktikal-brigade":
			return slug == "stormboyz"
		"runt-swarm":
			return slug == "gretchin"
	return false

static func grants_battleline_for_slug(detachment_id: String, slug: String) -> bool:
	return grants_battleline(detachment_id, slug)

static func unit_has_battleline(state: Dictionary, squad: int) -> bool:
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner):
		return false
	for model: int in _living_squad_models(state, squad):
		for det_id: String in detachments_for(state, owner):
			if grants_battleline(det_id, _model_slug(state.units[model])):
				return true
		if _model_has_keyword(state.units[model], "BATTLELINE"):
			return true
	return false

static func aircraft_reserves_exempt(state: Dictionary, player: int, squad: int) -> bool:
	if not player_enabled(state, player) or not has_detachment(state, player, "flyboyz"):
		return false
	return is_aircraft_squad(state, squad)

# ---------------------------------------------------------------------------
# Try Dat Button! / Unpredictable Genius / 'Ard as Nails resolvers
# ---------------------------------------------------------------------------

static func can_use_try_dat_button(state: Dictionary, squad: int) -> bool:
	if not state.get("squads", {}).has(squad):
		return false
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner) or not has_detachment(state, owner, "dread-mob"):
		return false
	if not _squad_has_keyword(state, squad, "ORKS") or not _squad_has_keyword(state, squad, "WALKER"):
		return false
	return not _squad_has_keyword(state, squad, "TITANIC")

static func resolve_try_dat_button(state: Dictionary, squad: int, dice: int, roller: Callable) -> Dictionary:
	if not can_use_try_dat_button(state, squad):
		return {"error": "Try Dat Button! requires a friendly Orks Walker unit (excluding Titanic) in the Dread Mob detachment."}
	if dice not in [1, 2]:
		return {"error": "Try Dat Button! rolls one or two D6."}
	var or_state := _ensure_state(state)
	var results: Array[int] = []
	for i in range(dice):
		var die := 0
		var attempts := 0
		while die == 0:
			attempts += 1
			if attempts > 100:
				return {"error": "Try Dat Button! could not roll a non-duplicate result."}
			var rolled: Variant = roller.call()
			if not (rolled is int) or int(rolled) < 1 or int(rolled) > 6:
				return {"error": "Try Dat Button! requires a 1-6 D6 roller."}
			die = int(rolled)
			if die in results:
				die = 0
		results.append(die)
	var bonuses := {"attacks": 0, "strength": 0, "ap": 0}
	var labels: Array[String] = []
	for die in results:
		if die <= 2:
			bonuses.attacks += 1
			labels.append("+1 A")
		elif die <= 4:
			bonuses.strength += 2
			labels.append("+2 S")
		else:
			bonuses.ap += 1
			labels.append("+1 AP")
	or_state.try_dat_button[squad] = {
		"turn": int(state.get("turn", 0)),
		"phase": str(state.get("phase", "")),
		"phase_key": _phase_key(state),
		"bonuses": bonuses,
		"hazard_rolls": 1 if dice == 2 else 0,
	}
	return {"error": "", "rolls": results, "bonuses": bonuses, "labels": labels, "hazard_rolls": 1 if dice == 2 else 0}

static func try_dat_button_bonuses(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state):
		return {}
	var rec: Dictionary = state.orks_rules.get("try_dat_button", {}).get(squad, {})
	if rec.is_empty() or str(rec.get("phase_key", "")) != _phase_key(state):
		return {}
	return rec.get("bonuses", {})

static func can_use_unpredictable_genius(state: Dictionary, squad: int) -> bool:
	if not state.get("squads", {}).has(squad):
		return false
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner) or not has_detachment(state, owner, "madcap-meks"):
		return false
	if not _squad_has_any_slug(state, squad, ["big-mek", "big-mek-in-mega-armour", "big-mek-with-shokk-attack-gun", "big-mek-dakkarig", "mek-gunz", "morkanaut", "wazbom-blastajet"]):
		return false
	return str(state.get("phase", "")) == "shooting"

static func resolve_unpredictable_genius(state: Dictionary, squad: int, target_squad: int, roller: Callable) -> Dictionary:
	if not can_use_unpredictable_genius(state, squad):
		return {"error": "Unpredictable Genius requires a Madcap Meks Big Mek/Mek Gunz/Morkanaut/Wazbom Blastajet unit in your Shooting phase."}
	var rolled: Variant = roller.call()
	if not (rolled is int) or int(rolled) < 1 or int(rolled) > 6:
		return {"error": "Unpredictable Genius requires a 1-6 D6 roller."}
	var die := int(rolled)
	var or_state := _ensure_state(state)
	var effect := ""
	match die:
		1:
			effect = "target-4-invulnerable"
		2, 3:
			effect = "hop-splat"
		4:
			effect = "seekerz"
		5:
			effect = "lifted"
		6:
			effect = "runtified"
	or_state.unpredictable_genius[target_squad] = {
		"turn": int(state.get("turn", 0)),
		"phase_key": _phase_key(state),
		"owner": _squad_owner(state, squad),
		"shooter": squad,
		"effect": effect,
		"roll": die,
	}
	return {"error": "", "roll": die, "effect": effect, "mortal_wounds": 0}

static func unpredictable_genius_effect(state: Dictionary, target_squad: int) -> String:
	if not enabled(state):
		return ""
	var rec: Dictionary = state.orks_rules.get("unpredictable_genius", {}).get(target_squad, {})
	if rec.is_empty() or str(rec.get("phase_key", "")) != _phase_key(state):
		return ""
	return str(rec.get("effect", ""))

static func can_use_ard_as_nails(state: Dictionary, squad: int) -> bool:
	if not state.get("squads", {}).has(squad):
		return false
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner) or not has_detachment(state, owner, "brute-bosses"):
		return false
	return _squad_has_slug(state, squad, "warboss") or _squad_has_slug(state, squad, "warboss-in-mega-armour") or _squad_has_slug(state, squad, "beastboss")

static func resolve_ard_as_nails(state: Dictionary, squad: int, roller: Callable) -> Dictionary:
	if not can_use_ard_as_nails(state, squad):
		return {"error": "'Ard as Nails requires a Brute Bosses WARBOSS unit."}
	var rolled: Variant = roller.call()
	if not (rolled is int) or int(rolled) < 1 or int(rolled) > 6:
		return {"error": "'Ard as Nails requires a 1-6 D6 roller."}
	var die := int(rolled)
	var bonus := 1 if OrksWaaagh.is_riled_up(state, squad) else 0
	var survives := die + bonus >= 3
	var or_state := _ensure_state(state)
	or_state.fight_on_death[squad] = {
		"turn": int(state.get("turn", 0)),
		"phase_key": _phase_key(state),
		"roll": die,
		"survives": survives,
		"source": "ard-as-nails",
	}
	return {"error": "", "roll": die, "bonus": bonus, "survives": survives}

# ---------------------------------------------------------------------------
# Stratagems
# ---------------------------------------------------------------------------

static func _phase_matches(required: String, phase: String) -> bool:
	if required == "any" or required == phase:
		return true
	for part: String in required.split("_or_"):
		if part == phase:
			return true
	return false

static func _buff_active(state: Dictionary, squad: int, stratagem_id: String) -> bool:
	if not enabled(state):
		return false
	var rec: Dictionary = state.orks_rules.get("buffs", {}).get(stratagem_id, {}).get(squad, {})
	if rec.is_empty():
		return false
	return int(rec.get("turn", -1)) == int(state.get("turn", -2))

static func can_use_stratagem(state: Dictionary, player: int, squad: int, stratagem_id: String, target_squad: int = -1) -> String:
	if not player_enabled(state, player):
		return "Ork detachment rules are not enabled for this player."
	if not STRATAGEMS.has(stratagem_id):
		return "Unknown Ork stratagem."
	var spec: Dictionary = STRATAGEMS[stratagem_id]
	if not has_detachment(state, player, str(spec.detachment)):
		return "%s requires the %s detachment." % [str(spec.name), str(spec.detachment).capitalize()]
	if not state.get("squads", {}).has(squad) or int(state.squads[squad].get("owner", -1)) != player:
		return "Select a valid friendly unit."
	if bool(state.squads[squad].get("battle_shocked", false)) and stratagem_id != "breakin-heads":
		return "A Battle-shocked unit cannot be targeted by friendly stratagems."
	var phase := str(state.get("phase", ""))
	if not _phase_matches(str(spec.phase), phase):
		return "%s can only be used in the %s phase." % [str(spec.name), str(spec.phase).replace("_", " ").capitalize()]
	if int(state.get("cp", {}).get(player, 0)) < int(spec.cost):
		return "Not enough CP (%d required)." % int(spec.cost)
	if stratagem_id in ["infested-war-zone"]:
		return "" # The destroyed unit is targeted, not the living squad.
	for use: Dictionary in state.orks_rules.get("stratagem_uses", []):
		if int(use.get("player", -1)) == player and str(use.get("phase_key", "")) == _phase_key(state):
			if str(use.get("stratagem", "")) == stratagem_id:
				return "%s has already been used this phase." % str(spec.name)
			if int(use.get("squad", -1)) == squad:
				return "This unit has already been targeted by an Ork stratagem this phase."

	match stratagem_id:
		"fungus-fuel-injection":
			if not (_squad_has_keyword(state, squad, "ORKS") and (_squad_has_keyword(state, squad, "MOUNTED") or _squad_has_keyword(state, squad, "VEHICLE"))):
				return "FUNGUS-FUEL INJECTION targets an ORKS MOUNTED or VEHICLE unit."
		"close-range-dakka", "hit-em-harder", "breakin-heads", "orks-is-never-beaten":
			if not _squad_has_keyword(state, squad, "ORKS"):
				return "%s targets an ORKS unit." % str(spec.name)
		"mow-em-down":
			if not (_squad_has_keyword(state, squad, "ORKS") and _squad_has_keyword(state, squad, "VEHICLE") and not _squad_has_keyword(state, squad, "WALKER")):
				return "MOW 'EM DOWN targets an ORKS VEHICLE unit (excluding WALKER)."
		"unbridled-carnage":
			if not _squad_is_boyz(state, squad) or not bool(state.squads[squad].get("charged", false)):
				return "UNBRIDLED CARNAGE targets a BOYZ unit that made a Charge move this turn."
		"mob-mentality":
			if not (_squad_has_keyword(state, squad, "ORKS") and _squad_has_keyword(state, squad, "INFANTRY")) or _living_squad_models(state, squad).size() < 13:
				return "MOB MENTALITY targets an ORKS INFANTRY unit of 13+ models."
		"ere-we-go":
			if not (_squad_has_slug(state, squad, "boyz") or _squad_has_slug(state, squad, "beast-snagga-boyz")):
				return "'ERE WE GO targets a BOYZ or BEAST SNAGGA BOYZ unit."
		"where-dya-fink-youre-going":
			if not is_beast_snagga(state, squad):
				return "WHERE D'YA FINK YOU'RE GOING? targets a BEAST SNAGGA unit."
		"goaded-into-action", "instinctive-hunters":
			if not is_beast_snagga(state, squad):
				return "%s targets a BEAST SNAGGA unit." % str(spec.name)
		"speediest-freeks", "dakkastorm":
			if not is_speed_freeks(state, squad):
				return "%s targets a SPEED FREEKS unit." % str(spec.name)
		"delicious-eating-squigs":
			if not _squad_has_slug(state, squad, "rukkatrukk-squigbuggies"):
				return "DELICIOUS EATING SQUIGS targets a RUKKATRUKK SQUIGBUGGIES unit."
		"dread-power", "crazed-rampage", "stomping-juggernaut":
			if not (_squad_has_keyword(state, squad, "ORKS") and _squad_has_keyword(state, squad, "WALKER")):
				return "%s targets an ORKS WALKER unit." % str(spec.name)
			if stratagem_id in ["crazed-rampage"] and _squad_has_keyword(state, squad, "TITANIC"):
				return "CRAZED RAMPAGE excludes TITANIC units."
		"hulking-brutes", "too-arrogant-to-die", "armed-to-da-teef":
			if not (_squad_has_slug(state, squad, "meganobz") or _squad_has_slug(state, squad, "nobz")):
				return "%s targets a MEGANOBZ or NOBZ unit." % str(spec.name)
		"while-their-backs-are-turned", "mind-mostly-on-the-mission", "dubious-restraint":
			if not (_squad_has_slug(state, squad, "boyz") or _squad_has_slug(state, squad, "kommandos") or _squad_has_slug(state, squad, "stormboyz")):
				return "%s targets a BOYZ, KOMMANDOS or STORMBOYZ unit." % str(spec.name)
		"impending-krunch", "keep-it-runnin", "readied-brawlers":
			if not (_squad_has_keyword(state, squad, "ORKS") and (_squad_has_keyword(state, squad, "WAGON") or _squad_has_keyword(state, squad, "TRANSPORT"))):
				return "%s targets an ORKS WAGON/TRANSPORT unit." % str(spec.name)
		"gun-crazy-show-offs", "grab-it":
			if not _squad_has_any_slug(state, squad, ["breaka-boyz", "flash-gitz", "tankbustas"]):
				return "%s targets a BREAKA BOYZ/FLASH GITZ/TANKBUSTAS unit." % str(spec.name)
		"drive-by-bustin":
			if not (_squad_has_keyword(state, squad, "ORKS") and _squad_has_keyword(state, squad, "TRANSPORT")):
				return "DRIVE-BY BUSTIN' targets an ORKS TRANSPORT unit."
		"grot-shields":
			if not _squad_has_slug(state, squad, "gretchin"):
				return "GROT SHIELDS targets a GRETCHIN unit."
		"scarper":
			if not _squad_has_slug(state, squad, "gretchin"):
				return "SCARPER! targets a GRETCHIN unit."
		"infested-war-zone":
			if not _squad_has_slug(state, squad, "gretchin"):
				return "INFESTED WAR ZONE targets a GRETCHIN unit."
		"never-enough-dakka", "kustom-dakka", "glowin-dakka":
			if not (_squad_has_keyword(state, squad, "ORKS") and _squad_has_keyword(state, squad, "INFANTRY")):
				return "%s targets an ORKS INFANTRY unit." % str(spec.name)
		"vindictive-artillerists":
			if not _squad_has_slug(state, squad, "mek-gunz"):
				return "VINDICTIVE ARTILLERISTS targets a MEK GUNZ unit."
		"flyin-headbutt":
			if not is_aircraft_squad(state, squad):
				return "FLYIN' HEADBUTT targets an ORKS AIRCRAFT unit."
		"long-uncontrolled-bursts":
			if not (is_aircraft_squad(state, squad) or _squad_has_slug(state, squad, "deffkoptas")):
				return "LONG, UNCONTROLLED BURSTS targets an ORKS AIRCRAFT/DEFFKOPTAS unit."
		"whirligig-evasion":
			if not _squad_has_slug(state, squad, "deffkoptas"):
				return "WHIRLIGIG EVASION targets a DEFFKOPTAS unit."
	return ""

static func _squad_is_boyz(state: Dictionary, squad: int) -> bool:
	return _squad_has_slug(state, squad, "boyz") or _squad_has_slug(state, squad, "beast-snagga-boyz") or _squad_has_keyword(state, squad, "BOYZ")

static func activate_stratagem(state: Dictionary, player: int, squad: int, stratagem_id: String, target_squad: int = -1, roller: Callable = Callable()) -> Dictionary:
	var err := can_use_stratagem(state, player, squad, stratagem_id, target_squad)
	if not err.is_empty():
		return {"error": err}
	var or_state := _ensure_state(state)
	var spec: Dictionary = STRATAGEMS[stratagem_id]
	var cp_cost := int(spec.cost)
	if not state.has("cp") or not state.cp is Dictionary:
		state.cp = {}
	state.cp[player] = int(state.cp.get(player, 0)) - cp_cost
	or_state.stratagem_uses.append({"player": player, "squad": squad, "stratagem": stratagem_id, "phase_key": _phase_key(state), "turn": int(state.get("turn", 0))})
	var buffs := _ensure_subdict(or_state, "buffs")
	var table := _ensure_subdict(buffs, stratagem_id)
	table[squad] = {"turn": int(state.get("turn", 0)), "phase_key": _phase_key(state), "owner": player, "target": target_squad}

	var result := {"error": "", "cost_paid": cp_cost, "attacks": 0, "heal": 0}
	match stratagem_id:
		"breakin-heads":
			state.squads[squad].battle_shocked = false
		"dread-power", "da-boss-is-watchin":
			OrksWaaagh.set_riled_up(state, squad, int(state.get("turn", 1)) + 1, stratagem_id)
		"delicious-eating-squigs":
			var healed := 0
			for candidate: int in state.get("squads", {}):
				if candidate == squad or int(state.squads[candidate].get("owner", -1)) != player:
					continue
				if not _squad_has_keyword(state, candidate, "ORKS") or not _squad_has_keyword(state, candidate, "INFANTRY"):
					continue
				for model: int in _living_squad_models(state, candidate):
					var unit: Dictionary = state.units[model]
					var missing := int(unit.get("max_wounds", unit.get("wounds", 1))) - int(unit.get("wounds", 0))
					var applied := mini(missing, 3)
					unit.wounds = int(unit.get("wounds", 0)) + applied
					healed += applied
			result["heal"] = healed
		"impending-krunch":
			# Engine hook: the target WAGON charges and each engaged enemy makes a -1 Battle-shock roll.
			if target_squad >= 0 and state.get("squads", {}).has(target_squad):
				state.squads[target_squad].battle_shock_penalty = {"turn": int(state.get("turn", 0)), "value": 1}
		"unbridled-carnage":
			if not state.has("green_tide") or not state.green_tide is Dictionary:
				state.green_tide = {}
			if not state.green_tide.has("unbridled_carnage") or not state.green_tide.unbridled_carnage is Dictionary:
				state.green_tide.unbridled_carnage = {}
			state.green_tide.unbridled_carnage[squad] = {"turn": int(state.get("turn", 1)), "phase": str(state.get("phase", "fight"))}
		"dubious-restraint":
			if target_squad >= 0:
				var objectives: Array = state.get("mission", {}).get("objectives", [])
				if target_squad < objectives.size():
					objectives[target_squad]["secured_by"] = player
			result["objective"] = target_squad
	return result

static func fights_first(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	var rec: Dictionary = state.orks_rules.get("buffs", {}).get("visions-of-violence", {}).get(squad, {})
	return not rec.is_empty() and int(rec.get("turn", -1)) == int(state.get("turn", -2))

static func activate_visions_of_violence(state: Dictionary, player: int, squad: int) -> Dictionary:
	if not player_enabled(state, player) or not has_detachment(state, player, "wurrband"):
		return {"error": "Visions of Violence requires the Wurrband detachment."}
	if not _squad_has_keyword(state, squad, "PSYKER"):
		return {"error": "Visions of Violence requires an ORKS PSYKER unit."}
	var or_state := _ensure_state(state)
	var table := _ensure_subdict(_ensure_subdict(or_state, "buffs"), "visions-of-violence")
	table[squad] = {"turn": int(state.get("turn", 0)), "phase_key": _phase_key(state), "owner": player}
	return {"error": "", "fights_first": true}

static func powers_of_da_waaagh_strength_bonus(state: Dictionary, squad: int) -> int:
	if not state.get("squads", {}).has(squad):
		return 0
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner) or not has_detachment(state, owner, "wurrband"):
		return 0
	if not _squad_has_keyword(state, squad, "ORKS") or not _squad_has_keyword(state, squad, "PSYKER"):
		return 0
	var models := _living_squad_models(state, squad).size()
	return 1 + int(floor(float(models) / 5.0))

static func meks_warphead_rerolls_psychic(state: Dictionary, squad: int) -> bool:
	return _squad_has_enhancement(state, squad, "warphead")

static func activate_dreadherder(state: Dictionary, player: int, big_mek_squad: int, walker_squad: int) -> Dictionary:
	if not player_enabled(state, player) or not has_detachment(state, player, "dread-mob"):
		return {"error": "Dreadherder requires the Dread Mob detachment."}
	if not _squad_has_enhancement(state, big_mek_squad, "dreadherder"):
		return {"error": "Dreadherder requires a BIG MEK unit carrying the Dreadherder Enhancement."}
	if not (_squad_has_keyword(state, walker_squad, "ORKS") and _squad_has_keyword(state, walker_squad, "WALKER")):
		return {"error": "Dreadherder selects a friendly ORKS WALKER unit."}
	if _distance_to_squad(state, big_mek_squad, walker_squad) > 3.0 + Geometry.EPSILON:
		return {"error": "The selected ORKS WALKER unit must be within 3\" of the bearer."}
	var or_state := _ensure_state(state)
	var table := _ensure_subdict(_ensure_subdict(or_state, "buffs"), "dreadherder")
	table[walker_squad] = {"turn": int(state.get("turn", 0)), "phase_key": _phase_key(state), "owner": player}
	return {"error": "", "walker": walker_squad}

# ---------------------------------------------------------------------------
# FactionRegistry lifecycle and combat hooks
# ---------------------------------------------------------------------------

static func move_bonus(state: Dictionary, squad: int) -> float:
	if not enabled(state) or not state.get("squads", {}).has(squad):
		return 0.0
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner):
		return 0.0
	var bonus := 0.0
	if _squad_has_enhancement(state, squad, "follow-me-ladz"):
		bonus += 2.0
	if has_detachment(state, owner, "dread-mob") and _squad_has_enhancement(state, squad, "cybork-boosta"):
		bonus += 2.0
	if has_detachment(state, owner, "brute-bosses") and _squad_has_keyword(state, squad, "TRANSPORT"):
		for model: int in _living_squad_models(state, squad):
			for passenger: int in state.get("units", {}):
				var unit: Dictionary = state.units[passenger]
				if int(unit.get("embarked_transport", -1)) == model and _model_enhancement(unit) == "blitzboss":
					bonus += 2.0
					break
	if _buff_active(state, squad, "fungus-fuel-injection"):
		bonus += 2.0
	return bonus

static func advance_bonus(state: Dictionary, squad: int) -> int:
	if _buff_active(state, squad, "ere-we-go"):
		return 2
	return 0

static func blitz_brigade_advance_override(state: Dictionary, squad: int) -> int:
	if not enabled(state) or not state.get("squads", {}).has(squad):
		return 0
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner) or not has_detachment(state, owner, "blitz-brigade"):
		return 0
	return 6 if _squad_has_keyword(state, squad, "WAGON") else 0

static func can_reroll_charge(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not state.get("squads", {}).has(squad):
		return false
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner):
		return false
	if has_detachment(state, owner, "kult-of-speed") and _squad_has_enhancement(state, squad, "competitive-streak") and _squad_has_slug(state, squad, "deffkilla-wartrike"):
		return true
	if has_detachment(state, owner, "blitz-brigade") and _squad_has_keyword(state, squad, "WAGON"):
		return true
	return false

static func can_reroll_advance(state: Dictionary, squad: int) -> bool:
	return OrksWaaagh.can_reroll_advance(state, squad)

static func charge_after_advance(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not state.get("squads", {}).has(squad):
		return false
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner) or not has_detachment(state, owner, "kult-of-speed"):
		return false
	if not is_speed_freeks(state, squad):
		return false
	return bool(state.squads[squad].get("advanced", false)) or bool(state.squads[squad].get("fell_back", false))

static func charge_after_fallback(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not state.get("squads", {}).has(squad):
		return false
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner):
		return false
	if _squad_has_enhancement(state, squad, "kunnin-but-brutal") or _squad_has_enhancement(state, squad, "glory-hog"):
		return true
	if has_detachment(state, owner, "kult-of-speed") and is_speed_freeks(state, squad):
		return true
	if has_detachment(state, owner, "taktikal-brigade") and (_squad_has_slug(state, squad, "boyz") or _squad_has_slug(state, squad, "kommandos") or _squad_has_slug(state, squad, "stormboyz")):
		return true
	return false

static func shoot_after_fallback(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not state.get("squads", {}).has(squad):
		return false
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner):
		return false
	if _squad_has_enhancement(state, squad, "kunnin-but-brutal"):
		return true
	if has_detachment(state, owner, "kult-of-speed") and is_speed_freeks(state, squad):
		return true
	return false

static func allows_action_override(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not state.get("squads", {}).has(squad):
		return false
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner):
		return false
	var moved := bool(state.squads[squad].get("advanced", false)) or bool(state.squads[squad].get("fell_back", false))
	if not moved:
		return false
	if has_detachment(state, owner, "runt-swarm") and _squad_has_slug(state, squad, "gretchin"):
		return true
	if has_detachment(state, owner, "taktikal-brigade") and _buff_active(state, squad, "mind-mostly-on-the-mission"):
		return true
	return false

static func allows_first_turn_ingress(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not state.get("squads", {}).has(squad):
		return false
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner) or not has_detachment(state, owner, "flyboyz"):
		return false
	if int(state.get("battle_round", state.get("turn", 1))) != 1:
		return false
	return _squad_has_enhancement(state, squad, "impulsive-recon") and is_aircraft_squad(state, squad)

static func unit_has_cover(state: Dictionary, target_squad: int) -> bool:
	if not enabled(state) or not state.get("squads", {}).has(target_squad):
		return false
	if not _squad_has_enhancement(state, target_squad, "smoky-gubbinz"):
		return false
	if is_aircraft_squad(state, target_squad):
		return false
	return is_speed_freeks(state, target_squad)

static func unit_has_stealth(state: Dictionary, target_squad: int) -> bool:
	if not enabled(state) or not state.get("squads", {}).has(target_squad):
		return false
	if not _squad_has_enhancement(state, target_squad, "kill-kommanda"):
		return false
	return bool(state.squads[target_squad].get("attached", false)) or _living_squad_models(state, target_squad).size() > 1

static func ignores_cover(state: Dictionary, squad: int, _target_squad: int, melee: bool) -> bool:
	if melee or not enabled(state) or not state.get("squads", {}).has(squad):
		return false
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner) or not has_detachment(state, owner, "blitz-brigade"):
		return false
	if not _squad_has_enhancement(state, squad, "targetin-gizmos") or not _squad_has_keyword(state, squad, "WAGON"):
		return false
	return _wagon_has_embarked_big_mek(state, squad)

static func _wagon_has_embarked_big_mek(state: Dictionary, squad: int) -> bool:
	for model: int in _living_squad_models(state, squad):
		for passenger: int in state.get("units", {}):
			var unit: Dictionary = state.units[passenger]
			if int(unit.get("embarked_transport", -1)) != model or int(unit.get("wounds", 0)) <= 0:
				continue
			if _model_has_keyword(unit, "BIG MEK"):
				return true
	return false

static func invulnerable_save_override(state: Dictionary, unit: Dictionary, _melee: bool) -> int:
	if not enabled(state):
		return 0
	var squad := int(unit.get("squad", -1))
	var owner := int(unit.get("owner", -1))
	if not player_enabled(state, owner) or not has_detachment(state, owner, "brute-bosses"):
		return 0
	if not _model_has_keyword(unit, "TRANSPORT"):
		return 0
	for model: int in _living_squad_models(state, squad):
		for passenger: int in state.get("units", {}):
			var passenger_unit: Dictionary = state.units[passenger]
			if int(passenger_unit.get("embarked_transport", -1)) == model and _model_enhancement(passenger_unit) == "blitzboss":
				return 5
	return 0

static func toughness_bonus(state: Dictionary, squad: int) -> int:
	if not enabled(state) or not state.get("squads", {}).has(squad):
		return 0
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner):
		return 0
	var bonus := 0
	if _squad_has_enhancement(state, squad, "it-came-from-da-drops"):
		bonus += 1
	if unpredictable_genius_effect(state, squad) == "runtified":
		bonus -= 1
	return bonus

static func hit_bonus(state: Dictionary, squad: int, _model: int, target_squad: int, melee: bool) -> int:
	if not enabled(state) or not state.get("squads", {}).has(squad):
		return 0
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner):
		return 0
	var bonus := 0
	if not melee and has_detachment(state, owner, "flyboyz") and (is_aircraft_squad(state, squad) or _squad_has_slug(state, squad, "deffkoptas")) and OrksWaaagh.is_riled_up(state, squad):
		bonus += 1
	if not melee and unpredictable_genius_effect(state, target_squad) == "seekerz":
		bonus += 1
	return bonus

static func hit_reroll(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool, _weapon_keywords: Dictionary = {}) -> String:
	if not enabled(state) or not state.get("squads", {}).has(squad):
		return "none"
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner):
		return "none"
	if melee and state.get("units", {}).has(model) and _model_enhancement(state.units[model]) == "proper-killy":
		return "ones"
	if has_detachment(state, owner, "wreckas") and not melee and _squad_has_any_slug(state, squad, ["breaka-boyz", "flash-gitz", "tankbustas"]):
		if not EffectDescriptorEngine.is_authoritative("wreckas-hit-reroll") and (_near_any_objective(state, squad) or _near_any_objective(state, target_squad)):
			return "ones"
	if _buff_active(state, squad, "armed-to-da-teef"):
		return "all" if OrksWaaagh.is_riled_up(state, squad) else "ones"
	if _buff_active(state, squad, "dreadherder"):
		return "ones"
	if _buff_active(state, squad, "long-uncontrolled-bursts") and not melee and _squad_has_keyword(state, target_squad, "FLY"):
		return "all"
	return "none"

static func wound_reroll(_state: Dictionary, _squad: int, _model: int, _target_squad: int, _melee: bool) -> String:
	return "none"

static func attacker_wound_modifier(state: Dictionary, squad: int, _model: int, target_squad: int, melee: bool) -> int:
	if not enabled(state) or melee:
		return 0
	if _buff_active(state, squad, "kustom-dakka") and not _squad_has_keyword(state, target_squad, "MONSTER") and not _squad_has_keyword(state, target_squad, "VEHICLE"):
		return 1
	return 0

static func defender_wound_modifier(state: Dictionary, target_squad: int, strength: int, toughness: int, _melee: bool) -> int:
	if not enabled(state):
		return 0
	if _buff_active(state, target_squad, "hulking-brutes") and strength > toughness:
		return -1
	return 0

static func defender_hit_modifier(state: Dictionary, target_squad: int, melee: bool) -> int:
	if not enabled(state) or melee:
		return 0
	if _buff_active(state, target_squad, "speediest-freeks"):
		return -1
	return 0

static func speediest_freeks_negates_hit(state: Dictionary, target_squad: int, unmodified_roll: int) -> bool:
	if not enabled(state) or not _buff_active(state, target_squad, "speediest-freeks"):
		return false
	return unmodified_roll >= 1 and unmodified_roll <= 3

static func melee_attack_bonus(_state: Dictionary, _model: int, _weapon: Dictionary) -> int:
	# War Horde and Green Tide melee attack bonuses are applied directly by attack_plan.
	return 0

static func apply_weapon_bonuses(state: Dictionary, squad: int, model: int, target: int, melee: bool, profile: Dictionary) -> void:
	if not enabled(state) or not state.get("units", {}).has(model):
		return
	var unit: Dictionary = state.units[model]
	if not is_ork_model(unit):
		return
	var owner := int(unit.get("owner", -1))
	if not player_enabled(state, owner):
		return
	var kw: Dictionary = profile.get("keywords", {})
	var target_monster_vehicle := _squad_has_keyword(state, target, "MONSTER") or _squad_has_keyword(state, target, "VEHICLE")
	var riled := OrksWaaagh.is_riled_up(state, squad)

	# War Horde and Green Tide weapon bonuses are applied by attack_plan via their own modules.
	if has_detachment(state, owner, "da-big-hunt"):
		if is_beast_snagga(state, squad) and target_monster_vehicle:
			profile["ap"] = int(profile.get("ap", 0)) - 1
	if has_detachment(state, owner, "kult-of-speed"):
		if not melee and is_speed_freeks(state, squad) and (bool(state.squads[squad].get("advanced", false)) or bool(state.squads[squad].get("fell_back", false))):
			kw["assault"] = true
		if _buff_active(state, squad, "dakkastorm"):
			kw["sustained-hits"] = maxi(int(kw.get("sustained-hits", 0)), 1)
	if has_detachment(state, owner, "dread-mob"):
		var button := try_dat_button_bonuses(state, squad)
		if not button.is_empty():
			if int(button.get("attacks", 0)) > 0 and not (profile.get("attacks") is String):
				profile["attacks"] = int(profile.get("attacks", 0)) + int(button.get("attacks", 0))
			profile["strength"] = int(profile.get("strength", 0)) + int(button.get("strength", 0))
			profile["ap"] = int(profile.get("ap", 0)) - int(button.get("ap", 0))
	if has_detachment(state, owner, "bully-boyz"):
		if melee and (_squad_has_slug(state, squad, "meganobz") or _squad_has_slug(state, squad, "nobz")):
			kw["sustained-hits"] = maxi(int(kw.get("sustained-hits", 0)), 1)
	if has_detachment(state, owner, "taktikal-brigade"):
		if melee and (_squad_has_slug(state, squad, "kommandos") or _squad_has_slug(state, squad, "stormboyz")) and _squad_has_enhancement(state, squad, "throat-slittas"):
			if not target_monster_vehicle:
				kw["lethal-hits"] = true
	if has_detachment(state, owner, "blitz-brigade"):
		if not melee and _squad_has_enhancement(state, squad, "targetin-gizmos") and _squad_has_keyword(state, squad, "WAGON") and _wagon_has_embarked_big_mek(state, squad):
			kw["ignores-cover"] = true
			if riled:
				kw["sustained-hits"] = maxi(int(kw.get("sustained-hits", 0)), 1)
	if has_detachment(state, owner, "shoota-boyz"):
		if not melee and _squad_has_keyword(state, squad, "ORKS") and _squad_has_keyword(state, squad, "INFANTRY"):
			kw["assault"] = true
			if riled:
				profile["range_inches"] = float(profile.get("range_inches", 0.0)) + 3.0
		var model_enhancement := _model_enhancement(unit)
		if model_enhancement == "supa-glowy-fing" and not melee and not _model_has_keyword(unit, "WEIRDBOY"):
			kw["anti-infantry"] = maxi(int(kw.get("anti-infantry", 0)), 4)
			kw["devastating-wounds"] = true
			kw["supa-hazardous"] = true
		if model_enhancement == "targetin-squigs" and not melee and not kw.get("torrent", false):
			profile["range_inches"] = float(profile.get("range_inches", 0.0)) + 3.0
		if _buff_active(state, squad, "never-enough-dakka"):
			kw["sustained-hits"] = maxi(int(kw.get("sustained-hits", 0)), 1)
		if _buff_active(state, squad, "glowin-dakka") and _distance_to_squad(state, squad, target) <= 9.0 + Geometry.EPSILON:
			profile["ap"] = int(profile.get("ap", 0)) - 1
	if has_detachment(state, owner, "madcap-meks"):
		if unpredictable_genius_effect(state, target) == "lifted":
			kw["ignores-cover"] = true
	if has_detachment(state, owner, "brute-bosses"):
		if melee and state.get("units", {}).has(model) and _model_enhancement(unit) == "brutal-but-kunnin":
			profile["damage"] = int(profile.get("damage", 0)) + 1
	if has_detachment(state, owner, "wurrband"):
		if _squad_has_keyword(state, squad, "PSYKER") and (kw.get("psychic", false) or str(profile.get("name", "")).to_lower().contains("psychic")):
			profile["strength"] = int(profile.get("strength", 0)) + powers_of_da_waaagh_strength_bonus(state, squad)
	# Weapon-granting Enhancements add their own profiles; they are not merged into another weapon.

	# Shared stratagem buffs.
	if _buff_active(state, squad, "close-range-dakka") and not melee:
		kw["rapid-fire"] = int(kw.get("rapid-fire", 0)) + 1
	if _buff_active(state, squad, "mow-em-down") and melee:
		kw["cleave"] = int(kw.get("cleave", 0)) + 1
	if _buff_active(state, squad, "hit-em-harder") and melee:
		kw["lethal-hits"] = true
	if _buff_active(state, squad, "vindictive-artillerists") and not melee:
		kw["lethal-hits"] = true
		kw["sustained-hits"] = maxi(int(kw.get("sustained-hits", 0)), 1)
	profile["keywords"] = kw

static func _distance_to_squad(state: Dictionary, left: int, right: int) -> float:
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


# --- Unified dispatcher interactive hooks (Milestone B completion) ---

static func interactive_actions(state: Dictionary, player: int) -> Array:
	var out: Array = []
	if not enabled(state):
		return out
	if OrksWaaagh.war_cry_available(state, player):
		out.append({"action_id": "waaagh-war-cry", "label": "Call da Waaagh! (War Cry)", "cp_cost": 0, "capability_id": "waaagh-war-cry", "summary": "Once per battle in Command phase: Waaagh! units are Riled Up until next turn."})
	var squad_ids: Array = state.get("squads", {}).keys()
	squad_ids.sort()
	var big_mek_squads: Array[int] = []
	var walker_squads: Array[int] = []
	for squad_var: Variant in squad_ids:
		var squad := int(squad_var)
		if int(state.squads[squad].get("owner", -1)) != player or _living_squad_models(state, squad, true).is_empty():
			continue
		if _squad_has_keyword(state, squad, "PSYKER"):
			out.append({"action_id": "visions-of-violence", "label": "Visions of Violence", "cp_cost": 0, "capability_id": "visions-of-violence", "squad": squad, "summary": "Psyker unit channels da Waaagh! with violent visions."})
		for model: int in _living_squad_models(state, squad, true):
			var slug := _slug_from_identity(str(state.units[model].get("definition_id", "")))
			if slug.contains("big-mek") and squad not in big_mek_squads:
				big_mek_squads.append(squad)
			if ("walker" in slug or "dread" in slug or "killa-kan" in slug) and squad not in walker_squads:
				walker_squads.append(squad)
	for big_mek_squad: int in big_mek_squads:
		for walker_squad: int in walker_squads:
			if out.size() > 24:
				break
			out.append({"action_id": "dreadherder", "label": "Dreadherder", "cp_cost": 0, "capability_id": "dreadherder", "squad": big_mek_squad, "target_squad": walker_squad, "summary": "Big Mek herds the walker squad with da Waaagh! energy."})
	return out


static func execute_interactive_action(state: Dictionary, player: int, action_id: String, squad: int = -1, target_squad: int = -1, params: Dictionary = {}, roller: Callable = Callable()) -> Dictionary:
	match action_id:
		"waaagh-war-cry":
			return OrksWaaagh.call_war_cry(state, player)
		"visions-of-violence":
			return activate_visions_of_violence(state, player, squad)
		"dreadherder":
			return activate_dreadherder(state, player, squad, target_squad)
	return {"error": "Unknown Orks interactive action: " + action_id}
