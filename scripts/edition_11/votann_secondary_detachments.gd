extends RefCounted
## Leagues of Votann 11e secondary detachment module (8 new standard detachments).
##
## Source: verified local Wahapedia 11e Leagues of Votann slice
## `.tools/wahapedia/11e/leagues-of-votann/20261031T053336Z-leagues-of-votann-slice`
## (book 000000203, Faction Pack v1.2). The Hearthband and Needgaârd Oathband rules
## remain in `votann_rules.gd`; this module owns all 10 standard detachment identities,
## all 34 Enhancements, all 51 Stratagems, and the secondary-detachment hooks consumed
## by `FactionRegistry`.
##
## Boarding Actions detachments (Void Salvagers 000000950, Hearthfire Strike 000000951)
## are excluded.

const Capabilities = preload("res://scripts/edition_11/capabilities.gd")
const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const EffectDescriptorEngine = preload("res://scripts/edition_11/effect_descriptor_engine.gd")
const Objectives = preload("res://scripts/edition_11/objectives.gd")
const DetachmentStateScript = preload("res://scripts/edition_11/detachment_state.gd")

const ID := "votann-secondary-detachments-2026-12-v1"
const FACTION := "Leagues of Votann"
const DETACHMENT_ID := "hearthband"
const MODE_HOSTILE := "hostile-acquisition"
const MODE_FORTIFY := "fortify-takeover"

const SUPPORTED_DETACHMENT_CAPABILITIES := [
	"hearthband", "needgaard-oathband", "persecution-prospect", "delve-assault-shift",
	"brandfast-oathband", "hearthfyre-arsenal", "mercenary-oathband", "armoured-trailblazers",
	"farseekers", "hearthguard-covenant",
]

const DETACHMENTS := {
	"hearthband": {
		"id": "hearthband", "source_id": "000001001", "name": "Hearthband", "dp": 3,
		"force_dispositions": ["reconnaissance", "priority-assets"],
		"rule_name": "Methodical Annihilation", "tags": [], "supported": true,
	},
	"needgaard-oathband": {
		"id": "needgaard-oathband", "source_id": "000001096", "name": "Needgaârd Oathband", "dp": 2,
		"force_dispositions": ["purge-the-foe"],
		"rule_name": "Martial Leverage", "tags": [], "supported": true,
	},
	"persecution-prospect": {
		"id": "persecution-prospect", "source_id": "000001097", "name": "Persecution Prospect", "dp": 2,
		"force_dispositions": ["disruption"],
		"rule_name": "Assailed From Every Angle", "tags": [], "supported": true,
	},
	"delve-assault-shift": {
		"id": "delve-assault-shift", "source_id": "000001098", "name": "Dêlve Assault Shift", "dp": 2,
		"force_dispositions": ["purge-the-foe"],
		"rule_name": "Fury From The Dêlve", "tags": [], "supported": true,
	},
	"brandfast-oathband": {
		"id": "brandfast-oathband", "source_id": "000001099", "name": "Brandfast Oathband", "dp": 2,
		"force_dispositions": ["take-and-hold"],
		"rule_name": "Mobile Sensor Relays", "tags": [], "supported": true,
	},
	"hearthfyre-arsenal": {
		"id": "hearthfyre-arsenal", "source_id": "000001100", "name": "Hearthfyre Arsenal", "dp": 2,
		"force_dispositions": ["priority-assets"],
		"rule_name": "Optimal Application", "tags": [], "supported": true,
	},
	"mercenary-oathband": {
		"id": "mercenary-oathband", "source_id": "000001137", "name": "Mercenary Oathband", "dp": 2,
		"force_dispositions": ["take-and-hold"],
		"rule_name": "Ruthless Reinvestment", "tags": [], "supported": true,
	},
	"armoured-trailblazers": {
		"id": "armoured-trailblazers", "source_id": "000001194", "name": "Armoured Trailblazers", "dp": 1,
		"force_dispositions": ["disruption"],
		"rule_name": "Sagitaur Spearhead", "tags": [], "supported": true,
	},
	"farseekers": {
		"id": "farseekers", "source_id": "000001195", "name": "Farseekers", "dp": 1,
		"force_dispositions": ["reconnaissance"],
		"rule_name": "Eye of the Hunt", "tags": [], "supported": true,
	},
	"hearthguard-covenant": {
		"id": "hearthguard-covenant", "source_id": "000001196", "name": "Hearthguard Covenant", "dp": 1,
		"force_dispositions": ["priority-assets"],
		"rule_name": "Avatars of the Ancestors", "tags": ["hearthguard"], "supported": true,
	},
}

## `Hearthguard Covenant` reuses five Hearthband names under distinct source IDs; its keys
## are prefixed `hearthguard-covenant-` so both detachment scopes and eligibility stay exact.
const ENHANCEMENTS := {
	# Hearthband (000001001)
	"bastion-shield": {
		"id": "000009823002", "name": "Bastion Shield", "cost": 25, "detachment": "hearthband",
		"allowed_slugs": ["arkanyst-evaluator", "brokhyr-iron-master", "einhyr-champion", "grimnyr", "kahl", "memnyr-strategist"],
		"description": "LEAGUES OF VOTANN model only. Each time a ranged attack targets the bearer’s unit, if the attacking model is within 12\" of the bearer’s unit, worsen the Armour Penetration characteristic of that attack by 1. If you spend 1YP, until the end of the phase, if the attacking model is within 18\" of the bearer’s unit, worsen the Armour Penetration characteristic of that attack by 1 instead.",
	},
	"quake-multigenerator": {
		"id": "000009823003", "name": "Quake Multigenerator", "cost": 15, "detachment": "hearthband",
		"allowed_slugs": ["kahl", "uthar-the-destined"],
		"description": "Kâhl model only. In your Shooting phase, after the bearer has shot, select one enemy unit (excluding TITANIC units) hit by one or more of those attacks. Until the start of your next turn, that enemy unit is suppressed. While a unit is suppressed, each time a model in that unit makes an attack, subtract 1 from the Hit roll.",
	},
	"ironskein": {
		"id": "000009823004", "name": "Ironskein", "cost": 10, "detachment": "hearthband",
		"allowed_slugs": ["arkanyst-evaluator", "brokhyr-iron-master", "einhyr-champion", "grimnyr", "kahl", "memnyr-strategist"],
		"description": "LEAGUES OF VOTANN model only. Add 2 to the bearer’s Wounds characteristic.",
	},
	"high-kahl": {
		"id": "000009823005", "name": "High Kâhl", "cost": 30, "detachment": "hearthband",
		"allowed_slugs": ["kahl", "uthar-the-destined"],
		"description": "Kâhl model only. Each time a model in the bearer’s unit is destroyed by a melee attack, if it has not fought this phase, roll one D6: on a 4+, do not remove it from play. The destroyed model can fight after the attacking unit has finished making its attacks, and is then removed from play.",
	},
	# Needgaârd Oathband (000001096)
	"oathbound-speculator": {
		"id": "000010435002", "name": "Oathbound Speculator", "cost": 30, "detachment": "needgaard-oathband",
		"allowed_slugs": ["arkanyst-evaluator", "brokhyr-iron-master", "einhyr-champion", "grimnyr", "kahl", "memnyr-strategist"],
		"description": "LEAGUES OF VOTANN model only. Each time a model in the bearer’s unit makes an attack, re-roll a Wound roll of 1. Each time the bearer’s unit is selected to shoot or fight, you can spend 3YP. If you do, until the end of the phase, each time a model in the bearer’s unit makes an attack, add 1 to the Wound roll.",
	},
	"dead-reckoning": {
		"id": "000010435003", "name": "Dead Reckoning", "cost": 10, "detachment": "needgaard-oathband",
		"allowed_slugs": ["arkanyst-evaluator", "brokhyr-iron-master", "einhyr-champion", "grimnyr", "kahl", "memnyr-strategist"],
		"description": "LEAGUES OF VOTANN model only. At the end of the turn, if the bearer is on the battlefield and you spent no YP in that turn, you can gain 1YP.",
	},
	"iron-ambassador": {
		"id": "000010435004", "name": "Iron Ambassador", "cost": 5, "detachment": "needgaard-oathband",
		"allowed_slugs": ["arkanyst-evaluator", "brokhyr-iron-master", "einhyr-champion", "grimnyr", "kahl", "memnyr-strategist"],
		"description": "LEAGUES OF VOTANN model equipped with an Autoch-pattern combi-bolter only. Once per battle, when the bearer’s unit is selected to shoot, the bearer can use this Enhancement. If it does, spend up to 3YP and, until the end of the phase, add the number of YP you just spent to the Damage characteristic of the bearer’s ranged weapons.",
	},
	"ancestral-crest": {
		"id": "000010435005", "name": "Ancestral Crest", "cost": 15, "detachment": "needgaard-oathband",
		"allowed_slugs": ["arkanyst-evaluator", "brokhyr-iron-master", "einhyr-champion", "grimnyr", "kahl", "memnyr-strategist"],
		"description": "LEAGUES OF VOTANN model only. Once per turn, when you target the bearer’s unit with the Command Re-roll Stratagem, the bearer can use this Enhancement. If it does, spend 1YP and reduce the CP cost of that use of that Stratagem by 1CP.",
	},
	# Persecution Prospect (000001097)
	"eye-for-weakness": {
		"id": "000010439002", "name": "Eye for Weakness", "cost": 25, "detachment": "persecution-prospect",
		"allowed_slugs": ["arkanyst-evaluator", "brokhyr-iron-master", "einhyr-champion", "grimnyr", "kahl", "memnyr-strategist"],
		"description": "LEAGUES OF VOTANN model only. Each time a model in the bearer’s unit makes an attack that targets an assailed unit, add 1 to the Wound roll.",
	},
	"writ-of-acquisition": {
		"id": "000010439003", "name": "Writ of Acquisition", "cost": 10, "detachment": "persecution-prospect",
		"allowed_slugs": ["arkanyst-evaluator", "brokhyr-iron-master", "einhyr-champion", "grimnyr", "kahl", "memnyr-strategist"],
		"description": "LEAGUES OF VOTANN model only. In your Shooting phase, after the bearer’s unit has shot, you gain 1YP for each assailed enemy unit hit by one or more of those attacks (to a maximum of 3YP).",
	},
	"surgical-saboteur": {
		"id": "000010439004", "name": "Surgical Saboteur", "cost": 10, "detachment": "persecution-prospect",
		"allowed_slugs": ["arkanyst-evaluator", "brokhyr-iron-master", "einhyr-champion", "grimnyr", "kahl", "memnyr-strategist"],
		"description": "LEAGUES OF VOTANN model only. In your Shooting phase, after the bearer’s unit has shot, select one MONSTER or VEHICLE unit hit by one or more of those attacks; until the start of your next Shooting phase, that unit is pinned.",
	},
	"nomad-strategist": {
		"id": "000010439005", "name": "Nomad Strategist", "cost": 20, "detachment": "persecution-prospect",
		"allowed_slugs": ["arkanyst-evaluator", "brokhyr-iron-master", "einhyr-champion", "grimnyr", "kahl", "memnyr-strategist"],
		"description": "LEAGUES OF VOTANN model only. Once per battle, at the end of your opponent’s Fight phase, if the bearer is on the battlefield, it can use this Enhancement. If it does, you can spend up to 4YP. Select one Hernkyn unit from your army, and, for every 2YP you just spent, select up to one additional HERNKYN unit from your army. You can remove those units from the battlefield and place them into Strategic Reserves. You cannot select a unit that is within Engagement Range of one or more enemy units (excluding assailed units).",
	},
	# Dêlve Assault Shift (000001098)
	"delvwerke-navigator": {
		"id": "000010443002", "name": "Dêlvwerke Navigator", "cost": 25, "detachment": "delve-assault-shift",
		"allowed_slugs": ["arkanyst-evaluator", "brokhyr-iron-master", "einhyr-champion", "grimnyr", "kahl", "memnyr-strategist"],
		"description": "LEAGUES OF VOTANN model only. In the Reinforcements step of your Movement phase, the bearer can use this Enhancement. If it does, select one friendly CTHONIAN BESERKS unit visible to the bearer and then spend any number of YP . Return one destroyed model (excluding CHARACTER models) to that unit and then, for every 2 YP you just spent, return up to one additional destroyed model (excluding CHARACTER models) to that unit.",
	},
	"multiwave-system-jammer": {
		"id": "000010443003", "name": "Multiwave System Jammer", "cost": 10, "detachment": "delve-assault-shift",
		"allowed_slugs": ["arkanyst-evaluator", "brokhyr-iron-master", "einhyr-champion", "grimnyr", "kahl", "memnyr-strategist"],
		"description": "LEAGUES OF VOTANN model only. Once per battle, in your Movement phase, if the bearer is on the battlefield, it can use this Enhancement. If it does, select one friendly Cthonian unit that is in Reserves. Until the end of the phase, for the purposes of setting up that unit on the battlefield, treat the current battle round number as being one higher than it actually is.",
	},
	"quake-supervisor": {
		"id": "000010443004", "name": "Quake Supervisor", "cost": 20, "detachment": "delve-assault-shift",
		"allowed_slugs": ["arkanyst-evaluator", "brokhyr-iron-master", "einhyr-champion", "grimnyr", "kahl", "memnyr-strategist"],
		"description": "LEAGUES OF VOTANN model only. While the bearer is within 3\" of one or more friendly Leagues of Votann Artillery units, the bearer has the Lone Operative ability, and each time one of those ARTILLERY units makes a ranged attack that targets an enemy unit visible to the bearer, add 1 to the Hit roll.",
	},
	"piledriver": {
		"id": "000010443005", "name": "Piledriver", "cost": 15, "detachment": "delve-assault-shift",
		"allowed_slugs": ["arkanyst-evaluator", "brokhyr-iron-master", "einhyr-champion", "grimnyr", "kahl", "memnyr-strategist"],
		"description": "LEAGUES OF VOTANN model only. Each time the bearer’s unit is selected to fight, the bearer can use this Enhancement. If it does, spend up to 2YP and, until the end of the phase, add the number of YP you just spent to the Damage characteristic of the bearer’s melee weapons.",
	},
	# Brandfast Oathband (000001099)
	"tactical-alchemy": {
		"id": "000010447002", "name": "Tactical Alchemy", "cost": 10, "detachment": "brandfast-oathband",
		"allowed_slugs": ["kahl"],
		"description": "Kâhl model only. In your Command phase, if the bearer’s unit is within range of one or more objective markers you control that are not within your deployment zone, you can spend 1YP. If you do, roll one D6: on a 4+, you gain 1CP.",
	},
	"trivarg-cyber-implant": {
		"id": "000010447003", "name": "Trivärg Cyber Implant", "cost": 40, "detachment": "brandfast-oathband",
		"allowed_slugs": ["arkanyst-evaluator", "brokhyr-iron-master", "einhyr-champion", "grimnyr", "kahl", "memnyr-strategist"],
		"description": "LEAGUES OF VOTANN model only. In your Shooting phase, each time the bearer’s unit is selected to shoot, if it disembarked from a Transport this turn, or if you spend 2YP, until the end of the phase, ranged weapons equipped by models in that unit have the [sustained HITS 2] ability.",
	},
	"precursive-judgement": {
		"id": "000010447004", "name": "Precursive Judgement", "cost": 15, "detachment": "brandfast-oathband",
		"allowed_slugs": ["kahl"],
		"description": "Kâhl model only. While the bearer’s unit is wholly within 6\" of one or more friendly Leagues of Votann Transport units, you can target the bearer’s unit with the Fire Overwatch Stratagem for 0CP and hits are scored on unmodified Hit rolls of 5+ while resolving that Stratagem.",
	},
	"signature-restoration": {
		"id": "000010447005", "name": "Signature Restoration", "cost": 5, "detachment": "brandfast-oathband",
		"allowed_slugs": ["brokhyr-iron-master"],
		"description": "Iron-master model only. Each time a friendly LEAGUES OF VOTANN model is repaired using the bearer’s Forgewrought Expertise ability, that model regains 1 additional lost wound.",
	},
	# Hearthfyre Arsenal (000001100)
	"farstrydr-node": {
		"id": "000010451002", "name": "Fârstrydr Node", "cost": 20, "detachment": "hearthfyre-arsenal",
		"allowed_slugs": ["brokhyr-iron-master", "memnyr-strategist"],
		"description": "Iron-master or Memnyr Strategist model only. Models in the bearer’s unit have the Deep Strike ability.",
	},
	"calculated-tenacity": {
		"id": "000010451003", "name": "Calculated Tenacity", "cost": 15, "detachment": "hearthfyre-arsenal",
		"allowed_slugs": ["brokhyr-iron-master", "memnyr-strategist"],
		"description": "Iron-master or Memnyr Strategist model only. While the bearer is leading a unit, add 1 to the Objective Control characteristic of models in that unit.",
	},
	"mantle-of-elders": {
		"id": "000010451004", "name": "Mantle of Elders", "cost": 10, "detachment": "hearthfyre-arsenal",
		"allowed_slugs": ["memnyr-strategist"],
		"description": "Memnyr Strategist model only. Each time the bearer’s unit is selected to shoot, if you spend YP using the Optimal Application Detachment rule when doing so, you can roll one D6: on a 2+, you gain 1YP.",
	},
	"graviton-vault": {
		"id": "000010451005", "name": "Graviton Vault", "cost": 5, "detachment": "hearthfyre-arsenal",
		"allowed_slugs": ["brokhyr-iron-master"],
		"description": "Iron-master model only. In your Shooting phase, after the bearer has shot, and in the Fight phase, after the bearer has fought, select one enemy MONSTER or VEHICLE unit hit by one or more of those attacks. Until the start of your next turn, that enemy unit is suppressed. While a unit is suppressed, each time a model in that unit makes an attack, subtract 1 from the Hit roll.",
	},
	# Mercenary Oathband (000001137)
	"mercenary-prospector": {
		"id": "000010708002", "name": "Mercenary Prospector", "cost": 20, "detachment": "mercenary-oathband",
		"allowed_slugs": ["kahl", "uthar-the-destined"],
		"description": "Kâhl model only. Each time an enemy unit is destroyed by the bearer’s unit, gain 2YP.",
	},
	"metaphysical-brokerage": {
		"id": "000010708003", "name": "Metaphysical Brokerage", "cost": 20, "detachment": "mercenary-oathband",
		"allowed_slugs": ["memnyr-strategist"],
		"description": "Memnyr Strategist model only. At the end of your turn, if the bearer is on the battlefield and you gained fewer than 3YP this turn, you gain an amount of YP equal to the difference.",
	},
	"etacarn-sb9-targeting-implant": {
		"id": "000010708004", "name": "Etacarn SB9 Targeting Implant", "cost": 15, "detachment": "mercenary-oathband",
		"allowed_slugs": ["arkanyst-evaluator", "brokhyr-iron-master", "einhyr-champion", "grimnyr", "kahl", "memnyr-strategist"],
		"description": "LEAGUES OF VOTANN model only. Each time a model in the bearer’s unit makes an attack, re-roll a Hit roll of 1. Each time the bearer’s unit is selected to shoot or fight, you can spend 3YP. If you do, until the end of the phase, each time a model in the bearer’s unit makes an attack, that attack has the [SUSTAINED HITS 1] ability.",
	},
	"asset-manipulator": {
		"id": "000010708005", "name": "Asset Manipulator", "cost": 25, "detachment": "mercenary-oathband",
		"allowed_slugs": ["arkanyst-evaluator", "brokhyr-iron-master", "einhyr-champion", "grimnyr", "kahl", "memnyr-strategist"],
		"description": "LEAGUES OF VOTANN model only. At the start of the Command phase, you can spend 3YP. If you do, until the end of the turn, while an enemy unit is within 3\" of the bearer, subtract 1 from the Objective Control characteristic of models in that enemy unit.",
	},
	# Armoured Trailblazers (000001194)
	"saturation-rounds": {
		"id": "000011056002", "name": "Saturation Rounds", "cost": 15, "detachment": "armoured-trailblazers",
		"allowed_slugs": ["sagitaur"],
		"description": "SAGITAUR unit only. This unit’s ranged attacks have [IGNORES COVER].",
	},
	"optimised-attack-lines": {
		"id": "000011056003", "name": "Optimised Attack Lines", "cost": 15, "detachment": "armoured-trailblazers",
		"allowed_slugs": ["sagitaur"],
		"description": "SAGITAUR unit only. This unit has MOBILE.",
	},
	# Farseekers (000001195)
	"pan-spectral-lockons": {
		"id": "000011060002", "name": "Pan-Spectral Lockons", "cost": 10, "detachment": "farseekers",
		"allowed_slugs": ["hernkyn-pioneers"],
		"description": "PIONEERS unit only. In your Shooting phase, you can select one visible enemy unit within 12\" of this unit. That enemy unit is spotted : While a unit is spotted , that unit has +3\" detection range.",
	},
	"shroudwerke-talismans": {
		"id": "000011060003", "name": "Shroudwërke Talismans", "cost": 15, "detachment": "farseekers",
		"allowed_slugs": ["hernkyn-yaegirs"],
		"description": "YAEGIRS unit only. This unit has -3\" detection range",
	},
	# Hearthguard Covenant (000001196)
	"hearthguard-covenant-high-kahl": {
		"id": "000011064002", "name": "High Kâhl", "cost": 30, "detachment": "hearthguard-covenant",
		"allowed_slugs": ["kahl"],
		"description": "KÂHL model only. In the Fight phase, when a model in this unit is destroyed, if this unit has not been selected to fight this phase, roll one D6: on a 4+, do not remove that model from the battlefield; after this unit has fought, or at the end of the phase (whichever comes first), that model is removed from the battlefield.",
	},
	"hearthguard-covenant-ironskein": {
		"id": "000011064003", "name": "Ironskein", "cost": 10, "detachment": "hearthguard-covenant",
		"allowed_slugs": ["kahl"],
		"description": "KÂHL model only. This model has +2 W .",
	},}

const STRATAGEMS := {
	# Hearthband (000001001)
	"brekkeknots": {"id": "000009824002", "name": "BRËKKEKNOTS", "cost": 1, "turn": "either", "phase": "shooting_or_fight", "detachment": "hearthband", "description": "WHEN: Your opponent’s Shooting phase or the Fight phase, just after an enemy unit has selected its targets. TARGET: One Kâhl, Ûthar the Destined or Einhyr Hearthguard unit from your army that was selected as the target of one or more of the attacking unit’s attacks. EFFECT: Until the end of the phase, models in your unit have a 4+ invulnerable save."},
	"fury-of-the-hearth": {"id": "000009824007", "name": "FURY OF THE HEARTH", "cost": 1, "turn": "your", "phase": "shooting", "detachment": "hearthband", "description": "WHEN: Your Shooting phase. TARGET: One Einhyr Hearthguard unit from your army that has not been selected to shoot this phase. EFFECT: Until the end of the phase, improve the Strength characteristic of ranged weapons equipped by models in your unit by 1. If you spend 1YP, until the end of the phase, ranged weapons equipped by models in that unit have the [SUSTAINED HITS 1] ability as well."},
	"superior-craftsmanship": {"id": "000009824004", "name": "SUPERIOR CRAFTSMANSHIP", "cost": 2, "turn": "either", "phase": "fight", "detachment": "hearthband", "description": "WHEN: Fight phase. TARGET: One LEAGUES OF VOTANN unit from your army that has not been selected to fight this phase. EFFECT: Until the end of the phase, each time a model in your unit makes an attack that targets a MONSTER or VEHICLE unit, add 1 to the Damage characteristic of that attack."},
	"materialisation-matrices": {"id": "000009824006", "name": "MATERIALISATION MATRICES", "cost": 1, "turn": "your", "phase": "movement", "detachment": "hearthband", "description": "WHEN: The Reinforcements step of your Movement phase. TARGET: One LEAGUES OF VOTANN unit from your army that is in Reserves and has the Deep Strike ability. EFFECT: Until the end of the phase, when your unit is set up on the battlefield using the Deep Strike ability, it can be set up anywhere on the battlefield that is more than 6\" horizontally away from all enemy units. RESTRICTIONS: Until the end of the turn, your unit is not eligible to declare a charge."},
	"sure-of-purpose": {"id": "000009824003", "name": "SURE OF PURPOSE", "cost": 1, "turn": "either", "phase": "fight", "detachment": "hearthband", "description": "WHEN: Fight phase. TARGET: One LEAGUES OF VOTANN unit from your army that has not been selected to fight this phase. EFFECT: Until the end of the phase, each time a model in your unit makes a Pile-in or Consolidation move, it can move up to 6\" instead of up to 3\"."},
	"unyielding-aggression": {"id": "000009824005", "name": "UNYIELDING AGGRESSION", "cost": 1, "turn": "your", "phase": "movement", "detachment": "hearthband", "description": "WHEN: Your Movement phase, just after a LEAGUES OF VOTANN INFANTRY unit from your army Falls Back. TARGET: That Leagues of Votann Infantry unit. EFFECT: Until the end of the turn, your unit is eligible to shoot and declare a charge in a turn in which it Fell Back."},
	# Needgaârd Oathband (000001096)
	"huntrs-mark": {"id": "000010436006", "name": "HUNTR’S MARK", "cost": 1, "turn": "your", "phase": "shooting", "detachment": "needgaard-oathband", "description": "WHEN: Your Shooting phase. TARGET: One LEAGUES OF VOTANN unit from your army that has not been selected to shoot this phase. EFFECT: Until the end of the phase, each time a model in your unit makes an attack, re-roll a Hit roll of 1 and re-roll a Wound roll of 1."},
	"ancestral-sentence": {"id": "000010436005", "name": "ANCESTRAL SENTENCE", "cost": 1, "turn": "your", "phase": "shooting", "detachment": "needgaard-oathband", "description": "WHEN: Your Shooting phase. TARGET: One LEAGUES OF VOTANN unit from your army that has not been selected to shoot this phase. EFFECT: Each time you use this Stratagem, you can spend 3YP. Until the end of the phase, ranged weapons equipped by models in your unit have the [SUSTAINED HITS 1] ability. If you spent YP during this use of this Stratagem, until the end of the phase, those weapons have the [SUSTAINED HITS 2] ability instead."},
	"honour-of-the-hold": {"id": "000010436003", "name": "HONOUR OF THE HOLD", "cost": 1, "turn": "either", "phase": "fight", "detachment": "needgaard-oathband", "description": "WHEN: Fight phase. TARGET: One LEAGUES OF VOTANN unit from your army that has not been selected to fight this phase. EFFECT: Each time you use this Stratagem, you can spend 3YP. Select one enemy unit within Engagement Range of your unit. Until the end of the phase, each time a model in your unit makes a melee attack that targets that enemy unit, improve the Armour Penetration characteristic of that attack by 1. If you spent YP during this use of this Stratagem, improve the Armour Penetration characteristic of that attack by 2 instead."},
	"ordered-retreat": {"id": "000010436004", "name": "ORDERED RETREAT", "cost": 1, "turn": "your", "phase": "movement", "detachment": "needgaard-oathband", "description": "WHEN: Your Movement phase, just after a LEAGUES OF VOTANN unit from your army Falls Back. TARGET: That LEAGUES OF VOTANN unit. EFFECT: Until the end of the turn, your unit is eligible to shoot and declare a charge in a turn in which it Fell Back."},
	"reactive-reprisal": {"requires_mode": "fortify-takeover", "id": "000010436007", "name": "REACTIVE REPRISAL", "cost": 2, "turn": "opponent", "phase": "shooting", "detachment": "needgaard-oathband", "description": "WHEN: Your opponent’s Shooting phase, just after an enemy unit has shot, if units from your army have Fortify Takeover. TARGET: One LEAGUES OF VOTANN unit from your army that was selected as the target of one or more of the attacking unit’s attacks. EFFECT: Your unit can shoot as if it were your Shooting phase, can only target that enemy unit when doing so, and can only do so if that enemy unit is an eligible target."},
	"void-hardened": {"requires_mode": "fortify-takeover", "id": "000010436002", "name": "VOID HARDENED", "cost": 1, "turn": "either", "phase": "shooting_or_fight", "detachment": "needgaard-oathband", "description": "WHEN: Your opponent’s Shooting phase or the Fight phase, just after an enemy unit has selected its targets, if units from your army have Fortify Takeover. TARGET: One LEAGUES OF VOTANN unit from your army that was selected as the target of one or more of the attacking unit’s attacks. EFFECT: Until the attacking unit has finished making its attacks, each time an attack targets your unit, worsen the Armour Penetration characteristic of that attack by 1."},
	# Persecution Prospect (000001097)
	"frontier-momentum": {"id": "000010440003", "name": "FRONTIER MOMENTUM", "cost": 1, "turn": "your", "phase": "movement", "detachment": "persecution-prospect", "description": "WHEN: Your Movement phase. TARGET: One Hernkyn unit from your army that has not been selected to move this phase. EFFECT: Until the end of the phase, if your unit Advances, do not make an Advance roll for it. Instead, until the end of the phase, add 6\" to the Move characteristic of models in your unit."},
	"exposed-flaws": {"id": "000010440004", "name": "EXPOSED FLAWS", "cost": 1, "turn": "your", "phase": "shooting", "detachment": "persecution-prospect", "description": "WHEN: Your Shooting phase. TARGET: One Hernkyn unit from your army that has not been selected to shoot this phase. EFFECT: Each time you use this Stratagem, you can spend 2YP. Until the end of the phase, each time a model in your unit makes an attack, if you spent YP during this use of this Stratagem and/or if that attack targets an assailed unit, you can re-roll the Wound roll."},
	"ranger-tactics": {"id": "000010440005", "name": "RANGER TACTICS", "cost": 1, "turn": "your", "phase": "shooting", "detachment": "persecution-prospect", "description": "WHEN: Your Shooting phase. TARGET: One LEAGUES OF VOTANN unit from your army that has not been selected to shoot this phase. EFFECT: Until the end of the phase, each time a model in your unit makes an attack, if that attack targets an assailed unit and/or if your unit has the Hernkyn keyword, you can re-roll the Hit roll."},
	"dispersed-formation": {"id": "000010440007", "name": "DISPERSED FORMATION", "cost": 1, "turn": "opponent", "phase": "shooting", "detachment": "persecution-prospect", "description": "WHEN: Your opponent’s Shooting phase, just after an enemy unit has selected its targets. TARGET: One Leagues of Votann Infantry or Leagues of Votann Mounted unit from your army that was selected as the target of one or more of the attacking unit’s attacks. EFFECT: Until the end of the phase, your unit has the Stealth ability and each time a ranged attack targets your unit, models in your unit have the Benefit of Cover against that attack."},
	"claimstaker-reflex": {"id": "000010440006", "name": "CLAIMSTAKER REFLEX", "cost": 1, "turn": "opponent", "phase": "movement", "detachment": "persecution-prospect", "description": "WHEN: Your opponent’s Movement phase, just after an enemy unit ends a Normal, Advance or Fall Back move. TARGET: One LEAGUES OF VOTANN unit from your army (excluding Artillery and Vehicle units) that is within 8\" of that enemy unit. EFFECT: Each time you use this Stratagem, you can spend 2YP. Your unit can make a Normal move of up to D6\". If you spent YP during this use of this Stratagem, your unit can make a Normal move of up to 6\" instead. RESTRICTIONS: A unit cannot embark within a Transport as part of this move."},
	"adaptable-avarice": {"id": "000010440002", "name": "ADAPTABLE AVARICE", "cost": 1, "turn": "either", "phase": "any", "detachment": "persecution-prospect", "description": "WHEN: Start of any phase, if units from your army have Fortify Takeover. TARGET: One Leagues of Votann Character unit from your army. EFFECT: Each time you use this Stratagem, you can spend any number of YP. Once you have done so, if you have 6 or fewer YP, until the start of your next turn, units from your army have Hostile Acquisition instead."},
	# Dêlve Assault Shift (000001098)
	"cyberstimm-infusion": {"id": "000010444002", "name": "CYBERSTIMM INFUSION", "cost": 1, "turn": "either", "phase": "fight", "detachment": "delve-assault-shift", "description": "WHEN: Fight phase. TARGET: One Cthonian Beserks unit from your army that has not been selected to fight this phase. EFFECT: Each time you use this Stratagem, you can spend 2YP. Until the end of the phase, each time a model in your unit makes an attack, re-roll a Wound roll of 1. If you spent YP during this use of this Stratagem, you can re-roll the Wound roll instead."},
	"weavewerke-buttress": {"id": "000010444006", "name": "WEAVEWËRKE BUTTRESS", "cost": 1, "turn": "opponent", "phase": "shooting", "detachment": "delve-assault-shift", "description": "WHEN: Your opponent’s Shooting phase, just after an enemy unit has selected its targets, if units from your army have Hostile Acquisition. TARGET: One Leagues of Votann Infantry unit from your army that was selected as the target of one or more of the attacking unit’s attacks. EFFECT: Until the end of the phase, each time an attack targets your unit, subtract 1 from the Wound roll."},
	"tectonic-fracture": {"id": "000010444005", "name": "TECTONIC FRACTURE", "cost": 1, "turn": "your", "phase": "shooting", "detachment": "delve-assault-shift", "description": "WHEN: Your Shooting phase, just after a CTHONIAN EARTHSHAKERS unit from your army has shot. TARGET: That Cthonian Earthshakers unit. EFFECT: Each time you use this Stratagem, you can spend 2YP. Select one enemy unit hit by one or more of your unit’s attacks this phase. Until the start of your next Shooting phase, subtract 2 from that unit’s Move characteristic and, if you spent YP during this use of this Stratagem, subtract 2 from Charge rolls made for that unit."},
	"unstoppable-force": {"id": "000010444003", "name": "UNSTOPPABLE FORCE", "cost": 1, "turn": "either", "phase": "fight", "detachment": "delve-assault-shift", "description": "WHEN: Fight phase. TARGET: One Leagues of Votann unit from your army that has not been selected to fight this phase. EFFECT: Until the end of the phase, each time your unit Piles In or Consolidates, each model in that unit can move up to 6\" instead of up to 3\"."},
	"hidden-accessways": {"id": "000010444007", "name": "HIDDEN ACCESSWAYS", "cost": 1, "turn": "opponent", "phase": "fight", "detachment": "delve-assault-shift", "description": "WHEN: End of your opponent’s Fight phase. TARGET: One Cthonian Beserks, Hearthkyn Warriors or Hernkyn Yaegirs unit from your army that is not within Engagement Range of one or more enemy units. EFFECT: Remove your unit from the battlefield and place it into Strategic Reserves."},
	"augmented-assault": {"id": "000010444004", "name": "AUGMENTED ASSAULT", "cost": 1, "turn": "your", "phase": "movement", "detachment": "delve-assault-shift", "description": "WHEN: Your Movement phase. TARGET: One Cthonian Beserks unit from your army that has not been selected to move this phase. EFFECT: Each time you use this Stratagem, you can spend up to 2YP. Until the end of the turn, add X\" to the Move characteristic of models in your unit, where X is the number of YP you spent during this use of this Stratagem, and your unit is eligible to declare a charge in a turn in which it Advanced."},
	# Brandfast Oathband (000001099)
	"bastion-running": {"id": "000010448003", "name": "BASTION RUNNING", "cost": 1, "turn": "your", "phase": "movement", "detachment": "brandfast-oathband", "description": "WHEN: Your Movement phase. TARGET: One Hekaton Land Fortress unit from your army that has not been selected to move this phase. EFFECT: Until the end of the phase, each time your unit makes a Normal or Advance move, it can move horizontally through terrain features."},
	"inexorable-efficiency": {"id": "000010448005", "name": "INEXORABLE EFFICIENCY", "cost": 1, "turn": "your", "phase": "shooting", "detachment": "brandfast-oathband", "description": "WHEN: Your Shooting phase. TARGET: One Leagues of Votann unit from your army. EFFECT: Until the end of the phase, your unit is eligible to shoot in a turn in which it Fell Back."},
	"vengeance-flare": {"id": "000010448007", "name": "VENGEANCE FLARE", "cost": 2, "turn": "opponent", "phase": "shooting", "detachment": "brandfast-oathband", "description": "WHEN: Your opponent’s Shooting phase, just after an enemy unit has shot. TARGET: One Leagues of Votann Infantry unit that was hit by one or more of those attacks. EFFECT: Each time you use this Stratagem, you can spend 2YP. Select one friendly Kapricus or Sagitaur unit within 6\" of your INFANTRY unit. If you spent YP during this use of this Stratagem, you can select one friendly Hekaton Land Fortress unit within 6\" of your INFANTRY unit instead. The selected unit can shoot as if it were your Shooting phase. When doing so, models in the selected unit can only target that enemy unit (and only if it is an eligible target)."},
	"opportunistic-escalation": {"id": "000010448006", "name": "OPPORTUNISTIC ESCALATION", "cost": 1, "turn": "opponent", "phase": "shooting", "detachment": "brandfast-oathband", "description": "WHEN: Your opponent’s Shooting phase, just after an enemy unit has shot, if units from your army have Hostile Acquisition. TARGET: One Leagues of Votann Vehicle unit from your army (excluding Hekaton Land Fortress units) that was hit by one or more of those attacks. EFFECT: Your unit can make a Normal move of up to D6\"."},
	"secure-positions": {"id": "000010448002", "name": "SECURE POSITIONS", "cost": 1, "turn": "either", "phase": "any", "detachment": "brandfast-oathband", "description": "WHEN: End of any of your phases. TARGET: One Leagues of Votann Transport unit from your army. EFFECT: One LEAGUES OF VOTANN unit embarked within your TRANSPORT can disembark. When doing so, models in that unit can be set up anywhere on the battlefield wholly within 6\" of your TRANSPORT . That unit cannot declare a charge in the same turn, but can otherwise act normally in the remainder of the turn."},
	"illuminated-priority": {"id": "000010448004", "name": "ILLUMINATED PRIORITY", "cost": 1, "turn": "your", "phase": "shooting", "detachment": "brandfast-oathband", "description": "WHEN: Your Shooting phase, just after a Leagues of Votann Vehicle unit from your army has shot. TARGET: That LEAGUES OF VOTANN VEHICLE unit. EFFECT: Select one enemy unit hit by one or more of those attacks. Until the end of the phase, each time a Leagues of Votann Infantry model from your army makes an attack that targets that enemy unit, re-roll a Hit roll of 1."},
	# Hearthfyre Arsenal (000001100)
	"wall-of-steel": {"id": "000010452005", "name": "WALL OF STEEL", "cost": 1, "turn": "your", "phase": "charge", "detachment": "hearthfyre-arsenal", "description": "WHEN: Your Charge phase, just after an Ironkin Steeljacks unit from your army ends a Charge move. TARGET: That IRONKIN STEELJACKS unit. EFFECT: Each time you use this Stratagem, you can spend 2YP. Select one enemy unit (excluding MONSTERS and VEHICLES ) within Engagement Range of your unit and roll one D6 for each model in your unit, rolling two additional D6 if you spent YP during this use of this Stratagem: for each 4+, that enemy unit suffers 1 mortal wound (to a maximum of 6 mortal wounds)."},
	"unwavering-accuracy": {"id": "000010452002", "name": "UNWAVERING ACCURACY", "cost": 2, "turn": "your", "phase": "shooting", "detachment": "hearthfyre-arsenal", "description": "WHEN: Your Shooting phase. TARGET: One Brôkhyr Thunderkyn unit from your army that has not been selected to shoot this phase. EFFECT: Until the end of the phase, each time a model in your unit makes an attack, you can ignore any or all modifiers to the following: that attack’s Ballistic Skill characteristic; the Hit roll; the Wound roll; that attack’s Armour Penetration characteristic."},
	"cogitated-need": {"id": "000010452007", "name": "COGITATED NEED", "cost": 1, "turn": "opponent", "phase": "movement", "detachment": "hearthfyre-arsenal", "description": "WHEN: End of your opponent’s Movement phase. TARGET: One Ironkin Steeljacks unit from your army. EFFECT: Your unit can make a Normal move. When doing so, your unit must end that move as close as possible to the closest objective marker."},
	"first-concern": {"id": "000010452003", "name": "FIRST CONCERN", "cost": 1, "turn": "your", "phase": "shooting", "detachment": "hearthfyre-arsenal", "description": "WHEN: Your Shooting phase, just after a Brôkhyr, Ironkin Steeljacks or Arkanyst Evaluator unit from your army has shot. TARGET: That BRÔKHYR , IRONKIN STEELJACKS or ARKANYST EVALUATOR unit. EFFECT: If your unit Remained Stationary in your Movement phase this turn, it can make a Normal move."},
	"preventative-purge": {"id": "000010452006", "name": "PREVENTATIVE PURGE", "cost": 1, "turn": "opponent", "phase": "movement", "detachment": "hearthfyre-arsenal", "description": "WHEN: Your opponent’s Movement phase, just after an enemy unit ends a Fall Back move. TARGET: One Brôkhyr Thunderkyn or Ironkin Steeljacks unit from your army. EFFECT: Your unit can shoot as if it were your Shooting phase. When doing so, models in your unit can only target that enemy unit (and only if it is an eligible target) and each time a model in your unit makes an attack, subtract 1 from the Hit roll."},
	"delayed-fire-rounds": {"id": "000010452004", "name": "DELAYED-FIRE ROUNDS", "cost": 1, "turn": "your", "phase": "shooting", "detachment": "hearthfyre-arsenal", "description": "WHEN: Your Shooting phase, just after a Brôkhyr, Ironkin Steeljacks or Arkanyst Evaluator unit from your army has shot. TARGET: That BRÔKHYR , IRONKIN STEELJACKS or ARKANYST EVALUATOR unit. EFFECT: Select one enemy unit (excluding MONSTERS and VEHICLES ) hit by one or more of those attacks. Until the start of your next Shooting phase, each time that enemy unit makes a Normal, Advance or Fall Back move, roll one D6 for each model in that unit: for each 1, that unit suffers 1 mortal wound (to a maximum of 6 mortal wounds)."},
	# Mercenary Oathband (000001137)
	"grand-artifice": {"id": "000010709004", "name": "GRAND ARTIFICE", "cost": 1, "turn": "your", "phase": "movement", "detachment": "mercenary-oathband", "description": "WHEN: Your Movement phase, just after a LEAGUES OF VOTANN unit from your army Falls Back. TARGET: That LEAGUES OF VOTANN unit. EFFECT: Until the end of the turn, your unit is eligible to shoot and declare a charge in a turn in which it Fell Back."},
	"auxiliary-contract": {"id": "000010709002", "name": "AUXILIARY CONTRACT", "cost": 1, "turn": "either", "phase": "shooting_or_fight", "detachment": "mercenary-oathband", "description": "WHEN: Your Shooting phase or the Fight phase. TARGET: One Leagues of Votann Infantry or Leagues of Votann Mounted unit from your army that has not been selected to shoot or fight this phase. EFFECT: Until the end of the phase, weapons equipped by models in your unit have the [PRECISION] ability."},
	"new-horizons": {"id": "000010709006", "name": "NEW HORIZONS", "cost": 1, "turn": "opponent", "phase": "fight", "detachment": "mercenary-oathband", "description": "WHEN: End of your opponent’s Fight phase. TARGET: One Leagues of Votann Infantry unit from your army that is not within Engagement range of one or more enemy units and one friendly Transport it is able to embark within. EFFECT: If your LEAGUES OF VOTANN unit is wholly within 6\" of that TRANSPORT , it can embark within it."},
	"mobile-exploitation": {"id": "000010709007", "name": "MOBILE EXPLOITATION", "cost": 1, "turn": "opponent", "phase": "fight", "detachment": "mercenary-oathband", "description": "WHEN: End of your opponent’s Fight phase. TARGET: One Hernkyn unit from your army that is not within Engagement Range of one or more enemy units. Alternatively, you can spend 2YP and target up to two HERNKYN units from your army that are not within Engagement Range of one or more enemy units instead. EFFECT: Remove your units from the battlefield and place them into Strategic Reserves."},
	"optimal-expenditure": {"id": "000010709003", "name": "OPTIMAL EXPENDITURE", "cost": 1, "turn": "either", "phase": "fight", "detachment": "mercenary-oathband", "description": "WHEN: The Fight phase. TARGET: One Leagues of Votann Infantry unit from your army that has not been selected to fight this phase. EFFECT: Each time you use this Stratagem, you can spend 3YP. Until the end of the phase, each time a model in your unit makes an attack, re-roll a Hit roll of 1 and re-roll a Wound roll of 1. If you spent YP during this usage of this Stratagem, you can re-roll a Hit roll of 1 and re-roll the Wound roll instead."},
	"privateer-arsenal": {"id": "000010709005", "name": "PRIVATEER ARSENAL", "cost": 1, "turn": "your", "phase": "shooting", "detachment": "mercenary-oathband", "description": "WHEN: Your Shooting phase. TARGET: One Leagues of Votann Infantry unit from your army that has not been selected to shoot this phase. EFFECT: Each time you use this Stratagem, you can spend 3YP. Until the end of the phase, each time a model in your unit makes an attack, re-roll a Hit roll of 1 and re-roll a Wound roll of 1. If you spent YP during this usage of this Stratagem, you can re-roll the Hit roll and re-roll a Wound roll of 1 instead."},
	# Armoured Trailblazers (000001194)
	"built-to-last": {"id": "000011057004", "name": "BUILT TO LAST", "cost": 1, "turn": "opponent", "phase": "shooting_or_fight", "detachment": "armoured-trailblazers", "description": "WHEN: Your opponent’s Shooting phase, when an enemy unit targets a friendly SAGITAUR unit. TARGET: That SAGITAUR unit. EFFECT: Ranged attacks that target your unit with a S greater than your unit’s T have -1 to wound rolls."},
	"coordinated-crossfire": {"id": "000011057002", "name": "COORDINATED CROSSFIRE", "cost": 1, "turn": "your", "phase": "shooting", "detachment": "armoured-trailblazers", "description": "WHEN: Start of your Shooting phase. TARGET: Up to two friendly SAGITAUR units. EFFECT: Select one enemy unit. Your units’ ranged attacks that target that enemy unit can: Re-roll hit rolls of 1. Re-roll wound rolls of 1."},
	"outflanking-armour": {"id": "000011057003", "name": "OUTFLANKING ARMOUR", "cost": 1, "turn": "opponent", "phase": "movement", "detachment": "armoured-trailblazers", "description": "WHEN: End of your opponent’s Movement phase, from the second battle round onwards. TARGET: Up to two friendly SAGITAUR units in strategic reserves. EFFECT: Your units each make an ingress move."},
	# Farseekers (000001195)
	"no-shot-wasted": {"id": "000011061003", "name": "NO SHOT WASTED", "cost": 1, "turn": "your", "phase": "shooting", "detachment": "farseekers", "description": "WHEN: Your Shooting phase, when a friendly HERNKYN unit is selected to shoot. TARGET: That HERNKYN unit. EFFECT: Your unit’s ranged attacks have [LETHAL HITS]."},
	"economy-of-motion": {"id": "000011061004", "name": "ECONOMY OF MOTION", "cost": 1, "turn": "opponent", "phase": "movement", "detachment": "farseekers", "description": "WHEN: Your opponent’s Movement phase, when an enemy unit ends a move within 8\" of a friendly unengaged PIONEERS unit. TARGET: That PIONEERS unit. EFFECT: Your unit can make a normal move of up to D3+3\"."},
	"scornful-analysis": {"id": "000011061002", "name": "SCORNFUL ANALYSIS", "cost": 1, "turn": "your", "phase": "shooting", "detachment": "farseekers", "description": "WHEN: Start of your Shooting phase. TARGET: One friendly HERNKYN unit. EFFECT: Select one visible enemy unit within 12\" of your unit. Friendly LEAGUES OF VOTANN units’ attacks that target that enemy unit have [IGNORES COVER]."},
	# Hearthguard Covenant (000001196)
	"hearthguard-covenant-materialisation-matrices": {"id": "000011065004", "name": "MATERIALISATION MATRICES", "cost": 1, "turn": "your", "phase": "movement", "detachment": "hearthguard-covenant", "description": "WHEN: Your Movement phase, when a friendly EINHYR HEARTHGUARD unit with Deep Strike is selected to make an ingress move. TARGET: That EINHYR HEARTHGUARD unit. EFFECT: Your unit can be set up anywhere on the battlefield that is more than 6\" horizontally from all enemy units, even if that is within your opponent’s deployment zone. Your unit is not eligible to declare a charge until the end of the turn."},
	"hearthguard-covenant-brekkeknots": {"id": "000011065002", "name": "BRËKKEKNOTS", "cost": 1, "turn": "either", "phase": "shooting_or_fight", "detachment": "hearthguard-covenant", "description": "WHEN: Your opponent’s Shooting phase or the Fight phase, when an enemy unit targets a friendly EINHYR HEARTHGUARD unit. TARGET: That EINHYR HEARTHGUARD unit. EFFECT: Your unit has 4+ InSv."},
	"hearthguard-covenant-fury-of-the-hearth": {"id": "000011065003", "name": "FURY OF THE HEARTH", "cost": 1, "turn": "your", "phase": "shooting", "detachment": "hearthguard-covenant", "description": "WHEN: Your Shooting phase, when a friendly EINHYR HEARTHGUARD unit is selected to shoot. TARGET: That EINHYR HEARTHGUARD unit. EFFECT: Your unit’s ranged attacks have: +1 S . If you spend 1 YP , [SUSTAINED HITS 1]."},}

# ---------------------------------------------------------------------------
# State and lifecycle (rules_module adapter for FactionRegistry)
# ---------------------------------------------------------------------------

static func _ensure_subdict(parent: Dictionary, key: String) -> Dictionary:
	var val: Variant = parent.get(key)
	if not val is Dictionary:
		parent[key] = {}
	return parent[key]

static func _ensure_state(state: Dictionary) -> Dictionary:
	if not state.has("votann") or not state.votann is Dictionary:
		state.votann = {}
	var votann: Dictionary = state.votann
	for key: String in ["owners", "detachments", "yield_points", "efficiency_modes", "used", "mercenary_mode"]:
		if not votann.has(key):
			votann[key] = [] if key == "owners" else {}
	var secondary := _ensure_subdict(votann, "secondary")
	for key: String in ["buffs", "assailed", "pinned", "hf_gain", "move_bonus"]:
		_ensure_subdict(secondary, key)
	return secondary

static func is_votann_model(unit: Dictionary) -> bool:
	if str(unit.get("definition_id", "")).contains(":leagues-of-votann:"):
		return true
	for kw: Variant in unit.get("keywords", []):
		if str(kw).strip_edges().to_upper() == "LEAGUES OF VOTANN":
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
		if is_votann_model(unit):
			found = true
		else:
			return false
	return found

static func enable(state: Dictionary, detachments_by_owner: Dictionary = {}) -> Dictionary:
	if state.has("error"):
		return state
	_ensure_state(state)
	var votann: Dictionary = state.votann
	for owner in [1, 2]:
		if not detachments_by_owner.has(owner) and not detachments_by_owner.has(str(owner)) and not is_faction_player(state, owner):
			continue
		var requested: Variant = detachments_by_owner.get(owner, detachments_by_owner.get(str(owner), votann.detachments.get(owner, DETACHMENT_ID)))
		var req_ids: Array[String] = DetachmentStateScript.normalize_ids(requested)
		var chosen := (req_ids[0] if not req_ids.is_empty() else str(requested)).strip_edges().to_lower()
		if chosen.is_empty() or not DETACHMENTS.has(chosen):
			chosen = DETACHMENT_ID
		if req_ids.size() > 1:
			DetachmentStateScript.register_owner_detachments(state, owner, req_ids)
		votann.detachments[owner] = chosen
		if owner not in votann.owners:
			votann.owners.append(owner)
		if not votann.yield_points.has(owner):
			votann.yield_points[owner] = 0
		if not votann.efficiency_modes.has(owner):
			votann.efficiency_modes[owner] = MODE_HOSTILE
		var all_dets := DetachmentStateScript.owner_detachments(state, owner, chosen)
		if "mercenary-oathband" in all_dets and not votann.mercenary_mode.has(owner):
			votann.mercenary_mode[owner] = MODE_HOSTILE
		if not state.has("detachments") or not state.detachments is Dictionary:
			state.detachments = {}
		state.detachments[owner] = chosen
		for det_id: String in all_dets:
			if det_id in SUPPORTED_DETACHMENT_CAPABILITIES and DETACHMENTS.has(det_id):
				Capabilities.admit(state, det_id, str(DETACHMENTS[det_id].get("source_id", ID)))
	votann.owners.sort()
	return state

static func enabled(state: Dictionary) -> bool:
	var votann: Variant = state.get("votann")
	return votann is Dictionary and not (votann.get("owners", []) as Array).is_empty()

static func player_enabled(state: Dictionary, player: int) -> bool:
	return enabled(state) and int(player) in state.votann.get("owners", [])

static func detachment_for(state: Dictionary, player: int) -> String:
	if not enabled(state):
		return ""
	return str(state.votann.get("detachments", {}).get(player, DETACHMENT_ID))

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
	return detachment_for(state, int(raw) if raw is int else 1)

static func _slug(unit: Dictionary) -> String:
	var def_id := str(unit.get("definition_id", ""))
	return def_id.get_slice(":", 3) if def_id.count(":") >= 3 else ""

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

static func _squad_owner(state: Dictionary, squad: int) -> int:
	return int(state.get("squads", {}).get(squad, {}).get("owner", -1))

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

static func _squad_has_slug(state: Dictionary, squad: int, slug: String) -> bool:
	for model: int in _living_squad_models(state, squad):
		if _slug(state.units[model]) == slug:
			return true
	return false

static func _squad_has_enhancement(state: Dictionary, squad: int, enhancement_id: String) -> bool:
	if not state.get("squads", {}).has(squad):
		return false
	if str(state.squads[squad].get("enhancement_id", "")) == enhancement_id:
		return true
	for model: int in _living_squad_models(state, squad):
		var value := str(state.units[model].get("enhancement_id", state.units[model].get("enhancement", "")))
		if value == enhancement_id:
			return true
	return false

static func _phase_key(state: Dictionary) -> String:
	return "%d:%s" % [int(state.get("turn", 1)), str(state.get("phase", ""))]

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

# ---------------------------------------------------------------------------
# Enhancement eligibility and Battleline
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
	if enhancement_id == "iron-ambassador":
		allowed = ["kahl", "einhyr-champion"]
	if not allowed.is_empty() and slug not in allowed:
		return false
	for kw: Variant in keywords:
		if str(kw).strip_edges().to_upper() == "EPIC HERO":
			return false
	return true

static func grants_battleline(detachment_id: String, slug: String) -> bool:
	return detachment_id == "delve-assault-shift" and slug == "cthonian-beserks"

static func grants_battleline_for_slug(detachment_id: String, slug: String) -> bool:
	return grants_battleline(detachment_id, slug)

static func unit_has_battleline(state: Dictionary, squad: int) -> bool:
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner):
		return false
	for model: int in _living_squad_models(state, squad):
		if _model_has_keyword(state.units[model], "BATTLELINE"):
			return true
		for det_id: String in detachments_for(state, owner):
			if grants_battleline(det_id, _slug(state.units[model])):
				return true
	return false

# ---------------------------------------------------------------------------
# Detachment rules
# ---------------------------------------------------------------------------

static func assail_target(state: Dictionary, attacker_squad: int, target_squad: int) -> Dictionary:
	var owner := _squad_owner(state, attacker_squad)
	if not player_enabled(state, owner) or not has_detachment(state, owner, "persecution-prospect"):
		return {"error": "Guerrilla Adepts requires the Persecution Prospect detachment."}
	if not state.get("squads", {}).has(target_squad) or _squad_owner(state, target_squad) == owner:
		return {"error": "Guerrilla Adepts selects one enemy unit."}
	if _squad_has_keyword(state, target_squad, "MONSTER") or _squad_has_keyword(state, target_squad, "VEHICLE"):
		return {"error": "Guerrilla Adepts excludes MONSTER and VEHICLE units."}
	var secondary := _ensure_state(state)
	var was_assailed := is_assailed(state, target_squad)
	secondary.assailed[target_squad] = {"turn": int(state.get("turn", 1)), "owner": owner}
	if was_assailed:
		secondary.pinned[target_squad] = {"turn": int(state.get("turn", 1)), "owner": owner}
	return {"error": "", "assailed": true, "pinned": was_assailed}

static func is_assailed(state: Dictionary, squad: int) -> bool:
	if not state.get("squads", {}).has(squad):
		return false
	var rec: Dictionary = state.get("votann", {}).get("secondary", {}).get("assailed", {}).get(squad, {})
	return not rec.is_empty() and int(rec.get("turn", -1)) >= int(state.get("turn", 0)) - 1

static func is_pinned(state: Dictionary, squad: int) -> bool:
	if not state.get("squads", {}).has(squad):
		return false
	var rec: Dictionary = state.get("votann", {}).get("secondary", {}).get("pinned", {}).get(squad, {})
	return not rec.is_empty() and int(rec.get("turn", -1)) >= int(state.get("turn", 0)) - 1

static func unit_has_deep_strike(state: Dictionary, squad: int) -> bool:
	if not state.get("squads", {}).has(squad):
		return false
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner):
		return false
	return has_detachment(state, owner, "delve-assault-shift") and _squad_has_keyword(state, squad, "CTHONIAN BESERKS")

static func scouts_inches(state: Dictionary, squad: int) -> int:
	if not state.get("squads", {}).has(squad):
		return 0
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner) or not has_detachment(state, owner, "armoured-trailblazers"):
		return 0
	return 6 if _squad_has_keyword(state, squad, "SAGITAUR") else 0

static func mercenary_mode(state: Dictionary, player: int) -> String:
	if not player_enabled(state, player) or not has_detachment(state, player, "mercenary-oathband"):
		return ""
	return str(state.votann.get("mercenary_mode", {}).get(player, MODE_HOSTILE))

static func switch_mercenary_mode(state: Dictionary, player: int) -> Dictionary:
	if not player_enabled(state, player) or not has_detachment(state, player, "mercenary-oathband"):
		return {"error": "Ruthless Reinvestment requires the Mercenary Oathband detachment."}
	if str(state.get("phase", "")) != "command":
		return {"error": "Ruthless Reinvestment is used at the end of your Command phase."}
	var current := int(state.votann.yield_points.get(player, 0))
	if current < 3:
		return {"error": "Ruthless Reinvestment requires 3YP."}
	_ensure_state(state)
	state.votann.yield_points[player] = current - 3
	var mode := mercenary_mode(state, player)
	var next := MODE_FORTIFY if mode == MODE_HOSTILE else MODE_HOSTILE
	state.votann.mercenary_mode[player] = next
	state.votann.efficiency_modes[player] = next
	return {"error": "", "mode": next, "yp": int(state.votann.yield_points[player])}

static func heartfyre_end_command(state: Dictionary) -> void:
	var secondary := _ensure_state(state)
	var turn := int(state.get("turn", 1))
	for owner_var: Variant in state.votann.get("owners", []):
		var owner := int(owner_var)
		if not has_detachment(state, owner, "hearthfyre-arsenal"):
			continue
		var guard_key := "%d:%d" % [owner, turn]
		if secondary.hf_gain.has(guard_key):
			continue
		var gained := 0
		for objective: Variant in state.get("mission", {}).get("objectives", []):
			if not objective is Dictionary or int(objective.get("controller", 0)) != owner:
				continue
			if _objective_in_own_dz(objective, owner):
				continue
			for model: int in _living_squad_models_of(state, owner):
				if int(state.units[model].get("embarked_transport", -1)) >= 0:
					continue
				if _model_has_keyword(state.units[model], "IRON-MASTER") or _model_has_keyword(state.units[model], "MEMNYR"):
					if Objectives.in_range(state.units[model], objective):
						gained += 1
						break
		gained = mini(gained, 2)
		if gained > 0:
			state.votann.yield_points[owner] = int(state.votann.yield_points.get(owner, 0)) + gained
		secondary.hf_gain[guard_key] = gained

static func _living_squad_models_of(state: Dictionary, owner: int) -> Array[int]:
	var result: Array[int] = []
	for model: int in state.get("units", {}):
		var unit: Dictionary = state.units[model]
		if int(unit.get("owner", -1)) == owner and int(unit.get("wounds", 0)) > 0:
			result.append(model)
	result.sort()
	return result

static func _objective_in_own_dz(objective: Dictionary, player: int) -> bool:
	if bool(objective.get("in_deployment_zone", false)) and int(objective.get("deployment_zone_owner", 0)) == player:
		return true
	var zone := str(objective.get("zone", ""))
	if player == 1 and zone in ["p1_dz", "own_dz"]:
		return true
	if player == 2 and zone in ["p2_dz", "own_dz"]:
		return true
	return bool(objective.get("in_p%d_deployment_zone" % player, false))

static func spend_optimal_application(state: Dictionary, squad: int) -> Dictionary:
	var secondary := _ensure_state(state)
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner) or not has_detachment(state, owner, "hearthfyre-arsenal"):
		return {"error": "Optimal Application requires the Hearthfyre Arsenal detachment."}
	if str(state.get("phase", "")) != "shooting":
		return {"error": "Optimal Application is spent when a unit is selected to shoot."}
	if not (_squad_has_keyword(state, squad, "BROKHYR") or _squad_has_keyword(state, squad, "IRONKIN STEELJACKS") or _squad_has_keyword(state, squad, "ARKANYST EVALUATOR")):
		return {"error": "Optimal Application targets a Brôkhyr, Ironkin Steeljacks or Arkanyst Evaluator unit."}
	var current := int(state.votann.yield_points.get(owner, 0))
	if current < 1:
		return {"error": "Optimal Application requires 1YP."}
	state.votann.yield_points[owner] = current - 1
	_ensure_subdict(secondary.buffs, "optimal-application")[squad] = {"turn": int(state.get("turn", 1)), "phase_key": _phase_key(state), "owner": owner}
	return {"error": "", "yp": int(state.votann.yield_points[owner])}

# ---------------------------------------------------------------------------
# FactionRegistry hooks
# ---------------------------------------------------------------------------

static func hit_bonus(state: Dictionary, squad: int, _model: int, target_squad: int, melee: bool) -> int:
	if melee or not state.get("squads", {}).has(squad):
		return 0
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner):
		return 0
	if has_detachment(state, owner, "farseekers") and _squad_has_keyword(state, squad, "HERNKYN") \
			and not EffectDescriptorEngine.is_authoritative("farseekers-hit"):
		if _distance_to_squad(state, squad, target_squad) <= 12.0 + Geometry.EPSILON:
			return 1
	return 0

static func hit_reroll(state: Dictionary, squad: int, _model: int, target_squad: int, melee: bool, _weapon_keywords: Dictionary = {}) -> String:
	if not state.get("squads", {}).has(squad):
		return "none"
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner):
		return "none"
	if _buff_active(state, squad, "huntrs-mark"):
		return "ones"
	if _buff_matches(state, squad, "ranger-tactics", target_squad):
		if is_assailed(state, target_squad) or _squad_has_keyword(state, squad, "HERNKYN"):
			return "all" if is_assailed(state, target_squad) else "ones"
		return "none"
	if _buff_matches(state, squad, "coordinated-crossfire", target_squad):
		return "ones"
	if _buff_matches(state, squad, "illuminated-priority", target_squad) and _squad_has_keyword(state, squad, "INFANTRY"):
		return "ones"
	if _buff_active(state, squad, "optimal-application") and not melee:
		return "ones"
	if _buff_active(state, squad, "optimal-expenditure") or _buff_active(state, squad, "privateer-arsenal"):
		return "all" if int(_buff(state, squad, "optimal-expenditure").get("spent_yp", 0)) + int(_buff(state, squad, "privateer-arsenal").get("spent_yp", 0)) > 0 else "ones"
	return "none"

static func wound_reroll(state: Dictionary, squad: int, _model: int, target_squad: int, melee: bool) -> String:
	if not state.get("squads", {}).has(squad):
		return "none"
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner):
		return "none"
	if _buff_active(state, squad, "huntrs-mark"):
		return "ones"
	if not melee and has_detachment(state, owner, "hearthguard-covenant") \
			and not EffectDescriptorEngine.is_authoritative("hearthguard-wound-reroll"):
		if _squad_has_keyword(state, squad, "KÂHL") or _squad_has_keyword(state, squad, "EINHYR CHAMPION") or _squad_has_keyword(state, squad, "EINHYR HEARTHGUARD") or _squad_has_keyword(state, squad, "ÛTHAR THE DESTINED"):
			if _distance_to_squad(state, squad, target_squad) <= 9.0 + Geometry.EPSILON:
				return "ones"
	if _buff_matches(state, squad, "exposed-flaws", target_squad):
		if is_assailed(state, target_squad) or int(_buff(state, squad, "exposed-flaws").get("spent_yp", 0)) > 0:
			return "all"
		return "ones"
	if _buff_active(state, squad, "cyberstimm-infusion"):
		return "all" if int(_buff(state, squad, "cyberstimm-infusion").get("spent_yp", 0)) > 0 else "ones"
	if _buff_matches(state, squad, "coordinated-crossfire", target_squad):
		return "ones"
	if _buff_active(state, squad, "optimal-expenditure") or _buff_active(state, squad, "privateer-arsenal"):
		return "all" if int(_buff(state, squad, "optimal-expenditure").get("spent_yp", 0)) + int(_buff(state, squad, "privateer-arsenal").get("spent_yp", 0)) > 0 else "ones"
	return "none"

static func attacker_wound_modifier(_state: Dictionary, _squad: int, _model: int, _target_squad: int, _melee: bool) -> int:
	return 0

static func defender_wound_modifier(state: Dictionary, target_squad: int, strength: int, toughness: int, _melee: bool) -> int:
	if strength <= toughness:
		return 0
	if _buff_active(state, target_squad, "built-to-last") or _buff_active(state, target_squad, "weavewerke-buttress"):
		return -1
	return 0

static func defender_hit_modifier(state: Dictionary, target_squad: int, melee: bool) -> int:
	if melee:
		return 0
	return 0

static func unit_has_stealth(state: Dictionary, target_squad: int) -> bool:
	return _buff_active(state, target_squad, "dispersed-formation")

static func unit_has_cover(state: Dictionary, target_squad: int) -> bool:
	return _buff_active(state, target_squad, "dispersed-formation")

static func invulnerable_save_override(state: Dictionary, unit: Dictionary, _melee: bool) -> int:
	var squad := int(unit.get("squad", -1))
	if _buff_active(state, squad, "brekkeknots") or _buff_active(state, squad, "hearthguard-covenant-brekkeknots"):
		return 4
	return 0

static func ignores_hit_wound_modifiers(state: Dictionary, squad: int, _melee: bool) -> bool:
	return _buff_active(state, squad, "unwavering-accuracy")

static func ignores_bs_modifiers(state: Dictionary, squad: int, _melee: bool) -> bool:
	return _buff_active(state, squad, "unwavering-accuracy")

static func move_penalty(state: Dictionary, squad: int) -> float:
	return -2.0 if is_pinned(state, squad) else 0.0

static func charge_modifier(state: Dictionary, squad: int) -> int:
	return -2 if is_pinned(state, squad) else 0

static func move_bonus(state: Dictionary, squad: int) -> float:
	if not _buff_active(state, squad, "augmented-assault"):
		return 0.0
	return float(int(_buff(state, squad, "augmented-assault").get("spent_yp", 0)))

static func shoot_after_fallback(state: Dictionary, squad: int) -> bool:
	return _buff_active(state, squad, "inexorable-efficiency") or _buff_active(state, squad, "grand-artifice") \
		or _buff_active(state, squad, "unyielding-aggression") or _buff_active(state, squad, "ordered-retreat")

static func charge_after_fallback(state: Dictionary, squad: int) -> bool:
	return _buff_active(state, squad, "grand-artifice") \
		or _buff_active(state, squad, "unyielding-aggression") or _buff_active(state, squad, "ordered-retreat")

static func charge_after_advance(state: Dictionary, squad: int) -> bool:
	return _buff_active(state, squad, "augmented-assault")

static func apply_weapon_bonuses(state: Dictionary, squad: int, model: int, target: int, melee: bool, profile: Dictionary) -> void:
	if not state.get("units", {}).has(model):
		return
	var unit: Dictionary = state.units[model]
	if not is_votann_model(unit):
		return
	var owner := int(unit.get("owner", -1))
	if not player_enabled(state, owner):
		return
	var kw: Dictionary = profile.get("keywords", {})
	if not melee:
		if has_detachment(state, owner, "brandfast-oathband") and _squad_has_keyword(state, squad, "INFANTRY"):
			for transport: Variant in state.get("squads", {}):
				if int(transport) == squad or _squad_owner(state, int(transport)) != owner:
					continue
				if not _squad_has_keyword(state, int(transport), "TRANSPORT"):
					continue
				if _wholly_within(state, squad, int(transport), 6.0):
					kw["sustained-hits"] = maxi(int(kw.get("sustained-hits", 0)), 1)
					break
		if _buff_active(state, squad, "no-shot-wasted") and _squad_has_keyword(state, squad, "HERNKYN"):
			kw["lethal-hits"] = true
		if _buff_matches(state, squad, "fury-of-the-hearth", target):
			profile["strength"] = int(profile.get("strength", 0)) + 1
			if int(_buff(state, squad, "fury-of-the-hearth").get("spent_yp", 0)) > 0:
				kw["sustained-hits"] = maxi(int(kw.get("sustained-hits", 0)), 1)
		if _buff_active(state, squad, "ancestral-sentence"):
			kw["sustained-hits"] = maxi(int(kw.get("sustained-hits", 0)), 1)
		if _buff_matches(state, squad, "scornful-analysis", target):
			kw["ignores-cover"] = true
		if _buff_active(state, squad, "superior-craftsmanship") and (_squad_has_keyword(state, target, "MONSTER") or _squad_has_keyword(state, target, "VEHICLE")):
			if profile.get("damage") is int:
				profile["damage"] = int(profile.get("damage", 1)) + 1
		if _buff_matches(state, squad, "honour-of-the-hold", target):
			var ap_bonus := 2 if int(_buff(state, squad, "honour-of-the-hold").get("spent_yp", 0)) > 0 else 1
			profile["ap"] = int(profile.get("ap", 0)) - ap_bonus
	if _buff_active(state, squad, "auxiliary-contract"):
		kw["precision"] = true
	if _buff_active(state, squad, "optimal-application"):
		pass
	profile["keywords"] = kw

static func _wholly_within(state: Dictionary, squad: int, anchor: int, distance: float) -> bool:
	for model: int in _living_squad_models(state, squad, true):
		var nearest := INF
		for anchor_model: int in _living_squad_models(state, anchor, true):
			nearest = minf(nearest, Geometry.edge(state.units[model], state.units[anchor_model]))
		if nearest > distance + Geometry.EPSILON:
			return false
	return true

static func end_turn(state: Dictionary) -> void:
	if not enabled(state):
		return
	var secondary := _ensure_state(state)
	var turn := int(state.get("turn", 1))
	for key: String in ["buffs", "assailed", "pinned", "move_bonus"]:
		var table: Dictionary = secondary[key]
		for entry: Variant in table.keys():
			if int(table[entry].get("turn", -1)) < turn:
				table.erase(entry)

static func end_command(state: Dictionary) -> void:
	if not enabled(state):
		return
	heartfyre_end_command(state)

# ---------------------------------------------------------------------------
# Stratagems
# ---------------------------------------------------------------------------

const YP_STRATAGEMS := {
	"exposed-flaws": 2, "ranger-tactics": 0, "claimstaker-reflex": 2, "adaptable-avarice": 0,
	"cyberstimm-infusion": 2, "tectonic-fracture": 2, "augmented-assault": 2, "wall-of-steel": 2,
	"vengeance-flare": 2, "optimal-expenditure": 3, "privateer-arsenal": 3, "mobile-exploitation": 2,
}

static func _phase_matches(required: String, phase: String) -> bool:
	if required == "any" or required == phase:
		return true
	for part: String in required.split("_or_"):
		if part == phase:
			return true
	return false

static func _buff(state: Dictionary, squad: int, stratagem_id: String) -> Dictionary:
	if not enabled(state):
		return {}
	return state.votann.get("secondary", {}).get("buffs", {}).get(stratagem_id, {}).get(squad, {})

static func _buff_active(state: Dictionary, squad: int, stratagem_id: String) -> bool:
	var rec := _buff(state, squad, stratagem_id)
	if rec.is_empty():
		return false
	return str(rec.get("phase_key", "")) == _phase_key(state) or int(rec.get("turn", -1)) == int(state.get("turn", -2))

static func _buff_matches(state: Dictionary, squad: int, stratagem_id: String, target_squad: int) -> bool:
	if not _buff_active(state, squad, stratagem_id):
		return false
	var rec := _buff(state, squad, stratagem_id)
	var stored := int(rec.get("target", -2))
	return stored == -2 or stored == target_squad

static func can_use_stratagem(state: Dictionary, player: int, squad: int, stratagem_id: String) -> String:
	if not player_enabled(state, player):
		return "Votann detachment rules are not enabled for this player."
	if not STRATAGEMS.has(stratagem_id):
		return "Unknown Leagues of Votann stratagem."
	var spec: Dictionary = STRATAGEMS[stratagem_id]
	if not has_detachment(state, player, str(spec.detachment)):
		return "%s requires the %s detachment." % [str(spec.name), str(spec.detachment).capitalize()]
	if not state.get("squads", {}).has(squad) or _squad_owner(state, squad) != player:
		return "Select a valid friendly unit."
	if not _phase_matches(str(spec.phase), str(state.get("phase", ""))):
		return "%s can only be used in the %s phase." % [str(spec.name), str(spec.phase).replace("_", " ").capitalize()]
	if int(state.get("cp", {}).get(player, 0)) < int(spec.cost):
		return "Not enough CP (%d required)." % int(spec.cost)
	var used_key := "%d:%s:%d" % [player, stratagem_id, int(state.get("turn", 0))]
	if state.votann.get("used", {}).has(used_key):
		return "%s has already been used this turn." % str(spec.name)
	return ""

static func activate_stratagem(state: Dictionary, stratagem_id: String, squad: int, params: Dictionary = {}) -> Dictionary:
	if not STRATAGEMS.has(stratagem_id):
		return {"error": "Unknown Leagues of Votann stratagem: " + stratagem_id}
	var owner := _squad_owner(state, squad)
	var err := can_use_stratagem(state, owner, squad, stratagem_id)
	if not err.is_empty():
		return {"error": err}
	var spec: Dictionary = STRATAGEMS[stratagem_id]
	var cp_cost := int(spec.cost)
	if not bool(params.get("skip_cp", false)):
		state.cp[owner] = int(state.cp.get(owner, 0)) - cp_cost
	state.votann.used["%d:%s:%d" % [owner, stratagem_id, int(state.get("turn", 0))]] = true
	var spent_yp := 0
	if YP_STRATAGEMS.has(stratagem_id) and bool(params.get("spend_yp", false)):
		spent_yp = int(YP_STRATAGEMS[stratagem_id])
		if stratagem_id == "augmented-assault":
			spent_yp = clampi(int(params.get("yp", 2)), 0, 2)
		if spent_yp > 0:
			if int(state.votann.yield_points.get(owner, 0)) < spent_yp:
				return {"error": "Not enough Yield Points (%d required)." % spent_yp}
			state.votann.yield_points[owner] = int(state.votann.yield_points[owner]) - spent_yp
	var secondary := _ensure_state(state)
	_ensure_subdict(secondary.buffs, stratagem_id)[squad] = {
		"turn": int(state.get("turn", 1)), "phase_key": _phase_key(state), "owner": owner,
		"target": int(params.get("target_squad", -2)), "spent_yp": spent_yp,
	}
	var result := {"error": "", "ok": true, "cp_spent": cp_cost if not bool(params.get("skip_cp", false)) else 0, "yp_spent": spent_yp}
	match stratagem_id:
		"hidden-accessways", "mobile-exploitation":
			_place_in_reserves(state, squad)
			result["strategic_reserves"] = true
		"adaptable-avarice":
			state.votann.efficiency_modes[owner] = MODE_HOSTILE
			state.votann.mercenary_mode[owner] = MODE_HOSTILE
		"frontier-momentum":
			result["advance_override"] = 6
		"augmented-assault":
			result["move_bonus"] = spent_yp
		"fury-of-the-hearth", "hearthguard-covenant-fury-of-the-hearth":
			result["strength"] = 1
		"outflanking-armour":
			result["ingress"] = true
	return result

const STRATAGEM_IMMEDIATES := {
	"opportunistic-escalation": {"move_allowance": "D6"},
	"economy-of-motion": {"move_allowance": "D3+3"},
	"materialisation-matrices": {"setup_anywhere": true, "setup_exclusion": 6, "setup_no_charge": true},
	"hearthguard-covenant-materialisation-matrices": {"setup_anywhere": true, "setup_exclusion": 6, "setup_no_charge": true},
}

static func _place_in_reserves(state: Dictionary, squad: int) -> void:
	state.squads[squad].in_reserves = true
	for model: int in _living_squad_models(state, squad, true):
		state.units[model].on_battlefield = false
		state.units[model].in_reserves = true
	if state.has("unit_abilities") and state.unit_abilities.has("reserves"):
		state.unit_abilities.reserves[squad] = {"cost": int(state.squads[squad].get("training_cost", 0)), "source": "votann-secondary", "deep_strike": false}
