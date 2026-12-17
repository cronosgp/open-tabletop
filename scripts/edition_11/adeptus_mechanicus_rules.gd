extends RefCounted
## Adeptus Mechanicus (000000015) faction rules: Doctrina Imperatives (000008382),
## Rad-Zone Corps (000000762: Rad-bombardment 000008384), Enhancements, Stratagems.

const Capabilities = preload("res://scripts/edition_11/capabilities.gd")
const DatasheetAbilities = preload("res://scripts/edition_11/adeptus_mechanicus_unit_abilities.gd")
const EffectDescriptorEngine = preload("res://scripts/edition_11/effect_descriptor_engine.gd")
const DetachmentStateScript = preload("res://scripts/edition_11/detachment_state.gd")

const ID := "adeptus-mechanicus-11e-rad-zone-corps-v1"
const DETACHMENT_ID := "rad-zone-corps"
const DEFINITION_PREFIX := "40kdc:11e:adeptus-mechanicus:"
const FACTION_NAME := "Adeptus Mechanicus"

const DOCTRINA_ABILITY_ID := "000008382"

## Datasheet unit abilities implemented by adeptus_mechanicus_unit_abilities.gd.
const DATASHEET_CAPABILITIES: Array[String] = [
	"canticles-of-the-omnissiah", "mechanicus-bodyguard", "self-repair-mechanisms",
	"supreme-commander", "invocation-of-machine-vengeance", "mantra-of-discipline",
	"shroudpsalm", "lord-of-the-machine-cult", "data-spike", "enginseer",
	"omnissiahs-blessing", "vengeance-for-the-omnissiah", "breaching-command",
	"sentinel-directives", "electro-infusion", "electro-shock", "robotic-bodyguard",
	"repulsor-grid", "battle-protocols", "data-severed", "enhanced-data-tether",
	"omnispex", "objective-scouted", "rad-saturation", "voices-in-the-code",
	"neurostatic-interference", "optimised-gait", "elevated-strider",
	"broad-spectrum-data-tether", "dynamic-efficiency", "emanatus-force-field",
	"scuttling-walker", "galvanic-field", "defend-the-divine-work", "fire-support",
	"blistering-salvoes", "line-breakers", "tactica-obliqua", "searing-conflagration",
	"ride-the-thermals", "chaff-launcher", "command-uplink", "aerial-deployment",
	"strafing-run", "bomb-rack", "seekers-of-divine-arcana", "cogitative-instincts",
	"control-edict", "servo-skull-uplink", "focused-hunters", "dread-snipers",
	"achillan-eye", "sydonian-sentinel", "network-override", "attached-unit",
	"rod-of-the-war-forge", "secutor-of-olympus", "fanatical-devotion",
	"adaptive-tactics", "the-fires-of-mars", "broad-spectrum-targeting-augurs",
	"monocular-targeting-helms",
]

const DETACHMENTS := {
	"rad-zone-corps": {"id": "rad-zone-corps", "source_id": "000000762", "name": "Rad-Zone Corps", "dp": 2, "force_dispositions": ["take-and-hold"], "ability_id": "000008384", "ability_name": "Rad-bombardment", "supported": true},
	"skitarii-hunter-cohort": {"id": "skitarii-hunter-cohort", "source_id": "000000820", "name": "Skitarii Hunter Cohort", "dp": 2, "force_dispositions": ["reconnaissance"], "ability_id": "000008559", "ability_name": "Stealth Optimisation", "supported": true},
	"data-psalm-conclave": {"id": "data-psalm-conclave", "source_id": "000000821", "name": "Data-Psalm Conclave", "dp": 2, "force_dispositions": ["disruption"], "ability_id": "000008563", "ability_name": "Benedictions Of The Omnissiah", "supported": true},
	"explorator-maniple": {"id": "explorator-maniple", "source_id": "000000822", "name": "Explorator Maniple", "dp": 2, "force_dispositions": ["priority-assets"], "ability_id": "000008567", "ability_name": "Acquisition At Any Cost", "supported": true},
	"cohort-cybernetica": {"id": "cohort-cybernetica", "source_id": "000000823", "name": "Cohort Cybernetica", "dp": 1, "force_dispositions": ["take-and-hold"], "ability_id": "000008571", "ability_name": "Cyber-Psalm Programming", "supported": true},
	"haloscreed-battle-clade": {"id": "haloscreed-battle-clade", "source_id": "000000984", "name": "Haloscreed Battle Clade", "dp": 3, "force_dispositions": ["priority-assets", "purge-the-foe"], "ability_id": "000009744", "ability_name": "Noospheric Transference", "supported": true},
	"eradication-cohort": {"id": "eradication-cohort", "source_id": "000001143", "name": "Eradication Cohort", "dp": 2, "force_dispositions": ["purge-the-foe"], "ability_id": "000010746", "ability_name": "Murderous Imperative", "supported": true},
	"cohort-acquisitus": {"id": "cohort-acquisitus", "source_id": "000001158", "name": "Cohort Acquisitus", "dp": 1, "force_dispositions": ["reconnaissance"], "ability_id": "000010870", "ability_name": "Noospheric Recon", "supported": true},
	"lords-of-the-forge": {"id": "lords-of-the-forge", "source_id": "000001159", "name": "Lords of the Forge", "dp": 2, "force_dispositions": ["priority-assets"], "ability_id": "000010874", "ability_name": "War-Form Mantles", "supported": true},
	"luminen-auto-choir": {"id": "luminen-auto-choir", "source_id": "000001160", "name": "Luminen Auto-choir", "dp": 1, "force_dispositions": ["disruption"], "ability_id": "000010878", "ability_name": "Cyber-Static Canticles", "supported": true},
}

const ENHANCEMENTS := {
	"radial-suffusion": {"id": "000008385002", "name": "Radial Suffusion", "cost": 25, "detachment": DETACHMENT_ID},
	"malphonic-susurrus": {"id": "000008385003", "name": "Malphonic Susurrus", "cost": 20, "detachment": DETACHMENT_ID},
	"peerless-eradicator": {"id": "000008385004", "name": "Peerless Eradicator", "cost": 20, "detachment": DETACHMENT_ID},
	"autoclavic-denunciation": {"id": "000008385005", "name": "Autoclavic Denunciation", "cost": 15, "detachment": DETACHMENT_ID},
	"cantic-thrallnet": {"id": "000008560002", "name": "Cantic Thrallnet", "cost": 25, "detachment": "skitarii-hunter-cohort", "skitarii_marshal_only": true},
	"clandestine-infiltrator": {"id": "000008560003", "name": "Clandestine Infiltrator", "cost": 15, "detachment": "skitarii-hunter-cohort", "skitarii_only": true},
	"veiled-hunter": {"id": "000008560004", "name": "Veiled Hunter", "cost": 10, "detachment": "skitarii-hunter-cohort", "skitarii_marshal_only": true},
	"battle-sphere-uplink": {"id": "000008560005", "name": "Battle-sphere Uplink", "cost": 25, "detachment": "skitarii-hunter-cohort", "skitarii_only": true},
	"mechanicus-locum": {"id": "000008564002", "name": "Mechanicus Locum", "cost": 5, "detachment": "data-psalm-conclave", "target": "tech-priest"},
	"mantle-of-the-gnosticarch": {"id": "000008564003", "name": "Mantle of the Gnosticarch", "cost": 10, "detachment": "data-psalm-conclave", "target": "tech-priest"},
	"data-blessed-autosermon": {"id": "000008564004", "name": "Data-blessed Autosermon", "cost": 15, "detachment": "data-psalm-conclave", "target": "tech-priest"},
	"temporcopia": {"id": "000008564005", "name": "Temporcopia", "cost": 20, "detachment": "data-psalm-conclave", "target": "tech-priest"},
	"magos": {"id": "000008568002", "name": "Magos", "cost": 10, "detachment": "explorator-maniple", "target": "tech-priest"},
	"genetor": {"id": "000008568003", "name": "Genetor", "cost": 20, "detachment": "explorator-maniple", "target": "tech-priest"},
	"logis": {"id": "000008568004", "name": "Logis", "cost": 15, "detachment": "explorator-maniple", "target": "tech-priest"},
	"artisan": {"id": "000008568005", "name": "Artisan", "cost": 10, "detachment": "explorator-maniple", "target": "tech-priest"},
	"necromechanic": {"id": "000008572002", "name": "Necromechanic", "cost": 20, "detachment": "cohort-cybernetica", "target": "tech-priest"},
	"lord-of-machines": {"id": "000008572003", "name": "Lord of Machines", "cost": 15, "detachment": "cohort-cybernetica", "target": "tech-priest"},
	"emotionless-clarity": {"id": "000008572004", "name": "Emotionless Clarity", "cost": 10, "detachment": "cohort-cybernetica", "target": "tech-priest"},
	"arch-negator": {"id": "000008572005", "name": "Arch-negator", "cost": 5, "detachment": "cohort-cybernetica", "target": "tech-priest"},
	"transoracular-dyad-wafers": {"id": "000009745002", "name": "Transoracular Dyad Wafers", "cost": 15, "detachment": "haloscreed-battle-clade", "target": "cybernetica-datasmith"},
	"cognitive-reinforcement": {"id": "000009745003", "name": "Cognitive Reinforcement", "cost": 30, "detachment": "haloscreed-battle-clade", "target": "non-datasmith"},
	"sanctified-ordnance": {"id": "000009745004", "name": "Sanctified Ordnance", "cost": 10, "detachment": "haloscreed-battle-clade", "target": "admech"},
	"inloaded-lethality": {"id": "000009745005", "name": "Inloaded Lethality", "cost": 15, "detachment": "haloscreed-battle-clade", "target": "dominus-manipulus"},
	"omnicogitator": {"id": "000010747002", "name": "Omnicogitator", "cost": 25, "detachment": "eradication-cohort", "target": "skitarii-marshal"},
	"martial-signatum-amplificator": {"id": "000010747003", "name": "Martial Signatum Amplificator", "cost": 15, "detachment": "eradication-cohort", "target": "tech-priest"},
	"belicosa-class-capacitor-vanes": {"id": "000010747004", "name": "Belicosa-Class Capacitor Vanes", "cost": 25, "detachment": "eradication-cohort", "target": "admech"},
	"omnissiahs-fury": {"id": "000010747005", "name": "Omnissiah's Fury", "cost": 10, "detachment": "eradication-cohort", "target": "skitarii-marshal"},
	"explorator-dispensation": {"id": "000010871002", "name": "Explorator Dispensation", "cost": 20, "detachment": "cohort-acquisitus", "target": "skitarii-marshal"},
	"stealth-screened-cybercanids": {"id": "000010871003", "name": "Stealth-Screened Cybercanids", "cost": 15, "detachment": "cohort-acquisitus", "target": "serberys-raiders"},
	"vinghs-wafers-of-dynamism": {"id": "000010875002", "name": "Vingh's Wafers of Dynamism", "cost": 25, "detachment": "lords-of-the-forge", "target": "cybernetica-datasmith"},
	"tl-4-9": {"id": "000010875003", "name": "TL-4\u00d89", "cost": 30, "detachment": "lords-of-the-forge", "target": "admech"},
	"voltagheist-reliquary": {"id": "000010879002", "name": "Voltagheist Reliquary", "cost": 15, "detachment": "luminen-auto-choir", "target": "tech-priest"},
	"electromiasmic-brazier": {"id": "000010879003", "name": "Electromiasmic Brazier", "cost": 10, "detachment": "luminen-auto-choir", "target": "tech-priest"},
}

const ENHANCEMENT_ELIGIBLE_SLUGS: Array[String] = []

const SUPPORTED_DETACHMENT_CAPABILITIES: Array[String] = [
	"rad-zone-corps", "skitarii-hunter-cohort", "data-psalm-conclave", "explorator-maniple",
	"cohort-cybernetica", "haloscreed-battle-clade", "eradication-cohort", "cohort-acquisitus",
	"lords-of-the-forge", "luminen-auto-choir",
]

const BENEDICTIONS: Array[String] = ["panegyric-procession", "citation-in-savagery"]
const HALO_OVERRIDES: Array[String] = [
	"electromotive-energisation", "microactuator-bracing", "predation-protocols", "muted-servomotors",
]

const STRATAGEMS := {
	"baleful-halo": {"id": "000008386002", "name": "Baleful Halo", "cost": 2, "turn": "either", "phase": ["fight"], "detachment": DETACHMENT_ID},
	"extinction-order": {"id": "000008386003", "name": "Extinction Order", "cost": 1, "turn": "own", "phase": ["command"], "detachment": DETACHMENT_ID},
	"aggressor-imperative": {"id": "000008386004", "name": "Aggressor Imperative", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": DETACHMENT_ID},
	"pre-calibrated-purge-solution": {"id": "000008386005", "name": "Pre-calibrated Purge Solution", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": DETACHMENT_ID},
	"lethal-dosage": {"id": "000008386006", "name": "Lethal Dosage", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": DETACHMENT_ID},
	"bulwark-imperative": {"id": "000008386007", "name": "Bulwark Imperative", "cost": 2, "turn": "opponent", "phase": ["shooting"], "detachment": DETACHMENT_ID},
	"bionic-endurance": {"id": "000008561002", "name": "Bionic Endurance", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "skitarii-hunter-cohort"},
	"binharic-offence": {"id": "000008561003", "name": "Binharic Offence", "cost": 2, "turn": "either", "phase": ["shooting", "fight"], "detachment": "skitarii-hunter-cohort"},
	"expedited-purge-protocol": {"id": "000008561004", "name": "Expedited Purge Protocol", "cost": 1, "turn": "own", "phase": ["charge"], "detachment": "skitarii-hunter-cohort"},
	"isolate-and-destroy": {"id": "000008561005", "name": "Isolate and Destroy", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "skitarii-hunter-cohort"},
	"shroud-protocols": {"id": "000008561006", "name": "Shroud Protocols", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": "skitarii-hunter-cohort"},
	"programmed-withdrawal": {"id": "000008561007", "name": "Programmed Withdrawal", "cost": 1, "turn": "opponent", "phase": ["fight"], "detachment": "skitarii-hunter-cohort"},
	"chant-of-the-remorseless-fist": {"id": "000008565003", "name": "Chant of the Remorseless Fist", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "data-psalm-conclave"},
	"luminescent-blessing": {"id": "000008565007", "name": "Luminescent Blessing", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": "data-psalm-conclave"},
	"incantation-of-the-iron-soul": {"id": "000008565002", "name": "Incantation of the Iron Soul", "cost": 1, "turn": "either", "phase": ["any"], "detachment": "data-psalm-conclave"},
	"verse-of-vengeance": {"id": "000008565004", "name": "Verse of Vengeance", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "data-psalm-conclave"},
	"tribute-of-emphatic-veneration": {"id": "000008565005", "name": "Tribute of Emphatic Veneration", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "data-psalm-conclave"},
	"litany-of-the-electromancer": {"id": "000008565006", "name": "Litany of the Electromancer", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "data-psalm-conclave"},
	"priority-reclamation": {"id": "000008569003", "name": "Priority Reclamation", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "explorator-maniple"},
	"auto-oracular-retrieval": {"id": "000008569005", "name": "Auto-oracular Retrieval", "cost": 2, "turn": "own", "phase": ["shooting"], "detachment": "explorator-maniple"},
	"cached-acquisition": {"id": "000008569002", "name": "Cached Acquisition", "cost": 1, "turn": "either", "phase": ["any"], "detachment": "explorator-maniple"},
	"reactive-safeguard": {"id": "000008569007", "name": "Reactive Safeguard", "cost": 1, "turn": "opponent", "phase": ["charge"], "detachment": "explorator-maniple"},
	"incense-exhausts": {"id": "000008569006", "name": "Incense Exhausts", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": "explorator-maniple"},
	"infoslave-skull": {"id": "000008569004", "name": "Infoslave Skull", "cost": 1, "turn": "own", "phase": ["command"], "detachment": "explorator-maniple"},
	"motive-imperative": {"id": "000008573002", "name": "Motive Imperative", "cost": 1, "turn": "own", "phase": ["command"], "detachment": "cohort-cybernetica"},
	"auto-divinatory-targeting": {"id": "000008573003", "name": "Auto-divinatory Targeting", "cost": 1, "turn": "own", "phase": ["command"], "detachment": "cohort-cybernetica"},
	"benevolence-of-the-omnissiah": {"id": "000008573007", "name": "Benevolence of the Omnissiah", "cost": 1, "turn": "own", "phase": ["command"], "detachment": "cohort-cybernetica"},
	"machine-spirit-resurgent": {"id": "000008573004", "name": "Machine Spirit Resurgent", "cost": 1, "turn": "own", "phase": ["command"], "detachment": "cohort-cybernetica"},
	"machine-superiority": {"id": "000008573005", "name": "Machine Superiority", "cost": 1, "turn": "own", "phase": ["command"], "detachment": "cohort-cybernetica"},
	"transcendent-cogitation": {"id": "000008573006", "name": "Transcendent Cogitation", "cost": 1, "turn": "own", "phase": ["command"], "detachment": "cohort-cybernetica"},
	"targeting-override": {"id": "000009746003", "name": "Targeting Override", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "haloscreed-battle-clade"},
	"eradication-protocols": {"id": "000009746002", "name": "Eradication Protocols", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "haloscreed-battle-clade"},
	"neural-overload": {"id": "000009746004", "name": "Neural Overload", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "haloscreed-battle-clade"},
	"aggressive-impulse": {"id": "000009746005", "name": "Aggressive Impulse", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "haloscreed-battle-clade"},
	"guided-retreat": {"id": "000009746006", "name": "Guided Retreat", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "haloscreed-battle-clade"},
	"analytical-divination": {"id": "000009746007", "name": "Analytical Divination", "cost": 1, "turn": "opponent", "phase": ["movement"], "detachment": "haloscreed-battle-clade"},
	"precision-onslaught": {"id": "000010748006", "name": "Precision Onslaught", "cost": 1, "turn": "own", "phase": ["charge"], "detachment": "eradication-cohort"},
	"analytic-reprisals": {"id": "000010748007", "name": "Analytic Reprisals", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": "eradication-cohort"},
	"unrelenting-aggression": {"id": "000010748003", "name": "Unrelenting Aggression", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "eradication-cohort"},
	"threat-cogitation-targeters": {"id": "000010748005", "name": "Threat-Cogitation Targeters", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "eradication-cohort"},
	"servo-driven-charge": {"id": "000010748002", "name": "Servo-Driven Charge", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "eradication-cohort"},
	"unshackled-wrath": {"id": "000010748004", "name": "Unshackled Wrath", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "eradication-cohort"},
	"repolarised-augurs": {"id": "000010872003", "name": "Repolarised Augurs", "cost": 1, "turn": "opponent", "phase": ["movement"], "detachment": "cohort-acquisitus"},
	"defect-scrutiny": {"id": "000010872002", "name": "Defect Scrutiny", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "cohort-acquisitus"},
	"clandestine-reposition": {"id": "000010872004", "name": "Clandestine Reposition", "cost": 1, "turn": "opponent", "phase": ["fight"], "detachment": "cohort-acquisitus"},
	"scriptural-prognosis": {"id": "000010876002", "name": "Scriptural Prognosis", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "lords-of-the-forge"},
	"overloaded-safeguards": {"id": "000010876003", "name": "Overloaded Safeguards", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "lords-of-the-forge"},
	"holy-avarice": {"id": "000010876004", "name": "Holy Avarice", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "lords-of-the-forge"},
	"echoes-of-the-conduit-wars": {"id": "000010880002", "name": "Echoes of the Conduit Wars", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "luminen-auto-choir"},
	"chant-of-electrotraction": {"id": "000010880003", "name": "Chant of Electrotraction", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "luminen-auto-choir"},
	"momentum-feedback": {"id": "000010880004", "name": "Momentum Feedback", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": "luminen-auto-choir"},
}

static func enhancement_allowed_for_unit(enhancement_id: String, identity: String, keywords: Array) -> bool:
	if not ENHANCEMENTS.has(enhancement_id):
		return false
	var upper_kw := _upper_keywords(keywords)
	if "ADEPTUS MECHANICUS" not in upper_kw or "EPIC HERO" in upper_kw:
		return false
	var rec: Dictionary = ENHANCEMENTS[enhancement_id]
	var slug := identity.get_slice(":", 3) if identity.count(":") >= 3 else identity
	var target := str(rec.get("target", ""))
	if target == "" and "CHARACTER" not in upper_kw:
		return false
	match target:
		"tech-priest":
			return "TECH-PRIEST" in upper_kw or slug.begins_with("tech-priest")
		"cybernetica-datasmith":
			return slug == "cybernetica-datasmith" or "CYBERNETICA DATASMITH" in upper_kw
		"non-datasmith":
			return slug != "cybernetica-datasmith" and "CYBERNETICA DATASMITH" not in upper_kw
		"dominus-manipulus":
			return slug in ["tech-priest-dominus", "tech-priest-manipulus"]
		"skitarii-marshal":
			return slug == "skitarii-marshal" or "SKITARII MARSHAL" in upper_kw
		"serberys-raiders":
			return slug == "serberys-raiders" or "SERBERYS RAIDERS" in upper_kw
		"admech":
			return true
	if bool(rec.get("skitarii_marshal_only", false)):
		return "SKITARII MARSHAL" in upper_kw or slug == "skitarii-marshal"
	if bool(rec.get("skitarii_only", false)):
		return "SKITARII" in upper_kw
	return true

static func _upper_keywords(keywords: Array) -> Array[String]:
	var out: Array[String] = []
	for kw: Variant in keywords:
		out.append(str(kw).strip_edges().to_upper())
	return out

static func _unit_is_admech(unit: Dictionary) -> bool:
	if str(unit.get("definition_id", "")).begins_with(DEFINITION_PREFIX):
		return true
	return "ADEPTUS MECHANICUS" in _upper_keywords(unit.get("keywords", []))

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

static func _squad_is_admech(state: Dictionary, squad: int) -> bool:
	for u: Dictionary in _squad_units(state, squad, false):
		if _unit_is_admech(u):
			return true
	return false

static func _slug_of(identity: String) -> String:
	return identity.get_slice(":", 3) if identity.count(":") >= 3 else identity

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

static func _battle_shocked(state: Dictionary, squad: int) -> bool:
	return bool(state.get("squads", {}).get(squad, {}).get("battle_shocked", false))

static func _charged(state: Dictionary, squad: int) -> bool:
	return bool(state.get("squads", {}).get(squad, {}).get("charged", false))

# ---------------------------------------------------------------------------
# Secondary detachments (Track B)
# ---------------------------------------------------------------------------

# --- Data-Psalm Conclave: Benedictions of the Omnissiah -----------------

static func select_benediction(state: Dictionary, owner: int, benediction: String) -> Dictionary:
	if not enabled(state) or not has_detachment(state, owner, "data-psalm-conclave"):
		return {"error": "Benedictions of the Omnissiah require the Data-Psalm Conclave detachment."}
	if benediction not in BENEDICTIONS:
		return {"error": "Unknown Benediction of the Omnissiah: %s" % benediction}
	if str(state.get("phase", "")) != "command":
		return {"error": "Benedictions of the Omnissiah are selected at the start of the first battle round."}
	state.adeptus_mechanicus.benedictions[owner] = benediction
	return {"ok": true, "benediction": benediction}

static func benediction_active(state: Dictionary, owner: int, benediction: String) -> bool:
	return str(state.get("adeptus_mechanicus", {}).get("benedictions", {}).get(owner, "")) == benediction

static func panegyric_applies(state: Dictionary, squad: int) -> bool:
	return benediction_active(state, _squad_owner(state, squad), "panegyric-procession") \
		and _squad_has_keyword(state, squad, "CULT MECHANICUS")

static func citation_in_savagery_applies(state: Dictionary, squad: int) -> bool:
	return benediction_active(state, _squad_owner(state, squad), "citation-in-savagery") \
		and _squad_has_keyword(state, squad, "CULT MECHANICUS") and _charged(state, squad)

static func data_blessed_autosermon_applies(state: Dictionary, squad: int) -> bool:
	return _squad_has_enhancement(state, squad, "data-blessed-autosermon")

# --- Explorator Maniple: Acquisition At Any Cost ------------------------

static func select_acquisition_objective(state: Dictionary, owner: int, objective_id: Variant) -> Dictionary:
	if not enabled(state) or not has_detachment(state, owner, "explorator-maniple"):
		return {"error": "Acquisition At Any Cost requires the Explorator Maniple detachment."}
	state.adeptus_mechanicus.acquisition[owner] = objective_id
	return {"ok": true, "objective": objective_id}

static func acquisition_objective(state: Dictionary, owner: int) -> Variant:
	return state.get("adeptus_mechanicus", {}).get("acquisition", {}).get(owner, null)

static func within_acquisition(state: Dictionary, squad: int, objective_id: Variant = null) -> bool:
	var owner := _squad_owner(state, squad)
	var target: Variant = objective_id if objective_id != null else acquisition_objective(state, owner)
	if target == null:
		return false
	return bool(state.get("squads", {}).get(squad, {}).get("objectives", []).has(target))

# --- Cohort Cybernetica: Cyber-Psalm Programming ------------------------

static func cyber_psalm_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "cohort-cybernetica") \
		and _squad_has_keyword(state, squad, "LEGIO CYBERNETICA")

# --- Haloscreed Battle Clade: Noospheric Transference -------------------

static func select_halo_units(state: Dictionary, owner: int, squads: Array) -> Dictionary:
	if not enabled(state) or not has_detachment(state, owner, "haloscreed-battle-clade"):
		return {"error": "Noospheric Transference requires the Haloscreed Battle Clade detachment."}
	var chosen: Array = []
	for squad_var: Variant in squads:
		var squad := int(squad_var)
		if _squad_owner(state, squad) != owner:
			continue
		chosen.append(squad)
		state.adeptus_mechanicus.halo_units[squad] = int(state.get("turn", 0))
	return {"ok": true, "squads": chosen}

static func select_halo_override(state: Dictionary, owner: int, override: String) -> Dictionary:
	if not enabled(state) or not has_detachment(state, owner, "haloscreed-battle-clade"):
		return {"error": "Noospheric Transference requires the Haloscreed Battle Clade detachment."}
	if override not in HALO_OVERRIDES:
		return {"error": "Unknown Override ability: %s" % override}
	state.adeptus_mechanicus.halo_overrides[owner] = override
	return {"ok": true, "override": override}

static func halo_unit(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not has_detachment(state, _squad_owner(state, squad), "haloscreed-battle-clade"):
		return false
	if _squad_has_enhancement(state, squad, "transoracular-dyad-wafers"):
		return true
	return state.get("adeptus_mechanicus", {}).get("halo_units", {}).has(squad)

static func halo_override(state: Dictionary, squad: int) -> String:
	return str(state.get("adeptus_mechanicus", {}).get("halo_overrides", {}).get(_squad_owner(state, squad), ""))

# --- Eradication Cohort: Murderous Imperative ---------------------------

static func murderous_imperative_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "eradication-cohort") \
		and _squad_has_keyword(state, squad, "SKITARII")

# --- Cohort Acquisitus: Noospheric Recon --------------------------------

static func recon_augury_applies(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not has_detachment(state, _squad_owner(state, squad), "cohort-acquisitus"):
		return false
	return _squad_has_keyword(state, squad, "PTERAXII") or _squad_has_keyword(state, squad, "INFILTRATORS") \
		or _squad_has_keyword(state, squad, "RANGERS") or _squad_has_keyword(state, squad, "SERBERYS RAIDERS") \
		or _squad_has_keyword(state, squad, "SERBERYS SULPHURHOUNDS")

static func analyse_target(state: Dictionary, squad: int, enemy_squad: int) -> Dictionary:
	if not enabled(state) or not recon_augury_applies(state, squad):
		return {"error": "Enhanced Augurs requires a friendly RECON AUGURY unit."}
	state.adeptus_mechanicus.analysed[enemy_squad] = int(state.get("turn", 0))
	return {"ok": true, "detection_range_bonus": 3.0}

static func is_analysed(state: Dictionary, enemy_squad: int) -> bool:
	var record: Variant = state.get("adeptus_mechanicus", {}).get("analysed", {}).get(enemy_squad, null)
	return record != null and int(record) == int(state.get("turn", -1))

# --- Lords of the Forge: War-Form Mantles -------------------------------

static func war_form_mantle_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "lords-of-the-forge") \
		and _squad_has_keyword(state, squad, "TECH-PRIEST")

# --- Luminen Auto-choir: Cyber-Static Canticles -------------------------

static func cyber_static_canticles_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "luminen-auto-choir") \
		and _squad_has_keyword(state, squad, "CORPUSCARII")

static func heal_after_fight(state: Dictionary, squad: int, amount: int = 0) -> int:
	if not enabled(state) or not has_detachment(state, _squad_owner(state, squad), "luminen-auto-choir") \
			or not _squad_has_keyword(state, squad, "FULGURITE"):
		return 0
	var heal := amount if amount > 0 else 2
	for unit: Dictionary in _squad_units(state, squad, true):
		var max_wounds := int(unit.get("max_wounds", 1))
		if int(unit.get("wounds", 0)) < max_wounds:
			unit["wounds"] = mini(max_wounds, int(unit.get("wounds", 0)) + heal)
			return heal
	return 0

# --- Enhancement helpers ------------------------------------------------

static func mantle_of_the_gnosticarch_applies(state: Dictionary, model_id: int) -> bool:
	return enabled(state) and str(state.get("units", {}).get(model_id, {}).get("enhancement_id", "")) == "mantle-of-the-gnosticarch"

static func temporcopia_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "temporcopia")

static func genetor_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "genetor") \
		and within_acquisition(state, squad)

static func logis_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "logis")

static func artisan_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "artisan") \
		and within_acquisition(state, squad)

static func necromechanic_applies(state: Dictionary, model_id: int) -> bool:
	return enabled(state) and str(state.get("units", {}).get(model_id, {}).get("enhancement_id", "")) == "necromechanic"

static func emotionless_clarity_applies(state: Dictionary, model_id: int) -> bool:
	return enabled(state) and str(state.get("units", {}).get(model_id, {}).get("enhancement_id", "")) == "emotionless-clarity"

static func explorator_dispensation_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "explorator-dispensation")

static func stealth_screened_cybercanids_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "stealth-screened-cybercanids")

static func vol_tagheist_reliquary_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "voltagheist-reliquary")

static func electromiasmic_brazier_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "electromiasmic-brazier")

static func _both_imperatives(state: Dictionary, squad: int) -> bool:
	if _squad_has_enhancement(state, squad, "cognitive-reinforcement") or _squad_has_enhancement(state, squad, "omnicogitator"):
		return true
	return false

static func is_faction_player(state: Dictionary, owner: int) -> bool:
	for id_var: Variant in state.get("units", {}):
		var u: Dictionary = state.units[id_var]
		if int(u.get("owner", -1)) == owner and _unit_is_admech(u):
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
	state["adeptus_mechanicus"] = {
		"enabled": true,
		"detachments": det_map,
		"imperatives": {1: "protector", 2: "protector"},
		"benedictions": {},
		"acquisition": {},
		"halo_units": {},
		"halo_overrides": {},
		"analysed": {},
		"used_once": {},
	}
	DatasheetAbilities.ensure_state(state)
	Capabilities.admit(state, "doctrina-imperatives", ID)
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
		if _squad_is_admech(state, sq):
			Capabilities.admit_squad(state, sq, "doctrina-imperatives")
			for capability: String in DATASHEET_CAPABILITIES:
				Capabilities.admit_squad(state, sq, capability)

static func enabled(state: Dictionary) -> bool:
	return state.get("adeptus_mechanicus", {}).get("enabled", false)

static func detachment_for(state: Dictionary, owner: int) -> String:
	return str(state.get("adeptus_mechanicus", {}).get("detachments", {}).get(owner, DETACHMENT_ID))

static func detachments_for(state: Dictionary, owner: int) -> Array[String]:
	if not enabled(state):
		return []
	return DetachmentStateScript.owner_detachments(state, owner, detachment_for(state, owner))

static func has_detachment(state: Dictionary, owner: int, detachment_id: String) -> bool:
	if not enabled(state):
		return false
	return DetachmentStateScript.has_detachment(state, owner, detachment_id, detachment_for(state, owner))

static func select_imperative(state: Dictionary, owner: int, imperative: String) -> Dictionary:
	if not enabled(state) or imperative not in ["protector", "conqueror"]:
		return {"error": "Imperative must be 'protector' or 'conqueror'."}
	state.adeptus_mechanicus.imperatives[owner] = imperative
	return {"ok": true, "imperative": imperative}

static func active_imperative(state: Dictionary, owner: int) -> String:
	return str(state.get("adeptus_mechanicus", {}).get("imperatives", {}).get(owner, ""))

static func _imperative_active(state: Dictionary, squad: int, name: String) -> bool:
	if active_imperative(state, _squad_owner(state, squad)) == name:
		return true
	return DatasheetAbilities.fires_of_mars_active(state, squad)

static func _near_admech_battleline(state: Dictionary, owner: int, squad: int) -> bool:
	var units := _squad_units(state, squad, true)
	for u: Dictionary in units:
		if "BATTLELINE" in _upper_keywords(u.get("keywords", [])):
			return true
	for id_var: Variant in state.get("units", {}):
		var bl: Dictionary = state.units[id_var]
		if int(bl.get("owner", -1)) != owner or int(bl.get("wounds", 0)) <= 0:
			continue
		if _unit_is_admech(bl) and "BATTLELINE" in _upper_keywords(bl.get("keywords", [])):
			for u: Dictionary in units:
				if u.position.distance_to(bl.position) <= 6.0 + float(u.get("base_radius_inches", 0.5)) + float(bl.get("base_radius_inches", 0.5)):
					return true
	return false

static func hit_bonus(state: Dictionary, squad: int, model_id: int, target_squad: int,
		melee: bool) -> int:
	if not enabled(state) or not _squad_is_admech(state, squad):
		return 0
	var modifier := 0
	if not melee and (_imperative_active(state, squad, "protector") or _both_imperatives(state, squad)):
		modifier += 1
	if melee and (_imperative_active(state, squad, "conqueror") or _both_imperatives(state, squad)):
		modifier += 1
	if logis_applies(state, squad):
		modifier += 1
	return modifier + DatasheetAbilities.hit_bonus(state, squad, model_id, target_squad, melee)

static func defender_hit_modifier(state: Dictionary, target_squad: int, melee: bool) -> int:
	if not enabled(state) or not melee or not _squad_is_admech(state, target_squad):
		return 0
	var owner := _squad_owner(state, target_squad)
	if _imperative_active(state, target_squad, "protector") \
			and _near_admech_battleline(state, owner, target_squad):
		return -1
	return 0

static func unit_has_stealth(state: Dictionary, target_squad: int) -> bool:
	if not enabled(state):
		return false
	var owner := _squad_owner(state, target_squad)
	var is_shc := has_detachment(state, owner, "skitarii-hunter-cohort")
	if halo_unit(state, target_squad) and halo_override(state, target_squad) == "muted-servomotors":
		return true
	if electromiasmic_brazier_applies(state, target_squad):
		return true
	for u: Dictionary in _squad_units(state, target_squad, true):
		if str(u.get("enhancement_id", "")) == "malphonic-susurrus":
			return true
		if is_shc:
			var kw := _upper_keywords(u.get("keywords", []))
			var slug := str(u.get("definition_id", "")).get_slice(":", 3)
			if ("SKITARII" in kw and ("INFANTRY" in kw or "MOUNTED" in kw)) or "IRONSTRIDER BALLISTARII" in kw or slug == "ironstrider-ballistarii":
				return true
	return DatasheetAbilities.unit_has_stealth(state, target_squad)

static func apply_weapon_bonuses(state: Dictionary, squad: int, model_id: int, target_squad: int,
		melee: bool, profile: Dictionary) -> void:
	if not enabled(state) or not _squad_is_admech(state, squad):
		return
	var owner := _squad_owner(state, squad)
	var kws: Dictionary = profile.get("keywords", {})
	var both := _both_imperatives(state, squad)
	if not melee and (_imperative_active(state, squad, "protector") or both):
		kws["heavy"] = true
	elif not melee and (_imperative_active(state, squad, "conqueror") or both):
		kws["assault"] = true
	if (_imperative_active(state, squad, "conqueror") or both) \
			and _near_admech_battleline(state, owner, squad):
		profile["ap"] = int(profile.get("ap", 0)) - 1
	var u: Dictionary = state.get("units", {}).get(model_id, {})
	if not melee and str(u.get("enhancement_id", "")) == "autoclavic-denunciation":
		kws["anti-infantry"] = 2
		kws["anti-monster"] = 4
	if not melee and str(u.get("enhancement_id", "")) == "arch-negator":
		kws["anti-vehicle"] = 4
	if not melee and panegyric_applies(state, squad) and _within_half_range(state, squad, target_squad, profile):
		profile["ap"] = int(profile.get("ap", 0)) - 1
	if melee and citation_in_savagery_applies(state, squad):
		profile["strength"] = int(profile.get("strength", 0)) + 1
	if not melee and cyber_static_canticles_applies(state, squad):
		kws["lethal-hits"] = true
	if _squad_has_enhancement(state, squad, "sanctified-ordnance"):
		profile["range_inches"] = float(profile.get("range_inches", 0.0)) + 6.0
	if _squad_has_enhancement(state, squad, "belicosa-class-capacitor-vanes"):
		profile["range_inches"] = float(profile.get("range_inches", 0.0)) + 6.0
		profile["strength"] = int(profile.get("strength", 0)) + 1
	if melee and _squad_has_enhancement(state, squad, "inloaded-lethality") and profile.get("damage") is int:
		profile["damage"] = int(profile.get("damage", 1)) + 1
	if melee and _squad_has_enhancement(state, squad, "omnissiahs-fury"):
		profile["ap"] = int(profile.get("ap", 0)) - 1
		if profile.get("damage") is int:
			profile["damage"] = int(profile.get("damage", 1)) + 1
	profile["keywords"] = kws
	DatasheetAbilities.apply_weapon_bonuses(state, squad, model_id, target_squad, melee, profile)

static func _within_half_range(state: Dictionary, squad: int, target_squad: int, profile: Dictionary) -> bool:
	var range_value := float(profile.get("range_inches", 0.0))
	if range_value <= 0.0:
		return false
	var origin: Variant = null
	for unit: Dictionary in _squad_units(state, squad, true):
		origin = unit.get("position", null)
		if origin != null:
			break
	if origin == null:
		return false
	for unit: Dictionary in _squad_units(state, target_squad, true):
		var pos: Variant = unit.get("position", null)
		if pos != null and (origin as Vector2).distance_to(pos) <= range_value / 2.0:
			return true
	return false

# ---------------------------------------------------------------------------
# Datasheet ability hooks (delegated to adeptus_mechanicus_unit_abilities.gd)
# ---------------------------------------------------------------------------

static func start_battle_round(state: Dictionary) -> void:
	if not enabled(state):
		return
	DatasheetAbilities.start_battle_round(state)

static func end_turn(state: Dictionary) -> void:
	if not enabled(state):
		return
	DatasheetAbilities.end_turn(state)

static func hit_reroll(state: Dictionary, squad: int, model_id: int, target_squad: int,
		melee: bool, weapon_keywords: Dictionary = {}) -> String:
	if not enabled(state):
		return "none"
	var result: String = DatasheetAbilities.hit_reroll(state, squad, model_id, target_squad, melee,
		weapon_keywords)
	if result == "none" and murderous_imperative_applies(state, squad) \
			and _imperative_active(state, squad, "protector"):
		result = "ones"
	return result

static func wound_reroll(state: Dictionary, squad: int, model_id: int, target_squad: int,
		melee: bool) -> String:
	if not enabled(state):
		return "none"
	var result: String = DatasheetAbilities.wound_reroll(state, squad, model_id, target_squad, melee)
	if result == "none" and murderous_imperative_applies(state, squad) \
			and _imperative_active(state, squad, "conqueror"):
		result = "ones"
	return result

static func defender_wound_modifier(state: Dictionary, target_squad: int, strength: int,
		toughness: int, melee: bool) -> int:
	if not enabled(state):
		return 0
	return DatasheetAbilities.defender_wound_modifier(state, target_squad, strength, toughness,
		melee)

static func oc_bonus(state: Dictionary, model_id: int) -> int:
	if not enabled(state):
		return 0
	var bonus := DatasheetAbilities.oc_bonus(state, model_id)
	var unit: Dictionary = state.get("units", {}).get(model_id, {})
	var squad := int(unit.get("squad", -1))
	if cyber_psalm_applies(state, squad) and not _battle_shocked(state, squad):
		if EffectDescriptorEngine.is_authoritative("cyberpsalm-oc"):
			bonus += EffectDescriptorEngine.passive_total_for_state("oc_bonus", state, squad, model_id)
		else:
			bonus += 1
	return bonus

static func invulnerable_save_override(state: Dictionary, unit: Dictionary, melee: bool) -> int:
	if not enabled(state):
		return 0
	var best := DatasheetAbilities.invulnerable_save_override(state, unit, melee)
	var squad := int(unit.get("squad", -1))
	if genetor_applies(state, squad):
		best = 4 if best == 0 else mini(best, 4)
	if war_form_mantle_applies(state, squad):
		best = 4 if best == 0 else mini(best, 4)
	return best

static func feels_no_pain_for_unit(state: Dictionary, unit: Dictionary) -> Array:
	var result: Array = []
	if enabled(state) and war_form_mantle_applies(state, int(unit.get("squad", -1))):
		result.append({"target": 5, "against": "any"})
	if enabled(state):
		for entry: Variant in DatasheetAbilities.feels_no_pain_for_unit(state, unit):
			if entry not in result:
				result.append(entry)
	return result

static func leadership_override(state: Dictionary, squad: int, base_ld: int) -> int:
	if not enabled(state):
		return base_ld
	var result: int = DatasheetAbilities.leadership_override(state, squad, base_ld)
	if _squad_has_enhancement(state, squad, "mechanicus-locum"):
		result = mini(result, 6)
	return result

static func melee_attack_bonus(state: Dictionary, model_id: int, weapon: Variant) -> int:
	if not enabled(state):
		return 0
	var bonus := 0
	var unit: Dictionary = state.get("units", {}).get(model_id, {})
	var squad := int(unit.get("squad", -1))
	if citation_in_savagery_applies(state, squad):
		bonus += 1
	if _squad_has_enhancement(state, squad, "inloaded-lethality"):
		bonus += 3
	if _squad_has_enhancement(state, squad, "omnissiahs-fury"):
		bonus += 2
	return bonus + DatasheetAbilities.melee_attack_bonus(state, model_id, weapon)

static func ignores_cover(state: Dictionary, squad: int, target_squad: int, melee: bool) -> bool:
	if not enabled(state):
		return false
	return DatasheetAbilities.ignores_cover(state, squad, target_squad, melee)

static func advance_bonus(state: Dictionary, squad: int) -> int:
	if not enabled(state):
		return 0
	return DatasheetAbilities.advance_bonus(state, squad)

static func charge_modifier(state: Dictionary, squad: int) -> int:
	if not enabled(state):
		return 0
	return DatasheetAbilities.charge_modifier(state, squad)

static func move_penalty(state: Dictionary, squad: int) -> float:
	if not enabled(state):
		return 0.0
	return DatasheetAbilities.move_penalty(state, squad)

static func move_bonus(state: Dictionary, squad: int) -> float:
	if not enabled(state):
		return 0.0
	var bonus := 0.0
	if cyber_psalm_applies(state, squad):
		if EffectDescriptorEngine.is_authoritative("cyberpsalm-move"):
			bonus += float(EffectDescriptorEngine.passive_total_for_state("move_bonus", state, squad, -1))
		else:
			bonus += 2.0
	if halo_unit(state, squad) and halo_override(state, squad) == "electromotive-energisation":
		bonus += 2.0
	return bonus

static func charge_after_advance(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	if halo_unit(state, squad) and halo_override(state, squad) == "predation-protocols":
		return true
	return DatasheetAbilities.charge_after_advance(state, squad)

static func charge_after_fallback(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	return DatasheetAbilities.charge_after_fallback(state, squad)

static func shoot_after_fallback(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	return DatasheetAbilities.shoot_after_fallback(state, squad)

static func shoot_after_advance(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	return DatasheetAbilities.shoot_after_advance(state, squad)

static func allows_first_turn_ingress(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	return DatasheetAbilities.allows_first_turn_ingress(state, squad)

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
	if not state.get("adeptus_mechanicus", null) is Dictionary:
		state["adeptus_mechanicus"] = {}
	var bucket: Dictionary = state["adeptus_mechanicus"]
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
	var discount := 0
	return maxi(0, base_cost)


static func activate_stratagem(state: Dictionary, player: int, squad: int, stratagem_id: String, target_squad: int = -1, roller: Callable = Callable()) -> Dictionary:
	var err := _stratagem_error(state, player, squad, stratagem_id)
	if not err.is_empty():
		return {"error": err}
	var cost := _stratagem_cost(state, player, squad, stratagem_id)
	var cp_table: Dictionary = state.get("cp", {})
	cp_table[player] = int(cp_table.get(player, cp_table.get(str(player), 0))) - cost
	state.cp = cp_table
	pass  # no CP-discount consumer in this module
	var bucket := _stratagem_bucket(state)
	var existing: Dictionary = bucket.active_stratagems.get(squad, {})
	if not existing is Dictionary:
		existing = {}
	existing[stratagem_id] = {"turn": int(state.get("turn", 1)), "phase_key": "%d:%s" % [int(state.get("turn", 1)), str(state.get("phase", ""))]}
	bucket.active_stratagems[squad] = existing
	state["adeptus_mechanicus"] = bucket
	return {"error": "", "cost_paid": cost, "stratagem": stratagem_id, "squad": squad}

# --- Stratagem combat-effect table (Milestone C follow-up) ---
# Generated from verified Wahapedia 11e card texts (live pages, Oct 2026 books;
# see docs/verification/three-points-roadmap.md). Consumed by StratagemEffects.
const STRATAGEM_EFFECTS := {
	"aggressive-impulse": {"duration": "turn"},
	"analytic-reprisals": {"duration": "battle"},
	"auto-divinatory-targeting": {"keywords": ["ignores-cover"], "ranged_only": true, "duration": "turn", "set_ballistic_skill": 3},
	"auto-oracular-retrieval": {"wound_modifier": 1},
	"benevolence-of-the-omnissiah": {"fnp": 6, "fnp_mortal_only": true, "duration": "turn"},
	"bionic-endurance": {"fnp": 5},
	"chant-of-the-remorseless-fist": {"wound_modifier": 1},
	"clandestine-reposition": {"fnp": 5, "duration": "battle"},
	"eradication-protocols": {"hit_reroll": "ones", "wound_reroll": "ones"},
	"incantation-of-the-iron-soul": {"fnp": 4, "fnp_mortal_only": true},
	"infoslave-skull": {"duration": "turn"},
	"isolate-and-destroy": {"wound_modifier": 1},
	"lethal-dosage": {"keywords": ["lethal-hits"], "ranged_only": true},
	"luminescent-blessing": {"duration": "turn"},
	"machine-spirit-resurgent": {"hit_reroll": "all", "wound_reroll": "all", "duration": "turn"},
	"machine-superiority": {"duration": "turn"},
	"motive-imperative": {"duration": "turn"},
	"neural-overload": {"duration": "turn"},
	"programmed-withdrawal": {"duration": "battle"},
	"repolarised-augurs": {"duration": "turn"},
	"targeting-override": {"crit_threshold": 5},
	"transcendent-cogitation": {"duration": "turn"},
	"tribute-of-emphatic-veneration": {"duration": "turn"},
	"unrelenting-aggression": {"duration": "turn"},
	"unshackled-wrath": {"keywords": ["sustained-hits:1", "lethal-hits", "sustained-hits:1"], "ranged_only": true},
}


# --- Unified dispatcher interactive hooks (Milestone B completion) ---

static func interactive_actions(state: Dictionary, player: int) -> Array:
	var out: Array = []
	if not enabled(state) or str(state.get("phase", "")) != "command":
		return out
	var current := active_imperative(state, player)
	for imperative: String in ["protector", "conqueror"]:
		if current == imperative:
			continue
		out.append({"action_id": "doctrina-imperative", "label": "Doctrina Imperative: %s" % imperative.capitalize(), "cp_cost": 0, "capability_id": "doctrina-imperatives", "option": imperative, "summary": "Select the active Doctrina Imperative for this battle round."})
	return out


static func execute_interactive_action(state: Dictionary, player: int, action_id: String, squad: int = -1, target_squad: int = -1, params: Dictionary = {}, roller: Callable = Callable()) -> Dictionary:
	if action_id == "doctrina-imperative":
		return select_imperative(state, player, str(params.get("option", "protector")))
	return {"error": "Unknown Adeptus Mechanicus interactive action: " + action_id}

const STRATAGEM_FLAGS := {
	"aggressor-imperative": {"move_bonus": 6},
	"analytic-reprisals": {"charge_after_advance": true, "move_bonus": 2, "duration": "turn"},
	"expedited-purge-protocol": {"charge_after_advance": true},
	"extinction-order": {"battleshock_enemy": true, "battleshock_range": 12},
	"machine-superiority": {"shoot_after_fallback": true, "duration": "turn"},
	"motive-imperative": {"move_bonus": 3, "duration": "turn"},
	"reactive-safeguard": {"move_bonus": 2},
	"tribute-of-emphatic-veneration": {"battleshock_enemy": true, "battleshock_range": 12, "duration": "turn"},
	"unrelenting-aggression": {"shoot_after_fallback": true, "charge_after_fallback": true, "duration": "turn"},
}

const STRATAGEM_IMMEDIATES := {
	"analytical-divination": {"move_allowance": "D6", "move_direction": "toward_enemy"},
	"litany-of-the-electromancer": {"mortal_aura_range": 6, "mortal_aura_save": 5, "mortal_aura_dice": "D3"},
	"momentum-feedback": {"move_allowance": "D6", "move_direction": "toward_enemy"},
	"programmed-withdrawal": {"redeploy_reserves": true},
}
