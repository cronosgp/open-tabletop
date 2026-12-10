# gdlint: disable=max-file-lines
extends RefCounted
## Tyranids datasheet unit abilities (Wahapedia 11e snapshot 20261031T053336Z).
##
## Bounded Track A layer: standard Tyranids datasheet abilities are either wired to a
## combat/movement/defence hook consumed by faction_registry.gd or exposed as an explicit
## stateful helper owned by the interactive flow that knows the ability's timing. No helper
## claims army legality or full mission certification; each enforces only the named effect
## against a living source.
##
## Reuse: Shadow in the Warp and Synapse Range stay in tyranids_rules.gd. This module only
## contributes the datasheet modifiers (Psychic Terror, Neuroloids, Neurocytes, Dominion of
## the Hive Mind) that the faction layer folds into those existing helpers.
const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const Objectives = preload("res://scripts/edition_11/objectives.gd")

const ID := "tyranids-11e-datasheet-abilities-v1"
const DEFINITION_PREFIX := "40kdc:11e:tyranids:"

# ---------------------------------------------------------------------------
# Shared lookups
# ---------------------------------------------------------------------------

static func enabled(state: Dictionary) -> bool:
	return bool(state.get("tyranids", {}).get("enabled", false))

static func ensure_state(state: Dictionary) -> void:
	if not state.has("tyranids") or not state["tyranids"] is Dictionary:
		state["tyranids"] = {"enabled": true, "detachments": {1: "invasion-fleet", 2: "invasion-fleet"}}
	var bucket: Dictionary = state.tyranids
	if not bucket.has("enabled"):
		bucket["enabled"] = true
	for key: String in ["used_once", "used_round", "used_turn", "phase_marks", "turn_marks", "disrupted", "singular_purpose", "neuroloids", "resilient_organism"]:
		if not bucket.has(key) or not bucket[key] is Dictionary:
			bucket[key] = {}

static func _units(state: Dictionary, squad: int, living_only: bool = true) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("squad", -1)) != squad:
			continue
		if living_only and int(unit.get("wounds", 0)) <= 0:
			continue
		result.append(unit)
	return result

static func _slug(unit: Dictionary) -> String:
	return str(unit.get("definition_id", "")).get_slice(":", 3)

static func _keywords(unit: Dictionary) -> Array[String]:
	var result: Array[String] = []
	for keyword: Variant in unit.get("keywords", []):
		var norm := str(keyword).replace("’", "'").strip_edges().to_upper()
		if not norm.is_empty() and norm not in result:
			result.append(norm)
	return result

static func _has_keyword(unit: Dictionary, keyword: String) -> bool:
	return keyword.strip_edges().to_upper() in _keywords(unit)

static func _squad_has_keyword(state: Dictionary, squad: int, keyword: String) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		if _has_keyword(unit, keyword):
			return true
	return false

static func _squad_has_slug(state: Dictionary, squad: int, slug: String) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		if _slug(unit) == slug:
			return true
	return false

static func _squad_is_tyranids(state: Dictionary, squad: int) -> bool:
	for unit: Dictionary in _units(state, squad, false):
		if str(unit.get("definition_id", "")).begins_with(DEFINITION_PREFIX):
			return true
		if _has_keyword(unit, "TYRANIDS"):
			return true
	return false

static func _owner(state: Dictionary, squad: int) -> int:
	return int(state.get("squads", {}).get(squad, {}).get("owner", -1))

static func _round(state: Dictionary) -> int:
	return int(state.get("round", state.get("battle_round", 1)))

static func _turn(state: Dictionary) -> int:
	return int(state.get("turn", 0))

static func _phase(state: Dictionary) -> String:
	return str(state.get("phase", ""))

static func _battle_shocked(state: Dictionary, squad: int) -> bool:
	return bool(state.get("squads", {}).get(squad, {}).get("battle_shocked", false))

static func _charged(state: Dictionary, squad: int) -> bool:
	return bool(state.get("squads", {}).get(squad, {}).get("charged", false))

static func _leading(state: Dictionary, squad: int, slug: String) -> bool:
	var record: Dictionary = state.get("squads", {}).get(squad, {})
	var has_source := false
	var has_bodyguard := false
	for unit: Dictionary in _units(state, squad, true):
		var role := str(unit.get("attachment_role", ""))
		if _slug(unit) == slug and (role in ["leader", "support"] or not record.get("attached", false)):
			has_source = true
		elif role == "bodyguard" or (not record.get("attached", false) and _slug(unit) != slug):
			has_bodyguard = true
	return has_source and has_bodyguard

static func _starting_strength(state: Dictionary, squad: int) -> int:
	var all_units := _units(state, squad, false)
	return maxi(all_units.size(), int(state.get("squads", {}).get(squad, {}).get("starting_strength", all_units.size())))

static func _below_starting_strength(state: Dictionary, squad: int) -> bool:
	var living := _units(state, squad, true)
	if living.is_empty():
		return false
	var starting := _starting_strength(state, squad)
	if starting == 1 and living.size() == 1:
		var only: Dictionary = living[0]
		return int(only.get("wounds", 0)) < int(only.get("max_wounds", only.get("wounds", 0)))
	return living.size() < starting

static func _below_half_strength(state: Dictionary, squad: int) -> bool:
	var living := _units(state, squad, true)
	if living.is_empty():
		return false
	var starting := _starting_strength(state, squad)
	if starting == 1 and living.size() == 1:
		var only: Dictionary = living[0]
		var maximum := maxi(1, int(only.get("max_wounds", only.get("wounds", 1))))
		return int(only.get("wounds", 0)) * 2 < maximum
	return living.size() * 2 < starting

static func _within_range(state: Dictionary, squad: int, target_squad: int, maximum: float) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		for target: Dictionary in _units(state, target_squad, true):
			if Geometry.edge(unit, target) <= maximum + 0.001:
				return true
	return false

static func _within_aura(state: Dictionary, squad: int, source_slug: String, maximum: float) -> bool:
	var owner := _owner(state, squad)
	for unit_key: Variant in state.get("units", {}):
		var source: Dictionary = state.units[unit_key]
		if int(source.get("owner", -2)) != owner or int(source.get("wounds", 0)) <= 0:
			continue
		if _slug(source) != source_slug:
			continue
		for member: Dictionary in _units(state, squad, true):
			if Geometry.edge(source, member) <= maximum + 0.001:
				return true
	return false

static func _within_enemy_aura(state: Dictionary, squad: int, source_slug: String, maximum: float) -> bool:
	var owner := _owner(state, squad)
	for unit_key: Variant in state.get("units", {}):
		var source: Dictionary = state.units[unit_key]
		if int(source.get("owner", -2)) == owner or int(source.get("wounds", 0)) <= 0:
			continue
		if _slug(source) != source_slug:
			continue
		for member: Dictionary in _units(state, squad, true):
			if Geometry.edge(source, member) <= maximum + 0.001:
				return true
	return false

static func _enemy_source_in_engagement(state: Dictionary, squad: int, source_slug: String) -> bool:
	var owner := _owner(state, squad)
	for unit_key: Variant in state.get("units", {}):
		var source: Dictionary = state.units[unit_key]
		if int(source.get("owner", -2)) == owner or int(source.get("wounds", 0)) <= 0:
			continue
		if _slug(source) != source_slug:
			continue
		for member: Dictionary in _units(state, squad, true):
			if Geometry.within_engagement(source, member):
				return true
	return false

static func _squad_slug_in_engagement(state: Dictionary, squad: int, slug: String, enemy_squad: int) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		if _slug(unit) != slug:
			continue
		for enemy: Dictionary in _units(state, enemy_squad, true):
			if Geometry.within_engagement(unit, enemy):
				return true
	return false

static func _in_engagement(state: Dictionary, squad: int) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		for squad_key: Variant in state.get("squads", {}):
			var other := int(squad_key)
			if int(state.squads[other].get("owner", -1)) == int(unit.get("owner", -2)):
				continue
			for enemy: Dictionary in _units(state, other, true):
				if Geometry.within_engagement(unit, enemy):
					return true
	return false

static func _engagement_enemy_squad(state: Dictionary, squad: int) -> int:
	for member: Dictionary in _units(state, squad, true):
		for squad_key: Variant in state.get("squads", {}):
			var other := int(squad_key)
			if int(state.squads[other].get("owner", -1)) == int(member.get("owner", -2)):
				continue
			for enemy: Dictionary in _units(state, other, true):
				if Geometry.within_engagement(member, enemy):
					return other
	return -1

static func _nearest_enemy_squad_within(state: Dictionary, model: Dictionary, maximum: float) -> int:
	var owner := int(model.get("owner", -2))
	var best := INF
	var result := -1
	for squad_key: Variant in state.get("squads", {}):
		var other := int(squad_key)
		if int(state.squads[other].get("owner", -1)) == owner:
			continue
		for target: Dictionary in _units(state, other, true):
			var distance := Geometry.edge(model, target)
			if distance <= maximum + 0.001 and distance < best:
				best = distance
				result = other
	return result

static func _near_any_objective(state: Dictionary, squad: int) -> bool:
	for objective_var: Variant in state.get("mission", {}).get("objectives", []):
		if not objective_var is Dictionary:
			continue
		var objective: Dictionary = objective_var
		if not objective.has("kind"):
			continue
		for unit: Dictionary in _units(state, squad, true):
			if Objectives.in_range(unit, objective):
				return true
	return false

static func _near_controlled_objective(state: Dictionary, squad: int) -> bool:
	var owner := _owner(state, squad)
	for objective_var: Variant in state.get("mission", {}).get("objectives", []):
		if not objective_var is Dictionary:
			continue
		var objective: Dictionary = objective_var
		if not objective.has("kind") or int(objective.get("controller", 0)) != owner:
			continue
		for unit: Dictionary in _units(state, squad, true):
			if Objectives.in_range(unit, objective):
				return true
	return false

# ---------------------------------------------------------------------------
# Marks (phase / turn / round bookkeeping)
# ---------------------------------------------------------------------------

static func _phase_key(state: Dictionary) -> String:
	return "%d:%s" % [_turn(state), _phase(state)]

static func _mark(state: Dictionary, table: String, kind: String, squad: int) -> Dictionary:
	var record: Variant = state.get("tyranids", {}).get(table, {}).get("%s:%d" % [kind, squad], {})
	return record if record is Dictionary else {}

static func _set_mark(state: Dictionary, table: String, kind: String, squad: int, owner: int, payload: Dictionary) -> void:
	ensure_state(state)
	var record := {"owner": owner}
	record.merge(payload, true)
	state.tyranids[table]["%s:%d" % [kind, squad]] = record

static func _set_phase_mark(state: Dictionary, kind: String, squad: int, owner: int, payload: Dictionary = {}) -> void:
	var record := {"phase_key": _phase_key(state)}
	record.merge(payload, true)
	_set_mark(state, "phase_marks", kind, squad, owner, record)

static func _phase_mark_active(state: Dictionary, kind: String, squad: int) -> bool:
	var record := _mark(state, "phase_marks", kind, squad)
	return not record.is_empty() and str(record.get("phase_key", "")) == _phase_key(state)

static func _set_turn_mark(state: Dictionary, kind: String, squad: int, owner: int, payload: Dictionary = {}) -> void:
	var record := {"turn": _turn(state)}
	record.merge(payload, true)
	_set_mark(state, "turn_marks", kind, squad, owner, record)

static func _turn_mark_active(state: Dictionary, kind: String, squad: int) -> bool:
	var record := _mark(state, "turn_marks", kind, squad)
	return not record.is_empty() and int(record.get("turn", -1)) == _turn(state)

static func _used_round(state: Dictionary, kind: String, player: int) -> bool:
	var key := "%s:%d:%d" % [kind, player, _round(state)]
	return int(state.get("tyranids", {}).get("used_round", {}).get(key, 0)) > 0

static func _used_turn(state: Dictionary, kind: String, player: int) -> bool:
	var key := "%s:%d:%d" % [kind, player, _turn(state)]
	return int(state.get("tyranids", {}).get("used_turn", {}).get(key, 0)) > 0

static func _disrupted(state: Dictionary, squad: int) -> bool:
	var record: Variant = state.get("tyranids", {}).get("disrupted", {}).get(squad, {})
	if not record is Dictionary:
		return false
	return _turn(state) <= int(record.get("until_turn", -1))

# ---------------------------------------------------------------------------
# Combat hooks (consumed by faction_registry.gd)
# ---------------------------------------------------------------------------

static func hit_bonus(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool) -> int:
	if not enabled(state):
		return 0
	var modifier := 0
	# Node Lash (Neurotyrant leading): +1 Hit for attacks made by that unit.
	if _leading(state, squad, "neurotyrant"):
		modifier += 1
	# Feeding Frenzy (Psychophage): +1 Hit in melee against a unit below Starting Strength.
	if melee and _squad_has_slug(state, squad, "psychophage") and _below_starting_strength(state, target_squad):
		modifier += 1
	# Airborne Predator (Hive Crone): +1 Hit with ranged attacks targeting a unit that can FLY.
	if not melee and state.get("units", {}).has(model) and _slug(state.units[model]) == "hive-crone":
		if _squad_has_keyword(state, target_squad, "FLY"):
			modifier += 1
	# Encephalic Diffusion (Maleceptor): enemy units within 6" subtract 1 from Hit rolls.
	if _within_enemy_aura(state, squad, "maleceptor", 6.0):
		modifier -= 1
	# Psychological Saboteur (Neurolictor): Battle-shocked enemies within 12" subtract 1 from Hit rolls.
	if _battle_shocked(state, squad) and _within_enemy_aura(state, squad, "neurolictor", 12.0):
		modifier -= 1
	# Hypnotic Gaze (Broodlord): the selected enemy unit subtracts 1 from Hit rolls this phase.
	if _phase_mark_active(state, "hypnotic-gaze", squad):
		modifier -= 1
	return modifier

static func defender_hit_modifier(_state: Dictionary, _target_squad: int, _melee: bool) -> int:
	# No Tyranid datasheet ability penalises attacks against the unit; the faction's
	# hit-roll debuffs are attacker-side and are handled in hit_bonus().
	return 0

static func hit_reroll(state: Dictionary, squad: int, model: int, target_squad: int, _melee: bool, _weapon_keywords: Dictionary = {}) -> String:
	if not enabled(state) or not state.get("units", {}).has(model):
		return "none"
	# Alpha Leader (Old One Eye leading): re-roll the Hit roll.
	if _leading(state, squad, "old-one-eye"):
		return "failed"
	# Vanguard Predator (Genestealers): re-roll a Hit roll of 1.
	if _squad_has_slug(state, squad, "genestealers"):
		return "ones"
	# Symbiotic Targeting (Exocrine): friendly Tyranids re-roll Hit rolls of 1 against the marked unit.
	var symbiotic := _mark(state, "phase_marks", "symbiotic-targeting", target_squad)
	if not symbiotic.is_empty() and str(symbiotic.get("phase_key", "")) == _phase_key(state):
		if _squad_is_tyranids(state, squad) and int(symbiotic.get("owner", -1)) == _owner(state, squad):
			return "ones"
	# Singular Purpose (Norn): re-roll the Hit roll against the selected enemy unit.
	if _singular_purpose_enemy(state, squad) == target_squad:
		return "failed"
	return "none"

static func wound_reroll(state: Dictionary, squad: int, model: int, target_squad: int, _melee: bool) -> String:
	if not enabled(state) or not state.get("units", {}).has(model):
		return "none"
	# Vanguard Predator (Genestealers): re-roll a Wound roll of 1 against a target near an objective.
	if _squad_has_slug(state, squad, "genestealers") and _near_any_objective(state, target_squad):
		return "ones"
	# Singular Purpose (Norn): re-roll the Wound roll against the selected enemy unit.
	if _singular_purpose_enemy(state, squad) == target_squad:
		return "failed"
	return "none"

static func attacker_wound_modifier(state: Dictionary, squad: int, _model: int, target_squad: int, melee: bool) -> int:
	if not enabled(state):
		return 0
	var modifier := 0
	# Node Lash (Neurotyrant leading): +1 Wound against a Battle-shocked target.
	if _leading(state, squad, "neurotyrant") and _battle_shocked(state, target_squad):
		modifier += 1
	# Feeding Frenzy (Psychophage): +1 Wound in melee if the target is also Below Half-strength.
	if melee and _squad_has_slug(state, squad, "psychophage") and _below_half_strength(state, target_squad):
		modifier += 1
	# Psychological Saboteur (Neurolictor): friendly Tyranids add 1 to Wound rolls against the Battle-shocked enemy.
	if _squad_is_tyranids(state, squad) and _battle_shocked(state, target_squad):
		if _within_enemy_aura(state, target_squad, "neurolictor", 12.0):
			modifier += 1
	# Encephalic Diffusion (Maleceptor): a Below Half-strength enemy within 6" subtracts 1 from Wound rolls.
	if _below_half_strength(state, squad) and _within_enemy_aura(state, squad, "maleceptor", 6.0):
		modifier -= 1
	return modifier

static func free_damage_reroll(_state: Dictionary, _model: int, _target_squad: int, _melee: bool) -> bool:
	# No current Tyranids datasheet ability grants a free Damage re-roll.
	return false

static func apply_weapon_bonuses(state: Dictionary, squad: int, _model: int, target_squad: int, melee: bool, profile: Dictionary) -> void:
	if not enabled(state):
		return
	# Paroxysm (Winged Hive Tyrant) is an enemy-side debuff; apply before the faction check.
	if _phase_mark_active(state, "paroxysm", squad) and profile.get("attacks") is int:
		profile["attacks"] = maxi(1, int(profile.get("attacks", 1)) - 1)
	if not _squad_is_tyranids(state, squad):
		return
	if not profile.has("keywords") or not profile["keywords"] is Dictionary:
		profile["keywords"] = {}
	var keywords: Dictionary = profile["keywords"]
	# Onslaught (Hive Tyrant aura): friendly Tyranids within 6" gain [ASSAULT] and [LETHAL HITS] on ranged weapons.
	if not melee and _within_aura(state, squad, "hive-tyrant", 6.0):
		keywords["assault"] = true
		keywords["lethal-hits"] = true
	# Brood Progenitor (Tervigon aura): friendly Termagants within 6" gain [LETHAL HITS] on ranged weapons.
	if not melee and _squad_has_slug(state, squad, "termagants"):
		if _within_aura(state, squad, "tervigon", 6.0):
			keywords["lethal-hits"] = true
	# Alpha Warrior (Winged Tyranid Prime leading, Tyranid Prime with Lash Whip): [SUSTAINED HITS 1].
	if _leading(state, squad, "winged-tyranid-prime") or _squad_has_slug(state, squad, "tyranid-prime-with-lash-whip"):
		keywords["sustained-hits"] = maxi(1, int(keywords.get("sustained-hits", 0)))
	# Vicious Insight (Broodlord leading): weapons in that unit have [DEVASTATING WOUNDS].
	if _leading(state, squad, "broodlord"):
		keywords["devastating-wounds"] = true
	# Alpha Invader (Hyperadapted Raveners): [SUSTAINED HITS 1].
	if _squad_has_slug(state, squad, "hyperadapted-raveners"):
		keywords["sustained-hits"] = maxi(1, int(keywords.get("sustained-hits", 0)))
	# Adaptive Instincts (Tyranid Warriors with melee bio-weapons): +1 Strength when chosen.
	if melee and _adaptive_instinct_mode(state, squad) == "strength":
		profile["strength"] = int(profile.get("strength", 0)) + 1
	# Bio-stimulus (Psychophage): friendly Tyranids melee attacks against the marked unit improve AP by 1.
	var stimulus := _mark(state, "turn_marks", "bio-stimulus", target_squad)
	if melee and not stimulus.is_empty() and int(stimulus.get("turn", -1)) == _turn(state):
		if int(stimulus.get("owner", -1)) == _owner(state, squad):
			profile["ap"] = int(profile.get("ap", 0)) - 1
	profile["keywords"] = keywords

# ---------------------------------------------------------------------------
# Movement and charge hooks
# ---------------------------------------------------------------------------

static func charge_modifier(state: Dictionary, squad: int) -> int:
	if not enabled(state):
		return 0
	# Disruption Bombardment (Barbgaunts): -2 to Charge rolls while disrupted.
	return -2 if _disrupted(state, squad) else 0

static func can_reroll_advance(_state: Dictionary, _squad: int) -> bool:
	# No current Tyranids datasheet ability grants an Advance re-roll.
	return false

static func can_reroll_charge(_state: Dictionary, _squad: int) -> bool:
	# No current Tyranids datasheet ability grants a Charge re-roll.
	return false

static func charge_after_advance(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Bounding Leap (Hormagaunts).
	return _squad_has_slug(state, squad, "hormagaunts")

static func charge_after_fallback(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Adaptable Predators (Tyranid Warriors with ranged bio-weapons).
	return _squad_has_slug(state, squad, "tyranid-warriors-with-ranged-bio-weapons")

static func shoot_after_fallback(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Adaptable Predators (Tyranid Warriors with ranged bio-weapons).
	return _squad_has_slug(state, squad, "tyranid-warriors-with-ranged-bio-weapons")

static func charge_blocked(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Winged Swarm (Gargoyles) and Subterranean Tunnels (Trygon) both bar a charge this turn.
	return _turn_mark_active(state, "winged-swarm", squad) or _turn_mark_active(state, "subterranean-tunnels", squad)

static func move_bonus(_state: Dictionary, _squad: int) -> float:
	# No current Tyranids datasheet ability increases Move.
	return 0.0

static func move_penalty(state: Dictionary, squad: int) -> float:
	if not enabled(state):
		return 0.0
	# Disruption Bombardment (Barbgaunts): -2" Move while disrupted.
	return -2.0 if _disrupted(state, squad) else 0.0

static func advance_bonus(state: Dictionary, squad: int) -> int:
	if not enabled(state):
		return 0
	# Disruption Bombardment (Barbgaunts): -2 to Advance rolls while disrupted.
	return -2 if _disrupted(state, squad) else 0

# ---------------------------------------------------------------------------
# Defence hooks
# ---------------------------------------------------------------------------

static func unit_has_stealth(state: Dictionary, target_squad: int) -> bool:
	if not enabled(state) or not _squad_is_tyranids(state, target_squad):
		return false
	# Foul Spores (Venomthropes aura): friendly Tyranids within 6" have Stealth.
	return _within_aura(state, target_squad, "venomthropes", 6.0)

static func unit_has_cover(_state: Dictionary, _target_squad: int) -> bool:
	# No Tyranids datasheet ability currently grants the Benefit of Cover.
	return false

static func ignores_cover(state: Dictionary, _squad: int, target_squad: int, melee: bool) -> bool:
	if not enabled(state) or melee:
		return false
	# Burning Spray (Pyrovores): the hit enemy unit cannot have the Benefit of Cover until end of phase.
	return _phase_mark_active(state, "burning-spray", target_squad)

static func invulnerable_save_override(state: Dictionary, unit: Dictionary, _melee: bool) -> int:
	if not enabled(state) or not unit is Dictionary:
		return 0
	var squad := int(unit.get("squad", -1))
	# Warp Field (Zoanthropes aura): friendly Tyranids within 6" have a 6+ invulnerable save.
	if _squad_is_tyranids(state, squad) and _within_aura(state, squad, "zoanthropes", 6.0):
		return 6
	return 0

static func feels_no_pain_for_unit(state: Dictionary, unit: Dictionary) -> Array:
	var result: Array = []
	if not enabled(state) or not unit is Dictionary:
		return result
	var slug := _slug(unit)
	var squad := int(unit.get("squad", -1))
	# Unnatural Resilience (Norn Emissary): Feel No Pain 4+ against mortal wounds.
	if slug == "norn-emissary":
		result.append({"target": 4, "against": "mortal"})
	# Singular Purpose objective mode (Norn): Feel No Pain 5+ within range of the selected objective.
	if slug in ["norn-emissary", "norn-assimilator"] and _singular_purpose_objective_in_range(state, unit):
		result.append({"target": 5, "against": "any"})
	# Guardian Organism (Tyrant Guard): a leading Character gains Feel No Pain 5+.
	if _has_keyword(unit, "CHARACTER"):
		var role := str(unit.get("attachment_role", ""))
		if _squad_has_slug(state, squad, "tyrant-guard"):
			if role in ["leader", "support"] or bool(state.get("squads", {}).get(squad, {}).get("attached", false)):
				result.append({"target": 5, "against": "any"})
	return result

static func leadership_override(state: Dictionary, squad: int, base_ld: int) -> int:
	if not enabled(state):
		return base_ld
	# Fear of the Unseen (Deathleaper): enemy units within 6" worsen Leadership by 1.
	if _within_enemy_aura(state, squad, "deathleaper", 6.0):
		return base_ld + 1
	return base_ld

# ---------------------------------------------------------------------------
# Stratagem cost hooks
# ---------------------------------------------------------------------------

static func _discount_source(state: Dictionary, player: int, squad: int, stratagem_id: String) -> String:
	if not enabled(state) or _owner(state, squad) != player:
		return ""
	# Pheromone Trail (Lictor): once per battle round, Rapid Ingress on this unit for 0CP.
	if stratagem_id == "rapid-ingress" and _squad_has_slug(state, squad, "lictor"):
		if not _used_round(state, "pheromone-trail", player):
			return "pheromone-trail"
	# Hypersensory Array (Hyperadapted Raveners): once per battle round, Rapid Ingress/Heroic Intervention -1 CP.
	if stratagem_id in ["rapid-ingress", "heroic-intervention"] and _squad_has_slug(state, squad, "hyperadapted-raveners"):
		if not _used_round(state, "hypersensory-array", player):
			return "hypersensory-array"
	# Pouncing Leap (Von Ryan's Leapers): Heroic Intervention -1 CP, re-usable.
	if stratagem_id == "heroic-intervention" and _squad_has_slug(state, squad, "von-ryans-leapers"):
		return "pouncing-leap"
	# Hive Defences (Sporocyst): Fire Overwatch for 0CP, once per turn.
	if stratagem_id == "fire-overwatch" and _squad_has_slug(state, squad, "sporocyst"):
		if not _used_turn(state, "hive-defences", player):
			return "hive-defences"
	# Will of the Hive Mind (Hive Tyrant / Winged Hive Tyrant): once per battle round, -1 CP for a nearby Tyranids unit.
	if _squad_is_tyranids(state, squad) and not _used_round(state, "will-of-the-hive-mind", player):
		if _within_aura(state, squad, "hive-tyrant", 12.0) or _within_aura(state, squad, "winged-hive-tyrant", 12.0):
			return "will-of-the-hive-mind"
	return ""

static func stratagem_cp_discount(state: Dictionary, player: int, squad: int, stratagem_id: String = "") -> int:
	if not enabled(state):
		return 0
	return 1 if not _discount_source(state, player, squad, stratagem_id).is_empty() else 0

static func consume_stratagem_cp_discount(state: Dictionary, player: int, squad: int, stratagem_id: String = "") -> void:
	if not enabled(state):
		return
	ensure_state(state)
	var source := _discount_source(state, player, squad, stratagem_id)
	if source in ["pheromone-trail", "hypersensory-array", "will-of-the-hive-mind"]:
		state.tyranids.used_round["%s:%d:%d" % [source, player, _round(state)]] = 1
	elif source == "hive-defences":
		state.tyranids.used_turn["hive-defences:%d:%d" % [player, _turn(state)]] = 1

# ---------------------------------------------------------------------------
# Faction-integration helpers (reused by tyranids_rules.gd)
# ---------------------------------------------------------------------------

static func psychic_terror_penalty(state: Dictionary, owner: int) -> int:
	if not enabled(state) or owner not in [1, 2]:
		return 0
	# Psychic Terror (Neurotyrant): -1 to the Shadow in the Warp battle-shock test.
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("owner", -2)) == owner and int(unit.get("wounds", 0)) > 0 and _slug(unit) == "neurotyrant":
			return -1
	return 0

static func shadow_in_the_warp_penalty(state: Dictionary, owner: int) -> int:
	return -1 + psychic_terror_penalty(state, owner)

static func domination_of_the_hive_mind_active(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not _squad_is_tyranids(state, squad):
		return false
	# Domination of the Hive Mind (The Swarmlord): friendly Tyranids within 9" are in Synapse Range.
	return _within_aura(state, squad, "the-swarmlord", 9.0)

static func neurocytes_grants_synapse(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "neurogaunts"):
		return false
	# Neurocytes: while within Synapse Range of a friendly Tyranids unit (excluding Neurogaunts), gain Synapse.
	# The proximity test is self-contained because in_synapse_range() calls this function; delegating
	# back to it would recurse.
	var owner := _owner(state, squad)
	for unit_key: Variant in state.get("units", {}):
		var source: Dictionary = state.units[unit_key]
		if int(source.get("owner", -2)) != owner or int(source.get("wounds", 0)) <= 0:
			continue
		if _slug(source) == "neurogaunts" or not _has_keyword(source, "SYNAPSE"):
			continue
		var radius := 9.0 if str(source.get("enhancement_id", "")) == "synaptic-linchpin" else 6.0
		for member: Dictionary in _units(state, squad, true):
			if Geometry.edge(source, member) <= radius + 0.001:
				return true
	return false

static func neuroloid_active(state: Dictionary, squad: int) -> bool:
	var record: Variant = state.get("tyranids", {}).get("neuroloids", {}).get(squad, {})
	if not record is Dictionary:
		return false
	# Neuroloids last until the start of the owner's next Command phase (the opponent's next turn).
	return _turn(state) <= int(record.get("turn", -1)) + 1

static func set_neuroloids(state: Dictionary, squad: int, targets: Array) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "neurotyrant"):
		return {"error": "Neuroloids requires a Neurotyrant."}
	if _phase(state) != "command" or _owner(state, squad) != int(state.get("active", -1)):
		return {"error": "Neuroloids is used in your Command phase."}
	if targets.size() > 2:
		return {"error": "Neuroloids can select at most two friendly Tyranids units."}
	ensure_state(state)
	var owner := _owner(state, squad)
	for target_var: Variant in targets:
		var target := int(target_var)
		if not _squad_is_tyranids(state, target) or _owner(state, target) != owner:
			return {"error": "Neuroloids targets friendly Tyranids units only."}
		if not _within_range(state, squad, target, 18.0):
			return {"error": "Neuroloids targets must be within 18\" of the Neurotyrant's unit."}
	for target_var: Variant in targets:
		state.tyranids.neuroloids[int(target_var)] = {"turn": _turn(state), "owner": owner, "source": squad}
	return {"ok": true, "targets": targets}

# ---------------------------------------------------------------------------
# Phase helpers
# ---------------------------------------------------------------------------

static func hive_commander_active(state: Dictionary, owner: int) -> bool:
	if not enabled(state) or owner not in [1, 2]:
		return false
	# Hive Commander (The Swarmlord): on the battlefield at the start of your Command phase.
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("owner", -2)) == owner and int(unit.get("wounds", 0)) > 0 and _slug(unit) == "the-swarmlord":
			return true
	return false

static func hive_commander_cp(state: Dictionary, owner: int) -> int:
	if not hive_commander_active(state, owner):
		return 0
	return 0 if _used_turn(state, "hive-commander", owner) else 1

static func malign_presence_cost_increase(state: Dictionary, model: int, target_squad: int) -> int:
	if not enabled(state) or not state.get("units", {}).has(model):
		return 0
	var unit: Dictionary = state.units[model]
	if _slug(unit) != "the-swarmlord" or int(unit.get("wounds", 0)) <= 0:
		return 0
	var owner := int(unit.get("owner", -1))
	var warlord := bool(unit.get("warlord", false))
	var record: Variant = state.get("unit_abilities", {}).get("warlords", {}).get(owner, -1)
	if int(record) == model:
		warlord = true
	if not warlord:
		return 0
	# Malign Presence: opponent stratagems targeting a unit within 12" cost 1CP more.
	return 1 if _owner(state, target_squad) != owner and Geometry.distance_to_target(state, unit, target_squad) <= 12.001 else 0

static func unstoppable_monster_heal(state: Dictionary, squad: int, d3_roller: Callable) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "old-one-eye") or not d3_roller.is_valid():
		return 0
	var healed := 0
	var amount := clampi(int(d3_roller.call()), 1, 3)
	for unit: Dictionary in _units(state, squad, true):
		if _slug(unit) != "old-one-eye" or healed >= amount:
			continue
		var missing := int(unit.get("max_wounds", unit.get("wounds", 0))) - int(unit.get("wounds", 0))
		var delta := mini(missing, amount - healed)
		unit.wounds = int(unit.get("wounds", 0)) + maxi(0, delta)
		healed += maxi(0, delta)
	return healed

static func spawn_termagants(state: Dictionary, tervigon_squad: int, termagant_squad: int, d3_roller: Callable) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, tervigon_squad, "tervigon"):
		return {"error": "Spawn Termagants requires a Tervigon."}
	if _phase(state) != "command" or _owner(state, tervigon_squad) != int(state.get("active", -1)):
		return {"error": "Spawn Termagants is used in your Command phase."}
	if not _squad_has_slug(state, termagant_squad, "termagants") or _owner(state, termagant_squad) != _owner(state, tervigon_squad):
		return {"error": "Spawn Termagants targets a friendly Termagants unit."}
	if not _within_range(state, tervigon_squad, termagant_squad, 6.0):
		return {"error": "The Termagants unit must be within 6\" of the Tervigon."}
	var key := "spawn-termagants:%d" % termagant_squad
	if _phase_mark_active(state, key, termagant_squad):
		return {"error": "That Termagants unit has already been selected this phase."}
	ensure_state(state)
	_set_phase_mark(state, key, termagant_squad, _owner(state, tervigon_squad))
	var amount := (clampi(int(d3_roller.call()), 1, 3) if d3_roller.is_valid() else 1) + 3
	return {"ok": true, "models": amount}

static func apply_hypnotic_gaze(state: Dictionary, squad: int, enemy_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "broodlord"):
		return {"error": "Hypnotic Gaze requires a Broodlord."}
	if _phase(state) != "fight":
		return {"error": "Hypnotic Gaze is used at the start of the Fight phase."}
	if not _squad_slug_in_engagement(state, squad, "broodlord", enemy_squad):
		return {"error": "Hypnotic Gaze targets an enemy unit within Engagement Range of the Broodlord."}
	ensure_state(state)
	_set_phase_mark(state, "hypnotic-gaze", enemy_squad, _owner(state, squad))
	return {"ok": true}

static func paroxysm_resolve(state: Dictionary, squad: int, enemy_squad: int, d6_roller: Callable, d3_roller: Callable) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "winged-hive-tyrant"):
		return {"error": "Paroxysm requires a Winged Hive Tyrant."}
	if _phase(state) != "fight":
		return {"error": "Paroxysm is used at the start of the Fight phase."}
	if not _within_range(state, squad, enemy_squad, 12.0):
		return {"error": "Paroxysm targets an enemy unit within 12\"."}
	if not d6_roller.is_valid():
		return {"error": "Paroxysm requires a D6 roller."}
	var roll := clampi(int(d6_roller.call()), 1, 6)
	if roll == 1:
		var self_mortals := clampi(int(d3_roller.call()), 1, 3) if d3_roller.is_valid() else 1
		return {"ok": true, "self_mortal_wounds": self_mortals, "attacks_penalty": 0}
	ensure_state(state)
	_set_phase_mark(state, "paroxysm", enemy_squad, _owner(state, squad))
	return {"ok": true, "self_mortal_wounds": 0, "attacks_penalty": 1}

static func spirit_leech_resolve(state: Dictionary, squad: int, enemy_squad: int, d3_roller: Callable) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "zoanthropes"):
		return {"error": "Spirit Leech requires Zoanthropes."}
	if not _squad_contains_neurothrope(state, squad):
		return {"error": "Spirit Leech requires the unit to contain a Neurothrope."}
	if not _within_range(state, squad, enemy_squad, 6.0):
		return {"error": "Spirit Leech requires the enemy unit within 6\"."}
	if not d3_roller.is_valid():
		return {"error": "Spirit Leech requires a D3 roller."}
	var amount := clampi(int(d3_roller.call()), 1, 3)
	return {"ok": true, "mortal_wounds": amount, "heal": amount}

static func _squad_contains_neurothrope(state: Dictionary, squad: int) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		if str(unit.get("model_name", "")).strip_edges().to_lower() == "neurothrope":
			return true
		if bool(unit.get("neurothrope", false)):
			return true
	return false

static func apply_burning_spray(state: Dictionary, squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "pyrovores"):
		return {"error": "Burning Spray requires Pyrovores."}
	if _phase(state) != "shooting" or _owner(state, squad) != int(state.get("active", -1)):
		return {"error": "Burning Spray is used after shooting in your Shooting phase."}
	ensure_state(state)
	_set_phase_mark(state, "burning-spray", target_squad, _owner(state, squad))
	return {"ok": true}

static func apply_symbiotic_targeting(state: Dictionary, squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "exocrine"):
		return {"error": "Symbiotic Targeting requires an Exocrine."}
	if _phase(state) != "shooting" or _owner(state, squad) != int(state.get("active", -1)):
		return {"error": "Symbiotic Targeting is used after shooting in your Shooting phase."}
	ensure_state(state)
	_set_phase_mark(state, "symbiotic-targeting", target_squad, _owner(state, squad))
	return {"ok": true}

static func apply_bio_stimulus(state: Dictionary, squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "psychophage"):
		return {"error": "Bio-stimulus requires a Psychophage."}
	if _phase(state) != "shooting" or _owner(state, squad) != int(state.get("active", -1)):
		return {"error": "Bio-stimulus is used after shooting in your Shooting phase."}
	ensure_state(state)
	_set_turn_mark(state, "bio-stimulus", target_squad, _owner(state, squad))
	return {"ok": true}

static func apply_death_scream(state: Dictionary, squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "screamer-killer"):
		return {"error": "Death Scream requires a Screamer-killer."}
	if _phase(state) != "shooting" or _owner(state, squad) != int(state.get("active", -1)):
		return {"error": "Death Scream is used after shooting in your Shooting Phase."}
	ensure_state(state)
	_set_phase_mark(state, "death-scream", target_squad, _owner(state, squad))
	return {"ok": true}

static func death_scream_test_modifier(state: Dictionary, target_squad: int) -> int:
	if not enabled(state):
		return 0
	return -1 if _phase_mark_active(state, "death-scream", target_squad) else 0

static func grisly_spectacle_targets(state: Dictionary, squad: int, destroyed_enemy_units: int = 1) -> Array[int]:
	var result: Array[int] = []
	if not enabled(state) or not _squad_has_slug(state, squad, "haruspex"):
		return result
	if _phase(state) != "fight" or destroyed_enemy_units <= 0:
		return result
	# Grisly Spectacle (Haruspex): after its attacks, each enemy unit within 6" takes a Battle-shock test.
	for squad_key: Variant in state.get("squads", {}):
		var enemy := int(squad_key)
		if int(state.squads[enemy].get("owner", -1)) == _owner(state, squad):
			continue
		if _within_range(state, squad, enemy, 6.0):
			result.append(enemy)
	return result

static func apply_disruption_bombardment(state: Dictionary, squad: int, enemy_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "barbgaunts"):
		return {"error": "Disruption Bombardment requires Barbgaunts."}
	if _phase(state) != "shooting" or _owner(state, squad) != int(state.get("active", -1)):
		return {"error": "Disruption Bombardment is used after shooting in your Shooting phase."}
	if not _squad_has_keyword(state, enemy_squad, "INFANTRY"):
		return {"error": "Disruption Bombardment only disrupts INFANTRY."}
	ensure_state(state)
	state.tyranids.disrupted[enemy_squad] = {"until_turn": _turn(state) + 1, "owner": _owner(state, squad)}
	return {"ok": true, "until_turn": _turn(state) + 1}

static func is_disrupted(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _disrupted(state, squad)

static func feeder_tendrils_cp(state: Dictionary, killer_squad: int, target_squad: int) -> int:
	if not enabled(state):
		return 0
	var has_feeder := _squad_has_slug(state, killer_squad, "lictor") or _squad_has_slug(state, killer_squad, "deathleaper")
	if _squad_has_slug(state, killer_squad, "neurolictor"):
		has_feeder = true
	# Feeder Tendrils: gain 1CP when this model destroys an enemy Character.
	return 1 if has_feeder and _squad_has_keyword(state, target_squad, "CHARACTER") else 0

static func pheromone_trail_available(state: Dictionary, player: int, squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "lictor"):
		return false
	return not _used_round(state, "pheromone-trail", player)

static func defensive_stance_overwatch_threshold(state: Dictionary, squad: int) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "hive-guard"):
		return 0
	# Defensive Stance (Hive Guard): Fire Overwatch hits on 5+, or 4+ on an objective you control.
	return 4 if _near_controlled_objective(state, squad) else 5

static func chitinous_horrors_halves_oc(state: Dictionary, enemy_squad: int) -> bool:
	if not enabled(state):
		return false
	# Chitinous Horrors (Ripper Swarms): halve the Objective Control of an engaged enemy unit.
	return _enemy_source_in_engagement(state, enemy_squad, "ripper-swarms")

static func chitinous_horrors_oc_multiplier(state: Dictionary, enemy_squad: int) -> float:
	return 0.5 if chitinous_horrors_halves_oc(state, enemy_squad) else 1.0

static func fear_of_the_unseen_forces_test(state: Dictionary, enemy_squad: int) -> bool:
	if not enabled(state) or _below_starting_strength(state, enemy_squad):
		return _within_enemy_aura(state, enemy_squad, "deathleaper", 6.0)
	return false

static func cannot_be_warlord(state: Dictionary, model: int) -> bool:
	if not enabled(state) or not state.get("units", {}).has(model):
		return false
	# Hunter Organism (Deathleaper / Neurolictor): this model cannot be your Warlord.
	return _slug(state.units[model]) in ["deathleaper", "neurolictor"]

static func death_from_below_available(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "raveners"):
		return false
	# Death From Below (Raveners): end of the opponent's turn, while not within Engagement Range.
	return _phase(state) == "end_turn" and _owner(state, squad) != int(state.get("active", -1)) and not _in_engagement(state, squad)

static func skulking_horrors_available(state: Dictionary, squad: int, enemy_squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "termagants"):
		return false
	# Skulking Horrors (Termagants): an enemy that ends a move within 8" triggers a D6" Normal move.
	return _phase(state) == "movement" and _owner(state, squad) != int(state.get("active", -1)) and not _in_engagement(state, squad) and _within_range(state, squad, enemy_squad, 8.0)

static func skulking_horrors_distance(roller: Callable) -> int:
	return clampi(int(roller.call()) if roller.is_valid() else 1, 1, 6)

static func winged_swarm_available(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "gargoyles"):
		return false
	return _phase(state) == "shooting" and _owner(state, squad) == int(state.get("active", -1)) and not _in_engagement(state, squad)

static func use_winged_swarm(state: Dictionary, squad: int) -> Dictionary:
	if not winged_swarm_available(state, squad):
		return {"error": "Winged Swarm requires Gargoyles after they shoot and outside Engagement Range."}
	ensure_state(state)
	_set_turn_mark(state, "winged-swarm", squad, _owner(state, squad))
	return {"ok": true, "distance": 6.0, "cannot_charge": true}

static func spore_mine_cysts_mortal_wounds(state: Dictionary, squad: int, roller: Callable) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "harpy") or not roller.is_valid():
		return 0
	var mortals := 0
	for _i in range(6):
		if clampi(int(roller.call()), 1, 6) >= 3:
			mortals += 1
	return mortals

static func spore_mine_cysts_spawn(state: Dictionary, squad: int, d3_roller: Callable) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "harpy"):
		return {"error": "Spore Mine Cysts requires a Harpy."}
	if _phase(state) != "fight" or _owner(state, squad) == int(state.get("active", -1)):
		return {"error": "Spore Mine Cysts spawn is used at the end of your opponent's Fight phase."}
	var owner := _owner(state, squad)
	if _used_turn(state, "spore-mine-cysts-spawn", owner):
		return {"error": "Only one model may use the Spore Mine Cysts spawn option each turn."}
	ensure_state(state)
	state.tyranids.used_turn["spore-mine-cysts-spawn:%d:%d" % [owner, _turn(state)]] = 1
	var models := clampi(int(d3_roller.call()), 1, 3) if d3_roller.is_valid() else 1
	return {"ok": true, "models": models, "setup_distance": 6.0, "enemy_distance": 8.0}

static func bio_minefield_blocks_advance(state: Dictionary, enemy_squad: int) -> bool:
	if not enabled(state):
		return false
	# Bio-minefield (Mucolid Spores / Spore Mines): enemies cannot start or end an Advance within 6".
	return _within_enemy_aura(state, enemy_squad, "mucolid-spores", 6.0) or _within_enemy_aura(state, enemy_squad, "spore-mines", 6.0)

static func floating_death_resolve(state: Dictionary, squad: int, d6_roller: Callable, d3_roller: Callable) -> Dictionary:
	var slug := ""
	if _squad_has_slug(state, squad, "mucolid-spores"):
		slug = "mucolid-spores"
	elif _squad_has_slug(state, squad, "spore-mines"):
		slug = "spore-mines"
	else:
		return {"error": "Floating Death requires Mucolid Spores or Spore Mines."}
	if not enabled(state) or not d6_roller.is_valid():
		return {"error": "Floating Death requires a D6 roller."}
	var victims: Array[int] = []
	for unit_key: Variant in state.get("units", {}):
		var model: Dictionary = state.units[unit_key]
		if int(model.get("squad", -1)) != squad or int(model.get("wounds", 0)) <= 0:
			continue
		if _nearest_enemy_squad_within(state, model, 3.0) >= 0:
			victims.append(int(unit_key))
	var events: Array = []
	var destroyed := 0
	var total_mortals := 0
	for model_id: int in victims:
		if int(state.units[model_id].get("wounds", 0)) <= 0:
			continue
		var target := _nearest_enemy_squad_within(state, state.units[model_id], 3.0)
		if target < 0:
			continue
		state.units[model_id].wounds = 0
		destroyed += 1
		var roll := clampi(int(d6_roller.call()), 1, 6)
		var mortals := 0
		if roll >= 2 and roll <= 5:
			mortals = clampi(int(d3_roller.call()), 1, 3) if slug == "mucolid-spores" and d3_roller.is_valid() else 1
		elif roll == 6:
			if slug == "mucolid-spores":
				mortals = clampi(int(d6_roller.call()), 1, 6)
			else:
				mortals = clampi(int(d3_roller.call()), 1, 3) if d3_roller.is_valid() else 1
		events.append({"target": target, "mortal_wounds": mortals})
		total_mortals += mortals
	return {"ok": true, "destroyed": destroyed, "mortal_wounds": total_mortals, "events": events}

static func aerial_seeding_available(state: Dictionary, squad: int, battle_round: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "tyrannocyte"):
		return false
	# Aerial Seeding (Tyrannocyte): may arrive in the Reinforcements step of the first three Movement phases.
	return battle_round >= 1 and battle_round <= 3

static func aerial_seeding_reserve_exempt(state: Dictionary, squad: int) -> bool:
	# Aerial Seeding (Tyrannocyte): this model does not count towards Reserve unit limits.
	return enabled(state) and _squad_has_slug(state, squad, "tyrannocyte")

static func blistering_assault_available(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "carnifexes"):
		return false
	return _phase(state) == "shooting" and _owner(state, squad) != int(state.get("active", -1))

static func blistering_assault_distance(roller: Callable) -> int:
	return clampi(int(roller.call()) if roller.is_valid() else 1, 1, 6) + 2

static func aggressive_leader_beast_available(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "tyranid-prime-with-lash-whip"):
		return false
	return _phase(state) == "shooting" and _owner(state, squad) != int(state.get("active", -1))

static func aggressive_leader_beast_distance(roller: Callable) -> int:
	return clampi(int(roller.call()) if roller.is_valid() else 1, 1, 6)

static func seed_spore_mines_count(state: Dictionary, squad: int) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "biovores"):
		return 0
	var count := 0
	for unit: Dictionary in _units(state, squad, true):
		if _slug(unit) == "biovores":
			count += 1
	return count

static func seed_spore_mines_available(state: Dictionary, player: int, squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "biovores"):
		return false
	if _phase(state) != "shooting" or player != int(state.get("active", -1)):
		return false
	return not _used_turn(state, "seed-spore-mines", player)

static func use_seed_spore_mines(state: Dictionary, squad: int) -> Dictionary:
	var owner := _owner(state, squad)
	if not seed_spore_mines_available(state, owner, squad):
		return {"error": "Seed Spore Mines requires Biovores in your Shooting phase, once per turn."}
	ensure_state(state)
	state.tyranids.used_turn["seed-spore-mines:%d:%d" % [owner, _turn(state)]] = 1
	return {"ok": true, "models": seed_spore_mines_count(state, squad), "range": 48.0, "enemy_distance": 8.0}

static func seed_mucolids_available(state: Dictionary, player: int, squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "sporocyst"):
		return false
	if _phase(state) != "shooting" or player != int(state.get("active", -1)):
		return false
	return not _used_turn(state, "seed-mucolids", player)

static func use_seed_mucolids(state: Dictionary, squad: int) -> Dictionary:
	var owner := _owner(state, squad)
	if not seed_mucolids_available(state, owner, squad):
		return {"error": "Seed Mucolids requires a Sporocyst in your Shooting phase, once per turn."}
	ensure_state(state)
	state.tyranids.used_turn["seed-mucolids:%d:%d" % [owner, _turn(state)]] = 1
	return {"ok": true, "models": 1, "range": 18.0, "enemy_distance": 8.0}

static func use_subterranean_tunnels(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "trygon"):
		return {"error": "Subterranean Tunnels requires a Trygon."}
	ensure_state(state)
	_set_turn_mark(state, "subterranean-tunnels", squad, _owner(state, squad))
	return {"ok": true, "setup_distance": 6.0, "cannot_charge": true}

static func subterranean_hunter_available(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "the-red-terror"):
		return false
	# Subterranean Hunter (The Red Terror): end of the Fight phase, while not within Engagement Range.
	return _phase(state) == "fight" and not _in_engagement(state, squad)

static func terror_from_the_deep_resolve(state: Dictionary, squad: int, d6_roller: Callable, d3_roller: Callable) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "mawloc"):
		return {"error": "Terror From The Deep requires a Mawloc."}
	if not d6_roller.is_valid():
		return {"error": "Terror From The Deep requires a D6 roller."}
	var events: Array = []
	var total_mortals := 0
	for squad_key: Variant in state.get("squads", {}):
		var enemy := int(squad_key)
		if int(state.squads[enemy].get("owner", -1)) == _owner(state, squad):
			continue
		if not _within_range(state, squad, enemy, 12.0):
			continue
		var roll := clampi(int(d6_roller.call()), 1, 6)
		var mortals := 0
		var forces_test := false
		if roll >= 2 and roll <= 4:
			mortals = clampi(int(d3_roller.call()), 1, 3) if d3_roller.is_valid() else 1
		elif roll >= 5:
			mortals = 3
			forces_test = true
		events.append({"target": enemy, "mortal_wounds": mortals, "battle_shock": forces_test})
		total_mortals += mortals
	return {"ok": true, "mortal_wounds": total_mortals, "events": events}

static func use_resilient_organism(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "tyrannofex"):
		return {"error": "Resilient Organism requires a Tyrannofex."}
	var key := "resilient-organism:%d" % squad
	if int(state.get("tyranids", {}).get("used_once", {}).get(key, 0)) > 0:
		return {"error": "Resilient Organism has already been used this battle."}
	ensure_state(state)
	state.tyranids.used_once[key] = 1
	return {"ok": true, "damage": 0}

static func resilient_organism_available(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "tyrannofex"):
		return false
	return int(state.get("tyranids", {}).get("used_once", {}).get("resilient-organism:%d" % squad, 0)) <= 0

static func grasping_tendrils_prevents_fallback(state: Dictionary, enemy_squad: int, d6_roller: Callable) -> bool:
	if not enabled(state) or _squad_has_keyword(state, enemy_squad, "TITANIC"):
		return false
	if not _enemy_source_in_engagement(state, enemy_squad, "toxicrene"):
		return false
	# Grasping Tendrils (Toxicrene): on a 3+ the selected enemy must Remain Stationary.
	return d6_roller.is_valid() and clampi(int(d6_roller.call()), 1, 6) >= 3

static func hypertoxic_miasma_resolve(state: Dictionary, squad: int, d6_roller: Callable, d3_roller: Callable) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "toxicrene"):
		return {"error": "Hypertoxic Miasma requires a Toxicrene."}
	if _phase(state) != "movement" or _owner(state, squad) != int(state.get("active", -1)):
		return {"error": "Hypertoxic Miasma is used at the end of your Movement phase."}
	if not d6_roller.is_valid():
		return {"error": "Hypertoxic Miasma requires a D6 roller."}
	var events: Array = []
	var total_mortals := 0
	for squad_key: Variant in state.get("squads", {}):
		var enemy := int(squad_key)
		if int(state.squads[enemy].get("owner", -1)) == _owner(state, squad):
			continue
		if not _within_range(state, squad, enemy, 6.0):
			continue
		var roll := clampi(int(d6_roller.call()), 1, 6)
		var mortals := 0
		if roll >= 2 and roll <= 3:
			mortals = 1
		elif roll >= 4 and roll <= 5:
			mortals = clampi(int(d3_roller.call()), 1, 3) if d3_roller.is_valid() else 1
		elif roll == 6:
			mortals = clampi(int(d6_roller.call()), 1, 6)
		events.append({"target": enemy, "mortal_wounds": mortals})
		total_mortals += mortals
	return {"ok": true, "mortal_wounds": total_mortals, "events": events}

static func hive_defences_available(state: Dictionary, player: int, squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "sporocyst"):
		return false
	# Hive Defences (Sporocyst): Fire Overwatch for 0CP, once per turn for this model.
	return not _used_turn(state, "hive-defences", player)

static func parasitic_infection_available(state: Dictionary, target_squad: int) -> bool:
	# Parasitic Infection (Parasite of Mortrex): only Infantry models destroyed by the barbed ovipositor spawn Rippers.
	return enabled(state) and _squad_has_keyword(state, target_squad, "INFANTRY")

static func parasitic_infection_spawn_count(d3_roller: Callable) -> int:
	return clampi(int(d3_roller.call()), 1, 3) if d3_roller.is_valid() else 1

static func it_itches_target(state: Dictionary, squad: int) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "parasite-of-mortrex") or _phase(state) != "fight":
		return -1
	return _engagement_enemy_squad(state, squad)

static func neural_disruption_forces_test(state: Dictionary, squad: int, enemy_squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "neurolictor"):
		return false
	# Neural Disruption (Neurolictor): Command phase, one enemy within 12" takes a Battle-shock test.
	if _phase(state) != "command" or _owner(state, squad) != int(state.get("active", -1)):
		return false
	return _within_range(state, squad, enemy_squad, 12.0)

static func choose_adaptive_instinct(state: Dictionary, squad: int, mode: String) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "tyranid-warriors-with-melee-bio-weapons"):
		return {"error": "Adaptive Instincts requires Tyranid Warriors with melee bio-weapons."}
	if _phase(state) != "fight":
		return {"error": "Adaptive Instincts is used in the Fight phase."}
	if mode not in ["strength", "toughness"]:
		return {"error": "Adaptive Instincts mode must be 'strength' or 'toughness'."}
	if _turn_mark_active(state, "adaptive-instincts", squad):
		return {"error": "Adaptive Instincts is once per turn for this unit."}
	ensure_state(state)
	_set_turn_mark(state, "adaptive-instincts", squad, _owner(state, squad), {"mode": mode})
	return {"ok": true, "mode": mode}

static func _adaptive_instinct_mode(state: Dictionary, squad: int) -> String:
	if not _turn_mark_active(state, "adaptive-instincts", squad):
		return ""
	return str(_mark(state, "turn_marks", "adaptive-instincts", squad).get("mode", ""))

static func adaptive_instinct_toughness_bonus(state: Dictionary, squad: int) -> int:
	return 1 if _adaptive_instinct_mode(state, squad) == "toughness" else 0

static func death_blow_resolve(d6_roller: Callable) -> bool:
	# Death Blow (Winged Tyranid Prime): on a 4+ the destroyed model fights once before removal.
	return d6_roller.is_valid() and clampi(int(d6_roller.call()), 1, 6) >= 4

static func set_singular_purpose(state: Dictionary, squad: int, kind: String, target_id: int) -> Dictionary:
	if not enabled(state):
		return {"error": "Tyranids rules are not enabled."}
	if not _squad_has_slug(state, squad, "norn-emissary") and not _squad_has_slug(state, squad, "norn-assimilator"):
		return {"error": "Singular Purpose requires a Norn Emissary or Norn Assimilator."}
	if kind not in ["enemy-unit", "objective"]:
		return {"error": "Singular Purpose kind must be 'enemy-unit' or 'objective'."}
	var key := "singular-purpose:%d" % squad
	if int(state.get("tyranids", {}).get("used_once", {}).get(key, 0)) > 0:
		return {"error": "Singular Purpose has already been selected."}
	ensure_state(state)
	state.tyranids.used_once[key] = 1
	state.tyranids.singular_purpose[squad] = {"kind": kind, "target": target_id, "owner": _owner(state, squad)}
	return {"ok": true, "kind": kind, "target": target_id}

static func singular_purpose(state: Dictionary, squad: int) -> Dictionary:
	var record: Variant = state.get("tyranids", {}).get("singular_purpose", {}).get(squad, {})
	return record if record is Dictionary else {}

static func _singular_purpose_enemy(state: Dictionary, squad: int) -> int:
	var record := singular_purpose(state, squad)
	if record.is_empty() or str(record.get("kind", "")) != "enemy-unit":
		return -1
	return int(record.get("target", -1))

static func _singular_purpose_objective_in_range(state: Dictionary, unit: Dictionary) -> bool:
	var squad := int(unit.get("squad", -1))
	var record := singular_purpose(state, squad)
	if record.is_empty() or str(record.get("kind", "")) != "objective":
		return false
	var index := int(record.get("target", -1))
	var objectives: Array = state.get("mission", {}).get("objectives", [])
	if index < 0 or index >= objectives.size():
		return false
	var objective: Variant = objectives[index]
	return objective is Dictionary and objective.has("kind") and Objectives.in_range(unit, objective)

static func singular_purpose_oc(state: Dictionary, model: int, base_oc: int) -> int:
	if not enabled(state) or not state.get("units", {}).has(model):
		return base_oc
	# Singular Purpose objective mode: Objective Control 15 while within range of the selected objective.
	return 15 if _singular_purpose_objective_in_range(state, state.units[model]) else base_oc

static func harpoon_barbs_resolve(state: Dictionary, squad: int, enemy_squad: int, d6_roller: Callable, damage_roller: Callable) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "norn-assimilator"):
		return {"error": "Harpoon Barbs requires a Norn Assimilator."}
	if not _squad_slug_in_engagement(state, squad, "norn-assimilator", enemy_squad):
		return {"error": "Harpoon Barbs requires the enemy unit within Engagement Range."}
	var owner := _owner(state, squad)
	if _used_turn(state, "harpoon-barbs", owner):
		return {"error": "Harpoon Barbs is once per turn."}
	if not d6_roller.is_valid():
		return {"error": "Harpoon Barbs requires a D6 roller."}
	ensure_state(state)
	state.tyranids.used_turn["harpoon-barbs:%d:%d" % [owner, _turn(state)]] = 1
	var roll := clampi(int(d6_roller.call()), 1, 6)
	if roll < 2:
		return {"ok": true, "mortal_wounds": 0}
	var mortals := clampi(int(damage_roller.call()), 1, 6) if damage_roller.is_valid() else 1
	return {"ok": true, "mortal_wounds": mortals}

static func mark_harpoon_hit(state: Dictionary, squad: int, target_squad: int) -> void:
	if not enabled(state):
		return
	ensure_state(state)
	_set_turn_mark(state, "harpooned", target_squad, _owner(state, squad))

static func harpooned_charge_modifier(state: Dictionary, squad: int, target_squad: int) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "norn-assimilator"):
		return 0
	if not (_squad_has_keyword(state, target_squad, "MONSTER") or _squad_has_keyword(state, target_squad, "VEHICLE")):
		return 0
	if not _turn_mark_active(state, "harpooned", target_squad):
		return 0
	if not _within_range(state, squad, target_squad, 12.0):
		return 0
	# Harpooned: +2 to Charge rolls, and the charge must end engaged with that Monster/Vehicle.
	return 2

static func swallow_whole_applies(state: Dictionary, target_squad: int, weapon_name: String) -> bool:
	if not enabled(state):
		return false
	if weapon_name.strip_edges().to_lower() != "gaping maw":
		return false
	if _squad_has_keyword(state, target_squad, "INFANTRY"):
		return true
	if _squad_has_keyword(state, target_squad, "MOUNTED"):
		return true
	return _squad_has_keyword(state, target_squad, "BEASTS")

static func swallow_whole_heal(d3_roller: Callable) -> int:
	return clampi(int(d3_roller.call()), 1, 3) + 2 if d3_roller.is_valid() else 3

# ---------------------------------------------------------------------------
# Round / turn lifecycle
# ---------------------------------------------------------------------------

static func start_battle_round(state: Dictionary) -> void:
	if not enabled(state):
		return
	ensure_state(state)
	var round_num := _round(state)
	if int(state.tyranids.get("round_seen", -1)) != round_num:
		state.tyranids["round_seen"] = round_num
		state.tyranids.used_round = {}
	# `start_battle_round` is delivered at every start_turn; clear per-turn marks once per turn.
	var turn_num := _turn(state)
	if int(state.tyranids.get("turn_seen", -1)) != turn_num:
		state.tyranids["turn_seen"] = turn_num
		state.tyranids.used_turn = {}
		state.tyranids.phase_marks = {}
		state.tyranids.turn_marks = {}

static func start_command(state: Dictionary) -> void:
	if not enabled(state):
		return
	ensure_state(state)
	var active := int(state.get("active", -1))
	if active not in [1, 2]:
		return
	# Prune Neuroloid tokens whose window ended with a previous turn.
	for target_var: Variant in state.tyranids.neuroloids.keys():
		var record: Variant = state.tyranids.neuroloids[target_var]
		if not record is Dictionary or _turn(state) > int(record.get("turn", -1)) + 1:
			state.tyranids.neuroloids.erase(target_var)
	var cp := hive_commander_cp(state, active)
	if cp > 0:
		state.tyranids.used_turn["hive-commander:%d:%d" % [active, _turn(state)]] = 1
		if state.has("cp"):
			state.cp[active] = int(state.cp.get(active, 0)) + cp

static func end_turn(state: Dictionary) -> void:
	if not enabled(state):
		return
	ensure_state(state)
	state.tyranids.used_turn = {}
	state.tyranids.phase_marks = {}
	state.tyranids.turn_marks = {}
	# Disruption Bombardment lasts until the end of the opponent's next turn.
	for enemy_var: Variant in state.tyranids.disrupted.keys():
		var record: Variant = state.tyranids.disrupted[enemy_var]
		if not record is Dictionary or _turn(state) >= int(record.get("until_turn", -1)):
			state.tyranids.disrupted.erase(enemy_var)
