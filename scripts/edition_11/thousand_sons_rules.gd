extends RefCounted
## Thousand Sons (000000027) faction rules: Cabal of Sorcerers (000008424),
## Grand Coven (000001061: Kindred Sorcery 000010192), Enhancements, and Stratagems.

const Capabilities = preload("res://scripts/edition_11/capabilities.gd")
const RandomStat = preload("res://scripts/edition_11/random_characteristic.gd")

const ID := "thousand-sons-11e-grand-coven-v1"
const DETACHMENT_ID := "grand-coven"
const DEFINITION_PREFIX := "40kdc:11e:thousand-sons:"
const FACTION_NAME := "Thousand Sons"

const CABAL_ABILITY_ID := "000008424"
const KINDRED_SORCERY_ABILITY_ID := "000010192"

const RITUALS := {
	"destinys-ruin": {"name": "Destiny's Ruin", "wc": 5, "enhanced_wc": 10},
	"temporal-surge": {"name": "Temporal Surge", "wc": 6, "enhanced_wc": 10},
	"doombolt": {"name": "Doombolt", "wc": 7, "enhanced_wc": 11},
	"twist-of-fate": {"name": "Twist of Fate", "wc": 9, "enhanced_wc": 12},
}

const KINDRED_DOCTRINES := ["imbued-manifestation", "psychic-maelstrom", "wrath-of-the-immaterium"]

const DETACHMENTS := {
	"grand-coven": {"id": "grand-coven", "source_id": "000001061", "name": "Grand Coven", "dp": 3, "force_dispositions": ["priority-assets", "disruption"], "ability_id": "000010192", "ability_name": "Kindred Sorcery", "supported": true},
	"hexwarp-thrallband": {"id": "hexwarp-thrallband", "source_id": "000000983", "name": "Hexwarp Thrallband", "dp": 3, "force_dispositions": ["take-and-hold", "reconnaissance"], "ability_id": "000009740", "ability_name": "Flow of Magic", "supported": true},
	"changehost-of-deceit": {"id": "changehost-of-deceit", "source_id": "000001062", "name": "Changehost of Deceit", "dp": 2, "force_dispositions": ["reconnaissance"], "ability_id": "000010196", "ability_name": "Infernal Pacts", "supported": false},
	"warpmeld-pact": {"id": "warpmeld-pact", "source_id": "000001063", "name": "Warpmeld Pact", "dp": 2, "force_dispositions": ["purge-the-foe"], "ability_id": "000010200", "ability_name": "Warpmeld Sacrifice", "supported": false},
	"rubricae-phalanx": {"id": "rubricae-phalanx", "source_id": "000001064", "name": "Rubricae Phalanx", "dp": 3, "force_dispositions": ["priority-assets", "take-and-hold"], "ability_id": "000010204", "ability_name": "All is Dust", "supported": false},
	"warpforged-cabal": {"id": "warpforged-cabal", "source_id": "000001065", "name": "Warpforged Cabal", "dp": 2, "force_dispositions": ["priority-assets"], "ability_id": "000010208", "ability_name": "Warpfire Infusion", "supported": false},
	"ritual-of-regeneration": {"id": "ritual-of-regeneration", "source_id": "000001170", "name": "Ritual of Regeneration", "dp": 1, "force_dispositions": ["take-and-hold"], "ability_id": "000010963", "ability_name": "Sorcerous Invigoration", "supported": false},
	"sekhetar-cohort": {"id": "sekhetar-cohort", "source_id": "000001171", "name": "Sekhetar Cohort", "dp": 1, "force_dispositions": ["disruption"], "ability_id": "000010967", "ability_name": "Ensorcelled Animus", "supported": false},
	"servants-of-change": {"id": "servants-of-change", "source_id": "000001172", "name": "Servants of Change", "dp": 1, "force_dispositions": ["reconnaissance"], "ability_id": "000010971", "ability_name": "All-Seeing Mutant Hordes", "supported": false},
}

const ENHANCEMENTS := {
	"lord-of-forbidden-lore": {"id": "000010193002", "name": "Lord of Forbidden Lore", "cost": 20, "detachment": DETACHMENT_ID},
	"incandaeum": {"id": "000010193003", "name": "Incandaeum", "cost": 15, "detachment": DETACHMENT_ID, "slug": "exalted-sorcerer"},
	"umbralefic-crystal": {"id": "000010193004", "name": "Umbralefic Crystal", "cost": 30, "detachment": DETACHMENT_ID},
	"eldritch-vortex-of-etaph": {"id": "000010193005", "name": "Eldritch Vortex of E'taph", "cost": 35, "detachment": DETACHMENT_ID},
	"arcane-might": {"id": "000009741002", "name": "Arcane Might", "cost": 20, "detachment": "hexwarp-thrallband"},
	"empowered-manifestation": {"id": "000009741003", "name": "Empowered Manifestation", "cost": 20, "detachment": "hexwarp-thrallband"},
	"empyric-onslaught": {"id": "000009741004", "name": "Empyric Onslaught", "cost": 25, "detachment": "hexwarp-thrallband"},
	"noctilith-mantle": {"id": "000009741005", "name": "Noctilith Mantle", "cost": 15, "detachment": "hexwarp-thrallband"},
}

const ENHANCEMENT_ELIGIBLE_SLUGS: Array[String] = []

const STRATAGEMS := {
	"psychic-dominion": {"id": "000010194002", "name": "Psychic Dominion", "cost": 1, "turn": "either", "phase": ["any"], "detachment": DETACHMENT_ID},
	"destined-by-fate": {"id": "000010194003", "name": "Destined by Fate", "cost": 1, "turn": "either", "phase": ["any"], "detachment": DETACHMENT_ID},
	"egotistical-power": {"id": "000010194004", "name": "Egotistical Power", "cost": 1, "turn": "own", "phase": ["command"], "detachment": DETACHMENT_ID},
	"desecration-of-worlds": {"id": "000010194005", "name": "Desecration of Worlds", "cost": 1, "turn": "own", "phase": ["command"], "detachment": DETACHMENT_ID},
	"arcane-focus": {"id": "000010194006", "name": "Arcane Focus", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": DETACHMENT_ID},
	"devastating-sorcery": {"id": "000010194007", "name": "Devastating Sorcery", "cost": 2, "turn": "own", "phase": ["shooting"], "detachment": DETACHMENT_ID},
	"warding-hex": {"id": "000009742002", "name": "Warding Hex", "cost": 1, "turn": "either", "phase": ["command"], "detachment": "hexwarp-thrallband"},
	"wrath-of-the-doomed": {"id": "000009742003", "name": "Wrath of the Doomed", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "hexwarp-thrallband"},
	"strands-of-time": {"id": "000009742004", "name": "Strands of Time", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "hexwarp-thrallband"},
	"through-the-veil": {"id": "000009742005", "name": "Through the Veil", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "hexwarp-thrallband"},
	"scouring-warpflame": {"id": "000009742006", "name": "Scouring Warpflame", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "hexwarp-thrallband"},
	"kaleidoscopic-tempest": {"id": "000009742007", "name": "Kaleidoscopic Tempest", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": "hexwarp-thrallband"},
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
	if "THOUSAND SONS" not in upper_kw or "CHARACTER" not in upper_kw or "EPIC HERO" in upper_kw:
		return false
	if enhancement_id == "incandaeum":
		return _slug_of(identity) == "exalted-sorcerer"
	return true

static func _unit_is_tsons(unit: Dictionary) -> bool:
	if str(unit.get("definition_id", "")).begins_with(DEFINITION_PREFIX):
		return true
	return "THOUSAND SONS" in _upper_keywords(unit.get("keywords", []))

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

static func _squad_is_tsons(state: Dictionary, squad: int) -> bool:
	for u: Dictionary in _squad_units(state, squad, false):
		if _unit_is_tsons(u):
			return true
	return false

static func is_faction_player(state: Dictionary, owner: int) -> bool:
	for id_var: Variant in state.get("units", {}):
		var u: Dictionary = state.units[id_var]
		if int(u.get("owner", -1)) == owner and _unit_is_tsons(u):
			return true
	return false

static func enable(state: Dictionary, detachments: Variant = {1: DETACHMENT_ID, 2: DETACHMENT_ID}) -> void:
	var det_map: Dictionary = detachments if detachments is Dictionary else {1: str(detachments), 2: str(detachments)}
	state["thousand_sons"] = {
		"enabled": true,
		"detachments": det_map,
		"active_kindred": {},
		"used_kindred": {1: [], 2: []},
		"active_ritual_targets": {},
		"manifested_this_turn": {},
		"flow_of_magic_override": {},
	}
	Capabilities.admit(state, "cabal-of-sorcerers", ID)
	Capabilities.admit(state, "grand-coven", ID)
	if "hexwarp-thrallband" in det_map.values():
		Capabilities.admit(state, "hexwarp-thrallband", ID)
	for sq_var: Variant in state.get("squads", {}):
		var sq := int(sq_var)
		if _squad_is_tsons(state, sq):
			Capabilities.admit_squad(state, sq, "cabal-of-sorcerers")

static func enabled(state: Dictionary) -> bool:
	return state.get("thousand_sons", {}).get("enabled", false)

static func detachment_for(state: Dictionary, owner: int) -> String:
	return str(state.get("thousand_sons", {}).get("detachments", {}).get(owner, DETACHMENT_ID))

static func start_command(state: Dictionary) -> void:
	if not enabled(state):
		return
	var active := int(state.get("active", -1))
	state.thousand_sons.active_kindred.erase(active)
	state.thousand_sons.manifested_this_turn.erase(active)
	state.thousand_sons.active_ritual_targets.erase(active)

static func end_turn(state: Dictionary) -> void:
	if not enabled(state):
		return
	var active := int(state.get("active", -1))
	state.thousand_sons.active_ritual_targets.erase(active)

static func select_kindred_sorcery(state: Dictionary, owner: int, doctrine: String) -> Dictionary:
	if not enabled(state) or detachment_for(state, owner) != DETACHMENT_ID:
		return {"error": "Grand Coven detachment is not active."}
	if doctrine not in KINDRED_DOCTRINES:
		return {"error": "Unsupported Kindred Sorcery doctrine: %s" % doctrine}
	var used: Array = state.thousand_sons.used_kindred.get(owner, [])
	if doctrine in used:
		return {"error": "Kindred Sorcery doctrine %s can only be selected once per battle." % doctrine}
	used.append(doctrine)
	state.thousand_sons.used_kindred[owner] = used
	state.thousand_sons.active_kindred[owner] = doctrine
	return {"ok": true, "doctrine": doctrine}

static func apply_ritual_effect(state: Dictionary, owner: int, ritual_id: String, target_squad: int, test_result: int) -> Dictionary:
	if not enabled(state) or not RITUALS.has(ritual_id):
		return {"error": "Unknown Cabal of Sorcerers Ritual: %s" % ritual_id}
	var rec: Dictionary = RITUALS[ritual_id]
	if test_result < int(rec.wc):
		return {"ok": false, "manifested": false, "result": test_result}
	var enhanced := test_result >= int(rec.enhanced_wc)
	if not state.thousand_sons.active_ritual_targets.has(owner):
		state.thousand_sons.active_ritual_targets[owner] = {}
	state.thousand_sons.active_ritual_targets[owner][ritual_id] = {"target": target_squad, "enhanced": enhanced}
	return {"ok": true, "manifested": true, "enhanced": enhanced, "ritual": ritual_id}

static func _model_has_psychic(state: Dictionary, _squad: int, model_id: int) -> bool:
	var u: Dictionary = state.get("units", {}).get(model_id, {})
	if "PSYKER" in _upper_keywords(u.get("keywords", [])):
		return true
	for w: Variant in u.get("weapons", []):
		if w is Dictionary and bool((w as Dictionary).get("keywords", {}).get("psychic", false)):
			return true
	return false

static func in_flow_of_magic(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not _squad_is_tsons(state, squad):
		return false
	if bool(state.thousand_sons.get("flow_of_magic_override", {}).get(squad, false)):
		return true
	var units := _squad_units(state, squad, true)
	if units.is_empty():
		return false
	for u: Dictionary in units:
		if str(u.get("enhancement_id", "")) == "noctilith-mantle":
			return true
	var owner := _squad_owner(state, squad)
	var board_w := float(state.get("board_width", 60.0))
	var dz := float(state.get("dz_depth", 12.0))
	var nml_total := 0
	var nml_owned := 0
	var opp_total := 0
	var opp_owned := 0
	for obj: Dictionary in state.get("mission", {}).get("objectives", []):
		var opos: Vector2 = obj.get("position", obj.get("bounds", Rect2()).get_center() if obj.get("bounds") is Rect2 else Vector2.ZERO)
		var ox := opos.x
		var o_own := (ox <= dz) if owner == 1 else (ox >= board_w - dz)
		var o_opp := (ox >= board_w - dz) if owner == 1 else (ox <= dz)
		var ctrl := int(obj.get("controller", -1)) == owner
		if o_opp:
			opp_total += 1
			if ctrl:
				opp_owned += 1
		elif not o_own:
			nml_total += 1
			if ctrl:
				nml_owned += 1
	var nml_flow := nml_total > 0 and nml_owned * 2 >= nml_total
	var opp_flow := opp_total > 0 and opp_owned * 2 >= opp_total
	for u: Dictionary in units:
		var ux := float(u.position.x)
		var in_own := (ux <= dz) if owner == 1 else (ux >= board_w - dz)
		var in_opp := (ux >= board_w - dz) if owner == 1 else (ux <= dz)
		if in_own:
			continue
		if in_opp:
			if not opp_flow:
				return false
		elif not nml_flow:
			return false
	return true

static func hit_reroll(state: Dictionary, squad: int, _model_id: int, target_squad: int, _melee: bool, _weapon_keywords: Dictionary = {}) -> String:
	if not enabled(state) or not _squad_is_tsons(state, squad):
		return "none"
	var owner := _squad_owner(state, squad)
	var ruin: Dictionary = state.thousand_sons.get("active_ritual_targets", {}).get(owner, {}).get("destinys-ruin", {})
	if not ruin.is_empty() and int(ruin.get("target", -1)) == target_squad:
		return "all" if bool(ruin.get("enhanced", false)) else "ones"
	return "none"

static func wound_reroll(state: Dictionary, squad: int, model_id: int, _target_squad: int, _melee: bool) -> String:
	if not enabled(state) or not _squad_is_tsons(state, squad):
		return "none"
	if detachment_for(state, _squad_owner(state, squad)) == "hexwarp-thrallband":
		if _model_has_psychic(state, squad, model_id) and not in_flow_of_magic(state, squad):
			return "ones"
	return "none"

static func attacker_wound_modifier(state: Dictionary, squad: int, model_id: int, _target_squad: int, _melee: bool) -> int:
	if not enabled(state) or not _squad_is_tsons(state, squad):
		return 0
	if detachment_for(state, _squad_owner(state, squad)) == "hexwarp-thrallband":
		if _model_has_psychic(state, squad, model_id) and in_flow_of_magic(state, squad):
			return 1
	return 0

static func apply_weapon_bonuses(state: Dictionary, squad: int, model_id: int, target_squad: int, melee: bool, profile: Dictionary) -> void:
	if not enabled(state) or not _squad_is_tsons(state, squad):
		return
	var owner := _squad_owner(state, squad)
	var u: Dictionary = state.get("units", {}).get(model_id, {})
	var kws: Dictionary = profile.get("keywords", {})
	var is_psychic := bool(kws.get("psychic", false))
	var doc := str(state.thousand_sons.get("active_kindred", {}).get(owner, ""))
	if is_psychic:
		if doc == "imbued-manifestation" and not melee:
			profile["range_inches"] = float(profile.get("range_inches", 0.0)) + 6.0
		elif doc == "wrath-of-the-immaterium":
			kws["devastating-wounds"] = true
		if str(u.get("enhancement_id", "")) == "eldritch-vortex-of-etaph":
			if profile.get("strength") is int:
				profile["strength"] = int(profile.get("strength", 1)) + 1
			if profile.get("damage") is int:
				profile["damage"] = int(profile.get("damage", 1)) + 1
		elif str(u.get("enhancement_id", "")) == "arcane-might":
			if profile.get("strength") is int:
				profile["strength"] = int(profile.get("strength", 1)) + (2 if in_flow_of_magic(state, squad) else 1)
	var twist: Dictionary = state.thousand_sons.get("active_ritual_targets", {}).get(owner, {}).get("twist-of-fate", {})
	if not twist.is_empty() and int(twist.get("target", -1)) == target_squad:
		profile["ap"] = int(profile.get("ap", 0)) - (2 if bool(twist.get("enhanced", false)) else 1)
	profile["keywords"] = kws
