extends RefCounted
const ReferenceData = preload("res://scripts/edition_11/reference_data.gd")
## Datasheet profiles live in data/edition_11/imperial_knights_reference_profiles.json (M1-C).
## Re-export with tools/export_reference_data.gd after a new local snapshot, then
## run tests/test_reference_data_schema.py.
const PROFILE_TABLE_PATH := "res://data/edition_11/imperial_knights_reference_profiles.json"
const COMPANION_TABLE_PATH := "res://data/edition_11/imperial_knights_companion_profiles.json"
static var _profile_cache: Dictionary = {}
static var _companion_cache: Dictionary = {}
## Source-bounded Imperial Knights App v1.2 runtime catalog (12 muster datasheets + Sir Hekhtur companion).
## Raw exports remain under .tools/.
const ID := "imperial-knights-e11-fixed-reference-2026-10-31-v1"
const SNAPSHOT_ID := "20261031T053336Z"
const EXPORT_UPDATED_AT := "2026-10-30T22:19:16+03:00"
const SOURCE_BOOK_ID := "000000034"
const SOURCE_BOOK_VERSION := "1.2"
const PARENT_MANIFEST_SHA256 := "e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef"
const SLICE_MANIFEST_SHA256 := "681cdc20389686dd3e59920e494580ae9bf61a2c21ca74832a5a42db87dbbc4c"
const SLICE_CATALOG_SHA256 := "12dfb6e3088a494784deb553d8fca238dbc4bb33543af56aedbca9cbbaf2957c"
const SOURCE_FILE_SHA256 := {
	"Factions.csv": "865884223034f24e8affa27b096b852cee49113f5c106b092c792bccfa2938ee",
	"Source.csv": "b89de8be475984b79fd4ad58810bac7ad47651aefa5bb40c8ff1ae96402010d4",
	"Datasheets.csv": "81e27202965aa68118b47193aa3279313135054e158203e6f3e953832867d590",
	"Datasheets_abilities.csv": "c5db75c45e3710858dff83510af742d79bcb324a22e8128082476f1a2ea8a118",
	"Datasheets_keywords.csv": "1294a397c32f79ad3b658e4c4223b56f7a55ea17680032a6ca7e246144b43d83",
	"Datasheets_models.csv": "7e7b966d7ca6547e328d903a717fc07f7dfb30000d9cd207dcf66f5abe46284f",
	"Datasheets_options.csv": "6d9676b3691423994ab7338aa6739d663802f96cd38a6a4c8f2806524a98d445",
	"Datasheets_wargear.csv": "265e329873ffc680bff638c4d1133cfec5a627a138d59cd00ffc9ad46fca9b3d",
	"Datasheets_unit_composition.csv": "61d40a5a76b9a8889347fc1284a757af16f55d9eff03e7550100aa53a35c3ada",
	"Datasheets_models_cost.csv": "055a209267522133bf5b2d508aed2cba387eef88b97ed69b9e6bf22f65d50af8",
	"Datasheets_stratagems.csv": "bdc77f3eaafe6a64ae07d83e79d22709203e8fcf2cd8996da79dbc34ae9c4d3d",
	"Datasheets_enhancements.csv": "00fedc62c62e7ecfa7809e153c96a3ccfe5386a49376d887c6c05f363a773c52",
	"Datasheets_detachment_abilities.csv": "faa46bd1a92d568dda8a9fe44dbcf385ca3e80ab82f685fd3394c79a95dbae90",
	"Datasheets_leader.csv": "7a547c829682f010c1d3bdda8eed1789ac4d3079c62fd7ad9e6703235fe1b824",
}

const SOURCE_SHEETS := {
	"knight-paladin": {"id": "000000855", "name": "Knight Paladin"},
	"knight-errant": {"id": "000000856", "name": "Knight Errant"},
	"knight-warden": {"id": "000000857", "name": "Knight Warden"},
	"knight-gallant": {"id": "000000858", "name": "Knight Gallant"},
	"knight-crusader": {"id": "000000859", "name": "Knight Crusader"},
	"armiger-helverin": {"id": "000001481", "name": "Armiger Helverin"},
	"armiger-warglaive": {"id": "000001482", "name": "Armiger Warglaive"},
	"knight-preceptor": {"id": "000001483", "name": "Knight Preceptor"},
	"canis-rex": {"id": "000001484", "name": "Canis Rex"},
	"knight-castellan": {"id": "000001485", "name": "Knight Castellan"},
	"knight-valiant": {"id": "000001486", "name": "Knight Valiant"},
	"knight-defender": {"id": "000004149", "name": "Knight Defender"},
}

const COMPANION_SHEETS := {
	"sir-hekhtur": {"id": "000002770", "name": "Sir Hekhtur"},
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

static func _load_companions() -> Dictionary:
	var file := FileAccess.open(COMPANION_TABLE_PATH, FileAccess.READ)
	if file == null:
		return {}
	var document: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not document is Dictionary:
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
	if _companion_cache.is_empty():
		_companion_cache = _load_companions()
	if _companion_cache.has(source):
		return _companion_cache[source].duplicate(true)
	return {}

static func catalog() -> Dictionary:
	if _profile_cache.is_empty():
		_profile_cache = _load_profiles()
	var result: Dictionary = _profile_cache.duplicate(true)
	return result

static func digest() -> String:
	return var_to_str({"id": ID, "snapshot_id": SNAPSHOT_ID, "parent_manifest_sha256": PARENT_MANIFEST_SHA256, "slice_manifest_sha256": SLICE_MANIFEST_SHA256, "source_sheets": SOURCE_SHEETS, "companion_sheets": COMPANION_SHEETS, "profiles": catalog()}).sha256_text()


static func _weapon(label: String, range_inches: float, attacks: Variant, skill: Variant, strength: int, ap: int, damage: Variant, keywords: Dictionary) -> Dictionary:
	return {"name": label, "range_inches": range_inches, "attacks": attacks, "skill": skill, "strength": strength, "ap": ap, "damage": damage, "keywords": keywords}


static func _titanic_feet() -> Dictionary:
	return {"id": "titanic-feet", "profiles": {"standard": _weapon("Titanic feet", 0.0, 4, 4, 8, -1, 2, {})}}
