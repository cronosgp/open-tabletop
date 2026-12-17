extends RefCounted
## Necrons secondary detachment: Canoptek Court (000000816, DP 2, Take and Hold).
## Transcribed from verified local Wahapedia 11e CSVs (20261021T130623Z).

const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const BaseGeometry = preload("res://scripts/edition_11/base_geometry.gd")
const DeploymentGeometry = preload("res://scripts/edition_11/deployment_geometry.gd")
const Terrain = preload("res://scripts/edition_11/terrain.gd")
const DetachmentStateScript = preload("res://scripts/edition_11/detachment_state.gd")

const DETACHMENT_ID := "canoptek-court"
const SOURCE_DETACHMENT_ID := "000000816"
const ABILITY_ID := "000008545"
const ABILITY_NAME := "Power Matrix"

const DETACHMENT_META := {
	"id": DETACHMENT_ID,
	"source_id": SOURCE_DETACHMENT_ID,
	"name": "Canoptek Court",
	"dp": 2,
	"force_dispositions": ["take-and-hold"],
	"ability_id": ABILITY_ID,
	"ability_name": ABILITY_NAME,
	"supported": true,
}

const ENHANCEMENTS := {
	"dimensional-sanctum": {"name": "Dimensional Sanctum", "cost": 20, "source_id": "000008546002", "detachment": DETACHMENT_ID},
	"hyperphasic-fulcrum": {"name": "Hyperphasic Fulcrum", "cost": 15, "source_id": "000008546003", "detachment": DETACHMENT_ID},
	"autodivinator": {"name": "Autodivinator", "cost": 15, "source_id": "000008546004", "detachment": DETACHMENT_ID},
	"metalodermal-tesla-weave": {"name": "Metalodermal Tesla Weave", "cost": 10, "source_id": "000008546005", "detachment": DETACHMENT_ID},
}

const STRATAGEMS := {
	"curse-of-the-cryptek": {"name": "CURSE OF THE CRYPTEK", "cost": 1, "phase": "any", "source_id": "000008547002", "detachment": DETACHMENT_ID},
	"cynosure-of-eradication": {"name": "CYNOSURE OF ERADICATION", "cost": 2, "phase": "shooting", "source_id": "000008547003", "detachment": DETACHMENT_ID},
	"solar-pulse": {"name": "SOLAR PULSE", "cost": 1, "phase": "shooting", "source_id": "000008547004", "detachment": DETACHMENT_ID},
	"reactive-subroutines": {"name": "REACTIVE SUBROUTINES", "cost": 1, "phase": "movement", "source_id": "000008547005", "detachment": DETACHMENT_ID},
	"countertemporal-shift": {"name": "COUNTERTEMPORAL SHIFT", "cost": 1, "phase": "shooting", "source_id": "000008547006", "detachment": DETACHMENT_ID},
	"suboptimal-facade": {"name": "SUBOPTIMAL FACADE", "cost": 1, "phase": "charge", "source_id": "000008547007", "detachment": DETACHMENT_ID},
}

static func is_canoptek_court(state: Dictionary, player: int) -> bool:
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
	var cc_raw: Variant = state.get("canoptek_court", null)
	if cc_raw is Dictionary:
		var cc_dict: Dictionary = cc_raw
		var owners_val: Variant = cc_dict.get("owners", null)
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
	state.canoptek_court = {
		"owners": owners,
		"cynosure": {},
		"countertemporal": {},
		"solar_pulse": {},
		"curse_targets": {},
	}

static func enhancement_allowed_for_unit(enhancement_id: String, _identity: String, keywords: Array) -> bool:
	if not ENHANCEMENTS.has(enhancement_id):
		return false
	var upper := str(keywords).to_upper()
	return "CRYPTEK" in upper and "CHARACTER" in upper and "EPIC HERO" not in upper

static func _has_any_keyword(unit: Dictionary, wanted: Array[String]) -> bool:
	for kw: Variant in unit.get("keywords", []):
		if str(kw).strip_edges().to_upper() in wanted:
			return true
	return false

static func is_cryptek_or_canoptek_squad(state: Dictionary, squad: int) -> bool:
	if not state.get("squads", {}).has(squad):
		return false
	for id: int in Geometry.alive(state, squad):
		if _has_any_keyword(state.units[id], ["CRYPTEK", "CANOPTEK"]):
			return true
	return false

static func _zone_for_x(pos_x: float, player: int) -> String:
	if player == 1:
		if pos_x <= -12.0 + Terrain.EPSILON: return "own_dz"
		if pos_x >= 12.0 - Terrain.EPSILON: return "enemy_dz"
		return "nml"
	if pos_x >= 12.0 - Terrain.EPSILON: return "own_dz"
	if pos_x <= -12.0 + Terrain.EPSILON: return "enemy_dz"
	return "nml"

static func _model_zone(state: Dictionary, unit: Dictionary, player: int) -> String:
	var zones: Dictionary = {}
	var deployment_value: Variant = state.get("deployment", {})
	if deployment_value is Dictionary:
		var deployment_dict: Dictionary = deployment_value
		var zones_value: Variant = deployment_dict.get("zones", {})
		if zones_value is Dictionary:
			var zones_dict: Dictionary = zones_value
			zones = zones_dict
	if zones.has(player):
		var own_zone: Variant = zones[player]
		if own_zone is Rect2 or own_zone is Dictionary:
			if DeploymentGeometry.fits_inside_zone(unit, own_zone, Terrain.EPSILON): return "own_dz"
			var opp: Variant = zones.get(3 - player, null)
			if opp is Rect2 or opp is Dictionary:
				if DeploymentGeometry.fits_inside_zone(unit, opp, Terrain.EPSILON): return "enemy_dz"
			return "nml"
	var pos: Vector2 = unit.get("position", Vector2.ZERO)
	return _zone_for_x(pos.x, player)

static func power_matrix_zones(state: Dictionary, player: int) -> Dictionary:
	var result := {"own_dz": true, "nml": false, "enemy_dz": false}
	if not is_canoptek_court(state, player):
		return {"own_dz": false, "nml": false, "enemy_dz": false}
	var zones_override: Variant = state.get("canoptek_court", {}).get("zones_override", {}).get(player, null)
	if zones_override is Dictionary:
		for key: String in ["own_dz", "nml", "enemy_dz"]:
			if zones_override.has(key): result[key] = bool(zones_override[key])
		return result
	var nml_total := 0
	var nml_owned := 0
	var enemy_total := 0
	var enemy_owned := 0
	for obj: Variant in state.get("mission", {}).get("objectives", []):
		if not obj is Dictionary: continue
		var zone := str(obj.get("zone", ""))
		var pos: Vector2 = obj.get("position", Vector2.ZERO)
		if zone.is_empty(): zone = _zone_for_x(pos.x, player)
		elif zone == "p1_dz": zone = "own_dz" if player == 1 else "enemy_dz"
		elif zone == "p2_dz": zone = "enemy_dz" if player == 1 else "own_dz"
		var ctrl := int(obj.get("controller", 0))
		if zone == "nml":
			nml_total += 1
			if ctrl == player: nml_owned += 1
		elif zone == "enemy_dz":
			enemy_total += 1
			if ctrl == player: enemy_owned += 1
	if nml_total > 0 and nml_owned * 2 >= nml_total:
		result.nml = true
	if enemy_total > 0 and enemy_owned * 2 >= enemy_total:
		result.enemy_dz = true
	return result

static func unit_wholly_in_power_matrix(state: Dictionary, player: int, squad: int) -> bool:
	if not is_canoptek_court(state, player):
		return false
	var alive := Geometry.alive(state, squad)
	if alive.is_empty():
		return false
	var active_zones := power_matrix_zones(state, player)
	for m_id: int in alive:
		var z := _model_zone(state, state.units[m_id], player)
		if not bool(active_zones.get(z, false)):
			return false
	return true

static func hit_reroll_mode(state: Dictionary, squad: int) -> String:
	if not state.get("squads", {}).has(squad):
		return ""
	var owner := int(state.squads[squad].get("owner", -1))
	if not is_canoptek_court(state, owner) or not is_cryptek_or_canoptek_squad(state, squad):
		return ""
	return "all" if unit_wholly_in_power_matrix(state, owner, squad) else "ones"

static func hyperphasic_fulcrum_wound_reroll_ones(state: Dictionary, squad: int) -> bool:
	if not state.get("squads", {}).has(squad):
		return false
	var owner := int(state.squads[squad].get("owner", -1))
	if not unit_wholly_in_power_matrix(state, owner, squad):
		return false
	var has_enh := str(state.squads[squad].get("enhancement_id", "")) == "hyperphasic-fulcrum"
	if not has_enh:
		for m_id: int in Geometry.alive(state, squad):
			var enh := str(state.units[m_id].get("enhancement", state.units[m_id].get("enhancement_id", "")))
			if enh == "hyperphasic-fulcrum":
				has_enh = true
				break
	return has_enh

static func has_infiltrators_enhancement(unit: Dictionary) -> bool:
	return str(unit.get("enhancement", unit.get("enhancement_id", ""))) == "dimensional-sanctum"

static func cynosure_devastating_wounds(state: Dictionary, squad: int) -> bool:
	var rec: Variant = state.get("canoptek_court", {}).get("cynosure", {}).get(squad, {})
	if not rec is Dictionary: return false
	return int(rec.get("turn", -1)) == int(state.get("turn", -2)) and str(rec.get("phase", "")) == str(state.get("phase", ""))

static func use_cynosure(state: Dictionary, player: int, squad: int) -> Dictionary:
	if not is_canoptek_court(state, player) or not is_cryptek_or_canoptek_squad(state, squad):
		return {"error": "Cynosure of Eradication requires a Canoptek Court Cryptek or Canoptek unit."}
	if not unit_wholly_in_power_matrix(state, player, squad):
		return {"error": "Cynosure of Eradication requires the unit to be wholly within your Power Matrix."}
	var cost := int(STRATAGEMS["cynosure-of-eradication"].cost)
	if int(state.get("cp", {}).get(player, 0)) < cost:
		return {"error": "Insufficient CP for Cynosure of Eradication (2 CP)."}
	state.cp[player] = int(state.cp[player]) - cost
	if not state.has("canoptek_court"): state.canoptek_court = {}
	if not state.canoptek_court.has("cynosure"): state.canoptek_court.cynosure = {}
	state.canoptek_court.cynosure[squad] = {"turn": int(state.get("turn", 1)), "phase": str(state.get("phase", "shooting"))}
	return {"error": "", "cp": int(state.cp[player])}
