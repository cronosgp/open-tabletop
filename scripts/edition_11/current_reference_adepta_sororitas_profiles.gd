extends RefCounted
const ReferenceData = preload("res://scripts/edition_11/reference_data.gd")
## Datasheet profiles live in data/edition_11/adepta_sororitas_reference_profiles.json (M3).
const PROFILE_TABLE_PATH := "res://data/edition_11/adepta_sororitas_reference_profiles.json"
static var _profile_cache: Dictionary = {}

const SNAPSHOT_ID := "20261031T053336Z"
const EXPORT_UPDATED_AT := "2026-10-30T22:19:16+03:00"
const SOURCE_POLICY := "wahapedia-e11-definitive-2026-10-18"
const PARENT_MANIFEST_SHA256 := "e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef"
const SLICE_MANIFEST_SHA256 := "ba6ff877d630598e0450437320a3496113e52d49bffc666f9823250b0b47235a"
const SLICE_CATALOG_SHA256 := "03f785c94b2c01fda94bb17f8cc631ff75da73a86221ca200d2fb045d1189dac"
const SOURCE_BOOK_ID := "000000112"
const SOURCE_BOOK_NAME := "Adepta Sororitas"
const SOURCE_BOOK_TYPE := "Faction Pack"
const SOURCE_BOOK_VERSION := "1.4"
const SOURCE_BOOK_ERRATA_DATE := "14.10.2026 0:00:00"
const SOURCE_FILE_SHA256 := {
	"Factions": "d48bb26f533df74a85a93a4964612f11fcbc342b4f5ec0df7aa1d40032cc201b",
	"Source": "4075b94e563d2848648a8e28b1ef1de60edaf9fe7a0e23c503f8c3ab68c7324e",
	"Datasheets": "76dc1ec59cf469a4b1c49d82f28f94efed0676caee3b33f8576105129397fd33",
	"Datasheets_abilities": "6fb3b952cf93c52430c5b4d1eb5b527bc05f3697498abf4269005dfb6573b747",
	"Datasheets_keywords": "a7285feb2673593539f7bc53dfabfae8a4e834bc190d532223a2a51f278d8f2d",
	"Datasheets_models": "cd80165f5d3b391447d37f849e5d51e542f1b98bfccd045de6da592289652f47",
	"Datasheets_options": "a0116cb86ba0e2f934fce63d9c56920deac0c62f80f289a4539411acd3b83a71",
	"Datasheets_wargear": "ac744d5da7198057cdacd20ba8e5a561c96d98ff427e87d3805d3c111d108642",
	"Datasheets_unit_composition": "5e655d24b9838a420bc20366ae232e749dedf7514cbc6dbcdb5bb40a9de80e85",
	"Datasheets_models_cost": "b6ab1b4e49eeed7bd6548eb089fb346b9d3c502a863cfb7b7d4cb76a60aae7fe",
	"Datasheets_stratagems": "a68da0c1c3e6a245b23413152bfbbd6640dd040e96fee2ad278c5262a9fc6902",
	"Datasheets_enhancements": "708ed4110bcaa3e053f8cf98aee6c94a2b61023c52afaf0c502b841bbb1d3a76",
	"Datasheets_detachment_abilities": "bdd85cab9665a469f281d06e97b003f2cef76164105c45458f966ff3baad0a1e",
	"Datasheets_leader": "f84436a2fd7038a88282a25fe74d21c95ace05b18792e0f2f8185a85f8da86ad",
	"Stratagems": "dbc619406ad152dcf15876ab4169b0303b82db6ffb7471046699797f87251c6d",
	"Abilities": "03bb7b448caffc47e4fd5f8ef49053d4ec263879073d7cc447b72503031f4477",
	"Enhancements": "f6775e8436ea0e26c372a59e9e0512f1fb82404999ee803044835b53eb05aadf",
	"Enhancements_wargear": "3465cfebb46f621f7800fb35fdb107fd81ac24e8ab6f251558fdd6d697ae6e1a",
	"Detachment_abilities": "d77646fb35227a571aa3f2d37be42e6f52203aa3d4dfa61d9062192781c02737",
	"Detachments": "0ac7ceffc83f4ecd1369da4dbbd1c6dd386db462425edd2efa2bb8c3a228a41f",
	"Detachments_chapter_dp": "714f5f72254c42bbcd5a45e0c9aecec1a7eb69bca018f1efb7d0d2e2c0de0e07",
	"Last_update": "a5aade6952965f3d43829353ed61936fd159dfb4058b329b171e439d081c33b0",
}

const SOURCE_SHEETS := {
	"arco-flagellants": {"id": "000000896", "name": "Arco-flagellants"},
	"penitent-engines": {"id": "000000897", "name": "Penitent Engines"},
	"saint-celestine": {"id": "000000898", "name": "Saint Celestine"},
	"canoness": {"id": "000000899", "name": "Canoness"},
	"imagifier": {"id": "000000900", "name": "Imagifier"},
	"hospitaller": {"id": "000000901", "name": "Hospitaller"},
	"dialogus": {"id": "000000902", "name": "Dialogus"},
	"battle-sisters-squad": {"id": "000000903", "name": "Battle Sisters Squad"},
	"seraphim-squad": {"id": "000000904", "name": "Seraphim Squad"},
	"repentia-squad": {"id": "000000907", "name": "Repentia Squad"},
	"retributor-squad": {"id": "000000908", "name": "Retributor Squad"},
	"dominion-squad": {"id": "000000909", "name": "Dominion Squad"},
	"sororitas-rhino": {"id": "000000910", "name": "Sororitas Rhino"},
	"immolator": {"id": "000000911", "name": "Immolator"},
	"exorcist": {"id": "000000912", "name": "Exorcist"},
	"adepta-sororitas-ministorum-priest": {"id": "000001553", "name": "Ministorum Priest"},
	"triumph-of-saint-katherine": {"id": "000002063", "name": "Triumph Of Saint Katherine"},
	"junith-eruita": {"id": "000002064", "name": "Junith Eruita"},
	"zephyrim-squad": {"id": "000002066", "name": "Zephyrim Squad"},
	"mortifiers": {"id": "000002067", "name": "Mortifiers"},
	"palatine": {"id": "000002472", "name": "Palatine"},
	"morvenn-vahl": {"id": "000002479", "name": "Morvenn Vahl"},
	"aestred-thurga-and-agathae-dolan": {"id": "000002480", "name": "Aestred Thurga And Agathae Dolan"},
	"celestian-sacresants": {"id": "000002481", "name": "Celestian Sacresants"},
	"dogmata": {"id": "000002482", "name": "Dogmata"},
	"paragon-warsuits": {"id": "000002483", "name": "Paragon Warsuits"},
	"castigator": {"id": "000002484", "name": "Castigator"},
	"sisters-novitiate-squad": {"id": "000002507", "name": "Sisters Novitiate Squad"},
	"daemonifuge": {"id": "000002771", "name": "Daemonifuge"},
	"canoness-with-jump-pack": {"id": "000003714", "name": "Canoness with Jump Pack"},
	"adepta-sororitas-sanctifiers": {"id": "000004075", "name": "Sanctifiers"},
	"celestian-insidiants": {"id": "000004189", "name": "Celestian Insidiants"},
	"intranzia-fraye": {"id": "000004215", "name": "Intranzia Fraye"},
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
