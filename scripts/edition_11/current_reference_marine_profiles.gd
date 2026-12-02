extends RefCounted
const ReferenceData = preload("res://scripts/edition_11/reference_data.gd")
## Fixed default loadouts transcribed from the local Wahapedia e11 extraction.
## Wahapedia is the project's sole rules authority; local admission remains scoped and uncertified for full army legality.
const ID := "space-marines-e11-fixed-reference-2026-10-30-v151-hammerfall-bunker"
const VERIFIED_EXPORT_SNAPSHOT_ID := "wahapedia-e11-live-refresh-final-user-readiness-20261030T013229Z"
const VERIFIED_EXPORT_UPDATED_AT := "2026-10-28T23:48:19+03:00"
const VERIFIED_EXPORT_MANIFEST_SHA256 := "12ac4ca99c29456195287d9a2c947fdea0c4c8fd659b5bfa3a7a829ede87283e"
const VERIFIED_EXPORT_SLICE_SHA256_BY_BOOK := {
	"000000139": "735b84fad5e1b0901ed34dc9cd4f55a62fc69a1e4b8eb086746e598d1770c535",
	"000000021": "0ef16f837a955ea6b832a53c66e5ddae56680c2e629afd83d4cdd970d8b3a0ea",
	"000000023": "63babe1ca34885808f13f7250bd2f1f490fbeb0ba386e9bae1280a93802397f8",
	"000000035": "ed356b7d4a9c34085a53daab7dc08325429f4d754d7441ac6f6728920affb109",
	"000000036": "427316a1e2d42a21e90b0937d1792d92dcd0f6d6a3a3eed8775c21f52af64327",
	"000000162": "49b1df5633b88744e6b4f9ee60d0b1e3841178e2ed9bcb76c3eab021efba3f97",
	"000000356": "d0164c9bf5035b95d88f0a3a1c297bc88dbaf5b565f2a1ba195928be3d3ceb5c",
}
const BLACK_TEMPLARS_VEHICLE_SOURCES := {
	"black-templars-gladiator-lancer": {"base": "gladiator-lancer", "name": "Gladiator Lancer", "datasheet_id": "000002787", "cost": 165, "third_cost": 185, "wargear_costs": {"Multi-melta": 10}, "keywords": ["ADEPTUS ASTARTES", "BLACK TEMPLARS", "FRAME", "IMPERIUM", "SMOKE", "VEHICLE"]},
	"black-templars-gladiator-reaper": {"base": "gladiator-reaper", "name": "Gladiator Reaper", "datasheet_id": "000002789", "cost": 165, "third_cost": 185, "wargear_costs": {"Multi-melta": 10}, "keywords": ["ADEPTUS ASTARTES", "BLACK TEMPLARS", "FRAME", "IMPERIUM", "SMOKE", "VEHICLE"]},
	"black-templars-gladiator-valiant": {"base": "gladiator-valiant", "name": "Gladiator Valiant", "datasheet_id": "000002788", "cost": 145, "third_cost": 165, "wargear_costs": {"Multi-melta": 10}, "keywords": ["ADEPTUS ASTARTES", "BLACK TEMPLARS", "FRAME", "IMPERIUM", "SMOKE", "VEHICLE"]},
	"black-templars-impulsor": {"base": "impulsor", "name": "Impulsor", "datasheet_id": "000002786", "cost": 70, "third_cost": 70, "fourth_cost": 80, "wargear_costs": {"Multi-melta": 10, "Orbital Comms Array": 10}, "keywords": ["ADEPTUS ASTARTES", "BLACK TEMPLARS", "DEDICATED TRANSPORT", "FRAME", "IMPERIUM", "TRANSPORT", "VEHICLE"], "excluded_weapon_profiles": ["ironhail-skytalon-array"], "excluded_impulsor_systems": ["Ironhail Skytalon Array"]},
	"black-templars-repulsor": {"base": "repulsor", "name": "Repulsor", "datasheet_id": "000002791", "cost": 190, "third_cost": 210, "wargear_costs": {"Multi-melta": 10}, "keywords": ["ADEPTUS ASTARTES", "BLACK TEMPLARS", "FRAME", "IMPERIUM", "SMOKE", "TRANSPORT", "VEHICLE"]},
	"black-templars-repulsor-executioner": {"base": "repulsor-executioner", "name": "Repulsor Executioner", "datasheet_id": "000002790", "cost": 265, "third_cost": 285, "wargear_costs": {"Multi-melta": 10}, "keywords": ["ADEPTUS ASTARTES", "BLACK TEMPLARS", "FRAME", "IMPERIUM", "SMOKE", "TRANSPORT", "VEHICLE"]},
}
const CHAPTER_VEHICLE_SOURCE_SNAPSHOT := "20261021T130623Z"
const CHAPTER_VEHICLE_SOURCE_UPDATED_AT := "2026-10-21 16:06:23 GMT+3"
const CHAPTER_VEHICLE_SOURCE_MANIFEST_SHA256 := "169db99791a91582fd043902303e73c4af83ec63e96c01817ce52cb5ce4deccf"
const CHAPTER_VEHICLE_SLICE_MANIFEST_SHA256 := "8a6d9529ae553b06203cdb2b6c8f1edd736f2a737ba1c215d2241bd1cdfb5bbe"
const CHAPTER_KEYWORD_NAMES := {
	"BLACK TEMPLARS": "Black Templars",
	"BLOOD ANGELS": "Blood Angels",
	"DARK ANGELS": "Dark Angels",
	"DEATHWATCH": "Deathwatch",
	"IMPERIAL FISTS": "Imperial Fists",
	"IRON HANDS": "Iron Hands",
	"RAVEN GUARD": "Raven Guard",
	"SALAMANDERS": "Salamanders",
	"SPACE WOLVES": "Space Wolves",
	"ULTRAMARINES": "Ultramarines",
	"WHITE SCARS": "White Scars",
}
const DETACHMENT_KEYWORD_GRANTS := {
	"darkflight-pursuit": {"outrider-squad": ["BATTLELINE"]},
}
static var _profile_catalog_cache: Dictionary = {}

const PROFILE_TABLE_PATH := "res://data/edition_11/space_marines_reference_profiles.json"


static func _build_profiles() -> Dictionary:
	## Base datasheet profiles now live in data/edition_11/space_marines_reference_profiles.json
	## (M1-C static-data separation). Re-export with tools/export_reference_data.gd after a
	## new local snapshot, then run tests/test_reference_data_schema.py.
	var file := FileAccess.open(PROFILE_TABLE_PATH, FileAccess.READ)
	if file == null:
		return {}
	var document: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not document is Dictionary:
		return {}
	if str(document.get("reference_id", "")) != ID:
		return {}
	if str(document.get("source_export_updated_at", "")) != VERIFIED_EXPORT_UPDATED_AT:
		return {}
	if str(document.get("source_snapshot_id", "")) != VERIFIED_EXPORT_SNAPSHOT_ID:
		return {}
	var table: Variant = document.get("profiles", {})
	if not table is Dictionary:
		return {}
	return ReferenceData.normalize(table)
static func wolf_guard_headtaker_model_loadout(role: String, storm_shield: bool = false) -> Dictionary:
	if role == "wolf-guard-headtaker":
		var stats := {"movement_inches": 7, "toughness": 5, "save_target": 3, "wounds": 3, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 4 if storm_shield else 0}
		var ranged := [{"id": "heavy-bolt-pistol", "profiles": {"standard": _weapon("Heavy Bolt Pistol", 18.0, 1, 3, 5, -1, 1, {"close-quarters": true})}}]
		var melee := [{"id": "master-crafted-power-weapon", "profiles": {"standard": _weapon("Master-crafted Power Weapon", 0.0, 4, 3, 5, -2, 2, {})}}] if storm_shield else [{"id": "paired-master-crafted-power-weapons", "profiles": {"standard": _weapon("Paired Master-crafted Power Weapons", 0.0, 6, 3, 5, -2, 2, {})}}]
		return {"role": role, "source_model_name": "Wolf Guard Headtaker", "stats": stats, "base_size_source_mm": 40, "base_radius_inches": 20.0 / 25.4, "keywords": ["ADEPTUS ASTARTES", "SPACE WOLVES", "IMPERIUM", "BEASTS", "INFANTRY", "TACTICUS"], "ranged": ranged, "melee": melee}
	if role == "hunting-wolf":
		var stats := {"movement_inches": 10, "toughness": 4, "save_target": 6, "wounds": 1, "leadership_target": 8, "objective_control": 0, "invulnerable_target": 0}
		var melee := [{"id": "teeth-and-claws", "profiles": {"standard": _weapon("Teeth and Claws", 0.0, 3, 4, 4, 0, 1, {})}}]
		return {"role": role, "source_model_name": "Hunting Wolf", "stats": stats, "base_size_source_mm": "60 x 35.5", "base_radius_inches": 30.0 / 25.4, "keywords": ["ADEPTUS ASTARTES", "SPACE WOLVES", "IMPERIUM", "BEASTS", "INFANTRY", "TACTICUS"], "ranged": [], "melee": melee}
	return {}

static func wolf_guard_headtakers_composition_options() -> Array[Dictionary]:
	var six_roles: Array[String] = ["wolf-guard-headtaker", "wolf-guard-headtaker", "wolf-guard-headtaker", "hunting-wolf", "hunting-wolf", "hunting-wolf"]
	var twelve_roles := six_roles.duplicate()
	twelve_roles.append_array(six_roles)
	return [
		{"id": "six-mixed", "models": 6, "label": "6 models: 3 Wolf Guard Headtakers + 3 Hunting Wolves", "roles": six_roles},
		{"id": "twelve-mixed", "models": 12, "label": "12 models: 6 Wolf Guard Headtakers + 6 Hunting Wolves", "roles": twelve_roles}
	]

static func desolation_weapons(rocket_kind: String = "superfrag") -> Array[Dictionary]:
	var rocket := _weapon("Superfrag Rocket Launcher", 48.0, 4, 3, 5, -1, 1, {"blast": 1, "heavy": true})
	if rocket_kind == "superkrak": rocket = _weapon("Superkrak Rocket Launcher", 48.0, 1, 3, 10, -2, "D3+3", {"heavy": true})
	if rocket_kind == "vengor": rocket = _weapon("Vengor Launcher", 48.0, 4, 3, 7, -1, 2, {"blast": 1, "indirect-fire": true, "heavy": true})
	return [
		{"id": "bolt-pistol", "profiles": {"standard": _weapon("Bolt Pistol", 12.0, 1, 3, 5, -1, 1, {"close-quarters": true})}},
		{"id": "castellan-launcher", "profiles": {"standard": _weapon("Castellan Launcher", 24.0, 2, 3, 5, -1, 1, {"heavy": true})}},
		{"id": "rocket-launcher", "profiles": {"standard": rocket}}
	]

static func _all_profiles() -> Dictionary:
	if _profile_catalog_cache.is_empty():
		_profile_catalog_cache = _build_profiles()
		_profile_catalog_cache.merge(_space_wolves_walker_profiles(), true)
		_profile_catalog_cache.merge(transport_profiles(), true)
		_profile_catalog_cache.merge(_legends_transport_profiles(), true)
		_profile_catalog_cache.merge(_legends_razorback_profiles(), true)
		_profile_catalog_cache.merge(_legends_hammerfall_profiles(), true)
		_profile_catalog_cache.merge({"mastodon": _legends_mastodon_profile()}, true)
		_profile_catalog_cache.merge(_legends_scout_profiles(), true)
		_profile_catalog_cache.merge(_legends_falchion_profiles(), true)
		_profile_catalog_cache.merge(_chapter_vehicle_profiles(_profile_catalog_cache), true)
		_apply_current_source_verification(_profile_catalog_cache)
	return _profile_catalog_cache

static func _apply_current_source_verification(profiles: Dictionary) -> void:
	for identity: String in profiles:
		var profile: Dictionary = profiles[identity]
		var book_id := str(profile.get("source_book_id", ""))
		var slice_sha256 := str(VERIFIED_EXPORT_SLICE_SHA256_BY_BOOK.get(book_id, ""))
		if str(profile.get("source_datasheet_id", "")).is_empty() or slice_sha256.is_empty():
			push_error("Cannot bind current Wahapedia verification provenance for Marine profile %s" % identity)
			continue
		profile["source_verified_against_snapshot_id"] = VERIFIED_EXPORT_SNAPSHOT_ID
		profile["source_verified_against_export_updated_at"] = VERIFIED_EXPORT_UPDATED_AT
		profile["source_verified_against_manifest_sha256"] = VERIFIED_EXPORT_MANIFEST_SHA256
		profile["source_verified_against_slice_manifest_sha256"] = slice_sha256

static func _legends_transport_profiles() -> Dictionary:
	return {
		"land-raider-excelsior": {
			"name": "Land Raider Excelsior", "source_book_id": "000000356", "source_datasheet_id": "000000067", "source_role": "Transport",
			"source_snapshot_id": VERIFIED_EXPORT_SNAPSHOT_ID, "source_export_updated_at": VERIFIED_EXPORT_UPDATED_AT,
			"source_manifest_sha256": VERIFIED_EXPORT_MANIFEST_SHA256, "source_slice_manifest_sha256": VERIFIED_EXPORT_SLICE_SHA256_BY_BOOK["000000356"],
			"source_url": "https://wahapedia.ru/wh40k11ed/factions/space-marines/Land-Raider-Excelsior", "source_scope": "Warhammer Legends",
			"points": 250, "points_by_models": {1: 250}, "second_plus_points_by_models": {1: 250}, "third_plus_points_by_models": {1: 250},
			"source_cost_sections": {"first": {"1": 250}, "second_plus": {"1": 250}, "third_plus": {"1": 250}},
			"models": 1, "max_supported_copies": 3,
			"base_size_source": "Use model", "base_radius_inches": 30.0 / 25.4, "base_geometry": "circular-model-footprint-proxy",
			"geometry_scope": "The verified source says Use model and gives no footprint diameter. The simulation uses a labelled 60 mm circular footprint proxy; exact physical model clearance is not certified.",
			"damaged_threshold": 5,
			"stats": {"movement_inches": 10, "toughness": 12, "save_target": 2, "wounds": 16, "leadership_target": 6, "objective_control": 5, "invulnerable_target": 5},
			"keywords": ["ADEPTUS ASTARTES", "SMOKE", "IMPERIUM", "TRANSPORT", "FRAME", "VEHICLE"],
			"default_loadout_by_role": {"Land Raider Excelsior": {"Armoured Tracks": 1, "Godhammer Lascannon": 2, "Grav-cannon": 1}},
			"ranged": [
				{"id": "godhammer-lascannon", "profiles": {"standard": _weapon("Godhammer Lascannon", 48.0, 2, 3, 12, -3, "D3+3", {})}},
				{"id": "godhammer-lascannon-2", "profiles": {"standard": _weapon("Godhammer Lascannon", 48.0, 2, 3, 12, -3, "D3+3", {})}},
				{"id": "grav-cannon", "profiles": {"standard": _weapon("Grav-cannon", 24.0, 3, 3, 6, -1, 3, {"anti-vehicle": 2})}}
			],
			"melee": [{"id": "armoured-tracks", "profiles": {"standard": _weapon("Armoured Tracks", 0.0, 6, 4, 8, 0, 1, {})}}],
			"additional_weapon_profiles": {"ranged": [
				{"id": "multi-melta", "profiles": {"standard": _weapon("Multi-melta", 18.0, 2, 3, 10, -3, "D3+2", {"melta": 3})}},
				{"id": "hunter-killer-missile", "profiles": {"standard": _weapon("Hunter-killer Missile", 48.0, 1, 2, 14, -3, "D3+3", {"one-shot": true})}},
				{"id": "storm-bolter", "profiles": {"standard": _weapon("Storm Bolter", 24.0, 2, 3, 5, -1, 1, {"rapid-fire": 2})}},
				{"id": "combi-weapon", "physical_weapon_id": "combi-weapon", "profiles": {
					"damnatus": _weapon("Combi-weapon - Damnatus", 12.0, 1, 3, 9, -3, "D3+2", {"melta": 2}),
					"infernus": _weapon("Combi-weapon - Infernus", 12.0, 3, null, 4, 0, 1, {"torrent": true, "blast": 1}),
					"purgatus": _weapon("Combi-weapon - Purgatus", 24.0, 2, 3, 7, -2, 2, {})}}
			]},
			"transport": {
				"capacity": 12, "required": ["ADEPTUS ASTARTES", "INFANTRY"],
				"double_space": ["JUMP PACK", "GRAVIS", "TERMINATOR"], "triple_space": ["CENTURION"],
				"options": {"add": ["Multi-melta", "Hunter-killer Missile", "Storm Bolter", "Combi-weapon - Damnatus"]},
				"abilities": [
					{"name": "Damaged", "parameter": "5", "type": "Core", "text": "While a model’s remaining wounds are equal to or less than 5, that model is damaged: while damaged, its attacks have -1 to Hit rolls."},
					{"name": "Deadly Demise", "parameter": "D6", "type": "Core", "text": "Each time a model with this ability is destroyed, after units embarked within it have made their Emergency Disembark moves, roll one D6. On a 6, each unit within 6 inches suffers D6 mortal wounds; roll separately for each unit."},
					{"name": "Combat Doctrines", "type": "Faction", "text": "At the start of your Command phase, select one listed Combat Doctrine. It is active for friendly ADEPTUS ASTARTES units with this ability until the start of your next Command phase. Assault Doctrine: an Advance move does not prevent the unit declaring a Charge. Devastator Doctrine: ranged attacks gain Assault. Tactical Doctrine: a Fall Back move does not prevent the unit shooting or declaring a Charge. Each doctrine can be selected once per battle; only one doctrine can be active for each unit."},
					{"name": "Rites of Battle", "type": "Datasheet", "text": "Once per battle round, one unit from your army with this ability can use it when it is targeted with a Stratagem. If it does, reduce the cost of that Stratagem by 1 CP."}
				]
			},
			"special_rules": ["Combat Doctrines", "Damaged 5", "Deadly Demise D6", "Rites of Battle"]
		},
		"rhino-primaris": _rhino_primaris_profile()
	}

static func _legends_razorback_profiles() -> Dictionary:
	return {
		"razorback": _legend_razorback_profile("Razorback", "000000129", "Razorback", 95, ["JUMP PACK", "TERMINATOR", "CENTURION", "GRAVIS"], false),
		"relic-razorback": _legend_razorback_profile("Relic Razorback", "000002720", "Relic-Razorback", 105, ["JUMP PACK", "GRAVIS", "CENTURION", "TERMINATOR"], true)
	}

static func _legends_hammerfall_profiles() -> Dictionary:
	return {"hammerfall-bunker": _legend_hammerfall_bunker_profile()}

static func _legend_hammerfall_bunker_profile() -> Dictionary:
	var heavy_bolter_array := _weapon("Hammerfall Heavy Bolter Array", 36.0, 6, 4, 5, -1, 2, {"sustained-hits": 1, "rapid-fire": 2, "twin-linked": true})
	var heavy_flamer_array := _weapon("Hammerfall Heavy Flamer Array", 12.0, 6, null, 5, -1, 1, {"twin-linked": true, "torrent": true, "blast": 2})
	var superfrag := _weapon("Hammerfall Missile Launcher - Superfrag", 48.0, 7, 4, 5, -1, 1, {"blast": 1})
	var superkrak := _weapon("Hammerfall Missile Launcher - Superkrak", 48.0, 2, 4, 10, -2, "D3+3", {})
	var abilities: Array[Dictionary] = [
		{"name": "Deadly Demise", "parameter": "D6", "source_ability_id": "000008339", "type": "Core", "text": "Each time this model is destroyed, after any embarked units make their Emergency Disembark moves, roll one D6. On a 6, each unit within 6 inches suffers D6 mortal wounds; roll separately for each unit."},
		{"name": "Damaged", "parameter": "5", "source_ability_id": "000011125", "type": "Core", "text": "While this model has 5 or fewer wounds remaining, its attacks have -1 to Hit."},
		{"name": "Combat Doctrines", "source_ability_id": "000011158", "type": "Faction", "text": "At the start of your Command phase, select one Combat Doctrine for friendly ADEPTUS ASTARTES units with this ability until the start of your next Command phase."},
		{"name": "Ceramite Cover", "type": "Datasheet", "text": "When an attack targets a unit that is not fully visible to the attacking model because of this unit, the target has the benefit of cover against that attack."},
		{"name": "Defensive Array (Once per phase, per unit)", "type": "Datasheet", "text": "You can target this unit with the Fire Overwatch stratagem regardless of any other uses of that stratagem this phase. If you do, that use is -1 CP."},
		{"name": "Fortification", "type": "Datasheet", "text": "While an enemy unit is engaged with only FORTIFICATION units, it can be selected as a target of ranged attacks. Those attacks have -1 to Hit (excluding CLOSE-QUARTERS attacks). When that enemy unit is selected to Fall Back and is not Battle-shocked, its Hazard rolls automatically pass."}
	]
	var source_files: Array[Dictionary] = [
		{"name": "Datasheets.csv", "sha256": "45df2602251657c5713b341dbe70127630a76a657c43525703b3b19c6cb9d469"},
		{"name": "Datasheets_abilities.csv", "sha256": "182b80e44d7f4ae1025a71d8ff3776c33bcc58d8b2e1709cf26448f356e51b1d"},
		{"name": "Datasheets_keywords.csv", "sha256": "5e1d811ca8b5a92427a2b5a33fe6f731e7ef877fc08a6761e02822402a3561a8"},
		{"name": "Datasheets_models.csv", "sha256": "4647792360285babac2fc5ef5adf2708397f47f455fbaa0773491a96aa7a3da5"},
		{"name": "Datasheets_models_cost.csv", "sha256": "0236376fcb947a8c9e4883df7af0f38a0923b11d8d907035e5e9e47c52446de8"},
		{"name": "Datasheets_options.csv", "sha256": "44a652d49f7e93d6f7acaae805d907b3ce156cbd14c1db7fe35fd66712f4a0fe"},
		{"name": "Datasheets_unit_composition.csv", "sha256": "b980856c29676675f81abfbbcc1161ad64253f15925df21c8968cd8bbaca13e7"},
		{"name": "Datasheets_wargear.csv", "sha256": "13e3e6d1e0c4114e41d1cc9c80fe94d8e0e37b628b9af5625d88aeba0c7cbe9d"}
	]
	return {
		"name": "Hammerfall Bunker", "source_book_id": "000000356", "source_datasheet_id": "000000097", "source_role": "Fortifications",
		"source_snapshot_id": VERIFIED_EXPORT_SNAPSHOT_ID, "source_retrieved_at_utc": "2026-10-30T01:33:48.347556+00:00", "source_export_updated_at": VERIFIED_EXPORT_UPDATED_AT,
		"source_manifest_sha256": VERIFIED_EXPORT_MANIFEST_SHA256, "source_slice_manifest_sha256": VERIFIED_EXPORT_SLICE_SHA256_BY_BOOK["000000356"],
		"source_files": source_files, "source_url": "https://wahapedia.ru/wh40k11ed/factions/space-marines/Hammerfall-Bunker", "source_scope": "Warhammer Legends",
		"points": 175, "points_by_models": {1: 175}, "second_plus_points_by_models": {1: 175}, "third_plus_points_by_models": {1: 175},
		"source_cost_sections": {"first": {"1": 175}, "second_plus": {"1": 175}, "third_plus": {"1": 175}},
		"models": 1, "max_supported_copies": 3, "damaged_threshold": 5, "base_size_source": "Use model", "base_radius_inches": 60.0 / 25.4, "base_geometry": "circular-model-footprint-proxy",
		"geometry_scope": "The verified source says Use model without hull dimensions. The game uses a labelled 120 mm circular interaction proxy; exact physical footprint, placement and clearance are not certified.",
		"stats": {"movement_inches": 0, "toughness": 12, "save_target": 2, "wounds": 14, "leadership_target": 6, "objective_control": 0, "invulnerable_target": 0},
		"keywords": ["ADEPTUS ASTARTES", "VEHICLE", "FORTIFICATION", "FRAME", "IMPERIUM"],
		"default_loadout_by_role": {"Hammerfall Bunker": {"Hammerfall Heavy Bolter Array": 1, "Hammerfall Missile Launcher": 1}},
		"ranged": [
			{"id": "hammerfall-heavy-bolter-array", "profiles": {"standard": heavy_bolter_array}},
			{"id": "hammerfall-missile-launcher", "profiles": {"superfrag": superfrag, "superkrak": superkrak}}
		],
		"melee": [], "additional_weapon_profiles": {"ranged": [{"id": "hammerfall-heavy-flamer-array", "profiles": {"standard": heavy_flamer_array}}]},
		"options": {"replacement_groups": {"heavy-weapon-array": {"name": "Hammerfall Heavy Bolter Array", "from_ids": ["hammerfall-heavy-bolter-array"], "choices": {"hammerfall-heavy-flamer-array": {"name": "Hammerfall Heavy Flamer Array", "to_ids": ["hammerfall-heavy-flamer-array"]}}}}},
		"abilities": abilities, "special_rules": ["Combat Doctrines", "Deadly Demise D6", "Damaged 5", "Ceramite Cover", "Defensive Array", "Fortification"]
	}

static func hammerfall_weapons(heavy_flamer_array: bool = false) -> Dictionary:
	var source := profile("hammerfall-bunker")
	if source.is_empty(): return {}
	var ranged: Array = source.get("ranged", []).duplicate(true)
	if heavy_flamer_array:
		ranged = ranged.filter(func(weapon: Dictionary) -> bool: return str(weapon.get("id", "")) != "hammerfall-heavy-bolter-array")
		for weapon: Dictionary in source.get("additional_weapon_profiles", {}).get("ranged", []):
			if str(weapon.get("id", "")) == "hammerfall-heavy-flamer-array": ranged.append(weapon.duplicate(true))
	return {"ranged": ranged, "melee": []}

static func _legend_razorback_profile(profile_name: String, datasheet_id: String, url_name: String, points: int, forbidden_keywords: Array[String], relic: bool) -> Dictionary:
	var twin_heavy_bolter := _weapon("Twin Heavy Bolter", 36.0, 3, 3, 5, -1, 2, {"twin-linked": true, "rapid-fire": 2, "sustained-hits": 1})
	var twin_lascannon := _weapon("Twin Lascannon", 48.0, 1, 3, 12, -3, "D3+3", {"twin-linked": true})
	var hunter_killer := _weapon("Hunter-killer Missile", 48.0, 1, 2, 14, -3, "D3+3", {"one-shot": true})
	var storm_bolter := _weapon("Storm Bolter", 24.0, 2, 3, 5, -1, 1, {"rapid-fire": 2})
	var additional_ranged: Array = [
		{"id": "twin-lascannon", "profiles": {"standard": twin_lascannon.duplicate(true)}},
		{"id": "hunter-killer-missile", "profiles": {"standard": hunter_killer.duplicate(true)}},
		{"id": "storm-bolter", "profiles": {"standard": storm_bolter.duplicate(true)}}
	]
	var replacement_choices: Dictionary = {
		"twin-lascannon": {"name": "Twin Lascannon", "to_ids": ["twin-lascannon"]}
	}
	if relic:
		additional_ranged.append({"id": "multi-melta", "profiles": {"standard": _weapon("Multi-melta", 18.0, 2, 3, 10, -3, "D3+2", {"melta": 3})}})
		additional_ranged.append({"id": "twin-assault-cannon", "profiles": {"standard": _weapon("Twin Assault Cannon", 24.0, 6, 3, 6, -2, 1, {"twin-linked": true, "sustained-hits": 1})}})
		replacement_choices["multi-melta"] = {"name": "Multi-melta", "to_ids": ["multi-melta"]}
		replacement_choices["twin-assault-cannon"] = {"name": "Twin Assault Cannon", "to_ids": ["twin-assault-cannon"]}
	var abilities: Array[Dictionary] = [
		{"name": "Deadly Demise", "parameter": "D3", "type": "Core", "text": "Each time this model is destroyed, after any embarked units make their Emergency Disembark moves, roll one D6. On a 6, each unit within 6 inches suffers D3 mortal wounds; roll separately for each unit."},
		{"name": "Combat Doctrines", "type": "Faction", "text": "At the start of your Command phase, select one Combat Doctrine for friendly ADEPTUS ASTARTES units with this ability until the start of your next Command phase."},
		{"name": "Fire Support", "type": "Datasheet", "text": "In your Shooting phase, when this unit has shot, select one enemy unit hit by those attacks. Attacks that target that unit made by friendly ADEPTUS ASTARTES units that Disembarked from this TRANSPORT this turn can re-roll Wound rolls."}
	]
	if relic:
		abilities[2].source_name = "Fire Supprt"
		abilities[2].source_name_note = "The verified export spells the ability name Fire Supprt; its description matches Fire Support and is normalized for runtime lookup."
	var source_files: Array[Dictionary] = [
		{"name": "Datasheets.csv", "sha256": "45df2602251657c5713b341dbe70127630a76a657c43525703b3b19c6cb9d469"},
		{"name": "Datasheets_abilities.csv", "sha256": "182b80e44d7f4ae1025a71d8ff3776c33bcc58d8b2e1709cf26448f356e51b1d"},
		{"name": "Datasheets_keywords.csv", "sha256": "5e1d811ca8b5a92427a2b5a33fe6f731e7ef877fc08a6761e02822402a3561a8"},
		{"name": "Datasheets_models.csv", "sha256": "4647792360285babac2fc5ef5adf2708397f47f455fbaa0773491a96aa7a3da5"},
		{"name": "Datasheets_models_cost.csv", "sha256": "0236376fcb947a8c9e4883df7af0f38a0923b11d8d907035e5e9e47c52446de8"},
		{"name": "Datasheets_options.csv", "sha256": "44a652d49f7e93d6f7acaae805d907b3ce156cbd14c1db7fe35fd66712f4a0fe"},
		{"name": "Datasheets_unit_composition.csv", "sha256": "b980856c29676675f81abfbbcc1161ad64253f15925df21c8968cd8bbaca13e7"},
		{"name": "Datasheets_wargear.csv", "sha256": "13e3e6d1e0c4114e41d1cc9c80fe94e8d0e37b628b9af5625d88aeba0c7cbe9d"}
	]
	return {
		"name": profile_name, "source_book_id": "000000356", "source_datasheet_id": datasheet_id, "source_role": "Dedicated Transports",
		"source_snapshot_id": VERIFIED_EXPORT_SNAPSHOT_ID, "source_retrieved_at_utc": "2026-10-30T01:33:48.347556+00:00", "source_export_updated_at": VERIFIED_EXPORT_UPDATED_AT,
		"source_manifest_sha256": VERIFIED_EXPORT_MANIFEST_SHA256, "source_slice_manifest_sha256": VERIFIED_EXPORT_SLICE_SHA256_BY_BOOK["000000356"],
		"source_files": source_files, "source_url": "https://wahapedia.ru/wh40k11ed/factions/space-marines/%s" % url_name, "source_scope": "Warhammer Legends",
		"points": points, "points_by_models": {1: points}, "second_plus_points_by_models": {1: points}, "third_plus_points_by_models": {1: points},
		"source_cost_sections": {"first": {"1": points}, "second_plus": {"1": points}, "third_plus": {"1": points}},
		"models": 1, "max_supported_copies": 6,
		"base_size_source": "Use model", "base_radius_inches": 60.0 / 25.4, "base_geometry": "circular-model-footprint-proxy",
		"geometry_scope": "The verified source says Use model and does not define a hull footprint. The game uses a labelled 120 mm circular interaction proxy; exact physical placement, overlap and clearance are not certified.",
		"stats": {"movement_inches": 12, "toughness": 9, "save_target": 3, "wounds": 10, "leadership_target": 6, "objective_control": 2, "invulnerable_target": 0},
		"keywords": ["ADEPTUS ASTARTES", "SMOKE", "FRAME", "VEHICLE", "DEDICATED TRANSPORT", "TRANSPORT", "IMPERIUM"],
		"default_loadout_by_role": {profile_name: {"Armoured Tracks": 1, "Twin Heavy Bolter": 1}},
		"ranged": [{"id": "twin-heavy-bolter", "profiles": {"standard": twin_heavy_bolter.duplicate(true)}}],
		"melee": [{"id": "armoured-tracks", "profiles": {"standard": _weapon("Armoured Tracks", 0.0, 3, 4, 6, 0, 1, {})}}],
		"additional_weapon_profiles": {"ranged": additional_ranged},
		"transport": {
			"capacity": 6, "required": ["ADEPTUS ASTARTES", "INFANTRY"], "forbidden": forbidden_keywords.duplicate(),
			"options": {"add": ["Hunter-killer Missile", "Storm Bolter"], "replacement_groups": {
				"primary-weapon": {"name": "Twin Heavy Bolter", "from_ids": ["twin-heavy-bolter"], "choices": replacement_choices}}},
			"abilities": abilities.duplicate(true)
		},
		"abilities": abilities.duplicate(true),
		"special_rules": ["Combat Doctrines", "Deadly Demise D3", "Fire Support"]
	}

static func _legends_mastodon_profile() -> Dictionary:
	var heavy_bolter := _weapon("Heavy Bolter", 36.0, 3, 3, 5, -1, 2, {"rapid-fire": 2, "sustained-hits": 1})
	var heavy_flamer := _weapon("Heavy Flamer", 12.0, 3, null, 5, -1, 1, {"blast": 2, "torrent": true})
	var lascannon := _weapon("Lascannon", 48.0, 1, 3, 12, -3, "D3+3", {})
	var volkite_culverin := _weapon("Volkite Culverin", 36.0, 4, 3, 6, 0, 2, {"devastating-wounds": true})
	var optional_profiles: Array = [
		{"id": "mastodon-hb-for-flamers-left", "profiles": {"standard": heavy_bolter.duplicate(true)}},
		{"id": "mastodon-hb-for-flamers-right", "profiles": {"standard": heavy_bolter.duplicate(true)}},
		{"id": "mastodon-las-for-flamers-left", "profiles": {"standard": lascannon.duplicate(true)}},
		{"id": "mastodon-las-for-flamers-right", "profiles": {"standard": lascannon.duplicate(true)}},
		{"id": "mastodon-volkite-for-flamers-left", "profiles": {"standard": volkite_culverin.duplicate(true)}},
		{"id": "mastodon-volkite-for-flamers-right", "profiles": {"standard": volkite_culverin.duplicate(true)}},
		{"id": "mastodon-hb-for-lascannons-left", "profiles": {"standard": heavy_bolter.duplicate(true)}},
		{"id": "mastodon-hb-for-lascannons-right", "profiles": {"standard": heavy_bolter.duplicate(true)}},
		{"id": "mastodon-flamer-for-lascannons-left", "profiles": {"standard": heavy_flamer.duplicate(true)}},
		{"id": "mastodon-flamer-for-lascannons-right", "profiles": {"standard": heavy_flamer.duplicate(true)}},
		{"id": "mastodon-volkite-for-lascannons-left", "profiles": {"standard": volkite_culverin.duplicate(true)}},
		{"id": "mastodon-volkite-for-lascannons-right", "profiles": {"standard": volkite_culverin.duplicate(true)}}
	]
	var source_files: Array[Dictionary] = [
		{"name": "Datasheets.csv", "sha256": "45df2602251657c5713b341dbe70127630a76a657c43525703b3b19c6cb9d469"},
		{"name": "Datasheets_abilities.csv", "sha256": "182b80e44d7f4ae1025a71d8ff3776c33bcc58d8b2e1709cf26448f356e51b1d"},
		{"name": "Datasheets_keywords.csv", "sha256": "5e1d811ca8b5a92427a2b5a33fe6f731e7ef877fc08a6761e02822402a3561a8"},
		{"name": "Datasheets_models.csv", "sha256": "4647792360285babac2fc5ef5adf2708397f47f455fbaa0773491a96aa7a3da5"},
		{"name": "Datasheets_models_cost.csv", "sha256": "0236376fcb947a8c9e4883df7af0f38a0923b11d8d907035e5e9e47c52446de8"},
		{"name": "Datasheets_options.csv", "sha256": "44a652d49f7e93d6f7acaae805d907b3ce156cbd14c1db7fe35fd66712f4a0fe"},
		{"name": "Datasheets_unit_composition.csv", "sha256": "b980856c29676675f81abfbbcc1161ad64253f15925df21c8968cd8bbaca13e7"},
		{"name": "Datasheets_wargear.csv", "sha256": "13e3e6d1e0c4114e41d1cc9c80fe94d8e0e37b628b9af5625d88aeba0c7cbe9d"}
	]
	return {
		"name": "Mastodon", "source_book_id": "000000356", "source_datasheet_id": "000001189", "source_role": "Transport",
		"source_snapshot_id": VERIFIED_EXPORT_SNAPSHOT_ID, "source_retrieved_at_utc": "2026-10-30T01:33:48.347556+00:00", "source_export_updated_at": VERIFIED_EXPORT_UPDATED_AT,
		"source_manifest_sha256": VERIFIED_EXPORT_MANIFEST_SHA256, "source_slice_manifest_sha256": VERIFIED_EXPORT_SLICE_SHA256_BY_BOOK["000000356"],
		"source_files": source_files, "source_url": "https://wahapedia.ru/wh40k11ed/factions/space-marines/Mastodon", "source_scope": "Warhammer Legends",
		"points": 540, "points_by_models": {1: 540}, "second_plus_points_by_models": {1: 540}, "third_plus_points_by_models": {1: 540},
		"source_cost_sections": {"first": {"1": 540}, "second_plus": {"1": 540}, "third_plus": {"1": 540}},
		"models": 1, "max_supported_copies": 3,
		"base_size_source": "Use model", "base_radius_inches": 60.0 / 25.4, "base_geometry": "circular-model-footprint-proxy",
		"geometry_scope": "The verified source says Use model and supplies no hull dimensions. The match uses a labelled 60 mm circle proxy for interaction testing only; exact Mastodon placement, overlap and clearance are not certified.",
		"damaged_threshold": 10,
		"stats": {"movement_inches": 9, "toughness": 14, "save_target": 2, "wounds": 30, "leadership_target": 6, "objective_control": 12, "invulnerable_target": 0},
		"keywords": ["ADEPTUS ASTARTES", "TITANIC", "SMOKE", "IMPERIUM", "VEHICLE", "FRAME", "TRANSPORT"],
		"default_loadout_by_role": {"Mastodon": {"Armoured Tracks": 1, "Heavy Flamer": 2, "Lascannon": 2, "Siege Melta Array": 1, "Skyreaper Battery": 1}},
		"ranged": [
			{"id": "mastodon-heavy-flamer-left", "profiles": {"standard": heavy_flamer.duplicate(true)}},
			{"id": "mastodon-heavy-flamer-right", "profiles": {"standard": heavy_flamer.duplicate(true)}},
			{"id": "mastodon-lascannon-left", "profiles": {"standard": lascannon.duplicate(true)}},
			{"id": "mastodon-lascannon-right", "profiles": {"standard": lascannon.duplicate(true)}},
			{"id": "siege-melta-array", "profiles": {"standard": _weapon("Siege Melta Array", 24.0, 6, 3, 10, -3, "D3+2", {"melta": 3})}},
			{"id": "skyreaper-battery", "profiles": {"standard": _weapon("Skyreaper Battery", 48.0, 8, 3, 7, -1, 2, {"anti-fly": 4})}}
		],
		"melee": [{"id": "armoured-tracks", "profiles": {"standard": _weapon("Armoured Tracks", 0.0, 6, 4, 8, 0, 1, {})}}],
		"additional_weapon_profiles": {"ranged": optional_profiles},
		"transport": {
			"capacity": 45, "required": ["ADEPTUS ASTARTES"], "required_any": ["INFANTRY"], "required_any_groups": ["DREADNOUGHT"],
			"double_space": ["JUMP PACK", "GRAVIS", "TERMINATOR"], "triple_space": ["CENTURION"],
			"identity_groups": {"DREADNOUGHT": {
				"display_name": "Dreadnought", "identities": ["dreadnought", "venerable-dreadnought", "venerable-dreadnought-legends", "ballistus-dreadnought", "redemptor-dreadnought", "brutalis-dreadnought", "death-company-dreadnought", "wulfen-dreadnought"],
				"capacity_by_wounds": true}}, "max_models_by_identity_group": {"DREADNOUGHT": 2},
			"options": {"replacement_groups": {
				"heavy-flamers": {"name": "2 Heavy Flamers", "from_ids": ["mastodon-heavy-flamer-left", "mastodon-heavy-flamer-right"], "choices": {
					"heavy-bolters": {"name": "2 Heavy Bolters", "to_ids": ["mastodon-hb-for-flamers-left", "mastodon-hb-for-flamers-right"]},
					"lascannons": {"name": "2 Lascannons", "to_ids": ["mastodon-las-for-flamers-left", "mastodon-las-for-flamers-right"]},
					"volkite-culverins": {"name": "2 Volkite Culverins", "to_ids": ["mastodon-volkite-for-flamers-left", "mastodon-volkite-for-flamers-right"]}}},
				"lascannons": {"name": "2 Lascannons", "from_ids": ["mastodon-lascannon-left", "mastodon-lascannon-right"], "choices": {
					"heavy-bolters": {"name": "2 Heavy Bolters", "to_ids": ["mastodon-hb-for-lascannons-left", "mastodon-hb-for-lascannons-right"]},
					"heavy-flamers": {"name": "2 Heavy Flamers", "to_ids": ["mastodon-flamer-for-lascannons-left", "mastodon-flamer-for-lascannons-right"]},
					"volkite-culverins": {"name": "2 Volkite Culverins", "to_ids": ["mastodon-volkite-for-lascannons-left", "mastodon-volkite-for-lascannons-right"]}}}}},
			"abilities": [
				{"name": "Damaged", "parameter": "10", "type": "Core", "text": "While a model’s remaining wounds are equal to or less than 10, that model is damaged: while damaged, its attacks have -1 to Hit rolls."},
				{"name": "Deadly Demise", "parameter": "2D6", "type": "Core", "text": "Each time this model is destroyed, after any embarked units make their Emergency Disembark moves, roll 2D6. On a 6, each unit within 6 inches suffers D6 mortal wounds; roll separately for each unit."},
				{"name": "Combat Doctrines", "type": "Faction", "text": "At the start of your Command phase, select one Combat Doctrine for friendly ADEPTUS ASTARTES units with this ability until the start of your next Command phase."},
				{"name": "Inviolable Transport", "type": "Datasheet", "text": "Attacks allocated to this unit have -1 Damage."}
			]
		},
		"special_rules": ["Combat Doctrines", "Damaged 10", "Deadly Demise 2D6", "Inviolable Transport"]
	}

static func _rhino_primaris_profile() -> Dictionary:
	var source: Dictionary = transport_profiles().get("rhino", {}).duplicate(true)
	if source.is_empty():
		push_error("The verified common Rhino transport template is unavailable for Rhino Primaris.")
		return {}
	source.merge({
		"name": "Rhino Primaris", "source_book_id": "000000356", "source_datasheet_id": "000000085", "source_role": "Transport",
		"source_snapshot_id": VERIFIED_EXPORT_SNAPSHOT_ID, "source_retrieved_at_utc": "2026-10-30T01:33:48.347556+00:00", "source_export_updated_at": VERIFIED_EXPORT_UPDATED_AT,
		"source_manifest_sha256": VERIFIED_EXPORT_MANIFEST_SHA256, "source_slice_manifest_sha256": VERIFIED_EXPORT_SLICE_SHA256_BY_BOOK["000000356"],
		"source_url": "https://wahapedia.ru/wh40k11ed/factions/space-marines/Rhino-Primaris", "source_scope": "Warhammer Legends",
		"source_files": [
			{"name": "Datasheets.csv", "sha256": "45df2602251657c5713b341dbe70127630a76a657c43525703b3b19c6cb9d469"},
			{"name": "Datasheets_abilities.csv", "sha256": "182b80e44d7f4ae1025a71d8ff3776c33bcc58d8b2e1709cf26448f356e51b1d"},
			{"name": "Datasheets_keywords.csv", "sha256": "5e1d811ca8b5a92427a2b5a33fe6f731e7ef877fc08a6761e02822402a3561a8"},
			{"name": "Datasheets_models.csv", "sha256": "4647792360285babac2fc5ef5adf2708397f47f455fbaa0773491a96aa7a3da5"},
			{"name": "Datasheets_models_cost.csv", "sha256": "0236376fcb947a8c9e4883df7af0f38a0923b11d8d907035e5e9e47c52446de8"},
			{"name": "Datasheets_options.csv", "sha256": "44a652d49f7e93d6f7acaae805d907b3ce156cbd14c1db7fe35fd66712f4a0fe"},
			{"name": "Datasheets_unit_composition.csv", "sha256": "b980856c29676675f81abfbbcc1161ad64253f15925df21c8968cd8bbaca13e7"},
			{"name": "Datasheets_wargear.csv", "sha256": "13e3e6d1e0c4114e41d1cc9c80fe94d8e0e37b628b9af5625d88aeba0c7cbe9d"}
		],
		"points": 95, "points_by_models": {1: 95}, "second_plus_points_by_models": {1: 95}, "third_plus_points_by_models": {1: 95},
		"source_cost_sections": {"first": {"1": 95}, "second_plus": {"1": 95}, "third_plus": {"1": 95}},
		"models": 1, "max_supported_copies": 3,
		"base_size_source": "Use model", "base_radius_inches": 60.0 / 25.4, "base_geometry": "circular-model-footprint-proxy",
		"geometry_scope": "The verified source says Use model and gives no footprint diameter. The simulation uses a labelled 120 mm circular footprint proxy; exact physical hull clearance is not certified.",
		"stats": {"movement_inches": 12, "toughness": 9, "save_target": 3, "wounds": 10, "leadership_target": 6, "objective_control": 3, "invulnerable_target": 0},
		"keywords": ["ADEPTUS ASTARTES", "TRANSPORT", "IMPERIUM", "SMOKE", "VEHICLE", "FRAME"],
		"default_loadout_by_role": {"Rhino Primaris": {"Armoured Tracks": 1, "Twin Plasma Gun": 1}},
		"ranged": [{"id": "twin-plasma-gun", "profiles": {
			"standard": _weapon("Twin Plasma Gun - Standard", 24.0, 1, 3, 7, -2, 1, {"rapid-fire": 1, "twin-linked": true}),
			"supercharge": _weapon("Twin Plasma Gun - Supercharge", 24.0, 1, 3, 8, -3, 2, {"rapid-fire": 1, "hazardous": true, "twin-linked": true})
		}}],
		"melee": [{"id": "armoured-tracks", "profiles": {"standard": _weapon("Armoured Tracks", 0.0, 3, 4, 6, 0, 1, {})}}],
		"additional_weapon_profiles": {"ranged": [
			{"id": "hunter-killer-missile", "profiles": {"standard": _weapon("Hunter-killer Missile", 48.0, 1, 2, 14, -3, "D3+3", {"one-shot": true})}}
		]},
		"transport": {
			"capacity": 6, "required": ["ADEPTUS ASTARTES", "INFANTRY"],
			"forbidden": ["JUMP PACK", "GRAVIS", "CENTURION", "TERMINATOR"], "double_space": [],
			"options": {"add": ["Hunter-killer Missile"]},
			"abilities": [{"name": "Deadly Demise", "parameter": "D3", "type": "Core", "text": "Each time this model is destroyed, after any embarked units make their Emergency Disembark moves, roll one D6. On a 6, each unit within 6 inches suffers D3 mortal wounds; roll separately for each unit."}]
		},
		"abilities": [
			{"name": "Deadly Demise", "parameter": "D3", "type": "Core", "text": "Each time this model is destroyed, after any embarked units make their Emergency Disembark moves, roll one D6. On a 6, each unit within 6 inches suffers D3 mortal wounds; roll separately for each unit."},
			{"name": "Combat Doctrines", "type": "Faction", "text": "At the start of your Command phase, select one Combat Doctrine for friendly ADEPTUS ASTARTES units with this ability until the start of your next Command phase. Assault Doctrine permits charging after Advancing; Devastator Doctrine grants Assault to ranged weapons; Tactical Doctrine permits shooting and charging after Falling Back. Each doctrine can be selected once per battle and only one doctrine can be active per unit."},
			{"name": "Self-repair", "type": "Datasheet", "text": "In your Command phase, this unit heals 1 wound."},
			{"name": "Orbital Comms Array", "type": "Datasheet", "text": "While a friendly ADEPTUS ASTARTES unit is within 6 inches of this unit, each time you target that unit with a stratagem roll 1D6; on a 5+, you gain 1 CP."}
		],
		"special_rules": ["Combat Doctrines", "Deadly Demise D3", "Self-repair", "Orbital Comms Array"]
	}, true)
	source.erase("base_size_source_mm")
	source.erase("fourth_plus_points_by_models")
	return source

static func _legends_scout_profiles() -> Dictionary:
	return {"scout-bike-squad": {
		"name": "Scout Bike Squad", "source_book_id": "000000356", "source_datasheet_id": "000000137", "source_role": "Mounted",
		"source_snapshot_id": VERIFIED_EXPORT_SNAPSHOT_ID, "source_retrieved_at_utc": "2026-10-30T01:33:48.347556+00:00", "source_export_updated_at": VERIFIED_EXPORT_UPDATED_AT,
		"source_manifest_sha256": VERIFIED_EXPORT_MANIFEST_SHA256, "source_slice_manifest_sha256": VERIFIED_EXPORT_SLICE_SHA256_BY_BOOK["000000356"],
		"source_url": "https://wahapedia.ru/wh40k11ed/factions/space-marines/Scout-Bike-Squad", "source_scope": "Warhammer Legends",
		"source_files": [
			{"name": "Datasheets.csv", "sha256": "45df2602251657c5713b341dbe70127630a76a657c43525703b3b19c6cb9d469"},
			{"name": "Datasheets_abilities.csv", "sha256": "182b80e44d7f4ae1025a71d8ff3776c33bcc58d8b2e1709cf26448f356e51b1d"},
			{"name": "Datasheets_keywords.csv", "sha256": "5e1d811ca8b5a92427a2b5a33fe6f731e7ef877fc08a6761e02822402a3561a8"},
			{"name": "Datasheets_models.csv", "sha256": "4647792360285babac2fc5ef5adf2708397f47f455fbaa0773491a96aa7a3da5"},
			{"name": "Datasheets_models_cost.csv", "sha256": "0236376fcb947a8c9e4883df7af0f38a0923b11d8d907035e5e9e47c52446de8"},
			{"name": "Datasheets_options.csv", "sha256": "44a652d49f7e93d6f7acaae805d907b3ce156cbd14c1db7fe35fd66712f4a0fe"},
			{"name": "Datasheets_unit_composition.csv", "sha256": "b980856c29676675f81abfbbcc1161ad64253f15925df21c8968cd8bbaca13e7"},
			{"name": "Datasheets_wargear.csv", "sha256": "13e3e6d1e0c4114e41d1cc9c80fe94d8e0e37b628b9af5625d88aeba0c7cbe9d"}
		],
		"points": 75, "points_by_models": {3: 75, 6: 150}, "second_plus_points_by_models": {3: 75, 6: 150}, "third_plus_points_by_models": {3: 75, 6: 150},
		"source_cost_sections": {"first": {3: 75, 6: 150}, "second_plus": {3: 75, 6: 150}, "third_plus": {3: 75, 6: 150}},
		"models": 3, "max_supported_copies": 3,
		"source_unit_composition": {3: {"Scout Biker Sergeant": 1, "Scout Biker": 2}, 6: {"Scout Biker Sergeant": 1, "Scout Biker": 5}},
		"base_size_source_mm": [75, 25], "base_geometry": "oval", "base_radius_inches": 37.5 / 25.4,
		"geometry_scope": "The source specifies a 75 x 25 mm oval. The simulation uses a labelled 75 mm bounding-circle proxy, so exact oval clearance is not certified.",
		"stats": {"movement_inches": 12, "toughness": 5, "save_target": 4, "wounds": 3, "leadership_target": 6, "objective_control": 2, "invulnerable_target": 0},
		"model_role_stats": {"Scout Biker Sergeant": {"M": "12\"", "T": 5, "Sv": "4+", "W": 3, "Ld": "6+", "OC": 2}, "Scout Biker": {"M": "12\"", "T": 5, "Sv": "4+", "W": 3, "Ld": "6+", "OC": 2}},
		"keywords": ["ADEPTUS ASTARTES", "MOUNTED", "IMPERIUM", "EXPLOSIVES", "SMOKE", "RAVENWING"],
		"default_loadout_by_role": {
			"Scout Biker Sergeant": {"Bolt Pistol": 1, "Combat Knife": 1, "Shotgun": 1, "Twin Boltgun": 1},
			"Scout Biker": {"Bolt Pistol": 1, "Combat Knife": 1, "Shotgun": 1, "Twin Boltgun": 1}},
		"ranged": [
			{"id": "bolt-pistol", "profiles": {"standard": _weapon("Bolt Pistol", 12.0, 1, 3, 5, -1, 1, {"close-quarters": true})}},
			{"id": "shotgun", "profiles": {"standard": _weapon("Shotgun", 18.0, 2, 3, 4, -1, 1, {"assault": true, "blast": 1})}},
			{"id": "twin-boltgun", "profiles": {"standard": _weapon("Twin Boltgun", 24.0, 2, 3, 5, -1, 1, {"rapid-fire": 1, "twin-linked": true})}}
		],
		"melee": [{"id": "combat-knife", "profiles": {"standard": _weapon("Combat Knife", 0.0, 3, 3, 4, -1, 1, {})}}],
		"additional_weapon_profiles": {"ranged": [
			{"id": "boltgun", "profiles": {"standard": _weapon("Boltgun", 24.0, 1, 3, 5, -1, 1, {"rapid-fire": 1})}},
			{"id": "combi-weapon", "physical_weapon_id": "combi-weapon", "profiles": {
				"damnatus": _weapon("Combi-weapon - Damnatus", 12.0, 1, 3, 9, -3, "D3+2", {"melta": 2}),
				"infernus": _weapon("Combi-weapon - Infernus", 12.0, 3, 0, 4, 0, 1, {"torrent": true, "blast": 1}),
				"purgatus": _weapon("Combi-weapon - Purgatus", 24.0, 2, 3, 7, -2, 2, {})}},
			{"id": "grav-pistol", "profiles": {"standard": _weapon("Grav-pistol", 12.0, 2, 3, 2, -1, 3, {"anti-vehicle": 2, "close-quarters": true})}},
			{"id": "grenade-launcher", "profiles": {
				"frag": _weapon("Grenade Launcher - Frag", 24.0, 4, 4, 4, -1, 1, {"blast": 1}),
				"krak": _weapon("Grenade Launcher - Krak", 24.0, 1, 4, 10, -2, 3, {"rapid-fire": 1})}},
			{"id": "hand-flamer", "profiles": {"standard": _weapon("Hand Flamer", 9.0, 3, 0, 4, 0, 1, {"torrent": true, "close-quarters": true})}},
			{"id": "inferno-pistol", "profiles": {"standard": _weapon("Inferno Pistol", 9.0, 1, 3, 8, -3, "D3+2", {"melta": 2, "close-quarters": true})}},
			{"id": "plasma-pistol", "profiles": {
				"standard": _weapon("Plasma Pistol - Standard", 12.0, 1, 3, 7, -2, 1, {"close-quarters": true}),
				"supercharge": _weapon("Plasma Pistol - Supercharge", 12.0, 1, 3, 8, -3, 2, {"hazardous": true, "close-quarters": true})}},
			{"id": "storm-bolter", "profiles": {"standard": _weapon("Storm Bolter", 24.0, 2, 3, 5, -1, 1, {"rapid-fire": 2})}}
		], "melee": [
			{"id": "chainsword", "profiles": {"standard": _weapon("Chainsword", 0.0, 4, 3, 4, -1, 1, {})}},
			{"id": "power-fist", "profiles": {"standard": _weapon("Power Fist", 0.0, 2, 3, 8, -2, 2, {})}},
			{"id": "power-weapon", "profiles": {"standard": _weapon("Power Weapon", 0.0, 4, 3, 4, -2, 1, {})}},
			{"id": "thunder-hammer", "profiles": {"standard": _weapon("Thunder Hammer", 0.0, 3, 4, 8, -2, 3, {"devastating-wounds": true})}}
		]},
		"datasheet_options": [
			"Any number of models can each have their Twin Boltgun replaced with 1 Grenade Launcher.",
			"The Scout Biker Sergeant can have their Bolt Pistol replaced with one of the following: 1 Boltgun, 1 Chainsword, 1 Combi-weapon, 1 Grav-pistol, 1 Hand Flamer, 1 Inferno Pistol, 1 Plasma Pistol, 1 Power Fist, 1 Power Weapon, 1 Storm Bolter, 1 Thunder Hammer."
		],
		"abilities": [
			{"name": "Scouts", "parameter": "9\"", "type": "Core", "text": "The source lists Scouts with a 9-inch parameter. The Core rule determines whether the unit makes a Scout move or is set up in Strategic Reserves."},
			{"name": "Combat Doctrines", "type": "Faction", "text": "At the start of your Command phase, select one Combat Doctrine for friendly ADEPTUS ASTARTES units with this ability until the start of your next Command phase. Assault Doctrine permits charging after Advancing; Devastator Doctrine grants Assault to ranged weapons; Tactical Doctrine permits shooting and charging after Falling Back. Each doctrine can be selected once per battle and only one doctrine can be active per unit."},
			{"name": "Outflank", "type": "Datasheet", "text": "When this unit makes an ingress move, it can be set up within your opponent’s deployment zone."}
		],
		"special_rules": ["Scouts 9", "Combat Doctrines", "Outflank"]
	}}

static func _legends_falchion_profiles() -> Dictionary:
	return {
		"falchion": {
			"name": "Falchion", "source_book_id": "000000356", "source_datasheet_id": "000001666", "source_role": "Titanic",
			"source_snapshot_id": VERIFIED_EXPORT_SNAPSHOT_ID, "source_export_updated_at": VERIFIED_EXPORT_UPDATED_AT,
			"source_manifest_sha256": VERIFIED_EXPORT_MANIFEST_SHA256, "source_slice_manifest_sha256": VERIFIED_EXPORT_SLICE_SHA256_BY_BOOK["000000356"],
			"source_url": "https://wahapedia.ru/wh40k11ed/factions/space-marines/Falchion", "source_scope": "Warhammer Legends",
			"points": 420, "points_by_models": {1: 420}, "second_plus_points_by_models": {1: 420}, "third_plus_points_by_models": {1: 420},
			"source_cost_sections": {"first": {"1": 420}, "second_plus": {"1": 420}, "third_plus": {"1": 420}},
			"models": 1, "max_supported_copies": 3, "damaged_threshold": 8,
			"base_size_source": "Use model", "base_radius_inches": 30.0 / 25.4, "base_geometry": "circular-model-footprint-proxy",
			"geometry_scope": "The verified source says Use model and gives no footprint diameter. The simulation uses a labelled 60 mm circular footprint proxy; exact physical model clearance is not certified.",
			"stats": {"movement_inches": 9, "toughness": 13, "save_target": 2, "wounds": 24, "leadership_target": 6, "objective_control": 8, "invulnerable_target": 0},
			"keywords": ["ADEPTUS ASTARTES", "FRAME", "SMOKE", "IMPERIUM", "TITANIC", "VEHICLE"],
			"default_loadout_by_role": {"Falchion": {"Armoured Tracks": 1, "Quad Lascannon": 2, "Twin Falchion Volcano Cannon": 1, "Twin Heavy Bolter": 1}},
			"options": {"optional-weapon": ["heavy-bolter", "heavy-flamer", "multi-melta", "storm-bolter"], "main-armament": ["quad-lascannons", "laser-destroyers"], "twin-heavy-bolter-replacement": ["twin-heavy-bolter", "twin-heavy-flamer"]},
			"ranged": [
				{"id": "quad-lascannon", "profiles": {"standard": _weapon("Quad Lascannon", 48.0, 4, 3, 12, -3, "D3+3", {})}},
				{"id": "quad-lascannon-2", "profiles": {"standard": _weapon("Quad Lascannon", 48.0, 4, 3, 12, -3, "D3+3", {})}},
				{"id": "twin-falchion-volcano-cannon", "profiles": {"standard": _weapon("Twin Falchion Volcano Cannon", 120.0, "D3+1", 3, 24, -4, 12, {"blast": 1, "twin-linked": true})}},
				{"id": "twin-heavy-bolter", "profiles": {"standard": _weapon("Twin Heavy Bolter", 36.0, 3, 3, 5, -1, 2, {"rapid-fire": 2, "twin-linked": true, "sustained-hits": 1})}}
			],
			"melee": [{"id": "armoured-tracks", "profiles": {"standard": _weapon("Armoured Tracks", 0.0, 6, 4, 8, 0, 1, {})}}],
			"additional_weapon_profiles": {"ranged": [
				{"id": "heavy-bolter", "profiles": {"standard": _weapon("Heavy Bolter", 36.0, 3, 3, 5, -1, 2, {"rapid-fire": 2, "sustained-hits": 1})}},
				{"id": "heavy-flamer", "profiles": {"standard": _weapon("Heavy Flamer", 12.0, 3, null, 5, -1, 1, {"torrent": true, "blast": 2})}},
				{"id": "laser-destroyer", "profiles": {"standard": _weapon("Laser Destroyer", 72.0, 2, 3, 14, -3, "D6+3", {"heavy": true})}},
				{"id": "multi-melta", "profiles": {"standard": _weapon("Multi-melta", 18.0, 2, 3, 10, -3, "D3+2", {"melta": 3})}},
				{"id": "quad-lascannon", "profiles": {"standard": _weapon("Quad Lascannon", 48.0, 4, 3, 12, -3, "D3+3", {})}},
				{"id": "storm-bolter", "profiles": {"standard": _weapon("Storm Bolter", 24.0, 2, 3, 5, -1, 1, {"rapid-fire": 2})}},
				{"id": "twin-heavy-bolter", "profiles": {"standard": _weapon("Twin Heavy Bolter", 36.0, 3, 3, 5, -1, 2, {"rapid-fire": 2, "twin-linked": true, "sustained-hits": 1})}},
				{"id": "twin-heavy-flamer", "profiles": {"standard": _weapon("Twin Heavy Flamer", 12.0, 3, null, 5, -1, 1, {"blast": 2, "twin-linked": true, "torrent": true})}}
			]},
			"abilities": [
				{"name": "Deadly Demise", "parameter": "D6+2", "type": "Core", "text": "Each time a model with this ability is destroyed, after any embarked units make their Emergency Disembark moves, roll one D6. On a 6, each unit within 6 inches suffers D6+2 mortal wounds; roll separately for each unit."},
				{"name": "Damaged", "parameter": "8", "type": "Core", "text": "While a model has 8 or fewer wounds remaining, it is damaged and its attacks have -1 to Hit rolls."},
				{"name": "Combat Doctrines", "type": "Faction", "text": "At the start of your Command phase, choose one Combat Doctrine for friendly ADEPTUS ASTARTES units with this ability until your next Command phase. Assault Doctrine permits charging after Advancing; Devastator Doctrine grants Assault to ranged weapons; Tactical Doctrine permits shooting and charging after Falling Back. Each doctrine can be selected once per battle and only one can be active per unit."},
				{"name": "Titan-killer", "type": "Datasheet", "text": "The Twin Falchion Volcano Cannon ranged attacks made by this unit against a MONSTER or VEHICLE unit have Devastating Wounds."}
			],
			"special_rules": ["Combat Doctrines", "Deadly Demise D6+2", "Damaged 8", "Titan-killer"]
		}
	}

static func _space_wolves_walker_profiles() -> Dictionary:
	var metadata := {
		"source_book_id": "000000036",
		"source_export_updated_at": "2026-10-28T23:48:19+03:00",
		"source_snapshot_id": "20261029T003124Z",
		"source_manifest_sha256": "457067e2a3aa94f341e020792d56dfae4a36fe30272d0daf7eeb1de6ed2dab9d",
		"source_slice_manifest_sha256": "d7e1cd38ee48ed72c881e42652e3cf185056736f1e373f625411e1e250dda764",
	}
	var profiles := {
		"bjorn-the-fell-handed": {
			"name": "Bjorn the Fell-handed", "source_datasheet_id": "000000302", "source_role": "Vehicle Epic Hero",
			"source_url": "https://wahapedia.ru/wh40k11ed/factions/space-marines/Bjorn-The-Fell-handed",
			"points": 160, "points_by_models": {1: 160}, "models": 1, "max_supported_copies": 1,
			"base_size_source_mm": 60, "base_radius_inches": 30.0 / 25.4,
			"stats": {"movement_inches": 9, "toughness": 10, "save_target": 2, "wounds": 8, "leadership_target": 6, "objective_control": 3, "invulnerable_target": 5},
			"keywords": ["SPACE WOLVES", "ADEPTUS ASTARTES", "VEHICLE", "SMOKE", "IMPERIUM", "DREADNOUGHT", "EPIC HERO", "CHARACTER", "WALKER"],
			"default_loadout_by_role": {"Bjorn the Fell-handed": {"Assault Cannon": 1, "Heavy Flamer": 1, "Trueclaw": 1}},
			"walker_loadout_options": {"ranged-primary": ["assault-cannon", "helfrost-cannon", "multi-melta"]},
			"ranged": [
				{"id": "assault-cannon", "profiles": {"standard": _weapon("Assault Cannon", 24.0, 6, 2, 6, -2, 1, {"sustained-hits": 1})}},
				{"id": "heavy-flamer", "profiles": {"standard": _weapon("Heavy Flamer", 12.0, 3, null, 5, -1, 1, {"torrent": true, "blast": 2})}},
			],
			"melee": [{"id": "trueclaw", "profiles": {"standard": _weapon("Trueclaw", 0.0, 6, 2, 12, -2, 3, {"lethal-hits": true})}}],
			"additional_weapon_profiles": {"ranged": [
				{"id": "helfrost-cannon", "profiles": {
					"dispersed": _weapon("Helfrost Cannon - Dispersed", 12.0, 3, null, 6, -1, 2, {"torrent": true}),
					"focused": _weapon("Helfrost Cannon - Focused", 36.0, 1, 2, 10, -3, 5, {})}},
				{"id": "multi-melta", "profiles": {"standard": _weapon("Multi-melta", 18.0, 2, 2, 10, -3, "D3+2", {"melta": 3})}},
			]},
		},
		"murderfang": {
			"name": "Murderfang", "source_datasheet_id": "000000314", "source_role": "Vehicle Epic Hero",
			"source_url": "https://wahapedia.ru/wh40k11ed/factions/space-marines/Murderfang",
			"points": 150, "points_by_models": {1: 150}, "models": 1, "max_supported_copies": 1,
			"base_size_source_mm": 60, "base_radius_inches": 30.0 / 25.4,
			"stats": {"movement_inches": 9, "toughness": 9, "save_target": 2, "wounds": 8, "leadership_target": 6, "objective_control": 0, "invulnerable_target": 0},
			"keywords": ["ADEPTUS ASTARTES", "SPACE WOLVES", "DREADNOUGHT", "CHARACTER", "EPIC HERO", "WULFEN", "VEHICLE", "IMPERIUM", "WALKER"],
			"default_loadout_by_role": {"Murderfang": {"Heavy Flamer": 1, "Murderclaws": 1, "Storm Bolter": 1}},
			"ranged": [
				{"id": "heavy-flamer", "profiles": {"standard": _weapon("Heavy Flamer", 12.0, 3, null, 5, -1, 1, {"blast": 2, "torrent": true})}},
				{"id": "storm-bolter", "profiles": {"standard": _weapon("Storm Bolter", 24.0, 2, 3, 5, -1, 1, {"rapid-fire": 2})}},
			],
			"melee": [{"id": "murderclaws", "profiles": {"standard": _weapon("Murderclaws", 0.0, 8, 3, 14, -2, 3, {"twin-linked": true, "sustained-hits": 1})}}],
		},
		"venerable-dreadnought": {
			"name": "Venerable Dreadnought", "source_datasheet_id": "000002801", "source_role": "Walker",
			"source_url": "https://wahapedia.ru/wh40k11ed/factions/space-marines/Venerable-Dreadnought-1",
			"points": 130, "points_by_models": {1: 130}, "third_plus_points_by_models": {1: 140}, "models": 1, "max_supported_copies": 3,
			"base_size_source_mm": 60, "base_radius_inches": 30.0 / 25.4,
			"stats": {"movement_inches": 8, "toughness": 9, "save_target": 2, "wounds": 8, "leadership_target": 6, "objective_control": 3, "invulnerable_target": 0},
			"keywords": ["SPACE WOLVES", "ADEPTUS ASTARTES", "SMOKE", "IMPERIUM", "DREADNOUGHT", "WALKER", "VEHICLE"],
			"default_loadout_by_role": {"Venerable Dreadnought": {"Assault Cannon": 1, "Dreadnought Combat Weapon": 1, "Storm Bolter": 1}},
			"walker_loadout_options": {"ranged-primary": ["assault-cannon", "helfrost-cannon", "multi-melta"], "ranged-secondary": ["storm-bolter", "heavy-flamer"], "melee-package": ["combat-weapon", "fenrisian-great-axe-blizzard-shield"]},
			"ranged": [
				{"id": "assault-cannon", "profiles": {"standard": _weapon("Assault Cannon", 24.0, 6, 3, 6, -2, 1, {"sustained-hits": 1})}},
				{"id": "storm-bolter", "profiles": {"standard": _weapon("Storm Bolter", 24.0, 2, 3, 5, -1, 1, {"rapid-fire": 2})}},
			],
			"melee": [{"id": "dreadnought-combat-weapon", "profiles": {"standard": _weapon("Dreadnought Combat Weapon", 0.0, 5, 3, 12, -2, 3, {})}}],
			"additional_weapon_profiles": {"ranged": [
				{"id": "heavy-flamer", "profiles": {"standard": _weapon("Heavy Flamer", 12.0, 3, null, 5, -1, 1, {"blast": 2, "torrent": true})}},
				{"id": "helfrost-cannon", "profiles": {
					"dispersed": _weapon("Helfrost Cannon - Dispersed", 12.0, 3, null, 6, -1, 2, {"torrent": true}),
					"focused": _weapon("Helfrost Cannon - Focused", 36.0, 1, 3, 10, -3, 5, {})}},
				{"id": "multi-melta", "profiles": {"standard": _weapon("Multi-melta", 18.0, 2, 3, 10, -3, "D3+2", {"melta": 3})}},
			], "melee": [
				{"id": "fenrisian-great-axe", "profiles": {
					"strike": _weapon("Fenrisian Great Axe - Strike", 0.0, 6, 3, 10, -2, "D3+3", {}),
					"sweep": _weapon("Fenrisian Great Axe - Sweep", 0.0, 12, 3, 6, -2, 1, {})}},
			]},
		},
		"wulfen-dreadnought": {
			"name": "Wulfen Dreadnought", "source_datasheet_id": "000004133", "source_role": "Walker",
			"source_url": "https://wahapedia.ru/wh40k11ed/factions/space-marines/Wulfen-Dreadnought-1",
			"points": 140, "points_by_models": {1: 140}, "third_plus_points_by_models": {1: 150}, "models": 1, "max_supported_copies": 3,
			"base_size_source_mm": 60, "base_radius_inches": 30.0 / 25.4,
			"stats": {"movement_inches": 9, "toughness": 9, "save_target": 2, "wounds": 8, "leadership_target": 6, "objective_control": 0, "invulnerable_target": 0},
			"keywords": ["ADEPTUS ASTARTES", "SPACE WOLVES", "IMPERIUM", "VEHICLE", "DREADNOUGHT", "WULFEN", "WALKER"],
			"default_loadout_by_role": {"Wulfen Dreadnought": {"Storm Bolter": 1, "Fenrisian Great Axe": 1, "Great Wolf Claw": 1}},
			"walker_loadout_options": {"ranged-secondary": ["storm-bolter", "heavy-flamer"], "melee-weapon": ["fenrisian-great-axe", "blizzard-shield"]},
			"ranged": [{"id": "storm-bolter", "profiles": {"standard": _weapon("Storm Bolter", 24.0, 2, 3, 5, -1, 1, {"rapid-fire": 2})}}],
			"melee": [
				{"id": "fenrisian-great-axe", "profiles": {
					"strike": _weapon("Fenrisian Great Axe - Strike", 0.0, 6, 3, 10, -2, "D3+3", {}),
					"sweep": _weapon("Fenrisian Great Axe - Sweep", 0.0, 12, 3, 6, -2, 1, {})}},
				{"id": "great-wolf-claw", "profiles": {"standard": _weapon("Great Wolf Claw", 0.0, 6, 3, 10, -3, 3, {})}},
			],
			"additional_weapon_profiles": {"ranged": [
				{"id": "heavy-flamer", "profiles": {"standard": _weapon("Heavy Flamer", 12.0, 3, null, 5, -1, 1, {"blast": 2, "torrent": true})}}
			]},
		},
	}
	for identity: String in profiles:
		profiles[identity].merge(metadata, true)
	return profiles


static func catalog() -> Dictionary:
	# Keep the canonical cache private; callers receive an isolated copy.
	return _all_profiles().duplicate(true)

static func _aethon_claws() -> Dictionary:
	var weapon := {"id": "claws-of-severax", "profiles": {"standard": _weapon("Claws of Severax", 0.0, 7, 2, 5, -2, 2, {"twin-linked": true, "sustained-hits": 2})}}
	weapon.profiles.standard.target_restricted_traits = {"sustained-hits": ["MONSTER", "VEHICLE"]}
	return weapon

static func _kor_sarro_anzuQ() -> Dictionary:
	var stats := _weapon("Anzuq", 18.0, 2, 3, 4, -1, 2, {"close-quarters": true, "devastating-wounds": true, "anti-infantry": 4})
	stats.target_required_traits = {"devastating-wounds": ["INFANTRY"]}
	return stats

static func profile(identity: String) -> Dictionary:
	return _all_profiles().get(identity, {}).duplicate(true)

static func rapier_carrier_weapons(primary: String = "quad-heavy-bolter") -> Dictionary:
	if primary not in ["quad-heavy-bolter", "graviton-cannon", "laser-destroyer", "quad-launcher"]: return {}
	var data := profile("rapier-carrier")
	if data.is_empty(): return {}
	var ranged: Array = data.ranged.duplicate(true)
	if primary != "quad-heavy-bolter":
		for weapon: Dictionary in data.get("additional_weapon_profiles", {}).get("ranged", []):
			if str(weapon.get("id", "")) == primary:
				ranged[1] = weapon.duplicate(true)
				break
	if ranged.size() < 2 or str(ranged[1].get("id", "")) != primary: return {}
	return {"ranged": ranged, "melee": data.melee.duplicate(true), "primary": primary}

static func centurion_devastator_weapons(bolter_replacement: String = "centurion-bolters", grav_replacement: String = "grav-cannon") -> Dictionary:
	if bolter_replacement not in ["centurion-bolters", "centurion-missile-launcher"]: return {}
	if grav_replacement not in ["grav-cannon", "twin-heavy-bolter", "twin-lascannon"]: return {}
	var data := profile("centurion-devastator-squad")
	if data.is_empty(): return {}
	var ranged: Array = data.ranged.duplicate(true)
	if bolter_replacement != "centurion-bolters": ranged[0] = _profile_weapon(data, "ranged", bolter_replacement)
	if grav_replacement != "grav-cannon": ranged[1] = _profile_weapon(data, "ranged", grav_replacement)
	if ranged.size() != 2 or str(ranged[0].get("id", "")) != bolter_replacement or str(ranged[1].get("id", "")) != grav_replacement: return {}
	return {"ranged": ranged, "melee": data.melee.duplicate(true), "bolters": bolter_replacement, "support": grav_replacement}

static func centurion_assault_weapons(assault_launcher: bool = false, twin_meltagun: bool = false) -> Dictionary:
	var data := profile("centurion-assault-squad")
	if data.is_empty(): return {}
	var ranged: Array = data.ranged.duplicate(true)
	if assault_launcher:
		var bolter_index := -1
		for index: int in ranged.size():
			if str(ranged[index].get("id", "")) == "centurion-bolters": bolter_index = index
		if bolter_index < 0: return {}
		ranged.remove_at(bolter_index)
	if twin_meltagun:
		var flamer_index := -1
		for index: int in ranged.size():
			if str(ranged[index].get("id", "")) == "twin-flamer": flamer_index = index
		if flamer_index < 0: return {}
		var meltagun := additional_weapon("centurion-assault-squad", "ranged", "twin-meltagun")
		if meltagun.is_empty(): return {}
		ranged[flamer_index] = meltagun
	return {"ranged": ranged, "melee": data.melee.duplicate(true), "assault_launcher": assault_launcher, "twin_meltagun": twin_meltagun}

static func vindicator_weapons(storm_bolter: bool = false, hunter_killer_missile: bool = false) -> Dictionary:
	var data := profile("vindicator")
	if data.is_empty(): return {}
	var ranged: Array = data.ranged.duplicate(true)
	if hunter_killer_missile:
		var missile := additional_weapon("vindicator", "ranged", "hunter-killer-missile")
		if missile.is_empty(): return {}
		ranged.append(missile)
	if storm_bolter:
		var bolter := additional_weapon("vindicator", "ranged", "storm-bolter")
		if bolter.is_empty(): return {}
		ranged.append(bolter)
	return {"ranged": ranged, "melee": data.melee.duplicate(true), "storm_bolter": storm_bolter, "hunter_killer_missile": hunter_killer_missile}

static func rhino_weapons(hunter_killer_missile: bool = false) -> Dictionary:
	return _rhino_weapons("rhino", hunter_killer_missile)

static func rhino_primaris_weapons(hunter_killer_missile: bool = false) -> Dictionary:
	return _rhino_weapons("rhino-primaris", hunter_killer_missile)

static func _rhino_weapons(identity: String, hunter_killer_missile: bool) -> Dictionary:
	var data := profile(identity)
	if data.is_empty(): return {}
	var ranged: Array = data.get("ranged", []).duplicate(true)
	if hunter_killer_missile:
		if "Hunter-killer Missile" not in data.get("transport", {}).get("options", {}).get("add", []): return {}
		var missile := additional_weapon(identity, "ranged", "hunter-killer-missile")
		if missile.is_empty(): return {}
		ranged.append(missile)
	return {"ranged": ranged, "melee": data.get("melee", []).duplicate(true)}

static func predator_annihilator_weapons(heavy_bolters: bool = false, hunter_killer_missile: bool = false, storm_bolter: bool = false) -> Dictionary:
	var data := profile("predator-annihilator")
	if data.is_empty(): return {}
	var ranged: Array = data.ranged.duplicate(true)
	if heavy_bolters:
		var heavy := additional_weapon("predator-annihilator", "ranged", "heavy-bolter")
		if heavy.is_empty(): return {}
		ranged[0] = heavy.duplicate(true)
		ranged[1] = heavy.duplicate(true)
	if hunter_killer_missile:
		var missile := additional_weapon("predator-annihilator", "ranged", "hunter-killer-missile")
		if missile.is_empty(): return {}
		ranged.append(missile)
	if storm_bolter:
		var bolter := additional_weapon("predator-annihilator", "ranged", "storm-bolter")
		if bolter.is_empty(): return {}
		ranged.append(bolter)
	return {"ranged": ranged, "melee": data.melee.duplicate(true), "heavy_bolters": heavy_bolters, "hunter_killer_missile": hunter_killer_missile, "storm_bolter": storm_bolter}

static func predator_destructor_weapons(heavy_bolters: bool = false, hunter_killer_missile: bool = false, storm_bolter: bool = false) -> Dictionary:
	var data := profile("predator-destructor")
	if data.is_empty(): return {}
	var ranged: Array = data.ranged.duplicate(true)
	if heavy_bolters:
		var heavy := additional_weapon("predator-destructor", "ranged", "heavy-bolter")
		if heavy.is_empty(): return {}
		ranged[0] = heavy.duplicate(true)
		ranged[1] = heavy.duplicate(true)
	if hunter_killer_missile:
		var missile := additional_weapon("predator-destructor", "ranged", "hunter-killer-missile")
		if missile.is_empty(): return {}
		ranged.append(missile)
	if storm_bolter:
		var bolter := additional_weapon("predator-destructor", "ranged", "storm-bolter")
		if bolter.is_empty(): return {}
		ranged.append(bolter)
	return {"ranged": ranged, "melee": data.melee.duplicate(true), "heavy_bolters": heavy_bolters, "hunter_killer_missile": hunter_killer_missile, "storm_bolter": storm_bolter}

static func whirlwind_weapons(hunter_killer_missile: bool = false, storm_bolter: bool = false) -> Dictionary:
	var data := profile("whirlwind")
	if data.is_empty(): return {}
	var ranged: Array = data.ranged.duplicate(true)
	if hunter_killer_missile:
		var missile := additional_weapon("whirlwind", "ranged", "hunter-killer-missile")
		if missile.is_empty(): return {}
		ranged.append(missile)
	if storm_bolter:
		var bolter := additional_weapon("whirlwind", "ranged", "storm-bolter")
		if bolter.is_empty(): return {}
		ranged.append(bolter)
	return {"ranged": ranged, "melee": data.melee.duplicate(true), "hunter_killer_missile": hunter_killer_missile, "storm_bolter": storm_bolter}

static func space_wolves_walker_weapons(identity: String, ranged_primary: String = "", ranged_secondary: String = "", melee_package: String = "") -> Dictionary:
	if identity not in ["bjorn-the-fell-handed", "murderfang", "venerable-dreadnought", "wulfen-dreadnought"]: return {}
	var data := profile(identity)
	if data.is_empty(): return {}
	var ranged: Array = data.get("ranged", []).duplicate(true)
	var melee: Array = data.get("melee", []).duplicate(true)
	var shield := false
	var alternatives: Dictionary = data.get("additional_weapon_profiles", {})
	match identity:
		"bjorn-the-fell-handed":
			if ranged_primary.is_empty(): ranged_primary = "assault-cannon"
			if ranged_primary not in ["assault-cannon", "helfrost-cannon", "multi-melta"]: return {}
			if ranged_primary != "assault-cannon": ranged[0] = _walker_alternate_weapon(alternatives, "ranged", ranged_primary)
		"venerable-dreadnought":
			if ranged_primary.is_empty(): ranged_primary = "assault-cannon"
			if ranged_secondary.is_empty(): ranged_secondary = "storm-bolter"
			if melee_package.is_empty(): melee_package = "combat-weapon"
			if ranged_primary not in ["assault-cannon", "helfrost-cannon", "multi-melta"] or ranged_secondary not in ["storm-bolter", "heavy-flamer"] or melee_package not in ["combat-weapon", "fenrisian-great-axe-blizzard-shield"]: return {}
			if melee_package == "fenrisian-great-axe-blizzard-shield" and ranged_primary != "assault-cannon": return {}
			if ranged_primary != "assault-cannon": ranged[0] = _walker_alternate_weapon(alternatives, "ranged", ranged_primary)
			if ranged_secondary != "storm-bolter": ranged[1] = _walker_alternate_weapon(alternatives, "ranged", ranged_secondary)
			if melee_package == "fenrisian-great-axe-blizzard-shield":
				ranged.remove_at(0)
				melee = [_walker_alternate_weapon(alternatives, "melee", "fenrisian-great-axe")]
				shield = true
		"wulfen-dreadnought":
			if ranged_secondary.is_empty(): ranged_secondary = "storm-bolter"
			if melee_package.is_empty(): melee_package = "fenrisian-great-axe"
			if ranged_secondary not in ["storm-bolter", "heavy-flamer"] or melee_package not in ["fenrisian-great-axe", "blizzard-shield"]: return {}
			if ranged_secondary != "storm-bolter": ranged[0] = _walker_alternate_weapon(alternatives, "ranged", ranged_secondary)
			if melee_package == "blizzard-shield":
				melee = [melee[1].duplicate(true)]
				shield = true
	return {"ranged": ranged, "melee": melee, "blizzard_shield": shield, "ranged_primary": ranged_primary, "ranged_secondary": ranged_secondary, "melee_package": melee_package}

static func _walker_alternate_weapon(alternatives: Dictionary, category: String, weapon_id: String) -> Dictionary:
	for weapon: Dictionary in alternatives.get(category, []):
		if str(weapon.get("id", "")) == weapon_id: return weapon.duplicate(true)
	return {}

static func deathwatch_veteran_weapons(is_sergeant: bool, loadout: String = "default", sergeant_ranged: String = "boltgun", sergeant_melee: String = "power-weapon") -> Dictionary:
	var data := profile("deathwatch-veterans")
	if data.is_empty(): return {}
	var ranged: Array = data.ranged.duplicate(true)
	var melee: Array = data.melee.duplicate(true)
	if not is_sergeant and loadout != "default":
		ranged = []
		melee = []
		match loadout:
			"stalker-pattern-boltgun":
				ranged = [_profile_weapon(data, "ranged", loadout)]
				melee = [_profile_weapon(data, "melee", "knives-and-fists")]
			"infernus-heavy-bolter":
				ranged = [_profile_weapon(data, "ranged", loadout)]
				melee = [_profile_weapon(data, "melee", "knives-and-fists")]
			"deathwatch-shotgun":
				ranged = [_profile_weapon(data, "ranged", loadout)]
				melee = [_profile_weapon(data, "melee", "knives-and-fists")]
			"heavy-thunder-hammer": melee = [_profile_weapon(data, "melee", loadout)]
			"frag-cannon":
				ranged = [_profile_weapon(data, "ranged", loadout)]
				melee = [_profile_weapon(data, "melee", "knives-and-fists")]
			"black-shield-blades": melee = [_profile_weapon(data, "melee", loadout)]
			"boltgun-storm-shield": ranged = [data.ranged[0].duplicate(true)]
			"power-weapon-storm-shield": melee = [data.melee[0].duplicate(true)]
			_:
				return {}
	if is_sergeant:
		if loadout != "default": return {}
		if sergeant_ranged == "combi-weapon": ranged = [_profile_weapon(data, "ranged", "combi-weapon")]
		elif sergeant_ranged != "boltgun": return {}
		if sergeant_melee == "xenophase-blade": melee = [_profile_weapon(data, "melee", "xenophase-blade")]
		elif sergeant_melee != "power-weapon": return {}
	elif sergeant_ranged != "boltgun" or sergeant_melee != "power-weapon":
		return {}
	if ranged.any(func(weapon: Dictionary) -> bool: return weapon.is_empty()) or melee.any(func(weapon: Dictionary) -> bool: return weapon.is_empty()): return {}
	return {"ranged": ranged, "melee": melee}

static func _profile_weapon(data: Dictionary, category: String, weapon_id: String) -> Dictionary:
	for weapon: Dictionary in data.get(category, []):
		if str(weapon.get("id", "")) == weapon_id: return weapon.duplicate(true)
	for weapon: Dictionary in data.get("additional_weapon_profiles", {}).get(category, []):
		if str(weapon.get("id", "")) == weapon_id: return weapon.duplicate(true)
	return {}

static func wolf_guard_terminator_weapons(loadout: String = "default") -> Dictionary:
	var data := profile("wolf-guard-terminators")
	if data.is_empty() or loadout not in data.options.pack_leader_loadouts + data.options.terminator_loadouts: return {}
	var ranged: Array[Dictionary] = []
	var melee: Array[Dictionary] = []
	match loadout:
		"default", "storm-shield":
			if loadout == "default": ranged.append(_profile_weapon(data, "ranged", "storm-bolter"))
			melee.append(_profile_weapon(data, "melee", "master-crafted-power-weapon"))
		"assault-cannon-power-fist":
			ranged.append(_profile_weapon(data, "ranged", "assault-cannon"))
			melee.append(_profile_weapon(data, "melee", "power-fist"))
		"relic-greataxe": melee.append(_profile_weapon(data, "melee", "relic-greataxe"))
		"twin-lightning-claws": melee.append(_profile_weapon(data, "melee", "twin-lightning-claws"))
	if ranged.has({}) or melee.has({}): return {}
	return {"ranged": ranged, "melee": melee}

static func wolf_guard_battle_leader_weapons(ranged_loadout: String = "plasma-pistol", melee_loadout: String = "master-crafted-power-weapon") -> Dictionary:
	var data := profile("wolf-guard-battle-leader")
	if data.is_empty() or ranged_loadout not in data.options.ranged_loadouts or melee_loadout not in data.options.melee_loadouts: return {}
	var ranged: Array[Dictionary] = []
	if ranged_loadout == "plasma-pistol": ranged.append(_profile_weapon(data, "ranged", "plasma-pistol"))
	var melee: Array[Dictionary] = [_profile_weapon(data, "melee", "master-crafted-power-weapon") if melee_loadout == "master-crafted-power-weapon" else _profile_weapon(data, "melee", "thunder-hammer")]
	if (ranged_loadout == "plasma-pistol" and ranged.has({})) or melee.has({}): return {}
	return {"ranged": ranged, "melee": melee}

static func thunderwolf_cavalry_weapons(loadout: String = "default") -> Dictionary:
	var data := profile("thunderwolf-cavalry")
	if data.is_empty() or loadout not in data.options.loadouts: return {}
	var ranged: Array[Dictionary] = []
	match loadout:
		"default": ranged.append(_profile_weapon(data, "ranged", "bolt-pistol"))
		"plasma-pistol": ranged.append(_profile_weapon(data, "ranged", "plasma-pistol"))
		"boltgun-storm-shield": ranged.append(_profile_weapon(data, "ranged", "boltgun"))
	var melee: Array[Dictionary] = [
		_profile_weapon(data, "melee", "teeth-and-claws"),
		_profile_weapon(data, "melee", "wolf-guard-weapon")
	]
	if ranged.has({}) or melee.has({}): return {}
	return {"ranged": ranged, "melee": melee}

static func wulfen_weapons(loadout: String = "death-totem") -> Dictionary:
	var data := profile("wulfen")
	if data.is_empty() or loadout not in data.options.loadouts: return {}
	var ranged: Array[Dictionary] = []
	if loadout == "stormfrag-auto-launcher": ranged.append(_profile_weapon(data, "ranged", loadout))
	var melee: Array[Dictionary] = [_profile_weapon(data, "melee", "wulfen-weapons")]
	if ranged.has({}) or melee.has({}): return {}
	return {"ranged": ranged, "melee": melee}

static func wulfen_storm_shields_weapons(loadout: String = "stormfrag-auto-launcher") -> Dictionary:
	var data := profile("wulfen-with-storm-shields")
	if data.is_empty() or loadout not in data.options.loadouts: return {}
	var ranged: Array[Dictionary] = []
	if loadout == "stormfrag-auto-launcher": ranged.append(_profile_weapon(data, "ranged", loadout))
	var melee: Array[Dictionary] = [_profile_weapon(data, "melee", "thunder-hammer")]
	if ranged.has({}) or melee.has({}): return {}
	return {"ranged": ranged, "melee": melee}

static func wolf_scouts_model_loadout(model_index: int, model_count: int, scout_loadout: String = "default") -> Dictionary:
	var data := profile("wolf-scouts")
	var options: Array = data.get("options", {}).get("wolf_scout_loadouts", [])
	if data.is_empty() or model_count not in [6, 12] or model_index < 0 or model_index >= model_count: return {}
	var hunting_wolves := 2 if model_count == 12 else 1
	var role := "Wolf Scout Pack Leader" if model_index == 0 else "Hunting Wolf" if model_index <= hunting_wolves else "Wolf Scout"
	if role != "Wolf Scout" and scout_loadout != "default": return {}
	if role == "Wolf Scout" and scout_loadout not in options: return {}
	var stats: Dictionary
	var radius := 16.0 / 25.4
	var ranged: Array[Dictionary] = []
	var melee: Array[Dictionary] = []
	if role == "Hunting Wolf":
		stats = {"movement_inches": 10, "toughness": 4, "save_target": 6, "wounds": 1, "leadership_target": 8, "objective_control": 0, "invulnerable_target": 0}
		radius = 30.0 / 25.4
		melee.append(_profile_weapon(data, "melee", "teeth-and-claws"))
	elif role == "Wolf Scout Pack Leader":
		stats = {"movement_inches": 8, "toughness": 4, "save_target": 3, "wounds": 2, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 0}
		ranged.append(_profile_weapon(data, "ranged", "plasma-pistol"))
		melee.append(_profile_weapon(data, "melee", "power-weapon"))
	else:
		stats = {"movement_inches": 8, "toughness": 4, "save_target": 3, "wounds": 2, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 0}
		match scout_loadout:
			"default":
				ranged.append(_profile_weapon(data, "ranged", "plasma-pistol"))
				melee.append(_profile_weapon(data, "melee", "combat-knife"))
			"bolt-pistol": ranged.append(_profile_weapon(data, "ranged", "bolt-pistol"))
			"runic-stave": melee.append(_profile_weapon(data, "melee", "runic-stave"))
			"thunderclap": ranged.append(_profile_weapon(data, "ranged", "thunderclap"))
			"instigator-bolt-carbine":
				var carbine := _profile_weapon(data, "ranged", "instigator-bolt-carbine")
				carbine.profiles.standard.target_restricted_traits = {"lethal-hits": ["MONSTER", "VEHICLE"]}
				ranged.append(carbine)
				melee.append(_profile_weapon(data, "melee", "combat-knife"))
			"plasma-gun":
				ranged.append(_profile_weapon(data, "ranged", "plasma-gun"))
				melee.append(_profile_weapon(data, "melee", "combat-knife"))
	if ranged.has({}) or melee.has({}): return {}
	return {"role": role, "stats": stats, "base_radius_inches": radius, "ranged": ranged, "melee": melee}

static func blood_claws_pack_leader_weapons(pistol_package: String = "bolt-pistol", melee_package: String = "chainsword") -> Dictionary:
	var data := profile("blood-claws")
	if data.is_empty() or pistol_package not in data.options.pack_leader_ranged_packages or melee_package not in data.options.pack_leader_melee_packages: return {}
	var ranged := [_profile_weapon(data, "ranged", pistol_package)]
	var melee := [_profile_weapon(data, "melee", melee_package)]
	if ranged.has({}) or melee.has({}): return {}
	return {"ranged": ranged, "melee": melee}

static func grey_hunters_pack_leader_weapons(pistol_package: String = "bolt-pistol", melee_package: String = "chainsword") -> Dictionary:
	var data := profile("grey-hunters")
	if data.is_empty() or pistol_package not in data.options.pack_leader_ranged_packages or melee_package not in data.options.pack_leader_melee_packages: return {}
	var ranged := [_profile_weapon(data, "ranged", "bolt-carbine"), _profile_weapon(data, "ranged", pistol_package)]
	var melee := [_profile_weapon(data, "melee", melee_package)]
	if ranged.has({}) or melee.has({}): return {}
	return {"ranged": ranged, "melee": melee}

static func grimaldus_model_loadout(model_index: int) -> Dictionary:
	if model_index == 0:
		return {
			"role": "Chaplain Grimaldus",
			"keywords": ["INFANTRY", "CHARACTER", "EPIC HERO", "CHAPLAIN", "IMPERIUM", "TACTICUS", "ADEPTUS ASTARTES", "BLACK TEMPLARS"],
			"stats": {"movement_inches": 6, "toughness": 5, "save_target": 3, "wounds": 5, "leadership_target": 5, "objective_control": 1, "invulnerable_target": 4},
			"base_radius_inches": 20.0 / 25.4,
			"ranged": [{"id": "plasma-pistol", "physical_weapon_id": "plasma-pistol", "profiles": {
				"standard": _weapon("Plasma Pistol - Standard", 12.0, 1, 2, 7, -2, 1, {"close-quarters": true}),
				"supercharge": _weapon("Plasma Pistol - Supercharge", 12.0, 1, 2, 8, -3, 2, {"close-quarters": true, "hazardous": true})
			}}],
			"melee": [{"id": "artificer-crozius", "physical_weapon_id": "artificer-crozius", "profiles": {"standard": _weapon("Artificer crozius", 0.0, 6, 2, 6, -2, 2, {})}}]
		}
	return {
		"role": "Cenobyte Servitor",
		"keywords": ["INFANTRY", "IMPERIUM", "TACTICUS", "ADEPTUS ASTARTES", "BLACK TEMPLARS"],
		"stats": {"movement_inches": 6, "toughness": 4, "save_target": 3, "wounds": 1, "leadership_target": 8, "objective_control": 1, "invulnerable_target": 4},
		"base_radius_inches": 14.25 / 25.4,
		"ranged": [],
		"melee": [{"id": "servitor-combat-weapon", "physical_weapon_id": "servitor-combat-weapon", "profiles": {"standard": _weapon("Close combat weapon", 0.0, 1, 4, 3, 0, 1, {})}}]
	}

static func castellan_weapons(ranged_package: String = "combi-weapon", melee_package: String = "master-crafted-power-weapon") -> Dictionary:
	var data := profile("castellan")
	if data.is_empty() or ranged_package not in data.options.ranged_packages or melee_package not in data.options.melee_packages: return {}
	var ranged: Array = [data.ranged[0].duplicate(true)] if ranged_package == "combi-weapon" else [data.additional_weapon_profiles.ranged[0].duplicate(true)]
	var melee: Array = [data.melee[0].duplicate(true)] if melee_package == "master-crafted-power-weapon" else [data.additional_weapon_profiles.melee[0].duplicate(true)]
	return {"ranged": ranged, "melee": melee}

static func marshal_weapons(ranged_package: String = "plasma-pistol") -> Dictionary:
	var data := profile("marshal")
	if data.is_empty() or ranged_package not in data.options.ranged_packages: return {}
	var ranged: Array = [data.ranged[0].duplicate(true)] if ranged_package == "plasma-pistol" else [data.additional_weapon_profiles.ranged[0].duplicate(true)]
	return {"ranged": ranged, "melee": data.melee.duplicate(true)}

static func tarantula_sentry_battery_weapons(primary: String = "twin-heavy-bolter") -> Dictionary:
	if primary not in ["twin-heavy-bolter", "twin-lascannon"]: return {}
	var data := profile("tarantula-sentry-battery")
	if data.is_empty(): return {}
	var ranged: Array = data.ranged.duplicate(true) if primary == "twin-heavy-bolter" else data.get("additional_weapon_profiles", {}).get("ranged", []).duplicate(true)
	return {"ranged": ranged}

static func baal_predator_weapons(primary_cannon: String = "twin-assault-cannon", sponson_package: String = "none", storm_bolter: bool = false, hunter_killer_missile: bool = false) -> Array[Dictionary]:
	var data := profile("baal-predator")
	if data.is_empty() or primary_cannon not in data.options.primary_cannon or sponson_package not in data.options.sponson_package: return []
	var result: Array[Dictionary] = []
	var cannon: Dictionary = data.ranged[0].duplicate(true) if primary_cannon == "twin-assault-cannon" else additional_weapon("baal-predator", "ranged", primary_cannon)
	if cannon.is_empty(): return []
	result.append(cannon)
	match sponson_package:
		"heavy-bolters":
			for weapon_id: String in ["heavy-bolter-sponson-left", "heavy-bolter-sponson-right"]:
				var weapon := additional_weapon("baal-predator", "ranged", weapon_id)
				if weapon.is_empty(): return []
				result.append(weapon)
		"heavy-flamers":
			for weapon_id: String in ["heavy-flamer-sponson-left", "heavy-flamer-sponson-right"]:
				var weapon := additional_weapon("baal-predator", "ranged", weapon_id)
				if weapon.is_empty(): return []
				result.append(weapon)
	if storm_bolter:
		var storm := additional_weapon("baal-predator", "ranged", "storm-bolter")
		if storm.is_empty(): return []
		result.append(storm)
	if hunter_killer_missile:
		var missile := additional_weapon("baal-predator", "ranged", "hunter-killer-missile")
		if missile.is_empty(): return []
		result.append(missile)
	return result

static func death_company_dreadnought_weapons(twin_multi_melta: bool = false, blood_talons: bool = false) -> Dictionary:
	var data := profile("death-company-dreadnought")
	if data.is_empty(): return {}
	var ranged: Array[Dictionary] = []
	if not blood_talons: ranged.append(data.ranged[0].duplicate(true))
	var heavy_weapon: Dictionary = additional_weapon("death-company-dreadnought", "ranged", "twin-multi-melta-death-company-dreadnought") if twin_multi_melta else data.ranged[1].duplicate(true)
	if heavy_weapon.is_empty(): return {}
	ranged.append(heavy_weapon)
	ranged.append(data.ranged[2].duplicate(true))
	var melee: Dictionary = additional_weapon("death-company-dreadnought", "melee", "blood-talons") if blood_talons else data.melee[0].duplicate(true)
	if melee.is_empty(): return {}
	return {"ranged": ranged, "melee": [melee]}

static func _death_company_squad_profile(jump_packs: bool) -> Dictionary:
	var identity := "death-company-marines-with-jump-packs" if jump_packs else "death-company-marines"
	var display_name := "Death Company Marines With Jump Packs" if jump_packs else "Death Company Marines"
	var datasheet_id := "000002737" if jump_packs else "000001997"
	var cost := {5: 130, 10: 260} if jump_packs else {5: 90, 10: 170}
	var third_cost := {5: 160, 10: 290} if jump_packs else {5: 105, 10: 185}
	var keywords: Array[String] = ["INFANTRY", "EXPLOSIVES", "DEATH COMPANY", "IMPERIUM", "TACTICUS"]
	if jump_packs:
		keywords.append("JUMP PACK")
		keywords.append("FLY")
	keywords.append("ADEPTUS ASTARTES")
	keywords.append("BLOOD ANGELS")
	return {
		"name": display_name, "source_book_id": "000000021", "source_datasheet_id": datasheet_id,
		"source_export_updated_at": "2026-10-21T16:06:23+03:00", "source_snapshot_id": "20261021T130623Z",
		"source_manifest_sha256": "169db99791a91582fd043902303e73c4af83ec63e96c01817ce52cb5ce4deccf",
		"source_slice_manifest_sha256": "74de1b23c1319c395f9071449b47531870067eb0aa9c2de3ff6110ccd9e162c5",
		"points": int(cost[5]), "points_by_models": cost, "third_plus_points_by_models": third_cost,
		"max_supported_copies": 3, "models": 5, "base_size_source_mm": 32, "base_radius_inches": 16.0 / 25.4,
		"stats": {"movement_inches": 12 if jump_packs else 6, "toughness": 5, "save_target": 3, "wounds": 2, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 0},
		"keywords": keywords,
		"options": {"melee_packages": ["chainsword", "eviscerator", "power-fist", "power-weapon"] if jump_packs else ["chainsword", "bolt-rifle-fire", "eviscerator", "power-fist", "power-weapon", "thunder-hammer"], "pistol_packages": ["heavy-bolt-pistol", "hand-flamer", "inferno-pistol", "plasma-pistol"]},
		"ranged": [_death_company_heavy_bolt_pistol()],
		"melee": [_death_company_chainsword()],
		"additional_weapon_profiles": {"ranged": _death_company_optional_ranged(jump_packs), "melee": _death_company_optional_melee(jump_packs)}
	}

static func death_company_melee_options(identity: String) -> Array[String]:
	var profile_record := profile(identity)
	var options: Array[String] = []
	for option: Variant in profile_record.get("options", {}).get("melee_packages", []):
		if option is String: options.append(str(option))
	return options

static func death_company_pistol_options(identity: String) -> Array[String]:
	var profile_record := profile(identity)
	var options: Array[String] = []
	for option: Variant in profile_record.get("options", {}).get("pistol_packages", []):
		if option is String: options.append(str(option))
	return options

static func death_company_loadout_limits_valid(identity: String, model_count: int, melee_packages: Array, pistol_packages: Array, grenade_launchers: Array) -> bool:
	if identity not in ["death-company-marines", "death-company-marines-with-jump-packs"] or model_count not in [5, 10]: return false
	if melee_packages.size() != model_count or pistol_packages.size() != model_count or grenade_launchers.size() != model_count: return false
	var jump_packs := identity == "death-company-marines-with-jump-packs"
	var limit_per_five := floori(float(model_count) / 5.0)
	var counts := {"eviscerator": 0, "power-fist": 0, "power-weapon": 0, "thunder-hammer": 0, "bolt-rifle-fire": 0,
		"hand-flamer": 0, "inferno-pistol": 0, "plasma-pistol": 0, "grenade-launcher": 0}
	var allowed_melee := death_company_melee_options(identity)
	var allowed_pistols := death_company_pistol_options(identity)
	for index in range(model_count):
		var melee_package := str(melee_packages[index])
		var pistol_package := str(pistol_packages[index])
		if melee_package not in allowed_melee or pistol_package not in allowed_pistols: return false
		if bool(grenade_launchers[index]) and (jump_packs or melee_package != "bolt-rifle-fire"): return false
		counts[melee_package] = int(counts.get(melee_package, 0)) + 1
		if pistol_package != "heavy-bolt-pistol": counts[pistol_package] = int(counts.get(pistol_package, 0)) + 1
		if bool(grenade_launchers[index]): counts["grenade-launcher"] = int(counts["grenade-launcher"]) + 1
	if counts.eviscerator > limit_per_five or counts["power-fist"] > limit_per_five: return false
	if jump_packs:
		if counts["power-weapon"] > 2 * limit_per_five or counts["hand-flamer"] > limit_per_five or counts["inferno-pistol"] > limit_per_five or counts["plasma-pistol"] > 2 * limit_per_five: return false
	else:
		if counts["power-weapon"] + counts["thunder-hammer"] + counts["power-fist"] > 1: return false
		if counts["hand-flamer"] + counts["inferno-pistol"] + counts["plasma-pistol"] > 1: return false
		if counts["bolt-rifle-fire"] + counts["eviscerator"] + counts["power-fist"] + counts["power-weapon"] + counts["thunder-hammer"] > model_count: return false
		if counts["grenade-launcher"] > limit_per_five: return false
	return true

static func death_company_model_weapons(identity: String, melee_package: String = "chainsword", pistol_package: String = "heavy-bolt-pistol", grenade_launcher: bool = false) -> Dictionary:
	if melee_package not in death_company_melee_options(identity) or pistol_package not in death_company_pistol_options(identity): return {}
	var jump_packs := identity == "death-company-marines-with-jump-packs"
	if grenade_launcher and (jump_packs or melee_package != "bolt-rifle-fire"): return {}
	var profile_record := profile(identity)
	if profile_record.is_empty(): return {}
	var ranged: Array[Dictionary] = []
	if pistol_package == "heavy-bolt-pistol": ranged.append(profile_record.ranged[0].duplicate(true))
	else:
		var pistol := additional_weapon(identity, "ranged", pistol_package)
		if pistol.is_empty(): return {}
		ranged.append(pistol)
	if melee_package == "bolt-rifle-fire":
		var rifle := additional_weapon(identity, "ranged", "bolt-rifle-fire")
		var combat_blade := additional_weapon(identity, "melee", "combat-blade")
		if rifle.is_empty() or combat_blade.is_empty(): return {}
		ranged.append(rifle)
		var melee: Array[Dictionary] = [combat_blade]
		if grenade_launcher:
			var launcher := additional_weapon(identity, "ranged", "grenade-launcher")
			if launcher.is_empty(): return {}
			ranged.append(launcher)
		return {"ranged": ranged, "melee": melee}
	var melee: Array[Dictionary] = []
	if melee_package == "chainsword": melee.append(profile_record.melee[0].duplicate(true))
	else:
		var replacement := additional_weapon(identity, "melee", melee_package)
		if replacement.is_empty(): return {}
		melee.append(replacement)
	return {"ranged": ranged, "melee": melee}

static func _chapter_vehicle_profiles(base_profiles: Dictionary = {}) -> Dictionary:
	var bases := base_profiles.duplicate(true)
	if bases.is_empty():
		bases = _build_profiles()
		bases.merge(transport_profiles(), true)
	var result := {}
	for identity: String in BLACK_TEMPLARS_VEHICLE_SOURCES:
		var source: Dictionary = BLACK_TEMPLARS_VEHICLE_SOURCES[identity]
		var base: Dictionary = bases.get(str(source.get("base", "")), {})
		if base.is_empty(): continue
		var profile: Dictionary = base.duplicate(true)
		profile.name = source.name
		profile.source_book_id = "000000162"
		profile.source_datasheet_id = source.datasheet_id
		profile.source_snapshot_id = CHAPTER_VEHICLE_SOURCE_SNAPSHOT
		profile.source_export_updated_at = CHAPTER_VEHICLE_SOURCE_UPDATED_AT
		profile.source_manifest_sha256 = CHAPTER_VEHICLE_SOURCE_MANIFEST_SHA256
		profile.source_slice_manifest_sha256 = CHAPTER_VEHICLE_SLICE_MANIFEST_SHA256
		profile.points = int(source.cost)
		profile.points_by_models = {1: int(source.cost)}
		profile.third_plus_points_by_models = {1: int(source.third_cost)}
		profile.max_supported_copies = 3
		profile.points_source = "wahapedia_e11_local_export_2026_10_21_black_templars_app"
		profile.wargear_costs = source.wargear_costs.duplicate(true)
		profile.keywords = source.keywords.duplicate()
		if source.has("fourth_cost"):
			profile.fourth_plus_points_by_models = {1: int(source.fourth_cost)}
		if source.has("excluded_weapon_profiles"):
			var excluded: Array = source.excluded_weapon_profiles
			var additional: Dictionary = profile.get("additional_weapon_profiles", {})
			for group: String in additional:
				additional[group] = (additional[group] as Array).filter(func(weapon: Dictionary) -> bool: return str(weapon.get("id", "")) not in excluded)
			profile.additional_weapon_profiles = additional
		if source.has("excluded_impulsor_systems"):
			var transport: Dictionary = profile.get("transport", {}).duplicate(true)
			var options: Dictionary = transport.get("options", {}).duplicate(true)
			options.one_of = (options.get("one_of", []) as Array).filter(func(option: String) -> bool: return option not in source.excluded_impulsor_systems)
			options.wargear_costs = source.wargear_costs.duplicate(true)
			transport.options = options
			profile.transport = transport
		if identity in ["black-templars-impulsor", "black-templars-repulsor", "black-templars-repulsor-executioner"]:
			# Source-listed on these three BT sheets; the verified final export's
			# weapon fields exactly match the shared Land Raider Multi-melta.
			var multi_melta: Dictionary = {}
			for weapon: Dictionary in bases.get("land-raider", {}).get("additional_weapon_profiles", {}).get("ranged", []):
				if str(weapon.get("id", "")) == "multi-melta": multi_melta = weapon.duplicate(true)
			if not multi_melta.is_empty(): profile.additional_weapon_profiles.ranged.append(multi_melta)
			var options: Dictionary = profile.transport.options
			options.wargear_costs = source.wargear_costs.duplicate(true)
			if identity == "black-templars-impulsor": options.pintle_one_of = ["Ironhail Heavy Stubber", "Multi-melta"]
			else: options.add = ["Multi-melta"]
		result[identity] = profile
	return result

static func unit_keywords_for_composition(profile_record: Dictionary, composition_choice: Dictionary = {}) -> Array[String]:
	var result: Array[String] = []
	for keyword: Variant in profile_record.get("keywords", []):
		if keyword is String and not result.has(keyword): result.append(keyword)
	var roles: Variant = composition_choice.get("roles", [])
	if not roles is Array: return result
	for role: Variant in roles:
		for model_profile: Variant in profile_record.get("model_loadouts", []):
			if not model_profile is Dictionary or str(model_profile.get("role", "")) != str(role): continue
			for keyword: Variant in model_profile.get("keywords", []):
				if keyword is String and not result.has(keyword): result.append(keyword)
	return result

static func detachment_keyword_grants(identity: String, detachment_id: String, profile_keywords: Array = []) -> Array[String]:
	var result: Array[String] = []
	if "ADEPTUS ASTARTES" not in profile_keywords: return result
	var detachment_grants: Dictionary = DETACHMENT_KEYWORD_GRANTS.get(detachment_id, {})
	for keyword: Variant in detachment_grants.get(identity, []):
		if keyword is String and not result.has(keyword): result.append(keyword)
	return result

static func roster_keywords(identity: String, profile_record: Dictionary, composition_choice: Dictionary = {}, detachment_id: String = "") -> Array[String]:
	var result := unit_keywords_for_composition(profile_record, composition_choice)
	for keyword: String in detachment_keyword_grants(identity, detachment_id, profile_record.get("keywords", [])):
		if not result.has(keyword): result.append(keyword)
	return result

static func additional_weapon(identity: String, category: String, weapon_id: String) -> Dictionary:
	var options: Variant = profile(identity).get("additional_weapon_profiles", {}).get(category, [])
	if options is Array:
		for option: Variant in options:
			if option is Dictionary and str(option.get("id", "")) == weapon_id:
				return option.duplicate(true)
	elif options is Dictionary:
		var option: Variant = options.get(weapon_id, {})
		if option is Dictionary: return option.duplicate(true)
	return {}

static func execrator_weapons(pistol_package: String = "absolvor-bolt-pistol", mastercrafted_power_weapon: bool = false) -> Dictionary:
	var record := profile("execrator")
	if record.is_empty() or pistol_package not in record.get("options", {}).get("ranged_packages", []): return {}
	if mastercrafted_power_weapon and pistol_package != "absolvor-bolt-pistol": return {}
	var ranged: Array[Dictionary] = []
	var melee: Array[Dictionary] = [record.melee[0].duplicate(true)]
	if pistol_package == "absolvor-bolt-pistol": ranged.append(record.ranged[0].duplicate(true))
	else:
		var hand_flamer := additional_weapon("execrator", "ranged", "hand-flamer")
		if hand_flamer.is_empty(): return {}
		ranged.append(hand_flamer)
	if mastercrafted_power_weapon:
		var power_weapon := additional_weapon("execrator", "melee", "master-crafted-power-weapon")
		if power_weapon.is_empty(): return {}
		melee.append(power_weapon)
	return {"ranged": ranged, "melee": melee}

static func deathwing_knight_melee_weapon(weapon_id: String) -> Dictionary:
	if weapon_id == "mace-of-absolution":
		var profile_record := profile("deathwing-knights")
		return profile_record.get("melee", [{}])[0].duplicate(true) if not profile_record.get("melee", []).is_empty() else {}
	return additional_weapon("deathwing-knights", "melee", weapon_id)

static func chapter_keywords(identity: String) -> Array[String]:
	return chapter_keywords_for(profile(identity).get("keywords", []))

static func chapter_keywords_for(keywords: Array) -> Array[String]:
	var result: Array[String] = []
	for keyword: String in CHAPTER_KEYWORD_NAMES:
		if keyword in keywords: result.append(keyword)
	return result

static func chapter_name(keyword: String) -> String:
	return str(CHAPTER_KEYWORD_NAMES.get(keyword, keyword))

static func transport_profiles() -> Dictionary:
	var file := FileAccess.open("res://data/edition_11/space_marines_transport_profiles.json", FileAccess.READ)
	if file == null: return {}
	var document: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not document is Dictionary or document.get("source_book_id", "") != "000000139" or document.get("source_export_updated_at", "") != "2026-10-21T16:06:23+03:00" or document.get("source_snapshot_id", "") != "20261021T130623Z": return {}
	var result: Dictionary = document.get("profiles", {}).duplicate(true)
	for identity: String in result:
		var source: Dictionary = result[identity]
		for stat_name: String in ["movement_inches", "toughness", "save_target", "wounds", "leadership_target", "objective_control", "invulnerable_target", "damaged_threshold"]:
			var stat: Variant = source.get("stats", {}).get(stat_name)
			if (stat is int or stat is float) and is_finite(float(stat)) and float(stat) == floor(float(stat)):
				source.stats[stat_name] = int(stat)
		_normalize_transport_weapons(source.get("ranged", []))
		_normalize_transport_weapons(source.get("melee", []))
		for weapon_group: Array in source.get("additional_weapon_profiles", {}).values(): _normalize_transport_weapons(weapon_group)
		var wargear_costs: Dictionary = source.get("wargear_costs", {})
		for wargear_name: String in wargear_costs:
			var wargear_cost: Variant = wargear_costs[wargear_name]
			if (wargear_cost is int or wargear_cost is float) and is_finite(float(wargear_cost)) and float(wargear_cost) == floor(float(wargear_cost)):
				wargear_costs[wargear_name] = int(wargear_cost)
		source.wargear_costs = wargear_costs
		var points: Dictionary = source.get("points_by_models", {})
		var second: Dictionary = source.get("second_plus_points_by_models", {})
		var third: Dictionary = source.get("third_plus_points_by_models", {})
		var fourth: Dictionary = source.get("fourth_plus_points_by_models", {})
		source.points_by_models = {1: int(points.get("1", points.get(1, source.get("points", 0))))}
		if second.has("1") or second.has(1): source.second_plus_points_by_models = {1: int(second.get("1", second.get(1, source.points_by_models[1])))}
		var third_fallback := int(source.get("second_plus_points_by_models", {}).get(1, source.points_by_models[1]))
		source.third_plus_points_by_models = {1: int(third.get("1", third.get(1, third_fallback)))}
		if fourth.has("1") or fourth.has(1): source.fourth_plus_points_by_models = {1: int(fourth.get("1", fourth.get(1, source.get("points", 0))))}
		result[identity] = source
	return result

static func _normalize_transport_weapons(weapons: Array) -> void:
	for weapon: Variant in weapons:
		if not weapon is Dictionary or not weapon.get("profiles", {}) is Dictionary: continue
		for profile_name: String in weapon.profiles:
			var stats: Variant = weapon.profiles[profile_name]
			if not stats is Dictionary: continue
			var ap: Variant = stats.get("ap")
			if ap is String and str(ap).is_valid_int(): stats.ap = int(ap)
			for stat_name: String in ["attacks", "skill", "strength", "ap"]:
				var stat: Variant = stats.get(stat_name)
				if (stat is int or stat is float) and is_finite(float(stat)) and float(stat) == floor(float(stat)):
					stats[stat_name] = int(stat)
			var damage: Variant = stats.get("damage")
			if (damage is int or damage is float) and is_finite(float(damage)) and float(damage) == floor(float(damage)):
				stats.damage = int(damage)
			var keywords: Dictionary = stats.get("keywords", {})
			for keyword: String in keywords:
				var parameter: Variant = keywords[keyword]
				if (parameter is int or parameter is float) and is_finite(float(parameter)) and float(parameter) == floor(float(parameter)):
					keywords[keyword] = int(parameter)
			stats.keywords = keywords

static func captain_bike_weapons(plasma_pistol: bool = false, thunder_hammer: bool = false) -> Dictionary:
	var data := profile("captain-on-bike")
	var ranged: Array = data.ranged.duplicate(true)
	if plasma_pistol: ranged[0] = data.additional_weapon_profiles.ranged[0].duplicate(true)
	var melee: Dictionary = data.additional_weapon_profiles.melee[0].duplicate(true) if thunder_hammer else data.melee[0].duplicate(true)
	return {"ranged": ranged, "melee": [melee]}

static func company_heroes_model_loadout(model_index: int) -> Dictionary:
	var bolt_pistol := {"id": "master-crafted-bolt-pistol", "profiles": {"standard": _weapon("Master-crafted Bolt Pistol", 12.0, 1, 3, 5, -1, 2, {"close-quarters": true})}}
	var rifle := {"id": "master-crafted-bolt-rifle", "profiles": {"standard": _weapon("Master-crafted Bolt Rifle", 24.0, 2, 3, 5, -1, 2, {"assault": true, "rapid-fire": 1})}}
	var heavy_bolter := {"id": "master-crafted-heavy-bolter", "profiles": {"standard": _weapon("Master-crafted Heavy Bolter", 36.0, 4, 3, 6, -1, 2, {"assault": true, "rapid-fire": 2, "heavy": true, "sustained-hits": 1})}}
	var knife := {"id": "combat-knife", "profiles": {"standard": _weapon("Combat Knife", 0.0, 5, 3, 5, -1, 1, {})}}
	var power_weapon := {"id": "master-crafted-power-weapon", "profiles": {"standard": _weapon("Master-crafted Power Weapon", 0.0, 6, 2, 6, -2, 2, {"precision": true})}}
	match model_index:
		0: return {"role": "ancient", "source_model_name": "Ancient", "ranged": [bolt_pistol.duplicate(true), rifle.duplicate(true)], "melee": [knife.duplicate(true)], "keywords": ["INFANTRY", "EXPLOSIVES", "IMPERIUM", "TACTICUS", "ADEPTUS ASTARTES", "ANCIENT", "CHARACTER"]}
		1: return {"role": "company-champion", "source_model_name": "Company Champion", "ranged": [bolt_pistol.duplicate(true)], "melee": [power_weapon.duplicate(true)], "keywords": ["INFANTRY", "EXPLOSIVES", "IMPERIUM", "TACTICUS", "ADEPTUS ASTARTES", "CHAMPION"]}
		2: return {"role": "bolt-rifle-veteran", "source_model_name": "Company veteran with bolt rifle", "ranged": [bolt_pistol.duplicate(true), rifle.duplicate(true)], "melee": [knife.duplicate(true)], "keywords": ["INFANTRY", "EXPLOSIVES", "IMPERIUM", "TACTICUS", "ADEPTUS ASTARTES"]}
		3: return {"role": "heavy-bolter-veteran", "source_model_name": "Company Veteran with heavy bolter", "ranged": [bolt_pistol.duplicate(true), heavy_bolter.duplicate(true)], "melee": [knife.duplicate(true)], "keywords": ["INFANTRY", "EXPLOSIVES", "IMPERIUM", "TACTICUS", "ADEPTUS ASTARTES"]}
	return {}

static func fortis_kill_team_model_loadout(model_index: int, sergeant_melee: String = "knives-and-fists", sergeant_ranged: String = "deathwatch-bolt-rifle", grenade_launcher: bool = false, plasma_pistol: bool = false, rocket_launcher: String = "superfrag") -> Dictionary:
	if model_index < 0 or model_index >= 10: return {}
	if sergeant_melee not in ["knives-and-fists", "chainsword", "power-fist", "power-weapon", "thunder-hammer"]: return {}
	if sergeant_ranged not in ["deathwatch-bolt-rifle", "chainsword", "hand-flamer", "plasma-pistol", "power-weapon"]: return {}
	if rocket_launcher not in ["superfrag", "superkrak", "vengor"]: return {}
	if grenade_launcher and model_index not in [1, 4, 5]: return {}
	if plasma_pistol and model_index not in [2, 3]: return {}
	if model_index == 1 and grenade_launcher and sergeant_ranged != "deathwatch-bolt-rifle": return {}
	var ranged_library := {
		"bolt-pistol": {"id": "bolt-pistol", "profiles": {"standard": _weapon("Bolt Pistol", 12.0, 1, 3, 5, -1, 1, {"close-quarters": true})}},
		"castellan-launcher": {"id": "castellan-launcher", "profiles": {"standard": _weapon("Castellan Launcher", 24.0, 2, 3, 5, -1, 1, {"heavy": true})}},
		"deathwatch-bolt-rifle": {"id": "deathwatch-bolt-rifle", "profiles": {"standard": _weapon("Deathwatch Bolt Rifle", 24.0, 2, 3, 5, -2, 1, {"assault": true, "lethal-hits": true, "heavy": true})}},
		"grenade-launcher": {"id": "grenade-launcher", "profiles": {"frag": _weapon("Grenade Launcher - Frag", 24.0, 4, 3, 4, -1, 1, {"blast": 1}), "krak": _weapon("Grenade Launcher - Krak", 24.0, 1, 3, 10, -2, 3, {"rapid-fire": 1})}},
		"hand-flamer": {"id": "hand-flamer", "profiles": {"standard": _weapon("Hand Flamer", 9.0, 3, 0, 4, 0, 1, {"torrent": true, "close-quarters": true})}},
		"heavy-bolt-pistol": {"id": "heavy-bolt-pistol", "profiles": {"standard": _weapon("Heavy Bolt Pistol", 18.0, 1, 3, 5, -1, 1, {"close-quarters": true})}},
		"plasma-incinerator": {"id": "plasma-incinerator", "profiles": {"standard": _weapon("Plasma Incinerator - Standard", 24.0, 2, 3, 7, -2, 2, {"assault": true, "rapid-fire": 1}), "supercharge": _weapon("Plasma Incinerator - Supercharge", 24.0, 2, 3, 8, -3, 2, {"assault": true, "rapid-fire": 1, "hazardous": true})}},
		"plasma-pistol": {"id": "plasma-pistol", "profiles": {"standard": _weapon("Plasma Pistol - Standard", 12.0, 1, 3, 7, -2, 1, {"close-quarters": true}), "supercharge": _weapon("Plasma Pistol - Supercharge", 12.0, 1, 3, 8, -3, 2, {"close-quarters": true, "hazardous": true})}},
		"pyreblaster": {"id": "pyreblaster", "profiles": {"standard": _weapon("Pyreblaster", 12.0, 3, 0, 5, -1, 1, {"torrent": true, "blast": 1})}},
		"superfrag-rocket-launcher": {"id": "superfrag-rocket-launcher", "profiles": {"standard": _weapon("Superfrag Rocket Launcher", 48.0, 4, 3, 5, -1, 1, {"blast": 1, "heavy": true})}},
		"superkrak-rocket-launcher": {"id": "superkrak-rocket-launcher", "profiles": {"standard": _weapon("Superkrak Rocket Launcher", 48.0, 1, 3, 10, -2, "D3+3", {"heavy": true})}},
		"vengor-launcher": {"id": "vengor-launcher", "profiles": {"standard": _weapon("Vengor Launcher", 48.0, 4, 3, 7, -1, 2, {"blast": 1, "indirect-fire": true, "heavy": true})}}
	}
	var melee_library := {
		"chainsword": {"id": "chainsword", "profiles": {"standard": _weapon("Chainsword", 0.0, 4, 3, 5, -1, 1, {})}},
		"knives-and-fists": {"id": "knives-and-fists", "profiles": {"standard": _weapon("Knives and Fists", 0.0, 3, 3, 5, 0, 1, {})}},
		"power-fist": {"id": "power-fist", "profiles": {"standard": _weapon("Power Fist", 0.0, 3, 3, 8, -2, 2, {})}},
		"power-weapon": {"id": "power-weapon", "profiles": {"standard": _weapon("Power Weapon", 0.0, 4, 3, 5, -2, 1, {})}},
		"thunder-hammer": {"id": "thunder-hammer", "profiles": {"standard": _weapon("Thunder Hammer", 0.0, 3, 4, 8, -2, 3, {"devastating-wounds": true})}}
	}
	var ranged: Array[Dictionary] = []
	var melee: Array[Dictionary] = []
	var role := ""
	var source_model_name := ""
	match model_index:
		0:
			role = "castellan-launcher-intercessor"
			source_model_name = "Kill Team Intercessor with Castellan Launcher"
			var rocket_id: String = {"superfrag": "superfrag-rocket-launcher", "superkrak": "superkrak-rocket-launcher", "vengor": "vengor-launcher"}[rocket_launcher]
			ranged = [ranged_library["castellan-launcher"], ranged_library[rocket_id]]
			melee = [melee_library["knives-and-fists"]]
		1:
			role = "sergeant"
			source_model_name = "Kill Team Sergeant"
			ranged = [ranged_library["bolt-pistol"]]
			if sergeant_ranged == "deathwatch-bolt-rifle": ranged.append(ranged_library["deathwatch-bolt-rifle"])
			elif sergeant_ranged == "hand-flamer": ranged.append(ranged_library["hand-flamer"])
			elif sergeant_ranged == "plasma-pistol": ranged.append(ranged_library["plasma-pistol"])
			elif sergeant_ranged in ["chainsword", "power-weapon"]: pass
			melee = [melee_library[sergeant_melee]]
			if sergeant_ranged in ["chainsword", "power-weapon"]: melee.append(melee_library[sergeant_ranged])
			if grenade_launcher: ranged.append(ranged_library["grenade-launcher"])
		2, 3:
			role = "plasma-incinerator-intercessor"
			source_model_name = "Deathwatch Intercessor with Plasma Incinerator"
			ranged = [ranged_library["plasma-incinerator"], ranged_library["plasma-pistol"] if plasma_pistol else ranged_library["bolt-pistol"]]
			melee = [melee_library["knives-and-fists"]]
		4, 5:
			role = "deathwatch-bolt-rifle-intercessor"
			source_model_name = "Kill Team Intercessor with Deathwatch Bolt Rifle"
			ranged = [ranged_library["deathwatch-bolt-rifle"], ranged_library["bolt-pistol"]]
			melee = [melee_library["knives-and-fists"]]
			if grenade_launcher: ranged.append(ranged_library["grenade-launcher"])
		6, 7:
			role = "heavy-bolt-pistol-intercessor"
			source_model_name = "Kill Team Intercessor with Heavy Bolt Pistol"
			ranged = [ranged_library["heavy-bolt-pistol"]]
			melee = [melee_library["chainsword"]]
		8, 9:
			role = "pyreblaster-intercessor"
			source_model_name = "Kill Team Intercessor with Pyreblaster"
			ranged = [ranged_library["bolt-pistol"], ranged_library["pyreblaster"]]
			melee = [melee_library["knives-and-fists"]]
	return {"role": role, "source_model_name": source_model_name, "keywords": ["INFANTRY", "KILL TEAM", "EXPLOSIVES", "IMPERIUM", "TACTICUS", "ADEPTUS ASTARTES", "DEATHWATCH"], "ranged": ranged.duplicate(true), "melee": melee.duplicate(true)}

static func indomitor_kill_team_model_loadout(model_index: int, auto_boltstorm: bool = false, heavy_bolter: bool = false, multi_melta: bool = false) -> Dictionary:
	if model_index < 0 or model_index >= 10: return {}
	if auto_boltstorm and model_index not in [0, 1, 2]: return {}
	if heavy_bolter and model_index not in [6, 7, 8, 9]: return {}
	if multi_melta and model_index not in [3, 4, 5]: return {}
	var flamestorm := {"id": "flamestorm-gauntlets", "profiles": {"standard": _weapon("Flamestorm Gauntlets", 12.0, 3, 0, 4, -1, 1, {"blast": 2, "torrent": true, "twin-linked": true}), "close-quarters": _weapon("Flamestorm Gauntlets - Close Quarters", 12.0, 3, 0, 4, -1, 1, {"close-quarters": true, "twin-linked": true, "torrent": true})}}
	var auto_gauntlets := {"id": "auto-boltstorm-gauntlets", "profiles": {"standard": _weapon("Auto Boltstorm Gauntlets", 18.0, 3, 3, 5, -1, 1, {"twin-linked": true, "close-quarters": true})}}
	var fragstorm := {"id": "fragstorm-grenade-launcher", "profiles": {"standard": _weapon("Fragstorm Grenade Launcher", 18.0, 3, 3, 4, -1, 1, {"blast": 1})}}
	var bolt_pistol := {"id": "bolt-pistol", "profiles": {"standard": _weapon("Bolt Pistol", 12.0, 1, 3, 5, -1, 1, {"close-quarters": true})}}
	var melta_rifle := {"id": "melta-rifle", "profiles": {"standard": _weapon("Melta Rifle", 18.0, 1, 3, 10, -3, "D3+2", {"melta": 2}), "hunter": _weapon("Melta Rifle - Hunter", 18.0, 1, 2, 12, -3, "D3+2", {"melta": 2, "hunter": ["Monster", "Vehicle"]})}}
	var multi_melta_weapon := {"id": "multi-melta", "profiles": {"standard": _weapon("Multi-melta", 18.0, 2, 3, 10, -3, "D3+2", {"melta": 3}), "hunter": _weapon("Multi-melta - Hunter", 18.0, 2, 2, 12, -3, "D3+2", {"melta": 3, "hunter": ["Monster", "Vehicle"]})}}
	var heavy_rifle := {"id": "deathwatch-heavy-bolt-rifle", "profiles": {"standard": _weapon("Deathwatch Heavy Bolt Rifle", 30.0, 2, 3, 5, -2, 2, {"assault": true, "lethal-hits": true, "heavy": true})}}
	var heavy_bolter_profile := {"id": "deathwatch-heavy-bolter", "profiles": {"standard": _weapon("Deathwatch Heavy Bolter", 36.0, 3, 3, 5, -2, 3, {"assault": true, "heavy": true, "lethal-hits": true, "sustained-hits": 1})}}
	var ceramite_fists := {"id": "ceramite-fists", "profiles": {"standard": _weapon("Ceramite Fists", 0.0, 3, 3, 5, 0, 1, {})}}
	var twin_power_fists := {"id": "twin-power-fists", "profiles": {"standard": _weapon("Twin Power Fists", 0.0, 3, 3, 8, -2, 2, {"twin-linked": true})}}
	var ranged: Array[Dictionary] = []
	var melee: Array[Dictionary] = []
	var role := ""
	var source_model_name := ""
	match model_index:
		0, 1, 2:
			role = "flamestorm-heavy-intercessor"
			source_model_name = "Kill Team Heavy Intercessor with Flamestorm Gauntlets and Twin Power Fists"
			if auto_boltstorm:
				ranged.append(auto_gauntlets)
				ranged.append(fragstorm)
			else: ranged.append(flamestorm)
			melee.append(twin_power_fists)
		3, 4, 5:
			role = "melta-heavy-intercessor"
			source_model_name = "Kill Team Heavy Intercessor with Melta Rifle, Bolt Pistol and Ceramite Fists"
			ranged.append(bolt_pistol)
			ranged.append(multi_melta_weapon if multi_melta else melta_rifle)
			melee.append(ceramite_fists)
		6, 7, 8, 9:
			role = "heavy-rifle-intercessor"
			source_model_name = "Kill Team Heavy Intercessor with Deathwatch Heavy Bolt Rifle and Ceramite Fists"
			ranged.append(heavy_bolter_profile if heavy_bolter else heavy_rifle)
			melee.append(ceramite_fists)
	var stats := {"movement_inches": 5, "toughness": 6, "save_target": 3, "wounds": 3, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 0}
	var keywords: Array[String] = ["INFANTRY", "KILL TEAM", "EXPLOSIVES", "GRAVIS", "IMPERIUM", "ADEPTUS ASTARTES", "DEATHWATCH"]
	return {"role": role, "source_model_name": source_model_name, "stats": stats, "base_radius_inches": 20.0 / 25.4, "keywords": keywords, "ranged": ranged.duplicate(true), "melee": melee.duplicate(true)}

static func _spectrus_instigator_bolt_carbine() -> Dictionary:
	var weapon := _weapon("Instigator Bolt Carbine", 24.0, 2, 2, 5, -2, 2, {"lethal-hits": true, "precision": true, "rapid-fire": 2})
	weapon.target_restricted_traits = {"lethal-hits": ["MONSTER", "VEHICLE"]}
	return weapon

static func spectrus_kill_team_model_loadout(model_index: int, sniper_weapon: String = "bolt-sniper-rifle", knife_replaced: bool = false, helix_gauntlet: bool = false) -> Dictionary:
	if model_index < 0 or model_index >= 10: return {}
	if sniper_weapon not in ["bolt-sniper-rifle", "las-fusil", "instigator-bolt-carbine"]: return {}
	if model_index not in [0, 1] and sniper_weapon != "bolt-sniper-rifle": return {}
	if knife_replaced and model_index not in [4, 5]: return {}
	if helix_gauntlet and model_index not in [6, 7, 8, 9]: return {}
	var ranged_library := {
		"bolt-pistol": {"id": "bolt-pistol", "profiles": {"standard": _weapon("Bolt Pistol", 12.0, 1, 3, 5, -1, 1, {"close-quarters": true})}},
		"bolt-sniper-rifle": {"id": "bolt-sniper-rifle", "profiles": {"standard": _weapon("Bolt Sniper Rifle", 36.0, 1, 3, 6, -2, 3, {"precision": true, "heavy": true})}},
		"deathwatch-bolt-carbine": {"id": "deathwatch-bolt-carbine", "profiles": {"standard": _weapon("Deathwatch Bolt Carbine", 24.0, 2, 3, 5, -1, 1, {"precision": true, "lethal-hits": true})}},
		"deathwatch-marksman-bolt-carbine": {"id": "deathwatch-marksman-bolt-carbine", "profiles": {"standard": _weapon("Deathwatch Marksman Bolt Carbine", 24.0, 2, 3, 5, -1, 1, {"heavy": true, "lethal-hits": true})}},
		"deathwatch-occulus-bolt-carbine": {"id": "deathwatch-occulus-bolt-carbine", "profiles": {"standard": _weapon("Deathwatch Occulus Bolt Carbine", 24.0, 2, 3, 5, -1, 1, {"assault": true, "ignores-cover": true, "lethal-hits": true})}},
		"instigator-bolt-carbine": {"id": "instigator-bolt-carbine", "profiles": {"standard": _spectrus_instigator_bolt_carbine()}},
		"las-fusil": {"id": "las-fusil", "profiles": {"standard": _weapon("Las Fusil", 36.0, 1, 3, 10, -3, "D3+3", {"heavy": true})}},
		"special-issue-bolt-pistol": {"id": "special-issue-bolt-pistol", "profiles": {"standard": _weapon("Special-issue Bolt Pistol", 12.0, 1, 3, 5, -1, 1, {"close-quarters": true, "precision": true})}}
	}
	var melee_library := {
		"ceramite-fists": {"id": "ceramite-fists", "profiles": {"standard": _weapon("Ceramite Fists", 0.0, 3, 3, 5, 0, 1, {})}},
		"combat-knife": {"id": "combat-knife", "profiles": {"standard": _weapon("Combat Knife", 0.0, 4, 3, 5, -1, 1, {"precision": true})}},
		"paired-combat-blades": {"id": "paired-combat-blades", "profiles": {"standard": _weapon("Paired Combat Blades", 0.0, 3, 3, 5, -1, 1, {"sustained-hits": 1})}}
	}
	var ranged: Array[Dictionary] = []
	var melee: Array[Dictionary] = []
	var role := ""
	var source_model_name := ""
	match model_index:
		0, 1:
			role = "sniper-infiltrator"
			source_model_name = "Kill Team Infiltrator with %s, Bolt Pistol and Ceramite Fists" % str({"bolt-sniper-rifle": "Bolt Sniper Rifle", "las-fusil": "Las Fusil", "instigator-bolt-carbine": "Instigator Bolt Carbine"}[sniper_weapon])
			ranged = [ranged_library["bolt-pistol"], ranged_library[sniper_weapon]]
			melee = [melee_library["ceramite-fists"]]
		2, 3:
			role = "oculus-infiltrator"
			source_model_name = "Kill Team Infiltrator with Deathwatch Occulus Bolt Carbine, Bolt Pistol and Paired Combat Blades"
			ranged = [ranged_library["bolt-pistol"], ranged_library["deathwatch-occulus-bolt-carbine"]]
			melee = [melee_library["paired-combat-blades"]]
		4, 5:
			role = "special-issue-infiltrator"
			source_model_name = "Kill Team Infiltrator with Special-issue Bolt Pistol and Combat Knife"
			ranged = [ranged_library["special-issue-bolt-pistol"]]
			if knife_replaced: melee.append(melee_library["ceramite-fists"])
			else: melee.append(melee_library["combat-knife"])
			if knife_replaced: ranged.append(ranged_library["deathwatch-bolt-carbine"])
		6, 7, 8, 9:
			role = "marksman-infiltrator"
			source_model_name = "Kill Team Infiltrator with Deathwatch Marksman Bolt Carbine, Bolt Pistol and Ceramite Fists"
			ranged = [ranged_library["bolt-pistol"]]
			if not helix_gauntlet: ranged.append(ranged_library["deathwatch-marksman-bolt-carbine"])
			melee = [melee_library["ceramite-fists"]]
	var stats := {"movement_inches": 8, "toughness": 4, "save_target": 3, "wounds": 2, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 0}
	var keywords: Array[String] = ["ADEPTUS ASTARTES", "DEATHWATCH", "INFANTRY", "IMPERIUM", "SMOKE", "EXPLOSIVES", "KILL TEAM", "PHOBOS"]
	return {"role": role, "source_model_name": source_model_name, "stats": stats, "base_radius_inches": 16.0 / 25.4, "keywords": keywords, "ranged": ranged.duplicate(true), "melee": melee.duplicate(true), "helix_gauntlet": helix_gauntlet}

static func decimus_kill_team_model_loadout(role: String, gravis_weapon: String = "infernus-heavy-bolter", storm_shield: bool = false, plasma_incinerator: bool = false) -> Dictionary:
	if role not in ["xenophase-veteran", "sergeant", "marksman-veteran", "heavy-veteran", "stalker-veteran", "gravis-veteran"]: return {}
	if gravis_weapon not in ["infernus-heavy-bolter", "frag-cannon", "hellstorm-bolt-rifle"]: return {}
	if storm_shield and role != "heavy-veteran": return {}
	if plasma_incinerator and role != "stalker-veteran": return {}
	var pistol := {"id": "bolt-pistol", "profiles": {"standard": _weapon("Bolt Pistol", 12.0, 1, 3, 5, -1, 1, {"close-quarters": true})}}
	var special_pistol := {"id": "special-issue-bolt-pistol", "profiles": {"standard": _weapon("Special-issue Bolt Pistol", 18.0, 1, 3, 5, -1, 1, {"close-quarters": true, "precision": true, "lethal-hits": true})}}
	var marksman_carbine := {"id": "deathwatch-marksman-bolt-carbine", "profiles": {"standard": _weapon("Deathwatch Marksman Bolt Carbine", 24.0, 2, 3, 5, -1, 1, {"lethal-hits": true, "heavy": true})}}
	var frag_cannon := {"id": "frag-cannon", "profiles": {"standard": _weapon("Frag Cannon", 18.0, 2, 3, 7, -2, 2, {"lethal-hits": true, "blast": 1, "heavy": true, "rapid-fire": 1})}}
	var grenade_launcher := {"id": "grenade-launcher", "profiles": {"frag": _weapon("Grenade Launcher - Frag", 24.0, 4, 3, 4, -1, 1, {"blast": 1}), "krak": _weapon("Grenade Launcher - Krak", 24.0, 1, 3, 10, -2, 3, {"rapid-fire": 1})}}
	var hellstorm_rifle := {"id": "hellstorm-bolt-rifle", "profiles": {"standard": _weapon("Hellstorm Bolt Rifle", 30.0, 2, 3, 5, -2, 2, {"lethal-hits": true, "assault": true, "heavy": true})}}
	var infernus_bolter := {"id": "infernus-heavy-bolter", "profiles": {"bolt": _weapon("Infernus Heavy Bolter - Bolt", 36.0, 3, 3, 5, -1, 2, {"rapid-fire": 2, "heavy": true, "sustained-hits": 1}), "infernus": _weapon("Infernus Heavy Bolter - Infernus", 12.0, 3, 0, 5, -1, 1, {"blast": 1, "torrent": true})}}
	var plasma_rifle := {"id": "plasma-incinerator", "profiles": {"standard": _weapon("Plasma Incinerator - Standard", 24.0, 2, 3, 7, -2, 2, {"assault": true, "rapid-fire": 1}), "supercharge": _weapon("Plasma Incinerator - Supercharge", 24.0, 2, 3, 8, -3, 2, {"hazardous": true, "rapid-fire": 1, "assault": true})}}
	var plasma_pistol := {"id": "plasma-pistol", "profiles": {"standard": _weapon("Plasma Pistol - Standard", 12.0, 1, 3, 7, -2, 1, {"close-quarters": true}), "supercharge": _weapon("Plasma Pistol - Supercharge", 12.0, 1, 3, 8, -3, 2, {"close-quarters": true, "hazardous": true})}}
	var stalker_rifle := {"id": "stalker-bolt-rifle", "profiles": {"standard": _weapon("Stalker Bolt Rifle", 30.0, 2, 3, 5, -2, 2, {"precision": true, "heavy": true, "lethal-hits": true})}}
	var hammer := {"id": "heavy-thunder-hammer", "profiles": {"standard": _weapon("Heavy Thunder Hammer", 0.0, 3, 4, 10, -2, 3, {"devastating-wounds": true})}}
	var knives := {"id": "knives-and-fists", "profiles": {"standard": _weapon("Knives and Fists", 0.0, 3, 3, 5, 0, 1, {})}}
	var power_weapon := {"id": "power-weapon", "profiles": {"standard": _weapon("Power Weapon", 0.0, 4, 3, 5, -2, 1, {"sustained-hits": 1})}}
	var xenophase := {"id": "xenophase-blade", "profiles": {"standard": _weapon("Xenophase Blade", 0.0, 4, 3, 5, -2, 1, {"devastating-wounds": true})}}
	var ranged: Array[Dictionary] = []
	var melee: Array[Dictionary] = []
	var source_model_name := ""
	var stats := {"movement_inches": 6, "toughness": 5, "save_target": 3, "wounds": 2, "leadership_target": 6, "objective_control": 2, "invulnerable_target": 0}
	var base_radius := 16.0 / 25.4
	var keywords: Array[String] = ["INFANTRY", "BATTLELINE", "KILL TEAM", "EXPLOSIVES", "IMPERIUM", "TACTICUS", "ADEPTUS ASTARTES", "DEATHWATCH"]
	match role:
		"xenophase-veteran":
			source_model_name = "Deathwatch Veteran with Xenophase Blade and Special-issue Bolt Pistol"
			ranged = [special_pistol]
			melee = [xenophase]
		"sergeant":
			source_model_name = "Kill Team Sergeant"
			ranged = [plasma_pistol]
			melee = [power_weapon]
		"marksman-veteran":
			source_model_name = "Deathwatch Veteran with Deathwatch Marksman Bolt Carbine"
			ranged = [marksman_carbine, special_pistol]
			melee = [knives]
		"heavy-veteran":
			source_model_name = "Deathwatch Veteran with Heavy Thunder Hammer and Bolt Pistol"
			ranged = [pistol]
			melee = [power_weapon if storm_shield else hammer]
		"stalker-veteran":
			source_model_name = "Deathwatch Veteran with Stalker Bolt Rifle"
			ranged = [pistol, plasma_rifle if plasma_incinerator else stalker_rifle]
			melee = [knives]
		"gravis-veteran":
			source_model_name = "Gravis Veteran"
			stats = {"movement_inches": 5, "toughness": 6, "save_target": 3, "wounds": 3, "leadership_target": 6, "objective_control": 2, "invulnerable_target": 0}
			base_radius = 20.0 / 25.4
			keywords.append("GRAVIS")
			ranged = [pistol]
			match gravis_weapon:
				"infernus-heavy-bolter": ranged.append(infernus_bolter)
				"frag-cannon": ranged.append(frag_cannon)
				"hellstorm-bolt-rifle":
					ranged.append(hellstorm_rifle)
					ranged.append(grenade_launcher)
			melee = [knives]
	return {"role": role, "source_model_name": source_model_name, "stats": stats, "base_radius_inches": base_radius, "keywords": keywords, "ranged": ranged.duplicate(true), "melee": melee.duplicate(true), "storm_shield": storm_shield}

static func talonstrike_kill_team_model_loadout(model_index: int, sergeant_melee: String = "chainsword", sergeant_ranged: String = "heavy-bolt-pistol", intercessor_plasma_pistol: bool = false, plasma_exterminator: bool = false) -> Dictionary:
	if model_index < 0 or model_index >= 10: return {}
	if sergeant_melee not in ["chainsword", "power-fist", "power-weapon"]: return {}
	if sergeant_ranged not in ["heavy-bolt-pistol", "hand-flamer", "plasma-pistol"]: return {}
	if intercessor_plasma_pistol and model_index not in [5, 6, 7, 8, 9]: return {}
	if plasma_exterminator and model_index not in [1, 2, 3, 4]: return {}
	var ranged_library := {
		"assault-bolters": {"id": "assault-bolters", "profiles": {"standard": _weapon("Assault Bolters", 18.0, 3, 3, 5, -1, 2, {"assault": true, "twin-linked": true, "sustained-hits": 2, "close-quarters": true})}},
		"hand-flamer": {"id": "hand-flamer", "profiles": {"standard": _weapon("Hand Flamer", 9.0, 3, 0, 4, 0, 1, {"torrent": true, "close-quarters": true})}},
		"heavy-bolt-pistol": {"id": "heavy-bolt-pistol", "profiles": {"standard": _weapon("Heavy Bolt Pistol", 18.0, 1, 3, 5, -1, 1, {"close-quarters": true})}},
		"plasma-exterminators": {"id": "plasma-exterminators", "profiles": {"standard": _weapon("Plasma Exterminators - Standard", 18.0, 2, 3, 7, -2, 2, {"twin-linked": true, "assault": true, "close-quarters": true}), "supercharge": _weapon("Plasma Exterminators - Supercharge", 18.0, 2, 3, 8, -3, 3, {"close-quarters": true, "assault": true, "hazardous": true, "twin-linked": true})}},
		"plasma-pistol": {"id": "plasma-pistol", "profiles": {"standard": _weapon("Plasma Pistol - Standard", 12.0, 1, 3, 7, -2, 1, {"close-quarters": true}), "supercharge": _weapon("Plasma Pistol - Supercharge", 12.0, 1, 3, 8, -3, 2, {"close-quarters": true, "hazardous": true})}}
	}
	var melee_library := {
		"ceramite-fists": {"id": "ceramite-fists", "profiles": {"standard": _weapon("Ceramite Fists", 0.0, 3, 3, 5, 0, 1, {})}},
		"chainsword": {"id": "chainsword", "profiles": {"standard": _weapon("Chainsword", 0.0, 4, 3, 5, -1, 1, {})}},
		"power-fist": {"id": "power-fist", "profiles": {"standard": _weapon("Power Fist", 0.0, 3, 3, 8, -2, 2, {})}},
		"power-weapon": {"id": "power-weapon", "profiles": {"standard": _weapon("Power Weapon", 0.0, 4, 3, 5, -2, 1, {})}}
	}
	var role := ""
	var source_model_name := ""
	var movement := 12
	var toughness := 5
	var wounds := 2
	var base_mm := 32
	var ranged: Array[Dictionary] = []
	var melee: Array[Dictionary] = []
	match model_index:
		0:
			role = "sergeant"
			source_model_name = "Kill Team Sergeant with Jump Pack"
			match sergeant_ranged:
				"heavy-bolt-pistol": ranged = [ranged_library["heavy-bolt-pistol"]]
				"hand-flamer": ranged = [ranged_library["hand-flamer"]]
				"plasma-pistol": ranged = [ranged_library["plasma-pistol"]]
			melee = [melee_library[sergeant_melee]]
		1, 2, 3, 4:
			role = "heavy-intercessor"
			source_model_name = "Kill Team Heavy Intercessor with Jump Pack"
			movement = 10
			toughness = 6
			wounds = 3
			base_mm = 40
			ranged = [ranged_library["plasma-exterminators"] if plasma_exterminator else ranged_library["assault-bolters"]]
			melee = [melee_library["ceramite-fists"]]
		_:
			role = "intercessor"
			source_model_name = "Kill Team Intercessor with Jump Pack"
			var pistol_id := "plasma-pistol" if intercessor_plasma_pistol else "heavy-bolt-pistol"
			ranged = [ranged_library[pistol_id]]
			melee = [melee_library["chainsword"]]
	var stats := {"movement_inches": movement, "toughness": toughness, "save_target": 3, "wounds": wounds, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 0}
	var keywords: Array[String] = ["ADEPTUS ASTARTES", "DEATHWATCH", "INFANTRY", "KILL TEAM", "EXPLOSIVES", "JUMP PACK", "FLY", "IMPERIUM", "GRAVIS", "TACTICUS"]
	return {"role": role, "source_model_name": source_model_name, "stats": stats, "base_size_source_mm": base_mm, "base_radius_inches": float(base_mm) / 50.8, "keywords": keywords, "ranged": ranged.duplicate(true), "melee": melee.duplicate(true)}

static func decimus_kill_team_composition_options() -> Array[Dictionary]:
	var role_ids := ["marksman-veteran", "heavy-veteran", "stalker-veteran", "gravis-veteran"]
	var ten_roles: Array[String] = ["xenophase-veteran", "sergeant"]
	for role: String in role_ids:
		ten_roles.append(role)
		ten_roles.append(role)
	return [{"id": "ten-balanced", "models": 10, "label": "10 models: Xenophase Veteran + Sergeant + 2 of each specialist", "roles": ten_roles}]

static func crusader_squad_loadout_options(model_index: int, model_count: int) -> Array[String]:
	if model_count not in [10, 20] or model_index < 0 or model_index >= model_count: return []
	if model_index == 0: return ["default", "hand-flamer"]
	if model_index <= (4 if model_count == 10 else 8): return ["default", "shotgun"]
	return ["default", "pistol-chainsword", "heavy-pistol-power-fist", "pyreblaster"]

static func crusader_squad_model_loadout(model_index: int, model_count: int, loadout_id: String = "default") -> Dictionary:
	if model_count not in [10, 20] or model_index < 0 or model_index >= model_count: return {}
	var role := "Sword Brother" if model_index == 0 else "Neophyte" if model_index <= (4 if model_count == 10 else 8) else "Initiate"
	if loadout_id not in crusader_squad_loadout_options(model_index, model_count): return {}
	var profile_record := profile("crusader-squad")
	var pistol: Dictionary = profile_record.ranged[0].duplicate(true)
	var close_combat: Dictionary = profile_record.melee[0].duplicate(true)
	var ranged: Array[Dictionary] = []
	var melee: Array[Dictionary] = []
	var stats := {"toughness": 5, "save_target": 3, "wounds": 2, "leadership_target": 6, "objective_control": 2, "invulnerable_target": 0}
	var heavy_pistol := additional_weapon("crusader-squad", "ranged", "heavy-bolt-pistol")
	var mastercrafted := additional_weapon("crusader-squad", "melee", "master-crafted-power-weapon")
	match role:
		"Sword Brother":
			ranged = [additional_weapon("crusader-squad", "ranged", "hand-flamer") if loadout_id == "hand-flamer" else heavy_pistol]
			melee = [mastercrafted]
		"Neophyte":
			stats.toughness = 4
			stats.save_target = 4
			if loadout_id == "shotgun":
				ranged = [additional_weapon("crusader-squad", "ranged", "shotgun")]
				melee = [additional_weapon("crusader-squad", "melee", "combat-knife")]
			else:
				ranged = [pistol]
				melee = [additional_weapon("crusader-squad", "melee", "neophyte-chainsword")]
		"Initiate":
			melee = [close_combat]
			match loadout_id:
				"default":
					ranged = [pistol, additional_weapon("crusader-squad", "ranged", "bolt-rifle")]
				"pistol-chainsword":
					ranged = [pistol, heavy_pistol]
					melee.append(additional_weapon("crusader-squad", "melee", "initiate-chainsword"))
				"heavy-pistol-power-fist":
					ranged = [pistol, heavy_pistol]
					melee.append(additional_weapon("crusader-squad", "melee", "power-fist"))
				"pyreblaster":
					ranged = [pistol, additional_weapon("crusader-squad", "ranged", "pyreblaster")]
	return {"role": role, "loadout_id": loadout_id, "stats": stats, "ranged": ranged, "melee": melee}

static func sword_brethren_loadout_options(model_index: int, model_count: int) -> Array[String]:
	if model_count not in [4, 5, 9, 10] or model_index < 0 or model_index >= model_count: return []
	return ["default", "hand-flamer-chainsword", "hand-flamer-power-weapon", "hand-flamer-thunder-hammer",
		"plasma-pistol-chainsword", "plasma-pistol-power-weapon", "plasma-pistol-thunder-hammer",
		"heavy-pistol-power-weapon", "heavy-pistol-thunder-hammer", "twin-lightning-claws"]

static func sword_brethren_loadout_limits_valid(loadout_ids: Array, model_count: int) -> bool:
	if model_count not in [4, 5, 9, 10] or loadout_ids.size() != model_count: return false
	var group_count := int(model_count / 4)
	var hand_flamers := 0
	var plasma_pistols := 0
	var thunder_hammers := 0
	var lightning_claws := 0
	for loadout_value: Variant in loadout_ids:
		var loadout_id := str(loadout_value)
		if loadout_id not in ["default", "hand-flamer-chainsword", "hand-flamer-power-weapon", "hand-flamer-thunder-hammer",
			"plasma-pistol-chainsword", "plasma-pistol-power-weapon", "plasma-pistol-thunder-hammer",
			"heavy-pistol-power-weapon", "heavy-pistol-thunder-hammer", "twin-lightning-claws"]: return false
		if loadout_id.begins_with("hand-flamer-"): hand_flamers += 1
		if loadout_id.begins_with("plasma-pistol-"): plasma_pistols += 1
		if loadout_id.ends_with("thunder-hammer"): thunder_hammers += 1
		if loadout_id == "twin-lightning-claws": lightning_claws += 1
	return hand_flamers <= group_count * 2 and plasma_pistols <= group_count and thunder_hammers <= group_count and lightning_claws <= group_count

static func sword_brethren_model_loadout(model_index: int, model_count: int, loadout_id: String = "default") -> Dictionary:
	if loadout_id not in sword_brethren_loadout_options(model_index, model_count): return {}
	var profile_record := profile("sword-brethren-squad")
	var ranged: Array[Dictionary] = []
	var melee: Array[Dictionary] = []
	var pistol_id := "heavy-bolt-pistol"
	var melee_id := "chainsword"
	match loadout_id:
		"hand-flamer-chainsword", "hand-flamer-power-weapon", "hand-flamer-thunder-hammer": pistol_id = "hand-flamer"
		"plasma-pistol-chainsword", "plasma-pistol-power-weapon", "plasma-pistol-thunder-hammer": pistol_id = "plasma-pistol"
		"twin-lightning-claws": pistol_id = ""
	if loadout_id.ends_with("power-weapon"): melee_id = "master-crafted-power-weapon"
	elif loadout_id.ends_with("thunder-hammer"): melee_id = "thunder-hammer"
	elif loadout_id == "twin-lightning-claws": melee_id = "twin-lightning-claws"
	if pistol_id == "heavy-bolt-pistol": ranged.append(profile_record.ranged[0].duplicate(true))
	elif not pistol_id.is_empty(): ranged.append(additional_weapon("sword-brethren-squad", "ranged", pistol_id))
	if melee_id == "chainsword": melee.append(profile_record.melee[0].duplicate(true))
	else: melee.append(additional_weapon("sword-brethren-squad", "melee", melee_id))
	return {"role": "Sword Brethren", "loadout_id": loadout_id, "ranged": ranged, "melee": melee}

static func wardens_model_loadout(model_index: int) -> Dictionary:
	var stats: Dictionary
	var ranged: Array[Dictionary] = []
	var melee: Array[Dictionary] = []
	var source_base_sizes_mm := [28.5, 40.0, 28.5, 28.5, 28.5, 40.0]
	var model_keywords: Array[String] = []
	if model_index == 2: model_keywords.append("PSYKER")
	var laser := {"id": "archeotech-laspistol", "profiles": {"standard": _weapon("Archeotech Laspistol", 12.0, 1, 3, 4, -1, 1, {"close-quarters": true})}}
	var power := {"id": "power-weapon", "profiles": {"standard": _weapon("Power Weapon", 0.0, 4, 2, 4, -2, 1, {})}}
	match model_index:
		0: # Aemelia Minervas
			stats = {"toughness": 3, "save_target": 4, "wounds": 3, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 0}
			ranged = [laser.duplicate(true)]
			melee = [power.duplicate(true)]
		1: # Ancient Gadriel
			stats = {"toughness": 5, "save_target": 3, "wounds": 4, "leadership_target": 6, "objective_control": 2, "invulnerable_target": 0}
			ranged = [{"id": "bolt-rifle", "profiles": {
				"focused-fire": _weapon("Bolt Rifle - Focused Fire", 24.0, 1, 3, 6, -1, 2, {"heavy": true, "rapid-fire": 1}),
				"saturation": _weapon("Bolt Rifle - Saturation", 24.0, 2, 3, 5, -1, 1, {"assault": true, "rapid-fire": 1})}}]
			melee = [{"id": "ceramite-fists", "profiles": {"standard": _weapon("Ceramite Fists", 0.0, 4, 3, 5, 0, 1, {})}}]
		2: # Dainal Kornelius (model table spells the surname Komelius)
			stats = {"toughness": 3, "save_target": 4, "wounds": 3, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 0}
			ranged = [{"id": "astropathic-blast", "profiles": {"standard": _weapon("Astropathic Blast", 12.0, 3, 3, 4, -1, 1, {"psychic": true, "blast": 1})}}]
			melee = [{"id": "force-stave", "profiles": {"standard": _weapon("Force Stave", 0.0, 1, 2, 5, -2, 2, {"psychic": true})}}]
		3: # Gaius Silva
			stats = {"toughness": 3, "save_target": 4, "wounds": 3, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 5}
			ranged = [laser.duplicate(true)]
			melee = [power.duplicate(true)]
		4: # Lucia Vestha
			stats = {"toughness": 3, "save_target": 4, "wounds": 3, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 0}
			ranged = [laser.duplicate(true)]
			melee = [{"id": "ultramarian-combat-weapons", "profiles": {"standard": _weapon("Ultramarian Combat Weapons", 0.0, 4, 3, 4, 0, 1, {})}}]
		5: # Veteran Sergeant Metaurus
			stats = {"toughness": 5, "save_target": 3, "wounds": 4, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 4}
			ranged = [{"id": "heavy-bolt-pistol", "profiles": {"standard": _weapon("Heavy Bolt Pistol", 18.0, 1, 3, 5, -1, 1, {"close-quarters": true})}}]
			melee = [{"id": "master-crafted-power-weapon", "profiles": {"standard": _weapon("Master-crafted Power Weapon", 0.0, 5, 2, 5, -2, 2, {"precision": true})}}]
		_: return {}
	var source_model_names := ["Aemelia Minervas", "Ancient Gadriel", "Dainal Komelius", "Gaius Silva", "Lucia Vestha", "Veteran Sergeant Metaurus"]
	var source_loadout_name: String = "Dainal Kornelius" if model_index == 2 else source_model_names[model_index]
	return {"stats": stats, "ranged": ranged, "melee": melee, "keywords": model_keywords, "base_size_source_mm": source_base_sizes_mm[model_index], "base_radius_inches": float(source_base_sizes_mm[model_index]) / 50.8, "source_model_name": source_model_names[model_index], "source_loadout_name": source_loadout_name}

static func victrix_honour_guard_model_loadout(model_index: int) -> Dictionary:
	var carbine := {"id": "master-crafted-bolt-carbine", "profiles": {"standard": _weapon("Master-crafted Bolt Carbine", 24.0, 2, 2, 5, -1, 2, {"rapid-fire": 1, "assault": true})}}
	var power_weapon := {"id": "master-crafted-power-weapon", "profiles": {"standard": _weapon("Master-crafted Power Weapon", 0.0, 5, 2, 5, -2, 2, {})}}
	var blades := {"id": "blades-of-honour", "profiles": {"standard": _weapon("Blades of Honour", 0.0, 6, 2, 6, -2, 2, {"twin-linked": true, "precision": true})}}
	match model_index:
		0: return {"role": "chapter-ancient", "source_model_name": "Chapter Ancient", "ranged": [carbine.duplicate(true)], "melee": [power_weapon.duplicate(true)], "keywords": ["INFANTRY", "IMPERIUM", "TACTICUS", "ADEPTUS ASTARTES", "ULTRAMARINES", "EPIC HERO", "ANCIENT"]}
		1: return {"role": "chapter-champion", "source_model_name": "Chapter Champion", "ranged": [], "melee": [blades.duplicate(true)], "keywords": ["INFANTRY", "IMPERIUM", "TACTICUS", "ADEPTUS ASTARTES", "ULTRAMARINES", "EPIC HERO", "CHAMPION"]}
		_: return {"role": "victrix-honour-guard", "source_model_name": "Victrix Honour Guard", "ranged": [carbine.duplicate(true)], "melee": [power_weapon.duplicate(true)], "keywords": ["INFANTRY", "IMPERIUM", "TACTICUS", "ADEPTUS ASTARTES", "ULTRAMARINES"]}

static func victrix_honour_guard_composition_options() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for model_count in [3, 6]:
		for include_ancient in [false, true]:
			for include_champion in [false, true]:
				var guard_count := int(model_count) - int(include_ancient) - int(include_champion)
				if guard_count < 1: continue
				var roles: Array[String] = []
				if include_ancient: roles.append("chapter-ancient")
				if include_champion: roles.append("chapter-champion")
				for _guard in range(guard_count): roles.append("victrix-honour-guard")
				var role_names: Array[String] = []
				if include_ancient: role_names.append("Ancient")
				if include_champion: role_names.append("Champion")
				role_names.append("%d Guard%s" % [guard_count, "s" if guard_count != 1 else ""])
				var id := "guards-only"
				if include_ancient and include_champion: id = "ancient-champion"
				elif include_ancient: id = "ancient"
				elif include_champion: id = "champion"
				result.append({"id": id, "models": int(model_count), "label": " + ".join(role_names), "roles": roles, "wargear_cost": 15 if include_ancient else 0})
	return result

static func firestrike_autocannon() -> Dictionary:
	return profile("firestrike-servo-turrets").additional_weapon_profiles.ranged[0].duplicate(true)

static func _redemptor_heavy_onslaught() -> Dictionary:
	var weapon := {"id": "heavy-onslaught-gatling-cannon", "profiles": {"standard": _weapon("Heavy Onslaught Gatling Cannon", 24.0, 12, 3, 6, -1, 1, {"devastating-wounds": true, "sustained-hits": 2})}}
	weapon.profiles.standard.target_restricted_traits = {"devastating-wounds": ["MONSTER", "VEHICLE"], "sustained-hits": ["MONSTER", "VEHICLE"]}
	return weapon

static func _redemptor_onslaught() -> Dictionary:
	var weapon := {"id": "onslaught-gatling-cannon", "profiles": {"standard": _weapon("Onslaught Gatling Cannon", 24.0, 8, 3, 5, -1, 1, {"devastating-wounds": true})}}
	weapon.profiles.standard.target_restricted_traits = {"devastating-wounds": ["MONSTER", "VEHICLE"]}
	return weapon

static func _hailstrike_onslaught() -> Dictionary:
	var weapon := _weapon("Onslaught Gatling Cannon", 24.0, 8, 3, 5, -1, 1, {"devastating-wounds": true, "ignores-cover": true})
	weapon.target_restricted_traits = {"devastating-wounds": ["MONSTER", "VEHICLE"]}
	return weapon

static func redemptor_weapons(fragstorm: bool = true, heavy_flamer: bool = true, macro_plasma: bool = false, icarus_rocket_pod: bool = false) -> Array[Dictionary]:
	var data := profile("redemptor-dreadnought")
	var options: Dictionary = data.additional_weapon_profiles
	var ranged: Array[Dictionary] = [options.fragstorm.duplicate(true) if fragstorm else options.storm_bolters.duplicate(true),
		options.heavy_flamer.duplicate(true) if heavy_flamer else options.onslaught.duplicate(true),
		options.macro_plasma.duplicate(true) if macro_plasma else data.ranged[2].duplicate(true)]
	if icarus_rocket_pod: ranged.append(options.icarus_rocket_pod.duplicate(true))
	return ranged

static func _brutalis_talons() -> Dictionary:
	var weapon := {"id": "brutalis-talons", "profiles": {"standard": _weapon("Brutalis Talons", 0.0, 8, 3, 10, -2, 2, {"sustained-hits": 1, "twin-linked": true, "cleave": 2})}}
	weapon.profiles.standard.target_restricted_traits = {"sustained-hits": ["MONSTER", "VEHICLE"]}
	return weapon

static func _death_company_blood_talons() -> Dictionary:
	var weapon := {"id": "blood-talons", "profiles": {"standard": _weapon("Blood Talons", 0.0, 8, 3, 10, -2, 2, {"sustained-hits": 1, "twin-linked": true, "cleave": 2})}}
	weapon.profiles.standard.target_restricted_traits = {"sustained-hits": ["MONSTER", "VEHICLE"]}
	return weapon

static func _death_company_heavy_bolt_pistol() -> Dictionary:
	return {"id": "heavy-bolt-pistol", "profiles": {"standard": _weapon("Heavy Bolt Pistol", 18.0, 1, 3, 5, -1, 1, {"close-quarters": true})}}

static func _death_company_chainsword() -> Dictionary:
	return {"id": "chainsword", "profiles": {"standard": _weapon("Chainsword", 0.0, 4, 3, 5, -1, 1, {})}}

static func _death_company_optional_ranged(jump_packs: bool) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if not jump_packs:
		result.append({"id": "bolt-rifle-fire", "profiles": {
			"focused-fire": _weapon("Bolt Rifle - Focused Fire", 24.0, 1, 3, 6, -1, 2, {"heavy": true, "rapid-fire": 1}),
			"saturation": _weapon("Bolt Rifle - Saturation", 24.0, 2, 3, 5, -1, 1, {"assault": true, "rapid-fire": 1})}})
		result.append({"id": "grenade-launcher", "profiles": {
			"frag": _weapon("Grenade Launcher - Frag", 24.0, 4, 3, 4, -1, 1, {"blast": 1}),
			"krak": _weapon("Grenade Launcher - Krak", 24.0, 2, 3, 10, -2, 3, {"rapid-fire": 1})}})
	result.append_array([
		{"id": "hand-flamer", "profiles": {"standard": _weapon("Hand Flamer", 9.0, 3, 0, 4, 0, 1, {"torrent": true, "close-quarters": true})}},
		{"id": "inferno-pistol", "profiles": {"standard": _weapon("Inferno Pistol", 9.0, 1, 3, 8, -3, "D3+2", {"melta": 1, "close-quarters": true})}},
		{"id": "plasma-pistol", "profiles": {
			"standard": _weapon("Plasma Pistol - Standard", 12.0, 1, 3, 7, -2, 1, {"close-quarters": true}),
			"supercharge": _weapon("Plasma Pistol - Supercharge", 12.0, 1, 3, 8, -3, 2, {"hazardous": true, "close-quarters": true})}}
	])
	return result

static func _death_company_optional_melee(jump_packs: bool) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if not jump_packs: result.append({"id": "combat-blade", "profiles": {"standard": _weapon("Combat Blade", 0.0, 3, 3, 5, 0, 1, {})}})
	result.append_array([
		{"id": "eviscerator", "profiles": {"standard": _weapon("Eviscerator", 0.0, 3, 3, 7, -2, 2, {"cleave": 1})}},
		{"id": "power-fist", "profiles": {"standard": _weapon("Power Fist", 0.0, 3, 3, 8, -2, 2, {})}},
		{"id": "power-weapon", "profiles": {"standard": _weapon("Power Weapon", 0.0, 4, 3, 5, -2, 1, {})}}
	])
	if not jump_packs: result.append({"id": "thunder-hammer", "profiles": {"standard": _weapon("Thunder Hammer", 0.0, 3, 4, 8, -2, 3, {"devastating-wounds": true})}})
	return result

static func brutalis_weapons(talons: bool = false, multi_melta: bool = false) -> Dictionary:
	var data := profile("brutalis-dreadnought")
	var ranged: Array[Dictionary] = []
	if not talons: ranged.append(data.ranged[0].duplicate(true))
	ranged.append(data.additional_weapon_profiles.twin_multi_melta.duplicate(true) if multi_melta else data.additional_weapon_profiles.twin_heavy_bolter.duplicate(true))
	ranged.append(data.ranged[2].duplicate(true))
	var melee: Array[Dictionary] = [data.additional_weapon_profiles.brutalis_talons.duplicate(true) if talons else data.melee[0].duplicate(true)]
	return {"ranged": ranged, "melee": melee}

static func invictor_weapons(autocannon: bool = false) -> Array[Dictionary]:
	var data := profile("invictor-tactical-warsuit")
	var result: Array[Dictionary] = []
	for index in range(data.ranged.size()):
		if index == 2 and autocannon: result.append(data.additional_weapon_profiles.twin_ironhail_autocannon.duplicate(true))
		else: result.append(data.ranged[index].duplicate(true))
	return result

static func digest() -> String:
	return var_to_str({"id": ID, "profiles": catalog(), "ancient_power_weapon": ancient_weapons(true), "bladeguard_pistols": [bladeguard_pistol("volkite"), bladeguard_pistol("plasma")], "hellblaster_plasma_pistol": hellblaster_pistol(true), "aggressor_boltstorm": aggressor_ranged(true), "eradicator_multi_melta": eradicator_ranged(true), "eliminator_las": eliminator_gun("las"), "eliminator_instigator": eliminator_gun("carbine"), "sternguard_heavy": sternguard_gun("heavy"), "sternguard_pyrecannon": sternguard_gun("pyre"), "sternguard_sergeant": [sternguard_melee("chain"), sternguard_melee("fist"), sternguard_melee("power")], "captain_loadouts": [captain_weapons("neo-volkite"), captain_weapons("plasma-pistol"), captain_weapons("relic-shield", true)], "terminator_captain_alternatives": terminator_captain_weapons(true, true), "gravis_captain_alternatives": [gravis_captain_weapons("blade"), gravis_captain_weapons("chainsword"), gravis_captain_weapons("fist")], "phobos_lieutenant_carbine": phobos_lieutenant_gun(true)}).sha256_text()

static func aggressor_ranged(boltstorm: bool) -> Array:
	if not boltstorm: return profile("aggressor-squad").ranged.duplicate(true)
	return [
		{"id": "auto-boltstorm-gauntlets", "profiles": {"standard": _weapon("Auto Boltstorm Gauntlets", 18.0, 3, 3, 5, -1, 1, {"close-quarters": true, "twin-linked": true})}},
		{"id": "fragstorm-grenade-launcher", "profiles": {"standard": _weapon("Fragstorm Grenade Launcher", 18.0, 3, 3, 4, -1, 1, {"blast": 1})}}
	]

static func eradicator_ranged(multi: bool) -> Dictionary:
	var rifle: Dictionary = profile("eradicator-squad-with-melta-rifles").ranged[0].duplicate(true)
	if not multi: return rifle
	return {"id": "multi-melta", "profiles": {
		"standard": _weapon("Multi-melta", 18.0, 2, 3, 10, -3, "D3+2", {"melta": 3}),
		"hunter": _weapon("Multi-melta - Hunter", 18.0, 2, 2, 12, -3, "D3+2", {"melta": 3, "hunter": ["Monster", "Vehicle"]})}}

static func hellblaster_pistol(plasma: bool) -> Dictionary:
	if not plasma: return profile("hellblaster-squad").ranged[1].duplicate(true)
	return {"id": "plasma-pistol", "profiles": {
		"standard": _weapon("Plasma Pistol - Standard", 12.0, 1, 3, 7, -2, 1, {"close-quarters": true}),
		"supercharge": _weapon("Plasma Pistol - Supercharge", 12.0, 1, 3, 8, -3, 2, {"close-quarters": true, "hazardous": true})}}

static func jump_pack_pistol(kind: String) -> Dictionary:
	if kind == "hand-flamer": return {"id": "hand-flamer", "profiles": {"standard": _weapon("Hand Flamer", 9.0, 3, 0, 4, 0, 1, {"close-quarters": true, "torrent": true})}}
	if kind == "plasma-pistol": return {"id": "plasma-pistol", "profiles": {"standard": _weapon("Plasma Pistol - Standard", 12.0, 1, 3, 7, -2, 1, {"close-quarters": true}), "supercharge": _weapon("Plasma Pistol - Supercharge", 12.0, 1, 3, 8, -3, 2, {"close-quarters": true, "hazardous": true})}}
	return profile("assault-intercessors-with-jump-packs").ranged[0].duplicate(true)

static func jump_pack_sergeant_melee(kind: String) -> Dictionary:
	if kind == "power-fist": return {"id": "power-fist", "profiles": {"standard": _weapon("Power Fist", 0.0, 3, 3, 8, -2, 2, {})}}
	if kind == "power-weapon": return {"id": "power-weapon", "profiles": {"standard": _weapon("Power Weapon", 0.0, 4, 3, 5, -2, 1, {})}}
	return profile("assault-intercessors-with-jump-packs").melee[0].duplicate(true)

static func assault_intercessor_sergeant_pistol(kind: String) -> Dictionary:
	if kind == "heavy-bolt-pistol": return profile("assault-intercessor-squad").ranged[0].duplicate(true)
	return additional_weapon("assault-intercessor-squad", "ranged", kind)

static func assault_intercessor_sergeant_melee(kind: String) -> Dictionary:
	if kind == "chainsword": return profile("assault-intercessor-squad").melee[0].duplicate(true)
	return additional_weapon("assault-intercessor-squad", "melee", kind)

static func jump_pack_captain_weapons(loadout: String) -> Dictionary:
	var pistol: Dictionary
	var melee: Dictionary
	var shield := false
	match loadout:
		"default":
			pistol = {"id": "heavy-bolt-pistol", "profiles": {"standard": _weapon("Heavy Bolt Pistol", 18.0, 1, 2, 5, -1, 1, {"close-quarters": true})}}
			melee = {"id": "chainsword", "profiles": {"standard": _weapon("Chainsword", 0.0, 8, 2, 5, -1, 1, {"sustained-hits": 1})}}
		"hand-flamer":
			pistol = {"id": "hand-flamer", "profiles": {"standard": _weapon("Hand Flamer", 9.0, 3, 0, 4, 0, 1, {"close-quarters": true, "torrent": true})}}
			melee = jump_pack_captain_weapons("default").melee[0]
		"plasma-pistol":
			pistol = {"id": "plasma-pistol", "profiles": {"standard": _weapon("Plasma Pistol - Standard", 12.0, 1, 2, 7, -2, 1, {"close-quarters": true}), "supercharge": _weapon("Plasma Pistol - Supercharge", 12.0, 1, 2, 8, -3, 2, {"close-quarters": true, "hazardous": true})}}
			melee = jump_pack_captain_weapons("default").melee[0]
		"power-fist":
			pistol = jump_pack_captain_weapons("default").ranged[0]
			melee = {"id": "power-fist", "profiles": {"standard": _weapon("Power Fist", 0.0, 5, 2, 8, -2, 2, {})}}
		"relic-weapon":
			pistol = jump_pack_captain_weapons("default").ranged[0]
			melee = {"id": "relic-weapon", "profiles": {"standard": _weapon("Relic Weapon", 0.0, 6, 2, 6, -2, 2, {})}}
		"thunder-hammer-shield":
			melee = {"id": "thunder-hammer", "profiles": {"standard": _weapon("Thunder Hammer", 0.0, 5, 3, 8, -2, 3, {"devastating-wounds": true})}}
			shield = true
		"chainsword-shield":
			melee = jump_pack_captain_weapons("default").melee[0]
			shield = true
		_:
			return {}
	return {"ranged": [pistol] if not pistol.is_empty() else [], "melee": [melee], "relic_shield": shield}

static func vanguard_veteran_weapons(is_sergeant: bool, pistol: String = "heavy-bolt-pistol", melee: String = "default", shield: bool = false) -> Dictionary:
	var ranged: Array[Dictionary] = []
	if not shield:
		if pistol == "heavy-bolt-pistol": ranged.append({"id": "heavy-bolt-pistol", "profiles": {"standard": _weapon("Heavy Bolt Pistol", 18.0, 1, 3, 5, -1, 1, {"close-quarters": true})}})
		elif pistol == "plasma-pistol": ranged.append({"id": "plasma-pistol", "profiles": {"standard": _weapon("Plasma Pistol - Standard", 12.0, 1, 3, 7, -2, 1, {"close-quarters": true}), "supercharge": _weapon("Plasma Pistol - Supercharge", 12.0, 1, 3, 8, -3, 2, {"close-quarters": true, "hazardous": true})}})
		else: return {}
	elif pistol != "combat-shield": return {}
	var stats: Dictionary
	var weapon_id: String
	if is_sergeant:
		match melee:
			"default", "relic-blade":
				weapon_id = "relic-blade"
				stats = _vanguard_relic_blade()
			"power-fist":
				weapon_id = "power-fist"
				stats = _weapon("Power Fist", 0.0, 3, 3, 8, -2, 2, {})
			"thunder-hammer":
				weapon_id = "thunder-hammer"
				stats = _weapon("Thunder Hammer", 0.0, 3, 4, 8, -2, 3, {"devastating-wounds": true})
			_:
				return {}
	else:
		if melee not in ["default", "master-crafted-power-weapon"]: return {}
		weapon_id = "master-crafted-power-weapon"
		stats = _weapon("Master-crafted Power Weapon", 0.0, 3, 3, 5, -2, 2, {})
	return {"ranged": ranged, "melee": [{"id": weapon_id, "profiles": {"standard": stats}}], "combat_shield": shield}

static func vanguard_veteran_squad_weapons(loadout: String = "bolt-pistol") -> Dictionary:
	var data := profile("vanguard-veteran-squad")
	if data.is_empty() or loadout not in data.get("options", {}).get("pistol_replacements", []): return {}
	var ranged: Array[Dictionary] = []
	var shield := loadout == "storm-shield"
	if not shield:
		var pistol := _profile_weapon(data, "ranged", loadout)
		if pistol.is_empty(): return {}
		ranged.append(pistol)
	var melee := [_profile_weapon(data, "melee", "heirloom-weapon")]
	if melee.has({}): return {}
	return {"ranged": ranged, "melee": melee, "invulnerable_target": 4 if shield else 0}

static func _weapon(label: String, range_inches: float, attacks: Variant, skill: Variant, strength: int, ap: int, damage: Variant, keywords: Dictionary) -> Dictionary:
	return {"name": label, "range_inches": range_inches, "attacks": attacks, "skill": skill,
		"strength": strength, "ap": ap, "damage": damage, "keywords": keywords}

static func _onslaught_gatling_cannon() -> Dictionary:
	var weapon := {"id": "onslaught-gatling-cannon", "profiles": {"standard": _weapon("Onslaught Gatling Cannon", 24.0, 8, 3, 5, -1, 1, {"devastating-wounds": true})}}
	weapon.profiles.standard.target_restricted_traits = {"devastating-wounds": ["MONSTER", "VEHICLE"]}
	return weapon

static func _invader_atv_multi_melta() -> Dictionary:
	return {"id": "multi-melta", "profiles": {"standard": _weapon("Multi-melta", 18.0, 2, 3, 10, -3, "D3+2", {"melta": 3})}}

static func invader_atv_weapons(multi_melta: bool = false) -> Array[Dictionary]:
	var source := profile("invader-atvs")
	var guns: Array[Dictionary] = []
	for weapon: Dictionary in source.ranged: guns.append(weapon.duplicate(true))
	if multi_melta: guns[1] = source.additional_weapon_profiles.ranged[0].duplicate(true)
	return guns

static func _vanguard_relic_blade() -> Dictionary:
	var stats := _weapon("Relic Blade", 0.0, 3, 3, 6, -2, 2, {"cleave": 1, "lethal-hits": true})
	stats.target_restricted_traits = {"lethal-hits": ["MONSTER", "VEHICLE"]}
	return stats

static func eliminator_gun(kind: String) -> Dictionary:
	if kind == "las": return {"id": "las-fusil", "profiles": {"standard": _weapon("Las Fusil", 36.0, 1, 3, 10, -3, "D3+3", {"heavy": true})}}
	if kind == "carbine":
		var stats := _weapon("Instigator Bolt Carbine", 24.0, 2, 2, 5, -2, 2, {"lethal-hits": true, "rapid-fire": 2, "precision": true})
		stats.target_restricted_traits = {"lethal-hits": ["MONSTER", "VEHICLE"]}
		return {"id": "instigator-bolt-carbine", "profiles": {"standard": stats}}
	return profile("eliminator-squad").ranged[0].duplicate(true)

static func sternguard_gun(kind: String) -> Dictionary:
	if kind == "heavy": return {"id": "heavy-bolter", "profiles": {"standard": _weapon("Heavy Bolter", 36.0, 3, 3, 5, -1, 2, {"heavy": true, "rapid-fire": 2, "sustained-hits": 1})}}
	if kind == "pyre": return {"id": "pyrecannon", "profiles": {"standard": _weapon("Pyrecannon", 12.0, 4, 0, 6, -1, 1, {"blast": 2, "torrent": true})}}
	return profile("sternguard-veteran-squad").ranged[0].duplicate(true)

static func sternguard_melee(kind: String) -> Dictionary:
	if kind == "fist": return {"id": "power-fist", "profiles": {"standard": _weapon("Power Fist", 0.0, 4, 3, 8, -2, 2, {})}}
	if kind == "power": return {"id": "power-weapon", "profiles": {"standard": _weapon("Power Weapon", 0.0, 5, 3, 5, -2, 1, {})}}
	return {"id": "chainsword", "profiles": {"standard": _weapon("Chainsword", 0.0, 6, 3, 5, -1, 1, {})}}

static func bladeguard_pistol(kind: String) -> Dictionary:
	if kind == "volkite": return {"id": "neo-volkite-pistol", "profiles": {"standard": _weapon("Neo-volkite Pistol", 12.0, 1, 3, 5, 0, 2, {"close-quarters": true, "devastating-wounds": true})}}
	if kind == "plasma": return {"id": "plasma-pistol", "profiles": {
		"standard": _weapon("Plasma Pistol - Standard", 12.0, 1, 3, 7, -2, 1, {"close-quarters": true}),
		"supercharge": _weapon("Plasma Pistol - Supercharge", 12.0, 1, 3, 8, -3, 2, {"close-quarters": true, "hazardous": true})}}
	return profile("bladeguard-veteran-squad").ranged[0].duplicate(true)

static func ancient_weapons(power: bool) -> Dictionary:
	var data := profile("ancient")
	if power:
		data.ranged = [data.ranged[1]]
		data.melee.append({"id": "power-weapon", "profiles": {"standard": _weapon("Power Weapon", 0.0, 5, 3, 5, -2, 1, {})}})
	return {"ranged": data.ranged, "melee": data.melee}

static func scout_ranged(gun: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = [{"id": "bolt-pistol", "profiles": {"standard": _weapon("Bolt Pistol", 12.0, 1, 3, 5, -1, 1, {"close-quarters": true})}}]
	match gun:
		"boltgun": result.append({"id": "boltgun", "profiles": {"standard": _weapon("Boltgun", 24.0, 1, 3, 5, -1, 1, {"rapid-fire": 1})}})
		"shotgun": result.append({"id": "shotgun", "profiles": {"standard": _weapon("Shotgun", 18.0, 2, 3, 4, -1, 1, {"assault": true, "blast": 1})}})
		"sniper-rifle": result.append({"id": "sniper-rifle", "profiles": {"standard": _weapon("Sniper Rifle", 36.0, 1, 3, 5, -2, 2, {"heavy": true, "precision": true})}})
		"heavy-bolter": result.append({"id": "heavy-bolter", "profiles": {"standard": _weapon("Heavy Bolter", 36.0, 3, 4, 5, -1, 2, {"rapid-fire": 2, "sustained-hits": 1, "heavy": true})}})
		"missile-launcher": result.append({"id": "missile-launcher", "profiles": {
			"frag": _weapon("Missile Launcher - Frag", 48.0, 4, 4, 4, -1, 1, {"blast": 1, "heavy": true}),
			"krak": _weapon("Missile Launcher - Krak", 48.0, 1, 4, 10, -2, "D3+3", {})}})
		_: return []
	return result

static func scout_melee(blade: String) -> Array[Dictionary]:
	if blade == "chainsword": return [{"id": "chainsword", "profiles": {"standard": _weapon("Chainsword", 0.0, 4, 3, 4, -1, 1, {})}}]
	if blade == "combat-knife": return [{"id": "combat-knife", "profiles": {"standard": _weapon("Combat Knife", 0.0, 3, 3, 4, -1, 1, {})}}]
	return []

static func terminator_captain_weapons(combi: bool, fist: bool) -> Dictionary:
	var data := profile("captain-in-terminator-armour")
	if combi:
		data.ranged = [{"id": "combi-weapon", "profiles": {
			"infernus": _weapon("Combi-weapon - Infernus", 12.0, 3, 0, 4, 0, 1, {"torrent": true, "blast": 1}),
			"purgatus": _weapon("Combi-weapon - Purgatus", 24.0, 2, 2, 7, -2, 2, {}),
			"damnatus": _weapon("Combi-weapon - Damnatus", 12.0, 1, 2, 9, -3, "D3+2", {"melta": 2})}}]
	if fist: data.melee = [{"id": "relic-fist", "profiles": {"standard": _weapon("Relic Fist", 0.0, 5, 2, 8, -2, 2, {})}}]
	return {"ranged": data.ranged, "melee": data.melee}

static func captain_weapons(ranged_loadout: String = "default", fist: bool = false) -> Dictionary:
	if ranged_loadout == "relic-shield" and fist: return {}
	var ranged: Array = []
	var relic_shield := false
	match ranged_loadout:
		"default": ranged = profile("captain").ranged.duplicate(true)
		"neo-volkite": ranged = [{"id": "neo-volkite-pistol", "profiles": {"standard": _weapon("Neo-volkite Pistol", 12.0, 1, 2, 5, 0, 2, {"close-quarters": true, "devastating-wounds": true})}}]
		"plasma-pistol": ranged = [{"id": "plasma-pistol", "profiles": {"standard": _weapon("Plasma Pistol - Standard", 12.0, 1, 2, 7, -2, 1, {"close-quarters": true}), "supercharge": _weapon("Plasma Pistol - Supercharge", 12.0, 1, 2, 8, -3, 2, {"hazardous": true, "close-quarters": true})}}]
		"relic-shield":
			relic_shield = true
			ranged = [profile("captain").ranged[0].duplicate(true)]
		_:
			return {}
	var melee: Array = profile("captain").melee.duplicate(true)
	if fist: melee = [{"id": "power-fist", "profiles": {"standard": _weapon("Power Fist", 0.0, 5, 2, 8, -2, 2, {})}}]
	return {"ranged": ranged, "melee": melee, "relic_shield": relic_shield}

static func blood_angels_captain_weapons(pistol_package: String = "heavy-bolt-pistol", melee_package: String = "master-crafted-chainsword") -> Dictionary:
	var data := profile("blood-angels-captain")
	if data.is_empty() or pistol_package not in data.get("options", {}).get("ranged_packages", []) or melee_package not in data.get("options", {}).get("melee_packages", []): return {}
	var ranged: Array = data.ranged.duplicate(true) if pistol_package == "heavy-bolt-pistol" else [additional_weapon("blood-angels-captain", "ranged", pistol_package)]
	var melee: Array = data.melee.duplicate(true) if melee_package == "master-crafted-chainsword" else [additional_weapon("blood-angels-captain", "melee", melee_package)]
	if ranged.has({}) or melee.has({}): return {}
	return {"ranged": ranged, "melee": melee}

static func death_company_captain_weapons(pistol_package: String = "heavy-bolt-pistol", melee_package: String = "master-crafted-chainsword") -> Dictionary:
	var data := profile("death-company-captain")
	if data.is_empty() or pistol_package not in data.get("options", {}).get("ranged_packages", []) or melee_package not in data.get("options", {}).get("melee_packages", []): return {}
	var ranged: Array = data.ranged.duplicate(true) if pistol_package == "heavy-bolt-pistol" else [additional_weapon("death-company-captain", "ranged", pistol_package)]
	var melee: Array = data.melee.duplicate(true) if melee_package == "master-crafted-chainsword" else [additional_weapon("death-company-captain", "melee", melee_package)]
	if ranged.has({}) or melee.has({}): return {}
	return {"ranged": ranged, "melee": melee}

static func death_company_jump_captain_weapons(loadout: String = "default") -> Dictionary:
	var data := profile("death-company-captain-with-jump-pack")
	if data.is_empty() or loadout not in data.get("options", {}).get("loadout_packages", []): return {}
	var ranged: Array = []
	var melee: Array = []
	var shield := false
	var pistol := "heavy-bolt-pistol"
	var blade := "chainsword"
	match loadout:
		"default": pass
		"thunder-hammer-shield":
			pistol = "none"
			blade = "thunder-hammer"
			shield = true
		"chainsword-shield":
			pistol = "none"
			shield = true
		_:
			var parts := loadout.split("-", false)
			if parts.size() < 3: return {}
			blade = parts[parts.size() - 2] + "-" + parts[parts.size() - 1]
			pistol = "-".join(parts.slice(0, parts.size() - 2))
	if pistol != "none":
		if pistol == "heavy-bolt-pistol": ranged = data.ranged.duplicate(true)
		else: ranged = [additional_weapon("death-company-captain-with-jump-pack", "ranged", pistol)]
	if blade == "chainsword": melee = data.melee.duplicate(true)
	else: melee = [additional_weapon("death-company-captain-with-jump-pack", "melee", blade)]
	if ranged.has({}) or melee.has({}): return {}
	return {"ranged": ranged, "melee": melee, "relic_shield": shield}

static func lieutenant_weapons(ranged_package: String = "default", fists_replacement: String = "ceramite-fists", storm_shield: bool = false) -> Dictionary:
	var data := profile("lieutenant")
	if data.is_empty() or ranged_package not in data.options.ranged_packages or fists_replacement not in data.options.fists_replacements: return {}
	if storm_shield and ranged_package != data.options.storm_shield_requires: return {}
	var ranged: Array = []
	var melee: Array = []
	var pistol: Dictionary = data.ranged[0].duplicate(true)
	var bolter: Dictionary = data.ranged[1].duplicate(true)
	var fists: Dictionary = data.melee[0].duplicate(true)
	match ranged_package:
		"default": ranged = [pistol, bolter]
		"heavy-bolt-pistol": ranged = [data.additional_weapon_profiles.ranged[0].duplicate(true), bolter]
		"power-weapon":
			ranged = [pistol]
			melee.append(data.additional_weapon_profiles.melee[0].duplicate(true))
		"heavy-pistol-power-weapon":
			ranged = [data.additional_weapon_profiles.ranged[0].duplicate(true)]
			melee.append(data.additional_weapon_profiles.melee[0].duplicate(true))
		"plasma-pistol": ranged = [pistol, data.additional_weapon_profiles.ranged[2].duplicate(true)]
		"heavy-pistol-plasma-pistol": ranged = [data.additional_weapon_profiles.ranged[0].duplicate(true), data.additional_weapon_profiles.ranged[2].duplicate(true)]
		"power-fist":
			ranged = [pistol]
			melee.append(data.additional_weapon_profiles.melee[1].duplicate(true))
		"heavy-pistol-power-fist":
			ranged = [data.additional_weapon_profiles.ranged[0].duplicate(true)]
			melee.append(data.additional_weapon_profiles.melee[1].duplicate(true))
		"neo-volkite":
			ranged = [data.additional_weapon_profiles.ranged[1].duplicate(true)]
			melee.append(data.additional_weapon_profiles.melee[0].duplicate(true))
		_:
			return {}
	match fists_replacement:
		"ceramite-fists": melee.append(fists)
		"power-weapon": melee.append(data.additional_weapon_profiles.melee[0].duplicate(true))
		"power-fist": melee.append(data.additional_weapon_profiles.melee[1].duplicate(true))
	if ranged.is_empty() or melee.is_empty(): return {}
	return {"ranged": ranged, "melee": melee, "storm_shield": storm_shield, "invulnerable_target": 4 if storm_shield else 0}

static func gravis_captain_weapons(mode: String) -> Dictionary:
	var data := profile("captain-in-gravis-armour")
	if mode == "rifle": return {"ranged": data.ranged, "melee": data.melee}
	var relic: Dictionary
	match mode:
		"blade": relic = {"id": "relic-blade", "profiles": {"standard": _weapon("Relic Blade", 0.0, 2, 2, 6, -2, 2, {"extra-attacks": true})}}
		"chainsword": relic = {"id": "relic-chainsword", "profiles": {"standard": _weapon("Relic Chainsword", 0.0, 3, 2, 5, -1, 2, {"extra-attacks": true})}}
		"fist": relic = {"id": "relic-power-fist", "profiles": {"standard": _weapon("Relic Power Fist", 0.0, 1, 2, 8, -2, 2, {"extra-attacks": true})}}
		_: return {}
	return {"ranged": [{"id": "boltstorm-gauntlet", "profiles": {"standard": _weapon("Boltstorm Gauntlet", 12.0, 3, 2, 5, -1, 1, {"close-quarters": true})}}],
		"melee": [{"id": "boltstorm-gauntlet", "profiles": {"standard": _weapon("Boltstorm Gauntlet", 0.0, 5, 2, 8, -2, 2, {})}}, relic]}

static func phobos_lieutenant_gun(carbine: bool) -> Array:
	if carbine: return [{"id": "master-crafted-bolt-carbine", "profiles": {"standard": _weapon("Master-crafted bolt carbine", 24.0, 2, 2, 4, 0, 2, {})}}]
	return profile("lieutenant-in-phobos-armour").ranged.duplicate(true)

static func outrider_weapons(plasma: bool, melee_kind: String) -> Dictionary:
	var data := profile("outrider-squad")
	var ranged: Array = data.ranged.duplicate(true)
	if plasma: ranged[0] = data.additional_weapon_profiles.ranged[0].duplicate(true)
	var melee: Dictionary = data.melee[0].duplicate(true)
	match melee_kind:
		"power-weapon": melee = data.additional_weapon_profiles.melee[0].duplicate(true)
		"thunder-hammer": melee = data.additional_weapon_profiles.melee[1].duplicate(true)
	return {"ranged": ranged, "melee": [melee]}

static func scout_bike_sergeant_option_label(option: String) -> String:
	var labels := {"bolt-pistol": "Bolt Pistol", "boltgun": "Boltgun", "combi-weapon": "Combi-weapon", "chainsword": "Chainsword", "grav-pistol": "Grav-pistol", "hand-flamer": "Hand Flamer", "inferno-pistol": "Inferno Pistol", "plasma-pistol": "Plasma Pistol", "power-fist": "Power Fist", "power-weapon": "Power Weapon", "storm-bolter": "Storm Bolter", "thunder-hammer": "Thunder Hammer"}
	return str(labels.get(option, ""))

static func scout_bike_squad_weapons(grenade_launcher: bool = false, sergeant_option: String = "bolt-pistol") -> Dictionary:
	var data := profile("scout-bike-squad")
	var legal_options: Array[String] = ["bolt-pistol", "boltgun", "combi-weapon", "chainsword", "grav-pistol", "hand-flamer", "inferno-pistol", "plasma-pistol", "power-fist", "power-weapon", "storm-bolter", "thunder-hammer"]
	if data.is_empty() or sergeant_option not in legal_options: return {}
	var ranged: Array = data.ranged.duplicate(true)
	var melee: Array = data.melee.duplicate(true)
	if grenade_launcher:
		var launcher := additional_weapon("scout-bike-squad", "ranged", "grenade-launcher")
		if launcher.is_empty(): return {}
		ranged[2] = launcher
	if sergeant_option != "bolt-pistol":
		ranged.remove_at(0)
		var sidearm := additional_weapon("scout-bike-squad", "ranged", sergeant_option)
		if sergeant_option in ["chainsword", "power-fist", "power-weapon", "thunder-hammer"]:
			sidearm = additional_weapon("scout-bike-squad", "melee", sergeant_option)
			if sidearm.is_empty(): return {}
			melee.append(sidearm)
		else:
			if sidearm.is_empty(): return {}
			ranged.insert(0, sidearm)
	return {"ranged": ranged, "melee": melee}

static func ravenwing_black_knight_weapons(grenade_launcher: bool = false) -> Dictionary:
	var data := profile("ravenwing-black-knights")
	var ranged: Array = data.ranged.duplicate(true)
	if grenade_launcher: ranged[1] = data.additional_weapon_profiles.ranged[0].duplicate(true)
	return {"ranged": ranged, "melee": data.melee.duplicate(true)}

static func sanguinary_guard_weapons(inferno_pistol: bool = false) -> Dictionary:
	var data := profile("sanguinary-guard")
	if data.is_empty(): return {}
	var ranged: Array = data.ranged.duplicate(true)
	if inferno_pistol: ranged[0] = data.additional_weapon_profiles.ranged[0].duplicate(true)
	return {"ranged": ranged, "melee": data.melee.duplicate(true)}

static func sanguinary_guard_inferno_limit(model_count: int) -> int:
	return floori(float(model_count) / 3.0) if model_count in [3, 6] else 0

static func sanguinary_guard_loadouts_valid(loadouts: Array[String], model_count: int) -> bool:
	if model_count not in [3, 6] or loadouts.size() != model_count: return false
	var inferno_count := 0
	for loadout: String in loadouts:
		if loadout == "inferno-pistol": inferno_count += 1
		elif loadout != "angelus-boltgun": return false
	return inferno_count <= sanguinary_guard_inferno_limit(model_count)

static func ravenwing_command_model_loadout(role: String, grenade_launcher: bool = false) -> Dictionary:
	var ranged: Array = [{"id": "bolt-pistol", "profiles": {"standard": _weapon("Bolt Pistol", 12.0, 1, 3, 5, -1, 1, {"close-quarters": true})}}]
	if grenade_launcher:
		ranged.append({"id": "grenade-launcher", "profiles": {
			"frag": _weapon("Grenade Launcher - Frag", 24.0, 4, 3, 4, -1, 1, {"blast": 1}),
			"krak": _weapon("Grenade Launcher - Krak", 24.0, 1, 3, 10, -2, 3, {"rapid-fire": 1})}})
	else:
		ranged.append({"id": "plasma-talon", "profiles": {
			"standard": _weapon("Plasma Talon - Standard", 18.0, 2, 3, 7, -2, 1, {"rapid-fire": 1}),
			"supercharge": _weapon("Plasma Talon - Supercharge", 18.0, 2, 3, 8, -3, 2, {"rapid-fire": 1, "hazardous": true})}})
	var melee := [{"id": "master-crafted-power-weapon", "profiles": {"standard": _weapon("Master-crafted Power Weapon", 0.0, 6, 2, 6, -2, 2, {})}}] if role == "Ravenwing Champion" else [{"id": "corvus-hammers", "profiles": {"standard": _weapon("Corvus Hammers", 0.0, 4, 3, 5, -2, 1, {"devastating-wounds": true})}}]
	return {"role": role, "ranged": ranged, "melee": melee}

static func ravenwing_command_weapons(role: String, grenade_launcher: bool = false) -> Dictionary:
	var loadout := ravenwing_command_model_loadout(role, grenade_launcher)
	return {"ranged": loadout.ranged, "melee": loadout.melee}

static func nephilim_jetfighter_weapons(lascannons: bool = false) -> Array[Dictionary]:
	var data := profile("nephilim-jetfighter")
	if data.is_empty(): return []
	var result: Array[Dictionary] = [data.ranged[0].duplicate(true), data.ranged[1].duplicate(true)]
	result.append(data.additional_weapon_profiles.ranged[0].duplicate(true) if lascannons else data.ranged[2].duplicate(true))
	return result

static func stormhawk_interceptor_weapons(icarus_stormcannon: bool = false, skyhammer_replacement: String = "skyhammer-missile-launcher") -> Array[Dictionary]:
	var data := profile("stormhawk-interceptor")
	if data.is_empty(): return []
	var ranged: Array[Dictionary] = []
	for weapon: Dictionary in data.get("ranged", []): ranged.append(weapon.duplicate(true))
	var additional: Array = data.get("additional_weapon_profiles", {}).get("ranged", [])
	for index in range(ranged.size()):
		if str(ranged[index].get("id", "")) == "las-talon" and icarus_stormcannon:
			for option: Dictionary in additional:
				if str(option.get("id", "")) == "icarus-stormcannon": ranged[index] = option.duplicate(true)
		if str(ranged[index].get("id", "")) == "skyhammer-missile-launcher" and skyhammer_replacement != "skyhammer-missile-launcher":
			for option: Dictionary in additional:
				if str(option.get("id", "")) == skyhammer_replacement: ranged[index] = option.duplicate(true)
	return ranged

static func stormtalon_gunship_weapons(skyhammer_replacement: String = "skyhammer-missile-launcher") -> Array[Dictionary]:
	var data := profile("stormtalon-gunship")
	if data.is_empty(): return []
	var ranged: Array[Dictionary] = []
	for weapon: Dictionary in data.get("ranged", []): ranged.append(weapon.duplicate(true))
	if skyhammer_replacement == "skyhammer-missile-launcher": return ranged
	for replacement: Dictionary in data.get("additional_weapon_profiles", {}).get("ranged", []):
		if str(replacement.get("id", "")) == skyhammer_replacement:
			for index in range(ranged.size()):
				if str(ranged[index].get("id", "")) == "skyhammer-missile-launcher": ranged[index] = replacement.duplicate(true)
			return ranged
	return []

static func cerberus_weapons(optional_weapon: String = "none", optional_pair: String = "none") -> Dictionary:
	if optional_weapon not in ["none", "heavy-bolter", "heavy-flamer", "multi-melta", "storm-bolter"]: return {}
	if optional_pair not in ["none", "two-heavy-bolters", "two-lascannons"]: return {}
	var data := profile("cerberus")
	if data.is_empty(): return {}
	var ranged: Array[Dictionary] = []
	for weapon: Dictionary in data.get("ranged", []): ranged.append(weapon.duplicate(true))
	var additional: Array = data.get("additional_weapon_profiles", {}).get("ranged", [])
	if optional_weapon != "none":
		for weapon: Dictionary in additional:
			if str(weapon.get("id", "")) == optional_weapon: ranged.append(weapon.duplicate(true))
	if optional_pair != "none":
		var pair_id := "heavy-bolter" if optional_pair == "two-heavy-bolters" else "lascannon"
		for weapon: Dictionary in additional:
			if str(weapon.get("id", "")) == pair_id:
				ranged.append(weapon.duplicate(true))
				ranged.append(weapon.duplicate(true))
	if ranged.size() != 1 + int(optional_weapon != "none") + 2 * int(optional_pair != "none"): return {}
	return {"ranged": ranged, "melee": data.get("melee", []).duplicate(true)}

static func dreadnought_weapons(primary: String = "assault-cannon", melee_package: String = "dreadnought-fist", secondary: String = "none") -> Dictionary:
	if primary not in ["assault-cannon", "heavy-plasma-cannon", "multi-melta", "twin-lascannon"]: return {}
	if melee_package not in ["dreadnought-fist", "crushing-feet"]: return {}
	if secondary not in ["none", "heavy-flamer"]: return {}
	if melee_package == "crushing-feet" and secondary != "none": return {}
	var data := profile("dreadnought")
	if data.is_empty(): return {}
	var ranged: Array[Dictionary] = []
	var melee: Array[Dictionary] = []
	for weapon: Dictionary in data.ranged:
		if str(weapon.get("id", "")) == primary: ranged.append(weapon.duplicate(true))
	if primary != "assault-cannon":
		for weapon: Dictionary in data.additional_weapon_profiles.ranged:
			if str(weapon.get("id", "")) == primary: ranged.append(weapon.duplicate(true))
	if melee_package == "dreadnought-fist":
		melee.append(data.melee[0].duplicate(true))
		var secondary_id := "storm-bolter" if secondary == "none" else "heavy-flamer"
		for weapon: Dictionary in data.additional_weapon_profiles.ranged:
			if str(weapon.get("id", "")) == secondary_id: ranged.append(weapon.duplicate(true))
	else:
		for weapon: Dictionary in data.additional_weapon_profiles.ranged:
			if str(weapon.get("id", "")) == "missile-launcher": ranged.append(weapon.duplicate(true))
		for weapon: Dictionary in data.additional_weapon_profiles.melee:
			if str(weapon.get("id", "")) == "crushing-feet": melee.append(weapon.duplicate(true))
	if ranged.size() != 2 or melee.size() != 1: return {}
	return {"ranged": ranged, "melee": melee}

static func venerable_dreadnought_legends_weapons(primary: String = "assault-cannon", package: String = "fist-and-storm-bolter") -> Dictionary:
	if primary not in ["assault-cannon", "dreadnought-inferno-cannon", "heavy-plasma-cannon", "multi-melta", "twin-autocannon", "twin-heavy-bolter", "twin-heavy-flamer", "twin-lascannon"]: return {}
	if package not in ["fist-and-storm-bolter", "heavy-flamer-and-fist", "missile-launcher", "twin-autocannon"]: return {}
	var data := profile("venerable-dreadnought-legends")
	if data.is_empty(): return {}
	var ranged: Array[Dictionary] = []
	var melee: Array[Dictionary] = [data.melee[0].duplicate(true)]
	if primary == "assault-cannon":
		for weapon: Dictionary in data.ranged:
			if str(weapon.get("id", "")) == primary: ranged.append(weapon.duplicate(true))
	else:
		for weapon: Dictionary in data.additional_weapon_profiles.ranged:
			if str(weapon.get("id", "")) == primary: ranged.append(weapon.duplicate(true))
	match package:
		"fist-and-storm-bolter":
			ranged.append(data.ranged[1].duplicate(true))
			melee.append(data.melee[1].duplicate(true))
		"heavy-flamer-and-fist":
			for weapon: Dictionary in data.additional_weapon_profiles.ranged:
				if str(weapon.get("id", "")) == "heavy-flamer": ranged.append(weapon.duplicate(true))
			melee.append(data.melee[1].duplicate(true))
		"missile-launcher", "twin-autocannon":
			var replacement_id := str(package)
			for weapon: Dictionary in data.additional_weapon_profiles.ranged:
				if str(weapon.get("id", "")) == replacement_id: ranged.append(weapon.duplicate(true))
	if ranged.size() != 2 or melee.size() != (1 if package in ["missile-launcher", "twin-autocannon"] else 2): return {}
	return {"ranged": ranged, "melee": melee, "primary": primary, "package": package}

static func typhon_weapons(sponsons: String = "none", hull_weapon: String = "none") -> Dictionary:
	if sponsons not in ["none", "two-heavy-bolters", "two-lascannons"]: return {}
	if hull_weapon not in ["none", "heavy-bolter", "heavy-flamer", "multi-melta", "storm-bolter"]: return {}
	var data := profile("typhon")
	if data.is_empty(): return {}
	var ranged: Array[Dictionary] = []
	for weapon: Dictionary in data.get("ranged", []): ranged.append(weapon.duplicate(true))
	var additional: Array = data.get("additional_weapon_profiles", {}).get("ranged", [])
	if hull_weapon != "none":
		for weapon: Dictionary in additional:
			if str(weapon.get("id", "")) == hull_weapon: ranged.append(weapon.duplicate(true))
	if sponsons != "none":
		var sponson_id := "heavy-bolter" if sponsons == "two-heavy-bolters" else "lascannon"
		for weapon: Dictionary in additional:
			if str(weapon.get("id", "")) == sponson_id:
				ranged.append(weapon.duplicate(true))
				ranged.append(weapon.duplicate(true))
	if ranged.size() != 1 + int(hull_weapon != "none") + 2 * int(sponsons != "none"): return {}
	return {"ranged": ranged, "melee": data.get("melee", []).duplicate(true)}

static func falchion_weapons(optional_weapon: String = "none", main_armament: String = "quad-lascannons", twin_bolter_replacement: String = "twin-heavy-bolter") -> Dictionary:
	if optional_weapon not in ["none", "heavy-bolter", "heavy-flamer", "multi-melta", "storm-bolter"]: return {}
	if main_armament not in ["quad-lascannons", "laser-destroyers"]: return {}
	if twin_bolter_replacement not in ["twin-heavy-bolter", "twin-heavy-flamer"]: return {}
	var data := profile("falchion")
	if data.is_empty(): return {}
	var ranged: Array[Dictionary] = []
	var additional: Array = data.get("additional_weapon_profiles", {}).get("ranged", [])
	for weapon: Dictionary in data.get("ranged", []):
		if str(weapon.get("id", "")).begins_with("quad-lascannon"): continue
		if str(weapon.get("id", "")) == "twin-heavy-bolter": continue
		ranged.append(weapon.duplicate(true))
	var main_id := "quad-lascannon" if main_armament == "quad-lascannons" else "laser-destroyer"
	for index in range(2):
		var main: Dictionary = {}
		for weapon: Dictionary in additional:
			if str(weapon.get("id", "")) == main_id: main = weapon.duplicate(true)
		if main.is_empty(): return {}
		main.id = "%s%s" % [main_id, "" if index == 0 else "-2"]
		ranged.append(main)
	for weapon: Dictionary in additional:
		if str(weapon.get("id", "")) == twin_bolter_replacement:
			ranged.append(weapon.duplicate(true))
		if optional_weapon != "none" and str(weapon.get("id", "")) == optional_weapon:
			ranged.append(weapon.duplicate(true))
	if ranged.size() != 4 + int(optional_weapon != "none"): return {}
	return {"ranged": ranged, "melee": data.get("melee", []).duplicate(true), "optional_weapon": optional_weapon, "main_armament": main_armament, "twin_bolter_replacement": twin_bolter_replacement}

static func _gladiator_reaper_cannon() -> Dictionary:
	var cannon := _weapon("Twin Heavy Onslaught Gatling Cannon", 24.0, 12, 3, 6, -1, 1, {"twin-linked": true, "sustained-hits": 2, "devastating-wounds": true})
	cannon.target_restricted_traits = {"sustained-hits": ["MONSTER", "VEHICLE"], "devastating-wounds": ["MONSTER", "VEHICLE"]}
	return cannon

static func _land_speeder_onslaught() -> Dictionary:
	var cannon := _weapon("Onslaught Gatling Cannon", 24.0, 8, 3, 5, -1, 1, {"devastating-wounds": true})
	cannon.target_restricted_traits = {"devastating-wounds": ["MONSTER", "VEHICLE"]}
	return cannon
