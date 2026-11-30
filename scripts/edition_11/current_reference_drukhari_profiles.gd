extends RefCounted
## Consolidated Drukhari current App v1.2 profiles sourced strictly from the verified
## local Wahapedia 11e export slice (book 000000031, snapshot 20261031T053336Z).

const SNAPSHOT_ID := "20261031T053336Z"
const EXPORT_UPDATED_AT := "2026-10-30T22:19:16+03:00"
const SOURCE_POLICY := "wahapedia-e11-definitive-2026-10-18"
const PARENT_MANIFEST_SHA256 := "e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef"
const SLICE_MANIFEST_SHA256 := "38f8abf4e699d3e8be1eb13446b36d1810ce9ab8ce179781e22380cc98878236"
const SLICE_CATALOG_SHA256 := "05a8915131ca39b09491223d0580aac018e333a5bbd85513652a5cec4a8309af"
const SOURCE_BOOK_ID := "000000031"
const SOURCE_BOOK_NAME := "Drukhari"
const SOURCE_BOOK_VERSION := "1.2"
const SOURCE_FILE_SHA256 := {
	"Factions": "fedea514bfba4ec48ea8017872e5db84cdc3cdc45f205f911b77f357ebc1f016",
	"Source": "0527a92a1fca1a1c0f416d0a0a4813d5615ea3e1b4abf9ce3e26d4d036d8bc06",
	"Datasheets": "92db99e3168670ef1ccf4835955bb32fd03af6382a653ad855634a43163dbf5f",
	"Datasheets_abilities": "83482fe8ce243b752e0aaafbec6928fd0daf3412498fe45269305817491e6bf6",
	"Datasheets_keywords": "b1c30729c1d1f2ac3528c447bdb9810b2cec4cabc4d0025bc0f633c9512fab5b",
	"Datasheets_models": "24ef140e0a5fc1a480df818e561bf3fbaba2a32596344238d7c2a79ff69a8968",
	"Datasheets_options": "26dcd8a94a2e1eb598d76bba5236d61e6cc9c056c8810fb78b11a01812db9c82",
	"Datasheets_wargear": "f7b992166446a4f95e0a3892428f4e17af13f98f3e14d2cfe18b775239d523b9",
	"Datasheets_unit_composition": "24fb231dce578d387ab482f84d6eb80964dee10031787eb443689782f4bd9c88",
	"Datasheets_models_cost": "7033094567f153324c452b9917ce6b5e393017e7cefeeefb4517c02ce8a377cb",
	"Datasheets_stratagems": "f10911fca7e82baab0c0b3d913a67d4c742d4bc6096e5d28c27bf53779b72f0e",
	"Datasheets_enhancements": "a2e8321994adcd119b5136e19eb8de3fa0b9ab553f0f9a40ed7c3c906bb34249",
	"Datasheets_detachment_abilities": "83988bc86183921f8a1288b6ea26439f7c4e4b83ce1e77358132e1aed0106c54",
	"Datasheets_leader": "90ef09572d654697a9927bbfcfb7cea7ca093ccd781ef8d74dd1189775ee5ff5",
	"Stratagems": "1642a4fec48757859a30fe2aeae9f936004c7fc43f88ed14073b1fb13e354c7a",
	"Abilities": "a1d87c311a764e44fec0d976fafbaf76663ad735bf916a5a24a4471723e0c80a",
	"Enhancements": "86105a5d7a254a6bc8f4c0b8b08f952c9c49e1524e28345001b994caeb50da77",
	"Enhancements_wargear": "3465cfebb46f621f7800fb35fdb107fd81ac24e8ab6f251558fdd6d697ae6e1a",
	"Detachment_abilities": "98602683375afff28232078606552a5a263afb45b9f8cbc165f5e8ee3b43140b",
	"Detachments": "77903a688ae991c7df7bd6abcb105d0a803827af9c3259709e19a4e39ef012b1",
	"Detachments_chapter_dp": "714f5f72254c42bbcd5a45e0c9aecec1a7eb69bca018f1efb7d0d2e2c0de0e07",
	"Last_update": "a5aade6952965f3d43829353ed61936fd159dfb4058b329b171e439d081c33b0"
}

## Standard Drukhari Datasheets (book 000000031, 23/23); Warhammer Legends sheet
## Urien Rakarth (000000642, source 000000384) remains uncosted and excluded.
const SOURCE_SHEETS := {
	"archon": "000000634",
	"succubus": "000000639",
	"lelith-hesperax": "000000640",
	"haemonculus": "000000641",
	"drazhar": "000000643",
	"kabalite-warriors": "000000644",
	"wyches": "000000646",
	"incubi": "000000648",
	"mandrakes": "000000649",
	"wracks": "000000650",
	"raider": "000000656",
	"venom": "000000657",
	"reavers": "000000658",
	"hellions": "000000659",
	"razorwing-jetfighter": "000000660",
	"voidraven-bomber": "000000661",
	"scourges-with-heavy-weapons": "000000662",
	"talos": "000000663",
	"cronos": "000000664",
	"ravager": "000000665",
	"lady-malys": "000004155",
	"hand-of-the-archon": "000004156",
	"scourges-with-shardcarbines": "000004157"
}

static func catalog() -> Dictionary:
	var result: Dictionary = {}
	for source: String in SOURCE_SHEETS:
		result[source] = profile(source)
	return result

static func digest() -> String:
	return SLICE_MANIFEST_SHA256

static func profile(source: String) -> Dictionary:
	if source == "archon":
		var rec := _record("archon", "Archon", "000000634", "archon", {1: 80}, 1, 32.0,
			{"movement_inches": 7, "toughness": 3, "save_target": 4, "wounds": 4, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 2},
			["DRUKHARI", "INFANTRY", "KABAL", "CHARACTER", "AELDARI", "ARCHON"],
			[{"id": "splinter-pistol", "profiles": {"standard": _weapon("Splinter pistol", 12.0, 1, 2, 2, 0, 1, {"anti-infantry": 3, "assault": true, "close-quarters": true})}}],
			[{"id": "huskblade", "profiles": {"standard": _weapon("Huskblade", 0.0, 4, 2, 3, -2, 3, {"devastating-wounds": true})}}],
			["Leader", "Power from Pain", "Hatred Eternal (Pain)", "Overlord", "Devious Mastermind", "Shadowfield", "Soul Trap"],
			["leader", "power-from-pain", "hatred-eternal", "overlord", "devious-mastermind", "shadowfield", "soul-trap"], [],
			{}, {}, {}, {"blast-pistol": {"id": "blast-pistol", "profiles": {"standard": _weapon("Blast pistol", 6.0, 1, 2, 8, -3, "D3", {"close-quarters": true})}}, "agoniser": {"id": "agoniser", "profiles": {"standard": _weapon("Agoniser", 0.0, 6, 2, 3, -2, 1, {"anti-infantry": 3})}}, "master-crafted-power-weapon": {"id": "master-crafted-power-weapon", "profiles": {"standard": _weapon("Master-crafted power weapon", 0.0, 5, 2, 4, -2, 2, {})}}}, {})
		rec.source_option_descriptions = ["This model's splinter pistol can be replaced with one of the following: - 1 blast pistol - 1 soul trap", "This model’s huskblade can be replaced with one of the following: - 1 agoniser - 1 master-crafted power weapon"]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008346", "name": "Leader", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000008507", "name": "Power from Pain", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Hatred Eternal (Pain)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Overlord", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Devious Mastermind", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 6, "ability_id": "", "name": "Shadowfield", "model_role": "", "type": "Wargear", "parameter": ""},
			{"source_line": 7, "ability_id": "", "name": "Soul Trap", "model_role": "", "type": "Wargear", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "succubus":
		var rec := _record("succubus", "Succubus", "000000639", "succubus", {1: 50}, 1, 25.0,
			{"movement_inches": 8, "toughness": 3, "save_target": 6, "wounds": 4, "leadership_target": 7, "objective_control": 1, "invulnerable_target": 4},
			["DRUKHARI", "AELDARI", "CHARACTER", "WYCH CULT", "SUCCUBUS", "INFANTRY"],
			[],
			[{"id": "archite-glaive-and-agoniser", "profiles": {"standard": _weapon("Archite glaive and agoniser", 0.0, 7, 2, 3, -2, 1, {"anti-infantry": 3, "precision": true})}}],
			["Leader", "Power from Pain", "Lithe Agility (Pain)", "Storm of Blades", "Bloody Spectacle"],
			["leader", "power-from-pain", "lithe-agility", "storm-of-blades", "bloody-spectacle"], [],
			{}, {}, {}, {}, {})
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008346", "name": "Leader", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000008507", "name": "Power from Pain", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Lithe Agility (Pain)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Storm of Blades", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Bloody Spectacle", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "lelith-hesperax":
		var rec := _record("lelith-hesperax", "Lelith Hesperax", "000000640", "lelith-hesperax", {1: 80}, 1, 32.0,
			{"movement_inches": 8, "toughness": 3, "save_target": 6, "wounds": 4, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 4},
			["DRUKHARI", "INFANTRY", "WYCH CULT", "LELITH HESPERAX", "SUCCUBUS", "AELDARI", "EPIC HERO", "CHARACTER"],
			[],
			[{"id": "leliths-blades", "profiles": {"standard": _weapon("Lelith’s blades", 0.0, 8, 2, 3, -2, 1, {"anti-infantry": 2, "precision": true, "sustained-hits": 2})}}],
			["Fights First", "Leader", "Power from Pain", "Brides of Death (Pain)", "Blur of Blades", "Thrilling Spectacle"],
			["fights-first", "leader", "power-from-pain", "brides-of-death", "blur-of-blades", "thrilling-spectacle"], [],
			{}, {}, {}, {}, {})
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008340", "name": "Fights First", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000008346", "name": "Leader", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "000008507", "name": "Power from Pain", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Brides of Death (Pain)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Blur of Blades", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 6, "ability_id": "", "name": "Thrilling Spectacle", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "haemonculus":
		var rec := _record("haemonculus", "Haemonculus", "000000641", "haemonculus", {1: 50}, 1, 25.0,
			{"movement_inches": 7, "toughness": 4, "save_target": 5, "wounds": 5, "leadership_target": 7, "objective_control": 1, "invulnerable_target": 6},
			["DRUKHARI", "HAEMONCULUS", "AELDARI", "INFANTRY", "HAEMONCULUS COVENS", "CHARACTER"],
			[{"id": "stinger-pistol", "profiles": {"standard": _weapon("Stinger pistol", 12.0, 1, 2, 2, -1, "D3", {"anti-infantry": 2, "close-quarters": true, "precision": true})}}],
			[{"id": "haemonculus-tools-and-scissorhands", "profiles": {"standard": _weapon("Haemonculus tools and scissorhands", 0.0, 5, 2, 3, -1, "D3", {"anti-infantry": 2, "precision": true})}}],
			["Feel No Pain 5+", "Leader", "Power from Pain", "Fleshcraft (Pain)", "Fear Incarnate (Aura)", "Pain Adept"],
			["feel-no-pain-5", "leader", "power-from-pain", "fleshcraft", "fear-incarnate", "pain-adept"], [],
			{}, {}, {}, {}, {})
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008338", "name": "Feel No Pain", "model_role": "", "type": "Core", "parameter": "5+"},
			{"source_line": 2, "ability_id": "000008346", "name": "Leader", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "000008507", "name": "Power from Pain", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Fleshcraft (Pain)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Fear Incarnate (Aura)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 6, "ability_id": "", "name": "Pain Adept", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "drazhar":
		var rec := _record("drazhar", "Drazhar", "000000643", "drazhar", {1: 85}, 1, 40.0,
			{"movement_inches": 7, "toughness": 3, "save_target": 2, "wounds": 5, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 4},
			["DRUKHARI", "BLADES FOR HIRE", "AELDARI", "EPIC HERO", "CHARACTER", "INFANTRY", "DRAZHAR"],
			[],
			[{"id": "executioners-demiklaives", "profiles": {"single-blade": _weapon("Executioner’s demiklaives – single blade", 0.0, 6, 2, 6, -2, 3, {"devastating-wounds": true}), "dual-blades": _weapon("Executioner’s demiklaives – dual blades", 0.0, 8, 2, 5, -2, 2, {"devastating-wounds": true})}}],
			["Leader", "Power from Pain", "Master of Blades (Pain)", "Onslaught", "Silent Executioner"],
			["leader", "power-from-pain", "master-of-blades", "onslaught", "silent-executioner"], [],
			{}, {}, {}, {}, {})
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008346", "name": "Leader", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000008507", "name": "Power from Pain", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Master of Blades (Pain)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Onslaught", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Silent Executioner", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "kabalite-warriors":
		var rec := _record("kabalite-warriors", "Kabalite Warriors", "000000644", "kabalite-warriors", {10: 110}, 10, 25.0,
			{"movement_inches": 7, "toughness": 3, "save_target": 4, "wounds": 1, "leadership_target": 7, "objective_control": 2, "invulnerable_target": 6},
			["DRUKHARI", "BATTLELINE", "KABAL", "INFANTRY", "KABALITE WARRIORS", "AELDARI"],
			[{"id": "splinter-rifle", "profiles": {"standard": _weapon("Splinter rifle", 24.0, 2, 3, 2, 0, 1, {"anti-infantry": 3, "assault": true})}}],
			[{"id": "close-combat-weapon", "profiles": {"standard": _weapon("Close combat weapon", 0.0, 2, 3, 3, 0, 1, {})}}],
			["Power from Pain", "Sadistic Raiders (Pain)", "Cruel Enforcers", "Kabalite Icon", "Phantasm Grenade Launcher"],
			["power-from-pain", "sadistic-raiders", "cruel-enforcers", "kabalite-icon", "phantasm-grenade-launcher"], [],
			{}, {}, {}, {"blast-pistol": {"id": "blast-pistol", "profiles": {"standard": _weapon("Blast pistol", 6.0, 1, 3, 8, -3, "D3", {"close-quarters": true})}}, "blaster": {"id": "blaster", "profiles": {"standard": _weapon("Blaster", 18.0, 1, 3, 8, -4, "D6+1", {"assault": true})}}, "dark-lance": {"id": "dark-lance", "profiles": {"standard": _weapon("Dark lance", 36.0, 1, 4, 12, -3, "D6+2", {"heavy": true})}}, "shredder": {"id": "shredder", "profiles": {"standard": _weapon("Shredder", 18.0, "D6", 0, 6, 0, 1, {"assault": true, "torrent": true})}}, "splinter-cannon": {"id": "splinter-cannon", "profiles": {"standard": _weapon("Splinter cannon", 36.0, 3, 4, 3, -1, 2, {"anti-infantry": 3, "heavy": true, "sustained-hits": 1})}}, "splinter-pistol": {"id": "splinter-pistol", "profiles": {"standard": _weapon("Splinter pistol", 12.0, 1, 3, 2, 0, 1, {"anti-infantry": 3, "assault": true, "close-quarters": true})}}, "power-weapon": {"id": "power-weapon", "profiles": {"standard": _weapon("Power weapon", 0.0, 3, 3, 3, -2, 1, {"anti-infantry": 3})}}}, {})
		rec.source_option_descriptions = ["The Sybarite’s close combat weapon can be replaced with 1 power weapon.", "The Sybarite can be equipped with one of the following: - 1 Kabalite icon - 1 phantasm grenade launcher", "The Sybarite’s splinter rifle can be replaced with one of the following: - 1 blast pistol - 1 splinter pistol", "1 Kabalite Warrior’s splinter rifle can be replaced with 1 blaster.", "1 Kabalite Warrior’s splinter rifle can be replaced with 1 dark lance.", "1 Kabalite Warrior’s splinter rifle can be replaced with 1 shredder.", "1 Kabalite Warrior’s splinter rifle can be replaced with 1 splinter cannon."]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008507", "name": "Power from Pain", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 2, "ability_id": "", "name": "Sadistic Raiders (Pain)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Cruel Enforcers", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Kabalite Icon", "model_role": "", "type": "Wargear", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Phantasm Grenade Launcher", "model_role": "", "type": "Wargear", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "wyches":
		var rec := _record("wyches", "Wyches", "000000646", "wyches", {10: 90}, 10, 25.0,
			{"movement_inches": 8, "toughness": 3, "save_target": 6, "wounds": 1, "leadership_target": 7, "objective_control": 2, "invulnerable_target": 6, "melee_invulnerable_target": 4},
			["DRUKHARI", "WYCH CULT", "GRENADES", "BATTLELINE", "INFANTRY", "AELDARI", "WYCHES"],
			[{"id": "splinter-pistol", "profiles": {"standard": _weapon("Splinter pistol", 12.0, 1, 3, 2, 0, 1, {"anti-infantry": 3, "assault": true, "close-quarters": true})}}],
			[{"id": "hekatarii-blade", "profiles": {"standard": _weapon("Hekatarii blade", 0.0, 4, 3, 3, -1, 1, {})}}],
			["Power from Pain", "Acrobatic Gladiators (Pain)", "No Escape"],
			["power-from-pain", "acrobatic-gladiators", "no-escape"], [],
			{}, {}, {}, {"blast-pistol": {"id": "blast-pistol", "profiles": {"standard": _weapon("Blast pistol", 6.0, 1, 3, 8, -4, "D3", {"close-quarters": true})}}, "gladiatorial-weapons": {"id": "gladiatorial-weapons", "profiles": {"standard": _weapon("Gladiatorial weapons", 0.0, 5, 3, 4, -2, 1, {})}}, "power-weapon": {"id": "power-weapon", "profiles": {"standard": _weapon("Power weapon", 0.0, 5, 3, 3, -2, 1, {"anti-infantry": 3})}}}, {})
		rec.source_option_descriptions = ["The Hekatrix’s splinter pistol can be replaced with 1 blast pistol.", "The Hekatrix’s Hekatarii blade can be replaced with 1 power weapon.", "Up to 3 Wyches can each have their splinter pistol and Hekatarii blade replaced with 1 gladiatorial weapons."]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008507", "name": "Power from Pain", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 2, "ability_id": "", "name": "Acrobatic Gladiators (Pain)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "No Escape", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "incubi":
		var rec := _record("incubi", "Incubi", "000000648", "incubi", {5: 90, 10: 180}, 5, 28.5,
			{"movement_inches": 7, "toughness": 3, "save_target": 3, "wounds": 1, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 5},
			["DRUKHARI", "INCUBI", "BLADES FOR HIRE", "AELDARI", "INFANTRY"],
			[],
			[{"id": "klaive", "profiles": {"standard": _weapon("Klaive", 0.0, 3, 3, 5, -2, 2, {})}}],
			["Power from Pain", "Decapitating Strikes (Pain)", "Tormentors", "Incubi Shrine Token"],
			["power-from-pain", "decapitating-strikes", "tormentors", "incubi-shrine-token"], [],
			{}, {5: 100, 10: 190}, {}, {"demiklaives": {"id": "demiklaives", "profiles": {"single-blade": _weapon("Demiklaives – single blade", 0.0, 4, 3, 5, -2, 2, {}), "dual-blades": _weapon("Demiklaives – dual blades", 0.0, 6, 3, 4, -2, 1, {})}}}, {})
		rec.model_loadouts = [
			{"role": "klaivex", "source_model_name": "KLAIVEX", "base_size_mm": 28.5, "base_radius_inches": 28.5 / 50.8, "stats": {"movement_inches": 7, "toughness": 3, "save_target": 3, "wounds": 2, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 5}, "keywords": ["DRUKHARI", "INCUBI", "BLADES FOR HIRE", "AELDARI", "INFANTRY"], "min": 1, "max": 1},
			{"role": "incubi", "source_model_name": "INCUBI", "base_size_mm": 28.5, "base_radius_inches": 28.5 / 50.8, "stats": {"movement_inches": 7, "toughness": 3, "save_target": 3, "wounds": 1, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 5}, "keywords": ["DRUKHARI", "INCUBI", "BLADES FOR HIRE", "AELDARI", "INFANTRY"], "min": 4, "max": 9}
		]
		rec.source_option_descriptions = ["The Klaivex’s klaive can be replaced with 1 demiklaives.", "For every 5 models in this unit, it can be equipped with 1 Incubi Shrine token."]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008507", "name": "Power from Pain", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 2, "ability_id": "", "name": "Decapitating Strikes (Pain)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Tormentors", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Incubi Shrine Token", "model_role": "", "type": "Wargear", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "mandrakes":
		var rec := _record("mandrakes", "Mandrakes", "000000649", "mandrakes", {5: 80, 10: 160}, 5, 28.5,
			{"movement_inches": 8, "toughness": 3, "save_target": 7, "wounds": 1, "leadership_target": 7, "objective_control": 1, "invulnerable_target": 5},
			["DRUKHARI", "MANDRAKES", "BLADES FOR HIRE", "AELDARI", "INFANTRY"],
			[{"id": "baleblast", "profiles": {"standard": _weapon("Baleblast", 18.0, 2, 3, 5, -1, 1, {"assault": true, "devastating-wounds": true, "ignores-cover": true})}}],
			[{"id": "glimmersteel-blade", "profiles": {"standard": _weapon("Glimmersteel blade", 0.0, 3, 3, 5, -1, 1, {"devastating-wounds": true})}}],
			["Deep Strike", "Infiltrators", "Stealth", "Power from Pain", "Fade Away (Pain)", "Shade Weavers"],
			["deep-strike", "infiltrators", "stealth", "power-from-pain", "fade-away", "shade-weavers"], [],
			{}, {5: 90, 10: 170}, {}, {}, {})
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000008345", "name": "Infiltrators", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "000008337", "name": "Stealth", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 4, "ability_id": "000008507", "name": "Power from Pain", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Fade Away (Pain)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 6, "ability_id": "", "name": "Shade Weavers", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "wracks":
		var rec := _record("wracks", "Wracks", "000000650", "wracks", {5: 55, 8: 90, 10: 110}, 5, 25.0,
			{"movement_inches": 7, "toughness": 4, "save_target": 5, "wounds": 2, "leadership_target": 7, "objective_control": 2, "invulnerable_target": 6},
			["DRUKHARI", "WRACKS", "HAEMONCULUS COVENS", "AELDARI", "BATTLELINE", "INFANTRY"],
			[],
			[{"id": "twin-torturers-tools", "profiles": {"standard": _weapon("Twin torturer’s tools", 0.0, 2, 3, 4, -1, 1, {"anti-infantry": 4, "twin-linked": true})}}],
			["Power from Pain", "Experimental Enhancements (Pain)", "Torturer’s Craft"],
			["power-from-pain", "experimental-enhancements", "torturers-craft"], [],
			{}, {}, {}, {"hexrifle": {"id": "hexrifle", "profiles": {"standard": _weapon("Hexrifle", 36.0, 1, 3, 8, -2, 3, {"heavy": true, "precision": true})}}, "liquifier-gun": {"id": "liquifier-gun", "profiles": {"standard": _weapon("Liquifier gun", 12.0, "D6", 0, 4, -1, 1, {"anti-infantry": 3, "torrent": true})}}, "ossefactor": {"id": "ossefactor", "profiles": {"standard": _weapon("Ossefactor", 24.0, 1, 3, 2, -2, 2, {"anti-infantry": 4, "devastating-wounds": true})}}, "stinger-pistol": {"id": "stinger-pistol", "profiles": {"standard": _weapon("Stinger pistol", 12.0, 1, 3, 2, 0, 1, {"anti-infantry": 2, "close-quarters": true})}}, "power-weapon": {"id": "power-weapon", "profiles": {"standard": _weapon("Power weapon", 0.0, 3, 3, 5, -2, 1, {"anti-infantry": 3})}}, "torturers-tools": {"id": "torturers-tools", "profiles": {"standard": _weapon("Torturer’s tools", 0.0, 2, 3, 4, -1, 1, {"anti-infantry": 4})}}}, {})
		rec.source_option_descriptions = ["For every 5 models in this unit: - 1 model’s twin torturer’s tools can be replaced with 1 hexrifle and 1 torturer’s tool - 1 model’s twin torturer’s tools can be replaced with 1 liquifier gun and 1 torturer’s tool - 1 model’s twin torturer’s tools can be replaced with 1 ossefactor and 1 torturer’s tool - 1 model’s twin torturer’s tools can be replaced with 1 stinger pistol and 1 torturer’s tool", "The Acothyst’s twin torturer’s tools can be replaced with 1 power weapon and 1 torturer’s tool.", "If the Acothyst is not equipped with a power weapon, its torturer’s tool can be replaced with 1 power weapon."]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008507", "name": "Power from Pain", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 2, "ability_id": "", "name": "Experimental Enhancements (Pain)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Torturer’s Craft", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "raider":
		var rec := _record("raider", "Raider", "000000656", "raider", {1: 75}, 1, 60.0,
			{"movement_inches": 14, "toughness": 8, "save_target": 4, "wounds": 10, "leadership_target": 7, "objective_control": 2, "invulnerable_target": 6},
			["DRUKHARI", "RAIDER", "VEHICLE", "TRANSPORT", "DEDICATED TRANSPORT", "FRAME", "FLY", "AELDARI"],
			[{"id": "dark-lance", "profiles": {"standard": _weapon("Dark lance", 36.0, 1, 3, 12, -3, "D6+2", {})}}],
			[{"id": "bladevanes-and-chainsnares", "profiles": {"standard": _weapon("Bladevanes and chainsnares", 0.0, "D3+3", 4, 6, -1, 1, {})}}],
			["Deadly Demise D3", "Deep Strike", "Firing Deck 11", "Power from Pain", "Splinter Racks (Pain)", "Vanguard of the Dark City", "Masters of the Shadowed Sky", "Speed of the Kill", "Visions of Butchery", "Aethersails"],
			["deadly-demise-d3", "deep-strike", "firing-deck", "power-from-pain", "splinter-racks", "vanguard-of-the-dark-city"], [],
			{}, {}, {1: 85}, {"disintegrator-cannon": {"id": "disintegrator-cannon", "profiles": {"standard": _weapon("Disintegrator cannon", 36.0, 3, 3, 6, -3, 2, {})}}}, {"capacity": 11, "required_faction": "DRUKHARI", "required_keyword": "INFANTRY", "excluded_keywords": ["JUMP PACK"], "abilities": [{"name": "Firing Deck", "parameter": "11"}]})
		rec.base_size_source_note = "60mm flying base"
		rec.source_option_descriptions = ["This model’s dark lance can be replaced with 1 disintegrator cannon."]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D3"},
			{"source_line": 2, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "000008334", "name": "Firing Deck", "model_role": "", "type": "Core", "parameter": "11"},
			{"source_line": 4, "ability_id": "000008507", "name": "Power from Pain", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Splinter Racks (Pain)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 6, "ability_id": "", "name": "Vanguard of the Dark City", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 7, "ability_id": "", "name": "Masters of the Shadowed Sky", "model_role": "", "type": "Primarch", "parameter": ""},
			{"source_line": 8, "ability_id": "", "name": "Speed of the Kill", "model_role": "", "type": "Primarch", "parameter": ""},
			{"source_line": 9, "ability_id": "", "name": "Visions of Butchery", "model_role": "", "type": "Primarch", "parameter": ""},
			{"source_line": 10, "ability_id": "", "name": "Aethersails", "model_role": "", "type": "Primarch", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "venom":
		var rec := _record("venom", "Venom", "000000657", "venom", {1: 65}, 1, 60.0,
			{"movement_inches": 14, "toughness": 6, "save_target": 4, "wounds": 6, "leadership_target": 7, "objective_control": 1, "invulnerable_target": 6},
			["DRUKHARI", "AELDARI", "VENOM", "VEHICLE", "TRANSPORT", "DEDICATED TRANSPORT", "FLY", "FRAME"],
			[{"id": "splinter-cannon", "profiles": {"standard": _weapon("Splinter cannon", 36.0, 3, 3, 3, -1, 2, {"anti-infantry": 3, "sustained-hits": 1})}}, {"id": "twin-splinter-rifle", "profiles": {"standard": _weapon("Twin splinter rifle", 24.0, 2, 3, 2, 0, 1, {"anti-infantry": 3, "assault": true, "rapid-fire": 2, "twin-linked": true})}}],
			[{"id": "bladevanes", "profiles": {"standard": _weapon("Bladevanes", 0.0, 3, 4, 5, -1, 1, {})}}],
			["Deadly Demise 1", "Deep Strike", "Firing Deck 6", "Stealth", "Power from Pain", "Rapid Deployment (Pain)", "Aerialists"],
			["deadly-demise-1", "deep-strike", "firing-deck", "stealth", "power-from-pain", "rapid-deployment", "aerialists"], [],
			{}, {}, {1: 75}, {}, {"capacity": 6, "required_faction": "DRUKHARI", "required_keyword": "INFANTRY", "excluded_keywords": ["JUMP PACK"], "split_eligible": ["kabalite-warriors", "hand-of-the-archon", "wyches"], "abilities": [{"name": "Firing Deck", "parameter": "6"}]})
		rec.base_size_source_note = "60mm flying base"
		rec.source_option_descriptions = ["This model’s twin splinter rifle can be replaced with 1 splinter cannon."]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "1"},
			{"source_line": 2, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "000008334", "name": "Firing Deck", "model_role": "", "type": "Core", "parameter": "6"},
			{"source_line": 4, "ability_id": "000008337", "name": "Stealth", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 5, "ability_id": "000008507", "name": "Power from Pain", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 6, "ability_id": "", "name": "Rapid Deployment (Pain)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 7, "ability_id": "", "name": "Aerialists", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "reavers":
		var rec := _record("reavers", "Reavers", "000000658", "reavers", {3: 75, 6: 150}, 3, 32.0,
			{"movement_inches": 16, "toughness": 4, "save_target": 4, "wounds": 2, "leadership_target": 7, "objective_control": 2, "invulnerable_target": 6},
			["DRUKHARI", "REAVERS", "MOUNTED", "WYCH CULT", "FLY", "AELDARI"],
			[{"id": "splinter-pistol", "profiles": {"standard": _weapon("Splinter pistol", 12.0, 1, 3, 2, 0, 1, {"anti-infantry": 3, "assault": true, "close-quarters": true})}}, {"id": "splinter-rifle", "profiles": {"standard": _weapon("Splinter rifle", 24.0, 2, 3, 2, 0, 1, {"anti-infantry": 3, "assault": true})}}],
			[{"id": "bladevanes", "profiles": {"standard": _weapon("Bladevanes", 0.0, 4, 3, 4, -1, 1, {"lance": true})}}],
			["Power from Pain", "Matchless Swiftness (Pain)", "Eviscerating Fly-by", "Cluster Caltrops", "Grav-talon"],
			["power-from-pain", "matchless-swiftness", "eviscerating-fly-by", "cluster-caltrops", "grav-talon"], [],
			{}, {3: 85, 6: 160}, {}, {"blaster": {"id": "blaster", "profiles": {"standard": _weapon("Blaster", 18.0, 1, 3, 8, -4, "D6+1", {"assault": true})}}, "heat-lance": {"id": "heat-lance", "profiles": {"standard": _weapon("Heat lance", 18.0, 1, 3, 14, -4, "D6", {"assault": true, "melta": 3})}}}, {})
		rec.base_size_source_note = "32mm flying base"
		rec.source_option_descriptions = ["For every 3 models in this unit, 1 model’s splinter rifle can be replaced with one of the following: - 1 blaster - 1 heat lance", "For every 3 models in this unit, 1 model can be equipped with one of the following: - 1 cluster caltrops - 1 grav-talon"]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008507", "name": "Power from Pain", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 2, "ability_id": "", "name": "Matchless Swiftness (Pain)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Eviscerating Fly-by", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Cluster Caltrops", "model_role": "", "type": "Wargear", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Grav-talon", "model_role": "", "type": "Wargear", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "hellions":
		var rec := _record("hellions", "Hellions", "000000659", "hellions", {5: 90, 10: 180}, 5, 32.0,
			{"movement_inches": 14, "toughness": 4, "save_target": 4, "wounds": 2, "leadership_target": 7, "objective_control": 1, "invulnerable_target": 6},
			["DRUKHARI", "HELLIONS", "WYCH CULT", "AELDARI", "FLY", "MOUNTED"],
			[{"id": "splinter-pods", "profiles": {"standard": _weapon("Splinter pods", 18.0, 2, 3, 2, 0, 1, {"anti-infantry": 3, "assault": true, "twin-linked": true})}}],
			[{"id": "hellglaive", "profiles": {"standard": _weapon("Hellglaive", 0.0, 3, 3, 4, -1, 2, {"lance": true, "sustained-hits": 1})}}],
			["Deep Strike", "Power from Pain", "Battlefield Butchery (Pain)", "Skyboard Evasion", "Phantasm Grenade Launcher"],
			["deep-strike", "power-from-pain", "battlefield-butchery", "skyboard-evasion", "phantasm-grenade-launcher"], [],
			{}, {5: 100, 10: 190}, {}, {"splinter-pistol": {"id": "splinter-pistol", "profiles": {"standard": _weapon("Splinter pistol", 12.0, 1, 3, 2, 0, 1, {"anti-infantry": 3, "assault": true, "close-quarters": true})}}, "power-weapon": {"id": "power-weapon", "profiles": {"standard": _weapon("Power weapon", 0.0, 4, 3, 3, -2, 1, {"anti-infantry": 3, "lance": true, "sustained-hits": 1})}}, "stunclaw": {"id": "stunclaw", "profiles": {"standard": _weapon("Stunclaw", 0.0, 4, 3, 3, -1, 1, {"devastating-wounds": true, "lance": true, "precision": true})}}}, {})
		rec.base_size_source_note = "32mm flying base"
		rec.source_option_descriptions = ["The Helliarch can be equipped with 1 phantasm grenade launcher.", "The Helliarch’s hellglaive can be replaced with one of the following: - 1 splinter pistol and 1 power weapon. - 1 splinter pistol and 1 stunclaw.", "If the Helliarch is equipped with 1 splinter pistol, it can be equipped with 1 hellglaive (that model’s hellglaive cannot be replaced)."]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000008507", "name": "Power from Pain", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Battlefield Butchery (Pain)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Skyboard Evasion", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Phantasm Grenade Launcher", "model_role": "", "type": "Wargear", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "razorwing-jetfighter":
		var rec := _record("razorwing-jetfighter", "Razorwing Jetfighter", "000000660", "razorwing-jetfighter", {1: 170}, 1, 120.0,
			{"movement_inches": 0, "toughness": 8, "save_target": 4, "wounds": 10, "leadership_target": 7, "objective_control": 0, "invulnerable_target": 6},
			["DRUKHARI", "FLY", "VEHICLE", "RAZORWING JETFIGHTER", "AIRCRAFT", "AELDARI"],
			[{"id": "dark-lance", "profiles": {"standard": _weapon("Dark Lance", 36.0, 1, 3, 12, -3, "D6+2", {})}}, {"id": "dark-lance", "profiles": {"standard": _weapon("Dark Lance", 36.0, 1, 3, 12, -3, "D6+2", {})}}, {"id": "razorwing-missiles", "profiles": {"monoscythe-missiles": _weapon("Razorwing missiles – monoscythe missiles", 48.0, "D6", 3, 6, -1, 2, {"blast": true}), "neurotoxin-missiles": _weapon("Razorwing missiles – neurotoxin missiles", 48.0, "D6+3", 3, 2, 0, 1, {"anti-infantry": 2, "blast": true}), "shatterfield-missiles": _weapon("Razorwing missiles – shatterfield missiles", 48.0, "D6", 3, 7, -2, 1, {"blast": true})}}, {"id": "twin-splinter-rifle", "profiles": {"standard": _weapon("Twin splinter rifle", 24.0, 2, 3, 2, 0, 1, {"anti-infantry": 3, "assault": true, "rapid-fire": 2, "twin-linked": true})}}],
			[{"id": "bladed-wings", "profiles": {"standard": _weapon("Bladed wings", 0.0, 3, 4, 6, -1, 1, {})}}],
			["Deadly Demise D3", "Stealth", "Power from Pain", "Nowhere to Run (Pain)", "Ground Attack Craft"],
			["deadly-demise-d3", "stealth", "power-from-pain", "nowhere-to-run", "ground-attack-craft"], [],
			{}, {}, {}, {"disintegrator-cannon": {"id": "disintegrator-cannon", "profiles": {"standard": _weapon("Disintegrator cannon", 36.0, 3, 3, 6, -3, 2, {})}}, "splinter-cannon": {"id": "splinter-cannon", "profiles": {"standard": _weapon("Splinter cannon", 36.0, 3, 3, 3, -1, 2, {"anti-infantry": 3, "sustained-hits": 1})}}}, {})
		rec.base_size_source_note = "120 x 92mm flying base (120 mm circular proxy)"
		rec.aircraft = true
		rec.source_option_descriptions = ["This model’s 2 dark lances can be replaced with 2 disintegrator cannons.", "This model’s twin splinter rifle can be replaced with 1 splinter cannon."]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D3"},
			{"source_line": 2, "ability_id": "000008337", "name": "Stealth", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "000008507", "name": "Power from Pain", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Nowhere to Run (Pain)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Ground Attack Craft", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "voidraven-bomber":
		var rec := _record("voidraven-bomber", "Voidraven Bomber", "000000661", "voidraven-bomber", {1: 245}, 1, 120.0,
			{"movement_inches": 0, "toughness": 9, "save_target": 4, "wounds": 12, "leadership_target": 7, "objective_control": 0, "invulnerable_target": 6, "damaged_w": 4},
			["DRUKHARI", "AIRCRAFT", "FLY", "VOIDRAVEN BOMBER", "VEHICLE", "AELDARI"],
			[{"id": "void-lance", "profiles": {"standard": _weapon("Void lance", 36.0, 2, 3, 14, -4, "D6+2", {})}}, {"id": "void-lance", "profiles": {"standard": _weapon("Void lance", 36.0, 2, 3, 14, -4, "D6+2", {})}}],
			[{"id": "bladed-wings", "profiles": {"standard": _weapon("Bladed wings", 0.0, 3, 4, 6, -1, 1, {})}}],
			["Deadly Demise D3", "Stealth", "Power from Pain", "Nowhere to Hide (Pain)", "Void Mine"],
			["deadly-demise-d3", "stealth", "damaged-4", "power-from-pain", "nowhere-to-hide", "void-mine"], [],
			{}, {}, {}, {"dark-scythe": {"id": "dark-scythe", "profiles": {"standard": _weapon("Dark scythe", 24.0, 6, 3, 8, -4, 2, {})}}, "voidraven-missiles": {"id": "voidraven-missiles", "profiles": {"implosion-missiles": _weapon("Voidraven missiles – implosion missiles", 48.0, "D3", 3, 9, -2, 3, {"blast": true}), "shatterfield-missiles": _weapon("Voidraven missiles – shatterfield missiles", 48.0, "D6", 3, 7, -1, 1, {"blast": true})}}}, {})
		rec.base_size_source_note = "120 x 92mm flying base (120 mm circular proxy)"
		rec.aircraft = true
		rec.source_option_descriptions = ["This model can be equipped with 1 Voidraven missiles.", "This model’s 2 void lances can be replaced with 2 dark scythes."]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D3"},
			{"source_line": 2, "ability_id": "000008337", "name": "Stealth", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "000008507", "name": "Power from Pain", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Nowhere to Hide (Pain)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Void Mine", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "scourges-with-heavy-weapons":
		var rec := _record("scourges-with-heavy-weapons", "Scourges with Heavy Weapons", "000000662", "scourges-with-heavy-weapons", {5: 110}, 5, 32.0,
			{"movement_inches": 14, "toughness": 3, "save_target": 4, "wounds": 1, "leadership_target": 7, "objective_control": 1, "invulnerable_target": 5},
			["DRUKHARI", "BLADES FOR HIRE", "AELDARI", "JUMP PACK", "GRENADES", "FLY", "INFANTRY", "SCOURGES", "SCOURGES WITH HEAVY WEAPONS"],
			[{"id": "shardcarbine", "profiles": {"standard": _weapon("Shardcarbine", 18.0, 3, 3, 2, 0, 1, {"anti-infantry": 3, "assault": true})}}, {"id": "splinter-cannon", "profiles": {"standard": _weapon("Splinter cannon", 36.0, 3, 4, 3, -1, 2, {"anti-infantry": 3, "heavy": true, "sustained-hits": 1})}}],
			[{"id": "close-combat-weapon", "profiles": {"standard": _weapon("Close combat weapon", 0.0, 2, 3, 3, 0, 1, {})}}],
			["Deep Strike", "Power from Pain", "Winged Strike (Pain)", "Airborne Evasion"],
			["deep-strike", "power-from-pain", "winged-strike", "airborne-evasion"], [],
			{}, {5: 120}, {}, {"blast-pistol": {"id": "blast-pistol", "profiles": {"standard": _weapon("Blast pistol", 6.0, 1, 3, 8, -3, "D3", {"close-quarters": true})}}, "blaster": {"id": "blaster", "profiles": {"standard": _weapon("Blaster", 18.0, 1, 3, 8, -4, "D6+1", {"assault": true})}}, "dark-lance": {"id": "dark-lance", "profiles": {"standard": _weapon("Dark lance", 36.0, 1, 4, 12, -3, "D6+2", {"heavy": true})}}, "haywire-blaster": {"id": "haywire-blaster", "profiles": {"standard": _weapon("Haywire blaster", 24.0, 2, 4, 3, -1, 3, {"anti-vehicle": 4, "devastating-wounds": true, "heavy": true})}}, "heat-lance": {"id": "heat-lance", "profiles": {"standard": _weapon("Heat lance", 18.0, 1, 4, 14, -4, "D6", {"assault": true, "heavy": true, "melta": 3})}}, "shredder": {"id": "shredder", "profiles": {"standard": _weapon("Shredder", 18.0, "D6", 0, 6, 0, 1, {"assault": true, "torrent": true})}}, "splinter-pistol": {"id": "splinter-pistol", "profiles": {"standard": _weapon("Splinter pistol", 12.0, 1, 3, 2, 0, 1, {"anti-infantry": 3, "assault": true, "close-quarters": true})}}, "power-weapon": {"id": "power-weapon", "profiles": {"standard": _weapon("Power weapon", 0.0, 3, 3, 3, -2, 1, {"anti-infantry": 3})}}}, {})
		rec.wargear_costs = {"dark-lance": 5, "haywire-blaster": 5}
		rec.source_option_descriptions = ["The Solarite’s shardcarbine can be replaced with one of the following: - 1 blast pistol and 1 power weapon - 1 splinter pistol and 1 power weapon", "Any number of Scourges can each replace their splinter cannon with one of the following: - 1 blaster - 1 dark lance - 1 haywire blaster - 1 heat lance - 1 shredder"]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000008507", "name": "Power from Pain", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Winged Strike (Pain)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Airborne Evasion", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "talos":
		var rec := _record("talos", "Talos", "000000663", "talos", {1: 70, 2: 140}, 1, 60.0,
			{"movement_inches": 7, "toughness": 7, "save_target": 3, "wounds": 7, "leadership_target": 7, "objective_control": 2, "invulnerable_target": 6},
			["DRUKHARI", "MONSTER", "HAEMONCULUS COVENS", "FLY", "AELDARI", "TALOS"],
			[{"id": "twin-splinter-cannon", "profiles": {"standard": _weapon("Twin splinter cannon", 36.0, 3, 3, 3, -1, 2, {"anti-infantry": 3, "sustained-hits": 1, "twin-linked": true})}}],
			[{"id": "macro-scalpel", "profiles": {"standard": _weapon("Macro-scalpel", 0.0, 5, 3, 7, -2, 2, {})}}, {"id": "macro-scalpel", "profiles": {"standard": _weapon("Macro-scalpel", 0.0, 5, 3, 7, -2, 2, {})}}],
			["Deadly Demise 1", "Feel No Pain 5+", "Power from Pain", "Mindless Killing Machines (Pain)", "Devoted to Pain", "Torture Device"],
			["deadly-demise-1", "feel-no-pain-5", "power-from-pain", "mindless-killing-machines", "devoted-to-pain", "torture-device"], [],
			{}, {1: 80, 2: 150}, {}, {"stinger-pod": {"id": "stinger-pod", "profiles": {"standard": _weapon("Stinger pod", 24.0, "2D6", 3, 5, 0, 1, {})}}, "twin-haywire-blaster": {"id": "twin-haywire-blaster", "profiles": {"standard": _weapon("Twin haywire blaster", 24.0, 2, 3, 3, -1, 3, {"anti-vehicle": 4, "devastating-wounds": true, "twin-linked": true})}}, "twin-heat-lance": {"id": "twin-heat-lance", "profiles": {"standard": _weapon("Twin heat lance", 18.0, 1, 3, 14, -4, "D6", {"assault": true, "melta": 3, "twin-linked": true})}}, "twin-liquifier-gun": {"id": "twin-liquifier-gun", "profiles": {"standard": _weapon("Twin liquifier gun", 12.0, "D6", 0, 4, -1, 1, {"anti-infantry": 3, "torrent": true, "twin-linked": true})}}, "chain-flails": {"id": "chain-flails", "profiles": {"standard": _weapon("Chain-flails", 0.0, 8, 3, 6, -1, 1, {})}}, "talos-gauntlet": {"id": "talos-gauntlet", "profiles": {"standard": _weapon("Talos gauntlet", 0.0, 5, 4, 9, -2, 3, {})}}, "talos-ichor-injector": {"id": "talos-ichor-injector", "profiles": {"standard": _weapon("Talos ichor injector", 0.0, 1, 2, 8, -2, "D6", {"extra-attacks": true})}}}, {})
		rec.base_size_source_note = "60mm flying base"
		rec.wargear_costs = {"twin-haywire-blaster": 5}
		rec.source_option_descriptions = ["Any number of models can each replace their twin splinter cannon with one of the following: - 1 stinger pod - 1 twin haywire blaster - 1 twin heat lance", "Any number of models can each replace one of their macro-scalpels with one of the following: - 1 Talos ichor injector - 1 twin liquifier gun", "Any number of models can each replace one of their macro-scalpels with one of the following: - 1 chain flails - 1 Talos gauntlet"]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "1"},
			{"source_line": 2, "ability_id": "000008338", "name": "Feel No Pain", "model_role": "", "type": "Core", "parameter": "5+"},
			{"source_line": 3, "ability_id": "000008507", "name": "Power from Pain", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Mindless Killing Machines (Pain)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Devoted to Pain", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 6, "ability_id": "", "name": "Torture Device", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "cronos":
		var rec := _record("cronos", "Cronos", "000000664", "cronos", {1: 55, 2: 100}, 1, 60.0,
			{"movement_inches": 7, "toughness": 7, "save_target": 3, "wounds": 7, "leadership_target": 7, "objective_control": 2, "invulnerable_target": 6},
			["DRUKHARI", "MONSTER", "HAEMONCULUS COVENS", "FLY", "AELDARI", "CRONOS"],
			[{"id": "spirit-syphon", "profiles": {"standard": _weapon("Spirit syphon", 12.0, "D6", 0, 5, -1, 1, {"ignores-cover": true, "torrent": true})}}],
			[{"id": "spirit-leech-tentacles", "profiles": {"standard": _weapon("Spirit-leech tentacles", 0.0, 6, 3, 5, -1, 1, {"anti-infantry": 2})}}],
			["Deadly Demise 1", "Feel No Pain 5+", "Power from Pain", "Pain Parasite (Pain)", "Pain Engine (Aura)"],
			["deadly-demise-1", "feel-no-pain-5", "power-from-pain", "pain-parasite", "pain-engine"], [],
			{}, {}, {}, {"spirit-vortex": {"id": "spirit-vortex", "profiles": {"standard": _weapon("Spirit vortex", 18.0, "D6", 3, 5, -1, 1, {"blast": true, "ignores-cover": true})}}}, {})
		rec.base_size_source_note = "60mm flying base"
		rec.source_option_descriptions = ["Any number of models can each be equipped with 1 spirit vortex."]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "1"},
			{"source_line": 2, "ability_id": "000008338", "name": "Feel No Pain", "model_role": "", "type": "Core", "parameter": "5+"},
			{"source_line": 3, "ability_id": "000008507", "name": "Power from Pain", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Pain Parasite (Pain)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Pain Engine (Aura)", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "ravager":
		var rec := _record("ravager", "Ravager", "000000665", "ravager", {1: 110}, 1, 60.0,
			{"movement_inches": 14, "toughness": 9, "save_target": 4, "wounds": 11, "leadership_target": 7, "objective_control": 3, "invulnerable_target": 6, "damaged_w": 4},
			["DRUKHARI", "VEHICLE", "KABAL", "RAVAGER", "AELDARI", "FRAME", "FLY"],
			[{"id": "dark-lance", "profiles": {"standard": _weapon("Dark lance", 36.0, 1, 3, 12, -3, "D6+2", {})}}, {"id": "dark-lance", "profiles": {"standard": _weapon("Dark lance", 36.0, 1, 3, 12, -3, "D6+2", {})}}, {"id": "dark-lance", "profiles": {"standard": _weapon("Dark lance", 36.0, 1, 3, 12, -3, "D6+2", {})}}],
			[{"id": "bladevanes", "profiles": {"standard": _weapon("Bladevanes", 0.0, 3, 4, 6, -1, 1, {})}}],
			["Deadly Demise D3", "Deep Strike", "Power from Pain", "Agonising Suppression (Pain)", "Eradicate the Foe"],
			["deadly-demise-d3", "deep-strike", "damaged-4", "power-from-pain", "agonising-suppression", "eradicate-the-foe"], [],
			{}, {}, {}, {"disintegrator-cannon": {"id": "disintegrator-cannon", "profiles": {"standard": _weapon("Disintegrator cannon", 36.0, 3, 3, 6, -3, 2, {})}}}, {})
		rec.base_size_source_note = "60mm flying base"
		rec.wargear_costs = {"dark-lance": 5}
		rec.source_option_descriptions = ["Any number of this model’s dark lances can each be replaced with 1 disintegrator cannon."]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D3"},
			{"source_line": 2, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "000008507", "name": "Power from Pain", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Agonising Suppression (Pain)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Eradicate the Foe", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "lady-malys":
		var rec := _record("lady-malys", "Lady Malys", "000004155", "lady-malys", {1: 100}, 1, 32.0,
			{"movement_inches": 7, "toughness": 3, "save_target": 4, "wounds": 5, "leadership_target": 6, "objective_control": 2, "invulnerable_target": 4},
			["DRUKHARI", "ARCHON", "AELDARI", "CHARACTER", "INFANTRY", "KABAL", "LADY MALYS", "EPIC HERO"],
			[],
			[{"id": "ladys-blade", "profiles": {"standard": _weapon("Lady’s Blade", 0.0, 6, 2, 5, -3, 3, {"devastating-wounds": true, "hazardous": true})}}, {"id": "razor-fan", "profiles": {"standard": _weapon("Razor fan", 0.0, 6, 2, 3, 0, 1, {"extra-attacks": true})}}],
			["Feel No Pain 5+", "Leader", "Power from Pain", "Archon of the Poisoned Tongue (Pain)", "Precognisant", "Mind Like a Steel Trap (Aura)"],
			["feel-no-pain-5", "leader", "power-from-pain", "archon-of-the-poisoned-tongue", "precognisant", "mind-like-a-steel-trap"], [],
			{}, {}, {}, {}, {})
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008338", "name": "Feel No Pain", "model_role": "", "type": "Core", "parameter": "5+"},
			{"source_line": 2, "ability_id": "000008346", "name": "Leader", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "000008507", "name": "Power from Pain", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Archon of the Poisoned Tongue (Pain)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Precognisant", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 6, "ability_id": "", "name": "Mind Like a Steel Trap (Aura)", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "hand-of-the-archon":
		var rec := _record("hand-of-the-archon", "Hand of the Archon", "000004156", "hand-of-the-archon", {10: 115}, 10, 25.0,
			{"movement_inches": 7, "toughness": 3, "save_target": 4, "wounds": 1, "leadership_target": 7, "objective_control": 1, "invulnerable_target": 6},
			["DRUKHARI", "GRENADES", "AELDARI", "KABAL", "INFANTRY", "HAND OF THE ARCHON"],
			[{"id": "splinter-rifle", "profiles": {"standard": _weapon("Splinter rifle", 24.0, 2, 3, 2, 0, 1, {"anti-infantry": 3, "assault": true})}}],
			[{"id": "close-combat-weapon", "profiles": {"standard": _weapon("Close combat weapon", 0.0, 2, 3, 3, 0, 1, {})}}],
			["Scouts 7\"", "Power from Pain", "Assassins’ Poisons (Pain)", "Archon’s Will", "Kabalite Icon", "Phantasm Grenade Launcher", "Stimm-needler", "ARCHON’S RETINUE"],
			["scouts-7", "power-from-pain", "assassins-poisons", "archons-will", "kabalite-icon", "phantasm-grenade-launcher", "stimm-needler", "archons-retinue"], [],
			{}, {}, {}, {"blast-pistol": {"id": "blast-pistol", "profiles": {"standard": _weapon("Blast pistol", 6.0, 1, 3, 8, -3, "D3", {"close-quarters": true})}}, "blaster": {"id": "blaster", "profiles": {"standard": _weapon("Blaster", 18.0, 1, 3, 8, -4, "D6+1", {"assault": true})}}, "dark-lance": {"id": "dark-lance", "profiles": {"standard": _weapon("Dark lance", 36.0, 1, 4, 12, -3, "D6+2", {"heavy": true})}}, "shardcarbine": {"id": "shardcarbine", "profiles": {"standard": _weapon("Shardcarbine", 18.0, 3, 3, 2, 0, 1, {"anti-infantry": 3, "assault": true})}}, "shredder": {"id": "shredder", "profiles": {"standard": _weapon("Shredder", 18.0, "D6", 0, 6, 0, 1, {"assault": true, "torrent": true})}}, "splinter-cannon": {"id": "splinter-cannon", "profiles": {"standard": _weapon("Splinter cannon", 36.0, 3, 4, 3, -1, 2, {"anti-infantry": 3, "heavy": true, "sustained-hits": 1})}}, "splinter-pistol": {"id": "splinter-pistol", "profiles": {"standard": _weapon("Splinter pistol", 12.0, 1, 3, 2, 0, 1, {"anti-infantry": 3, "assault": true, "close-quarters": true})}}, "stinger-pistol": {"id": "stinger-pistol", "profiles": {"standard": _weapon("Stinger pistol", 12.0, 1, 3, 2, 0, 1, {"anti-infantry": 2, "close-quarters": true})}}, "pain-sculptors": {"id": "pain-sculptors", "profiles": {"standard": _weapon("Pain sculptors", 0.0, 3, 3, 4, -1, 1, {"anti-infantry": 4, "twin-linked": true})}}, "power-weapon": {"id": "power-weapon", "profiles": {"standard": _weapon("Power weapon", 0.0, 4, 3, 3, -2, 1, {"anti-infantry": 3})}}, "razorflail": {"id": "razorflail", "profiles": {"standard": _weapon("Razorflail", 0.0, 4, 3, 4, -2, 1, {})}}}, {})
		rec.source_option_descriptions = ["The Kabalite Archsybarite’s close combat weapon can be replaced with 1 power weapon.", "The Kabalite Archsybarite’s splinter rifle can be replaced with one of the following: - 1 blast pistol - 1 splinter pistol", "The Kabalite Archsybarite can be equipped with one of the following: - 1 Kabalite icon - 1 phantasm grenade launcher", "1 Kabalite Agent's splinter rifle can be replaced with one of the following: - 1 blaster - 1 shredder", "1 Kabalite Agent’s splinter rifle can be replaced with one of the following: - 1 dark lance - 1 splinter cannon", "1 Kabalite Agent’s splinter rifle can be replaced with 1 stinger pistol.", "1 Kabalite Agent’s splinter rifle can be replaced with 1 shardcarbine.", "1 Kabalite Agent’s splinter rifle can be replaced with 1 pain sculptors.", "1 Kabalite Agent’s splinter rifle can be replaced with 1 splinter pistol and 1 razorflail.", "1 Kabalite Agent equipped with a splinter rifle can be equipped with 1 stimm-needler. This model’s splinter rifle cannot be replaced."]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008344", "name": "Scouts", "model_role": "", "type": "Core", "parameter": "7\""},
			{"source_line": 2, "ability_id": "000008507", "name": "Power from Pain", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Assassins’ Poisons (Pain)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Archon’s Will", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Kabalite Icon", "model_role": "", "type": "Wargear", "parameter": ""},
			{"source_line": 6, "ability_id": "", "name": "Phantasm Grenade Launcher", "model_role": "", "type": "Wargear", "parameter": ""},
			{"source_line": 7, "ability_id": "", "name": "Stimm-needler", "model_role": "", "type": "Wargear", "parameter": ""},
			{"source_line": 8, "ability_id": "", "name": "ARCHON’S RETINUE", "model_role": "", "type": "Special (правая колонка)", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "scourges-with-shardcarbines":
		var rec := _record("scourges-with-shardcarbines", "Scourges with Shardcarbines", "000004157", "scourges-with-shardcarbines", {5: 75}, 5, 32.0,
			{"movement_inches": 14, "toughness": 3, "save_target": 4, "wounds": 1, "leadership_target": 7, "objective_control": 1, "invulnerable_target": 5},
			["DRUKHARI", "FLY", "SCOURGES WITH SHARDCARBINES", "GRENADES", "JUMP PACK", "AELDARI", "BLADES FOR HIRE", "SCOURGES", "INFANTRY"],
			[{"id": "shardcarbine", "profiles": {"standard": _weapon("Shardcarbine", 18.0, 3, 3, 2, 0, 1, {"anti-infantry": 3, "assault": true})}}],
			[{"id": "close-combat-weapon", "profiles": {"standard": _weapon("Close combat weapon", 0.0, 2, 3, 3, 0, 1, {})}}],
			["Deep Strike", "Power from Pain", "Swooping Descent (Pain)", "Murderous Crossfire"],
			["deep-strike", "power-from-pain", "swooping-descent", "murderous-crossfire"], [],
			{}, {5: 85}, {}, {"blast-pistol": {"id": "blast-pistol", "profiles": {"standard": _weapon("Blast pistol", 6.0, 1, 3, 8, -3, "D3", {"close-quarters": true})}}, "blaster": {"id": "blaster", "profiles": {"standard": _weapon("Blaster", 18.0, 1, 3, 8, -4, "D6+1", {"assault": true})}}, "shredder": {"id": "shredder", "profiles": {"standard": _weapon("Shredder", 18.0, "D6", 0, 6, 0, 1, {"assault": true, "torrent": true})}}, "splinter-pistol": {"id": "splinter-pistol", "profiles": {"standard": _weapon("Splinter pistol", 12.0, 1, 3, 2, 0, 1, {"anti-infantry": 3, "assault": true, "close-quarters": true})}}, "power-weapon": {"id": "power-weapon", "profiles": {"standard": _weapon("Power weapon", 0.0, 3, 3, 3, -2, 1, {"anti-infantry": 3})}}}, {})
		rec.source_option_descriptions = ["The Solarite’s shardcarbine can be replaced with one of the following: - 1 blast pistol and 1 power weapon - 1 splinter pistol and 1 power weapon", "1 Scourge’s shardcarbine can be replaced with one of the following: - 1 blaster - 1 shredder"]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000008507", "name": "Power from Pain", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Swooping Descent (Pain)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Murderous Crossfire", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	return {}

static func _record(source: String, display_name: String, datasheet_id: String, slug: String, costs: Dictionary, default_models: int, base_size_mm: float, stats: Dictionary, keywords: Array, ranged: Array, melee: Array, ability_names: Array, supported_rules: Array, unsupported_abilities: Array, second_plus_costs: Dictionary = {}, third_plus_costs: Dictionary = {}, fourth_plus_costs: Dictionary = {}, additional_weapons: Dictionary = {}, transport: Dictionary = {}) -> Dictionary:
	var points_val: int = int(costs[default_models]) if costs.has(default_models) else 0
	var result := {
		"name": display_name, "source_book_id": SOURCE_BOOK_ID, "source_book_version": SOURCE_BOOK_VERSION,
		"source_datasheet_id": datasheet_id, "source_snapshot_id": SNAPSHOT_ID, "source_export_updated_at": EXPORT_UPDATED_AT,
		"source_manifest_sha256": PARENT_MANIFEST_SHA256, "source_slice_manifest_sha256": SLICE_MANIFEST_SHA256,
		"source_slice_catalog_sha256": SLICE_CATALOG_SHA256, "source_file_sha256": SOURCE_FILE_SHA256.duplicate(true),
		"source_url": "https://wahapedia.ru/wh40k11ed/factions/drukhari/" + slug,
		"points_by_models": costs.duplicate(true), "construction_model_sizes": costs.keys(),
		"models": default_models, "base_size_source_mm": base_size_mm, "base_radius_inches": float(base_size_mm) / 50.8,
		"stats": stats.duplicate(true), "keywords": keywords.duplicate(), "ranged": ranged.duplicate(true), "melee": melee.duplicate(true),
		"source_ability_names": ability_names.duplicate(), "supported_rule_ids": supported_rules.duplicate(),
		"unsupported_abilities": unsupported_abilities.duplicate(), "source_scope": "Drukhari App v1.2"
	}
	if not costs.is_empty():
		result.points = points_val
	if not second_plus_costs.is_empty():
		result.second_plus_points_by_models = second_plus_costs.duplicate(true)
	if not third_plus_costs.is_empty():
		result.third_plus_points_by_models = third_plus_costs.duplicate(true)
	if not fourth_plus_costs.is_empty():
		result.fourth_plus_points_by_models = fourth_plus_costs.duplicate(true)
	if not additional_weapons.is_empty():
		result.additional_weapon_profiles = additional_weapons.duplicate(true)
	if not transport.is_empty():
		result.transport = transport.duplicate(true)
	return result

static func _weapon(label: String, range_inches: float, attacks: Variant, skill: Variant, strength: int, ap: int, damage: Variant, keywords: Dictionary) -> Dictionary:
	return {"name": label, "range_inches": range_inches, "attacks": attacks, "skill": skill, "strength": strength, "ap": ap, "damage": damage, "keywords": keywords}
