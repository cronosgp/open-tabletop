extends RefCounted
## Persistent, source-bounded model equipment for Imperial Knights App v1.2 profiles (10 option-bearing sheets).
const Profiles = preload("res://scripts/edition_11/current_reference_imperial_knights_profiles.gd")

const KNIGHT_PALADIN := "40kdc:11e:imperial-knights:knight-paladin"
const KNIGHT_ERRANT := "40kdc:11e:imperial-knights:knight-errant"
const KNIGHT_WARDEN := "40kdc:11e:imperial-knights:knight-warden"
const KNIGHT_GALLANT := "40kdc:11e:imperial-knights:knight-gallant"
const KNIGHT_CRUSADER := "40kdc:11e:imperial-knights:knight-crusader"
const ARMIGER_HELVERIN := "40kdc:11e:imperial-knights:armiger-helverin"
const ARMIGER_WARGLAIVE := "40kdc:11e:imperial-knights:armiger-warglaive"
const KNIGHT_PRECEPTOR := "40kdc:11e:imperial-knights:knight-preceptor"
const KNIGHT_CASTELLAN := "40kdc:11e:imperial-knights:knight-castellan"
const KNIGHT_VALIANT := "40kdc:11e:imperial-knights:knight-valiant"

const PALADIN_PINTLE_FIELD := "ik_paladin_pintle"
const PALADIN_MELEE_FIELD := "ik_paladin_melee"
const PALADIN_CARAPACE_FIELD := "ik_paladin_carapace"
const ERRANT_PINTLE_FIELD := "ik_errant_pintle"
const ERRANT_MELEE_FIELD := "ik_errant_melee"
const ERRANT_CARAPACE_FIELD := "ik_errant_carapace"
const WARDEN_PINTLE_FIELD := "ik_warden_pintle"
const WARDEN_MELEE_FIELD := "ik_warden_melee"
const WARDEN_CARAPACE_FIELD := "ik_warden_carapace"
const GALLANT_PINTLE_FIELD := "ik_gallant_pintle"
const GALLANT_CARAPACE_FIELD := "ik_gallant_carapace"
const CRUSADER_PINTLE_FIELD := "ik_crusader_pintle"
const CRUSADER_PRIMARY_FIELD := "ik_crusader_primary"
const CRUSADER_CARAPACE_FIELD := "ik_crusader_carapace"
const HELVERIN_PINTLE_FIELD := "ik_helverin_pintle"
const WARGLAIVE_PINTLE_FIELD := "ik_warglaive_pintle"
const PRECEPTOR_SECONDARY_FIELD := "ik_preceptor_secondary"
const PRECEPTOR_MELEE_FIELD := "ik_preceptor_melee"
const PRECEPTOR_CARAPACE_FIELD := "ik_preceptor_carapace"
const CASTELLAN_CARAPACE_FIELD := "ik_castellan_carapace"
const VALIANT_CARAPACE_FIELD := "ik_valiant_carapace"

static func supports(definition: String) -> bool:
	return definition in [
		KNIGHT_PALADIN, KNIGHT_ERRANT, KNIGHT_WARDEN, KNIGHT_GALLANT, KNIGHT_CRUSADER,
		ARMIGER_HELVERIN, ARMIGER_WARGLAIVE, KNIGHT_PRECEPTOR, KNIGHT_CASTELLAN, KNIGHT_VALIANT,
	]

static func is_model_scoped(_definition: String) -> bool:
	return false

static func _identity(definition: String) -> String:
	return definition.get_slice(":", 3)

static func _size_supported(definition: String, models: int) -> bool:
	return supports(definition) and models == 1

static func _carapace_choices() -> Array:
	return [
		{"id": "none", "label": "None"},
		{"id": "ironstorm-missile-pod", "label": "Ironstorm Missile Pod"},
		{"id": "stormspear-rocket-pod", "label": "Stormspear Rocket Pod"},
		{"id": "twin-icarus-autocannon", "label": "Twin Icarus Autocannon"},
	]

static func _pintle_melta_default_choices() -> Array:
	return [
		{"id": "meltagun", "label": "Meltagun"},
		{"id": "questoris-heavy-stubber", "label": "Questoris Heavy Stubber"},
	]

static func _pintle_stubber_default_choices() -> Array:
	return [
		{"id": "questoris-heavy-stubber", "label": "Questoris Heavy Stubber"},
		{"id": "meltagun", "label": "Meltagun"},
	]

static func _questoris_melee_choices() -> Array:
	return [
		{"id": "reaper-chainsword", "label": "Reaper Chainsword"},
		{"id": "thunderstrike-gauntlet", "label": "Thunderstrike Gauntlet"},
	]

static func _dominus_carapace_choices() -> Array:
	return [
		{"id": "two-shieldbreaker", "label": "2 Shieldbreaker Missile Launchers + 1 Twin Siegebreaker Cannon"},
		{"id": "two-siegebreaker", "label": "1 Shieldbreaker Missile Launcher + 2 Twin Siegebreaker Cannons"},
	]

static func defaults(definition: String) -> Dictionary:
	if definition == KNIGHT_PALADIN:
		return {PALADIN_PINTLE_FIELD: "meltagun", PALADIN_MELEE_FIELD: "reaper-chainsword", PALADIN_CARAPACE_FIELD: "none"}
	if definition == KNIGHT_ERRANT:
		return {ERRANT_PINTLE_FIELD: "meltagun", ERRANT_MELEE_FIELD: "reaper-chainsword", ERRANT_CARAPACE_FIELD: "none"}
	if definition == KNIGHT_WARDEN:
		return {WARDEN_PINTLE_FIELD: "meltagun", WARDEN_MELEE_FIELD: "reaper-chainsword", WARDEN_CARAPACE_FIELD: "none"}
	if definition == KNIGHT_GALLANT:
		return {GALLANT_PINTLE_FIELD: "meltagun", GALLANT_CARAPACE_FIELD: "none"}
	if definition == KNIGHT_CRUSADER:
		return {CRUSADER_PINTLE_FIELD: "meltagun", CRUSADER_PRIMARY_FIELD: "thermal-cannon", CRUSADER_CARAPACE_FIELD: "none"}
	if definition == ARMIGER_HELVERIN:
		return {HELVERIN_PINTLE_FIELD: "questoris-heavy-stubber"}
	if definition == ARMIGER_WARGLAIVE:
		return {WARGLAIVE_PINTLE_FIELD: "questoris-heavy-stubber"}
	if definition == KNIGHT_PRECEPTOR:
		return {PRECEPTOR_SECONDARY_FIELD: "questoris-multi-laser", PRECEPTOR_MELEE_FIELD: "reaper-chainsword", PRECEPTOR_CARAPACE_FIELD: "none"}
	if definition == KNIGHT_CASTELLAN:
		return {CASTELLAN_CARAPACE_FIELD: "two-shieldbreaker"}
	if definition == KNIGHT_VALIANT:
		return {VALIANT_CARAPACE_FIELD: "two-shieldbreaker"}
	return {}

static func defaults_for_model(definition: String, _models: int, _model_index: int) -> Dictionary:
	return defaults(definition)

static func role(definition: String, models: int, model_index: int) -> String:
	return "model" if _size_supported(definition, models) and model_index == 0 else ""

static func model_label(definition: String, models: int, model_index: int) -> String:
	if role(definition, models, model_index).is_empty():
		return ""
	var sheet: Dictionary = Profiles.SOURCE_SHEETS.get(_identity(definition), {})
	return str(sheet.get("name", _identity(definition)))

static func controls(definition: String) -> Array[Dictionary]:
	if definition == KNIGHT_PALADIN:
		return [
			{"field": PALADIN_PINTLE_FIELD, "label": "Hull Weapon", "choices": _pintle_melta_default_choices()},
			{"field": PALADIN_MELEE_FIELD, "label": "Melee Weapon", "choices": _questoris_melee_choices()},
			{"field": PALADIN_CARAPACE_FIELD, "label": "Optional Carapace", "choices": _carapace_choices()},
		]
	if definition == KNIGHT_ERRANT:
		return [
			{"field": ERRANT_PINTLE_FIELD, "label": "Hull Weapon", "choices": _pintle_melta_default_choices()},
			{"field": ERRANT_MELEE_FIELD, "label": "Melee Weapon", "choices": _questoris_melee_choices()},
			{"field": ERRANT_CARAPACE_FIELD, "label": "Optional Carapace", "choices": _carapace_choices()},
		]
	if definition == KNIGHT_WARDEN:
		return [
			{"field": WARDEN_PINTLE_FIELD, "label": "Hull Weapon", "choices": _pintle_melta_default_choices()},
			{"field": WARDEN_MELEE_FIELD, "label": "Melee Weapon", "choices": _questoris_melee_choices()},
			{"field": WARDEN_CARAPACE_FIELD, "label": "Optional Carapace", "choices": _carapace_choices()},
		]
	if definition == KNIGHT_GALLANT:
		return [
			{"field": GALLANT_PINTLE_FIELD, "label": "Hull Weapon", "choices": _pintle_melta_default_choices()},
			{"field": GALLANT_CARAPACE_FIELD, "label": "Optional Carapace", "choices": _carapace_choices()},
		]
	if definition == KNIGHT_CRUSADER:
		return [
			{"field": CRUSADER_PINTLE_FIELD, "label": "Hull Weapon", "choices": _pintle_melta_default_choices()},
			{"field": CRUSADER_PRIMARY_FIELD, "label": "Main Gun", "choices": [
				{"id": "thermal-cannon", "label": "Thermal Cannon"},
				{"id": "rapid-fire-battle-cannon-stubber", "label": "Rapid-fire Battle Cannon + Questoris Heavy Stubber (+15 pts)"},
			]},
			{"field": CRUSADER_CARAPACE_FIELD, "label": "Optional Carapace", "choices": _carapace_choices()},
		]
	if definition == ARMIGER_HELVERIN:
		return [{"field": HELVERIN_PINTLE_FIELD, "label": "Carapace Weapon", "choices": _pintle_stubber_default_choices()}]
	if definition == ARMIGER_WARGLAIVE:
		return [{"field": WARGLAIVE_PINTLE_FIELD, "label": "Carapace Weapon", "choices": _pintle_stubber_default_choices()}]
	if definition == KNIGHT_PRECEPTOR:
		return [
			{"field": PRECEPTOR_SECONDARY_FIELD, "label": "Secondary Weapon", "choices": [
				{"id": "questoris-multi-laser", "label": "Questoris Multi-laser"},
				{"id": "meltagun", "label": "Meltagun"},
				{"id": "questoris-heavy-stubber", "label": "Questoris Heavy Stubber"},
			]},
			{"field": PRECEPTOR_MELEE_FIELD, "label": "Melee Weapon", "choices": _questoris_melee_choices()},
			{"field": PRECEPTOR_CARAPACE_FIELD, "label": "Optional Carapace", "choices": _carapace_choices()},
		]
	if definition == KNIGHT_CASTELLAN:
		return [{"field": CASTELLAN_CARAPACE_FIELD, "label": "Carapace Pair", "choices": _dominus_carapace_choices()}]
	if definition == KNIGHT_VALIANT:
		return [{"field": VALIANT_CARAPACE_FIELD, "label": "Carapace Pair", "choices": _dominus_carapace_choices()}]
	var empty: Array[Dictionary] = []
	return empty

static func controls_for_model(definition: String, models: int, model_index: int) -> Array[Dictionary]:
	if role(definition, models, model_index).is_empty():
		var empty: Array[Dictionary] = []
		return empty
	return controls(definition)

static func valid(definition: String, equipment: Variant, models: int) -> bool:
	if not _size_supported(definition, models) or not equipment is Dictionary:
		return false
	var equip: Dictionary = equipment
	var descriptors := controls(definition)
	if equip.size() != descriptors.size():
		return false
	for descriptor: Dictionary in descriptors:
		var field := str(descriptor.field)
		if not equip.has(field) or not equip[field] is String:
			return false
		var allowed: Array[String] = []
		for choice_raw: Variant in descriptor.get("choices", []):
			if choice_raw is Dictionary:
				allowed.append(str(choice_raw.get("id", "")))
		if str(equip[field]) not in allowed:
			return false
	return true

static func valid_for_model(definition: String, equipment: Variant, models: int, model_index: int) -> bool:
	return not role(definition, models, model_index).is_empty() and valid(definition, equipment, models)

static func valid_saved(definition: String, loadout: Variant, models: int) -> bool:
	return valid(definition, loadout, models)

static func wargear_cost(definition: String, equipment: Dictionary) -> int:
	if definition != KNIGHT_CRUSADER:
		return 0
	if str(equipment.get(CRUSADER_PRIMARY_FIELD, "")) == "rapid-fire-battle-cannon-stubber":
		var costs: Dictionary = Profiles.profile("knight-crusader").get("wargear_costs", {})
		return int(costs.get("rapid-fire-battle-cannon", 15))
	return 0

static func points(definition: String, loadout: Variant, models: int) -> int:
	if not valid_saved(definition, loadout, models) or not loadout is Dictionary:
		return 0
	var equip: Dictionary = loadout
	return wargear_cost(definition, equip)

static func _weapon(source: Dictionary, group: String, weapon_id: String) -> Dictionary:
	for w: Variant in source.get(group, []):
		if w is Dictionary and str(w.get("id", "")) == weapon_id:
			return w.duplicate(true)
	var extra_raw: Variant = source.get("additional_weapon_profiles", {}).get(group, [])
	if extra_raw is Array:
		for w: Variant in extra_raw:
			if w is Dictionary and str(w.get("id", "")) == weapon_id:
				return w.duplicate(true)
	return {}

static func prepare(unit: Dictionary, definition: String, equipment: Dictionary, models: int, model_index: int) -> void:
	if not valid_for_model(definition, equipment, models, model_index):
		return
	var source := Profiles.profile(_identity(definition))
	if source.is_empty():
		return
	var ranged: Array = []
	var melee: Array = []
	if definition == KNIGHT_PALADIN:
		ranged.append(_weapon(source, "ranged", "rapid-fire-battle-cannon"))
		ranged.append(_weapon(source, "ranged", "questoris-heavy-stubber"))
		ranged.append(_weapon(source, "ranged", str(equipment[PALADIN_PINTLE_FIELD])))
		var carapace := str(equipment[PALADIN_CARAPACE_FIELD])
		if carapace != "none":
			ranged.append(_weapon(source, "ranged", carapace))
		melee.append(_weapon(source, "melee", str(equipment[PALADIN_MELEE_FIELD])))
	elif definition == KNIGHT_ERRANT:
		ranged.append(_weapon(source, "ranged", "thermal-cannon"))
		ranged.append(_weapon(source, "ranged", str(equipment[ERRANT_PINTLE_FIELD])))
		var carapace := str(equipment[ERRANT_CARAPACE_FIELD])
		if carapace != "none":
			ranged.append(_weapon(source, "ranged", carapace))
		melee.append(_weapon(source, "melee", str(equipment[ERRANT_MELEE_FIELD])))
	elif definition == KNIGHT_WARDEN:
		ranged.append(_weapon(source, "ranged", "avenger-gatling-cannon"))
		ranged.append(_weapon(source, "ranged", "heavy-flamer"))
		ranged.append(_weapon(source, "ranged", str(equipment[WARDEN_PINTLE_FIELD])))
		var carapace := str(equipment[WARDEN_CARAPACE_FIELD])
		if carapace != "none":
			ranged.append(_weapon(source, "ranged", carapace))
		melee.append(_weapon(source, "melee", str(equipment[WARDEN_MELEE_FIELD])))
	elif definition == KNIGHT_GALLANT:
		ranged.append(_weapon(source, "ranged", str(equipment[GALLANT_PINTLE_FIELD])))
		var carapace := str(equipment[GALLANT_CARAPACE_FIELD])
		if carapace != "none":
			ranged.append(_weapon(source, "ranged", carapace))
		melee.append(_weapon(source, "melee", "thunderstrike-gauntlet"))
		melee.append(_weapon(source, "melee", "reaper-chainsword"))
	elif definition == KNIGHT_CRUSADER:
		ranged.append(_weapon(source, "ranged", "avenger-gatling-cannon"))
		ranged.append(_weapon(source, "ranged", "heavy-flamer"))
		ranged.append(_weapon(source, "ranged", str(equipment[CRUSADER_PINTLE_FIELD])))
		if str(equipment[CRUSADER_PRIMARY_FIELD]) == "rapid-fire-battle-cannon-stubber":
			ranged.append(_weapon(source, "ranged", "rapid-fire-battle-cannon"))
			ranged.append(_weapon(source, "ranged", "questoris-heavy-stubber"))
		else:
			ranged.append(_weapon(source, "ranged", "thermal-cannon"))
		var carapace := str(equipment[CRUSADER_CARAPACE_FIELD])
		if carapace != "none":
			ranged.append(_weapon(source, "ranged", carapace))
		melee.append(_weapon(source, "melee", "titanic-feet"))
	elif definition == ARMIGER_HELVERIN:
		ranged.append(_weapon(source, "ranged", "armiger-autocannon"))
		ranged.append(_weapon(source, "ranged", "armiger-autocannon"))
		ranged.append(_weapon(source, "ranged", str(equipment[HELVERIN_PINTLE_FIELD])))
		melee.append(_weapon(source, "melee", "armoured-feet"))
	elif definition == ARMIGER_WARGLAIVE:
		ranged.append(_weapon(source, "ranged", "thermal-spear"))
		ranged.append(_weapon(source, "ranged", str(equipment[WARGLAIVE_PINTLE_FIELD])))
		melee.append(_weapon(source, "melee", "reaper-chain-cleaver"))
	elif definition == KNIGHT_PRECEPTOR:
		ranged.append(_weapon(source, "ranged", "las-impulsor"))
		ranged.append(_weapon(source, "ranged", str(equipment[PRECEPTOR_SECONDARY_FIELD])))
		var carapace := str(equipment[PRECEPTOR_CARAPACE_FIELD])
		if carapace != "none":
			ranged.append(_weapon(source, "ranged", carapace))
		melee.append(_weapon(source, "melee", str(equipment[PRECEPTOR_MELEE_FIELD])))
	elif definition == KNIGHT_CASTELLAN:
		ranged.append(_weapon(source, "ranged", "plasma-decimator"))
		ranged.append(_weapon(source, "ranged", "volcano-lance"))
		ranged.append(_weapon(source, "ranged", "twin-meltagun"))
		ranged.append(_weapon(source, "ranged", "twin-meltagun"))
		if str(equipment[CASTELLAN_CARAPACE_FIELD]) == "two-siegebreaker":
			ranged.append(_weapon(source, "ranged", "shieldbreaker-missile-launcher"))
			ranged.append(_weapon(source, "ranged", "twin-siegebreaker-cannon"))
			ranged.append(_weapon(source, "ranged", "twin-siegebreaker-cannon"))
		else:
			ranged.append(_weapon(source, "ranged", "shieldbreaker-missile-launcher"))
			ranged.append(_weapon(source, "ranged", "shieldbreaker-missile-launcher"))
			ranged.append(_weapon(source, "ranged", "twin-siegebreaker-cannon"))
		melee.append(_weapon(source, "melee", "titanic-feet"))
	elif definition == KNIGHT_VALIANT:
		ranged.append(_weapon(source, "ranged", "conflagration-cannon"))
		ranged.append(_weapon(source, "ranged", "thundercoil-harpoon"))
		ranged.append(_weapon(source, "ranged", "twin-meltagun"))
		ranged.append(_weapon(source, "ranged", "twin-meltagun"))
		if str(equipment[VALIANT_CARAPACE_FIELD]) == "two-siegebreaker":
			ranged.append(_weapon(source, "ranged", "shieldbreaker-missile-launcher"))
			ranged.append(_weapon(source, "ranged", "twin-siegebreaker-cannon"))
			ranged.append(_weapon(source, "ranged", "twin-siegebreaker-cannon"))
		else:
			ranged.append(_weapon(source, "ranged", "shieldbreaker-missile-launcher"))
			ranged.append(_weapon(source, "ranged", "shieldbreaker-missile-launcher"))
			ranged.append(_weapon(source, "ranged", "twin-siegebreaker-cannon"))
		melee.append(_weapon(source, "melee", "titanic-feet"))
	unit.ranged_weapons = ranged
	unit.melee_weapons = melee
	unit.saved_model_equipment = equipment.duplicate(true)
	unit.imperial_knights_saved_equipment_locked = true
