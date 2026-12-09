extends RefCounted
## Persistent 11e saved equipment options for all 12 option-bearing Chaos Daemons datasheets.
## The 41 option-free Chaos Daemons datasheets keep fixed loadouts from CurrentChaosDaemons.

const Profiles = preload("res://scripts/edition_11/current_reference_chaos_daemons_profiles.gd")

const PREFIX := "40kdc:11e:chaos-daemons:"
const BLOODLETTERS := PREFIX + "bloodletters"
const BLOODCRUSHERS := PREFIX + "bloodcrushers"
const PLAGUEBEARERS := PREFIX + "plaguebearers"
const PLAGUE_DRONES := PREFIX + "plague-drones"
const DAEMONETTES := PREFIX + "chaos-daemons-daemonettes"
const SEEKERS := PREFIX + "chaos-daemons-seekers"
const PINK_HORRORS := PREFIX + "pink-horrors"
const LORD_OF_CHANGE := PREFIX + "lord-of-change"
const GREAT_UNCLEAN_ONE := PREFIX + "great-unclean-one"
const KEEPER_OF_SECRETS := PREFIX + "chaos-daemons-keeper-of-secrets"
const SOUL_GRINDER := PREFIX + "soul-grinder"
const BLOODTHIRSTER := PREFIX + "bloodthirster"

const BANNER_UNITS := [
	BLOODLETTERS,
	BLOODCRUSHERS,
	PLAGUEBEARERS,
	PLAGUE_DRONES,
	DAEMONETTES,
	SEEKERS,
	PINK_HORRORS,
]

const ALL_SUPPORTED := [
	BLOODLETTERS,
	BLOODCRUSHERS,
	PLAGUEBEARERS,
	PLAGUE_DRONES,
	DAEMONETTES,
	SEEKERS,
	PINK_HORRORS,
	LORD_OF_CHANGE,
	GREAT_UNCLEAN_ONE,
	KEEPER_OF_SECRETS,
	SOUL_GRINDER,
	BLOODTHIRSTER,
]

const ICON_INSTRUMENT_FIELD := "cd_banner_wargear"
const LOC_EXTRA_FIELD := "cd_lord_of_change_extra"
const GUO_OFFHAND_FIELD := "cd_guo_offhand"
const GUO_PRIMARY_FIELD := "cd_guo_primary"
const KOS_OFFHAND_FIELD := "cd_keeper_offhand"
const SG_MELEE_FIELD := "cd_soul_grinder_melee"
const BT_WEAPON_FIELD := "cd_bloodthirster_weapon"

static func supports(definition: String) -> bool:
	return definition in ALL_SUPPORTED

static func is_model_scoped(definition: String) -> bool:
	return definition in BANNER_UNITS

static func _identity(definition: String) -> String:
	return definition.substr(PREFIX.length()) if definition.begins_with(PREFIX) else definition

static func _choices(ids: Array[String], labels: Array[String]) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for index: int in range(ids.size()):
		result.append({"id": ids[index], "label": labels[index]})
	return result

static func _valid_models_for(definition: String, models: int) -> bool:
	var rec := Profiles.profile(_identity(definition))
	return models in rec.get("points_by_models", {}).keys()

static func defaults(definition: String) -> Dictionary:
	if definition in BANNER_UNITS:
		return {ICON_INSTRUMENT_FIELD: "none"}
	if definition == LORD_OF_CHANGE:
		return {LOC_EXTRA_FIELD: "none"}
	if definition == GREAT_UNCLEAN_ONE:
		return {GUO_PRIMARY_FIELD: "bilesword", GUO_OFFHAND_FIELD: "plague-flail"}
	if definition == KEEPER_OF_SECRETS:
		return {KOS_OFFHAND_FIELD: "shining-aegis"}
	if definition == SOUL_GRINDER:
		return {SG_MELEE_FIELD: "warpsword"}
	if definition == BLOODTHIRSTER:
		return {BT_WEAPON_FIELD: "great-axe-of-khorne"}
	return {}

static func defaults_for_model(definition: String, models: int, model_index: int) -> Dictionary:
	if models > 0 and role(definition, models, model_index).is_empty():
		return {}
	return defaults(definition)

static func role(definition: String, models: int, model_index: int) -> String:
	if not supports(definition) or not _valid_models_for(definition, models) or model_index < 0 or model_index >= models:
		return ""
	return _identity(definition)

static func model_label(definition: String, models: int, model_index: int) -> String:
	if role(definition, models, model_index).is_empty():
		return ""
	var rec := Profiles.profile(_identity(definition))
	var base := str(rec.get("name", "Daemon"))
	return "%s %d" % [base, model_index + 1] if models > 1 else base

static func controls(definition: String) -> Array[Dictionary]:
	return controls_for_model(definition, 0, 0)

static func controls_for_model(definition: String, models: int, model_index: int) -> Array[Dictionary]:
	if models > 0 and role(definition, models, model_index).is_empty():
		var empty: Array[Dictionary] = []
		return empty
	if definition in BANNER_UNITS:
		return [{
			"field": ICON_INSTRUMENT_FIELD,
			"label": "Daemonic Wargear",
			"choices": _choices(["none", "daemonic-icon", "instrument-of-chaos"], ["Standard", "Daemonic icon", "Instrument of Chaos"]),
		}]
	if definition == LORD_OF_CHANGE:
		return [{
			"field": LOC_EXTRA_FIELD,
			"label": "Additional Armament",
			"choices": _choices(["none", "rod-of-sorcery", "baleful-sword"], ["Staff of Tzeentch only", "Rod of sorcery", "Baleful sword"]),
		}]
	if definition == GREAT_UNCLEAN_ONE:
		return [
			{"field": GUO_PRIMARY_FIELD, "label": "Primary Armament", "choices": _choices(["bilesword", "doomsday-bell"], ["Bilesword", "Doomsday bell"])},
			{"field": GUO_OFFHAND_FIELD, "label": "Off-hand Armament", "choices": _choices(["plague-flail", "bileblade"], ["Plague flail", "Bileblade"])},
		]
	if definition == KEEPER_OF_SECRETS:
		return [{
			"field": KOS_OFFHAND_FIELD,
			"label": "Left Arm Wargear",
			"choices": _choices(["shining-aegis", "living-whip", "ritual-knife"], ["Shining aegis (5+ Feel No Pain)", "Living whip", "Ritual knife"]),
		}]
	if definition == SOUL_GRINDER:
		return [{
			"field": SG_MELEE_FIELD,
			"label": "Melee Limb",
			"choices": _choices(["warpsword", "warpclaw"], ["Warpsword", "Warpclaw"]),
		}]
	if definition == BLOODTHIRSTER:
		return [{
			"field": BT_WEAPON_FIELD,
			"label": "Weapon Loadout",
			"choices": _choices(["great-axe-of-khorne", "axe-and-bloodflail", "axe-and-lash"], ["Great axe of Khorne", "Axe of Khorne + Bloodflail", "Axe of Khorne + Lash of Khorne"]),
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
	var icons := 0
	var instruments := 0
	for index: int in range(models):
		if not valid_for_model(definition, loadout[index], models, index):
			return false
		var w := str(loadout[index].get(ICON_INSTRUMENT_FIELD, "none"))
		if w == "daemonic-icon": icons += 1
		elif w == "instrument-of-chaos": instruments += 1
	return icons <= 1 and instruments <= 1

static func points(_definition: String, _loadout: Variant, _models: int) -> int:
	return 0

static func _weapon(slug: String, kind: String, weapon_id: String) -> Dictionary:
	return Profiles.additional_weapon(slug, kind, weapon_id)

static func prepare(unit: Dictionary, definition: String, equipment: Dictionary, models: int, model_index: int) -> void:
	var idx := 0 if model_index < 0 and not is_model_scoped(definition) else model_index
	if not valid_for_model(definition, equipment, models, idx):
		return
	var slug := _identity(definition)
	var source := Profiles.profile(slug)
	var ranged: Array[Dictionary] = []
	var melee: Array[Dictionary] = []

	if definition in BANNER_UNITS:
		for wr: Dictionary in source.get("ranged", []):
			ranged.append(wr.duplicate(true))
		for wm: Dictionary in source.get("melee", []):
			melee.append(wm.duplicate(true))
		var wargear := str(equipment[ICON_INSTRUMENT_FIELD])
		unit.cd_has_icon = wargear == "daemonic-icon"
		unit.cd_has_instrument = wargear == "instrument-of-chaos"

	elif definition == LORD_OF_CHANGE:
		ranged.append(_weapon(slug, "ranged", "bolt-of-change"))
		var extra := str(equipment[LOC_EXTRA_FIELD])
		if extra == "rod-of-sorcery":
			ranged.append(_weapon(slug, "ranged", "rod-of-sorcery"))
		elif extra == "baleful-sword":
			melee.append(_weapon(slug, "melee", "baleful-sword"))
		melee.append(_weapon(slug, "melee", "staff-of-tzeentch"))

	elif definition == GREAT_UNCLEAN_ONE:
		ranged.append(_weapon(slug, "ranged", "putrid-vomit"))
		if str(equipment[GUO_OFFHAND_FIELD]) == "plague-flail":
			ranged.append(_weapon(slug, "ranged", "plague-flail"))
		else:
			melee.append(_weapon(slug, "melee", "bileblade"))
		melee.append(_weapon(slug, "melee", str(equipment[GUO_PRIMARY_FIELD])))

	elif definition == KEEPER_OF_SECRETS:
		ranged.append(_weapon(slug, "ranged", "phantasmagoria"))
		var off := str(equipment[KOS_OFFHAND_FIELD])
		if off == "living-whip":
			ranged.append(_weapon(slug, "ranged", "living-whip"))
		elif off == "ritual-knife":
			melee.append(_weapon(slug, "melee", "ritual-knife"))
		melee.append(_weapon(slug, "melee", "snapping-claws"))
		melee.append(_weapon(slug, "melee", "witstealer-sword"))
		unit.cd_shining_aegis = off == "shining-aegis"

	elif definition == SOUL_GRINDER:
		for wr: Dictionary in source.get("ranged", []):
			ranged.append(wr.duplicate(true))
		melee.append(_weapon(slug, "melee", "iron-claw"))
		melee.append(_weapon(slug, "melee", str(equipment[SG_MELEE_FIELD])))

	elif definition == BLOODTHIRSTER:
		ranged.append(_weapon(slug, "ranged", "hellfire-breath"))
		var bt := str(equipment[BT_WEAPON_FIELD])
		if bt == "axe-and-bloodflail":
			ranged.append(_weapon(slug, "ranged", "bloodflail"))
			melee.append(_weapon(slug, "melee", "axe-of-khorne"))
		elif bt == "axe-and-lash":
			ranged.append(_weapon(slug, "ranged", "lash-of-khorne"))
			melee.append(_weapon(slug, "melee", "axe-of-khorne"))
		else:
			melee.append(_weapon(slug, "melee", "great-axe-of-khorne"))

	if melee.has({}):
		return
	unit.ranged_weapons = ranged
	unit.melee_weapons = melee
	unit.max_wounds = int(source.stats.wounds)
	unit.wounds = unit.max_wounds
	unit.defense = {
		"toughness": int(source.stats.toughness),
		"save_target": int(source.stats.save_target),
		"invulnerable_target": int(source.stats.get("invulnerable_target", 0)),
	}
	for field: String in equipment:
		unit[field] = equipment[field]
	unit.saved_model_equipment = equipment.duplicate(true)
	unit.chaos_daemons_saved_equipment_locked = true
