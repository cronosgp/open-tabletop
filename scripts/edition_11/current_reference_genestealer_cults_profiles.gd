extends RefCounted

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
	if source == "patriarch":
		var rec := _record("patriarch", "Patriarch", "000000507", "Patriarch", {1: 80}, 1, 50.0,
			{"movement_inches": 8, "toughness": 5, "save_target": 4, "wounds": 6, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 4},
			["GENESTEALER CULTS", "INFANTRY", "GREAT DEVOURER", "CHARACTER", "PATRIARCH", "PSYKER"],
			[],
			[{"id": "patriarchs-claws", "profiles": {"standard": _weapon("Patriarch's claws", 0.0, 5, 2, 6, -2, 2, {"devastating-wounds": true, "twin-linked": true})}}],
			["Deep Strike", "Infiltrators", "Leader", "Might From Beyond", "Cosmic Horror (Psychic)", "Psychic Familiar", "SUPREME COMMANDER"],
			["deep-strike", "infiltrators", "leader", "might-from-beyond", "cosmic-horror", "psychic-familiar", "supreme-commander"], [])
		rec.max_supported_copies = 1
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000008345", "name": "Infiltrators", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "000008346", "name": "Leader", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Might From Beyond", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Cosmic Horror (Psychic)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 6, "ability_id": "", "name": "Psychic Familiar", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 7, "ability_id": "", "name": "SUPREME COMMANDER", "model_role": "", "type": "Special", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "magus":
		var rec := _record("magus", "Magus", "000000508", "Magus", {1: 50}, 1, 32.0,
			{"movement_inches": 6, "toughness": 3, "save_target": 5, "wounds": 4, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 5},
			["GENESTEALER CULTS", "MAGUS", "GREAT DEVOURER", "PSYKER", "INFANTRY", "CHARACTER"],
			[{"id": "autopistol", "profiles": {"standard": _weapon("Autopistol", 12.0, 1, 3, 3, 0, 1, {"close-quarters": true})}}],
			[{"id": "magus-stave", "profiles": {"standard": _weapon("Magus stave", 0.0, 3, 3, 5, -1, "D3", {"psychic": true})}}],
			["Deep Strike", "Leader", "Spiritual Leader", "Mind Control (Psychic)", "Psychic Familiar"],
			["deep-strike", "leader", "spiritual-leader", "mind-control", "psychic-familiar"], [])
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000008346", "name": "Leader", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Spiritual Leader", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Mind Control (Psychic)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Psychic Familiar", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "primus":
		var rec := _record("primus", "Primus", "000000509", "Primus", {1: 60}, 1, 32.0,
			{"movement_inches": 6, "toughness": 3, "save_target": 5, "wounds": 4, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 5},
			["GENESTEALER CULTS", "INFANTRY", "CHARACTER", "GREAT DEVOURER", "PRIMUS"],
			[{"id": "scoped-needle-pistol", "profiles": {"standard": _weapon("Scoped needle pistol", 18.0, 1, 2, 1, 0, "D3", {"anti-infantry": 2, "close-quarters": true, "ignores-cover": true})}}],
			[{"id": "cult-bonesword", "profiles": {"standard": _weapon("Cult bonesword", 0.0, 5, 2, 5, -2, 1, {})}}, {"id": "toxin-injector-claw", "profiles": {"standard": _weapon("Toxin injector claw", 0.0, 2, 2, 2, 0, "D3", {"anti-infantry": 2, "extra-attacks": true})}}],
			["Deep Strike", "Leader", "Cult Demagogue", "Decoys and Misdirection"],
			["deep-strike", "leader", "cult-demagogue", "decoys-and-misdirection"], [])
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000008346", "name": "Leader", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Cult Demagogue", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Decoys and Misdirection", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "acolyte-iconward":
		var rec := _record("acolyte-iconward", "Acolyte Iconward", "000000510", "Acolyte-Iconward", {1: 50}, 1, 32.0,
			{"movement_inches": 6, "toughness": 4, "save_target": 5, "wounds": 3, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 0},
			["GENESTEALER CULTS", "GRENADES", "CHARACTER", "GREAT DEVOURER", "ACOLYTE ICONWARD", "INFANTRY"],
			[{"id": "autopistol", "profiles": {"standard": _weapon("Autopistol", 12.0, 1, 3, 3, 0, 1, {"close-quarters": true})}}],
			[{"id": "cult-claws", "profiles": {"standard": _weapon("Cult claws", 0.0, 4, 3, 4, -1, 1, {})}}],
			["Deep Strike", "Leader", "Scouts 6\"", "Nexus of Devotion", "Summon the Cult"],
			["deep-strike", "leader", "scouts-6", "nexus-of-devotion", "summon-the-cult"], [])
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000008346", "name": "Leader", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "000008344", "name": "Scouts", "model_role": "", "type": "Core", "parameter": "6\""},
			{"source_line": 4, "ability_id": "", "name": "Nexus of Devotion", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Summon the Cult", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "acolyte-hybrids-with-autopistols":
		var rec := _record("acolyte-hybrids-with-autopistols", "Acolyte Hybrids With Autopistols", "000000511", "Acolyte-Hybrids-With-Autopistols", {5: 65, 10: 120}, 5, 32.0,
			{"movement_inches": 6, "toughness": 4, "save_target": 5, "wounds": 1, "leadership_target": 7, "objective_control": 2, "invulnerable_target": 0},
			["GENESTEALER CULTS", "GREAT DEVOURER", "INFANTRY", "BATTLELINE", "GRENADES", "ACOLYTE HYBRIDS", "ACOLYTE HYBRIDS WITH AUTOPISTOLS"],
			[{"id": "autopistol", "profiles": {"standard": _weapon("Autopistol", 12.0, 1, 4, 3, 0, 1, {"close-quarters": true})}}],
			[{"id": "cult-claws-and-knife", "profiles": {"standard": _weapon("Cult claws and knife", 0.0, 3, 3, 4, -1, 1, {})}}],
			["Deep Strike", "Cult Ambush", "Claimed for the Cult", "Cult Icon"],
			["deep-strike", "cult-ambush", "claimed-for-the-cult", "cult-icon"], [],
			{}, {}, {},
			{
				"melee": {
					"heavy-mining-tool": {"id": "heavy-mining-tool", "profiles": {"standard": _weapon("Heavy mining tool", 0.0, 2, 3, 5, -2, 3, {"anti-vehicle": 4})}},
					"leaders-bio-weapons": {"id": "leaders-bio-weapons", "profiles": {"standard": _weapon("Leader's bio-weapons", 0.0, 5, 3, 5, -2, 1, {})}}
				}
			})
		rec.model_roles = ["1 Acolyte Leader", "4-9 Acolyte Hybrids"]
		rec.source_option_descriptions = [
			"One Acolyte Hybrid's autopistol can be replaced with 1 cult icon.",
			"For every 5 models in this unit, up to 3 Acolyte Hybrids can each have their autopistol and cult claws and knife replaced with 1 heavy mining tool.",
			"The Acolyte Leader's cult claws and knife can be replaced with 1 Leader's bio-weapons."
		]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000008501", "name": "Cult Ambush", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Claimed for the Cult", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Cult Icon", "model_role": "", "type": "Wargear", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "neophyte-hybrids":
		var rec := _record("neophyte-hybrids", "Neophyte Hybrids", "000000512", "Neophyte-Hybrids", {10: 70, 20: 135}, 10, 25.0,
			{"movement_inches": 6, "toughness": 3, "save_target": 5, "wounds": 1, "leadership_target": 7, "objective_control": 2, "invulnerable_target": 0},
			["GENESTEALER CULTS", "GRENADES", "GREAT DEVOURER", "NEOPHYTE HYBRIDS", "INFANTRY", "BATTLELINE"],
			[
				{"id": "autopistol", "profiles": {"standard": _weapon("Autopistol", 12.0, 1, 4, 3, 0, 1, {"close-quarters": true})}},
				{"id": "hybrid-firearm", "profiles": {"standard": _weapon("Hybrid firearm", 24.0, 1, 4, 3, 0, 1, {"rapid-fire": 1})}}
			],
			[{"id": "close-combat-weapon", "profiles": {"standard": _weapon("Close combat weapon", 0.0, 1, 4, 3, 0, 1, {})}}],
			["Deep Strike", "Cult Ambush", "A Plan Generations in the Making", "Cult Icon"],
			["deep-strike", "cult-ambush", "a-plan-generations-in-the-making", "cult-icon"], [],
			{}, {}, {},
			{
				"ranged": {
					"anointed-pistol": {"id": "anointed-pistol", "profiles": {"standard": _weapon("Anointed pistol", 12.0, 1, 4, 4, 0, 1, {"close-quarters": true})}},
					"flamer": {"id": "flamer", "profiles": {"standard": _weapon("Flamer", 12.0, "D6", 0, 4, 0, 1, {"ignores-cover": true, "torrent": true})}},
					"grenade-launcher": {"id": "grenade-launcher", "profiles": {"frag": _weapon("Grenade launcher - frag", 24.0, "D3", 4, 4, 0, 1, {"blast": 1}), "krak": _weapon("Grenade launcher - krak", 24.0, 1, 4, 9, -2, "D3", {})}},
					"heavy-stubber": {"id": "heavy-stubber", "profiles": {"standard": _weapon("Heavy stubber", 36.0, 3, 4, 4, 0, 1, {"rapid-fire": 3})}},
					"mining-laser": {"id": "mining-laser", "profiles": {"standard": _weapon("Mining laser", 24.0, 1, 5, 10, -3, "D6+1", {"heavy": true})}},
					"seismic-cannon": {"id": "seismic-cannon", "profiles": {"standard": _weapon("Seismic cannon", 24.0, 2, 5, 6, -1, "D3", {"heavy": true, "rapid-fire": 2})}},
					"webber": {"id": "webber", "profiles": {"standard": _weapon("Webber", 12.0, "D6", 0, 2, 0, 1, {"devastating-wounds": true, "torrent": true})}}
				},
				"melee": {
					"chainsword": {"id": "chainsword", "profiles": {"standard": _weapon("Chainsword", 0.0, 2, 4, 3, 0, 1, {})}},
					"power-weapon": {"id": "power-weapon", "profiles": {"standard": _weapon("Power weapon", 0.0, 1, 4, 4, -2, 1, {})}}
				}
			})
		rec.model_roles = ["1 Neophyte Leader", "9-19 Neophyte Hybrids"]
		rec.base_size_source_note = "25mm (32mm if equipped with Heavy Mining Weapon)"
		rec.source_option_descriptions = [
			"One Neophyte Hybrid equipped with a Hybrid firearm can be equipped with 1 cult icon.",
			"For every 10 models in this unit, up to 2 Neophyte Hybrids can each have their Hybrid firearm replaced with one of the following: Heavy stubber*, Mining laser*, Seismic cannon* (* To a maximum of 1 per 10 models in this unit.)",
			"For every 10 models in this unit, up to 2 Neophyte Hybrids can each have their Hybrid firearm replaced with one of the following: Flamer*, Grenade launcher*, Webber* (* To a maximum of 1 per 10 models in this unit.)",
			"The Neophyte Leader's Hybrid firearm and close combat weapon can be replaced with 1 of the following: 1 anointed pistol and 1 chainsword; 1 anointed pistol and 1 power weapon."
		]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000008501", "name": "Cult Ambush", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "A Plan Generations in the Making", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Cult Icon", "model_role": "", "type": "Wargear", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "hybrid-metamorphs":
		var rec := _record("hybrid-metamorphs", "Hybrid Metamorphs", "000000513", "Hybrid-Metamorphs", {5: 75, 10: 140}, 5, 32.0,
			{"movement_inches": 6, "toughness": 4, "save_target": 5, "wounds": 1, "leadership_target": 7, "objective_control": 1, "invulnerable_target": 0, "feel_no_pain": [{"target": 5, "against": "any"}]},
			["GENESTEALER CULTS", "GREAT DEVOURER", "HYBRID METAMORPHS", "INFANTRY", "GRENADES"],
			[{"id": "autopistol", "profiles": {"standard": _weapon("Autopistol", 12.0, 1, 4, 3, 0, 1, {"close-quarters": true})}}],
			[{"id": "metamorph-mutations", "profiles": {"strike": _weapon("Metamorph mutations - strike", 0.0, 3, 3, 5, -1, 2, {}), "sweep": _weapon("Metamorph mutations - sweep", 0.0, 5, 3, 4, -1, 1, {})}}],
			["Deep Strike", "Feel No Pain 5+", "Scouts 6\"", "Cult Ambush", "Brood Surge", "Cult Icon"],
			["deep-strike", "feel-no-pain-5", "scouts-6", "cult-ambush", "brood-surge", "cult-icon"], [],
			{}, {5: 85, 10: 150}, {},
			{
				"ranged": {"hand-flamer": {"id": "hand-flamer", "profiles": {"standard": _weapon("Hand flamer", 12.0, "D6", 0, 3, 0, 1, {"close-quarters": true, "ignores-cover": true, "torrent": true})}}},
				"melee": {"leaders-bio-weapons": {"id": "leaders-bio-weapons", "profiles": {"standard": _weapon("Leader's bio-weapons", 0.0, 5, 3, 5, -1, 2, {})}}}
			})
		rec.model_roles = ["1 Metamorph Leader", "4-9 Hybrid Metamorphs"]
		rec.source_option_descriptions = [
			"Any number of models can each have their autopistol replaced with 1 hand flamer.",
			"One Hybrid Metamorph's autopistol can be replaced with 1 cult icon."
		]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000008338", "name": "Feel No Pain", "model_role": "", "type": "Core", "parameter": "5+"},
			{"source_line": 3, "ability_id": "000008344", "name": "Scouts", "model_role": "", "type": "Core", "parameter": "6\""},
			{"source_line": 4, "ability_id": "000008501", "name": "Cult Ambush", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Brood Surge", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 6, "ability_id": "", "name": "Cult Icon", "model_role": "", "type": "Wargear", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "aberrants":
		var rec := _record("aberrants", "Aberrants", "000000514", "Aberrants", {5: 140, 10: 280}, 5, 32.0,
			{"movement_inches": 6, "toughness": 6, "save_target": 5, "wounds": 3, "leadership_target": 7, "objective_control": 1, "invulnerable_target": 0, "feel_no_pain": [{"target": 5, "against": "any"}]},
			["GENESTEALER CULTS", "INFANTRY", "ABERRANTS", "GREAT DEVOURER"],
			[],
			[{"id": "aberrant-weapons", "profiles": {"standard": _weapon("Aberrant weapons", 0.0, 3, 3, 7, -2, 2, {})}}],
			["Deep Strike", "Feel No Pain 5+", "Cult Ambush", "Hulking Bodyguards"],
			["deep-strike", "feel-no-pain-5", "cult-ambush", "hulking-bodyguards"], [],
			{}, {5: 150, 10: 290}, {})
		rec.model_roles = ["1 Aberrant Hypermorph", "4-9 Aberrants"]
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000008338", "name": "Feel No Pain", "model_role": "", "type": "Core", "parameter": "5+"},
			{"source_line": 3, "ability_id": "000008501", "name": "Cult Ambush", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Hulking Bodyguards", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "purestrain-genestealers":
		var rec := _record("purestrain-genestealers", "Purestrain Genestealers", "000000515", "Purestrain-Genestealers", {5: 75, 10: 140}, 5, 32.0,
			{"movement_inches": 8, "toughness": 4, "save_target": 5, "wounds": 2, "leadership_target": 7, "objective_control": 1, "invulnerable_target": 5},
			["GENESTEALER CULTS", "PURESTRAIN GENESTEALERS", "GREAT DEVOURER", "INFANTRY"],
			[],
			[{"id": "cult-claws-and-talons", "profiles": {"standard": _weapon("Cult claws and talons", 0.0, 4, 2, 4, -2, 1, {})}}],
			["Deep Strike", "Infiltrators", "Cult Ambush", "Swift and Deadly"],
			["deep-strike", "infiltrators", "cult-ambush", "swift-and-deadly"], [],
			{}, {5: 85, 10: 150}, {})
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000008345", "name": "Infiltrators", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "000008501", "name": "Cult Ambush", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Swift and Deadly", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "goliath-truck":
		var rec := _record("goliath-truck", "Goliath Truck", "000000516", "Goliath-Truck", {1: 75}, 1, 120.0,
			{"movement_inches": 12, "toughness": 9, "save_target": 3, "wounds": 10, "leadership_target": 7, "objective_control": 2, "invulnerable_target": 0},
			["GENESTEALER CULTS", "DEDICATED TRANSPORT", "GOLIATH TRUCK", "GREAT DEVOURER", "FRAME", "TRANSPORT", "VEHICLE"],
			[
				{"id": "demolition-charge-cache", "profiles": {"standard": _weapon("Demolition charge cache", 8.0, "D6", 5, 9, -2, 2, {"assault": true, "blast": 1, "hazardous": true})}},
				{"id": "heavy-stubber", "profiles": {"standard": _weapon("Heavy stubber", 36.0, 3, 4, 4, 0, 1, {"rapid-fire": 3})}},
				{"id": "twin-autocannon", "profiles": {"standard": _weapon("Twin autocannon", 48.0, 2, 4, 9, -1, 3, {"twin-linked": true})}}
			],
			[{"id": "armoured-hull", "profiles": {"standard": _weapon("Armoured hull", 0.0, 3, 4, 6, 0, 1, {})}}],
			["Deadly Demise", "Firing Deck", "Fire Support"],
			["deadly-demise-d3", "firing-deck", "fire-support"], [],
			{}, {}, {1: 85}, {},
			{"capacity": 12, "firing_deck": 6, "required": ["GENESTEALER CULTS", "INFANTRY"], "abilities": [{"name": "Firing Deck", "parameter": "6"}], "source_text": "This model has a transport capacity of 12 Genestealer Cults Infantry models."})
		rec.base_size_source = "Use model"
		rec.base_size_source_note = "Use model (120 mm circular proxy)"
		rec.base_geometry = "circular vehicle proxy"
		rec.geometry_scope = "Game proxy only; this vehicle's exact source footprint is outside the local geometry model."
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D3"},
			{"source_line": 2, "ability_id": "000008334", "name": "Firing Deck", "model_role": "", "type": "Core", "parameter": "6"},
			{"source_line": 3, "ability_id": "", "name": "Fire Support", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "goliath-rockgrinder":
		var rec := _record("goliath-rockgrinder", "Goliath Rockgrinder", "000000521", "Goliath-Rockgrinder", {1: 110}, 1, 120.0,
			{"movement_inches": 12, "toughness": 10, "save_target": 3, "wounds": 10, "leadership_target": 7, "objective_control": 3, "invulnerable_target": 0, "damaged_threshold": 3},
			["GENESTEALER CULTS", "VEHICLE", "TRANSPORT", "FRAME", "GREAT DEVOURER", "GOLIATH ROCKGRINDER"],
			[
				{"id": "heavy-mining-laser", "profiles": {"standard": _weapon("Heavy mining laser", 36.0, "D3", 4, 12, -3, "D6+1", {"blast": 1})}},
				{"id": "heavy-stubber", "profiles": {"standard": _weapon("Heavy stubber", 36.0, 3, 4, 4, 0, 1, {"rapid-fire": 3})}},
				{"id": "demolition-charge-cache", "profiles": {"standard": _weapon("Demolition charge cache", 8.0, "D6", 5, 9, -2, 2, {"assault": true, "blast": 1, "hazardous": true})}}
			],
			[{"id": "drilldozer-blade", "profiles": {"standard": _weapon("Drilldozer blade", 0.0, 8, 3, 10, -2, 2, {})}}],
			["Deadly Demise", "Firing Deck", "Grinding Line-breaker"],
			["deadly-demise-d3", "firing-deck", "grinding-line-breaker"], [],
			{}, {1: 120}, {},
			{
				"ranged": {
					"clearance-incinerator": {"id": "clearance-incinerator", "profiles": {"standard": _weapon("Clearance incinerator", 12.0, "2D6", 0, 6, -1, 1, {"ignores-cover": true, "torrent": true})}},
					"heavy-seismic-cannon": {"id": "heavy-seismic-cannon", "profiles": {"standard": _weapon("Heavy seismic cannon", 24.0, 4, 4, 8, -2, "D3", {"rapid-fire": 2})}}
				}
			},
			{"capacity": 6, "firing_deck": 6, "required": ["GENESTEALER CULTS", "INFANTRY"], "abilities": [{"name": "Firing Deck", "parameter": "6"}], "source_text": "This model has a transport capacity of 6 Genestealer Cults Infantry models."})
		rec.damaged_w = "1-3"
		rec.base_size_source = "Use model"
		rec.base_size_source_note = "Use model (120 mm circular proxy)"
		rec.base_geometry = "circular vehicle proxy"
		rec.geometry_scope = "Game proxy only; this vehicle's exact source footprint is outside the local geometry model."
		rec.source_option_descriptions = [
			"This model's heavy mining laser can be replaced with one of the following: 1 clearance incinerator; 1 heavy seismic cannon."
		]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D3"},
			{"source_line": 2, "ability_id": "000008334", "name": "Firing Deck", "model_role": "", "type": "Core", "parameter": "6"},
			{"source_line": 3, "ability_id": "", "name": "Grinding Line-breaker", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "abominant":
		var rec := _record("abominant", "Abominant", "000001546", "Abominant", {1: 85}, 1, 40.0,
			{"movement_inches": 6, "toughness": 6, "save_target": 5, "wounds": 5, "leadership_target": 7, "objective_control": 1, "invulnerable_target": 0, "feel_no_pain": [{"target": 5, "against": "any"}]},
			["GENESTEALER CULTS", "ABOMINANT", "GREAT DEVOURER", "CHARACTER", "INFANTRY"],
			[],
			[{"id": "power-sledgehammer", "profiles": {"standard": _weapon("Power sledgehammer", 0.0, 4, 3, 12, -2, "D6+1", {})}}],
			["Deep Strike", "Feel No Pain 5+", "Leader", "The Chosen One", "Regenerating Gene-mass"],
			["deep-strike", "feel-no-pain-5", "leader", "the-chosen-one", "regenerating-gene-mass"], [],
			{}, {1: 95}, {})
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000008338", "name": "Feel No Pain", "model_role": "", "type": "Core", "parameter": "5+"},
			{"source_line": 3, "ability_id": "000008346", "name": "Leader", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "The Chosen One", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Regenerating Gene-mass", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "jackal-alphus":
		var rec := _record("jackal-alphus", "Jackal Alphus", "000001565", "Jackal-Alphus", {1: 55}, 1, 60.0,
			{"movement_inches": 12, "toughness": 4, "save_target": 5, "wounds": 4, "leadership_target": 7, "objective_control": 1, "invulnerable_target": 0},
			["GENESTEALER CULTS", "CHARACTER", "MOUNTED", "GRENADES", "JACKAL ALPHUS", "GREAT DEVOURER"],
			[
				{"id": "autopistol", "profiles": {"standard": _weapon("Autopistol", 12.0, 1, 3, 3, 0, 1, {"close-quarters": true})}},
				{"id": "cult-sniper-rifle", "profiles": {"standard": _weapon("Cult sniper rifle", 36.0, 1, 3, 5, -2, 3, {"heavy": true, "precision": true})}}
			],
			[{"id": "close-combat-weapon", "profiles": {"standard": _weapon("Close combat weapon", 0.0, 3, 3, 3, 0, 1, {})}}],
			["Leader", "Scouts 9\"", "Stealth", "Priority Target", "Master Outrider"],
			["leader", "scouts-9", "stealth", "priority-target", "master-outrider"], [])
		rec.base_size_source_note = "60 x 35.5mm (60 mm circular proxy)"
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008346", "name": "Leader", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000008344", "name": "Scouts", "model_role": "", "type": "Core", "parameter": "9\""},
			{"source_line": 3, "ability_id": "000008337", "name": "Stealth", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Priority Target", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Master Outrider", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "clamavus":
		var rec := _record("clamavus", "Clamavus", "000001567", "Clamavus", {1: 50}, 1, 32.0,
			{"movement_inches": 6, "toughness": 3, "save_target": 5, "wounds": 3, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 0},
			["GENESTEALER CULTS", "CLAMAVUS", "GREAT DEVOURER", "CHARACTER", "INFANTRY"],
			[{"id": "autopistol", "profiles": {"standard": _weapon("Autopistol", 12.0, 1, 3, 3, 0, 1, {"close-quarters": true})}}],
			[{"id": "close-combat-weapon", "profiles": {"standard": _weapon("Close combat weapon", 0.0, 2, 3, 3, 0, 1, {})}}],
			["Deep Strike", "Support", "Voice of New Truths", "Scrambler Array"],
			["deep-strike", "support", "voice-of-new-truths", "scrambler-array"], [])
		rec.source_is_support = true
		rec.source_bodyguard_datasheet_ids = ["000003716", "000000511", "000000512", "000000513"]
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000010857", "name": "Support", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Voice of New Truths", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Scrambler Array", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "locus":
		var rec := _record("locus", "Locus", "000001568", "Locus", {1: 35}, 1, 32.0,
			{"movement_inches": 6, "toughness": 4, "save_target": 5, "wounds": 3, "leadership_target": 7, "objective_control": 1, "invulnerable_target": 4},
			["GENESTEALER CULTS", "GREAT DEVOURER", "LOCUS", "INFANTRY", "CHARACTER"],
			[],
			[{"id": "locus-blades", "profiles": {"standard": _weapon("Locus blades", 0.0, 5, 2, 5, -2, 2, {})}}],
			["Deep Strike", "Fights First", "Support", "Sudden Assault", "Bodyguard"],
			["deep-strike", "fights-first", "support", "sudden-assault", "bodyguard"], [])
		rec.source_is_support = true
		rec.source_bodyguard_datasheet_ids = ["000000512", "000000513", "000003716", "000000511"]
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000008340", "name": "Fights First", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "000010857", "name": "Support", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Sudden Assault", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Bodyguard", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "sanctus":
		var rec := _record("sanctus", "Sanctus", "000001569", "Sanctus", {1: 60}, 1, 32.0,
			{"movement_inches": 6, "toughness": 3, "save_target": 5, "wounds": 3, "leadership_target": 7, "objective_control": 1, "invulnerable_target": 5},
			["GENESTEALER CULTS", "SANCTUS", "CHARACTER", "INFANTRY", "GREAT DEVOURER"],
			[],
			[{"id": "sanctus-bio-dagger", "profiles": {"standard": _weapon("Sanctus bio-dagger", 0.0, 6, 2, 3, -2, 2, {"anti-infantry": 3, "precision": true})}}],
			["Deep Strike", "Infiltrators", "Lone Operative", "Stealth", "Creeping Shadow", "Cloaked Assassin", "Psychic Spoor"],
			["deep-strike", "infiltrators", "lone-operative", "stealth", "creeping-shadow", "cloaked-assassin", "psychic-spoor"], [],
			{}, {}, {},
			{
				"ranged": {"cult-sniper-rifle": {"id": "cult-sniper-rifle", "profiles": {"standard": _weapon("Cult sniper rifle", 36.0, 1, 3, 7, -2, 3, {"anti-psyker": 2, "heavy": true, "precision": true})}}},
				"melee": {"close-combat-weapon": {"id": "close-combat-weapon", "profiles": {"standard": _weapon("Close combat weapon", 0.0, 2, 3, 3, 0, 1, {})}}}
			})
		rec.source_option_descriptions = [
			"This model's Sanctus bio-dagger can be replaced with 1 cult sniper rifle and 1 close combat weapon."
		]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000008345", "name": "Infiltrators", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "000008336", "name": "Lone Operative", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 4, "ability_id": "000008337", "name": "Stealth", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Creeping Shadow", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 6, "ability_id": "", "name": "Cloaked Assassin", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 7, "ability_id": "", "name": "Psychic Spoor", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "kelermorph":
		var rec := _record("kelermorph", "Kelermorph", "000001570", "Kelermorph", {1: 60}, 1, 32.0,
			{"movement_inches": 6, "toughness": 3, "save_target": 5, "wounds": 3, "leadership_target": 7, "objective_control": 1, "invulnerable_target": 5},
			["GENESTEALER CULTS", "KELERMORPH", "GREAT DEVOURER", "CHARACTER", "INFANTRY"],
			[{"id": "liberator-autostubs", "profiles": {"standard": _weapon("Liberator autostubs", 12.0, 6, 2, 6, -2, 1, {"close-quarters": true, "devastating-wounds": true})}}],
			[{"id": "close-combat-weapon", "profiles": {"standard": _weapon("Close combat weapon", 0.0, 3, 3, 3, 0, 1, {})}}],
			["Deep Strike", "Lone Operative", "Heroic Fusillade", "Hypersensory Abilities"],
			["deep-strike", "lone-operative", "heroic-fusillade", "hypersensory-abilities"], [])
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000008336", "name": "Lone Operative", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Heroic Fusillade", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Hypersensory Abilities", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "nexos":
		var rec := _record("nexos", "Nexos", "000001571", "Nexos", {1: 50}, 1, 40.0,
			{"movement_inches": 6, "toughness": 3, "save_target": 5, "wounds": 3, "leadership_target": 7, "objective_control": 1, "invulnerable_target": 0},
			["GENESTEALER CULTS", "NEXOS", "GREAT DEVOURER", "CHARACTER", "INFANTRY"],
			[{"id": "autopistol", "profiles": {"standard": _weapon("Autopistol", 12.0, 1, 3, 3, 0, 1, {"close-quarters": true})}}],
			[{"id": "close-combat-weapon", "profiles": {"standard": _weapon("Close combat weapon", 0.0, 2, 3, 3, 0, 1, {})}}],
			["Deep Strike", "Support", "Battlefield Analysis", "Cult Infiltration"],
			["deep-strike", "support", "battlefield-analysis", "cult-infiltration"], [])
		rec.source_is_support = true
		rec.source_bodyguard_datasheet_ids = ["000000513", "000000512", "000000511", "000003716"]
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000010857", "name": "Support", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Battlefield Analysis", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Cult Infiltration", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "biophagus":
		var rec := _record("biophagus", "Biophagus", "000001572", "Biophagus", {1: 50}, 1, 25.0,
			{"movement_inches": 6, "toughness": 3, "save_target": 5, "wounds": 3, "leadership_target": 7, "objective_control": 1, "invulnerable_target": 0},
			["GENESTEALER CULTS", "INFANTRY", "BIOPHAGUS", "GREAT DEVOURER", "CHARACTER"],
			[
				{"id": "autopistol", "profiles": {"standard": _weapon("Autopistol", 12.0, 1, 3, 3, 0, 1, {"close-quarters": true})}},
				{"id": "chemical-vials", "profiles": {"standard": _weapon("Chemical vials", 6.0, 1, 3, 1, -1, 2, {"anti-infantry": 2})}}
			],
			[{"id": "injector-goad", "profiles": {"standard": _weapon("Injector goad", 0.0, 1, 3, 2, 0, "D3", {"anti-infantry": 2})}}],
			["Deep Strike", "Support", "Twisted Science", "Biological Warfare", "Alchemicus Familiar"],
			["deep-strike", "support", "twisted-science", "biological-warfare", "alchemicus-familiar"], [])
		rec.source_is_support = true
		rec.source_bodyguard_datasheet_ids = ["000003716", "000000511", "000000512", "000000513", "000000514"]
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000010857", "name": "Support", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Twisted Science", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Biological Warfare", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Alchemicus Familiar", "model_role": "", "type": "Wargear", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "achilles-ridgerunners":
		var rec := _record("achilles-ridgerunners", "Achilles Ridgerunners", "000001573", "Achilles-Ridgerunners", {1: 95, 2: 160}, 1, 120.0,
			{"movement_inches": 12, "toughness": 7, "save_target": 3, "wounds": 8, "leadership_target": 7, "objective_control": 3, "invulnerable_target": 0},
			["GENESTEALER CULTS", "ACHILLES RIDGERUNNERS", "GREAT DEVOURER", "VEHICLE"],
			[
				{"id": "heavy-mining-laser", "profiles": {"standard": _weapon("Heavy mining laser", 36.0, "D3", 4, 12, -3, "D6+1", {"blast": 1})}},
				{"id": "twin-heavy-stubber", "profiles": {"standard": _weapon("Twin heavy stubber", 36.0, 3, 4, 4, 0, 1, {"rapid-fire": 3, "twin-linked": true})}}
			],
			[{"id": "armoured-hull", "profiles": {"standard": _weapon("Armoured hull", 0.0, 3, 4, 5, 0, 1, {})}}],
			["Deadly Demise", "Scouts 9\"", "Crossfire", "Flare Launcher", "Spotter", "Survey Augur"],
			["deadly-demise-1", "scouts-9", "crossfire", "flare-launcher", "spotter", "survey-augur"], [],
			{}, {1: 105, 2: 170}, {},
			{
				"ranged": {
					"achilles-missile-launcher": {"id": "achilles-missile-launcher", "profiles": {"standard": _weapon("Achilles missile launcher", 36.0, 3, 4, 9, -2, 3, {})}},
					"heavy-mortar": {"id": "heavy-mortar", "profiles": {"standard": _weapon("Heavy mortar", 48.0, "D6+3", 4, 6, 0, 1, {"blast": 1, "indirect-fire": true})}}
				}
			})
		rec.wargear_costs = {"heavy-mining-laser": 10}
		rec.base_size_source_note = "120 x 92mm (120 mm circular proxy)"
		rec.source_option_descriptions = [
			"Any number of models can each have their heavy mining laser replaced with one of the following: 1 achilles missile launcher; 1 heavy mortar.",
			"Any number of models can each have their flare launcher replaced with one of the following: 1 spotter; 1 survey augur."
		]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "1"},
			{"source_line": 2, "ability_id": "000008344", "name": "Scouts", "model_role": "", "type": "Core", "parameter": "9\""},
			{"source_line": 3, "ability_id": "", "name": "Crossfire", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Flare Launcher", "model_role": "", "type": "Wargear", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Spotter", "model_role": "", "type": "Wargear", "parameter": ""},
			{"source_line": 6, "ability_id": "", "name": "Survey Augur", "model_role": "", "type": "Wargear", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "atalan-jackals":
		var rec := _record("atalan-jackals", "Atalan Jackals", "000001574", "Atalan-Jackals", {5: 85, 9: 150, 10: 150}, 5, 60.0,
			{"movement_inches": 12, "toughness": 4, "save_target": 5, "wounds": 2, "leadership_target": 7, "objective_control": 1, "invulnerable_target": 0},
			["GENESTEALER CULTS", "ATALAN JACKALS", "GREAT DEVOURER", "GRENADES", "MOUNTED"],
			[{"id": "atalan-small-arms", "profiles": {"standard": _weapon("Atalan small arms", 12.0, 2, 4, 4, 0, 1, {"close-quarters": true})}}],
			[{"id": "close-combat-weapon", "profiles": {"standard": _weapon("Close combat weapon", 0.0, 2, 4, 3, 0, 1, {})}}],
			["Scouts 9\"", "Stealth", "Cult Ambush", "Outrider Gangs", "Demolition Run"],
			["scouts-9", "stealth", "cult-ambush", "outrider-gangs", "demolition-run"], [],
			{}, {5: 95, 9: 160, 10: 160}, {},
			{
				"ranged": {
					"atalan-incinerator": {"id": "atalan-incinerator", "profiles": {"standard": _weapon("Atalan incinerator", 12.0, "D6", 0, 5, -1, 1, {"ignores-cover": true, "torrent": true})}},
					"grenade-launcher": {"id": "grenade-launcher", "profiles": {"frag": _weapon("Grenade launcher - frag", 24.0, "D3", 4, 4, 0, 1, {"blast": 1}), "krak": _weapon("Grenade launcher - krak", 24.0, 1, 4, 9, -2, "D3", {})}},
					"heavy-stubber": {"id": "heavy-stubber", "profiles": {"standard": _weapon("Heavy stubber", 36.0, 3, 4, 4, 0, 1, {"assault": true, "rapid-fire": 3})}},
					"mining-laser": {"id": "mining-laser", "profiles": {"standard": _weapon("Mining laser", 24.0, 1, 4, 12, -3, "D6+1", {})}}
				},
				"melee": {
					"atalan-power-weapon": {"id": "atalan-power-weapon", "profiles": {"standard": _weapon("Atalan power weapon", 0.0, 2, 4, 4, -2, 1, {})}}
				}
			})
		rec.model_roles = ["4-8 Atalan Jackals", "1-2 Atalan Wolfquads"]
		rec.model_loadouts = [
			{"role": "atalan-jackal", "source_model_name": "ATALAN JACKAL", "base_size_mm": 60.0, "base_radius_inches": 60.0 / 50.8, "stats": {"movement_inches": 12, "toughness": 4, "save_target": 5, "wounds": 2, "leadership_target": 7, "objective_control": 1, "invulnerable_target": 0}, "keywords": ["GENESTEALER CULTS", "ATALAN JACKALS", "GREAT DEVOURER", "GRENADES", "MOUNTED"], "min": 4, "max": 8},
			{"role": "atalan-wolfquad", "source_model_name": "ATALAN WOLFQUAD", "base_size_mm": 60.0, "base_radius_inches": 60.0 / 50.8, "stats": {"movement_inches": 12, "toughness": 4, "save_target": 5, "wounds": 4, "leadership_target": 7, "objective_control": 1, "invulnerable_target": 0}, "keywords": ["GENESTEALER CULTS", "ATALAN JACKALS", "GREAT DEVOURER", "GRENADES", "MOUNTED"], "min": 1, "max": 2}
		]
		rec.base_size_source_note = "Atalan Jackals 60 x 35.5mm (60 mm circular proxy); Atalan Wolfquads 60mm; 2 Wolfquads only with 8 Jackals"
		rec.source_option_descriptions = [
			"For every 4 Atalan Jackals in this unit, up to 2 Atalan Jackals' close combat weapons can each be replaced with 1 Atalan power weapon.",
			"For every 4 Atalan Jackals in this unit, 1 Atalan Jackal's Atalan small arms can be replaced with 1 grenade launcher.",
			"Any number of Atalan Wolfquads can each have their heavy stubber replaced with one of the following: 1 Atalan incinerator; 1 mining laser."
		]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008344", "name": "Scouts", "model_role": "", "type": "Core", "parameter": "9\""},
			{"source_line": 2, "ability_id": "000008337", "name": "Stealth", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "000008501", "name": "Cult Ambush", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Outrider Gangs", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Demolition Run", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "reductus-saboteur":
		var rec := _record("reductus-saboteur", "Reductus Saboteur", "000002525", "Reductus-Saboteur", {1: 70}, 1, 32.0,
			{"movement_inches": 6, "toughness": 3, "save_target": 5, "wounds": 3, "leadership_target": 7, "objective_control": 1, "invulnerable_target": 5},
			["GENESTEALER CULTS", "REDUCTUS SABOTEUR", "CHARACTER", "GREAT DEVOURER", "GRENADES", "INFANTRY"],
			[
				{"id": "autopistol", "profiles": {"standard": _weapon("Autopistol", 12.0, 1, 3, 3, 0, 1, {"close-quarters": true})}},
				{"id": "demolition-charges", "profiles": {"standard": _weapon("Demolition charges", 8.0, "D6", 3, 9, -2, 2, {"assault": true, "blast": 1, "one-shot": true})}},
				{"id": "remote-explosives", "profiles": {"standard": _weapon("Remote explosives", 24.0, "D6+3", 3, 5, 0, 1, {"blast": 1, "indirect-fire": true})}}
			],
			[{"id": "close-combat-weapon", "profiles": {"standard": _weapon("Close combat weapon", 0.0, 2, 3, 3, 0, 1, {})}}],
			["Deep Strike", "Infiltrators", "Lone Operative", "Stealth", "Primed and Ready", "Planted Explosives", "One Shot"],
			["deep-strike", "infiltrators", "lone-operative", "stealth", "primed-and-ready", "planted-explosives", "one-shot"], [],
			{}, {1: 80}, {})
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000008345", "name": "Infiltrators", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "000008336", "name": "Lone Operative", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 4, "ability_id": "000008337", "name": "Stealth", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Primed and Ready", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 6, "ability_id": "", "name": "Planted Explosives", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 7, "ability_id": "", "name": "One Shot", "model_role": "", "type": "Wargear profile", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "benefictus":
		var rec := _record("benefictus", "Benefictus", "000003715", "Benefictus", {1: 75}, 1, 32.0,
			{"movement_inches": 6, "toughness": 3, "save_target": 5, "wounds": 3, "leadership_target": 7, "objective_control": 1, "invulnerable_target": 5},
			["GENESTEALER CULTS", "PSYKER", "CHARACTER", "INFANTRY", "GREAT DEVOURER", "BENEFICTUS"],
			[{"id": "psionic-cascade", "profiles": {"witchfire": _weapon("Psionic Cascade - witchfire", 18.0, 1, 3, 12, -3, "D6+1", {"ignores-cover": true, "psychic": true}), "focused-witchfire": _weapon("Psionic Cascade - focused witchfire", 18.0, 2, 3, 12, -3, "D6+1", {"hazardous": true, "ignores-cover": true, "psychic": true})}}],
			[{"id": "close-combat-weapon", "profiles": {"standard": _weapon("Close combat weapon", 0.0, 2, 3, 3, 0, 1, {})}}],
			["Deep Strike", "Leader", "Bio-horror Disruption (Psychic)", "Psionic Shield (Psychic)"],
			["deep-strike", "leader", "bio-horror-disruption", "psionic-shield"], [])
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000008346", "name": "Leader", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Bio-horror Disruption (Psychic)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Psionic Shield (Psychic)", "model_role": "", "type": "Datasheet", "parameter": ""}
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "acolyte-hybrids-with-hand-flamers":
		var rec := _record("acolyte-hybrids-with-hand-flamers", "Acolyte Hybrids With Hand Flamers", "000003716", "Acolyte-Hybrids-With-Hand-Flamers", {5: 75, 10: 140}, 5, 32.0,
			{"movement_inches": 6, "toughness": 4, "save_target": 5, "wounds": 1, "leadership_target": 7, "objective_control": 2, "invulnerable_target": 0},
			["GENESTEALER CULTS", "ACOLYTE HYBRIDS", "ACOLYTE HYBRIDS WITH HAND FLAMERS", "INFANTRY", "GREAT DEVOURER", "BATTLELINE", "GRENADES"],
			[{"id": "hand-flamer", "profiles": {"standard": _weapon("Hand flamer", 12.0, "D6", 0, 3, 0, 1, {"close-quarters": true, "ignores-cover": true, "torrent": true})}}],
			[{"id": "cult-claws-and-knife", "profiles": {"standard": _weapon("Cult claws and knife", 0.0, 3, 3, 4, -1, 1, {})}}],
			["Deep Strike", "Cult Ambush", "Industrialised Destruction", "Cult Icon", "One Shot"],
			["deep-strike", "cult-ambush", "industrialised-destruction", "cult-icon", "one-shot"], [],
			{}, {}, {},
			{
				"ranged": {"demolition-charges": {"id": "demolition-charges", "profiles": {"standard": _weapon("Demolition charges", 8.0, "D6", 5, 9, -2, 2, {"assault": true, "blast": 1, "hazardous": true, "one-shot": true})}}},
				"melee": {"leaders-bio-weapons": {"id": "leaders-bio-weapons", "profiles": {"standard": _weapon("Leader's bio-weapons", 0.0, 5, 3, 5, -2, 1, {})}}}
			})
		rec.model_roles = ["1 Acolyte Leader", "4-9 Acolyte Hybrids"]
		rec.source_option_descriptions = [
			"One Acolyte Hybrid's hand flamer can be replaced with 1 cult icon.",
			"For every 5 models in this unit, up to 2 Acolyte Hybrids can each have their hand flamer replaced with 1 demolition charges.",
			"The Acolyte Leader's cult claws and knife can be replaced with 1 Leader's bio-weapons."
		]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000008501", "name": "Cult Ambush", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Industrialised Destruction", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Cult Icon", "model_role": "", "type": "Wargear", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "One Shot", "model_role": "", "type": "Wargear profile", "parameter": ""}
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
		"source_url": "https://wahapedia.ru/wh40k11ed/factions/genestealer-cults/" + slug,
		"points_by_models": costs.duplicate(true), "construction_model_sizes": costs.keys(),
		"models": default_models, "base_size_source_mm": base_size_mm, "base_radius_inches": float(base_size_mm) / 50.8,
		"stats": stats.duplicate(true), "keywords": keywords.duplicate(), "ranged": ranged.duplicate(true), "melee": melee.duplicate(true),
		"source_ability_names": ability_names.duplicate(), "supported_rule_ids": supported_rules.duplicate(),
		"unsupported_abilities": unsupported_abilities.duplicate(), "source_scope": "Genestealer Cults App v1.1"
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
