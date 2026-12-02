extends RefCounted
const ReferenceData = preload("res://scripts/edition_11/reference_data.gd")
## Datasheet profiles live in data/edition_11/votann_reference_profiles.json (M1-C).
## Re-export with tools/export_reference_data.gd after a new local snapshot, then
## run tests/test_reference_data_schema.py.
const PROFILE_TABLE_PATH := "res://data/edition_11/votann_reference_profiles.json"
static var _profile_cache: Dictionary = {}
## Source-bounded Leagues of Votann Faction Pack v1.2 runtime catalog (22/22 datasheets).
## Raw exports remain under .tools/.
const ID := "leagues-of-votann-e11-fixed-reference-2026-10-31-v1"
const SNAPSHOT_ID := "20261031T053336Z"
const EXPORT_UPDATED_AT := "2026-10-30T22:19:16+03:00"
const SOURCE_BOOK_ID := "000000203"
const SOURCE_BOOK_VERSION := "1.2"
const PARENT_MANIFEST_SHA256 := "e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef"
const SLICE_MANIFEST_SHA256 := "7c25aa71c29b35f1ca641cf95897559a0da2e99390d4b80fac4da15c20cac3f0"
const SLICE_CATALOG_SHA256 := "4137087c3a2c51290829c8979614733c8fa86d058c7e15a48e85130a2ad9e94e"
const SOURCE_FILE_SHA256 := {
	"Factions.csv": "9bff7e597a73fc23f822c7dc85c911dbd29d3e3cf7675f7e65b5ddf71b285827",
	"Source.csv": "7ccb7bcc8316289269c5d20deefbdfbc154dced2a16fa2b023351fcc11ec28aa",
	"Datasheets.csv": "70d7e49ed070f9808aa7c9de96ba85f5d0b638d5cc3d9a47a59763571b7ff149",
	"Datasheets_abilities.csv": "d97d8b8bf450a7eacce11544b6b61c29e41731ac6637c3f81d0ff3561501a9cf",
	"Datasheets_keywords.csv": "5be00618a69340f48d7b435c84f86015449920e696b7d8cb5aa139f3f7525bd3",
	"Datasheets_models.csv": "daddafa45c0156e551abe379c6d942083b0fc492fd68d5aa7a264c62084647d9",
	"Datasheets_options.csv": "6652c9fed1fe9f32230f34a299fca5b03975eac0ad0a45cbb96375d9d91851a2",
	"Datasheets_wargear.csv": "6651d4275716d6284d40194908e8cf01a68751777e2eeced09ea7f3bdcc60a8",
	"Datasheets_unit_composition.csv": "275ce50d6bb8ea34afc85654a81230da57f65f7770322996eada2840e19beac9",
	"Datasheets_models_cost.csv": "d0ded8e86118882fcec2ad2be042591412e2d8361ad0af761e9ddf20a387ec64",
	"Datasheets_stratagems.csv": "c13a01b7e83c89537da6112d3d202a74b2f26fe9ed9721244f870ddcf659cf7",
	"Datasheets_enhancements.csv": "03919f3234bde0536435a2345ddb47b3431bce99b2ecf4eb5399e7a1fe18c828",
	"Datasheets_detachment_abilities.csv": "b5e01576178722514170e3ccbc8fdb5546abd6dba7553c0604f557a936b60a8",
	"Datasheets_leader.csv": "841e4bb852af38c75a4bc2ce5fc5e9382a666fc6e6da187059c2d39711e2261b",
	"Abilities.csv": "8e0b308875accd8d1c9204f2c95e20fc52eb484021553aa66ffaa927b0462ebe",
	"Detachments.csv": "6f2bc61e61d1d6b0fde6609fd004845dc66c0dddb89840bc23b407b7624aef56",
	"Detachment_abilities.csv": "1c53d21e72e3c35ca8f46a5fb952b38949d6f2313e3fcdc60a89c0a6998be40d",
	"Enhancements.csv": "4f79ba111052c99614a37d03238c7bb3e43bb0cea6c3e2a4b0bf64a94755487c",
	"Stratagems.csv": "85c1bbafcac2f09588482135e8149fcc43a1a2bcbbf6b669f2326a7d74e6a11c",
}

const SOURCE_SHEETS := {
	"uthar-the-destined": {"id": "000002593", "name": "Ûthar the Destined"},
	"kahl": {"id": "000002594", "name": "Kâhl"},
	"einhyr-champion": {"id": "000002595", "name": "Einhyr Champion"},
	"grimnyr": {"id": "000002596", "name": "Grimnyr"},
	"brokhyr-iron-master": {"id": "000002597", "name": "Brôkhyr Iron-master"},
	"hearthkyn-warriors": {"id": "000002598", "name": "Hearthkyn Warriors"},
	"einhyr-hearthguard": {"id": "000002599", "name": "Einhyr Hearthguard"},
	"cthonian-beserks": {"id": "000002600", "name": "Cthonian Beserks"},
	"hernkyn-pioneers": {"id": "000002601", "name": "Hernkyn Pioneers"},
	"sagitaur": {"id": "000002602", "name": "Sagitaur"},
	"brokhyr-thunderkyn": {"id": "000002603", "name": "Brôkhyr Thunderkyn"},
	"hekaton-land-fortress": {"id": "000002604", "name": "Hekaton Land Fortress"},
	"hernkyn-yaegirs": {"id": "000003710", "name": "Hernkyn Yaegirs"},
	"buri-aegnirssen": {"id": "000004140", "name": "Buri Aegnirssen"},
	"memnyr-strategist": {"id": "000004141", "name": "Memnyr Strategist"},
	"arkanyst-evaluator": {"id": "000004142", "name": "Arkanyst Evaluator"},
	"ironkin-steeljacks-with-heavy-volkanite-disintegrators": {"id": "000004143", "name": "Ironkin Steeljacks with Heavy Volkanite Disintegrators"},
	"ironkin-steeljacks-with-melee-weapons": {"id": "000004144", "name": "Ironkin Steeljacks with Melee Weapons"},
	"cthonian-earthshakers": {"id": "000004145", "name": "Cthonian Earthshakers"},
	"kapricus-defenders": {"id": "000004146", "name": "Kapricus Defenders"},
	"kapricus-carrier": {"id": "000004147", "name": "Kapricus Carrier"},
	"berehk-stornbrow": {"id": "000004201", "name": "Berehk Stornbröw"},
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
