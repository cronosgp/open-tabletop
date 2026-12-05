extends RefCounted
const ReferenceData = preload("res://scripts/edition_11/reference_data.gd")
## Datasheet profiles live in data/edition_11/adeptus_mechanicus_reference_profiles.json (M3).
const PROFILE_TABLE_PATH := "res://data/edition_11/adeptus_mechanicus_reference_profiles.json"
static var _profile_cache: Dictionary = {}

const SNAPSHOT_ID := "20261031T053336Z"
const EXPORT_UPDATED_AT := "2026-10-30T22:19:16+03:00"
const SOURCE_POLICY := "wahapedia-e11-definitive-2026-10-18"
const PARENT_MANIFEST_SHA256 := "e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef"
const SLICE_MANIFEST_SHA256 := "f5ff13a7816b38aeefa5b2511838ce4ac0c72bf67e283dd391cc75afe4eb2ea9"
const SLICE_CATALOG_SHA256 := "8af408be05db991932dc30b37fb73a3298d7b8da01e279adf7384229d0cc6d4d"
const SOURCE_BOOK_ID := "000000015"
const SOURCE_BOOK_NAME := "Adeptus Mechanicus"
const SOURCE_BOOK_TYPE := "Faction Pack"
const SOURCE_BOOK_VERSION := "1.4"
const SOURCE_BOOK_ERRATA_DATE := "14.10.2026 0:00:00"
const SOURCE_FILE_SHA256 := {
	"Factions": "bf434c1529fe75884dcb812a6ea1d82c2d7e9c615faf2fda541713d28fbfe347",
	"Source": "ef507d970d488676d320d7f213275d5052ed66b94ad554d2d75f81e06d5d1b6d",
	"Datasheets": "ff74d11b6703a75d8a0a6a7afd7e65b67d885019fac20fef3b2fc9717f5dd57d",
	"Datasheets_abilities": "aeade0c157f69a45ab25325a230624a4f74bd70ed0cb9e60895df45db438619b",
	"Datasheets_keywords": "35aeddd92f1cb981a8c4b97597a9c34890966aa72999af9da21ddbf69eb78851",
	"Datasheets_models": "089d5d904ccf9653cc38d786569530976ab5ad971f2049d2e09966f0f3407baf",
	"Datasheets_options": "5370aa34a3575256fae85191ca34b5d374f149c3b5cb83d4088e35519ee46be5",
	"Datasheets_wargear": "60d3213d3bf83c8f96b49d74818bd420d5a399705cc4a894628febcfe6335bfe",
	"Datasheets_unit_composition": "a367c8aa80ab8dea2277f408515e4a7dc35a2b443899650cfca979bb619ab3fd",
	"Datasheets_models_cost": "9579ce6a8f20c802f825c738f0cdacdda9c220479db2d71bcd407ea0d6692388",
	"Datasheets_stratagems": "e9c8119255f42db885b9e250aca46a7de87c8744411af25ac646d56a74994208",
	"Datasheets_enhancements": "2766743d65343c0c0da5e150a7730dfaf24eb2447e571b7f062b496809447822",
	"Datasheets_detachment_abilities": "495659d811f933e4a283e1e630707c7e63d4042adec72967488ed85677f13a24",
	"Datasheets_leader": "1578f9b41328b4ebd0453f2d4951f58578c330173c9b14db21285d838a188d95",
	"Stratagems": "171f8e92f23b8ce9ebbeeabfad830dc797f521623599ba7589d915f5fc55ee8a",
	"Abilities": "bd354b4426ef4682bf2a6d55dedf1836729368e31d96b8044a7056280c571ff8",
	"Enhancements": "aacb98cae249e8e68f4d40f28c953bcbb7b363462a86ed40a3f51d4e24ceda6a",
	"Enhancements_wargear": "60d8f27ac271d1ea1af347d0e483623673fdd6352c0ce82b2839959d16aefa72",
	"Detachment_abilities": "3a968713338215e7c9df7ca5983ce37cb0ac9e2f585c94cee73e476e8b4a2409",
	"Detachments": "6777e219dd3b78071d94517d8e81e10f8aa58a15519dcbace5bb7431950564f4",
	"Detachments_chapter_dp": "714f5f72254c42bbcd5a45e0c9aecec1a7eb69bca018f1efb7d0d2e2c0de0e07",
	"Last_update": "a5aade6952965f3d43829353ed61936fd159dfb4058b329b171e439d081c33b0",
}

const SOURCE_SHEETS := {
	"belisarius-cawl": {"id": "000000838", "name": "Belisarius Cawl"},
	"tech-priest-dominus": {"id": "000000839", "name": "Tech-priest Dominus"},
	"tech-priest-enginseer": {"id": "000000840", "name": "Tech-priest Enginseer"},
	"kataphron-breachers": {"id": "000000841", "name": "Kataphron Breachers"},
	"kataphron-destroyers": {"id": "000000842", "name": "Kataphron Destroyers"},
	"fulgurite-electro-priests": {"id": "000000843", "name": "Fulgurite Electro-priests"},
	"corpuscarii-electro-priests": {"id": "000000844", "name": "Corpuscarii Electro-priests"},
	"kastelan-robots": {"id": "000000845", "name": "Kastelan Robots"},
	"cybernetica-datasmith": {"id": "000000846", "name": "Cybernetica Datasmith"},
	"skitarii-rangers": {"id": "000000848", "name": "Skitarii Rangers"},
	"skitarii-vanguard": {"id": "000000849", "name": "Skitarii Vanguard"},
	"sicarian-infiltrators": {"id": "000000850", "name": "Sicarian Infiltrators"},
	"sicarian-ruststalkers": {"id": "000000851", "name": "Sicarian Ruststalkers"},
	"ironstrider-ballistarii": {"id": "000000852", "name": "Ironstrider Ballistarii"},
	"sydonian-dragoons-with-taser-lances": {"id": "000000853", "name": "Sydonian Dragoons With Taser Lances"},
	"onager-dunecrawler": {"id": "000000854", "name": "Onager Dunecrawler"},
	"tech-priest-manipulus": {"id": "000001580", "name": "Tech-priest Manipulus"},
	"skorpius-dunerider": {"id": "000001650", "name": "Skorpius Dunerider"},
	"skorpius-disintegrator": {"id": "000001651", "name": "Skorpius Disintegrator"},
	"serberys-sulphurhounds": {"id": "000002081", "name": "Serberys Sulphurhounds"},
	"serberys-raiders": {"id": "000002082", "name": "Serberys Raiders"},
	"pteraxii-sterylizors": {"id": "000002083", "name": "Pteraxii Sterylizors"},
	"pteraxii-skystalkers": {"id": "000002084", "name": "Pteraxii Skystalkers"},
	"archaeopter-transvector": {"id": "000002085", "name": "Archaeopter Transvector"},
	"archaeopter-stratoraptor": {"id": "000002086", "name": "Archaeopter Stratoraptor"},
	"archaeopter-fusilave": {"id": "000002087", "name": "Archaeopter Fusilave"},
	"technoarcheologist": {"id": "000002477", "name": "Technoarcheologist"},
	"skitarii-marshal": {"id": "000002478", "name": "Skitarii Marshal"},
	"sydonian-dragoons-with-radium-jezzails": {"id": "000003694", "name": "Sydonian Dragoons With Radium Jezzails"},
	"sydonian-skatros": {"id": "000003695", "name": "Sydonian Skatros"},
	"servitor-battleclade": {"id": "000004119", "name": "Servitor Battleclade"},
	"thulia-ghuld": {"id": "000004210", "name": "Thulia Ghuld"},
	"hastarii-exterminators": {"id": "000004211", "name": "Hastarii Exterminators"},
	"hastarii-fusiliers": {"id": "000004212", "name": "Hastarii Fusiliers"},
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
