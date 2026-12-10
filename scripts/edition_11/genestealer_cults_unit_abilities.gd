extends RefCounted
## Genestealer Cults datasheet unit abilities (Wahapedia 11e snapshot 20261031T053336Z).
##
## Bounded Track A layer for all 24 admitted standard Genestealer Cults datasheets
## and their 50 Datasheet/Wargear ability rows. Every slug is owned here or by
## `genestealer_cults_rules.gd`; FACTION_RULES_OWNED records that split, and this
## module publishes no duplicate combat hook for the rules file's direct calls.
const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const Capabilities = preload("res://scripts/edition_11/capabilities.gd")

const ID := "genestealer-cults-11e-datasheet-abilities-v1"
const RULES_ID := "genestealer-cults-11e-host-of-ascension-v1"
const SNAPSHOT := "20261031T053336Z"
const SOURCE_STATUS := "wahapedia_e11_genestealer_cults_20261031T053336Z_datasheet_abilities"

const DATASHEET_CAPABILITIES: Array[String] = [
	"might-from-beyond", "cosmic-horror", "psychic-familiar", "genestealer-cults-spiritual-leader",
	"mind-control", "cult-demagogue", "decoys-and-misdirection", "nexus-of-devotion", "summon-the-cult",
	"claimed-for-the-cult", "cult-icon", "a-plan-generations-in-the-making", "brood-surge",
	"hulking-bodyguards", "swift-and-deadly", "genestealer-cults-fire-support", "grinding-line-breaker",
	"the-chosen-one", "regenerating-gene-mass", "priority-target", "master-outrider", "voice-of-new-truths",
	"scrambler-array", "sudden-assault", "genestealer-cults-bodyguard", "creeping-shadow", "cloaked-assassin",
	"psychic-spoor", "heroic-fusillade", "hypersensory-abilities", "battlefield-analysis", "cult-infiltration",
	"twisted-science", "biological-warfare", "alchemicus-familiar", "crossfire", "flare-launcher", "spotter",
	"survey-augur", "outrider-gangs", "demolition-run", "primed-and-ready", "planted-explosives",
	"bio-horror-disruption", "psionic-shield", "industrialised-destruction",
]

const FACTION_RULES_OWNED: Array[String] = [
	"mind-control", "decoys-and-misdirection", "nexus-of-devotion", "summon-the-cult", "cult-icon",
	"swift-and-deadly", "sudden-assault", "genestealer-cults-bodyguard", "battlefield-analysis",
	"cult-infiltration", "biological-warfare", "alchemicus-familiar", "crossfire", "survey-augur",
	"primed-and-ready", "psionic-shield", "twisted-science", "bio-horror-disruption",
]

static func enabled(state: Dictionary) -> bool:
	return str(state.get("genestealer_cults", {}).get("implementation", "")) == RULES_ID

static func owner_of(capability: String) -> String:
	return "faction-rules" if capability in FACTION_RULES_OWNED else "datasheet"

static func _bucket(state: Dictionary) -> Dictionary:
	if not state.has("genestealer_cults") or not state.genestealer_cults is Dictionary:
		state.genestealer_cults = {}
	if not state.genestealer_cults.has("datasheet") or not state.genestealer_cults.datasheet is Dictionary:
		state.genestealer_cults["datasheet"] = {}
	var bucket: Dictionary = state.genestealer_cults.datasheet
	for key: String in ["used", "marks", "prey"]:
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

static func _dark_pact_once(state: Dictionary, key: String) -> bool:
	var used: Dictionary = _bucket(state).used
	if used.has(key):
		return false
	used[key] = true
	return true

# ---------------------------------------------------------------------------
# Start-of-phase battle-shock abilities
# ---------------------------------------------------------------------------

## Cosmic Horror (Psychic): start of the Fight phase, each enemy unit within 6"
## of the Patriarch must take a Battle-shock test. A Psychic Familiar extends the
## range by 6" once per battle.
static func psychic_familiar_available(state: Dictionary, player: int, squad: int) -> bool:
	return enabled(state) and _once_key_available(state, "psychic-familiar:%d" % squad)

static func _once_key_available(state: Dictionary, key: String) -> bool:
	return not _bucket(state).used.has(key)

static func use_psychic_familiar(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "patriarch"):
		return {"error": "Psychic Familiar requires the Patriarch."}
	if not _once_key_available(state, "psychic-familiar:%d" % squad):
		return {"error": "Psychic Familiar has already been used."}
	_bucket(state).used["psychic-familiar:%d" % squad] = true
	return {"ok": true, "extra_range": 6.0}

static func cosmic_horror_targets(state: Dictionary, player: int, squad: int) -> Array:
	if not enabled(state) or not _squad_has_slug(state, squad, "patriarch"):
		return []
	var maximum := 6.0 + (6.0 if _bucket(state).used.get("psychic-familiar:%d" % squad, false) else 0.0)
	var result: Array = []
	for other_key: Variant in state.get("squads", {}):
		var other := int(other_key)
		if _squad_owner(state, other) == player or _living(state, other).is_empty():
			continue
		if _squad_within(state, squad, other, maximum):
			result.append(other)
	return result

## Voice of New Truths: your Command phase, one enemy unit within 18" must take a
## Battle-shock test.
static func voice_of_new_truths_available(state: Dictionary, squad: int, target_squad: int) -> String:
	if not enabled(state) or not _squad_has_slug(state, squad, "clamavus"):
		return "Voice of New Truths requires a Clamavus."
	if str(state.get("phase", "")) != "command":
		return "Voice of New Truths is used in your Command phase."
	if not _squad_within(state, squad, target_squad, 18.0):
		return "Voice of New Truths target must be within 18\"."
	return ""

static func resolve_voice_of_new_truths(state: Dictionary, squad: int, target_squad: int, roller: Callable = Callable()) -> Dictionary:
	var error := voice_of_new_truths_available(state, squad, target_squad)
	if not error.is_empty():
		return {"error": error}
	if not _dark_pact_once(state, "voice-of-new-truths:%d:%d" % [_squad_owner(state, squad), int(state.get("turn", -1))]):
		return {"error": "Voice of New Truths has already been used this turn."}
	var roll := clampi(int(roller.call()) if roller.is_valid() else 1, 1, 6)
	var record: Dictionary = state.squads[target_squad]
	record["battle_shocked"] = roll < int(record.get("leadership", 7))
	return {"ok": true, "roll": roll, "passed": not bool(record["battle_shocked"])}

## Heroic Fusillade: once per turn, after a model with this ability has shot, one
## INFANTRY unit hit must take a Battle-shock test.
static func resolve_heroic_fusillade(state: Dictionary, squad: int, target_squad: int, roller: Callable = Callable()) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "kelermorph"):
		return {"error": "Heroic Fusillade requires a Kelermorph."}
	if not _squad_has_keyword(state, target_squad, "INFANTRY"):
		return {"error": "Heroic Fusillade only targets INFANTRY."}
	if not _dark_pact_once(state, "heroic-fusillade:%d:%d" % [_squad_owner(state, squad), int(state.get("turn", -1))]):
		return {"error": "Heroic Fusillade has already been used this turn."}
	var roll := clampi(int(roller.call()) if roller.is_valid() else 1, 1, 6)
	var record: Dictionary = state.squads[target_squad]
	record["battle_shocked"] = roll < int(record.get("leadership", 7))
	return {"ok": true, "roll": roll, "passed": not bool(record["battle_shocked"])}

# ---------------------------------------------------------------------------
# Command-phase and objective abilities
# ---------------------------------------------------------------------------

## Claimed for the Cult: start of your Command phase, roll one D6 per controlled
## objective with a unit with this ability in range; any 4+ gains 1CP.
static func resolve_claimed_for_the_cult(state: Dictionary, player: int, squad: int, controlled_objectives: int, roller: Callable) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "acolyte-hybrids-with-autopistols"):
		return {"error": "Claimed for the Cult requires Acolyte Hybrids with Autopistols."}
	if str(state.get("phase", "")) != "command":
		return {"error": "Claimed for the Cult is used at the start of your Command phase."}
	if not _dark_pact_once(state, "claimed-for-the-cult:%d:%d" % [player, int(state.get("turn", -1))]):
		return {"error": "Claimed for the Cult has already been used this turn."}
	for _i in range(maxi(0, controlled_objectives)):
		if int(roller.call()) >= 4:
			state["cp"] = state.get("cp", {})
			state.cp[player] = int(state.cp.get(player, 0)) + 1
			return {"ok": true, "cp": 1}
	return {"ok": true, "cp": 0}

## A Plan Generations in the Making / Sanctifying Ritual pattern: the objective
## stays under your control until the opponent's Level of Control is greater at
## the end of a phase.
static func sticky_objective(state: Dictionary, player: int, squad: int, objective_id: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "neophyte-hybrids"):
		return {"error": "A Plan Generations in the Making requires Neophyte Hybrids."}
	if str(state.get("phase", "")) != "command":
		return {"error": "A Plan Generations in the Making is declared at the end of your Command phase."}
	_bucket(state)["sticky_%d" % objective_id] = {"player": player, "squad": squad}
	return {"ok": true, "objective": objective_id}

static func objective_is_sticky(state: Dictionary, objective_id: int, player: int) -> bool:
	if not enabled(state):
		return false
	var record: Variant = state.get("genestealer_cults", {}).get("datasheet", {}).get("sticky_%d" % objective_id, {})
	return record is Dictionary and int(record.get("player", -1)) == player

## Cult Icon: return destroyed non-CHARACTER models; 3 near a controlled
## objective (Neophytes D3+3).
static func resolve_cult_icon(state: Dictionary, squad: int, near_objective: bool, roller: Callable = Callable()) -> Dictionary:
	if not enabled(state):
		return {"error": "Genestealer Cults rules are not enabled."}
	var has_icon := false
	for unit: Dictionary in _living(state, squad):
		if bool(unit.get("gsc_cult_icon", false)):
			has_icon = true
			break
	if not has_icon:
		return {"error": "Cult Icon requires its bearer."}
	if str(state.get("phase", "")) != "command":
		return {"error": "Cult Icon is used in your Command phase."}
	var amount := 0
	if _squad_has_slug(state, squad, "neophyte-hybrids"):
		amount = clampi(int(roller.call()) if roller.is_valid() else 1, 1, 3) + 3 if near_objective else 3
	elif _squad_has_slug(state, squad, "acolyte-hybrids-with-autopistols") or _squad_has_slug(state, squad, "hybrid-metamorphs") or _squad_has_slug(state, squad, "acolyte-hybrids-with-hand-flamers"):
		amount = 3 if near_objective else clampi(int(roller.call()) if roller.is_valid() else 1, 1, 3)
	var returned := 0
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("squad", -1)) != squad or int(unit.get("wounds", 0)) > 0:
			continue
		if _has_keyword(unit, "CHARACTER"):
			continue
		unit["wounds"] = maxi(1, int(unit.get("max_wounds", 1)))
		returned += 1
		if returned >= amount:
			break
	return {"ok": true, "returned": returned}

# ---------------------------------------------------------------------------
# Fight-on-death and return abilities
# ---------------------------------------------------------------------------

## The Chosen One: a destroyed model that has not fought can fight back on a 4+.
static func the_chosen_one_returns(state: Dictionary, squad: int, roller: Callable) -> bool:
	if not enabled(state) or not _leading(state, squad, "abominant"):
		return false
	return clampi(int(roller.call()) if roller.is_valid() else 1, 1, 6) >= 4

## Regenerating Gene-mass: first time the Abominant is destroyed, on a 2+ it stands
## back up with full wounds at the end of the phase.
static func regenerating_gene_mass(state: Dictionary, player: int, model_id: int, roller: Callable) -> Dictionary:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return {"error": "Regenerating Gene-mass requires an Abominant."}
	var unit: Dictionary = state.units[model_id]
	if _slug(unit) != "abominant":
		return {"error": "Regenerating Gene-mass requires an Abominant."}
	if int(unit.get("wounds", 0)) > 0:
		return {"error": "The Abominant has not been destroyed."}
	if not _dark_pact_once(state, "regenerating-gene-mass:%d" % model_id):
		return {"error": "Regenerating Gene-mass has already been used for this model."}
	if clampi(int(roller.call()) if roller.is_valid() else 1, 1, 6) < 2:
		return {"ok": true, "returned": false}
	unit["wounds"] = maxi(1, int(unit.get("max_wounds", 1)))
	return {"ok": true, "returned": true}

## Planted Explosives: once per battle, an enemy ending a move within 8" takes
## D3+3 mortal wounds on a 2+. One model with this ability per battle round.
static func planted_explosives(state: Dictionary, player: int, squad: int, enemy_squad: int, roller: Callable, d3_roller: Callable) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "reductus-saboteur"):
		return {"error": "Planted Explosives requires a Reductus Saboteur."}
	if not _squad_within(state, squad, enemy_squad, 8.0):
		return {"error": "Planted Explosives requires an enemy unit within 8\"."}
	if not _dark_pact_once(state, "planted-explosives:%d" % squad):
		return {"error": "Planted Explosives has already been used."}
	var round_key := "planted-explosives-round:%d:%d" % [player, int(state.get("battle_round", 1))]
	if _bucket(state).used.has(round_key):
		return {"error": "Only one Reductus Saboteur can use Planted Explosives per battle round."}
	_bucket(state).used[round_key] = true
	if clampi(int(roller.call()) if roller.is_valid() else 1, 1, 6) < 2:
		return {"ok": true, "mortal_wounds": 0}
	return {"ok": true, "mortal_wounds": clampi(int(d3_roller.call()) if d3_roller.is_valid() else 1, 1, 3) + 3}

# ---------------------------------------------------------------------------
# Marks, prey and reactive moves
# ---------------------------------------------------------------------------

static func set_priority_target(state: Dictionary, player: int, squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "jackal-alphus"):
		return {"error": "Priority Target requires a Jackal Alphus."}
	_bucket(state).marks["priority-target:%d" % player] = {"target": target_squad, "turn": int(state.get("turn", -1))}
	return {"ok": true, "target": target_squad}

static func priority_target_for(state: Dictionary, player: int) -> int:
	var record: Variant = _bucket(state).marks.get("priority-target:%d" % player, {})
	if not record is Dictionary or int(record.get("turn", -1)) != int(state.get("turn", -2)):
		return -1
	return int(record.get("target", -1))

static func set_psychic_spoor(state: Dictionary, model_id: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return {"error": "Psychic Spoor requires a Sanctus."}
	if _slug(state.units[model_id]) != "sanctus":
		return {"error": "Psychic Spoor requires a Sanctus."}
	_bucket(state).prey[model_id] = target_squad
	return {"ok": true, "prey": target_squad}

static func psychic_spoor_prey(state: Dictionary, model_id: int) -> int:
	return int(_bucket(state).prey.get(model_id, -1))

## Master Outrider: after shooting, move up to 6" if unengaged.
static func master_outrider_distance(state: Dictionary, squad: int) -> float:
	if not enabled(state) or not _squad_has_slug(state, squad, "jackal-alphus"):
		return 0.0
	return 0.0 if _squad_in_engagement(state, squad) else 6.0

## Creeping Shadow: opponent's Movement phase, Normal move up to 6" after an enemy
## unit ends a move within 8".
static func creeping_shadow_available(state: Dictionary, squad: int, enemy_squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "sanctus"):
		return false
	if _squad_in_engagement(state, squad):
		return false
	return _squad_within(state, squad, enemy_squad, 8.0)

## Hypersensory Abilities: shoot then move D6" once per turn.
static func hypersensory_abilities(state: Dictionary, squad: int, roller: Callable) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "kelermorph"):
		return {"error": "Hypersensory Abilities requires a Kelermorph."}
	if not _dark_pact_once(state, "hypersensory:%d:%d" % [_squad_owner(state, squad), int(state.get("turn", -1))]):
		return {"error": "Hypersensory Abilities has already been used this turn."}
	return {"ok": true, "distance": clampi(int(roller.call()) if roller.is_valid() else 1, 1, 6)}

## Brood Surge: opponent's Shooting phase, surge move of up to D6" after a model
## was destroyed.
static func brood_surge_distance(state: Dictionary, squad: int, lost_model: bool, roller: Callable) -> int:
	if not enabled(state) or not lost_model or not _squad_has_slug(state, squad, "hybrid-metamorphs"):
		return 0
	return clampi(int(roller.call()) if roller.is_valid() else 1, 1, 6)

## Demolition Run: once per turn, D6 per Atalan Jackals model within 6", 4+ = one
## mortal wound, capped at 6.
static func demolition_run_mortals(state: Dictionary, squad: int, roller: Callable) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "atalan-jackals"):
		return 0
	if not _dark_pact_once(state, "demolition-run:%d:%d" % [squad, int(state.get("turn", -1))]):
		return 0
	var mortals := 0
	for unit: Dictionary in _living(state, squad):
		if int(roller.call()) >= 4:
			mortals += 1
		if mortals >= 6:
			return 6
	return mortals

## Scrambler Array: enemy Reinforcements cannot be set up within 12".
static func scrambler_denial_radius(state: Dictionary, player: int) -> float:
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("owner", -2)) == player and int(unit.get("wounds", 0)) > 0 and _slug(unit) == "clamavus":
			return 12.0
	return 0.0

## Grinding Line-breaker: Desperate Escape tests for a Battle-shocked unit falling
## back from the Rockgrinder take -1.
static func grinding_line_breaker_penalty(state: Dictionary, falling_back_squad: int) -> int:
	if not enabled(state) or not bool(state.get("squads", {}).get(falling_back_squad, {}).get("battle_shocked", false)):
		return 0
	var owner := _squad_owner(state, falling_back_squad)
	for other_key: Variant in state.get("squads", {}):
		var other := int(other_key)
		if _squad_owner(state, other) == owner or _living(state, other).is_empty():
			continue
		if not _squad_has_slug(state, other, "goliath-rockgrinder"):
			continue
		if _squad_within(state, falling_back_squad, other, 0.5):
			return -1
	return 0

# ---------------------------------------------------------------------------
# Named predicates for faction-rules-owned abilities
# ---------------------------------------------------------------------------

static func cult_demagogue_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _leading(state, squad, "primus")

static func hulking_bodyguards_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "aberrants") and bool(state.get("squads", {}).get(squad, {}).get("attached", false))

static func fire_support_applies(state: Dictionary, target_squad: int) -> bool:
	if not enabled(state):
		return false
	var record: Variant = state.get("genestealer_cults", {}).get("active_effects", {}).get("fire_support", {}).get(target_squad, {})
	return record is Dictionary and int(record.get("turn", -1)) == int(state.get("turn", -2))

static func spotter_bs(state: Dictionary, squad: int) -> int:
	return 3 if enabled(state) and _squad_has_slug(state, squad, "achilles-ridgerunners") else 0

static func flare_launcher_applies(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "achilles-ridgerunners"):
		return false
	for unit: Dictionary in _living(state, squad):
		if bool(unit.get("gsc_flare_launcher", false)):
			return true
	return false

static func outrider_gangs_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "atalan-jackals")

static func industrialised_destruction(state: Dictionary, squad: int, target_squad: int) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "acolyte-hybrids-with-hand-flamers"):
		return 0
	return 2 if _target_near_objective(state, target_squad) else 1

static func cloaked_assassin_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "sanctus")

# ---------------------------------------------------------------------------
# Shared helpers
# ---------------------------------------------------------------------------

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
	var marks: Dictionary = _bucket(state).marks
	for key: Variant in marks.keys():
		if str(key).begins_with("priority-target:"):
			marks.erase(key)

static func end_turn(state: Dictionary) -> void:
	if not enabled(state):
		return
	var used: Dictionary = _bucket(state).used
	for key: Variant in used.keys():
		if str(key).contains(":%d" % int(state.get("turn", -1))):
			used.erase(key)
