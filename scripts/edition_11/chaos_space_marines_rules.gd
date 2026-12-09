extends RefCounted
## Chaos Space Marines (000000012) faction rules: Dark Pacts (000008360),
## Veterans of the Long War (000000867: Focus of Hatred 000008959), Enhancements, Stratagems.

const Capabilities = preload("res://scripts/edition_11/capabilities.gd")
const Objectives = preload("res://scripts/edition_11/objectives.gd")

const ID := "chaos-space-marines-11e-veterans-v1"
const DETACHMENT_ID := "veterans-of-the-long-war"
const DEFINITION_PREFIX := "40kdc:11e:chaos-space-marines:"
const FACTION_NAME := "Chaos Space Marines"

const DARK_PACTS_ABILITY_ID := "000008360"

const DETACHMENTS := {
	"veterans-of-the-long-war": {"id": "veterans-of-the-long-war", "source_id": "000000867", "name": "Veterans of the Long War", "dp": 2, "force_dispositions": ["take-and-hold"], "ability_id": "000008959", "ability_name": "Focus of Hatred", "supported": true},
	"pactbound-zealots": {"id": "pactbound-zealots", "source_id": "000000751", "name": "Pactbound Zealots", "dp": 3, "force_dispositions": ["disruption", "priority-assets"], "ability_id": "000008362", "ability_name": "Marks of Chaos", "supported": false},
	"deceptors": {"id": "deceptors", "source_id": "000000868", "name": "Deceptors", "dp": 2, "force_dispositions": ["disruption"], "ability_id": "000008963", "ability_name": "Masters of Misdirection", "supported": false},
	"renegade-raiders": {"id": "renegade-raiders", "source_id": "000000869", "name": "Renegade Raiders", "dp": 3, "force_dispositions": ["priority-assets", "reconnaissance"], "ability_id": "000008967", "ability_name": "Raiders and Reavers", "supported": true},
	"dread-talons": {"id": "dread-talons", "source_id": "000000870", "name": "Dread Talons", "dp": 2, "force_dispositions": ["disruption"], "ability_id": "000008971", "ability_name": "Terror Descends (Aura)", "supported": false},
	"fellhammer-siege-host": {"id": "fellhammer-siege-host", "source_id": "000000871", "name": "Fellhammer Siege-host", "dp": 2, "force_dispositions": ["take-and-hold"], "ability_id": "000008975", "ability_name": "Iron Fortitude", "supported": false},
	"chaos-cult": {"id": "chaos-cult", "source_id": "000000872", "name": "Chaos Cult", "dp": 2, "force_dispositions": ["priority-assets"], "ability_id": "000008979", "ability_name": "Desperate Devotion", "supported": false},
	"soulforged-warpack": {"id": "soulforged-warpack", "source_id": "000000873", "name": "Soulforged Warpack", "dp": 2, "force_dispositions": ["take-and-hold"], "ability_id": "000008984", "ability_name": "Debt to the Soul Forge", "supported": false},
	"creations-of-bile": {"id": "creations-of-bile", "source_id": "000000991", "name": "Creations of Bile", "dp": 3, "force_dispositions": ["take-and-hold", "purge-the-foe"], "ability_id": "000009772", "ability_name": "Experimental Augmentations", "supported": false},
	"cabal-of-chaos": {"id": "cabal-of-chaos", "source_id": "000001058", "name": "Cabal of Chaos", "dp": 1, "force_dispositions": ["disruption"], "ability_id": "000010150", "ability_name": "Empyric Wellspring", "supported": false},
	"nightmare-hunt": {"id": "nightmare-hunt", "source_id": "000001122", "name": "Nightmare Hunt", "dp": 2, "force_dispositions": ["disruption"], "ability_id": "000010640", "ability_name": "Terror Made Manifest", "supported": false},
	"hurons-marauders": {"id": "hurons-marauders", "source_id": "000001133", "name": "Huron's Marauders", "dp": 3, "force_dispositions": ["disruption", "purge-the-foe"], "ability_id": "000010687", "ability_name": "Tyrannical Motivation", "supported": false},
	"renegade-warband": {"id": "renegade-warband", "source_id": "000001134", "name": "Renegade Warband", "dp": 2, "force_dispositions": ["priority-assets"], "ability_id": "000010693", "ability_name": "Twisted Doctrine", "supported": false},
	"warpstrike-champions": {"id": "warpstrike-champions", "source_id": "000001141", "name": "Warpstrike Champions", "dp": 2, "force_dispositions": ["disruption"], "ability_id": "000010738", "ability_name": "Warp Portals", "supported": false},
	"cult-of-the-arkifane": {"id": "cult-of-the-arkifane", "source_id": "000001142", "name": "Cult of the Arkifane", "dp": 2, "force_dispositions": ["priority-assets"], "ability_id": "000010742", "ability_name": "Soul Forge Boons", "supported": false},
	"devotees-of-destruction": {"id": "devotees-of-destruction", "source_id": "000001183", "name": "Devotees of Destruction", "dp": 1, "force_dispositions": ["priority-assets"], "ability_id": "000010983", "ability_name": "Rain of Ruin", "supported": false},
	"murdertalon-raiders": {"id": "murdertalon-raiders", "source_id": "000001184", "name": "Murdertalon Raiders", "dp": 1, "force_dispositions": ["reconnaissance"], "ability_id": "000010987", "ability_name": "Prey on the Weak", "supported": false},
}

const ENHANCEMENTS := {
	"eager-for-vengeance": {"id": "000008960002", "name": "Eager for Vengeance", "cost": 20, "detachment": DETACHMENT_ID},
	"eye-of-abaddon": {"id": "000008960003", "name": "Eye of Abaddon", "cost": 15, "detachment": DETACHMENT_ID},
	"mark-of-legend": {"id": "000008960004", "name": "Mark of Legend", "cost": 10, "detachment": DETACHMENT_ID},
	"warmasters-gift": {"id": "000008960005", "name": "Warmaster's Gift", "cost": 15, "detachment": DETACHMENT_ID},
	"despots-claim": {"id": "000008968002", "name": "Despot's Claim", "cost": 15, "detachment": "renegade-raiders"},
	"dread-reaver": {"id": "000008968003", "name": "Dread Reaver", "cost": 15, "detachment": "renegade-raiders"},
	"mark-of-the-hound": {"id": "000008968004", "name": "Mark of the Hound", "cost": 25, "detachment": "renegade-raiders"},
	"tyrants-lash": {"id": "000008968005", "name": "Tyrant's Lash", "cost": 20, "detachment": "renegade-raiders"},
}

const ENHANCEMENT_ELIGIBLE_SLUGS: Array[String] = []

const STRATAGEMS := {
	"endless-ire": {"id": "000008961002", "name": "Endless Ire", "cost": 2, "turn": "either", "phase": ["any"], "detachment": DETACHMENT_ID},
	"contemptuous-disregard": {"id": "000008961003", "name": "Contemptuous Disregard", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": DETACHMENT_ID},
	"bringers-of-despair": {"id": "000008961004", "name": "Bringers of Despair", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": DETACHMENT_ID},
	"black-crusade": {"id": "000008961005", "name": "Black Crusade", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": DETACHMENT_ID},
	"let-the-galaxy-burn": {"id": "000008961006", "name": "Let the Galaxy Burn", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": DETACHMENT_ID},
	"millennia-of-experience": {"id": "000008961007", "name": "Millennia of Experience", "cost": 1, "turn": "opponent", "phase": ["movement"], "detachment": DETACHMENT_ID},
	"unfailingly-obdurate": {"id": "000008969002", "name": "Unfailingly Obdurate", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "renegade-raiders"},
	"scour-and-seize": {"id": "000008969003", "name": "Scour and Seize", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "renegade-raiders"},
	"opportunistic-raiders": {"id": "000008969004", "name": "Opportunistic Raiders", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "renegade-raiders"},
	"warpcharged-engines": {"id": "000008969005", "name": "Warpcharged Engines", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "renegade-raiders"},
	"ruinous-raid": {"id": "000008969006", "name": "Ruinous Raid", "cost": 1, "turn": "own", "phase": ["shooting", "fight"], "detachment": "renegade-raiders"},
	"reavers-haste": {"id": "000008969007", "name": "Reavers' Haste", "cost": 1, "turn": "own", "phase": ["charge"], "detachment": "renegade-raiders"},
}

static func _upper_keywords(keywords: Array) -> Array[String]:
	var out: Array[String] = []
	for kw: Variant in keywords:
		out.append(str(kw).strip_edges().to_upper())
	return out

static func _unit_is_csm(unit: Dictionary) -> bool:
	if str(unit.get("definition_id", "")).begins_with(DEFINITION_PREFIX):
		return true
	return "HERETIC ASTARTES" in _upper_keywords(unit.get("keywords", []))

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

static func _squad_is_csm(state: Dictionary, squad: int) -> bool:
	for u: Dictionary in _squad_units(state, squad, false):
		if _unit_is_csm(u): return true
	return false

static func is_faction_player(state: Dictionary, owner: int) -> bool:
	for id_var: Variant in state.get("units", {}):
		var u: Dictionary = state.units[id_var]
		if int(u.get("owner", -1)) == owner and _unit_is_csm(u): return true
	return false

static func enable(state: Dictionary, detachments: Variant = {1: DETACHMENT_ID, 2: DETACHMENT_ID}) -> void:
	var det_map: Dictionary = detachments if detachments is Dictionary else {1: str(detachments), 2: str(detachments)}
	state["chaos_space_marines"] = {
		"enabled": true,
		"detachments": det_map,
		"dark_pacts": {},
		"focus_targets": {},
	}
	Capabilities.admit(state, "dark-pacts", ID)
	Capabilities.admit(state, "veterans-of-the-long-war", ID)
	if "renegade-raiders" in det_map.values():
		Capabilities.admit(state, "renegade-raiders", ID)
	for sq_var: Variant in state.get("squads", {}):
		var sq := int(sq_var)
		if _squad_is_csm(state, sq):
			Capabilities.admit_squad(state, sq, "dark-pacts")

static func enabled(state: Dictionary) -> bool:
	return state.get("chaos_space_marines", {}).get("enabled", false)

static func detachment_for(state: Dictionary, owner: int) -> String:
	return str(state.get("chaos_space_marines", {}).get("detachments", {}).get(owner, DETACHMENT_ID))

static func start_command(state: Dictionary) -> void:
	if not enabled(state): return
	var active := int(state.get("active", -1))
	state.chaos_space_marines.dark_pacts.erase(active)
	state.chaos_space_marines.focus_targets.erase(active)

static func end_turn(state: Dictionary) -> void:
	if not enabled(state): return
	var active := int(state.get("active", -1))
	state.chaos_space_marines.dark_pacts.erase(active)

static func select_focus_target(state: Dictionary, owner: int, target_squad: int) -> Dictionary:
	if not enabled(state) or detachment_for(state, owner) != DETACHMENT_ID:
		return {"error": "Focus of Hatred requires Veterans of the Long War."}
	state.chaos_space_marines.focus_targets[owner] = target_squad
	return {"ok": true, "target_squad": target_squad}

static func make_dark_pact(state: Dictionary, owner: int, squad: int, pact: String, ld_roll: int = 7, fail_mortal_wounds: int = 2) -> Dictionary:
	if not enabled(state) or pact not in ["lethal-hits", "sustained-hits"] or not _squad_is_csm(state, squad):
		return {"error": "Dark Pact must be lethal-hits or sustained-hits on a Heretic Astartes unit."}
	var ld_target := 6
	for u: Dictionary in _squad_units(state, squad, true):
		ld_target = mini(ld_target, int(u.get("leadership", 6)))
	var failed := ld_roll < ld_target
	var mw_applied := maxi(1, fail_mortal_wounds) if failed else 0
	if mw_applied > 0:
		var rem := mw_applied
		for u: Dictionary in _squad_units(state, squad, true):
			if rem <= 0: break
			var take := mini(rem, int(u.get("wounds", 0)))
			u["wounds"] = int(u.get("wounds", 0)) - take
			rem -= take
	if not state.chaos_space_marines.dark_pacts.has(owner):
		state.chaos_space_marines.dark_pacts[owner] = {}
	state.chaos_space_marines.dark_pacts[owner][squad] = pact
	return {"ok": true, "pact": pact, "passed": not failed, "mortal_wounds": mw_applied}

static func hit_reroll(state: Dictionary, squad: int, _model_id: int, target_squad: int, _melee: bool, _w: Variant = null) -> String:
	if not enabled(state) or not _squad_is_csm(state, squad):
		return ""
	var owner := _squad_owner(state, squad)
	if detachment_for(state, owner) == DETACHMENT_ID and int(state.chaos_space_marines.get("focus_targets", {}).get(owner, -1)) == target_squad:
		return "all"
	return ""

static func _squad_within_any_objective(state: Dictionary, squad: int) -> bool:
	for obj: Dictionary in state.get("mission", {}).get("objectives", []):
		for u: Dictionary in _squad_units(state, squad, true):
			if Objectives.in_range(u, obj):
				return true
	return false

static func apply_weapon_bonuses(state: Dictionary, squad: int, model_id: int, target_squad: int, melee: bool, profile: Dictionary) -> void:
	if not enabled(state) or not _squad_is_csm(state, squad):
		return
	var owner := _squad_owner(state, squad)
	var pact := str(state.chaos_space_marines.get("dark_pacts", {}).get(owner, {}).get(squad, ""))
	var kws: Dictionary = profile.get("keywords", {})
	if detachment_for(state, owner) == "renegade-raiders":
		if not melee:
			kws["assault"] = true
		if _squad_within_any_objective(state, target_squad):
			profile["ap"] = int(profile.get("ap", 0)) - 1
	if pact == "lethal-hits":
		kws["lethal-hits"] = true
	elif pact == "sustained-hits":
		kws["sustained-hits"] = maxi(int(kws.get("sustained-hits", 0)), 1)
	var u: Dictionary = state.get("units", {}).get(model_id, {})
	if str(u.get("enhancement_id", "")) == "warmasters-gift" and not pact.is_empty():
		profile["critical_hit"] = mini(int(profile.get("critical_hit", 6)), 5)
	profile["keywords"] = kws
