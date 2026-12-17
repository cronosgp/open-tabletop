extends RefCounted
const UnitPrevention = preload("res://scripts/edition_11/unit_prevention.gd")
const ReactionState = preload("res://scripts/edition_11/core_reaction_state.gd")
## Core e11 reaction stratagems and their shared decision flows.
const A = preload("res://scripts/edition_11/unit_abilities.gd")
const G = preload("res://scripts/edition_11/contact_movement.gd")
const Queue = preload("res://scripts/edition_11/fight_queue.gd")
const Terrain = preload("res://scripts/edition_11/terrain.gd")
const BaseGeometry = preload("res://scripts/edition_11/base_geometry.gd")
const Groups = preload("res://scripts/edition_11/defender_groups.gd")
const Prevention = preload("res://scripts/edition_11/wound_prevention.gd")
const Actions = preload("res://scripts/edition_11/actions.gd")
const Doctrines = preload("res://scripts/edition_11/combat_doctrines.gd")
const Detachments = preload("res://scripts/edition_11/detachment_stratagems.gd")
const ChaplainGrimaldus = preload("res://scripts/edition_11/chaplain_grimaldus.gd")
const MarineEnhancements = preload("res://scripts/edition_11/stormlance_enhancements.gd")
const DeadlyDemise = preload("res://scripts/edition_11/deadly_demise.gd")
const DefenderGroups = preload("res://scripts/edition_11/defender_groups.gd")
const VotannRules = preload("res://scripts/edition_11/votann_rules.gd")
const DrukhariRules = preload("res://scripts/edition_11/drukhari_rules.gd")
const EmperorsChildrenRules = preload("res://scripts/edition_11/emperors_children_rules.gd")
const GenestealerCultsRules = preload("res://scripts/edition_11/genestealer_cults_rules.gd")
const GreyKnightsRules = preload("res://scripts/edition_11/grey_knights_rules.gd")
const ID := "core-reaction-stratagems-2026-10-high-marshal-helbrecht-v3-defensive-array"
const SMOKE := "smokescreen"
const EXPLOSIVES := "explosives"
const OVERWATCH := "fire-overwatch"
const HEROIC := "heroic-intervention"
const FRAY := "heroic-fray"
const COUNTER := "counteroffensive"
const EPIC := "epic-challenge"
const CRUSHING := "crushing-impact"
const CRUSHING_MORTAL := "crushing-impact-mortal"
const GRAVIS_ARMOURED_IMPACT_MORTAL := "gravis-armoured-impact-mortal"
const WRATH_OF_THE_LION_MORTAL := "inner-circle-wrath-of-the-lion-mortal"
const TIGURIUS_MORTAL := "tigurius-telepathic-assault-mortal"
const PHOBOS_MORTIS_SNARES_MORTAL := "phobos-shadow-mortis-mortal"
const STASIS_BOMB_MORTAL := "ravenwing-stasis-bomb-mortal"
const HIGH_MARSHAL_MORTAL := "black-templars-high-marshal-mortal"
const SCARAB_SELF_DESTRUCTION_MORTAL := "necron-scarab-self-destruction-mortal"
const GRAVITIC_PULSE_MORTAL := "gravitic-pulse-mortal"
const DEATH_VISIONS_MORTAL := "blood-angels-death-visions-mortal"
const CORVUS_CLUSTER_MORTAL := "corvus-blackstar-cluster-launcher-mortal"
const WRAITH_FORM_MORTAL := "canoptek-wraith-form-mortal"
const CRIMSON_HARVEST_MORTAL := "crimson-harvest-mortal"
const LIVING_LIGHTNING_MORTAL := "living-lightning-mortal"
const BRUTALIS_CHARGE := "brutalis-charge"

static func enable(s: Dictionary) -> void:
	ReactionState.enable(s)

static func enabled(s: Dictionary) -> bool:
	return ReactionState.enabled(s)

static func phase_key(s: Dictionary) -> String:
	return ReactionState.phase_key(s)

static func living(s: Dictionary, squad: int) -> Array[int]:
	var result: Array[int] = []
	for model: int in s.units:
		if s.units[model].squad == squad and s.units[model].wounds > 0 and s.units[model].get("on_battlefield", true): result.append(model)
	return result

static func keyword(s: Dictionary, squad: int, word: String) -> bool:
	for model: int in living(s, squad):
		for item: Variant in s.units[model].get("keywords", []):
			if str(item).strip_edges().to_upper() == word.strip_edges().to_upper(): return true
	return false

static func actor(s: Dictionary) -> int:
	if not enabled(s): return -1
	var shot: Dictionary = s.core_reactions.get("overwatch", {})
	if shot.get("phase_key", "") == phase_key(s): return int(shot.get("player", -1))
	var heroic: Dictionary = s.core_reactions.get("heroic", {})
	if heroic.get("phase_key", "") == phase_key(s): return int(heroic.get("player", -1))
	return -1

static func overwatch_shooter(s: Dictionary, squad: int) -> bool:
	if not enabled(s): return false
	var shot: Dictionary = s.core_reactions.get("overwatch", {})
	return shot.get("phase_key", "") == phase_key(s) and int(shot.get("squad", -1)) == squad

static func heroic_charger(s: Dictionary, player: int, squad: int) -> bool:
	return ReactionState.heroic_charger(s, player, squad)

static func fray_charger(s: Dictionary, squad: int) -> bool:
	if not enabled(s): return false
	var heroic: Dictionary = s.core_reactions.get("heroic", {})
	return heroic.get("phase_key", "") == phase_key(s) and int(heroic.get("squad", -1)) == squad and str(heroic.get("mode", "")) == "fray"

static func charge_closed(s: Dictionary) -> bool:
	return enabled(s) and bool(s.core_reactions.get("charge_closed", false)) and s.phase == "charge"

static func record_charger(s: Dictionary, squad: int) -> void:
	if not enabled(s): return
	var chargers: Array = s.core_reactions.chargers
	if squad not in chargers: chargers.append(squad)
	s.core_reactions.chargers = chargers

static func clear_overwatch(s: Dictionary) -> void:
	if enabled(s): s.core_reactions.overwatch = {}

static func clear_heroic(s: Dictionary) -> void:
	if enabled(s): s.core_reactions.heroic = {}

static func end_available(s: Dictionary, player: int) -> bool:
	if not enabled(s) or not A.enabled(s): return false
	if s.phase == "movement" and player != s.active:
		for squad: int in s.squads:
			if error(s, player, squad, OVERWATCH, -1, false, -1, true).is_empty(): return true
	if s.phase == "charge" and player != s.active:
		for squad: int in s.squads:
			if error(s, player, squad, HEROIC, -1, false, -1, true).is_empty() or error(s, player, squad, FRAY, -1, false, -1, true).is_empty(): return true
	return false

static func reopen_heroic_choices(s: Dictionary) -> bool:
	if not enabled(s) or s.phase != "charge" or not charge_closed(s) or not s.get("unit_abilities", {}).get("window", {}).is_empty(): return false
	s.unit_abilities.window = {"kind": "end", "owners": [1, 2], "heroic_continuation": true}
	var owners: Array[int] = []
	for player in [1, 2]:
		if end_available(s, player): owners.append(player)
	if owners.is_empty():
		s.unit_abilities.window = {}
		return false
	s.unit_abilities.window.owners = owners
	return true

static func visible_within(s: Dictionary, squad: int, target: int, inches: float) -> bool:
	for model: int in living(s, squad):
		if Terrain.is_visible_within(s, model, target, inches): return true
	return false

static func _unit_extent(unit: Dictionary) -> float:
	var base_value: Variant = unit.get("base", {})
	if base_value is Dictionary:
		var base: Dictionary = base_value
		var shape := str(base.get("shape", "circle"))
		if base.has("half_length_inches") and shape in ["oval", "hull"]:
			var half_length := float(base.get("half_length_inches", 0.0))
			var half_width := float(base.get("half_width_inches", half_length))
			if shape == "oval": return maxf(half_length, half_width)
			return sqrt(half_length * half_length + half_width * half_width)
		if base.has("radius_inches"):
			return float(base.get("radius_inches"))
	return maxf(1.0, float(unit.get("radius", 10.0)))

static func overwatch_targets(s: Dictionary, squad: int) -> Array[int]:
	var result: Array[int] = []
	var alive_by_squad: Dictionary = {}
	for id: int in s.units:
		var unit: Dictionary = s.units[id]
		if int(unit.get("wounds", 0)) <= 0 or not unit.get("on_battlefield", true): continue
		var sq := int(unit.get("squad", -1))
		if not alive_by_squad.has(sq): alive_by_squad[sq] = []
		var bucket: Array = alive_by_squad[sq]
		bucket.append(id)
	var own_models: Array = alive_by_squad.get(squad, [])
	if own_models.is_empty(): return result
	var own_squad_record: Dictionary = s.squads[squad]
	var own_owner := int(own_squad_record.get("owner", -1))
	for target: int in s.squads:
		var target_models: Array = alive_by_squad.get(target, [])
		var target_record: Dictionary = s.squads[target]
		if int(target_record.get("owner", -1)) == own_owner or target_models.is_empty(): continue
		if DrukhariRules.blocks_fire_overwatch(s, target) or GreyKnightsRules.blocks_fire_overwatch(s, target): continue
		var near_observers: Array[int] = []
		for own_id: int in own_models:
			var own_unit: Dictionary = s.units[own_id]
			var own_pos: Vector2 = own_unit.get("position", Vector2.ZERO)
			var own_ext := _unit_extent(own_unit)
			for target_id: int in target_models:
				var target_unit: Dictionary = s.units[target_id]
				var target_pos: Vector2 = target_unit.get("position", Vector2.ZERO)
				var reach := own_ext + _unit_extent(target_unit) + 24.001
				if absf(own_pos.x - target_pos.x) > reach or absf(own_pos.y - target_pos.y) > reach: continue
				if BaseGeometry.edge_distance(own_unit, target_unit) <= 24.0 + BaseGeometry.EPSILON:
					near_observers.append(own_id)
					break
		if near_observers.is_empty(): continue
		for own_id: int in near_observers:
			if Terrain.is_visible_within(s, own_id, target, 24.0):
				result.append(target)
				break
	return result

static func inescapable_death_free(s: Dictionary, squad: int) -> bool:
	if not A.has(s, squad, "inescapable-death") or not s.squads.has(squad): return false
	var owner := int(s.squads[squad].get("owner", -1))
	return int(s.get("unit_abilities", {}).get("used", {}).get("inescapable-death:%d" % owner, -1)) != int(s.get("turn", 0))

static func cost_of(s: Dictionary, player: int, squad: int, rule: String) -> int:
	if rule == OVERWATCH and inescapable_death_free(s, squad): return 0
	if rule == OVERWATCH and (A.has(s, squad, "sentry-programming") or A.has(s, squad, "defensive-array")): return 0
	if rule == CRUSHING and A.has(s, squad, BRUTALIS_CHARGE): return 0
	if rule == SMOKE and A.has(s, squad, "veiling-smoke"): return 0
	var extra := 1 if rule == FRAY else 0
	var base := 2 if rule == COUNTER else 1
	var discount := maxi(A.discount(s, player, squad), MarineEnhancements.laurels_vigilance_discount(s, player, squad, "heroic-intervention" if rule == FRAY else rule))
	var lov_strat_id := "fire-overwatch" if rule == OVERWATCH else ("heroic-intervention" if rule in [HEROIC, FRAY] else rule)
	discount = maxi(discount, VotannRules.stratagem_cp_discount(s, player, squad, lov_strat_id))
	discount = maxi(discount, DrukhariRules.stratagem_cp_discount(s, player, squad))
	discount = maxi(discount, GenestealerCultsRules.stratagem_cp_discount(s, player, squad, lov_strat_id))
	discount = maxi(discount, GreyKnightsRules.stratagem_cp_discount(s, player, squad, lov_strat_id))
	if rule in [HEROIC, FRAY] and (A.has(s, squad, "honour-or-death") or A.has(s, squad, "ravenwing-honour-or-death")): discount = maxi(discount, 1)
	var price := maxi(0, base - discount) + extra
	if rule in [HEROIC, FRAY] and A.has(s, squad, "blackwing-mantle") and s.get("unit_abilities", {}).get("used", {}).get("blackwing:%d" % player, "") != phase_key(s): price = maxi(0, price - 1)
	return price

static func error(s: Dictionary, player: int, squad: int, rule: String, model: int = -1, preview_start: bool = false, target: int = -1, preview_end: bool = false) -> String:
	if not enabled(s): return "Core reaction stratagems are disabled."
	if not s.squads.has(squad) or s.squads[squad].owner != player or living(s, squad).is_empty(): return "Choose a living friendly unit."
	if s.squads[squad].battle_shocked: return "Battle-shocked units cannot receive friendly stratagems."
	if s.cp.get(player, 0) < cost_of(s, player, squad, rule): return "This stratagem costs %d CP." % cost_of(s, player, squad, rule)
	var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
	var blackwing := rule in [HEROIC, FRAY] and A.has(s, squad, "blackwing-mantle")
	if blackwing and s.get("unit_abilities", {}).get("used", {}).get("blackwing:%d" % player, "") == phase_key(s): return "Blackwing Mantle has already been used this phase."
	if rule == SMOKE:
		if s.phase != "shooting" or s.active == player: return "Smokescreen is used at the start of opponent Shooting."
		if not preview_start and (window.get("kind", "") != "start" or window.get("owners", [0])[0] != player): return "Smokescreen requires the start-of-phase decision window."
		if not keyword(s, squad, "SMOKE"): return "Smokescreen requires a SMOKE unit."
	elif rule == EXPLOSIVES:
		if s.phase != "shooting" or s.active != player or not window.is_empty(): return "Explosives requires your open Shooting phase."
		if Queue.engaged(s, squad) or s.squads[squad].shot or s.squads[squad].advanced: return "Explosives requires an unengaged unit that has not advanced or shot."
		if Actions.shooting_blocked(s, squad): return "This unit is not eligible to shoot after starting an action."
		if s.squads[squad].fell_back and not Doctrines.shoot_after_fallback(s, squad): return "This unit is not eligible to shoot after falling back."
		if model not in living(s, squad) or not Terrain.has_keyword(s.units[model], ["explosives", "grenades"]): return "Choose a living EXPLOSIVES/GRENADES model."
	elif rule == OVERWATCH:
		if s.phase != "movement" or s.active == player: return "Fire Overwatch is used at the end of your opponent's Movement phase."
		if window.get("kind", "") != "end" and not preview_end: return "Fire Overwatch is used at the end of the Movement phase."
		if Queue.engaged(s, squad): return "An engaged unit cannot fire Overwatch."
		if keyword(s, squad, "TITANIC"): return "Titanic units cannot fire Overwatch."
		if overwatch_targets(s, squad).is_empty(): return "Overwatch requires a visible enemy within 24 inches."
	elif rule in [HEROIC, FRAY]:
		if s.phase != "charge" or s.active == player: return "Heroic Intervention is used at the end of your opponent's Charge phase."
		if window.get("kind", "") != "end" and not preview_end: return "Heroic Intervention is used at the end of the Charge phase."
		if Queue.engaged(s, squad): return "An engaged unit cannot make a Heroic Intervention."
		if s.squads[squad].charge_declared: return "This unit already declared a charge this phase."
		if rule == HEROIC:
			var near := false
			for charger: int in s.core_reactions.get("chargers", []):
				if s.squads.has(charger) and s.squads[charger].owner != player and G.distance_to_target_at_height(s, s.units[living(s, squad)[0]], charger) <= 12.001: near = true
			if not near: return "Leap to Defend requires an enemy that declared a charge within 12 inches."
		if rule == FRAY:
			# Declaring Into the Fray commits the unit to a charge roll; with
			# no enemy within 12" that roll can never be declared and the
			# phase would softlock, so eligibility requires a chargeable enemy.
			var fray_near := false
			for enemy2: int in s.squads:
				if int(s.squads[enemy2].get("owner", -1)) == player or living(s, enemy2).is_empty():
					continue
				for model2: int in living(s, squad):
					# Height-aware distance matches charge declaration
					# reachability; the height-blind variant admits units
					# that can never declare the committed charge (softlock).
					if G.distance_to_target_at_height(s, s.units[model2], enemy2) <= 12.001:
						fray_near = true
						break
				if fray_near:
					break
			if not fray_near: return "Into the Fray requires an enemy unit within 12 inches."
	elif rule == COUNTER:
		if s.phase != "fight" or s.active == player: return "Counteroffensive is used in your opponent's Fight phase."
		if window.get("kind", "") != "counter": return "Counteroffensive is used just after an enemy unit has fought."
		if window.get("owners", []) != [player] or str(window.get("phase_key", "")) != phase_key(s): return "Counteroffensive requires the current owner of the post-fight window."
		var resume_step := str(window.get("resume_step", "attacks"))
		if resume_step != "attacks" or str(s.get("fight_step", "")) != resume_step: return "Counteroffensive is available only after an attack in the opponent's Fight step."
		var fighter := int(window.get("fighter", -1))
		if not s.squads.has(fighter) or int(s.squads[fighter].get("owner", -1)) == player or not bool(s.squads[fighter].get("fought", false)): return "Counteroffensive requires an enemy unit that has just fought."
		if int(s.get("fight_actor", -1)) != int(s.squads[fighter].get("owner", -2)): return "Counteroffensive requires the unit that just fought to own the current Fight action."
		if s.squads[squad].fought: return "Counteroffensive requires a unit that has not yet been selected to fight."
		if not Queue.eligible(s, squad): return "Counteroffensive requires a unit eligible to fight."
	elif rule == EPIC:
		if s.phase != "fight" or s.fight_step != "attacks": return "Epic Challenge is used after a Character unit is selected to fight."
		if s.get("fight_actor", -1) != player: return "Epic Challenge requires your unit selected to fight."
		if squad not in Queue.choices(s, player) and s.get("fight_selected", -1) != squad: return "Epic Challenge requires a Character unit selected to fight."
		if s.squads[squad].fought: return "This unit has already fought."
		var character := false
		for id: int in living(s, squad):
			if Groups.character(s.units[id]) and (model == -1 or id == model): character = true
		if not character: return "Epic Challenge requires a Character model."
	elif rule == CRUSHING:
		var charge_window: Dictionary = s.get("unit_abilities", {}).get("window", {})
		if s.phase != "charge" or s.active != player: return "Crushing Impact is used just after your MONSTER/VEHICLE unit ends a Charge move."
		if charge_window.get("kind", "") != CRUSHING or int(charge_window.get("squad", -1)) != squad or charge_window.get("owners", []).is_empty() or int(charge_window.owners[0]) != player: return "Crushing Impact requires the immediate post-charge window."
		if not crushing_unit(s, squad): return "Choose a charging unit with the MONSTER or VEHICLE keyword."
		if model not in living(s, squad): return "Choose a living model in the charging unit."
		if target != -1 and not crushing_target(s, model, target): return "Choose an enemy unit engaged with the selected model."
	else: return "Unknown core reaction."
	for use: Dictionary in s.stratagems.uses:
		if use.player != player: continue
		if use.phase_key != phase_key(s): continue
		var used: String = str(use.stratagem)
		var current_veiling_smoke: bool = rule == SMOKE and A.has(s, squad, "veiling-smoke")
		var previous_veiling_smoke: bool = used == SMOKE and s.squads.has(int(use.squad)) and A.has(s, int(use.squad), "veiling-smoke")
		var smoke_cross_use_exception: bool = rule == SMOKE and used == SMOKE and int(use.squad) != squad and (current_veiling_smoke or previous_veiling_smoke)
		var extra_overwatch_use := rule == OVERWATCH and (inescapable_death_free(s, squad) or A.has(s, squad, "sentinel-overwatch-extra-use") or A.has(s, squad, "sentry-programming") or A.has(s, squad, "defensive-array")) and int(use.squad) != squad
		var prior_extra_overwatch_does_not_consume_use: bool = rule == OVERWATCH and used == OVERWATCH and s.squads.has(int(use.squad)) and (A.has(s, int(use.squad), "sentinel-overwatch-extra-use") or A.has(s, int(use.squad), "sentry-programming")) and int(use.squad) != squad
		var blackwing_heroic_exception := blackwing and rule in [HEROIC, FRAY] and used in [HEROIC, FRAY]
		var berehk_heroic_exception: bool = rule in [HEROIC, FRAY] and used in [HEROIC, FRAY] and (VotannRules._squad_has_slug(s, squad, "berehk-stornbrow") or (s.squads.has(int(use.squad)) and VotannRules._squad_has_slug(s, int(use.squad), "berehk-stornbrow")) or GreyKnightsRules.guardians_of_the_machine_eligible(s, player, squad) or (s.squads.has(int(use.squad)) and GreyKnightsRules.guardians_of_the_machine_eligible(s, player, int(use.squad)))) and int(use.squad) != squad
		if rule == CRUSHING and used == CRUSHING:
			var new_use_is_brutalis: bool = A.has(s, squad, BRUTALIS_CHARGE)
			var prior_use_is_brutalis: bool = s.squads.has(int(use.squad)) and A.has(s, int(use.squad), BRUTALIS_CHARGE)
			if not new_use_is_brutalis and not prior_use_is_brutalis: return "Tank Shock has already been used this phase."
			if new_use_is_brutalis and int(use.squad) == squad: return "This Brutalis unit has already used Tank Shock this phase."
		elif ((used == rule and not extra_overwatch_use and not prior_extra_overwatch_does_not_consume_use and not smoke_cross_use_exception) or (rule == EXPLOSIVES and used == "grenades") or (rule in [HEROIC, FRAY] and used in [HEROIC, FRAY])) and not blackwing_heroic_exception and not berehk_heroic_exception: return "This stratagem has already been used this phase."
		if int(use.squad) == squad and not (blackwing and used in [HEROIC, FRAY]): return "This unit has already been targeted by another stratagem this phase."
	return ""

static func charge_completed(s: Dictionary, player: int, squad: int) -> bool:
	if not enabled(s) or s.phase != "charge" or not s.squads.has(squad) or s.squads[squad].owner != player: return false
	if not bool(s.squads[squad].get("charged", false)) or not s.get("unit_abilities", {}).get("window", {}).is_empty(): return false
	# Validate candidates inside the immediate post-charge window. error() checks
	# that same window as part of normal stratagem validation.
	s.unit_abilities.window = {"kind": CRUSHING, "owners": [player], "squad": squad}
	var eligible := false
	if not crushing_unit(s, squad):
		s.unit_abilities.window = {}
		return false
	for model: int in living(s, squad):
		for enemy: int in s.squads:
			if crushing_target(s, model, enemy) and error(s, player, squad, CRUSHING, model, false, enemy).is_empty(): eligible = true
	if not eligible:
		s.unit_abilities.window = {}
		return false
	return true

static func crushing_unit(s: Dictionary, squad: int) -> bool:
	return keyword(s, squad, "monster") or keyword(s, squad, "vehicle")

static func crushing_target(s: Dictionary, model: int, target: int) -> bool:
	if not s.units.has(model) or not s.squads.has(target) or living(s, target).is_empty(): return false
	var squad := int(s.units[model].get("squad", -1))
	if not s.squads.has(squad) or s.units[model].owner == s.squads[target].owner or not crushing_unit(s, squad): return false
	if model not in living(s, squad): return false
	for enemy: int in living(s, target):
		if G.within_engagement(s.units[model], s.units[enemy]): return true
	return false

static func crushing_choices(s: Dictionary, player: int) -> Array:
	var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
	if window.get("kind", "") != CRUSHING or window.get("owners", []).is_empty() or int(window.owners[0]) != player: return []
	var squad := int(window.squad)
	var result: Array = [{"label": "Skip Crushing Impact", "action": "crushing-impact-pass", "model": -1, "target": squad, "value": "pass"}]
	for model: int in living(s, squad):
		for target: int in s.squads:
			if not crushing_target(s, model, target) or not error(s, player, squad, CRUSHING, model, false, target).is_empty(): continue
			var price := cost_of(s, player, squad, CRUSHING)
			result.append({"label": "Crushing Impact: %s → %s with model %d (%d CP)" % [s.squads[squad].name, s.squads[target].name, model, price], "action": "core-stratagem", "model": model, "target": target, "source_squad": squad, "value": CRUSHING})
	return result

static func skip_crushing(s: Dictionary, player: int, selected: Dictionary) -> String:
	if selected not in crushing_choices(s, player) or selected.action != "crushing-impact-pass": return "Choose a Crushing Impact target or decline the stratagem."
	s.unit_abilities.window = {}
	return ""

static func choices(s: Dictionary, player: int) -> Array:
	var result: Array = []
	if not enabled(s): return result
	var shot: Dictionary = s.core_reactions.get("overwatch", {})
	if shot.get("phase_key", "") == phase_key(s) and int(shot.get("player", -1)) == player:
		result.append({"label": "Decline remaining Fire Overwatch shooting", "action": "overwatch-pass", "model": -1, "target": int(shot.squad), "value": ""})
	var phase := str(s.get("phase", ""))
	if phase not in ["shooting", "movement", "charge", "fight"]: return result
	var alive_by_squad: Dictionary = {}
	for id: int in s.units:
		var unit: Dictionary = s.units[id]
		if int(unit.get("wounds", 0)) <= 0 or not unit.get("on_battlefield", true): continue
		var squad_id: int = int(unit.get("squad", -1))
		if not alive_by_squad.has(squad_id): alive_by_squad[squad_id] = []
		var bucket: Array = alive_by_squad[squad_id]
		bucket.append(id)
	for squad: int in s.squads:
		var squad_record: Dictionary = s.squads[squad]
		if int(squad_record.get("owner", -1)) != player: continue
		var squad_models: Array = alive_by_squad.get(squad, [])
		if squad_models.is_empty(): continue
		if phase == "shooting":
			var explosive_models: Array[int] = []
			for model: int in squad_models:
				if Terrain.has_keyword(s.units[model], ["explosives", "grenades"]): explosive_models.append(model)
			if not explosive_models.is_empty():
				var explosive_targets: Array[int] = []
				for target: int in s.squads:
					var target_record: Dictionary = s.squads[target]
					var target_models: Array = alive_by_squad.get(target, [])
					if int(target_record.get("owner", -1)) == player or target_models.is_empty(): continue
					explosive_targets.append(target)
				for model: int in explosive_models:
					if not error(s, player, squad, EXPLOSIVES, model).is_empty(): continue
					for target: int in explosive_targets:
						if not Queue.engaged(s, target) and G.distance_to_target(s, s.units[model], target) <= 9.0:
							var sight := Terrain.targeting(s, model, target)
							if sight.visible and sight.distance <= 8.001:
								result.append({"label": "Explosives: %s model %d → %s (%d CP)" % [s.squads[squad].name, model, s.squads[target].name, cost_of(s, player, squad, EXPLOSIVES)], "action": "explosives", "model": model, "target": target, "value": EXPLOSIVES})
			if error(s, player, squad, SMOKE).is_empty():
				result.append({"label": "Smokescreen: %s (%d CP)" % [str(s.squads[squad].name).replace(" Squad", ""), cost_of(s, player, squad, SMOKE)], "action": "core-stratagem", "model": -1, "target": squad, "value": SMOKE})
		elif phase == "movement":
			if error(s, player, squad, OVERWATCH).is_empty():
				result.append({"label": "Fire Overwatch: %s (snap shooting; %d CP)" % [s.squads[squad].name, cost_of(s, player, squad, OVERWATCH)], "action": "core-stratagem", "model": -1, "target": squad, "value": OVERWATCH})
		elif phase == "charge":
			if error(s, player, squad, HEROIC).is_empty():
				result.append({"label": "Heroic Intervention — Leap to Defend: %s (%d CP)" % [s.squads[squad].name, cost_of(s, player, squad, HEROIC)], "action": "core-stratagem", "model": -1, "target": squad, "value": HEROIC})
			if error(s, player, squad, FRAY).is_empty():
				result.append({"label": "Heroic Intervention — Into the Fray: %s (charge cap 6; %d CP)" % [s.squads[squad].name, cost_of(s, player, squad, FRAY)], "action": "core-stratagem", "model": -1, "target": squad, "value": FRAY})
		elif phase == "fight":
			if error(s, player, squad, COUNTER).is_empty():
				result.append({"label": "Counteroffensive: %s (Fights First; %d CP)" % [s.squads[squad].name, cost_of(s, player, squad, COUNTER)], "action": "core-stratagem", "model": -1, "target": squad, "value": COUNTER})
			for id: int in squad_models:
				if error(s, player, squad, EPIC, id).is_empty():
					result.append({"label": "Epic Challenge: %s model %d (melee Precision; %d CP)" % [s.squads[squad].name, id, cost_of(s, player, squad, EPIC)], "action": "core-stratagem", "model": id, "target": squad, "value": EPIC})
					break
	return result

static func explosives_target(s: Dictionary, model: int, target: int) -> bool:
	if not s.units.has(model) or not s.squads.has(target) or living(s, target).is_empty(): return false
	if s.units[model].owner == s.squads[target].owner: return false
	if G.distance_to_target(s, s.units[model], target) > 9.0: return false
	if Queue.engaged(s, target): return false
	var sight := Terrain.targeting(s, model, target)
	return sight.visible and sight.distance <= 8.001

static func throw_explosives(s: Dictionary, player: int, selected: Dictionary, roller: Callable) -> Dictionary:
	if not s.units.has(selected.model): return {"error": "Unknown Explosives model."}
	var squad: int = s.units[selected.model].squad
	var failure := error(s, player, squad, EXPLOSIVES, selected.model)
	if not failure.is_empty(): return {"error": failure}
	if not explosives_target(s, selected.model, selected.target): return {"error": "Explosives requires an unengaged visible enemy within 8 inches of this model."}
	if not roller.is_valid(): return {"error": "Explosives requires the host's D6 provider."}
	var rolls: Array[int] = []
	var wounds := 0
	for index in range(6):
		var die: Variant = roller.call()
		if not die is int or die < 1 or die > 6: return {"error": "Explosives dice must be integers from 1 to 6."}
		rolls.append(die)
		if die >= 4: wounds += 1
	s.cp[player] -= cost_of(s, player, squad, EXPLOSIVES)
	A.consume_discount(s, player, squad)
	s.stratagems.uses.append({"player": player, "squad": squad, "stratagem": EXPLOSIVES, "phase_key": phase_key(s), "turn": s.turn})
	var orbital_error := A.resolve_orbital_comms_array(s, player, squad, EXPLOSIVES, roller)
	if not orbital_error.is_empty(): return {"error": orbital_error}
	s.last_explosives = {"model": selected.model, "squad": squad, "target": selected.target, "rolls": rolls, "mortal_wounds": wounds, "remaining": wounds, "allocations": [], "discarded": 0}
	if wounds > 0: s.unit_abilities.window = {"kind": EXPLOSIVES, "owners": [s.squads[selected.target].owner], "target": selected.target}
	return {"error": ""}

static func explosives_allocations(s: Dictionary, player: int) -> Array:
	return mortal_allocations(s, player, EXPLOSIVES)

static func _set_crushing_mortal_stage(s: Dictionary, record: Dictionary, stage: String) -> bool:
	var self_stage := stage == "self"
	var target_squad := int(record.get("squad", -1)) if self_stage else int(record.get("target", -1))
	var wounds := int(record.get("self_mortal_wounds", 0)) if self_stage else int(record.get("target_mortal_wounds", 0))
	var discarded_key := "self_discarded" if self_stage else "target_discarded"
	if wounds <= 0 or living(s, target_squad).is_empty():
		record[discarded_key] = int(record.get(discarded_key, 0)) + maxi(0, wounds)
		record.remaining = 0
		s.unit_abilities.window = {}
		return false
	record.stage = stage
	record.remaining = wounds
	s.unit_abilities.window = {"kind": CRUSHING_MORTAL, "owners": [s.squads[target_squad].owner], "target": target_squad, "stage": stage}
	return true

static func _advance_crushing_mortal_stage(s: Dictionary, record: Dictionary, current_stage: String) -> void:
	var discarded_key := "self_discarded" if current_stage == "self" else "target_discarded"
	record[discarded_key] = int(record.get(discarded_key, 0)) + maxi(0, int(record.get("remaining", 0)))
	record.remaining = 0
	if current_stage == "self" and _set_crushing_mortal_stage(s, record, "target"):
		record.discarded = int(record.get("self_discarded", 0)) + int(record.get("target_discarded", 0))
		s.last_crushing_impact = record
		return
	record.stage = "complete"
	record.discarded = int(record.get("self_discarded", 0)) + int(record.get("target_discarded", 0))
	s.unit_abilities.window = {}
	s.last_crushing_impact = record

static func _begin_crushing_mortal_resolution(s: Dictionary, record: Dictionary) -> void:
	if _set_crushing_mortal_stage(s, record, "self"):
		s.last_crushing_impact = record
		return
	if _set_crushing_mortal_stage(s, record, "target"):
		s.last_crushing_impact = record
		return
	record.stage = "complete"
	record.discarded = int(record.get("self_discarded", 0)) + int(record.get("target_discarded", 0))
	s.last_crushing_impact = record

static func mortal_allocations(s: Dictionary, player: int, kind: String) -> Array:
	var window: Dictionary = s.get("unit_abilities", {}).get("window", {})
	if window.get("kind", "") != kind or window.get("owners", []).is_empty() or window.owners[0] != player: return []
	var record := _mortal_record(s, kind)
	if record.is_empty() or int(record.get("remaining", 0)) <= 0: return []
	if kind == CRUSHING_MORTAL:
		var stage := str(window.get("stage", "target"))
		if record.has("self_mortal_wounds"):
			var expected_target := int(record.get("squad", -1)) if stage == "self" else int(record.get("target", -1))
			if stage not in ["self", "target"] or str(record.get("stage", "")) != stage or int(window.get("target", -1)) != expected_target: return []
			if not s.squads.has(expected_target) or int(s.squads[expected_target].get("owner", -1)) != player: return []
		else:
			if stage != "target" or int(window.get("target", -1)) != int(record.get("target", -1)): return []
			if not s.squads.has(int(record.get("target", -1))) or int(s.squads[int(record.target)].get("owner", -1)) != player: return []
	if kind == STASIS_BOMB_MORTAL:
		var expected_target := int(record.get("target", -1))
		if int(record.get("owner", -1)) != player or int(window.get("target", -1)) != expected_target: return []
		if not s.squads.has(expected_target) or int(s.squads[expected_target].get("owner", -1)) != player: return []
	if kind == HIGH_MARSHAL_MORTAL or kind == SCARAB_SELF_DESTRUCTION_MORTAL or kind == GRAVITIC_PULSE_MORTAL:
		var expected_target := int(record.get("target", -1))
		if int(record.get("owner", -1)) != player or int(window.get("target", -1)) != expected_target: return []
		if not s.squads.has(expected_target) or int(s.squads[expected_target].get("owner", -1)) != player: return []
	if kind == DEATH_VISIONS_MORTAL:
		var expected_target := int(record.get("target", -1))
		if int(record.get("owner", -1)) != player or int(window.get("target", -1)) != expected_target: return []
		if not s.squads.has(expected_target) or int(s.squads[expected_target].get("owner", -1)) != player: return []
	if kind in [CORVUS_CLUSTER_MORTAL, WRAITH_FORM_MORTAL]:
		var expected_target := int(record.get("target", -1))
		if int(record.get("owner", -1)) == player or int(window.get("target", -1)) != expected_target: return []
		if not s.squads.has(expected_target) or int(s.squads[expected_target].get("owner", -1)) != player: return []
	var result: Array = []
	var packet_name := _mortal_name(kind)
	if kind == CRUSHING_MORTAL:
		packet_name = "Crushing Impact: charging unit" if str(window.get("stage", "target")) == "self" else "Crushing Impact: target unit"
	for model: int in Groups.current_models(s, {"target": window.target}, true):
		result.append({"label": "%s: allocate mortal wound to model %d (%d remaining)" % [packet_name, model, record.remaining], "action": "mortal-allocate", "model": model, "target": window.target, "value": kind})
	return result

static func allocate_explosives(s: Dictionary, player: int, selected: Dictionary, roller: Callable) -> Dictionary:
	return allocate_mortal(s, player, selected, roller, EXPLOSIVES)

static func allocate_mortal(s: Dictionary, player: int, selected: Dictionary, roller: Callable, kind: String) -> Dictionary:
	if selected not in mortal_allocations(s, player, kind): return {"error": "Choose an eligible mortal-wound recipient."}
	var unit: Dictionary = s.units[selected.model]
	var had_wounds := int(unit.wounds)
	var prevention := Prevention.resolve(1, unit.wounds, UnitPrevention.rules(s, selected.model), "mortal", roller)
	if not prevention.error.is_empty(): return prevention
	unit.wounds -= prevention.lost
	if unit.wounds == 0:
		Detachments.record_destroyed(s, selected.model)
		for cenobyte: int in ChaplainGrimaldus.destroy_cenobytes(s, selected.model): Detachments.record_destroyed(s, cenobyte)
	var record := _mortal_record(s, kind)
	var allocation := {"model": selected.model, "prevention": prevention}
	var window: Dictionary = s.unit_abilities.window
	var stage := str(window.get("stage", "target")) if kind == CRUSHING_MORTAL else ""
	if kind == CRUSHING_MORTAL:
		allocation.stage = stage
		var stage_allocations_key := "self_allocations" if stage == "self" else "target_allocations"
		var stage_allocations: Array = record.get(stage_allocations_key, []).duplicate(true)
		stage_allocations.append(allocation.duplicate(true))
		record[stage_allocations_key] = stage_allocations
	record.allocations.append(allocation)
	record.remaining -= 1
	if record.remaining == 0 or living(s, selected.target).is_empty():
		if kind == CRUSHING_MORTAL:
			# Advance before Deadly Demise snapshots its resume window so it returns to the next packet.
			_advance_crushing_mortal_stage(s, record, stage)
		else:
			record.discarded = record.remaining
			record.remaining = 0
			record.stage = "complete"
			s.unit_abilities.window = window.get("resume_window", {}) if kind in [PHOBOS_MORTIS_SNARES_MORTAL, STASIS_BOMB_MORTAL, HIGH_MARSHAL_MORTAL, SCARAB_SELF_DESTRUCTION_MORTAL, GRAVITIC_PULSE_MORTAL, DEATH_VISIONS_MORTAL, CORVUS_CLUSTER_MORTAL, WRAITH_FORM_MORTAL] else {}
	if kind == EXPLOSIVES: s.last_explosives = record
	elif kind == "incursor-haywire-mortal": s.last_incursor_haywire_mine = record
	elif kind == CRUSHING_MORTAL: s.last_crushing_impact = record
	elif kind == GRAVIS_ARMOURED_IMPACT_MORTAL: s.last_gravis_armoured_impact = record
	elif kind == WRATH_OF_THE_LION_MORTAL: s.last_wrath_of_the_lion = record
	elif kind == TIGURIUS_MORTAL: s.last_tigurius_telepathic_assault = record
	elif kind == PHOBOS_MORTIS_SNARES_MORTAL: s.last_mortis_snares = record
	elif kind == STASIS_BOMB_MORTAL: s.last_stasis_bomb = record
	elif kind == HIGH_MARSHAL_MORTAL: s.last_high_marshal = record
	elif kind == SCARAB_SELF_DESTRUCTION_MORTAL: s.last_scarab_self_destruction = record
	elif kind == GRAVITIC_PULSE_MORTAL: s.last_gravitic_pulse = record
	elif kind == DEATH_VISIONS_MORTAL: s.last_death_visions = record
	elif kind == CORVUS_CLUSTER_MORTAL: s.last_corvus_cluster_launcher = record
	elif kind == WRAITH_FORM_MORTAL: s.last_wraith_form = record
	elif kind == CRIMSON_HARVEST_MORTAL: s.last_crimson_harvest = record
	elif kind == LIVING_LIGHTNING_MORTAL: s.last_living_lightning = record
	else: s.last_hammer_of_wrath = record
	if had_wounds > 0 and unit.wounds <= 0:
		var demise := DeadlyDemise.begin(s, [int(selected.model)], roller)
		if not demise.error.is_empty(): return demise
		if not demise.get("complete", true): return demise
	if s.get("pending_attack", {}).is_empty() and s.get("unit_abilities", {}).get("window", {}).is_empty(): A.open_destroyed_mark_replacements(s)
	if kind in [CRUSHING_MORTAL, GRAVIS_ARMOURED_IMPACT_MORTAL] and s.get("unit_abilities", {}).get("window", {}).is_empty(): reopen_heroic_choices(s)
	if kind in ["hammer-of-wrath-mortal", GRAVIS_ARMOURED_IMPACT_MORTAL, WRATH_OF_THE_LION_MORTAL, CRIMSON_HARVEST_MORTAL] and s.phase == "charge" and s.get("unit_abilities", {}).get("window", {}).is_empty():
		var charged_squad := int(record.get("squad", -1))
		if s.squads.has(charged_squad): charge_completed(s, int(s.squads[charged_squad].get("owner", -1)), charged_squad)
	return {"error": ""}

static func _mortal_record(s: Dictionary, kind: String) -> Dictionary:
	match kind:
		EXPLOSIVES: return s.get("last_explosives", {})
		"incursor-haywire-mortal": return s.get("last_incursor_haywire_mine", {})
		"hammer-of-wrath-mortal": return s.get("last_hammer_of_wrath", {})
		GRAVIS_ARMOURED_IMPACT_MORTAL: return s.get("last_gravis_armoured_impact", {})
		WRATH_OF_THE_LION_MORTAL: return s.get("last_wrath_of_the_lion", {})
		CRUSHING_MORTAL: return s.get("last_crushing_impact", {})
		TIGURIUS_MORTAL: return s.get("last_tigurius_telepathic_assault", {})
		PHOBOS_MORTIS_SNARES_MORTAL: return s.get("last_mortis_snares", {})
		STASIS_BOMB_MORTAL: return s.get("last_stasis_bomb", {})
		HIGH_MARSHAL_MORTAL: return s.get("last_high_marshal", {})
		SCARAB_SELF_DESTRUCTION_MORTAL: return s.get("last_scarab_self_destruction", {})
		GRAVITIC_PULSE_MORTAL: return s.get("last_gravitic_pulse", {})
		DEATH_VISIONS_MORTAL: return s.get("last_death_visions", {})
		CORVUS_CLUSTER_MORTAL: return s.get("last_corvus_cluster_launcher", {})
		WRAITH_FORM_MORTAL: return s.get("last_wraith_form", {})
		CRIMSON_HARVEST_MORTAL: return s.get("last_crimson_harvest", {})
		LIVING_LIGHTNING_MORTAL: return s.get("last_living_lightning", {})
	return {}

static func _mortal_name(kind: String) -> String:
	if kind == EXPLOSIVES: return "Explosives"
	if kind == "incursor-haywire-mortal": return "Haywire Mine"
	if kind == CRUSHING_MORTAL: return "Crushing Impact / Tank Shock"
	if kind == GRAVIS_ARMOURED_IMPACT_MORTAL: return "Armoured Impact"
	if kind == WRATH_OF_THE_LION_MORTAL: return "Wrath of the Lion"
	if kind == TIGURIUS_MORTAL: return "Telepathic Assault"
	if kind == PHOBOS_MORTIS_SNARES_MORTAL: return "Mortis Snares"
	if kind == STASIS_BOMB_MORTAL: return "Stasis Bomb"
	if kind == HIGH_MARSHAL_MORTAL: return "High Marshal"
	if kind == SCARAB_SELF_DESTRUCTION_MORTAL: return "Self-destruction"
	if kind == GRAVITIC_PULSE_MORTAL: return "Gravitic Pulse"
	if kind == DEATH_VISIONS_MORTAL: return "Death Visions of Sanguinius"
	if kind == CORVUS_CLUSTER_MORTAL: return "Blackstar Cluster Launcher"
	if kind == WRAITH_FORM_MORTAL: return "Wraith Form"
	if kind == CRIMSON_HARVEST_MORTAL: return "Crimson Harvest"
	if kind == LIVING_LIGHTNING_MORTAL: return "Living Lightning"
	return "Hammer of Wrath"

static func apply(s: Dictionary, player: int, selected: Dictionary, roller: Callable = Callable()) -> Dictionary:
	var rule := str(selected.value)
	if rule == CRUSHING: return apply_crushing(s, player, selected, roller)
	var failure := error(s, player, selected.target, rule, selected.model)
	if not failure.is_empty(): return {"error": failure}
	var blackwing := rule in [HEROIC, FRAY] and A.has(s, selected.target, "blackwing-mantle")
	s.cp[player] -= cost_of(s, player, selected.target, rule)
	var laurels_discount := MarineEnhancements.laurels_vigilance_discount(s, player, selected.target, "heroic-intervention" if rule in [HEROIC, FRAY] else rule)
	var lov_strat_id := "fire-overwatch" if rule == OVERWATCH else ("heroic-intervention" if rule in [HEROIC, FRAY] else rule)
	if A.discount(s, player, selected.target) > 0: A.consume_discount(s, player, selected.target)
	elif VotannRules.stratagem_cp_discount(s, player, selected.target, lov_strat_id) > 0: VotannRules.consume_stratagem_cp_discount(s, player, selected.target, lov_strat_id)
	elif GenestealerCultsRules.stratagem_cp_discount(s, player, selected.target, lov_strat_id) > 0: GenestealerCultsRules.consume_stratagem_cp_discount(s, player, selected.target, lov_strat_id)
	elif GreyKnightsRules.stratagem_cp_discount(s, player, selected.target, lov_strat_id) > 0: GreyKnightsRules.consume_stratagem_cp_discount(s, player, selected.target, lov_strat_id)
	else: DrukhariRules.consume_stratagem_cp_discount(s, player, selected.target)
	if laurels_discount > 0: MarineEnhancements.consume_laurels_vigilance(s, player)
	var recorded := HEROIC if rule == FRAY else rule
	if blackwing: s.unit_abilities.used["blackwing:%d" % player] = phase_key(s)
	else: s.stratagems.uses.append({"player": player, "squad": selected.target, "stratagem": recorded, "phase_key": phase_key(s), "turn": s.turn})
	var orbital_error := A.resolve_orbital_comms_array(s, player, int(selected.target), recorded, roller)
	if not orbital_error.is_empty(): return {"error": orbital_error}
	if rule == SMOKE:
		var smoke_records: Variant = s.core_reactions.get("smoke", {})
		if not smoke_records is Array:
			smoke_records = [] if smoke_records.is_empty() else [smoke_records.duplicate(true)]
		smoke_records.append({"squad": selected.target, "phase_key": phase_key(s)})
		s.core_reactions["smoke"] = smoke_records
	elif rule == OVERWATCH:
		if inescapable_death_free(s, int(selected.target)):
			if not s.unit_abilities.has("used"): s.unit_abilities.used = {}
			s.unit_abilities.used["inescapable-death:%d" % player] = int(s.get("turn", 0))
		s.core_reactions.overwatch = {"player": player, "squad": selected.target, "phase_key": phase_key(s)}
		s.squads[selected.target].overwatch_block = phase_key(s)
		s.unit_abilities.window = {}
	elif rule in [HEROIC, FRAY]:
		s.core_reactions.heroic = {"player": player, "squad": selected.target, "phase_key": phase_key(s), "mode": "fray" if rule == FRAY else "leap"}
		s.core_reactions.charge_closed = true
		s.unit_abilities.window = {}
	elif rule == COUNTER:
		s.squads[selected.target].fights_first = true
		s.fight_selected = selected.target
		s.fight_actor = player
		s.unit_abilities.window = {}
	elif rule == EPIC:
		s.core_reactions.epic = {"player": player, "squad": selected.target, "model": selected.model, "phase_key": phase_key(s)}
		s.fight_selected = selected.target
		s.fight_actor = player
	return {"error": ""}

static func apply_crushing(s: Dictionary, player: int, selected: Dictionary, roller: Callable) -> Dictionary:
	var model := int(selected.get("model", -1))
	var squad := int(selected.get("source_squad", s.units.get(model, {}).get("squad", -1)))
	if selected not in crushing_choices(s, player): return {"error": "Choose a current Crushing Impact target for the charging MONSTER/VEHICLE unit."}
	var failure := error(s, player, squad, CRUSHING, model, false, int(selected.target))
	if not failure.is_empty(): return {"error": failure}
	if not roller.is_valid(): return {"error": "Crushing Impact requires the host's D6 provider."}
	var profile := DefenderGroups.profile(s, model)
	if not profile.get("error", "").is_empty(): return {"error": "The selected model has no valid Toughness profile."}
	var toughness := int(profile.toughness)
	var rolls: Array[int] = []
	var self_mortal_wounds := 0
	var target_mortal_wounds := 0
	for _die in range(toughness):
		var die: Variant = roller.call()
		if not die is int or die < 1 or die > 6: return {"error": "Crushing Impact dice must be integers from 1 to 6."}
		rolls.append(die)
		if die == 1: self_mortal_wounds += 1
		if die >= 5: target_mortal_wounds = mini(6, target_mortal_wounds + 1)
	var cost := cost_of(s, player, squad, CRUSHING)
	s.cp[player] -= cost
	if cost > 0: A.consume_discount(s, player, squad)
	s.stratagems.uses.append({"player": player, "squad": squad, "stratagem": CRUSHING, "phase_key": phase_key(s), "turn": s.turn, "brutalis_charge": A.has(s, squad, BRUTALIS_CHARGE)})
	var orbital_error := A.resolve_orbital_comms_array(s, player, squad, CRUSHING, roller)
	if not orbital_error.is_empty(): return {"error": orbital_error}
	s.last_crushing_impact = {"model": model, "squad": squad, "target": int(selected.target), "toughness": toughness,
		"rolls": rolls, "self_mortal_wounds": self_mortal_wounds, "target_mortal_wounds": target_mortal_wounds,
		"mortal_wounds": target_mortal_wounds, "remaining": 0, "stage": "pending", "self_allocations": [],
		"target_allocations": [], "self_discarded": 0, "target_discarded": 0, "allocations": [], "discarded": 0, "cp_cost": cost}
	_begin_crushing_mortal_resolution(s, s.last_crushing_impact)
	if s.last_crushing_impact.get("stage", "") == "complete": reopen_heroic_choices(s)
	var self_text := "%d self mortal wound%s" % [self_mortal_wounds, "" if self_mortal_wounds == 1 else "s"]
	var target_text := "%d mortal wound%s against %s" % [target_mortal_wounds, "" if target_mortal_wounds == 1 else "s", str(s.squads[int(selected.target)].name)]
	return {"error": "", "message": "Crushing Impact rolled %s: %s; %s." % [str(rolls), self_text, target_text]}

static func offer_fight_reaction(s: Dictionary, fighter: int) -> bool:
	if not enabled(s) or s.phase != "fight" or s.fight_step not in ["attacks", "consolidation_reaction"]: return false
	if not s.squads.has(fighter) or not bool(s.squads[fighter].get("fought", false)): return false
	var player: int = 3 - int(s.squads[fighter].owner)
	var resume_step := str(s.fight_step)
	var any := false
	s.unit_abilities.window = {"kind": "counter", "owners": [player], "resume_cursor": player, "resume_step": resume_step, "fighter": fighter, "phase_key": phase_key(s)}
	any = not Detachments.transhuman_swiftness_choices(s, player).is_empty()
	for squad: int in s.squads:
		if error(s, player, squad, COUNTER).is_empty(): any = true
	if not any:
		s.unit_abilities.window = {}
		return false
	return true

static func offer_counter(s: Dictionary, fighter: int) -> bool:
	# Keep the existing entry point for callers that specifically exercise Counteroffensive.
	return offer_fight_reaction(s, fighter)

static func charge_error(s: Dictionary, player: int, squad: int) -> String:
	if not enabled(s): return ""
	if heroic_charger(s, player, squad): return ""
	if charge_closed(s): return "The Charge phase is finished except for the pending Heroic Intervention."
	return ""

static func leap_target_error(s: Dictionary, squad: int, enemy: int) -> String:
	if not enabled(s): return ""
	var heroic: Dictionary = s.core_reactions.get("heroic", {})
	if heroic.get("phase_key", "") != phase_key(s) or int(heroic.get("squad", -1)) != squad: return ""
	if str(heroic.get("mode", "")) != "leap": return ""
	if enemy not in s.core_reactions.get("chargers", []): return "Leap to Defend can only target a unit that declared a charge this phase."
	return ""

static func cap_charge(s: Dictionary, squad: int, maximum: int) -> int:
	return mini(6, maximum) if fray_charger(s, squad) else maximum

static func weapon(s: Dictionary, model: int, profile: Dictionary, melee: bool) -> Dictionary:
	if not melee or not enabled(s) or not s.units.has(model): return profile
	var epic: Dictionary = s.core_reactions.get("epic", {})
	if epic.get("phase_key", "") != phase_key(s) or int(epic.get("model", -1)) != model: return profile
	var result: Dictionary = profile.duplicate(true)
	if not result.has("keywords") or not result.keywords is Dictionary: result.keywords = {}
	else: result.keywords = result.keywords.duplicate(true)
	result.keywords.precision = true
	return result

static func start_available(s: Dictionary, player: int) -> bool:
	if not enabled(s) or s.phase != "shooting" or s.active == player: return false
	for squad: int in s.squads:
		if error(s, player, squad, SMOKE, -1, true).is_empty(): return true
	return false
