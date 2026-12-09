extends RefCounted
## Persistent 11e saved equipment options for all 28 option-bearing T'au Empire datasheets.

const Profiles = preload("res://scripts/edition_11/current_reference_tau_empire_profiles.gd")

const PREFIX := "40kdc:11e:tau-empire:"
const COLDSTAR := PREFIX + "commander-in-coldstar-battlesuit"
const ETHEREAL := PREFIX + "ethereal"
const FIREBLADE := PREFIX + "cadre-fireblade"
const STRIKE_TEAM := PREFIX + "strike-team"
const BREACHER_TEAM := PREFIX + "breacher-team"
const KROOT_CARNIVORES := PREFIX + "kroot-carnivores"
const KROOTOX_RIDERS := PREFIX + "krootox-riders"
const STEALTH_SUITS := PREFIX + "stealth-battlesuits"
const GHOSTKEEL := PREFIX + "ghostkeel-battlesuit"
const RIPTIDE := PREFIX + "riptide-battlesuit"
const PATHFINDER_TEAM := PREFIX + "pathfinder-team"
const PIRANHAS := PREFIX + "piranhas"
const DEVILFISH := PREFIX + "devilfish"
const RAZORSHARK := PREFIX + "razorshark-strike-fighter"
const SUN_SHARK := PREFIX + "sun-shark-bomber"
const VESPIDS := PREFIX + "vespid-stingwings"
const SKY_RAY := PREFIX + "sky-ray-gunship"
const HAMMERHEAD := PREFIX + "hammerhead-gunship"
const BROADSIDES := PREFIX + "broadside-battlesuits"
const STORMSURGE := PREFIX + "stormsurge"
const TIDEWALL := PREFIX + "tidewall-shieldline"
const ENFORCER := PREFIX + "commander-in-enforcer-battlesuit"
const FARSTALKERS := PREFIX + "kroot-farstalkers"
const SUNFORGE := PREFIX + "crisis-sunforge-battlesuits"
const FIREKNIFE := PREFIX + "crisis-fireknife-battlesuits"
const STARSCYTHE := PREFIX + "crisis-starscythe-battlesuits"
const WAR_SHAPER := PREFIX + "kroot-war-shaper"
const LONE_SPEAR := PREFIX + "kroot-lone-spear"

const ALL_SUPPORTED := [
	COLDSTAR, ETHEREAL, FIREBLADE, STRIKE_TEAM, BREACHER_TEAM, KROOT_CARNIVORES, KROOTOX_RIDERS,
	STEALTH_SUITS, GHOSTKEEL, RIPTIDE, PATHFINDER_TEAM, PIRANHAS, DEVILFISH, RAZORSHARK, SUN_SHARK,
	VESPIDS, SKY_RAY, HAMMERHEAD, BROADSIDES, STORMSURGE, TIDEWALL, ENFORCER, FARSTALKERS,
	SUNFORGE, FIREKNIFE, STARSCYTHE, WAR_SHAPER, LONE_SPEAR,
]

const MODEL_SCOPED := [
	STRIKE_TEAM, BREACHER_TEAM, KROOT_CARNIVORES, KROOTOX_RIDERS, STEALTH_SUITS, PATHFINDER_TEAM,
	PIRANHAS, VESPIDS, BROADSIDES, FARSTALKERS, SUNFORGE, FIREKNIFE, STARSCYTHE,
]

const F_LOADOUT := "tau_loadout"
const F_PRIMARY := "tau_primary"
const F_SECONDARY := "tau_secondary"
const F_DRONE := "tau_drone"
const F_SEEKER := "tau_seeker_missiles"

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
	if definition in [COLDSTAR, ENFORCER]:
		return {F_PRIMARY: "high-output-burst-cannon" if definition == COLDSTAR else "burst-cannon", F_SECONDARY: "fusion-blaster", F_DRONE: "none"}
	if definition == ETHEREAL:
		return {F_PRIMARY: false, F_DRONE: "none"}
	if definition == FIREBLADE:
		return {F_DRONE: "none"}
	if definition in [STRIKE_TEAM, BREACHER_TEAM, KROOT_CARNIVORES, KROOTOX_RIDERS, STEALTH_SUITS, PATHFINDER_TEAM, PIRANHAS, VESPIDS, BROADSIDES, FARSTALKERS, SUNFORGE, FIREKNIFE, STARSCYTHE]:
		return {F_LOADOUT: "standard"}
	if definition == GHOSTKEEL:
		return {F_PRIMARY: "fusion-collider", F_SECONDARY: "twin-tau-flamer"}
	if definition == RIPTIDE:
		return {F_PRIMARY: "heavy-burst-cannon", F_SECONDARY: "twin-plasma-rifle", F_DRONE: 0}
	if definition in [DEVILFISH, SKY_RAY]:
		return {F_SECONDARY: "twin-pulse-carbine" if definition == DEVILFISH else "twin-pulse-carbine", F_SEEKER: false}
	if definition == RAZORSHARK:
		return {F_PRIMARY: "accelerator-burst-cannon"}
	if definition == SUN_SHARK:
		return {F_PRIMARY: "missile-pod"}
	if definition == HAMMERHEAD:
		return {F_PRIMARY: "railgun", F_SECONDARY: "twin-pulse-carbine", F_SEEKER: false}
	if definition == STORMSURGE:
		return {F_PRIMARY: "pulse-driver-cannon", F_SECONDARY: "twin-tau-flamer"}
	if definition == TIDEWALL:
		return {F_PRIMARY: false}
	if definition == WAR_SHAPER:
		return {F_PRIMARY: "dart-bow-and-tri-blade"}
	if definition == LONE_SPEAR:
		return {F_PRIMARY: "kroot-long-gun"}
	return {}

static func defaults_for_model(definition: String, models: int, model_index: int) -> Dictionary:
	if models > 0 and role(definition, models, model_index).is_empty():
		return {}
	return defaults(definition)

static func role(definition: String, models: int, model_index: int) -> String:
	if not supports(definition) or not _valid_models_for(definition, models) or model_index < 0 or model_index >= models:
		return ""
	return "shasui" if model_index == 0 and definition in [STRIKE_TEAM, BREACHER_TEAM, STEALTH_SUITS, PATHFINDER_TEAM, KROOT_CARNIVORES, FARSTALKERS] else _identity(definition)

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
	if definition in [COLDSTAR, ENFORCER]:
		var base_w := "high-output-burst-cannon" if definition == COLDSTAR else "burst-cannon"
		return [
			{"field": F_PRIMARY, "label": "Primary Armament", "choices": _choices([base_w, "cyclic-ion-blaster", "fusion-blaster", "missile-pod", "plasma-rifle", "tau-flamer"], ["Default burst cannon", "Cyclic ion blaster", "Fusion blaster", "Missile pod", "Plasma rifle", "T'au flamer"])},
			{"field": F_SECONDARY, "label": "Hardpoint Package", "choices": _choices(["fusion-blaster", "burst-cannon", "missile-pod", "plasma-rifle", "airbursting-fragmentation-projector"], ["Fusion blasters", "Burst cannons", "Missile pods", "Plasma rifles", "Airbursting projector"])},
			{"field": F_DRONE, "label": "Drones", "choices": _choices(["none", "gun-drone", "marker-drone", "shield-drone"], ["None", "Gun drones", "Marker drones", "Shield drones"])},
		]
	if definition == ETHEREAL:
		return [
			{"field": F_PRIMARY, "label": "Hover Drone", "choices": [{"id": false, "label": "Standard"}, {"id": true, "label": "Hover Drone"}]},
			{"field": F_DRONE, "label": "Drones", "choices": _choices(["none", "gun-drone", "marker-drone", "shield-drone"], ["None", "Gun drones", "Marker drones", "Shield drones"])},
		]
	if definition == FIREBLADE:
		return [{"field": F_DRONE, "label": "Drones", "choices": _choices(["none", "gun-drone", "marker-drone", "shield-drone"], ["None", "Gun drones", "Marker drones", "Shield drones"])}]
	if definition == STRIKE_TEAM:
		return [{"field": F_LOADOUT, "label": "Fire Warrior Loadout", "choices": _choices(["standard", "pulse-carbine", "guardian-drone"], ["Pulse rifle", "Pulse carbine", "Shas'ui Guardian drone"])}]
	if definition == BREACHER_TEAM:
		return [{"field": F_LOADOUT, "label": "Breacher Loadout", "choices": _choices(["standard", "guardian-drone", "gun-drone"], ["Pulse blaster", "Shas'ui Guardian drone", "Gun drone"])}]
	if definition == KROOT_CARNIVORES:
		return [{"field": F_LOADOUT, "label": "Carnivore Loadout", "choices": _choices(["standard", "kroot-carbine", "tanglebomb-launcher"], ["Kroot rifle", "Kroot carbine (Long-quill)", "Tanglebomb launcher"])}]
	if definition == KROOTOX_RIDERS:
		return [{"field": F_LOADOUT, "label": "Rider Heavy Gun", "choices": _choices(["standard", "tanglecannon"], ["Repeater cannon", "Tanglecannon"])}]
	if definition == STEALTH_SUITS:
		return [{"field": F_LOADOUT, "label": "Stealth Suit Loadout", "choices": _choices(["standard", "fusion-blaster", "homing-beacon"], ["Burst cannon", "Fusion blaster", "Homing beacon"])}]
	if definition == GHOSTKEEL:
		return [
			{"field": F_PRIMARY, "label": "Main Weapon", "choices": _choices(["fusion-collider", "cyclic-ion-raker"], ["Fusion collider", "Cyclic ion raker (+15 pts)"])},
			{"field": F_SECONDARY, "label": "Secondary Twin Gun", "choices": _choices(["twin-tau-flamer", "twin-fusion-blaster", "twin-burst-cannon"], ["Twin T'au flamer", "Twin fusion blaster", "Twin burst cannon"])},
		]
	if definition == RIPTIDE:
		return [
			{"field": F_PRIMARY, "label": "Primary Cannon", "choices": _choices(["heavy-burst-cannon", "ion-accelerator"], ["Heavy burst cannon", "Ion accelerator (+25 pts)"])},
			{"field": F_SECONDARY, "label": "Secondary Weapons", "choices": _choices(["twin-plasma-rifle", "twin-fusion-blaster", "twin-smart-missile-system"], ["Twin plasma rifle", "Twin fusion blaster", "Twin smart missile system"])},
			{"field": F_DRONE, "label": "Missile Drones", "choices": [{"id": 0, "label": "0"}, {"id": 2, "label": "2 Missile drones"}]},
		]
	if definition == PATHFINDER_TEAM:
		return [{"field": F_LOADOUT, "label": "Pathfinder Loadout", "choices": _choices(["standard", "ion-rifle", "rail-rifle", "grenade-launcher", "recon-drone"], ["Pulse carbine", "Ion rifle (+5 pts)", "Rail rifle", "Semi-automatic grenade launcher", "Recon drone"])}]
	if definition == PIRANHAS:
		return [{"field": F_LOADOUT, "label": "Piranha Loadout", "choices": _choices(["standard", "piranha-fusion-blaster"], ["Piranha burst cannon", "Piranha fusion blaster + Seekers"])}]
	if definition in [DEVILFISH, SKY_RAY]:
		return [
			{"field": F_SECONDARY, "label": "Secondary Systems", "choices": _choices(["twin-pulse-carbine", "smart-missile-system", "accelerator-burst-cannon"], ["2 Twin pulse carbines", "2 Smart missile systems", "2 Accelerator burst cannons"])},
			{"field": F_SEEKER, "label": "Seeker Missiles", "choices": [{"id": false, "label": "None"}, {"id": true, "label": "2 Seeker missiles"}]},
		]
	if definition == RAZORSHARK:
		return [{"field": F_PRIMARY, "label": "Under-nose Weapon", "choices": _choices(["accelerator-burst-cannon", "missile-pod"], ["Accelerator burst cannon", "Missile pod"])}]
	if definition == SUN_SHARK:
		return [{"field": F_PRIMARY, "label": "Wing Mount", "choices": _choices(["missile-pod", "twin-missile-pod"], ["Missile pod", "Twin missile pod"])}]
	if definition == VESPIDS:
		return [{"field": F_LOADOUT, "label": "Stingwing Armament", "choices": _choices(["standard", "tau-flamer", "neutron-grenade-launcher", "neutron-rail-rifle"], ["Neutron blaster", "T'au flamer", "Neutron grenade launcher", "Neutron rail rifle"])}]
	if definition == HAMMERHEAD:
		return [
			{"field": F_PRIMARY, "label": "Turret Cannon", "choices": _choices(["railgun", "ion-cannon"], ["Railgun", "Ion cannon"])},
			{"field": F_SECONDARY, "label": "Secondary Systems", "choices": _choices(["twin-pulse-carbine", "accelerator-burst-cannon", "smart-missile-system"], ["2 Twin pulse carbines", "2 Accelerator burst cannons", "2 Smart missile systems"])},
			{"field": F_SEEKER, "label": "Seeker Missiles", "choices": [{"id": false, "label": "None"}, {"id": true, "label": "2 Seeker missiles"}]},
		]
	if definition == BROADSIDES:
		return [{"field": F_LOADOUT, "label": "Broadside Armament", "choices": _choices(["standard", "high-yield-missile-pods", "twin-smart-missile"], ["Heavy rail rifle + Twin plasma", "High-yield missile pods (+5 pts)", "Heavy rail rifle + Twin SMS"])}]
	if definition == STORMSURGE:
		return [
			{"field": F_PRIMARY, "label": "Main Cannon", "choices": _choices(["pulse-driver-cannon", "pulse-blast-cannon"], ["Pulse driver cannon", "Pulse blast cannon"])},
			{"field": F_SECONDARY, "label": "Secondary Weapon", "choices": _choices(["twin-tau-flamer", "twin-airbursting-fragmentation-projector", "twin-burst-cannon"], ["Twin T'au flamer", "Twin airbursting projector", "Twin burst cannon"])},
		]
	if definition == TIDEWALL:
		return [{"field": F_PRIMARY, "label": "Defence Platform", "choices": [{"id": false, "label": "Shieldline only"}, {"id": true, "label": "With Tidewall defence platform"}]}]
	if definition == FARSTALKERS:
		return [{"field": F_LOADOUT, "label": "Farstalker Loadout", "choices": _choices(["standard", "tau-tech-rifle", "dvorgite-skinner", "londaxi-tribalest"], ["Farstalker firearm", "T'au-tech rifle (Kill-broker)", "Dvorgite skinner", "Londaxi tribalest"])}]
	if definition == SUNFORGE:
		return [{"field": F_LOADOUT, "label": "Sunforge Drones", "choices": _choices(["standard", "shield-marker"], ["Standard Fusion blasters", "With Shield + Marker drones"])}]
	if definition == FIREKNIFE:
		return [{"field": F_LOADOUT, "label": "Fireknife Armament", "choices": _choices(["standard", "missile-pods", "mixed"], ["2 Plasma rifles", "2 Missile pods (+10 pts)", "Missile pod (+5 pts) + Plasma rifle"])}]
	if definition == STARSCYTHE:
		return [{"field": F_LOADOUT, "label": "Starscythe Armament", "choices": _choices(["standard", "tau-flamers", "mixed"], ["2 Burst cannons", "2 T'au flamers (+10 pts)", "Burst cannon + T'au flamer (+5 pts)"])}]
	if definition == WAR_SHAPER:
		return [{"field": F_PRIMARY, "label": "Shaper Armament", "choices": _choices(["dart-bow-and-tri-blade", "bladestave-and-prey-hook"], ["Dart-bow and tri-blade", "Bladestave and prey-hook"])}]
	if definition == LONE_SPEAR:
		return [{"field": F_PRIMARY, "label": "Primary Armament", "choices": _choices(["kroot-long-gun", "javelins"], ["Kroot long gun", "Blast javelin + Hunting javelin"])}]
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
	if definition == GHOSTKEEL and str(loadout.get(F_PRIMARY, "")) == "cyclic-ion-raker": return 15
	if definition == RIPTIDE and str(loadout.get(F_PRIMARY, "")) == "ion-accelerator": return 25
	if loadout is Array:
		var total := 0
		for row: Dictionary in loadout:
			var c := str(row.get(F_LOADOUT, ""))
			if definition == PATHFINDER_TEAM and c == "ion-rifle": total += 5
			elif definition == BROADSIDES and c == "high-yield-missile-pods": total += 5
			elif definition == FIREKNIFE: total += 10 if c == "missile-pods" else (5 if c == "mixed" else 0)
			elif definition == STARSCYTHE: total += 10 if c == "tau-flamers" else (5 if c == "mixed" else 0)
		return total
	return 0

static func _weapon(slug: String, kind: String, weapon_id: String) -> Dictionary:
	return Profiles.additional_weapon(slug, kind, weapon_id)

static func _weapon_copy(slug: String, kind: String, weapon_id: String, override_id: String) -> Dictionary:
	var w := _weapon(slug, kind, weapon_id)
	if not w.is_empty(): w.id = override_id
	return w

static func prepare(unit: Dictionary, definition: String, equipment: Dictionary, models: int, model_index: int) -> void:
	var idx := 0 if model_index < 0 and not is_model_scoped(definition) else model_index
	if not valid_for_model(definition, equipment, models, idx):
		return
	var slug := _identity(definition)
	var source := Profiles.profile(slug)
	var ranged: Array[Dictionary] = []
	var melee: Array[Dictionary] = []

	if definition in [COLDSTAR, ENFORCER]:
		ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY])))
		ranged.append(_weapon(slug, "ranged", str(equipment[F_SECONDARY])))
		melee.append(_weapon(slug, "melee", "battlesuit-fists"))
	elif definition == ETHEREAL:
		melee.append(_weapon(slug, "melee", "honour-stave"))
	elif definition == FIREBLADE:
		ranged.append(_weapon(slug, "ranged", "fireblade-pulse-rifle")); melee.append(_weapon(slug, "melee", "close-combat-weapon"))
	elif definition == STRIKE_TEAM:
		ranged.append(_weapon(slug, "ranged", "pulse-pistol"))
		ranged.append(_weapon(slug, "ranged", "pulse-carbine" if str(equipment[F_LOADOUT]) == "pulse-carbine" else "pulse-rifle"))
		melee.append(_weapon(slug, "melee", "close-combat-weapon"))
	elif definition == BREACHER_TEAM:
		ranged.append(_weapon(slug, "ranged", "pulse-pistol")); ranged.append(_weapon(slug, "ranged", "pulse-blaster")); melee.append(_weapon(slug, "melee", "close-combat-weapon"))
	elif definition == KROOT_CARNIVORES:
		var c := str(equipment[F_LOADOUT])
		ranged.append(_weapon(slug, "ranged", "kroot-carbine" if c == "kroot-carbine" else ("tanglebomb-launcher" if c == "tanglebomb-launcher" else "kroot-rifle")))
		melee.append(_weapon(slug, "melee", "close-combat-weapon"))
	elif definition == KROOTOX_RIDERS:
		ranged.append(_weapon(slug, "ranged", "tanglecannon" if str(equipment[F_LOADOUT]) == "tanglecannon" else "repeater-cannon"))
		melee.append(_weapon(slug, "melee", "krootox-fists"))
	elif definition == STEALTH_SUITS:
		ranged.append(_weapon(slug, "ranged", "fusion-blaster" if str(equipment[F_LOADOUT]) == "fusion-blaster" else "burst-cannon"))
		melee.append(_weapon(slug, "melee", "battlesuit-fists"))
	elif definition == GHOSTKEEL:
		ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY]))); ranged.append(_weapon(slug, "ranged", str(equipment[F_SECONDARY]))); melee.append(_weapon(slug, "melee", "ghostkeel-fists"))
	elif definition == RIPTIDE:
		ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY]))); ranged.append(_weapon(slug, "ranged", str(equipment[F_SECONDARY]))); melee.append(_weapon(slug, "melee", "riptide-fists"))
	elif definition == PATHFINDER_TEAM:
		var c := str(equipment[F_LOADOUT])
		ranged.append(_weapon(slug, "ranged", "pulse-pistol"))
		ranged.append(_weapon(slug, "ranged", c if c in ["ion-rifle", "rail-rifle"] else "pulse-carbine"))
		if c == "grenade-launcher": ranged.append(_weapon(slug, "ranged", "semi-automatic-grenade-launcher"))
		melee.append(_weapon(slug, "melee", "close-combat-weapon"))
	elif definition == PIRANHAS:
		ranged.append(_weapon(slug, "ranged", "piranha-fusion-blaster" if str(equipment[F_LOADOUT]) == "piranha-fusion-blaster" else "piranha-burst-cannon"))
		ranged.append(_weapon(slug, "ranged", "twin-pulse-carbine")); melee.append(_weapon(slug, "melee", "armoured-hull"))
	elif definition == DEVILFISH:
		ranged.append(_weapon(slug, "ranged", "accelerator-burst-cannon")); ranged.append(_weapon(slug, "ranged", str(equipment[F_SECONDARY])))
		if bool(equipment[F_SEEKER]): ranged.append(_weapon(slug, "ranged", "seeker-missile"))
		melee.append(_weapon(slug, "melee", "armoured-hull"))
	elif definition == RAZORSHARK:
		ranged.append(_weapon(slug, "ranged", "quad-ion-turret")); ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY]))); melee.append(_weapon(slug, "melee", "armoured-hull"))
	elif definition == SUN_SHARK:
		ranged.append(_weapon(slug, "ranged", "twin-ion-rifle")); ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY]))); melee.append(_weapon(slug, "melee", "armoured-hull"))
	elif definition == VESPIDS:
		var c := str(equipment[F_LOADOUT])
		ranged.append(_weapon(slug, "ranged", c if c != "standard" else "neutron-blaster"))
		melee.append(_weapon(slug, "melee", "stingwing-claws"))
	elif definition in [SKY_RAY, HAMMERHEAD]:
		ranged.append(_weapon(slug, "ranged", "seeker-missile-rack" if definition == SKY_RAY else str(equipment[F_PRIMARY])))
		ranged.append(_weapon(slug, "ranged", str(equipment[F_SECONDARY])))
		if bool(equipment[F_SEEKER]): ranged.append(_weapon(slug, "ranged", "seeker-missile"))
		melee.append(_weapon(slug, "melee", "armoured-hull"))
	elif definition == BROADSIDES:
		var c := str(equipment[F_LOADOUT])
		ranged.append(_weapon(slug, "ranged", "high-yield-missile-pods" if c == "high-yield-missile-pods" else "heavy-rail-rifle"))
		ranged.append(_weapon(slug, "ranged", "twin-smart-missile-system" if c == "twin-smart-missile" else "twin-plasma-rifle"))
		melee.append(_weapon(slug, "melee", "crushing-bulk"))
	elif definition == STORMSURGE:
		ranged.append(_weapon(slug, "ranged", "cluster-rocket-system")); ranged.append(_weapon(slug, "ranged", "destroyer-missiles"))
		ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY]))); ranged.append(_weapon(slug, "ranged", str(equipment[F_SECONDARY])))
		ranged.append(_weapon(slug, "ranged", "twin-smart-missile-system")); melee.append(_weapon(slug, "melee", "thunderous-footfalls"))
	elif definition == FARSTALKERS:
		var c := str(equipment[F_LOADOUT])
		ranged.append(_weapon(slug, "ranged", c if c != "standard" else "farstalker-firearm")); melee.append(_weapon(slug, "melee", "close-combat-weapon"))
	elif definition == SUNFORGE:
		ranged.append(_weapon(slug, "ranged", "fusion-blaster")); ranged.append(_weapon_copy(slug, "ranged", "fusion-blaster", "fusion-blaster-2")); melee.append(_weapon(slug, "melee", "battlesuit-fists"))
	elif definition == FIREKNIFE:
		var c := str(equipment[F_LOADOUT])
		if c == "missile-pods": ranged.append(_weapon(slug, "ranged", "missile-pod")); ranged.append(_weapon_copy(slug, "ranged", "missile-pod", "missile-pod-2"))
		elif c == "mixed": ranged.append(_weapon(slug, "ranged", "missile-pod")); ranged.append(_weapon(slug, "ranged", "plasma-rifle"))
		else: ranged.append(_weapon(slug, "ranged", "plasma-rifle")); ranged.append(_weapon_copy(slug, "ranged", "plasma-rifle", "plasma-rifle-2"))
		melee.append(_weapon(slug, "melee", "battlesuit-fists"))
	elif definition == STARSCYTHE:
		var c := str(equipment[F_LOADOUT])
		if c == "tau-flamers": ranged.append(_weapon(slug, "ranged", "tau-flamer")); ranged.append(_weapon_copy(slug, "ranged", "tau-flamer", "tau-flamer-2"))
		elif c == "mixed": ranged.append(_weapon(slug, "ranged", "burst-cannon")); ranged.append(_weapon(slug, "ranged", "tau-flamer"))
		else: ranged.append(_weapon(slug, "ranged", "burst-cannon")); ranged.append(_weapon_copy(slug, "ranged", "burst-cannon", "burst-cannon-2"))
		melee.append(_weapon(slug, "melee", "battlesuit-fists"))
	elif definition == WAR_SHAPER:
		if str(equipment[F_PRIMARY]) == "bladestave-and-prey-hook":
			ranged.append(_weapon(slug, "ranged", "kroot-pistol")); melee.append(_weapon(slug, "melee", "bladestave-and-prey-hook"))
		else:
			ranged.append(_weapon(slug, "ranged", "dart-bow-and-tri-blade")); melee.append(_weapon(slug, "melee", "shapers-blade"))
	elif definition == LONE_SPEAR:
		if str(equipment[F_PRIMARY]) == "javelins":
			ranged.append(_weapon(slug, "ranged", "blast-javelin")); melee.append(_weapon(slug, "melee", "hunting-javelin"))
		else:
			ranged.append(_weapon(slug, "ranged", "kroot-long-gun")); melee.append(_weapon(slug, "melee", "close-combat-weapon"))
		melee.append(_weapon(slug, "melee", "kalamandras-bite"))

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
	unit.tau_empire_saved_equipment_locked = true
