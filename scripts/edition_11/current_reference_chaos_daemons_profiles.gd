extends RefCounted
const ReferenceData = preload("res://scripts/edition_11/reference_data.gd")
## Datasheet profiles live in data/edition_11/chaos_daemons_reference_profiles.json (M3).
const PROFILE_TABLE_PATH := "res://data/edition_11/chaos_daemons_reference_profiles.json"
static var _profile_cache: Dictionary = {}

const SNAPSHOT_ID := "20261031T053336Z"
const EXPORT_UPDATED_AT := "2026-10-30T22:19:16+03:00"
const SOURCE_POLICY := "wahapedia-e11-definitive-2026-10-18"
const PARENT_MANIFEST_SHA256 := "e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef"
const SLICE_MANIFEST_SHA256 := "de66325a81943a9b36c13213a0500f1057f14852f486073cf4166b415aafb11e"
const SLICE_CATALOG_SHA256 := "0c5321d3d2efa350bd72f66d0812947b9bfef56d5fe658e83582e750302e10b1"
const SOURCE_BOOK_ID := "000000025"
const SOURCE_BOOK_NAME := "Chaos Daemons"
const SOURCE_BOOK_TYPE := "App"
const SOURCE_BOOK_VERSION := "1.1"
const SOURCE_BOOK_ERRATA_DATE := "22.07.2026 0:00:00"
const SOURCE_FILE_SHA256 := {
	"Factions": "0b1b9fa883d391ee6694f05c219ec5508d84badca30fa49e3a17c0c4f927b60c",
	"Source": "a3e38380f8c35e5f41e567956cadca7735dc18aded8a9fb9af4ca30132d9613a",
	"Datasheets": "7ea0d12788e5bd5cb6eac4b0012b4b0e349aec9ae2f1050723ea758abf4062cd",
	"Datasheets_abilities": "d197676c152cf036ab78a431d4c6e8c4ba613bad6976e2b57e48c5708488857c",
	"Datasheets_keywords": "080dbde9d1a268ae2893b0b126d3a4175a2afe26b8b65ca4d4913f78f35516c8",
	"Datasheets_models": "a02dfceac68a6168cb02fc72c64695d0ee4f67f0596eedc3c43e9d8aeb881bc0",
	"Datasheets_options": "1b2d0810ee9f114c023cc0a53616b77f8ab06f556217ad72f372a1f820a49116",
	"Datasheets_wargear": "36095fd54954d5a832085ec298fec5ba52684ecd715a356ac4460aae92b044c7",
	"Datasheets_unit_composition": "6a50d9bb937f42bc67436bf62ddbec5fdd9d740f2aadf1acab2e96f7d83e9942",
	"Datasheets_models_cost": "57ba3250e2ac0bd1d45a9835d79589caf23199cddddbae31d80d40ae9c8e8b05",
	"Datasheets_stratagems": "8f9f808fd96c51450ef8074eec9617814e2da81cf7f5e0b608f6592e0cd11feb",
	"Datasheets_enhancements": "bc4bfca76507f2c590e89cafc79f2f93b4acdaee2cdc42fb06c29e4682e68e2c",
	"Datasheets_detachment_abilities": "47416da29c9ed86175bb25ec3d4b26c518a1f5acf31b7bc231da8f2e02a36a16",
	"Datasheets_leader": "b5ffa93363116b80d3a116c5d2c9c535c2cb4508679ceee65100d2a28c096e68",
	"Stratagems": "630bf3ba6c9460e1bfe0f863aa1e405252cad2a12a15d81e02f4343dcccfbb29",
	"Abilities": "2d2f1fd5488869054a881543c2606055a9b819f49adc897fab0b015ed9d03a3d",
	"Enhancements": "b64e0101ab8d5fd2c8193f3b763042489661030bfb7c10d5e6424d8ad2c9cb15",
	"Enhancements_wargear": "3465cfebb46f621f7800fb35fdb107fd81ac24e8ab6f251558fdd6d697ae6e1a",
	"Detachment_abilities": "e3371d2c88b38986b53cdd820d232afb73a573143568476906796924a9b3e475",
	"Detachments": "122c6d3e0197c636bba2f3955417245dae96d820fa6e20b25227ee609c3e65fb",
	"Detachments_chapter_dp": "714f5f72254c42bbcd5a45e0c9aecec1a7eb69bca018f1efb7d0d2e2c0de0e07",
	"Last_update": "a5aade6952965f3d43829353ed61936fd159dfb4058b329b171e439d081c33b0",
}

const SOURCE_SHEETS := {
	"karanak": {"id": "000001104", "name": "Karanak"},
	"skarbrand": {"id": "000001105", "name": "Skarbrand"},
	"skulltaker": {"id": "000001106", "name": "Skulltaker"},
	"rendmaster-on-blood-throne": {"id": "000001111", "name": "Rendmaster On Blood Throne"},
	"flesh-hounds": {"id": "000001112", "name": "Flesh Hounds"},
	"bloodletters": {"id": "000001114", "name": "Bloodletters"},
	"bloodcrushers": {"id": "000001115", "name": "Bloodcrushers"},
	"skull-cannon": {"id": "000001116", "name": "Skull Cannon"},
	"kairos-fateweaver": {"id": "000001117", "name": "Kairos Fateweaver"},
	"the-changeling": {"id": "000001118", "name": "The Changeling"},
	"the-blue-scribes": {"id": "000001119", "name": "The Blue Scribes"},
	"lord-of-change": {"id": "000001120", "name": "Lord of Change"},
	"flamers": {"id": "000001125", "name": "Flamers"},
	"exalted-flamer": {"id": "000001126", "name": "Exalted Flamer"},
	"screamers": {"id": "000001127", "name": "Screamers"},
	"burning-chariot": {"id": "000001128", "name": "Burning Chariot"},
	"epidemius": {"id": "000001129", "name": "Epidemius"},
	"great-unclean-one": {"id": "000001130", "name": "Great Unclean One"},
	"plaguebearers": {"id": "000001132", "name": "Plaguebearers"},
	"nurglings": {"id": "000001133", "name": "Nurglings"},
	"beasts-of-nurgle": {"id": "000001134", "name": "Beasts Of Nurgle"},
	"plague-drones": {"id": "000001135", "name": "Plague Drones"},
	"the-masque-of-slaanesh": {"id": "000001136", "name": "The Masque Of Slaanesh"},
	"chaos-daemons-keeper-of-secrets": {"id": "000001137", "name": "Keeper Of Secrets"},
	"tranceweaver": {"id": "000001138", "name": "Tranceweaver"},
	"chaos-daemons-daemonettes": {"id": "000001142", "name": "Daemonettes"},
	"chaos-daemons-fiends": {"id": "000001143", "name": "Fiends"},
	"hellflayers": {"id": "000001144", "name": "Hellflayers"},
	"chaos-daemons-seekers": {"id": "000001145", "name": "Seekers"},
	"belakor": {"id": "000001148", "name": "Be’lakor"},
	"daemon-prince-of-chaos": {"id": "000001149", "name": "Daemon Prince of Chaos"},
	"soul-grinder": {"id": "000001151", "name": "Soul Grinder"},
	"bloodmaster": {"id": "000001455", "name": "Bloodmaster"},
	"skullmaster": {"id": "000001456", "name": "Skullmaster"},
	"changecaster": {"id": "000001462", "name": "Changecaster"},
	"fateskimmer": {"id": "000001463", "name": "Fateskimmer"},
	"fluxmaster": {"id": "000001464", "name": "Fluxmaster"},
	"rotigus": {"id": "000001465", "name": "Rotigus"},
	"horticulous-slimux": {"id": "000001466", "name": "Horticulous Slimux"},
	"poxbringer": {"id": "000001467", "name": "Poxbringer"},
	"sloppity-bilepiper": {"id": "000001468", "name": "Sloppity Bilepiper"},
	"spoilpox-scrivener": {"id": "000001469", "name": "Spoilpox Scrivener"},
	"feculent-gnarlmaw": {"id": "000001470", "name": "Feculent Gnarlmaw"},
	"skull-altar": {"id": "000001588", "name": "Skull Altar"},
	"infernal-enrapturess": {"id": "000001589", "name": "Infernal Enrapturess"},
	"contorted-epitome": {"id": "000001647", "name": "Contorted Epitome"},
	"chaos-daemons-shalaxi-helbane": {"id": "000001648", "name": "Shalaxi Helbane"},
	"syllesske": {"id": "000001649", "name": "Syll’esske"},
	"bloodthirster": {"id": "000002582", "name": "Bloodthirster"},
	"blue-horrors": {"id": "000002583", "name": "Blue Horrors"},
	"pink-horrors": {"id": "000002584", "name": "Pink Horrors"},
	"daemon-prince-of-chaos-with-wings": {"id": "000002758", "name": "Daemon Prince Of Chaos With Wings"},
	"tormentbringer": {"id": "000004100", "name": "Tormentbringer"},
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
