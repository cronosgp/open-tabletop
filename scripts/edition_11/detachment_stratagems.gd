extends RefCounted
const Families = preload("res://scripts/edition_11/detachment_stratagem_families.gd")
const ChapterStratagems = preload("res://scripts/edition_11/marine_chapter_stratagems.gd")
const SpaceMarines = preload("res://scripts/edition_11/detachment_stratagem_space_marines.gd")
const Reactions = preload("res://scripts/edition_11/detachment_stratagem_reactions.gd")
## Script object handed to the family module. A self-preload would create a graph cycle,
## so it is resolved lazily through the resource cache instead.
static var _facade_ref: Variant = null


static func _facade() -> Variant:
	if _facade_ref == null:
		_facade_ref = load("res://scripts/edition_11/detachment_stratagems.gd")
	return _facade_ref
## Current e11 detachment stratagem effects, enabled only for the selected local detachment scope.
const A = preload("res://scripts/edition_11/unit_abilities.gd")
const Doctrines = preload("res://scripts/edition_11/combat_doctrines.gd")
const AbilityCatalog = preload("res://scripts/edition_11/unit_ability_catalog.gd")
const G = preload("res://scripts/edition_11/contact_movement.gd")
const BaseGeometry = preload("res://scripts/edition_11/base_geometry.gd")
const Marines = preload("res://scripts/edition_11/oath_of_moment.gd")
const Registry = preload("res://scripts/edition_11/capabilities.gd")
const TemplarVows = preload("res://scripts/edition_11/templar_vows.gd")
const MarineProfiles = preload("res://scripts/edition_11/current_reference_marine_profiles.gd")
const ChapterRules = preload("res://scripts/edition_11/chapter_rules.gd")
const Morale = preload("res://scripts/edition_11/morale.gd")
const Reanimation = preload("res://scripts/edition_11/reanimation_protocols.gd")
const RandomStat = preload("res://scripts/edition_11/random_characteristic.gd")
const Objectives = preload("res://scripts/edition_11/objectives.gd")
const Terrain = preload("res://scripts/edition_11/terrain.gd")
const CrusadeAncient = preload("res://scripts/edition_11/crusade_ancient.gd")
const WatchCaptainArtemis = preload("res://scripts/edition_11/watch_captain_artemis.gd")
const ID := "gladius-awakened-stratagems-11e-v15-deathwing-knights"
const ADAPTIVE := "gladius-adaptive-strategy"
const STORM := "gladius-storm-of-devastation"
const ARMOUR := "gladius-armour-of-contempt"
const MIGHT := "gladius-might-of-angels"
const WORTHY := "gladius-a-worthy-death"
const TACTICS := "gladius-responsive-tactics"
const TACTICAL_FOCUS := "tacticus-tactical-focus"
const RELENTLESS_ASSAULT := "tacticus-attack-relentless-assault"
const FIRESTORM_RELENTLESS_ASSAULT := "tacticus-firestorm-relentless-assault"
const FIRESTORM_POINT_BLANK_BRUTALITY := "tacticus-firestorm-point-blank-brutality"
const PHOBOS_STRIKE_FROM_SHADOWS := "phobos-shock-strike-from-the-shadows"
const PHOBOS_SHADOW_STRIKE_FROM_SHADOWS := "phobos-shadow-strike-from-the-shadows"
const PHOBOS_TRANSHUMAN_REACTIONS := "phobos-shock-transhuman-reactions"
const PHOBOS_UMBRAL_EVASION := "phobos-shock-umbral-evasion"
const PHOBOS_SHADOW_TACTICAL_WITHDRAWAL := "phobos-shadow-tactical-withdrawal"
const PHOBOS_SHADOW_MORTIS_SNARES := "phobos-shadow-mortis-snares"
const PHOBOS_SHADOW_MASTERS := "phobos-shadow-masters"
const PHOBOS_SHADOW_MORTIS_TRIGGER_WINDOW := "phobos-shadow-mortis-trigger"
const PHOBOS_SHADOW_MORTIS_DAMAGE_WINDOW := "phobos-shadow-mortis-damage"
const PHOBOS_SHADOW_MORTIS_MORTAL_WINDOW := "phobos-shadow-mortis-mortal"
const TRANSHUMAN_SWIFTNESS := "tacticus-transhuman-swiftness"
const WIND_SWIFT := "stormlance-wind-swift-evasion"
const SUDDEN_ONSLAUGHT := "stormlance-sudden-onslaught"
const HURTLING_TARGETS := "stormlance-hurtling-targets"
const SPEAR_THRUST := "spearpoint-spear-thrust-and-sabre-swing"
const FLAWLESS_RIDERS := "spearpoint-flawless-riders"
const EVASIVE_MANOEUVRES := "spearpoint-evasive-manoeuvres"
const MOBILE_LETHALITY := "spearpoint-mobile-lethality"
const WITHDRAW_AND_REGROUP := "spearpoint-withdraw-and-regroup"
const HUNTERS_INSTINCTS := "spearpoint-hunters-instincts"
const GENE_WROUGHT_MIGHT := "assault-brethren-gene-wrought-might"
const ASSAULT_ARMOUR := "assault-brethren-armour-of-contempt"
const DUTY_IN_DEATH := "assault-brethren-duty-in-death"
const DOMINATION_FIRE := "tactical-brethren-domination-fire"
const MASTERFUL_TACTICS := "tactical-brethren-masterful-tactics"
const TACTICAL_ARMOUR := "tactical-brethren-armour-of-contempt"
const DEVASTATOR_ARMOUR := "devastator-brethren-armour-of-contempt"
const ULTRAMARINES_ARMOUR := "ultramarines-armour-of-contempt"
const ULTRAMARINES_COURAGE := "ultramarines-courage-and-honour"
const ULTRAMARINES_EXEMPLARY_VIGILANCE := "ultramarines-exemplary-vigilance"
const ULTRAMARIAN_ADAPTIVITY := "ultramarines-adaptivity"
const ULTRAMARIAN_PRACTICAL_TACTICS := "ultramarines-practical-tactics"
const ULTRAMARINES_TACTICAL_FORESIGHT := "ultramarines-tactical-foresight"
const IRONSTORM_LAYERED_CERAMITE := "ironstorm-layered-ceramite"
const IRONSTORM_MIGHT := "ironstorm-might-of-the-machine-spirit"
const IRONSTORM_HEADHUNTER := "ironstorm-headhunter-doctrine"
const MEDUSA_SPIRITS_OF_IRON := "medusa-spirits-of-iron"
const MEDUSA_VENGEFUL_ANIMUS := "medusa-vengeful-animus"
const MEDUSA_METHODICAL_BRUTALITY := "medusa-methodical-brutality"
const MEDUSA_UNBOWED_CONVICTION := "medusa-unbowed-conviction"
const MEDUSA_ANCIENT_FURY := "medusa-ancient-fury"
const VOW_PIOUS_ENMITY := "vow-sworn-pious-enmity"
const VOW_FOR_THE_EMPERORS_HONOUR := "vow-sworn-for-the-emperors-honour"
const VOW_SPOOR_OF_THE_UNHOLY := "vow-sworn-spoor-of-the-unholy"
const VOW_DREAD_CRUSADERS := "vow-sworn-dread-crusaders"
const VOW_DEVOUT_PUSH := "vow-sworn-devout-push"
const VOW_HERESY_BEGETS_RETRIBUTION := "vow-sworn-heresy-begets-retribution"
const MEDUSA_POWER_OF_MACHINE_SPIRIT := "medusa-power-of-the-machine-spirit"
const MEDUSA_ARMOURED_WRATH := "medusa-armoured-wrath"
const VENGEFUL_ANIMUS_WINDOW := "deadly-demise-vengeful-animus"
const METHODICAL_BRUTALITY_WINDOW := "medusa-methodical-brutality"
const PIOUS_ENMITY_WINDOW := "vow-sworn-pious-enmity"
const FOR_THE_EMPERORS_HONOUR_WINDOW := "vow-sworn-for-the-emperors-honour"
const SPOOR_OF_THE_UNHOLY_WINDOW := "vow-sworn-spoor-of-the-unholy"
const DREAD_CRUSADERS_WINDOW := "vow-sworn-dread-crusaders"
const HeresyRetribution = preload("res://scripts/edition_11/heresy_retribution.gd")
const RELENTLESS_ASSAULT_WINDOW := "tacticus-relentless-assault"
const POINT_BLANK_BRUTALITY_WINDOW := "tacticus-point-blank-brutality"
const HAIL_OF_VENGEANCE := "devastator-brethren-hail-of-vengeance"
const STORM_OF_VENGEANCE := "storm-of-vengeance"
const STORM_OF_FIRE := "devastator-brethren-storm-of-fire"
const WORTHY_WINDOW := "worthy-death"
const MOVEMENT_REACTION_WINDOW := "detachment-movement-reaction"
const SHOOTING_REACTION_WINDOW := "detachment-shooting-reaction"
const MERCY_IS_WEAKNESS := "ironclad-mercy-is-weakness"
const GRAVIS_LINEBREAKER_ANNIHILATING_FORCE := "gravis-linebreaker-annihilating-force"
const GRAVIS_SIEGE_ANNIHILATING_FORCE := "gravis-siege-annihilating-force"
const GRAVIS_LINEBREAKER_PURGATION_PUSH := "gravis-linebreaker-purgation-push"
const GRAVIS_LINEBREAKER_ARMOURED_IMPACT := "gravis-linebreaker-armoured-impact"
const GRAVIS_SIEGE_STAND_UNYIELDING := "gravis-siege-stand-unyielding"
const GRAVIS_SIEGE_SUPPRESSION_VOLLEYS := "gravis-siege-suppression-volleys"
const TERMINATOR_TACTICAL_DREADNOUGHT_FORTITUDE := "terminator-tactical-dreadnought-fortitude"
const TERMINATOR_MERCILESS_VETERANS := "terminator-merciless-veterans"
const TERMINATOR_GUNSHIP_EXTRACTION := "terminator-gunship-extraction"
const WINGS_OF_SHADOW := "darkflight-wings-of-shadow"
const DARKFLIGHT_WINDOW := "darkflight-wings-of-shadow"
const SKYBORNE_SURVEILLANCE := "darkflight-skyborne-surveillance"
const WE_ARE_VENGEANCE := "darkflight-we-are-vengeance"
const ADAMANTINE_TERROR := "ironclad-adamantine-terror"
const UNSTOPPABLE_ADVANCE := "ironclad-unstoppable-advance"
const UNSTOPPABLE_WINDOW := "ironclad-unstoppable-advance"
const COMBINED_DEPLOYMENT := "gauntlet-combined-deployment"
const GAUNTLET_STORM_AND_SECURE := "gauntlet-storm-and-secure"
const GAUNTLET_DUTY_IS_NEVER_DONE := "gauntlet-duty-is-never-done"
const GAUNTLET_AGGRESSIVE_DISEMBARKATION := "gauntlet-aggressive-disembarkation"
const KNIGHTS_OF_IRON := "wrath-of-the-rock-knights-of-iron"
const TACTICAL_MASTERY := "wrath-of-the-rock-tactical-mastery"
const LIONS_WILL := "wrath-of-the-rock-lions-will"
const FOR_THE_EMPEROR := "tacticus-firestorm-for-the-emperor"
const INESCAPABLE_JUSTICE := "wrath-of-the-rock-inescapable-justice"
const RELICS_OF_THE_DARK_AGE := "wrath-of-the-rock-relics-of-the-dark-age"
const IN_SACRIFICE := "wrath-of-the-rock-in-sacrifice-victory"
const INNER_CIRCLE_WRATH_OF_THE_LION := "inner-circle-wrath-of-the-lion"
const INNER_CIRCLE_DUTY_UNTO_DEATH := "inner-circle-duty-unto-death"
const INNER_CIRCLE_RELIC_TELEPORTARIUM := "inner-circle-relic-teleportarium"
const FIST_DOCTRINAL_FLEXIBILITY := "fist-doctrinal-flexibility"
const FIST_ANGELS_DEFIANT := "fist-angels-defiant"
const FIST_AVOWED_DESTRUCTION := "fist-avowed-destruction"
const FIST_PURGE_AND_SANCTIFY := "purge-and-sanctify"
const DEATHWING_CONDITIONAL_IDENTITIES := ChapterRules.DARK_ANGELS_DEATHWING_IDENTITIES
const GLADIUS_ABILITIES := [ADAPTIVE, STORM, ARMOUR, MIGHT, WORTHY, TACTICS]
const ARMOUR_WINDOW := "gladius-armour-of-contempt"
const HEADHUNTER_WINDOW := "ironstorm-headhunter-doctrine"
const GRAVIS_ANNIHILATING_WINDOW := "gravis-annihilating-force"
const TERMINATOR_FORTITUDE_WINDOW := "terminator-tactical-dreadnought-fortitude"
const TERMINATOR_MERCILESS_WINDOW := "terminator-merciless-veterans"
const PHOBOS_STRIKE_WINDOW := "phobos-strike-from-the-shadows"
const LAYERED_CERAMITE_WINDOW := "ironstorm-layered-ceramite-reaction"
const IRONSTORM_TRANSPORT_IDENTITIES := ["land-raider", "land-raider-crusader", "land-raider-redeemer", "repulsor", "repulsor-executioner", "black-templars-repulsor", "black-templars-repulsor-executioner"]
const HUNGRY := "protocol-of-the-hungry-void"
const SUDDEN := "protocol-of-the-sudden-storm"
const TYRANT := "protocol-of-the-conquering-tyrant"
const UNDYING := "protocol-of-the-undying-legions"
const ETERNAL := "protocol-of-the-eternal-revenant"
const VENGEFUL := "protocol-of-the-vengeful-stars"
const Queue = preload("res://scripts/edition_11/fight_queue.gd")
const TacticalFluidity = preload("res://scripts/edition_11/tactical_fluidity.gd")
const MarineEnhancements = preload("res://scripts/edition_11/stormlance_enhancements.gd")
const VowedTarget = preload("res://scripts/edition_11/vowed_target.gd")
const CrusaderSurge = preload("res://scripts/edition_11/crusader_surge.gd")
const ChaplainGrimaldus = preload("res://scripts/edition_11/chaplain_grimaldus.gd")

static func enable(s: Dictionary) -> void:
	if not enabled(s):
		s.detachment_stratagems = {"implementation": ID, "modes": [], "hungry": {}, "storm": {}, "armour": {}, "might": {}, "worthy": {}, "tactics": {}, "sudden": {}, "tyrant": {}, "sudden_onslaught": {}, "wind_swift": {}, "hurtling": {}, "spearpoint_melee": {}, "evasive": {}, "mobile_lethality": {}, "adamantine": {}, "mercy": {}, "mobile": {}, "spotted": {}, "after": {}, "last_move": {}, "destroyed": [], "revived": {}, "vengeful": {}}
	if "checked" not in s.detachment_stratagems.get("modes", []): s.detachment_stratagems.modes.append("checked")
	if not s.detachment_stratagems.has("storm_of_vengeance_pending"): s.detachment_stratagems.storm_of_vengeance_pending = {}
	if not s.detachment_stratagems.has("storm_of_vengeance_used"): s.detachment_stratagems.storm_of_vengeance_used = {}
	for ability: String in GLADIUS_ABILITIES + [HUNGRY, SUDDEN, TYRANT, UNDYING, ETERNAL, VENGEFUL]: Registry.admit(s, ability, ID)

static func enable_gladius(s: Dictionary) -> void:
	enable(s)

static func enable_stormlance(s: Dictionary) -> void:
	if not enabled(s):
		s.detachment_stratagems = {"implementation": ID, "modes": [], "hungry": {}, "storm": {}, "armour": {}, "might": {}, "worthy": {}, "tactics": {}, "sudden": {}, "tyrant": {}, "sudden_onslaught": {}, "wind_swift": {}, "hurtling": {}, "spearpoint_melee": {}, "evasive": {}, "mobile_lethality": {}, "adamantine": {}, "mercy": {}, "mobile": {}, "spotted": {}, "after": {}, "last_move": {}, "destroyed": [], "revived": {}, "vengeful": {}}
	if "stormlance" not in s.detachment_stratagems.modes: s.detachment_stratagems.modes.append("stormlance")
	for ability in [WIND_SWIFT, SUDDEN_ONSLAUGHT, HURTLING_TARGETS]: Registry.admit(s, ability, ID)

static func enable_ironclad(s: Dictionary) -> void:
	if not enabled(s):
		s.detachment_stratagems = {"implementation": ID, "modes": [], "hungry": {}, "storm": {}, "armour": {}, "might": {}, "worthy": {}, "tactics": {}, "sudden": {}, "tyrant": {}, "sudden_onslaught": {}, "wind_swift": {}, "hurtling": {}, "spearpoint_melee": {}, "evasive": {}, "mobile_lethality": {}, "adamantine": {}, "mercy": {}, "mobile": {}, "spotted": {}, "after": {}, "last_move": {}, "destroyed": [], "revived": {}, "vengeful": {}}
	if "ironclad-champions" not in s.detachment_stratagems.modes: s.detachment_stratagems.modes.append("ironclad-champions")
	Registry.admit(s, ADAMANTINE_TERROR, ID)
	Registry.admit(s, MERCY_IS_WEAKNESS, ID)
	Registry.admit(s, UNSTOPPABLE_ADVANCE, ID)

static func enable_gauntlet(s: Dictionary) -> void:
	Families.enable_gauntlet(_facade(), s)

static func gauntlet_enabled(s: Dictionary, player: int) -> bool:
	return Families.gauntlet_enabled(_facade(), s, player)

static func gauntlet_duty_cost(s: Dictionary, player: int, squad: int) -> int:
	return Families.gauntlet_duty_cost(_facade(), s, player, squad)

static func gauntlet_aggressive_disembarkation_cost(s: Dictionary, player: int, squad: int) -> int:
	return Families.gauntlet_aggressive_disembarkation_cost(_facade(), s, player, squad)

static func gauntlet_assailed(s: Dictionary, attacker_squad: int, target_squad: int) -> bool:
	return Families.gauntlet_assailed(_facade(), s, attacker_squad, target_squad)

static func gauntlet_combined_actor(s: Dictionary) -> int:
	return Families.gauntlet_combined_actor(_facade(), s)

static func gauntlet_combined_choices(s: Dictionary, player: int) -> Array[Dictionary]:
	return Families.gauntlet_combined_choices(_facade(), s, player)

static func resolve_gauntlet_combined(s: Dictionary, player: int, target: int) -> Dictionary:
	return Families.resolve_gauntlet_combined(_facade(), s, player, target)

static func pass_gauntlet_combined(s: Dictionary, player: int) -> String:
	return Families.pass_gauntlet_combined(_facade(), s, player)

static func enable_gravis(s: Dictionary, detachment: String) -> void:
	if detachment not in ["gravis-linebreaker-force", "gravis-siege-force"]: return
	if not enabled(s): enable(s)
	if detachment not in s.detachment_stratagems.get("modes", []): s.detachment_stratagems.modes.append(detachment)
	if not s.detachment_stratagems.has("gravis_annihilating"): s.detachment_stratagems.gravis_annihilating = {}
	if not s.detachment_stratagems.has("gravis_suppression_pending"): s.detachment_stratagems.gravis_suppression_pending = {}
	var rule := GRAVIS_LINEBREAKER_ANNIHILATING_FORCE if detachment == "gravis-linebreaker-force" else GRAVIS_SIEGE_ANNIHILATING_FORCE
	Registry.admit(s, rule, ID)
	if detachment == "gravis-linebreaker-force":
		Registry.admit(s, GRAVIS_LINEBREAKER_ARMOURED_IMPACT, ID)
		Registry.admit(s, GRAVIS_LINEBREAKER_PURGATION_PUSH, ID)
	if detachment == "gravis-siege-force":
		Registry.admit(s, GRAVIS_SIEGE_STAND_UNYIELDING, ID)
		Registry.admit(s, GRAVIS_SIEGE_SUPPRESSION_VOLLEYS, ID)

static func enable_terminator_storm(s: Dictionary) -> void:
	if not enabled(s): enable(s)
	if "terminator-storm-force" not in s.detachment_stratagems.get("modes", []): s.detachment_stratagems.modes.append("terminator-storm-force")
	if not s.detachment_stratagems.has("terminator_merciless"): s.detachment_stratagems.terminator_merciless = {}
	Registry.admit(s, TERMINATOR_TACTICAL_DREADNOUGHT_FORTITUDE, ID)
	Registry.admit(s, TERMINATOR_MERCILESS_VETERANS, ID)
	Registry.admit(s, TERMINATOR_GUNSHIP_EXTRACTION, ID)

static func enable_firestorm(s: Dictionary) -> void:
	if not enabled(s): enable(s)
	if "tacticus-firestorm-force" not in s.detachment_stratagems.get("modes", []): s.detachment_stratagems.modes.append("tacticus-firestorm-force")
	if not s.detachment_stratagems.has("for_the_emperor"): s.detachment_stratagems.for_the_emperor = {}
	Registry.admit(s, FOR_THE_EMPEROR, ID)
	Registry.admit(s, FIRESTORM_RELENTLESS_ASSAULT, ID)
	Registry.admit(s, FIRESTORM_POINT_BLANK_BRUTALITY, ID)

static func enable_phobos_shock(s: Dictionary) -> void:
	Families.enable_phobos_shock(_facade(), s)

static func enable_phobos_shadow(s: Dictionary) -> void:
	Families.enable_phobos_shadow(_facade(), s)

static func enable_spearpoint(s: Dictionary) -> void:
	if not enabled(s):
		s.detachment_stratagems = {"implementation": ID, "modes": [], "hungry": {}, "storm": {}, "armour": {}, "might": {}, "worthy": {}, "tactics": {}, "sudden": {}, "tyrant": {}, "sudden_onslaught": {}, "wind_swift": {}, "hurtling": {}, "spearpoint_melee": {}, "evasive": {}, "mobile_lethality": {}, "adamantine": {}, "mercy": {}, "mobile": {}, "spotted": {}, "after": {}, "last_move": {}, "destroyed": [], "revived": {}, "vengeful": {}}
	if "spearpoint" not in s.detachment_stratagems.modes: s.detachment_stratagems.modes.append("spearpoint")
	if not s.detachment_stratagems.has("evasive"): s.detachment_stratagems.evasive = {}
	if not s.detachment_stratagems.has("mobile_lethality"): s.detachment_stratagems.mobile_lethality = {}
	for ability in [SPEAR_THRUST, FLAWLESS_RIDERS, EVASIVE_MANOEUVRES, MOBILE_LETHALITY, WITHDRAW_AND_REGROUP, HUNTERS_INSTINCTS]: Registry.admit(s, ability, ID)

static func enable_assault_brethren(s: Dictionary) -> void:
	if not enabled(s):
		s.detachment_stratagems = {"implementation": ID, "modes": [], "hungry": {}, "storm": {}, "armour": {}, "might": {}, "worthy": {}, "tactics": {}, "sudden": {}, "tyrant": {}, "sudden_onslaught": {}, "wind_swift": {}, "hurtling": {}, "spearpoint_melee": {}, "gene_wrought": {}, "evasive": {}, "mobile_lethality": {}, "adamantine": {}, "mercy": {}, "mobile": {}, "spotted": {}, "after": {}, "last_move": {}, "destroyed": [], "revived": {}, "vengeful": {}}
	if "assault-brethren" not in s.detachment_stratagems.modes: s.detachment_stratagems.modes.append("assault-brethren")
	if not s.detachment_stratagems.has("gene_wrought"): s.detachment_stratagems.gene_wrought = {}
	for ability in [GENE_WROUGHT_MIGHT, ASSAULT_ARMOUR, DUTY_IN_DEATH]: Registry.admit(s, ability, ID)

static func enable_tactical_brethren(s: Dictionary) -> void:
	if not enabled(s):
		s.detachment_stratagems = {"implementation": ID, "modes": [], "hungry": {}, "storm": {}, "armour": {}, "might": {}, "worthy": {}, "tactics": {}, "sudden": {}, "tyrant": {}, "sudden_onslaught": {}, "wind_swift": {}, "hurtling": {}, "spearpoint_melee": {}, "gene_wrought": {}, "evasive": {}, "mobile_lethality": {}, "adamantine": {}, "mercy": {}, "mobile": {}, "spotted": {}, "after": {}, "last_move": {}, "destroyed": [], "revived": {}, "vengeful": {}, "domination_pending": {}, "suppressed": {}}
	if "tactical-brethren" not in s.detachment_stratagems.modes: s.detachment_stratagems.modes.append("tactical-brethren")
	if not s.detachment_stratagems.has("domination_pending"): s.detachment_stratagems.domination_pending = {}
	if not s.detachment_stratagems.has("suppressed"): s.detachment_stratagems.suppressed = {}
	Registry.admit(s, DOMINATION_FIRE, ID)
	Registry.admit(s, MASTERFUL_TACTICS, ID)
	Registry.admit(s, TACTICAL_ARMOUR, ID)

static func enable_devastator_brethren(s: Dictionary) -> void:
	if not enabled(s):
		s.detachment_stratagems = {"implementation": ID, "modes": [], "hungry": {}, "storm": {}, "armour": {}, "might": {}, "worthy": {}, "tactics": {}, "sudden": {}, "tyrant": {}, "sudden_onslaught": {}, "wind_swift": {}, "hurtling": {}, "spearpoint_melee": {}, "gene_wrought": {}, "evasive": {}, "mobile_lethality": {}, "adamantine": {}, "mercy": {}, "mobile": {}, "spotted": {}, "after": {}, "last_move": {}, "destroyed": [], "revived": {}, "vengeful": {}, "hail_of_vengeance": {}}
	if "devastator-brethren" not in s.detachment_stratagems.modes: s.detachment_stratagems.modes.append("devastator-brethren")
	if not s.detachment_stratagems.has("hail_of_vengeance"): s.detachment_stratagems.hail_of_vengeance = {}
	for ability in [DEVASTATOR_ARMOUR, HAIL_OF_VENGEANCE, STORM_OF_FIRE]: Registry.admit(s, ability, ID)

static func enable_ironstorm(s: Dictionary) -> void:
	Families.enable_ironstorm(_facade(), s)

static func enable_medusa_wrath(s: Dictionary) -> void:
	Families.enable_medusa_wrath(_facade(), s)

static func enable_vow_sworn(s: Dictionary) -> void:
	Families.enable_vow_sworn(_facade(), s)

static func enable_fist(s: Dictionary) -> void:
	Families.enable_fist(_facade(), s)

static func enable_blade_of_ultramar(s: Dictionary) -> void:
	if not enabled(s): enable(s)
	if "blade-of-ultramar" not in s.detachment_stratagems.get("modes", []): s.detachment_stratagems.modes.append("blade-of-ultramar")
	Registry.admit(s, ULTRAMARINES_ARMOUR, ID)
	Registry.admit(s, ULTRAMARINES_COURAGE, ID)
	Registry.admit(s, ULTRAMARINES_EXEMPLARY_VIGILANCE, ID)
	Registry.admit(s, ULTRAMARIAN_ADAPTIVITY, ID)
	Registry.admit(s, ULTRAMARIAN_PRACTICAL_TACTICS, ID)
	Registry.admit(s, ULTRAMARINES_TACTICAL_FORESIGHT, ID)

static func enable_wrath_of_the_rock(s: Dictionary) -> void:
	if not enabled(s):
		s.detachment_stratagems = {"implementation": ID, "modes": [], "hungry": {}, "storm": {}, "armour": {}, "might": {}, "worthy": {}, "tactics": {}, "sudden": {}, "tyrant": {}, "sudden_onslaught": {}, "wind_swift": {}, "hurtling": {}, "spearpoint_melee": {}, "evasive": {}, "mobile_lethality": {}, "adamantine": {}, "mercy": {}, "mobile": {}, "spotted": {}, "after": {}, "last_move": {}, "destroyed": [], "revived": {}, "vengeful": {}}
	if "wrath-of-the-rock" not in s.detachment_stratagems.modes: s.detachment_stratagems.modes.append("wrath-of-the-rock")
	if not s.detachment_stratagems.has("wrath_destroyed"): s.detachment_stratagems.wrath_destroyed = []
	for key in ["lion_will", "inescapable", "relics"]:
		if not s.detachment_stratagems.has(key): s.detachment_stratagems[key] = {}
	for ability in [KNIGHTS_OF_IRON, LIONS_WILL, TACTICAL_MASTERY, INESCAPABLE_JUSTICE, RELICS_OF_THE_DARK_AGE, IN_SACRIFICE]: Registry.admit(s, ability, ID)

static func enable_inner_circle(s: Dictionary) -> void:
	Families.enable_inner_circle(_facade(), s)

static func enable_darkflight(s: Dictionary) -> void:
	Families.enable_darkflight(_facade(), s)

static func ironstorm_enabled(s: Dictionary, player: int) -> bool:
	return Families.ironstorm_enabled(_facade(), s, player)

static func firestorm_enabled(s: Dictionary, player: int) -> bool:
	return enabled(s) and "tacticus-firestorm-force" in s.detachment_stratagems.get("modes", []) and Doctrines.enabled(s) and Doctrines.detachment_for(s, player) == "tacticus-firestorm-force" and player in s.get("combat_doctrines", {}).get("owners", []) and Marines.marine_army(s, player) and Registry.enabled(s, FOR_THE_EMPEROR)

static func phobos_shock_detachment_enabled(s: Dictionary, player: int) -> bool:
	return Families.phobos_shock_detachment_enabled(_facade(), s, player)

static func phobos_shadow_detachment_enabled(s: Dictionary, player: int) -> bool:
	return Families.phobos_shadow_detachment_enabled(_facade(), s, player)

static func phobos_shadow_strike_enabled(s: Dictionary, player: int) -> bool:
	return Families.phobos_shadow_strike_enabled(_facade(), s, player)

static func phobos_tactical_withdrawal_enabled(s: Dictionary, player: int) -> bool:
	return Families.phobos_tactical_withdrawal_enabled(_facade(), s, player)

static func phobos_mortis_snares_enabled(s: Dictionary, player: int) -> bool:
	return Families.phobos_mortis_snares_enabled(_facade(), s, player)

static func phobos_shadow_masters_enabled(s: Dictionary, player: int) -> bool:
	return Families.phobos_shadow_masters_enabled(_facade(), s, player)

static func phobos_mortis_snares_objectives(s: Dictionary, squad: int) -> Array[int]:
	return Families.phobos_mortis_snares_objectives(_facade(), s, squad)

static func _phobos_mortis_snares_available(s: Dictionary, player: int, squad: int) -> bool:
	return Families._phobos_mortis_snares_available(_facade(), s, player, squad)

static func phobos_mortis_snares_squads(s: Dictionary, player: int) -> Array[int]:
	return Families.phobos_mortis_snares_squads(_facade(), s, player)

static func _squad_within_objective(s: Dictionary, squad: int, objective: Dictionary) -> bool:
	for model: int in living(s, squad):
		if Objectives.in_range(s.units[model], objective): return true
	return false

static func open_mortis_snares_after_move(s: Dictionary, moved_squad: int, move_type: String) -> bool:
	return Families.open_mortis_snares_after_move(_facade(), s, moved_squad, move_type)

static func mortis_snares_trigger_choices(s: Dictionary, player: int) -> Array[Dictionary]:
	return Families.mortis_snares_trigger_choices(_facade(), s, player)

static func resolve_mortis_snares_trigger(s: Dictionary, player: int, selected: Dictionary, roller: Callable) -> Dictionary:
	return Families.resolve_mortis_snares_trigger(_facade(), s, player, selected, roller)

static func mortis_snares_damage_choices(s: Dictionary, player: int) -> Array[Dictionary]:
	return Families.mortis_snares_damage_choices(_facade(), s, player)

static func resolve_mortis_snares_damage(s: Dictionary, player: int, selected: Dictionary, roller: Callable) -> Dictionary:
	return Families.resolve_mortis_snares_damage(_facade(), s, player, selected, roller)

static func phobos_shock_enabled(s: Dictionary, player: int) -> bool:
	return Families.phobos_shock_enabled(_facade(), s, player)

static func phobos_transhuman_enabled(s: Dictionary, player: int) -> bool:
	return Families.phobos_transhuman_enabled(_facade(), s, player)

static func phobos_umbral_enabled(s: Dictionary, player: int) -> bool:
	return Families.phobos_umbral_enabled(_facade(), s, player)

static func relentless_assault_rule(s: Dictionary, player: int) -> String:
	return FIRESTORM_RELENTLESS_ASSAULT if firestorm_enabled(s, player) else RELENTLESS_ASSAULT

static func point_blank_brutality_error(s: Dictionary, player: int, squad: int, declaration: Dictionary) -> String:
	var preview := s.duplicate(true)
	if not preview.get("unit_abilities", null) is Dictionary: preview.unit_abilities = {}
	preview.unit_abilities.window = {"kind": POINT_BLANK_BRUTALITY_WINDOW, "owners": [player], "squad": squad, "declaration": declaration.duplicate(true)}
	return error(preview, player, squad, FIRESTORM_POINT_BLANK_BRUTALITY)

static func point_blank_brutality_available(s: Dictionary, player: int, squad: int) -> bool:
	if not s.squads.has(squad) or living(s, squad).is_empty(): return false
	var declaration := {"kind": "attack", "player": player, "attacker": living(s, squad)[0], "squad": squad, "entries": [], "melee": false}
	return point_blank_brutality_error(s, player, squad, declaration).is_empty()

static func point_blank_brutality_choices(s: Dictionary, player: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
	var squad := int(window.get("squad", -1))
	if window.get("kind", "") != POINT_BLANK_BRUTALITY_WINDOW or window.get("owners", []) != [player] or not s.squads.has(squad): return result
	if error(s, player, squad, FIRESTORM_POINT_BLANK_BRUTALITY).is_empty():
		var cost := maxi(0, 1 - A.discount(s, player, squad))
		result.append({"label": "Point-Blank Brutality: %s gains Close-Quarters and Ignores Cover for non-Blast ranged attacks (%d CP)" % [str(s.squads[squad].get("name", "Tacticus unit")), cost], "action": "detachment-stratagem", "model": -1, "target": squad, "value": FIRESTORM_POINT_BLANK_BRUTALITY})
	return result

static func point_blank_brutality_active(s: Dictionary, squad: int) -> bool:
	if not enabled(s) or not Registry.enabled(s, FIRESTORM_POINT_BLANK_BRUTALITY) or not s.squads.has(squad): return false
	var record: Dictionary = s.get("detachment_stratagems", {}).get("point_blank_brutality", {}).get(squad, {})
	return record.get("phase_key", "") == phase_key(s)

static func medusa_wrath_enabled(s: Dictionary, player: int) -> bool:
	return Families.medusa_wrath_enabled(_facade(), s, player)

static func armoured_wrath_context(s: Dictionary, squad: int) -> Dictionary:
	return Families.armoured_wrath_context(_facade(), s, squad)

static func medusa_power_actor(s: Dictionary) -> int:
	return Families.medusa_power_actor(_facade(), s)

static func shooting_reaction_actor(s: Dictionary) -> int:
	var owner := vengeful_actor(s)
	return owner if owner > 0 else medusa_power_actor(s)

static func medusa_power_snap_shooting(s: Dictionary, squad: int) -> bool:
	return Families.medusa_power_snap_shooting(_facade(), s, squad)

static func methodical_brutality_active(s: Dictionary, squad: int) -> bool:
	var record: Dictionary = s.get("detachment_stratagems", {}).get("methodical_brutality", {}).get(squad, {})
	return Registry.enabled(s, MEDUSA_METHODICAL_BRUTALITY) and s.squads.has(squad) and record.get("phase_key", "") == phase_key(s)

static func methodical_brutality_wound_bonus(s: Dictionary, squad: int) -> int:
	return 1 if methodical_brutality_active(s, squad) and "VEHICLE" in unit_keywords(s, squad) else 0

static func vow_sworn_enabled(s: Dictionary, player: int) -> bool:
	return Families.vow_sworn_enabled(_facade(), s, player)

static func pious_enmity_record(s: Dictionary, squad: int) -> Dictionary:
	return Families.pious_enmity_record(_facade(), s, squad)

static func pious_enmity_active(s: Dictionary, squad: int) -> bool:
	return Families.pious_enmity_active(_facade(), s, squad)

static func for_emperors_honour_active(s: Dictionary, squad: int) -> bool:
	if not Registry.enabled(s, VOW_FOR_THE_EMPERORS_HONOUR) or not s.squads.has(squad): return false
	var record: Dictionary = s.get("detachment_stratagems", {}).get("for_emperors_honour", {}).get(squad, {})
	return str(record.get("phase_key", "")) == phase_key(s)

static func spoor_of_the_unholy_active(s: Dictionary, squad: int) -> bool:
	if not Registry.enabled(s, VOW_SPOOR_OF_THE_UNHOLY) or not s.squads.has(squad): return false
	var record: Dictionary = s.get("detachment_stratagems", {}).get("spoor_of_unholy", {}).get(squad, {})
	return str(record.get("phase_key", "")) == phase_key(s)

static func unbowed_conviction_active(s: Dictionary, squad: int) -> bool:
	if not Registry.enabled(s, MEDUSA_UNBOWED_CONVICTION) or not s.squads.has(squad): return false
	var record: Dictionary = s.get("detachment_stratagems", {}).get("unbowed_conviction", {}).get(squad, {})
	return not record.is_empty() and int(record.get("owner", -1)) == int(s.squads[squad].get("owner", -2)) and int(s.turn) < int(record.get("expires_turn", -1))

static func below_starting_strength(s: Dictionary, squad: int) -> bool:
	if not s.squads.has(squad): return false
	var starting_strength := int(s.squads[squad].get("starting_strength", 0))
	return starting_strength > 0 and living(s, squad).size() < starting_strength

static func methodical_brutality_choices(s: Dictionary, player: int) -> Array:
	var result: Array = []
	var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
	var squad := int(window.get("squad", -1))
	if window.get("kind", "") != METHODICAL_BRUTALITY_WINDOW or window.get("owners", []) != [player] or not s.squads.has(squad): return result
	if error(s, player, squad, MEDUSA_METHODICAL_BRUTALITY).is_empty():
		result.append({"label": "Medusa's Wrath Methodical Brutality: %s gains Sustained Hits 1%s (1 CP)" % [str(s.squads[squad].get("name", "Astartes unit")), "; Vehicle: +1 to Wound" if "VEHICLE" in unit_keywords(s, squad) else ""], "action": "detachment-stratagem", "model": -1, "target": squad, "value": MEDUSA_METHODICAL_BRUTALITY})
	return result

static func pious_enmity_choices(s: Dictionary, player: int) -> Array[Dictionary]:
	return Families.pious_enmity_choices(_facade(), s, player)

static func for_emperors_honour_choices(s: Dictionary, player: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
	var squad := int(window.get("squad", -1))
	if window.get("kind", "") != FOR_THE_EMPERORS_HONOUR_WINDOW or window.get("owners", []) != [player] or not s.squads.has(squad): return result
	if not error(s, player, squad, VOW_FOR_THE_EMPERORS_HONOUR).is_empty(): return result
	result.append({"label": "For the Emperor's Honour!: %s gains Precision on melee attacks (1 CP)" % str(s.squads[squad].get("name", "Astartes Infantry unit")), "action": "detachment-stratagem", "model": -1, "target": squad, "value": VOW_FOR_THE_EMPERORS_HONOUR})
	return result

static func spoor_of_the_unholy_choices(s: Dictionary, player: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
	var squad := int(window.get("squad", -1))
	if window.get("kind", "") != SPOOR_OF_THE_UNHOLY_WINDOW or window.get("owners", []) != [player] or not s.squads.has(squad): return result
	if not error(s, player, squad, VOW_SPOOR_OF_THE_UNHOLY).is_empty(): return result
	result.append({"label": "Spoor of the Unholy: %s ignores BS/WS and Hit modifiers this phase (1 CP)" % str(s.squads[squad].get("name", "Adeptus Astartes unit")), "action": "detachment-stratagem", "model": -1, "target": squad, "value": VOW_SPOOR_OF_THE_UNHOLY})
	return result

static func open_dread_crusaders_reaction(s: Dictionary, attacker_squad: int, target_squad: int, charge_frame_id: String) -> bool:
	return Families.open_dread_crusaders_reaction(_facade(), s, attacker_squad, target_squad, charge_frame_id)

static func dread_crusaders_choices(s: Dictionary, player: int) -> Array[Dictionary]:
	return Families.dread_crusaders_choices(_facade(), s, player)

static func resolve_dread_crusaders_roll_decision(s: Dictionary, player: int, selected: Dictionary, roller: Callable) -> Dictionary:
	return Families.resolve_dread_crusaders_roll_decision(_facade(), s, player, selected, roller)

static func relentless_assault_choices(s: Dictionary, player: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
	var squad := int(window.get("squad", -1))
	if window.get("kind", "") != RELENTLESS_ASSAULT_WINDOW or window.get("owners", []) != [player] or not s.squads.has(squad): return result
	var source_rule := str(window.get("stratagem", relentless_assault_rule(s, player)))
	if error(s, player, squad, source_rule).is_empty():
		var cost := maxi(0, 1 - A.discount(s, player, squad))
		result.append({"label": "Relentless Assault: %s gains Sustained Hits 1 against non-Monster/Vehicle targets and Lethal Hits against Monster/Vehicle targets (%d CP)" % [str(s.squads[squad].get("name", "Tacticus unit")), cost], "action": "detachment-stratagem", "model": -1, "target": squad, "value": source_rule})
	return result

static func phobos_strike_choices(s: Dictionary, player: int) -> Array[Dictionary]:
	return Families.phobos_strike_choices(_facade(), s, player)

static func relentless_assault_active(s: Dictionary, squad: int) -> bool:
	if not enabled(s) or not (Registry.enabled(s, RELENTLESS_ASSAULT) or Registry.enabled(s, FIRESTORM_RELENTLESS_ASSAULT)) or not s.squads.has(squad): return false
	var record: Dictionary = s.get("detachment_stratagems", {}).get("relentless_assault", {}).get(squad, {})
	return record.get("phase_key", "") == phase_key(s)

static func ironstorm_vehicle_unit(s: Dictionary, squad: int, ignore_detachment_exclusions: bool = false) -> bool:
	return Families.ironstorm_vehicle_unit(_facade(), s, squad, ignore_detachment_exclusions)

static func _ironstorm_squad_for_model(s: Dictionary, model: int) -> int:
	return Families._ironstorm_squad_for_model(_facade(), s, model)

static func enabled(s: Dictionary) -> bool:
	return s.get("detachment_stratagems", {}).get("implementation", "") == ID

static func fist_enabled(s: Dictionary, player: int) -> bool:
	return Families.fist_enabled(_facade(), s, player)

static func darkflight_enabled(s: Dictionary, player: int) -> bool:
	return Families.darkflight_enabled(_facade(), s, player)

static func darkflight_ravenwing_unit(s: Dictionary, player: int, squad: int) -> bool:
	return Families.darkflight_ravenwing_unit(_facade(), s, player, squad)

static func darkflight_ravenwing_fly_unit(s: Dictionary, player: int, squad: int) -> bool:
	return Families.darkflight_ravenwing_fly_unit(_facade(), s, player, squad)

static func gladius_enabled(s: Dictionary, player: int) -> bool:
	return enabled(s) and Doctrines.enabled(s) and "checked" in s.detachment_stratagems.get("modes", []) and Doctrines.detachment_for(s, player) == "gladius" and player in s.get("combat_doctrines", {}).get("owners", []) and Marines.marine_army(s, player)

static func adamantine_targets(s: Dictionary, squad: int) -> Array[int]:
	return Reactions.adamantine_targets(_facade(), s, squad)

static func adamantine_pending(s: Dictionary) -> Dictionary:
	return Reactions.adamantine_pending(_facade(), s)

static func adamantine_decision_choices(s: Dictionary, player: int) -> Array[Dictionary]:
	return Reactions.adamantine_decision_choices(_facade(), s, player)

static func _apply_adamantine_result(s: Dictionary, pending: Dictionary, result: Dictionary, was_battle_shocked: bool) -> void:
	Reactions._apply_adamantine_result(_facade(), s, pending, result, was_battle_shocked)

static func _pump_adamantine(s: Dictionary, roller: Callable) -> Dictionary:
	return Reactions._pump_adamantine(_facade(), s, roller)

static func resolve_adamantine_decision(s: Dictionary, player: int, selected: Dictionary, roller: Callable) -> Dictionary:
	return Reactions.resolve_adamantine_decision(_facade(), s, player, selected, roller)

static func adamantine_squads(s: Dictionary, player: int) -> Array[int]:
	return Reactions.adamantine_squads(_facade(), s, player)

static func stormlance_enabled(s: Dictionary, player: int) -> bool:
	return enabled(s) and "stormlance" in s.detachment_stratagems.get("modes", []) and s.get("combat_doctrines", {}).get("stormlance", false) and player in s.get("combat_doctrines", {}).get("owners", [])

static func stormlance_unit(s: Dictionary, squad: int, mounted_only: bool = false) -> bool:
	if not s.squads.has(squad): return false
	var found := false
	for model: int in living(s, squad):
		found = true
		var keywords: Array = s.units[model].get("keywords", [])
		var astartes := false
		var fast := false
		for keyword: Variant in keywords:
			var value := str(keyword).strip_edges().to_upper()
			if value == "ADEPTUS ASTARTES": astartes = true
			if value in (["MOUNTED"] if mounted_only else ["MOUNTED", "SPEEDER"]): fast = true
		if not astartes or not fast: return false
	return found

static func spearpoint_enabled(s: Dictionary, player: int) -> bool:
	return enabled(s) and "spearpoint" in s.detachment_stratagems.get("modes", []) and Doctrines.detachment_for(s, player) == "spearpoint-task-force" and player in s.get("combat_doctrines", {}).get("owners", [])

static func assault_brethren_enabled(s: Dictionary, player: int) -> bool:
	return enabled(s) and "assault-brethren" in s.detachment_stratagems.get("modes", []) and Doctrines.detachment_for(s, player) == "assault-brethren" and player in s.get("combat_doctrines", {}).get("owners", [])

static func tactical_brethren_enabled(s: Dictionary, player: int) -> bool:
	return enabled(s) and "tactical-brethren" in s.detachment_stratagems.get("modes", []) and Doctrines.detachment_for(s, player) == "tactical-brethren" and player in s.get("combat_doctrines", {}).get("owners", [])

static func devastator_brethren_enabled(s: Dictionary, player: int) -> bool:
	return enabled(s) and "devastator-brethren" in s.detachment_stratagems.get("modes", []) and Doctrines.detachment_for(s, player) == "devastator-brethren" and player in s.get("combat_doctrines", {}).get("owners", [])

static func blade_ultramar_enabled(s: Dictionary, player: int) -> bool:
	var chapters: Dictionary = s.get("marine_chapters", {})
	return enabled(s) and "blade-of-ultramar" in s.detachment_stratagems.get("modes", []) and Doctrines.enabled(s) and Doctrines.detachment_for(s, player) == "blade-of-ultramar" and player in s.get("combat_doctrines", {}).get("owners", []) and str(chapters.get(player, chapters.get(str(player), ""))) == "ULTRAMARINES"

static func worthy_stratagem(s: Dictionary, player: int) -> String:
	if inner_circle_enabled(s, player): return INNER_CIRCLE_DUTY_UNTO_DEATH
	if assault_brethren_enabled(s, player): return DUTY_IN_DEATH
	if gladius_enabled(s, player): return WORTHY
	return ""

static func armour_stratagem(s: Dictionary, player: int) -> String:
	return Families.armour_stratagem(_facade(), s, player)

static func spearpoint_unit(s: Dictionary, squad: int) -> bool:
	if not s.squads.has(squad): return false
	var found := false
	for model: int in living(s, squad):
		found = true
		var keywords: Array = s.units[model].get("keywords", [])
		if not keywords.any(func(keyword: Variant) -> bool: return str(keyword).replace("_", " ").replace("-", " ").to_upper() == "ADEPTUS ASTARTES"): return false
	return found

static func unit_keywords(s: Dictionary, squad: int) -> Array[String]:
	return _unit_keywords(s, squad, false)

static func fist_crusader_unit(s: Dictionary, squad: int) -> bool:
	return Families.fist_crusader_unit(_facade(), s, squad)

static func _unit_keywords(s: Dictionary, squad: int, include_destroyed: bool) -> Array[String]:
	var result: Array[String] = []
	for model: int in s.units:
		if int(s.units[model].get("squad", -1)) != squad: continue
		if not include_destroyed and int(s.units[model].get("wounds", 0)) <= 0: continue
		for keyword: Variant in s.units[model].get("keywords", []):
			var normalized := str(keyword).replace("_", " ").replace("-", " ").strip_edges().to_upper()
			if normalized not in result: result.append(normalized)
	return result

static func marine_unit(s: Dictionary, squad: int) -> bool:
	return s.squads.has(squad) and "ADEPTUS ASTARTES" in unit_keywords(s, squad)

static func marine_infantry_unit(s: Dictionary, squad: int) -> bool:
	var keywords := unit_keywords(s, squad)
	return "ADEPTUS ASTARTES" in keywords and "INFANTRY" in keywords

static func chaplain_or_judiciar_unit(s: Dictionary, squad: int) -> bool:
	if not s.squads.has(squad): return false
	if "CHAPLAIN" in unit_keywords(s, squad) or "JUDICIAR" in unit_keywords(s, squad): return true
	for model: int in living(s, squad):
		if AbilityCatalog.identity(s.units[model]) in ["chaplain", "chaplain-on-bike", "chaplain-with-jump-pack", "chaplain-in-terminator-armour", "judiciar"]: return true
	return false

static func vengeful_animus_triggered(s: Dictionary, player: int, squad: int, model: int = -1) -> bool:
	return Families.vengeful_animus_triggered(_facade(), s, player, squad, model)

static func unit_within_objective_range(s: Dictionary, squad: int) -> bool:
	for model: int in living(s, squad):
		for objective: Dictionary in s.get("mission", {}).get("objectives", []):
			if Objectives.in_range(s.units[model], objective): return true
	return false

static func ravenwing_unit(s: Dictionary, squad: int) -> bool:
	return Families.ravenwing_unit(_facade(), s, squad)

static func deathwing_unit(s: Dictionary, squad: int) -> bool:
	return Families.deathwing_unit(_facade(), s, squad)

static func deathwing_or_ravenwing_unit(s: Dictionary, squad: int) -> bool:
	return Families.deathwing_or_ravenwing_unit(_facade(), s, squad)

static func wrath_of_the_rock_enabled(s: Dictionary, player: int) -> bool:
	return enabled(s) and Doctrines.enabled(s) and player in s.get("combat_doctrines", {}).get("owners", []) and Marines.marine_army(s, player) and "wrath-of-the-rock" in s.detachment_stratagems.get("modes", []) and Doctrines.detachment_for(s, player) == "wrath-of-the-rock"

static func inner_circle_enabled(s: Dictionary, player: int) -> bool:
	return Families.inner_circle_enabled(_facade(), s, player)

static func inner_circle_deathwing_unit(s: Dictionary, player: int, squad: int) -> bool:
	return Families.inner_circle_deathwing_unit(_facade(), s, player, squad)

static func inner_circle_deathwing_reserve(s: Dictionary, player: int, squad: int) -> bool:
	return Families.inner_circle_deathwing_reserve(_facade(), s, player, squad)

static func reserve_unit_has_deep_strike(s: Dictionary, squad: int) -> bool:
	var reserve_record: Dictionary = s.get("unit_abilities", {}).get("reserves", {}).get(squad, {})
	if reserve_record.has("deep_strike"): return bool(reserve_record.deep_strike)
	var found := false
	var owner := int(s.get("squads", {}).get(squad, {}).get("owner", -1))
	var thunderhawk_target := int(s.get("unit_abilities", {}).get("thunderhawk_targets", {}).get(owner, -1)) == squad
	for model: int in s.units:
		var unit: Dictionary = s.units[model]
		if int(unit.get("squad", -1)) != squad or int(unit.get("wounds", 0)) <= 0: continue
		found = true
		var identity := AbilityCatalog.identity(unit)
		var has_deep_strike: bool = "deep-strike" in AbilityCatalog.RULES.get(identity, [])
		if identity == "reiver-squad" and not bool(s.squads[squad].get("reiver_grav_chutes", false)): has_deep_strike = false
		if thunderhawk_target: has_deep_strike = true
		if not has_deep_strike: return false
	return found

static func spearpoint_mounted(s: Dictionary, squad: int) -> bool:
	if not spearpoint_unit(s, squad): return false
	for model: int in living(s, squad):
		if not s.units[model].get("keywords", []).any(func(keyword: Variant) -> bool: return str(keyword).strip_edges().to_upper() == "MOUNTED"): return false
	return true

static func mobile_declaration_available(s: Dictionary, player: int, squad: int, rule: String, move_type: String = "") -> bool:
	if not enabled(s) or not s.has("stratagems") or not A.enabled(s) or not s.squads.has(squad): return false
	if int(s.squads[squad].get("owner", -1)) != player or s.squads[squad].get("battle_shocked", false) or living(s, squad).is_empty(): return false
	if s.phase not in ["movement", "charge"] or int(s.active) != player: return false
	if rule == UNSTOPPABLE_ADVANCE:
		if "ironclad-champions" not in s.detachment_stratagems.get("modes", []) or not s.get("combat_doctrines", {}).get("ironclad_champions", false) or player not in s.get("combat_doctrines", {}).get("owners", []) or not Doctrines.enduring_vengeance(s, squad): return false
	elif rule == KNIGHTS_OF_IRON:
		if not wrath_of_the_rock_enabled(s, player) or not ravenwing_unit(s, squad): return false
	elif rule == FLAWLESS_RIDERS:
		if not spearpoint_enabled(s, player) or not spearpoint_mounted(s, squad): return false
	elif rule == MOBILE_LETHALITY:
		if not spearpoint_enabled(s, player) or s.phase != "movement" or int(s.active) != player or move_type not in ["advance", "ordered_retreat", "desperate_escape"] or not spearpoint_unit(s, squad): return false
	else: return false
	if int(s.cp.get(player, 0)) < maxi(0, 1 - A.discount(s, player, squad)): return false
	for use: Dictionary in s.stratagems.uses:
		if int(use.get("player", -1)) == player and str(use.get("phase_key", "")) == phase_key(s) and (str(use.get("stratagem", "")) == rule or int(use.get("squad", -1)) == squad): return false
	return true

static func withdraw_and_regroup_squads(s: Dictionary, player: int) -> Array[int]:
	var result: Array[int] = []
	if not enabled(s) or not s.has("stratagems") or not A.enabled(s) or s.phase != "fight" or int(s.active) == player: return result
	for squad: int in s.squads:
		if _withdraw_and_regroup_available(s, player, squad): result.append(squad)
	return result

static func gunship_extraction_squads(s: Dictionary, player: int) -> Array[int]:
	var result: Array[int] = []
	if s.phase != "fight" or int(s.active) == player or terminator_gunship_extraction_rule(s, player).is_empty(): return result
	for squad: int in s.squads:
		if _gunship_extraction_available(s, player, squad): result.append(squad)
	return result

static func phobos_tactical_withdrawal_squads(s: Dictionary, player: int) -> Array[int]:
	return Families.phobos_tactical_withdrawal_squads(_facade(), s, player)

static func _phobos_tactical_withdrawal_available(s: Dictionary, player: int, squad: int) -> bool:
	return Families._phobos_tactical_withdrawal_available(_facade(), s, player, squad)

static func _gunship_extraction_available(s: Dictionary, player: int, squad: int) -> bool:
	if not enabled(s) or not s.has("stratagems") or not A.enabled(s) or terminator_gunship_extraction_rule(s, player).is_empty(): return false
	if not s.squads.has(squad) or int(s.squads[squad].get("owner", -1)) != player or bool(s.squads[squad].get("battle_shocked", false)): return false
	var keywords := unit_keywords(s, squad)
	if living(s, squad).is_empty() or "ADEPTUS ASTARTES" not in keywords or "TERMINATOR" not in keywords: return false
	if Queue.engaged(s, squad) or s.get("unit_abilities", {}).get("reserves", {}).has(squad): return false
	if int(s.squads[squad].get("training_cost", 0)) <= 0: return false
	for model: int in living(s, squad):
		if not s.units[model].get("on_battlefield", true): return false
	if int(s.cp.get(player, 0)) < maxi(0, 1 - A.discount(s, player, squad)): return false
	for use: Dictionary in s.stratagems.get("uses", []):
		if int(use.get("player", -1)) == player and str(use.get("phase_key", "")) == phase_key(s) and (str(use.get("stratagem", "")) == TERMINATOR_GUNSHIP_EXTRACTION or int(use.get("squad", -1)) == squad): return false
	return true

static func _withdraw_and_regroup_available(s: Dictionary, player: int, squad: int) -> bool:
	if not spearpoint_enabled(s, player) or not s.squads.has(squad) or int(s.squads[squad].get("owner", -1)) != player or s.squads[squad].get("battle_shocked", false): return false
	if not _mounted_or_speeder(s, squad) or Queue.engaged(s, squad) or s.get("unit_abilities", {}).get("reserves", {}).has(squad): return false
	if int(s.squads[squad].get("training_cost", 0)) <= 0: return false
	for model: int in living(s, squad):
		if not s.units[model].get("on_battlefield", true): return false
	if int(s.cp.get(player, 0)) < maxi(0, 1 - A.discount(s, player, squad)): return false
	for use: Dictionary in s.stratagems.uses:
		if int(use.get("player", -1)) == player and str(use.get("phase_key", "")) == phase_key(s) and (str(use.get("stratagem", "")) == WITHDRAW_AND_REGROUP or int(use.get("squad", -1)) == squad): return false
	return true

static func wind_swift_squads(s: Dictionary, player: int) -> Array[int]:
	var result: Array[int] = []
	if s.phase != "fight": return result
	for squad: int in s.squads:
		if int(s.squads[squad].get("owner", -1)) == player and error(s, player, squad, WIND_SWIFT).is_empty(): result.append(squad)
	return result

static func living(s: Dictionary, squad: int) -> Array[int]:
	# A unit in reserves can still be selected by rules that target an army unit.
	var result: Array[int] = []
	for model: int in s.units:
		if s.units[model].squad == squad and s.units[model].wounds > 0: result.append(model)
	return result

static func led(s: Dictionary, squad: int) -> bool:
	for model: int in living(s, squad):
		if s.units[model].get("attachment_role", "") == "leader" and "CHARACTER" in str(s.units[model].keywords).to_upper(): return true
	return false

static func phase_key(s: Dictionary) -> String:
	return "%d:%s" % [s.turn, s.phase]

static func tactical_focus_roll_key(s: Dictionary, player: int, squad: int) -> String:
	return "%d:%d:%d:%d" % [int(s.get("round", 0)), int(s.get("turn", 0)), player, squad]

static func tactical_focus_roll(s: Dictionary, player: int, squad: int) -> Dictionary:
	var value: Variant = s.get("tactical_focus_rolls", {})
	if not value is Dictionary: return {}
	var key := tactical_focus_roll_key(s, player, squad)
	var roll_value: Variant = value.get(key, {})
	if not roll_value is Dictionary: return {}
	var roll: Dictionary = roll_value
	var rolls_value: Variant = roll.get("rolls", [])
	if not rolls_value is Array or rolls_value.size() != 1 or not rolls_value[0] is int: return {}
	var die := int(rolls_value[0])
	if str(roll.get("expression", "")) != "D3+3" or die < 1 or die > 6: return {}
	if int(roll.get("value", -1)) != ceili(float(die) / 2.0) + 3: return {}
	if int(roll.get("round", -1)) != int(s.get("round", 0)) or int(roll.get("turn", -1)) != int(s.get("turn", 0)) or int(roll.get("player", -1)) != player or int(roll.get("squad", -1)) != squad or str(roll.get("phase_key", "")) != phase_key(s): return {}
	for use: Dictionary in s.get("stratagems", {}).get("uses", []):
		if int(use.get("player", -1)) == player and int(use.get("squad", -1)) == squad and str(use.get("stratagem", "")) == TACTICAL_FOCUS and str(use.get("phase_key", "")) == phase_key(s): return roll.duplicate(true)
	return {}

static func devout_push_roll_key(s: Dictionary, player: int, squad: int) -> String:
	return "%d:%d:%d:%d" % [int(s.get("round", 0)), int(s.get("turn", 0)), player, squad]

static func devout_push_roll(s: Dictionary, player: int, squad: int) -> Dictionary:
	var value: Variant = s.get("devout_push_rolls", {})
	if not value is Dictionary: return {}
	var roll_value: Variant = value.get(devout_push_roll_key(s, player, squad), {})
	if not roll_value is Dictionary: return {}
	var roll: Dictionary = roll_value
	var rolls_value: Variant = roll.get("rolls", [])
	if not rolls_value is Array or rolls_value.size() != 1 or not rolls_value[0] is int: return {}
	var die := int(rolls_value[0])
	if str(roll.get("expression", "")) != "D3+3" or die < 1 or die > 6: return {}
	if int(roll.get("value", -1)) != ceili(float(die) / 2.0) + 3: return {}
	if int(roll.get("round", -1)) != int(s.get("round", 0)) or int(roll.get("turn", -1)) != int(s.get("turn", 0)) or int(roll.get("player", -1)) != player or int(roll.get("squad", -1)) != squad or str(roll.get("phase_key", "")) != phase_key(s): return {}
	for use: Dictionary in s.get("stratagems", {}).get("uses", []):
		if int(use.get("player", -1)) == player and int(use.get("squad", -1)) == squad and str(use.get("stratagem", "")) == VOW_DEVOUT_PUSH and str(use.get("phase_key", "")) == phase_key(s): return roll.duplicate(true)
	return {}

static func error(s: Dictionary, player: int, squad: int, rule: String, model: int = -1, objective: int = -1, enemy_squad: int = -1, enemy_target: int = -1, require_end_window: bool = true) -> String:
	if ChapterStratagems.STRATAGEMS.has(rule):
		return ChapterStratagems.error(_facade(), s, player, squad, rule)
	return SpaceMarines.error(_facade(), s, player, squad, rule, model, objective, enemy_squad, enemy_target, require_end_window)


static func layered_ceramite_triggered(s: Dictionary, squad: int) -> bool:
	return Families.layered_ceramite_triggered(_facade(), s, squad)

static func spirits_of_iron_triggered(s: Dictionary, squad: int) -> bool:
	return Families.spirits_of_iron_triggered(_facade(), s, squad)

static func mortal_wound_triggered(s: Dictionary, squad: int) -> bool:
	if not marine_unit(s, squad) or living(s, squad).is_empty(): return false
	var hazard: Dictionary = s.get("pending_hazard", {})
	if int(hazard.get("squad", -1)) == squad and int(hazard.get("remaining", 0)) > 0: return true
	var escape: Dictionary = s.get("pending_move", {})
	if int(escape.get("squad", -1)) == squad and int(escape.get("hazard_remaining", 0)) > 0: return true
	var transport: Dictionary = s.get("unit_abilities", {}).get("transport_window", {})
	if int(transport.get("passenger_squad", -1)) == squad and transport.get("stage", "") == "hazard" and int(transport.get("hazard_remaining", 0)) > 0: return true
	var attack: Dictionary = s.get("pending_attack", {})
	var current: Dictionary = attack.get("current", {})
	if not current.is_empty() and current.get("phase", "") in ["damage", "damage_finalize", "damage_ability", "damage_decision", "damage_after_ability"] and int(current.get("target", -1)) == squad and int(current.get("cursor", 0)) < current.get("steps", []).size() and current.steps[int(current.cursor)].get("kind", "") == "devastating": return true
	var demise: Dictionary = s.get("pending_deadly_demise", {})
	if not demise.is_empty() and int(demise.get("packet_cursor", 0)) < demise.get("packets", []).size():
		var packet: Dictionary = demise.packets[int(demise.packet_cursor)]
		if int(packet.get("target", -1)) == squad and int(packet.get("remaining", 0)) > 0: return true
	var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
	var mortal_windows := ["explosives", "crushing-impact-mortal", "hammer-of-wrath-mortal", "gravis-armoured-impact-mortal", "inner-circle-wrath-of-the-lion-mortal", "tigurius-telepathic-assault-mortal", "incursor-haywire-mortal", PHOBOS_SHADOW_MORTIS_MORTAL_WINDOW, "black-templars-high-marshal-mortal", "necron-scarab-self-destruction-mortal", "gravitic-pulse-mortal", "blood-angels-death-visions-mortal", "crimson-harvest-mortal", "living-lightning-mortal", "imotekh-lord-of-the-storm-mortal"]
	if str(window.get("kind", "")) in mortal_windows and int(window.get("target", -1)) == squad: return true
	return false

static func layered_ceramite_choices(s: Dictionary, player: int) -> Array:
	return Families.layered_ceramite_choices(_facade(), s, player)

static func spirits_of_iron_choices(s: Dictionary, player: int) -> Array:
	return Families.spirits_of_iron_choices(_facade(), s, player)

static func vengeful_animus_choices(s: Dictionary, player: int) -> Array:
	return Families.vengeful_animus_choices(_facade(), s, player)

static func mortal_wound_stratagem_choices(s: Dictionary, player: int) -> Array:
	var result := layered_ceramite_choices(s, player)
	result.append_array(spirits_of_iron_choices(s, player))
	if A.enabled(s):
		for squad: int in s.squads:
			if int(s.squads[squad].get("owner", -1)) != player or not A.has(s, squad, "watcher-in-the-dark") or not mortal_wound_triggered(s, squad): continue
			if s.get("unit_abilities", {}).get("used", {}).get("watcher:%d" % squad, false): continue
			result.append({"label": "Watcher in the Dark: summon for %s; gain Feel No Pain 4+ against mortal wounds" % str(s.squads[squad].get("name", "this unit")), "action": "watcher-in-dark", "model": -1, "target": squad, "value": "summon"})
	return result

static func mortal_wound_reaction_name(s: Dictionary, player: int) -> String:
	return "Spirits of Iron" if medusa_wrath_enabled(s, player) else "Layered Ceramite"

static func armour_error(s: Dictionary, player: int, squad: int, attacker_squad: int, require_window: bool = false) -> String:
	return Families.armour_error(_facade(), s, player, squad, attacker_squad, require_window)

static func use_armour(s: Dictionary, player: int, squad: int, attacker_squad: int, roller: Callable = Callable()) -> String:
	return Families.use_armour(_facade(), s, player, squad, attacker_squad, roller)

static func tactical_foresight_error(s: Dictionary, player: int, squad: int, attacker_squad: int, require_window: bool = false) -> String:
	if not enabled(s) or not s.has("stratagems") or not A.enabled(s): return "Detachment stratagems are disabled."
	if not blade_ultramar_enabled(s, player): return "Tactical Foresight requires Blade of Ultramar and Ultramarines Chapter context."
	if not s.squads.has(squad) or int(s.squads[squad].get("owner", -1)) != player or living(s, squad).is_empty(): return "Choose a living friendly unit."
	if bool(s.squads[squad].get("battle_shocked", false)): return "Battle-shocked units cannot receive friendly stratagems."
	for model: int in living(s, squad):
		if "ADEPTUS ASTARTES" not in s.units[model].get("keywords", []): return "Tactical Foresight targets a friendly ADEPTUS ASTARTES unit."
	if s.phase == "shooting":
		if int(s.active) == player: return "Tactical Foresight is used in your opponent's Shooting phase."
	elif s.phase != "fight": return "Tactical Foresight requires the opponent's Shooting phase or the Fight phase."
	if attacker_squad < 0 or not s.squads.has(attacker_squad) or int(s.squads[attacker_squad].get("owner", -1)) == player or living(s, attacker_squad).is_empty(): return "An enemy unit must target this unit."
	if require_window:
		var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
		if window.get("kind", "") != ARMOUR_WINDOW or window.get("owners", []) != [player] or int(window.get("squad", -1)) != squad or int(window.get("attacker_squad", -1)) != attacker_squad: return "No matching Tactical Foresight target decision is pending."
		var declaration: Dictionary = window.get("declaration", {})
		if int(declaration.get("squad", -1)) != attacker_squad or int(declaration.get("player", -1)) != int(s.squads[attacker_squad].get("owner", -2)): return "The enemy attack declaration no longer matches this target."
		var declared_target := false
		for row: Variant in declaration.get("entries", []):
			if row is Dictionary and int(row.get("target", -1)) == squad: declared_target = true
		if not declared_target: return "The declared enemy attack does not target this unit."
	if int(s.cp.get(player, 0)) < maxi(0, 1 - A.discount(s, player, squad)): return "This stratagem costs 1 CP; arm an eligible discount first."
	for use: Dictionary in s.stratagems.uses:
		if int(use.get("player", -1)) != player or str(use.get("phase_key", "")) != phase_key(s): continue
		if str(use.get("stratagem", "")) == ULTRAMARINES_TACTICAL_FORESIGHT: return "Tactical Foresight has already been used this phase."
		if int(use.get("squad", -1)) == squad: return "This unit already received a stratagem this phase."
	return ""

static func tactical_foresight_wound_modifier(s: Dictionary, attacker: int, target: int, strength: int, toughness: int) -> int:
	if not enabled(s): return 0
	var record: Dictionary = s.get("detachment_stratagems", {}).get("tactical_foresight", {}).get(target, {})
	if record.get("phase_key", "") != phase_key(s) or int(record.get("attacker", -1)) != attacker: return 0
	return -1 if strength > toughness else 0

static func terminator_fortitude_error(s: Dictionary, player: int, squad: int, attacker_squad: int, require_window: bool = false) -> String:
	if not enabled(s) or not s.has("stratagems") or not A.enabled(s): return "Detachment stratagems are disabled."
	if not s.squads.has(squad) or int(s.squads[squad].get("owner", -1)) != player or living(s, squad).is_empty(): return "Choose a living friendly Terminator unit."
	if bool(s.squads[squad].get("battle_shocked", false)): return "Battle-shocked units cannot receive friendly stratagems."
	if terminator_fortitude_rule(s, player).is_empty(): return "Tactical Dreadnought Fortitude requires your Terminator Storm Force detachment."
	if s.phase == "shooting":
		if int(s.active) == player: return "Tactical Dreadnought Fortitude is used in your opponent's Shooting phase."
	elif s.phase != "fight": return "Tactical Dreadnought Fortitude requires your opponent's Shooting phase or the Fight phase."
	var keywords := unit_keywords(s, squad)
	if "ADEPTUS ASTARTES" not in keywords or "TERMINATOR" not in keywords: return "Tactical Dreadnought Fortitude requires a friendly Adeptus Astartes Terminator unit."
	if A.has(s, squad, "inner-circle"): return "Inner Circle prevents this unit from being targeted with Tactical Dreadnought Fortitude."
	if attacker_squad < 0 or not s.squads.has(attacker_squad) or int(s.squads[attacker_squad].get("owner", -1)) == player or living(s, attacker_squad).is_empty(): return "An enemy unit must target this Terminator unit."
	if require_window:
		var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
		if window.get("kind", "") != TERMINATOR_FORTITUDE_WINDOW or window.get("owners", []) != [player] or int(window.get("squad", -1)) != squad or int(window.get("attacker_squad", -1)) != attacker_squad: return "No matching Tactical Dreadnought Fortitude decision is pending."
		var declaration: Dictionary = window.get("declaration", {})
		if declaration.get("kind", "") != "attack" or int(declaration.get("squad", -1)) != attacker_squad or int(declaration.get("player", -1)) != int(s.squads[attacker_squad].owner): return "The enemy attack declaration no longer matches this target."
		var declared_target := false
		for row: Variant in declaration.get("entries", []):
			if row is Dictionary and int(row.get("target", -1)) == squad: declared_target = true
		if not declared_target: return "The declared enemy attack does not target this unit."
	if int(s.cp.get(player, 0)) < maxi(0, 2 - A.discount(s, player, squad)): return "This stratagem costs 2 CP; arm an eligible discount first."
	for use: Dictionary in s.stratagems.get("uses", []):
		if int(use.get("player", -1)) == player and str(use.get("phase_key", "")) == phase_key(s):
			if str(use.get("stratagem", "")) == TERMINATOR_TACTICAL_DREADNOUGHT_FORTITUDE: return "Tactical Dreadnought Fortitude has already been used this phase."
			if int(use.get("squad", -1)) == squad: return "This unit already received a stratagem this phase."
	return ""

static func spend_sudden_onslaught(s: Dictionary, player: int, squad: int, roller: Callable = Callable()) -> String:
	var failure := error(s, player, squad, SUDDEN_ONSLAUGHT)
	if not failure.is_empty(): return failure
	s.cp[player] -= maxi(0, 1 - A.discount(s, player, squad))
	A.consume_discount(s, player, squad)
	s.stratagems.uses.append({"player": player, "squad": squad, "stratagem": SUDDEN_ONSLAUGHT, "phase_key": phase_key(s), "turn": s.turn})
	var orbital_error := A.resolve_orbital_comms_array(s, player, squad, SUDDEN_ONSLAUGHT, roller)
	if not orbital_error.is_empty(): return orbital_error
	s.detachment_stratagems.sudden_onslaught[squad] = {"phase_key": phase_key(s)}
	return ""

static func use_hurtling(s: Dictionary, player: int, squad: int, roller: Callable = Callable()) -> String:
	var failure := error(s, player, squad, HURTLING_TARGETS)
	if not failure.is_empty(): return failure
	s.cp[player] -= maxi(0, 1 - A.discount(s, player, squad))
	A.consume_discount(s, player, squad)
	s.stratagems.uses.append({"player": player, "squad": squad, "stratagem": HURTLING_TARGETS, "phase_key": phase_key(s), "turn": s.turn})
	var orbital_error := A.resolve_orbital_comms_array(s, player, squad, HURTLING_TARGETS, roller)
	if not orbital_error.is_empty(): return orbital_error
	s.detachment_stratagems.hurtling[squad] = {"phase_key": phase_key(s)}
	return ""

static func use_evasive_manoeuvres(s: Dictionary, player: int, squad: int, roller: Callable = Callable()) -> String:
	var failure := error(s, player, squad, EVASIVE_MANOEUVRES)
	if not failure.is_empty(): return failure
	s.cp[player] -= maxi(0, 1 - A.discount(s, player, squad))
	A.consume_discount(s, player, squad)
	s.stratagems.uses.append({"player": player, "squad": squad, "stratagem": EVASIVE_MANOEUVRES, "phase_key": phase_key(s), "turn": s.turn})
	var orbital_error := A.resolve_orbital_comms_array(s, player, squad, EVASIVE_MANOEUVRES, roller)
	if not orbital_error.is_empty(): return orbital_error
	s.detachment_stratagems.evasive[squad] = {"phase_key": phase_key(s)}
	return ""

static func use_umbral_evasion(s: Dictionary, player: int, squad: int, roller: Callable = Callable()) -> String:
	return Families.use_umbral_evasion(_facade(), s, player, squad, roller)

static func hurtling_active(s: Dictionary, squad: int) -> bool:
	return enabled(s) and stormlance_enabled(s, int(s.squads[squad].owner)) and s.detachment_stratagems.get("hurtling", {}).get(squad, {}).get("phase_key", "") == phase_key(s)

static func evasive_active(s: Dictionary, squad: int) -> bool:
	return enabled(s) and spearpoint_enabled(s, int(s.squads[squad].owner)) and s.detachment_stratagems.get("evasive", {}).get(squad, {}).get("phase_key", "") == phase_key(s)

static func avowed_destruction_active(s: Dictionary, squad: int) -> bool:
	return Families.avowed_destruction_active(_facade(), s, squad)

static func angels_defiant_wound_modifier(s: Dictionary, attacker: int, target: int, strength: int, toughness: int) -> int:
	if not enabled(s) or not s.squads.has(target) or not Registry.enabled(s, FIST_ANGELS_DEFIANT): return 0
	var record: Dictionary = s.get("detachment_stratagems", {}).get("angels_defiant", {}).get(target, {})
	return -1 if fist_enabled(s, int(s.squads[target].get("owner", -1))) and str(record.get("phase_key", "")) == phase_key(s) and int(record.get("attacker", -1)) == attacker and strength > toughness else 0

static func clear_angels_defiant(s: Dictionary, attacker: int) -> void:
	if not enabled(s): return
	var records: Dictionary = s.get("detachment_stratagems", {}).get("angels_defiant", {}).duplicate(true)
	for target_value: Variant in records.keys():
		var record: Dictionary = records.get(target_value, {})
		if int(record.get("attacker", -1)) == attacker: records.erase(target_value)
	s.detachment_stratagems.angels_defiant = records

static func umbral_evasion_active(s: Dictionary, squad: int) -> bool:
	return Families.umbral_evasion_active(_facade(), s, squad)

static func mark_spotted(s: Dictionary, enemy: int, source: int) -> void:
	if not s.detachment_stratagems.has("spotted"): s.detachment_stratagems.spotted = {}
	if not s.detachment_stratagems.has("spotted_sources"): s.detachment_stratagems.spotted_sources = {}
	s.detachment_stratagems.spotted[enemy] = {"source": source, "turn": s.turn}
	s.detachment_stratagems.spotted_sources[source] = phase_key(s)

static func spotted(s: Dictionary, enemy: int) -> bool:
	return enabled(s) and s.detachment_stratagems.get("spotted", {}).has(enemy)

static func spotted_source_used(s: Dictionary, source: int) -> bool:
	return enabled(s) and str(s.detachment_stratagems.get("spotted_sources", {}).get(source, "")) == phase_key(s)

static func in_sacrifice_choices(s: Dictionary, player: int) -> Array[Dictionary]:
	return Families.in_sacrifice_choices(_facade(), s, player)

static func sacrifice_actor(s: Dictionary) -> int:
	if not _in_sacrifice_reaction_safe(s): return -1
	for record_value: Variant in s.get("detachment_stratagems", {}).get("wrath_destroyed", []):
		if not record_value is Dictionary: continue
		var record: Dictionary = record_value
		var player := int(record.get("owner", -1))
		if player not in [1, 2] or str(record.get("phase_key", "")) != phase_key(s): continue
		if not in_sacrifice_choices(s, player).is_empty(): return player
	return -1

static func darkflight_vengeance_actor(s: Dictionary) -> int:
	return Families.darkflight_vengeance_actor(_facade(), s)

static func darkflight_skyborne_actor(s: Dictionary) -> int:
	return Families.darkflight_skyborne_actor(_facade(), s)

static func darkflight_skyborne_targets(s: Dictionary, player: int, source_squad: int) -> Array[int]:
	return Families.darkflight_skyborne_targets(_facade(), s, player, source_squad)

static func darkflight_skyborne_choices(s: Dictionary, player: int) -> Array[Dictionary]:
	return Families.darkflight_skyborne_choices(_facade(), s, player)

static func decline_darkflight_skyborne(s: Dictionary, player: int) -> String:
	return Families.decline_darkflight_skyborne(_facade(), s, player)

static func darkflight_vengeance_choices(s: Dictionary, player: int) -> Array[Dictionary]:
	return Families.darkflight_vengeance_choices(_facade(), s, player)

static func decline_darkflight_vengeance(s: Dictionary, player: int) -> String:
	return Families.decline_darkflight_vengeance(_facade(), s, player)

static func decline_in_sacrifice(s: Dictionary, player: int, squad: int, model: int) -> String:
	return Families.decline_in_sacrifice(_facade(), s, player, squad, model)

static func clear_expired_in_sacrifice(s: Dictionary) -> void:
	Families.clear_expired_in_sacrifice(_facade(), s)

static func choices(s: Dictionary, player: int) -> Array:
	var result: Array = SpaceMarines.choices(_facade(), s, player)
	result.append_array(ChapterStratagems.choices(_facade(), s, player))
	return result

static func transhuman_swiftness_choices(s: Dictionary, player: int) -> Array[Dictionary]:
	return Families.transhuman_swiftness_choices(_facade(), s, player)

static func rule_of(value: String) -> String:
	if value in ["devastator", "tactical", "assault"]: return ADAPTIVE
	if value == FIRESTORM_RELENTLESS_ASSAULT: return RELENTLESS_ASSAULT
	if value == ASSAULT_ARMOUR: return ARMOUR
	if value == TACTICAL_ARMOUR: return ARMOUR
	if value == DEVASTATOR_ARMOUR: return ARMOUR
	if value == ULTRAMARINES_ARMOUR: return ARMOUR
	if value == ULTRAMARINES_COURAGE: return MIGHT
	if value == ULTRAMARINES_EXEMPLARY_VIGILANCE: return STORM
	if value == ULTRAMARIAN_ADAPTIVITY: return ADAPTIVE
	if value == ULTRAMARIAN_PRACTICAL_TACTICS: return HUNTERS_INSTINCTS
	if value == DUTY_IN_DEATH: return WORTHY
	if value == INNER_CIRCLE_DUTY_UNTO_DEATH: return WORTHY
	return value

static func apply(s: Dictionary, player: int, selected: Dictionary, roller: Callable = Callable()) -> Dictionary:
	var source_rule := str(selected.get("stratagem", selected.get("value", "")))
	if ChapterStratagems.STRATAGEMS.has(source_rule):
		return ChapterStratagems.apply(_facade(), s, player, selected, roller)
	return SpaceMarines.apply(_facade(), s, player, selected, roller)


## Unified-dispatcher entry point (FactionInteractiveActions): validates via
## error() then applies through the same live path as unit-action choices.
static func activate_stratagem(state: Dictionary, player: int, squad: int, stratagem_id: String, target_squad: int = -1, roller: Callable = Callable()) -> Dictionary:
	var err := error(state, player, squad, stratagem_id)
	if not err.is_empty():
		return {"error": err}
	var models := living(state, squad)
	var selected := {"action": "detachment-stratagem", "value": stratagem_id, "target": squad, "model": models[0] if not models.is_empty() else -1}
	var result: Dictionary = apply(state, player, selected, roller)
	if str(result.get("error", "")).is_empty():
		result["squad"] = squad
	return result


static func hungry_active(s: Dictionary, squad: int) -> bool:
	return enabled(s) and s.detachment_stratagems.hungry.get(squad, {}).get("phase_key", "") == phase_key(s)

static func storm_active(s: Dictionary, squad: int) -> bool:
	return enabled(s) and s.detachment_stratagems.storm.get(squad, {}).get("phase_key", "") == phase_key(s)

static func inescapable_justice_active(s: Dictionary, squad: int) -> bool:
	return enabled(s) and s.squads.has(squad) and wrath_of_the_rock_enabled(s, int(s.squads[squad].get("owner", -1))) and s.detachment_stratagems.get("inescapable", {}).get(squad, {}).get("phase_key", "") == phase_key(s)

static func relics_of_the_dark_age_active(s: Dictionary, squad: int) -> bool:
	return enabled(s) and s.squads.has(squad) and wrath_of_the_rock_enabled(s, int(s.squads[squad].get("owner", -1))) and s.detachment_stratagems.get("relics", {}).get(squad, {}).get("phase_key", "") == phase_key(s)

static func suppression_hit_modifier(s: Dictionary, squad: int) -> int:
	if not enabled(s) or not s.squads.has(squad) or living(s, squad).is_empty(): return 0
	var record: Dictionary = s.detachment_stratagems.get("suppressed", {}).get(squad, {})
	if record.is_empty(): return 0
	var source := str(record.get("source", ""))
	var source_owner := int(record.get("owner", -1))
	var tactical_brethren_suppression := source == DOMINATION_FIRE and Doctrines.detachment_for(s, source_owner) == "tactical-brethren"
	var wulfen_hammer_blow := source == "wulfen-hammer-blow"
	if not tactical_brethren_suppression and not wulfen_hammer_blow: return 0
	if int(s.turn) < int(record.get("turn", -2)) + 2: return -1
	return 0

static func might_active(s: Dictionary, squad: int) -> bool:
	return enabled(s) and s.detachment_stratagems.might.get(squad, {}).get("phase_key", "") == phase_key(s)

static func sudden_active(s: Dictionary, squad: int) -> bool:
	return enabled(s) and int(s.detachment_stratagems.sudden.get(squad, {}).get("turn", -1)) == int(s.turn)

static func sudden_led_advance(s: Dictionary, squad: int) -> bool:
	return sudden_active(s, squad) and s.detachment_stratagems.sudden.get(squad, {}).get("led", false) == true and s.phase == "movement"

static func open_advance(s: Dictionary, player: int, squad: int, rolls: Array, draft: Dictionary) -> bool:
	if not enabled(s) or not s.has("stratagems"): return false
	s.stratagems.pending = {"kind": "after_advance_roll", "player": player, "squad": squad, "phase_key": phase_key(s), "rolls": rolls.duplicate(), "draft": draft.duplicate(true), "sudden": true}
	return true

static func mobile_active(s: Dictionary, squad: int) -> bool:
	return enabled(s) and s.detachment_stratagems.get("mobile", {}).get(squad, {}).get("phase_key", "") == phase_key(s)

static func mobile_lethality_active(s: Dictionary, squad: int) -> bool:
	return enabled(s) and s.detachment_stratagems.get("mobile_lethality", {}).get(squad, {}).get("turn", -1) == s.turn

static func tyrant_active(s: Dictionary, squad: int) -> bool:
	return enabled(s) and s.detachment_stratagems.tyrant.get(squad, {}).get("phase_key", "") == phase_key(s)

static func weapon(s: Dictionary, squad: int, original: Dictionary, profile: Dictionary, melee: bool, target_squad: int = -1) -> Dictionary:
	return SpaceMarines.weapon(_facade(), s, squad, original, profile, melee, target_squad)


static func might_ignore_active(s: Dictionary, squad: int) -> bool:
	if not enabled(s) or not Registry.enabled(s, IRONSTORM_MIGHT) or not s.squads.has(squad): return false
	var record: Dictionary = s.get("detachment_stratagems", {}).get("might_machine_spirit", {}).get(squad, {})
	return not record.is_empty() and int(s.squads[squad].get("owner", -1)) == int(record.get("owner", -2)) and int(s.turn) < int(record.get("expires_turn", -1))

static func defend(s: Dictionary, attacker: int, target: int, profile: Dictionary) -> Dictionary:
	if not enabled(s): return profile
	var record: Dictionary = s.detachment_stratagems.armour.get(target, {})
	if record.get("phase_key", "") != phase_key(s): return profile
	if int(record.get("attacker", -1)) != attacker: return profile
	var copy := profile.duplicate(true)
	copy.ap = mini(0, int(copy.ap) + 1)
	return copy

static func hit_policy(s: Dictionary, squad: int, distance: float, range_inches: float) -> String:
	if not tyrant_active(s, squad) or not is_finite(distance) or not is_finite(range_inches) or range_inches <= 0.0: return ""
	if distance > range_inches / 2.0: return ""
	return "failed" if s.detachment_stratagems.tyrant[squad].led else "ones"

static func lance_wound(s: Dictionary, squad: int, profile: Dictionary) -> bool:
	return profile.get("keywords", {}).get("lance", false) == true and s.squads[squad].get("charged", false)

static func worthy_active(s: Dictionary, squad: int) -> bool:
	return enabled(s) and s.detachment_stratagems.worthy.get(squad, {}).get("phase_key", "") == phase_key(s) and not s.squads[squad].fought

static func inner_circle_duty_modifier(s: Dictionary, squad: int, destroyed_model: int = -1) -> int:
	return Families.inner_circle_duty_modifier(_facade(), s, squad, destroyed_model)

static func hold_destroyed(s: Dictionary, model: int, roller: Callable) -> Dictionary:
	return Reactions.hold_destroyed(_facade(), s, model, roller)

static func remove_lingering(s: Dictionary, squad: int = -1) -> void:
	Reactions.remove_lingering(_facade(), s, squad)

static func _lazarus_source_active(s: Dictionary, squad: int, destroyed_model: int) -> bool:
	return Reactions._lazarus_source_active(_facade(), s, squad, destroyed_model)

static func _arjac_anvil_source_active(s: Dictionary, squad: int, destroyed_model: int) -> bool:
	return Reactions._arjac_anvil_source_active(_facade(), s, squad, destroyed_model)

static func record_move(s: Dictionary, squad: int) -> void:
	Reactions.record_move(_facade(), s, squad)

static func open_movement_reaction(s: Dictionary, moved_squad: int) -> bool:
	return Reactions.open_movement_reaction(_facade(), s, moved_squad)

static func heresy_closest_enemy_targets(s: Dictionary, squad: int) -> Array[int]:
	return Reactions.heresy_closest_enemy_targets(_facade(), s, squad)

static func movement_reaction_choices(s: Dictionary, player: int) -> Array[Dictionary]:
	return Reactions.movement_reaction_choices(_facade(), s, player)

static func after_attacks(s: Dictionary, attacker: int, targets: Array, killed: int, prepared: Dictionary = {}, resolved: Dictionary = {}, melee: bool = false) -> void:
	Reactions.after_attacks(_facade(), s, attacker, targets, killed, prepared, resolved, melee)

static func _record_medusa_power_trigger(s: Dictionary, attacker: int, prepared: Dictionary) -> void:
	Reactions._record_medusa_power_trigger(_facade(), s, attacker, prepared)

static func _dark_angels_unit(s: Dictionary, player: int, squad: int) -> bool:
	return Reactions._dark_angels_unit(_facade(), s, player, squad)

static func _unit_within_destroyed_unit(s: Dictionary, source_squad: int, destroyed_squad: int, inches: float) -> bool:
	return Reactions._unit_within_destroyed_unit(_facade(), s, source_squad, destroyed_squad, inches)

static func supported_reanimation_unit(s: Dictionary, squad: int) -> bool:
	return Reactions.supported_reanimation_unit(_facade(), s, squad)

static func undying_actor(s: Dictionary) -> int:
	return Reactions.undying_actor(_facade(), s)

static func record_destroyed(s: Dictionary, model: int) -> void:
	Reactions.record_destroyed(_facade(), s, model)

static func _destroyed_deathwing_or_ravenwing_unit(s: Dictionary, squad: int, model: int) -> bool:
	return Reactions._destroyed_deathwing_or_ravenwing_unit(_facade(), s, squad, model)

static func _in_sacrifice_record(s: Dictionary, player: int, squad: int, model: int) -> Dictionary:
	return Reactions._in_sacrifice_record(_facade(), s, player, squad, model)

static func _in_sacrifice_objectives(s: Dictionary, record: Dictionary, player: int) -> Array[int]:
	return Reactions._in_sacrifice_objectives(_facade(), s, record, player)

static func _enemy_non_aircraft_in_range(s: Dictionary, player: int, objective: Dictionary) -> bool:
	return Reactions._enemy_non_aircraft_in_range(_facade(), s, player, objective)

static func _in_sacrifice_reaction_safe(s: Dictionary) -> bool:
	return Reactions._in_sacrifice_reaction_safe(_facade(), s)

static func _remove_in_sacrifice_record(s: Dictionary, record_to_remove: Dictionary) -> void:
	Reactions._remove_in_sacrifice_record(_facade(), s, record_to_remove)

static func eternal_pending(s: Dictionary, owner: int) -> bool:
	return Reactions.eternal_pending(_facade(), s, owner)

static func vengeful_actor(s: Dictionary) -> int:
	return Reactions.vengeful_actor(_facade(), s)

static func vengeful_shooter(s: Dictionary, squad: int) -> bool:
	return Reactions.vengeful_shooter(_facade(), s, squad)

static func reactive_shooting_shooter(s: Dictionary, squad: int) -> bool:
	return Reactions.reactive_shooting_shooter(_facade(), s, squad)

static func reactive_shooting_target(s: Dictionary, squad: int) -> int:
	return Reactions.reactive_shooting_target(_facade(), s, squad)

static func clear_reactive_shooting(s: Dictionary, squad: int) -> void:
	Reactions.clear_reactive_shooting(_facade(), s, squad)

static func decline_medusa_power(s: Dictionary, player: int) -> String:
	return Reactions.decline_medusa_power(_facade(), s, player)

static func clear_vengeful(s: Dictionary) -> void:
	Reactions.clear_vengeful(_facade(), s)

static func _infantry_or_mounted(s: Dictionary, squad: int) -> bool:
	for model: int in living(s, squad):
		for keyword: Variant in s.units[model].get("keywords", []):
			if str(keyword).strip_edges().to_upper() in ["INFANTRY", "MOUNTED"]: return true
	return false

static func _marine_infantry_or_mounted(s: Dictionary, squad: int) -> bool:
	var found := false
	for model: int in living(s, squad):
		var keywords: Array = s.units[model].get("keywords", [])
		if "ADEPTUS ASTARTES" not in keywords or ("INFANTRY" not in keywords and "MOUNTED" not in keywords): return false
		found = true
	return found

static func _marine_infantry(s: Dictionary, squad: int) -> bool:
	var members := living(s, squad)
	if members.is_empty(): return false
	for model: int in members:
		if not _has_keyword(s.units[model], "ADEPTUS ASTARTES") or not _has_keyword(s.units[model], "INFANTRY"): return false
	return true

static func gravis_unit(s: Dictionary, squad: int) -> bool:
	return "GRAVIS" in unit_keywords(s, squad)

static func gravis_annihilating_rule(s: Dictionary, player: int) -> String:
	if not enabled(s): return ""
	var detachment := Doctrines.detachment_for(s, player)
	if detachment == "gravis-linebreaker-force" and "gravis-linebreaker-force" in s.detachment_stratagems.get("modes", []) and Registry.enabled(s, GRAVIS_LINEBREAKER_ANNIHILATING_FORCE): return GRAVIS_LINEBREAKER_ANNIHILATING_FORCE
	if detachment == "gravis-siege-force" and "gravis-siege-force" in s.detachment_stratagems.get("modes", []) and Registry.enabled(s, GRAVIS_SIEGE_ANNIHILATING_FORCE): return GRAVIS_SIEGE_ANNIHILATING_FORCE
	return ""

static func terminator_merciless_rule(s: Dictionary, player: int) -> String:
	if not enabled(s) or "terminator-storm-force" not in s.detachment_stratagems.get("modes", []): return ""
	if Doctrines.detachment_for(s, player) == "terminator-storm-force" and Registry.enabled(s, TERMINATOR_MERCILESS_VETERANS): return TERMINATOR_MERCILESS_VETERANS
	return ""

static func terminator_fortitude_rule(s: Dictionary, player: int) -> String:
	if not enabled(s) or "terminator-storm-force" not in s.detachment_stratagems.get("modes", []): return ""
	if Doctrines.detachment_for(s, player) == "terminator-storm-force" and Registry.enabled(s, TERMINATOR_TACTICAL_DREADNOUGHT_FORTITUDE): return TERMINATOR_TACTICAL_DREADNOUGHT_FORTITUDE
	return ""

static func terminator_gunship_extraction_rule(s: Dictionary, player: int) -> String:
	if not enabled(s) or "terminator-storm-force" not in s.detachment_stratagems.get("modes", []): return ""
	if Doctrines.detachment_for(s, player) == "terminator-storm-force" and Registry.enabled(s, TERMINATOR_GUNSHIP_EXTRACTION): return TERMINATOR_GUNSHIP_EXTRACTION
	return ""

static func terminator_merciless_active(s: Dictionary, squad: int) -> bool:
	if not s.get("squads", {}).has(squad): return false
	var record: Dictionary = s.get("detachment_stratagems", {}).get("terminator_merciless", {}).get(squad, {})
	var owner := int(s.squads[squad].get("owner", -1))
	return not terminator_merciless_rule(s, owner).is_empty() and record.get("phase_key", "") == phase_key(s)

static func phobos_strike_rule(s: Dictionary, player: int) -> String:
	return Families.phobos_strike_rule(_facade(), s, player)

static func phobos_unit_hidden(s: Dictionary, squad: int) -> bool:
	return Families.phobos_unit_hidden(_facade(), s, squad)

static func phobos_strike_active(s: Dictionary, squad: int) -> bool:
	return Families.phobos_strike_active(_facade(), s, squad)

static func gravis_siege_enabled(s: Dictionary, player: int) -> bool:
	return enabled(s) and "gravis-siege-force" in s.detachment_stratagems.get("modes", []) and Doctrines.detachment_for(s, player) == "gravis-siege-force" and Registry.enabled(s, GRAVIS_SIEGE_STAND_UNYIELDING)

static func gravis_suppression_enabled(s: Dictionary, player: int) -> bool:
	return enabled(s) and "gravis-siege-force" in s.detachment_stratagems.get("modes", []) and Doctrines.detachment_for(s, player) == "gravis-siege-force" and Registry.enabled(s, GRAVIS_SIEGE_SUPPRESSION_VOLLEYS)

static func stand_unyielding_objectives(s: Dictionary, squad: int) -> Array[int]:
	var result: Array[int] = []
	if not s.squads.has(squad) or living(s, squad).is_empty(): return result
	var player := int(s.squads[squad].get("owner", -1))
	var objectives: Array = s.get("mission", {}).get("objectives", [])
	for index in range(objectives.size()):
		var objective: Dictionary = objectives[index]
		if int(objective.get("controller", 0)) != player: continue
		if squad in Objectives.controlling_squads(s, objective, Callable(Morale, "objective_control")): result.append(index)
	return result

static func stand_unyielding_squads(s: Dictionary, player: int) -> Array[int]:
	var result: Array[int] = []
	if not gravis_siege_enabled(s, player) or not s.has("stratagems") or s.phase != "movement" or int(s.active) != player: return result
	for squad: int in s.squads:
		if int(s.squads[squad].get("owner", -1)) != player or bool(s.squads[squad].get("battle_shocked", false)) or not gravis_unit(s, squad): continue
		if living(s, squad).is_empty() or stand_unyielding_objectives(s, squad).is_empty(): continue
		if int(s.cp.get(player, 0)) < maxi(0, 1 - A.discount(s, player, squad)): continue
		var available := true
		for use: Dictionary in s.stratagems.uses:
			if int(use.get("player", -1)) == player and str(use.get("phase_key", "")) == phase_key(s) and (str(use.get("stratagem", "")) == GRAVIS_SIEGE_STAND_UNYIELDING or int(use.get("squad", -1)) == squad):
				available = false
				break
		if available: result.append(squad)
	result.sort()
	return result

static func gauntlet_storm_and_secure_objectives(s: Dictionary, transport_squad: int) -> Array[int]:
	return Families.gauntlet_storm_and_secure_objectives(_facade(), s, transport_squad)

static func gauntlet_storm_and_secure_squads(s: Dictionary, player: int) -> Array[int]:
	return Families.gauntlet_storm_and_secure_squads(_facade(), s, player)

static func _mounted_or_speeder(s: Dictionary, squad: int) -> bool:
	if not s.squads.has(squad): return false
	var found := false
	for model: int in living(s, squad):
		found = true
		if not _has_keyword(s.units[model], "ADEPTUS ASTARTES") or not (_has_keyword(s.units[model], "MOUNTED") or _has_keyword(s.units[model], "SPEEDER")): return false
	return found

static func _spearpoint_reactive_unit(s: Dictionary, squad: int) -> bool:
	if not spearpoint_unit(s, squad): return false
	for model: int in living(s, squad):
		for keyword: String in ["INFANTRY", "MOUNTED", "SPEEDER"]:
			if _has_keyword(s.units[model], keyword): return true
	return false

static func _within(s: Dictionary, squad: int, other: int, inches: float) -> bool:
	for model: int in living(s, squad):
		if G.distance_to_target(s, s.units[model], other) <= inches + 0.001: return true
	return false

static func tactics_position_error(s: Dictionary, model: int, point: Vector2) -> String:
	return Reactions.tactics_position_error(_facade(), s, model, point)

static func confirm_tactics(s: Dictionary) -> Dictionary:
	return Reactions.confirm_tactics(_facade(), s)

static func eternal_position_error(s: Dictionary, model: int, point: Vector2) -> String:
	return Reactions.eternal_position_error(_facade(), s, model, point)

static func confirm_eternal(s: Dictionary) -> Dictionary:
	return Reactions.confirm_eternal(_facade(), s)

static func _has_keyword(unit: Dictionary, word: String) -> bool:
	return Reactions._has_keyword(_facade(), unit, word)

static func _character_unit(s: Dictionary, squad: int) -> bool:
	return Reactions._character_unit(_facade(), s, squad)

static func _near_wiped(s: Dictionary, squad: int, wiped: Array, inches: float) -> bool:
	return Reactions._near_wiped(_facade(), s, squad, wiped, inches)

static func _destroyed_record(s: Dictionary, player: int, squad: int, model: int) -> Dictionary:
	return Reactions._destroyed_record(_facade(), s, player, squad, model)

static func _free_squad(s: Dictionary) -> int:
	return Reactions._free_squad(_facade(), s)

static func _detach_revived(s: Dictionary, model: int) -> void:
	Reactions._detach_revived(_facade(), s, model)
