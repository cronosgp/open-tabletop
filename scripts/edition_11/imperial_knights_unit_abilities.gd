extends RefCounted
## Imperial Knights datasheet unit abilities (Wahapedia 11e snapshot 20261031T053336Z).
##
## Bounded Track A layer for the 12 admitted standard Imperial Knights muster
## datasheets (plus Sir Hekhtur, who has no Datasheet/Wargear ability rows) and
## their 22 ability rows. Every slug in DATASHEET_CAPABILITIES is owned here or by
## `imperial_knights_rules.gd`; OWNERSHIP records the split so the two layers are
## never applied twice. The rules file keeps the combat modifiers (Bondsman,
## Ion Aegis, Titan Hunter, Thundershock, Suppression Protocols) because it is
## already called directly from attack_plan.gd / unit_abilities.gd.
const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const Secondary = preload("res://scripts/edition_11/imperial_knights_secondary_detachments.gd")
const Capabilities = preload("res://scripts/edition_11/capabilities.gd")

const ID := "imperial-knights-11e-datasheet-abilities-v1"
const SNAPSHOT := "20261031T053336Z"
const SOURCE_STATUS := "wahapedia_e11_imperial_knights_app_v1_2_20261031_datasheet_abilities"

const DATASHEET_CAPABILITIES: Array[String] = [
	"paladins-duty", "seasoned-noble", "errants-duty", "aggressive-assault",
	"wardens-duty", "thin-their-ranks", "gallants-duty", "martial-pride",
	"crusaders-duty", "punishing-salvoes", "suppression-protocols", "impetuous-glory",
	"mentor", "exemplar-of-the-code", "legendary-freeblade", "chainbreaker",
	"ion-aegis", "titan-hunter", "thundershock", "defenders-duty", "selfless-protector",
]

const OWNERSHIP := {
	"paladins-duty": "faction-rules",
	"seasoned-noble": "faction-rules",
	"errants-duty": "faction-rules",
	"aggressive-assault": "faction-rules",
	"wardens-duty": "faction-rules",
	"thin-their-ranks": "faction-rules",
	"gallants-duty": "faction-rules",
	"martial-pride": "datasheet",
	"crusaders-duty": "faction-rules",
	"punishing-salvoes": "faction-rules",
	"suppression-protocols": "faction-rules",
	"impetuous-glory": "faction-rules",
	"mentor": "faction-rules",
	"exemplar-of-the-code": "faction-rules",
	"legendary-freeblade": "faction-rules",
	"chainbreaker": "faction-rules",
	"ion-aegis": "faction-rules",
	"titan-hunter": "faction-rules",
	"thundershock": "faction-rules",
	"defenders-duty": "faction-rules",
	"selfless-protector": "faction-rules",
}

const BONDSMAN_BY_SLUG := {
	"knight-paladin": "paladins-duty",
	"knight-errant": "errants-duty",
	"knight-warden": "wardens-duty",
	"knight-gallant": "gallants-duty",
	"knight-crusader": "crusaders-duty",
	"knight-preceptor": "mentor",
	"knight-defender": "defenders-duty",
}

const MARTIAL_PRIDE_CONSOLIDATE_BONUS := 3.0

# ---------------------------------------------------------------------------
# Shared lookups
# ---------------------------------------------------------------------------

static func enabled(state: Dictionary) -> bool:
	return Secondary.enabled(state)

static func ensure_state(state: Dictionary) -> void:
	if not enabled(state):
		return
	if not state.has("imperial_knights") or not state.imperial_knights is Dictionary:
		state.imperial_knights = {}
	if not state.imperial_knights.has("datasheet") or not state.imperial_knights.datasheet is Dictionary:
		state.imperial_knights["datasheet"] = {}
	var bucket: Dictionary = state.imperial_knights.datasheet
	for key: String in ["martial_pride"]:
		if not bucket.has(key) or not bucket[key] is Dictionary:
			bucket[key] = {}

## Admit every datasheet ability for this faction once its rules module is enabled.
static func admit_all(state: Dictionary) -> void:
	if not enabled(state):
		return
	ensure_state(state)
	for capability: String in DATASHEET_CAPABILITIES:
		Capabilities.admit(state, capability, ID)

static func _slug(unit: Dictionary) -> String:
	var def_id := str(unit.get("definition_id", ""))
	return def_id.get_slice(":", 3) if def_id.count(":") >= 3 else ""

static func _has_keyword(unit: Dictionary, keyword: String) -> bool:
	var wanted := keyword.strip_edges().to_upper()
	for kw: Variant in unit.get("keywords", []):
		if str(kw).replace("\u2019", "'").strip_edges().to_upper() == wanted:
			return true
	return false

static func _living(state: Dictionary, squad: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("squad", -1)) == squad and int(unit.get("wounds", 0)) > 0:
			result.append(unit)
	return result

static func _squad_has_slug(state: Dictionary, squad: int, slug: String) -> bool:
	for unit: Dictionary in _living(state, squad):
		if _slug(unit) == slug:
			return true
	return false

static func _squad_has_keyword(state: Dictionary, squad: int, keyword: String) -> bool:
	for unit: Dictionary in _living(state, squad):
		if _has_keyword(unit, keyword):
			return true
	return false

static func _squad_owner(state: Dictionary, squad: int) -> int:
	return int(state.get("squads", {}).get(squad, {}).get("owner", -1))

static func _active_bondsman(state: Dictionary, squad: int) -> Dictionary:
	var record: Variant = state.get("imperial_knights", {}).get("bondsman", {}).get(squad, {})
	return record if record is Dictionary else {}

static func _bondsman_active(state: Dictionary, squad: int, duty_id: String) -> bool:
	return str(_active_bondsman(state, squad).get("ability", "")) == duty_id

static func _charged(state: Dictionary, squad: int) -> bool:
	return bool(state.get("squads", {}).get(squad, {}).get("charged", false))

static func _unit_radius(unit: Dictionary) -> float:
	var base: Variant = unit.get("base", {})
	if base is Dictionary and base.has("radius_inches"):
		return float(base.get("radius_inches", 1.0))
	return float(unit.get("radius", 1.0))

static func _edge(unit: Dictionary, other: Dictionary) -> float:
	return maxf(0.0, float(Vector2(unit.get("position", Vector2.ZERO)).distance_to(Vector2(other.get("position", Vector2.ZERO)))) - _unit_radius(unit) - _unit_radius(other))

static func _is_closest_enemy(state: Dictionary, owner: int, squad: int, target_squad: int) -> bool:
	var members := _living(state, squad)
	if members.is_empty() or _living(state, target_squad).is_empty():
		return false
	var best := INF
	for other_key: Variant in state.get("squads", {}):
		var other := int(other_key)
		if _squad_owner(state, other) == owner or _living(state, other).is_empty():
			continue
		for member: Dictionary in members:
			for target: Dictionary in _living(state, other):
				best = minf(best, _edge(member, target))
	if best == INF:
		return false
	for member: Dictionary in members:
		for target: Dictionary in _living(state, target_squad):
			if _edge(member, target) <= best + 0.001:
				return true
	return false

static func _target_has_keyword(state: Dictionary, target_squad: int, keyword: String) -> bool:
	return _squad_has_keyword(state, target_squad, keyword)

# ---------------------------------------------------------------------------
# Martial Pride (the only ability not already applied by the rules file)
# ---------------------------------------------------------------------------

## Martial Pride: when this unit Consolidates it can move an additional 3",
## provided it can end that move within Engagement Range of an enemy unit.
static func martial_pride_consolidate_bonus(state: Dictionary, squad: int) -> float:
	if not enabled(state) or not _squad_has_slug(state, squad, "knight-gallant"):
		return 0.0
	return MARTIAL_PRIDE_CONSOLIDATE_BONUS

static func martial_pride_available(state: Dictionary, squad: int, can_end_engaged: bool = true) -> bool:
	return martial_pride_consolidate_bonus(state, squad) > 0.0 and can_end_engaged

static func mark_martial_pride_used(state: Dictionary, squad: int) -> void:
	if not enabled(state):
		return
	ensure_state(state)
	state.imperial_knights.datasheet.martial_pride[squad] = {"turn": int(state.get("turn", -1))}

static func martial_pride_used(state: Dictionary, squad: int) -> bool:
	var record: Variant = state.get("imperial_knights", {}).get("datasheet", {}).get("martial_pride", {}).get(squad, {})
	return record is Dictionary and int(record.get("turn", -1)) == int(state.get("turn", -2))

# ---------------------------------------------------------------------------
# Named predicates for faction-rules-owned abilities
# ---------------------------------------------------------------------------

static func bondsman_duty(state: Dictionary, squad: int) -> String:
	return str(_active_bondsman(state, squad).get("ability", ""))

static func paladins_duty_active(state: Dictionary, squad: int) -> bool:
	return _bondsman_active(state, squad, "paladins-duty")

static func errants_duty_active(state: Dictionary, squad: int) -> bool:
	return _bondsman_active(state, squad, "errants-duty")

static func wardens_duty_active(state: Dictionary, squad: int) -> bool:
	return _bondsman_active(state, squad, "wardens-duty")

static func gallants_duty_active(state: Dictionary, squad: int) -> bool:
	return _bondsman_active(state, squad, "gallants-duty")

static func crusaders_duty_active(state: Dictionary, squad: int) -> bool:
	return _bondsman_active(state, squad, "crusaders-duty")

static func defenders_duty_active(state: Dictionary, squad: int) -> bool:
	return _bondsman_active(state, squad, "defenders-duty")

static func mentor_active(state: Dictionary, squad: int) -> bool:
	return _bondsman_active(state, squad, "mentor")

static func seasoned_noble_applies(state: Dictionary, squad: int, target_squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "knight-paladin"):
		return false
	return _is_closest_enemy(state, _squad_owner(state, squad), squad, target_squad)

static func aggressive_assault_applies(state: Dictionary, squad: int, target_squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "knight-errant"):
		return false
	return _is_closest_enemy(state, _squad_owner(state, squad), squad, target_squad)

static func thin_their_ranks_applies(state: Dictionary, squad: int, target_squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "knight-warden"):
		return false
	return not _target_has_keyword(state, target_squad, "MONSTER") and not _target_has_keyword(state, target_squad, "VEHICLE")

static func punishing_salvoes_applies(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "knight-crusader"):
		return false
	return str(state.get("squads", {}).get(squad, {}).get("move_type", "")) == "stationary"

static func suppression_protocols_source(state: Dictionary, model_id: int) -> bool:
	return enabled(state) and state.get("units", {}).has(model_id) and _slug(state.units[model_id]) == "armiger-helverin"

static func impetuous_glory_active(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "armiger-warglaive") and _charged(state, squad)

static func exemplar_of_the_code_quarry(state: Dictionary, model_id: int) -> int:
	return int(state.get("imperial_knights", {}).get("preceptor_quarries", {}).get(model_id, -1))

static func legendary_freeblade_available(state: Dictionary, player: int, squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "canis-rex"):
		return false
	var record: Variant = state.get("imperial_knights", {}).get("legendary_freeblade", {}).get(squad, {})
	return not (record is Dictionary and int(record.get("turn", -1)) == int(state.get("turn", -2)))

static func chainbreaker_available(state: Dictionary, player: int) -> bool:
	if not enabled(state):
		return false
	var used: Variant = state.get("imperial_knights", {}).get("used_once", {})
	return not (used is Dictionary and int(used.get("chainbreaker:%d" % player, 0)) > 0)

static func ion_aegis_grants_cover(state: Dictionary, defender_squad: int) -> bool:
	if not enabled(state) or not _squad_has_keyword(state, defender_squad, "ARMIGER"):
		return false
	var owner := _squad_owner(state, defender_squad)
	for unit_key: Variant in state.get("units", {}):
		var source: Dictionary = state.units[unit_key]
		if int(source.get("owner", -2)) != owner or int(source.get("wounds", 0)) <= 0:
			continue
		if _slug(source) not in ["knight-castellan", "knight-valiant"]:
			continue
		for member: Dictionary in _living(state, defender_squad):
			if _edge(source, member) <= 6.0 + 0.001:
				return true
	return false

static func titan_hunter_applies(state: Dictionary, model_id: int, target_squad: int) -> bool:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return false
	if _slug(state.units[model_id]) != "knight-castellan":
		return false
	return _target_has_keyword(state, target_squad, "MONSTER") or _target_has_keyword(state, target_squad, "VEHICLE")

static func thundershock_source(state: Dictionary, model_id: int) -> bool:
	return enabled(state) and state.get("units", {}).has(model_id) and _slug(state.units[model_id]) == "knight-valiant"

static func selfless_protector_source(state: Dictionary, model_id: int) -> bool:
	return enabled(state) and state.get("units", {}).has(model_id) and _slug(state.units[model_id]) == "knight-defender"

# ---------------------------------------------------------------------------
# Lifecycle
# ---------------------------------------------------------------------------

static func start_battle_round(state: Dictionary) -> void:
	if not enabled(state):
		return
	ensure_state(state)
	state.imperial_knights.datasheet.martial_pride = {}
