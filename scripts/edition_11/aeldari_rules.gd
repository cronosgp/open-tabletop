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
	"windrider-host": {"id": "windrider-host", "source_id": "000001018", "name": "Windrider Host", "dp": 2, "force_dispositions": ["disruption"], "ability_id": "000009902", "ability_name": "Ride the Wind", "supported": false},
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
}

const ENHANCEMENT_ELIGIBLE_SLUGS: Array[String] = []

const STRATAGEMS := {
	"lightning-fast-reactions": {"id": "000009900002", "name": "Lightning-fast Reactions", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": DETACHMENT_ID},
	"skyborne-sanctuary": {"id": "000009900003", "name": "Skyborne Sanctuary", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": DETACHMENT_ID},
	"feigned-retreat": {"id": "000009900004", "name": "Feigned Retreat", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": DETACHMENT_ID},
	"blitzing-firepower": {"id": "000009900005", "name": "Blitzing Firepower", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": DETACHMENT_ID},
	"fire-and-fade": {"id": "000009900006", "name": "Fire and Fade", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": DETACHMENT_ID},
	"webway-tunnel": {"id": "000009900007", "name": "Webway Tunnel", "cost": 1, "turn": "opponent", "phase": ["fight"], "detachment": DETACHMENT_ID},
}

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

static func apply_weapon_bonuses(state: Dictionary, _squad: int, model_id: int, _target_squad: int, melee: bool, profile: Dictionary) -> void:
	if not enabled(state): return
	var u: Dictionary = state.get("units", {}).get(model_id, {})
	if not melee and str(u.get("enhancement_id", "")) == "psychic-destroyer" and bool(profile.get("keywords", {}).get("psychic", false)):
		profile["damage"] = int(profile.get("damage", 1)) + 1
