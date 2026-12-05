extends RefCounted
## Persistent 11e saved equipment options for all 11 option-bearing Tyranids datasheets.

const Profiles = preload("res://scripts/edition_11/current_reference_tyranids_profiles.gd")

const PREFIX := "40kdc:11e:tyranids:"
const HIVE_TYRANT := PREFIX + "hive-tyrant"
const TERVIGON := PREFIX + "tervigon"
const TERMAGANTS := PREFIX + "termagants"
const RIPPER_SWARMS := PREFIX + "ripper-swarms"
const TYRANT_GUARD := PREFIX + "tyrant-guard"
const HIVE_GUARD := PREFIX + "hive-guard"
const HARPY := PREFIX + "harpy"
const CARNIFEXES := PREFIX + "carnifexes"
const TYRANNOFEX := PREFIX + "tyrannofex"
const WINGED_HIVE_TYRANT := PREFIX + "winged-hive-tyrant"
const WARRIORS_RANGED := PREFIX + "tyranid-warriors-with-ranged-bio-weapons"

const ALL_SUPPORTED := [
	HIVE_TYRANT, TERVIGON, TERMAGANTS, RIPPER_SWARMS, TYRANT_GUARD,
	HIVE_GUARD, HARPY, CARNIFEXES, TYRANNOFEX, WINGED_HIVE_TYRANT, WARRIORS_RANGED,
]

const MODEL_SCOPED := [TERMAGANTS, TYRANT_GUARD, HIVE_GUARD, CARNIFEXES, WARRIORS_RANGED]

const F_LOADOUT := "tyr_loadout"
const F_PRIMARY := "tyr_primary"
const F_SECONDARY := "tyr_secondary"
const F_EXTRA := "tyr_extra"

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
	if not supports(definition): return false
	var rec := Profiles.profile(_identity(definition))
	var sizes: Array = rec.get("construction_model_sizes", [])
	return models in sizes if not sizes.is_empty() else models == int(rec.get("models", 1))

static func defaults(definition: String) -> Dictionary:
	if definition in [HIVE_TYRANT, WINGED_HIVE_TYRANT]:
		return {F_PRIMARY: "monstrous-bonesword-and-lash-whip", F_SECONDARY: "monstrous-scything-talons"}
	if definition == TERVIGON:
		return {F_PRIMARY: "massive-scything-talons"}
	if definition == TERMAGANTS:
		return {F_LOADOUT: "fleshborer"}
	if definition == RIPPER_SWARMS:
		return {F_EXTRA: false}
	if definition == TYRANT_GUARD:
		return {F_LOADOUT: "scything-talons-and-rending-claws"}
	if definition == HIVE_GUARD:
		return {F_LOADOUT: "shockcannon"}
	if definition == HARPY:
		return {F_PRIMARY: "twin-stranglethorn-cannon"}
	if definition == CARNIFEXES:
		return {F_LOADOUT: "scything-talons", F_EXTRA: "none"}
	if definition == TYRANNOFEX:
		return {F_PRIMARY: "fleshborer-hive"}
	if definition == WARRIORS_RANGED:
		return {F_LOADOUT: "devourer"}
	return {}

static func defaults_for_model(definition: String, models: int, model_index: int) -> Dictionary:
	if not supports(definition) or not _valid_models_for(definition, models) or model_index < 0 or model_index >= models:
		return {}
	return defaults(definition)

static func role(definition: String, models: int, model_index: int) -> String:
	if not supports(definition) or not _valid_models_for(definition, models) or model_index < 0 or model_index >= models:
		return ""
	return _identity(definition)

static func model_label(definition: String, models: int, model_index: int) -> String:
	if role(definition, models, model_index).is_empty(): return ""
	var base := str(Profiles.profile(_identity(definition)).get("name", "Model"))
	return "%s %d" % [base, model_index + 1] if models > 1 else base

static func controls(definition: String) -> Array[Dictionary]:
	return controls_for_model(definition, 0, 0)

static func controls_for_model(definition: String, models: int, model_index: int) -> Array[Dictionary]:
	if models > 0 and role(definition, models, model_index).is_empty():
		var empty: Array[Dictionary] = []
		return empty
	if definition in [HIVE_TYRANT, WINGED_HIVE_TYRANT]:
		var sec := [{"id": "monstrous-scything-talons", "label": "Monstrous scything talons"}]
		if definition == HIVE_TYRANT:
			sec.append({"id": "heavy-venom-cannon", "label": "Heavy venom cannon"})
			sec.append({"id": "stranglethorn-cannon", "label": "Stranglethorn cannon"})
		else:
			sec = [{"id": "monstrous-scything-talons", "label": "Tyrant talons"}]
		return [
			{"field": F_PRIMARY, "label": "Primary Armament", "choices": _choices(["monstrous-bonesword-and-lash-whip", "monstrous-scything-talons", "heavy-venom-cannon", "stranglethorn-cannon"], ["Monstrous bonesword & lash whip", "Monstrous scything talons", "Heavy venom cannon", "Stranglethorn cannon"])},
			{"field": F_SECONDARY, "label": "Secondary Armament", "choices": sec},
		]
	if definition == TERVIGON:
		return [{"field": F_PRIMARY, "label": "Claw Bio-weapon", "choices": _choices(["massive-scything-talons", "massive-crushing-claws"], ["Massive scything talons", "Massive crushing claws"])}]
	if definition == TERMAGANTS:
		return [{"field": F_LOADOUT, "label": "Bio-weapon", "choices": _choices(["fleshborer", "termagant-devourer", "termagant-spinefists", "shardlauncher", "spike-rifle", "strangleweb"], ["Fleshborer", "Termagant devourer", "Termagant spinefists", "Shardlauncher (1/10)", "Spike rifle (1/10)", "Strangleweb (1/10)"])}]
	if definition == RIPPER_SWARMS:
		return [{"field": F_EXTRA, "label": "Spinemaws", "choices": [{"id": false, "label": "None"}, {"id": true, "label": "Spinemaws"}]}]
	if definition == TYRANT_GUARD:
		return [{"field": F_LOADOUT, "label": "Melee Bio-weapons", "choices": _choices(["scything-talons-and-rending-claws", "bone-cleaver-lash-whip-and-rending-claws", "crushing-claws-and-rending-claws"], ["Scything talons & rending claws", "Bone cleaver, lash whip & rending claws", "Crushing claws & rending claws"])}]
	if definition == HIVE_GUARD:
		return [{"field": F_LOADOUT, "label": "Ranged Bio-weapon", "choices": _choices(["shockcannon", "impaler-cannon"], ["Shockcannon", "Impaler cannon"])}]
	if definition == HARPY:
		return [{"field": F_PRIMARY, "label": "Wing Cannons", "choices": _choices(["twin-stranglethorn-cannon", "twin-heavy-venom-cannon"], ["Twin stranglethorn cannon", "Twin heavy venom cannon"])}]
	if definition == CARNIFEXES:
		return [
			{"field": F_LOADOUT, "label": "Arm Bio-weapons", "choices": _choices(["scything-talons", "heavy-venom-cannon", "stranglethorn-cannon", "deathspitters", "devourers", "crushing-claws"], ["Scything talons + Extra talons", "Heavy venom cannon + talons", "Stranglethorn cannon + talons", "Twin Deathspitters", "Twin Devourers", "Crushing claws + talons"])},
			{"field": F_EXTRA, "label": "Carapace Symbiotes", "choices": _choices(["none", "bio-plasma", "spine-banks", "both"], ["None", "Bio-plasma", "Spine banks", "Bio-plasma + Spine banks"])},
		]
	if definition == TYRANNOFEX:
		return [{"field": F_PRIMARY, "label": "Primary Bio-cannon", "choices": _choices(["fleshborer-hive", "acid-spray", "rupture-cannon"], ["Fleshborer hive", "Acid spray (+10 pts)", "Rupture cannon (+20 pts)"])}]
	if definition == WARRIORS_RANGED:
		return [{"field": F_LOADOUT, "label": "Ranged Bio-weapon", "choices": _choices(["devourer", "deathspitter", "spinefists", "barbed-strangler", "venom-cannon"], ["Devourer", "Deathspitter", "Spinefists", "Barbed strangler (1/3)", "Venom cannon (1/3)"])}]
	return []

static func _matches_descriptors(equipment: Dictionary, descriptors: Array[Dictionary]) -> bool:
	if equipment.size() != descriptors.size(): return false
	for descriptor: Dictionary in descriptors:
		var field := str(descriptor.field)
		if not equipment.has(field): return false
		var val: Variant = equipment[field]
		var matched := false
		for choice: Dictionary in descriptor.choices:
			if typeof(choice.id) == typeof(val) and choice.id == val:
				matched = true
				break
		if not matched: return false
	return true

static func valid_for_model(definition: String, equipment: Variant, models: int, model_index: int) -> bool:
	if not supports(definition) or not equipment is Dictionary or not _valid_models_for(definition, models):
		return false
	if model_index < 0 or model_index >= models: return false
	if definition == HIVE_TYRANT:
		var p := str(equipment.get(F_PRIMARY, ""))
		var s := str(equipment.get(F_SECONDARY, ""))
		if p in ["heavy-venom-cannon", "stranglethorn-cannon"] and s in ["heavy-venom-cannon", "stranglethorn-cannon"]:
			return false
	return _matches_descriptors(equipment, controls_for_model(definition, models, model_index))

static func valid(definition: String, equipment: Variant, models: int) -> bool:
	return false if is_model_scoped(definition) else valid_for_model(definition, equipment, models, 0)

static func valid_saved(definition: String, loadout: Variant, models: int) -> bool:
	if not supports(definition) or not _valid_models_for(definition, models): return false
	if not is_model_scoped(definition): return valid(definition, loadout, models)
	if not loadout is Array or loadout.size() != models: return false
	for index: int in range(models):
		if not valid_for_model(definition, loadout[index], models, index): return false
	return true

static func points(definition: String, loadout: Variant, models: int) -> int:
	if not supports(definition) or not valid_saved(definition, loadout, models): return 0
	if definition == TYRANNOFEX:
		var p := str(loadout.get(F_PRIMARY, ""))
		return 10 if p == "acid-spray" else (20 if p == "rupture-cannon" else 0)
	return 0

static func _weapon(slug: String, kind: String, weapon_id: String) -> Dictionary:
	return Profiles.additional_weapon(slug, kind, weapon_id)

static func prepare(unit: Dictionary, definition: String, equipment: Dictionary, models: int, model_index: int) -> void:
	var idx := 0 if model_index < 0 and not is_model_scoped(definition) else model_index
	if not valid_for_model(definition, equipment, models, idx): return
	var slug := _identity(definition)
	var source := Profiles.profile(slug)
	var ranged: Array[Dictionary] = []
	var melee: Array[Dictionary] = []

	if definition == HIVE_TYRANT:
		for w_id: String in [str(equipment[F_PRIMARY]), str(equipment[F_SECONDARY])]:
			if w_id in ["heavy-venom-cannon", "stranglethorn-cannon"]: ranged.append(_weapon(slug, "ranged", w_id))
			else: melee.append(_weapon(slug, "melee", w_id))
	elif definition == WINGED_HIVE_TYRANT:
		var p := str(equipment[F_PRIMARY])
		if p in ["heavy-venom-cannon", "stranglethorn-cannon"]: ranged.append(_weapon(slug, "ranged", p))
		else: melee.append(_weapon(slug, "melee", p))
		melee.append(_weapon(slug, "melee", "tyrant-talons"))
	elif definition == TERVIGON:
		ranged.append(_weapon(slug, "ranged", "stinger-salvoes"))
		melee.append(_weapon(slug, "melee", str(equipment[F_PRIMARY])))
	elif definition == TERMAGANTS:
		ranged.append(_weapon(slug, "ranged", str(equipment[F_LOADOUT])))
		melee.append(_weapon(slug, "melee", "chitinous-claws-and-teeth"))
	elif definition == RIPPER_SWARMS:
		if bool(equipment[F_EXTRA]): ranged.append(_weapon(slug, "ranged", "spinemaws"))
		melee.append(_weapon(slug, "melee", "chitinous-claws-and-teeth"))
	elif definition == TYRANT_GUARD:
		melee.append(_weapon(slug, "melee", str(equipment[F_LOADOUT])))
	elif definition == HIVE_GUARD:
		ranged.append(_weapon(slug, "ranged", str(equipment[F_LOADOUT])))
		melee.append(_weapon(slug, "melee", "chitinous-claws-and-teeth"))
	elif definition == HARPY:
		ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY])))
		ranged.append(_weapon(slug, "ranged", "stinger-salvoes"))
		melee.append(_weapon(slug, "melee", "scything-wings"))
	elif definition == CARNIFEXES:
		var c := str(equipment[F_LOADOUT])
		var ex := str(equipment[F_EXTRA])
		if c in ["heavy-venom-cannon", "stranglethorn-cannon"]:
			ranged.append(_weapon(slug, "ranged", c)); melee.append(_weapon(slug, "melee", "carnifex-scything-talons"))
		elif c == "deathspitters":
			ranged.append(_weapon(slug, "ranged", "deathspitters-with-slimer-maggots")); melee.append(_weapon(slug, "melee", "chitinous-claws-and-teeth"))
		elif c == "devourers":
			ranged.append(_weapon(slug, "ranged", "devourers-with-brainleech-worms")); melee.append(_weapon(slug, "melee", "chitinous-claws-and-teeth"))
		elif c == "crushing-claws":
			melee.append(_weapon(slug, "melee", "carnifex-crushing-claws")); melee.append(_weapon(slug, "melee", "carnifex-scything-talons"))
		else:
			melee.append(_weapon(slug, "melee", "carnifex-scything-talons")); melee.append(_weapon(slug, "melee", "carnifex-extra-scything-talons"))
		if ex in ["bio-plasma", "both"]: ranged.append(_weapon(slug, "ranged", "bio-plasma"))
		if ex in ["spine-banks", "both"]: ranged.append(_weapon(slug, "ranged", "spine-banks"))
	elif definition == TYRANNOFEX:
		ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY])))
		ranged.append(_weapon(slug, "ranged", "stinger-salvoes"))
		melee.append(_weapon(slug, "melee", "powerful-limbs"))
	elif definition == WARRIORS_RANGED:
		ranged.append(_weapon(slug, "ranged", str(equipment[F_LOADOUT])))
		melee.append(_weapon(slug, "melee", "tyranid-warrior-claws-and-talons"))

	if melee.has({}) or ranged.has({}): return
	unit.ranged_weapons = ranged
	unit.melee_weapons = melee
	unit.max_wounds = int(source.stats.wounds)
	unit.wounds = unit.max_wounds
	unit.defense = {"toughness": int(source.stats.toughness), "save_target": int(source.stats.save_target), "invulnerable_target": int(source.stats.get("invulnerable_target", 0))}
	for field: String in equipment:
		unit[field] = equipment[field]
	unit.saved_model_equipment = equipment.duplicate(true)
	unit.tyranids_saved_equipment_locked = true
