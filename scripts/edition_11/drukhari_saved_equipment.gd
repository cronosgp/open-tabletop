extends RefCounted
## Saved-equipment adapter for all 17 option-bearing Drukhari App v1.2 datasheets
## (47 Datasheets_options rows; the 6 option-free sheets remain fixed-loadout).

const CurrentDrukhari = preload("res://scripts/edition_11/current_reference_drukhari_profiles.gd")

const ARCHON := "40kdc:11e:drukhari:archon"
const KABALITE_WARRIORS := "40kdc:11e:drukhari:kabalite-warriors"
const WYCHES := "40kdc:11e:drukhari:wyches"
const INCUBI := "40kdc:11e:drukhari:incubi"
const WRACKS := "40kdc:11e:drukhari:wracks"
const RAIDER := "40kdc:11e:drukhari:raider"
const VENOM := "40kdc:11e:drukhari:venom"
const REAVERS := "40kdc:11e:drukhari:reavers"
const HELLIONS := "40kdc:11e:drukhari:hellions"
const RAZORWING_JETFIGHTER := "40kdc:11e:drukhari:razorwing-jetfighter"
const VOIDRAVEN_BOMBER := "40kdc:11e:drukhari:voidraven-bomber"
const SCOURGES_HEAVY_WEAPONS := "40kdc:11e:drukhari:scourges-with-heavy-weapons"
const TALOS := "40kdc:11e:drukhari:talos"
const CRONOS := "40kdc:11e:drukhari:cronos"
const RAVAGER := "40kdc:11e:drukhari:ravager"
const HAND_OF_THE_ARCHON := "40kdc:11e:drukhari:hand-of-the-archon"
const SCOURGES_SHARDCARBINES := "40kdc:11e:drukhari:scourges-with-shardcarbines"

const ARCHON_PISTOL_FIELD := "drukhari_archon_pistol_slot"
const ARCHON_MELEE_FIELD := "drukhari_archon_melee_slot"
const RAIDER_GUN_FIELD := "drukhari_raider_gun"
const VENOM_GUN_FIELD := "drukhari_venom_gun"
const RAZORWING_MAIN_FIELD := "drukhari_razorwing_main_guns"
const RAZORWING_NOSE_FIELD := "drukhari_razorwing_nose_gun"
const VOIDRAVEN_MAIN_FIELD := "drukhari_voidraven_guns"
const VOIDRAVEN_MISSILES_FIELD := "drukhari_voidraven_missiles"
const RAVAGER_GUN_1_FIELD := "drukhari_ravager_gun_1"
const RAVAGER_GUN_2_FIELD := "drukhari_ravager_gun_2"
const RAVAGER_GUN_3_FIELD := "drukhari_ravager_gun_3"

const KABALITE_SYBARITE_MELEE_FIELD := "drukhari_kabalite_sybarite_melee"
const KABALITE_SYBARITE_RANGED_FIELD := "drukhari_kabalite_sybarite_ranged"
const KABALITE_SYBARITE_GEAR_FIELD := "drukhari_kabalite_sybarite_gear"
const KABALITE_WARRIOR_WEAPON_FIELD := "drukhari_kabalite_weapon"

const WYCHES_HEKATRIX_PISTOL_FIELD := "drukhari_wyches_hekatrix_pistol"
const WYCHES_HEKATRIX_MELEE_FIELD := "drukhari_wyches_hekatrix_melee"
const WYCHES_LOADOUT_FIELD := "drukhari_wyches_loadout"

const INCUBI_KLAIVEX_WEAPON_FIELD := "drukhari_incubi_klaivex_weapon"
const INCUBI_SHRINE_TOKENS_FIELD := "drukhari_incubi_shrine_tokens"

const WRACKS_ACOTHYST_LOADOUT_FIELD := "drukhari_wracks_acothyst_loadout"
const WRACKS_WARRIOR_LOADOUT_FIELD := "drukhari_wracks_warrior_loadout"

const REAVERS_GUN_FIELD := "drukhari_reavers_gun"
const REAVERS_GEAR_FIELD := "drukhari_reavers_gear"

const HELLIONS_HELLIARCH_WEAPONS_FIELD := "drukhari_hellions_helliarch_weapons"
const HELLIONS_PGL_FIELD := "drukhari_hellions_pgl"

const SCOURGES_HW_SOLARITE_FIELD := "drukhari_scourges_hw_solarite"
const SCOURGES_HW_WEAPON_FIELD := "drukhari_scourges_hw_weapon"

const TALOS_RANGED_FIELD := "drukhari_talos_ranged"
const TALOS_ARM_1_FIELD := "drukhari_talos_arm_1"
const TALOS_ARM_2_FIELD := "drukhari_talos_arm_2"

const CRONOS_VORTEX_FIELD := "drukhari_cronos_vortex"

const HOA_ARCHSYBARITE_MELEE_FIELD := "drukhari_hoa_archsybarite_melee"
const HOA_ARCHSYBARITE_RANGED_FIELD := "drukhari_hoa_archsybarite_ranged"
const HOA_ARCHSYBARITE_GEAR_FIELD := "drukhari_hoa_archsybarite_gear"
const HOA_AGENT_LOADOUT_FIELD := "drukhari_hoa_agent_loadout"

const SCOURGES_SC_SOLARITE_FIELD := "drukhari_scourges_sc_solarite"
const SCOURGES_SC_WEAPON_FIELD := "drukhari_scourges_sc_weapon"

static func supports(definition: String) -> bool:
	return definition in [
		ARCHON, KABALITE_WARRIORS, WYCHES, INCUBI, WRACKS,
		RAIDER, VENOM, REAVERS, HELLIONS, RAZORWING_JETFIGHTER, VOIDRAVEN_BOMBER,
		SCOURGES_HEAVY_WEAPONS, TALOS, CRONOS, RAVAGER, HAND_OF_THE_ARCHON, SCOURGES_SHARDCARBINES,
	]

static func is_model_scoped(definition: String) -> bool:
	return definition in [
		KABALITE_WARRIORS, WYCHES, INCUBI, WRACKS,
		REAVERS, HELLIONS, SCOURGES_HEAVY_WEAPONS, TALOS, CRONOS,
		HAND_OF_THE_ARCHON, SCOURGES_SHARDCARBINES,
	]

static func _identity(definition: String) -> String:
	return definition.get_slice(":", 3)

static func _size_supported(definition: String, models: int) -> bool:
	if definition in [ARCHON, RAIDER, VENOM, RAZORWING_JETFIGHTER, VOIDRAVEN_BOMBER, RAVAGER]:
		return models == 1
	if definition in [KABALITE_WARRIORS, WYCHES, HAND_OF_THE_ARCHON]:
		return models == 10
	if definition in [SCOURGES_HEAVY_WEAPONS, SCOURGES_SHARDCARBINES]:
		return models == 5
	if definition in [INCUBI, HELLIONS]:
		return models in [5, 10]
	if definition == WRACKS:
		return models in [5, 8, 10]
	if definition == REAVERS:
		return models in [3, 6]
	if definition in [TALOS, CRONOS]:
		return models in [1, 2]
	return false

static func defaults(definition: String) -> Dictionary:
	if definition == ARCHON:
		return {ARCHON_PISTOL_FIELD: "splinter-pistol", ARCHON_MELEE_FIELD: "huskblade"}
	if definition == RAIDER:
		return {RAIDER_GUN_FIELD: "dark-lance"}
	if definition == VENOM:
		return {VENOM_GUN_FIELD: "twin-splinter-rifle"}
	if definition == RAZORWING_JETFIGHTER:
		return {RAZORWING_MAIN_FIELD: "dark-lances", RAZORWING_NOSE_FIELD: "twin-splinter-rifle"}
	if definition == VOIDRAVEN_BOMBER:
		return {VOIDRAVEN_MAIN_FIELD: "void-lances", VOIDRAVEN_MISSILES_FIELD: "none"}
	if definition == RAVAGER:
		return {RAVAGER_GUN_1_FIELD: "dark-lance", RAVAGER_GUN_2_FIELD: "dark-lance", RAVAGER_GUN_3_FIELD: "dark-lance"}
	if is_model_scoped(definition):
		return defaults_for_model(definition, 1, 0)
	return {}

static func defaults_for_model(definition: String, _models: int, model_index: int) -> Dictionary:
	if not is_model_scoped(definition):
		return defaults(definition)
	if definition == KABALITE_WARRIORS:
		if model_index == 0:
			return {
				KABALITE_SYBARITE_MELEE_FIELD: "close-combat-weapon",
				KABALITE_SYBARITE_RANGED_FIELD: "splinter-rifle",
				KABALITE_SYBARITE_GEAR_FIELD: "none",
			}
		return {KABALITE_WARRIOR_WEAPON_FIELD: "splinter-rifle"}
	if definition == WYCHES:
		if model_index == 0:
			return {WYCHES_HEKATRIX_PISTOL_FIELD: "splinter-pistol", WYCHES_HEKATRIX_MELEE_FIELD: "hekatarii-blade"}
		return {WYCHES_LOADOUT_FIELD: "default"}
	if definition == INCUBI:
		if model_index == 0:
			return {INCUBI_KLAIVEX_WEAPON_FIELD: "klaive", INCUBI_SHRINE_TOKENS_FIELD: "0"}
		return {}
	if definition == WRACKS:
		if model_index == 0:
			return {WRACKS_ACOTHYST_LOADOUT_FIELD: "twin-torturers-tools"}
		return {WRACKS_WARRIOR_LOADOUT_FIELD: "twin-torturers-tools"}
	if definition == REAVERS:
		return {REAVERS_GUN_FIELD: "splinter-rifle", REAVERS_GEAR_FIELD: "none"}
	if definition == HELLIONS:
		if model_index == 0:
			return {HELLIONS_HELLIARCH_WEAPONS_FIELD: "hellglaive", HELLIONS_PGL_FIELD: "none"}
		return {}
	if definition == SCOURGES_HEAVY_WEAPONS:
		if model_index == 0:
			return {SCOURGES_HW_SOLARITE_FIELD: "shardcarbine"}
		return {SCOURGES_HW_WEAPON_FIELD: "splinter-cannon"}
	if definition == TALOS:
		return {TALOS_RANGED_FIELD: "twin-splinter-cannon", TALOS_ARM_1_FIELD: "macro-scalpel", TALOS_ARM_2_FIELD: "macro-scalpel"}
	if definition == CRONOS:
		return {CRONOS_VORTEX_FIELD: "none"}
	if definition == HAND_OF_THE_ARCHON:
		if model_index == 0:
			return {
				HOA_ARCHSYBARITE_MELEE_FIELD: "close-combat-weapon",
				HOA_ARCHSYBARITE_RANGED_FIELD: "splinter-rifle",
				HOA_ARCHSYBARITE_GEAR_FIELD: "none",
			}
		return {HOA_AGENT_LOADOUT_FIELD: "splinter-rifle"}
	if definition == SCOURGES_SHARDCARBINES:
		if model_index == 0:
			return {SCOURGES_SC_SOLARITE_FIELD: "shardcarbine"}
		return {SCOURGES_SC_WEAPON_FIELD: "shardcarbine"}
	return {}

static func role(definition: String, _models: int, model_index: int) -> String:
	if definition == KABALITE_WARRIORS:
		return "sybarite" if model_index == 0 else "kabalite-warrior"
	if definition == WYCHES:
		return "hekatrix" if model_index == 0 else "wych"
	if definition == INCUBI:
		return "klaivex" if model_index == 0 else "incubi"
	if definition == WRACKS:
		return "acothyst" if model_index == 0 else "wrack"
	if definition == REAVERS:
		return "arena-champion" if model_index == 0 else "reaver"
	if definition == HELLIONS:
		return "helliarch" if model_index == 0 else "hellion"
	if definition in [SCOURGES_HEAVY_WEAPONS, SCOURGES_SHARDCARBINES]:
		return "solarite" if model_index == 0 else "scourge"
	if definition == TALOS:
		return "talos"
	if definition == CRONOS:
		return "cronos"
	if definition == HAND_OF_THE_ARCHON:
		return "archsybarite" if model_index == 0 else "kabalite-agent"
	return "model" if supports(definition) else ""

static func model_label(definition: String, models: int, model_index: int) -> String:
	if definition == KABALITE_WARRIORS:
		return "Sybarite" if model_index == 0 else "Kabalite Warrior %d" % model_index
	if definition == WYCHES:
		return "Hekatrix" if model_index == 0 else "Wych %d" % model_index
	if definition == INCUBI:
		return "Klaivex" if model_index == 0 else "Incubus %d" % model_index
	if definition == WRACKS:
		return "Acothyst" if model_index == 0 else "Wrack %d" % model_index
	if definition == REAVERS:
		return "Arena Champion" if model_index == 0 else "Reaver %d" % model_index
	if definition == HELLIONS:
		return "Helliarch" if model_index == 0 else "Hellion %d" % model_index
	if definition in [SCOURGES_HEAVY_WEAPONS, SCOURGES_SHARDCARBINES]:
		return "Solarite" if model_index == 0 else "Scourge %d" % model_index
	if definition == TALOS:
		return "Talos %d" % (model_index + 1)
	if definition == CRONOS:
		return "Cronos %d" % (model_index + 1)
	if definition == HAND_OF_THE_ARCHON:
		return "Kabalite Archsybarite" if model_index == 0 else "Kabalite Agent %d" % model_index
	var profile := CurrentDrukhari.profile(_identity(definition))
	var name := str(profile.get("name", _identity(definition)))
	return name if models <= 1 else "%s %d" % [name, model_index + 1]

static func controls(definition: String) -> Array[Dictionary]:
	if definition == ARCHON:
		return [
			{"field": ARCHON_PISTOL_FIELD, "label": "Ranged / Wargear Slot", "choices": [
				{"id": "splinter-pistol", "label": "Splinter pistol"},
				{"id": "blast-pistol", "label": "Blast pistol"},
				{"id": "soul-trap", "label": "Soul trap"},
			]},
			{"field": ARCHON_MELEE_FIELD, "label": "Melee Weapon", "choices": [
				{"id": "huskblade", "label": "Huskblade"},
				{"id": "agoniser", "label": "Agoniser"},
				{"id": "master-crafted-power-weapon", "label": "Master-crafted power weapon"},
			]},
		]
	if definition == RAIDER:
		return [
			{"field": RAIDER_GUN_FIELD, "label": "Primary Weapon", "choices": [
				{"id": "dark-lance", "label": "Dark lance"},
				{"id": "disintegrator-cannon", "label": "Disintegrator cannon"},
			]},
		]
	if definition == VENOM:
		return [
			{"field": VENOM_GUN_FIELD, "label": "Secondary Weapon", "choices": [
				{"id": "twin-splinter-rifle", "label": "Twin splinter rifle"},
				{"id": "splinter-cannon", "label": "Splinter cannon"},
			]},
		]
	if definition == RAZORWING_JETFIGHTER:
		return [
			{"field": RAZORWING_MAIN_FIELD, "label": "Wing Mounts (x2)", "choices": [
				{"id": "dark-lances", "label": "2 Dark lances"},
				{"id": "disintegrator-cannons", "label": "2 Disintegrator cannons"},
			]},
			{"field": RAZORWING_NOSE_FIELD, "label": "Nose Weapon", "choices": [
				{"id": "twin-splinter-rifle", "label": "Twin splinter rifle"},
				{"id": "splinter-cannon", "label": "Splinter cannon"},
			]},
		]
	if definition == VOIDRAVEN_BOMBER:
		return [
			{"field": VOIDRAVEN_MAIN_FIELD, "label": "Primary Weapons (x2)", "choices": [
				{"id": "void-lances", "label": "2 Void lances"},
				{"id": "dark-scythes", "label": "2 Dark scythes"},
			]},
			{"field": VOIDRAVEN_MISSILES_FIELD, "label": "Voidraven Missiles", "choices": [
				{"id": "none", "label": "None"},
				{"id": "voidraven-missiles", "label": "Voidraven missiles"},
			]},
		]
	if definition == RAVAGER:
		var gun_choices := [
			{"id": "dark-lance", "label": "Dark lance (+5 pts)"},
			{"id": "disintegrator-cannon", "label": "Disintegrator cannon (+0 pts)"},
		]
		return [
			{"field": RAVAGER_GUN_1_FIELD, "label": "Prow / Turret Mount 1", "choices": gun_choices.duplicate(true)},
			{"field": RAVAGER_GUN_2_FIELD, "label": "Sponson Mount 2", "choices": gun_choices.duplicate(true)},
			{"field": RAVAGER_GUN_3_FIELD, "label": "Sponson Mount 3", "choices": gun_choices.duplicate(true)},
		]
	if is_model_scoped(definition):
		return controls_for_model(definition, 10 if definition in [KABALITE_WARRIORS, WYCHES, HAND_OF_THE_ARCHON] else 5, 0)
	return []

static func controls_for_model(definition: String, models: int, model_index: int) -> Array[Dictionary]:
	if not is_model_scoped(definition):
		return controls(definition)
	if definition == KABALITE_WARRIORS:
		if model_index == 0:
			return [
				{"field": KABALITE_SYBARITE_MELEE_FIELD, "label": "Sybarite Melee Weapon", "choices": [
					{"id": "close-combat-weapon", "label": "Close combat weapon"},
					{"id": "power-weapon", "label": "Power weapon"},
				]},
				{"field": KABALITE_SYBARITE_RANGED_FIELD, "label": "Sybarite Ranged Weapon", "choices": [
					{"id": "splinter-rifle", "label": "Splinter rifle"},
					{"id": "blast-pistol", "label": "Blast pistol"},
					{"id": "splinter-pistol", "label": "Splinter pistol"},
				]},
				{"field": KABALITE_SYBARITE_GEAR_FIELD, "label": "Sybarite Wargear", "choices": [
					{"id": "none", "label": "None"},
					{"id": "kabalite-icon", "label": "Kabalite icon"},
					{"id": "phantasm-grenade-launcher", "label": "Phantasm grenade launcher"},
				]},
			]
		return [
			{"field": KABALITE_WARRIOR_WEAPON_FIELD, "label": "Warrior Special Weapon", "choices": [
				{"id": "splinter-rifle", "label": "Splinter rifle"},
				{"id": "blaster", "label": "Blaster (max 1/unit)"},
				{"id": "dark-lance", "label": "Dark lance (max 1/unit)"},
				{"id": "shredder", "label": "Shredder (max 1/unit)"},
				{"id": "splinter-cannon", "label": "Splinter cannon (max 1/unit)"},
			]},
		]
	if definition == WYCHES:
		if model_index == 0:
			return [
				{"field": WYCHES_HEKATRIX_PISTOL_FIELD, "label": "Hekatrix Pistol", "choices": [
					{"id": "splinter-pistol", "label": "Splinter pistol"},
					{"id": "blast-pistol", "label": "Blast pistol"},
				]},
				{"field": WYCHES_HEKATRIX_MELEE_FIELD, "label": "Hekatrix Melee Weapon", "choices": [
					{"id": "hekatarii-blade", "label": "Hekatarii blade"},
					{"id": "power-weapon", "label": "Power weapon"},
				]},
			]
		return [
			{"field": WYCHES_LOADOUT_FIELD, "label": "Wych Loadout", "choices": [
				{"id": "default", "label": "Splinter pistol & Hekatarii blade"},
				{"id": "gladiatorial-weapons", "label": "Gladiatorial weapons (max 3/unit)"},
			]},
		]
	if definition == INCUBI:
		if model_index == 0:
			var token_choices: Array[Dictionary] = [
				{"id": "0", "label": "None"},
				{"id": "1", "label": "1 Incubi Shrine token"},
			]
			if models >= 10:
				token_choices.append({"id": "2", "label": "2 Incubi Shrine tokens"})
			return [
				{"field": INCUBI_KLAIVEX_WEAPON_FIELD, "label": "Klaivex Weapon", "choices": [
					{"id": "klaive", "label": "Klaive"},
					{"id": "demiklaives", "label": "Demiklaives"},
				]},
				{"field": INCUBI_SHRINE_TOKENS_FIELD, "label": "Incubi Shrine Tokens", "choices": token_choices},
			]
		return []
	if definition == WRACKS:
		if model_index == 0:
			return [
				{"field": WRACKS_ACOTHYST_LOADOUT_FIELD, "label": "Acothyst Loadout", "choices": [
					{"id": "twin-torturers-tools", "label": "Twin torturer's tools"},
					{"id": "power-weapon-and-tools", "label": "Power weapon & torturer's tools"},
					{"id": "hexrifle", "label": "Hexrifle & torturer's tools"},
					{"id": "liquifier-gun", "label": "Liquifier gun & torturer's tools"},
					{"id": "ossefactor", "label": "Ossefactor & torturer's tools"},
					{"id": "stinger-pistol", "label": "Stinger pistol & torturer's tools"},
					{"id": "hexrifle-power-weapon", "label": "Hexrifle & power weapon"},
					{"id": "liquifier-gun-power-weapon", "label": "Liquifier gun & power weapon"},
					{"id": "ossefactor-power-weapon", "label": "Ossefactor & power weapon"},
					{"id": "stinger-pistol-power-weapon", "label": "Stinger pistol & power weapon"},
				]},
			]
		return [
			{"field": WRACKS_WARRIOR_LOADOUT_FIELD, "label": "Wrack Special Loadout", "choices": [
				{"id": "twin-torturers-tools", "label": "Twin torturer's tools"},
				{"id": "hexrifle", "label": "Hexrifle & torturer's tools"},
				{"id": "liquifier-gun", "label": "Liquifier gun & torturer's tools"},
				{"id": "ossefactor", "label": "Ossefactor & torturer's tools"},
				{"id": "stinger-pistol", "label": "Stinger pistol & torturer's tools"},
			]},
		]
	if definition == REAVERS:
		return [
			{"field": REAVERS_GUN_FIELD, "label": "Ranged Replacement (1 per 3)", "choices": [
				{"id": "splinter-rifle", "label": "Splinter rifle"},
				{"id": "blaster", "label": "Blaster"},
				{"id": "heat-lance", "label": "Heat lance"},
			]},
			{"field": REAVERS_GEAR_FIELD, "label": "Optional Wargear (1 per 3)", "choices": [
				{"id": "none", "label": "None"},
				{"id": "cluster-caltrops", "label": "Cluster caltrops"},
				{"id": "grav-talon", "label": "Grav-talon"},
			]},
		]
	if definition == HELLIONS:
		if model_index == 0:
			return [
				{"field": HELLIONS_HELLIARCH_WEAPONS_FIELD, "label": "Helliarch Weapons", "choices": [
					{"id": "hellglaive", "label": "Hellglaive"},
					{"id": "splinter-pistol-power-weapon", "label": "Splinter pistol & power weapon"},
					{"id": "splinter-pistol-stunclaw", "label": "Splinter pistol & stunclaw"},
					{"id": "splinter-pistol-power-weapon-hellglaive", "label": "Splinter pistol, power weapon & hellglaive"},
					{"id": "splinter-pistol-stunclaw-hellglaive", "label": "Splinter pistol, stunclaw & hellglaive"},
				]},
				{"field": HELLIONS_PGL_FIELD, "label": "Phantasm Grenade Launcher", "choices": [
					{"id": "none", "label": "None"},
					{"id": "phantasm-grenade-launcher", "label": "Phantasm grenade launcher"},
				]},
			]
		return []
	if definition == SCOURGES_HEAVY_WEAPONS:
		if model_index == 0:
			return [
				{"field": SCOURGES_HW_SOLARITE_FIELD, "label": "Solarite Loadout", "choices": [
					{"id": "shardcarbine", "label": "Shardcarbine & close combat weapon"},
					{"id": "blast-pistol-power-weapon", "label": "Blast pistol & power weapon"},
					{"id": "splinter-pistol-power-weapon", "label": "Splinter pistol & power weapon"},
				]},
			]
		return [
			{"field": SCOURGES_HW_WEAPON_FIELD, "label": "Heavy Weapon", "choices": [
				{"id": "splinter-cannon", "label": "Splinter cannon (+0 pts)"},
				{"id": "blaster", "label": "Blaster (+0 pts)"},
				{"id": "dark-lance", "label": "Dark lance (+5 pts)"},
				{"id": "haywire-blaster", "label": "Haywire blaster (+5 pts)"},
				{"id": "heat-lance", "label": "Heat lance (+0 pts)"},
				{"id": "shredder", "label": "Shredder (+0 pts)"},
			]},
		]
	if definition == TALOS:
		return [
			{"field": TALOS_RANGED_FIELD, "label": "Tail / Ranged Mount", "choices": [
				{"id": "twin-splinter-cannon", "label": "Twin splinter cannon (+0 pts)"},
				{"id": "stinger-pod", "label": "Stinger pod (+0 pts)"},
				{"id": "twin-haywire-blaster", "label": "Twin haywire blaster (+5 pts)"},
				{"id": "twin-heat-lance", "label": "Twin heat lance (+0 pts)"},
			]},
			{"field": TALOS_ARM_1_FIELD, "label": "Left Arm", "choices": [
				{"id": "macro-scalpel", "label": "Macro-scalpel"},
				{"id": "talos-ichor-injector", "label": "Talos ichor injector"},
				{"id": "twin-liquifier-gun", "label": "Twin liquifier gun"},
			]},
			{"field": TALOS_ARM_2_FIELD, "label": "Right Arm", "choices": [
				{"id": "macro-scalpel", "label": "Macro-scalpel"},
				{"id": "chain-flails", "label": "Chain-flails"},
				{"id": "talos-gauntlet", "label": "Talos gauntlet"},
			]},
		]
	if definition == CRONOS:
		return [
			{"field": CRONOS_VORTEX_FIELD, "label": "Optional Spirit Vortex", "choices": [
				{"id": "none", "label": "None (improves Pain Engine roll)"},
				{"id": "spirit-vortex", "label": "Spirit vortex"},
			]},
		]
	if definition == HAND_OF_THE_ARCHON:
		if model_index == 0:
			return [
				{"field": HOA_ARCHSYBARITE_MELEE_FIELD, "label": "Archsybarite Melee Weapon", "choices": [
					{"id": "close-combat-weapon", "label": "Close combat weapon"},
					{"id": "power-weapon", "label": "Power weapon"},
				]},
				{"field": HOA_ARCHSYBARITE_RANGED_FIELD, "label": "Archsybarite Ranged Weapon", "choices": [
					{"id": "splinter-rifle", "label": "Splinter rifle"},
					{"id": "blast-pistol", "label": "Blast pistol"},
					{"id": "splinter-pistol", "label": "Splinter pistol"},
				]},
				{"field": HOA_ARCHSYBARITE_GEAR_FIELD, "label": "Archsybarite Wargear", "choices": [
					{"id": "none", "label": "None"},
					{"id": "kabalite-icon", "label": "Kabalite icon"},
					{"id": "phantasm-grenade-launcher", "label": "Phantasm grenade launcher"},
				]},
			]
		return [
			{"field": HOA_AGENT_LOADOUT_FIELD, "label": "Agent Specialist Wargear", "choices": [
				{"id": "splinter-rifle", "label": "Splinter rifle"},
				{"id": "blaster", "label": "Blaster (shares max 1 w/ shredder)"},
				{"id": "shredder", "label": "Shredder (shares max 1 w/ blaster)"},
				{"id": "dark-lance", "label": "Dark lance (shares max 1 w/ cannon)"},
				{"id": "splinter-cannon", "label": "Splinter cannon (shares max 1 w/ lance)"},
				{"id": "stinger-pistol", "label": "Stinger pistol (max 1/unit)"},
				{"id": "shardcarbine", "label": "Shardcarbine (max 1/unit)"},
				{"id": "pain-sculptors", "label": "Pain sculptors (max 1/unit)"},
				{"id": "razorflail", "label": "Splinter pistol & razorflail (max 1/unit)"},
				{"id": "stimm-needler", "label": "Splinter rifle & stimm-needler (max 1/unit)"},
			]},
		]
	if definition == SCOURGES_SHARDCARBINES:
		if model_index == 0:
			return [
				{"field": SCOURGES_SC_SOLARITE_FIELD, "label": "Solarite Loadout", "choices": [
					{"id": "shardcarbine", "label": "Shardcarbine & close combat weapon"},
					{"id": "blast-pistol-power-weapon", "label": "Blast pistol & power weapon"},
					{"id": "splinter-pistol-power-weapon", "label": "Splinter pistol & power weapon"},
				]},
			]
		return [
			{"field": SCOURGES_SC_WEAPON_FIELD, "label": "Scourge Weapon", "choices": [
				{"id": "shardcarbine", "label": "Shardcarbine"},
				{"id": "blaster", "label": "Blaster (shares max 1 w/ shredder)"},
				{"id": "shredder", "label": "Shredder (shares max 1 w/ blaster)"},
			]},
		]
	return []

static func _entry_matches_controls(entry: Variant, model_controls: Array[Dictionary]) -> bool:
	if not entry is Dictionary:
		return false
	var dict: Dictionary = entry
	var allowed_fields: Dictionary = {}
	for ctrl: Dictionary in model_controls:
		var field := str(ctrl.get("field", ""))
		var valid_ids: Array[String] = []
		for ch: Variant in ctrl.get("choices", []):
			if ch is Dictionary:
				valid_ids.append(str(ch.get("id", "")))
		allowed_fields[field] = valid_ids
	for k: Variant in dict:
		if not (k is String) or not allowed_fields.has(str(k)):
			return false
		var val := str(dict[k])
		var ids: Array[String] = allowed_fields[str(k)]
		if val not in ids:
			return false
	return true

static func _unit_caps_error(definition: String, loadout: Array, models: int) -> String:
	if definition == KABALITE_WARRIORS:
		var counts := {"blaster": 0, "dark-lance": 0, "shredder": 0, "splinter-cannon": 0}
		for i in range(1, models):
			var eq: Dictionary = loadout[i]
			var w := str(eq.get(KABALITE_WARRIOR_WEAPON_FIELD, "splinter-rifle"))
			if counts.has(w):
				counts[w] = int(counts[w]) + 1
				if int(counts[w]) > 1:
					return "Kabalite Warriors can equip at most 1 %s per 10 models." % w
	elif definition == WYCHES:
		var glad := 0
		for i in range(1, models):
			if str(loadout[i].get(WYCHES_LOADOUT_FIELD, "default")) == "gladiatorial-weapons":
				glad += 1
		if glad > 3:
			return "At most 3 Wyches can take gladiatorial weapons."
	elif definition == INCUBI:
		var tokens := int(str(loadout[0].get(INCUBI_SHRINE_TOKENS_FIELD, "0")))
		if tokens < 0 or tokens > floori(float(models) / 5.0):
			return "Incubi may take at most 1 Incubi Shrine token per 5 models."
	elif definition == WRACKS:
		var max_each := floori(float(models) / 5.0)
		var counts := {"hexrifle": 0, "liquifier-gun": 0, "ossefactor": 0, "stinger-pistol": 0}
		for i in range(models):
			var raw := str(loadout[i].get(WRACKS_ACOTHYST_LOADOUT_FIELD if i == 0 else WRACKS_WARRIOR_LOADOUT_FIELD, "twin-torturers-tools"))
			for special: String in counts:
				if raw.begins_with(special):
					counts[special] = int(counts[special]) + 1
					if int(counts[special]) > max_each:
						return "Wracks may take at most %d %s for %d models." % [max_each, special, models]
	elif definition == REAVERS:
		var max_each := floori(float(models) / 3.0)
		var guns := 0
		var gears := 0
		for i in range(models):
			if str(loadout[i].get(REAVERS_GUN_FIELD, "splinter-rifle")) != "splinter-rifle":
				guns += 1
			if str(loadout[i].get(REAVERS_GEAR_FIELD, "none")) != "none":
				gears += 1
		if guns > max_each or gears > max_each:
			return "Reavers may replace at most 1 splinter rifle and equip 1 special wargear per 3 models."
	elif definition == HAND_OF_THE_ARCHON:
		var blaster_shredder := 0
		var lance_cannon := 0
		var uniques := {"stinger-pistol": 0, "shardcarbine": 0, "pain-sculptors": 0, "razorflail": 0, "stimm-needler": 0}
		for i in range(1, models):
			var w := str(loadout[i].get(HOA_AGENT_LOADOUT_FIELD, "splinter-rifle"))
			if w in ["blaster", "shredder"]:
				blaster_shredder += 1
			elif w in ["dark-lance", "splinter-cannon"]:
				lance_cannon += 1
			elif uniques.has(w):
				uniques[w] = int(uniques[w]) + 1
				if int(uniques[w]) > 1:
					return "Hand of the Archon can include at most 1 %s." % w
		if blaster_shredder > 1 or lance_cannon > 1:
			return "Hand of the Archon can replace only 1 splinter rifle with blaster/shredder and 1 with dark lance/splinter cannon."
	elif definition == SCOURGES_SHARDCARBINES:
		var special := 0
		for i in range(1, models):
			if str(loadout[i].get(SCOURGES_SC_WEAPON_FIELD, "shardcarbine")) != "shardcarbine":
				special += 1
		if special > 1:
			return "Scourges with Shardcarbines can replace at most 1 Scourge's shardcarbine with a blaster or shredder."
	return ""

static func valid(definition: String, equipment: Variant, models: int) -> bool:
	if not supports(definition) or not _size_supported(definition, models):
		return false
	if is_model_scoped(definition):
		if equipment is Array:
			return valid_saved(definition, equipment, models)
		return _entry_matches_controls(equipment, controls_for_model(definition, models, 0))
	return _entry_matches_controls(equipment, controls(definition))

static func valid_for_model(definition: String, equipment: Variant, models: int, model_index: int) -> bool:
	if not supports(definition) or not _size_supported(definition, models):
		return false
	if model_index < 0 or model_index >= models:
		return false
	if not is_model_scoped(definition):
		return valid(definition, equipment, models)
	return _entry_matches_controls(equipment, controls_for_model(definition, models, model_index))

static func valid_saved(definition: String, loadout: Variant, models: int) -> bool:
	if not supports(definition) or not _size_supported(definition, models):
		return false
	if not is_model_scoped(definition):
		return valid(definition, loadout, models)
	if not loadout is Array or loadout.size() != models:
		return false
	for i in range(models):
		if not valid_for_model(definition, loadout[i], models, i):
			return false
	return _unit_caps_error(definition, loadout, models).is_empty()

static func points(definition: String, loadout: Variant, models: int) -> int:
	if definition == RAVAGER:
		var d: Dictionary = loadout[0] if (loadout is Array and not loadout.is_empty() and loadout[0] is Dictionary) else (loadout if loadout is Dictionary else defaults(definition))
		var lances := 0
		for field: String in [RAVAGER_GUN_1_FIELD, RAVAGER_GUN_2_FIELD, RAVAGER_GUN_3_FIELD]:
			if str(d.get(field, "dark-lance")) == "dark-lance":
				lances += 1
		return lances * 5
	if definition == SCOURGES_HEAVY_WEAPONS:
		var total := 0
		if loadout is Array:
			for i in range(1, mini(models, loadout.size())):
				if loadout[i] is Dictionary:
					var w := str(loadout[i].get(SCOURGES_HW_WEAPON_FIELD, "splinter-cannon"))
					if w in ["dark-lance", "haywire-blaster"]:
						total += 5
		elif loadout is Dictionary:
			var w := str(loadout.get(SCOURGES_HW_WEAPON_FIELD, "splinter-cannon"))
			if w in ["dark-lance", "haywire-blaster"]:
				total += 5
		return total
	if definition == TALOS:
		var total := 0
		if loadout is Array:
			for i in range(mini(models, loadout.size())):
				if loadout[i] is Dictionary and str(loadout[i].get(TALOS_RANGED_FIELD, "twin-splinter-cannon")) == "twin-haywire-blaster":
					total += 5
		elif loadout is Dictionary and str(loadout.get(TALOS_RANGED_FIELD, "twin-splinter-cannon")) == "twin-haywire-blaster":
			total += 5
		return total
	return 0

static func _find_weapon(profile_data: Dictionary, group: String, weapon_id: String) -> Dictionary:
	for item: Dictionary in profile_data.get(group, []):
		if str(item.get("id", "")) == weapon_id:
			return item.duplicate(true)
	var additional: Dictionary = profile_data.get("additional_weapon_profiles", {})
	if additional.has(weapon_id):
		return additional[weapon_id].duplicate(true)
	return {}

static func _add_keyword(unit: Dictionary, keyword: String) -> void:
	var kws: Array = unit.get("keywords", []).duplicate()
	var upper := keyword.strip_edges().to_upper()
	var exists := false
	for existing: Variant in kws:
		if str(existing).strip_edges().to_upper() == upper:
			exists = true
			break
	if not exists:
		kws.append(upper)
	unit["keywords"] = kws

static func prepare(unit: Dictionary, definition: String, equipment: Dictionary, models: int, model_index: int) -> void:
	if not supports(definition):
		return
	var source := CurrentDrukhari.profile(_identity(definition))
	var ranged: Array = []
	var melee: Array = []

	if definition == ARCHON:
		var pslot := str(equipment.get(ARCHON_PISTOL_FIELD, "splinter-pistol"))
		if pslot == "blast-pistol":
			ranged.append(_find_weapon(source, "ranged", "blast-pistol"))
		elif pslot == "soul-trap":
			unit.drukhari_archon_soul_trap = true
		else:
			ranged.append(_find_weapon(source, "ranged", "splinter-pistol"))
		var mslot := str(equipment.get(ARCHON_MELEE_FIELD, "huskblade"))
		melee.append(_find_weapon(source, "melee", mslot))
	elif definition == RAIDER:
		var rgun := str(equipment.get(RAIDER_GUN_FIELD, "dark-lance"))
		ranged.append(_find_weapon(source, "ranged", rgun))
		melee.append(_find_weapon(source, "melee", "bladevanes-and-chainsnares"))
	elif definition == VENOM:
		ranged.append(_find_weapon(source, "ranged", "splinter-cannon"))
		var vgun := str(equipment.get(VENOM_GUN_FIELD, "twin-splinter-rifle"))
		ranged.append(_find_weapon(source, "ranged", vgun))
		melee.append(_find_weapon(source, "melee", "bladevanes"))
	elif definition == RAZORWING_JETFIGHTER:
		var main := str(equipment.get(RAZORWING_MAIN_FIELD, "dark-lances"))
		var main_id := "disintegrator-cannon" if main == "disintegrator-cannons" else "dark-lance"
		ranged.append(_find_weapon(source, "ranged", main_id))
		ranged.append(_find_weapon(source, "ranged", main_id))
		ranged.append(_find_weapon(source, "ranged", "razorwing-missiles"))
		var nose := str(equipment.get(RAZORWING_NOSE_FIELD, "twin-splinter-rifle"))
		ranged.append(_find_weapon(source, "ranged", nose))
		melee.append(_find_weapon(source, "melee", "bladed-wings"))
	elif definition == VOIDRAVEN_BOMBER:
		var vmain := str(equipment.get(VOIDRAVEN_MAIN_FIELD, "void-lances"))
		var vmain_id := "dark-scythe" if vmain == "dark-scythes" else "void-lance"
		ranged.append(_find_weapon(source, "ranged", vmain_id))
		ranged.append(_find_weapon(source, "ranged", vmain_id))
		if str(equipment.get(VOIDRAVEN_MISSILES_FIELD, "none")) == "voidraven-missiles":
			ranged.append(_find_weapon(source, "ranged", "voidraven-missiles"))
		melee.append(_find_weapon(source, "melee", "bladed-wings"))
	elif definition == RAVAGER:
		for field: String in [RAVAGER_GUN_1_FIELD, RAVAGER_GUN_2_FIELD, RAVAGER_GUN_3_FIELD]:
			var gid := str(equipment.get(field, "dark-lance"))
			ranged.append(_find_weapon(source, "ranged", gid))
		melee.append(_find_weapon(source, "melee", "bladevanes"))
	elif definition == KABALITE_WARRIORS:
		if model_index == 0:
			var sr := str(equipment.get(KABALITE_SYBARITE_RANGED_FIELD, "splinter-rifle"))
			var sm := str(equipment.get(KABALITE_SYBARITE_MELEE_FIELD, "close-combat-weapon"))
			var sg := str(equipment.get(KABALITE_SYBARITE_GEAR_FIELD, "none"))
			ranged.append(_find_weapon(source, "ranged", sr))
			melee.append(_find_weapon(source, "melee", sm))
			if sg == "kabalite-icon":
				unit.drukhari_kabalite_icon = true
			elif sg == "phantasm-grenade-launcher":
				_add_keyword(unit, "SMOKE")
				_add_keyword(unit, "GRENADES")
		else:
			var kw := str(equipment.get(KABALITE_WARRIOR_WEAPON_FIELD, "splinter-rifle"))
			ranged.append(_find_weapon(source, "ranged", kw))
			melee.append(_find_weapon(source, "melee", "close-combat-weapon"))
	elif definition == WYCHES:
		if model_index == 0:
			var hp := str(equipment.get(WYCHES_HEKATRIX_PISTOL_FIELD, "splinter-pistol"))
			var hm := str(equipment.get(WYCHES_HEKATRIX_MELEE_FIELD, "hekatarii-blade"))
			ranged.append(_find_weapon(source, "ranged", hp))
			melee.append(_find_weapon(source, "melee", hm))
		else:
			var wl := str(equipment.get(WYCHES_LOADOUT_FIELD, "default"))
			if wl == "gladiatorial-weapons":
				melee.append(_find_weapon(source, "melee", "gladiatorial-weapons"))
			else:
				ranged.append(_find_weapon(source, "ranged", "splinter-pistol"))
				melee.append(_find_weapon(source, "melee", "hekatarii-blade"))
	elif definition == INCUBI:
		if model_index == 0:
			unit.drukhari_model_role = "klaivex"
			unit.max_wounds = 2
			unit.wounds = 2
			var kw := str(equipment.get(INCUBI_KLAIVEX_WEAPON_FIELD, "klaive"))
			melee.append(_find_weapon(source, "melee", kw))
			unit.drukhari_incubi_shrine_tokens = int(str(equipment.get(INCUBI_SHRINE_TOKENS_FIELD, "0")))
		else:
			unit.drukhari_model_role = "incubi"
			melee.append(_find_weapon(source, "melee", "klaive"))
	elif definition == WRACKS:
		var opt := str(equipment.get(WRACKS_ACOTHYST_LOADOUT_FIELD if model_index == 0 else WRACKS_WARRIOR_LOADOUT_FIELD, "twin-torturers-tools"))
		if opt == "twin-torturers-tools":
			melee.append(_find_weapon(source, "melee", "twin-torturers-tools"))
		elif opt == "power-weapon-and-tools":
			melee.append(_find_weapon(source, "melee", "power-weapon"))
			melee.append(_find_weapon(source, "melee", "torturers-tools"))
		elif opt.ends_with("-power-weapon"):
			var gun_id := opt.trim_suffix("-power-weapon")
			ranged.append(_find_weapon(source, "ranged", gun_id))
			melee.append(_find_weapon(source, "melee", "power-weapon"))
		else:
			ranged.append(_find_weapon(source, "ranged", opt))
			melee.append(_find_weapon(source, "melee", "torturers-tools"))
	elif definition == REAVERS:
		var rg := str(equipment.get(REAVERS_GUN_FIELD, "splinter-rifle"))
		var rgear := str(equipment.get(REAVERS_GEAR_FIELD, "none"))
		ranged.append(_find_weapon(source, "ranged", "splinter-pistol"))
		ranged.append(_find_weapon(source, "ranged", rg))
		melee.append(_find_weapon(source, "melee", "bladevanes"))
		if rgear == "cluster-caltrops":
			unit.drukhari_cluster_caltrops = true
		elif rgear == "grav-talon":
			unit.drukhari_grav_talon = true
	elif definition == HELLIONS:
		ranged.append(_find_weapon(source, "ranged", "splinter-pods"))
		if model_index == 0:
			var hw := str(equipment.get(HELLIONS_HELLIARCH_WEAPONS_FIELD, "hellglaive"))
			if hw == "hellglaive":
				melee.append(_find_weapon(source, "melee", "hellglaive"))
			elif hw == "splinter-pistol-power-weapon":
				ranged.append(_find_weapon(source, "ranged", "splinter-pistol"))
				melee.append(_find_weapon(source, "melee", "power-weapon"))
			elif hw == "splinter-pistol-stunclaw":
				ranged.append(_find_weapon(source, "ranged", "splinter-pistol"))
				melee.append(_find_weapon(source, "melee", "stunclaw"))
			elif hw == "splinter-pistol-power-weapon-hellglaive":
				ranged.append(_find_weapon(source, "ranged", "splinter-pistol"))
				melee.append(_find_weapon(source, "melee", "power-weapon"))
				melee.append(_find_weapon(source, "melee", "hellglaive"))
			elif hw == "splinter-pistol-stunclaw-hellglaive":
				ranged.append(_find_weapon(source, "ranged", "splinter-pistol"))
				melee.append(_find_weapon(source, "melee", "stunclaw"))
				melee.append(_find_weapon(source, "melee", "hellglaive"))
			if str(equipment.get(HELLIONS_PGL_FIELD, "none")) == "phantasm-grenade-launcher":
				_add_keyword(unit, "SMOKE")
				_add_keyword(unit, "GRENADES")
		else:
			melee.append(_find_weapon(source, "melee", "hellglaive"))
	elif definition == SCOURGES_HEAVY_WEAPONS:
		if model_index == 0:
			var sl := str(equipment.get(SCOURGES_HW_SOLARITE_FIELD, "shardcarbine"))
			if sl == "shardcarbine":
				ranged.append(_find_weapon(source, "ranged", "shardcarbine"))
				melee.append(_find_weapon(source, "melee", "close-combat-weapon"))
			elif sl == "blast-pistol-power-weapon":
				ranged.append(_find_weapon(source, "ranged", "blast-pistol"))
				melee.append(_find_weapon(source, "melee", "power-weapon"))
			else:
				ranged.append(_find_weapon(source, "ranged", "splinter-pistol"))
				melee.append(_find_weapon(source, "melee", "power-weapon"))
		else:
			var shw := str(equipment.get(SCOURGES_HW_WEAPON_FIELD, "splinter-cannon"))
			ranged.append(_find_weapon(source, "ranged", shw))
			melee.append(_find_weapon(source, "melee", "close-combat-weapon"))
	elif definition == TALOS:
		var tr := str(equipment.get(TALOS_RANGED_FIELD, "twin-splinter-cannon"))
		var arm1 := str(equipment.get(TALOS_ARM_1_FIELD, "macro-scalpel"))
		var arm2 := str(equipment.get(TALOS_ARM_2_FIELD, "macro-scalpel"))
		ranged.append(_find_weapon(source, "ranged", tr))
		if arm1 == "twin-liquifier-gun":
			ranged.append(_find_weapon(source, "ranged", "twin-liquifier-gun"))
		else:
			melee.append(_find_weapon(source, "melee", arm1))
		melee.append(_find_weapon(source, "melee", arm2))
		unit.drukhari_talos_two_scalpels = (arm1 == "macro-scalpel" and arm2 == "macro-scalpel")
	elif definition == CRONOS:
		ranged.append(_find_weapon(source, "ranged", "spirit-syphon"))
		if str(equipment.get(CRONOS_VORTEX_FIELD, "none")) == "spirit-vortex":
			ranged.append(_find_weapon(source, "ranged", "spirit-vortex"))
			unit.drukhari_spirit_vortex = true
		else:
			unit.drukhari_spirit_vortex = false
		melee.append(_find_weapon(source, "melee", "spirit-leech-tentacles"))
	elif definition == HAND_OF_THE_ARCHON:
		if model_index == 0:
			var ar := str(equipment.get(HOA_ARCHSYBARITE_RANGED_FIELD, "splinter-rifle"))
			var am := str(equipment.get(HOA_ARCHSYBARITE_MELEE_FIELD, "close-combat-weapon"))
			var ag := str(equipment.get(HOA_ARCHSYBARITE_GEAR_FIELD, "none"))
			ranged.append(_find_weapon(source, "ranged", ar))
			melee.append(_find_weapon(source, "melee", am))
			if ag == "kabalite-icon":
				unit.drukhari_kabalite_icon = true
			elif ag == "phantasm-grenade-launcher":
				_add_keyword(unit, "SMOKE")
		else:
			var hl := str(equipment.get(HOA_AGENT_LOADOUT_FIELD, "splinter-rifle"))
			if hl == "pain-sculptors":
				melee.append(_find_weapon(source, "melee", "pain-sculptors"))
			elif hl == "razorflail":
				ranged.append(_find_weapon(source, "ranged", "splinter-pistol"))
				melee.append(_find_weapon(source, "melee", "razorflail"))
			elif hl == "stimm-needler":
				ranged.append(_find_weapon(source, "ranged", "splinter-rifle"))
				melee.append(_find_weapon(source, "melee", "close-combat-weapon"))
				unit.drukhari_stimm_needler = true
			else:
				ranged.append(_find_weapon(source, "ranged", hl))
				melee.append(_find_weapon(source, "melee", "close-combat-weapon"))
	elif definition == SCOURGES_SHARDCARBINES:
		if model_index == 0:
			var sl := str(equipment.get(SCOURGES_SC_SOLARITE_FIELD, "shardcarbine"))
			if sl == "shardcarbine":
				ranged.append(_find_weapon(source, "ranged", "shardcarbine"))
				melee.append(_find_weapon(source, "melee", "close-combat-weapon"))
			elif sl == "blast-pistol-power-weapon":
				ranged.append(_find_weapon(source, "ranged", "blast-pistol"))
				melee.append(_find_weapon(source, "melee", "power-weapon"))
			else:
				ranged.append(_find_weapon(source, "ranged", "splinter-pistol"))
				melee.append(_find_weapon(source, "melee", "power-weapon"))
		else:
			var sw := str(equipment.get(SCOURGES_SC_WEAPON_FIELD, "shardcarbine"))
			ranged.append(_find_weapon(source, "ranged", sw))
			melee.append(_find_weapon(source, "melee", "close-combat-weapon"))

	unit.ranged_weapons = ranged
	unit.melee_weapons = melee
	unit.drukhari_saved_equipment_locked = true
