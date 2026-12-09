extends RefCounted
## Death Guard (000000014) faction rules: Nurgle's Gift (000008396),
## Virulent Vectorium (000001049: Worldblight 000010122), Enhancements, and Stratagems.

const Capabilities = preload("res://scripts/edition_11/capabilities.gd")
const Objectives = preload("res://scripts/edition_11/objectives.gd")

const ID := "death-guard-11e-virulent-vectorium-v1"
const DETACHMENT_ID := "virulent-vectorium"
const DEFINITION_PREFIX := "40kdc:11e:death-guard:"
const FACTION_NAME := "Death Guard"

const NURGLES_GIFT_ABILITY_ID := "000008396"
const PLAGUES := ["skullsquirm-blight", "rattlejoint-ague", "scabrous-soulrot"]

const DETACHMENTS := {
	"virulent-vectorium": {"id": "virulent-vectorium", "source_id": "000001049", "name": "Virulent Vectorium", "dp": 3, "force_dispositions": ["purge-the-foe", "take-and-hold"], "ability_id": "000010122", "ability_name": "Worldblight", "supported": true},
	"flyblown-host": {"id": "flyblown-host", "source_id": "000000980", "name": "Flyblown Host", "dp": 1, "force_dispositions": ["reconnaissance"], "ability_id": "000009728", "ability_name": "Verminous Haze", "tag": "FLYBLOWN", "supported": true},
	"mortarions-hammer": {"id": "mortarions-hammer", "source_id": "000001050", "name": "Mortarion's Hammer", "dp": 2, "force_dispositions": ["purge-the-foe"], "ability_id": "000010126", "ability_name": "Miasmic Bombardment", "supported": false},
	"champions-of-contagion": {"id": "champions-of-contagion", "source_id": "000001051", "name": "Champions of Contagion", "dp": 2, "force_dispositions": ["take-and-hold"], "ability_id": "000010130", "ability_name": "Manifold Maladies", "supported": false},
	"tallyband-summoners": {"id": "tallyband-summoners", "source_id": "000001052", "name": "Tallyband Summoners", "dp": 2, "force_dispositions": ["disruption"], "ability_id": "000010134", "ability_name": "Reverberant Rancidity", "supported": false},
	"shamblerot-vectorium": {"id": "shamblerot-vectorium", "source_id": "000001053", "name": "Shamblerot Vectorium", "dp": 2, "force_dispositions": ["disruption"], "ability_id": "000010138", "ability_name": "Numberless Horde", "supported": false},
	"death-lords-chosen": {"id": "death-lords-chosen", "source_id": "000001054", "name": "Death Lord's Chosen", "dp": 2, "force_dispositions": ["priority-assets"], "ability_id": "000010142", "ability_name": "Deadly Vectors", "supported": false},
	"contagion-engines": {"id": "contagion-engines", "source_id": "000001168", "name": "Contagion Engines", "dp": 1, "force_dispositions": ["reconnaissance"], "ability_id": "000010943", "ability_name": "Warped and Rusted Animus", "supported": false},
	"paragons-of-putrescence": {"id": "paragons-of-putrescence", "source_id": "000001169", "name": "Paragons of Putrescence", "dp": 1, "force_dispositions": ["priority-assets"], "ability_id": "000010947", "ability_name": "Hypervirulent Strains", "supported": false},
}

const ENHANCEMENTS := {
	"daemon-weapon-of-nurgle": {"id": "000010123002", "name": "Daemon Weapon of Nurgle", "cost": 10, "detachment": DETACHMENT_ID},
	"furnace-of-plagues": {"id": "000010123003", "name": "Furnace of Plagues", "cost": 25, "detachment": DETACHMENT_ID},
	"arch-contaminator": {"id": "000010123004", "name": "Arch Contaminator", "cost": 25, "detachment": DETACHMENT_ID},
	"revolting-regeneration": {"id": "000010123005", "name": "Revolting Regeneration", "cost": 30, "detachment": DETACHMENT_ID},
	"insectile-murmuration": {"id": "000009729002", "name": "Insectile Murmuration", "cost": 15, "detachment": "flyblown-host", "plague_marines_only": true},
	"plagueveil": {"id": "000009729003", "name": "Plagueveil", "cost": 15, "detachment": "flyblown-host", "plague_marines_only": true},
}

const ENHANCEMENT_ELIGIBLE_SLUGS: Array[String] = []

const STRATAGEMS := {
	"putrid-detonation": {"id": "000010124002", "name": "Putrid Detonation", "cost": 1, "turn": "either", "phase": ["any"], "detachment": DETACHMENT_ID},
	"disgustingly-resilient": {"id": "000010124003", "name": "Disgustingly Resilient", "cost": 2, "turn": "either", "phase": ["shooting", "fight"], "detachment": DETACHMENT_ID},
	"plaguesurge": {"id": "000010124004", "name": "Plaguesurge", "cost": 2, "turn": "own", "phase": ["command"], "detachment": DETACHMENT_ID},
	"leechspore-eruption": {"id": "000010124005", "name": "Leechspore Eruption", "cost": 1, "turn": "own", "phase": ["command"], "detachment": DETACHMENT_ID},
	"overwhelming-generosity": {"id": "000010124006", "name": "Overwhelming Generosity", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": DETACHMENT_ID},
	"creeping-blight": {"id": "000010124007", "name": "Creeping Blight", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": DETACHMENT_ID},
	"nauseating-paroxysms": {"id": "000009730002", "name": "Nauseating Paroxysms", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "flyblown-host"},
	"droning-horror": {"id": "000009730003", "name": "Droning Horror", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "flyblown-host"},
	"eye-of-the-swarm": {"id": "000009730004", "name": "Eye of the Swarm", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "flyblown-host"},
}

static func _upper_keywords(keywords: Array) -> Array[String]:
	var out: Array[String] = []
	for kw: Variant in keywords:
		out.append(str(kw).strip_edges().to_upper())
	return out

static func _unit_is_death_guard(unit: Dictionary) -> bool:
	if str(unit.get("definition_id", "")).begins_with(DEFINITION_PREFIX):
		return true
	return "DEATH GUARD" in _upper_keywords(unit.get("keywords", []))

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

static func _squad_is_death_guard(state: Dictionary, squad: int) -> bool:
	for u: Dictionary in _squad_units(state, squad, false):
		if _unit_is_death_guard(u):
			return true
	return false

static func is_faction_player(state: Dictionary, owner: int) -> bool:
	for id_var: Variant in state.get("units", {}):
		var u: Dictionary = state.units[id_var]
		if int(u.get("owner", -1)) == owner and _unit_is_death_guard(u):
			return true
	return false

static func enable(state: Dictionary, detachments: Variant = {1: DETACHMENT_ID, 2: DETACHMENT_ID}) -> void:
	var det_map: Dictionary = detachments if detachments is Dictionary else {1: str(detachments), 2: str(detachments)}
	state["death_guard"] = {
		"enabled": true,
		"detachments": det_map,
		"plagues": {1: "rattlejoint-ague", 2: "rattlejoint-ague"},
		"secured_objectives": {},
		"verminous_haze_squads": [],
		"active_stratagems": {},
	}
	Capabilities.admit(state, "nurgles-gift", ID)
	Capabilities.admit(state, "virulent-vectorium", ID)
	if "flyblown-host" in det_map.values():
		Capabilities.admit(state, "flyblown-host", ID)
	for sq_var: Variant in state.get("squads", {}):
		var sq := int(sq_var)
		if _squad_is_death_guard(state, sq):
			Capabilities.admit_squad(state, sq, "nurgles-gift")

static func enabled(state: Dictionary) -> bool:
	return state.get("death_guard", {}).get("enabled", false)

static func detachment_for(state: Dictionary, owner: int) -> String:
	return str(state.get("death_guard", {}).get("detachments", {}).get(owner, DETACHMENT_ID))

static func select_plague(state: Dictionary, owner: int, plague: String) -> Dictionary:
	if not enabled(state) or plague not in PLAGUES:
		return {"error": "Invalid Death Guard plague: %s" % plague}
	state.death_guard.plagues[owner] = plague
	return {"ok": true, "plague": plague}

static func contagion_range_inches(state: Dictionary, owner: int) -> float:
	var round_num := int(state.get("round", 1))
	var base := 3.0 if round_num <= 1 else (6.0 if round_num == 2 else 9.0)
	if bool(state.death_guard.get("active_stratagems", {}).get("plaguesurge_%d" % owner, false)):
		base += 3.0
	return minf(12.0, base)

static func squad_is_afflicted(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	var target_owner := _squad_owner(state, squad)
	var dg_owner := 2 if target_owner == 1 else 1
	if not is_faction_player(state, dg_owner):
		return false
	var rng := contagion_range_inches(state, dg_owner)
	var targets := _squad_units(state, squad, true)
	if targets.is_empty():
		return false
	for tgt: Dictionary in targets:
		for id_var: Variant in state.get("units", {}):
			var u: Dictionary = state.units[id_var]
			if int(u.get("owner", -1)) == dg_owner and int(u.get("wounds", 0)) > 0 and _unit_is_death_guard(u):
				if tgt.position.distance_to(u.position) <= rng + float(tgt.get("base_radius_inches", 0.5)) + float(u.get("base_radius_inches", 0.5)):
					return true
		if detachment_for(state, dg_owner) == DETACHMENT_ID:
			for obj: Dictionary in state.get("mission", {}).get("objectives", []):
				if int(obj.get("controller", -1)) == dg_owner and Objectives.in_range(tgt, obj):
					return true
	return false

static func active_plague_for(state: Dictionary, squad: int) -> String:
	if not squad_is_afflicted(state, squad):
		return ""
	var dg_owner := 2 if _squad_owner(state, squad) == 1 else 1
	return str(state.death_guard.get("plagues", {}).get(dg_owner, "rattlejoint-ague"))

static func end_command(state: Dictionary) -> void:
	if not enabled(state):
		return
	var active := int(state.get("active", -1))
	if detachment_for(state, active) != DETACHMENT_ID:
		return
	for obj: Dictionary in state.get("mission", {}).get("objectives", []):
		if int(obj.get("controller", -1)) == active:
			obj["secured"] = active

static func end_turn(state: Dictionary) -> void:
	if not enabled(state):
		return
	var active := int(state.get("active", -1))
	var active_strats: Dictionary = state.death_guard.get("active_stratagems", {})
	for k: Variant in active_strats.keys():
		if k is int and _squad_owner(state, int(k)) == active:
			active_strats.erase(k)

static func feels_no_pain_for_unit(state: Dictionary, unit: Dictionary) -> Array:
	if enabled(state) and _unit_is_death_guard(unit) and str(unit.get("enhancement_id", "")) == "revolting-regeneration":
		return [{"target": 5, "against": "any"}]
	return []

static func move_penalty(state: Dictionary, squad: int) -> float:
	return 1.0 if active_plague_for(state, squad) == "scabrous-soulrot" else 0.0

static func defender_hit_modifier(state: Dictionary, _target_squad: int, _melee: bool) -> int:
	return 0

static func hit_bonus(state: Dictionary, squad: int, _model_id: int, _target_squad: int, melee: bool) -> int:
	if melee and active_plague_for(state, squad) == "skullsquirm-blight":
		return -1
	return 0

static func unit_has_cover(state: Dictionary, _target_squad: int) -> bool:
	return false

static func melee_attack_bonus(state: Dictionary, model_id: int, _weapon: Variant) -> int:
	if not enabled(state):
		return 0
	var u: Dictionary = state.get("units", {}).get(model_id, {})
	return 1 if str(u.get("enhancement_id", "")) == "furnace-of-plagues" else 0

static func apply_weapon_bonuses(state: Dictionary, _squad: int, model_id: int, _target_squad: int, melee: bool, profile: Dictionary) -> void:
	if not enabled(state):
		return
	var u: Dictionary = state.get("units", {}).get(model_id, {})
	if melee and str(u.get("enhancement_id", "")) == "furnace-of-plagues":
		if profile.get("strength") is int:
			profile["strength"] = int(profile.get("strength", 1)) + 1
		var kws: Dictionary = profile.get("keywords", {})
		kws["devastating-wounds"] = true
		profile["keywords"] = kws

static func _squad_is_plague_marines(state: Dictionary, squad: int) -> bool:
	for u: Dictionary in _squad_units(state, squad, false):
		var def_id := str(u.get("definition_id", ""))
		if def_id.ends_with(":plague-marines") or "PLAGUE MARINES" in _upper_keywords(u.get("keywords", [])):
			return true
	return false

static func select_verminous_haze_units(state: Dictionary, owner: int, squads: Array) -> Dictionary:
	if not enabled(state) or detachment_for(state, owner) != "flyblown-host":
		return {"error": "Verminous Haze requires the Flyblown Host detachment."}
	if squads.size() > 2:
		return {"error": "Verminous Haze can select at most 2 Plague Marines units."}
	var chosen: Array = state.death_guard.get("verminous_haze_squads", []).duplicate()
	for sq_var: Variant in squads:
		var sq := int(sq_var)
		if _squad_owner(state, sq) != owner or not _squad_is_plague_marines(state, sq):
			return {"error": "Verminous Haze can only select friendly Plague Marines units."}
		if sq not in chosen:
			chosen.append(sq)
	state.death_guard["verminous_haze_squads"] = chosen
	return {"ok": true, "squads": chosen.duplicate()}

static func has_infiltrators_override(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	if detachment_for(state, _squad_owner(state, squad)) != "flyblown-host":
		return false
	return squad in state.death_guard.get("verminous_haze_squads", [])

static func wound_reroll(state: Dictionary, squad: int, _model_id: int, target_squad: int, _melee: bool) -> String:
	if not enabled(state):
		return "none"
	for u: Dictionary in _squad_units(state, squad, true):
		if str(u.get("enhancement_id", "")) == "insectile-murmuration" and squad_is_afflicted(state, target_squad):
			return "ones"
	return "none"

static func damage_reduction(state: Dictionary, model_id: int, _damage_kind: String) -> int:
	if not enabled(state):
		return 0
	var u: Dictionary = state.get("units", {}).get(model_id, {})
	var sq := int(u.get("squad", -1))
	if state.death_guard.get("active_stratagems", {}).get(sq, {}).has("disgustingly-resilient"):
		return 1
	return 0
