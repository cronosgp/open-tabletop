extends RefCounted
## Imperial Knights secondary detachment: Spearhead-At-Arms (000001109, DP 2, Reconnaissance).
## Transcribed from verified local Wahapedia 11e CSVs (20261021T130623Z).

const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const Terrain = preload("res://scripts/edition_11/terrain.gd")
const DetachmentStateScript = preload("res://scripts/edition_11/detachment_state.gd")

const DETACHMENT_ID := "spearhead-at-arms"
const SOURCE_DETACHMENT_ID := "000001109"
const ABILITY_ID := "000010505"
const ABILITY_NAME := "Knightly Teachings"

const DETACHMENT_META := {
	"id": DETACHMENT_ID,
	"source_id": SOURCE_DETACHMENT_ID,
	"name": "Spearhead-At-Arms",
	"dp": 2,
	"force_dispositions": ["reconnaissance"],
	"ability_id": ABILITY_ID,
	"ability_name": ABILITY_NAME,
	"supported": true,
}

const ENHANCEMENTS := {
	"mentors-pride": {"name": "Mentor's Pride", "cost": 20, "source_id": "000010506002", "detachment": DETACHMENT_ID},
	"fables-of-nightmare": {"name": "Fables of Nightmare", "cost": 10, "source_id": "000010506003", "detachment": DETACHMENT_ID},
	"tales-of-heroism": {"name": "Tales of Heroism", "cost": 10, "source_id": "000010506004", "detachment": DETACHMENT_ID},
	"martial-tuition": {"name": "Martial Tuition", "cost": 15, "source_id": "000010506005", "detachment": DETACHMENT_ID},
}

const STRATAGEMS := {
	"virtue-of-courage": {"name": "VIRTUE OF COURAGE", "cost": 1, "phase": "fight", "source_id": "000010507002", "detachment": DETACHMENT_ID},
	"exemplars-wisdom": {"name": "EXEMPLAR'S WISDOM", "cost": 1, "phase": "shooting", "source_id": "000010507003", "detachment": DETACHMENT_ID},
	"mantle-of-the-mentor": {"name": "MANTLE OF THE MENTOR", "cost": 1, "phase": "shooting", "source_id": "000010507004", "detachment": DETACHMENT_ID},
	"thin-their-ranks": {"name": "THIN THEIR RANKS", "cost": 1, "phase": "shooting", "source_id": "000010507005", "detachment": DETACHMENT_ID},
	"let-duty-be-your-shield": {"name": "LET DUTY BE YOUR SHIELD", "cost": 1, "phase": "shooting", "source_id": "000010507006", "detachment": DETACHMENT_ID},
	"squires-of-the-hunt": {"name": "SQUIRES OF THE HUNT", "cost": 1, "phase": "fight", "source_id": "000010507007", "detachment": DETACHMENT_ID},
}

static func is_spearhead_at_arms(state: Dictionary, player: int) -> bool:
	var doc_raw: Variant = state.get("combat_doctrines", null)
	var doc_det: Variant = null
	if doc_raw is Dictionary:
		var doc_dict: Dictionary = doc_raw
		var doc_dets: Variant = doc_dict.get("detachments", null)
		if doc_dets is Dictionary:
			var doc_dets_dict: Dictionary = doc_dets
			doc_det = doc_dets_dict.get(player, null)
	if DetachmentStateScript.has_detachment(state, player, DETACHMENT_ID, doc_det):
		return true
	var sa_raw: Variant = state.get("spearhead_at_arms", null)
	if sa_raw is Dictionary:
		var sa_dict: Dictionary = sa_raw
		var owners_val: Variant = sa_dict.get("owners", null)
		if owners_val is Array:
			var owners_arr: Array = owners_val
			return player in owners_arr
	return false

static func enable(state: Dictionary, owner_detachments: Dictionary) -> void:
	if not state.has("detachments") or not state.detachments is Dictionary:
		state.detachments = {}
	var owners: Array[int] = []
	for raw_owner: Variant in owner_detachments:
		var owner := int(raw_owner)
		var owner_ids: Array[String] = DetachmentStateScript.normalize_ids(owner_detachments[raw_owner])
		if DETACHMENT_ID in owner_ids or DetachmentStateScript.has_detachment(state, owner, DETACHMENT_ID):
			if owner_ids.size() > 1:
				DetachmentStateScript.register_owner_detachments(state, owner, owner_ids)
			if str(state.detachments.get(owner, "")).is_empty() or DetachmentStateScript.owner_detachments(state, owner).size() <= 1:
				state.detachments[owner] = DETACHMENT_ID
			if owner not in owners:
				owners.append(owner)
	state.spearhead_at_arms = {"owners": owners, "used_bondsman_turn": {}}

static func roster_keywords(keywords: Array, detachment_id: String) -> Array:
	var out := keywords.duplicate()
	if detachment_id == DETACHMENT_ID and "ARMIGER" in str(keywords).to_upper() and "BATTLELINE" not in str(keywords).to_upper():
		out.append("BATTLELINE")
	return out

static func enhancement_allowed_for_unit(enhancement_id: String, _identity: String, keywords: Array) -> bool:
	if not ENHANCEMENTS.has(enhancement_id):
		return false
	var upper := str(keywords).to_upper()
	return "IMPERIAL KNIGHTS" in upper and "CHARACTER" in upper and "EPIC HERO" not in upper

static func bondsman_range(state: Dictionary, player: int, is_honoured: bool) -> float:
	if not is_spearhead_at_arms(state, player):
		return 12.0
	return 15.0 if is_honoured else 12.0

static func max_bondsman_targets(state: Dictionary, player: int) -> int:
	return 3 if is_spearhead_at_arms(state, player) else 1

static func _has_keyword(unit: Dictionary, wanted: String) -> bool:
	for kw: Variant in unit.get("keywords", []):
		if str(kw).strip_edges().to_upper() == wanted.to_upper():
			return true
	return false

static func select_bondsman_targets(state: Dictionary, source_model: int, target_squads: Array, is_honoured: bool, bondsman_by_slug: Dictionary) -> Dictionary:
	if not state.get("units", {}).has(source_model):
		return {"error": "Invalid Bondsman source model."}
	var source: Dictionary = state.units[source_model]
	var owner := int(source.get("owner", -1))
	if not is_spearhead_at_arms(state, owner):
		return {"error": "Multi-target Bondsman selection requires the Spearhead-At-Arms detachment."}
	var slug := str(source.get("definition_id", "")).get_slice(":", 3)
	var ability_id := str(bondsman_by_slug.get(slug, ""))
	if ability_id.is_empty():
		return {"error": "This Knight does not have a Bondsman ability."}
	var current_turn := int(state.get("turn", 1))
	var used_map: Dictionary = state.get("spearhead_at_arms", {}).get("used_bondsman_turn", {}).get(owner, {})
	if used_map.has(ability_id) and int(used_map[ability_id]) == current_turn:
		return {"error": "Another model from your army has already used this Bondsman ability this turn."}
	if target_squads.is_empty() or target_squads.size() > 3:
		return {"error": "Knightly Teachings targets between 1 and 3 friendly Armiger units."}
	var rng := bondsman_range(state, owner, is_honoured)
	if not state.has("imperial_knights"): state.imperial_knights = {}
	if not state.imperial_knights.has("bondsman"): state.imperial_knights.bondsman = {}
	var seen_squads: Dictionary = {}
	for raw_sq: Variant in target_squads:
		var sq := int(raw_sq)
		if seen_squads.has(sq):
			return {"error": "Duplicate Armiger target in Knightly Teachings selection."}
		seen_squads[sq] = true
		if not state.get("squads", {}).has(sq) or int(state.squads[sq].get("owner", -2)) != owner:
			return {"error": "Knightly Teachings targets must be friendly units."}
		var alive := Geometry.alive(state, sq)
		var is_armiger := false
		for m_id: int in alive:
			if _has_keyword(state.units[m_id], "ARMIGER"):
				is_armiger = true
				break
		if not is_armiger:
			return {"error": "Knightly Teachings can only target ARMIGER units."}
		if Geometry.distance_to_target(state, source, sq) > rng + Terrain.EPSILON:
			return {"error": "Target Armiger is outside %.0f inches." % rng}
		var existing: Variant = state.imperial_knights.bondsman.get(sq, {})
		if existing is Dictionary and int(existing.get("turn", -1)) == current_turn:
			return {"error": "One of the selected Armigers is already affected by a Bondsman ability this turn."}
	for sq: int in seen_squads.keys():
		state.imperial_knights.bondsman[sq] = {
			"ability": ability_id,
			"source_model": source_model,
			"owner": owner,
			"turn": current_turn,
		}
	if not state.has("spearhead_at_arms"): state.spearhead_at_arms = {}
	if not state.spearhead_at_arms.has("used_bondsman_turn"): state.spearhead_at_arms.used_bondsman_turn = {}
	if not state.spearhead_at_arms.used_bondsman_turn.has(owner): state.spearhead_at_arms.used_bondsman_turn[owner] = {}
	state.spearhead_at_arms.used_bondsman_turn[owner][ability_id] = current_turn
	return {"error": "", "ability": ability_id, "target_squads": seen_squads.keys()}

static func armiger_has_bonded_enhancement(state: Dictionary, armiger_squad: int, enhancement_id: String) -> bool:
	var rec: Variant = state.get("imperial_knights", {}).get("bondsman", {}).get(armiger_squad, {})
	if not rec is Dictionary or int(rec.get("turn", -1)) != int(state.get("turn", -2)):
		return false
	var source_model := int(rec.get("source_model", -1))
	if not state.get("units", {}).has(source_model):
		return false
	var bearer: Dictionary = state.units[source_model]
	if str(bearer.get("enhancement", bearer.get("enhancement_id", ""))) != enhancement_id:
		return false
	var affected := 0
	for sq_id: Variant in state.imperial_knights.bondsman:
		var other: Variant = state.imperial_knights.bondsman[sq_id]
		if other is Dictionary and int(other.get("source_model", -1)) == source_model and int(other.get("turn", -1)) == int(state.get("turn", -2)):
			affected += Geometry.alive(state, int(sq_id)).size()
	return affected >= 2
