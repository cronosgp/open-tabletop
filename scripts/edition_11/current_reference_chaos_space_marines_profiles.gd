extends RefCounted
const ReferenceData = preload("res://scripts/edition_11/reference_data.gd")
## Datasheet profiles live in data/edition_11/chaos_space_marines_reference_profiles.json (M3).
const PROFILE_TABLE_PATH := "res://data/edition_11/chaos_space_marines_reference_profiles.json"
static var _profile_cache: Dictionary = {}

const SNAPSHOT_ID := "20261031T053336Z"
const EXPORT_UPDATED_AT := "2026-10-30T22:19:16+03:00"
const SOURCE_POLICY := "wahapedia-e11-definitive-2026-10-18"
const PARENT_MANIFEST_SHA256 := "e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef"
const SLICE_MANIFEST_SHA256 := "9f38e6abfeef617207d0f0c82c58dbf81ddcf00afc1448a356df89c9e90eb902"
const SLICE_CATALOG_SHA256 := "5c1f24c694deafa0e19e6d5a67b1075c9169a69a09e76e544097efe6e1e11151"
const SOURCE_BOOK_ID := "000000012"
const SOURCE_BOOK_NAME := "Chaos Space Marines"
const SOURCE_BOOK_TYPE := "App"
const SOURCE_BOOK_VERSION := "1.2"
const SOURCE_BOOK_ERRATA_DATE := "26.08.2026 0:00:00"
const SOURCE_FILE_SHA256 := {
	"Factions": "ad95f4be33890fd8aaece4d55459fbf7dda91686f3adba292625ba47e04924a4",
	"Source": "ef788f87842da305f66a51fae709a794b37d1c947b32846bc5aa1bcef8ebcdbe",
	"Datasheets": "39e8b2a5176809e4998eaba4d8d58386ce00cc3fc829cdbb2e0c705ef3dab80c",
	"Datasheets_abilities": "1929c9c3896588ba2f9069b6eb32211f8d9fe67b4a8501b563302834f5e65629",
	"Datasheets_keywords": "e991a5ccce6440865242ac53b746efead67c661cc089ef1fed0178e8dd622f4e",
	"Datasheets_models": "fc71ee35287e275a06799e8c1488f7382891d49afab71720c4c98e19126f2f7e",
	"Datasheets_options": "eda73951da822f9d1b71298ac5c04a0bbc873ba3fcfdc15e3c61481fa392e8d3",
	"Datasheets_wargear": "ad0e14fa6b23214321a0ba2f4f086c566abc19a2f9938e63bfc4035cec0e4459",
	"Datasheets_unit_composition": "4921b594a22de3d34740b8a413c29a9d31003f4bb197542f55181671593e1cb9",
	"Datasheets_models_cost": "ba1364d143f446d5c5460ad6d3ce81a533fb713bdb5fbdb59299cf089ee2fd5f",
	"Datasheets_stratagems": "1f0af0da4044c6b49206dc8281a918eaabc5286ceff2dd31a3ba468acbba28e8",
	"Datasheets_enhancements": "57ac69a6bd2faac67b6a23de7bed8d4e9d04e36e8575d549010b3711e5a46dab",
	"Datasheets_detachment_abilities": "886795a00cc0a85f73b8fa06a94edc3356a2118f9a76c86d6a69c6e97575f1c7",
	"Datasheets_leader": "8d178e0f5a0326fba2b42ca8880965fa7c0e768463f574b8b9ef0ceab3561507",
	"Stratagems": "a53b6ae596737cd772ac5d0f201cae4fab94c0981f0e8c0f25e23941a4ac3bee",
	"Abilities": "d09af71a64632e484252617b1cd49014fa46d98522721e761019c65ed742832f",
	"Enhancements": "483212a9e330954c875c1d3d980e132a97b78cc7570854b5b062705a7cbf31b3",
	"Enhancements_wargear": "3465cfebb46f621f7800fb35fdb107fd81ac24e8ab6f251558fdd6d697ae6e1a",
	"Detachment_abilities": "012e5bcc9f218f07fe0797f9c6a9ab09620b5f3d563959fa9167a7f71caaf4e2",
	"Detachments": "0d95ae88c3aa2d1b825b26997e33b832e9ed5209174bd30de1999807f80ca85c",
	"Detachments_chapter_dp": "714f5f72254c42bbcd5a45e0c9aecec1a7eb69bca018f1efb7d0d2e2c0de0e07",
	"Last_update": "a5aade6952965f3d43829353ed61936fd159dfb4058b329b171e439d081c33b0",
}

const SOURCE_SHEETS := {
	"abaddon-the-despoiler": {"id": "000000924", "name": "Abaddon The Despoiler"},
	"huron-blackheart": {"id": "000000925", "name": "Huron Blackheart"},
	"cypher": {"id": "000000926", "name": "Cypher"},
	"fabius-bile": {"id": "000000928", "name": "Fabius Bile"},
	"chaos-lord": {"id": "000000929", "name": "Chaos Lord"},
	"chaos-lord-in-terminator-armour": {"id": "000000930", "name": "Chaos Lord In Terminator Armour"},
	"dark-apostle": {"id": "000000936", "name": "Dark Apostle"},
	"heretic-astartes-daemon-prince": {"id": "000000937", "name": "Heretic Astartes Daemon Prince"},
	"chaos-space-marines-sorcerer": {"id": "000000938", "name": "Sorcerer"},
	"chaos-space-marines-sorcerer-in-terminator-armour": {"id": "000000939", "name": "Sorcerer In Terminator Armour"},
	"warpsmith": {"id": "000000944", "name": "Warpsmith"},
	"cultist-mob": {"id": "000000946", "name": "Cultist Mob"},
	"chaos-terminator-squad": {"id": "000000947", "name": "Chaos Terminator Squad"},
	"chosen": {"id": "000000952", "name": "Chosen"},
	"possessed": {"id": "000000953", "name": "Possessed"},
	"chaos-space-marines-helbrute": {"id": "000000954", "name": "Helbrute"},
	"chaos-space-marines-chaos-rhino": {"id": "000000956", "name": "Chaos Rhino"},
	"chaos-bikers": {"id": "000000957", "name": "Chaos Bikers"},
	"raptors": {"id": "000000958", "name": "Raptors"},
	"warp-talons": {"id": "000000959", "name": "Warp Talons"},
	"chaos-space-marines-chaos-spawn": {"id": "000000960", "name": "Chaos Spawn"},
	"chaos-space-marines-heldrake": {"id": "000000961", "name": "Heldrake"},
	"chaos-space-marines-chaos-land-raider": {"id": "000000962", "name": "Chaos Land Raider"},
	"chaos-space-marines-chaos-predator-destructor": {"id": "000000963", "name": "Chaos Predator Destructor"},
	"chaos-space-marines-chaos-vindicator": {"id": "000000964", "name": "Chaos Vindicator"},
	"obliterators": {"id": "000000965", "name": "Obliterators"},
	"havocs": {"id": "000000966", "name": "Havocs"},
	"chaos-space-marines-forgefiend": {"id": "000000967", "name": "Forgefiend"},
	"chaos-space-marines-maulerfiend": {"id": "000000968", "name": "Maulerfiend"},
	"chaos-space-marines-defiler": {"id": "000000969", "name": "Defiler"},
	"chaos-space-marines-khorne-lord-of-skulls": {"id": "000000970", "name": "Khorne Lord Of Skulls"},
	"haarken-worldclaimer": {"id": "000001556", "name": "Haarken Worldclaimer"},
	"master-of-possession": {"id": "000001581", "name": "Master Of Possession"},
	"lord-discordant-on-helstalker": {"id": "000001583", "name": "Lord Discordant On Helstalker"},
	"chaos-space-marines-master-of-executions": {"id": "000001584", "name": "Master Of Executions"},
	"venomcrawler": {"id": "000001586", "name": "Venomcrawler"},
	"noctilith-crown": {"id": "000001587", "name": "Noctilith Crown"},
	"fellgor-beastmen": {"id": "000001604", "name": "Fellgor Beastmen"},
	"dark-commune": {"id": "000002569", "name": "Dark Commune"},
	"legionaries": {"id": "000002570", "name": "Legionaries"},
	"accursed-cultists": {"id": "000002571", "name": "Accursed Cultists"},
	"chaos-space-marines-chaos-predator-annihilator": {"id": "000002572", "name": "Chaos Predator Annihilator"},
	"traitor-enforcer": {"id": "000002589", "name": "Traitor Enforcer"},
	"traitor-guardsmen-squad": {"id": "000002590", "name": "Traitor Guardsmen Squad"},
	"vashtorr-the-arkifane": {"id": "000002679", "name": "Vashtorr The Arkifane"},
	"heretic-astartes-daemon-prince-with-wings": {"id": "000002730", "name": "Heretic Astartes Daemon Prince With Wings"},
	"chaos-lord-with-jump-pack": {"id": "000003711", "name": "Chaos Lord with Jump Pack"},
	"cultist-firebrand": {"id": "000003712", "name": "Cultist Firebrand"},
	"nemesis-claw": {"id": "000003876", "name": "Nemesis Claw"},
	"masters-of-the-maelstrom": {"id": "000004190", "name": "Masters of the Maelstrom"},
	"red-corsairs-raiders": {"id": "000004191", "name": "Red Corsairs Raiders"},
	"red-corsairs-reave-captain": {"id": "000004192", "name": "Red Corsairs Reave-Captain"},
	"kravek-morne": {"id": "000004205", "name": "Kravek Morne"},
	"mutilators": {"id": "000004206", "name": "Mutilators"},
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
