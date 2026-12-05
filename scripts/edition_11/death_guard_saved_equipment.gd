extends RefCounted
## Persistent 11e saved equipment options for all 14 option-bearing Death Guard datasheets.

const Profiles = preload("res://scripts/edition_11/current_reference_death_guard_profiles.gd")

const PREFIX := "40kdc:11e:death-guard:"
const PLAGUE_MARINES := PREFIX + "plague-marines"
const HELBRUTE := PREFIX + "death-guard-helbrute"
const RHINO := PREFIX + "death-guard-chaos-rhino"
const LAND_RAIDER := PREFIX + "death-guard-chaos-land-raider"
const PREDATOR_ANNIHILATOR := PREFIX + "death-guard-chaos-predator-annihilator"
const FOETID_BLOAT_DRONE := PREFIX + "foetid-bloat-drone"
const DEATHSHROUD_TERMINATORS := PREFIX + "deathshroud-terminators"
const BLIGHTLORD_TERMINATORS := PREFIX + "blightlord-terminators"
const PLAGUEBURST_CRAWLER := PREFIX + "plagueburst-crawler"
const PREDATOR_DESTRUCTOR := PREFIX + "death-guard-chaos-predator-destructor"
const GREAT_UNCLEAN_ONE := PREFIX + "death-guard-great-unclean-one"
const PLAGUEBEARERS := PREFIX + "death-guard-plaguebearers"
const PLAGUE_DRONES := PREFIX + "death-guard-plague-drones"
const DEFILER := PREFIX + "death-guard-defiler"

const ALL_SUPPORTED := [
	PLAGUE_MARINES, HELBRUTE, RHINO, LAND_RAIDER, PREDATOR_ANNIHILATOR,
	FOETID_BLOAT_DRONE, DEATHSHROUD_TERMINATORS, BLIGHTLORD_TERMINATORS,
	PLAGUEBURST_CRAWLER, PREDATOR_DESTRUCTOR, GREAT_UNCLEAN_ONE,
	PLAGUEBEARERS, PLAGUE_DRONES, DEFILER,
]

const MODEL_SCOPED := [
	PLAGUE_MARINES, DEATHSHROUD_TERMINATORS, BLIGHTLORD_TERMINATORS, PLAGUEBEARERS, PLAGUE_DRONES,
]

const F_LOADOUT := "dg_loadout"
const F_PRIMARY := "dg_primary"
const F_SECONDARY := "dg_secondary"
const F_TERTIARY := "dg_tertiary"
const F_EXTRA := "dg_extra"
const F_HAVOC := "dg_havoc_launcher"

static func supports(definition: String) -> bool:
	return definition in ALL_SUPPORTED

static func is_model_scoped(definition: String) -> bool:
	return definition in MODEL_SCOPED

static func _identity(definition: String) -> String:
	return definition.substr(PREFIX.length()) if definition.begins_with(PREFIX) else definition

static func _choices(ids: Array[String], labels: Array[String]) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for index: int in range(ids.size()):
		result.append({"id": ids[index], "label": labels[index]})
	return result

static func _valid_models_for(definition: String, models: int) -> bool:
	return models in Profiles.profile(_identity(definition)).get("points_by_models", {}).keys()

static func defaults(definition: String) -> Dictionary:
	if definition in [PLAGUE_MARINES, DEATHSHROUD_TERMINATORS, BLIGHTLORD_TERMINATORS, PLAGUEBEARERS, PLAGUE_DRONES]:
		return {F_LOADOUT: "standard"}
	if definition == HELBRUTE:
		return {F_PRIMARY: "multi-melta", F_SECONDARY: "helbrute-fist", F_EXTRA: "combi-bolter"}
	if definition in [RHINO, LAND_RAIDER]:
		return {F_EXTRA: "none", F_HAVOC: false}
	if definition in [PREDATOR_ANNIHILATOR, PREDATOR_DESTRUCTOR]:
		return {F_SECONDARY: "heavy-bolter", F_EXTRA: "none", F_HAVOC: false}
	if definition == FOETID_BLOAT_DRONE:
		return {F_PRIMARY: "fleshmower"}
	if definition == PLAGUEBURST_CRAWLER:
		return {F_PRIMARY: "entropy-cannon", F_SECONDARY: "heavy-slugger"}
	if definition == GREAT_UNCLEAN_ONE:
		return {F_PRIMARY: "bilesword", F_SECONDARY: "plague-flail"}
	if definition == DEFILER:
		return {F_PRIMARY: "hades-battle-cannon", F_SECONDARY: "excruciator-cannon", F_TERTIARY: "heavy-baleflamer", F_EXTRA: "heavy-missile-launcher"}
	return {}

static func defaults_for_model(definition: String, models: int, model_index: int) -> Dictionary:
	if models > 0 and role(definition, models, model_index).is_empty():
		return {}
	if definition == PLAGUE_MARINES and model_index == 0:
		return {F_LOADOUT: "champion-boltgun"}
	return defaults(definition)

static func role(definition: String, models: int, model_index: int) -> String:
	if not supports(definition) or not _valid_models_for(definition, models) or model_index < 0 or model_index >= models:
		return ""
	return "plague-champion" if definition == PLAGUE_MARINES and model_index == 0 else _identity(definition)

static func model_label(definition: String, models: int, model_index: int) -> String:
	if role(definition, models, model_index).is_empty():
		return ""
	var rec := Profiles.profile(_identity(definition))
	var base := str(rec.get("name", "Model"))
	return "%s %d" % [base, model_index + 1] if models > 1 else base

static func controls(definition: String) -> Array[Dictionary]:
	return controls_for_model(definition, 0, 0)

static func controls_for_model(definition: String, models: int, model_index: int) -> Array[Dictionary]:
	if models > 0 and role(definition, models, model_index).is_empty():
		var empty: Array[Dictionary] = []
		return empty
	if definition == PLAGUE_MARINES:
		if model_index == 0:
			return [{"field": F_LOADOUT, "label": "Plague Champion Armament", "choices": _choices(["champion-boltgun", "champion-plasma-fist", "champion-pistol-bubotic"], ["Boltgun + Plague knives", "Plasma gun + Power fist", "Plasma pistol + Bubotic weapons"])}]
		return [{"field": F_LOADOUT, "label": "Plague Marine Armament", "choices": _choices(["standard", "blight-launcher", "plague-spewer", "meltagun", "plague-belcher", "plasma-gun", "bubotic-weapons", "heavy-plague-weapon", "icon-of-despair"], ["Boltgun", "Blight launcher", "Plague spewer", "Meltagun", "Plague belcher", "Plasma gun", "Bubotic weapons", "Heavy plague weapon", "Boltgun + Icon of Despair"])}]
	if definition == HELBRUTE:
		return [
			{"field": F_PRIMARY, "label": "Right Arm", "choices": _choices(["multi-melta", "plasma-cannon", "twin-autocannon", "twin-heavy-bolter", "twin-lascannon", "helbrute-fist"], ["Multi-melta", "Plasma cannon", "Twin autocannon", "Twin heavy bolter", "Twin lascannon", "Helbrute fist"])},
			{"field": F_SECONDARY, "label": "Left Arm", "choices": _choices(["helbrute-fist", "missile-launcher", "helbrute-hammer", "power-scourge"], ["Helbrute fist", "Missile launcher", "Helbrute hammer", "Power scourge"])},
			{"field": F_EXTRA, "label": "Fist Under-slung", "choices": _choices(["combi-bolter", "heavy-flamer"], ["Combi-bolter", "Heavy flamer"])},
		]
	if definition in [RHINO, LAND_RAIDER]:
		return [
			{"field": F_EXTRA, "label": "Pintle Mount", "choices": _choices(["none", "combi-bolter", "combi-weapon"], ["None", "Combi-bolter", "Combi-weapon"])},
			{"field": F_HAVOC, "label": "Havoc Launcher", "choices": [{"id": false, "label": "None"}, {"id": true, "label": "Equipped"}]},
		]
	if definition in [PREDATOR_ANNIHILATOR, PREDATOR_DESTRUCTOR]:
		return [
			{"field": F_SECONDARY, "label": "Sponsons (x2)", "choices": _choices(["none", "heavy-bolter", "lascannon"], ["None", "2 Heavy bolters", "2 Lascannons"])},
			{"field": F_EXTRA, "label": "Pintle Mount", "choices": _choices(["none", "combi-bolter", "combi-weapon"], ["None", "Combi-bolter", "Combi-weapon"])},
			{"field": F_HAVOC, "label": "Havoc Launcher", "choices": [{"id": false, "label": "None"}, {"id": true, "label": "Equipped"}]},
		]
	if definition == FOETID_BLOAT_DRONE:
		return [{"field": F_PRIMARY, "label": "Weapon Option", "choices": _choices(["fleshmower", "plaguespitter"], ["Fleshmower", "2 Plaguespitters"])}]
	if definition == DEATHSHROUD_TERMINATORS:
		return [{"field": F_LOADOUT, "label": "Deathshroud Wargear", "choices": _choices(["standard", "dual-gauntlets", "icon-of-despair"], ["Manreaper + Plaguespurt gauntlet", "Dual plaguespurt gauntlets (Champion)", "Icon of Despair (Champion)"])}]
	if definition == BLIGHTLORD_TERMINATORS:
		return [{"field": F_LOADOUT, "label": "Blightlord Wargear", "choices": _choices(["standard", "combi-weapon", "flail-of-corruption", "blight-launcher", "reaper-autocannon", "plague-spewer"], ["Combi-bolter + Bubotic blade", "Combi-weapon + Bubotic blade", "Flail of corruption", "Blight launcher", "Reaper autocannon", "Plague spewer"])}]
	if definition == PLAGUEBURST_CRAWLER:
		return [
			{"field": F_PRIMARY, "label": "Sponsons (x2)", "choices": _choices(["entropy-cannon", "plaguespitter"], ["2 Entropy cannons", "2 Plaguespitters"])},
			{"field": F_SECONDARY, "label": "Pintle Mount", "choices": _choices(["heavy-slugger", "rothail-volley-gun"], ["Heavy slugger", "Rothail volley gun"])},
		]
	if definition == GREAT_UNCLEAN_ONE:
		return [
			{"field": F_PRIMARY, "label": "Primary Armament", "choices": _choices(["bilesword", "doomsday-bell"], ["Bilesword", "Doomsday bell"])},
			{"field": F_SECONDARY, "label": "Off-hand Armament", "choices": _choices(["plague-flail", "bileblade"], ["Plague flail", "Bileblade"])},
		]
	if definition in [PLAGUEBEARERS, PLAGUE_DRONES]:
		return [{"field": F_LOADOUT, "label": "Daemonic Wargear", "choices": _choices(["standard", "daemonic-icon", "instrument-of-chaos"], ["Standard", "Daemonic icon", "Instrument of Chaos"])}]
	if definition == DEFILER:
		return [
			{"field": F_PRIMARY, "label": "Turret Cannon", "choices": _choices(["hades-battle-cannon", "ectoplasma-destructor"], ["Hades battle cannon", "Ectoplasma destructor"])},
			{"field": F_SECONDARY, "label": "Hull Mount", "choices": _choices(["excruciator-cannon", "magma-cutters"], ["Excruciator cannon", "Magma cutters"])},
			{"field": F_TERTIARY, "label": "Left Arm", "choices": _choices(["heavy-baleflamer", "hades-lascannon", "heavy-reaper-autocannon", "electroscourge"], ["Heavy baleflamer", "Hades lascannon (+15 pts)", "Heavy reaper autocannon (+15 pts)", "Electroscourge"])},
			{"field": F_EXTRA, "label": "Right Arm", "choices": _choices(["heavy-missile-launcher", "hades-lascannon", "heavy-reaper-autocannon", "electroscourge"], ["Heavy missile launcher", "Hades lascannon (+15 pts)", "Heavy reaper autocannon (+15 pts)", "Electroscourge"])},
		]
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
	if not _matches_descriptors(equipment, controls_for_model(definition, models, model_index)):
		return false
	if definition == DEFILER and str(equipment.get(F_TERTIARY, "")) == "electroscourge" and str(equipment.get(F_EXTRA, "")) == "electroscourge":
		return false
	return true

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
	return true

static func points(definition: String, loadout: Variant, models: int) -> int:
	if not supports(definition) or not valid_saved(definition, loadout, models):
		return 0
	if definition == DEFILER:
		var total := 0
		for fld: String in [F_TERTIARY, F_EXTRA]:
			if str(loadout.get(fld, "")) in ["hades-lascannon", "heavy-reaper-autocannon"]:
				total += 15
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

	if definition == PLAGUE_MARINES:
		var c := str(equipment[F_LOADOUT])
		if c == "champion-plasma-fist":
			ranged.append(_weapon(slug, "ranged", "plasma-gun"))
			melee.append(_weapon(slug, "melee", "power-fist"))
		elif c == "champion-pistol-bubotic":
			ranged.append(_weapon(slug, "ranged", "plasma-pistol"))
			melee.append(_weapon(slug, "melee", "bubotic-weapons"))
		elif c in ["blight-launcher", "plague-spewer", "meltagun", "plague-belcher", "plasma-gun"]:
			ranged.append(_weapon(slug, "ranged", c))
			melee.append(_weapon(slug, "melee", "plague-knives"))
		elif c in ["bubotic-weapons", "heavy-plague-weapon"]:
			melee.append(_weapon(slug, "melee", c))
		else:
			ranged.append(_weapon(slug, "ranged", "boltgun"))
			melee.append(_weapon(slug, "melee", "plague-knives"))
	elif definition == HELBRUTE:
		var r1 := str(equipment[F_PRIMARY])
		var l1 := str(equipment[F_SECONDARY])
		if r1 == "helbrute-fist":
			ranged.append(_weapon(slug, "ranged", str(equipment[F_EXTRA])))
			melee.append(_weapon(slug, "melee", "helbrute-fist"))
		else:
			ranged.append(_weapon(slug, "ranged", r1))
			melee.append(_weapon(slug, "melee", "close-combat-weapon"))
		if l1 in ["helbrute-fist", "helbrute-hammer", "power-scourge"]:
			melee.append(_weapon(slug, "melee", l1))
			if l1 == "helbrute-fist":
				ranged.append(_weapon_copy(slug, "ranged", str(equipment[F_EXTRA]), str(equipment[F_EXTRA]) + "-2"))
		else:
			ranged.append(_weapon(slug, "ranged", l1))
	elif definition in [RHINO, LAND_RAIDER]:
		if definition == RHINO:
			ranged.append(_weapon(slug, "ranged", "combi-bolter"))
		else:
			ranged.append(_weapon(slug, "ranged", "soulshatter-lascannon"))
			ranged.append(_weapon_copy(slug, "ranged", "soulshatter-lascannon", "soulshatter-lascannon-2"))
			ranged.append(_weapon(slug, "ranged", "twin-heavy-bolter"))
		if str(equipment[F_EXTRA]) != "none":
			ranged.append(_weapon_copy(slug, "ranged", str(equipment[F_EXTRA]), str(equipment[F_EXTRA]) + "-2"))
		if bool(equipment[F_HAVOC]):
			ranged.append(_weapon(slug, "ranged", "havoc-launcher"))
		melee.append(_weapon(slug, "melee", "armoured-tracks"))
	elif definition in [PREDATOR_ANNIHILATOR, PREDATOR_DESTRUCTOR]:
		var turret := "predator-autocannon" if definition == PREDATOR_DESTRUCTOR else "predator-twin-lascannon"
		ranged.append(_weapon(slug, "ranged", turret))
		var sp := str(equipment[F_SECONDARY])
		if sp != "none":
			ranged.append(_weapon(slug, "ranged", sp))
			ranged.append(_weapon_copy(slug, "ranged", sp, sp + "-2"))
		if str(equipment[F_EXTRA]) != "none":
			ranged.append(_weapon(slug, "ranged", str(equipment[F_EXTRA])))
		if bool(equipment[F_HAVOC]):
			ranged.append(_weapon(slug, "ranged", "havoc-launcher"))
		melee.append(_weapon(slug, "melee", "armoured-tracks"))
	elif definition == FOETID_BLOAT_DRONE:
		melee.append(_weapon(slug, "melee", "plague-probe"))
		if str(equipment[F_PRIMARY]) == "plaguespitter":
			ranged.append(_weapon(slug, "ranged", "plaguespitter"))
			ranged.append(_weapon_copy(slug, "ranged", "plaguespitter", "plaguespitter-2"))
		else:
			melee.append(_weapon(slug, "melee", "fleshmower"))
	elif definition == DEATHSHROUD_TERMINATORS:
		ranged.append(_weapon(slug, "ranged", "plaguespurt-gauntlet"))
		if str(equipment[F_LOADOUT]) == "dual-gauntlets":
			ranged.append(_weapon_copy(slug, "ranged", "plaguespurt-gauntlet", "plaguespurt-gauntlet-2"))
		melee.append(_weapon(slug, "melee", "manreaper"))
	elif definition == BLIGHTLORD_TERMINATORS:
		var c := str(equipment[F_LOADOUT])
		if c == "flail-of-corruption":
			melee.append(_weapon(slug, "melee", "flail-of-corruption"))
		elif c in ["combi-weapon", "blight-launcher", "reaper-autocannon", "plague-spewer"]:
			ranged.append(_weapon(slug, "ranged", c))
			melee.append(_weapon(slug, "melee", "bubotic-blade"))
		else:
			ranged.append(_weapon(slug, "ranged", "combi-bolter"))
			melee.append(_weapon(slug, "melee", "bubotic-blade"))
	elif definition == PLAGUEBURST_CRAWLER:
		ranged.append(_weapon(slug, "ranged", "plagueburst-mortar"))
		var sp := str(equipment[F_PRIMARY])
		ranged.append(_weapon(slug, "ranged", sp))
		ranged.append(_weapon_copy(slug, "ranged", sp, sp + "-2"))
		ranged.append(_weapon(slug, "ranged", str(equipment[F_SECONDARY])))
		melee.append(_weapon(slug, "melee", "armoured-tracks"))
	elif definition == GREAT_UNCLEAN_ONE:
		ranged.append(_weapon(slug, "ranged", "putrid-vomit"))
		if str(equipment[F_SECONDARY]) == "plague-flail":
			ranged.append(_weapon(slug, "ranged", "plague-flail"))
		else:
			melee.append(_weapon(slug, "melee", "bileblade"))
		melee.append(_weapon(slug, "melee", str(equipment[F_PRIMARY])))
	elif definition in [PLAGUEBEARERS, PLAGUE_DRONES]:
		for wr: Dictionary in source.get("ranged", []):
			ranged.append(wr.duplicate(true))
		for wm: Dictionary in source.get("melee", []):
			melee.append(wm.duplicate(true))
	elif definition == DEFILER:
		ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY])))
		ranged.append(_weapon(slug, "ranged", str(equipment[F_SECONDARY])))
		for arm_f: String in [F_TERTIARY, F_EXTRA]:
			var arm := str(equipment[arm_f])
			if arm == "electroscourge":
				melee.append(_weapon(slug, "melee", "electroscourge"))
			else:
				ranged.append(_weapon(slug, "ranged", arm))
		melee.append(_weapon(slug, "melee", "shearing-claws"))

	if melee.has({}) or ranged.has({}):
		return
	unit.ranged_weapons = ranged
	unit.melee_weapons = melee
	unit.max_wounds = int(source.stats.wounds)
	unit.wounds = unit.max_wounds
	unit.defense = {"toughness": int(source.stats.toughness), "save_target": int(source.stats.save_target), "invulnerable_target": int(source.stats.get("invulnerable_target", 0))}
	for field: String in equipment:
		unit[field] = equipment[field]
	unit.saved_model_equipment = equipment.duplicate(true)
	unit.death_guard_saved_equipment_locked = true
