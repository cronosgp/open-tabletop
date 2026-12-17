extends RefCounted
## Authoritative catalog of implemented Space Marine, Necron, and Orks detachments, DP costs, and Force Dispositions.
## Values transcribed from verified local Wahapedia 11e Detachments.csv (sha256 d323c5cc7e025ba8c3c004805fedf1adfbf0126305a770e448287d6280b4c536).

const ChapterRules = preload("res://scripts/edition_11/chapter_rules.gd")
const DrukhariRules = preload("res://scripts/edition_11/drukhari_rules.gd")
const EmperorsChildrenRules = preload("res://scripts/edition_11/emperors_children_rules.gd")
const GenestealerCultsRules = preload("res://scripts/edition_11/genestealer_cults_rules.gd")
const GreyKnightsRules = preload("res://scripts/edition_11/grey_knights_rules.gd")
const AdeptusCustodesRules = preload("res://scripts/edition_11/adeptus_custodes_rules.gd")
const OrksRules = preload("res://scripts/edition_11/orks_rules.gd")
const NecronRules = preload("res://scripts/edition_11/necron_rules.gd")
const VotannRules = preload("res://scripts/edition_11/votann_rules.gd")
const ChaosKnightsRules = preload("res://scripts/edition_11/chaos_knights_rules.gd")
const ImperialKnightsRules = preload("res://scripts/edition_11/imperial_knights_rules.gd")

const SOURCE_FILE := "Detachments.csv"
const SOURCE_SHA256 := "d323c5cc7e025ba8c3c004805fedf1adfbf0126305a770e448287d6280b4c536"

const DP_ALLOWANCE := {
	"training": 2,
	"incursion": 2,
	"strike_force": 4,
	"onslaught": 6,
	"custom": 6,
}

const MARINE_DETACHMENTS := {
	"gladius": {"id": "gladius", "alias": "gladius-task-force", "source_id": "000000750", "name": "Gladius Task Force", "dp": 3, "force_dispositions": ["priority-assets", "take-and-hold"]},
	"gladius-task-force": {"id": "gladius", "alias": "gladius-task-force", "source_id": "000000750", "name": "Gladius Task Force", "dp": 3, "force_dispositions": ["priority-assets", "take-and-hold"]},
	"ironstorm-spearhead": {"id": "ironstorm-spearhead", "source_id": "000000794", "name": "Ironstorm Spearhead", "dp": 1, "force_dispositions": ["purge-the-foe"]},
	"stormlance": {"id": "stormlance", "alias": "stormlance-task-force", "source_id": "000000796", "name": "Stormlance Task Force", "dp": 1, "force_dispositions": ["reconnaissance"]},
	"inner-circle-task-force": {"id": "inner-circle-task-force", "source_id": "000000835", "name": "Inner Circle Task Force", "dp": 1, "force_dispositions": ["priority-assets"]},
	"wrath-of-the-rock": {"id": "wrath-of-the-rock", "source_id": "000001059", "name": "Wrath of the Rock", "dp": 2, "force_dispositions": ["take-and-hold"]},
	"spearpoint-task-force": {"id": "spearpoint-task-force", "source_id": "000001119", "name": "Spearpoint Task Force", "dp": 2, "force_dispositions": ["reconnaissance"]},
	"blade-of-ultramar": {"id": "blade-of-ultramar", "source_id": "000001120", "name": "Blade of Ultramar", "dp": 3, "force_dispositions": ["priority-assets", "take-and-hold"]},
	"darkflight-pursuit": {"id": "darkflight-pursuit", "source_id": "000001205", "name": "Darkflight Pursuit", "dp": 1, "force_dispositions": ["reconnaissance"]},
	"vow-sworn-crusaders": {"id": "vow-sworn-crusaders", "source_id": "000001230", "name": "Vow-sworn Crusaders", "dp": 2, "force_dispositions": ["purge-the-foe"]},
	"fist-of-the-god-emperor": {"id": "fist-of-the-god-emperor", "source_id": "000001231", "name": "Fist of the God-Emperor", "dp": 1, "force_dispositions": ["take-and-hold"]},
	"medusa-wrath": {"id": "medusa-wrath", "source_id": "000001232", "name": "Medusa's Wrath", "dp": 2, "force_dispositions": ["purge-the-foe"]},
	"gauntlet-task-force": {"id": "gauntlet-task-force", "source_id": "000001233", "name": "Gauntlet Task Force", "dp": 1, "force_dispositions": ["reconnaissance"]},
	"phobos-shadow-force": {"id": "phobos-shadow-force", "source_id": "000001234", "name": "Phobos Shadow Force", "dp": 1, "force_dispositions": ["disruption"]},
	"tacticus-attack-force": {"id": "tacticus-attack-force", "source_id": "000001235", "name": "Tacticus Attack Force", "dp": 1, "force_dispositions": ["take-and-hold"]},
	"phobos-shock-force": {"id": "phobos-shock-force", "source_id": "000001236", "name": "Phobos Shock Force", "dp": 1, "force_dispositions": ["disruption"]},
	"terminator-storm-force": {"id": "terminator-storm-force", "source_id": "000001237", "name": "Terminator Storm Force", "dp": 1, "force_dispositions": ["priority-assets"]},
	"assault-brethren": {"id": "assault-brethren", "source_id": "000001238", "name": "Assault Brethren", "dp": 1, "force_dispositions": ["take-and-hold"]},
	"gravis-linebreaker-force": {"id": "gravis-linebreaker-force", "source_id": "000001239", "name": "Gravis Linebreaker Force", "dp": 1, "force_dispositions": ["take-and-hold"]},
	"devastator-brethren": {"id": "devastator-brethren", "source_id": "000001240", "name": "Devastator Brethren", "dp": 1, "force_dispositions": ["purge-the-foe"]},
	"gravis-siege-force": {"id": "gravis-siege-force", "source_id": "000001241", "name": "Gravis Siege Force", "dp": 1, "force_dispositions": ["take-and-hold"]},
	"tactical-brethren": {"id": "tactical-brethren", "source_id": "000001242", "name": "Tactical Brethren", "dp": 1, "force_dispositions": ["priority-assets"]},
	"ironclad-champions": {"id": "ironclad-champions", "source_id": "000001243", "name": "Ironclad Champions", "dp": 1, "force_dispositions": ["priority-assets"]},
	"tacticus-firestorm-force": {"id": "tacticus-firestorm-force", "source_id": "000001244", "name": "Tacticus Firestorm Force", "dp": 1, "force_dispositions": ["priority-assets"]},
	"black-spear-task-force": {"id": "black-spear-task-force", "source_id": "000000808", "name": "Black Spear Task Force", "dp": 3, "force_dispositions": ["priority-assets", "take-and-hold"]},
	"angelic-inheritors": {"id": "angelic-inheritors", "source_id": "000001004", "name": "Angelic Inheritors", "dp": 3, "force_dispositions": ["priority-assets", "take-and-hold"]},
	"champions-of-fenris": {"id": "champions-of-fenris", "source_id": "000001008", "name": "Champions of Fenris", "dp": 1, "force_dispositions": ["purge-the-foe"]},
	"forgefathers-seekers": {"id": "forgefathers-seekers", "source_id": "000001086", "name": "Forgefather's Seekers", "dp": 2, "force_dispositions": ["priority-assets"]},
	"shadowmark-talon": {"id": "shadowmark-talon", "source_id": "000001104", "name": "Shadowmark Talon", "dp": 2, "force_dispositions": ["reconnaissance"]},
	"saga-of-the-great-wolf": {"id": "saga-of-the-great-wolf", "source_id": "000001126", "name": "Saga of the Great Wolf", "dp": 2, "force_dispositions": ["take-and-hold"]},
	"ceramite-sentinels": {"id": "ceramite-sentinels", "source_id": "000001146", "name": "Ceramite Sentinels", "dp": 2, "force_dispositions": ["take-and-hold"]},
	"saga-of-the-beastslayer": {"id": "saga-of-the-beastslayer", "source_id": "000001070", "name": "Saga of the Beastslayer", "dp": 1, "force_dispositions": ["purge-the-foe"]},
	"marshals-household": {"id": "marshals-household", "source_id": "000001209", "name": "Marshal's Household", "dp": 1, "force_dispositions": ["priority-assets"]},
	"encarmine-speartip": {"id": "encarmine-speartip", "source_id": "000001214", "name": "Encarmine Speartip", "dp": 1, "force_dispositions": ["purge-the-foe"]},
	"wrath-of-the-doomed": {"id": "wrath-of-the-doomed", "source_id": "000001215", "name": "Wrath of the Doomed", "dp": 1, "force_dispositions": ["purge-the-foe"]},
	"deathwatch-support": {"id": "deathwatch-support", "source_id": "000001229", "name": "Deathwatch Support", "dp": 1, "force_dispositions": ["priority-assets"]},
}

const NECRON_DETACHMENTS := NecronRules.DETACHMENTS

const ORK_DETACHMENTS := OrksRules.DETACHMENTS

const CHAOS_KNIGHTS_DETACHMENTS := ChaosKnightsRules.DETACHMENTS

const IMPERIAL_KNIGHTS_DETACHMENTS := ImperialKnightsRules.DETACHMENTS

const VOTANN_DETACHMENTS := VotannRules.DETACHMENTS

const DRUKHARI_DETACHMENTS := DrukhariRules.DETACHMENTS
const EC_DETACHMENTS := EmperorsChildrenRules.DETACHMENTS
const GSC_DETACHMENTS := GenestealerCultsRules.DETACHMENTS
const GK_DETACHMENTS := GreyKnightsRules.DETACHMENTS
const AC_DETACHMENTS := AdeptusCustodesRules.DETACHMENTS
const FactionRegistry = preload("res://scripts/edition_11/faction_registry.gd")

const DETACHMENT_TABLES := {
	"Space Marines": MARINE_DETACHMENTS,
	"Necrons": NECRON_DETACHMENTS,
	"Orks": ORK_DETACHMENTS,
	"Chaos Knights": CHAOS_KNIGHTS_DETACHMENTS,
	"Imperial Knights": IMPERIAL_KNIGHTS_DETACHMENTS,
	"Leagues of Votann": VOTANN_DETACHMENTS,
	"Drukhari": DRUKHARI_DETACHMENTS,
	"Emperor's Children": EC_DETACHMENTS,
	"Genestealer Cults": GSC_DETACHMENTS,
	"Grey Knights": GK_DETACHMENTS,
	"Adeptus Custodes": AC_DETACHMENTS,
}

static func dp_allowance(category: String) -> int:
	return int(DP_ALLOWANCE.get(category, 2))

static func _table_for(faction: String) -> Dictionary:
	if DETACHMENT_TABLES.has(faction):
		return DETACHMENT_TABLES[faction]
	return FactionRegistry.detachments_for(faction)

static func detachment_for(faction: String, selected_id: String = "") -> Dictionary:
	var table: Dictionary = _table_for(faction)
	if table.is_empty():
		return {}
	var key := selected_id.strip_edges().to_lower()
	if key in ["", "none"]:
		key = FactionRegistry.default_detachment(faction)
	var record: Dictionary = table.get(key, {})
	if record.is_empty():
		return {}
	var result := record.duplicate(true)
	if faction == "Space Marines":
		var required_chapter := ChapterRules.required_chapter_for_detachment(str(result.id))
		if not required_chapter.is_empty():
			result.required_chapter = required_chapter
	return result

static func all_for_faction(faction: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var seen: Dictionary = {}
	var table: Dictionary = _table_for(faction)
	for key: String in table:
		var record: Dictionary = table[key]
		var canonical_id := str(record.get("id", key))
		if seen.has(canonical_id):
			continue
		seen[canonical_id] = true
		result.append(detachment_for(faction, canonical_id))
	return result

static func supported_for_faction(faction: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for item: Dictionary in all_for_faction(faction):
		if bool(item.get("supported", faction in ["Space Marines", "Necrons", "Orks", "Chaos Knights"])):
			result.append(item)
	return result

static func normalized_tags(detachment: Dictionary) -> Array[String]:
	var result: Array[String] = []
	var raw: Variant = detachment.get("tags", [])
	if raw is Array:
		for item: Variant in raw:
			var tag := str(item).strip_edges().to_upper().replace("-", " ")
			if not tag.is_empty() and tag not in result:
				result.append(tag)
	return result


static func total_dp(detachments: Array) -> int:
	var total := 0
	for item: Variant in detachments:
		if item is Dictionary:
			var det: Dictionary = item
			total += int(det.get("dp", 0))
	return total


## Exclusivity: two selected detachments sharing any tag (DYNASTY,
## HYPERCRYPT, HEARTHGUARD, WAR DOGS, ARMIGERS, ...) cannot coexist in one
## army. Returns a player-facing error or "" when compatible.
static func exclusivity_error(detachments: Array) -> String:
	var seen: Dictionary = {}
	for item: Variant in detachments:
		if not item is Dictionary:
			continue
		var det: Dictionary = item
		for tag: String in normalized_tags(det):
			if seen.has(tag):
				return "%s and %s share the %s exclusivity tag and cannot be selected together." % [str(seen[tag]), str(det.get("name", det.get("id", "Detachment"))), tag]
			seen[tag] = str(det.get("name", det.get("id", "Detachment")))
	return ""


static func dp_error(detachments: Array, category: String = "incursion") -> String:
	if detachments.is_empty():
		return "Select a detachment."
	var allowance := dp_allowance(category)
	var seen: Dictionary = {}
	var total := 0
	for item: Variant in detachments:
		if not item is Dictionary:
			return "Invalid detachment."
		var det: Dictionary = item
		var id_value: Variant = det.get("id")
		if not id_value is String:
			return "Invalid detachment."
		var dp_val: Variant = det.get("dp")
		if not (dp_val is int or (dp_val is float and dp_val == floor(dp_val))) or int(dp_val) < 1 or int(dp_val) > 3:
			return "Invalid detachment DP cost."
		var det_id := str(id_value)
		if seen.has(det_id):
			return "A detachment cannot be selected twice."
		seen[det_id] = true
		total += int(dp_val)
	if total > allowance and not (category == "incursion" and detachments.size() == 1 and total == 3):
		if category == "incursion":
			return "Incursion allows 2 DP, or one 3 DP detachment as the only detachment."
		return "%s allows at most %d DP (selected %d DP)." % [category.replace("_", " ").capitalize(), allowance, total]
	return ""
