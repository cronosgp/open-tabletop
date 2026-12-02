extends RefCounted
## Persistent 11e saved equipment options for all 20 option-bearing Grey Knights datasheets.
## The 5 option-free Grey Knights datasheets keep fixed loadouts from CurrentGreyKnights.

const Profiles = preload("res://scripts/edition_11/current_reference_grey_knights_profiles.gd")

const PREFIX := "40kdc:11e:grey-knights:"
const GRAND_MASTER := PREFIX + "grand-master"
const BROTHER_CAPTAIN := PREFIX + "brother-captain"
const STRIKE_SQUAD := PREFIX + "strike-squad"
const BROTHERHOOD_TERMINATORS := PREFIX + "brotherhood-terminator-squad"
const PURIFIER_SQUAD := PREFIX + "purifier-squad"
const PALADIN_SQUAD := PREFIX + "paladin-squad"
const INTERCEPTOR_SQUAD := PREFIX + "interceptor-squad"
const PURGATION_SQUAD := PREFIX + "purgation-squad"
const NEMESIS_DREADKNIGHT := PREFIX + "nemesis-dreadknight"
const LAND_RAIDER := PREFIX + "grey-knights-land-raider"
const LAND_RAIDER_CRUSADER := PREFIX + "grey-knights-land-raider-crusader"
const LAND_RAIDER_REDEEMER := PREFIX + "grey-knights-land-raider-redeemer"
const RAZORBACK := PREFIX + "grey-knights-razorback"
const RHINO := PREFIX + "grey-knights-rhino"
const STORMRAVEN_GUNSHIP := PREFIX + "stormraven-gunship"
const VENERABLE_DREADNOUGHT := PREFIX + "grey-knights-venerable-dreadnought"
const GM_DREADKNIGHT := PREFIX + "grand-master-in-nemesis-dreadknight"
const BROTHERHOOD_LIBRARIAN := PREFIX + "brotherhood-librarian"
const STORMHAWK_INTERCEPTOR := PREFIX + "grey-knights-stormhawk-interceptor"
const STORMTALON_GUNSHIP := PREFIX + "grey-knights-stormtalon-gunship"

const ALL_SUPPORTED := [
	GRAND_MASTER,
	BROTHER_CAPTAIN,
	STRIKE_SQUAD,
	BROTHERHOOD_TERMINATORS,
	PURIFIER_SQUAD,
	PALADIN_SQUAD,
	INTERCEPTOR_SQUAD,
	PURGATION_SQUAD,
	NEMESIS_DREADKNIGHT,
	LAND_RAIDER,
	LAND_RAIDER_CRUSADER,
	LAND_RAIDER_REDEEMER,
	RAZORBACK,
	RHINO,
	STORMRAVEN_GUNSHIP,
	VENERABLE_DREADNOUGHT,
	GM_DREADKNIGHT,
	BROTHERHOOD_LIBRARIAN,
	STORMHAWK_INTERCEPTOR,
	STORMTALON_GUNSHIP,
]

const MODEL_SCOPED := [
	STRIKE_SQUAD,
	BROTHERHOOD_TERMINATORS,
	PURIFIER_SQUAD,
	PALADIN_SQUAD,
	INTERCEPTOR_SQUAD,
	PURGATION_SQUAD,
]

const GRAND_MASTER_RANGED_FIELD := "gk_grand_master_ranged"
const BROTHER_CAPTAIN_RANGED_FIELD := "gk_brother_captain_ranged"
const STRIKE_LOADOUT_FIELD := "gk_strike_loadout"
const TERMINATOR_LOADOUT_FIELD := "gk_terminator_loadout"
const PURIFIER_LOADOUT_FIELD := "gk_purifier_loadout"
const PALADIN_LOADOUT_FIELD := "gk_paladin_loadout"
const INTERCEPTOR_LOADOUT_FIELD := "gk_interceptor_loadout"
const PURGATION_LOADOUT_FIELD := "gk_purgation_loadout"
const NDK_MELEE_FIELD := "gk_dreadknight_melee"
const NDK_RANGED_FIELD := "gk_dreadknight_ranged"
const LR_HK_FIELD := "gk_lr_hunter_killer_missile"
const LR_MM_FIELD := "gk_lr_multi_melta"
const LR_SB_FIELD := "gk_lr_storm_bolter"
const LRC_HK_FIELD := "gk_lrc_hunter_killer_missile"
const LRC_MM_FIELD := "gk_lrc_multi_melta"
const LRC_SB_FIELD := "gk_lrc_storm_bolter"
const LRR_HK_FIELD := "gk_lrr_hunter_killer_missile"
const LRR_MM_FIELD := "gk_lrr_multi_melta"
const LRR_SB_FIELD := "gk_lrr_storm_bolter"
const RAZORBACK_PRIMARY_FIELD := "gk_razorback_primary"
const RAZORBACK_HK_FIELD := "gk_razorback_hunter_killer_missile"
const RAZORBACK_SB_FIELD := "gk_razorback_storm_bolter"
const RHINO_HK_FIELD := "gk_rhino_hunter_killer_missile"
const RHINO_SB_FIELD := "gk_rhino_additional_storm_bolter"
const STORMRAVEN_HB_FIELD := "gk_stormraven_hurricane_bolters"
const STORMRAVEN_ASSAULT_FIELD := "gk_stormraven_assault_slot"
const STORMRAVEN_TYPHOON_FIELD := "gk_stormraven_typhoon_slot"
const VENDREAD_PRIMARY_FIELD := "gk_ven_dread_primary"
const VENDREAD_SECONDARY_FIELD := "gk_ven_dread_secondary"
const GMNDK_MELEE_FIELD := "gk_gmndk_melee"
const GMNDK_RANGED_FIELD := "gk_gmndk_ranged"
const GMNDK_FRAGSTORM_FIELD := "gk_gmndk_fragstorm"
const LIBRARIAN_RANGED_FIELD := "gk_librarian_combi_slot"
const STORMHAWK_PRIMARY_FIELD := "gk_stormhawk_primary"
const STORMHAWK_MISSILE_FIELD := "gk_stormhawk_missile"
const STORMTALON_MISSILE_FIELD := "gk_stormtalon_missile"

static func supports(definition: String) -> bool:
	return definition in ALL_SUPPORTED

static func is_model_scoped(definition: String) -> bool:
	return definition in MODEL_SCOPED

static func _identity(definition: String) -> String:
	return definition.get_slice(":", 3)

static func _valid_models_for(definition: String, models: int) -> bool:
	var rec := Profiles.profile(_identity(definition))
	if rec.is_empty():
		return false
	return models in rec.get("points_by_models", {}).keys()

static func _choices(ids: Array, labels: Array) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for i: int in range(ids.size()):
		result.append({"id": ids[i], "label": labels[i]})
	return result

static func defaults(definition: String) -> Dictionary:
	if definition == GRAND_MASTER:
		return {GRAND_MASTER_RANGED_FIELD: "storm-bolter"}
	if definition == BROTHER_CAPTAIN:
		return {BROTHER_CAPTAIN_RANGED_FIELD: "storm-bolter"}
	if definition == STRIKE_SQUAD:
		return {STRIKE_LOADOUT_FIELD: "standard"}
	if definition == BROTHERHOOD_TERMINATORS:
		return {TERMINATOR_LOADOUT_FIELD: "storm-bolter"}
	if definition == PURIFIER_SQUAD:
		return {PURIFIER_LOADOUT_FIELD: "standard"}
	if definition == PALADIN_SQUAD:
		return {PALADIN_LOADOUT_FIELD: "storm-bolter"}
	if definition == INTERCEPTOR_SQUAD:
		return {INTERCEPTOR_LOADOUT_FIELD: "standard"}
	if definition == PURGATION_SQUAD:
		return {PURGATION_LOADOUT_FIELD: "standard"}
	if definition == NEMESIS_DREADKNIGHT:
		return {NDK_MELEE_FIELD: "dreadfists", NDK_RANGED_FIELD: "none"}
	if definition == LAND_RAIDER:
		return {LR_HK_FIELD: false, LR_MM_FIELD: false, LR_SB_FIELD: false}
	if definition == LAND_RAIDER_CRUSADER:
		return {LRC_HK_FIELD: false, LRC_MM_FIELD: false, LRC_SB_FIELD: false}
	if definition == LAND_RAIDER_REDEEMER:
		return {LRR_HK_FIELD: false, LRR_MM_FIELD: false, LRR_SB_FIELD: false}
	if definition == RAZORBACK:
		return {RAZORBACK_PRIMARY_FIELD: "twin-heavy-bolter", RAZORBACK_HK_FIELD: false, RAZORBACK_SB_FIELD: false}
	if definition == RHINO:
		return {RHINO_HK_FIELD: false, RHINO_SB_FIELD: false}
	if definition == STORMRAVEN_GUNSHIP:
		return {STORMRAVEN_HB_FIELD: false, STORMRAVEN_ASSAULT_FIELD: "twin-assault-cannon", STORMRAVEN_TYPHOON_FIELD: "typhoon-missile-launcher"}
	if definition == VENERABLE_DREADNOUGHT:
		return {VENDREAD_PRIMARY_FIELD: "assault-cannon", VENDREAD_SECONDARY_FIELD: "storm-bolter"}
	if definition == GM_DREADKNIGHT:
		return {GMNDK_MELEE_FIELD: "dreadfists", GMNDK_RANGED_FIELD: "none", GMNDK_FRAGSTORM_FIELD: false}
	if definition == BROTHERHOOD_LIBRARIAN:
		return {LIBRARIAN_RANGED_FIELD: "none"}
	if definition == STORMHAWK_INTERCEPTOR:
		return {STORMHAWK_PRIMARY_FIELD: "las-talon", STORMHAWK_MISSILE_FIELD: "skyhammer-missile-launcher"}
	if definition == STORMTALON_GUNSHIP:
		return {STORMTALON_MISSILE_FIELD: "skyhammer-missile-launcher"}
	return {}

static func defaults_for_model(definition: String, models: int, model_index: int) -> Dictionary:
	if is_model_scoped(definition) and model_index == 0:
		return {}
	if models > 0 and role(definition, models, model_index).is_empty():
		return {}
	return defaults(definition)

static func role(definition: String, models: int, model_index: int) -> String:
	if not supports(definition) or not _valid_models_for(definition, models) or model_index < 0 or model_index >= models:
		return ""
	if definition == STRIKE_SQUAD:
		return "justicar" if model_index == 0 else "grey-knight"
	if definition == BROTHERHOOD_TERMINATORS:
		return "justicar" if model_index == 0 else "terminator"
	if definition == PURIFIER_SQUAD:
		return "knight-of-the-flame" if model_index == 0 else "purifier"
	if definition == PALADIN_SQUAD:
		return "paragon" if model_index == 0 else "paladin"
	if definition == INTERCEPTOR_SQUAD:
		return "interceptor-justicar" if model_index == 0 else "interceptor"
	if definition == PURGATION_SQUAD:
		return "purgator-justicar" if model_index == 0 else "purgator"
	return _identity(definition)

static func model_label(definition: String, models: int, model_index: int) -> String:
	var r := role(definition, models, model_index)
	if r.is_empty():
		return ""
	if r == "justicar":
		return "Justicar"
	if r == "grey-knight":
		return "Grey Knight %d" % model_index
	if r == "terminator":
		return "Terminator %d" % model_index
	if r == "knight-of-the-flame":
		return "Knight of the Flame"
	if r == "purifier":
		return "Purifier %d" % model_index
	if r == "paragon":
		return "Paragon"
	if r == "paladin":
		return "Paladin %d" % model_index
	if r == "interceptor-justicar":
		return "Interceptor Justicar"
	if r == "interceptor":
		return "Interceptor %d" % model_index
	if r == "purgator-justicar":
		return "Purgator Justicar"
	if r == "purgator":
		return "Purgator %d" % model_index
	var rec := Profiles.profile(_identity(definition))
	return str(rec.get("name", "Model %d" % (model_index + 1)))

static func controls(definition: String) -> Array[Dictionary]:
	return controls_for_model(definition, 0, 1 if is_model_scoped(definition) else 0)

static func _terminator_or_paladin_choices(models: int, is_paladin: bool) -> Array[Dictionary]:
	var ids: Array = ["storm-bolter"]
	var heavy_cap_note := "max 2/5" if is_paladin else "max 1/5"
	var labels: Array = ["Storm bolter"]
	if models == 0 or models >= 5:
		ids.append_array(["incinerator", "psilencer", "psycannon"])
		labels.append_array([
			"Incinerator (%s)" % heavy_cap_note,
			"Psilencer (%s)" % heavy_cap_note,
			"Psycannon (+5 pts, %s)" % heavy_cap_note,
		])
	ids.append_array(["narthecium", "banner-storm-bolter", "banner-incinerator", "banner-psilencer", "banner-psycannon"])
	labels.append_array([
		"Apothecary's narthecium (max 1/unit)",
		"Ancient's banner + Storm bolter (max 1/unit)",
		"Ancient's banner + Incinerator (max 1/unit)",
		"Ancient's banner + Psilencer (max 1/unit)",
		"Ancient's banner + Psycannon (+5 pts, max 1/unit)",
	])
	return _choices(ids, labels)

static func controls_for_model(definition: String, models: int, model_index: int) -> Array[Dictionary]:
	if is_model_scoped(definition) and model_index == 0:
		return []
	if models > 0 and role(definition, models, model_index).is_empty():
		return []
	if definition == GRAND_MASTER:
		return [{"field": GRAND_MASTER_RANGED_FIELD, "label": "Storm Bolter Replacement", "choices": _choices(["storm-bolter", "incinerator", "psilencer", "psycannon"], ["Storm bolter", "Incinerator", "Psilencer", "Psycannon"])}]
	if definition == BROTHER_CAPTAIN:
		return [{"field": BROTHER_CAPTAIN_RANGED_FIELD, "label": "Storm Bolter Replacement", "choices": _choices(["storm-bolter", "incinerator", "psilencer", "psycannon"], ["Storm bolter", "Incinerator", "Psilencer", "Psycannon"])}]
	if definition == STRIKE_SQUAD:
		return [{"field": STRIKE_LOADOUT_FIELD, "label": "Grey Knight Loadout", "choices": _choices(["standard", "incinerator", "psilencer", "psycannon"], ["Storm bolter + Nemesis force weapon", "Incinerator + close combat weapon (max 1/5)", "Psilencer + close combat weapon (max 1/5)", "Psycannon + close combat weapon (max 1/5)"])}]
	if definition == BROTHERHOOD_TERMINATORS:
		return [{"field": TERMINATOR_LOADOUT_FIELD, "label": "Terminator Wargear", "choices": _terminator_or_paladin_choices(models, false)}]
	if definition == PURIFIER_SQUAD:
		return [{"field": PURIFIER_LOADOUT_FIELD, "label": "Purifier Loadout", "choices": _choices(["standard", "incinerator", "psilencer", "psycannon"], ["Storm bolter + Nemesis force weapon", "Incinerator + close combat weapon (max 2/5)", "Psilencer + close combat weapon (max 2/5)", "Psycannon + close combat weapon (max 2/5)"])}]
	if definition == PALADIN_SQUAD:
		return [{"field": PALADIN_LOADOUT_FIELD, "label": "Paladin Wargear", "choices": _terminator_or_paladin_choices(models, true)}]
	if definition == INTERCEPTOR_SQUAD:
		return [{"field": INTERCEPTOR_LOADOUT_FIELD, "label": "Interceptor Loadout", "choices": _choices(["standard", "incinerator", "psilencer", "psycannon"], ["Storm bolter + Nemesis force weapon", "Incinerator + close combat weapon (max 1/5)", "Psilencer + close combat weapon (max 1/5)", "Psycannon + close combat weapon (max 1/5)"])}]
	if definition == PURGATION_SQUAD:
		return [{"field": PURGATION_LOADOUT_FIELD, "label": "Purgator Loadout", "choices": _choices(["standard", "incinerator", "psilencer", "psycannon"], ["Storm bolter + Nemesis force weapon", "Incinerator + close combat weapon (max 4)", "Psilencer + close combat weapon (max 4)", "Psycannon + close combat weapon (+5 pts, max 4)"])}]
	if definition == NEMESIS_DREADKNIGHT:
		return [
			{"field": NDK_MELEE_FIELD, "label": "Melee Weapon", "choices": _choices(["dreadfists", "nemesis-daemon-greathammer", "nemesis-greatsword"], ["Dreadfists", "Nemesis daemon greathammer", "Nemesis greatsword"])},
			{"field": NDK_RANGED_FIELD, "label": "Heavy Ranged Armaments (up to 2, no dupes)", "choices": _choices(
				["none", "gatling-psilencer", "heavy-incinerator", "heavy-psycannon", "gatling-psilencer+heavy-incinerator", "gatling-psilencer+heavy-psycannon", "heavy-incinerator+heavy-psycannon"],
				["None", "Gatling psilencer", "Heavy incinerator", "Heavy psycannon (+15 pts)", "Gatling psilencer + Heavy incinerator", "Gatling psilencer + Heavy psycannon (+15 pts)", "Heavy incinerator + Heavy psycannon (+15 pts)"])},
		]
	if definition == LAND_RAIDER:
		return [
			{"field": LR_HK_FIELD, "label": "Hunter-killer missile", "choices": [{"id": false, "label": "Not equipped"}, {"id": true, "label": "Hunter-killer missile"}]},
			{"field": LR_MM_FIELD, "label": "Multi-melta", "choices": [{"id": false, "label": "Not equipped"}, {"id": true, "label": "Multi-melta"}]},
			{"field": LR_SB_FIELD, "label": "Storm bolter", "choices": [{"id": false, "label": "Not equipped"}, {"id": true, "label": "Storm bolter"}]},
		]
	if definition == LAND_RAIDER_CRUSADER:
		return [
			{"field": LRC_HK_FIELD, "label": "Hunter-killer missile", "choices": [{"id": false, "label": "Not equipped"}, {"id": true, "label": "Hunter-killer missile"}]},
			{"field": LRC_MM_FIELD, "label": "Multi-melta", "choices": [{"id": false, "label": "Not equipped"}, {"id": true, "label": "Multi-melta"}]},
			{"field": LRC_SB_FIELD, "label": "Storm bolter", "choices": [{"id": false, "label": "Not equipped"}, {"id": true, "label": "Storm bolter"}]},
		]
	if definition == LAND_RAIDER_REDEEMER:
		return [
			{"field": LRR_HK_FIELD, "label": "Hunter-killer missile", "choices": [{"id": false, "label": "Not equipped"}, {"id": true, "label": "Hunter-killer missile"}]},
			{"field": LRR_MM_FIELD, "label": "Multi-melta", "choices": [{"id": false, "label": "Not equipped"}, {"id": true, "label": "Multi-melta"}]},
			{"field": LRR_SB_FIELD, "label": "Storm bolter", "choices": [{"id": false, "label": "Not equipped"}, {"id": true, "label": "Storm bolter"}]},
		]
	if definition == RAZORBACK:
		return [
			{"field": RAZORBACK_PRIMARY_FIELD, "label": "Turret Weapon", "choices": _choices(["twin-heavy-bolter", "twin-lascannon"], ["Twin heavy bolter", "Twin lascannon"])},
			{"field": RAZORBACK_HK_FIELD, "label": "Hunter-killer missile", "choices": [{"id": false, "label": "Not equipped"}, {"id": true, "label": "Hunter-killer missile"}]},
			{"field": RAZORBACK_SB_FIELD, "label": "Storm bolter", "choices": [{"id": false, "label": "Not equipped"}, {"id": true, "label": "Storm bolter"}]},
		]
	if definition == RHINO:
		return [
			{"field": RHINO_HK_FIELD, "label": "Hunter-killer missile", "choices": [{"id": false, "label": "Not equipped"}, {"id": true, "label": "Hunter-killer missile"}]},
			{"field": RHINO_SB_FIELD, "label": "Additional storm bolter", "choices": [{"id": false, "label": "Not equipped"}, {"id": true, "label": "Additional storm bolter"}]},
		]
	if definition == STORMRAVEN_GUNSHIP:
		return [
			{"field": STORMRAVEN_HB_FIELD, "label": "2 Hurricane bolters", "choices": [{"id": false, "label": "Not equipped"}, {"id": true, "label": "2 Hurricane bolters (+20 pts)"}]},
			{"field": STORMRAVEN_ASSAULT_FIELD, "label": "Twin Assault Cannon Slot", "choices": _choices(["twin-assault-cannon", "twin-heavy-plasma-cannon", "twin-lascannon"], ["Twin assault cannon", "Twin heavy plasma cannon", "Twin lascannon"])},
			{"field": STORMRAVEN_TYPHOON_FIELD, "label": "Typhoon Missile Launcher Slot", "choices": _choices(["typhoon-missile-launcher", "twin-heavy-bolter", "twin-multi-melta"], ["Typhoon missile launcher", "Twin heavy bolter", "Twin multi-melta"])},
		]
	if definition == VENERABLE_DREADNOUGHT:
		return [
			{"field": VENDREAD_PRIMARY_FIELD, "label": "Primary Armament", "choices": _choices(["assault-cannon", "heavy-plasma-cannon", "twin-lascannon"], ["Assault cannon", "Heavy plasma cannon", "Twin lascannon"])},
			{"field": VENDREAD_SECONDARY_FIELD, "label": "Secondary Weapon", "choices": _choices(["storm-bolter", "heavy-flamer"], ["Storm bolter", "Heavy flamer"])},
		]
	if definition == GM_DREADKNIGHT:
		return [
			{"field": GMNDK_MELEE_FIELD, "label": "Melee Weapon", "choices": _choices(["dreadfists", "nemesis-daemon-greathammer", "nemesis-flail", "nemesis-greatsword", "nemesis-mace"], ["Dreadfists", "Nemesis daemon greathammer", "Nemesis flail", "Nemesis greatsword", "Nemesis mace"])},
			{"field": GMNDK_RANGED_FIELD, "label": "Heavy Ranged Armaments (up to 2, no dupes)", "choices": _choices(
				["none", "gatling-psilencer", "heavy-incinerator", "heavy-psycannon", "sublimator", "gatling-psilencer+heavy-incinerator", "gatling-psilencer+heavy-psycannon", "gatling-psilencer+sublimator", "heavy-incinerator+heavy-psycannon", "heavy-incinerator+sublimator", "heavy-psycannon+sublimator"],
				["None", "Gatling psilencer", "Heavy incinerator", "Heavy psycannon (+15 pts)", "Sublimator (+15 pts)", "Gatling psilencer + Heavy incinerator", "Gatling psilencer + Heavy psycannon (+15 pts)", "Gatling psilencer + Sublimator (+15 pts)", "Heavy incinerator + Heavy psycannon (+15 pts)", "Heavy incinerator + Sublimator (+15 pts)", "Heavy psycannon + Sublimator (+30 pts)"])},
			{"field": GMNDK_FRAGSTORM_FIELD, "label": "Fragstorm grenade launcher", "choices": [{"id": false, "label": "Not equipped"}, {"id": true, "label": "Fragstorm grenade launcher"}]},
		]
	if definition == BROTHERHOOD_LIBRARIAN:
		return [{"field": LIBRARIAN_RANGED_FIELD, "label": "Optional Ranged Weapon", "choices": _choices(["none", "combi-weapon", "storm-bolter"], ["None", "Combi-weapon", "Storm bolter"])}]
	if definition == STORMHAWK_INTERCEPTOR:
		return [
			{"field": STORMHAWK_PRIMARY_FIELD, "label": "Las-talon Slot", "choices": _choices(["las-talon", "icarus-stormcannon"], ["Las-talon", "Icarus stormcannon"])},
			{"field": STORMHAWK_MISSILE_FIELD, "label": "Skyhammer Missile Slot", "choices": _choices(["skyhammer-missile-launcher", "twin-heavy-bolter", "typhoon-missile-launcher"], ["Skyhammer missile launcher", "Twin heavy bolter", "Typhoon missile launcher"])},
		]
	if definition == STORMTALON_GUNSHIP:
		return [{"field": STORMTALON_MISSILE_FIELD, "label": "Skyhammer Missile Slot", "choices": _choices(["skyhammer-missile-launcher", "twin-heavy-bolter", "twin-lascannon", "typhoon-missile-launcher"], ["Skyhammer missile launcher", "Twin heavy bolter", "Twin lascannon", "Typhoon missile launcher"])}]
	return []

static func _matches_descriptors(equipment: Variant, descriptors: Array[Dictionary]) -> bool:
	if not equipment is Dictionary or equipment.size() != descriptors.size():
		return false
	for descriptor: Dictionary in descriptors:
		var field := str(descriptor.field)
		if not equipment.has(field):
			return false
		var val: Variant = equipment[field]
		var matched := false
		for choice: Dictionary in descriptor.choices:
			if typeof(choice.id) == typeof(val) and choice.id == val:
				matched = true
				break
		if not matched:
			return false
	return true

static func valid_for_model(definition: String, equipment: Variant, models: int, model_index: int) -> bool:
	if not supports(definition) or not equipment is Dictionary or not _valid_models_for(definition, models):
		return false
	if model_index < 0 or model_index >= models:
		return false
	return _matches_descriptors(equipment, controls_for_model(definition, models, model_index))

static func valid(definition: String, equipment: Variant, models: int) -> bool:
	if is_model_scoped(definition):
		return false
	return valid_for_model(definition, equipment, models, 0)

static func valid_saved(definition: String, loadout: Variant, models: int) -> bool:
	if not supports(definition) or not _valid_models_for(definition, models):
		return false
	if not is_model_scoped(definition):
		return valid(definition, loadout, models)
	if not loadout is Array or loadout.size() != models:
		return false
	for index: int in range(models):
		if not valid_for_model(definition, loadout[index], models, index):
			return false
	if definition in [STRIKE_SQUAD, INTERCEPTOR_SQUAD]:
		var field := STRIKE_LOADOUT_FIELD if definition == STRIKE_SQUAD else INTERCEPTOR_LOADOUT_FIELD
		var heavy := 0
		for index: int in range(1, models):
			var row: Dictionary = loadout[index]
			if str(row.get(field, "standard")) != "standard":
				heavy += 1
		return heavy <= (models / 5)
	if definition == PURIFIER_SQUAD:
		var heavy := 0
		for index: int in range(1, models):
			var row: Dictionary = loadout[index]
			if str(row.get(PURIFIER_LOADOUT_FIELD, "standard")) != "standard":
				heavy += 1
		return heavy <= 2 * (models / 5)
	if definition == PURGATION_SQUAD:
		var heavy := 0
		for index: int in range(1, models):
			var row: Dictionary = loadout[index]
			if str(row.get(PURGATION_LOADOUT_FIELD, "standard")) != "standard":
				heavy += 1
		return heavy <= 4
	if definition in [BROTHERHOOD_TERMINATORS, PALADIN_SQUAD]:
		var is_paladin := definition == PALADIN_SQUAD
		var field := PALADIN_LOADOUT_FIELD if is_paladin else TERMINATOR_LOADOUT_FIELD
		var heavy := 0
		var narthecium := 0
		var banner := 0
		for index: int in range(1, models):
			var row: Dictionary = loadout[index]
			var choice := str(row.get(field, "storm-bolter"))
			if choice in ["incinerator", "psilencer", "psycannon"]:
				heavy += 1
			elif choice == "narthecium":
				narthecium += 1
			elif choice.begins_with("banner-"):
				banner += 1
		var heavy_cap := (2 if is_paladin else 1) * (models / 5)
		return heavy <= heavy_cap and narthecium <= 1 and banner <= 1
	return false

static func points(definition: String, loadout: Variant, models: int) -> int:
	if not supports(definition) or not valid_saved(definition, loadout, models):
		return 0
	if definition == BROTHERHOOD_TERMINATORS:
		var surcharge := int(Profiles.profile("brotherhood-terminator-squad").get("wargear_costs", {}).get("psycannon", 5))
		var total := 0
		for row: Dictionary in loadout:
			if str(row.get(TERMINATOR_LOADOUT_FIELD, "")) in ["psycannon", "banner-psycannon"]:
				total += surcharge
		return total
	if definition == PALADIN_SQUAD:
		var surcharge := int(Profiles.profile("paladin-squad").get("wargear_costs", {}).get("psycannon", 5))
		var total := 0
		for row: Dictionary in loadout:
			if str(row.get(PALADIN_LOADOUT_FIELD, "")) in ["psycannon", "banner-psycannon"]:
				total += surcharge
		return total
	if definition == PURGATION_SQUAD:
		var surcharge := int(Profiles.profile("purgation-squad").get("wargear_costs", {}).get("psycannon", 5))
		var total := 0
		for row: Dictionary in loadout:
			if str(row.get(PURGATION_LOADOUT_FIELD, "")) == "psycannon":
				total += surcharge
		return total
	if definition == NEMESIS_DREADKNIGHT:
		var costs: Dictionary = Profiles.profile("nemesis-dreadknight").get("wargear_costs", {})
		var rng := str(loadout.get(NDK_RANGED_FIELD, "none"))
		return int(costs.get("heavy-psycannon", 15)) if "heavy-psycannon" in rng.split("+") else 0
	if definition == STORMRAVEN_GUNSHIP:
		var hb_cost := int(Profiles.profile("stormraven-gunship").get("wargear_costs", {}).get("hurricane-bolter", 10))
		return 2 * hb_cost if bool(loadout.get(STORMRAVEN_HB_FIELD, false)) else 0
	if definition == GM_DREADKNIGHT:
		var costs: Dictionary = Profiles.profile("grand-master-in-nemesis-dreadknight").get("wargear_costs", {})
		var rng := str(loadout.get(GMNDK_RANGED_FIELD, "none"))
		var total := 0
		for part: String in rng.split("+"):
			if costs.has(part):
				total += int(costs[part])
		return total
	return 0

static func _weapon(slug: String, kind: String, weapon_id: String) -> Dictionary:
	return Profiles.additional_weapon(slug, kind, weapon_id)

static func _weapon_copy(slug: String, kind: String, weapon_id: String, override_id: String) -> Dictionary:
	var w := _weapon(slug, kind, weapon_id)
	if not w.is_empty():
		w.id = override_id
	return w

static func prepare(unit: Dictionary, definition: String, equipment: Dictionary, models: int, model_index: int) -> void:
	var idx := 0 if model_index < 0 and not is_model_scoped(definition) else model_index
	if not valid_for_model(definition, equipment, models, idx):
		return
	var slug := _identity(definition)
	var source := Profiles.profile(slug)
	var ranged: Array[Dictionary] = []
	var melee: Array[Dictionary] = []

	if definition == GRAND_MASTER:
		ranged.append(_weapon(slug, "ranged", str(equipment[GRAND_MASTER_RANGED_FIELD])))
		melee.append(_weapon(slug, "melee", "nemesis-force-weapon"))

	elif definition == BROTHER_CAPTAIN:
		ranged.append(_weapon(slug, "ranged", str(equipment[BROTHER_CAPTAIN_RANGED_FIELD])))
		melee.append(_weapon(slug, "melee", "nemesis-force-weapon"))

	elif definition in [STRIKE_SQUAD, INTERCEPTOR_SQUAD, PURGATION_SQUAD]:
		var field := STRIKE_LOADOUT_FIELD if definition == STRIKE_SQUAD else (INTERCEPTOR_LOADOUT_FIELD if definition == INTERCEPTOR_SQUAD else PURGATION_LOADOUT_FIELD)
		if idx == 0:
			ranged.append(_weapon(slug, "ranged", "storm-bolter"))
			melee.append(_weapon(slug, "melee", "nemesis-force-weapon"))
		else:
			var choice := str(equipment[field])
			if choice == "standard":
				ranged.append(_weapon(slug, "ranged", "storm-bolter"))
				melee.append(_weapon(slug, "melee", "nemesis-force-weapon"))
			else:
				ranged.append(_weapon(slug, "ranged", choice))
				melee.append(_weapon(slug, "melee", "close-combat-weapon"))

	elif definition == PURIFIER_SQUAD:
		ranged.append(_weapon(slug, "ranged", "purifying-flame"))
		if idx == 0:
			ranged.append(_weapon(slug, "ranged", "storm-bolter"))
			melee.append(_weapon(slug, "melee", "nemesis-force-weapon"))
		else:
			var choice := str(equipment[PURIFIER_LOADOUT_FIELD])
			if choice == "standard":
				ranged.append(_weapon(slug, "ranged", "storm-bolter"))
				melee.append(_weapon(slug, "melee", "nemesis-force-weapon"))
			else:
				ranged.append(_weapon(slug, "ranged", choice))
				melee.append(_weapon(slug, "melee", "close-combat-weapon"))

	elif definition in [BROTHERHOOD_TERMINATORS, PALADIN_SQUAD]:
		var field := PALADIN_LOADOUT_FIELD if definition == PALADIN_SQUAD else TERMINATOR_LOADOUT_FIELD
		melee.append(_weapon(slug, "melee", "nemesis-force-weapon"))
		if idx == 0:
			ranged.append(_weapon(slug, "ranged", "storm-bolter"))
			unit.gk_narthecium = false
			unit.gk_ancients_banner = false
		else:
			var choice := str(equipment[field])
			unit.gk_narthecium = choice == "narthecium"
			unit.gk_ancients_banner = choice.begins_with("banner-")
			if choice == "narthecium":
				pass
			elif choice.begins_with("banner-"):
				ranged.append(_weapon(slug, "ranged", choice.trim_prefix("banner-")))
			else:
				ranged.append(_weapon(slug, "ranged", choice))

	elif definition == NEMESIS_DREADKNIGHT:
		var rng := str(equipment[NDK_RANGED_FIELD])
		if rng != "none":
			for part: String in rng.split("+"):
				ranged.append(_weapon(slug, "ranged", part))
		melee.append(_weapon(slug, "melee", str(equipment[NDK_MELEE_FIELD])))

	elif definition == LAND_RAIDER:
		ranged.append(_weapon(slug, "ranged", "godhammer-lascannon"))
		ranged.append(_weapon_copy(slug, "ranged", "godhammer-lascannon", "godhammer-lascannon-2"))
		ranged.append(_weapon(slug, "ranged", "twin-heavy-bolter"))
		if bool(equipment[LR_HK_FIELD]):
			ranged.append(_weapon(slug, "ranged", "hunter-killer-missile"))
		if bool(equipment[LR_MM_FIELD]):
			ranged.append(_weapon(slug, "ranged", "multi-melta"))
		if bool(equipment[LR_SB_FIELD]):
			ranged.append(_weapon(slug, "ranged", "storm-bolter"))
		melee.append(_weapon(slug, "melee", "armoured-tracks"))

	elif definition == LAND_RAIDER_CRUSADER:
		ranged.append(_weapon(slug, "ranged", "hurricane-bolter"))
		ranged.append(_weapon_copy(slug, "ranged", "hurricane-bolter", "hurricane-bolter-2"))
		ranged.append(_weapon(slug, "ranged", "twin-assault-cannon"))
		if bool(equipment[LRC_HK_FIELD]):
			ranged.append(_weapon(slug, "ranged", "hunter-killer-missile"))
		if bool(equipment[LRC_MM_FIELD]):
			ranged.append(_weapon(slug, "ranged", "multi-melta"))
		if bool(equipment[LRC_SB_FIELD]):
			ranged.append(_weapon(slug, "ranged", "storm-bolter"))
		melee.append(_weapon(slug, "melee", "armoured-tracks"))

	elif definition == LAND_RAIDER_REDEEMER:
		ranged.append(_weapon(slug, "ranged", "flamestorm-cannon"))
		ranged.append(_weapon_copy(slug, "ranged", "flamestorm-cannon", "flamestorm-cannon-2"))
		ranged.append(_weapon(slug, "ranged", "twin-assault-cannon"))
		if bool(equipment[LRR_HK_FIELD]):
			ranged.append(_weapon(slug, "ranged", "hunter-killer-missile"))
		if bool(equipment[LRR_MM_FIELD]):
			ranged.append(_weapon(slug, "ranged", "multi-melta"))
		if bool(equipment[LRR_SB_FIELD]):
			ranged.append(_weapon(slug, "ranged", "storm-bolter"))
		melee.append(_weapon(slug, "melee", "armoured-tracks"))

	elif definition == RAZORBACK:
		ranged.append(_weapon(slug, "ranged", str(equipment[RAZORBACK_PRIMARY_FIELD])))
		if bool(equipment[RAZORBACK_HK_FIELD]):
			ranged.append(_weapon(slug, "ranged", "hunter-killer-missile"))
		if bool(equipment[RAZORBACK_SB_FIELD]):
			ranged.append(_weapon(slug, "ranged", "storm-bolter"))
		melee.append(_weapon(slug, "melee", "armoured-tracks"))

	elif definition == RHINO:
		ranged.append(_weapon(slug, "ranged", "storm-bolter"))
		if bool(equipment[RHINO_SB_FIELD]):
			ranged.append(_weapon_copy(slug, "ranged", "storm-bolter", "storm-bolter-2"))
		if bool(equipment[RHINO_HK_FIELD]):
			ranged.append(_weapon(slug, "ranged", "hunter-killer-missile"))
		melee.append(_weapon(slug, "melee", "armoured-tracks"))

	elif definition == STORMRAVEN_GUNSHIP:
		ranged.append(_weapon(slug, "ranged", "stormstrike-missile-launcher"))
		ranged.append(_weapon_copy(slug, "ranged", "stormstrike-missile-launcher", "stormstrike-missile-launcher-2"))
		ranged.append(_weapon(slug, "ranged", str(equipment[STORMRAVEN_ASSAULT_FIELD])))
		ranged.append(_weapon(slug, "ranged", str(equipment[STORMRAVEN_TYPHOON_FIELD])))
		if bool(equipment[STORMRAVEN_HB_FIELD]):
			ranged.append(_weapon(slug, "ranged", "hurricane-bolter"))
			ranged.append(_weapon_copy(slug, "ranged", "hurricane-bolter", "hurricane-bolter-2"))
		melee.append(_weapon(slug, "melee", "armoured-hull"))

	elif definition == VENERABLE_DREADNOUGHT:
		ranged.append(_weapon(slug, "ranged", str(equipment[VENDREAD_PRIMARY_FIELD])))
		ranged.append(_weapon(slug, "ranged", str(equipment[VENDREAD_SECONDARY_FIELD])))
		melee.append(_weapon(slug, "melee", "dreadnought-combat-weapon"))

	elif definition == GM_DREADKNIGHT:
		var rng := str(equipment[GMNDK_RANGED_FIELD])
		if rng != "none":
			for part: String in rng.split("+"):
				ranged.append(_weapon(slug, "ranged", part))
		if bool(equipment[GMNDK_FRAGSTORM_FIELD]):
			ranged.append(_weapon(slug, "ranged", "fragstorm-grenade-launcher"))
		melee.append(_weapon(slug, "melee", str(equipment[GMNDK_MELEE_FIELD])))

	elif definition == BROTHERHOOD_LIBRARIAN:
		ranged.append(_weapon(slug, "ranged", "vortex-of-doom"))
		var opt := str(equipment[LIBRARIAN_RANGED_FIELD])
		if opt != "none":
			ranged.append(_weapon(slug, "ranged", opt))
		melee.append(_weapon(slug, "melee", "nemesis-force-weapon"))

	elif definition == STORMHAWK_INTERCEPTOR:
		ranged.append(_weapon(slug, "ranged", str(equipment[STORMHAWK_PRIMARY_FIELD])))
		ranged.append(_weapon(slug, "ranged", str(equipment[STORMHAWK_MISSILE_FIELD])))
		ranged.append(_weapon(slug, "ranged", "twin-assault-cannon"))
		melee.append(_weapon(slug, "melee", "armoured-hull"))

	elif definition == STORMTALON_GUNSHIP:
		ranged.append(_weapon(slug, "ranged", str(equipment[STORMTALON_MISSILE_FIELD])))
		ranged.append(_weapon(slug, "ranged", "twin-assault-cannon"))
		melee.append(_weapon(slug, "melee", "armoured-hull"))

	if ranged.has({}) or melee.has({}):
		return
	unit.ranged_weapons = ranged
	unit.melee_weapons = melee
	unit.max_wounds = int(source.stats.wounds)
	unit.wounds = unit.max_wounds
	unit.defense = {
		"toughness": int(source.stats.toughness),
		"save_target": int(source.stats.save_target),
		"invulnerable_target": int(source.stats.invulnerable_target),
	}
	for field: String in equipment:
		unit[field] = equipment[field]
	unit.grey_knights_saved_equipment_locked = true
