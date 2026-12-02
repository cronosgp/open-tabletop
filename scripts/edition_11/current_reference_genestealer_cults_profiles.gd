extends RefCounted
const ReferenceData = preload("res://scripts/edition_11/reference_data.gd")
## Datasheet profiles live in data/edition_11/genestealer_cults_reference_profiles.json (M1-C).
## Re-export with tools/export_reference_data.gd after a new local snapshot, then
## run tests/test_reference_data_schema.py.
const PROFILE_TABLE_PATH := "res://data/edition_11/genestealer_cults_reference_profiles.json"
static var _profile_cache: Dictionary = {}

const SNAPSHOT_ID := "20261031T053336Z"
const EXPORT_UPDATED_AT := "2026-10-30T22:19:16+03:00"
const SOURCE_POLICY := "wahapedia-e11-definitive-2026-10-18"
const PARENT_MANIFEST_SHA256 := "e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef"
const SLICE_MANIFEST_SHA256 := "8d1e5cbdec7db26c9822b8a341bbf0a3ee205e338d08906700bf51c427fc8b07"
const SLICE_CATALOG_SHA256 := "e7eb750925556dc2e383710ff0f2a30694eba8ca7373b25818120c0542144337"
const SOURCE_BOOK_ID := "000000053"
const SOURCE_BOOK_NAME := "Genestealer Cults"
const SOURCE_BOOK_VERSION := "1.1"
const SOURCE_FILE_SHA256 := {
	"Factions": "fb10ca975b528206a508fd237f09543058801d78183f17a043c68d45223895b9",
	"Source": "9154a732b0b9b1a59486e95322f369e4ebfd824884140377a436e1b67f138f18",
	"Datasheets": "94bbc920a6e106addd365cb2a5160e9a133b6d6d6b10b1a60bea22709d4a0b6c",
	"Datasheets_abilities": "462ea7d99cc2f0eaa1bb3f954be9bdba0b7f4ac2dfac51b1d01b65efe19717b1",
	"Datasheets_keywords": "e168130ac61792fa320a95bd80a408ee06227b8b4be079ecff8d3195b19d746a",
	"Datasheets_models": "fc68e75c23ba1c25595158bb44c36b9f8b4af97b120c49c96a33829ffe9d299c",
	"Datasheets_options": "44571df1f804d67902b27f57f0b8fa157de0bc82550de3bf88883b829dd209ba",
	"Datasheets_wargear": "6f1a8ebeb0cdf2acb9510e8340d35dc0f6b748dd2cb58e078f498b7e65509bad",
	"Datasheets_unit_composition": "7da62043e71f82fdd4b733d25faf135faa32e7c6c738d1613bc6f7189d08e3a3",
	"Datasheets_models_cost": "bc0203ff696c696f3f3d9c67ac02b1d2fa9363fd176e8eb0fe2bbf8c64489d46",
	"Datasheets_stratagems": "e547312585313604963d736a8f0b413b9f9daaaf9d6a7857f75eb27f82bcb2f2",
	"Datasheets_enhancements": "c0c77623b453e8067eca42f01eb73b8a8ecfb1857cfbcebb232107713a0343cd",
	"Datasheets_detachment_abilities": "6e397d4cc7a73b6effe40dd42e01728bd25bf19e6080e90c1a37ee1b2b26cfd1",
	"Datasheets_leader": "f9884b06cf903ffbec9c78b24128d8ec51e32af6ac6abb5a6fab97b875190f20",
	"Stratagems": "9cbb831a98a4f0870222f755aeb429a4e33da4da4822ead0b1ff84b2789c5784",
	"Abilities": "2212580f70e26c4689b59fbddedf5eb369602beddac675416c36218b0fb4e11f",
	"Enhancements": "d4fcfb4fcb5ade57da284e04b8a72280b56b46f9150891ce89dda70b4952f1aa",
	"Enhancements_wargear": "3465cfebb46f621f7800fb35fdb107fd81ac24e8ab6f251558fdd6d697ae6e1a",
	"Detachment_abilities": "4dd7aab0138c149cb28b17c270c5bf1a135a165c0405d0cf34c5b0f98c7fafbf",
	"Detachments": "6318ee5b06bfcd5037766c07e64d6166be96b6a809cc31d204fb7ea0c481781d",
	"Detachments_chapter_dp": "714f5f72254c42bbcd5a45e0c9aecec1a7eb69bca018f1efb7d0d2e2c0de0e07",
	"Last_update": "a5aade6952965f3d43829353ed61936fd159dfb4058b329b171e439d081c33b0",
}

const SOURCE_SHEETS := {
	"patriarch": {"id": "000000507", "name": "Patriarch"},
	"magus": {"id": "000000508", "name": "Magus"},
	"primus": {"id": "000000509", "name": "Primus"},
	"acolyte-iconward": {"id": "000000510", "name": "Acolyte Iconward"},
	"acolyte-hybrids-with-autopistols": {"id": "000000511", "name": "Acolyte Hybrids With Autopistols"},
	"neophyte-hybrids": {"id": "000000512", "name": "Neophyte Hybrids"},
	"hybrid-metamorphs": {"id": "000000513", "name": "Hybrid Metamorphs"},
	"aberrants": {"id": "000000514", "name": "Aberrants"},
	"purestrain-genestealers": {"id": "000000515", "name": "Purestrain Genestealers"},
	"goliath-truck": {"id": "000000516", "name": "Goliath Truck"},
	"goliath-rockgrinder": {"id": "000000521", "name": "Goliath Rockgrinder"},
	"abominant": {"id": "000001546", "name": "Abominant"},
	"jackal-alphus": {"id": "000001565", "name": "Jackal Alphus"},
	"clamavus": {"id": "000001567", "name": "Clamavus"},
	"locus": {"id": "000001568", "name": "Locus"},
	"sanctus": {"id": "000001569", "name": "Sanctus"},
	"kelermorph": {"id": "000001570", "name": "Kelermorph"},
	"nexos": {"id": "000001571", "name": "Nexos"},
	"biophagus": {"id": "000001572", "name": "Biophagus"},
	"achilles-ridgerunners": {"id": "000001573", "name": "Achilles Ridgerunners"},
	"atalan-jackals": {"id": "000001574", "name": "Atalan Jackals"},
	"reductus-saboteur": {"id": "000002525", "name": "Reductus Saboteur"},
	"benefictus": {"id": "000003715", "name": "Benefictus"},
	"acolyte-hybrids-with-hand-flamers": {"id": "000003716", "name": "Acolyte Hybrids With Hand Flamers"},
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
