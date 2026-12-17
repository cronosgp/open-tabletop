extends RefCounted
## Chaos Space Marines (000000012) faction rules: Dark Pacts (000008360),
## Veterans of the Long War (000000867: Focus of Hatred 000008959), Enhancements, Stratagems.

const Capabilities = preload("res://scripts/edition_11/capabilities.gd")
const EffectDescriptorEngine = preload("res://scripts/edition_11/effect_descriptor_engine.gd")
const Objectives = preload("res://scripts/edition_11/objectives.gd")
const DatasheetAbilities = preload("res://scripts/edition_11/chaos_space_marines_unit_abilities.gd")
const DetachmentStateScript = preload("res://scripts/edition_11/detachment_state.gd")

const ID := "chaos-space-marines-11e-veterans-v1"
const DETACHMENT_ID := "veterans-of-the-long-war"
const DEFINITION_PREFIX := "40kdc:11e:chaos-space-marines:"
const FACTION_NAME := "Chaos Space Marines"

const DARK_PACTS_ABILITY_ID := "000008360"

const DETACHMENTS := {
	"veterans-of-the-long-war": {"id": "veterans-of-the-long-war", "source_id": "000000867", "name": "Veterans of the Long War", "dp": 2, "force_dispositions": ["take-and-hold"], "ability_id": "000008959", "ability_name": "Focus of Hatred", "supported": true},
	"pactbound-zealots": {"id": "pactbound-zealots", "source_id": "000000751", "name": "Pactbound Zealots", "dp": 3, "force_dispositions": ["disruption", "priority-assets"], "ability_id": "000008362", "ability_name": "Marks of Chaos", "supported": true},
	"deceptors": {"id": "deceptors", "source_id": "000000868", "name": "Deceptors", "dp": 2, "force_dispositions": ["disruption"], "ability_id": "000008963", "ability_name": "Masters of Misdirection", "supported": true},
	"renegade-raiders": {"id": "renegade-raiders", "source_id": "000000869", "name": "Renegade Raiders", "dp": 3, "force_dispositions": ["priority-assets", "reconnaissance"], "ability_id": "000008967", "ability_name": "Raiders and Reavers", "supported": true},
	"dread-talons": {"id": "dread-talons", "source_id": "000000870", "name": "Dread Talons", "dp": 2, "force_dispositions": ["disruption"], "ability_id": "000008971", "ability_name": "Terror Descends (Aura)", "supported": true},
	"fellhammer-siege-host": {"id": "fellhammer-siege-host", "source_id": "000000871", "name": "Fellhammer Siege-host", "dp": 2, "force_dispositions": ["take-and-hold"], "ability_id": "000008975", "ability_name": "Iron Fortitude", "supported": true},
	"chaos-cult": {"id": "chaos-cult", "source_id": "000000872", "name": "Chaos Cult", "dp": 2, "force_dispositions": ["priority-assets"], "ability_id": "000008979", "ability_name": "Desperate Devotion", "supported": true},
	"soulforged-warpack": {"id": "soulforged-warpack", "source_id": "000000873", "name": "Soulforged Warpack", "dp": 2, "force_dispositions": ["take-and-hold"], "ability_id": "000008984", "ability_name": "Debt to the Soul Forge", "supported": true},
	"creations-of-bile": {"id": "creations-of-bile", "source_id": "000000991", "name": "Creations of Bile", "dp": 3, "force_dispositions": ["take-and-hold", "purge-the-foe"], "ability_id": "000009772", "ability_name": "Experimental Augmentations", "supported": true},
	"cabal-of-chaos": {"id": "cabal-of-chaos", "source_id": "000001058", "name": "Cabal of Chaos", "dp": 1, "force_dispositions": ["disruption"], "ability_id": "000010150", "ability_name": "Empyric Wellspring", "supported": true},
	"nightmare-hunt": {"id": "nightmare-hunt", "source_id": "000001122", "name": "Nightmare Hunt", "dp": 2, "force_dispositions": ["disruption"], "ability_id": "000010640", "ability_name": "Terror Made Manifest", "supported": true},
	"hurons-marauders": {"id": "hurons-marauders", "source_id": "000001133", "name": "Huron's Marauders", "dp": 3, "force_dispositions": ["disruption", "purge-the-foe"], "ability_id": "000010687", "ability_name": "Tyrannical Motivation", "supported": true},
	"renegade-warband": {"id": "renegade-warband", "source_id": "000001134", "name": "Renegade Warband", "dp": 2, "force_dispositions": ["priority-assets"], "ability_id": "000010693", "ability_name": "Twisted Doctrine", "supported": true},
	"warpstrike-champions": {"id": "warpstrike-champions", "source_id": "000001141", "name": "Warpstrike Champions", "dp": 2, "force_dispositions": ["disruption"], "ability_id": "000010738", "ability_name": "Warp Portals", "supported": true},
	"cult-of-the-arkifane": {"id": "cult-of-the-arkifane", "source_id": "000001142", "name": "Cult of the Arkifane", "dp": 2, "force_dispositions": ["priority-assets"], "ability_id": "000010742", "ability_name": "Soul Forge Boons", "supported": true},
	"devotees-of-destruction": {"id": "devotees-of-destruction", "source_id": "000001183", "name": "Devotees of Destruction", "dp": 1, "force_dispositions": ["priority-assets"], "ability_id": "000010983", "ability_name": "Rain of Ruin", "supported": true},
	"murdertalon-raiders": {"id": "murdertalon-raiders", "source_id": "000001184", "name": "Murdertalon Raiders", "dp": 1, "force_dispositions": ["reconnaissance"], "ability_id": "000010987", "ability_name": "Prey on the Weak", "supported": true},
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
	"cursed-fang": {"id": "000008964002", "name": "Cursed Fang", "cost": 10, "detachment": "deceptors", "target": "heretic-astartes"},
	"falsehood": {"id": "000008964003", "name": "Falsehood", "cost": 10, "detachment": "deceptors", "target": "chaos-lord"},
	"shroud-of-obfuscation": {"id": "000008964004", "name": "Shroud of Obfuscation", "cost": 15, "detachment": "deceptors", "target": "heretic-astartes"},
	"soul-link": {"id": "000008964005", "name": "Soul Link", "cost": 5, "detachment": "deceptors", "target": "heretic-astartes"},
	"eater-of-dread": {"id": "000008972002", "name": "Eater of Dread", "cost": 15, "detachment": "dread-talons"},
	"nights-shroud": {"id": "000008972003", "name": "Night’s Shroud", "cost": 10, "detachment": "dread-talons", "target": "chaos-lord"},
	"warp-fuelled-thrusters": {"id": "000008972004", "name": "Warp-fuelled Thrusters", "cost": 20, "detachment": "dread-talons", "target": "chaos-lord-jump-pack"},
	"willbreaker": {"id": "000008972005", "name": "Willbreaker", "cost": 10, "detachment": "dread-talons"},
	"bastion-plate": {"id": "000008976002", "name": "Bastion Plate", "cost": 10, "detachment": "fellhammer-siege-host", "target": "chaos-lord"},
	"iron-artifice": {"id": "000008976003", "name": "Iron Artifice", "cost": 10, "detachment": "fellhammer-siege-host", "target": "heretic-astartes"},
	"ironbound-enmity": {"id": "000008976004", "name": "Ironbound Enmity", "cost": 15, "detachment": "fellhammer-siege-host"},
	"warp-tracer": {"id": "000008976005", "name": "Warp Tracer", "cost": 20, "detachment": "fellhammer-siege-host"},
	"amulet-of-tainted-vigour": {"id": "000008981002", "name": "Amulet of Tainted Vigour", "cost": 20, "detachment": "chaos-cult", "target": "dark-apostle"},
	"cultists-brand": {"id": "000008981003", "name": "Cultist’s Brand", "cost": 30, "detachment": "chaos-cult", "target": "dark-apostle"},
	"incendiary-goad": {"id": "000008981004", "name": "Incendiary Goad", "cost": 25, "detachment": "chaos-cult", "target": "dark-apostle"},
	"warped-foresight": {"id": "000008981005", "name": "Warped Foresight", "cost": 10, "detachment": "chaos-cult", "target": "dark-apostle"},
	"forges-blessing": {"id": "000008985002", "name": "Forge’s Blessing", "cost": 20, "detachment": "soulforged-warpack", "target": "heretic-astartes"},
	"invigorated-mechatendrils": {"id": "000008985003", "name": "Invigorated Mechatendrils", "cost": 15, "detachment": "soulforged-warpack", "target": "warpsmith"},
	"tempting-addendum": {"id": "000008985004", "name": "Tempting Addendum", "cost": 40, "detachment": "soulforged-warpack", "target": "heretic-astartes"},
	"soul-harvester": {"id": "000008985005", "name": "Soul Harvester", "cost": 15, "detachment": "soulforged-warpack"},
	"surgical-precision": {"id": "000009773002", "name": "Surgical Precision", "cost": 10, "detachment": "creations-of-bile", "target": "heretic-astartes"},
	"living-carapace": {"id": "000009773003", "name": "Living Carapace", "cost": 15, "detachment": "creations-of-bile", "target": "chaos-lord"},
	"helm-of-all-seeing": {"id": "000009773004", "name": "Helm of All-seeing", "cost": 25, "detachment": "creations-of-bile", "target": "heretic-astartes"},
	"prime-test-subject": {"id": "000009773005", "name": "Prime Test Subject", "cost": 35, "detachment": "creations-of-bile", "target": "heretic-astartes"},
	"touched-by-the-warp": {"id": "000010151002", "name": "Touched by the Warp", "cost": 10, "detachment": "cabal-of-chaos", "target": "heretic-astartes"},
	"conduit-of-chaos": {"id": "000010151003", "name": "Conduit of Chaos", "cost": 20, "detachment": "cabal-of-chaos", "target": "heretic-astartes"},
	"greyveil-hex": {"id": "000010641002", "name": "Greyveil Hex", "cost": 25, "detachment": "nightmare-hunt", "target": "chaos-lord"},
	"warp-fuelled-thrusters-nightmare-hunt": {"id": "000010641003", "name": "Warp-fuelled Thrusters", "cost": 20, "detachment": "nightmare-hunt", "target": "chaos-lord-jump-pack"},
	"terrorglut-parasite": {"id": "000010641004", "name": "Terrorglut Parasite", "cost": 20, "detachment": "nightmare-hunt"},
	"sorrowscent-vulture": {"id": "000010641005", "name": "Sorrowscent Vulture", "cost": 35, "detachment": "nightmare-hunt", "target": "chaos-lord"},
	"voice-of-the-tyrant": {"id": "000010688002", "name": "Voice of the Tyrant", "cost": 25, "detachment": "hurons-marauders", "target": "heretic-astartes"},
	"raid-leader": {"id": "000010688003", "name": "Raid Leader", "cost": 20, "detachment": "hurons-marauders", "target": "heretic-astartes"},
	"dread-reputation": {"id": "000010688004", "name": "Dread Reputation", "cost": 25, "detachment": "hurons-marauders", "target": "heretic-astartes"},
	"eager-for-bloodshed": {"id": "000010688005", "name": "Eager for Bloodshed", "cost": 30, "detachment": "hurons-marauders"},
	"weaponised-hatred": {"id": "000010694002", "name": "Weaponised Hatred", "cost": 35, "detachment": "renegade-warband"},
	"eyes-of-the-hunter": {"id": "000010694003", "name": "Eyes of the Hunter", "cost": 15, "detachment": "renegade-warband"},
	"fratricidal-trophies": {"id": "000010694004", "name": "Fratricidal Trophies", "cost": 5, "detachment": "renegade-warband", "target": "heretic-astartes"},
	"empyric-symbiote": {"id": "000010694005", "name": "Empyric Symbiote", "cost": 15, "detachment": "renegade-warband"},
	"infernal-fulgurite": {"id": "000010739002", "name": "Infernal Fulgurite", "cost": 20, "detachment": "warpstrike-champions", "target": "heretic-astartes"},
	"eye-of-the-warp": {"id": "000010739003", "name": "Eye of the Warp", "cost": 15, "detachment": "warpstrike-champions"},
	"akshurs-binding-runes": {"id": "000010739004", "name": "Akshur’s Binding Runes", "cost": 20, "detachment": "warpstrike-champions"},
	"tzagulla": {"id": "000010739005", "name": "Tzagulla", "cost": 25, "detachment": "warpstrike-champions"},
	"wyredjinn": {"id": "000010743002", "name": "Wyredjinn", "cost": 25, "detachment": "cult-of-the-arkifane", "target": "heretic-astartes"},
	"cybinfernal-font": {"id": "000010743003", "name": "Cybinfernal Font", "cost": 20, "detachment": "cult-of-the-arkifane", "target": "heretic-astartes"},
	"mark-of-the-soul-forges": {"id": "000010743004", "name": "Mark of the Soul Forges", "cost": 20, "detachment": "cult-of-the-arkifane", "target": "heretic-astartes"},
	"crown-of-worms": {"id": "000010743005", "name": "Crown of Worms", "cost": 15, "detachment": "cult-of-the-arkifane", "target": "warpsmith"},
	"pact-of-destruction": {"id": "000010984002", "name": "Pact of Destruction", "cost": 15, "detachment": "devotees-of-destruction", "target": "warpsmith"},
	"eye-of-oblivion": {"id": "000010984003", "name": "Eye of Oblivion", "cost": 20, "detachment": "devotees-of-destruction", "target": "warpsmith"},
	"shadowcowl-talisman": {"id": "000010988002", "name": "Shadowcowl Talisman", "cost": 20, "detachment": "murdertalon-raiders", "target": "chaos-lord-jump-pack"},
	"pact-of-cursed-pinions": {"id": "000010988003", "name": "Pact of Cursed Pinions", "cost": 20, "detachment": "murdertalon-raiders", "target": "chaos-lord-jump-pack"},
}

const ENHANCEMENT_ELIGIBLE_SLUGS: Array[String] = []

const SUPPORTED_DETACHMENT_CAPABILITIES: Array[String] = [
	"veterans-of-the-long-war", "pactbound-zealots", "deceptors", "renegade-raiders",
	"dread-talons", "fellhammer-siege-host", "chaos-cult", "soulforged-warpack",
	"creations-of-bile", "cabal-of-chaos", "nightmare-hunt", "hurons-marauders",
	"renegade-warband", "warpstrike-champions", "cult-of-the-arkifane",
	"devotees-of-destruction", "murdertalon-raiders",
]

## Datasheet unit abilities implemented by chaos_space_marines_unit_abilities.gd.
const DATASHEET_CAPABILITIES: Array[String] = [
	"the-warmaster", "dark-destiny", "supreme-commander", "paragon-of-hatred", "mark-of-chaos-ascendant", "lord-of-the-traitor-legions",
	"lord-of-badab", "hamadryas-knowledge", "agent-of-discord", "guns-blazing", "enhanced-warriors", "surgeon-acolyte", "chirurgeon",
	"lord-of-chaos", "chance-for-glory", "formidably-resilient", "dark-zealotry", "demagogue", "malign-sacrifice",
	"dark-blessing", "ascended-daemon", "daemonic-allegiance", "khorne", "tzeentch", "nurgle", "slaanesh",
	"prescience", "gift-of-chaos", "chaos-familiar", "warptime", "death-hex", "warpsmith", "master-of-mechanisms",
	"enrage-machine-spirits", "for-the-dark-gods", "despoilers", "chaos-icon", "chosen-marauders", "unholy-bloodshed",
	"dark-ascension", "devoted-to-destruction", "self-repair", "rapid-assault", "fearsome", "terrifying-assault",
	"warp-strike", "mind-breaking-mutations", "airborne-predator", "assault-ramp", "destructor", "siege-shield",
	"warp-rift-firepower", "stabilisation-talons", "daemonic-ordnance", "siege-crawler", "scuttling-walker", "daemonforge",
	"plough-through-the-enemy", "head-taker", "herald-of-the-apocalypse", "daemonkin", "sacrificial-dagger",
	"corrupt-machine-spirits", "spirit-thief", "warp-sighted-butcher", "trophy-taker", "soul-eater", "malevolent-locus",
	"malign-cover", "fortification", "bestial-raiders", "faithful-flock", "dark-ritual", "howling-horde", "annihilator",
	"brutal-example", "mutated-bodyguard", "twisted-defence-force", "unholy-mechanisms", "reorder-reality",
	"indentured-daemon-engines", "daemonic-destruction", "flying-horror", "cruel-hunter", "fiery-faith", "cursed-flames",
	"visions-of-suffering", "voice-eater", "attached-unit", "choice-samples", "fleet-command", "plunder", "trophy-takers",
	"brutal-raider", "raiders-due", "headlong-destruction", "architect-of-ruin", "crushing-charge",
]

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
	"profane-zeal": {"id": "000008358004", "name": "PROFANE ZEAL", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "pactbound-zealots"},
	"skinshift": {"id": "000008358005", "name": "SKINSHIFT", "cost": 1, "turn": "own", "phase": ["command"], "detachment": "pactbound-zealots"},
	"eye-of-the-gods": {"id": "000008358002", "name": "EYE OF THE GODS", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "pactbound-zealots"},
	"torpefying-refrain": {"id": "000008358006", "name": "TORPEFYING REFRAIN", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "pactbound-zealots"},
	"festering-miasma": {"id": "000008358007", "name": "FESTERING MIASMA", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": "pactbound-zealots"},
	"eternal-hate": {"id": "000008358003", "name": "ETERNAL HATE", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "pactbound-zealots"},
	"pick-them-off": {"id": "000008965004", "name": "PICK THEM OFF", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "deceptors"},
	"from-all-sides": {"id": "000008965003", "name": "FROM ALL SIDES", "cost": 1, "turn": "own", "phase": ["charge"], "detachment": "deceptors"},
	"coils-of-deception": {"id": "000008965005", "name": "COILS OF DECEPTION", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "deceptors"},
	"relentless-pursuit": {"id": "000008965006", "name": "RELENTLESS PURSUIT", "cost": 1, "turn": "opponent", "phase": ["movement"], "detachment": "deceptors"},
	"scrambled-coordinates": {"id": "000008965007", "name": "SCRAMBLED COORDINATES", "cost": 1, "turn": "opponent", "phase": ["movement"], "detachment": "deceptors"},
	"detonator": {"id": "000008965002", "name": "DETONATOR", "cost": 1, "turn": "either", "phase": ["any"], "detachment": "deceptors"},
	"pitiless-hunters": {"id": "000008973004", "name": "PITILESS HUNTERS", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "dread-talons"},
	"depthless-cruelty": {"id": "000008973002", "name": "DEPTHLESS CRUELTY", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "dread-talons"},
	"bloody-example": {"id": "000008973003", "name": "BLOODY EXAMPLE", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "dread-talons"},
	"merciless-pursuit": {"id": "000008973007", "name": "MERCILESS PURSUIT", "cost": 1, "turn": "opponent", "phase": ["movement"], "detachment": "dread-talons"},
	"relentless-terror": {"id": "000008973005", "name": "RELENTLESS TERROR", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "dread-talons"},
	"screaming-descent": {"id": "000008973006", "name": "SCREAMING DESCENT", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "dread-talons"},
	"pitiless-cannonade": {"id": "000008977004", "name": "PITILESS CANNONADE", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "fellhammer-siege-host"},
	"point-blank-destruction": {"id": "000008977005", "name": "POINT-BLANK DESTRUCTION", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "fellhammer-siege-host"},
	"persistent-assailants": {"id": "000008977002", "name": "PERSISTENT ASSAILANTS", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "fellhammer-siege-host"},
	"brutal-attrition": {"id": "000008977003", "name": "BRUTAL ATTRITION", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "fellhammer-siege-host"},
	"steadfast-determination": {"id": "000008977006", "name": "STEADFAST DETERMINATION", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": "fellhammer-siege-host"},
	"siegecraft": {"id": "000008977007", "name": "SIEGECRAFT", "cost": 1, "turn": "opponent", "phase": ["charge"], "detachment": "fellhammer-siege-host"},
	"chosen-for-glory": {"id": "000008982002", "name": "CHOSEN FOR GLORY", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "chaos-cult"},
	"infernal-sacrifice": {"id": "000008982004", "name": "INFERNAL SACRIFICE", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "chaos-cult"},
	"crazed-focus": {"id": "000008982005", "name": "CRAZED FOCUS", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "chaos-cult"},
	"selfless-demise": {"id": "000008982003", "name": "SELFLESS DEMISE", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "chaos-cult"},
	"reckless-haste": {"id": "000008982006", "name": "RECKLESS HASTE", "cost": 1, "turn": "own", "phase": ["charge"], "detachment": "chaos-cult"},
	"mortal-thralls": {"id": "000008982007", "name": "MORTAL THRALLS", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": "chaos-cult"},
	"desperate-pledge": {"id": "000008986002", "name": "DESPERATE PLEDGE", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "soulforged-warpack"},
	"daemonic-possession": {"id": "000008986004", "name": "DAEMONIC POSSESSION", "cost": 1, "turn": "own", "phase": ["command"], "detachment": "soulforged-warpack"},
	"predatory-pursuit": {"id": "000008986006", "name": "PREDATORY PURSUIT", "cost": 1, "turn": "opponent", "phase": ["movement"], "detachment": "soulforged-warpack"},
	"feeding-frenzy": {"id": "000008986007", "name": "FEEDING FRENZY", "cost": 1, "turn": "opponent", "phase": ["movement"], "detachment": "soulforged-warpack"},
	"glut-of-souls": {"id": "000008986003", "name": "GLUT OF SOULS", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "soulforged-warpack"},
	"unstoppable-rampage": {"id": "000008986005", "name": "UNSTOPPABLE RAMPAGE", "cost": 1, "turn": "own", "phase": ["movement", "charge"], "detachment": "soulforged-warpack"},
	"specimens-for-the-spider": {"id": "000009774004", "name": "SPECIMENS FOR THE SPIDER", "cost": 2, "turn": "either", "phase": ["fight"], "detachment": "creations-of-bile"},
	"masters-are-watching": {"id": "000009774003", "name": "MASTERS ARE WATCHING", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "creations-of-bile"},
	"autostimulants": {"id": "000009774007", "name": "AUTOSTIMULANTS", "cost": 1, "turn": "own", "phase": ["charge"], "detachment": "creations-of-bile"},
	"diabolic-regeneration": {"id": "000009774006", "name": "DIABOLIC REGENERATION", "cost": 1, "turn": "own", "phase": ["command"], "detachment": "creations-of-bile"},
	"delayed-mutations": {"id": "000009774005", "name": "DELAYED MUTATIONS", "cost": 2, "turn": "own", "phase": ["command"], "detachment": "creations-of-bile"},
	"monstrous-visages": {"id": "000009774002", "name": "MONSTROUS VISAGES", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "creations-of-bile"},
	"infernal-vigour": {"id": "000010152002", "name": "INFERNAL VIGOUR", "cost": 1, "turn": "own", "phase": ["command"], "detachment": "cabal-of-chaos"},
	"fleshy-curse": {"id": "000010152003", "name": "FLESHY CURSE", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "cabal-of-chaos"},
	"wreathed-in-warpflame": {"id": "000010152004", "name": "WREATHED IN WARPFLAME", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "cabal-of-chaos"},
	"prey-on-the-weak": {"id": "000010642003", "name": "PREY ON THE WEAK", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "nightmare-hunt"},
	"sadistic-display": {"id": "000010642004", "name": "SADISTIC DISPLAY", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "nightmare-hunt"},
	"malicious-surge": {"id": "000010642005", "name": "MALICIOUS SURGE", "cost": 1, "turn": "own", "phase": ["charge"], "detachment": "nightmare-hunt"},
	"horrific-incursion": {"id": "000010642007", "name": "HORRIFIC INCURSION", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "nightmare-hunt"},
	"relentless-terror-nightmare-hunt": {"id": "000010642006", "name": "RELENTLESS TERROR", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "nightmare-hunt"},
	"talons-sunk-deep": {"id": "000010642002", "name": "TALONS SUNK DEEP", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "nightmare-hunt"},
	"reavers-flurry": {"id": "000010689005", "name": "REAVERS’ FLURRY", "cost": 1, "turn": "own", "phase": ["fight"], "detachment": "hurons-marauders"},
	"hardened-killers": {"id": "000010689002", "name": "HARDENED KILLERS", "cost": 1, "turn": "own", "phase": ["command"], "detachment": "hurons-marauders"},
	"seize-the-prize": {"id": "000010689004", "name": "SEIZE THE PRIZE", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "hurons-marauders"},
	"at-the-tyrants-command": {"id": "000010689003", "name": "AT THE TYRANT’S COMMAND", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "hurons-marauders"},
	"to-the-favoured-the-spoils": {"id": "000010689006", "name": "TO THE FAVOURED THE SPOILS", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": "hurons-marauders"},
	"encircling-surge": {"id": "000010689007", "name": "ENCIRCLING SURGE", "cost": 1, "turn": "opponent", "phase": ["fight"], "detachment": "hurons-marauders"},
	"corrupted-munitions": {"id": "000010695006", "name": "CORRUPTED MUNITIONS", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "renegade-warband"},
	"vengeful-destruction": {"id": "000010695003", "name": "VENGEFUL DESTRUCTION", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "renegade-warband"},
	"never-outgunned": {"id": "000010695002", "name": "NEVER OUTGUNNED", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "renegade-warband"},
	"renegade-claim": {"id": "000010695005", "name": "RENEGADE CLAIM", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "renegade-warband"},
	"reavers-reaction": {"id": "000010695007", "name": "REAVERS’ REACTION", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": "renegade-warband"},
	"undying-hatred": {"id": "000010695004", "name": "UNDYING HATRED", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "renegade-warband"},
	"portal-of-spite": {"id": "000010740007", "name": "PORTAL OF SPITE", "cost": 1, "turn": "own", "phase": ["charge"], "detachment": "warpstrike-champions"},
	"empyric-dislocation": {"id": "000010740002", "name": "EMPYRIC DISLOCATION", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "warpstrike-champions"},
	"siegebreaker-strike": {"id": "000010740006", "name": "SIEGEBREAKER STRIKE", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "warpstrike-champions"},
	"warp-flicker": {"id": "000010740004", "name": "WARP FLICKER", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "warpstrike-champions"},
	"warp-tainted": {"id": "000010740005", "name": "WARP-TAINTED", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "warpstrike-champions"},
	"armour-of-corruption": {"id": "000010740003", "name": "ARMOUR OF CORRUPTION", "cost": 2, "turn": "opponent", "phase": ["fight"], "detachment": "warpstrike-champions"},
	"soul-tally-offering": {"id": "000010744004", "name": "SOUL-TALLY OFFERING", "cost": 2, "turn": "either", "phase": ["shooting", "fight"], "detachment": "cult-of-the-arkifane"},
	"touch-of-the-arkifane": {"id": "000010744002", "name": "TOUCH OF THE ARKIFANE", "cost": 1, "turn": "either", "phase": ["any"], "detachment": "cult-of-the-arkifane"},
	"balefire-boon": {"id": "000010744003", "name": "BALEFIRE BOON", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "cult-of-the-arkifane"},
	"biomechanoid-regeneration": {"id": "000010744005", "name": "BIOMECHANOID REGENERATION", "cost": 1, "turn": "own", "phase": ["command"], "detachment": "cult-of-the-arkifane"},
	"unholy-fortitude": {"id": "000010744007", "name": "UNHOLY FORTITUDE", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": "cult-of-the-arkifane"},
	"forge-fire-surge": {"id": "000010744006", "name": "FORGE-FIRE SURGE", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "cult-of-the-arkifane"},
	"undying-hatred-devotees-of-destruction": {"id": "000010985004", "name": "UNDYING HATRED", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": "devotees-of-destruction"},
	"snare-of-fire": {"id": "000010985003", "name": "SNARE OF FIRE", "cost": 1, "turn": "opponent", "phase": ["movement"], "detachment": "devotees-of-destruction"},
	"ruinations-bounty": {"id": "000010985002", "name": "RUINATION’S BOUNTY", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "devotees-of-destruction"},
	"warp-twisted-terrors": {"id": "000010989004", "name": "WARP-TWISTED TERRORS", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "murdertalon-raiders"},
	"plunging-talons": {"id": "000010989002", "name": "PLUNGING TALONS", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "murdertalon-raiders"},
	"raking-pass": {"id": "000010989003", "name": "RAKING PASS", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "murdertalon-raiders"},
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

static func _slug_of(identity: String) -> String:
	return identity.get_slice(":", 3) if identity.count(":") >= 3 else identity

static func _unit_has_keyword(unit: Dictionary, keyword: String) -> bool:
	return keyword.strip_edges().to_upper() in _upper_keywords(unit.get("keywords", []))

static func _squad_has_keyword(state: Dictionary, squad: int, keyword: String) -> bool:
	for unit: Dictionary in _squad_units(state, squad, true):
		if _unit_has_keyword(unit, keyword): return true
	return false

static func _squad_has_enhancement(state: Dictionary, squad: int, enhancement_id: String) -> bool:
	for unit: Dictionary in _squad_units(state, squad, true):
		if str(unit.get("enhancement_id", "")) == enhancement_id: return true
	return false

static func _battle_shocked(state: Dictionary, squad: int) -> bool:
	return bool(state.get("squads", {}).get(squad, {}).get("battle_shocked", false))

# ---------------------------------------------------------------------------
# Secondary detachments (Track B)
# ---------------------------------------------------------------------------

# --- Pactbound Zealots: Marks of Chaos --------------------------------

static func select_mark(state: Dictionary, squad: int, mark: String) -> Dictionary:
	if not enabled(state) or not has_detachment(state, _squad_owner(state, squad), "pactbound-zealots"):
		return {"error": "Marks of Chaos require the Pactbound Zealots detachment."}
	if mark not in ["khorne", "tzeentch", "nurgle", "slaanesh", "chaos-undivided"]:
		return {"error": "Unknown Mark of Chaos: %s" % mark}
	state.chaos_space_marines.marks[squad] = mark
	return {"ok": true, "mark": mark}

static func mark_active(state: Dictionary, squad: int, mark: String) -> bool:
	return str(state.get("chaos_space_marines", {}).get("marks", {}).get(squad, "")) == mark

# --- Deceptors: Masters of Misdirection -------------------------------

static func deceptors_infiltrators_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "deceptors") \
		and (_squad_has_keyword(state, squad, "LEGIONARIES") or _squad_has_keyword(state, squad, "CULTIST MOB"))

# --- Dread Talons: Terror Descends (Aura) -----------------------------

static func dread_talons_battle_shock_penalty() -> int:
	return -1

static func dread_talons_battle_shock_applies(state: Dictionary, enemy_squad: int) -> bool:
	if not enabled(state):
		return false
	var owner := _squad_owner(state, enemy_squad)
	var status: Dictionary = state.get("squads", {}).get(enemy_squad, {})
	var starting := int(status.get("starting_strength", 1))
	var alive := _squad_units(state, enemy_squad, true).size()
	return alive < starting

# --- Fellhammer Siege-host: Iron Fortitude ----------------------------

static func fellhammer_wound_modifier(state: Dictionary, target_squad: int, strength: int, toughness: int, melee: bool) -> int:
	if not enabled(state) or melee or not has_detachment(state, _squad_owner(state, target_squad), "fellhammer-siege-host"):
		return 0
	if _squad_has_keyword(state, target_squad, "DAMNED"):
		return 0
	return -1 if strength > toughness else 0

# --- Chaos Cult: Desperate Devotion -----------------------------------

static func desperate_pact(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not has_detachment(state, _squad_owner(state, squad), "chaos-cult"):
		return {"error": "Desperate Pacts require the Chaos Cult detachment."}
	if not _squad_has_keyword(state, squad, "DAMNED"):
		return {"error": "Desperate Pacts require a Damned unit."}
	state.chaos_space_marines.desperate_pacts[squad] = {"turn": int(state.get("turn", 0))}
	return {"ok": true, "move_bonus": 2.0, "charge_bonus": 2}

static func desperate_pact_active(state: Dictionary, squad: int) -> bool:
	var record: Variant = state.get("chaos_space_marines", {}).get("desperate_pacts", {}).get(squad, null)
	return record != null

# --- Soulforged Warpack: Debt to the Soul Forge -----------------------

static func invoke_contract(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not has_detachment(state, _squad_owner(state, squad), "soulforged-warpack"):
		return {"error": "Soul Forge contracts require the Soulforged Warpack detachment."}
	if not (_squad_has_keyword(state, squad, "DAEMON") and _squad_has_keyword(state, squad, "VEHICLE")):
		return {"error": "Soul Forge contracts require a Heretic Astartes Daemon Vehicle unit."}
	state.chaos_space_marines.contracts[squad] = {"turn": int(state.get("turn", 0))}
	return {"ok": true, "wound_bonus": 1, "melee_attacks_bonus": 2}

static func contract_active(state: Dictionary, squad: int) -> bool:
	var record: Variant = state.get("chaos_space_marines", {}).get("contracts", {}).get(squad, null)
	return record != null

# --- Creations of Bile: Experimental Augmentations --------------------

static func select_augmentations(state: Dictionary, owner: int, augmentations: Array) -> Dictionary:
	if not enabled(state) or not has_detachment(state, owner, "creations-of-bile"):
		return {"error": "Experimental Augmentations require the Creations of Bile detachment."}
	state.chaos_space_marines.marks["augmentations-%d" % owner] = augmentations
	return {"ok": true, "augmentations": augmentations}

static func augmentation_active(state: Dictionary, owner: int, augmentation: String) -> bool:
	var list: Variant = state.get("chaos_space_marines", {}).get("marks", {}).get("augmentations-%d" % owner, [])
	return list is Array and augmentation in list

# --- Cabal of Chaos: Empyric Wellspring -------------------------------

static func cabal_tokens(state: Dictionary, owner: int) -> int:
	return int(state.get("chaos_space_marines", {}).get("cabal_tokens", {}).get(owner, 0))

static func gain_cabal_token(state: Dictionary, owner: int, amount: int = 1) -> int:
	state.chaos_space_marines.cabal_tokens[owner] = cabal_tokens(state, owner) + maxi(0, amount)
	return cabal_tokens(state, owner)

static func spend_cabal_token(state: Dictionary, owner: int) -> bool:
	if cabal_tokens(state, owner) <= 0:
		return false
	state.chaos_space_marines.cabal_tokens[owner] = cabal_tokens(state, owner) - 1
	return true

# --- Nightmare Hunt: Terror Made Manifest -----------------------------

static func terror_made_manifest_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "nightmare-hunt") \
		and _squad_has_keyword(state, squad, "HERETIC ASTARTES")

# --- Huron's Marauders: Tyrannical Motivation -------------------------

static func select_vendetta_target(state: Dictionary, owner: int, enemy_squad: int) -> Dictionary:
	if not enabled(state) or not has_detachment(state, owner, "hurons-marauders"):
		return {"error": "Tyrannical Motivation requires Huron's Marauders."}
	state.chaos_space_marines.vendetta[owner] = enemy_squad
	return {"ok": true, "target": enemy_squad}

static func vendetta_target(state: Dictionary, owner: int) -> int:
	return int(state.get("chaos_space_marines", {}).get("vendetta", {}).get(owner, -1))

# --- Renegade Warband: Twisted Doctrine -------------------------------

static func select_doctrine(state: Dictionary, owner: int, doctrine: String) -> Dictionary:
	if not enabled(state) or not has_detachment(state, owner, "renegade-warband"):
		return {"error": "Twisted Doctrine requires the Renegade Warband detachment."}
	state.chaos_space_marines.marks["doctrine-%d" % owner] = doctrine
	return {"ok": true, "doctrine": doctrine}

static func twisted_doctrine_applies(state: Dictionary, owner: int) -> bool:
	return enabled(state) and has_detachment(state, owner, "renegade-warband") \
		and state.get("chaos_space_marines", {}).get("marks", {}).has("doctrine-%d" % owner)

# --- Warpstrike Champions: Warp Portals -------------------------------

static func place_warp_portal(state: Dictionary, owner: int, position: Vector2) -> Dictionary:
	if not enabled(state) or not has_detachment(state, owner, "warpstrike-champions"):
		return {"error": "Warp Portals require the Warpstrike Champions detachment."}
	if not state.chaos_space_marines.warp_portals.has(owner):
		state.chaos_space_marines.warp_portals[owner] = []
	var portals: Array = state.chaos_space_marines.warp_portals[owner]
	portals.append(position)
	state.chaos_space_marines.warp_portals[owner] = portals
	return {"ok": true, "portals": portals.size()}

static func warp_portal_ingress_applies(state: Dictionary, squad: int, position: Vector2) -> bool:
	if not enabled(state) or not has_detachment(state, _squad_owner(state, squad), "warpstrike-champions"):
		return false
	var portals: Array = state.get("chaos_space_marines", {}).get("warp_portals", {}).get(_squad_owner(state, squad), [])
	for portal: Variant in portals:
		if position.distance_to(portal) <= 6.0:
			return true
	return false

# --- Cult of the Arkifane: Soul Forge Boons ---------------------------

static func soul_forge_boon_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "cult-of-the-arkifane") \
		and (_squad_has_keyword(state, squad, "SOUL FORGE") or _squad_has_enhancement(state, squad, "cybinfernal-font"))

# --- Devotees of Destruction: Rain of Ruin ----------------------------

static func rain_of_ruin_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "devotees-of-destruction") \
		and _squad_has_keyword(state, squad, "WARPSMITH")

# --- Murdertalon Raiders: Prey on the Weak ----------------------------

static func prey_on_the_weak_applies(state: Dictionary, enemy_squad: int) -> bool:
	if not enabled(state) or not state.get("squads", {}).has(enemy_squad):
		return false
	var status: Dictionary = state.squads[enemy_squad]
	var starting := int(status.get("starting_strength", 0))
	if starting <= 0:
		return false
	var alive := _squad_units(state, enemy_squad, true)
	if alive.is_empty():
		return false
	if starting == 1:
		var only: Dictionary = alive[0]
		return int(only.get("wounds", 0)) * 2 <= int(only.get("max_wounds", only.get("wounds", 1)))
	return alive.size() * 2 <= starting

static func is_faction_player(state: Dictionary, owner: int) -> bool:
	for id_var: Variant in state.get("units", {}):
		var u: Dictionary = state.units[id_var]
		if int(u.get("owner", -1)) == owner and _unit_is_csm(u): return true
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
	state["chaos_space_marines"] = {
		"enabled": true,
		"detachments": det_map,
		"dark_pacts": {},
		"focus_targets": {},
		"desperate_pacts": {},
		"contracts": {},
		"marks": {},
		"vendetta": {},
		"cabal_tokens": {1: 0, 2: 0},
		"warp_portals": {},
		"used_once": {},
	}
	DatasheetAbilities.ensure_state(state)
	Capabilities.admit(state, "dark-pacts", ID)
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
	for capability: String in DATASHEET_CAPABILITIES:
		Capabilities.admit(state, capability, DatasheetAbilities.ID)
	for sq_var: Variant in state.get("squads", {}):
		var sq := int(sq_var)
		if _squad_is_csm(state, sq):
			Capabilities.admit_squad(state, sq, "dark-pacts")
			for capability: String in DATASHEET_CAPABILITIES:
				Capabilities.admit_squad(state, sq, capability)

static func enabled(state: Dictionary) -> bool:
	return state.get("chaos_space_marines", {}).get("enabled", false)

static func detachment_for(state: Dictionary, owner: int) -> String:
	return str(state.get("chaos_space_marines", {}).get("detachments", {}).get(owner, DETACHMENT_ID))

static func detachments_for(state: Dictionary, owner: int) -> Array[String]:
	if not enabled(state):
		return []
	return DetachmentStateScript.owner_detachments(state, owner, detachment_for(state, owner))

static func has_detachment(state: Dictionary, owner: int, detachment_id: String) -> bool:
	if not enabled(state):
		return false
	return DetachmentStateScript.has_detachment(state, owner, detachment_id, detachment_for(state, owner))

static func start_battle_round(state: Dictionary) -> void:
	if not enabled(state): return
	DatasheetAbilities.start_battle_round(state)

static func start_command(state: Dictionary) -> void:
	if not enabled(state): return
	DatasheetAbilities.start_command(state)
	var active := int(state.get("active", -1))
	state.chaos_space_marines.dark_pacts.erase(active)
	state.chaos_space_marines.focus_targets.erase(active)

static func end_turn(state: Dictionary) -> void:
	if not enabled(state): return
	DatasheetAbilities.end_turn(state)
	var active := int(state.get("active", -1))
	state.chaos_space_marines.dark_pacts.erase(active)

static func select_focus_target(state: Dictionary, owner: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not has_detachment(state, owner, DETACHMENT_ID):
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
	var cp_gain := DatasheetAbilities.dark_destiny_cp_gain(state, squad, ld_roll, failed)
	return {"ok": true, "pact": pact, "passed": not failed, "mortal_wounds": mw_applied, "cp": cp_gain}

static func hit_reroll(state: Dictionary, squad: int, model_id: int, target_squad: int, melee: bool, weapon_keywords: Dictionary = {}) -> String:
	if not enabled(state) or not _squad_is_csm(state, squad):
		return "none"
	var owner := _squad_owner(state, squad)
	if has_detachment(state, owner, DETACHMENT_ID) and int(state.chaos_space_marines.get("focus_targets", {}).get(owner, -1)) == target_squad:
		return "all"
	var result: String = DatasheetAbilities.hit_reroll(state, squad, model_id, target_squad, melee, weapon_keywords)
	if result == "none":
		if _squad_has_enhancement(state, squad, "fratricidal-trophies"):
			result = "all"
		elif mark_active(state, squad, "chaos-undivided"):
			result = "ones"
	return result

static func wound_reroll(state: Dictionary, squad: int, model_id: int, target_squad: int, melee: bool) -> String:
	if not enabled(state) or not _squad_is_csm(state, squad):
		return "none"
	return DatasheetAbilities.wound_reroll(state, squad, model_id, target_squad, melee)

static func hit_bonus(state: Dictionary, squad: int, model_id: int, target_squad: int, melee: bool) -> int:
	return DatasheetAbilities.hit_bonus(state, squad, model_id, target_squad, melee) if enabled(state) else 0

static func defender_hit_modifier(state: Dictionary, target_squad: int, melee: bool) -> int:
	return DatasheetAbilities.defender_hit_modifier(state, target_squad, melee) if enabled(state) else 0

static func attacker_wound_modifier(state: Dictionary, squad: int, model_id: int, target_squad: int, melee: bool) -> int:
	if not enabled(state):
		return 0
	var bonus := 0
	if contract_active(state, squad):
		bonus += 1
	if _squad_has_enhancement(state, squad, "ironbound-enmity") and _squad_within_any_objective(state, squad):
		bonus += 1
	return bonus + DatasheetAbilities.attacker_wound_modifier(state, squad, model_id, target_squad, melee)

static func defender_wound_modifier(state: Dictionary, target_squad: int, strength: int, toughness: int, melee: bool) -> int:
	return fellhammer_wound_modifier(state, target_squad, strength, toughness, melee)

static func free_damage_reroll(state: Dictionary, model_id: int, target_squad: int, melee: bool) -> bool:
	return DatasheetAbilities.free_damage_reroll(state, model_id, target_squad, melee) if enabled(state) else false

static func charge_modifier(state: Dictionary, squad: int) -> int:
	if not enabled(state):
		return 0
	var modifier := DatasheetAbilities.charge_modifier(state, squad)
	if desperate_pact_active(state, squad):
		modifier += 2
	if _squad_has_enhancement(state, squad, "empyric-symbiote"):
		modifier += 1
	return modifier

static func advance_bonus(state: Dictionary, squad: int) -> int:
	return DatasheetAbilities.advance_bonus(state, squad) if enabled(state) else 0

static func can_reroll_advance(state: Dictionary, squad: int) -> bool:
	return enabled(state) and DatasheetAbilities.can_reroll_advance(state, squad)

static func can_reroll_charge(state: Dictionary, squad: int) -> bool:
	return enabled(state) and DatasheetAbilities.can_reroll_charge(state, squad)

static func charge_after_advance(state: Dictionary, squad: int) -> bool:
	return enabled(state) and DatasheetAbilities.charge_after_advance(state, squad)

static func charge_after_fallback(state: Dictionary, squad: int) -> bool:
	return enabled(state) and DatasheetAbilities.charge_after_fallback(state, squad)

static func shoot_after_fallback(state: Dictionary, squad: int) -> bool:
	return enabled(state) and DatasheetAbilities.shoot_after_fallback(state, squad)

static func move_bonus(state: Dictionary, squad: int) -> float:
	if not enabled(state):
		return 0.0
	var bonus := DatasheetAbilities.move_bonus(state, squad)
	if desperate_pact_active(state, squad):
		bonus += 2.0
	if augmentation_active(state, _squad_owner(state, squad), "hyperadrenal-infusion"):
		bonus += 2.0
	return bonus

static func move_penalty(state: Dictionary, squad: int) -> float:
	return DatasheetAbilities.move_penalty(state, squad) if enabled(state) else 0.0

static func unit_has_stealth(state: Dictionary, target_squad: int) -> bool:
	if not enabled(state):
		return false
	if _squad_has_enhancement(state, target_squad, "nights-shroud") \
			or _squad_has_enhancement(state, target_squad, "greyveil-hex") \
			or _squad_has_enhancement(state, target_squad, "shroud-of-obfuscation"):
		return true
	return DatasheetAbilities.unit_has_stealth(state, target_squad)

static func unit_has_cover(state: Dictionary, target_squad: int) -> bool:
	return enabled(state) and DatasheetAbilities.unit_has_cover(state, target_squad)

static func ignores_cover(state: Dictionary, squad: int, target_squad: int, melee: bool) -> bool:
	return enabled(state) and DatasheetAbilities.ignores_cover(state, squad, target_squad, melee)

static func ignores_bs_modifiers(state: Dictionary, squad: int, melee: bool) -> bool:
	return enabled(state) and DatasheetAbilities.ignores_bs_modifiers(state, squad, melee)

static func allows_first_turn_ingress(state: Dictionary, squad: int) -> bool:
	return enabled(state) and DatasheetAbilities.allows_first_turn_ingress(state, squad)

static func invulnerable_save_override(state: Dictionary, unit: Dictionary, melee: bool) -> int:
	if not enabled(state):
		return 0
	var best := DatasheetAbilities.invulnerable_save_override(state, unit, melee)
	var squad := int(unit.get("squad", -1))
	if _squad_has_enhancement(state, squad, "living-carapace") \
			or _squad_has_enhancement(state, squad, "shadowcowl-talisman"):
		best = 5 if best == 0 else mini(best, 5)
	if _squad_has_enhancement(state, squad, "synaptoprescience"):
		best = 4 if best == 0 else mini(best, 4)
	return best

static func oc_bonus(state: Dictionary, model_id: int) -> int:
	return DatasheetAbilities.oc_bonus(state, model_id) if enabled(state) else 0

static func leadership_override(state: Dictionary, squad: int, base_ld: int) -> int:
	return DatasheetAbilities.leadership_override(state, squad, base_ld) if enabled(state) else base_ld

static func feels_no_pain_for_unit(state: Dictionary, unit: Dictionary) -> Array:
	var result: Array = []
	var squad := int(unit.get("squad", -1))
	if _squad_has_enhancement(state, squad, "living-carapace"):
		result.append({"target": 5, "against": "any"})
	if _squad_has_enhancement(state, squad, "forges-blessing"):
		result.append({"target": 6, "against": "any"})
	for entry: Variant in DatasheetAbilities.feels_no_pain_for_unit(state, unit):
		if entry not in result:
			result.append(entry)
	return result

static func stratagem_cp_discount(state: Dictionary, player: int, squad: int, stratagem_id: String = "") -> int:
	return DatasheetAbilities.stratagem_cp_discount(state, player, squad, stratagem_id) if enabled(state) else 0

static func consume_stratagem_cp_discount(state: Dictionary, player: int, squad: int, stratagem_id: String = "") -> void:
	if enabled(state):
		DatasheetAbilities.consume_stratagem_cp_discount(state, player, squad, stratagem_id)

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
	if has_detachment(state, owner, "renegade-raiders"):
		if not melee:
			kws["assault"] = true
		if _squad_within_any_objective(state, target_squad) \
				and not EffectDescriptorEngine.is_authoritative("renegade-raiders-ap"):
			profile["ap"] = int(profile.get("ap", 0)) - 1
	if pact == "lethal-hits":
		kws["lethal-hits"] = true
	elif pact == "sustained-hits":
		kws["sustained-hits"] = maxi(int(kws.get("sustained-hits", 0)), 1)
	if not melee and _squad_has_enhancement(state, squad, "iron-artifice"):
		kws["anti-vehicle"] = 4
		kws["anti-fortification"] = 4
	if _squad_has_enhancement(state, squad, "mark-of-the-soul-forges"):
		profile["critical_hit"] = mini(int(profile.get("critical_hit", 6)), 5)
	if _squad_has_enhancement(state, squad, "tzagulla"):
		profile["attacks"] = int(profile.get("attacks", 1)) + 1
		profile["strength"] = int(profile.get("strength", 0)) + 1
		profile["ap"] = int(profile.get("ap", 0)) - 1
	if contract_active(state, squad):
		if melee:
			profile["attacks"] = int(profile.get("attacks", 1)) + 2
		else:
			profile["strength"] = int(profile.get("strength", 0)) + 1
	if has_detachment(state, owner, "cabal-of-chaos"):
		if not melee and _squad_has_keyword(state, squad, "PSYKER") and not _squad_has_keyword(state, squad, "DAEMON"):
			profile["strength"] = int(profile.get("strength", 0)) + 1
		if melee and _squad_has_keyword(state, squad, "DAEMON PRINCE"):
			profile["strength"] = int(profile.get("strength", 0)) + 2
			profile["ap"] = int(profile.get("ap", 0)) - 1
	var u: Dictionary = state.get("units", {}).get(model_id, {})
	if str(u.get("enhancement_id", "")) == "warmasters-gift" and not pact.is_empty():
		profile["critical_hit"] = mini(int(profile.get("critical_hit", 6)), 5)
	profile["keywords"] = kws
	DatasheetAbilities.apply_weapon_bonuses(state, squad, model_id, target_squad, melee, profile)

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
	if not state.get("chaos_space_marines", null) is Dictionary:
		state["chaos_space_marines"] = {}
	var bucket: Dictionary = state["chaos_space_marines"]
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
	state["chaos_space_marines"] = bucket
	return {"error": "", "cost_paid": cost, "stratagem": stratagem_id, "squad": squad}

# --- Stratagem combat-effect table (Milestone C follow-up) ---
# Generated from verified Wahapedia 11e card texts (live pages, Oct 2026 books;
# see docs/verification/three-points-roadmap.md). Consumed by StratagemEffects.
const STRATAGEM_EFFECTS := {
	"armour-of-corruption": {"damage_reduction": 1, "duration": "turn"},
	"at-the-tyrants-command": {"duration": "turn"},
	"autostimulants": {"duration": "turn"},
	"balefire-boon": {"ap_improve": 1},
	"black-crusade": {"duration": "turn"},
	"chosen-for-glory": {"hit_reroll": "all", "wound_reroll": "all"},
	"coils-of-deception": {"duration": "turn"},
	"contemptuous-disregard": {"worsen_ap": 1},
	"crazed-focus": {"ap_improve": 1, "strength_modifier": 1},
	"daemonic-possession": {"duration": "battle"},
	"delayed-mutations": {"duration": "turn"},
	"depthless-cruelty": {"ap_improve": 1},
	"empyric-dislocation": {"worsen_ap": 1},
	"encircling-surge": {"duration": "turn"},
	"endless-ire": {"duration": "turn"},
	"eye-of-the-gods": {"duration": "battle"},
	"forge-fire-surge": {"duration": "turn"},
	"hardened-killers": {"duration": "turn"},
	"horrific-incursion": {"duration": "turn"},
	"infernal-sacrifice": {"strength_modifier": 1, "attacks_modifier": 1, "melee_only": true},
	"let-the-galaxy-burn": {"keywords": ["ignores-cover"], "ranged_only": true},
	"monstrous-visages": {"hit_modifier_against": -1},
	"never-outgunned": {"keywords": ["lethal-hits", "sustained-hits:1"]},
	"persistent-assailants": {"hit_reroll": "all", "wound_reroll": "all"},
	"pick-them-off": {"hit_reroll": "all", "wound_reroll": "all"},
	"pitiless-cannonade": {"crit_threshold": 5},
	"pitiless-hunters": {"hit_reroll": "all", "wound_reroll": "all"},
	"prey-on-the-weak": {"hit_reroll": "all"},
	"profane-zeal": {"wound_reroll": "all"},
	"reavers-flurry": {"attacks_modifier": 1, "melee_only": true},
	"reavers-reaction": {"duration": "turn"},
	"reckless-haste": {"duration": "turn"},
	"relentless-terror": {"duration": "turn"},
	"ruinous-raid": {"hit_reroll": "all", "wound_reroll": "all"},
	"scour-and-seize": {"keywords": ["precision"]},
	"scrambled-coordinates": {"duration": "turn"},
	"screaming-descent": {"duration": "turn"},
	"siegebreaker-strike": {"keywords": ["ignores-cover"], "ranged_only": true},
	"soul-tally-offering": {"wound_reroll": "all"},
	"specimens-for-the-spider": {"wound_reroll": "all"},
	"steadfast-determination": {"fnp": 5},
	"talons-sunk-deep": {"ap_improve": 1},
	"torpefying-refrain": {"duration": "turn"},
	"unfailingly-obdurate": {"worsen_ap": 1},
	"warp-flicker": {"duration": "turn"},
	"warp-twisted-terrors": {"duration": "battle"},
}


# --- Unified dispatcher interactive hooks (Milestone B completion) ---

static func interactive_actions(state: Dictionary, player: int) -> Array:
	var out: Array = []
	if not enabled(state) or str(state.get("phase", "")) not in ["shooting", "fight"]:
		return out
	var squad_ids: Array = state.get("squads", {}).keys()
	squad_ids.sort()
	for squad_var: Variant in squad_ids:
		var squad := int(squad_var)
		if int(state.squads[squad].get("owner", -1)) != player or not _squad_is_csm(state, squad):
			continue
		var any_living := false
		for unit_var: Variant in state.get("units", {}).values():
			var unit: Dictionary = unit_var
			if int(unit.get("squad", -1)) == squad and int(unit.get("wounds", 0)) > 0 and bool(unit.get("on_battlefield", true)):
				any_living = true
				break
		if not any_living:
			continue
		for pact: String in ["lethal-hits", "sustained-hits"]:
			out.append({"action_id": "dark-pact", "label": "Dark Pact: %s" % pact.replace("-", " ").capitalize(), "cp_cost": 0, "capability_id": "dark-pacts", "squad": squad, "option": pact, "summary": "Make a Dark Pact (%s); failed Leadership test suffers mortal wounds." % pact})
	return out


static func execute_interactive_action(state: Dictionary, player: int, action_id: String, squad: int = -1, target_squad: int = -1, params: Dictionary = {}, roller: Callable = Callable()) -> Dictionary:
	if action_id == "dark-pact":
		var ld_roll := int(roller.call()) if roller.is_valid() else 6
		return make_dark_pact(state, player, squad, str(params.get("option", "lethal-hits")), ld_roll, 2)
	return {"error": "Unknown Chaos Space Marines interactive action: " + action_id}

const STRATAGEM_FLAGS := {
	"autostimulants": {"charge_after_advance": true, "battleshock_enemy": true, "battleshock_range": 12, "duration": "turn"},
	"black-crusade": {"shoot_after_advance": true, "duration": "turn"},
	"bloody-example": {"battleshock_enemy": true, "battleshock_range": 12},
	"coils-of-deception": {"shoot_after_fallback": true, "duration": "turn"},
	"encircling-surge": {"shoot_after_fallback": true, "charge_after_fallback": true, "charge_after_advance": true, "duration": "turn"},
	"forge-fire-surge": {"shoot_after_advance": true, "duration": "turn"},
	"horrific-incursion": {"shoot_after_fallback": true, "charge_after_fallback": true, "battleshock_enemy": true, "battleshock_range": 12, "duration": "turn"},
	"malicious-surge": {"charge_after_advance": true},
	"reavers-haste": {"charge_after_advance": true, "battleshock_enemy": true, "battleshock_range": 12},
	"reckless-haste": {"charge_after_advance": true, "duration": "turn"},
	"relentless-terror": {"charge_after_fallback": true, "duration": "turn"},
	"sadistic-display": {"battleshock_enemy": true, "battleshock_range": 6},
	"screaming-descent": {"battleshock_enemy": true, "battleshock_range": 9, "duration": "turn"},
	"seize-the-prize": {"move_bonus": 6},
	"specimens-for-the-spider": {"battleshock_enemy": true, "battleshock_range": 6},
	"torpefying-refrain": {"charge_after_fallback": true, "duration": "turn"},
	"warpcharged-engines": {"move_bonus": 6},
}

const STRATAGEM_IMMEDIATES := {
	"autostimulants": {"redeploy_reserves": true},
	"biomechanoid-regeneration": {"heal": "D3"},
	"encircling-surge": {"redeploy_reserves": true},
	"glut-of-souls": {"heal": "1"},
	"millennia-of-experience": {"move_allowance": "6", "move_direction": "toward_enemy"},
	"predatory-pursuit": {"move_allowance": "6", "move_direction": "toward_enemy"},
	"relentless-pursuit": {"move_allowance": "6", "move_direction": "toward_enemy"},
	"snare-of-fire": {"move_allowance": "D3+3", "move_direction": "toward_enemy"},
	"to-the-favoured-the-spoils": {"move_allowance": "D6", "move_direction": "toward_enemy"},
	"reavers-haste": {"redeploy_reserves": true},
	"reavers-reaction": {"redeploy_reserves": true},
	"skinshift": {"heal": "3"},
}
