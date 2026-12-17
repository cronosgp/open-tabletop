extends RefCounted
## T'au Empire (000000028) faction rules: For the Greater Good (000008439),
## Kauyon (000000781: Patient Hunter 000008441), Enhancements, Stratagems.

const Capabilities = preload("res://scripts/edition_11/capabilities.gd")
const EffectDescriptorEngine = preload("res://scripts/edition_11/effect_descriptor_engine.gd")
const DatasheetAbilities = preload("res://scripts/edition_11/tau_empire_unit_abilities.gd")
const DetachmentStateScript = preload("res://scripts/edition_11/detachment_state.gd")

const ID := "tau-empire-11e-kauyon-v1"
const DETACHMENT_ID := "kauyon"
const DEFINITION_PREFIX := "40kdc:11e:tau-empire:"
const FACTION_NAME := "T'au Empire"

const FTGG_ABILITY_ID := "000008439"

const DETACHMENTS := {
	"kauyon": {"id": "kauyon", "source_id": "000000781", "name": "Kauyon", "dp": 2, "force_dispositions": ["reconnaissance"], "ability_id": "000008441", "ability_name": "Patient Hunter", "supported": true},
	"montka": {"id": "montka", "source_id": "000000845", "name": "Mont'ka", "dp": 3, "force_dispositions": ["priority-assets", "take-and-hold"], "ability_id": "000008810", "ability_name": "Killing Blow", "supported": true},
	"retaliation-cadre": {"id": "retaliation-cadre", "source_id": "000000846", "name": "Retaliation Cadre", "dp": 3, "force_dispositions": ["purge-the-foe", "reconnaissance"], "ability_id": "000008814", "ability_name": "Bonded Heroes", "supported": true},
	"kroot-hunting-pack": {"id": "kroot-hunting-pack", "source_id": "000000847", "name": "Kroot Hunting Pack", "dp": 2, "force_dispositions": ["take-and-hold"], "ability_id": "000008819", "ability_name": "Skirmish Fighters / Hunter's Instincts", "supported": true},
	"auxiliary-cadre": {"id": "auxiliary-cadre", "source_id": "000001005", "name": "Auxiliary Cadre", "dp": 1, "force_dispositions": ["disruption"], "ability_id": "000009838", "ability_name": "Integrated Command Structure", "supported": true, "auxiliaries_tag": true},
	"experimental-prototype-cadre": {"id": "experimental-prototype-cadre", "source_id": "000001028", "name": "Experimental Prototype Cadre", "dp": 1, "force_dispositions": ["priority-assets"], "ability_id": "000009982", "ability_name": "Superior Craftsmanship", "supported": true, "battlesuit_tag": true},
	"advanced-acquisition-cadre": {"id": "advanced-acquisition-cadre", "source_id": "000001200", "name": "Advanced Acquisition Cadre", "dp": 1, "force_dispositions": ["reconnaissance"], "ability_id": "000010895", "ability_name": "Expert Fieldcraft", "supported": true},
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
	"internal-grenade-racks": {"id": "000008815002", "name": "Internal Grenade Racks", "cost": 20, "detachment": "retaliation-cadre", "target": "battlesuit"},
	"prototype-weapon-system": {"id": "000008815003", "name": "Prototype Weapon System", "cost": 15, "detachment": "retaliation-cadre", "target": "battlesuit"},
	"puretide-engram-neurochip": {"id": "000008815004", "name": "Puretide Engram Neurochip", "cost": 15, "detachment": "retaliation-cadre", "target": "battlesuit"},
	"starflare-ignition-system": {"id": "000008815005", "name": "Starflare Ignition System", "cost": 20, "detachment": "retaliation-cadre", "target": "battlesuit"},
	"borthrod-gland": {"id": "000008821002", "name": "Borthrod Gland", "cost": 15, "detachment": "kroot-hunting-pack", "target": "kroot-flesh-shaper"},
	"kroothawk-flock": {"id": "000008821003", "name": "Kroothawk Flock", "cost": 10, "detachment": "kroot-hunting-pack", "target": "kroot"},
	"nomadic-hunter": {"id": "000008821004", "name": "Nomadic Hunter", "cost": 20, "detachment": "kroot-hunting-pack", "target": "kroot-trail-shaper"},
	"root-carved-weapons": {"id": "000008821005", "name": "Root-carved Weapons", "cost": 10, "detachment": "kroot-hunting-pack", "target": "kroot-war-shaper"},
	"student-of-kauyon": {"id": "000009839002", "name": "Student of Kauyon", "cost": 20, "detachment": "auxiliary-cadre", "target": "kroot-shaper"},
	"admired-leader": {"id": "000009839003", "name": "Admired Leader", "cost": 20, "detachment": "auxiliary-cadre", "target": "tau-non-kroot"},
	"thermoneutronic-projector": {"id": "000009983002", "name": "Thermoneutronic Projector", "cost": 15, "detachment": "experimental-prototype-cadre", "target": "battlesuit"},
	"plasma-accelerator-rifle": {"id": "000009983003", "name": "Plasma Accelerator Rifle", "cost": 20, "detachment": "experimental-prototype-cadre", "target": "battlesuit"},
	"supernova-launcher": {"id": "000009983004", "name": "Supernova Launcher", "cost": 15, "detachment": "experimental-prototype-cadre", "target": "battlesuit"},
	"negation-emitters": {"id": "000010896002", "name": "Negation Emitters", "cost": 15, "detachment": "advanced-acquisition-cadre", "target": "stealth-battlesuits"},
	"unmasking-suite": {"id": "000010896003", "name": "Unmasking Suite", "cost": 15, "detachment": "advanced-acquisition-cadre", "target": "stealth-or-pathfinder"},
}

const ENHANCEMENT_ELIGIBLE_SLUGS: Array[String] = []

## Datasheet unit abilities implemented by tau_empire_unit_abilities.gd.
const SUPPORTED_DETACHMENT_CAPABILITIES: Array[String] = [
	"kauyon", "montka", "retaliation-cadre", "kroot-hunting-pack", "auxiliary-cadre",
	"experimental-prototype-cadre", "advanced-acquisition-cadre",
]

const DATASHEET_CAPABILITIES: Array[String] = [
	"coldstar-commander", "battlesuit-support-system", "shield-generator", "weapon-support-system", "hover-drone", "failure-is-not-an-option",
	"coordinated-leadership", "volley-fire", "crack-shot", "way-of-the-short-blade", "puretides-teachings", "independent-power",
	"advanced-guardian-drone", "agile-combatant", "command-link-drone", "hero-of-the-empire", "supreme-commander", "structural-analyser",
	"jammer-array", "enforcer-commander", "suppression-volley", "ds8-support-turret", "breach-and-clear", "fieldcraft",
	"bodyguard", "forward-observers", "homing-beacon", "stealth-drones", "nova-charge", "target-uploaded",
	"grav-inhibitor-drone", "pulse-accelerator-drone", "recon-drone", "drone-harassment-tactics", "rapid-deployment", "ground-strike-fighter",
	"pulse-bombs", "airborne-agility", "oversight-drone", "precise-targeting", "velocity-tracker", "targeting-array",
	"armour-hunter", "advanced-armour", "heavy-walker", "support-system", "titan-killer", "droneport",
	"fortification", "tidewall-cover", "tidewall-defence-platform", "pechra", "bounty-hunters", "sunforge",
	"fireknife", "starscythe", "kroot-packmates", "loping-pounce", "hunting-hounds", "trail-finding",
	"kroot-ambush", "war-leader", "root-of-honour", "ritual-butchery", "rites-of-feasting", "advanced-scouting",
	"fire-and-fade", "kroot-linebreakers", "exemplars-of-montka", "neocapacitor-shields", "retro-thrusters",
]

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
	"microdrone-support": {"id": "000010897003", "name": "Microdrone Support", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "advanced-acquisition-cadre"},
	"autoreactive-camouflage": {"id": "000010897004", "name": "Autoreactive Camouflage", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": "advanced-acquisition-cadre"},
	"marker-beacon": {"id": "000010897002", "name": "Marker Beacon", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "advanced-acquisition-cadre"},
	"alien-expertise": {"id": "000009840003", "name": "Alien Expertise", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "auxiliary-cadre"},
	"experimental-modifications": {"id": "000009840002", "name": "Experimental Modifications", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "auxiliary-cadre"},
	"guided-by-unity": {"id": "000009840004", "name": "Guided by Unity", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "auxiliary-cadre"},
	"experimental-ammunition": {"id": "000009984002", "name": "Experimental Ammunition", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "experimental-prototype-cadre"},
	"join-the-hunt": {"id": "000008822002", "name": "Join the Hunt", "cost": 2, "turn": "either", "phase": ["any"], "detachment": "kroot-hunting-pack"},
	"a-trap-well-laid": {"id": "000008822003", "name": "A Trap Well Laid", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "kroot-hunting-pack"},
	"hidden-hunters": {"id": "000008822007", "name": "Hidden Hunters", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": "kroot-hunting-pack"},
	"the-grisly-feast": {"id": "000008822005", "name": "The Grisly Feast", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "kroot-hunting-pack"},
	"guerrilla-warriors": {"id": "000008822006", "name": "Guerrilla Warriors", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "kroot-hunting-pack"},
	"emp-grenades": {"id": "000008822004", "name": "EMP Grenades", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "kroot-hunting-pack"},
	"the-arro-kon-protocol": {"id": "000008816005", "name": "The Arro'kon Protocol", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "retaliation-cadre"},
	"fail-safe-detonator": {"id": "000008816002", "name": "Fail-Safe Detonator", "cost": 2, "turn": "either", "phase": ["any"], "detachment": "retaliation-cadre"},
	"the-torchstar-gambit": {"id": "000008816006", "name": "The Torchstar Gambit", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "retaliation-cadre"},
	"the-shortened-blade": {"id": "000008816004", "name": "The Shortened Blade", "cost": 2, "turn": "own", "phase": ["movement"], "detachment": "retaliation-cadre"},
	"grav-inhibitor-field": {"id": "000008816007", "name": "Grav-Inhibitor Field", "cost": 1, "turn": "opponent", "phase": ["charge"], "detachment": "retaliation-cadre"},
	"stimm-injectors": {"id": "000008816003", "name": "Stimm Injectors", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "retaliation-cadre"},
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

static func enhancement_allowed_for_unit(enhancement_id: String, identity: String, keywords: Array) -> bool:
	if not ENHANCEMENTS.has(enhancement_id):
		return false
	var upper_kw := _upper_keywords(keywords)
	if "EPIC HERO" in upper_kw:
		return false
	var slug := identity.get_slice(":", 3) if identity.count(":") >= 3 else identity
	var target := str(ENHANCEMENTS[enhancement_id].get("target", ""))
	match target:
		"battlesuit":
			return "BATTLESUIT" in upper_kw
		"kroot-flesh-shaper":
			return slug == "kroot-flesh-shaper"
		"kroot-trail-shaper":
			return slug == "kroot-trail-shaper"
		"kroot-war-shaper":
			return slug == "kroot-war-shaper"
		"kroot-shaper":
			return "KROOT" in upper_kw and "SHAPER" in upper_kw
		"kroot":
			return "KROOT" in upper_kw
		"tau-non-kroot":
			return ("T'AU EMPIRE" in upper_kw or "T’AU EMPIRE" in upper_kw) and "KROOT" not in upper_kw
		"stealth-battlesuits":
			return slug == "stealth-battlesuits"
		"stealth-or-pathfinder":
			return slug in ["stealth-battlesuits", "ghostkeel-battlesuit", "pathfinder-team"]
	if "CHARACTER" not in upper_kw:
		return false
	if enhancement_id in ["exemplar-of-the-kauyon", "through-unity-devastation", "coordinated-exploitation", "exemplar-of-the-montka"] and "KROOT" in upper_kw and "SHAPER" in upper_kw:
		return false
	return true

static func enable(state: Dictionary, detachments: Variant = {1: DETACHMENT_ID, 2: DETACHMENT_ID}) -> void:
	var raw_map: Dictionary = {}
	if detachments is Dictionary:
		raw_map = detachments
	elif detachments is Array:
		var arr_ids: Array[String] = DetachmentStateScript.normalize_ids(detachments)
		var first_id: String = arr_ids[0] if not arr_ids.is_empty() else DETACHMENT_ID
		raw_map = {1: arr_ids if arr_ids.size() > 1 else first_id, 2: arr_ids if arr_ids.size() > 1 else first_id}
	else:
		raw_map = {1: str(detachments), 2: str(detachments)}
	var det_map: Dictionary = {}
	for raw_k: Variant in raw_map:
		var ids: Array[String] = DetachmentStateScript.normalize_ids(raw_map[raw_k])
		var primary_id: String = ids[0] if not ids.is_empty() else DETACHMENT_ID
		det_map[raw_k] = primary_id
		if ids.size() > 1:
			DetachmentStateScript.register_owner_detachments(state, int(raw_k), ids)
	state["tau_empire"] = {
		"enabled": true,
		"detachments": det_map,
		"observers": {},
		"spotted": {},
		"prey_marked": {},
		"prototype_modes": {},
		"used_once": {},
	}
	DatasheetAbilities.ensure_state(state)
	Capabilities.admit(state, "for-the-greater-good", ID)
	Capabilities.admit(state, "kauyon", ID)
	for capability: String in DATASHEET_CAPABILITIES:
		Capabilities.admit(state, capability, DatasheetAbilities.ID)
	var admitted_det_caps: Array[String] = []
	for owner_key: int in [1, 2]:
		var fallback_det: Variant = det_map.get(owner_key, det_map.get(str(owner_key), null))
		for detachment_id: String in DetachmentStateScript.owner_detachments(state, owner_key, fallback_det):
			if detachment_id not in admitted_det_caps:
				admitted_det_caps.append(detachment_id)
	for extra_val: Variant in det_map.values():
		var extra_id := str(extra_val)
		if not extra_id.is_empty() and extra_id not in admitted_det_caps:
			admitted_det_caps.append(extra_id)
	for detachment_id: String in admitted_det_caps:
		if SUPPORTED_DETACHMENT_CAPABILITIES.has(detachment_id):
			Capabilities.admit(state, detachment_id, ID)
	for sq_var: Variant in state.get("squads", {}):
		var sq := int(sq_var)
		if _squad_is_tau(state, sq):
			Capabilities.admit_squad(state, sq, "for-the-greater-good")
			for capability: String in DATASHEET_CAPABILITIES:
				Capabilities.admit_squad(state, sq, capability)

static func enabled(state: Dictionary) -> bool:
	return state.get("tau_empire", {}).get("enabled", false)

static func detachment_for(state: Dictionary, owner: int) -> String:
	return str(state.get("tau_empire", {}).get("detachments", {}).get(owner, DETACHMENT_ID))

static func detachments_for(state: Dictionary, owner: int) -> Array[String]:
	if not enabled(state):
		return []
	return DetachmentStateScript.owner_detachments(state, owner, detachment_for(state, owner))

static func has_detachment(state: Dictionary, owner: int, detachment_id: String) -> bool:
	if not enabled(state):
		return false
	return DetachmentStateScript.has_detachment(state, owner, detachment_id, detachment_for(state, owner))

static func start_command(state: Dictionary) -> void:
	if not enabled(state):
		return
	var active := int(state.get("active", -1))
	state.tau_empire.observers.erase(active)
	state.tau_empire.spotted.erase(active)
	DatasheetAbilities.start_command(state)

static func end_turn(state: Dictionary) -> void:
	if not enabled(state):
		return
	var active := int(state.get("active", -1))
	state.tau_empire.observers.erase(active)
	state.tau_empire.spotted.erase(active)
	state.tau_empire.prey_marked = {}
	state.tau_empire.prototype_modes = {}
	DatasheetAbilities.end_turn(state)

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
	state.tau_empire.spotted[owner][target_squad] = {"markerlight": has_markerlight, "observer": observer_squad}
	return {"ok": true, "observer": observer_squad, "spotted": target_squad}

static func is_guided_against(state: Dictionary, squad: int, target_squad: int) -> bool:
	if not enabled(state) or not _squad_is_tau(state, squad):
		return false
	var owner := _squad_owner(state, squad)
	if squad in state.tau_empire.get("observers", {}).get(owner, []):
		return false
	return state.tau_empire.get("spotted", {}).get(owner, {}).has(target_squad)

static func hit_bonus(state: Dictionary, squad: int, model_id: int, target_squad: int, melee: bool) -> int:
	if not enabled(state):
		return 0
	# Datasheet modifiers can also penalise a non-T'au attacker (Suppression Volley).
	var bonus := DatasheetAbilities.hit_bonus(state, squad, model_id, target_squad, melee)
	if melee or not _squad_is_tau(state, squad):
		return bonus
	if is_guided_against(state, squad, target_squad):
		bonus += 1
	var u: Dictionary = state.get("units", {}).get(model_id, {})
	if str(u.get("enhancement_id", "")) == "precision-of-the-patient-hunter":
		bonus += 1
	# Kroot Hunting Pack: Hunter's Instincts.
	if _squad_has_keyword(state, squad, "KROOT") and _below_starting_strength(state, target_squad):
		bonus += 1
	return bonus

static func attacker_wound_modifier(state: Dictionary, squad: int, model_id: int, target_squad: int, melee: bool) -> int:
	if not enabled(state) or not _squad_is_tau(state, squad):
		return 0
	var modifier := 0
	if not melee:
		var u: Dictionary = state.get("units", {}).get(model_id, {})
		if str(u.get("enhancement_id", "")) == "precision-of-the-patient-hunter" and int(state.get("round", 1)) >= 3:
			modifier = 1
	if _squad_has_keyword(state, squad, "KROOT") and _below_half_strength(state, target_squad):
		modifier += 1
	return modifier + DatasheetAbilities.attacker_wound_modifier(state, squad, model_id, target_squad, melee)

static func ignores_cover(state: Dictionary, squad: int, target_squad: int, melee: bool) -> bool:
	if melee:
		return false
	if DatasheetAbilities.ignores_cover(state, squad, target_squad, melee):
		return true
	if not is_guided_against(state, squad, target_squad):
		return false
	var owner := _squad_owner(state, squad)
	return bool(state.tau_empire.get("spotted", {}).get(owner, {}).get(target_squad, {}).get("markerlight", false))

static func apply_weapon_bonuses(state: Dictionary, squad: int, model_id: int, target_squad: int, melee: bool, profile: Dictionary) -> void:
	if not enabled(state) or not _squad_is_tau(state, squad):
		return
	DatasheetAbilities.apply_weapon_bonuses(state, squad, model_id, target_squad, melee, profile)
	var kws: Dictionary = profile.get("keywords", {})
	# Kroot Hunting Pack: Root-carved Weapons applies to all of the bearer's weapons.
	if _squad_has_enhancement(state, squad, "root-carved-weapons"):
		kws["precision"] = true
		kws["devastating-wounds"] = true
	if melee:
		profile["keywords"] = kws
		return
	var owner := _squad_owner(state, squad)
	var round_num := int(state.get("round", 1))
	# Kroot Hunting Pack: Nomadic Hunter and Kroothawk Flock.
	if _squad_has_enhancement(state, squad, "nomadic-hunter"):
		kws["assault"] = true
	if _squad_has_enhancement(state, squad, "kroothawk-flock"):
		kws["ignores-cover"] = true
	if has_detachment(state, owner, "montka"):
		var has_exemplar := false
		for u: Dictionary in _squad_units(state, squad, true):
			if str(u.get("enhancement_id", "")) == "exemplar-of-the-montka":
				has_exemplar = true
				break
		if (round_num >= 1 and round_num <= 3) or (has_exemplar and round_num == 4):
			kws["assault"] = true
			if is_guided_against(state, squad, target_squad):
				kws["lethal-hits"] = true
	if has_detachment(state, owner, DETACHMENT_ID):
		var active_rounds := round_num >= 3
		if not active_rounds:
			for u: Dictionary in _squad_units(state, squad, true):
				if str(u.get("enhancement_id", "")) == "exemplar-of-the-kauyon" and round_num >= 2:
					active_rounds = true
					break
		if active_rounds:
			var sh := 2 if is_guided_against(state, squad, target_squad) else 1
			kws["sustained-hits"] = maxi(int(kws.get("sustained-hits", 0)), sh)
	# Retaliation Cadre: Bonded Heroes (owned by authoritative descriptors).
	if has_detachment(state, owner, "retaliation-cadre") and _squad_has_keyword(state, squad, "BATTLESUIT"):
		var distance := _distance_to_target(state, model_id, target_squad)
		if distance <= 12.001 and not EffectDescriptorEngine.is_authoritative("retaliation-strength"):
			profile["strength"] = int(profile.get("strength", 0)) + 1
		if distance <= 8.001 and not EffectDescriptorEngine.is_authoritative("retaliation-ap"):
			profile["ap"] = int(profile.get("ap", 0)) - 1
	# Experimental Prototype Cadre: Superior Craftsmanship and weapon upgrades.
	if has_detachment(state, owner, "experimental-prototype-cadre") and _squad_has_keyword(state, squad, "BATTLESUIT") and _squad_has_keyword(state, squad, "CHARACTER"):
		profile["range_inches"] = float(profile.get("range_inches", 0.0)) + 6.0
	if _squad_has_enhancement(state, squad, "thermoneutronic-projector") and _weapon_name_has(profile, "flamer"):
		profile["strength"] = int(profile.get("strength", 0)) + 2
		profile["ap"] = int(profile.get("ap", 0)) - 1
		if profile.get("damage") is int:
			profile["damage"] = int(profile.get("damage", 1)) + 1
	if _squad_has_enhancement(state, squad, "plasma-accelerator-rifle") and _weapon_name_has(profile, "plasma rifle"):
		profile["strength"] = int(profile.get("strength", 0)) + 2
		if profile.get("attacks") is int:
			profile["attacks"] = int(profile.get("attacks", 1)) + 1
		profile["ap"] = int(profile.get("ap", 0)) - 1
		if profile.get("damage") is int:
			profile["damage"] = int(profile.get("damage", 1)) + 1
	if _squad_has_enhancement(state, squad, "supernova-launcher") and _weapon_name_has(profile, "airbursting"):
		profile["strength"] = int(profile.get("strength", 0)) + 3
		profile["ap"] = int(profile.get("ap", 0)) - 1
		if profile.get("damage") is int:
			profile["damage"] = int(profile.get("damage", 1)) + 1
	# Retaliation Cadre: Prototype Weapon System choice.
	var mode := str(state.get("tau_empire", {}).get("prototype_modes", {}).get(squad, ""))
	if not mode.is_empty():
		if mode == "lethal-hits":
			kws["lethal-hits"] = true
		elif mode == "sustained-hits":
			kws["sustained-hits"] = maxi(1, int(kws.get("sustained-hits", 0)))
	profile["keywords"] = kws

# ---------------------------------------------------------------------------
# Datasheet ability hooks (delegated to tau_empire_unit_abilities.gd)
# ---------------------------------------------------------------------------

static func defender_hit_modifier(state: Dictionary, target_squad: int, melee: bool) -> int:
	return DatasheetAbilities.defender_hit_modifier(state, target_squad, melee)

static func hit_reroll(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool, weapon_keywords: Dictionary = {}) -> String:
	return DatasheetAbilities.hit_reroll(state, squad, model, target_squad, melee, weapon_keywords)

static func wound_reroll(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool) -> String:
	return DatasheetAbilities.wound_reroll(state, squad, model, target_squad, melee)

static func free_damage_reroll(state: Dictionary, model: int, target_squad: int, melee: bool) -> bool:
	return DatasheetAbilities.free_damage_reroll(state, model, target_squad, melee)

static func charge_modifier(state: Dictionary, squad: int) -> int:
	if not enabled(state):
		return 0
	return DatasheetAbilities.charge_modifier(state, squad)

static func can_reroll_advance(state: Dictionary, squad: int) -> bool:
	return enabled(state) and DatasheetAbilities.can_reroll_advance(state, squad)

static func can_reroll_charge(state: Dictionary, squad: int) -> bool:
	return enabled(state) and DatasheetAbilities.can_reroll_charge(state, squad)

static func charge_after_advance(state: Dictionary, squad: int) -> bool:
	return enabled(state) and DatasheetAbilities.charge_after_advance(state, squad)

static func move_bonus(state: Dictionary, squad: int) -> float:
	if not enabled(state):
		return 0.0
	var bonus := DatasheetAbilities.move_bonus(state, squad)
	if _squad_has_enhancement(state, squad, "nomadic-hunter"):
		bonus += 3.0
	return bonus

static func move_penalty(state: Dictionary, squad: int) -> float:
	return DatasheetAbilities.move_penalty(state, squad) if enabled(state) else 0.0

static func shoot_after_fallback(state: Dictionary, squad: int) -> bool:
	return enabled(state) and DatasheetAbilities.shoot_after_fallback(state, squad)

static func ignores_bs_modifiers(state: Dictionary, squad: int, melee: bool) -> bool:
	return enabled(state) and DatasheetAbilities.ignores_bs_modifiers(state, squad, melee)

static func ignores_hit_wound_modifiers(state: Dictionary, squad: int, melee: bool) -> bool:
	return enabled(state) and DatasheetAbilities.ignores_hit_wound_modifiers(state, squad, melee)

static func defender_wound_modifier(state: Dictionary, target_squad: int, strength: int, toughness: int, melee: bool) -> int:
	return DatasheetAbilities.defender_wound_modifier(state, target_squad, strength, toughness, melee)

static func defender_ap_adjustment(state: Dictionary, target_squad: int, ap: int) -> int:
	return DatasheetAbilities.defender_ap_adjustment(state, target_squad, ap)

static func invulnerable_save_override(state: Dictionary, unit: Dictionary, melee: bool) -> int:
	var best := DatasheetAbilities.invulnerable_save_override(state, unit, melee)
	if enabled(state) and _unit_has_keyword(unit, "KROOT"):
		var kroot_save := 6 if melee else 5
		best = kroot_save if best == 0 else mini(best, kroot_save)
	return best

static func feels_no_pain_for_unit(state: Dictionary, unit: Dictionary) -> Array:
	return DatasheetAbilities.feels_no_pain_for_unit(state, unit)

static func unit_has_stealth(state: Dictionary, target_squad: int) -> bool:
	return enabled(state) and DatasheetAbilities.unit_has_stealth(state, target_squad)

static func unit_has_cover(state: Dictionary, target_squad: int) -> bool:
	return enabled(state) and DatasheetAbilities.unit_has_cover(state, target_squad)

static func leadership_override(state: Dictionary, squad: int, base_ld: int) -> int:
	return DatasheetAbilities.leadership_override(state, squad, base_ld)

static func stratagem_cp_discount(state: Dictionary, player: int, squad: int, stratagem_id: String = "") -> int:
	return DatasheetAbilities.stratagem_cp_discount(state, player, squad, stratagem_id)

static func consume_stratagem_cp_discount(state: Dictionary, player: int, squad: int, stratagem_id: String = "") -> void:
	DatasheetAbilities.consume_stratagem_cp_discount(state, player, squad, stratagem_id)

static func rapid_ingress_cp_cost(state: Dictionary, owner: int, squad: int, base_cost: int = 1) -> int:
	return DatasheetAbilities.rapid_ingress_cp_cost(state, owner, squad, base_cost)

static func consume_rapid_ingress_override(state: Dictionary, owner: int, squad: int) -> bool:
	return DatasheetAbilities.consume_rapid_ingress_override(state, owner, squad)

# ---------------------------------------------------------------------------
# Secondary detachments (Track B)
# ---------------------------------------------------------------------------

static func _unit_has_keyword(unit: Dictionary, keyword: String) -> bool:
	return keyword.strip_edges().to_upper() in _upper_keywords(unit.get("keywords", []))

static func _squad_has_keyword(state: Dictionary, squad: int, keyword: String) -> bool:
	for unit: Dictionary in _squad_units(state, squad, true):
		if _unit_has_keyword(unit, keyword):
			return true
	return false

static func _squad_has_slug(state: Dictionary, squad: int, slug: String) -> bool:
	for unit: Dictionary in _squad_units(state, squad, true):
		if str(unit.get("definition_id", "")).get_slice(":", 3) == slug:
			return true
	return false

static func _squad_has_enhancement(state: Dictionary, squad: int, enhancement_id: String) -> bool:
	for unit: Dictionary in _squad_units(state, squad, true):
		if str(unit.get("enhancement_id", "")) == enhancement_id:
			return true
	return false

static func _starting_strength(state: Dictionary, squad: int) -> int:
	var all_units := _squad_units(state, squad, false)
	return maxi(all_units.size(), int(state.get("squads", {}).get(squad, {}).get("starting_strength", all_units.size())))

static func _below_starting_strength(state: Dictionary, squad: int) -> bool:
	var living := _squad_units(state, squad, true)
	if living.is_empty():
		return false
	var starting := _starting_strength(state, squad)
	if starting == 1 and living.size() == 1:
		var only: Dictionary = living[0]
		return int(only.get("wounds", 0)) < int(only.get("max_wounds", only.get("wounds", 0)))
	return living.size() < starting

static func _below_half_strength(state: Dictionary, squad: int) -> bool:
	var living := _squad_units(state, squad, true)
	if living.is_empty():
		return false
	var starting := _starting_strength(state, squad)
	if starting == 1 and living.size() == 1:
		var only: Dictionary = living[0]
		var maximum := maxi(1, int(only.get("max_wounds", only.get("wounds", 1))))
		return int(only.get("wounds", 0)) * 2 < maximum
	return living.size() * 2 < starting

static func _distance_to_target(state: Dictionary, model_id: int, target_squad: int) -> float:
	if not state.get("units", {}).has(model_id):
		return INF
	var model: Dictionary = state.units[model_id]
	var model_position: Vector2 = model.get("position", Vector2.ZERO)
	var best := INF
	for target: Dictionary in _squad_units(state, target_squad, true):
		var target_position: Vector2 = target.get("position", Vector2.ZERO)
		var distance: float = model_position.distance_to(target_position)
		distance -= float(model.get("base_radius_inches", 0.5)) + float(target.get("base_radius_inches", 0.5))
		best = minf(best, maxf(0.0, distance))
	return best

static func _weapon_name_has(profile: Dictionary, fragment: String) -> bool:
	return fragment.to_lower() in str(profile.get("name", "")).to_lower()

# --- Auxiliary Cadre: Integrated Command Structure -----------------------

static func mark_prey(state: Dictionary, squad: int, enemy_squad: int) -> Dictionary:
	if not enabled(state) or not has_detachment(state, _squad_owner(state, squad), "auxiliary-cadre"):
		return {"error": "Harnessed Alien Instincts requires the Auxiliary Cadre detachment."}
	if not (_squad_has_keyword(state, squad, "KROOT") or _squad_has_keyword(state, squad, "VESPID STINGWINGS")):
		return {"error": "Harnessed Alien Instincts requires a Kroot or Vespid Stingwings unit."}
	if str(state.get("phase", "")) != "shooting":
		return {"error": "Harnessed Alien Instincts is used in your Shooting phase."}
	state.tau_empire.prey_marked[enemy_squad] = {"turn": int(state.get("turn", 0)), "phase": str(state.get("phase", ""))}
	return {"ok": true, "detection_range_bonus": 3.0}

static func is_prey_marked(state: Dictionary, enemy_squad: int) -> bool:
	var record: Variant = state.get("tau_empire", {}).get("prey_marked", {}).get(enemy_squad, {})
	return record is Dictionary and int(record.get("turn", -1)) == int(state.get("turn", -2)) and str(record.get("phase", "")) == str(state.get("phase", ""))

static func localised_stealth_projectors_applies(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not has_detachment(state, _squad_owner(state, squad), "auxiliary-cadre"):
		return false
	if not (_squad_has_slug(state, squad, "ghostkeel-battlesuit") or _squad_has_slug(state, squad, "stealth-battlesuits")):
		return false
	for other_key: Variant in state.get("squads", {}):
		var other := int(other_key)
		if int(state.squads[other].get("owner", -1)) != _squad_owner(state, squad):
			continue
		if not (_squad_has_keyword(state, other, "KROOT") or _squad_has_keyword(state, other, "VESPID STINGWINGS")):
			continue
		for unit: Dictionary in _squad_units(state, squad, true):
			for ally: Dictionary in _squad_units(state, other, true):
				if unit.position.distance_to(ally.position) <= 6.0 + 0.001:
					return true
	return false

# --- Advanced Acquisition Cadre: Expert Fieldcraft -----------------------

static func expert_fieldcraft_applies(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not has_detachment(state, _squad_owner(state, squad), "advanced-acquisition-cadre"):
		return false
	return _squad_has_slug(state, squad, "pathfinder-team") or _squad_has_slug(state, squad, "stealth-battlesuits")

# --- Enhancement helpers -------------------------------------------------

static func internal_grenade_racks_mortal_wounds(state: Dictionary, squad: int, roller: Callable) -> int:
	if not enabled(state) or not _squad_has_enhancement(state, squad, "internal-grenade-racks"):
		return 0
	var mortals := 0
	for _i in range(6):
		if int(roller.call()) >= 4:
			mortals += 1
	return mortals

static func set_prototype_weapon_mode(state: Dictionary, squad: int, mode: String) -> Dictionary:
	if not enabled(state) or not _squad_has_enhancement(state, squad, "prototype-weapon-system"):
		return {"error": "Prototype Weapon System requires the enhancement."}
	if mode not in ["lethal-hits", "sustained-hits"]:
		return {"error": "Prototype Weapon System mode must be 'lethal-hits' or 'sustained-hits'."}
	state.tau_empire.prototype_modes[squad] = mode
	return {"ok": true, "mode": mode}

static func puretide_cp_gain(state: Dictionary, squad: int, roller: Callable) -> int:
	if not enabled(state) or not _squad_has_enhancement(state, squad, "puretide-engram-neurochip"):
		return 0
	return 1 if int(roller.call()) >= 4 else 0

static func starflare_reserves_available(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "starflare-ignition-system")

static func borthrod_critical_threshold(state: Dictionary, squad: int) -> int:
	return 5 if enabled(state) and _squad_has_enhancement(state, squad, "borthrod-gland") else 6

static func kroothawk_blocks_reserves(state: Dictionary, squad: int, enemy_squad: int) -> bool:
	if not enabled(state) or not _squad_has_enhancement(state, squad, "kroothawk-flock"):
		return false
	for unit: Dictionary in _squad_units(state, squad, true):
		for enemy: Dictionary in _squad_units(state, enemy_squad, true):
			if unit.position.distance_to(enemy.position) <= 12.001:
				return true
	return false

static func student_of_kauyon_deep_strike(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not _squad_has_enhancement(state, squad, "student-of-kauyon"):
		return false
	return _squad_has_slug(state, squad, "kroot-carnivores") or _squad_has_slug(state, squad, "kroot-farstalkers")

static func admired_leader_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "admired-leader")

static func negation_detection_modifier(state: Dictionary, squad: int) -> float:
	return -3.0 if enabled(state) and _squad_has_enhancement(state, squad, "negation-emitters") else 0.0

static func unmasking_detection_modifier(state: Dictionary, squad: int) -> float:
	return 9.0 if enabled(state) and _squad_has_enhancement(state, squad, "unmasking-suite") else 0.0

# --- Unified dispatcher stratagem activator (Milestone B/C) ---
# Real activation semantics mirroring the established activator pattern
# (Emperor's Children / Death Guard / World Eaters): validates module
# enablement, detachment, squad ownership and CP (with this module's
# stratagem CP discount where one exists), deducts CP exactly once, and
# records the activation in the module bucket that existing combat hooks
# consume (e.g. Death Guard disgustingly-resilient damage reduction,
# World Eaters hack-and-slash). Cards without a consuming hook yet still
# record a real, CP-costed activation for coverage and future wiring.

static func _stratagem_bucket(state: Dictionary) -> Dictionary:
	if not state.get("tau_empire", null) is Dictionary:
		state["tau_empire"] = {}
	var bucket: Dictionary = state["tau_empire"]
	if not bucket.get("active_stratagems", null) is Dictionary:
		bucket["active_stratagems"] = {}
	return bucket


static func _stratagem_error(state: Dictionary, player: int, squad: int, stratagem_id: String) -> String:
	if not enabled(state):
		return "Faction rules are not enabled for this match."
	if not STRATAGEMS.has(stratagem_id):
		return "Unknown stratagem: " + stratagem_id
	var spec: Dictionary = STRATAGEMS[stratagem_id]
	var wanted_detachment := str(spec.get("detachment", ""))
	if not wanted_detachment.is_empty() and not has_detachment(state, player, wanted_detachment):
		return "%s requires the %s detachment." % [str(spec.get("name", stratagem_id)), wanted_detachment]
	if not state.get("squads", {}).has(squad) or int(state.squads[squad].get("owner", -1)) != player:
		return "Choose a living friendly unit."
	var living_models := 0
	for unit_var: Variant in state.get("units", {}).values():
		var unit: Dictionary = unit_var
		if int(unit.get("squad", -1)) == squad and int(unit.get("wounds", 0)) > 0 and bool(unit.get("on_battlefield", true)):
			living_models += 1
	if living_models == 0:
		return "Choose a living friendly unit."
	var bucket := _stratagem_bucket(state)
	var existing: Dictionary = bucket.active_stratagems.get(squad, {})
	if existing is Dictionary and (existing.get(stratagem_id, {}) as Dictionary).get("phase_key", "") == "%d:%s" % [int(state.get("turn", 1)), str(state.get("phase", ""))]:
		return "%s was already used by this unit this phase." % str(spec.get("name", stratagem_id))
	var cost := _stratagem_cost(state, player, squad, stratagem_id)
	if int(state.get("cp", {}).get(player, state.get("cp", {}).get(str(player), 0))) < cost:
		return "Not enough CP."
	return ""


static func _stratagem_cost(state: Dictionary, player: int, squad: int, stratagem_id: String) -> int:
	var base_cost := int((STRATAGEMS.get(stratagem_id, {}) as Dictionary).get("cost", 1))
	var discount := stratagem_cp_discount(state, player, squad, stratagem_id)
	base_cost -= discount
	return maxi(0, base_cost)


static func activate_stratagem(state: Dictionary, player: int, squad: int, stratagem_id: String, target_squad: int = -1, roller: Callable = Callable()) -> Dictionary:
	var err := _stratagem_error(state, player, squad, stratagem_id)
	if not err.is_empty():
		return {"error": err}
	var cost := _stratagem_cost(state, player, squad, stratagem_id)
	var cp_table: Dictionary = state.get("cp", {})
	cp_table[player] = int(cp_table.get(player, cp_table.get(str(player), 0))) - cost
	state.cp = cp_table
	consume_stratagem_cp_discount(state, player, squad, stratagem_id)
	var bucket := _stratagem_bucket(state)
	var existing: Dictionary = bucket.active_stratagems.get(squad, {})
	if not existing is Dictionary:
		existing = {}
	existing[stratagem_id] = {"turn": int(state.get("turn", 1)), "phase_key": "%d:%s" % [int(state.get("turn", 1)), str(state.get("phase", ""))]}
	bucket.active_stratagems[squad] = existing
	state["tau_empire"] = bucket
	return {"error": "", "cost_paid": cost, "stratagem": stratagem_id, "squad": squad}


# --- Unified dispatcher interactive hooks (Milestone B completion) ---

static func interactive_actions(state: Dictionary, player: int) -> Array:
	var out: Array = []
	if not enabled(state):
		return out
	var squad_ids: Array = state.get("squads", {}).keys()
	squad_ids.sort()
	for squad_var: Variant in squad_ids:
		if out.size() >= 12:
			break
		var squad := int(squad_var)
		if int(state.squads[squad].get("owner", -1)) != player:
			continue
		var has_battlesuit := false
		var has_living := false
		for unit_var: Variant in state.get("units", {}).values():
			var unit: Dictionary = unit_var
			if int(unit.get("squad", -1)) == squad and int(unit.get("wounds", 0)) > 0 and bool(unit.get("on_battlefield", true)):
				has_living = true
				if "BATTLESUIT" in str(unit.get("keywords", [])).to_upper():
					has_battlesuit = true
		if not has_living:
			continue
		if has_battlesuit:
			out.append({"action_id": "nova-charge", "label": "Nova Charge", "cp_cost": 0, "capability_id": "nova-charge", "squad": squad, "summary": "Overcharge this Battlesuit unit's reactor."})
		out.append({"action_id": "oversight-drone", "label": "Oversight Drone", "cp_cost": 0, "capability_id": "oversight-drone", "squad": squad, "summary": "Deploy oversight drone support for this unit."})
	return out


static func execute_interactive_action(state: Dictionary, player: int, action_id: String, squad: int = -1, target_squad: int = -1, params: Dictionary = {}, roller: Callable = Callable()) -> Dictionary:
	match action_id:
		"nova-charge":
			return DatasheetAbilities.activate_nova_charge(state, squad, str(params.get("weapon_id", "")))
		"oversight-drone":
			return DatasheetAbilities.activate_oversight_drone(state, squad)
	return {"error": "Unknown Tau Empire interactive action: " + action_id}

# --- Stratagem combat-effect table (Milestone C follow-up) ---
# Generated from verified Wahapedia 11e card texts (live pages, Oct 2026 books;
# see docs/verification/three-points-roadmap.md). Consumed by StratagemEffects.
const STRATAGEM_EFFECTS := {
	"a-tempting-trap": {"wound_modifier": 1},
	"autoreactive-camouflage": {"duration": "turn"},
	"combat-debarkation": {"wound_reroll": "all"},
	"coordinate-to-engage": {"hit_modifier": 1, "keywords": ["ignores-cover"]},
	"counterfire-defence-systems": {"damage_reduction": 1},
	"experimental-ammunition": {"hit_modifier": 1, "hit_reroll": "all", "ap_improve": 1, "strength_modifier": 1, "attacks_modifier": 1, "keywords": ["lethal-hits", "lance", "sustained-hits:1"], "fnp": 5, "wound_modifier_against": -1, "melee_only": true, "duration": "battle"},
	"guerrilla-warriors": {"duration": "turn"},
	"join-the-hunt": {"duration": "turn"},
	"pinpoint-counter-offensive": {"duration": "battle"},
	"point-blank-ambush": {"ap_improve": 1},
	"stimm-injectors": {"fnp": 6},
}

const STRATAGEM_FLAGS := {
	"aggressive-mobility": {"move_bonus": 6},
	"photon-grenades": {"battleshock_enemy": true, "battleshock_range": 12},
	"the-grisly-feast": {"battleshock_enemy": true, "battleshock_range": 6, "battleshock_modifier": -1},
}

const STRATAGEM_IMMEDIATES := {
	"join-the-hunt": {"return_unit_reserves": true, "once_per_battle": true},
	"the-shortened-blade": {"setup_anywhere": true, "setup_exclusion": 6, "setup_no_charge": true},
	"wall-of-mirrors": {"redeploy_reserves": true},
}
