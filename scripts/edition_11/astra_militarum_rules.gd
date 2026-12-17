extends RefCounted
## Astra Militarum (000000016) faction rules: Voice of Command (000008378),
## Combined Arms (000000760: Born Soldiers 000008379), Enhancements, Stratagems.

const Capabilities = preload("res://scripts/edition_11/capabilities.gd")
const EffectDescriptorEngine = preload("res://scripts/edition_11/effect_descriptor_engine.gd")
const DatasheetAbilities = preload("res://scripts/edition_11/astra_militarum_unit_abilities.gd")
const DetachmentStateScript = preload("res://scripts/edition_11/detachment_state.gd")

const ID := "astra-militarum-11e-combined-arms-v1"
const DETACHMENT_ID := "combined-arms"
const DEFINITION_PREFIX := "40kdc:11e:astra-militarum:"
const FACTION_NAME := "Astra Militarum"

const VOICE_OF_COMMAND_ABILITY_ID := "000008378"

const DETACHMENTS := {
	"combined-arms": {"id": "combined-arms", "source_id": "000000760", "name": "Combined Arms", "dp": 2, "force_dispositions": ["take-and-hold"], "ability_id": "000008379", "ability_name": "Born Soldiers", "supported": true},
	"bridgehead-strike": {"id": "bridgehead-strike", "source_id": "000000996", "name": "Bridgehead Strike", "dp": 1, "force_dispositions": ["priority-assets"], "ability_id": "000009800", "ability_name": "Fire From the Sky", "supported": true},
	"siege-regiment": {"id": "siege-regiment", "source_id": "000001010", "name": "Siege Regiment", "dp": 2, "force_dispositions": ["disruption"], "ability_id": "000009856", "ability_name": "Artillery Support", "supported": true},
	"mechanised-assault": {"id": "mechanised-assault", "source_id": "000001011", "name": "Mechanised Assault", "dp": 2, "force_dispositions": ["reconnaissance"], "ability_id": "000009860", "ability_name": "Armoured Fist", "supported": true},
	"hammer-of-the-emperor": {"id": "hammer-of-the-emperor", "source_id": "000001012", "name": "Hammer of the Emperor", "dp": 2, "force_dispositions": ["purge-the-foe"], "ability_id": "000009864", "ability_name": "Iron Tread", "supported": true},
	"recon-element": {"id": "recon-element", "source_id": "000001013", "name": "Recon Element", "dp": 2, "force_dispositions": ["reconnaissance"], "ability_id": "000009868", "ability_name": "masters of Camouflage", "supported": true},
	"grizzled-company": {"id": "grizzled-company", "source_id": "000001121", "name": "Grizzled Company", "dp": 2, "force_dispositions": ["purge-the-foe", "priority-assets"], "ability_id": "000010636", "ability_name": "Battle-hardened Orders", "supported": true},
	"steel-hammer": {"id": "steel-hammer", "source_id": "000001149", "name": "Steel Hammer", "dp": 1, "force_dispositions": ["purge-the-foe"], "ability_id": "000010786", "ability_name": "Armoured Might", "supported": true},
	"armoured-infantry": {"id": "armoured-infantry", "source_id": "000001150", "name": "Armoured Infantry", "dp": 2, "force_dispositions": ["take-and-hold"], "ability_id": "000010790", "ability_name": "Enginseer Support", "supported": true},
	"abhuman-auxiliaries": {"id": "abhuman-auxiliaries", "source_id": "000001161", "name": "Abhuman Auxiliaries", "dp": 1, "force_dispositions": ["take-and-hold"], "ability_id": "000010911", "ability_name": "Ogryn Bulwark", "supported": true},
	"designation-force": {"id": "designation-force", "source_id": "000001163", "name": "Designation Force", "dp": 1, "force_dispositions": ["reconnaissance"], "ability_id": "000010915", "ability_name": "Target Spotters", "supported": true},
}

const ENHANCEMENTS := {
	"death-mask-of-ollanius": {"id": "000008380002", "name": "Death Mask of Ollanius", "cost": 10, "detachment": DETACHMENT_ID},
	"drill-commander": {"id": "000008380003", "name": "Drill Commander", "cost": 20, "detachment": DETACHMENT_ID},
	"grand-strategist": {"id": "000008380004", "name": "Grand Strategist", "cost": 15, "detachment": DETACHMENT_ID},
	"reactive-command": {"id": "000008380005", "name": "Reactive Command", "cost": 15, "detachment": DETACHMENT_ID},
	"bold-leadership": {"id": "000009861002", "name": "Bold Leadership", "cost": 25, "detachment": "mechanised-assault", "requires_infantry_officer": true},
	"sacred-unguents": {"id": "000009861003", "name": "Sacred Unguents", "cost": 10, "detachment": "mechanised-assault", "requires_enginseer": true},
	"smoke-grenades": {"id": "000009861004", "name": "Smoke Grenades", "cost": 10, "detachment": "mechanised-assault", "requires_infantry_officer": true},
	"vanguard-honours": {"id": "000009861005", "name": "Vanguard Honours", "cost": 15, "detachment": "mechanised-assault", "requires_infantry_officer": true},
	"bombast-class-vox-array": {"id": "000009801002", "name": "Bombast-class Vox-array", "cost": 15, "detachment": "bridgehead-strike", "target": "tempestus-officer"},
	"priority-drop-beacon": {"id": "000009801003", "name": "Priority Drop Beacon", "cost": 25, "detachment": "bridgehead-strike", "target": "tempestus-officer"},
	"eager-advance": {"id": "000009857002", "name": "Eager Advance", "cost": 20, "detachment": "siege-regiment", "target": "infantry-officer"},
	"flash-grenades": {"id": "000009857003", "name": "Flash Grenades", "cost": 20, "detachment": "siege-regiment", "target": "infantry-officer"},
	"legacy-sidearm": {"id": "000009857004", "name": "Legacy Sidearm", "cost": 10, "detachment": "siege-regiment", "target": "infantry-officer"},
	"stalwarts-honours": {"id": "000009857005", "name": "Stalwart's Honours", "cost": 15, "detachment": "siege-regiment", "target": "officer"},
	"calm-under-fire": {"id": "000009865002", "name": "Calm Under Fire", "cost": 15, "detachment": "hammer-of-the-emperor", "target": "vehicle-officer"},
	"indomitable-steed": {"id": "000009865003", "name": "Indomitable Steed", "cost": 15, "detachment": "hammer-of-the-emperor", "target": "vehicle-officer"},
	"regimental-banner": {"id": "000009865004", "name": "Regimental Banner", "cost": 20, "detachment": "hammer-of-the-emperor", "target": "vehicle-officer"},
	"veteran-crew": {"id": "000009865005", "name": "Veteran Crew", "cost": 20, "detachment": "hammer-of-the-emperor", "target": "vehicle-officer"},
	"guerrilla-honours": {"id": "000009869002", "name": "Guerrilla Honours", "cost": 25, "detachment": "recon-element", "target": "infantry-officer"},
	"scare-gas-grenades": {"id": "000009869003", "name": "Scare Gas Grenades", "cost": 5, "detachment": "recon-element", "target": "am-infantry"},
	"survival-gear": {"id": "000009869004", "name": "Survival Gear", "cost": 5, "detachment": "recon-element", "target": "am-infantry"},
	"tripwires": {"id": "000009869005", "name": "Tripwires", "cost": 20, "detachment": "recon-element", "target": "am-infantry"},
	"abhuman-detail": {"id": "000010637002", "name": "Abhuman Detail", "cost": 20, "detachment": "grizzled-company", "target": "commissar"},
	"aquilan-eye": {"id": "000010637003", "name": "Aquilan Eye", "cost": 20, "detachment": "grizzled-company", "target": "am-officer"},
	"spec-ops-veteran": {"id": "000010637004", "name": "Spec Ops Veteran", "cost": 15, "detachment": "grizzled-company", "target": "infantry-officer"},
	"laud-hailer": {"id": "000010637005", "name": "Laud Hailer", "cost": 10, "detachment": "grizzled-company", "target": "am-officer"},
	"battalion-commander": {"id": "000010787002", "name": "Battalion Commander", "cost": 30, "detachment": "steel-hammer", "target": "titanic-character"},
	"titan-killer": {"id": "000010787003", "name": "Titan Killer", "cost": 20, "detachment": "steel-hammer", "target": "titanic-character"},
	"engine-speaker": {"id": "000010787004", "name": "Engine Speaker", "cost": 15, "detachment": "steel-hammer", "target": "enginseer"},
	"assault-hatches": {"id": "000010787005", "name": "Assault Hatches", "cost": 25, "detachment": "steel-hammer", "target": "titanic-character-transport"},
	"exemplary-officer": {"id": "000010791002", "name": "Exemplary Officer", "cost": 20, "detachment": "armoured-infantry", "target": "infantry-officer"},
	"master-manoeuvrist": {"id": "000010791003", "name": "Master Manoeuvrist", "cost": 15, "detachment": "armoured-infantry", "target": "infantry-officer"},
	"omnissian-unguents": {"id": "000010791004", "name": "Omnissian Unguents (Aura)", "cost": 35, "detachment": "armoured-infantry", "target": "enginseer"},
	"grand-strategist-armoured": {"id": "000010791005", "name": "Grand Strategist", "cost": 25, "detachment": "armoured-infantry", "target": "officer"},
	"sharp-eyes": {"id": "000010912002", "name": "Sharp Eyes", "cost": 10, "detachment": "abhuman-auxiliaries", "target": "ratlings"},
	"exemplar-of-duty": {"id": "000010912003", "name": "Exemplar of Duty", "cost": 10, "detachment": "abhuman-auxiliaries", "target": "commissar"},
	"long-range-scout": {"id": "000010916002", "name": "Long-Range Scout", "cost": 10, "detachment": "designation-force", "target": "scout-sentinel"},
	"recon-star": {"id": "000010916003", "name": "Recon Star", "cost": 10, "detachment": "designation-force", "target": "infantry-platoon"},
}

const ENHANCEMENT_ELIGIBLE_SLUGS: Array[String] = []

## Datasheet unit abilities implemented by astra_militarum_unit_abilities.gd.
const DATASHEET_CAPABILITIES: Array[String] = [
	"vox-net", "death-befitting-an-officer", "covering-fire", "daring-recon",
	"mobile-hunter-killers", "mobile-command-vehicle", "rapid-deployment", "flush-them-out",
	"earthshaker-rounds", "flak-battery", "suppression-bombardment", "furious-barrage",
	"deathstrike-missile", "plasma-warhead", "armoured-spearhead", "line-breaker",
	"rolling-fortress", "tremor-quake", "armour-obliteration", "close-range-titan-killer",
	"close-quarters-warfare", "titan-killer", "mount-up", "concussive-wave",
	"summary-execution", "political-overwatch", "tempestor-prime", "medi-pack",
	"regimental-standard", "command-rod", "master-vox", "transport-support",
	"point-blank-barrage", "wall-of-muscle", "brute-shield", "slabshield",
	"shoot-sharp-and-scarper", "ratling-battlemutt", "demolition-gear", "ogryn-bodyguard",
	"thunderous-head-butt", "loyal-protector", "airborne-insertion", "malign-wardings",
	"psychic-barrier", "war-hymns", "holy-piety", "enginseer",
	"omnissiahs-blessing", "vengeance-for-the-omnissiah", "one-man-army",
	"like-fighting-a-shadow", "loner", "tanith-camo-cloaks", "covert-stealth-team",
	"the-lord-solar", "the-collegiate-astrolex", "supreme-commander", "lord-castellan",
	"tactical-genius", "senior-officer", "get-back-in-the-fight", "cadia-stands",
	"shock-troops", "vox-caster", "jungle-fighters", "warrior-elite", "melta-mine",
	"horsemasters", "ablative-plating", "emplacement-platform", "reinforced-cover",
	"defence-line", "fortification", "deployment", "urban-warfare",
	"gung-ho-executioners", "withering-hail", "mow-down-the-enemy", "tank-killer",
	"storm-troopers", "precision-drop", "servo-sentry", "grim-determination",
	"alchemyk-counteragents", "servo-scribes", "tough-to-kill", "leading-the-charge",
	"gung-ho-command", "called-shots", "grenadiers", "remote-mine",
	"bring-it-down", "final-duty", "remorseless-barrage", "rearm-reload-fire",
	"screening-line", "will-of-iron", "hero-of-hades-hive", "counterstrategist",
	"decisive-command", "inspiring-hero", "mechanised-spearhead", "brutal-disciplinarian",
	"aquiline-prow", "icon-of-discipline", "convoy-escort-vehicle", "rapid-strike-vehicle",
	"independent-operatives", "vox-relay-beacon",
]

const STRATAGEMS := {
	"coordinated-action": {"id": "000008381002", "name": "Coordinated Action", "cost": 1, "turn": "either", "phase": ["any"], "detachment": DETACHMENT_ID},
	"reinforcements": {"id": "000008381003", "name": "Reinforcements!", "cost": 2, "turn": "either", "phase": ["any"], "detachment": DETACHMENT_ID},
	"flexible-command": {"id": "000008381004", "name": "Flexible Command", "cost": 2, "turn": "own", "phase": ["command"], "detachment": DETACHMENT_ID},
	"fields-of-fire": {"id": "000008381005", "name": "Fields of Fire", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": DETACHMENT_ID},
	"inspired-command": {"id": "000008381006", "name": "Inspired Command", "cost": 1, "turn": "opponent", "phase": ["command"], "detachment": DETACHMENT_ID},
	"stalwart-protector": {"id": "000008381007", "name": "Stalwart Protector", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": DETACHMENT_ID},
	"vox-relay": {"id": "000009862002", "name": "Vox-relay", "cost": 1, "turn": "own", "phase": ["command"], "detachment": "mechanised-assault"},
	"rapid-dispersal": {"id": "000009862003", "name": "Rapid Dispersal", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "mechanised-assault"},
	"clear-and-secure": {"id": "000009862004", "name": "Clear and Secure", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "mechanised-assault"},
	"swift-interception": {"id": "000009862005", "name": "Swift Interception", "cost": 1, "turn": "opponent", "phase": ["movement"], "detachment": "mechanised-assault"},
	"hasty-extraction": {"id": "000009862006", "name": "Hasty Extraction", "cost": 1, "turn": "opponent", "phase": ["charge"], "detachment": "mechanised-assault"},
	"move-out": {"id": "000009862007", "name": "Move Out", "cost": 1, "turn": "opponent", "phase": ["any"], "detachment": "mechanised-assault"},
	"servo-designators": {"id": "000009802004", "name": "Servo-designators", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "bridgehead-strike"},
	"firing-hot": {"id": "000009802003", "name": "Firing Hot", "cost": 2, "turn": "own", "phase": ["shooting"], "detachment": "bridgehead-strike"},
	"on-my-position": {"id": "000009802002", "name": "On My Position", "cost": 1, "turn": "opponent", "phase": ["charge"], "detachment": "bridgehead-strike"},
	"trench-fighters": {"id": "000009858002", "name": "Trench Fighters", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "siege-regiment"},
	"callous-sacrifice": {"id": "000009858005", "name": "Callous Sacrifice", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "siege-regiment"},
	"over-the-top": {"id": "000009858003", "name": "Over the Top", "cost": 2, "turn": "own", "phase": ["command"], "detachment": "siege-regiment"},
	"furious-fusillade": {"id": "000009858006", "name": "Furious Fusillade", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "siege-regiment"},
	"flare-burst": {"id": "000009858004", "name": "Flare Burst", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "siege-regiment"},
	"minefield": {"id": "000009858007", "name": "Minefield", "cost": 1, "turn": "opponent", "phase": ["charge"], "detachment": "siege-regiment"},
	"blazing-advance": {"id": "000009866003", "name": "Blazing Advance", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "hammer-of-the-emperor"},
	"furious-cannonade": {"id": "000009866006", "name": "Furious Cannonade", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "hammer-of-the-emperor"},
	"final-hour": {"id": "000009866002", "name": "Final Hour", "cost": 1, "turn": "own", "phase": ["command"], "detachment": "hammer-of-the-emperor"},
	"tactical-withdrawal": {"id": "000009866004", "name": "Tactical Withdrawal", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "hammer-of-the-emperor"},
	"crash-through": {"id": "000009866005", "name": "Crash Through", "cost": 1, "turn": "own", "phase": ["movement", "charge"], "detachment": "hammer-of-the-emperor"},
	"ablative-plating": {"id": "000009866007", "name": "Ablative Plating", "cost": 2, "turn": "opponent", "phase": ["shooting"], "detachment": "hammer-of-the-emperor"},
	"scouting-outriders": {"id": "000009870007", "name": "Scouting Outriders", "cost": 1, "turn": "opponent", "phase": ["any"], "detachment": "recon-element"},
	"crack-shots": {"id": "000009870002", "name": "Crack Shots", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "recon-element"},
	"draw-them-out": {"id": "000009870003", "name": "Draw Them Out", "cost": 1, "turn": "opponent", "phase": ["movement"], "detachment": "recon-element"},
	"courageous-diversion": {"id": "000009870005", "name": "Courageous Diversion", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": "recon-element"},
	"scramble-field": {"id": "000009870004", "name": "Scramble Field", "cost": 1, "turn": "opponent", "phase": ["movement"], "detachment": "recon-element"},
	"tanglefoot-grenades": {"id": "000009870006", "name": "Tanglefoot Grenades", "cost": 1, "turn": "opponent", "phase": ["charge"], "detachment": "recon-element"},
	"additional-armour": {"id": "000010638007", "name": "Additional Armour", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": "grizzled-company"},
	"veteran-sharpshooters": {"id": "000010638004", "name": "Veteran Sharpshooters", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "grizzled-company"},
	"no-retreat": {"id": "000010638003", "name": "No Retreat!", "cost": 1, "turn": "own", "phase": ["command"], "detachment": "grizzled-company"},
	"snap-to-it": {"id": "000010638002", "name": "Snap to It", "cost": 1, "turn": "either", "phase": ["any"], "detachment": "grizzled-company"},
	"purging-fire": {"id": "000010638005", "name": "Purging Fire", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "grizzled-company"},
	"mordian-minute": {"id": "000010638006", "name": "Mordian Minute", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "grizzled-company"},
	"accuracy-under-pressure": {"id": "000010788007", "name": "Accuracy Under Pressure", "cost": 2, "turn": "own", "phase": ["shooting"], "detachment": "steel-hammer"},
	"engine-of-wrath": {"id": "000010788002", "name": "Engine of Wrath", "cost": 1, "turn": "either", "phase": ["fight"], "detachment": "steel-hammer"},
	"adamantine-behemoth": {"id": "000010788004", "name": "Adamantine Behemoth", "cost": 1, "turn": "own", "phase": ["movement", "charge"], "detachment": "steel-hammer"},
	"imposing-arrival": {"id": "000010788003", "name": "Imposing Arrival", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "steel-hammer"},
	"withering-firepower": {"id": "000010788006", "name": "Withering Firepower", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "steel-hammer"},
	"shattering-salvo": {"id": "000010788005", "name": "Shattering Salvo", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "steel-hammer"},
	"order-the-advance": {"id": "000010792002", "name": "Order the Advance", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "armoured-infantry"},
	"opening-salvo": {"id": "000010792007", "name": "Opening Salvo", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "armoured-infantry"},
	"combined-fire": {"id": "000010792006", "name": "Combined Fire", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "armoured-infantry"},
	"supporting-ordnance": {"id": "000010792005", "name": "Supporting Ordnance", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "armoured-infantry"},
	"mobile-firebase": {"id": "000010792003", "name": "Mobile Firebase", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "armoured-infantry"},
	"burst-of-speed": {"id": "000010792004", "name": "Burst of Speed", "cost": 1, "turn": "own", "phase": ["movement"], "detachment": "armoured-infantry"},
	"stirred-to-action": {"id": "000010913004", "name": "Stirred to Action", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": "abhuman-auxiliaries"},
	"low-profile": {"id": "000010913003", "name": "Low Profile", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "abhuman-auxiliaries"},
	"thick-skulled-obduracy": {"id": "000010913002", "name": "Thick-skulled Obduracy", "cost": 1, "turn": "either", "phase": ["shooting", "fight"], "detachment": "abhuman-auxiliaries"},
	"triggered-alerts": {"id": "000010917003", "name": "Triggered Alerts", "cost": 1, "turn": "opponent", "phase": ["movement"], "detachment": "designation-force"},
	"close-range-detection": {"id": "000010917002", "name": "Close-range Detection", "cost": 1, "turn": "own", "phase": ["shooting"], "detachment": "designation-force"},
	"sump-smog-screen": {"id": "000010917004", "name": "Sump-smog Screen", "cost": 1, "turn": "opponent", "phase": ["shooting"], "detachment": "designation-force"},
}

const VALID_ORDERS := [
	"move-move-move", "fix-bayonets", "take-aim",
	"first-rank-fire-second-rank-fire", "take-cover", "duty-and-honour",
]

const SUPPORTED_DETACHMENT_CAPABILITIES: Array[String] = [
	"combined-arms", "bridgehead-strike", "siege-regiment", "mechanised-assault",
	"hammer-of-the-emperor", "recon-element", "grizzled-company", "steel-hammer",
	"armoured-infantry", "abhuman-auxiliaries", "designation-force",
]

const ARTILLERY_SUPPORTS: Array[String] = [
	"creeping-barrage", "incendiary-bombardment", "smoke-shells",
]

static func _upper_keywords(keywords: Array) -> Array[String]:
	var out: Array[String] = []
	for kw: Variant in keywords:
		out.append(str(kw).strip_edges().to_upper())
	return out

static func enhancement_allowed_for_unit(enhancement_id: String, identity: String, keywords: Array) -> bool:
	if not ENHANCEMENTS.has(enhancement_id): return false
	var upper_kw := _upper_keywords(keywords)
	if "ASTRA MILITARUM" not in upper_kw or "EPIC HERO" in upper_kw:
		return false
	var rec: Dictionary = ENHANCEMENTS[enhancement_id]
	var slug := identity.get_slice(":", 3) if identity.count(":") >= 3 else identity
	var target := str(rec.get("target", ""))
	if target == "" and "CHARACTER" not in upper_kw:
		return false
	match target:
		"tempestus-officer":
			return "MILITARUM TEMPESTUS" in upper_kw and "OFFICER" in upper_kw
		"infantry-officer":
			return "INFANTRY" in upper_kw and "OFFICER" in upper_kw
		"officer":
			return "OFFICER" in upper_kw
		"vehicle-officer":
			return "VEHICLE" in upper_kw and "OFFICER" in upper_kw
		"am-infantry":
			return "INFANTRY" in upper_kw
		"commissar":
			return "COMMISSAR" in upper_kw or "commissar" in slug
		"am-officer":
			return "OFFICER" in upper_kw
		"titanic-character":
			return "TITANIC" in upper_kw and "CHARACTER" in upper_kw
		"enginseer":
			return "enginseer" in slug or "TECH-PRIEST ENGINSEER" in upper_kw
		"titanic-character-transport":
			return "TITANIC" in upper_kw and "CHARACTER" in upper_kw and "TRANSPORT" in upper_kw
		"ratlings":
			return "RATLINGS" in upper_kw or slug == "ratlings"
		"scout-sentinel":
			return "SCOUT SENTINELS" in upper_kw or slug == "scout-sentinels"
		"infantry-platoon":
			return "INFANTRY" in upper_kw and "PLATOON" in upper_kw
	if enhancement_id in ["drill-commander", "grand-strategist", "reactive-command"] and "OFFICER" not in upper_kw:
		return false
	if bool(rec.get("requires_infantry_officer", false)):
		return "INFANTRY" in upper_kw and "OFFICER" in upper_kw
	if bool(rec.get("requires_enginseer", false)):
		return "enginseer" in slug or "TECH-PRIEST ENGINSEER" in upper_kw
	return true

static func _unit_is_guard(unit: Dictionary) -> bool:
	if str(unit.get("definition_id", "")).begins_with(DEFINITION_PREFIX):
		return true
	return "ASTRA MILITARUM" in _upper_keywords(unit.get("keywords", []))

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

static func _squad_is_guard(state: Dictionary, squad: int) -> bool:
	for u: Dictionary in _squad_units(state, squad, false):
		if _unit_is_guard(u): return true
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

# ---------------------------------------------------------------------------
# Secondary detachments (Track B)
# ---------------------------------------------------------------------------

# --- Bridgehead Strike: Fire Zone Purge --------------------------------

static func fire_zone_purge_applies(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not has_detachment(state, _squad_owner(state, squad), "bridgehead-strike"):
		return false
	return _squad_has_keyword(state, squad, "MILITARUM TEMPESTUS") \
		and bool(state.get("squads", {}).get(squad, {}).get("set_up_this_turn", false))

static func tempestus_battleline_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "bridgehead-strike") \
		and _squad_has_keyword(state, squad, "MILITARUM TEMPESTUS")

# --- Siege Regiment: Artillery Support ---------------------------------

static func select_artillery_support(state: Dictionary, owner: int, support: String) -> Dictionary:
	if not enabled(state) or not has_detachment(state, owner, "siege-regiment"):
		return {"error": "Artillery Support requires the Siege Regiment detachment."}
	if support not in ARTILLERY_SUPPORTS:
		return {"error": "Unknown Artillery Support: %s" % support}
	state.astra_militarum.artillery[owner] = support
	return {"ok": true, "support": support}

static func artillery_support_active(state: Dictionary, owner: int, support: String) -> bool:
	return str(state.get("astra_militarum", {}).get("artillery", {}).get(owner, "")) == support

static func shaken_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and bool(state.get("squads", {}).get(squad, {}).get("shaken", false))

static func scattered_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and bool(state.get("squads", {}).get(squad, {}).get("scattered", false))

# --- Hammer of the Emperor: Iron Tread ---------------------------------

static func iron_tread_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "hammer-of-the-emperor") \
		and _squad_has_keyword(state, squad, "SQUADRON")

static func iron_tread_advance_distance() -> float:
	return 6.0

static func advance_override(state: Dictionary, squad: int) -> int:
	if not enabled(state):
		return 0
	if EffectDescriptorEngine.is_authoritative("hammer-move"):
		return EffectDescriptorEngine.passive_total_for_state("move_bonus", state, squad, -1, {"advanced_this_turn": true})
	return 6 if iron_tread_applies(state, squad) else 0

# --- Recon Element: Masters of Camouflage ------------------------------

static func masters_of_camouflage_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "recon-element") \
		and _squad_is_guard(state, squad) and not _squad_has_keyword(state, squad, "TITANIC")

# --- Grizzled Company: Ruthless Discipline -----------------------------

static func ruthless_discipline_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "grizzled-company") \
		and active_order(state, squad) != ""

static func ruthless_discipline_orders_bonus(state: Dictionary, owner: int) -> int:
	return 1 if enabled(state) and has_detachment(state, owner, "grizzled-company") else 0

# --- Steel Hammer: Ceaseless Cannonade ---------------------------------

static func ceaseless_cannonade_applies(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not has_detachment(state, _squad_owner(state, squad), "steel-hammer"):
		return false
	return _squad_has_keyword(state, squad, "TITANIC") or _squad_has_keyword(state, squad, "SQUADRON")

static func titanic_character_eligible(state: Dictionary, squad: int) -> bool:
	return enabled(state) and has_detachment(state, _squad_owner(state, squad), "steel-hammer") \
		and _squad_has_keyword(state, squad, "TITANIC")

# --- Armoured Infantry: Squadron Command -------------------------------

static func armoured_skirmisher_applies(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not has_detachment(state, _squad_owner(state, squad), "armoured-infantry"):
		return false
	if not _squad_has_keyword(state, squad, "SQUADRON") or _squad_has_keyword(state, squad, "ARTILLERY"):
		return false
	for unit: Dictionary in _squad_units(state, squad, true):
		if int(unit.get("max_wounds", 1)) >= 13:
			return false
	return true

static func on_my_signal_applies(state: Dictionary, squad: int) -> bool:
	return armoured_skirmisher_applies(state, squad)

# --- Abhuman Auxiliaries: Absolutist Principles ------------------------

static func abhuman_applies(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not has_detachment(state, _squad_owner(state, squad), "abhuman-auxiliaries"):
		return false
	return _squad_has_keyword(state, squad, "BULLGRYN SQUAD") or _squad_has_keyword(state, squad, "OGRYN SQUAD") \
		or _squad_has_keyword(state, squad, "RATLINGS")

static func commissar_can_order_abhuman(state: Dictionary, squad: int) -> bool:
	return abhuman_applies(state, squad)

# --- Designation Force: Designated Targets -----------------------------

static func signal_flares_applies(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not has_detachment(state, _squad_owner(state, squad), "designation-force"):
		return false
	return _squad_has_slug(state, squad, "scout-sentinels") or _squad_has_keyword(state, squad, "SCOUT SENTINELS") \
		or (_squad_has_keyword(state, squad, "INFANTRY") and _squad_has_keyword(state, squad, "SMOKE"))

static func designate_target(state: Dictionary, squad: int, enemy_squad: int) -> Dictionary:
	if not enabled(state) or not signal_flares_applies(state, squad):
		return {"error": "Signal Flares requires a Scout Sentinel or Astra Militarum Infantry Smoke unit."}
	state.astra_militarum.designated[enemy_squad] = int(state.get("turn", 0))
	return {"ok": true, "detection_range_bonus": 3.0}

static func is_designated(state: Dictionary, enemy_squad: int) -> bool:
	var record: Variant = state.get("astra_militarum", {}).get("designated", {}).get(enemy_squad, null)
	return record != null and int(record) == int(state.get("turn", -1))

# --- Enhancement helpers ------------------------------------------------

static func regimental_banner_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "regimental-banner")

static func indomitable_steed_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "indomitable-steed")

static func veteran_crew_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "veteran-crew")

static func exemplar_of_duty_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "exemplar-of-duty")

static func survival_gear_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "survival-gear")

static func long_range_scout_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "long-range-scout")

static func priority_drop_beacon_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "priority-drop-beacon")

static func recon_star_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "recon-star")

static func assault_hatches_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "assault-hatches")

static func sharp_eyes_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "sharp-eyes")

static func bombast_vox_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "bombast-class-vox-array")

static func calm_under_fire_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_enhancement(state, squad, "calm-under-fire")

static func omnissian_unguents_applies(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not armoured_skirmisher_applies(state, squad):
		return false
	var owner := _squad_owner(state, squad)
	for unit: Dictionary in _squad_units(state, squad, true):
		for other_var: Variant in state.get("units", {}):
			var other: Dictionary = state.units[other_var]
			if int(other.get("owner", -1)) != owner or int(other.get("wounds", 0)) <= 0:
				continue
			if str(other.get("enhancement_id", "")) != "omnissian-unguents":
				continue
			if other.position.distance_to(unit.position) <= 3.0:
				return true
	return false

static func is_faction_player(state: Dictionary, owner: int) -> bool:
	for id_var: Variant in state.get("units", {}):
		var u: Dictionary = state.units[id_var]
		if int(u.get("owner", -1)) == owner and not bool(u.get("allied_unit", false)) and _unit_is_guard(u): return true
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
	state["astra_militarum"] = {
		"enabled": true,
		"detachments": det_map,
		"orders": {},
		"artillery": {},
		"designated": {},
		"used_once": {},
	}
	DatasheetAbilities.ensure_state(state)
	Capabilities.admit(state, "voice-of-command", ID)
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
		if _squad_is_guard(state, sq):
			Capabilities.admit_squad(state, sq, "voice-of-command")
			for capability: String in DATASHEET_CAPABILITIES:
				Capabilities.admit_squad(state, sq, capability)

static func enabled(state: Dictionary) -> bool:
	return state.get("astra_militarum", {}).get("enabled", false)

static func detachment_for(state: Dictionary, owner: int) -> String:
	return str(state.get("astra_militarum", {}).get("detachments", {}).get(owner, DETACHMENT_ID))

static func detachments_for(state: Dictionary, owner: int) -> Array[String]:
	if not enabled(state):
		return []
	return DetachmentStateScript.owner_detachments(state, owner, detachment_for(state, owner))

static func has_detachment(state: Dictionary, owner: int, detachment_id: String) -> bool:
	if not enabled(state):
		return false
	return DetachmentStateScript.has_detachment(state, owner, detachment_id, detachment_for(state, owner))

static func start_command(state: Dictionary) -> void:
	if not enabled(state): return
	var active := int(state.get("active", -1))
	for sq: int in state.astra_militarum.orders.keys():
		if _squad_owner(state, sq) == active:
			state.astra_militarum.orders.erase(sq)
	DatasheetAbilities.start_command(state)

static func start_battle_round(state: Dictionary) -> void:
	if not enabled(state): return
	DatasheetAbilities.start_battle_round(state)

static func start_shooting_phase(state: Dictionary, owner: int) -> void:
	if not enabled(state): return
	DatasheetAbilities.start_shooting_phase(state, owner)

static func end_phase(state: Dictionary) -> void:
	if not enabled(state): return
	DatasheetAbilities.end_phase(state)

static func end_turn(state: Dictionary) -> void:
	if not enabled(state): return
	DatasheetAbilities.end_turn(state)

static func issue_order(state: Dictionary, owner: int, officer_id: int, target_squad: int, order: String) -> Dictionary:
	if not enabled(state) or order not in VALID_ORDERS:
		return {"error": "Unsupported Order: " + order}
	var officer: Dictionary = state.get("units", {}).get(officer_id, {})
	if officer.is_empty() or int(officer.get("owner", -1)) != owner or "OFFICER" not in _upper_keywords(officer.get("keywords", [])):
		return {"error": "An Astra Militarum OFFICER model must issue this Order."}
	if _squad_owner(state, target_squad) != owner or not _squad_is_guard(state, target_squad):
		return {"error": "Target unit must belong to the Astra Militarum player."}
	state.astra_militarum.orders[target_squad] = order
	return {"ok": true, "target_squad": target_squad, "order": order}

static func active_order(state: Dictionary, squad: int) -> String:
	return str(state.get("astra_militarum", {}).get("orders", {}).get(squad, "")) if enabled(state) else ""

static func hit_bonus(state: Dictionary, squad: int, _model_id: int, _target_squad: int, melee: bool) -> int:
	if not enabled(state) or not _squad_is_guard(state, squad): return 0
	var ord := active_order(state, squad)
	if not melee and ord == "take-aim": return 1
	if melee and ord == "fix-bayonets": return 1
	if not melee and fire_zone_purge_applies(state, squad) and not EffectDescriptorEngine.is_authoritative("bridgehead-hit"): return 1
	return 0

static func attacker_wound_modifier(state: Dictionary, squad: int, model_id: int, target_squad: int, melee: bool) -> int:
	if not enabled(state) or not _squad_is_guard(state, squad):
		return 0
	var modifier := DatasheetAbilities.attacker_wound_modifier(state, squad, model_id, target_squad, melee)
	if melee or not has_detachment(state, _squad_owner(state, squad), "mechanised-assault"):
		return modifier
	var u: Dictionary = state.get("units", {}).get(model_id, {})
	if bool(u.get("disembarked_this_turn", false)) or bool(state.get("squads", {}).get(squad, {}).get("disembarked_this_turn", false)):
		return modifier + 1
	return modifier

static func _squad_has_any_keyword(state: Dictionary, squad: int, wanted: Array[String]) -> bool:
	for u: Dictionary in _squad_units(state, squad, false):
		var kws := _upper_keywords(u.get("keywords", []))
		for w: String in wanted:
			if w in kws: return true
	return false

static func apply_weapon_bonuses(state: Dictionary, squad: int, model_id: int, target_squad: int, melee: bool, profile: Dictionary) -> void:
	if not enabled(state) or not _squad_is_guard(state, squad): return
	var owner := _squad_owner(state, squad)
	var kws: Dictionary = profile.get("keywords", {})
	if not melee and active_order(state, squad) == "first-rank-fire-second-rank-fire" and kws.has("rapid-fire"):
		profile["attacks"] = int(profile.get("attacks", 1)) + 1
	if has_detachment(state, owner, DETACHMENT_ID):
		var is_reg := _squad_has_any_keyword(state, squad, ["REGIMENT"])
		var is_sqd := _squad_has_any_keyword(state, squad, ["SQUADRON"])
		if is_reg and _squad_has_any_keyword(state, target_squad, ["INFANTRY", "SWARM"]):
			kws["lethal-hits"] = true
		elif is_sqd and _squad_has_any_keyword(state, target_squad, ["MONSTER", "VEHICLE"]):
			kws["lethal-hits"] = true
	var u: Dictionary = state.get("units", {}).get(model_id, {})
	if not melee and str(u.get("enhancement_id", "")) == "drill-commander" and not bool(u.get("moved_this_turn", false)):
		profile["critical_hit"] = mini(int(profile.get("critical_hit", 6)), 5)
	profile["keywords"] = kws
	DatasheetAbilities.apply_weapon_bonuses(state, squad, model_id, target_squad, melee, profile)

# ---------------------------------------------------------------------------
# Datasheet ability hooks (astra_militarum_unit_abilities.gd)
# ---------------------------------------------------------------------------

static func hit_reroll(state: Dictionary, squad: int, model_id: int, target_squad: int, melee: bool, weapon_keywords: Dictionary = {}) -> String:
	var result: String = DatasheetAbilities.hit_reroll(state, squad, model_id, target_squad, melee, weapon_keywords)
	if result == "none" and (ruthless_discipline_applies(state, squad) or veteran_crew_applies(state, squad)):
		result = "ones"
	return result

static func wound_reroll(state: Dictionary, squad: int, model_id: int, target_squad: int, melee: bool) -> String:
	return DatasheetAbilities.wound_reroll(state, squad, model_id, target_squad, melee)

static func defender_hit_modifier(state: Dictionary, target_squad: int, melee: bool) -> int:
	return DatasheetAbilities.defender_hit_modifier(state, target_squad, melee)

static func free_damage_reroll(state: Dictionary, model_id: int, target_squad: int, melee: bool) -> bool:
	return DatasheetAbilities.free_damage_reroll(state, model_id, target_squad, melee)

static func damage_reduction(state: Dictionary, model_id: int, damage_kind: String) -> int:
	return DatasheetAbilities.damage_reduction(state, model_id, damage_kind)

static func invulnerable_save_override(state: Dictionary, unit: Dictionary, melee: bool) -> int:
	return DatasheetAbilities.invulnerable_save_override(state, unit, melee)

static func feels_no_pain_for_unit(state: Dictionary, unit: Dictionary) -> Array:
	var result: Array = []
	var squad := int(unit.get("squad", -1))
	if indomitable_steed_applies(state, squad):
		result.append({"target": 6, "against": "any"})
	if exemplar_of_duty_applies(state, squad):
		result.append({"target": 4, "against": "any"})
	if omnissian_unguents_applies(state, squad):
		result.append({"target": 5, "against": "any"})
	for entry: Variant in DatasheetAbilities.feels_no_pain_for_unit(state, unit):
		if entry not in result:
			result.append(entry)
	return result

static func unit_has_stealth(state: Dictionary, target_squad: int) -> bool:
	if masters_of_camouflage_applies(state, target_squad):
		return true
	if enabled(state) and artillery_support_active(state, _squad_owner(state, target_squad), "smoke-shells") \
			and _squad_is_guard(state, target_squad):
		return true
	return false

static func oc_bonus(state: Dictionary, model_id: int) -> int:
	var bonus := DatasheetAbilities.oc_bonus(state, model_id)
	var unit: Dictionary = state.get("units", {}).get(model_id, {})
	var squad := int(unit.get("squad", -1))
	if tempestus_battleline_applies(state, squad):
		bonus += 1
	if regimental_banner_applies(state, squad):
		bonus += 3
	return bonus

static func move_penalty(state: Dictionary, squad: int) -> float:
	var penalty := DatasheetAbilities.move_penalty(state, squad)
	if shaken_applies(state, squad):
		penalty -= 2.0
	return penalty

static func charge_modifier(state: Dictionary, squad: int) -> int:
	var modifier := DatasheetAbilities.charge_modifier(state, squad)
	if shaken_applies(state, squad):
		modifier -= 2
	return modifier

static func ignores_cover(state: Dictionary, _squad: int, target_squad: int, melee: bool) -> bool:
	if not melee and scattered_applies(state, target_squad):
		return true
	return false

static func charge_blocked(state: Dictionary, squad: int) -> bool:
	return DatasheetAbilities.charge_blocked(state, squad)

static func shoot_after_fallback(state: Dictionary, squad: int) -> bool:
	return DatasheetAbilities.shoot_after_fallback(state, squad)

static func charge_after_fallback(state: Dictionary, squad: int) -> bool:
	return DatasheetAbilities.charge_after_fallback(state, squad)

static func unit_has_cover(state: Dictionary, target_squad: int) -> bool:
	return DatasheetAbilities.unit_has_cover(state, target_squad)

static func melee_attack_bonus(state: Dictionary, model_id: int, weapon: Variant) -> int:
	return DatasheetAbilities.melee_attack_bonus(state, model_id, weapon)

static func stratagem_cp_discount(state: Dictionary, player: int, squad: int, stratagem_id: String = "") -> int:
	return DatasheetAbilities.stratagem_cp_discount(state, player, squad, stratagem_id)

static func consume_stratagem_cp_discount(state: Dictionary, player: int, squad: int, stratagem_id: String = "") -> void:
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
	if not state.get("astra_militarum", null) is Dictionary:
		state["astra_militarum"] = {}
	var bucket: Dictionary = state["astra_militarum"]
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
	state["astra_militarum"] = bucket
	return {"error": "", "cost_paid": cost, "stratagem": stratagem_id, "squad": squad}

# --- Stratagem combat-effect table (Milestone C follow-up) ---
# Generated from verified Wahapedia 11e card texts (live pages, Oct 2026 books;
# see docs/verification/three-points-roadmap.md). Consumed by StratagemEffects.
const STRATAGEM_EFFECTS := {
	"ablative-plating": {"damage_reduction": 1},
	"accuracy-under-pressure": {"hit_reroll": "all"},
	"additional-armour": {"worsen_ap": 1},
	"blazing-advance": {"duration": "turn"},
	"clear-and-secure": {"hit_reroll": "all", "wound_reroll": "all"},
	"courageous-diversion": {"fnp": 6},
	"crack-shots": {"keywords": ["precision"], "ranged_only": true},
	"engine-of-wrath": {"ap_improve": 2, "attacks_modifier": 6, "melee_only": true},
	"final-hour": {"ranged_only": true, "duration": "battle"},
	"furious-cannonade": {"ap_improve": 1},
	"furious-fusillade": {"attacks_modifier": 1, "ranged_only": true},
	"mobile-firebase": {"duration": "turn"},
	"mordian-minute": {"strength_modifier": 1},
	"move-out": {"fnp": 6},
	"opening-salvo": {"wound_modifier": 1, "fnp": 4},
	"purging-fire": {"keywords": ["lethal-hits"], "ranged_only": true},
	"stalwart-protector": {"duration": "battle"},
	"supporting-ordnance": {"hit_reroll": "all"},
	"tactical-withdrawal": {"duration": "turn"},
	"veteran-sharpshooters": {"keywords": ["ignores-cover"], "ranged_only": true},
}


# --- Unified dispatcher interactive hooks (Milestone B completion) ---

static func interactive_actions(state: Dictionary, player: int) -> Array:
	var out: Array = []
	if not enabled(state):
		return out
	var officers: Array[int] = []
	for model_var: Variant in state.get("units", {}).keys():
		var model := int(model_var)
		var unit: Dictionary = state.units[model]
		if int(unit.get("owner", -1)) == player and int(unit.get("wounds", 0)) > 0 and bool(unit.get("on_battlefield", true)) and "OFFICER" in _upper_keywords(unit.get("keywords", [])):
			officers.append(model)
	officers.sort()
	var targets: Array[int] = []
	var squad_ids: Array = state.get("squads", {}).keys()
	squad_ids.sort()
	for squad_var: Variant in squad_ids:
		var squad := int(squad_var)
		if int(state.squads[squad].get("owner", -1)) == player and _squad_is_guard(state, squad):
			targets.append(squad)
	for officer_model: int in officers:
		if out.size() >= 12:
			break
		var officer_squad := int(state.units[officer_model].get("squad", -1))
		for order: String in VALID_ORDERS:
			if out.size() >= 12:
				break
			var target := officer_squad
			if not targets.is_empty():
				target = targets[0]
			out.append({"action_id": "issue-order", "label": "Order: %s" % order.replace("-", " ").capitalize(), "cp_cost": 0, "capability_id": "voice-of-command", "squad": target, "target_squad": target, "option": order, "params": {"officer_id": officer_model}, "summary": "Issue %s from %s." % [order, str(state.units[officer_model].get("name", "Officer"))]})
	return out


static func execute_interactive_action(state: Dictionary, player: int, action_id: String, squad: int = -1, target_squad: int = -1, params: Dictionary = {}, roller: Callable = Callable()) -> Dictionary:
	if action_id == "issue-order":
		return issue_order(state, player, int(params.get("officer_id", -1)), target_squad if target_squad >= 0 else squad, str(params.get("option", "")))
	return {"error": "Unknown Astra Militarum interactive action: " + action_id}

const STRATAGEM_FLAGS := {
	"blazing-advance": {"shoot_after_advance": true, "duration": "turn"},
	"mobile-firebase": {"shoot_after_advance": true, "duration": "turn"},
	"move-out": {"move_bonus": 6},
	"tactical-withdrawal": {"shoot_after_fallback": true, "duration": "turn"},
	"withering-firepower": {"battleshock_enemy": true, "battleshock_range": 12, "battleshock_modifier": -1},
}

const STRATAGEM_IMMEDIATES := {
	"burst-of-speed": {"move_allowance": "D6", "move_direction": "toward_enemy"},
	"draw-them-out": {"move_allowance": "6", "move_direction": "toward_enemy"},
	"rapid-dispersal": {"move_allowance": "D6", "move_direction": "toward_enemy"},
	"reinforcements": {"return_unit_reserves": true, "once_per_battle": true},
	"stirred-to-action": {"move_allowance": "D6", "move_direction": "toward_enemy"},
	"swift-interception": {"move_allowance": "6", "move_direction": "toward_enemy"},
	"triggered-alerts": {"move_allowance": "D3+3", "move_direction": "toward_enemy"},
	"scouting-outriders": {"redeploy_reserves": true},
}
