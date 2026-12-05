extends RefCounted
const ReferenceData = preload("res://scripts/edition_11/reference_data.gd")
## Datasheet profiles live in data/edition_11/aeldari_reference_profiles.json (M3).
const PROFILE_TABLE_PATH := "res://data/edition_11/aeldari_reference_profiles.json"
static var _profile_cache: Dictionary = {}

const SNAPSHOT_ID := "20261031T053336Z"
const EXPORT_UPDATED_AT := "2026-10-30T22:19:16+03:00"
const SOURCE_POLICY := "wahapedia-e11-definitive-2026-10-18"
const PARENT_MANIFEST_SHA256 := "e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef"
const SLICE_MANIFEST_SHA256 := "df9dde169a1a9f0dec7571225a05313b72991cdf5c2a693d9fd57f02530a811a"
const SLICE_CATALOG_SHA256 := "fe52b3ee9e2ebcbf2b0c4698213a5803387175df4976dd54eda85f2dd57ca3b8"
const SOURCE_BOOK_ID := "000000186"
const SOURCE_BOOK_NAME := "Aeldari"
const SOURCE_BOOK_TYPE := "Faction Pack"
const SOURCE_BOOK_VERSION := "1.4"
const SOURCE_BOOK_ERRATA_DATE := "14.10.2026 0:00:00"
const SOURCE_FILE_SHA256 := {
	"Factions": "9af9b70ebda2484e45cf210689b873196cbed0af3eb0c46040b6828b0621e33e",
	"Source": "a191d9ef23bdc062a6f7ea5cae3c0d7f766ec29b2fe63757c26b3a8eba9fa8a4",
	"Datasheets": "2d20990c0c32f9eb71bb3517ea331a33266f4f29a88e77059c3902e82b14bb19",
	"Datasheets_abilities": "16039cf9f3bf781ba3225d48d084034e126da748223aecb8f0e51d8fbe7821df",
	"Datasheets_keywords": "41c87a5a0621781388b9670648cc08331de0215093a9ac6050ed3e8a5471a484",
	"Datasheets_models": "a519634e973f8a4df4dc9fbf1f2c23651ee2b28636c97586be0c70a53b32f991",
	"Datasheets_options": "ad76d34ebc87164cf80a97598f7bbaf64c48a9ee848c411bd237ae4c6d972344",
	"Datasheets_wargear": "a71958be0aa65e267c2843a0c8bac7cb399d867d647b9784f70ef5ed744ed9a0",
	"Datasheets_unit_composition": "dd2a47fc96ad09b7fc606a4212ff207a1415859e3b9adf6fce0fb97ec3082f05",
	"Datasheets_models_cost": "c1182cf359f8758dca57750dcc8c29f39fdaa7dbe7c9980da45cda442f744624",
	"Datasheets_stratagems": "8bcfbd76766a7fde8df38fece7b9f90f04e6dd8c34f852fdc4099030bffa3538",
	"Datasheets_enhancements": "d3235bc85d73ddb66ff39a96547fad093537bc980f767af83feefc31da675132",
	"Datasheets_detachment_abilities": "52e18c04e67d26f38b2496363f7d0dede5505d70fdc2c9d55e6a9999d9ca085e",
	"Datasheets_leader": "0b02ebfd13762545b046a44f1120ab9f95c653fe0e2d27354e8fc8ab0eaf0f5e",
	"Stratagems": "d96e3bd108cac4149994c802fa049ce1087a4acfa0a86959fcec2b2adce3d012",
	"Abilities": "3c149058c40c3a4379f4d4f61ef4bdd58d9173bf53c438793f5119eba97a82d3",
	"Enhancements": "d23d5b07ef9c6948877b71701d7bbba6f9be4f7e49be47910216a6971c693c54",
	"Enhancements_wargear": "3465cfebb46f621f7800fb35fdb107fd81ac24e8ab6f251558fdd6d697ae6e1a",
	"Detachment_abilities": "e75c6cb92b28cd99237312a80841c9f83799c640b787d390f084ecf72addecfa",
	"Detachments": "828b3e18927dae6a55391219efb721346b2cc4f47a60436e59a935351cc3c722",
	"Detachments_chapter_dp": "714f5f72254c42bbcd5a45e0c9aecec1a7eb69bca018f1efb7d0d2e2c0de0e07",
	"Last_update": "a5aade6952965f3d43829353ed61936fd159dfb4058b329b171e439d081c33b0",
}

const SOURCE_SHEETS := {
	"eldrad-ulthran": {"id": "000000568", "name": "Eldrad Ulthran"},
	"asurmen": {"id": "000000571", "name": "Asurmen"},
	"jain-zar": {"id": "000000572", "name": "Jain Zar"},
	"fuegan": {"id": "000000574", "name": "Fuegan"},
	"baharroth": {"id": "000000575", "name": "Baharroth"},
	"maugan-ra": {"id": "000000576", "name": "Maugan Ra"},
	"autarch": {"id": "000000577", "name": "Autarch"},
	"avatar-of-khaine": {"id": "000000581", "name": "Avatar of Khaine"},
	"farseer": {"id": "000000582", "name": "Farseer"},
	"farseer-skyrunner": {"id": "000000583", "name": "Farseer Skyrunner"},
	"warlock-conclave": {"id": "000000584", "name": "Warlock Conclave"},
	"warlock": {"id": "000000585", "name": "Warlock"},
	"warlock-skyrunners": {"id": "000000587", "name": "Warlock Skyrunners"},
	"spiritseer": {"id": "000000588", "name": "Spiritseer"},
	"guardian-defenders": {"id": "000000589", "name": "Guardian Defenders"},
	"storm-guardians": {"id": "000000590", "name": "Storm Guardians"},
	"windriders": {"id": "000000591", "name": "Windriders"},
	"rangers": {"id": "000000592", "name": "Rangers"},
	"dire-avengers": {"id": "000000593", "name": "Dire Avengers"},
	"howling-banshees": {"id": "000000594", "name": "Howling Banshees"},
	"striking-scorpions": {"id": "000000595", "name": "Striking Scorpions"},
	"fire-dragons": {"id": "000000596", "name": "Fire Dragons"},
	"wraithguard": {"id": "000000597", "name": "Wraithguard"},
	"wraithblades": {"id": "000000598", "name": "Wraithblades"},
	"wave-serpent": {"id": "000000599", "name": "Wave Serpent"},
	"swooping-hawks": {"id": "000000600", "name": "Swooping Hawks"},
	"warp-spiders": {"id": "000000601", "name": "Warp Spiders"},
	"shining-spears": {"id": "000000602", "name": "Shining Spears"},
	"crimson-hunter": {"id": "000000603", "name": "Crimson Hunter"},
	"vypers": {"id": "000000605", "name": "Vypers"},
	"hemlock-wraithfighter": {"id": "000000606", "name": "Hemlock Wraithfighter"},
	"dark-reapers": {"id": "000000607", "name": "Dark Reapers"},
	"falcon": {"id": "000000609", "name": "Falcon"},
	"fire-prism": {"id": "000000610", "name": "Fire Prism"},
	"night-spinner": {"id": "000000611", "name": "Night Spinner"},
	"war-walkers": {"id": "000000612", "name": "War Walkers"},
	"wraithlord": {"id": "000000613", "name": "Wraithlord"},
	"wraithknight": {"id": "000000614", "name": "Wraithknight"},
	"corsair-voidreavers": {"id": "000002531", "name": "Corsair Voidreavers"},
	"corsair-voidscarred": {"id": "000002532", "name": "Corsair Voidscarred"},
	"shroud-runners": {"id": "000002533", "name": "Shroud Runners"},
	"troupe-master": {"id": "000002534", "name": "Troupe Master"},
	"shadowseer": {"id": "000002535", "name": "Shadowseer"},
	"troupe": {"id": "000002536", "name": "Troupe"},
	"death-jester": {"id": "000002537", "name": "Death Jester"},
	"solitaire": {"id": "000002538", "name": "Solitaire"},
	"skyweavers": {"id": "000002539", "name": "Skyweavers"},
	"voidweaver": {"id": "000002540", "name": "Voidweaver"},
	"starweaver": {"id": "000002541", "name": "Starweaver"},
	"yvraine": {"id": "000002542", "name": "Yvraine"},
	"the-visarch": {"id": "000002543", "name": "The Visarch"},
	"the-yncarne": {"id": "000002544", "name": "The Yncarne"},
	"autarch-wayleaper": {"id": "000002759", "name": "Autarch Wayleaper"},
	"lhykhis": {"id": "000003909", "name": "Lhykhis"},
	"d-cannon-platform": {"id": "000003910", "name": "D-cannon Platform"},
	"shadow-weaver-platform": {"id": "000003911", "name": "Shadow Weaver Platform"},
	"vibro-cannon-platform": {"id": "000003912", "name": "Vibro Cannon Platform"},
	"wraithknight-with-ghostglaive": {"id": "000003913", "name": "Wraithknight with Ghostglaive"},
	"ynnari-archon": {"id": "000003914", "name": "Ynnari Archon"},
	"ynnari-succubus": {"id": "000003915", "name": "Ynnari Succubus"},
	"ynnari-kabalite-warriors": {"id": "000003916", "name": "Ynnari Kabalite Warriors"},
	"ynnari-wyches": {"id": "000003917", "name": "Ynnari Wyches"},
	"ynnari-incubi": {"id": "000003918", "name": "Ynnari Incubi"},
	"ynnari-reavers": {"id": "000003919", "name": "Ynnari Reavers"},
	"ynnari-raider": {"id": "000003920", "name": "Ynnari Raider"},
	"ynnari-venom": {"id": "000003921", "name": "Ynnari Venom"},
	"prince-yriel": {"id": "000004193", "name": "Prince Yriel"},
	"kharseth": {"id": "000004194", "name": "Kharseth"},
	"starfangs": {"id": "000004195", "name": "Starfangs"},
	"corsair-skyreavers": {"id": "000004196", "name": "Corsair Skyreavers"},
	"dragon-knights": {"id": "000004235", "name": "Dragon Knights"},
	"leystalker": {"id": "000004236", "name": "Leystalker"},
	"stonesinger": {"id": "000004237", "name": "Stonesinger"},
	"clanblade": {"id": "000004238", "name": "Clanblade"},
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
