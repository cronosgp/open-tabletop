extends RefCounted
## Persistent 11e saved equipment options for all 8 option-bearing Genestealer Cults datasheets.
## The 16 option-free Genestealer Cults datasheets keep fixed loadouts from CurrentGenestealerCults.

const Profiles = preload("res://scripts/edition_11/current_reference_genestealer_cults_profiles.gd")

const PREFIX := "40kdc:11e:genestealer-cults:"
const ACOLYTE_AUTOPISTOLS := PREFIX + "acolyte-hybrids-with-autopistols"
const NEOPHYTE_HYBRIDS := PREFIX + "neophyte-hybrids"
const HYBRID_METAMORPHS := PREFIX + "hybrid-metamorphs"
const GOLIATH_ROCKGRINDER := PREFIX + "goliath-rockgrinder"
const SANCTUS := PREFIX + "sanctus"
const ACHILLES_RIDGERUNNERS := PREFIX + "achilles-ridgerunners"
const ATALAN_JACKALS := PREFIX + "atalan-jackals"
const ACOLYTE_HAND_FLAMERS := PREFIX + "acolyte-hybrids-with-hand-flamers"

const ALL_SUPPORTED := [
	ACOLYTE_AUTOPISTOLS,
	NEOPHYTE_HYBRIDS,
	HYBRID_METAMORPHS,
	GOLIATH_ROCKGRINDER,
	SANCTUS,
	ACHILLES_RIDGERUNNERS,
	ATALAN_JACKALS,
	ACOLYTE_HAND_FLAMERS,
]

const MODEL_SCOPED := [
	ACOLYTE_AUTOPISTOLS,
	NEOPHYTE_HYBRIDS,
	HYBRID_METAMORPHS,
	ACHILLES_RIDGERUNNERS,
	ATALAN_JACKALS,
	ACOLYTE_HAND_FLAMERS,
]

const ACOLYTE_LEADER_MELEE_FIELD := "gsc_acolyte_leader_melee"
const ACOLYTE_AUTO_LOADOUT_FIELD := "gsc_acolyte_auto_loadout"
const ACOLYTE_FLAMER_RANGED_FIELD := "gsc_acolyte_flamer_ranged"
const NEOPHYTE_LEADER_FIELD := "gsc_neophyte_leader_loadout"
const NEOPHYTE_FIREARM_FIELD := "gsc_neophyte_firearm"
const NEOPHYTE_ICON_FIELD := "gsc_neophyte_icon"
const METAMORPH_PISTOL_FIELD := "gsc_metamorph_pistol"
const ROCKGRINDER_GUN_FIELD := "gsc_rockgrinder_main_gun"
const SANCTUS_LOADOUT_FIELD := "gsc_sanctus_loadout"
const RIDGERUNNER_GUN_FIELD := "gsc_ridgerunner_main_gun"
const RIDGERUNNER_SUPPORT_FIELD := "gsc_ridgerunner_support"
const JACKAL_RANGED_FIELD := "gsc_jackal_ranged"
const JACKAL_MELEE_FIELD := "gsc_jackal_melee"
const WOLFQUAD_HEAVY_FIELD := "gsc_wolfquad_heavy"

static func supports(definition: String) -> bool:
	return definition in ALL_SUPPORTED

static func is_model_scoped(definition: String) -> bool:
	return definition in MODEL_SCOPED

static func _valid_models_for(definition: String, models: int) -> bool:
	var slug := definition.get_slice(":", 3)
	var rec := Profiles.profile(slug)
	if rec.is_empty():
		return false
	return models in rec.get("points_by_models", {}).keys()

static func _is_wolfquad_index(models: int, model_index: int) -> bool:
	if models == 5:
		return model_index == 4
	if models == 9:
		return model_index == 8
	if models == 10:
		return model_index >= 8
	return false

static func defaults(definition: String) -> Dictionary:
	if definition == ACOLYTE_AUTOPISTOLS:
		return {ACOLYTE_AUTO_LOADOUT_FIELD: "standard"}
	if definition == NEOPHYTE_HYBRIDS:
		return {NEOPHYTE_FIREARM_FIELD: "hybrid-firearm", NEOPHYTE_ICON_FIELD: false}
	if definition == HYBRID_METAMORPHS:
		return {METAMORPH_PISTOL_FIELD: "autopistol"}
	if definition == GOLIATH_ROCKGRINDER:
		return {ROCKGRINDER_GUN_FIELD: "heavy-mining-laser"}
	if definition == SANCTUS:
		return {SANCTUS_LOADOUT_FIELD: "sanctus-bio-dagger"}
	if definition == ACHILLES_RIDGERUNNERS:
		return {RIDGERUNNER_GUN_FIELD: "heavy-mining-laser", RIDGERUNNER_SUPPORT_FIELD: "flare-launcher"}
	if definition == ATALAN_JACKALS:
		return {JACKAL_RANGED_FIELD: "atalan-small-arms", JACKAL_MELEE_FIELD: "close-combat-weapon"}
	if definition == ACOLYTE_HAND_FLAMERS:
		return {ACOLYTE_FLAMER_RANGED_FIELD: "hand-flamer"}
	return {}

static func defaults_for_model(definition: String, models: int, model_index: int) -> Dictionary:
	if definition == ACOLYTE_AUTOPISTOLS:
		if model_index == 0:
			return {ACOLYTE_LEADER_MELEE_FIELD: "cult-claws-and-knife"}
		return {ACOLYTE_AUTO_LOADOUT_FIELD: "standard"}
	if definition == NEOPHYTE_HYBRIDS:
		if model_index == 0:
			return {NEOPHYTE_LEADER_FIELD: "hybrid-firearm"}
		return {NEOPHYTE_FIREARM_FIELD: "hybrid-firearm", NEOPHYTE_ICON_FIELD: false}
	if definition == HYBRID_METAMORPHS:
		return {METAMORPH_PISTOL_FIELD: "autopistol"}
	if definition == ATALAN_JACKALS:
		if _is_wolfquad_index(models, model_index):
			return {WOLFQUAD_HEAVY_FIELD: "heavy-stubber"}
		return {JACKAL_RANGED_FIELD: "atalan-small-arms", JACKAL_MELEE_FIELD: "close-combat-weapon"}
	if definition == ACOLYTE_HAND_FLAMERS:
		if model_index == 0:
			return {ACOLYTE_LEADER_MELEE_FIELD: "cult-claws-and-knife"}
		return {ACOLYTE_FLAMER_RANGED_FIELD: "hand-flamer"}
	return defaults(definition)

static func role(definition: String, models: int, model_index: int) -> String:
	if definition in [ACOLYTE_AUTOPISTOLS, ACOLYTE_HAND_FLAMERS]:
		return "acolyte-leader" if model_index == 0 else "acolyte-hybrid"
	if definition == NEOPHYTE_HYBRIDS:
		return "neophyte-leader" if model_index == 0 else "neophyte-hybrid"
	if definition == HYBRID_METAMORPHS:
		return "metamorph-leader" if model_index == 0 else "hybrid-metamorph"
	if definition == ATALAN_JACKALS:
		return "atalan-wolfquad" if _is_wolfquad_index(models, model_index) else "atalan-jackal"
	if definition == ACHILLES_RIDGERUNNERS:
		return "achilles-ridgerunner"
	return definition.get_slice(":", 3)

static func model_label(definition: String, models: int, model_index: int) -> String:
	if definition in [ACOLYTE_AUTOPISTOLS, ACOLYTE_HAND_FLAMERS]:
		return "Acolyte Leader" if model_index == 0 else "Acolyte Hybrid %d" % model_index
	if definition == NEOPHYTE_HYBRIDS:
		return "Neophyte Leader" if model_index == 0 else "Neophyte Hybrid %d" % model_index
	if definition == HYBRID_METAMORPHS:
		return "Metamorph Leader" if model_index == 0 else "Hybrid Metamorph %d" % model_index
	if definition == ATALAN_JACKALS:
		if _is_wolfquad_index(models, model_index):
			return "Atalan Wolfquad %d" % (model_index + 1)
		return "Atalan Jackal %d" % (model_index + 1)
	if definition == ACHILLES_RIDGERUNNERS:
		return "Achilles Ridgerunner %d" % (model_index + 1)
	var rec := Profiles.profile(definition.get_slice(":", 3))
	return str(rec.get("name", "Model %d" % (model_index + 1)))

static func controls(definition: String) -> Array[Dictionary]:
	return controls_for_model(definition, 0, 1 if is_model_scoped(definition) else 0)

static func controls_for_model(definition: String, models: int, model_index: int) -> Array[Dictionary]:
	if definition == ACOLYTE_AUTOPISTOLS:
		if model_index == 0:
			return [{"field": ACOLYTE_LEADER_MELEE_FIELD, "label": "Leader Melee", "choices": [{"id": "cult-claws-and-knife", "label": "Cult claws and knife"}, {"id": "leaders-bio-weapons", "label": "Leader's bio-weapons"}]}]
		return [{"field": ACOLYTE_AUTO_LOADOUT_FIELD, "label": "Acolyte Loadout", "choices": [{"id": "standard", "label": "Autopistol + cult claws and knife"}, {"id": "cult-icon", "label": "Cult icon + cult claws and knife (max 1/unit)"}, {"id": "heavy-mining-tool", "label": "Heavy mining tool (max 3 per 5 models)"}]}]

	if definition == NEOPHYTE_HYBRIDS:
		if model_index == 0:
			return [{"field": NEOPHYTE_LEADER_FIELD, "label": "Neophyte Leader Loadout", "choices": [{"id": "hybrid-firearm", "label": "Hybrid firearm + close combat weapon"}, {"id": "anointed-chainsword", "label": "Anointed pistol + chainsword"}, {"id": "anointed-power-weapon", "label": "Anointed pistol + power weapon"}]}]
		return [
			{"field": NEOPHYTE_FIREARM_FIELD, "label": "Hybrid Ranged Weapon", "choices": [
				{"id": "hybrid-firearm", "label": "Hybrid firearm"},
				{"id": "heavy-stubber", "label": "Heavy stubber (max 1/10)"},
				{"id": "mining-laser", "label": "Mining laser (max 1/10)"},
				{"id": "seismic-cannon", "label": "Seismic cannon (max 1/10)"},
				{"id": "flamer", "label": "Flamer (max 1/10)"},
				{"id": "grenade-launcher", "label": "Grenade launcher (max 1/10)"},
				{"id": "webber", "label": "Webber (max 1/10)"},
			]},
			{"field": NEOPHYTE_ICON_FIELD, "label": "Cult Icon (requires Hybrid firearm, max 1/unit)", "choices": [{"id": false, "label": "No cult icon"}, {"id": true, "label": "Cult icon"}]},
		]

	if definition == HYBRID_METAMORPHS:
		if model_index == 0:
			return [{"field": METAMORPH_PISTOL_FIELD, "label": "Leader Ranged", "choices": [{"id": "autopistol", "label": "Autopistol"}, {"id": "hand-flamer", "label": "Hand flamer"}]}]
		return [{"field": METAMORPH_PISTOL_FIELD, "label": "Metamorph Ranged / Wargear", "choices": [{"id": "autopistol", "label": "Autopistol"}, {"id": "hand-flamer", "label": "Hand flamer"}, {"id": "cult-icon", "label": "Cult icon (max 1/unit)"}]}]

	if definition == GOLIATH_ROCKGRINDER:
		return [{"field": ROCKGRINDER_GUN_FIELD, "label": "Primary Mining Weapon", "choices": [{"id": "heavy-mining-laser", "label": "Heavy mining laser"}, {"id": "clearance-incinerator", "label": "Clearance incinerator"}, {"id": "heavy-seismic-cannon", "label": "Heavy seismic cannon"}]}]

	if definition == SANCTUS:
		return [{"field": SANCTUS_LOADOUT_FIELD, "label": "Sanctus Loadout", "choices": [{"id": "sanctus-bio-dagger", "label": "Sanctus bio-dagger"}, {"id": "cult-sniper-rifle", "label": "Cult sniper rifle + close combat weapon"}]}]

	if definition == ACHILLES_RIDGERUNNERS:
		return [
			{"field": RIDGERUNNER_GUN_FIELD, "label": "Ridgerunner Main Gun", "choices": [{"id": "heavy-mining-laser", "label": "Heavy mining laser (+10 pts)"}, {"id": "achilles-missile-launcher", "label": "Achilles missile launcher"}, {"id": "heavy-mortar", "label": "Heavy mortar"}]},
			{"field": RIDGERUNNER_SUPPORT_FIELD, "label": "Support Wargear", "choices": [{"id": "flare-launcher", "label": "Flare launcher"}, {"id": "spotter", "label": "Spotter"}, {"id": "survey-augur", "label": "Survey augur"}]},
		]

	if definition == ATALAN_JACKALS:
		if _is_wolfquad_index(models, model_index):
			return [{"field": WOLFQUAD_HEAVY_FIELD, "label": "Wolfquad Heavy Weapon", "choices": [{"id": "heavy-stubber", "label": "Heavy stubber"}, {"id": "atalan-incinerator", "label": "Atalan incinerator"}, {"id": "mining-laser", "label": "Mining laser"}]}]
		return [
			{"field": JACKAL_RANGED_FIELD, "label": "Jackal Ranged", "choices": [{"id": "atalan-small-arms", "label": "Atalan small arms"}, {"id": "grenade-launcher", "label": "Grenade launcher (max 1 per 4 Jackals)"}]},
			{"field": JACKAL_MELEE_FIELD, "label": "Jackal Melee", "choices": [{"id": "close-combat-weapon", "label": "Close combat weapon"}, {"id": "atalan-power-weapon", "label": "Atalan power weapon (max 2 per 4 Jackals)"}]},
		]

	if definition == ACOLYTE_HAND_FLAMERS:
		if model_index == 0:
			return [{"field": ACOLYTE_LEADER_MELEE_FIELD, "label": "Leader Melee", "choices": [{"id": "cult-claws-and-knife", "label": "Cult claws and knife"}, {"id": "leaders-bio-weapons", "label": "Leader's bio-weapons"}]}]
		return [{"field": ACOLYTE_FLAMER_RANGED_FIELD, "label": "Acolyte Ranged / Wargear", "choices": [{"id": "hand-flamer", "label": "Hand flamer"}, {"id": "cult-icon", "label": "Cult icon (max 1/unit)"}, {"id": "demolition-charges", "label": "Demolition charges (max 2 per 5 models)"}]}]

	return []

static func valid_for_model(definition: String, equipment: Variant, models: int, model_index: int) -> bool:
	if not supports(definition) or not equipment is Dictionary or not _valid_models_for(definition, models):
		return false
	if model_index < 0 or model_index >= models:
		return false

	if definition == ACOLYTE_AUTOPISTOLS:
		if model_index == 0:
			return equipment.size() == 1 and str(equipment.get(ACOLYTE_LEADER_MELEE_FIELD, "")) in ["cult-claws-and-knife", "leaders-bio-weapons"]
		return equipment.size() == 1 and str(equipment.get(ACOLYTE_AUTO_LOADOUT_FIELD, "")) in ["standard", "cult-icon", "heavy-mining-tool"]

	if definition == NEOPHYTE_HYBRIDS:
		if model_index == 0:
			return equipment.size() == 1 and str(equipment.get(NEOPHYTE_LEADER_FIELD, "")) in ["hybrid-firearm", "anointed-chainsword", "anointed-power-weapon"]
		if equipment.size() != 2 or not equipment.has(NEOPHYTE_FIREARM_FIELD) or not equipment.has(NEOPHYTE_ICON_FIELD):
			return false
		if not equipment[NEOPHYTE_ICON_FIELD] is bool:
			return false
		var firearm := str(equipment[NEOPHYTE_FIREARM_FIELD])
		if firearm not in ["hybrid-firearm", "heavy-stubber", "mining-laser", "seismic-cannon", "flamer", "grenade-launcher", "webber"]:
			return false
		if bool(equipment[NEOPHYTE_ICON_FIELD]) and firearm != "hybrid-firearm":
			return false
		return true

	if definition == HYBRID_METAMORPHS:
		if equipment.size() != 1 or not equipment.has(METAMORPH_PISTOL_FIELD):
			return false
		var choice := str(equipment[METAMORPH_PISTOL_FIELD])
		if model_index == 0:
			return choice in ["autopistol", "hand-flamer"]
		return choice in ["autopistol", "hand-flamer", "cult-icon"]

	if definition == GOLIATH_ROCKGRINDER:
		return equipment.size() == 1 and str(equipment.get(ROCKGRINDER_GUN_FIELD, "")) in ["heavy-mining-laser", "clearance-incinerator", "heavy-seismic-cannon"]

	if definition == SANCTUS:
		return equipment.size() == 1 and str(equipment.get(SANCTUS_LOADOUT_FIELD, "")) in ["sanctus-bio-dagger", "cult-sniper-rifle"]

	if definition == ACHILLES_RIDGERUNNERS:
		if equipment.size() != 2:
			return false
		return str(equipment.get(RIDGERUNNER_GUN_FIELD, "")) in ["heavy-mining-laser", "achilles-missile-launcher", "heavy-mortar"] and str(equipment.get(RIDGERUNNER_SUPPORT_FIELD, "")) in ["flare-launcher", "spotter", "survey-augur"]

	if definition == ATALAN_JACKALS:
		if _is_wolfquad_index(models, model_index):
			return equipment.size() == 1 and str(equipment.get(WOLFQUAD_HEAVY_FIELD, "")) in ["heavy-stubber", "atalan-incinerator", "mining-laser"]
		return equipment.size() == 2 and str(equipment.get(JACKAL_RANGED_FIELD, "")) in ["atalan-small-arms", "grenade-launcher"] and str(equipment.get(JACKAL_MELEE_FIELD, "")) in ["close-combat-weapon", "atalan-power-weapon"]

	if definition == ACOLYTE_HAND_FLAMERS:
		if model_index == 0:
			return equipment.size() == 1 and str(equipment.get(ACOLYTE_LEADER_MELEE_FIELD, "")) in ["cult-claws-and-knife", "leaders-bio-weapons"]
		return equipment.size() == 1 and str(equipment.get(ACOLYTE_FLAMER_RANGED_FIELD, "")) in ["hand-flamer", "cult-icon", "demolition-charges"]

	return false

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

	if definition == ACOLYTE_AUTOPISTOLS:
		var icons := 0
		var mining := 0
		for index: int in range(1, models):
			var row: Dictionary = loadout[index]
			var choice := str(row[ACOLYTE_AUTO_LOADOUT_FIELD])
			if choice == "cult-icon":
				icons += 1
			elif choice == "heavy-mining-tool":
				mining += 1
		return icons <= 1 and mining <= 3 * (models / 5)

	if definition == NEOPHYTE_HYBRIDS:
		var units_of_ten := models / 10
		var icons := 0
		var heavy_counts := {"heavy-stubber": 0, "mining-laser": 0, "seismic-cannon": 0}
		var special_counts := {"flamer": 0, "grenade-launcher": 0, "webber": 0}
		var heavy_total := 0
		var special_total := 0
		for index: int in range(1, models):
			var row: Dictionary = loadout[index]
			if bool(row[NEOPHYTE_ICON_FIELD]):
				icons += 1
			var firearm := str(row[NEOPHYTE_FIREARM_FIELD])
			if heavy_counts.has(firearm):
				heavy_counts[firearm] += 1
				heavy_total += 1
			elif special_counts.has(firearm):
				special_counts[firearm] += 1
				special_total += 1
		if icons > 1 or heavy_total > 2 * units_of_ten or special_total > 2 * units_of_ten:
			return false
		for k: String in heavy_counts:
			if int(heavy_counts[k]) > units_of_ten:
				return false
		for k: String in special_counts:
			if int(special_counts[k]) > units_of_ten:
				return false
		return true

	if definition == HYBRID_METAMORPHS:
		var icons := 0
		for index: int in range(1, models):
			var row: Dictionary = loadout[index]
			if str(row[METAMORPH_PISTOL_FIELD]) == "cult-icon":
				icons += 1
		return icons <= 1

	if definition == ACHILLES_RIDGERUNNERS:
		return true

	if definition == ATALAN_JACKALS:
		var jackal_count := 4 if models == 5 else 8
		var units_of_four := jackal_count / 4
		var launchers := 0
		var power_weapons := 0
		for index: int in range(models):
			if _is_wolfquad_index(models, index):
				continue
			var row: Dictionary = loadout[index]
			if str(row[JACKAL_RANGED_FIELD]) == "grenade-launcher":
				launchers += 1
			if str(row[JACKAL_MELEE_FIELD]) == "atalan-power-weapon":
				power_weapons += 1
		return launchers <= units_of_four and power_weapons <= 2 * units_of_four

	if definition == ACOLYTE_HAND_FLAMERS:
		var icons := 0
		var demos := 0
		for index: int in range(1, models):
			var row: Dictionary = loadout[index]
			var choice := str(row[ACOLYTE_FLAMER_RANGED_FIELD])
			if choice == "cult-icon":
				icons += 1
			elif choice == "demolition-charges":
				demos += 1
		return icons <= 1 and demos <= 2 * (models / 5)

	return false

static func points(definition: String, loadout: Variant, models: int) -> int:
	if not supports(definition) or not valid_saved(definition, loadout, models):
		return 0
	if definition == ACHILLES_RIDGERUNNERS:
		var surcharge := int(Profiles.profile("achilles-ridgerunners").get("wargear_costs", {}).get("heavy-mining-laser", 10))
		var total := 0
		for row: Dictionary in loadout:
			if str(row[RIDGERUNNER_GUN_FIELD]) == "heavy-mining-laser":
				total += surcharge
		return total
	return 0

static func _weapon(source: String, kind: String, weapon_id: String) -> Dictionary:
	return Profiles.additional_weapon(source, kind, weapon_id)

static func prepare(unit: Dictionary, definition: String, equipment: Dictionary, models: int, model_index: int) -> void:
	if not valid_for_model(definition, equipment, models, model_index):
		return
	var slug := definition.get_slice(":", 3)
	var source := Profiles.profile(slug)
	var ranged: Array[Dictionary] = []
	var melee: Array[Dictionary] = []

	if definition == ACOLYTE_AUTOPISTOLS:
		if model_index == 0:
			ranged.append(_weapon(slug, "ranged", "autopistol"))
			melee.append(_weapon(slug, "melee", str(equipment[ACOLYTE_LEADER_MELEE_FIELD])))
		else:
			var choice := str(equipment[ACOLYTE_AUTO_LOADOUT_FIELD])
			if choice == "heavy-mining-tool":
				melee.append(_weapon(slug, "melee", "heavy-mining-tool"))
			else:
				if choice == "standard":
					ranged.append(_weapon(slug, "ranged", "autopistol"))
				melee.append(_weapon(slug, "melee", "cult-claws-and-knife"))
			unit.gsc_cult_icon = choice == "cult-icon"

	elif definition == NEOPHYTE_HYBRIDS:
		if model_index == 0:
			var leader_choice := str(equipment[NEOPHYTE_LEADER_FIELD])
			ranged.append(_weapon(slug, "ranged", "autopistol"))
			if leader_choice == "hybrid-firearm":
				ranged.append(_weapon(slug, "ranged", "hybrid-firearm"))
				melee.append(_weapon(slug, "melee", "close-combat-weapon"))
			elif leader_choice == "anointed-chainsword":
				ranged.append(_weapon(slug, "ranged", "anointed-pistol"))
				melee.append(_weapon(slug, "melee", "chainsword"))
			else:
				ranged.append(_weapon(slug, "ranged", "anointed-pistol"))
				melee.append(_weapon(slug, "melee", "power-weapon"))
			unit.radius = float(source.base_radius_inches)
		else:
			var firearm := str(equipment[NEOPHYTE_FIREARM_FIELD])
			ranged.append(_weapon(slug, "ranged", "autopistol"))
			ranged.append(_weapon(slug, "ranged", firearm))
			melee.append(_weapon(slug, "melee", "close-combat-weapon"))
			unit.gsc_cult_icon = bool(equipment[NEOPHYTE_ICON_FIELD])
			unit.radius = 32.0 / 50.8 if firearm in ["mining-laser", "seismic-cannon"] else float(source.base_radius_inches)
			if firearm in ["mining-laser", "seismic-cannon"]:
				unit.base = {"shape": "circle", "radius_inches": unit.radius}

	elif definition == HYBRID_METAMORPHS:
		var pistol_choice := str(equipment[METAMORPH_PISTOL_FIELD])
		if pistol_choice in ["autopistol", "hand-flamer"]:
			ranged.append(_weapon(slug, "ranged", pistol_choice))
		unit.gsc_cult_icon = pistol_choice == "cult-icon"
		if model_index == 0:
			melee.append(_weapon(slug, "melee", "leaders-bio-weapons"))
		else:
			melee.append(_weapon(slug, "melee", "metamorph-mutations"))

	elif definition == GOLIATH_ROCKGRINDER:
		ranged.append(_weapon(slug, "ranged", str(equipment[ROCKGRINDER_GUN_FIELD])))
		ranged.append(_weapon(slug, "ranged", "heavy-stubber"))
		ranged.append(_weapon(slug, "ranged", "demolition-charge-cache"))
		melee.append(_weapon(slug, "melee", "drilldozer-blade"))

	elif definition == SANCTUS:
		var sanctus_choice := str(equipment[SANCTUS_LOADOUT_FIELD])
		if sanctus_choice == "cult-sniper-rifle":
			ranged.append(_weapon(slug, "ranged", "cult-sniper-rifle"))
			melee.append(_weapon(slug, "melee", "close-combat-weapon"))
		else:
			melee.append(_weapon(slug, "melee", "sanctus-bio-dagger"))

	elif definition == ACHILLES_RIDGERUNNERS:
		var main_gun := _weapon(slug, "ranged", str(equipment[RIDGERUNNER_GUN_FIELD]))
		var stubber := _weapon(slug, "ranged", "twin-heavy-stubber")
		var support_gear := str(equipment[RIDGERUNNER_SUPPORT_FIELD])
		if support_gear == "spotter":
			for rw: Dictionary in [main_gun, stubber]:
				var profiles_dict: Dictionary = rw.get("profiles", {})
				for pk: Variant in profiles_dict:
					var prof: Dictionary = profiles_dict[pk]
					if int(prof.get("skill", 0)) > 0:
						prof.skill = mini(int(prof.get("skill", 4)), 3)
		ranged.append(main_gun)
		ranged.append(stubber)
		melee.append(_weapon(slug, "melee", "armoured-hull"))
		var kw_copy: Array = source.keywords.duplicate()
		if support_gear == "flare-launcher" and "SMOKE" not in kw_copy:
			kw_copy.append("SMOKE")
		unit.keywords = kw_copy
		unit.gsc_flare_launcher = support_gear == "flare-launcher"
		unit.gsc_spotter = support_gear == "spotter"
		unit.gsc_survey_augur = support_gear == "survey-augur"

	elif definition == ATALAN_JACKALS:
		if _is_wolfquad_index(models, model_index):
			ranged.append(_weapon(slug, "ranged", "atalan-small-arms"))
			ranged.append(_weapon(slug, "ranged", str(equipment[WOLFQUAD_HEAVY_FIELD])))
			melee.append(_weapon(slug, "melee", "close-combat-weapon"))
			unit.gsc_atalan_role = "atalan-wolfquad"
		else:
			ranged.append(_weapon(slug, "ranged", str(equipment[JACKAL_RANGED_FIELD])))
			melee.append(_weapon(slug, "melee", str(equipment[JACKAL_MELEE_FIELD])))
			unit.gsc_atalan_role = "atalan-jackal"

	elif definition == ACOLYTE_HAND_FLAMERS:
		if model_index == 0:
			ranged.append(_weapon(slug, "ranged", "hand-flamer"))
			melee.append(_weapon(slug, "melee", str(equipment[ACOLYTE_LEADER_MELEE_FIELD])))
		else:
			var choice := str(equipment[ACOLYTE_FLAMER_RANGED_FIELD])
			if choice in ["hand-flamer", "demolition-charges"]:
				ranged.append(_weapon(slug, "ranged", choice))
			unit.gsc_cult_icon = choice == "cult-icon"
			melee.append(_weapon(slug, "melee", "cult-claws-and-knife"))

	if ranged.has({}) or melee.has({}):
		return
	unit.ranged_weapons = ranged
	unit.melee_weapons = melee
	var target_wounds := int(source.stats.wounds)
	if definition == ATALAN_JACKALS and _is_wolfquad_index(models, model_index):
		target_wounds = 4
	unit.max_wounds = target_wounds
	unit.wounds = target_wounds
	unit.defense = {
		"toughness": int(source.stats.toughness),
		"save_target": int(source.stats.save_target),
		"invulnerable_target": int(source.stats.invulnerable_target),
	}
	for field: String in equipment:
		unit[field] = equipment[field]
	unit.genestealer_cults_saved_equipment_locked = true
