extends RefCounted
## Persistent 11e saved equipment options for all 14 option-bearing Emperor's Children datasheets.
## The 9 option-free Emperor's Children datasheets keep fixed loadouts from CurrentEmperorsChildren.

const Profiles = preload("res://scripts/edition_11/current_reference_emperors_children_profiles.gd")

const PREFIX := "40kdc:11e:emperors-children:"
const LORD_EXULTANT := PREFIX + "lord-exultant"
const TORMENTORS := PREFIX + "tormentors"
const INFRACTORS := PREFIX + "infractors"
const CHAOS_TERMINATORS := PREFIX + "chaos-terminators"
const CHAOS_LAND_RAIDER := PREFIX + "chaos-land-raider"
const LORD_KAKOPHONIST := PREFIX + "lord-kakophonist"
const NOISE_MARINES := PREFIX + "noise-marines"
const MAULERFIEND := PREFIX + "maulerfiend"
const HELDRAKE := PREFIX + "heldrake"
const CHAOS_RHINO := PREFIX + "chaos-rhino"
const DAEMONETTES := PREFIX + "daemonettes"
const KEEPER_OF_SECRETS := PREFIX + "keeper-of-secrets"
const SEEKERS := PREFIX + "seekers"
const DEFILER := PREFIX + "defiler"

const ALL_SUPPORTED := [
	LORD_EXULTANT,
	TORMENTORS,
	INFRACTORS,
	CHAOS_TERMINATORS,
	CHAOS_LAND_RAIDER,
	LORD_KAKOPHONIST,
	NOISE_MARINES,
	MAULERFIEND,
	HELDRAKE,
	CHAOS_RHINO,
	DAEMONETTES,
	KEEPER_OF_SECRETS,
	SEEKERS,
	DEFILER,
]

const MODEL_SCOPED := [
	TORMENTORS,
	INFRACTORS,
	CHAOS_TERMINATORS,
	NOISE_MARINES,
	DAEMONETTES,
	SEEKERS,
]

const LORD_EXULTANT_PISTOL_FIELD := "ec_lord_exultant_pistol_slot"
const LORD_EXULTANT_WEAPON_FIELD := "ec_lord_exultant_weapon_slot"
const TORMENTOR_OBSESSIONIST_PISTOL_FIELD := "ec_tormentor_obsessionist_pistol"
const TORMENTOR_OBSESSIONIST_MELEE_FIELD := "ec_tormentor_obsessionist_melee"
const TORMENTOR_RANGED_FIELD := "ec_tormentor_ranged"
const TORMENTOR_ICON_FIELD := "ec_tormentor_icon"
const INFRACTOR_OBSESSIONIST_PISTOL_FIELD := "ec_infractor_obsessionist_pistol"
const INFRACTOR_OBSESSIONIST_MELEE_FIELD := "ec_infractor_obsessionist_melee"
const INFRACTOR_ICON_FIELD := "ec_infractor_icon"
const TERMINATOR_RANGED_FIELD := "ec_terminator_ranged"
const TERMINATOR_MELEE_FIELD := "ec_terminator_melee"
const LAND_RAIDER_PINTLE_FIELD := "ec_land_raider_pintle_gun"
const LAND_RAIDER_HAVOC_FIELD := "ec_land_raider_havoc_launcher"
const KAKOPHONIST_WEAPON_FIELD := "ec_lord_kakophonist_weapon"
const NOISE_DISHARMONIST_FIELD := "ec_noise_disharmonist_loadout"
const NOISE_MARINE_RANGED_FIELD := "ec_noise_marine_ranged"
const MAULERFIEND_SECONDARY_FIELD := "ec_maulerfiend_secondary"
const HELDRAKE_RANGED_FIELD := "ec_heldrake_ranged"
const RHINO_PINTLE_FIELD := "ec_rhino_pintle_gun"
const RHINO_HAVOC_FIELD := "ec_rhino_havoc_launcher"
const DAEMONETTE_WARGEAR_FIELD := "ec_daemonette_wargear"
const KEEPER_OPTION_FIELD := "ec_keeper_option"
const SEEKER_WARGEAR_FIELD := "ec_seeker_wargear"
const DEFILER_MAIN_FIELD := "ec_defiler_main_gun"
const DEFILER_SPONSON_FIELD := "ec_defiler_sponson"
const DEFILER_FLAMER_SLOT_FIELD := "ec_defiler_hull_flamer_slot"
const DEFILER_MISSILE_SLOT_FIELD := "ec_defiler_missile_slot"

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

static func defaults(definition: String) -> Dictionary:
	if definition == LORD_EXULTANT:
		return {LORD_EXULTANT_PISTOL_FIELD: "plasma-pistol", LORD_EXULTANT_WEAPON_FIELD: "phoenix-power-spear"}
	if definition == TORMENTORS:
		return {TORMENTOR_RANGED_FIELD: "boltgun", TORMENTOR_ICON_FIELD: false}
	if definition == INFRACTORS:
		return {INFRACTOR_ICON_FIELD: false}
	if definition == CHAOS_TERMINATORS:
		return {TERMINATOR_RANGED_FIELD: "combi-bolter", TERMINATOR_MELEE_FIELD: "accursed-weapon"}
	if definition == CHAOS_LAND_RAIDER:
		return {LAND_RAIDER_PINTLE_FIELD: "none", LAND_RAIDER_HAVOC_FIELD: false}
	if definition == LORD_KAKOPHONIST:
		return {KAKOPHONIST_WEAPON_FIELD: "power-sword"}
	if definition == NOISE_MARINES:
		return {NOISE_MARINE_RANGED_FIELD: "sonic-blaster"}
	if definition == MAULERFIEND:
		return {MAULERFIEND_SECONDARY_FIELD: "lasher-tendrils"}
	if definition == HELDRAKE:
		return {HELDRAKE_RANGED_FIELD: "hades-autocannon"}
	if definition == CHAOS_RHINO:
		return {RHINO_PINTLE_FIELD: "none", RHINO_HAVOC_FIELD: "none"}
	if definition == DAEMONETTES:
		return {DAEMONETTE_WARGEAR_FIELD: "none"}
	if definition == KEEPER_OF_SECRETS:
		return {KEEPER_OPTION_FIELD: "none"}
	if definition == SEEKERS:
		return {SEEKER_WARGEAR_FIELD: "none"}
	if definition == DEFILER:
		return {
			DEFILER_MAIN_FIELD: "hades-battle-cannon",
			DEFILER_SPONSON_FIELD: "excruciator-cannons",
			DEFILER_FLAMER_SLOT_FIELD: "heavy-baleflamer",
			DEFILER_MISSILE_SLOT_FIELD: "heavy-missile-launcher",
		}
	return {}

static func defaults_for_model(definition: String, models: int, model_index: int) -> Dictionary:
	if role(definition, models, model_index).is_empty():
		return {}
	if definition == TORMENTORS and model_index == 0:
		return {TORMENTOR_OBSESSIONIST_PISTOL_FIELD: "bolt-pistol", TORMENTOR_OBSESSIONIST_MELEE_FIELD: "power-sword"}
	if definition == INFRACTORS and model_index == 0:
		return {INFRACTOR_OBSESSIONIST_PISTOL_FIELD: "bolt-pistol", INFRACTOR_OBSESSIONIST_MELEE_FIELD: "power-sword"}
	if definition == NOISE_MARINES and model_index == 0:
		return {NOISE_DISHARMONIST_FIELD: "sonic-blaster"}
	if definition == DAEMONETTES and model_index == 0:
		return {}
	if definition == SEEKERS and model_index == 0:
		return {}
	return defaults(definition)

static func role(definition: String, models: int, model_index: int) -> String:
	if not supports(definition) or not _valid_models_for(definition, models) or model_index < 0 or model_index >= models:
		return ""
	if definition == TORMENTORS:
		return "obsessionist" if model_index == 0 else "tormentor"
	if definition == INFRACTORS:
		return "obsessionist" if model_index == 0 else "infractor"
	if definition == CHAOS_TERMINATORS:
		return "terminator-champion" if model_index == 0 else "chaos-terminator"
	if definition == NOISE_MARINES:
		return "disharmonist" if model_index == 0 else "noise-marine"
	if definition == DAEMONETTES:
		return "alluress" if model_index == 0 else "daemonette"
	if definition == SEEKERS:
		return "heartseeker" if model_index == 0 else "seeker"
	return definition.get_slice(":", 3)

static func model_label(definition: String, models: int, model_index: int) -> String:
	var r := role(definition, models, model_index)
	if r.is_empty():
		return ""
	if r == "obsessionist":
		return "Obsessionist"
	if r == "tormentor":
		return "Tormentor %d" % (model_index + 1)
	if r == "infractor":
		return "Infractor %d" % (model_index + 1)
	if r == "terminator-champion":
		return "Terminator Champion"
	if r == "chaos-terminator":
		return "Chaos Terminator %d" % (model_index + 1)
	if r == "disharmonist":
		return "Disharmonist"
	if r == "noise-marine":
		return "Noise Marine %d" % (model_index + 1)
	if r == "alluress":
		return "Alluress"
	if r == "daemonette":
		return "Daemonette %d" % (model_index + 1)
	if r == "heartseeker":
		return "Heartseeker"
	if r == "seeker":
		return "Seeker %d" % (model_index + 1)
	var rec := Profiles.profile(definition.get_slice(":", 3))
	return str(rec.get("name", "Model %d" % (model_index + 1)))

static func _choices(ids: Array, labels: Array) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for index in range(ids.size()):
		result.append({"id": ids[index], "label": labels[index]})
	return result

static func controls(definition: String) -> Array[Dictionary]:
	if definition == LORD_EXULTANT:
		return [
			{"field": LORD_EXULTANT_PISTOL_FIELD, "label": "Plasma pistol slot", "choices": _choices(["plasma-pistol", "power-fist", "rapture-lash"], ["Plasma pistol", "Power fist", "Rapture lash"])},
			{"field": LORD_EXULTANT_WEAPON_FIELD, "label": "Spear slot", "choices": _choices(["phoenix-power-spear", "master-crafted-power-sword", "screamer-pistol"], ["Phoenix power spear", "Master-crafted power sword", "Screamer pistol"])},
		]
	if definition == TORMENTORS:
		return [
			{"field": TORMENTOR_RANGED_FIELD, "label": "Tormentor ranged weapon", "choices": _choices(["boltgun", "meltagun", "plasma-gun"], ["Boltgun", "Meltagun (1 per 5 models)", "Plasma gun (1 per 5 models)"])},
			{"field": TORMENTOR_ICON_FIELD, "label": "Icon of Excess (max 1 per unit)", "choices": [{"id": false, "label": "No"}, {"id": true, "label": "Equipped"}]},
		]
	if definition == INFRACTORS:
		return [
			{"field": INFRACTOR_ICON_FIELD, "label": "Icon of Excess (max 1 per unit)", "choices": [{"id": false, "label": "No"}, {"id": true, "label": "Equipped"}]},
		]
	if definition == CHAOS_TERMINATORS:
		return [
			{"field": TERMINATOR_RANGED_FIELD, "label": "Ranged / paired weapon", "choices": _choices(["combi-bolter", "combi-weapon", "heavy-flamer", "reaper-autocannon", "paired-accursed-weapons"], ["Combi-bolter", "Combi-weapon", "Heavy flamer (max 1)", "Reaper autocannon (max 1)", "Paired accursed weapons (replaces both)"])},
			{"field": TERMINATOR_MELEE_FIELD, "label": "Melee weapon", "choices": _choices(["accursed-weapon", "power-fist", "chainfist", "paired-accursed-weapons"], ["Accursed weapon", "Power fist (max 3)", "Chainfist (max 1)", "Paired accursed weapons (replaces both)"])},
		]
	if definition == CHAOS_LAND_RAIDER:
		return [
			{"field": LAND_RAIDER_PINTLE_FIELD, "label": "Optional combi weapon", "choices": _choices(["none", "combi-bolter", "combi-weapon"], ["None", "Combi-bolter", "Combi-weapon"])},
			{"field": LAND_RAIDER_HAVOC_FIELD, "label": "Havoc launcher", "choices": [{"id": false, "label": "Not equipped"}, {"id": true, "label": "Havoc launcher"}]},
		]
	if definition == LORD_KAKOPHONIST:
		return [
			{"field": KAKOPHONIST_WEAPON_FIELD, "label": "Power sword slot", "choices": _choices(["power-sword", "screamer-pistol-close-combat-weapon"], ["Power sword", "Screamer pistol + Close combat weapon"])},
		]
	if definition == NOISE_MARINES:
		return [
			{"field": NOISE_MARINE_RANGED_FIELD, "label": "Noise Marine ranged weapon", "choices": _choices(["sonic-blaster", "blastmaster"], ["Sonic blaster", "Blastmaster (max 2)"])},
		]
	if definition == MAULERFIEND:
		return [
			{"field": MAULERFIEND_SECONDARY_FIELD, "label": "Lasher tendrils slot", "choices": _choices(["lasher-tendrils", "magma-cutters"], ["Lasher tendrils", "2x Magma cutters"])},
		]
	if definition == HELDRAKE:
		return [
			{"field": HELDRAKE_RANGED_FIELD, "label": "Ranged weapon", "choices": _choices(["hades-autocannon", "baleflamer"], ["Hades autocannon", "Baleflamer"])},
		]
	if definition == CHAOS_RHINO:
		return [
			{"field": RHINO_PINTLE_FIELD, "label": "Additional combi weapon", "choices": _choices(["none", "combi-bolter", "combi-weapon"], ["None", "Combi-bolter", "Combi-weapon"])},
			{"field": RHINO_HAVOC_FIELD, "label": "Havoc launcher", "choices": _choices(["none", "equipped", "replace-combi-bolter"], ["Not equipped", "Equip Havoc launcher", "Replace Combi-bolter with Havoc launcher"])},
		]
	if definition == DAEMONETTES:
		return [
			{"field": DAEMONETTE_WARGEAR_FIELD, "label": "Daemonette wargear", "choices": _choices(["none", "instrument-of-chaos", "daemonic-icon"], ["None", "Instrument of Chaos (max 1)", "Daemonic Icon (max 1)"])},
		]
	if definition == KEEPER_OF_SECRETS:
		return [
			{"field": KEEPER_OPTION_FIELD, "label": "Keeper optional wargear", "choices": _choices(["none", "living-whip", "ritual-knife", "shining-aegis"], ["None", "Living whip", "Ritual knife", "Shining aegis (Save 3+)"])},
		]
	if definition == SEEKERS:
		return [
			{"field": SEEKER_WARGEAR_FIELD, "label": "Seeker wargear", "choices": _choices(["none", "instrument-of-chaos", "daemonic-icon"], ["None", "Instrument of Chaos (max 1)", "Daemonic Icon (max 1)"])},
		]
	if definition == DEFILER:
		return [
			{"field": DEFILER_MAIN_FIELD, "label": "Main cannon", "choices": _choices(["hades-battle-cannon", "ectoplasma-destructor"], ["Hades battle cannon", "Ectoplasma destructor"])},
			{"field": DEFILER_SPONSON_FIELD, "label": "Excruciator cannons slot", "choices": _choices(["excruciator-cannons", "magma-cutters"], ["2x Excruciator cannons", "2x Magma cutters"])},
			{"field": DEFILER_FLAMER_SLOT_FIELD, "label": "Heavy baleflamer slot", "choices": _choices(["heavy-baleflamer", "hades-lascannon", "heavy-reaper-autocannon", "electroscourge"], ["Heavy baleflamer", "Hades lascannon (+15 pts)", "Heavy reaper autocannon (+15 pts)", "Electroscourge (max 1)"])},
			{"field": DEFILER_MISSILE_SLOT_FIELD, "label": "Heavy missile launcher slot", "choices": _choices(["heavy-missile-launcher", "hades-lascannon", "heavy-reaper-autocannon", "electroscourge"], ["Heavy missile launcher", "Hades lascannon (+15 pts)", "Heavy reaper autocannon (+15 pts)", "Electroscourge (max 1)"])},
		]
	return []

static func controls_for_model(definition: String, models: int, model_index: int) -> Array[Dictionary]:
	if role(definition, models, model_index).is_empty():
		return []
	if definition == TORMENTORS and model_index == 0:
		return [
			{"field": TORMENTOR_OBSESSIONIST_PISTOL_FIELD, "label": "Obsessionist pistol", "choices": _choices(["bolt-pistol", "plasma-pistol"], ["Bolt pistol", "Plasma pistol"])},
			{"field": TORMENTOR_OBSESSIONIST_MELEE_FIELD, "label": "Obsessionist melee weapon", "choices": _choices(["power-sword", "rapture-lash"], ["Power sword", "Rapture lash"])},
		]
	if definition == INFRACTORS and model_index == 0:
		return [
			{"field": INFRACTOR_OBSESSIONIST_PISTOL_FIELD, "label": "Obsessionist pistol", "choices": _choices(["bolt-pistol", "plasma-pistol"], ["Bolt pistol", "Plasma pistol"])},
			{"field": INFRACTOR_OBSESSIONIST_MELEE_FIELD, "label": "Obsessionist melee weapon", "choices": _choices(["power-sword", "rapture-lash"], ["Power sword", "Rapture lash"])},
		]
	if definition == CHAOS_TERMINATORS and model_index == 0:
		return [
			{"field": TERMINATOR_RANGED_FIELD, "label": "Champion ranged / paired weapon", "choices": _choices(["combi-bolter", "combi-weapon", "paired-accursed-weapons"], ["Combi-bolter", "Combi-weapon", "Paired accursed weapons (replaces both)"])},
			{"field": TERMINATOR_MELEE_FIELD, "label": "Champion melee weapon", "choices": _choices(["accursed-weapon", "power-fist", "chainfist", "paired-accursed-weapons"], ["Accursed weapon", "Power fist (max 3)", "Chainfist (max 1)", "Paired accursed weapons (replaces both)"])},
		]
	if definition == NOISE_MARINES and model_index == 0:
		return [
			{"field": NOISE_DISHARMONIST_FIELD, "label": "Disharmonist equipment", "choices": _choices(["sonic-blaster", "screamer-pistol-power-sword"], ["Sonic blaster", "Screamer pistol + Power sword"])},
		]
	if definition in [DAEMONETTES, SEEKERS] and model_index == 0:
		return []
	return controls(definition)

static func _matches_descriptors(equipment: Variant, descriptors: Array[Dictionary]) -> bool:
	if not equipment is Dictionary or equipment.size() != descriptors.size():
		return false
	for descriptor: Dictionary in descriptors:
		if not equipment.has(descriptor.field):
			return false
		var val: Variant = equipment[descriptor.field]
		var matched := false
		for choice: Dictionary in descriptor.choices:
			if typeof(choice.id) == typeof(val) and choice.id == val:
				matched = true
				break
		if not matched:
			return false
	return true

static func _valid_model_semantics(definition: String, equipment: Dictionary) -> bool:
	if definition == CHAOS_TERMINATORS:
		var paired_r := str(equipment.get(TERMINATOR_RANGED_FIELD, "")) == "paired-accursed-weapons"
		var paired_m := str(equipment.get(TERMINATOR_MELEE_FIELD, "")) == "paired-accursed-weapons"
		if paired_r != paired_m:
			return false
	if definition == DEFILER:
		if str(equipment.get(DEFILER_FLAMER_SLOT_FIELD, "")) == "electroscourge" and str(equipment.get(DEFILER_MISSILE_SLOT_FIELD, "")) == "electroscourge":
			return false
	return true

static func valid_for_model(definition: String, equipment: Variant, models: int, model_index: int) -> bool:
	if role(definition, models, model_index).is_empty():
		return false
	if not _matches_descriptors(equipment, controls_for_model(definition, models, model_index)):
		return false
	return _valid_model_semantics(definition, equipment)

static func valid(definition: String, equipment: Variant, models: int) -> bool:
	if not supports(definition) or not _valid_models_for(definition, models):
		return false
	if is_model_scoped(definition):
		if _matches_descriptors(equipment, controls_for_model(definition, models, 1)) and _valid_model_semantics(definition, equipment):
			return true
		return _matches_descriptors(equipment, controls_for_model(definition, models, 0)) and _valid_model_semantics(definition, equipment)
	return _matches_descriptors(equipment, controls(definition)) and _valid_model_semantics(definition, equipment)

static func valid_saved(definition: String, loadout: Variant, models: int) -> bool:
	if not supports(definition) or not _valid_models_for(definition, models):
		return false
	if not is_model_scoped(definition):
		return valid(definition, loadout, models)
	if not loadout is Array or loadout.size() != models:
		return false
	for idx in range(models):
		if not valid_for_model(definition, loadout[idx], models, idx):
			return false
	if definition == TORMENTORS:
		var special_cap := floori(float(models) / 5.0)
		var melta_count := 0
		var plasma_count := 0
		var icon_count := 0
		for idx in range(1, models):
			var eq: Dictionary = loadout[idx]
			var rng := str(eq.get(TORMENTOR_RANGED_FIELD, ""))
			if rng == "meltagun":
				melta_count += 1
			elif rng == "plasma-gun":
				plasma_count += 1
			if bool(eq.get(TORMENTOR_ICON_FIELD, false)):
				icon_count += 1
		return melta_count <= special_cap and plasma_count <= special_cap and icon_count <= 1
	if definition == INFRACTORS:
		var icon_count := 0
		for idx in range(1, models):
			if bool(loadout[idx].get(INFRACTOR_ICON_FIELD, false)):
				icon_count += 1
		return icon_count <= 1
	if definition == CHAOS_TERMINATORS:
		var heavy_count := 0
		var paired_count := 0
		var fist_count := 0
		var chainfist_count := 0
		for idx in range(models):
			var eq: Dictionary = loadout[idx]
			var rng := str(eq.get(TERMINATOR_RANGED_FIELD, ""))
			var mle := str(eq.get(TERMINATOR_MELEE_FIELD, ""))
			if rng in ["heavy-flamer", "reaper-autocannon"]:
				heavy_count += 1
			if mle == "paired-accursed-weapons":
				paired_count += 1
			elif mle == "power-fist":
				fist_count += 1
			elif mle == "chainfist":
				chainfist_count += 1
		return heavy_count <= 1 and paired_count <= 1 and fist_count <= 3 and chainfist_count <= 1
	if definition == NOISE_MARINES:
		var blast_count := 0
		for idx in range(1, models):
			if str(loadout[idx].get(NOISE_MARINE_RANGED_FIELD, "")) == "blastmaster":
				blast_count += 1
		return blast_count <= 2
	if definition == DAEMONETTES:
		var inst := 0
		var icon := 0
		for idx in range(1, models):
			var wg := str(loadout[idx].get(DAEMONETTE_WARGEAR_FIELD, ""))
			if wg == "instrument-of-chaos":
				inst += 1
			elif wg == "daemonic-icon":
				icon += 1
		return inst <= 1 and icon <= 1
	if definition == SEEKERS:
		var inst := 0
		var icon := 0
		for idx in range(1, models):
			var wg := str(loadout[idx].get(SEEKER_WARGEAR_FIELD, ""))
			if wg == "instrument-of-chaos":
				inst += 1
			elif wg == "daemonic-icon":
				icon += 1
		return inst <= 1 and icon <= 1
	return true

static func points(definition: String, loadout: Variant, models: int) -> int:
	if definition != DEFILER or not valid_saved(definition, loadout, models):
		return 0
	var rec := Profiles.profile("defiler")
	var costs: Dictionary = rec.get("wargear_costs", {})
	var total := 0
	for slot: String in [DEFILER_FLAMER_SLOT_FIELD, DEFILER_MISSILE_SLOT_FIELD]:
		var picked := str(loadout.get(slot, ""))
		if costs.has(picked):
			total += int(costs[picked])
	return total

static func _weapon(slug: String, kind: String, weapon_id: String) -> Dictionary:
	return Profiles.additional_weapon(slug, kind, weapon_id)

static func prepare(unit: Dictionary, definition: String, equipment: Dictionary, models: int, model_index: int) -> void:
	var idx := 0 if model_index < 0 and not is_model_scoped(definition) else model_index
	if not valid_for_model(definition, equipment, models, idx):
		return
	var slug := definition.get_slice(":", 3)
	var source := Profiles.profile(slug)
	var ranged: Array = []
	var melee: Array = []
	unit.model_role = role(definition, models, idx)

	if definition == LORD_EXULTANT:
		ranged.append(_weapon(slug, "ranged", "bolt-pistol"))
		var pistol_slot := str(equipment[LORD_EXULTANT_PISTOL_FIELD])
		var weapon_slot := str(equipment[LORD_EXULTANT_WEAPON_FIELD])
		if pistol_slot == "plasma-pistol":
			ranged.append(_weapon(slug, "ranged", "plasma-pistol"))
		if weapon_slot == "screamer-pistol":
			ranged.append(_weapon(slug, "ranged", "screamer-pistol"))
		if weapon_slot != "screamer-pistol":
			melee.append(_weapon(slug, "melee", weapon_slot))
		if pistol_slot in ["power-fist", "rapture-lash"]:
			melee.append(_weapon(slug, "melee", pistol_slot))
		melee.append(_weapon(slug, "melee", "close-combat-weapon"))

	elif definition == TORMENTORS:
		if idx == 0:
			ranged.append(_weapon(slug, "ranged", str(equipment[TORMENTOR_OBSESSIONIST_PISTOL_FIELD])))
			melee.append(_weapon(slug, "melee", str(equipment[TORMENTOR_OBSESSIONIST_MELEE_FIELD])))
			unit.ec_icon_of_excess = false
		else:
			ranged.append(_weapon(slug, "ranged", str(equipment[TORMENTOR_RANGED_FIELD])))
			melee.append(_weapon(slug, "melee", "close-combat-weapon"))
			unit.ec_icon_of_excess = bool(equipment[TORMENTOR_ICON_FIELD])

	elif definition == INFRACTORS:
		if idx == 0:
			ranged.append(_weapon(slug, "ranged", str(equipment[INFRACTOR_OBSESSIONIST_PISTOL_FIELD])))
			melee.append(_weapon(slug, "melee", str(equipment[INFRACTOR_OBSESSIONIST_MELEE_FIELD])))
			unit.ec_icon_of_excess = false
		else:
			ranged.append(_weapon(slug, "ranged", "bolt-pistol"))
			melee.append(_weapon(slug, "melee", "duelling-sabre"))
			unit.ec_icon_of_excess = bool(equipment[INFRACTOR_ICON_FIELD])

	elif definition == CHAOS_TERMINATORS:
		var rng := str(equipment[TERMINATOR_RANGED_FIELD])
		var mle := str(equipment[TERMINATOR_MELEE_FIELD])
		if mle == "paired-accursed-weapons":
			melee.append(_weapon(slug, "melee", "paired-accursed-weapons"))
		else:
			ranged.append(_weapon(slug, "ranged", rng))
			melee.append(_weapon(slug, "melee", mle))

	elif definition == CHAOS_LAND_RAIDER:
		ranged.append(_weapon(slug, "ranged", "soulshatter-lascannon"))
		ranged.append(_weapon(slug, "ranged", "soulshatter-lascannon"))
		ranged.append(_weapon(slug, "ranged", "twin-heavy-bolter"))
		var pintle := str(equipment[LAND_RAIDER_PINTLE_FIELD])
		if pintle != "none":
			ranged.append(_weapon(slug, "ranged", pintle))
		if bool(equipment[LAND_RAIDER_HAVOC_FIELD]):
			ranged.append(_weapon(slug, "ranged", "havoc-launcher"))
		melee.append(_weapon(slug, "melee", "armoured-tracks"))

	elif definition == LORD_KAKOPHONIST:
		ranged.append(_weapon(slug, "ranged", "screamer-pistol"))
		if str(equipment[KAKOPHONIST_WEAPON_FIELD]) == "screamer-pistol-close-combat-weapon":
			ranged.append(_weapon(slug, "ranged", "screamer-pistol"))
			melee.append(_weapon(slug, "melee", "close-combat-weapon"))
		else:
			melee.append(_weapon(slug, "melee", "power-sword"))

	elif definition == NOISE_MARINES:
		if idx == 0:
			if str(equipment[NOISE_DISHARMONIST_FIELD]) == "screamer-pistol-power-sword":
				ranged.append(_weapon(slug, "ranged", "screamer-pistol"))
				melee.append(_weapon(slug, "melee", "close-combat-weapon"))
				melee.append(_weapon(slug, "melee", "power-sword"))
			else:
				ranged.append(_weapon(slug, "ranged", "sonic-blaster"))
				melee.append(_weapon(slug, "melee", "close-combat-weapon"))
		else:
			ranged.append(_weapon(slug, "ranged", str(equipment[NOISE_MARINE_RANGED_FIELD])))
			melee.append(_weapon(slug, "melee", "close-combat-weapon"))

	elif definition == MAULERFIEND:
		if str(equipment[MAULERFIEND_SECONDARY_FIELD]) == "magma-cutters":
			ranged.append(_weapon(slug, "ranged", "magma-cutters"))
			ranged.append(_weapon(slug, "ranged", "magma-cutters"))
		else:
			melee.append(_weapon(slug, "melee", "lasher-tendrils"))
		melee.append(_weapon(slug, "melee", "maulerfiend-fists"))

	elif definition == HELDRAKE:
		ranged.append(_weapon(slug, "ranged", str(equipment[HELDRAKE_RANGED_FIELD])))
		melee.append(_weapon(slug, "melee", "heldrake-claws"))

	elif definition == CHAOS_RHINO:
		var havoc := str(equipment[RHINO_HAVOC_FIELD])
		var pintle := str(equipment[RHINO_PINTLE_FIELD])
		if havoc != "replace-combi-bolter":
			ranged.append(_weapon(slug, "ranged", "combi-bolter"))
		if pintle != "none":
			ranged.append(_weapon(slug, "ranged", pintle))
		if havoc != "none":
			ranged.append(_weapon(slug, "ranged", "havoc-launcher"))
		melee.append(_weapon(slug, "melee", "armoured-tracks"))

	elif definition == DAEMONETTES:
		melee.append(_weapon(slug, "melee", "slashing-claws"))
		var wg := str(equipment.get(DAEMONETTE_WARGEAR_FIELD, "none"))
		unit.ec_instrument_of_chaos = wg == "instrument-of-chaos"
		unit.ec_daemonic_icon = wg == "daemonic-icon"

	elif definition == KEEPER_OF_SECRETS:
		ranged.append(_weapon(slug, "ranged", "phantasmagoria"))
		var opt := str(equipment[KEEPER_OPTION_FIELD])
		if opt == "living-whip":
			ranged.append(_weapon(slug, "ranged", "living-whip"))
		melee.append(_weapon(slug, "melee", "snapping-claws"))
		melee.append(_weapon(slug, "melee", "witstealer-sword"))
		if opt == "ritual-knife":
			melee.append(_weapon(slug, "melee", "ritual-knife"))
		unit.ec_shining_aegis = opt == "shining-aegis"

	elif definition == SEEKERS:
		melee.append(_weapon(slug, "melee", "lashing-tongue"))
		melee.append(_weapon(slug, "melee", "slashing-claws"))
		var wg := str(equipment.get(SEEKER_WARGEAR_FIELD, "none"))
		unit.ec_instrument_of_chaos = wg == "instrument-of-chaos"
		unit.ec_daemonic_icon = wg == "daemonic-icon"

	elif definition == DEFILER:
		ranged.append(_weapon(slug, "ranged", str(equipment[DEFILER_MAIN_FIELD])))
		if str(equipment[DEFILER_SPONSON_FIELD]) == "magma-cutters":
			ranged.append(_weapon(slug, "ranged", "magma-cutters"))
			ranged.append(_weapon(slug, "ranged", "magma-cutters"))
		else:
			ranged.append(_weapon(slug, "ranged", "excruciator-cannon"))
			ranged.append(_weapon(slug, "ranged", "excruciator-cannon"))
		for slot_field: String in [DEFILER_FLAMER_SLOT_FIELD, DEFILER_MISSILE_SLOT_FIELD]:
			var picked := str(equipment[slot_field])
			if picked == "electroscourge":
				melee.append(_weapon(slug, "melee", "electroscourge"))
			else:
				ranged.append(_weapon(slug, "ranged", picked))
		melee.append(_weapon(slug, "melee", "shearing-claws"))

	if ranged.has({}) or melee.has({}):
		return
	unit.ranged_weapons = ranged
	unit.melee_weapons = melee
	unit.max_wounds = int(source.stats.wounds)
	unit.wounds = unit.max_wounds
	var save_val := int(source.stats.save_target)
	if bool(unit.get("ec_shining_aegis", false)):
		save_val = mini(save_val, 3)
	unit.defense = {
		"toughness": int(source.stats.toughness),
		"save_target": save_val,
		"invulnerable_target": int(source.stats.invulnerable_target),
	}
	for field: String in equipment:
		unit[field] = equipment[field]
	unit.emperors_children_saved_equipment_locked = true
