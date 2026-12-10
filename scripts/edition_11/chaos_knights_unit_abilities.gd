extends RefCounted
## Chaos Knights datasheet unit abilities (Wahapedia 11e snapshot 20261031T053336Z).
##
## Bounded Track A layer for all 11 admitted standard Chaos Knights datasheets and
## their 17 Datasheet/Wargear ability rows. Every slug in DATASHEET_CAPABILITIES is
## either implemented here (combat hook or explicit stateful helper) or owned by
## `chaos_knights_rules.gd`, which already wires it through direct calls from
## attack_plan.gd / unit_abilities.gd. OWNERSHIP documents that split so the two
## layers are never applied twice for the same attack.
##
## The helpers enforce living/on-board sources only; they do not claim army
## legality or full mission certification.
const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const Secondary = preload("res://scripts/edition_11/chaos_knights_secondary_detachments.gd")
const Capabilities = preload("res://scripts/edition_11/capabilities.gd")

const ID := "chaos-knights-11e-datasheet-abilities-v1"
const SNAPSHOT := "20261031T053336Z"
const SOURCE_STATUS := "wahapedia_e11_chaos_knights_app_v1_2_20261031_datasheet_abilities"

## Every admitted Chaos Knights datasheet ability slug.
const DATASHEET_CAPABILITIES: Array[String] = [
	"dread-dominion", "seething-hatred", "infernal-aegis", "bastion-of-corruption",
	"obsessive-ruthlessness", "taskmaster", "bloodlust", "frenzied-rampage",
	"chaos-knights-executioner", "stalker", "karnivore", "brigand", "huntsman",
	"vortex-terrors", "warp-storms", "methodical-destruction", "close-range-killers",
]

## Ability slug -> owning layer. "datasheet" is implemented in this module;
## "faction-rules" is already applied by chaos_knights_rules.gd and is only
## exposed here as a named predicate so the layer stays auditable.
const OWNERSHIP := {
	"dread-dominion": "datasheet",
	"seething-hatred": "datasheet",
	"infernal-aegis": "faction-rules",
	"bastion-of-corruption": "faction-rules",
	"obsessive-ruthlessness": "faction-rules",
	"taskmaster": "faction-rules",
	"bloodlust": "faction-rules",
	"frenzied-rampage": "faction-rules",
	"chaos-knights-executioner": "datasheet",
	"stalker": "faction-rules",
	"karnivore": "faction-rules",
	"brigand": "faction-rules",
	"huntsman": "faction-rules",
	"vortex-terrors": "datasheet",
	"warp-storms": "datasheet",
	"methodical-destruction": "datasheet",
	"close-range-killers": "faction-rules",
}

const WAR_DOG_AURA_RANGE := 9.0
const VORTEX_TERRORS_RANGE := 24.0
const WARP_STORMS_RANGE := 9.0
const EXECUTIONER_SHOCK_RANGE := 3.0

# ---------------------------------------------------------------------------
# Shared lookups
# ---------------------------------------------------------------------------

static func enabled(state: Dictionary) -> bool:
	return Secondary.enabled(state)

static func ensure_state(state: Dictionary) -> void:
	if not enabled(state):
		return
	if not state.has("chaos_knights") or not state.chaos_knights is Dictionary:
		state.chaos_knights = {}
	var bucket: Dictionary
	if state.chaos_knights.has("datasheet") and state.chaos_knights.datasheet is Dictionary:
		bucket = state.chaos_knights.datasheet
	else:
		bucket = {}
		state.chaos_knights["datasheet"] = bucket
	for key: String in ["vortex_terrors", "warp_storms", "victims"]:
		if not bucket.has(key) or not bucket[key] is Dictionary:
			bucket[key] = {}

## Admit every datasheet ability for this faction once its rules module is enabled.
static func admit_all(state: Dictionary) -> void:
	if not enabled(state):
		return
	ensure_state(state)
	for capability: String in DATASHEET_CAPABILITIES:
		Capabilities.admit(state, capability, ID)

static func _bucket(state: Dictionary) -> Dictionary:
	ensure_state(state)
	return state.chaos_knights.datasheet

static func _slug(unit: Dictionary) -> String:
	var def_id := str(unit.get("definition_id", ""))
	return def_id.get_slice(":", 3) if def_id.count(":") >= 3 else ""

static func _keywords(unit: Dictionary) -> Array[String]:
	var result: Array[String] = []
	for keyword: Variant in unit.get("keywords", []):
		var norm := str(keyword).replace("\u2019", "'").strip_edges().to_upper()
		if not norm.is_empty() and norm not in result:
			result.append(norm)
	return result

static func _has_keyword(unit: Dictionary, keyword: String) -> bool:
	return keyword.strip_edges().to_upper() in _keywords(unit)

static func _owner(state: Dictionary, squad: int) -> int:
	return int(state.get("squads", {}).get(squad, {}).get("owner", -1))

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

static func _unit_radius(unit: Dictionary) -> float:
	var base: Variant = unit.get("base", {})
	if base is Dictionary and base.has("radius_inches"):
		return float(base.get("radius_inches", 1.0))
	return float(unit.get("radius", 1.0))

static func _edge(unit: Dictionary, other: Dictionary) -> float:
	return maxf(0.0, float(Vector2(unit.get("position", Vector2.ZERO)).distance_to(Vector2(other.get("position", Vector2.ZERO)))) - _unit_radius(unit) - _unit_radius(other))

static func _within_squad_range(state: Dictionary, squad: int, target_squad: int, maximum: float) -> bool:
	for unit: Dictionary in _living(state, squad):
		for target: Dictionary in _living(state, target_squad):
			if _edge(unit, target) <= maximum + 0.001:
				return true
	return false

static func _aura_source_in_range(state: Dictionary, squad: int, source_slug: String, maximum: float) -> bool:
	var owner := _owner(state, squad)
	for unit_key: Variant in state.get("units", {}):
		var source: Dictionary = state.units[unit_key]
		if int(source.get("owner", -2)) != owner or int(source.get("wounds", 0)) <= 0:
			continue
		if _slug(source) != source_slug:
			continue
		for member: Dictionary in _living(state, squad):
			if _edge(source, member) <= maximum + 0.001:
				return true
	return false

static func _squad_owner_has(state: Dictionary, player: int, slug: String) -> bool:
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("owner", -2)) == player and int(unit.get("wounds", 0)) > 0 and _slug(unit) == slug:
			return true
	return false

# ---------------------------------------------------------------------------
# Combat hooks consumed by faction_registry.gd
# ---------------------------------------------------------------------------

## Dread Dominion (Aura): friendly WAR DOG models within 9" of this model gain +1
## Objective Control. This model is not a WAR DOG, so its own characteristic is
## never changed.
static func oc_bonus(state: Dictionary, model_id: int) -> int:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return 0
	var unit: Dictionary = state.units[model_id]
	if int(unit.get("wounds", 0)) <= 0 or not _has_keyword(unit, "WAR DOG"):
		return 0
	var squad := int(unit.get("squad", -1))
	if _aura_source_in_range(state, squad, "knight-despoiler", WAR_DOG_AURA_RANGE):
		return 1
	return 0

## Dread Dominion (Aura): the same friendly WAR DOG models also improve Leadership
## by 1. Exposed for the morale layer; faction_registry has no Leadership hook.
static func leadership_bonus(state: Dictionary, model_id: int) -> int:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return 0
	var unit: Dictionary = state.units[model_id]
	if int(unit.get("wounds", 0)) <= 0 or not _has_keyword(unit, "WAR DOG"):
		return 0
	return 1 if _aura_source_in_range(state, int(unit.get("squad", -1)), "knight-despoiler", WAR_DOG_AURA_RANGE) else 0

# ---------------------------------------------------------------------------
# Named predicates for faction-rules-owned abilities
# ---------------------------------------------------------------------------

## Infernal Aegis (Aura) and Bastion of Corruption are applied by
## chaos_knights_rules.gd (infernal_aegis_cover / reinforcement_denial_radius).
static func infernal_aegis_grants_cover(state: Dictionary, defender_squad: int) -> bool:
	return enabled(state) and _squad_has_keyword(state, defender_squad, "WAR DOG") and _aura_source_in_range(state, defender_squad, "knight-tyrant", 6.0)

static func bastion_of_corruption_denial(state: Dictionary, model_id: int) -> float:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return 0.0
	return 12.0 if _slug(state.units[model_id]) == "knight-tyrant" else 0.0

static func taskmaster_reroll_ones(state: Dictionary, squad: int, melee: bool) -> bool:
	return enabled(state) and not melee and _squad_has_keyword(state, squad, "WAR DOG") and _aura_source_in_range(state, squad, "knight-desecrator", WAR_DOG_AURA_RANGE)

static func frenzied_rampage_reroll_ones(state: Dictionary, squad: int, melee: bool) -> bool:
	return enabled(state) and melee and _squad_has_keyword(state, squad, "WAR DOG") and _aura_source_in_range(state, squad, "knight-rampager", WAR_DOG_AURA_RANGE)

static func bloodlust_active(state: Dictionary, squad: int, melee: bool) -> bool:
	return enabled(state) and melee and bool(state.get("squads", {}).get(squad, {}).get("charged", false)) and _squad_has_slug(state, squad, "knight-rampager")

static func obsessive_ruthlessness_active(state: Dictionary, squad: int, target_squad: int, melee: bool) -> bool:
	if not enabled(state) or melee:
		return false
	if not (_squad_has_keyword(state, target_squad, "MONSTER") or _squad_has_keyword(state, target_squad, "VEHICLE")):
		return false
	return _squad_has_slug(state, squad, "knight-desecrator")

static func stalker_wound_bonus(state: Dictionary, squad: int, target_squad: int) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "war-dog-stalker"):
		return 0
	return 1 if not _any_other_enemy_within(state, target_squad, _owner(state, squad), 6.0) else 0

static func karnivore_rerolls(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "war-dog-karnivore")

static func brigand_ignores_cover(state: Dictionary, squad: int, target_squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "war-dog-brigand") and _target_near_objective(state, target_squad)

static func huntsman_rerolls_wounds(state: Dictionary, target_squad: int) -> bool:
	return enabled(state) and (_squad_has_keyword(state, target_squad, "MONSTER") or _squad_has_keyword(state, target_squad, "VEHICLE"))

static func close_range_killers_ap_bonus(state: Dictionary, squad: int, target_squad: int) -> int:
	if not enabled(state) or not _squad_has_keyword(state, squad, "WAR DOG"):
		return 0
	if not _aura_source_in_range(state, squad, "knight-ruinator", WAR_DOG_AURA_RANGE):
		return 0
	return 1 if _is_closest_enemy(state, _owner(state, squad), squad, target_squad) else 0

# ---------------------------------------------------------------------------
# Executioner: +1 Hit and the destroyed-unit Battle-shock pulse
# ---------------------------------------------------------------------------

## Executioner is a WAR DOG datasheet ability. The +1 Hit against a unit Below
## Half-strength is applied by chaos_knights_rules.gd (hit_bonus); this helper
## owns the second sentence, which is a timing pulse after the last model of a
## destroyed unit is removed.
static func executioner_battle_shock_targets(state: Dictionary, attacker_squad: int, destroyed_squad: int) -> Array:
	if not enabled(state) or not _squad_has_slug(state, attacker_squad, "war-dog-executioner"):
		return []
	if _living(state, destroyed_squad).size() > 0:
		return []
	var owner := _owner(state, attacker_squad)
	var victims: Array = []
	for squad_key: Variant in state.get("squads", {}):
		var other := int(squad_key)
		if other == attacker_squad or _living(state, other).is_empty():
			continue
		if _owner(state, other) == owner:
			continue
		if _within_destroyed_range(state, destroyed_squad, other, EXECUTIONER_SHOCK_RANGE):
			victims.append(other)
	return victims

## Range from the position where the last model of `destroyed_squad` was removed.
static func _within_destroyed_range(state: Dictionary, destroyed_squad: int, target_squad: int, maximum: float) -> bool:
	var destroyed: Array[Dictionary] = []
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("squad", -1)) == destroyed_squad:
			destroyed.append(unit)
	for unit: Dictionary in destroyed:
		for target: Dictionary in _living(state, target_squad):
			if _edge(unit, target) <= maximum + 0.001:
				return true
	return false

static func apply_executioner_battle_shock(state: Dictionary, attacker_squad: int, destroyed_squad: int, roller: Callable = Callable()) -> Dictionary:
	var targets := executioner_battle_shock_targets(state, attacker_squad, destroyed_squad)
	if targets.is_empty():
		return {"error": "Executioner requires a War Dog Executioner and a just-destroyed enemy unit."}
	var results: Array = []
	for squad: int in targets:
		var roll := clampi(int(roller.call()) if roller.is_valid() else 1, 1, 6)
		var record: Dictionary = state.squads[squad]
		record["battle_shocked"] = roll < int(record.get("leadership", 7))
		results.append({"squad": squad, "roll": roll, "passed": not bool(record["battle_shocked"])})
	return {"ok": true, "results": results}

# ---------------------------------------------------------------------------
# Seething Hatred
# ---------------------------------------------------------------------------

## Seething Hatred: each time this model is selected to shoot or fight it may
## re-roll one Hit roll or one Wound roll. Exposed as an explicit budget so the
## attack flow can consume it exactly once per selection.
static func seething_hatred_budget(state: Dictionary, squad: int) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "knight-despoiler"):
		return 0
	return 1

static func consume_seething_hatred(state: Dictionary, squad: int) -> bool:
	if seething_hatred_budget(state, squad) <= 0:
		return false
	_bucket(state)["seething_hatred"] = {"squad": squad, "turn": int(state.get("turn", -1))}
	return true

# ---------------------------------------------------------------------------
# Psychic pulses: Vortex Terrors, Warp Storms
# ---------------------------------------------------------------------------

## Vortex Terrors (Psychic): at the start of your Shooting phase pick one visible
## enemy unit within 24"; it must take a Battle-shock test.
static func vortex_terrors_available(state: Dictionary, player: int, target_squad: int) -> String:
	if not enabled(state):
		return "Chaos Knights rules are not enabled."
	if not _squad_owner_has(state, player, "knight-abominant"):
		return "Vortex Terrors requires a Knight Abominant."
	if str(state.get("phase", "")) != "shooting":
		return "Vortex Terrors is used at the start of your Shooting phase."
	if _living(state, target_squad).is_empty() or _owner(state, target_squad) == player:
		return "Vortex Terrors requires a living enemy unit."
	if not _any_source_within(state, player, "knight-abominant", target_squad, VORTEX_TERRORS_RANGE):
		return "Vortex Terrors target must be within 24\" of the Knight Abominant."
	return ""

static func apply_vortex_terrors(state: Dictionary, player: int, target_squad: int, roller: Callable = Callable()) -> Dictionary:
	var error := vortex_terrors_available(state, player, target_squad)
	if not error.is_empty():
		return {"error": error}
	ensure_state(state)
	var roll := clampi(int(roller.call()) if roller.is_valid() else 1, 1, 6)
	var record: Dictionary = state.squads[target_squad]
	var passed := roll >= int(record.get("leadership", 7))
	record["battle_shocked"] = not passed
	_bucket(state).vortex_terrors[player] = {"squad": target_squad, "turn": int(state.get("turn", -1))}
	return {"ok": true, "roll": roll, "passed": passed}

## Warp Storms (Psychic): end of your Movement phase, roll one D6 for each enemy
## unit within 9" of one or more models with this ability; on a 3+ it suffers D3
## mortal wounds.
static func warp_storms_targets(state: Dictionary, player: int) -> Array:
	if not enabled(state) or not _squad_owner_has(state, player, "knight-abominant"):
		return []
	var result: Array = []
	for squad_key: Variant in state.get("squads", {}):
		var squad := int(squad_key)
		if _owner(state, squad) == player or _living(state, squad).is_empty():
			continue
		if _any_source_within(state, player, "knight-abominant", squad, WARP_STORMS_RANGE):
			result.append(squad)
	return result

static func resolve_warp_storms(state: Dictionary, player: int, d6_roller: Callable, d3_roller: Callable) -> Dictionary:
	var targets := warp_storms_targets(state, player)
	if targets.is_empty():
		return {"error": "Warp Storms requires a living Knight Abominant within 9\" of an enemy unit."}
	var results: Array = []
	for squad: int in targets:
		var roll := clampi(int(d6_roller.call()) if d6_roller.is_valid() else 1, 1, 6)
		var mortals := 0
		if roll >= 3:
			mortals = clampi(int(d3_roller.call()) if d3_roller.is_valid() else 1, 1, 3)
		results.append({"squad": squad, "roll": roll, "mortal_wounds": mortals})
	return {"ok": true, "results": results}

# ---------------------------------------------------------------------------
# Methodical Destruction
# ---------------------------------------------------------------------------

## Methodical Destruction: at the start of the first battle round select this
## model's victim; re-roll Wound rolls against it and re-select when it dies.
## chaos_knights_rules.gd already reads `state.chaos_knights.victims`.
static func select_victim(state: Dictionary, player: int, target_squad: int) -> Dictionary:
	if not enabled(state):
		return {"error": "Chaos Knights rules are not enabled."}
	if not _squad_owner_has(state, player, "knight-ruinator"):
		return {"error": "Methodical Destruction requires a Knight Ruinator."}
	if _living(state, target_squad).is_empty() or _owner(state, target_squad) == player:
		return {"error": "Methodical Destruction requires a living enemy unit."}
	ensure_state(state)
	if not state.chaos_knights.has("victims") or not state.chaos_knights.victims is Dictionary:
		state.chaos_knights["victims"] = {}
	state.chaos_knights.victims[player] = target_squad
	return {"ok": true, "victim": target_squad}

static func victim_for(state: Dictionary, player: int) -> int:
	return int(state.get("chaos_knights", {}).get("victims", {}).get(player, -1))

static func victim_destroyed(state: Dictionary, player: int) -> bool:
	var victim := victim_for(state, player)
	return victim >= 0 and _living(state, victim).is_empty()

static func clear_destroyed_victim(state: Dictionary, player: int) -> void:
	if victim_destroyed(state, player):
		state.chaos_knights.victims.erase(player)

# ---------------------------------------------------------------------------
# Shared geometry helpers
# ---------------------------------------------------------------------------

static func _any_source_within(state: Dictionary, player: int, source_slug: String, target_squad: int, maximum: float) -> bool:
	for unit_key: Variant in state.get("units", {}):
		var source: Dictionary = state.units[unit_key]
		if int(source.get("owner", -2)) != player or int(source.get("wounds", 0)) <= 0:
			continue
		if _slug(source) != source_slug:
			continue
		for target: Dictionary in _living(state, target_squad):
			if _edge(source, target) <= maximum + 0.001:
				return true
	return false

static func _any_other_enemy_within(state: Dictionary, target_squad: int, owner: int, maximum: float) -> bool:
	for squad_key: Variant in state.get("squads", {}):
		var squad := int(squad_key)
		if squad == target_squad or _owner(state, squad) == owner or _living(state, squad).is_empty():
			continue
		if _within_squad_range(state, target_squad, squad, maximum):
			return true
	return false

static func _target_near_objective(state: Dictionary, target_squad: int) -> bool:
	for objective: Variant in _objectives(state):
		if not objective is Dictionary:
			continue
		var position: Variant = objective.get("position", null)
		if position == null:
			continue
		var radius := float(objective.get("radius", 3.0))
		for target: Dictionary in _living(state, target_squad):
			if Vector2(target.get("position", Vector2.ZERO)).distance_to(Vector2(position)) <= radius + _unit_radius(target) + 0.001:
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

static func _is_closest_enemy(state: Dictionary, owner: int, squad: int, target_squad: int) -> bool:
	var best := INF
	var members := _living(state, squad)
	if members.is_empty() or _living(state, target_squad).is_empty():
		return false
	for other_key: Variant in state.get("squads", {}):
		var other := int(other_key)
		if _owner(state, other) == owner or _living(state, other).is_empty():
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

# ---------------------------------------------------------------------------
# Lifecycle
# ---------------------------------------------------------------------------

static func start_battle_round(state: Dictionary) -> void:
	if not enabled(state):
		return
	ensure_state(state)
	_bucket(state).vortex_terrors = {}
	_bucket(state).warp_storms = {}
	_bucket(state)["seething_hatred"] = {}

static func end_turn(state: Dictionary) -> void:
	if not enabled(state):
		return
	ensure_state(state)
	_bucket(state)["seething_hatred"] = {}
