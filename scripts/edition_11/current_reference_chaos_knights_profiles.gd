extends RefCounted
const ReferenceData = preload("res://scripts/edition_11/reference_data.gd")
## Datasheet profiles live in data/edition_11/chaos_knights_reference_profiles.json (M1-C).
## Re-export with tools/export_reference_data.gd after a new local snapshot, then
## run tests/test_reference_data_schema.py.
const PROFILE_TABLE_PATH := "res://data/edition_11/chaos_knights_reference_profiles.json"
static var _profile_cache: Dictionary = {}
## Source-bounded Chaos Knights App v1.2 runtime catalog (11 datasheets). Raw exports remain under .tools/.
const ID := "chaos-knights-e11-fixed-reference-2026-10-31-v1"
const SNAPSHOT_ID := "20261031T053336Z"
const EXPORT_UPDATED_AT := "2026-10-30T22:19:16+03:00"
const SOURCE_BOOK_ID := "000000070"
const SOURCE_BOOK_VERSION := "1.2"
const PARENT_MANIFEST_SHA256 := "e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef"
const SLICE_MANIFEST_SHA256 := "5723b9486fb7252183d9eddce1f1a01c09acf98a6357d29fcb7ce418e491cef2"
const SLICE_CATALOG_SHA256 := "e61d4472d0b378f5621db43e747ae69207d638c9c052b0e61760af4cfbc877fb"
const SOURCE_FILE_SHA256 := {
	"Factions.csv": "fd25f1a1f8a7a1e0e99c9214d9dd599eb7117166d84f40bc7089167410cbb5c2",
	"Source.csv": "60d6aef9110bfbe2b94f0ae483fba4ff0dd21e7c26dbaebababa0c8ebc1f1099",
	"Datasheets.csv": "4fc4d7a03919937bcb629e7631951c0082134d69ce00653a299507dd860bf9a8",
	"Datasheets_abilities.csv": "e776930d98f3354f6f77e4ee98e0b99ef62b5436378493fb8b2eed0416a907e8",
	"Datasheets_keywords.csv": "62b28f331c4d3438014f87bdc3bd0795256e4e9eb5032954bad5341610b4d868",
	"Datasheets_models.csv": "edf92db8d5ce37241164d5b2f27fd870b9d363dd815249df0e42ef525ee8818f",
	"Datasheets_options.csv": "b8813a0f81efaa1a9f7f643d979c0a9a77447bbd39f3f9a30f86d767e65a6675",
	"Datasheets_wargear.csv": "918dc79ce6df3d2a99790ad7c2370f232ba2245cabf801c7efdaed1cffad96f7",
	"Datasheets_unit_composition.csv": "15ef6a069fd710bbe79c843f00eba17f926911906c97d2fc63ed4893a776d305",
	"Datasheets_models_cost.csv": "249f16f0e23916bc3a02ce1de0513a6e7595f0722230340e9994f7f1b883103e",
	"Datasheets_stratagems.csv": "407e87488c09220d5c98e93f32d1db3e759087e060f9ceae449cb3a452eeb378",
	"Datasheets_enhancements.csv": "450b6f528b7c2c4ae6eb8f97564c11986333228da8ba9dc25b7df6db3a3cb00b",
	"Datasheets_detachment_abilities.csv": "6bbd3b7fb50dee8d88249c084f6f27a314c93cbf5a99daa7d4311f5807e3941f6c",
	"Datasheets_leader.csv": "7a547c829682f010c1d3bdda8eed1789ac4d3079c62fd7ad9e6703235fe1b824",
}

const SOURCE_SHEETS := {
	"knight-despoiler": {"id": "000001658", "name": "Knight Despoiler"},
	"knight-tyrant": {"id": "000001659", "name": "Knight Tyrant"},
	"knight-desecrator": {"id": "000001660", "name": "Knight Desecrator"},
	"knight-rampager": {"id": "000001661", "name": "Knight Rampager"},
	"war-dog-executioner": {"id": "000002562", "name": "War Dog Executioner"},
	"war-dog-stalker": {"id": "000002563", "name": "War Dog Stalker"},
	"war-dog-karnivore": {"id": "000002564", "name": "War Dog Karnivore"},
	"war-dog-brigand": {"id": "000002565", "name": "War Dog Brigand"},
	"war-dog-huntsman": {"id": "000002566", "name": "War Dog Huntsman"},
	"knight-abominant": {"id": "000002567", "name": "Knight Abominant"},
	"knight-ruinator": {"id": "000004134", "name": "Knight Ruinator"},
}

static func inventory() -> Dictionary:
	return SOURCE_SHEETS.duplicate(true)

static func _load_profiles() -> Dictionary:
	var file := FileAccess.open(PROFILE_TABLE_PATH, FileAccess.READ)
	if file == null:
		return {}
	var document: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not document is Dictionary:
		return {}
	if str(document.get("reference_id", "")) != ID:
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

static func catalog() -> Dictionary:
	if _profile_cache.is_empty():
		_profile_cache = _load_profiles()
	var result: Dictionary = _profile_cache.duplicate(true)
	return result

static func digest() -> String:
	return var_to_str({"id": ID, "snapshot_id": SNAPSHOT_ID, "parent_manifest_sha256": PARENT_MANIFEST_SHA256, "slice_manifest_sha256": SLICE_MANIFEST_SHA256, "source_sheets": SOURCE_SHEETS, "profiles": catalog()}).sha256_text()
