extends RefCounted
const ReferenceData = preload("res://scripts/edition_11/reference_data.gd")
## Datasheet profiles live in data/edition_11/tau_empire_reference_profiles.json (M3).
const PROFILE_TABLE_PATH := "res://data/edition_11/tau_empire_reference_profiles.json"
static var _profile_cache: Dictionary = {}

const SNAPSHOT_ID := "20261031T053336Z"
const EXPORT_UPDATED_AT := "2026-10-30T22:19:16+03:00"
const SOURCE_POLICY := "wahapedia-e11-definitive-2026-10-18"
const PARENT_MANIFEST_SHA256 := "e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef"
const SLICE_MANIFEST_SHA256 := "b42383cfadbeb274762d93cea5a95e22ae7f63c6de499d70252ad1b953fb834d"
const SLICE_CATALOG_SHA256 := "be51d42b6d2a7966db1ecc345beccf86f85d72450e5903ff5fc9835409bfffd4"
const SOURCE_BOOK_ID := "000000028"
const SOURCE_BOOK_NAME := "T’au Empire"
const SOURCE_BOOK_TYPE := "App"
const SOURCE_BOOK_VERSION := "1.2"
const SOURCE_BOOK_ERRATA_DATE := "26.08.2026 0:00:00"
const SOURCE_FILE_SHA256 := {
	"Factions": "1cf270632a8d6f385d40315187e4d7dabf9d24717e6530e72857844aee1a754a",
	"Source": "3d5fec6733a8e9a6d09bcd8681f36ef65cc4b39b82f1da093de4abc790e44151",
	"Datasheets": "2df4e2c095fcca51242439e9f8d55f1835c0b08c3e5abf45d20fc2de6bbf52b1",
	"Datasheets_abilities": "3ebe711170da75acaad4ebf7afb23d95d7804be7b5690b913d2940f18038f5e9",
	"Datasheets_keywords": "c22eab0cff60cf0d5a6f284ff218d031feb46d110434f04c5a686f3dcd6b8a2f",
	"Datasheets_models": "25a290b9f14e56cec42b118d82c7b4ce8a83d848ac0a784d659da93d9375f2c9",
	"Datasheets_options": "92f6e2f6431c9d6bd3fdcd128900526bcecc1c42038b6e828681cb760dd75fbc",
	"Datasheets_wargear": "123357a6c67599dd0da00d7e7220ffa3884ead326039ce898957012c17d7b970",
	"Datasheets_unit_composition": "8652dbcbcca4a24764ba4ec4edd03f9522e8854edd6477f205fb819f6425e936",
	"Datasheets_models_cost": "05b0346ce2a67875d0334851582b1705db303b3f3a2dcec808688e3719b45e35",
	"Datasheets_stratagems": "dae49f15ad71875e2e873531e81fbdc5753cda3d49dbcca0bcc5018e6513d2c0",
	"Datasheets_enhancements": "352c06811bdea4212a6f3c5b2aad5f41ab499f59ecf9e914324861c00fc87c5e",
	"Datasheets_detachment_abilities": "414adde4901bf75e5f383b90252ce8537879f52998dccad74a2548f63fb84456",
	"Datasheets_leader": "a71a52b49876f4058c55dd6b00eb6879b021c7eef884a44fd2842f5007deb60f",
	"Stratagems": "53a6908885ab4cf076868996db45841ab9899ffff50d4bcd92bdc7cdff07a4bf",
	"Abilities": "93cc403c503c4e63ce5b30cc94095a3d8b3f3de6a04f780f6a433c0d6fe4dcff",
	"Enhancements": "a651bd7b054a1b28860eb9034e2771db4e99649bdd8256b8057942f09b9ba146",
	"Enhancements_wargear": "3465cfebb46f621f7800fb35fdb107fd81ac24e8ab6f251558fdd6d697ae6e1a",
	"Detachment_abilities": "70fe013698025365550a9c3dfaff48c8accba6a399b05e0d5449f4953498ad90",
	"Detachments": "7199088ad0fe78a5ec00cfe787f653d92a3cc106510852febe6c01ce75199be7",
	"Detachments_chapter_dp": "714f5f72254c42bbcd5a45e0c9aecec1a7eb69bca018f1efb7d0d2e2c0de0e07",
	"Last_update": "a5aade6952965f3d43829353ed61936fd159dfb4058b329b171e439d081c33b0",
}

const SOURCE_SHEETS := {
	"commander-in-coldstar-battlesuit": {"id": "000000402", "name": "Commander In Coldstar Battlesuit"},
	"ethereal": {"id": "000000404", "name": "Ethereal"},
	"cadre-fireblade": {"id": "000000405", "name": "Cadre Fireblade"},
	"commander-farsight": {"id": "000000406", "name": "Commander Farsight"},
	"commander-shadowsun": {"id": "000000407", "name": "Commander Shadowsun"},
	"darkstrider": {"id": "000000410", "name": "Darkstrider"},
	"strike-team": {"id": "000000411", "name": "Strike Team"},
	"breacher-team": {"id": "000000412", "name": "Breacher Team"},
	"kroot-carnivores": {"id": "000000413", "name": "Kroot Carnivores"},
	"krootox-riders": {"id": "000000414", "name": "Krootox Riders"},
	"kroot-hounds": {"id": "000000415", "name": "Kroot Hounds"},
	"stealth-battlesuits": {"id": "000000417", "name": "Stealth Battlesuits"},
	"ghostkeel-battlesuit": {"id": "000000420", "name": "Ghostkeel Battlesuit"},
	"riptide-battlesuit": {"id": "000000421", "name": "Riptide Battlesuit"},
	"pathfinder-team": {"id": "000000422", "name": "Pathfinder Team"},
	"piranhas": {"id": "000000423", "name": "Piranhas"},
	"devilfish": {"id": "000000424", "name": "Devilfish"},
	"razorshark-strike-fighter": {"id": "000000425", "name": "Razorshark Strike Fighter"},
	"sun-shark-bomber": {"id": "000000426", "name": "Sun Shark Bomber"},
	"vespid-stingwings": {"id": "000000427", "name": "Vespid Stingwings"},
	"firesight-team": {"id": "000000428", "name": "Firesight Team"},
	"sky-ray-gunship": {"id": "000000430", "name": "Sky Ray Gunship"},
	"hammerhead-gunship": {"id": "000000432", "name": "Hammerhead Gunship"},
	"broadside-battlesuits": {"id": "000000433", "name": "Broadside Battlesuits"},
	"stormsurge": {"id": "000000434", "name": "Stormsurge"},
	"tidewall-droneport": {"id": "000000435", "name": "Tidewall Droneport"},
	"tidewall-shieldline": {"id": "000000436", "name": "Tidewall Shieldline"},
	"tidewall-gunrig": {"id": "000000437", "name": "Tidewall Gunrig"},
	"commander-in-enforcer-battlesuit": {"id": "000001478", "name": "Commander In Enforcer Battlesuit"},
	"kroot-farstalkers": {"id": "000002588", "name": "Kroot Farstalkers"},
	"crisis-sunforge-battlesuits": {"id": "000003699", "name": "Crisis Sunforge Battlesuits"},
	"crisis-fireknife-battlesuits": {"id": "000003700", "name": "Crisis Fireknife Battlesuits"},
	"crisis-starscythe-battlesuits": {"id": "000003701", "name": "Crisis Starscythe Battlesuits"},
	"kroot-trail-shaper": {"id": "000003702", "name": "Kroot Trail Shaper"},
	"kroot-war-shaper": {"id": "000003703", "name": "Kroot War Shaper"},
	"kroot-flesh-shaper": {"id": "000003704", "name": "Kroot Flesh Shaper"},
	"kroot-lone-spear": {"id": "000003705", "name": "Kroot Lone-Spear"},
	"krootox-rampagers": {"id": "000003706", "name": "Krootox Rampagers"},
	"the-twin-lance": {"id": "000004203", "name": "The Twin Lance"},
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
