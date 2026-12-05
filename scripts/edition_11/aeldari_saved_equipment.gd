extends RefCounted
## Persistent 11e saved equipment options for all 47 option-bearing Aeldari datasheets.

const Profiles = preload("res://scripts/edition_11/current_reference_aeldari_profiles.gd")

const PREFIX := "40kdc:11e:aeldari:"
const HEAVY_GUNS := {
	"bright-lance": "Bright lance", "missile-launcher": "Aeldari missile launcher",
	"scatter-laser": "Scatter laser", "shuriken-cannon": "Shuriken cannon", "starcannon": "Starcannon",
}
const TWIN_HEAVY := {
	"twin-shuriken-cannon": "Twin shuriken cannon", "twin-bright-lance": "Twin bright lance",
	"twin-missile-launcher": "Twin missile launcher", "twin-scatter-laser": "Twin scatter laser",
	"twin-starcannon": "Twin starcannon",
}

const SLUG_TO_CONST := {
	"autarch": "AUTARCH", "autarch-wayleaper": "AUTARCH_WAY",
	"farseer": "SEER_PSY", "warlock": "SEER_PSY", "farseer-skyrunner": "SEER_JET",
	"warlock-conclave": "SEER_PSY", "warlock-skyrunners": "SEER_JET",
	"guardian-defenders": "GUARDIANS", "storm-guardians": "STORM_G",
	"windriders": "WINDRIDERS", "dire-avengers": "DIRE", "howling-banshees": "BANSHEES",
	"striking-scorpions": "SCORPIONS", "fire-dragons": "DRAGONS",
	"wraithguard": "WRAITHGUARD", "wraithblades": "WRAITHBLADES",
	"wave-serpent": "WAVE_SERPENT", "swooping-hawks": "HAWKS", "warp-spiders": "SPIDERS",
	"shining-spears": "SPEARS", "crimson-hunter": "CRIMSON", "vypers": "VYPERS",
	"dark-reapers": "REAPERS", "falcon": "FALCON", "fire-prism": "PRISM",
	"night-spinner": "SPINNER", "war-walkers": "WALKERS", "wraithlord": "WRAITHLORD",
	"wraithknight": "WRAITHKNIGHT", "wraithknight-with-ghostglaive": "WK_GLAIVE",
	"corsair-voidreavers": "VOIDREAVERS", "corsair-voidscarred": "VOIDSCARRED",
	"troupe-master": "TROUPE_MASTER", "shadowseer": "SHADOWSEER", "troupe": "TROUPE",
	"skyweavers": "SKYWEAVERS", "voidweaver": "VOIDWEAVER",
	"ynnari-archon": "Y_ARCHON", "ynnari-succubus": "Y_SUCCUBUS",
	"ynnari-kabalite-warriors": "Y_KABALITES", "ynnari-wyches": "Y_WYCHES",
	"ynnari-incubi": "Y_INCUBI", "ynnari-reavers": "Y_REAVERS",
	"ynnari-raider": "Y_RAIDER", "ynnari-venom": "Y_VENOM",
	"corsair-skyreavers": "SKYREAVERS", "dragon-knights": "DRAGON_KNIGHTS",
}

const MODEL_SCOPED_SLUGS := [
	"warlock-conclave", "warlock-skyrunners", "guardian-defenders", "storm-guardians",
	"windriders", "dire-avengers", "howling-banshees", "striking-scorpions", "fire-dragons",
	"wraithguard", "wraithblades", "swooping-hawks", "warp-spiders", "shining-spears",
	"vypers", "dark-reapers", "war-walkers", "corsair-voidreavers", "corsair-voidscarred",
	"troupe", "skyweavers", "ynnari-kabalite-warriors", "ynnari-wyches", "ynnari-incubi",
	"ynnari-reavers", "corsair-skyreavers", "dragon-knights",
]

const F_LOADOUT := "ae_loadout"
const F_PRIMARY := "ae_primary"
const F_SECONDARY := "ae_secondary"
const F_EXTRA := "ae_extra"

static func _slug(definition: String) -> String:
	return definition.substr(PREFIX.length()) if definition.begins_with(PREFIX) else definition

static func supports(definition: String) -> bool:
	return definition.begins_with(PREFIX) and SLUG_TO_CONST.has(_slug(definition))

static func is_model_scoped(definition: String) -> bool:
	return _slug(definition) in MODEL_SCOPED_SLUGS

static func _choices(ids: Array[String], labels: Array[String]) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for index: int in range(ids.size()):
		result.append({"id": ids[index], "label": labels[index]})
	return result

static func _valid_models_for(definition: String, models: int) -> bool:
	if not supports(definition): return false
	var rec := Profiles.profile(_slug(definition))
	var sizes: Array = rec.get("construction_model_sizes", [])
	return models in sizes if not sizes.is_empty() else models == int(rec.get("models", 1))

static func defaults(definition: String) -> Dictionary:
	var s := _slug(definition)
	if s in ["autarch", "autarch-wayleaper"]: return {F_PRIMARY: "shuriken-pistol", F_SECONDARY: "star-glaive"}
	if s in ["farseer", "farseer-skyrunner", "warlock"]: return {F_PRIMARY: "witchblade"}
	if s == "wave-serpent": return {F_PRIMARY: "twin-shuriken-cannon", F_SECONDARY: "twin-shuriken-catapult"}
	if s == "falcon": return {F_PRIMARY: "scatter-laser", F_SECONDARY: "twin-shuriken-catapult"}
	if s in ["fire-prism", "night-spinner"]: return {F_SECONDARY: "twin-shuriken-catapult"}
	if s == "crimson-hunter": return {F_PRIMARY: "starcannon"}
	if s == "wraithlord": return {F_PRIMARY: "shuriken-catapult", F_SECONDARY: "none", F_EXTRA: false}
	if s == "wraithknight": return {F_PRIMARY: "suncannon", F_SECONDARY: "scattershield", F_EXTRA: "none"}
	if s == "wraithknight-with-ghostglaive": return {F_SECONDARY: "scattershield", F_EXTRA: "none"}
	if s == "troupe-master": return {F_PRIMARY: "shuriken-pistol", F_SECONDARY: "troupe-masters-blade"}
	if s in ["shadowseer", "ynnari-archon", "ynnari-succubus"]: return {F_PRIMARY: "shuriken-pistol" if s == "shadowseer" else "splinter-pistol"}
	if s == "voidweaver": return {F_PRIMARY: "voidweaver-haywire-cannon"}
	if s == "ynnari-raider": return {F_PRIMARY: "dark-lance"}
	if s == "ynnari-venom": return {F_PRIMARY: "twin-splinter-rifle"}
	return {F_LOADOUT: "standard"}

static func defaults_for_model(definition: String, models: int, model_index: int) -> Dictionary:
	if not supports(definition) or not _valid_models_for(definition, models) or model_index < 0 or model_index >= models: return {}
	return defaults(definition)

static func role(definition: String, models: int, model_index: int) -> String:
	if not supports(definition) or not _valid_models_for(definition, models) or model_index < 0 or model_index >= models: return ""
	var s := _slug(definition)
	if model_index == 0 and s in ["dire-avengers", "howling-banshees", "striking-scorpions", "fire-dragons", "swooping-hawks", "warp-spiders", "shining-spears", "dark-reapers"]:
		return "exarch"
	return s

static func model_label(definition: String, models: int, model_index: int) -> String:
	if role(definition, models, model_index).is_empty(): return ""
	var base := str(Profiles.profile(_slug(definition)).get("name", "Model"))
	return "%s %d" % [base, model_index + 1] if models > 1 else base

static func controls(definition: String) -> Array[Dictionary]:
	return controls_for_model(definition, 0, 0)

static func controls_for_model(definition: String, models: int, model_index: int) -> Array[Dictionary]:
	if models > 0 and role(definition, models, model_index).is_empty():
		var empty: Array[Dictionary] = []
		return empty
	var s := _slug(definition)
	if s in ["autarch", "autarch-wayleaper"]:
		return [
			{"field": F_PRIMARY, "label": "Ranged Armament", "choices": _choices(["shuriken-pistol", "death-spinner", "dragon-fusion-gun", "dragon-fusion-pistol", "reaper-launcher"], ["Shuriken pistol", "Death spinner", "Dragon fusion gun", "Dragon fusion pistol", "Reaper launcher"])},
			{"field": F_SECONDARY, "label": "Melee Weapon", "choices": _choices(["star-glaive", "banshee-blade", "scorpion-chainsword"], ["Star glaive", "Banshee blade", "Scorpion chainsword"])},
		]
	if s in ["farseer", "farseer-skyrunner", "warlock"]:
		return [{"field": F_PRIMARY, "label": "Runic Blade", "choices": _choices(["witchblade", "singing-spear"], ["Witchblade", "Singing spear"])}]
	if s in ["warlock-conclave", "warlock-skyrunners"]:
		return [{"field": F_LOADOUT, "label": "Runic Blade", "choices": _choices(["standard", "singing-spear"], ["Witchblade", "Singing spear"])}]
	if s == "wave-serpent":
		return [
			{"field": F_PRIMARY, "label": "Turret Mount", "choices": _choices(["twin-shuriken-cannon", "twin-bright-lance", "twin-missile-launcher", "twin-scatter-laser", "twin-starcannon"], ["Twin shuriken cannon", "Twin bright lance", "Twin missile launcher", "Twin scatter laser", "Twin starcannon"])},
			{"field": F_SECONDARY, "label": "Hull Underslung", "choices": _choices(["twin-shuriken-catapult", "shuriken-cannon"], ["Twin shuriken catapult", "Shuriken cannon"])},
		]
	if s == "falcon":
		return [
			{"field": F_PRIMARY, "label": "Turret Secondary", "choices": _choices(["scatter-laser", "bright-lance", "missile-launcher", "shuriken-cannon", "starcannon"], ["Scatter laser", "Bright lance", "Aeldari missile launcher", "Shuriken cannon", "Starcannon"])},
			{"field": F_SECONDARY, "label": "Hull Underslung", "choices": _choices(["twin-shuriken-catapult", "shuriken-cannon"], ["Twin shuriken catapult", "Shuriken cannon"])},
		]
	if s in ["fire-prism", "night-spinner"]:
		return [{"field": F_SECONDARY, "label": "Hull Underslung", "choices": _choices(["twin-shuriken-catapult", "shuriken-cannon"], ["Twin shuriken catapult", "Shuriken cannon"])}]
	if s == "crimson-hunter":
		return [{"field": F_PRIMARY, "label": "Wing Cannons", "choices": _choices(["starcannon", "bright-lance"], ["2 Starcannons", "2 Bright lances"])}]
	if s == "wraithlord":
		return [
			{"field": F_PRIMARY, "label": "Wrist Mounts", "choices": _choices(["shuriken-catapult", "flamer"], ["Shuriken catapults", "Flamers"])},
			{"field": F_SECONDARY, "label": "Shoulder Heavy", "choices": _choices(["none", "bright-lance", "missile-launcher", "scatter-laser", "shuriken-cannon", "starcannon"], ["None", "Bright lances", "Missile launchers", "Scatter lasers", "Shuriken cannons", "Starcannons"])},
			{"field": F_EXTRA, "label": "Ghostglaive", "choices": [{"id": false, "label": "Fists only"}, {"id": true, "label": "Ghostglaive"}]},
		]
	if s == "wraithknight":
		return [
			{"field": F_PRIMARY, "label": "Right Arm", "choices": _choices(["suncannon", "heavy-wraithcannon"], ["Suncannon", "Heavy wraithcannon (+10 pts)"])},
			{"field": F_SECONDARY, "label": "Left Arm", "choices": _choices(["scattershield", "heavy-wraithcannon"], ["Scattershield", "Heavy wraithcannon (+10 pts)"])},
			{"field": F_EXTRA, "label": "Shoulder Mounts", "choices": _choices(["none", "starcannon", "scatter-laser", "shuriken-cannon"], ["None", "2 Starcannons", "2 Scatter lasers", "2 Shuriken cannons"])},
		]
	if s == "wraithknight-with-ghostglaive":
		return [
			{"field": F_SECONDARY, "label": "Offhand Arm", "choices": _choices(["scattershield", "heavy-wraithcannon"], ["Scattershield", "Heavy wraithcannon"])},
			{"field": F_EXTRA, "label": "Shoulder Mounts", "choices": _choices(["none", "starcannon", "scatter-laser", "shuriken-cannon"], ["None", "2 Starcannons", "2 Scatter lasers", "2 Shuriken cannons"])},
		]
	if s == "troupe-master":
		return [
			{"field": F_PRIMARY, "label": "Pistol", "choices": _choices(["shuriken-pistol", "fusion-pistol", "neuro-disruptor"], ["Shuriken pistol", "Fusion pistol", "Neuro disruptor"])},
			{"field": F_SECONDARY, "label": "Melee Weapon", "choices": _choices(["troupe-masters-blade", "harlequins-special-weapon"], ["Troupe Master's blade", "Harlequin's special weapon"])},
		]
	if s == "shadowseer":
		return [{"field": F_PRIMARY, "label": "Pistol", "choices": _choices(["shuriken-pistol", "neuro-disruptor"], ["Shuriken pistol", "Neuro disruptor"])}]
	if s in ["ynnari-archon", "ynnari-succubus"]:
		return [{"field": F_PRIMARY, "label": "Pistol", "choices": _choices(["splinter-pistol", "blast-pistol"], ["Splinter pistol", "Blast pistol"])}]
	if s == "voidweaver":
		return [{"field": F_PRIMARY, "label": "Main Cannon", "choices": _choices(["voidweaver-haywire-cannon", "prismatic-cannon"], ["Voidweaver haywire cannon", "Prismatic cannon"])}]
	if s == "ynnari-raider":
		return [{"field": F_PRIMARY, "label": "Main Gun", "choices": _choices(["dark-lance", "disintegrator-cannon"], ["Dark lance", "Disintegrator cannon"])}]
	if s == "ynnari-venom":
		return [{"field": F_PRIMARY, "label": "Underslung", "choices": _choices(["twin-splinter-rifle", "splinter-cannon"], ["Twin splinter rifle", "Splinter cannon"])}]
	if s == "guardian-defenders":
		return [{"field": F_LOADOUT, "label": "Loadout / Platform", "choices": _choices(["standard", "platform-bright-lance", "platform-starcannon", "platform-scatter-laser", "platform-missile-launcher"], ["Shuriken catapult / Cannon", "Platform: Bright lance", "Platform: Starcannon", "Platform: Scatter laser", "Platform: Missile launcher"])}]
	if s == "storm-guardians":
		return [{"field": F_LOADOUT, "label": "Storm Guardian Gear", "choices": _choices(["standard", "flamer", "fusion-gun", "power-sword"], ["Shuriken pistol & CCW", "Flamer", "Fusion gun", "Power sword"])}]
	if s in ["windriders", "vypers", "war-walkers"]:
		return [{"field": F_LOADOUT, "label": "Heavy Weapon", "choices": _choices(["standard", "bright-lance", "starcannon", "scatter-laser", "shuriken-cannon", "missile-launcher"], ["Standard", "Bright lance", "Starcannon", "Scatter laser", "Shuriken cannon", "Missile launcher"])}]
	if s == "wraithguard":
		return [{"field": F_LOADOUT, "label": "Wraith Weapon", "choices": _choices(["standard", "d-scythe"], ["Wraithcannon", "D-scythe"])}]
	if s == "wraithblades":
		return [{"field": F_LOADOUT, "label": "Aspect Blade", "choices": _choices(["standard", "ghostaxe"], ["Ghostswords", "Ghostaxe & forceshield"])}]
	if s in ["dire-avengers", "howling-banshees", "striking-scorpions", "fire-dragons", "swooping-hawks", "warp-spiders", "shining-spears", "dark-reapers"]:
		return [{"field": F_LOADOUT, "label": "Squad / Exarch Option", "choices": _choices(["standard", "exarch-alt-1", "exarch-alt-2"], ["Default Aspect wargear", "Exarch option 1", "Exarch option 2"])}]
	if s in ["corsair-voidreavers", "corsair-voidscarred", "corsair-skyreavers"]:
		return [{"field": F_LOADOUT, "label": "Corsair Loadout", "choices": _choices(["standard", "shuriken-rifle", "blaster", "shredder", "wraithcannon"], ["Default pistol & sword", "Shuriken rifle", "Blaster", "Shredder", "Wraithcannon"])}]
	if s == "troupe":
		return [{"field": F_LOADOUT, "label": "Player Loadout", "choices": _choices(["standard", "special-weapon", "fusion-pistol", "neuro-disruptor"], ["Harlequin's blade & pistol", "Harlequin's special weapon", "Fusion pistol", "Neuro disruptor"])}]
	if s == "skyweavers":
		return [{"field": F_LOADOUT, "label": "Jetbike Armament", "choices": _choices(["standard", "haywire-zephyr"], ["Shuriken cannon & star bolas", "Haywire cannon & zephyrglaive"])}]
	if s in ["ynnari-kabalite-warriors", "ynnari-wyches", "ynnari-incubi", "ynnari-reavers"]:
		return [{"field": F_LOADOUT, "label": "Ynnari Option", "choices": _choices(["standard", "special", "heavy"], ["Standard", "Specialist / Sybarite option", "Heavy / Demiklaives option"])}]
	if s == "dragon-knights":
		return [{"field": F_LOADOUT, "label": "Rider Option", "choices": _choices(["standard", "drakolithe"], ["Laser lance", "Laser lance + Drakolithe"])}]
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
	if _slug(definition) == "wraithknight":
		return (10 if str(loadout.get(F_PRIMARY, "")) == "heavy-wraithcannon" else 0) + (10 if str(loadout.get(F_SECONDARY, "")) == "heavy-wraithcannon" else 0)
	return 0

static func _weapon(slug: String, kind: String, weapon_id: String) -> Dictionary:
	return Profiles.additional_weapon(slug, kind, weapon_id)

static func prepare(unit: Dictionary, definition: String, equipment: Dictionary, models: int, model_index: int) -> void:
	var idx := 0 if model_index < 0 and not is_model_scoped(definition) else model_index
	if not valid_for_model(definition, equipment, models, idx): return
	var slug := _slug(definition)
	var source := Profiles.profile(slug)
	var ranged: Array[Dictionary] = []
	var melee: Array[Dictionary] = []

	if slug in ["autarch", "autarch-wayleaper"]:
		ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY])))
		melee.append(_weapon(slug, "melee", str(equipment[F_SECONDARY])))
	elif slug in ["farseer", "farseer-skyrunner", "warlock"]:
		for wr: Dictionary in source.get("ranged", []):
			var wid := str(wr.get("id", ""))
			if wid != "singing-spear": ranged.append(wr.duplicate(true))
		if str(equipment[F_PRIMARY]) == "singing-spear": ranged.append(_weapon(slug, "ranged", "singing-spear"))
		melee.append(_weapon(slug, "melee", str(equipment[F_PRIMARY])))
	elif slug in ["warlock-conclave", "warlock-skyrunners"]:
		ranged.append(_weapon(slug, "ranged", "destructor"))
		if slug == "warlock-skyrunners": ranged.append(_weapon(slug, "ranged", "twin-shuriken-catapult"))
		var blade := "singing-spear" if str(equipment[F_LOADOUT]) == "singing-spear" else "witchblade"
		if blade == "singing-spear": ranged.append(_weapon(slug, "ranged", "singing-spear"))
		melee.append(_weapon(slug, "melee", blade))
	elif slug == "wave-serpent":
		ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY])))
		ranged.append(_weapon(slug, "ranged", str(equipment[F_SECONDARY])))
		melee.append(_weapon(slug, "melee", "wraithbone-hull"))
	elif slug == "falcon":
		ranged.append(_weapon(slug, "ranged", "pulse-laser"))
		ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY])))
		ranged.append(_weapon(slug, "ranged", str(equipment[F_SECONDARY])))
		melee.append(_weapon(slug, "melee", "wraithbone-hull"))
	elif slug in ["fire-prism", "night-spinner"]:
		ranged.append(_weapon(slug, "ranged", "prism-cannon" if slug == "fire-prism" else "doomweaver"))
		ranged.append(_weapon(slug, "ranged", str(equipment[F_SECONDARY])))
		melee.append(_weapon(slug, "melee", "wraithbone-hull"))
	elif slug == "crimson-hunter":
		ranged.append(_weapon(slug, "ranged", "pulse-laser"))
		ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY])))
		melee.append(_weapon(slug, "melee", "wraithbone-hull"))
	elif slug == "wraithlord":
		ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY])))
		if str(equipment[F_SECONDARY]) != "none": ranged.append(_weapon(slug, "ranged", str(equipment[F_SECONDARY])))
		melee.append(_weapon(slug, "melee", "ghostglaive" if bool(equipment[F_EXTRA]) else "wraithbone-fists"))
	elif slug in ["wraithknight", "wraithknight-with-ghostglaive"]:
		if slug == "wraithknight": ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY])))
		if str(equipment[F_SECONDARY]) == "heavy-wraithcannon": ranged.append(_weapon(slug, "ranged", "heavy-wraithcannon"))
		if str(equipment[F_EXTRA]) != "none": ranged.append(_weapon(slug, "ranged", str(equipment[F_EXTRA])))
		melee.append(_weapon(slug, "melee", "titanic-ghostglaive" if slug == "wraithknight-with-ghostglaive" else "titanic-feet"))
	elif slug == "troupe-master":
		ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY])))
		melee.append(_weapon(slug, "melee", str(equipment[F_SECONDARY])))
	elif slug == "shadowseer":
		ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY]))); melee.append(_weapon(slug, "melee", "miststave"))
	elif slug in ["ynnari-archon", "ynnari-succubus"]:
		ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY])))
		melee.append(_weapon(slug, "melee", "huskblade" if slug == "ynnari-archon" else "succubus-weapons"))
	elif slug == "voidweaver":
		ranged.append(_weapon(slug, "ranged", "shuriken-cannon")); ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY]))); melee.append(_weapon(slug, "melee", "close-combat-weapon"))
	elif slug in ["ynnari-raider", "ynnari-venom"]:
		ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY]))); melee.append(_weapon(slug, "melee", "bladevanes"))
	elif slug == "guardian-defenders":
		var c := str(equipment[F_LOADOUT])
		ranged.append(_weapon(slug, "ranged", c.substr("platform-".length()) if c.begins_with("platform-") else "shuriken-catapult"))
		melee.append(_weapon(slug, "melee", "close-combat-weapon"))
	elif slug == "storm-guardians":
		var c := str(equipment[F_LOADOUT])
		ranged.append(_weapon(slug, "ranged", c if c in ["flamer", "fusion-gun"] else "shuriken-pistol"))
		melee.append(_weapon(slug, "melee", "power-sword" if c == "power-sword" else "close-combat-weapon"))
	elif slug in ["windriders", "vypers", "war-walkers"]:
		var c := str(equipment[F_LOADOUT])
		var fallback := "twin-shuriken-catapult" if slug == "windriders" else ("bright-lance" if slug == "vypers" else "shuriken-cannon")
		var chosen := fallback if c == "standard" else c
		if slug == "windriders" and chosen == "missile-launcher": chosen = "scatter-laser"
		if slug == "vypers" and chosen == "shuriken-cannon": chosen = "bright-lance"
		ranged.append(_weapon(slug, "ranged", chosen))
		melee.append(_weapon(slug, "melee", "close-combat-weapon" if slug == "windriders" else ("wraithbone-hull" if slug == "vypers" else "war-walker-feet")))
	elif slug == "wraithguard":
		ranged.append(_weapon(slug, "ranged", "d-scythe" if str(equipment[F_LOADOUT]) == "d-scythe" else "wraithcannon"))
		melee.append(_weapon(slug, "melee", "close-combat-weapon"))
	elif slug == "wraithblades":
		melee.append(_weapon(slug, "melee", "ghostaxe" if str(equipment[F_LOADOUT]) == "ghostaxe" else "ghostswords"))
	elif slug == "dire-avengers":
		var c := str(equipment[F_LOADOUT])
		if c == "exarch-alt-1": ranged.append(_weapon(slug, "ranged", "shuriken-pistol")); melee.append(_weapon(slug, "melee", "diresword"))
		elif c == "exarch-alt-2": ranged.append(_weapon(slug, "ranged", "shuriken-pistol")); melee.append(_weapon(slug, "melee", "power-glaive"))
		else: ranged.append(_weapon(slug, "ranged", "avenger-shuriken-catapult")); melee.append(_weapon(slug, "melee", "close-combat-weapon"))
	elif slug == "howling-banshees":
		var c := str(equipment[F_LOADOUT])
		if c == "exarch-alt-1": melee.append(_weapon(slug, "melee", "mirrorswords"))
		elif c == "exarch-alt-2": ranged.append(_weapon(slug, "ranged", "shuriken-pistol")); melee.append(_weapon(slug, "melee", "executioner"))
		else: ranged.append(_weapon(slug, "ranged", "shuriken-pistol")); melee.append(_weapon(slug, "melee", "banshee-blade"))
	elif slug == "striking-scorpions":
		var c := str(equipment[F_LOADOUT])
		ranged.append(_weapon(slug, "ranged", "shuriken-pistol"))
		melee.append(_weapon(slug, "melee", "biting-blade" if c == "exarch-alt-1" else ("chainsabres" if c == "exarch-alt-2" else "scorpion-chainsword")))
	elif slug == "fire-dragons":
		var c := str(equipment[F_LOADOUT])
		if c == "exarch-alt-1": ranged.append(_weapon(slug, "ranged", "firepike")); melee.append(_weapon(slug, "melee", "close-combat-weapon"))
		elif c == "exarch-alt-2": ranged.append(_weapon(slug, "ranged", "dragon-fusion-pistol")); melee.append(_weapon(slug, "melee", "dragon-axe"))
		else: ranged.append(_weapon(slug, "ranged", "dragon-fusion-gun")); melee.append(_weapon(slug, "melee", "close-combat-weapon"))
	elif slug == "swooping-hawks":
		var c := str(equipment[F_LOADOUT])
		if c == "exarch-alt-1": ranged.append(_weapon(slug, "ranged", "hawks-talon")); melee.append(_weapon(slug, "melee", "close-combat-weapon"))
		elif c == "exarch-alt-2": ranged.append(_weapon(slug, "ranged", "sunpistol")); melee.append(_weapon(slug, "melee", "power-sword"))
		else: ranged.append(_weapon(slug, "ranged", "lasblaster")); melee.append(_weapon(slug, "melee", "close-combat-weapon"))
	elif slug == "warp-spiders":
		var c := str(equipment[F_LOADOUT])
		if c == "exarch-alt-1": melee.append(_weapon(slug, "melee", "powerblade-array"))
		elif c == "exarch-alt-2": ranged.append(_weapon(slug, "ranged", "spinneret-rifle")); melee.append(_weapon(slug, "melee", "close-combat-weapon"))
		else: ranged.append(_weapon(slug, "ranged", "death-spinner")); melee.append(_weapon(slug, "melee", "close-combat-weapon"))
	elif slug == "shining-spears":
		var c := str(equipment[F_LOADOUT])
		ranged.append(_weapon(slug, "ranged", "twin-shuriken-catapult"))
		var l := "star-lance" if c == "exarch-alt-1" else "laser-lance"
		ranged.append(_weapon(slug, "ranged", l))
		melee.append(_weapon(slug, "melee", "paragon-sabre" if c == "exarch-alt-2" else l))
	elif slug == "dark-reapers":
		var c := str(equipment[F_LOADOUT])
		ranged.append(_weapon(slug, "ranged", "tempest-launcher" if c == "exarch-alt-1" else ("missile-launcher" if c == "exarch-alt-2" else "reaper-launcher")))
		melee.append(_weapon(slug, "melee", "close-combat-weapon"))
	elif slug in ["corsair-voidreavers", "corsair-voidscarred", "corsair-skyreavers"]:
		var c := str(equipment[F_LOADOUT])
		var fallback_r := "shuriken-pistol" if slug != "corsair-voidscarred" else "shuriken-rifle"
		var chosen := c if c in ["blaster", "shredder", "wraithcannon"] else ("shuriken-rifle" if c == "shuriken-rifle" and slug != "corsair-skyreavers" else fallback_r)
		if slug == "corsair-skyreavers" and chosen == "wraithcannon": chosen = "blaster"
		ranged.append(_weapon(slug, "ranged", chosen))
		melee.append(_weapon(slug, "melee", "corsair-blade" if slug == "corsair-skyreavers" else ("power-sword" if slug == "corsair-voidscarred" else "close-combat-weapon")))
	elif slug == "troupe":
		var c := str(equipment[F_LOADOUT])
		ranged.append(_weapon(slug, "ranged", c if c in ["fusion-pistol", "neuro-disruptor"] else "shuriken-pistol"))
		melee.append(_weapon(slug, "melee", "harlequins-special-weapon" if c == "special-weapon" else "harlequins-blade"))
	elif slug == "skyweavers":
		var h := str(equipment[F_LOADOUT]) == "haywire-zephyr"
		ranged.append(_weapon(slug, "ranged", "skyweaver-haywire-cannon" if h else "shuriken-cannon"))
		melee.append(_weapon(slug, "melee", "zephyrglaive" if h else "close-combat-weapon"))
	elif slug == "ynnari-kabalite-warriors":
		var c := str(equipment[F_LOADOUT])
		ranged.append(_weapon(slug, "ranged", "blaster" if c == "special" else ("dark-lance" if c == "heavy" else "splinter-rifle")))
		melee.append(_weapon(slug, "melee", "close-combat-weapon"))
	elif slug == "ynnari-wyches":
		ranged.append(_weapon(slug, "ranged", "blast-pistol" if str(equipment[F_LOADOUT]) != "standard" else "splinter-pistol"))
		melee.append(_weapon(slug, "melee", "hekatarii-blade"))
	elif slug == "ynnari-incubi":
		melee.append(_weapon(slug, "melee", "demiklaives" if str(equipment[F_LOADOUT]) == "heavy" else "klaive"))
	elif slug == "ynnari-reavers":
		var c := str(equipment[F_LOADOUT])
		ranged.append(_weapon(slug, "ranged", "blaster" if c == "special" else ("heat-lance" if c == "heavy" else "splinter-rifle")))
		melee.append(_weapon(slug, "melee", "bladevanes"))
	elif slug == "dragon-knights":
		ranged.append(_weapon(slug, "ranged", "solar-carbine" if str(equipment[F_LOADOUT]) == "drakolithe" else "laser-lance"))
		melee.append(_weapon(slug, "melee", "laser-lance")); melee.append(_weapon(slug, "melee", "drakesteed-fangs-and-talons"))

	if melee.has({}) or ranged.has({}): return
	unit.ranged_weapons = ranged
	unit.melee_weapons = melee
	unit.max_wounds = int(source.stats.wounds)
	unit.wounds = unit.max_wounds
	unit.defense = {"toughness": int(source.stats.toughness), "save_target": int(source.stats.save_target), "invulnerable_target": int(source.stats.get("invulnerable_target", 0))}
	for field: String in equipment:
		unit[field] = equipment[field]
	unit.saved_model_equipment = equipment.duplicate(true)
	unit.aeldari_saved_equipment_locked = true
