extends RefCounted
## Tyranids (000000020) faction rules: Synapse & Shadow in the Warp,
## Invasion Fleet (000000748: Hyper-adaptations 000008356), Enhancements, Stratagems.

const Capabilities = preload("res://scripts/edition_11/capabilities.gd")

const ID := "tyranids-11e-invasion-fleet-v1"
const DETACHMENT_ID := "invasion-fleet"
const DEFINITION_PREFIX := "40kdc:11e:tyranids:"
const FACTION_NAME := "Tyranids"

const SYNAPSE_ABILITY_ID := "000008354"
const SHADOW_ABILITY_ID := "000008355"

const DETACHMENTS := {
	"invasion-fleet": {"id": "invasion-fleet", "source_id": "000000748", "name": "Invasion Fleet", "dp": 3, "force_dispositions": ["priority-assets", "take-and-hold"], "ability_id": "000008356", "ability_name": "Hyper-adaptations", "supported": true},
	"crusher-stampede": {"id": "crusher-stampede", "source_id": "000000769", "name": "Crusher Stampede", "dp": 2, "force_dispositions": ["purge-the-foe"], "ability_id": "000008403", "ability_name": "Enraged Behemoths", "supported": true},
	"unending-swarm": {"id": "unending-swarm", "source_id": "000000770", "name": "Unending Swarm", "dp": 2, "force_dispositions": ["take-and-hold"], "ability_id": "000008407", "ability_name": "Insurmountable Odds", "supported": false},
	"assimilation-swarm": {"id": "assimilation-swarm", "source_id": "000000771", "name": "Assimilation Swarm", "dp": 2, "force_dispositions": ["priority-assets"], "ability_id": "000008411", "ability_name": "Feed the Swarm", "supported": false},
	"vanguard-onslaught": {"id": "vanguard-onslaught", "source_id": "000000772", "name": "Vanguard Onslaught", "dp": 2, "force_dispositions": ["reconnaissance"], "ability_id": "000008415", "ability_name": "Questing Tendrils", "supported": false},
	"synaptic-nexus": {"id": "synaptic-nexus", "source_id": "000000773", "name": "Synaptic Nexus", "dp": 2, "force_dispositions": ["disruption"], "ability_id": "000008420", "ability_name": "Synaptic Imperatives", "supported": false},
	"warrior-bioform-onslaught": {"id": "warrior-bioform-onslaught", "source_id": "000000982", "name": "Warrior Bioform Onslaught", "dp": 1, "force_dispositions": ["take-and-hold"], "ability_id": "000009736", "ability_name": "Leader-beasts", "supported": false},
	"subterranean-assault": {"id": "subterranean-assault", "source_id": "000001057", "name": "Subterranean Assault", "dp": 3, "force_dispositions": ["reconnaissance", "disruption"], "ability_id": "000010146", "ability_name": "Surprise Assault", "supported": false},
	"ambush-predators": {"id": "ambush-predators", "source_id": "000001197", "name": "Ambush Predators", "dp": 1, "force_dispositions": ["disruption"], "ability_id": "000010935", "ability_name": "Mindhunger", "supported": false},
	"talons-of-the-norn-queen": {"id": "talons-of-the-norn-queen", "source_id": "000001198", "name": "Talons of the Norn Queen", "dp": 1, "force_dispositions": ["take-and-hold"], "ability_id": "000010939", "ability_name": "Higher Imperatives", "supported": false},
}

const ENHANCEMENTS := {
	"alien-cunning": {"id": "000008348002", "name": "Alien Cunning", "cost": 30, "detachment": DETACHMENT_ID},
	"perfectly-adapted": {"id": "000008348003", "name": "Perfectly Adapted", "cost": 15, "detachment": DETACHMENT_ID},
	"synaptic-linchpin": {"id": "000008348004", "name": "Synaptic Linchpin", "cost": 20, "detachment": DETACHMENT_ID},
	"adaptive-biology": {"id": "000008348005", "name": "Adaptive Biology", "cost": 25, "detachment": DETACHMENT_ID},
	"ominous-presence": {"id": "000008404002", "name": "Ominous Presence", "cost": 15, "detachment": "crusher-stampede", "monster_only": true},
	"enraged-reserves": {"id": "000008404003", "name": "Enraged Reserves", "cost": 20, "detachment": "crusher-stampede", "monster_only": true},
	"null-nodules": {"id": "000008404004", "name": "Null Nodules", "cost": 10, "detachment": "crusher-stampede", "monster_only": true},
	"monstrous-nemesis": {"id": "000008404005", "name": "Monstrous Nemesis", "cost": 25, "detachment": "crusher-stampede", "monster_only": true},
}

const ENHANCEMENT_ELIGIBLE_SLUGS: Array[String] = []

const STRATAGEMS := {
	"rapid-regeneration": {"id": "000008349002", "name": "Rapid Regeneration", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": DETACHMENT_ID},
	"adrenal-surge": {"id": "000008349003", "name": "Adrenal Surge", "cost": 2, "turn": "either", "phase": ["fight"], "detachment": DETACHMENT_ID},
	"death-frenzy": {"id": "000008349004", "name": "Death Frenzy", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": DETACHMENT_ID},
	"overrun": {"id": "000008349005", "name": "Overrun", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": DETACHMENT_ID},
	"predatory-imperative": {"id": "000008349006", "name": "Predatory Imperative", "cost": 1, "turn": "own", "phase": ["command"], "detachment": DETACHMENT_ID},
	"endless-swarm": {"id": "000008349007", "name": "Endless Swarm", "cost": 1, "turn": "own", "phase": ["command"], "detachment": DETACHMENT_ID},
	"corrosive-viscera": {"id": "000008422002", "name": "Corrosive Viscera", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "crusher-stampede"},
	"rampaging-monstrosities": {"id": "000008422003", "name": "Rampaging Monstrosities", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "crusher-stampede"},
	"savage-roar": {"id": "000008422004", "name": "Savage Roar", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "crusher-stampede"},
	"untrammelled-ferocity": {"id": "000008422005", "name": "Untrammelled Ferocity", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "crusher-stampede"},
	"swarm-guided-salvoes": {"id": "000008422006", "name": "Swarm-guided Salvoes", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "crusher-stampede"},
	"massive-impact": {"id": "000008422007", "name": "Massive Impact", "cost": 1, "turn": "own", "phase": ["charge"], "detachment": "crusher-stampede"},
}

static func enhancement_allowed_for_unit(enhancement_id: String, _identity: String, keywords: Array) -> bool:
	if not ENHANCEMENTS.has(enhancement_id):
		return false
	var upper_kw := _upper_keywords(keywords)
	if "TYRANIDS" not in upper_kw or "CHARACTER" not in upper_kw or "EPIC HERO" in upper_kw:
		return false
	if bool(ENHANCEMENTS[enhancement_id].get("monster_only", false)):
		return "MONSTER" in upper_kw
	return true

static func _upper_keywords(keywords: Array) -> Array[String]:
	var out: Array[String] = []
	for kw: Variant in keywords:
		out.append(str(kw).strip_edges().to_upper())
	return out

static func _unit_is_tyranids(unit: Dictionary) -> bool:
	if str(unit.get("definition_id", "")).begins_with(DEFINITION_PREFIX):
		return true
	return "TYRANIDS" in _upper_keywords(unit.get("keywords", []))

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

static func _squad_is_tyranids(state: Dictionary, squad: int) -> bool:
	for u: Dictionary in _squad_units(state, squad, false):
		if _unit_is_tyranids(u): return true
	return false

static func is_faction_player(state: Dictionary, owner: int) -> bool:
	for id_var: Variant in state.get("units", {}):
		var u: Dictionary = state.units[id_var]
		if int(u.get("owner", -1)) == owner and _unit_is_tyranids(u): return true
	return false

static func enable(state: Dictionary, detachments: Variant = {1: DETACHMENT_ID, 2: DETACHMENT_ID}) -> void:
	var det_map: Dictionary = detachments if detachments is Dictionary else {1: str(detachments), 2: str(detachments)}
	state["tyranids"] = {
		"enabled": true,
		"detachments": det_map,
		"hyper_adaptations": {1: "swarming-instincts", 2: "swarming-instincts"},
		"shadow_used": {},
	}
	Capabilities.admit(state, "synapse", ID)
	Capabilities.admit(state, "invasion-fleet", ID)
	if "crusher-stampede" in det_map.values():
		Capabilities.admit(state, "crusher-stampede", ID)
	for sq_var: Variant in state.get("squads", {}):
		var sq := int(sq_var)
		if _squad_is_tyranids(state, sq):
			Capabilities.admit_squad(state, sq, "synapse")

static func enabled(state: Dictionary) -> bool:
	return state.get("tyranids", {}).get("enabled", false)

static func detachment_for(state: Dictionary, owner: int) -> String:
	return str(state.get("tyranids", {}).get("detachments", {}).get(owner, DETACHMENT_ID))

static func select_hyper_adaptation(state: Dictionary, owner: int, adaptation: String) -> Dictionary:
	if not enabled(state) or adaptation not in ["swarming-instincts", "hyper-aggression", "hive-predators"]:
		return {"error": "Adaptation must be swarming-instincts, hyper-aggression, or hive-predators."}
	state.tyranids.hyper_adaptations[owner] = adaptation
	return {"ok": true, "adaptation": adaptation}

static func use_shadow_in_the_warp(state: Dictionary, owner: int) -> Dictionary:
	if not enabled(state):
		return {"error": "Tyranids rules are not enabled."}
	if bool(state.tyranids.shadow_used.get(owner, false)):
		return {"error": "Shadow in the Warp can only be used once per battle."}
	state.tyranids.shadow_used[owner] = true
	return {"ok": true, "battle_shock_penalty": -1}

static func in_synapse_range(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not _squad_is_tyranids(state, squad):
		return false
	var owner := _squad_owner(state, squad)
	var units := _squad_units(state, squad, true)
	for u: Dictionary in units:
		if "SYNAPSE" in _upper_keywords(u.get("keywords", [])):
			return true
	for id_var: Variant in state.get("units", {}):
		var syn: Dictionary = state.units[id_var]
		if int(syn.get("owner", -1)) != owner or int(syn.get("wounds", 0)) <= 0: continue
		if "SYNAPSE" in _upper_keywords(syn.get("keywords", [])):
			var radius := 9.0 if str(syn.get("enhancement_id", "")) == "synaptic-linchpin" else 6.0
			for u: Dictionary in units:
				if u.position.distance_to(syn.position) <= radius + float(u.get("base_radius_inches", 0.5)) + float(syn.get("base_radius_inches", 0.5)):
					return true
	return false

static func feels_no_pain_for_unit(state: Dictionary, unit: Dictionary) -> Array:
	if not enabled(state) or str(unit.get("enhancement_id", "")) != "adaptive-biology":
		return []
	if int(unit.get("wounds", 1)) < int(unit.get("max_wounds", 1)):
		return [{"target": 4, "against": "any"}]
	return [{"target": 5, "against": "any"}]

static func _target_has_any_keyword(state: Dictionary, target_squad: int, wanted: Array[String]) -> bool:
	for u: Dictionary in _squad_units(state, target_squad, false):
		var kws := _upper_keywords(u.get("keywords", []))
		for w: String in wanted:
			if w in kws: return true
	return false

static func _unit_is_tyranid_monster(u: Dictionary) -> bool:
	return _unit_is_tyranids(u) and "MONSTER" in _upper_keywords(u.get("keywords", []))

static func _squad_strength_ratio(state: Dictionary, squad: int) -> Dictionary:
	var alive := _squad_units(state, squad, true)
	var all := _squad_units(state, squad, false)
	var start_n := int(state.get("squads", {}).get(squad, {}).get("starting_strength", maxi(1, all.size())))
	var below_start := false
	var below_half := false
	if start_n <= 1:
		if alive.size() == 1:
			var w := int(alive[0].get("wounds", 1))
			var mw := int(alive[0].get("max_wounds", 1))
			below_start = w < mw
			below_half = w * 2 < mw
	else:
		below_start = alive.size() < start_n
		below_half = alive.size() * 2 < start_n
	return {"below_starting": below_start, "below_half": below_half}

static func hit_bonus(state: Dictionary, squad: int, model_id: int, _target_squad: int, _melee: bool) -> int:
	if not enabled(state) or detachment_for(state, _squad_owner(state, squad)) != "crusher-stampede":
		return 0
	var u: Dictionary = state.get("units", {}).get(model_id, {})
	if not _unit_is_tyranid_monster(u):
		return 0
	var status := _squad_strength_ratio(state, squad)
	return 1 if bool(status.below_starting) else 0

static func attacker_wound_modifier(state: Dictionary, squad: int, model_id: int, target_squad: int, melee: bool) -> int:
	if not enabled(state):
		return 0
	var u: Dictionary = state.get("units", {}).get(model_id, {})
	var bonus := 0
	if detachment_for(state, _squad_owner(state, squad)) == "crusher-stampede" and _unit_is_tyranid_monster(u):
		var status := _squad_strength_ratio(state, squad)
		if bool(status.below_half):
			bonus += 1
	if melee and str(u.get("enhancement_id", "")) == "monstrous-nemesis" and _target_has_any_keyword(state, target_squad, ["MONSTER", "VEHICLE"]):
		bonus += 1
	return bonus

static func oc_bonus(state: Dictionary, model_id: int) -> int:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return 0
	var u: Dictionary = state.units[model_id]
	var bonus := 0
	if str(u.get("enhancement_id", "")) == "ominous-presence":
		bonus += 3
	var sq := int(u.get("squad", -1))
	if detachment_for(state, _squad_owner(state, sq)) == "crusher-stampede" and _unit_is_tyranid_monster(u):
		var status := _squad_strength_ratio(state, sq)
		var shocked := bool(state.get("squads", {}).get(sq, {}).get("battle_shocked", false))
		if not bool(status.below_starting) and not shocked:
			bonus += 2
	return bonus

static func apply_weapon_bonuses(state: Dictionary, squad: int, _model_id: int, target_squad: int, melee: bool, profile: Dictionary) -> void:
	if not enabled(state) or not _squad_is_tyranids(state, squad):
		return
	if melee and in_synapse_range(state, squad):
		profile["strength"] = int(profile.get("strength", 0)) + 1
	var owner := _squad_owner(state, squad)
	if detachment_for(state, owner) != DETACHMENT_ID:
		return
	var adapt := str(state.tyranids.hyper_adaptations.get(owner, ""))
	var kws: Dictionary = profile.get("keywords", {})
	if adapt == "swarming-instincts" and _target_has_any_keyword(state, target_squad, ["INFANTRY", "SWARM"]):
		kws["sustained-hits"] = maxi(int(kws.get("sustained-hits", 0)), 1)
	elif adapt == "hyper-aggression" and _target_has_any_keyword(state, target_squad, ["MONSTER", "VEHICLE"]):
		kws["lethal-hits"] = true
	elif adapt == "hive-predators" and _target_has_any_keyword(state, target_squad, ["CHARACTER"]):
		kws["precision"] = true
	profile["keywords"] = kws
