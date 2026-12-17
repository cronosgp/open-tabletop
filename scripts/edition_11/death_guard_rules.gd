extends RefCounted
## Death Guard (000000014) faction rules: Nurgle's Gift (000008396),
## Virulent Vectorium (000001049: Worldblight 000010122), Enhancements, and Stratagems.

const Capabilities = preload("res://scripts/edition_11/capabilities.gd")
const Objectives = preload("res://scripts/edition_11/objectives.gd")
const DatasheetAbilities = preload("res://scripts/edition_11/death_guard_unit_abilities.gd")
const DetachmentStateScript = preload("res://scripts/edition_11/detachment_state.gd")

const ID := "death-guard-11e-virulent-vectorium-v1"
const DETACHMENT_ID := "virulent-vectorium"
const DEFINITION_PREFIX := "40kdc:11e:death-guard:"
const FACTION_NAME := "Death Guard"

const NURGLES_GIFT_ABILITY_ID := "000008396"
const PLAGUES := ["skullsquirm-blight", "rattlejoint-ague", "scabrous-soulrot"]

const DETACHMENTS := {
	"virulent-vectorium": {"id": "virulent-vectorium", "source_id": "000001049", "name": "Virulent Vectorium", "dp": 3, "force_dispositions": ["purge-the-foe", "take-and-hold"], "ability_id": "000010122", "ability_name": "Worldblight", "supported": true},
	"flyblown-host": {"id": "flyblown-host", "source_id": "000000980", "name": "Flyblown Host", "dp": 1, "force_dispositions": ["reconnaissance"], "ability_id": "000009728", "ability_name": "Verminous Haze", "tag": "FLYBLOWN", "supported": true},
	"mortarions-hammer": {"id": "mortarions-hammer", "source_id": "000001050", "name": "Mortarion's Hammer", "dp": 2, "force_dispositions": ["purge-the-foe"], "ability_id": "000010126", "ability_name": "Miasmic Bombardment", "supported": true},
	"champions-of-contagion": {"id": "champions-of-contagion", "source_id": "000001051", "name": "Champions of Contagion", "dp": 2, "force_dispositions": ["take-and-hold"], "ability_id": "000010130", "ability_name": "Manifold Maladies", "supported": true},
	"tallyband-summoners": {"id": "tallyband-summoners", "source_id": "000001052", "name": "Tallyband Summoners", "dp": 2, "force_dispositions": ["disruption"], "ability_id": "000010134", "ability_name": "Reverberant Rancidity", "supported": true},
	"shamblerot-vectorium": {"id": "shamblerot-vectorium", "source_id": "000001053", "name": "Shamblerot Vectorium", "dp": 2, "force_dispositions": ["disruption"], "ability_id": "000010138", "ability_name": "Numberless Horde", "supported": true},
	"death-lords-chosen": {"id": "death-lords-chosen", "source_id": "000001054", "name": "Death Lord's Chosen", "dp": 2, "force_dispositions": ["priority-assets"], "ability_id": "000010142", "ability_name": "Deadly Vectors", "supported": true},
	"contagion-engines": {"id": "contagion-engines", "source_id": "000001168", "name": "Contagion Engines", "dp": 1, "force_dispositions": ["reconnaissance"], "ability_id": "000010943", "ability_name": "Warped and Rusted Animus", "supported": true, "engines_tag": true},
	"paragons-of-putrescence": {"id": "paragons-of-putrescence", "source_id": "000001169", "name": "Paragons of Putrescence", "dp": 1, "force_dispositions": ["priority-assets"], "ability_id": "000010947", "ability_name": "Hypervirulent Strains", "supported": true},
}

const ENHANCEMENTS := {
	"daemon-weapon-of-nurgle": {"id": "000010123002", "name": "Daemon Weapon of Nurgle", "cost": 10, "detachment": DETACHMENT_ID},
	"furnace-of-plagues": {"id": "000010123003", "name": "Furnace of Plagues", "cost": 25, "detachment": DETACHMENT_ID},
	"arch-contaminator": {"id": "000010123004", "name": "Arch Contaminator", "cost": 25, "detachment": DETACHMENT_ID},
	"revolting-regeneration": {"id": "000010123005", "name": "Revolting Regeneration", "cost": 30, "detachment": DETACHMENT_ID},
	"insectile-murmuration": {"id": "000009729002", "name": "Insectile Murmuration", "cost": 15, "detachment": "flyblown-host", "plague_marines_only": true},
	"plagueveil": {"id": "000009729003", "name": "Plagueveil", "cost": 15, "detachment": "flyblown-host", "plague_marines_only": true},
	"eye-of-affliction": {"id": "000010127002", "name": "Eye of Affliction", "cost": 20, "detachment": "mortarions-hammer", "target": "death-guard"},
	"bilemaw-blight": {"id": "000010127003", "name": "Bilemaw Blight", "cost": 10, "detachment": "mortarions-hammer", "target": "malignant-plaguecaster"},
	"shriekworm-familiar": {"id": "000010127004", "name": "Shriekworm Familiar", "cost": 15, "detachment": "mortarions-hammer", "target": "death-guard"},
	"tendrilous-emissions": {"id": "000010127005", "name": "Tendrilous Emissions", "cost": 30, "detachment": "mortarions-hammer", "target": "lord-of-virulence"},
	"final-ingredient": {"id": "000010131002", "name": "Final Ingredient", "cost": 20, "detachment": "champions-of-contagion", "target": "biologus-putrifier"},
	"visions-of-virulence": {"id": "000010131003", "name": "Visions of Virulence", "cost": 15, "detachment": "champions-of-contagion", "target": "malignant-plaguecaster"},
	"needle-of-nurgle": {"id": "000010131004", "name": "Needle of Nurgle", "cost": 25, "detachment": "champions-of-contagion", "target": "plague-surgeon"},
	"cornucophagus": {"id": "000010131005", "name": "Cornucophagus", "cost": 35, "detachment": "champions-of-contagion", "target": "lord-of-poxes"},
	"beckoning-blight": {"id": "000010135002", "name": "Beckoning Blight", "cost": 20, "detachment": "tallyband-summoners", "target": "death-guard"},
	"fell-harvester": {"id": "000010135003", "name": "Fell Harvester", "cost": 10, "detachment": "tallyband-summoners", "target": "death-guard"},
	"entropic-knell": {"id": "000010135004", "name": "Entropic Knell", "cost": 15, "detachment": "tallyband-summoners", "target": "great-unclean-one"},
	"tome-of-bounteous-blessings": {"id": "000010135005", "name": "Tome of Bounteous Blessings", "cost": 20, "detachment": "tallyband-summoners", "target": "malignant-plaguecaster"},
	"witherbone-pipes": {"id": "000010139002", "name": "Witherbone Pipes", "cost": 25, "detachment": "shamblerot-vectorium", "target": "noxious-blightbringer"},
	"lord-of-the-walking-pox": {"id": "000010139003", "name": "Lord of the Walking Pox", "cost": 15, "detachment": "shamblerot-vectorium", "target": "death-guard"},
	"sorrowsyphon": {"id": "000010139004", "name": "Sorrowsyphon", "cost": 10, "detachment": "shamblerot-vectorium", "target": "malignant-plaguecaster"},
	"talisman-of-burgeoning": {"id": "000010139005", "name": "Talisman of Burgeoning", "cost": 25, "detachment": "shamblerot-vectorium", "target": "death-guard"},
	"face-of-death": {"id": "000010143002", "name": "Face of Death", "cost": 10, "detachment": "death-lords-chosen", "target": "terminator"},
	"vile-vigour": {"id": "000010143003", "name": "Vile Vigour", "cost": 15, "detachment": "death-lords-chosen", "target": "terminator"},
	"warprot-talisman": {"id": "000010143004", "name": "Warprot Talisman", "cost": 30, "detachment": "death-lords-chosen", "target": "terminator"},
	"helm-of-the-fly-king": {"id": "000010143005", "name": "Helm of the Fly King", "cost": 20, "detachment": "death-lords-chosen", "target": "terminator"},
	"parasitic-woe-reaper": {"id": "000010944002", "name": "Parasitic Woe-Reaper", "cost": 15, "detachment": "contagion-engines", "target": "contagion-engine"},
	"lancet-of-the-worldsore": {"id": "000010944003", "name": "Lancet of the Worldsore", "cost": 15, "detachment": "contagion-engines", "target": "helbrute-or-hauler"},
	"rejuvenating-swarm": {"id": "000010948002", "name": "Rejuvenating Swarm", "cost": 20, "detachment": "paragons-of-putrescence", "target": "death-guard-infantry"},
	"host-of-the-hybridised-pox": {"id": "000010948003", "name": "Host of the Hybridised Pox", "cost": 40, "detachment": "paragons-of-putrescence", "target": "death-guard-infantry"},
}

const ENHANCEMENT_ELIGIBLE_SLUGS: Array[String] = []

const SUPPORTED_DETACHMENT_CAPABILITIES: Array[String] = [
	"virulent-vectorium", "flyblown-host", "mortarions-hammer", "champions-of-contagion",
	"tallyband-summoners", "shamblerot-vectorium", "death-lords-chosen", "contagion-engines",
	"paragons-of-putrescence",
]

## Datasheet unit abilities implemented by death_guard_unit_abilities.gd.
const DATASHEET_CAPABILITIES: Array[String] = [
	"assault-ramp", "barrage-of-filth", "blessed-icon-of-disease", "blight-bombardment", "blinding-spray", "blistering-fusillade",
	"boon-of-death", "curse-of-the-walking-pox", "daemon-lord-of-nurgle", "daemonic-icon", "death-approaches", "death-guard-defenders",
	"deaths-heads", "deluge-of-nurgle", "deployment", "diseased-cover", "diseased-influence", "diseased-malice",
	"eater-plague", "enfeebling-miasma", "explosive-blight", "extraction-of-fresh-disease", "fevered-strategist", "fire-support",
	"fortification", "foul-infusion", "froth-spattered-frenzy", "gift-of-contagion", "gift-of-poxes", "grotesque-regeneration",
	"hail-of-corrosive-disease", "horrifying-visage", "host-of-plagues", "hovering-death", "icon-of-despair", "infected-outbreak",
	"inflamed-infections", "inflamed-reprisal", "infused-with-the-blessings-of-nurgle", "instrument-of-chaos", "lethal-ichor", "lord-of-the-death-guard",
	"malicious-calculations", "metalophagic-infection", "miasma-of-pestilence", "mischief-makers", "nurgles-rot", "pestilent-fallout",
	"putrefying-stink", "putrescent-fog", "reverberating-summons", "scuttling-walker", "sevenfold-chant", "shroud-of-disease",
	"sickening-vitality", "silent-bodyguard", "spore-laced-shock-waves", "supreme-commander", "tainted-narthecium", "tank-hunters",
	"the-destroyer-hive", "tocsin-of-misery", "unclean-icon", "unholy-resilience", "vector-of-disease", "virulent-aura",
	"virulent-blessing",
]

const STRATAGEMS := {
	"putrid-detonation": {"id": "000010124002", "name": "Putrid Detonation", "cost": 1, "turn": "either", "phase": ["any"], "detachment": DETACHMENT_ID},
	"disgustingly-resilient": {"id": "000010124003", "name": "Disgustingly Resilient", "cost": 2, "turn": "either", "phase": ["shooting", "fight"], "detachment": DETACHMENT_ID},
	"plaguesurge": {"id": "000010124004", "name": "Plaguesurge", "cost": 2, "turn": "own", "phase": ["command"], "detachment": DETACHMENT_ID},
	"leechspore-eruption": {"id": "000010124005", "name": "Leechspore Eruption", "cost": 1, "turn": "own", "phase": ["command"], "detachment": DETACHMENT_ID},
	"overwhelming-generosity": {"id": "000010124006", "name": "Overwhelming Generosity", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": DETACHMENT_ID},
	"creeping-blight": {"id": "000010124007", "name": "Creeping Blight", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": DETACHMENT_ID},
	"nauseating-paroxysms": {"id": "000009730002", "name": "Nauseating Paroxysms", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "flyblown-host"},
	"droning-horror": {"id": "000009730003", "name": "Droning Horror", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "flyblown-host"},
	"eye-of-the-swarm": {"id": "000009730004", "name": "Eye of the Swarm", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "flyblown-host"},
	"drawn-to-despair": {"id": "000010128004", "name": "Drawn to Despair", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "mortarions-hammer"},
	"blighted-land": {"id": "000010128002", "name": "Blighted Land", "cost": 2, "turn": "own", "phase": ["movement"], "detachment": "mortarions-hammer"},
	"relentless-grind": {"id": "000010128003", "name": "Relentless Grind", "cost": 1, "turn": "own", "phase": ["movement", "charge"], "detachment": "mortarions-hammer"},
	"stinking-mire": {"id": "000010128007", "name": "Stinking Mire", "cost": 1, "turn": "opponent", "phase": ["charge"], "detachment": "mortarions-hammer"},
	"font-of-filth": {"id": "000010128005", "name": "Font of Filth", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "mortarions-hammer"},
	"eyestinger-storm": {"id": "000010128006", "name": "Eyestinger Storm", "cost": 1, "turn": "opponent", "phase": ["command"], "detachment": "mortarions-hammer"},
	"blessings-of-filth": {"id": "000010132002", "name": "Blessings of Filth", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "champions-of-contagion"},
	"malignance-magnified": {"id": "000010132003", "name": "Malignance Magnified", "cost": 2, "turn": "either", "phase": ["shooting", "fight"], "detachment": "champions-of-contagion"},
	"grotesque-fortitude": {"id": "000010132004", "name": "Grotesque Fortitude", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "champions-of-contagion"},
	"mobile-vector": {"id": "000010132006", "name": "Mobile Vector", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "champions-of-contagion"},
	"rabid-infusion": {"id": "000010132005", "name": "Rabid Infusion", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "champions-of-contagion"},
	"deaths-heads": {"id": "000010132007", "name": "Death's Heads", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "champions-of-contagion"},
	"clutching-corruption": {"id": "000010136003", "name": "Clutching Corruption", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "tallyband-summoners"},
	"mireslick": {"id": "000010136007", "name": "Mireslick", "cost": 1, "turn": "opponent", "phase": ["movement"], "detachment": "tallyband-summoners"},
	"fleshy-avalanche": {"id": "000010136005", "name": "Fleshy Avalanche", "cost": 1, "turn": "own", "phase": ["movement", "charge"], "detachment": "tallyband-summoners"},
	"all-is-rot": {"id": "000010136004", "name": "All is Rot", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "tallyband-summoners"},
	"persistent-pests": {"id": "000010136002", "name": "Persistent Pests", "cost": 1, "turn": "either", "phase": ["any"], "detachment": "tallyband-summoners"},
	"avatars-of-decay": {"id": "000010136006", "name": "Avatars of Decay", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "tallyband-summoners"},
	"gnawing-hunger": {"id": "000010140004", "name": "Gnawing Hunger", "cost": 1, "turn": "own", "phase": ["command"], "detachment": "shamblerot-vectorium"},
	"smeared-with-filth": {"id": "000010140003", "name": "Smeared with Filth", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "shamblerot-vectorium"},
	"shambling-wall": {"id": "000010140007", "name": "Shambling Wall", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": "shamblerot-vectorium"},
	"shock-and-horror": {"id": "000010140006", "name": "Shock and Horror", "cost": 1, "turn": "own", "phase": ["charge"], "detachment": "shamblerot-vectorium"},
	"hidden-amongst-the-dead": {"id": "000010140005", "name": "Hidden Amongst the Dead", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "shamblerot-vectorium"},
	"grip-of-the-walking-pox": {"id": "000010140002", "name": "Grip of the Walking Pox", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "shamblerot-vectorium"},
	"grim-reapers": {"id": "000010144003", "name": "Grim Reapers", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "death-lords-chosen"},
	"blooming-pestilence": {"id": "000010144002", "name": "Blooming Pestilence", "cost": 1, "turn": "either", "phase": ["any"], "detachment": "death-lords-chosen"},
	"signal-pox": {"id": "000010144005", "name": "Signal Pox", "cost": 1, "turn": "own", "phase": ["command"], "detachment": "death-lords-chosen"},
	"undying-spite": {"id": "000010144004", "name": "Undying Spite", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "death-lords-chosen"},
	"mortarions-teachings": {"id": "000010144006", "name": "Mortarion's Teachings", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "death-lords-chosen"},
	"sickening-impact": {"id": "000010144007", "name": "Sickening Impact", "cost": 1, "turn": "own", "phase": ["charge"], "detachment": "death-lords-chosen"},
	"soulrot-flux": {"id": "000010945004", "name": "Soulrot Flux", "cost": 1, "turn": "opponent", "phase": ["movement"], "detachment": "contagion-engines"},
	"bloodrust-deluge": {"id": "000010945003", "name": "Bloodrust Deluge", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "contagion-engines"},
	"fresh-vectors": {"id": "000010945002", "name": "Fresh Vectors", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "contagion-engines"},
	"aggravus-spasms": {"id": "000010949003", "name": "Aggravus Spasms", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "paragons-of-putrescence"},
	"territorial-infection": {"id": "000010949002", "name": "Territorial Infection", "cost": 1, "turn": "either", "phase": ["command"], "detachment": "paragons-of-putrescence"},
	"simultaneous-contamination": {"id": "000010949004", "name": "Simultaneous Contamination", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "paragons-of-putrescence"},
}

static func _upper_keywords(keywords: Array) -> Array[String]:
	var out: Array[String] = []
	for kw: Variant in keywords:
		out.append(str(kw).strip_edges().to_upper())
	return out

static func _unit_is_death_guard(unit: Dictionary) -> bool:
	if str(unit.get("definition_id", "")).begins_with(DEFINITION_PREFIX):
		return true
	return "DEATH GUARD" in _upper_keywords(unit.get("keywords", []))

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

static func _squad_is_death_guard(state: Dictionary, squad: int) -> bool:
	for u: Dictionary in _squad_units(state, squad, false):
		if _unit_is_death_guard(u):
			return true
	return false

static func enhancement_allowed_for_unit(enhancement_id: String, identity: String, keywords: Array) -> bool:
	if not ENHANCEMENTS.has(enhancement_id):
		return false
	var upper := _upper_keywords(keywords)
	if "DEATH GUARD" not in upper or "EPIC HERO" in upper:
		return false
	var slug := identity.get_slice(":", 3) if identity.count(":") >= 3 else identity
	var target := str(ENHANCEMENTS[enhancement_id].get("target", "character"))
	match target:
		"death-guard":
			return true
		"malignant-plaguecaster":
			return slug == "malignant-plaguecaster"
		"lord-of-virulence":
			return slug == "lord-of-virulence"
		"biologus-putrifier":
			return slug == "biologus-putrifier"
		"plague-surgeon":
			return slug == "plague-surgeon"
		"lord-of-poxes":
			return slug == "lord-of-poxes"
		"noxious-blightbringer":
			return slug == "noxious-blightbringer"
		"great-unclean-one":
			return slug == "death-guard-great-unclean-one"
		"terminator":
			return "TERMINATOR" in upper
		"contagion-engine":
			return "CONTAGION ENGINE" in upper or slug in ["foetid-bloat-drone", "foetid-bloat-drone-with-heavy-blight-launcher", "death-guard-helbrute", "myphitic-blight-hauler"]
		"helbrute-or-hauler":
			return slug in ["death-guard-helbrute", "myphitic-blight-hauler"]
		"death-guard-infantry":
			return "INFANTRY" in upper and "TERMINATOR" not in upper
	return "CHARACTER" in upper

static func is_faction_player(state: Dictionary, owner: int) -> bool:
	for id_var: Variant in state.get("units", {}):
		var u: Dictionary = state.units[id_var]
		if int(u.get("owner", -1)) == owner and _unit_is_death_guard(u):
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
	state["death_guard"] = {
		"enabled": true,
		"detachments": det_map,
		"plagues": {1: "rattlejoint-ague", 2: "rattlejoint-ague"},
		"secured_objectives": {},
		"verminous_haze_squads": [],
		"active_stratagems": {},
		"miasmic_marks": {},
		"numberless_horde": {},
		"deadly_vectors": {},
		"used_once": {},
	}
	DatasheetAbilities.ensure_state(state)
	Capabilities.admit(state, "nurgles-gift", ID)
	Capabilities.admit(state, "virulent-vectorium", ID)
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
		if _squad_is_death_guard(state, sq):
			Capabilities.admit_squad(state, sq, "nurgles-gift")
			for capability: String in DATASHEET_CAPABILITIES:
				Capabilities.admit_squad(state, sq, capability)

static func enabled(state: Dictionary) -> bool:
	return state.get("death_guard", {}).get("enabled", false)

static func detachment_for(state: Dictionary, owner: int) -> String:
	return str(state.get("death_guard", {}).get("detachments", {}).get(owner, DETACHMENT_ID))

static func detachments_for(state: Dictionary, owner: int) -> Array[String]:
	if not enabled(state):
		return []
	return DetachmentStateScript.owner_detachments(state, owner, detachment_for(state, owner))

static func has_detachment(state: Dictionary, owner: int, detachment_id: String) -> bool:
	if not enabled(state):
		return false
	return DetachmentStateScript.has_detachment(state, owner, detachment_id, detachment_for(state, owner))

static func select_plague(state: Dictionary, owner: int, plague: String) -> Dictionary:
	if not enabled(state) or plague not in PLAGUES:
		return {"error": "Invalid Death Guard plague: %s" % plague}
	state.death_guard.plagues[owner] = plague
	return {"ok": true, "plague": plague}

static func contagion_range_inches(state: Dictionary, owner: int) -> float:
	var round_num := int(state.get("round", 1))
	var base := 3.0 if round_num <= 1 else (6.0 if round_num == 2 else 9.0)
	base += DatasheetAbilities.contagion_range_bonus(state, owner)
	if bool(state.death_guard.get("active_stratagems", {}).get("plaguesurge_%d" % owner, false)):
		base += 3.0
	return minf(12.0, base)

static func contagion_range_for_source(state: Dictionary, owner: int, source: Dictionary) -> float:
	var rng := contagion_range_inches(state, owner)
	if has_detachment(state, owner, "paragons-of-putrescence") and "CHARACTER" in _upper_keywords(source.get("keywords", [])):
		rng += 3.0
	if has_detachment(state, owner, "tallyband-summoners") and _near_plague_legions(state, owner, source):
		rng += 3.0
	return minf(12.0, rng)

static func squad_is_afflicted(state: Dictionary, squad: int) -> bool:
	if DatasheetAbilities.is_marked_afflicted(state, squad) or _miasmic_marked(state, squad):
		return true
	if not enabled(state):
		return false
	var target_owner := _squad_owner(state, squad)
	var dg_owner := 2 if target_owner == 1 else 1
	if not is_faction_player(state, dg_owner):
		return false
	var targets := _squad_units(state, squad, true)
	if targets.is_empty():
		return false
	for tgt: Dictionary in targets:
		var target_position: Vector2 = tgt.get("position", Vector2.ZERO)
		for id_var: Variant in state.get("units", {}):
			var u: Dictionary = state.units[id_var]
			if int(u.get("owner", -1)) == dg_owner and int(u.get("wounds", 0)) > 0 and (_unit_is_death_guard(u) or _plague_legions_has_gift(state, dg_owner, u)):
				var rng := contagion_range_for_source(state, dg_owner, u)
				var source_position: Vector2 = u.get("position", Vector2.ZERO)
				if target_position.distance_to(source_position) <= rng + float(tgt.get("base_radius_inches", 0.5)) + float(u.get("base_radius_inches", 0.5)):
					return true
		if has_detachment(state, dg_owner, DETACHMENT_ID):
			for obj: Dictionary in state.get("mission", {}).get("objectives", []):
				if obj is Dictionary and obj.has("kind") and int(obj.get("controller", -1)) == dg_owner and Objectives.in_range(tgt, obj):
					return true
	return false

static func active_plague_for(state: Dictionary, squad: int) -> String:
	if not squad_is_afflicted(state, squad):
		return ""
	var dg_owner := 2 if _squad_owner(state, squad) == 1 else 1
	return str(state.death_guard.get("plagues", {}).get(dg_owner, "rattlejoint-ague"))

static func start_battle_round(state: Dictionary) -> void:
	if not enabled(state):
		return
	DatasheetAbilities.start_battle_round(state)

static func end_command(state: Dictionary) -> void:
	if not enabled(state):
		return
	DatasheetAbilities.end_command(state)
	var active := int(state.get("active", -1))
	if not has_detachment(state, active, DETACHMENT_ID):
		return
	for obj: Dictionary in state.get("mission", {}).get("objectives", []):
		if int(obj.get("controller", -1)) == active:
			obj["secured"] = active

static func end_turn(state: Dictionary) -> void:
	if not enabled(state):
		return
	DatasheetAbilities.end_turn(state)
	var active := int(state.get("active", -1))
	var active_strats: Dictionary = state.death_guard.get("active_stratagems", {})
	for k: Variant in active_strats.keys():
		if k is int and _squad_owner(state, int(k)) == active:
			active_strats.erase(k)

static func feels_no_pain_for_unit(state: Dictionary, unit: Dictionary) -> Array:
	var result: Array = []
	if enabled(state) and _unit_is_death_guard(unit) and str(unit.get("enhancement_id", "")) == "revolting-regeneration":
		result.append({"target": 5, "against": "any"})
	for entry: Variant in DatasheetAbilities.feels_no_pain_for_unit(state, unit):
		if entry not in result:
			result.append(entry)
	return result

static func move_penalty(state: Dictionary, squad: int) -> float:
	var penalty := 1.0 if active_plague_for(state, squad) == "scabrous-soulrot" else 0.0
	return penalty + DatasheetAbilities.move_penalty(state, squad)

static func defender_hit_modifier(state: Dictionary, target_squad: int, melee: bool) -> int:
	return DatasheetAbilities.defender_hit_modifier(state, target_squad, melee)

static func hit_bonus(state: Dictionary, squad: int, model_id: int, target_squad: int, melee: bool) -> int:
	var modifier := DatasheetAbilities.hit_bonus(state, squad, model_id, target_squad, melee)
	if melee and active_plague_for(state, squad) == "skullsquirm-blight":
		modifier -= 1
	return modifier

static func unit_has_stealth(state: Dictionary, target_squad: int) -> bool:
	return DatasheetAbilities.unit_has_stealth(state, target_squad)

static func unit_has_cover(state: Dictionary, target_squad: int) -> bool:
	return DatasheetAbilities.unit_has_cover(state, target_squad)

static func ignores_cover(state: Dictionary, squad: int, target_squad: int, melee: bool) -> bool:
	if not melee and eye_of_affliction_applies(state, squad, target_squad):
		return true
	return DatasheetAbilities.ignores_cover(state, squad, target_squad, melee)

static func move_bonus(state: Dictionary, squad: int) -> float:
	var bonus := DatasheetAbilities.move_bonus(state, squad)
	if vile_vigour_applies(state, squad):
		bonus += 1.0
	return bonus

static func defender_wound_modifier(state: Dictionary, target_squad: int, strength: int, toughness: int, _melee: bool) -> int:
	var modifier := 0
	if rejuvenating_swarm_applies(state, target_squad) and strength > toughness:
		modifier -= 1
	return modifier

static func charge_modifier(state: Dictionary, squad: int) -> int:
	return DatasheetAbilities.charge_modifier(state, squad)

static func can_reroll_advance(state: Dictionary, squad: int) -> bool:
	return DatasheetAbilities.can_reroll_advance(state, squad) or vile_vigour_applies(state, squad)

static func can_reroll_charge(state: Dictionary, squad: int) -> bool:
	return DatasheetAbilities.can_reroll_charge(state, squad)

static func charge_after_advance(state: Dictionary, squad: int) -> bool:
	return DatasheetAbilities.charge_after_advance(state, squad)

static func shoot_after_fallback(state: Dictionary, squad: int) -> bool:
	return DatasheetAbilities.shoot_after_fallback(state, squad)

static func charge_after_fallback(state: Dictionary, squad: int) -> bool:
	return DatasheetAbilities.charge_after_fallback(state, squad)

static func hit_reroll(
	state: Dictionary,
	squad: int,
	model_id: int,
	target_squad: int,
	melee: bool,
	weapon_keywords: Dictionary = {}
) -> String:
	return DatasheetAbilities.hit_reroll(state, squad, model_id, target_squad, melee, weapon_keywords)

static func attacker_wound_modifier(state: Dictionary, squad: int, model_id: int, target_squad: int, melee: bool) -> int:
	return DatasheetAbilities.attacker_wound_modifier(state, squad, model_id, target_squad, melee)

static func free_damage_reroll(state: Dictionary, model_id: int, target_squad: int, melee: bool) -> bool:
	return DatasheetAbilities.free_damage_reroll(state, model_id, target_squad, melee)

static func leadership_override(state: Dictionary, squad: int, base_ld: int) -> int:
	var result := DatasheetAbilities.leadership_override(state, squad, base_ld)
	if witherbone_pipes_applies(state, squad):
		result = maxi(1, result - 1)
	return result

static func oc_bonus(state: Dictionary, model_id: int) -> int:
	var bonus := DatasheetAbilities.oc_bonus(state, model_id)
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return bonus
	var unit: Dictionary = state.units[model_id]
	if witherbone_pipes_applies(state, int(unit.get("squad", -1))):
		bonus += 1
	return bonus

static func ignores_bs_modifiers(state: Dictionary, squad: int, melee: bool) -> bool:
	return DatasheetAbilities.ignores_bs_modifiers(state, squad, melee)

static func target_blocked(state: Dictionary, squad: int, target_squad: int, melee: bool, phase: String) -> bool:
	return DatasheetAbilities.target_blocked(state, squad, target_squad, melee, phase)

static func stratagem_cp_discount(state: Dictionary, player: int, squad: int, stratagem_id: String = "") -> int:
	var discount := DatasheetAbilities.stratagem_cp_discount(state, player, squad, stratagem_id)
	if discount > 0:
		return discount
	return shriekworm_overwatch_discount(state, player, squad, stratagem_id)

static func consume_stratagem_cp_discount(state: Dictionary, player: int, squad: int, stratagem_id: String = "") -> void:
	DatasheetAbilities.consume_stratagem_cp_discount(state, player, squad, stratagem_id)
	if shriekworm_overwatch_discount(state, player, squad, stratagem_id) > 0:
		consume_shriekworm(state, player)

static func melee_attack_bonus(state: Dictionary, model_id: int, _weapon: Variant) -> int:
	if not enabled(state):
		return 0
	var u: Dictionary = state.get("units", {}).get(model_id, {})
	var bonus := 1 if str(u.get("enhancement_id", "")) == "furnace-of-plagues" else 0
	bonus += fell_harvester_bonus(state, int(u.get("squad", -1)))
	return bonus

static func apply_weapon_bonuses(state: Dictionary, squad: int, model_id: int, target_squad: int, melee: bool, profile: Dictionary) -> void:
	if not enabled(state):
		return
	var u: Dictionary = state.get("units", {}).get(model_id, {})
	var kws: Dictionary = profile.get("keywords", {})
	if melee and str(u.get("enhancement_id", "")) == "furnace-of-plagues":
		if profile.get("strength") is int:
			profile["strength"] = int(profile.get("strength", 1)) + 1
		kws["devastating-wounds"] = true
	# Contagion Engines: Warped and Rusted Animus grants Assault to ranged attacks.
	if not melee and warped_rusted_animus_assault(state, u):
		kws["assault"] = true
	# Bilemaw Blight and Sorrowsyphon modify the Plague Wind profile.
	if not melee:
		profile["range_inches"] = float(profile.get("range_inches", 0.0)) + bilemaw_blight_range_bonus(state, squad, profile)
		if profile.get("damage") is int:
			profile["damage"] = int(profile.get("damage", 1)) + sorrowsyphon_damage_bonus(state, squad, profile)
		if eye_of_affliction_applies(state, squad, target_squad):
			kws["ignores-cover"] = true
	profile["keywords"] = kws
	DatasheetAbilities.apply_weapon_bonuses(state, squad, model_id, target_squad, melee, profile)

static func _squad_is_plague_marines(state: Dictionary, squad: int) -> bool:
	for u: Dictionary in _squad_units(state, squad, false):
		var def_id := str(u.get("definition_id", ""))
		if def_id.ends_with(":plague-marines") or "PLAGUE MARINES" in _upper_keywords(u.get("keywords", [])):
			return true
	return false

static func select_verminous_haze_units(state: Dictionary, owner: int, squads: Array) -> Dictionary:
	if not enabled(state) or not has_detachment(state, owner, "flyblown-host"):
		return {"error": "Verminous Haze requires the Flyblown Host detachment."}
	if squads.size() > 2:
		return {"error": "Verminous Haze can select at most 2 Plague Marines units."}
	var chosen: Array = state.death_guard.get("verminous_haze_squads", []).duplicate()
	for sq_var: Variant in squads:
		var sq := int(sq_var)
		if _squad_owner(state, sq) != owner or not _squad_is_plague_marines(state, sq):
			return {"error": "Verminous Haze can only select friendly Plague Marines units."}
		if sq not in chosen:
			chosen.append(sq)
	state.death_guard["verminous_haze_squads"] = chosen
	return {"ok": true, "squads": chosen.duplicate()}

static func has_infiltrators_override(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	if not has_detachment(state, _squad_owner(state, squad), "flyblown-host"):
		return false
	return squad in state.death_guard.get("verminous_haze_squads", [])

static func wound_reroll(state: Dictionary, squad: int, model_id: int, target_squad: int, melee: bool) -> String:
	if not enabled(state):
		return "none"
	var mode := "none"
	for u: Dictionary in _squad_units(state, squad, true):
		if str(u.get("enhancement_id", "")) == "insectile-murmuration" and squad_is_afflicted(state, target_squad):
			mode = "ones"
	var extra := DatasheetAbilities.wound_reroll(state, squad, model_id, target_squad, melee)
	if extra == "all":
		return "all"
	if extra == "ones":
		mode = "ones"
	return mode

static func damage_reduction(state: Dictionary, model_id: int, _damage_kind: String) -> int:
	if not enabled(state):
		return 0
	var u: Dictionary = state.get("units", {}).get(model_id, {})
	var sq := int(u.get("squad", -1))
	if state.death_guard.get("active_stratagems", {}).get(sq, {}).has("disgustingly-resilient"):
		return 1
	return 0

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

static func _starting_strength(state: Dictionary, squad: int) -> int:
	var all_units := _squad_units(state, squad, false)
	return maxi(all_units.size(), int(state.get("squads", {}).get(squad, {}).get("starting_strength", all_units.size())))

static func _below_starting_strength(state: Dictionary, squad: int) -> bool:
	var living := _squad_units(state, squad, true)
	if living.is_empty():
		return false
	var starting := _starting_strength(state, squad)
	if starting == 1 and living.size() == 1:
		var only: Dictionary = living[0]
		return int(only.get("wounds", 0)) < int(only.get("max_wounds", only.get("wounds", 0)))
	return living.size() < starting

static func _below_half_strength(state: Dictionary, squad: int) -> bool:
	var living := _squad_units(state, squad, true)
	if living.is_empty():
		return false
	var starting := _starting_strength(state, squad)
	if starting == 1 and living.size() == 1:
		var only: Dictionary = living[0]
		var maximum := maxi(1, int(only.get("max_wounds", only.get("wounds", 1))))
		return int(only.get("wounds", 0)) * 2 < maximum
	return living.size() * 2 < starting

static func _near_plague_legions(state: Dictionary, owner: int, source: Dictionary) -> bool:
	var source_position: Vector2 = source.get("position", Vector2.ZERO)
	for unit_key: Variant in state.get("units", {}):
		var other: Dictionary = state.units[unit_key]
		if int(other.get("owner", -2)) != owner or int(other.get("wounds", 0)) <= 0:
			continue
		if not _unit_has_keyword(other, "PLAGUE LEGIONS"):
			continue
		var other_position: Vector2 = other.get("position", Vector2.ZERO)
		if source_position.distance_to(other_position) <= 7.001:
			return true
	return false

static func _plague_legions_has_gift(state: Dictionary, owner: int, unit: Dictionary) -> bool:
	if not enabled(state) or not has_detachment(state, owner, "tallyband-summoners"):
		return false
	if not _unit_has_keyword(unit, "PLAGUE LEGIONS"):
		return false
	var position: Vector2 = unit.get("position", Vector2.ZERO)
	for other_key: Variant in state.get("units", {}):
		var other: Dictionary = state.units[other_key]
		if int(other.get("owner", -2)) != owner or int(other.get("wounds", 0)) <= 0:
			continue
		if not _unit_is_death_guard(other):
			continue
		var other_position: Vector2 = other.get("position", Vector2.ZERO)
		if position.distance_to(other_position) <= 7.001:
			return true
	return false

static func _battle_size_cap(state: Dictionary, incursion: int, strike_force: int, onslaught: int) -> int:
	var category := str(state.get("category", state.get("battle_size", "strike_force")))
	if category == "incursion":
		return incursion
	if category == "onslaught":
		return onslaught
	return strike_force

# --- Mortarion's Hammer: Miasmic Bombardment -----------------------------

static func select_miasmic_targets(state: Dictionary, owner: int, squads: Array) -> Dictionary:
	if not enabled(state) or not has_detachment(state, owner, "mortarions-hammer"):
		return {"error": "Miasmic Bombardment requires Mortarion's Hammer."}
	var cap := _battle_size_cap(state, 1, 2, 3)
	if squads.size() > cap:
		return {"error": "Miasmic Bombardment can select at most %d units for this battle size." % cap}
	var chosen: Array = []
	for squad_var: Variant in squads:
		var squad := int(squad_var)
		if int(state.get("squads", {}).get(squad, {}).get("owner", -1)) == owner:
			continue
		if not _over_twelve_from_army(state, owner, squad):
			continue
		chosen.append(squad)
		state.death_guard.miasmic_marks[squad] = {"battle_round": int(state.get("battle_round", 1))}
	return {"ok": true, "squads": chosen}

static func _over_twelve_from_army(state: Dictionary, owner: int, target_squad: int) -> bool:
	for unit: Dictionary in _squad_units(state, target_squad, true):
		var position: Vector2 = unit.get("position", Vector2.ZERO)
		for source_key: Variant in state.get("units", {}):
			var source: Dictionary = state.units[source_key]
			if int(source.get("owner", -2)) != owner or int(source.get("wounds", 0)) <= 0:
				continue
			var source_position: Vector2 = source.get("position", Vector2.ZERO)
			if position.distance_to(source_position) <= 12.001:
				return false
	return true

static func _miasmic_marked(state: Dictionary, squad: int) -> bool:
	var record: Variant = state.get("death_guard", {}).get("miasmic_marks", {}).get(squad, {})
	return record is Dictionary and int(record.get("battle_round", -1)) == int(state.get("battle_round", -2))

# --- Champions of Contagion: Manifold Maladies ---------------------------

static func select_manifold_plague(state: Dictionary, owner: int, plague: String) -> Dictionary:
	if not enabled(state) or not has_detachment(state, owner, "champions-of-contagion"):
		return {"error": "Manifold Maladies requires Champions of Contagion."}
	if plague not in PLAGUES:
		return {"error": "Unknown Plague: %s" % plague}
	state.death_guard.plagues[owner] = plague
	return {"ok": true, "plague": plague}

# --- Tallyband Summoners: Reverberant Rancidity --------------------------

static func plague_legions_ally_limit(category: String) -> int:
	return int({"incursion": 500, "strike_force": 1000, "onslaught": 1500}.get(category, 500))

static func plague_legions_allowed(state: Dictionary, owner: int) -> bool:
	return enabled(state) and has_detachment(state, owner, "tallyband-summoners")

static func reverberant_rancidity_applies(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	var owner := _squad_owner(state, squad)
	if not has_detachment(state, owner, "tallyband-summoners"):
		return false
	if not _squad_has_keyword(state, squad, "PLAGUE LEGIONS"):
		return false
	for unit: Dictionary in _squad_units(state, squad, true):
		var position: Vector2 = unit.get("position", Vector2.ZERO)
		for other_key: Variant in state.get("units", {}):
			var other: Dictionary = state.units[other_key]
			if int(other.get("owner", -2)) != owner or int(other.get("wounds", 0)) <= 0:
				continue
			if not _unit_is_death_guard(other):
				continue
			var other_position: Vector2 = other.get("position", Vector2.ZERO)
			if position.distance_to(other_position) <= 7.001:
				return true
	return false

# --- Shamblerot Vectorium: Numberless Horde ------------------------------

static func numberless_horde_rounds(category: String) -> Array[int]:
	if category == "incursion":
		return [2, 3]
	if category == "onslaught":
		return [2, 3, 4, 5]
	return [2, 3, 4]

static func numberless_horde_due(state: Dictionary, owner: int) -> bool:
	if not enabled(state) or not has_detachment(state, owner, "shamblerot-vectorium"):
		return false
	var round_num := int(state.get("battle_round", 1))
	if round_num not in numberless_horde_rounds(str(state.get("category", "strike_force"))):
		return false
	var key := "%d:%d" % [owner, round_num]
	return int(state.death_guard.numberless_horde.get(key, 0)) == 0

static func add_numberless_horde_unit(state: Dictionary, owner: int) -> Dictionary:
	if not numberless_horde_due(state, owner):
		return {"error": "Numberless Horde is not due for this battle round."}
	var key := "%d:%d" % [owner, int(state.get("battle_round", 1))]
	state.death_guard.numberless_horde[key] = 1
	return {"ok": true, "slug": "poxwalkers", "models": 10, "strategic_reserves": true}

static func poxwalkers_battleline(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "shamblerot-vectorium") and _squad_has_slug(state, squad, "poxwalkers")

# --- Death Lord's Chosen: Deadly Vectors --------------------------------

static func deadly_vectors_mortal_wounds(state: Dictionary, roller: Callable) -> Dictionary:
	if not enabled(state):
		return {"error": "Death Guard rules are not enabled."}
	var result: Dictionary = {}
	for squad_key: Variant in state.get("squads", {}):
		var squad := int(squad_key)
		var owner := _squad_owner(state, squad)
		if not is_faction_player(state, 2 if owner == 1 else 1):
			continue
		if not squad_is_afflicted(state, squad):
			continue
		var roll := int(roller.call()) + int(roller.call())
		if _below_half_strength(state, squad):
			roll -= 1
		if roll <= 6:
			result[squad] = clampi(ceili(float(int(roller.call())) / 2.0), 1, 3)
	return result

# --- Contagion Engines: Warped and Rusted Animus -------------------------

static func is_contagion_engine(unit: Dictionary) -> bool:
	if _unit_has_keyword(unit, "CONTAGION ENGINE"):
		return true
	var slug := str(unit.get("definition_id", "")).get_slice(":", 3)
	return slug in ["foetid-bloat-drone", "foetid-bloat-drone-with-heavy-blight-launcher", "death-guard-helbrute", "myphitic-blight-hauler"]

static func warped_rusted_animus_assault(state: Dictionary, unit: Dictionary) -> bool:
	if not enabled(state):
		return false
	return has_detachment(state, int(unit.get("owner", -1)), "contagion-engines") and is_contagion_engine(unit)

# --- Enhancement helpers -------------------------------------------------

static func eye_of_affliction_applies(state: Dictionary, squad: int, target_squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "eye-of-affliction") and squad_is_afflicted(state, target_squad)

static func bilemaw_blight_range_bonus(state: Dictionary, squad: int, profile: Dictionary) -> float:
	if not enabled(state) or not _squad_has_enhancement(state, squad, "bilemaw-blight"):
		return 0.0
	return 12.0 if "plague wind" in str(profile.get("name", "")).to_lower() else 0.0

static func sorrowsyphon_damage_bonus(state: Dictionary, squad: int, profile: Dictionary) -> int:
	if not enabled(state) or not _squad_has_enhancement(state, squad, "sorrowsyphon"):
		return 0
	return 1 if "plague wind" in str(profile.get("name", "")).to_lower() else 0

static func shriekworm_overwatch_discount(state: Dictionary, owner: int, squad: int, stratagem_id: String) -> int:
	if not enabled(state) or stratagem_id != "fire-overwatch" or not _squad_has_enhancement(state, squad, "shriekworm-familiar"):
		return 0
	var key := "shriekworm:%d:%d" % [owner, int(state.get("battle_round", 1))]
	if int(state.death_guard.used_once.get(key, 0)) > 0:
		return 0
	return 1

static func consume_shriekworm(state: Dictionary, owner: int) -> void:
	state.death_guard.used_once["shriekworm:%d:%d" % [owner, int(state.get("battle_round", 1))]] = 1

static func vile_vigour_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "vile-vigour")

static func fell_harvester_bonus(state: Dictionary, squad: int) -> int:
	return 2 if enabled(state) and _squad_has_enhancement(state, squad, "fell-harvester") else 0

static func witherbone_pipes_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "witherbone-pipes")

static func rejuvenating_swarm_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "rejuvenating-swarm")

static func beckoning_blight_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "beckoning-blight")

static func warprot_talisman_available(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "warprot-talisman")

static func helm_of_the_fly_king_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "helm-of-the-fly-king")

static func parasitic_woe_reaper_heal(state: Dictionary, squad: int, roller: Callable) -> int:
	if not enabled(state) or not _squad_has_enhancement(state, squad, "parasitic-woe-reaper"):
		return 0
	return clampi(ceili(float(int(roller.call())) / 2.0), 1, 3)

static func lancet_of_the_worldsore_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "lancet-of-the-worldsore")

static func tendrilous_emissions_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "tendrilous-emissions")

static func entropic_knell_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "entropic-knell")

static func final_ingredient_available(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "final-ingredient")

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
	if not state.get("death_guard", null) is Dictionary:
		state["death_guard"] = {}
	var bucket: Dictionary = state["death_guard"]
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
	state["death_guard"] = bucket
	return {"error": "", "cost_paid": cost, "stratagem": stratagem_id, "squad": squad}


# --- Unified dispatcher interactive hooks (Milestone B completion) ---

static func interactive_actions(state: Dictionary, player: int) -> Array:
	var out: Array = []
	if not enabled(state):
		return out
	var squad_ids: Array = state.get("squads", {}).keys()
	squad_ids.sort()
	var first_model_by_squad: Dictionary = {}
	for unit_var: Variant in state.get("units", {}).keys():
		var model := int(unit_var)
		var unit: Dictionary = state.units[model]
		var u_squad := int(unit.get("squad", -1))
		if int(unit.get("wounds", 0)) > 0 and bool(unit.get("on_battlefield", true)) and not first_model_by_squad.has(u_squad):
			first_model_by_squad[u_squad] = model
	for squad_var: Variant in squad_ids:
		if out.size() >= 12:
			break
		var squad := int(squad_var)
		if int(state.squads[squad].get("owner", -1)) != player or not first_model_by_squad.has(squad):
			continue
		var first_model: int = first_model_by_squad[squad]
		out.append({"action_id": "blinding-spray", "label": "Blinding Spray", "cp_cost": 0, "capability_id": "blinding-spray", "squad": squad, "params": {"model_id": first_model}, "summary": "Spray blinding filth from this unit."})
		for trigger: Array in [["inflamed-infections", "Inflamed Infections"], ["blight-bombardment", "Blight Bombardment"], ["virulent-blessing", "Virulent Blessing"]]:
			if out.size() >= 12:
				break
			out.append({"action_id": str(trigger[0]), "label": str(trigger[1]), "cp_cost": 0, "capability_id": str(trigger[0]), "squad": squad, "summary": "Activate %s for this unit." % str(trigger[1])})
	return out


static func execute_interactive_action(state: Dictionary, player: int, action_id: String, squad: int = -1, target_squad: int = -1, params: Dictionary = {}, roller: Callable = Callable()) -> Dictionary:
	match action_id:
		"blinding-spray":
			return DatasheetAbilities.activate_blinding_spray(state, squad, int(params.get("model_id", -1)))
		"inflamed-infections":
			return DatasheetAbilities.activate_inflamed_infections(state, squad, target_squad)
		"blight-bombardment":
			return DatasheetAbilities.activate_blight_bombardment(state, squad, target_squad)
		"virulent-blessing":
			return DatasheetAbilities.activate_virulent_blessing(state, squad, target_squad)
	return {"error": "Unknown Death Guard interactive action: " + action_id}

# --- Stratagem combat-effect table (Milestone C follow-up) ---
# Generated from verified Wahapedia 11e card texts (live pages, Oct 2026 books;
# see docs/verification/three-points-roadmap.md). Consumed by StratagemEffects.
const STRATAGEM_EFFECTS := {
	"blessings-of-filth": {"crit_threshold": 5},
	"blighted-land": {"duration": "turn"},
	"clutching-corruption": {"hit_reroll": "all"},
	"creeping-blight": {"hit_reroll": "all", "wound_reroll": "all"},
	"deaths-heads": {"duration": "turn"},
	"disgustingly-resilient": {"damage_reduction": 1},
	"drawn-to-despair": {"hit_reroll": "all"},
	"eye-of-the-swarm": {"duration": "battle"},
	"font-of-filth": {"keywords": ["assault"], "ranged_only": true},
	"gnawing-hunger": {"attacks_modifier": 1, "melee_only": true, "duration": "turn"},
	"grim-reapers": {"hit_reroll": "all"},
	"malignance-magnified": {"hit_reroll": "all", "wound_reroll": "all"},
	"mortarions-teachings": {"keywords": ["assault", "heavy"], "ranged_only": true},
	"plaguesurge": {"duration": "turn"},
	"putrid-detonation": {"duration": "turn"},
	"signal-pox": {"duration": "turn"},
	"simultaneous-contamination": {"fnp": 5, "damage_reduction": 1, "wound_modifier_against": -1, "duration": "battle"},
	"smeared-with-filth": {"duration": "battle"},
	"territorial-infection": {"duration": "turn"},
}

const STRATAGEM_FLAGS := {
	"eyestinger-storm": {"battleshock_enemy": true, "battleshock_range": 12},
	"shambling-wall": {"move_bonus": 1, "battleshock_enemy": true, "battleshock_range": 18},
	"shock-and-horror": {"battleshock_enemy": true, "battleshock_range": 12, "battleshock_modifier": -1},
	"simultaneous-contamination": {"move_bonus": 1, "duration": "turn"},
}

const STRATAGEM_IMMEDIATES := {
	"leechspore-eruption": {"heal": "1"},
	"persistent-pests": {"return_unit_reserves": true, "once_per_battle": true},
	"shambling-wall": {"redeploy_reserves": true},
}
