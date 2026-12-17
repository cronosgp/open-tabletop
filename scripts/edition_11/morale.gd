extends RefCounted
## Per-model Leadership/OC overrides support preconfigured attached units.
const Ancient = preload("res://scripts/edition_11/ancient_rules.gd")
const EffectDescriptorEngine = preload("res://scripts/edition_11/effect_descriptor_engine.gd")
const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const UnitAbilities = preload("res://scripts/edition_11/unit_abilities.gd")
const FightQueue = preload("res://scripts/edition_11/fight_queue.gd")
const MarineEnhancements = preload("res://scripts/edition_11/stormlance_enhancements.gd")
const AncientFury = preload("res://scripts/edition_11/medusa_ancient_fury.gd")
const FenrisianWolves = preload("res://scripts/edition_11/fenrisian_wolves.gd")
const Scarabs = preload("res://scripts/edition_11/canoptek_scarab_swarms.gd")
const SilentKing = preload("res://scripts/edition_11/silent_king.gd")
const ImperialKnightsRules = preload("res://scripts/edition_11/imperial_knights_rules.gd")
const GreyKnightsRules = preload("res://scripts/edition_11/grey_knights_rules.gd")
const AdeptusCustodesRules = preload("res://scripts/edition_11/adeptus_custodes_rules.gd")
const LordsOfDread = preload("res://scripts/edition_11/lords_of_dread.gd")
const FactionRegistry = preload("res://scripts/edition_11/faction_registry.gd")
const MissionTwists = preload("res://scripts/edition_11/mission_twists.gd")

static func living(state: Dictionary, squad: int) -> Array[int]:
	var ids: Array[int] = []
	for id: int in state.units:
		if state.units[id].squad == squad and state.units[id].wounds > 0: ids.append(id)
	return ids

static func at_half_strength(state: Dictionary, squad: int) -> bool:
	var ids := living(state, squad)
	if ids.is_empty(): return false
	var starting: int = state.squads[squad].starting_strength
	if starting == 1:
		return int(state.units[ids[0]].wounds) * 2 <= int(state.units[ids[0]].max_wounds)
	return ids.size() * 2 <= starting

static func below_half_strength(state: Dictionary, squad: int) -> bool:
	var ids := living(state, squad)
	if ids.is_empty(): return false
	var starting: int = int(state.squads[squad].starting_strength)
	if starting == 1:
		return int(state.units[ids[0]].wounds) * 2 < int(state.units[ids[0]].max_wounds)
	return ids.size() * 2 < starting

static func below_starting_strength(state: Dictionary, squad: int) -> bool:
	var ids := living(state, squad)
	if ids.is_empty(): return false
	var starting: int = int(state.squads[squad].starting_strength)
	if starting == 1:
		return int(state.units[ids[0]].wounds) < int(state.units[ids[0]].max_wounds)
	return ids.size() < starting

static func nightmare_shroud_applies(state: Dictionary, squad: int) -> bool:
	if not UnitAbilities.enabled(state) or not state.squads.has(squad) or not below_starting_strength(state, squad):
		return false
	for other_squad: int in state.squads:
		if int(state.squads[other_squad].get("owner", -1)) == int(state.squads[squad].get("owner", -1)):
			continue
		if state.get("unit_abilities", {}).get("reserves", {}).has(other_squad):
			continue
		for source_model: int in UnitAbilities.sources(state, other_squad, "nightmare-shroud"):
			if not state.units[source_model].get("on_battlefield", true) or int(state.units[source_model].get("embarked_transport", -1)) >= 0:
				continue
			if Geometry.distance_to_target(state, state.units[source_model], squad) <= 6.0 + Geometry.EPSILON:
				return true
	return false

static func command_battle_shock_modifier(state: Dictionary, squad: int) -> int:
	if AdeptusCustodesRules.ignores_leadership_modifiers(state, squad) or FactionRegistry.hook_ignores_leadership_modifiers(state, squad):
		return 0
	return -1 if nightmare_shroud_applies(state, squad) else 0

static func needs_command_roll(state: Dictionary, squad: int) -> bool:
	return state.squads[squad].owner == state.active and not living(state, squad).is_empty() and (state.squads[squad].battle_shocked or at_half_strength(state, squad) or nightmare_shroud_applies(state, squad))

static func objective_control(state: Dictionary, id: int) -> int:
	if not state.units.has(id) or state.units[id].wounds <= 0 or not state.units[id].get("on_battlefield", true): return 0
	var squad_value: Dictionary = state.squads.get(state.units[id].squad, {}) if state.units[id].squad != null else {}
	if squad_value.is_empty(): return 0
	var squad: Dictionary = squad_value
	if squad.battle_shocked: return 0
	var value := int(state.units[id].get("objective_control", squad.stats.objective_control))
	if UnitAbilities.has(state, int(state.units[id].squad), "damaged-5") and UnitAbilities.identity(state.units[id]) != "hekaton-land-fortress" and int(state.units[id].get("wounds", 0)) <= 5: value = maxi(0, value - 3)
	if UnitAbilities.has(state, int(state.units[id].squad), "damaged-7") and int(state.units[id].get("wounds", 0)) <= 7: value = maxi(0, value - 4)
	if (UnitAbilities.has(state, int(state.units[id].squad), "damaged-8") or UnitAbilities.has(state, int(state.units[id].squad), "damaged-8-vault")) and int(state.units[id].get("wounds", 0)) <= 8: value = maxi(0, value - 4)
	if (UnitAbilities.has(state, int(state.units[id].squad), "damaged-9") or UnitAbilities.has(state, int(state.units[id].squad), "damaged-10")) and int(state.units[id].get("wounds", 0)) <= (10 if UnitAbilities.has(state, int(state.units[id].squad), "damaged-10") else 9): value = maxi(0, value - 5)
	if Scarabs.cryptek_sets_unit_oc(state, int(state.units[id].squad)): value = 1
	var chittering := Scarabs.chittering_penalty(state, id)
	if chittering > 0 and value > 0: value = maxi(1, value - chittering)
	value += Ancient.honour(state, state.units[id].squad) + AncientFury.objective_control_bonus(state, int(state.units[id].squad)) + ImperialKnightsRules.oc_bonus(state, id) + GreyKnightsRules.oc_bonus(state, id) + AdeptusCustodesRules.oc_bonus(state, id) + LordsOfDread.oc_bonus(state, state.units[id]) + FactionRegistry.hook_oc_bonus(state, id)
	if bool(state.units[id].get("drukhari_kabalite_icon", false)): value += 1
	value += UnitAbilities.carrier_wave_oc_bonus(state, id)
	value += FenrisianWolves.hunting_hounds_bonus(state, id)
	value += UnitAbilities.curse_of_the_wulfen_oc_bonus(state, id)
	if state.get("unit_abilities", {}).get("crusade_martial_honour", {}).has(id): value += 5
	if UnitAbilities.has(state, int(state.units[id].squad), "ravenwing-astartes-banner"): value += 1
	var lion_will: Dictionary = state.get("detachment_stratagems", {}).get("lion_will", {}).get(state.units[id].squad, {})
	if int(lion_will.get("turn", -1)) == int(state.get("turn", -2)) and int(lion_will.get("owner", -1)) == int(state.units[id].get("owner", -2)): value += 1
	var for_the_emperor: Dictionary = state.get("detachment_stratagems", {}).get("for_the_emperor", {}).get(state.units[id].squad, {})
	if int(for_the_emperor.get("turn", -1)) == int(state.get("turn", -2)) and int(for_the_emperor.get("owner", -1)) == int(state.units[id].get("owner", -2)): value += 1
	if MarineEnhancements.standard_bearer(state, id): value += 1
	if MarineEnhancements.active(state, int(state.units[id].squad), MarineEnhancements.IMMOVABLE_CONQUERORS): value += 1
	if UnitAbilities.seeker_of_the_unfound_active(state, id): value += 9
	value += MissionTwists.warlord_oc_bonus(state, id)
	# Authoritative oc_bonus descriptors are evaluated through the faction rules
	# dispatch above (AdMechRules.oc_bonus) so they are applied once.
	if terror_troops_applies(state, id): value -= 1
	if lord_of_pyroclasts_applies(state, id): value -= 1
	if UnitAbilities.black_rage_restricted(state, int(state.units[id].squad)): return 0
	return maxi(0, value)

static func lord_of_pyroclasts_applies(state: Dictionary, target: int) -> bool:
	if not state.get("unit_abilities", {}).has("implementation"): return false
	var enemy := int(state.units[target].squad)
	for source: int in state.units:
		var adrax: Dictionary = state.units[source]
		if adrax.wounds <= 0 or not adrax.get("on_battlefield", true) or adrax.owner == state.units[target].owner: continue
		if not UnitAbilities.has(state, int(adrax.squad), "lord-of-the-pyroclasts"): continue
		if FightQueue.engaged(state, enemy) and _unit_engaged_with(state, int(adrax.squad), enemy): return true
	return false

static func _unit_engaged_with(state: Dictionary, left: int, right: int) -> bool:
	for model: int in Geometry.alive(state, left):
		for target: int in Geometry.alive(state, right):
			if Geometry.within_engagement(state.units[model], state.units[target]): return true
	return false

static func terror_troops_applies(state: Dictionary, target: int) -> bool:
	if not state.get("unit_abilities", {}).has("implementation"): return false
	var defender: Dictionary = state.units[target]
	for source: int in state.units:
		var reiver: Dictionary = state.units[source]
		if reiver.wounds <= 0 or not reiver.get("on_battlefield", true) or reiver.owner == defender.owner: continue
		if str(reiver.get("definition_id", "")).get_slice(":", 3) != "reiver-squad": continue
		if reiver.squad not in state.squads or defender.squad not in state.squads: continue
		if Geometry.edge(reiver, defender) <= 3.0 + Geometry.EPSILON: return true
	return false

static func can_start_action(state: Dictionary, squad: int) -> bool:
	# Morale gate only; phase, move type and action-specific gates are separate.
	return not living(state, squad).is_empty() and not state.squads[squad].battle_shocked

static func can_target_with_friendly_stratagem(state: Dictionary, squad: int) -> bool:
	return not living(state, squad).is_empty() and not state.squads[squad].battle_shocked

static func resolve_command(state: Dictionary, roller: Callable) -> Dictionary:
	# Build results first: a bad dice provider must not partially change morale.
	var results: Array[Dictionary] = []
	for squad: int in state.squads:
		if not needs_command_roll(state, squad): continue
		var modifier := command_battle_shock_modifier(state, squad)
		var result := roll_battle_shock(state, squad, roller, modifier)
		if not result.error.is_empty(): return result
		results.append(result)
	return {"error": "", "results": results}

static func leadership(state: Dictionary, squad: int) -> Dictionary:
	var target: Variant = null
	for model: int in living(state, squad):
		var leadership: Variant = state.units[model].get("leadership_target", state.squads[squad].stats.get("leadership_target"))
		if not (leadership is int or leadership is float) or not is_finite(leadership) or leadership != floor(leadership) or leadership < 2 or leadership > 12: return {"error": "Unresolved model Leadership characteristic."}
		if UnitAbilities.seeker_of_the_unfound_active(state, model): leadership = mini(int(leadership), 5)
		if MarineEnhancements.standard_bearer(state, model): leadership = maxi(2, int(leadership) - 1)
		leadership = mini(12, int(leadership) + AncientFury.leadership_bonus(state, squad))
		leadership = clampi(int(leadership) + SilentKing.leadership_delta(state, squad) + ImperialKnightsRules.leadership_bonus(state, model), 2, 12)
		target = leadership if target == null else mini(int(target), int(leadership))
	if not (target is int or target is float) or not is_finite(target) or target != floor(target) or target < 2 or target > 12:
		return {"error": "Battle-shock requires a resolved Leadership characteristic."}
	return {"error": "", "target": int(target)}

static func roll_battle_shock(state: Dictionary, squad: int, roller: Callable, modifier: int = 0) -> Dictionary:
	var profile := leadership(state, squad)
	if not profile.error.is_empty(): return profile
	if not roller.is_valid(): return {"error": "Battle-shock requires host dice."}
	var rolls: Array[int] = []
	for die in range(2):
		var value: Variant = roller.call()
		if not value is int or value < 1 or value > 6: return {"error": "Dice provider must return an integer from 1 to 6."}
		rolls.append(value)
	return {"error": "", "squad": squad, "rolls": rolls, "target": profile.target, "modifier": modifier, "modified_total": rolls[0] + rolls[1] + modifier, "passed": rolls[0] + rolls[1] + modifier >= profile.target}

static func roll_leadership_test(state: Dictionary, squad: int, roller: Callable, modifier: int = 0) -> Dictionary:
	var profile := leadership(state, squad)
	if not profile.error.is_empty(): return profile
	if not roller.is_valid(): return {"error": "The Leadership test requires host dice."}
	var rolls: Array[int] = []
	for _die in range(2):
		var value: Variant = roller.call()
		if not value is int or value < 1 or value > 6: return {"error": "Dice provider must return an integer from 1 to 6."}
		rolls.append(value)
	return {"error": "", "squad": squad, "rolls": rolls, "target": profile.target, "modifier": modifier, "modified_total": rolls[0] + rolls[1] + modifier, "passed": rolls[0] + rolls[1] + modifier >= profile.target}
