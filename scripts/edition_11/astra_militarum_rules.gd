extends RefCounted
## Astra Militarum (000000016) faction rules: Voice of Command (000008378),
## Combined Arms (000000760: Born Soldiers 000008379), Enhancements, Stratagems.

const Capabilities = preload("res://scripts/edition_11/capabilities.gd")

const ID := "astra-militarum-11e-combined-arms-v1"
const DETACHMENT_ID := "combined-arms"
const DEFINITION_PREFIX := "40kdc:11e:astra-militarum:"
const FACTION_NAME := "Astra Militarum"

const VOICE_OF_COMMAND_ABILITY_ID := "000008378"

const DETACHMENTS := {
	"combined-arms": {"id": "combined-arms", "source_id": "000000760", "name": "Combined Arms", "dp": 2, "force_dispositions": ["take-and-hold"], "ability_id": "000008379", "ability_name": "Born Soldiers", "supported": true},
	"bridgehead-strike": {"id": "bridgehead-strike", "source_id": "000000996", "name": "Bridgehead Strike", "dp": 1, "force_dispositions": ["priority-assets"], "ability_id": "000009800", "ability_name": "Fire From the Sky", "supported": false},
	"siege-regiment": {"id": "siege-regiment", "source_id": "000001010", "name": "Siege Regiment", "dp": 2, "force_dispositions": ["disruption"], "ability_id": "000009856", "ability_name": "Artillery Support", "supported": false},
	"mechanised-assault": {"id": "mechanised-assault", "source_id": "000001011", "name": "Mechanised Assault", "dp": 2, "force_dispositions": ["reconnaissance"], "ability_id": "000009860", "ability_name": "Armoured Fist", "supported": true},
	"hammer-of-the-emperor": {"id": "hammer-of-the-emperor", "source_id": "000001012", "name": "Hammer of the Emperor", "dp": 2, "force_dispositions": ["purge-the-foe"], "ability_id": "000009864", "ability_name": "Iron Tread", "supported": false},
	"recon-element": {"id": "recon-element", "source_id": "000001013", "name": "Recon Element", "dp": 2, "force_dispositions": ["reconnaissance"], "ability_id": "000009868", "ability_name": "masters of Camouflage", "supported": false},
	"grizzled-company": {"id": "grizzled-company", "source_id": "000001121", "name": "Grizzled Company", "dp": 2, "force_dispositions": ["purge-the-foe", "priority-assets"], "ability_id": "000010636", "ability_name": "Battle-hardened Orders", "supported": false},
	"steel-hammer": {"id": "steel-hammer", "source_id": "000001149", "name": "Steel Hammer", "dp": 1, "force_dispositions": ["purge-the-foe"], "ability_id": "000010786", "ability_name": "Armoured Might", "supported": false},
	"armoured-infantry": {"id": "armoured-infantry", "source_id": "000001150", "name": "Armoured Infantry", "dp": 2, "force_dispositions": ["take-and-hold"], "ability_id": "000010790", "ability_name": "Enginseer Support", "supported": false},
	"abhuman-auxiliaries": {"id": "abhuman-auxiliaries", "source_id": "000001161", "name": "Abhuman Auxiliaries", "dp": 1, "force_dispositions": ["take-and-hold"], "ability_id": "000010911", "ability_name": "Ogryn Bulwark", "supported": false},
	"designation-force": {"id": "designation-force", "source_id": "000001163", "name": "Designation Force", "dp": 1, "force_dispositions": ["reconnaissance"], "ability_id": "000010915", "ability_name": "Target Spotters", "supported": false},
}

const ENHANCEMENTS := {
	"death-mask-of-ollanius": {"id": "000008380002", "name": "Death Mask of Ollanius", "cost": 10, "detachment": DETACHMENT_ID},
	"drill-commander": {"id": "000008380003", "name": "Drill Commander", "cost": 20, "detachment": DETACHMENT_ID},
	"grand-strategist": {"id": "000008380004", "name": "Grand Strategist", "cost": 15, "detachment": DETACHMENT_ID},
	"reactive-command": {"id": "000008380005", "name": "Reactive Command", "cost": 15, "detachment": DETACHMENT_ID},
	"bold-leadership": {"id": "000009861002", "name": "Bold Leadership", "cost": 25, "detachment": "mechanised-assault", "requires_infantry_officer": true},
	"sacred-unguents": {"id": "000009861003", "name": "Sacred Unguents", "cost": 10, "detachment": "mechanised-assault", "requires_enginseer": true},
	"smoke-grenades": {"id": "000009861004", "name": "Smoke Grenades", "cost": 10, "detachment": "mechanised-assault", "requires_infantry_officer": true},
	"vanguard-honours": {"id": "000009861005", "name": "Vanguard Honours", "cost": 15, "detachment": "mechanised-assault", "requires_infantry_officer": true},
}

const ENHANCEMENT_ELIGIBLE_SLUGS: Array[String] = []

const STRATAGEMS := {
	"coordinated-action": {"id": "000008381002", "name": "Coordinated Action", "cost": 1, "turn": "either", "phase": ["any"], "detachment": DETACHMENT_ID},
	"reinforcements": {"id": "000008381003", "name": "Reinforcements!", "cost": 2, "turn": "either", "phase": ["any"], "detachment": DETACHMENT_ID},
	"flexible-command": {"id": "000008381004", "name": "Flexible Command", "cost": 2, "turn": "own", "phase": ["command"], "detachment": DETACHMENT_ID},
	"fields-of-fire": {"id": "000008381005", "name": "Fields of Fire", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": DETACHMENT_ID},
	"inspired-command": {"id": "000008381006", "name": "Inspired Command", "cost": 1, "turn": "opponent", "phase": ["command"], "detachment": DETACHMENT_ID},
	"stalwart-protector": {"id": "000008381007", "name": "Stalwart Protector", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": DETACHMENT_ID},
	"vox-relay": {"id": "000009862002", "name": "Vox-relay", "cost": 1, "turn": "own", "phase": ["command"], "detachment": "mechanised-assault"},
	"rapid-dispersal": {"id": "000009862003", "name": "Rapid Dispersal", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "mechanised-assault"},
	"clear-and-secure": {"id": "000009862004", "name": "Clear and Secure", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "mechanised-assault"},
	"swift-interception": {"id": "000009862005", "name": "Swift Interception", "cost": 1, "turn": "opponent", "phase": ["movement"], "detachment": "mechanised-assault"},
	"hasty-extraction": {"id": "000009862006", "name": "Hasty Extraction", "cost": 1, "turn": "opponent", "phase": ["charge"], "detachment": "mechanised-assault"},
	"move-out": {"id": "000009862007", "name": "Move Out", "cost": 1, "turn": "opponent", "phase": ["any"], "detachment": "mechanised-assault"},
}

const VALID_ORDERS := [
	"move-move-move", "fix-bayonets", "take-aim",
	"first-rank-fire-second-rank-fire", "take-cover", "duty-and-honour",
]

static func _upper_keywords(keywords: Array) -> Array[String]:
	var out: Array[String] = []
	for kw: Variant in keywords:
		out.append(str(kw).strip_edges().to_upper())
	return out

static func enhancement_allowed_for_unit(enhancement_id: String, identity: String, keywords: Array) -> bool:
	if not ENHANCEMENTS.has(enhancement_id): return false
	var upper_kw := _upper_keywords(keywords)
	if "ASTRA MILITARUM" not in upper_kw or "CHARACTER" not in upper_kw or "EPIC HERO" in upper_kw:
		return false
	if enhancement_id in ["drill-commander", "grand-strategist", "reactive-command"] and "OFFICER" not in upper_kw:
		return false
	var rec: Dictionary = ENHANCEMENTS[enhancement_id]
	if bool(rec.get("requires_infantry_officer", false)):
		return "INFANTRY" in upper_kw and "OFFICER" in upper_kw
	if bool(rec.get("requires_enginseer", false)):
		var slug := identity.get_slice(":", 3) if identity.count(":") >= 3 else identity
		return "enginseer" in slug or "TECH-PRIEST ENGINSEER" in upper_kw
	return true

static func _unit_is_guard(unit: Dictionary) -> bool:
	if str(unit.get("definition_id", "")).begins_with(DEFINITION_PREFIX):
		return true
	return "ASTRA MILITARUM" in _upper_keywords(unit.get("keywords", []))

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

static func _squad_is_guard(state: Dictionary, squad: int) -> bool:
	for u: Dictionary in _squad_units(state, squad, false):
		if _unit_is_guard(u): return true
	return false

static func is_faction_player(state: Dictionary, owner: int) -> bool:
	for id_var: Variant in state.get("units", {}):
		var u: Dictionary = state.units[id_var]
		if int(u.get("owner", -1)) == owner and not bool(u.get("allied_unit", false)) and _unit_is_guard(u): return true
	return false

static func enable(state: Dictionary, detachments: Variant = {1: DETACHMENT_ID, 2: DETACHMENT_ID}) -> void:
	var det_map: Dictionary = detachments if detachments is Dictionary else {1: str(detachments), 2: str(detachments)}
	state["astra_militarum"] = {
		"enabled": true,
		"detachments": det_map,
		"orders": {},
	}
	Capabilities.admit(state, "voice-of-command", ID)
	Capabilities.admit(state, "combined-arms", ID)
	if "mechanised-assault" in det_map.values():
		Capabilities.admit(state, "mechanised-assault", ID)
	for sq_var: Variant in state.get("squads", {}):
		var sq := int(sq_var)
		if _squad_is_guard(state, sq):
			Capabilities.admit_squad(state, sq, "voice-of-command")

static func enabled(state: Dictionary) -> bool:
	return state.get("astra_militarum", {}).get("enabled", false)

static func detachment_for(state: Dictionary, owner: int) -> String:
	return str(state.get("astra_militarum", {}).get("detachments", {}).get(owner, DETACHMENT_ID))

static func start_command(state: Dictionary) -> void:
	if not enabled(state): return
	var active := int(state.get("active", -1))
	for sq: int in state.astra_militarum.orders.keys():
		if _squad_owner(state, sq) == active:
			state.astra_militarum.orders.erase(sq)

static func issue_order(state: Dictionary, owner: int, officer_id: int, target_squad: int, order: String) -> Dictionary:
	if not enabled(state) or order not in VALID_ORDERS:
		return {"error": "Unsupported Order: " + order}
	var officer: Dictionary = state.get("units", {}).get(officer_id, {})
	if officer.is_empty() or int(officer.get("owner", -1)) != owner or "OFFICER" not in _upper_keywords(officer.get("keywords", [])):
		return {"error": "An Astra Militarum OFFICER model must issue this Order."}
	if _squad_owner(state, target_squad) != owner or not _squad_is_guard(state, target_squad):
		return {"error": "Target unit must belong to the Astra Militarum player."}
	state.astra_militarum.orders[target_squad] = order
	return {"ok": true, "target_squad": target_squad, "order": order}

static func active_order(state: Dictionary, squad: int) -> String:
	return str(state.get("astra_militarum", {}).get("orders", {}).get(squad, "")) if enabled(state) else ""

static func hit_bonus(state: Dictionary, squad: int, _model_id: int, _target_squad: int, melee: bool) -> int:
	if not enabled(state) or not _squad_is_guard(state, squad): return 0
	var ord := active_order(state, squad)
	if not melee and ord == "take-aim": return 1
	if melee and ord == "fix-bayonets": return 1
	return 0

static func attacker_wound_modifier(state: Dictionary, squad: int, model_id: int, _target_squad: int, melee: bool) -> int:
	if not enabled(state) or melee or not _squad_is_guard(state, squad):
		return 0
	if detachment_for(state, _squad_owner(state, squad)) != "mechanised-assault":
		return 0
	var u: Dictionary = state.get("units", {}).get(model_id, {})
	if bool(u.get("disembarked_this_turn", false)) or bool(state.get("squads", {}).get(squad, {}).get("disembarked_this_turn", false)):
		return 1
	return 0

static func _squad_has_any_keyword(state: Dictionary, squad: int, wanted: Array[String]) -> bool:
	for u: Dictionary in _squad_units(state, squad, false):
		var kws := _upper_keywords(u.get("keywords", []))
		for w: String in wanted:
			if w in kws: return true
	return false

static func apply_weapon_bonuses(state: Dictionary, squad: int, model_id: int, target_squad: int, melee: bool, profile: Dictionary) -> void:
	if not enabled(state) or not _squad_is_guard(state, squad): return
	var owner := _squad_owner(state, squad)
	var kws: Dictionary = profile.get("keywords", {})
	if not melee and active_order(state, squad) == "first-rank-fire-second-rank-fire" and kws.has("rapid-fire"):
		profile["attacks"] = int(profile.get("attacks", 1)) + 1
	if detachment_for(state, owner) == DETACHMENT_ID:
		var is_reg := _squad_has_any_keyword(state, squad, ["REGIMENT"])
		var is_sqd := _squad_has_any_keyword(state, squad, ["SQUADRON"])
		if is_reg and _squad_has_any_keyword(state, target_squad, ["INFANTRY", "SWARM"]):
			kws["lethal-hits"] = true
		elif is_sqd and _squad_has_any_keyword(state, target_squad, ["MONSTER", "VEHICLE"]):
			kws["lethal-hits"] = true
	var u: Dictionary = state.get("units", {}).get(model_id, {})
	if not melee and str(u.get("enhancement_id", "")) == "drill-commander" and not bool(u.get("moved_this_turn", false)):
		profile["critical_hit"] = mini(int(profile.get("critical_hit", 6)), 5)
	profile["keywords"] = kws
