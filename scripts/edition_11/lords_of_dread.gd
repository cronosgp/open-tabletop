extends RefCounted
## Chaos Knights secondary detachment: Lords of Dread (000001076, DP 2, Take and Hold).
## Transcribed from verified local Wahapedia 11e CSVs (20261021T130623Z).

const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const EffectDescriptorEngine = preload("res://scripts/edition_11/effect_descriptor_engine.gd")
const DetachmentStateScript = preload("res://scripts/edition_11/detachment_state.gd")

const DETACHMENT_ID := "lords-of-dread"
const SOURCE_DETACHMENT_ID := "000001076"
const ABILITY_ID := "000010307"
const ABILITY_NAME := "Tyrannical Court"

const DETACHMENT_META := {
	"id": DETACHMENT_ID,
	"source_id": SOURCE_DETACHMENT_ID,
	"name": "Lords of Dread",
	"dp": 2,
	"force_dispositions": ["take-and-hold"],
	"ability_id": ABILITY_ID,
	"ability_name": ABILITY_NAME,
	"supported": true,
}

const ENHANCEMENTS := {
	"throne-mechanicum-of-skulls": {"name": "Throne Mechanicum of Skulls", "cost": 25, "source_id": "000010308002", "detachment": DETACHMENT_ID},
	"blade-of-celerity": {"name": "Blade of Celerity", "cost": 35, "source_id": "000010308003", "detachment": DETACHMENT_ID},
	"warp-borne-stalker": {"name": "Warp-borne Stalker", "cost": 25, "source_id": "000010308004", "detachment": DETACHMENT_ID},
	"putrid-carapace": {"name": "Putrid Carapace", "cost": 30, "source_id": "000010308005", "detachment": DETACHMENT_ID},
	"mirror-of-fates": {"name": "Mirror of Fates", "cost": 30, "source_id": "000010308006", "detachment": DETACHMENT_ID},
	"blessing-of-the-dark-master": {"name": "Blessing of the Dark Master", "cost": 20, "source_id": "000010308007", "detachment": DETACHMENT_ID},
}

const STRATAGEMS := {
	"claimed-for-the-dark-gods": {"name": "CLAIMED FOR THE DARK GODS", "cost": 1, "phase": "command", "source_id": "000010309002", "detachment": DETACHMENT_ID},
	"spiteful-demise": {"name": "SPITEFUL DEMISE", "cost": 1, "phase": "any", "source_id": "000010309003", "detachment": DETACHMENT_ID},
	"runes-of-disdain": {"name": "RUNES OF DISDAIN", "cost": 2, "phase": "shooting", "source_id": "000010309004", "detachment": DETACHMENT_ID},
	"titanic-duel": {"name": "TITANIC DUEL", "cost": 1, "phase": "shooting", "source_id": "000010309005", "detachment": DETACHMENT_ID},
	"trophy-hunter": {"name": "TROPHY HUNTER", "cost": 1, "phase": "fight", "source_id": "000010309006", "detachment": DETACHMENT_ID},
	"crushed-like-vermin": {"name": "CRUSHED LIKE VERMIN", "cost": 1, "phase": "movement", "source_id": "000010309007", "detachment": DETACHMENT_ID},
}

static func is_lords_of_dread(state: Dictionary, player: int) -> bool:
	var doc_raw: Variant = state.get("combat_doctrines", null)
	var doc_det: Variant = null
	if doc_raw is Dictionary:
		var doc_dict: Dictionary = doc_raw
		var doc_dets: Variant = doc_dict.get("detachments", null)
		if doc_dets is Dictionary:
			var doc_dets_dict: Dictionary = doc_dets
			doc_det = doc_dets_dict.get(player, null)
	if DetachmentStateScript.has_detachment(state, player, DETACHMENT_ID, doc_det):
		return true
	var lod_raw: Variant = state.get("lords_of_dread", null)
	if lod_raw is Dictionary:
		var lod_dict: Dictionary = lod_raw
		var owners_val: Variant = lod_dict.get("owners", null)
		if owners_val is Array:
			var owners_arr: Array = owners_val
			return player in owners_arr
	return false

static func enable(state: Dictionary, owner_detachments: Dictionary) -> void:
	if not state.has("detachments") or not state.detachments is Dictionary:
		state.detachments = {}
	var owners: Array[int] = []
	for raw_owner: Variant in owner_detachments:
		var owner := int(raw_owner)
		var owner_ids: Array[String] = DetachmentStateScript.normalize_ids(owner_detachments[raw_owner])
		if DETACHMENT_ID in owner_ids or DetachmentStateScript.has_detachment(state, owner, DETACHMENT_ID):
			if owner_ids.size() > 1:
				DetachmentStateScript.register_owner_detachments(state, owner, owner_ids)
			if str(state.detachments.get(owner, "")).is_empty() or DetachmentStateScript.owner_detachments(state, owner).size() <= 1:
				state.detachments[owner] = DETACHMENT_ID
			if owner not in owners:
				owners.append(owner)
	state.lords_of_dread = {"owners": owners, "free_claim_round": {}, "sticky_objectives": {}}

static func enhancement_allowed_for_unit(enhancement_id: String, _identity: String, keywords: Array) -> bool:
	if not ENHANCEMENTS.has(enhancement_id):
		return false
	var upper := str(keywords).to_upper()
	return "CHAOS KNIGHTS" in upper and "CHARACTER" in upper and "EPIC HERO" not in upper

static func _has_keyword(unit: Dictionary, target: String) -> bool:
	for kw: Variant in unit.get("keywords", []):
		if str(kw).strip_edges().to_upper() == target.to_upper():
			return true
	return false

static func oc_bonus(state: Dictionary, unit: Dictionary) -> int:
	var owner := int(unit.get("owner", -1))
	if not is_lords_of_dread(state, owner) or bool(unit.get("allied_unit", false)):
		return 0
	if not (_has_keyword(unit, "CHAOS KNIGHTS") and _has_keyword(unit, "CHARACTER")):
		return 0
	if EffectDescriptorEngine.is_authoritative("tyrannical-oc"):
		var squad := int(unit.get("squad", -1))
		if squad >= 0:
			return EffectDescriptorEngine.passive_total_for_state("oc_bonus", state, squad, -1)
	return 2

static func save_override(unit: Dictionary) -> int:
	return 2 if str(unit.get("enhancement", unit.get("enhancement_id", ""))) == "putrid-carapace" else 0

static func has_stealth_enhancement(unit: Dictionary) -> bool:
	return str(unit.get("enhancement", unit.get("enhancement_id", ""))) == "blessing-of-the-dark-master"

static func has_deep_strike_enhancement(unit: Dictionary) -> bool:
	return str(unit.get("enhancement", unit.get("enhancement_id", ""))) == "warp-borne-stalker"

static func reroll_charge_enhancement(unit: Dictionary) -> bool:
	return str(unit.get("enhancement", unit.get("enhancement_id", ""))) == "throne-mechanicum-of-skulls"

static func ranged_assault_enhancement(unit: Dictionary) -> bool:
	return str(unit.get("enhancement", unit.get("enhancement_id", ""))) == "blade-of-celerity"

static func _warlord_on_battlefield(state: Dictionary, player: int) -> bool:
	var wl := int(state.get("unit_abilities", {}).get("warlords", {}).get(player, -1))
	if wl >= 0 and state.get("units", {}).has(wl):
		var u: Dictionary = state.units[wl]
		return int(u.get("wounds", 0)) > 0 and bool(u.get("on_battlefield", true))
	for raw_u: Variant in state.get("units", {}).values():
		if raw_u is Dictionary and int(raw_u.get("owner", -1)) == player and bool(raw_u.get("warlord", false)) and int(raw_u.get("wounds", 0)) > 0 and bool(raw_u.get("on_battlefield", true)):
			return true
	return false

static func use_claimed_for_the_dark_gods(state: Dictionary, player: int, squad: int, objective_index: int) -> Dictionary:
	if not is_lords_of_dread(state, player) or not state.get("squads", {}).has(squad):
		return {"error": "Claimed for the Dark Gods requires the Lords of Dread detachment."}
	var current_round := int(state.get("round", 1))
	var free_rounds: Dictionary = state.get("lords_of_dread", {}).get("free_claim_round", {})
	var use_free := _warlord_on_battlefield(state, player) and int(free_rounds.get(player, -1)) != current_round
	var cost := 0 if use_free else 1
	if int(state.get("cp", {}).get(player, 0)) < cost:
		return {"error": "Insufficient CP for Claimed for the Dark Gods."}
	var objectives: Array = state.get("mission", {}).get("objectives", [])
	if objective_index < 0 or objective_index >= objectives.size():
		return {"error": "Invalid objective index."}
	state.cp[player] = int(state.cp[player]) - cost
	if not state.has("lords_of_dread"): state.lords_of_dread = {}
	if use_free:
		if not state.lords_of_dread.has("free_claim_round"): state.lords_of_dread.free_claim_round = {}
		state.lords_of_dread.free_claim_round[player] = current_round
	if not state.lords_of_dread.has("sticky_objectives"): state.lords_of_dread.sticky_objectives = {}
	state.lords_of_dread.sticky_objectives[objective_index] = {"owner": player, "oc": 5}
	return {"error": "", "cp_spent": cost, "free_discount_used": use_free, "cp": int(state.cp[player])}
