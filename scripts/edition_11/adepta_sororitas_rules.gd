extends RefCounted
## Adepta Sororitas (000000112) faction rules: Acts of Faith (000008466),
## Hallowed Martyrs (000000791: The Blood of Martyrs 000008468), Enhancements, Stratagems.

const Capabilities = preload("res://scripts/edition_11/capabilities.gd")
const DatasheetAbilities = preload("res://scripts/edition_11/adepta_sororitas_unit_abilities.gd")
const EffectDescriptorEngine = preload("res://scripts/edition_11/effect_descriptor_engine.gd")
const DetachmentStateScript = preload("res://scripts/edition_11/detachment_state.gd")

const ID := "adepta-sororitas-11e-hallowed-martyrs-v1"
const DETACHMENT_ID := "hallowed-martyrs"
const DEFINITION_PREFIX := "40kdc:11e:adepta-sororitas:"
const FACTION_NAME := "Adepta Sororitas"

const ACTS_OF_FAITH_ABILITY_ID := "000008466"

const DETACHMENTS := {
	"hallowed-martyrs": {"id": "hallowed-martyrs", "source_id": "000000791", "name": "Hallowed Martyrs", "dp": 3, "force_dispositions": ["take-and-hold", "priority-assets"], "ability_id": "000008468", "ability_name": "The Blood of Martyrs", "supported": true},
	"penitent-host": {"id": "penitent-host", "source_id": "000000878", "name": "Penitent Host", "dp": 2, "force_dispositions": ["purge-the-foe"], "ability_id": "000009028", "ability_name": "Desperate for Redemption", "supported": true},
	"bringers-of-flame": {"id": "bringers-of-flame", "source_id": "000000879", "name": "Bringers of Flame", "dp": 2, "force_dispositions": ["priority-assets"], "ability_id": "000009032", "ability_name": "Fervent Purgation", "supported": true},
	"army-of-faith": {"id": "army-of-faith", "source_id": "000000880", "name": "Army of Faith", "dp": 2, "force_dispositions": ["take-and-hold"], "ability_id": "000009036", "ability_name": "Sacred Rites", "supported": true},
	"champions-of-faith": {"id": "champions-of-faith", "source_id": "000001003", "name": "Champions of Faith", "dp": 2, "force_dispositions": ["disruption"], "ability_id": "000009830", "ability_name": "Righteous Purpose", "supported": true},
	"chorus-of-condemnation": {"id": "chorus-of-condemnation", "source_id": "000001155", "name": "Chorus of Condemnation", "dp": 1, "force_dispositions": ["reconnaissance"], "ability_id": "000010859", "ability_name": "Angelic Judgement", "supported": true},
	"sacred-champions": {"id": "sacred-champions", "source_id": "000001156", "name": "Sacred Champions", "dp": 1, "force_dispositions": ["take-and-hold"], "ability_id": "000010863", "ability_name": "Holy Quest", "supported": true},
	"sanctified-orators": {"id": "sanctified-orators", "source_id": "000001157", "name": "Sanctified Orators", "dp": 1, "force_dispositions": ["disruption"], "ability_id": "000010867", "ability_name": "Hymns of Battle", "supported": true},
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
	"psalm-of-righteous-judgement": {"id": "000009029002", "name": "Psalm of Righteous Judgement", "cost": 20, "detachment": "penitent-host", "target": "sororitas"},
	"verse-of-holy-piety": {"id": "000009029003", "name": "Verse of Holy Piety", "cost": 15, "detachment": "penitent-host", "target": "penitent"},
	"refrain-of-enduring-faith": {"id": "000009029004", "name": "Refrain of Enduring Faith", "cost": 15, "detachment": "penitent-host", "target": "penitent"},
	"catechism-of-divine-penitence": {"id": "000009029005", "name": "Catechism of Divine Penitence", "cost": 15, "detachment": "penitent-host", "target": "canoness-palatine-priest"},
	"litanies-of-faith": {"id": "000009037002", "name": "Litanies of Faith", "cost": 10, "detachment": "army-of-faith", "target": "canoness-palatine"},
	"blade-of-saint-ellynor": {"id": "000009037003", "name": "Blade of Saint Ellynor", "cost": 15, "detachment": "army-of-faith", "target": "sororitas"},
	"divine-aspect": {"id": "000009037004", "name": "Divine Aspect", "cost": 5, "detachment": "army-of-faith", "target": "sororitas"},
	"triptych-of-the-macharian-crusade": {"id": "000009037005", "name": "Triptych of the Macharian Crusade", "cost": 20, "detachment": "army-of-faith", "target": "sororitas"},
	"triptych-of-judgement": {"id": "000009831002", "name": "Triptych of Judgement", "cost": 15, "detachment": "champions-of-faith", "target": "sororitas"},
	"mark-of-devotion": {"id": "000009831003", "name": "Mark of Devotion", "cost": 30, "detachment": "champions-of-faith", "target": "sororitas"},
	"eyes-of-the-oracle": {"id": "000009831004", "name": "Eyes of the Oracle", "cost": 10, "detachment": "champions-of-faith", "target": "sororitas"},
	"sanctified-amulet": {"id": "000009831005", "name": "Sanctified Amulet", "cost": 25, "detachment": "champions-of-faith", "target": "sororitas"},
	"clarion-of-urgency": {"id": "000010860002", "name": "Clarion of Urgency", "cost": 15, "detachment": "chorus-of-condemnation", "target": "canoness-jump-pack"},
	"symphonic-payload": {"id": "000010860003", "name": "Symphonic Payload", "cost": 10, "detachment": "chorus-of-condemnation", "target": "exorcist"},
	"writ-of-compunction": {"id": "000010864002", "name": "Writ of Compunction", "cost": 20, "detachment": "sacred-champions", "target": "celestian-sacresants"},
	"perfervid-haste": {"id": "000010864003", "name": "Perfervid Haste", "cost": 10, "detachment": "sacred-champions", "target": "sororitas"},
	"hagiomnifex": {"id": "000010868002", "name": "Hagiomnifex", "cost": 25, "detachment": "sanctified-orators", "target": "sororitas-character-non-penitent"},
}

const ENHANCEMENT_ELIGIBLE_SLUGS: Array[String] = []

const SUPPORTED_DETACHMENT_CAPABILITIES: Array[String] = [
	"hallowed-martyrs", "bringers-of-flame", "penitent-host", "army-of-faith",
	"champions-of-faith", "chorus-of-condemnation", "sacred-champions", "sanctified-orators",
]

const VOWS_OF_ATONEMENT: Array[String] = ["path-of-the-penitent", "absolution-in-battle", "death-before-disgrace"]

## Datasheet unit abilities implemented by adepta_sororitas_unit_abilities.gd.
## Every slug below is backed by that module; only slugs present as supported in
## the capability registry are admitted at runtime.
const DATASHEET_CAPABILITIES: Array[String] = [
	"extremis-trigger-word", "endless-suffering", "healing-tears", "lifewards",
	"miraculous-intervention", "sacred-command", "the-emperors-grace", "null-rod",
	"rod-of-office", "one-shot", "litany-of-deeds", "stanchion-of-holy-martyrs",
	"medicus-ministorum", "sacred-healing", "laud-hailer", "stirring-rhetoric",
	"cherub", "defenders-of-the-faith", "simulacrum-imperialis", "angelic-ascent",
	"overseer-of-redemption", "cherubs", "storm-of-retribution", "righteous-awareness",
	"holy-vanguard", "self-repair", "purge-and-cleanse", "devastating-refrain",
	"righteous-smiting", "zealot", "holy-mission", "relics-of-the-matriarchs",
	"solemn-procession", "the-fiery-heart", "censer-of-the-sacred-rose",
	"simulacrum-of-the-ebon-chalice", "simulacrum-of-the-argent-shroud",
	"icon-of-the-valorous-heart", "petals-of-the-bloody-rose",
	"the-pulpit-of-saint-hollines-basilica", "fiery-conviction", "embodied-prophecy",
	"sacred-banner", "anguish-of-the-unredeemed", "anchorite-sarcophagus",
	"fury-of-the-righteous", "rapturous-blows", "abbess-sanctorum",
	"righteous-repugnance", "supreme-commander",
	"auto-tapestry-of-the-emperors-judgement", "recount-the-deeds-of-the-saints",
	"sworn-protectors", "executioner-of-heretics", "unflinching-determination",
	"righteous-paragons", "rites-of-castigation", "impetuous-fervour",
	"holy-judgement", "mysterious-saviours", "divine-deliverance",
	"ministorum-sermon", "attached-unit", "salvationist-medikit",
	"rituale-nullificatus", "virtue-of-intolerance", "denuncia-oratory",
	"righteous-denunciation", "judged-for-execution",
]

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
	"passion-of-the-penitent": {"id": "000009030004", "name": "Passion of the Penitent", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "penitent-host"},
	"purity-of-suffering": {"id": "000009030003", "name": "Purity of Suffering", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "penitent-host"},
	"lash-of-guilt": {"id": "000009030005", "name": "Lash of Guilt", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "penitent-host"},
	"final-redemption": {"id": "000009030002", "name": "Final Redemption", "cost": 1, "turn": "either", "phase": ["any"], "detachment": "penitent-host"},
	"boundless-zeal": {"id": "000009030006", "name": "Boundless Zeal", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "penitent-host"},
	"devout-fanaticism": {"id": "000009030007", "name": "Devout Fanaticism", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": "penitent-host"},
	"shield-of-faith": {"id": "000009038002", "name": "Shield of Faith", "cost": 1, "turn": "either", "phase": ["any"], "detachment": "army-of-faith"},
	"light-of-the-emperor": {"id": "000009038003", "name": "Light of the Emperor", "cost": 2, "turn": "either", "phase": ["command"], "detachment": "army-of-faith"},
	"divine-guidance": {"id": "000009038006", "name": "Divine Guidance", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "army-of-faith"},
	"faith-and-fury": {"id": "000009038004", "name": "Faith and Fury", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "army-of-faith"},
	"angelic-descent": {"id": "000009038007", "name": "Angelic Descent", "cost": 1, "turn": "opponent", "phase": ["fight"], "detachment": "army-of-faith"},
	"blinding-radiance": {"id": "000009038005", "name": "Blinding Radiance", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "army-of-faith"},
	"path-of-the-righteous": {"id": "000009832005", "name": "Path of the Righteous", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "champions-of-faith"},
	"bastion-of-faith": {"id": "000009832006", "name": "Bastion of Faith", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "champions-of-faith"},
	"to-the-heart-of-heresy": {"id": "000009832004", "name": "To the Heart of Heresy", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "champions-of-faith"},
	"shield-of-denial": {"id": "000009832002", "name": "Shield of Denial", "cost": 1, "turn": "either", "phase": ["any"], "detachment": "champions-of-faith"},
	"indefatigable-dedication": {"id": "000009832007", "name": "Indefatigable Dedication", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "champions-of-faith"},
	"suffer-not-the-unfaithful": {"id": "000009832003", "name": "Suffer Not the Unfaithful", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "champions-of-faith"},
	"devastating-reprise": {"id": "000010861004", "name": "Devastating Reprise", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "chorus-of-condemnation"},
	"harmonised-exorcism": {"id": "000010861003", "name": "Harmonised Exorcism", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "chorus-of-condemnation"},
	"inspirational-battle-canticles": {"id": "000010861002", "name": "Inspirational Battle Canticles", "cost": 1, "turn": "either", "phase": ["command"], "detachment": "chorus-of-condemnation"},
	"faithful-fortitude": {"id": "000010865003", "name": "Faithful Fortitude", "cost": 1, "turn": "either", "phase": ["any"], "detachment": "sacred-champions"},
	"unflinching-determination": {"id": "000010865004", "name": "Unflinching Determination", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "sacred-champions"},
	"sanctified-blows": {"id": "000010865002", "name": "Sanctified Blows", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "sacred-champions"},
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
	if "ADEPTA SORORITAS" not in upper_kw or "EPIC HERO" in upper_kw:
		return false
	var slug := _slug_of(identity)
	var target := str(ENHANCEMENTS[enhancement_id].get("target", ""))
	match target:
		"sororitas":
			return true
		"penitent":
			return "PENITENT" in upper_kw
		"canoness-palatine-priest":
			return slug in ["canoness", "canoness-with-jump-pack", "palatine", "ministorum-priest"] or "CANONESS" in upper_kw or "PALATINE" in upper_kw
		"canoness-palatine":
			return slug in ["canoness", "canoness-with-jump-pack", "palatine"] or "CANONESS" in upper_kw or "PALATINE" in upper_kw
		"canoness-jump-pack":
			return slug == "canoness-with-jump-pack"
		"exorcist":
			return slug == "exorcist"
		"celestian-sacresants":
			return slug == "celestian-sacresants"
		"sororitas-character-non-penitent":
			return "CHARACTER" in upper_kw and "PENITENT" not in upper_kw
	if "CHARACTER" not in upper_kw:
		return false
	if enhancement_id == "mantle-of-ophelia":
		return slug in ["canoness", "canoness-with-jump-pack", "palatine"]
	if enhancement_id == "iron-surplice-of-saint-istalela":
		return slug in ["canoness", "palatine"] or "CANONESS" in upper_kw or "PALATINE" in upper_kw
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
	state["adepta_sororitas"] = {
		"enabled": true,
		"detachments": det_map,
		"miracle_dice": {1: [], 2: []},
		"acted_this_phase": {},
		"vows": {},
		"vows_used": {},
		"righteous": {},
		"condemned": {},
		"used_once": {},
	}
	DatasheetAbilities.ensure_state(state)
	Capabilities.admit(state, "acts-of-faith", ID)
	Capabilities.admit(state, "hallowed-martyrs", ID)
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
		if _squad_is_sororitas(state, sq):
			Capabilities.admit_squad(state, sq, "acts-of-faith")
			for capability: String in DATASHEET_CAPABILITIES:
				Capabilities.admit_squad(state, sq, capability)

static func enabled(state: Dictionary) -> bool:
	return state.get("adepta_sororitas", {}).get("enabled", false)

static func detachment_for(state: Dictionary, owner: int) -> String:
	return str(state.get("adepta_sororitas", {}).get("detachments", {}).get(owner, DETACHMENT_ID))

static func detachments_for(state: Dictionary, owner: int) -> Array[String]:
	if not enabled(state):
		return []
	return DetachmentStateScript.owner_detachments(state, owner, detachment_for(state, owner))

static func has_detachment(state: Dictionary, owner: int, detachment_id: String) -> bool:
	if not enabled(state):
		return false
	return DetachmentStateScript.has_detachment(state, owner, detachment_id, detachment_for(state, owner))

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
	var used := int(state.adepta_sororitas.acted_this_phase.get(phase_key, 0))
	if used >= acts_of_faith_per_phase(state, squad):
		return 0
	var pool: Array = state.adepta_sororitas.miracle_dice.get(owner, [])
	if index < 0 or index >= pool.size():
		return 0
	var val := int(pool[index])
	pool.remove_at(index)
	state.adepta_sororitas.miracle_dice[owner] = pool
	state.adepta_sororitas.acted_this_phase[phase_key] = used + 1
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

static func hit_bonus(state: Dictionary, squad: int, model_id: int, target_squad: int, melee: bool) -> int:
	if not enabled(state) or not _squad_is_sororitas(state, squad):
		return 0
	var bonus := 0
	if has_detachment(state, _squad_owner(state, squad), DETACHMENT_ID) and _squad_below_starting_strength(state, squad) \
			and not EffectDescriptorEngine.is_authoritative("martyrs-hit"):
		bonus += 1
	if holy_quest_applies(state, squad):
		bonus += 1
	if righteous_skill_bonus_applies(state, squad):
		bonus += 1
	return bonus + DatasheetAbilities.hit_bonus(state, squad, model_id, target_squad, melee)

static func attacker_wound_modifier(state: Dictionary, squad: int, model_id: int, target_squad: int, melee: bool) -> int:
	if not enabled(state) or not _squad_is_sororitas(state, squad):
		return 0
	var modifier := 0
	if has_detachment(state, _squad_owner(state, squad), DETACHMENT_ID) and _squad_below_half_strength(state, squad) \
			and not EffectDescriptorEngine.is_authoritative("martyrs-wound"):
		modifier += 1
	return modifier + DatasheetAbilities.attacker_wound_modifier(state, squad, model_id, target_squad, melee)

static func melee_attack_bonus(state: Dictionary, model_id: int, _weapon: Variant) -> int:
	if not enabled(state):
		return 0
	var u: Dictionary = state.get("units", {}).get(model_id, {})
	if str(u.get("enhancement_id", "")) == "through-suffering-strength":
		return 2 if int(u.get("wounds", 1)) < int(u.get("max_wounds", 1)) else 1
	var squad := int(u.get("squad", -1))
	var bonus := 0
	if absolution_in_battle_applies(state, squad):
		bonus += 1
	if str(u.get("enhancement_id", "")) == "mark-of-devotion":
		bonus += 3 if righteous_applies(state, squad) else 1
	return bonus

static func apply_weapon_bonuses(state: Dictionary, squad: int, model_id: int, target_squad: int, melee: bool, profile: Dictionary) -> void:
	if not enabled(state):
		return
	if _squad_is_sororitas(state, squad) and not melee:
		var owner := _squad_owner(state, squad)
		if has_detachment(state, owner, "bringers-of-flame"):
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
	var kws2: Dictionary = profile.get("keywords", {})
	if melee and absolution_in_battle_applies(state, squad):
		profile["strength"] = int(profile.get("strength", 0)) + 1
	if melee and _squad_has_enhancement(state, squad, "blade-of-saint-ellynor"):
		profile["strength"] = int(profile.get("strength", 0)) + 1
		profile["ap"] = int(profile.get("ap", 0)) - 1
		kws2["precision"] = true
	profile["keywords"] = kws2
	DatasheetAbilities.apply_weapon_bonuses(state, squad, model_id, target_squad, melee, profile)

static func damage_reduction(state: Dictionary, model_id: int, _damage_kind: String) -> int:
	if not enabled(state):
		return 0
	var u: Dictionary = state.get("units", {}).get(model_id, {})
	if str(u.get("enhancement_id", "")) == "mantle-of-ophelia":
		return 100
	return 0

static func feels_no_pain_for_unit(state: Dictionary, unit: Dictionary) -> Array:
	return DatasheetAbilities.feels_no_pain_for_unit(state, unit) if enabled(state) else []

static func invulnerable_save_override(state: Dictionary, unit: Dictionary, melee: bool) -> int:
	if not enabled(state):
		return 0
	var best := DatasheetAbilities.invulnerable_save_override(state, unit, melee)
	if refrain_of_enduring_faith_applies(state, int(unit.get("squad", -1))):
		best = 5 if best == 0 else mini(best, 5)
	return best

static func oc_bonus(state: Dictionary, model_id: int) -> int:
	if not enabled(state):
		return 0
	var bonus := DatasheetAbilities.oc_bonus(state, model_id)
	if not state.get("units", {}).has(model_id):
		return bonus
	var unit: Dictionary = state.units[model_id]
	var squad := int(unit.get("squad", -1))
	if _squad_has_slug(state, squad, "celestian-sacresants") and not bool(state.get("squads", {}).get(squad, {}).get("battle_shocked", false)):
		bonus += 1
	if _squad_has_enhancement(state, squad, "writ-of-compunction"):
		bonus += 1
	return bonus

static func defender_hit_modifier(state: Dictionary, target_squad: int, melee: bool) -> int:
	return DatasheetAbilities.defender_hit_modifier(state, target_squad, melee) if enabled(state) else 0

static func hit_reroll(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool, weapon_keywords: Dictionary = {}) -> String:
	return DatasheetAbilities.hit_reroll(state, squad, model, target_squad, melee, weapon_keywords) if enabled(state) else "none"

static func wound_reroll(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool) -> String:
	return DatasheetAbilities.wound_reroll(state, squad, model, target_squad, melee) if enabled(state) else "none"

static func defender_wound_modifier(state: Dictionary, target_squad: int, strength: int, toughness: int, melee: bool) -> int:
	return DatasheetAbilities.defender_wound_modifier(state, target_squad, strength, toughness, melee) if enabled(state) else 0

static func ignores_cover(state: Dictionary, squad: int, target_squad: int, melee: bool) -> bool:
	return DatasheetAbilities.ignores_cover(state, squad, target_squad, melee) if enabled(state) else false

static func unit_has_stealth(state: Dictionary, squad: int) -> bool:
	return DatasheetAbilities.unit_has_stealth(state, squad) if enabled(state) else false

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
		if _slug_of(str(unit.get("definition_id", ""))) == slug:
			return true
	return false

static func _squad_has_enhancement(state: Dictionary, squad: int, enhancement_id: String) -> bool:
	for unit: Dictionary in _squad_units(state, squad, true):
		if str(unit.get("enhancement_id", "")) == enhancement_id:
			return true
	return false

# --- Penitent Host: Desperate for Redemption ----------------------------

static func select_vow(state: Dictionary, owner: int, vow: String) -> Dictionary:
	if not enabled(state) or not has_detachment(state, owner, "penitent-host"):
		return {"error": "Vows of Atonement require the Penitent Host detachment."}
	if vow not in VOWS_OF_ATONEMENT:
		return {"error": "Unknown Vow of Atonement: %s" % vow}
	if str(state.get("phase", "")) != "command" or int(state.get("active", -1)) != owner:
		return {"error": "Vows of Atonement are selected at the start of your Command phase."}
	if not state.adepta_sororitas.vows_used.has(owner):
		state.adepta_sororitas.vows_used[owner] = []
	var used: Array = state.adepta_sororitas.vows_used[owner]
	if vow in used:
		return {"error": "That Vow of Atonement has already been used this battle."}
	used.append(vow)
	state.adepta_sororitas.vows_used[owner] = used
	state.adepta_sororitas.vows[owner] = {"vow": vow, "turn": int(state.get("turn", 0))}
	return {"ok": true, "vow": vow}

static func vow_active(state: Dictionary, owner: int, vow: String) -> bool:
	var record: Dictionary = state.get("adepta_sororitas", {}).get("vows", {}).get(owner, {})
	if str(record.get("vow", "")) != vow:
		return false
	return int(state.get("turn", 0)) <= int(record.get("turn", -9)) + 1

static func absolution_in_battle_applies(state: Dictionary, squad: int) -> bool:
	return vow_active(state, _squad_owner(state, squad), "absolution-in-battle") and _squad_has_keyword(state, squad, "PENITENT") and bool(state.get("squads", {}).get(squad, {}).get("charged", false))

# --- Army of Faith: Sacred Rites ----------------------------------------

static func acts_of_faith_per_phase(state: Dictionary, squad: int) -> int:
	if enabled(state) and has_detachment(state, _squad_owner(state, squad), "army-of-faith"):
		return 2
	return DatasheetAbilities.acts_of_faith_per_phase(state, squad)

# --- Champions of Faith: Righteous Purpose ------------------------------

static func select_righteous_units(state: Dictionary, owner: int, squads: Array) -> Dictionary:
	if not enabled(state) or not has_detachment(state, owner, "champions-of-faith"):
		return {"error": "Righteous Purpose requires the Champions of Faith detachment."}
	if squads.size() > 3:
		return {"error": "Righteous Purpose can select at most 3 units."}
	var chosen: Array = []
	for squad_var: Variant in squads:
		var squad := int(squad_var)
		if _squad_owner(state, squad) != owner or not _squad_is_sororitas(state, squad):
			continue
		chosen.append(squad)
		state.adepta_sororitas.righteous[squad] = {"turn": int(state.get("turn", 0))}
	return {"ok": true, "squads": chosen}

static func righteous_applies(state: Dictionary, squad: int) -> bool:
	var record: Variant = state.get("adepta_sororitas", {}).get("righteous", {}).get(squad, {})
	return record is Dictionary and int(record.get("turn", -1)) >= int(state.get("turn", -2)) - 1

static func righteous_skill_bonus_applies(state: Dictionary, squad: int) -> bool:
	if not righteous_applies(state, squad):
		return false
	return _squad_has_slug(state, squad, "battle-sisters-squad") or _squad_has_slug(state, squad, "celestian-insidiants") or _squad_has_slug(state, squad, "celestian-sacresants") or _squad_has_slug(state, squad, "paragon-warsuits")

# --- Chorus of Condemnation: Angelic Judgement ---------------------------

static func condemn_target(state: Dictionary, squad: int, enemy_squad: int) -> Dictionary:
	if not enabled(state) or not has_detachment(state, _squad_owner(state, squad), "chorus-of-condemnation"):
		return {"error": "Angelic Judgement requires the Chorus of Condemnation detachment."}
	if not (_squad_has_keyword(state, squad, "INFANTRY") and _squad_has_keyword(state, squad, "FLY")):
		return {"error": "Angelic Judgement requires an Infantry Fly unit."}
	if str(state.get("phase", "")) != "shooting":
		return {"error": "Condemnatory Psalms is used in your Shooting phase."}
	state.adepta_sororitas.condemned[enemy_squad] = {"turn": int(state.get("turn", 0)), "phase": str(state.get("phase", ""))}
	return {"ok": true, "detection_range_bonus": 3.0}

static func is_condemned(state: Dictionary, enemy_squad: int) -> bool:
	var record: Variant = state.get("adepta_sororitas", {}).get("condemned", {}).get(enemy_squad, {})
	return record is Dictionary and int(record.get("turn", -1)) == int(state.get("turn", -2)) and str(record.get("phase", "")) == str(state.get("phase", ""))

# --- Sacred Champions: Holy Quest ---------------------------------------

static func holy_quest_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "sacred-champions") and _squad_has_keyword(state, squad, "CELESTIAN")

# --- Sanctified Orators: Hymns of Battle --------------------------------

static func hymns_of_battle_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "sanctified-orators") and _squad_has_keyword(state, squad, "CHARACTER")

static func enhancements_do_not_count(state: Dictionary, owner: int) -> bool:
	return enabled(state) and has_detachment(state, owner, "sanctified-orators")

# --- Enhancement helpers -------------------------------------------------

static func verse_of_holy_piety_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "verse-of-holy-piety")

static func refrain_of_enduring_faith_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "refrain-of-enduring-faith")

static func catechism_of_divine_penitence_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "catechism-of-divine-penitence")

static func sanctified_amulet_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "sanctified-amulet")

static func clarion_of_urgency_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "clarion-of-urgency")

static func symphonic_payload_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "symphonic-payload")

static func eyes_of_the_oracle_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "eyes-of-the-oracle")

static func hagiomnifex_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "hagiomnifex")

static func move_bonus(state: Dictionary, squad: int) -> float:
	if not enabled(state):
		return 0.0
	var bonus := DatasheetAbilities.move_bonus(state, squad)
	if vow_active(state, _squad_owner(state, squad), "path-of-the-penitent") and _squad_has_keyword(state, squad, "PENITENT"):
		bonus += 3.0
	if righteous_applies(state, squad):
		bonus += 1.0
	if _squad_has_enhancement(state, squad, "perfervid-haste"):
		bonus += 1.0
	return bonus

static func leadership_override(state: Dictionary, squad: int, base_ld: int) -> int:
	var result: int = DatasheetAbilities.leadership_override(state, squad, base_ld)
	if righteous_applies(state, squad):
		result = maxi(1, result - 1)
	if hymns_of_battle_applies(state, squad):
		result = maxi(1, result - 1)
	return result

static func advance_bonus(state: Dictionary, squad: int) -> int:
	return DatasheetAbilities.advance_bonus(state, squad) if enabled(state) else 0

static func charge_modifier(state: Dictionary, squad: int) -> int:
	return DatasheetAbilities.charge_modifier(state, squad) if enabled(state) else 0

static func can_reroll_advance(state: Dictionary, squad: int) -> bool:
	return DatasheetAbilities.can_reroll_advance(state, squad) if enabled(state) else false

static func can_reroll_charge(state: Dictionary, squad: int) -> bool:
	return DatasheetAbilities.can_reroll_charge(state, squad) if enabled(state) else false

static func charge_after_advance(state: Dictionary, squad: int) -> bool:
	return DatasheetAbilities.charge_after_advance(state, squad) if enabled(state) else false

static func stratagem_cp_discount(state: Dictionary, player: int, squad: int, stratagem_id: String = "") -> int:
	return DatasheetAbilities.stratagem_cp_discount(state, player, squad, stratagem_id) if enabled(state) else 0

static func consume_stratagem_cp_discount(state: Dictionary, player: int, squad: int, stratagem_id: String = "") -> void:
	if not enabled(state):
		return
	DatasheetAbilities.consume_stratagem_cp_discount(state, player, squad, stratagem_id)

static func start_battle_round(state: Dictionary) -> void:
	if not enabled(state):
		return
	DatasheetAbilities.start_battle_round(state)

static func start_command(state: Dictionary) -> void:
	if not enabled(state):
		return
	DatasheetAbilities.start_command(state)

static func end_turn(state: Dictionary) -> void:
	if not enabled(state):
		return
	DatasheetAbilities.end_turn(state)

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
	if not state.get("adepta_sororitas", null) is Dictionary:
		state["adepta_sororitas"] = {}
	var bucket: Dictionary = state["adepta_sororitas"]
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
	state["adepta_sororitas"] = bucket
	return {"error": "", "cost_paid": cost, "stratagem": stratagem_id, "squad": squad}


# --- Unified dispatcher interactive hooks (Milestone B completion) ---

static func interactive_actions(state: Dictionary, player: int) -> Array:
	var out: Array = []
	if not enabled(state):
		return out
	var squad_ids: Array = state.get("squads", {}).keys()
	squad_ids.sort()
	var triggers: Array = [
		["the-emperors-grace", "The Emperor's Grace"],
		["extremis-trigger-word", "Extremis Trigger Word"],
		["zealot", "Zealot"],
		["divine-deliverance", "Divine Deliverance"],
		["rapturous-blows", "Rapturous Blows"],
		["righteous-repugnance", "Righteous Repugnance"],
	]
	for squad_var: Variant in squad_ids:
		if out.size() >= 12:
			break
		var squad := int(squad_var)
		if int(state.squads[squad].get("owner", -1)) != player:
			continue
		var has_living := false
		for unit_var: Variant in state.get("units", {}).values():
			var unit: Dictionary = unit_var
			if int(unit.get("squad", -1)) == squad and int(unit.get("wounds", 0)) > 0 and bool(unit.get("on_battlefield", true)):
				has_living = true
				break
		if not has_living:
			continue
		for trigger: Array in triggers:
			if out.size() >= 12:
				break
			out.append({"action_id": str(trigger[0]), "label": str(trigger[1]), "cp_cost": 0, "capability_id": str(trigger[0]), "squad": squad, "summary": "Activate %s for this unit." % str(trigger[1])})
	return out


static func execute_interactive_action(state: Dictionary, player: int, action_id: String, squad: int = -1, target_squad: int = -1, params: Dictionary = {}, roller: Callable = Callable()) -> Dictionary:
	match action_id:
		"the-emperors-grace":
			return DatasheetAbilities.activate_the_emperors_grace(state, squad)
		"extremis-trigger-word":
			return DatasheetAbilities.activate_extremis_trigger_word(state, squad)
		"zealot":
			return DatasheetAbilities.activate_zealot(state, squad)
		"divine-deliverance":
			return DatasheetAbilities.activate_divine_deliverance(state, squad)
		"rapturous-blows":
			return DatasheetAbilities.activate_rapturous_blows(state, squad)
		"righteous-repugnance":
			return DatasheetAbilities.activate_righteous_repugnance(state, squad)
	return {"error": "Unknown Adepta Sororitas interactive action: " + action_id}

# --- Stratagem combat-effect table (Milestone C follow-up) ---
# Generated from verified Wahapedia 11e card texts (live pages, Oct 2026 books;
# see docs/verification/three-points-roadmap.md). Consumed by StratagemEffects.
const STRATAGEM_EFFECTS := {
	"angelic-descent": {"duration": "turn"},
	"bastion-of-faith": {"hit_modifier_against": -1},
	"blinding-radiance": {"hit_modifier_against": -1},
	"boundless-zeal": {"duration": "turn"},
	"carry-forth-the-faithful": {"duration": "turn"},
	"cleansing-flames": {"keywords": ["devastating-wounds"]},
	"divine-guidance": {"ap_improve": 1},
	"faith-and-fury": {"keywords": ["lance"], "melee_only": true},
	"faithful-fortitude": {"fnp": 5, "fnp_mortal_only": true},
	"indefatigable-dedication": {"duration": "turn"},
	"lash-of-guilt": {"duration": "turn"},
	"light-of-the-emperor": {"duration": "turn"},
	"passion-of-the-penitent": {"crit_threshold": 5},
	"path-of-the-righteous": {"duration": "turn"},
	"praise-the-fallen": {"duration": "turn"},
	"purity-of-suffering": {"fnp": 4},
	"righteous-blows": {"keywords": ["lethal-hits"], "melee_only": true},
	"righteous-vengeance": {"hit_reroll": "all", "wound_reroll": "all"},
	"rites-of-fire": {"wound_modifier": 1},
	"shield-of-aversion": {"worsen_ap": 1},
	"shield-of-denial": {"fnp": 6, "fnp_mortal_only": true},
	"shield-of-faith": {"fnp": 5, "fnp_mortal_only": true},
	"suffer-not-the-unfaithful": {"keywords": ["lethal-hits", "sustained-hits:1"]},
	"to-the-heart-of-heresy": {"ap_improve": 1, "strength_modifier": 1, "melee_only": true, "duration": "turn"},
	"unflinching-determination": {"worsen_ap": 1, "fnp": 4, "duration": "turn"},
}

const STRATAGEM_FLAGS := {
	"angelic-descent": {"move_bonus": 1, "duration": "turn"},
	"boundless-zeal": {"shoot_after_fallback": true, "charge_after_fallback": true, "duration": "turn"},
	"indefatigable-dedication": {"shoot_after_fallback": true, "charge_after_fallback": true, "duration": "turn"},
	"lash-of-guilt": {"charge_after_advance": true, "move_bonus": 6, "duration": "turn"},
	"praise-the-fallen": {"move_bonus": 3, "duration": "turn"},
	"rites-of-fire": {"battleshock_enemy": true, "battleshock_range": 6},
	"unflinching-determination": {"shoot_after_advance": true, "battleshock_enemy": true, "battleshock_range": 6, "duration": "turn"},
}

const STRATAGEM_IMMEDIATES := {
	"angelic-descent": {"redeploy_reserves": true},
	"devout-fanaticism": {"move_allowance": "D6", "move_direction": "toward_enemy"},
}
