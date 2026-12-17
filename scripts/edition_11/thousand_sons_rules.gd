extends RefCounted
## Thousand Sons (000000027) faction rules: Cabal of Sorcerers (000008424),
## Grand Coven (000001061: Kindred Sorcery 000010192), Enhancements, and Stratagems.

const Capabilities = preload("res://scripts/edition_11/capabilities.gd")
const EffectDescriptorEngine = preload("res://scripts/edition_11/effect_descriptor_engine.gd")
const RandomStat = preload("res://scripts/edition_11/random_characteristic.gd")
const DatasheetAbilities = preload("res://scripts/edition_11/thousand_sons_unit_abilities.gd")
const DetachmentStateScript = preload("res://scripts/edition_11/detachment_state.gd")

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
	"changehost-of-deceit": {"id": "changehost-of-deceit", "source_id": "000001062", "name": "Changehost of Deceit", "dp": 2, "force_dispositions": ["reconnaissance"], "ability_id": "000010196", "ability_name": "Infernal Pacts", "supported": true},
	"warpmeld-pact": {"id": "warpmeld-pact", "source_id": "000001063", "name": "Warpmeld Pact", "dp": 2, "force_dispositions": ["purge-the-foe"], "ability_id": "000010200", "ability_name": "Warpmeld Sacrifice", "supported": true},
	"rubricae-phalanx": {"id": "rubricae-phalanx", "source_id": "000001064", "name": "Rubricae Phalanx", "dp": 3, "force_dispositions": ["priority-assets", "take-and-hold"], "ability_id": "000010204", "ability_name": "All is Dust", "supported": true},
	"warpforged-cabal": {"id": "warpforged-cabal", "source_id": "000001065", "name": "Warpforged Cabal", "dp": 2, "force_dispositions": ["priority-assets"], "ability_id": "000010208", "ability_name": "Warpfire Infusion", "supported": true},
	"ritual-of-regeneration": {"id": "ritual-of-regeneration", "source_id": "000001170", "name": "Ritual of Regeneration", "dp": 1, "force_dispositions": ["take-and-hold"], "ability_id": "000010963", "ability_name": "Sorcerous Invigoration", "supported": true},
	"sekhetar-cohort": {"id": "sekhetar-cohort", "source_id": "000001171", "name": "Sekhetar Cohort", "dp": 1, "force_dispositions": ["disruption"], "ability_id": "000010967", "ability_name": "Ensorcelled Animus", "supported": true},
	"servants-of-change": {"id": "servants-of-change", "source_id": "000001172", "name": "Servants of Change", "dp": 1, "force_dispositions": ["reconnaissance"], "ability_id": "000010971", "ability_name": "All-Seeing Mutant Hordes", "supported": true, "mutant_tag": true},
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
	"nethershriek-mind-eater": {"id": "000010197002", "name": "Nethershriek Mind-eater", "cost": 10, "detachment": "changehost-of-deceit", "target": "ts-or-lord-of-change"},
	"diabolic-savant": {"id": "000010197003", "name": "Diabolic Savant", "cost": 20, "detachment": "changehost-of-deceit", "target": "ts-infantry"},
	"duplicitous-malediction": {"id": "000010197004", "name": "Duplicitous Malediction", "cost": 15, "detachment": "changehost-of-deceit", "target": "ts-or-lord-of-change"},
	"tome-of-true-names": {"id": "000010197005", "name": "Tome of True Names", "cost": 20, "detachment": "changehost-of-deceit", "target": "ts-infantry"},
	"warpmeld-dagger": {"id": "000010201002", "name": "Warpmeld Dagger", "cost": 10, "detachment": "warpmeld-pact", "target": "tzaangor-shaman"},
	"diamond-of-distortion": {"id": "000010201003", "name": "Diamond of Distortion", "cost": 20, "detachment": "warpmeld-pact", "target": "tzaangor-shaman"},
	"bray-lord": {"id": "000010201004", "name": "Bray Lord", "cost": 15, "detachment": "warpmeld-pact", "target": "sorcerer-or-infernal-master"},
	"flowing-flesh": {"id": "000010201005", "name": "Flowing Flesh", "cost": 10, "detachment": "warpmeld-pact", "target": "tzaangor-shaman"},
	"risen-rubricae": {"id": "000010205002", "name": "Risen Rubricae", "cost": 30, "detachment": "rubricae-phalanx", "target": "thousand-sons"},
	"arcane-thralls": {"id": "000010205003", "name": "Arcane Thralls (Aura)", "cost": 5, "detachment": "rubricae-phalanx", "target": "thousand-sons"},
	"lord-of-the-rubricae": {"id": "000010205004", "name": "Lord of the Rubricae", "cost": 15, "detachment": "rubricae-phalanx", "target": "thousand-sons"},
	"the-stave-abominus": {"id": "000010205005", "name": "The Stave Abominus", "cost": 20, "detachment": "rubricae-phalanx", "target": "ts-infantry"},
	"warp-syphon": {"id": "000010209002", "name": "Warp Syphon", "cost": 5, "detachment": "warpforged-cabal", "target": "thousand-sons"},
	"the-perplexing-cloak": {"id": "000010209003", "name": "The Perplexing Cloak", "cost": 20, "detachment": "warpforged-cabal", "target": "ts-infantry"},
	"biomechanical-mutation": {"id": "000010209004", "name": "Biomechanical Mutation", "cost": 15, "detachment": "warpforged-cabal", "target": "thousand-sons"},
	"warp-cursed-runemaster": {"id": "000010209005", "name": "Warp-cursed Runemaster", "cost": 10, "detachment": "warpforged-cabal", "target": "thousand-sons"},
	"eruption-of-vitality": {"id": "000010964002", "name": "Eruption of Vitality", "cost": 35, "detachment": "ritual-of-regeneration", "target": "ts-psyker"},
	"curse-of-life": {"id": "000010964003", "name": "Curse of Life", "cost": 20, "detachment": "ritual-of-regeneration", "target": "ts-psyker"},
	"walking-rampart": {"id": "000010968002", "name": "Walking Rampart", "cost": 30, "detachment": "sekhetar-cohort", "target": "sorcerer-or-exalted"},
	"occulus-infernum": {"id": "000010968003", "name": "Occulus Infernum", "cost": 20, "detachment": "sekhetar-cohort", "target": "sorcerer-or-exalted"},
	"unravelled-fates": {"id": "000010972002", "name": "Unravelled Fates", "cost": 15, "detachment": "servants-of-change", "target": "tzaangor-shaman"},
	"thicket-of-bladed-bone": {"id": "000010972003", "name": "Thicket of Bladed Bone", "cost": 10, "detachment": "servants-of-change", "target": "spawn"},
}

const ENHANCEMENT_ELIGIBLE_SLUGS: Array[String] = []

const SUPPORTED_DETACHMENT_CAPABILITIES: Array[String] = [
	"grand-coven", "hexwarp-thrallband", "changehost-of-deceit", "warpmeld-pact",
	"rubricae-phalanx", "warpforged-cabal", "ritual-of-regeneration", "sekhetar-cohort",
	"servants-of-change",
]

## Datasheet unit abilities implemented by thousand_sons_unit_abilities.gd.
const DATASHEET_CAPABILITIES: Array[String] = [
	"empyric-guidance", "twisted-sorceries", "marked-by-fate", "bringers-of-change", "icon-of-flame",
	"terrifying-assault", "devoted-to-destruction", "sorcerous-support", "regenerating-monstrosities", "flame-wreathed",
	"assault-ramp", "ensorcelled-destruction", "siege-shield", "blazing-salvoes", "snarling-protector",
	"scuttling-walker", "destroyer-of-futures", "unearthly-power", "lord-of-the-planet-of-the-sorcerers", "impossible-form",
	"treason-of-tzeentch", "time-flux", "supreme-commander", "scryer-of-fates", "arch-sorcerer-of-tzeentch",
	"arcane-shield", "rebind-rubricae", "ambushing-hunters", "brayhorn", "herd-banner",
	"rites-of-coalescence", "servile-pawns", "spirit-snare", "glamour-of-tzeentch", "bestial-prophet",
	"sacrificial-blessing", "prophesied-doom", "mutating-vortex", "immaterial-flare", "malefic-maelstrom",
	"glimpse-of-eternity", "ensorcelled-annihilation", "illusions-of-tzeentch", "binding-tendrils", "hunter-of-souls",
	"aetherstride", "prophetic-sentinels", "malign-trickery", "one-head-looks-forward", "one-head-looks-back",
	"daemon-lord-of-tzeentch", "master-of-magicks", "bounding-leaps", "slashing-dive", "split",
	"daemonic-icon", "instrument-of-chaos", "exploding-horrors", "horrors-are-pink-horrors-are-blue-whereonce-there-was-one-now-there-are-two", "sullen-malevolence",
	"cabal-of-sorcerers",
]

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
	"sulphurous-veil": {"id": "000010198002", "name": "Sulphurous Veil", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "changehost-of-deceit"},
	"deceptive-glamour": {"id": "000010198003", "name": "Deceptive Glamour", "cost": 2, "turn": "either", "phase": ["fight"], "detachment": "changehost-of-deceit"},
	"chronosorcerous-bleed": {"id": "000010198006", "name": "Chronosorcerous Bleed", "cost": 1, "turn": "opponent", "phase": ["charge"], "detachment": "changehost-of-deceit"},
	"ethereal-phantasm": {"id": "000010198004", "name": "Ethereal Phantasm", "cost": 1, "turn": "opponent", "phase": ["movement"], "detachment": "changehost-of-deceit"},
	"fractal-disjunction": {"id": "000010198005", "name": "Fractal Disjunction", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": "changehost-of-deceit"},
	"glimmershift-portal": {"id": "000010198007", "name": "Glimmershift Portal", "cost": 1, "turn": "opponent", "phase": ["fight"], "detachment": "changehost-of-deceit"},
	"gift-of-change": {"id": "000010202002", "name": "Gift of Change", "cost": 1, "turn": "either", "phase": ["any"], "detachment": "warpmeld-pact"},
	"deranged-ferocity": {"id": "000010202004", "name": "Deranged Ferocity", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "warpmeld-pact"},
	"blessed-transmutations": {"id": "000010202005", "name": "Blessed Transmutations", "cost": 1, "turn": "own", "phase": ["command"], "detachment": "warpmeld-pact"},
	"touched-by-tzeentch": {"id": "000010202006", "name": "Touched by Tzeentch", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "warpmeld-pact"},
	"twisted-mirage": {"id": "000010202007", "name": "Twisted Mirage", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "warpmeld-pact"},
	"warped-vicissitude": {"id": "000010202003", "name": "Warped Vicissitude", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "warpmeld-pact"},
	"unwavering-phalanx": {"id": "000010206007", "name": "Unwavering Phalanx", "cost": 1, "turn": "opponent", "phase": ["charge"], "detachment": "rubricae-phalanx"},
	"revenge-of-the-rubricae": {"id": "000010206005", "name": "Revenge of the Rubricae", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": "rubricae-phalanx"},
	"implacable-guardians": {"id": "000010206006", "name": "Implacable Guardians", "cost": 2, "turn": "opponent", "phase": ["shooting"], "detachment": "rubricae-phalanx"},
	"inexorable-advance": {"id": "000010206003", "name": "Inexorable Advance", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "rubricae-phalanx"},
	"ardent-automata": {"id": "000010206002", "name": "Ardent Automata", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "rubricae-phalanx"},
	"infernal-fusillade": {"id": "000010206004", "name": "Infernal Fusillade", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "rubricae-phalanx"},
	"ensorcelled-infusion": {"id": "000010210006", "name": "Ensorcelled Infusion", "cost": 2, "turn": "own", "phase": ["shooting"], "detachment": "warpforged-cabal"},
	"hex-marked-armour": {"id": "000010210002", "name": "Hex-marked Armour", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "warpforged-cabal"},
	"mutate-landscape": {"id": "000010210003", "name": "Mutate Landscape", "cost": 1, "turn": "own", "phase": ["command"], "detachment": "warpforged-cabal"},
	"malevolent-animus": {"id": "000010210005", "name": "Malevolent Animus", "cost": 1, "turn": "own", "phase": ["command"], "detachment": "warpforged-cabal"},
	"cyberspirit-machinations": {"id": "000010210004", "name": "Cyberspirit Machinations", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "warpforged-cabal"},
	"warpflame-gargoyles": {"id": "000010210007", "name": "Warpflame Gargoyles", "cost": 1, "turn": "opponent", "phase": ["charge"], "detachment": "warpforged-cabal"},
	"multitudinous-limbs": {"id": "000010965004", "name": "Multitudinous Limbs", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "ritual-of-regeneration"},
	"relentless-rebirth": {"id": "000010965002", "name": "Relentless Rebirth", "cost": 1, "turn": "either", "phase": ["any"], "detachment": "ritual-of-regeneration"},
	"mutagenic-magicks": {"id": "000010965003", "name": "Mutagenic Magicks", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "ritual-of-regeneration"},
	"ectoplasmic-extrusion": {"id": "000010969003", "name": "Ectoplasmic Extrusion", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "sekhetar-cohort"},
	"arcane-venting": {"id": "000010969002", "name": "Arcane Venting", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "sekhetar-cohort"},
	"warp-fields": {"id": "000010969004", "name": "Warp Fields", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": "sekhetar-cohort"},
	"the-land-writhes": {"id": "000010973004", "name": "The Land Writhes", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "servants-of-change"},
	"temporal-instability": {"id": "000010973003", "name": "Temporal Instability", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "servants-of-change"},
	"prismatic-displacement": {"id": "000010973002", "name": "Prismatic Displacement", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "servants-of-change"},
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
	if "EPIC HERO" in upper_kw:
		return false
	var slug := _slug_of(identity)
	if enhancement_id == "incandaeum":
		return slug == "exalted-sorcerer"
	var target := str(ENHANCEMENTS[enhancement_id].get("target", ""))
	match target:
		"ts-or-lord-of-change":
			return "THOUSAND SONS" in upper_kw or slug == "thousand-sons-lord-of-change"
		"ts-infantry":
			return "THOUSAND SONS" in upper_kw and "INFANTRY" in upper_kw
		"tzaangor-shaman":
			return slug == "tzaangor-shaman"
		"sorcerer-or-infernal-master":
			return slug in ["thousand-sons-sorcerer", "infernal-master"]
		"thousand-sons":
			return "THOUSAND SONS" in upper_kw
		"ts-psyker":
			return "THOUSAND SONS" in upper_kw and "PSYKER" in upper_kw and "MONSTER" not in upper_kw
		"sorcerer-or-exalted":
			return slug in ["thousand-sons-sorcerer", "exalted-sorcerer"]
		"spawn":
			return slug == "thousand-sons-chaos-spawn"
	if "THOUSAND SONS" not in upper_kw or "CHARACTER" not in upper_kw:
		return false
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
	state["thousand_sons"] = {
		"enabled": true,
		"detachments": det_map,
		"active_kindred": {},
		"used_kindred": {1: [], 2: []},
		"active_ritual_targets": {},
		"manifested_this_turn": {},
		"flow_of_magic_override": {},
		"infernal_pacts": {},
		"warpmeld": {},
		"sorcerous_invigoration": {},
		"used_once": {},
	}
	DatasheetAbilities.ensure_state(state)
	Capabilities.admit(state, "cabal-of-sorcerers", ID)
	Capabilities.admit(state, "grand-coven", ID)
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
		if _squad_is_tsons(state, sq):
			Capabilities.admit_squad(state, sq, "cabal-of-sorcerers")
			for capability: String in DATASHEET_CAPABILITIES:
				Capabilities.admit_squad(state, sq, capability)

static func enabled(state: Dictionary) -> bool:
	return state.get("thousand_sons", {}).get("enabled", false)

static func detachment_for(state: Dictionary, owner: int) -> String:
	return str(state.get("thousand_sons", {}).get("detachments", {}).get(owner, DETACHMENT_ID))

static func detachments_for(state: Dictionary, owner: int) -> Array[String]:
	if not enabled(state):
		return []
	return DetachmentStateScript.owner_detachments(state, owner, detachment_for(state, owner))

static func has_detachment(state: Dictionary, owner: int, detachment_id: String) -> bool:
	if not enabled(state):
		return false
	return DetachmentStateScript.has_detachment(state, owner, detachment_id, detachment_for(state, owner))

static func start_command(state: Dictionary) -> void:
	if not enabled(state):
		return
	var active := int(state.get("active", -1))
	state.thousand_sons.active_kindred.erase(active)
	state.thousand_sons.manifested_this_turn.erase(active)
	state.thousand_sons.active_ritual_targets.erase(active)

static func start_battle_round(state: Dictionary) -> void:
	if not enabled(state):
		return
	DatasheetAbilities.start_battle_round(state)

static func end_turn(state: Dictionary) -> void:
	if not enabled(state):
		return
	var active := int(state.get("active", -1))
	state.thousand_sons.active_ritual_targets.erase(active)
	DatasheetAbilities.end_turn(state)

static func select_kindred_sorcery(state: Dictionary, owner: int, doctrine: String) -> Dictionary:
	if not enabled(state) or not has_detachment(state, owner, DETACHMENT_ID):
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
	return DatasheetAbilities.hit_reroll(state, squad, _model_id, target_squad, _melee, _weapon_keywords)

static func wound_reroll(state: Dictionary, squad: int, model_id: int, _target_squad: int, _melee: bool) -> String:
	if not enabled(state) or not _squad_is_tsons(state, squad):
		return "none"
	if has_detachment(state, _squad_owner(state, squad), "hexwarp-thrallband") \
			and not EffectDescriptorEngine.is_authoritative("flow-wound-reroll"):
		if _model_has_psychic(state, squad, model_id) and not in_flow_of_magic(state, squad):
			return "ones"
	return DatasheetAbilities.wound_reroll(state, squad, model_id, _target_squad, _melee)

static func attacker_wound_modifier(state: Dictionary, squad: int, model_id: int, _target_squad: int, _melee: bool) -> int:
	if not enabled(state) or not _squad_is_tsons(state, squad):
		return 0
	if has_detachment(state, _squad_owner(state, squad), "hexwarp-thrallband") \
			and not EffectDescriptorEngine.is_authoritative("flow-wound-bonus"):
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
	# Sekhetar Cohort: Ensorcelled Animus makes Sekhetar Robots attacks Psychic.
	if sekhetar_attacks_psychic(state, squad):
		kws["psychic"] = true
	# Servants of Change: Thicket of Bladed Bone.
	if melee and _squad_has_enhancement(state, squad, "thicket-of-bladed-bone"):
		profile["ap"] = int(profile.get("ap", 0)) - 1
		kws["cleave"] = maxi(1, int(kws.get("cleave", 0)))
	# Rubricae Phalanx: The Stave Abominus.
	if melee and _squad_has_enhancement(state, squad, "the-stave-abominus"):
		kws["sustained-hits-d3"] = true
		kws["devastating-wounds"] = true
	profile["keywords"] = kws
	DatasheetAbilities.apply_weapon_bonuses(state, squad, model_id, target_squad, melee, profile)

static func hit_bonus(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool) -> int:
	var bonus := DatasheetAbilities.hit_bonus(state, squad, model, target_squad, melee)
	if lord_of_the_rubricae_applies(state, squad) and _squad_has_keyword(state, squad, "RUBRICAE"):
		bonus += 1
	return bonus

static func defender_hit_modifier(state: Dictionary, target_squad: int, melee: bool) -> int:
	return DatasheetAbilities.defender_hit_modifier(state, target_squad, melee)

static func defender_wound_modifier(state: Dictionary, target_squad: int, strength: int, toughness: int, melee: bool) -> int:
	var modifier := DatasheetAbilities.defender_wound_modifier(state, target_squad, strength, toughness, melee)
	if warpmeld_sacrifice_active(state, target_squad):
		modifier -= 1
	return modifier

static func free_damage_reroll(state: Dictionary, model: int, target_squad: int, melee: bool) -> bool:
	if warpfire_infusion_applies(state, model):
		return true
	return DatasheetAbilities.free_damage_reroll(state, model, target_squad, melee)

static func damage_reduction(state: Dictionary, model: int, damage_kind: String) -> int:
	return DatasheetAbilities.damage_reduction(state, model, damage_kind)

static func invulnerable_save_override(state: Dictionary, unit: Dictionary, melee: bool) -> int:
	var best := DatasheetAbilities.invulnerable_save_override(state, unit, melee)
	if not melee and daemonic_illusions_applies(state, unit):
		best = 4 if best == 0 else mini(best, 4)
	return best

static func feels_no_pain_for_unit(state: Dictionary, unit: Dictionary) -> Array:
	var result: Array = DatasheetAbilities.feels_no_pain_for_unit(state, unit)
	if enabled(state) and str(unit.get("enhancement_id", "")) == "flowing-flesh":
		result.append({"target": 4, "against": "any"})
	return result

static func unit_has_stealth(state: Dictionary, target_squad: int) -> bool:
	return DatasheetAbilities.unit_has_stealth(state, target_squad)

static func leadership_override(state: Dictionary, squad: int, base_ld: int) -> int:
	return DatasheetAbilities.leadership_override(state, squad, base_ld)

static func charge_modifier(state: Dictionary, squad: int) -> int:
	return DatasheetAbilities.charge_modifier(state, squad)

static func can_reroll_advance(state: Dictionary, squad: int) -> bool:
	return DatasheetAbilities.can_reroll_advance(state, squad)

static func can_reroll_charge(state: Dictionary, squad: int) -> bool:
	return DatasheetAbilities.can_reroll_charge(state, squad)

static func move_bonus(state: Dictionary, squad: int) -> float:
	return DatasheetAbilities.move_bonus(state, squad)

static func move_penalty(state: Dictionary, squad: int) -> float:
	return DatasheetAbilities.move_penalty(state, squad)

static func shoot_after_fallback(state: Dictionary, squad: int) -> bool:
	return DatasheetAbilities.shoot_after_fallback(state, squad)

static func ignores_cover(state: Dictionary, squad: int, target_squad: int, melee: bool) -> bool:
	return DatasheetAbilities.ignores_cover(state, squad, target_squad, melee)

static func stratagem_cp_discount(state: Dictionary, player: int, squad: int, stratagem_id: String = "") -> int:
	return DatasheetAbilities.stratagem_cp_discount(state, player, squad, stratagem_id)

static func consume_stratagem_cp_discount(state: Dictionary, player: int, squad: int, stratagem_id: String = "") -> void:
	DatasheetAbilities.consume_stratagem_cp_discount(state, player, squad, stratagem_id)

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

static func _below_half_strength(state: Dictionary, squad: int) -> bool:
	var living := _squad_units(state, squad, true)
	if living.is_empty():
		return false
	var all_units := _squad_units(state, squad, false)
	var starting := maxi(all_units.size(), int(state.get("squads", {}).get(squad, {}).get("starting_strength", all_units.size())))
	if starting == 1 and living.size() == 1:
		var only: Dictionary = living[0]
		var maximum := maxi(1, int(only.get("max_wounds", only.get("wounds", 1))))
		return int(only.get("wounds", 0)) * 2 < maximum
	return living.size() * 2 < starting

static func _within_range(state: Dictionary, squad: int, other_squad: int, maximum: float) -> bool:
	for unit: Dictionary in _squad_units(state, squad, true):
		var a: Vector2 = unit.get("position", Vector2.ZERO)
		for other: Dictionary in _squad_units(state, other_squad, true):
			var b: Vector2 = other.get("position", Vector2.ZERO)
			if a.distance_to(b) <= maximum + 0.001:
				return true
	return false

static func _near_psyker(state: Dictionary, owner: int, unit: Dictionary, maximum: float = 6.0) -> bool:
	var position: Vector2 = unit.get("position", Vector2.ZERO)
	for other_key: Variant in state.get("units", {}):
		var other: Dictionary = state.units[other_key]
		if int(other.get("owner", -2)) != owner or int(other.get("wounds", 0)) <= 0:
			continue
		if not _unit_has_keyword(other, "PSYKER") or not _unit_is_tsons(other):
			continue
		var other_position: Vector2 = other.get("position", Vector2.ZERO)
		if position.distance_to(other_position) <= maximum + 0.001:
			return true
	return false

# --- Changehost of Deceit: Infernal Pacts --------------------------------

static func scintillating_legions_allowed(state: Dictionary, owner: int) -> bool:
	return enabled(state) and has_detachment(state, owner, "changehost-of-deceit")

static func scintillating_legions_limit(category: String) -> int:
	return int({"incursion": 500, "strike_force": 1000, "onslaught": 1500}.get(category, 500))

static func daemonic_illusions_applies(state: Dictionary, unit: Dictionary) -> bool:
	if not enabled(state) or not has_detachment(state, int(unit.get("owner", -1)), "changehost-of-deceit"):
		return false
	if not _unit_has_keyword(unit, "SCINTILLATING LEGIONS"):
		return false
	return _near_psyker(state, int(unit.get("owner", -1)), unit, 6.0)

static func mortal_sorcery_applies(state: Dictionary, unit: Dictionary) -> bool:
	if not enabled(state) or not has_detachment(state, int(unit.get("owner", -1)), "changehost-of-deceit"):
		return false
	if not _unit_has_keyword(unit, "SCINTILLATING LEGIONS") or not _unit_has_keyword(unit, "PSYKER"):
		return false
	return _near_psyker(state, int(unit.get("owner", -1)), unit, 6.0)

# --- Warpmeld Pact: Warpmeld Sacrifice ------------------------------------

static func warpmeld_sacrifice_active(state: Dictionary, squad: int) -> bool:
	var record: Variant = state.get("thousand_sons", {}).get("warpmeld", {}).get(squad, {})
	return record is Dictionary and int(record.get("turn", -1)) == int(state.get("turn", -2)) and str(record.get("phase", "")) == str(state.get("phase", ""))

static func activate_warpmeld_sacrifice(state: Dictionary, squad: int, mode: String) -> Dictionary:
	if not enabled(state) or not has_detachment(state, _squad_owner(state, squad), "warpmeld-pact"):
		return {"error": "Warpmeld Sacrifice requires the Warpmeld Pact detachment."}
	if not (_squad_has_keyword(state, squad, "TZEENTCH MUTANT") or _squad_has_keyword(state, squad, "MUTANT")):
		return {"error": "Warpmeld Sacrifice requires a Tzeentch Mutant unit."}
	if mode not in ["defence", "offence"]:
		return {"error": "Warpmeld Sacrifice mode must be 'defence' or 'offence'."}
	state.thousand_sons.warpmeld[squad] = {"turn": int(state.get("turn", 0)), "phase": str(state.get("phase", "")), "mode": mode}
	return {"ok": true, "mode": mode, "mortal_wounds": "D3"}

static func warpmeld_offence_bonus(state: Dictionary, squad: int) -> int:
	var record: Variant = state.get("thousand_sons", {}).get("warpmeld", {}).get(squad, {})
	if record is Dictionary and str(record.get("mode", "")) == "offence" and int(record.get("turn", -1)) == int(state.get("turn", -2)):
		return 1
	return 0

# --- Rubricae Phalanx: All is Dust ---------------------------------------

static func all_is_dust_applies(state: Dictionary, unit: Dictionary, damage: int) -> bool:
	if not enabled(state) or damage != 1:
		return false
	if not _unit_has_keyword(unit, "RUBRICAE"):
		return false
	return has_detachment(state, int(unit.get("owner", -1)), "rubricae-phalanx")

# --- Warpforged Cabal: Warpfire Infusion ---------------------------------

static func warpfire_infusion_applies(state: Dictionary, model_id: int) -> bool:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return false
	var unit: Dictionary = state.units[model_id]
	if not _unit_has_keyword(unit, "VEHICLE"):
		return false
	return has_detachment(state, int(unit.get("owner", -1)), "warpforged-cabal")

static func warpfire_deadly_demise_threshold(state: Dictionary, unit: Dictionary) -> int:
	if not enabled(state) or not has_detachment(state, int(unit.get("owner", -1)), "warpforged-cabal"):
		return 6
	return 5 if _near_psyker(state, int(unit.get("owner", -1)), unit, 6.0) else 6

# --- Ritual of Regeneration: Sorcerous Invigoration ----------------------

static func sorcerous_invigoration_heal(state: Dictionary, squad: int, roller: Callable) -> int:
	if not enabled(state) or not has_detachment(state, _squad_owner(state, squad), "ritual-of-regeneration"):
		return 0
	if not _squad_has_keyword(state, squad, "PSYKER") or _squad_has_keyword(state, squad, "MONSTER"):
		return 0
	var key := "invigoration:%d:%d" % [squad, int(state.get("turn", 0))]
	if int(state.thousand_sons.used_once.get(key, 0)) > 0:
		return 0
	state.thousand_sons.used_once[key] = 1
	return clampi(ceili(float(int(roller.call())) / 2.0), 1, 3)

# --- Sekhetar Cohort: Ensorcelled Animus ---------------------------------

static func sekhetar_attacks_psychic(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_keyword(state, squad, "SEKHETAR ROBOTS") and has_detachment(state, _squad_owner(state, squad), "sekhetar-cohort")

static func infusion_ws_bonus(state: Dictionary, squad: int) -> int:
	if not enabled(state) or not has_detachment(state, _squad_owner(state, squad), "sekhetar-cohort"):
		return 0
	for unit_key: Variant in state.get("units", {}):
		var psyker: Dictionary = state.units[unit_key]
		if int(psyker.get("owner", -2)) != _squad_owner(state, squad) or int(psyker.get("wounds", 0)) <= 0:
			continue
		if not _unit_has_keyword(psyker, "PSYKER"):
			continue
		var position: Vector2 = psyker.get("position", Vector2.ZERO)
		for robot: Dictionary in _squad_units(state, squad, true):
			var robot_position: Vector2 = robot.get("position", Vector2.ZERO)
			if position.distance_to(robot_position) <= 12.001:
				return 1
	return 0

# --- Servants of Change: All-Seeing Mutant Hordes ------------------------

static func tzaangors_battleline(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "servants-of-change") and _squad_has_keyword(state, squad, "TZAANGORS")

static func mutant_detection_bonus(state: Dictionary, squad: int) -> float:
	if not enabled(state) or not has_detachment(state, _squad_owner(state, squad), "servants-of-change"):
		return 0.0
	return 6.0 if _squad_has_keyword(state, squad, "MUTANT") else 0.0

# --- Enhancement helpers -------------------------------------------------

static func lord_of_the_rubricae_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "lord-of-the-rubricae")

static func arcane_thralls_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "arcane-thralls")

static func risen_rubricae_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "risen-rubricae")

static func diamond_of_distortion_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "diamond-of-distortion")

static func bray_lord_scouts(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "bray-lord")

static func walking_rampart_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "walking-rampart")

static func occulus_infernum_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "occulus-infernum")

static func unravelled_fates_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "unravelled-fates")

static func eruption_of_vitality_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "eruption-of-vitality")

static func curse_of_life_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "curse-of-life")

static func warp_syphon_bonus(state: Dictionary, squad: int) -> int:
	return 1 if enabled(state) and _squad_has_enhancement(state, squad, "warp-syphon") else 0

static func warp_cursed_runemaster_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "warp-cursed-runemaster")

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
	if not state.get("thousand_sons", null) is Dictionary:
		state["thousand_sons"] = {}
	var bucket: Dictionary = state["thousand_sons"]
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
	state["thousand_sons"] = bucket
	return {"error": "", "cost_paid": cost, "stratagem": stratagem_id, "squad": squad}


# --- Unified dispatcher interactive hooks (Milestone B) ---

static func interactive_actions(state: Dictionary, player: int) -> Array:
	var out: Array = []
	if not enabled(state) or not has_detachment(state, player, "warpmeld-pact"):
		return out
	var squad_ids: Array = state.get("squads", {}).keys()
	squad_ids.sort()
	for squad_var: Variant in squad_ids:
		var squad := int(squad_var)
		if int(state.squads[squad].get("owner", -1)) != player:
			continue
		if not (_squad_has_keyword(state, squad, "TZEENTCH MUTANT") or _squad_has_keyword(state, squad, "MUTANT")):
			continue
		var record: Dictionary = state.get("thousand_sons", {}).get("warpmeld", {}).get(squad, {})
		if int(record.get("turn", -1)) == int(state.get("turn", 1)):
			continue
		out.append({"action_id": "warpmeld-sacrifice", "label": "Warpmeld Sacrifice (offence)", "cp_cost": 0, "capability_id": "warpmeld-sacrifice", "squad": squad, "option": "offence", "summary": "Sacrifice this Tzeentch Mutant unit for D3 mortal wound output and offence bonuses."})
		out.append({"action_id": "warpmeld-sacrifice", "label": "Warpmeld Sacrifice (defence)", "cp_cost": 0, "capability_id": "warpmeld-sacrifice", "squad": squad, "option": "defence", "summary": "Sacrifice this Tzeentch Mutant unit for defensive warpmeld protection."})
	return out


static func execute_interactive_action(state: Dictionary, player: int, action_id: String, squad: int = -1, target_squad: int = -1, params: Dictionary = {}, roller: Callable = Callable()) -> Dictionary:
	if action_id == "warpmeld-sacrifice":
		return activate_warpmeld_sacrifice(state, squad, str(params.get("option", "offence")))
	return {"error": "Unknown Thousand Sons interactive action: " + action_id}

# --- Stratagem combat-effect table (Milestone C follow-up) ---
# Generated from verified Wahapedia 11e card texts (live pages, Oct 2026 books;
# see docs/verification/three-points-roadmap.md). Consumed by StratagemEffects.
const STRATAGEM_EFFECTS := {
	"ardent-automata": {"duration": "turn"},
	"cyberspirit-machinations": {"duration": "turn"},
	"devastating-sorcery": {"hit_reroll": "all", "wound_reroll": "all"},
	"egotistical-power": {"duration": "turn"},
	"hex-marked-armour": {"worsen_ap": 1},
	"implacable-guardians": {"damage_reduction": 1},
	"inexorable-advance": {"keywords": ["assault"], "ranged_only": true, "duration": "turn"},
	"malevolent-animus": {"duration": "turn"},
	"multitudinous-limbs": {"duration": "turn"},
	"prismatic-displacement": {"duration": "turn"},
	"psychic-dominion": {"fnp": 4},
	"relentless-rebirth": {"fnp": 5, "fnp_mortal_only": true},
	"scouring-warpflame": {"keywords": ["ignores-cover"], "ranged_only": true},
	"strands-of-time": {"duration": "turn"},
	"sulphurous-veil": {"hit_modifier_against": -1},
	"touched-by-tzeentch": {"duration": "turn"},
	"unwavering-phalanx": {"duration": "turn"},
}

const STRATAGEM_FLAGS := {
	"ardent-automata": {"shoot_after_fallback": true, "charge_after_fallback": true, "duration": "turn"},
	"cyberspirit-machinations": {"shoot_after_fallback": true, "charge_after_fallback": true, "duration": "turn"},
	"devastating-sorcery": {"battleshock_enemy": true, "battleshock_range": 6},
	"strands-of-time": {"shoot_after_fallback": true, "charge_after_fallback": true, "duration": "turn"},
	"touched-by-tzeentch": {"shoot_after_advance": true, "charge_after_advance": true, "duration": "turn"},
}

const STRATAGEM_IMMEDIATES := {
	"blessed-transmutations": {"return_models": "D3+1"},
	"ethereal-phantasm": {"move_allowance": "D6", "move_direction": "toward_enemy"},
	"glimmershift-portal": {"redeploy_reserves": true},
	"through-the-veil": {"setup_anywhere": true, "setup_exclusion": 6},
	"twisted-mirage": {"setup_anywhere": true, "setup_exclusion": 6, "setup_exclusion_monster": 8, "setup_no_charge": true, "setup_prefer_keyword": "TZEENTCH MUTANT"},
}
