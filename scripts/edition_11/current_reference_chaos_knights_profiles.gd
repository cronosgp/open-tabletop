extends RefCounted
## Source-bounded Chaos Knights App v1.2 runtime catalog (11 datasheets). Raw exports remain under .tools/.
const ID := "chaos-knights-e11-fixed-reference-2026-10-31-v1"
const SNAPSHOT_ID := "20261031T053336Z"
const EXPORT_UPDATED_AT := "2026-10-30T22:19:16+03:00"
const SOURCE_BOOK_ID := "000000070"
const SOURCE_BOOK_VERSION := "1.2"
const PARENT_MANIFEST_SHA256 := "e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef"
const SLICE_MANIFEST_SHA256 := "5723b9486fb7252183d9eddce1f1a01c09acf98a6357d29fcb7ce418e491cef2"
const SLICE_CATALOG_SHA256 := "e61d4472d0b378f5621db43e747ae69207d638c9c052b0e61760af4cfbc877fb"
const SOURCE_FILE_SHA256 := {
	"Factions.csv": "fd25f1a1f8a7a1e0e99c9214d9dd599eb7117166d84f40bc7089167410cbb5c2",
	"Source.csv": "60d6aef9110bfbe2b94f0ae483fba4ff0dd21e7c26dbaebababa0c8ebc1f1099",
	"Datasheets.csv": "4fc4d7a03919937bcb629e7631951c0082134d69ce00653a299507dd860bf9a8",
	"Datasheets_abilities.csv": "e776930d98f3354f6f77e4ee98e0b99ef62b5436378493fb8b2eed0416a907e8",
	"Datasheets_keywords.csv": "62b28f331c4d3438014f87bdc3bd0795256e4e9eb5032954bad5341610b4d868",
	"Datasheets_models.csv": "edf92db8d5ce37241164d5b2f27fd870b9d363dd815249df0e42ef525ee8818f",
	"Datasheets_options.csv": "b8813a0f81efaa1a9f7f643d979c0a9a77447bbd39f3f9a30f86d767e65a6675",
	"Datasheets_wargear.csv": "918dc79ce6df3d2a99790ad7c2370f232ba2245cabf801c7efdaed1cffad96f7",
	"Datasheets_unit_composition.csv": "15ef6a069fd710bbe79c843f00eba17f926911906c97d2fc63ed4893a776d305",
	"Datasheets_models_cost.csv": "249f16f0e23916bc3a02ce1de0513a6e7595f0722230340e9994f7f1b883103e",
	"Datasheets_stratagems.csv": "407e87488c09220d5c98e93f32d1db3e759087e060f9ceae449cb3a452eeb378",
	"Datasheets_enhancements.csv": "450b6f528b7c2c4ae6eb8f97564c11986333228da8ba9dc25b7df6db3a3cb00b",
	"Datasheets_detachment_abilities.csv": "6bbd3b7fb50dee8d88249c084f6f27a314c93cbf5a99daa7d4311f5807e3941f6c",
	"Datasheets_leader.csv": "7a547c829682f010c1d3bdda8eed1789ac4d3079c62fd7ad9e6703235fe1b824",
}

const SOURCE_SHEETS := {
	"knight-despoiler": {"id": "000001658", "name": "Knight Despoiler"},
	"knight-tyrant": {"id": "000001659", "name": "Knight Tyrant"},
	"knight-desecrator": {"id": "000001660", "name": "Knight Desecrator"},
	"knight-rampager": {"id": "000001661", "name": "Knight Rampager"},
	"war-dog-executioner": {"id": "000002562", "name": "War Dog Executioner"},
	"war-dog-stalker": {"id": "000002563", "name": "War Dog Stalker"},
	"war-dog-karnivore": {"id": "000002564", "name": "War Dog Karnivore"},
	"war-dog-brigand": {"id": "000002565", "name": "War Dog Brigand"},
	"war-dog-huntsman": {"id": "000002566", "name": "War Dog Huntsman"},
	"knight-abominant": {"id": "000002567", "name": "Knight Abominant"},
	"knight-ruinator": {"id": "000004134", "name": "Knight Ruinator"},
}

static func inventory() -> Dictionary:
	return SOURCE_SHEETS.duplicate(true)

static func profile(source: String) -> Dictionary:
	if source == "knight-despoiler":
		var rec := _record("knight-despoiler", "Knight Despoiler", "000001658", "Knight-Despoiler", {1: 360}, 1, 170.0,
			{"movement_inches": 10, "toughness": 11, "save_target": 3, "wounds": 26, "leadership_target": 6, "objective_control": 10, "invulnerable_target": 5, "damaged_w": 9, "damaged_oc_penalty": 5},
			["CHAOS KNIGHTS", "CHAOS", "WALKER", "VEHICLE", "KNIGHT DESPOILER", "ABHORRENT", "TOWERING", "TITANIC", "CHARACTER"],
			[
				{"id": "daemonbreath-meltagun", "profiles": {"standard": _weapon("Daemonbreath Meltagun", 12.0, 1, 3, 9, -4, "D6", {"melta": 2})}},
				{"id": "diabolus-heavy-stubber", "profiles": {"standard": _weapon("Diabolus Heavy Stubber", 36.0, 3, 3, 5, 0, 1, {"rapid-fire": 3})}},
				{"id": "daemonbreath-thermal-cannon", "profiles": {"standard": _weapon("Daemonbreath Thermal Cannon", 24.0, "2D3", 3, 12, -4, "D6", {"blast": 1, "melta": 6})}},
				{"id": "despoiler-gatling-cannon", "profiles": {"standard": _weapon("Despoiler Gatling Cannon", 36.0, 18, 3, 6, -2, 2, {})}},
				{"id": "heavy-darkflamer", "profiles": {"standard": _weapon("Heavy Darkflamer", 12.0, "D6", "-", 5, -1, 1, {"ignores-cover": true, "torrent": true})}},
				{"id": "despoiler-battle-cannon", "profiles": {"standard": _weapon("Despoiler Battle Cannon", 72.0, "D6+3", 3, 10, -1, 3, {"blast": 1, "rapid-fire": "D6+3"})}},
				{"id": "havoc-missile-pod", "profiles": {"standard": _weapon("Havoc Missile Pod", 48.0, "D6+1", 3, 5, 0, 1, {"blast": 1, "indirect-fire": true})}},
				{"id": "ruinspear-rocket-pod", "profiles": {"standard": _weapon("Ruinspear Rocket Pod", 48.0, 3, 3, 8, -2, "D6", {})}},
				{"id": "hellstorm-autocannons", "profiles": {"standard": _weapon("Hellstorm Autocannons", 48.0, 3, 3, 7, -1, 2, {"anti-fly": 2, "twin-linked": true})}},
			],
			[
				{"id": "reaper-chainsword", "profiles": {"strike": _weapon("Reaper Chainsword – strike", 0.0, 4, 3, 14, -4, 6, {}), "sweep": _weapon("Reaper Chainsword – sweep", 0.0, 12, 3, 9, -3, 2, {})}},
				{"id": "warpstrike-claw", "profiles": {"strike": _weapon("Warpstrike Claw – strike", 0.0, 4, 3, 20, -3, 8, {}), "sweep": _weapon("Warpstrike Claw – sweep", 0.0, 8, 3, 10, -2, 3, {})}},
				{"id": "titanic-feet", "profiles": {"standard": _weapon("Titanic Feet", 0.0, 4, 4, 8, -1, 2, {})}},
			],
			["Deadly Demise", "Harbingers of Dread", "Super-heavy Walker", "Dread Dominion (Aura)", "Seething Hatred"],
			["harbingers-of-dread", "super-heavy-walker"], [], {1: 390}, {})
		rec.base_size_source_note = "170 x 109mm (170 mm circular proxy)"
		rec.wargear_costs = {"despoiler-gatling-cannon": 25, "despoiler-battle-cannon": 10}
		rec.source_option_descriptions = [
			"This model's daemonbreath meltagun can be replaced with 1 diabolus heavy stubber.",
			"This model's reaper chainsword can be replaced with: 1 daemonbreath thermal cannon, 1 despoiler gatling cannon and 1 heavy darkflamer, or 1 despoiler battle cannon and 1 diabolus heavy stubber.",
			"This model's warpstrike claw can be replaced with: 1 daemonbreath thermal cannon, 1 despoiler gatling cannon and 1 heavy darkflamer, or 1 despoiler battle cannon and 1 diabolus heavy stubber.",
			"This model can be equipped with: 1 havoc missile pod, 1 ruinspear rocket pod, or 1 hellstorm autocannons."
		]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D6"},
			{"source_line": 2, "ability_id": "000008512", "name": "Harbingers of Dread", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "000008513", "name": "Super-heavy Walker", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Dread Dominion (Aura)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Seething Hatred", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_29"
		return rec

	if source == "knight-tyrant":
		var rec := _record("knight-tyrant", "Knight Tyrant", "000001659", "Knight-Tyrant", {1: 390}, 1, 170.0,
			{"movement_inches": 8, "toughness": 12, "save_target": 3, "wounds": 28, "leadership_target": 6, "objective_control": 10, "invulnerable_target": 5, "damaged_w": 10, "damaged_oc_penalty": 5},
			["CHAOS KNIGHTS", "TOWERING", "CHARACTER", "KNIGHT TYRANT", "VEHICLE", "WALKER", "TITANIC", "CHAOS"],
			[
				{"id": "brimstone-volcano-lance", "profiles": {"standard": _weapon("Brimstone Volcano Lance", 60.0, "D3", 3, 20, -5, "D6+8", {"blast": 1})}},
				{"id": "ectoplasma-decimator", "profiles": {"standard": _weapon("Ectoplasma Decimator – standard", 36.0, "D6+3", 3, 8, -3, 2, {"blast": 1}), "supercharge": _weapon("Ectoplasma Decimator – supercharge", 36.0, "D6+3", 3, 9, -4, 3, {"blast": 1, "hazardous": true})}},
				{"id": "darkflame-cannon", "profiles": {"standard": _weapon("Darkflame Cannon", 18.0, "3D6", "-", 8, -1, 2, {"ignores-cover": true, "torrent": true})}},
				{"id": "warpshock-harpoon", "profiles": {"standard": _weapon("Warpshock Harpoon", 12.0, "D3", 3, 24, -6, 12, {"blast": 1, "devastating-wounds": true})}},
				{"id": "gheiststrike-missile-launcher", "profiles": {"standard": _weapon("Gheiststrike Missile Launcher", 72.0, 1, 3, 12, -6, "D6+1", {"anti-titanic": 4, "devastating-wounds": true})}},
				{"id": "twin-desecrator-cannon", "profiles": {"standard": _weapon("Twin Desecrator Cannon", 36.0, "D6", 3, 6, 0, 1, {"blast": 1, "twin-linked": true})}},
				{"id": "twin-daemonbreath-meltagun", "profiles": {"standard": _weapon("Twin Daemonbreath Meltagun", 12.0, 1, 3, 9, -4, "D6", {"melta": 2, "twin-linked": true})}},
			],
			[{"id": "titanic-feet", "profiles": {"standard": _weapon("Titanic Feet", 0.0, 4, 4, 8, -1, 2, {})}}],
			["Deadly Demise", "Harbingers of Dread", "Super-heavy Walker", "Infernal Aegis (Aura)", "Bastion of Corruption"],
			["harbingers-of-dread", "super-heavy-walker"], [], {1: 410}, {})
		rec.base_size_source_note = "170 x 109mm (170 mm circular proxy)"
		rec.source_option_descriptions = [
			"This model's 2 gheiststrike missile launchers and twin Desecrator cannon can be replaced with 1 gheiststrike missile launcher and 2 twin Desecrator cannons.",
			"This model's brimstone volcano lance and ectoplasma decimator can be replaced with 1 darkflame cannon and 1 warpshock harpoon."
		]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D6+2"},
			{"source_line": 2, "ability_id": "000008512", "name": "Harbingers of Dread", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "000008513", "name": "Super-heavy Walker", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Infernal Aegis (Aura)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Bastion of Corruption", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_29"
		return rec

	if source == "knight-desecrator":
		var rec := _record("knight-desecrator", "Knight Desecrator", "000001660", "Knight-Desecrator", {1: 350}, 1, 170.0,
			{"movement_inches": 10, "toughness": 11, "save_target": 3, "wounds": 26, "leadership_target": 6, "objective_control": 10, "invulnerable_target": 5, "damaged_w": 9, "damaged_oc_penalty": 5},
			["CHAOS KNIGHTS", "CHARACTER", "ABHORRENT", "TOWERING", "TITANIC", "WALKER", "VEHICLE", "CHAOS", "KNIGHT DESECRATOR"],
			[
				{"id": "desecrator-laser-destructor", "profiles": {"standard": _weapon("Desecrator Laser Destructor", 72.0, 3, 2, 18, -4, "D6+3", {"devastating-wounds-monster-vehicle": true})}},
				{"id": "diabolus-heavy-stubber", "profiles": {"standard": _weapon("Diabolus Heavy Stubber", 36.0, 3, 2, 5, 0, 1, {"rapid-fire": 3})}},
			],
			[
				{"id": "reaper-chainsword", "profiles": {"strike": _weapon("Reaper Chainsword – strike", 0.0, 4, 3, 14, -4, 6, {}), "sweep": _weapon("Reaper Chainsword – sweep", 0.0, 12, 3, 9, -3, 2, {})}},
				{"id": "warpstrike-claw", "profiles": {"strike": _weapon("Warpstrike Claw – strike", 0.0, 4, 3, 20, -3, 8, {}), "sweep": _weapon("Warpstrike Claw – sweep", 0.0, 8, 3, 10, -2, 3, {})}},
			],
			["Deadly Demise", "Harbingers of Dread", "Super-heavy Walker", "Obsessive Ruthlessness", "Taskmaster (Aura)"],
			["harbingers-of-dread", "super-heavy-walker"], [], {}, {1: 370})
		rec.base_size_source_note = "170 x 109mm (170 mm circular proxy)"
		rec.source_option_descriptions = ["This model's reaper chainsword can be replaced with 1 warpstrike claw."]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D6"},
			{"source_line": 2, "ability_id": "000008512", "name": "Harbingers of Dread", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "000008513", "name": "Super-heavy Walker", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Obsessive Ruthlessness", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Taskmaster (Aura)", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_29"
		return rec

	if source == "knight-rampager":
		var rec := _record("knight-rampager", "Knight Rampager", "000001661", "Knight-Rampager", {1: 350}, 1, 170.0,
			{"movement_inches": 12, "toughness": 11, "save_target": 3, "wounds": 26, "leadership_target": 6, "objective_control": 10, "invulnerable_target": 5, "damaged_w": 9, "damaged_oc_penalty": 5},
			["CHAOS KNIGHTS", "ABHORRENT", "CHARACTER", "CHAOS", "KNIGHT RAMPAGER", "WALKER", "TITANIC", "VEHICLE", "TOWERING"],
			[{"id": "diabolus-heavy-stubber", "profiles": {"standard": _weapon("Diabolus Heavy Stubber", 36.0, 3, 3, 5, 0, 1, {"rapid-fire": 3})}}],
			[
				{"id": "reaper-chainsword", "profiles": {"strike": _weapon("Reaper Chainsword – strike", 0.0, 6, 2, 14, -4, 6, {"sustained-hits": 1}), "sweep": _weapon("Reaper Chainsword – sweep", 0.0, 18, 2, 9, -3, 2, {"sustained-hits": 1})}},
				{"id": "warpstrike-claw", "profiles": {"strike": _weapon("Warpstrike Claw – strike", 0.0, 6, 2, 20, -3, 8, {"sustained-hits": 1}), "sweep": _weapon("Warpstrike Claw – sweep", 0.0, 12, 2, 10, -2, 3, {"sustained-hits": 1})}},
			],
			["Deadly Demise", "Harbingers of Dread", "Super-heavy Walker", "Bloodlust", "Frenzied Rampage (Aura)"],
			["harbingers-of-dread", "super-heavy-walker"], [], {}, {1: 370})
		rec.base_size_source_note = "170 x 109mm (170 mm circular proxy)"
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D6"},
			{"source_line": 2, "ability_id": "000008512", "name": "Harbingers of Dread", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "000008513", "name": "Super-heavy Walker", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Bloodlust", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Frenzied Rampage (Aura)", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_29"
		return rec

	if source == "knight-abominant":
		var rec := _record("knight-abominant", "Knight Abominant", "000002567", "Knight-Abominant", {1: 350}, 1, 170.0,
			{"movement_inches": 10, "toughness": 11, "save_target": 3, "wounds": 26, "leadership_target": 6, "objective_control": 10, "invulnerable_target": 5, "damaged_w": 9, "damaged_oc_penalty": 5},
			["CHAOS KNIGHTS", "WALKER", "ABHORRENT", "PSYKER", "CHARACTER", "CHAOS", "KNIGHT ABOMINANT", "TOWERING", "TITANIC", "VEHICLE"],
			[
				{"id": "diabolus-heavy-stubber", "profiles": {"standard": _weapon("Diabolus Heavy Stubber", 36.0, 3, 3, 5, 0, 1, {"rapid-fire": 3})}},
				{"id": "volkite-combustor", "profiles": {"standard": _weapon("Volkite Combustor", 30.0, 12, 3, 12, 0, 3, {"devastating-wounds": true, "ignores-cover": true})}},
			],
			[
				{"id": "balemace", "profiles": {"standard": _weapon("Balemace", 0.0, 3, 3, 8, -1, 2, {"extra-attacks": true})}},
				{"id": "electroscourge", "profiles": {"standard": _weapon("Electroscourge", 0.0, 9, 3, 10, -2, 3, {"sustained-hits": 1})}},
			],
			["Deadly Demise", "Harbingers of Dread", "Super-heavy Walker", "Vortex Terrors (Psychic)", "Warp Storms (Psychic)"],
			["harbingers-of-dread", "super-heavy-walker"], [], {}, {1: 370})
		rec.base_size_source_note = "170 x 109mm (170 mm circular proxy)"
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D6"},
			{"source_line": 2, "ability_id": "000008512", "name": "Harbingers of Dread", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "000008513", "name": "Super-heavy Walker", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Vortex Terrors (Psychic)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Warp Storms (Psychic)", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_29"
		return rec

	if source == "knight-ruinator":
		var rec := _record("knight-ruinator", "Knight Ruinator", "000004134", "Knight-Ruinator", {1: 325}, 1, 170.0,
			{"movement_inches": 10, "toughness": 11, "save_target": 3, "wounds": 26, "leadership_target": 6, "objective_control": 10, "invulnerable_target": 5, "damaged_w": 9, "damaged_oc_penalty": 5},
			["CHAOS KNIGHTS", "CHARACTER", "ABHORRENT", "TOWERING", "TITANIC", "VEHICLE", "WALKER", "KNIGHT RUINATOR", "CHAOS"],
			[
				{"id": "darkflame-lance", "profiles": {"standard": _weapon("Darkflame Lance", 18.0, "D6+6", "-", 8, -1, 2, {"ignores-cover": true, "torrent": true})}},
				{"id": "terrorpulse-missiles", "profiles": {"standard": _weapon("Terrorpulse Missiles", 36.0, "D6+6", 3, 8, -2, 2, {"blast": 1})}},
			],
			[{"id": "fellbore", "profiles": {"strike": _weapon("Fellbore – strike", 0.0, 4, 3, 14, -3, 6, {"anti-monster": 2, "anti-vehicle": 2}), "sweep": _weapon("Fellbore – sweep", 0.0, 10, 3, 9, -2, 2, {})}}],
			["Deadly Demise", "Harbingers of Dread", "Super-heavy Walker", "Methodical Destruction", "Close-range Killers (Aura)"],
			["harbingers-of-dread", "super-heavy-walker"], [], {}, {1: 345})
		rec.base_size_source_note = "170 x 109mm (170 mm circular proxy)"
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D6"},
			{"source_line": 2, "ability_id": "000008512", "name": "Harbingers of Dread", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "000008513", "name": "Super-heavy Walker", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Methodical Destruction", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Close-range Killers (Aura)", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_29"
		return rec

	if source == "war-dog-executioner":
		var rec := _record("war-dog-executioner", "War Dog Executioner", "000002562", "War-Dog-Executioner", {1: 130}, 1, 100.0,
			{"movement_inches": 12, "toughness": 9, "save_target": 3, "wounds": 14, "leadership_target": 7, "objective_control": 6, "invulnerable_target": 5, "damaged_w": 5, "damaged_oc_penalty": 3},
			["CHAOS KNIGHTS", "WAR DOG", "CHAOS", "WALKER", "VEHICLE", "EXECUTIONER"],
			[
				{"id": "war-dog-autocannon", "profiles": {"standard": _weapon("War Dog Autocannon", 48.0, 4, 3, 9, -1, 3, {})}},
				{"id": "diabolus-heavy-stubber", "profiles": {"standard": _weapon("Diabolus Heavy Stubber", 36.0, 3, 3, 5, 0, 1, {"rapid-fire": 3})}},
				{"id": "daemonbreath-meltagun", "profiles": {"standard": _weapon("Daemonbreath Meltagun", 12.0, 1, 3, 9, -4, "D6", {"melta": 2})}},
			],
			[{"id": "armoured-feet", "profiles": {"standard": _weapon("Armoured Feet", 0.0, 4, 3, 6, 0, 1, {})}}],
			["Deadly Demise", "Harbingers of Dread", "Executioner"],
			["harbingers-of-dread"], [], {}, {})
		rec.source_option_descriptions = ["This model's diabolus heavy stubber can be replaced with 1 daemonbreath meltagun."]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D3"},
			{"source_line": 2, "ability_id": "000008512", "name": "Harbingers of Dread", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Executioner", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_29"
		return rec

	if source == "war-dog-stalker":
		var rec := _record("war-dog-stalker", "War Dog Stalker", "000002563", "War-Dog-Stalker", {1: 135}, 1, 100.0,
			{"movement_inches": 12, "toughness": 9, "save_target": 3, "wounds": 14, "leadership_target": 7, "objective_control": 6, "invulnerable_target": 5, "damaged_w": 5, "damaged_oc_penalty": 3},
			["CHAOS KNIGHTS", "VEHICLE", "STALKER", "WAR DOG", "WALKER", "CHAOS"],
			[
				{"id": "avenger-chaincannon", "profiles": {"standard": _weapon("Avenger Chaincannon", 24.0, 12, 3, 6, -1, 1, {})}},
				{"id": "daemonbreath-spear", "profiles": {"standard": _weapon("Daemonbreath Spear", 18.0, 2, 3, 12, -4, "D6", {"melta": 4})}},
				{"id": "diabolus-heavy-stubber", "profiles": {"standard": _weapon("Diabolus Heavy Stubber", 36.0, 3, 3, 5, 0, 1, {"rapid-fire": 3})}},
				{"id": "havoc-multi-launcher", "profiles": {"standard": _weapon("Havoc Multi-launcher", 48.0, "D6", 3, 5, 0, 1, {"blast": 1, "indirect-fire": true})}},
			],
			[
				{"id": "slaughterclaw", "profiles": {"standard": _weapon("Slaughterclaw", 0.0, 4, 3, 12, -3, "D6+2", {})}},
				{"id": "reaper-chaintalon", "profiles": {"strike": _weapon("Reaper Chaintalon – strike", 0.0, 4, 3, 10, -3, 3, {}), "sweep": _weapon("Reaper Chaintalon – sweep", 0.0, 8, 3, 8, -2, 1, {})}},
			],
			["Deadly Demise", "Scouts", "Harbingers of Dread", "Stalker"],
			["harbingers-of-dread"], [], {}, {})
		rec.scout_inches = 6
		rec.source_option_descriptions = [
			"This model's avenger chaincannon can be replaced with 1 daemonbreath spear.",
			"This model's diabolus heavy stubber can be replaced with 1 havoc multi-launcher.",
			"This model's slaughterclaw can be replaced with 1 reaper chaintalon."
		]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D3"},
			{"source_line": 2, "ability_id": "000008344", "name": "Scouts", "model_role": "", "type": "Core", "parameter": "6\""},
			{"source_line": 3, "ability_id": "000008512", "name": "Harbingers of Dread", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Stalker", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_29"
		return rec

	if source == "war-dog-karnivore":
		var rec := _record("war-dog-karnivore", "War Dog Karnivore", "000002564", "War-Dog-Karnivore", {1: 145}, 1, 100.0,
			{"movement_inches": 14, "toughness": 9, "save_target": 3, "wounds": 14, "leadership_target": 7, "objective_control": 6, "invulnerable_target": 5, "damaged_w": 5, "damaged_oc_penalty": 3},
			["CHAOS KNIGHTS", "VEHICLE", "WALKER", "KARNIVORE", "WAR DOG", "CHAOS"],
			[
				{"id": "diabolus-heavy-stubber", "profiles": {"standard": _weapon("Diabolus Heavy Stubber", 36.0, 3, 3, 5, 0, 1, {"rapid-fire": 3})}},
				{"id": "havoc-multi-launcher", "profiles": {"standard": _weapon("Havoc Multi-launcher", 48.0, "D6", 3, 5, 0, 1, {"blast": 1, "indirect-fire": true})}},
			],
			[
				{"id": "reaper-chaintalon", "profiles": {"standard": _weapon("Reaper Chaintalon", 0.0, 12, 3, 8, -2, 1, {"sustained-hits": 1})}},
				{"id": "slaughterclaw", "profiles": {"standard": _weapon("Slaughterclaw", 0.0, 6, 3, 12, -3, "D6+2", {"sustained-hits": 1})}},
			],
			["Deadly Demise", "Harbingers of Dread", "Karnivore"],
			["harbingers-of-dread"], [], {}, {})
		rec.source_option_descriptions = ["This model's diabolus heavy stubber can be replaced with 1 havoc multi-launcher."]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D3"},
			{"source_line": 2, "ability_id": "000008512", "name": "Harbingers of Dread", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Karnivore", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_29"
		return rec

	if source == "war-dog-brigand":
		var rec := _record("war-dog-brigand", "War Dog Brigand", "000002565", "War-Dog-Brigand", {1: 135}, 1, 100.0,
			{"movement_inches": 12, "toughness": 9, "save_target": 3, "wounds": 14, "leadership_target": 7, "objective_control": 6, "invulnerable_target": 5, "damaged_w": 5, "damaged_oc_penalty": 3},
			["CHAOS KNIGHTS", "WAR DOG", "WALKER", "BRIGAND", "CHAOS", "VEHICLE"],
			[
				{"id": "avenger-chaincannon", "profiles": {"standard": _weapon("Avenger Chaincannon", 24.0, 12, 3, 6, -1, 1, {})}},
				{"id": "daemonbreath-spear", "profiles": {"standard": _weapon("Daemonbreath Spear", 18.0, 2, 3, 12, -4, "D6", {"melta": 4})}},
				{"id": "diabolus-heavy-stubber", "profiles": {"standard": _weapon("Diabolus Heavy Stubber", 36.0, 3, 3, 5, 0, 1, {"rapid-fire": 3})}},
				{"id": "havoc-multi-launcher", "profiles": {"standard": _weapon("Havoc Multi-launcher", 48.0, "D6", 3, 5, 0, 1, {"blast": 1, "indirect-fire": true})}},
			],
			[{"id": "armoured-feet", "profiles": {"standard": _weapon("Armoured Feet", 0.0, 4, 3, 6, 0, 1, {})}}],
			["Deadly Demise", "Harbingers of Dread", "Brigand"],
			["harbingers-of-dread"], [], {}, {})
		rec.source_option_descriptions = ["This model's diabolus heavy stubber can be replaced with 1 havoc multi-launcher."]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D3"},
			{"source_line": 2, "ability_id": "000008512", "name": "Harbingers of Dread", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Brigand", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_29"
		return rec

	if source == "war-dog-huntsman":
		var rec := _record("war-dog-huntsman", "War Dog Huntsman", "000002566", "War-Dog-Huntsman", {1: 135}, 1, 100.0,
			{"movement_inches": 12, "toughness": 9, "save_target": 3, "wounds": 14, "leadership_target": 7, "objective_control": 6, "invulnerable_target": 5, "damaged_w": 5, "damaged_oc_penalty": 3},
			["CHAOS KNIGHTS", "CHAOS", "WALKER", "VEHICLE", "WAR DOG", "HUNTSMAN"],
			[
				{"id": "daemonbreath-spear", "profiles": {"standard": _weapon("Daemonbreath Spear", 18.0, 2, 3, 12, -4, "D6", {"melta": 4})}},
				{"id": "diabolus-heavy-stubber", "profiles": {"standard": _weapon("Diabolus Heavy Stubber", 36.0, 3, 3, 5, 0, 1, {"rapid-fire": 3})}},
				{"id": "daemonbreath-meltagun", "profiles": {"standard": _weapon("Daemonbreath Meltagun", 12.0, 1, 3, 9, -4, "D6", {"melta": 2})}},
			],
			[{"id": "reaper-chaintalon", "profiles": {"strike": _weapon("Reaper Chaintalon – strike", 0.0, 4, 3, 10, -3, 3, {}), "sweep": _weapon("Reaper Chaintalon – sweep", 0.0, 8, 3, 8, -2, 1, {})}}],
			["Deadly Demise", "Harbingers of Dread", "Huntsman"],
			["harbingers-of-dread"], [], {}, {})
		rec.source_option_descriptions = ["This model's diabolus heavy stubber can be replaced with 1 daemonbreath meltagun."]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D3"},
			{"source_line": 2, "ability_id": "000008512", "name": "Harbingers of Dread", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Huntsman", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_29"
		return rec

	return {}

static func catalog() -> Dictionary:
	var result := {}
	for slug: String in SOURCE_SHEETS:
		result[slug] = profile(slug)
	return result

static func digest() -> String:
	return var_to_str({"id": ID, "snapshot_id": SNAPSHOT_ID, "parent_manifest_sha256": PARENT_MANIFEST_SHA256, "slice_manifest_sha256": SLICE_MANIFEST_SHA256, "source_sheets": SOURCE_SHEETS, "profiles": catalog()}).sha256_text()

static func _record(source: String, display_name: String, datasheet_id: String, slug: String, costs: Dictionary, default_models: int, base_size_mm: float, stats: Dictionary, keywords: Array, ranged: Array, melee: Array, ability_names: Array, supported_rules: Array, unsupported_abilities: Array, second_plus_costs: Dictionary = {}, third_plus_costs: Dictionary = {}) -> Dictionary:
	var result := {
		"name": display_name, "source_book_id": SOURCE_BOOK_ID, "source_book_version": SOURCE_BOOK_VERSION,
		"source_datasheet_id": datasheet_id, "source_snapshot_id": SNAPSHOT_ID, "source_export_updated_at": EXPORT_UPDATED_AT,
		"source_manifest_sha256": PARENT_MANIFEST_SHA256, "source_slice_manifest_sha256": SLICE_MANIFEST_SHA256,
		"source_slice_catalog_sha256": SLICE_CATALOG_SHA256, "source_file_sha256": SOURCE_FILE_SHA256.duplicate(true),
		"source_url": "https://wahapedia.ru/wh40k11ed/factions/chaos-knights/" + slug,
		"points": costs[default_models], "points_by_models": costs.duplicate(true), "construction_model_sizes": costs.keys(),
		"models": default_models, "base_size_source_mm": base_size_mm, "base_radius_inches": float(base_size_mm) / 50.8,
		"stats": stats.duplicate(true), "keywords": keywords.duplicate(), "ranged": ranged.duplicate(true), "melee": melee.duplicate(true),
		"source_ability_names": ability_names.duplicate(), "supported_rule_ids": supported_rules.duplicate(),
		"unsupported_abilities": unsupported_abilities.duplicate(), "source_scope": "Chaos Knights App v1.2"
	}
	if not second_plus_costs.is_empty(): result.second_plus_points_by_models = second_plus_costs.duplicate(true)
	if not third_plus_costs.is_empty(): result.third_plus_points_by_models = third_plus_costs.duplicate(true)
	return result

static func _weapon(label: String, range_inches: float, attacks: Variant, skill: Variant, strength: int, ap: int, damage: Variant, keywords: Dictionary) -> Dictionary:
	return {"name": label, "range_inches": range_inches, "attacks": attacks, "skill": skill, "strength": strength, "ap": ap, "damage": damage, "keywords": keywords}
