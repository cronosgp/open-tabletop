extends RefCounted
## World Eaters (000000210) faction rules: Blessings of Khorne (000008428),
## Berzerker Warband (000000777: Relentless Rage 000008430), Enhancements, and Stratagems.

const Capabilities = preload("res://scripts/edition_11/capabilities.gd")
const RandomStat = preload("res://scripts/edition_11/random_characteristic.gd")

const ID := "world-eaters-11e-berzerker-warband-v1"
const DETACHMENT_ID := "berzerker-warband"
const DEFINITION_PREFIX := "40kdc:11e:world-eaters:"
const FACTION_NAME := "World Eaters"

const BLESSINGS_ABILITY_ID := "000008428"

const BLESSINGS := {
	"unbridled-bloodlust": {"name": "Unbridled Bloodlust", "min_die": 1, "count": 2},
	"rage-fuelled-invigoration": {"name": "Rage-fuelled Invigoration", "min_die": 2, "count": 2},
	"total-carnage": {"name": "Total Carnage", "min_die": 3, "count": 2},
	"martial-excellence": {"name": "Martial Excellence", "min_die": 4, "count": 2},
	"warp-blades": {"name": "Warp Blades", "min_die": 5, "count": 2},
	"decapitating-strikes": {"name": "Decapitating Strikes", "min_die": 6, "count": 2},
}

const DETACHMENTS := {
	"berzerker-warband": {"id": "berzerker-warband", "source_id": "000000777", "name": "Berzerker Warband", "dp": 2, "force_dispositions": ["purge-the-foe"], "ability_id": "000008430", "ability_name": "Relentless Rage", "supported": true},
	"vessels-of-wrath": {"id": "vessels-of-wrath", "source_id": "000001007", "name": "Vessels of Wrath", "dp": 1, "force_dispositions": ["priority-assets"], "ability_id": "000009846", "ability_name": "Wrath of Khorne", "supported": true},
	"cult-of-blood": {"id": "cult-of-blood", "source_id": "000001042", "name": "Cult of Blood", "dp": 2, "force_dispositions": ["priority-assets"], "ability_id": "000010073", "ability_name": "Idols of Khorne", "supported": false},
	"khorne-daemonkin": {"id": "khorne-daemonkin", "source_id": "000001043", "name": "Khorne Daemonkin", "dp": 2, "force_dispositions": ["reconnaissance"], "ability_id": "000010077", "ability_name": "Blood Tithe", "supported": false},
	"possessed-slaughterband": {"id": "possessed-slaughterband", "source_id": "000001044", "name": "Possessed Slaughterband", "dp": 2, "force_dispositions": ["purge-the-foe"], "ability_id": "000010081", "ability_name": "Brazen Fury", "supported": false},
	"goretrack-onslaught": {"id": "goretrack-onslaught", "source_id": "000001045", "name": "Goretrack Onslaught", "dp": 2, "force_dispositions": ["take-and-hold"], "ability_id": "000010085", "ability_name": "Rush to the Fray", "supported": false},
	"brazen-engines": {"id": "brazen-engines", "source_id": "000001178", "name": "Brazen Engines", "dp": 1, "force_dispositions": ["disruption"], "ability_id": "000010975", "ability_name": "Rampaging Terrors", "supported": false},
	"butchers-of-khorne": {"id": "butchers-of-khorne", "source_id": "000001179", "name": "Butchers of Khorne", "dp": 1, "force_dispositions": ["take-and-hold"], "ability_id": "000010979", "ability_name": "Adamantine Avalanche", "supported": false},
}

const ENHANCEMENTS := {
	"berzerker-glaive": {"id": "000008432002", "name": "Berzerker Glaive", "cost": 35, "detachment": DETACHMENT_ID},
	"helm-of-brazen-ire": {"id": "000008432003", "name": "Helm of Brazen Ire", "cost": 30, "detachment": DETACHMENT_ID},
	"favoured-of-khorne": {"id": "000008432004", "name": "Favoured of Khorne", "cost": 20, "detachment": DETACHMENT_ID},
	"battle-lust": {"id": "000008432005", "name": "Battle-lust", "cost": 20, "detachment": DETACHMENT_ID},
	"archslaughterer": {"id": "000009847002", "name": "Archslaughterer", "cost": 30, "detachment": "vessels-of-wrath"},
	"gateways-to-glory": {"id": "000009847003", "name": "Gateways to Glory", "cost": 10, "detachment": "vessels-of-wrath", "daemon_prince_only": true},
}

const ENHANCEMENT_ELIGIBLE_SLUGS: Array[String] = []

const STRATAGEMS := {
	"blood-offering": {"id": "000008431002", "name": "Blood Offering", "cost": 1, "turn": "either", "phase": ["any"], "detachment": DETACHMENT_ID},
	"hack-and-slash": {"id": "000008431003", "name": "Hack and Slash", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": DETACHMENT_ID},
	"frenzied-resilience": {"id": "000008431004", "name": "Frenzied Resilience", "cost": 2, "turn": "either", "phase": ["fight"], "detachment": DETACHMENT_ID},
	"skulls-for-the-skull-throne": {"id": "000008431005", "name": "Skulls for the Skull Throne!", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": DETACHMENT_ID},
	"apoplectic-frenzy": {"id": "000008431006", "name": "Apoplectic Frenzy", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": DETACHMENT_ID},
	"berzerkers-wrath": {"id": "000008431007", "name": "Berzerker's Wrath", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": DETACHMENT_ID},
	"scorn-the-witch": {"id": "000009848002", "name": "Scorn the Witch", "cost": 1, "turn": "either", "phase": ["any"], "detachment": "vessels-of-wrath"},
	"aspire-to-infamy": {"id": "000009848003", "name": "Aspire to Infamy", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "vessels-of-wrath"},
	"punish-the-craven": {"id": "000009848004", "name": "Punish the Craven", "cost": 1, "turn": "opponent", "phase": ["movement"], "detachment": "vessels-of-wrath"},
}

static func enhancement_allowed_for_unit(enhancement_id: String, identity: String, keywords: Array) -> bool:
	if not ENHANCEMENTS.has(enhancement_id):
		return false
	var upper_kw := _upper_keywords(keywords)
	if "WORLD EATERS" not in upper_kw or "CHARACTER" not in upper_kw or "EPIC HERO" in upper_kw:
		return false
	if enhancement_id == "gateways-to-glory":
		var slug := identity.get_slice(":", 3) if identity.count(":") >= 3 else identity
		return "daemon-prince" in slug or "DAEMON PRINCE" in upper_kw
	return true

static func _upper_keywords(keywords: Array) -> Array[String]:
	var out: Array[String] = []
	for kw: Variant in keywords:
		out.append(str(kw).strip_edges().to_upper())
	return out

static func _unit_is_world_eaters(unit: Dictionary) -> bool:
	if str(unit.get("definition_id", "")).begins_with(DEFINITION_PREFIX):
		return true
	return "WORLD EATERS" in _upper_keywords(unit.get("keywords", []))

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

static func _squad_is_world_eaters(state: Dictionary, squad: int) -> bool:
	for u: Dictionary in _squad_units(state, squad, false):
		if _unit_is_world_eaters(u):
			return true
	return false

static func is_faction_player(state: Dictionary, owner: int) -> bool:
	for id_var: Variant in state.get("units", {}):
		var u: Dictionary = state.units[id_var]
		if int(u.get("owner", -1)) == owner and _unit_is_world_eaters(u):
			return true
	return false

static func enable(state: Dictionary, detachments: Variant = {1: DETACHMENT_ID, 2: DETACHMENT_ID}) -> void:
	var det_map: Dictionary = detachments if detachments is Dictionary else {1: str(detachments), 2: str(detachments)}
	state["world_eaters"] = {
		"enabled": true,
		"detachments": det_map,
		"active_blessings": {},
		"active_stratagems": {},
		"wrath_of_khorne_modes": {},
	}
	Capabilities.admit(state, "blessings-of-khorne", ID)
	Capabilities.admit(state, "berzerker-warband", ID)
	if "vessels-of-wrath" in det_map.values():
		Capabilities.admit(state, "vessels-of-wrath", ID)
	for sq_var: Variant in state.get("squads", {}):
		var sq := int(sq_var)
		if _squad_is_world_eaters(state, sq):
			Capabilities.admit_squad(state, sq, "blessings-of-khorne")

static func enabled(state: Dictionary) -> bool:
	return state.get("world_eaters", {}).get("enabled", false)

static func detachment_for(state: Dictionary, owner: int) -> String:
	return str(state.get("world_eaters", {}).get("detachments", {}).get(owner, DETACHMENT_ID))

static func start_battle_round(state: Dictionary) -> void:
	if not enabled(state):
		return
	state.world_eaters.active_blessings = {}

static func end_turn(state: Dictionary) -> void:
	if not enabled(state):
		return
	var active := int(state.get("active", -1))
	var active_strats: Dictionary = state.world_eaters.get("active_stratagems", {})
	for sq_key: Variant in active_strats.keys():
		if int(active_strats[sq_key].get("turn", -1)) == int(state.get("turn", -2)) and _squad_owner(state, int(sq_key)) == active:
			active_strats.erase(sq_key)

static func activate_blessings(state: Dictionary, owner: int, blessings: Array[String]) -> Dictionary:
	if not enabled(state) or not is_faction_player(state, owner):
		return {"error": "World Eaters rules are not enabled for player %d." % owner}
	if blessings.size() > 2:
		return {"error": "At most 2 Blessings of Khorne may be active per battle round."}
	var chosen: Array[String] = []
	for b: String in blessings:
		if not BLESSINGS.has(b) or b in chosen:
			return {"error": "Invalid or duplicate Blessing of Khorne: %s" % b}
		chosen.append(b)
	state.world_eaters.active_blessings[owner] = chosen
	return {"ok": true, "blessings": chosen}

static func has_blessing(state: Dictionary, owner: int, blessing: String) -> bool:
	return enabled(state) and blessing in state.world_eaters.get("active_blessings", {}).get(owner, [])

static func charge_modifier(state: Dictionary, squad: int) -> int:
	if not enabled(state) or not _squad_is_world_eaters(state, squad):
		return 0
	var owner := _squad_owner(state, squad)
	return 1 if has_blessing(state, owner, "unbridled-bloodlust") else 0

static func can_reroll_charge(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not _squad_is_world_eaters(state, squad):
		return false
	for u: Dictionary in _squad_units(state, squad, true):
		if str(u.get("enhancement_id", "")) == "battle-lust":
			return true
	return false

static func damage_reduction(state: Dictionary, model_id: int, _damage_kind: String) -> int:
	if not enabled(state):
		return 0
	var u: Dictionary = state.get("units", {}).get(model_id, {})
	if str(u.get("enhancement_id", "")) == "helm-of-brazen-ire":
		return 1
	return 0

static func melee_attack_bonus(state: Dictionary, model_id: int, weapon: Variant) -> int:
	if not enabled(state):
		return 0
	var u: Dictionary = state.get("units", {}).get(model_id, {})
	if not _unit_is_world_eaters(u):
		return 0
	var bonus := 0
	var owner := int(u.get("owner", -1))
	if detachment_for(state, owner) == DETACHMENT_ID:
		bonus += 1
	if str(u.get("enhancement_id", "")) == "berzerker-glaive":
		var is_extra := weapon is Dictionary and bool(weapon.get("keywords", {}).get("extra-attacks", false))
		if not is_extra:
			bonus += 1
	return bonus

static func set_wrath_of_khorne_mode(state: Dictionary, squad: int, mode: String) -> Dictionary:
	if not enabled(state):
		return {"error": "World Eaters rules are not enabled."}
	var owner := _squad_owner(state, squad)
	if detachment_for(state, owner) != "vessels-of-wrath":
		return {"error": "Wrath of Khorne requires the Vessels of Wrath detachment."}
	if mode not in ["cleave", "ap"]:
		return {"error": "Wrath of Khorne mode must be 'cleave' or 'ap'."}
	if not state.world_eaters.has("wrath_of_khorne_modes"):
		state.world_eaters["wrath_of_khorne_modes"] = {}
	state.world_eaters.wrath_of_khorne_modes[squad] = mode
	return {"ok": true, "squad": squad, "mode": mode}

static func apply_weapon_bonuses(state: Dictionary, squad: int, model_id: int, target_squad: int, melee: bool, profile: Dictionary) -> void:
	if not enabled(state) or not melee or not _squad_is_world_eaters(state, squad):
		return
	var owner := _squad_owner(state, squad)
	var u: Dictionary = state.get("units", {}).get(model_id, {})
	var kws: Dictionary = profile.get("keywords", {})
	var upper_kw := _upper_keywords(u.get("keywords", []))
	if detachment_for(state, owner) == "vessels-of-wrath" and "WORLD EATERS" in upper_kw and "CHARACTER" in upper_kw and "EPIC HERO" not in upper_kw:
		var mode := str(state.world_eaters.get("wrath_of_khorne_modes", {}).get(squad, "ap"))
		if mode == "cleave":
			kws["cleave"] = maxi(1, int(kws.get("cleave", 0)))
		else:
			profile["ap"] = int(profile.get("ap", 0)) - 1
	if has_blessing(state, owner, "martial-excellence"):
		kws["sustained-hits"] = maxi(int(kws.get("sustained-hits", 0)), 1)
	if has_blessing(state, owner, "warp-blades"):
		kws["lethal-hits"] = true
	if has_blessing(state, owner, "decapitating-strikes"):
		for tgt: Dictionary in _squad_units(state, target_squad, true):
			if "INFANTRY" in _upper_keywords(tgt.get("keywords", [])):
				kws["devastating-wounds"] = true
				break
	if str(u.get("enhancement_id", "")) == "berzerker-glaive" and not bool(kws.get("extra-attacks", false)):
		if profile.get("damage") is int:
			profile["damage"] = int(profile.get("damage", 1)) + 1
	if state.world_eaters.get("active_stratagems", {}).get(squad, {}).has("hack-and-slash"):
		profile["ap"] = int(profile.get("ap", 0)) - 1
	profile["keywords"] = kws
