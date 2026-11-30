extends RefCounted
## Read-only identity, eligibility and granted-ability queries shared by rules modules.
const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const Detection = preload("res://scripts/edition_11/detection_rules.gd")
const LeaderCatalog = preload("res://scripts/edition_11/leader_catalog.gd")
const ID := Detection.ABILITY_IMPLEMENTATION_ID
const RULES := {
	"company-heroes": ["raise-the-banner", "command-squad"],
	"crusader-squad": ["righteous-zeal"],
	"sword-brethren-squad": ["combat-doctrines", "exploit-their-cowardice"],
	"crusade-ancient": ["support", "combat-doctrines", "martial-honour", "vengeful-exhortation"],
	"execrator": ["leader", "combat-doctrines", "remorseless-persecution", "condemnatory-annihilation"],
	"wardens-of-ultramar": ["support", "combat-doctrines", "raise-the-banner", "strategium-command"],
	"outrider-squad": ["full-throttle-assault"],
	"scout-bike-squad": ["scouts-9", "combat-doctrines", "outflank"],
	"mastodon": ["combat-doctrines", "damaged-10", "transport-deadly-demise", "inviolable-transport"],
	"razorback": ["combat-doctrines", "transport-deadly-demise", "razorback-fire-support"],
	"relic-razorback": ["combat-doctrines", "transport-deadly-demise", "razorback-fire-support"],
	"hammerfall-bunker": ["combat-doctrines", "damaged-5", "deadly-demise-d6", "ceramite-cover", "defensive-array", "fortification"],
	"gladiator-reaper": ["damaged-4", "deadly-demise-d3", "reaping-tally"],
	"gladiator-valiant": ["damaged-4", "deadly-demise-d3", "priority-target-acquisition"],
	"gladiator-lancer": ["damaged-4", "deadly-demise-d3", "aquilon-optics"],
	"land-speeder": ["deep-strike", "purgation-run"],
	"land-speeder-vengeance": ["deep-strike", "deadly-demise-d3", "combat-doctrines", "storm-of-vengeance"],
	"ravenwing-darkshroud": ["deep-strike", "deadly-demise-d3", "lone-operative", "combat-doctrines", "icon-of-old-caliban"],
	"ravenwing-black-knights": ["combat-doctrines", "knights-of-caliban"],
	"inner-circle-companions": ["combat-doctrines", "stealth", "braziers-of-judgement", "emnity-for-the-unworthy"],
	"asmodai": ["leader", "combat-doctrines", "transhuman-strategist", "exemplar-of-hate", "feared-interrogator"],
	"lazarus": ["leader", "combat-doctrines", "transhuman-strategist", "intractable-will", "the-spiritshield-helm"],
	"azrael": ["leader", "combat-doctrines", "transhuman-strategist", "masterful-tactician", "supreme-grand-master", "watcher-in-the-dark"],
	"belial": ["leader", "deep-strike", "combat-doctrines", "transhuman-strategist", "grand-master-of-the-deathwing", "strikes-of-retribution"],
	"ezekiel": ["leader", "combat-doctrines", "transhuman-strategist", "book-of-salvation", "chief-librarian", "psychic-hood", "engulfing-fear", "whispers-of-the-shadow-forest"],
	"sammael": ["leader", "combat-doctrines", "transhuman-strategist", "cut-off-their-escape", "grand-master-of-the-ravenwing"],
	"ravenwing-command-squad": ["support", "combat-doctrines", "ravenwing-astartes-banner", "ravenwing-honour-or-death", "narthecium"],
	"nephilim-jetfighter": ["damaged-3", "deadly-demise-d3", "combat-doctrines", "lightning-fast-manoeuvres"],
	"ravenwing-dark-talon": ["damaged-3", "deadly-demise-d3", "combat-doctrines", "stasis-bomb"],
	"deathwing-knights": ["deep-strike", "teleport-homer", "combat-doctrines", "inner-circle", "watcher-in-the-dark"],
	"deathwing-terminator-squad": ["deep-strike", "combat-doctrines", "deathwing", "watcher-in-the-dark"],
	"invader-atvs": ["combat-doctrines", "aggressive-reconnaissance"],
	"storm-speeder-hammerstrike": ["damaged-4", "deadly-demise-d3", "deep-strike", "hammerstrike"],
	"storm-speeder-hailstrike": ["damaged-4", "deadly-demise-d3", "deep-strike", "hailstrike"],
	"storm-speeder-thunderstrike": ["damaged-4", "deadly-demise-d3", "deep-strike", "thunderstrike", "shattered-defences"],
	# Their current effects live on the imported transport_profile and are resolved by TransportRules.
	"land-raider": ["transport-deadly-demise"],
	"land-raider-crusader": ["transport-deadly-demise"],
	"land-raider-redeemer": ["transport-deadly-demise"],
	"land-raider-excelsior": ["combat-doctrines", "damaged-5", "deadly-demise-d6", "rites-of-battle"],
	"drop-pod": ["deep-strike", "transport-deadly-demise"],
	"impulsor": ["transport-deadly-demise"],
	"rhino-primaris": ["combat-doctrines", "transport-deadly-demise", "rhino-primaris-self-repair", "rhino-primaris-orbital-comms-array"],
	"repulsor": ["transport-deadly-demise"],
	"repulsor-executioner": ["transport-deadly-demise", "executioner"],
	"scout-squad": ["scouts-6", "infiltrators", "flexible-asset"],
	"rhino": ["veiling-smoke", "transport-deadly-demise"],
	"incursor-squad": ["scouts-6", "divinator-class-auspexes", "haywire-mine"],
	"reiver-squad": ["scouts-6", "deep-strike", "terror-troops", "fearsome-assault", "grapnel-launchers", "grav-chutes"],
	"firestrike-servo-turrets": ["sentinel-protocols", "sentinel-overwatch-extra-use"],
	"tarantula-air-defence-battery": ["combat-doctrines", "deadly-demise-1", "sentry-programming"],
	"tarantula-sentry-battery": ["combat-doctrines", "sentinel-protocols"],
	"rapier-carrier": ["combat-doctrines", "powerful-volley"],
	"centurion-devastator-squad": ["combat-doctrines", "decimator-protocols"],
	"centurion-assault-squad": ["combat-doctrines", "annihilator-protocols"],
	"vindicator": ["combat-doctrines", "deadly-demise-d3", "damaged-4", "siege-shield"],
	"predator-annihilator": ["combat-doctrines", "deadly-demise-d3", "damaged-4", "predator-annihilator"],
	"predator-destructor": ["combat-doctrines", "deadly-demise-d3", "damaged-4", "predator-destructor"],
	"whirlwind": ["combat-doctrines", "deadly-demise-d3", "damaged-4", "punishing-bombardment"],
	"stormhawk-interceptor": ["combat-doctrines", "deadly-demise-d3", "interceptor"],
	"stormtalon-gunship": ["combat-doctrines", "deadly-demise-d3", "strafing-run"],
	"cerberus": ["combat-doctrines", "deadly-demise-d6", "atomantic-arc-reactor"],
	"dreadnought": ["combat-doctrines", "deadly-demise-1", "wisdom-of-the-ancients"],
	"venerable-dreadnought-legends": ["combat-doctrines", "deadly-demise-1", "wisdom-of-the-ancients"],
	"typhon": ["combat-doctrines", "deadly-demise-d6", "damaged-6", "sunderer-of-fortresses"],
	"falchion": ["combat-doctrines", "deadly-demise-d6-plus-two", "damaged-8", "titan-killer"],
	"ballistus-dreadnought": ["ballistus-strike", "damaged-4", "deadly-demise-d3"],
	"redemptor-dreadnought": ["damaged-4", "deadly-demise-d3", "duty-eternal"],
	"brutalis-dreadnought": ["damaged-4", "deadly-demise-d3", "brutalis-charge"],
	"death-company-dreadnought": ["damaged-4", "deadly-demise-d3", "combat-doctrines", "feel-no-pain-6", "black-rage", "driven-by-fury"],
	"death-company-marines": ["combat-doctrines", "feel-no-pain-6", "black-rage", "an-honourable-death-in-combat"],
	"death-company-marines-with-jump-packs": ["deep-strike", "combat-doctrines", "feel-no-pain-6", "black-rage", "savage-fury"],
	"talonstrike-kill-team": ["deep-strike", "combat-doctrines", "talonstrike-doctrines"],
	"fortis-kill-team": ["combat-doctrines", "fortis-doctrines"],
	"spectrus-kill-team": ["infiltrators", "scouts-6", "combat-doctrines", "spectrus-doctrines", "helix-gauntlet"],
	"indomitor-kill-team": ["combat-doctrines", "indomitor-doctrines"],
	"decimus-kill-team": ["combat-doctrines", "death-to-the-alien", "storm-shield"],
	"deathwatch-veterans": ["death-to-the-alien", "storm-shield"],
	"deathwatch-terminator-squad": ["deep-strike", "combat-doctrines", "deathwatch-terminatus-assault", "teleport-homer", "storm-shield"],
	"corvus-blackstar": ["damaged-5", "transport-deadly-demise", "combat-doctrines", "blackstar-cluster-launcher", "stealth"],
	"blood-claws": ["combat-doctrines", "berserk-charge"],
	"grey-hunters": ["combat-doctrines", "old-greymanes", "cunning-hunters"],
	"fenrisian-wolves": ["combat-doctrines", "predatory-instinct", "hunting-hounds"],
	"wolf-guard-terminators": ["deep-strike", "combat-doctrines", "rugged-resilience", "storm-shield"],
	"thunderwolf-cavalry": ["combat-doctrines", "thunderous-charge", "storm-shield"],
	"wulfen": ["combat-doctrines", "savage-frenzy", "death-totem", "curse-of-the-wulfen", "bestial-forms"],
	"wulfen-with-storm-shields": ["combat-doctrines", "death-totem", "curse-of-the-wulfen", "bestial-forms", "hammer-blow"],
	"wolf-scouts": ["scouts-8", "infiltrators", "combat-doctrines", "deadly-stalkers", "hunting-hounds", "haywire-mine"],
	"wolf-guard-headtakers": ["combat-doctrines", "headhunter-quarry", "let-loose-the-wolves", "hunting-hounds", "storm-shield"],
	"arjac-rockfist": ["leader", "deep-strike", "combat-doctrines", "champion-of-the-kingsguard", "anvil-of-endurance"],
	"logan-grimnar": ["leader", "deep-strike", "combat-doctrines", "high-king-of-fenris", "guile-of-the-wolf"],
	"ragnar-blackmane": ["leader", "combat-doctrines", "transhuman-strategist", "battle-lust", "war-howl"],
	"ulrik-the-slayer": ["leader", "combat-doctrines", "transhuman-strategist", "slayer-s-oath", "oathbound"],
	"iron-priest": ["leader", "combat-doctrines", "transhuman-strategist", "gift-of-the-iron-wolf", "iron-priest-lone-operative", "judgement-of-the-omnissiah"],
	"wolf-guard-battle-leader": ["leader", "combat-doctrines", "transhuman-strategist", "tempered-ferocity", "heroic-last-stand"],
	"wolf-priest": ["leader", "combat-doctrines", "transhuman-strategist", "healing-balms", "litany-of-hate"],
	"bjorn-the-fell-handed": ["deadly-demise-1", "feel-no-pain-5", "combat-doctrines", "legendary-tenacity", "ancient-tactician"],
	"murderfang": ["deadly-demise-1", "feel-no-pain-6", "combat-doctrines", "curse-of-the-wulfen", "murder-maker", "bestial-fury", "force-of-untamed-destruction"],
	"venerable-dreadnought": ["deadly-demise-1", "combat-doctrines", "fervour-of-the-ancients"],
	"wulfen-dreadnought": ["deadly-demise-1", "feel-no-pain-6", "curse-of-the-wulfen", "combat-doctrines", "violent-fury", "bestial-rage", "blizzard-shield", "bestial-forms"],
	"njal-stormcaller": ["leader", "combat-doctrines", "wind-walker", "high-rune-priest", "murderous-hurricane", "storm-caller", "tempests-wrath"],
	"watch-master": ["leader", "combat-doctrines", "transhuman-strategist", "strategic-knowledge", "watch-master", "purgatus-quarry"],
	"watch-captain-artemis": ["leader", "combat-doctrines", "transhuman-strategist", "feel-no-pain-6", "tactical-instinct", "unstoppable-champion"],
	"death-company-captain": ["leader", "combat-doctrines", "feel-no-pain-6", "death-visions-of-sanguinius", "black-rage", "forlorn-hero"],
	"death-company-captain-with-jump-pack": ["leader", "deep-strike", "combat-doctrines", "feel-no-pain-6", "black-rage", "death-visions-of-sanguinius", "lost-to-fury"],
	"sanguinary-guard": ["deep-strike", "combat-doctrines", "heirs-of-azkaellon", "angelic-visage"],
	"commander-dante": ["deep-strike", "leader", "combat-doctrines", "transhuman-strategist", "death-mask-of-sanguinius", "warden-of-the-imperium-nihilus"],
	"the-sanguinor": ["deep-strike", "fights-first", "lone-operative", "combat-doctrines", "aura-of-fervour", "miraculous-saviour"],
	"mephiston": ["feel-no-pain-5", "fights-first", "lone-operative", "combat-doctrines", "transhuman-strategist", "chief-librarian", "quickening", "transfixing-gaze"],
	"astorath": ["leader", "deep-strike", "combat-doctrines", "redeemer-of-the-lost", "mass-of-doom"],
	"lemartes": ["leader", "deep-strike", "feel-no-pain-6", "combat-doctrines", "fury-unbound", "guardian-of-the-lost"],
	"invictor-tactical-warsuit": ["damaged-4", "deadly-demise-d3", "scouts-8", "forward-assault-warsuit"],
	"desolation-squad": ["targeter-optics"],
	"infiltrator-squad": ["infiltrators", "omni-scramblers", "helix-gauntlet"],
	"lieutenant-in-phobos-armour": ["support", "combat-doctrines", "infiltrators", "deep-strike", "tactical-precision", "demi-company-commander"],
	"lieutenant-with-combi-weapon": ["feel-no-pain-5", "infiltrators", "lone-operative", "stealth", "combat-doctrines", "priority-target-identified", "evade-and-survive"],
	"techmarine": ["leader", "techmarine-lone-operative", "blessings-of-the-omnissiah"],
	"captain-in-gravis-armour": ["leader", "strategic-acumen", "transhuman-strategist", "refuse-to-yield"],
	"tor-garadon": ["leader", "combat-doctrines", "transhuman-strategist", "siege-captain", "signum-array"],
	"darnath-lysander": ["deep-strike", "leader", "combat-doctrines", "transhuman-strategist", "rampart", "icon-of-obstinacy"],
	"suboden-khan": ["leader", "combat-doctrines", "transhuman-strategist", "spear-of-chogoris", "skilled-riders"],
	"iron-father-feirros": ["feel-no-pain-5", "leader", "combat-doctrines", "transhuman-strategist", "master-of-the-forge", "rites-of-tempering", "iron-father"],
	"caanok-var": ["feel-no-pain-5", "deep-strike", "leader", "combat-doctrines", "transhuman-strategist", "cold-and-calculating", "cerebrex-logic-engine"],
	"chief-librarian-tigurius": ["leader", "combat-doctrines", "transhuman-strategist", "librarius", "hood-of-hellfire", "prescience", "telepathic-assault"],
	"cato-sicarius": ["leader", "combat-doctrines", "transhuman-strategist", "captain-of-the-honour-guard", "knight-champion-of-macragge", "honour-or-death"],
	"victrix-honour-guard": ["combat-doctrines", "glory-of-ultramar", "honour-guard-of-macragge", "banner-of-macragge"],
	"kayvaan-shrike": ["deep-strike", "lone-operative", "leader", "combat-doctrines", "transhuman-strategist", "stealth", "trifold-path-of-shadow", "echo-of-the-ravenspire"],
	"ancient-in-terminator-armour": ["support", "deep-strike", "combat-doctrines", "raise-the-banner", "never-shall-the-standard-fall"],
	"captain-in-terminator-armour": ["leader", "deep-strike", "combat-doctrines", "strategic-acumen", "unstoppable-valour", "transhuman-strategist"],
	"chaplain-in-terminator-armour": ["leader", "deep-strike", "combat-doctrines", "litany-of-hate", "zealous-fortitude", "relic-shield"],
	"librarian-in-terminator-armour": ["leader", "deep-strike", "combat-doctrines", "librarius", "psychic-hood", "might-of-heroes", "thunderous-force"],
	"librarian": ["leader", "combat-doctrines", "librarius", "psychic-hood", "veil-of-time", "force-dome"],
	"aethon-shaan": ["deep-strike", "lone-operative", "stealth", "combat-doctrines", "transhuman-strategist", "master-of-shadows", "blackwing-mantle"],
	"librarian-in-phobos-armour": ["leader", "deep-strike", "scouts-6", "infiltrators", "stealth", "combat-doctrines", "librarius", "psychic-hood", "shrouding", "soul-sight"],
	"captain-in-phobos-armour": ["leader", "deep-strike", "scouts-6", "infiltrators", "stealth", "strategic-acumen", "transhuman-strategist", "tactical-fluidity"],
	"apothecary": ["support", "narthecium"],
	"sanguinary-priest": ["support", "narthecium", "blood-chalice"],
	"ancient": ["support", "raise-the-banner", "honour-of-the-company"],
	"bladeguard-ancient": ["support", "raise-the-banner", "deeds-of-legend"],
	"bladeguard-veteran-squad": ["bladeguard"],
	"judiciar": ["support", "fights-first", "tempormortis"],
	"chaplain": ["leader", "litany-of-hate", "spiritual-leader"],
	"chaplain-on-bike": ["leader", "litany-of-hate", "catechism-of-fire"],
	"captain-on-bike": ["leader", "combat-doctrines", "strategic-acumen", "transhuman-strategist", "into-the-fray"],
	"adrax-agatone": ["leader", "combat-doctrines", "lord-of-the-pyroclasts", "unto-the-anvil", "transhuman-strategist"],
	"kaius-konorius": ["support", "combat-doctrines", "veteran-bodyguard", "calgars-champion"],
	"chaplain-with-jump-pack": ["leader", "deep-strike", "litany-of-hate", "exhortation-of-rage"],
	"sternguard-veteran-squad": ["veteran-marksmen"],
	"eliminator-squad": ["chameleoline-cloaks", "stealth", "infiltrators", "special-issue-optics-and-ammunition"],
	"eradicator-squad-with-melta-rifles": ["total-obliteration"],
	"eradicator-squad-with-heavy-bolters": ["overlapping-destruction"],
	"apothecary-biologis": ["support", "vivispectral-analysis-targeting"],
	"aggressor-squad": ["close-quarters-firestorm"],
	"infernus-squad": ["driven-from-cover"],
	"hellblaster-squad": ["rites-of-thermal-appeasement"],
	"intercessor-squad": ["bolter-discipline", "tactical-mainstay"],
	"assault-intercessor-squad": ["targeted-intercession"],
	"assault-intercessors-with-jump-packs": ["deep-strike", "hammer-of-wrath"],
	"inceptor-squad": ["deep-strike", "meteoric-descent", "parabolic-jetleap"],
	"captain-with-jump-pack": ["leader", "deep-strike", "combat-doctrines", "strategic-acumen", "angel-s-wrath", "transhuman-strategist", "relic-shield"],
	"vanguard-veteran-squad-with-jump-packs": ["deep-strike", "vanguard-assault", "combat-shield"],
	"vanguard-veteran-squad": ["scouts-6", "combat-doctrines", "vanguard-assault-lethal-hits", "storm-shield"],
	"heavy-intercessor-squad": ["unyielding-in-the-face-of-the-foe"],
	"terminator-squad": ["deep-strike", "teleport-homer", "fury-of-the-first"],
	"terminator-assault-squad": ["deep-strike", "teleport-homer", "terminatus-assault", "storm-shield"],
	"captain": ["leader", "combat-doctrines", "strategic-acumen", "finest-hour", "transhuman-strategist", "relic-shield"],
	"blood-angels-captain": ["leader", "combat-doctrines", "strategic-acumen", "finest-hour", "transhuman-strategist"],
	"baal-predator": ["damaged-4", "deadly-demise-d3", "combat-doctrines", "overcharged-engines"],
	"lieutenant": ["support", "combat-doctrines", "tactical-precision", "demi-company-commander", "storm-shield"],
	"vulkan-hestan": ["feel-no-pain-6", "leader", "combat-doctrines", "transhuman-strategist", "seeker-of-the-unfound", "forgefather"],
	"roboute-guilliman": ["codex-adept", "primarch-of-the-xiii", "author-of-the-codex", "feel-no-pain-5-guilliman", "leader-of-the-astartes", "supreme-commander", "transhuman-strategist"],
	"lion-eljonson": ["deep-strike", "fights-first", "combat-doctrines", "transhuman-strategist", "dark-angels-bodyguard", "emperors-shield", "primarch-of-the-first-legion", "the-watchers", "master-strategist", "mist-wreathed-shadow-realms", "martial-exemplar", "no-hiding-from-the-watchers", "supreme-commander"],
	"emperor-s-champion": ["leader", "lone-operative", "combat-doctrines", "armour-of-faith", "chosen-of-the-emperor", "sigismunds-heir"],
	"high-marshal-helbrecht": ["leader", "combat-doctrines", "transhuman-strategist", "high-marshal", "crusade-of-wrath"],
	"chaplain-grimaldus": ["leader", "feel-no-pain-5", "combat-doctrines", "temple-relics", "faithful-cenobytes", "litanies-of-the-devout"],
	"castellan": ["support", "combat-doctrines", "vehement-aggression"],
	"marshal": ["leader", "combat-doctrines", "transhuman-strategist", "inspirational-exemplar", "pious-fervour"],
	"black-templars-gladiator-lancer": ["damaged-4", "deadly-demise-d3", "aquilon-optics"],
	"black-templars-gladiator-reaper": ["damaged-4", "deadly-demise-d3", "reaping-tally"],
	"black-templars-gladiator-valiant": ["damaged-4", "deadly-demise-d3", "priority-target-acquisition"],
	"black-templars-impulsor": ["transport-deadly-demise"],
	"black-templars-repulsor": ["transport-deadly-demise", "combat-embarkation"],
	"black-templars-repulsor-executioner": ["transport-deadly-demise", "executioner"],
	"marneus-calgar": ["deep-strike", "leader", "combat-doctrines", "transhuman-strategist", "codex-adept", "master-tactician", "thunderhawk-insertion"],
	"kor-sarro-khan": ["leader", "combat-doctrines", "transhuman-strategist", "trophy-taker", "for-the-khan"],
	"captain-titus": ["feel-no-pain-5", "leader", "combat-doctrines", "transhuman-strategist", "press-the-attack", "righteous-fury", "honour-of-ultramar"],
	"annihilation-barge": ["deadly-demise-1", "reanimation-protocols", "malevolent-arcing"],
	"ctan-shard-of-the-deceiver": ["deep-strike", "deadly-demise-d6", "feel-no-pain-5", "stealth", "necrodermis", "enslaved-star-god", "grand-illusion"],
	"ctan-shard-of-the-nightbringer": ["deep-strike", "deadly-demise-d6", "feel-no-pain-5", "necrodermis", "enslaved-star-god", "drain-life"],
	"ctan-shard-of-the-void-dragon": ["deep-strike", "deadly-demise-d6", "feel-no-pain-5", "necrodermis", "enslaved-star-god", "matter-absorption"],
	"canoptek-spyders": ["deadly-demise-1", "fabricator-claw-array", "gloom-prism", "canoptek-swarm"],
	"canoptek-tomb-crawlers": ["weapon-sentinels", "canoptek-retinue"],
	"doom-scythe": ["deadly-demise-d3", "damaged-4", "atavistic-instigation"],
	"convergence-of-dominion": ["reanimation-protocols", "reanimation-nodes", "ancient-cover", "convergence-fortification", "convergence-deployment"],
	"night-scythe": ["deep-strike", "deadly-demise-d3", "reanimation-protocols", "damaged-4", "hover", "invasion-beams", "quantum-invader"],
	"obelisk": ["deep-strike", "deadly-demise-d6", "reanimation-protocols", "gravitic-pulse", "damaged-8"],
	"tesseract-vault": ["reanimation-protocols", "deadly-demise-d6-plus-three", "powers-of-the-ctan", "damaged-8-vault"],
	"the-silent-king": ["reanimation-protocols", "deadly-demise-d6-plus-three-szarekh", "triarch-abilities", "the-silent-king-aura", "supreme-commander", "triarchal-menhirs", "damaged-6-silent-king", "phaeron-of-the-stars", "phaeron-of-the-blades", "relentless-march"],
	"transcendent-ctan": ["reanimation-protocols", "deep-strike", "deadly-demise-d6", "feel-no-pain-5", "necrodermis", "enslaved-star-god", "ctan-shard", "transdimensional-displacement"],
	"cryptothralls": ["reanimation-protocols", "bound-creation", "systematic-vigour", "cryptek-retinue"],
	"canoptek-macrocytes": ["scouts-8", "harassment-swarm", "accelerator-mandible", "nanoscarab-projector"],
	"tomb-blades": ["reanimation-protocols", "scouts-9", "evasion-engrams", "stealth"],
	"necron-warriors": ["their-number-is-legion"],
	"immortals": ["implacable-eradication"],
	"catacomb-command-barge": ["deadly-demise-1", "reanimation-protocols", "resurrection-orb", "carrier-wave", "advanced-quantum-shielding"],
	"canoptek-wraiths": ["reanimation-protocols", "wraith-form"],
	"triarch-stalker": ["deadly-demise-d3", "scouts-8", "reanimation-protocols", "targeting-relay"],
	"hexmark-destroyer": ["deep-strike", "lone-operative", "inescapable-death", "multi-threat-eliminator"],
	"ophydian-destroyers": ["deep-strike", "reanimation-protocols", "plasmacyte", "tunnelling-horrors"],
	"skorpekh-destroyers": ["reanimation-protocols", "plasmacyte", "whirling-onslaught"],
	"lokhust-destroyers": ["reanimation-protocols", "hard-wired-for-destruction"],
	"lokhust-heavy-destroyers": ["reanimation-protocols", "optimised-for-slaughter"],
	"ghost-ark": ["deadly-demise-d3", "reanimation-protocols", "repair-barge"],
	"canoptek-doomstalker": ["deadly-demise-d3", "damaged-4", "sentinel-construct"],
	"canoptek-reanimator": ["feel-no-pain-4", "nanoscarab-reanimation-beam"],
	"canoptek-scarab-swarms": ["self-destruction", "chittering-swarm"],
	"doomsday-ark": ["deadly-demise-d3", "damaged-5", "overwhelming-obliteration"],
	"monolith": ["deep-strike", "deadly-demise-d6", "reanimation-protocols", "eternity-gate", "damaged-7"],
	"overlord": ["leader", "my-will-be-done", "implacable-resilience", "resurrection-orb"],
	"overlord-with-translocation-shroud": ["leader", "reanimation-protocols", "my-will-be-done", "resurrection-orb", "translocation-shroud"],
	"lychguard": ["reanimation-protocols", "dispersion-shield", "guardian-protocols"],
	"orikan-the-diviner": ["support", "reanimation-protocols", "master-chronomancer", "the-stars-are-right"],
	"trazyn-the-infinite": ["leader", "reanimation-protocols", "ancient-collector", "surrogate-hosts"],
	"deathmarks": ["deep-strike", "hyperspace-hunters"],
	"flayed-ones": ["infiltrators", "stealth", "flesh-hunger"],
	"triarch-praetorians": ["deep-strike", "reanimation-protocols", "relentless-combatants"],
	"imotekh-the-stormlord": ["leader", "reanimation-protocols", "grand-strategist", "lord-of-the-storm"],
	"illuminor-szeras": ["feel-no-pain-4", "reanimation-protocols", "illuminor", "mechanical-augmentation", "atomic-energy-manipulator"],
	"skorpekh-lord": ["leader", "reanimation-protocols", "united-in-destruction", "crimson-harvest"],
	"lokhust-lord": ["leader", "reanimation-protocols", "nanoscarab-amulet", "resurrection-orb", "destroyer-cult", "driven-by-hatred"],
	"plasmancer": ["support", "reanimation-protocols", "harbinger-of-destruction", "living-lightning"],
	"technomancer": ["support", "reanimation-protocols", "rites-of-reanimation", "technomancer"],
	"psychomancer": ["support", "reanimation-protocols", "nightmare-shroud", "harbinger-of-despair"],
	"chronomancer": ["support", "reanimation-protocols", "stealth", "timesplinter-mantle", "chronometron"],
	"geomancer": ["support", "reanimation-protocols", "tectonic-reverberations", "obelisk-node-control", "vanguard-protocols", "scouts-8"],
	"nekrosor-ammentar": ["deep-strike", "fights-first", "reanimation-protocols", "protective-disciples", "infectious-murder-madness", "prophet-of-destruction", "nullstone-field-generator"],
	"royal-warden": ["leader", "adaptive-strategy", "engrammatic-logic"],
	"boyz": ["waaagh", "ammo-runts", "tide-of-muscle", "never-too-busy-to-fight"],
	"beast-snagga-boyz": ["waaagh", "mobbed"],
	"gretchin": ["downtrodden", "thievin-scavengers"],
	"nobz": ["waaagh", "get-out-da-way", "ammo-runts"],
	"meganobz": ["waaagh", "arrogant-invulnerability", "krumpin-time"],
	"warboss": ["leader", "waaagh", "da-boss", "boss-ammo-runt", "might-is-right", "intimidating-motivation"],
	"warboss-in-mega-armour": ["leader", "waaagh", "da-boss", "krushin-impetus", "intimidating-motivation"],
	"bigboss": ["leader", "waaagh", "sumfin-to-prove"],
	"bannernob": ["support", "waaagh", "waaagh-banner"],
	"runtherd": ["leader", "thatll-learn-ya"],
	"painboy": ["support", "waaagh", "crude-surgery", "catch-dat-red-bit"],
	"breaka-boyz": ["waaagh", "bomb-squigs", "trophy-hunters"],
	"tankbustas": ["waaagh", "rokkit-barrage", "bomb-squigs"],
	"flash-gitz": ["waaagh", "finderz-keeperz"],
	"kommandos": ["infiltrators", "stealth", "waaagh", "found-em", "taktikal-know-wotz", "nowhere-to-hide", "bomb-squig"],
	"stormboyz": ["deep-strike", "waaagh", "rokkit-charge"],
	"big-mek": ["support", "waaagh", "more-dakka", "shokk-boosta"],
	"big-mek-in-mega-armour": ["support", "waaagh", "fix-dat-armour-up", "more-dakka"],
	"big-mek-with-shokk-attack-gun": ["support", "waaagh", "more-dakka", "support-shokka"],
	"mek": ["support", "waaagh", "kustom-dakka", "clever-know-wotz"],
	"weirdboy": ["leader", "waaagh", "unstable-energies", "waaagh-energy"],
	"beastboss": ["leader", "feel-no-pain-6", "waaagh", "keep-huntin", "dodge-dis"],
	"ghazghkull-thraka": ["waaagh", "da-boss", "da-grand-warlords-ladz", "makari-hoist-dat-banner", "prophet-of-da-great-waaagh"],
	"boss-snikrot": ["leader", "deep-strike", "infiltrators", "lone-operative", "stealth", "waaagh", "kunnin-infiltrator", "deff-from-the-shadows"],
	"nazdreg": ["leader", "deep-strike", "waaagh", "intimidating-motivation", "nazdregs-know-wotz", "supreme-kunnin"],
	"zodgrod-wortsnagga": ["leader", "waaagh", "super-runts"],
	"mozrog-skragbad": ["feel-no-pain-5", "waaagh", "one-last-kill", "da-bigger-dey-iz", "beast-snagga-following"],
	"wazdakka-gutsmek": ["deadly-demise-d3", "feel-no-pain-5", "waaagh", "full-throttle"],
	"painboss": ["support", "waaagh", "push-dat-bit-back-in", "hardy-bioniks", "runnin-wiv-da-herd"],
	"beastboss-on-squigosaur": ["feel-no-pain-5", "waaagh", "thundering-stampede", "keep-huntin", "boss-of-da-hunt"],
	"squighog-boyz": ["waaagh", "bomb-squig", "brutal-impact"],
	"warbikers": ["waaagh", "high-speed-carnage"],
	"wartrakks": ["waaagh", "speednob-support", "bust-em"],
	"deffkoptas": ["deep-strike", "waaagh", "deff-from-above", "aerial-manoover"],
	"deffkilla-wartrike": ["leader", "deadly-demise-1", "waaagh", "get-back-in-da-race", "fuel-mixa-grot"],
	"warbuggies": ["deadly-demise-1", "waaagh", "drive-by-skorchin"],
	"rukkatrukk-squigbuggies": ["deadly-demise-1", "waaagh", "squig-barrage"],
	"mek-gunz": ["waaagh", "madcap-artillery"],
	"big-mek-dakkarig": ["deadly-demise-1", "waaagh", "even-more-dakka", "blitz-dem-gitz"],
	"deff-dread": ["deadly-demise-1", "waaagh", "dread-ard"],
	"killa-kans": ["deadly-demise-1", "waaagh", "spiteful-power-trip"],
	"trukk": ["deadly-demise-d3", "firing-deck-12", "waaagh", "pilin-out"],
	"battlewagon": ["deadly-demise-d6", "firing-deck-11", "waaagh", "mobile-fortress"],
	"gunwagon": ["deadly-demise-d6", "waaagh", "mobile-arsenal"],
	"hunta-rig": ["deadly-demise-d6", "feel-no-pain-5", "firing-deck-11", "waaagh", "fully-loaded-butchery", "tramplasquig-charge"],
	"kill-rig": ["deadly-demise-d6", "feel-no-pain-5", "waaagh", "unstable-energies", "wurrboy"],
	"biged-bossbunka": ["deadly-demise-d3", "firing-deck-11", "waaagh", "raucous-occupants", "fortification", "ramshackle-cover"],
	"gorkanaut": ["waaagh", "super-heavy-walker", "deadly-demise-d6", "damaged-7", "gut-hatch", "big-an-stompy"],
	"morkanaut": ["waaagh", "super-heavy-walker", "deadly-demise-d6", "damaged-7", "gut-hatch", "big-an-shooty"],
	"stompa": ["deadly-demise-2d6", "super-heavy-walker", "waaagh", "damaged-10", "idol-of-belligerence", "waaagh-effigy"],
	"blitza-bommer": ["deadly-demise-d3", "damaged-4", "waaagh", "boom-bomb"],
	"burna-bommer": ["deadly-demise-d3", "damaged-4", "waaagh", "burna-bomb"],
	"dakkajet": ["deadly-demise-d3", "damaged-4", "waaagh", "strafing-run"],
	"wazbom-blastajet": ["deadly-demise-d3", "damaged-4", "waaagh", "go-fer-da-weak-spot"],
	"knight-despoiler": ["deadly-demise-d6", "super-heavy-walker", "harbingers-of-dread", "damaged-9", "fearsome-aura"],
	"knight-tyrant": ["deadly-demise-d6-plus-two", "super-heavy-walker", "harbingers-of-dread", "damaged-10", "infernal-aegis", "bastion-of-corruption"],
	"knight-desecrator": ["deadly-demise-d6", "super-heavy-walker", "harbingers-of-dread", "damaged-9", "taskmaster", "obsessive-ruthlessness"],
	"knight-rampager": ["deadly-demise-d6", "super-heavy-walker", "harbingers-of-dread", "damaged-9", "frenzied-rampage", "bloodlust"],
	"knight-abominant": ["deadly-demise-d6", "super-heavy-walker", "harbingers-of-dread", "damaged-9", "warp-storms", "vortex-terrors"],
	"knight-ruinator": ["deadly-demise-d6", "super-heavy-walker", "harbingers-of-dread", "damaged-9", "methodical-destruction", "intimidating-haze"],
	"war-dog-executioner": ["deadly-demise-d3", "harbingers-of-dread", "damaged-5", "ck-executioner"],
	"war-dog-stalker": ["deadly-demise-d3", "harbingers-of-dread", "damaged-5", "scouts-6", "stalker"],
	"war-dog-karnivore": ["deadly-demise-d3", "harbingers-of-dread", "damaged-5", "karnivore"],
	"war-dog-brigand": ["deadly-demise-d3", "harbingers-of-dread", "damaged-5", "brigand"],
	"war-dog-huntsman": ["deadly-demise-d3", "harbingers-of-dread", "damaged-5", "daemonic-hunger"],
	"knight-paladin": ["deadly-demise-d6", "super-heavy-walker", "code-chivalric", "damaged-9", "paladins-duty", "seasoned-noble"],
	"knight-errant": ["deadly-demise-d6", "super-heavy-walker", "code-chivalric", "damaged-9", "errants-duty", "aggressive-assault"],
	"knight-warden": ["deadly-demise-d6", "super-heavy-walker", "code-chivalric", "damaged-9", "wardens-duty", "thin-their-ranks"],
	"knight-gallant": ["deadly-demise-d6", "super-heavy-walker", "code-chivalric", "damaged-9", "gallants-duty", "martial-pride"],
	"knight-crusader": ["deadly-demise-d6", "super-heavy-walker", "code-chivalric", "damaged-9", "crusaders-duty", "punishing-salvoes"],
	"armiger-helverin": ["deadly-demise-d3", "code-chivalric", "damaged-5", "suppression-protocols"],
	"armiger-warglaive": ["deadly-demise-d3", "code-chivalric", "damaged-5", "impetuous-glory"],
	"knight-preceptor": ["deadly-demise-d6", "super-heavy-walker", "code-chivalric", "damaged-9", "mentor", "exemplar-of-the-code"],
	"canis-rex": ["deadly-demise-d6", "super-heavy-walker", "code-chivalric", "damaged-9", "legendary-freeblade", "chainbreaker"],
	"knight-castellan": ["deadly-demise-d6-plus-two", "super-heavy-walker", "code-chivalric", "damaged-10", "ion-aegis", "titan-hunter"],
	"knight-valiant": ["deadly-demise-d6-plus-two", "super-heavy-walker", "code-chivalric", "damaged-10", "ion-aegis", "thundershock"],
	"knight-defender": ["deadly-demise-d6", "super-heavy-walker", "code-chivalric", "damaged-9", "defenders-duty", "selfless-protector", "conversion"],
	"sir-hekhtur": ["lone-operative", "using-sir-hekhtur"],
	"uthar-the-destined": ["leader", "prioritised-efficiency", "ancestral-fortune", "grim-efficiency", "rampart-crest"],
	"kahl": ["leader", "prioritised-efficiency", "kindred-hero", "seized-opportunity", "rampart-crest", "teleport-crest"],
	"einhyr-champion": ["leader", "prioritised-efficiency", "exemplar-of-the-einhyr", "mass-driver-accelerators", "teleport-crest", "weavefield-crest"],
	"grimnyr": ["leader", "prioritised-efficiency", "fortify-psychic", "grimnyrs-regard"],
	"brokhyr-iron-master": ["leader", "prioritised-efficiency", "brokhyr-guild-support", "multispectral-visor", "forgewrought-expertise"],
	"hearthkyn-warriors": ["feel-no-pain-6", "prioritised-efficiency", "luck-has-need-keeps-toil-earns", "panspectral-scanning", "weavefield-crest"],
	"einhyr-hearthguard": ["prioritised-efficiency", "decisive-destruction", "teleport-crest", "weavefield-crest"],
	"cthonian-beserks": ["feel-no-pain-4", "prioritised-efficiency", "cyberstimms", "subterranean-explosives"],
	"hernkyn-pioneers": ["scouts-9", "prioritised-efficiency", "outflanking-mag-riders", "multiwave-comms-array", "panspectral-scanner", "rollbar-searchlight"],
	"sagitaur": ["deadly-demise-1", "prioritised-efficiency", "blistering-advance"],
	"brokhyr-thunderkyn": ["prioritised-efficiency", "breaching-fire", "conversion"],
	"hekaton-land-fortress": ["deadly-demise-d6", "prioritised-efficiency", "damaged-5", "multicog-targeting", "panspectral-scanner", "conversion", "one-shot"],
	"hernkyn-yaegirs": ["infiltrators", "prioritised-efficiency", "pragmatic-hunters"],
	"buri-aegnirssen": ["lone-operative", "stealth", "prioritised-efficiency", "grudge-fuelled-fortitude", "unhinged-vengeance"],
	"memnyr-strategist": ["leader", "prioritised-efficiency", "computational-mastermind", "predictive-guidance"],
	"arkanyst-evaluator": ["deadly-demise-1", "prioritised-efficiency", "science-guild-support", "resource-transmutation", "overcharge"],
	"ironkin-steeljacks-with-heavy-volkanite-disintegrators": ["prioritised-efficiency", "purge-response", "preymark-crest"],
	"ironkin-steeljacks-with-melee-weapons": ["prioritised-efficiency", "merciless-eradication", "preymark-crest"],
	"cthonian-earthshakers": ["prioritised-efficiency", "destabilising-quakes", "geomantic-hunters"],
	"kapricus-defenders": ["deadly-demise-1", "scouts-9", "prioritised-efficiency", "opportunistic-manoeuvre", "smoke-launcher"],
	"kapricus-carrier": ["deadly-demise-1", "firing-deck-5", "scouts-9", "prioritised-efficiency", "scanner-uplinks", "smoke-launcher"],
	"berehk-stornbrow": ["feel-no-pain-4", "leader", "prioritised-efficiency", "break-the-foe", "relentless-avalanche"],
	"archon": ["leader", "power-from-pain", "hatred-eternal", "overlord", "devious-mastermind", "shadowfield", "soul-trap"],
	"succubus": ["leader", "power-from-pain", "lithe-agility", "storm-of-blades", "bloody-spectacle"],
	"lelith-hesperax": ["fights-first", "leader", "power-from-pain", "brides-of-death", "blur-of-blades", "thrilling-spectacle"],
	"haemonculus": ["feel-no-pain-5", "leader", "power-from-pain", "fleshcraft", "fear-incarnate", "pain-adept"],
	"drazhar": ["leader", "power-from-pain", "master-of-blades", "onslaught", "silent-executioner"],
	"kabalite-warriors": ["power-from-pain", "sadistic-raiders", "cruel-enforcers", "kabalite-icon", "phantasm-grenade-launcher"],
	"wyches": ["power-from-pain", "acrobatic-gladiators", "no-escape"],
	"incubi": ["power-from-pain", "decapitating-strikes", "tormentors", "incubi-shrine-token"],
	"mandrakes": ["deep-strike", "infiltrators", "stealth", "power-from-pain", "fade-away", "shade-weavers"],
	"wracks": ["power-from-pain", "experimental-enhancements", "torturers-craft"],
	"raider": ["deadly-demise-d3", "deep-strike", "firing-deck", "power-from-pain", "splinter-racks", "vanguard-of-the-dark-city"],
	"venom": ["deadly-demise-1", "deep-strike", "firing-deck", "stealth", "power-from-pain", "rapid-deployment", "aerialists"],
	"reavers": ["power-from-pain", "matchless-swiftness", "eviscerating-fly-by", "cluster-caltrops", "grav-talon"],
	"hellions": ["deep-strike", "power-from-pain", "battlefield-butchery", "skyboard-evasion", "phantasm-grenade-launcher"],
	"razorwing-jetfighter": ["deadly-demise-d3", "stealth", "power-from-pain", "nowhere-to-run", "ground-attack-craft"],
	"voidraven-bomber": ["deadly-demise-d3", "stealth", "damaged-4", "power-from-pain", "nowhere-to-hide", "void-mine"],
	"scourges-with-heavy-weapons": ["deep-strike", "power-from-pain", "winged-strike", "airborne-evasion"],
	"talos": ["deadly-demise-1", "feel-no-pain-5", "power-from-pain", "mindless-killing-machines", "devoted-to-pain", "torture-device"],
	"cronos": ["deadly-demise-1", "feel-no-pain-5", "power-from-pain", "pain-parasite", "pain-engine"],
	"ravager": ["deadly-demise-d3", "deep-strike", "damaged-4", "power-from-pain", "agonising-suppression", "eradicate-the-foe"],
	"lady-malys": ["feel-no-pain-5", "leader", "power-from-pain", "archon-of-the-poisoned-tongue", "precognisant", "mind-like-a-steel-trap"],
	"hand-of-the-archon": ["scouts-7", "power-from-pain", "assassins-poisons", "archons-will", "kabalite-icon", "phantasm-grenade-launcher", "stimm-needler", "archons-retinue"],
	"scourges-with-shardcarbines": ["deep-strike", "power-from-pain", "swooping-descent", "murderous-crossfire"],
	"fulgrim": ["deadly-demise-d6", "deep-strike", "thrill-seekers", "daemonic-poisons", "daemon-primarch-of-slaanesh", "beguiling-form", "daemonic-speed", "enthralling-hypnosis", "supreme-commander"],
	"lord-exultant": ["leader", "thrill-seekers", "perfectionists", "euphoric-strikes", "lord-of-the-host"],
	"tormentors": ["infiltrators", "thrill-seekers", "objective-defiled", "icon-of-excess"],
	"infractors": ["scouts-6", "thrill-seekers", "excessive-assault", "icon-of-excess"],
	"chaos-terminators": ["deep-strike", "thrill-seekers", "lethal-obsession"],
	"chaos-land-raider": ["deadly-demise-d6", "thrill-seekers", "assault-ramp"],
	"lucius-the-eternal": ["feel-no-pain-5", "leader", "lone-operative", "thrill-seekers", "a-challenge-worthy-of-skill", "duellists-hubris"],
	"lord-kakophonist": ["leader", "thrill-seekers", "obsessive-annunciation", "doom-siren"],
	"sorcerer": ["leader", "thrill-seekers", "warped-interference", "wracking-agonies"],
	"daemon-prince-of-slaanesh": ["deadly-demise-d3", "thrill-seekers", "lord-of-excess", "excessive-vigour", "ecstatic-death"],
	"daemon-prince-of-slaanesh-with-wings": ["deadly-demise-d3", "deep-strike", "thrill-seekers", "daemonic-destruction", "stimulated-by-pain"],
	"noise-marines": ["thrill-seekers", "terrifying-crescendo"],
	"flawless-blades": ["thrill-seekers", "daemonic-patrons"],
	"chaos-spawn": ["feel-no-pain-5", "thrill-seekers", "scuttling-horrors"],
	"maulerfiend": ["deadly-demise-d3", "thrill-seekers", "glutton-for-punishment"],
	"heldrake": ["deadly-demise-d3", "hover", "thrill-seekers", "airborne-predator"],
	"chaos-rhino": ["deadly-demise-d3", "firing-deck", "thrill-seekers", "assault-vehicle"],
	"shalaxi-helbane": ["deadly-demise-d6", "deep-strike", "pact-of-excess", "no-prey-can-evade", "monarch-of-the-hunt"],
	"daemonettes": ["deep-strike", "fights-first", "pact-of-excess", "horrifying-beauty", "daemonic-icon", "instrument-of-chaos"],
	"fiends": ["deep-strike", "pact-of-excess", "soporific-musk"],
	"keeper-of-secrets": ["deadly-demise-d6", "deep-strike", "pact-of-excess", "daemon-lord-of-slaanesh", "mesmerising-form", "shining-aegis"],
	"seekers": ["deep-strike", "scouts-9", "pact-of-excess", "unholy-speed", "daemonic-icon", "instrument-of-chaos"],
	"defiler": ["deadly-demise-d6", "thrill-seekers", "scuttling-walker", "revel-in-desecration"],
	"patriarch": ["deep-strike", "infiltrators", "leader", "might-from-beyond", "cosmic-horror", "psychic-familiar", "supreme-commander"],
	"magus": ["deep-strike", "leader", "spiritual-leader", "mind-control", "psychic-familiar"],
	"primus": ["deep-strike", "leader", "cult-demagogue", "decoys-and-misdirection"],
	"acolyte-iconward": ["deep-strike", "leader", "scouts-6", "nexus-of-devotion", "summon-the-cult"],
	"acolyte-hybrids-with-autopistols": ["deep-strike", "cult-ambush", "claimed-for-the-cult", "cult-icon"],
	"neophyte-hybrids": ["deep-strike", "cult-ambush", "a-plan-generations-in-the-making", "cult-icon"],
	"hybrid-metamorphs": ["deep-strike", "feel-no-pain-5", "scouts-6", "cult-ambush", "brood-surge", "cult-icon"],
	"aberrants": ["deep-strike", "feel-no-pain-5", "cult-ambush", "hulking-bodyguards"],
	"purestrain-genestealers": ["deep-strike", "infiltrators", "cult-ambush", "swift-and-deadly"],
	"goliath-truck": ["deadly-demise-d3", "firing-deck", "fire-support"],
	"goliath-rockgrinder": ["deadly-demise-d3", "firing-deck", "grinding-line-breaker"],
	"abominant": ["deep-strike", "feel-no-pain-5", "leader", "the-chosen-one", "regenerating-gene-mass"],
	"jackal-alphus": ["leader", "scouts-9", "stealth", "priority-target", "master-outrider"],
	"clamavus": ["deep-strike", "support", "voice-of-new-truths", "scrambler-array"],
	"locus": ["deep-strike", "fights-first", "support", "sudden-assault", "bodyguard"],
	"sanctus": ["deep-strike", "infiltrators", "lone-operative", "stealth", "creeping-shadow", "cloaked-assassin", "psychic-spoor"],
	"kelermorph": ["deep-strike", "lone-operative", "heroic-fusillade", "hypersensory-abilities"],
	"nexos": ["deep-strike", "support", "battlefield-analysis", "cult-infiltration"],
	"biophagus": ["deep-strike", "support", "twisted-science", "biological-warfare", "alchemicus-familiar"],
	"achilles-ridgerunners": ["deadly-demise-1", "scouts-9", "crossfire", "flare-launcher", "spotter", "survey-augur"],
	"atalan-jackals": ["scouts-9", "stealth", "cult-ambush", "outrider-gangs", "demolition-run"],
	"reductus-saboteur": ["deep-strike", "infiltrators", "lone-operative", "stealth", "primed-and-ready", "planted-explosives", "one-shot"],
	"benefictus": ["deep-strike", "leader", "bio-horror-disruption", "psionic-shield"],
	"acolyte-hybrids-with-hand-flamers": ["deep-strike", "cult-ambush", "industrialised-destruction", "cult-icon", "one-shot"],
	"grand-master-voldus": ["deep-strike", "leader", "gate-of-infinity", "sanctuary", "hammer-aflame"],
	"grand-master": ["deep-strike", "leader", "gate-of-infinity", "warrior-strategist", "might-of-titan"],
	"brother-captain": ["deep-strike", "leader", "gate-of-infinity", "hammerhand", "eye-of-judgement"],
	"brotherhood-champion": ["deep-strike", "leader", "gate-of-infinity", "clarion-of-haste", "inspiring-exemplar"],
	"castellan-crowe": ["deep-strike", "leader", "gate-of-infinity", "champion-of-the-order-of-purifiers", "foresight"],
	"strike-squad": ["deep-strike", "scouts-6", "gate-of-infinity", "sanctifying-ritual"],
	"brotherhood-terminator-squad": ["deep-strike", "gate-of-infinity", "force-edge", "ancients-banner", "apothecaries-narthecium"],
	"purifier-squad": ["deep-strike", "gate-of-infinity", "sanctity-of-purpose"],
	"paladin-squad": ["deep-strike", "gate-of-infinity", "attuned-onslaught", "ancients-banner", "apothecaries-narthecium"],
	"interceptor-squad": ["deep-strike", "gate-of-infinity", "personal-teleporters"],
	"purgation-squad": ["deep-strike", "gate-of-infinity", "righteous-persecution"],
	"nemesis-dreadknight": ["deadly-demise-d3", "deep-strike", "gate-of-infinity", "indomitable-spirit"],
	"grey-knights-land-raider": ["deadly-demise-d6", "assault-ramp", "one-shot"],
	"grey-knights-land-raider-crusader": ["deadly-demise-d6", "assault-ramp", "one-shot"],
	"grey-knights-land-raider-redeemer": ["deadly-demise-d6", "assault-ramp", "one-shot"],
	"grey-knights-razorback": ["deadly-demise-d3", "fire-focus", "one-shot"],
	"grey-knights-rhino": ["deadly-demise-d3", "firing-deck", "truesilver-aegis", "one-shot"],
	"stormraven-gunship": ["deadly-demise-d6", "hover", "armoured-resilience"],
	"brotherhood-techmarine": ["deep-strike", "leader", "gate-of-infinity", "gk-techmarine-lone-operative", "blessing-of-the-omnissiah", "guardians-of-the-machine"],
	"grey-knights-venerable-dreadnought": ["deadly-demise-1", "deep-strike", "gate-of-infinity", "guidance-of-the-ancients"],
	"grand-master-in-nemesis-dreadknight": ["deadly-demise-d3", "deep-strike", "gate-of-infinity", "surge-of-wrath", "warrior-strategist"],
	"brotherhood-librarian": ["deep-strike", "leader", "gate-of-infinity", "sanctic-hood", "haloed-in-soulfire"],
	"brotherhood-chaplain": ["deep-strike", "leader", "gate-of-infinity", "zealous-path", "litanies-of-sanctity"],
	"grey-knights-stormhawk-interceptor": ["deadly-demise-d3", "interceptor"],
	"grey-knights-stormtalon-gunship": ["deadly-demise-d3", "strafing-run"],
	"trajann-valoris": ["deep-strike", "feel-no-pain-5", "leader", "aegis-of-the-emperor", "aquila-commander", "martial-katah", "captain-general", "moment-shackle", "supreme-commander"],
	"shield-captain": ["deep-strike", "leader", "aquila-commander", "aegis-of-the-emperor", "martial-katah", "master-of-katahs", "vengeful-surge", "praesidium-shield"],
	"shield-captain-in-allarus-terminator-armour": ["deep-strike", "leader", "aegis-of-the-emperor", "aquila-commander", "martial-katah", "master-of-katahs", "archeotech-teleport-shunter"],
	"shield-captain-on-dawneagle-jetbike": ["deep-strike", "leader", "aegis-of-the-emperor", "aquila-commander", "martial-katah", "master-of-katahs", "sweeping-advance"],
	"custodian-wardens": ["deep-strike", "aegis-of-the-emperor", "martial-katah", "living-fortress", "vexilla"],
	"allarus-custodians": ["deep-strike", "aegis-of-the-emperor", "martial-katah", "slayer-of-tyrants", "vexilla"],
	"vertus-praetors": ["deep-strike", "aegis-of-the-emperor", "martial-katah", "quicksilver-execution"],
	"contemptor-achillus-dreadnought": ["damaged-4", "deadly-demise-d3", "aegis-of-the-emperor", "martial-katah", "unyielding-ancient"],
	"caladius-grav-tank": ["damaged-5", "deadly-demise-d3", "deep-strike", "aegis-of-the-emperor", "destructor-optics"],
	"coronus-grav-carrier": ["damaged-6", "deadly-demise-d6", "deep-strike", "aegis-of-the-emperor", "repulsor-suspensor-technology", "assault-vehicle"],
	"telemon-heavy-dreadnought": ["damaged-5", "deadly-demise-d3", "aegis-of-the-emperor", "martial-katah", "guardian-eternal"],
	"contemptor-galatus-dreadnought": ["damaged-4", "deadly-demise-d3", "aegis-of-the-emperor", "martial-katah", "unyielding-ancient"],
	"pallas-grav-attack": ["deadly-demise-1", "deep-strike", "aegis-of-the-emperor", "mobile-hunter"],
	"blade-champion": ["deep-strike", "leader", "aegis-of-the-emperor", "martial-katah", "swift-onslaught", "sword-of-the-throne"],
	"knight-centura": ["scouts-7", "support", "daughters-of-the-abyss", "seekers-instincts", "corner-the-quarry"],
	"anathema-psykana-rhino": ["deadly-demise-d3", "firing-deck", "daughters-of-the-abyss", "assault-vehicle", "one-shot"],
	"custodian-guard-sodality": ["deep-strike", "aegis-of-the-emperor", "martial-katah", "impenetrable-defence", "vexilla"],
	"prosecutor-squad": ["daughters-of-the-abyss", "purity-of-execution"],
	"venatari-with-verutum-lances": ["deep-strike", "aegis-of-the-emperor", "martial-katah", "take-wing", "neutronium-cascade-mine", "swift-ruin"],
	"aquilon-terminators-with-solarite-power-gauntlets": ["deep-strike", "aegis-of-the-emperor", "martial-katah", "dread-foe"],
	"sentinel-guard-sodality": ["deep-strike", "aegis-of-the-emperor", "martial-katah", "stand-vigil", "praesidium-shield", "vexilla"],
	"witchseeker-squad": ["scouts-7", "daughters-of-the-abyss", "sanctified-flames"],
	"gyrfalcon-jetbike-sodality": ["deep-strike", "aegis-of-the-emperor", "martial-katah", "death-blow"],
	"vigilator-squad": ["daughters-of-the-abyss", "deft-parry"],
	"aquilon-terminators-with-solarite-power-talons": ["deep-strike", "aegis-of-the-emperor", "martial-katah", "reap-a-terrible-tally"],
	"caladius-annihilator-grav-tank": ["damaged-5", "deadly-demise-d3", "deep-strike", "aegis-of-the-emperor", "advanced-firepower"],
	"venatari-with-kinetic-destroyers": ["deep-strike", "aegis-of-the-emperor", "martial-katah", "take-wing", "neutronium-cascade-mine", "strike-from-the-skies"],
}

static func identity(unit: Dictionary) -> String:
	return str(unit.get("definition_id", "")).get_slice(":", 3)

static func cannot_receive_enhancements(identity_or_id: String) -> bool:
	var identity := identity_or_id.get_slice(":", 3) if identity_or_id.count(":") >= 3 else identity_or_id
	return "ctan-shard" in RULES.get(identity, [])

static func enabled(state: Dictionary) -> bool:
	return state.get("unit_abilities", {}).get("implementation", "") == ID

static func sources(state: Dictionary, squad: int, name: String) -> Array[int]:
	var result: Array[int] = []
	if not enabled(state): return result
	# Outflank is checked while selecting positions for a unit that is still in reserves.
	# Keep its living datasheet source available off the battlefield until ingress resolves.
	if name == "outflank":
		for model: int in state.get("units", {}):
			var unit: Dictionary = state.units[model]
			if int(unit.get("squad", -1)) != squad or int(unit.get("wounds", 0)) <= 0: continue
			if name in RULES.get(identity(unit), []): result.append(model)
		return result
	for model: int in Geometry.alive(state, squad):
		var unit_identity := identity(state.units[model])
		if unit_identity == "chaplain-grimaldus" and str(state.units[model].get("chaplain_grimaldus_role", "")) != "chaplain": continue
		if unit_identity == "cato-sicarius" and LeaderCatalog.army_has_calgar(state, int(state.units[model].owner)):
			if name == "leader": continue
			if name == "support": result.append(model); continue
		if name == "deep-strike" and int(state.get("unit_abilities", {}).get("thunderhawk_targets", {}).get(state.squads[squad].owner, -1)) == squad:
			result.append(model)
			continue
		if name == "deep-strike" and _unit_has_votann_teleport_crest(state, squad):
			result.append(model)
			continue
		if name == "deep-strike" and unit_identity == "reiver-squad" and not state.squads[squad].get("reiver_grav_chutes", false): continue
		if name == "grav-chutes" and unit_identity == "reiver-squad" and not state.squads[squad].get("reiver_grav_chutes", false): continue
		if name == "grapnel-launchers" and unit_identity == "reiver-squad" and not state.squads[squad].get("reiver_grapnel_launchers", false): continue
		if name == "helix-gauntlet" and not state.units[model].get("helix_gauntlet", false): continue
		if name == "watcher-in-the-dark" and unit_identity == "deathwing-knights" and not bool(state.squads.get(squad, {}).get("deathwing_knights_watcher_equipped", false)): continue
		if name == "watcher-in-the-dark" and unit_identity == "deathwing-terminator-squad" and not bool(state.squads.get(squad, {}).get("deathwing_terminator_watcher_equipped", false)): continue
		if unit_identity == "ravenwing-command-squad":
			var command_role := str(state.units[model].get("ravenwing_command_role", ""))
			var required_role: String = str({"ravenwing-astartes-banner": "Ravenwing Ancient", "ravenwing-honour-or-death": "Ravenwing Champion", "narthecium": "Ravenwing Apothecary"}.get(name, ""))
			if not required_role.is_empty() and command_role != required_role: continue
		if name == "relic-shield" and not state.units[model].get("relic_shield", false): continue
		if name == "stealth" and unit_identity == "tomb-blades" and not ("shadowloom" in state.units[model].get("wargear", [])): continue
		if name == "combat-shield" and not state.units[model].get("combat_shield", false): continue
		if name == "storm-shield":
			var equipped: bool = unit_identity == "lieutenant" and bool(state.units[model].get("lieutenant_storm_shield", false))
			equipped = equipped or (unit_identity == "terminator-assault-squad" and state.units[model].get("terminator_assault_storm_shield", false))
			equipped = equipped or (unit_identity == "deathwatch-veterans" and state.units[model].get("deathwatch_veteran_storm_shield", false))
			equipped = equipped or (unit_identity == "deathwatch-terminator-squad" and state.units[model].get("deathwatch_terminator_storm_shield", false))
			equipped = equipped or (unit_identity == "decimus-kill-team" and state.units[model].get("decimus_storm_shield", false))
			equipped = equipped or (unit_identity == "wolf-guard-terminators" and state.units[model].get("wolf_guard_terminator_storm_shield", false))
			equipped = equipped or (unit_identity == "thunderwolf-cavalry" and state.units[model].get("thunderwolf_cavalry_storm_shield", false))
			equipped = equipped or (unit_identity == "wolf-guard-headtakers" and state.units[model].get("wolf_guard_headtaker_storm_shield", false))
			equipped = equipped or (unit_identity == "vanguard-veteran-squad" and state.units[model].get("vanguard_veteran_squad_loadout", "bolt-pistol") == "storm-shield")
			if not equipped: continue
		if name == "death-totem" and unit_identity in ["wulfen", "wulfen-with-storm-shields"] and not bool(state.units[model].get("wulfen_death_totem", false)): continue
		if unit_identity == "canoptek-macrocytes" and name == "accelerator-mandible" and str(state.units[model].get("canoptek_macrocytes_loadout", "gauss-scalpel")) != "accelerator-mandible": continue
		if unit_identity == "canoptek-macrocytes" and name == "nanoscarab-projector" and str(state.units[model].get("canoptek_macrocytes_loadout", "gauss-scalpel")) != "atomiser-beam-projector": continue
		if unit_identity == "canoptek-spyders" and name == "fabricator-claw-array" and not bool(state.units[model].get("canoptek_spyders_fabricator_claw_array", false)): continue
		if unit_identity == "canoptek-spyders" and name == "gloom-prism" and not bool(state.units[model].get("canoptek_spyders_gloom_prism", false)): continue
		if name == "resurrection-orb" and unit_identity == "overlord":
			if "resurrection-orb" not in state.units[model].get("wargear", []): continue
			if state.units[model].get("ranged_weapons", []).any(func(w: Variant) -> bool: return w is Dictionary and (str(w.get("id", "")) == "tachyon-arrow" or str(w.get("profiles", {}).get("standard", {}).get("name", "")).to_lower() == "tachyon arrow")): continue
		if name == "resurrection-orb" and unit_identity == "lokhust-lord":
			if "resurrection-orb" not in state.units[model].get("wargear", []) and str(state.units[model].get("lokhust_lord_wargear", "none")) != "resurrection-orb": continue
		if name == "resurrection-orb" and unit_identity == "catacomb-command-barge":
			if "resurrection-orb" not in state.units[model].get("wargear", []) and str(state.units[model].get("ccb_wargear", "none")) != "resurrection-orb": continue
		if name == "nanoscarab-amulet" and unit_identity == "lokhust-lord":
			if "nanoscarab-amulet" not in state.units[model].get("wargear", []) and str(state.units[model].get("lokhust_lord_wargear", "none")) != "nanoscarab-amulet": continue
		if name == "dispersion-shield" and unit_identity == "lychguard" and not bool(state.units[model].get("lychguard_dispersion_shield", false)): continue
		if name == "scouts-8" and unit_identity == "geomancer":
			var has_macrocytes := false
			for member_id: int in state.get("units", {}):
				if int(state.units[member_id].get("squad", -1)) == squad and identity(state.units[member_id]) == "canoptek-macrocytes":
					has_macrocytes = true
					break
			if not has_macrocytes: continue
		if name in RULES.get(identity(state.units[model]), []): result.append(model)
	return result

static func _unit_has_votann_teleport_crest(state: Dictionary, squad: int) -> bool:
	for model: int in Geometry.alive(state, squad):
		if str(state.units[model].get("votann_crest", "")) == "teleport-crest":
			return true
	return false

static func has(state: Dictionary, squad: int, name: String) -> bool:
	return not sources(state, squad, name).is_empty()

static func doctrine(state: Dictionary, squad: int) -> String:
	if not enabled(state): return ""
	var record: Dictionary = state.unit_abilities.doctrines.get(squad, {})
	return str(record.get("doctrine", ""))

static func additional_doctrines(state: Dictionary, squad: int) -> Array[String]:
	var result: Array[String] = []
	if not enabled(state): return result
	if has(state, squad, "warden-of-the-imperium-nihilus"):
		result.append_array(["assault", "tactical"])
	if has(state, squad, "guile-of-the-wolf"):
		result.append_array(["assault", "devastator", "tactical"])
	for doctrine: String in state.unit_abilities.get("additional_doctrines", {}).get(squad, []):
		if doctrine not in result: result.append(doctrine)
	return result
