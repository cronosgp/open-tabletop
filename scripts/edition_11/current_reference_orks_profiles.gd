extends RefCounted
const ReferenceData = preload("res://scripts/edition_11/reference_data.gd")
## Datasheet profiles live in data/edition_11/orks_reference_profiles.json (M1-C).
## Re-export with tools/export_reference_data.gd after a new local snapshot, then
## run tests/test_reference_data_schema.py.
const PROFILE_TABLE_PATH := "res://data/edition_11/orks_reference_profiles.json"
static var _profile_cache: Dictionary = {}
## Source-bounded Orks App v1.2 runtime catalog (54 datasheets). Raw exports remain under .tools/.
const RemainingProfiles = preload("res://scripts/edition_11/current_reference_orks_remaining_profiles.gd")
const ID := "orks-e11-fixed-reference-2026-10-31-v1"
const SNAPSHOT_ID := "20261031T053336Z"
const EXPORT_UPDATED_AT := "2026-10-30T22:19:16+03:00"
const SOURCE_BOOK_ID := "000000046"
const SOURCE_BOOK_VERSION := "1.2"
const PARENT_MANIFEST_SHA256 := "e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef"
const SLICE_MANIFEST_SHA256 := "e1b230898eedfa32c66ec839812270a6a3fc364eee9b95732585c204cf9d40f1"
const SLICE_CATALOG_SHA256 := "23d403a227ecaaeedd0c78492e0210e5f0b347f78faaee7549dee2d4a3bd9cb9"
const SOURCE_FILE_SHA256 := {"Factions.csv": "5d6fa825d2c7e8934c64cf4d85696cfea98b6e981d06103eb250ac7df2947535", "Source.csv": "20177d38c72e09e3c7a3976f197581c9258eee704433e1196e90e9664ed6e102", "Datasheets.csv": "353a6c7f769435cc4c3ff5b932a39e3b7bbbc9ed58c0f5316f1b60e98b2cd620", "Datasheets_abilities.csv": "6e68866cd1cd64096380367fd1dd957fb7c7cf64f220aaf9d660c4db1281c513", "Datasheets_keywords.csv": "3a5cd3e2b170831e830ef2189cbf3a7dff9caf817c26219f793ebe34f12e0131", "Datasheets_models.csv": "e4282a1be0b643fbf437c465aaf8c336a4bbb22ed4e5114217d836d5eacb614f", "Datasheets_options.csv": "680fabab698203695614252b649baa03a693298453f668ce07426587ce93a0f7", "Datasheets_wargear.csv": "9fdc42b03f27174ca1fc5664a59aa356b089cd34c14061849fab3251758d4863", "Datasheets_unit_composition.csv": "db79eb633bc6ee8164448e659b38bd35c7cde535d79fa1ba7ffbc35d66f4f319", "Datasheets_models_cost.csv": "2e677a38bf3036645a0efed691785c2b939c0c26a20c0da07929e60bcd59f657", "Datasheets_stratagems.csv": "1b4b75d1018bfed807224e99ce18728bf503eb924714c0abddd170486e46e46b", "Datasheets_enhancements.csv": "3325055b51af129796e79d735a18a4fb80967f3ac3ada346d6d897bfa7de1446", "Datasheets_detachment_abilities.csv": "2cbcff8d7eab717d5097c36cdddef581a5a922ac36510b1fcd6b7a697b7c4795", "Datasheets_leader.csv": "0cc428cab9808e9431fadb5eeab8c3e389a30308be8f18b635bc6c840672df77"}

const SOURCE_SHEETS := {
	"warboss": {"id": "000000001", "name": "Warboss"},
	"warboss-in-mega-armour": {"id": "000000002", "name": "Warboss In Mega Armour"},
	"weirdboy": {"id": "000000004", "name": "Weirdboy"},
	"big-mek-in-mega-armour": {"id": "000000006", "name": "Big Mek In Mega Armour"},
	"ghazghkull-thraka": {"id": "000000008", "name": "Ghazghkull Thraka"},
	"boss-snikrot": {"id": "000000011", "name": "Boss Snikrot"},
	"mek": {"id": "000000012", "name": "Mek"},
	"painboy": {"id": "000000013", "name": "Painboy"},
	"boyz": {"id": "000000016", "name": "Boyz"},
	"gretchin": {"id": "000000017", "name": "Gretchin"},
	"tankbustas": {"id": "000000020", "name": "Tankbustas"},
	"nobz": {"id": "000000021", "name": "Nobz"},
	"meganobz": {"id": "000000024", "name": "Meganobz"},
	"kommandos": {"id": "000000025", "name": "Kommandos"},
	"trukk": {"id": "000000026", "name": "Trukk"},
	"stormboyz": {"id": "000000027", "name": "Stormboyz"},
	"deffkoptas": {"id": "000000028", "name": "Deffkoptas"},
	"dakkajet": {"id": "000000029", "name": "Dakkajet"},
	"burna-bommer": {"id": "000000030", "name": "Burna-bommer"},
	"blitza-bommer": {"id": "000000031", "name": "Blitza-bommer"},
	"wazbom-blastajet": {"id": "000000032", "name": "Wazbom Blastajet"},
	"warbikers": {"id": "000000033", "name": "Warbikers"},
	"warbuggies": {"id": "000000036", "name": "Warbuggies"},
	"mek-gunz": {"id": "000000038", "name": "Mek Gunz"},
	"battlewagon": {"id": "000000039", "name": "Battlewagon"},
	"deff-dread": {"id": "000000040", "name": "Deff Dread"},
	"killa-kans": {"id": "000000041", "name": "Killa Kans"},
	"morkanaut": {"id": "000000042", "name": "Morkanaut"},
	"gorkanaut": {"id": "000000043", "name": "Gorkanaut"},
	"flash-gitz": {"id": "000000045", "name": "Flash Gitz"},
	"stompa": {"id": "000000046", "name": "Stompa"},
	"big-mek-with-shokk-attack-gun": {"id": "000001536", "name": "Big Mek With Shokk Attack Gun"},
	"deffkilla-wartrike": {"id": "000001537", "name": "Deffkilla Wartrike"},
	"zodgrod-wortsnagga": {"id": "000002488", "name": "Zodgrod Wortsnagga"},
	"beastboss": {"id": "000002489", "name": "Beastboss"},
	"beastboss-on-squigosaur": {"id": "000002490", "name": "Beastboss on Squigosaur"},
	"painboss": {"id": "000002491", "name": "Painboss"},
	"mozrog-skragbad": {"id": "000002493", "name": "Mozrog Skragbad"},
	"beast-snagga-boyz": {"id": "000002494", "name": "Beast Snagga Boyz"},
	"squighog-boyz": {"id": "000002496", "name": "Squighog Boyz"},
	"kill-rig": {"id": "000002497", "name": "Kill Rig"},
	"hunta-rig": {"id": "000002498", "name": "Hunta Rig"},
	"biged-bossbunka": {"id": "000002499", "name": "Big’ed Bossbunka"},
	"big-mek": {"id": "000003707", "name": "Big Mek"},
	"breaka-boyz": {"id": "000003861", "name": "Breaka Boyz"},
	"wazdakka-gutsmek": {"id": "000004221", "name": "Wazdakka Gutsmek"},
	"bannernob": {"id": "000004227", "name": "Bannernob"},
	"bigboss": {"id": "000004228", "name": "Bigboss"},
	"big-mek-dakkarig": {"id": "000004229", "name": "Big Mek Dakkarig"},
	"runtherd": {"id": "000004239", "name": "Runtherd"},
	"wartrakks": {"id": "000004240", "name": "Wartrakks"},
	"gunwagon": {"id": "000004241", "name": "Gunwagon"},
	"nazdreg": {"id": "000004242", "name": "Nazdreg"},
	"rukkatrukk-squigbuggies": {"id": "000004243", "name": "Rukkatrukk Squigbuggies"}
}

static func inventory() -> Dictionary:
	return SOURCE_SHEETS.duplicate(true)

static func profile(source: String) -> Dictionary:
	if _profile_cache.is_empty():
		_profile_cache = _load_profiles()
	if _profile_cache.has(source):
		return _profile_cache[source].duplicate(true)
	return RemainingProfiles.profile(source)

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


static func catalog() -> Dictionary:
	if _profile_cache.is_empty():
		_profile_cache = _load_profiles()
	var result: Dictionary = _profile_cache.duplicate(true)
	result.merge(RemainingProfiles.catalog(), false)
	return result

static func digest() -> String:
	return var_to_str({"id": ID, "snapshot_id": SNAPSHOT_ID, "parent_manifest_sha256": PARENT_MANIFEST_SHA256, "slice_manifest_sha256": SLICE_MANIFEST_SHA256, "source_sheets": SOURCE_SHEETS, "profiles": catalog()}).sha256_text()
