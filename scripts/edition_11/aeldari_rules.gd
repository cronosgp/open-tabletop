extends RefCounted
## Aeldari (000000186) faction rules: Battle Focus & Disparate Paths,
## Warhost (000001017: Martial Grace 000009898), Enhancements, Stratagems.

const Capabilities = preload("res://scripts/edition_11/capabilities.gd")

const ID := "aeldari-11e-warhost-v1"
const DETACHMENT_ID := "warhost"
const DEFINITION_PREFIX := "40kdc:11e:aeldari:"
const FACTION_NAME := "Aeldari"

const DETACHMENTS := {
	"warhost": {"id": "warhost", "source_id": "000001017", "name": "Warhost", "dp": 2, "force_dispositions": ["reconnaissance"], "ability_id": "000009898", "ability_name": "Martial Grace", "supported": true},
	"armoured-warhost": {"id": "armoured-warhost", "source_id": "000000990", "name": "Armoured Warhost", "dp": 1, "force_dispositions": ["reconnaissance"], "ability_id": "000009768", "ability_name": "Skilled Crews", "supported": false},
	"windrider-host": {"id": "windrider-host", "source_id": "000001018", "name": "Windrider Host", "dp": 2, "force_dispositions": ["disruption"], "ability_id": "000009902", "ability_name": "Ride the Wind", "supported": true},
	"spirit-conclave": {"id": "spirit-conclave", "source_id": "000001019", "name": "Spirit Conclave", "dp": 2, "force_dispositions": ["take-and-hold"], "ability_id": "000009906", "ability_name": "Shepherds of the Dead", "supported": false},
	"guardian-battlehost": {"id": "guardian-battlehost", "source_id": "000001020", "name": "Guardian Battlehost", "dp": 2, "force_dispositions": ["take-and-hold"], "ability_id": "000009910", "ability_name": "Defend at All Costs", "supported": false},
	"ghosts-of-the-webway": {"id": "ghosts-of-the-webway", "source_id": "000001021", "name": "Ghosts of the Webway", "dp": 2, "force_dispositions": ["disruption"], "ability_id": "000009914", "ability_name": "Acrobatic Onslaught", "supported": false},
	"devoted-of-ynnead": {"id": "devoted-of-ynnead", "source_id": "000001022", "name": "Devoted of Ynnead", "dp": 2, "force_dispositions": ["priority-assets"], "ability_id": "000009918", "ability_name": "Strength from Death", "supported": false},
	"seer-council": {"id": "seer-council", "source_id": "000001023", "name": "Seer Council", "dp": 2, "force_dispositions": ["priority-assets"], "ability_id": "000009922", "ability_name": "Strands of Fate", "supported": false},
	"aspect-host": {"id": "aspect-host", "source_id": "000001024", "name": "Aspect Host", "dp": 3, "force_dispositions": ["priority-assets", "reconnaissance"], "ability_id": "000009926", "ability_name": "Path of the Warrior", "supported": false},
	"serpents-brood": {"id": "serpents-brood", "source_id": "000001124", "name": "Serpent's Brood", "dp": 2, "force_dispositions": ["purge-the-foe"], "ability_id": "000010648", "ability_name": "Boons of the Brood", "supported": false},
	"eldritch-raiders": {"id": "eldritch-raiders", "source_id": "000001135", "name": "Eldritch Raiders", "dp": 2, "force_dispositions": ["purge-the-foe"], "ability_id": "000010698", "ability_name": "Veterans of the Void", "supported": false},
	"corsair-coterie": {"id": "corsair-coterie", "source_id": "000001136", "name": "Corsair Coterie", "dp": 2, "force_dispositions": ["priority-assets"], "ability_id": "000010703", "ability_name": "Veterans of the Void", "supported": false},
	"fateful-performance": {"id": "fateful-performance", "source_id": "000001201", "name": "Fateful Performance", "dp": 1, "force_dispositions": ["disruption"], "ability_id": "000011043", "ability_name": "Acrobatic Onslaught", "supported": false},
	"path-of-the-outcast": {"id": "path-of-the-outcast", "source_id": "000001202", "name": "Path of the Outcast", "dp": 1, "force_dispositions": ["reconnaissance"], "ability_id": "000011047", "ability_name": "Far-Reaching Doom", "supported": false},
	"twilight-flickers": {"id": "twilight-flickers", "source_id": "000001203", "name": "Twilight Flickers", "dp": 1, "force_dispositions": ["take-and-hold"], "ability_id": "000011051", "ability_name": "Dance of Distortion", "supported": false},
}

const ENHANCEMENTS := {
	"phoenix-gem": {"id": "000009899002", "name": "Phoenix Gem", "cost": 35, "detachment": DETACHMENT_ID},
	"timeless-strategist": {"id": "000009899003", "name": "Timeless Strategist", "cost": 15, "detachment": DETACHMENT_ID},
	"gift-of-foresight": {"id": "000009899004", "name": "Gift of Foresight", "cost": 15, "detachment": DETACHMENT_ID},
	"psychic-destroyer": {"id": "000009899005", "name": "Psychic Destroyer", "cost": 30, "detachment": DETACHMENT_ID},
	"firstdrawn-blade": {"id": "000009903002", "name": "Firstdrawn Blade", "cost": 10, "detachment": "windrider-host", "requires_mounted": true},
	"mirage-field": {"id": "000009903003", "name": "Mirage Field", "cost": 25, "detachment": "windrider-host", "requires_mounted": true},
	"seersight-strike": {"id": "000009903004", "name": "Seersight Strike", "cost": 15, "detachment": "windrider-host", "requires_mounted": true, "requires_psyker": true},
	"echoes-of-ulthanesh": {"id": "000009903005", "name": "Echoes of Ulthanesh", "cost": 20, "detachment": "windrider-host", "requires_mounted": true},
}

const ENHANCEMENT_ELIGIBLE_SLUGS: Array[String] = []

const STRATAGEMS := {
	"lightning-fast-reactions": {"id": "000009900002", "name": "Lightning-fast Reactions", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": DETACHMENT_ID},
	"skyborne-sanctuary": {"id": "000009900003", "name": "Skyborne Sanctuary", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": DETACHMENT_ID},
	"feigned-retreat": {"id": "000009900004", "name": "Feigned Retreat", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": DETACHMENT_ID},
	"blitzing-firepower": {"id": "000009900005", "name": "Blitzing Firepower", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": DETACHMENT_ID},
	"fire-and-fade": {"id": "000009900006", "name": "Fire and Fade", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": DETACHMENT_ID},
	"webway-tunnel": {"id": "000009900007", "name": "Webway Tunnel", "cost": 1, "turn": "opponent", "phase": ["fight"], "detachment": DETACHMENT_ID},
	"death-from-on-high": {"id": "000009904002", "name": "Death From on High", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "windrider-host"},
	"overflight": {"id": "000009904003", "name": "Overflight", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "windrider-host"},
	"wind-of-blades": {"id": "000009904004", "name": "Wind of Blades", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "windrider-host"},
	"daring-riders": {"id": "000009904005", "name": "Daring Riders", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "windrider-host"},
	"focused-firepower": {"id": "000009904006", "name": "Focused Firepower", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "windrider-host"},
	"spiralling-evasion": {"id": "000009904007", "name": "Spiralling Evasion", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": "windrider-host"},
}

static func enhancement_allowed_for_unit(enhancement_id: String, _identity: String, keywords: Array) -> bool:
	if not ENHANCEMENTS.has(enhancement_id):
		return false
	var upper_kw := _upper_keywords(keywords)
	if ("ASURYANI" not in upper_kw and "AELDARI" not in upper_kw) or "CHARACTER" not in upper_kw or "EPIC HERO" in upper_kw:
		return false
	var rec: Dictionary = ENHANCEMENTS[enhancement_id]
	if bool(rec.get("requires_mounted", false)) and "MOUNTED" not in upper_kw:
		return false
	if bool(rec.get("requires_psyker", false)) and "PSYKER" not in upper_kw:
		return false
	return true

static func _upper_keywords(keywords: Array) -> Array[String]:
	var out: Array[String] = []
	for kw: Variant in keywords:
		out.append(str(kw).strip_edges().to_upper())
	return out

static func _unit_is_aeldari(unit: Dictionary) -> bool:
	if str(unit.get("definition_id", "")).begins_with(DEFINITION_PREFIX):
		return true
	var kws := _upper_keywords(unit.get("keywords", []))
	return "ASURYANI" in kws or "AELDARI" in kws

static func _squad_units(state: Dictionary, squad: int, alive_only: bool = true) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for id_var: Variant in state.get("units", {}):
		var u: Dictionary = state.units[id_var]
		if int(u.get("squad", -1)) != squad: continue
		if alive_only and int(u.get("wounds", 0)) <= 0: continue
		out.append(u)
	return out

static func _squad_owner(state: Dictionary, squad: int) -> int:
	return int(state.squads[squad].get("owner", -1)) if state.get("squads", {}).has(squad) else -1

static func _squad_is_aeldari(state: Dictionary, squad: int) -> bool:
	for u: Dictionary in _squad_units(state, squad, false):
		if _unit_is_aeldari(u): return true
	return false

static func is_faction_player(state: Dictionary, owner: int) -> bool:
	for id_var: Variant in state.get("units", {}):
		var u: Dictionary = state.units[id_var]
		if int(u.get("owner", -1)) == owner and _unit_is_aeldari(u): return true
	return false

static func _player_has_enhancement(state: Dictionary, owner: int, enh_id: String) -> bool:
	for id_var: Variant in state.get("units", {}):
		var u: Dictionary = state.units[id_var]
		if int(u.get("owner", -1)) == owner and int(u.get("wounds", 0)) > 0 and str(u.get("enhancement_id", "")) == enh_id:
			return true
	return false

static func _refresh_tokens(state: Dictionary) -> void:
	for owner: int in [1, 2]:
		if not is_faction_player(state, owner): continue
		var base := 2
		if detachment_for(state, owner) == DETACHMENT_ID: base += 1
		if _player_has_enhancement(state, owner, "timeless-strategist"): base += 1
		state.aeldari.tokens[owner] = base
	state.aeldari.manoeuvres.clear()

static func enable(state: Dictionary, detachments: Variant = {1: DETACHMENT_ID, 2: DETACHMENT_ID}) -> void:
	var det_map: Dictionary = detachments if detachments is Dictionary else {1: str(detachments), 2: str(detachments)}
	state["aeldari"] = {
		"enabled": true,
		"detachments": det_map,
		"tokens": {},
		"manoeuvres": {},
	}
	_refresh_tokens(state)
	Capabilities.admit(state, "battle-focus", ID)
	Capabilities.admit(state, "warhost", ID)
	if "windrider-host" in det_map.values():
		Capabilities.admit(state, "windrider-host", ID)
	for sq_var: Variant in state.get("squads", {}):
		var sq := int(sq_var)
		if _squad_is_aeldari(state, sq):
			Capabilities.admit_squad(state, sq, "battle-focus")

static func enabled(state: Dictionary) -> bool:
	return state.get("aeldari", {}).get("enabled", false)

static func detachment_for(state: Dictionary, owner: int) -> String:
	return str(state.get("aeldari", {}).get("detachments", {}).get(owner, DETACHMENT_ID))

static func start_round(state: Dictionary) -> void:
	if enabled(state): _refresh_tokens(state)

static func spend_manoeuvre(state: Dictionary, owner: int, squad: int, manoeuvre: String) -> Dictionary:
	if not enabled(state) or _squad_owner(state, squad) != owner or not _squad_is_aeldari(state, squad):
		return {"error": "Agile Manoeuvre requires an Aeldari unit owned by this player."}
	if manoeuvre not in ["swift-as-the-wind", "flitting-shadows", "star-engines", "sudden-strike", "fade-back"]:
		return {"error": "Unsupported Agile Manoeuvre: " + manoeuvre}
	var tokens := int(state.aeldari.tokens.get(owner, 0))
	if tokens <= 0:
		return {"error": "No Battle Focus tokens remaining this battle round."}
	state.aeldari.tokens[owner] = tokens - 1
	state.aeldari.manoeuvres[squad] = manoeuvre
	return {"ok": true, "tokens_remaining": tokens - 1, "manoeuvre": manoeuvre}

static func _unit_is_windrider_host_mounted(u: Dictionary) -> bool:
	var kws := _upper_keywords(u.get("keywords", []))
	var slug := str(u.get("definition_id", "")).get_slice(":", 3)
	return ("MOUNTED" in kws and ("ASURYANI" in kws or "AELDARI" in kws)) or "VYPER" in kws or "vypers" in slug or "vyper" in slug

static func reserves_round_bonus(state: Dictionary, squad: int) -> int:
	if not enabled(state) or detachment_for(state, _squad_owner(state, squad)) != "windrider-host":
		return 0
	for u: Dictionary in _squad_units(state, squad, false):
		if _unit_is_windrider_host_mounted(u):
			return 1
	return 0

static func is_battleline_override(state: Dictionary, unit: Dictionary) -> bool:
	if not enabled(state):
		return false
	var owner := int(unit.get("owner", -1))
	if owner < 0 and state.get("squads", {}).has(int(unit.get("squad", -1))):
		owner = _squad_owner(state, int(unit.get("squad", -1)))
	if detachment_for(state, owner) != "windrider-host":
		return false
	var slug := str(unit.get("definition_id", "")).get_slice(":", 3)
	return "windrider" in slug or "WINDRIDERS" in _upper_keywords(unit.get("keywords", []))

static func defender_hit_modifier(state: Dictionary, target_squad: int, _melee: bool) -> int:
	if not enabled(state):
		return 0
	for u: Dictionary in _squad_units(state, target_squad, true):
		if str(u.get("enhancement_id", "")) == "mirage-field":
			return -1
	return 0

static func apply_weapon_bonuses(state: Dictionary, _squad: int, model_id: int, _target_squad: int, melee: bool, profile: Dictionary) -> void:
	if not enabled(state): return
	var u: Dictionary = state.get("units", {}).get(model_id, {})
	var kws: Dictionary = profile.get("keywords", {})
	var is_psychic := bool(kws.get("psychic", false))
	if not melee and str(u.get("enhancement_id", "")) == "psychic-destroyer" and is_psychic:
		profile["damage"] = int(profile.get("damage", 1)) + 1
	if str(u.get("enhancement_id", "")) == "seersight-strike" and is_psychic:
		kws["anti-monster"] = 2
		kws["anti-vehicle"] = 2
		profile["keywords"] = kws
