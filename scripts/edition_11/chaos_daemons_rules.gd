extends RefCounted
## Chaos Daemons (000000025) faction rules: The Shadow of Chaos (000008433),
## Daemonic Pact (000008434), Daemonic Incursion (000000779: Warp Rifts 000008436),
## Enhancements, and Stratagems.

const Capabilities = preload("res://scripts/edition_11/capabilities.gd")
const Objectives = preload("res://scripts/edition_11/objectives.gd")
const RandomStat = preload("res://scripts/edition_11/random_characteristic.gd")

const ID := "chaos-daemons-11e-daemonic-incursion-v1"
const DETACHMENT_ID := "daemonic-incursion"
const DEFINITION_PREFIX := "40kdc:11e:chaos-daemons:"
const FACTION_NAME := "Chaos Daemons"

const SHADOW_OF_CHAOS_ABILITY_ID := "000008433"
const WARP_RIFTS_ABILITY_ID := "000008436"

const GREATER_DAEMON_SLUGS := [
	"bloodthirster",
	"great-unclean-one",
	"kairos-fateweaver",
	"chaos-daemons-keeper-of-secrets",
	"lord-of-change",
	"rotigus",
	"chaos-daemons-shalaxi-helbane",
	"skarbrand",
]

const DETACHMENTS := {
	"daemonic-incursion": {
		"id": "daemonic-incursion",
		"source_id": "000000779",
		"name": "Daemonic Incursion",
		"dp": 3,
		"force_dispositions": ["take-and-hold", "disruption"],
		"ability_id": "000008436",
		"ability_name": "Warp Rifts",
		"supported": true,
	},
	"legion-of-excess": {
		"id": "legion-of-excess",
		"source_id": "000000997",
		"name": "Legion of Excess",
		"dp": 2,
		"force_dispositions": ["priority-assets"],
		"ability_id": "000009805",
		"ability_name": "Seductive Gambit",
		"supported": false,
	},
	"scintillating-legion": {
		"id": "scintillating-legion",
		"source_id": "000000998",
		"name": "Scintillating Legion",
		"dp": 2,
		"force_dispositions": ["priority-assets"],
		"ability_id": "000009809",
		"ability_name": "Fates in Flux",
		"supported": false,
	},
	"blood-legion": {
		"id": "blood-legion",
		"source_id": "000000999",
		"name": "Blood Legion",
		"dp": 2,
		"force_dispositions": ["purge-the-foe"],
		"ability_id": "000009814",
		"ability_name": "Blood Tainted",
		"supported": true,
	},
	"plague-legion": {
		"id": "plague-legion",
		"source_id": "000001000",
		"name": "Plague Legion",
		"dp": 2,
		"force_dispositions": ["take-and-hold"],
		"ability_id": "000009818",
		"ability_name": "Melancholic Miasma",
		"supported": false,
	},
	"shadow-legion": {
		"id": "shadow-legion",
		"source_id": "000001027",
		"name": "Shadow Legion",
		"dp": 2,
		"force_dispositions": ["purge-the-foe"],
		"ability_id": "000009978",
		"ability_name": "First Prince of Chaos",
		"supported": false,
	},
	"cavalcade-of-chaos": {
		"id": "cavalcade-of-chaos",
		"source_id": "000001175",
		"name": "Cavalcade of Chaos",
		"dp": 1,
		"force_dispositions": ["disruption"],
		"ability_id": "000011019",
		"ability_name": "Unholy Avalanche",
		"supported": false,
	},
	"lords-of-the-warp": {
		"id": "lords-of-the-warp",
		"source_id": "000001176",
		"name": "Lords of the Warp",
		"dp": 1,
		"force_dispositions": ["take-and-hold"],
		"ability_id": "000011023",
		"ability_name": "Loci of Power",
		"supported": false,
	},
	"warptide": {
		"id": "warptide",
		"source_id": "000001177",
		"name": "Warptide",
		"dp": 1,
		"force_dispositions": ["reconnaissance"],
		"ability_id": "000011027",
		"ability_name": "Shudderblink",
		"supported": false,
	},
}

const ENHANCEMENTS := {
	"argath-the-king-of-blades": {"id": "000008438002", "name": "A'rgath, the King of Blades", "cost": 20, "detachment": DETACHMENT_ID, "god": "KHORNE"},
	"soulstealer": {"id": "000008438003", "name": "Soulstealer", "cost": 15, "detachment": DETACHMENT_ID, "god": "SLAANESH"},
	"the-endless-gift": {"id": "000008438004", "name": "The Endless Gift", "cost": 30, "detachment": DETACHMENT_ID, "god": "NURGLE"},
	"the-everstave": {"id": "000008438005", "name": "The Everstave", "cost": 25, "detachment": DETACHMENT_ID, "god": "TZEENTCH"},
	"slaughterthirst": {"id": "000009815002", "name": "Slaughterthirst (Aura)", "cost": 25, "detachment": "blood-legion", "god": "KHORNE"},
	"furys-cage": {"id": "000009815003", "name": "Fury's Cage", "cost": 20, "detachment": "blood-legion", "god": "KHORNE", "requires_monster": true},
	"brazenmaw": {"id": "000009815004", "name": "Brazenmaw", "cost": 15, "detachment": "blood-legion", "god": "KHORNE"},
	"gateway-unto-damnation": {"id": "000009815005", "name": "Gateway Unto Damnation", "cost": 10, "detachment": "blood-legion", "god": "KHORNE", "requires_monster": true},
}

const ENHANCEMENT_ELIGIBLE_SLUGS: Array[String] = []

const STRATAGEMS := {
	"corrupt-realspace": {"id": "000008437002", "name": "Corrupt Realspace", "cost": 1, "turn": "either", "phase": ["command"], "detachment": DETACHMENT_ID},
	"warp-surge": {"id": "000008437003", "name": "Warp Surge", "cost": 1, "turn": "own", "phase": ["charge"], "detachment": DETACHMENT_ID},
	"draught-of-terror": {"id": "000008437004", "name": "Draught of Terror", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": DETACHMENT_ID},
	"denizens-of-the-warp": {"id": "000008437005", "name": "Denizens of the Warp", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": DETACHMENT_ID},
	"the-realm-of-chaos": {"id": "000008437006", "name": "The Realm of Chaos", "cost": 1, "turn": "opponent", "phase": ["any"], "detachment": DETACHMENT_ID},
	"daemonic-invulnerability": {"id": "000008437007", "name": "Daemonic Invulnerability", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": DETACHMENT_ID},
	"wrath-undeniable": {"id": "000009816002", "name": "Wrath Undeniable", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "blood-legion"},
	"gore-hungry-onslaught": {"id": "000009816003", "name": "Gore-Hungry Onslaught", "cost": 1, "turn": "own", "phase": ["movement", "charge"], "detachment": "blood-legion"},
	"skulls-beget-blood": {"id": "000009816004", "name": "Skulls Beget Blood", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "blood-legion"},
	"blood-begets-skulls": {"id": "000009816005", "name": "Blood Begets Skulls", "cost": 1, "turn": "own", "phase": ["charge"], "detachment": "blood-legion"},
	"fools-flight": {"id": "000009816006", "name": "Fools' Flight", "cost": 2, "turn": "opponent", "phase": ["movement"], "detachment": "blood-legion"},
	"sheathed-in-brass": {"id": "000009816007", "name": "Sheathed in Brass", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": "blood-legion"},
}

static func _upper_keywords(keywords: Array) -> Array[String]:
	var out: Array[String] = []
	for kw: Variant in keywords:
		out.append(str(kw).strip_edges().to_upper())
	return out

static func _slug_of(identity: String) -> String:
	return identity.get_slice(":", 3) if identity.count(":") >= 3 else identity

static func enhancement_allowed_for_unit(enhancement_id: String, _identity: String, keywords: Array) -> bool:
	if not ENHANCEMENTS.has(enhancement_id):
		return false
	var upper_kw := _upper_keywords(keywords)
	if "LEGIONES DAEMONICA" not in upper_kw or "CHARACTER" not in upper_kw or "EPIC HERO" in upper_kw:
		return false
	if bool(ENHANCEMENTS[enhancement_id].get("requires_monster", false)) and "MONSTER" not in upper_kw:
		return false
	var req_god := str(ENHANCEMENTS[enhancement_id].get("god", ""))
	return req_god.is_empty() or req_god in upper_kw

static func _unit_is_daemon(unit: Dictionary) -> bool:
	if str(unit.get("definition_id", "")).begins_with(DEFINITION_PREFIX):
		return true
	return "LEGIONES DAEMONICA" in _upper_keywords(unit.get("keywords", []))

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

static func _squad_is_daemon(state: Dictionary, squad: int) -> bool:
	for u: Dictionary in _squad_units(state, squad, false):
		if _unit_is_daemon(u):
			return true
	return false

static func is_faction_player(state: Dictionary, owner: int) -> bool:
	for id_var: Variant in state.get("units", {}):
		var u: Dictionary = state.units[id_var]
		if int(u.get("owner", -1)) == owner and _unit_is_daemon(u):
			return true
	return false

static func enable(state: Dictionary, detachments: Variant = {1: DETACHMENT_ID, 2: DETACHMENT_ID}) -> void:
	var det_map := {}
	if detachments is Dictionary:
		det_map = detachments
	elif detachments is String:
		det_map = {1: str(detachments), 2: str(detachments)}
	state["chaos_daemons"] = {
		"enabled": true,
		"detachments": det_map,
		"corrupted_objectives": {},
		"blood_tainted_objectives": {},
		"active_stratagems": {},
	}
	Capabilities.admit(state, "the-shadow-of-chaos", ID)
	Capabilities.admit(state, "daemonic-incursion", ID)
	if "blood-legion" in det_map.values():
		Capabilities.admit(state, "blood-legion", ID)
	for sq_var: Variant in state.get("squads", {}):
		var sq := int(sq_var)
		if _squad_is_daemon(state, sq):
			Capabilities.admit_squad(state, sq, "the-shadow-of-chaos")

static func enabled(state: Dictionary) -> bool:
	return state.get("chaos_daemons", {}).get("enabled", false)

static func detachment_for(state: Dictionary, owner: int) -> String:
	return str(state.get("chaos_daemons", {}).get("detachments", {}).get(owner, DETACHMENT_ID))

static func _zone_bounds_x(state: Dictionary) -> Vector2:
	return Vector2(float(state.get("board_width", 60.0)), float(state.get("dz_depth", 12.0)))

static func position_in_shadow_of_chaos(state: Dictionary, owner: int, pos: Vector2) -> bool:
	if not enabled(state) or not is_faction_player(state, owner):
		return false
	var dims := _zone_bounds_x(state)
	var board_w := dims.x
	var dz := dims.y
	var in_own_dz := (pos.x <= dz) if owner == 1 else (pos.x >= board_w - dz)
	if in_own_dz:
		return true
	var opp_dz := (pos.x >= board_w - dz) if owner == 1 else (pos.x <= dz)
	var in_nml := not in_own_dz and not opp_dz
	var nml_total := 0
	var nml_owned := 0
	var opp_total := 0
	var opp_owned := 0
	for obj: Dictionary in state.get("mission", {}).get("objectives", []):
		var opos: Vector2 = obj.get("position", obj.get("bounds", Rect2()).get_center() if obj.get("bounds") is Rect2 else Vector2.ZERO)
		var ox := opos.x
		var o_own_dz := (ox <= dz) if owner == 1 else (ox >= board_w - dz)
		var o_opp_dz := (ox >= board_w - dz) if owner == 1 else (ox <= dz)
		var controlled := int(obj.get("controller", -1)) == owner
		if state.chaos_daemons.get("corrupted_objectives", {}).get(str(obj.get("id", obj.get("name", ""))), -1) == owner:
			if pos.distance_to(opos) <= 6.0:
				return true
		if o_opp_dz:
			opp_total += 1
			if controlled: opp_owned += 1
		elif not o_own_dz:
			nml_total += 1
			if controlled: nml_owned += 1
	if in_nml and nml_total > 0 and nml_owned * 2 >= nml_total:
		return true
	if opp_dz and opp_total > 0 and opp_owned * 2 >= opp_total:
		return true
	return false

static func squad_in_shadow_of_chaos(state: Dictionary, owner: int, squad: int) -> bool:
	var units := _squad_units(state, squad, true)
	if units.is_empty():
		return false
	for u: Dictionary in units:
		if not position_in_shadow_of_chaos(state, owner, u.position):
			return false
	return true

static func near_greater_daemon_aura(state: Dictionary, owner: int, pos: Vector2) -> bool:
	for id_var: Variant in state.get("units", {}):
		var u: Dictionary = state.units[id_var]
		if int(u.get("owner", -1)) != owner or int(u.get("wounds", 0)) <= 0:
			continue
		if _slug_of(str(u.get("definition_id", ""))) in GREATER_DAEMON_SLUGS:
			if u.position.distance_to(pos) <= 6.0 + float(u.get("base_radius_inches", 1.5)):
				return true
	return false

static func end_turn(state: Dictionary) -> void:
	if not enabled(state):
		return
	var active := int(state.get("active", -1))
	var active_strats: Dictionary = state.chaos_daemons.get("active_stratagems", {})
	for sq_key: Variant in active_strats.keys():
		var sq := int(sq_key)
		if int(active_strats[sq_key].get("turn", -1)) == int(state.get("turn", -2)) and _squad_owner(state, sq) == active:
			active_strats.erase(sq_key)

static func feels_no_pain_for_unit(state: Dictionary, unit: Dictionary) -> Array:
	var result: Array = []
	if bool(unit.get("cd_shining_aegis", false)):
		result.append({"target": 5, "against": "any"})
	if enabled(state) and _unit_is_daemon(unit) and str(unit.get("enhancement_id", "")) == "the-endless-gift":
		result.append({"target": 5, "against": "any"})
	return result

static func melee_attack_bonus(state: Dictionary, model_id: int, _weapon: Variant) -> int:
	if not enabled(state):
		return 0
	var model: Dictionary = state.get("units", {}).get(model_id, {})
	if str(model.get("enhancement_id", "")) != "argath-the-king-of-blades":
		return 0
	return 2 if position_in_shadow_of_chaos(state, int(model.get("owner", -1)), model.position) else 1

static func apply_weapon_bonuses(state: Dictionary, squad: int, model_id: int, target_squad: int, melee: bool, profile: Dictionary) -> void:
	if not enabled(state) or not _squad_is_daemon(state, squad):
		return
	var model: Dictionary = state.get("units", {}).get(model_id, {})
	var owner := _squad_owner(state, squad)
	var enh := str(model.get("enhancement_id", ""))
	if melee and enh == "argath-the-king-of-blades":
		var bonus := 2 if position_in_shadow_of_chaos(state, owner, model.position) else 1
		profile["strength"] = int(profile.get("strength", 0)) + bonus
	elif not melee and enh == "the-everstave":
		var bonus := 2 if position_in_shadow_of_chaos(state, owner, model.position) else 1
		profile["strength"] = int(profile.get("strength", 0)) + bonus
		profile["range_inches"] = float(profile.get("range_inches", 0.0)) + float(3 * bonus)
	var strats: Dictionary = state.chaos_daemons.get("active_stratagems", {}).get(squad, {})
	if strats.has("draught-of-terror"):
		profile["ap"] = int(profile.get("ap", 0)) - 1
		if bool(state.get("squads", {}).get(target_squad, {}).get("battle_shocked", false)):
			var _target_id := target_squad

static func wound_reroll(state: Dictionary, squad: int, _model_id: int, target_squad: int, _melee: bool) -> String:
	if not enabled(state) or not _squad_is_daemon(state, squad):
		return "none"
	if state.chaos_daemons.get("active_stratagems", {}).get(squad, {}).has("draught-of-terror"):
		if bool(state.get("squads", {}).get(target_squad, {}).get("battle_shocked", false)):
			return "all"
	return "none"

static func _squad_is_khorne_daemon(state: Dictionary, squad: int) -> bool:
	for u: Dictionary in _squad_units(state, squad, true):
		var kw := _upper_keywords(u.get("keywords", []))
		if _unit_is_daemon(u) and "KHORNE" in kw:
			return true
	return false

static func charge_modifier(state: Dictionary, squad: int) -> int:
	if not enabled(state):
		return 0
	for u: Dictionary in _squad_units(state, squad, true):
		if str(u.get("enhancement_id", "")) == "brazenmaw":
			return 2
	return 0

static func charge_after_advance(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	var strats: Dictionary = state.chaos_daemons.get("active_stratagems", {}).get(squad, {})
	return strats.has("warp-surge") or strats.has("blood-begets-skulls")

static func murdercall_eligible_squads(state: Dictionary, enemy_squad: int) -> Array[int]:
	var eligible: Array[int] = []
	if not enabled(state):
		return eligible
	var enemy_owner := _squad_owner(state, enemy_squad)
	var owner := 2 if enemy_owner == 1 else 1
	if detachment_for(state, owner) != "blood-legion":
		return eligible
	var enemies := _squad_units(state, enemy_squad, true)
	if enemies.is_empty():
		return eligible
	for sq_var: Variant in state.get("squads", {}):
		var sq := int(sq_var)
		if _squad_owner(state, sq) != owner or not _squad_is_khorne_daemon(state, sq):
			continue
		for u: Dictionary in _squad_units(state, sq, true):
			var close := false
			for tgt: Dictionary in enemies:
				if "AIRCRAFT" in _upper_keywords(tgt.get("keywords", [])):
					continue
				if u.position.distance_to(tgt.position) <= 8.0 + float(u.get("base_radius_inches", 0.5)) + float(tgt.get("base_radius_inches", 0.5)):
					close = true
					break
			if close:
				eligible.append(sq)
				break
	return eligible

static func record_blood_tainted_objective(state: Dictionary, owner: int, objective_id: String) -> Dictionary:
	if not enabled(state) or detachment_for(state, owner) != "blood-legion" or objective_id.is_empty():
		return {"error": "Blood Tainted requires Blood Legion detachment and a valid objective ID."}
	if not state.chaos_daemons.has("blood_tainted_objectives"):
		state.chaos_daemons["blood_tainted_objectives"] = {}
	state.chaos_daemons.blood_tainted_objectives[objective_id] = owner
	for obj: Dictionary in state.get("mission", {}).get("objectives", []):
		if str(obj.get("id", obj.get("name", ""))) == objective_id:
			obj["secured"] = owner
	return {"ok": true, "objective_id": objective_id, "owner": owner}

static func apply_stratagem(state: Dictionary, owner: int, squad: int, stratagem_id: String, objective_id: String = "") -> Dictionary:
	if not enabled(state) or not STRATAGEMS.has(stratagem_id):
		return {"error": "Unknown Chaos Daemons stratagem: %s" % stratagem_id}
	if str(STRATAGEMS[stratagem_id].get("detachment", "")) != detachment_for(state, owner):
		return {"error": "Stratagem %s is not active for this detachment." % stratagem_id}
	if _squad_owner(state, squad) != owner or not _squad_is_daemon(state, squad):
		return {"error": "Stratagem %s is not eligible for this Chaos Daemons squad." % stratagem_id}
	if stratagem_id == "corrupt-realspace" and not objective_id.is_empty():
		state.chaos_daemons.corrupted_objectives[objective_id] = owner
	if not state.chaos_daemons.active_stratagems.has(squad):
		state.chaos_daemons.active_stratagems[squad] = {}
	state.chaos_daemons.active_stratagems[squad][stratagem_id] = {
		"turn": int(state.get("turn", 1)),
		"phase": str(state.get("phase", "")),
	}
	return {"ok": true, "stratagem": stratagem_id, "squad": squad}

static func resolve_shadow_battle_shock_result(state: Dictionary, squad: int, passed: bool, roller: Callable = Callable()) -> Dictionary:
	if not enabled(state):
		return {}
	var roll_fn: Callable = roller if roller.is_valid() else Callable(func(): return 4)
	var owner := _squad_owner(state, squad)
	if _squad_is_daemon(state, squad):
		if passed and squad_in_shadow_of_chaos(state, owner, squad):
			var healed := int(RandomStat.roll("D3", roll_fn).get("value", 2))
			var units := _squad_units(state, squad, true)
			if not units.is_empty():
				var u := units[0]
				u.wounds = mini(int(u.get("max_wounds", 1)), int(u.get("wounds", 1)) + healed)
			return {"manifestation_heal": healed}
	elif not passed:
		var units := _squad_units(state, squad, true)
		if not units.is_empty():
			var pos: Vector2 = units[0].position
			var daemon_owner := 2 if owner == 1 else 1
			if is_faction_player(state, daemon_owner) and (position_in_shadow_of_chaos(state, daemon_owner, pos) or near_greater_daemon_aura(state, daemon_owner, pos)):
				var mw := int(RandomStat.roll("D3", roll_fn).get("value", 2))
				units[0].wounds = maxi(0, int(units[0].get("wounds", 0)) - mw)
				return {"daemonic_terror_mortal_wounds": mw}
	return {}
