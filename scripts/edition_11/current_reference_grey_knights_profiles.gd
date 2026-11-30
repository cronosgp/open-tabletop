extends RefCounted

const SNAPSHOT_ID := "20261031T053336Z"
const EXPORT_UPDATED_AT := "2026-10-30T22:19:16+03:00"
const SOURCE_POLICY := "wahapedia-e11-definitive-2026-10-18"
const PARENT_MANIFEST_SHA256 := "e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef"
const SLICE_MANIFEST_SHA256 := "442b1a0753bf76fbdb2dcd8edad30431249bb9234024f473c8ce5f7998467fca"
const SLICE_CATALOG_SHA256 := "b15fd9663dfbd92edb589955e64723e218eac53c6237e4d6c115642b555c91fa"
const SOURCE_BOOK_ID := "000000013"
const SOURCE_BOOK_NAME := "Grey Knights"
const SOURCE_BOOK_VERSION := "1.1"
const SOURCE_FILE_SHA256 := {
	"Factions": "f75c6b0b07428d6d100aa7bfc3fde2fc7f13372cdceea126c4b76ac178ea9e55",
	"Source": "98f7705db1a8cbded7598cc08a1b8df2940ac617ed6df1ff8efde5f6330cadf9",
	"Datasheets": "02e95fe45a80762bbd79018934d6b49b803874c1a39c728695f99aad0ba03420",
	"Datasheets_abilities": "98c030a178c5197cd14730c0cb80914c08e573691d47ce985dcdb0d441760abb",
	"Datasheets_keywords": "2ee0ba2244a122903b41557f9ec5b9e163b5bd5f47f90286ea3a1c386cf4f0f4",
	"Datasheets_models": "674c6535e250c64dc11e0602bbdf0e2bf857bc0632da2bf5108db6c6de8bea74",
	"Datasheets_options": "5688fb9f77aee4646166f3e34aaf60c58cfdb35cf934293e54d422a28c577797",
	"Datasheets_wargear": "80acbfe9c97709bcc0e70d123f36c75e78e64f1761bc9a699f59a9c6d1ad1eff",
	"Datasheets_unit_composition": "25963867328073d559def13da710add023b62dd3b1c7c61769098bc4e1c8f2ff",
	"Datasheets_models_cost": "6240ca42a8d9718050141f51a344d6c278df2e94355407e361e914ce40242019",
	"Datasheets_stratagems": "17bd5c1a9d477534ee73665823bd5eba22b41823c9bf27b42286089f0fb0788c",
	"Datasheets_enhancements": "e4b79892dbe593691b07a2e220d58b0c80747d9da9c37ed3e56522ddb52bcfaa",
	"Datasheets_detachment_abilities": "8fdf37bd3fc806eb8528444e9dacfae1760cc84ec344d5f033299fb47f07b684",
	"Datasheets_leader": "88988db1ebaa9adbd392c9a1c748541015b939c3719a5f83d8a1c21bdfc0ac88",
	"Stratagems": "e19dfa193ded6099c0a17837facb3f4c3c33b7b1824279932e93c810ac80af5d",
	"Abilities": "27b8a4cdd8b8fa4ed9a9a7b66a4f3968257b8a721da4c9a1b0fea2bb93616a3a",
	"Enhancements": "0fe732e340b89d4743900351f141fe36246359cfa638d0c83336eba94fbedf52",
	"Enhancements_wargear": "3465cfebb46f621f7800fb35fdb107fd81ac24e8ab6f251558fdd6d697ae6e1a",
	"Detachment_abilities": "0fd361951033199c30944f1716587ff0c1ac187dcdeb7321592054c30670320b",
	"Detachments": "504ceb5052227e05285d717a29883506c2e1425e94bacd6f76ef6b7623c6e53e",
	"Detachments_chapter_dp": "714f5f72254c42bbcd5a45e0c9aecec1a7eb69bca018f1efb7d0d2e2c0de0e07",
	"Last_update": "a5aade6952965f3d43829353ed61936fd159dfb4058b329b171e439d081c33b0",
}

const SOURCE_SHEETS := {
	"grand-master-voldus": {"id": "000000374", "name": "Grand Master Voldus"},
	"grand-master": {"id": "000000375", "name": "Grand Master"},
	"brother-captain": {"id": "000000376", "name": "Brother-captain"},
	"brotherhood-champion": {"id": "000000379", "name": "Brotherhood Champion"},
	"castellan-crowe": {"id": "000000380", "name": "Castellan Crowe"},
	"strike-squad": {"id": "000000381", "name": "Strike Squad"},
	"brotherhood-terminator-squad": {"id": "000000382", "name": "Brotherhood Terminator Squad"},
	"purifier-squad": {"id": "000000383", "name": "Purifier Squad"},
	"paladin-squad": {"id": "000000384", "name": "Paladin Squad"},
	"interceptor-squad": {"id": "000000387", "name": "Interceptor Squad"},
	"purgation-squad": {"id": "000000388", "name": "Purgation Squad"},
	"nemesis-dreadknight": {"id": "000000389", "name": "Nemesis Dreadknight"},
	"grey-knights-land-raider": {"id": "000000391", "name": "Land Raider"},
	"grey-knights-land-raider-crusader": {"id": "000000392", "name": "Land Raider Crusader"},
	"grey-knights-land-raider-redeemer": {"id": "000000393", "name": "Land Raider Redeemer"},
	"grey-knights-razorback": {"id": "000000395", "name": "Razorback"},
	"grey-knights-rhino": {"id": "000000396", "name": "Rhino"},
	"stormraven-gunship": {"id": "000000398", "name": "Stormraven Gunship"},
	"brotherhood-techmarine": {"id": "000000399", "name": "Brotherhood Techmarine"},
	"grey-knights-venerable-dreadnought": {"id": "000000400", "name": "Venerable Dreadnought"},
	"grand-master-in-nemesis-dreadknight": {"id": "000001360", "name": "Grand Master In Nemesis Dreadknight"},
	"brotherhood-librarian": {"id": "000001361", "name": "Brotherhood Librarian"},
	"brotherhood-chaplain": {"id": "000001362", "name": "Brotherhood Chaplain"},
	"grey-knights-stormhawk-interceptor": {"id": "000001363", "name": "Stormhawk Interceptor"},
	"grey-knights-stormtalon-gunship": {"id": "000001364", "name": "Stormtalon Gunship"},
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
	if source == "grand-master-voldus":
		var rec := _record("grand-master-voldus", "Grand Master Voldus", "000000374", "Grand-Master-Voldus", {1: 130}, 1, 40.0,
			{"movement_inches": 5, "toughness": 6, "save_target": 2, "wounds": 7, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 4},
			["GREY KNIGHTS", "GRAND MASTER VOLDUS", "IMPERIUM", "TERMINATOR", "PSYKER", "EPIC HERO", "CHARACTER", "INFANTRY"],
			[{"id": "searing-purity", "profiles": {"standard": _weapon("Searing Purity", 12.0, "D3+1", 2, 12, -2, 2, {"devastating-wounds": true, "psychic": true})}}, {"id": "storm-bolter", "profiles": {"standard": _weapon("Storm bolter", 24.0, 2, 2, 5, -1, 1, {"rapid-fire": 2})}}],
			[{"id": "malleus-argyrum", "profiles": {"standard": _weapon("Malleus Argyrum", 0.0, 5, 2, 10, -2, 3, {"psychic": true})}}],
			["Deep Strike", "Leader", "Gate of Infinity", "Sanctuary (Psychic)", "Hammer Aflame (Psychic)"],
			["deep-strike", "leader", "gate-of-infinity", "sanctuary", "hammer-aflame"], [])
		rec.max_supported_copies = 1
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000008346", "name": "Leader", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "000010345", "name": "Gate of Infinity", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Sanctuary (Psychic)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Hammer Aflame (Psychic)", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "grand-master":
		var rec := _record("grand-master", "Grand Master", "000000375", "Grand-Master", {1: 100}, 1, 40.0,
			{"movement_inches": 5, "toughness": 6, "save_target": 2, "wounds": 7, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 4},
			["GREY KNIGHTS", "GRENADES", "TERMINATOR", "GRAND MASTER", "IMPERIUM", "PSYKER", "CHARACTER", "INFANTRY"],
			[{"id": "storm-bolter", "profiles": {"standard": _weapon("Storm bolter", 24.0, 2, 2, 5, -1, 1, {"rapid-fire": 2})}}],
			[{"id": "nemesis-force-weapon", "profiles": {"standard": _weapon("Nemesis force weapon", 0.0, 5, 2, 6, -2, 2, {"psychic": true})}}],
			["Deep Strike", "Leader", "Gate of Infinity", "Warrior Strategist", "Might of Titan (Psychic)"],
			["deep-strike", "leader", "gate-of-infinity", "warrior-strategist", "might-of-titan"], [],
			{}, {}, {}, {"ranged": {"incinerator": {"id": "incinerator", "profiles": {"standard": _weapon("Incinerator", 12.0, "D6", 0, 6, -1, 1, {"ignores-cover": true, "torrent": true})}}, "psilencer": {"id": "psilencer", "profiles": {"standard": _weapon("Psilencer", 24.0, 6, 2, 5, 0, 1, {"precision": true, "psychic": true, "sustained-hits": 1})}}, "psycannon": {"id": "psycannon", "profiles": {"standard": _weapon("Psycannon", 24.0, 3, 2, 8, -1, 2, {"psychic": true})}}}})
		rec.source_option_descriptions = ["This model’s storm bolter can be replaced with one of the following: - 1 incinerator - 1 psilencer - 1 psycannon"]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000008346", "name": "Leader", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "000010345", "name": "Gate of Infinity", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Warrior Strategist", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Might of Titan (Psychic)", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "brother-captain":
		var rec := _record("brother-captain", "Brother-captain", "000000376", "Brother-captain", {1: 100}, 1, 40.0,
			{"movement_inches": 5, "toughness": 6, "save_target": 2, "wounds": 6, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 4},
			["GREY KNIGHTS", "GRENADES", "BROTHER-CAPTAIN", "IMPERIUM", "TERMINATOR", "PSYKER", "CHARACTER", "INFANTRY"],
			[{"id": "storm-bolter", "profiles": {"standard": _weapon("Storm bolter", 24.0, 2, 2, 5, -1, 1, {"rapid-fire": 2})}}],
			[{"id": "nemesis-force-weapon", "profiles": {"standard": _weapon("Nemesis force weapon", 0.0, 4, 2, 6, -2, 2, {"psychic": true})}}],
			["Deep Strike", "Leader", "Gate of Infinity", "Hammerhand (Psychic)", "Eye of Judgement (Psychic)"],
			["deep-strike", "leader", "gate-of-infinity", "hammerhand", "eye-of-judgement"], [],
			{}, {}, {}, {"ranged": {"incinerator": {"id": "incinerator", "profiles": {"standard": _weapon("Incinerator", 12.0, "D6", 0, 6, -1, 1, {"ignores-cover": true, "torrent": true})}}, "psilencer": {"id": "psilencer", "profiles": {"standard": _weapon("Psilencer", 24.0, 6, 2, 5, 0, 1, {"precision": true, "psychic": true, "sustained-hits": 1})}}, "psycannon": {"id": "psycannon", "profiles": {"standard": _weapon("Psycannon", 24.0, 3, 2, 8, -1, 2, {"psychic": true})}}}})
		rec.source_option_descriptions = ["This model’s storm bolter can be replaced with one of the following: - 1 incinerator - 1 psilencer - 1 psycannon"]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000008346", "name": "Leader", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "000010345", "name": "Gate of Infinity", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Hammerhand (Psychic)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Eye of Judgement (Psychic)", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "brotherhood-champion":
		var rec := _record("brotherhood-champion", "Brotherhood Champion", "000000379", "Brotherhood-Champion", {1: 75}, 1, 32.0,
			{"movement_inches": 6, "toughness": 5, "save_target": 2, "wounds": 4, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 4},
			["GREY KNIGHTS", "IMPERIUM", "GRENADES", "PSYKER", "CHARACTER", "INFANTRY", "BROTHERHOOD CHAMPION"],
			[{"id": "storm-bolter", "profiles": {"standard": _weapon("Storm bolter", 24.0, 2, 3, 5, -1, 1, {"rapid-fire": 2})}}],
			[{"id": "nemesis-force-weapon", "profiles": {"standard": _weapon("Nemesis force weapon", 0.0, 5, 2, 6, -2, 2, {"precision": true, "psychic": true})}}],
			["Deep Strike", "Leader", "Gate of Infinity", "Clarion of Haste (Psychic)", "Inspiring Exemplar"],
			["deep-strike", "leader", "gate-of-infinity", "clarion-of-haste", "inspiring-exemplar"], [])
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000008346", "name": "Leader", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "000010345", "name": "Gate of Infinity", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Clarion of Haste (Psychic)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Inspiring Exemplar", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "castellan-crowe":
		var rec := _record("castellan-crowe", "Castellan Crowe", "000000380", "Castellan-Crowe", {1: 105}, 1, 40.0,
			{"movement_inches": 6, "toughness": 5, "save_target": 2, "wounds": 5, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 4},
			["GREY KNIGHTS", "INFANTRY", "CHARACTER", "EPIC HERO", "PSYKER", "GRENADES", "IMPERIUM", "CASTELLAN CROWE"],
			[{"id": "purifying-flame", "profiles": {"standard": _weapon("Purifying Flame", 18.0, 3, 2, 4, -2, 1, {"anti-infantry": 2, "ignores-cover": true, "psychic": true})}}, {"id": "storm-bolter", "profiles": {"standard": _weapon("Storm bolter", 24.0, 2, 2, 5, -1, 1, {"rapid-fire": 2})}}],
			[{"id": "black-blade-of-antwyr", "profiles": {"standard": _weapon("Black Blade of Antwyr", 0.0, 5, 2, 6, -2, 2, {"devastating-wounds": true, "precision": true})}}],
			["Deep Strike", "Leader", "Gate of Infinity", "Champion of the Order of Purifiers (Psychic)", "Foresight (Psychic)"],
			["deep-strike", "leader", "gate-of-infinity", "champion-of-the-order-of-purifiers", "foresight"], [])
		rec.max_supported_copies = 1
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000008346", "name": "Leader", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "000010345", "name": "Gate of Infinity", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Champion of the Order of Purifiers (Psychic)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Foresight (Psychic)", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "strike-squad":
		var rec := _record("strike-squad", "Strike Squad", "000000381", "Strike-Squad", {5: 125, 10: 250}, 5, 32.0,
			{"movement_inches": 6, "toughness": 5, "save_target": 2, "wounds": 2, "leadership_target": 6, "objective_control": 2, "invulnerable_target": 0},
			["GREY KNIGHTS", "STRIKE SQUAD", "INFANTRY", "BATTLELINE", "PSYKER", "GRENADES", "IMPERIUM"],
			[{"id": "storm-bolter", "profiles": {"standard": _weapon("Storm bolter", 24.0, 2, 3, 5, -1, 1, {"rapid-fire": 2})}}],
			[{"id": "nemesis-force-weapon", "profiles": {"standard": _weapon("Nemesis force weapon", 0.0, 3, 3, 6, -2, 2, {"psychic": true})}}],
			["Deep Strike", "Scouts 6\"", "Gate of Infinity", "Sanctifying Ritual (Psychic)"],
			["deep-strike", "scouts-6", "gate-of-infinity", "sanctifying-ritual"], [],
			{}, {}, {}, {"ranged": {"incinerator": {"id": "incinerator", "profiles": {"standard": _weapon("Incinerator", 12.0, "D6", 0, 6, -1, 1, {"ignores-cover": true, "torrent": true})}}, "psilencer": {"id": "psilencer", "profiles": {"standard": _weapon("Psilencer", 24.0, 6, 3, 5, 0, 1, {"precision": true, "psychic": true, "sustained-hits": 1})}}, "psycannon": {"id": "psycannon", "profiles": {"standard": _weapon("Psycannon", 24.0, 3, 3, 8, -1, 2, {"psychic": true})}}}, "melee": {"close-combat-weapon": {"id": "close-combat-weapon", "profiles": {"standard": _weapon("Close combat weapon", 0.0, 3, 3, 4, 0, 1, {})}}}})
		rec.model_roles = ["1 Justicar", "4-9 Grey Knights"]
		rec.source_option_descriptions = ["For every 5 models in this unit, 1 Grey Knight’s storm bolter and Nemesis force weapon can be replaced with one of the following: - 1 incinerator and 1 close combat weapon - 1 psilencer and 1 close combat weapon - 1 psycannon and 1 close combat weapon"]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000008344", "name": "Scouts", "model_role": "", "type": "Core", "parameter": "6\""},
			{"source_line": 3, "ability_id": "000010345", "name": "Gate of Infinity", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Sanctifying Ritual (Psychic)", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "brotherhood-terminator-squad":
		var rec := _record("brotherhood-terminator-squad", "Brotherhood Terminator Squad", "000000382", "Brotherhood-Terminator-Squad", {4: 150, 5: 185, 8: 315, 10: 380}, 4, 40.0,
			{"movement_inches": 5, "toughness": 6, "save_target": 2, "wounds": 3, "leadership_target": 6, "objective_control": 2, "invulnerable_target": 4},
			["GREY KNIGHTS", "TERMINATOR", "GRENADES", "IMPERIUM", "BROTHERHOOD TERMINATOR SQUAD", "INFANTRY", "BATTLELINE", "PSYKER"],
			[{"id": "storm-bolter", "profiles": {"standard": _weapon("Storm bolter", 24.0, 2, 3, 5, -1, 1, {"rapid-fire": 2})}}],
			[{"id": "nemesis-force-weapon", "profiles": {"standard": _weapon("Nemesis force weapon", 0.0, 4, 3, 6, -2, 2, {"psychic": true})}}],
			["Deep Strike", "Gate of Infinity", "Force Edge (Psychic)", "Ancient’s Banner", "Apothecary’s Narthecium"],
			["deep-strike", "gate-of-infinity", "force-edge", "ancients-banner", "apothecaries-narthecium"], [],
			{}, {}, {}, {"ranged": {"incinerator": {"id": "incinerator", "profiles": {"standard": _weapon("Incinerator", 12.0, "D6", 0, 6, -1, 1, {"ignores-cover": true, "torrent": true})}}, "psilencer": {"id": "psilencer", "profiles": {"standard": _weapon("Psilencer", 24.0, 6, 3, 5, 0, 1, {"precision": true, "psychic": true, "sustained-hits": 1})}}, "psycannon": {"id": "psycannon", "profiles": {"standard": _weapon("Psycannon", 24.0, 3, 3, 8, -1, 2, {"psychic": true})}}}})
		rec.wargear_costs = {"psycannon": 5}
		rec.model_roles = ["1 Justicar", "3-9 Terminators"]
		rec.source_option_descriptions = ["For every 5 models in this unit, 1 Terminator’s storm bolter can be replaced with one of the following: - 1 incinerator - 1 psilencer - 1 psycannon", "1 Terminator can have its storm bolter replaced with 1 Apothecary’s narthecium.", "1 Terminator’s storm bolter can be replaced with one of the following: - 1 incinerator and 1 Ancient’s banner - 1 psilencer and 1 Ancient’s banner - 1 psycannon and 1 Ancient’s banner - 1 storm bolter and 1 Ancient’s banner*", "* That model’s storm bolter cannot be replaced."]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000010345", "name": "Gate of Infinity", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Force Edge (Psychic)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Ancient’s Banner", "model_role": "", "type": "Wargear", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Apothecary’s Narthecium", "model_role": "", "type": "Wargear", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "purifier-squad":
		var rec := _record("purifier-squad", "Purifier Squad", "000000383", "Purifier-Squad", {5: 145, 10: 290}, 5, 32.0,
			{"movement_inches": 6, "toughness": 5, "save_target": 2, "wounds": 2, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 0},
			["GREY KNIGHTS", "INFANTRY", "PSYKER", "GRENADES", "IMPERIUM", "PURIFIER SQUAD"],
			[{"id": "purifying-flame", "profiles": {"standard": _weapon("Purifying Flame", 18.0, 1, 3, 4, -2, 1, {"anti-infantry": 2, "ignores-cover": true, "psychic": true})}}, {"id": "storm-bolter", "profiles": {"standard": _weapon("Storm bolter", 24.0, 2, 3, 5, -1, 1, {"rapid-fire": 2})}}],
			[{"id": "nemesis-force-weapon", "profiles": {"standard": _weapon("Nemesis force weapon", 0.0, 3, 3, 6, -2, 2, {"psychic": true})}}],
			["Deep Strike", "Gate of Infinity", "Sanctity of Purpose"],
			["deep-strike", "gate-of-infinity", "sanctity-of-purpose"], [],
			{}, {5: 155, 10: 300}, {}, {"ranged": {"incinerator": {"id": "incinerator", "profiles": {"standard": _weapon("Incinerator", 12.0, "D6", 0, 6, -1, 1, {"ignores-cover": true, "torrent": true})}}, "psilencer": {"id": "psilencer", "profiles": {"standard": _weapon("Psilencer", 24.0, 6, 3, 5, 0, 1, {"precision": true, "psychic": true, "sustained-hits": 1})}}, "psycannon": {"id": "psycannon", "profiles": {"standard": _weapon("Psycannon", 24.0, 3, 3, 8, -1, 2, {"psychic": true})}}}, "melee": {"close-combat-weapon": {"id": "close-combat-weapon", "profiles": {"standard": _weapon("Close combat weapon", 0.0, 3, 3, 4, 0, 1, {})}}}})
		rec.model_roles = ["1 Knight of the Flame", "4-9 Purifiers"]
		rec.source_option_descriptions = ["For every 5 models in this unit, up to 2 Purifiers can each have their storm bolter and Nemesis force weapon replaced with one of the following: - 1 incinerator and 1 close combat weapon - 1 psilencer and 1 close combat weapon - 1 psycannon and 1 close combat weapon"]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000010345", "name": "Gate of Infinity", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Sanctity of Purpose", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "paladin-squad":
		var rec := _record("paladin-squad", "Paladin Squad", "000000384", "Paladin-Squad", {4: 185, 5: 230, 8: 385, 10: 490}, 4, 40.0,
			{"movement_inches": 5, "toughness": 6, "save_target": 2, "wounds": 3, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 4},
			["GREY KNIGHTS", "INFANTRY", "PSYKER", "TERMINATOR", "GRENADES", "IMPERIUM", "PALADIN SQUAD"],
			[{"id": "storm-bolter", "profiles": {"standard": _weapon("Storm bolter", 24.0, 2, 2, 5, -1, 1, {"rapid-fire": 2})}}],
			[{"id": "nemesis-force-weapon", "profiles": {"standard": _weapon("Nemesis force weapon", 0.0, 4, 2, 6, -2, 2, {"psychic": true})}}],
			["Deep Strike", "Gate of Infinity", "Attuned Onslaught (Psychic)", "Ancient’s Banner", "Apothecary's Narthecium"],
			["deep-strike", "gate-of-infinity", "attuned-onslaught", "ancients-banner", "apothecaries-narthecium"], [],
			{}, {4: 225, 5: 270, 8: 425, 10: 530}, {}, {"ranged": {"incinerator": {"id": "incinerator", "profiles": {"standard": _weapon("Incinerator", 12.0, "D6", 0, 6, -1, 1, {"ignores-cover": true, "torrent": true})}}, "psilencer": {"id": "psilencer", "profiles": {"standard": _weapon("Psilencer", 24.0, 6, 2, 5, 0, 1, {"precision": true, "psychic": true, "sustained-hits": 1})}}, "psycannon": {"id": "psycannon", "profiles": {"standard": _weapon("Psycannon", 24.0, 3, 2, 8, -1, 2, {"psychic": true})}}}})
		rec.wargear_costs = {"psycannon": 5}
		rec.model_roles = ["1 Paragon", "3-9 Paladins"]
		rec.source_option_descriptions = ["For every 5 models in this unit, up to 2 Paladins can each have their storm bolter replaced with one of the following: - 1 incinerator - 1 psilencer - 1 psycannon", "1 Paladin can have its storm bolter replaced with 1 Apothecary’s narthecium.", "1 Paladin’s storm bolter can be replaced with one of the following: - 1 incinerator and 1 Ancient’s banner - 1 psilencer and 1 Ancient’s banner - 1 psycannon and 1 Ancient’s banner - 1 storm bolter and 1 Ancient’s banner*", "* That model’s storm bolter cannot be replaced."]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000010345", "name": "Gate of Infinity", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Attuned Onslaught (Psychic)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Ancient’s Banner", "model_role": "", "type": "Wargear", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Apothecary's Narthecium", "model_role": "", "type": "Wargear", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "interceptor-squad":
		var rec := _record("interceptor-squad", "Interceptor Squad", "000000387", "Interceptor-Squad", {5: 135, 10: 270}, 5, 32.0,
			{"movement_inches": 12, "toughness": 5, "save_target": 2, "wounds": 2, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 0},
			["GREY KNIGHTS", "INFANTRY", "PSYKER", "FLY", "GRENADES", "IMPERIUM", "INTERCEPTOR SQUAD"],
			[{"id": "storm-bolter", "profiles": {"standard": _weapon("Storm bolter", 24.0, 2, 3, 5, -1, 1, {"rapid-fire": 2})}}],
			[{"id": "nemesis-force-weapon", "profiles": {"standard": _weapon("Nemesis force weapon", 0.0, 3, 3, 6, -2, 2, {"psychic": true})}}],
			["Deep Strike", "Gate of Infinity", "Personal Teleporters"],
			["deep-strike", "gate-of-infinity", "personal-teleporters"], [],
			{}, {5: 145, 10: 280}, {}, {"ranged": {"incinerator": {"id": "incinerator", "profiles": {"standard": _weapon("Incinerator", 12.0, "D6", 0, 6, -1, 1, {"ignores-cover": true, "torrent": true})}}, "psilencer": {"id": "psilencer", "profiles": {"standard": _weapon("Psilencer", 24.0, 6, 3, 5, 0, 1, {"precision": true, "psychic": true, "sustained-hits": 1})}}, "psycannon": {"id": "psycannon", "profiles": {"standard": _weapon("Psycannon", 24.0, 3, 3, 8, -1, 2, {"psychic": true})}}}, "melee": {"close-combat-weapon": {"id": "close-combat-weapon", "profiles": {"standard": _weapon("Close combat weapon", 0.0, 3, 3, 5, 0, 1, {})}}}})
		rec.model_roles = ["1 Interceptor Justicar", "4-9 Interceptors"]
		rec.source_option_descriptions = ["For every 5 models in this unit, 1 Interceptor’s storm bolter and Nemesis force weapon can be replaced with one of the following: - 1 incinerator and 1 close combat weapon - 1 psilencer and 1 close combat weapon - 1 psycannon and 1 close combat weapon"]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000010345", "name": "Gate of Infinity", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Personal Teleporters", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "purgation-squad":
		var rec := _record("purgation-squad", "Purgation Squad", "000000388", "Purgation-Squad", {5: 115, 10: 230}, 5, 32.0,
			{"movement_inches": 6, "toughness": 5, "save_target": 2, "wounds": 2, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 0},
			["GREY KNIGHTS", "INFANTRY", "PSYKER", "GRENADES", "IMPERIUM", "PURGATION SQUAD"],
			[{"id": "storm-bolter", "profiles": {"standard": _weapon("Storm bolter", 24.0, 2, 2, 5, -1, 1, {"rapid-fire": 2})}}],
			[{"id": "nemesis-force-weapon", "profiles": {"standard": _weapon("Nemesis force weapon", 0.0, 3, 3, 6, -2, 2, {"psychic": true})}}],
			["Deep Strike", "Gate of Infinity", "Righteous Persecution"],
			["deep-strike", "gate-of-infinity", "righteous-persecution"], [],
			{}, {5: 125, 10: 240}, {}, {"ranged": {"incinerator": {"id": "incinerator", "profiles": {"standard": _weapon("Incinerator", 12.0, "D6", 0, 6, -1, 1, {"ignores-cover": true, "torrent": true})}}, "psilencer": {"id": "psilencer", "profiles": {"standard": _weapon("Psilencer", 24.0, 6, 3, 5, 0, 1, {"precision": true, "psychic": true, "sustained-hits": 1})}}, "psycannon": {"id": "psycannon", "profiles": {"standard": _weapon("Psycannon", 24.0, 3, 3, 8, -1, 2, {"psychic": true})}}}, "melee": {"close-combat-weapon": {"id": "close-combat-weapon", "profiles": {"standard": _weapon("Close combat weapon", 0.0, 3, 3, 5, 0, 1, {})}}}})
		rec.wargear_costs = {"psycannon": 5}
		rec.model_roles = ["1 Purgator Justicar", "4-9 Purgators"]
		rec.source_option_descriptions = ["Up to 4 Purgators can each have their storm bolter and Nemesis force weapon replaced with one of the following: - 1 incinerator and 1 close combat weapon - 1 psilencer and 1 close combat weapon - 1 psycannon and 1 close combat weapon"]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000010345", "name": "Gate of Infinity", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Righteous Persecution", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "nemesis-dreadknight":
		var rec := _record("nemesis-dreadknight", "Nemesis Dreadknight", "000000389", "Nemesis-Dreadknight", {1: 205}, 1, 120.0,
			{"movement_inches": 8, "toughness": 9, "save_target": 2, "wounds": 13, "leadership_target": 6, "objective_control": 4, "invulnerable_target": 4, "damaged_threshold": 4},
			["GREY KNIGHTS", "VEHICLE", "WALKER", "PSYKER", "IMPERIUM", "NEMESIS DREADKNIGHT"],
			[],
			[{"id": "dreadfists", "profiles": {"standard": _weapon("Dreadfists", 0.0, 6, 2, 6, -1, 1, {})}}],
			["Deadly Demise", "Deep Strike", "Gate of Infinity", "Indomitable Spirit (Psychic)"],
			["deadly-demise-d3", "deep-strike", "gate-of-infinity", "indomitable-spirit"], [],
			{}, {1: 220}, {}, {"ranged": {"gatling-psilencer": {"id": "gatling-psilencer", "profiles": {"standard": _weapon("Gatling psilencer", 24.0, 12, 3, 6, 0, 1, {"psychic": true, "sustained-hits": 1})}}, "heavy-incinerator": {"id": "heavy-incinerator", "profiles": {"standard": _weapon("Heavy incinerator", 18.0, "2D6", 0, 6, -1, 1, {"ignores-cover": true, "torrent": true})}}, "heavy-psycannon": {"id": "heavy-psycannon", "profiles": {"standard": _weapon("Heavy psycannon", 24.0, 6, 3, 10, -2, 3, {"ignores-cover": true, "psychic": true})}}}, "melee": {"nemesis-daemon-greathammer": {"id": "nemesis-daemon-greathammer", "profiles": {"standard": _weapon("Nemesis daemon greathammer", 0.0, 5, 3, 14, -3, "D6+1", {"psychic": true})}}, "nemesis-greatsword": {"id": "nemesis-greatsword", "profiles": {"strike": _weapon("Nemesis greatsword – strike", 0.0, 5, 2, 10, -2, "D6", {"psychic": true}), "sweep": _weapon("Nemesis greatsword – sweep", 0.0, 10, 2, 5, -1, 1, {"psychic": true})}}}})
		rec.wargear_costs = {"heavy-psycannon": 15}
		rec.damaged_w = "1-4"
		rec.base_size_source_note = "120 x 92mm (120 mm circular proxy)"
		rec.source_option_descriptions = ["This model’s dreadfists can be replaced with one of the following: - 1 Nemesis daemon greathammer - 1 Nemesis greatsword", "This model can be equipped with up to two of the following, but cannot take duplicates: - 1 gatling psilencer - 1 heavy incinerator - 1 heavy psycannon"]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D3"},
			{"source_line": 2, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "000010345", "name": "Gate of Infinity", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Indomitable Spirit (Psychic)", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "grey-knights-land-raider":
		var rec := _record("grey-knights-land-raider", "Land Raider", "000000391", "Land-Raider", {1: 220}, 1, 150.0,
			{"movement_inches": 10, "toughness": 12, "save_target": 2, "wounds": 16, "leadership_target": 6, "objective_control": 5, "invulnerable_target": 0, "damaged_threshold": 5},
			["GREY KNIGHTS", "LAND RAIDER", "FRAME", "VEHICLE", "TRANSPORT", "SMOKE", "IMPERIUM"],
			[{"id": "godhammer-lascannon", "profiles": {"standard": _weapon("Godhammer lascannon", 48.0, 2, 3, 12, -3, "D6+1", {})}}, {"id": "godhammer-lascannon-2", "profiles": {"standard": _weapon("Godhammer lascannon", 48.0, 2, 3, 12, -3, "D6+1", {})}}, {"id": "twin-heavy-bolter", "profiles": {"standard": _weapon("Twin heavy bolter", 36.0, 3, 3, 5, -1, 2, {"sustained-hits": 1, "twin-linked": true})}}],
			[{"id": "armoured-tracks", "profiles": {"standard": _weapon("Armoured tracks", 0.0, 6, 4, 8, 0, 1, {})}}],
			["Deadly Demise", "Assault Ramp", "One Shot"],
			["deadly-demise-d6", "assault-ramp", "one-shot"], [],
			{}, {1: 240}, {}, {"ranged": {"hunter-killer-missile": {"id": "hunter-killer-missile", "profiles": {"standard": _weapon("Hunter-killer missile", 48.0, 1, 2, 14, -3, "D6", {"one-shot": true})}}, "multi-melta": {"id": "multi-melta", "profiles": {"standard": _weapon("Multi-melta", 18.0, 2, 3, 9, -4, "D6", {"melta": 2})}}, "storm-bolter": {"id": "storm-bolter", "profiles": {"standard": _weapon("Storm bolter", 24.0, 2, 3, 5, -1, 1, {"rapid-fire": 2})}}}}, {"capacity": 12, "required": ["GREY KNIGHTS", "INFANTRY"], "double_space": ["TERMINATOR"], "abilities": [{"name": "Assault Ramp"}], "source_text": "This model has a transport capacity of 12 Grey Knights Infantry models. Each Terminator model takes up the space of 2 models."})
		rec.damaged_w = "1-5"
		rec.base_size_source = "Use model"
		rec.base_size_source_note = "Use model (150 mm circular proxy)"
		rec.base_geometry = "circular vehicle proxy"
		rec.geometry_scope = "Game proxy only; this vehicle's exact source footprint is outside the local geometry model."
		rec.source_option_descriptions = ["This model can be equipped with 1 hunter-killer missile.", "This model can be equipped with 1 multi-melta.", "This model can be equipped with 1 storm bolter."]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D6"},
			{"source_line": 2, "ability_id": "", "name": "Assault Ramp", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "One Shot", "model_role": "", "type": "Wargear profile", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "grey-knights-land-raider-crusader":
		var rec := _record("grey-knights-land-raider-crusader", "Land Raider Crusader", "000000392", "Land-Raider-Crusader", {1: 220}, 1, 150.0,
			{"movement_inches": 12, "toughness": 12, "save_target": 2, "wounds": 16, "leadership_target": 6, "objective_control": 5, "invulnerable_target": 0, "damaged_threshold": 5},
			["GREY KNIGHTS", "VEHICLE", "TRANSPORT", "FRAME", "SMOKE", "GRENADES", "IMPERIUM", "LAND RAIDER", "CRUSADER"],
			[{"id": "hurricane-bolter", "profiles": {"standard": _weapon("Hurricane bolter", 24.0, 6, 3, 5, -1, 1, {"rapid-fire": 6, "twin-linked": true})}}, {"id": "hurricane-bolter-2", "profiles": {"standard": _weapon("Hurricane bolter", 24.0, 6, 3, 5, -1, 1, {"rapid-fire": 6, "twin-linked": true})}}, {"id": "twin-assault-cannon", "profiles": {"standard": _weapon("Twin assault cannon", 24.0, 6, 3, 6, 0, 1, {"devastating-wounds": true, "twin-linked": true})}}],
			[{"id": "armoured-tracks", "profiles": {"standard": _weapon("Armoured tracks", 0.0, 6, 4, 8, 0, 1, {})}}],
			["Deadly Demise", "Assault Ramp", "One Shot"],
			["deadly-demise-d6", "assault-ramp", "one-shot"], [],
			{}, {1: 240}, {}, {"ranged": {"hunter-killer-missile": {"id": "hunter-killer-missile", "profiles": {"standard": _weapon("Hunter-killer missile", 48.0, 1, 2, 14, -3, "D6", {"one-shot": true})}}, "multi-melta": {"id": "multi-melta", "profiles": {"standard": _weapon("Multi-melta", 18.0, 2, 3, 9, -4, "D6", {"melta": 2})}}, "storm-bolter": {"id": "storm-bolter", "profiles": {"standard": _weapon("Storm bolter", 24.0, 2, 3, 5, -1, 1, {"rapid-fire": 2})}}}}, {"capacity": 16, "required": ["GREY KNIGHTS", "INFANTRY"], "double_space": ["TERMINATOR"], "abilities": [{"name": "Assault Ramp"}], "source_text": "This model has a transport capacity of 16 Grey Knights Infantry models. Each Terminator model takes up the space of 2 models."})
		rec.damaged_w = "1-5"
		rec.base_size_source = "Use model"
		rec.base_size_source_note = "Use model (150 mm circular proxy)"
		rec.base_geometry = "circular vehicle proxy"
		rec.geometry_scope = "Game proxy only; this vehicle's exact source footprint is outside the local geometry model."
		rec.source_option_descriptions = ["This model can be equipped with 1 hunter-killer missile.", "This model can be equipped with 1 multi-melta.", "This model can be equipped with 1 storm bolter."]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D6"},
			{"source_line": 2, "ability_id": "", "name": "Assault Ramp", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "One Shot", "model_role": "", "type": "Wargear profile", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "grey-knights-land-raider-redeemer":
		var rec := _record("grey-knights-land-raider-redeemer", "Land Raider Redeemer", "000000393", "Land-Raider-Redeemer", {1: 260}, 1, 150.0,
			{"movement_inches": 12, "toughness": 12, "save_target": 2, "wounds": 16, "leadership_target": 6, "objective_control": 5, "invulnerable_target": 0, "damaged_threshold": 5},
			["GREY KNIGHTS", "VEHICLE", "TRANSPORT", "FRAME", "SMOKE", "GRENADES", "LAND RAIDER", "REDEEMER", "IMPERIUM"],
			[{"id": "flamestorm-cannon", "profiles": {"standard": _weapon("Flamestorm cannon", 12.0, "D6+3", 0, 6, -2, 2, {"ignores-cover": true, "torrent": true})}}, {"id": "flamestorm-cannon-2", "profiles": {"standard": _weapon("Flamestorm cannon", 12.0, "D6+3", 0, 6, -2, 2, {"ignores-cover": true, "torrent": true})}}, {"id": "twin-assault-cannon", "profiles": {"standard": _weapon("Twin assault cannon", 24.0, 6, 3, 6, 0, 1, {"devastating-wounds": true, "twin-linked": true})}}],
			[{"id": "armoured-tracks", "profiles": {"standard": _weapon("Armoured tracks", 0.0, 6, 4, 8, 0, 1, {})}}],
			["Deadly Demise", "Assault Ramp", "One Shot"],
			["deadly-demise-d6", "assault-ramp", "one-shot"], [],
			{}, {1: 280}, {}, {"ranged": {"hunter-killer-missile": {"id": "hunter-killer-missile", "profiles": {"standard": _weapon("Hunter-killer missile", 48.0, 1, 2, 14, -3, "D6", {"one-shot": true})}}, "multi-melta": {"id": "multi-melta", "profiles": {"standard": _weapon("Multi-melta", 18.0, 2, 3, 9, -4, "D6", {"melta": 2})}}, "storm-bolter": {"id": "storm-bolter", "profiles": {"standard": _weapon("Storm bolter", 24.0, 2, 3, 5, -1, 1, {"rapid-fire": 2})}}}}, {"capacity": 14, "required": ["GREY KNIGHTS", "INFANTRY"], "double_space": ["TERMINATOR"], "abilities": [{"name": "Assault Ramp"}], "source_text": "This model has a transport capacity of 14 Grey Knights Infantry models. Each Terminator model takes up the space of 2 models."})
		rec.damaged_w = "1-5"
		rec.base_size_source = "Use model"
		rec.base_size_source_note = "Use model (150 mm circular proxy)"
		rec.base_geometry = "circular vehicle proxy"
		rec.geometry_scope = "Game proxy only; this vehicle's exact source footprint is outside the local geometry model."
		rec.source_option_descriptions = ["This model can be equipped with 1 hunter-killer missile.", "This model can be equipped with 1 multi-melta.", "This model can be equipped with 1 storm bolter."]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D6"},
			{"source_line": 2, "ability_id": "", "name": "Assault Ramp", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "One Shot", "model_role": "", "type": "Wargear profile", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "grey-knights-razorback":
		var rec := _record("grey-knights-razorback", "Razorback", "000000395", "Razorback", {1: 75}, 1, 120.0,
			{"movement_inches": 12, "toughness": 9, "save_target": 3, "wounds": 10, "leadership_target": 6, "objective_control": 2, "invulnerable_target": 0},
			["GREY KNIGHTS", "IMPERIUM", "RAZORBACK", "TRANSPORT", "VEHICLE", "FRAME", "DEDICATED TRANSPORT", "SMOKE"],
			[{"id": "twin-heavy-bolter", "profiles": {"standard": _weapon("Twin heavy bolter", 36.0, 3, 3, 5, -1, 2, {"sustained-hits": 1, "twin-linked": true})}}],
			[{"id": "armoured-tracks", "profiles": {"standard": _weapon("Armoured tracks", 0.0, 3, 4, 6, 0, 1, {})}}],
			["Deadly Demise", "Fire Focus", "One Shot"],
			["deadly-demise-d3", "fire-focus", "one-shot"], [],
			{}, {}, {1: 85}, {"ranged": {"hunter-killer-missile": {"id": "hunter-killer-missile", "profiles": {"standard": _weapon("Hunter-killer missile", 48.0, 1, 2, 14, -3, "D6", {"one-shot": true})}}, "storm-bolter": {"id": "storm-bolter", "profiles": {"standard": _weapon("Storm bolter", 24.0, 2, 3, 5, -1, 1, {"rapid-fire": 2})}}, "twin-lascannon": {"id": "twin-lascannon", "profiles": {"standard": _weapon("Twin lascannon", 48.0, 1, 3, 12, -3, "D6+1", {"twin-linked": true})}}}}, {"capacity": 6, "required": ["GREY KNIGHTS", "INFANTRY"], "forbidden": ["TERMINATOR"], "source_text": "This model has a transport capacity of 6 Grey Knights Infantry models. It cannot transport Terminator models."})
		rec.base_size_source = "Use model"
		rec.base_size_source_note = "Use model (120 mm circular proxy)"
		rec.base_geometry = "circular vehicle proxy"
		rec.geometry_scope = "Game proxy only; this vehicle's exact source footprint is outside the local geometry model."
		rec.source_option_descriptions = ["This model can be equipped with 1 hunter-killer missile.", "This model can be equipped with 1 storm bolter.", "This model’s twin heavy bolter can be replaced with 1 twin lascannon."]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D3"},
			{"source_line": 2, "ability_id": "", "name": "Fire Focus", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "One Shot", "model_role": "", "type": "Wargear profile", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "grey-knights-rhino":
		var rec := _record("grey-knights-rhino", "Rhino", "000000396", "Rhino", {1: 70}, 1, 120.0,
			{"movement_inches": 12, "toughness": 9, "save_target": 3, "wounds": 10, "leadership_target": 6, "objective_control": 2, "invulnerable_target": 0},
			["GREY KNIGHTS", "VEHICLE", "TRANSPORT", "FRAME", "DEDICATED TRANSPORT", "SMOKE", "IMPERIUM", "RHINO"],
			[{"id": "storm-bolter", "profiles": {"standard": _weapon("Storm bolter", 24.0, 2, 3, 5, -1, 1, {"rapid-fire": 2})}}],
			[{"id": "armoured-tracks", "profiles": {"standard": _weapon("Armoured tracks", 0.0, 3, 4, 6, 0, 1, {})}}],
			["Deadly Demise", "Firing Deck", "Truesilver Aegis (Aura)", "One Shot"],
			["deadly-demise-d3", "firing-deck", "truesilver-aegis", "one-shot"], [],
			{}, {}, {1: 80}, {"ranged": {"hunter-killer-missile": {"id": "hunter-killer-missile", "profiles": {"standard": _weapon("Hunter-killer missile", 48.0, 1, 2, 14, -3, "D6", {"one-shot": true})}}}}, {"capacity": 12, "firing_deck": 2, "required": ["GREY KNIGHTS", "INFANTRY"], "forbidden": ["TERMINATOR"], "abilities": [{"name": "Firing Deck", "parameter": "2"}], "source_text": "This model has a transport capacity of 12 Grey Knights Infantry models. It cannot transport Terminator models."})
		rec.base_size_source = "Use model"
		rec.base_size_source_note = "Use model (120 mm circular proxy)"
		rec.base_geometry = "circular vehicle proxy"
		rec.geometry_scope = "Game proxy only; this vehicle's exact source footprint is outside the local geometry model."
		rec.source_option_descriptions = ["This model can be equipped with 1 hunter-killer missile.", "This model can be equipped with 1 additional storm bolter."]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D3"},
			{"source_line": 2, "ability_id": "000008334", "name": "Firing Deck", "model_role": "", "type": "Core", "parameter": "2"},
			{"source_line": 3, "ability_id": "", "name": "Truesilver Aegis (Aura)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "One Shot", "model_role": "", "type": "Wargear profile", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "stormraven-gunship":
		var rec := _record("stormraven-gunship", "Stormraven Gunship", "000000398", "Stormraven-Gunship", {1: 280}, 1, 120.0,
			{"movement_inches": 14, "toughness": 10, "save_target": 3, "wounds": 14, "leadership_target": 6, "objective_control": 0, "invulnerable_target": 0, "damaged_threshold": 5},
			["GREY KNIGHTS", "STORMRAVEN GUNSHIP", "IMPERIUM", "FLY", "TRANSPORT", "VEHICLE"],
			[{"id": "stormstrike-missile-launcher", "profiles": {"standard": _weapon("Stormstrike missile launcher", 48.0, 1, 3, 10, -3, "D6+2", {})}}, {"id": "stormstrike-missile-launcher-2", "profiles": {"standard": _weapon("Stormstrike missile launcher", 48.0, 1, 3, 10, -3, "D6+2", {})}}, {"id": "twin-assault-cannon", "profiles": {"standard": _weapon("Twin assault cannon", 24.0, 6, 3, 6, 0, 1, {"devastating-wounds": true, "twin-linked": true})}}, {"id": "typhoon-missile-launcher", "profiles": {"frag": _weapon("Typhoon missile launcher – frag", 48.0, "2D6", 3, 4, 0, 1, {"blast": 1}), "krak": _weapon("Typhoon missile launcher – krak", 48.0, 2, 3, 9, -2, "D6", {})}}],
			[{"id": "armoured-hull", "profiles": {"standard": _weapon("Armoured hull", 0.0, 6, 4, 8, 0, 1, {})}}],
			["Deadly Demise", "Hover", "Armoured Resilience"],
			["deadly-demise-d6", "hover", "armoured-resilience"], [],
			{1: 300}, {}, {}, {"ranged": {"hurricane-bolter": {"id": "hurricane-bolter", "profiles": {"standard": _weapon("Hurricane bolter", 24.0, 6, 3, 5, -1, 1, {"rapid-fire": 6, "twin-linked": true})}}, "twin-heavy-bolter": {"id": "twin-heavy-bolter", "profiles": {"standard": _weapon("Twin heavy bolter", 36.0, 3, 3, 5, -1, 2, {"sustained-hits": 1, "twin-linked": true})}}, "twin-heavy-plasma-cannon": {"id": "twin-heavy-plasma-cannon", "profiles": {"standard": _weapon("Twin heavy plasma cannon – standard", 36.0, 3, 3, 7, -2, 2, {"blast": 1, "twin-linked": true}), "supercharge": _weapon("Twin heavy plasma cannon – supercharge", 36.0, 3, 3, 8, -3, 3, {"blast": 1, "hazardous": true, "twin-linked": true})}}, "twin-lascannon": {"id": "twin-lascannon", "profiles": {"standard": _weapon("Twin lascannon", 48.0, 1, 3, 12, -3, "D6+1", {"twin-linked": true})}}, "twin-multi-melta": {"id": "twin-multi-melta", "profiles": {"standard": _weapon("Twin multi-melta", 18.0, 2, 3, 9, -4, "D6", {"melta": 2, "twin-linked": true})}}}}, {"capacity": 12, "required": ["GREY KNIGHTS"], "required_any": ["INFANTRY"], "required_any_groups": ["venerable_dreadnought"], "double_space": ["TERMINATOR"], "identity_groups": {"venerable_dreadnought": {"display_name": "Grey Knights Venerable Dreadnought", "identities": ["grey-knights-venerable-dreadnought"], "capacity_by_wounds": false}}, "max_models_by_identity_group": {"venerable_dreadnought": 1}, "source_text": "This model has a transport capacity of 12 Grey Knights Infantry models and 1 Grey Knights Venerable Dreadnought model. Each Terminator model takes up the space of 2 models."})
		rec.wargear_costs = {"hurricane-bolter": 10}
		rec.damaged_w = "1-5"
		rec.base_size_source_note = "120 x 92mm flying base (120 mm circular proxy)"
		rec.source_option_descriptions = ["This model can be equipped with 2 hurricane bolters.", "This model’s twin assault cannon can be replaced with one of the following: - 1 twin heavy plasma cannon - 1 twin lascannon", "This model’s typhoon missile launcher can be replaced with one of the following: - 1 twin heavy bolter - 1 twin multi-melta"]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D6"},
			{"source_line": 2, "ability_id": "000008342", "name": "Hover", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Armoured Resilience", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "brotherhood-techmarine":
		var rec := _record("brotherhood-techmarine", "Brotherhood Techmarine", "000000399", "Brotherhood-Techmarine", {1: 75}, 1, 40.0,
			{"movement_inches": 6, "toughness": 5, "save_target": 2, "wounds": 4, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 0},
			["GREY KNIGHTS", "PSYKER", "CHARACTER", "INFANTRY", "IMPERIUM", "BROTHERHOOD TECHMARINE", "GRENADES"],
			[{"id": "forge-bolter", "profiles": {"standard": _weapon("Forge bolter", 24.0, 3, 2, 5, -1, 2, {})}}, {"id": "grav-pistol", "profiles": {"standard": _weapon("Grav-pistol", 12.0, 1, 2, 4, -1, 2, {"anti-vehicle": 2, "close-quarters": true})}}],
			[{"id": "omnissian-power-axe", "profiles": {"standard": _weapon("Omnissian power axe", 0.0, 4, 3, 6, -2, 2, {})}}, {"id": "servo-arms", "profiles": {"standard": _weapon("Servo-arms", 0.0, 1, 3, 8, -2, 3, {"extra-attacks": true})}}],
			["Deep Strike", "Leader", "Gate of Infinity", "Techmarine", "Blessing of the Omnissiah", "Guardians of the Machine"],
			["deep-strike", "leader", "gate-of-infinity", "gk-techmarine-lone-operative", "blessing-of-the-omnissiah", "guardians-of-the-machine"], [])
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000008346", "name": "Leader", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "000010345", "name": "Gate of Infinity", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Techmarine", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Blessing of the Omnissiah", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 6, "ability_id": "", "name": "Guardians of the Machine", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "grey-knights-venerable-dreadnought":
		var rec := _record("grey-knights-venerable-dreadnought", "Venerable Dreadnought", "000000400", "Venerable-Dreadnought", {1: 130}, 1, 60.0,
			{"movement_inches": 8, "toughness": 9, "save_target": 2, "wounds": 8, "leadership_target": 6, "objective_control": 3, "invulnerable_target": 0},
			["GREY KNIGHTS", "CHARACTER", "WALKER", "VEHICLE", "VENERABLE DREADNOUGHT", "IMPERIUM", "SMOKE", "PSYKER"],
			[{"id": "assault-cannon", "profiles": {"standard": _weapon("Assault cannon", 24.0, 6, 3, 6, 0, 1, {"devastating-wounds": true})}}, {"id": "storm-bolter", "profiles": {"standard": _weapon("Storm bolter", 24.0, 2, 3, 5, -1, 1, {"rapid-fire": 2})}}],
			[{"id": "dreadnought-combat-weapon", "profiles": {"standard": _weapon("Dreadnought combat weapon", 0.0, 5, 3, 12, -2, 3, {})}}],
			["Deadly Demise", "Deep Strike", "Gate of Infinity", "Guidance of the Ancients (Psychic)"],
			["deadly-demise-1", "deep-strike", "gate-of-infinity", "guidance-of-the-ancients"], [],
			{}, {1: 140}, {}, {"ranged": {"heavy-flamer": {"id": "heavy-flamer", "profiles": {"standard": _weapon("Heavy flamer", 12.0, "D6", 0, 5, -1, 1, {"ignores-cover": true, "torrent": true})}}, "heavy-plasma-cannon": {"id": "heavy-plasma-cannon", "profiles": {"standard": _weapon("Heavy plasma cannon – standard", 36.0, "D3", 3, 7, -2, 2, {"blast": 1}), "supercharge": _weapon("Heavy plasma cannon – supercharge", 36.0, "D3", 3, 8, -3, 3, {"blast": 1, "hazardous": true})}}, "twin-lascannon": {"id": "twin-lascannon", "profiles": {"standard": _weapon("Twin lascannon", 48.0, 1, 3, 12, -3, "D6+1", {"twin-linked": true})}}}})
		rec.source_option_descriptions = ["This model’s assault cannon can be replaced with one of the following: - 1 heavy plasma cannon - 1 twin lascannon", "This model’s storm bolter can be replaced with 1 heavy flamer."]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "1"},
			{"source_line": 2, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "000010345", "name": "Gate of Infinity", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Guidance of the Ancients (Psychic)", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "grand-master-in-nemesis-dreadknight":
		var rec := _record("grand-master-in-nemesis-dreadknight", "Grand Master In Nemesis Dreadknight", "000001360", "Grand-Master-In-Nemesis-Dreadknight", {1: 210}, 1, 120.0,
			{"movement_inches": 8, "toughness": 9, "save_target": 2, "wounds": 13, "leadership_target": 6, "objective_control": 4, "invulnerable_target": 4, "damaged_threshold": 4},
			["GREY KNIGHTS", "PSYKER", "GRAND MASTER IN NEMESIS DREADKNIGHT", "IMPERIUM", "WALKER", "CHARACTER", "VEHICLE"],
			[],
			[{"id": "dreadfists", "profiles": {"standard": _weapon("Dreadfists", 0.0, 6, 2, 6, -1, 1, {})}}],
			["Deadly Demise", "Deep Strike", "Gate of Infinity", "Surge of Wrath (Psychic)", "Warrior Strategist"],
			["deadly-demise-d3", "deep-strike", "gate-of-infinity", "surge-of-wrath", "warrior-strategist"], [],
			{}, {1: 225}, {}, {"ranged": {"fragstorm-grenade-launcher": {"id": "fragstorm-grenade-launcher", "profiles": {"standard": _weapon("Fragstorm grenade launcher", 18.0, "D6", 3, 4, 0, 1, {"blast": 1})}}, "gatling-psilencer": {"id": "gatling-psilencer", "profiles": {"standard": _weapon("Gatling psilencer", 24.0, 12, 3, 6, 0, 1, {"psychic": true, "sustained-hits": 1})}}, "heavy-incinerator": {"id": "heavy-incinerator", "profiles": {"standard": _weapon("Heavy incinerator", 18.0, "2D6", 0, 6, -1, 1, {"ignores-cover": true, "torrent": true})}}, "heavy-psycannon": {"id": "heavy-psycannon", "profiles": {"standard": _weapon("Heavy psycannon", 24.0, 6, 3, 10, -2, 3, {"ignores-cover": true, "psychic": true})}}, "sublimator": {"id": "sublimator", "profiles": {"standard": _weapon("Sublimator", 18.0, 2, 3, 9, -4, "D6", {"melta": 4, "psychic": true, "twin-linked": true})}}}, "melee": {"nemesis-daemon-greathammer": {"id": "nemesis-daemon-greathammer", "profiles": {"standard": _weapon("Nemesis daemon greathammer", 0.0, 5, 3, 14, -3, "D6+1", {"psychic": true})}}, "nemesis-flail": {"id": "nemesis-flail", "profiles": {"standard": _weapon("Nemesis flail", 0.0, 10, 2, 5, -1, 2, {"psychic": true})}}, "nemesis-greatsword": {"id": "nemesis-greatsword", "profiles": {"strike": _weapon("Nemesis greatsword – strike", 0.0, 5, 2, 10, -2, "D6", {"psychic": true}), "sweep": _weapon("Nemesis greatsword – sweep", 0.0, 10, 2, 5, -1, 1, {"psychic": true})}}, "nemesis-mace": {"id": "nemesis-mace", "profiles": {"standard": _weapon("Nemesis mace", 0.0, 5, 2, 6, -3, 3, {"anti-character": 2, "precision": true, "psychic": true})}}}})
		rec.wargear_costs = {"heavy-psycannon": 15, "sublimator": 15}
		rec.damaged_w = "1-4"
		rec.base_size_source_note = "120 x 92mm (120 mm circular proxy)"
		rec.source_option_descriptions = ["This model’s dreadfists can be replaced with one of the following: - 1 Nemesis daemon greathammer - 1 Nemesis flail - 1 Nemesis greatsword - 1 Nemesis mace", "This model can be equipped with up to two of the following, but cannot take duplicates: - 1 gatling psilencer - 1 heavy incinerator - 1 heavy psycannon - 1 sublimator", "This model can be equipped with 1 fragstorm grenade launcher."]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D3"},
			{"source_line": 2, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "000010345", "name": "Gate of Infinity", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Surge of Wrath (Psychic)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Warrior Strategist", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "brotherhood-librarian":
		var rec := _record("brotherhood-librarian", "Brotherhood Librarian", "000001361", "Brotherhood-Librarian", {1: 95}, 1, 40.0,
			{"movement_inches": 5, "toughness": 6, "save_target": 2, "wounds": 5, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 4},
			["GREY KNIGHTS", "IMPERIUM", "PSYKER", "TERMINATOR", "BROTHERHOOD LIBRARIAN", "INFANTRY", "CHARACTER"],
			[{"id": "vortex-of-doom", "profiles": {"standard": _weapon("Vortex of Doom", 18.0, "D6+3", 3, 8, -2, 2, {"blast": 1, "psychic": true})}}],
			[{"id": "nemesis-force-weapon", "profiles": {"standard": _weapon("Nemesis force weapon", 0.0, 4, 2, 6, -1, 2, {"psychic": true})}}],
			["Deep Strike", "Leader", "Gate of Infinity", "Sanctic Hood", "Haloed in Soulfire (Psychic)"],
			["deep-strike", "leader", "gate-of-infinity", "sanctic-hood", "haloed-in-soulfire"], [],
			{1: 105}, {}, {}, {"ranged": {"combi-weapon": {"id": "combi-weapon", "profiles": {"standard": _weapon("Combi-weapon", 24.0, 1, 4, 5, -1, 1, {"anti-infantry": 4, "devastating-wounds": true, "rapid-fire": 1})}}, "storm-bolter": {"id": "storm-bolter", "profiles": {"standard": _weapon("Storm bolter", 24.0, 2, 2, 5, -1, 1, {"rapid-fire": 2})}}}})
		rec.source_option_descriptions = ["This model can be equipped with one of the following: - 1 combi-weapon - 1 storm bolter"]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000008346", "name": "Leader", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "000010345", "name": "Gate of Infinity", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Sanctic Hood", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Haloed in Soulfire (Psychic)", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "brotherhood-chaplain":
		var rec := _record("brotherhood-chaplain", "Brotherhood Chaplain", "000001362", "Brotherhood-Chaplain", {1: 70}, 1, 40.0,
			{"movement_inches": 5, "toughness": 6, "save_target": 2, "wounds": 5, "leadership_target": 5, "objective_control": 1, "invulnerable_target": 4},
			["GREY KNIGHTS", "BROTHERHOOD CHAPLAIN", "PSYKER", "TERMINATOR", "CHARACTER", "INFANTRY", "IMPERIUM"],
			[{"id": "storm-bolter", "profiles": {"standard": _weapon("Storm bolter", 24.0, 2, 2, 5, -1, 1, {"rapid-fire": 2})}}],
			[{"id": "crozius-arcanum", "profiles": {"standard": _weapon("Crozius arcanum", 0.0, 5, 2, 6, -1, 2, {})}}],
			["Deep Strike", "Leader", "Gate of Infinity", "Zealous Path", "Litanies of Sanctity"],
			["deep-strike", "leader", "gate-of-infinity", "zealous-path", "litanies-of-sanctity"], [])
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000008346", "name": "Leader", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "000010345", "name": "Gate of Infinity", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Zealous Path", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Litanies of Sanctity", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "grey-knights-stormhawk-interceptor":
		var rec := _record("grey-knights-stormhawk-interceptor", "Stormhawk Interceptor", "000001363", "Stormhawk-Interceptor", {1: 160}, 1, 120.0,
			{"movement_inches": 0, "toughness": 9, "save_target": 3, "wounds": 10, "leadership_target": 6, "objective_control": 0, "invulnerable_target": 0},
			["GREY KNIGHTS", "FLY", "SMOKE", "IMPERIUM", "AIRCRAFT", "STORMHAWK INTERCEPTOR", "VEHICLE"],
			[{"id": "las-talon", "profiles": {"standard": _weapon("Las-talon", 24.0, 2, 3, 10, -3, "D6+1", {})}}, {"id": "skyhammer-missile-launcher", "profiles": {"standard": _weapon("Skyhammer missile launcher", 48.0, 3, 3, 8, -1, "D3", {"anti-fly": 2})}}, {"id": "twin-assault-cannon", "profiles": {"standard": _weapon("Twin assault cannon", 24.0, 6, 3, 6, 0, 1, {"devastating-wounds": true, "twin-linked": true})}}],
			[{"id": "armoured-hull", "profiles": {"standard": _weapon("Armoured hull", 0.0, 3, 4, 6, 0, 1, {})}}],
			["Deadly Demise", "Interceptor"],
			["deadly-demise-d3", "interceptor"], [],
			{}, {}, {}, {"ranged": {"icarus-stormcannon": {"id": "icarus-stormcannon", "profiles": {"standard": _weapon("Icarus stormcannon", 48.0, 6, 3, 7, -1, 2, {"anti-fly": 2})}}, "twin-heavy-bolter": {"id": "twin-heavy-bolter", "profiles": {"standard": _weapon("Twin heavy bolter", 36.0, 3, 3, 5, -1, 2, {"sustained-hits": 1, "twin-linked": true})}}, "typhoon-missile-launcher": {"id": "typhoon-missile-launcher", "profiles": {"frag": _weapon("Typhoon missile launcher – frag", 48.0, "2D6", 3, 4, 0, 1, {"blast": 1}), "krak": _weapon("Typhoon missile launcher – krak", 48.0, 2, 3, 9, -2, "D6", {})}}}})
		rec.base_size_source_note = "120 x 92mm flying base (120 mm circular proxy)"
		rec.source_option_descriptions = ["This model’s las-talon can be replaced with 1 icarus stormcannon.", "This model’s skyhammer missile launcher can be replaced with one of the following: - 1 twin heavy bolter - 1 typhoon missile launcher"]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D3"},
			{"source_line": 2, "ability_id": "", "name": "Interceptor", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "grey-knights-stormtalon-gunship":
		var rec := _record("grey-knights-stormtalon-gunship", "Stormtalon Gunship", "000001364", "Stormtalon-Gunship", {1: 170}, 1, 120.0,
			{"movement_inches": 0, "toughness": 9, "save_target": 3, "wounds": 10, "leadership_target": 6, "objective_control": 0, "invulnerable_target": 0},
			["GREY KNIGHTS", "VEHICLE", "STORMTALON GUNSHIP", "AIRCRAFT", "IMPERIUM", "FLY"],
			[{"id": "skyhammer-missile-launcher", "profiles": {"standard": _weapon("Skyhammer missile launcher", 48.0, 3, 3, 8, -1, "D3", {"anti-fly": 2})}}, {"id": "twin-assault-cannon", "profiles": {"standard": _weapon("Twin assault cannon", 24.0, 6, 3, 6, 0, 1, {"devastating-wounds": true, "twin-linked": true})}}],
			[{"id": "armoured-hull", "profiles": {"standard": _weapon("Armoured hull", 0.0, 3, 4, 6, 0, 1, {})}}],
			["Deadly Demise", "Strafing Run"],
			["deadly-demise-d3", "strafing-run"], [],
			{}, {}, {}, {"ranged": {"twin-heavy-bolter": {"id": "twin-heavy-bolter", "profiles": {"standard": _weapon("Twin heavy bolter", 36.0, 3, 3, 5, -1, 2, {"sustained-hits": 1, "twin-linked": true})}}, "twin-lascannon": {"id": "twin-lascannon", "profiles": {"standard": _weapon("Twin lascannon", 48.0, 1, 3, 12, -3, "D6+1", {"twin-linked": true})}}, "typhoon-missile-launcher": {"id": "typhoon-missile-launcher", "profiles": {"frag": _weapon("Typhoon missile launcher – frag", 48.0, "2D6", 3, 4, 0, 1, {"blast": 1}), "krak": _weapon("Typhoon missile launcher – krak", 48.0, 2, 3, 9, -2, "D6", {})}}}})
		rec.base_size_source_note = "120 x 92mm flying base (120 mm circular proxy)"
		rec.source_option_descriptions = ["This model’s skyhammer missile launcher can be replaced with one of the following: - 1 twin heavy bolter - 1 twin lascannon - 1 typhoon missile launcher"]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D3"},
			{"source_line": 2, "ability_id": "", "name": "Strafing Run", "model_role": "", "type": "Datasheet", "parameter": ""},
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
		"source_url": "https://wahapedia.ru/wh40k11ed/factions/grey-knights/" + slug,
		"points_by_models": costs.duplicate(true), "construction_model_sizes": costs.keys(),
		"models": default_models, "base_size_source_mm": base_size_mm, "base_radius_inches": float(base_size_mm) / 50.8,
		"stats": stats.duplicate(true), "keywords": keywords.duplicate(), "ranged": ranged.duplicate(true), "melee": melee.duplicate(true),
		"source_ability_names": ability_names.duplicate(), "supported_rule_ids": supported_rules.duplicate(),
		"unsupported_abilities": unsupported_abilities.duplicate(), "source_scope": "Grey Knights App v1.1"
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
