extends RefCounted
## Source-bounded Leagues of Votann Faction Pack v1.2 runtime catalog (22/22 datasheets).
## Raw exports remain under .tools/.
const ID := "leagues-of-votann-e11-fixed-reference-2026-10-31-v1"
const SNAPSHOT_ID := "20261031T053336Z"
const EXPORT_UPDATED_AT := "2026-10-30T22:19:16+03:00"
const SOURCE_BOOK_ID := "000000203"
const SOURCE_BOOK_VERSION := "1.2"
const PARENT_MANIFEST_SHA256 := "e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef"
const SLICE_MANIFEST_SHA256 := "7c25aa71c29b35f1ca641cf95897559a0da2e99390d4b80fac4da15c20cac3f0"
const SLICE_CATALOG_SHA256 := "4137087c3a2c51290829c8979614733c8fa86d058c7e15a48e85130a2ad9e94e"
const SOURCE_FILE_SHA256 := {
	"Factions.csv": "9bff7e597a73fc23f822c7dc85c911dbd29d3e3cf7675f7e65b5ddf71b285827",
	"Source.csv": "7ccb7bcc8316289269c5d20deefbdfbc154dced2a16fa2b023351fcc11ec28aa",
	"Datasheets.csv": "70d7e49ed070f9808aa7c9de96ba85f5d0b638d5cc3d9a47a59763571b7ff149",
	"Datasheets_abilities.csv": "d97d8b8bf450a7eacce11544b6b61c29e41731ac6637c3f81d0ff3561501a9cf",
	"Datasheets_keywords.csv": "5be00618a69340f48d7b435c84f86015449920e696b7d8cb5aa139f3f7525bd3",
	"Datasheets_models.csv": "daddafa45c0156e551abe379c6d942083b0fc492fd68d5aa7a264c62084647d9",
	"Datasheets_options.csv": "6652c9fed1fe9f32230f34a299fca5b03975eac0ad0a45cbb96375d9d91851a2",
	"Datasheets_wargear.csv": "6651d4275716d6284d40194908e8cf01a68751777e2eeced09ea7f3bdcc60a8",
	"Datasheets_unit_composition.csv": "275ce50d6bb8ea34afc85654a81230da57f65f7770322996eada2840e19beac9",
	"Datasheets_models_cost.csv": "d0ded8e86118882fcec2ad2be042591412e2d8361ad0af761e9ddf20a387ec64",
	"Datasheets_stratagems.csv": "c13a01b7e83c89537da6112d3d202a74b2f26fe9ed9721244f870ddcf659cf7",
	"Datasheets_enhancements.csv": "03919f3234bde0536435a2345ddb47b3431bce99b2ecf4eb5399e7a1fe18c828",
	"Datasheets_detachment_abilities.csv": "b5e01576178722514170e3ccbc8fdb5546abd6dba7553c0604f557a936b60a8",
	"Datasheets_leader.csv": "841e4bb852af38c75a4bc2ce5fc5e9382a666fc6e6da187059c2d39711e2261b",
	"Abilities.csv": "8e0b308875accd8d1c9204f2c95e20fc52eb484021553aa66ffaa927b0462ebe",
	"Detachments.csv": "6f2bc61e61d1d6b0fde6609fd004845dc66c0dddb89840bc23b407b7624aef56",
	"Detachment_abilities.csv": "1c53d21e72e3c35ca8f46a5fb952b38949d6f2313e3fcdc60a89c0a6998be40d",
	"Enhancements.csv": "4f79ba111052c99614a37d03238c7bb3e43bb0cea6c3e2a4b0bf64a94755487c",
	"Stratagems.csv": "85c1bbafcac2f09588482135e8149fcc43a1a2bcbbf6b669f2326a7d74e6a11c",
}

const SOURCE_SHEETS := {
	"uthar-the-destined": {"id": "000002593", "name": "Ûthar the Destined"},
	"kahl": {"id": "000002594", "name": "Kâhl"},
	"einhyr-champion": {"id": "000002595", "name": "Einhyr Champion"},
	"grimnyr": {"id": "000002596", "name": "Grimnyr"},
	"brokhyr-iron-master": {"id": "000002597", "name": "Brôkhyr Iron-master"},
	"hearthkyn-warriors": {"id": "000002598", "name": "Hearthkyn Warriors"},
	"einhyr-hearthguard": {"id": "000002599", "name": "Einhyr Hearthguard"},
	"cthonian-beserks": {"id": "000002600", "name": "Cthonian Beserks"},
	"hernkyn-pioneers": {"id": "000002601", "name": "Hernkyn Pioneers"},
	"sagitaur": {"id": "000002602", "name": "Sagitaur"},
	"brokhyr-thunderkyn": {"id": "000002603", "name": "Brôkhyr Thunderkyn"},
	"hekaton-land-fortress": {"id": "000002604", "name": "Hekaton Land Fortress"},
	"hernkyn-yaegirs": {"id": "000003710", "name": "Hernkyn Yaegirs"},
	"buri-aegnirssen": {"id": "000004140", "name": "Buri Aegnirssen"},
	"memnyr-strategist": {"id": "000004141", "name": "Memnyr Strategist"},
	"arkanyst-evaluator": {"id": "000004142", "name": "Arkanyst Evaluator"},
	"ironkin-steeljacks-with-heavy-volkanite-disintegrators": {"id": "000004143", "name": "Ironkin Steeljacks with Heavy Volkanite Disintegrators"},
	"ironkin-steeljacks-with-melee-weapons": {"id": "000004144", "name": "Ironkin Steeljacks with Melee Weapons"},
	"cthonian-earthshakers": {"id": "000004145", "name": "Cthonian Earthshakers"},
	"kapricus-defenders": {"id": "000004146", "name": "Kapricus Defenders"},
	"kapricus-carrier": {"id": "000004147", "name": "Kapricus Carrier"},
	"berehk-stornbrow": {"id": "000004201", "name": "Berehk Stornbröw"},
}

static func inventory() -> Dictionary:
	return SOURCE_SHEETS.duplicate(true)

static func _autoch_bolt_pistol(skill: int, pistol_kw: bool = true) -> Dictionary:
	var kw := {"close-quarters": true} if pistol_kw else {}
	return {"id": "autoch-pattern-bolt-pistol", "profiles": {"standard": _weapon("Autoch-pattern bolt pistol", 12.0, 1, skill, 4, 0, 1, kw)}}

static func _autoch_bolter(skill: int = 4, pistol_kw: bool = false) -> Dictionary:
	var kw := {"close-quarters": true} if pistol_kw else {}
	return {"id": "autoch-pattern-bolter", "profiles": {"standard": _weapon("Autoch-pattern bolter", 24.0, 2, skill, 4, 0, 1, kw)}}

static func _autoch_combi_bolter() -> Dictionary:
	return {"id": "autoch-pattern-combi-bolter", "profiles": {"standard": _weapon("Autoch-pattern combi-bolter", 24.0, 4, 2, 4, 0, 1, {})}}

static func _volkanite_disintegrator(skill: int = 2) -> Dictionary:
	return {"id": "volkanite-disintegrator", "profiles": {"standard": _weapon("Volkanite disintegrator", 24.0, 3, skill, 5, 0, 1, {"devastating-wounds": true})}}

static func _close_combat_weapon(attacks: int = 1, strength: int = 3) -> Dictionary:
	return {"id": "close-combat-weapon", "profiles": {"standard": _weapon("Close combat weapon", 0.0, attacks, 4, strength, 0, 1, {})}}

static func _plasma_knife(skill: int = 4, strength: int = 4) -> Dictionary:
	return {"id": "plasma-knife", "profiles": {"standard": _weapon("Plasma knife", 0.0, 2, skill, strength, -2, 1, {})}}

static func _bolt_revolver() -> Dictionary:
	return {"id": "bolt-revolver", "profiles": {"standard": _weapon("Bolt revolver", 12.0, 1, 4, 5, 0, 1, {"close-quarters": true})}}

static func _bolt_shotgun() -> Dictionary:
	return {"id": "bolt-shotgun", "profiles": {"standard": _weapon("Bolt shotgun", 18.0, 2, 4, 5, 0, 1, {"assault": true})}}

static func _magna_coil_autocannon() -> Dictionary:
	return {"id": "magna-coil-autocannon", "profiles": {"standard": _weapon("Magna-coil autocannon", 24.0, 3, 4, 7, -1, 2, {})}}

static func _twin_magna_coil_autocannon() -> Dictionary:
	return {"id": "twin-magna-coil-autocannon", "profiles": {"standard": _weapon("Twin magna-coil autocannon", 24.0, 3, 4, 7, -1, 2, {"twin-linked": true})}}

static func _matr_autocannon() -> Dictionary:
	return {"id": "matr-autocannon", "profiles": {"standard": _weapon("MATR autocannon", 24.0, 6, 4, 7, -1, 2, {"assault": true, "sustained-hits": 1})}}

static func _twin_bolt_cannon() -> Dictionary:
	return {"id": "twin-bolt-cannon", "profiles": {"standard": _weapon("Twin bolt cannon", 36.0, 3, 4, 6, -1, 2, {"sustained-hits": 2, "twin-linked": true})}}

static func _l7_missile_launcher(range_inches: float = 24.0) -> Dictionary:
	return {"id": "l7-missile-launcher", "profiles": {
		"blast": _weapon("L7 missile launcher – blast", range_inches, "D6", 4, 4, 0, 1, {"blast": 1}),
		"focused": _weapon("L7 missile launcher – focused", range_inches, 1, 4, 9, -2, "D6", {}),
	}}

static func _plasma_sword() -> Dictionary:
	return {"id": "plasma-sword", "profiles": {"standard": _weapon("Plasma sword", 0.0, 6, 3, 6, -2, 1, {"sustained-hits": 1})}}

static func _prioritised_binding(line: int) -> Dictionary:
	return {"source_line": line, "ability_id": "000010432", "name": "Prioritised Efficiency", "model_role": "", "type": "Faction", "parameter": ""}

static func profile(source: String) -> Dictionary:
	if source == "uthar-the-destined":
		var rec := _record("uthar-the-destined", "Ûthar the Destined", "000002593", "Ûthar-the-Destined", {1: 100}, 1, 40.0,
			{"movement_inches": 5, "toughness": 5, "save_target": 3, "wounds": 5, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 4},
			["LEAGUES OF VOTANN", "INFANTRY", "CHARACTER", "EPIC HERO", "KÂHL", "ÛTHAR THE DESTINED"],
			[_volkanite_disintegrator(2)],
			[{"id": "blade-of-the-ancestors", "profiles": {"standard": _weapon("Blade of the Ancestors", 0.0, 5, 2, 6, -3, 2, {"devastating-wounds": true})}}],
			["Leader", "Prioritised Efficiency", "Ancestral Fortune", "Grim Efficiency", "Rampart Crest"],
			["leader", "prioritised-efficiency", "ancestral-fortune", "grim-efficiency", "rampart-crest"],
			[])
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008346", "name": "Leader", "model_role": "", "type": "Core", "parameter": ""},
			_prioritised_binding(2),
			{"source_line": 3, "ability_id": "", "name": "Ancestral Fortune", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Grim Efficiency", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Rampart Crest", "model_role": "", "type": "Wargear", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_29"
		return rec

	if source == "kahl":
		var rec := _record("kahl", "Kâhl", "000002594", "K-hl", {1: 65}, 1, 40.0,
			{"movement_inches": 5, "toughness": 5, "save_target": 3, "wounds": 4, "leadership_target": 7, "objective_control": 1, "invulnerable_target": 4},
			["LEAGUES OF VOTANN", "INFANTRY", "KÂHL", "CHARACTER"],
			[_autoch_combi_bolter()],
			[{"id": "forgewrought-plasma-axe", "profiles": {"standard": _weapon("Forgewrought plasma axe", 0.0, 4, 2, 5, -2, 2, {})}}],
			["Leader", "Prioritised Efficiency", "Kindred Hero", "Seized Opportunity", "Rampart Crest", "Teleport Crest"],
			["leader", "prioritised-efficiency", "kindred-hero", "seized-opportunity", "rampart-crest", "teleport-crest"],
			[], {}, {}, {},
			{"ranged": [_volkanite_disintegrator(2)], "melee": [{"id": "mass-gauntlet", "profiles": {"standard": _weapon("Mass gauntlet", 0.0, 3, 3, 8, -3, 3, {})}}]})
		rec.source_option_descriptions = [
			"This model's Autoch-pattem combi-bolter can be replaced with 1 volkanite disintegrator.",
			"This model's forgewrought plasma axe can be replaced with 1 mass gauntlet.",
			"This model's rampart crest can be replaced with 1 teleport crest.",
		]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008346", "name": "Leader", "model_role": "", "type": "Core", "parameter": ""},
			_prioritised_binding(2),
			{"source_line": 3, "ability_id": "", "name": "Kindred Hero", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Seized Opportunity", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Rampart Crest", "model_role": "", "type": "Wargear", "parameter": ""},
			{"source_line": 6, "ability_id": "", "name": "Teleport Crest", "model_role": "", "type": "Wargear", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_29"
		return rec

	if source == "einhyr-champion":
		var rec := _record("einhyr-champion", "Einhyr Champion", "000002595", "Einhyr-Champion", {1: 65}, 1, 40.0,
			{"movement_inches": 5, "toughness": 5, "save_target": 2, "wounds": 5, "leadership_target": 7, "objective_control": 1, "invulnerable_target": 0},
			["LEAGUES OF VOTANN", "EINHYR CHAMPION", "EXOARMOUR", "INFANTRY", "CHARACTER"],
			[_autoch_combi_bolter()],
			[{"id": "mass-hammer", "profiles": {"standard": _weapon("Mass hammer", 0.0, 3, 3, 12, -3, "D6+1", {})}}],
			["Leader", "Prioritised Efficiency", "Exemplar of the Einhyr", "Mass Driver Accelerators", "Teleport Crest", "Weavefield Crest"],
			["leader", "prioritised-efficiency", "exemplar-of-the-einhyr", "mass-driver-accelerators", "teleport-crest", "weavefield-crest"],
			[], {}, {}, {},
			{"ranged": [], "melee": [{"id": "darkstar-axe", "profiles": {"standard": _weapon("Darkstar axe", 0.0, 6, 2, 6, -3, 2, {})}}]})
		rec.source_option_descriptions = [
			"This model's mass hammer can be replaced with 1 darkstar axe.",
			"This model's weavefield crest can be replaced with 1 teleport crest.",
		]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008346", "name": "Leader", "model_role": "", "type": "Core", "parameter": ""},
			_prioritised_binding(2),
			{"source_line": 3, "ability_id": "", "name": "Exemplar of the Einhyr", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Mass Driver Accelerators", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Teleport Crest", "model_role": "", "type": "Wargear", "parameter": ""},
			{"source_line": 6, "ability_id": "", "name": "Weavefield Crest", "model_role": "", "type": "Wargear", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_29"
		return rec

	if source == "grimnyr":
		var ancestral_wrath := {"id": "ancestral-wrath", "profiles": {
			"witchfire": _weapon("Ancestral Wrath – witchfire", 24.0, 3, 3, 6, -2, "D3", {"psychic": true}),
			"focused-witchfire": _weapon("Ancestral Wrath – focused witchfire", 24.0, 6, 3, 6, -2, "D3", {"hazardous": true, "psychic": true}),
		}}
		var ward_stave := {"id": "ancestral-ward-stave", "profiles": {"standard": _weapon("Ancestral ward stave", 0.0, 2, 3, 7, -1, "D3", {"psychic": true})}}
		var grimnyr_stats := {"movement_inches": 5, "toughness": 5, "save_target": 4, "wounds": 4, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 4}
		var corv_stats := {"movement_inches": 5, "toughness": 5, "save_target": 4, "wounds": 1, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 4}
		var corv_ranged := [_autoch_bolter(4, false)]
		var corv_melee := [_close_combat_weapon(1, 3)]
		var corv_keywords := ["LEAGUES OF VOTANN", "INFANTRY", "CORV"]
		var rec := _record("grimnyr", "Grimnyr", "000002596", "Grimnyr", {3: 65}, 3, 40.0,
			grimnyr_stats,
			["LEAGUES OF VOTANN", "GRIMNYR", "PSYKER", "CHARACTER", "INFANTRY"],
			[ancestral_wrath, _autoch_bolter(4, false)],
			[ward_stave, _close_combat_weapon(1, 3)],
			["Leader", "Prioritised Efficiency", "Fortify (Psychic)", "Grimnyr's Regard"],
			["leader", "prioritised-efficiency", "fortify-psychic", "grimnyrs-regard"],
			[], {}, {}, {})
		rec.base_size_source_note = "Grimnyr 40mm; CORVs 25mm"
		rec.model_loadouts = [
			{"role": "grimnyr", "source_model_name": "GRIMNYR", "base_size_mm": 40.0, "base_radius_inches": 40.0 / 50.8, "stats": grimnyr_stats, "keywords": ["LEAGUES OF VOTANN", "GRIMNYR", "PSYKER", "CHARACTER", "INFANTRY"], "ranged": [ancestral_wrath], "melee": [ward_stave]},
			{"role": "corv", "source_model_name": "CORV", "base_size_mm": 25.0, "base_radius_inches": 25.0 / 50.8, "stats": corv_stats, "keywords": corv_keywords, "ranged": corv_ranged, "melee": corv_melee},
			{"role": "corv", "source_model_name": "CORV", "base_size_mm": 25.0, "base_radius_inches": 25.0 / 50.8, "stats": corv_stats, "keywords": corv_keywords, "ranged": corv_ranged.duplicate(true), "melee": corv_melee.duplicate(true)},
		]
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008346", "name": "Leader", "model_role": "", "type": "Core", "parameter": ""},
			_prioritised_binding(2),
			{"source_line": 3, "ability_id": "", "name": "Fortify (Psychic)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Grimnyr's Regard", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_29"
		return rec

	if source == "brokhyr-iron-master":
		var graviton_rifle := {"id": "graviton-rifle", "profiles": {"standard": _weapon("Graviton rifle", 18.0, 3, 3, 5, -1, 3, {"anti-monster": 3, "anti-vehicle": 3})}}
		var las_cutter := {"id": "las-beam-cutter", "profiles": {"standard": _weapon("Las-beam cutter", 6.0, 1, 4, 6, -3, 1, {})}}
		var ecog_pistol := _autoch_bolt_pistol(3, false)
		var graviton_hammer := {"id": "graviton-hammer", "profiles": {"standard": _weapon("Graviton hammer", 0.0, 3, 4, 9, -1, 3, {"anti-monster": 3, "anti-vehicle": 3})}}
		var plasma_torch := {"id": "plasma-torch", "profiles": {"standard": _weapon("Plasma torch", 0.0, 1, 4, 6, -3, 2, {})}}
		var manipulator_arms := {"id": "manipulator-arms", "profiles": {"standard": _weapon("Manipulator arms", 0.0, 3, 4, 3, 0, 1, {})}}
		var im_stats := {"movement_inches": 5, "toughness": 5, "save_target": 4, "wounds": 4, "leadership_target": 7, "objective_control": 1, "invulnerable_target": 0}
		var retinue_stats := {"movement_inches": 5, "toughness": 5, "save_target": 4, "wounds": 1, "leadership_target": 7, "objective_control": 1, "invulnerable_target": 0}
		var rec := _record("brokhyr-iron-master", "Brôkhyr Iron-master", "000002597", "Brôkhyr-Iron-master", {5: 70}, 5, 32.0,
			im_stats,
			["LEAGUES OF VOTANN", "CHARACTER", "BRÔKHYR", "INFANTRY", "IRON-MASTER"],
			[graviton_rifle, las_cutter, ecog_pistol],
			[graviton_hammer, _close_combat_weapon(1, 3), plasma_torch, manipulator_arms],
			["Leader", "Prioritised Efficiency", "Brôkhyr Guild Support", "Multispectral Visor", "Forgewrought Expertise"],
			["leader", "prioritised-efficiency", "brokhyr-guild-support", "multispectral-visor", "forgewrought-expertise"],
			[], {}, {}, {})
		rec.base_size_source_note = "Brôkhyr Iron-master 32mm; Ironkin Assistant 28.5mm; E-COGs 25mm"
		rec.model_loadouts = [
			{"role": "iron-master", "source_model_name": "BRÔKHYR IRON-MASTER", "base_size_mm": 32.0, "base_radius_inches": 32.0 / 50.8, "stats": im_stats, "keywords": ["LEAGUES OF VOTANN", "CHARACTER", "BRÔKHYR", "INFANTRY", "IRON-MASTER"], "ranged": [graviton_rifle], "melee": [graviton_hammer]},
			{"role": "assistant", "source_model_name": "IRONKIN ASSISTANT", "base_size_mm": 28.5, "base_radius_inches": 28.5 / 50.8, "stats": retinue_stats, "keywords": ["LEAGUES OF VOTANN", "INFANTRY", "IRONKIN ASSISTANT"], "ranged": [las_cutter], "melee": [_close_combat_weapon(1, 3)]},
			{"role": "ecog-pistol", "source_model_name": "E-COG", "base_size_mm": 25.0, "base_radius_inches": 25.0 / 50.8, "stats": retinue_stats, "keywords": ["LEAGUES OF VOTANN", "INFANTRY", "E-COG"], "ranged": [ecog_pistol], "melee": [_close_combat_weapon(1, 3)]},
			{"role": "ecog-torch", "source_model_name": "E-COG", "base_size_mm": 25.0, "base_radius_inches": 25.0 / 50.8, "stats": retinue_stats, "keywords": ["LEAGUES OF VOTANN", "INFANTRY", "E-COG"], "ranged": [], "melee": [plasma_torch]},
			{"role": "ecog-arms", "source_model_name": "E-COG", "base_size_mm": 25.0, "base_radius_inches": 25.0 / 50.8, "stats": retinue_stats, "keywords": ["LEAGUES OF VOTANN", "INFANTRY", "E-COG"], "ranged": [], "melee": [manipulator_arms]},
		]
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008346", "name": "Leader", "model_role": "", "type": "Core", "parameter": ""},
			_prioritised_binding(2),
			{"source_line": 3, "ability_id": "", "name": "Brôkhyr Guild Support", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Multispectral Visor", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Forgewrought Expertise", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_29"
		return rec

	if source == "hearthkyn-warriors":
		var ion_blaster := {"id": "ion-blaster", "profiles": {"standard": _weapon("Ion blaster", 18.0, 1, 4, 5, -2, 1, {})}}
		var hylas_auto := {"id": "hylas-auto-rifle", "profiles": {"standard": _weapon("HYLas auto rifle", 24.0, 3, 4, 6, -1, 1, {"assault": true, "rapid-fire": 3})}}
		var hylas_rotary := {"id": "hylas-rotary-cannon", "profiles": {"standard": _weapon("HYLas rotary cannon", 24.0, 6, 5, 6, -1, 1, {"heavy": true, "sustained-hits": 1})}}
		var plasma_beamer := {"id": "etacarn-plasma-beamer", "profiles": {"standard": _weapon("EtaCarn plasma beamer", 18.0, 1, 4, 8, -3, 2, {"sustained-hits": "D3"})}}
		var magna_rail := {"id": "magna-rail-rifle", "profiles": {"standard": _weapon("Magna-rail rifle", 18.0, 1, 5, 12, -3, "D3+3", {"devastating-wounds": true, "heavy": true})}}
		var theyn_pistol := {"id": "theyns-pistol", "profiles": {"standard": _weapon("Theyn's pistol", 12.0, 1, 4, 8, -2, 1, {"close-quarters": true})}}
		var theyn_melee := {"id": "theyns-melee-weapon", "profiles": {"standard": _weapon("Theyn's melee weapon", 0.0, 2, 4, 5, -2, 2, {})}}
		var rec := _record("hearthkyn-warriors", "Hearthkyn Warriors", "000002598", "Hearthkyn-Warriors", {10: 90}, 10, 28.5,
			{"movement_inches": 5, "toughness": 5, "save_target": 4, "wounds": 1, "leadership_target": 7, "objective_control": 2, "invulnerable_target": 0, "feel_no_pain": [{"target": 6, "against": "any"}]},
			["LEAGUES OF VOTANN", "INFANTRY", "GRENADES", "BATTLELINE", "HEARTHKYN WARRIORS"],
			[_autoch_bolt_pistol(4, true), _autoch_bolter(4, false)],
			[_close_combat_weapon(1, 4)],
			["Feel No Pain", "Prioritised Efficiency", "Luck Has. Need Keeps. Toil Earns", "Panspectral Scanning", "Weavefield Crest"],
			["feel-no-pain-6", "prioritised-efficiency", "luck-has-need-keeps-toil-earns", "panspectral-scanning", "weavefield-crest"],
			[], {}, {}, {},
			{"ranged": [ion_blaster, hylas_auto, hylas_rotary, _l7_missile_launcher(24.0), plasma_beamer, magna_rail, theyn_pistol], "melee": [_plasma_knife(4, 4), theyn_melee]})
		rec.source_option_descriptions = [
			"Any number of Hearthkyn Warriors can each have their Autoch-pattern bolter replaced with 1 ion blaster.",
			"Up to 2 Hearthkyn Warriors can each have their Autoch-pattern bolter or ion blaster replaced with one of the following (duplicates are not allowed): 1 HYLas auto rifle, 1 HYLas rotary cannon, 1 L7 missile launcher, 1 EtaCarn plasma beamer, 1 magna-rail rifle",
			"Up to 2 Hearthkyn Warriors can each have their Autoch-pattern bolter or ion blaster replaced with 1 plasma knife.",
			"The Theyn's Autoch-pattern bolter can be replaced with one of the following: 1 ion blaster, 1 Theyn's pistol",
			"The Theyn can be equipped with 1 Theyn's melee weapon.",
		]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008338", "name": "Feel No Pain", "model_role": "", "type": "Core", "parameter": "6+"},
			_prioritised_binding(2),
			{"source_line": 3, "ability_id": "", "name": "Luck Has. Need Keeps. Toil Earns", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Panspectral Scanning", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Weavefield Crest", "model_role": "", "type": "Wargear", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_29"
		return rec

	if source == "einhyr-hearthguard":
		var etacarn_plasma := {"id": "etacarn-plasma-gun", "profiles": {"standard": _weapon("EtaCarn plasma gun", 24.0, 1, 3, 7, -3, 2, {"rapid-fire": 1})}}
		var exo_grenade := {"id": "exoarmour-grenade-launcher", "profiles": {"standard": _weapon("Exoarmour grenade launcher", 24.0, "D3", 3, 3, 0, 1, {"blast": 1})}}
		var concussion_gauntlet := {"id": "concussion-gauntlet", "profiles": {"standard": _weapon("Concussion gauntlet", 0.0, 2, 3, 8, -2, 2, {})}}
		var graviton_hammer := {"id": "graviton-hammer", "profiles": {"standard": _weapon("Graviton hammer", 0.0, 3, 4, 9, -1, 3, {"anti-monster": 3, "anti-vehicle": 3})}}
		var plasma_blade := {"id": "plasma-blade-gauntlet", "profiles": {"standard": _weapon("Plasma blade gauntlet", 0.0, 3, 3, 6, -2, 1, {})}}
		var rec := _record("einhyr-hearthguard", "Einhyr Hearthguard", "000002599", "Einhyr-Hearthguard", {5: 130, 10: 270}, 5, 32.0,
			{"movement_inches": 5, "toughness": 5, "save_target": 2, "wounds": 2, "leadership_target": 7, "objective_control": 1, "invulnerable_target": 0},
			["LEAGUES OF VOTANN", "EXOARMOUR", "EINHYR HEARTHGUARD", "INFANTRY"],
			[etacarn_plasma, exo_grenade],
			[concussion_gauntlet],
			["Prioritised Efficiency", "Decisive Destruction", "Teleport Crest", "Weavefield Crest"],
			["prioritised-efficiency", "decisive-destruction", "teleport-crest", "weavefield-crest"],
			[], {}, {5: 140, 10: 280}, {},
			{"ranged": [_volkanite_disintegrator(3)], "melee": [plasma_blade, graviton_hammer]})
		rec.source_option_descriptions = [
			"All models in this unit can each have their EtaCarn plasma gun replaced with 1 volkanite disintegrator.",
			"All models in this unit can each have their concussion gauntlet replaced with 1 plasma blade gauntlet.",
			"The Hesyr's concussion gauntlet or plasma blade gauntlet can be replaced with 1 graviton hammer.",
			"The Hesyr's weavefield crest can be replaced with 1 teleport crest.",
		]
		rec.source_ability_bindings = [
			_prioritised_binding(1),
			{"source_line": 2, "ability_id": "", "name": "Decisive Destruction", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Teleport Crest", "model_role": "", "type": "Wargear", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Weavefield Crest", "model_role": "", "type": "Wargear", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_29"
		return rec

	if source == "cthonian-beserks":
		var mole_launcher := {"id": "mole-grenade-launcher", "profiles": {"standard": _weapon("Mole grenade launcher", 18.0, "D6", 5, 5, -1, 1, {"blast": 1, "indirect-fire": true})}}
		var heavy_axe := {"id": "heavy-plasma-axe", "profiles": {"standard": _weapon("Heavy plasma axe", 0.0, 3, 4, 7, -2, 3, {})}}
		var concussion_maul := {"id": "concussion-maul", "profiles": {"standard": _weapon("Concussion maul", 0.0, 3, 4, 5, -2, 3, {"anti-monster": 3, "anti-vehicle": 3})}}
		var twin_gauntlet := {"id": "twin-concussion-gauntlet", "profiles": {"standard": _weapon("Twin concussion gauntlet", 0.0, 4, 4, 9, -2, 2, {"twin-linked": true})}}
		var rec := _record("cthonian-beserks", "Cthonian Beserks", "000002600", "Cthonian-Beserks", {5: 90, 10: 180}, 5, 28.5,
			{"movement_inches": 6, "toughness": 6, "save_target": 5, "wounds": 1, "leadership_target": 7, "objective_control": 1, "invulnerable_target": 0, "feel_no_pain": [{"target": 4, "against": "any"}]},
			["LEAGUES OF VOTANN", "BESERKS", "CTHONIAN", "INFANTRY"],
			[],
			[heavy_axe],
			["Feel No Pain", "Prioritised Efficiency", "Cyberstimms", "Subterranean Explosives"],
			["feel-no-pain-4", "prioritised-efficiency", "cyberstimms", "subterranean-explosives"],
			[], {}, {}, {},
			{"ranged": [mole_launcher], "melee": [concussion_maul, twin_gauntlet]})
		rec.base_size_source_note = "28.5mm (50mm with mole grenade launcher)"
		rec.source_option_descriptions = [
			"All models in this unit can each have their heavy plasma axe replaced with 1 concussion maul.",
			"For every 5 models in this unit, 1 model that is not equipped with a mole grenade launcher can have its heavy plasma axe or concussion maul replaced with 1 twin concussion gauntlet.",
			"For every 5 models in this unit, 1 model that is not equipped with a twin concussion gauntlet or a mole grenade launcher can be equipped with 1 mole grenade launcher.",
			"Designer's Note: If a Cthonian Beserk is equipped with a mole grenade launcher, it will be accompanied by an L-COG unit: both models should be placed on the same base and together they act as a single model for all rules purposes.",
		]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008338", "name": "Feel No Pain", "model_role": "", "type": "Core", "parameter": "4+"},
			_prioritised_binding(2),
			{"source_line": 3, "ability_id": "", "name": "Cyberstimms", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Subterranean Explosives", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_29"
		return rec

	if source == "hernkyn-pioneers":
		var hylas_rotary := {"id": "hylas-rotary-cannon", "profiles": {"standard": _weapon("HYLas rotary cannon", 24.0, 6, 4, 6, -1, 1, {"sustained-hits": 1})}}
		var ion_beamer := {"id": "ion-beamer", "profiles": {"standard": _weapon("Ion beamer", 18.0, "D3+1", 4, 8, -2, 1, {"blast": 1})}}
		var rec := _record("hernkyn-pioneers", "Hernkyn Pioneers", "000002601", "Hernkyn-Pioneers", {3: 85, 6: 170}, 3, 90.0,
			{"movement_inches": 12, "toughness": 6, "save_target": 4, "wounds": 3, "leadership_target": 7, "objective_control": 2, "invulnerable_target": 0},
			["LEAGUES OF VOTANN", "GRENADES", "MOUNTED", "HERNKYN", "PIONEERS", "FLY"],
			[_bolt_revolver(), _bolt_shotgun(), _magna_coil_autocannon()],
			[_plasma_knife(4, 4)],
			["Scouts", "Prioritised Efficiency", "Outflanking Mag-riders", "Multiwave Comms Array", "Panspectral Scanner", "Rollbar Searchlight"],
			["scouts-9", "prioritised-efficiency", "outflanking-mag-riders", "multiwave-comms-array", "panspectral-scanner", "rollbar-searchlight"],
			[], {}, {3: 95, 6: 180}, {},
			{"ranged": [hylas_rotary, ion_beamer], "melee": []})
		rec.base_size_source_note = "90 x 52mm (90 mm circular proxy)"
		rec.source_option_descriptions = [
			"For every 3 models in this unit, 1 model can be equipped with one of the following: 1 HYLas rotary cannon, 1 ion beamer",
			"1 model that is not equipped with either a HYLas rotary cannon or an ion beamer can be equipped with 1 multiwave comms array.",
			"1 model that is not equipped with either a HYLas rotary cannon or an ion beamer can be equipped with 1 panspectral scanner.",
			"1 model that is not equipped with either a HYLas rotary cannon or an ion beamer can be equipped with 1 rollbar searchlight.",
			"A model can only take one of these options, and cannot be equipped with a HYLas rotary cannon or an ion beamer.",
		]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008344", "name": "Scouts", "model_role": "", "type": "Core", "parameter": "9\""},
			_prioritised_binding(2),
			{"source_line": 3, "ability_id": "", "name": "Outflanking Mag-riders", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Multiwave Comms Array", "model_role": "", "type": "Wargear", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Panspectral Scanner", "model_role": "", "type": "Wargear", "parameter": ""},
			{"source_line": 6, "ability_id": "", "name": "Rollbar Searchlight", "model_role": "", "type": "Wargear", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_29"
		return rec

	if source == "sagitaur":
		var hylas_beam := {"id": "hylas-beam-cannon", "profiles": {"standard": _weapon("HYLas beam cannon", 24.0, 2, 4, 12, -3, "D6+1", {})}}
		var sagitaur_missile := {"id": "sagitaur-missile-launcher", "profiles": {"standard": _weapon("Sagitaur missile launcher", 36.0, 2, 4, 10, -3, 3, {})}}
		var rec := _record("sagitaur", "Sagitaur", "000002602", "Sagitaur", {1: 85}, 1, 60.0,
			{"movement_inches": 12, "toughness": 9, "save_target": 3, "wounds": 9, "leadership_target": 7, "objective_control": 2, "invulnerable_target": 0},
			["LEAGUES OF VOTANN", "VEHICLE", "FRAME", "TRANSPORT", "DEDICATED TRANSPORT", "SAGITAUR"],
			[hylas_beam, _twin_bolt_cannon()],
			[{"id": "armoured-wheels", "profiles": {"standard": _weapon("Armoured wheels", 0.0, 3, 4, 6, 0, 1, {})}}],
			["Deadly Demise", "Prioritised Efficiency", "Blistering Advance"],
			["deadly-demise-1", "prioritised-efficiency", "blistering-advance"],
			[], {}, {}, {1: 95},
			{"ranged": [_l7_missile_launcher(36.0), sagitaur_missile, _matr_autocannon()], "melee": []},
			{"capacity": 6, "required": ["LEAGUES OF VOTANN", "INFANTRY"], "forbidden": ["ARTILLERY", "EXOARMOUR", "EXOFRAME", "IRONKIN STEELJACKS"], "split_eligible": ["hearthkyn-warriors"]})
		rec.base_size_source_note = "Use model (60 mm circular proxy)"
		rec.source_option_descriptions = ["This model's HYLas beam cannon can be replaced with one of the following: 1 L7 missile launcher and 1 Sagitaur missile launcher, 1 MATR autocannon"]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "1"},
			_prioritised_binding(2),
			{"source_line": 3, "ability_id": "", "name": "Blistering Advance", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_29"
		return rec

	if source == "brokhyr-thunderkyn":
		var bolt_cannon := {"id": "bolt-cannon", "profiles": {"standard": _weapon("Bolt cannon", 36.0, 3, 4, 6, -1, 2, {"sustained-hits": 2})}}
		var graviton_blast := {"id": "graviton-blast-cannon", "profiles": {"standard": _weapon("Graviton blast cannon", 24.0, 3, 4, 5, -2, 3, {"anti-monster": 3, "anti-vehicle": 3})}}
		var sp_conversion := {"id": "sp-conversion-beamer", "profiles": {"standard": _weapon("SP conversion beamer", 24.0, 2, 4, 7, -2, 3, {"lethal-hits": true})}}
		var rec := _record("brokhyr-thunderkyn", "Brôkhyr Thunderkyn", "000002603", "Brôkhyr-Thunderkyn", {3: 80, 6: 170}, 3, 40.0,
			{"movement_inches": 5, "toughness": 6, "save_target": 3, "wounds": 2, "leadership_target": 7, "objective_control": 1, "invulnerable_target": 0},
			["LEAGUES OF VOTANN", "BRÔKHYR", "INFANTRY", "EXOFRAME", "THUNDERKYN"],
			[bolt_cannon],
			[_close_combat_weapon(2, 4)],
			["Prioritised Efficiency", "Breaching Fire", "Conversion"],
			["prioritised-efficiency", "breaching-fire", "conversion"],
			[], {}, {3: 90, 6: 180}, {},
			{"ranged": [graviton_blast, sp_conversion], "melee": []})
		rec.source_option_descriptions = [
			"All models in this unit can each have their bolt cannon replaced with 1 graviton blast cannon.",
			"All models in this unit can each have their bolt cannon replaced with 1 SP conversion beamer.",
		]
		rec.source_ability_bindings = [
			_prioritised_binding(1),
			{"source_line": 2, "ability_id": "", "name": "Breaching Fire", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Conversion", "model_role": "", "type": "Wargear profile", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_29"
		return rec

	if source == "hekaton-land-fortress":
		var cyclic_ion := {"id": "cyclic-ion-cannon", "profiles": {"standard": _weapon("Cyclic ion cannon", 24.0, "D6+2", 4, 7, -2, 2, {"blast": 1})}}
		var sp_heavy_conv := {"id": "sp-heavy-conversion-beamer", "profiles": {"standard": _weapon("SP heavy conversion beamer", 24.0, 4, 4, 10, -2, 4, {"lethal-hits": true})}}
		var heavy_magna := {"id": "heavy-magna-rail-cannon", "profiles": {"standard": _weapon("Heavy magna-rail cannon", 30.0, 2, 4, 18, -4, "D6+4", {"devastating-wounds": true, "heavy": true})}}
		var hekaton_warhead := {"id": "hekaton-warhead", "profiles": {"standard": _weapon("Hekaton warhead", 36.0, "D6+3", 4, 7, -2, 2, {"blast": 1, "one-shot": true})}}
		var twin_ion := {"id": "twin-ion-beamer", "profiles": {"standard": _weapon("Twin ion beamer", 18.0, "D3+1", 4, 8, -2, 1, {"blast": 1, "twin-linked": true})}}
		var rec := _record("hekaton-land-fortress", "Hekaton Land Fortress", "000002604", "Hekaton-Land-Fortress", {1: 250}, 1, 60.0,
			{"movement_inches": 10, "toughness": 12, "save_target": 2, "wounds": 16, "leadership_target": 7, "objective_control": 5, "invulnerable_target": 0, "damaged_w": 5},
			["LEAGUES OF VOTANN", "TRANSPORT", "HEKATON LAND FORTRESS", "FRAME", "VEHICLE"],
			[cyclic_ion, _matr_autocannon(), _twin_bolt_cannon(), _twin_bolt_cannon()],
			[{"id": "armoured-wheels", "profiles": {"standard": _weapon("Armoured wheels", 0.0, 6, 4, 8, 0, 1, {})}}],
			["Deadly Demise", "Prioritised Efficiency", "MultiCOG Targeting", "Panspectral Scanner", "Conversion", "One Shot"],
			["deadly-demise-d6", "prioritised-efficiency", "damaged-5", "multicog-targeting", "panspectral-scanner", "conversion", "one-shot"],
			[], {1: 270}, {}, {},
			{"ranged": [sp_heavy_conv, heavy_magna, hekaton_warhead, twin_ion], "melee": []},
			{"capacity": 14, "required": ["LEAGUES OF VOTANN", "INFANTRY"], "forbidden": ["ARTILLERY"], "double_space": ["EXOARMOUR", "EXOFRAME", "IRONKIN STEELJACKS"]})
		rec.base_size_source_note = "Use model (60 mm circular proxy)"
		rec.source_option_descriptions = [
			"This model's 2 twin bolt cannons can be replaced with one of the following: 1 twin bolt cannon and 1 twin ion beamer, 2 twin ion beamers",
			"This model's cyclic ion cannon can be replaced with one of the following: 1 SP heavy conversion beamer, 1 heavy magna-rail cannon",
			"This model's panspectral scanner can be replaced with 1 Hekaton warhead.",
		]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D6"},
			_prioritised_binding(2),
			{"source_line": 3, "ability_id": "", "name": "MultiCOG Targeting", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Panspectral Scanner", "model_role": "", "type": "Wargear", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Conversion", "model_role": "", "type": "Wargear profile", "parameter": ""},
			{"source_line": 6, "ability_id": "", "name": "One Shot", "model_role": "", "type": "Wargear profile", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_29"
		return rec

	if source == "hernkyn-yaegirs":
		var magna_coil_rifle := {"id": "magna-coil-rifle", "profiles": {"standard": _weapon("Magna-coil rifle", 24.0, 1, 4, 5, -2, 2, {"ignores-cover": true, "precision": true})}}
		var apm_launcher := {"id": "apm-launcher", "profiles": {"standard": _weapon("APM launcher", 24.0, 1, 4, 6, -2, "D6", {"anti-monster": 3, "anti-vehicle": 3})}}
		var rec := _record("hernkyn-yaegirs", "Hernkyn Yaegirs", "000003710", "Hernkyn-Yaegirs", {10: 90}, 10, 28.5,
			{"movement_inches": 6, "toughness": 5, "save_target": 5, "wounds": 1, "leadership_target": 7, "objective_control": 1, "invulnerable_target": 0},
			["LEAGUES OF VOTANN", "GRENADES", "HERNKYN", "INFANTRY", "YAEGIRS"],
			[_bolt_shotgun()],
			[_close_combat_weapon(1, 4)],
			["Infiltrators", "Prioritised Efficiency", "Pragmatic Hunters"],
			["infiltrators", "prioritised-efficiency", "pragmatic-hunters"],
			[], {}, {}, {},
			{"ranged": [_bolt_revolver(), magna_coil_rifle, apm_launcher], "melee": [_plasma_knife(4, 4)]})
		rec.source_option_descriptions = [
			"All models in this unit can each have their bolt shotgun replaced with 1 bolt revolver and 1 plasma knife.",
			"1 Hernkyn Yaegir can have its bolt revolver and plasma knife or its bolt shotgun replaced with 1 magna-coil rifle.",
			"1 Hernkyn Yaegir can have its bolt revolver and plasma knife or its bolt shotgun replaced with 1 APM launcher.",
		]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008335", "name": "Infiltrators", "model_role": "", "type": "Core", "parameter": ""},
			_prioritised_binding(2),
			{"source_line": 3, "ability_id": "", "name": "Pragmatic Hunters", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_29"
		return rec

	if source == "buri-aegnirssen":
		var rec := _record("buri-aegnirssen", "Buri Aegnirssen", "000004140", "Buri-Aegnirssen", {1: 85}, 1, 40.0,
			{"movement_inches": 5, "toughness": 6, "save_target": 3, "wounds": 5, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 4},
			["LEAGUES OF VOTANN", "EPIC HERO", "BURI AEGNIRSSEN", "CHARACTER", "INFANTRY"],
			[_autoch_bolt_pistol(2, true)],
			[{"id": "bane", "profiles": {
				"strike": _weapon("Bane – strike", 0.0, 5, 2, 12, -3, 3, {"precision": true}),
				"sweep": _weapon("Bane – sweep", 0.0, 10, 2, 6, -2, 1, {}),
			}}],
			["Lone Operative", "Stealth", "Prioritised Efficiency", "Grudge-fuelled Fortitude", "Unhinged Vengeance"],
			["lone-operative", "stealth", "prioritised-efficiency", "grudge-fuelled-fortitude", "unhinged-vengeance"],
			[])
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008336", "name": "Lone Operative", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000008337", "name": "Stealth", "model_role": "", "type": "Core", "parameter": ""},
			_prioritised_binding(3),
			{"source_line": 4, "ability_id": "", "name": "Grudge-fuelled Fortitude", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Unhinged Vengeance", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_29"
		return rec

	if source == "memnyr-strategist":
		var rec := _record("memnyr-strategist", "Memnyr Strategist", "000004141", "Memnyr-Strategist", {1: 45}, 1, 32.0,
			{"movement_inches": 5, "toughness": 5, "save_target": 4, "wounds": 4, "leadership_target": 7, "objective_control": 1, "invulnerable_target": 0},
			["LEAGUES OF VOTANN", "MEMNYR STRATEGIST", "CHARACTER", "INFANTRY"],
			[_autoch_bolt_pistol(4, true)],
			[_close_combat_weapon(1, 3)],
			["Leader", "Prioritised Efficiency", "Computational Mastermind", "Predictive Guidance"],
			["leader", "prioritised-efficiency", "computational-mastermind", "predictive-guidance"],
			[])
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008346", "name": "Leader", "model_role": "", "type": "Core", "parameter": ""},
			_prioritised_binding(2),
			{"source_line": 3, "ability_id": "", "name": "Computational Mastermind", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Predictive Guidance", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_29"
		return rec

	if source == "arkanyst-evaluator":
		var transmatter := {"id": "transmatter-inverter", "profiles": {
			"half-charge": _weapon("Transmatter inverter – half charge", 12.0, 3, 2, 8, -1, 1, {"rapid-fire": 1}),
			"full-charge": _weapon("Transmatter inverter – full charge", 18.0, 3, 2, 8, -2, 2, {"hazardous": true, "rapid-fire": 2}),
			"overcharge": _weapon("Transmatter inverter – overcharge", 24.0, 3, 2, 8, -3, 3, {"hazardous": true, "rapid-fire": 3}),
		}}
		var rec := _record("arkanyst-evaluator", "Arkanyst Evaluator", "000004142", "Arkanyst-Evaluator", {1: 70}, 1, 32.0,
			{"movement_inches": 5, "toughness": 5, "save_target": 3, "wounds": 4, "leadership_target": 7, "objective_control": 1, "invulnerable_target": 0},
			["LEAGUES OF VOTANN", "ARKANYST EVALUATOR", "CHARACTER", "INFANTRY"],
			[transmatter],
			[_close_combat_weapon(1, 3)],
			["Deadly Demise", "Prioritised Efficiency", "Science Guild Support", "Resource Transmutation", "Overcharge"],
			["deadly-demise-1", "prioritised-efficiency", "science-guild-support", "resource-transmutation", "overcharge"],
			[])
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "1"},
			_prioritised_binding(2),
			{"source_line": 3, "ability_id": "", "name": "Science Guild Support", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Resource Transmutation", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Overcharge", "model_role": "", "type": "Wargear profile", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_29"
		return rec

	if source == "ironkin-steeljacks-with-heavy-volkanite-disintegrators":
		var heavy_volk := {"id": "heavy-volkanite-disintegrator", "profiles": {"standard": _weapon("Heavy volkanite disintegrator", 24.0, 6, 4, 6, -1, 1, {"devastating-wounds": true})}}
		var rec := _record("ironkin-steeljacks-with-heavy-volkanite-disintegrators", "Ironkin Steeljacks with Heavy Volkanite Disintegrators", "000004143", "Ironkin-Steeljacks-with-Heavy-Volkanite-Disintegrators", {3: 80, 6: 170}, 3, 40.0,
			{"movement_inches": 5, "toughness": 6, "save_target": 2, "wounds": 3, "leadership_target": 7, "objective_control": 1, "invulnerable_target": 0},
			["LEAGUES OF VOTANN", "IRONKIN STEELJACKS", "INFANTRY", "IRONKIN STEELJACKS WITH HEAVY VOLKANITE DISINTEGRATORS"],
			[heavy_volk],
			[_plasma_knife(3, 6)],
			["Prioritised Efficiency", "Purge Response", "Preymark Crest"],
			["prioritised-efficiency", "purge-response", "preymark-crest"],
			[], {}, {3: 90, 6: 180}, {},
			{"ranged": [_autoch_bolter(4, true)], "melee": [_plasma_sword()]})
		rec.source_option_descriptions = [
			"The Steeljack Theyn's heavy volkanite disintegrator and plasma knife can be replaced with 1 Autoch-pattern bolter and 1 plasma sword.",
		]
		rec.source_ability_bindings = [
			_prioritised_binding(1),
			{"source_line": 2, "ability_id": "", "name": "Purge Response", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Preymark Crest", "model_role": "", "type": "Wargear", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_29"
		return rec

	if source == "ironkin-steeljacks-with-melee-weapons":
		var concussion_gauntlet := {"id": "concussion-gauntlet", "profiles": {"standard": _weapon("Concussion gauntlet", 0.0, 3, 4, 10, -2, 2, {"lethal-hits": true})}}
		var rec := _record("ironkin-steeljacks-with-melee-weapons", "Ironkin Steeljacks with Melee Weapons", "000004144", "Ironkin-Steeljacks-with-Melee-Weapons", {3: 75, 6: 150}, 3, 40.0,
			{"movement_inches": 5, "toughness": 6, "save_target": 2, "wounds": 3, "leadership_target": 7, "objective_control": 1, "invulnerable_target": 0},
			["LEAGUES OF VOTANN", "INFANTRY", "IRONKIN STEELJACKS", "IRONKIN STEELJACKS WITH MELEE WEAPONS"],
			[_autoch_bolter(4, true)],
			[_plasma_sword()],
			["Prioritised Efficiency", "Merciless Eradication", "Preymark Crest"],
			["prioritised-efficiency", "merciless-eradication", "preymark-crest"],
			[], {}, {3: 85, 6: 160}, {},
			{"ranged": [], "melee": [concussion_gauntlet]})
		rec.source_option_descriptions = [
			"Any number of models in this unit can each have their plasma sword replaced with 1 concussion gauntlet.",
		]
		rec.source_ability_bindings = [
			_prioritised_binding(1),
			{"source_line": 2, "ability_id": "", "name": "Merciless Eradication", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Preymark Crest", "model_role": "", "type": "Wargear", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_29"
		return rec

	if source == "cthonian-earthshakers":
		var breacher := {"id": "breacher-ordnance", "profiles": {"standard": _weapon("Breacher ordnance", 24.0, "D6+1", 5, 10, -1, 2, {"blast": 1, "heavy": true, "indirect-fire": true})}}
		var tremor := {"id": "tremor-shells", "profiles": {"standard": _weapon("Tremor shells", 36.0, "D6+4", 5, 6, -1, 1, {"blast": 1, "heavy": true, "indirect-fire": true})}}
		var rec := _record("cthonian-earthshakers", "Cthonian Earthshakers", "000004145", "Cthonian-Earthshakers", {2: 100}, 2, 80.0,
			{"movement_inches": 4, "toughness": 6, "save_target": 4, "wounds": 6, "leadership_target": 7, "objective_control": 2, "invulnerable_target": 0},
			["LEAGUES OF VOTANN", "INFANTRY", "ARTILLERY", "CTHONIAN", "EARTHSHAKERS"],
			[_autoch_bolt_pistol(4, true), _autoch_bolt_pistol(4, true), breacher],
			[{"id": "plasma-picks", "profiles": {"standard": _weapon("Plasma picks", 0.0, 4, 3, 5, -2, 1, {})}}],
			["Prioritised Efficiency", "Destabilising Quakes", "Geomantic Hunters"],
			["prioritised-efficiency", "destabilising-quakes", "geomantic-hunters"],
			[], {}, {}, {},
			{"ranged": [tremor], "melee": []})
		rec.source_option_descriptions = [
			"All models in this unit can each have their breacher ordnance replaced with 1 tremor shells.",
		]
		rec.source_ability_bindings = [
			_prioritised_binding(1),
			{"source_line": 2, "ability_id": "", "name": "Destabilising Quakes", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Geomantic Hunters", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_29"
		return rec

	if source == "kapricus-defenders":
		var magna_rail := {"id": "magna-rail-cannon", "profiles": {"standard": _weapon("Magna-rail cannon", 24.0, 1, 4, 14, -4, "D3+3", {"devastating-wounds": true, "heavy": true})}}
		var hylas_rotary := {"id": "hylas-rotary-cannon", "profiles": {"standard": _weapon("HYLas rotary cannon", 24.0, 6, 4, 6, -1, 2, {"sustained-hits": 1})}}
		var rec := _record("kapricus-defenders", "Kapricus Defenders", "000004146", "Kapricus-Defenders", {1: 75, 2: 150}, 1, 105.0,
			{"movement_inches": 12, "toughness": 7, "save_target": 4, "wounds": 7, "leadership_target": 7, "objective_control": 2, "invulnerable_target": 0},
			["LEAGUES OF VOTANN", "VEHICLE", "FLY", "HERNKYN", "KAPRICUS", "DEFENDERS"],
			[magna_rail, _twin_magna_coil_autocannon()],
			[{"id": "armoured-hull", "profiles": {"standard": _weapon("Armoured hull", 0.0, 3, 4, 6, 0, 1, {})}}],
			["Deadly Demise", "Scouts", "Prioritised Efficiency", "Opportunistic Manoeuvre", "Smoke Launcher"],
			["deadly-demise-1", "scouts-9", "prioritised-efficiency", "opportunistic-manoeuvre", "smoke-launcher"],
			[], {}, {1: 95, 2: 170}, {},
			{"ranged": [hylas_rotary], "melee": []})
		rec.base_size_source_note = "105 x 70mm (105 mm circular proxy)"
		rec.source_option_descriptions = [
			"Any number of models in this unit can each have their magna-rail cannon replaced with 1 HYLas rotary cannon.",
			"Any number of models can each be equipped with 1 smoke launcher.",
		]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "1"},
			{"source_line": 2, "ability_id": "000008344", "name": "Scouts", "model_role": "", "type": "Core", "parameter": "9\""},
			_prioritised_binding(3),
			{"source_line": 4, "ability_id": "", "name": "Opportunistic Manoeuvre", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Smoke Launcher", "model_role": "", "type": "Wargear", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_29"
		return rec

	if source == "kapricus-carrier":
		var rec := _record("kapricus-carrier", "Kapricus Carrier", "000004147", "Kapricus-Carrier", {1: 70}, 1, 105.0,
			{"movement_inches": 12, "toughness": 7, "save_target": 4, "wounds": 7, "leadership_target": 7, "objective_control": 2, "invulnerable_target": 0},
			["LEAGUES OF VOTANN", "TRANSPORT", "FLY", "VEHICLE", "DEDICATED TRANSPORT", "HERNKYN", "KAPRICUS", "CARRIER"],
			[_magna_coil_autocannon(), _twin_magna_coil_autocannon()],
			[{"id": "armoured-hull", "profiles": {"standard": _weapon("Armoured hull", 0.0, 3, 4, 6, 0, 1, {})}}],
			["Deadly Demise", "Firing Deck", "Scouts", "Prioritised Efficiency", "Scanner Uplinks", "Smoke Launcher"],
			["deadly-demise-1", "firing-deck-5", "scouts-9", "prioritised-efficiency", "scanner-uplinks", "smoke-launcher"],
			[], {}, {}, {1: 80}, {},
			{"capacity": 5, "required": ["LEAGUES OF VOTANN", "HERNKYN", "YAEGIRS"], "abilities": [{"name": "Firing Deck", "parameter": "5"}], "split_eligible": ["hernkyn-yaegirs"]})
		rec.base_size_source_note = "105 x 70mm (105 mm circular proxy)"
		rec.source_option_descriptions = ["This model can be equipped with 1 smoke launcher."]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "1"},
			{"source_line": 2, "ability_id": "000008334", "name": "Firing Deck", "model_role": "", "type": "Core", "parameter": "5"},
			{"source_line": 3, "ability_id": "000008344", "name": "Scouts", "model_role": "", "type": "Core", "parameter": "9\""},
			_prioritised_binding(4),
			{"source_line": 5, "ability_id": "", "name": "Scanner Uplinks", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 6, "ability_id": "", "name": "Smoke Launcher", "model_role": "", "type": "Wargear", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_29"
		return rec

	if source == "berehk-stornbrow":
		var kromlok := {"id": "kromloks-revenge", "profiles": {
			"graviton-strikes": _weapon("Kromlôk's Revenge – graviton strikes", 0.0, 4, 2, 10, -2, 4, {"anti-monster": 3, "anti-vehicle": 3}),
			"plasma-sweeps": _weapon("Kromlôk's Revenge – plasma sweeps", 0.0, 8, 2, 7, -2, 2, {}),
		}}
		var warforge := {"id": "warforge-gauntlets", "profiles": {"standard": _weapon("Warforge Gauntlets", 0.0, 2, 2, 6, -2, 1, {"extra-attacks": true})}}
		var rec := _record("berehk-stornbrow", "Berehk Stornbröw", "000004201", "Berehk-Stornbröw", {1: 85}, 1, 40.0,
			{"movement_inches": 6, "toughness": 6, "save_target": 5, "wounds": 5, "leadership_target": 7, "objective_control": 1, "invulnerable_target": 5, "feel_no_pain": [{"target": 4, "against": "any"}]},
			["LEAGUES OF VOTANN", "INFANTRY", "CHARACTER", "CTHONIAN", "BEREHK STORNBRÖW", "EPIC HERO"],
			[],
			[kromlok, warforge],
			["Feel No Pain", "Leader", "Prioritised Efficiency", "Break the Foe", "Relentless Avalanche"],
			["feel-no-pain-4", "leader", "prioritised-efficiency", "break-the-foe", "relentless-avalanche"],
			[])
		rec.source_option_descriptions = ["None"]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008338", "name": "Feel No Pain", "model_role": "", "type": "Core", "parameter": "4+"},
			{"source_line": 2, "ability_id": "000008346", "name": "Leader", "model_role": "", "type": "Core", "parameter": ""},
			_prioritised_binding(3),
			{"source_line": 4, "ability_id": "", "name": "Break the Foe", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Relentless Avalanche", "model_role": "", "type": "Datasheet", "parameter": ""},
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

static func _record(source: String, display_name: String, datasheet_id: String, slug: String, costs: Dictionary, default_models: int, base_size_mm: float, stats: Dictionary, keywords: Array, ranged: Array, melee: Array, ability_names: Array, supported_rules: Array, unsupported_abilities: Array, second_plus_costs: Dictionary = {}, third_plus_costs: Dictionary = {}, fourth_plus_costs: Dictionary = {}, additional_weapons: Dictionary = {}, transport: Dictionary = {}) -> Dictionary:
	var points_val: int = int(costs[default_models]) if costs.has(default_models) else 0
	var result := {
		"name": display_name, "source_book_id": SOURCE_BOOK_ID, "source_book_version": SOURCE_BOOK_VERSION,
		"source_datasheet_id": datasheet_id, "source_snapshot_id": SNAPSHOT_ID, "source_export_updated_at": EXPORT_UPDATED_AT,
		"source_manifest_sha256": PARENT_MANIFEST_SHA256, "source_slice_manifest_sha256": SLICE_MANIFEST_SHA256,
		"source_slice_catalog_sha256": SLICE_CATALOG_SHA256, "source_file_sha256": SOURCE_FILE_SHA256.duplicate(true),
		"source_url": "https://wahapedia.ru/wh40k11ed/factions/leagues-of-votann/" + slug,
		"points_by_models": costs.duplicate(true), "construction_model_sizes": costs.keys(),
		"models": default_models, "base_size_source_mm": base_size_mm, "base_radius_inches": float(base_size_mm) / 50.8,
		"stats": stats.duplicate(true), "keywords": keywords.duplicate(), "ranged": ranged.duplicate(true), "melee": melee.duplicate(true),
		"source_ability_names": ability_names.duplicate(), "supported_rule_ids": supported_rules.duplicate(),
		"unsupported_abilities": unsupported_abilities.duplicate(), "source_scope": "Leagues of Votann Faction Pack v1.2"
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
