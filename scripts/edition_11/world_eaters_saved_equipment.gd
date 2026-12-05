extends RefCounted
## Persistent 11e saved equipment options for all 17 option-bearing World Eaters datasheets.

const Profiles = preload("res://scripts/edition_11/current_reference_world_eaters_profiles.gd")

const PREFIX := "40kdc:11e:world-eaters:"
const KHORNE_BERZERKERS := PREFIX + "khorne-berzerkers"
const JAKHALS := PREFIX + "jakhals"
const CHAOS_TERMINATORS := PREFIX + "world-eaters-chaos-terminators"
const HELBRUTE := PREFIX + "helbrute"
const LAND_RAIDER := PREFIX + "world-eaters-chaos-land-raider"
const PREDATOR_DESTRUCTOR := PREFIX + "chaos-predator-destructor"
const PREDATOR_ANNIHILATOR := PREFIX + "chaos-predator-annihilator"
const FORGEFIEND := PREFIX + "forgefiend"
const MAULERFIEND := PREFIX + "world-eaters-maulerfiend"
const RHINO := PREFIX + "world-eaters-chaos-rhino"
const HELDRAKE := PREFIX + "world-eaters-heldrake"
const LORD_OF_SKULLS := PREFIX + "khorne-lord-of-skulls"
const GOREMONGERS := PREFIX + "goremongers"
const BLOODTHIRSTER := PREFIX + "world-eaters-bloodthirster"
const BLOODLETTERS := PREFIX + "world-eaters-bloodletters"
const BLOODCRUSHERS := PREFIX + "world-eaters-bloodcrushers"
const DEFILER := PREFIX + "world-eaters-defiler"

const ALL_SUPPORTED := [
	KHORNE_BERZERKERS, JAKHALS, CHAOS_TERMINATORS, HELBRUTE, LAND_RAIDER,
	PREDATOR_DESTRUCTOR, PREDATOR_ANNIHILATOR, FORGEFIEND, MAULERFIEND, RHINO,
	HELDRAKE, LORD_OF_SKULLS, GOREMONGERS, BLOODTHIRSTER, BLOODLETTERS, BLOODCRUSHERS, DEFILER,
]

const MODEL_SCOPED := [
	KHORNE_BERZERKERS, JAKHALS, CHAOS_TERMINATORS, GOREMONGERS, BLOODLETTERS, BLOODCRUSHERS,
]

const F_LOADOUT := "we_loadout"
const F_PRIMARY := "we_primary"
const F_SECONDARY := "we_secondary"
const F_TERTIARY := "we_tertiary"
const F_EXTRA := "we_extra"
const F_HAVOC := "we_havoc_launcher"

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
	if definition in [KHORNE_BERZERKERS, JAKHALS, GOREMONGERS, BLOODLETTERS, BLOODCRUSHERS]:
		return {F_LOADOUT: "standard"}
	if definition == CHAOS_TERMINATORS:
		return {F_LOADOUT: "combi-bolter-accursed"}
	if definition == HELBRUTE:
		return {F_PRIMARY: "multi-melta", F_SECONDARY: "helbrute-fist", F_EXTRA: "combi-bolter"}
	if definition == LAND_RAIDER:
		return {F_EXTRA: "none", F_HAVOC: false}
	if definition in [PREDATOR_DESTRUCTOR, PREDATOR_ANNIHILATOR]:
		return {F_SECONDARY: "heavy-bolter", F_EXTRA: "none", F_HAVOC: false}
	if definition == FORGEFIEND:
		return {F_PRIMARY: "hades-autocannon", F_SECONDARY: "forgefiend-jaws"}
	if definition == MAULERFIEND:
		return {F_SECONDARY: "lasher-tendrils"}
	if definition == RHINO:
		return {F_EXTRA: "none", F_HAVOC: false}
	if definition == HELDRAKE:
		return {F_PRIMARY: "hades-autocannon"}
	if definition == LORD_OF_SKULLS:
		return {F_PRIMARY: "gorestorm-cannon", F_SECONDARY: "hades-gatling-cannon"}
	if definition == BLOODTHIRSTER:
		return {F_LOADOUT: "great-axe-of-khorne"}
	if definition == DEFILER:
		return {F_PRIMARY: "hades-battle-cannon", F_SECONDARY: "excruciator-cannon", F_TERTIARY: "heavy-baleflamer", F_EXTRA: "heavy-missile-launcher"}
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
	var base := str(rec.get("name", "Model"))
	return "%s %d" % [base, model_index + 1] if models > 1 else base

static func controls(definition: String) -> Array[Dictionary]:
	return controls_for_model(definition, 0, 0)

static func controls_for_model(definition: String, models: int, model_index: int) -> Array[Dictionary]:
	if models > 0 and role(definition, models, model_index).is_empty():
		var empty: Array[Dictionary] = []
		return empty
	if definition == KHORNE_BERZERKERS:
		return [{"field": F_LOADOUT, "label": "Berzerker Loadout", "choices": _choices(["standard", "plasma-pistol", "eviscerator", "icon"], ["Bolt pistol + Chainblade", "Plasma pistol + Chainblade", "Bolt pistol + Khornate eviscerator", "Icon of Khorne"])}]
	if definition == JAKHALS:
		return [{"field": F_LOADOUT, "label": "Jakhal Loadout", "choices": _choices(["standard", "mauler-chainblade", "skullsmasher", "icon"], ["Autopistol + Chainblades", "Mauler chainblade", "Skullsmasher and mangler", "Icon of Khorne"])}]
	if definition == CHAOS_TERMINATORS:
		return [{"field": F_LOADOUT, "label": "Terminator Loadout", "choices": _choices(["combi-bolter-accursed", "combi-weapon-accursed", "heavy-flamer-fist", "reaper-autocannon-fist", "paired-accursed-weapons", "combi-bolter-chainfist"], ["Combi-bolter + Accursed weapon", "Combi-weapon + Accursed weapon", "Heavy flamer + Power fist", "Reaper autocannon + Power fist", "Paired accursed weapons", "Combi-bolter + Chainfist"])}]
	if definition == HELBRUTE:
		return [
			{"field": F_PRIMARY, "label": "Right Arm", "choices": _choices(["multi-melta", "plasma-cannon", "twin-autocannon", "twin-heavy-bolter", "twin-lascannon", "helbrute-fist"], ["Multi-melta", "Plasma cannon", "Twin autocannon", "Twin heavy bolter", "Twin lascannon", "Helbrute fist"])},
			{"field": F_SECONDARY, "label": "Left Arm", "choices": _choices(["helbrute-fist", "missile-launcher", "helbrute-hammer", "power-scourge"], ["Helbrute fist", "Missile launcher", "Helbrute hammer", "Power scourge"])},
			{"field": F_EXTRA, "label": "Fist Under-slung", "choices": _choices(["combi-bolter", "heavy-flamer"], ["Combi-bolter", "Heavy flamer"])},
		]
	if definition == LAND_RAIDER:
		return [
			{"field": F_EXTRA, "label": "Pintle Mount", "choices": _choices(["none", "combi-bolter", "combi-weapon"], ["None", "Combi-bolter", "Combi-weapon"])},
			{"field": F_HAVOC, "label": "Havoc Launcher", "choices": [{"id": false, "label": "None"}, {"id": true, "label": "Equipped"}]},
		]
	if definition in [PREDATOR_DESTRUCTOR, PREDATOR_ANNIHILATOR]:
		return [
			{"field": F_SECONDARY, "label": "Sponsons (x2)", "choices": _choices(["none", "heavy-bolter", "lascannon"], ["None", "2 Heavy bolters", "2 Lascannons"])},
			{"field": F_EXTRA, "label": "Pintle Mount", "choices": _choices(["none", "combi-bolter", "combi-weapon"], ["None", "Combi-bolter", "Combi-weapon"])},
			{"field": F_HAVOC, "label": "Havoc Launcher", "choices": [{"id": false, "label": "None"}, {"id": true, "label": "Equipped"}]},
		]
	if definition == FORGEFIEND:
		return [
			{"field": F_PRIMARY, "label": "Side Armament (x2)", "choices": _choices(["hades-autocannon", "ectoplasma-cannon"], ["2 Hades autocannons", "2 Ectoplasma cannons (+10 pts)"])},
			{"field": F_SECONDARY, "label": "Head Weapon", "choices": _choices(["forgefiend-jaws", "ectoplasma-cannon"], ["Forgefiend jaws", "Ectoplasma cannon (+5 pts) + Claws"])},
		]
	if definition == MAULERFIEND:
		return [{"field": F_SECONDARY, "label": "Secondary Weapon", "choices": _choices(["lasher-tendrils", "magma-cutter"], ["Lasher tendrils", "2 Magma cutters"])}]
	if definition == RHINO:
		return [
			{"field": F_EXTRA, "label": "Pintle Mount", "choices": _choices(["none", "combi-bolter", "combi-weapon"], ["None", "Additional combi-bolter", "Combi-weapon"])},
			{"field": F_HAVOC, "label": "Havoc Launcher", "choices": [{"id": false, "label": "None"}, {"id": true, "label": "Equipped"}]},
		]
	if definition == HELDRAKE:
		return [{"field": F_PRIMARY, "label": "Weapon", "choices": _choices(["hades-autocannon", "baleflamer"], ["Hades autocannon", "Baleflamer"])}]
	if definition == LORD_OF_SKULLS:
		return [
			{"field": F_PRIMARY, "label": "Chest Cannon", "choices": _choices(["gorestorm-cannon", "daemongore-cannon", "ichor-cannon"], ["Gorestorm cannon", "Daemongore cannon", "Ichor cannon"])},
			{"field": F_SECONDARY, "label": "Arm Cannon", "choices": _choices(["hades-gatling-cannon", "skullhurler"], ["Hades gatling cannon", "Skullhurler"])},
		]
	if definition == GOREMONGERS:
		return [{"field": F_LOADOUT, "label": "Goremonger Loadout", "choices": _choices(["standard", "autopistol", "blood-harpoon"], ["Autopistol + Chainblade", "Twin autopistols", "Autopistol + Blood harpoon"])}]
	if definition == BLOODTHIRSTER:
		return [{"field": F_LOADOUT, "label": "Armament", "choices": _choices(["great-axe-of-khorne", "axe-and-bloodflail", "axe-and-lash"], ["Great axe of Khorne", "Axe of Khorne + Bloodflail", "Axe of Khorne + Lash of Khorne"])}]
	if definition in [BLOODLETTERS, BLOODCRUSHERS]:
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
	if definition == FORGEFIEND:
		var total := 0
		if str(loadout.get(F_PRIMARY, "")) == "ectoplasma-cannon":
			total += 10
		if str(loadout.get(F_SECONDARY, "")) == "ectoplasma-cannon":
			total += 5
		return total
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

	if definition == KHORNE_BERZERKERS:
		var c := str(equipment[F_LOADOUT])
		ranged.append(_weapon(slug, "ranged", "plasma-pistol" if c == "plasma-pistol" else "bolt-pistol"))
		melee.append(_weapon(slug, "melee", "khornate-eviscerator" if c == "eviscerator" else "chainblade"))
	elif definition == JAKHALS:
		var c := str(equipment[F_LOADOUT])
		ranged.append(_weapon(slug, "ranged", "autopistol"))
		melee.append(_weapon(slug, "melee", "mauler-chainblade" if c == "mauler-chainblade" else ("skullsmasher-and-mangler" if c == "skullsmasher" else "chainblades")))
	elif definition == CHAOS_TERMINATORS:
		var c := str(equipment[F_LOADOUT])
		if c == "paired-accursed-weapons":
			melee.append(_weapon(slug, "melee", "paired-accursed-weapons"))
		elif c == "combi-weapon-accursed":
			ranged.append(_weapon(slug, "ranged", "combi-weapon"))
			melee.append(_weapon(slug, "melee", "accursed-weapon"))
		elif c in ["heavy-flamer-fist", "reaper-autocannon-fist"]:
			ranged.append(_weapon(slug, "ranged", "heavy-flamer" if c == "heavy-flamer-fist" else "reaper-autocannon"))
			melee.append(_weapon(slug, "melee", "power-fist"))
		elif c == "combi-bolter-chainfist":
			ranged.append(_weapon(slug, "ranged", "combi-bolter"))
			melee.append(_weapon(slug, "melee", "chainfist"))
		else:
			ranged.append(_weapon(slug, "ranged", "combi-bolter"))
			melee.append(_weapon(slug, "melee", "accursed-weapon"))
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
	elif definition == LAND_RAIDER:
		ranged.append(_weapon(slug, "ranged", "soulshatter-lascannon"))
		ranged.append(_weapon_copy(slug, "ranged", "soulshatter-lascannon", "soulshatter-lascannon-2"))
		ranged.append(_weapon(slug, "ranged", "twin-heavy-bolter"))
		if str(equipment[F_EXTRA]) != "none":
			ranged.append(_weapon(slug, "ranged", str(equipment[F_EXTRA])))
		if bool(equipment[F_HAVOC]):
			ranged.append(_weapon(slug, "ranged", "havoc-launcher"))
		melee.append(_weapon(slug, "melee", "armoured-tracks"))
	elif definition in [PREDATOR_DESTRUCTOR, PREDATOR_ANNIHILATOR]:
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
	elif definition == FORGEFIEND:
		var side := str(equipment[F_PRIMARY])
		ranged.append(_weapon(slug, "ranged", side))
		ranged.append(_weapon_copy(slug, "ranged", side, side + "-2"))
		if str(equipment[F_SECONDARY]) == "ectoplasma-cannon":
			ranged.append(_weapon_copy(slug, "ranged", "ectoplasma-cannon", "ectoplasma-cannon-3"))
			melee.append(_weapon(slug, "melee", "forgefiend-claws"))
		else:
			melee.append(_weapon(slug, "melee", "forgefiend-jaws"))
	elif definition == MAULERFIEND:
		melee.append(_weapon(slug, "melee", "maulerfiend-fists"))
		if str(equipment[F_SECONDARY]) == "magma-cutter":
			ranged.append(_weapon(slug, "ranged", "magma-cutter"))
			ranged.append(_weapon_copy(slug, "ranged", "magma-cutter", "magma-cutter-2"))
		else:
			melee.append(_weapon(slug, "melee", "lasher-tendrils"))
	elif definition == RHINO:
		ranged.append(_weapon(slug, "ranged", "combi-bolter"))
		if str(equipment[F_EXTRA]) != "none":
			ranged.append(_weapon_copy(slug, "ranged", str(equipment[F_EXTRA]), str(equipment[F_EXTRA]) + "-2"))
		if bool(equipment[F_HAVOC]):
			ranged.append(_weapon(slug, "ranged", "havoc-launcher"))
		melee.append(_weapon(slug, "melee", "armoured-tracks"))
	elif definition == HELDRAKE:
		ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY])))
		melee.append(_weapon(slug, "melee", "heldrake-claws"))
	elif definition == LORD_OF_SKULLS:
		ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY])))
		ranged.append(_weapon(slug, "ranged", str(equipment[F_SECONDARY])))
		melee.append(_weapon(slug, "melee", "great-cleaver-of-khorne"))
	elif definition == GOREMONGERS:
		var c := str(equipment[F_LOADOUT])
		ranged.append(_weapon(slug, "ranged", "autopistol"))
		if c == "blood-harpoon":
			ranged.append(_weapon(slug, "ranged", "blood-harpoon"))
			melee.append(_weapon(slug, "melee", "close-combat-weapon"))
		elif c == "autopistol":
			ranged.append(_weapon_copy(slug, "ranged", "autopistol", "autopistol-2"))
			melee.append(_weapon(slug, "melee", "close-combat-weapon"))
		else:
			melee.append(_weapon(slug, "melee", "chainblade"))
	elif definition == BLOODTHIRSTER:
		ranged.append(_weapon(slug, "ranged", "hellfire-breath"))
		var c := str(equipment[F_LOADOUT])
		if c == "axe-and-bloodflail":
			ranged.append(_weapon(slug, "ranged", "bloodflail"))
			melee.append(_weapon(slug, "melee", "axe-of-khorne"))
		elif c == "axe-and-lash":
			ranged.append(_weapon(slug, "ranged", "lash-of-khorne"))
			melee.append(_weapon(slug, "melee", "axe-of-khorne"))
		else:
			melee.append(_weapon(slug, "melee", "great-axe-of-khorne"))
	elif definition in [BLOODLETTERS, BLOODCRUSHERS]:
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
	unit.world_eaters_saved_equipment_locked = true
