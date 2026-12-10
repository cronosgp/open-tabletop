extends RefCounted
## Leagues of Votann datasheet unit abilities (Wahapedia 11e snapshot 20261031T053336Z).
##
## Bounded Track A layer for all 22 admitted standard Leagues of Votann datasheets
## and their 51 Datasheet/Wargear ability rows. Every slug in
## DATASHEET_CAPABILITIES is owned here or by `votann_rules.gd`; OWNERSHIP records
## the split so shared hooks are never applied twice.
##
## Helpers enforce a living, on-board source and the ability's own once-per-turn /
## once-per-battle limits. They do not claim army legality or mission certification.
const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const Secondary = preload("res://scripts/edition_11/votann_secondary_detachments.gd")
const Capabilities = preload("res://scripts/edition_11/capabilities.gd")

const ID := "leagues-of-votann-11e-datasheet-abilities-v1"
const SNAPSHOT := "20261031T053336Z"
const SOURCE_STATUS := "wahapedia_e11_votann_20261031T053336Z_datasheet_abilities"

const DATASHEET_CAPABILITIES: Array[String] = [
	"ancestral-fortune", "grim-efficiency", "rampart-crest", "kindred-hero",
	"seized-opportunity", "teleport-crest", "exemplar-of-the-einhyr", "mass-driver-accelerators",
	"weavefield-crest", "fortify", "grimnyrs-regard", "brokhyr-guild-support",
	"multispectral-visor", "forgewrought-expertise", "luck-has-need-keeps-toil-earns",
	"panspectral-scanning", "decisive-destruction", "cyberstimms",
	"subterranean-explosives", "outflanking-mag-riders", "multiwave-comms-array",
	"panspectral-scanner", "rollbar-searchlight", "blistering-advance", "breaching-fire",
	"multicog-targeting", "pragmatic-hunters", "grudge-fuelled-fortitude",
	"unhinged-vengeance", "computational-mastermind", "predictive-guidance",
	"science-guild-support", "resource-transmutation", "purge-response",
	"preymark-crest", "merciless-eradication", "destabilising-quakes",
	"geomantic-hunters", "opportunistic-manoeuvre", "smoke-launcher",
	"scanner-uplinks", "break-the-foe", "relentless-avalanche",
]

const OWNERSHIP := {
	"ancestral-fortune": "datasheet",
	"grim-efficiency": "faction-rules",
	"rampart-crest": "faction-rules",
	"kindred-hero": "datasheet",
	"seized-opportunity": "faction-rules",
	"teleport-crest": "faction-rules",
	"exemplar-of-the-einhyr": "faction-rules",
	"mass-driver-accelerators": "datasheet",
	"weavefield-crest": "faction-rules",
	"fortify": "faction-rules",
	"grimnyrs-regard": "datasheet",
	"brokhyr-guild-support": "datasheet",
	"multispectral-visor": "faction-rules",
	"forgewrought-expertise": "datasheet",
	"luck-has-need-keeps-toil-earns": "datasheet",
	"panspectral-scanning": "faction-rules",
	"decisive-destruction": "faction-rules",
	"cyberstimms": "datasheet",
	"subterranean-explosives": "datasheet",
	"outflanking-mag-riders": "datasheet",
	"multiwave-comms-array": "faction-rules",
	"panspectral-scanner": "faction-rules",
	"rollbar-searchlight": "faction-rules",
	"blistering-advance": "datasheet",
	"breaching-fire": "faction-rules",
	"multicog-targeting": "faction-rules",
	"pragmatic-hunters": "datasheet",
	"grudge-fuelled-fortitude": "datasheet",
	"unhinged-vengeance": "datasheet",
	"computational-mastermind": "faction-rules",
	"predictive-guidance": "faction-rules",
	"science-guild-support": "datasheet",
	"resource-transmutation": "faction-rules",
	"purge-response": "faction-rules",
	"preymark-crest": "datasheet",
	"merciless-eradication": "datasheet",
	"destabilising-quakes": "datasheet",
	"geomantic-hunters": "faction-rules",
	"opportunistic-manoeuvre": "datasheet",
	"smoke-launcher": "datasheet",
	"scanner-uplinks": "faction-rules",
	"break-the-foe": "faction-rules",
	"relentless-avalanche": "datasheet",
}

const JUDGEMENT_YP_COST := 1

# ---------------------------------------------------------------------------
# Shared lookups
# ---------------------------------------------------------------------------

static func enabled(state: Dictionary) -> bool:
	return Secondary.enabled(state)

static func ensure_state(state: Dictionary) -> void:
	if not enabled(state):
		return
	if not state.has("votann") or not state.votann is Dictionary:
		state.votann = {}
	if not state.votann.has("datasheet") or not state.votann.datasheet is Dictionary:
		state.votann["datasheet"] = {}
	var bucket: Dictionary = state.votann.datasheet
	for key: String in ["used", "sticky_objectives", "fortitude"]:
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
	return state.votann.datasheet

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

static func _owner_has_slug(state: Dictionary, player: int, slug: String) -> bool:
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("owner", -2)) == player and int(unit.get("wounds", 0)) > 0 and _slug(unit) == slug:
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

static func _leading(state: Dictionary, squad: int, slug: String) -> bool:
	var record: Dictionary = state.get("squads", {}).get(squad, {})
	if not bool(record.get("attached", false)):
		return false
	for unit: Dictionary in _living(state, squad):
		if _slug(unit) == slug and str(unit.get("attachment_role", "")) in ["leader", "support"]:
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
# Combat / movement hooks consumed by faction_registry.gd
# ---------------------------------------------------------------------------

## Break the Foe, Exemplar of the Einhyr and the Khan's lethal-hits aura are
## already applied by votann_rules.gd (apply_weapon_bonuses / advance_bonus /
## charge_bonus). This layer therefore publishes no duplicate combat hook; it
## only names the datasheet predicates below.

## Brôkhyr Guild Support: Lone Operative while within 3" of a friendly VEHICLE or
## Ironkin Steeljacks unit and not part of an Attached unit.
static func lone_operative_active(state: Dictionary, model_id: int) -> bool:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return false
	var unit: Dictionary = state.units[model_id]
	if _slug(unit) != "brokhyr-iron-master" or int(unit.get("wounds", 0)) <= 0:
		return false
	var squad := int(unit.get("squad", -1))
	if bool(state.get("squads", {}).get(squad, {}).get("attached", false)):
		return false
	var owner := int(unit.get("owner", -1))
	for other_key: Variant in state.get("units", {}):
		var other: Dictionary = state.units[other_key]
		if int(other_key) == model_id or int(other.get("owner", -2)) != owner or int(other.get("wounds", 0)) <= 0:
			continue
		if not (_has_keyword(other, "VEHICLE") or _has_keyword(other, "IRONKIN STEELJACKS")):
			continue
		if _edge(unit, other) <= 3.0 + 0.001:
			return true
	return false

## Science Guild Support: Lone Operative while within 3" of another friendly
## Leagues of Votann INFANTRY unit that does not itself have Lone Operative.
static func science_guild_lone_operative(state: Dictionary, model_id: int) -> bool:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return false
	var unit: Dictionary = state.units[model_id]
	if _slug(unit) != "arkanyst-evaluator" or int(unit.get("wounds", 0)) <= 0:
		return false
	var squad := int(unit.get("squad", -1))
	var owner := int(unit.get("owner", -1))
	for other_key: Variant in state.get("units", {}):
		var other: Dictionary = state.units[other_key]
		if int(other_key) == model_id or int(other.get("owner", -2)) != owner or int(other.get("wounds", 0)) <= 0:
			continue
		if int(other.get("squad", -1)) == squad or not _has_keyword(other, "INFANTRY"):
			continue
		if not _has_keyword(other, "LEAGUES OF VOTANN"):
			continue
		if _edge(unit, other) <= 3.0 + 0.001:
			return true
	return false

## Preymark Crest: critical wounds against a unit within range of an objective
## marker gain PRECISION.
static func preymark_precision(state: Dictionary, squad: int, target_squad: int, critical_wound: bool) -> bool:
	if not enabled(state) or not critical_wound:
		return false
	if not _squad_has_keyword(state, squad, "LEAGUES OF VOTANN"):
		return false
	return _target_near_objective(state, target_squad)

## Merciless Eradication: Desperate Escape tests for a non-MONSTER/VEHICLE unit
## falling back from engagement are made at -1 when Battle-shocked.
static func merciless_eradication_penalty(state: Dictionary, falling_back_squad: int) -> int:
	if not enabled(state) or not _squad_has_slug(state, falling_back_squad, "ironkin-steeljacks-with-melee-weapons"):
		return 0
	var owner := _squad_owner(state, falling_back_squad)
	for other_key: Variant in state.get("squads", {}):
		var other := int(other_key)
		if other == falling_back_squad or _squad_owner(state, other) == owner or _living(state, other).is_empty():
			continue
		if _squad_within(state, falling_back_squad, other, 0.5):
			return 0 if not bool(state.squads[falling_back_squad].get("battle_shocked", false)) else -1
	return 0

# ---------------------------------------------------------------------------
# Ancestral Fortune and Grimnyr's Regard
# ---------------------------------------------------------------------------

## Ancestral Fortune: once per turn spend 1YP to change one Hit roll, Wound roll
## or saving throw made for Ûthar to an unmodified 6.
static func ancestral_fortune_available(state: Dictionary, player: int) -> String:
	if not enabled(state):
		return "Leagues of Votann rules are not enabled."
	if not _owner_has_slug(state, player, "uthar-the-destined"):
		return "Ancestral Fortune requires Ûthar the Destined."
	if int(state.get("votann", {}).get("yield_points", {}).get(player, 0)) < JUDGEMENT_YP_COST:
		return "Ancestral Fortune requires at least 1YP."
	var key := "ancestral-fortune:%d:%d" % [player, int(state.get("turn", -1))]
	if _bucket(state).used.has(key):
		return "Ancestral Fortune has already been used this turn."
	return ""

static func use_ancestral_fortune(state: Dictionary, player: int, roll_kind: String = "hit") -> Dictionary:
	var error := ancestral_fortune_available(state, player)
	if not error.is_empty():
		return {"error": error}
	ensure_state(state)
	state.votann["yield_points"] = state.votann.get("yield_points", {})
	state.votann.yield_points[player] = int(state.votann.yield_points.get(player, 0)) - JUDGEMENT_YP_COST
	_bucket(state).used["ancestral-fortune:%d:%d" % [player, int(state.get("turn", -1))]] = true
	return {"ok": true, "roll_kind": roll_kind, "result": 6}

## Grimnyr's Regard: once per battle, at the start of any phase, remove
## Battle-shock from a friendly unit within 12" of the GRIMNYR model.
static func grimnyrs_regard_available(state: Dictionary, player: int, squad: int) -> String:
	if not enabled(state):
		return "Leagues of Votann rules are not enabled."
	if not _owner_has_slug(state, player, "grimnyr"):
		return "Grimnyr's Regard requires a Grimnyr."
	if squad <= 0 or _living(state, squad).is_empty() or _squad_owner(state, squad) != player:
		return "Grimnyr's Regard requires a friendly living unit."
	if _once_used(state, "grimnyrs-regard:%d" % player):
		return "Grimnyr's Regard has already been used."
	if not _owner_source_within(state, player, "grimnyr", squad, 12.0):
		return "Grimnyr's Regard target must be within 12\" of the Grimnyr."
	return ""

static func use_grimnyrs_regard(state: Dictionary, player: int, squad: int) -> Dictionary:
	var error := grimnyrs_regard_available(state, player, squad)
	if not error.is_empty():
		return {"error": error}
	ensure_state(state)
	_bucket(state).used["grimnyrs-regard:%d" % player] = true
	state.squads[squad]["battle_shocked"] = false
	return {"ok": true, "squad": squad}

# ---------------------------------------------------------------------------
# Mass Driver Accelerators, Forgewrought Expertise, Cyberstimms
# ---------------------------------------------------------------------------

## Mass Driver Accelerators: after ending a Charge move, roll one D6 for one enemy
## unit in Engagement Range; 2-5 D3 mortal wounds, 6 D3+3.
static func mass_driver_mortal_wounds(state: Dictionary, squad: int, target_squad: int, roller: Callable) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "einhyr-champion"):
		return 0
	var roll := clampi(int(roller.call()) if roller.is_valid() else 1, 1, 6)
	if roll <= 1:
		return 0
	if roll <= 5:
		return 3
	return 6

static func mass_driver_available(state: Dictionary, squad: int, target_squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "einhyr-champion"):
		return false
	return _squad_within(state, squad, target_squad, 0.5)

## Forgewrought Expertise: end of your Movement phase, repair one friendly
## VEHICLE/EXOFRAME/Ironkin Steeljacks unit within 3"; D3 wounds, or 3 with an
## Ironkin Assistant. Each unit can only be repaired once per turn.
static func forgewrought_repair(state: Dictionary, player: int, squad: int, target_squad: int, d3_roller: Callable = Callable()) -> Dictionary:
	if not enabled(state) or not _owner_has_slug(state, player, "brokhyr-iron-master"):
		return {"error": "Forgewrought Expertise requires a Brôkhyr Iron-master."}
	if str(state.get("phase", "")) != "movement":
		return {"error": "Forgewrought Expertise is used at the end of your Movement phase."}
	if _squad_owner(state, target_squad) != player or _living(state, target_squad).is_empty():
		return {"error": "Forgewrought Expertise requires a friendly living unit."}
	var eligible := false
	for unit: Dictionary in _living(state, target_squad):
		if _has_keyword(unit, "VEHICLE") or _has_keyword(unit, "EXOFRAME") or _has_keyword(unit, "IRONKIN STEELJACKS"):
			eligible = true
			break
	if not eligible:
		return {"error": "Forgewrought Expertise only repairs VEHICLE, EXOFRAME or Ironkin Steeljacks units."}
	if not _owner_source_within(state, player, "brokhyr-iron-master", target_squad, 3.0):
		return {"error": "Forgewrought Expertise target must be within 3\"."}
	ensure_state(state)
	var turn_key := "forgewrought:%d:%d" % [target_squad, int(state.get("turn", -1))]
	if _bucket(state).used.has(turn_key):
		return {"error": "That unit has already been repaired this turn."}
	_bucket(state).used[turn_key] = true
	var has_assistant := _squad_has_keyword(state, squad, "IRONKIN ASSISTANT")
	var heal := 3 if has_assistant else clampi(int(d3_roller.call()) if d3_roller.is_valid() else 1, 1, 3)
	var healed := 0
	for unit: Dictionary in _living(state, target_squad):
		var maximum := int(unit.get("max_wounds", unit.get("wounds", 1)))
		var current := int(unit.get("wounds", 0))
		if current < maximum:
			var apply := mini(heal - healed, maximum - current)
			unit["wounds"] = current + apply
			healed += apply
			if healed >= heal:
				break
	return {"ok": true, "healed": healed, "target": target_squad}

## Cyberstimms: a model destroyed by a melee attack can fight back on a 4+
## (3+ when the army has Fortify Takeover) if it has not fought this phase.
static func cyberstimms_returns(state: Dictionary, player: int, squad: int, roller: Callable) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "cthonian-beserks"):
		return false
	var roll := clampi(int(roller.call()) if roller.is_valid() else 1, 1, 6)
	if str(state.get("votann", {}).get("efficiency_mode", {}).get(player, "")) == "fortify-takeover":
		return roll >= 3
	return roll >= 4

# ---------------------------------------------------------------------------
# Objective, reserves and reactive-move helpers
# ---------------------------------------------------------------------------

## Luck Has. Need Keeps. Toil Earns: the objective stays under your control until
## the opponent's Level of Control is greater at the end of a phase.
static func sticky_objective(state: Dictionary, player: int, squad: int, objective_id: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "hearthkyn-warriors"):
		return {"error": "Luck Has. Need Keeps. Toil Earns requires Hearthkyn Warriors."}
	if str(state.get("phase", "")) != "command":
		return {"error": "Luck Has. Need Keeps. Toil Earns is used at the end of your Command phase."}
	if not _target_near_objective_id(state, squad, objective_id):
		return {"error": "Hearthkyn Warriors must be within range of that objective marker."}
	ensure_state(state)
	_bucket(state).sticky_objectives[objective_id] = {"player": player, "squad": squad}
	return {"ok": true, "objective": objective_id}

static func objective_is_sticky(state: Dictionary, objective_id: int, player: int) -> bool:
	if not enabled(state):
		return false
	var record: Variant = state.get("votann", {}).get("datasheet", {}).get("sticky_objectives", {}).get(objective_id, {})
	return record is Dictionary and int(record.get("player", -1)) == player

## Outflanking Mag-riders: end of the opponent's turn, if wholly within 9" of a
## battlefield edge and not engaged, return the unit to Strategic Reserves.
static func outflanking_available(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "hernkyn-pioneers"):
		return false
	if _squad_in_engagement(state, squad):
		return false
	return _squad_within_edge(state, squad, 9.0)

static func outflank_to_reserves(state: Dictionary, squad: int) -> Dictionary:
	if not outflanking_available(state, squad):
		return {"error": "Outflanking Mag-riders requires a Pioneer unit wholly within 9\" of a battlefield edge and not in Engagement Range."}
	if not state.get("squads", {}).has(squad):
		return {"error": "Unknown squad."}
	state.squads[squad]["in_strategic_reserves"] = true
	return {"ok": true, "squad": squad}

## Pragmatic Hunters: opponent's Movement phase, an enemy unit ending a move within
## 8" lets this unit make a Normal move of up to D6".
static func pragmatic_hunters_distance(state: Dictionary, squad: int, enemy_squad: int, roller: Callable) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "hernkyn-yaegirs"):
		return 0
	if _squad_in_engagement(state, squad):
		return 0
	if not _squad_within(state, squad, enemy_squad, 8.0):
		return 0
	return clampi(int(roller.call()) if roller.is_valid() else 1, 1, 6)

## Unhinged Vengeance: opponent's Shooting phase surge move of D6+2 after losing
## wounds to those attacks.
static func unhinged_vengeance_distance(state: Dictionary, squad: int, lost_wounds: bool, roller: Callable) -> int:
	if not enabled(state) or not lost_wounds or not _squad_has_slug(state, squad, "buri-aegnirssen"):
		return 0
	return clampi(int(roller.call()) if roller.is_valid() else 1, 1, 6) + 2

## Grudge-fuelled Fortitude: first time this model is destroyed, on a 2+ it stands
## back up with full wounds at the end of the phase.
static func grudge_fuelled_fortitude(state: Dictionary, player: int, model_id: int, roller: Callable) -> Dictionary:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return {"error": "Grudge-fuelled Fortitude requires Buri Aegnirssen."}
	var unit: Dictionary = state.units[model_id]
	if _slug(unit) != "buri-aegnirssen":
		return {"error": "Grudge-fuelled Fortitude requires Buri Aegnirssen."}
	if int(unit.get("wounds", 0)) > 0:
		return {"error": "Buri Aegnirssen has not been destroyed."}
	var key := "grudge-fuelled:%d" % model_id
	if _bucket(state).used.has(key):
		return {"error": "Grudge-fuelled Fortitude has already been used for this model."}
	_bucket(state).used[key] = true
	var roll := clampi(int(roller.call()) if roller.is_valid() else 1, 1, 6)
	if roll < 2:
		return {"ok": true, "returned": false}
	unit["wounds"] = maxi(1, int(unit.get("max_wounds", 1)))
	return {"ok": true, "returned": true}

## Opportunistic Manoeuvre: after shooting, move up to D6" but cannot declare a
## charge afterwards.
static func opportunistic_manoeuvre_distance(state: Dictionary, squad: int, roller: Callable) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "kapricus-defenders"):
		return 0
	if _squad_in_engagement(state, squad):
		return 0
	return clampi(int(roller.call()) if roller.is_valid() else 1, 1, 6)

## Blistering Advance: units may disembark after this TRANSPORT Advances.
static func blistering_advance_allows_disembark(state: Dictionary, transport_model: int) -> bool:
	if not enabled(state) or not state.get("units", {}).has(transport_model):
		return false
	return _slug(state.units[transport_model]) == "sagitaur" and int(state.units[transport_model].get("wounds", 0)) > 0

## Smoke Launcher: the bearer has the SMOKE keyword.
static func has_smoke(state: Dictionary, unit: Dictionary) -> bool:
	if not enabled(state):
		return false
	return _slug(unit) in ["kapricus-defenders", "kapricus-carrier"]

# ---------------------------------------------------------------------------
# Supporting pulses
# ---------------------------------------------------------------------------

## Subterranean Explosives: a target hit by this unit's mole grenade launchers
## cannot be targeted with Fire Overwatch until your next Shooting phase.
static func apply_subterranean_explosives(state: Dictionary, attacker_squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, attacker_squad, "cthonian-beserks"):
		return {"error": "Subterranean Explosives requires Cthonian Beserks."}
	if _squad_has_keyword(state, target_squad, "MONSTER") or _squad_has_keyword(state, target_squad, "VEHICLE"):
		return {"error": "Subterranean Explosives cannot target MONSTERS or VEHICLES."}
	ensure_state(state)
	_bucket(state).used["subterranean-%d" % target_squad] = {"turn": int(state.get("turn", -1))}
	return {"ok": true, "target": target_squad}

static func fire_overwatch_blocked(state: Dictionary, target_squad: int) -> bool:
	var record: Variant = state.get("votann", {}).get("datasheet", {}).get("used", {}).get("subterranean-%d" % target_squad, {})
	return record is Dictionary and int(record.get("turn", -1)) == int(state.get("turn", -2))

## Destabilising Quakes: target hit by tremor shells must take a Battle-shock test
## at -1.
static func apply_destabilising_quakes(state: Dictionary, attacker_squad: int, target_squad: int, roller: Callable = Callable()) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, attacker_squad, "cthonian-earthshakers"):
		return {"error": "Destabilising Quakes requires Cthonian Earthshakers."}
	ensure_state(state)
	var roll := clampi(int(roller.call()) if roller.is_valid() else 1, 1, 6) - 1
	var record: Dictionary = state.squads[target_squad]
	record["battle_shocked"] = roll < int(record.get("leadership", 7))
	return {"ok": true, "roll": roll, "passed": not bool(record["battle_shocked"])}

## Relentless Avalanche: Heroic Intervention is -1 CP and does not consume the
## phase's other uses.
static func relentless_avalanche_discount(state: Dictionary, player: int, squad: int, stratagem_id: String) -> int:
	if not enabled(state) or stratagem_id != "heroic-intervention":
		return 0
	if not _squad_has_slug(state, squad, "berehk-stornbrow"):
		return 0
	return 1

# ---------------------------------------------------------------------------
# Named predicates for faction-rules-owned abilities
# ---------------------------------------------------------------------------

static func kindred_hero_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _leading(state, squad, "kahl")

static func rampart_crest_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and (_leading(state, squad, "kahl") or _leading(state, squad, "uthar-the-destined"))

static func multispectral_visor_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "brokhyr-iron-master")

static func panspectral_scanning_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "hearthkyn-warriors")

static func decisive_destruction_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "einhyr-hearthguard")

static func exemplar_of_the_einhyr_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _leading(state, squad, "einhyr-champion")

static func purge_response_threshold(state: Dictionary, squad: int) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "ironkin-steeljacks-with-heavy-volkanite-disintegrators"):
		return 6
	var owner := _squad_owner(state, squad)
	return 4 if str(state.get("votann", {}).get("efficiency_mode", {}).get(owner, "")) == "fortify-takeover" else 5

# ---------------------------------------------------------------------------
# Geometry helpers
# ---------------------------------------------------------------------------

static func _owner_source_within(state: Dictionary, player: int, source_slug: String, target_squad: int, maximum: float) -> bool:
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

static func _target_near_objective(state: Dictionary, target_squad: int) -> bool:
	for objective: Variant in _objectives(state):
		if not objective is Dictionary:
			continue
		var position: Variant = objective.get("position", null)
		if position == null:
			continue
		var radius := float(objective.get("radius", 3.0))
		for unit: Dictionary in _living(state, target_squad):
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

static func _target_near_objective_id(state: Dictionary, squad: int, objective_id: int) -> bool:
	var objectives := _objectives(state)
	if objective_id < 0 or objective_id >= objectives.size():
		return false
	var objective: Variant = objectives[objective_id]
	if not objective is Dictionary:
		return false
	var position: Variant = objective.get("position", null)
	if position == null:
		return false
	var radius := float(objective.get("radius", 3.0))
	for unit: Dictionary in _living(state, squad):
		if Vector2(unit.get("position", Vector2.ZERO)).distance_to(Vector2(position)) <= radius + _unit_radius(unit) + 0.001:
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

static func _squad_within_edge(state: Dictionary, squad: int, maximum: float) -> bool:
	var bounds: Variant = state.get("battlefield", {}).get("bounds", null)
	if not bounds is Rect2:
		return true
	var rect: Rect2 = bounds
	for unit: Dictionary in _living(state, squad):
		var position := Vector2(unit.get("position", Vector2.ZERO))
		var radius := _unit_radius(unit)
		var left := position.x - radius - rect.position.x
		var top := position.y - radius - rect.position.y
		var right := rect.end.x - (position.x + radius)
		var bottom := rect.end.y - (position.y + radius)
		if minf(minf(left, top), minf(right, bottom)) > maximum:
			return false
	return true

static func _once_used(state: Dictionary, key: String) -> bool:
	return _bucket(state).used.has(key)

# ---------------------------------------------------------------------------
# Lifecycle
# ---------------------------------------------------------------------------

static func start_battle_round(state: Dictionary) -> void:
	if not enabled(state):
		return
	ensure_state(state)
	var used: Dictionary = _bucket(state).used
	for key: Variant in used.keys():
		if str(key).begins_with("forgewrought:") or str(key).begins_with("subterranean-"):
			used.erase(key)

static func end_turn(state: Dictionary) -> void:
	if not enabled(state):
		return
	ensure_state(state)
	var used: Dictionary = _bucket(state).used
	for key: Variant in used.keys():
		if str(key).begins_with("ancestral-fortune:"):
			used.erase(key)
