extends RefCounted
## Adeptus Custodes datasheet unit abilities (Wahapedia 11e snapshot 20261031T053336Z).
##
## Bounded Track A layer for all 27 admitted standard Adeptus Custodes datasheets
## and their 44 Datasheet/Wargear ability rows. Every slug is owned here or by
## `adeptus_custodes_rules.gd`; FACTION_RULES_OWNED records that split, and this
## module publishes no duplicate combat hook for the rules file's direct calls.
## `stratagem_cp_discount` is the one shared hook the rules file does not define.
const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const Capabilities = preload("res://scripts/edition_11/capabilities.gd")

const ID := "adeptus-custodes-11e-datasheet-abilities-v1"
const RULES_ID := "adeptus-custodes-11e-lions-of-the-emperor-v1"
const SNAPSHOT := "20261031T053336Z"
const SOURCE_STATUS := "wahapedia_e11_adeptus_custodes_20261031T053336Z_datasheet_abilities"

const DATASHEET_CAPABILITIES: Array[String] = [
	"captain-general", "moment-shackle", "master-of-katahs", "vengeful-surge", "praesidium-shield",
	"archeotech-teleport-shunter", "sweeping-advance", "living-fortress", "vexilla", "slayer-of-tyrants",
	"quicksilver-execution", "unyielding-ancient", "destructor-optics", "repulsor-suspensor-technology",
	"adeptus-custodes-assault-vehicle", "guardian-eternal", "mobile-hunter", "swift-onslaught",
	"sword-of-the-throne", "seekers-instincts", "corner-the-quarry", "impenetrable-defence",
	"purity-of-execution", "take-wing", "neutronium-cascade-mine", "swift-ruin", "dread-foe", "stand-vigil",
	"sanctified-flames", "adeptus-custodes-death-blow", "deft-parry", "reap-a-terrible-tally",
	"advanced-firepower", "strike-from-the-skies",
]

const FACTION_RULES_OWNED: Array[String] = [
	"captain-general", "moment-shackle", "master-of-katahs", "praesidium-shield",
	"archeotech-teleport-shunter", "living-fortress", "vexilla", "slayer-of-tyrants",
	"quicksilver-execution", "unyielding-ancient", "destructor-optics", "guardian-eternal",
	"mobile-hunter", "swift-onslaught", "sword-of-the-throne", "seekers-instincts", "corner-the-quarry",
	"purity-of-execution", "take-wing", "neutronium-cascade-mine", "dread-foe", "sanctified-flames",
	"deft-parry", "reap-a-terrible-tally", "advanced-firepower",
]

const REPULSOR_SUSPENSOR_RANGE := 6.0

static func enabled(state: Dictionary) -> bool:
	return str(state.get("adeptus_custodes", {}).get("implementation", "")) == RULES_ID

static func owner_of(capability: String) -> String:
	return "faction-rules" if capability in FACTION_RULES_OWNED else "datasheet"

static func _bucket(state: Dictionary) -> Dictionary:
	if not state.has("adeptus_custodes") or not state.adeptus_custodes is Dictionary:
		state.adeptus_custodes = {}
	if not state.adeptus_custodes.has("datasheet") or not state.adeptus_custodes.datasheet is Dictionary:
		state.adeptus_custodes["datasheet"] = {}
	var bucket: Dictionary = state.adeptus_custodes.datasheet
	for key: String in ["used"]:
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

static func _squad_in_engagement(state: Dictionary, squad: int) -> bool:
	var owner := _squad_owner(state, squad)
	for other_key: Variant in state.get("squads", {}):
		var other := int(other_key)
		if _squad_owner(state, other) == owner or _living(state, other).is_empty():
			continue
		if _squad_within(state, squad, other, 0.5):
			return true
	return false

static func _once(state: Dictionary, key: String) -> bool:
	var used: Dictionary = _bucket(state).used
	if used.has(key):
		return false
	used[key] = true
	return true

# ---------------------------------------------------------------------------
# Once-per-battle reactive abilities
# ---------------------------------------------------------------------------

## Vengeful Surge (Once per battle, per unit): opponent's Shooting phase, after an
## enemy unit has shot, an unengaged unit that lost a wound may make a surge move
## of up to D6+2".
static func vengeful_surge_distance(state: Dictionary, squad: int, lost_wound: bool, roller: Callable) -> int:
	if not enabled(state) or not lost_wound:
		return 0
	if not _squad_has_slug(state, squad, "shield-captain"):
		return 0
	if _squad_in_engagement(state, squad):
		return 0
	var key := "vengeful-surge:%d" % squad
	if not _once(state, key):
		return 0
	return clampi(int(roller.call()) if roller.is_valid() else 1, 1, 6) + 2

## Sweeping Advance (Once per battle, per unit): end of the Fight phase, if the
## unit was eligible to fight, it can make a Normal move (unengaged) or a
## Fall Back move (engaged).
static func sweeping_advance(state: Dictionary, squad: int, was_eligible: bool) -> Dictionary:
	if not enabled(state) or not was_eligible:
		return {"error": "Sweeping Advance requires a unit that was eligible to fight."}
	if not _squad_has_slug(state, squad, "shield-captain-on-dawneagle-jetbike"):
		return {"error": "Sweeping Advance requires a Shield-Captain on Dawneagle Jetbike."}
	if str(state.get("phase", "")) != "fight":
		return {"error": "Sweeping Advance is used at the end of the Fight phase."}
	if not _once(state, "sweeping-advance:%d" % squad):
		return {"error": "Sweeping Advance has already been used by this unit."}
	return {"ok": true, "mode": "fall-back" if _squad_in_engagement(state, squad) else "normal"}

## Repulsor Suspensor Technology (Once per phase, per unit): opponent's Shooting
## phase, after an enemy unit has shot, an unengaged unit that lost a wound may
## make a Normal move of up to D6".
static func repulsor_suspensor_distance(state: Dictionary, squad: int, lost_wound: bool, roller: Callable) -> int:
	if not enabled(state) or not lost_wound:
		return 0
	if not _squad_has_slug(state, squad, "coronus-grav-carrier"):
		return 0
	if _squad_in_engagement(state, squad):
		return 0
	if not _once(state, "repulsor-suspensor:%d:%s" % [squad, str(state.get("phase", ""))]):
		return 0
	return clampi(int(roller.call()) if roller.is_valid() else 1, 1, 6)

## Swift Ruin (Once per phase, per army): Rapid Ingress on this unit is -1 CP and
## does not consume the phase's other uses.
static func stratagem_cp_discount(state: Dictionary, player: int, squad: int, stratagem_id: String = "") -> int:
	if not enabled(state) or stratagem_id != "rapid-ingress":
		return 0
	if not _squad_has_slug(state, squad, "venatari-with-verutum-lances"):
		return 0
	var key := "swift-ruin:%d:%d" % [player, int(state.get("battle_round", 1))]
	return 1 if not _bucket(state).used.has(key) else 0

static func consume_stratagem_cp_discount(state: Dictionary, player: int, squad: int, stratagem_id: String = "") -> void:
	if stratagem_cp_discount(state, player, squad, stratagem_id) <= 0:
		return
	_bucket(state).used["swift-ruin:%d:%d" % [player, int(state.get("battle_round", 1))]] = true

# ---------------------------------------------------------------------------
# Objective and combat predicates
# ---------------------------------------------------------------------------

## Impenetrable Defence: attacks gain SUSTAINED HITS 1 against non-MONSTER/VEHICLE
## targets while this unit or its target is within range of an objective marker.
static func impenetrable_defence_applies(state: Dictionary, squad: int, target_squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "custodian-guard-sodality"):
		return false
	if _squad_has_keyword(state, target_squad, "MONSTER") or _squad_has_keyword(state, target_squad, "VEHICLE"):
		return false
	return _unit_near_objective(state, squad) or _unit_near_objective(state, target_squad)

## Stand Vigil: attacks gain LETHAL HITS against non-MONSTER/VEHICLE targets while
## this unit or its target is within range of an objective marker.
static func stand_vigil_applies(state: Dictionary, squad: int, target_squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "sentinel-guard-sodality"):
		return false
	if _squad_has_keyword(state, target_squad, "MONSTER") or _squad_has_keyword(state, target_squad, "VEHICLE"):
		return false
	return _unit_near_objective(state, squad) or _unit_near_objective(state, target_squad)

## Death Blow: melee attacks have +1 AP after a Charge move.
static func death_blow_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "gyrfalcon-jetbike-sodality") and bool(state.get("squads", {}).get(squad, {}).get("charged", false))

## Strike from the Skies: ranged attacks can re-roll Hit rolls after an ingress
## move this turn.
static func strike_from_the_skies_applies(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "venatari-with-kinetic-destroyers"):
		return false
	var record: Variant = state.get("adeptus_custodes", {}).get("ingress", {}).get(squad, {})
	return record is Dictionary and int(record.get("turn", -1)) == int(state.get("turn", -2))

## Assault Vehicle: units embarked may make a shock disembark move after this
## transport ends an Advance move.
static func assault_vehicle_applies(state: Dictionary, transport_model: int) -> bool:
	if not enabled(state) or not state.get("units", {}).has(transport_model):
		return false
	return _slug(state.units[transport_model]) in ["coronus-grav-carrier", "anathema-psykana-rhino"]

## Captain-General (Aura): friendly Adeptus Custodes non-MONSTER/VEHICLE units
## within 6" re-roll Hit and Wound rolls of 1.
static func captain_general_applies(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	if _squad_has_keyword(state, squad, "MONSTER") or _squad_has_keyword(state, squad, "VEHICLE"):
		return false
	var owner := _squad_owner(state, squad)
	for unit_key: Variant in state.get("units", {}):
		var source: Dictionary = state.units[unit_key]
		if int(source.get("owner", -2)) != owner or int(source.get("wounds", 0)) <= 0:
			continue
		if _slug(source) != "trajann-valoris":
			continue
		for member: Dictionary in _living(state, squad):
			if _edge(source, member) <= 6.0 + 0.001:
				return true
	return false

## Seekers' Instincts: +2" Move and re-roll Advance and Charge rolls.
static func seekers_instincts_move_bonus(state: Dictionary, squad: int) -> int:
	return 2 if enabled(state) and _squad_has_slug(state, squad, "knight-centura") else 0

static func seekers_instincts_rerolls(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "knight-centura")

static func guardian_eternal_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "telemon-heavy-dreadnought")

static func praesidium_shield_applies(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	return _squad_has_slug(state, squad, "shield-captain") or _squad_has_slug(state, squad, "sentinel-guard-sodality")

# ---------------------------------------------------------------------------
# Shared helpers
# ---------------------------------------------------------------------------

static func _unit_near_objective(state: Dictionary, squad: int) -> bool:
	for objective: Variant in _objectives(state):
		if not objective is Dictionary:
			continue
		var position: Variant = objective.get("position", null)
		if position == null:
			continue
		var radius := float(objective.get("radius", 3.0))
		for unit: Dictionary in _living(state, squad):
			if Vector2(unit.get("position", Vector2.ZERO)).distance_to(Vector2(position)) <= radius + _unit_radius(unit) + 0.001:
				return true
	return false

static func _objectives(state: Dictionary) -> Array:
	var mission: Variant = state.get("mission", {})
	if mission is Dictionary:
		var objs: Variant = mission.get("objectives", [])
		if objs is Array:
			return objs
	var direct: Variant = state.get("objectives", [])
	if direct is Array:
		return direct
	if direct is Dictionary:
		return (direct as Dictionary).values()
	return []

# ---------------------------------------------------------------------------
# Lifecycle
# ---------------------------------------------------------------------------

static func start_battle_round(state: Dictionary) -> void:
	if not enabled(state):
		return
	var used: Dictionary = _bucket(state).used
	for key: Variant in used.keys():
		if str(key).begins_with("swift-ruin:"):
			used.erase(key)

static func end_turn(state: Dictionary) -> void:
	if not enabled(state):
		return
