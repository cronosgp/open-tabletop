extends RefCounted
## Necrons 11e detachment rules module (12 standard detachments, Necrons App v1.2).
##
## Source: verified local Wahapedia 11e Necrons slice
## `.tools/wahapedia/11e/necrons/20261031T053336Z-necrons-slice` (book 000000029, App v1.2).
## Awakened Dynasty mechanics remain delegated to `awakened_dynasty.gd`; Canoptek Court
## mechanics remain delegated to `canoptek_court.gd`. This module owns detachment identity,
## all 42 standard Enhancements, all 63 standard Stratagems, and the FactionRegistry
## lifecycle/combat hooks for the 10 newly implemented detachments.
##
## Boarding Actions detachments (Tomb Ship Complement 000000959, Deranged Outcasts
## 000000960, Canoptek Harvesters 000000961, Harbinger Cabal 000001140) are excluded.

const Capabilities = preload("res://scripts/edition_11/capabilities.gd")
const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const Objectives = preload("res://scripts/edition_11/objectives.gd")
const DetachmentStateScript = preload("res://scripts/edition_11/detachment_state.gd")

const ID := "necrons-detachments-2026-12-v1"
const FACTION := "Necrons"
const DETACHMENT_ID := "awakened-dynasty"
const SOURCE_BOOK_ID := "000000029"
const SOURCE_BOOK_VERSION := "1.2"
const SOURCE_SNAPSHOT_ID := "20261031T053336Z"

const SUPPORTED_DETACHMENT_CAPABILITIES := [
	"awakened-dynasty", "canoptek-court", "annihilation-legion", "obeisance-phalanx",
	"hypercrypt-legion", "starshatter-arsenal", "cryptek-conclave", "cursed-legion",
	"pantheon-of-woe", "hand-of-the-dynasty", "skyshroud-spearhead", "phaerons-armoury",
]

const DETACHMENTS := {
	"awakened-dynasty": {
		"id": "awakened-dynasty", "source_id": "000000756", "name": "Awakened Dynasty", "dp": 3,
		"force_dispositions": ["take-and-hold", "priority-assets"],
		"rule_name": "Command Protocols", "tags": [], "supported": true,
	},
	"canoptek-court": {
		"id": "canoptek-court", "source_id": "000000816", "name": "Canoptek Court", "dp": 2,
		"force_dispositions": ["take-and-hold"],
		"rule_name": "Power Matrix", "tags": [], "supported": true,
	},
	"annihilation-legion": {
		"id": "annihilation-legion", "source_id": "000000815", "name": "Annihilation Legion", "dp": 2,
		"force_dispositions": ["purge-the-foe"],
		"rule_name": "Annihilation Protocol", "tags": [], "supported": true,
	},
	"obeisance-phalanx": {
		"id": "obeisance-phalanx", "source_id": "000000817", "name": "Obeisance Phalanx", "dp": 2,
		"force_dispositions": ["disruption"],
		"rule_name": "Worthy Foes", "tags": [], "supported": true,
	},
	"hypercrypt-legion": {
		"id": "hypercrypt-legion", "source_id": "000000818", "name": "Hypercrypt Legion", "dp": 2,
		"force_dispositions": ["reconnaissance"],
		"rule_name": "Hyperphasing", "tags": [], "supported": true,
	},
	"starshatter-arsenal": {
		"id": "starshatter-arsenal", "source_id": "000000985", "name": "Starshatter Arsenal", "dp": 3,
		"force_dispositions": ["priority-assets", "purge-the-foe"],
		"rule_name": "Relentless Onslaught", "tags": [], "supported": true,
	},
	"cryptek-conclave": {
		"id": "cryptek-conclave", "source_id": "000001127", "name": "Cryptek Conclave", "dp": 2,
		"force_dispositions": ["priority-assets"],
		"rule_name": "Technosorcerous Augmentations", "tags": [], "supported": true,
	},
	"cursed-legion": {
		"id": "cursed-legion", "source_id": "000001128", "name": "Cursed Legion", "dp": 2,
		"force_dispositions": ["purge-the-foe"],
		"rule_name": "Cold Fervour", "tags": [], "supported": true,
	},
	"pantheon-of-woe": {
		"id": "pantheon-of-woe", "source_id": "000001129", "name": "Pantheon of Woe", "dp": 2,
		"force_dispositions": ["disruption"],
		"rule_name": "Cosmic Distortion", "tags": [], "supported": true,
	},
	"hand-of-the-dynasty": {
		"id": "hand-of-the-dynasty", "source_id": "000001191", "name": "Hand of the Dynasty", "dp": 1,
		"force_dispositions": ["take-and-hold"],
		"rule_name": "Hypermotility Protocols", "tags": ["dynasty"], "supported": true,
	},
	"skyshroud-spearhead": {
		"id": "skyshroud-spearhead", "source_id": "000001192", "name": "Skyshroud Spearhead", "dp": 1,
		"force_dispositions": ["reconnaissance"],
		"rule_name": "Transdimensional Deployment", "tags": [], "supported": true,
	},
	"phaerons-armoury": {
		"id": "phaerons-armoury", "source_id": "000001193", "name": "The Phaeron's Armoury", "dp": 1,
		"force_dispositions": ["priority-assets"],
		"rule_name": "Empowered Engines", "tags": ["hypercrypt"], "supported": true,
	},
}

## Eligibility transcribed from Datasheets_enhancements.csv (datasheet -> Enhancement rows).
## Pantheon of Woe's four C'tan Shard Enhancements are admitted on their exact datasheet
## slugs even though three of those datasheets carry the EPIC HERO keyword.
const ENHANCEMENTS := {
	# Awakened Dynasty (000000756)
	"veil-of-darkness": {
		"id": "000008372002", "name": "Veil of Darkness", "cost": 20, "detachment": "awakened-dynasty",
		"allowed_slugs": ["catacomb-command-barge", "chronomancer", "geomancer", "hexmark-destroyer", "lokhust-lord", "overlord", "overlord-with-translocation-shroud", "plasmancer", "psychomancer", "royal-warden", "skorpekh-lord", "technomancer"],
		"description": "NECRONS model only. (Once per battle, per army) At the end of your opponent’s turn, if this unit is unengaged, you can use this ability. If you do: Place this unit in strategic reserves. This unit has Deep Strike until the start of your next Shooting phase. This unit must make an ingress move in your next Movement phase (including in your first turn).",
	},
	"nether-realm-casket": {
		"id": "000008372003", "name": "Nether-realm Casket", "cost": 20, "detachment": "awakened-dynasty",
		"allowed_slugs": ["catacomb-command-barge", "chronomancer", "geomancer", "hexmark-destroyer", "lokhust-lord", "overlord", "overlord-with-translocation-shroud", "plasmancer", "psychomancer", "royal-warden", "skorpekh-lord", "technomancer"],
		"description": "NECRONS model only. While the bearer is leading a unit, models in that unit have the Stealth ability.",
	},
	"phasal-subjugator-aura": {
		"id": "000008372004", "name": "Phasal Subjugator (Aura)", "cost": 35, "detachment": "awakened-dynasty",
		"allowed_slugs": ["catacomb-command-barge", "chronomancer", "geomancer", "hexmark-destroyer", "lokhust-lord", "overlord", "overlord-with-translocation-shroud", "plasmancer", "psychomancer", "royal-warden", "skorpekh-lord", "technomancer"],
		"description": "NECRONS model only. While a friendly NECRONS unit (excluding CHARACTER units) is within 6\" of the bearer, each time a model in that unit makes an attack, add 1 to the Hit roll.",
	},
	"enaegic-dermal-bond": {
		"id": "000008372005", "name": "Enaegic Dermal Bond", "cost": 30, "detachment": "awakened-dynasty",
		"allowed_slugs": ["catacomb-command-barge", "chronomancer", "geomancer", "hexmark-destroyer", "lokhust-lord", "overlord", "overlord-with-translocation-shroud", "plasmancer", "psychomancer", "royal-warden", "skorpekh-lord", "technomancer"],
		"description": "NECRONS model only. The bearer has the Feel No Pain 4+ ability.",
	},
	# Annihilation Legion (000000815)
	"eternal-madness": {
		"id": "000008543002", "name": "Eternal Madness", "cost": 20, "detachment": "annihilation-legion",
		"allowed_slugs": ["catacomb-command-barge", "chronomancer", "geomancer", "hexmark-destroyer", "lokhust-lord", "overlord", "overlord-with-translocation-shroud", "plasmancer", "psychomancer", "royal-warden", "skorpekh-lord", "technomancer"],
		"description": "NECRONS model only. In the Fight phase, each time a model in the bearer’s unit is destroyed, if that model has not fought this phase, roll one D6: on a 4+, do not remove the destroyed model from play; it can fight after the attacking models unit has finished making its attacks, and is then removed from play.",
	},
	"ingrained-superiority": {
		"id": "000008543003", "name": "Ingrained Superiority", "cost": 5, "detachment": "annihilation-legion",
		"allowed_slugs": ["catacomb-command-barge", "chronomancer", "geomancer", "hexmark-destroyer", "lokhust-lord", "overlord", "overlord-with-translocation-shroud", "plasmancer", "psychomancer", "royal-warden", "skorpekh-lord", "technomancer"],
		"description": "NECRONS model only. Each time a model in the bearer’s unit makes an attack, on a Critical Wound, improve the Armour Penetration characteristic of that attack by 1.",
	},
	"soulless-reaper": {
		"id": "000008543004", "name": "Soulless Reaper", "cost": 15, "detachment": "annihilation-legion",
		"allowed_slugs": ["hexmark-destroyer", "lokhust-lord", "skorpekh-lord"],
		"description": "DESTROYER CULT model only. Each time an enemy unit within Engagement Range of the bearer’s unit is selected to Fall Back, roll one D6: on a 3+, that unit cannot Fall Back this phase and must Remain Stationary.",
	},
	"eldritch-nightmare": {
		"id": "000008543005", "name": "Eldritch Nightmare", "cost": 10, "detachment": "annihilation-legion",
		"allowed_slugs": ["hexmark-destroyer", "lokhust-lord", "skorpekh-lord"],
		"description": "DESTROYER CULT model only. At the start of the Fight phase, each enemy unit within Engagement Range of the bearer must take a Battle-shock test.",
	},
	# Canoptek Court (000000816)
	"dimensional-sanctum": {
		"id": "000008546002", "name": "Dimensional Sanctum", "cost": 20, "detachment": "canoptek-court",
		"allowed_slugs": ["chronomancer", "geomancer", "plasmancer", "psychomancer", "technomancer"],
		"description": "CRYPTEK model only. Models in the bearer’s unit have the Infiltrators ability.",
	},
	"hyperphasic-fulcrum": {
		"id": "000008546003", "name": "Hyperphasic Fulcrum", "cost": 15, "detachment": "canoptek-court",
		"allowed_slugs": ["chronomancer", "geomancer", "plasmancer", "psychomancer", "technomancer"],
		"description": "CRYPTEK model only. While the bearer is leading a unit, if that unit is wholly within your army’s Power Matrix, each time a model in that unit makes an attack, re-roll a Wound roll of 1.",
	},
	"autodivinator": {
		"id": "000008546004", "name": "Autodivinator", "cost": 15, "detachment": "canoptek-court",
		"allowed_slugs": ["chronomancer", "geomancer", "plasmancer", "psychomancer", "technomancer"],
		"description": "CRYPTEK model only. Each time your opponent gains a CP as the result of an ability, roll one D6: on a 2+, you also gain 1CP.",
	},
	"metalodermal-tesla-weave": {
		"id": "000008546005", "name": "Metalodermal Tesla Weave", "cost": 10, "detachment": "canoptek-court",
		"allowed_slugs": ["chronomancer", "geomancer", "plasmancer", "psychomancer", "technomancer"],
		"description": "CRYPTEK model only. Once per phase, when an enemy unit selects the bearer’s unit as a target of a charge, roll one D6: on a 2-5, that enemy unit suffers D3 mortal wounds; on a 6, that enemy unit suffers 3 mortal wounds.",
	},
	# Obeisance Phalanx (000000817)
	"honourable-combatant": {
		"id": "000008550002", "name": "Honourable Combatant", "cost": 10, "detachment": "obeisance-phalanx",
		"allowed_slugs": ["overlord", "overlord-with-translocation-shroud"],
		"description": "OVERLORD model only. Each time the bearer’s unit destroys an enemy CHARACTER unit, your opponent loses 1CP if they have any.",
	},
	"unflinching-will": {
		"id": "000008550003", "name": "Unflinching Will", "cost": 20, "detachment": "obeisance-phalanx",
		"allowed_slugs": ["overlord", "overlord-with-translocation-shroud"],
		"description": "OVERLORD model only. The bearer’s melee weapons have the [PRECISION] and [ANTI-INFANTRY 5+] abilities.",
	},
	"warrior-noble": {
		"id": "000008550004", "name": "Warrior Noble", "cost": 15, "detachment": "obeisance-phalanx",
		"allowed_slugs": ["overlord", "overlord-with-translocation-shroud"],
		"description": "OVERLORD model only. Each time a melee attack targets the bearer’s unit, subtract 1 from the Hit roll.",
	},
	"eternal-conqueror": {
		"id": "000008550005", "name": "Eternal Conqueror", "cost": 25, "detachment": "obeisance-phalanx",
		"allowed_slugs": ["overlord", "overlord-with-translocation-shroud"],
		"description": "OVERLORD model only. Each time a model in the bearer’s unit makes an attack that targets an enemy unit within range of an objective marker, you can re-roll the Hit roll.",
	},
	# Hypercrypt Legion (000000818)
	"dimensional-overseer": {
		"id": "000008554002", "name": "Dimensional Overseer", "cost": 25, "detachment": "hypercrypt-legion",
		"allowed_slugs": ["catacomb-command-barge", "chronomancer", "geomancer", "hexmark-destroyer", "lokhust-lord", "overlord", "overlord-with-translocation-shroud", "plasmancer", "psychomancer", "royal-warden", "skorpekh-lord", "technomancer"],
		"description": "NECRONS model only. While the bearer is on the battlefield or in Strategic Reserves, add one to the number of units from your army that you can select for the Hyperphasing rule.",
	},
	"arisen-tyrant": {
		"id": "000008554003", "name": "Arisen Tyrant", "cost": 25, "detachment": "hypercrypt-legion",
		"allowed_slugs": ["catacomb-command-barge", "chronomancer", "geomancer", "hexmark-destroyer", "lokhust-lord", "overlord", "overlord-with-translocation-shroud", "plasmancer", "psychomancer", "royal-warden", "skorpekh-lord", "technomancer"],
		"description": "NECRONS model only. Each time a model in the bearer’s unit makes an attack, re-roll a Hit roll of 1. If the bearer’s unit was set up on the battlefield this turn, you can re-roll the Hit roll instead.",
	},
	"hyperspatial-transfer-node": {
		"id": "000008554004", "name": "Hyperspatial Transfer Node", "cost": 15, "detachment": "hypercrypt-legion",
		"allowed_slugs": ["catacomb-command-barge", "chronomancer", "geomancer", "hexmark-destroyer", "lokhust-lord", "overlord", "overlord-with-translocation-shroud", "plasmancer", "psychomancer", "royal-warden", "skorpekh-lord", "technomancer"],
		"description": "NECRONS model only. Each time the bearer’s unit Advances, do not make an Advance roll for it. Instead, until the end of the phase, add 6\" to the Move characteristic of models in the bearer’s unit.",
	},
	"osteoclave-fulcrum": {
		"id": "000008554005", "name": "Osteoclave Fulcrum", "cost": 20, "detachment": "hypercrypt-legion",
		"allowed_slugs": ["catacomb-command-barge", "chronomancer", "geomancer", "hexmark-destroyer", "lokhust-lord", "overlord", "overlord-with-translocation-shroud", "plasmancer", "psychomancer", "royal-warden", "skorpekh-lord", "technomancer"],
		"description": "NECRONS model only. Models in the bearer’s unit have the Deep Strike ability.",
	},
	# Starshatter Arsenal (000000985)
	"dread-majesty-aura": {
		"id": "000009749002", "name": "Dread Majesty (Aura)", "cost": 30, "detachment": "starshatter-arsenal",
		"allowed_slugs": ["catacomb-command-barge", "overlord", "overlord-with-translocation-shroud"],
		"description": "Overlord or Catacomb Command Barge model only. While a friendly NECRONS unit (excluding Monster and Titanic units) is within 6\" of the bearer, each time a model in that unit makes an attack, re-roll a Hit roll of 1 and re-roll a Wound roll of 1.",
	},
	"miniaturised-nebuloscope": {
		"id": "000009749003", "name": "Miniaturised Nebuloscope", "cost": 15, "detachment": "starshatter-arsenal",
		"allowed_slugs": ["catacomb-command-barge", "chronomancer", "geomancer", "hexmark-destroyer", "lokhust-lord", "overlord", "overlord-with-translocation-shroud", "plasmancer", "psychomancer", "royal-warden", "skorpekh-lord", "technomancer"],
		"description": "NECRONS model only. Ranged weapons equipped by models in the bearer’s unit have the [IGNORES COVER] ability.",
	},
	"demanding-leader": {
		"id": "000009749004", "name": "Demanding Leader", "cost": 10, "detachment": "starshatter-arsenal",
		"allowed_slugs": ["catacomb-command-barge", "chronomancer", "geomancer", "hexmark-destroyer", "lokhust-lord", "overlord", "overlord-with-translocation-shroud", "plasmancer", "psychomancer", "royal-warden", "skorpekh-lord", "technomancer"],
		"description": "NECRONS model only. In your Command phase, select one friendly Necrons Vehicle or Necrons Mounted unit (excluding Titanic units) within 6\" of the bearer. Until the start of your next Command phase, that unit is eligible to shoot in a turn in which it Fell Back.",
	},
	"chrono-impedance-fields": {
		"id": "000009749005", "name": "Chrono-impedance Fields", "cost": 25, "detachment": "starshatter-arsenal",
		"allowed_slugs": ["catacomb-command-barge", "chronomancer", "geomancer", "hexmark-destroyer", "lokhust-lord", "overlord", "overlord-with-translocation-shroud", "plasmancer", "psychomancer", "royal-warden", "skorpekh-lord", "technomancer"],
		"description": "NECRONS model only. In your Command phase, select one friendly Necrons Vehicle or Necrons Mounted unit (excluding Titanic units) within 6\" of the bearer. Until the start of your next Command phase, each time an attack is allocated to a model in that unit, subtract 1 from the Damage characteristic of that attack.",
	},
	# Cryptek Conclave (000001127)
	"quantum-abacus": {
		"id": "000010664002", "name": "Quantum Abacus", "cost": 15, "detachment": "cryptek-conclave",
		"allowed_slugs": ["catacomb-command-barge", "chronomancer", "geomancer", "hexmark-destroyer", "lokhust-lord", "overlord", "overlord-with-translocation-shroud", "plasmancer", "psychomancer", "royal-warden", "skorpekh-lord", "technomancer"],
		"description": "NECRONS model only. Each time you select the bearer’s unit as the target of a Stratagem, roll one D6, adding 1 if it is within range of one or more objectives: on a 4+, you gain 1CP.",
	},
	"atomic-disintegrators": {
		"id": "000010664003", "name": "Atomic Disintegrators", "cost": 10, "detachment": "cryptek-conclave",
		"allowed_slugs": ["chronomancer", "geomancer", "plasmancer", "psychomancer", "technomancer"],
		"description": "Cryptek model only. In your Shooting phase, each time the bearer’s unit is selected to shoot, when selecting an ability for the Technosorcerous Augmentations Detachment rule, you can also select from the following abilities: [ANTI-MONSTER 5+], [ANTI-VEHICLE 5+].",
	},
	"gauntlet-of-compression": {
		"id": "000010664004", "name": "Gauntlet of Compression", "cost": 20, "detachment": "cryptek-conclave",
		"allowed_slugs": ["catacomb-command-barge", "chronomancer", "geomancer", "hexmark-destroyer", "lokhust-lord", "overlord", "overlord-with-translocation-shroud", "plasmancer", "psychomancer", "royal-warden", "skorpekh-lord", "technomancer"],
		"description": "NECRONS model only. Add 6\" to the Range characteristic of ranged weapons equipped by models in the bearer’s unit.",
	},
	"gravitic-bolas": {
		"id": "000010664005", "name": "Gravitic Bolas", "cost": 15, "detachment": "cryptek-conclave",
		"allowed_slugs": ["chronomancer", "geomancer", "plasmancer", "psychomancer", "technomancer"],
		"description": "Cryptek model only. In your Shooting phase, after the bearer has shot, select one enemy unit hit by one or more of those attacks (excluding TITANIC units); until the start of your next turn, that enemy unit is pinned. While a unit is pinned, subtract 2 from that unit’s Move characteristic and subtract 2 from Charge rolls made for that unit.",
	},
	# Cursed Legion (000001128)
	"destroyer-ankh": {
		"id": "000010668002", "name": "Destroyer Ankh", "cost": 20, "detachment": "cursed-legion",
		"allowed_slugs": ["catacomb-command-barge", "overlord", "overlord-with-translocation-shroud"],
		"description": "Catacomb Command Barge or Overlord model only. The bearer has the Destroyer Cult keyword. Add 2\" to the Move characteristic of models in the bearer’s unit and add 2 to the Attacks characteristic of melee weapons equipped by the bearer.",
	},
	"murdermind": {
		"id": "000010668003", "name": "Murdermind", "cost": 15, "detachment": "cursed-legion",
		"allowed_slugs": ["chronomancer", "geomancer", "plasmancer", "psychomancer", "technomancer"],
		"description": "CRYPTEK model only. The bearer has the DESTROYER CULT keyword. Add 3\" to the Move characteristic of the bearer.",
	},
	"mark-of-the-nekrosor": {
		"id": "000010668004", "name": "Mark of the Nekrosor", "cost": 20, "detachment": "cursed-legion",
		"allowed_slugs": ["hexmark-destroyer", "lokhust-lord", "skorpekh-lord"],
		"description": "Destroyer Cult model only. Each time a model in the bearer’s unit makes an attack, add 1 to the Hit roll.",
	},
	"cursed-circlet": {
		"id": "000010668005", "name": "Cursed Circlet", "cost": 25, "detachment": "cursed-legion",
		"allowed_slugs": ["hexmark-destroyer", "lokhust-lord", "skorpekh-lord"],
		"description": "Destroyer Cult model only. In your opponent’s Shooting phase, when an enemy unit has shot, if a model in this unit was destroyed by those attacks, this unit can make a surge move of up to D6\".",
	},
	# Pantheon of Woe (000001129)
	"singularity-matrix": {
		"id": "000010672002", "name": "Singularity Matrix", "cost": 45, "detachment": "pantheon-of-woe",
		"epic_hero_allowed": true, "allowed_slugs": ["ctan-shard-of-the-deceiver"],
		"description": "C’tan Shard of the Deceiver model only. This model has the following ability: Lord of Deceit (Aura): Once per turn, when your opponent targets a unit from their army within 12\" of this model with a stratagem, you can use this ability. If you do increase the CP cost of that use of that stratagem by 1CP.",
	},
	"quantum-goad": {
		"id": "000010672003", "name": "Quantum Goad", "cost": 45, "detachment": "pantheon-of-woe",
		"epic_hero_allowed": true, "allowed_slugs": ["ctan-shard-of-the-nightbringer"],
		"description": "C’tan Shard of the Nightbringer model only. This model is eligible to declare a charge in a turn in which it Advanced.",
	},
	"animus-damper": {
		"id": "000010672004", "name": "Animus Damper", "cost": 35, "detachment": "pantheon-of-woe",
		"epic_hero_allowed": true, "allowed_slugs": ["ctan-shard-of-the-void-dragon"],
		"description": "C’tan Shard of the Void Dragon model only. Once per turn, at the start of your opponent’s Shooting phase, select one enemy VEHICLE unit visible to the bearer. That unit must take a Leadership test. Until the end of the phase, each time a model in that unit makes an attack, subtract 1 from the Hit roll and, if that Leadership test was failed, subtract 1 from the Wound roll as well.",
	},
	"reletavistic-tether": {
		"id": "000010672005", "name": "Reletavistic Tether", "cost": 40, "detachment": "pantheon-of-woe",
		"epic_hero_allowed": true, "allowed_slugs": ["transcendent-ctan"],
		"description": "Transcendent C’tan model only. In your turn, when this unit makes an ingress/advance move using its Transdimensional Displacement ability, this unit can end that move more than 6\" horizontally from all enemy units (instead of more than 8\"). When this unit ends that move within 8\" of an enemy unit, this unit is not eligible to declare a charge until the end of the turn.",
	},
	# Hand of the Dynasty (000001191)
	"enlivened-sentinels": {
		"id": "000010883002", "name": "Enlivened Sentinels", "cost": 20, "detachment": "hand-of-the-dynasty",
		"allowed_slugs": ["necron-warriors"],
		"description": "NECRON WARRIORS unit only. This unit has Scouts 5\"",
	},
	"tools-of-dominion": {
		"id": "000010883003", "name": "Tools of Dominion", "cost": 15, "detachment": "hand-of-the-dynasty",
		"allowed_slugs": ["immortals"],
		"description": "IMMORTALS unit only. This unit’s ranged attacks have [RAPID FIRE 1].",
	},
	# Skyshroud Spearhead (000001192)
	"recursive-reanimation": {
		"id": "000010887002", "name": "Recursive Reanimation", "cost": 5, "detachment": "skyshroud-spearhead",
		"allowed_slugs": ["tomb-blades"],
		"description": "TOMB BLADES unit only. When this unit activates its Reanimation Protocols, +1 to the roll.",
	},
	"deepening-madness": {
		"id": "000010887003", "name": "Deepening Madness", "cost": 20, "detachment": "skyshroud-spearhead",
		"allowed_slugs": ["lokhust-destroyers", "lokhust-heavy-destroyers", "lokhust-lord"],
		"description": "DESTROYER CULT MOUNTED unit only. This unit’s ranged attacks have [ASSAULT].",
	},
	# The Phaeron's Armoury (000001193)
	"relocational-optimiser": {
		"id": "000010891002", "name": "Relocational Optimiser", "cost": 25, "detachment": "phaerons-armoury",
		"allowed_slugs": ["catacomb-command-barge", "chronomancer", "geomancer", "hexmark-destroyer", "lokhust-lord", "overlord", "overlord-with-translocation-shroud", "plasmancer", "psychomancer", "royal-warden", "skorpekh-lord", "technomancer", "transcendent-ctan"],
		"description": "NECRONS model only. When this unit is selected to shoot, if this unit was set up using a Monolith’s Eternity Gate ability this turn, this unit’s ranged attacks have: [LETHAL HITS]. Or: [SUSTAINED HITS 1].",
	},
	"mortality-shroud-aura": {
		"id": "000010891003", "name": "Mortality Shroud (Aura)", "cost": 10, "detachment": "phaerons-armoury",
		"allowed_slugs": ["obelisk"],
		"description": "OBELISK unit only. In your opponent’s Battle-shock step, if an enemy unit within 8\" of this unit is below starting strength , that enemy unit makes a battle-shock roll.",
	},}

const STRATAGEMS := {
	# Awakened Dynasty (000000756)
	"protocol-of-the-conquering-tyrant": {"id": "000008371006", "name": "PROTOCOL OF THE CONQUERING TYRANT", "cost": 1, "turn": "your", "phase": "shooting", "detachment": "awakened-dynasty", "description": "WHEN: Your Shooting phase. TARGET: One NECRONS unit from your army that has not been selected to shoot this phase. EFFECT: Until the end of the phase, each time a model in your unit makes an attack that targets a unit within half range, re-roll a Hit roll of 1. If a NECRONS CHARACTER is leading your unit, until the end of the phase, you can re-roll the Hit roll for that attack instead."},
	"protocol-of-the-hungry-void": {"id": "000008371004", "name": "PROTOCOL OF THE HUNGRY VOID", "cost": 1, "turn": "either", "phase": "fight", "detachment": "awakened-dynasty", "description": "WHEN: Fight phase. TARGET: One NECRONS unit from your army that has not been selected to fight this phase. EFFECT: Until the end of the phase, add 1 to the Strength characteristic of melee weapons equipped by models in your unit. In addition, If a Necrons Character is leading your unit, until the end of the phase, improve the Armour Penetration characteristic of melee weapons equipped by models in your unit by 1. (this is not cumulative with any other modifiers that improve Armour Penetration]."},
	"protocol-of-the-eternal-revenant": {"id": "000008371002", "name": "PROTOCOL OF THE ETERNAL REVENANT", "cost": 1, "turn": "either", "phase": "any", "detachment": "awakened-dynasty", "description": "WHEN: Any phase. TARGET: One NECRONS INFANTRY CHARACTER model from your army that was just destroyed. You can use this Stratagem on that model even though it was just destroyed. EFFECT: At the end of the phase, set up the destroyed model on the battlefield, unengaged and as close as possible to where it was destroyed. That model is not part of an attached unit and its unit has a starting strength of 1. That model has half of its starting number of wounds remaining. RESTRICTION: Each model can only be targeted with this Stratagem once per battle."},
	"protocol-of-the-vengeful-stars": {"id": "000008371007", "name": "PROTOCOL OF THE VENGEFUL STARS", "cost": 2, "turn": "opponent", "phase": "shooting", "detachment": "awakened-dynasty", "description": "WHEN: Your opponent’s Shooting phase, just after an enemy unit destroys a NECRONS unit from your army. TARGET: One NECRONS CHARACTER unit from your army that was within 6\" of that NECRONS unit when it was destroyed. EFFECT: After the attacking unit has resolved its attacks, your unit can shoot as if it were your Shooting phase, but it must target only that enemy unit when doing so, and can only do so if that enemy unit is an eligible target."},
	"protocol-of-the-sudden-storm": {"id": "000008371005", "name": "PROTOCOL OF THE SUDDEN STORM", "cost": 1, "turn": "your", "phase": "movement", "detachment": "awakened-dynasty", "description": "WHEN: Your Movement phase. TARGET: One NECRONS unit from your army. EFFECT: Until the end of the turn, ranged weapons equipped by models in your unit have the [ASSAULT] ability. In addition, if a Necrons Character is leading your unit, until the end of the phase, you can re-roll Advance rolls made for your unit."},
	"protocol-of-the-undying-legions": {"id": "000008371003", "name": "PROTOCOL OF THE UNDYING LEGIONS", "cost": 1, "turn": "either", "phase": "shooting_or_fight", "detachment": "awakened-dynasty", "description": "WHEN: Your opponent’s Shooting phase or the Fight phase, just after an enemy unit has resolved its attacks. TARGET: One NECRONS unit from your army that had one or more of its models destroyed as a result of the attacking unit’s attacks. EFFECT: Your unit activates its Reanimation Protocols and reanimates D3 wounds (or D3+1 wounds if a NECRONS CHARACTER is leading your unit]."},
	# Annihilation Legion (000000815)
	"masks-of-death": {"id": "000008405002", "name": "MASKS OF DEATH", "cost": 1, "turn": "either", "phase": "shooting_or_fight", "detachment": "annihilation-legion", "description": "WHEN: Your opponent’s Shooting phase or the Fight phase, just after an enemy unit has selected its targets. TARGET: One DESTROYER CULT or FLAYED ONES unit from your army that was selected as the target of one or more of the attacking unit’s attacks. EFFECT: Until the end of the phase, each time an attack targets your unit, subtract 1 from the Hit roll."},
	"insanity-s-ire": {"id": "000008405007", "name": "INSANITY’S IRE", "cost": 1, "turn": "opponent", "phase": "shooting", "detachment": "annihilation-legion", "description": "WHEN: Your opponent’s Shooting phase, when an enemy unit that targeted a friendly unengaged DESTROYER CULT/FLAYED ONES unit this phase has shot. TARGET: That DESTROYER CULT/FLAYED ONES unit. EFFECT: Your unit can make a surge move of up to D6\"."},
	"blood-fuelled-cruelty": {"id": "000008405006", "name": "BLOOD-FUELLED CRUELTY", "cost": 1, "turn": "opponent", "phase": "movement", "detachment": "annihilation-legion", "description": "WHEN: Your opponent’s Movement phase, just after an enemy unit ends a Fall Back move. TARGET: One DESTROYER CULT or FLAYED ONES unit from your army that started the phase within Engagement Range of that enemy unit. EFFECT: Roll one D6: on a 2-5, that enemy unit suffers D3 mortal wounds; on a 6, that enemy unit suffers 3 mortal wounds. Your unit can then make a Normal move, but must end that move as close as possible to that enemy unit."},
	"pitiless-hunters": {"id": "000008405005", "name": "PITILESS HUNTERS", "cost": 1, "turn": "either", "phase": "fight", "detachment": "annihilation-legion", "description": "WHEN: Fight phase. TARGET: One DESTROYER CULT or FLAYED ONES unit from your army that has not been selected to fight this phase. EFFECT: Until the end of the phase, each time a model in your unit makes a Pile-in or Consolidation move, it can move up to 6\" instead of up to 3\"."},
	"murderous-reanimation": {"id": "000008405004", "name": "MURDEROUS REANIMATION", "cost": 1, "turn": "either", "phase": "fight", "detachment": "annihilation-legion", "description": "WHEN: Fight phase. TARGET: One DESTROYER CULT or FLAYED ONES unit from your army that has just destroyed an enemy unit, or just caused an enemy unit that was not Below Half-strength to become Below Half-strength. EFFECT: Your unit’s Reanimation Protocols activate."},
	"the-spoor-of-frailty": {"id": "000008405003", "name": "THE SPOOR OF FRAILTY", "cost": 1, "turn": "either", "phase": "shooting_or_fight", "detachment": "annihilation-legion", "description": "WHEN: Your Shooting phase or the Fight phase. TARGET: One DESTROYER CULT or FLAYED ONES unit from your army that has not been selected to shoot or fight this phase. EFFECT: Until the end of the phase, each time a model from your unit makes an attack that targets a unit below Starting Strength, add 1 to the Hit roll. If the target is Below Half-strength, add 1 to the Wound roll as well."},
	# Canoptek Court (000000816)
	"curse-of-the-cryptek": {"id": "000008547002", "name": "CURSE OF THE CRYPTEK", "cost": 1, "turn": "either", "phase": "shooting_or_fight", "detachment": "canoptek-court", "description": "WHEN: Your opponent’s Shooting phase or the Fight phase, just after an enemy unit has shot or fought. TARGET: One CRYPTEK model from your army that was destroyed by one of the attacking unit’s attacks. You can use this Stratagem on that model even though it was just destroyed. EFFECT: Until the end of the battle, each time a friendly CANOPTEK model makes an attack that targets the attacking unit, add 1 to the Hit roll and add 1 to the Wound roll."},
	"cynosure-of-eradication": {"id": "000008547003", "name": "CYNOSURE OF ERADICATION", "cost": 2, "turn": "either", "phase": "shooting_or_fight", "detachment": "canoptek-court", "description": "WHEN: The start of your Shooting phase or the start of the Fight phase. TARGET: One CRYPTEK or CANOPTEK unit from your army that is wholly within your army’s Power Matrix. EFFECT: Until the end of the phase, weapons equipped by CRYPTEK or CANOPTEK models in your unit have the [DEVASTATING WOUNDS] ability."},
	"solar-pulse": {"id": "000008547004", "name": "SOLAR PULSE", "cost": 1, "turn": "your", "phase": "shooting", "detachment": "canoptek-court", "description": "WHEN: Start of your Shooting phase. TARGET: One CRYPTEK model from your army. EFFECT: Select one objective marker within 18\" of your CRYPTEK model. Until the end of the phase, weapons equipped by friendly NECRONS models have the [IGNORES COVER] ability while targeting units within range of that objective marker."},
	"suboptimal-facade": {"id": "000008547007", "name": "SUBOPTIMAL FACADE", "cost": 1, "turn": "opponent", "phase": "charge", "detachment": "canoptek-court", "description": "WHEN: Your opponent’s Charge phase, just after an enemy unit has declared a charge. TARGET: One CANOPTEK unit from your army that was selected as a target of that charge and is wholly within your army’s Power Matrix. EFFECT: Your unit’s Reanimation Protocols activate."},
	"countertemporal-shift": {"id": "000008547006", "name": "COUNTERTEMPORAL SHIFT", "cost": 1, "turn": "opponent", "phase": "shooting", "detachment": "canoptek-court", "description": "WHEN: Your opponent’s Shooting phase, just after an enemy unit has selected its targets. TARGET: One CANOPTEK unit from your army that was selected as the target of one or more of the attacking unit’s attacks. EFFECT: Until the end of the phase, your unit can only be selected as the target of a ranged attack if the attacking model is within 18\"."},
	"reactive-subroutines": {"id": "000008547005", "name": "REACTIVE SUBROUTINES", "cost": 1, "turn": "opponent", "phase": "movement", "detachment": "canoptek-court", "description": "WHEN: Your opponent’s Movement phase, just after an enemy unit ends a Normal, Advance or Fall Back move. TARGET: One CANOPTEK unit from your army that is within 8\" of that enemy unit. EFFECT: Your unit can make a Normal move of up to 6\"."},
	# Obeisance Phalanx (000000817)
	"nanoassembly-protocols": {"id": "000008551004", "name": "NANOASSEMBLY PROTOCOLS", "cost": 1, "turn": "either", "phase": "shooting_or_fight", "detachment": "obeisance-phalanx", "description": "WHEN: Your opponent’s Shooting phase or the Fight phase, just after an enemy unit has selected its targets. TARGET: One NECRONS VEHICLE unit from your army that was selected as the target of one or more of the attacking unit’s attacks. EFFECT: Until the end of the phase, each time an attack is allocated to a model in your unit, subtract 1 from the Damage characteristic of that attack."},
	"suffer-no-rival": {"id": "000008551006", "name": "SUFFER NO RIVAL", "cost": 1, "turn": "either", "phase": "fight", "detachment": "obeisance-phalanx", "description": "WHEN: Fight phase. TARGET: One LYCHGUARD or TRIARCH unit from your army that has not been selected to fight this phase. EFFECT: Until the end of the phase, melee weapons equipped by models in your unit have the [PRECISION] ability."},
	"enslaved-artifice": {"id": "000008551003", "name": "ENSLAVED ARTIFICE", "cost": 1, "turn": "either", "phase": "shooting_or_fight", "detachment": "obeisance-phalanx", "description": "WHEN: Your Shooting phase or the Fight phase. TARGET: One NECRONS unit from your army (excluding TITANIC units) that has not been selected to shoot or fight this phase. EFFECT: Until the end of the phase, each time a model in your unit makes an attack, an unmodified Hit roll of 5+ scores a Critical Hit."},
	"sentinels-of-eternity": {"id": "000008551005", "name": "SENTINELS OF ETERNITY", "cost": 1, "turn": "either", "phase": "fight", "detachment": "obeisance-phalanx", "description": "WHEN: Fight phase, just after an enemy unit has selected its targets. TARGET: One LYCHGUARD or TRIARCH PRAETORIANS unit from your army that was selected as the target of one or more of the attacking unit’s attacks. EFFECT: Until the end of the phase, each time a model in your unit is destroyed, if that model has not fought this phase, roll one D6: on a 4+, do not remove it from play. The destroyed model can fight after the attacking model’s unit has finished making attacks, and is then removed from play."},
	"your-time-is-nigh": {"id": "000008551002", "name": "YOUR TIME IS NIGH", "cost": 1, "turn": "either", "phase": "any", "detachment": "obeisance-phalanx", "description": "WHEN: Any phase, just after your opponent’s WARLORD is destroyed. TARGET: Your NECRONS WARLORD . EFFECT: Until the end of the battle, each time an enemy unit takes a Battle-shock or Leadership test, subtract 1 from the result."},
	"territorial-obsession": {"id": "000008551007", "name": "TERRITORIAL OBSESSION", "cost": 1, "turn": "your", "phase": "command", "detachment": "obeisance-phalanx", "description": "WHEN: Your Command phase. TARGET: One Lychguard or Triarch unit from your army. EFFECT: Until the start of your next Command phase, add 1 to the Objective Control characteristic of models in your unit. If your unit has the VEHICLE keyword, add 3 to the Objective Control characteristic instead."},
	# Hypercrypt Legion (000000818)
	"hyperphasic-recall": {"id": "000008555002", "name": "HYPERPHASIC RECALL", "cost": 2, "turn": "either", "phase": "shooting_or_fight", "detachment": "hypercrypt-legion", "description": "WHEN: Your opponent’s Shooting phase or the Fight phase, just after an enemy unit has shot or fought. TARGET: One NECRONS INFANTRY unit from your army that had one or more of its models destroyed as a result of the attacking unit’s attacks and one friendly MONOLITH model. EFFECT: Remove your INFANTRY unit from the battlefield and then set it back up anywhere on the battlefield that is wholly within 6\" of your MONOLITH model and not within Engagement Range of one or more enemy units."},
	"reanimation-crypts": {"id": "000008555004", "name": "REANIMATION CRYPTS", "cost": 1, "turn": "your", "phase": "command", "detachment": "hypercrypt-legion", "description": "WHEN: Your Command phase. TARGET: Your NECRONS WARLORD . EFFECT: For each of your NECRONS units in Reserves, that Reserves unit’s Reanimation Protocols activate."},
	"cosmic-precision": {"id": "000008555005", "name": "COSMIC PRECISION", "cost": 1, "turn": "your", "phase": "movement", "detachment": "hypercrypt-legion", "description": "WHEN: Your Movement phase. TARGET: One NECRONS unit from your army (excluding MONSTER units) that is arriving using an ingress move this phase. EFFECT: Your unit can be set up anywhere on the battlefield that is more than 6\" horizontally away from all enemy models. RESTRICTIONS: A unit targeted with this Stratagem is not eligible to declare a charge in the same turn."},
	"dimensional-corridor": {"id": "000008555006", "name": "DIMENSIONAL CORRIDOR", "cost": 2, "turn": "your", "phase": "charge", "detachment": "hypercrypt-legion", "description": "WHEN: Your Charge phase. TARGET: One NECRONS unit from your army that was set up on the battlefield this turn using the Eternity Gate ability of a MONOLITH model that started the turn on the battlefield. EFFECT: Your unit is eligible to charge this phase."},
	"entropic-damping": {"id": "000008555007", "name": "ENTROPIC DAMPING", "cost": 1, "turn": "opponent", "phase": "shooting", "detachment": "hypercrypt-legion", "description": "WHEN: Your opponent’s Shooting phase, just after an enemy unit has selected its targets. TARGET: One TITANIC model from your army that was selected as the target of one or more of the attacking unit’s attacks and is within 18\" of the attacking unit. EFFECT: Until the end of the phase, weapons equipped by models in the attacking unit have the [HAZARDOUS] ability."},
	"quantum-deflection": {"id": "000008555003", "name": "QUANTUM DEFLECTION", "cost": 1, "turn": "either", "phase": "shooting_or_fight", "detachment": "hypercrypt-legion", "description": "WHEN: Your opponent’s Shooting phase or the Fight phase, just after an enemy unit has selected its targets. TARGET: One NECRONS VEHICLE unit from your army that was selected as the target of one or more of the attacking unit’s attacks. EFFECT: Until the end of the phase, models in your unit have a 4+ invulnerable save."},
	# Starshatter Arsenal (000000985)
	"unyielding-forms": {"id": "000009750003", "name": "UNYIELDING FORMS", "cost": 2, "turn": "either", "phase": "shooting_or_fight", "detachment": "starshatter-arsenal", "description": "WHEN: Your opponent’s Shooting phase or the Fight phase, just after an enemy unit has selected its targets. TARGET: One Necrons Vehicle or Necrons Mounted unit (excluding Titanic units) from your army that was selected as the target of one or more of the attacking unit’s attacks. EFFECT: Until the end of the phase, each time an attack targets a model in your unit, if the Strength characteristic of that attack is greater than the Toughness characteristic of that unit, subtract 1 from the Wound roll."},
	"merciless-reclamation": {"id": "000009750002", "name": "MERCILESS RECLAMATION", "cost": 2, "turn": "either", "phase": "shooting_or_fight", "detachment": "starshatter-arsenal", "description": "WHEN: Your Shooting phase or the Fight phase. TARGET: One NECRONS unit (excluding Monster and Titanic units) from your army that has not been selected to shoot or fight this phase. EFFECT: Until the end of the phase, each time a model in your unit makes an attack, if the target of that attack is within range of one or more objective markers, add 1 to the Wound roll."},
	"dimensional-tunnel": {"id": "000009750005", "name": "DIMENSIONAL TUNNEL", "cost": 1, "turn": "your", "phase": "movement", "detachment": "starshatter-arsenal", "description": "WHEN: Your Movement phase. TARGET: One Necrons Vehicle or Necrons Mounted unit (excluding Titanic units) from your army. EFFECT: Until the end of the phase, models in your unit can move horizontally through models and terrain features."},
	"chronoshift": {"id": "000009750004", "name": "CHRONOSHIFT", "cost": 1, "turn": "your", "phase": "movement", "detachment": "starshatter-arsenal", "description": "WHEN: Your Movement phase. TARGET: One Necrons Vehicle or Necrons Mounted unit (excluding Titanic units) from your army that has not been selected to move this phase. EFFECT: Until the end of the phase, if your unit Advances, do not make an Advance roll for it. Instead, until the end of the phase, add 6\" to the Move characteristic of models in your unit."},
	"reactive-reposition": {"id": "000009750007", "name": "REACTIVE REPOSITION", "cost": 1, "turn": "opponent", "phase": "shooting", "detachment": "starshatter-arsenal", "description": "WHEN: Your opponent’s Shooting phase, just after an enemy unit has shot. TARGET: One NECRONS unit from your army (excluding Monster and Titanic units) that was the target of one or more of the attacking unit’s attacks. EFFECT: Your unit can make a Normal move of up to D6\"."},
	"endless-servitude": {"id": "000009750006", "name": "ENDLESS SERVITUDE", "cost": 1, "turn": "your", "phase": "fight", "detachment": "starshatter-arsenal", "description": "WHEN: End of your Fight phase. TARGET: One NECRONS unit (excluding Monster and Titanic units) from your army that is within range of one or more objective markers you control. EFFECT: Your unit’s Reanimation Protocols activate."},
	# Cryptek Conclave (000001127)
	"molecular-targeting": {"id": "000010665002", "name": "MOLECULAR TARGETING", "cost": 1, "turn": "either", "phase": "shooting_or_fight", "detachment": "cryptek-conclave", "description": "WHEN: Your Shooting phase or the Fight phase. TARGET: One NECRONS unit from your army that has not been selected to shoot or fight this phase. EFFECT: Until the end of the phase, each time a model in your unit makes an attack, you can ignore any or all modifiers to the following: that attack’s Ballistic Skill or Weapon Skill characteristic; the Hit roll. If your unit has the Cryptek keyword, you can also ignore any or all modifiers to the Wound roll."},
	"untapped-power": {"id": "000010665006", "name": "UNTAPPED POWER", "cost": 1, "turn": "your", "phase": "shooting", "detachment": "cryptek-conclave", "description": "WHEN: Your Shooting phase. TARGET: One Cryptek unit from your army that has not been selected to shoot this phase. EFFECT: Until the end of the phase, each time your unit is selected to shoot, when selecting an ability for the Technosorcerous Augmentations Detachment Rule, you can select one additional ability from those available."},
	"synergistic-empowerment": {"id": "000010665005", "name": "SYNERGISTIC EMPOWERMENT", "cost": 1, "turn": "your", "phase": "shooting", "detachment": "cryptek-conclave", "description": "WHEN: Start of your Shooting phase. TARGET: One Cryptek unit from your army. EFFECT: Select one friendly NECRONS model (excluding Monsters and Vehicles) within 12\" of a CRYPTEK model in your unit. Until the end of the phase, that friendly NECRONS model has the CRYPTEK keyword."},
	"potentiality-syphon": {"id": "000010665007", "name": "POTENTIALITY SYPHON", "cost": 1, "turn": "opponent", "phase": "command", "detachment": "cryptek-conclave", "description": "WHEN: Your opponent’s Command phase. TARGET: One NECRONS unit from your army within range of one or more objective markers. EFFECT: Your unit’s Reanimation Protocols activate. If it is a Cryptek unit, it reanimates an additional 1 wound."},
	"microscarab-swarm": {"id": "000010665003", "name": "MICROSCARAB SWARM", "cost": 1, "turn": "either", "phase": "shooting_or_fight", "detachment": "cryptek-conclave", "description": "WHEN: Your opponent’s Shooting phase or the Fight phase, just after an enemy unit has selected its targets. TARGET: One Cryptek Infantry unit from your army that was selected as the target of one or more of the attacking unit’s attacks. EFFECT: If your unit has the Necron Warriors keyword, until the end of the phase, models in your unit have a 5+ invulnerable save. If your unit has the Immortals keyword, until the end of the phase, models in your unit have a 4+ invulnerable save."},
	"animus-curse": {"id": "000010665004", "name": "ANIMUS CURSE", "cost": 1, "turn": "either", "phase": "shooting_or_fight", "detachment": "cryptek-conclave", "description": "WHEN: Your opponent’s Shooting phase or the Fight phase, just after an enemy unit has shot or fought. TARGET: One Cryptek model from your army that was destroyed by one of the attacking unit’s attacks. You can use this Stratagem on that model even though it was just destroyed. EFFECT: Until the end of the battle, each time a friendly NECRONS model makes an attack that targets the attacking unit, you can re-roll the Hit roll."},
	# Cursed Legion (000001128)
	"spreading-madness": {"id": "000010669006", "name": "SPREADING MADNESS", "cost": 1, "turn": "your", "phase": "charge", "detachment": "cursed-legion", "description": "WHEN: Your Charge phase. TARGET: One NECRONS unit (excluding Monsters and Vehicles) from your army that has not declared a charge this phase. EFFECT: Until the end of the phase, each time your unit declares a charge, if one or more targets of that charge are within Engagement Range of one or more friendly units, add 2 to the Charge roll."},
	"methodical-murder": {"id": "000010669002", "name": "METHODICAL MURDER", "cost": 1, "turn": "either", "phase": "shooting_or_fight", "detachment": "cursed-legion", "description": "WHEN: Your Shooting phase or the Fight phase. TARGET: One NECRONS unit (excluding Monsters and Vehicles) from your army that has not been selected to shoot or fight this phase. EFFECT: Until the end of the phase, weapons equipped by models in your unit have the [SUSTAINED HITS 1] ability."},
	"image-of-death": {"id": "000010669003", "name": "IMAGE OF DEATH", "cost": 1, "turn": "either", "phase": "shooting_or_fight", "detachment": "cursed-legion", "description": "WHEN: Your opponent’s Shooting phase or the Fight phase, just after an enemy unit has selected its targets. TARGET: One Destroyer Cult unit from your army that was selected as the target of one or more of the attacking unit’s attacks. EFFECT: Until the end of the phase, each time an attack targets your unit, subtract 1 from the Hit roll."},
	"unnatural-aggression": {"id": "000010669007", "name": "UNNATURAL AGGRESSION", "cost": 2, "turn": "opponent", "phase": "charge", "detachment": "cursed-legion", "description": "WHEN: End of your opponent’s Charge phase. TARGET: One NECRONS unit (excluding Monsters and Vehicles) from your army that is within 6\" of one or more enemy units and would be eligible to declare a charge against one or more of those enemy units if it were your Charge phase. EFFECT: Your unit now declares a charge that only targets one or more of those enemy units, and you resolve that charge."},
	"driven-to-butchery": {"id": "000010669005", "name": "DRIVEN TO BUTCHERY", "cost": 1, "turn": "your", "phase": "shooting_or_charge", "detachment": "cursed-legion", "description": "WHEN: Your Shooting phase or your Charge phase. TARGET: One Destroyer Cult unit from your army. EFFECT: Until the end of the turn, your unit is eligible to shoot and declare a charge in a turn in which it Advanced. RESTRICTIONS: You can only use this Stratagem once per turn."},
	"mortis-protocols": {"id": "000010669004", "name": "MORTIS PROTOCOLS", "cost": 1, "turn": "either", "phase": "shooting_or_fight", "detachment": "cursed-legion", "description": "WHEN: Your Shooting phase or the Fight phase, just after the first time a Destroyer Cult unit from your army destroys an enemy unit this turn. TARGET: One friendly NECRONS unit (excluding Monsters and Vehicles) within 9\" of that DESTROYER CULT unit. EFFECT: The friendly unit’s Reanimation Protocols activate."},
	# Pantheon of Woe (000001129)
	"chronodistortion": {"id": "000010673006", "name": "CHRONODISTORTION", "cost": 1, "turn": "either", "phase": "fight", "detachment": "pantheon-of-woe", "description": "WHEN: Fight phase, just after an enemy unit has selected its targets. TARGET: One NECRONS unit from your army that was selected as the target of one or more of the attacking unit’s attacks. EFFECT: Until the end of the phase, each time a model in your unit is destroyed, if that model has not fought this phase, roll one D6, adding 1 if the attacking unit is unravelling: on a 4+, do not remove the destroyed model from play; it can fight after the attacking unit has finished making its attacks, and is then removed from play."},
	"entrophasic-aura-targeting": {"id": "000010673005", "name": "ENTROPHASIC AURA TARGETING", "cost": 1, "turn": "either", "phase": "shooting_or_fight", "detachment": "pantheon-of-woe", "description": "WHEN: Your Shooting phase or the Fight phase. TARGET: One NECRONS unit (excluding Monsters) from your army that has not been selected to shoot or fight this phase. EFFECT: Until the end of the phase, each time a model in your unit makes an attack that targets an enemy unit, re-roll a Hit roll of 1. If the target of that attack is unravelling, re-roll a Wound roll of 1 as well."},
	"mass-transmogrification": {"id": "000010673004", "name": "MASS TRANSMOGRIFICATION", "cost": 1, "turn": "either", "phase": "shooting_or_fight", "detachment": "pantheon-of-woe", "description": "WHEN: Your Shooting phase or the Fight phase, just after a Necrons Monster unit from your army destroys an enemy unit. TARGET: One friendly NECRONS unit (excluding Monsters) within 6\" of that MONSTER unit. EFFECT: If that enemy unit was unravelling at the start of the phase, your friendly unit’s Reanimation Protocols activate. RESTRICTIONS: You can only use this Stratagem once per turn."},
	"disharmonisation-cascade": {"id": "000010673002", "name": "DISHARMONISATION CASCADE", "cost": 1, "turn": "either", "phase": "any", "detachment": "pantheon-of-woe", "description": "WHEN: Any phase, just after a Necrons Monster model from your army is destroyed, before making its Deadly Demise roll. TARGET: That NECRONS MONSTER model. You can use this Stratagem on that model even though it was just destroyed. EFFECT: Until the end of the phase, your model’s Deadly Demise ability inflicts mortal wounds on a D6 roll of 3+ instead of on a 6."},
	"molecular-erosion": {"id": "000010673003", "name": "MOLECULAR EROSION", "cost": 1, "turn": "either", "phase": "command", "detachment": "pantheon-of-woe", "description": "WHEN: Command phase. TARGET: One Necrons Monster unit from your army. EFFECT: Select one unravelling enemy unit visible to your unit. That enemy unit must take a Battle-shock test. When doing so, subtract 1 from the result. If that test is failed, that enemy unit suffers D3+1 mortal wounds. RESTRICTIONS: You can only use this Stratagem once per battle round."},
	"phase-melding": {"id": "000010673007", "name": "PHASE MELDING", "cost": 1, "turn": "opponent", "phase": "movement", "detachment": "pantheon-of-woe", "description": "WHEN: Your opponent’s Movement phase, when an unravelling enemy unit is selected to Fall Back. TARGET: One NECRONS unit from your army that is within Engagement Range of that enemy unit. EFFECT: When that enemy unit Falls Back, all models in that enemy unit must take a Desperate Escape test. When doing so, if that enemy unit is Battle-shocked, subtract 1 from each of those tests."},
	# Hand of the Dynasty (000001191)
	"dominance-protocols": {"id": "000010884002", "name": "DOMINANCE PROTOCOLS", "cost": 1, "turn": "either", "phase": "command", "detachment": "hand-of-the-dynasty", "description": "WHEN: Command phase. TARGET: One friendly IMMORTALS unit. EFFECT: Your unit has +1 OC until the end of the turn."},
	"will-of-the-conqueror": {"id": "000010884003", "name": "WILL OF THE CONQUEROR", "cost": 1, "turn": "your", "phase": "movement", "detachment": "hand-of-the-dynasty", "description": "WHEN: End of your Movement phase. TARGET: One friendly IMMORTALS/NECRON WARRIORS unit. EFFECT: Select one objective your unit is controlling. That objective is secured ."},
	"nanosaturation": {"id": "000010884004", "name": "NANOSATURATION", "cost": 1, "turn": "opponent", "phase": "shooting", "detachment": "hand-of-the-dynasty", "description": "WHEN: Your opponent’s Shooting phase, when an enemy unit that targeted a friendly IMMORTALS/NECRON WARRIORS unit has shot. TARGET: That IMMORTALS/NECRON WARRIORS unit. EFFECT: Your unit shoots using snap shooting , but while doing so your unit can only target that enemy unit."},
	# Skyshroud Spearhead (000001192)
	"evasive-protocols": {"id": "000010888004", "name": "EVASIVE PROTOCOLS", "cost": 1, "turn": "opponent", "phase": "shooting", "detachment": "skyshroud-spearhead", "description": "WHEN: Your opponent’s Shooting phase, when an enemy unit targets a friendly NECRONS MOUNTED unit. TARGET: That NECRONS MOUNTED unit. EFFECT: Ranged attacks that target your unit with a S greater than your unit’s T have -1 to wound rolls."},
	"swift-as-death": {"id": "000010888003", "name": "SWIFT AS DEATH", "cost": 1, "turn": "opponent", "phase": "movement", "detachment": "skyshroud-spearhead", "description": "WHEN: Your opponent’s Movement phase, when an enemy unit ends a move within 8\" of a friendly unengaged NECRONS MOUNTED unit. TARGET: That NECRONS MOUNTED unit. EFFECT: Your unit can make a normal move of up to D3+3\"."},
	"omnilocked-strafing": {"id": "000010888002", "name": "OMNILOCKED STRAFING", "cost": 1, "turn": "your", "phase": "movement", "detachment": "skyshroud-spearhead", "description": "WHEN: Your Movement phase, when a friendly NECRONS MOUNTED unit is selected to make a fall-back move. TARGET: That NECRONS MOUNTED unit. EFFECT: That move does not prevent your unit from being eligible to shoot."},
	# The Phaeron's Armoury (000001193)
	"particle-pulse": {"id": "000010892003", "name": "PARTICLE PULSE", "cost": 1, "turn": "your", "phase": "shooting", "detachment": "phaerons-armoury", "description": "WHEN: Start of your Shooting phase. TARGET: One friendly NECRONS TITANIC FLY unit. EFFECT: Select one visible enemy unit within 12\" of your unit. That enemy unit has +3\" detection range."},
	"cosmic-storm": {"id": "000010892004", "name": "COSMIC STORM", "cost": 1, "turn": "your", "phase": "shooting", "detachment": "phaerons-armoury", "description": "WHEN: Your Shooting phase, when a friendly OBELISK/TESSERACT VAULT unit is selected to shoot. TARGET: That OBELISK/TESSERACT VAULT unit. EFFECT: Your unit’s Tesla Sphere weapons have +1 AP ."},
	"subsurface-quantumweave": {"id": "000010892002", "name": "SUBSURFACE QUANTUMWEAVE", "cost": 1, "turn": "either", "phase": "shooting_or_fight", "detachment": "phaerons-armoury", "description": "WHEN: Your opponent’s Shooting phase or the Fight phase, when an enemy unit targets a friendly NECRONS TITANIC FLY unit. TARGET: That NECRONS TITANIC FLY unit. EFFECT: Attacks that target your unit have -1 AP until that enemy unit has attacked."},}

static func is_necron_model(unit: Dictionary) -> bool:
	var def_id := str(unit.get("definition_id", ""))
	if def_id.begins_with("40kdc:11e:necrons:"):
		return true
	for kw: Variant in unit.get("keywords", []):
		if str(kw).strip_edges().to_upper() == "NECRONS":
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
		if is_necron_model(unit):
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

static func _ensure_subdict(parent: Dictionary, key: String) -> Dictionary:
	var val: Variant = parent.get(key)
	if not val is Dictionary:
		parent[key] = {}
	return parent[key]

static func _ensure_state(state: Dictionary) -> Dictionary:
	var raw: Variant = state.get("necron_rules")
	var nr_state: Dictionary = raw if raw is Dictionary else {}
	if not nr_state.has("implementation"):
		nr_state["implementation"] = ID
	for key: String in ["detachments", "buffs", "worthy_foe", "technosorcerous", "cold_fervour", "distortion", "hyperphasing"]:
		_ensure_subdict(nr_state, key)
	if not (nr_state.get("owners") is Array):
		nr_state["owners"] = []
	if not (nr_state.get("stratagem_uses") is Array):
		nr_state["stratagem_uses"] = []
	if not (nr_state.get("events") is Array):
		nr_state["events"] = []
	state["necron_rules"] = nr_state
	return nr_state

static func _record_event(state: Dictionary, message: String) -> void:
	var nr_state := _ensure_state(state)
	nr_state.events.append(message)

static func enable(state: Dictionary, detachments_by_owner: Dictionary = {}) -> Dictionary:
	if state.has("error"):
		return state
	var nr_state := _ensure_state(state)
	var owners: Array[int] = []
	for existing: Variant in nr_state.get("owners", []):
		if int(existing) not in owners:
			owners.append(int(existing))
	for player in [1, 2]:
		if detachments_by_owner.has(player) or detachments_by_owner.has(str(player)) or is_faction_player(state, player):
			if player not in owners:
				owners.append(player)
			var requested: Variant = detachments_by_owner.get(player, detachments_by_owner.get(str(player), nr_state.detachments.get(player, DETACHMENT_ID)))
			var req_ids: Array[String] = DetachmentStateScript.normalize_ids(requested)
			var chosen: String = req_ids[0] if not req_ids.is_empty() else str(requested)
			if chosen.is_empty() or not DETACHMENTS.has(chosen):
				chosen = DETACHMENT_ID
			if req_ids.size() > 1:
				DetachmentStateScript.register_owner_detachments(state, player, req_ids)
			nr_state.detachments[player] = chosen
			if not state.has("detachments") or not state.detachments is Dictionary:
				state.detachments = {}
			state.detachments[player] = chosen
			for det_id: String in DetachmentStateScript.owner_detachments(state, player, chosen):
				if det_id in SUPPORTED_DETACHMENT_CAPABILITIES and DETACHMENTS.has(det_id):
					Capabilities.admit(state, det_id, str(DETACHMENTS[det_id].get("source_id", ID)))
	owners.sort()
	nr_state["owners"] = owners
	return state

static func enabled(state: Dictionary) -> bool:
	var raw: Variant = state.get("necron_rules")
	return raw is Dictionary and str(raw.get("implementation", "")) == ID

static func player_enabled(state: Dictionary, player: int) -> bool:
	if not enabled(state):
		return false
	return player in state.necron_rules.get("owners", []) or is_faction_player(state, player)

static func detachment_for(state: Dictionary, player: int) -> String:
	if not enabled(state):
		return ""
	return str(state.necron_rules.get("detachments", {}).get(player, DETACHMENT_ID))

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

static func start_command(state: Dictionary) -> void:
	if not enabled(state):
		return
	var active := int(state.get("active", 1))
	state.necron_rules.worthy_foe.erase(active)

static func end_turn(state: Dictionary) -> void:
	if not enabled(state):
		return
	var nr_state := _ensure_state(state)
	var current_turn := int(state.get("turn", 0))
	for stratagem_id: Variant in nr_state.buffs.keys():
		var table: Dictionary = nr_state.buffs[stratagem_id]
		for squad: Variant in table.keys():
			var rec: Dictionary = table[squad]
			if int(rec.get("turn", -1)) < current_turn:
				table.erase(squad)
	for key: String in ["technosorcerous", "distortion", "cold_fervour"]:
		var table: Dictionary = nr_state[key]
		for squad: Variant in table.keys():
			if int(table[squad].get("turn", -1)) < current_turn:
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
	if "EPIC HERO" in upper and not bool(rec.get("epic_hero_allowed", false)):
		return false
	return true

static func enhancement_weapons(_enhancement_id: String) -> Array[Dictionary]:
	return []

static func granted_weapons(_state: Dictionary, _model: int) -> Array[Dictionary]:
	return []

# ---------------------------------------------------------------------------
# Detachment rule helpers
# ---------------------------------------------------------------------------

static func is_destroyer_cult(state: Dictionary, squad: int) -> bool:
	return _squad_has_keyword(state, squad, "DESTROYER CULT")

static func is_flayed_ones(state: Dictionary, squad: int) -> bool:
	return _squad_has_keyword(state, squad, "FLAYED ONES")

static func is_noble(state: Dictionary, squad: int) -> bool:
	return _squad_has_keyword(state, squad, "NOBLE")

static func is_lychguard_or_triarch(state: Dictionary, squad: int) -> bool:
	return _squad_has_keyword(state, squad, "LYCHGUARD") or _squad_has_keyword(state, squad, "TRIARCH")

static func is_monster(state: Dictionary, squad: int) -> bool:
	return _squad_has_keyword(state, squad, "MONSTER")

static func is_titanic_fly(state: Dictionary, squad: int) -> bool:
	return _squad_has_keyword(state, squad, "TITANIC") and _squad_has_keyword(state, squad, "FLY")

static func is_cryptek(state: Dictionary, squad: int) -> bool:
	return _squad_has_keyword(state, squad, "CRYPTEK")

static func grants_battleline(_detachment_id: String, _slug: String) -> bool:
	return false

static func grants_battleline_for_slug(detachment_id: String, slug: String) -> bool:
	return grants_battleline(detachment_id, slug)

static func unit_has_battleline(state: Dictionary, squad: int) -> bool:
	for model: int in _living_squad_models(state, squad):
		if _model_has_keyword(state.units[model], "BATTLELINE"):
			return true
	return false

static func _distance_to_squad(state: Dictionary, left: int, right: int) -> float:
	var best := INF
	for m1: int in _living_squad_models(state, left, true):
		for m2: int in _living_squad_models(state, right, true):
			best = minf(best, Geometry.edge(state.units[m1], state.units[m2]))
	return best

static func _near_any_objective(state: Dictionary, squad: int) -> bool:
	for objective: Dictionary in state.get("mission", {}).get("objectives", []):
		for model: int in _living_squad_models(state, squad, true):
			if Objectives.in_range(state.units[model], objective):
				return true
	return false

static func _target_squads(state: Dictionary, squad: int) -> Array[int]:
	var result: Array[int] = []
	var owner := _squad_owner(state, squad)
	for other: Variant in state.get("squads", {}):
		if int(other) == squad:
			continue
		if _squad_owner(state, int(other)) == owner:
			continue
		if _living_squad_models(state, int(other), true).is_empty():
			continue
		result.append(int(other))
	result.sort()
	return result

# ---------------------------------------------------------------------------
# Worthy Foes (Obeisance Phalanx)
# ---------------------------------------------------------------------------

static func select_worthy_foe(state: Dictionary, player: int, target_squad: int) -> Dictionary:
	if not player_enabled(state, player) or not has_detachment(state, player, "obeisance-phalanx"):
		return {"error": "Worthy Foes requires the Obeisance Phalanx detachment."}
	if not state.get("squads", {}).has(target_squad) or _squad_owner(state, target_squad) == player:
		return {"error": "Worthy Foes selects one enemy unit."}
	if _living_squad_models(state, target_squad, true).is_empty():
		return {"error": "Worthy Foes requires a living enemy unit on the battlefield."}
	var nr_state := _ensure_state(state)
	nr_state.worthy_foe[player] = {"target": target_squad, "turn": int(state.get("turn", 0))}
	return {"error": "", "target": target_squad}

static func worthy_foe(state: Dictionary, player: int) -> int:
	if not enabled(state):
		return -1
	var rec: Dictionary = state.necron_rules.get("worthy_foe", {}).get(player, {})
	if rec.is_empty():
		return -1
	if int(state.get("turn", 0)) - int(rec.get("turn", -1)) > 1:
		return -1
	return int(rec.get("target", -1))

# ---------------------------------------------------------------------------
# Hyperphasing (Hypercrypt Legion)
# ---------------------------------------------------------------------------

static func hyperphasing_limit(state: Dictionary, player: int) -> int:
	if not player_enabled(state, player) or not has_detachment(state, player, "hypercrypt-legion"):
		return 0
	var size := str(state.get("battle_size", "strike-force")).replace("_", "-")
	var limit := 1
	if size in ["strike-force", "onslaught"]:
		limit = 2
	if size == "onslaught":
		limit = 3
	for model: int in state.get("units", {}):
		var unit: Dictionary = state.units[model]
		if int(unit.get("owner", -1)) == player and int(unit.get("wounds", 0)) > 0 and _model_enhancement(unit) == "dimensional-overseer":
			limit += 1
			break
	return limit

static func record_hyperphasing_units(state: Dictionary, player: int, squads: Array) -> Dictionary:
	if not player_enabled(state, player) or not has_detachment(state, player, "hypercrypt-legion"):
		return {"error": "Hyperphasing requires the Hypercrypt Legion detachment."}
	var limit := hyperphasing_limit(state, player)
	if squads.size() > limit:
		return {"error": "Hyperphasing allows at most %d units." % limit}
	var selected: Array[int] = []
	for raw: Variant in squads:
		var squad := int(raw)
		if not state.get("squads", {}).has(squad) or _squad_owner(state, squad) != player:
			return {"error": "Hyperphasing selects friendly Necrons units."}
		if _living_squad_models(state, squad, true).is_empty():
			return {"error": "Hyperphasing requires living units on the battlefield."}
		if _squad_in_engagement(state, squad):
			return {"error": "Hyperphasing excludes units within Engagement Range of enemy units."}
		selected.append(squad)
	for squad in selected:
		_place_squad_in_strategic_reserves(state, squad, "hyperphasing")
	var nr_state := _ensure_state(state)
	nr_state.hyperphasing[player] = {"turn": int(state.get("turn", 0)), "units": selected}
	return {"error": "", "units": selected, "limit": limit}

static func _squad_in_engagement(state: Dictionary, squad: int) -> bool:
	var owner := _squad_owner(state, squad)
	for model: int in _living_squad_models(state, squad, true):
		for other: Variant in state.get("squads", {}):
			if _squad_owner(state, int(other)) == owner:
				continue
			for enemy: int in _living_squad_models(state, int(other), true):
				if Geometry.edge(state.units[model], state.units[enemy]) <= 1.0 + Geometry.EPSILON:
					return true
	return false

static func _place_squad_in_strategic_reserves(state: Dictionary, squad: int, source_tag: String) -> void:
	state.squads[squad].in_reserves = true
	for model: int in _living_squad_models(state, squad, true):
		state.units[model].on_battlefield = false
		state.units[model].in_reserves = true
	if state.has("unit_abilities") and state.unit_abilities.has("reserves"):
		state.unit_abilities.reserves[squad] = {
			"cost": int(state.squads[squad].get("training_cost", 0)),
			"source": source_tag,
			"deep_strike": false,
		}

# ---------------------------------------------------------------------------
# Technosorcerous Augmentations (Cryptek Conclave)
# ---------------------------------------------------------------------------

const TECHNOSORCEROUS_ABILITIES := ["anti-infantry-3", "anti-mounted-4", "assault", "heavy", "ignores-cover"]

static func can_select_technosorcerous(state: Dictionary, squad: int) -> bool:
	if not state.get("squads", {}).has(squad):
		return false
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner) or not has_detachment(state, owner, "cryptek-conclave"):
		return false
	return is_cryptek(state, squad) and str(state.get("phase", "")) == "shooting"

static func technosorcerous_options(state: Dictionary, squad: int) -> Array[String]:
	var result: Array[String] = []
	for ability: String in TECHNOSORCEROUS_ABILITIES:
		result.append(ability)
	if _squad_has_enhancement(state, squad, "atomic-disintegrators"):
		result.append("anti-monster-5")
		result.append("anti-vehicle-5")
	return result

static func select_technosorcerous_augmentation(state: Dictionary, squad: int, ability: String) -> Dictionary:
	if not can_select_technosorcerous(state, squad):
		return {"error": "Technosorcerous Augmentations requires a Cryptek Conclave Cryptek unit in your Shooting phase."}
	if ability not in technosorcerous_options(state, squad):
		return {"error": "Unsupported Technosorcerous Augmentations ability: " + ability}
	var nr_state := _ensure_state(state)
	var rec: Dictionary = nr_state.technosorcerous.get(squad, {})
	var same_phase := not rec.is_empty() and str(rec.get("phase_key", "")) == _phase_key(state)
	var chosen: Array = rec.get("abilities", []) if same_phase else []
	var maximum := 2 if _buff_active(state, squad, "untapped-power") else 1
	if ability in chosen:
		return {"error": "That Technosorcerous Augmentations ability is already selected this phase."}
	if chosen.size() >= maximum:
		return {"error": "Technosorcerous Augmentations already has its maximum abilities this phase."}
	chosen.append(ability)
	nr_state.technosorcerous[squad] = {"turn": int(state.get("turn", 0)), "phase_key": _phase_key(state), "abilities": chosen}
	return {"error": "", "abilities": chosen}

static func technosorcerous_abilities(state: Dictionary, squad: int) -> Array:
	if not enabled(state):
		return []
	var rec: Dictionary = state.necron_rules.get("technosorcerous", {}).get(squad, {})
	if rec.is_empty() or str(rec.get("phase_key", "")) != _phase_key(state):
		return []
	return rec.get("abilities", [])

static func _apply_technosorcerous(profile: Dictionary, abilities: Array) -> void:
	var kw: Dictionary = profile.get("keywords", {})
	for ability: Variant in abilities:
		match str(ability):
			"anti-infantry-3":
				kw["anti-infantry"] = maxi(int(kw.get("anti-infantry", 0)), 3)
			"assault":
				kw["assault"] = true
			"heavy":
				kw["heavy"] = true
			"ignores-cover":
				kw["ignores-cover"] = true
			"anti-monster-5":
				kw["anti-monster"] = maxi(int(kw.get("anti-monster", 0)), 5)
			"anti-vehicle-5":
				kw["anti-vehicle"] = maxi(int(kw.get("anti-vehicle", 0)), 5)
	profile["keywords"] = kw

# ---------------------------------------------------------------------------
# Cold Fervour (Cursed Legion)
# ---------------------------------------------------------------------------

static func record_cold_fervour_trigger(state: Dictionary, player: int) -> void:
	var nr_state := _ensure_state(state)
	nr_state.cold_fervour[player] = {"turn": int(state.get("turn", 0))}

static func _cold_fervour_active(state: Dictionary, player: int) -> bool:
	if not enabled(state):
		return false
	var rec: Dictionary = state.necron_rules.get("cold_fervour", {}).get(player, {})
	return not rec.is_empty() and int(rec.get("turn", -1)) == int(state.get("turn", -2))

static func cold_fervour_strength_bonus(state: Dictionary, squad: int) -> int:
	if not state.get("squads", {}).has(squad):
		return 0
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner) or not has_detachment(state, owner, "cursed-legion"):
		return 0
	if is_destroyer_cult(state, squad):
		return 2
	if is_monster(state, squad) or _squad_has_keyword(state, squad, "TITANIC"):
		return 0
	return 2 if _cold_fervour_active(state, owner) else 0

# ---------------------------------------------------------------------------
# Cosmic Distortion (Pantheon of Woe)
# ---------------------------------------------------------------------------

static func distortion_range(state: Dictionary, monster_squad: int) -> float:
	if not enabled(state):
		return 0.0
	var rec: Dictionary = state.necron_rules.get("distortion", {}).get(monster_squad, {})
	if not rec.is_empty() and str(rec.get("phase_key", "")) == _phase_key(state):
		return 9.0
	return 6.0

static func is_unravelling(state: Dictionary, target_squad: int) -> bool:
	if not enabled(state) or not state.get("squads", {}).has(target_squad):
		return false
	var target_owner := _squad_owner(state, target_squad)
	for squad: Variant in state.get("squads", {}):
		var monster := int(squad)
		if _squad_owner(state, monster) == target_owner:
			continue
		if not player_enabled(state, _squad_owner(state, monster)) or not has_detachment(state, _squad_owner(state, monster), "pantheon-of-woe"):
			continue
		if not is_monster(state, monster) or _living_squad_models(state, monster, true).is_empty():
			continue
		var aura := distortion_range(state, monster)
		if _distance_to_squad(state, monster, target_squad) <= aura + Geometry.EPSILON:
			return true
	return false

static func activate_distortion_fields(state: Dictionary, player: int, monster_squad: int) -> Dictionary:
	if not player_enabled(state, player) or not has_detachment(state, player, "pantheon-of-woe"):
		return {"error": "Cosmic Distortion requires the Pantheon of Woe detachment."}
	if not is_monster(state, monster_squad) or _squad_owner(state, monster_squad) != player:
		return {"error": "Cosmic Distortion requires a friendly Necrons Monster unit."}
	var mortals := mini(3, _squad_total_wounds(state, monster_squad))
	_suffer_mortal_wounds(state, monster_squad, mortals)
	var nr_state := _ensure_state(state)
	nr_state.distortion[monster_squad] = {"turn": int(state.get("turn", 0)), "phase_key": _phase_key(state)}
	return {"error": "", "mortal_wounds": mortals, "range": 9.0}

static func _squad_total_wounds(state: Dictionary, squad: int) -> int:
	var total := 0
	for model: int in _living_squad_models(state, squad):
		total += int(state.units[model].get("wounds", 0))
	return total

static func _suffer_mortal_wounds(state: Dictionary, squad: int, amount: int) -> void:
	var remaining := amount
	for model: int in _living_squad_models(state, squad):
		if remaining <= 0:
			break
		var unit: Dictionary = state.units[model]
		var applied := mini(remaining, int(unit.get("wounds", 0)))
		unit.wounds = int(unit.get("wounds", 0)) - applied
		remaining -= applied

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
	var rec: Dictionary = state.necron_rules.get("buffs", {}).get(stratagem_id, {}).get(squad, {})
	if rec.is_empty():
		return false
	return int(rec.get("turn", -1)) == int(state.get("turn", -2))

static func can_use_stratagem(state: Dictionary, player: int, squad: int, stratagem_id: String, _target_squad: int = -1) -> String:
	if not player_enabled(state, player):
		return "Necron detachment rules are not enabled for this player."
	if not STRATAGEMS.has(stratagem_id):
		return "Unknown Necron stratagem."
	var spec: Dictionary = STRATAGEMS[stratagem_id]
	if not has_detachment(state, player, str(spec.detachment)):
		return "%s requires the %s detachment." % [str(spec.name), str(spec.detachment).capitalize()]
	if not state.get("squads", {}).has(squad) or int(state.squads[squad].get("owner", -1)) != player:
		return "Select a valid friendly unit."
	var phase := str(state.get("phase", ""))
	if not _phase_matches(str(spec.phase), phase):
		return "%s can only be used in the %s phase." % [str(spec.name), str(spec.phase).replace("_", " ").capitalize()]
	if int(state.get("cp", {}).get(player, 0)) < int(spec.cost):
		return "Not enough CP (%d required)." % int(spec.cost)
	for use: Dictionary in state.necron_rules.get("stratagem_uses", []):
		if int(use.get("player", -1)) == player and str(use.get("phase_key", "")) == _phase_key(state):
			if str(use.get("stratagem", "")) == stratagem_id:
				return "%s has already been used this phase." % str(spec.name)
			if int(use.get("squad", -1)) == squad:
				return "This unit has already been targeted by a Necron stratagem this phase."
	return ""

static func activate_stratagem(state: Dictionary, player: int, squad: int, stratagem_id: String, target_squad: int = -1, _roller: Callable = Callable()) -> Dictionary:
	var err := can_use_stratagem(state, player, squad, stratagem_id, target_squad)
	if not err.is_empty():
		return {"error": err}
	var nr_state := _ensure_state(state)
	var spec: Dictionary = STRATAGEMS[stratagem_id]
	var cp_cost := int(spec.cost)
	if not state.has("cp") or not state.cp is Dictionary:
		state.cp = {}
	state.cp[player] = int(state.cp.get(player, 0)) - cp_cost
	nr_state.stratagem_uses.append({"player": player, "squad": squad, "stratagem": stratagem_id, "phase_key": _phase_key(state), "turn": int(state.get("turn", 0))})
	var table := _ensure_subdict(_ensure_subdict(nr_state, "buffs"), stratagem_id)
	table[squad] = {"turn": int(state.get("turn", 0)), "phase_key": _phase_key(state), "owner": player, "target": target_squad}
	var result := {"error": "", "cost_paid": cp_cost}
	match stratagem_id:
		"protocol-of-the-eternal-revenant":
			result["revive"] = true
		"murderous-reanimation", "endless-servitude", "potentiality-syphon", "mortis-protocols":
			result["reanimation"] = true
		"will-of-the-conqueror":
			var objectives: Array = state.get("mission", {}).get("objectives", [])
			if target_squad >= 0 and target_squad < objectives.size():
				objectives[target_squad]["secured_by"] = player
			result["objective"] = target_squad
		"reanimation-crypts":
			result["reserves_reanimation"] = true
		"dimensional-corridor":
			result["charge_allowed"] = true
		"spreading-madness":
			result["charge_bonus"] = 2
		"unnatural-aggression":
			result["out_of_phase_charge"] = true
		"methodical-murder":
			result["sustained_hits"] = 1
		"enslaved-artifice":
			result["critical_hit_threshold"] = 5
		"merciless-reclamation":
			result["wound_bonus_objective"] = 1
		"nanoassembly-protocols", "unyielding-forms":
			result["damage_reduction"] = 1
		"the-spoor-of-frailty":
			result["hit_bonus_below_starting"] = 1
		"image-of-death", "masks-of-death":
			result["defender_hit_modifier"] = -1
		"evasive-protocols":
			result["defender_wound_modifier"] = -1
		"dispersed-formation":
			result["stealth"] = true
		"quantum-deflection":
			result["invulnerable"] = 4
		"microscar-swarm":
			result["invulnerable"] = 5
		"molecular-targeting", "unwavering-accuracy":
			result["ignore_modifiers"] = true
		"coordinated-crossfire":
			result["target"] = target_squad
		"no-shot-wasted", "suffer-no-rival":
			result["keyword"] = "lethal-hits" if stratagem_id == "no-shot-wasted" else "precision"
	return result

static func critical_hit_threshold(state: Dictionary, squad: int) -> int:
	if _buff_active(state, squad, "enslaved-artifice"):
		return 5
	return 6

static func damage_reduction(state: Dictionary, model: int, _damage_kind: String) -> int:
	if not state.get("units", {}).has(model):
		return 0
	var squad := int(state.units[model].get("squad", -1))
	if _buff_active(state, squad, "nanoassembly-protocols") or _buff_active(state, squad, "unyielding-forms"):
		return 1
	return 0

# ---------------------------------------------------------------------------
# FactionRegistry lifecycle and combat hooks
# ---------------------------------------------------------------------------

const STRATAGEM_IMMEDIATES := {
	"cosmic-precision": {"setup_anywhere": true, "setup_exclusion": 6, "setup_no_charge": true},
}

static func move_bonus(state: Dictionary, squad: int) -> float:
	if not enabled(state) or not state.get("squads", {}).has(squad):
		return 0.0
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner):
		return 0.0
	if has_detachment(state, owner, "phaerons-armoury") and is_titanic_fly(state, squad):
		return 6.0
	return 0.0

static func can_reroll_charge(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not state.get("squads", {}).has(squad):
		return false
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner) or not has_detachment(state, owner, "annihilation-legion"):
		return false
	return is_destroyer_cult(state, squad) or is_flayed_ones(state, squad)

static func annihilation_charge_bonus(state: Dictionary, squad: int, target_squad: int) -> int:
	if not can_reroll_charge(state, squad):
		return 0
	var starting := int(state.squads[target_squad].get("starting_strength", 0)) if state.get("squads", {}).has(target_squad) else 0
	var alive := _living_squad_models(state, target_squad).size() if state.get("squads", {}).has(target_squad) else 0
	if starting > 0 and alive * 2 < starting:
		return 1
	return 0

static func charge_modifier(state: Dictionary, squad: int) -> int:
	if _buff_active(state, squad, "spreading-madness"):
		return 2
	return 0

static func allows_action_override(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not state.get("squads", {}).has(squad):
		return false
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner) or not has_detachment(state, owner, "hand-of-the-dynasty"):
		return false
	if not bool(state.squads[squad].get("advanced", false)):
		return false
	return _squad_has_keyword(state, squad, "IMMORTALS") or _squad_has_keyword(state, squad, "NECRON WARRIORS")

static func unit_has_deep_strike(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not state.get("squads", {}).has(squad):
		return false
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner) or not has_detachment(state, owner, "skyshroud-spearhead"):
		return false
	return _squad_has_keyword(state, squad, "TOMB BLADES")

static func unit_has_stealth(state: Dictionary, target_squad: int) -> bool:
	return _buff_active(state, target_squad, "dispersed-formation")

static func unit_has_cover(state: Dictionary, target_squad: int) -> bool:
	return _buff_active(state, target_squad, "dispersed-formation")

static func ignores_cover(state: Dictionary, squad: int, _target_squad: int, melee: bool) -> bool:
	if melee:
		return false
	return _buff_active(state, squad, "solar-pulse")

static func invulnerable_save_override(state: Dictionary, unit: Dictionary, _melee: bool) -> int:
	if not enabled(state):
		return 0
	var squad := int(unit.get("squad", -1))
	if _buff_active(state, squad, "quantum-deflection"):
		return 4
	if _buff_active(state, squad, "microscar-swarm") or _buff_active(state, squad, "microscarab-swarm"):
		if _squad_has_keyword(state, squad, "IMMORTALS"):
			return 4
		if _squad_has_keyword(state, squad, "NECRON WARRIORS"):
			return 5
	return 5 if _buff_active(state, squad, "microscar-swarm") else 0

static func oc_bonus(state: Dictionary, model: int) -> int:
	if not enabled(state) or not state.get("units", {}).has(model):
		return 0
	var squad := int(state.units[model].get("squad", -1))
	if _buff_active(state, squad, "dominance-protocols"):
		return 1
	if _buff_active(state, squad, "territorial-obsession"):
		return 3 if _squad_has_keyword(state, squad, "VEHICLE") else 1
	return 0

static func toughness_bonus(_state: Dictionary, _squad: int) -> int:
	return 0

static func hit_bonus(state: Dictionary, squad: int, _model: int, target_squad: int, melee: bool) -> int:
	if not enabled(state) or not state.get("squads", {}).has(squad):
		return 0
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner):
		return 0
	var bonus := 0
	if has_detachment(state, owner, "starshatter-arsenal") and not melee and not is_monster(state, squad) and _near_any_objective(state, target_squad):
		bonus += 1
	if has_detachment(state, owner, "skyshroud-spearhead") and not melee and unit_has_deep_strike(state, squad) and _ingressed_this_turn(state, squad):
		bonus += 1
	if _buff_active(state, squad, "the-spoor-of-frailty") and _below_starting_strength(state, target_squad):
		bonus += 1
	return bonus

static func _ingressed_this_turn(state: Dictionary, squad: int) -> bool:
	if bool(state.get("squads", {}).get(squad, {}).get("ingressed_this_turn", false)):
		return true
	return bool(state.get("unit_abilities", {}).get("ingress_history", {}).get(squad, false))

static func _below_starting_strength(state: Dictionary, squad: int) -> bool:
	if not state.get("squads", {}).has(squad):
		return false
	var starting := int(state.squads[squad].get("starting_strength", 0))
	return starting > 0 and _living_squad_models(state, squad).size() < starting

static func _below_half_strength(state: Dictionary, squad: int) -> bool:
	if not state.get("squads", {}).has(squad):
		return false
	var starting := int(state.squads[squad].get("starting_strength", 0))
	return starting > 0 and _living_squad_models(state, squad).size() * 2 < starting

static func hit_reroll(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool, _weapon_keywords: Dictionary = {}) -> String:
	if not enabled(state) or not state.get("squads", {}).has(squad):
		return "none"
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner):
		return "none"
	if _squad_has_enhancement(state, squad, "arisen-tyrant") and not melee:
		return "ones"
	if not is_monster(state, squad) and not _squad_has_keyword(state, squad, "TITANIC") and _aura_enhancement_within(state, squad, "dread-majesty-aura", 6.0):
		return "ones"
	if is_unravelling(state, target_squad) and _squad_has_enhancement(state, squad, "entrophasic-aura-targeting"):
		return "ones"
	if _buff_active(state, squad, "coordinated-crossfire") and target_squad >= 0:
		return "ones"
	if _squad_has_enhancement(state, squad, "mark-of-the-nekrosor"):
		return "ones"
	if melee and _squad_has_enhancement(state, squad, "eternal-conqueror") and _near_any_objective(state, target_squad):
		return "all"
	return "none"

static func wound_reroll(state: Dictionary, squad: int, _model: int, target_squad: int, _melee: bool) -> String:
	if not enabled(state) or not state.get("squads", {}).has(squad):
		return "none"
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner):
		return "none"
	if _squad_has_enhancement(state, squad, "dread-majesty-aura") and not _squad_has_keyword(state, squad, "LORD") and not is_monster(state, squad) and not _squad_has_keyword(state, squad, "TITANIC"):
		return "ones"
	if not is_monster(state, squad) and not _squad_has_keyword(state, squad, "TITANIC") and _aura_enhancement_within(state, squad, "dread-majesty-aura", 6.0):
		return "ones"
	if _buff_active(state, squad, "merciless-reclamation") and _near_any_objective(state, target_squad):
		return "ones"
	if _buff_active(state, squad, "the-spoor-of-frailty") and _below_half_strength(state, target_squad):
		return "ones"
	return "none"

static func attacker_wound_modifier(state: Dictionary, squad: int, _model: int, target_squad: int, melee: bool) -> int:
	if not enabled(state) or not state.get("squads", {}).has(squad):
		return 0
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner):
		return 0
	if has_detachment(state, owner, "obeisance-phalanx"):
		if worthy_foe(state, owner) == target_squad and (is_noble(state, squad) or is_lychguard_or_triarch(state, squad)):
			return 1
	if not melee and _buff_active(state, squad, "merciless-reclamation") and _near_any_objective(state, target_squad):
		return 1
	return 0

static func defender_wound_modifier(state: Dictionary, target_squad: int, strength: int, toughness: int, _melee: bool) -> int:
	if not enabled(state):
		return 0
	if strength > toughness and (_buff_active(state, target_squad, "evasive-protocols") or _buff_active(state, target_squad, "built-to-last")):
		return -1
	return 0

static func defender_hit_modifier(state: Dictionary, target_squad: int, melee: bool) -> int:
	if not enabled(state):
		return 0
	if _buff_active(state, target_squad, "image-of-death") or _buff_active(state, target_squad, "masks-of-death"):
		return -1
	return 0

static func defender_ap_adjustment(state: Dictionary, target_squad: int, ap: int) -> int:
	if is_unravelling(state, target_squad):
		return ap - 1
	return ap

static func ignores_hit_wound_modifiers(state: Dictionary, squad: int, _melee: bool) -> bool:
	return _buff_active(state, squad, "molecular-targeting")

static func ignores_bs_modifiers(state: Dictionary, squad: int, _melee: bool) -> bool:
	return _buff_active(state, squad, "unwavering-accuracy")

static func _aura_enhancement_within(state: Dictionary, squad: int, enhancement_id: String, distance: float) -> bool:
	var owner := _squad_owner(state, squad)
	for model: int in state.get("units", {}):
		var unit: Dictionary = state.units[model]
		if int(unit.get("owner", -1)) != owner or int(unit.get("wounds", 0)) <= 0:
			continue
		if _model_enhancement(unit) != enhancement_id:
			continue
		for member: int in _living_squad_models(state, squad, true):
			if Geometry.edge(unit, state.units[member]) <= distance + Geometry.EPSILON:
				return true
	return false

static func apply_weapon_bonuses(state: Dictionary, squad: int, model: int, target: int, melee: bool, profile: Dictionary) -> void:
	if not enabled(state) or not state.get("units", {}).has(model):
		return
	var unit: Dictionary = state.units[model]
	if not is_necron_model(unit):
		return
	var owner := int(unit.get("owner", -1))
	if not player_enabled(state, owner):
		return
	var kw: Dictionary = profile.get("keywords", {})
	if not melee:
		if has_detachment(state, owner, "starshatter-arsenal") and (_squad_has_keyword(state, squad, "VEHICLE") or _squad_has_keyword(state, squad, "MOUNTED")) and not _squad_has_keyword(state, squad, "TITANIC"):
			kw["assault"] = true
		if has_detachment(state, owner, "cryptek-conclave") and is_cryptek(state, squad):
			kw["assault"] = true
			_apply_technosorcerous(profile, technosorcerous_abilities(state, squad))
		if has_detachment(state, owner, "hand-of-the-dynasty") and (_squad_has_keyword(state, squad, "IMMORTALS") or _squad_has_keyword(state, squad, "NECRON WARRIORS")):
			kw["assault"] = true
		# Shared ranged Stratagem effects.
		if _buff_active(state, squad, "methodical-murder"):
			kw["sustained-hits"] = maxi(int(kw.get("sustained-hits", 0)), 1)
		if _buff_active(state, squad, "no-shot-wasted"):
			kw["lethal-hits"] = true
	if melee and _buff_active(state, squad, "suffer-no-rival"):
		kw["precision"] = true
	if has_detachment(state, owner, "cursed-legion"):
		var bonus := cold_fervour_strength_bonus(state, squad)
		if bonus > 0:
			profile["strength"] = int(profile.get("strength", 0)) + bonus
	if _squad_has_enhancement(state, squad, "gauntlet-of-compression") and not melee:
		profile["range_inches"] = float(profile.get("range_inches", 0.0)) + 6.0
	if _squad_has_enhancement(state, squad, "miniaturised-nebuloscope") and not melee:
		kw["ignores-cover"] = true
	if _squad_has_enhancement(state, squad, "relocational-optimiser") and not melee and _monolith_gate_this_turn(state, squad):
		kw["lethal-hits"] = true
	profile["keywords"] = kw

static func _monolith_gate_this_turn(state: Dictionary, squad: int) -> bool:
	return bool(state.get("squads", {}).get(squad, {}).get("eternity_gate_this_turn", false)) or bool(state.get("squads", {}).get(squad, {}).get("set_up_this_turn", false))
