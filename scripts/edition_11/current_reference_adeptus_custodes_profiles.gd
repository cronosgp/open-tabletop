extends RefCounted
const ReferenceData = preload("res://scripts/edition_11/reference_data.gd")
## Datasheet profiles live in data/edition_11/adeptus_custodes_reference_profiles.json (M1-C).
## Re-export with tools/export_reference_data.gd after a new local snapshot, then
## run tests/test_reference_data_schema.py.
const PROFILE_TABLE_PATH := "res://data/edition_11/adeptus_custodes_reference_profiles.json"
static var _profile_cache: Dictionary = {}

const SNAPSHOT_ID := "20261031T053336Z"
const EXPORT_UPDATED_AT := "2026-10-30T22:19:16+03:00"
const SOURCE_POLICY := "wahapedia-e11-definitive-2026-10-18"
const PARENT_MANIFEST_SHA256 := "e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef"
const SLICE_MANIFEST_SHA256 := "de602ea3e5d8ffb30a16bbd2181cd91508d37587695312ed5538d5d55b2a432a"
const SLICE_CATALOG_SHA256 := "e1f7c6df96574a85c6a80a5a2d7f999b090c006846d3ef3b7de629e3a1257efa"
const SOURCE_BOOK_ID := "000000024"
const SOURCE_BOOK_NAME := "Adeptus Custodes"
const SOURCE_BOOK_TYPE := "App"
const SOURCE_BOOK_VERSION := ""
const SOURCE_BOOK_ERRATA_DATE := "01.01.0001 0:00:00"
const SOURCE_FILE_SHA256 := {
	"Factions": "b789fcfcc281630c6fd93ad43d20b696836ab8a7af984230ddf753b33b1ee6c3",
	"Source": "b22e44630f41e61d3e5032c4a960e297e1310c0605b08837c7ff8007a4d9ea40",
	"Datasheets": "fbfbc17253eaebbd5d5c98046f3d97aa498465205b3e4be86474f63ee8a4c760",
	"Datasheets_abilities": "3bf5102cbe6b7fc8772e246429ed5df8f1fdf781934740b89bc1785a079f52dd",
	"Datasheets_keywords": "fa6320427d67cc771e10201deba7d8edeea4ba705d8b9fbd4e44281be78517d6",
	"Datasheets_models": "b989a940ce9cf09f4dc6732095667568826b2cdeb14c133788735c4e36ec3bc0",
	"Datasheets_options": "a9ca9ec922dbc3657aec14ba40216f312a13f7dc2536ae0901806fd9490365b9",
	"Datasheets_wargear": "15e6e96500cba33bc7d08578446454493c45887a37d2e131823a28781fa45243",
	"Datasheets_unit_composition": "d95b815adbabb3ab459a75584c83fcfbf285da728ba8b6a7865b4837827ba4e1",
	"Datasheets_models_cost": "266b77c34e5d9209e948e6cf59c8151921056bdd40ec20947dbce0967fbeb1e6",
	"Datasheets_stratagems": "bac0d42c7fc396627bc723669c89c6f504a8d9710a9fe7e03d83b27a074e83fb",
	"Datasheets_enhancements": "db55da79ec11439fef026c9e7df4afc8602f540910fc3bbb4429220cf6300c67",
	"Datasheets_detachment_abilities": "053c39a50f7de28c051ddf23c42c1505caa9edc832a70995883ca4308fce37a5",
	"Datasheets_leader": "e8606d9450120bd8f07ed72a9a12e2f468738a32ea94c0afd32bce7a79126925",
	"Stratagems": "82519401ca2234da75438b92fef026ecc08cf1b2041133c7fdb361dfe10fa978",
	"Abilities": "af348c760c5d2a4d61c5efd45f06c85a3641af354bd1a7f9599b63c119be28fb",
	"Enhancements": "aa64064cfd6c7ac698089334a45d03b7573c59b1b9bcd652532e36f51d6c424d",
	"Enhancements_wargear": "4c31e1e3775e235c75364ff81d93f9e220c2fc5af056c50180ce53bf896e19b1",
	"Detachment_abilities": "aa82aaa5a6a5e0f05c933c9f236835fe2ed61f508964a4f5facd578cb9c099bc",
	"Detachments": "8cf9c75fb6ebd0aab3474b87c29c259075ceb567132bc16c2bc44dddbe2fee5e",
	"Detachments_chapter_dp": "714f5f72254c42bbcd5a45e0c9aecec1a7eb69bca018f1efb7d0d2e2c0de0e07",
	"Last_update": "a5aade6952965f3d43829353ed61936fd159dfb4058b329b171e439d081c33b0",
}

const SOURCE_SHEETS := {
	"trajann-valoris": {"id": "000001446", "name": "Trajann Valoris"},
	"shield-captain": {"id": "000001447", "name": "Shield-Captain"},
	"shield-captain-in-allarus-terminator-armour": {"id": "000001448", "name": "Shield-Captain in Allarus Terminator Armour"},
	"shield-captain-on-dawneagle-jetbike": {"id": "000001449", "name": "Shield-Captain on Dawneagle Jetbike"},
	"custodian-wardens": {"id": "000001450", "name": "Custodian Wardens"},
	"allarus-custodians": {"id": "000001453", "name": "Allarus Custodians"},
	"vertus-praetors": {"id": "000001454", "name": "Vertus Praetors"},
	"contemptor-achillus-dreadnought": {"id": "000001458", "name": "Contemptor-Achillus Dreadnought"},
	"caladius-grav-tank": {"id": "000001460", "name": "Caladius Grav-Tank"},
	"coronus-grav-carrier": {"id": "000001461", "name": "Coronus Grav-Carrier"},
	"telemon-heavy-dreadnought": {"id": "000001479", "name": "Telemon Heavy Dreadnought"},
	"contemptor-galatus-dreadnought": {"id": "000001557", "name": "Contemptor-Galatus Dreadnought"},
	"pallas-grav-attack": {"id": "000001562", "name": "Pallas Grav-Attack"},
	"blade-champion": {"id": "000002518", "name": "Blade Champion"},
	"knight-centura": {"id": "000002520", "name": "Knight-Centura"},
	"anathema-psykana-rhino": {"id": "000002524", "name": "Anathema Psykana Rhino"},
	"custodian-guard-sodality": {"id": "000004251", "name": "Custodian Guard Sodality"},
	"prosecutor-squad": {"id": "000004252", "name": "Prosecutor Squad"},
	"venatari-with-verutum-lances": {"id": "000004253", "name": "Venatari with Verutum Lances"},
	"aquilon-terminators-with-solarite-power-gauntlets": {"id": "000004254", "name": "Aquilon Terminators with Solarite Power Gauntlets"},
	"sentinel-guard-sodality": {"id": "000004255", "name": "Sentinel Guard Sodality"},
	"witchseeker-squad": {"id": "000004256", "name": "Witchseeker Squad"},
	"gyrfalcon-jetbike-sodality": {"id": "000004257", "name": "Gyrfalcon Jetbike Sodality"},
	"vigilator-squad": {"id": "000004258", "name": "Vigilator Squad"},
	"aquilon-terminators-with-solarite-power-talons": {"id": "000004259", "name": "Aquilon Terminators with Solarite Power Talons"},
	"caladius-annihilator-grav-tank": {"id": "000004261", "name": "Caladius Annihilator Grav-Tank"},
	"venatari-with-kinetic-destroyers": {"id": "000004262", "name": "Venatari with Kinetic Destroyers"},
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
