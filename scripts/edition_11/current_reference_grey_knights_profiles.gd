extends RefCounted
const ReferenceData = preload("res://scripts/edition_11/reference_data.gd")
## Datasheet profiles live in data/edition_11/grey_knights_reference_profiles.json (M1-C).
## Re-export with tools/export_reference_data.gd after a new local snapshot, then
## run tests/test_reference_data_schema.py.
const PROFILE_TABLE_PATH := "res://data/edition_11/grey_knights_reference_profiles.json"
static var _profile_cache: Dictionary = {}

const SNAPSHOT_ID := "20261031T053336Z"
const EXPORT_UPDATED_AT := "2026-10-30T22:19:16+03:00"
const SOURCE_POLICY := "wahapedia-e11-definitive-2026-10-18"
const PARENT_MANIFEST_SHA256 := "e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef"
const SLICE_MANIFEST_SHA256 := "442b1a0753bf76fbdb2dcd8edad30431249bb9234024f473c8ce5f7998467fca"
const SLICE_CATALOG_SHA256 := "b15fd9663dfbd92edb589955e64723e218eac53c6237e4d6c115642b555c91fa"
const SOURCE_BOOK_ID := "000000013"
const SOURCE_BOOK_NAME := "Grey Knights"
const SOURCE_BOOK_VERSION := "1.1"
const SOURCE_FILE_SHA256 := {
	"Factions": "f75c6b0b07428d6d100aa7bfc3fde2fc7f13372cdceea126c4b76ac178ea9e55",
	"Source": "98f7705db1a8cbded7598cc08a1b8df2940ac617ed6df1ff8efde5f6330cadf9",
	"Datasheets": "02e95fe45a80762bbd79018934d6b49b803874c1a39c728695f99aad0ba03420",
	"Datasheets_abilities": "98c030a178c5197cd14730c0cb80914c08e573691d47ce985dcdb0d441760abb",
	"Datasheets_keywords": "2ee0ba2244a122903b41557f9ec5b9e163b5bd5f47f90286ea3a1c386cf4f0f4",
	"Datasheets_models": "674c6535e250c64dc11e0602bbdf0e2bf857bc0632da2bf5108db6c6de8bea74",
	"Datasheets_options": "5688fb9f77aee4646166f3e34aaf60c58cfdb35cf934293e54d422a28c577797",
	"Datasheets_wargear": "80acbfe9c97709bcc0e70d123f36c75e78e64f1761bc9a699f59a9c6d1ad1eff",
	"Datasheets_unit_composition": "25963867328073d559def13da710add023b62dd3b1c7c61769098bc4e1c8f2ff",
	"Datasheets_models_cost": "6240ca42a8d9718050141f51a344d6c278df2e94355407e361e914ce40242019",
	"Datasheets_stratagems": "17bd5c1a9d477534ee73665823bd5eba22b41823c9bf27b42286089f0fb0788c",
	"Datasheets_enhancements": "e4b79892dbe593691b07a2e220d58b0c80747d9da9c37ed3e56522ddb52bcfaa",
	"Datasheets_detachment_abilities": "8fdf37bd3fc806eb8528444e9dacfae1760cc84ec344d5f033299fb47f07b684",
	"Datasheets_leader": "88988db1ebaa9adbd392c9a1c748541015b939c3719a5f83d8a1c21bdfc0ac88",
	"Stratagems": "e19dfa193ded6099c0a17837facb3f4c3c33b7b1824279932e93c810ac80af5d",
	"Abilities": "27b8a4cdd8b8fa4ed9a9a7b66a4f3968257b8a721da4c9a1b0fea2bb93616a3a",
	"Enhancements": "0fe732e340b89d4743900351f141fe36246359cfa638d0c83336eba94fbedf52",
	"Enhancements_wargear": "3465cfebb46f621f7800fb35fdb107fd81ac24e8ab6f251558fdd6d697ae6e1a",
	"Detachment_abilities": "0fd361951033199c30944f1716587ff0c1ac187dcdeb7321592054c30670320b",
	"Detachments": "504ceb5052227e05285d717a29883506c2e1425e94bacd6f76ef6b7623c6e53e",
	"Detachments_chapter_dp": "714f5f72254c42bbcd5a45e0c9aecec1a7eb69bca018f1efb7d0d2e2c0de0e07",
	"Last_update": "a5aade6952965f3d43829353ed61936fd159dfb4058b329b171e439d081c33b0",
}

const SOURCE_SHEETS := {
	"grand-master-voldus": {"id": "000000374", "name": "Grand Master Voldus"},
	"grand-master": {"id": "000000375", "name": "Grand Master"},
	"brother-captain": {"id": "000000376", "name": "Brother-captain"},
	"brotherhood-champion": {"id": "000000379", "name": "Brotherhood Champion"},
	"castellan-crowe": {"id": "000000380", "name": "Castellan Crowe"},
	"strike-squad": {"id": "000000381", "name": "Strike Squad"},
	"brotherhood-terminator-squad": {"id": "000000382", "name": "Brotherhood Terminator Squad"},
	"purifier-squad": {"id": "000000383", "name": "Purifier Squad"},
	"paladin-squad": {"id": "000000384", "name": "Paladin Squad"},
	"interceptor-squad": {"id": "000000387", "name": "Interceptor Squad"},
	"purgation-squad": {"id": "000000388", "name": "Purgation Squad"},
	"nemesis-dreadknight": {"id": "000000389", "name": "Nemesis Dreadknight"},
	"grey-knights-land-raider": {"id": "000000391", "name": "Land Raider"},
	"grey-knights-land-raider-crusader": {"id": "000000392", "name": "Land Raider Crusader"},
	"grey-knights-land-raider-redeemer": {"id": "000000393", "name": "Land Raider Redeemer"},
	"grey-knights-razorback": {"id": "000000395", "name": "Razorback"},
	"grey-knights-rhino": {"id": "000000396", "name": "Rhino"},
	"stormraven-gunship": {"id": "000000398", "name": "Stormraven Gunship"},
	"brotherhood-techmarine": {"id": "000000399", "name": "Brotherhood Techmarine"},
	"grey-knights-venerable-dreadnought": {"id": "000000400", "name": "Venerable Dreadnought"},
	"grand-master-in-nemesis-dreadknight": {"id": "000001360", "name": "Grand Master In Nemesis Dreadknight"},
	"brotherhood-librarian": {"id": "000001361", "name": "Brotherhood Librarian"},
	"brotherhood-chaplain": {"id": "000001362", "name": "Brotherhood Chaplain"},
	"grey-knights-stormhawk-interceptor": {"id": "000001363", "name": "Stormhawk Interceptor"},
	"grey-knights-stormtalon-gunship": {"id": "000001364", "name": "Stormtalon Gunship"},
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
