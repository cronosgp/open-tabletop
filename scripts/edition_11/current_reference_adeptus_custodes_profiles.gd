extends RefCounted

const SNAPSHOT_ID := "20261031T053336Z"
const EXPORT_UPDATED_AT := "2026-10-30T22:19:16+03:00"
const SOURCE_POLICY := "wahapedia-e11-definitive-2026-10-18"
const PARENT_MANIFEST_SHA256 := "e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef"
const SLICE_MANIFEST_SHA256 := "de602ea3e5d8ffb30a16bbd2181cd91508d37587695312ed5538d5d55b2a432a"
const SLICE_CATALOG_SHA256 := "e1f7c6df96574a85c6a80a5a2d7f999b090c006846d3ef3b7de629e3a1257efa"
const SOURCE_BOOK_ID := "000000024"
const SOURCE_BOOK_NAME := "Adeptus Custodes"
const SOURCE_BOOK_TYPE := "App"
const SOURCE_BOOK_VERSION := ""
const SOURCE_BOOK_ERRATA_DATE := "01.01.0001 0:00:00"
const SOURCE_FILE_SHA256 := {
	"Factions": "b789fcfcc281630c6fd93ad43d20b696836ab8a7af984230ddf753b33b1ee6c3",
	"Source": "b22e44630f41e61d3e5032c4a960e297e1310c0605b08837c7ff8007a4d9ea40",
	"Datasheets": "fbfbc17253eaebbd5d5c98046f3d97aa498465205b3e4be86474f63ee8a4c760",
	"Datasheets_abilities": "3bf5102cbe6b7fc8772e246429ed5df8f1fdf781934740b89bc1785a079f52dd",
	"Datasheets_keywords": "fa6320427d67cc771e10201deba7d8edeea4ba705d8b9fbd4e44281be78517d6",
	"Datasheets_models": "b989a940ce9cf09f4dc6732095667568826b2cdeb14c133788735c4e36ec3bc0",
	"Datasheets_options": "a9ca9ec922dbc3657aec14ba40216f312a13f7dc2536ae0901806fd9490365b9",
	"Datasheets_wargear": "15e6e96500cba33bc7d08578446454493c45887a37d2e131823a28781fa45243",
	"Datasheets_unit_composition": "d95b815adbabb3ab459a75584c83fcfbf285da728ba8b6a7865b4837827ba4e1",
	"Datasheets_models_cost": "266b77c34e5d9209e948e6cf59c8151921056bdd40ec20947dbce0967fbeb1e6",
	"Datasheets_stratagems": "bac0d42c7fc396627bc723669c89c6f504a8d9710a9fe7e03d83b27a074e83fb",
	"Datasheets_enhancements": "db55da79ec11439fef026c9e7df4afc8602f540910fc3bbb4429220cf6300c67",
	"Datasheets_detachment_abilities": "053c39a50f7de28c051ddf23c42c1505caa9edc832a70995883ca4308fce37a5",
	"Datasheets_leader": "e8606d9450120bd8f07ed72a9a12e2f468738a32ea94c0afd32bce7a79126925",
	"Stratagems": "82519401ca2234da75438b92fef026ecc08cf1b2041133c7fdb361dfe10fa978",
	"Abilities": "af348c760c5d2a4d61c5efd45f06c85a3641af354bd1a7f9599b63c119be28fb",
	"Enhancements": "aa64064cfd6c7ac698089334a45d03b7573c59b1b9bcd652532e36f51d6c424d",
	"Enhancements_wargear": "4c31e1e3775e235c75364ff81d93f9e220c2fc5af056c50180ce53bf896e19b1",
	"Detachment_abilities": "aa82aaa5a6a5e0f05c933c9f236835fe2ed61f508964a4f5facd578cb9c099bc",
	"Detachments": "8cf9c75fb6ebd0aab3474b87c29c259075ceb567132bc16c2bc44dddbe2fee5e",
	"Detachments_chapter_dp": "714f5f72254c42bbcd5a45e0c9aecec1a7eb69bca018f1efb7d0d2e2c0de0e07",
	"Last_update": "a5aade6952965f3d43829353ed61936fd159dfb4058b329b171e439d081c33b0",
}

const SOURCE_SHEETS := {
	"trajann-valoris": {"id": "000001446", "name": "Trajann Valoris"},
	"shield-captain": {"id": "000001447", "name": "Shield-Captain"},
	"shield-captain-in-allarus-terminator-armour": {"id": "000001448", "name": "Shield-Captain in Allarus Terminator Armour"},
	"shield-captain-on-dawneagle-jetbike": {"id": "000001449", "name": "Shield-Captain on Dawneagle Jetbike"},
	"custodian-wardens": {"id": "000001450", "name": "Custodian Wardens"},
	"allarus-custodians": {"id": "000001453", "name": "Allarus Custodians"},
	"vertus-praetors": {"id": "000001454", "name": "Vertus Praetors"},
	"contemptor-achillus-dreadnought": {"id": "000001458", "name": "Contemptor-Achillus Dreadnought"},
	"caladius-grav-tank": {"id": "000001460", "name": "Caladius Grav-Tank"},
	"coronus-grav-carrier": {"id": "000001461", "name": "Coronus Grav-Carrier"},
	"telemon-heavy-dreadnought": {"id": "000001479", "name": "Telemon Heavy Dreadnought"},
	"contemptor-galatus-dreadnought": {"id": "000001557", "name": "Contemptor-Galatus Dreadnought"},
	"pallas-grav-attack": {"id": "000001562", "name": "Pallas Grav-Attack"},
	"blade-champion": {"id": "000002518", "name": "Blade Champion"},
	"knight-centura": {"id": "000002520", "name": "Knight-Centura"},
	"anathema-psykana-rhino": {"id": "000002524", "name": "Anathema Psykana Rhino"},
	"custodian-guard-sodality": {"id": "000004251", "name": "Custodian Guard Sodality"},
	"prosecutor-squad": {"id": "000004252", "name": "Prosecutor Squad"},
	"venatari-with-verutum-lances": {"id": "000004253", "name": "Venatari with Verutum Lances"},
	"aquilon-terminators-with-solarite-power-gauntlets": {"id": "000004254", "name": "Aquilon Terminators with Solarite Power Gauntlets"},
	"sentinel-guard-sodality": {"id": "000004255", "name": "Sentinel Guard Sodality"},
	"witchseeker-squad": {"id": "000004256", "name": "Witchseeker Squad"},
	"gyrfalcon-jetbike-sodality": {"id": "000004257", "name": "Gyrfalcon Jetbike Sodality"},
	"vigilator-squad": {"id": "000004258", "name": "Vigilator Squad"},
	"aquilon-terminators-with-solarite-power-talons": {"id": "000004259", "name": "Aquilon Terminators with Solarite Power Talons"},
	"caladius-annihilator-grav-tank": {"id": "000004261", "name": "Caladius Annihilator Grav-Tank"},
	"venatari-with-kinetic-destroyers": {"id": "000004262", "name": "Venatari with Kinetic Destroyers"},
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
	if source == "trajann-valoris":
		var rec := _record("trajann-valoris", "Trajann Valoris", "000001446", "Trajann-Valoris", {1: 265}, 1, 40.0,
			{"movement_inches": 8, "toughness": 7, "save_target": 2, "wounds": 10, "leadership_target": 5, "objective_control": 2, "invulnerable_target": 4, "feel_no_pain": [{"target": 5, "against": "any"}]},
			["ADEPTUS CUSTODES", "EPIC HERO", "IMPERIUM", "CHARACTER", "INFANTRY"],
			[{"id": "eagles-scream", "profiles": {"standard": _weapon("Eagle’s Scream", 24.0, 2, 2, 6, -2, 2, {"assault": true, "rapid-fire": 2})}}],
			[{"id": "watchers-axe", "profiles": {"standard": _weapon("Watcher’s Axe", 0.0, 6, 2, 12, -3, 4, {"cleave": 1})}}],
			["Deep Strike", "Feel No Pain 5+", "Leader", "Aegis of the Emperor", "Aquila Commander", "Martial Ka’tah", "Captain-General (Aura)", "Moment Shackle (Once per battle, per army)", "SUPREME COMMANDER"],
			["deep-strike", "feel-no-pain-5", "leader", "aegis-of-the-emperor", "aquila-commander", "martial-katah", "captain-general", "moment-shackle", "supreme-commander"], [])
		rec.max_supported_copies = 1
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000008338", "name": "Feel No Pain", "model_role": "", "type": "Core", "parameter": "5+"},
			{"source_line": 3, "ability_id": "000008346", "name": "Leader", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 4, "ability_id": "000011234", "name": "Aegis of the Emperor", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 5, "ability_id": "000011233", "name": "Aquila Commander", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 6, "ability_id": "000008391", "name": "Martial Ka’tah", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 7, "ability_id": "", "name": "Captain-General (Aura)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 8, "ability_id": "", "name": "Moment Shackle (Once per battle, per army)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 9, "ability_id": "", "name": "SUPREME COMMANDER", "model_role": "", "type": "Fortification (левая колонка)", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "shield-captain":
		var rec := _record("shield-captain", "Shield-Captain", "000001447", "Shield-Captain", {1: 180}, 1, 40.0,
			{"movement_inches": 8, "toughness": 7, "save_target": 2, "wounds": 8, "leadership_target": 5, "objective_control": 2, "invulnerable_target": 4},
			["ADEPTUS CUSTODES", "INFANTRY", "CHARACTER", "IMPERIUM", "SHIELD-CAPTAIN"],
			[{"id": "pyrithite-spear", "profiles": {"standard": _weapon("Pyrithite Spear", 12.0, 1, 2, 10, -3, "D3+2", {"assault": true, "melta": 2})}}],
			[{"id": "pyrithite-spear", "profiles": {"standard": _weapon("Pyrithite Spear", 0.0, 8, 2, 8, -2, 2, {"cleave": 1})}}],
			["Deep Strike", "Leader", "Aquila Commander", "Aegis of the Emperor", "Martial Ka’tah", "Master of Ka’tahs (Once per battle round, per unit)", "Vengeful Surge (Once per battle, per unit)", "Praesidium Shield"],
			["deep-strike", "leader", "aquila-commander", "aegis-of-the-emperor", "martial-katah", "master-of-katahs", "vengeful-surge", "praesidium-shield"], [],
			{1: 200}, {}, {}, {"ranged": {"castellan-axe": {"id": "castellan-axe", "profiles": {"standard": _weapon("Castellan Axe", 24.0, 2, 2, 5, -1, 2, {"assault": true, "rapid-fire": 2})}}, "guardian-spear": {"id": "guardian-spear", "profiles": {"standard": _weapon("Guardian Spear", 24.0, 2, 2, 5, -1, 2, {"assault": true, "rapid-fire": 2})}}}, "melee": {"castellan-axe": {"id": "castellan-axe", "profiles": {"standard": _weapon("Castellan Axe", 0.0, 5, 2, 10, -2, 4, {})}}, "eternity-pattern-paragon-blade": {"id": "eternity-pattern-paragon-blade", "profiles": {"standard": _weapon("Eternity-pattern Paragon Blade", 0.0, 6, 2, 10, -3, 3, {"precision": true})}}, "guardian-spear": {"id": "guardian-spear", "profiles": {"standard": _weapon("Guardian Spear", 0.0, 8, 2, 8, -2, 2, {"cleave": 1})}}}}, {})
		rec.wargear_costs = {"praesidium-shield": 25}
		rec.source_option_descriptions = ["This model’s Pyrithite Spear can be replaced with 1 Eternity-pattern Paragon Blade.", "This model’s Pyrithite Spear and Praesidium Shield can be replaced with one of the following: - Castellan Axe - Guardian Spear"]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000008346", "name": "Leader", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "000011233", "name": "Aquila Commander", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "000011234", "name": "Aegis of the Emperor", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 5, "ability_id": "000008391", "name": "Martial Ka’tah", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 6, "ability_id": "", "name": "Master of Ka’tahs (Once per battle round, per unit)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 7, "ability_id": "", "name": "Vengeful Surge (Once per battle, per unit)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 8, "ability_id": "", "name": "Praesidium Shield", "model_role": "", "type": "Wargear", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "shield-captain-in-allarus-terminator-armour":
		var rec := _record("shield-captain-in-allarus-terminator-armour", "Shield-Captain in Allarus Terminator Armour", "000001448", "Shield-Captain-in-Allarus-Terminator-Armour", {1: 185}, 1, 40.0,
			{"movement_inches": 7, "toughness": 8, "save_target": 2, "wounds": 9, "leadership_target": 5, "objective_control": 2, "invulnerable_target": 4},
			["ADEPTUS CUSTODES", "IMPERIUM", "CHARACTER", "TERMINATOR", "SHIELD-CAPTAIN", "INFANTRY"],
			[{"id": "balistus-grenade-launcher", "profiles": {"standard": _weapon("Balistus Grenade Launcher", 18.0, 3, 2, 5, -1, 1, {"assault": true, "blast": 1})}}, {"id": "guardian-spear", "profiles": {"standard": _weapon("Guardian Spear", 24.0, 2, 2, 5, -1, 2, {"assault": true, "rapid-fire": 2})}}],
			[{"id": "guardian-spear", "profiles": {"standard": _weapon("Guardian Spear", 0.0, 8, 2, 8, -2, 2, {"cleave": 1})}}],
			["Deep Strike", "Leader", "Aegis of the Emperor", "Aquila Commander", "Martial Ka’tah", "Master of Ka’tahs (Once per battle round, per unit)", "Archeotech Teleport-shunter (Once per battle, per unit)"],
			["deep-strike", "leader", "aegis-of-the-emperor", "aquila-commander", "martial-katah", "master-of-katahs", "archeotech-teleport-shunter"], [],
			{1: 205}, {}, {}, {"ranged": {"castellan-axe": {"id": "castellan-axe", "profiles": {"standard": _weapon("Castellan Axe", 24.0, 2, 2, 5, -1, 2, {"assault": true, "rapid-fire": 2})}}}, "melee": {"castellan-axe": {"id": "castellan-axe", "profiles": {"standard": _weapon("Castellan Axe", 0.0, 5, 2, 10, -2, 4, {})}}}}, {})
		rec.source_option_descriptions = ["This model’s Guardian Spear can be replaced with 1 Castellan Axe."]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000008346", "name": "Leader", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "000011234", "name": "Aegis of the Emperor", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "000011233", "name": "Aquila Commander", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 5, "ability_id": "000008391", "name": "Martial Ka’tah", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 6, "ability_id": "", "name": "Master of Ka’tahs (Once per battle round, per unit)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 7, "ability_id": "", "name": "Archeotech Teleport-shunter (Once per battle, per unit)", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "shield-captain-on-dawneagle-jetbike":
		var rec := _record("shield-captain-on-dawneagle-jetbike", "Shield-Captain on Dawneagle Jetbike", "000001449", "Shield-Captain-on-Dawneagle-Jetbike", {1: 205}, 1, 75.0,
			{"movement_inches": 12, "toughness": 8, "save_target": 2, "wounds": 10, "leadership_target": 5, "objective_control": 2, "invulnerable_target": 4},
			["ADEPTUS CUSTODES", "SHIELD-CAPTAIN", "CHARACTER", "FLY", "IMPERIUM", "MOUNTED"],
			[{"id": "salvo-launcher", "profiles": {"standard": _weapon("Salvo Launcher", 24.0, 2, 2, 10, -2, "D3+2", {})}}],
			[{"id": "interceptor-lance", "profiles": {"standard": _weapon("Interceptor Lance", 0.0, 8, 2, 8, -2, 2, {"lance": true})}}],
			["Deep Strike", "Leader", "Aegis of the Emperor", "Aquila Commander", "Martial Ka’tah", "Master of Ka’tahs (Once per battle round, per unit)", "Sweeping Advance (Once per battle, per unit)"],
			["deep-strike", "leader", "aegis-of-the-emperor", "aquila-commander", "martial-katah", "master-of-katahs", "sweeping-advance"], [],
			{1: 225}, {}, {}, {"ranged": {"hurricane-bolter": {"id": "hurricane-bolter", "profiles": {"standard": _weapon("Hurricane Bolter", 18.0, 3, 2, 5, -1, 2, {"rapid-fire": 3, "twin-linked": true})}}}}, {})
		rec.base_size_source_note = "75 x 42mm (75 mm circular proxy)"
		rec.source_option_descriptions = ["This model’s Salvo Launcher can be replaced with 1 Hurricane Bolter."]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000008346", "name": "Leader", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "000011234", "name": "Aegis of the Emperor", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "000011233", "name": "Aquila Commander", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 5, "ability_id": "000008391", "name": "Martial Ka’tah", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 6, "ability_id": "", "name": "Master of Ka’tahs (Once per battle round, per unit)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 7, "ability_id": "", "name": "Sweeping Advance (Once per battle, per unit)", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "custodian-wardens":
		var rec := _record("custodian-wardens", "Custodian Wardens", "000001450", "Custodian-Wardens", {2: 200, 3: 295}, 2, 40.0,
			{"movement_inches": 8, "toughness": 7, "save_target": 2, "wounds": 6, "leadership_target": 5, "objective_control": 2, "invulnerable_target": 4},
			["ADEPTUS CUSTODES", "INFANTRY", "IMPERIUM", "TRUSTED SENTINEL"],
			[{"id": "guardian-spear", "profiles": {"standard": _weapon("Guardian Spear", 24.0, 2, 2, 5, -1, 2, {"assault": true, "rapid-fire": 2})}}],
			[{"id": "guardian-spear", "profiles": {"standard": _weapon("Guardian Spear", 0.0, 6, 2, 8, -2, 2, {})}}],
			["Deep Strike", "Aegis of the Emperor", "Martial Ka’tah", "Living Fortress", "Vexilla"],
			["deep-strike", "aegis-of-the-emperor", "martial-katah", "living-fortress", "vexilla"], [],
			{2: 230, 3: 325}, {}, {}, {"ranged": {"castellan-axe": {"id": "castellan-axe", "profiles": {"standard": _weapon("Castellan Axe", 24.0, 2, 2, 5, -1, 2, {"assault": true, "rapid-fire": 2})}}}, "melee": {"castellan-axe": {"id": "castellan-axe", "profiles": {"standard": _weapon("Castellan Axe", 0.0, 3, 2, 10, -2, 4, {})}}}}, {})
		rec.model_roles = ["2-3 Custodian Wardens"]
		rec.source_option_descriptions = ["All models in this unit can each have their Guardian Spear replaced with 1 Castellan Axe.", "1 model can be equipped with 1 Vexilla."]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000011234", "name": "Aegis of the Emperor", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "000008391", "name": "Martial Ka’tah", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Living Fortress", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Vexilla", "model_role": "", "type": "Wargear", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "allarus-custodians":
		var rec := _record("allarus-custodians", "Allarus Custodians", "000001453", "Allarus-Custodians", {2: 180, 3: 270}, 2, 40.0,
			{"movement_inches": 7, "toughness": 8, "save_target": 2, "wounds": 6, "leadership_target": 5, "objective_control": 2, "invulnerable_target": 4},
			["ADEPTUS CUSTODES", "TERMINATOR", "INFANTRY", "IMPERIUM"],
			[{"id": "balistus-grenade-launcher", "profiles": {"standard": _weapon("Balistus Grenade Launcher", 18.0, 3, 2, 5, -1, 1, {"assault": true, "blast": 1})}}, {"id": "guardian-spear", "profiles": {"standard": _weapon("Guardian Spear", 24.0, 2, 2, 5, -1, 2, {"assault": true, "rapid-fire": 2})}}],
			[{"id": "guardian-spear", "profiles": {"standard": _weapon("Guardian Spear", 0.0, 6, 2, 8, -2, 2, {})}}],
			["Deep Strike", "Aegis of the Emperor", "Martial Ka’tah", "Slayer of Tyrants", "Vexilla"],
			["deep-strike", "aegis-of-the-emperor", "martial-katah", "slayer-of-tyrants", "vexilla"], [],
			{}, {2: 210, 3: 300}, {}, {"ranged": {"castellan-axe": {"id": "castellan-axe", "profiles": {"standard": _weapon("Castellan Axe", 24.0, 2, 2, 5, -1, 2, {"assault": true, "rapid-fire": 2})}}}, "melee": {"castellan-axe": {"id": "castellan-axe", "profiles": {"standard": _weapon("Castellan Axe", 0.0, 3, 2, 10, -2, 4, {})}}}}, {})
		rec.model_roles = ["2-3 Allarus Custodians"]
		rec.source_option_descriptions = ["1 model can be equipped with 1 Vexilla.", "All models in this unit can each have their Guardian Spear replaced with 1 Castellan Axe."]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000011234", "name": "Aegis of the Emperor", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "000008391", "name": "Martial Ka’tah", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Slayer of Tyrants", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Vexilla", "model_role": "", "type": "Wargear", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "vertus-praetors":
		var rec := _record("vertus-praetors", "Vertus Praetors", "000001454", "Vertus-Praetors", {2: 220, 3: 330}, 2, 75.0,
			{"movement_inches": 12, "toughness": 8, "save_target": 2, "wounds": 7, "leadership_target": 5, "objective_control": 2, "invulnerable_target": 4},
			["ADEPTUS CUSTODES", "MOUNTED", "FLY", "IMPERIUM"],
			[{"id": "salvo-launcher", "profiles": {"standard": _weapon("Salvo Launcher", 24.0, 2, 2, 10, -2, "D3+2", {})}}],
			[{"id": "interceptor-lance", "profiles": {"standard": _weapon("Interceptor Lance", 0.0, 6, 2, 8, -2, 2, {"lance": true})}}],
			["Deep Strike", "Aegis of the Emperor", "Martial Ka’tah", "Quicksilver Execution"],
			["deep-strike", "aegis-of-the-emperor", "martial-katah", "quicksilver-execution"], [],
			{2: 240, 3: 350}, {}, {}, {"ranged": {"hurricane-bolter": {"id": "hurricane-bolter", "profiles": {"standard": _weapon("Hurricane Bolter", 18.0, 3, 2, 5, -1, 2, {"rapid-fire": 3, "twin-linked": true})}}}}, {})
		rec.model_roles = ["2-3 Vertus Praetors"]
		rec.base_size_source_note = "75 x 42mm (75 mm circular proxy)"
		rec.source_option_descriptions = ["All models in this unit can each have their Salvo Launcher replaced with 1 Hurricane Bolter."]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000011234", "name": "Aegis of the Emperor", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "000008391", "name": "Martial Ka’tah", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Quicksilver Execution", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "contemptor-achillus-dreadnought":
		var rec := _record("contemptor-achillus-dreadnought", "Contemptor-Achillus Dreadnought", "000001458", "Contemptor-Achillus-Dreadnought", {1: 230}, 1, 60.0,
			{"movement_inches": 9, "toughness": 10, "save_target": 2, "wounds": 12, "leadership_target": 5, "objective_control": 3, "invulnerable_target": 5},
			["ADEPTUS CUSTODES", "WALKER", "IMPERIUM", "DREADNOUGHT", "VEHICLE"],
			[{"id": "dreadspear", "profiles": {"standard": _weapon("Dreadspear", 18.0, 2, 2, 10, -3, "D3+2", {})}}, {"id": "lastrum-storm-bolter", "profiles": {"standard": _weapon("Lastrum Storm Bolter", 24.0, 3, 2, 5, -1, 1, {"rapid-fire": 3})}}, {"id": "lastrum-storm-bolter-2", "profiles": {"standard": _weapon("Lastrum Storm Bolter", 24.0, 3, 2, 5, -1, 1, {"rapid-fire": 3})}}],
			[{"id": "dreadspear", "profiles": {"standard": _weapon("Dreadspear", 0.0, 5, 2, 12, -3, "D3+3", {"lance": true})}}],
			["Damaged: 4", "Deadly Demise D3", "Aegis of the Emperor", "Martial Ka’tah", "Unyielding Ancient"],
			["damaged-4", "deadly-demise-d3", "aegis-of-the-emperor", "martial-katah", "unyielding-ancient"], [],
			{}, {1: 260}, {}, {"ranged": {"adrathic-combi-destructor": {"id": "adrathic-combi-destructor", "profiles": {"standard": _weapon("Adrathic Combi-destructor", 12.0, 2, 2, 5, -2, 3, {})}}, "twin-infernus-incinerator": {"id": "twin-infernus-incinerator", "profiles": {"standard": _weapon("Twin Infernus Incinerator", 12.0, 3, 0, 6, -1, 1, {"blast": 2, "torrent": true, "twin-linked": true})}}}}, {})
		rec.source_option_descriptions = ["This model’s 2 Lastrum Storm Bolter can be replaced with one of the following: - 2 Adrathic Combi-destructor - 2 Twin Infernus Incinerator"]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000011125", "name": "Damaged", "model_role": "", "type": "Core", "parameter": "4"},
			{"source_line": 2, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D3"},
			{"source_line": 3, "ability_id": "000011234", "name": "Aegis of the Emperor", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "000008391", "name": "Martial Ka’tah", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Unyielding Ancient", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "caladius-grav-tank":
		var rec := _record("caladius-grav-tank", "Caladius Grav-Tank", "000001460", "Caladius-Grav-Tank", {1: 230}, 1, 150.0,
			{"movement_inches": 10, "toughness": 11, "save_target": 2, "wounds": 14, "leadership_target": 5, "objective_control": 4, "invulnerable_target": 5},
			["ADEPTUS CUSTODES", "VEHICLE", "IMPERIUM", "GRAV-ASSAULT", "FRAME", "FLY", "CALADIUS"],
			[{"id": "iliastus-accelerator-cannon", "profiles": {"standard": _weapon("Iliastus Accelerator Cannon", 48.0, 4, 2, 10, -1, 3, {"rapid-fire": 4, "sustained-hits-non-monster-vehicle": 1})}}, {"id": "twin-lastrum-bolt-cannon", "profiles": {"standard": _weapon("Twin Lastrum Bolt Cannon", 36.0, 3, 2, 6, -2, 2, {"sustained-hits": 1, "twin-linked": true})}}],
			[{"id": "armoured-hull", "profiles": {"standard": _weapon("Armoured Hull", 0.0, 4, 4, 6, 0, 1, {})}}],
			["Damaged: 5", "Deadly Demise D3", "Deep Strike", "Aegis of the Emperor", "Destructor Optics"],
			["damaged-5", "deadly-demise-d3", "deep-strike", "aegis-of-the-emperor", "destructor-optics"], [],
			{}, {1: 260}, {}, {"ranged": {"twin-neutronium-cascade-projectors": {"id": "twin-neutronium-cascade-projectors", "profiles": {"standard": _weapon("Twin Neutronium Cascade Projectors", 12.0, 3, 0, 7, -2, 1, {"blast": 1, "torrent": true, "twin-linked": true})}}}}, {})
		rec.base_size_source_note = "150 x 95mm (150 mm circular proxy)"
		rec.source_option_descriptions = ["This model’s Twin Lastrum Bolt Cannon can be replaced with 1 Twin Neutronium Cascade Projectors."]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000011125", "name": "Damaged", "model_role": "", "type": "Core", "parameter": "5"},
			{"source_line": 2, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D3"},
			{"source_line": 3, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 4, "ability_id": "000011234", "name": "Aegis of the Emperor", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Destructor Optics", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "coronus-grav-carrier":
		var rec := _record("coronus-grav-carrier", "Coronus Grav-Carrier", "000001461", "Coronus-Grav-Carrier", {1: 225}, 1, 150.0,
			{"movement_inches": 12, "toughness": 12, "save_target": 2, "wounds": 16, "leadership_target": 5, "objective_control": 5, "invulnerable_target": 5},
			["ADEPTUS CUSTODES", "FLY", "VEHICLE", "FRAME", "GRAV-ASSAULT", "IMPERIUM", "TRANSPORT"],
			[{"id": "twin-arachnus-blaze-cannon", "profiles": {"standard": _weapon("Twin Arachnus Blaze Cannon", 24.0, 2, 2, 10, -3, "D3+2", {"twin-linked": true})}}, {"id": "twin-lastrum-bolt-cannon", "profiles": {"standard": _weapon("Twin Lastrum Bolt Cannon", 36.0, 3, 2, 6, -2, 2, {"sustained-hits": 1, "twin-linked": true})}}],
			[{"id": "armoured-hull", "profiles": {"standard": _weapon("Armoured Hull", 0.0, 6, 4, 8, 0, 1, {})}}],
			["Damaged: 6", "Deadly Demise D6", "Deep Strike", "Aegis of the Emperor", "Repulsor Suspensor Technology (Once per phase, per unit)", "Assault Vehicle"],
			["damaged-6", "deadly-demise-d6", "deep-strike", "aegis-of-the-emperor", "repulsor-suspensor-technology", "assault-vehicle"], [],
			{}, {1: 245}, {}, {"ranged": {"twin-neutronium-cascade-projectors": {"id": "twin-neutronium-cascade-projectors", "profiles": {"standard": _weapon("Twin Neutronium Cascade Projectors", 12.0, 3, 0, 7, -2, 1, {"blast": 1, "torrent": true, "twin-linked": true})}}}}, {"capacity": 8, "required": ["ADEPTUS CUSTODES", "INFANTRY"], "forbidden": ["JUMP PACK"], "abilities": [{"name": "Assault Vehicle"}], "source_text": "This model has a transport capacity of 8 Adeptus Custodes Infantry models. It cannot transport Jump Pack models."})
		rec.base_size_source_note = "150 x 95mm (150 mm circular proxy)"
		rec.source_option_descriptions = ["This model’s Twin Lastrum Bolt Cannon can be replaced with 1 Twin Neutronium Cascade Projectors."]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000011125", "name": "Damaged", "model_role": "", "type": "Core", "parameter": "6"},
			{"source_line": 2, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D6"},
			{"source_line": 3, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 4, "ability_id": "000011234", "name": "Aegis of the Emperor", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Repulsor Suspensor Technology (Once per phase, per unit)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 6, "ability_id": "", "name": "Assault Vehicle", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "telemon-heavy-dreadnought":
		var rec := _record("telemon-heavy-dreadnought", "Telemon Heavy Dreadnought", "000001479", "Telemon-Heavy-Dreadnought", {1: 280}, 1, 100.0,
			{"movement_inches": 10, "toughness": 11, "save_target": 2, "wounds": 14, "leadership_target": 5, "objective_control": 4, "invulnerable_target": 4},
			["ADEPTUS CUSTODES", "VEHICLE", "WALKER", "IMPERIUM", "DREADNOUGHT"],
			[{"id": "spiculus-bolt-launcher", "profiles": {"standard": _weapon("Spiculus Bolt Launcher", 36.0, 6, 2, 5, -1, 1, {"blast": 2})}}, {"id": "twin-neutronium-cascade-projectors", "profiles": {"standard": _weapon("Twin Neutronium Cascade Projectors", 12.0, 3, 0, 7, -2, 1, {"blast": 1, "torrent": true, "twin-linked": true})}}, {"id": "twin-neutronium-cascade-projectors-2", "profiles": {"standard": _weapon("Twin Neutronium Cascade Projectors", 12.0, 3, 0, 7, -2, 1, {"blast": 1, "torrent": true, "twin-linked": true})}}],
			[{"id": "dual-caestus-fists", "profiles": {"standard": _weapon("Dual Caestus Fists", 0.0, 7, 2, 14, -3, 4, {"twin-linked": true})}}],
			["Damaged: 5", "Deadly Demise D3", "Aegis of the Emperor", "Martial Ka’tah", "Guardian Eternal"],
			["damaged-5", "deadly-demise-d3", "aegis-of-the-emperor", "martial-katah", "guardian-eternal"], [],
			{1: 310}, {}, {}, {"ranged": {"adrathic-desolator": {"id": "adrathic-desolator", "profiles": {"standard": _weapon("Adrathic Desolator", 24.0, 4, 2, 10, -2, 4, {})}}, "arachnus-storm-cannon": {"id": "arachnus-storm-cannon", "profiles": {"standard": _weapon("Arachnus Storm Cannon", 24.0, 12, 2, 6, -1, 1, {"devastating-wounds": true, "sustained-hits": 1})}}, "iliastus-accelerator-culverin": {"id": "iliastus-accelerator-culverin", "profiles": {"standard": _weapon("Iliastus Accelerator Culverin", 48.0, 3, 2, 10, -1, 3, {"rapid-fire": 3})}}}, "melee": {"caestus-fist": {"id": "caestus-fist", "profiles": {"standard": _weapon("Caestus Fist", 0.0, 5, 2, 14, -3, 4, {})}}}}, {})
		rec.source_option_descriptions = ["This model’s Dual Caestus Fists and 2 Twin Neutronium Cascade Projectors can be replaced with one of the following: - 1 Adrathic Desolator, 1 Caestus Fist and 1 Twin Neutronium Cascade Projectors - 1 Arachnus Storm Cannon, 1 Caestus Fist and 1 Twin Neutronium Cascade Projectors - 1 Caestus Fist, 1 Iliastus Accelerator Culverin and 1 Twin Neutronium Cascade Projectors"]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000011125", "name": "Damaged", "model_role": "", "type": "Core", "parameter": "5"},
			{"source_line": 2, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D3"},
			{"source_line": 3, "ability_id": "000011234", "name": "Aegis of the Emperor", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "000008391", "name": "Martial Ka’tah", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Guardian Eternal", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "contemptor-galatus-dreadnought":
		var rec := _record("contemptor-galatus-dreadnought", "Contemptor-Galatus Dreadnought", "000001557", "Contemptor-Galatus-Dreadnought", {1: 220}, 1, 60.0,
			{"movement_inches": 9, "toughness": 10, "save_target": 2, "wounds": 12, "leadership_target": 5, "objective_control": 3, "invulnerable_target": 4},
			["ADEPTUS CUSTODES", "VEHICLE", "DREADNOUGHT", "IMPERIUM", "WALKER"],
			[{"id": "warblade", "profiles": {"standard": _weapon("Warblade", 12.0, 4, 0, 6, -1, 2, {"blast": 2, "torrent": true, "twin-linked": true})}}],
			[{"id": "warblade", "profiles": {"standard": _weapon("Warblade", 0.0, 8, 2, 10, -2, 3, {"cleave": 1, "sustained-hits-non-monster-vehicle": 1})}}],
			["Damaged: 4", "Deadly Demise D3", "Aegis of the Emperor", "Martial Ka’tah", "Unyielding Ancient"],
			["damaged-4", "deadly-demise-d3", "aegis-of-the-emperor", "martial-katah", "unyielding-ancient"], [],
			{}, {1: 250}, {}, {}, {})
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000011125", "name": "Damaged", "model_role": "", "type": "Core", "parameter": "4"},
			{"source_line": 2, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D3"},
			{"source_line": 3, "ability_id": "000011234", "name": "Aegis of the Emperor", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "000008391", "name": "Martial Ka’tah", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Unyielding Ancient", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "pallas-grav-attack":
		var rec := _record("pallas-grav-attack", "Pallas Grav-Attack", "000001562", "Pallas-Grav-Attack", {1: 135}, 1, 105.0,
			{"movement_inches": 12, "toughness": 9, "save_target": 2, "wounds": 10, "leadership_target": 5, "objective_control": 2, "invulnerable_target": 5},
			["ADEPTUS CUSTODES", "IMPERIUM", "GRAV-ASSAULT", "FRAME", "FLY", "VEHICLE"],
			[{"id": "twin-arachnus-blaze-cannon", "profiles": {"standard": _weapon("Twin Arachnus Blaze Cannon", 24.0, 2, 2, 10, -3, "D3+2", {"twin-linked": true})}}],
			[{"id": "armoured-hull", "profiles": {"standard": _weapon("Armoured Hull", 0.0, 3, 4, 6, 0, 1, {})}}],
			["Deadly Demise 1", "Deep Strike", "Aegis of the Emperor", "Mobile Hunter"],
			["deadly-demise-1", "deep-strike", "aegis-of-the-emperor", "mobile-hunter"], [],
			{}, {}, {}, {"ranged": {"twin-iliastus-accelerator-fusil": {"id": "twin-iliastus-accelerator-fusil", "profiles": {"standard": _weapon("Twin Iliastus Accelerator Fusil", 48.0, 2, 2, 10, -1, 3, {"rapid-fire": 2, "twin-linked": true})}}}}, {})
		rec.base_size_source_note = "105 x 70mm (105 mm circular proxy)"
		rec.source_option_descriptions = ["This model’s Twin Arachnus Blaze Cannon can be replaced with 1 Twin Iliastus Accelerator Fusil."]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "1"},
			{"source_line": 2, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "000011234", "name": "Aegis of the Emperor", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Mobile Hunter", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "blade-champion":
		var rec := _record("blade-champion", "Blade Champion", "000002518", "Blade-Champion", {1: 175}, 1, 40.0,
			{"movement_inches": 8, "toughness": 7, "save_target": 2, "wounds": 7, "leadership_target": 5, "objective_control": 2, "invulnerable_target": 4},
			["ADEPTUS CUSTODES", "IMPERIUM", "CHARACTER", "INFANTRY"],
			[],
			[{"id": "vaultswords", "profiles": {"behemor": _weapon("Vaultswords - Behemor", 0.0, 5, 2, 10, -3, 3, {"devastating-wounds": true}), "hurricanis": _weapon("Vaultswords - Hurricanis", 0.0, 10, 2, 6, -2, 1, {"cleave": 1, "sustained-hits": 1}), "victus": _weapon("Vaultswords - Victus", 0.0, 8, 2, 8, -3, 2, {"precision": true})}}],
			["Deep Strike", "Leader", "Aegis of the Emperor", "Martial Ka’tah", "Swift Onslaught", "Sword of the Throne"],
			["deep-strike", "leader", "aegis-of-the-emperor", "martial-katah", "swift-onslaught", "sword-of-the-throne"], [],
			{}, {1: 195}, {}, {}, {})
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000008346", "name": "Leader", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "000011234", "name": "Aegis of the Emperor", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "000008391", "name": "Martial Ka’tah", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Swift Onslaught", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 6, "ability_id": "", "name": "Sword of the Throne", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "knight-centura":
		var rec := _record("knight-centura", "Knight-Centura", "000002520", "Knight-Centura", {1: 55}, 1, 32.0,
			{"movement_inches": 7, "toughness": 3, "save_target": 3, "wounds": 4, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 5},
			["ANATHEMA PSYKANA", "ADEPTUS CUSTODES", "INFANTRY", "CHARACTER", "IMPERIUM"],
			[],
			[{"id": "executioner-greatblade", "profiles": {"standard": _weapon("Executioner Greatblade", 0.0, 4, 2, 5, -2, 2, {"anti-psyker": 5, "cleave": 1, "devastating-wounds-psyker": true})}}],
			["Scouts 7\"", "Support", "Daughters of the Abyss", "Seeker’s Instincts", "Corner the Quarry"],
			["scouts-7", "support", "daughters-of-the-abyss", "seekers-instincts", "corner-the-quarry"], [],
			{}, {}, {}, {"ranged": {"master-crafted-boltgun": {"id": "master-crafted-boltgun", "profiles": {"standard": _weapon("Master-crafted Boltgun", 24.0, 2, 2, 5, -1, 2, {"anti-psyker": 4, "assault": true, "rapid-fire": 1})}}, "master-crafted-flamer": {"id": "master-crafted-flamer", "profiles": {"standard": _weapon("Master-crafted Flamer", 12.0, 4, 0, 4, -1, 1, {"anti-psyker": 4, "assault": true, "blast": 2, "torrent": true})}}}, "melee": {"gun-stock": {"id": "gun-stock", "profiles": {"standard": _weapon("Gun Stock", 0.0, 3, 2, 3, 0, 1, {})}}}}, {})
		rec.source_is_support = true
		rec.source_bodyguard_datasheet_ids = ["000004252", "000004256", "000004258"]
		rec.source_option_descriptions = ["This model’s Executioner Greatblade can be replaced with one of the following: - 1 Master-crafted Boltgun and 1 Gun Stock - 1 Master-crafted Flamer and 1 Gun Stock"]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008344", "name": "Scouts", "model_role": "", "type": "Core", "parameter": "7\""},
			{"source_line": 2, "ability_id": "000010857", "name": "Support", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 3, "ability_id": "000011230", "name": "Daughters of the Abyss", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Seeker’s Instincts", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Corner the Quarry", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "anathema-psykana-rhino":
		var rec := _record("anathema-psykana-rhino", "Anathema Psykana Rhino", "000002524", "Anathema-Psykana-Rhino", {1: 70}, 1, 120.0,
			{"movement_inches": 12, "toughness": 9, "save_target": 3, "wounds": 10, "leadership_target": 6, "objective_control": 2, "invulnerable_target": 0},
			["ANATHEMA PSYKANA", "ADEPTUS CUSTODES", "FRAME", "DEDICATED TRANSPORT", "VEHICLE", "TRANSPORT", "SMOKE", "IMPERIUM"],
			[{"id": "storm-bolter", "profiles": {"standard": _weapon("Storm Bolter", 24.0, 2, 3, 5, -1, 1, {"rapid-fire": 2})}}],
			[{"id": "armoured-tracks", "profiles": {"standard": _weapon("Armoured Tracks", 0.0, 3, 4, 6, 0, 1, {})}}],
			["Deadly Demise D3", "Firing Deck 2", "Daughters of the Abyss", "Assault Vehicle", "One Shot"],
			["deadly-demise-d3", "firing-deck", "daughters-of-the-abyss", "assault-vehicle", "one-shot"], [],
			{}, {}, {1: 80}, {"ranged": {"hunter-killer-missile": {"id": "hunter-killer-missile", "profiles": {"standard": _weapon("Hunter-killer Missile", 48.0, 1, 2, 14, -3, "D3+3", {"one-shot": true})}}}}, {"capacity": 12, "firing_deck": 2, "required": ["ANATHEMA PSYKANA", "INFANTRY"], "abilities": [{"name": "Firing Deck", "parameter": "2"}, {"name": "Assault Vehicle"}], "source_text": "This model has a transport capacity of 12 Anathema Psykana Infantry models."})
		rec.base_size_source = "Use model"
		rec.base_size_source_note = "Use model (120 mm circular proxy)"
		rec.base_geometry = "circular vehicle proxy"
		rec.geometry_scope = "Game proxy only; this vehicle's exact source footprint is outside the local geometry model."
		rec.source_option_descriptions = ["This model can be equipped with 1 Hunter-killer Missile."]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D3"},
			{"source_line": 2, "ability_id": "000008334", "name": "Firing Deck", "model_role": "", "type": "Core", "parameter": "2"},
			{"source_line": 3, "ability_id": "000011230", "name": "Daughters of the Abyss", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Assault Vehicle", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "One Shot", "model_role": "", "type": "Wargear profile", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "custodian-guard-sodality":
		var rec := _record("custodian-guard-sodality", "Custodian Guard Sodality", "000004251", "Custodian-Guard-Sodality", {3: 240}, 3, 40.0,
			{"movement_inches": 8, "toughness": 7, "save_target": 2, "wounds": 5, "leadership_target": 5, "objective_control": 3, "invulnerable_target": 4},
			["ADEPTUS CUSTODES", "INFANTRY", "BATTLELINE", "IMPERIUM", "TRUSTED SENTINEL"],
			[{"id": "guardian-spear", "profiles": {"standard": _weapon("Guardian Spear", 24.0, 2, 2, 5, -1, 2, {"assault": true, "rapid-fire": 2})}}],
			[{"id": "guardian-spear", "profiles": {"standard": _weapon("Guardian Spear", 0.0, 6, 2, 8, -2, 2, {})}}],
			["Deep Strike", "Aegis of the Emperor", "Martial Ka’tah", "Impenetrable Defence", "Vexilla"],
			["deep-strike", "aegis-of-the-emperor", "martial-katah", "impenetrable-defence", "vexilla"], [],
			{}, {}, {3: 270}, {}, {})
		rec.model_roles = ["3 Custodian Guard"]
		rec.source_option_descriptions = ["1 model can be equipped with 1 Vexilla."]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000011234", "name": "Aegis of the Emperor", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "000008391", "name": "Martial Ka’tah", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Impenetrable Defence", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Vexilla", "model_role": "", "type": "Wargear", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "prosecutor-squad":
		var rec := _record("prosecutor-squad", "Prosecutor Squad", "000004252", "Prosecutor-Squad", {4: 45, 5: 50, 9: 80, 10: 90}, 4, 32.0,
			{"movement_inches": 7, "toughness": 3, "save_target": 3, "wounds": 1, "leadership_target": 6, "objective_control": 2, "invulnerable_target": 0},
			["ANATHEMA PSYKANA", "ADEPTUS CUSTODES", "INFANTRY", "IMPERIUM"],
			[{"id": "boltgun", "profiles": {"standard": _weapon("Boltgun", 24.0, 1, 3, 5, -1, 1, {"anti-psyker": 4, "assault": true, "rapid-fire": 1})}}],
			[{"id": "gun-stock", "profiles": {"standard": _weapon("Gun Stock", 0.0, 2, 3, 3, 0, 1, {})}}],
			["Daughters of the Abyss", "Purity of Execution"],
			["daughters-of-the-abyss", "purity-of-execution"], [])
		rec.model_roles = ["4-10 Prosecutors"]
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000011230", "name": "Daughters of the Abyss", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 2, "ability_id": "", "name": "Purity of Execution", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "venatari-with-verutum-lances":
		var rec := _record("venatari-with-verutum-lances", "Venatari with Verutum Lances", "000004253", "Venatari-with-Verutum-Lances", {3: 270}, 3, 40.0,
			{"movement_inches": 12, "toughness": 7, "save_target": 2, "wounds": 5, "leadership_target": 5, "objective_control": 2, "invulnerable_target": 4},
			["ADEPTUS CUSTODES", "EXPLOSIVES", "FLY", "IMPERIUM", "JUMP PACK", "INFANTRY"],
			[{"id": "verutum-lance", "profiles": {"standard": _weapon("Verutum Lance", 18.0, 1, 2, 10, -2, 3, {"assault": true})}}],
			[{"id": "verutum-lance", "profiles": {"standard": _weapon("Verutum Lance", 0.0, 5, 2, 7, -2, 2, {"lance": true, "precision": true})}}],
			["Deep Strike", "Aegis of the Emperor", "Martial Ka’tah", "Take Wing", "Neutronium Cascade Mine (Once per battle, per unit)", "Swift Ruin (Once per phase, per army)"],
			["deep-strike", "aegis-of-the-emperor", "martial-katah", "take-wing", "neutronium-cascade-mine", "swift-ruin"], [],
			{}, {3: 300}, {}, {}, {})
		rec.model_roles = ["3 Venatari"]
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000011234", "name": "Aegis of the Emperor", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "000008391", "name": "Martial Ka’tah", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Take Wing", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Neutronium Cascade Mine (Once per battle, per unit)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 6, "ability_id": "", "name": "Swift Ruin (Once per phase, per army)", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "aquilon-terminators-with-solarite-power-gauntlets":
		var rec := _record("aquilon-terminators-with-solarite-power-gauntlets", "Aquilon Terminators with Solarite Power Gauntlets", "000004254", "Aquilon-Terminators-with-Solarite-Power-Gauntlets", {3: 285}, 3, 50.0,
			{"movement_inches": 7, "toughness": 8, "save_target": 2, "wounds": 6, "leadership_target": 5, "objective_control": 2, "invulnerable_target": 4},
			["ADEPTUS CUSTODES", "INFANTRY", "IMPERIUM", "TERMINATOR"],
			[{"id": "adrathic-combi-destructor", "profiles": {"standard": _weapon("Adrathic Combi-destructor", 12.0, 2, 2, 5, -2, 3, {})}}],
			[{"id": "solarite-power-gauntlet", "profiles": {"standard": _weapon("Solarite Power Gauntlet", 0.0, 5, 2, 10, -2, 3, {})}}],
			["Deep Strike", "Aegis of the Emperor", "Martial Ka’tah", "Dread Foe"],
			["deep-strike", "aegis-of-the-emperor", "martial-katah", "dread-foe"], [],
			{}, {3: 315}, {}, {}, {})
		rec.model_roles = ["3 Aquilon Terminators"]
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000011234", "name": "Aegis of the Emperor", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "000008391", "name": "Martial Ka’tah", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Dread Foe", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "sentinel-guard-sodality":
		var rec := _record("sentinel-guard-sodality", "Sentinel Guard Sodality", "000004255", "Sentinel-Guard-Sodality", {3: 240}, 3, 40.0,
			{"movement_inches": 8, "toughness": 7, "save_target": 2, "wounds": 5, "leadership_target": 5, "objective_control": 3, "invulnerable_target": 4},
			["ADEPTUS CUSTODES", "INFANTRY", "BATTLELINE", "IMPERIUM", "TRUSTED SENTINEL"],
			[{"id": "sentinel-blade", "profiles": {"standard": _weapon("Sentinel Blade", 12.0, 4, 2, 5, -1, 2, {"assault": true, "close-quarters": true})}}],
			[{"id": "sentinel-blade", "profiles": {"standard": _weapon("Sentinel Blade", 0.0, 5, 2, 6, -2, 2, {})}}],
			["Deep Strike", "Aegis of the Emperor", "Martial Ka’tah", "Stand Vigil", "Praesidium Shield", "Vexilla"],
			["deep-strike", "aegis-of-the-emperor", "martial-katah", "stand-vigil", "praesidium-shield", "vexilla"], [],
			{}, {}, {3: 270}, {}, {})
		rec.model_roles = ["3 Sentinel Guard"]
		rec.source_option_descriptions = ["1 model can be equipped with 1 Vexilla."]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000011234", "name": "Aegis of the Emperor", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "000008391", "name": "Martial Ka’tah", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Stand Vigil", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Praesidium Shield", "model_role": "", "type": "Wargear", "parameter": ""},
			{"source_line": 6, "ability_id": "", "name": "Vexilla", "model_role": "", "type": "Wargear", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "witchseeker-squad":
		var rec := _record("witchseeker-squad", "Witchseeker Squad", "000004256", "Witchseeker-Squad", {4: 55, 5: 60, 9: 100, 10: 110}, 4, 32.0,
			{"movement_inches": 7, "toughness": 3, "save_target": 3, "wounds": 1, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 0},
			["ANATHEMA PSYKANA", "ADEPTUS CUSTODES", "INFANTRY", "IMPERIUM"],
			[{"id": "flamer", "profiles": {"standard": _weapon("Flamer", 12.0, 3, 0, 4, -1, 1, {"anti-psyker": 4, "assault": true, "blast": 1, "torrent": true})}}],
			[{"id": "gun-stock", "profiles": {"standard": _weapon("Gun Stock", 0.0, 2, 3, 3, 0, 1, {})}}],
			["Scouts 7\"", "Daughters of the Abyss", "Sanctified Flames"],
			["scouts-7", "daughters-of-the-abyss", "sanctified-flames"], [])
		rec.model_roles = ["4-10 Witchseekers"]
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008344", "name": "Scouts", "model_role": "", "type": "Core", "parameter": "7\""},
			{"source_line": 2, "ability_id": "000011230", "name": "Daughters of the Abyss", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "", "name": "Sanctified Flames", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "gyrfalcon-jetbike-sodality":
		var rec := _record("gyrfalcon-jetbike-sodality", "Gyrfalcon Jetbike Sodality", "000004257", "Gyrfalcon-Jetbike-Sodality", {2: 260}, 2, 75.0,
			{"movement_inches": 12, "toughness": 8, "save_target": 2, "wounds": 9, "leadership_target": 5, "objective_control": 2, "invulnerable_target": 4},
			["ADEPTUS CUSTODES", "IMPERIUM", "MOUNTED", "FLY"],
			[{"id": "lastrum-bolt-cannon", "profiles": {"standard": _weapon("Lastrum Bolt Cannon", 36.0, 3, 2, 6, -2, 2, {"sustained-hits": 1})}}],
			[{"id": "solarite-power-lance", "profiles": {"standard": _weapon("Solarite Power Lance", 0.0, 5, 2, 8, -2, 3, {"lance": true})}}],
			["Deep Strike", "Aegis of the Emperor", "Martial Ka’tah", "Death Blow"],
			["deep-strike", "aegis-of-the-emperor", "martial-katah", "death-blow"], [],
			{2: 280}, {}, {}, {"ranged": {"adrathic-devastator": {"id": "adrathic-devastator", "profiles": {"standard": _weapon("Adrathic Devastator", 18.0, 3, 2, 8, -2, 3, {})}}, "arachnus-volley-cannon": {"id": "arachnus-volley-cannon", "profiles": {"standard": _weapon("Arachnus Volley Cannon", 24.0, 8, 2, 5, -1, 1, {"devastating-wounds": true, "sustained-hits": 1})}}, "twin-corvae-las-pulser": {"id": "twin-corvae-las-pulser", "profiles": {"standard": _weapon("Twin Corvae Las-pulser", 18.0, 1, 2, 10, -3, "D3+2", {"twin-linked": true})}}}}, {})
		rec.model_roles = ["2 Gyrfalcon Jetbikers"]
		rec.base_size_source_note = "75 x 42mm (75 mm circular proxy)"
		rec.source_option_descriptions = ["All models in this unit can each have their Lastrum Bolt Cannon replaced with one of the following: - 1 Adrathic Devastator - 1 Arachnus Volley Cannon - 1 Twin Corvae Las-pulser"]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000011234", "name": "Aegis of the Emperor", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "000008391", "name": "Martial Ka’tah", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Death Blow", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "vigilator-squad":
		var rec := _record("vigilator-squad", "Vigilator Squad", "000004258", "Vigilator-Squad", {4: 50, 5: 55, 9: 90, 10: 100}, 4, 32.0,
			{"movement_inches": 7, "toughness": 3, "save_target": 3, "wounds": 1, "leadership_target": 6, "objective_control": 1, "invulnerable_target": 0},
			["ANATHEMA PSYKANA", "ADEPTUS CUSTODES", "INFANTRY", "IMPERIUM"],
			[],
			[{"id": "executioner-greatblade", "profiles": {"standard": _weapon("Executioner Greatblade", 0.0, 3, 3, 5, -2, 2, {"anti-psyker": 5, "devastating-wounds-psyker": true})}}],
			["Daughters of the Abyss", "Deft Parry"],
			["daughters-of-the-abyss", "deft-parry"], [])
		rec.model_roles = ["4-10 Vigilators"]
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000011230", "name": "Daughters of the Abyss", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 2, "ability_id": "", "name": "Deft Parry", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "aquilon-terminators-with-solarite-power-talons":
		var rec := _record("aquilon-terminators-with-solarite-power-talons", "Aquilon Terminators with Solarite Power Talons", "000004259", "Aquilon-Terminators-with-Solarite-Power-Talons", {3: 275}, 3, 50.0,
			{"movement_inches": 7, "toughness": 8, "save_target": 2, "wounds": 6, "leadership_target": 5, "objective_control": 2, "invulnerable_target": 4},
			["ADEPTUS CUSTODES", "INFANTRY", "IMPERIUM", "TERMINATOR"],
			[{"id": "lastrum-storm-bolter", "profiles": {"standard": _weapon("Lastrum Storm Bolter", 24.0, 3, 2, 5, -1, 1, {"rapid-fire": 3})}}],
			[{"id": "solarite-power-talon", "profiles": {"standard": _weapon("Solarite Power Talon", 0.0, 6, 2, 6, -2, 1, {"sustained-hits": 2})}}],
			["Deep Strike", "Aegis of the Emperor", "Martial Ka’tah", "Reap a Terrible Tally"],
			["deep-strike", "aegis-of-the-emperor", "martial-katah", "reap-a-terrible-tally"], [],
			{}, {3: 305}, {}, {"ranged": {"infernus-firepike": {"id": "infernus-firepike", "profiles": {"standard": _weapon("Infernus Firepike", 12.0, 3, 0, 5, -1, 1, {"blast": 2, "torrent": true})}}}}, {})
		rec.model_roles = ["3 Aquilon Terminators"]
		rec.source_option_descriptions = ["All models in this unit can each have their Lastrum Storm Bolter replaced with 1 Infernus Firepike."]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000011234", "name": "Aegis of the Emperor", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "000008391", "name": "Martial Ka’tah", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Reap a Terrible Tally", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "caladius-annihilator-grav-tank":
		var rec := _record("caladius-annihilator-grav-tank", "Caladius Annihilator Grav-Tank", "000004261", "Caladius-Annihilator-Grav-Tank", {1: 250}, 1, 150.0,
			{"movement_inches": 10, "toughness": 11, "save_target": 2, "wounds": 14, "leadership_target": 5, "objective_control": 4, "invulnerable_target": 5},
			["ADEPTUS CUSTODES", "VEHICLE", "CALADIUS", "FLY", "FRAME", "GRAV-ASSAULT", "IMPERIUM"],
			[{"id": "arachnus-blaze-carronade", "profiles": {"standard": _weapon("Arachnus Blaze Carronade", 48.0, 4, 2, 12, -3, "D6+2", {"lethal-hits-monster-vehicle": true})}}, {"id": "twin-lastrum-bolt-cannon", "profiles": {"standard": _weapon("Twin Lastrum Bolt Cannon", 36.0, 3, 2, 6, -2, 2, {"sustained-hits": 1, "twin-linked": true})}}],
			[{"id": "armoured-hull", "profiles": {"standard": _weapon("Armoured Hull", 0.0, 4, 4, 6, 0, 1, {})}}],
			["Damaged: 5", "Deadly Demise D3", "Deep Strike", "Aegis of the Emperor", "Advanced Firepower"],
			["damaged-5", "deadly-demise-d3", "deep-strike", "aegis-of-the-emperor", "advanced-firepower"], [],
			{}, {1: 280}, {}, {"ranged": {"twin-neutronium-cascade-projectors": {"id": "twin-neutronium-cascade-projectors", "profiles": {"standard": _weapon("Twin Neutronium Cascade Projectors", 12.0, 3, 0, 7, -2, 1, {"blast": 1, "torrent": true, "twin-linked": true})}}}}, {})
		rec.base_size_source_note = "150 x 95mm (150 mm circular proxy)"
		rec.source_option_descriptions = ["This model’s Twin Lastrum Bolt Cannon can be replaced with 1 Twin Neutronium Cascade Projectors."]
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000011125", "name": "Damaged", "model_role": "", "type": "Core", "parameter": "5"},
			{"source_line": 2, "ability_id": "000008339", "name": "Deadly Demise", "model_role": "", "type": "Core", "parameter": "D3"},
			{"source_line": 3, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 4, "ability_id": "000011234", "name": "Aegis of the Emperor", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Advanced Firepower", "model_role": "", "type": "Datasheet", "parameter": ""},
		]
		rec.pending_source_checks = []
		rec.source_profile_readiness = "source_bounded_local_scope_passed_2026_11_30"
		return rec

	if source == "venatari-with-kinetic-destroyers":
		var rec := _record("venatari-with-kinetic-destroyers", "Venatari with Kinetic Destroyers", "000004262", "Venatari-with-Kinetic-Destroyers", {3: 255}, 3, 40.0,
			{"movement_inches": 12, "toughness": 7, "save_target": 2, "wounds": 5, "leadership_target": 5, "objective_control": 2, "invulnerable_target": 4},
			["ADEPTUS CUSTODES", "INFANTRY", "EXPLOSIVES", "FLY", "IMPERIUM", "JUMP PACK"],
			[{"id": "kinetic-destroyer", "profiles": {"standard": _weapon("Kinetic Destroyer", 18.0, 4, 2, 6, -2, 1, {"assault": true, "close-quarters": true, "sustained-hits": 1})}}],
			[{"id": "tarsus-buckler", "profiles": {"standard": _weapon("Tarsus Buckler", 0.0, 5, 2, 6, -2, 1, {"sustained-hits": 1})}}],
			["Deep Strike", "Aegis of the Emperor", "Martial Ka’tah", "Take Wing", "Neutronium Cascade Mine (Once per battle, per unit)", "Strike from the Skies"],
			["deep-strike", "aegis-of-the-emperor", "martial-katah", "take-wing", "neutronium-cascade-mine", "strike-from-the-skies"], [],
			{}, {3: 280}, {}, {}, {})
		rec.model_roles = ["3 Venatari"]
		rec.source_option_descriptions = []
		rec.source_ability_bindings = [
			{"source_line": 1, "ability_id": "000008343", "name": "Deep Strike", "model_role": "", "type": "Core", "parameter": ""},
			{"source_line": 2, "ability_id": "000011234", "name": "Aegis of the Emperor", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 3, "ability_id": "000008391", "name": "Martial Ka’tah", "model_role": "", "type": "Faction", "parameter": ""},
			{"source_line": 4, "ability_id": "", "name": "Take Wing", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 5, "ability_id": "", "name": "Neutronium Cascade Mine (Once per battle, per unit)", "model_role": "", "type": "Datasheet", "parameter": ""},
			{"source_line": 6, "ability_id": "", "name": "Strike from the Skies", "model_role": "", "type": "Datasheet", "parameter": ""},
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
		"source_url": "https://wahapedia.ru/wh40k11ed/factions/adeptus-custodes/" + slug,
		"points_by_models": costs.duplicate(true), "construction_model_sizes": costs.keys(),
		"models": default_models, "base_size_source_mm": base_size_mm, "base_radius_inches": float(base_size_mm) / 50.8,
		"stats": stats.duplicate(true), "keywords": keywords.duplicate(), "ranged": ranged.duplicate(true), "melee": melee.duplicate(true),
		"source_ability_names": ability_names.duplicate(), "supported_rule_ids": supported_rules.duplicate(),
		"unsupported_abilities": unsupported_abilities.duplicate(), "source_scope": "Adeptus Custodes App"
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
