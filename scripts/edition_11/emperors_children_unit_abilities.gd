extends RefCounted
## Emperor's Children datasheet unit abilities (Wahapedia 11e snapshot 20261031T053336Z).
##
## Bounded Track A layer for all 23 admitted standard Emperor's Children datasheets
## and their 44 Datasheet/Wargear/Primarch ability rows. The cross-faction CSM
## Noise Marines proxy is excluded. Every slug is owned here or by
## `emperors_children_rules.gd`; FACTION_RULES_OWNED records that split, and this
## module publishes no duplicate combat hook for the rules file's direct calls.
const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const Capabilities = preload("res://scripts/edition_11/capabilities.gd")

const ID := "emperors-children-11e-datasheet-abilities-v1"
const RULES_ID := "emperors-children-11e-mercurial-host-v1"
const SNAPSHOT := "20261031T053336Z"
const SOURCE_STATUS := "wahapedia_e11_emperors_children_20261031T053336Z_datasheet_abilities"

const DATASHEET_CAPABILITIES: Array[String] = [
	"daemonic-poisons", "daemon-primarch-of-slaanesh", "beguiling-form", "daemonic-speed",
	"enthralling-hypnosis", "perfectionists", "euphoric-strikes", "objective-defiled", "icon-of-excess",
	"excessive-assault", "lethal-obsession", "emperors-children-assault-ramp", "a-challenge-worthy-of-skill",
	"duellists-hubris", "obsessive-annunciation", "doom-siren", "warped-interference", "wracking-agonies",
	"lord-of-excess", "excessive-vigour", "ecstatic-death", "emperors-children-daemonic-destruction",
	"stimulated-by-pain", "terrifying-crescendo", "daemonic-patrons", "scuttling-horrors",
	"glutton-for-punishment", "emperors-children-airborne-predator", "emperors-children-assault-vehicle",
	"emperors-children-no-prey-can-evade", "emperors-children-monarch-of-the-hunt",
	"emperors-children-horrifying-beauty", "emperors-children-daemonic-icon",
	"emperors-children-instrument-of-chaos", "emperors-children-soporific-musk",
	"emperors-children-daemon-lord-of-slaanesh", "emperors-children-mesmerising-form",
	"emperors-children-shining-aegis", "emperors-children-unholy-speed", "emperors-children-scuttling-walker",
	"revel-in-desecration",
]

const FACTION_RULES_OWNED: Array[String] = [
	"daemonic-poisons", "daemon-primarch-of-slaanesh", "beguiling-form", "daemonic-speed",
	"perfectionists", "euphoric-strikes", "excessive-assault", "a-challenge-worthy-of-skill",
	"obsessive-annunciation", "wracking-agonies", "lord-of-excess", "stimulated-by-pain",
	"terrifying-crescendo", "daemonic-patrons", "emperors-children-monarch-of-the-hunt",
	"emperors-children-mesmerising-form", "emperors-children-shining-aegis",
	"emperors-children-scuttling-walker",
]

static func enabled(state: Dictionary) -> bool:
	return str(state.get("emperors_children", {}).get("implementation", "")) == RULES_ID

static func owner_of(capability: String) -> String:
	return "faction-rules" if capability in FACTION_RULES_OWNED else "datasheet"

static func _bucket(state: Dictionary) -> Dictionary:
	if not state.has("emperors_children") or not state.emperors_children is Dictionary:
		state.emperors_children = {}
	if not state.emperors_children.has("datasheet") or not state.emperors_children.datasheet is Dictionary:
		state.emperors_children["datasheet"] = {}
	var bucket: Dictionary = state.emperors_children.datasheet
	for key: String in ["used", "modes"]:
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

static func _below_starting_strength(state: Dictionary, squad: int) -> bool:
	var living := _living(state, squad)
	if living.is_empty():
		return false
	var starting := int(state.get("squads", {}).get(squad, {}).get("starting_strength", living.size()))
	if starting == 1 and living.size() == 1:
		return int(living[0].get("wounds", 0)) < int(living[0].get("max_wounds", 1))
	return living.size() < starting

static func _below_half_strength(state: Dictionary, squad: int) -> bool:
	var living := _living(state, squad)
	if living.is_empty():
		return false
	var starting := int(state.get("squads", {}).get(squad, {}).get("starting_strength", living.size()))
	if starting == 1 and living.size() == 1:
		var maximum := maxi(1, int(living[0].get("max_wounds", 1)))
		return int(living[0].get("wounds", 0)) * 2 < maximum
	return living.size() * 2 < starting

static func _once(state: Dictionary, key: String) -> bool:
	var used: Dictionary = _bucket(state).used
	if used.has(key):
		return false
	used[key] = true
	return true

# ---------------------------------------------------------------------------
# Objective and CP abilities
# ---------------------------------------------------------------------------

## Objective Defiled: the objective stays under your control until the opponent's
## Level of Control is greater at the end of a phase.
static func sticky_objective(state: Dictionary, player: int, squad: int, objective_id: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "tormentors"):
		return {"error": "Objective Defiled requires Tormentors."}
	if str(state.get("phase", "")) != "command":
		return {"error": "Objective Defiled is declared at the end of your Command phase."}
	_bucket(state)["sticky_%d" % objective_id] = {"player": player, "squad": squad}
	return {"ok": true, "objective": objective_id}

static func objective_defiled(state: Dictionary, objective_id: int, player: int) -> bool:
	if not enabled(state):
		return false
	var record: Variant = state.get("emperors_children", {}).get("datasheet", {}).get("sticky_%d" % objective_id, {})
	return record is Dictionary and int(record.get("player", -1)) == player

## Icon of Excess: at the end of the Shooting or Fight phase, if this unit
## destroyed one or more units, pass a Leadership test to gain 1CP.
static func resolve_icon_of_excess(state: Dictionary, player: int, squad: int, destroyed_units: int, leadership_roll: int) -> Dictionary:
	if not enabled(state):
		return {"error": "Emperor's Children rules are not enabled."}
	var has_icon := false
	for unit: Dictionary in _living(state, squad):
		if bool(unit.get("ec_icon_of_excess", false)):
			has_icon = true
			break
	if not has_icon:
		return {"error": "Icon of Excess requires its bearer."}
	if destroyed_units <= 0:
		return {"error": "Icon of Excess requires a destroyed enemy unit this phase."}
	var key := "icon-of-excess:%d:%d" % [squad, int(state.get("turn", -1))]
	if not _once(state, key):
		return {"error": "Icon of Excess has already been used this turn."}
	var passed := leadership_roll >= int(state.get("squads", {}).get(squad, {}).get("leadership", 7))
	if passed:
		state["cp"] = state.get("cp", {})
		state.cp[player] = int(state.cp.get(player, 0)) + 1
	return {"ok": true, "passed": passed, "cp": 1 if passed else 0}

# ---------------------------------------------------------------------------
# Lethal Obsession, Doom Siren, Wracking Agonies
# ---------------------------------------------------------------------------

static func set_lethal_obsession(state: Dictionary, squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "chaos-terminators"):
		return {"error": "Lethal Obsession requires Emperor's Children Chaos Terminators."}
	if str(state.get("phase", "")) != "shooting":
		return {"error": "Lethal Obsession is used after shooting."}
	_bucket(state).modes["lethal-obsession:%d" % squad] = {"target": target_squad, "turn": int(state.get("turn", -1))}
	return {"ok": true, "target": target_squad}

static func lethal_obsession_target(state: Dictionary, squad: int) -> int:
	var record: Variant = _bucket(state).modes.get("lethal-obsession:%d" % squad, {})
	if not record is Dictionary or int(record.get("turn", -1)) != int(state.get("turn", -2)):
		return -1
	return int(record.get("target", -1))

static func resolve_doom_siren(state: Dictionary, squad: int, d6_roller: Callable) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "lord-kakophonist"):
		return {"error": "Doom Siren requires a Lord Kakophonist."}
	if str(state.get("phase", "")) != "shooting":
		return {"error": "Doom Siren is used after shooting."}
	var mortals := 0
	for _i in range(3):
		if int(d6_roller.call()) >= 4:
			mortals += 1
	return {"ok": true, "mortal_wounds": mortals, "battle_shock": mortals > 0}

## Warped Interference: while leading a unit, ranged attacks against that unit
## have the Benefit of Cover.
static func warped_interference_cover(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	for unit: Dictionary in _living(state, squad):
		if _slug(unit) == "sorcerer" and str(unit.get("attachment_role", "")) in ["leader", "support"]:
			return true
	return false

# ---------------------------------------------------------------------------
# Aura and combat modifiers
# ---------------------------------------------------------------------------

## Excessive Vigour (Aura): friendly SLAANESH units within 6" that charged this
## turn improve melee AP by 1.
static func excessive_vigour_ap_bonus(state: Dictionary, squad: int) -> int:
	if not enabled(state) or not bool(state.get("squads", {}).get(squad, {}).get("charged", false)):
		return 0
	var owner := _squad_owner(state, squad)
	for unit_key: Variant in state.get("units", {}):
		var source: Dictionary = state.units[unit_key]
		if int(source.get("owner", -2)) != owner or int(source.get("wounds", 0)) <= 0:
			continue
		if _slug(source) != "daemon-prince-of-slaanesh":
			continue
		for member: Dictionary in _living(state, squad):
			if _edge(source, member) <= 6.0 + 0.001:
				return 1
	return 0

## Daemon Lord of Slaanesh (Aura): friendly Legions of Excess units within 6"
## improve melee AP by 1.
static func daemon_lord_ap_bonus(state: Dictionary, squad: int) -> int:
	if not enabled(state):
		return 0
	var owner := _squad_owner(state, squad)
	for unit_key: Variant in state.get("units", {}):
		var source: Dictionary = state.units[unit_key]
		if int(source.get("owner", -2)) != owner or int(source.get("wounds", 0)) <= 0:
			continue
		if _slug(source) != "keeper-of-secrets":
			continue
		for member: Dictionary in _living(state, squad):
			if _edge(source, member) <= 6.0 + 0.001:
				return 1
	return 0

## Mesmerising Form and Beguiling Form are applied by the rules file; the helper
## confirms the datasheet source is alive.
static func mesmerising_form_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "keeper-of-secrets")

## Shining Aegis: the bearer has a 3+ Save characteristic (rules file override).
static func shining_aegis_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "keeper-of-secrets")

## Glutton for Punishment: +1 Hit below Starting Strength, +1 Wound below Half.
static func glutton_for_punishment(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "maulerfiend"):
		return {"hit": 0, "wound": 0}
	return {"hit": 1 if _below_starting_strength(state, squad) else 0, "wound": 1 if _below_half_strength(state, squad) else 0}

## Revel in Desecration: +1 Hit against a unit not below Half-strength.
static func revel_in_desecration(state: Dictionary, squad: int, target_squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "defiler"):
		return false
	return not _below_half_strength(state, target_squad)

## Duellist's Hubris: start of the Fight phase, Fights First if not leading a unit.
static func duellists_hubris_active(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or str(state.get("phase", "")) != "fight":
		return false
	if not _squad_has_slug(state, squad, "lucius-the-eternal"):
		return false
	return not bool(state.get("squads", {}).get(squad, {}).get("attached", false))

# ---------------------------------------------------------------------------
# Reaction and once-per-battle helpers
# ---------------------------------------------------------------------------

## Ecstatic Death: on a 2+ the destroyed Daemon Prince of Slaanesh fights after
## the attacking unit's attacks.
static func ecstatic_death_returns(state: Dictionary, squad: int, roller: Callable) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "daemon-prince-of-slaanesh"):
		return false
	return clampi(int(roller.call()) if roller.is_valid() else 1, 1, 6) >= 2

## Daemonic Destruction: after a Charge move, roll one D6 per remaining wound for
## one unit in Engagement Range; each 4+ is a mortal wound, capped at 6.
static func daemonic_destruction_mortals(state: Dictionary, squad: int, roller: Callable) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "daemon-prince-of-slaanesh-with-wings"):
		return 0
	var mortals := 0
	for unit: Dictionary in _living(state, squad):
		for _i in range(maxi(0, int(unit.get("wounds", 0)))):
			if int(roller.call()) >= 4:
				mortals += 1
			if mortals >= 6:
				return 6
	return mortals

## Scuttling Horrors: opponent's Movement phase surge move of up to 6" when an
## enemy ends a move within 8".
static func scuttling_horrors_available(state: Dictionary, squad: int, enemy_squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "chaos-spawn"):
		return false
	if _squad_in_engagement(state, squad):
		return false
	return _squad_within(state, squad, enemy_squad, 8.0)

## Airborne Predator: end of a Normal move, roll two D6 (+1 each if the target can
## FLY); each 4+ inflicts D3 mortal wounds.
static func airborne_predator_mortals(state: Dictionary, squad: int, target_squad: int, d6_roller: Callable, d3_roller: Callable) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "heldrake"):
		return 0
	var bonus := 1 if _squad_has_keyword(state, target_squad, "FLY") else 0
	var mortals := 0
	for _i in range(2):
		var roll := int(d6_roller.call()) + bonus
		if roll >= 4:
			mortals += clampi(int(d3_roller.call()) if d3_roller.is_valid() else 1, 1, 3)
	return mortals

## No Prey Can Evade and Unholy Speed: re-roll Advance and Charge rolls.
static func can_reroll_advance_and_charge(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	return _squad_has_slug(state, squad, "shalaxi-helbane") or _squad_has_slug(state, squad, "seekers")

## Horrifying Beauty: start of the Fight phase, engaged enemy units must take a
## Battle-shock test (-1 if Below Half-strength).
static func horrifying_beauty_targets(state: Dictionary, player: int) -> Array:
	if not enabled(state):
		return []
	var result: Array = []
	for squad_key: Variant in state.get("squads", {}):
		var squad := int(squad_key)
		if _squad_owner(state, squad) == player or _living(state, squad).is_empty():
			continue
		for own_key: Variant in state.get("squads", {}):
			var own := int(own_key)
			if _squad_owner(state, own) != player or _living(state, own).is_empty():
				continue
			if not (_squad_has_slug(state, own, "daemonettes") or _squad_has_slug(state, own, "keeper-of-secrets")):
				continue
			if _squad_within(state, own, squad, 0.5):
				result.append(squad)
				break
	return result

static func horrifying_beauty_modifier(state: Dictionary, target_squad: int) -> int:
	return -1 if _below_half_strength(state, target_squad) else 0

## Daemonic Icon: models in the bearer's unit have Leadership 6+.
static func daemonic_icon_leadership(state: Dictionary, squad: int) -> int:
	if not enabled(state):
		return 0
	for unit: Dictionary in _living(state, squad):
		if bool(unit.get("ec_daemonic_icon", false)):
			return 6
	return 0

## Instrument of Chaos: +1 to Charge rolls for the bearer's unit.
static func instrument_of_chaos_bonus(state: Dictionary, squad: int) -> int:
	if not enabled(state):
		return 0
	for unit: Dictionary in _living(state, squad):
		if bool(unit.get("ec_instrument_of_chaos", false)):
			return 1
	return 0

## Soporific Musk: Desperate Escape tests at -1 for a Battle-shocked unit falling
## back from Fiends.
static func soporific_musk_penalty(state: Dictionary, falling_back_squad: int) -> int:
	if not enabled(state) or not _squad_has_keyword(state, falling_back_squad, "SLAANESH"):
		return 0
	if not bool(state.get("squads", {}).get(falling_back_squad, {}).get("battle_shocked", false)):
		return 0
	var owner := _squad_owner(state, falling_back_squad)
	for other_key: Variant in state.get("squads", {}):
		var other := int(other_key)
		if _squad_owner(state, other) == owner or _living(state, other).is_empty():
			continue
		if not _squad_has_slug(state, other, "fiends"):
			continue
		if _squad_within(state, falling_back_squad, other, 0.5):
			return -1
	return 0

## Scuttling Walker: can move through models and terrain, and auto-passes
## Desperate Escape tests.
static func scuttling_walker_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "defiler")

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
	_bucket(state)["modes"] = {}

static func end_turn(state: Dictionary) -> void:
	if not enabled(state):
		return
	_bucket(state)["used"] = {}
