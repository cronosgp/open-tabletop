extends RefCounted
## Adepta Sororitas (000000112) faction rules: Acts of Faith (000008466),
## Hallowed Martyrs (000000791: The Blood of Martyrs 000008468), Enhancements, Stratagems.

const Capabilities = preload("res://scripts/edition_11/capabilities.gd")

const ID := "adepta-sororitas-11e-hallowed-martyrs-v1"
const DETACHMENT_ID := "hallowed-martyrs"
const DEFINITION_PREFIX := "40kdc:11e:adepta-sororitas:"
const FACTION_NAME := "Adepta Sororitas"

const ACTS_OF_FAITH_ABILITY_ID := "000008466"

const DETACHMENTS := {
	"hallowed-martyrs": {"id": "hallowed-martyrs", "source_id": "000000791", "name": "Hallowed Martyrs", "dp": 3, "force_dispositions": ["take-and-hold", "priority-assets"], "ability_id": "000008468", "ability_name": "The Blood of Martyrs", "supported": true},
	"penitent-host": {"id": "penitent-host", "source_id": "000000878", "name": "Penitent Host", "dp": 2, "force_dispositions": ["purge-the-foe"], "ability_id": "000009028", "ability_name": "Desperate for Redemption", "supported": false},
	"bringers-of-flame": {"id": "bringers-of-flame", "source_id": "000000879", "name": "Bringers of Flame", "dp": 2, "force_dispositions": ["priority-assets"], "ability_id": "000009032", "ability_name": "Fervent Purgation", "supported": true},
	"army-of-faith": {"id": "army-of-faith", "source_id": "000000880", "name": "Army of Faith", "dp": 2, "force_dispositions": ["take-and-hold"], "ability_id": "000009036", "ability_name": "Sacred Rites", "supported": false},
	"champions-of-faith": {"id": "champions-of-faith", "source_id": "000001003", "name": "Champions of Faith", "dp": 2, "force_dispositions": ["disruption"], "ability_id": "000009830", "ability_name": "Righteous Purpose", "supported": false},
	"chorus-of-condemnation": {"id": "chorus-of-condemnation", "source_id": "000001155", "name": "Chorus of Condemnation", "dp": 1, "force_dispositions": ["reconnaissance"], "ability_id": "000010859", "ability_name": "Angelic Judgement", "supported": false},
	"sacred-champions": {"id": "sacred-champions", "source_id": "000001156", "name": "Sacred Champions", "dp": 1, "force_dispositions": ["take-and-hold"], "ability_id": "000010863", "ability_name": "Holy Quest", "supported": false},
	"sanctified-orators": {"id": "sanctified-orators", "source_id": "000001157", "name": "Sanctified Orators", "dp": 1, "force_dispositions": ["disruption"], "ability_id": "000010867", "ability_name": "Hymns of Battle", "supported": false},
}

const ENHANCEMENTS := {
	"saintly-example": {"id": "000008470002", "name": "Saintly Example", "cost": 10, "detachment": DETACHMENT_ID},
	"through-suffering-strength": {"id": "000008470003", "name": "Through Suffering, Strength", "cost": 25, "detachment": DETACHMENT_ID},
	"chaplet-of-sacrifice": {"id": "000008470004", "name": "Chaplet of Sacrifice", "cost": 25, "detachment": DETACHMENT_ID},
	"mantle-of-ophelia": {"id": "000008470005", "name": "Mantle of Ophelia", "cost": 20, "detachment": DETACHMENT_ID},
	"righteous-rage": {"id": "000009033002", "name": "Righteous Rage", "cost": 15, "detachment": "bringers-of-flame"},
	"manual-of-saint-griselda": {"id": "000009033003", "name": "Manual of Saint Griselda", "cost": 20, "detachment": "bringers-of-flame"},
	"fire-and-fury": {"id": "000009033004", "name": "Fire and Fury", "cost": 30, "detachment": "bringers-of-flame"},
	"iron-surplice-of-saint-istalela": {"id": "000009033005", "name": "Iron Surplice of Saint Istalela", "cost": 10, "detachment": "bringers-of-flame"},
}

const ENHANCEMENT_ELIGIBLE_SLUGS: Array[String] = []

const STRATAGEMS := {
	"divine-intervention": {"id": "000008469002", "name": "Divine Intervention", "cost": 1, "turn": "either", "phase": ["any"], "detachment": DETACHMENT_ID},
	"suffering-and-sacrifice": {"id": "000008469003", "name": "Suffering and Sacrifice", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": DETACHMENT_ID},
	"righteous-vengeance": {"id": "000008469004", "name": "Righteous Vengeance", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": DETACHMENT_ID},
	"sanctified-immolation": {"id": "000008469005", "name": "Sanctified Immolation", "cost": 1, "turn": "either", "phase": ["any"], "detachment": DETACHMENT_ID},
	"spirit-of-the-martyr": {"id": "000008469006", "name": "Spirit of the Martyr", "cost": 2, "turn": "either", "phase": ["fight"], "detachment": DETACHMENT_ID},
	"praise-the-fallen": {"id": "000008469007", "name": "Praise the Fallen", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": DETACHMENT_ID},
	"shield-of-aversion": {"id": "000009034002", "name": "Shield of Aversion", "cost": 1, "turn": "opponent", "phase": ["shooting", "fight"], "detachment": "bringers-of-flame"},
	"righteous-blows": {"id": "000009034003", "name": "Righteous Blows", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "bringers-of-flame"},
	"carry-forth-the-faithful": {"id": "000009034004", "name": "Carry Forth the Faithful", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "bringers-of-flame"},
	"cleansing-flames": {"id": "000009034005", "name": "Cleansing Flames", "cost": 2, "turn": "own", "phase": ["shooting"], "detachment": "bringers-of-flame"},
	"rites-of-fire": {"id": "000009034006", "name": "Rites of Fire", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "bringers-of-flame"},
	"blazing-ire": {"id": "000009034007", "name": "Blazing Ire", "cost": 2, "turn": "opponent", "phase": ["shooting"], "detachment": "bringers-of-flame"},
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
	if "ADEPTA SORORITAS" not in upper_kw or "CHARACTER" not in upper_kw or "EPIC HERO" in upper_kw:
		return false
	if enhancement_id == "mantle-of-ophelia":
		return _slug_of(identity) in ["canoness", "canoness-with-jump-pack", "palatine"]
	if enhancement_id == "iron-surplice-of-saint-istalela":
		return _slug_of(identity) in ["canoness", "palatine"] or "CANONESS" in upper_kw or "PALATINE" in upper_kw
	return true

static func _unit_is_sororitas(unit: Dictionary) -> bool:
	if str(unit.get("definition_id", "")).begins_with(DEFINITION_PREFIX):
		return true
	return "ADEPTA SORORITAS" in _upper_keywords(unit.get("keywords", []))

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

static func _squad_is_sororitas(state: Dictionary, squad: int) -> bool:
	for u: Dictionary in _squad_units(state, squad, false):
		if _unit_is_sororitas(u):
			return true
	return false

static func is_faction_player(state: Dictionary, owner: int) -> bool:
	for id_var: Variant in state.get("units", {}):
		var u: Dictionary = state.units[id_var]
		if int(u.get("owner", -1)) == owner and _unit_is_sororitas(u):
			return true
	return false

static func enable(state: Dictionary, detachments: Variant = {1: DETACHMENT_ID, 2: DETACHMENT_ID}) -> void:
	var det_map: Dictionary = detachments if detachments is Dictionary else {1: str(detachments), 2: str(detachments)}
	state["adepta_sororitas"] = {
		"enabled": true,
		"detachments": det_map,
		"miracle_dice": {1: [], 2: []},
		"acted_this_phase": {},
	}
	Capabilities.admit(state, "acts-of-faith", ID)
	Capabilities.admit(state, "hallowed-martyrs", ID)
	if "bringers-of-flame" in det_map.values():
		Capabilities.admit(state, "bringers-of-flame", ID)
	for sq_var: Variant in state.get("squads", {}):
		var sq := int(sq_var)
		if _squad_is_sororitas(state, sq):
			Capabilities.admit_squad(state, sq, "acts-of-faith")

static func enabled(state: Dictionary) -> bool:
	return state.get("adepta_sororitas", {}).get("enabled", false)

static func detachment_for(state: Dictionary, owner: int) -> String:
	return str(state.get("adepta_sororitas", {}).get("detachments", {}).get(owner, DETACHMENT_ID))

static func gain_miracle_die(state: Dictionary, owner: int, value: int) -> void:
	if not enabled(state) or value < 1 or value > 6:
		return
	var pool: Array = state.adepta_sororitas.miracle_dice.get(owner, [])
	pool.append(value)
	state.adepta_sororitas.miracle_dice[owner] = pool

static func consume_miracle_die(state: Dictionary, owner: int, squad: int, index: int) -> int:
	if not enabled(state) or not _squad_is_sororitas(state, squad):
		return 0
	var phase_key := "%d:%s:%d" % [int(state.get("turn", 1)), str(state.get("phase", "")), squad]
	if bool(state.adepta_sororitas.acted_this_phase.get(phase_key, false)):
		return 0
	var pool: Array = state.adepta_sororitas.miracle_dice.get(owner, [])
	if index < 0 or index >= pool.size():
		return 0
	var val := int(pool[index])
	pool.remove_at(index)
	state.adepta_sororitas.miracle_dice[owner] = pool
	state.adepta_sororitas.acted_this_phase[phase_key] = true
	return val

static func _squad_below_starting_strength(state: Dictionary, squad: int) -> bool:
	if not state.get("squads", {}).has(squad):
		return false
	var start_n := int(state.squads[squad].get("starting_strength", 1))
	var alive := _squad_units(state, squad, true)
	if start_n == 1:
		return alive.size() == 1 and int(alive[0].get("wounds", 1)) < int(alive[0].get("max_wounds", 1))
	return alive.size() < start_n

static func _squad_below_half_strength(state: Dictionary, squad: int) -> bool:
	if not state.get("squads", {}).has(squad):
		return false
	var start_n := int(state.squads[squad].get("starting_strength", 1))
	var alive := _squad_units(state, squad, true)
	if start_n == 1:
		return alive.size() == 1 and int(alive[0].get("wounds", 1)) * 2 < int(alive[0].get("max_wounds", 1))
	return alive.size() * 2 < start_n

static func hit_bonus(state: Dictionary, squad: int, _model_id: int, _target_squad: int, _melee: bool) -> int:
	if not enabled(state) or not _squad_is_sororitas(state, squad):
		return 0
	if detachment_for(state, _squad_owner(state, squad)) == DETACHMENT_ID and _squad_below_starting_strength(state, squad):
		return 1
	return 0

static func attacker_wound_modifier(state: Dictionary, squad: int, _model_id: int, _target_squad: int, _melee: bool) -> int:
	if not enabled(state) or not _squad_is_sororitas(state, squad):
		return 0
	if detachment_for(state, _squad_owner(state, squad)) == DETACHMENT_ID and _squad_below_half_strength(state, squad):
		return 1
	return 0

static func melee_attack_bonus(state: Dictionary, model_id: int, _weapon: Variant) -> int:
	if not enabled(state):
		return 0
	var u: Dictionary = state.get("units", {}).get(model_id, {})
	if str(u.get("enhancement_id", "")) == "through-suffering-strength":
		return 2 if int(u.get("wounds", 1)) < int(u.get("max_wounds", 1)) else 1
	return 0

static func apply_weapon_bonuses(state: Dictionary, squad: int, model_id: int, target_squad: int, melee: bool, profile: Dictionary) -> void:
	if not enabled(state) or melee or not _squad_is_sororitas(state, squad):
		return
	var owner := _squad_owner(state, squad)
	if detachment_for(state, owner) != "bringers-of-flame":
		return
	var kws: Dictionary = profile.get("keywords", {})
	kws["assault"] = true
	var model: Dictionary = state.get("units", {}).get(model_id, {})
	if not model.is_empty():
		for tgt: Dictionary in _squad_units(state, target_squad, true):
			if model.position.distance_to(tgt.position) <= 6.0 + float(model.get("base_radius_inches", 0.5)) + float(tgt.get("base_radius_inches", 0.5)):
				if profile.get("strength") is int:
					profile["strength"] = int(profile.get("strength", 0)) + 1
				break
	profile["keywords"] = kws

static func damage_reduction(state: Dictionary, model_id: int, _damage_kind: String) -> int:
	if not enabled(state):
		return 0
	var u: Dictionary = state.get("units", {}).get(model_id, {})
	if str(u.get("enhancement_id", "")) == "mantle-of-ophelia":
		return 100
	return 0
