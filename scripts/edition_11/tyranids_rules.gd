extends RefCounted
## Tyranids (000000020) faction rules: Synapse & Shadow in the Warp,
## Invasion Fleet (000000748: Hyper-adaptations 000008356), Enhancements, Stratagems.

const Capabilities = preload("res://scripts/edition_11/capabilities.gd")
const DatasheetAbilities = preload("res://scripts/edition_11/tyranids_unit_abilities.gd")
const EffectDescriptorEngine = preload("res://scripts/edition_11/effect_descriptor_engine.gd")
const DetachmentStateScript = preload("res://scripts/edition_11/detachment_state.gd")

const ID := "tyranids-11e-invasion-fleet-v1"
const DETACHMENT_ID := "invasion-fleet"
const DEFINITION_PREFIX := "40kdc:11e:tyranids:"
const FACTION_NAME := "Tyranids"

const SYNAPSE_ABILITY_ID := "000008354"
const SHADOW_ABILITY_ID := "000008355"

const DETACHMENTS := {
	"invasion-fleet": {"id": "invasion-fleet", "source_id": "000000748", "name": "Invasion Fleet", "dp": 3, "force_dispositions": ["priority-assets", "take-and-hold"], "ability_id": "000008356", "ability_name": "Hyper-adaptations", "supported": true},
	"crusher-stampede": {"id": "crusher-stampede", "source_id": "000000769", "name": "Crusher Stampede", "dp": 2, "force_dispositions": ["purge-the-foe"], "ability_id": "000008403", "ability_name": "Enraged Behemoths", "supported": true},
	"unending-swarm": {"id": "unending-swarm", "source_id": "000000770", "name": "Unending Swarm", "dp": 2, "force_dispositions": ["take-and-hold"], "ability_id": "000008407", "ability_name": "Insurmountable Odds", "supported": true},
	"assimilation-swarm": {"id": "assimilation-swarm", "source_id": "000000771", "name": "Assimilation Swarm", "dp": 2, "force_dispositions": ["priority-assets"], "ability_id": "000008411", "ability_name": "Feed the Swarm", "supported": true},
	"vanguard-onslaught": {"id": "vanguard-onslaught", "source_id": "000000772", "name": "Vanguard Onslaught", "dp": 2, "force_dispositions": ["reconnaissance"], "ability_id": "000008415", "ability_name": "Questing Tendrils", "supported": true},
	"synaptic-nexus": {"id": "synaptic-nexus", "source_id": "000000773", "name": "Synaptic Nexus", "dp": 2, "force_dispositions": ["disruption"], "ability_id": "000008420", "ability_name": "Synaptic Imperatives", "supported": true},
	"warrior-bioform-onslaught": {"id": "warrior-bioform-onslaught", "source_id": "000000982", "name": "Warrior Bioform Onslaught", "dp": 1, "force_dispositions": ["take-and-hold"], "ability_id": "000009736", "ability_name": "Leader-beasts", "supported": true},
	"subterranean-assault": {"id": "subterranean-assault", "source_id": "000001057", "name": "Subterranean Assault", "dp": 3, "force_dispositions": ["reconnaissance", "disruption"], "ability_id": "000010146", "ability_name": "Surprise Assault", "supported": true},
	"ambush-predators": {"id": "ambush-predators", "source_id": "000001197", "name": "Ambush Predators", "dp": 1, "force_dispositions": ["disruption"], "ability_id": "000010935", "ability_name": "Mindhunger", "supported": true},
	"talons-of-the-norn-queen": {"id": "talons-of-the-norn-queen", "source_id": "000001198", "name": "Talons of the Norn Queen", "dp": 1, "force_dispositions": ["take-and-hold"], "ability_id": "000010939", "ability_name": "Higher Imperatives", "supported": true},
}

const ENHANCEMENTS := {
	"alien-cunning": {"id": "000008348002", "name": "Alien Cunning", "cost": 30, "detachment": DETACHMENT_ID},
	"perfectly-adapted": {"id": "000008348003", "name": "Perfectly Adapted", "cost": 15, "detachment": DETACHMENT_ID},
	"synaptic-linchpin": {"id": "000008348004", "name": "Synaptic Linchpin", "cost": 20, "detachment": DETACHMENT_ID},
	"adaptive-biology": {"id": "000008348005", "name": "Adaptive Biology", "cost": 25, "detachment": DETACHMENT_ID},
	"ominous-presence": {"id": "000008404002", "name": "Ominous Presence", "cost": 15, "detachment": "crusher-stampede", "monster_only": true},
	"enraged-reserves": {"id": "000008404003", "name": "Enraged Reserves", "cost": 20, "detachment": "crusher-stampede", "monster_only": true},
	"null-nodules": {"id": "000008404004", "name": "Null Nodules", "cost": 10, "detachment": "crusher-stampede", "monster_only": true},
	"monstrous-nemesis": {"id": "000008404005", "name": "Monstrous Nemesis", "cost": 25, "detachment": "crusher-stampede", "monster_only": true},
	"relentless-hunger": {"id": "000008408002", "name": "Relentless Hunger", "cost": 20, "detachment": "unending-swarm", "target": "tyranids"},
	"naturalised-camouflage": {"id": "000008408003", "name": "Naturalised Camouflage", "cost": 30, "detachment": "unending-swarm", "target": "tyranids"},
	"piercing-talons": {"id": "000008408004", "name": "Piercing Talons", "cost": 25, "detachment": "unending-swarm", "target": "tyranids"},
	"adrenalised-onslaught": {"id": "000008408005", "name": "Adrenalised Onslaught", "cost": 15, "detachment": "unending-swarm", "target": "tyranids"},
	"regenerating-monstrosity": {"id": "000008412002", "name": "Regenerating Monstrosity", "cost": 20, "detachment": "assimilation-swarm", "target": "non-monster"},
	"instinctive-defence": {"id": "000008412003", "name": "Instinctive Defence", "cost": 15, "detachment": "assimilation-swarm", "target": "tyranids"},
	"biophagic-flow": {"id": "000008412004", "name": "Biophagic Flow (Aura)", "cost": 10, "detachment": "assimilation-swarm", "target": "tyranids"},
	"parasitic-biomorphology": {"id": "000008412005", "name": "Parasitic Biomorphology", "cost": 25, "detachment": "assimilation-swarm", "target": "tyranids"},
	"hunting-grounds": {"id": "000008417002", "name": "Hunting Grounds", "cost": 30, "detachment": "vanguard-onslaught", "target": "tyranids"},
	"chameleonic": {"id": "000008417003", "name": "Chameleonic", "cost": 15, "detachment": "vanguard-onslaught", "target": "vanguard-invader"},
	"stalker": {"id": "000008417004", "name": "Stalker", "cost": 10, "detachment": "vanguard-onslaught", "target": "vanguard-invader"},
	"neuronode": {"id": "000008417005", "name": "Neuronode", "cost": 20, "detachment": "vanguard-onslaught", "target": "tyranids"},
	"power-of-the-hive-mind": {"id": "000008421002", "name": "Power of the Hive Mind", "cost": 10, "detachment": "synaptic-nexus", "target": "psyker"},
	"psychostatic-disruption": {"id": "000008421003", "name": "Psychostatic Disruption", "cost": 30, "detachment": "synaptic-nexus", "target": "synapse"},
	"synaptic-control": {"id": "000008421004", "name": "Synaptic Control", "cost": 20, "detachment": "synaptic-nexus", "target": "synapse"},
	"dirgeheart-of-kharis": {"id": "000008421005", "name": "The Dirgeheart of Kharis (Aura)", "cost": 15, "detachment": "synaptic-nexus", "target": "synapse"},
	"elevated-might": {"id": "000009737002", "name": "Elevated Might", "cost": 30, "detachment": "warrior-bioform-onslaught", "target": "winged-prime"},
	"ocular-adaptation": {"id": "000009737003", "name": "Ocular Adaptation", "cost": 20, "detachment": "warrior-bioform-onslaught", "target": "winged-prime"},
	"synaptic-strategy": {"id": "000010147002", "name": "Synaptic Strategy", "cost": 15, "detachment": "subterranean-assault", "target": "tyranids"},
	"tremor-senses": {"id": "000010147003", "name": "Tremor Senses", "cost": 20, "detachment": "subterranean-assault", "target": "tyranids"},
	"vanguard-intellect": {"id": "000010147004", "name": "Vanguard Intellect", "cost": 15, "detachment": "subterranean-assault", "target": "deep-strike"},
	"trygon-prime": {"id": "000010147005", "name": "Trygon Prime", "cost": 20, "detachment": "subterranean-assault", "target": "trygon"},
	"encircling-horrors": {"id": "000010936002", "name": "Encircling Horrors", "cost": 20, "detachment": "ambush-predators", "target": "ambush-unit"},
	"cryptophotaic-camouflage": {"id": "000010936003", "name": "Cryptophotaic Camouflage", "cost": 15, "detachment": "ambush-predators", "target": "von-ryan"},
	"destabilising-predation": {"id": "000010940002", "name": "Destabilising Predation", "cost": 20, "detachment": "talons-of-the-norn-queen", "target": "norn-emissary"},
	"synaptoprescience": {"id": "000010940003", "name": "Synaptoprescience", "cost": 30, "detachment": "talons-of-the-norn-queen", "target": "norn-assimilator"},
}

const ENHANCEMENT_ELIGIBLE_SLUGS: Array[String] = []

const SUPPORTED_DETACHMENT_CAPABILITIES: Array[String] = [
	"invasion-fleet", "crusher-stampede", "unending-swarm", "assimilation-swarm",
	"vanguard-onslaught", "synaptic-nexus", "warrior-bioform-onslaught",
	"subterranean-assault", "ambush-predators", "talons-of-the-norn-queen",
]

const SYNAPTIC_IMPERATIVES: Array[String] = [
	"synaptic-augmentation", "surging-vitality", "goaded-to-slaughter",
]

## Datasheet unit abilities implemented by tyranids_unit_abilities.gd.
const DATASHEET_CAPABILITIES: Array[String] = [
	"will-of-the-hive-mind", "onslaught", "hive-commander", "malign-presence", "domination-of-the-hive-mind", "alpha-leader",
	"unstoppable-monster", "vicious-insight", "hypnotic-gaze", "spawn-termagants", "brood-progenitor", "vanguard-predator",
	"skulking-horrors", "bounding-leap", "chitinous-horrors", "guardian-organism", "defensive-stance", "feeder-tendrils",
	"pheromone-trail", "encephalic-diffusion", "spirit-leech", "warp-field", "foul-spores", "burning-spray",
	"grisly-spectacle", "fear-of-the-unseen", "hunter-organism", "death-from-below", "winged-swarm", "spore-mine-cysts",
	"airborne-predator", "bio-minefield", "floating-death", "aerial-seeding", "blistering-assault", "seed-spore-mines",
	"subterranean-tunnels", "terror-from-the-deep", "symbiotic-targeting", "resilient-organism", "grasping-tendrils", "hypertoxic-miasma",
	"seed-mucolids", "hive-defences", "paroxysm", "parasitic-infection", "it-itches", "disruption-bombardment",
	"neurocytes", "node-lash", "psychic-terror", "neuroloids", "bio-stimulus", "feeding-frenzy",
	"death-scream", "adaptive-instincts", "adaptable-predators", "pouncing-leap", "alpha-warrior", "death-blow",
	"singular-purpose", "unnatural-resilience", "harpoon-barbs", "harpooned", "neural-disruption", "psychological-saboteur",
	"shadow-in-the-warp", "alpha-invader", "hypersensory-array", "aggressive-leader-beast", "swallow-whole", "subterranean-hunter",
]

const STRATAGEMS := {
	"rapid-regeneration": {"id": "000008349002", "name": "Rapid Regeneration", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": DETACHMENT_ID},
	"adrenal-surge": {"id": "000008349003", "name": "Adrenal Surge", "cost": 2, "turn": "either", "phase": ["fight"], "detachment": DETACHMENT_ID},
	"death-frenzy": {"id": "000008349004", "name": "Death Frenzy", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": DETACHMENT_ID},
	"overrun": {"id": "000008349005", "name": "Overrun", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": DETACHMENT_ID},
	"predatory-imperative": {"id": "000008349006", "name": "Predatory Imperative", "cost": 1, "turn": "own", "phase": ["command"], "detachment": DETACHMENT_ID},
	"endless-swarm": {"id": "000008349007", "name": "Endless Swarm", "cost": 1, "turn": "own", "phase": ["command"], "detachment": DETACHMENT_ID},
	"corrosive-viscera": {"id": "000008422002", "name": "Corrosive Viscera", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "crusher-stampede"},
	"rampaging-monstrosities": {"id": "000008422003", "name": "Rampaging Monstrosities", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "crusher-stampede"},
	"savage-roar": {"id": "000008422004", "name": "Savage Roar", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "crusher-stampede"},
	"untrammelled-ferocity": {"id": "000008422005", "name": "Untrammelled Ferocity", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "crusher-stampede"},
	"swarm-guided-salvoes": {"id": "000008422006", "name": "Swarm-guided Salvoes", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "crusher-stampede"},
	"massive-impact": {"id": "000008422007", "name": "Massive Impact", "cost": 1, "turn": "own", "phase": ["charge"], "detachment": "crusher-stampede"},
	"teeming-masses": {"id": "000008409004", "name": "Teeming Masses", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "unending-swarm"},
	"swarming-masses": {"id": "000008409005", "name": "Swarming Masses", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "unending-swarm"},
	"bounding-advance": {"id": "000008409006", "name": "Bounding Advance", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "unending-swarm"},
	"synaptic-goading": {"id": "000008409002", "name": "Synaptic Goading", "cost": 1, "turn": "either", "phase": ["any"], "detachment": "unending-swarm"},
	"preservation-imperative": {"id": "000008409007", "name": "Preservation Imperative", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": "unending-swarm"},
	"unending-waves": {"id": "000008409003", "name": "Unending Waves", "cost": 2, "turn": "either", "phase": ["any"], "detachment": "unending-swarm"},
	"rapacious-hunger": {"id": "000008413007", "name": "Rapacious Hunger", "cost": 1, "turn": "own", "phase": ["fight"], "detachment": "assimilation-swarm"},
	"broodguard-impulse": {"id": "000008413002", "name": "Broodguard Impulse", "cost": 1, "turn": "either", "phase": ["any"], "detachment": "assimilation-swarm"},
	"ablative-carapace": {"id": "000008413005", "name": "Ablative Carapace", "cost": 2, "turn": "either", "phase": ["shooting", "fight"], "detachment": "assimilation-swarm"},
	"tyrannoformed": {"id": "000008413004", "name": "Tyrannoformed", "cost": 1, "turn": "either", "phase": ["command"], "detachment": "assimilation-swarm"},
	"reclaim-biomass": {"id": "000008413003", "name": "Reclaim Biomass", "cost": 1, "turn": "either", "phase": ["any"], "detachment": "assimilation-swarm"},
	"secure-biomass": {"id": "000008413006", "name": "Secure Biomass", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "assimilation-swarm"},
	"assassin-beasts": {"id": "000008418003", "name": "Assassin Beasts", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "vanguard-onslaught"},
	"surprise-assault": {"id": "000008418002", "name": "Surprise Assault", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "vanguard-onslaught"},
	"unseen-lurkers": {"id": "000008418006", "name": "Unseen Lurkers", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": "vanguard-onslaught"},
	"invisible-hunter": {"id": "000008418007", "name": "Invisible Hunter", "cost": 1, "turn": "opponent", "phase": ["fight"], "detachment": "vanguard-onslaught"},
	"seeded-broods": {"id": "000008418004", "name": "Seeded Broods", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "vanguard-onslaught"},
	"hypersensory-scillia": {"id": "000008418005", "name": "Hypersensory Scillia", "cost": 2, "turn": "opponent", "phase": ["movement"], "detachment": "vanguard-onslaught"},
	"irresistible-will": {"id": "000008556004", "name": "Irresistible Will", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "synaptic-nexus"},
	"synaptic-channelling": {"id": "000008556003", "name": "Synaptic Channelling", "cost": 1, "turn": "either", "phase": ["command"], "detachment": "synaptic-nexus"},
	"reinforced-hive-node": {"id": "000008556005", "name": "Reinforced Hive Node", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "synaptic-nexus"},
	"imperative-dominance": {"id": "000008556006", "name": "Imperative Dominance", "cost": 1, "turn": "own", "phase": ["command"], "detachment": "synaptic-nexus"},
	"override-instincts": {"id": "000008556007", "name": "Override Instincts", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "synaptic-nexus"},
	"the-smothering-shadow": {"id": "000008556002", "name": "The Smothering Shadow", "cost": 1, "turn": "either", "phase": ["any"], "detachment": "synaptic-nexus"},
	"parasitic-payload": {"id": "000009738004", "name": "Parasitic Payload", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "warrior-bioform-onslaught"},
	"synaptic-micronodes": {"id": "000009738003", "name": "Synaptic Micronodes", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "warrior-bioform-onslaught"},
	"alien-physiology": {"id": "000009738002", "name": "Alien Physiology", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "warrior-bioform-onslaught"},
	"retreat-below": {"id": "000010148007", "name": "Retreat Below", "cost": 1, "turn": "opponent", "phase": ["fight"], "detachment": "subterranean-assault"},
	"enfilading-emergence": {"id": "000010148004", "name": "Enfilading Emergence", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "subterranean-assault"},
	"tunnel-network": {"id": "000010148005", "name": "Tunnel Network", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "subterranean-assault"},
	"swarming-assault": {"id": "000010148006", "name": "Swarming Assault", "cost": 1, "turn": "own", "phase": ["charge"], "detachment": "subterranean-assault"},
	"adaptive-optimisation": {"id": "000010148002", "name": "Adaptive Optimisation", "cost": 1, "turn": "either", "phase": ["command"], "detachment": "subterranean-assault"},
	"replenishing-swarms": {"id": "000010148003", "name": "Replenishing Swarms", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "subterranean-assault"},
	"scanner-gheist": {"id": "000010937004", "name": "Scanner Gheist", "cost": 1, "turn": "opponent", "phase": ["fight"], "detachment": "ambush-predators"},
	"hypersensory-adaptations": {"id": "000010937003", "name": "Hypersensory Adaptations", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "ambush-predators"},
	"counterpredation": {"id": "000010937002", "name": "Counterpredation", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "ambush-predators"},
	"tanglestrike-rounds": {"id": "000010941004", "name": "Tanglestrike Rounds", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "talons-of-the-norn-queen"},
	"catalytic-biofortification": {"id": "000010941002", "name": "Catalytic Biofortification", "cost": 1, "turn": "either", "phase": ["any"], "detachment": "talons-of-the-norn-queen"},
	"lesser-prey": {"id": "000010941003", "name": "Lesser Prey", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "talons-of-the-norn-queen"},
}

static func enhancement_allowed_for_unit(enhancement_id: String, identity: String, keywords: Array) -> bool:
	if not ENHANCEMENTS.has(enhancement_id):
		return false
	var upper_kw := _upper_keywords(keywords)
	if "TYRANIDS" not in upper_kw or "EPIC HERO" in upper_kw:
		return false
	var rec: Dictionary = ENHANCEMENTS[enhancement_id]
	var slug := identity.get_slice(":", 3) if identity.count(":") >= 3 else identity
	var target := str(rec.get("target", ""))
	if target == "" and "CHARACTER" not in upper_kw:
		return false
	match target:
		"tyranids":
			return "CHARACTER" in upper_kw
		"non-monster":
			return "MONSTER" not in upper_kw
		"vanguard-invader":
			return "VANGUARD INVADER" in upper_kw
		"psyker":
			return "PSYKER" in upper_kw
		"synapse":
			return "SYNAPSE" in upper_kw
		"winged-prime":
			return slug in ["winged-tyranid-prime", "tyranid-prime-with-lash-whip"] \
				or "WINGED TYRANID PRIME" in upper_kw or "TYRANID PRIME WITH LASH WHIP" in upper_kw
		"deep-strike":
			return true
		"trygon":
			return slug == "trygon" or "TRYGON" in upper_kw
		"ambush-unit":
			return slug in ["deathleaper", "lictor", "neuroloctor", "von-ryans-leapers"] \
				or "DEATHLEAPER" in upper_kw or "LICTOR" in upper_kw or "NEUROLICTOR" in upper_kw \
				or "VON RYAN'S LEAPERS" in upper_kw
		"von-ryan":
			return slug == "von-ryans-leapers" or "VON RYAN'S LEAPERS" in upper_kw
		"norn-emissary":
			return slug == "norn-emissary" or "NORN EMISSARY" in upper_kw
		"norn-assimilator":
			return slug == "norn-assimilator" or "NORN ASSIMILATOR" in upper_kw
	if bool(rec.get("monster_only", false)):
		return "MONSTER" in upper_kw
	return true

static func _upper_keywords(keywords: Array) -> Array[String]:
	var out: Array[String] = []
	for kw: Variant in keywords:
		out.append(str(kw).strip_edges().to_upper())
	return out

static func _unit_is_tyranids(unit: Dictionary) -> bool:
	if str(unit.get("definition_id", "")).begins_with(DEFINITION_PREFIX):
		return true
	return "TYRANIDS" in _upper_keywords(unit.get("keywords", []))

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

static func _squad_is_tyranids(state: Dictionary, squad: int) -> bool:
	for u: Dictionary in _squad_units(state, squad, false):
		if _unit_is_tyranids(u): return true
	return false

static func _slug_of(identity: String) -> String:
	return identity.get_slice(":", 3) if identity.count(":") >= 3 else identity

static func _unit_has_keyword(unit: Dictionary, keyword: String) -> bool:
	return keyword.strip_edges().to_upper() in _upper_keywords(unit.get("keywords", []))

static func _squad_has_keyword(state: Dictionary, squad: int, keyword: String) -> bool:
	for unit: Dictionary in _squad_units(state, squad, true):
		if _unit_has_keyword(unit, keyword): return true
	return false

static func _squad_has_slug(state: Dictionary, squad: int, slug: String) -> bool:
	for unit: Dictionary in _squad_units(state, squad, true):
		if _slug_of(str(unit.get("definition_id", ""))) == slug: return true
	return false

static func _squad_has_enhancement(state: Dictionary, squad: int, enhancement_id: String) -> bool:
	for unit: Dictionary in _squad_units(state, squad, true):
		if str(unit.get("enhancement_id", "")) == enhancement_id: return true
	return false

static func _battle_shocked(state: Dictionary, squad: int) -> bool:
	return bool(state.get("squads", {}).get(squad, {}).get("battle_shocked", false))

static func _charged(state: Dictionary, squad: int) -> bool:
	return bool(state.get("squads", {}).get(squad, {}).get("charged", false))

# ---------------------------------------------------------------------------
# Secondary detachments (Track B)
# ---------------------------------------------------------------------------

# --- Unending Swarm: Insurmountable Odds -------------------------------

static func endless_multitude_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "unending-swarm") \
		and _squad_has_keyword(state, squad, "ENDLESS MULTITUDE")

static func insurmountable_odds_applies(state: Dictionary, squad: int) -> bool:
	return endless_multitude_applies(state, squad) \
		and bool(state.get("squads", {}).get(squad, {}).get("model_destroyed_this_phase", false))

static func naturalised_camouflage_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "naturalised-camouflage") \
		and bool(state.get("squads", {}).get(squad, {}).get("camouflaged", false))

# --- Assimilation Swarm: Feed the Swarm --------------------------------

static func harvester_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "assimilation-swarm") \
		and _squad_has_keyword(state, squad, "HARVESTER")

static func feed_the_swarm_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "assimilation-swarm") \
		and _squad_is_tyranids(state, squad)

static func regenerate(state: Dictionary, harvester_squad: int, target_squad: int, mode: String = "wounds") -> Dictionary:
	if not enabled(state) or not harvester_applies(state, harvester_squad):
		return {"error": "Feed the Swarm requires a Harvester unit."}
	if _squad_owner(state, target_squad) != _squad_owner(state, harvester_squad):
		return {"error": "The regenerated unit must be friendly."}
	if mode == "models":
		var returned := 0
		var limit := 3 if endless_multitude_applies(state, target_squad) else 1
		for unit: Dictionary in _squad_units(state, target_squad, false):
			if returned >= limit:
				break
			if int(unit.get("wounds", 0)) <= 0:
				unit["wounds"] = int(unit.get("max_wounds", 1))
				returned += 1
		return {"ok": true, "models_returned": returned}
	var healed := 0
	for unit: Dictionary in _squad_units(state, target_squad, true):
		var max_wounds := int(unit.get("max_wounds", 1))
		if int(unit.get("wounds", 0)) < max_wounds:
			var amount := mini(max_wounds - int(unit.get("wounds", 0)), 4)
			unit["wounds"] = int(unit.get("wounds", 0)) + amount
			healed = amount
			break
	return {"ok": true, "wounds_healed": healed}

# --- Vanguard Onslaught: Questing Tendrils -----------------------------

static func vanguard_invader_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "vanguard-onslaught") \
		and _squad_has_keyword(state, squad, "VANGUARD INVADER")

static func questing_tendrils_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "vanguard-onslaught") \
		and _squad_is_tyranids(state, squad)

static func set_stalker_target(state: Dictionary, squad: int, enemy_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_enhancement(state, squad, "stalker"):
		return {"error": "Stalker requires the Stalker Enhancement."}
	state.tyranids.stalker_targets[squad] = enemy_squad
	return {"ok": true, "target": enemy_squad}

static func stalker_applies(state: Dictionary, squad: int, enemy_squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "stalker") \
		and int(state.get("tyranids", {}).get("stalker_targets", {}).get(squad, -1)) == enemy_squad

# --- Synaptic Nexus: Synaptic Imperatives ------------------------------

static func select_synaptic_imperative(state: Dictionary, owner: int, imperative: String) -> Dictionary:
	if not enabled(state) or not has_detachment(state, owner, "synaptic-nexus"):
		return {"error": "Synaptic Imperatives require the Synaptic Nexus detachment."}
	if imperative not in SYNAPTIC_IMPERATIVES:
		return {"error": "Unknown Synaptic Imperative: %s" % imperative}
	if str(state.get("phase", "")) != "command":
		return {"error": "Synaptic Imperatives are selected at the start of the battle round."}
	if not state.tyranids.synaptic_used.has(owner):
		state.tyranids.synaptic_used[owner] = []
	var used: Array = state.tyranids.synaptic_used[owner]
	if imperative in used:
		return {"error": "That Synaptic Imperative has already been selected this battle."}
	used.append(imperative)
	state.tyranids.synaptic_used[owner] = used
	state.tyranids.synaptic_imperatives[owner] = {"imperative": imperative, "round": int(state.get("battle_round", 1))}
	return {"ok": true, "imperative": imperative}

static func synaptic_imperative_active(state: Dictionary, owner: int, imperative: String) -> bool:
	var record: Dictionary = state.get("tyranids", {}).get("synaptic_imperatives", {}).get(owner, {})
	if str(record.get("imperative", "")) != imperative:
		return false
	return int(state.get("battle_round", 1)) <= int(record.get("round", -9)) + 1

static func synaptic_imperative_applies(state: Dictionary, squad: int, imperative: String) -> bool:
	return synaptic_imperative_active(state, _squad_owner(state, squad), imperative) \
		and in_synapse_range(state, squad)

# --- Warrior Bioform Onslaught: Leader-beasts --------------------------

static func leader_beasts_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "warrior-bioform-onslaught") \
		and (_squad_has_keyword(state, squad, "TYRANID WARRIORS") \
			or _squad_has_keyword(state, squad, "TYRANID WARRIORS WITH RANGED BIO-WEAPONS") \
			or _squad_has_keyword(state, squad, "TYRANID WARRIORS WITH MELEE BIO-WEAPONS"))

static func tyranid_warriors_battleline(state: Dictionary, squad: int) -> bool:
	return leader_beasts_applies(state, squad)

static func warrior_prime_applies(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not has_detachment(state, _squad_owner(state, squad), "warrior-bioform-onslaught"):
		return false
	return _squad_has_keyword(state, squad, "TYRANID PRIME") or _squad_has_keyword(state, squad, "WINGED TYRANID PRIME")

# --- Subterranean Assault: Surprise Assault ----------------------------

static func burrower_applies(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not has_detachment(state, _squad_owner(state, squad), "subterranean-assault"):
		return false
	return _squad_has_keyword(state, squad, "BURROWER") or _squad_has_slug(state, squad, "mawloc") \
		or _squad_has_slug(state, squad, "trygon")

static func place_tunnel_marker(state: Dictionary, owner: int, position: Vector2) -> Dictionary:
	if not enabled(state) or not has_detachment(state, owner, "subterranean-assault"):
		return {"error": "Tunnel Markers require the Subterranean Assault detachment."}
	if not state.tyranids.tunnel_markers.has(owner):
		state.tyranids.tunnel_markers[owner] = []
	var markers: Array = state.tyranids.tunnel_markers[owner]
	markers.append({"position": position, "radius_inches": 20.0})
	state.tyranids.tunnel_markers[owner] = markers
	return {"ok": true, "markers": markers.size()}

static func tunnel_marker_ingress_applies(state: Dictionary, squad: int, position: Vector2) -> bool:
	if not enabled(state) or not has_detachment(state, _squad_owner(state, squad), "subterranean-assault"):
		return false
	var markers: Array = state.get("tyranids", {}).get("tunnel_markers", {}).get(_squad_owner(state, squad), [])
	for marker_var: Variant in markers:
		var marker: Dictionary = marker_var
		if position.distance_to(marker.get("position", Vector2.ZERO)) <= 9.0:
			return true
	return false

# --- Ambush Predators: Mindhunger --------------------------------------

static func mindhunger_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "ambush-predators") \
		and (_squad_has_keyword(state, squad, "LICTOR") or _squad_has_keyword(state, squad, "NEUROLICTOR") \
			or _squad_has_slug(state, squad, "deathleaper"))

static func ambush_predator_applies(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not has_detachment(state, _squad_owner(state, squad), "ambush-predators"):
		return false
	return _squad_has_slug(state, squad, "deathleaper") or _squad_has_slug(state, squad, "lictor") \
		or _squad_has_slug(state, squad, "neuroloctor") or _squad_has_slug(state, squad, "von-ryans-leapers")

# --- Talons of the Norn Queen: Higher Imperatives ----------------------

static func norn_applies(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not has_detachment(state, _squad_owner(state, squad), "talons-of-the-norn-queen"):
		return false
	return _squad_has_keyword(state, squad, "NORN EMISSARY") or _squad_has_keyword(state, squad, "NORN ASSIMILATOR") \
		or _squad_has_slug(state, squad, "norn-emissary") or _squad_has_slug(state, squad, "norn-assimilator")

static func use_protean_purpose(state: Dictionary, squad: int) -> Dictionary:
	if not norn_applies(state, squad):
		return {"error": "Protean Purpose requires a Norn unit in the Talons of the Norn Queen detachment."}
	if bool(state.get("tyranids", {}).get("protean_used", {}).get(squad, false)):
		return {"error": "Protean Purpose has already been used by this unit."}
	state.tyranids.protean_used[squad] = true
	return {"ok": true}

static func is_faction_player(state: Dictionary, owner: int) -> bool:
	for id_var: Variant in state.get("units", {}):
		var u: Dictionary = state.units[id_var]
		if int(u.get("owner", -1)) == owner and _unit_is_tyranids(u): return true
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
	state["tyranids"] = {
		"enabled": true,
		"detachments": det_map,
		"hyper_adaptations": {1: "swarming-instincts", 2: "swarming-instincts"},
		"shadow_used": {},
		"synaptic_imperatives": {},
		"synaptic_used": {},
		"tunnel_markers": {},
		"protean_used": {},
		"stalker_targets": {},
		"used_once": {},
	}
	DatasheetAbilities.ensure_state(state)
	Capabilities.admit(state, "synapse", ID)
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
		if _squad_is_tyranids(state, sq):
			Capabilities.admit_squad(state, sq, "synapse")
			for capability: String in DATASHEET_CAPABILITIES:
				Capabilities.admit_squad(state, sq, capability)

static func enabled(state: Dictionary) -> bool:
	return state.get("tyranids", {}).get("enabled", false)

static func detachment_for(state: Dictionary, owner: int) -> String:
	return str(state.get("tyranids", {}).get("detachments", {}).get(owner, DETACHMENT_ID))

static func detachments_for(state: Dictionary, owner: int) -> Array[String]:
	if not enabled(state):
		return []
	return DetachmentStateScript.owner_detachments(state, owner, detachment_for(state, owner))

static func has_detachment(state: Dictionary, owner: int, detachment_id: String) -> bool:
	if not enabled(state):
		return false
	return DetachmentStateScript.has_detachment(state, owner, detachment_id, detachment_for(state, owner))

static func select_hyper_adaptation(state: Dictionary, owner: int, adaptation: String) -> Dictionary:
	if not enabled(state) or adaptation not in ["swarming-instincts", "hyper-aggression", "hive-predators"]:
		return {"error": "Adaptation must be swarming-instincts, hyper-aggression, or hive-predators."}
	state.tyranids.hyper_adaptations[owner] = adaptation
	return {"ok": true, "adaptation": adaptation}

static func use_shadow_in_the_warp(state: Dictionary, owner: int) -> Dictionary:
	if not enabled(state):
		return {"error": "Tyranids rules are not enabled."}
	if bool(state.tyranids.shadow_used.get(owner, false)):
		return {"error": "Shadow in the Warp can only be used once per battle."}
	state.tyranids.shadow_used[owner] = true
	return {"ok": true, "battle_shock_penalty": DatasheetAbilities.shadow_in_the_warp_penalty(state, owner)}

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

static func in_synapse_range(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not _squad_is_tyranids(state, squad):
		return false
	if DatasheetAbilities.domination_of_the_hive_mind_active(state, squad):
		return true
	if DatasheetAbilities.neuroloid_active(state, squad):
		return true
	if DatasheetAbilities.neurocytes_grants_synapse(state, squad):
		return true
	var owner := _squad_owner(state, squad)
	var units := _squad_units(state, squad, true)
	for u: Dictionary in units:
		if "SYNAPSE" in _upper_keywords(u.get("keywords", [])):
			return true
	for id_var: Variant in state.get("units", {}):
		var syn: Dictionary = state.units[id_var]
		if int(syn.get("owner", -1)) != owner or int(syn.get("wounds", 0)) <= 0: continue
		if "SYNAPSE" in _upper_keywords(syn.get("keywords", [])):
			var radius := 9.0 if str(syn.get("enhancement_id", "")) == "synaptic-linchpin" else 6.0
			for u: Dictionary in units:
				if u.position.distance_to(syn.position) <= radius + float(u.get("base_radius_inches", 0.5)) + float(syn.get("base_radius_inches", 0.5)):
					return true
	return false

static func feels_no_pain_for_unit(state: Dictionary, unit: Dictionary) -> Array:
	if not enabled(state):
		return []
	var result: Array = []
	if str(unit.get("enhancement_id", "")) == "adaptive-biology":
		if int(unit.get("wounds", 1)) < int(unit.get("max_wounds", 1)):
			result.append({"target": 4, "against": "any"})
		else:
			result.append({"target": 5, "against": "any"})
	for entry: Variant in DatasheetAbilities.feels_no_pain_for_unit(state, unit):
		if entry not in result:
			result.append(entry)
	# Rapid Regeneration (Invasion Fleet stratagem): Feel No Pain 6+, or 5+
	# while within Synapse Range, until the end of the phase.
	var unit_squad := int(unit.get("squad", -1))
	var active: Dictionary = state.get("tyranids", {}).get("active_stratagems", {}).get(unit_squad, {})
	if active is Dictionary and str((active.get("rapid-regeneration", {}) as Dictionary).get("phase_key", "")) == "%d:%s" % [int(state.get("turn", 1)), str(state.get("phase", ""))]:
		var fnp_entry := {"target": 5 if in_synapse_range(state, unit_squad) else 6, "against": "any"}
		if fnp_entry not in result:
			result.append(fnp_entry)
	return result


static func adrenal_surge_active(state: Dictionary, squad: int) -> bool:
	var active: Dictionary = state.get("tyranids", {}).get("active_stratagems", {}).get(squad, {})
	return active is Dictionary and str((active.get("adrenal-surge", {}) as Dictionary).get("phase_key", "")) == "%d:%s" % [int(state.get("turn", 1)), str(state.get("phase", ""))]

static func _target_has_any_keyword(state: Dictionary, target_squad: int, wanted: Array[String]) -> bool:
	for u: Dictionary in _squad_units(state, target_squad, false):
		var kws := _upper_keywords(u.get("keywords", []))
		for w: String in wanted:
			if w in kws: return true
	return false

static func _unit_is_tyranid_monster(u: Dictionary) -> bool:
	return _unit_is_tyranids(u) and "MONSTER" in _upper_keywords(u.get("keywords", []))

static func _squad_strength_ratio(state: Dictionary, squad: int) -> Dictionary:
	var alive := _squad_units(state, squad, true)
	var all := _squad_units(state, squad, false)
	var start_n := int(state.get("squads", {}).get(squad, {}).get("starting_strength", maxi(1, all.size())))
	var below_start := false
	var below_half := false
	if start_n <= 1:
		if alive.size() == 1:
			var w := int(alive[0].get("wounds", 1))
			var mw := int(alive[0].get("max_wounds", 1))
			below_start = w < mw
			below_half = w * 2 < mw
	else:
		below_start = alive.size() < start_n
		below_half = alive.size() * 2 < start_n
	return {"below_starting": below_start, "below_half": below_half}

static func hit_bonus(state: Dictionary, squad: int, model_id: int, target_squad: int, melee: bool) -> int:
	if not enabled(state):
		return 0
	var bonus := 0
	if has_detachment(state, _squad_owner(state, squad), "crusher-stampede") \
			and not EffectDescriptorEngine.is_authoritative("crusher-hit"):
		var u: Dictionary = state.get("units", {}).get(model_id, {})
		if _unit_is_tyranid_monster(u):
			var status := _squad_strength_ratio(state, squad)
			if bool(status.below_starting):
				bonus += 1
	if melee and synaptic_imperative_applies(state, squad, "goaded-to-slaughter"):
		bonus += 1
	if stalker_applies(state, squad, target_squad):
		bonus += 1
	if melee and _squad_has_enhancement(state, squad, "ocular-adaptation"):
		bonus += 1
	return bonus + DatasheetAbilities.hit_bonus(state, squad, model_id, target_squad, melee)

static func defender_hit_modifier(state: Dictionary, target_squad: int, melee: bool) -> int:
	return DatasheetAbilities.defender_hit_modifier(state, target_squad, melee)

static func hit_reroll(state: Dictionary, squad: int, model_id: int, target_squad: int, melee: bool, weapon_keywords: Dictionary = {}) -> String:
	if not enabled(state):
		return "none"
	var result: String = DatasheetAbilities.hit_reroll(state, squad, model_id, target_squad, melee, weapon_keywords)
	if result != "none":
		return result
	if has_detachment(state, _squad_owner(state, squad), "subterranean-assault") and _squad_is_tyranids(state, squad) \
			and not EffectDescriptorEngine.is_authoritative("subterranean-hit-reroll"):
		return "ones"
	if mindhunger_applies(state, squad) and _target_has_any_keyword(state, target_squad, ["CHARACTER"]) \
			and not EffectDescriptorEngine.is_authoritative("ambush-hit-reroll"):
		return "ones"
	return "none"

static func wound_reroll(state: Dictionary, squad: int, model_id: int, target_squad: int, melee: bool) -> String:
	if not enabled(state):
		return "none"
	var result: String = DatasheetAbilities.wound_reroll(state, squad, model_id, target_squad, melee)
	if result != "none":
		return result
	if melee and _squad_has_enhancement(state, squad, "elevated-might"):
		return "all"
	return "none"

static func attacker_wound_modifier(state: Dictionary, squad: int, model_id: int, target_squad: int, melee: bool) -> int:
	if not enabled(state):
		return 0
	var u: Dictionary = state.get("units", {}).get(model_id, {})
	var bonus := 0
	if has_detachment(state, _squad_owner(state, squad), "crusher-stampede") and _unit_is_tyranid_monster(u) \
			and not EffectDescriptorEngine.is_authoritative("crusher-wound"):
		var status := _squad_strength_ratio(state, squad)
		if bool(status.below_half):
			bonus += 1
	if melee and str(u.get("enhancement_id", "")) == "monstrous-nemesis" and _target_has_any_keyword(state, target_squad, ["MONSTER", "VEHICLE"]):
		bonus += 1
	if stalker_applies(state, squad, target_squad):
		bonus += 1
	return bonus + DatasheetAbilities.attacker_wound_modifier(state, squad, model_id, target_squad, melee)

static func free_damage_reroll(state: Dictionary, model_id: int, target_squad: int, melee: bool) -> bool:
	if not enabled(state):
		return false
	return DatasheetAbilities.free_damage_reroll(state, model_id, target_squad, melee)

static func oc_bonus(state: Dictionary, model_id: int) -> int:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return 0
	var u: Dictionary = state.units[model_id]
	var bonus := 0
	if str(u.get("enhancement_id", "")) == "ominous-presence":
		bonus += 3
	var sq := int(u.get("squad", -1))
	if has_detachment(state, _squad_owner(state, sq), "crusher-stampede") and _unit_is_tyranid_monster(u):
		if EffectDescriptorEngine.is_authoritative("crusher-oc"):
			bonus += EffectDescriptorEngine.passive_total_for_state("oc_bonus", state, sq, model_id)
		else:
			var status := _squad_strength_ratio(state, sq)
			var shocked := bool(state.get("squads", {}).get(sq, {}).get("battle_shocked", false))
			if not bool(status.below_starting) and not shocked:
				bonus += 2
	return bonus

static func apply_weapon_bonuses(state: Dictionary, squad: int, model_id: int, target_squad: int, melee: bool, profile: Dictionary) -> void:
	if not enabled(state):
		return
	DatasheetAbilities.apply_weapon_bonuses(state, squad, model_id, target_squad, melee, profile)
	if not _squad_is_tyranids(state, squad):
		return
	if melee and in_synapse_range(state, squad):
		profile["strength"] = int(profile.get("strength", 0)) + 1
	var kws: Dictionary = profile.get("keywords", {})
	if melee and _squad_has_enhancement(state, squad, "parasitic-biomorphology"):
		profile["strength"] = int(profile.get("strength", 0)) + 1
	if melee and _squad_has_enhancement(state, squad, "elevated-might"):
		profile["ap"] = int(profile.get("ap", 0)) - 1
	if melee and _squad_has_enhancement(state, squad, "trygon-prime"):
		profile["strength"] = int(profile.get("strength", 0)) + 1
	if not melee and _squad_has_enhancement(state, squad, "destabilising-predation") \
			and _target_has_any_keyword(state, target_squad, ["CHARACTER"]):
		kws["anti-character"] = 2
	if _squad_has_enhancement(state, squad, "piercing-talons"):
		kws["crit-wound-ap"] = maxi(int(kws.get("crit-wound-ap", 0)), 1)
	var owner := _squad_owner(state, squad)
	if has_detachment(state, owner, DETACHMENT_ID):
		var adapt := str(state.tyranids.hyper_adaptations.get(owner, ""))
		if adapt == "swarming-instincts" and _target_has_any_keyword(state, target_squad, ["INFANTRY", "SWARM"]):
			kws["sustained-hits"] = maxi(int(kws.get("sustained-hits", 0)), 1)
		elif adapt == "hyper-aggression" and _target_has_any_keyword(state, target_squad, ["MONSTER", "VEHICLE"]):
			kws["lethal-hits"] = true
		elif adapt == "hive-predators" and _target_has_any_keyword(state, target_squad, ["CHARACTER"]):
			kws["precision"] = true
	profile["keywords"] = kws

static func charge_modifier(state: Dictionary, squad: int) -> int:
	if not enabled(state):
		return 0
	var modifier := DatasheetAbilities.charge_modifier(state, squad)
	if synaptic_imperative_applies(state, squad, "surging-vitality"):
		modifier += 1
	return modifier

static func can_reroll_advance(state: Dictionary, squad: int) -> bool:
	return enabled(state) and DatasheetAbilities.can_reroll_advance(state, squad)

static func can_reroll_charge(state: Dictionary, squad: int) -> bool:
	return enabled(state) and DatasheetAbilities.can_reroll_charge(state, squad)

static func charge_after_advance(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	if questing_tendrils_applies(state, squad) and vanguard_invader_applies(state, squad):
		return true
	return DatasheetAbilities.charge_after_advance(state, squad)

static func charge_after_fallback(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	if questing_tendrils_applies(state, squad):
		return true
	return DatasheetAbilities.charge_after_fallback(state, squad)

static func shoot_after_fallback(state: Dictionary, squad: int) -> bool:
	return enabled(state) and DatasheetAbilities.shoot_after_fallback(state, squad)

static func charge_blocked(state: Dictionary, squad: int) -> bool:
	return enabled(state) and DatasheetAbilities.charge_blocked(state, squad)

static func move_bonus(state: Dictionary, squad: int) -> float:
	if not enabled(state):
		return 0.0
	var bonus := DatasheetAbilities.move_bonus(state, squad)
	if _squad_has_enhancement(state, squad, "relentless-hunger"):
		bonus += 2.0
	return bonus

static func move_penalty(state: Dictionary, squad: int) -> float:
	return DatasheetAbilities.move_penalty(state, squad) if enabled(state) else 0.0

static func advance_bonus(state: Dictionary, squad: int) -> int:
	if not enabled(state):
		return 0
	var bonus := DatasheetAbilities.advance_bonus(state, squad)
	if synaptic_imperative_applies(state, squad, "surging-vitality"):
		bonus += 1
	return bonus

static func unit_has_stealth(state: Dictionary, target_squad: int) -> bool:
	if not enabled(state):
		return false
	if _squad_has_enhancement(state, target_squad, "chameleonic"):
		return true
	return DatasheetAbilities.unit_has_stealth(state, target_squad)

static func unit_has_cover(state: Dictionary, target_squad: int) -> bool:
	return enabled(state) and DatasheetAbilities.unit_has_cover(state, target_squad)

static func ignores_cover(state: Dictionary, squad: int, target_squad: int, melee: bool) -> bool:
	return enabled(state) and DatasheetAbilities.ignores_cover(state, squad, target_squad, melee)

static func invulnerable_save_override(state: Dictionary, unit: Dictionary, melee: bool) -> int:
	if not enabled(state):
		return 0
	var best := DatasheetAbilities.invulnerable_save_override(state, unit, melee)
	var squad := int(unit.get("squad", -1))
	if synaptic_imperative_applies(state, squad, "synaptic-augmentation"):
		best = 5 if best == 0 else mini(best, 5)
	if _squad_has_enhancement(state, squad, "synaptoprescience"):
		best = 4 if best == 0 else mini(best, 4)
	if warrior_prime_applies(state, squad):
		best = 5 if best == 0 else mini(best, 5)
	return best

static func leadership_override(state: Dictionary, squad: int, base_ld: int) -> int:
	return DatasheetAbilities.leadership_override(state, squad, base_ld) if enabled(state) else base_ld

static func stratagem_cp_discount(state: Dictionary, player: int, squad: int, stratagem_id: String = "") -> int:
	return DatasheetAbilities.stratagem_cp_discount(state, player, squad, stratagem_id) if enabled(state) else 0

static func consume_stratagem_cp_discount(state: Dictionary, player: int, squad: int, stratagem_id: String = "") -> void:
	if not enabled(state):
		return
	DatasheetAbilities.consume_stratagem_cp_discount(state, player, squad, stratagem_id)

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
	if not state.get("tyranids", null) is Dictionary:
		state["tyranids"] = {}
	var bucket: Dictionary = state["tyranids"]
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
	state["tyranids"] = bucket
	if stratagem_id == "endless-swarm":
		# Endless Swarm (Invasion Fleet): return up to D3+3 destroyed models.
		var die: int = int(roller.call()) if roller.is_valid() else 1
		var returned_count := ((int(die) - 1) % 3 + 1) + 3
		var restored := 0
		for model_var: Variant in state.get("units", {}).keys():
			if restored >= returned_count:
				break
			var dead_unit: Dictionary = state.units[model_var]
			if int(dead_unit.get("squad", -1)) != squad or int(dead_unit.get("wounds", 1)) > 0:
				continue
			if "CHARACTER" in str(dead_unit.get("keywords", [])).to_upper():
				continue
			dead_unit.wounds = int(dead_unit.get("max_wounds", 1))
			dead_unit.on_battlefield = true
			restored += 1
		return {"error": "", "cost_paid": cost, "stratagem": stratagem_id, "squad": squad, "returned_models": restored}
	return {"error": "", "cost_paid": cost, "stratagem": stratagem_id, "squad": squad}


# --- Unified dispatcher interactive hooks (Milestone B) ---

static func interactive_actions(state: Dictionary, player: int) -> Array:
	var out: Array = []
	if not enabled(state):
		return out
	if str(state.get("phase", "")) == "command" and not bool(state.tyranids.get("shadow_used", {}).get(player, false)):
		var has_synapse := false
		for unit_var: Variant in state.get("units", {}).values():
			var unit: Dictionary = unit_var
			if int(unit.get("owner", -1)) == player and int(unit.get("wounds", 0)) > 0 and bool(unit.get("on_battlefield", true)) and "SYNAPSE" in _upper_keywords(unit.get("keywords", [])):
				has_synapse = true
				break
		if has_synapse:
			out.append({"action_id": "shadow-in-the-warp", "label": "Shadow in the Warp", "cp_cost": 0, "capability_id": "shadow-in-the-warp", "summary": "Once per battle: each enemy unit takes a Battle-shock test (subtract 1 within 6 inches of SYNAPSE)."})
	for squad_var: Variant in state.get("squads", {}).keys():
		var squad := int(squad_var)
		if int(state.squads[squad].get("owner", -1)) == player and norn_applies(state, squad) and not bool(state.tyranids.get("protean_used", {}).get(squad, false)):
			out.append({"action_id": "protean-purpose", "label": "Protean Purpose", "cp_cost": 0, "capability_id": "protean-purpose", "squad": squad, "summary": "Once per battle for this Norn unit."})
	return out


static func execute_interactive_action(state: Dictionary, player: int, action_id: String, squad: int = -1, target_squad: int = -1, params: Dictionary = {}, roller: Callable = Callable()) -> Dictionary:
	match action_id:
		"shadow-in-the-warp":
			return use_shadow_in_the_warp(state, player)
		"protean-purpose":
			return use_protean_purpose(state, squad)
	return {"error": "Unknown Tyranids interactive action: " + action_id}

# --- Stratagem combat-effect table (Milestone C follow-up) ---
# Generated from verified Wahapedia 11e card texts (live pages, Oct 2026 books;
# see docs/verification/three-points-roadmap.md). Consumed by StratagemEffects.
const STRATAGEM_EFFECTS := {
	"ablative-carapace": {"fnp": 5},
	"adaptive-optimisation": {"duration": "turn"},
	"assassin-beasts": {"keywords": ["precision"], "melee_only": true},
	"broodguard-impulse": {"duration": "battle"},
	"catalytic-biofortification": {"fnp": 4, "fnp_mortal_only": true},
	"enfilading-emergence": {"keywords": ["sustained-hits:1", "ignores-cover"]},
	"overrun": {"consolidate_bonus": 3, "consolidate_normal_move": 6, "duration": "phase"},
	"imperative-dominance": {"duration": "turn"},
	"invisible-hunter": {"duration": "battle"},
	"parasitic-payload": {"fnp": 5, "damage_reduction": 1, "duration": "turn"},
	"predatory-imperative": {"duration": "turn"},
	"rampaging-monstrosities": {"hit_reroll": "all"},
	"rapid-regeneration": {"fnp": 6},
	"reinforced-hive-node": {"worsen_ap": 1},
	"savage-roar": {"wound_modifier_against": -1},
	"secure-biomass": {"crit_threshold": 5, "keywords": ["lethal-hits"], "melee_only": true},
	"surprise-assault": {"hit_modifier": 1, "wound_modifier": 1},
	"swarm-guided-salvoes": {"keywords": ["ignores-cover"], "ranged_only": true},
	"swarming-masses": {"crit_threshold": 5, "keywords": ["sustained-hits:1"]},
	"synaptic-channelling": {"duration": "turn"},
	"tanglestrike-rounds": {"duration": "turn"},
	"teeming-masses": {"hit_modifier_against": -1},
}

const STRATAGEM_FLAGS := {
	"bounding-advance": {"move_bonus": 6},
	"parasitic-payload": {"move_bonus": 2, "battleshock_enemy": true, "battleshock_range": 6, "duration": "turn"},
	"savage-roar": {"battleshock_enemy": true, "battleshock_range": 12},
	"surprise-assault": {"battleshock_enemy": true, "battleshock_range": 12},
}

const STRATAGEM_IMMEDIATES := {
	"endless-swarm": {"return_models": "D3+3"},
	"hypersensory-scillia": {"move_allowance": "6", "move_direction": "toward_enemy"},
	"invisible-hunter": {"redeploy_reserves": true},
	"rapacious-hunger": {"heal": "D3"},
	"replenishing-swarms": {"return_models": "D3+1", "heal": "D3+1"},
	"retreat-below": {"redeploy_reserves": true},
	"unending-waves": {"return_unit_reserves": true, "once_per_battle": true},
}
