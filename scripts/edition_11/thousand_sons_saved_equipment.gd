extends RefCounted
## Persistent 11e saved equipment options for all 21 option-bearing Thousand Sons datasheets.

const Profiles = preload("res://scripts/edition_11/current_reference_thousand_sons_profiles.gd")

const PREFIX := "40kdc:11e:thousand-sons:"
const SORCERER := PREFIX + "thousand-sons-sorcerer"
const SORCERER_TERMINATOR := PREFIX + "sorcerer-in-terminator-armour"
const RUBRIC_MARINES := PREFIX + "rubric-marines"
const HELBRUTE := PREFIX + "thousand-sons-helbrute"
const RHINO := PREFIX + "thousand-sons-chaos-rhino"
const HELDRAKE := PREFIX + "thousand-sons-heldrake"
const LAND_RAIDER := PREFIX + "thousand-sons-chaos-land-raider"
const PREDATOR_DESTRUCTOR := PREFIX + "thousand-sons-chaos-predator-destructor"
const VINDICATOR := PREFIX + "chaos-vindicator"
const FORGEFIEND := PREFIX + "thousand-sons-forgefiend"
const MAULERFIEND := PREFIX + "thousand-sons-maulerfiend"
const DEFILER := PREFIX + "thousand-sons-defiler"
const EXALTED_SORCERER := PREFIX + "exalted-sorcerer"
const TZAANGORS := PREFIX + "tzaangors"
const SCARAB_TERMINATORS := PREFIX + "scarab-occult-terminators"
const TZAANGOR_ENLIGHTENED := PREFIX + "tzaangor-enlightened"
const PREDATOR_ANNIHILATOR := PREFIX + "thousand-sons-chaos-predator-annihilator"
const EXALTED_DISC := PREFIX + "exalted-sorcerer-on-disc-of-tzeentch"
const SEKHETAR_ROBOTS := PREFIX + "sekhetar-robots"
const LORD_OF_CHANGE := PREFIX + "thousand-sons-lord-of-change"
const PINK_HORRORS := PREFIX + "thousand-sons-pink-horrors"

const ALL_SUPPORTED := [
	SORCERER, SORCERER_TERMINATOR, RUBRIC_MARINES, HELBRUTE, RHINO, HELDRAKE, LAND_RAIDER,
	PREDATOR_DESTRUCTOR, VINDICATOR, FORGEFIEND, MAULERFIEND, DEFILER, EXALTED_SORCERER,
	TZAANGORS, SCARAB_TERMINATORS, TZAANGOR_ENLIGHTENED, PREDATOR_ANNIHILATOR,
	EXALTED_DISC, SEKHETAR_ROBOTS, LORD_OF_CHANGE, PINK_HORRORS,
]

const MODEL_SCOPED := [
	RUBRIC_MARINES, TZAANGORS, SCARAB_TERMINATORS, TZAANGOR_ENLIGHTENED, SEKHETAR_ROBOTS, PINK_HORRORS,
]

const F_LOADOUT := "ts_loadout"
const F_PRIMARY := "ts_primary"
const F_SECONDARY := "ts_secondary"
const F_TERTIARY := "ts_tertiary"
const F_EXTRA := "ts_extra"
const F_HAVOC := "ts_havoc_launcher"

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
	if definition in [SORCERER, EXALTED_SORCERER, EXALTED_DISC]:
		return {F_LOADOUT: "standard"}
	if definition == SORCERER_TERMINATOR:
		return {F_PRIMARY: "inferno-combi-bolter"}
	if definition in [RUBRIC_MARINES, TZAANGORS, SCARAB_TERMINATORS, TZAANGOR_ENLIGHTENED, SEKHETAR_ROBOTS, PINK_HORRORS]:
		return {F_LOADOUT: "standard"}
	if definition == HELBRUTE:
		return {F_PRIMARY: "multi-melta", F_SECONDARY: "helbrute-fist", F_EXTRA: "inferno-combi-bolter"}
	if definition in [RHINO, LAND_RAIDER, VINDICATOR]:
		return {F_EXTRA: "none", F_HAVOC: false}
	if definition == HELDRAKE:
		return {F_PRIMARY: "hades-autocannon"}
	if definition in [PREDATOR_DESTRUCTOR, PREDATOR_ANNIHILATOR]:
		return {F_SECONDARY: "inferno-heavy-bolter", F_EXTRA: "none", F_HAVOC: false}
	if definition == FORGEFIEND:
		return {F_PRIMARY: "hades-autocannon", F_SECONDARY: "forgefiend-jaws"}
	if definition == MAULERFIEND:
		return {F_SECONDARY: "lasher-tendrils"}
	if definition == DEFILER:
		return {F_PRIMARY: "hades-battle-cannon", F_SECONDARY: "excruciator-cannon", F_TERTIARY: "heavy-baleflamer", F_EXTRA: "heavy-missile-launcher"}
	if definition == LORD_OF_CHANGE:
		return {F_LOADOUT: "none"}
	return {}

static func defaults_for_model(definition: String, models: int, model_index: int) -> Dictionary:
	if models > 0 and role(definition, models, model_index).is_empty():
		return {}
	if definition == RUBRIC_MARINES and model_index == 0:
		return {F_LOADOUT: "aspiring-sorcerer-bolt-pistol"}
	return defaults(definition)

static func role(definition: String, models: int, model_index: int) -> String:
	if not supports(definition) or not _valid_models_for(definition, models) or model_index < 0 or model_index >= models:
		return ""
	return "aspiring-sorcerer" if definition == RUBRIC_MARINES and model_index == 0 else _identity(definition)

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
	if definition in [SORCERER, EXALTED_SORCERER, EXALTED_DISC]:
		return [{"field": F_LOADOUT, "label": "Melee Wargear", "choices": _choices(["standard", "prosperine-khopesh"], ["Force weapon only", "Force weapon + Prosperine khopesh"])}]
	if definition == SORCERER_TERMINATOR:
		return [{"field": F_PRIMARY, "label": "Combi Weapon", "choices": _choices(["inferno-combi-bolter", "inferno-combi-weapon"], ["Inferno combi-bolter", "Inferno combi-weapon"])}]
	if definition == RUBRIC_MARINES:
		if model_index == 0:
			return [{"field": F_LOADOUT, "label": "Aspiring Sorcerer Pistol", "choices": _choices(["aspiring-sorcerer-bolt-pistol", "aspiring-sorcerer-warpflame"], ["Inferno bolt pistol", "Warpflame pistol"])}]
		return [{"field": F_LOADOUT, "label": "Rubric Marine Armament", "choices": _choices(["standard", "warpflamer", "soulreaper-cannon", "icon-of-flame"], ["Inferno boltgun", "Warpflamer", "Soulreaper cannon", "Inferno boltgun + Icon of Flame"])}]
	if definition == HELBRUTE:
		return [
			{"field": F_PRIMARY, "label": "Right Arm", "choices": _choices(["multi-melta", "helbrute-plasma-cannon", "twin-autocannon", "twin-inferno-heavy-bolter", "twin-lascannon", "helbrute-fist"], ["Multi-melta", "Helbrute plasma cannon", "Twin autocannon", "Twin inferno heavy bolter", "Twin lascannon", "Helbrute fist"])},
			{"field": F_SECONDARY, "label": "Left Arm", "choices": _choices(["helbrute-fist", "missile-launcher", "helbrute-hammer", "power-scourge"], ["Helbrute fist", "Missile launcher", "Helbrute hammer", "Power scourge"])},
			{"field": F_EXTRA, "label": "Fist Under-slung", "choices": _choices(["inferno-combi-bolter", "heavy-flamer"], ["Inferno combi-bolter", "Heavy flamer"])},
		]
	if definition in [RHINO, LAND_RAIDER, VINDICATOR]:
		return [
			{"field": F_EXTRA, "label": "Pintle Mount", "choices": _choices(["none", "inferno-combi-bolter", "inferno-combi-weapon"], ["None", "Inferno combi-bolter", "Inferno combi-weapon"])},
			{"field": F_HAVOC, "label": "Havoc Launcher", "choices": [{"id": false, "label": "None"}, {"id": true, "label": "Equipped"}]},
		]
	if definition == HELDRAKE:
		return [{"field": F_PRIMARY, "label": "Weapon", "choices": _choices(["hades-autocannon", "baleflamer"], ["Hades autocannon", "Baleflamer"])}]
	if definition in [PREDATOR_DESTRUCTOR, PREDATOR_ANNIHILATOR]:
		return [
			{"field": F_SECONDARY, "label": "Sponsons (x2)", "choices": _choices(["none", "inferno-heavy-bolter", "lascannon"], ["None", "2 Inferno heavy bolters", "2 Lascannons"])},
			{"field": F_EXTRA, "label": "Pintle Mount", "choices": _choices(["none", "inferno-combi-bolter", "inferno-combi-weapon"], ["None", "Inferno combi-bolter", "Inferno combi-weapon"])},
			{"field": F_HAVOC, "label": "Havoc Launcher", "choices": [{"id": false, "label": "None"}, {"id": true, "label": "Equipped"}]},
		]
	if definition == FORGEFIEND:
		return [
			{"field": F_PRIMARY, "label": "Side Armament (x2)", "choices": _choices(["hades-autocannon", "ectoplasma-cannon"], ["2 Hades autocannons", "2 Ectoplasma cannons (+10 pts)"])},
			{"field": F_SECONDARY, "label": "Head Weapon", "choices": _choices(["forgefiend-jaws", "ectoplasma-cannon"], ["Forgefiend jaws", "Ectoplasma cannon (+5 pts) + Claws"])},
		]
	if definition == MAULERFIEND:
		return [{"field": F_SECONDARY, "label": "Secondary Weapon", "choices": _choices(["lasher-tendrils", "magma-cutter"], ["Lasher tendrils", "2 Magma cutters"])}]
	if definition == DEFILER:
		return [
			{"field": F_PRIMARY, "label": "Turret Cannon", "choices": _choices(["hades-battle-cannon", "ectoplasma-destructor"], ["Hades battle cannon", "Ectoplasma destructor"])},
			{"field": F_SECONDARY, "label": "Hull Mount", "choices": _choices(["excruciator-cannon", "pyraflux-magma-cutters"], ["Excruciator cannon", "Pyraflux magma cutters"])},
			{"field": F_TERTIARY, "label": "Left Arm", "choices": _choices(["heavy-baleflamer", "hades-lascannon", "heavy-reaper-autocannon", "electroscourge"], ["Heavy baleflamer", "Hades lascannon (+15 pts)", "Heavy reaper autocannon (+15 pts)", "Electroscourge"])},
			{"field": F_EXTRA, "label": "Right Arm", "choices": _choices(["heavy-missile-launcher", "hades-lascannon", "heavy-reaper-autocannon", "electroscourge"], ["Heavy missile launcher", "Hades lascannon (+15 pts)", "Heavy reaper autocannon (+15 pts)", "Electroscourge"])},
		]
	if definition == TZAANGORS:
		return [{"field": F_LOADOUT, "label": "Tzaangor Armament", "choices": _choices(["standard", "autopistol-chainsword", "brayhorn", "herd-banner"], ["Tzaangor blades", "Autopistol + Chainsword", "Brayhorn", "Herd banner"])}]
	if definition == SCARAB_TERMINATORS:
		return [{"field": F_LOADOUT, "label": "Scarab Terminator Armament", "choices": _choices(["standard", "heavy-warpflamer", "soulreaper-cannon", "hellfyre-missile-rack", "prosperine-khopesh"], ["Inferno combi-bolter + Khopesh", "Heavy warpflamer", "Soulreaper cannon", "Combi-bolter + Hellfyre missile rack", "Force weapon + Prosperine khopesh"])}]
	if definition == TZAANGOR_ENLIGHTENED:
		return [{"field": F_LOADOUT, "label": "Enlightened Armament", "choices": _choices(["standard", "autopistol-chainsword"], ["Divining spear", "Autopistol + Chainsword"])}]
	if definition == SEKHETAR_ROBOTS:
		return [{"field": F_LOADOUT, "label": "Sekhetar Armament", "choices": _choices(["standard", "warpflame-claw"], ["Pyreflux meltagun + CCW", "Warpflame projector + Power claw"])}]
	if definition == LORD_OF_CHANGE:
		return [{"field": F_LOADOUT, "label": "Additional Armament", "choices": _choices(["none", "rod-of-sorcery", "baleful-sword"], ["Staff of Tzeentch only", "Rod of sorcery", "Baleful sword"])}]
	if definition == PINK_HORRORS:
		return [{"field": F_LOADOUT, "label": "Daemonic Wargear", "choices": _choices(["standard", "daemonic-icon", "instrument-of-chaos"], ["Standard", "Daemonic icon", "Instrument of Chaos"])}]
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
		return (10 if str(loadout.get(F_PRIMARY, "")) == "ectoplasma-cannon" else 0) + (5 if str(loadout.get(F_SECONDARY, "")) == "ectoplasma-cannon" else 0)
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

	if definition in [SORCERER, EXALTED_SORCERER, EXALTED_DISC]:
		for wr: Dictionary in source.get("ranged", []):
			ranged.append(wr.duplicate(true))
		melee.append(_weapon(slug, "melee", "force-weapon"))
		if str(equipment[F_LOADOUT]) == "prosperine-khopesh":
			melee.append(_weapon(slug, "melee", "prosperine-khopesh"))
	elif definition == SORCERER_TERMINATOR:
		ranged.append(_weapon(slug, "ranged", "gaze-of-hate"))
		ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY])))
		melee.append(_weapon(slug, "melee", "force-weapon"))
	elif definition == RUBRIC_MARINES:
		var c := str(equipment[F_LOADOUT])
		if c.begins_with("aspiring-sorcerer"):
			ranged.append(_weapon(slug, "ranged", "malefic-curse"))
			ranged.append(_weapon(slug, "ranged", "warpflame-pistol" if c == "aspiring-sorcerer-warpflame" else "inferno-bolt-pistol"))
			melee.append(_weapon(slug, "melee", "force-weapon"))
		elif c in ["warpflamer", "soulreaper-cannon"]:
			ranged.append(_weapon(slug, "ranged", c))
			melee.append(_weapon(slug, "melee", "close-combat-weapon"))
		else:
			ranged.append(_weapon(slug, "ranged", "inferno-boltgun"))
			melee.append(_weapon(slug, "melee", "close-combat-weapon"))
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
	elif definition in [RHINO, LAND_RAIDER, VINDICATOR]:
		if definition == RHINO:
			ranged.append(_weapon(slug, "ranged", "inferno-combi-bolter"))
		elif definition == VINDICATOR:
			ranged.append(_weapon(slug, "ranged", "demolisher-cannon"))
		else:
			ranged.append(_weapon(slug, "ranged", "soulshatter-lascannon"))
			ranged.append(_weapon_copy(slug, "ranged", "soulshatter-lascannon", "soulshatter-lascannon-2"))
			ranged.append(_weapon(slug, "ranged", "twin-inferno-heavy-bolter"))
		if str(equipment[F_EXTRA]) != "none":
			ranged.append(_weapon_copy(slug, "ranged", str(equipment[F_EXTRA]), str(equipment[F_EXTRA]) + "-2"))
		if bool(equipment[F_HAVOC]):
			ranged.append(_weapon(slug, "ranged", "havoc-launcher"))
		melee.append(_weapon(slug, "melee", "armoured-tracks"))
	elif definition == HELDRAKE:
		ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY])))
		melee.append(_weapon(slug, "melee", "heldrake-claws"))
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
	elif definition == TZAANGORS:
		if str(equipment[F_LOADOUT]) == "autopistol-chainsword":
			ranged.append(_weapon(slug, "ranged", "autopistol"))
			melee.append(_weapon(slug, "melee", "chainsword"))
		else:
			melee.append(_weapon(slug, "melee", "tzaangor-blades"))
	elif definition == SCARAB_TERMINATORS:
		var c := str(equipment[F_LOADOUT])
		if c == "prosperine-khopesh":
			melee.append(_weapon(slug, "melee", "prosperine-khopesh"))
		elif c in ["heavy-warpflamer", "soulreaper-cannon"]:
			ranged.append(_weapon(slug, "ranged", c))
			melee.append(_weapon(slug, "melee", "prosperine-khopesh"))
		elif c == "hellfyre-missile-rack":
			ranged.append(_weapon(slug, "ranged", "inferno-combi-bolter"))
			ranged.append(_weapon(slug, "ranged", "hellfyre-missile-rack"))
			melee.append(_weapon(slug, "melee", "prosperine-khopesh"))
		else:
			ranged.append(_weapon(slug, "ranged", "inferno-combi-bolter"))
			melee.append(_weapon(slug, "melee", "prosperine-khopesh"))
	elif definition == TZAANGOR_ENLIGHTENED:
		if str(equipment[F_LOADOUT]) == "autopistol-chainsword":
			ranged.append(_weapon(slug, "ranged", "autopistol"))
			melee.append(_weapon(slug, "melee", "chainsword"))
		else:
			melee.append(_weapon(slug, "melee", "divining-spear"))
	elif definition == SEKHETAR_ROBOTS:
		ranged.append(_weapon(slug, "ranged", "heavy-warpflamer"))
		ranged.append(_weapon(slug, "ranged", "hellfyre-missile-rack"))
		if str(equipment[F_LOADOUT]) == "warpflame-claw":
			ranged.append(_weapon(slug, "ranged", "warpflame-projector"))
			melee.append(_weapon(slug, "melee", "power-claw"))
		else:
			ranged.append(_weapon(slug, "ranged", "pyreflux-meltagun"))
			melee.append(_weapon(slug, "melee", "close-combat-weapon"))
	elif definition == LORD_OF_CHANGE:
		ranged.append(_weapon(slug, "ranged", "bolt-of-change"))
		var extra := str(equipment[F_LOADOUT])
		if extra == "rod-of-sorcery":
			ranged.append(_weapon(slug, "ranged", "rod-of-sorcery"))
		elif extra == "baleful-sword":
			melee.append(_weapon(slug, "melee", "baleful-sword"))
		melee.append(_weapon(slug, "melee", "staff-of-tzeentch"))
	elif definition == PINK_HORRORS:
		for wr: Dictionary in source.get("ranged", []):
			ranged.append(wr.duplicate(true))
		for wm: Dictionary in source.get("melee", []):
			melee.append(wm.duplicate(true))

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
	unit.thousand_sons_saved_equipment_locked = true
