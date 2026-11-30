extends RefCounted
## Authoritative catalog of implemented Space Marine, Necron, and Orks detachments, DP costs, and Force Dispositions.
## Values transcribed from verified local Wahapedia 11e Detachments.csv (sha256 d323c5cc7e025ba8c3c004805fedf1adfbf0126305a770e448287d6280b4c536).

const ChapterRules = preload("res://scripts/edition_11/chapter_rules.gd")
const DrukhariRules = preload("res://scripts/edition_11/drukhari_rules.gd")
const EmperorsChildrenRules = preload("res://scripts/edition_11/emperors_children_rules.gd")
const GenestealerCultsRules = preload("res://scripts/edition_11/genestealer_cults_rules.gd")
const GreyKnightsRules = preload("res://scripts/edition_11/grey_knights_rules.gd")
const AdeptusCustodesRules = preload("res://scripts/edition_11/adeptus_custodes_rules.gd")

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
}

const NECRON_DETACHMENTS := {
	"awakened-dynasty": {"id": "awakened-dynasty", "source_id": "000000756", "name": "Awakened Dynasty", "dp": 3, "force_dispositions": ["take-and-hold", "priority-assets"]},
}

const ORK_DETACHMENTS := {
	"war-horde": {"id": "war-horde", "source_id": "000000852", "name": "War Horde", "dp": 3, "force_dispositions": ["take-and-hold", "purge-the-foe"]},
}

const CHAOS_KNIGHTS_DETACHMENTS := {
	"traitoris-lance": {"id": "traitoris-lance", "source_id": "000000806", "name": "Traitoris Lance", "dp": 2, "force_dispositions": ["purge-the-foe"]},
}

const IMPERIAL_KNIGHTS_DETACHMENTS := {
	"questor-forgepact": {"id": "questor-forgepact", "source_id": "000000988", "name": "Questor Forgepact", "dp": 1, "force_dispositions": ["disruption"]},
	"valourstrike-lance": {"id": "valourstrike-lance", "source_id": "000001106", "name": "Valourstrike Lance", "dp": 2, "force_dispositions": ["purge-the-foe"], "supported": true},
	"gate-warden-lance": {"id": "gate-warden-lance", "source_id": "000001107", "name": "Gate Warden Lance", "dp": 2, "force_dispositions": ["take-and-hold"]},
	"questoris-companions": {"id": "questoris-companions", "source_id": "000001108", "name": "Questoris Companions", "dp": 3, "force_dispositions": ["take-and-hold", "reconnaissance"]},
	"spearhead-at-arms": {"id": "spearhead-at-arms", "source_id": "000001109", "name": "Spearhead-At-Arms", "dp": 2, "force_dispositions": ["reconnaissance"]},
	"freeblade-company": {"id": "freeblade-company", "source_id": "000001145", "name": "Freeblade Company", "dp": 3, "force_dispositions": ["priority-assets", "purge-the-foe"]},
	"dominus-foebreakers": {"id": "dominus-foebreakers", "source_id": "000001219", "name": "Dominus Foebreakers", "dp": 1, "force_dispositions": ["priority-assets"]},
	"throne-bonded-outriders": {"id": "throne-bonded-outriders", "source_id": "000001167", "name": "Throne-Bonded Outriders", "dp": 1, "force_dispositions": ["reconnaissance"]},
}

const VOTANN_DETACHMENTS := {
	"hearthband": {"id": "hearthband", "source_id": "000001001", "name": "Hearthband", "dp": 3, "force_dispositions": ["reconnaissance", "priority-assets"]},
	"needgaard-oathband": {"id": "needgaard-oathband", "source_id": "000001096", "name": "Needgaârd Oathband", "dp": 2, "force_dispositions": ["purge-the-foe"], "supported": true},
	"persecution-prospect": {"id": "persecution-prospect", "source_id": "000001097", "name": "Persecution Prospect", "dp": 2, "force_dispositions": ["disruption"]},
	"delve-assault-shift": {"id": "delve-assault-shift", "source_id": "000001098", "name": "Dêlve Assault Shift", "dp": 2, "force_dispositions": ["purge-the-foe"]},
	"brandfast-oathband": {"id": "brandfast-oathband", "source_id": "000001099", "name": "Brandfast Oathband", "dp": 2, "force_dispositions": ["take-and-hold"]},
	"hearthfyre-arsenal": {"id": "hearthfyre-arsenal", "source_id": "000001100", "name": "Hearthfyre Arsenal", "dp": 2, "force_dispositions": ["priority-assets"]},
	"mercenary-oathband": {"id": "mercenary-oathband", "source_id": "000001137", "name": "Mercenary Oathband", "dp": 2, "force_dispositions": ["take-and-hold"]},
	"armoured-trailblazers": {"id": "armoured-trailblazers", "source_id": "000001194", "name": "Armoured Trailblazers", "dp": 1, "force_dispositions": ["disruption"]},
	"farseekers": {"id": "farseekers", "source_id": "000001195", "name": "Farseekers", "dp": 1, "force_dispositions": ["reconnaissance"]},
	"hearthguard-covenant": {"id": "hearthguard-covenant", "source_id": "000001196", "name": "Hearthguard Covenant", "dp": 1, "force_dispositions": ["priority-assets"]},
}

const DRUKHARI_DETACHMENTS := DrukhariRules.DETACHMENTS
const EC_DETACHMENTS := EmperorsChildrenRules.DETACHMENTS
const GSC_DETACHMENTS := GenestealerCultsRules.DETACHMENTS
const GK_DETACHMENTS := GreyKnightsRules.DETACHMENTS
const AC_DETACHMENTS := AdeptusCustodesRules.DETACHMENTS

static func dp_allowance(category: String) -> int:
	return int(DP_ALLOWANCE.get(category, 2))

static func detachment_for(faction: String, selected_id: String = "") -> Dictionary:
	var key := selected_id.strip_edges().to_lower()
	if faction == "Space Marines":
		if key in ["", "none"]:
			key = "gladius"
		var record: Dictionary = MARINE_DETACHMENTS.get(key, {})
		if record.is_empty():
			return {}
		var result := record.duplicate(true)
		var required_chapter := ChapterRules.required_chapter_for_detachment(str(result.id))
		if not required_chapter.is_empty():
			result.required_chapter = required_chapter
		return result
	if faction == "Necrons":
		if key in ["", "none"]:
			key = "awakened-dynasty"
		return NECRON_DETACHMENTS.get(key, {}).duplicate(true)
	if faction == "Orks":
		if key in ["", "none"]:
			key = "war-horde"
		return ORK_DETACHMENTS.get(key, {}).duplicate(true)
	if faction == "Chaos Knights":
		if key in ["", "none"]:
			key = "traitoris-lance"
		return CHAOS_KNIGHTS_DETACHMENTS.get(key, {}).duplicate(true)
	if faction == "Imperial Knights":
		if key in ["", "none"]:
			key = "valourstrike-lance"
		return IMPERIAL_KNIGHTS_DETACHMENTS.get(key, {}).duplicate(true)
	if faction == "Leagues of Votann":
		if key in ["", "none"]:
			key = "needgaard-oathband"
		return VOTANN_DETACHMENTS.get(key, {}).duplicate(true)
	if faction == "Drukhari":
		if key in ["", "none"]:
			key = "skysplinter-assault"
		return DRUKHARI_DETACHMENTS.get(key, {}).duplicate(true)
	if faction == "Emperor's Children":
		if key in ["", "none"]:
			key = "mercurial-host"
		return EC_DETACHMENTS.get(key, {}).duplicate(true)
	if faction == "Genestealer Cults":
		if key in ["", "none"]:
			key = "host-of-ascension"
		return GSC_DETACHMENTS.get(key, {}).duplicate(true)
	if faction == "Grey Knights":
		if key in ["", "none"]:
			key = "brotherhood-strike"
		return GK_DETACHMENTS.get(key, {}).duplicate(true)
	if faction == "Adeptus Custodes":
		if key in ["", "none"]:
			key = "lions-of-the-emperor"
		return AC_DETACHMENTS.get(key, {}).duplicate(true)
	return {}

static func all_for_faction(faction: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var seen: Dictionary = {}
	var table: Dictionary = MARINE_DETACHMENTS if faction == "Space Marines" else (NECRON_DETACHMENTS if faction == "Necrons" else (ORK_DETACHMENTS if faction == "Orks" else (CHAOS_KNIGHTS_DETACHMENTS if faction == "Chaos Knights" else (IMPERIAL_KNIGHTS_DETACHMENTS if faction == "Imperial Knights" else (VOTANN_DETACHMENTS if faction == "Leagues of Votann" else (DRUKHARI_DETACHMENTS if faction == "Drukhari" else (EC_DETACHMENTS if faction == "Emperor's Children" else (GSC_DETACHMENTS if faction == "Genestealer Cults" else (GK_DETACHMENTS if faction == "Grey Knights" else (AC_DETACHMENTS if faction == "Adeptus Custodes" else {}))))))))))
	for key: String in table:
		var record: Dictionary = table[key]
		var canonical_id := str(record.get("id", key))
		if seen.has(canonical_id):
			continue
		seen[canonical_id] = true
		result.append(detachment_for(faction, canonical_id))
	return result

static func dp_error(detachments: Array, category: String = "incursion") -> String:
	if detachments.is_empty():
		return "Select a detachment."
	var allowance := dp_allowance(category)
	var seen: Dictionary = {}
	var total := 0
	for item: Variant in detachments:
		if not item is Dictionary or not item.get("id") is String:
			return "Invalid detachment."
		var dp_val: Variant = item.get("dp")
		if not (dp_val is int or (dp_val is float and dp_val == floor(dp_val))) or int(dp_val) < 1 or int(dp_val) > 3:
			return "Invalid detachment DP cost."
		var det_id := str(item.id)
		if seen.has(det_id):
			return "A detachment cannot be selected twice."
		seen[det_id] = true
		total += int(dp_val)
	if total > allowance and not (category == "incursion" and detachments.size() == 1 and total == 3):
		if category == "incursion":
			return "Incursion allows 2 DP, or one 3 DP detachment as the only detachment."
		return "%s allows at most %d DP (selected %d DP)." % [category.replace("_", " ").capitalize(), allowance, total]
	return ""
