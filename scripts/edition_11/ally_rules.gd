extends RefCounted
## Authoritative 11th-edition allied-detachment rules and pluggable M3 contract stubs.
## Leaf module with zero preloads so it never introduces preload cycles.
## Freeblades (000008461), Dreadblades (000008514), Assigned Agents (000008452),
## and Daemonic Pact (000008434) verified from local Wahapedia 11e Abilities.csv (20261021T130623Z).

const CHAPTERS := [
	"Black Templars", "Blood Angels", "Dark Angels", "Deathwatch",
	"Imperial Fists", "Iron Hands", "Raven Guard", "Salamanders",
	"Space Wolves", "Ultramarines", "White Scars",
]

const IMPERIUM_FACTIONS := [
	"Space Marines", "Imperial Knights", "Grey Knights", "Adeptus Custodes",
	"Imperial Agents", "Adepta Sororitas", "Adeptus Mechanicus", "Astra Militarum",
	"Black Templars", "Blood Angels", "Dark Angels", "Deathwatch",
	"Imperial Fists", "Iron Hands", "Raven Guard", "Salamanders",
	"Space Wolves", "Ultramarines", "White Scars",
]

const CHAOS_FACTIONS := [
	"Chaos Knights", "Emperor's Children", "Chaos Daemons",
	"Chaos Space Marines", "World Eaters", "Thousand Sons", "Death Guard",
]

const FACTION_ALIASES := {
	"Agents of the Imperium": "Imperial Agents",
	"Legiones Daemonica": "Chaos Daemons",
}

const FOLDER_TO_FACTION := {
	"adeptus-astartes": "Space Marines",
	"necrons": "Necrons",
	"orks": "Orks",
	"chaos-knights": "Chaos Knights",
	"imperial-knights": "Imperial Knights",
	"leagues-of-votann": "Leagues of Votann",
	"drukhari": "Drukhari",
	"emperors-children": "Emperor's Children",
	"genestealer-cults": "Genestealer Cults",
	"grey-knights": "Grey Knights",
	"adeptus-custodes": "Adeptus Custodes",
	"adepta-sororitas": "Adepta Sororitas",
	"adeptus-mechanicus": "Adeptus Mechanicus",
	"imperial-agents": "Imperial Agents",
	"agents-of-the-imperium": "Imperial Agents",
	"astra-militarum": "Astra Militarum",
	"chaos-daemons": "Chaos Daemons",
	"world-eaters": "World Eaters",
	"thousand-sons": "Thousand Sons",
	"death-guard": "Death Guard",
	"tau-empire": "T'au Empire",
	"tyranids": "Tyranids",
	"chaos-space-marines": "Chaos Space Marines",
	"aeldari": "Aeldari",
}

const ALLY_CONTRACTS := {
	"Imperial Knights": {
		"rule_name": "Freeblades",
		"source_id": "000008461",
		"source_snapshot": "20261021T130623Z",
		"catalog_admitted": true,
		"required_super_faction": "IMPERIUM",
		"required_primary_faction": "",
		"max_titanic_models": 1,
		"max_escort_models": 3,
		"escort_keyword": "ARMIGER",
		"escort_label": "ARMIGER",
		"allow_warlord": false,
		"allow_enhancements": false,
		"excluded_army_rule": "Code Chivalric",
		"description": "IMPERIUM armies may include either 1 TITANIC Imperial Knights model or up to 3 ARMIGER models. Allied Freeblades cannot be your Warlord, cannot be given Enhancements, and do not gain Code Chivalric.",
	},
	"Chaos Knights": {
		"rule_name": "Dreadblades",
		"source_id": "000008514",
		"source_snapshot": "20261021T130623Z",
		"catalog_admitted": true,
		"required_super_faction": "CHAOS",
		"required_primary_faction": "",
		"max_titanic_models": 1,
		"max_escort_models": 3,
		"escort_keyword": "WAR DOG",
		"escort_label": "WAR DOG",
		"allow_warlord": false,
		"allow_enhancements": false,
		"excluded_army_rule": "Harbingers of Dread",
		"description": "CHAOS armies may include either 1 TITANIC Chaos Knights model or up to 3 WAR DOG models. Allied Dreadblades cannot be your Warlord, cannot be given Enhancements, and do not gain Harbingers of Dread.",
	},
	"Imperial Agents": {
		"rule_name": "Assigned Agents",
		"source_id": "000008452",
		"source_snapshot": "20261031T053336Z",
		"catalog_admitted": true,
		"contract_type": "assigned_agents",
		"required_super_faction": "IMPERIUM",
		"required_primary_faction": "",
		"allow_warlord": false,
		"allow_enhancements": false,
		"excluded_army_rule": "At all Costs",
		"limits_by_category": {
			"training": {"retinue": 1, "character": 1, "requisitioned": 1},
			"incursion": {"retinue": 1, "character": 1, "requisitioned": 1},
			"strike_force": {"retinue": 2, "character": 2, "requisitioned": 1},
			"onslaught": {"retinue": 3, "character": 3, "requisitioned": 2},
		},
		"description": "If every model in your army has the IMPERIUM keyword, you may include Assigned Agents up to Battle Size limits (Incursion 1/1/1, Strike Force 2/2/1, Onslaught 3/3/2 Retinue/Character/Requisitioned units) plus Dedicated Transports.",
	},
	"Astra Militarum": {
		"rule_name": "Brood Brothers Auxilia",
		"source_id": "brood-brothers-auxilia",
		"source_snapshot": "20261031T053336Z",
		"catalog_admitted": true,
		"contract_type": "points_cap",
		"required_super_faction": "",
		"required_primary_faction": "Genestealer Cults",
		"allow_warlord": false,
		"allow_enhancements": false,
		"excluded_army_rule": "Voice of Command",
		"points_cap_by_category": {"training": 250, "incursion": 250, "strike_force": 500, "onslaught": 750},
		"description": "Genestealer Cults armies may include Astra Militarum allies up to Battle Size points caps (Incursion 250, Strike Force 500, Onslaught 750); allied units cannot be Warlord, take Enhancements, or gain Voice of Command.",
	},
	"Chaos Daemons": {
		"rule_name": "Daemonic Pact",
		"source_id": "000008434",
		"source_snapshot": "20261031T053336Z",
		"catalog_admitted": true,
		"contract_type": "daemonic_pact",
		"required_super_faction": "CHAOS",
		"required_primary_faction": "",
		"allow_warlord": false,
		"allow_enhancements": false,
		"excluded_army_rule": "The Shadow of Chaos",
		"points_cap_by_category": {"training": 250, "incursion": 250, "strike_force": 500, "onslaught": 750},
		"description": "CHAOS armies may include LEGIONES DAEMONICA allies up to Battle Size points caps (Incursion 250, Strike Force 500, Onslaught 750), non-Battleline <= Battleline per Chaos god, and cannot be Warlord or take Enhancements.",
	},
}

## Detachment-scoped ally pools (Milestone C3). Caps and pools transcribed
## from the verified local Wahapedia 11e slices / capability registry scopes
## (snapshot 20261031T130623Z and 20261031T053336Z slices), with live-page
## provenance where the local slice omits the cross-faction text:
## - iconoclast-fiefdom / questor-forgepact: registry scopes record the
##   live-page resolution (DAMNED allies up to 500 pts; Adeptus Mechanicus
##   allies up to 500 pts).
## - khorne-daemonkin / carnival-of-excess / tallyband-summoners /
##   changehost-of-deceit / shadow-legion: 500/1000/1500 caps by battle size
##   from the faction modules (BLOOD_TITHE_LIMITS, PACT_OF_EXCESS_LIMITS,
##   plague_legions_ally_limit, scintillating_legions_limit,
##   shadow_legion_ally_limit) and registry scopes.
## - final-day: live Wahapedia 11e Genestealer Cults page (App 2.8.1,
##   October 2026) "The Star Children's Blessings": TYRANIDS VANGUARD
##   INVADER units excluding AIRCRAFT/BROODLORD/GENESTEALERS, 500/1000/1500,
##   no TYRANIDS Warlord.
## - devoted-of-ynnead: live Wahapedia 11e Aeldari page (Faction Pack 1.4,
##   October 2026) "Servants of the Whispering God": YNNARI units may be
##   included (no points cap stated); YVRAINE and/or THE YNCARNE must be
##   included and one must be the Warlord.
const DETACHMENT_ALLY_CONTRACTS := {
	"iconoclast-fiefdom": {
		"rule_name": "Wretched Thralls",
		"source_id": "000000989",
		"source_snapshot": "wahapedia_e11_chaos_knights_live_app_v1.2",
		"primary_faction": "Chaos Knights",
		"ally_factions": ["Chaos Space Marines"],
		"required_keywords_any": ["DAMNED"],
		"excluded_keywords": [],
		"contract_type": "points_cap",
		"points_cap_by_category": {"training": 500, "incursion": 500, "strike_force": 500, "onslaught": 500},
		"allow_warlord": false,
		"allow_enhancements": false,
		"description": "Iconoclast Fiefdom Chaos Knights may include DAMNED Chaos Space Marines allies up to 500 pts; they cannot be Warlord or take Enhancements.",
	},
	"questor-forgepact": {
		"rule_name": "Cogbound Alliance",
		"source_id": "000000988",
		"source_snapshot": "wahapedia_e11_imperial_knights_live_app_v1.2",
		"primary_faction": "Imperial Knights",
		"ally_factions": ["Adeptus Mechanicus"],
		"required_keywords_any": ["ADEPTUS MECHANICUS"],
		"excluded_keywords": [],
		"contract_type": "points_cap",
		"points_cap_by_category": {"training": 500, "incursion": 500, "strike_force": 500, "onslaught": 500},
		"allow_warlord": false,
		"allow_enhancements": false,
		"description": "Questor Forgepact Imperial Knights may include Adeptus Mechanicus allies up to 500 pts; they cannot be Warlord or take Enhancements.",
	},
	"khorne-daemonkin": {
		"rule_name": "Blood Legions",
		"source_id": "000001043",
		"source_snapshot": "20261031T053336Z",
		"primary_faction": "World Eaters",
		"ally_factions": ["Chaos Daemons"],
		"required_keywords_any": ["KHORNE"],
		"excluded_keywords": [],
		"contract_type": "points_cap",
		"points_cap_by_category": {"training": 500, "incursion": 500, "strike_force": 1000, "onslaught": 1500},
		"allow_warlord": false,
		"allow_enhancements": false,
		"description": "Khorne Daemonkin World Eaters may include KHORNE-aligned LEGIONES DAEMONICA allies up to battle-size caps (500/1000/1500); no allied Warlord or Enhancements.",
	},
	"carnival-of-excess": {
		"rule_name": "Pact of Excess",
		"source_id": "000001036",
		"source_snapshot": "20261031T053336Z",
		"primary_faction": "Emperor's Children",
		"ally_factions": ["Chaos Daemons"],
		"required_keywords_any": ["SLAANESH"],
		"excluded_keywords": [],
		"contract_type": "points_cap",
		"points_cap_by_category": {"training": 500, "incursion": 500, "strike_force": 1000, "onslaught": 1500},
		"allow_warlord": false,
		"allow_enhancements": false,
		"description": "Carnival of Excess Emperor's Children may include SLAANESH-aligned Legions of Excess allies up to battle-size caps (500/1000/1500); no allied Warlord or Enhancements.",
	},
	"tallyband-summoners": {
		"rule_name": "Plague Legions",
		"source_id": "000001052",
		"source_snapshot": "20261031T053336Z",
		"primary_faction": "Death Guard",
		"ally_factions": ["Chaos Daemons"],
		"required_keywords_any": ["NURGLE"],
		"excluded_keywords": [],
		"contract_type": "points_cap",
		"points_cap_by_category": {"training": 500, "incursion": 500, "strike_force": 1000, "onslaught": 1500},
		"allow_warlord": false,
		"allow_enhancements": false,
		"description": "Tallyband Summoners Death Guard may include NURGLE-aligned Plague Legions allies up to battle-size caps (500/1000/1500); no allied Warlord or Enhancements.",
	},
	"changehost-of-deceit": {
		"rule_name": "Scintillating Legions",
		"source_id": "000001062",
		"source_snapshot": "20261031T053336Z",
		"primary_faction": "Thousand Sons",
		"ally_factions": ["Chaos Daemons"],
		"required_keywords_any": ["TZEENTCH"],
		"excluded_keywords": [],
		"contract_type": "points_cap",
		"points_cap_by_category": {"training": 500, "incursion": 500, "strike_force": 1000, "onslaught": 1500},
		"allow_warlord": false,
		"allow_enhancements": false,
		"description": "Changehost of Deceit Thousand Sons may include TZEENTCH-aligned Scintillating Legions allies up to battle-size caps (500/1000/1500); no allied Warlord or Enhancements.",
	},
	"shadow-legion": {
		"rule_name": "Disciples of Be'lakor",
		"source_id": "000001027",
		"source_snapshot": "20261031T053336Z",
		"primary_faction": "Chaos Daemons",
		"ally_factions": ["Chaos Space Marines"],
		"required_keywords_any": ["HERETIC ASTARTES"],
		"excluded_keywords": [],
		"contract_type": "points_cap",
		"points_cap_by_category": {"training": 500, "incursion": 500, "strike_force": 1000, "onslaught": 1500},
		"allow_warlord": false,
		"allow_enhancements": false,
		"description": "Shadow Legion Chaos Daemons may include HERETIC ASTARTES allies up to battle-size caps (500/1000/1500); no allied Warlord or Enhancements.",
	},
	"final-day": {
		"rule_name": "The Star Children's Blessings",
		"source_id": "000001002",
		"source_snapshot": "wahapedia_e11_genestealer_cults_live_app_2.8.1",
		"primary_faction": "Genestealer Cults",
		"ally_factions": ["Tyranids"],
		"required_keywords_any": ["VANGUARD INVADER"],
		"excluded_keywords": ["AIRCRAFT", "BROODLORD", "GENESTEALERS"],
		"contract_type": "points_cap",
		"points_cap_by_category": {"training": 500, "incursion": 500, "strike_force": 1000, "onslaught": 1500},
		"allow_warlord": false,
		"allow_enhancements": false,
		"description": "Final Day Genestealer Cults may include TYRANIDS VANGUARD INVADER units (excluding AIRCRAFT, BROODLORD and GENESTEALERS) up to battle-size caps (500/1000/1500); no TYRANIDS Warlord.",
	},
	"devoted-of-ynnead": {
		"rule_name": "Servants of the Whispering God",
		"source_id": "000001022",
		"source_snapshot": "wahapedia_e11_aeldari_live_faction_pack_1.4",
		"primary_faction": "Aeldari",
		"ally_factions": ["Drukhari"],
		"required_keywords_any": ["YNNARI"],
		"excluded_keywords": [],
		"must_include_any_slugs": ["yvraine", "the-yncarne"],
		"contract_type": "points_cap",
		"points_cap_by_category": {},
		"allow_warlord": false,
		"allow_enhancements": false,
		"description": "Devoted of Ynnead Aeldari may include YNNARI Drukhari units (no points cap stated); YVRAINE and/or THE YNCARNE must be included (one must be Warlord, enforced by primary-army Warlord checks).",
	},
}

static func contract_for_detachment(detachment_id: String) -> Dictionary:
	return (DETACHMENT_ALLY_CONTRACTS.get(detachment_id.strip_edges().to_lower(), {}) as Dictionary).duplicate(true)


## Finds the detachment-scoped contract governing (primary, ally) pairs when
## any of the selected detachments is its detachment. Returns {} if none.
static func detachment_contract_for(primary_faction: String, ally_faction: String, detachments: Array) -> Dictionary:
	var canonical_primary := _canonical_faction(primary_faction)
	var canonical_ally := _canonical_faction(ally_faction)
	for det_var: Variant in detachments:
		var contract: Dictionary = DETACHMENT_ALLY_CONTRACTS.get(str(det_var).strip_edges().to_lower(), {})
		if contract.is_empty():
			continue
		if _canonical_faction(str(contract.get("primary_faction", ""))) != canonical_primary:
			continue
		var allowed: Array = contract.get("ally_factions", [])
		var matches := false
		for allowed_var: Variant in allowed:
			if _canonical_faction(str(allowed_var)) == canonical_ally:
				matches = true
				break
		if matches:
			return contract.duplicate(true)
	return {}


static func faction_for_definition(definition_id: String, fallback_faction: String = "") -> String:
	var id := definition_id.strip_edges()
	if id.begins_with("40kdc:11e:"):
		var folder := id.get_slice(":", 2)
		if FOLDER_TO_FACTION.has(folder):
			return str(FOLDER_TO_FACTION[folder])
	elif id.begins_with("openhammer:"):
		var encoded_faction := id.get_slice(":", 2)
		if not encoded_faction.is_empty():
			return encoded_faction.uri_decode()
	return fallback_faction

static func _canonical_faction(faction: String) -> String:
	var trimmed := faction.strip_edges()
	return str(FACTION_ALIASES.get(trimmed, trimmed))

static func contract_for(ally_faction: String) -> Dictionary:
	return ALLY_CONTRACTS.get(_canonical_faction(ally_faction), {}).duplicate(true)

static func is_catalog_admitted(ally_faction: String) -> bool:
	return bool(ALLY_CONTRACTS.get(_canonical_faction(ally_faction), {}).get("catalog_admitted", false))

static func primary_has_super_faction(primary_faction: String, required_super: String) -> bool:
	var canonical := _canonical_faction(primary_faction)
	if required_super == "IMPERIUM":
		return canonical in IMPERIUM_FACTIONS
	if required_super == "CHAOS":
		return canonical in CHAOS_FACTIONS
	return false

static func supports_ally_pair(primary_faction: String, ally_faction: String) -> bool:
	var p := _canonical_faction(primary_faction)
	var a := _canonical_faction(ally_faction)
	if p == a or a.is_empty() or p.is_empty():
		return false
	var contract: Dictionary = ALLY_CONTRACTS.get(a, {})
	if contract.is_empty() or not bool(contract.get("catalog_admitted", false)):
		return false
	var req_primary := str(contract.get("required_primary_faction", ""))
	if not req_primary.is_empty() and p != req_primary:
		return false
	var req_super := str(contract.get("required_super_faction", ""))
	if not req_super.is_empty() and not primary_has_super_faction(p, req_super):
		return false
	return true

static func _upper_keywords(keywords: Array) -> Array[String]:
	var result: Array[String] = []
	for kw: Variant in keywords:
		result.append(str(kw).strip_edges().to_upper())
	return result

static func _has_upper_keyword(upper_kw: Array[String], target: String) -> bool:
	return target.to_upper() in upper_kw

static func _matches_escort_keyword(upper_kw: Array[String], escort_kw: String) -> bool:
	if escort_kw == "WAR DOG":
		return "WAR DOG" in upper_kw or "WAR DOGS" in upper_kw
	return escort_kw in upper_kw

static func _entry_has_super_faction(entry_faction: String, upper_kw: Array[String], required_super: String) -> bool:
	if required_super.is_empty():
		return true
	if _has_upper_keyword(upper_kw, required_super):
		return true
	if not upper_kw.is_empty():
		return primary_has_super_faction(entry_faction, required_super)
	return primary_has_super_faction(entry_faction, required_super)

static func is_unit_candidate_for_ally(primary_faction: String, unit_faction: String, keywords: Array = []) -> bool:
	if not supports_ally_pair(primary_faction, unit_faction):
		return false
	if keywords.is_empty():
		return true
	var contract: Dictionary = ALLY_CONTRACTS[_canonical_faction(unit_faction)]
	var upper_kw := _upper_keywords(keywords)
	if "SIR HEKHTUR" in upper_kw and "CHARACTER" not in upper_kw and "EPIC HERO" not in upper_kw:
		return false
	var contract_type := str(contract.get("contract_type", ""))
	if contract_type == "assigned_agents":
		return "RETINUE" in upper_kw or "CHARACTER" in upper_kw or "REQUISITIONED" in upper_kw or "DEDICATED TRANSPORT" in upper_kw
	if contract_type == "daemonic_pact":
		var req_god := _cult_god_for_primary(primary_faction)
		if not req_god.is_empty() and req_god not in upper_kw:
			return false
		return "LEGIONES DAEMONICA" in upper_kw or "DAEMON" in upper_kw
	if contract_type == "points_cap":
		return true
	var escort_kw := str(contract.get("escort_keyword", ""))
	return _has_upper_keyword(upper_kw, "TITANIC") or (not escort_kw.is_empty() and _matches_escort_keyword(upper_kw, escort_kw))

static func _cult_god_for_primary(primary_faction: String) -> String:
	match _canonical_faction(primary_faction):
		"Emperor's Children": return "SLAANESH"
		"World Eaters": return "KHORNE"
		"Thousand Sons": return "TZEENTCH"
		"Death Guard": return "NURGLE"
	return ""

static func unit_allowed_in_builder(edition: String, army_faction: String, unit_faction: String, allies_enabled: bool, unit_keywords: Array = []) -> bool:
	if _canonical_faction(army_faction) == _canonical_faction(unit_faction) or (army_faction in CHAPTERS and unit_faction == "Space Marines"):
		return true
	if not allies_enabled:
		return false
	if edition != "11e":
		return true
	return is_unit_candidate_for_ally(army_faction, unit_faction, unit_keywords)

static func prohibits_warlord(entry_faction: String, primary_faction: String) -> bool:
	var canonical := _canonical_faction(entry_faction)
	if canonical == _canonical_faction(primary_faction):
		return false
	var contract: Dictionary = ALLY_CONTRACTS.get(canonical, {})
	if contract.is_empty():
		return true
	return not bool(contract.get("allow_warlord", false))

static func prohibits_enhancements(entry_faction: String, primary_faction: String) -> bool:
	var canonical := _canonical_faction(entry_faction)
	if canonical == _canonical_faction(primary_faction):
		return false
	var contract: Dictionary = ALLY_CONTRACTS.get(canonical, {})
	if contract.is_empty():
		return true
	return not bool(contract.get("allow_enhancements", false))

static func ally_exclusion_note(ally_faction: String) -> String:
	var contract: Dictionary = ALLY_CONTRACTS.get(_canonical_faction(ally_faction), {})
	if contract.is_empty():
		return ""
	var rule_name := str(contract.get("rule_name", ally_faction))
	var excluded := str(contract.get("excluded_army_rule", ""))
	if excluded.is_empty():
		return "%s allies cannot be Warlord or take Enhancements." % rule_name
	return "%s allies cannot be Warlord, cannot take Enhancements, and do not gain %s." % [rule_name, excluded]

static func evaluate_allies(primary_faction: String, category: String, points_limit: int, allow_allies: bool, resolved_entries: Array, _total_points: int = 0, detachments: Array = []) -> Dictionary:
	var canonical_primary := _canonical_faction(primary_faction)
	var errors: Array[String] = []
	var warnings: Array[String] = []
	var entries_by_faction: Dictionary = {}
	var all_entries: Array[Dictionary] = []

	for raw: Variant in resolved_entries:
		if not raw is Dictionary:
			continue
		var entry: Dictionary = raw
		var def_id := str(entry.get("definition_id", ""))
		var entry_faction := _canonical_faction(str(entry.get("entry_faction", faction_for_definition(def_id, canonical_primary))))
		var upper_kw := _upper_keywords(entry.get("keywords", []))
		var normalized := {
			"definition_id": def_id,
			"entry_faction": entry_faction,
			"unit_name": str(entry.get("unit_name", def_id)),
			"keywords": upper_kw,
			"models": maxi(1, int(entry.get("models", 1))),
			"copies": maxi(1, int(entry.get("copies", 1))),
			"enhancement_id": str(entry.get("enhancement_id", "")),
			"points": int(entry.get("points", 0)),
		}
		all_entries.append(normalized)
		if entry_faction != canonical_primary:
			if not entries_by_faction.has(entry_faction):
				entries_by_faction[entry_faction] = []
			entries_by_faction[entry_faction].append(normalized)

	if entries_by_faction.is_empty():
		return {
			"valid": true,
			"errors": errors,
			"warnings": warnings,
			"has_allies": false,
			"allied_factions": [],
			"summary": "No allied units",
		}

	var allied_factions: Array[String] = []
	for k: String in entries_by_faction.keys():
		allied_factions.append(k)
	allied_factions.sort()

	if not allow_allies:
		errors.append("Allied units (%s) require allow_allies to be enabled on the roster." % ", ".join(allied_factions))
		return {
			"valid": false,
			"errors": errors,
			"warnings": warnings,
			"has_allies": true,
			"allied_factions": allied_factions,
			"summary": "Allies not enabled",
		}

	var summaries: Array[String] = []
	for ally_faction: String in allied_factions:
		var contract: Dictionary = ALLY_CONTRACTS.get(ally_faction, {})
		# Detachment-scoped pools take precedence when their detachment is
		# selected (e.g. Blood Legions caps supersede the generic Daemonic Pact).
		var det_contract: Dictionary = detachment_contract_for(canonical_primary, ally_faction, detachments) if not detachments.is_empty() else {}
		if not det_contract.is_empty():
			contract = det_contract.duplicate(true)
			contract["catalog_admitted"] = true
		if contract.is_empty():
			errors.append("%s cannot be included as an allied faction in a %s army." % [ally_faction, primary_faction])
			continue
		var rule_name := str(contract.get("rule_name", ally_faction))
		if not bool(contract.get("catalog_admitted", false)):
			errors.append("%s (%s) is registered in the ally contract registry, but %s is not yet admitted in the local runtime catalog (planned for M3)." % [ally_faction, rule_name, ally_faction])
			continue

		var req_primary := str(contract.get("required_primary_faction", ""))
		if not req_primary.is_empty() and canonical_primary != req_primary:
			errors.append("%s allied units (%s) require %s as the primary Army Faction." % [ally_faction, rule_name, req_primary])
			continue

		var req_super := str(contract.get("required_super_faction", ""))
		if not req_super.is_empty():
			if not primary_has_super_faction(canonical_primary, req_super):
				errors.append("%s allied units (%s) require every model in the army to belong to %s (primary faction %s is incompatible)." % [ally_faction, rule_name, req_super, primary_faction])
				continue
			for item: Dictionary in all_entries:
				if not _entry_has_super_faction(str(item.entry_faction), item.keywords, req_super):
					errors.append("%s requires every model in your army to have the %s keyword (%s is incompatible)." % [rule_name, req_super, str(item.unit_name)])

		var contract_type := str(contract.get("contract_type", ""))
		var size_key := category if category in ["training", "incursion", "strike_force", "onslaught"] else ("onslaught" if points_limit > 2000 else ("strike_force" if points_limit > 1000 else "incursion"))

		if contract_type == "assigned_agents":
			var limits: Dictionary = contract.get("limits_by_category", {}).get(size_key, {"retinue": 1, "character": 1, "requisitioned": 1})
			var retinue_units := 0
			var char_units := 0
			var req_units := 0
			var transport_units := 0
			for ally_entry: Dictionary in entries_by_faction[ally_faction]:
				if str(ally_entry.enhancement_id) != "":
					errors.append("%s allied unit %s cannot be given Enhancements." % [rule_name, str(ally_entry.unit_name)])
				var copies := int(ally_entry.copies)
				var kws: Array[String] = ally_entry.keywords
				if "DEDICATED TRANSPORT" in kws:
					transport_units += copies
				elif "RETINUE" in kws:
					retinue_units += copies
				elif "REQUISITIONED" in kws:
					req_units += copies
				elif "CHARACTER" in kws:
					char_units += copies
				else:
					errors.append("%s (%s) requires Retinue, Character, Requisitioned, or Dedicated Transport keyword (%s)." % [ally_faction, rule_name, str(ally_entry.unit_name)])
			if retinue_units > int(limits.get("retinue", 1)):
				errors.append("%s allows up to %d RETINUE unit(s) at this battle size (%d selected)." % [rule_name, int(limits.get("retinue", 1)), retinue_units])
			if char_units > int(limits.get("character", 1)):
				errors.append("%s allows up to %d CHARACTER unit(s) at this battle size (%d selected)." % [rule_name, int(limits.get("character", 1)), char_units])
			if req_units > int(limits.get("requisitioned", 1)):
				errors.append("%s allows up to %d REQUISITIONED unit(s) at this battle size (%d selected)." % [rule_name, int(limits.get("requisitioned", 1)), req_units])
			if errors.is_empty():
				summaries.append("%s (%s: R %d/%d, C %d/%d, Req %d/%d, DT %d)" % [ally_faction, rule_name, retinue_units, int(limits.get("retinue", 1)), char_units, int(limits.get("character", 1)), req_units, int(limits.get("requisitioned", 1)), transport_units])
				var note := ally_exclusion_note(ally_faction)
				if not note.is_empty():
					warnings.append(note)
			continue

		if contract_type in ["daemonic_pact", "points_cap"]:
			var caps: Dictionary = contract.get("points_cap_by_category", {})
			var cap := int(caps.get(size_key, 250)) if not caps.is_empty() else 999999
			var ally_points := 0
			var req_god := _cult_god_for_primary(canonical_primary) if contract_type == "daemonic_pact" else ""
			var bl_by_god := {"KHORNE": 0, "TZEENTCH": 0, "NURGLE": 0, "SLAANESH": 0}
			var non_bl_by_god := {"KHORNE": 0, "TZEENTCH": 0, "NURGLE": 0, "SLAANESH": 0}
			for ally_entry: Dictionary in entries_by_faction[ally_faction]:
				if str(ally_entry.enhancement_id) != "":
					errors.append("%s allied unit %s cannot be given Enhancements." % [rule_name, str(ally_entry.unit_name)])
				ally_points += int(ally_entry.points)
				var copies := int(ally_entry.copies)
				var kws: Array[String] = ally_entry.keywords
				if not req_god.is_empty() and req_god not in kws:
					errors.append("%s in %s only allows %s %s allies (%s is incompatible)." % [rule_name, canonical_primary, req_god, ally_faction, str(ally_entry.unit_name)])
				var req_any: Array = contract.get("required_keywords_any", [])
				if not req_any.is_empty():
					var any_match := false
					for req_kw: Variant in req_any:
						if str(req_kw).strip_edges().to_upper() in kws:
							any_match = true
							break
					if not any_match:
						errors.append("%s (%s) only allows allies with one of %s (%s is incompatible)." % [rule_name, ally_faction, ", ".join(req_any), str(ally_entry.unit_name)])
				for ex_kw: Variant in contract.get("excluded_keywords", []):
					if str(ex_kw).strip_edges().to_upper() in kws:
						errors.append("%s (%s) cannot include %s units (%s)." % [rule_name, ally_faction, str(ex_kw), str(ally_entry.unit_name)])
				if contract_type == "daemonic_pact":
					for god: String in ["KHORNE", "TZEENTCH", "NURGLE", "SLAANESH"]:
						if god in kws:
							if "BATTLELINE" in kws:
								bl_by_god[god] = int(bl_by_god[god]) + copies
							else:
								non_bl_by_god[god] = int(non_bl_by_god[god]) + copies
			if ally_points > cap:
				errors.append("%s allows up to %d pts of %s allies (%d pts selected)." % [rule_name, cap, ally_faction, ally_points])
			var must_slugs: Array = contract.get("must_include_any_slugs", [])
			if not must_slugs.is_empty():
				var found_required := false
				for item: Dictionary in all_entries:
					if str(item.definition_id).get_slice(":", 3) in must_slugs:
						found_required = true
						break
				if not found_required:
					errors.append("%s requires including one of: %s." % [rule_name, ", ".join(must_slugs)])
			if contract_type == "daemonic_pact":
				for god: String in ["KHORNE", "TZEENTCH", "NURGLE", "SLAANESH"]:
					if int(non_bl_by_god[god]) > int(bl_by_god[god]):
						errors.append("%s requires non-BATTLELINE %s Daemon units (%d) not to exceed BATTLELINE %s Daemon units (%d)." % [rule_name, god, int(non_bl_by_god[god]), god, int(bl_by_god[god])])
			if errors.is_empty():
				summaries.append("%s (%s: %d pts, uncapped)" % [ally_faction, rule_name, ally_points] if caps.is_empty() else "%s (%s: %d/%d pts)" % [ally_faction, rule_name, ally_points, cap])
				var note := ally_exclusion_note(ally_faction)
				if not note.is_empty():
					warnings.append(note)
			continue

		var titanic_models := 0
		var escort_models := 0
		var other_models := 0
		var escort_kw := str(contract.get("escort_keyword", ""))
		var escort_label := str(contract.get("escort_label", escort_kw))
		var max_titanic := int(contract.get("max_titanic_models", 1))
		var max_escort := int(contract.get("max_escort_models", 3))

		for ally_entry: Dictionary in entries_by_faction[ally_faction]:
			if str(ally_entry.enhancement_id) != "":
				errors.append("%s allied unit %s cannot be given Enhancements." % [rule_name, str(ally_entry.unit_name)])
			var model_total := int(ally_entry.models) * int(ally_entry.copies)
			var kws: Array[String] = ally_entry.keywords
			if _has_upper_keyword(kws, "TITANIC"):
				titanic_models += model_total
			elif not escort_kw.is_empty() and _matches_escort_keyword(kws, escort_kw):
				escort_models += model_total
			else:
				other_models += model_total
				errors.append("%s (%s) only permits TITANIC or %s models; %s is ineligible as an ally." % [ally_faction, rule_name, escort_label, str(ally_entry.unit_name)])

		if titanic_models > 0 and escort_models > 0:
			errors.append("%s allows either %d TITANIC %s model OR up to %d %s models, not both." % [rule_name, max_titanic, ally_faction, max_escort, escort_label])
		elif titanic_models > max_titanic:
			errors.append("%s allows at most %d TITANIC %s model (%d selected)." % [rule_name, max_titanic, ally_faction, titanic_models])
		elif escort_models > max_escort:
			errors.append("%s allows up to %d %s models (%d selected)." % [rule_name, max_escort, escort_label, escort_models])

		if errors.is_empty():
			if titanic_models > 0:
				summaries.append("%s (%s: %d/%d TITANIC)" % [ally_faction, rule_name, titanic_models, max_titanic])
			elif escort_models > 0:
				summaries.append("%s (%s: %d/%d %s)" % [ally_faction, rule_name, escort_models, max_escort, escort_label])
			var note := ally_exclusion_note(ally_faction)
			if not note.is_empty():
				warnings.append(note)

	return {
		"valid": errors.is_empty(),
		"errors": errors,
		"warnings": warnings,
		"has_allies": true,
		"allied_factions": allied_factions,
		"summary": ", ".join(summaries) if not summaries.is_empty() else "Allied rules violation",
	}
