extends RefCounted
## Imperial Agents (000000259) faction rules: Assigned Agents (000008452),
## Imperialis Fleet (000000895: At all Costs 000009137), Enhancements, and Stratagems.

const Capabilities = preload("res://scripts/edition_11/capabilities.gd")
const Objectives = preload("res://scripts/edition_11/objectives.gd")

const ID := "imperial-agents-11e-imperialis-fleet-v1"
const DETACHMENT_ID := "imperialis-fleet"
const DEFINITION_PREFIX := "40kdc:11e:imperial-agents:"
const FACTION_NAME := "Imperial Agents"

const ASSIGNED_AGENTS_ABILITY_ID := "000008452"
const AT_ALL_COSTS_ABILITY_ID := "000009137"

const DETACHMENTS := {
	"imperialis-fleet": {
		"id": "imperialis-fleet",
		"source_id": "000000895",
		"name": "Imperialis Fleet",
		"dp": 2,
		"force_dispositions": ["reconnaissance"],
		"ability_id": "000009137",
		"ability_name": "At all Costs",
		"supported": true,
	},
	"ordo-xenos-alien-hunters": {
		"id": "ordo-xenos-alien-hunters",
		"source_id": "000000892",
		"name": "Ordo Xenos Alien Hunters",
		"dp": 2,
		"force_dispositions": ["purge-the-foe"],
		"ability_id": "",
		"ability_name": "Xenos Hunters",
		"supported": false,
	},
	"ordo-hereticus-purgation-force": {
		"id": "ordo-hereticus-purgation-force",
		"source_id": "000000893",
		"name": "Ordo Hereticus Purgation Force",
		"dp": 2,
		"force_dispositions": ["take-and-hold"],
		"ability_id": "000009129",
		"ability_name": "Root out Heresy",
		"supported": false,
	},
	"ordo-malleus-daemon-hunters": {
		"id": "ordo-malleus-daemon-hunters",
		"source_id": "000000894",
		"name": "Ordo Malleus Daemon Hunters",
		"dp": 2,
		"force_dispositions": ["priority-assets"],
		"ability_id": "000009133",
		"ability_name": "Destroy the Daemonic",
		"supported": true,
	},
	"veiled-blade-elimination-force": {
		"id": "veiled-blade-elimination-force",
		"source_id": "000000987",
		"name": "Veiled Blade Elimination Force",
		"dp": 1,
		"force_dispositions": ["disruption"],
		"ability_id": "000009756",
		"ability_name": "Extremis Sanction",
		"supported": false,
	},
}

const ENHANCEMENTS := {
	"clandestine-operation": {"id": "000009138002", "name": "Clandestine Operation", "cost": 15, "detachment": DETACHMENT_ID},
	"combat-landers": {"id": "000009138003", "name": "Combat Landers", "cost": 10, "detachment": DETACHMENT_ID},
	"digital-weapons": {"id": "000009138004", "name": "Digital Weapons", "cost": 10, "detachment": DETACHMENT_ID},
	"fleetmaster": {"id": "000009138005", "name": "Fleetmaster", "cost": 20, "detachment": DETACHMENT_ID},
	"daemon-slayer": {"id": "000009134002", "name": "Daemon Slayer", "cost": 10, "detachment": "ordo-malleus-daemon-hunters"},
	"formidable-resolve": {"id": "000009134003", "name": "Formidable Resolve", "cost": 5, "detachment": "ordo-malleus-daemon-hunters"},
	"gift-of-the-prescient": {"id": "000009134004", "name": "Gift of the Prescient", "cost": 20, "detachment": "ordo-malleus-daemon-hunters"},
	"grimoire-of-true-names": {"id": "000009134005", "name": "Grimoire of True Names (Aura)", "cost": 10, "detachment": "ordo-malleus-daemon-hunters"},
}

const ENHANCEMENT_ELIGIBLE_SLUGS := [
	"inquisitor",
	"rogue-trader-entourage",
	"navigator",
	"ministorum-priest",
	"imperial-agents-watch-master",
]

const VOIDFARER_CHARACTER_SLUGS := [
	"rogue-trader-entourage",
	"navigator",
]

const STRATAGEMS := {
	"violent-acquisition": {
		"id": "000009139002",
		"name": "Violent Acquisition",
		"cost": 2,
		"turn": "either",
		"phase": ["shooting", "fight"],
		"detachment": DETACHMENT_ID,
	},
	"masters-of-the-void": {
		"id": "000009139003",
		"name": "Masters of the Void",
		"cost": 1,
		"turn": "own",
		"phase": ["movement"],
		"detachment": DETACHMENT_ID,
	},
	"close-quarters-barrage": {
		"id": "000009139004",
		"name": "Close-quarters Barrage",
		"cost": 1,
		"turn": "own",
		"phase": ["shooting"],
		"detachment": DETACHMENT_ID,
	},
	"emperors-will": {
		"id": "000009139005",
		"name": "Emperor's Will",
		"cost": 1,
		"turn": "own",
		"phase": ["movement"],
		"detachment": DETACHMENT_ID,
	},
	"displacer-field": {
		"id": "000009139006",
		"name": "Displacer Field",
		"cost": 1,
		"turn": "opponent",
		"phase": ["shooting"],
		"detachment": DETACHMENT_ID,
	},
	"selfless-bodyguard": {
		"id": "000009139007",
		"name": "Selfless Bodyguard",
		"cost": 1,
		"turn": "opponent",
		"phase": ["shooting", "fight"],
		"detachment": DETACHMENT_ID,
	},
	"ritual-of-warding": {
		"id": "000009135002",
		"name": "Ritual of Warding",
		"cost": 1,
		"turn": "either",
		"phase": ["command"],
		"detachment": "ordo-malleus-daemon-hunters",
	},
	"rites-of-exorcism": {
		"id": "000009135003",
		"name": "Rites of Exorcism",
		"cost": 1,
		"turn": "either",
		"phase": ["shooting", "fight"],
		"detachment": "ordo-malleus-daemon-hunters",
	},
	"steel-heart": {
		"id": "000009135004",
		"name": "Steel Heart",
		"cost": 1,
		"turn": "own",
		"phase": ["movement"],
		"detachment": "ordo-malleus-daemon-hunters",
	},
	"truesilver-armour": {
		"id": "000009135005",
		"name": "Truesilver Armour",
		"cost": 1,
		"turn": "opponent",
		"phase": ["shooting", "fight"],
		"detachment": "ordo-malleus-daemon-hunters",
	},
	"hexagrammic-wards": {
		"id": "000009135006",
		"name": "Hexagrammic Wards",
		"cost": 1,
		"turn": "opponent",
		"phase": ["shooting", "fight"],
		"detachment": "ordo-malleus-daemon-hunters",
	},
	"psybolt-ammunition": {
		"id": "000009135007",
		"name": "Psybolt Ammunition",
		"cost": 1,
		"turn": "own",
		"phase": ["shooting"],
		"detachment": "ordo-malleus-daemon-hunters",
	},
}

static func _upper_keywords(keywords: Array) -> Array[String]:
	var out: Array[String] = []
	for kw: Variant in keywords:
		out.append(str(kw).strip_edges().to_upper())
	return out

static func _slug_of(identity: String) -> String:
	return identity.get_slice(":", 3) if identity.count(":") >= 3 else identity

static func enhancement_allowed_for_unit(enhancement_id: String, identity: String, keywords: Array) -> bool:
	if not ENHANCEMENTS.has(enhancement_id):
		return false
	var upper_kw := _upper_keywords(keywords)
	if "AGENTS OF THE IMPERIUM" not in upper_kw or "CHARACTER" not in upper_kw or "EPIC HERO" in upper_kw:
		return false
	var slug := _slug_of(identity)
	if slug not in ENHANCEMENT_ELIGIBLE_SLUGS:
		return false
	if str(ENHANCEMENTS[enhancement_id].get("detachment", "")) == "ordo-malleus-daemon-hunters":
		return "INQUISITOR" in upper_kw or slug == "inquisitor"
	if enhancement_id in ["combat-landers", "fleetmaster"] and "VOIDFARERS" not in upper_kw and slug not in VOIDFARER_CHARACTER_SLUGS:
		return false
	return true

static func _unit_is_agents(unit: Dictionary) -> bool:
	if str(unit.get("definition_id", "")).begins_with(DEFINITION_PREFIX):
		return true
	return "AGENTS OF THE IMPERIUM" in _upper_keywords(unit.get("keywords", []))

static func _unit_is_voidfarer(unit: Dictionary) -> bool:
	var upper_kw := _upper_keywords(unit.get("keywords", []))
	return "VOIDFARERS" in upper_kw or _slug_of(str(unit.get("definition_id", ""))) in VOIDFARER_CHARACTER_SLUGS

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
	if not state.get("squads", {}).has(squad):
		return -1
	return int(state.squads[squad].get("owner", -1))

static func _squad_is_agents(state: Dictionary, squad: int) -> bool:
	for u: Dictionary in _squad_units(state, squad, false):
		if _unit_is_agents(u):
			return true
	return false

static func is_faction_player(state: Dictionary, owner: int) -> bool:
	for id_var: Variant in state.get("units", {}):
		var u: Dictionary = state.units[id_var]
		if int(u.get("owner", -1)) == owner and _unit_is_agents(u):
			return true
	return false

static func enable(state: Dictionary, detachments: Variant = {1: DETACHMENT_ID, 2: DETACHMENT_ID}) -> void:
	var det_map := {}
	if detachments is Dictionary:
		det_map = detachments
	elif detachments is String:
		det_map = {1: str(detachments), 2: str(detachments)}
	state["imperial_agents"] = {
		"enabled": true,
		"detachments": det_map,
		"at_all_costs": {},
		"active_stratagems": {},
		"fleetmaster_used_round": {},
	}
	Capabilities.admit(state, "assigned-agents", ID)
	Capabilities.admit(state, "imperialis-fleet", ID)
	if "ordo-malleus-daemon-hunters" in det_map.values():
		Capabilities.admit(state, "ordo-malleus-daemon-hunters", ID)
	for sq_var: Variant in state.get("squads", {}):
		var sq := int(sq_var)
		if _squad_is_agents(state, sq):
			Capabilities.admit_squad(state, sq, "assigned-agents")

static func enabled(state: Dictionary) -> bool:
	return state.get("imperial_agents", {}).get("enabled", false)

static func detachment_for(state: Dictionary, owner: int) -> String:
	return str(state.get("imperial_agents", {}).get("detachments", {}).get(owner, DETACHMENT_ID))

static func select_at_all_costs(state: Dictionary, owner: int, mode: String, target: Variant) -> Dictionary:
	if not enabled(state):
		return {"error": "Imperial Agents rules are not enabled."}
	if detachment_for(state, owner) != DETACHMENT_ID:
		return {"error": "At all Costs requires the Imperialis Fleet detachment."}
	if mode not in ["eliminate", "acquire"]:
		return {"error": "At all Costs mode must be 'eliminate' or 'acquire'."}
	state.imperial_agents.at_all_costs[owner] = {
		"mode": mode,
		"target": target,
		"round": int(state.get("round", 1)),
	}
	return {"ok": true, "mode": mode, "target": target}

static func start_command(state: Dictionary) -> void:
	if not enabled(state):
		return
	var active := int(state.get("active", -1))
	if not is_faction_player(state, active) or detachment_for(state, active) != DETACHMENT_ID:
		return
	state.imperial_agents.at_all_costs.erase(active)
	# Clear prior turn self-stratagems belonging to active player
	var active_strats: Dictionary = state.imperial_agents.get("active_stratagems", {})
	for sq_key: Variant in active_strats.keys():
		if _squad_owner(state, int(sq_key)) == active:
			active_strats.erase(sq_key)

static func end_turn(state: Dictionary) -> void:
	if not enabled(state):
		return
	var active := int(state.get("active", -1))
	var active_strats: Dictionary = state.imperial_agents.get("active_stratagems", {})
	for sq_key: Variant in active_strats.keys():
		var sq := int(sq_key)
		var entry: Dictionary = active_strats[sq_key]
		if int(entry.get("turn", -1)) == int(state.get("turn", -2)) and _squad_owner(state, sq) == active:
			active_strats.erase(sq_key)

static func _at_all_costs_for(state: Dictionary, owner: int) -> Dictionary:
	if not enabled(state):
		return {}
	return state.imperial_agents.get("at_all_costs", {}).get(owner, {})

static func _unit_in_objective(state: Dictionary, unit: Dictionary, obj_id: String) -> bool:
	if obj_id.is_empty():
		return false
	for obj: Dictionary in state.get("mission", {}).get("objectives", []):
		if str(obj.get("id", obj.get("name", ""))) == obj_id:
			return Objectives.in_range(unit, obj)
	return false

static func _squad_within_objective(state: Dictionary, squad: int, obj_id: String) -> bool:
	for u: Dictionary in _squad_units(state, squad, true):
		if _unit_in_objective(state, u, obj_id):
			return true
	return false

static func _squad_within_any_objective(state: Dictionary, squad: int) -> bool:
	for obj: Dictionary in state.get("mission", {}).get("objectives", []):
		for u: Dictionary in _squad_units(state, squad, true):
			if Objectives.in_range(u, obj):
				return true
	return false

static func hit_bonus(state: Dictionary, squad: int, _model_id: int, target_squad: int, _melee: bool) -> int:
	if not enabled(state) or not _squad_is_agents(state, squad):
		return 0
	var owner := _squad_owner(state, squad)
	var active := _at_all_costs_for(state, owner)
	if str(active.get("mode", "")) == "eliminate" and int(active.get("target", -1)) == target_squad:
		return 1
	return 0

static func oc_bonus(state: Dictionary, model_id: int) -> int:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return 0
	var u: Dictionary = state.units[model_id]
	if not _unit_is_agents(u):
		return 0
	var active := _at_all_costs_for(state, int(u.get("owner", -1)))
	if str(active.get("mode", "")) == "acquire" and _squad_within_objective(state, int(u.get("squad", -1)), str(active.get("target", ""))):
		return 1
	return 0

static func invulnerable_save_override(state: Dictionary, unit: Dictionary, _melee: bool) -> int:
	if not enabled(state) or not _unit_is_agents(unit):
		return 0
	var sq := int(unit.get("squad", -1))
	var active_strat: Dictionary = state.imperial_agents.get("active_stratagems", {}).get(sq, {})
	if active_strat.has("displacer-field") and str(state.get("phase", "")) == "shooting":
		return 4
	var active := _at_all_costs_for(state, int(unit.get("owner", -1)))
	if str(active.get("mode", "")) == "acquire" and _squad_within_objective(state, sq, str(active.get("target", ""))):
		return 5
	return 0

static func _unit_is_destroy_daemonic_eligible(unit: Dictionary) -> bool:
	var upper_kw := _upper_keywords(unit.get("keywords", []))
	if "INQUISITOR" in upper_kw or "INQUISITORIAL AGENTS" in upper_kw or "ORDO MALLEUS" in upper_kw:
		return true
	var slug := _slug_of(str(unit.get("definition_id", "")))
	return "inquisitor" in slug or "ordo-malleus" in slug

static func _squad_has_keyword(state: Dictionary, squad: int, kw: String) -> bool:
	var target_kw := kw.strip_edges().to_upper()
	for u: Dictionary in _squad_units(state, squad, false):
		if target_kw in _upper_keywords(u.get("keywords", [])):
			return true
	return false

static func hit_reroll(state: Dictionary, squad: int, model_id: int, _target_squad: int, _melee: bool, _weapon_keywords: Dictionary = {}) -> String:
	if not enabled(state) or not _squad_is_agents(state, squad):
		return "none"
	var owner := _squad_owner(state, squad)
	if detachment_for(state, owner) == "ordo-malleus-daemon-hunters":
		var u: Dictionary = state.get("units", {}).get(model_id, {})
		if _unit_is_destroy_daemonic_eligible(u):
			return "ones"
	return "none"

static func wound_reroll(state: Dictionary, squad: int, model_id: int, target_squad: int, _melee: bool) -> String:
	if not enabled(state) or not _squad_is_agents(state, squad):
		return "none"
	var owner := _squad_owner(state, squad)
	if detachment_for(state, owner) == "ordo-malleus-daemon-hunters":
		var u: Dictionary = state.get("units", {}).get(model_id, {})
		if _unit_is_destroy_daemonic_eligible(u) and _squad_has_keyword(state, target_squad, "DAEMON"):
			return "ones"
	return "none"

static func can_use_stratagem(state: Dictionary, owner: int, squad: int, stratagem_id: String) -> bool:
	if not enabled(state) or not STRATAGEMS.has(stratagem_id):
		return false
	if _squad_owner(state, squad) != owner or not _squad_is_agents(state, squad):
		return false
	var det := detachment_for(state, owner)
	if str(STRATAGEMS[stratagem_id].get("detachment", "")) != det:
		return false
	if stratagem_id in ["close-quarters-barrage", "masters-of-the-void"]:
		for u: Dictionary in _squad_units(state, squad, true):
			if _unit_is_voidfarer(u):
				return true
		return false
	return true

static func apply_stratagem(state: Dictionary, owner: int, squad: int, stratagem_id: String) -> Dictionary:
	if not can_use_stratagem(state, owner, squad, stratagem_id):
		return {"error": "Stratagem %s is not eligible for this Imperial Agents squad." % stratagem_id}
	if not state.imperial_agents.active_stratagems.has(squad):
		state.imperial_agents.active_stratagems[squad] = {}
	state.imperial_agents.active_stratagems[squad][stratagem_id] = {
		"turn": int(state.get("turn", 1)),
		"phase": str(state.get("phase", "")),
	}
	return {"ok": true, "stratagem": stratagem_id, "squad": squad}

static func apply_weapon_bonuses(state: Dictionary, squad: int, model_id: int, target_squad: int, melee: bool, profile: Dictionary) -> void:
	if not enabled(state) or not _squad_is_agents(state, squad):
		return
	var model: Dictionary = state.get("units", {}).get(model_id, {})
	var kws: Dictionary = profile.get("keywords", {})
	if melee and str(model.get("enhancement_id", "")) == "daemon-slayer" and _squad_has_keyword(state, target_squad, "DAEMON"):
		kws["anti-daemon"] = 3
		profile["keywords"] = kws
	var strats: Dictionary = state.imperial_agents.get("active_stratagems", {}).get(squad, {})
	if strats.is_empty():
		return
	if not melee and strats.has("psybolt-ammunition"):
		kws["lethal-hits"] = true
		kws["psychic"] = true
		profile["keywords"] = kws
	if strats.has("violent-acquisition") and _squad_within_any_objective(state, target_squad):
		kws["sustained-hits"] = maxi(int(kws.get("sustained-hits", 0)), 1)
		kws["lance"] = true
		kws["ignores-cover"] = true
		profile["keywords"] = kws
	if not melee and strats.has("close-quarters-barrage"):
		for tgt: Dictionary in _squad_units(state, target_squad, true):
			if model.position.distance_to(tgt.position) <= 12.0 + float(tgt.get("base_radius_inches", 0.5)):
				profile["strength"] = int(profile.get("strength", 0)) + 1
				profile["ap"] = int(profile.get("ap", 0)) - 1
				break

static func stratagem_cp_discount(state: Dictionary, owner: int, squad: int, stratagem_id: String) -> int:
	if not enabled(state) or detachment_for(state, owner) != DETACHMENT_ID:
		return 0
	if stratagem_id not in ["violent-acquisition", "masters-of-the-void", "close-quarters-barrage"]:
		return 0
	var has_fleetmaster := false
	for u: Dictionary in _squad_units(state, squad, true):
		if str(u.get("enhancement_id", "")) == "fleetmaster":
			has_fleetmaster = true
			break
	if not has_fleetmaster:
		return 0
	var round_num := int(state.get("round", 1))
	if int(state.imperial_agents.fleetmaster_used_round.get(owner, -1)) == round_num:
		return 0
	return int(STRATAGEMS[stratagem_id].cost)

static func consume_stratagem_cp_discount(state: Dictionary, owner: int, squad: int, stratagem_id: String) -> void:
	if stratagem_cp_discount(state, owner, squad, stratagem_id) > 0:
		state.imperial_agents.fleetmaster_used_round[owner] = int(state.get("round", 1))

static func can_shoot_after_advance(state: Dictionary, squad: int) -> bool:
	return enabled(state) and state.imperial_agents.get("active_stratagems", {}).get(squad, {}).has("emperors-will")

static func shoot_after_fallback(state: Dictionary, squad: int) -> bool:
	return enabled(state) and state.imperial_agents.get("active_stratagems", {}).get(squad, {}).has("emperors-will")
