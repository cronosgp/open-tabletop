extends RefCounted
## Persistent 11e saved equipment options for all 19 option-bearing Adeptus Mechanicus datasheets.

const Profiles = preload("res://scripts/edition_11/current_reference_adeptus_mechanicus_profiles.gd")

const PREFIX := "40kdc:11e:adeptus-mechanicus:"
const DOMINUS := PREFIX + "tech-priest-dominus"
const BREACHERS := PREFIX + "kataphron-breachers"
const DESTROYERS := PREFIX + "kataphron-destroyers"
const KASTELAN := PREFIX + "kastelan-robots"
const RANGERS := PREFIX + "skitarii-rangers"
const VANGUARD := PREFIX + "skitarii-vanguard"
const INFILTRATORS := PREFIX + "sicarian-infiltrators"
const RUSTSTALKERS := PREFIX + "sicarian-ruststalkers"
const IRONSTRIDERS := PREFIX + "ironstrider-ballistarii"
const DUNECRAWLER := PREFIX + "onager-dunecrawler"
const MANIPULUS := PREFIX + "tech-priest-manipulus"
const DISINTEGRATOR := PREFIX + "skorpius-disintegrator"
const SULPHURHOUNDS := PREFIX + "serberys-sulphurhounds"
const RAIDERS := PREFIX + "serberys-raiders"
const TRANSVECTOR := PREFIX + "archaeopter-transvector"
const STRATORAPTOR := PREFIX + "archaeopter-stratoraptor"
const FUSILAVE := PREFIX + "archaeopter-fusilave"
const SKATROS := PREFIX + "sydonian-skatros"
const SERVITORS := PREFIX + "servitor-battleclade"

const ALL_SUPPORTED := [
	DOMINUS, BREACHERS, DESTROYERS, KASTELAN, RANGERS, VANGUARD, INFILTRATORS, RUSTSTALKERS,
	IRONSTRIDERS, DUNECRAWLER, MANIPULUS, DISINTEGRATOR, SULPHURHOUNDS, RAIDERS,
	TRANSVECTOR, STRATORAPTOR, FUSILAVE, SKATROS, SERVITORS,
]

const MODEL_SCOPED := [
	BREACHERS, DESTROYERS, KASTELAN, RANGERS, VANGUARD, INFILTRATORS, RUSTSTALKERS,
	IRONSTRIDERS, SULPHURHOUNDS, RAIDERS, SERVITORS,
]

const F_LOADOUT := "adm_loadout"
const F_PRIMARY := "adm_primary"
const F_SECONDARY := "adm_secondary"
const F_EXTRA := "adm_extra"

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
	if definition == DOMINUS:
		return {F_PRIMARY: "volkite-blaster", F_SECONDARY: "macrostubber"}
	if definition in [BREACHERS, DESTROYERS, KASTELAN, RANGERS, VANGUARD, INFILTRATORS, RUSTSTALKERS, IRONSTRIDERS, SULPHURHOUNDS, RAIDERS, SERVITORS]:
		return {F_LOADOUT: "standard"}
	if definition == DUNECRAWLER:
		return {F_PRIMARY: "eradication-beamer", F_SECONDARY: false, F_EXTRA: false}
	if definition == MANIPULUS:
		return {F_PRIMARY: "magnarail-lance"}
	if definition == DISINTEGRATOR:
		return {F_PRIMARY: "belleros-energy-cannon"}
	if definition in [TRANSVECTOR, STRATORAPTOR, FUSILAVE]:
		return {F_EXTRA: "command-uplink"}
	if definition == SKATROS:
		return {F_PRIMARY: "radium-jezzail"}
	return {}

static func defaults_for_model(definition: String, models: int, model_index: int) -> Dictionary:
	if models > 0 and role(definition, models, model_index).is_empty():
		return {}
	return defaults(definition)

static func role(definition: String, models: int, model_index: int) -> String:
	if not supports(definition) or not _valid_models_for(definition, models) or model_index < 0 or model_index >= models:
		return ""
	return "alpha" if model_index == 0 and definition in [RANGERS, VANGUARD] else _identity(definition)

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
	if definition == DOMINUS:
		return [
			{"field": F_PRIMARY, "label": "Primary Gun", "choices": _choices(["volkite-blaster", "eradication-ray"], ["Volkite blaster", "Eradication ray"])},
			{"field": F_SECONDARY, "label": "Sidearm", "choices": _choices(["macrostubber", "phosphor-serpenta"], ["Macrostubber", "Phosphor serpenta"])},
		]
	if definition == BREACHERS:
		return [{"field": F_LOADOUT, "label": "Kataphron Breacher Loadout", "choices": _choices(["standard", "arc-hydraulic", "torsion-arc", "torsion-hydraulic"], ["Heavy arc rifle + Arc claw", "Heavy arc rifle + Hydraulic claw", "Torsion cannon + Arc claw", "Torsion cannon + Hydraulic claw"])}]
	if definition == DESTROYERS:
		return [{"field": F_LOADOUT, "label": "Kataphron Destroyer Loadout", "choices": _choices(["standard", "grav-flamer", "plasma-phosphor", "plasma-flamer"], ["Heavy grav-cannon + Phosphor blaster", "Heavy grav-cannon + Cognis flamer", "Plasma culverin + Phosphor blaster", "Plasma culverin + Cognis flamer"])}]
	if definition == KASTELAN:
		return [{"field": F_LOADOUT, "label": "Kastelan Configuration", "choices": _choices(["standard", "mixed-fists-phosphor", "dual-phosphor", "heavy-phosphor-fists"], ["Twin fist + Incendine combustor", "Kastelan blaster + Fist", "Twin phosphor blaster + CCW", "Twin fist + Heavy phosphor"])}]
	if definition in [RANGERS, VANGUARD]:
		var base_name := "Galvanic rifle" if definition == RANGERS else "Radium carbine"
		return [{"field": F_LOADOUT, "label": "Skitarii Loadout", "choices": _choices(["standard", "alpha-pistol", "arc-rifle", "plasma-caliver", "transuranic-arquebus", "omnispex", "data-tether"], [base_name, "Alpha Mechanicus pistol + weapon", "Arc rifle", "Plasma caliver", "Transuranic arquebus", base_name + " + Omnispex", base_name + " + Data-tether"])}]
	if definition == INFILTRATORS:
		return [{"field": F_LOADOUT, "label": "Infiltrator Loadout", "choices": _choices(["standard", "flechette-taser"], ["Stubcarbine + Power weapon", "Flechette blaster + Taser goad"])}]
	if definition == RUSTSTALKERS:
		return [{"field": F_LOADOUT, "label": "Ruststalker Loadout", "choices": _choices(["standard", "transonic-blades", "blades-and-chordclaw"], ["Transonic razor & chordclaw", "Transonic blades", "Transonic blades & chordclaw"])}]
	if definition == IRONSTRIDERS:
		return [{"field": F_LOADOUT, "label": "Ballistarii Gun", "choices": _choices(["standard", "twin-cognis-lascannon"], ["Twin cognis autocannon", "Twin cognis lascannon (+10 pts)"])}]
	if definition == DUNECRAWLER:
		return [
			{"field": F_PRIMARY, "label": "Main Weapon", "choices": _choices(["eradication-beamer", "icarus-array", "neutron-laser", "twin-onager-heavy-phosphor-blaster"], ["Eradication beamer", "Icarus array + Daedalus missile", "Neutron laser + Cognis stubber", "Twin Onager phosphor blaster"])},
			{"field": F_SECONDARY, "label": "Additional Stubber", "choices": [{"id": false, "label": "None"}, {"id": true, "label": "Equipped"}]},
			{"field": F_EXTRA, "label": "Broad Spectrum Data-tether", "choices": [{"id": false, "label": "None"}, {"id": true, "label": "Equipped"}]},
		]
	if definition == MANIPULUS:
		return [{"field": F_PRIMARY, "label": "Weapon", "choices": _choices(["magnarail-lance", "transonic-cannon"], ["Magnarail lance", "Transonic cannon"])}]
	if definition == DISINTEGRATOR:
		return [{"field": F_PRIMARY, "label": "Turret Cannon", "choices": _choices(["belleros-energy-cannon", "ferrumite-cannon"], ["Belleros energy cannon", "Ferrumite cannon (+10 pts)"])}]
	if definition == SULPHURHOUNDS:
		return [{"field": F_LOADOUT, "label": "Sulphurhound Loadout", "choices": _choices(["standard", "phosphor-carbine"], ["Twin phosphor pistols", "Phosphor blast carbine + pistol"])}]
	if definition == RAIDERS:
		return [{"field": F_LOADOUT, "label": "Raider Wargear", "choices": _choices(["standard", "data-tether"], ["Galvanic carbine + Sabre", "Enhanced data-tether"])}]
	if definition in [TRANSVECTOR, STRATORAPTOR, FUSILAVE]:
		return [{"field": F_EXTRA, "label": "Aircraft Systems", "choices": _choices(["command-uplink", "chaff-launcher"], ["Command uplink", "Chaff launcher"])}]
	if definition == SKATROS:
		return [{"field": F_PRIMARY, "label": "Long Gun", "choices": _choices(["radium-jezzail", "skatros-transuranic-arquebus"], ["Radium jezzail", "Skatros transuranic arquebus"])}]
	if definition == SERVITORS:
		return [{"field": F_LOADOUT, "label": "Servitor Armament", "choices": _choices(["standard", "meltagun", "incendine-igniter", "heavy-arc-rifle"], ["Phosphor blaster", "Meltagun", "Incendine igniter", "Heavy arc rifle / Heavy bolter"])}]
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
	for index: int in range(models):
		if not valid_for_model(definition, loadout[index], models, index):
			return false
	return true

static func points(definition: String, loadout: Variant, models: int) -> int:
	if not supports(definition) or not valid_saved(definition, loadout, models):
		return 0
	if definition == DISINTEGRATOR and str(loadout.get(F_PRIMARY, "")) == "ferrumite-cannon":
		return 10
	if definition == IRONSTRIDERS and loadout is Array:
		var c := 0
		for row: Dictionary in loadout:
			if str(row.get(F_LOADOUT, "")) == "twin-cognis-lascannon": c += 10
		return c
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

	if definition == DOMINUS:
		ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY])))
		ranged.append(_weapon(slug, "ranged", str(equipment[F_SECONDARY])))
		melee.append(_weapon(slug, "melee", "omnissian-axe"))
	elif definition == BREACHERS:
		var c := str(equipment[F_LOADOUT])
		ranged.append(_weapon(slug, "ranged", "torsion-cannon" if "torsion" in c else "heavy-arc-rifle"))
		melee.append(_weapon(slug, "melee", "hydraulic-claw" if "hydraulic" in c else "arc-claw"))
	elif definition == DESTROYERS:
		var c := str(equipment[F_LOADOUT])
		ranged.append(_weapon(slug, "ranged", "kataphron-plasma-culverin" if "plasma" in c else "heavy-grav-cannon"))
		ranged.append(_weapon(slug, "ranged", "cognis-flamer" if "flamer" in c else "phosphor-blaster"))
		melee.append(_weapon(slug, "melee", "close-combat-weapon"))
	elif definition == KASTELAN:
		var c := str(equipment[F_LOADOUT])
		ranged.append(_weapon(slug, "ranged", "heavy-phosphor-blaster" if c == "heavy-phosphor-fists" else "incendine-combustor"))
		if c == "dual-phosphor":
			ranged.append(_weapon(slug, "ranged", "twin-kastelan-phosphor-blaster")); melee.append(_weapon(slug, "melee", "close-combat-weapon"))
		elif c == "mixed-fists-phosphor":
			ranged.append(_weapon(slug, "ranged", "kastelan-phosphor-blaster")); melee.append(_weapon(slug, "melee", "kastelan-fist"))
		else:
			melee.append(_weapon(slug, "melee", "twin-kastelan-fist"))
	elif definition in [RANGERS, VANGUARD]:
		var c := str(equipment[F_LOADOUT])
		if c == "alpha-pistol": ranged.append(_weapon(slug, "ranged", "mechanicus-pistol")); melee.append(_weapon(slug, "melee", "alpha-combat-weapon"))
		elif c in ["arc-rifle", "plasma-caliver", "transuranic-arquebus"]: ranged.append(_weapon(slug, "ranged", c)); melee.append(_weapon(slug, "melee", "close-combat-weapon"))
		else: ranged.append(_weapon(slug, "ranged", "galvanic-rifle" if definition == RANGERS else "radium-carbine")); melee.append(_weapon(slug, "melee", "close-combat-weapon"))
	elif definition == INFILTRATORS:
		if str(equipment[F_LOADOUT]) == "flechette-taser": ranged.append(_weapon(slug, "ranged", "flechette-blaster")); melee.append(_weapon(slug, "melee", "taser-goad"))
		else: ranged.append(_weapon(slug, "ranged", "stubcarbine")); melee.append(_weapon(slug, "melee", "power-weapon"))
	elif definition == RUSTSTALKERS:
		var c := str(equipment[F_LOADOUT])
		melee.append(_weapon(slug, "melee", "transonic-blades" if c == "transonic-blades" else ("transonic-blades-and-chordclaw" if c == "blades-and-chordclaw" else "transonic-razor-and-chordclaw")))
	elif definition == IRONSTRIDERS:
		ranged.append(_weapon(slug, "ranged", "twin-cognis-lascannon" if str(equipment[F_LOADOUT]) == "twin-cognis-lascannon" else "twin-cognis-autocannon"))
		melee.append(_weapon(slug, "melee", "ironstrider-feet"))
	elif definition == DUNECRAWLER:
		var p := str(equipment[F_PRIMARY])
		ranged.append(_weapon(slug, "ranged", p))
		if p == "icarus-array": ranged.append(_weapon(slug, "ranged", "daedalus-missile-launcher"))
		elif p == "neutron-laser" or bool(equipment[F_SECONDARY]): ranged.append(_weapon(slug, "ranged", "cognis-heavy-stubber"))
		melee.append(_weapon(slug, "melee", "dunecrawler-legs"))
	elif definition == MANIPULUS:
		ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY]))); melee.append(_weapon(slug, "melee", "omnissian-staff"))
	elif definition == DISINTEGRATOR:
		ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY]))); ranged.append(_weapon(slug, "ranged", "cognis-heavy-stubber")); ranged.append(_weapon(slug, "ranged", "disruptor-missile-launcher")); melee.append(_weapon(slug, "melee", "armoured-hull"))
	elif definition == SULPHURHOUNDS:
		ranged.append(_weapon(slug, "ranged", "sulphur-breath"))
		ranged.append(_weapon(slug, "ranged", "phosphor-blast-carbine" if str(equipment[F_LOADOUT]) == "phosphor-carbine" else "phosphor-pistol"))
		melee.append(_weapon(slug, "melee", "clawed-limbs"))
	elif definition == RAIDERS:
		ranged.append(_weapon(slug, "ranged", "galvanic-carbine")); melee.append(_weapon(slug, "melee", "cavalry-sabre-and-clawed-limbs"))
	elif definition in [TRANSVECTOR, STRATORAPTOR, FUSILAVE]:
		for wr: Dictionary in source.get("ranged", []): ranged.append(wr.duplicate(true))
		melee.append(_weapon(slug, "melee", "armoured-hull"))
	elif definition == SKATROS:
		ranged.append(_weapon(slug, "ranged", "mechanicus-pistol")); ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY]))); melee.append(_weapon(slug, "melee", "sydonian-feet"))
	elif definition == SERVITORS:
		var c := str(equipment[F_LOADOUT])
		if c in ["meltagun", "incendine-igniter", "heavy-arc-rifle"]: ranged.append(_weapon(slug, "ranged", c))
		else: ranged.append(_weapon(slug, "ranged", "phosphor-blaster"))
		melee.append(_weapon(slug, "melee", "servo-claw"))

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
	unit.adeptus_mechanicus_saved_equipment_locked = true
