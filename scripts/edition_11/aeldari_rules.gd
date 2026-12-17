extends RefCounted
## Aeldari (000000186) faction rules: Battle Focus & Disparate Paths,
## Warhost (000001017: Martial Grace 000009898), Enhancements, Stratagems.

const Capabilities = preload("res://scripts/edition_11/capabilities.gd")
const DatasheetAbilities = preload("res://scripts/edition_11/aeldari_unit_abilities.gd")
const DetachmentStateScript = preload("res://scripts/edition_11/detachment_state.gd")

const ID := "aeldari-11e-warhost-v1"
const DETACHMENT_ID := "warhost"
const DEFINITION_PREFIX := "40kdc:11e:aeldari:"
const FACTION_NAME := "Aeldari"

const DETACHMENTS := {
	"warhost": {"id": "warhost", "source_id": "000001017", "name": "Warhost", "dp": 2, "force_dispositions": ["reconnaissance"], "ability_id": "000009898", "ability_name": "Martial Grace", "supported": true},
	"armoured-warhost": {"id": "armoured-warhost", "source_id": "000000990", "name": "Armoured Warhost", "dp": 1, "force_dispositions": ["reconnaissance"], "ability_id": "000009768", "ability_name": "Skilled Crews", "supported": true},
	"windrider-host": {"id": "windrider-host", "source_id": "000001018", "name": "Windrider Host", "dp": 2, "force_dispositions": ["disruption"], "ability_id": "000009902", "ability_name": "Ride the Wind", "supported": true},
	"spirit-conclave": {"id": "spirit-conclave", "source_id": "000001019", "name": "Spirit Conclave", "dp": 2, "force_dispositions": ["take-and-hold"], "ability_id": "000009906", "ability_name": "Shepherds of the Dead", "supported": true},
	"guardian-battlehost": {"id": "guardian-battlehost", "source_id": "000001020", "name": "Guardian Battlehost", "dp": 2, "force_dispositions": ["take-and-hold"], "ability_id": "000009910", "ability_name": "Defend at All Costs", "supported": true},
	"ghosts-of-the-webway": {"id": "ghosts-of-the-webway", "source_id": "000001021", "name": "Ghosts of the Webway", "dp": 2, "force_dispositions": ["disruption"], "ability_id": "000009914", "ability_name": "Acrobatic Onslaught", "supported": true},
	"devoted-of-ynnead": {"id": "devoted-of-ynnead", "source_id": "000001022", "name": "Devoted of Ynnead", "dp": 2, "force_dispositions": ["priority-assets"], "ability_id": "000009918", "ability_name": "Strength from Death", "supported": true},
	"seer-council": {"id": "seer-council", "source_id": "000001023", "name": "Seer Council", "dp": 2, "force_dispositions": ["priority-assets"], "ability_id": "000009922", "ability_name": "Strands of Fate", "supported": true},
	"aspect-host": {"id": "aspect-host", "source_id": "000001024", "name": "Aspect Host", "dp": 3, "force_dispositions": ["priority-assets", "reconnaissance"], "ability_id": "000009926", "ability_name": "Path of the Warrior", "supported": true},
	"serpents-brood": {"id": "serpents-brood", "source_id": "000001124", "name": "Serpent's Brood", "dp": 2, "force_dispositions": ["purge-the-foe"], "ability_id": "000010648", "ability_name": "Boons of the Brood", "supported": true},
	"eldritch-raiders": {"id": "eldritch-raiders", "source_id": "000001135", "name": "Eldritch Raiders", "dp": 2, "force_dispositions": ["purge-the-foe"], "ability_id": "000010698", "ability_name": "Veterans of the Void", "supported": true},
	"corsair-coterie": {"id": "corsair-coterie", "source_id": "000001136", "name": "Corsair Coterie", "dp": 2, "force_dispositions": ["priority-assets"], "ability_id": "000010703", "ability_name": "Veterans of the Void", "supported": true},
	"fateful-performance": {"id": "fateful-performance", "source_id": "000001201", "name": "Fateful Performance", "dp": 1, "force_dispositions": ["disruption"], "ability_id": "000011043", "ability_name": "Acrobatic Onslaught", "supported": true},
	"path-of-the-outcast": {"id": "path-of-the-outcast", "source_id": "000001202", "name": "Path of the Outcast", "dp": 1, "force_dispositions": ["reconnaissance"], "ability_id": "000011047", "ability_name": "Far-Reaching Doom", "supported": true},
	"twilight-flickers": {"id": "twilight-flickers", "source_id": "000001203", "name": "Twilight Flickers", "dp": 1, "force_dispositions": ["take-and-hold"], "ability_id": "000011051", "ability_name": "Dance of Distortion", "supported": true},
}

const ENHANCEMENTS := {
	"phoenix-gem": {"id": "000009899002", "name": "Phoenix Gem", "cost": 35, "detachment": DETACHMENT_ID},
	"timeless-strategist": {"id": "000009899003", "name": "Timeless Strategist", "cost": 15, "detachment": DETACHMENT_ID},
	"gift-of-foresight": {"id": "000009899004", "name": "Gift of Foresight", "cost": 15, "detachment": DETACHMENT_ID},
	"psychic-destroyer": {"id": "000009899005", "name": "Psychic Destroyer", "cost": 30, "detachment": DETACHMENT_ID},
	"firstdrawn-blade": {"id": "000009903002", "name": "Firstdrawn Blade", "cost": 10, "detachment": "windrider-host", "requires_mounted": true},
	"mirage-field": {"id": "000009903003", "name": "Mirage Field", "cost": 25, "detachment": "windrider-host", "requires_mounted": true},
	"seersight-strike": {"id": "000009903004", "name": "Seersight Strike", "cost": 15, "detachment": "windrider-host", "requires_mounted": true, "requires_psyker": true},
	"echoes-of-ulthanesh": {"id": "000009903005", "name": "Echoes of Ulthanesh", "cost": 20, "detachment": "windrider-host", "requires_mounted": true},
	"spirit-stone-of-raelyth": {"id": "000009769002", "name": "Spirit Stone of Raelyth", "cost": 20, "detachment": "armoured-warhost", "target": "psyker"},
	"guiding-presence": {"id": "000009769003", "name": "Guiding Presence", "cost": 25, "detachment": "armoured-warhost", "target": "psyker"},
	"light-of-clarity": {"id": "000009907002", "name": "Light of Clarity", "cost": 30, "detachment": "spirit-conclave", "target": "wraith"},
	"stave-of-kurnous": {"id": "000009907003", "name": "Stave of Kurnous", "cost": 15, "detachment": "spirit-conclave", "target": "wraith"},
	"rune-of-mists": {"id": "000009907004", "name": "Rune of Mists", "cost": 10, "detachment": "spirit-conclave", "target": "wraith"},
	"higher-duty": {"id": "000009907005", "name": "Higher Duty", "cost": 25, "detachment": "spirit-conclave"},
	"craftworlds-champion": {"id": "000009911002", "name": "Craftworld’s Champion", "cost": 25, "detachment": "guardian-battlehost"},
	"ethereal-pathway": {"id": "000009911003", "name": "Ethereal Pathway", "cost": 30, "detachment": "guardian-battlehost"},
	"protector-of-the-paths": {"id": "000009911004", "name": "Protector of the Paths", "cost": 20, "detachment": "guardian-battlehost"},
	"breath-of-vaul": {"id": "000009911005", "name": "Breath of Vaul", "cost": 10, "detachment": "guardian-battlehost"},
	"cegorachs-coil": {"id": "000009915002", "name": "Cegorach’s Coil", "cost": 25, "detachment": "ghosts-of-the-webway"},
	"mask-of-secrets": {"id": "000009915003", "name": "Mask of Secrets", "cost": 15, "detachment": "ghosts-of-the-webway"},
	"murders-jest": {"id": "000009915004", "name": "Murder’s Jest", "cost": 20, "detachment": "ghosts-of-the-webway"},
	"mistweave": {"id": "000009915005", "name": "Mistweave", "cost": 15, "detachment": "ghosts-of-the-webway"},
	"gaze-of-ynnead": {"id": "000009919002", "name": "Gaze of Ynnead", "cost": 15, "detachment": "devoted-of-ynnead", "target": "farseer"},
	"storm-of-whispers": {"id": "000009919003", "name": "Storm of Whispers", "cost": 10, "detachment": "devoted-of-ynnead", "target": "warlock"},
	"borrowed-vigour": {"id": "000009919004", "name": "Borrowed Vigour", "cost": 10, "detachment": "devoted-of-ynnead"},
	"morbid-might": {"id": "000009919005", "name": "Morbid Might", "cost": 15, "detachment": "devoted-of-ynnead"},
	"lucid-eye": {"id": "000009923002", "name": "Lucid Eye", "cost": 30, "detachment": "seer-council", "target": "psyker"},
	"runes-of-warding": {"id": "000009923003", "name": "Runes of Warding", "cost": 25, "detachment": "seer-council", "target": "psyker"},
	"stone-of-eldritch-fury": {"id": "000009923004", "name": "Stone of Eldritch Fury", "cost": 15, "detachment": "seer-council", "target": "psyker"},
	"torc-of-morai-heg": {"id": "000009923005", "name": "Torc of Morai-Heg", "cost": 20, "detachment": "seer-council", "target": "psyker"},
	"aspect-of-murder": {"id": "000009927002", "name": "Aspect of Murder", "cost": 15, "detachment": "aspect-host", "target": "autarch"},
	"mantle-of-wisdom": {"id": "000009927003", "name": "Mantle of Wisdom", "cost": 20, "detachment": "aspect-host", "target": "autarch"},
	"shimmerstone": {"id": "000009927004", "name": "Shimmerstone", "cost": 10, "detachment": "aspect-host", "target": "autarch"},
	"strategic-savant": {"id": "000009927005", "name": "Strategic Savant", "cost": 10, "detachment": "aspect-host", "target": "autarch"},
	"key-of-ghosts": {"id": "000010649002", "name": "Key of Ghosts", "cost": 20, "detachment": "serpents-brood"},
	"weavers-wail": {"id": "000010649003", "name": "Weavers’ Wail", "cost": 20, "detachment": "serpents-brood"},
	"fanged-leer": {"id": "000010649004", "name": "Fanged Leer", "cost": 10, "detachment": "serpents-brood"},
	"shedskin-raiment": {"id": "000010649005", "name": "Shedskin Raiment", "cost": 25, "detachment": "serpents-brood"},
	"pirate-prince": {"id": "000010699002", "name": "Pirate Prince", "cost": 15, "detachment": "eldritch-raiders"},
	"alacritous-assault": {"id": "000010699003", "name": "Alacritous Assault", "cost": 20, "detachment": "eldritch-raiders"},
	"exotic-munitions": {"id": "000010699004", "name": "Exotic Munitions", "cost": 15, "detachment": "eldritch-raiders"},
	"adrenal-infusions": {"id": "000010699005", "name": "Adrenal Infusions", "cost": 20, "detachment": "eldritch-raiders"},
	"infamy-aura": {"id": "000010704002", "name": "Infamy (Aura)", "cost": 25, "detachment": "corsair-coterie"},
	"webway-pathstone": {"id": "000010704003", "name": "Webway Pathstone", "cost": 25, "detachment": "corsair-coterie"},
	"archraider": {"id": "000010704004", "name": "Archraider", "cost": 35, "detachment": "corsair-coterie"},
	"voidstone": {"id": "000010704005", "name": "Voidstone", "cost": 15, "detachment": "corsair-coterie"},
	"a-foot-in-the-future": {"id": "000011044002", "name": "A Foot in the Future", "cost": 15, "detachment": "fateful-performance"},
	"mistweave-fateful-performance": {"id": "000011044003", "name": "Mistweave", "cost": 20, "detachment": "fateful-performance"},
	"camouflaged-snipers": {"id": "000011048002", "name": "Camouflaged Snipers", "cost": 10, "detachment": "path-of-the-outcast", "target": "rangers"},
	"assassins-eye": {"id": "000011048003", "name": "Assassins' Eye", "cost": 15, "detachment": "path-of-the-outcast", "target": "rangers"},
	"shadowfall-masks": {"id": "000011052002", "name": "Shadowfall Masks", "cost": 15, "detachment": "twilight-flickers"},
	"prelude-performer": {"id": "000011052003", "name": "Prelude Performer", "cost": 20, "detachment": "twilight-flickers"},
}

const ENHANCEMENT_ELIGIBLE_SLUGS: Array[String] = []

const SUPPORTED_DETACHMENT_CAPABILITIES: Array[String] = [
	"warhost", "windrider-host", "armoured-warhost", "spirit-conclave",
	"guardian-battlehost", "ghosts-of-the-webway", "devoted-of-ynnead", "seer-council",
	"aspect-host", "serpents-brood", "eldritch-raiders", "corsair-coterie",
	"fateful-performance", "path-of-the-outcast", "twilight-flickers",
]

## Datasheet unit abilities implemented by aeldari_unit_abilities.gd.
const DATASHEET_CAPABILITIES: Array[String] = [
	"acrobatic", "acrobatic-grace", "aethersails", "aethersense", "agile-reach",
	"aspect-shrine-token", "aspect-training", "assured-destruction",
	"avatar-of-the-whispering-god", "blade-of-the-clans", "bladestorm", "blitz",
	"blur-of-movement", "branching-fates", "burning-lance", "cegorachs-favour",
	"channeller-stones", "choreographer-of-war", "cloudstrider", "cluster-caltrops",
	"cornered-prey", "crewed-platform", "cruel-amusement", "cry-of-the-wind",
	"crystal-matrix", "crystalline-targeting", "dance-of-death",
	"death-is-not-enough", "diviner-of-futures", "doom", "drakolithe",
	"elemental-ensnarement", "empowered-by-death", "empyric-ambush", "ethereal-form",
	"eviscerating-fly-by", "extreme-mobility", "face-of-death", "faolch", "fated-hero",
	"fire-support", "fleet-of-foot", "flickerjump", "flip-belt", "fog-of-dreams",
	"forceshield", "fury-of-the-void", "grav-talon", "grenade-pack-flyover", "guide",
	"hallucinogen-grenades", "hand-of-asuryan", "harassment-fire",
	"harvester-of-souls", "herald-of-ynnead", "indomitable-strength-of-will",
	"inescapable-accuracy", "inevitable-death", "linked-fire", "lithe-embarkation",
	"malevolent-souls", "mandiblasters", "mindshock-pod", "misfortune", "mistshield",
	"molten-form", "monofilament-snare", "monofilament-web", "no-escape",
	"on-the-hunt", "overlord", "panicked-quarry", "path-of-command",
	"path-of-damnation", "path-of-the-outcast", "phantasm-grenade-launcher",
	"piratical-hero", "piratical-raiders", "point-blank-devastation",
	"polychromatic-camouflage", "prince-of-corsairs", "protect", "psychic-communion",
	"psychic-guidance", "raid-and-run", "rapid-embarkation", "reavers-of-the-void",
	"reborn-mastermind", "runes-of-battle", "runes-of-fortune", "sadistic-raiders",
	"scattershield", "serpent-shield", "servant-of-the-whispering-god",
	"shadow-field", "shimmershield", "skyhunter",
	"sonic-destruction", "spirit-mark", "spiritseer", "storm-of-blades",
	"storm-of-silence", "stormblades", "structural-collapse",
	"superlative-strategist", "support-artillery", "support-weapon", "swift-demise",
	"tactical-acumen", "target-acquisition", "tears-of-isha", "the-bloody-handed",
	"titanic-agility", "titanic-strides", "tormentors", "travelling-players",
	"treacherous-illusion", "unquenchable-resolve", "war-construct",
	"wave-serpent-shield", "way-of-the-blade", "whirling-death", "whispering-web",
	"word-of-the-phoenix", "yvraines-champion",
]

const STRATAGEMS := {
	"lightning-fast-reactions": {"id": "000009900002", "name": "Lightning-fast Reactions", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": DETACHMENT_ID},
	"skyborne-sanctuary": {"id": "000009900003", "name": "Skyborne Sanctuary", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": DETACHMENT_ID},
	"feigned-retreat": {"id": "000009900004", "name": "Feigned Retreat", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": DETACHMENT_ID},
	"blitzing-firepower": {"id": "000009900005", "name": "Blitzing Firepower", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": DETACHMENT_ID},
	"fire-and-fade": {"id": "000009900006", "name": "Fire and Fade", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": DETACHMENT_ID},
	"webway-tunnel": {"id": "000009900007", "name": "Webway Tunnel", "cost": 1, "turn": "opponent", "phase": ["fight"], "detachment": DETACHMENT_ID},
	"death-from-on-high": {"id": "000009904002", "name": "Death From on High", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "windrider-host"},
	"overflight": {"id": "000009904003", "name": "Overflight", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "windrider-host"},
	"wind-of-blades": {"id": "000009904004", "name": "Wind of Blades", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "windrider-host"},
	"daring-riders": {"id": "000009904005", "name": "Daring Riders", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "windrider-host"},
	"focused-firepower": {"id": "000009904006", "name": "Focused Firepower", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "windrider-host"},
	"spiralling-evasion": {"id": "000009904007", "name": "Spiralling Evasion", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": "windrider-host"},
	"layered-wards": {"id": "000009770002", "name": "LAYERED WARDS", "cost": 1, "turn": "either", "phase": ["any"], "detachment": "armoured-warhost"},
	"vectored-engines": {"id": "000009770004", "name": "VECTORED ENGINES", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "armoured-warhost"},
	"soulsight": {"id": "000009770003", "name": "SOULSIGHT", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "armoured-warhost"},
	"seers-eye": {"id": "000009908002", "name": "SEER’S EYE", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "spirit-conclave"},
	"crushing-strides": {"id": "000009908007", "name": "CRUSHING STRIDES", "cost": 1, "turn": "own", "phase": ["charge"], "detachment": "spirit-conclave"},
	"wraithbone-armour": {"id": "000009908003", "name": "WRAITHBONE ARMOUR", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "spirit-conclave"},
	"blades-from-beyond": {"id": "000009908004", "name": "BLADES FROM BEYOND", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "spirit-conclave"},
	"soul-bridge": {"id": "000009908005", "name": "SOUL BRIDGE", "cost": 1, "turn": "own", "phase": ["command"], "detachment": "spirit-conclave"},
	"spirit-token": {"id": "000009908006", "name": "SPIRIT TOKEN", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "spirit-conclave"},
	"vauls-vengeance": {"id": "000009912004", "name": "VAUL’S VENGEANCE", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "guardian-battlehost"},
	"shield-nodes": {"id": "000009912003", "name": "SHIELD NODES", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "guardian-battlehost"},
	"warding-salvoes": {"id": "000009912002", "name": "WARDING SALVOES", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "guardian-battlehost"},
	"blades-of-asuryan": {"id": "000009912006", "name": "BLADES OF ASURYAN", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "guardian-battlehost"},
	"cost-of-victory": {"id": "000009912007", "name": "COST OF VICTORY", "cost": 1, "turn": "opponent", "phase": ["fight"], "detachment": "guardian-battlehost"},
	"time-to-strike": {"id": "000009912005", "name": "TIME TO STRIKE", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "guardian-battlehost"},
	"staged-death": {"id": "000009916002", "name": "STAGED DEATH", "cost": 1, "turn": "either", "phase": ["any"], "detachment": "ghosts-of-the-webway"},
	"exit-the-stage": {"id": "000009916007", "name": "EXIT THE STAGE", "cost": 1, "turn": "opponent", "phase": ["fight"], "detachment": "ghosts-of-the-webway"},
	"bloody-dance": {"id": "000009916006", "name": "BLOODY DANCE", "cost": 1, "turn": "opponent", "phase": ["charge"], "detachment": "ghosts-of-the-webway"},
	"tricksters-retort": {"id": "000009916005", "name": "TRICKSTERS’ RETORT", "cost": 1, "turn": "opponent", "phase": ["movement"], "detachment": "ghosts-of-the-webway"},
	"mocking-flight": {"id": "000009916004", "name": "MOCKING FLIGHT", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "ghosts-of-the-webway"},
	"heroes-fall": {"id": "000009916003", "name": "HEROES’ FALL", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "ghosts-of-the-webway"},
	"emissaries-of-ynnead": {"id": "000009920004", "name": "EMISSARIES OF YNNEAD", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "devoted-of-ynnead"},
	"macabre-resilience": {"id": "000009920003", "name": "MACABRE RESILIENCE", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "devoted-of-ynnead"},
	"soulsight-devoted-of-ynnead": {"id": "000009920006", "name": "SOULSIGHT", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "devoted-of-ynnead"},
	"parting-the-veil": {"id": "000009920005", "name": "PARTING THE VEIL", "cost": 2, "turn": "either", "phase": ["fight"], "detachment": "devoted-of-ynnead"},
	"death-answers-death": {"id": "000009920007", "name": "DEATH ANSWERS DEATH", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": "devoted-of-ynnead"},
	"pall-of-dread": {"id": "000009920002", "name": "PALL OF DREAD", "cost": 1, "turn": "either", "phase": ["any"], "detachment": "devoted-of-ynnead"},
	"fate-inescapable": {"id": "000009924005", "name": "FATE INESCAPABLE", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "seer-council"},
	"ishas-fury": {"id": "000009924006", "name": "ISHA’S FURY", "cost": 1, "turn": "opponent", "phase": ["movement"], "detachment": "seer-council"},
	"forewarned": {"id": "000009924003", "name": "FOREWARNED", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "seer-council"},
	"presentiment-of-dread": {"id": "000009924002", "name": "PRESENTIMENT OF DREAD", "cost": 1, "turn": "either", "phase": ["command"], "detachment": "seer-council"},
	"psychic-shield": {"id": "000009924007", "name": "PSYCHIC SHIELD", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": "seer-council"},
	"unshrouded-truth": {"id": "000009924004", "name": "UNSHROUDED TRUTH", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "seer-council"},
	"preternatural-precision": {"id": "000009928006", "name": "PRETERNATURAL PRECISION", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "aspect-host"},
	"warrior-focus": {"id": "000009928002", "name": "WARRIOR FOCUS", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "aspect-host"},
	"doom-inescapable": {"id": "000009928005", "name": "DOOM INESCAPABLE", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "aspect-host"},
	"to-their-final-breath": {"id": "000009928003", "name": "TO THEIR FINAL BREATH", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "aspect-host"},
	"khaines-vengeance": {"id": "000009928007", "name": "KHAINE’S VENGEANCE", "cost": 1, "turn": "opponent", "phase": ["movement"], "detachment": "aspect-host"},
	"skyborne-sanctuary-8004": {"id": "000009928004", "name": "SKYBORNE SANCTUARY", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "aspect-host"},
	"skyward-lunge": {"id": "000010650007", "name": "SKYWARD LUNGE", "cost": 1, "turn": "opponent", "phase": ["fight"], "detachment": "serpents-brood"},
	"weaving-stride": {"id": "000010650006", "name": "WEAVING STRIDE", "cost": 1, "turn": "opponent", "phase": ["movement"], "detachment": "serpents-brood"},
	"weavers-coils": {"id": "000010650005", "name": "WEAVERS’ COILS", "cost": 1, "turn": "own", "phase": ["fight"], "detachment": "serpents-brood"},
	"striking-stride": {"id": "000010650004", "name": "STRIKING STRIDE", "cost": 1, "turn": "own", "phase": ["charge"], "detachment": "serpents-brood"},
	"venomous-wrath": {"id": "000010650003", "name": "VENOMOUS WRATH", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "serpents-brood"},
	"fangs-of-the-brood": {"id": "000010650002", "name": "FANGS OF THE BROOD", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "serpents-brood"},
	"no-prey-too-big": {"id": "000010700005", "name": "NO PREY TOO BIG", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "eldritch-raiders"},
	"yriels-example": {"id": "000010700004", "name": "YRIEL’S EXAMPLE", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "eldritch-raiders"},
	"withdraw-and-reinforce": {"id": "000010700007", "name": "WITHDRAW AND REINFORCE", "cost": 1, "turn": "opponent", "phase": ["fight"], "detachment": "eldritch-raiders"},
	"raiders-spoils": {"id": "000010700002", "name": "RAIDERS’ SPOILS", "cost": 1, "turn": "either", "phase": ["command"], "detachment": "eldritch-raiders"},
	"ruthless-killers": {"id": "000010700003", "name": "RUTHLESS KILLERS", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "eldritch-raiders"},
	"impeding-fire": {"id": "000010700006", "name": "IMPEDING FIRE", "cost": 1, "turn": "opponent", "phase": ["charge"], "detachment": "eldritch-raiders"},
	"pirates-due": {"id": "000010705002", "name": "PIRATES’ DUE", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "corsair-coterie"},
	"vengeful-sorrow": {"id": "000010705007", "name": "VENGEFUL SORROW", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": "corsair-coterie"},
	"lethal-ruse": {"id": "000010705003", "name": "LETHAL RUSE", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "corsair-coterie"},
	"cloak-and-shadow": {"id": "000010705006", "name": "CLOAK AND SHADOW", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": "corsair-coterie"},
	"into-the-breach": {"id": "000010705005", "name": "INTO THE BREACH", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "corsair-coterie"},
	"outcast-ambush": {"id": "000010705004", "name": "OUTCAST AMBUSH", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "corsair-coterie"},
	"exit-the-stage-fateful-performance": {"id": "000011045003", "name": "EXIT THE STAGE", "cost": 1, "turn": "opponent", "phase": ["fight"], "detachment": "fateful-performance"},
	"deceptive-feint": {"id": "000011045004", "name": "DECEPTIVE FEINT", "cost": 1, "turn": "opponent", "phase": ["movement"], "detachment": "fateful-performance"},
	"heroes-fall-fateful-performance": {"id": "000011045002", "name": "HEROES’ FALL", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "fateful-performance"},
	"nomads-of-the-hidden-way": {"id": "000011049004", "name": "NOMADS OF THE HIDDEN WAY", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "path-of-the-outcast"},
	"casting-back-the-veil": {"id": "000011049003", "name": "CASTING BACK THE VEIL", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "path-of-the-outcast"},
	"eldritch-suppression": {"id": "000011049002", "name": "ELDRITCH SUPPRESSION", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "path-of-the-outcast"},
	"phantasmal-mirage": {"id": "000011053004", "name": "PHANTASMAL MIRAGE", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "twilight-flickers"},
	"captivating-performance": {"id": "000011053003", "name": "CAPTIVATING PERFORMANCE", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "twilight-flickers"},
	"presaged-rehearsal": {"id": "000011053002", "name": "PRESAGED REHEARSAL", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "twilight-flickers"},
}

static func enhancement_allowed_for_unit(enhancement_id: String, identity: String, keywords: Array) -> bool:
	if not ENHANCEMENTS.has(enhancement_id):
		return false
	var upper_kw := _upper_keywords(keywords)
	if ("ASURYANI" not in upper_kw and "AELDARI" not in upper_kw) or "EPIC HERO" in upper_kw:
		return false
	var rec: Dictionary = ENHANCEMENTS[enhancement_id]
	var target := str(rec.get("target", ""))
	if target == "" and "CHARACTER" not in upper_kw:
		return false
	var slug := identity.get_slice(":", 3) if identity.count(":") >= 3 else identity
	match target:
		"farseer":
			return "FARSEER" in upper_kw or "farseer" in slug
		"warlock":
			return "WARLOCK" in upper_kw or "warlock" in slug
		"autarch":
			return "AUTARCH" in upper_kw or "autarch" in slug
		"psyker":
			return "PSYKER" in upper_kw
		"wraith":
			return "WRAITH" in upper_kw or "WRAITH CONSTRUCT" in upper_kw
		"aspect-warrior":
			return "ASPECT WARRIORS" in upper_kw
		"rangers":
			return "RANGERS" in upper_kw or "rangers" in slug
		"corsair":
			return "CORSAIR" in upper_kw or "corsair" in slug
	if bool(rec.get("requires_mounted", false)) and "MOUNTED" not in upper_kw:
		return false
	if bool(rec.get("requires_psyker", false)) and "PSYKER" not in upper_kw:
		return false
	return true

static func _upper_keywords(keywords: Array) -> Array[String]:
	var out: Array[String] = []
	for kw: Variant in keywords:
		out.append(str(kw).strip_edges().to_upper())
	return out

static func _unit_is_aeldari(unit: Dictionary) -> bool:
	if str(unit.get("definition_id", "")).begins_with(DEFINITION_PREFIX):
		return true
	var kws := _upper_keywords(unit.get("keywords", []))
	return "ASURYANI" in kws or "AELDARI" in kws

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

static func _squad_is_aeldari(state: Dictionary, squad: int) -> bool:
	for u: Dictionary in _squad_units(state, squad, false):
		if _unit_is_aeldari(u): return true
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

static func skilled_crews_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "armoured-warhost") \
		and _squad_has_keyword(state, squad, "VEHICLE")

static func shepherds_of_the_dead_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "spirit-conclave") \
		and (_squad_has_keyword(state, squad, "WRAITH") or _squad_has_keyword(state, squad, "WRAITH CONSTRUCT"))

static func regenerate_wraith(state: Dictionary, squad: int, amount: int = 1) -> int:
	if not shepherds_of_the_dead_applies(state, squad):
		return 0
	for unit: Dictionary in _squad_units(state, squad, true):
		var max_wounds := int(unit.get("max_wounds", 1))
		if int(unit.get("wounds", 0)) < max_wounds:
			unit["wounds"] = mini(max_wounds, int(unit.get("wounds", 0)) + amount)
			return amount
	return 0

static func defend_at_all_costs_applies(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not has_detachment(state, _squad_owner(state, squad), "guardian-battlehost"):
		return false
	var allowed_keywords := ["DIRE AVENGERS", "DIRE AVENGER", "GUARDIANS", "SUPPORT WEAPON", "WAR WALKERS", "WAR WALKER"]
	var allowed_slugs := ["dire-avengers", "guardian-defenders", "storm-guardians", "war-walkers", "support-weapon"]
	for unit: Dictionary in _squad_units(state, squad, true):
		for keyword: String in _upper_keywords(unit.get("keywords", [])):
			if keyword in allowed_keywords:
				return true
		var slug := str(unit.get("definition_id", "")).get_slice(":", 3)
		if slug in allowed_slugs:
			return true
	return false

static func acrobatic_onslaught_applies(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	var owner := _squad_owner(state, squad)
	if has_detachment(state, owner, "ghosts-of-the-webway"):
		return _squad_is_aeldari(state, squad)
	if has_detachment(state, owner, "fateful-performance"):
		return _squad_has_keyword(state, squad, "HARLEQUINS")
	return false

static func strength_from_death_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "devoted-of-ynnead") \
		and _squad_has_keyword(state, squad, "YNNARI")

static func strands_of_fate_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "seer-council") \
		and _squad_has_keyword(state, squad, "PSYKER")

static func path_of_the_warrior_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "aspect-host") \
		and _squad_has_keyword(state, squad, "ASPECT WARRIORS")

static func boons_of_the_brood_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "serpents-brood") \
		and (_squad_has_keyword(state, squad, "SERPENT") or _squad_has_keyword(state, squad, "WRAITH CONSTRUCT"))

static func veterans_of_the_void_applies(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	var owner := _squad_owner(state, squad)
	return (has_detachment(state, owner, "eldritch-raiders") or has_detachment(state, owner, "corsair-coterie")) \
		and (_squad_has_keyword(state, squad, "CORSAIR") or _squad_has_keyword(state, squad, "ANHRATHE"))

static func far_reaching_doom_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "path-of-the-outcast") \
		and _squad_has_keyword(state, squad, "RANGERS")

static func dance_of_distortion_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "twilight-flickers") \
		and _squad_has_keyword(state, squad, "HARLEQUINS")

static func _squad_has_any_keyword(state: Dictionary, squad: int, wanted: Array[String]) -> bool:
	for kw: String in wanted:
		if _squad_has_keyword(state, squad, kw):
			return true
	return false

static func is_faction_player(state: Dictionary, owner: int) -> bool:
	for id_var: Variant in state.get("units", {}):
		var u: Dictionary = state.units[id_var]
		if int(u.get("owner", -1)) == owner and _unit_is_aeldari(u): return true
	return false

static func _player_has_enhancement(state: Dictionary, owner: int, enh_id: String) -> bool:
	for id_var: Variant in state.get("units", {}):
		var u: Dictionary = state.units[id_var]
		if int(u.get("owner", -1)) == owner and int(u.get("wounds", 0)) > 0 and str(u.get("enhancement_id", "")) == enh_id:
			return true
	return false

static func _refresh_tokens(state: Dictionary) -> void:
	for owner: int in [1, 2]:
		if not is_faction_player(state, owner): continue
		var base := 2
		if has_detachment(state, owner, DETACHMENT_ID): base += 1
		if _player_has_enhancement(state, owner, "timeless-strategist"): base += 1
		state.aeldari.tokens[owner] = base
	state.aeldari.manoeuvres.clear()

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
	state["aeldari"] = {
		"enabled": true,
		"detachments": det_map,
		"tokens": {},
		"manoeuvres": {},
		"strands": {},
		"used_once": {},
	}
	DatasheetAbilities.ensure_state(state)
	_refresh_tokens(state)
	Capabilities.admit(state, "battle-focus", ID)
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
		if _squad_is_aeldari(state, sq):
			Capabilities.admit_squad(state, sq, "battle-focus")
			for capability: String in DATASHEET_CAPABILITIES:
				Capabilities.admit_squad(state, sq, capability)

static func enabled(state: Dictionary) -> bool:
	return state.get("aeldari", {}).get("enabled", false)

static func detachment_for(state: Dictionary, owner: int) -> String:
	return str(state.get("aeldari", {}).get("detachments", {}).get(owner, DETACHMENT_ID))

static func detachments_for(state: Dictionary, owner: int) -> Array[String]:
	if not enabled(state):
		return []
	return DetachmentStateScript.owner_detachments(state, owner, detachment_for(state, owner))

static func has_detachment(state: Dictionary, owner: int, detachment_id: String) -> bool:
	if not enabled(state):
		return false
	return DetachmentStateScript.has_detachment(state, owner, detachment_id, detachment_for(state, owner))

static func start_round(state: Dictionary) -> void:
	start_battle_round(state)

static func start_battle_round(state: Dictionary) -> void:
	if not enabled(state):
		return
	DatasheetAbilities.start_battle_round(state)
	_refresh_tokens(state)

static func start_command(state: Dictionary) -> void:
	if not enabled(state):
		return
	DatasheetAbilities.start_command(state)

static func end_command(state: Dictionary) -> void:
	if not enabled(state):
		return
	DatasheetAbilities.end_command(state)

static func end_movement(state: Dictionary) -> void:
	if not enabled(state):
		return
	DatasheetAbilities.end_movement(state)

static func end_turn(state: Dictionary) -> void:
	if not enabled(state):
		return
	DatasheetAbilities.end_turn(state)

static func spend_manoeuvre(state: Dictionary, owner: int, squad: int, manoeuvre: String) -> Dictionary:
	if not enabled(state) or _squad_owner(state, squad) != owner or not _squad_is_aeldari(state, squad):
		return {"error": "Agile Manoeuvre requires an Aeldari unit owned by this player."}
	if manoeuvre not in ["swift-as-the-wind", "flitting-shadows", "star-engines", "sudden-strike", "fade-back"]:
		return {"error": "Unsupported Agile Manoeuvre: " + manoeuvre}
	var tokens := int(state.aeldari.tokens.get(owner, 0))
	var cost := DatasheetAbilities.agile_manoeuvre_token_cost(state, squad, manoeuvre)
	if cost > 0:
		if tokens <= 0:
			return {"error": "No Battle Focus tokens remaining this battle round."}
		tokens -= cost
		state.aeldari.tokens[owner] = tokens
	state.aeldari.manoeuvres[squad] = manoeuvre
	return {"ok": true, "tokens_remaining": tokens, "manoeuvre": manoeuvre, "token_cost": cost}

static func _unit_is_windrider_host_mounted(u: Dictionary) -> bool:
	var kws := _upper_keywords(u.get("keywords", []))
	var slug := str(u.get("definition_id", "")).get_slice(":", 3)
	return ("MOUNTED" in kws and ("ASURYANI" in kws or "AELDARI" in kws)) or "VYPER" in kws or "vypers" in slug or "vyper" in slug

static func reserves_round_bonus(state: Dictionary, squad: int) -> int:
	if not enabled(state) or not has_detachment(state, _squad_owner(state, squad), "windrider-host"):
		return 0
	for u: Dictionary in _squad_units(state, squad, false):
		if _unit_is_windrider_host_mounted(u):
			return 1
	return 0

static func is_battleline_override(state: Dictionary, unit: Dictionary) -> bool:
	if not enabled(state):
		return false
	var owner := int(unit.get("owner", -1))
	if owner < 0 and state.get("squads", {}).has(int(unit.get("squad", -1))):
		owner = _squad_owner(state, int(unit.get("squad", -1)))
	if not has_detachment(state, owner, "windrider-host"):
		return false
	var slug := str(unit.get("definition_id", "")).get_slice(":", 3)
	return "windrider" in slug or "WINDRIDERS" in _upper_keywords(unit.get("keywords", []))

static func defender_hit_modifier(state: Dictionary, target_squad: int, melee: bool) -> int:
	if not enabled(state):
		return 0
	var modifier := 0
	for u: Dictionary in _squad_units(state, target_squad, true):
		if str(u.get("enhancement_id", "")) == "mirage-field":
			modifier -= 1
			break
	return modifier + DatasheetAbilities.defender_hit_modifier(state, target_squad, melee)

static func apply_weapon_bonuses(state: Dictionary, squad: int, model_id: int, target_squad: int, melee: bool, profile: Dictionary) -> void:
	if not enabled(state): return
	var u: Dictionary = state.get("units", {}).get(model_id, {})
	var kws: Dictionary = profile.get("keywords", {})
	var is_psychic := bool(kws.get("psychic", false))
	if not melee and str(u.get("enhancement_id", "")) == "psychic-destroyer" and is_psychic:
		profile["damage"] = int(profile.get("damage", 1)) + 1
	if str(u.get("enhancement_id", "")) == "seersight-strike" and is_psychic:
		kws["anti-monster"] = 2
		kws["anti-vehicle"] = 2
		profile["keywords"] = kws
	DatasheetAbilities.apply_weapon_bonuses(state, squad, model_id, target_squad, melee, profile)

# ---------------------------------------------------------------------------
# Datasheet ability hook delegation (aeldari_unit_abilities.gd)
# ---------------------------------------------------------------------------

static func hit_bonus(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool) -> int:
	return DatasheetAbilities.hit_bonus(state, squad, model, target_squad, melee)

static func hit_reroll(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool, weapon_keywords: Dictionary = {}) -> String:
	return DatasheetAbilities.hit_reroll(state, squad, model, target_squad, melee, weapon_keywords)

static func wound_reroll(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool) -> String:
	return DatasheetAbilities.wound_reroll(state, squad, model, target_squad, melee)

static func attacker_wound_modifier(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool) -> int:
	return DatasheetAbilities.attacker_wound_modifier(state, squad, model, target_squad, melee)

static func defender_wound_modifier(state: Dictionary, target_squad: int, strength: int, toughness: int, melee: bool) -> int:
	return DatasheetAbilities.defender_wound_modifier(state, target_squad, strength, toughness, melee)

static func free_damage_reroll(state: Dictionary, model: int, target_squad: int, melee: bool) -> bool:
	return DatasheetAbilities.free_damage_reroll(state, model, target_squad, melee)

static func damage_reduction(state: Dictionary, model_id: int, damage_kind: String) -> int:
	return DatasheetAbilities.damage_reduction(state, model_id, damage_kind)

static func invulnerable_save_override(state: Dictionary, unit: Dictionary, melee: bool) -> int:
	return DatasheetAbilities.invulnerable_save_override(state, unit, melee)

static func feels_no_pain_for_unit(state: Dictionary, unit: Dictionary) -> Array:
	return DatasheetAbilities.feels_no_pain_for_unit(state, unit)

static func unit_has_stealth(state: Dictionary, target_squad: int) -> bool:
	return DatasheetAbilities.unit_has_stealth(state, target_squad)

static func ignores_cover(state: Dictionary, squad: int, target_squad: int, melee: bool) -> bool:
	return DatasheetAbilities.ignores_cover(state, squad, target_squad, melee)

static func ignores_bs_modifiers(state: Dictionary, squad: int, melee: bool) -> bool:
	return DatasheetAbilities.ignores_bs_modifiers(state, squad, melee)

static func target_blocked(state: Dictionary, squad: int, target_squad: int, melee: bool, phase: String) -> bool:
	return DatasheetAbilities.target_blocked(state, squad, target_squad, melee, phase)

static func defender_ap_adjustment(state: Dictionary, target_squad: int, ap: int) -> int:
	return DatasheetAbilities.defender_ap_adjustment(state, target_squad, ap)

static func stratagem_cp_discount(state: Dictionary, player: int, squad: int, stratagem_id: String = "") -> int:
	return DatasheetAbilities.stratagem_cp_discount(state, player, squad, stratagem_id)

static func consume_stratagem_cp_discount(state: Dictionary, player: int, squad: int, stratagem_id: String = "") -> void:
	DatasheetAbilities.consume_stratagem_cp_discount(state, player, squad, stratagem_id)

static func charge_modifier(state: Dictionary, squad: int) -> int:
	return DatasheetAbilities.charge_modifier(state, squad)

static func advance_bonus(state: Dictionary, squad: int) -> int:
	return DatasheetAbilities.advance_bonus(state, squad)

static func can_reroll_advance(state: Dictionary, squad: int) -> bool:
	return DatasheetAbilities.can_reroll_advance(state, squad)

static func charge_blocked(state: Dictionary, squad: int) -> bool:
	return DatasheetAbilities.charge_blocked(state, squad)

static func charge_after_advance(state: Dictionary, squad: int) -> bool:
	if acrobatic_onslaught_applies(state, squad):
		return true
	return DatasheetAbilities.charge_after_advance(state, squad)

static func charge_after_fallback(state: Dictionary, squad: int) -> bool:
	if acrobatic_onslaught_applies(state, squad):
		return true
	return DatasheetAbilities.charge_after_fallback(state, squad)

static func shoot_after_fallback(state: Dictionary, squad: int) -> bool:
	return DatasheetAbilities.shoot_after_fallback(state, squad)

static func move_bonus(state: Dictionary, squad: int) -> float:
	return DatasheetAbilities.move_bonus(state, squad)

static func move_penalty(state: Dictionary, squad: int) -> float:
	return DatasheetAbilities.move_penalty(state, squad)

static func leadership_override(state: Dictionary, squad: int, base_ld: int) -> int:
	return DatasheetAbilities.leadership_override(state, squad, base_ld)

static func fights_first(state: Dictionary, squad: int) -> bool:
	return DatasheetAbilities.fights_first(state, squad)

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
	if not state.get("aeldari", null) is Dictionary:
		state["aeldari"] = {}
	var bucket: Dictionary = state["aeldari"]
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
	state["aeldari"] = bucket
	return {"error": "", "cost_paid": cost, "stratagem": stratagem_id, "squad": squad}


# --- Unified dispatcher interactive hooks (Milestone B completion) ---

static func interactive_actions(state: Dictionary, player: int) -> Array:
	var out: Array = []
	if not enabled(state):
		return out
	var squad_ids: Array = state.get("squads", {}).keys()
	squad_ids.sort()
	var triggers: Array = [
		["flickerjump", "Flickerjump"],
		["blitz", "Blitz"],
		["hand-of-asuryan", "Hand of Asuryan"],
		["aspect-shrine-token", "Aspect Shrine Token"],
		["branching-fates", "Branching Fates"],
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
		"flickerjump":
			return DatasheetAbilities.activate_flickerjump(state, squad)
		"blitz":
			return DatasheetAbilities.activate_blitz(state, squad, roller)
		"hand-of-asuryan":
			return DatasheetAbilities.activate_hand_of_asuryan(state, squad)
		"aspect-shrine-token":
			return DatasheetAbilities.use_aspect_shrine_token(state, squad)
		"branching-fates":
			return DatasheetAbilities.use_branching_fates(state, squad)
	return {"error": "Unknown Aeldari interactive action: " + action_id}

# --- Stratagem combat-effect table (Milestone C follow-up) ---
# Generated from verified Wahapedia 11e card texts (live pages, Oct 2026 books;
# see docs/verification/three-points-roadmap.md). Consumed by StratagemEffects.
const STRATAGEM_EFFECTS := {
	"blades-from-beyond": {"keywords": ["devastating-wounds"], "melee_only": true},
	"blades-of-asuryan": {"keywords": ["pistol"], "ranged_only": true},
	"blitzing-firepower": {"crit_threshold": 5, "keywords": ["sustained-hits:1"], "ranged_only": true},
	"daring-riders": {"duration": "turn"},
	"death-answers-death": {"fnp": 4, "fnp_mortal_only": true},
	"death-from-on-high": {"wound_reroll": "all"},
	"emissaries-of-ynnead": {"hit_reroll": "all"},
	"fate-inescapable": {"ap_improve": 1, "keywords": ["ignores-cover"], "ranged_only": true},
	"feigned-retreat": {"duration": "turn"},
	"fire-and-fade": {"duration": "turn"},
	"focused-firepower": {"ap_improve": 1},
	"forewarned": {"hit_modifier_against": -1, "wound_modifier_against": -1},
	"layered-wards": {"fnp": 5, "fnp_mortal_only": true},
	"lethal-ruse": {"duration": "turn"},
	"lightning-fast-reactions": {"hit_modifier_against": -1},
	"macabre-resilience": {"wound_modifier_against": -1},
	"mocking-flight": {"duration": "turn"},
	"no-prey-too-big": {"wound_modifier": 1},
	"nomads-of-the-hidden-way": {"duration": "turn"},
	"outcast-ambush": {"ap_improve": 1, "keywords": ["ignores-cover"], "ranged_only": true},
	"phantasmal-mirage": {"duration": "turn"},
	"pirates-due": {"wound_reroll": "all"},
	"preternatural-precision": {"keywords": ["ignores-cover", "lethal-hits", "sustained-hits:1"], "ranged_only": true},
	"psychic-shield": {"duration": "turn"},
	"ruthless-killers": {"damage_modifier": 1},
	"shield-nodes": {"wound_modifier_against": -1},
	"soul-bridge": {"duration": "turn"},
	"time-to-strike": {"duration": "turn"},
	"venomous-wrath": {"duration": "turn"},
	"warding-salvoes": {"wound_reroll": "all"},
	"wind-of-blades": {"duration": "turn"},
	"wraithbone-armour": {"damage_reduction": 1},
	"yriels-example": {"fnp": 5},
}

const STRATAGEM_FLAGS := {
	"feigned-retreat": {"shoot_after_fallback": true, "charge_after_fallback": true, "duration": "turn"},
	"lethal-ruse": {"charge_after_fallback": true, "duration": "turn"},
	"mocking-flight": {"shoot_after_fallback": true, "charge_after_fallback": true, "duration": "turn"},
	"presentiment-of-dread": {"battleshock_enemy": true, "battleshock_range": 18, "battleshock_modifier": -1},
	"striking-stride": {"charge_after_advance": true},
	"time-to-strike": {"move_bonus": 6, "duration": "turn"},
}

const STRATAGEM_IMMEDIATES := {
	"cost-of-victory": {"redeploy_reserves": true},
	"deceptive-feint": {"move_allowance": "D3+3", "move_direction": "away_enemy"},
	"fire-and-fade": {"move_allowance": "D6+1", "move_direction": "away_enemy", "move_no_charge": true},
	"into-the-breach": {"move_allowance": "D6+1", "move_direction": "toward_enemy"},
	"nomads-of-the-hidden-way": {"move_allowance": "D6", "move_direction": "away_enemy", "move_no_charge": true},
	"overflight": {"move_allowance": "7", "move_direction": "toward_enemy"},
	"phantasmal-mirage": {"move_allowance": "D6", "move_direction": "away_enemy", "move_no_charge": true},
	"venomous-wrath": {"move_allowance": "6", "move_direction": "toward_enemy", "move_no_charge": true},
	"vengeful-sorrow": {"move_allowance": "D6+1", "move_direction": "toward_enemy"},
	"weaving-stride": {"move_allowance": "6", "move_direction": "toward_enemy"},
	"daring-riders": {"setup_anywhere": true, "setup_exclusion": 6, "setup_no_charge_within": 8},
	"exit-the-stage": {"redeploy_reserves": true},
	"skyward-lunge": {"redeploy_reserves": true},
	"webway-tunnel": {"redeploy_reserves": true},
	"withdraw-and-reinforce": {"redeploy_reserves": true},
}
