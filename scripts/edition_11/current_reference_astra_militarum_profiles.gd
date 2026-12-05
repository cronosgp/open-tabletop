extends RefCounted
const ReferenceData = preload("res://scripts/edition_11/reference_data.gd")
## Datasheet profiles live in data/edition_11/astra_militarum_reference_profiles.json (M3).
const PROFILE_TABLE_PATH := "res://data/edition_11/astra_militarum_reference_profiles.json"
static var _profile_cache: Dictionary = {}

const SNAPSHOT_ID := "20261031T053336Z"
const EXPORT_UPDATED_AT := "2026-10-30T22:19:16+03:00"
const SOURCE_POLICY := "wahapedia-e11-definitive-2026-10-18"
const PARENT_MANIFEST_SHA256 := "e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef"
const SLICE_MANIFEST_SHA256 := "bb6b32d31294470b039efc60c800e723f88a51913bc8467e58c9fed1d9056cec"
const SLICE_CATALOG_SHA256 := "3a374f456bb2699cf3c45214e64c56422702134992c4844ee2a4ac517ccff722"
const SOURCE_BOOK_ID := "000000016"
const SOURCE_BOOK_NAME := "Astra Militarum"
const SOURCE_BOOK_TYPE := "App"
const SOURCE_BOOK_VERSION := "1.2"
const SOURCE_BOOK_ERRATA_DATE := "26.08.2026 0:00:00"
const SOURCE_FILE_SHA256 := {
	"Factions": "f063f0abad8b1f7d39fdff8516a717054313bf420497686f18ec15e369aa5846",
	"Source": "63be306e1db985a72020d278b51a690b4d6be94e015aa4da9dd3cdd62b5ea3ff",
	"Datasheets": "0576fff61ba217bf39efe36227de5d3a659cd0df2155c2a89d8ef0bd1a4299e5",
	"Datasheets_abilities": "57121796791f415614d87d9e2cd4de92306deaa535e41aeb2af65a67c5eddb6b",
	"Datasheets_keywords": "fb48b3eff263664453dc9de64bc5e2cc7911e084f9825ebb532f56cd15ce9cfe",
	"Datasheets_models": "436f1599891d3ac2eafa6bfe55b7371d80c0f00eabfc3b55f9d02d064959580f",
	"Datasheets_options": "9e504830498ebb3de8f458c795608a9edfe6f9a4769b2cede9d02cba63401b1f",
	"Datasheets_wargear": "94dc27e09ca7ebb2391f73ca7c6eeb81f7c93a1733a6d181f55cea8910b1b913",
	"Datasheets_unit_composition": "378bfe6e552725f2844eb6090b091f2856dc86e87d52a81f19d4954da34e4fc5",
	"Datasheets_models_cost": "ca5ead17c3e249cbf8a9fce690dd0bfdd01b73ad535f4f29ce91f3ff4225b8fc",
	"Datasheets_stratagems": "c16244fbb1178a05e1277542fb20f82f77b51f1b7154249561f54e07e8e3abae",
	"Datasheets_enhancements": "35fcb5550c29b7e9ecc39ff8fff3facccc2a6357cd61d571fd8017f0326a49cc",
	"Datasheets_detachment_abilities": "a785f5b468a4a67034dcfa85ecd3f4d330bfc8e7507d70173950868fbc41ca03",
	"Datasheets_leader": "b3a314b279378e59f33ab5bb631470902413227bb4aae35a65a758519d3718a0",
	"Stratagems": "eed30eadab88ade0905a7b04073f96d53902e6ee2478589813b52d3121866440",
	"Abilities": "011dbfb3ee654ec5828e8b3fa91b0f77adf884cb1ff17a66c0251e52bb3be20a",
	"Enhancements": "54c9dfea695c9ba54e52bd376c75d5523c42df800bb609f6f21ffab7d17d18ac",
	"Enhancements_wargear": "3465cfebb46f621f7800fb35fdb107fd81ac24e8ab6f251558fdd6d697ae6e1a",
	"Detachment_abilities": "8209ec67bd3d8c78112ddc3d113c76c368f3bcafbc5168fdfda78aa18b4d5541",
	"Detachments": "5a808c72fcb45f68d3d220e784908a40763e54a2852bd101ffea4f2f676d23f6",
	"Detachments_chapter_dp": "714f5f72254c42bbcd5a45e0c9aecec1a7eb69bca018f1efb7d0d2e2c0de0e07",
	"Last_update": "a5aade6952965f3d43829353ed61936fd159dfb4058b329b171e439d081c33b0",
}

const SOURCE_SHEETS := {
	"leman-russ-commander": {"id": "000000680", "name": "Leman Russ Commander"},
	"cadian-heavy-weapons-squad": {"id": "000000686", "name": "Cadian Heavy Weapons Squad"},
	"scout-sentinels": {"id": "000000690", "name": "Scout Sentinels"},
	"armoured-sentinels": {"id": "000000691", "name": "Armoured Sentinels"},
	"chimera": {"id": "000000692", "name": "Chimera"},
	"taurox": {"id": "000000693", "name": "Taurox"},
	"hellhound": {"id": "000000694", "name": "Hellhound"},
	"basilisk": {"id": "000000695", "name": "Basilisk"},
	"hydra": {"id": "000000696", "name": "Hydra"},
	"wyvern": {"id": "000000697", "name": "Wyvern"},
	"manticore": {"id": "000000698", "name": "Manticore"},
	"deathstrike": {"id": "000000699", "name": "Deathstrike"},
	"leman-russ-battle-tank": {"id": "000000700", "name": "Leman Russ Battle Tank"},
	"leman-russ-demolisher": {"id": "000000701", "name": "Leman Russ Demolisher"},
	"baneblade": {"id": "000000702", "name": "Baneblade"},
	"banehammer": {"id": "000000703", "name": "Banehammer"},
	"banesword": {"id": "000000704", "name": "Banesword"},
	"doomhammer": {"id": "000000705", "name": "Doomhammer"},
	"hellhammer": {"id": "000000706", "name": "Hellhammer"},
	"shadowsword": {"id": "000000707", "name": "Shadowsword"},
	"stormlord": {"id": "000000708", "name": "Stormlord"},
	"stormsword": {"id": "000000709", "name": "Stormsword"},
	"commissar": {"id": "000000716", "name": "Commissar"},
	"militarum-tempestus-command-squad": {"id": "000000719", "name": "Militarum Tempestus Command Squad"},
	"taurox-prime": {"id": "000000721", "name": "Taurox Prime"},
	"ogryn-squad": {"id": "000000722", "name": "Ogryn Squad"},
	"bullgryn-squad": {"id": "000000723", "name": "Bullgryn Squad"},
	"ratlings": {"id": "000000724", "name": "Ratlings"},
	"nork-deddog": {"id": "000000725", "name": "Nork Deddog"},
	"valkyrie": {"id": "000000727", "name": "Valkyrie"},
	"primaris-psyker": {"id": "000000889", "name": "Primaris Psyker"},
	"astra-militarum-ministorum-priest": {"id": "000001394", "name": "Ministorum Priest"},
	"astra-militarum-tech-priest-enginseer": {"id": "000001396", "name": "Tech-Priest Enginseer"},
	"ogryn-bodyguard": {"id": "000001398", "name": "Ogryn Bodyguard"},
	"sly-marbo": {"id": "000001406", "name": "Sly Marbo"},
	"gaunts-ghosts": {"id": "000002485", "name": "Gaunt’s Ghosts"},
	"lord-solar-leontus": {"id": "000002605", "name": "Lord Solar Leontus"},
	"ursula-creed": {"id": "000002606", "name": "Ursula Creed"},
	"cadian-castellan": {"id": "000002607", "name": "Cadian Castellan"},
	"cadian-command-squad": {"id": "000002609", "name": "Cadian Command Squad"},
	"cadian-shock-troops": {"id": "000002612", "name": "Cadian Shock Troops"},
	"catachan-jungle-fighters": {"id": "000002614", "name": "Catachan Jungle Fighters"},
	"kasrkin": {"id": "000002615", "name": "Kasrkin"},
	"attilan-rough-riders": {"id": "000002616", "name": "Attilan Rough Riders"},
	"rogal-dorn-battle-tank": {"id": "000002617", "name": "Rogal Dorn Battle Tank"},
	"aegis-defence-line": {"id": "000002619", "name": "Aegis Defence Line"},
	"leman-russ-eradicator": {"id": "000002741", "name": "Leman Russ Eradicator"},
	"leman-russ-executioner": {"id": "000002742", "name": "Leman Russ Executioner"},
	"leman-russ-exterminator": {"id": "000002743", "name": "Leman Russ Exterminator"},
	"leman-russ-punisher": {"id": "000002744", "name": "Leman Russ Punisher"},
	"leman-russ-vanquisher": {"id": "000002745", "name": "Leman Russ Vanquisher"},
	"tempestus-scions": {"id": "000002746", "name": "Tempestus Scions"},
	"tempestus-aquilons": {"id": "000003834", "name": "Tempestus Aquilons"},
	"krieg-command-squad": {"id": "000003889", "name": "Krieg Command Squad"},
	"lord-marshal-dreir": {"id": "000003890", "name": "Lord Marshal Dreir"},
	"catachan-command-squad": {"id": "000003891", "name": "Catachan Command Squad"},
	"rogal-dorn-commander": {"id": "000003892", "name": "Rogal Dorn Commander"},
	"krieg-combat-engineers": {"id": "000003893", "name": "Krieg Combat Engineers"},
	"catachan-heavy-weapons-squad": {"id": "000003894", "name": "Catachan Heavy Weapons Squad"},
	"krieg-heavy-weapons-squad": {"id": "000003895", "name": "Krieg Heavy Weapons Squad"},
	"artillery-team": {"id": "000003896", "name": "Artillery Team"},
	"field-ordnance-battery": {"id": "000003897", "name": "Field Ordnance Battery"},
	"death-riders": {"id": "000003898", "name": "Death Riders"},
	"commissar-yarrick": {"id": "000004216", "name": "Commissar Yarrick"},
	"commissar-graves": {"id": "000004217", "name": "Commissar Graves"},
	"commissar-graves-on-foot": {"id": "000004218", "name": "Commissar Graves on Foot"},
	"hippogriff-afv": {"id": "000004219", "name": "Hippogriff AFV"},
	"centaur-rsv": {"id": "000004220", "name": "Centaur RSV"},
	"cadian-recon-squad": {"id": "000004224", "name": "Cadian Recon Squad"},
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
