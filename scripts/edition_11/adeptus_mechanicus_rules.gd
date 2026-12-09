extends RefCounted
## Adeptus Mechanicus (000000015) faction rules: Doctrina Imperatives (000008382),
## Rad-Zone Corps (000000762: Rad-bombardment 000008384), Enhancements, Stratagems.

const Capabilities = preload("res://scripts/edition_11/capabilities.gd")

const ID := "adeptus-mechanicus-11e-rad-zone-corps-v1"
const DETACHMENT_ID := "rad-zone-corps"
const DEFINITION_PREFIX := "40kdc:11e:adeptus-mechanicus:"
const FACTION_NAME := "Adeptus Mechanicus"

const DOCTRINA_ABILITY_ID := "000008382"

const DETACHMENTS := {
	"rad-zone-corps": {"id": "rad-zone-corps", "source_id": "000000762", "name": "Rad-Zone Corps", "dp": 2, "force_dispositions": ["take-and-hold"], "ability_id": "000008384", "ability_name": "Rad-bombardment", "supported": true},
	"skitarii-hunter-cohort": {"id": "skitarii-hunter-cohort", "source_id": "000000820", "name": "Skitarii Hunter Cohort", "dp": 2, "force_dispositions": ["reconnaissance"], "ability_id": "000008559", "ability_name": "Stealth Optimisation", "supported": true},
	"data-psalm-conclave": {"id": "data-psalm-conclave", "source_id": "000000821", "name": "Data-Psalm Conclave", "dp": 2, "force_dispositions": ["disruption"], "ability_id": "000008563", "ability_name": "Benedictions Of The Omnissiah", "supported": false},
	"explorator-maniple": {"id": "explorator-maniple", "source_id": "000000822", "name": "Explorator Maniple", "dp": 2, "force_dispositions": ["priority-assets"], "ability_id": "000008567", "ability_name": "Acquisition At Any Cost", "supported": false},
	"cohort-cybernetica": {"id": "cohort-cybernetica", "source_id": "000000823", "name": "Cohort Cybernetica", "dp": 1, "force_dispositions": ["take-and-hold"], "ability_id": "000008571", "ability_name": "Cyber-Psalm Programming", "supported": false},
	"haloscreed-battle-clade": {"id": "haloscreed-battle-clade", "source_id": "000000984", "name": "Haloscreed Battle Clade", "dp": 3, "force_dispositions": ["priority-assets", "purge-the-foe"], "ability_id": "000009744", "ability_name": "Noospheric Transference", "supported": false},
	"eradication-cohort": {"id": "eradication-cohort", "source_id": "000001143", "name": "Eradication Cohort", "dp": 2, "force_dispositions": ["purge-the-foe"], "ability_id": "000010746", "ability_name": "Murderous Imperative", "supported": false},
	"cohort-acquisitus": {"id": "cohort-acquisitus", "source_id": "000001158", "name": "Cohort Acquisitus", "dp": 1, "force_dispositions": ["reconnaissance"], "ability_id": "000010870", "ability_name": "Noospheric Recon", "supported": false},
	"lords-of-the-forge": {"id": "lords-of-the-forge", "source_id": "000001159", "name": "Lords of the Forge", "dp": 2, "force_dispositions": ["priority-assets"], "ability_id": "000010874", "ability_name": "War-Form Mantles", "supported": false},
	"luminen-auto-choir": {"id": "luminen-auto-choir", "source_id": "000001160", "name": "Luminen Auto-choir", "dp": 1, "force_dispositions": ["disruption"], "ability_id": "000010878", "ability_name": "Cyber-Static Canticles", "supported": false},
}

const ENHANCEMENTS := {
	"radial-suffusion": {"id": "000008385002", "name": "Radial Suffusion", "cost": 25, "detachment": DETACHMENT_ID},
	"malphonic-susurrus": {"id": "000008385003", "name": "Malphonic Susurrus", "cost": 20, "detachment": DETACHMENT_ID},
	"peerless-eradicator": {"id": "000008385004", "name": "Peerless Eradicator", "cost": 20, "detachment": DETACHMENT_ID},
	"autoclavic-denunciation": {"id": "000008385005", "name": "Autoclavic Denunciation", "cost": 15, "detachment": DETACHMENT_ID},
	"cantic-thrallnet": {"id": "000008560002", "name": "Cantic Thrallnet", "cost": 25, "detachment": "skitarii-hunter-cohort", "skitarii_marshal_only": true},
	"clandestine-infiltrator": {"id": "000008560003", "name": "Clandestine Infiltrator", "cost": 15, "detachment": "skitarii-hunter-cohort", "skitarii_only": true},
	"veiled-hunter": {"id": "000008560004", "name": "Veiled Hunter", "cost": 10, "detachment": "skitarii-hunter-cohort", "skitarii_marshal_only": true},
	"battle-sphere-uplink": {"id": "000008560005", "name": "Battle-sphere Uplink", "cost": 25, "detachment": "skitarii-hunter-cohort", "skitarii_only": true},
}

const ENHANCEMENT_ELIGIBLE_SLUGS: Array[String] = []

const STRATAGEMS := {
	"baleful-halo": {"id": "000008386002", "name": "Baleful Halo", "cost": 2, "turn": "either", "phase": ["fight"], "detachment": DETACHMENT_ID},
	"extinction-order": {"id": "000008386003", "name": "Extinction Order", "cost": 1, "turn": "own", "phase": ["command"], "detachment": DETACHMENT_ID},
	"aggressor-imperative": {"id": "000008386004", "name": "Aggressor Imperative", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": DETACHMENT_ID},
	"pre-calibrated-purge-solution": {"id": "000008386005", "name": "Pre-calibrated Purge Solution", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": DETACHMENT_ID},
	"lethal-dosage": {"id": "000008386006", "name": "Lethal Dosage", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": DETACHMENT_ID},
	"bulwark-imperative": {"id": "000008386007", "name": "Bulwark Imperative", "cost": 2, "turn": "opponent", "phase": ["shooting"], "detachment": DETACHMENT_ID},
	"bionic-endurance": {"id": "000008561002", "name": "Bionic Endurance", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "skitarii-hunter-cohort"},
	"binharic-offence": {"id": "000008561003", "name": "Binharic Offence", "cost": 2, "turn": "either", "phase": ["shooting", "fight"], "detachment": "skitarii-hunter-cohort"},
	"expedited-purge-protocol": {"id": "000008561004", "name": "Expedited Purge Protocol", "cost": 1, "turn": "own", "phase": ["charge"], "detachment": "skitarii-hunter-cohort"},
	"isolate-and-destroy": {"id": "000008561005", "name": "Isolate and Destroy", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "skitarii-hunter-cohort"},
	"shroud-protocols": {"id": "000008561006", "name": "Shroud Protocols", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": "skitarii-hunter-cohort"},
	"programmed-withdrawal": {"id": "000008561007", "name": "Programmed Withdrawal", "cost": 1, "turn": "opponent", "phase": ["fight"], "detachment": "skitarii-hunter-cohort"},
}

static func enhancement_allowed_for_unit(enhancement_id: String, identity: String, keywords: Array) -> bool:
	if not ENHANCEMENTS.has(enhancement_id):
		return false
	var upper_kw := _upper_keywords(keywords)
	if "ADEPTUS MECHANICUS" not in upper_kw or "CHARACTER" not in upper_kw or "EPIC HERO" in upper_kw:
		return false
	var rec: Dictionary = ENHANCEMENTS[enhancement_id]
	var slug := identity.get_slice(":", 3) if identity.count(":") >= 3 else identity
	if bool(rec.get("skitarii_marshal_only", false)):
		return "SKITARII MARSHAL" in upper_kw or slug == "skitarii-marshal"
	if bool(rec.get("skitarii_only", false)):
		return "SKITARII" in upper_kw
	return true

static func _upper_keywords(keywords: Array) -> Array[String]:
	var out: Array[String] = []
	for kw: Variant in keywords:
		out.append(str(kw).strip_edges().to_upper())
	return out

static func _unit_is_admech(unit: Dictionary) -> bool:
	if str(unit.get("definition_id", "")).begins_with(DEFINITION_PREFIX):
		return true
	return "ADEPTUS MECHANICUS" in _upper_keywords(unit.get("keywords", []))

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

static func _squad_is_admech(state: Dictionary, squad: int) -> bool:
	for u: Dictionary in _squad_units(state, squad, false):
		if _unit_is_admech(u):
			return true
	return false

static func is_faction_player(state: Dictionary, owner: int) -> bool:
	for id_var: Variant in state.get("units", {}):
		var u: Dictionary = state.units[id_var]
		if int(u.get("owner", -1)) == owner and _unit_is_admech(u):
			return true
	return false

static func enable(state: Dictionary, detachments: Variant = {1: DETACHMENT_ID, 2: DETACHMENT_ID}) -> void:
	var det_map: Dictionary = detachments if detachments is Dictionary else {1: str(detachments), 2: str(detachments)}
	state["adeptus_mechanicus"] = {
		"enabled": true,
		"detachments": det_map,
		"imperatives": {1: "protector", 2: "protector"},
	}
	Capabilities.admit(state, "doctrina-imperatives", ID)
	Capabilities.admit(state, "rad-zone-corps", ID)
	if "skitarii-hunter-cohort" in det_map.values():
		Capabilities.admit(state, "skitarii-hunter-cohort", ID)
	for sq_var: Variant in state.get("squads", {}):
		var sq := int(sq_var)
		if _squad_is_admech(state, sq):
			Capabilities.admit_squad(state, sq, "doctrina-imperatives")

static func enabled(state: Dictionary) -> bool:
	return state.get("adeptus_mechanicus", {}).get("enabled", false)

static func detachment_for(state: Dictionary, owner: int) -> String:
	return str(state.get("adeptus_mechanicus", {}).get("detachments", {}).get(owner, DETACHMENT_ID))

static func select_imperative(state: Dictionary, owner: int, imperative: String) -> Dictionary:
	if not enabled(state) or imperative not in ["protector", "conqueror"]:
		return {"error": "Imperative must be 'protector' or 'conqueror'."}
	state.adeptus_mechanicus.imperatives[owner] = imperative
	return {"ok": true, "imperative": imperative}

static func active_imperative(state: Dictionary, owner: int) -> String:
	return str(state.get("adeptus_mechanicus", {}).get("imperatives", {}).get(owner, ""))

static func _near_admech_battleline(state: Dictionary, owner: int, squad: int) -> bool:
	var units := _squad_units(state, squad, true)
	for u: Dictionary in units:
		if "BATTLELINE" in _upper_keywords(u.get("keywords", [])):
			return true
	for id_var: Variant in state.get("units", {}):
		var bl: Dictionary = state.units[id_var]
		if int(bl.get("owner", -1)) != owner or int(bl.get("wounds", 0)) <= 0:
			continue
		if _unit_is_admech(bl) and "BATTLELINE" in _upper_keywords(bl.get("keywords", [])):
			for u: Dictionary in units:
				if u.position.distance_to(bl.position) <= 6.0 + float(u.get("base_radius_inches", 0.5)) + float(bl.get("base_radius_inches", 0.5)):
					return true
	return false

static func hit_bonus(state: Dictionary, squad: int, _model_id: int, _target_squad: int, melee: bool) -> int:
	if not enabled(state) or not _squad_is_admech(state, squad):
		return 0
	var imp := active_imperative(state, _squad_owner(state, squad))
	if not melee and imp == "protector":
		return 1
	if melee and imp == "conqueror":
		return 1
	return 0

static func defender_hit_modifier(state: Dictionary, target_squad: int, melee: bool) -> int:
	if not enabled(state) or not melee or not _squad_is_admech(state, target_squad):
		return 0
	var owner := _squad_owner(state, target_squad)
	if active_imperative(state, owner) == "protector" and _near_admech_battleline(state, owner, target_squad):
		return -1
	return 0

static func unit_has_stealth(state: Dictionary, target_squad: int) -> bool:
	if not enabled(state):
		return false
	var owner := _squad_owner(state, target_squad)
	var is_shc := detachment_for(state, owner) == "skitarii-hunter-cohort"
	for u: Dictionary in _squad_units(state, target_squad, true):
		if str(u.get("enhancement_id", "")) == "malphonic-susurrus":
			return true
		if is_shc:
			var kw := _upper_keywords(u.get("keywords", []))
			var slug := str(u.get("definition_id", "")).get_slice(":", 3)
			if ("SKITARII" in kw and ("INFANTRY" in kw or "MOUNTED" in kw)) or "IRONSTRIDER BALLISTARII" in kw or slug == "ironstrider-ballistarii":
				return true
	return false

static func apply_weapon_bonuses(state: Dictionary, squad: int, model_id: int, _target_squad: int, melee: bool, profile: Dictionary) -> void:
	if not enabled(state) or not _squad_is_admech(state, squad):
		return
	var owner := _squad_owner(state, squad)
	var imp := active_imperative(state, owner)
	var kws: Dictionary = profile.get("keywords", {})
	if not melee and imp == "protector":
		kws["heavy"] = true
	elif not melee and imp == "conqueror":
		kws["assault"] = true
	if imp == "conqueror" and _near_admech_battleline(state, owner, squad):
		profile["ap"] = int(profile.get("ap", 0)) - 1
	var u: Dictionary = state.get("units", {}).get(model_id, {})
	if not melee and str(u.get("enhancement_id", "")) == "autoclavic-denunciation":
		kws["anti-infantry"] = 2
		kws["anti-monster"] = 4
	profile["keywords"] = kws
