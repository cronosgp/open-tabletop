extends RefCounted
## Leagues of Votann 11e Faction Rules (Prioritised Efficiency 000010432),
## Needgaârd Oathband Detachment (000001096 / Martial Leverage 000010434),
## Enhancements, Stratagems, and Datasheet Ability Helpers.

const Capabilities = preload("res://scripts/edition_11/capabilities.gd")
const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const Objectives = preload("res://scripts/edition_11/objectives.gd")
const Profiles = preload("res://scripts/edition_11/current_reference_votann_profiles.gd")

const FACTION_NAME := "Leagues of Votann"
const PRIORITISED_EFFICIENCY_ID := "000010432"
const DETACHMENT_ID := "needgaard-oathband"
const HEARTHBAND_DETACHMENT_ID := "hearthband"
const SOURCE_DETACHMENT_ID := "000001096"
const DETACHMENT_RULE_ID := "martial-leverage"
const SOURCE_DETACHMENT_RULE_ID := "000010434"

const MODE_HOSTILE := "hostile-acquisition"
const MODE_FORTIFY := "fortify-takeover"
const YP_THRESHOLD := 7

const ENHANCEMENTS := {
	"oathbound-speculator": {
		"id": "oathbound-speculator",
		"source_id": "000010435002",
		"name": "Oathbound Speculator",
		"cost": 30,
		"detachment": DETACHMENT_ID,
		"description": "Re-roll Wound rolls of 1 for bearer's unit; spend 3YP when selected to shoot or fight for +1 to Wound rolls until end of phase.",
	},
	"dead-reckoning": {
		"id": "dead-reckoning",
		"source_id": "000010435003",
		"name": "Dead Reckoning",
		"cost": 10,
		"detachment": DETACHMENT_ID,
		"description": "At end of turn, if bearer is on the battlefield and you spent 0YP that turn, gain 1YP.",
	},
	"iron-ambassador": {
		"id": "iron-ambassador",
		"source_id": "000010435004",
		"name": "Iron Ambassador",
		"cost": 5,
		"detachment": DETACHMENT_ID,
		"description": "Model with Autoch-pattern combi-bolter only; once per battle when selected to shoot, spend up to 3YP to add that amount to Damage of bearer's ranged weapons until end of phase.",
	},
	"ancestral-crest": {
		"id": "ancestral-crest",
		"source_id": "000010435005",
		"name": "Ancestral Crest",
		"cost": 15,
		"detachment": DETACHMENT_ID,
		"description": "Once per turn, when targeting bearer's unit with Command Re-roll, spend 1YP to reduce CP cost by 1CP.",
	},
	"bastion-shield": {
		"id": "bastion-shield",
		"source_id": "000009823002",
		"name": "Bastion Shield",
		"cost": 25,
		"detachment": HEARTHBAND_DETACHMENT_ID,
		"description": "LEAGUES OF VOTANN model only. Worsen incoming ranged AP by 1 within 12\" (or 18\" on 1YP spend).",
	},
	"quake-multigenerator": {
		"id": "quake-multigenerator",
		"source_id": "000009823003",
		"name": "Quake Multigenerator",
		"cost": 15,
		"detachment": HEARTHBAND_DETACHMENT_ID,
		"description": "Kahl model only. Suppresses one non-TITANIC enemy unit hit in Shooting until start of your next turn.",
	},
	"ironskein": {
		"id": "ironskein",
		"source_id": "000009823004",
		"name": "Ironskein",
		"cost": 10,
		"detachment": HEARTHBAND_DETACHMENT_ID,
		"description": "LEAGUES OF VOTANN model only. Add 2 to bearer's Wounds characteristic.",
	},
	"high-kahl": {
		"id": "high-kahl",
		"source_id": "000009823005",
		"name": "High Kâhl",
		"cost": 30,
		"detachment": HEARTHBAND_DETACHMENT_ID,
		"description": "Kahl model only. On 4+, destroyed models in bearer's unit fight on death before removal.",
	},
}

const STRATAGEMS := {
	"void-hardened": {
		"id": "void-hardened",
		"source_id": "000010436002",
		"name": "Void Hardened",
		"cost": 1,
		"turn": "either",
		"phase": "shooting_or_fight",
		"detachment": DETACHMENT_ID,
		"requires_mode": MODE_FORTIFY,
		"description": "In opponent's Shooting or either Fight phase when targeted, if army has Fortify Takeover, worsen incoming attacks' AP by 1.",
	},
	"honour-of-the-hold": {
		"id": "honour-of-the-hold",
		"source_id": "000010436003",
		"name": "Honour of the Hold",
		"cost": 1,
		"turn": "either",
		"phase": "fight",
		"detachment": DETACHMENT_ID,
		"description": "Fight phase; improve melee AP vs selected engaged enemy by 1, or by 2 if you spend 3YP.",
	},
	"ordered-retreat": {
		"id": "ordered-retreat",
		"source_id": "000010436004",
		"name": "Ordered Retreat",
		"cost": 1,
		"turn": "your",
		"phase": "movement",
		"detachment": DETACHMENT_ID,
		"description": "Just after falling back, eligible to shoot and declare a charge this turn.",
	},
	"ancestral-sentence": {
		"id": "ancestral-sentence",
		"source_id": "000010436005",
		"name": "Ancestral Sentence",
		"cost": 1,
		"turn": "your",
		"phase": "shooting",
		"detachment": DETACHMENT_ID,
		"description": "Shooting phase; ranged weapons gain [SUSTAINED HITS 1], or [SUSTAINED HITS 2] if you spend 3YP.",
	},
	"huntrs-mark": {
		"id": "huntrs-mark",
		"source_id": "000010436006",
		"name": "Huntr's Mark",
		"cost": 1,
		"turn": "your",
		"phase": "shooting",
		"detachment": DETACHMENT_ID,
		"description": "Shooting phase; re-roll Hit rolls of 1 and Wound rolls of 1 until end of phase.",
	},
	"reactive-reprisal": {
		"id": "reactive-reprisal",
		"source_id": "000010436007",
		"name": "Reactive Reprisal",
		"cost": 2,
		"turn": "opponent",
		"phase": "shooting",
		"detachment": DETACHMENT_ID,
		"requires_mode": MODE_FORTIFY,
		"description": "Opponent's Shooting phase after enemy shoots, if army has Fortify Takeover, shoot back targeting only that enemy unit.",
	},
	"brekkeknots": {
		"id": "brekkeknots",
		"source_id": "000009824002",
		"name": "Brêkkeknots",
		"cost": 1,
		"turn": "opponent",
		"phase": "shooting_or_fight",
		"detachment": HEARTHBAND_DETACHMENT_ID,
		"description": "Kahl, Uthar the Destined or Einhyr Hearthguard unit gains 4+ invulnerable save for the phase.",
	},
	"fury-of-the-hearth": {
		"id": "fury-of-the-hearth",
		"source_id": "000009824007",
		"name": "Fury of the Hearth",
		"cost": 1,
		"turn": "your",
		"phase": "shooting",
		"detachment": HEARTHBAND_DETACHMENT_ID,
		"description": "Einhyr Hearthguard unit gains +1 ranged Strength, plus [SUSTAINED HITS 1] if 1YP is spent.",
	},
	"superior-craftsmanship": {
		"id": "superior-craftsmanship",
		"source_id": "000009824004",
		"name": "Superior Craftsmanship",
		"cost": 2,
		"turn": "either",
		"phase": "fight",
		"detachment": HEARTHBAND_DETACHMENT_ID,
		"description": "Add 1 Damage to melee attacks targeting MONSTER or VEHICLE units until end of phase.",
	},
	"materialisation-matrices": {
		"id": "materialisation-matrices",
		"source_id": "000009824006",
		"name": "Materialisation Matrices",
		"cost": 1,
		"turn": "your",
		"phase": "movement",
		"detachment": HEARTHBAND_DETACHMENT_ID,
		"description": "Deep Strike outside 6\" horizontally from all enemy units; cannot declare a charge this turn.",
	},
	"sure-of-purpose": {
		"id": "sure-of-purpose",
		"source_id": "000009824003",
		"name": "Sure of Purpose",
		"cost": 1,
		"turn": "either",
		"phase": "fight",
		"detachment": HEARTHBAND_DETACHMENT_ID,
		"description": "Pile-in and Consolidation moves up to 6\" until end of phase.",
	},
	"unyielding-aggression": {
		"id": "unyielding-aggression",
		"source_id": "000009824005",
		"name": "Unyielding Aggression",
		"cost": 1,
		"turn": "your",
		"phase": "movement",
		"detachment": HEARTHBAND_DETACHMENT_ID,
		"description": "Just after Leagues of Votann Infantry falls back, eligible to shoot and charge this turn.",
	},
}

static func _slug(unit: Dictionary) -> String:
	var def_id := str(unit.get("definition_id", ""))
	return def_id.get_slice(":", 3) if def_id.count(":") >= 3 else ""

static func _has_keyword(unit: Dictionary, target_kw: String) -> bool:
	var wanted := target_kw.strip_edges().to_upper()
	for kw: Variant in unit.get("keywords", []):
		if str(kw).strip_edges().to_upper() == wanted:
			return true
	return false

static func is_votann_model(unit: Dictionary) -> bool:
	return str(unit.get("definition_id", "")).contains(":leagues-of-votann:") or _has_keyword(unit, "LEAGUES OF VOTANN")

static func is_votann_squad(state: Dictionary, squad: int) -> bool:
	if not state.get("squads", {}).has(squad):
		return false
	var sq: Dictionary = state.squads[squad]
	if str(sq.get("faction", "")) == FACTION_NAME:
		return true
	for model: int in state.get("units", {}):
		if int(state.units[model].get("squad", -1)) == squad and int(state.units[model].get("wounds", 0)) > 0:
			if is_votann_model(state.units[model]):
				return true
	return false

static func is_votann_player(state: Dictionary, player: int) -> bool:
	for squad: Variant in state.get("squads", {}):
		var sq: Dictionary = state.squads[squad]
		if int(sq.get("owner", -1)) == player and is_votann_squad(state, int(squad)):
			return true
	return false


static func enable(state: Dictionary, detachment_by_owner: Dictionary = {}) -> void:
	ensure_state(state)
	var votann: Dictionary = state.votann
	for owner: Variant in detachment_by_owner:
		var owner_int := int(owner)
		var det := str(detachment_by_owner[owner]).strip_edges().to_lower()
		if det.is_empty() or det == "none":
			det = DETACHMENT_ID
		votann.detachments[owner_int] = det
		if owner_int not in votann.owners and is_votann_player(state, owner_int):
			votann.owners.append(owner_int)
		if not votann.yield_points.has(owner_int):
			votann.yield_points[owner_int] = 0
		if not votann.efficiency_modes.has(owner_int):
			votann.efficiency_modes[owner_int] = MODE_HOSTILE
		if det == HEARTHBAND_DETACHMENT_ID:
			Capabilities.admit(state, HEARTHBAND_DETACHMENT_ID, "000001001")

static func ensure_state(state: Dictionary) -> void:
	if not state.has("votann") or not state.votann is Dictionary:
		state.votann = {}
	var votann: Dictionary = state.votann
	if not votann.has("owners"): votann.owners = []
	if not votann.has("detachments"): votann.detachments = {}
	if not votann.has("yield_points"): votann.yield_points = {}
	if not votann.has("efficiency_modes"): votann.efficiency_modes = {}
	if not votann.has("yp_spent_this_turn"): votann.yp_spent_this_turn = {}
	if not votann.has("turn_tracked"): votann.turn_tracked = int(state.get("turn", 1))
	if not votann.has("used"): votann.used = {}
	if not votann.has("active_effects"): votann.active_effects = {}
	if not votann.has("counted_destroyed_squads"): votann.counted_destroyed_squads = {}
	var active: Dictionary = votann.active_effects
	for key: String in [
		"oathbound_speculator", "iron_ambassador", "ancestral_sentence",
		"honour_of_the_hold", "huntrs_mark", "ordered_retreat",
		"void_hardened", "resource_transmutation", "geomantic_hunters",
		"breaching_fire_targets", "scanner_uplinks_targets",
		"subterranean_explosives_targets", "ancestral_crest_discount",
	]:
		if not active.has(key): active[key] = {}

	var current_turn := int(state.get("turn", 1))
	if int(votann.turn_tracked) != current_turn:
		votann.yp_spent_this_turn = {}
		votann.turn_tracked = current_turn

	for owner in [1, 2]:
		if is_votann_player(state, owner):
			if owner not in votann.owners:
				votann.owners.append(owner)
			if not votann.yield_points.has(owner):
				votann.yield_points[owner] = 0
			if not votann.efficiency_modes.has(owner):
				votann.efficiency_modes[owner] = MODE_HOSTILE
			if not votann.detachments.has(owner):
				var selected := str(state.get("detachments", {}).get(owner, DETACHMENT_ID)).strip_edges().to_lower()
				votann.detachments[owner] = selected if not selected.is_empty() else DETACHMENT_ID

static func is_needgaard_oathband(state: Dictionary, player: int) -> bool:
	ensure_state(state)
	if not is_votann_player(state, player) and not state.votann.detachments.has(player):
		return false
	var det := str(state.votann.detachments.get(player, DETACHMENT_ID))
	return det == DETACHMENT_ID

static func is_hearthband(state: Dictionary, player: int) -> bool:
	ensure_state(state)
	if not is_votann_player(state, player) and not state.votann.detachments.has(player):
		return false
	return str(state.votann.detachments.get(player, DETACHMENT_ID)) == HEARTHBAND_DETACHMENT_ID

static func _is_engaged_with(state: Dictionary, attacker_squad: int, target_squad: int) -> bool:
	if target_squad < 0:
		return false
	for m: int in _living_squad_models(state, attacker_squad):
		if bool(state.units[m].get("on_battlefield", true)) and Geometry.distance_to_target(state, state.units[m], target_squad) <= 1.0 + Geometry.EPSILON:
			return true
	return false

static func _is_methodical_annihilation_target(state: Dictionary, attacker_squad: int, attacker_model: int, target_squad: int) -> bool:
	if target_squad < 0:
		return false
	if _is_engaged_with(state, attacker_squad, target_squad):
		return true
	var check_model := attacker_model
	if check_model < 0:
		var living := _living_squad_models(state, attacker_squad)
		if not living.is_empty():
			check_model = living[0]
	return check_model >= 0 and _is_closest_eligible_target(state, attacker_squad, check_model, target_squad)

static func yield_points(state: Dictionary, player: int) -> int:
	ensure_state(state)
	return int(state.votann.yield_points.get(player, 0))

static func efficiency_mode(state: Dictionary, player: int) -> String:
	ensure_state(state)
	return str(state.votann.efficiency_modes.get(player, MODE_HOSTILE))

static func is_hostile_acquisition(state: Dictionary, player: int) -> bool:
	return is_votann_player(state, player) and efficiency_mode(state, player) == MODE_HOSTILE

static func is_fortify_takeover(state: Dictionary, player: int) -> bool:
	return is_votann_player(state, player) and efficiency_mode(state, player) == MODE_FORTIFY

static func gain_yield_points(state: Dictionary, player: int, amount: int, reason: String = "") -> Dictionary:
	ensure_state(state)
	if amount < 0:
		return {"error": "Cannot gain negative Yield Points.", "ok": false}
	var current := int(state.votann.yield_points.get(player, 0))
	var updated := current + amount
	state.votann.yield_points[player] = updated
	if amount > 0 and not reason.is_empty() and state.get("events", []) is Array:
		state.events.append({
			"revision": int(state.get("revision", 0)) + 1,
			"message": "Player %d gained %d YP (%s; total %d YP)." % [player, amount, reason, updated],
		})
	return {"error": "", "ok": true, "yp": updated, "gained": amount}

static func spend_yield_points(state: Dictionary, player: int, amount: int, reason: String = "") -> Dictionary:
	ensure_state(state)
	if amount < 0:
		return {"error": "Cannot spend negative Yield Points.", "ok": false}
	var current := int(state.votann.yield_points.get(player, 0))
	if current < amount:
		return {"error": "Not enough Yield Points (%d available, %d required)." % [current, amount], "ok": false}
	var updated := current - amount
	state.votann.yield_points[player] = updated
	state.votann.yp_spent_this_turn[player] = int(state.votann.yp_spent_this_turn.get(player, 0)) + amount
	if amount > 0 and not reason.is_empty() and state.get("events", []) is Array:
		state.events.append({
			"revision": int(state.get("revision", 0)) + 1,
			"message": "Player %d spent %d YP (%s; %d YP remaining)." % [player, amount, reason, updated],
		})
	return {"error": "", "ok": true, "yp": updated, "spent": amount}

static func _phase_key(state: Dictionary) -> String:
	return "%d:%s" % [int(state.get("turn", 1)), str(state.get("phase", ""))]

static func _objective_in_player_dz(objective: Dictionary, player: int) -> bool:
	if int(objective.get("deployment_zone_owner", -1)) == player:
		return true
	if int(objective.get("deployment_zone", 0)) == player:
		return true
	if bool(objective.get("in_p1_deployment_zone", false)) and player == 1:
		return true
	if bool(objective.get("in_p2_deployment_zone", false)) and player == 2:
		return true
	return false

static func compute_command_yp_gain(in_dz_controlled: int, non_dz_controlled: int, more_than_opponent: bool, round_num: int) -> int:
	var gained := 0
	if in_dz_controlled >= 1:
		gained += 1
	if round_num >= 2:
		if non_dz_controlled >= 1:
			gained += 1
		if non_dz_controlled >= 2:
			gained += 1
		if more_than_opponent:
			gained += 1
	return gained

static func resolve_command_yp(state: Dictionary, player: int, in_dz_controlled: int, non_dz_controlled: int, more_than_opponent: bool, round_num: int = -1, update_mode: bool = true) -> Dictionary:
	ensure_state(state)
	var effective_round := round_num if round_num > 0 else int(state.get("round", 1))
	var gained := compute_command_yp_gain(in_dz_controlled, non_dz_controlled, more_than_opponent, effective_round)
	if gained > 0:
		gain_yield_points(state, player, gained, "Prioritised Efficiency (Command phase)")
	var total := yield_points(state, player)
	if update_mode:
		state.votann.efficiency_modes[player] = MODE_FORTIFY if total >= YP_THRESHOLD else MODE_HOSTILE
	return {
		"error": "",
		"gained": gained,
		"yp": total,
		"mode": efficiency_mode(state, player),
	}

static func end_command(state: Dictionary) -> void:
	ensure_state(state)
	var objectives: Array = state.get("mission", {}).get("objectives", [])
	var active_player := int(state.get("active", 1))
	var round_num := int(state.get("round", 1))
	for owner_var: Variant in state.votann.owners:
		var owner := int(owner_var)
		var other := 3 - owner
		var in_dz := 0
		var non_dz := 0
		var own_total := 0
		var opp_total := 0
		for obj: Variant in objectives:
			if not obj is Dictionary:
				continue
			var ctrl := int(obj.get("controller", 0))
			if ctrl == owner:
				own_total += 1
				if _objective_in_player_dz(obj, owner):
					in_dz += 1
				else:
					non_dz += 1
			elif ctrl == other:
				opp_total += 1
		resolve_command_yp(state, owner, in_dz, non_dz, own_total > opp_total, round_num, owner == active_player)

static func apply_computational_mastermind(state: Dictionary, model_id: int, delta_yp: int) -> Dictionary:
	## Memnyr Strategist: before mode evaluation at end of your Command phase, per objective
	## you control with a living Memnyr Strategist within range, spend 1YP or gain 1YP.
	ensure_state(state)
	if not state.get("units", {}).has(model_id):
		return {"error": "Unknown Memnyr Strategist model."}
	var unit: Dictionary = state.units[model_id]
	if _slug(unit) != "memnyr-strategist" or int(unit.get("wounds", 0)) <= 0 or not bool(unit.get("on_battlefield", true)):
		return {"error": "Memnyr Strategist must be alive on the battlefield."}
	if delta_yp not in [-1, 1]:
		return {"error": "Computational Mastermind adjusts YP by -1 or +1."}
	var owner := int(unit.get("owner", 1))
	var res := gain_yield_points(state, owner, 1, "Computational Mastermind") if delta_yp > 0 else spend_yield_points(state, owner, 1, "Computational Mastermind")
	if not res.get("ok", false):
		return res
	var total := yield_points(state, owner)
	if int(state.get("active", 1)) == owner and str(state.get("phase", "")) == "command":
		state.votann.efficiency_modes[owner] = MODE_FORTIFY if total >= YP_THRESHOLD else MODE_HOSTILE
	return {"error": "", "yp": total, "mode": efficiency_mode(state, owner)}

static func end_turn(state: Dictionary) -> void:
	ensure_state(state)
	for model: int in state.get("units", {}):
		var unit: Dictionary = state.units[model]
		if int(unit.get("wounds", 0)) <= 0 or not bool(unit.get("on_battlefield", true)) or int(unit.get("embarked_transport", -1)) >= 0:
			continue
		var squad := int(unit.get("squad", -1))
		if str(state.get("squads", {}).get(squad, {}).get("enhancement_id", "")) != "dead-reckoning":
			continue
		if not _has_keyword(unit, "CHARACTER"):
			continue
		var owner := int(unit.get("owner", 1))
		var use_key := "dead-reckoning:%d:%d" % [owner, int(state.get("turn", 1))]
		if state.votann.used.has(use_key):
			continue
		if int(state.votann.yp_spent_this_turn.get(owner, 0)) == 0:
			state.votann.used[use_key] = true
			gain_yield_points(state, owner, 1, "Dead Reckoning")

	var active_turn := int(state.get("turn", 1))
	# Clear end-of-phase-style targets only if expired.
	var active: Dictionary = state.votann.active_effects
	var expire_phase: Dictionary = active.get("breaching_fire_targets", {})
	for target_id: Variant in expire_phase.keys():
		if int(expire_phase[target_id].get("expires_turn", 999999)) <= active_turn and int(expire_phase[target_id].get("owner", -1)) == int(state.get("active", -1)):
			expire_phase.erase(target_id)
	var scanner_targets: Dictionary = active.get("scanner_uplinks_targets", {})
	for target_id: Variant in scanner_targets.keys():
		if int(scanner_targets[target_id].get("expires_turn", 999999)) <= active_turn and int(scanner_targets[target_id].get("owner", -1)) == int(state.get("active", -1)):
			scanner_targets.erase(target_id)
	state.votann.yp_spent_this_turn = {}

static func start_round_reset(state: Dictionary) -> void:
	ensure_state(state)

static func _living_squad_models(state: Dictionary, squad: int) -> Array[int]:
	var result: Array[int] = []
	for model: int in state.get("units", {}):
		if int(state.units[model].get("squad", -1)) == squad and int(state.units[model].get("wounds", 0)) > 0:
			result.append(model)
	return result

static func _squad_destroyed(state: Dictionary, squad: int) -> bool:
	return state.get("squads", {}).has(squad) and _living_squad_models(state, squad).is_empty()

static func handle_leader_retinue_destroyed(state: Dictionary, destroyed_models: Array[int]) -> Array[int]:
	ensure_state(state)
	var extra_destroyed: Array[int] = []
	for dead_model: int in destroyed_models:
		if not state.get("units", {}).has(dead_model):
			continue
		var dead_unit: Dictionary = state.units[dead_model]
		if int(dead_unit.get("wounds", 0)) > 0:
			continue
		var slug := _slug(dead_unit)
		var role := str(dead_unit.get("votann_model_role", ""))
		var squad := int(dead_unit.get("squad", -1))
		if slug == "grimnyr" and (role == "grimnyr" or _has_keyword(dead_unit, "PSYKER")):
			for candidate: int in _living_squad_models(state, squad):
				var cu: Dictionary = state.units[candidate]
				if str(cu.get("votann_model_role", "")) == "corv" or _has_keyword(cu, "CORV"):
					cu.wounds = 0
					cu.on_battlefield = false
					extra_destroyed.append(candidate)
		elif slug == "brokhyr-iron-master" and (role == "iron-master" or _has_keyword(dead_unit, "IRON-MASTER")):
			for candidate: int in _living_squad_models(state, squad):
				var cu: Dictionary = state.units[candidate]
				if str(cu.get("votann_model_role", "")).begins_with("ecog") or _has_keyword(cu, "E-COG"):
					cu.wounds = 0
					cu.on_battlefield = false
					extra_destroyed.append(candidate)

	# Martial Leverage: whenever an enemy unit is destroyed, Needgaârd Oathband player gains 1YP.
	var checked_squads: Dictionary = {}
	for dead_model: int in destroyed_models + extra_destroyed:
		if not state.get("units", {}).has(dead_model):
			continue
		var sq := int(state.units[dead_model].get("squad", -1))
		if checked_squads.has(sq) or not _squad_destroyed(state, sq):
			continue
		checked_squads[sq] = true
		if state.votann.counted_destroyed_squads.has(sq):
			continue
		state.votann.counted_destroyed_squads[sq] = true
		var victim_owner := int(state.squads[sq].get("owner", 0))
		var enemy_owner := 3 - victim_owner
		if is_needgaard_oathband(state, enemy_owner):
			gain_yield_points(state, enemy_owner, 1, "Martial Leverage")
	return extra_destroyed

static func record_seized_opportunity(state: Dictionary, kahl_squad: int) -> Dictionary:
	ensure_state(state)
	if not state.get("squads", {}).has(kahl_squad):
		return {"error": "Unknown unit."}
	var owner := int(state.squads[kahl_squad].get("owner", 1))
	var key := "seized-opportunity:%d:%s" % [owner, _phase_key(state)]
	if state.votann.used.has(key):
		return {"error": "Seized Opportunity has already been used this phase."}
	var has_kahl := false
	for model: int in _living_squad_models(state, kahl_squad):
		if _slug(state.units[model]) == "kahl":
			has_kahl = true
			break
	if not has_kahl:
		return {"error": "Unit does not contain a living Kâhl."}
	state.votann.used[key] = true
	return gain_yield_points(state, owner, 1, "Seized Opportunity")

static func activate_enhancement(state: Dictionary, enhancement_id: String, bearer_model: int, params: Dictionary = {}) -> Dictionary:
	ensure_state(state)
	if not state.get("units", {}).has(bearer_model):
		return {"error": "Unknown bearer model."}
	var unit: Dictionary = state.units[bearer_model]
	if int(unit.get("wounds", 0)) <= 0:
		return {"error": "Bearer must be alive."}
	var squad := int(unit.get("squad", -1))
	var owner := int(unit.get("owner", 1))
	if str(state.get("squads", {}).get(squad, {}).get("enhancement_id", "")) != enhancement_id:
		return {"error": "Bearer does not have %s." % enhancement_id}
	if enhancement_id == "oathbound-speculator":
		var spend_res := spend_yield_points(state, owner, 3, "Oathbound Speculator")
		if not spend_res.get("ok", false):
			return spend_res
		state.votann.active_effects.oathbound_speculator[squad] = {"phase_key": _phase_key(state)}
		return {"error": "", "ok": true, "yp": spend_res.yp}
	if enhancement_id == "iron-ambassador":
		var battle_key := "iron-ambassador:%d" % bearer_model
		if state.votann.used.has(battle_key):
			return {"error": "Iron Ambassador has already been used this battle."}
		var has_combi := false
		for w: Variant in unit.get("ranged_weapons", []):
			if w is Dictionary and str(w.get("id", "")) == "autoch-pattern-combi-bolter":
				has_combi = true
		if not has_combi:
			return {"error": "Iron Ambassador requires an Autoch-pattern combi-bolter."}
		var spent_yp := clampi(int(params.get("yp", 1)), 1, 3)
		var spend_res := spend_yield_points(state, owner, spent_yp, "Iron Ambassador")
		if not spend_res.get("ok", false):
			return spend_res
		state.votann.used[battle_key] = true
		state.votann.active_effects.iron_ambassador[bearer_model] = {"phase_key": _phase_key(state), "damage_bonus": spent_yp}
		return {"error": "", "ok": true, "damage_bonus": spent_yp, "yp": spend_res.yp}
	if enhancement_id == "ancestral-crest":
		var turn_key := "ancestral-crest:%d:%d" % [bearer_model, int(state.get("turn", 1))]
		if state.votann.used.has(turn_key):
			return {"error": "Ancestral Crest has already been used this turn."}
		var spend_res := spend_yield_points(state, owner, 1, "Ancestral Crest")
		if not spend_res.get("ok", false):
			return spend_res
		state.votann.used[turn_key] = true
		state.votann.active_effects.ancestral_crest_discount[squad] = {"phase_key": _phase_key(state), "cp_discount": 1}
		return {"error": "", "ok": true, "cp_discount": 1, "yp": spend_res.yp}
	return {"error": "Unknown or passive-only enhancement: " + enhancement_id}

static func activate_stratagem(state: Dictionary, stratagem_id: String, squad: int, params: Dictionary = {}) -> Dictionary:
	ensure_state(state)
	if not STRATAGEMS.has(stratagem_id):
		return {"error": "Unknown Needgaârd Oathband stratagem: " + stratagem_id}
	if not state.get("squads", {}).has(squad):
		return {"error": "Unknown target squad."}
	if _living_squad_models(state, squad).is_empty() or not is_votann_squad(state, squad):
		return {"error": "Target must be a living Leagues of Votann unit."}
	var owner := int(state.squads[squad].get("owner", 1))
	if not is_needgaard_oathband(state, owner):
		return {"error": "%s requires the Needgaârd Oathband detachment." % STRATAGEMS[stratagem_id].name}

	var spec: Dictionary = STRATAGEMS[stratagem_id]
	if str(spec.get("requires_mode", "")) == MODE_FORTIFY and not is_fortify_takeover(state, owner):
		return {"error": "%s can only be used while your army has Fortify Takeover." % spec.name}

	var cp_cost := int(spec.cost)
	var cp_discount := stratagem_cp_discount(state, owner, squad)
	var final_cp := maxi(0, cp_cost - cp_discount)
	var charge_cp := not bool(params.get("skip_cp", false))
	if charge_cp and int(state.get("cp", {}).get(owner, 0)) < final_cp:
		return {"error": "Not enough CP for %s (%d required)." % [spec.name, final_cp]}

	var spent_yp := 0
	if stratagem_id in ["ancestral-sentence", "honour-of-the-hold"] and bool(params.get("spend_yp", false)):
		spent_yp = 3
		if yield_points(state, owner) < spent_yp:
			return {"error": "Not enough Yield Points (%d required)." % spent_yp}

	var current_key := _phase_key(state)
	if charge_cp:
		state.cp[owner] = int(state.get("cp", {}).get(owner, 0)) - final_cp
		if cp_discount > 0:
			consume_stratagem_cp_discount(state, owner, squad)
	if spent_yp > 0:
		spend_yield_points(state, owner, spent_yp, spec.name)

	var active: Dictionary = state.votann.active_effects
	if stratagem_id == "void-hardened":
		active.void_hardened[squad] = {"phase_key": current_key, "ap_worsen": 1}
	elif stratagem_id == "honour-of-the-hold":
		var target_squad := int(params.get("target_squad", -1))
		active.honour_of_the_hold[squad] = {"phase_key": current_key, "target_squad": target_squad, "ap_bonus": 2 if spent_yp > 0 else 1}
	elif stratagem_id == "ordered-retreat":
		active.ordered_retreat[squad] = {"turn": int(state.get("turn", 1))}
	elif stratagem_id == "ancestral-sentence":
		active.ancestral_sentence[squad] = {"phase_key": current_key, "sustained_hits": 2 if spent_yp > 0 else 1}
	elif stratagem_id == "huntrs-mark":
		active.huntrs_mark[squad] = {"phase_key": current_key}
	elif stratagem_id == "reactive-reprisal":
		active["reactive_reprisal_last"] = {"squad": squad, "target_squad": int(params.get("target_squad", -1)), "phase_key": current_key}

	return {"error": "", "ok": true, "cp_spent": final_cp if charge_cp else 0, "yp_spent": spent_yp, "yp": yield_points(state, owner)}

static func ordered_retreat_active(state: Dictionary, squad: int) -> bool:
	ensure_state(state)
	var rec: Variant = state.votann.active_effects.ordered_retreat.get(squad, {})
	return rec is Dictionary and not rec.is_empty() and int(rec.get("turn", -1)) == int(state.get("turn", 1))

static func activate_resource_transmutation(state: Dictionary, model_id: int) -> Dictionary:
	ensure_state(state)
	if not state.get("units", {}).has(model_id):
		return {"error": "Unknown Arkanyst Evaluator model."}
	var unit: Dictionary = state.units[model_id]
	if _slug(unit) != "arkanyst-evaluator" or int(unit.get("wounds", 0)) <= 0:
		return {"error": "Arkanyst Evaluator must be alive."}
	var owner := int(unit.get("owner", 1))
	var turn_key := "resource-transmutation:%d" % int(state.get("turn", 1))
	if state.votann.used.has(turn_key):
		return {"error": "Resource Transmutation has already been used this turn."}
	var spend_res := spend_yield_points(state, owner, 1, "Resource Transmutation")
	if not spend_res.get("ok", false):
		return spend_res
	state.votann.used[turn_key] = true
	state.votann.active_effects.resource_transmutation[model_id] = {"phase_key": _phase_key(state)}
	return {"error": "", "ok": true, "yp": spend_res.yp}

static func activate_geomantic_hunters(state: Dictionary, squad: int) -> Dictionary:
	ensure_state(state)
	var battle_key := "geomantic-hunters:%d" % squad
	var uses := int(state.votann.used.get(battle_key, 0))
	if uses >= 2:
		return {"error": "Geomantic Hunters can be used at most twice per battle."}
	var has_shakers := false
	for model: int in _living_squad_models(state, squad):
		if _slug(state.units[model]) == "cthonian-earthshakers":
			has_shakers = true
			break
	if not has_shakers:
		return {"error": "Geomantic Hunters requires living Cthonian Earthshakers."}
	state.votann.used[battle_key] = uses + 1
	state.votann.active_effects.geomantic_hunters[squad] = {"phase_key": _phase_key(state)}
	return {"error": "", "ok": true, "remaining_tokens": 2 - (uses + 1)}

static func mark_breaching_fire(state: Dictionary, attacker_squad: int, target_squad: int) -> void:
	ensure_state(state)
	var owner := int(state.get("squads", {}).get(attacker_squad, {}).get("owner", 1))
	state.votann.active_effects.breaching_fire_targets[target_squad] = {"owner": owner, "expires_turn": int(state.get("turn", 1)) + 2}

static func mark_scanner_uplinks(state: Dictionary, attacker_squad: int, target_squad: int) -> void:
	ensure_state(state)
	var owner := int(state.get("squads", {}).get(attacker_squad, {}).get("owner", 1))
	state.votann.active_effects.scanner_uplinks_targets[target_squad] = {"owner": owner, "expires_turn": int(state.get("turn", 1)) + 1}

static func _squad_near_objectives(state: Dictionary, squad: int, required_controller: int = -1) -> bool:
	for obj: Variant in state.get("mission", {}).get("objectives", []):
		if not obj is Dictionary:
			continue
		if required_controller >= 0 and int(obj.get("controller", 0)) != required_controller:
			continue
		var center: Variant = obj.get("position")
		var radius := float(obj.get("radius", 3.0))
		if not center is Vector2:
			continue
		var center_vec: Vector2 = center
		for model: int in _living_squad_models(state, squad):
			var u: Dictionary = state.units[model]
			if not bool(u.get("on_battlefield", true)) or not u.get("position") is Vector2:
				continue
			var pos: Vector2 = u.position
			if pos.distance_to(center_vec) <= radius + float(u.get("radius", 0.5)) + 0.001:
				return true
	return false

static func _target_near_objective(state: Dictionary, target_squad: int) -> bool:
	return _squad_near_objectives(state, target_squad, -1)

static func _attacker_near_controlled_objective(state: Dictionary, squad: int, owner: int) -> bool:
	return _squad_near_objectives(state, squad, owner)

static func _squad_has_slug(state: Dictionary, squad: int, slug: String) -> bool:
	for model: int in _living_squad_models(state, squad):
		if _slug(state.units[model]) == slug:
			return true
	return false

static func _has_living_wargear_flag(state: Dictionary, squad: int, key: String, expected: Variant = true) -> bool:
	for model: int in _living_squad_models(state, squad):
		var val: Variant = state.units[model].get(key, null)
		if val != null and val == expected:
			return true
	return false

static func _is_closest_eligible_target(state: Dictionary, attacker_squad: int, attacker_model: int, target_squad: int) -> bool:
	if not state.get("units", {}).has(attacker_model):
		return false
	var attacker: Dictionary = state.units[attacker_model]
	var attacker_owner := int(attacker.get("owner", 1))
	var target_dist := Geometry.distance_to_target(state, attacker, target_squad)
	for other_sq: int in state.get("squads", {}):
		if int(state.squads[other_sq].get("owner", 0)) == attacker_owner:
			continue
		if _living_squad_models(state, other_sq).is_empty():
			continue
		var any_on_board := false
		for m: int in _living_squad_models(state, other_sq):
			if bool(state.units[m].get("on_battlefield", true)):
				any_on_board = true
				break
		if not any_on_board:
			continue
		if Geometry.distance_to_target(state, attacker, other_sq) + 0.001 < target_dist:
			return false
	return true

static func hit_bonus(state: Dictionary, attacker_squad: int, _attacker_model: int, target_squad: int, _melee: bool) -> int:
	ensure_state(state)
	var bonus := 0
	if is_votann_squad(state, attacker_squad):
		var owner := int(state.get("squads", {}).get(attacker_squad, {}).get("owner", 1))
		if is_hostile_acquisition(state, owner) and _target_near_objective(state, target_squad):
			bonus += 1
		elif is_fortify_takeover(state, owner) and _attacker_near_controlled_objective(state, attacker_squad, owner):
			bonus += 1
	if state.votann.active_effects.scanner_uplinks_targets.has(attacker_squad):
		bonus -= 1
	return bonus

static func attacker_wound_modifier(state: Dictionary, attacker_squad: int) -> int:
	ensure_state(state)
	var rec: Variant = state.votann.active_effects.oathbound_speculator.get(attacker_squad, {})
	if rec is Dictionary and not rec.is_empty() and str(rec.get("phase_key", "")) == _phase_key(state):
		return 1
	return 0

static func defender_wound_modifier(state: Dictionary, defender_squad: int, strength: int, toughness: int) -> int:
	ensure_state(state)
	if not is_votann_squad(state, defender_squad) or strength <= toughness:
		return 0
	var owner := int(state.get("squads", {}).get(defender_squad, {}).get("owner", 1))
	if not is_fortify_takeover(state, owner):
		return 0
	for model: int in _living_squad_models(state, defender_squad):
		if _has_keyword(state.units[model], "VEHICLE"):
			return 0
	return -1

static func hit_reroll(state: Dictionary, attacker_squad: int, attacker_model: int, target_squad: int, melee: bool) -> String:
	ensure_state(state)
	var huntrs: Variant = state.votann.active_effects.huntrs_mark.get(attacker_squad, {})
	if huntrs is Dictionary and not huntrs.is_empty() and str(huntrs.get("phase_key", "")) == _phase_key(state):
		return "ones"
	if melee or not is_votann_squad(state, attacker_squad):
		return "none"
	if _squad_has_slug(state, attacker_squad, "hearthkyn-warriors"):
		return "ones"
	if _squad_has_slug(state, attacker_squad, "hekaton-land-fortress"):
		var has_scanner := true
		for m: int in _living_squad_models(state, attacker_squad):
			if _slug(state.units[m]) == "hekaton-land-fortress" and not bool(state.units[m].get("votann_hekaton_panspectral_scanner", true)):
				has_scanner = false
		if has_scanner:
			return "ones"
	if _squad_has_slug(state, attacker_squad, "hernkyn-pioneers") and _has_living_wargear_flag(state, attacker_squad, "votann_pioneer_wargear", "panspectral-scanner"):
		return "ones"
	if _squad_has_slug(state, attacker_squad, "einhyr-hearthguard") and _is_closest_eligible_target(state, attacker_squad, attacker_model, target_squad):
		return "ones"
	return "none"

static func wound_reroll(state: Dictionary, attacker_squad: int, weapon_id: String, melee: bool, attacker_model: int = -1, target_squad: int = -1) -> String:
	ensure_state(state)
	var geo: Variant = state.votann.active_effects.geomantic_hunters.get(attacker_squad, {})
	if not melee and weapon_id == "breacher-ordnance" and geo is Dictionary and not geo.is_empty() and str(geo.get("phase_key", "")) == _phase_key(state):
		return "all"
	var huntrs: Variant = state.votann.active_effects.huntrs_mark.get(attacker_squad, {})
	if huntrs is Dictionary and not huntrs.is_empty() and str(huntrs.get("phase_key", "")) == _phase_key(state):
		return "ones"
	if str(state.get("squads", {}).get(attacker_squad, {}).get("enhancement_id", "")) == "oathbound-speculator":
		return "ones"
	if not melee and _squad_has_slug(state, attacker_squad, "brokhyr-iron-master"):
		return "ones"
	if is_votann_squad(state, attacker_squad):
		var owner := int(state.get("squads", {}).get(attacker_squad, {}).get("owner", 1))
		if is_hearthband(state, owner) and _is_methodical_annihilation_target(state, attacker_squad, attacker_model, target_squad):
			return "ones"
	return "none"

static func ignores_hit_modifiers(state: Dictionary, attacker_squad: int, _model_id: int, melee: bool) -> bool:
	ensure_state(state)
	if melee or not is_votann_squad(state, attacker_squad):
		return false
	if _squad_has_slug(state, attacker_squad, "hekaton-land-fortress"):
		return true
	if _squad_has_slug(state, attacker_squad, "hernkyn-pioneers") and _has_living_wargear_flag(state, attacker_squad, "votann_pioneer_wargear", "rollbar-searchlight"):
		return true
	return false

static func ignores_bs_modifiers(state: Dictionary, attacker_squad: int, melee: bool) -> bool:
	ensure_state(state)
	return not melee and _squad_has_slug(state, attacker_squad, "hekaton-land-fortress")

static func ignores_cover_for_target(state: Dictionary, target_squad: int) -> bool:
	ensure_state(state)
	return state.votann.active_effects.breaching_fire_targets.has(target_squad)

static func conversion_critical_applies(_state: Dictionary, weapon_id: String, distance: float, melee: bool) -> bool:
	return not melee and distance > 12.0 + 0.001 and weapon_id in ["sp-conversion-beamer", "sp-heavy-conversion-beamer"]

static func overcharge_hazard_modifier(weapon_id: String, profile_id: String) -> int:
	return -2 if weapon_id == "transmatter-inverter" and profile_id == "overcharge" else 0

static func invulnerable_save_override(state: Dictionary, unit: Dictionary, _melee: bool) -> int:
	if not is_votann_model(unit):
		return 0
	var slug := _slug(unit)
	if slug == "einhyr-champion":
		return 4 if str(unit.get("votann_crest", "weavefield-crest")) == "weavefield-crest" else 0
	var squad := int(unit.get("squad", -1))
	if not state.get("squads", {}).has(squad):
		return 0
	var best := 0
	for m: int in _living_squad_models(state, squad):
		var member: Dictionary = state.units[m]
		var ms := _slug(member)
		if ms == "uthar-the-destined":
			best = 5 if best == 0 else mini(best, 5)
		elif ms == "kahl" and str(member.get("votann_crest", "rampart-crest")) == "rampart-crest":
			best = 5 if best == 0 else mini(best, 5)
		elif ms == "hearthkyn-warriors" and int(member.get("saved_equipment_model_index", m % 100)) == 0:
			best = 5 if best == 0 else mini(best, 5)
		elif ms == "einhyr-hearthguard" and str(member.get("votann_crest", "")) == "weavefield-crest":
			best = 5 if best == 0 else mini(best, 5)
	return best

static func unit_has_deep_strike(state: Dictionary, squad: int) -> bool:
	for m: int in _living_squad_models(state, squad):
		if str(state.units[m].get("votann_crest", "")) == "teleport-crest":
			return true
	return false

static func fortify_feel_no_pain(state: Dictionary, squad: int) -> Array:
	if _squad_has_slug(state, squad, "grimnyr") and bool(state.get("squads", {}).get(squad, {}).get("attached", false)):
		return [{"target": 5, "against": "any"}]
	return []

static func can_reroll_advance(state: Dictionary, squad: int) -> bool:
	if not is_votann_squad(state, squad):
		return false
	var owner := int(state.get("squads", {}).get(squad, {}).get("owner", 1))
	return is_hostile_acquisition(state, owner)

static func can_reroll_charge(state: Dictionary, squad: int) -> bool:
	return can_reroll_advance(state, squad)

static func advance_bonus(state: Dictionary, squad: int) -> int:
	return 1 if bool(state.get("squads", {}).get(squad, {}).get("attached", false)) and _squad_has_slug(state, squad, "einhyr-champion") else 0

static func charge_bonus(state: Dictionary, squad: int) -> int:
	return advance_bonus(state, squad)

static func overwatch_hit_threshold(state: Dictionary, squad: int) -> int:
	if not _squad_has_slug(state, squad, "ironkin-steeljacks-with-heavy-volkanite-disintegrators"):
		return 0
	var owner := int(state.get("squads", {}).get(squad, {}).get("owner", 1))
	return 4 if is_fortify_takeover(state, owner) else 5

static func stratagem_cp_discount(state: Dictionary, player: int, squad: int, stratagem_id: String = "") -> int:
	# Read-only cost query: it must not initialise the Votann block, because it runs while
	# rendering menus and while saving. Mutating here changed state behind saves and
	# broke exact resume (see tests/test_tactical_training.gd).
	var votann: Variant = state.get("votann", {})
	var effects: Dictionary = votann.get("active_effects", {}) if votann is Dictionary else {}
	var used: Dictionary = votann.get("used", {}) if votann is Dictionary else {}
	var round_num := int(state.get("round", 1))
	if stratagem_id == "command-reroll":
		var ancestral: Dictionary = effects.get("ancestral_crest_discount", {}) if effects.get("ancestral_crest_discount", {}) is Dictionary else {}
		var ac: Variant = ancestral.get(squad, {})
		if ac is Dictionary and not ac.is_empty() and str(ac.get("phase_key", "")) == _phase_key(state):
			return int(ac.get("cp_discount", 1))
	if stratagem_id in ["fire-overwatch", "heroic-intervention"] and _squad_has_slug(state, squad, "memnyr-strategist"):
		for m: int in _living_squad_models(state, squad):
			if _slug(state.units[m]) == "memnyr-strategist":
				if not used.has("predictive-guidance:%d:%d" % [m, round_num]):
					return 1
	if stratagem_id == "heroic-intervention" and _squad_has_slug(state, squad, "berehk-stornbrow"):
		return 1
	for m: int in state.get("units", {}):
		var u: Dictionary = state.units[m]
		if int(u.get("owner", -1)) != player or int(u.get("wounds", 0)) <= 0 or _slug(u) != "uthar-the-destined":
			continue
		if used.has("grim-efficiency:%d:%d" % [m, round_num]):
			continue
		for target_m: int in _living_squad_models(state, squad):
			if Geometry.edge(u, state.units[target_m]) <= 12.0 + Geometry.EPSILON:
				return 1
	return 0

static func consume_stratagem_cp_discount(state: Dictionary, player: int, squad: int, stratagem_id: String = "") -> void:
	ensure_state(state)
	var round_num := int(state.get("round", 1))
	if stratagem_id == "command-reroll" and state.votann.active_effects.ancestral_crest_discount.has(squad):
		state.votann.active_effects.ancestral_crest_discount.erase(squad)
		return
	if stratagem_id in ["fire-overwatch", "heroic-intervention"] and _squad_has_slug(state, squad, "memnyr-strategist"):
		for m: int in _living_squad_models(state, squad):
			if _slug(state.units[m]) == "memnyr-strategist" and not state.votann.used.has("predictive-guidance:%d:%d" % [m, round_num]):
				state.votann.used["predictive-guidance:%d:%d" % [m, round_num]] = true
				return
	if stratagem_id == "heroic-intervention" and _squad_has_slug(state, squad, "berehk-stornbrow"):
		return
	for m: int in state.get("units", {}):
		var u: Dictionary = state.units[m]
		if int(u.get("owner", -1)) != player or int(u.get("wounds", 0)) <= 0 or _slug(u) != "uthar-the-destined":
			continue
		var key := "grim-efficiency:%d:%d" % [m, round_num]
		if state.votann.used.has(key):
			continue
		for target_m: int in _living_squad_models(state, squad):
			if Geometry.edge(u, state.units[target_m]) <= 12.0 + Geometry.EPSILON:
				state.votann.used[key] = true
				return

static func multiwave_comms_trigger(state: Dictionary, squad: int, roller: Callable) -> Dictionary:
	ensure_state(state)
	if not _has_living_wargear_flag(state, squad, "votann_pioneer_wargear", "multiwave-comms-array"):
		return {"error": "", "triggered": false, "gained": 0}
	if not roller.is_valid():
		return {"error": "Multiwave Comms Array requires a valid D6 roller.", "triggered": false, "gained": 0}
	var roll := int(roller.call())
	var gained := 1 if roll >= 5 else 0
	var owner := int(state.squads[squad].get("owner", 1))
	if gained > 0:
		state.cp[owner] = int(state.get("cp", {}).get(owner, 0)) + 1
	return {"error": "", "triggered": true, "roll": roll, "gained": gained}

static func apply_weapon_bonuses(state: Dictionary, squad: int, model_id: int, target_squad: int, melee: bool, profile: Dictionary) -> void:
	ensure_state(state)
	if is_votann_squad(state, squad):
		var owner := int(state.get("squads", {}).get(squad, {}).get("owner", 1))
		if is_hearthband(state, owner) and _is_methodical_annihilation_target(state, squad, model_id, target_squad):
			if _squad_has_slug(state, squad, "kahl") or _squad_has_slug(state, squad, "einhyr-hearthguard") or _squad_has_slug(state, squad, "uthar-the-destined"):
				profile.ap = int(profile.get("ap", 0)) - 1
	if bool(state.get("squads", {}).get(squad, {}).get("attached", false)) and _squad_has_slug(state, squad, "kahl"):
		profile.keywords["lethal-hits"] = true
	if melee and _squad_has_slug(state, squad, "berehk-stornbrow"):
		profile.keywords["sustained-hits"] = maxi(int(profile.keywords.get("sustained-hits", 0)), 1)
	if not melee:
		var rt: Variant = state.votann.active_effects.resource_transmutation.get(model_id, {})
		if rt is Dictionary and not rt.is_empty() and str(rt.get("phase_key", "")) == _phase_key(state):
			profile.keywords["sustained-hits"] = maxi(int(profile.keywords.get("sustained-hits", 0)), 1)
		var ia: Variant = state.votann.active_effects.iron_ambassador.get(model_id, {})
		if ia is Dictionary and not ia.is_empty() and str(ia.get("phase_key", "")) == _phase_key(state):
			var bonus_d := int(ia.get("damage_bonus", 0))
			if bonus_d > 0 and profile.damage is int:
				profile.damage = int(profile.damage) + bonus_d
			elif bonus_d > 0:
				profile.damage = "%s+%d" % [str(profile.damage), bonus_d]
		var anc: Variant = state.votann.active_effects.ancestral_sentence.get(squad, {})
		if anc is Dictionary and not anc.is_empty() and str(anc.get("phase_key", "")) == _phase_key(state):
			profile.keywords["sustained-hits"] = maxi(int(profile.keywords.get("sustained-hits", 0)), int(anc.get("sustained_hits", 1)))
	else:
		var hon: Variant = state.votann.active_effects.honour_of_the_hold.get(squad, {})
		if hon is Dictionary and not hon.is_empty() and str(hon.get("phase_key", "")) == _phase_key(state) and int(hon.get("target_squad", -1)) == target_squad:
			profile.ap = int(profile.get("ap", 0)) - int(hon.get("ap_bonus", 1))
	var vh: Variant = state.votann.active_effects.void_hardened.get(target_squad, {})
	if vh is Dictionary and not vh.is_empty() and str(vh.get("phase_key", "")) == _phase_key(state):
		profile.ap = mini(0, int(profile.get("ap", 0)) + int(vh.get("ap_worsen", 1)))
