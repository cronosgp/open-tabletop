extends RefCounted
## Persistent 11e saved equipment options for all 54 option-bearing Astra Militarum datasheets.

const Profiles = preload("res://scripts/edition_11/current_reference_astra_militarum_profiles.gd")

const PREFIX := "40kdc:11e:astra-militarum:"
const LEMAN_RUSS_VARIANTS := {
	"leman-russ-battle-tank": "leman-russ-battle-cannon",
	"leman-russ-demolisher": "demolisher-battle-cannon",
	"leman-russ-eradicator": "eradicator-nova-cannon",
	"leman-russ-executioner": "executioner-plasma-cannon",
	"leman-russ-exterminator": "exterminator-autocannon",
	"leman-russ-punisher": "punisher-gatling-cannon",
	"leman-russ-vanquisher": "vanquisher-battle-cannon",
}
const BANEBLADE_MAIN_GUNS := {
	"baneblade": "baneblade-cannon", "banehammer": "tremor-cannon", "banesword": "quake-cannon",
	"doomhammer": "magma-cannon", "hellhammer": "hellhammer-cannon", "shadowsword": "volcano-cannon",
	"stormlord": "vulcan-mega-bolter", "stormsword": "stormsword-siege-cannon",
}
const ARTILLERY_MAIN_GUNS := {
	"basilisk": "earthshaker-cannon", "hydra": "hydra-autocannon",
	"wyvern": "wyvern-quad-stormshard-mortar", "manticore": "storm-eagle-rockets",
	"deathstrike": "deathstrike-missile",
}
const MODEL_SCOPED_SLUGS := [
	"cadian-heavy-weapons-squad", "scout-sentinels", "armoured-sentinels",
	"militarum-tempestus-command-squad", "bullgryn-squad", "ratlings",
	"cadian-command-squad", "cadian-shock-troops", "catachan-jungle-fighters",
	"kasrkin", "attilan-rough-riders", "tempestus-scions", "tempestus-aquilons",
	"krieg-command-squad", "catachan-command-squad", "krieg-combat-engineers",
	"catachan-heavy-weapons-squad", "krieg-heavy-weapons-squad", "field-ordnance-battery",
	"hippogriff-afv", "cadian-recon-squad",
]
const UNIT_SCOPED_SLUGS := [
	"leman-russ-commander", "chimera", "taurox", "hellhound", "taurox-prime", "valkyrie",
	"commissar", "astra-militarum-ministorum-priest", "ogryn-bodyguard", "cadian-castellan",
	"rogal-dorn-battle-tank", "rogal-dorn-commander", "artillery-team",
]

const F_LOADOUT := "am_loadout"
const F_PRIMARY := "am_primary"
const F_SECONDARY := "am_secondary"
const F_SPONSONS := "am_sponsons"
const F_EXTRA := "am_extra"

static func _slug(definition: String) -> String:
	return definition.substr(PREFIX.length()) if definition.begins_with(PREFIX) else definition

static func supports(definition: String) -> bool:
	var s := _slug(definition)
	return definition.begins_with(PREFIX) and (LEMAN_RUSS_VARIANTS.has(s) or BANEBLADE_MAIN_GUNS.has(s) or ARTILLERY_MAIN_GUNS.has(s) or s in MODEL_SCOPED_SLUGS or s in UNIT_SCOPED_SLUGS)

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
	if s == "leman-russ-commander":
		return {F_PRIMARY: "leman-russ-battle-cannon", F_SECONDARY: "lascannon", F_SPONSONS: "none", F_EXTRA: false}
	if LEMAN_RUSS_VARIANTS.has(s):
		return {F_SECONDARY: "lascannon", F_SPONSONS: "none", F_EXTRA: false}
	if BANEBLADE_MAIN_GUNS.has(s):
		return {F_PRIMARY: "twin-heavy-flamer", F_SPONSONS: "none"}
	if ARTILLERY_MAIN_GUNS.has(s):
		return {F_PRIMARY: "heavy-bolter", F_EXTRA: false}
	if s == "chimera": return {F_PRIMARY: "multi-laser", F_SECONDARY: "heavy-bolter", F_EXTRA: false}
	if s == "taurox": return {F_EXTRA: false}
	if s == "hellhound": return {F_PRIMARY: "inferno-cannon", F_SECONDARY: "heavy-flamer", F_EXTRA: false}
	if s == "taurox-prime": return {F_PRIMARY: "taurox-battle-cannon", F_SECONDARY: "twin-taurox-hot-shot-volley-gun", F_EXTRA: false}
	if s == "valkyrie": return {F_PRIMARY: "multi-laser", F_SECONDARY: "hellstrike-missiles", F_EXTRA: false}
	if s == "commissar": return {F_PRIMARY: "bolt-pistol", F_SECONDARY: "chainsword"}
	if s == "astra-militarum-ministorum-priest": return {F_PRIMARY: "zealots-vindictor"}
	if s == "ogryn-bodyguard": return {F_PRIMARY: "ripper-gun", F_SECONDARY: "huge-knife"}
	if s == "cadian-castellan": return {F_PRIMARY: "laspistol", F_SECONDARY: "chainsword"}
	if s in ["rogal-dorn-battle-tank", "rogal-dorn-commander"]: return {F_PRIMARY: "twin-battle-cannon", F_SECONDARY: "castigator-gatling-cannon", F_SPONSONS: "none", F_EXTRA: false}
	if s == "artillery-team": return {F_PRIMARY: "heavy-mortar"}
	return {F_LOADOUT: "standard"}

static func defaults_for_model(definition: String, models: int, model_index: int) -> Dictionary:
	if not supports(definition) or not _valid_models_for(definition, models) or model_index < 0 or model_index >= models: return {}
	return defaults(definition)

static func role(definition: String, models: int, model_index: int) -> String:
	if not supports(definition) or not _valid_models_for(definition, models) or model_index < 0 or model_index >= models: return ""
	var s := _slug(definition)
	if model_index == 0 and s in ["cadian-shock-troops", "catachan-jungle-fighters", "kasrkin", "attilan-rough-riders", "tempestus-scions", "tempestus-aquilons", "krieg-combat-engineers", "cadian-recon-squad"]:
		return "sergeant"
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
	if s == "leman-russ-commander" or LEMAN_RUSS_VARIANTS.has(s):
		var ctrls: Array[Dictionary] = []
		if s == "leman-russ-commander":
			ctrls.append({"field": F_PRIMARY, "label": "Turret Cannon", "choices": _choices(["leman-russ-battle-cannon", "demolisher-battle-cannon", "eradicator-nova-cannon", "executioner-plasma-cannon", "exterminator-autocannon", "punisher-gatling-cannon", "vanquisher-battle-cannon"], ["Leman Russ battle cannon", "Demolisher battle cannon (+15 pts)", "Eradicator nova cannon", "Executioner plasma cannon", "Exterminator autocannon", "Punisher gatling cannon", "Vanquisher battle cannon"])})
		ctrls.append({"field": F_SECONDARY, "label": "Hull Weapon", "choices": _choices(["lascannon", "heavy-bolter", "heavy-flamer"], ["Lascannon (+5 pts)", "Heavy bolter", "Heavy flamer"])})
		ctrls.append({"field": F_SPONSONS, "label": "Sponsons", "choices": _choices(["none", "heavy-bolter", "heavy-flamer", "multi-melta", "plasma-cannon"], ["None", "2 Heavy bolters", "2 Heavy flamers", "2 Multi-meltas (+10 pts)", "2 Plasma cannons (+10 pts)"])})
		ctrls.append({"field": F_EXTRA, "label": "Hunter-killer Missile", "choices": [{"id": false, "label": "None"}, {"id": true, "label": "Hunter-killer missile"}]})
		return ctrls
	if BANEBLADE_MAIN_GUNS.has(s):
		return [
			{"field": F_PRIMARY, "label": "Primary Sponsons", "choices": _choices(["twin-heavy-flamer", "twin-heavy-bolter"], ["2 Twin heavy flamers", "2 Twin heavy bolters"])},
			{"field": F_SPONSONS, "label": "Additional Sponsons", "choices": _choices(["none", "bolter-pair", "flamer-pair"], ["None", "2 Lascannons & 2 Twin heavy bolters", "2 Lascannons & 2 Twin heavy flamers"])},
		]
	if ARTILLERY_MAIN_GUNS.has(s):
		return [
			{"field": F_PRIMARY, "label": "Hull Weapon", "choices": _choices(["heavy-bolter", "heavy-flamer"], ["Heavy bolter", "Heavy flamer"])},
			{"field": F_EXTRA, "label": "Hunter-killer Missile", "choices": [{"id": false, "label": "None"}, {"id": true, "label": "Hunter-killer missile"}]},
		]
	if s == "chimera":
		return [
			{"field": F_PRIMARY, "label": "Turret Weapon", "choices": _choices(["multi-laser", "heavy-bolter", "heavy-flamer"], ["Multi-laser", "Heavy bolter", "Heavy flamer"])},
			{"field": F_SECONDARY, "label": "Hull Weapon", "choices": _choices(["heavy-bolter", "heavy-flamer"], ["Heavy bolter", "Heavy flamer"])},
			{"field": F_EXTRA, "label": "Hunter-killer Missile", "choices": [{"id": false, "label": "None"}, {"id": true, "label": "Hunter-killer missile"}]},
		]
	if s == "taurox":
		return [{"field": F_EXTRA, "label": "Storm Bolter", "choices": [{"id": false, "label": "None"}, {"id": true, "label": "Storm bolter"}]}]
	if s == "hellhound":
		return [
			{"field": F_PRIMARY, "label": "Main Weapon", "choices": _choices(["inferno-cannon", "chem-cannon", "melta-cannon"], ["Inferno cannon", "Chem cannon", "Melta cannon"])},
			{"field": F_SECONDARY, "label": "Hull Weapon", "choices": _choices(["heavy-flamer", "heavy-bolter", "multi-melta"], ["Heavy flamer", "Heavy bolter", "Multi-melta"])},
			{"field": F_EXTRA, "label": "Hunter-killer Missile", "choices": [{"id": false, "label": "None"}, {"id": true, "label": "Hunter-killer missile"}]},
		]
	if s == "taurox-prime":
		return [
			{"field": F_PRIMARY, "label": "Turret Weapon", "choices": _choices(["taurox-battle-cannon", "taurox-gatling-cannon", "taurox-missile-launcher"], ["Taurox battle cannon", "Taurox gatling cannon", "Taurox missile launcher"])},
			{"field": F_SECONDARY, "label": "Hull Mounts", "choices": _choices(["twin-taurox-hot-shot-volley-gun", "twin-autocannon"], ["Twin hot-shot volley gun", "Twin autocannon"])},
			{"field": F_EXTRA, "label": "Storm Bolter", "choices": [{"id": false, "label": "None"}, {"id": true, "label": "Storm bolter"}]},
		]
	if s == "valkyrie":
		return [
			{"field": F_PRIMARY, "label": "Nose Weapon", "choices": _choices(["multi-laser", "lascannon"], ["Multi-laser", "Lascannon"])},
			{"field": F_SECONDARY, "label": "Wing Ordinance", "choices": _choices(["hellstrike-missiles", "multiple-rocket-pod"], ["Hellstrike missiles", "2 Multiple rocket pods"])},
			{"field": F_EXTRA, "label": "Door Heavy Bolters", "choices": [{"id": false, "label": "None"}, {"id": true, "label": "2 Heavy bolters"}]},
		]
	if s == "commissar":
		return [
			{"field": F_PRIMARY, "label": "Pistol", "choices": _choices(["bolt-pistol", "plasma-pistol"], ["Bolt pistol", "Plasma pistol"])},
			{"field": F_SECONDARY, "label": "Melee", "choices": _choices(["chainsword", "power-weapon"], ["Chainsword", "Power weapon"])},
		]
	if s == "astra-militarum-ministorum-priest":
		return [{"field": F_PRIMARY, "label": "Wargear", "choices": _choices(["zealots-vindictor", "holy-power"], ["Zealot's vindictor", "Holy pistol & power weapon"])}]
	if s == "ogryn-bodyguard":
		return [
			{"field": F_PRIMARY, "label": "Primary Arm", "choices": _choices(["ripper-gun", "grenadier-gauntlet", "bullgryn-maul"], ["Ripper gun", "Grenadier gauntlet", "Bullgryn maul"])},
			{"field": F_SECONDARY, "label": "Offhand", "choices": _choices(["huge-knife", "brute-shield", "slabshield"], ["Huge knife", "Brute shield", "Slabshield"])},
		]
	if s == "cadian-castellan":
		return [
			{"field": F_PRIMARY, "label": "Pistol", "choices": _choices(["laspistol", "bolt-pistol", "plasma-pistol"], ["Laspistol", "Bolt pistol", "Plasma pistol"])},
			{"field": F_SECONDARY, "label": "Weapon", "choices": _choices(["chainsword", "power-weapon", "power-fist", "boltgun"], ["Chainsword", "Power weapon", "Power fist", "Boltgun & CCW"])},
		]
	if s in ["rogal-dorn-battle-tank", "rogal-dorn-commander"]:
		return [
			{"field": F_PRIMARY, "label": "Turret Cannon", "choices": _choices(["twin-battle-cannon", "oppressor-cannon"], ["Twin battle cannon", "Oppressor cannon & coaxial autocannon"])},
			{"field": F_SECONDARY, "label": "Hull Gun", "choices": _choices(["castigator-gatling-cannon", "pulveriser-cannon"], ["Castigator gatling cannon", "Pulveriser cannon"])},
			{"field": F_SPONSONS, "label": "Sponsons", "choices": _choices(["none", "heavy-bolter", "multi-melta"], ["None", "2 Heavy bolters", "2 Multi-meltas"])},
			{"field": F_EXTRA, "label": "Nipple Mounts", "choices": [{"id": false, "label": "2 Heavy stubbers"}, {"id": true, "label": "2 Meltaguns"}]},
		]
	if s == "artillery-team":
		return [{"field": F_PRIMARY, "label": "Ordnance", "choices": _choices(["heavy-mortar", "siege-cannon", "heavy-quad-launcher", "multiple-rocket-launcher"], ["Heavy mortar", "Siege cannon", "Heavy quad launcher", "Multiple rocket launcher"])}]
	if s in ["cadian-heavy-weapons-squad", "catachan-heavy-weapons-squad"]:
		return [{"field": F_LOADOUT, "label": "Heavy Weapon", "choices": _choices(["standard", "autocannon", "lascannon", "missile-launcher", "mortar"], ["Heavy bolter", "Autocannon", "Lascannon", "Missile launcher", "Mortar"])}]
	if s == "krieg-heavy-weapons-squad":
		return [{"field": F_LOADOUT, "label": "Heavy Weapon", "choices": _choices(["standard", "krieg-heavy-flamer", "twin-krieg-heavy-stubber"], ["Lascannon", "Krieg heavy flamer (+5 pts)", "Twin Krieg heavy stubber"])}]
	if s == "field-ordnance-battery":
		return [{"field": F_LOADOUT, "label": "Ordnance", "choices": _choices(["standard", "bombast-field-gun", "heavy-lascannon"], ["Malleus rocket launcher", "Bombast field gun (+10 pts)", "Heavy lascannon"])}]
	if s in ["scout-sentinels", "armoured-sentinels"]:
		return [{"field": F_LOADOUT, "label": "Sentinel Weapon", "choices": _choices(["standard", "autocannon", "heavy-flamer", "lascannon", "missile-launcher", "plasma-cannon"], ["Multi-laser", "Autocannon", "Heavy flamer", "Lascannon", "Missile launcher", "Plasma cannon"])}]
	if s == "hippogriff-afv":
		return [{"field": F_LOADOUT, "label": "Turret Gun", "choices": _choices(["standard", "chiron-gatling-cannon", "lascannon", "melta-cannon"], ["Vigilator cannon", "Chiron gatling cannon", "Lascannon", "Melta cannon"])}]
	if s == "bullgryn-squad":
		return [{"field": F_LOADOUT, "label": "Bullgryn Armament", "choices": _choices(["standard", "bullgryn-maul"], ["Grenadier gauntlet", "Bullgryn maul"])}]
	if s == "ratlings":
		return [{"field": F_LOADOUT, "label": "Rifle", "choices": _choices(["standard", "tankstopper-rifle"], ["Sniper rifle", "Tankstopper rifle (1/10)"])}]
	if s == "attilan-rough-riders":
		return [{"field": F_LOADOUT, "label": "Lance", "choices": _choices(["standard", "goad-lance"], ["Hunting lance", "Goad lance (1/5)"])}]
	if s in ["cadian-command-squad", "krieg-command-squad", "catachan-command-squad", "militarum-tempestus-command-squad", "cadian-shock-troops", "catachan-jungle-fighters", "kasrkin", "tempestus-scions", "tempestus-aquilons", "krieg-combat-engineers", "cadian-recon-squad"]:
		return [{"field": F_LOADOUT, "label": "Trooper Loadout", "choices": _choices(["standard", "flamer", "meltagun", "plasma-gun", "grenade-launcher", "leader-plasma-power"], ["Standard rifle/shotgun", "Flamer", "Meltagun", "Plasma gun / Carbine", "Grenade launcher", "Leader: plasma pistol & power weapon"])}]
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
	var s := _slug(definition)
	if s == "leman-russ-commander" or LEMAN_RUSS_VARIANTS.has(s):
		var pts := 15 if s == "leman-russ-commander" and str(loadout.get(F_PRIMARY, "")) == "demolisher-battle-cannon" else 0
		if str(loadout.get(F_SECONDARY, "")) == "lascannon": pts += 5
		if str(loadout.get(F_SPONSONS, "")) in ["multi-melta", "plasma-cannon"]: pts += 10
		return pts
	if s == "krieg-heavy-weapons-squad" and loadout is Array:
		var c := 0
		for row: Dictionary in loadout:
			if str(row.get(F_LOADOUT, "")) == "krieg-heavy-flamer": c += 5
		return c
	if s == "field-ordnance-battery" and loadout is Array:
		var c := 0
		for row: Dictionary in loadout:
			if str(row.get(F_LOADOUT, "")) == "bombast-field-gun": c += 10
		return c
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

	if slug == "leman-russ-commander" or LEMAN_RUSS_VARIANTS.has(slug):
		var turret: String = str(equipment[F_PRIMARY]) if slug == "leman-russ-commander" else str(LEMAN_RUSS_VARIANTS[slug])
		ranged.append(_weapon(slug, "ranged", turret))
		ranged.append(_weapon(slug, "ranged", str(equipment[F_SECONDARY])))
		if str(equipment[F_SPONSONS]) != "none": ranged.append(_weapon(slug, "ranged", str(equipment[F_SPONSONS])))
		if bool(equipment[F_EXTRA]): ranged.append(_weapon(slug, "ranged", "hunter-killer-missile"))
		melee.append(_weapon(slug, "melee", "armoured-tracks"))
	elif BANEBLADE_MAIN_GUNS.has(slug):
		ranged.append(_weapon(slug, "ranged", BANEBLADE_MAIN_GUNS[slug]))
		ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY])))
		if str(equipment[F_SPONSONS]) == "bolter-pair": ranged.append(_weapon(slug, "ranged", "lascannon")); ranged.append(_weapon(slug, "ranged", "twin-heavy-bolter"))
		elif str(equipment[F_SPONSONS]) == "flamer-pair": ranged.append(_weapon(slug, "ranged", "lascannon")); ranged.append(_weapon(slug, "ranged", "twin-heavy-flamer"))
		melee.append(_weapon(slug, "melee", "armoured-tracks"))
	elif ARTILLERY_MAIN_GUNS.has(slug):
		ranged.append(_weapon(slug, "ranged", ARTILLERY_MAIN_GUNS[slug])); ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY])))
		if bool(equipment[F_EXTRA]): ranged.append(_weapon(slug, "ranged", "hunter-killer-missile"))
		melee.append(_weapon(slug, "melee", "armoured-tracks"))
	elif slug == "chimera":
		ranged.append(_weapon(slug, "ranged", "lasgun-array")); ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY]))); ranged.append(_weapon(slug, "ranged", str(equipment[F_SECONDARY])))
		if bool(equipment[F_EXTRA]): ranged.append(_weapon(slug, "ranged", "hunter-killer-missile"))
		melee.append(_weapon(slug, "melee", "armoured-tracks"))
	elif slug == "taurox":
		ranged.append(_weapon(slug, "ranged", "twin-autocannon"))
		if bool(equipment[F_EXTRA]): ranged.append(_weapon(slug, "ranged", "storm-bolter"))
		melee.append(_weapon(slug, "melee", "armoured-tracks"))
	elif slug == "hellhound":
		ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY]))); ranged.append(_weapon(slug, "ranged", str(equipment[F_SECONDARY])))
		if bool(equipment[F_EXTRA]): ranged.append(_weapon(slug, "ranged", "hunter-killer-missile"))
		melee.append(_weapon(slug, "melee", "armoured-tracks"))
	elif slug == "taurox-prime":
		ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY]))); ranged.append(_weapon(slug, "ranged", str(equipment[F_SECONDARY])))
		if bool(equipment[F_EXTRA]): ranged.append(_weapon(slug, "ranged", "storm-bolter"))
		melee.append(_weapon(slug, "melee", "armoured-tracks"))
	elif slug == "valkyrie":
		ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY]))); ranged.append(_weapon(slug, "ranged", str(equipment[F_SECONDARY])))
		if bool(equipment[F_EXTRA]): ranged.append(_weapon(slug, "ranged", "heavy-bolter"))
		melee.append(_weapon(slug, "melee", "armoured-hull"))
	elif slug == "commissar":
		ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY]))); melee.append(_weapon(slug, "melee", str(equipment[F_SECONDARY])))
	elif slug == "astra-militarum-ministorum-priest":
		if str(equipment[F_PRIMARY]) == "holy-power": ranged.append(_weapon(slug, "ranged", "holy-pistol")); melee.append(_weapon(slug, "melee", "power-weapon"))
		else: ranged.append(_weapon(slug, "ranged", "zealots-vindictor")); melee.append(_weapon(slug, "melee", "zealots-vindictor"))
	elif slug == "ogryn-bodyguard":
		var p := str(equipment[F_PRIMARY])
		if p == "bullgryn-maul": melee.append(_weapon(slug, "melee", "bullgryn-maul"))
		else: ranged.append(_weapon(slug, "ranged", p)); melee.append(_weapon(slug, "melee", "huge-knife" if str(equipment[F_SECONDARY]) == "huge-knife" else "close-combat-weapon"))
	elif slug == "cadian-castellan":
		ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY])))
		var sec := str(equipment[F_SECONDARY])
		if sec == "boltgun": ranged.append(_weapon(slug, "ranged", "boltgun")); melee.append(_weapon(slug, "melee", "close-combat-weapon"))
		else: melee.append(_weapon(slug, "melee", sec))
	elif slug in ["rogal-dorn-battle-tank", "rogal-dorn-commander"]:
		ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY]))); ranged.append(_weapon(slug, "ranged", str(equipment[F_SECONDARY])))
		if str(equipment[F_PRIMARY]) == "oppressor-cannon": ranged.append(_weapon(slug, "ranged", "coaxial-autocannon"))
		if str(equipment[F_SPONSONS]) != "none": ranged.append(_weapon(slug, "ranged", str(equipment[F_SPONSONS])))
		ranged.append(_weapon(slug, "ranged", "meltagun" if bool(equipment[F_EXTRA]) else "heavy-stubber"))
		melee.append(_weapon(slug, "melee", "armoured-tracks"))
	elif slug == "artillery-team":
		ranged.append(_weapon(slug, "ranged", str(equipment[F_PRIMARY]))); ranged.append(_weapon(slug, "ranged", "lasgun")); melee.append(_weapon(slug, "melee", "crew-close-combat-weapons"))
	elif slug in ["cadian-heavy-weapons-squad", "catachan-heavy-weapons-squad"]:
		var c := str(equipment[F_LOADOUT])
		ranged.append(_weapon(slug, "ranged", "heavy-bolter" if c == "standard" else c)); melee.append(_weapon(slug, "melee", "weapons-team-close-combat-weapons"))
	elif slug == "krieg-heavy-weapons-squad":
		var c := str(equipment[F_LOADOUT])
		ranged.append(_weapon(slug, "ranged", "lascannon" if c == "standard" else c)); melee.append(_weapon(slug, "melee", "close-combat-weapon"))
	elif slug == "field-ordnance-battery":
		var c := str(equipment[F_LOADOUT])
		ranged.append(_weapon(slug, "ranged", "malleus-rocket-launcher" if c == "standard" else c)); melee.append(_weapon(slug, "melee", "battery-close-combat-weapons"))
	elif slug in ["scout-sentinels", "armoured-sentinels"]:
		var c := str(equipment[F_LOADOUT])
		ranged.append(_weapon(slug, "ranged", "multi-laser" if c == "standard" else c)); melee.append(_weapon(slug, "melee", "sentinel-chainsaw"))
	elif slug == "hippogriff-afv":
		var c := str(equipment[F_LOADOUT])
		ranged.append(_weapon(slug, "ranged", "vigilator-cannon" if c == "standard" else c)); melee.append(_weapon(slug, "melee", "armoured-hull"))
	elif slug == "bullgryn-squad":
		if str(equipment[F_LOADOUT]) == "bullgryn-maul": melee.append(_weapon(slug, "melee", "bullgryn-maul"))
		else: ranged.append(_weapon(slug, "ranged", "grenadier-gauntlet")); melee.append(_weapon(slug, "melee", "close-combat-weapon"))
	elif slug == "ratlings":
		ranged.append(_weapon(slug, "ranged", "tankstopper-rifle" if str(equipment[F_LOADOUT]) == "tankstopper-rifle" else "sniper-rifle")); melee.append(_weapon(slug, "melee", "close-combat-weapon"))
	elif slug == "attilan-rough-riders":
		ranged.append(_weapon(slug, "ranged", "lasgun")); melee.append(_weapon(slug, "melee", "goad-lance" if str(equipment[F_LOADOUT]) == "goad-lance" else "hunting-lance")); melee.append(_weapon(slug, "melee", "steeds-hooves"))
	else:
		var c := str(equipment[F_LOADOUT])
		var has_hot := slug in ["tempestus-scions", "militarum-tempestus-command-squad", "kasrkin"]
		var has_aquilon := slug == "tempestus-aquilons"
		if c == "leader-plasma-power":
			ranged.append(_weapon(slug, "ranged", "bolt-pistol" if has_aquilon else ("hot-shot-laspistol" if has_hot else "plasma-pistol")))
			melee.append(_weapon(slug, "melee", "power-weapon" if slug not in ["cadian-shock-troops", "catachan-jungle-fighters", "cadian-recon-squad"] else "close-combat-weapon"))
		elif c in ["flamer", "meltagun", "plasma-gun", "grenade-launcher"]:
			var w := c
			if slug == "catachan-jungle-fighters": w = "flamer" if c == "flamer" else "lasgun"
			elif slug == "tempestus-aquilons": w = "melta-carbine" if c == "meltagun" else ("plasma-carbine" if c == "plasma-gun" else ("sentry-grenade-launcher" if c == "grenade-launcher" else "sentry-flamer"))
			elif slug == "krieg-combat-engineers": w = "flamer" if c == "flamer" else "combat-shotgun"
			elif slug == "cadian-recon-squad": w = c if c in ["meltagun", "plasma-gun"] else "lasgun"
			ranged.append(_weapon(slug, "ranged", w)); melee.append(_weapon(slug, "melee", "close-combat-weapon"))
		else:
			var base_r := "hot-shot-lascarbine" if has_aquilon else ("hot-shot-lasgun" if has_hot else ("combat-shotgun" if slug == "krieg-combat-engineers" else "lasgun"))
			ranged.append(_weapon(slug, "ranged", base_r)); melee.append(_weapon(slug, "melee", "close-combat-weapon"))

	if melee.has({}) or ranged.has({}): return
	unit.ranged_weapons = ranged
	unit.melee_weapons = melee
	unit.max_wounds = int(source.stats.wounds)
	unit.wounds = unit.max_wounds
	unit.defense = {"toughness": int(source.stats.toughness), "save_target": int(source.stats.save_target), "invulnerable_target": int(source.stats.get("invulnerable_target", 0))}
	for field: String in equipment:
		unit[field] = equipment[field]
	unit.saved_model_equipment = equipment.duplicate(true)
	unit.astra_militarum_saved_equipment_locked = true
