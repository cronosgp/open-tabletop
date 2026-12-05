extends RefCounted
const ReferenceData = preload("res://scripts/edition_11/reference_data.gd")
## Datasheet profiles live in data/edition_11/death_guard_reference_profiles.json (M3).
const PROFILE_TABLE_PATH := "res://data/edition_11/death_guard_reference_profiles.json"
static var _profile_cache: Dictionary = {}

const SNAPSHOT_ID := "20261031T053336Z"
const EXPORT_UPDATED_AT := "2026-10-30T22:19:16+03:00"
const SOURCE_POLICY := "wahapedia-e11-definitive-2026-10-18"
const PARENT_MANIFEST_SHA256 := "e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef"
const SLICE_MANIFEST_SHA256 := "4119cff126c3d93eba5f8a31f23ed70d8f3251fd710067f39c26a21881233918"
const SLICE_CATALOG_SHA256 := "8fa23f1967ea8305586aa045ba0b9ba6c428ca587d99171267009f8ca99b6c67"
const SOURCE_BOOK_ID := "000000014"
const SOURCE_BOOK_NAME := "Death Guard"
const SOURCE_BOOK_TYPE := "App"
const SOURCE_BOOK_VERSION := "1.2"
const SOURCE_BOOK_ERRATA_DATE := "26.08.2026 0:00:00"
const SOURCE_FILE_SHA256 := {
	"Factions": "0f987b3d8001ac531a8d9e2c39713276c33c5c6d45cc888baa863969e0bded17",
	"Source": "d763b0bf5927853dc8a728a8fc61249c1a615a7045f8130f86caa54fb2ee60ca",
	"Datasheets": "63357476947a0ef409b415b612dc8ebd313e511a69c06e56533a3b602a5825ec",
	"Datasheets_abilities": "24009217332f10f1b2765e32712f65e15b60e48ce7dcaf58907c59b44ebc444c",
	"Datasheets_keywords": "563c0d8f2c0b27bf07e8983048553c34f1afe1abfac902b7a177e3b36fac1f8f",
	"Datasheets_models": "90a747ac4b89b8294ac1c5d77e6dbde2f289b608e926b261d9a9166e849a0655",
	"Datasheets_options": "25d201bd70c3982c083906504170df3eac686bd2bf782ceba37fe4a96b10bdcb",
	"Datasheets_wargear": "0dc017ab336e99e9ea2f12eeeea10a2346ebe0cf55bb0dd562fd75581800cee4",
	"Datasheets_unit_composition": "d3d54bdb2ae8c0a9e2a16c5cd6107e6c90b644b3e46c4f089a0d58f393f400e7",
	"Datasheets_models_cost": "ecbfc08485294723943311472095451c3aea8bb5dbc65159f54fcc390e283c10",
	"Datasheets_stratagems": "c81ba1b107215e49e8cded7c89d4d051f533aab1e43541aab84089fbc2b73fbe",
	"Datasheets_enhancements": "91da768eec46909a1cb0c7366a0a1b608a5cd1218c4b4a1a45afd4a3b193ade0",
	"Datasheets_detachment_abilities": "5a401d057749064575d00ac2cd1b1cd043087ab3a1bdcdc57e427c89f00866f4",
	"Datasheets_leader": "3cd0ab208f6c286987c8552b1383a499cf66f174772e8d7f6f97e4e05856447a",
	"Stratagems": "330452e96f4e943eb1124f90364f0a27e42856f7621b70c569c65987045de5dc",
	"Abilities": "9d22117b22b39ef449d1b9646b28bb0c5a05b45626fb3f1de33d1ac69f46762a",
	"Enhancements": "1fa3415bf64044b02c0b2661c21ad3a5434afa75224d036334eeffc4ccdc09ef",
	"Enhancements_wargear": "3465cfebb46f621f7800fb35fdb107fd81ac24e8ab6f251558fdd6d697ae6e1a",
	"Detachment_abilities": "ab35e4c2f74a9673fbbb4e46fa514d7b609ef80ed674aaa8d84130bbdebcd708",
	"Detachments": "4ce5a02b41bed4ec346817b9fa2c3e4b7c25b5b8a74f541123202c68acb910bd",
	"Detachments_chapter_dp": "714f5f72254c42bbcd5a45e0c9aecec1a7eb69bca018f1efb7d0d2e2c0de0e07",
	"Last_update": "a5aade6952965f3d43829353ed61936fd159dfb4058b329b171e439d081c33b0",
}

const SOURCE_SHEETS := {
	"plague-marines": {"id": "000001044", "name": "Plague Marines"},
	"death-guard-helbrute": {"id": "000001046", "name": "Helbrute"},
	"death-guard-chaos-rhino": {"id": "000001047", "name": "Chaos Rhino"},
	"death-guard-chaos-spawn": {"id": "000001048", "name": "Chaos Spawn"},
	"death-guard-chaos-land-raider": {"id": "000001049", "name": "Chaos Land Raider"},
	"death-guard-chaos-predator-annihilator": {"id": "000001050", "name": "Chaos Predator Annihilator"},
	"daemon-prince-of-nurgle": {"id": "000001052", "name": "Daemon Prince of Nurgle"},
	"typhus": {"id": "000001053", "name": "Typhus"},
	"lord-of-contagion": {"id": "000001054", "name": "Lord of Contagion"},
	"malignant-plaguecaster": {"id": "000001055", "name": "Malignant Plaguecaster"},
	"poxwalkers": {"id": "000001056", "name": "Poxwalkers"},
	"foetid-bloat-drone": {"id": "000001057", "name": "Foetid Bloat-drone"},
	"noxious-blightbringer": {"id": "000001058", "name": "Noxious Blightbringer"},
	"foul-blightspawn": {"id": "000001367", "name": "Foul Blightspawn"},
	"biologus-putrifier": {"id": "000001368", "name": "Biologus Putrifier"},
	"plague-surgeon": {"id": "000001369", "name": "Plague Surgeon"},
	"tallyman": {"id": "000001370", "name": "Tallyman"},
	"deathshroud-terminators": {"id": "000001371", "name": "Deathshroud Terminators"},
	"blightlord-terminators": {"id": "000001372", "name": "Blightlord Terminators"},
	"myphitic-blight-hauler": {"id": "000001374", "name": "Myphitic Blight-hauler"},
	"plagueburst-crawler": {"id": "000001376", "name": "Plagueburst Crawler"},
	"mortarion": {"id": "000001377", "name": "Mortarion"},
	"lord-of-virulence": {"id": "000002460", "name": "Lord of Virulence"},
	"death-guard-chaos-predator-destructor": {"id": "000002461", "name": "Chaos Predator Destructor"},
	"miasmic-malignifier": {"id": "000002462", "name": "Miasmic Malignifier"},
	"daemon-prince-of-nurgle-with-wings": {"id": "000002749", "name": "Daemon Prince of Nurgle with Wings"},
	"icon-bearer": {"id": "000002750", "name": "Icon Bearer"},
	"lord-of-poxes": {"id": "000004109", "name": "Lord of Poxes"},
	"foetid-bloat-drone-with-heavy-blight-launcher": {"id": "000004110", "name": "Foetid Bloat-drone with Heavy Blight Launcher"},
	"death-guard-rotigus": {"id": "000004111", "name": "Rotigus"},
	"death-guard-great-unclean-one": {"id": "000004112", "name": "Great Unclean One"},
	"death-guard-plaguebearers": {"id": "000004113", "name": "Plaguebearers"},
	"death-guard-plague-drones": {"id": "000004114", "name": "Plague Drones"},
	"death-guard-beasts-of-nurgle": {"id": "000004115", "name": "Beasts of Nurgle"},
	"death-guard-nurglings": {"id": "000004116", "name": "Nurglings"},
	"death-guard-defiler": {"id": "000004209", "name": "Defiler"},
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
