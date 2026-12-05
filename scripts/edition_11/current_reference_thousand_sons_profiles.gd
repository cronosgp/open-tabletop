extends RefCounted
const ReferenceData = preload("res://scripts/edition_11/reference_data.gd")
## Datasheet profiles live in data/edition_11/thousand_sons_reference_profiles.json (M3).
const PROFILE_TABLE_PATH := "res://data/edition_11/thousand_sons_reference_profiles.json"
static var _profile_cache: Dictionary = {}

const SNAPSHOT_ID := "20261031T053336Z"
const EXPORT_UPDATED_AT := "2026-10-30T22:19:16+03:00"
const SOURCE_POLICY := "wahapedia-e11-definitive-2026-10-18"
const PARENT_MANIFEST_SHA256 := "e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef"
const SLICE_MANIFEST_SHA256 := "c44486940d4480703b0d91203a2eea38bdddee1af7a12fc05d729c2a58cac5c5"
const SLICE_CATALOG_SHA256 := "0944c6103556229d2f7e64766fa677af7a06d30b362f6b60454f1a1f81f13542"
const SOURCE_BOOK_ID := "000000027"
const SOURCE_BOOK_NAME := "Thousand Sons"
const SOURCE_BOOK_TYPE := "App"
const SOURCE_BOOK_VERSION := "1.2"
const SOURCE_BOOK_ERRATA_DATE := "26.08.2026 0:00:00"
const SOURCE_FILE_SHA256 := {
	"Factions": "463e1f9599a2b7ae9a02bffd1a6a35773c50e7c8e6ede7935ca3712bf7b618de",
	"Source": "d6a0ac6407562ea10e28ceba72a63895528ad90d34e256f77e266d93e13ca205",
	"Datasheets": "ffce62197832707362af72fa723f02e645114dd5efdeb81e9e93d0e0e11e8543",
	"Datasheets_abilities": "e8a1f83f68b9b6cc3e34a6863b3dbc484ae26e5890181213b3a67ba380b74300",
	"Datasheets_keywords": "941f4fb8d639375400fdc7af04714c9d44243e226354281cfc7b48829bfa1e7b",
	"Datasheets_models": "cdf9979d4bdc8eaac7d7ecbacf463205ddd749b246bc7b19055ba71965a369d0",
	"Datasheets_options": "28637ad75e5e000c328fd742610d247fdfbec7143901c868f3e0e25ecc1022c6",
	"Datasheets_wargear": "f85b3d910337f6a959d19bcc7aa249412ff79b74b229894ed336588f5bba14b2",
	"Datasheets_unit_composition": "6a445949344b5e676239f193f9cbf05011eae4390a8375f3e645e48b6714595c",
	"Datasheets_models_cost": "eed7924d18a812e67c232a748569abed09d3852451687c9f80aeac0952dcc56a",
	"Datasheets_stratagems": "6c0581174d51cdd61664621aebe4da902de99ef55236837d02b5f6c8d6775dc8",
	"Datasheets_enhancements": "4ca84d68409ae7234f31586a9febc385afc6ba12d72edc365c90ea39aabdd477",
	"Datasheets_detachment_abilities": "2536a617df49bf448dfb5b946c2b25292ccf6e4926bae4cd6b8df5ce27e8a0a3",
	"Datasheets_leader": "18872bd2186c7737bead5044a80e329a02079b953a1f838e1d08fede81dbb389",
	"Stratagems": "79212f34586904bb1d0053c28c695a0f03a9296852ac15125275d7759d6525f3",
	"Abilities": "2ddbec75d99265da60458b573525bb7df274ad6c4fc0efaceedd40de7f80e073",
	"Enhancements": "1ae58ab480aff9dec3403d694b5c467a3a9206c34300e8efdea6cde49ed9ade0",
	"Enhancements_wargear": "3465cfebb46f621f7800fb35fdb107fd81ac24e8ab6f251558fdd6d697ae6e1a",
	"Detachment_abilities": "4fcf4282e72702b72e9073ded0e3367b27273e4232b88d8dda5af8f28540e81b",
	"Detachments": "10666455bf60f66d62a740cb68a3bfbacf2da2b276b83d19d06930b934bae764",
	"Detachments_chapter_dp": "714f5f72254c42bbcd5a45e0c9aecec1a7eb69bca018f1efb7d0d2e2c0de0e07",
	"Last_update": "a5aade6952965f3d43829353ed61936fd159dfb4058b329b171e439d081c33b0",
}

const SOURCE_SHEETS := {
	"thousand-sons-sorcerer": {"id": "000001016", "name": "Sorcerer"},
	"sorcerer-in-terminator-armour": {"id": "000001017", "name": "Sorcerer In Terminator Armour"},
	"rubric-marines": {"id": "000001020", "name": "Rubric Marines"},
	"thousand-sons-helbrute": {"id": "000001021", "name": "Helbrute"},
	"thousand-sons-chaos-rhino": {"id": "000001022", "name": "Chaos Rhino"},
	"thousand-sons-chaos-spawn": {"id": "000001023", "name": "Chaos Spawn"},
	"thousand-sons-heldrake": {"id": "000001024", "name": "Heldrake"},
	"thousand-sons-chaos-land-raider": {"id": "000001025", "name": "Chaos Land Raider"},
	"thousand-sons-chaos-predator-destructor": {"id": "000001026", "name": "Chaos Predator Destructor"},
	"chaos-vindicator": {"id": "000001027", "name": "Chaos Vindicator"},
	"thousand-sons-forgefiend": {"id": "000001028", "name": "Forgefiend"},
	"thousand-sons-maulerfiend": {"id": "000001029", "name": "Maulerfiend"},
	"thousand-sons-defiler": {"id": "000001030", "name": "Defiler"},
	"magnus-the-red": {"id": "000001031", "name": "Magnus The Red"},
	"ahriman": {"id": "000001032", "name": "Ahriman"},
	"exalted-sorcerer": {"id": "000001033", "name": "Exalted Sorcerer"},
	"tzaangors": {"id": "000001034", "name": "Tzaangors"},
	"scarab-occult-terminators": {"id": "000001035", "name": "Scarab Occult Terminators"},
	"daemon-prince-of-tzeentch": {"id": "000001036", "name": "Daemon Prince of Tzeentch"},
	"tzaangor-shaman": {"id": "000001472", "name": "Tzaangor Shaman"},
	"tzaangor-enlightened": {"id": "000001474", "name": "Tzaangor Enlightened"},
	"mutalith-vortex-beast": {"id": "000001476", "name": "Mutalith Vortex Beast"},
	"infernal-master": {"id": "000002500", "name": "Infernal Master"},
	"thousand-sons-chaos-predator-annihilator": {"id": "000002501", "name": "Chaos Predator Annihilator"},
	"exalted-sorcerer-on-disc-of-tzeentch": {"id": "000002755", "name": "Exalted Sorcerer on Disc of Tzeentch"},
	"daemon-prince-of-tzeentch-with-wings": {"id": "000004120", "name": "Daemon Prince of Tzeentch with Wings"},
	"sekhetar-robots": {"id": "000004121", "name": "Sekhetar Robots"},
	"tzaangor-enlightened-with-fatecaster-greatbows": {"id": "000004122", "name": "Tzaangor Enlightened with Fatecaster Greatbows"},
	"thousand-sons-kairos-fateweaver": {"id": "000004123", "name": "Kairos Fateweaver"},
	"thousand-sons-lord-of-change": {"id": "000004124", "name": "Lord of Change"},
	"thousand-sons-flamers": {"id": "000004125", "name": "Flamers"},
	"thousand-sons-screamers": {"id": "000004126", "name": "Screamers"},
	"thousand-sons-pink-horrors": {"id": "000004127", "name": "Pink Horrors"},
	"thousand-sons-blue-horrors": {"id": "000004128", "name": "Blue Horrors"},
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
