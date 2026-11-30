extends RefCounted
## Persistent 11e saved equipment options for all 18 option-bearing Adeptus Custodes datasheets
## (21 Datasheets_options rows; the 9 option-free datasheets keep fixed loadouts from CurrentAdeptusCustodes).

const Profiles = preload("res://scripts/edition_11/current_reference_adeptus_custodes_profiles.gd")

const PREFIX := "40kdc:11e:adeptus-custodes:"
const SHIELD_CAPTAIN := PREFIX + "shield-captain"
const SHIELD_CAPTAIN_ALLARUS := PREFIX + "shield-captain-in-allarus-terminator-armour"
const SHIELD_CAPTAIN_JETBIKE := PREFIX + "shield-captain-on-dawneagle-jetbike"
const CUSTODIAN_WARDENS := PREFIX + "custodian-wardens"
const ALLARUS_CUSTODIANS := PREFIX + "allarus-custodians"
const VERTUS_PRAETORS := PREFIX + "vertus-praetors"
const ACHILLUS_DREADNOUGHT := PREFIX + "contemptor-achillus-dreadnought"
const CALADIUS_GRAV_TANK := PREFIX + "caladius-grav-tank"
const CORONUS_GRAV_CARRIER := PREFIX + "coronus-grav-carrier"
const TELEMON_DREADNOUGHT := PREFIX + "telemon-heavy-dreadnought"
const PALLAS_GRAV_ATTACK := PREFIX + "pallas-grav-attack"
const KNIGHT_CENTURA := PREFIX + "knight-centura"
const ANATHEMA_RHINO := PREFIX + "anathema-psykana-rhino"
const CUSTODIAN_GUARD := PREFIX + "custodian-guard-sodality"
const SENTINEL_GUARD := PREFIX + "sentinel-guard-sodality"
const GYRFALCON_JETBIKES := PREFIX + "gyrfalcon-jetbike-sodality"
const AQUILON_TALONS := PREFIX + "aquilon-terminators-with-solarite-power-talons"
const CALADIUS_ANNIHILATOR := PREFIX + "caladius-annihilator-grav-tank"

const ALL_SUPPORTED := [
	SHIELD_CAPTAIN,
	SHIELD_CAPTAIN_ALLARUS,
	SHIELD_CAPTAIN_JETBIKE,
	CUSTODIAN_WARDENS,
	ALLARUS_CUSTODIANS,
	VERTUS_PRAETORS,
	ACHILLUS_DREADNOUGHT,
	CALADIUS_GRAV_TANK,
	CORONUS_GRAV_CARRIER,
	TELEMON_DREADNOUGHT,
	PALLAS_GRAV_ATTACK,
	KNIGHT_CENTURA,
	ANATHEMA_RHINO,
	CUSTODIAN_GUARD,
	SENTINEL_GUARD,
	GYRFALCON_JETBIKES,
	AQUILON_TALONS,
	CALADIUS_ANNIHILATOR,
]

const MODEL_SCOPED := [
	CUSTODIAN_GUARD,
	SENTINEL_GUARD,
]

const SHIELD_CAPTAIN_LOADOUT_FIELD := "ac_shield_captain_loadout"
const ALLARUS_SC_WEAPON_FIELD := "ac_allarus_sc_weapon"
const JETBIKE_SC_RANGED_FIELD := "ac_jetbike_sc_ranged"
const WARDENS_WEAPON_FIELD := "ac_wardens_weapon"
const WARDENS_VEXILLA_FIELD := "ac_wardens_vexilla"
const ALLARUS_WEAPON_FIELD := "ac_allarus_weapon"
const ALLARUS_VEXILLA_FIELD := "ac_allarus_vexilla"
const VERTUS_RANGED_FIELD := "ac_vertus_ranged"
const ACHILLUS_SECONDARY_FIELD := "ac_achillus_secondary"
const CALADIUS_SECONDARY_FIELD := "ac_caladius_secondary"
const CORONUS_SECONDARY_FIELD := "ac_coronus_secondary"
const TELEMON_ARM_FIELD := "ac_telemon_arm"
const PALLAS_RANGED_FIELD := "ac_pallas_ranged"
const KNIGHT_CENTURA_LOADOUT_FIELD := "ac_knight_centura_loadout"
const RHINO_HK_FIELD := "ac_rhino_hunter_killer_missile"
const GUARD_VEXILLA_FIELD := "ac_guard_vexilla"
const SENTINEL_VEXILLA_FIELD := "ac_sentinel_vexilla"
const GYRFALCON_RANGED_FIELD := "ac_gyrfalcon_ranged"
const AQUILON_TALONS_RANGED_FIELD := "ac_aquilon_talons_ranged"
const CALADIUS_ANNIHILATOR_SECONDARY_FIELD := "ac_caladius_annihilator_secondary"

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
	if definition == SHIELD_CAPTAIN:
		return {SHIELD_CAPTAIN_LOADOUT_FIELD: "pyrithite-spear-shield"}
	if definition == SHIELD_CAPTAIN_ALLARUS:
		return {ALLARUS_SC_WEAPON_FIELD: "guardian-spear"}
	if definition == SHIELD_CAPTAIN_JETBIKE:
		return {JETBIKE_SC_RANGED_FIELD: "salvo-launcher"}
	if definition == CUSTODIAN_WARDENS:
		return {WARDENS_WEAPON_FIELD: "guardian-spear", WARDENS_VEXILLA_FIELD: false}
	if definition == ALLARUS_CUSTODIANS:
		return {ALLARUS_WEAPON_FIELD: "guardian-spear", ALLARUS_VEXILLA_FIELD: false}
	if definition == VERTUS_PRAETORS:
		return {VERTUS_RANGED_FIELD: "salvo-launcher"}
	if definition == ACHILLUS_DREADNOUGHT:
		return {ACHILLUS_SECONDARY_FIELD: "lastrum-storm-bolter"}
	if definition == CALADIUS_GRAV_TANK:
		return {CALADIUS_SECONDARY_FIELD: "twin-lastrum-bolt-cannon"}
	if definition == CORONUS_GRAV_CARRIER:
		return {CORONUS_SECONDARY_FIELD: "twin-lastrum-bolt-cannon"}
	if definition == TELEMON_DREADNOUGHT:
		return {TELEMON_ARM_FIELD: "dual-caestus-fists"}
	if definition == PALLAS_GRAV_ATTACK:
		return {PALLAS_RANGED_FIELD: "twin-arachnus-blaze-cannon"}
	if definition == KNIGHT_CENTURA:
		return {KNIGHT_CENTURA_LOADOUT_FIELD: "executioner-greatblade"}
	if definition == ANATHEMA_RHINO:
		return {RHINO_HK_FIELD: false}
	if definition == CUSTODIAN_GUARD:
		return {GUARD_VEXILLA_FIELD: false}
	if definition == SENTINEL_GUARD:
		return {SENTINEL_VEXILLA_FIELD: false}
	if definition == GYRFALCON_JETBIKES:
		return {GYRFALCON_RANGED_FIELD: "lastrum-bolt-cannon"}
	if definition == AQUILON_TALONS:
		return {AQUILON_TALONS_RANGED_FIELD: "lastrum-storm-bolter"}
	if definition == CALADIUS_ANNIHILATOR:
		return {CALADIUS_ANNIHILATOR_SECONDARY_FIELD: "twin-lastrum-bolt-cannon"}
	return {}

static func defaults_for_model(definition: String, models: int, model_index: int) -> Dictionary:
	if models > 0 and role(definition, models, model_index).is_empty():
		return {}
	return defaults(definition)

static func role(definition: String, models: int, model_index: int) -> String:
	if not supports(definition) or not _valid_models_for(definition, models) or model_index < 0 or model_index >= models:
		return ""
	if definition == CUSTODIAN_GUARD:
		return "custodian-guard"
	if definition == SENTINEL_GUARD:
		return "sentinel-guard"
	return _identity(definition)

static func model_label(definition: String, models: int, model_index: int) -> String:
	var r := role(definition, models, model_index)
	if r.is_empty():
		return ""
	if r == "custodian-guard":
		return "Custodian Guard %d" % (model_index + 1)
	if r == "sentinel-guard":
		return "Sentinel Guard %d" % (model_index + 1)
	var rec := Profiles.profile(_identity(definition))
	var base := str(rec.get("name", "Model %d" % (model_index + 1)))
	return "%s %d" % [base, model_index + 1] if models > 1 else base

static func controls(definition: String) -> Array[Dictionary]:
	return controls_for_model(definition, 0, 0)

static func controls_for_model(definition: String, models: int, model_index: int) -> Array[Dictionary]:
	if models > 0 and role(definition, models, model_index).is_empty():
		var empty: Array[Dictionary] = []
		return empty
	if definition == SHIELD_CAPTAIN:
		return [{
			"field": SHIELD_CAPTAIN_LOADOUT_FIELD,
			"label": "Shield-Captain Armament",
			"choices": _choices(
				["pyrithite-spear-shield", "paragon-blade-shield", "castellan-axe", "guardian-spear"],
				[
					"Pyrithite spear + Praesidium shield (+25 pts)",
					"Eternity-pattern Paragon blade + Praesidium shield (+25 pts)",
					"Castellan axe (no shield)",
					"Guardian spear (no shield)",
				]
			),
		}]
	if definition == SHIELD_CAPTAIN_ALLARUS:
		return [{
			"field": ALLARUS_SC_WEAPON_FIELD,
			"label": "Guardian Spear Replacement",
			"choices": _choices(["guardian-spear", "castellan-axe"], ["Guardian spear", "Castellan axe"]),
		}]
	if definition == SHIELD_CAPTAIN_JETBIKE:
		return [{
			"field": JETBIKE_SC_RANGED_FIELD,
			"label": "Jetbike Ranged Weapon",
			"choices": _choices(["salvo-launcher", "hurricane-bolter"], ["Salvo launcher", "Hurricane bolter"]),
		}]
	if definition == CUSTODIAN_WARDENS:
		return [
			{"field": WARDENS_WEAPON_FIELD, "label": "Unit Weapon", "choices": _choices(["guardian-spear", "castellan-axe"], ["Guardian spears", "Castellan axes"])},
			{"field": WARDENS_VEXILLA_FIELD, "label": "Vexilla (1 model)", "choices": [{"id": false, "label": "Not equipped"}, {"id": true, "label": "1 Vexilla (+1 OC, ignore Ld modifiers)"}]},
		]
	if definition == ALLARUS_CUSTODIANS:
		return [
			{"field": ALLARUS_WEAPON_FIELD, "label": "Unit Weapon", "choices": _choices(["guardian-spear", "castellan-axe"], ["Guardian spears", "Castellan axes"])},
			{"field": ALLARUS_VEXILLA_FIELD, "label": "Vexilla (1 model)", "choices": [{"id": false, "label": "Not equipped"}, {"id": true, "label": "1 Vexilla (+1 OC, ignore Ld modifiers)"}]},
		]
	if definition == VERTUS_PRAETORS:
		return [{
			"field": VERTUS_RANGED_FIELD,
			"label": "Unit Ranged Weapon",
			"choices": _choices(["salvo-launcher", "hurricane-bolter"], ["Salvo launchers", "Hurricane bolters"]),
		}]
	if definition == ACHILLUS_DREADNOUGHT:
		return [{
			"field": ACHILLUS_SECONDARY_FIELD,
			"label": "Wrist-Mounted Weapons (x2)",
			"choices": _choices(
				["lastrum-storm-bolter", "adrathic-combi-destructor", "twin-infernus-incinerator"],
				["2 Lastrum storm bolters", "2 Adrathic combi-destructors", "2 Twin infernus incinerators"]
			),
		}]
	if definition == CALADIUS_GRAV_TANK:
		return [{
			"field": CALADIUS_SECONDARY_FIELD,
			"label": "Secondary Weapon",
			"choices": _choices(["twin-lastrum-bolt-cannon", "twin-neutronium-cascade-projectors"], ["Twin Lastrum bolt cannon", "Twin Neutronium cascade projectors"]),
		}]
	if definition == CORONUS_GRAV_CARRIER:
		return [{
			"field": CORONUS_SECONDARY_FIELD,
			"label": "Secondary Weapon",
			"choices": _choices(["twin-lastrum-bolt-cannon", "twin-neutronium-cascade-projectors"], ["Twin Lastrum bolt cannon", "Twin Neutronium cascade projectors"]),
		}]
	if definition == TELEMON_DREADNOUGHT:
		return [{
			"field": TELEMON_ARM_FIELD,
			"label": "Arm Configuration",
			"choices": _choices(
				["dual-caestus-fists", "adrathic-desolator", "arachnus-storm-cannon", "iliastus-accelerator-culverin"],
				[
					"Dual Caestus fists + 2 Twin Neutronium cascade projectors",
					"Adrathic desolator + Caestus fist + Twin Neutronium cascade projector",
					"Arachnus storm cannon + Caestus fist + Twin Neutronium cascade projector",
					"Iliastus accelerator culverin + Caestus fist + Twin Neutronium cascade projector",
				]
			),
		}]
	if definition == PALLAS_GRAV_ATTACK:
		return [{
			"field": PALLAS_RANGED_FIELD,
			"label": "Main Weapon",
			"choices": _choices(["twin-arachnus-blaze-cannon", "twin-iliastus-accelerator-fusil"], ["Twin Arachnus blaze cannon", "Twin Iliastus accelerator fusil"]),
		}]
	if definition == KNIGHT_CENTURA:
		return [{
			"field": KNIGHT_CENTURA_LOADOUT_FIELD,
			"label": "Knight-Centura Weapon",
			"choices": _choices(
				["executioner-greatblade", "master-crafted-boltgun", "master-crafted-flamer"],
				["Executioner greatblade", "Master-crafted boltgun + Gun stock", "Master-crafted flamer + Gun stock"]
			),
		}]
	if definition == ANATHEMA_RHINO:
		return [{
			"field": RHINO_HK_FIELD,
			"label": "Hunter-killer missile",
			"choices": [{"id": false, "label": "Not equipped"}, {"id": true, "label": "Hunter-killer missile"}],
		}]
	if definition == CUSTODIAN_GUARD:
		return [{
			"field": GUARD_VEXILLA_FIELD,
			"label": "Vexilla (max 1/unit)",
			"choices": [{"id": false, "label": "Not equipped"}, {"id": true, "label": "Vexilla (+1 OC, ignore Ld modifiers)"}],
		}]
	if definition == SENTINEL_GUARD:
		return [{
			"field": SENTINEL_VEXILLA_FIELD,
			"label": "Vexilla (max 1/unit)",
			"choices": [{"id": false, "label": "Not equipped"}, {"id": true, "label": "Vexilla (+1 OC, ignore Ld modifiers)"}],
		}]
	if definition == GYRFALCON_JETBIKES:
		return [{
			"field": GYRFALCON_RANGED_FIELD,
			"label": "Unit Ranged Weapon",
			"choices": _choices(
				["lastrum-bolt-cannon", "adrathic-devastator", "arachnus-volley-cannon", "twin-corvae-las-pulser"],
				["Lastrum bolt cannons", "Adrathic devastators", "Arachnus volley cannons", "Twin Corvae las-pulsers"]
			),
		}]
	if definition == AQUILON_TALONS:
		return [{
			"field": AQUILON_TALONS_RANGED_FIELD,
			"label": "Unit Ranged Weapon",
			"choices": _choices(["lastrum-storm-bolter", "infernus-firepike"], ["Lastrum storm bolters", "Infernus firepikes"]),
		}]
	if definition == CALADIUS_ANNIHILATOR:
		return [{
			"field": CALADIUS_ANNIHILATOR_SECONDARY_FIELD,
			"label": "Secondary Weapon",
			"choices": _choices(["twin-lastrum-bolt-cannon", "twin-neutronium-cascade-projectors"], ["Twin Lastrum bolt cannon", "Twin Neutronium cascade projectors"]),
		}]
	var empty: Array[Dictionary] = []
	return empty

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
	var field := GUARD_VEXILLA_FIELD if definition == CUSTODIAN_GUARD else SENTINEL_VEXILLA_FIELD
	var vexillas := 0
	for index: int in range(models):
		if not valid_for_model(definition, loadout[index], models, index):
			return false
		var row: Dictionary = loadout[index]
		if bool(row.get(field, false)):
			vexillas += 1
	return vexillas <= 1

static func points(definition: String, loadout: Variant, models: int) -> int:
	if not supports(definition) or not valid_saved(definition, loadout, models):
		return 0
	if definition == SHIELD_CAPTAIN:
		var choice := str(loadout.get(SHIELD_CAPTAIN_LOADOUT_FIELD, "pyrithite-spear-shield"))
		if choice in ["pyrithite-spear-shield", "paragon-blade-shield"]:
			return int(Profiles.profile("shield-captain").get("wargear_costs", {}).get("praesidium-shield", 25))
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

	if definition == SHIELD_CAPTAIN:
		var choice := str(equipment[SHIELD_CAPTAIN_LOADOUT_FIELD])
		if choice == "pyrithite-spear-shield":
			ranged.append(_weapon(slug, "ranged", "pyrithite-spear"))
			melee.append(_weapon(slug, "melee", "pyrithite-spear"))
			unit.ac_praesidium_shield = true
		elif choice == "paragon-blade-shield":
			melee.append(_weapon(slug, "melee", "eternity-pattern-paragon-blade"))
			unit.ac_praesidium_shield = true
		else:
			ranged.append(_weapon(slug, "ranged", choice))
			melee.append(_weapon(slug, "melee", choice))
			unit.ac_praesidium_shield = false

	elif definition == SHIELD_CAPTAIN_ALLARUS:
		var w := str(equipment[ALLARUS_SC_WEAPON_FIELD])
		ranged.append(_weapon(slug, "ranged", "balistus-grenade-launcher"))
		ranged.append(_weapon(slug, "ranged", w))
		melee.append(_weapon(slug, "melee", w))

	elif definition == SHIELD_CAPTAIN_JETBIKE:
		ranged.append(_weapon(slug, "ranged", str(equipment[JETBIKE_SC_RANGED_FIELD])))
		melee.append(_weapon(slug, "melee", "interceptor-lance"))

	elif definition == CUSTODIAN_WARDENS:
		var w := str(equipment[WARDENS_WEAPON_FIELD])
		ranged.append(_weapon(slug, "ranged", w))
		melee.append(_weapon(slug, "melee", w))
		unit.ac_vexilla = bool(equipment[WARDENS_VEXILLA_FIELD]) and idx == 0

	elif definition == ALLARUS_CUSTODIANS:
		var w := str(equipment[ALLARUS_WEAPON_FIELD])
		ranged.append(_weapon(slug, "ranged", "balistus-grenade-launcher"))
		ranged.append(_weapon(slug, "ranged", w))
		melee.append(_weapon(slug, "melee", w))
		unit.ac_vexilla = bool(equipment[ALLARUS_VEXILLA_FIELD]) and idx == 0

	elif definition == VERTUS_PRAETORS:
		ranged.append(_weapon(slug, "ranged", str(equipment[VERTUS_RANGED_FIELD])))
		melee.append(_weapon(slug, "melee", "interceptor-lance"))

	elif definition == ACHILLUS_DREADNOUGHT:
		var sec := str(equipment[ACHILLUS_SECONDARY_FIELD])
		ranged.append(_weapon(slug, "ranged", "dreadspear"))
		ranged.append(_weapon(slug, "ranged", sec))
		ranged.append(_weapon_copy(slug, "ranged", sec, sec + "-2"))
		melee.append(_weapon(slug, "melee", "dreadspear"))

	elif definition == CALADIUS_GRAV_TANK:
		ranged.append(_weapon(slug, "ranged", "iliastus-accelerator-cannon"))
		ranged.append(_weapon(slug, "ranged", str(equipment[CALADIUS_SECONDARY_FIELD])))
		melee.append(_weapon(slug, "melee", "armoured-hull"))

	elif definition == CORONUS_GRAV_CARRIER:
		ranged.append(_weapon(slug, "ranged", "twin-arachnus-blaze-cannon"))
		ranged.append(_weapon(slug, "ranged", str(equipment[CORONUS_SECONDARY_FIELD])))
		melee.append(_weapon(slug, "melee", "armoured-hull"))

	elif definition == TELEMON_DREADNOUGHT:
		var arm := str(equipment[TELEMON_ARM_FIELD])
		ranged.append(_weapon(slug, "ranged", "spiculus-bolt-launcher"))
		ranged.append(_weapon(slug, "ranged", "twin-neutronium-cascade-projectors"))
		if arm == "dual-caestus-fists":
			ranged.append(_weapon_copy(slug, "ranged", "twin-neutronium-cascade-projectors", "twin-neutronium-cascade-projectors-2"))
			melee.append(_weapon(slug, "melee", "dual-caestus-fists"))
		else:
			ranged.append(_weapon(slug, "ranged", arm))
			melee.append(_weapon(slug, "melee", "caestus-fist"))

	elif definition == PALLAS_GRAV_ATTACK:
		ranged.append(_weapon(slug, "ranged", str(equipment[PALLAS_RANGED_FIELD])))
		melee.append(_weapon(slug, "melee", "armoured-hull"))

	elif definition == KNIGHT_CENTURA:
		var choice := str(equipment[KNIGHT_CENTURA_LOADOUT_FIELD])
		if choice == "executioner-greatblade":
			melee.append(_weapon(slug, "melee", "executioner-greatblade"))
		else:
			ranged.append(_weapon(slug, "ranged", choice))
			melee.append(_weapon(slug, "melee", "gun-stock"))

	elif definition == ANATHEMA_RHINO:
		ranged.append(_weapon(slug, "ranged", "storm-bolter"))
		if bool(equipment[RHINO_HK_FIELD]):
			ranged.append(_weapon(slug, "ranged", "hunter-killer-missile"))
		melee.append(_weapon(slug, "melee", "armoured-tracks"))

	elif definition == CUSTODIAN_GUARD:
		ranged.append(_weapon(slug, "ranged", "guardian-spear"))
		melee.append(_weapon(slug, "melee", "guardian-spear"))
		unit.ac_vexilla = bool(equipment[GUARD_VEXILLA_FIELD])

	elif definition == SENTINEL_GUARD:
		ranged.append(_weapon(slug, "ranged", "sentinel-blade"))
		melee.append(_weapon(slug, "melee", "sentinel-blade"))
		unit.ac_vexilla = bool(equipment[SENTINEL_VEXILLA_FIELD])

	elif definition == GYRFALCON_JETBIKES:
		ranged.append(_weapon(slug, "ranged", str(equipment[GYRFALCON_RANGED_FIELD])))
		melee.append(_weapon(slug, "melee", "solarite-power-lance"))

	elif definition == AQUILON_TALONS:
		ranged.append(_weapon(slug, "ranged", str(equipment[AQUILON_TALONS_RANGED_FIELD])))
		melee.append(_weapon(slug, "melee", "solarite-power-talon"))

	elif definition == CALADIUS_ANNIHILATOR:
		ranged.append(_weapon(slug, "ranged", "arachnus-blaze-carronade"))
		ranged.append(_weapon(slug, "ranged", str(equipment[CALADIUS_ANNIHILATOR_SECONDARY_FIELD])))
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
	unit.saved_model_equipment = equipment.duplicate(true)
	unit.adeptus_custodes_saved_equipment_locked = true
