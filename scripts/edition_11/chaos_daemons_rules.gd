extends RefCounted
## Chaos Daemons (000000025) faction rules: The Shadow of Chaos (000008433),
## Daemonic Pact (000008434), Daemonic Incursion (000000779: Warp Rifts 000008436),
## Enhancements, and Stratagems.

const Capabilities = preload("res://scripts/edition_11/capabilities.gd")
const EffectDescriptorEngine = preload("res://scripts/edition_11/effect_descriptor_engine.gd")
const Objectives = preload("res://scripts/edition_11/objectives.gd")
const RandomStat = preload("res://scripts/edition_11/random_characteristic.gd")
const DatasheetAbilities = preload("res://scripts/edition_11/chaos_daemons_unit_abilities.gd")
const DetachmentStateScript = preload("res://scripts/edition_11/detachment_state.gd")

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
		"supported": true,
	},
	"scintillating-legion": {
		"id": "scintillating-legion",
		"source_id": "000000998",
		"name": "Scintillating Legion",
		"dp": 2,
		"force_dispositions": ["priority-assets"],
		"ability_id": "000009809",
		"ability_name": "Fates in Flux",
		"supported": true,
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
		"supported": true,
	},
	"shadow-legion": {
		"id": "shadow-legion",
		"source_id": "000001027",
		"name": "Shadow Legion",
		"dp": 2,
		"force_dispositions": ["purge-the-foe"],
		"ability_id": "000009978",
		"ability_name": "First Prince of Chaos",
		"supported": true,
	},
	"cavalcade-of-chaos": {
		"id": "cavalcade-of-chaos",
		"source_id": "000001175",
		"name": "Cavalcade of Chaos",
		"dp": 1,
		"force_dispositions": ["disruption"],
		"ability_id": "000011019",
		"ability_name": "Unholy Avalanche",
		"supported": true,
	},
	"lords-of-the-warp": {
		"id": "lords-of-the-warp",
		"source_id": "000001176",
		"name": "Lords of the Warp",
		"dp": 1,
		"force_dispositions": ["take-and-hold"],
		"ability_id": "000011023",
		"ability_name": "Loci of Power",
		"supported": true,
	},
	"warptide": {
		"id": "warptide",
		"source_id": "000001177",
		"name": "Warptide",
		"dp": 1,
		"force_dispositions": ["reconnaissance"],
		"ability_id": "000011027",
		"ability_name": "Shudderblink",
		"supported": true,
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
	"false-majesty": {"id": "000009806002", "name": "False Majesty (Aura)", "cost": 30, "detachment": "legion-of-excess", "god": "SLAANESH"},
	"dreaming-crown": {"id": "000009806003", "name": "Dreaming Crown (Aura)", "cost": 30, "detachment": "legion-of-excess", "god": "SLAANESH"},
	"avatar-of-perfection": {"id": "000009806004", "name": "Avatar of Perfection", "cost": 15, "detachment": "legion-of-excess", "god": "SLAANESH", "requires_monster": true},
	"soul-glutton": {"id": "000009806005", "name": "Soul Glutton", "cost": 10, "detachment": "legion-of-excess", "god": "SLAANESH", "requires_monster": true},
	"inescapable-eye": {"id": "000009810002", "name": "Inescapable Eye", "cost": 15, "detachment": "scintillating-legion", "god": "TZEENTCH"},
	"infernal-puppeteer": {"id": "000009810003", "name": "Infernal Puppeteer", "cost": 20, "detachment": "scintillating-legion", "god": "TZEENTCH", "requires_monster": true},
	"neverblade": {"id": "000009810004", "name": "Neverblade", "cost": 25, "detachment": "scintillating-legion", "god": "TZEENTCH", "requires_monster": true},
	"improbable-shield": {"id": "000009810005", "name": "Improbable Shield (Aura)", "cost": 30, "detachment": "scintillating-legion", "god": "TZEENTCH"},
	"cankerblight": {"id": "000009819002", "name": "Cankerblight", "cost": 15, "detachment": "plague-legion", "god": "NURGLE"},
	"maggot-maws": {"id": "000009819003", "name": "Maggot Maws", "cost": 15, "detachment": "plague-legion", "god": "NURGLE"},
	"droning-shroud": {"id": "000009819004", "name": "Droning Shroud (Aura)", "cost": 35, "detachment": "plague-legion", "god": "NURGLE", "requires_monster": true},
	"font-of-spores": {"id": "000009819005", "name": "Font of Spores (Aura)", "cost": 20, "detachment": "plague-legion", "god": "NURGLE", "requires_monster": true},
	"leaping-shadows": {"id": "000009980002", "name": "Leaping Shadows", "cost": 25, "detachment": "shadow-legion"},
	"mantle-of-gloom": {"id": "000009980003", "name": "Mantle of Gloom (Aura)", "cost": 20, "detachment": "shadow-legion"},
	"fade-to-darkness": {"id": "000009980004", "name": "Fade to Darkness", "cost": 30, "detachment": "shadow-legion"},
	"malice-made-manifest": {"id": "000009980005", "name": "Malice Made Manifest", "cost": 25, "detachment": "shadow-legion"},
	"apocalyptic-steeds": {"id": "000011020002", "name": "Apocalyptic Steeds", "cost": 10, "detachment": "cavalcade-of-chaos", "target": "mounted"},
	"soul-shattering-charge": {"id": "000011020003", "name": "Soul-Shattering Charge", "cost": 10, "detachment": "cavalcade-of-chaos", "target": "mounted"},
	"swollen-with-power": {"id": "000011024002", "name": "Swollen with Power", "cost": 10, "detachment": "lords-of-the-warp", "target": "character"},
	"bane-forged-weapons": {"id": "000011028002", "name": "Bane-Forged Weapons", "cost": 15, "detachment": "warptide", "target": "battleline"},
	"soul-hungry-slaughterers": {"id": "000011028003", "name": "Soul-Hungry Slaughterers", "cost": 10, "detachment": "warptide", "target": "battleline"},
}

const ENHANCEMENT_ELIGIBLE_SLUGS: Array[String] = []

const SUPPORTED_DETACHMENT_CAPABILITIES: Array[String] = [
	"daemonic-incursion", "blood-legion", "legion-of-excess", "scintillating-legion",
	"plague-legion", "shadow-legion", "cavalcade-of-chaos", "lords-of-the-warp", "warptide",
]

## Datasheet unit abilities implemented by chaos_daemons_unit_abilities.gd.
## The module owns the complete list; this keeps one source of truth for admission.
const DATASHEET_CAPABILITIES: Array[String] = DatasheetAbilities.DATASHEET_CAPABILITIES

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
	"archagonists": {"id": "000009807003", "name": "Archagonists", "cost": 2, "turn": "either", "phase": ["fight"], "detachment": "legion-of-excess"},
	"overwhelming-excess": {"id": "000009807007", "name": "Overwhelming Excess", "cost": 1, "turn": "opponent", "phase": ["shooting", "fight"], "detachment": "legion-of-excess"},
	"cavalcade-of-blades": {"id": "000009807006", "name": "Cavalcade of Blades", "cost": 1, "turn": "own", "phase": ["charge"], "detachment": "legion-of-excess"},
	"rapturous-agony": {"id": "000009807002", "name": "Rapturous Agony", "cost": 1, "turn": "either", "phase": ["any"], "detachment": "legion-of-excess"},
	"phantasmal-longing": {"id": "000009807005", "name": "Phantasmal Longing", "cost": 1, "turn": "own", "phase": ["movement", "charge"], "detachment": "legion-of-excess"},
	"sensory-excruciation": {"id": "000009807004", "name": "Sensory Excruciation", "cost": 1, "turn": "own", "phase": ["command"], "detachment": "legion-of-excess"},
	"pyrogenesis": {"id": "000009811003", "name": "Pyrogenesis", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "scintillating-legion"},
	"fateborne-nightmares": {"id": "000009811005", "name": "Fateborne Nightmares", "cost": 1, "turn": "own", "phase": ["movement", "charge"], "detachment": "scintillating-legion"},
	"impossible-eclipse": {"id": "000009811002", "name": "Impossible Eclipse", "cost": 1, "turn": "either", "phase": ["any"], "detachment": "scintillating-legion"},
	"flickering-reality": {"id": "000009811004", "name": "Flickering Reality", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "scintillating-legion"},
	"ficklefire": {"id": "000009811006", "name": "Ficklefire", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "scintillating-legion"},
	"delirium-unmade": {"id": "000009811007", "name": "Delirium Unmade", "cost": 1, "turn": "opponent", "phase": ["fight"], "detachment": "scintillating-legion"},
	"seeping-virulence": {"id": "000009820002", "name": "Seeping Virulence", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "plague-legion"},
	"fever-visions": {"id": "000009820003", "name": "Fever Visions", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "plague-legion"},
	"murkshadows": {"id": "000009820006", "name": "Murkshadows", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "plague-legion"},
	"plague-of-woes": {"id": "000009820007", "name": "Plague of Woes", "cost": 1, "turn": "opponent", "phase": ["command"], "detachment": "plague-legion"},
	"rot-and-renewal": {"id": "000009820005", "name": "Rot and Renewal", "cost": 1, "turn": "own", "phase": ["movement", "charge"], "detachment": "plague-legion"},
	"foetid-resurgence": {"id": "000009820004", "name": "Foetid Resurgence", "cost": 2, "turn": "own", "phase": ["command"], "detachment": "plague-legion"},
	"encroaching-darkness": {"id": "000009979005", "name": "Encroaching Darkness", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "shadow-legion"},
	"death-denied": {"id": "000009979004", "name": "Death Denied", "cost": 1, "turn": "own", "phase": ["command"], "detachment": "shadow-legion"},
	"shade-path": {"id": "000009979006", "name": "Shade Path", "cost": 2, "turn": "opponent", "phase": ["charge"], "detachment": "shadow-legion"},
	"spiteful-demise": {"id": "000009979002", "name": "Spiteful Demise", "cost": 1, "turn": "either", "phase": ["any"], "detachment": "shadow-legion"},
	"channelled-wrath": {"id": "000009979003", "name": "Channelled Wrath", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "shadow-legion"},
	"binding-shadow": {"id": "000009979007", "name": "Binding Shadow", "cost": 1, "turn": "opponent", "phase": ["fight"], "detachment": "shadow-legion"},
	"inescapable-manifestations": {"id": "000011021004", "name": "Inescapable Manifestations", "cost": 1, "turn": "opponent", "phase": ["movement"], "detachment": "cavalcade-of-chaos"},
	"warp-riders": {"id": "000011021003", "name": "Warp-Riders", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "cavalcade-of-chaos"},
	"from-beyond-the-veil": {"id": "000011021002", "name": "From Beyond the Veil", "cost": 2, "turn": "either", "phase": ["movement"], "detachment": "cavalcade-of-chaos"},
	"carnival-of-excess": {"id": "000011025002", "name": "Carnival of Excess", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "lords-of-the-warp"},
	"call-to-murder": {"id": "000011025003", "name": "Call to Murder", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "lords-of-the-warp"},
	"skirling-magicks": {"id": "000011025005", "name": "Skirling Magicks", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "lords-of-the-warp"},
	"bilious-blessing": {"id": "000011025004", "name": "Bilious Blessing", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "lords-of-the-warp"},
	"incorporeal-entities": {"id": "000011029004", "name": "Incorporeal Entities", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": "warptide"},
	"daemonic-infestation": {"id": "000011029002", "name": "Daemonic Infestation", "cost": 1, "turn": "own", "phase": ["command"], "detachment": "warptide"},
	"soulseeing": {"id": "000011029003", "name": "Soulseeing", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "warptide"},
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
	if "LEGIONES DAEMONICA" not in upper_kw or "EPIC HERO" in upper_kw:
		return false
	var target := str(ENHANCEMENTS[enhancement_id].get("target", ""))
	if target == "mounted":
		return "MOUNTED" in upper_kw
	if target == "battleline":
		return "BATTLELINE" in upper_kw
	if target == "character":
		return "CHARACTER" in upper_kw and "MONSTER" not in upper_kw
	if "CHARACTER" not in upper_kw:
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
	state["chaos_daemons"] = {
		"enabled": true,
		"detachments": det_map,
		"corrupted_objectives": {},
		"blood_tainted_objectives": {},
		"active_stratagems": {},
		"flux_tokens": {1: 3, 2: 3},
		"seductive_gambit": {},
		"miasma_targets": {},
		"shudderblink": {},
		"used_once": {},
	}
	DatasheetAbilities.ensure_state(state)
	Capabilities.admit(state, "the-shadow-of-chaos", ID)
	Capabilities.admit(state, "daemonic-incursion", ID)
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
		if _squad_is_daemon(state, sq):
			Capabilities.admit_squad(state, sq, "the-shadow-of-chaos")
			for capability: String in DATASHEET_CAPABILITIES:
				Capabilities.admit_squad(state, sq, capability)

static func enabled(state: Dictionary) -> bool:
	return state.get("chaos_daemons", {}).get("enabled", false)

static func detachment_for(state: Dictionary, owner: int) -> String:
	return str(state.get("chaos_daemons", {}).get("detachments", {}).get(owner, DETACHMENT_ID))

static func detachments_for(state: Dictionary, owner: int) -> Array[String]:
	if not enabled(state):
		return []
	return DetachmentStateScript.owner_detachments(state, owner, detachment_for(state, owner))

static func has_detachment(state: Dictionary, owner: int, detachment_id: String) -> bool:
	if not enabled(state):
		return false
	return DetachmentStateScript.has_detachment(state, owner, detachment_id, detachment_for(state, owner))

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
	if DatasheetAbilities.grants_shadow_of_chaos(state, squad):
		return true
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

static func start_battle_round(state: Dictionary) -> void:
	if not enabled(state):
		return
	DatasheetAbilities.start_battle_round(state)

static func end_turn(state: Dictionary) -> void:
	if not enabled(state):
		return
	DatasheetAbilities.end_turn(state)
	var active := int(state.get("active", -1))
	var active_strats: Dictionary = state.chaos_daemons.get("active_stratagems", {})
	for sq_key: Variant in active_strats.keys():
		var sq := int(sq_key)
		if int(active_strats[sq_key].get("turn", -1)) == int(state.get("turn", -2)) and _squad_owner(state, sq) == active:
			active_strats.erase(sq_key)

static func feels_no_pain_for_unit(state: Dictionary, unit: Dictionary) -> Array:
	var result: Array = []
	if enabled(state) and _unit_is_daemon(unit) and str(unit.get("enhancement_id", "")) == "the-endless-gift":
		result.append({"target": 5, "against": "any"})
	if enabled(state):
		for entry: Variant in DatasheetAbilities.feels_no_pain_for_unit(state, unit):
			if entry not in result:
				result.append(entry)
	return result

static func melee_attack_bonus(state: Dictionary, model_id: int, weapon: Variant) -> int:
	if not enabled(state):
		return 0
	var model: Dictionary = state.get("units", {}).get(model_id, {})
	var bonus := 0
	if str(model.get("enhancement_id", "")) == "argath-the-king-of-blades":
		bonus += 2 if position_in_shadow_of_chaos(state, int(model.get("owner", -1)), model.position) else 1
	return bonus + DatasheetAbilities.melee_attack_bonus(state, model_id, weapon)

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
	# Warptide: Shudderblink grants Assault after an Advance.
	if not melee and shudderblink_active(state, squad):
		var kws: Dictionary = profile.get("keywords", {})
		kws["assault"] = true
		profile["keywords"] = kws
	# Warptide: Bane-Forged Weapons.
	if _squad_has_enhancement(state, squad, "bane-forged-weapons"):
		profile["strength"] = int(profile.get("strength", 0)) + 1
	# Scintillating Legion: Neverblade.
	if melee and _squad_has_enhancement(state, squad, "neverblade"):
		profile["strength"] = int(profile.get("strength", 0)) + 2
		profile["ap"] = int(profile.get("ap", 0)) - 1
		if profile.get("attacks") is int:
			profile["attacks"] = int(profile.get("attacks", 1)) + 1
	DatasheetAbilities.apply_weapon_bonuses(state, squad, model_id, target_squad, melee, profile)

static func wound_reroll(state: Dictionary, squad: int, model_id: int, target_squad: int, melee: bool) -> String:
	if not enabled(state) or not _squad_is_daemon(state, squad):
		return "none"
	var mode := "none"
	if state.chaos_daemons.get("active_stratagems", {}).get(squad, {}).has("draught-of-terror"):
		if bool(state.get("squads", {}).get(target_squad, {}).get("battle_shocked", false)):
			mode = "all"
	if seductive_gambit_active(state, squad):
		mode = "ones"
	return _combine_wound_reroll(mode, DatasheetAbilities.wound_reroll(state, squad, model_id, target_squad, melee))

static func _combine_wound_reroll(current: String, incoming: String) -> String:
	if current in ["all", "failed"] or incoming in ["all", "failed"]:
		return "all" if current == "all" or incoming == "all" else "failed"
	if current == "ones" or incoming == "ones":
		return "ones"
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
	var modifier := DatasheetAbilities.charge_modifier(state, squad)
	for u: Dictionary in _squad_units(state, squad, true):
		if str(u.get("enhancement_id", "")) == "brazenmaw":
			modifier += 2
			break
	return modifier

static func charge_after_advance(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	var strats: Dictionary = state.chaos_daemons.get("active_stratagems", {}).get(squad, {})
	return strats.has("warp-surge") or strats.has("blood-begets-skulls") or DatasheetAbilities.charge_after_advance(state, squad)

static func hit_bonus(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool) -> int:
	return DatasheetAbilities.hit_bonus(state, squad, model, target_squad, melee)

static func defender_hit_modifier(state: Dictionary, target_squad: int, melee: bool) -> int:
	var modifier := DatasheetAbilities.defender_hit_modifier(state, target_squad, melee)
	if melee and shadow_legion_ability_applies(state, target_squad, "penumbral-puppetry"):
		modifier -= 1
	return modifier

static func defender_wound_modifier(state: Dictionary, target_squad: int, strength: int, toughness: int, _melee: bool) -> int:
	var modifier := 0
	if strength > toughness and shadow_legion_ability_applies(state, target_squad, "gloam-rot"):
		modifier -= 1
	return modifier

static func hit_reroll(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool, weapon_keywords: Dictionary = {}) -> String:
	var mode := DatasheetAbilities.hit_reroll(state, squad, model, target_squad, melee, weapon_keywords)
	if seductive_gambit_active(state, squad):
		mode = "all"
	return mode

static func attacker_wound_modifier(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool) -> int:
	return DatasheetAbilities.attacker_wound_modifier(state, squad, model, target_squad, melee)

static func invulnerable_save_override(state: Dictionary, unit: Dictionary, melee: bool) -> int:
	return DatasheetAbilities.invulnerable_save_override(state, unit, melee)

static func unit_has_stealth(state: Dictionary, squad: int) -> bool:
	return DatasheetAbilities.unit_has_stealth(state, squad) or shadow_legion_ability_applies(state, squad, "penumbral-puppetry")

static func leadership_override(state: Dictionary, squad: int, base_ld: int) -> int:
	var result := DatasheetAbilities.leadership_override(state, squad, base_ld)
	if loci_of_power_applies(state, squad):
		result = maxi(1, result - 1)
	return result

static func oc_bonus(state: Dictionary, model_id: int) -> int:
	var bonus := DatasheetAbilities.oc_bonus(state, model_id)
	if enabled(state) and state.get("units", {}).has(model_id):
		var squad := int(state.units[model_id].get("squad", -1))
		if EffectDescriptorEngine.is_authoritative("loci-oc"):
			bonus += EffectDescriptorEngine.passive_total_for_state("oc_bonus", state, squad, model_id)
		elif loci_of_power_applies(state, squad):
			bonus += 1
	return bonus

static func advance_bonus(state: Dictionary, squad: int) -> int:
	return DatasheetAbilities.advance_bonus(state, squad)

static func can_reroll_advance(state: Dictionary, squad: int) -> bool:
	return DatasheetAbilities.can_reroll_advance(state, squad)

static func can_reroll_charge(state: Dictionary, squad: int) -> bool:
	return DatasheetAbilities.can_reroll_charge(state, squad)

static func charge_after_fallback(state: Dictionary, squad: int) -> bool:
	if enabled(state) and has_detachment(state, _squad_owner(state, squad), "legion-of-excess") and _squad_has_keyword(state, squad, "SLAANESH"):
		return true
	if unholy_avalanche_applies(state, squad):
		return true
	return DatasheetAbilities.charge_after_fallback(state, squad)

static func shoot_after_fallback(state: Dictionary, squad: int) -> bool:
	if unholy_avalanche_applies(state, squad):
		return true
	return DatasheetAbilities.shoot_after_fallback(state, squad)

static func move_bonus(state: Dictionary, squad: int) -> float:
	return DatasheetAbilities.move_bonus(state, squad)

static func move_penalty(state: Dictionary, squad: int) -> float:
	return DatasheetAbilities.move_penalty(state, squad)

static func target_blocked(state: Dictionary, squad: int, target_squad: int, melee: bool, phase: String) -> bool:
	return DatasheetAbilities.target_blocked(state, squad, target_squad, melee, phase)

static func stratagem_cp_discount(state: Dictionary, player: int, squad: int, stratagem_id: String = "") -> int:
	return DatasheetAbilities.stratagem_cp_discount(state, player, squad, stratagem_id)

static func consume_stratagem_cp_discount(state: Dictionary, player: int, squad: int, stratagem_id: String = "") -> void:
	DatasheetAbilities.consume_stratagem_cp_discount(state, player, squad, stratagem_id)

static func murdercall_eligible_squads(state: Dictionary, enemy_squad: int) -> Array[int]:
	var eligible: Array[int] = []
	if not enabled(state):
		return eligible
	var enemy_owner := _squad_owner(state, enemy_squad)
	var owner := 2 if enemy_owner == 1 else 1
	if not has_detachment(state, owner, "blood-legion"):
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
	if not enabled(state) or not has_detachment(state, owner, "blood-legion") or objective_id.is_empty():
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
	if not has_detachment(state, owner, str(STRATAGEMS[stratagem_id].get("detachment", ""))):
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

# ---------------------------------------------------------------------------
# Secondary detachments (Track B)
# ---------------------------------------------------------------------------

static func _unit_has_keyword(unit: Dictionary, keyword: String) -> bool:
	return keyword.strip_edges().to_upper() in _upper_keywords(unit.get("keywords", []))

static func _squad_has_keyword(state: Dictionary, squad: int, keyword: String) -> bool:
	for unit: Dictionary in _squad_units(state, squad, true):
		if _unit_has_keyword(unit, keyword):
			return true
	return false

static func _squad_has_slug(state: Dictionary, squad: int, slug: String) -> bool:
	for unit: Dictionary in _squad_units(state, squad, true):
		if str(unit.get("definition_id", "")).get_slice(":", 3) == slug:
			return true
	return false

static func _squad_has_enhancement(state: Dictionary, squad: int, enhancement_id: String) -> bool:
	for unit: Dictionary in _squad_units(state, squad, true):
		if str(unit.get("enhancement_id", "")) == enhancement_id:
			return true
	return false

static func _below_starting_strength(state: Dictionary, squad: int) -> bool:
	var living := _squad_units(state, squad, true)
	if living.is_empty():
		return false
	var all_units := _squad_units(state, squad, false)
	var starting := maxi(all_units.size(), int(state.get("squads", {}).get(squad, {}).get("starting_strength", all_units.size())))
	if starting == 1 and living.size() == 1:
		var only: Dictionary = living[0]
		return int(only.get("wounds", 0)) < int(only.get("max_wounds", only.get("wounds", 0)))
	return living.size() < starting

# --- Legion of Excess: Beguiling Aura / Seductive Gambit ----------------

static func activate_seductive_gambit(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not has_detachment(state, _squad_owner(state, squad), "legion-of-excess"):
		return {"error": "Seductive Gambit requires the Legion of Excess detachment."}
	if not _squad_has_keyword(state, squad, "SLAANESH"):
		return {"error": "Seductive Gambit requires a Slaanesh unit."}
	if not bool(state.get("squads", {}).get(squad, {}).get("charged", false)):
		return {"error": "Seductive Gambit is declared after a Charge move."}
	state.chaos_daemons.seductive_gambit[squad] = {"turn": int(state.get("turn", 0))}
	return {"ok": true}

static func seductive_gambit_active(state: Dictionary, squad: int) -> bool:
	var record: Variant = state.get("chaos_daemons", {}).get("seductive_gambit", {}).get(squad, {})
	return record is Dictionary and int(record.get("turn", -1)) == int(state.get("turn", -2))

# --- Scintillating Legion: Fates in Flux --------------------------------

static func flux_tokens(state: Dictionary, owner: int) -> int:
	return int(state.get("chaos_daemons", {}).get("flux_tokens", {}).get(owner, 0))

static func gain_flux(state: Dictionary, owner: int, amount: int = 1) -> int:
	state.chaos_daemons.flux_tokens[owner] = flux_tokens(state, owner) + maxi(0, amount)
	return int(state.chaos_daemons.flux_tokens[owner])

static func spend_flux(state: Dictionary, owner: int) -> bool:
	if not enabled(state) or not has_detachment(state, owner, "scintillating-legion"):
		return false
	if flux_tokens(state, owner) <= 0:
		return false
	state.chaos_daemons.flux_tokens[owner] = flux_tokens(state, owner) - 1
	var opponent := 2 if owner == 1 else 1
	state.chaos_daemons.flux_tokens[opponent] = flux_tokens(state, opponent) + 1
	return true

# --- Plague Legion: Melancholic Miasma ----------------------------------

static func melancholic_miasma_applies(state: Dictionary, owner: int, squad: int) -> bool:
	if not enabled(state) or not has_detachment(state, owner, "plague-legion"):
		return false
	for unit_key: Variant in state.get("units", {}):
		var source: Dictionary = state.units[unit_key]
		if int(source.get("owner", -2)) != owner or int(source.get("wounds", 0)) <= 0:
			continue
		if not (_unit_has_keyword(source, "LEGIONES DAEMONICA") and _unit_has_keyword(source, "NURGLE")):
			continue
		var source_position: Vector2 = source.get("position", Vector2.ZERO)
		for target: Dictionary in _squad_units(state, squad, true):
			var target_position: Vector2 = target.get("position", Vector2.ZERO)
			if source_position.distance_to(target_position) <= 9.001:
				return true
	return false

static func select_miasma_target(state: Dictionary, owner: int, enemy_squad: int) -> Dictionary:
	if not melancholic_miasma_applies(state, owner, enemy_squad):
		return {"error": "That enemy unit is not within the Melancholic Miasma Shadow of Chaos."}
	state.chaos_daemons.miasma_targets[owner] = {"squad": enemy_squad, "battle_round": int(state.get("battle_round", 1))}
	return {"ok": true, "battle_shock_required": true}

# --- Shadow Legion: Thralls / First Prince of Chaos ---------------------

static func shadow_legion_allowed(state: Dictionary, owner: int) -> bool:
	return enabled(state) and has_detachment(state, owner, "shadow-legion")

static func shadow_legion_ally_limit(category: String) -> int:
	return int({"incursion": 500, "strike_force": 1000, "onslaught": 1500}.get(category, 500))

static func shadow_legion_ability_applies(state: Dictionary, squad: int, ability: String) -> bool:
	if not enabled(state) or not has_detachment(state, _squad_owner(state, squad), "shadow-legion"):
		return false
	var god := ""
	if ability == "murderers-cowl":
		god = "KHORNE"
	elif ability == "penumbral-puppetry":
		god = "TZEENTCH"
	elif ability == "gloam-rot":
		god = "NURGLE"
	elif ability == "shadows-caress":
		god = "SLAANESH"
	elif ability == "disciples-of-belakor":
		god = "UNDIVIDED"
	return not god.is_empty() and _squad_has_keyword(state, squad, god)

# --- Cavalcade of Chaos: Unholy Avalanche -------------------------------

static func unholy_avalanche_applies(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not has_detachment(state, _squad_owner(state, squad), "cavalcade-of-chaos"):
		return false
	if not _squad_has_keyword(state, squad, "MOUNTED"):
		return false
	return bool(state.get("squads", {}).get(squad, {}).get("fell_back", false))

# --- Lords of the Warp: Loci of Power -----------------------------------

static func loci_of_power_applies(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not has_detachment(state, _squad_owner(state, squad), "lords-of-the-warp"):
		return false
	return _squad_has_keyword(state, squad, "LEGIONES DAEMONICA") and _squad_has_keyword(state, squad, "CHARACTER") and not _squad_has_keyword(state, squad, "MONSTER")

# --- Warptide: Shudderblink ---------------------------------------------

static func shudderblink_active(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not has_detachment(state, _squad_owner(state, squad), "warptide"):
		return false
	if not _squad_has_keyword(state, squad, "BATTLELINE"):
		return false
	return bool(state.get("squads", {}).get(squad, {}).get("advanced", false))

# --- Enhancement helpers -------------------------------------------------

static func inescapable_eye_gain(state: Dictionary, squad: int) -> int:
	return 1 if enabled(state) and _squad_has_enhancement(state, squad, "inescapable-eye") else 0

static func cankerblight_applies(state: Dictionary, squad: int, enemy_squad: int) -> bool:
	if not enabled(state) or not _squad_has_enhancement(state, squad, "cankerblight"):
		return false
	if _squad_has_keyword(state, enemy_squad, "MONSTER") or _squad_has_keyword(state, enemy_squad, "VEHICLE"):
		return false
	return _below_starting_strength(state, enemy_squad)

static func leaping_shadows_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "leaping-shadows")

static func mantle_of_gloom_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "mantle-of-gloom")

static func fade_to_darkness_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "fade-to-darkness")

static func apocalyptic_steeds_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "apocalyptic-steeds")

static func soul_shattering_charge_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "soul-shattering-charge")

static func swollen_with_power_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "swollen-with-power")

static func soul_hungry_slaughterers_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "soul-hungry-slaughterers")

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

## Generic consuming layer (StratagemEffects) for detachment stratagems
## whose verified local Wahapedia 11e card text maps to a supported primitive.
## Cards with bespoke hooks above remain module-consumed and are not repeated.
const STRATAGEM_EFFECTS := {
	"archagonists": {"wound_modifier": 1},
	"overwhelming-excess": {"hit_modifier_against": -1},
	"pyrogenesis": {"strength_modifier": 2},
	"seeping-virulence": {"crit_threshold": 5},
	"fever-visions": {"hit_modifier": 1},
	"encroaching-darkness": {"keywords": ["ignores-cover"]},
	"channelled-wrath": {"keywords": ["lance"], "melee_only": true},
	"call-to-murder": {"attacks_modifier": 1, "melee_only": true},
	"skirling-magicks": {"keywords": ["lethal-hits"], "ranged_only": true},
	"daemonic-infestation": {"heal": "3"},
	"death-denied": {"heal": "3"},
	"foetid-resurgence": {"return_models": "1"},
}

const STRATAGEM_IMMEDIATES := {
	"denizens-of-the-warp": {"setup_anywhere": true, "setup_exclusion": 6},
	"the-realm-of-chaos": {"redeploy_reserves": true},
	"delirium-unmade": {"redeploy_reserves": true},
	"binding-shadow": {"redeploy_reserves": true},
	"daemonic-infestation": {"heal": "3"},
	"death-denied": {"heal": "3"},
	"foetid-resurgence": {"return_models": "1"},
}
