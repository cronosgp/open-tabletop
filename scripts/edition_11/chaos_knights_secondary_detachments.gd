extends RefCounted
## Chaos Knights 11e secondary detachment module (6 new standard detachments).
##
## Source: verified local Wahapedia 11e Chaos Knights slice
## `.tools/wahapedia/11e/chaos-knights/20261031T053336Z-chaos-knights-slice`
## (book 000000070, App v1.2). Three local-slice gaps were resolved against the live
## Wahapedia 11e Chaos Knights page (recorded in docs/data/chaos-knights-coverage.md):
## `Iconoclast Fiefdom` gains `Wretched Thralls`, `DARK SACRIFICE` and `COURSING
## THRALLS`; `Houndpack Lance` gains `VOX-HOWL`.  There are no Boarding Actions
## detachments in this faction slice.
##
## `Traitoris Lance` and `Lords of Dread` keep their existing modules; this module owns
## all 8 standard detachment identities, all 28 Enhancements, all 39 Stratagems, and
## the secondary-detachment hooks consumed by `FactionRegistry`.

const Capabilities = preload("res://scripts/edition_11/capabilities.gd")
const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const Terrain = preload("res://scripts/edition_11/terrain.gd")
const LordsOfDread = preload("res://scripts/edition_11/lords_of_dread.gd")
const DetachmentStateScript = preload("res://scripts/edition_11/detachment_state.gd")

const ID := "chaos-knights-secondary-detachments-2026-12-v1"
const FACTION := "Chaos Knights"

const SUPPORTED_DETACHMENT_CAPABILITIES := [
	"traitoris-lance", "lords-of-dread", "iconoclast-fiefdom", "infernal-lance",
	"houndpack-lance", "helhunt-lance", "bastions-of-tyranny", "hunting-warpack",
]

const DETACHMENTS := {
	"traitoris-lance": {
		"id": "traitoris-lance", "source_id": "000000806", "name": "Traitoris Lance", "dp": 2,
		"force_dispositions": ["purge-the-foe"], "rule_name": "Paragons of Terror",
		"ability_id": "000008518", "tags": [], "supported": true,
	},
	"lords-of-dread": {
		"id": "lords-of-dread", "source_id": "000001076", "name": "Lords of Dread", "dp": 2,
		"force_dispositions": ["take-and-hold"], "rule_name": "Tyrannical Court",
		"ability_id": "000010307", "tags": [], "supported": true,
	},
	"iconoclast-fiefdom": {
		"id": "iconoclast-fiefdom", "source_id": "000000989", "name": "Iconoclast Fiefdom", "dp": 1,
		"force_dispositions": ["take-and-hold"], "rule_name": "Wretched Thralls",
		"ability_id": "", "tags": [], "supported": true,
		"live_verified": true,
	},
	"infernal-lance": {
		"id": "infernal-lance", "source_id": "000001075", "name": "Infernal Lance", "dp": 3,
		"force_dispositions": ["purge-the-foe", "priority-assets"], "rule_name": "Malefic Surge",
		"ability_id": "000010303", "tags": [], "supported": true,
	},
	"houndpack-lance": {
		"id": "houndpack-lance", "source_id": "000001077", "name": "Houndpack Lance", "dp": 2,
		"force_dispositions": ["reconnaissance"], "rule_name": "Marked Prey",
		"ability_id": "000010311", "tags": [], "supported": true,
		"live_verified": true,
	},
	"helhunt-lance": {
		"id": "helhunt-lance", "source_id": "000001144", "name": "Helhunt Lance", "dp": 2,
		"force_dispositions": ["disruption"], "rule_name": "Masters of the Pack",
		"ability_id": "000010750", "tags": [], "supported": true,
	},
	"bastions-of-tyranny": {
		"id": "bastions-of-tyranny", "source_id": "000001173", "name": "Bastions of Tyranny", "dp": 1,
		"force_dispositions": ["priority-assets"], "rule_name": "Annihilate the Unworthy",
		"ability_id": "000011011", "tags": [], "supported": true,
	},
	"hunting-warpack": {
		"id": "hunting-warpack", "source_id": "000001174", "name": "Hunting Warpack", "dp": 1,
		"force_dispositions": ["reconnaissance"], "rule_name": "Scenting Fear",
		"ability_id": "000011015", "tags": ["war-dogs"], "supported": true,
	},
}

const ENHANCEMENTS := {
	# Traitoris Lance (000000806)
	"nightmares-master": {"id": "000008516002", "name": "Nightmare's Master", "cost": 20, "detachment": "traitoris-lance", "requires": "chaos-knights"},
	"tyrants-shadow": {"id": "000008516003", "name": "Tyrant's Shadow", "cost": 25, "detachment": "traitoris-lance", "requires": "chaos-knights"},
	"malevolent-heraldry": {"id": "000008516004", "name": "Malevolent Heraldry", "cost": 30, "detachment": "traitoris-lance", "requires": "chaos-knights"},
	"veil-of-medrengard": {"id": "000008516005", "name": "Veil of Medrengard", "cost": 35, "detachment": "traitoris-lance", "requires": "chaos-knights"},
	# Lords of Dread (000001076)
	"throne-mechanicum-of-skulls": {"id": "000010308002", "name": "Throne Mechanicum of Skulls", "cost": 25, "detachment": "lords-of-dread", "requires": "chaos-knights"},
	"blade-of-celerity": {"id": "000010308003", "name": "Blade of Celerity", "cost": 35, "detachment": "lords-of-dread", "requires": "chaos-knights"},
	"warp-borne-stalker": {"id": "000010308004", "name": "Warp-borne Stalker", "cost": 25, "detachment": "lords-of-dread", "requires": "chaos-knights"},
	"putrid-carapace": {"id": "000010308005", "name": "Putrid Carapace", "cost": 30, "detachment": "lords-of-dread", "requires": "chaos-knights"},
	"mirror-of-fates": {"id": "000010308006", "name": "Mirror of Fates", "cost": 30, "detachment": "lords-of-dread", "requires": "chaos-knights"},
	"blessing-of-the-dark-master": {"id": "000010308007", "name": "Blessing of the Dark Master", "cost": 20, "detachment": "lords-of-dread", "requires": "chaos-knights"},
	# Iconoclast Fiefdom (000000989)
	"cruel-lashmaster": {"id": "000009765002", "name": "Cruel Lashmaster (Aura)", "cost": 25, "detachment": "iconoclast-fiefdom", "requires": "chaos-knights"},
	"iconoclast-idol": {"id": "000009765003", "name": "Iconoclast Idol (Aura)", "cost": 20, "detachment": "iconoclast-fiefdom", "requires": "chaos-knights"},
	# Infernal Lance (000001075)
	"knight-diabolus": {"id": "000010304002", "name": "Knight Diabolus", "cost": 25, "detachment": "infernal-lance", "requires": "chaos-knights"},
	"blasphemous-engine": {"id": "000010304003", "name": "Blasphemous Engine", "cost": 35, "detachment": "infernal-lance", "requires": "chaos-knights"},
	"fleshmetal-fusion": {"id": "000010304004", "name": "Fleshmetal Fusion", "cost": 35, "detachment": "infernal-lance", "requires": "chaos-knights"},
	"bestial-aspect": {"id": "000010304005", "name": "Bestial Aspect", "cost": 30, "detachment": "infernal-lance", "requires": "chaos-knights"},
	# Houndpack Lance (000001077)
	"preyslayers-mantle": {"id": "000010312002", "name": "Preyslayer's Mantle", "cost": 15, "detachment": "houndpack-lance", "requires": "war-dog"},
	"final-howl": {"id": "000010312003", "name": "Final Howl (Aura)", "cost": 20, "detachment": "houndpack-lance", "requires": "war-dog"},
	"loping-predator": {"id": "000010312004", "name": "Loping Predator", "cost": 10, "detachment": "houndpack-lance", "requires": "war-dog"},
	"panoply-of-the-cursed-knight": {"id": "000010312005", "name": "Panoply of the Cursed Knight", "cost": 15, "detachment": "houndpack-lance", "requires": "war-dog"},
	# Helhunt Lance (000001144)
	"aspect-of-the-beast": {"id": "000010751002", "name": "Aspect of the Beast", "cost": 30, "detachment": "helhunt-lance", "requires": "chaos-knights"},
	"hunters-helm": {"id": "000010751003", "name": "Hunter's Helm", "cost": 15, "detachment": "helhunt-lance", "requires": "chaos-knights"},
	"octagram-of-conjuration": {"id": "000010751004", "name": "Octagram of Conjuration", "cost": 40, "detachment": "helhunt-lance", "requires": "knight-abominant"},
	"throne-tyrannicus": {"id": "000010751005", "name": "Throne Tyrannicus", "cost": 25, "detachment": "helhunt-lance", "requires": "titanic"},
	# Bastions of Tyranny (000001173)
	"pterrorshade-rookery": {"id": "000011012002", "name": "Pterrorshade Rookery", "cost": 20, "detachment": "bastions-of-tyranny", "requires": "knight-tyrant"},
	"hate-filled-dominion": {"id": "000011012003", "name": "Hate-Filled Dominion", "cost": 20, "detachment": "bastions-of-tyranny", "requires": "knight-tyrant"},
	# Hunting Warpack (000001174)
	"soul-spoor-auspicator": {"id": "000011016002", "name": "Soul-Spoor Auspicator", "cost": 15, "detachment": "hunting-warpack", "requires": "huntsman", "upgrade": true},
	"snarling-rivalry": {"id": "000011016003", "name": "Snarling Rivalry", "cost": 10, "detachment": "hunting-warpack", "requires": "executioner", "upgrade": true},
}

const STRATAGEMS := {
	# Traitoris Lance (000008517)
	"pterrorshades": {"id": "000008517002", "name": "PTERRORSHADES", "cost": 1, "turn": "either", "phase": "any", "detachment": "traitoris-lance"},
	"conquerors-without-mercy": {"id": "000008517003", "name": "CONQUERORS WITHOUT MERCY", "cost": 1, "turn": "either", "phase": "fight", "detachment": "traitoris-lance"},
	"disdain-for-the-weak": {"id": "000008517004", "name": "DISDAIN FOR THE WEAK", "cost": 1, "turn": "either", "phase": "fight", "detachment": "traitoris-lance"},
	"a-long-leash": {"id": "000008517005", "name": "A LONG LEASH", "cost": 1, "turn": "your", "phase": "command", "detachment": "traitoris-lance"},
	"imperious-advance": {"id": "000008517006", "name": "IMPERIOUS ADVANCE", "cost": 1, "turn": "your", "phase": "movement", "detachment": "traitoris-lance"},
	"storm-of-darkness": {"id": "000008517007", "name": "STORM OF DARKNESS", "cost": 1, "turn": "opponent", "phase": "shooting", "detachment": "traitoris-lance"},
	# Lords of Dread (000010309)
	"claimed-for-the-dark-gods": {"id": "000010309002", "name": "CLAIMED FOR THE DARK GODS", "cost": 1, "turn": "your", "phase": "command", "detachment": "lords-of-dread"},
	"spiteful-demise": {"id": "000010309003", "name": "SPITEFUL DEMISE", "cost": 1, "turn": "either", "phase": "any", "detachment": "lords-of-dread"},
	"runes-of-disdain": {"id": "000010309004", "name": "RUNES OF DISDAIN", "cost": 2, "turn": "either", "phase": "shooting", "detachment": "lords-of-dread"},
	"titanic-duel": {"id": "000010309005", "name": "TITANIC DUEL", "cost": 1, "turn": "either", "phase": "shooting", "detachment": "lords-of-dread"},
	"trophy-hunter": {"id": "000010309006", "name": "TROPHY HUNTER", "cost": 1, "turn": "either", "phase": "fight", "detachment": "lords-of-dread"},
	"crushed-like-vermin": {"id": "000010309007", "name": "CRUSHED LIKE VERMIN", "cost": 1, "turn": "your", "phase": "movement", "detachment": "lords-of-dread"},
	# Iconoclast Fiefdom (000009766; live page adds DARK SACRIFICE and COURSING THRALLS)
	"avenge-the-masters": {"id": "000009766002", "name": "AVENGE THE MASTERS!", "cost": 1, "turn": "either", "phase": "any", "detachment": "iconoclast-fiefdom"},
	"dark-sacrifice": {"id": "", "name": "DARK SACRIFICE", "cost": 1, "turn": "your", "phase": "command", "detachment": "iconoclast-fiefdom", "live_verified": true},
	"coursing-thralls": {"id": "", "name": "COURSING THRALLS", "cost": 1, "turn": "your", "phase": "shooting", "detachment": "iconoclast-fiefdom", "live_verified": true},
	# Infernal Lance (000010305)
	"profane-symbiosis": {"id": "000010305002", "name": "PROFANE SYMBIOSIS", "cost": 1, "turn": "either", "phase": "any", "detachment": "infernal-lance"},
	"hellforged-construction": {"id": "000010305003", "name": "HELLFORGED CONSTRUCTION", "cost": 1, "turn": "either", "phase": "fight", "detachment": "infernal-lance"},
	"corrupting-taint": {"id": "000010305004", "name": "CORRUPTING TAINT", "cost": 1, "turn": "your", "phase": "command", "detachment": "infernal-lance"},
	"unleash-balefire": {"id": "000010305005", "name": "UNLEASH BALEFIRE", "cost": 1, "turn": "your", "phase": "shooting", "detachment": "infernal-lance"},
	"warp-vision": {"id": "000010305006", "name": "WARP VISION", "cost": 1, "turn": "your", "phase": "shooting", "detachment": "infernal-lance"},
	"diabolic-bulwark": {"id": "000010305007", "name": "DIABOLIC BULWARK", "cost": 1, "turn": "opponent", "phase": "shooting", "detachment": "infernal-lance"},
	# Houndpack Lance (000010313; live page adds VOX-HOWL)
	"vox-howl": {"id": "", "name": "VOX-HOWL", "cost": 2, "turn": "either", "phase": "shooting_or_fight", "detachment": "houndpack-lance", "live_verified": true},
	"hungry-for-combat": {"id": "000010313003", "name": "HUNGRY FOR COMBAT", "cost": 1, "turn": "either", "phase": "fight", "detachment": "houndpack-lance"},
	"cunning-hunter": {"id": "000010313004", "name": "CUNNING HUNTER", "cost": 1, "turn": "your", "phase": "movement", "detachment": "houndpack-lance"},
	"animalistic-rage": {"id": "000010313005", "name": "ANIMALISTIC RAGE", "cost": 1, "turn": "either", "phase": "shooting_or_fight", "detachment": "houndpack-lance"},
	"harrying-hounds": {"id": "000010313006", "name": "HARRYING HOUNDS", "cost": 1, "turn": "opponent", "phase": "movement", "detachment": "houndpack-lance"},
	"encircling-pack": {"id": "000010313007", "name": "ENCIRCLING PACK", "cost": 1, "turn": "opponent", "phase": "fight", "detachment": "houndpack-lance"},
	# Helhunt Lance (000010752)
	"feral-arrogance": {"id": "000010752002", "name": "FERAL ARROGANCE", "cost": 1, "turn": "either", "phase": "any", "detachment": "helhunt-lance"},
	"merciless-fusillade": {"id": "000010752003", "name": "MERCILESS FUSILLADE", "cost": 1, "turn": "either", "phase": "shooting_or_fight", "detachment": "helhunt-lance"},
	"beasthide-manifestation": {"id": "000010752004", "name": "BEASTHIDE MANIFESTATION", "cost": 1, "turn": "either", "phase": "shooting_or_fight", "detachment": "helhunt-lance"},
	"flush-the-quarry": {"id": "000010752005", "name": "FLUSH THE QUARRY", "cost": 1, "turn": "your", "phase": "movement", "detachment": "helhunt-lance"},
	"contemptuous-volleys": {"id": "000010752006", "name": "CONTEMPTUOUS VOLLEYS", "cost": 1, "turn": "your", "phase": "movement", "detachment": "helhunt-lance"},
	"goaded-beast": {"id": "000010752007", "name": "GOADED BEAST", "cost": 1, "turn": "opponent", "phase": "shooting", "detachment": "helhunt-lance"},
	# Bastions of Tyranny (000011013)
	"rune-cursed-stronghold": {"id": "000011013002", "name": "RUNE-CURSED STRONGHOLD", "cost": 1, "turn": "either", "phase": "any", "detachment": "bastions-of-tyranny"},
	"pitiless-focus": {"id": "000011013003", "name": "PITILESS FOCUS", "cost": 1, "turn": "your", "phase": "movement", "detachment": "bastions-of-tyranny"},
	"intimidating-reminder": {"id": "000011013004", "name": "INTIMIDATING REMINDER", "cost": 1, "turn": "your", "phase": "shooting", "detachment": "bastions-of-tyranny"},
	# Hunting Warpack (000011017)
	"insensate-bloodthirst": {"id": "000011017002", "name": "INSENSATE BLOODTHIRST", "cost": 1, "turn": "either", "phase": "fight", "detachment": "hunting-warpack"},
	"leash-of-the-masters": {"id": "000011017003", "name": "LEASH OF THE MASTERS", "cost": 1, "turn": "your", "phase": "shooting", "detachment": "hunting-warpack"},
	"stalking-focus": {"id": "000011017004", "name": "STALKING FOCUS", "cost": 1, "turn": "opponent", "phase": "shooting", "detachment": "hunting-warpack"},
}

# ---------------------------------------------------------------------------
# State and lifecycle (rules_module adapter for FactionRegistry)
# ---------------------------------------------------------------------------

static func _ensure_subdict(parent: Dictionary, key: String) -> Dictionary:
	if not parent.has(key) or not parent[key] is Dictionary:
		parent[key] = {}
	return parent[key]

static func _ensure_state(state: Dictionary) -> Dictionary:
	if not state.has("chaos_knights") or not state.chaos_knights is Dictionary:
		state.chaos_knights = {}
	var secondary := _ensure_subdict(state.chaos_knights, "secondary")
	for key: String in ["owners", "detachments"]:
		if not secondary.has(key):
			secondary[key] = [] if key == "owners" else {}
	for key: String in ["buffs", "malefic", "marked", "marked_prey", "scenting", "aflame", "suppressed", "characters"]:
		_ensure_subdict(secondary, key)
	return secondary

static func _slug(unit: Dictionary) -> String:
	var def_id := str(unit.get("definition_id", ""))
	return def_id.get_slice(":", 3) if def_id.count(":") >= 3 else ""

static func _model_has_keyword(unit: Dictionary, keyword: String) -> bool:
	var wanted := keyword.strip_edges().to_upper()
	for kw: Variant in unit.get("keywords", []):
		if str(kw).strip_edges().to_upper() == wanted:
			return true
	return false

static func is_chaos_knights_model(unit: Dictionary) -> bool:
	return str(unit.get("definition_id", "")).contains(":chaos-knights:") or _model_has_keyword(unit, "CHAOS KNIGHTS")

static func is_faction_player(state: Dictionary, player: int) -> bool:
	var found := false
	for model: int in state.get("units", {}):
		var unit: Dictionary = state.units[model]
		if int(unit.get("owner", -1)) != player:
			continue
		var squad := int(unit.get("squad", -1))
		if bool(unit.get("allied_unit", false)) or bool(state.get("squads", {}).get(squad, {}).get("allied_unit", false)):
			continue
		if is_chaos_knights_model(unit):
			found = true
		else:
			return false
	return found

static func enable(state: Dictionary, detachments_by_owner: Dictionary = {}) -> Dictionary:
	if state.has("error"):
		return state
	var secondary := _ensure_state(state)
	for owner in [1, 2]:
		if not detachments_by_owner.has(owner) and not detachments_by_owner.has(str(owner)) and not is_faction_player(state, owner):
			continue
		var requested: Variant = detachments_by_owner.get(owner, detachments_by_owner.get(str(owner), secondary.detachments.get(owner, "traitoris-lance")))
		var req_ids: Array[String] = DetachmentStateScript.normalize_ids(requested)
		var chosen := (req_ids[0] if not req_ids.is_empty() else str(requested)).strip_edges().to_lower()
		if chosen.is_empty() or not DETACHMENTS.has(chosen):
			chosen = "traitoris-lance"
		if req_ids.size() > 1:
			DetachmentStateScript.register_owner_detachments(state, owner, req_ids)
		secondary.detachments[owner] = chosen
		if owner not in secondary.owners:
			secondary.owners.append(owner)
		if not state.has("detachments") or not state.detachments is Dictionary:
			state.detachments = {}
		state.detachments[owner] = chosen
		var all_dets := DetachmentStateScript.owner_detachments(state, owner, chosen)
		for det_id: String in all_dets:
			if det_id in SUPPORTED_DETACHMENT_CAPABILITIES and DETACHMENTS.has(det_id):
				Capabilities.admit(state, det_id, str(DETACHMENTS[det_id].get("source_id", ID)))
		if "lords-of-dread" in all_dets:
			LordsOfDread.enable(state, {owner: "lords-of-dread"})
	secondary.owners.sort()
	return state

static func enabled(state: Dictionary) -> bool:
	var secondary: Variant = state.get("chaos_knights", {}).get("secondary", {})
	return secondary is Dictionary and not (secondary.get("owners", []) as Array).is_empty()

static func player_enabled(state: Dictionary, player: int) -> bool:
	return enabled(state) and int(player) in state.chaos_knights.secondary.get("owners", [])

static func detachment_for(state: Dictionary, player: int) -> String:
	if not player_enabled(state, player):
		return ""
	return str(state.chaos_knights.secondary.get("detachments", {}).get(player, "traitoris-lance"))

static func detachments_for(state: Dictionary, player: int) -> Array[String]:
	var primary := detachment_for(state, player)
	if primary.is_empty():
		return []
	return DetachmentStateScript.owner_detachments(state, player, primary)

static func has_detachment(state: Dictionary, player: int, detachment_id: String) -> bool:
	var primary := detachment_for(state, player)
	if primary.is_empty():
		return false
	return DetachmentStateScript.has_detachment(state, player, detachment_id, primary)

static func active_detachment(state: Dictionary) -> String:
	return detachment_for(state, int(state.get("active", 1)))

static func _squad_owner(state: Dictionary, squad: int) -> int:
	return int(state.get("squads", {}).get(squad, {}).get("owner", -1))

static func _living_squad_models(state: Dictionary, squad: int, battlefield_only: bool = false) -> Array[int]:
	var result: Array[int] = []
	for model: int in state.get("units", {}):
		var unit: Dictionary = state.units[model]
		if int(unit.get("squad", -1)) != squad or int(unit.get("wounds", 0)) <= 0:
			continue
		if battlefield_only and not bool(unit.get("on_battlefield", true)):
			continue
		result.append(model)
	result.sort()
	return result

static func _squad_has_keyword(state: Dictionary, squad: int, keyword: String) -> bool:
	for model: int in _living_squad_models(state, squad):
		if _model_has_keyword(state.units[model], keyword):
			return true
	return false

static func _squad_has_slug(state: Dictionary, squad: int, slug: String) -> bool:
	for model: int in _living_squad_models(state, squad):
		if _slug(state.units[model]) == slug:
			return true
	return false

static func _squad_has_enhancement(state: Dictionary, squad: int, enhancement_id: String) -> bool:
	for model: int in _living_squad_models(state, squad):
		var unit: Dictionary = state.units[model]
		if str(unit.get("enhancement", unit.get("enhancement_id", ""))) == enhancement_id:
			return true
	return false

static func _phase_key(state: Dictionary) -> String:
	return str(state.get("phase", ""))

static func _battle_round(state: Dictionary) -> int:
	return int(state.get("battle_round", state.get("round", state.get("turn", 1))))

static func _buff(state: Dictionary, squad: int, buff_id: String) -> Dictionary:
	return state.get("chaos_knights", {}).get("secondary", {}).get("buffs", {}).get(squad, {}).get(buff_id, {})

static func _set_buff(state: Dictionary, squad: int, buff_id: String, scope: String = "phase", extra: Dictionary = {}) -> void:
	var secondary := _ensure_state(state)
	var buffs := _ensure_subdict(secondary, "buffs")
	if not buffs.has(squad) or not buffs[squad] is Dictionary:
		buffs[squad] = {}
	var rec := {"turn": int(state.get("turn", 1)), "phase": _phase_key(state), "scope": scope}
	for key: Variant in extra:
		rec[key] = extra[key]
	buffs[squad][buff_id] = rec

static func _buff_active(state: Dictionary, squad: int, buff_id: String) -> bool:
	var rec := _buff(state, squad, buff_id)
	if rec.is_empty():
		return false
	if int(rec.get("turn", -1)) != int(state.get("turn", 1)):
		return false
	if str(rec.get("scope", "phase")) == "phase" and str(rec.get("phase", "")) != _phase_key(state):
		return false
	return true

static func _distance_to_squad(state: Dictionary, model: Dictionary, squad: int) -> float:
	return Geometry.distance_to_target(state, model, squad)

static func _near_any_objective(state: Dictionary, squad: int) -> bool:
	for obj: Variant in state.get("mission", {}).get("objectives", []):
		if not obj is Dictionary:
			continue
		var pos: Vector2 = obj.get("position", Vector2.ZERO)
		var radius := float(obj.get("radius", 3.0))
		for model: int in _living_squad_models(state, squad):
			if state.units[model].get("position", Vector2.ZERO).distance_to(pos) <= radius + float(state.units[model].get("radius", 0.0)) + Terrain.EPSILON:
				return true
	return false

# ---------------------------------------------------------------------------
# Enhancement eligibility
# ---------------------------------------------------------------------------

static func _slug_from_identity(definition_id: String) -> String:
	if definition_id.contains(":"):
		return definition_id.get_slice(":", 3)
	return definition_id

static func enhancement_allowed_for_unit(enhancement_id: String, definition_id: String, keywords: Array = []) -> bool:
	if not ENHANCEMENTS.has(enhancement_id):
		return false
	var rec: Dictionary = ENHANCEMENTS[enhancement_id]
	var slug := _slug_from_identity(definition_id)
	var upper := str(keywords).to_upper()
	if "EPIC HERO" in upper:
		return false
	var requires := str(rec.get("requires", "chaos-knights"))
	if requires == "war-dog":
		return "WAR DOG" in upper or _slug_has(slug, "war-dog")
	if requires == "knight-tyrant":
		return "KNIGHT TYRANT" in upper or _slug_has(slug, "knight-tyrant")
	if requires == "knight-abominant":
		return "KNIGHT ABOMINANT" in upper or _slug_has(slug, "knight-abominant")
	if requires == "huntsman":
		return "HUNTSMAN" in upper or _slug_has(slug, "war-dog-huntsman")
	if requires == "executioner":
		return "EXECUTIONER" in upper or _slug_has(slug, "war-dog-executioner")
	if requires == "titanic":
		return "TITANIC" in upper or "TITANIC" in upper
	return "CHAOS KNIGHTS" in upper or _slug_has(slug, "knight-") or _slug_has(slug, "war-dog-")

static func _slug_has(slug: String, needle: String) -> bool:
	return slug == needle or slug.contains(needle)

# ---------------------------------------------------------------------------
# Detachment rules
# ---------------------------------------------------------------------------

static func wretched_thralls_allowed(state: Dictionary, player: int) -> bool:
	return player_enabled(state, player) and has_detachment(state, player, "iconoclast-fiefdom")

static func damned_leadership_reroll(state: Dictionary, squad: int) -> bool:
	var owner := _squad_owner(state, squad)
	return player_enabled(state, owner) and has_detachment(state, owner, "iconoclast-fiefdom") and _squad_has_keyword(state, squad, "DAMNED")

static func mark_enemy(state: Dictionary, player: int, target_squad: int) -> Dictionary:
	if not player_enabled(state, player) or not has_detachment(state, player, "iconoclast-fiefdom"):
		return {"error": "Avenge the Masters! requires the Iconoclast Fiefdom detachment."}
	if not state.get("squads", {}).has(target_squad) or _squad_owner(state, target_squad) == player:
		return {"error": "Avenge the Masters! marks one enemy unit."}
	var secondary := _ensure_state(state)
	secondary.marked[target_squad] = {"owner": player}
	return {"error": "", "marked": target_squad}

static func is_marked(state: Dictionary, target_squad: int) -> bool:
	return not state.get("chaos_knights", {}).get("secondary", {}).get("marked", {}).get(target_squad, {}).is_empty()

static func make_malefic_surge(state: Dictionary, player: int, squad: int, leadership_roll: int, chosen_ability: String = "") -> Dictionary:
	if not player_enabled(state, player) or not has_detachment(state, player, "infernal-lance"):
		return {"error": "Malefic Surge requires the Infernal Lance detachment."}
	if str(state.get("phase", "")) != "command":
		return {"error": "Malefic Surge is used in your Command phase."}
	if not state.get("squads", {}).has(squad) or _squad_owner(state, squad) != player:
		return {"error": "Malefic Surge targets one friendly Chaos Knights unit."}
	if not _squad_has_keyword(state, squad, "CHAOS KNIGHTS"):
		return {"error": "Malefic Surge targets CHAOS KNIGHTS units only."}
	if chosen_ability not in ["", "unholy-hunger", "diabolic-power", "unnatural-fortitude"]:
		return {"error": "Unsupported Malefic Surge ability: " + chosen_ability}
	var secondary := _ensure_state(state)
	var rec: Dictionary = secondary.malefic.get(squad, {})
	if not rec.is_empty() and int(rec.get("turn", -1)) == int(state.get("turn", 1)):
		return {"error": "This unit already made a Malefic Surge this Command phase."}
	var target := 6
	var models := _living_squad_models(state, squad)
	if not models.is_empty():
		target = int(state.units[models[0]].get("leadership_target", 6))
	var mortal := 0
	if leadership_roll < target:
		mortal = maxi(1, int(state.get("d3_roll", (int(state.get("turn", 1)) % 3) + 1)))
	var empowered := true
	secondary.malefic[squad] = {
		"owner": player, "turn": int(state.get("turn", 1)), "empowered": empowered,
		"ability": chosen_ability, "used": false,
	}
	return {"error": "", "empowered": empowered, "mortal_wounds": mortal}

static func malefic_ability(state: Dictionary, squad: int) -> String:
	var rec: Dictionary = state.get("chaos_knights", {}).get("secondary", {}).get("malefic", {}).get(squad, {})
	if rec.is_empty() or not bool(rec.get("empowered", false)) or bool(rec.get("used", false)):
		return ""
	return str(rec.get("ability", ""))

static func use_malefic_ability(state: Dictionary, squad: int) -> void:
	var secondary := _ensure_state(state)
	if secondary.malefic.has(squad):
		secondary.malefic[squad]["used"] = true

static func select_marked_prey(state: Dictionary, player: int, target_squad: int) -> Dictionary:
	if not player_enabled(state, player) or not has_detachment(state, player, "houndpack-lance"):
		return {"error": "Marked Prey requires the Houndpack Lance detachment."}
	if not state.get("squads", {}).has(target_squad) or _squad_owner(state, target_squad) == player:
		return {"error": "Marked Prey selects one enemy unit."}
	var secondary := _ensure_state(state)
	secondary.marked_prey[player] = {"squad": target_squad, "turn": int(state.get("turn", 1))}
	return {"error": "", "marked": target_squad}

static func marked_prey_for(state: Dictionary, player: int) -> int:
	var rec: Dictionary = state.get("chaos_knights", {}).get("secondary", {}).get("marked_prey", {}).get(player, {})
	return int(rec.get("squad", -1))

static func grants_battleline_for_slug(detachment_id: String, slug: String) -> bool:
	return detachment_id == "houndpack-lance" and _slug_has(slug, "war-dog")

static func unit_has_battleline(state: Dictionary, squad: int) -> bool:
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner):
		return false
	for model: int in _living_squad_models(state, squad):
		if _model_has_keyword(state.units[model], "BATTLELINE"):
			return true
		for det_id: String in detachments_for(state, owner):
			if grants_battleline_for_slug(det_id, _slug(state.units[model])):
				return true
	return false

static func selected_war_dog_characters(state: Dictionary, player: int) -> Array:
	var secondary: Dictionary = state.get("chaos_knights", {}).get("secondary", {})
	return (secondary.get("characters", {}).get(player, []) as Array).duplicate()

static func select_war_dog_characters(state: Dictionary, player: int, squads: Array) -> Dictionary:
	if not player_enabled(state, player) or not has_detachment(state, player, "houndpack-lance"):
		return {"error": "Houndpack Lance CHARACTER selection requires the Houndpack Lance detachment."}
	if squads.size() != 3:
		return {"error": "Select exactly three WAR DOG units."}
	for raw: Variant in squads:
		var squad := int(raw)
		if not state.get("squads", {}).has(squad) or _squad_owner(state, squad) != player or not _squad_has_keyword(state, squad, "WAR DOG"):
			return {"error": "Only friendly WAR DOG units can be selected."}
	var secondary := _ensure_state(state)
	var characters := _ensure_subdict(secondary, "characters")
	characters[player] = [int(squads[0]), int(squads[1]), int(squads[2])]
	return {"error": "", "characters": characters[player]}

static func masters_of_the_pack_active(state: Dictionary, model: Dictionary) -> bool:
	var owner := int(model.get("owner", -1))
	if not player_enabled(state, owner) or not has_detachment(state, owner, "helhunt-lance"):
		return false
	if not _model_has_keyword(model, "TITANIC") or not _model_has_keyword(model, "CHAOS KNIGHTS"):
		return false
	var count := 0
	for other: Dictionary in state.get("units", {}).values():
		if int(other.get("owner", -1)) != owner or int(other.get("wounds", 0)) <= 0 or not bool(other.get("on_battlefield", true)):
			continue
		if int(other.get("squad", -1)) == int(model.get("squad", -1)):
			continue
		if _model_has_keyword(other, "WAR DOG") and Geometry.edge(model, other) <= 9.0 + Terrain.EPSILON:
			count += 1
	return count >= 2

static func scenting_fear(state: Dictionary, player: int, target_squad: int) -> Dictionary:
	if not player_enabled(state, player) or not has_detachment(state, player, "hunting-warpack"):
		return {"error": "Scenting Fear requires the Hunting Warpack detachment."}
	if not state.get("squads", {}).has(target_squad) or _squad_owner(state, target_squad) == player:
		return {"error": "Scenting Fear selects one visible enemy unit."}
	var round_num := _battle_round(state)
	var secondary := _ensure_state(state)
	var rec: Dictionary = secondary.scenting.get(player, {})
	if int(rec.get("round", -1)) == round_num:
		return {"error": "Scenting Fear can only be used once per battle round."}
	var in_range := false
	for model: Dictionary in state.get("units", {}).values():
		if int(model.get("owner", -1)) != player or int(model.get("wounds", 0)) <= 0:
			continue
		if _model_has_keyword(model, "WAR DOG") and Geometry.distance_to_target(state, model, target_squad) <= 12.0 + Terrain.EPSILON:
			in_range = true
			break
	if not in_range:
		return {"error": "Scenting Fear requires a friendly WAR DOG unit within 12 inches."}
	secondary.scenting[player] = {"round": round_num, "squad": target_squad}
	return {"error": "", "target": target_squad, "detection_bonus": 6}

static func target_suppressed(state: Dictionary, target_squad: int) -> bool:
	var rec: Dictionary = state.get("chaos_knights", {}).get("secondary", {}).get("suppressed", {}).get(target_squad, {})
	return not rec.is_empty() and int(state.get("turn", 1)) < int(rec.get("expires_turn", -1))

static func target_aflame(state: Dictionary, target_squad: int) -> bool:
	var rec: Dictionary = state.get("chaos_knights", {}).get("secondary", {}).get("aflame", {}).get(target_squad, {})
	return not rec.is_empty() and int(state.get("turn", 1)) < int(rec.get("expires_turn", -1))

# ---------------------------------------------------------------------------
# FactionRegistry hooks
# ---------------------------------------------------------------------------

static func hit_bonus(state: Dictionary, squad: int, _model: int, target_squad: int, melee: bool) -> int:
	if melee or not state.get("squads", {}).has(target_squad):
		return 0
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner):
		return 0
	var bonus := 0
	if has_detachment(state, owner, "bastions-of-tyranny") and _squad_has_slug(state, squad, "knight-tyrant") and bool(state.squads[target_squad].get("battle_shocked", false)):
		bonus += 1
	if target_suppressed(state, target_squad):
		bonus -= 1
	return clampi(bonus, -1, 1)

static func hit_reroll(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool, _weapon_keywords: Dictionary = {}) -> String:
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner):
		return "none"
	if _buff_active(state, squad, "hungry-for-combat"):
		return "ones"
	if _buff_active(state, squad, "merciless-fusillade"):
		return "ones"
	return "none"

static func wound_reroll(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool) -> String:
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner) or not state.get("squads", {}).has(target_squad):
		return "none"
	if _squad_has_enhancement(state, squad, "final-howl"):
		return "ones"
	if not melee and _squad_has_enhancement(state, squad, "panoply-of-the-cursed-knight"):
		return "none"
	if _buff_active(state, squad, "merciless-fusillade"):
		return "ones"
	return "none"

static func attacker_wound_modifier(state: Dictionary, squad: int, _model: int, target_squad: int, melee: bool) -> int:
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner):
		return 0
	if melee and _squad_has_enhancement(state, squad, "knight-diabolus") and malefic_ability(state, squad) == "diabolic-power":
		return 0
	return 0

static func defender_hit_modifier(state: Dictionary, target_squad: int, melee: bool) -> int:
	if not state.get("squads", {}).has(target_squad):
		return 0
	if target_suppressed(state, target_squad):
		return -1
	if _buff_active(state, target_squad, "storm-of-darkness") and melee:
		return -1
	return 0

static func defender_ap_adjustment(state: Dictionary, target_squad: int, ap: int) -> int:
	if _buff_active(state, target_squad, "hellforged-construction") or _buff_active(state, target_squad, "beasthide-manifestation"):
		return ap + 1
	if _buff_active(state, target_squad, "stalking-focus"):
		return ap + 1
	return ap

static func move_bonus(state: Dictionary, squad: int) -> float:
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner):
		return 0.0
	var bonus := 0.0
	if has_detachment(state, owner, "infernal-lance") and malefic_ability(state, squad) == "unholy-hunger":
		bonus += 3.0
	if has_detachment(state, owner, "iconoclast-fiefdom") and _squad_has_keyword(state, squad, "DAMNED"):
		for model: Dictionary in state.get("units", {}).values():
			if int(model.get("owner", -1)) == owner and int(model.get("wounds", 0)) > 0 and _squad_has_enhancement(state, int(model.get("squad", -1)), "cruel-lashmaster") and Geometry.distance_to_target(state, model, squad) <= 6.0 + Terrain.EPSILON:
				bonus += 2.0
				break
	return bonus

static func charge_modifier(state: Dictionary, squad: int) -> int:
	if target_aflame(state, squad):
		return -2
	return 0

static func move_penalty(state: Dictionary, squad: int) -> float:
	return -2.0 if target_aflame(state, squad) else 0.0

static func shoot_after_fallback(state: Dictionary, squad: int) -> bool:
	return _buff_active(state, squad, "cunning-hunter") or _buff_active(state, squad, "contemptuous-volleys") or _buff_active(state, squad, "pitiless-focus")

static func charge_after_fallback(state: Dictionary, squad: int) -> bool:
	return _buff_active(state, squad, "cunning-hunter") or _buff_active(state, squad, "contemptuous-volleys")

static func charge_after_advance(state: Dictionary, squad: int) -> bool:
	return false

static func can_reroll_advance(state: Dictionary, squad: int) -> bool:
	return _squad_has_enhancement(state, squad, "hunters-helm")

static func can_reroll_charge(state: Dictionary, squad: int) -> bool:
	return _squad_has_enhancement(state, squad, "hunters-helm")

static func invulnerable_save_override(state: Dictionary, unit: Dictionary, melee: bool) -> int:
	var squad := int(unit.get("squad", -1))
	var best := 0
	if _buff_active(state, squad, "diabolic-bulwark") and not melee:
		best = 4
	if has_detachment(state, _squad_owner(state, squad), "infernal-lance") and malefic_ability(state, squad) == "unnatural-fortitude":
		best = 5 if best == 0 else mini(best, 5)
	return best

static func feels_no_pain_for_unit(state: Dictionary, unit: Dictionary) -> Array:
	var squad := int(unit.get("squad", -1))
	var result: Array = []
	if has_detachment(state, _squad_owner(state, squad), "infernal-lance") and malefic_ability(state, squad) == "unnatural-fortitude":
		result.append({"target": 6, "against": "any"})
	if _buff_active(state, squad, "feral-arrogance") or _buff_active(state, squad, "rune-cursed-stronghold"):
		result.append({"target": 5, "against": "mortal"})
	if _buff_active(state, squad, "insensate-bloodthirst"):
		result.append({"target": 5, "against": "any"})
	return result

static func applies_weapon_bonus(state: Dictionary, squad: int, target_squad: int, melee: bool, profile: Dictionary) -> void:
	var owner := _squad_owner(state, squad)
	if not player_enabled(state, owner):
		return
	if not profile.has("keywords") or not profile["keywords"] is Dictionary:
		profile["keywords"] = {}
	var keywords: Dictionary = profile["keywords"]
	if not melee:
		if has_detachment(state, owner, "iconoclast-fiefdom") and _squad_has_keyword(state, squad, "DAMNED") and is_marked(state, target_squad):
			keywords["lethal-hits"] = true
		if has_detachment(state, owner, "houndpack-lance") and _squad_has_keyword(state, squad, "WAR DOG"):
			var marked := marked_prey_for(state, owner)
			if marked == target_squad:
				keywords["sustained-hits"] = maxi(1, int(keywords.get("sustained-hits", 0)))
		if _buff_active(state, squad, "merciless-fusillade"):
			keywords["sustained-hits"] = maxi(1, int(keywords.get("sustained-hits", 0)))
		if _squad_has_enhancement(state, squad, "octagram-of-conjuration") and _squad_has_keyword(state, squad, "WAR DOG"):
			pass
		if _squad_has_enhancement(state, squad, "soul-spoor-auspicator"):
			pass
		if _buff_active(state, squad, "warp-vision"):
			keywords["ignores-cover"] = true
	else:
		if _squad_has_enhancement(state, squad, "knight-diabolus") and malefic_ability(state, squad) == "diabolic-power":
			keywords["lance"] = true
	if _squad_has_enhancement(state, squad, "panoply-of-the-cursed-knight"):
		pass
	if _squad_has_enhancement(state, squad, "final-howl"):
		keywords["reroll-wound-ones"] = true

static func apply_weapon_bonuses(state: Dictionary, squad: int, _model: int, target_squad: int, melee: bool, profile: Dictionary) -> void:
	applies_weapon_bonus(state, squad, target_squad, melee, profile)

static func ignores_cover(state: Dictionary, squad: int, _target_squad: int, melee: bool) -> bool:
	if melee:
		return false
	return _buff_active(state, squad, "warp-vision") or _squad_has_enhancement(state, squad, "snarling-rivalry")

static func oc_bonus(state: Dictionary, model_id: int) -> int:
	if not state.get("units", {}).has(model_id):
		return 0
	return 0

static func stratagem_cp_discount(state: Dictionary, player: int, squad: int, stratagem_id: String = "") -> int:
	if not player_enabled(state, player):
		return 0
	if not has_detachment(state, player, "iconoclast-fiefdom") or stratagem_id != "heroic-intervention":
		return 0
	if not _squad_has_keyword(state, squad, "DAMNED"):
		return 0
	for model: Dictionary in state.get("units", {}).values():
		if int(model.get("owner", -1)) == player and int(model.get("wounds", 0)) > 0 and _squad_has_enhancement(state, int(model.get("squad", -1)), "iconoclast-idol"):
			if Geometry.distance_to_target(state, model, squad) <= 6.0 + Terrain.EPSILON:
				return 1
	return 0

static func start_command(state: Dictionary) -> void:
	for owner_var: Variant in state.get("chaos_knights", {}).get("secondary", {}).get("owners", []):
		var owner := int(owner_var)
		if not has_detachment(state, owner, "houndpack-lance"):
			continue
		var marked := marked_prey_for(state, owner)
		if marked >= 0:
			var secondary := _ensure_state(state)
			secondary.marked_prey.erase(owner)

static func end_command(state: Dictionary) -> void:
	if not enabled(state):
		return
	var secondary: Dictionary = state.chaos_knights.secondary
	var turn_num := int(state.get("turn", 1))
	for squad_key: Variant in secondary.buffs.keys():
		var buffs: Dictionary = secondary.buffs[squad_key]
		for buff_id: Variant in buffs.keys():
			var rec: Dictionary = buffs[buff_id]
			if str(rec.get("scope", "phase")) == "phase":
				buffs.erase(buff_id)
	for key: Variant in secondary.suppressed.keys():
		if int(state.get("turn", 1)) >= int(secondary.suppressed[key].get("expires_turn", 999)):
			secondary.suppressed.erase(key)
	for key: Variant in secondary.aflame.keys():
		if turn_num >= int(secondary.aflame[key].get("expires_turn", 999)):
			secondary.aflame.erase(key)

static func end_turn(state: Dictionary) -> void:
	end_command(state)

# ---------------------------------------------------------------------------
# Stratagems
# ---------------------------------------------------------------------------

static func _phase_matches(required: String, phase: String) -> bool:
	if required == "any":
		return true
	if required == "shooting_or_fight":
		return phase in ["shooting", "fight"]
	return required == phase

static func can_use_stratagem(state: Dictionary, player: int, squad: int, stratagem_id: String) -> String:
	if not STRATAGEMS.has(stratagem_id):
		return "Unsupported Chaos Knights stratagem: " + stratagem_id
	var rec: Dictionary = STRATAGEMS[stratagem_id]
	if not player_enabled(state, player) or not has_detachment(state, player, str(rec.get("detachment", ""))):
		return "This stratagem belongs to another detachment."
	if not _phase_matches(str(rec.get("phase", "any")), _phase_key(state)):
		return "This stratagem is used in the %s phase." % str(rec.get("phase", "any"))
	if not state.get("squads", {}).has(squad):
		return "A friendly unit is required."
	return ""

static func activate_stratagem(state: Dictionary, player: int, stratagem_id: String, squad: int, params: Dictionary = {}) -> Dictionary:
	var err := can_use_stratagem(state, player, squad, stratagem_id)
	if not err.is_empty():
		return {"error": err}
	var rec: Dictionary = STRATAGEMS[stratagem_id]
	var cost := int(rec.get("cost", 1))
	if not state.has("cp") or not state.cp is Dictionary:
		state.cp = {1: 0, 2: 0}
	if int(state.cp.get(player, 0)) < cost:
		return {"error": "Insufficient CP for " + str(rec.get("name", stratagem_id)) + "."}
	state.cp[player] = int(state.cp.get(player, 0)) - cost
	var transformed := {"error": "", "stratagem_id": stratagem_id}
	match stratagem_id:
		"avenge-the-masters":
			var target := int(params.get("target_squad", -1))
			var mark := mark_enemy(state, player, target)
			if not str(mark.get("error", "")).is_empty():
				state.cp[player] = int(state.cp.get(player, 0)) + cost
				return mark
			transformed["marked"] = target
		"dark-sacrifice":
			if not _squad_has_keyword(state, squad, "DAMNED") or _squad_has_keyword(state, squad, "ACCURSED CULTISTS"):
				state.cp[player] = int(state.cp.get(player, 0)) + cost
				return {"error": "Dark Sacrifice requires a DAMNED unit (excluding Accursed Cultists)."}
			var heal := int(params.get("heal", 4))
			transformed["mortal_wounds"] = heal
			transformed["healed"] = heal
		"coursing-thralls":
			if not _squad_has_keyword(state, squad, "DAMNED"):
				state.cp[player] = int(state.cp.get(player, 0)) + cost
				return {"error": "Coursing Thralls requires a DAMNED unit."}
			transformed["detection_bonus"] = 6
		"profane-symbiosis":
			var surge := make_malefic_surge(state, player, squad, int(params.get("leadership_roll", 7)), str(params.get("ability", "")))
			if not str(surge.get("error", "")).is_empty():
				state.cp[player] = int(state.cp.get(player, 0)) + cost
				return surge
			transformed["empowered"] = true
		"hellforged-construction":
			_set_buff(state, squad, "hellforged-construction", "phase")
		"beasthide-manifestation":
			_set_buff(state, squad, "beasthide-manifestation", "phase")
		"diabolic-bulwark":
			_set_buff(state, squad, "diabolic-bulwark", "phase")
		"warp-vision":
			_set_buff(state, squad, "warp-vision", "phase")
		"feral-arrogance":
			_set_buff(state, squad, "feral-arrogance", "phase")
		"rune-cursed-stronghold":
			_set_buff(state, squad, "rune-cursed-stronghold", "phase")
		"merciless-fusillade":
			_set_buff(state, squad, "merciless-fusillade", "phase")
		"hungry-for-combat":
			_set_buff(state, squad, "hungry-for-combat", "phase")
		"insensate-bloodthirst":
			_set_buff(state, squad, "insensate-bloodthirst", "phase")
		"pitiless-focus":
			_set_buff(state, squad, "pitiless-focus", "turn")
		"cunning-hunter":
			_set_buff(state, squad, "cunning-hunter", "turn")
		"contemptuous-volleys":
			_set_buff(state, squad, "contemptuous-volleys", "turn")
		"intimidating-reminder":
			var target := int(params.get("target_squad", -1))
			if state.get("squads", {}).has(target):
				var secondary := _ensure_state(state)
				secondary.suppressed[target] = {"owner": player, "expires_turn": int(state.get("turn", 1)) + 2}
				transformed["suppressed"] = target
		"unleash-balefire":
			var target := int(params.get("target_squad", -1))
			if state.get("squads", {}).has(target):
				var secondary := _ensure_state(state)
				secondary.aflame[target] = {"owner": player, "expires_turn": int(state.get("turn", 1)) + 2}
				transformed["aflame"] = target
		"goaded-beast":
			transformed["surge_inches"] = int(params.get("surge_inches", 0))
		"animalistic-rage":
			transformed["can_attack_on_death"] = true
		"harrying-hounds":
			transformed["normal_move_inches"] = 6
		"encircling-pack":
			transformed["strategic_reserves"] = true
		"flush-the-quarry":
			_set_buff(state, squad, "flush-the-quarry", "phase")
		"vox-howl":
			transformed["battle_shock"] = true
		"corrupting-taint":
			transformed["objective_sticky"] = true
		"pterrorshades":
			transformed["mortal_rounds"] = 6
		"conquerors-without-mercy":
			transformed["battle_shock"] = true
		"disdain-for-the-weak":
			_set_buff(state, squad, "disdain-for-the-weak", "phase")
		"a-long-leash":
			transformed["aura_linked"] = true
		"imperious-advance":
			transformed["move_through_models"] = true
		"storm-of-darkness":
			_set_buff(state, squad, "storm-of-darkness", "phase")
		"claimed-for-the-dark-gods":
			transformed["objective_sticky"] = true
		"spiteful-demise":
			transformed["deadly_demise"] = 4
		"runes-of-disdain":
			transformed["damage_reduction"] = 1
		"titanic-duel":
			transformed["target_keywords"] = ["MONSTER", "VEHICLE"]
		"trophy-hunter":
			transformed["consolidate_bonus"] = 3
		"crushed-like-vermin":
			transformed["mortal_rounds"] = 6
		"stalking-focus":
			_set_buff(state, squad, "stalking-focus", "phase")
		"leash-of-the-masters":
			transformed["action_allowed"] = true
		"pterrorshade-rookery":
			transformed["detection_bonus"] = 6
	return transformed

static func declines_cover(state: Dictionary, squad: int, target_squad: int, melee: bool) -> bool:
	return ignores_cover(state, squad, target_squad, melee)
