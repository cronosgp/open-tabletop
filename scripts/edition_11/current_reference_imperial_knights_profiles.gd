extends RefCounted
## Source-bounded Imperial Knights App v1.2 runtime catalog (12 muster datasheets + Sir Hekhtur companion).
## Raw exports remain under .tools/.
const ID := "imperial-knights-e11-fixed-reference-2026-10-31-v1"
const SNAPSHOT_ID := "20261031T053336Z"
const EXPORT_UPDATED_AT := "2026-10-30T22:19:16+03:00"
const SOURCE_BOOK_ID := "000000034"
const SOURCE_BOOK_VERSION := "1.2"
const PARENT_MANIFEST_SHA256 := "e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef"
const SLICE_MANIFEST_SHA256 := "681cdc20389686dd3e59920e494580ae9bf61a2c21ca74832a5a42db87dbbc4c"
const SLICE_CATALOG_SHA256 := "12dfb6e3088a494784deb553d8fca238dbc4bb33543af56aedbca9cbbaf2957c"
const SOURCE_FILE_SHA256 := {
	"Factions.csv": "865884223034f24e8affa27b096b852cee49113f5c106b092c792bccfa2938ee",
	"Source.csv": "b89de8be475984b79fd4ad58810bac7ad47651aefa5bb40c8ff1ae96402010d4",
	"Datasheets.csv": "81e27202965aa68118b47193aa3279313135054e158203e6f3e953832867d590",
	"Datasheets_abilities.csv": "c5db75c45e3710858dff83510af742d79bcb324a22e8128082476f1a2ea8a118",
	"Datasheets_keywords.csv": "1294a397c32f79ad3b658e4c4223b56f7a55ea17680032a6ca7e246144b43d83",
	"Datasheets_models.csv": "7e7b966d7ca6547e328d903a717fc07f7dfb30000d9cd207dcf66f5abe46284f",
	"Datasheets_options.csv": "6d9676b3691423994ab7338aa6739d663802f96cd38a6a4c8f2806524a98d445",
	"Datasheets_wargear.csv": "265e329873ffc680bff638c4d1133cfec5a627a138d59cd00ffc9ad46fca9b3d",
	"Datasheets_unit_composition.csv": "61d40a5a76b9a8889347fc1284a757af16f55d9eff03e7550100aa53a35c3ada",
	"Datasheets_models_cost.csv": "055a209267522133bf5b2d508aed2cba387eef88b97ed69b9e6bf22f65d50af8",
	"Datasheets_stratagems.csv": "bdc77f3eaafe6a64ae07d83e79d22709203e8fcf2cd8996da79dbc34ae9c4d3d",
	"Datasheets_enhancements.csv": "00fedc62c62e7ecfa7809e153c96a3ccfe5386a49376d887c6c05f363a773c52",
	"Datasheets_detachment_abilities.csv": "faa46bd1a92d568dda8a9fe44dbcf385ca3e80ab82f685fd3394c79a95dbae90",
	"Datasheets_leader.csv": "7a547c829682f010c1d3bdda8eed1789ac4d3079c62fd7ad9e6703235fe1b824",
}

const SOURCE_SHEETS := {
	"knight-paladin": {"id": "000000855", "name": "Knight Paladin"},
	"knight-errant": {"id": "000000856", "name": "Knight Errant"},
	"knight-warden": {"id": "000000857", "name": "Knight Warden"},
	"knight-gallant": {"id": "000000858", "name": "Knight Gallant"},
	"knight-crusader": {"id": "000000859", "name": "Knight Crusader"},
	"armiger-helverin": {"id": "000001481", "name": "Armiger Helverin"},
	"armiger-warglaive": {"id": "000001482", "name": "Armiger Warglaive"},
	"knight-preceptor": {"id": "000001483", "name": "Knight Preceptor"},
	"canis-rex": {"id": "000001484", "name": "Canis Rex"},
	"knight-castellan": {"id": "000001485", "name": "Knight Castellan"},
	"knight-valiant": {"id": "000001486", "name": "Knight Valiant"},
	"knight-defender": {"id": "000004149", "name": "Knight Defender"},
}

const COMPANION_SHEETS := {
	"sir-hekhtur": {"id": "000002770", "name": "Sir Hekhtur"},
}

static func inventory() -> Dictionary:
	return SOURCE_SHEETS.duplicate(true)

static func _carapace_ranged_options() -> Array:
	return [
		{"id": "ironstorm-missile-pod", "profiles": {"standard": _weapon("Ironstorm missile pod", 48.0, "D6+1", 3, 5, 0, 1, {"blast": 1, "indirect-fire": true})}},
		{"id": "stormspear-rocket-pod", "profiles": {"standard": _weapon("Stormspear rocket pod", 48.0, 3, 3, 8, -2, "D6", {})}},
		{"id": "twin-icarus-autocannon", "profiles": {"standard": _weapon("Twin Icarus autocannon", 48.0, 3, 3, 7, -1, 2, {"anti-fly": 2, "twin-linked": true})}},
	]

static func _questoris_chainsword() -> Dictionary:
	return {"id": "reaper-chainsword", "profiles": {
		"strike": _weapon("Reaper chainsword – strike", 0.0, 4, 3, 14, -4, 6, {}),
		"sweep": _weapon("Reaper chainsword – sweep", 0.0, 12, 3, 9, -3, 2, {}),
	}}

static func _questoris_gauntlet() -> Dictionary:
	return {"id": "thunderstrike-gauntlet", "profiles": {
		"strike": _weapon("Thunderstrike gauntlet – strike", 0.0, 4, 3, 20, -3, 8, {}),
		"sweep": _weapon("Thunderstrike gauntlet – sweep", 0.0, 8, 3, 10, -2, 3, {}),
	}}

static func _dominus_carapace_shared() -> Array:
	return [
		{"id": "shieldbreaker-missile-launcher", "profiles": {"standard": _weapon("Shieldbreaker missile launcher", 72.0, 1, 3, 12, -6, "D6+1", {"anti-titanic": 4, "devastating-wounds": true})}},
		{"id": "twin-meltagun", "profiles": {"standard": _weapon("Twin meltagun", 12.0, 1, 3, 9, -4, "D6", {"melta": 2, "twin-linked": true})}},
		{"id": "twin-siegebreaker-cannon", "profiles": {"standard": _weapon("Twin siegebreaker cannon", 36.0, "D6", 3, 6, 0, 1, {"blast": 1, "twin-linked": true})}},
	]

static func _titanic_feet() -> Dictionary:
	return {"id": "titanic-feet", "profiles": {"standard": _weapon("Titanic feet", 0.0, 4, 4, 8, -1, 2, {})}}

static func _meltagun() -> Dictionary:
	return {"id": "meltagun", "profiles": {"standard": _weapon("Meltagun", 12.0, 1, 3, 9, -4, "D6", {"melta": 2})}}

static func _questoris_heavy_stubber() -> Dictionary:
	return {"id": "questoris-heavy-stubber", "profiles": {"standard": _weapon("Questoris heavy stubber", 36.0, 3, 3, 4, -1, 1, {"rapid-fire": 3})}}

static func profile(source: String) -> Dictionary:
	if source == "knight-paladin":
		var add_ranged: Array = _carapace_ranged_options()
		var rec := _record("knight-paladin", "Knight Paladin", "000000855", "Knight-Paladin", {1: 375}, 1, 170.0,
			{"movement_inches": 10, "toughness": 11, "save_target": 3, "wounds": 26, "leadership_target": 6, "objective_control": 10, "invulnerable_target": 5, "damaged_w": 9, "damaged_oc_penalty": 5},
			["IMPERIAL KNIGHTS", "VEHICLE", "IMPERIUM", "KNIGHT PALADIN", "CHARACTER", "QUESTORIS", "TOWERING", "TITANIC", "WALKER"],
			[
				{"id": "rapid-fire-battle-cannon", "profiles": {"standard": _weapon("Rapid-fire battle cannon", 72.0, "D6+3", 3, 10, -1, 3, {"blast": 1, "rapid-fire": "D6+3"})}},
				_meltagun(),
				_questoris_heavy_stubber(),
			],
			[_questoris_chainsword()],
			["Deadly Demise", "Code Chivalric", "Super-heavy Walker", "Paladin's Duty (Bondsman)", "Seasoned Noble"],
			["deadly-demise-d6", "super-heavy-walker", "code-chivalric", "damaged-9", "paladins-duty", "seasoned-noble"],
			[], {}, {1: 390}, {"ranged": add_ranged, "melee": [_questoris_gauntlet()]})
		rec.base_size_source_note = "170 x 109mm (170 mm circular proxy)"
		rec.source_option_descriptions = [
			"This model's meltagun can be replaced with 1 Questoris heavy stubber.",
			"This model's reaper chainsword can be replaced with 1 thunderstrike gauntlet.",
			"This model can be equipped with one of the following: 1 ironstorm missile pod, 1 stormspear rocket pod, or 1 twin Icarus autocannon."
		]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D6"},
			{"source_line": 2, "ability_id": "000008458", "name": "Code Chivalric", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "000008460", "name": "Super-heavy Walker", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Paladin's Duty (Bondsman)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Seasoned Noble", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_29"
		return rec

	if source == "knight-errant":
		var add_ranged: Array = [_questoris_heavy_stubber()]
		add_ranged.append_array(_carapace_ranged_options())
		var rec := _record("knight-errant", "Knight Errant", "000000856", "Knight-Errant", {1: 355}, 1, 170.0,
			{"movement_inches": 10, "toughness": 11, "save_target": 3, "wounds": 26, "leadership_target": 6, "objective_control": 10, "invulnerable_target": 5, "damaged_w": 9, "damaged_oc_penalty": 5},
			["IMPERIAL KNIGHTS", "WALKER", "TITANIC", "TOWERING", "QUESTORIS", "VEHICLE", "CHARACTER", "IMPERIUM", "KNIGHT ERRANT"],
			[
				{"id": "thermal-cannon", "profiles": {"standard": _weapon("Thermal cannon", 24.0, "2D3", 3, 12, -4, "D6", {"blast": 1, "melta": 6})}},
				_meltagun(),
			],
			[_questoris_chainsword()],
			["Deadly Demise", "Code Chivalric", "Super-heavy Walker", "Errant's Duty (Bondsman)", "Aggressive Assault"],
			["deadly-demise-d6", "super-heavy-walker", "code-chivalric", "damaged-9", "errants-duty", "aggressive-assault"],
			[], {}, {1: 370}, {"ranged": add_ranged, "melee": [_questoris_gauntlet()]})
		rec.base_size_source_note = "170 x 109mm (170 mm circular proxy)"
		rec.source_option_descriptions = [
			"This model's meltagun can be replaced with 1 Questoris heavy stubber.",
			"This model's reaper chainsword can be replaced with 1 thunderstrike gauntlet.",
			"This model can be equipped with one of the following: 1 ironstorm missile pod, 1 stormspear rocket pod, or 1 twin Icarus autocannon."
		]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D6"},
			{"source_line": 2, "ability_id": "000008458", "name": "Code Chivalric", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "000008460", "name": "Super-heavy Walker", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Errant's Duty (Bondsman)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Aggressive Assault", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_29"
		return rec

	if source == "knight-warden":
		var add_ranged: Array = [_questoris_heavy_stubber()]
		add_ranged.append_array(_carapace_ranged_options())
		var rec := _record("knight-warden", "Knight Warden", "000000857", "Knight-Warden", {1: 365}, 1, 170.0,
			{"movement_inches": 10, "toughness": 11, "save_target": 3, "wounds": 26, "leadership_target": 6, "objective_control": 10, "invulnerable_target": 5, "damaged_w": 9, "damaged_oc_penalty": 5},
			["IMPERIAL KNIGHTS", "IMPERIUM", "WALKER", "CHARACTER", "VEHICLE", "QUESTORIS", "KNIGHT WARDEN", "TOWERING", "TITANIC"],
			[
				{"id": "avenger-gatling-cannon", "profiles": {"standard": _weapon("Avenger gatling cannon", 36.0, 18, 3, 6, -2, 2, {})}},
				{"id": "heavy-flamer", "profiles": {"standard": _weapon("Heavy flamer", 12.0, "D6", 0, 5, -1, 1, {"ignores-cover": true, "torrent": true})}},
				_meltagun(),
			],
			[_questoris_chainsword()],
			["Deadly Demise", "Code Chivalric", "Super-heavy Walker", "Warden's Duty (Bondsman)", "Thin Their Ranks"],
			["deadly-demise-d6", "super-heavy-walker", "code-chivalric", "damaged-9", "wardens-duty", "thin-their-ranks"],
			[], {}, {1: 380}, {"ranged": add_ranged, "melee": [_questoris_gauntlet()]})
		rec.base_size_source_note = "170 x 109mm (170 mm circular proxy)"
		rec.source_option_descriptions = [
			"This model's meltagun can be replaced with 1 Questoris heavy stubber.",
			"This model's reaper chainsword can be replaced with 1 thunderstrike gauntlet.",
			"This model can be equipped with one of the following: 1 ironstorm missile pod, 1 stormspear rocket pod, or 1 twin Icarus autocannon."
		]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D6"},
			{"source_line": 2, "ability_id": "000008458", "name": "Code Chivalric", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "000008460", "name": "Super-heavy Walker", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Warden's Duty (Bondsman)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Thin Their Ranks", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_29"
		return rec

	if source == "knight-gallant":
		var add_ranged: Array = [_questoris_heavy_stubber()]
		add_ranged.append_array(_carapace_ranged_options())
		var rec := _record("knight-gallant", "Knight Gallant", "000000858", "Knight-Gallant", {1: 355}, 1, 170.0,
			{"movement_inches": 12, "toughness": 11, "save_target": 3, "wounds": 26, "leadership_target": 6, "objective_control": 10, "invulnerable_target": 5, "damaged_w": 9, "damaged_oc_penalty": 5},
			["IMPERIAL KNIGHTS", "CHARACTER", "QUESTORIS", "TOWERING", "TITANIC", "IMPERIUM", "WALKER", "VEHICLE", "KNIGHT GALLANT"],
			[_meltagun()],
			[
				{"id": "thunderstrike-gauntlet", "profiles": {
					"strike": _weapon("Thunderstrike gauntlet – strike", 0.0, 6, 2, 20, -3, 8, {"devastating-wounds": true}),
					"sweep": _weapon("Thunderstrike gauntlet – sweep", 0.0, 12, 2, 10, -2, 3, {"lethal-hits": true}),
				}},
				{"id": "reaper-chainsword", "profiles": {
					"strike": _weapon("Reaper chainsword – strike", 0.0, 6, 2, 14, -4, 6, {"devastating-wounds": true}),
					"sweep": _weapon("Reaper chainsword – sweep", 0.0, 18, 2, 9, -3, 2, {"lethal-hits": true}),
				}},
			],
			["Deadly Demise", "Code Chivalric", "Super-heavy Walker", "Gallant's Duty (Bondsman)", "Martial Pride"],
			["deadly-demise-d6", "super-heavy-walker", "code-chivalric", "damaged-9", "gallants-duty", "martial-pride"],
			[], {}, {1: 370}, {"ranged": add_ranged, "melee": []})
		rec.base_size_source_note = "170 x 109mm (170 mm circular proxy)"
		rec.source_option_descriptions = [
			"This model's meltagun can be replaced with 1 Questoris heavy stubber.",
			"This model can be equipped with one of the following: 1 ironstorm missile pod, 1 stormspear rocket pod, or 1 twin Icarus autocannon."
		]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D6"},
			{"source_line": 2, "ability_id": "000008458", "name": "Code Chivalric", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "000008460", "name": "Super-heavy Walker", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Gallant's Duty (Bondsman)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Martial Pride", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_29"
		return rec

	if source == "knight-crusader":
		var add_ranged: Array = [
			{"id": "rapid-fire-battle-cannon", "profiles": {"standard": _weapon("Rapid-fire battle cannon", 72.0, "D6+3", 3, 10, -1, 3, {"blast": 1, "rapid-fire": "D6+3"})}},
			_questoris_heavy_stubber(),
		]
		add_ranged.append_array(_carapace_ranged_options())
		var rec := _record("knight-crusader", "Knight Crusader", "000000859", "Knight-Crusader", {1: 395}, 1, 170.0,
			{"movement_inches": 10, "toughness": 11, "save_target": 3, "wounds": 26, "leadership_target": 6, "objective_control": 10, "invulnerable_target": 5, "damaged_w": 9, "damaged_oc_penalty": 5},
			["IMPERIAL KNIGHTS", "TITANIC", "KNIGHT CRUSADER", "IMPERIUM", "WALKER", "VEHICLE", "CHARACTER", "QUESTORIS", "TOWERING"],
			[
				{"id": "avenger-gatling-cannon", "profiles": {"standard": _weapon("Avenger gatling cannon", 36.0, 18, 3, 6, -2, 2, {})}},
				{"id": "heavy-flamer", "profiles": {"standard": _weapon("Heavy flamer", 12.0, "D6", 0, 5, -1, 1, {"ignores-cover": true, "torrent": true})}},
				{"id": "thermal-cannon", "profiles": {"standard": _weapon("Thermal cannon", 24.0, "2D3", 3, 12, -4, "D6", {"blast": 1, "melta": 6})}},
				_meltagun(),
			],
			[_titanic_feet()],
			["Deadly Demise", "Code Chivalric", "Super-heavy Walker", "Crusader's Duty (Bondsman)", "Punishing Salvoes"],
			["deadly-demise-d6", "super-heavy-walker", "code-chivalric", "damaged-9", "crusaders-duty", "punishing-salvoes"],
			[], {1: 415}, {}, {"ranged": add_ranged, "melee": []})
		rec.base_size_source_note = "170 x 109mm (170 mm circular proxy)"
		rec.wargear_costs = {"rapid-fire-battle-cannon": 15}
		rec.source_option_descriptions = [
			"This model's meltagun can be replaced with 1 Questoris heavy stubber.",
			"This model's thermal cannon can be replaced with: 1 rapid-fire battle cannon and 1 Questoris heavy stubber (+15 pts for rapid-fire battle cannon).",
			"This model can be equipped with one of the following: 1 ironstorm missile pod, 1 stormspear rocket pod, or 1 twin Icarus autocannon."
		]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D6"},
			{"source_line": 2, "ability_id": "000008458", "name": "Code Chivalric", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "000008460", "name": "Super-heavy Walker", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Crusader's Duty (Bondsman)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Punishing Salvoes", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_29"
		return rec

	if source == "armiger-helverin":
		var rec := _record("armiger-helverin", "Armiger Helverin", "000001481", "Armiger-Helverin", {1: 140}, 1, 100.0,
			{"movement_inches": 12, "toughness": 9, "save_target": 3, "wounds": 14, "leadership_target": 7, "objective_control": 6, "invulnerable_target": 5, "damaged_w": 5, "damaged_oc_penalty": 3},
			["IMPERIAL KNIGHTS", "HELVERIN", "ARMIGER", "IMPERIUM", "VEHICLE", "WALKER"],
			[
				{"id": "armiger-autocannon", "profiles": {"standard": _weapon("Armiger autocannon", 48.0, 4, 3, 9, -1, 3, {})}},
				_questoris_heavy_stubber(),
			],
			[{"id": "armoured-feet", "profiles": {"standard": _weapon("Armoured feet", 0.0, 4, 3, 6, 0, 1, {})}}],
			["Deadly Demise", "Code Chivalric", "Suppression Protocols"],
			["deadly-demise-d3", "code-chivalric", "damaged-5", "suppression-protocols"],
			[], {}, {}, {"ranged": [_meltagun()], "melee": []})
		rec.source_option_descriptions = ["This model's Questoris heavy stubber can be replaced with 1 meltagun."]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D3"},
			{"source_line": 2, "ability_id": "000008458", "name": "Code Chivalric", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Suppression Protocols", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_29"
		return rec

	if source == "armiger-warglaive":
		var rec := _record("armiger-warglaive", "Armiger Warglaive", "000001482", "Armiger-Warglaive", {1: 140}, 1, 100.0,
			{"movement_inches": 12, "toughness": 9, "save_target": 3, "wounds": 14, "leadership_target": 7, "objective_control": 6, "invulnerable_target": 5, "damaged_w": 5, "damaged_oc_penalty": 3},
			["IMPERIAL KNIGHTS", "WARGLAIVE", "ARMIGER", "VEHICLE", "WALKER", "IMPERIUM"],
			[
				{"id": "thermal-spear", "profiles": {"standard": _weapon("Thermal spear", 18.0, 2, 3, 12, -4, "D6", {"melta": 4})}},
				_questoris_heavy_stubber(),
			],
			[{"id": "reaper-chain-cleaver", "profiles": {
				"strike": _weapon("Reaper chain-cleaver – strike", 0.0, 4, 3, 10, -3, 3, {}),
				"sweep": _weapon("Reaper chain-cleaver – sweep", 0.0, 8, 3, 8, -2, 1, {}),
			}}],
			["Deadly Demise", "Code Chivalric", "Impetuous Glory"],
			["deadly-demise-d3", "code-chivalric", "damaged-5", "impetuous-glory"],
			[], {}, {}, {"ranged": [_meltagun()], "melee": []})
		rec.source_option_descriptions = ["This model's Questoris heavy stubber can be replaced with 1 meltagun."]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D3"},
			{"source_line": 2, "ability_id": "000008458", "name": "Code Chivalric", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Impetuous Glory", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_29"
		return rec

	if source == "knight-preceptor":
		var add_ranged: Array = [_meltagun(), _questoris_heavy_stubber()]
		add_ranged.append_array(_carapace_ranged_options())
		var rec := _record("knight-preceptor", "Knight Preceptor", "000001483", "Knight-Preceptor", {1: 365}, 1, 170.0,
			{"movement_inches": 10, "toughness": 11, "save_target": 3, "wounds": 26, "leadership_target": 6, "objective_control": 10, "invulnerable_target": 5, "damaged_w": 9, "damaged_oc_penalty": 5},
			["IMPERIAL KNIGHTS", "KNIGHT PRECEPTOR", "VEHICLE", "IMPERIUM", "QUESTORIS", "TOWERING", "CHARACTER", "TITANIC", "WALKER"],
			[
				{"id": "las-impulsor", "profiles": {
					"high-intensity": _weapon("Las-impulsor – high intensity", 24.0, "D6", 3, 14, -3, 4, {"blast": 1}),
					"low-intensity": _weapon("Las-impulsor – low intensity", 36.0, "2D6", 3, 7, -1, 2, {"blast": 1}),
				}},
				{"id": "questoris-multi-laser", "profiles": {"standard": _weapon("Questoris multi-laser", 36.0, 4, 3, 6, 0, 1, {})}},
			],
			[_questoris_chainsword()],
			["Deadly Demise", "Code Chivalric", "Super-heavy Walker", "Mentor (Bondsman)", "Exemplar of the Code"],
			["deadly-demise-d6", "super-heavy-walker", "code-chivalric", "damaged-9", "mentor", "exemplar-of-the-code"],
			[], {}, {1: 380}, {"ranged": add_ranged, "melee": [_questoris_gauntlet()]})
		rec.base_size_source_note = "170 x 109mm (170 mm circular proxy)"
		rec.source_option_descriptions = [
			"This model's Questoris multi-laser can be replaced with one of the following: 1 meltagun, or 1 Questoris heavy stubber.",
			"This model's reaper chainsword can be replaced with 1 thunderstrike gauntlet.",
			"This model can be equipped with one of the following: 1 ironstorm missile pod, 1 stormspear rocket pod, or 1 twin Icarus autocannon."
		]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D6"},
			{"source_line": 2, "ability_id": "000008458", "name": "Code Chivalric", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "000008460", "name": "Super-heavy Walker", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Mentor (Bondsman)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Exemplar of the Code", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_29"
		return rec

	if source == "canis-rex":
		var rec := _record("canis-rex", "Canis Rex", "000001484", "Canis-Rex", {1: 415}, 1, 170.0,
			{"movement_inches": 10, "toughness": 11, "save_target": 3, "wounds": 26, "leadership_target": 6, "objective_control": 10, "invulnerable_target": 5, "damaged_w": 9, "damaged_oc_penalty": 5},
			["IMPERIAL KNIGHTS", "CHARACTER", "EPIC HERO", "IMPERIUM", "TITANIC", "VEHICLE", "WALKER", "TOWERING", "QUESTORIS", "CANIS REX"],
			[
				{"id": "las-impulsor", "profiles": {
					"high-intensity": _weapon("Las-impulsor – high intensity", 24.0, "D6", 2, 14, -3, 4, {"blast": 1, "sustained-hits": 1}),
					"low-intensity": _weapon("Las-impulsor – low intensity", 36.0, "2D6", 2, 7, -1, 2, {"blast": 1, "sustained-hits": 1}),
				}},
				{"id": "questoris-multi-laser", "profiles": {"standard": _weapon("Questoris multi-laser", 36.0, 4, 2, 6, 0, 1, {"sustained-hits": 1})}},
			],
			[{"id": "freedoms-hand", "profiles": {
				"strike": _weapon("Freedom's Hand – strike", 0.0, 5, 2, 20, -3, 9, {"sustained-hits": 1}),
				"sweep": _weapon("Freedom's Hand – sweep", 0.0, 10, 2, 10, -2, 3, {"sustained-hits": 1}),
			}}],
			["Deadly Demise", "Code Chivalric", "Super-heavy Walker", "Legendary Freeblade", "Chainbreaker"],
			["deadly-demise-d6", "super-heavy-walker", "code-chivalric", "damaged-9", "legendary-freeblade", "chainbreaker"],
			[], {}, {}, {})
		rec.base_size_source_note = "170 x 109mm (170 mm circular proxy)"
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D6"},
			{"source_line": 2, "ability_id": "000008458", "name": "Code Chivalric", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "000008460", "name": "Super-heavy Walker", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Legendary Freeblade", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Chainbreaker", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.companion_definition_id = "40kdc:11e:imperial-knights:sir-hekhtur"
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_29"
		return rec

	if source == "knight-castellan":
		var ranged: Array = [
			{"id": "plasma-decimator", "profiles": {
				"standard": _weapon("Plasma decimator – standard", 48.0, "D6+3", 3, 8, -3, 2, {"blast": 1}),
				"supercharge": _weapon("Plasma decimator – supercharge", 48.0, "D6+3", 3, 9, -4, 3, {"blast": 1, "hazardous": true}),
			}},
			{"id": "volcano-lance", "profiles": {"standard": _weapon("Volcano lance", 72.0, "D3", 3, 18, -5, "D6+8", {"blast": 1})}},
		]
		ranged.append_array(_dominus_carapace_shared())
		var rec := _record("knight-castellan", "Knight Castellan", "000001485", "Knight-Castellan", {1: 425}, 1, 170.0,
			{"movement_inches": 8, "toughness": 12, "save_target": 3, "wounds": 28, "leadership_target": 6, "objective_control": 10, "invulnerable_target": 5, "damaged_w": 10, "damaged_oc_penalty": 5},
			["IMPERIAL KNIGHTS", "KNIGHT CASTELLAN", "IMPERIUM", "CHARACTER", "DOMINUS", "TOWERING", "TITANIC", "WALKER", "VEHICLE"],
			ranged,
			[_titanic_feet()],
			["Deadly Demise", "Code Chivalric", "Super-heavy Walker", "Ion Aegis (Aura)", "Titan Hunter"],
			["deadly-demise-d6-plus-two", "super-heavy-walker", "code-chivalric", "damaged-10", "ion-aegis", "titan-hunter"],
			[], {1: 450}, {}, {})
		rec.base_size_source_note = "170 x 109mm (170 mm circular proxy)"
		rec.source_option_descriptions = [
			"This model's 2 shieldbreaker missile launchers and twin siegebreaker cannon can be replaced with 1 shieldbreaker missile launcher and 2 twin siegebreaker cannons."
		]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D6+2"},
			{"source_line": 2, "ability_id": "000008458", "name": "Code Chivalric", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "000008460", "name": "Super-heavy Walker", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Ion Aegis (Aura)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Titan Hunter", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_29"
		return rec

	if source == "knight-valiant":
		var ranged: Array = [
			{"id": "conflagration-cannon", "profiles": {"standard": _weapon("Conflagration cannon", 18.0, "3D6", 0, 8, -1, 2, {"ignores-cover": true, "torrent": true})}},
			{"id": "thundercoil-harpoon", "profiles": {"standard": _weapon("Thundercoil harpoon", 12.0, "D3", 3, 24, -6, 10, {"blast": 1, "devastating-wounds": true})}},
		]
		ranged.append_array(_dominus_carapace_shared())
		var rec := _record("knight-valiant", "Knight Valiant", "000001486", "Knight-Valiant", {1: 390}, 1, 170.0,
			{"movement_inches": 8, "toughness": 12, "save_target": 3, "wounds": 28, "leadership_target": 6, "objective_control": 10, "invulnerable_target": 5, "damaged_w": 10, "damaged_oc_penalty": 5},
			["IMPERIAL KNIGHTS", "VEHICLE", "WALKER", "KNIGHT VALIANT", "IMPERIUM", "CHARACTER", "DOMINUS", "TOWERING", "TITANIC"],
			ranged,
			[_titanic_feet()],
			["Deadly Demise", "Code Chivalric", "Super-heavy Walker", "Ion Aegis (Aura)", "Thundershock"],
			["deadly-demise-d6-plus-two", "super-heavy-walker", "code-chivalric", "damaged-10", "ion-aegis", "thundershock"],
			[], {}, {1: 405}, {})
		rec.base_size_source_note = "170 x 109mm (170 mm circular proxy)"
		rec.source_option_descriptions = [
			"This model's 2 shieldbreaker missile launchers and twin siegebreaker cannon can be replaced with 1 shieldbreaker missile launcher and 2 twin siegebreaker cannons."
		]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D6+2"},
			{"source_line": 2, "ability_id": "000008458", "name": "Code Chivalric", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "000008460", "name": "Super-heavy Walker", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Ion Aegis (Aura)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Thundershock", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_29"
		return rec

	if source == "knight-defender":
		var rec := _record("knight-defender", "Knight Defender", "000004149", "Knight-Defender", {1: 385}, 1, 170.0,
			{"movement_inches": 10, "toughness": 11, "save_target": 3, "wounds": 26, "leadership_target": 6, "objective_control": 10, "invulnerable_target": 4, "damaged_w": 9, "damaged_oc_penalty": 5},
			["IMPERIAL KNIGHTS", "KNIGHT DEFENDER", "CHARACTER", "TOWERING", "TITANIC", "WALKER", "VEHICLE", "IMPERIUM", "QUESTORIS"],
			[
				{"id": "conversion-beam-obliterator", "profiles": {"standard": _weapon("Conversion beam obliterator", 36.0, 3, 3, 12, -2, 4, {"sustained-hits": "D3"})}},
				{"id": "plasma-executor", "profiles": {
					"standard": _weapon("Plasma executor – standard", 36.0, "D6+3", 3, 8, -2, 2, {"blast": 1}),
					"supercharge": _weapon("Plasma executor – supercharge", 36.0, "D6+3", 3, 9, -3, 3, {"blast": 1, "hazardous": true}),
				}},
				{"id": "phosphor-blaster", "profiles": {"standard": _weapon("Phosphor blaster", 24.0, 1, 3, 5, 0, 1, {"ignores-cover": true, "rapid-fire": 1})}},
				{"id": "twin-incendine-combustor", "profiles": {"standard": _weapon("Twin incendine combustor", 12.0, "D6", 0, 6, -1, 1, {"ignores-cover": true, "torrent": true, "twin-linked": true})}},
			],
			[_titanic_feet()],
			["Deadly Demise", "Code Chivalric", "Super-heavy Walker", "Defender's Duty (Bondsman)", "Selfless Protector", "Conversion"],
			["deadly-demise-d6", "super-heavy-walker", "code-chivalric", "damaged-9", "defenders-duty", "selfless-protector", "conversion"],
			[], {1: 405}, {}, {})
		rec.base_size_source_note = "170 x 109mm (170 mm circular proxy)"
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D6"},
			{"source_line": 2, "ability_id": "000008458", "name": "Code Chivalric", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "000008460", "name": "Super-heavy Walker", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Defender's Duty (Bondsman)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Selfless Protector", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 6, "ability_id": "", "name": "Conversion", "model_role": "", "type": "Wargear profile", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_29"
		return rec

	if source == "sir-hekhtur":
		var rec := _record("sir-hekhtur", "Sir Hekhtur", "000002770", "Sir-Hekhtur", {}, 0, 25.0,
			{"movement_inches": 6, "toughness": 3, "save_target": 4, "wounds": 3, "leadership_target": 5, "objective_control": 1, "invulnerable_target": 0},
			["IMPERIAL KNIGHTS", "CHARACTER", "EPIC HERO", "IMPERIUM", "SIR HEKHTUR", "INFANTRY"],
			[{"id": "hekhturs-pistol", "profiles": {"standard": _weapon("Hekhtur's pistol", 12.0, 1, 2, 5, -1, 2, {"close-quarters": true})}}],
			[{"id": "close-combat-weapon", "profiles": {"standard": _weapon("Close combat weapon", 0.0, 2, 2, 3, 0, 1, {})}}],
			["Lone Operative", "USING SIR HEKHTUR"],
			["lone-operative", "using-sir-hekhtur"],
			[], {}, {}, {})
		rec.models = 1
		rec.companion_only = true
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008336", "name": "Lone Operative", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "", "name": "USING SIR HEKHTUR", "model_role": "", "type": "Fortification", "parameter": ""},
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
	return var_to_str({"id": ID, "snapshot_id": SNAPSHOT_ID, "parent_manifest_sha256": PARENT_MANIFEST_SHA256, "slice_manifest_sha256": SLICE_MANIFEST_SHA256, "source_sheets": SOURCE_SHEETS, "companion_sheets": COMPANION_SHEETS, "profiles": catalog()}).sha256_text()

static func _record(source: String, display_name: String, datasheet_id: String, slug: String, costs: Dictionary, default_models: int, base_size_mm: float, stats: Dictionary, keywords: Array, ranged: Array, melee: Array, ability_names: Array, supported_rules: Array, unsupported_abilities: Array, second_plus_costs: Dictionary = {}, third_plus_costs: Dictionary = {}, additional_weapons: Dictionary = {}) -> Dictionary:
	var points_val: int = int(costs[default_models]) if costs.has(default_models) else 0
	var result := {
		"name": display_name, "source_book_id": SOURCE_BOOK_ID, "source_book_version": SOURCE_BOOK_VERSION,
		"source_datasheet_id": datasheet_id, "source_snapshot_id": SNAPSHOT_ID, "source_export_updated_at": EXPORT_UPDATED_AT,
		"source_manifest_sha256": PARENT_MANIFEST_SHA256, "source_slice_manifest_sha256": SLICE_MANIFEST_SHA256,
		"source_slice_catalog_sha256": SLICE_CATALOG_SHA256, "source_file_sha256": SOURCE_FILE_SHA256.duplicate(true),
		"source_url": "https://wahapedia.ru/wh40k11ed/factions/imperial-knights/" + slug,
		"points_by_models": costs.duplicate(true), "construction_model_sizes": costs.keys(),
		"models": default_models, "base_size_source_mm": base_size_mm, "base_radius_inches": float(base_size_mm) / 50.8,
		"stats": stats.duplicate(true), "keywords": keywords.duplicate(), "ranged": ranged.duplicate(true), "melee": melee.duplicate(true),
		"source_ability_names": ability_names.duplicate(), "supported_rule_ids": supported_rules.duplicate(),
		"unsupported_abilities": unsupported_abilities.duplicate(), "source_scope": "Imperial Knights App v1.2"
	}
	if not costs.is_empty():
		result.points = points_val
	if not second_plus_costs.is_empty():
		result.second_plus_points_by_models = second_plus_costs.duplicate(true)
	if not third_plus_costs.is_empty():
		result.third_plus_points_by_models = third_plus_costs.duplicate(true)
	if not additional_weapons.is_empty():
		result.additional_weapon_profiles = additional_weapons.duplicate(true)
	return result

static func _weapon(label: String, range_inches: float, attacks: Variant, skill: Variant, strength: int, ap: int, damage: Variant, keywords: Dictionary) -> Dictionary:
	return {"name": label, "range_inches": range_inches, "attacks": attacks, "skill": skill, "strength": strength, "ap": ap, "damage": damage, "keywords": keywords}
