extends RefCounted
## Orks secondary detachment: Green Tide (000000856, DP 1, Take and Hold).
## Transcribed from verified local Wahapedia 11e CSVs (20261021T130623Z).

const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const DetachmentStateScript = preload("res://scripts/edition_11/detachment_state.gd")

const DETACHMENT_ID := "green-tide"
const SOURCE_DETACHMENT_ID := "000000856"
const ABILITY_ID := "000008880"
const ABILITY_NAME := "Mob-handed Brutality"

const DETACHMENT_META := {
	"id": DETACHMENT_ID,
	"source_id": SOURCE_DETACHMENT_ID,
	"name": "Green Tide",
	"dp": 1,
	"force_dispositions": ["take-and-hold"],
	"ability_id": ABILITY_ID,
	"ability_name": ABILITY_NAME,
	"supported": true,
}

const ENHANCEMENTS := {
	"ferocious-show-off": {"name": "Ferocious Show-off", "cost": 15, "source_id": "000008881002", "detachment": DETACHMENT_ID},
	"ardboyz": {"name": "'Ardboyz", "cost": 25, "source_id": "000008881003", "detachment": DETACHMENT_ID},
}

const STRATAGEMS := {
	"unbridled-carnage": {"name": "UNBRIDLED CARNAGE", "cost": 1, "phase": "fight", "source_id": "000008882002", "detachment": DETACHMENT_ID},
	"mob-mentality": {"name": "MOB MENTALITY", "cost": 1, "phase": "command", "source_id": "000008882003", "detachment": DETACHMENT_ID},
	"ere-we-go": {"name": "'ERE WE GO", "cost": 1, "phase": "movement", "source_id": "000008882004", "detachment": DETACHMENT_ID},
}

static func is_green_tide(state: Dictionary, player: int) -> bool:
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
	var gt_raw: Variant = state.get("green_tide", null)
	if gt_raw is Dictionary:
		var gt_dict: Dictionary = gt_raw
		var owners_val: Variant = gt_dict.get("owners", null)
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
	state.green_tide = {
		"owners": owners,
		"ere_we_go": {},
		"unbridled_carnage": {},
		"mob_mentality": {},
	}

static func enhancement_allowed_for_unit(enhancement_id: String, identity: String, keywords: Array) -> bool:
	if not ENHANCEMENTS.has(enhancement_id):
		return false
	var slug := identity.get_slice(":", 3) if ":" in identity else identity
	var upper := str(keywords).to_upper()
	if enhancement_id == "ardboyz":
		return slug == "boyz"
	if enhancement_id == "ferocious-show-off":
		return "ORKS" in upper and "INFANTRY" in upper and "CHARACTER" in upper and "EPIC HERO" not in upper
	return false

static func _unit_has_keyword(unit: Dictionary, target_kw: String) -> bool:
	var wanted := target_kw.to_upper()
	for kw: Variant in unit.get("keywords", []):
		if str(kw).strip_edges().to_upper() == wanted:
			return true
	return false

static func _squad_is_boyz(state: Dictionary, squad: int) -> bool:
	if not state.get("squads", {}).has(squad):
		return false
	for m_id: int in Geometry.alive(state, squad):
		var u: Dictionary = state.units[m_id]
		var slug := str(u.get("definition_id", "")).get_slice(":", 3)
		if slug in ["boyz", "beast-snagga-boyz"] or _unit_has_keyword(u, "BOYZ"):
			return true
	return false

static func _squad_is_orks_infantry(state: Dictionary, squad: int) -> bool:
	if not state.get("squads", {}).has(squad):
		return false
	for m_id: int in Geometry.alive(state, squad):
		var u: Dictionary = state.units[m_id]
		if _unit_has_keyword(u, "ORKS") and _unit_has_keyword(u, "INFANTRY"):
			return true
	return false

static func boyz_sustained_hits(state: Dictionary, squad: int, melee: bool) -> int:
	if not melee or not state.get("squads", {}).has(squad):
		return 0
	var owner := int(state.squads[squad].get("owner", -1))
	if not is_green_tide(state, owner):
		return 0
	return 1 if _squad_is_boyz(state, squad) else 0

static func infantry_charge_lethal_hits(state: Dictionary, squad: int, target_squad: int, melee: bool) -> bool:
	if not melee or not state.get("squads", {}).has(squad) or not state.get("squads", {}).has(target_squad):
		return false
	var owner := int(state.squads[squad].get("owner", -1))
	if not is_green_tide(state, owner) or not bool(state.squads[squad].get("charged", false)):
		return false
	if not _squad_is_orks_infantry(state, squad):
		return false
	for tm_id: int in Geometry.alive(state, target_squad):
		var tu: Dictionary = state.units[tm_id]
		if _unit_has_keyword(tu, "MONSTER") or _unit_has_keyword(tu, "VEHICLE"):
			return false
	return true

static func ferocious_show_off_attacks_bonus(state: Dictionary, model_id: int) -> int:
	if not state.get("units", {}).has(model_id):
		return 0
	var u: Dictionary = state.units[model_id]
	var enh := str(u.get("enhancement", u.get("enhancement_id", "")))
	if enh != "ferocious-show-off":
		return 0
	var squad := int(u.get("squad", -1))
	var alive_count := Geometry.alive(state, squad).size()
	return 2 if alive_count >= 11 else 1

static func ardboyz_save_override(state: Dictionary, model_id: int) -> int:
	if not state.get("units", {}).has(model_id):
		return 0
	var u: Dictionary = state.units[model_id]
	var squad := int(u.get("squad", -1))
	var sq_enh := str(state.get("squads", {}).get(squad, {}).get("enhancement_id", ""))
	var u_enh := str(u.get("enhancement", u.get("enhancement_id", "")))
	return 4 if sq_enh == "ardboyz" or u_enh == "ardboyz" else 0

static func use_unbridled_carnage(state: Dictionary, player: int, squad: int) -> Dictionary:
	if not is_green_tide(state, player) or not _squad_is_boyz(state, squad) or not bool(state.get("squads", {}).get(squad, {}).get("charged", false)):
		return {"error": "Unbridled Carnage requires a Green Tide Boyz unit that made a Charge move this turn."}
	if int(state.get("cp", {}).get(player, 0)) < 1:
		return {"error": "Insufficient CP for Unbridled Carnage."}
	state.cp[player] = int(state.cp[player]) - 1
	if not state.has("green_tide"): state.green_tide = {}
	if not state.green_tide.has("unbridled_carnage"): state.green_tide.unbridled_carnage = {}
	state.green_tide.unbridled_carnage[squad] = {"turn": int(state.get("turn", 1)), "phase": str(state.get("phase", "fight"))}
	return {"error": "", "cp": int(state.cp[player])}

static func unbridled_carnage_attacks_bonus(state: Dictionary, squad: int, melee: bool) -> int:
	if not melee: return 0
	var rec: Variant = state.get("green_tide", {}).get("unbridled_carnage", {}).get(squad, {})
	if not rec is Dictionary: return 0
	return 1 if int(rec.get("turn", -1)) == int(state.get("turn", -2)) else 0
