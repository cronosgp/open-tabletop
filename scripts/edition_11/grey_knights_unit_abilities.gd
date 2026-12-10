extends RefCounted
## Grey Knights datasheet unit abilities (Wahapedia 11e snapshot 20261031T053336Z).
##
## Bounded Track A layer for all 25 admitted standard Grey Knights datasheets and
## their 39 Datasheet/Wargear ability rows. Every slug is owned here or by
## `grey_knights_rules.gd`; FACTION_RULES_OWNED records that split, and this
## module publishes no duplicate combat hook for the rules file's direct calls.
const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const Capabilities = preload("res://scripts/edition_11/capabilities.gd")

const ID := "grey-knights-11e-datasheet-abilities-v1"
const RULES_ID := "grey-knights-11e-brotherhood-strike-v1"
const SNAPSHOT := "20261031T053336Z"
const SOURCE_STATUS := "wahapedia_e11_grey_knights_20261031T053336Z_datasheet_abilities"

const DATASHEET_CAPABILITIES: Array[String] = [
	"sanctuary", "hammer-aflame", "warrior-strategist", "might-of-titan", "grey-knights-hammerhand",
	"eye-of-judgement", "clarion-of-haste", "inspiring-exemplar", "champion-of-the-order-of-purifiers",
	"foresight", "sanctifying-ritual", "force-edge", "grey-knights-ancients-banner", "apothecarys-narthecium",
	"sanctity-of-purpose", "attuned-onslaught", "personal-teleporters", "righteous-persecution",
	"indomitable-spirit", "grey-knights-assault-ramp", "fire-focus", "truesilver-aegis", "armoured-resilience",
	"techmarine", "blessing-of-the-omnissiah", "guardians-of-the-machine", "guidance-of-the-ancients",
	"surge-of-wrath", "sanctic-hood", "haloed-in-soulfire", "zealous-path", "litanies-of-sanctity",
	"grey-knights-interceptor", "grey-knights-strafing-run",
]

const FACTION_RULES_OWNED: Array[String] = [
	"sanctuary", "hammer-aflame", "warrior-strategist", "might-of-titan", "inspiring-exemplar",
	"force-edge", "grey-knights-ancients-banner", "apothecarys-narthecium", "personal-teleporters",
	"righteous-persecution", "indomitable-spirit", "grey-knights-assault-ramp", "fire-focus",
	"armoured-resilience", "techmarine", "blessing-of-the-omnissiah", "guardians-of-the-machine",
	"guidance-of-the-ancients", "sanctic-hood", "zealous-path", "litanies-of-sanctity",
]

static func enabled(state: Dictionary) -> bool:
	return str(state.get("grey_knights", {}).get("implementation", "")) == RULES_ID

static func owner_of(capability: String) -> String:
	return "faction-rules" if capability in FACTION_RULES_OWNED else "datasheet"

static func _bucket(state: Dictionary) -> Dictionary:
	if not state.has("grey_knights") or not state.grey_knights is Dictionary:
		state.grey_knights = {}
	if not state.grey_knights.has("datasheet") or not state.grey_knights.datasheet is Dictionary:
		state.grey_knights["datasheet"] = {}
	var bucket: Dictionary = state.grey_knights.datasheet
	for key: String in ["used", "sticky"]:
		if not bucket.has(key) or not bucket[key] is Dictionary:
			bucket[key] = {}
	return bucket

static func ensure_state(state: Dictionary) -> void:
	if not enabled(state):
		return
	_bucket(state)

## Admit every datasheet ability for this faction once its rules module is enabled.
static func admit_all(state: Dictionary) -> void:
	if not enabled(state):
		return
	_bucket(state)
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

static func _leading(state: Dictionary, squad: int, slug: String) -> bool:
	if not bool(state.get("squads", {}).get(squad, {}).get("attached", false)):
		return false
	for unit: Dictionary in _living(state, squad):
		if _slug(unit) == slug and str(unit.get("attachment_role", "")) in ["leader", "support"]:
			return true
	return false

static func _unit_radius(unit: Dictionary) -> float:
	var base: Variant = unit.get("base", {})
	if base is Dictionary and base.has("radius_inches"):
		return float(base.get("radius_inches", 1.0))
	return float(unit.get("radius", 1.0))

static func _edge(unit: Dictionary, other: Dictionary) -> float:
	return maxf(0.0, float(Vector2(unit.get("position", Vector2.ZERO)).distance_to(Vector2(other.get("position", Vector2.ZERO)))) - _unit_radius(unit) - _unit_radius(other))

static func _squad_within(state: Dictionary, squad: int, target_squad: int, maximum: float) -> bool:
	for unit: Dictionary in _living(state, squad):
		for target: Dictionary in _living(state, target_squad):
			if _edge(unit, target) <= maximum + 0.001:
				return true
	return false

# ---------------------------------------------------------------------------
# Sticky objective and once-per-battle abilities
# ---------------------------------------------------------------------------

## Sanctifying Ritual (Psychic): the objective stays under your control until the
## opponent's Level of Control is greater at the end of a phase.
static func sticky_objective(state: Dictionary, player: int, squad: int, objective_id: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "strike-squad"):
		return {"error": "Sanctifying Ritual requires a Strike Squad."}
	if str(state.get("phase", "")) != "command":
		return {"error": "Sanctifying Ritual is declared at the end of your Command phase."}
	_bucket(state).sticky["objective-%d" % objective_id] = {"player": player, "squad": squad}
	return {"ok": true, "objective": objective_id}

static func objective_is_sticky(state: Dictionary, objective_id: int, player: int) -> bool:
	if not enabled(state):
		return false
	var record: Variant = state.get("grey_knights", {}).get("datasheet", {}).get("sticky", {}).get("objective-%d" % objective_id, {})
	return record is Dictionary and int(record.get("player", -1)) == player

## Champion of the Order of Purifiers (Psychic): +1 Attacks to Purifying Flame
## weapons while this model is leading a unit.
static func champion_of_purifiers_bonus(state: Dictionary, squad: int) -> int:
	return 1 if enabled(state) and _leading(state, squad, "castellan-crowe") else 0

## Truesilver Aegis (Aura): friendly Grey Knights units wholly within 6" have Feel
## No Pain 6+ against mortal wounds.
static func truesilver_aegis_applies(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	var owner := _squad_owner(state, squad)
	for unit_key: Variant in state.get("units", {}):
		var source: Dictionary = state.units[unit_key]
		if int(source.get("owner", -2)) != owner or int(source.get("wounds", 0)) <= 0:
			continue
		if _slug(source) != "grey-knights-rhino":
			continue
		for member: Dictionary in _living(state, squad):
			if _edge(source, member) <= 6.0 + 0.001:
				return true
	return false

## Haloed in Soulfire (Psychic): while leading, the unit can only be targeted by
## ranged attacks from within 18".
static func haloed_in_soulfire_range(state: Dictionary, squad: int) -> float:
	return 18.0 if enabled(state) and _leading(state, squad, "brotherhood-librarian") else 0.0

## Sanctic Hood: Feel No Pain 4+ against Psychic attacks while leading (the rules
## file exposes the Feel No Pain entry; this names the predicate).
static func sanctic_hood_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _leading(state, squad, "brotherhood-librarian")

# ---------------------------------------------------------------------------
# Combat predicates for faction-rules-owned abilities
# ---------------------------------------------------------------------------

static func hammerhand_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _leading(state, squad, "brother-captain")

static func eye_of_judgement_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "brother-captain")

static func clarion_of_haste_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _leading(state, squad, "brotherhood-champion")

static func foresight_applies(state: Dictionary, squad: int, target_squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "castellan-crowe"):
		return false
	return _squad_has_keyword(state, target_squad, "CHARACTER")

static func sanctity_of_purpose_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "purifier-squad")

static func attuned_onslaught_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "paladin-squad") and bool(state.get("squads", {}).get(squad, {}).get("charged", false))

static func surge_of_wrath_applies(state: Dictionary, squad: int, target_squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "grand-master-in-nemesis-dreadknight"):
		return false
	return _squad_has_keyword(state, target_squad, "MONSTER") or _squad_has_keyword(state, target_squad, "VEHICLE")

static func interceptor_applies(state: Dictionary, squad: int, target_squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "grey-knights-stormhawk-interceptor"):
		return false
	return _squad_has_keyword(state, target_squad, "FLY")

static func strafing_run_applies(state: Dictionary, squad: int, target_squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "grey-knights-stormtalon-gunship"):
		return false
	return not _squad_has_keyword(state, target_squad, "FLY")

static func armoured_resilience_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "stormraven-gunship")

static func techmarine_lone_operative(state: Dictionary, model_id: int) -> bool:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return false
	var unit: Dictionary = state.units[model_id]
	if _slug(unit) != "brotherhood-techmarine" or int(unit.get("wounds", 0)) <= 0:
		return false
	var owner := int(unit.get("owner", -1))
	for other_key: Variant in state.get("units", {}):
		var other: Dictionary = state.units[other_key]
		if int(other_key) == model_id or int(other.get("owner", -2)) != owner or int(other.get("wounds", 0)) <= 0:
			continue
		if _squad_has_keyword(state, int(other.get("squad", -1)), "GREY KNIGHTS") and _has_keyword(other, "VEHICLE"):
			if _edge(unit, other) <= 3.0 + 0.001:
				return true
	return false

static func _squad_in_engagement(state: Dictionary, squad: int) -> bool:
	var owner := _squad_owner(state, squad)
	for other_key: Variant in state.get("squads", {}):
		var other := int(other_key)
		if _squad_owner(state, other) == owner or _living(state, other).is_empty():
			continue
		if _squad_within(state, squad, other, 0.5):
			return true
	return false

# ---------------------------------------------------------------------------
# Lifecycle
# ---------------------------------------------------------------------------

static func start_battle_round(state: Dictionary) -> void:
	if not enabled(state):
		return
	_bucket(state)["used"] = {}

static func end_turn(state: Dictionary) -> void:
	if not enabled(state):
		return
	_bucket(state)["used"] = {}
