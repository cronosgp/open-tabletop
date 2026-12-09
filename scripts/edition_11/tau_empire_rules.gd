extends RefCounted
## T'au Empire (000000028) faction rules: For the Greater Good (000008439),
## Kauyon (000000781: Patient Hunter 000008441), Enhancements, Stratagems.

const Capabilities = preload("res://scripts/edition_11/capabilities.gd")

const ID := "tau-empire-11e-kauyon-v1"
const DETACHMENT_ID := "kauyon"
const DEFINITION_PREFIX := "40kdc:11e:tau-empire:"
const FACTION_NAME := "T'au Empire"

const FTGG_ABILITY_ID := "000008439"

const DETACHMENTS := {
	"kauyon": {"id": "kauyon", "source_id": "000000781", "name": "Kauyon", "dp": 2, "force_dispositions": ["reconnaissance"], "ability_id": "000008441", "ability_name": "Patient Hunter", "supported": true},
	"montka": {"id": "montka", "source_id": "000000845", "name": "Mont'ka", "dp": 3, "force_dispositions": ["priority-assets", "take-and-hold"], "ability_id": "000008810", "ability_name": "Killing Blow", "supported": true},
	"retaliation-cadre": {"id": "retaliation-cadre", "source_id": "000000846", "name": "Retaliation Cadre", "dp": 3, "force_dispositions": ["purge-the-foe", "reconnaissance"], "ability_id": "000008814", "ability_name": "Bonded Heroes", "supported": false},
	"kroot-hunting-pack": {"id": "kroot-hunting-pack", "source_id": "000000847", "name": "Kroot Hunting Pack", "dp": 2, "force_dispositions": ["take-and-hold"], "ability_id": "000008819", "ability_name": "Skirmish Fighters", "supported": false},
	"auxiliary-cadre": {"id": "auxiliary-cadre", "source_id": "000001005", "name": "Auxiliary Cadre", "dp": 1, "force_dispositions": ["disruption"], "ability_id": "000009838", "ability_name": "Integrated Command Structure", "supported": false},
	"experimental-prototype-cadre": {"id": "experimental-prototype-cadre", "source_id": "000001028", "name": "Experimental Prototype Cadre", "dp": 1, "force_dispositions": ["priority-assets"], "ability_id": "000009982", "ability_name": "Superior Craftsmanship", "supported": false},
	"advanced-acquisition-cadre": {"id": "advanced-acquisition-cadre", "source_id": "000001200", "name": "Advanced Acquisition Cadre", "dp": 1, "force_dispositions": ["reconnaissance"], "ability_id": "000010895", "ability_name": "Expert Fieldcraft", "supported": false},
}

const ENHANCEMENTS := {
	"exemplar-of-the-kauyon": {"id": "000008442002", "name": "Exemplar of the Kauyon", "cost": 20, "detachment": DETACHMENT_ID},
	"precision-of-the-patient-hunter": {"id": "000008442003", "name": "Precision of the Patient Hunter", "cost": 15, "detachment": DETACHMENT_ID},
	"solid-image-projection-unit": {"id": "000008442004", "name": "Solid-image Projection Unit", "cost": 20, "detachment": DETACHMENT_ID},
	"through-unity-devastation": {"id": "000008442005", "name": "Through Unity, Devastation", "cost": 30, "detachment": DETACHMENT_ID},
	"coordinated-exploitation": {"id": "000008811002", "name": "Coordinated Exploitation", "cost": 30, "detachment": "montka"},
	"exemplar-of-the-montka": {"id": "000008811003", "name": "Exemplar of the Mont'ka", "cost": 10, "detachment": "montka"},
	"strategic-conqueror": {"id": "000008811004", "name": "Strategic Conqueror", "cost": 15, "detachment": "montka"},
	"strike-swiftly": {"id": "000008811005", "name": "Strike Swiftly", "cost": 45, "detachment": "montka"},
}

const ENHANCEMENT_ELIGIBLE_SLUGS: Array[String] = []

const STRATAGEMS := {
	"a-tempting-trap": {"id": "000008443002", "name": "A Tempting Trap", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": DETACHMENT_ID},
	"point-blank-ambush": {"id": "000008443003", "name": "Point-Blank Ambush", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": DETACHMENT_ID},
	"coordinate-to-engage": {"id": "000008443004", "name": "Coordinate to Engage", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": DETACHMENT_ID},
	"combat-embarkation": {"id": "000008443005", "name": "Combat Embarkation", "cost": 1, "turn": "opponent", "phase": ["charge"], "detachment": DETACHMENT_ID},
	"photon-grenades": {"id": "000008443006", "name": "Photon Grenades", "cost": 1, "turn": "opponent", "phase": ["charge"], "detachment": DETACHMENT_ID},
	"wall-of-mirrors": {"id": "000008443007", "name": "Wall of Mirrors", "cost": 1, "turn": "opponent", "phase": ["fight"], "detachment": DETACHMENT_ID},
	"pinpoint-counter-offensive": {"id": "000008812002", "name": "Pinpoint Counter-offensive", "cost": 1, "turn": "either", "phase": ["any"], "detachment": "montka"},
	"aggressive-mobility": {"id": "000008812003", "name": "Aggressive Mobility", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "montka"},
	"focused-fire": {"id": "000008812004", "name": "Focused Fire", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "montka"},
	"combat-debarkation": {"id": "000008812005", "name": "Combat Debarkation", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "montka"},
	"pulse-onslaught": {"id": "000008812006", "name": "Pulse Onslaught", "cost": 2, "turn": "own", "phase": ["shooting"], "detachment": "montka"},
	"counterfire-defence-systems": {"id": "000008812007", "name": "Counterfire Defence Systems", "cost": 2, "turn": "opponent", "phase": ["shooting"], "detachment": "montka"},
}

static func _upper_keywords(keywords: Array) -> Array[String]:
	var out: Array[String] = []
	for kw: Variant in keywords:
		out.append(str(kw).strip_edges().to_upper())
	return out

static func _unit_is_tau(unit: Dictionary) -> bool:
	if str(unit.get("definition_id", "")).begins_with(DEFINITION_PREFIX):
		return true
	return "T'AU EMPIRE" in _upper_keywords(unit.get("keywords", [])) or "T’AU EMPIRE" in _upper_keywords(unit.get("keywords", []))

static func _squad_units(state: Dictionary, squad: int, alive_only: bool = true) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for id_var: Variant in state.get("units", {}):
		var u: Dictionary = state.units[id_var]
		if int(u.get("squad", -1)) != squad:
			continue
		if alive_only and int(u.get("wounds", 0)) <= 0:
			continue
		out.append(u)
	return out

static func _squad_owner(state: Dictionary, squad: int) -> int:
	return int(state.squads[squad].get("owner", -1)) if state.get("squads", {}).has(squad) else -1

static func _squad_is_tau(state: Dictionary, squad: int) -> bool:
	for u: Dictionary in _squad_units(state, squad, false):
		if _unit_is_tau(u):
			return true
	return false

static func is_faction_player(state: Dictionary, owner: int) -> bool:
	for id_var: Variant in state.get("units", {}):
		var u: Dictionary = state.units[id_var]
		if int(u.get("owner", -1)) == owner and _unit_is_tau(u):
			return true
	return false

static func enhancement_allowed_for_unit(enhancement_id: String, _identity: String, keywords: Array) -> bool:
	if not ENHANCEMENTS.has(enhancement_id):
		return false
	var upper_kw := _upper_keywords(keywords)
	if "CHARACTER" not in upper_kw or "EPIC HERO" in upper_kw:
		return false
	if enhancement_id in ["exemplar-of-the-kauyon", "through-unity-devastation", "coordinated-exploitation", "exemplar-of-the-montka"] and "KROOT" in upper_kw and "SHAPER" in upper_kw:
		return false
	return true

static func enable(state: Dictionary, detachments: Variant = {1: DETACHMENT_ID, 2: DETACHMENT_ID}) -> void:
	var det_map: Dictionary = detachments if detachments is Dictionary else {1: str(detachments), 2: str(detachments)}
	state["tau_empire"] = {
		"enabled": true,
		"detachments": det_map,
		"observers": {},
		"spotted": {},
	}
	Capabilities.admit(state, "for-the-greater-good", ID)
	Capabilities.admit(state, "kauyon", ID)
	if "montka" in det_map.values():
		Capabilities.admit(state, "montka", ID)
	for sq_var: Variant in state.get("squads", {}):
		var sq := int(sq_var)
		if _squad_is_tau(state, sq):
			Capabilities.admit_squad(state, sq, "for-the-greater-good")

static func enabled(state: Dictionary) -> bool:
	return state.get("tau_empire", {}).get("enabled", false)

static func detachment_for(state: Dictionary, owner: int) -> String:
	return str(state.get("tau_empire", {}).get("detachments", {}).get(owner, DETACHMENT_ID))

static func start_command(state: Dictionary) -> void:
	if not enabled(state):
		return
	var active := int(state.get("active", -1))
	state.tau_empire.observers.erase(active)
	state.tau_empire.spotted.erase(active)

static func end_turn(state: Dictionary) -> void:
	if not enabled(state):
		return
	var active := int(state.get("active", -1))
	state.tau_empire.observers.erase(active)
	state.tau_empire.spotted.erase(active)

static func spot_enemy(state: Dictionary, owner: int, observer_squad: int, target_squad: int, has_markerlight: bool = false) -> Dictionary:
	if not enabled(state) or _squad_owner(state, observer_squad) != owner or not _squad_is_tau(state, observer_squad):
		return {"error": "Observer must belong to the T'au Empire player."}
	if not state.tau_empire.observers.has(owner):
		state.tau_empire.observers[owner] = []
	if observer_squad in state.tau_empire.observers[owner]:
		return {"error": "This Observer unit has already spotted this phase."}
	state.tau_empire.observers[owner].append(observer_squad)
	if not state.tau_empire.spotted.has(owner):
		state.tau_empire.spotted[owner] = {}
	state.tau_empire.spotted[owner][target_squad] = {"markerlight": has_markerlight}
	return {"ok": true, "observer": observer_squad, "spotted": target_squad}

static func is_guided_against(state: Dictionary, squad: int, target_squad: int) -> bool:
	if not enabled(state) or not _squad_is_tau(state, squad):
		return false
	var owner := _squad_owner(state, squad)
	if squad in state.tau_empire.get("observers", {}).get(owner, []):
		return false
	return state.tau_empire.get("spotted", {}).get(owner, {}).has(target_squad)

static func hit_bonus(state: Dictionary, squad: int, model_id: int, target_squad: int, melee: bool) -> int:
	if not enabled(state) or melee or not _squad_is_tau(state, squad):
		return 0
	var bonus := 1 if is_guided_against(state, squad, target_squad) else 0
	var u: Dictionary = state.get("units", {}).get(model_id, {})
	if str(u.get("enhancement_id", "")) == "precision-of-the-patient-hunter":
		bonus += 1
	return bonus

static func attacker_wound_modifier(state: Dictionary, squad: int, model_id: int, _target_squad: int, melee: bool) -> int:
	if not enabled(state) or melee or not _squad_is_tau(state, squad):
		return 0
	var u: Dictionary = state.get("units", {}).get(model_id, {})
	if str(u.get("enhancement_id", "")) == "precision-of-the-patient-hunter" and int(state.get("round", 1)) >= 3:
		return 1
	return 0

static func ignores_cover(state: Dictionary, squad: int, target_squad: int, melee: bool) -> bool:
	if melee or not is_guided_against(state, squad, target_squad):
		return false
	var owner := _squad_owner(state, squad)
	return bool(state.tau_empire.get("spotted", {}).get(owner, {}).get(target_squad, {}).get("markerlight", false))

static func apply_weapon_bonuses(state: Dictionary, squad: int, _model_id: int, target_squad: int, melee: bool, profile: Dictionary) -> void:
	if not enabled(state) or melee or not _squad_is_tau(state, squad):
		return
	var owner := _squad_owner(state, squad)
	var det := detachment_for(state, owner)
	var round_num := int(state.get("round", 1))
	if det == "montka":
		var has_exemplar := false
		for u: Dictionary in _squad_units(state, squad, true):
			if str(u.get("enhancement_id", "")) == "exemplar-of-the-montka":
				has_exemplar = true
				break
		if (round_num >= 1 and round_num <= 3) or (has_exemplar and round_num == 4):
			var mk_kws: Dictionary = profile.get("keywords", {})
			mk_kws["assault"] = true
			if is_guided_against(state, squad, target_squad):
				mk_kws["lethal-hits"] = true
			profile["keywords"] = mk_kws
		return
	if det != DETACHMENT_ID:
		return
	var active_rounds := round_num >= 3
	if not active_rounds:
		for u: Dictionary in _squad_units(state, squad, true):
			if str(u.get("enhancement_id", "")) == "exemplar-of-the-kauyon" and round_num >= 2:
				active_rounds = true
				break
	if active_rounds:
		var kws: Dictionary = profile.get("keywords", {})
		var sh := 2 if is_guided_against(state, squad, target_squad) else 1
		kws["sustained-hits"] = maxi(int(kws.get("sustained-hits", 0)), sh)
		profile["keywords"] = kws
