extends RefCounted
## Persistent 11e saved equipment options for all 29 option-bearing Chaos Space Marines datasheets.

const Profiles = preload("res://scripts/edition_11/current_reference_chaos_space_marines_profiles.gd")

const PREFIX := "40kdc:11e:chaos-space-marines:"
const CHAOS_LORD := PREFIX + "chaos-lord"
const CHAOS_LORD_TERMI := PREFIX + "chaos-lord-in-terminator-armour"
const SORCERER_TERMI := PREFIX + "chaos-space-marines-sorcerer-in-terminator-armour"
const CULTIST_MOB := PREFIX + "cultist-mob"
const TERMINATORS := PREFIX + "chaos-terminator-squad"
const CHOSEN := PREFIX + "chosen"
const POSSESSED := PREFIX + "possessed"
const HELBRUTE := PREFIX + "chaos-space-marines-helbrute"
const RHINO := PREFIX + "chaos-space-marines-chaos-rhino"
const BIKERS := PREFIX + "chaos-bikers"
const RAPTORS := PREFIX + "raptors"
const HELDRAKE := PREFIX + "chaos-space-marines-heldrake"
const LAND_RAIDER := PREFIX + "chaos-space-marines-chaos-land-raider"
const PREDATOR_DESTRUCTOR := PREFIX + "chaos-space-marines-chaos-predator-destructor"
const VINDICATOR := PREFIX + "chaos-space-marines-chaos-vindicator"
const HAVOCS := PREFIX + "havocs"
const FORGEFIEND := PREFIX + "chaos-space-marines-forgefiend"
const MAULERFIEND := PREFIX + "chaos-space-marines-maulerfiend"
const DEFILER := PREFIX + "chaos-space-marines-defiler"
const LORD_OF_SKULLS := PREFIX + "chaos-space-marines-khorne-lord-of-skulls"
const DISCORDANT := PREFIX + "lord-discordant-on-helstalker"
const FELLGOR := PREFIX + "fellgor-beastmen"
const LEGIONARIES := PREFIX + "legionaries"
const PREDATOR_ANNIHILATOR := PREFIX + "chaos-space-marines-chaos-predator-annihilator"
const TRAITOR_GUARDSMEN := PREFIX + "traitor-guardsmen-squad"
const CHAOS_LORD_JUMP := PREFIX + "chaos-lord-with-jump-pack"
const NEMESIS_CLAW := PREFIX + "nemesis-claw"
const RED_CORSAIRS := PREFIX + "red-corsairs-raiders"
const REAVE_CAPTAIN := PREFIX + "red-corsairs-reave-captain"

const ALL_SUPPORTED := [
	CHAOS_LORD, CHAOS_LORD_TERMI, SORCERER_TERMI, CULTIST_MOB, TERMINATORS, CHOSEN, POSSESSED,
	HELBRUTE, RHINO, BIKERS, RAPTORS, HELDRAKE, LAND_RAIDER, PREDATOR_DESTRUCTOR, VINDICATOR,
	HAVOCS, FORGEFIEND, MAULERFIEND, DEFILER, LORD_OF_SKULLS, DISCORDANT, FELLGOR, LEGIONARIES,
	PREDATOR_ANNIHILATOR, TRAITOR_GUARDSMEN, CHAOS_LORD_JUMP, NEMESIS_CLAW, RED_CORSAIRS, REAVE_CAPTAIN,
]

const MODEL_SCOPED := [
	CULTIST_MOB, TERMINATORS, CHOSEN, POSSESSED, BIKERS, RAPTORS, HAVOCS, FELLGOR,
	LEGIONARIES, TRAITOR_GUARDSMEN, NEMESIS_CLAW, RED_CORSAIRS,
]

const F_LOADOUT := "csm_loadout"
const F_PRIMARY := "csm_primary"
const F_SECONDARY := "csm_secondary"
const F_EXTRA := "csm_extra"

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
	if definition == CHAOS_LORD: return {F_PRIMARY: "plasma-pistol", F_SECONDARY: "daemon-hammer"}
	if definition == CHAOS_LORD_TERMI: return {F_LOADOUT: "combi-exalted"}
	if definition == SORCERER_TERMI: return {F_PRIMARY: "combi-bolter", F_EXTRA: false}
	if definition in [CHAOS_LORD_JUMP, REAVE_CAPTAIN]: return {F_PRIMARY: "bolt-pistol", F_SECONDARY: "accursed-weapon" if definition == CHAOS_LORD_JUMP else "power-sword"}
	if definition == HELBRUTE: return {F_PRIMARY: "multi-melta", F_SECONDARY: "missile-launcher"}
	if definition in [RHINO, LAND_RAIDER, VINDICATOR]: return {F_PRIMARY: "combi-bolter", F_EXTRA: false}
	if definition in [PREDATOR_DESTRUCTOR, PREDATOR_ANNIHILATOR]: return {F_PRIMARY: "heavy-bolter", F_SECONDARY: "combi-bolter", F_EXTRA: false}
	if definition == HELDRAKE: return {F_PRIMARY: "hades-autocannon"}
	if definition == FORGEFIEND: return {F_PRIMARY: "hades-autocannon", F_SECONDARY: "forgefiend-jaws"}
	if definition == MAULERFIEND: return {F_PRIMARY: "lasher-tendrils"}
	if definition == DEFILER: return {F_PRIMARY: "hades-battle-cannon", F_SECONDARY: "excruciator-cannon", F_EXTRA: "baleflamer-missile"}
	if definition == LORD_OF_SKULLS: return {F_PRIMARY: "gorestorm-cannon", F_SECONDARY: "hades-gatling-cannon"}
	if definition == DISCORDANT: return {F_PRIMARY: "helstalker-autocannon", F_SECONDARY: "techno-virus-injector"}
	if definition == POSSESSED: return {F_EXTRA: false}
	return {F_LOADOUT: "standard"}

static func defaults_for_model(definition: String, models: int, model_index: int) -> Dictionary:
	if not supports(definition) or not _valid_models_for(definition, models) or model_index < 0 or model_index >= models: return {}
	return defaults(definition)

static func role(definition: String, models: int, model_index: int) -> String:
	if not supports(definition) or not _valid_models_for(definition, models) or model_index < 0 or model_index >= models: return ""
	if model_index == 0 and is_model_scoped(definition) and definition != POSSESSED: return "champion"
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
	if definition == CHAOS_LORD:
		return [
			{"field": F_PRIMARY, "label": "Pistol / Offhand", "choices": _choices(["plasma-pistol", "power-fist"], ["Plasma pistol", "Power fist"])},
			{"field": F_SECONDARY, "label": "Melee Weapon", "choices": _choices(["daemon-hammer", "accursed-weapon", "astartes-chainblade"], ["Daemon hammer", "Accursed weapon", "Astartes chainsword"])},
		]
	if definition == CHAOS_LORD_TERMI:
		return [{"field": F_LOADOUT, "label": "Terminator Loadout", "choices": _choices(["combi-exalted", "combi-weapon-exalted", "combi-fist", "combi-chainfist", "paired-claws"], ["Combi-bolter & exalted weapon", "Combi-weapon & exalted weapon", "Combi-weapon & power fist", "Combi-weapon & chainfist", "Paired accursed weapons"])}]
	if definition == SORCERER_TERMI:
		return [
			{"field": F_PRIMARY, "label": "Combi Armament", "choices": _choices(["combi-bolter", "combi-weapon"], ["Combi-bolter", "Combi-weapon"])},
			{"field": F_EXTRA, "label": "Chaos Familiar", "choices": [{"id": false, "label": "None"}, {"id": true, "label": "Chaos familiar"}]},
		]
	if definition == CHAOS_LORD_JUMP:
		return [
			{"field": F_PRIMARY, "label": "Ranged / Claws", "choices": _choices(["bolt-pistol", "plasma-pistol", "twin-lightning-claws"], ["Bolt pistol", "Plasma pistol", "Twin lightning claws package"])},
			{"field": F_SECONDARY, "label": "Melee Weapon", "choices": _choices(["accursed-weapon", "power-fist"], ["Accursed weapon", "Power fist"])},
		]
	if definition == REAVE_CAPTAIN:
		return [
			{"field": F_PRIMARY, "label": "Pistol", "choices": _choices(["bolt-pistol", "plasma-pistol"], ["Bolt pistol", "Plasma pistol"])},
			{"field": F_SECONDARY, "label": "Melee Weapon", "choices": _choices(["power-sword", "power-maul"], ["Power sword", "Power maul"])},
		]
	if definition == CULTIST_MOB:
		return [{"field": F_LOADOUT, "label": "Pistol", "choices": _choices(["standard", "bolt-pistol"], ["Autopistol", "Bolt pistol (Champion)"])}]
	if definition == TERMINATORS:
		return [{"field": F_LOADOUT, "label": "Terminator Wargear", "choices": _choices(["standard", "combi-weapon", "power-fist", "chainfist", "heavy-flamer", "reaper-autocannon", "paired-accursed-weapons"], ["Combi-bolter & accursed weapon", "Combi-weapon & accursed weapon", "Combi-weapon & power fist", "Combi-weapon & chainfist", "Heavy flamer (1/5)", "Reaper autocannon (1/5)", "Paired accursed weapons (1/5)"])}]
	if definition == CHOSEN:
		return [{"field": F_LOADOUT, "label": "Chosen Loadout", "choices": _choices(["standard", "combi-plasma", "power-fist", "paired-accursed-weapons"], ["Boltgun & accursed weapon", "Combi-weapon & plasma pistol", "Boltgun & power fist", "Paired accursed weapons"])}]
	if definition == POSSESSED:
		return [{"field": F_EXTRA, "label": "Chaos Icon", "choices": [{"id": false, "label": "None"}, {"id": true, "label": "Chaos icon"}]}]
	if definition == HELBRUTE:
		return [
			{"field": F_PRIMARY, "label": "Right Arm", "choices": _choices(["multi-melta", "helbrute-plasma-cannon", "twin-autocannon", "twin-heavy-bolter", "twin-lascannon", "helbrute-fist-bolter", "helbrute-fist-flamer"], ["Multi-melta", "Helbrute plasma cannon", "Twin autocannon", "Twin heavy bolter", "Twin lascannon", "Helbrute fist + combi-bolter", "Helbrute fist + heavy flamer"])},
			{"field": F_SECONDARY, "label": "Left Arm", "choices": _choices(["missile-launcher", "helbrute-fist-bolter", "helbrute-fist-flamer", "helbrute-hammer", "power-scourge"], ["Missile launcher", "Helbrute fist + combi-bolter", "Helbrute fist + heavy flamer", "Helbrute hammer", "Power scourge"])},
		]
	if definition in [RHINO, LAND_RAIDER, VINDICATOR]:
		return [
			{"field": F_PRIMARY, "label": "Pintle Mount", "choices": _choices(["combi-bolter", "combi-weapon"], ["Combi-bolter", "Combi-weapon"])},
			{"field": F_EXTRA, "label": "Havoc Launcher", "choices": [{"id": false, "label": "None"}, {"id": true, "label": "Havoc launcher"}]},
		]
	if definition in [PREDATOR_DESTRUCTOR, PREDATOR_ANNIHILATOR]:
		return [
			{"field": F_PRIMARY, "label": "Sponsons", "choices": _choices(["heavy-bolter", "lascannon"], ["2 Heavy bolters", "2 Lascannons"])},
			{"field": F_SECONDARY, "label": "Pintle Mount", "choices": _choices(["combi-bolter", "combi-weapon"], ["Combi-bolter", "Combi-weapon"])},
			{"field": F_EXTRA, "label": "Havoc Launcher", "choices": [{"id": false, "label": "None"}, {"id": true, "label": "Havoc launcher"}]},
		]
	if definition == HELDRAKE:
		return [{"field": F_PRIMARY, "label": "Maw Weapon", "choices": _choices(["hades-autocannon", "baleflamer"], ["Hades autocannon", "Baleflamer"])}]
	if definition == FORGEFIEND:
		return [
			{"field": F_PRIMARY, "label": "Arm Cannons", "choices": _choices(["hades-autocannon", "ectoplasma-cannon"], ["2 Hades autocannons", "2 Ectoplasma cannons (+10 pts)"])},
			{"field": F_SECONDARY, "label": "Head / Jaws", "choices": _choices(["forgefiend-jaws", "ectoplasma-cannon"], ["Forgefiend jaws", "Ectoplasma cannon + limbs (+5 pts)"])},
		]
	if definition == MAULERFIEND:
		return [{"field": F_PRIMARY, "label": "Auxiliary System", "choices": _choices(["lasher-tendrils", "magma-cutters"], ["Lasher tendrils", "2 Magma cutters"])}]
	if definition == DEFILER:
		return [
			{"field": F_PRIMARY, "label": "Turret Cannon", "choices": _choices(["hades-battle-cannon", "ectoplasma-destructor"], ["Hades battle cannon", "Ectoplasma destructor"])},
			{"field": F_SECONDARY, "label": "Secondary Gun", "choices": _choices(["excruciator-cannon", "magma-cutters"], ["Excruciator cannon", "2 Magma cutters"])},
			{"field": F_EXTRA, "label": "Hull Hardpoints", "choices": _choices(["baleflamer-missile", "hades-lascannon", "heavy-reaper-autocannon", "both-paid"], ["Heavy baleflamer & missile launcher", "Hades lascannon (+15 pts)", "Heavy reaper autocannon (+15 pts)", "Lascannon + Reaper autocannon (+30 pts)"])},
		]
	if definition == LORD_OF_SKULLS:
		return [
			{"field": F_PRIMARY, "label": "Belly Cannon", "choices": _choices(["gorestorm-cannon", "daemongore-cannon", "ichor-cannon"], ["Gorestorm cannon", "Daemongore cannon", "Ichor cannon"])},
			{"field": F_SECONDARY, "label": "Arm Cannon", "choices": _choices(["hades-gatling-cannon", "skullhurler"], ["Hades gatling cannon", "Skullhurler"])},
		]
	if definition == DISCORDANT:
		return [
			{"field": F_PRIMARY, "label": "Helstalker Cannon", "choices": _choices(["helstalker-autocannon", "baleflamer"], ["Helstalker autocannon", "Baleflamer"])},
			{"field": F_SECONDARY, "label": "Secondary Weapon", "choices": _choices(["techno-virus-injector", "magma-cutter"], ["Techno-virus injector", "Magma cutter"])},
		]
	if definition == HAVOCS:
		return [{"field": F_LOADOUT, "label": "Havoc Weapon", "choices": _choices(["standard", "havoc-lascannon", "havoc-reaper-chaincannon", "havoc-heavy-bolter", "havoc-missile-launcher", "champion-plasma-fist"], ["Havoc autocannon", "Havoc lascannon", "Havoc reaper chaincannon", "Havoc heavy bolter", "Havoc missile launcher", "Champion: plasma pistol + power fist"])}]
	if definition == BIKERS:
		return [{"field": F_LOADOUT, "label": "Biker Loadout", "choices": _choices(["standard", "chainsword", "meltagun", "plasma-gun", "flamer", "champion-fist"], ["Combi-bolter & bolt pistol", "Combi-bolter & Astartes chainsword", "Combi-bolter & meltagun", "Combi-bolter & plasma gun", "Combi-bolter & flamer", "Champion: plasma pistol & power fist"])}]
	if definition in [RAPTORS, LEGIONARIES, NEMESIS_CLAW]:
		return [{"field": F_LOADOUT, "label": "Squad Marine Loadout", "choices": _choices(["standard", "melee-chainsword", "heavy-melee", "meltagun", "plasma-gun", "flamer", "champion-plasma-fist"], ["Standard", "Astartes chainsword", "Heavy melee / Accursed", "Meltagun", "Plasma gun", "Flamer", "Champion: plasma pistol & power fist"])}]
	if definition == FELLGOR:
		return [{"field": F_LOADOUT, "label": "Beastman Loadout", "choices": _choices(["standard", "great-weapon", "corrupted-stave", "champion-plasma"], ["Autopistol & close combat weapon", "Great weapon", "Corrupted stave", "Champion: plasma pistol & chainsword"])}]
	if definition == TRAITOR_GUARDSMEN:
		return [{"field": F_LOADOUT, "label": "Guardsman Loadout", "choices": _choices(["standard", "meltagun", "plasma-gun", "flamer", "grenade-launcher", "sergeant-power"], ["Lasgun", "Meltagun", "Plasma gun", "Flamer", "Cultist grenade launcher", "Sergeant: boltgun & power weapon"])}]
	if definition == RED_CORSAIRS:
		return [{"field": F_LOADOUT, "label": "Raider Loadout", "choices": _choices(["standard", "meltagun", "power-fist", "champion-hand-flamer"], ["Boltgun & reaver's blade", "Meltagun", "Power fist", "Champion: hand flamer"])}]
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
	if not supports(definition) or not equipment is Dictionary or not _valid_models_for(definition, models): return false
	if model_index < 0 or model_index >= models: return false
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
	if definition == FORGEFIEND:
		return (10 if str(loadout.get(F_PRIMARY, "")) == "ectoplasma-cannon" else 0) + (5 if str(loadout.get(F_SECONDARY, "")) == "ectoplasma-cannon" else 0)
	if definition == DEFILER:
		var ex := str(loadout.get(F_EXTRA, ""))
		return 30 if ex == "both-paid" else (15 if ex in ["hades-lascannon", "heavy-reaper-autocannon"] else 0)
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

	if definition == CHAOS_LORD:
		var p := str(equipment[F_PRIMARY])
		var s := str(equipment[F_SECONDARY])
		if p == "plasma-pistol": ranged.append(_weapon(slug, "ranged", "plasma-pistol"))
		else: melee.append(_weapon(slug, "melee", "power-fist"))
		melee.append(_weapon(slug, "melee", s))
	elif definition == CHAOS_LORD_TERMI:
		var c := str(equipment[F_LOADOUT])
		if c == "paired-claws": melee.append(_weapon(slug, "melee", "paired-accursed-weapons"))
		else:
			ranged.append(_weapon(slug, "ranged", "combi-bolter" if c == "combi-exalted" else "combi-weapon"))
			melee.append(_weapon(slug, "melee", "power-fist" if c == "combi-fist" else ("chainfist" if c == "combi-chainfist" else "exalted-weapon")))
	elif definition == SORCERER_TERMI:
		ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY])))
		ranged.append(_weapon(slug, "ranged", "infernal-gaze"))
		melee.append(_weapon(slug, "melee", "force-weapon"))
	elif definition == CHAOS_LORD_JUMP:
		if str(equipment[F_PRIMARY]) == "twin-lightning-claws": melee.append(_weapon(slug, "melee", "twin-lightning-claws"))
		else: ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY]))); melee.append(_weapon(slug, "melee", str(equipment[F_SECONDARY])))
	elif definition == REAVE_CAPTAIN:
		ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY]))); melee.append(_weapon(slug, "melee", str(equipment[F_SECONDARY])))
	elif definition == CULTIST_MOB:
		ranged.append(_weapon(slug, "ranged", "bolt-pistol" if str(equipment[F_LOADOUT]) == "bolt-pistol" else "autopistol"))
		melee.append(_weapon(slug, "melee", "brutal-assault-weapon"))
	elif definition == TERMINATORS:
		var c := str(equipment[F_LOADOUT])
		if c == "paired-accursed-weapons": melee.append(_weapon(slug, "melee", "paired-accursed-weapons"))
		else:
			ranged.append(_weapon(slug, "ranged", c if c in ["combi-weapon", "heavy-flamer", "reaper-autocannon"] else "combi-bolter"))
			melee.append(_weapon(slug, "melee", c if c in ["power-fist", "chainfist"] else "accursed-weapon"))
	elif definition == CHOSEN:
		var c := str(equipment[F_LOADOUT])
		if c == "paired-accursed-weapons": ranged.append(_weapon(slug, "ranged", "bolt-pistol")); melee.append(_weapon(slug, "melee", "paired-accursed-weapons"))
		elif c == "combi-plasma": ranged.append(_weapon(slug, "ranged", "plasma-pistol")); ranged.append(_weapon(slug, "ranged", "combi-weapon")); melee.append(_weapon(slug, "melee", "accursed-weapon"))
		else: ranged.append(_weapon(slug, "ranged", "bolt-pistol")); ranged.append(_weapon(slug, "ranged", "boltgun")); melee.append(_weapon(slug, "melee", "power-fist" if c == "power-fist" else "accursed-weapon"))
	elif definition == POSSESSED:
		melee.append(_weapon(slug, "melee", "hideous-mutations"))
	elif definition == HELBRUTE:
		for w_id: String in [str(equipment[F_PRIMARY]), str(equipment[F_SECONDARY])]:
			if w_id in ["helbrute-fist-bolter", "helbrute-fist-flamer"]:
				ranged.append(_weapon(slug, "ranged", "heavy-flamer" if w_id == "helbrute-fist-flamer" else "combi-bolter"))
				melee.append(_weapon(slug, "melee", "helbrute-fist"))
			elif w_id in ["helbrute-hammer", "power-scourge"]: melee.append(_weapon(slug, "melee", w_id))
			else: ranged.append(_weapon(slug, "ranged", w_id))
		if melee.is_empty(): melee.append(_weapon(slug, "melee", "close-combat-weapon"))
	elif definition in [RHINO, LAND_RAIDER, VINDICATOR]:
		for wr: Dictionary in source.get("ranged", []):
			if str(wr.get("id", "")) not in ["combi-bolter", "combi-weapon", "havoc-launcher"]: ranged.append(wr.duplicate(true))
		ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY])))
		if bool(equipment[F_EXTRA]): ranged.append(_weapon(slug, "ranged", "havoc-launcher"))
		melee.append(_weapon(slug, "melee", "armoured-tracks"))
	elif definition in [PREDATOR_DESTRUCTOR, PREDATOR_ANNIHILATOR]:
		ranged.append(_weapon(slug, "ranged", "predator-autocannon" if definition == PREDATOR_DESTRUCTOR else "predator-twin-lascannon"))
		ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY])))
		ranged.append(_weapon(slug, "ranged", str(equipment[F_SECONDARY])))
		if bool(equipment[F_EXTRA]): ranged.append(_weapon(slug, "ranged", "havoc-launcher"))
		melee.append(_weapon(slug, "melee", "armoured-tracks"))
	elif definition == HELDRAKE:
		ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY]))); melee.append(_weapon(slug, "melee", "heldrake-claws"))
	elif definition == FORGEFIEND:
		ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY])))
		if str(equipment[F_SECONDARY]) == "ectoplasma-cannon":
			ranged.append(_weapon(slug, "ranged", "ectoplasma-cannon")); melee.append(_weapon(slug, "melee", "armoured-limbs"))
		else:
			melee.append(_weapon(slug, "melee", "forgefiend-jaws"))
	elif definition == MAULERFIEND:
		if str(equipment[F_PRIMARY]) == "magma-cutters": ranged.append(_weapon(slug, "ranged", "magma-cutters"))
		else: melee.append(_weapon(slug, "melee", "lasher-tendrils"))
		melee.append(_weapon(slug, "melee", "maulerfiend-fists"))
	elif definition == DEFILER:
		ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY]))); ranged.append(_weapon(slug, "ranged", str(equipment[F_SECONDARY])))
		var ex := str(equipment[F_EXTRA])
		if ex in ["hades-lascannon", "both-paid"]: ranged.append(_weapon(slug, "ranged", "hades-lascannon"))
		if ex in ["heavy-reaper-autocannon", "both-paid"]: ranged.append(_weapon(slug, "ranged", "heavy-reaper-autocannon"))
		if ex == "baleflamer-missile": ranged.append(_weapon(slug, "ranged", "heavy-baleflamer")); ranged.append(_weapon(slug, "ranged", "heavy-missile-launcher"))
		melee.append(_weapon(slug, "melee", "shearing-claws"))
	elif definition == LORD_OF_SKULLS:
		ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY]))); ranged.append(_weapon(slug, "ranged", str(equipment[F_SECONDARY]))); melee.append(_weapon(slug, "melee", "great-cleaver-of-khorne"))
	elif definition == DISCORDANT:
		ranged.append(_weapon(slug, "ranged", "bolt-pistol")); ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY])))
		if str(equipment[F_SECONDARY]) == "magma-cutter": ranged.append(_weapon(slug, "ranged", "magma-cutter"))
		else: melee.append(_weapon(slug, "melee", "techno-virus-injector"))
		melee.append(_weapon(slug, "melee", "bladed-limbs")); melee.append(_weapon(slug, "melee", "impaler-chainglaive"))
	elif definition == HAVOCS:
		var c := str(equipment[F_LOADOUT])
		if c == "champion-plasma-fist": ranged.append(_weapon(slug, "ranged", "plasma-pistol")); melee.append(_weapon(slug, "melee", "power-fist"))
		else: ranged.append(_weapon(slug, "ranged", "havoc-autocannon" if c == "standard" else c)); melee.append(_weapon(slug, "melee", "close-combat-weapon"))
	elif definition == BIKERS:
		var c := str(equipment[F_LOADOUT])
		ranged.append(_weapon(slug, "ranged", "combi-bolter"))
		if c == "champion-fist": ranged.append(_weapon(slug, "ranged", "plasma-pistol")); melee.append(_weapon(slug, "melee", "power-fist"))
		elif c in ["meltagun", "plasma-gun", "flamer"]: ranged.append(_weapon(slug, "ranged", c)); melee.append(_weapon(slug, "melee", "close-combat-weapon"))
		else: melee.append(_weapon(slug, "melee", "astartes-chainsword" if c == "chainsword" else "close-combat-weapon"))
	elif definition in [RAPTORS, LEGIONARIES, NEMESIS_CLAW]:
		var c := str(equipment[F_LOADOUT])
		if c == "champion-plasma-fist": ranged.append(_weapon(slug, "ranged", "plasma-pistol")); melee.append(_weapon(slug, "melee", "power-fist"))
		elif c in ["meltagun", "plasma-gun", "flamer"]: ranged.append(_weapon(slug, "ranged", "bolt-pistol")); ranged.append(_weapon(slug, "ranged", c)); melee.append(_weapon(slug, "melee", "close-combat-weapon"))
		elif c == "heavy-melee":
			ranged.append(_weapon(slug, "ranged", "bolt-pistol"))
			melee.append(_weapon(slug, "melee", "accursed-weapon" if definition == RAPTORS else ("nostraman-chainglaive" if definition == NEMESIS_CLAW else "heavy-melee-weapon")))
		else:
			ranged.append(_weapon(slug, "ranged", "bolt-pistol" if definition == RAPTORS else "boltgun"))
			melee.append(_weapon(slug, "melee", "astartes-chainsword" if definition == RAPTORS or c == "melee-chainsword" else "close-combat-weapon"))
	elif definition == FELLGOR:
		var c := str(equipment[F_LOADOUT])
		if c == "champion-plasma": ranged.append(_weapon(slug, "ranged", "plasma-pistol")); melee.append(_weapon(slug, "melee", "chainsword"))
		else:
			ranged.append(_weapon(slug, "ranged", "autopistol"))
			melee.append(_weapon(slug, "melee", c if c in ["great-weapon", "corrupted-stave"] else "close-combat-weapon"))
	elif definition == TRAITOR_GUARDSMEN:
		var c := str(equipment[F_LOADOUT])
		if c == "sergeant-power": ranged.append(_weapon(slug, "ranged", "boltgun")); melee.append(_weapon(slug, "melee", "power-weapon"))
		elif c == "grenade-launcher": ranged.append(_weapon(slug, "ranged", "cultist-grenade-launcher")); melee.append(_weapon(slug, "melee", "close-combat-weapon"))
		else: ranged.append(_weapon(slug, "ranged", "lasgun" if c == "standard" else c)); melee.append(_weapon(slug, "melee", "close-combat-weapon"))
	elif definition == RED_CORSAIRS:
		var c := str(equipment[F_LOADOUT])
		if c == "champion-hand-flamer": ranged.append(_weapon(slug, "ranged", "hand-flamer")); melee.append(_weapon(slug, "melee", "reavers-blade"))
		elif c == "meltagun": ranged.append(_weapon(slug, "ranged", "meltagun")); melee.append(_weapon(slug, "melee", "reavers-blade"))
		else: ranged.append(_weapon(slug, "ranged", "boltgun")); melee.append(_weapon(slug, "melee", "power-fist" if c == "power-fist" else "reavers-blade"))

	if melee.has({}) or ranged.has({}): return
	unit.ranged_weapons = ranged
	unit.melee_weapons = melee
	unit.max_wounds = int(source.stats.wounds)
	unit.wounds = unit.max_wounds
	unit.defense = {"toughness": int(source.stats.toughness), "save_target": int(source.stats.save_target), "invulnerable_target": int(source.stats.get("invulnerable_target", 0))}
	for field: String in equipment:
		unit[field] = equipment[field]
	unit.saved_model_equipment = equipment.duplicate(true)
	unit.chaos_space_marines_saved_equipment_locked = true
