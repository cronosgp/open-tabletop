extends RefCounted
const ReferenceData = preload("res://scripts/edition_11/reference_data.gd")
## Datasheet profiles live in data/edition_11/world_eaters_reference_profiles.json (M3).
const PROFILE_TABLE_PATH := "res://data/edition_11/world_eaters_reference_profiles.json"
static var _profile_cache: Dictionary = {}

const SNAPSHOT_ID := "20261031T053336Z"
const EXPORT_UPDATED_AT := "2026-10-30T22:19:16+03:00"
const SOURCE_POLICY := "wahapedia-e11-definitive-2026-10-18"
const PARENT_MANIFEST_SHA256 := "e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef"
const SLICE_MANIFEST_SHA256 := "df63e64b59a70fcbdcfb960ee627ec3ea3b6d1b085d26dd84a9ab27a90889eeb"
const SLICE_CATALOG_SHA256 := "e4bc61ba78b3a5fe06f65130681e67bdc1113162077ab9503669b0c51f95b5c0"
const SOURCE_BOOK_ID := "000000210"
const SOURCE_BOOK_NAME := "World Eaters"
const SOURCE_BOOK_TYPE := "App"
const SOURCE_BOOK_VERSION := "1.2"
const SOURCE_BOOK_ERRATA_DATE := "26.08.2026 0:00:00"
const SOURCE_FILE_SHA256 := {
	"Factions": "46e3a49ef74f665a3506acd41c7d085fb0d4edefc0fad5fd9533bae46475bf26",
	"Source": "00865f946bab2383adbbd3eedbd35c24ee0212b1e8501374206d527bb596eaae",
	"Datasheets": "b3a4f352a7fbf73ef8038a304a276ffc757d405d632dcdf50181b6069dd81dee",
	"Datasheets_abilities": "549ae3d514c6c0fd4b2a69405976f57094e3145153bf3a7824416c3f0cdc343c",
	"Datasheets_keywords": "6da7949433dd7b000e897b0ddf457ce22de80f3908401564d8b1278fa00664ba",
	"Datasheets_models": "08bbca8a6432697319284a33bfa4070663f6bb8688309a561066b03c570ea444",
	"Datasheets_options": "b0d3a92d13cfef8e21d08bed9a3acb29e0f85a75af436522e48875fee7759ec6",
	"Datasheets_wargear": "d9483d042294e607e32ee9441d48c506175b9b094dde7eaf9d44e34ade05c4c1",
	"Datasheets_unit_composition": "f82072954eba980f9aac7ee3aaab612ec032d3f2e626b8dd6b0c2f8f549d5bb8",
	"Datasheets_models_cost": "69796e113025500e8eebe0958db977a8269ddfa52792132095548fc7277aff36",
	"Datasheets_stratagems": "1e5f6b8daa9c28ca3598aaa340c519762cac28af119aefcd8b7d3263d42abea8",
	"Datasheets_enhancements": "b097f9c8689f57263bf98f65d42da5800a48f1dd86d441a67efd1997c3429ba5",
	"Datasheets_detachment_abilities": "4a0aaa765e7bf11d12432639bf377dc2390a6f44ecdff9e7e63bef6c995da904",
	"Datasheets_leader": "bc79f2ed66da1429933840569f72e2b351896e3e88af82785d966d59331cb969",
	"Stratagems": "b458ca8fef1691935ed73b599b028fee1b31af98eb3de85e4f3568201b1c14b5",
	"Abilities": "3da9169230db4ae55b422a5a8816bf11c6cc96270cc4e80d6e841edf8f7d5204",
	"Enhancements": "7ca6ab90d710c037d6496e7fabe35bb8dda9dd032af0d3a8bc64a77dbdbff1f3",
	"Enhancements_wargear": "3465cfebb46f621f7800fb35fdb107fd81ac24e8ab6f251558fdd6d697ae6e1a",
	"Detachment_abilities": "4e8795e3eb23f26b3b5dec0e33d485547f2b873ae27ec893f805716c077e815c",
	"Detachments": "ea0a87203afd5718866e4d7c5954b9ae2ccab3eb7dfc91b2db9947cf0f1c1858",
	"Detachments_chapter_dp": "714f5f72254c42bbcd5a45e0c9aecec1a7eb69bca018f1efb7d0d2e2c0de0e07",
	"Last_update": "a5aade6952965f3d43829353ed61936fd159dfb4058b329b171e439d081c33b0",
}

const SOURCE_SHEETS := {
	"angron": {"id": "000002621", "name": "Angron"},
	"kh-rn-the-betrayer": {"id": "000002622", "name": "Khârn The Betrayer"},
	"lord-invocatus": {"id": "000002623", "name": "Lord Invocatus"},
	"daemon-prince-of-khorne": {"id": "000002624", "name": "Daemon Prince of Khorne"},
	"lord-on-juggernaut": {"id": "000002625", "name": "Lord on Juggernaut"},
	"master-of-executions": {"id": "000002626", "name": "Master of Executions"},
	"khorne-berzerkers": {"id": "000002627", "name": "Khorne Berzerkers"},
	"jakhals": {"id": "000002628", "name": "Jakhals"},
	"world-eaters-chaos-terminators": {"id": "000002629", "name": "Chaos Terminators"},
	"eightbound": {"id": "000002630", "name": "Eightbound"},
	"exalted-eightbound": {"id": "000002631", "name": "Exalted Eightbound"},
	"helbrute": {"id": "000002632", "name": "Helbrute"},
	"world-eaters-chaos-spawn": {"id": "000002633", "name": "Chaos Spawn"},
	"world-eaters-chaos-land-raider": {"id": "000002634", "name": "Chaos Land Raider"},
	"chaos-predator-destructor": {"id": "000002636", "name": "Chaos Predator Destructor"},
	"chaos-predator-annihilator": {"id": "000002637", "name": "Chaos Predator Annihilator"},
	"forgefiend": {"id": "000002638", "name": "Forgefiend"},
	"world-eaters-maulerfiend": {"id": "000002639", "name": "Maulerfiend"},
	"world-eaters-chaos-rhino": {"id": "000002640", "name": "Chaos Rhino"},
	"world-eaters-heldrake": {"id": "000002641", "name": "Heldrake"},
	"khorne-lord-of-skulls": {"id": "000002642", "name": "Khorne Lord of Skulls"},
	"daemon-prince-of-khorne-with-wings": {"id": "000002757", "name": "Daemon Prince of Khorne with Wings"},
	"goremongers": {"id": "000004076", "name": "Goremongers"},
	"slaughterbound": {"id": "000004103", "name": "Slaughterbound"},
	"world-eaters-skarbrand": {"id": "000004104", "name": "Skarbrand"},
	"world-eaters-bloodthirster": {"id": "000004105", "name": "Bloodthirster"},
	"world-eaters-bloodletters": {"id": "000004106", "name": "Bloodletters"},
	"world-eaters-bloodcrushers": {"id": "000004107", "name": "Bloodcrushers"},
	"world-eaters-flesh-hounds": {"id": "000004108", "name": "Flesh Hounds"},
	"world-eaters-defiler": {"id": "000004207", "name": "Defiler"},
}

static func inventory() -> Dictionary:
	return SOURCE_SHEETS.duplicate(true)

static func catalog() -> Dictionary:
	if _profile_cache.is_empty():
		_profile_cache = _load_profiles()
	var result: Dictionary = _profile_cache.duplicate(true)
	return result

static func digest() -> String:
	return var_to_str({
		"book": SOURCE_BOOK_ID, "version": SOURCE_BOOK_VERSION, "snapshot": SNAPSHOT_ID,
		"slice_manifest_sha256": SLICE_MANIFEST_SHA256, "profiles": catalog()
	}).sha256_text()

static func additional_weapon(source: String, kind: String, weapon_id: String) -> Dictionary:
	var rec := profile(source)
	var pool: Dictionary = rec.get("additional_weapon_profiles", {}).get(kind, {})
	if pool.has(weapon_id):
		return pool[weapon_id].duplicate(true)
	for weapon: Dictionary in rec.get(kind, []):
		if str(weapon.get("id", "")) == weapon_id:
			var copy := weapon.duplicate(true)
			copy.erase("count")
			return copy
	return {}

static func _load_profiles() -> Dictionary:
	var file := FileAccess.open(PROFILE_TABLE_PATH, FileAccess.READ)
	if file == null:
		return {}
	var document: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not document is Dictionary:
		return {}
	if str(document.get("reference_id", "")) != SOURCE_BOOK_ID:
		return {}
	if str(document.get("source_export_updated_at", "")) != EXPORT_UPDATED_AT:
		return {}
	if str(document.get("source_snapshot_id", "")) != SNAPSHOT_ID:
		return {}
	var table: Variant = document.get("profiles", {})
	if not table is Dictionary:
		return {}
	return ReferenceData.normalize(table)

static func profile(source: String) -> Dictionary:
	if _profile_cache.is_empty():
		_profile_cache = _load_profiles()
	if _profile_cache.has(source):
		return _profile_cache[source].duplicate(true)
	return {}
