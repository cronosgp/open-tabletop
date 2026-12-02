extends RefCounted
const ReferenceData = preload("res://scripts/edition_11/reference_data.gd")
## Datasheet profiles live in data/edition_11/necron_core_reference_profiles.json (M1-C).
## Re-export with tools/export_reference_data.gd after a new local snapshot, then
## run tests/test_reference_data_schema.py.
const PROFILE_TABLE_PATH := "res://data/edition_11/necron_core_reference_profiles.json"
static var _profile_cache: Dictionary = {}
## Small, source-bounded Necron runtime catalog. Raw exports remain under .tools/.
const RemainingProfiles = preload("res://scripts/edition_11/current_reference_necron_remaining_profiles.gd")
const ID := "necrons-e11-fixed-reference-2026-10-31-v2"
const SNAPSHOT_ID := "20261031T053336Z"
const EXPORT_UPDATED_AT := "2026-10-30T22:19:16+03:00"
const SOURCE_BOOK_ID := "000000029"
const SOURCE_BOOK_VERSION := "1.2"
const SOURCE_DATASHEET_ID := "000000534"
const SOURCE_URL := "https://wahapedia.ru/wh40k11ed/factions/necrons/Necron-Warriors"
const PARENT_MANIFEST_SHA256 := "e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef"
const SLICE_MANIFEST_SHA256 := "651601ce1262894f1fb5f20429daab8e88e0eab6fd8260b5b40041dc9dfbaae4"
const SLICE_CATALOG_SHA256 := "cee4e1ebfb73eda7c9596be33c4fed12fc421ed15f02932e11a948758078283f"
const SOURCE_FILE_SHA256 := {
	"Factions.csv": "d5038518059e5deeafa8d74e814a51598929a45c2864d3056c92c8629e7d4608",
	"Source.csv": "1b9d28d0d8c8c47746088e5f778afe1b4eb39a7e3ac35a7a8d4cce3a276ad9a9",
	"Datasheets.csv": "39ce33b9f3031ca127f6e94a5d1039bafa01c93f843008623b54731f397afb9c",
	"Datasheets_abilities.csv": "49b054afc2f9977b9c8168ee446b016bd097b047adbd7ec35d23df5f054d7fe6",
	"Datasheets_keywords.csv": "bdb2431dd3a24d34ec91e1aa1e7ddae9da3565faa18a56abcd8ead5247b4e341",
	"Datasheets_models.csv": "9cb303097f003f2eaa3bfc7cba8d3d7579b0364a35a139bafa5c0705bbd68d03",
	"Datasheets_options.csv": "642b8b74e57ac45aa5a383f46afd1cbd0a7e873a19dbee5a624cfbf6043e3853",
	"Datasheets_wargear.csv": "565b48410062728c942c709d0e61408660f18914b652fed6c77172d801f84d7d",
	"Datasheets_unit_composition.csv": "c17b923ce78ac0f2a78d04efc06ad89c3394d854de9c4d00173e91fcef8d8e8f",
	"Datasheets_models_cost.csv": "2114a9c824060fa66abef42b66ad70e43b98afb38e2cef221a2fb550ca213b8e",
	"Datasheets_leader.csv": "ba3d15232183fa402d4fbd6feadd491f245236abccee52dbcaca9e216c04a9b6",
	"Datasheets_stratagems.csv": "cc9929a1a551dc1c608e84ea481285ece82296b9227815edb89404fcc2152cc7",
	"Datasheets_enhancements.csv": "97cd4bf6aac2064a7555dd04a067095e106ff263d57bf13b9d8e79fbe903158f",
	"Datasheets_detachment_abilities.csv": "c0011f8310f137969e0943059638587efb1b1821d78717340c831c05c80f87dc"
}

## Local source identity inventory. Presence here records cataloging only; a sheet is
## usable only when profile() returns a complete record and its admission checks pass.
## Source sheet inventory lives in JSON (M1-C static-data separation).
## Re-export with tools/export_reference_data.gd after a new local snapshot,
## then run tests/test_reference_data_schema.py.
const SOURCE_SHEETS_PATH := "res://data/edition_11/necron_source_sheets.json"
static var SOURCE_SHEETS: Dictionary = _load_source_sheets()

static func _load_source_sheets() -> Dictionary:
	var file := FileAccess.open(SOURCE_SHEETS_PATH, FileAccess.READ)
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
	var table: Variant = document.get("sheets", {})
	if not table is Dictionary:
		return {}
	return ReferenceData.normalize(table)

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
	return RemainingProfiles.profile(source)

static func catalog() -> Dictionary:
	if _profile_cache.is_empty():
		_profile_cache = _load_profiles()
	var result: Dictionary = _profile_cache.duplicate(true)
	result.merge(RemainingProfiles.catalog(), false)
	return result

static func digest() -> String:
	return var_to_str({"id": ID, "snapshot_id": SNAPSHOT_ID, "parent_manifest_sha256": PARENT_MANIFEST_SHA256,
		"slice_manifest_sha256": SLICE_MANIFEST_SHA256, "source_sheets": SOURCE_SHEETS, "profiles": catalog()}).sha256_text()
