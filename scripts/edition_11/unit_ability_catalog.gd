extends RefCounted
const ReferenceData = preload("res://scripts/edition_11/reference_data.gd")
## Read-only identity, eligibility and granted-ability queries shared by rules modules.
const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const Detection = preload("res://scripts/edition_11/detection_rules.gd")
const LeaderCatalog = preload("res://scripts/edition_11/leader_catalog.gd")
const ID := Detection.ABILITY_IMPLEMENTATION_ID
## RULES lives in data/edition_11/unit_ability_rules.json (M1-C).
## Re-export with tools/export_reference_data.gd after editing the catalog, then run
## tests/test_reference_data_schema.py.
const CATALOG_ID := "unit-ability-catalog-11e"
const RULES_PATH := "res://data/edition_11/unit_ability_rules.json"
static var RULES: Dictionary = _load_rules()


static func _load_rules() -> Dictionary:
	var file := FileAccess.open(RULES_PATH, FileAccess.READ)
	if file == null:
		return {}
	var document: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not document is Dictionary:
		return {}
	if str(document.get("reference_id", "")) != CATALOG_ID:
		return {}
	var table: Variant = document.get("rules", {})
	if not table is Dictionary:
		return {}
	return ReferenceData.normalize(table)

static func identity(unit: Dictionary) -> String:
	return str(unit.get("definition_id", "")).get_slice(":", 3)

static func cannot_receive_enhancements(identity_or_id: String) -> bool:
	var identity := identity_or_id.get_slice(":", 3) if identity_or_id.count(":") >= 3 else identity_or_id
	return "ctan-shard" in RULES.get(identity, [])

static func enabled(state: Dictionary) -> bool:
	return state.get("unit_abilities", {}).get("implementation", "") == ID

static func sources(state: Dictionary, squad: int, name: String) -> Array[int]:
	var result: Array[int] = []
	if not enabled(state): return result
	# Outflank is checked while selecting positions for a unit that is still in reserves.
	# Keep its living datasheet source available off the battlefield until ingress resolves.
	if name == "outflank":
		for model: int in state.get("units", {}):
			var unit: Dictionary = state.units[model]
			if int(unit.get("squad", -1)) != squad or int(unit.get("wounds", 0)) <= 0: continue
			if name in RULES.get(identity(unit), []): result.append(model)
		return result
	for model: int in Geometry.alive(state, squad):
		var unit_identity := identity(state.units[model])
		if unit_identity == "chaplain-grimaldus" and str(state.units[model].get("chaplain_grimaldus_role", "")) != "chaplain": continue
		if unit_identity == "cato-sicarius" and LeaderCatalog.army_has_calgar(state, int(state.units[model].owner)):
			if name == "leader": continue
			if name == "support": result.append(model); continue
		if name == "deep-strike" and int(state.get("unit_abilities", {}).get("thunderhawk_targets", {}).get(state.squads[squad].owner, -1)) == squad:
			result.append(model)
			continue
		if name == "deep-strike" and _unit_has_votann_teleport_crest(state, squad):
			result.append(model)
			continue
		if name == "deep-strike" and unit_identity == "reiver-squad" and not state.squads[squad].get("reiver_grav_chutes", false): continue
		if name == "grav-chutes" and unit_identity == "reiver-squad" and not state.squads[squad].get("reiver_grav_chutes", false): continue
		if name == "grapnel-launchers" and unit_identity == "reiver-squad" and not state.squads[squad].get("reiver_grapnel_launchers", false): continue
		if name == "helix-gauntlet" and not state.units[model].get("helix_gauntlet", false): continue
		if name == "watcher-in-the-dark" and unit_identity == "deathwing-knights" and not bool(state.squads.get(squad, {}).get("deathwing_knights_watcher_equipped", false)): continue
		if name == "watcher-in-the-dark" and unit_identity == "deathwing-terminator-squad" and not bool(state.squads.get(squad, {}).get("deathwing_terminator_watcher_equipped", false)): continue
		if unit_identity == "ravenwing-command-squad":
			var command_role := str(state.units[model].get("ravenwing_command_role", ""))
			var required_role: String = str({"ravenwing-astartes-banner": "Ravenwing Ancient", "ravenwing-honour-or-death": "Ravenwing Champion", "narthecium": "Ravenwing Apothecary"}.get(name, ""))
			if not required_role.is_empty() and command_role != required_role: continue
		if name == "relic-shield" and not state.units[model].get("relic_shield", false): continue
		if name == "stealth" and unit_identity == "tomb-blades" and not ("shadowloom" in state.units[model].get("wargear", [])): continue
		if name == "combat-shield" and not state.units[model].get("combat_shield", false): continue
		if name == "storm-shield":
			var equipped: bool = unit_identity == "lieutenant" and bool(state.units[model].get("lieutenant_storm_shield", false))
			equipped = equipped or (unit_identity == "terminator-assault-squad" and state.units[model].get("terminator_assault_storm_shield", false))
			equipped = equipped or (unit_identity == "deathwatch-veterans" and state.units[model].get("deathwatch_veteran_storm_shield", false))
			equipped = equipped or (unit_identity == "deathwatch-terminator-squad" and state.units[model].get("deathwatch_terminator_storm_shield", false))
			equipped = equipped or (unit_identity == "decimus-kill-team" and state.units[model].get("decimus_storm_shield", false))
			equipped = equipped or (unit_identity == "wolf-guard-terminators" and state.units[model].get("wolf_guard_terminator_storm_shield", false))
			equipped = equipped or (unit_identity == "thunderwolf-cavalry" and state.units[model].get("thunderwolf_cavalry_storm_shield", false))
			equipped = equipped or (unit_identity == "wolf-guard-headtakers" and state.units[model].get("wolf_guard_headtaker_storm_shield", false))
			equipped = equipped or (unit_identity == "vanguard-veteran-squad" and state.units[model].get("vanguard_veteran_squad_loadout", "bolt-pistol") == "storm-shield")
			if not equipped: continue
		if name == "death-totem" and unit_identity in ["wulfen", "wulfen-with-storm-shields"] and not bool(state.units[model].get("wulfen_death_totem", false)): continue
		if unit_identity == "canoptek-macrocytes" and name == "accelerator-mandible" and str(state.units[model].get("canoptek_macrocytes_loadout", "gauss-scalpel")) != "accelerator-mandible": continue
		if unit_identity == "canoptek-macrocytes" and name == "nanoscarab-projector" and str(state.units[model].get("canoptek_macrocytes_loadout", "gauss-scalpel")) != "atomiser-beam-projector": continue
		if unit_identity == "canoptek-spyders" and name == "fabricator-claw-array" and not bool(state.units[model].get("canoptek_spyders_fabricator_claw_array", false)): continue
		if unit_identity == "canoptek-spyders" and name == "gloom-prism" and not bool(state.units[model].get("canoptek_spyders_gloom_prism", false)): continue
		if name == "resurrection-orb" and unit_identity == "overlord":
			if "resurrection-orb" not in state.units[model].get("wargear", []): continue
			if state.units[model].get("ranged_weapons", []).any(func(w: Variant) -> bool: return w is Dictionary and (str(w.get("id", "")) == "tachyon-arrow" or str(w.get("profiles", {}).get("standard", {}).get("name", "")).to_lower() == "tachyon arrow")): continue
		if name == "resurrection-orb" and unit_identity == "lokhust-lord":
			if "resurrection-orb" not in state.units[model].get("wargear", []) and str(state.units[model].get("lokhust_lord_wargear", "none")) != "resurrection-orb": continue
		if name == "resurrection-orb" and unit_identity == "catacomb-command-barge":
			if "resurrection-orb" not in state.units[model].get("wargear", []) and str(state.units[model].get("ccb_wargear", "none")) != "resurrection-orb": continue
		if name == "nanoscarab-amulet" and unit_identity == "lokhust-lord":
			if "nanoscarab-amulet" not in state.units[model].get("wargear", []) and str(state.units[model].get("lokhust_lord_wargear", "none")) != "nanoscarab-amulet": continue
		if name == "dispersion-shield" and unit_identity == "lychguard" and not bool(state.units[model].get("lychguard_dispersion_shield", false)): continue
		if name == "scouts-8" and unit_identity == "geomancer":
			var has_macrocytes := false
			for member_id: int in state.get("units", {}):
				if int(state.units[member_id].get("squad", -1)) == squad and identity(state.units[member_id]) == "canoptek-macrocytes":
					has_macrocytes = true
					break
			if not has_macrocytes: continue
		if name in RULES.get(identity(state.units[model]), []): result.append(model)
	return result

static func _unit_has_votann_teleport_crest(state: Dictionary, squad: int) -> bool:
	for model: int in Geometry.alive(state, squad):
		if str(state.units[model].get("votann_crest", "")) == "teleport-crest":
			return true
	return false

static func has(state: Dictionary, squad: int, name: String) -> bool:
	return not sources(state, squad, name).is_empty()

static func doctrine(state: Dictionary, squad: int) -> String:
	if not enabled(state): return ""
	var record: Dictionary = state.unit_abilities.doctrines.get(squad, {})
	return str(record.get("doctrine", ""))

static func additional_doctrines(state: Dictionary, squad: int) -> Array[String]:
	var result: Array[String] = []
	if not enabled(state): return result
	if has(state, squad, "warden-of-the-imperium-nihilus"):
		result.append_array(["assault", "tactical"])
	if has(state, squad, "guile-of-the-wolf"):
		result.append_array(["assault", "devastator", "tactical"])
	for doctrine: String in state.unit_abilities.get("additional_doctrines", {}).get(squad, []):
		if doctrine not in result: result.append(doctrine)
	return result
