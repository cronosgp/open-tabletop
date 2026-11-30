extends RefCounted

const SNAPSHOT_ID := "20261031T053336Z"
const EXPORT_UPDATED_AT := "2026-10-30T22:19:16+03:00"
const SOURCE_POLICY := "wahapedia-e11-definitive-2026-10-18"
const PARENT_MANIFEST_SHA256 := "e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef"
const SLICE_MANIFEST_SHA256 := "2c13759cbbf08eecc6970e0b4d97c23328828d163bf82243869e9049fd663c98"
const SLICE_CATALOG_SHA256 := "ed76873e6e04ca54244d8e4057b485cccf8e542058fcef488c89f4831715a29d"
const SOURCE_BOOK_ID := "000000280"
const SOURCE_BOOK_NAME := "Emperor's Children"
const SOURCE_BOOK_VERSION := "1.2"
const SOURCE_FILE_SHA256 := {
	"Factions": "a572751e7050889d3222f91e62c336879017ccdefd10f77ef2a6bddfd1668b2c",
	"Source": "314bc93a2a51a3c5bf61ee5287f02e46923cf9b1ecb3bf5783bf918cb2ecb9e7",
	"Datasheets": "4889f460b90b142a79f35f1d32191b2e9fd53b60a113c1a82f16596019e81111",
	"Datasheets_abilities": "a383b3a232eedaf00f883cd7703ebae1b19890a31034f0131a1dddb343c3773f",
	"Datasheets_keywords": "dc1c9b866e55a60a22b2de182aba7dfce04f4b7e9689df53d1ab761d17708220",
	"Datasheets_models": "3f7118d460bc78be861d278d49157566fee2024ceb12f018660afdbae024c29e",
	"Datasheets_options": "6a8cf746f54d4602479acbc963e11b12213b08ba2fe27de48ce9acf4591abb90",
	"Datasheets_wargear": "61ddb9b97f2f677abef5b9c0e696a51b8b0fad7820c92599ebcebb9d89661560",
	"Datasheets_unit_composition": "c3369bd24e5a2138864bc6ea47c9db997156a5edfbd7b3e9047e356886f7743f",
	"Datasheets_models_cost": "c68c5be81b474c64b86738201348c5456a9154ed0d38d9f6ba2f8b3aefb23354",
	"Datasheets_stratagems": "cc6bf8a3d78c4a38c82e2c433e4470c6e54b6396d8c42c85f8985a541a0ebd91",
	"Datasheets_enhancements": "7573bb98a6b68cacab1d035620ea4283eaab6e37437496d17f48ca5b8c3dd407",
	"Datasheets_detachment_abilities": "164b6fc795a66d4df74f01f6b65eebbcc2b8d6aaa019febe588e2aa6e895b6e3",
	"Datasheets_leader": "137378981dbfe145cd57981a6eb1174f4f604333f58a7e243451a6f0dacc2477",
	"Stratagems": "b04811036431fa90e29dcc89f9fd95e38312ee979bf1349a0cf92a15ba9f8c08",
	"Abilities": "0796c14ffb95d49d55fb92618360bbed921f27a67c76bc3f52b0b5ff9ef98ab2",
	"Enhancements": "6d4e72d7fcbf98c3b194e55088554847a758788f00221165d8d37e7ddbb9dd0f",
	"Enhancements_wargear": "3465cfebb46f621f7800fb35fdb107fd81ac24e8ab6f251558fdd6d697ae6e1a",
	"Detachment_abilities": "5be27f696dbf9d88baf6771f625991670430f87728fdee1fb7795eb875fb577b",
	"Detachments": "4773637b94c925f696b7131bb803ae15031705eeafc934148394c43f7dfc1761",
	"Detachments_chapter_dp": "714f5f72254c42bbcd5a45e0c9aecec1a7eb69bca018f1efb7d0d2e2c0de0e07",
	"Last_update": "a5aade6952965f3d43829353ed61936fd159dfb4058b329b171e439d081c33b0",
}

const SOURCE_SHEETS := {
	"fulgrim": {"id": "000004077", "name": "Fulgrim"},
	"lord-exultant": {"id": "000004078", "name": "Lord Exultant"},
	"tormentors": {"id": "000004079", "name": "Tormentors"},
	"infractors": {"id": "000004080", "name": "Infractors"},
	"chaos-terminators": {"id": "000004081", "name": "Chaos Terminators"},
	"chaos-land-raider": {"id": "000004082", "name": "Chaos Land Raider"},
	"lucius-the-eternal": {"id": "000004083", "name": "Lucius the Eternal"},
	"lord-kakophonist": {"id": "000004084", "name": "Lord Kakophonist"},
	"sorcerer": {"id": "000004085", "name": "Sorcerer"},
	"daemon-prince-of-slaanesh": {"id": "000004086", "name": "Daemon Prince of Slaanesh"},
	"daemon-prince-of-slaanesh-with-wings": {"id": "000004087", "name": "Daemon Prince of Slaanesh with Wings"},
	"noise-marines": {"id": "000004088", "name": "Noise Marines"},
	"flawless-blades": {"id": "000004089", "name": "Flawless Blades"},
	"chaos-spawn": {"id": "000004090", "name": "Chaos Spawn"},
	"maulerfiend": {"id": "000004091", "name": "Maulerfiend"},
	"heldrake": {"id": "000004092", "name": "Heldrake"},
	"chaos-rhino": {"id": "000004093", "name": "Chaos Rhino"},
	"shalaxi-helbane": {"id": "000004094", "name": "Shalaxi Helbane"},
	"daemonettes": {"id": "000004095", "name": "Daemonettes"},
	"fiends": {"id": "000004096", "name": "Fiends"},
	"keeper-of-secrets": {"id": "000004097", "name": "Keeper of Secrets"},
	"seekers": {"id": "000004098", "name": "Seekers"},
	"defiler": {"id": "000004208", "name": "Defiler"},
}

static func inventory() -> Dictionary:
	return SOURCE_SHEETS.duplicate(true)

static func catalog() -> Dictionary:
	var result: Dictionary = {}
	for slug: String in SOURCE_SHEETS:
		result[slug] = profile(slug)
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

static func profile(source: String) -> Dictionary:
	if source == "fulgrim":
		var rec := _record("fulgrim", "Fulgrim", "000004077", "Fulgrim", {1: 340}, 1, 130.0,
			{"movement_inches": 16, "toughness": 11, "save_target": 2, "wounds": 16, "leadership_target": 5, "objective_control": 6, "invulnerable_target": 4, "damaged_threshold": 6},
			["EMPEROR'S CHILDREN", "PRIMARCH", "SLAANESH", "CHAOS", "DAEMON", "EPIC HERO", "CHARACTER", "FULGRIM", "FLY", "MOBILE", "MONSTER"],
			[{"id": "malefic-lash", "profiles": {"standard": _weapon("Malefic lash", 12.0, 6, 2, 8, -2, 2, {"sustained-hits": 1})}}],
			[{"id": "daemonic-blades", "profiles": {"strike": _weapon("Daemonic blades – strike", 0.0, 6, 2, 14, -3, "D6+1", {"sustained-hits": 1}), "sweep": _weapon("Daemonic blades – sweep", 0.0, 12, 2, 8, -2, 2, {"sustained-hits": 1})}}, {"id": "serpentine-tail", "profiles": {"standard": _weapon("Serpentine tail", 0.0, 6, 2, 6, -1, 1, {"extra-attacks": true})}}],
			["Deadly Demise", "Deep Strike", "Thrill Seekers", "Daemonic Poisons", "Daemon Primarch of Slaanesh", "Beguiling Form", "Daemonic Speed", "Enthralling Hypnosis (Aura)", "SUPREME COMMANDER"],
			["deadly-demise-d6", "deep-strike", "thrill-seekers", "daemonic-poisons", "daemon-primarch-of-slaanesh", "beguiling-form", "daemonic-speed", "enthralling-hypnosis", "supreme-commander"], [])
		rec.damaged_w = "1-6"
		rec.max_supported_copies = 1
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D6"},
			{"source_line": 2, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "000009994", "name": "Thrill Seekers", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Daemonic Poisons", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Daemon Primarch of Slaanesh", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 6, "ability_id": "", "name": "Beguiling Form", "model_role": "", "type": "Primarch", "parameter": ""},
			{"source_line": 7, "ability_id": "", "name": "Daemonic Speed", "model_role": "", "type": "Primarch", "parameter": ""},
			{"source_line": 8, "ability_id": "", "name": "Enthralling Hypnosis (Aura)", "model_role": "", "type": "Primarch", "parameter": ""},
			{"source_line": 9, "ability_id": "", "name": "SUPREME COMMANDER", "model_role": "", "type": "Fortification", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "lord-exultant":
		var rec := _record("lord-exultant", "Lord Exultant", "000004078", "Lord-Exultant", {1: 95}, 1, 40.0,
			{"movement_inches": 7, "toughness": 5, "save_target": 3, "wounds": 5, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 4},
			["EMPEROR'S CHILDREN", "GRENADES", "CHARACTER", "LORD EXULTANT", "INFANTRY", "SLAANESH", "CHAOS"],
			[{"id": "bolt-pistol", "profiles": {"standard": _weapon("Bolt pistol", 12.0, 1, 2, 5, -1, 1, {"close-quarters": true})}}, {"id": "plasma-pistol", "profiles": {"standard": _weapon("Plasma pistol - standard", 12.0, 1, 2, 7, -2, 1, {"close-quarters": true}), "supercharge": _weapon("Plasma pistol - supercharge", 12.0, 1, 2, 8, -3, 2, {"close-quarters": true, "hazardous": true})}}],
			[{"id": "phoenix-power-spear", "profiles": {"standard": _weapon("Phoenix power spear", 0.0, 5, 2, 7, -2, 2, {"lance": true})}}, {"id": "close-combat-weapon", "profiles": {"standard": _weapon("Close combat weapon", 0.0, 6, 2, 5, 0, 1, {})}}],
			["Leader", "Thrill Seekers", "Perfectionists", "Euphoric Strikes", "LORD OF THE HOST"],
			["leader", "thrill-seekers", "perfectionists", "euphoric-strikes", "lord-of-the-host"], [],
			{}, {1: 105}, {},
			{
				"ranged": {"screamer-pistol": {"id": "screamer-pistol", "profiles": {"standard": _weapon("Screamer pistol", 12.0, 3, 2, 5, -1, 2, {"close-quarters": true, "ignores-cover": true})}}},
				"melee": {
					"master-crafted-power-sword": {"id": "master-crafted-power-sword", "profiles": {"standard": _weapon("Master-crafted power sword", 0.0, 5, 2, 5, -2, 2, {"precision": true})}},
					"power-fist": {"id": "power-fist", "profiles": {"standard": _weapon("Power fist", 0.0, 5, 2, 8, -2, 2, {})}},
					"rapture-lash": {"id": "rapture-lash", "profiles": {"standard": _weapon("Rapture lash", 0.0, 4, 2, 4, -1, 1, {"extra-attacks": true})}}
				}
			})
		rec.source_option_descriptions = [
			"This model's plasma pistol can be replaced with one of the following: - 1 power fist - 1 rapture lash",
			"This model's Phoenix power spear can be replaced with one of the following: - 1 master-crafted power sword - 1 screamer pistol"
		]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008346", "name": "Leader", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000009994", "name": "Thrill Seekers", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Perfectionists", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Euphoric Strikes", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "LORD OF THE HOST", "model_role": "", "type": "Special", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "tormentors":
		var rec := _record("tormentors", "Tormentors", "000004079", "Tormentors", {5: 85, 10: 170}, 5, 32.0,
			{"movement_inches": 7, "toughness": 5, "save_target": 3, "wounds": 2, "leadership_target": 6, "objective_control": 2, "invulnerable_target": 0},
			["EMPEROR'S CHILDREN", "SLAANESH", "CHAOS", "BATTLELINE", "INFANTRY", "GRENADES", "TORMENTORS"],
			[{"id": "boltgun", "profiles": {"standard": _weapon("Boltgun", 24.0, 2, 3, 5, -1, 1, {"precision": true})}}],
			[{"id": "close-combat-weapon", "profiles": {"standard": _weapon("Close combat weapon", 0.0, 3, 3, 5, 0, 1, {})}}],
			["Infiltrators", "Thrill Seekers", "Objective Defiled", "Icon of Excess"],
			["infiltrators", "thrill-seekers", "objective-defiled", "icon-of-excess"], [],
			{}, {}, {},
			{
				"ranged": {
					"bolt-pistol": {"id": "bolt-pistol", "profiles": {"standard": _weapon("Bolt pistol", 12.0, 1, 3, 5, -1, 1, {"close-quarters": true, "precision": true})}},
					"meltagun": {"id": "meltagun", "profiles": {"standard": _weapon("Meltagun", 12.0, 1, 3, 9, -4, "D6", {"melta": 2, "precision": true})}},
					"plasma-gun": {"id": "plasma-gun", "profiles": {"standard": _weapon("Plasma gun - standard", 24.0, 1, 3, 7, -2, 1, {"precision": true, "rapid-fire": 1}), "supercharge": _weapon("Plasma gun - supercharge", 24.0, 1, 3, 8, -3, 2, {"hazardous": true, "precision": true, "rapid-fire": 1})}},
					"plasma-pistol": {"id": "plasma-pistol", "profiles": {"standard": _weapon("Plasma pistol - standard", 12.0, 1, 3, 7, -2, 1, {"close-quarters": true, "precision": true}), "supercharge": _weapon("Plasma pistol - supercharge", 12.0, 1, 3, 8, -3, 2, {"close-quarters": true, "hazardous": true, "precision": true})}}
				},
				"melee": {
					"power-sword": {"id": "power-sword", "profiles": {"standard": _weapon("Power sword", 0.0, 4, 3, 5, -2, 1, {})}},
					"rapture-lash": {"id": "rapture-lash", "profiles": {"standard": _weapon("Rapture lash", 0.0, 6, 3, 4, -1, 1, {})}}
				}
			})
		rec.model_roles = ["1 Obsessionist", "4-9 Tormentors"]
		rec.source_option_descriptions = [
			"The Obsessionist's bolt pistol can be replaced with 1 plasma pistol.",
			"The Obsessionist's power sword can be replaced with 1 rapture lash.",
			"For every 5 models in this unit, 1 Tormentor's boltgun can be replaced with 1 meltagun.",
			"For every 5 models in this unit, 1 Tormentor's boltgun can be replaced with 1 plasma gun.",
			"1 Tormentor can be equipped with 1 icon of excess."
		]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008345", "name": "Infiltrators", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000009994", "name": "Thrill Seekers", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Objective Defiled", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Icon of Excess", "model_role": "", "type": "Wargear", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "infractors":
		var rec := _record("infractors", "Infractors", "000004080", "Infractors", {5: 95, 10: 175}, 5, 32.0,
			{"movement_inches": 7, "toughness": 5, "save_target": 3, "wounds": 2, "leadership_target": 6, "objective_control": 2, "invulnerable_target": 0},
			["EMPEROR'S CHILDREN", "CHAOS", "GRENADES", "BATTLELINE", "INFANTRY", "SLAANESH", "INFRACTORS"],
			[{"id": "bolt-pistol", "profiles": {"standard": _weapon("Bolt pistol", 12.0, 1, 3, 5, -1, 1, {"close-quarters": true})}}],
			[{"id": "duelling-sabre", "profiles": {"standard": _weapon("Duelling sabre", 0.0, 4, 3, 5, -1, 1, {"precision": true})}}],
			["Scouts 6\"", "Thrill Seekers", "Excessive Assault", "Icon of Excess"],
			["scouts-6", "thrill-seekers", "excessive-assault", "icon-of-excess"], [],
			{}, {}, {},
			{
				"ranged": {"plasma-pistol": {"id": "plasma-pistol", "profiles": {"standard": _weapon("Plasma pistol - standard", 12.0, 1, 3, 7, -2, 1, {"close-quarters": true}), "supercharge": _weapon("Plasma pistol - supercharge", 12.0, 1, 3, 8, -3, 2, {"close-quarters": true, "hazardous": true})}}},
				"melee": {
					"power-sword": {"id": "power-sword", "profiles": {"standard": _weapon("Power sword", 0.0, 4, 3, 5, -2, 1, {"precision": true})}},
					"rapture-lash": {"id": "rapture-lash", "profiles": {"standard": _weapon("Rapture lash", 0.0, 6, 3, 4, -1, 1, {"precision": true})}}
				}
			})
		rec.model_roles = ["1 Obsessionist", "4-9 Infractors"]
		rec.source_option_descriptions = [
			"The Obsessionist's bolt pistol can be replaced with 1 plasma pistol.",
			"The Obsessionist's power sword can be replaced with 1 rapture lash.",
			"1 Infractor can be equipped with 1 icon of excess."
		]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008344", "name": "Scouts", "model_role": "", "type": "Core", "parameter": "6\""},
			{"source_line": 2, "ability_id": "000009994", "name": "Thrill Seekers", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Excessive Assault", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Icon of Excess", "model_role": "", "type": "Wargear", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "chaos-terminators":
		var rec := _record("chaos-terminators", "Chaos Terminators", "000004081", "Chaos-Terminators", {5: 155}, 5, 40.0,
			{"movement_inches": 6, "toughness": 6, "save_target": 2, "wounds": 3, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 4},
			["EMPEROR'S CHILDREN", "TERMINATOR", "INFANTRY", "CHAOS", "SLAANESH", "TERMINATOR SQUAD"],
			[{"id": "combi-bolter", "profiles": {"standard": _weapon("Combi-bolter", 24.0, 2, 3, 5, -1, 1, {"rapid-fire": 2})}}],
			[{"id": "accursed-weapon", "profiles": {"standard": _weapon("Accursed weapon", 0.0, 4, 3, 5, -2, 1, {})}}],
			["Deep Strike", "Thrill Seekers", "Lethal Obsession"],
			["deep-strike", "thrill-seekers", "lethal-obsession"], [],
			{}, {}, {},
			{
				"ranged": {
					"combi-weapon": {"id": "combi-weapon", "profiles": {"standard": _weapon("Combi-weapon", 24.0, 1, 4, 5, -1, 1, {"anti-infantry": 4, "devastating-wounds": true, "rapid-fire": 1})}},
					"heavy-flamer": {"id": "heavy-flamer", "profiles": {"standard": _weapon("Heavy flamer", 12.0, "D6", 0, 5, -1, 1, {"ignores-cover": true, "torrent": true})}},
					"reaper-autocannon": {"id": "reaper-autocannon", "profiles": {"standard": _weapon("Reaper autocannon", 36.0, 4, 3, 7, -1, 1, {"devastating-wounds": true, "sustained-hits": 1})}}
				},
				"melee": {
					"chainfist": {"id": "chainfist", "profiles": {"standard": _weapon("Chainfist", 0.0, 3, 4, 8, -2, 2, {"anti-vehicle": 3})}},
					"paired-accursed-weapons": {"id": "paired-accursed-weapons", "profiles": {"standard": _weapon("Paired accursed weapons", 0.0, 5, 3, 5, -2, 1, {"twin-linked": true})}},
					"power-fist": {"id": "power-fist", "profiles": {"standard": _weapon("Power fist", 0.0, 3, 3, 8, -2, 2, {})}}
				}
			})
		rec.model_roles = ["1 Terminator Champion", "4 Chaos Terminators"]
		rec.source_option_descriptions = [
			"1 Chaos Terminator's combi-bolter can be replaced with one of the following: - 1 heavy flamer - 1 reaper autocannon",
			"Any number of models can each have their combi-bolter replaced with 1 combi-weapon.",
			"1 model's combi-bolter and accursed weapon can be replaced with 1 paired accursed weapons.",
			"Up to 3 models can each have their accursed weapon replaced with 1 power fist.",
			"1 model's accursed weapon can be replaced with 1 chainfist."
		]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000009994", "name": "Thrill Seekers", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Lethal Obsession", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "chaos-land-raider":
		var rec := _record("chaos-land-raider", "Chaos Land Raider", "000004082", "Chaos-Land-Raider", {1: 210}, 1, 150.0,
			{"movement_inches": 10, "toughness": 12, "save_target": 2, "wounds": 16, "leadership_target": 6, "objective_control": 5, "invulnerable_target": 0, "damaged_threshold": 5},
			["EMPEROR'S CHILDREN", "SMOKE", "CHAOS", "LAND RAIDER", "SLAANESH", "VEHICLE", "TRANSPORT", "FRAME"],
			[{"id": "soulshatter-lascannon", "count": 2, "profiles": {"standard": _weapon("Soulshatter lascannon", 48.0, 2, 3, 12, -3, "D6+1", {})}}, {"id": "twin-heavy-bolter", "profiles": {"standard": _weapon("Twin heavy bolter", 36.0, 3, 3, 5, -1, 2, {"sustained-hits": 1, "twin-linked": true})}}],
			[{"id": "armoured-tracks", "profiles": {"standard": _weapon("Armoured tracks", 0.0, 6, 4, 8, 0, 1, {})}}],
			["Deadly Demise", "Thrill Seekers", "Assault Ramp"],
			["deadly-demise-d6", "thrill-seekers", "assault-ramp"], [],
			{}, {1: 230}, {},
			{
				"ranged": {
					"combi-bolter": {"id": "combi-bolter", "profiles": {"standard": _weapon("Combi-bolter", 24.0, 2, 3, 5, -1, 1, {"rapid-fire": 2})}},
					"combi-weapon": {"id": "combi-weapon", "profiles": {"standard": _weapon("Combi-weapon", 24.0, 1, 4, 5, -1, 1, {"anti-infantry": 4, "devastating-wounds": true, "rapid-fire": 1})}},
					"havoc-launcher": {"id": "havoc-launcher", "profiles": {"standard": _weapon("Havoc launcher", 48.0, "D6", 3, 5, 0, 1, {"blast": 1})}}
				}
			},
			{"capacity": 14, "embark_keywords": ["EMPEROR'S CHILDREN", "INFANTRY"], "multi_slot_keywords": {"TERMINATOR": 2, "FLAWLESS BLADES": 2}, "source_text": "This model has a transport capacity of 14 Emperor's Children Infantry models. Each Terminator and Flawless Blade model takes up the space of 2 models."})
		rec.damaged_w = "1-5"
		rec.base_size_source = "Use model"
		rec.base_size_source_note = "Use model (150 mm circular proxy)"
		rec.base_geometry = "circular vehicle proxy"
		rec.geometry_scope = "Game proxy only; this vehicle's exact source footprint is outside the local geometry model."
		rec.source_option_descriptions = [
			"This model can be equipped with one of the following: - 1 combi-bolter - 1 combi-weapon",
			"This model can be equipped with 1 havoc launcher."
		]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D6"},
			{"source_line": 2, "ability_id": "000009994", "name": "Thrill Seekers", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Assault Ramp", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "lucius-the-eternal":
		var rec := _record("lucius-the-eternal", "Lucius the Eternal", "000004083", "Lucius-the-Eternal", {1: 130}, 1, 50.0,
			{"movement_inches": 8, "toughness": 6, "save_target": 2, "wounds": 6, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 4},
			["EMPEROR'S CHILDREN", "EPIC HERO", "CHARACTER", "CHAOS", "INFANTRY", "SLAANESH", "LUCIUS THE ETERNAL"],
			[],
			[{"id": "blade-of-the-laer", "profiles": {"standard": _weapon("Blade of the Laer", 0.0, 6, 2, 8, -3, 3, {"precision": true})}}, {"id": "lash-of-torment", "profiles": {"standard": _weapon("Lash of Torment", 0.0, 10, 2, 4, -1, 1, {"sustained-hits": 1})}}],
			["Feel No Pain", "Leader", "Lone Operative", "Thrill Seekers", "A Challenge Worthy of Skill", "Duellist's Hubris"],
			["feel-no-pain-5", "leader", "lone-operative", "thrill-seekers", "a-challenge-worthy-of-skill", "duellists-hubris"], [])
		rec.max_supported_copies = 1
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008338", "name": "Feel No Pain", "model_role": "", "type": "Core", "parameter": "5+"},
			{"source_line": 2, "ability_id": "000008346", "name": "Leader", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "000008336", "name": "Lone Operative", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 4, "ability_id": "000009994", "name": "Thrill Seekers", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "A Challenge Worthy of Skill", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 6, "ability_id": "", "name": "Duellist's Hubris", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "lord-kakophonist":
		var rec := _record("lord-kakophonist", "Lord Kakophonist", "000004084", "Lord-Kakophonist", {1: 70}, 1, 40.0,
			{"movement_inches": 6, "toughness": 6, "save_target": 2, "wounds": 6, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 4},
			["EMPEROR'S CHILDREN", "INFANTRY", "CHARACTER", "GRENADES", "SLAANESH", "CHAOS", "LORD KAKOPHONIST"],
			[{"id": "screamer-pistol", "profiles": {"standard": _weapon("Screamer pistol", 12.0, 3, 2, 5, -1, 2, {"close-quarters": true, "ignores-cover": true})}}],
			[{"id": "power-sword", "profiles": {"standard": _weapon("Power sword", 0.0, 6, 2, 5, -2, 1, {})}}],
			["Leader", "Thrill Seekers", "Obsessive Annunciation", "Doom Siren"],
			["leader", "thrill-seekers", "obsessive-annunciation", "doom-siren"], [],
			{}, {}, {},
			{"melee": {"close-combat-weapon": {"id": "close-combat-weapon", "profiles": {"standard": _weapon("Close combat weapon", 0.0, 6, 2, 5, 0, 1, {})}}}})
		rec.source_option_descriptions = [
			"This model's power sword can be replaced with 1 screamer pistol and 1 close combat weapon."
		]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008346", "name": "Leader", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000009994", "name": "Thrill Seekers", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Obsessive Annunciation", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Doom Siren", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "sorcerer":
		var rec := _record("sorcerer", "Sorcerer", "000004085", "Sorcerer", {1: 55}, 1, 40.0,
			{"movement_inches": 7, "toughness": 5, "save_target": 3, "wounds": 4, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 0},
			["EMPEROR'S CHILDREN", "SLAANESH", "SORCERER", "CHAOS", "GRENADES", "PSYKER", "CHARACTER", "INFANTRY"],
			[{"id": "agonising-energies", "profiles": {"witchfire": _weapon("Agonising Energies – witchfire", 18.0, "D6", 3, 5, -1, "D3", {"psychic": true}), "focused-witchfire": _weapon("Agonising Energies – focused witchfire", 18.0, "D6", 3, 6, -2, "D3", {"devastating-wounds": true, "hazardous": true, "psychic": true})}}, {"id": "bolt-pistol", "profiles": {"standard": _weapon("Bolt pistol", 12.0, 1, 3, 5, -1, 1, {"close-quarters": true})}}],
			[{"id": "force-weapon", "profiles": {"standard": _weapon("Force weapon", 0.0, 4, 3, 6, -2, "D3", {"psychic": true})}}],
			["Leader", "Thrill Seekers", "Warped Interference (Psychic)", "Wracking Agonies (Psychic)"],
			["leader", "thrill-seekers", "warped-interference", "wracking-agonies"], [])
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008346", "name": "Leader", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000009994", "name": "Thrill Seekers", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Warped Interference (Psychic)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Wracking Agonies (Psychic)", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "daemon-prince-of-slaanesh":
		var rec := _record("daemon-prince-of-slaanesh", "Daemon Prince of Slaanesh", "000004086", "Daemon-Prince-of-Slaanesh", {1: 165}, 1, 60.0,
			{"movement_inches": 10, "toughness": 10, "save_target": 2, "wounds": 10, "leadership_target": 6, "objective_control": 3, "invulnerable_target": 4},
			["EMPEROR'S CHILDREN", "DAEMON PRINCE", "DAEMON", "CHAOS", "CHARACTER", "MONSTER", "SLAANESH"],
			[{"id": "infernal-cannon", "profiles": {"standard": _weapon("Infernal cannon", 24.0, 3, 2, 5, -1, 2, {})}}],
			[{"id": "hellforged-weapons", "profiles": {"strike": _weapon("Hellforged weapons – strike", 0.0, 6, 2, 8, -2, 3, {}), "sweep": _weapon("Hellforged weapons – sweep", 0.0, 14, 2, 6, 0, 1, {})}}],
			["Deadly Demise", "Thrill Seekers", "Lord of Excess", "Excessive Vigour (Aura)", "Ecstatic Death"],
			["deadly-demise-d3", "thrill-seekers", "lord-of-excess", "excessive-vigour", "ecstatic-death"], [],
			{1: 180})
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D3"},
			{"source_line": 2, "ability_id": "000009994", "name": "Thrill Seekers", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Lord of Excess", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Excessive Vigour (Aura)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Ecstatic Death", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "daemon-prince-of-slaanesh-with-wings":
		var rec := _record("daemon-prince-of-slaanesh-with-wings", "Daemon Prince of Slaanesh with Wings", "000004087", "Daemon-Prince-of-Slaanesh-with-Wings", {1: 205}, 1, 60.0,
			{"movement_inches": 14, "toughness": 9, "save_target": 2, "wounds": 10, "leadership_target": 6, "objective_control": 3, "invulnerable_target": 4},
			["EMPEROR'S CHILDREN", "DAEMON", "CHAOS", "CHARACTER", "FLY", "MONSTER", "DAEMON PRINCE WITH WINGS", "SLAANESH"],
			[{"id": "infernal-cannon", "profiles": {"standard": _weapon("Infernal cannon", 24.0, 3, 2, 5, -1, 2, {})}}],
			[{"id": "hellforged-weapons", "profiles": {"strike": _weapon("Hellforged weapons – strike", 0.0, 6, 2, 8, -2, 3, {}), "sweep": _weapon("Hellforged weapons – sweep", 0.0, 14, 2, 6, 0, 1, {})}}],
			["Deadly Demise", "Deep Strike", "Thrill Seekers", "Daemonic Destruction", "Stimulated by Pain"],
			["deadly-demise-d3", "deep-strike", "thrill-seekers", "daemonic-destruction", "stimulated-by-pain"], [],
			{1: 225})
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D3"},
			{"source_line": 2, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "000009994", "name": "Thrill Seekers", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Daemonic Destruction", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Stimulated by Pain", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "noise-marines":
		var rec := _record("noise-marines", "Noise Marines", "000004088", "Noise-Marines", {6: 160}, 6, 40.0,
			{"movement_inches": 6, "toughness": 5, "save_target": 3, "wounds": 3, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 0},
			["EMPEROR'S CHILDREN", "INFANTRY", "SLAANESH", "NOISE MARINES", "CHAOS"],
			[{"id": "sonic-blaster", "profiles": {"standard": _weapon("Sonic blaster", 18.0, 3, 3, 5, -1, 2, {"ignores-cover": true})}}],
			[{"id": "close-combat-weapon", "profiles": {"standard": _weapon("Close combat weapon", 0.0, 3, 3, 5, 0, 1, {})}}],
			["Thrill Seekers", "Terrifying Crescendo"],
			["thrill-seekers", "terrifying-crescendo"], [],
			{}, {6: 175}, {},
			{
				"ranged": {
					"blastmaster": {"id": "blastmaster", "profiles": {"single-frequency": _weapon("Blastmaster – single frequency", 18.0, 3, 3, 10, -2, 3, {"ignores-cover": true}), "varied-frequency": _weapon("Blastmaster – varied frequency", 18.0, 6, 3, 6, -2, 1, {"ignores-cover": true})}},
					"screamer-pistol": {"id": "screamer-pistol", "profiles": {"standard": _weapon("Screamer pistol", 12.0, 3, 3, 5, -1, 2, {"close-quarters": true, "ignores-cover": true})}}
				},
				"melee": {"power-sword": {"id": "power-sword", "profiles": {"standard": _weapon("Power sword", 0.0, 4, 3, 5, -2, 1, {})}}}
			})
		rec.model_roles = ["1 Disharmonist", "5 Noise Marines"]
		rec.source_option_descriptions = [
			"The Disharmonist's sonic blaster can be replaced with 1 screamer pistol and 1 power sword.",
			"Up to 2 Noise Marines can each replace their sonic blaster with 1 blastmaster."
		]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000009994", "name": "Thrill Seekers", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 2, "ability_id": "", "name": "Terrifying Crescendo", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "flawless-blades":
		var rec := _record("flawless-blades", "Flawless Blades", "000004089", "Flawless-Blades", {3: 95, 6: 190}, 3, 40.0,
			{"movement_inches": 8, "toughness": 5, "save_target": 3, "wounds": 3, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 5},
			["EMPEROR'S CHILDREN", "INFANTRY", "GRENADES", "CHAOS", "SLAANESH", "FLAWLESS BLADES"],
			[{"id": "bolt-pistol", "profiles": {"standard": _weapon("Bolt pistol", 12.0, 1, 3, 5, -1, 1, {"close-quarters": true})}}],
			[{"id": "blissblade", "profiles": {"standard": _weapon("Blissblade", 0.0, 4, 2, 6, -3, 2, {})}}],
			["Thrill Seekers", "Daemonic Patrons"],
			["thrill-seekers", "daemonic-patrons"], [])
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000009994", "name": "Thrill Seekers", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 2, "ability_id": "", "name": "Daemonic Patrons", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "chaos-spawn":
		var rec := _record("chaos-spawn", "Chaos Spawn", "000004090", "Chaos-Spawn", {2: 70}, 2, 50.0,
			{"movement_inches": 10, "toughness": 5, "save_target": 4, "wounds": 4, "leadership_target": 7, "objective_control": 1, "invulnerable_target": 0},
			["EMPEROR'S CHILDREN", "CHAOS", "SLAANESH", "CHAOS SPAWN", "BEAST"],
			[],
			[{"id": "hideous-mutations", "profiles": {"standard": _weapon("Hideous mutations", 0.0, "D6+2", 4, 5, -1, 2, {})}}],
			["Feel No Pain", "Thrill Seekers", "Scuttling Horrors"],
			["feel-no-pain-5", "thrill-seekers", "scuttling-horrors"], [])
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008338", "name": "Feel No Pain", "model_role": "", "type": "Core", "parameter": "5+"},
			{"source_line": 2, "ability_id": "000009994", "name": "Thrill Seekers", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Scuttling Horrors", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "maulerfiend":
		var rec := _record("maulerfiend", "Maulerfiend", "000004091", "Maulerfiend", {1: 120}, 1, 120.0,
			{"movement_inches": 10, "toughness": 10, "save_target": 3, "wounds": 12, "leadership_target": 6, "objective_control": 3, "invulnerable_target": 5, "damaged_threshold": 4},
			["EMPEROR'S CHILDREN", "MAULERFIEND", "SLAANESH", "VEHICLE", "WALKER", "CHAOS", "DAEMON"],
			[],
			[{"id": "lasher-tendrils", "profiles": {"standard": _weapon("Lasher tendrils", 0.0, 6, 3, 7, -1, 1, {"extra-attacks": true})}}, {"id": "maulerfiend-fists", "profiles": {"standard": _weapon("Maulerfiend fists", 0.0, 6, 3, 14, -2, "D6+1", {})}}],
			["Deadly Demise", "Thrill Seekers", "Glutton for Punishment"],
			["deadly-demise-d3", "thrill-seekers", "glutton-for-punishment"], [],
			{}, {1: 130}, {},
			{"ranged": {"magma-cutters": {"id": "magma-cutters", "profiles": {"standard": _weapon("Magma cutters", 6.0, 2, 3, 9, -4, "D6", {"melta": 2})}}}})
		rec.damaged_w = "1-4"
		rec.base_size_source_note = "120 x 92mm (120 mm circular proxy)"
		rec.source_option_descriptions = [
			"This model's lasher tendrils can be replaced with 2 magma cutters."
		]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D3"},
			{"source_line": 2, "ability_id": "000009994", "name": "Thrill Seekers", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Glutton for Punishment", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "heldrake":
		var rec := _record("heldrake", "Heldrake", "000004092", "Heldrake", {1: 175}, 1, 120.0,
			{"movement_inches": 12, "toughness": 10, "save_target": 3, "wounds": 14, "leadership_target": 7, "objective_control": 0, "invulnerable_target": 5, "damaged_threshold": 4},
			["EMPEROR'S CHILDREN", "VEHICLE", "HELDRAKE", "SLAANESH", "DAEMON", "CHAOS", "FLY"],
			[{"id": "hades-autocannon", "profiles": {"standard": _weapon("Hades autocannon", 36.0, 6, 3, 8, -1, 2, {})}}],
			[{"id": "heldrake-claws", "profiles": {"standard": _weapon("Heldrake claws", 0.0, 5, 3, 7, -1, 2, {"anti-fly": 2, "devastating-wounds": true})}}],
			["Deadly Demise", "Hover", "Thrill Seekers", "Airborne Predator"],
			["deadly-demise-d3", "hover", "thrill-seekers", "airborne-predator"], [],
			{}, {}, {},
			{"ranged": {"baleflamer": {"id": "baleflamer", "profiles": {"standard": _weapon("Baleflamer", 12.0, "D6+3", 0, 6, -1, 2, {"ignores-cover": true, "torrent": true})}}}})
		rec.damaged_w = "1-4"
		rec.base_size_source_note = "120 x 92mm flying base (120 mm circular proxy)"
		rec.source_option_descriptions = [
			"This model's Hades autocannon can be replaced with 1 baleflamer."
		]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D3"},
			{"source_line": 2, "ability_id": "000008342", "name": "Hover", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "000009994", "name": "Thrill Seekers", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Airborne Predator", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "chaos-rhino":
		var rec := _record("chaos-rhino", "Chaos Rhino", "000004093", "Chaos-Rhino", {1: 70}, 1, 120.0,
			{"movement_inches": 12, "toughness": 9, "save_target": 3, "wounds": 10, "leadership_target": 6, "objective_control": 2, "invulnerable_target": 0},
			["EMPEROR'S CHILDREN", "RHINO", "SLAANESH", "TRANSPORT", "FRAME", "DEDICATED TRANSPORT", "SMOKE", "CHAOS", "VEHICLE"],
			[{"id": "combi-bolter", "profiles": {"standard": _weapon("Combi-bolter", 24.0, 2, 3, 5, -1, 1, {"rapid-fire": 2})}}],
			[{"id": "armoured-tracks", "profiles": {"standard": _weapon("Armoured tracks", 0.0, 3, 4, 6, 0, 1, {})}}],
			["Deadly Demise", "Firing Deck", "Thrill Seekers", "Assault Vehicle"],
			["deadly-demise-d3", "firing-deck", "thrill-seekers", "assault-vehicle"], [],
			{}, {}, {1: 80},
			{
				"ranged": {
					"combi-weapon": {"id": "combi-weapon", "profiles": {"standard": _weapon("Combi-weapon", 24.0, 1, 4, 5, -1, 1, {"anti-infantry": 4, "devastating-wounds": true, "rapid-fire": 1})}},
					"havoc-launcher": {"id": "havoc-launcher", "profiles": {"standard": _weapon("Havoc launcher", 48.0, "D6", 3, 5, 0, 1, {"blast": 1})}}
				}
			},
			{"capacity": 12, "firing_deck": 2, "embark_keywords": ["EMPEROR'S CHILDREN", "INFANTRY"], "excluded_keywords": ["TERMINATOR", "FLAWLESS BLADES"], "source_text": "This model has a transport capacity of 12 Emperor's Children Infantry models (excluding TERMINATOR and Flawless Blade models)."})
		rec.base_size_source = "Use model"
		rec.base_size_source_note = "Use model (120 mm circular proxy)"
		rec.base_geometry = "circular vehicle proxy"
		rec.geometry_scope = "Game proxy only; this vehicle's exact source footprint is outside the local geometry model."
		rec.source_option_descriptions = [
			"This model can be equipped with one of the following: - 1 combi-bolter - 1 combi-weapon",
			"This model can be equipped with 1 havoc launcher or can replace 1 combi-bolter with 1 havoc launcher."
		]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D3"},
			{"source_line": 2, "ability_id": "000008334", "name": "Firing Deck", "model_role": "", "type": "Core", "parameter": "2"},
			{"source_line": 3, "ability_id": "000009994", "name": "Thrill Seekers", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Assault Vehicle", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "shalaxi-helbane":
		var rec := _record("shalaxi-helbane", "Shalaxi Helbane", "000004094", "Shalaxi-Helbane", {1: 315}, 1, 100.0,
			{"movement_inches": 14, "toughness": 10, "save_target": 3, "wounds": 20, "leadership_target": 6, "objective_control": 5, "invulnerable_target": 4, "damaged_threshold": 7},
			["LEGIONS OF EXCESS", "SHALAXI HELBANE", "SUMMONED", "DAEMON", "CHAOS", "PSYKER", "EPIC HERO", "CHARACTER", "MONSTER", "SLAANESH"],
			[{"id": "lash-of-slaanesh", "profiles": {"standard": _weapon("Lash of Slaanesh", 12.0, 6, 2, 6, -1, 2, {"assault": true})}}, {"id": "pavane-of-slaanesh", "profiles": {"witchfire": _weapon("Pavane of Slaanesh – witchfire", 18.0, "D6", 2, 9, -1, "D3", {"devastating-wounds": true, "psychic": true}), "focused-witchfire": _weapon("Pavane of Slaanesh – focused witchfire", 18.0, "D6", 2, 9, -2, "D3", {"devastating-wounds": true, "hazardous": true, "psychic": true, "sustained-hits": 3})}}],
			[{"id": "snapping-claws", "profiles": {"standard": _weapon("Snapping claws", 0.0, 4, 2, 6, -2, 3, {"devastating-wounds": true, "extra-attacks": true})}}, {"id": "soulpiercer", "profiles": {"standard": _weapon("Soulpiercer", 0.0, 6, 2, 12, -3, "D6+2", {"precision": true})}}],
			["Deadly Demise", "Deep Strike", "Pact of Excess", "No Prey Can Evade", "Monarch of the Hunt"],
			["deadly-demise-d6", "deep-strike", "pact-of-excess", "no-prey-can-evade", "monarch-of-the-hunt"], [])
		rec.damaged_w = "1-7"
		rec.max_supported_copies = 1
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D6"},
			{"source_line": 2, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "000009995", "name": "Pact of Excess", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "No Prey Can Evade", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Monarch of the Hunt", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "daemonettes":
		var rec := _record("daemonettes", "Daemonettes", "000004095", "Daemonettes", {10: 100}, 10, 25.0,
			{"movement_inches": 9, "toughness": 3, "save_target": 7, "wounds": 1, "leadership_target": 7, "objective_control": 1, "invulnerable_target": 5},
			["LEGIONS OF EXCESS", "INFANTRY", "DAEMONETTES", "SLAANESH", "SUMMONED", "DAEMON", "CHAOS", "BATTLELINE"],
			[],
			[{"id": "slashing-claws", "profiles": {"standard": _weapon("Slashing claws", 0.0, 3, 3, 4, -1, 1, {"devastating-wounds": true})}}],
			["Deep Strike", "Fights First", "Pact of Excess", "Horrifying Beauty", "Daemonic Icon", "Instrument of Chaos"],
			["deep-strike", "fights-first", "pact-of-excess", "horrifying-beauty", "daemonic-icon", "instrument-of-chaos"], [])
		rec.model_roles = ["1 Alluress", "9 Daemonettes"]
		rec.source_option_descriptions = [
			"1 Daemonette that is not equipped with a daemonic icon can be equipped with 1 instrument of Chaos.",
			"1 Daemonette that is not equipped with an instrument of Chaos can be equipped with 1 daemonic icon."
		]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000008340", "name": "Fights First", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "000009995", "name": "Pact of Excess", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Horrifying Beauty", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Daemonic Icon", "model_role": "", "type": "Wargear", "parameter": ""},
			{"source_line": 6, "ability_id": "", "name": "Instrument of Chaos", "model_role": "", "type": "Wargear", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "fiends":
		var rec := _record("fiends", "Fiends", "000004096", "Fiends", {3: 90, 6: 190}, 3, 75.0,
			{"movement_inches": 12, "toughness": 5, "save_target": 7, "wounds": 4, "leadership_target": 7, "objective_control": 2, "invulnerable_target": 5},
			["LEGIONS OF EXCESS", "SUMMONED", "SLAANESH", "FIENDS", "DAEMON", "CHAOS", "BEAST"],
			[],
			[{"id": "barbed-tail-and-dissecting-claws", "profiles": {"standard": _weapon("Barbed tail and dissecting claws", 0.0, 5, 3, 5, -2, 2, {"devastating-wounds": true})}}],
			["Deep Strike", "Pact of Excess", "Soporific Musk"],
			["deep-strike", "pact-of-excess", "soporific-musk"], [])
		rec.model_roles = ["1 Blissbringer", "2-5 Fiends"]
		rec.base_size_source_note = "75 x 42mm (75 mm circular proxy)"
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000009995", "name": "Pact of Excess", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Soporific Musk", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "keeper-of-secrets":
		var rec := _record("keeper-of-secrets", "Keeper of Secrets", "000004097", "Keeper-of-Secrets", {1: 265}, 1, 100.0,
			{"movement_inches": 14, "toughness": 10, "save_target": 5, "wounds": 18, "leadership_target": 6, "objective_control": 5, "invulnerable_target": 4, "damaged_threshold": 6},
			["LEGIONS OF EXCESS", "MONSTER", "CHARACTER", "PSYKER", "CHAOS", "SLAANESH", "KEEPER OF SECRETS", "SUMMONED", "DAEMON"],
			[{"id": "phantasmagoria", "profiles": {"witchfire": _weapon("Phantasmagoria – witchfire", 18.0, 6, 2, 6, -2, 1, {"devastating-wounds": true, "psychic": true}), "focused-witchfire": _weapon("Phantasmagoria – focused witchfire", 18.0, 9, 2, 6, -2, 1, {"devastating-wounds": true, "hazardous": true, "psychic": true})}}],
			[{"id": "snapping-claws", "profiles": {"standard": _weapon("Snapping claws", 0.0, 4, 2, 6, -2, 3, {"devastating-wounds": true, "extra-attacks": true})}}, {"id": "witstealer-sword", "profiles": {"standard": _weapon("Witstealer sword", 0.0, 6, 2, 8, -2, 3, {})}}],
			["Deadly Demise", "Deep Strike", "Pact of Excess", "Daemon Lord of Slaanesh (Aura)", "Mesmerising Form", "Shining Aegis"],
			["deadly-demise-d6", "deep-strike", "pact-of-excess", "daemon-lord-of-slaanesh", "mesmerising-form", "shining-aegis"], [],
			{}, {1: 280}, {},
			{
				"ranged": {"living-whip": {"id": "living-whip", "profiles": {"standard": _weapon("Living whip", 12.0, 6, 2, 6, -1, 2, {"assault": true})}}},
				"melee": {"ritual-knife": {"id": "ritual-knife", "profiles": {"standard": _weapon("Ritual knife", 0.0, 3, 2, 6, -2, 2, {"extra-attacks": true})}}}
			})
		rec.damaged_w = "1-6"
		rec.source_option_descriptions = [
			"This model can be equipped with one of the following: - living whip - ritual knife - shining aegis"
		]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D6"},
			{"source_line": 2, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "000009995", "name": "Pact of Excess", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Daemon Lord of Slaanesh (Aura)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Mesmerising Form", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 6, "ability_id": "", "name": "Shining Aegis", "model_role": "", "type": "Wargear", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "seekers":
		var rec := _record("seekers", "Seekers", "000004098", "Seekers", {5: 85, 10: 155}, 5, 60.0,
			{"movement_inches": 14, "toughness": 4, "save_target": 7, "wounds": 2, "leadership_target": 7, "objective_control": 1, "invulnerable_target": 5},
			["LEGIONS OF EXCESS", "SEEKERS", "MOUNTED", "CHAOS", "DAEMON", "SUMMONED", "SLAANESH"],
			[],
			[{"id": "lashing-tongue", "profiles": {"standard": _weapon("Lashing tongue", 0.0, 2, 4, 4, 0, 1, {"extra-attacks": true, "lethal-hits": true})}}, {"id": "slashing-claws", "profiles": {"standard": _weapon("Slashing claws", 0.0, 3, 3, 4, -1, 1, {"devastating-wounds": true})}}],
			["Deep Strike", "Scouts 9\"", "Pact of Excess", "Unholy Speed", "Daemonic Icon", "Instrument of Chaos"],
			["deep-strike", "scouts-9", "pact-of-excess", "unholy-speed", "daemonic-icon", "instrument-of-chaos"], [])
		rec.model_roles = ["1 Heartseeker", "4-9 Seekers"]
		rec.base_size_source_note = "60 x 35.5mm (60 mm circular proxy)"
		rec.source_option_descriptions = [
			"1 Seeker that is not equipped with a daemonic icon can be equipped with 1 instrument of Chaos.",
			"1 Seeker that is not equipped with an instrument of Chaos can be equipped with 1 daemonic icon."
		]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000008344", "name": "Scouts", "model_role": "", "type": "Core", "parameter": "9\""},
			{"source_line": 3, "ability_id": "000009995", "name": "Pact of Excess", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Unholy Speed", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Daemonic Icon", "model_role": "", "type": "Wargear", "parameter": ""},
			{"source_line": 6, "ability_id": "", "name": "Instrument of Chaos", "model_role": "", "type": "Wargear", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "defiler":
		var rec := _record("defiler", "Defiler", "000004208", "Defiler", {1: 300}, 1, 160.0,
			{"movement_inches": 12, "toughness": 11, "save_target": 3, "wounds": 18, "leadership_target": 6, "objective_control": 5, "invulnerable_target": 5, "damaged_threshold": 6},
			["EMPEROR'S CHILDREN", "DEFILER", "DAEMON", "SLAANESH", "CHAOS", "WALKER", "VEHICLE"],
			[
				{"id": "hades-battle-cannon", "profiles": {"standard": _weapon("Hades battle cannon", 48.0, "D6+3", 3, 10, -1, 3, {"blast": 1})}},
				{"id": "excruciator-cannon", "count": 2, "profiles": {"standard": _weapon("Excruciator cannon", 36.0, 6, 3, 6, -1, 2, {})}},
				{"id": "heavy-missile-launcher", "profiles": {"krak": _weapon("Heavy missile launcher – krak", 48.0, 2, 3, 10, -2, "D6+1", {}), "frag": _weapon("Heavy missile launcher – frag", 48.0, "2D6", 3, 5, -1, 1, {"blast": 1})}},
				{"id": "heavy-baleflamer", "profiles": {"standard": _weapon("Heavy baleflamer", 12.0, "D6+3", 0, 7, -2, 2, {"ignores-cover": true, "torrent": true})}}
			],
			[{"id": "shearing-claws", "profiles": {"strike": _weapon("Shearing claws – strike", 0.0, 5, 3, 16, -3, "D6+1", {"precision": true}), "sweep": _weapon("Shearing claws – sweep", 0.0, 10, 3, 6, -2, 1, {})}}],
			["Deadly Demise", "Thrill Seekers", "Scuttling Walker", "Revel in Desecration"],
			["deadly-demise-d6", "thrill-seekers", "scuttling-walker", "revel-in-desecration"], [],
			{1: 350}, {}, {},
			{
				"ranged": {
					"ectoplasma-destructor": {"id": "ectoplasma-destructor", "profiles": {"standard": _weapon("Ectoplasma destructor", 36.0, "D6", 3, 12, -3, 3, {"blast": 1})}},
					"magma-cutters": {"id": "magma-cutters", "profiles": {"standard": _weapon("Magma cutters", 12.0, 2, 3, 9, -4, "D6", {"melta": 2})}},
					"hades-lascannon": {"id": "hades-lascannon", "profiles": {"standard": _weapon("Hades lascannon", 48.0, 2, 3, 12, -3, "D6+1", {})}},
					"heavy-reaper-autocannon": {"id": "heavy-reaper-autocannon", "profiles": {"standard": _weapon("Heavy reaper autocannon", 48.0, 4, 3, 9, -1, 3, {"devastating-wounds": true, "sustained-hits": 1})}}
				},
				"melee": {"electroscourge": {"id": "electroscourge", "profiles": {"standard": _weapon("Electroscourge", 0.0, 5, 3, 12, -2, 2, {"extra-attacks": true, "sustained-hits": 2})}}}
			})
		rec.damaged_w = "1-6"
		rec.wargear_costs = {"hades-lascannon": 15, "heavy-reaper-autocannon": 15}
		rec.source_option_descriptions = [
			"This model's Hades battle cannon can be replaced with 1 ectoplasma destructor.",
			"This model's excruciator cannons can be replaced with 2 magma cutters.",
			"This model's heavy baleflamer can be replaced with one of the following: - 1 Hades lascannon - 1 heavy reaper autocannon - 1 electroscourge (a model cannot be equipped with more than one electroscourge)",
			"This model's heavy missile launcher can be replaced with one of the following: - 1 Hades lascannon - 1 heavy reaper autocannon - 1 electroscourge (a model cannot be equipped with more than one electroscourge)"
		]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D6"},
			{"source_line": 2, "ability_id": "000009994", "name": "Thrill Seekers", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Scuttling Walker", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Revel in Desecration", "model_role": "", "type": "Datasheet", "parameter": ""}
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
		"source_url": "https://wahapedia.ru/wh40k11ed/factions/emperor-s-children/" + slug,
		"points_by_models": costs.duplicate(true), "construction_model_sizes": costs.keys(),
		"models": default_models, "base_size_source_mm": base_size_mm, "base_radius_inches": float(base_size_mm) / 50.8,
		"stats": stats.duplicate(true), "keywords": keywords.duplicate(), "ranged": ranged.duplicate(true), "melee": melee.duplicate(true),
		"source_ability_names": ability_names.duplicate(), "supported_rule_ids": supported_rules.duplicate(),
		"unsupported_abilities": unsupported_abilities.duplicate(), "source_scope": "Emperor's Children App v1.2"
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
