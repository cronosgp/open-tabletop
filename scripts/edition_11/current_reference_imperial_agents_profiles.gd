extends RefCounted
const ReferenceData = preload("res://scripts/edition_11/reference_data.gd")
## Datasheet profiles live in data/edition_11/imperial_agents_reference_profiles.json (M3).
const PROFILE_TABLE_PATH := "res://data/edition_11/imperial_agents_reference_profiles.json"
static var _profile_cache: Dictionary = {}

const SNAPSHOT_ID := "20261031T053336Z"
const EXPORT_UPDATED_AT := "2026-10-30T22:19:16+03:00"
const SOURCE_POLICY := "wahapedia-e11-definitive-2026-10-18"
const PARENT_MANIFEST_SHA256 := "e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef"
const SLICE_MANIFEST_SHA256 := "f3e4c5dc498ebfd19e27ccfd8be76fe76390df6bb133418c65aad98f79b458d8"
const SLICE_CATALOG_SHA256 := "68f74f472223b0e0ef0c0ce55edf377b84279fe8fa061df3ee35fb4ec7e1cc01"
const SOURCE_BOOK_ID := "000000259"
const SOURCE_BOOK_NAME := "Imperial Agents"
const SOURCE_BOOK_TYPE := "Faction Pack"
const SOURCE_BOOK_VERSION := "1.3"
const SOURCE_BOOK_ERRATA_DATE := "14.10.2026 0:00:00"
const SOURCE_FILE_SHA256 := {
	"Factions": "58e408c5a5b566d69fcb8f181afe3ce54377dd672079b3887de4ec539a4bd325",
	"Source": "e1587a526ef2d5ecc6a47118b03eacc44b96356553184df6efd5dcb3ba1b158c",
	"Datasheets": "ae9e5b5b0ac1085ac84c471191087bb484d16f87a75230951ff435cbedd49370",
	"Datasheets_abilities": "eed1079774c5c04b065d6cc3eb304dffb60cd5978faf0e18d41f3a40206e6629",
	"Datasheets_keywords": "66e5731a68e9013a592ff509ec8f615765f2e36d24b76da866f757d9c3dceaa0",
	"Datasheets_models": "5bfa9a0198aa596ef84060635f21f2f680fcd73a618e52fed7ff6b97c1f766e2",
	"Datasheets_options": "bc23c1d5958248105fd933e3fd318a40362aff1de823dca31b0a979177a45206",
	"Datasheets_wargear": "bf901ad0cc865c8b95c8af3971c2f17a0404c0c06a5e20094c00f2c849ef8288",
	"Datasheets_unit_composition": "0e312bad5706df2455063bb38c2d6975041a1b4050d780996e29a04f78a064d5",
	"Datasheets_models_cost": "a181cb632a81bb1fcad8e89b89732a5cf1c57a17d105b8ca90146f605619c865",
	"Datasheets_stratagems": "dad5349d48608af26e540bb58fa7f35fb270b3fd2f7a2f1e9f309320cb90fbc3",
	"Datasheets_enhancements": "9c2d229ac35c88a89e8318b5910b5255f300036241054cfb98540ac39bf594f8",
	"Datasheets_detachment_abilities": "7e1591ff644663e28357cf94392f618eecb3e495464b4a7d570ffb3d800210ef",
	"Datasheets_leader": "d34cfc2ce31f82c36b533a3cd3da726e8122c5096ccb26b422f0a7d5e97a4d56",
	"Stratagems": "3437f75d4246349cc9a9c4ac5435846287954848ad3bfc909e5a5f89a11a6047",
	"Abilities": "e9495c38d5df51bbb97a30cbd93be7d7661d5ab2b668f8bc89ee50612497755e",
	"Enhancements": "4e446529ed2fd6ee89105a6c3d2d1dfa3e3c601ea08a4f5f47b0ca636a5e9bc4",
	"Enhancements_wargear": "3465cfebb46f621f7800fb35fdb107fd81ac24e8ab6f251558fdd6d697ae6e1a",
	"Detachment_abilities": "55eb2f037a638908f7b8a825717a1fc61817f0d8b196ae2b615090e96cad40dc",
	"Detachments": "852e749b45e70aa71af3e398a6f6d9e7e470d6955f2cde27e36b777702d67639",
	"Detachments_chapter_dp": "714f5f72254c42bbcd5a45e0c9aecec1a7eb69bca018f1efb7d0d2e2c0de0e07",
	"Last_update": "a5aade6952965f3d43829353ed61936fd159dfb4058b329b171e439d081c33b0",
}

const SOURCE_SHEETS := {
	"vindicare-assassin": {"id": "000000870", "name": "Vindicare Assassin"},
	"callidus-assassin": {"id": "000000871", "name": "Callidus Assassin"},
	"eversor-assassin": {"id": "000000872", "name": "Eversor Assassin"},
	"culexus-assassin": {"id": "000000873", "name": "Culexus Assassin"},
	"inquisitor-greyfax": {"id": "000000874", "name": "Inquisitor Greyfax"},
	"inquisitor-coteaz": {"id": "000000876", "name": "Inquisitor Coteaz"},
	"inquisitor": {"id": "000000877", "name": "Inquisitor"},
	"inquisitor-draxus": {"id": "000002090", "name": "Inquisitor Draxus"},
	"voidsmen-at-arms": {"id": "000002509", "name": "Voidsmen-at-arms"},
	"imperial-navy-breachers": {"id": "000002587", "name": "Imperial Navy Breachers"},
	"vigilant-squad": {"id": "000002683", "name": "Vigilant Squad"},
	"subductor-squad": {"id": "000002684", "name": "Subductor Squad"},
	"exaction-squad": {"id": "000002685", "name": "Exaction Squad"},
	"rogue-trader-entourage": {"id": "000002762", "name": "Rogue Trader Entourage"},
	"navigator": {"id": "000002765", "name": "Navigator"},
	"inquisitorial-agents": {"id": "000002767", "name": "Inquisitorial Agents"},
	"ministorum-priest": {"id": "000003812", "name": "Ministorum Priest"},
	"grey-knights-terminator-squad": {"id": "000003813", "name": "Grey Knights Terminator Squad"},
	"imperial-agents-watch-captain-artemis": {"id": "000003814", "name": "Watch Captain Artemis"},
	"imperial-agents-watch-master": {"id": "000003815", "name": "Watch Master"},
	"deathwatch-kill-team": {"id": "000003816", "name": "Deathwatch Kill Team"},
	"imperial-agents-corvus-blackstar": {"id": "000003817", "name": "Corvus Blackstar"},
	"sisters-of-battle-squad": {"id": "000003818", "name": "Sisters of Battle Squad"},
	"sisters-of-battle-immolator": {"id": "000003819", "name": "Sisters of Battle Immolator"},
	"inquisitorial-chimera": {"id": "000003820", "name": "Inquisitorial Chimera"},
	"imperial-rhino": {"id": "000003830", "name": "Imperial Rhino"},
	"sanctifiers": {"id": "000004074", "name": "Sanctifiers"},
	"aquila-kill-team": {"id": "000004174", "name": "Aquila Kill Team"},
	"inquisitor-kroyle": {"id": "000004214", "name": "Inquisitor Kroyle"},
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
