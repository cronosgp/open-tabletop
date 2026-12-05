extends RefCounted
## Persistent, source-bounded model equipment for Leagues of Votann Faction Pack v1.2 profiles (16 Datasheets_options sheets).
const Profiles = preload("res://scripts/edition_11/current_reference_votann_profiles.gd")

const KAHL := "40kdc:11e:leagues-of-votann:kahl"
const EINHYR_CHAMPION := "40kdc:11e:leagues-of-votann:einhyr-champion"
const HEARTHKYN_WARRIORS := "40kdc:11e:leagues-of-votann:hearthkyn-warriors"
const EINHYR_HEARTHGUARD := "40kdc:11e:leagues-of-votann:einhyr-hearthguard"
const CTHONIAN_BESERKS := "40kdc:11e:leagues-of-votann:cthonian-beserks"
const HERNKYN_PIONEERS := "40kdc:11e:leagues-of-votann:hernkyn-pioneers"
const SAGITAUR := "40kdc:11e:leagues-of-votann:sagitaur"
const BROKHYR_THUNDERKYN := "40kdc:11e:leagues-of-votann:brokhyr-thunderkyn"
const HEKATON_LAND_FORTRESS := "40kdc:11e:leagues-of-votann:hekaton-land-fortress"
const HERNKYN_YAEGIRS := "40kdc:11e:leagues-of-votann:hernkyn-yaegirs"
const STEELJACKS_VOLKANITE := "40kdc:11e:leagues-of-votann:ironkin-steeljacks-with-heavy-volkanite-disintegrators"
const STEELJACKS_MELEE := "40kdc:11e:leagues-of-votann:ironkin-steeljacks-with-melee-weapons"
const CTHONIAN_EARTHSHAKERS := "40kdc:11e:leagues-of-votann:cthonian-earthshakers"
const KAPRICUS_DEFENDERS := "40kdc:11e:leagues-of-votann:kapricus-defenders"
const KAPRICUS_CARRIER := "40kdc:11e:leagues-of-votann:kapricus-carrier"
const BEREHK_STORNBROW := "40kdc:11e:leagues-of-votann:berehk-stornbrow"

const KAHL_RANGED_FIELD := "lov_kahl_ranged"
const KAHL_MELEE_FIELD := "lov_kahl_melee"
const KAHL_CREST_FIELD := "lov_kahl_crest"
const CHAMPION_MELEE_FIELD := "lov_einhyr_champion_melee"
const CHAMPION_CREST_FIELD := "lov_einhyr_champion_crest"
const WARRIORS_THEYN_RANGED_FIELD := "lov_warriors_theyn_ranged"
const WARRIORS_THEYN_MELEE_FIELD := "lov_warriors_theyn_melee"
const WARRIORS_WARRIOR_FIELD := "lov_warriors_warrior_loadout"
const HEARTHGUARD_RANGED_FIELD := "lov_hearthguard_ranged"
const HEARTHGUARD_MELEE_FIELD := "lov_hearthguard_melee"
const HEARTHGUARD_HESYR_MELEE_FIELD := "lov_hearthguard_hesyr_melee"
const HEARTHGUARD_HESYR_CREST_FIELD := "lov_hearthguard_hesyr_crest"
const BESERKS_BASE_MELEE_FIELD := "lov_beserks_base_melee"
const BESERKS_GAUNTLETS_FIELD := "lov_beserks_twin_gauntlets"
const BESERKS_LAUNCHERS_FIELD := "lov_beserks_mole_launchers"
const PIONEERS_SPECIAL_FIELD := "lov_pioneers_special"
const PIONEERS_WARGEAR_FIELD := "lov_pioneers_wargear"
const SAGITAUR_MAIN_FIELD := "lov_sagitaur_main"
const THUNDERKYN_WEAPON_FIELD := "lov_thunderkyn_weapon"
const HEKATON_SPONSON_FIELD := "lov_hekaton_sponsons"
const HEKATON_MAIN_FIELD := "lov_hekaton_main"
const HEKATON_SCANNER_FIELD := "lov_hekaton_scanner"
const YAEGIRS_SQUAD_FIELD := "lov_yaegirs_squad_loadout"
const YAEGIRS_MAGNA_FIELD := "lov_yaegirs_magna_coil_rifle"
const YAEGIRS_APM_FIELD := "lov_yaegirs_apm_launcher"
const STEELJACKS_VOLK_THEYN_FIELD := "lov_steeljacks_volkanite_theyn"
const STEELJACKS_MELEE_FIELD := "lov_steeljacks_melee_weapon"
const EARTHSHAKERS_ORDNANCE_FIELD := "lov_earthshakers_ordnance"
const DEFENDERS_WEAPON_FIELD := "lov_defenders_weapon"
const DEFENDERS_SMOKE_FIELD := "lov_defenders_smoke"
const CARRIER_SMOKE_FIELD := "lov_kapricus_smoke"
const BEREHK_LOADOUT_FIELD := "lov_berehk_loadout"

const WARRIOR_HEAVY_WEAPONS := [
	"hylas-auto-rifle",
	"hylas-rotary-cannon",
	"l7-missile-launcher",
	"etacarn-plasma-beamer",
	"magna-rail-rifle",
]

static func supports(definition: String) -> bool:
	return definition in [
		KAHL, EINHYR_CHAMPION, HEARTHKYN_WARRIORS, EINHYR_HEARTHGUARD, CTHONIAN_BESERKS,
		HERNKYN_PIONEERS, SAGITAUR, BROKHYR_THUNDERKYN, HEKATON_LAND_FORTRESS, HERNKYN_YAEGIRS,
		STEELJACKS_VOLKANITE, STEELJACKS_MELEE, CTHONIAN_EARTHSHAKERS, KAPRICUS_DEFENDERS,
		KAPRICUS_CARRIER, BEREHK_STORNBROW,
	]

static func is_model_scoped(definition: String) -> bool:
	return definition in [
		HEARTHKYN_WARRIORS, HERNKYN_PIONEERS, STEELJACKS_VOLKANITE,
		STEELJACKS_MELEE, KAPRICUS_DEFENDERS,
	]

static func _identity(definition: String) -> String:
	return definition.get_slice(":", 3)

static func _size_supported(definition: String, models: int) -> bool:
	if definition in [KAHL, EINHYR_CHAMPION, SAGITAUR, HEKATON_LAND_FORTRESS, KAPRICUS_CARRIER, BEREHK_STORNBROW]:
		return models == 1
	if definition in [HEARTHKYN_WARRIORS, HERNKYN_YAEGIRS]:
		return models == 10
	if definition in [EINHYR_HEARTHGUARD, CTHONIAN_BESERKS]:
		return models in [5, 10]
	if definition in [HERNKYN_PIONEERS, BROKHYR_THUNDERKYN, STEELJACKS_VOLKANITE, STEELJACKS_MELEE]:
		return models in [3, 6]
	if definition == CTHONIAN_EARTHSHAKERS:
		return models == 2
	if definition == KAPRICUS_DEFENDERS:
		return models in [1, 2]
	return false

static func defaults(definition: String) -> Dictionary:
	if definition == KAHL:
		return {KAHL_RANGED_FIELD: "autoch-pattern-combi-bolter", KAHL_MELEE_FIELD: "forgewrought-plasma-axe", KAHL_CREST_FIELD: "rampart-crest"}
	if definition == EINHYR_CHAMPION:
		return {CHAMPION_MELEE_FIELD: "mass-hammer", CHAMPION_CREST_FIELD: "weavefield-crest"}
	if definition == HEARTHKYN_WARRIORS:
		return {WARRIORS_THEYN_RANGED_FIELD: "autoch-pattern-bolter", WARRIORS_THEYN_MELEE_FIELD: "none", WARRIORS_WARRIOR_FIELD: "autoch-pattern-bolter"}
	if definition == EINHYR_HEARTHGUARD:
		return {HEARTHGUARD_RANGED_FIELD: "etacarn-plasma-gun", HEARTHGUARD_MELEE_FIELD: "concussion-gauntlet", HEARTHGUARD_HESYR_MELEE_FIELD: "same", HEARTHGUARD_HESYR_CREST_FIELD: "weavefield-crest"}
	if definition == CTHONIAN_BESERKS:
		return {BESERKS_BASE_MELEE_FIELD: "heavy-plasma-axe", BESERKS_GAUNTLETS_FIELD: "0", BESERKS_LAUNCHERS_FIELD: "0"}
	if definition == HERNKYN_PIONEERS:
		return {PIONEERS_SPECIAL_FIELD: "none", PIONEERS_WARGEAR_FIELD: "none"}
	if definition == SAGITAUR:
		return {SAGITAUR_MAIN_FIELD: "hylas-beam-cannon"}
	if definition == BROKHYR_THUNDERKYN:
		return {THUNDERKYN_WEAPON_FIELD: "bolt-cannon"}
	if definition == HEKATON_LAND_FORTRESS:
		return {HEKATON_SPONSON_FIELD: "2-twin-bolt-cannons", HEKATON_MAIN_FIELD: "cyclic-ion-cannon", HEKATON_SCANNER_FIELD: "panspectral-scanner"}
	if definition == HERNKYN_YAEGIRS:
		return {YAEGIRS_SQUAD_FIELD: "bolt-shotgun", YAEGIRS_MAGNA_FIELD: "0", YAEGIRS_APM_FIELD: "0"}
	if definition == STEELJACKS_VOLKANITE:
		return {STEELJACKS_VOLK_THEYN_FIELD: "heavy-volkanite-disintegrator"}
	if definition == STEELJACKS_MELEE:
		return {STEELJACKS_MELEE_FIELD: "plasma-sword"}
	if definition == CTHONIAN_EARTHSHAKERS:
		return {EARTHSHAKERS_ORDNANCE_FIELD: "breacher-ordnance"}
	if definition == KAPRICUS_DEFENDERS:
		return {DEFENDERS_WEAPON_FIELD: "magna-rail-cannon", DEFENDERS_SMOKE_FIELD: "none"}
	if definition == KAPRICUS_CARRIER:
		return {CARRIER_SMOKE_FIELD: "none"}
	if definition == BEREHK_STORNBROW:
		return {BEREHK_LOADOUT_FIELD: "standard"}
	return {}

static func defaults_for_model(definition: String, _models: int, model_index: int) -> Dictionary:
	if definition == HEARTHKYN_WARRIORS:
		if model_index == 0:
			return {WARRIORS_THEYN_RANGED_FIELD: "autoch-pattern-bolter", WARRIORS_THEYN_MELEE_FIELD: "none"}
		return {WARRIORS_WARRIOR_FIELD: "autoch-pattern-bolter"}
	if definition == STEELJACKS_VOLKANITE and model_index > 0:
		return {STEELJACKS_VOLK_THEYN_FIELD: "heavy-volkanite-disintegrator"}
	return defaults(definition)

static func role(definition: String, models: int, model_index: int) -> String:
	if not supports(definition) or not _size_supported(definition, models) or model_index < 0 or model_index >= models:
		return ""
	if definition in [HEARTHKYN_WARRIORS, HERNKYN_YAEGIRS, STEELJACKS_VOLKANITE, STEELJACKS_MELEE] and model_index == 0:
		return "theyn"
	if definition == EINHYR_HEARTHGUARD and model_index == 0:
		return "hesyr"
	return "model"

static func model_label(definition: String, models: int, model_index: int) -> String:
	var r := role(definition, models, model_index)
	if r.is_empty():
		return ""
	if r == "theyn":
		if definition == HERNKYN_YAEGIRS: return "Yaegir Theyn"
		if definition in [STEELJACKS_VOLKANITE, STEELJACKS_MELEE]: return "Steeljack Theyn"
		return "Theyn"
	if r == "hesyr":
		return "Hesyr"
	return "Model %d" % (model_index + 1) if models > 1 else _identity(definition).replace("-", " ").capitalize()

static func controls(definition: String) -> Array[Dictionary]:
	if definition == KAHL:
		return [
			{"field": KAHL_RANGED_FIELD, "label": "Ranged Weapon", "choices": [{"id": "autoch-pattern-combi-bolter", "label": "Autoch-pattern combi-bolter"}, {"id": "volkanite-disintegrator", "label": "Volkanite disintegrator"}]},
			{"field": KAHL_MELEE_FIELD, "label": "Melee Weapon", "choices": [{"id": "forgewrought-plasma-axe", "label": "Forgewrought plasma axe"}, {"id": "mass-gauntlet", "label": "Mass gauntlet"}]},
			{"field": KAHL_CREST_FIELD, "label": "Crest", "choices": [{"id": "rampart-crest", "label": "Rampart crest (5+ invuln)"}, {"id": "teleport-crest", "label": "Teleport crest (Deep Strike)"}]},
		]
	if definition == EINHYR_CHAMPION:
		return [
			{"field": CHAMPION_MELEE_FIELD, "label": "Melee Weapon", "choices": [{"id": "mass-hammer", "label": "Mass hammer"}, {"id": "darkstar-axe", "label": "Darkstar axe"}]},
			{"field": CHAMPION_CREST_FIELD, "label": "Crest", "choices": [{"id": "weavefield-crest", "label": "Weavefield crest (4+ invuln)"}, {"id": "teleport-crest", "label": "Teleport crest (Deep Strike)"}]},
		]
	if definition == HEARTHKYN_WARRIORS:
		return [
			{"field": WARRIORS_THEYN_RANGED_FIELD, "label": "Theyn Ranged Weapon", "choices": [{"id": "autoch-pattern-bolter", "label": "Autoch-pattern bolter"}, {"id": "ion-blaster", "label": "Ion blaster"}, {"id": "theyns-pistol", "label": "Theyn's pistol"}]},
			{"field": WARRIORS_THEYN_MELEE_FIELD, "label": "Theyn Melee Upgrade", "choices": [{"id": "none", "label": "Close combat weapon only"}, {"id": "theyns-melee-weapon", "label": "Equip Theyn's melee weapon"}]},
			{"field": WARRIORS_WARRIOR_FIELD, "label": "Warrior Loadout", "choices": [
				{"id": "autoch-pattern-bolter", "label": "Autoch-pattern bolter"},
				{"id": "ion-blaster", "label": "Ion blaster"},
				{"id": "hylas-auto-rifle", "label": "HYLas auto rifle (max 2 heavies, no dupes)"},
				{"id": "hylas-rotary-cannon", "label": "HYLas rotary cannon (max 2 heavies, no dupes)"},
				{"id": "l7-missile-launcher", "label": "L7 missile launcher (max 2 heavies, no dupes)"},
				{"id": "etacarn-plasma-beamer", "label": "EtaCarn plasma beamer (max 2 heavies, no dupes)"},
				{"id": "magna-rail-rifle", "label": "Magna-rail rifle (max 2 heavies, no dupes)"},
				{"id": "plasma-knife", "label": "Plasma knife (max 2)"},
			]},
		]
	if definition == EINHYR_HEARTHGUARD:
		return [
			{"field": HEARTHGUARD_RANGED_FIELD, "label": "Unit Ranged Weapon", "choices": [{"id": "etacarn-plasma-gun", "label": "EtaCarn plasma gun"}, {"id": "volkanite-disintegrator", "label": "Volkanite disintegrator"}]},
			{"field": HEARTHGUARD_MELEE_FIELD, "label": "Unit Melee Weapon", "choices": [{"id": "concussion-gauntlet", "label": "Concussion gauntlet"}, {"id": "plasma-blade-gauntlet", "label": "Plasma blade gauntlet"}]},
			{"field": HEARTHGUARD_HESYR_MELEE_FIELD, "label": "Hesyr Melee Upgrade", "choices": [{"id": "same", "label": "Keep unit melee weapon"}, {"id": "graviton-hammer", "label": "Graviton hammer"}]},
			{"field": HEARTHGUARD_HESYR_CREST_FIELD, "label": "Hesyr Crest", "choices": [{"id": "weavefield-crest", "label": "Weavefield crest (5+ invuln)"}, {"id": "teleport-crest", "label": "Teleport crest (Deep Strike)"}]},
		]
	if definition == CTHONIAN_BESERKS:
		return [
			{"field": BESERKS_BASE_MELEE_FIELD, "label": "Unit Melee Weapon", "choices": [{"id": "heavy-plasma-axe", "label": "Heavy plasma axe"}, {"id": "concussion-maul", "label": "Concussion maul"}]},
			{"field": BESERKS_GAUNTLETS_FIELD, "label": "Twin Concussion Gauntlets", "choices": [{"id": "0", "label": "0"}, {"id": "1", "label": "1"}, {"id": "2", "label": "2 (10-model unit only)"}]},
			{"field": BESERKS_LAUNCHERS_FIELD, "label": "Mole Grenade Launchers", "choices": [{"id": "0", "label": "0"}, {"id": "1", "label": "1"}, {"id": "2", "label": "2 (10-model unit only)"}]},
		]
	if definition == HERNKYN_PIONEERS:
		return [
			{"field": PIONEERS_SPECIAL_FIELD, "label": "Heavy Weapon (1 per 3 models)", "choices": [{"id": "none", "label": "None"}, {"id": "hylas-rotary-cannon", "label": "HYLas rotary cannon"}, {"id": "ion-beamer", "label": "Ion beamer"}]},
			{"field": PIONEERS_WARGEAR_FIELD, "label": "Wargear (max 1 of each, mutually exclusive)", "choices": [{"id": "none", "label": "None"}, {"id": "multiwave-comms-array", "label": "Multiwave comms array"}, {"id": "panspectral-scanner", "label": "Panspectral scanner"}, {"id": "rollbar-searchlight", "label": "Rollbar searchlight"}]},
		]
	if definition == SAGITAUR:
		return [
			{"field": SAGITAUR_MAIN_FIELD, "label": "Main Weapon", "choices": [{"id": "hylas-beam-cannon", "label": "HYLas beam cannon"}, {"id": "l7-and-sagitaur-missile", "label": "L7 missile launcher + Sagitaur missile launcher"}, {"id": "matr-autocannon", "label": "MATR autocannon"}]},
		]
	if definition == BROKHYR_THUNDERKYN:
		return [
			{"field": THUNDERKYN_WEAPON_FIELD, "label": "Unit Heavy Weapon", "choices": [{"id": "bolt-cannon", "label": "Bolt cannon"}, {"id": "graviton-blast-cannon", "label": "Graviton blast cannon"}, {"id": "sp-conversion-beamer", "label": "SP conversion beamer"}]},
		]
	if definition == HEKATON_LAND_FORTRESS:
		return [
			{"field": HEKATON_SPONSON_FIELD, "label": "Sponsons", "choices": [{"id": "2-twin-bolt-cannons", "label": "2 twin bolt cannons"}, {"id": "bolt-and-ion", "label": "1 twin bolt cannon + 1 twin ion beamer"}, {"id": "2-twin-ion-beamers", "label": "2 twin ion beamers"}]},
			{"field": HEKATON_MAIN_FIELD, "label": "Main Weapon", "choices": [{"id": "cyclic-ion-cannon", "label": "Cyclic ion cannon"}, {"id": "sp-heavy-conversion-beamer", "label": "SP heavy conversion beamer"}, {"id": "heavy-magna-rail-cannon", "label": "Heavy magna-rail cannon"}]},
			{"field": HEKATON_SCANNER_FIELD, "label": "Ancillary System", "choices": [{"id": "panspectral-scanner", "label": "Panspectral scanner"}, {"id": "hekaton-warhead", "label": "Hekaton warhead"}]},
		]
	if definition == HERNKYN_YAEGIRS:
		return [
			{"field": YAEGIRS_SQUAD_FIELD, "label": "Unit Base Loadout", "choices": [{"id": "bolt-shotgun", "label": "Bolt shotguns + close combat weapons"}, {"id": "bolt-revolver-plasma-knife", "label": "Bolt revolvers + plasma knives"}]},
			{"field": YAEGIRS_MAGNA_FIELD, "label": "Magna-coil Rifle Specialist", "choices": [{"id": "0", "label": "None"}, {"id": "1", "label": "1 Hernkyn Yaegir"}]},
			{"field": YAEGIRS_APM_FIELD, "label": "APM Launcher Specialist", "choices": [{"id": "0", "label": "None"}, {"id": "1", "label": "1 Hernkyn Yaegir"}]},
		]
	if definition == STEELJACKS_VOLKANITE:
		return [
			{"field": STEELJACKS_VOLK_THEYN_FIELD, "label": "Theyn Loadout", "choices": [{"id": "heavy-volkanite-disintegrator", "label": "Heavy volkanite disintegrator + plasma knife"}, {"id": "autoch-bolter-plasma-sword", "label": "Autoch-pattern bolter + plasma sword"}]},
		]
	if definition == STEELJACKS_MELEE:
		return [
			{"field": STEELJACKS_MELEE_FIELD, "label": "Melee Weapon", "choices": [{"id": "plasma-sword", "label": "Plasma sword"}, {"id": "concussion-gauntlet", "label": "Concussion gauntlet"}]},
		]
	if definition == CTHONIAN_EARTHSHAKERS:
		return [
			{"field": EARTHSHAKERS_ORDNANCE_FIELD, "label": "Artillery Ordnance", "choices": [{"id": "breacher-ordnance", "label": "Breacher ordnance"}, {"id": "tremor-shells", "label": "Tremor shells"}]},
		]
	if definition == KAPRICUS_DEFENDERS:
		return [
			{"field": DEFENDERS_WEAPON_FIELD, "label": "Primary Weapon", "choices": [{"id": "magna-rail-cannon", "label": "Magna-rail cannon"}, {"id": "hylas-rotary-cannon", "label": "HYLas rotary cannon"}]},
			{"field": DEFENDERS_SMOKE_FIELD, "label": "Smoke Launcher", "choices": [{"id": "none", "label": "None"}, {"id": "smoke-launcher", "label": "Smoke launcher (SMOKE keyword)"}]},
		]
	if definition == KAPRICUS_CARRIER:
		return [
			{"field": CARRIER_SMOKE_FIELD, "label": "Smoke Launcher", "choices": [{"id": "none", "label": "None"}, {"id": "smoke-launcher", "label": "Smoke launcher (SMOKE keyword)"}]},
		]
	if definition == BEREHK_STORNBROW:
		return [
			{"field": BEREHK_LOADOUT_FIELD, "label": "Wargear (Fixed)", "choices": [{"id": "standard", "label": "Kromlôk's Revenge + Warforge Gauntlets (None)"}]},
		]
	return []

static func controls_for_model(definition: String, models: int, model_index: int) -> Array[Dictionary]:
	if role(definition, models, model_index).is_empty():
		var empty: Array[Dictionary] = []
		return empty
	var all_ctrls: Array[Dictionary] = controls(definition)
	if definition == HEARTHKYN_WARRIORS:
		if model_index == 0:
			var theyn_ctrls: Array[Dictionary] = [all_ctrls[0], all_ctrls[1]]
			return theyn_ctrls
		var warrior_ctrls: Array[Dictionary] = [all_ctrls[2]]
		return warrior_ctrls
	if definition == STEELJACKS_VOLKANITE and model_index > 0:
		var fixed_steeljack: Array[Dictionary] = [{"field": STEELJACKS_VOLK_THEYN_FIELD, "label": "Steeljack Loadout", "choices": [{"id": "heavy-volkanite-disintegrator", "label": "Heavy volkanite disintegrator + plasma knife (fixed)"}]}]
		return fixed_steeljack
	return all_ctrls

static func _validate_entry(definition: String, models: int, selection: Variant) -> String:
	if not supports(definition):
		return "Unsupported Leagues of Votann saved equipment profile."
	if not _size_supported(definition, models):
		return "Unsupported model count for " + _identity(definition)
	if not is_model_scoped(definition):
		if not selection is Dictionary:
			return "Copy equipment selection must be a dictionary."
		var descriptors := controls(definition)
		if selection.size() != descriptors.size():
			return "Equipment selection fields must match descriptor count."
		var ctrl_map: Dictionary = {}
		for d: Dictionary in descriptors:
			var allowed: Array[String] = []
			for ch: Dictionary in d.choices:
				allowed.append(str(ch.id))
			ctrl_map[str(d.field)] = allowed
		for f: String in ctrl_map:
			if not selection.has(f) or not selection[f] is String:
				return "Missing or non-string equipment field: " + f
			var val := str(selection[f])
			if val not in ctrl_map[f]:
				return "Invalid choice %s for %s." % [val, f]
		if definition == CTHONIAN_BESERKS:
			var gaunts := int(str(selection[BESERKS_GAUNTLETS_FIELD]))
			var moles := int(str(selection[BESERKS_LAUNCHERS_FIELD]))
			var cap := models / 5
			if gaunts > cap or moles > cap:
				return "Cthonian Beserks allow at most 1 per 5 models for twin gauntlets and mole grenade launchers."
		return ""
	if not selection is Array or selection.size() != models:
		return "Saved model equipment must match the %d selected models." % models
	if definition == HEARTHKYN_WARRIORS:
		var heavy_seen: Dictionary = {}
		var heavy_count := 0
		var knife_count := 0
		for i in range(models):
			var row: Variant = selection[i]
			if not row is Dictionary:
				return "Invalid Hearthkyn Warriors model equipment row."
			if i == 0:
				var r := str(row.get(WARRIORS_THEYN_RANGED_FIELD, ""))
				var m := str(row.get(WARRIORS_THEYN_MELEE_FIELD, ""))
				if row.size() != 2 or r not in ["autoch-pattern-bolter", "ion-blaster", "theyns-pistol"] or m not in ["none", "theyns-melee-weapon"]:
					return "Invalid Theyn loadout."
			else:
				var w := str(row.get(WARRIORS_WARRIOR_FIELD, ""))
				if row.size() != 1 or w not in ["autoch-pattern-bolter", "ion-blaster", "plasma-knife"] + WARRIOR_HEAVY_WEAPONS:
					return "Invalid Hearthkyn Warrior loadout: " + w
				if w in WARRIOR_HEAVY_WEAPONS:
					if heavy_seen.has(w):
						return "Hearthkyn Warriors cannot take duplicate heavy weapons: " + w
					heavy_seen[w] = true
					heavy_count += 1
				elif w == "plasma-knife":
					knife_count += 1
		if heavy_count > 2:
			return "Up to 2 Hearthkyn Warriors can take heavy/special weapons."
		if knife_count > 2:
			return "Up to 2 Hearthkyn Warriors can take a plasma knife."
		return ""
	if definition == HERNKYN_PIONEERS:
		var special_count := 0
		var wargear_seen: Dictionary = {}
		var cap := models / 3
		for i in range(models):
			var row: Variant = selection[i]
			if not row is Dictionary or row.size() != 2:
				return "Invalid Hernkyn Pioneers model equipment row."
			var sp := str(row.get(PIONEERS_SPECIAL_FIELD, ""))
			var wg := str(row.get(PIONEERS_WARGEAR_FIELD, ""))
			if sp not in ["none", "hylas-rotary-cannon", "ion-beamer"]:
				return "Invalid Hernkyn Pioneers special weapon: " + sp
			if wg not in ["none", "multiwave-comms-array", "panspectral-scanner", "rollbar-searchlight"]:
				return "Invalid Hernkyn Pioneers wargear: " + wg
			if sp != "none" and wg != "none":
				return "A Hernkyn Pioneer with a HYLas or Ion Beamer cannot take comms/scanner/searchlight."
			if sp != "none":
				special_count += 1
			if wg != "none":
				if wargear_seen.has(wg):
					return "Hernkyn Pioneers can only include one " + wg
				wargear_seen[wg] = true
		if special_count > cap:
			return "Hernkyn Pioneers allow at most %d special weapons." % cap
		return ""
	if definition == STEELJACKS_VOLKANITE:
		for i in range(models):
			var row: Variant = selection[i]
			if not row is Dictionary or row.size() != 1:
				return "Invalid Ironkin Steeljacks model equipment row."
			var ch := str(row.get(STEELJACKS_VOLK_THEYN_FIELD, ""))
			if i == 0 and ch not in ["heavy-volkanite-disintegrator", "autoch-bolter-plasma-sword"]:
				return "Invalid Steeljack Theyn loadout: " + ch
			if i > 0 and ch != "heavy-volkanite-disintegrator":
				return "Only the Steeljack Theyn can replace its heavy volkanite disintegrator."
		return ""
	if definition == STEELJACKS_MELEE:
		for i in range(models):
			var row: Variant = selection[i]
			if not row is Dictionary or row.size() != 1:
				return "Invalid Ironkin Steeljacks melee row."
			if str(row.get(STEELJACKS_MELEE_FIELD, "")) not in ["plasma-sword", "concussion-gauntlet"]:
				return "Invalid Ironkin Steeljacks melee weapon."
		return ""
	if definition == KAPRICUS_DEFENDERS:
		for i in range(models):
			var row: Variant = selection[i]
			if not row is Dictionary or row.size() != 2:
				return "Invalid Kapricus Defenders model row."
			if str(row.get(DEFENDERS_WEAPON_FIELD, "")) not in ["magna-rail-cannon", "hylas-rotary-cannon"]:
				return "Invalid Kapricus Defenders main weapon."
			if str(row.get(DEFENDERS_SMOKE_FIELD, "")) not in ["none", "smoke-launcher"]:
				return "Invalid Kapricus Defenders smoke launcher."
		return ""
	return "Unhandled Leagues of Votann equipment validation."

static func valid(definition: String, equipment: Variant, models: int) -> bool:
	if not supports(definition) or not _size_supported(definition, models) or not equipment is Dictionary:
		return false
	if not is_model_scoped(definition):
		return _validate_entry(definition, models, equipment).is_empty()
	if equipment.is_empty():
		return false
	var allowed_by_field: Dictionary = {}
	for d: Dictionary in controls(definition):
		var allowed: Array[String] = []
		for ch: Dictionary in d.choices:
			allowed.append(str(ch.id))
		allowed_by_field[str(d.field)] = allowed
	for k: Variant in equipment.keys():
		var field := str(k)
		if not allowed_by_field.has(field) or not equipment[k] is String or str(equipment[k]) not in allowed_by_field[field]:
			return false
	return true

static func valid_for_model(definition: String, equipment: Variant, models: int, model_index: int) -> bool:
	if role(definition, models, model_index).is_empty() or not equipment is Dictionary:
		return false
	var descriptors := controls_for_model(definition, models, model_index)
	if equipment.size() != descriptors.size():
		return false
	if not is_model_scoped(definition):
		return valid(definition, equipment, models)
	var probe: Array[Dictionary] = []
	for i in range(models):
		probe.append(equipment.duplicate(true) if i == model_index else defaults_for_model(definition, models, i))
	return valid(definition, equipment, models) and _validate_entry(definition, models, probe).is_empty()

static func valid_saved(definition: String, loadout: Variant, models: int) -> bool:
	if not supports(definition) or not _size_supported(definition, models):
		return false
	if not _validate_entry(definition, models, loadout).is_empty():
		return false
	if is_model_scoped(definition):
		if not loadout is Array or loadout.size() != models:
			return false
		for i in range(models):
			if not valid_for_model(definition, loadout[i], models, i):
				return false
		return true
	return valid(definition, loadout, models)

static func points(_definition: String, _loadout: Variant, _models: int) -> int:
	return 0

static func _weapon(source: Dictionary, group: String, weapon_id: String) -> Dictionary:
	for entry: Variant in source.get(group, []):
		if entry is Dictionary and str(entry.get("id", "")) == weapon_id:
			return entry.duplicate(true)
	for entry: Variant in source.get("additional_weapon_profiles", {}).get(group, []):
		if entry is Dictionary and str(entry.get("id", "")) == weapon_id:
			return entry.duplicate(true)
	return {}

static func _set_smoke_keyword(unit: Dictionary, enabled: bool) -> void:
	var keywords: Array = unit.get("keywords", []).duplicate()
	if enabled:
		if "SMOKE" not in keywords:
			keywords.append("SMOKE")
	else:
		keywords.erase("SMOKE")
	unit.keywords = keywords

static func prepare(unit: Dictionary, definition: String, equipment: Dictionary, models: int, model_index: int) -> void:
	if not valid_for_model(definition, equipment, models, model_index):
		return
	var source := Profiles.profile(_identity(definition))
	if source.is_empty():
		return

	if definition == KAHL:
		unit.ranged_weapons = [_weapon(source, "ranged", str(equipment[KAHL_RANGED_FIELD]))]
		unit.melee_weapons = [_weapon(source, "melee", str(equipment[KAHL_MELEE_FIELD]))]
		unit.votann_crest = str(equipment[KAHL_CREST_FIELD])
	elif definition == EINHYR_CHAMPION:
		unit.ranged_weapons = [_weapon(source, "ranged", "autoch-pattern-combi-bolter")]
		unit.melee_weapons = [_weapon(source, "melee", str(equipment[CHAMPION_MELEE_FIELD]))]
		unit.votann_crest = str(equipment[CHAMPION_CREST_FIELD])
	elif definition == HEARTHKYN_WARRIORS:
		var pistol := _weapon(source, "ranged", "autoch-pattern-bolt-pistol")
		var ccw := _weapon(source, "melee", "close-combat-weapon")
		if model_index == 0:
			var r := str(equipment[WARRIORS_THEYN_RANGED_FIELD])
			unit.ranged_weapons = [pistol, _weapon(source, "ranged", r)]
			var melee_arr: Array = [ccw]
			if str(equipment[WARRIORS_THEYN_MELEE_FIELD]) == "theyns-melee-weapon":
				melee_arr.append(_weapon(source, "melee", "theyns-melee-weapon"))
			unit.melee_weapons = melee_arr
			unit.votann_crest = "weavefield-crest"
		else:
			var w := str(equipment[WARRIORS_WARRIOR_FIELD])
			if w == "plasma-knife":
				unit.ranged_weapons = [pistol]
				unit.melee_weapons = [_weapon(source, "melee", "plasma-knife"), ccw]
			else:
				unit.ranged_weapons = [pistol, _weapon(source, "ranged", w)]
				unit.melee_weapons = [ccw]
	elif definition == EINHYR_HEARTHGUARD:
		var hg_ranged := _weapon(source, "ranged", str(equipment[HEARTHGUARD_RANGED_FIELD]))
		var hg_grenade := _weapon(source, "ranged", "exoarmour-grenade-launcher")
		unit.ranged_weapons = [hg_ranged, hg_grenade]
		var melee_id := str(equipment[HEARTHGUARD_MELEE_FIELD])
		if model_index == 0 and str(equipment[HEARTHGUARD_HESYR_MELEE_FIELD]) == "graviton-hammer":
			melee_id = "graviton-hammer"
		unit.melee_weapons = [_weapon(source, "melee", melee_id)]
		if model_index == 0:
			unit.votann_crest = str(equipment[HEARTHGUARD_HESYR_CREST_FIELD])
		else:
			unit.erase("votann_crest")
	elif definition == CTHONIAN_BESERKS:
		var gauntlets := int(str(equipment[BESERKS_GAUNTLETS_FIELD]))
		var launchers := int(str(equipment[BESERKS_LAUNCHERS_FIELD]))
		var is_gauntlet := model_index >= 0 and model_index < gauntlets
		var is_launcher := model_index >= (models - launchers) and model_index < models
		if is_launcher:
			unit.ranged_weapons = [_weapon(source, "ranged", "mole-grenade-launcher")]
			unit.radius = 50.0 / 50.8
			unit.base = {"shape": "circle", "radius_inches": unit.radius}
		else:
			unit.ranged_weapons = []
		var m_id := "twin-concussion-gauntlet" if is_gauntlet else str(equipment[BESERKS_BASE_MELEE_FIELD])
		unit.melee_weapons = [_weapon(source, "melee", m_id)]
	elif definition == HERNKYN_PIONEERS:
		var ranged_arr: Array = [
			_weapon(source, "ranged", "bolt-revolver"),
			_weapon(source, "ranged", "bolt-shotgun"),
			_weapon(source, "ranged", "magna-coil-autocannon"),
		]
		var sp := str(equipment[PIONEERS_SPECIAL_FIELD])
		if sp != "none":
			ranged_arr.append(_weapon(source, "ranged", sp))
		unit.ranged_weapons = ranged_arr
		unit.melee_weapons = [_weapon(source, "melee", "plasma-knife")]
		var wg := str(equipment[PIONEERS_WARGEAR_FIELD])
		if wg != "none":
			unit.votann_pioneer_wargear = wg
		else:
			unit.erase("votann_pioneer_wargear")
	elif definition == SAGITAUR:
		var main_choice := str(equipment[SAGITAUR_MAIN_FIELD])
		var ranged_arr: Array = []
		if main_choice == "l7-and-sagitaur-missile":
			ranged_arr.append(_weapon(source, "ranged", "l7-missile-launcher"))
			ranged_arr.append(_weapon(source, "ranged", "sagitaur-missile-launcher"))
		else:
			ranged_arr.append(_weapon(source, "ranged", main_choice))
		ranged_arr.append(_weapon(source, "ranged", "twin-bolt-cannon"))
		unit.ranged_weapons = ranged_arr
		unit.melee_weapons = [_weapon(source, "melee", "armoured-wheels")]
	elif definition == BROKHYR_THUNDERKYN:
		unit.ranged_weapons = [_weapon(source, "ranged", str(equipment[THUNDERKYN_WEAPON_FIELD]))]
		unit.melee_weapons = [_weapon(source, "melee", "close-combat-weapon")]
	elif definition == HEKATON_LAND_FORTRESS:
		var ranged_arr: Array = [
			_weapon(source, "ranged", str(equipment[HEKATON_MAIN_FIELD])),
			_weapon(source, "ranged", "matr-autocannon"),
		]
		var sponsons := str(equipment[HEKATON_SPONSON_FIELD])
		if sponsons == "2-twin-bolt-cannons":
			ranged_arr.append(_weapon(source, "ranged", "twin-bolt-cannon"))
			ranged_arr.append(_weapon(source, "ranged", "twin-bolt-cannon"))
		elif sponsons == "bolt-and-ion":
			ranged_arr.append(_weapon(source, "ranged", "twin-bolt-cannon"))
			ranged_arr.append(_weapon(source, "ranged", "twin-ion-beamer"))
		else:
			ranged_arr.append(_weapon(source, "ranged", "twin-ion-beamer"))
			ranged_arr.append(_weapon(source, "ranged", "twin-ion-beamer"))
		var has_scanner := str(equipment[HEKATON_SCANNER_FIELD]) == "panspectral-scanner"
		unit.votann_hekaton_panspectral_scanner = has_scanner
		if not has_scanner:
			ranged_arr.append(_weapon(source, "ranged", "hekaton-warhead"))
		unit.ranged_weapons = ranged_arr
		unit.melee_weapons = [_weapon(source, "melee", "armoured-wheels")]
	elif definition == HERNKYN_YAEGIRS:
		var has_magna := str(equipment[YAEGIRS_MAGNA_FIELD]) == "1"
		var has_apm := str(equipment[YAEGIRS_APM_FIELD]) == "1"
		if has_magna and model_index == 1:
			unit.ranged_weapons = [_weapon(source, "ranged", "magna-coil-rifle")]
			unit.melee_weapons = [_weapon(source, "melee", "close-combat-weapon")]
		elif has_apm and model_index == 2:
			unit.ranged_weapons = [_weapon(source, "ranged", "apm-launcher")]
			unit.melee_weapons = [_weapon(source, "melee", "close-combat-weapon")]
		elif str(equipment[YAEGIRS_SQUAD_FIELD]) == "bolt-revolver-plasma-knife":
			unit.ranged_weapons = [_weapon(source, "ranged", "bolt-revolver")]
			unit.melee_weapons = [_weapon(source, "melee", "plasma-knife")]
		else:
			unit.ranged_weapons = [_weapon(source, "ranged", "bolt-shotgun")]
			unit.melee_weapons = [_weapon(source, "melee", "close-combat-weapon")]
	elif definition == STEELJACKS_VOLKANITE:
		if model_index == 0 and str(equipment[STEELJACKS_VOLK_THEYN_FIELD]) == "autoch-bolter-plasma-sword":
			unit.ranged_weapons = [_weapon(source, "ranged", "autoch-pattern-bolter")]
			unit.melee_weapons = [_weapon(source, "melee", "plasma-sword")]
		else:
			unit.ranged_weapons = [_weapon(source, "ranged", "heavy-volkanite-disintegrator")]
			unit.melee_weapons = [_weapon(source, "melee", "plasma-knife")]
		if model_index == 0:
			unit.votann_preymark_crest = true
	elif definition == STEELJACKS_MELEE:
		unit.ranged_weapons = [_weapon(source, "ranged", "autoch-pattern-bolter")]
		unit.melee_weapons = [_weapon(source, "melee", str(equipment[STEELJACKS_MELEE_FIELD]))]
		if model_index == 0:
			unit.votann_preymark_crest = true
	elif definition == CTHONIAN_EARTHSHAKERS:
		var pistol := _weapon(source, "ranged", "autoch-pattern-bolt-pistol")
		unit.ranged_weapons = [pistol, pistol.duplicate(true), _weapon(source, "ranged", str(equipment[EARTHSHAKERS_ORDNANCE_FIELD]))]
		unit.melee_weapons = [_weapon(source, "melee", "plasma-picks")]
	elif definition == KAPRICUS_DEFENDERS:
		unit.ranged_weapons = [
			_weapon(source, "ranged", str(equipment[DEFENDERS_WEAPON_FIELD])),
			_weapon(source, "ranged", "twin-magna-coil-autocannon"),
		]
		unit.melee_weapons = [_weapon(source, "melee", "armoured-hull")]
		_set_smoke_keyword(unit, str(equipment[DEFENDERS_SMOKE_FIELD]) == "smoke-launcher")
	elif definition == KAPRICUS_CARRIER:
		unit.ranged_weapons = [
			_weapon(source, "ranged", "magna-coil-autocannon"),
			_weapon(source, "ranged", "twin-magna-coil-autocannon"),
		]
		unit.melee_weapons = [_weapon(source, "melee", "armoured-hull")]
		_set_smoke_keyword(unit, str(equipment[CARRIER_SMOKE_FIELD]) == "smoke-launcher")
	elif definition == BEREHK_STORNBROW:
		unit.ranged_weapons = []
		unit.melee_weapons = [
			_weapon(source, "melee", "kromloks-revenge"),
			_weapon(source, "melee", "warforge-gauntlets"),
		]

	unit.saved_model_equipment = equipment.duplicate(true)
	unit.votann_saved_equipment_locked = true
