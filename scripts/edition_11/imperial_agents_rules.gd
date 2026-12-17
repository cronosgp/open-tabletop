extends RefCounted
## Imperial Agents (000000259) faction rules: Assigned Agents (000008452),
## Imperialis Fleet (000000895: At all Costs 000009137), Enhancements, and Stratagems.

const Capabilities = preload("res://scripts/edition_11/capabilities.gd")
const EffectDescriptorEngine = preload("res://scripts/edition_11/effect_descriptor_engine.gd")
const Objectives = preload("res://scripts/edition_11/objectives.gd")
const DatasheetAbilities = preload("res://scripts/edition_11/imperial_agents_unit_abilities.gd")
const DetachmentStateScript = preload("res://scripts/edition_11/detachment_state.gd")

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
		"ability_name": "Deathwatch Mission Tactics",
		"source_note": "Local Detachment_abilities.csv omits this rule; resolved from the current Wahapedia Imperial Agents page observed 2026-12-09.",
		"supported": true,
	},
	"ordo-hereticus-purgation-force": {
		"id": "ordo-hereticus-purgation-force",
		"source_id": "000000893",
		"name": "Ordo Hereticus Purgation Force",
		"dp": 2,
		"force_dispositions": ["take-and-hold"],
		"ability_id": "000009129",
		"ability_name": "Root out Heresy",
		"supported": true,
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
		"supported": true,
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
	"amulet-of-auto-chastisement": {"id": "000009126002", "name": "Amulet of Auto-Chastisement", "cost": 25, "detachment": "ordo-xenos-alien-hunters", "target": "watch-master"},
	"beacon-angelis": {"id": "000009126003", "name": "Beacon Angelis", "cost": 30, "detachment": "ordo-xenos-alien-hunters", "target": "watch-master"},
	"blackweave-shroud": {"id": "000009126004", "name": "Blackweave Shroud", "cost": 15, "detachment": "ordo-xenos-alien-hunters", "target": "agents"},
	"universal-anathema": {"id": "000009126005", "name": "Universal Anathema", "cost": 10, "detachment": "ordo-xenos-alien-hunters", "target": "agents"},
	"ignis-judicium": {"id": "000009130002", "name": "Ignis Judicium", "cost": 10, "detachment": "ordo-hereticus-purgation-force", "target": "inquisitor-or-priest"},
	"liber-heresius": {"id": "000009130003", "name": "Liber Heresius", "cost": 10, "detachment": "ordo-hereticus-purgation-force", "target": "inquisitor-or-priest"},
	"no-escape": {"id": "000009130004", "name": "No Escape (Aura)", "cost": 25, "detachment": "ordo-hereticus-purgation-force", "target": "inquisitor"},
	"witch-hunter": {"id": "000009130005", "name": "Witch Hunter", "cost": 15, "detachment": "ordo-hereticus-purgation-force", "target": "inquisitor-or-priest"},
	"decoy-targets": {"id": "000009757002", "name": "Decoy Targets", "cost": 15, "detachment": "veiled-blade-elimination-force", "target": "callidus"},
	"esoteric-explosives": {"id": "000009757003", "name": "Esoteric Explosives", "cost": 10, "detachment": "veiled-blade-elimination-force", "target": "culexus"},
	"intraneural-biotech": {"id": "000009757004", "name": "Intraneural Biotech", "cost": 15, "detachment": "veiled-blade-elimination-force", "target": "eversor"},
	"micromelta-rounds": {"id": "000009757005", "name": "Micromelta Rounds", "cost": 20, "detachment": "veiled-blade-elimination-force", "target": "vindicare"},
}

const ENHANCEMENT_ELIGIBLE_SLUGS := [
	"inquisitor",
	"rogue-trader-entourage",
	"navigator",
	"ministorum-priest",
	"imperial-agents-watch-master",
	"callidus-assassin",
	"culexus-assassin",
	"eversor-assassin",
	"vindicare-assassin",
]

const VOIDFARER_CHARACTER_SLUGS := [
	"rogue-trader-entourage",
	"navigator",
]

const MISSION_TACTICS: Array[String] = ["furor", "malleus", "purgatus"]
const EXTREMIS_POINTS := {
	"callidus-assassin": 15,
	"culexus-assassin": 10,
	"eversor-assassin": 15,
	"vindicare-assassin": 20,
}

## Datasheet unit abilities implemented by imperial_agents_unit_abilities.gd and
## already present as supported ids in the capability registry. The module also
## exposes explicit helpers for the remaining datasheet abilities; those helpers
## stay outside runtime admission until their registry ids are added separately.
const DATASHEET_CAPABILITIES: Array[String] = [
	"deadshot", "shieldbreaker", "shadow-assignment", "acrobatic-escape", "reign-of-confusion", "frenzon",
	"overkill", "etheric-emergence", "abomination", "soulless-horror", "psychic-assassin", "authority-of-the-inquisition",
	"psyoculum", "no-mercy", "malefic-wardings", "spy-network", "glovodan-psyber-eagle", "power-of-the-rosette",
	"blessed-wardings", "psychic-gifts", "xenos-hunter", "psychic-veil", "masters-of-close-confines", "navy-bodyguard",
	"breaching-team", "gheistskull", "cat-unit", "endurant-shield", "one-shot", "merciless-judgement",
	"nuncio-aquila", "dedication-to-duty", "imperial-law", "arbites-medi-kit", "soulguilt-scanner", "backroom-deals",
	"warrant-of-trade", "healing-serum", "gaze-into-the-empyrean", "third-eye", "loyal-henchmen", "tome-skull",
	"inquisitorial-henchmen", "holy-hatred", "zealot", "hammerhand", "ancients-banner", "narthecium",
	"rites-of-teleportation", "tactical-instinct", "unstoppable-champion", "watch-master", "strategic-acumen", "purgatus-quarry",
	"death-to-the-alien", "astartes-shield", "blackstar-cluster-launcher", "auspex-array", "defenders-of-the-faith", "incensor-cherub",
	"simulacrum-imperialis", "purge-and-cleanse", "rapid-deployment", "self-repair", "ministorum-sermon", "cherub",
	"salvationist-medikit", "kill-team", "on-my-signal-fire", "tox-cycler", "attached-unit",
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
	"armour-of-contempt": {"id": "", "name": "Armour of Contempt", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "ordo-xenos-alien-hunters", "source_note": "Resolved from the current Wahapedia page observed 2026-12-09; local Stratagems.csv omits it."},
	"adaptive-tactics": {"id": "", "name": "Adaptive Tactics", "cost": 1, "turn": "own", "phase": ["command"], "detachment": "ordo-xenos-alien-hunters", "source_note": "Resolved from the current Wahapedia page observed 2026-12-09; local Stratagems.csv omits it."},
	"hellfire-rounds": {"id": "", "name": "Hellfire Rounds", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "ordo-xenos-alien-hunters", "source_note": "Resolved from the current Wahapedia page observed 2026-12-09; local Stratagems.csv omits it."},
	"dragonfire-rounds": {"id": "", "name": "Dragonfire Rounds", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "ordo-xenos-alien-hunters", "source_note": "Resolved from the current Wahapedia page observed 2026-12-09; local Stratagems.csv omits it."},
	"kraken-rounds": {"id": "", "name": "Kraken Rounds", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "ordo-xenos-alien-hunters", "source_note": "Resolved from the current Wahapedia page observed 2026-12-09; local Stratagems.csv omits it."},
	"rapid-tactical-relocation": {"id": "000009127007", "name": "Rapid Tactical Relocation", "cost": 1, "turn": "opponent", "phase": ["fight"], "detachment": "ordo-xenos-alien-hunters"},
	"stun-grenades": {"id": "000009131002", "name": "Stun Grenades", "cost": 1, "turn": "either", "phase": ["any"], "detachment": "ordo-hereticus-purgation-force"},
	"dispense-justice": {"id": "000009131003", "name": "Dispense Justice", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "ordo-hereticus-purgation-force"},
	"inviolate-jurisdiction": {"id": "000009131004", "name": "Inviolate Jurisdiction", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "ordo-hereticus-purgation-force"},
	"execution-order": {"id": "000009131005", "name": "Execution Order", "cost": 2, "turn": "own", "phase": ["command"], "detachment": "ordo-hereticus-purgation-force"},
	"line-of-fire": {"id": "000009131006", "name": "Line of Fire", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "ordo-hereticus-purgation-force"},
	"exact-punishment": {"id": "000009131007", "name": "Exact Punishment", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": "ordo-hereticus-purgation-force"},
	"prime-target": {"id": "000009758002", "name": "Prime Target", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "veiled-blade-elimination-force"},
	"hyperstimms": {"id": "000009758003", "name": "Hyperstimms", "cost": 2, "turn": "either", "phase": ["shooting", "fight"], "detachment": "veiled-blade-elimination-force"},
	"will-sapping-salvo": {"id": "000009758004", "name": "Will-Sapping Salvo", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "veiled-blade-elimination-force"},
	"orbital-oversight": {"id": "000009758005", "name": "Orbital Oversight", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": "veiled-blade-elimination-force"},
	"blind-grenades": {"id": "000009758006", "name": "Blind Grenades", "cost": 1, "turn": "opponent", "phase": ["charge"], "detachment": "veiled-blade-elimination-force"},
	"ensnaring-trap": {"id": "000009758007", "name": "Ensnaring Trap", "cost": 1, "turn": "opponent", "phase": ["charge"], "detachment": "veiled-blade-elimination-force"},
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
	var target := str(ENHANCEMENTS[enhancement_id].get("target", "any"))
	match target:
		"watch-master":
			return slug == "imperial-agents-watch-master"
		"inquisitor-or-priest":
			return "INQUISITOR" in upper_kw or slug in ["inquisitor", "ministorum-priest"]
		"inquisitor":
			return "INQUISITOR" in upper_kw or slug == "inquisitor"
		"callidus":
			return slug == "callidus-assassin"
		"culexus":
			return slug == "culexus-assassin"
		"eversor":
			return slug == "eversor-assassin"
		"vindicare":
			return slug == "vindicare-assassin"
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
	var raw_map: Dictionary = {}
	if detachments is Dictionary:
		raw_map = detachments
	elif detachments is Array:
		var arr_ids: Array[String] = DetachmentStateScript.normalize_ids(detachments)
		var first_id: String = arr_ids[0] if not arr_ids.is_empty() else DETACHMENT_ID
		raw_map = {1: arr_ids if arr_ids.size() > 1 else first_id, 2: arr_ids if arr_ids.size() > 1 else first_id}
	else:
		raw_map = {1: str(detachments), 2: str(detachments)}
	var det_map: Dictionary = {}
	for raw_k: Variant in raw_map:
		var ids: Array[String] = DetachmentStateScript.normalize_ids(raw_map[raw_k])
		var primary_id: String = ids[0] if not ids.is_empty() else DETACHMENT_ID
		det_map[raw_k] = primary_id
		if ids.size() > 1:
			DetachmentStateScript.register_owner_detachments(state, int(raw_k), ids)
	state["imperial_agents"] = {
		"enabled": true,
		"detachments": det_map,
		"at_all_costs": {},
		"active_stratagems": {},
		"fleetmaster_used_round": {},
		"mission_tactics": {},
		"mission_tactics_used": {},
		"adaptive_tactics": {},
		"extremis_uses": {},
	}
	DatasheetAbilities.ensure_state(state)
	Capabilities.admit(state, "assigned-agents", ID)
	Capabilities.admit(state, "imperialis-fleet", ID)
	var has_ordo_malleus := "ordo-malleus-daemon-hunters" in det_map.values()
	if not has_ordo_malleus:
		for owner_key: int in [1, 2]:
			var fallback_det: Variant = det_map.get(owner_key, det_map.get(str(owner_key), null))
			if "ordo-malleus-daemon-hunters" in DetachmentStateScript.owner_detachments(state, owner_key, fallback_det):
				has_ordo_malleus = true
				break
	if has_ordo_malleus:
		Capabilities.admit(state, "ordo-malleus-daemon-hunters", ID)
	for capability: String in DATASHEET_CAPABILITIES:
		Capabilities.admit(state, capability, DatasheetAbilities.ID)
	for sq_var: Variant in state.get("squads", {}):
		var sq := int(sq_var)
		if _squad_is_agents(state, sq):
			Capabilities.admit_squad(state, sq, "assigned-agents")
			for capability: String in DATASHEET_CAPABILITIES:
				if DatasheetAbilities.squad_implements(state, sq, capability):
					Capabilities.admit_squad(state, sq, capability)

static func enabled(state: Dictionary) -> bool:
	return state.get("imperial_agents", {}).get("enabled", false)

static func detachment_for(state: Dictionary, owner: int) -> String:
	return str(state.get("imperial_agents", {}).get("detachments", {}).get(owner, DETACHMENT_ID))

static func detachments_for(state: Dictionary, owner: int) -> Array[String]:
	if not enabled(state):
		return []
	return DetachmentStateScript.owner_detachments(state, owner, detachment_for(state, owner))

static func has_detachment(state: Dictionary, owner: int, detachment_id: String) -> bool:
	if not enabled(state):
		return false
	return DetachmentStateScript.has_detachment(state, owner, detachment_id, detachment_for(state, owner))

static func select_at_all_costs(state: Dictionary, owner: int, mode: String, target: Variant) -> Dictionary:
	if not enabled(state):
		return {"error": "Imperial Agents rules are not enabled."}
	if not has_detachment(state, owner, DETACHMENT_ID):
		return {"error": "At all Costs requires the Imperialis Fleet detachment."}
	if mode not in ["eliminate", "acquire"]:
		return {"error": "At all Costs mode must be 'eliminate' or 'acquire'."}
	state.imperial_agents.at_all_costs[owner] = {
		"mode": mode,
		"target": target,
		"round": int(state.get("round", 1)),
	}
	return {"ok": true, "mode": mode, "target": target}

static func start_battle_round(state: Dictionary) -> void:
	if not enabled(state):
		return
	DatasheetAbilities.start_battle_round(state)

static func start_command(state: Dictionary) -> void:
	if not enabled(state):
		return
	DatasheetAbilities.start_command(state)
	var active := int(state.get("active", -1))
	if not is_faction_player(state, active) or not has_detachment(state, active, DETACHMENT_ID):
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
	DatasheetAbilities.end_turn(state)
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
	var bonus := DatasheetAbilities.hit_bonus(state, squad, _model_id, target_squad, _melee)
	var owner := _squad_owner(state, squad)
	var active := _at_all_costs_for(state, owner)
	if str(active.get("mode", "")) == "eliminate" and int(active.get("target", -1)) == target_squad:
		bonus += 1
	return bonus

static func defender_hit_modifier(_state: Dictionary, _target_squad: int, _melee: bool) -> int:
	return 0

static func oc_bonus(state: Dictionary, model_id: int) -> int:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return 0
	var u: Dictionary = state.units[model_id]
	if not _unit_is_agents(u):
		return 0
	var active := _at_all_costs_for(state, int(u.get("owner", -1)))
	var bonus := DatasheetAbilities.oc_bonus(state, model_id)
	if str(active.get("mode", "")) == "acquire" and _squad_within_objective(state, int(u.get("squad", -1)), str(active.get("target", ""))):
		bonus += 1
	return bonus

static func invulnerable_save_override(state: Dictionary, unit: Dictionary, melee: bool) -> int:
	if not enabled(state) or not _unit_is_agents(unit):
		return 0
	var best := 0
	var sq := int(unit.get("squad", -1))
	var active_strat: Dictionary = state.imperial_agents.get("active_stratagems", {}).get(sq, {})
	if active_strat.has("displacer-field") and str(state.get("phase", "")) == "shooting":
		best = 4
	var active := _at_all_costs_for(state, int(unit.get("owner", -1)))
	if str(active.get("mode", "")) == "acquire" and _squad_within_objective(state, sq, str(active.get("target", ""))):
		best = 5 if best == 0 else mini(best, 5)
	var datasheet := DatasheetAbilities.invulnerable_save_override(state, unit, melee)
	if datasheet > 0:
		best = datasheet if best == 0 else mini(best, datasheet)
	return best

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

static func _combine_reroll_mode(current: String, incoming: String) -> String:
	if current == "all" or incoming == "all":
		return "all"
	if current == "failed" or incoming == "failed":
		return "failed"
	if current == "ones" or incoming == "ones":
		return "ones"
	return "none"

static func hit_reroll(state: Dictionary, squad: int, model_id: int, _target_squad: int, _melee: bool, _weapon_keywords: Dictionary = {}) -> String:
	if not enabled(state) or not _squad_is_agents(state, squad):
		return "none"
	var mode := DatasheetAbilities.hit_reroll(state, squad, model_id, _target_squad, _melee, _weapon_keywords)
	var owner := _squad_owner(state, squad)
	if has_detachment(state, owner, "ordo-malleus-daemon-hunters") \
			and not EffectDescriptorEngine.is_authoritative("destroy-daemonic-hit-reroll"):
		var u: Dictionary = state.get("units", {}).get(model_id, {})
		if _unit_is_destroy_daemonic_eligible(u):
			mode = _combine_reroll_mode(mode, "ones")
	if witch_hunter_applies(state, squad, _target_squad):
		mode = _combine_reroll_mode(mode, "failed")
	return mode

static func wound_reroll(state: Dictionary, squad: int, model_id: int, target_squad: int, _melee: bool) -> String:
	if not enabled(state) or not _squad_is_agents(state, squad):
		return "none"
	var mode := DatasheetAbilities.wound_reroll(state, squad, model_id, target_squad, _melee)
	var owner := _squad_owner(state, squad)
	if has_detachment(state, owner, "ordo-malleus-daemon-hunters") \
			and not EffectDescriptorEngine.is_authoritative("destroy-daemonic-wound-reroll"):
		var u: Dictionary = state.get("units", {}).get(model_id, {})
		if _unit_is_destroy_daemonic_eligible(u) and _squad_has_keyword(state, target_squad, "DAEMON"):
			mode = _combine_reroll_mode(mode, "ones")
	return mode

static func can_use_stratagem(state: Dictionary, owner: int, squad: int, stratagem_id: String) -> bool:
	if not enabled(state) or not STRATAGEMS.has(stratagem_id):
		return false
	if _squad_owner(state, squad) != owner or not _squad_is_agents(state, squad):
		return false
	if not has_detachment(state, owner, str(STRATAGEMS[stratagem_id].get("detachment", ""))):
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
	# Ordo Xenos: Deathwatch Mission Tactics.
	var tactic := mission_tactic_for(state, squad)
	if tactic == "furor" and _squad_has_keyword(state, squad, "DEATHWATCH"):
		kws["sustained-hits"] = maxi(1, int(kws.get("sustained-hits", 0)))
	if tactic == "malleus" and _squad_has_keyword(state, squad, "DEATHWATCH"):
		kws["lethal-hits"] = true
	# Ordo Hereticus: Root out Heresy.
	if not melee and root_out_heresy_applies(state, squad) and _squad_has_keyword(state, target_squad, "CHAOS"):
		if _squad_units(state, target_squad, true).size() >= 5:
			kws["sustained-hits"] = maxi(1, int(kws.get("sustained-hits", 0)))
	# Ignis Judicium: ranged weapons gain Devastating Wounds, Melta 1 and Precision.
	if not melee and ignis_judicium_applies(model):
		kws["devastating-wounds"] = true
		kws["melta"] = maxi(1, int(kws.get("melta", 0)))
		kws["precision"] = true
	# Universal Anathema: melee Anti-Infantry 2+ and Anti-Monster 4+.
	if melee and universal_anathema_applies(model):
		kws["anti-infantry"] = 2
		kws["anti-monster"] = 4
	profile["keywords"] = kws
	DatasheetAbilities.apply_weapon_bonuses(state, squad, model_id, target_squad, melee, profile)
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
	if not enabled(state):
		return 0
	var datasheet := DatasheetAbilities.stratagem_cp_discount(state, owner, squad, stratagem_id)
	if datasheet > 0:
		return datasheet
	if not has_detachment(state, owner, DETACHMENT_ID):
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
	DatasheetAbilities.consume_stratagem_cp_discount(state, owner, squad, stratagem_id)
	if stratagem_cp_discount(state, owner, squad, stratagem_id) > 0:
		state.imperial_agents.fleetmaster_used_round[owner] = int(state.get("round", 1))

static func can_shoot_after_advance(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	if state.imperial_agents.get("active_stratagems", {}).get(squad, {}).has("emperors-will"):
		return true
	return DatasheetAbilities.can_shoot_after_advance(state, squad)

static func shoot_after_fallback(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	if state.imperial_agents.get("active_stratagems", {}).get(squad, {}).has("emperors-will"):
		return true
	return DatasheetAbilities.shoot_after_fallback(state, squad)

static func defender_wound_modifier(state: Dictionary, target_squad: int, strength: int, toughness: int, melee: bool) -> int:
	if not enabled(state):
		return 0
	return DatasheetAbilities.defender_wound_modifier(state, target_squad, strength, toughness, melee)

static func attacker_wound_modifier(state: Dictionary, squad: int, model_id: int, target_squad: int, melee: bool) -> int:
	if not enabled(state):
		return 0
	return DatasheetAbilities.attacker_wound_modifier(state, squad, model_id, target_squad, melee)

static func feels_no_pain_for_unit(state: Dictionary, unit: Dictionary) -> Array:
	if not enabled(state):
		return []
	var result: Array = DatasheetAbilities.feels_no_pain_for_unit(state, unit)
	if blackweave_shroud_applies(unit):
		result.append({"target": 4, "against": "any"})
	return result

static func leadership_override(state: Dictionary, squad: int, base_ld: int) -> int:
	if not enabled(state):
		return base_ld
	return DatasheetAbilities.leadership_override(state, squad, base_ld)

static func charge_modifier(state: Dictionary, squad: int) -> int:
	if not enabled(state):
		return 0
	return DatasheetAbilities.charge_modifier(state, squad)

static func charge_after_advance(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	return DatasheetAbilities.charge_after_advance(state, squad)

static func charge_after_fallback(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	return DatasheetAbilities.charge_after_fallback(state, squad)

static func move_bonus(state: Dictionary, squad: int) -> float:
	if not enabled(state):
		return 0.0
	return DatasheetAbilities.move_bonus(state, squad)

static func charge_blocked(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	return DatasheetAbilities.charge_blocked(state, squad)

static func allows_first_turn_ingress(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	return DatasheetAbilities.allows_first_turn_ingress(state, squad)

static func record_ingress_setup(state: Dictionary, squad: int) -> void:
	if enabled(state):
		DatasheetAbilities.record_ingress_setup(state, squad)

static func ignores_cover(state: Dictionary, squad: int, target_squad: int, melee: bool) -> bool:
	if not enabled(state):
		return false
	if not melee and root_out_heresy_applies(state, squad):
		return true
	return DatasheetAbilities.ignores_cover(state, squad, target_squad, melee)

# ---------------------------------------------------------------------------
# Ordo Xenos / Ordo Hereticus / Veiled Blade detachments
# ---------------------------------------------------------------------------

static func _unit_has_keyword(unit: Dictionary, keyword: String) -> bool:
	return keyword.strip_edges().to_upper() in _upper_keywords(unit.get("keywords", []))

static func _squad_has_slug(state: Dictionary, squad: int, slug: String) -> bool:
	for unit: Dictionary in _squad_units(state, squad, true):
		if _slug_of(str(unit.get("definition_id", ""))) == slug:
			return true
	return false

static func _squad_has_enhancement(state: Dictionary, squad: int, enhancement_id: String) -> bool:
	for unit: Dictionary in _squad_units(state, squad, true):
		if str(unit.get("enhancement_id", "")) == enhancement_id:
			return true
	return false

static func select_mission_tactic(state: Dictionary, owner: int, tactic: String) -> Dictionary:
	if not enabled(state) or not has_detachment(state, owner, "ordo-xenos-alien-hunters"):
		return {"error": "Deathwatch Mission Tactics requires the Ordo Xenos Alien Hunters detachment."}
	if tactic not in MISSION_TACTICS:
		return {"error": "Unknown Mission Tactic: %s" % tactic}
	if str(state.get("phase", "")) != "command" or int(state.get("active", -1)) != owner:
		return {"error": "Mission Tactics are selected at the start of your Command phase."}
	if not state.imperial_agents.mission_tactics_used.has(owner):
		state.imperial_agents.mission_tactics_used[owner] = []
	var used: Array = state.imperial_agents.mission_tactics_used[owner]
	if tactic in used:
		return {"error": "That Mission Tactic has already been used this battle."}
	used.append(tactic)
	state.imperial_agents.mission_tactics_used[owner] = used
	state.imperial_agents.mission_tactics[owner] = {"tactic": tactic, "turn": int(state.get("turn", 0))}
	return {"ok": true, "tactic": tactic}

static func mission_tactic_for(state: Dictionary, squad: int) -> String:
	var override := str(state.get("imperial_agents", {}).get("adaptive_tactics", {}).get(squad, ""))
	if not override.is_empty():
		return override
	var owner := _squad_owner(state, squad)
	var record: Dictionary = state.get("imperial_agents", {}).get("mission_tactics", {}).get(owner, {})
	if int(state.get("turn", 0)) > int(record.get("turn", -9)) + 1:
		return ""
	return str(record.get("tactic", ""))

static func set_adaptive_tactics(state: Dictionary, squad: int, tactic: String) -> Dictionary:
	if not enabled(state) or not has_detachment(state, _squad_owner(state, squad), "ordo-xenos-alien-hunters"):
		return {"error": "Adaptive Tactics requires the Ordo Xenos Alien Hunters detachment."}
	if tactic not in MISSION_TACTICS:
		return {"error": "Unknown Mission Tactic: %s" % tactic}
	if not _squad_has_keyword(state, squad, "DEATHWATCH"):
		return {"error": "Adaptive Tactics requires a Deathwatch unit."}
	state.imperial_agents.adaptive_tactics[squad] = tactic
	return {"ok": true, "tactic": tactic}

static func root_out_heresy_applies(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not has_detachment(state, _squad_owner(state, squad), "ordo-hereticus-purgation-force"):
		return false
	return _squad_has_keyword(state, squad, "ADEPTUS ARBITES") or _squad_has_keyword(state, squad, "INQUISITOR") or _squad_has_keyword(state, squad, "INQUISITORIAL AGENTS") or _squad_has_keyword(state, squad, "ORDO HERETICUS")

static func ignis_judicium_applies(unit: Dictionary) -> bool:
	return str(unit.get("enhancement_id", "")) == "ignis-judicium"

static func blackweave_shroud_applies(unit: Dictionary) -> bool:
	return str(unit.get("enhancement_id", "")) == "blackweave-shroud"

static func universal_anathema_applies(unit: Dictionary) -> bool:
	return str(unit.get("enhancement_id", "")) == "universal-anathema"

static func beacon_angelis_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "beacon-angelis")

static func amulet_of_auto_chastisement_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "amulet-of-auto-chastisement")

static func no_escape_applies(state: Dictionary, squad: int, enemy_squad: int) -> bool:
	if not enabled(state) or not _squad_has_enhancement(state, squad, "no-escape"):
		return false
	for unit: Dictionary in _squad_units(state, squad, true):
		for enemy: Dictionary in _squad_units(state, enemy_squad, true):
			if unit.position.distance_to(enemy.position) <= 6.0 + float(enemy.get("base_radius_inches", 0.5)):
				return true
	return false

static func liber_heresius_redeploy_available(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "liber-heresius")

static func witch_hunter_applies(state: Dictionary, squad: int, target_squad: int) -> bool:
	if not enabled(state) or not _squad_has_enhancement(state, squad, "witch-hunter"):
		return false
	return bool(state.get("squads", {}).get(squad, {}).get("attached", false)) and _squad_has_keyword(state, target_squad, "PSYKER")

static func extremis_points(unit: Dictionary) -> int:
	return int(EXTREMIS_POINTS.get(_slug_of(str(unit.get("definition_id", ""))), 0))

static func extremis_ability_available(state: Dictionary, model_id: int, ability: String) -> bool:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return false
	var unit: Dictionary = state.units[model_id]
	if not has_detachment(state, int(unit.get("owner", -1)), "veiled-blade-elimination-force"):
		return false
	if not _unit_has_keyword(unit, "OFFICIO ASSASSINORUM"):
		return false
	if ability not in ["overkill", "soulless-horror", "shieldbreaker"]:
		return false
	var key := "%d:%s" % [model_id, ability]
	var record: Dictionary = state.imperial_agents.extremis_uses.get(key, {})
	if int(record.get("battle_round", -1)) == int(state.get("battle_round", 0)):
		return false
	return int(record.get("uses", 0)) < 2

static func use_extremis_ability(state: Dictionary, model_id: int, ability: String) -> Dictionary:
	if not extremis_ability_available(state, model_id, ability):
		return {"error": "That Extremis ability is not available this battle round."}
	var key := "%d:%s" % [model_id, ability]
	var record: Dictionary = state.imperial_agents.extremis_uses.get(key, {"uses": 0})
	record["uses"] = int(record.get("uses", 0)) + 1
	record["battle_round"] = int(state.get("battle_round", 0))
	state.imperial_agents.extremis_uses[key] = record
	return {"ok": true, "uses": int(record.uses)}

## Generic consuming layer (StratagemEffects) for detachment stratagems whose
## verified Wahapedia 11e effects map to supported combat/movement primitives.
const STRATAGEM_EFFECTS := {
	"armour-of-contempt": {"damage_reduction": 1},
	"dispense-justice": {"keywords": ["lethal-hits"]},
	"inviolate-jurisdiction": {"fnp": 5},
	"prime-target": {"wound_reroll": "ones"},
	"stun-grenades": {"hit_modifier_against": -1},
	"will-sapping-salvo": {"keywords": ["sustained-hits:1"], "ranged_only": true},
	"truesilver-armour": {"worsen_ap": 1},
}

const STRATAGEM_FLAGS := {
	"steel-heart": {"shoot_after_fallback": true, "charge_after_fallback": true, "duration": "turn"},
	"stun-grenades": {"battleshock_enemy": true, "battleshock_range": 8},
	"rites-of-exorcism": {"battleshock_enemy": true, "battleshock_range": 12},
}

const STRATAGEM_IMMEDIATES := {
	"rapid-tactical-relocation": {"redeploy_reserves": true},
}
