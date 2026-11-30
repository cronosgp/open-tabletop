extends RefCounted
## Persistent, source-bounded model equipment for Chaos Knights App v1.2 profiles (8 option-bearing sheets).
const Profiles = preload("res://scripts/edition_11/current_reference_chaos_knights_profiles.gd")

const KNIGHT_DESPOILER := "40kdc:11e:chaos-knights:knight-despoiler"
const KNIGHT_TYRANT := "40kdc:11e:chaos-knights:knight-tyrant"
const KNIGHT_DESECRATOR := "40kdc:11e:chaos-knights:knight-desecrator"
const WAR_DOG_EXECUTIONER := "40kdc:11e:chaos-knights:war-dog-executioner"
const WAR_DOG_STALKER := "40kdc:11e:chaos-knights:war-dog-stalker"
const WAR_DOG_KARNIVORE := "40kdc:11e:chaos-knights:war-dog-karnivore"
const WAR_DOG_BRIGAND := "40kdc:11e:chaos-knights:war-dog-brigand"
const WAR_DOG_HUNTSMAN := "40kdc:11e:chaos-knights:war-dog-huntsman"

const DESPOILER_PINTLE_FIELD := "ck_despoiler_pintle"
const DESPOILER_LEFT_FIELD := "ck_despoiler_left_arm"
const DESPOILER_RIGHT_FIELD := "ck_despoiler_right_arm"
const DESPOILER_CARAPACE_FIELD := "ck_despoiler_carapace"
const TYRANT_PRIMARY_FIELD := "ck_tyrant_primary"
const TYRANT_CARAPACE_FIELD := "ck_tyrant_carapace"
const DESECRATOR_MELEE_FIELD := "ck_desecrator_melee"
const EXECUTIONER_PINTLE_FIELD := "ck_executioner_pintle"
const STALKER_RANGED_FIELD := "ck_stalker_ranged"
const STALKER_PINTLE_FIELD := "ck_stalker_pintle"
const STALKER_MELEE_FIELD := "ck_stalker_melee"
const KARNIVORE_PINTLE_FIELD := "ck_karnivore_pintle"
const BRIGAND_PINTLE_FIELD := "ck_brigand_pintle"
const HUNTSMAN_PINTLE_FIELD := "ck_huntsman_pintle"

static func supports(definition: String) -> bool:
	return definition in [
		KNIGHT_DESPOILER, KNIGHT_TYRANT, KNIGHT_DESECRATOR,
		WAR_DOG_EXECUTIONER, WAR_DOG_STALKER, WAR_DOG_KARNIVORE, WAR_DOG_BRIGAND, WAR_DOG_HUNTSMAN
	]

static func is_model_scoped(_definition: String) -> bool:
	return false

static func _identity(definition: String) -> String:
	return definition.get_slice(":", 3)

static func _size_supported(definition: String, models: int) -> bool:
	return supports(definition) and models == 1

static func defaults(definition: String) -> Dictionary:
	if definition == KNIGHT_DESPOILER:
		return {
			DESPOILER_PINTLE_FIELD: "daemonbreath-meltagun",
			DESPOILER_LEFT_FIELD: "reaper-chainsword",
			DESPOILER_RIGHT_FIELD: "warpstrike-claw",
			DESPOILER_CARAPACE_FIELD: "none",
		}
	if definition == KNIGHT_TYRANT:
		return {TYRANT_PRIMARY_FIELD: "volcano-ectoplasma", TYRANT_CARAPACE_FIELD: "two-gheiststrike"}
	if definition == KNIGHT_DESECRATOR:
		return {DESECRATOR_MELEE_FIELD: "reaper-chainsword"}
	if definition == WAR_DOG_EXECUTIONER:
		return {EXECUTIONER_PINTLE_FIELD: "diabolus-heavy-stubber"}
	if definition == WAR_DOG_STALKER:
		return {STALKER_RANGED_FIELD: "avenger-chaincannon", STALKER_PINTLE_FIELD: "diabolus-heavy-stubber", STALKER_MELEE_FIELD: "slaughterclaw"}
	if definition == WAR_DOG_KARNIVORE:
		return {KARNIVORE_PINTLE_FIELD: "diabolus-heavy-stubber"}
	if definition == WAR_DOG_BRIGAND:
		return {BRIGAND_PINTLE_FIELD: "diabolus-heavy-stubber"}
	if definition == WAR_DOG_HUNTSMAN:
		return {HUNTSMAN_PINTLE_FIELD: "diabolus-heavy-stubber"}
	return {}

static func defaults_for_model(definition: String, _models: int, _model_index: int) -> Dictionary:
	return defaults(definition)

static func controls(definition: String) -> Array[Dictionary]:
	if definition == KNIGHT_DESPOILER:
		var arm_choices := [
			{"id": "daemonbreath-thermal-cannon", "label": "Daemonbreath Thermal Cannon"},
			{"id": "despoiler-gatling-heavy-darkflamer", "label": "Despoiler Gatling Cannon + Heavy Darkflamer (+25 pts)"},
			{"id": "despoiler-battle-heavy-stubber", "label": "Despoiler Battle Cannon + Diabolus Heavy Stubber (+10 pts)"},
		]
		var left_choices: Array = [{"id": "reaper-chainsword", "label": "Reaper Chainsword"}] + arm_choices
		var right_choices: Array = [{"id": "warpstrike-claw", "label": "Warpstrike Claw"}] + arm_choices
		return [
			{"field": DESPOILER_PINTLE_FIELD, "label": "Hull Weapon", "choices": [
				{"id": "daemonbreath-meltagun", "label": "Daemonbreath Meltagun"},
				{"id": "diabolus-heavy-stubber", "label": "Diabolus Heavy Stubber"},
			]},
			{"field": DESPOILER_LEFT_FIELD, "label": "Chainsword Arm", "choices": left_choices},
			{"field": DESPOILER_RIGHT_FIELD, "label": "Claw Arm", "choices": right_choices},
			{"field": DESPOILER_CARAPACE_FIELD, "label": "Optional Carapace", "choices": [
				{"id": "none", "label": "None"},
				{"id": "havoc-missile-pod", "label": "Havoc Missile Pod"},
				{"id": "ruinspear-rocket-pod", "label": "Ruinspear Rocket Pod"},
				{"id": "hellstorm-autocannons", "label": "Hellstorm Autocannons"},
			]},
		]
	if definition == KNIGHT_TYRANT:
		return [
			{"field": TYRANT_PRIMARY_FIELD, "label": "Primary Armament", "choices": [
				{"id": "volcano-ectoplasma", "label": "Brimstone Volcano Lance + Ectoplasma Decimator"},
				{"id": "darkflame-harpoon", "label": "Darkflame Cannon + Warpshock Harpoon"},
			]},
			{"field": TYRANT_CARAPACE_FIELD, "label": "Carapace Pair", "choices": [
				{"id": "two-gheiststrike", "label": "2 Gheiststrike Missiles + 1 Twin Desecrator Cannon"},
				{"id": "two-desecrator", "label": "1 Gheiststrike Missile + 2 Twin Desecrator Cannons"},
			]},
		]
	if definition == KNIGHT_DESECRATOR:
		return [{"field": DESECRATOR_MELEE_FIELD, "label": "Melee Weapon", "choices": [
			{"id": "reaper-chainsword", "label": "Reaper Chainsword"},
			{"id": "warpstrike-claw", "label": "Warpstrike Claw"},
		]}]
	if definition in [WAR_DOG_EXECUTIONER, WAR_DOG_HUNTSMAN]:
		var field := EXECUTIONER_PINTLE_FIELD if definition == WAR_DOG_EXECUTIONER else HUNTSMAN_PINTLE_FIELD
		return [{"field": field, "label": "Carapace Weapon", "choices": [
			{"id": "diabolus-heavy-stubber", "label": "Diabolus Heavy Stubber"},
			{"id": "daemonbreath-meltagun", "label": "Daemonbreath Meltagun"},
		]}]
	if definition == WAR_DOG_STALKER:
		return [
			{"field": STALKER_RANGED_FIELD, "label": "Ranged Arm", "choices": [
				{"id": "avenger-chaincannon", "label": "Avenger Chaincannon"},
				{"id": "daemonbreath-spear", "label": "Daemonbreath Spear"},
			]},
			{"field": STALKER_PINTLE_FIELD, "label": "Carapace Weapon", "choices": [
				{"id": "diabolus-heavy-stubber", "label": "Diabolus Heavy Stubber"},
				{"id": "havoc-multi-launcher", "label": "Havoc Multi-launcher"},
			]},
			{"field": STALKER_MELEE_FIELD, "label": "Melee Arm", "choices": [
				{"id": "slaughterclaw", "label": "Slaughterclaw"},
				{"id": "reaper-chaintalon", "label": "Reaper Chaintalon"},
			]},
		]
	if definition in [WAR_DOG_KARNIVORE, WAR_DOG_BRIGAND]:
		var field := KARNIVORE_PINTLE_FIELD if definition == WAR_DOG_KARNIVORE else BRIGAND_PINTLE_FIELD
		return [{"field": field, "label": "Carapace Weapon", "choices": [
			{"id": "diabolus-heavy-stubber", "label": "Diabolus Heavy Stubber"},
			{"id": "havoc-multi-launcher", "label": "Havoc Multi-launcher"},
		]}]
	return []

static func role(definition: String, models: int, model_index: int) -> String:
	return "model" if _size_supported(definition, models) and model_index == 0 else ""

static func model_label(definition: String, models: int, model_index: int) -> String:
	if role(definition, models, model_index).is_empty(): return ""
	return str(Profiles.SOURCE_SHEETS.get(_identity(definition), {}).get("name", _identity(definition)))

static func controls_for_model(definition: String, models: int, model_index: int) -> Array[Dictionary]:
	return controls(definition) if not role(definition, models, model_index).is_empty() else []

static func valid(definition: String, equipment: Variant, models: int) -> bool:
	if not _size_supported(definition, models) or not equipment is Dictionary: return false
	var descriptors := controls(definition)
	if equipment.size() != descriptors.size(): return false
	for descriptor: Dictionary in descriptors:
		var field := str(descriptor.field)
		if not equipment.has(field) or not equipment[field] is String: return false
		var allowed: Array = descriptor.choices.map(func(c: Dictionary) -> String: return str(c.id))
		if str(equipment[field]) not in allowed: return false
	return true

static func valid_for_model(definition: String, equipment: Variant, models: int, model_index: int) -> bool:
	return not role(definition, models, model_index).is_empty() and valid(definition, equipment, models)

static func valid_saved(definition: String, loadout: Variant, models: int) -> bool:
	return valid(definition, loadout, models)

static func validate_entry(definition: String, models: int, selection: Variant) -> String:
	if not supports(definition): return "Unsupported Chaos Knights saved equipment profile."
	if not _size_supported(definition, models): return "Chaos Knights units contain exactly 1 model."
	if not valid(definition, selection, models): return "Invalid Chaos Knights equipment configuration."
	return ""

static func wargear_cost(definition: String, equipment: Dictionary) -> int:
	if definition != KNIGHT_DESPOILER: return 0
	var extra := 0
	for arm_field: String in [DESPOILER_LEFT_FIELD, DESPOILER_RIGHT_FIELD]:
		var choice := str(equipment.get(arm_field, ""))
		if choice == "despoiler-gatling-heavy-darkflamer":
			extra += 25
		elif choice == "despoiler-battle-heavy-stubber":
			extra += 10
	return extra

static func points(definition: String, loadout: Variant, models: int) -> int:
	if not valid_saved(definition, loadout, models): return 0
	return wargear_cost(definition, loadout)

static func _weapon(source: Dictionary, group: String, weapon_id: String) -> Dictionary:
	for w: Variant in source.get(group, []):
		if w is Dictionary and str(w.get("id", "")) == weapon_id:
			return w.duplicate(true)
	return {}

static func prepare(unit: Dictionary, definition: String, equipment: Dictionary, models: int, model_index: int) -> void:
	if not valid_for_model(definition, equipment, models, model_index): return
	var source := Profiles.profile(_identity(definition))
	if source.is_empty(): return
	var ranged: Array = []
	var melee: Array = []
	if definition == KNIGHT_DESPOILER:
		ranged.append(_weapon(source, "ranged", str(equipment[DESPOILER_PINTLE_FIELD])))
		for arm_choice: String in [str(equipment[DESPOILER_LEFT_FIELD]), str(equipment[DESPOILER_RIGHT_FIELD])]:
			if arm_choice in ["reaper-chainsword", "warpstrike-claw"]:
				melee.append(_weapon(source, "melee", arm_choice))
			elif arm_choice == "daemonbreath-thermal-cannon":
				ranged.append(_weapon(source, "ranged", "daemonbreath-thermal-cannon"))
			elif arm_choice == "despoiler-gatling-heavy-darkflamer":
				ranged.append(_weapon(source, "ranged", "despoiler-gatling-cannon"))
				ranged.append(_weapon(source, "ranged", "heavy-darkflamer"))
			elif arm_choice == "despoiler-battle-heavy-stubber":
				ranged.append(_weapon(source, "ranged", "despoiler-battle-cannon"))
				ranged.append(_weapon(source, "ranged", "diabolus-heavy-stubber"))
		var carapace := str(equipment[DESPOILER_CARAPACE_FIELD])
		if carapace != "none":
			ranged.append(_weapon(source, "ranged", carapace))
		melee.append(_weapon(source, "melee", "titanic-feet"))
	elif definition == KNIGHT_TYRANT:
		if str(equipment[TYRANT_PRIMARY_FIELD]) == "darkflame-harpoon":
			ranged.append(_weapon(source, "ranged", "darkflame-cannon"))
			ranged.append(_weapon(source, "ranged", "warpshock-harpoon"))
		else:
			ranged.append(_weapon(source, "ranged", "brimstone-volcano-lance"))
			ranged.append(_weapon(source, "ranged", "ectoplasma-decimator"))
		if str(equipment[TYRANT_CARAPACE_FIELD]) == "two-desecrator":
			ranged.append(_weapon(source, "ranged", "gheiststrike-missile-launcher"))
			ranged.append(_weapon(source, "ranged", "twin-desecrator-cannon"))
			ranged.append(_weapon(source, "ranged", "twin-desecrator-cannon"))
		else:
			ranged.append(_weapon(source, "ranged", "gheiststrike-missile-launcher"))
			ranged.append(_weapon(source, "ranged", "gheiststrike-missile-launcher"))
			ranged.append(_weapon(source, "ranged", "twin-desecrator-cannon"))
		ranged.append(_weapon(source, "ranged", "twin-daemonbreath-meltagun"))
		ranged.append(_weapon(source, "ranged", "twin-daemonbreath-meltagun"))
		melee.append(_weapon(source, "melee", "titanic-feet"))
	elif definition == KNIGHT_DESECRATOR:
		ranged.append(_weapon(source, "ranged", "desecrator-laser-destructor"))
		ranged.append(_weapon(source, "ranged", "diabolus-heavy-stubber"))
		melee.append(_weapon(source, "melee", str(equipment[DESECRATOR_MELEE_FIELD])))
	elif definition == WAR_DOG_EXECUTIONER:
		ranged.append(_weapon(source, "ranged", str(equipment[EXECUTIONER_PINTLE_FIELD])))
		ranged.append(_weapon(source, "ranged", "war-dog-autocannon"))
		ranged.append(_weapon(source, "ranged", "war-dog-autocannon"))
		melee.append(_weapon(source, "melee", "armoured-feet"))
	elif definition == WAR_DOG_STALKER:
		ranged.append(_weapon(source, "ranged", str(equipment[STALKER_RANGED_FIELD])))
		ranged.append(_weapon(source, "ranged", str(equipment[STALKER_PINTLE_FIELD])))
		melee.append(_weapon(source, "melee", str(equipment[STALKER_MELEE_FIELD])))
	elif definition == WAR_DOG_KARNIVORE:
		ranged.append(_weapon(source, "ranged", str(equipment[KARNIVORE_PINTLE_FIELD])))
		melee.append(_weapon(source, "melee", "reaper-chaintalon"))
		melee.append(_weapon(source, "melee", "slaughterclaw"))
	elif definition == WAR_DOG_BRIGAND:
		ranged.append(_weapon(source, "ranged", "avenger-chaincannon"))
		ranged.append(_weapon(source, "ranged", "daemonbreath-spear"))
		ranged.append(_weapon(source, "ranged", str(equipment[BRIGAND_PINTLE_FIELD])))
		melee.append(_weapon(source, "melee", "armoured-feet"))
	elif definition == WAR_DOG_HUNTSMAN:
		ranged.append(_weapon(source, "ranged", "daemonbreath-spear"))
		ranged.append(_weapon(source, "ranged", str(equipment[HUNTSMAN_PINTLE_FIELD])))
		melee.append(_weapon(source, "melee", "reaper-chaintalon"))
	unit.ranged_weapons = ranged
	unit.melee_weapons = melee
	unit.saved_model_equipment = equipment.duplicate(true)
	unit.chaos_knights_saved_equipment_locked = true
