extends RefCounted
const ReferenceData = preload("res://scripts/edition_11/reference_data.gd")
## Datasheet profiles live in data/edition_11/drukhari_reference_profiles.json (M1-C).
## Re-export with tools/export_reference_data.gd after a new local snapshot, then
## run tests/test_reference_data_schema.py.
const PROFILE_TABLE_PATH := "res://data/edition_11/drukhari_reference_profiles.json"
static var _profile_cache: Dictionary = {}
## Consolidated Drukhari current App v1.2 profiles sourced strictly from the verified
## local Wahapedia 11e export slice (book 000000031, snapshot 20261031T053336Z).

const SNAPSHOT_ID := "20261031T053336Z"
const EXPORT_UPDATED_AT := "2026-10-30T22:19:16+03:00"
const SOURCE_POLICY := "wahapedia-e11-definitive-2026-10-18"
const PARENT_MANIFEST_SHA256 := "e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef"
const SLICE_MANIFEST_SHA256 := "38f8abf4e699d3e8be1eb13446b36d1810ce9ab8ce179781e22380cc98878236"
const SLICE_CATALOG_SHA256 := "05a8915131ca39b09491223d0580aac018e333a5bbd85513652a5cec4a8309af"
const SOURCE_BOOK_ID := "000000031"
const SOURCE_BOOK_NAME := "Drukhari"
const SOURCE_BOOK_VERSION := "1.2"
const SOURCE_FILE_SHA256 := {
	"Factions": "fedea514bfba4ec48ea8017872e5db84cdc3cdc45f205f911b77f357ebc1f016",
	"Source": "0527a92a1fca1a1c0f416d0a0a4813d5615ea3e1b4abf9ce3e26d4d036d8bc06",
	"Datasheets": "92db99e3168670ef1ccf4835955bb32fd03af6382a653ad855634a43163dbf5f",
	"Datasheets_abilities": "83482fe8ce243b752e0aaafbec6928fd0daf3412498fe45269305817491e6bf6",
	"Datasheets_keywords": "b1c30729c1d1f2ac3528c447bdb9810b2cec4cabc4d0025bc0f633c9512fab5b",
	"Datasheets_models": "24ef140e0a5fc1a480df818e561bf3fbaba2a32596344238d7c2a79ff69a8968",
	"Datasheets_options": "26dcd8a94a2e1eb598d76bba5236d61e6cc9c056c8810fb78b11a01812db9c82",
	"Datasheets_wargear": "f7b992166446a4f95e0a3892428f4e17af13f98f3e14d2cfe18b775239d523b9",
	"Datasheets_unit_composition": "24fb231dce578d387ab482f84d6eb80964dee10031787eb443689782f4bd9c88",
	"Datasheets_models_cost": "7033094567f153324c452b9917ce6b5e393017e7cefeeefb4517c02ce8a377cb",
	"Datasheets_stratagems": "f10911fca7e82baab0c0b3d913a67d4c742d4bc6096e5d28c27bf53779b72f0e",
	"Datasheets_enhancements": "a2e8321994adcd119b5136e19eb8de3fa0b9ab553f0f9a40ed7c3c906bb34249",
	"Datasheets_detachment_abilities": "83988bc86183921f8a1288b6ea26439f7c4e4b83ce1e77358132e1aed0106c54",
	"Datasheets_leader": "90ef09572d654697a9927bbfcfb7cea7ca093ccd781ef8d74dd1189775ee5ff5",
	"Stratagems": "1642a4fec48757859a30fe2aeae9f936004c7fc43f88ed14073b1fb13e354c7a",
	"Abilities": "a1d87c311a764e44fec0d976fafbaf76663ad735bf916a5a24a4471723e0c80a",
	"Enhancements": "86105a5d7a254a6bc8f4c0b8b08f952c9c49e1524e28345001b994caeb50da77",
	"Enhancements_wargear": "3465cfebb46f621f7800fb35fdb107fd81ac24e8ab6f251558fdd6d697ae6e1a",
	"Detachment_abilities": "98602683375afff28232078606552a5a263afb45b9f8cbc165f5e8ee3b43140b",
	"Detachments": "77903a688ae991c7df7bd6abcb105d0a803827af9c3259709e19a4e39ef012b1",
	"Detachments_chapter_dp": "714f5f72254c42bbcd5a45e0c9aecec1a7eb69bca018f1efb7d0d2e2c0de0e07",
	"Last_update": "a5aade6952965f3d43829353ed61936fd159dfb4058b329b171e439d081c33b0"
}

## Standard Drukhari Datasheets (book 000000031, 23/23); Warhammer Legends sheet
## Urien Rakarth (000000642, source 000000384) remains uncosted and excluded.
const SOURCE_SHEETS := {
	"archon": "000000634",
	"succubus": "000000639",
	"lelith-hesperax": "000000640",
	"haemonculus": "000000641",
	"drazhar": "000000643",
	"kabalite-warriors": "000000644",
	"wyches": "000000646",
	"incubi": "000000648",
	"mandrakes": "000000649",
	"wracks": "000000650",
	"raider": "000000656",
	"venom": "000000657",
	"reavers": "000000658",
	"hellions": "000000659",
	"razorwing-jetfighter": "000000660",
	"voidraven-bomber": "000000661",
	"scourges-with-heavy-weapons": "000000662",
	"talos": "000000663",
	"cronos": "000000664",
	"ravager": "000000665",
	"lady-malys": "000004155",
	"hand-of-the-archon": "000004156",
	"scourges-with-shardcarbines": "000004157"
}

static func catalog() -> Dictionary:
	if _profile_cache.is_empty():
		_profile_cache = _load_profiles()
	var result: Dictionary = _profile_cache.duplicate(true)
	return result

static func digest() -> String:
	return SLICE_MANIFEST_SHA256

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
