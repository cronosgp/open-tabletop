extends RefCounted
const ReferenceData = preload("res://scripts/edition_11/reference_data.gd")
## Datasheet profiles live in data/edition_11/tyranids_reference_profiles.json (M3).
const PROFILE_TABLE_PATH := "res://data/edition_11/tyranids_reference_profiles.json"
static var _profile_cache: Dictionary = {}

const SNAPSHOT_ID := "20261031T053336Z"
const EXPORT_UPDATED_AT := "2026-10-30T22:19:16+03:00"
const SOURCE_POLICY := "wahapedia-e11-definitive-2026-10-18"
const PARENT_MANIFEST_SHA256 := "e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef"
const SLICE_MANIFEST_SHA256 := "ad3398d2f31aa1f5469456b01d942bb5bc1055551dc7ca32c0f60c76ca735d72"
const SLICE_CATALOG_SHA256 := "5dfdda25806768e8147a0aeb7811d9b2d05b05cae9d87a0dde0187ad50133290"
const SOURCE_BOOK_ID := "000000020"
const SOURCE_BOOK_NAME := "Tyranids"
const SOURCE_BOOK_TYPE := "Faction Pack"
const SOURCE_BOOK_VERSION := "1.3"
const SOURCE_BOOK_ERRATA_DATE := "14.10.2026 0:00:00"
const SOURCE_FILE_SHA256 := {
	"Factions": "fb10ca975b528206a508fd237f09543058801d78183f17a043c68d45223895b9",
	"Source": "1ab4b1e0bee65df950ff7d72811e2b3f4c37f173ff96d7c1545cd57272dc0928",
	"Datasheets": "99daf34681bde399bbbca6fbd78fe380e7b25a5d921702c1874da1481b40e300",
	"Datasheets_abilities": "2069d3104908193b3fa134fb2873c0174786074f815065ea23449513c7212263",
	"Datasheets_keywords": "91646545280d738ad1f25d3f2f79264a1ca20a9424dd22e7fc2d3ff8f3061cb4",
	"Datasheets_models": "63f5c79996a8f739e35eb69b587cbfa1e5ae9e40c98d26c943e6c6d24aea96cf",
	"Datasheets_options": "1ea956dd891caae22dc17a5fa309ea9ac92e4958774cc23352d990d214a81e24",
	"Datasheets_wargear": "56a8bc29544b40c93eb33a42c9cf64cd43cbf185751209b1e01edbfb472de1e1",
	"Datasheets_unit_composition": "f54108110c8af9fcee6eefce3512601c7dcac01d1d0448b20b9cb7a5a3c1b3c1",
	"Datasheets_models_cost": "c04f213533b78408e7328838220d196e051a36dae4d59a5ce6bb3d2cf3a53890",
	"Datasheets_stratagems": "3a40529a9641dd7dde6e2e5b236eb3b9b5a2ea83a93ff59135380cc663fe1be0",
	"Datasheets_enhancements": "e119aa57ca1768538b8e7257f945804226b08b8eb2ef471c1693ea8f1384e6ac",
	"Datasheets_detachment_abilities": "b462aad27313b7aa5ade0d76bf88ca6db4eea0e777570d9ea37f4189f66afb43",
	"Datasheets_leader": "f48950b81c58651e6ad8ec46ccd451dfb657581a00a3c7b23cec4310cd1da116",
	"Stratagems": "f422dd47cc86ffa01d5ce7e3b659f83d63306a5696c25b1f0c4fa5899a7a0b09",
	"Abilities": "c89aeed9f4df12f8388d4f59e3e06f2ac6eec52435d0fe8fca5e7fa5c23ccd3a",
	"Enhancements": "5fbc9432466294fa5e56ad7d368bd2fec24246d4a80acac55faa939a23d4f1cb",
	"Enhancements_wargear": "3465cfebb46f621f7800fb35fdb107fd81ac24e8ab6f251558fdd6d697ae6e1a",
	"Detachment_abilities": "e1ce64e6603ce08f2f08468d148c3528084a416e7696737d3bb5830ea559e223",
	"Detachments": "00220e16bbe09741a32d1e6a7cc1f59f5e2003742e6d5ec0007b3b740efe72e8",
	"Detachments_chapter_dp": "714f5f72254c42bbcd5a45e0c9aecec1a7eb69bca018f1efb7d0d2e2c0de0e07",
	"Last_update": "a5aade6952965f3d43829353ed61936fd159dfb4058b329b171e439d081c33b0",
}

const SOURCE_SHEETS := {
	"hive-tyrant": {"id": "000000460", "name": "Hive Tyrant"},
	"the-swarmlord": {"id": "000000461", "name": "The Swarmlord"},
	"old-one-eye": {"id": "000000462", "name": "Old One Eye"},
	"broodlord": {"id": "000000463", "name": "Broodlord"},
	"tervigon": {"id": "000000465", "name": "Tervigon"},
	"genestealers": {"id": "000000467", "name": "Genestealers"},
	"termagants": {"id": "000000468", "name": "Termagants"},
	"hormagaunts": {"id": "000000469", "name": "Hormagaunts"},
	"ripper-swarms": {"id": "000000470", "name": "Ripper Swarms"},
	"tyrant-guard": {"id": "000000471", "name": "Tyrant Guard"},
	"hive-guard": {"id": "000000472", "name": "Hive Guard"},
	"lictor": {"id": "000000473", "name": "Lictor"},
	"maleceptor": {"id": "000000474", "name": "Maleceptor"},
	"zoanthropes": {"id": "000000475", "name": "Zoanthropes"},
	"venomthropes": {"id": "000000476", "name": "Venomthropes"},
	"pyrovores": {"id": "000000477", "name": "Pyrovores"},
	"haruspex": {"id": "000000478", "name": "Haruspex"},
	"deathleaper": {"id": "000000479", "name": "Deathleaper"},
	"raveners": {"id": "000000482", "name": "Raveners"},
	"gargoyles": {"id": "000000484", "name": "Gargoyles"},
	"harpy": {"id": "000000485", "name": "Harpy"},
	"hive-crone": {"id": "000000486", "name": "Hive Crone"},
	"mucolid-spores": {"id": "000000487", "name": "Mucolid Spores"},
	"spore-mines": {"id": "000000488", "name": "Spore Mines"},
	"tyrannocyte": {"id": "000000489", "name": "Tyrannocyte"},
	"carnifexes": {"id": "000000490", "name": "Carnifexes"},
	"biovores": {"id": "000000491", "name": "Biovores"},
	"trygon": {"id": "000000493", "name": "Trygon"},
	"mawloc": {"id": "000000494", "name": "Mawloc"},
	"exocrine": {"id": "000000495", "name": "Exocrine"},
	"tyrannofex": {"id": "000000496", "name": "Tyrannofex"},
	"toxicrene": {"id": "000000497", "name": "Toxicrene"},
	"sporocyst": {"id": "000000498", "name": "Sporocyst"},
	"winged-hive-tyrant": {"id": "000002528", "name": "Winged Hive Tyrant"},
	"parasite-of-mortrex": {"id": "000002529", "name": "Parasite Of Mortrex"},
	"barbgaunts": {"id": "000002686", "name": "Barbgaunts"},
	"neurogaunts": {"id": "000002687", "name": "Neurogaunts"},
	"neurotyrant": {"id": "000002688", "name": "Neurotyrant"},
	"psychophage": {"id": "000002689", "name": "Psychophage"},
	"screamer-killer": {"id": "000002690", "name": "Screamer-killer"},
	"tyranid-warriors-with-melee-bio-weapons": {"id": "000002691", "name": "Tyranid Warriors With Melee Bio-weapons"},
	"tyranid-warriors-with-ranged-bio-weapons": {"id": "000002692", "name": "Tyranid Warriors With Ranged Bio-weapons"},
	"von-ryans-leapers": {"id": "000002693", "name": "Von Ryan’s Leapers"},
	"winged-tyranid-prime": {"id": "000002694", "name": "Winged Tyranid Prime"},
	"norn-emissary": {"id": "000002751", "name": "Norn Emissary"},
	"norn-assimilator": {"id": "000002752", "name": "Norn Assimilator"},
	"neurolictor": {"id": "000002753", "name": "Neurolictor"},
	"hyperadapted-raveners": {"id": "000004117", "name": "Hyperadapted Raveners"},
	"tyranid-prime-with-lash-whip": {"id": "000004202", "name": "Tyranid Prime with Lash Whip"},
	"the-red-terror": {"id": "000004225", "name": "The Red Terror"},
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
