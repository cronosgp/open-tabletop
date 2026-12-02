extends RefCounted
const ReferenceData = preload("res://scripts/edition_11/reference_data.gd")
## Datasheet profiles live in data/edition_11/emperors_children_reference_profiles.json (M1-C).
## Re-export with tools/export_reference_data.gd after a new local snapshot, then
## run tests/test_reference_data_schema.py.
const PROFILE_TABLE_PATH := "res://data/edition_11/emperors_children_reference_profiles.json"
static var _profile_cache: Dictionary = {}

const SNAPSHOT_ID := "20261031T053336Z"
const EXPORT_UPDATED_AT := "2026-10-30T22:19:16+03:00"
const SOURCE_POLICY := "wahapedia-e11-definitive-2026-10-18"
const PARENT_MANIFEST_SHA256 := "e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef"
const SLICE_MANIFEST_SHA256 := "2c13759cbbf08eecc6970e0b4d97c23328828d163bf82243869e9049fd663c98"
const SLICE_CATALOG_SHA256 := "ed76873e6e04ca54244d8e4057b485cccf8e542058fcef488c89f4831715a29d"
const SOURCE_BOOK_ID := "000000280"
const SOURCE_BOOK_NAME := "Emperor's Children"
const SOURCE_BOOK_VERSION := "1.2"
const SOURCE_FILE_SHA256 := {
	"Factions": "a572751e7050889d3222f91e62c336879017ccdefd10f77ef2a6bddfd1668b2c",
	"Source": "314bc93a2a51a3c5bf61ee5287f02e46923cf9b1ecb3bf5783bf918cb2ecb9e7",
	"Datasheets": "4889f460b90b142a79f35f1d32191b2e9fd53b60a113c1a82f16596019e81111",
	"Datasheets_abilities": "a383b3a232eedaf00f883cd7703ebae1b19890a31034f0131a1dddb343c3773f",
	"Datasheets_keywords": "dc1c9b866e55a60a22b2de182aba7dfce04f4b7e9689df53d1ab761d17708220",
	"Datasheets_models": "3f7118d460bc78be861d278d49157566fee2024ceb12f018660afdbae024c29e",
	"Datasheets_options": "6a8cf746f54d4602479acbc963e11b12213b08ba2fe27de48ce9acf4591abb90",
	"Datasheets_wargear": "61ddb9b97f2f677abef5b9c0e696a51b8b0fad7820c92599ebcebb9d89661560",
	"Datasheets_unit_composition": "c3369bd24e5a2138864bc6ea47c9db997156a5edfbd7b3e9047e356886f7743f",
	"Datasheets_models_cost": "c68c5be81b474c64b86738201348c5456a9154ed0d38d9f6ba2f8b3aefb23354",
	"Datasheets_stratagems": "cc6bf8a3d78c4a38c82e2c433e4470c6e54b6396d8c42c85f8985a541a0ebd91",
	"Datasheets_enhancements": "7573bb98a6b68cacab1d035620ea4283eaab6e37437496d17f48ca5b8c3dd407",
	"Datasheets_detachment_abilities": "164b6fc795a66d4df74f01f6b65eebbcc2b8d6aaa019febe588e2aa6e895b6e3",
	"Datasheets_leader": "137378981dbfe145cd57981a6eb1174f4f604333f58a7e243451a6f0dacc2477",
	"Stratagems": "b04811036431fa90e29dcc89f9fd95e38312ee979bf1349a0cf92a15ba9f8c08",
	"Abilities": "0796c14ffb95d49d55fb92618360bbed921f27a67c76bc3f52b0b5ff9ef98ab2",
	"Enhancements": "6d4e72d7fcbf98c3b194e55088554847a758788f00221165d8d37e7ddbb9dd0f",
	"Enhancements_wargear": "3465cfebb46f621f7800fb35fdb107fd81ac24e8ab6f251558fdd6d697ae6e1a",
	"Detachment_abilities": "5be27f696dbf9d88baf6771f625991670430f87728fdee1fb7795eb875fb577b",
	"Detachments": "4773637b94c925f696b7131bb803ae15031705eeafc934148394c43f7dfc1761",
	"Detachments_chapter_dp": "714f5f72254c42bbcd5a45e0c9aecec1a7eb69bca018f1efb7d0d2e2c0de0e07",
	"Last_update": "a5aade6952965f3d43829353ed61936fd159dfb4058b329b171e439d081c33b0",
}

const SOURCE_SHEETS := {
	"fulgrim": {"id": "000004077", "name": "Fulgrim"},
	"lord-exultant": {"id": "000004078", "name": "Lord Exultant"},
	"tormentors": {"id": "000004079", "name": "Tormentors"},
	"infractors": {"id": "000004080", "name": "Infractors"},
	"chaos-terminators": {"id": "000004081", "name": "Chaos Terminators"},
	"chaos-land-raider": {"id": "000004082", "name": "Chaos Land Raider"},
	"lucius-the-eternal": {"id": "000004083", "name": "Lucius the Eternal"},
	"lord-kakophonist": {"id": "000004084", "name": "Lord Kakophonist"},
	"sorcerer": {"id": "000004085", "name": "Sorcerer"},
	"daemon-prince-of-slaanesh": {"id": "000004086", "name": "Daemon Prince of Slaanesh"},
	"daemon-prince-of-slaanesh-with-wings": {"id": "000004087", "name": "Daemon Prince of Slaanesh with Wings"},
	"noise-marines": {"id": "000004088", "name": "Noise Marines"},
	"flawless-blades": {"id": "000004089", "name": "Flawless Blades"},
	"chaos-spawn": {"id": "000004090", "name": "Chaos Spawn"},
	"maulerfiend": {"id": "000004091", "name": "Maulerfiend"},
	"heldrake": {"id": "000004092", "name": "Heldrake"},
	"chaos-rhino": {"id": "000004093", "name": "Chaos Rhino"},
	"shalaxi-helbane": {"id": "000004094", "name": "Shalaxi Helbane"},
	"daemonettes": {"id": "000004095", "name": "Daemonettes"},
	"fiends": {"id": "000004096", "name": "Fiends"},
	"keeper-of-secrets": {"id": "000004097", "name": "Keeper of Secrets"},
	"seekers": {"id": "000004098", "name": "Seekers"},
	"defiler": {"id": "000004208", "name": "Defiler"},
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
