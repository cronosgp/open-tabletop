extends RefCounted
## World Eaters (000000210) faction rules: Blessings of Khorne (000008428),
## Berzerker Warband (000000777: Relentless Rage 000008430), Enhancements, and Stratagems.

const Capabilities = preload("res://scripts/edition_11/capabilities.gd")
const RandomStat = preload("res://scripts/edition_11/random_characteristic.gd")
const DatasheetAbilities = preload("res://scripts/edition_11/world_eaters_unit_abilities.gd")
const DetachmentStateScript = preload("res://scripts/edition_11/detachment_state.gd")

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
	"cult-of-blood": {"id": "cult-of-blood", "source_id": "000001042", "name": "Cult of Blood", "dp": 2, "force_dispositions": ["priority-assets"], "ability_id": "000010073", "ability_name": "Idols of Khorne", "supported": true},
	"khorne-daemonkin": {"id": "khorne-daemonkin", "source_id": "000001043", "name": "Khorne Daemonkin", "dp": 2, "force_dispositions": ["reconnaissance"], "ability_id": "000010077", "ability_name": "Blood Tithe", "supported": true},
	"possessed-slaughterband": {"id": "possessed-slaughterband", "source_id": "000001044", "name": "Possessed Slaughterband", "dp": 2, "force_dispositions": ["purge-the-foe"], "ability_id": "000010081", "ability_name": "Brazen Fury", "supported": true},
	"goretrack-onslaught": {"id": "goretrack-onslaught", "source_id": "000001045", "name": "Goretrack Onslaught", "dp": 2, "force_dispositions": ["take-and-hold"], "ability_id": "000010085", "ability_name": "Rush to the Fray", "supported": true},
	"brazen-engines": {"id": "brazen-engines", "source_id": "000001178", "name": "Brazen Engines", "dp": 1, "force_dispositions": ["disruption"], "ability_id": "000010975", "ability_name": "Rampaging Terrors", "supported": true, "onslaught_tag": true},
	"butchers-of-khorne": {"id": "butchers-of-khorne", "source_id": "000001179", "name": "Butchers of Khorne", "dp": 1, "force_dispositions": ["take-and-hold"], "ability_id": "000010979", "ability_name": "Adamantine Avalanche", "supported": true},
}

const ENHANCEMENTS := {
	"berzerker-glaive": {"id": "000008432002", "name": "Berzerker Glaive", "cost": 35, "detachment": DETACHMENT_ID},
	"helm-of-brazen-ire": {"id": "000008432003", "name": "Helm of Brazen Ire", "cost": 30, "detachment": DETACHMENT_ID},
	"favoured-of-khorne": {"id": "000008432004", "name": "Favoured of Khorne", "cost": 20, "detachment": DETACHMENT_ID},
	"battle-lust": {"id": "000008432005", "name": "Battle-lust", "cost": 20, "detachment": DETACHMENT_ID},
	"archslaughterer": {"id": "000009847002", "name": "Archslaughterer", "cost": 30, "detachment": "vessels-of-wrath"},
	"gateways-to-glory": {"id": "000009847003", "name": "Gateways to Glory", "cost": 10, "detachment": "vessels-of-wrath", "daemon_prince_only": true},
	"chosen-of-the-blood-god": {"id": "000010074002", "name": "Chosen of the Blood God", "cost": 15, "detachment": "cult-of-blood", "target": "monster"},
	"butcher-lord": {"id": "000010074003", "name": "Butcher Lord", "cost": 10, "detachment": "cult-of-blood", "target": "infantry"},
	"brazen-form": {"id": "000010074004", "name": "Brazen Form", "cost": 25, "detachment": "cult-of-blood", "target": "monster"},
	"strategic-slaughter": {"id": "000010074005", "name": "Strategic Slaughter", "cost": 20, "detachment": "cult-of-blood", "target": "any"},
	"icon-of-war": {"id": "000010078002", "name": "Icon of War", "cost": 25, "detachment": "khorne-daemonkin", "target": "any"},
	"blood-forged-armour": {"id": "000010078003", "name": "Blood-forged Armour", "cost": 20, "detachment": "khorne-daemonkin", "target": "any"},
	"disciple-of-khorne": {"id": "000010078004", "name": "Disciple of Khorne", "cost": 15, "detachment": "khorne-daemonkin", "target": "lord-on-juggernaut"},
	"blade-of-endless-bloodshed": {"id": "000010078005", "name": "Blade of Endless Bloodshed", "cost": 30, "detachment": "khorne-daemonkin", "target": "any"},
	"malicious-vigour": {"id": "000010082002", "name": "Malicious Vigour", "cost": 30, "detachment": "possessed-slaughterband", "target": "slaughterbound"},
	"killing-clarity": {"id": "000010082003", "name": "Killing Clarity", "cost": 15, "detachment": "possessed-slaughterband", "target": "daemon"},
	"frenzied-focus": {"id": "000010082004", "name": "Frenzied Focus", "cost": 20, "detachment": "possessed-slaughterband", "target": "daemon"},
	"violent-demise": {"id": "000010082005", "name": "Violent Demise", "cost": 10, "detachment": "possessed-slaughterband", "target": "daemon"},
	"murderous-onslaught": {"id": "000010086002", "name": "Murderous Onslaught", "cost": 5, "detachment": "goretrack-onslaught", "target": "any"},
	"aggressive-deployment": {"id": "000010086003", "name": "Aggressive Deployment", "cost": 20, "detachment": "goretrack-onslaught", "target": "any"},
	"unleash-hell": {"id": "000010086004", "name": "Unleash Hell", "cost": 10, "detachment": "goretrack-onslaught", "target": "any"},
	"infernal-infusion": {"id": "000010086005", "name": "Infernal Infusion", "cost": 25, "detachment": "goretrack-onslaught", "target": "any"},
	"talons-of-butchery": {"id": "000010976002", "name": "Talons of Butchery", "cost": 20, "detachment": "brazen-engines", "target": "maulerfiend"},
	"murder-forged-entity": {"id": "000010976003", "name": "Murder-Forged Entity", "cost": 15, "detachment": "brazen-engines", "target": "vehicle"},
	"sanctified-in-slaughter": {"id": "000010980002", "name": "Sanctified in Slaughter", "cost": 15, "detachment": "butchers-of-khorne", "target": "terminator"},
	"gore-stained-veterans": {"id": "000010980003", "name": "Gore-Stained Veterans", "cost": 20, "detachment": "butchers-of-khorne", "target": "terminator"},
}

const ENHANCEMENT_ELIGIBLE_SLUGS: Array[String] = []

## Datasheet unit abilities implemented by world_eaters_unit_abilities.gd.
const DATASHEET_CAPABILITIES: Array[String] = [
	"reborn-in-blood", "wrathful-presence", "the-blood-gods-favour", "overwhelming-wrath", "driven-by-ultimate-rage",
	"legendary-killer", "the-betrayer", "berzerker-frenzy", "fire-riders", "bloody-stampede",
	"lord-of-murder", "devastating-assault", "direct-the-slaughter", "aggressive-advance", "crush-all-who-stand-before-us",
	"forwards-for-blood", "a-worthy-skull", "blood-surge", "murderous-charge", "icon-of-khorne",
	"objective-ravaged", "bloody-fury", "beacons-of-rage", "rend-and-tear", "devoted-to-destruction",
	"frenzy", "to-slake-its-rage", "assault-ramp", "punishing-suppression", "blood-hungry-annihilator",
	"furious-onslaught", "the-scent-of-blood", "savage-exaltation", "meet-any-challenge", "airborne-predator",
	"idol-of-blessed-blood", "super-heavy-war-engine", "bloodied-terror", "swooping-predator", "loping-speed",
	"rage-eternal", "possessed-lord", "lord-of-the-eightbound", "rage-embodied", "murderlust",
	"daemon-lord-of-khorne", "relentless-carnage", "bane-of-cowards", "daemonic-icon", "instrument-of-chaos",
	"brass-stampede", "hunters-from-the-warp", "collar-of-khorne", "scuttling-walker", "unleash-wrath",
]

const SUPPORTED_DETACHMENT_CAPABILITIES: Array[String] = [
	"berzerker-warband", "vessels-of-wrath", "cult-of-blood", "khorne-daemonkin",
	"possessed-slaughterband", "goretrack-onslaught", "brazen-engines", "butchers-of-khorne",
]

const IDOL_MODES: Array[String] = ["infinite-rage", "burning-wrath", "blessed-blood"]
const BLOOD_TITHE_COSTS := {
	"enraged-abjuration": 2,
	"daemonic-rage": 3,
	"boon-of-blood": 4,
	"might-of-khorne": 5,
}
const BLOOD_TITHE_LIMITS := {"incursion": 500, "strike_force": 1000, "onslaught": 1500}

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
	"bloodthirsty-horde": {"id": "000010075005", "name": "Bloodthirsty Horde", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "cult-of-blood"},
	"brazen-idol": {"id": "000010075007", "name": "Brazen Idol", "cost": 2, "turn": "own", "phase": ["command"], "detachment": "cult-of-blood"},
	"bloody-vengeance": {"id": "000010075002", "name": "Bloody Vengeance", "cost": 1, "turn": "either", "phase": ["any"], "detachment": "cult-of-blood"},
	"drawn-to-the-slaughter": {"id": "000010075003", "name": "Drawn to the Slaughter", "cost": 2, "turn": "either", "phase": ["any"], "detachment": "cult-of-blood"},
	"in-the-shadow-of-brass-idols": {"id": "000010075004", "name": "In the Shadow of Brass Idols", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "cult-of-blood"},
	"fail-not-the-blood-god": {"id": "000010075006", "name": "Fail Not the Blood God", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "cult-of-blood"},
	"blessing-of-burning-blood": {"id": "000010079005", "name": "Blessing of Burning Blood", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "khorne-daemonkin"},
	"daemonic-fury": {"id": "000010079003", "name": "Daemonic Fury", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "khorne-daemonkin"},
	"a-worthy-skull-stratagem": {"id": "000010079004", "name": "A Worthy Skull", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "khorne-daemonkin"},
	"murder-call": {"id": "000010079007", "name": "Murder-Call", "cost": 1, "turn": "opponent", "phase": ["fight"], "detachment": "khorne-daemonkin"},
	"daemontide": {"id": "000010079006", "name": "Daemontide", "cost": 1, "turn": "own", "phase": ["command"], "detachment": "khorne-daemonkin"},
	"summoned-by-slaughter": {"id": "000010079002", "name": "Summoned by Slaughter", "cost": 1, "turn": "either", "phase": ["any"], "detachment": "khorne-daemonkin"},
	"daemonic-resistance": {"id": "000010083002", "name": "Daemonic Resistance", "cost": 2, "turn": "either", "phase": ["shooting", "fight"], "detachment": "possessed-slaughterband"},
	"daemonic-strength": {"id": "000010083003", "name": "Daemonic Strength", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "possessed-slaughterband"},
	"immortal-fury": {"id": "000010083004", "name": "Immortal Fury", "cost": 2, "turn": "either", "phase": ["fight"], "detachment": "possessed-slaughterband"},
	"rapid-manifestation": {"id": "000010083005", "name": "Rapid Manifestation", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "possessed-slaughterband"},
	"warp-stalkers": {"id": "000010083006", "name": "Warp Stalkers", "cost": 1, "turn": "own", "phase": ["movement", "charge"], "detachment": "possessed-slaughterband"},
	"horrifying-violence": {"id": "000010083007", "name": "Horrifying Violence", "cost": 1, "turn": "opponent", "phase": ["command"], "detachment": "possessed-slaughterband"},
	"smash-through": {"id": "000010087003", "name": "Smash Through", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "goretrack-onslaught"},
	"full-throttle-assault": {"id": "000010087005", "name": "Full-Throttle Assault", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "goretrack-onslaught"},
	"unrelenting-advance": {"id": "000010087006", "name": "Unrelenting Advance", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": "goretrack-onslaught"},
	"aggressive-disembarkation": {"id": "000010087004", "name": "Aggressive Disembarkation", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "goretrack-onslaught"},
	"endless-pursuit-of-violence": {"id": "000010087002", "name": "Endless Pursuit of Violence", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "goretrack-onslaught"},
	"fury-unleashed": {"id": "000010087007", "name": "Fury Unleashed", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": "goretrack-onslaught"},
	"apoplectic-clarity": {"id": "000010977002", "name": "Apoplectic Clarity", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "brazen-engines"},
	"goaded-to-fury": {"id": "000010977004", "name": "Goaded to Fury", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": "brazen-engines"},
	"trail-of-destruction": {"id": "000010977003", "name": "Trail of Destruction", "cost": 1, "turn": "own", "phase": ["movement", "charge"], "detachment": "brazen-engines"},
	"wrath-beyond-reason": {"id": "000010981004", "name": "Wrath Beyond Reason", "cost": 2, "turn": "opponent", "phase": ["shooting"], "detachment": "butchers-of-khorne"},
	"a-trophy-for-the-throne": {"id": "000010981003", "name": "A Trophy for the Throne", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "butchers-of-khorne"},
	"focused-ferocity": {"id": "000010981002", "name": "Focused Ferocity", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "butchers-of-khorne"},
}

static func enhancement_allowed_for_unit(enhancement_id: String, identity: String, keywords: Array) -> bool:
	if not ENHANCEMENTS.has(enhancement_id):
		return false
	var upper_kw := _upper_keywords(keywords)
	if "WORLD EATERS" not in upper_kw and "BLOOD LEGIONS" not in upper_kw:
		return false
	if "EPIC HERO" in upper_kw:
		return false
	var slug := identity.get_slice(":", 3) if identity.count(":") >= 3 else identity
	if enhancement_id == "gateways-to-glory":
		return "daemon-prince" in slug or "DAEMON PRINCE" in upper_kw
	var target := str(ENHANCEMENTS[enhancement_id].get("target", "character"))
	match target:
		"any":
			return true
		"monster":
			return "MONSTER" in upper_kw
		"infantry":
			return "INFANTRY" in upper_kw
		"daemon":
			return "DAEMON" in upper_kw
		"vehicle":
			return "VEHICLE" in upper_kw
		"terminator":
			return "TERMINATOR" in upper_kw or slug == "world-eaters-chaos-terminators"
		"maulerfiend":
			return slug == "world-eaters-maulerfiend"
		"slaughterbound":
			return slug == "slaughterbound"
		"lord-on-juggernaut":
			return slug == "lord-on-juggernaut"
	return "CHARACTER" in upper_kw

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
	state["world_eaters"] = {
		"enabled": true,
		"detachments": det_map,
		"active_blessings": {},
		"active_stratagems": {},
		"wrath_of_khorne_modes": {},
		"idol_of_khorne": {},
		"idol_used": {},
		"blood_tithe": {},
		"blood_tithe_active": {},
		"brazen_fury": {},
		"rush_to_the_fray": {},
		"terror_of_khorne": {},
		"adamantine_avalanche": {},
	}
	DatasheetAbilities.ensure_state(state)
	Capabilities.admit(state, "blessings-of-khorne", ID)
	Capabilities.admit(state, "berzerker-warband", ID)
	for capability: String in DATASHEET_CAPABILITIES:
		Capabilities.admit(state, capability, DatasheetAbilities.ID)
	var admitted_det_caps: Array[String] = []
	for owner_key: int in [1, 2]:
		var fallback_det: Variant = det_map.get(owner_key, det_map.get(str(owner_key), null))
		for detachment_id: String in DetachmentStateScript.owner_detachments(state, owner_key, fallback_det):
			if detachment_id not in admitted_det_caps:
				admitted_det_caps.append(detachment_id)
	for extra_val: Variant in det_map.values():
		var extra_id := str(extra_val)
		if not extra_id.is_empty() and extra_id not in admitted_det_caps:
			admitted_det_caps.append(extra_id)
	for detachment_id: String in admitted_det_caps:
		if SUPPORTED_DETACHMENT_CAPABILITIES.has(detachment_id):
			Capabilities.admit(state, detachment_id, ID)
	for sq_var: Variant in state.get("squads", {}):
		var sq := int(sq_var)
		if _squad_is_world_eaters(state, sq):
			Capabilities.admit_squad(state, sq, "blessings-of-khorne")
			for capability: String in DATASHEET_CAPABILITIES:
				Capabilities.admit_squad(state, sq, capability)

static func enabled(state: Dictionary) -> bool:
	return state.get("world_eaters", {}).get("enabled", false)

static func detachment_for(state: Dictionary, owner: int) -> String:
	return str(state.get("world_eaters", {}).get("detachments", {}).get(owner, DETACHMENT_ID))

static func detachments_for(state: Dictionary, owner: int) -> Array[String]:
	if not enabled(state):
		return []
	return DetachmentStateScript.owner_detachments(state, owner, detachment_for(state, owner))

static func has_detachment(state: Dictionary, owner: int, detachment_id: String) -> bool:
	if not enabled(state):
		return false
	return DetachmentStateScript.has_detachment(state, owner, detachment_id, detachment_for(state, owner))

static func start_battle_round(state: Dictionary) -> void:
	if not enabled(state):
		return
	state.world_eaters.active_blessings = {}
	DatasheetAbilities.start_battle_round(state)

static func end_turn(state: Dictionary) -> void:
	if not enabled(state):
		return
	DatasheetAbilities.end_turn(state)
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

static func has_blessing(state: Dictionary, owner: int, blessing: String, squad: int = -1) -> bool:
	if not enabled(state):
		return false
	if blessing in state.world_eaters.get("active_blessings", {}).get(owner, []):
		return true
	if squad >= 0 and _squad_has_keyword(state, squad, "BLOOD LEGIONS") and blood_tithe_active(state, owner, "might-of-khorne"):
		return true
	if squad >= 0 and adamantine_avalanche_active(state, squad, blessing):
		return true
	return false

static func charge_modifier(state: Dictionary, squad: int) -> int:
	if not enabled(state) or not _squad_is_world_eaters(state, squad):
		return 0
	var owner := _squad_owner(state, squad)
	var bonus := 1 if has_blessing(state, owner, "unbridled-bloodlust", squad) else 0
	if idol_active(state, owner, "burning-wrath") and _idol_target_squad(state, squad):
		bonus += 1
	if rush_to_the_fray_active(state, squad):
		bonus += 1
	return bonus + DatasheetAbilities.charge_modifier(state, squad)

static func can_reroll_charge(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not _squad_is_world_eaters(state, squad):
		return false
	for u: Dictionary in _squad_units(state, squad, true):
		if str(u.get("enhancement_id", "")) == "battle-lust":
			return true
	return DatasheetAbilities.can_reroll_charge(state, squad)

static func can_reroll_advance(state: Dictionary, squad: int) -> bool:
	return enabled(state) and DatasheetAbilities.can_reroll_advance(state, squad)

static func charge_after_advance(state: Dictionary, squad: int) -> bool:
	return enabled(state) and DatasheetAbilities.charge_after_advance(state, squad)

static func move_bonus(state: Dictionary, squad: int) -> float:
	if not enabled(state):
		return 0.0
	var bonus := DatasheetAbilities.move_bonus(state, squad)
	if idol_active(state, _squad_owner(state, squad), "burning-wrath") and _idol_target_squad(state, squad):
		bonus += 1.0
	return bonus

static func advance_bonus(state: Dictionary, squad: int) -> int:
	if not enabled(state):
		return 0
	return 1 if idol_active(state, _squad_owner(state, squad), "burning-wrath") and _idol_target_squad(state, squad) else 0

static func hit_bonus(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool) -> int:
	var bonus := DatasheetAbilities.hit_bonus(state, squad, model, target_squad, melee)
	if enabled(state) and idol_active(state, _squad_owner(state, squad), "infinite-rage") and _idol_target_squad(state, squad):
		bonus += 1
	return bonus

static func defender_hit_modifier(state: Dictionary, target_squad: int, melee: bool) -> int:
	return DatasheetAbilities.defender_hit_modifier(state, target_squad, melee)

static func hit_reroll(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool, weapon_keywords: Dictionary = {}) -> String:
	return DatasheetAbilities.hit_reroll(state, squad, model, target_squad, melee, weapon_keywords)

static func wound_reroll(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool) -> String:
	return DatasheetAbilities.wound_reroll(state, squad, model, target_squad, melee)

static func attacker_wound_modifier(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool) -> int:
	var modifier := DatasheetAbilities.attacker_wound_modifier(state, squad, model, target_squad, melee)
	if enabled(state) and idol_active(state, _squad_owner(state, squad), "infinite-rage") and _idol_target_squad(state, squad):
		modifier += 1
	return modifier

static func free_damage_reroll(state: Dictionary, model: int, target_squad: int, melee: bool) -> bool:
	return DatasheetAbilities.free_damage_reroll(state, model, target_squad, melee)

static func leadership_override(state: Dictionary, squad: int, base_ld: int) -> int:
	return DatasheetAbilities.leadership_override(state, squad, base_ld)

static func feels_no_pain_for_unit(state: Dictionary, unit: Dictionary) -> Array:
	var result: Array = DatasheetAbilities.feels_no_pain_for_unit(state, unit)
	if not enabled(state):
		return result
	var owner := int(unit.get("owner", -1))
	if blood_tithe_active(state, owner, "enraged-abjuration") and (_unit_is_world_eaters(unit) or _unit_has_keyword(unit, "BLOOD LEGIONS")):
		result.append({"target": 5, "against": "psychic"})
		result.append({"target": 5, "against": "mortal"})
	if str(unit.get("enhancement_id", "")) == "brazen-form":
		result.append({"target": 5, "against": "any"})
	return result

static func invulnerable_save_override(state: Dictionary, unit: Dictionary, _melee: bool) -> int:
	if not enabled(state):
		return 0
	var owner := int(unit.get("owner", -1))
	if blood_tithe_active(state, owner, "boon-of-blood") and _unit_has_keyword(unit, "BLOOD LEGIONS"):
		return 4
	var squad := int(unit.get("squad", -1))
	if idol_active(state, owner, "blessed-blood") and _idol_target_squad(state, squad):
		return 4
	return DatasheetAbilities.invulnerable_save_override(state, unit, _melee)

static func oc_bonus(state: Dictionary, model_id: int) -> int:
	if not enabled(state):
		return 0
	var unit: Dictionary = state.get("units", {}).get(model_id, {})
	if str(unit.get("enhancement_id", "")) == "sanctified-in-slaughter":
		return 1
	return 0

static func stratagem_cp_discount(state: Dictionary, player: int, squad: int, stratagem_id: String = "") -> int:
	return DatasheetAbilities.stratagem_cp_discount(state, player, squad, stratagem_id)

static func consume_stratagem_cp_discount(state: Dictionary, player: int, squad: int, stratagem_id: String = "") -> void:
	DatasheetAbilities.consume_stratagem_cp_discount(state, player, squad, stratagem_id)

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
	if has_detachment(state, owner, DETACHMENT_ID):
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
	if not has_detachment(state, owner, "vessels-of-wrath"):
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
	if has_detachment(state, owner, "vessels-of-wrath") and "WORLD EATERS" in upper_kw and "CHARACTER" in upper_kw and "EPIC HERO" not in upper_kw:
		var mode := str(state.world_eaters.get("wrath_of_khorne_modes", {}).get(squad, "ap"))
		if mode == "cleave":
			kws["cleave"] = maxi(1, int(kws.get("cleave", 0)))
		else:
			profile["ap"] = int(profile.get("ap", 0)) - 1
	if has_blessing(state, owner, "martial-excellence", squad):
		kws["sustained-hits"] = maxi(int(kws.get("sustained-hits", 0)), 1)
	if has_blessing(state, owner, "warp-blades", squad):
		kws["lethal-hits"] = true
	if has_blessing(state, owner, "decapitating-strikes", squad):
		for tgt: Dictionary in _squad_units(state, target_squad, true):
			if "INFANTRY" in _upper_keywords(tgt.get("keywords", [])):
				kws["devastating-wounds"] = true
				break
	if str(u.get("enhancement_id", "")) == "berzerker-glaive" and not bool(kws.get("extra-attacks", false)):
		if profile.get("damage") is int:
			profile["damage"] = int(profile.get("damage", 1)) + 1
	if state.world_eaters.get("active_stratagems", {}).get(squad, {}).has("hack-and-slash"):
		profile["ap"] = int(profile.get("ap", 0)) - 1
	# Khorne Daemonkin: Daemonic Rage / Goretrack Onslaught: Rush to the Fray.
	if blood_tithe_active(state, owner, "daemonic-rage") and _squad_has_keyword(state, squad, "BLOOD LEGIONS"):
		kws["lance"] = true
	if rush_to_the_fray_active(state, squad):
		kws["lance"] = true
	# Blade of Endless Bloodshed: +1 Attacks, Strength and Damage to the bearer's melee weapons.
	if str(u.get("enhancement_id", "")) == "blade-of-endless-bloodshed":
		if profile.get("attacks") is int:
			profile["attacks"] = int(profile.get("attacks", 1)) + 1
		profile["strength"] = int(profile.get("strength", 0)) + 1
		if profile.get("damage") is int:
			profile["damage"] = int(profile.get("damage", 1)) + 1
	# Talons of Butchery: the Maulerfiend's fists have Cleave 2.
	if str(u.get("enhancement_id", "")) == "talons-of-butchery" and _squad_has_slug(state, squad, "world-eaters-maulerfiend"):
		kws["cleave"] = maxi(2, int(kws.get("cleave", 0)))
	profile["keywords"] = kws
	DatasheetAbilities.apply_weapon_bonuses(state, squad, model_id, target_squad, melee, profile)

# ---------------------------------------------------------------------------
# Secondary detachments (Track B)
# ---------------------------------------------------------------------------

static func _unit_slug(unit: Dictionary) -> String:
	return str(unit.get("definition_id", "")).get_slice(":", 3)

static func _unit_has_keyword(unit: Dictionary, keyword: String) -> bool:
	return keyword.strip_edges().to_upper() in _upper_keywords(unit.get("keywords", []))

static func _squad_has_keyword(state: Dictionary, squad: int, keyword: String) -> bool:
	for unit: Dictionary in _squad_units(state, squad, true):
		if _unit_has_keyword(unit, keyword):
			return true
	return false

static func _squad_has_slug(state: Dictionary, squad: int, slug: String) -> bool:
	for unit: Dictionary in _squad_units(state, squad, true):
		if _unit_slug(unit) == slug:
			return true
	return false

static func _is_jakhals_or_goremongers(state: Dictionary, squad: int) -> bool:
	return _squad_has_slug(state, squad, "jakhals") or _squad_has_slug(state, squad, "goremongers")

# --- Cult of Blood: Idols of Khorne ---------------------------------------

static func select_idol_of_khorne(state: Dictionary, owner: int, mode: String) -> Dictionary:
	if not enabled(state) or not has_detachment(state, owner, "cult-of-blood"):
		return {"error": "Idols of Khorne requires the Cult of Blood detachment."}
	if mode not in IDOL_MODES:
		return {"error": "Unknown Idol of Khorne: %s" % mode}
	if str(state.get("phase", "")) != "command" or int(state.get("active", -1)) != owner:
		return {"error": "Idols of Khorne is selected at the start of your Command phase."}
	var current: Dictionary = state.world_eaters.idol_of_khorne.get(owner, {})
	if int(current.get("turn", -1)) == int(state.get("turn", -2)):
		return {"error": "Only one Idol of Khorne can be selected in a Command phase."}
	if not state.world_eaters.idol_used.has(owner):
		state.world_eaters.idol_used[owner] = []
	var used: Array = state.world_eaters.idol_used[owner]
	if mode in used:
		return {"error": "That Idol of Khorne has already been used this battle."}
	used.append(mode)
	state.world_eaters.idol_used[owner] = used
	state.world_eaters.idol_of_khorne[owner] = {"mode": mode, "turn": int(state.get("turn", 0))}
	return {"ok": true, "mode": mode}

static func idol_of_khorne_mode(state: Dictionary, owner: int) -> String:
	return str(state.get("world_eaters", {}).get("idol_of_khorne", {}).get(owner, {}).get("mode", ""))

static func idol_active(state: Dictionary, owner: int, mode: String) -> bool:
	var record: Dictionary = state.get("world_eaters", {}).get("idol_of_khorne", {}).get(owner, {})
	if str(record.get("mode", "")) != mode:
		return false
	return int(state.get("turn", 0)) <= int(record.get("turn", -9)) + 1

static func _idol_target_squad(state: Dictionary, squad: int) -> bool:
	if not _is_jakhals_or_goremongers(state, squad):
		return false
	var owner := _squad_owner(state, squad)
	for unit_key: Variant in state.get("units", {}):
		var source: Dictionary = state.units[unit_key]
		if int(source.get("owner", -2)) != owner or int(source.get("wounds", 0)) <= 0:
			continue
		if not _unit_is_world_eaters(source):
			continue
		var upper := _upper_keywords(source.get("keywords", []))
		if "TITANIC" not in upper and "MONSTER" not in upper:
			continue
		var aura_range := 9.0 if "TITANIC" in upper else 6.0
		if str(source.get("enhancement_id", "")) == "chosen-of-the-blood-god":
			aura_range += 3.0
		for member: Dictionary in _squad_units(state, squad, true):
			var radius := float(source.get("base_radius_inches", 0.5)) + float(member.get("base_radius_inches", 0.5))
			if source.position.distance_to(member.position) <= aura_range + radius + 0.001:
				return true
	return false

# --- Khorne Daemonkin: Blood Tithe ----------------------------------------

static func blood_tithe_points(state: Dictionary, owner: int) -> int:
	return int(state.get("world_eaters", {}).get("blood_tithe", {}).get(owner, 0))

static func gain_blood_tithe(state: Dictionary, owner: int, roller: Callable = Callable()) -> Dictionary:
	if not enabled(state) or not has_detachment(state, owner, "khorne-daemonkin"):
		return {"error": "Blood Tithe requires the Khorne Daemonkin detachment."}
	var roll := int(roller.call()) if roller.is_valid() else 1
	if roll < 3:
		return {"ok": true, "gained": 0, "points": blood_tithe_points(state, owner)}
	var points := blood_tithe_points(state, owner) + 1
	state.world_eaters.blood_tithe[owner] = points
	return {"ok": true, "gained": 1, "points": points}

static func blood_tithe_active(state: Dictionary, owner: int, ability: String) -> bool:
	return enabled(state) and ability in state.get("world_eaters", {}).get("blood_tithe_active", {}).get(owner, [])

static func spend_blood_tithe(state: Dictionary, owner: int, ability: String) -> Dictionary:
	if not enabled(state) or not has_detachment(state, owner, "khorne-daemonkin"):
		return {"error": "Blood Tithe requires the Khorne Daemonkin detachment."}
	if not BLOOD_TITHE_COSTS.has(ability):
		return {"error": "Unknown Blood Tithe ability: %s" % ability}
	if str(state.get("phase", "")) != "command" or int(state.get("active", -1)) != owner:
		return {"error": "Blood Tithe abilities are activated at the start of your Command phase."}
	if blood_tithe_active(state, owner, ability):
		return {"error": "That Blood Tithe ability is already active."}
	var cost := int(BLOOD_TITHE_COSTS[ability])
	var points := blood_tithe_points(state, owner)
	if points < cost:
		return {"error": "Not enough Blood Tithe points (%d required)." % cost}
	state.world_eaters.blood_tithe[owner] = points - cost
	if not state.world_eaters.blood_tithe_active.has(owner):
		state.world_eaters.blood_tithe_active[owner] = []
	state.world_eaters.blood_tithe_active[owner].append(ability)
	return {"ok": true, "ability": ability, "points": points - cost}

static func blood_tithe_ally_limit(category: String) -> int:
	return int(BLOOD_TITHE_LIMITS.get(category, 500))

static func blood_tithe_allies_allowed(state: Dictionary, owner: int) -> bool:
	return enabled(state) and has_detachment(state, owner, "khorne-daemonkin")

# --- Possessed Slaughterband: Brazen Fury --------------------------------

static func brazen_fury_applies(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not has_detachment(state, _squad_owner(state, squad), "possessed-slaughterband"):
		return false
	return _squad_has_keyword(state, squad, "POSSESSED") or _squad_has_slug(state, squad, "eightbound") or _squad_has_slug(state, squad, "exalted-eightbound")

static func brazen_fury_distance(state: Dictionary, squad: int, roller: Callable = Callable()) -> int:
	if not brazen_fury_applies(state, squad):
		return 0
	for unit: Dictionary in _squad_units(state, squad, true):
		if str(unit.get("enhancement_id", "")) == "malicious-vigour":
			return 6
	return clampi(int(roller.call()) if roller.is_valid() else 1, 1, 6)

static func activate_brazen_fury(state: Dictionary, squad: int, roller: Callable = Callable()) -> Dictionary:
	var distance := brazen_fury_distance(state, squad, roller)
	if distance <= 0:
		return {"error": "Brazen Fury requires a World Eaters Possessed unit in the Possessed Slaughterband."}
	state.world_eaters.brazen_fury[squad] = {"turn": int(state.get("turn", 0)), "distance": distance}
	return {"ok": true, "distance": distance}

# --- Goretrack Onslaught: Rush to the Fray -------------------------------

static func mark_disembarked(state: Dictionary, squad: int) -> void:
	if not enabled(state):
		return
	state.world_eaters.rush_to_the_fray[squad] = {"turn": int(state.get("turn", 0))}

static func rush_to_the_fray_active(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not has_detachment(state, _squad_owner(state, squad), "goretrack-onslaught"):
		return false
	var record: Variant = state.get("world_eaters", {}).get("rush_to_the_fray", {}).get(squad, {})
	return record is Dictionary and int(record.get("turn", -1)) == int(state.get("turn", -2))

# --- Brazen Engines: Rampaging Terrors -----------------------------------

static func terror_of_khorne_applies(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not has_detachment(state, _squad_owner(state, squad), "brazen-engines"):
		return false
	return _squad_has_keyword(state, squad, "DAEMON") and _squad_has_keyword(state, squad, "VEHICLE")

static func select_terror_of_khorne_target(state: Dictionary, squad: int, enemy_squad: int) -> Dictionary:
	if not terror_of_khorne_applies(state, squad):
		return {"error": "Terror of Khorne requires a friendly Daemon Vehicle in the Brazen Engines detachment."}
	var key := "%d:%s:%d" % [int(state.get("turn", 0)), str(state.get("phase", "")), enemy_squad]
	if state.world_eaters.terror_of_khorne.has(key):
		return {"error": "That enemy unit has already been selected for Terror of Khorne this phase."}
	state.world_eaters.terror_of_khorne[key] = {"turn": int(state.get("turn", 0)), "phase": str(state.get("phase", ""))}
	return {"ok": true, "battle_shock_modifier": -1}

static func terror_of_khorne_test_modifier(state: Dictionary, enemy_squad: int) -> int:
	var key := "%d:%s:%d" % [int(state.get("turn", 0)), str(state.get("phase", "")), enemy_squad]
	return -1 if state.get("world_eaters", {}).get("terror_of_khorne", {}).has(key) else 0

# --- Butchers of Khorne: Adamantine Avalanche ----------------------------

static func activate_adamantine_avalanche(state: Dictionary, owner: int, blessing: String, terminator_squad: int) -> Dictionary:
	if not enabled(state) or not has_detachment(state, owner, "butchers-of-khorne"):
		return {"error": "Adamantine Avalanche requires the Butchers of Khorne detachment."}
	if str(state.get("phase", "")) != "fight":
		return {"error": "Adamantine Avalanche is used at the start of the Fight phase."}
	if not _squad_has_keyword(state, terminator_squad, "TERMINATOR") and not _squad_has_slug(state, terminator_squad, "world-eaters-chaos-terminators"):
		return {"error": "Adamantine Avalanche requires a friendly Terminator Squad."}
	if not BLESSINGS.has(blessing):
		return {"error": "Unknown Blessing of Khorne: %s" % blessing}
	state.world_eaters.adamantine_avalanche[owner] = {
		"blessing": blessing,
		"turn": int(state.get("turn", 0)),
		"phase": str(state.get("phase", "")),
		"squad": terminator_squad,
	}
	return {"ok": true, "blessing": blessing}

static func adamantine_avalanche_active(state: Dictionary, squad: int, blessing: String) -> bool:
	if not enabled(state) or not _squad_has_keyword(state, squad, "TERMINATOR"):
		return false
	var owner := _squad_owner(state, squad)
	var record: Dictionary = state.get("world_eaters", {}).get("adamantine_avalanche", {}).get(owner, {})
	if str(record.get("blessing", "")) != blessing:
		return false
	return int(record.get("turn", -1)) == int(state.get("turn", -2)) and str(record.get("phase", "")) == str(state.get("phase", ""))

# --- Enhancement helpers --------------------------------------------------

static func blood_forged_armour_save(unit: Dictionary) -> int:
	return 2 if str(unit.get("enhancement_id", "")) == "blood-forged-armour" else 0

static func murder_forged_entity_applies(unit: Dictionary) -> bool:
	return str(unit.get("enhancement_id", "")) == "murder-forged-entity"

static func frenzied_focus_critical_threshold(unit: Dictionary) -> int:
	return 5 if str(unit.get("enhancement_id", "")) == "frenzied-focus" else 6

static func violent_demise_profile(unit: Dictionary) -> Dictionary:
	if str(unit.get("enhancement_id", "")) != "violent-demise":
		return {}
	return {"trigger": 2, "mortal_wounds": "D3+1"}

static func killing_clarity_cp(state: Dictionary, squad: int, roller: Callable) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "slaughterbound"):
		return 0
	if not _squad_has_enhancement(state, squad, "killing-clarity"):
		return 0
	return 1 if int(roller.call()) >= 4 else 0

static func butcher_lord_infiltrators(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "butcher-lord")

static func murderous_onslaught_blocks_overwatch(state: Dictionary, squad: int) -> bool:
	return enabled(state) and rush_to_the_fray_active(state, squad) and _squad_has_enhancement(state, squad, "murderous-onslaught")

static func aggressive_deployment_scouts(state: Dictionary, squad: int) -> int:
	return 9 if enabled(state) and _squad_has_enhancement(state, squad, "aggressive-deployment") else 0

static func infernal_infusion_fights_first(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "infernal-infusion")

static func _squad_has_enhancement(state: Dictionary, squad: int, enhancement_id: String) -> bool:
	for unit: Dictionary in _squad_units(state, squad, true):
		if str(unit.get("enhancement_id", "")) == enhancement_id:
			return true
	return false

# --- Unified dispatcher stratagem activator (Milestone B/C) ---
# Real activation semantics mirroring the established activator pattern
# (Emperor's Children / Death Guard / World Eaters): validates module
# enablement, detachment, squad ownership and CP (with this module's
# stratagem CP discount where one exists), deducts CP exactly once, and
# records the activation in the module bucket that existing combat hooks
# consume (e.g. Death Guard disgustingly-resilient damage reduction,
# World Eaters hack-and-slash). Cards without a consuming hook yet still
# record a real, CP-costed activation for coverage and future wiring.

static func _stratagem_bucket(state: Dictionary) -> Dictionary:
	if not state.get("world_eaters", null) is Dictionary:
		state["world_eaters"] = {}
	var bucket: Dictionary = state["world_eaters"]
	if not bucket.get("active_stratagems", null) is Dictionary:
		bucket["active_stratagems"] = {}
	return bucket


static func _stratagem_error(state: Dictionary, player: int, squad: int, stratagem_id: String) -> String:
	if not enabled(state):
		return "Faction rules are not enabled for this match."
	if not STRATAGEMS.has(stratagem_id):
		return "Unknown stratagem: " + stratagem_id
	var spec: Dictionary = STRATAGEMS[stratagem_id]
	var wanted_detachment := str(spec.get("detachment", ""))
	if not wanted_detachment.is_empty() and not has_detachment(state, player, wanted_detachment):
		return "%s requires the %s detachment." % [str(spec.get("name", stratagem_id)), wanted_detachment]
	if not state.get("squads", {}).has(squad) or int(state.squads[squad].get("owner", -1)) != player:
		return "Choose a living friendly unit."
	var living_models := 0
	for unit_var: Variant in state.get("units", {}).values():
		var unit: Dictionary = unit_var
		if int(unit.get("squad", -1)) == squad and int(unit.get("wounds", 0)) > 0 and bool(unit.get("on_battlefield", true)):
			living_models += 1
	if living_models == 0:
		return "Choose a living friendly unit."
	var bucket := _stratagem_bucket(state)
	var existing: Dictionary = bucket.active_stratagems.get(squad, {})
	if existing is Dictionary and (existing.get(stratagem_id, {}) as Dictionary).get("phase_key", "") == "%d:%s" % [int(state.get("turn", 1)), str(state.get("phase", ""))]:
		return "%s was already used by this unit this phase." % str(spec.get("name", stratagem_id))
	var cost := _stratagem_cost(state, player, squad, stratagem_id)
	if int(state.get("cp", {}).get(player, state.get("cp", {}).get(str(player), 0))) < cost:
		return "Not enough CP."
	return ""


static func _stratagem_cost(state: Dictionary, player: int, squad: int, stratagem_id: String) -> int:
	var base_cost := int((STRATAGEMS.get(stratagem_id, {}) as Dictionary).get("cost", 1))
	var discount := stratagem_cp_discount(state, player, squad, stratagem_id)
	base_cost -= discount
	return maxi(0, base_cost)


static func activate_stratagem(state: Dictionary, player: int, squad: int, stratagem_id: String, target_squad: int = -1, roller: Callable = Callable()) -> Dictionary:
	var err := _stratagem_error(state, player, squad, stratagem_id)
	if not err.is_empty():
		return {"error": err}
	var cost := _stratagem_cost(state, player, squad, stratagem_id)
	var cp_table: Dictionary = state.get("cp", {})
	cp_table[player] = int(cp_table.get(player, cp_table.get(str(player), 0))) - cost
	state.cp = cp_table
	consume_stratagem_cp_discount(state, player, squad, stratagem_id)
	var bucket := _stratagem_bucket(state)
	var existing: Dictionary = bucket.active_stratagems.get(squad, {})
	if not existing is Dictionary:
		existing = {}
	existing[stratagem_id] = {"turn": int(state.get("turn", 1)), "phase_key": "%d:%s" % [int(state.get("turn", 1)), str(state.get("phase", ""))]}
	bucket.active_stratagems[squad] = existing
	state["world_eaters"] = bucket
	return {"error": "", "cost_paid": cost, "stratagem": stratagem_id, "squad": squad}

# --- Stratagem combat-effect table (Milestone C follow-up) ---
# Generated from verified Wahapedia 11e card texts (live pages, Oct 2026 books;
# see docs/verification/three-points-roadmap.md). Consumed by StratagemEffects.
const STRATAGEM_EFFECTS := {
	"apoplectic-frenzy": {"duration": "turn"},
	"bloody-vengeance": {"duration": "battle"},
	"brazen-idol": {"fnp": 5, "fnp_mortal_only": true, "duration": "battle"},
	"daemonic-fury": {"duration": "turn"},
	"daemonic-resistance": {"wound_modifier_against": -1},
	"fail-not-the-blood-god": {"hit_reroll": "all"},
	"frenzied-resilience": {"damage_reduction": 1, "duration": "battle"},
	"hack-and-slash": {"ap_improve": 1, "melee_only": true},
	"horrifying-violence": {"duration": "turn"},
	"in-the-shadow-of-brass-idols": {"fnp": 6},
	"punish-the-craven": {"fnp": 4, "duration": "battle"},
	"scorn-the-witch": {"fnp": 4, "fnp_mortal_only": true},
	"wrath-beyond-reason": {"duration": "turn"},
}


# --- Unified dispatcher interactive hooks (Milestone B completion) ---

static func interactive_actions(state: Dictionary, player: int) -> Array:
	var out: Array = []
	if not enabled(state):
		return out
	if str(state.get("phase", "")) == "command":
		var current: Array = state.get("world_eaters", {}).get("active_blessings", {}).get(player, [])
		for blessing_id: Variant in BLESSINGS.keys():
			var blessing := str(blessing_id)
			if blessing in current:
				continue
			out.append({"action_id": "blessing-of-khorne", "label": "Blessing: %s" % blessing.replace("-", " ").capitalize(), "cp_cost": 0, "capability_id": "blessings-of-khorne", "option": blessing, "summary": "Activate this Blessing of Khorne for this battle round."})
	var squad_ids: Array = state.get("squads", {}).keys()
	squad_ids.sort()
	for squad_var: Variant in squad_ids:
		var squad := int(squad_var)
		if int(state.squads[squad].get("owner", -1)) == player and _squad_has_keyword(state, squad, "POSSESSED"):
			out.append({"action_id": "brazen-fury", "label": "Brazen Fury", "cp_cost": 0, "capability_id": "brazen-fury", "squad": squad, "summary": "This Possessed unit surges with Brazen Fury."})
	return out


static func execute_interactive_action(state: Dictionary, player: int, action_id: String, squad: int = -1, target_squad: int = -1, params: Dictionary = {}, roller: Callable = Callable()) -> Dictionary:
	match action_id:
		"blessing-of-khorne":
			var chosen: Array[String] = []
			for existing: Variant in state.get("world_eaters", {}).get("active_blessings", {}).get(player, []):
				chosen.append(str(existing))
			var blessing := str(params.get("option", ""))
			if blessing not in chosen:
				chosen.append(blessing)
			while chosen.size() > 2:
				chosen.pop_front()
			return activate_blessings(state, player, chosen)
		"brazen-fury":
			return activate_brazen_fury(state, squad, roller)
	return {"error": "Unknown World Eaters interactive action: " + action_id}

const STRATAGEM_FLAGS := {
	"apoplectic-frenzy": {"charge_after_advance": true, "duration": "turn"},
	"horrifying-violence": {"battleshock_enemy": true, "battleshock_range": 6, "battleshock_modifier": -1, "duration": "turn"},
	"punish-the-craven": {"shoot_after_fallback": true, "charge_after_fallback": true, "move_bonus": 2, "battleshock_enemy": true, "battleshock_range": 3, "duration": "turn"},
}

const STRATAGEM_IMMEDIATES := {
	"aggressive-disembarkation": {"disembark_range": 6},
	"drawn-to-the-slaughter": {"return_unit_reserves": true, "once_per_battle": true},
	"fury-unleashed": {"disembark_range": 6, "disembark_prefer_keyword": "KHORNE BERZERKERS", "move_allowance": "D6+2", "move_direction": "toward_enemy"},
	"goaded-to-fury": {"move_allowance": "D6", "move_direction": "toward_enemy"},
	"unrelenting-advance": {"move_allowance": "6", "move_direction": "toward_enemy"},
	"murder-call": {"redeploy_reserves": true},
	"rapid-manifestation": {"setup_anywhere": true, "setup_exclusion": 6, "setup_no_charge": true},
	"summoned-by-slaughter": {"setup_anywhere": true, "setup_anchor_range": 9, "setup_exclusion": 6, "once_per_round": true, "setup_prefer_keyword": "BLOODLETTERS"},
}
