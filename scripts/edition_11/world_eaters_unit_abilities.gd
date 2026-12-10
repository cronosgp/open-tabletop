extends RefCounted
## World Eaters datasheet unit abilities (Wahapedia 11e snapshot 20261031T053336Z).
##
## Bounded Track A layer: every standard World Eaters datasheet ability is either
## wired to a combat/phase hook consumed by faction_registry.gd or exposed as an
## explicit stateful helper for the interactive flow that owns its timing. The
## helpers do not claim army-legality or full mission certification; they only
## enforce the named datasheet effect against a living, attached or on-board
## source.
const Geometry = preload("res://scripts/edition_11/contact_movement.gd")

const ID := "world-eaters-11e-datasheet-abilities-v1"
const DEFINITION_PREFIX := "40kdc:11e:world-eaters:"

const DAEMON_KEYWORDS: Array[String] = ["MONSTER", "VEHICLE"]

# ---------------------------------------------------------------------------
# Shared lookups
# ---------------------------------------------------------------------------

static func enabled(state: Dictionary) -> bool:
	return bool(state.get("world_eaters", {}).get("enabled", false))

static func ensure_state(state: Dictionary) -> void:
	if not state.has("world_eaters"):
		state["world_eaters"] = {"enabled": true, "detachments": {1: "berzerker-warband", 2: "berzerker-warband"}}
	var bucket: Dictionary = state.world_eaters
	for key: String in ["active_blessings", "active_stratagems", "wrath_of_khorne_modes"]:
		if not bucket.has(key):
			bucket[key] = {}
	for key: String in ["suppressed", "objective_ravaged", "wrathful_presence", "bloodshed_points", "used_once", "possessed_lord", "berzerker_frenzy", "frenzy"]:
		if not bucket.has(key):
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

static func _owner(state: Dictionary, squad: int) -> int:
	return int(state.get("squads", {}).get(squad, {}).get("owner", -1))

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

static func _is_closest_target(state: Dictionary, model_id: int, target_squad: int) -> bool:
	if not state.get("units", {}).has(model_id):
		return false
	var model: Dictionary = state.units[model_id]
	var best := INF
	for squad_key: Variant in state.get("squads", {}):
		var squad := int(squad_key)
		if int(state.squads[squad].get("owner", -1)) == int(model.get("owner", -2)):
			continue
		if _units(state, squad, true).is_empty():
			continue
		var distance := Geometry.distance_to_target(state, model, squad)
		if distance < best:
			best = distance
	if best == INF:
		return false
	var target_distance := Geometry.distance_to_target(state, model, target_squad)
	return target_distance <= best + 0.001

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

static func _model_has_two_melee_weapons(unit: Dictionary) -> bool:
	return unit.get("melee_weapons", []) is Array and (unit.get("melee_weapons", []) as Array).size() >= 2

static func _possessed_lord_active(state: Dictionary, squad: int) -> bool:
	var active: Variant = state.world_eaters.get("possessed_lord", {}).get(squad, {})
	return active is Dictionary and int(active.get("turn", -1)) == int(state.get("turn", -2))

static func _frenzy_active(state: Dictionary, squad: int) -> bool:
	var active: Variant = state.world_eaters.get("frenzy", {}).get(squad, {})
	return active is Dictionary and int(active.get("turn", -1)) == int(state.get("turn", -2))

# ---------------------------------------------------------------------------
# Combat hooks (consumed by faction_registry.gd)
# ---------------------------------------------------------------------------

static func hit_bonus(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool) -> int:
	if not enabled(state):
		return 0
	var modifier := 0
	# Beacons of Rage (Eightbound aura): +1 Hit against non-MONSTER/VEHICLE targets.
	if melee and _within_aura(state, squad, "eightbound", 6.0):
		if not _squad_has_keyword(state, target_squad, "MONSTER") and not _squad_has_keyword(state, target_squad, "VEHICLE"):
			modifier += 1
	# Savage Exaltation (World Eaters Maulerfiend): +1 Hit against a unit below Starting Strength.
	if state.get("units", {}).has(model) and _slug(state.units[model]) == "world-eaters-maulerfiend":
		if _below_starting_strength(state, target_squad):
			modifier += 1
	# Airborne Predator (Heldrake): +1 Hit against FLY.
	if state.get("units", {}).has(model) and _slug(state.units[model]) == "world-eaters-heldrake":
		if _squad_has_keyword(state, target_squad, "FLY"):
			modifier += 1
	# Daemon Lord of Khorne (Bloodthirster aura): +1 Hit for friendly Blood Legions in melee range.
	if melee and _within_aura(state, squad, "world-eaters-bloodthirster", 6.0):
		modifier += 1
	# Punishing Suppression (Predator Destructor): suppressed targets suffer -1 Hit.
	if _suppression_active(state, target_squad):
		modifier -= 1
	return modifier

static func defender_hit_modifier(state: Dictionary, target_squad: int, _melee: bool) -> int:
	if not enabled(state):
		return 0
	return -1 if _suppression_active(state, target_squad) else 0

static func hit_reroll(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool, _weapon_keywords: Dictionary = {}) -> String:
	if not enabled(state) or not state.get("units", {}).has(model):
		return "none"
	var unit: Dictionary = state.units[model]
	var slug := _slug(unit)
	# Driven by Ultimate Rage (Angron aura) and Legendary Killer (Khârn leading).
	if melee and _within_aura(state, squad, "angron", 6.0):
		return "ones"
	if melee and _leading(state, squad, "kh-rn-the-betrayer"):
		return "ones"
	# Bloody Fury (Chaos Terminators): ranged attacks against the closest eligible target re-roll Hit rolls.
	if not melee and slug == "world-eaters-chaos-terminators" and _is_closest_target(state, model, target_squad):
		return "failed"
	# Furious Onslaught (Forgefiend): ranged attacks against the closest eligible target within 18" re-roll Hit rolls.
	if not melee and slug == "forgefiend" and _is_closest_target(state, model, target_squad):
		if Geometry.distance_to_target(state, unit, target_squad) <= 18.001:
			return "failed"
	# A Worthy Skull (Master of Executions): melee attacks against CHARACTER re-roll Hit and Wound rolls.
	if melee and slug == "master-of-executions" and _squad_has_keyword(state, target_squad, "CHARACTER"):
		return "failed"
	return "none"

static func wound_reroll(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool) -> String:
	if not enabled(state) or not state.get("units", {}).has(model):
		return "none"
	var unit: Dictionary = state.units[model]
	var slug := _slug(unit)
	if melee and _within_aura(state, squad, "angron", 6.0):
		return "ones"
	if melee and _leading(state, squad, "kh-rn-the-betrayer"):
		return "ones"
	if melee and slug == "master-of-executions" and _squad_has_keyword(state, target_squad, "CHARACTER"):
		return "failed"
	# Blood-hungry Annihilator (Predator Annihilator): closest MONSTER/VEHICLE within 18".
	if not melee and slug == "chaos-predator-annihilator":
		if (_squad_has_keyword(state, target_squad, "MONSTER") or _squad_has_keyword(state, target_squad, "VEHICLE")) and _is_closest_target(state, model, target_squad):
			if Geometry.distance_to_target(state, unit, target_squad) <= 18.001:
				return "failed"
	return "none"

static func attacker_wound_modifier(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool) -> int:
	if not enabled(state):
		return 0
	var modifier := 0
	if melee and _within_aura(state, squad, "eightbound", 6.0):
		if not _squad_has_keyword(state, target_squad, "MONSTER") and not _squad_has_keyword(state, target_squad, "VEHICLE") and _below_half_strength(state, target_squad):
			modifier += 1
	if state.get("units", {}).has(model) and _slug(state.units[model]) == "world-eaters-maulerfiend" and _below_half_strength(state, target_squad):
		modifier += 1
	return mini(1, modifier)

static func free_damage_reroll(state: Dictionary, model: int, target_squad: int, melee: bool) -> bool:
	if not enabled(state) or melee or not state.get("units", {}).has(model):
		return false
	var unit: Dictionary = state.units[model]
	if _slug(unit) != "chaos-predator-annihilator":
		return false
	if not (_squad_has_keyword(state, target_squad, "MONSTER") or _squad_has_keyword(state, target_squad, "VEHICLE")):
		return false
	return _is_closest_target(state, model, target_squad) and Geometry.distance_to_target(state, unit, target_squad) <= 18.001

static func melee_attack_bonus(state: Dictionary, model: int, _weapon: Variant) -> int:
	if not enabled(state) or not state.get("units", {}).has(model):
		return 0
	var unit: Dictionary = state.units[model]
	var squad := int(unit.get("squad", -1))
	var bonus := 0
	# Devoted to Destruction (Helbrute): +2 Attacks with both melee weapons.
	if _slug(unit) == "helbrute" and _model_has_two_melee_weapons(unit):
		bonus += 2
	# Possessed Lord (Slaughterbound): +3 Attacks while active.
	if _slug(unit) == "slaughterbound" and _possessed_lord_active(state, squad):
		bonus += 3
	return bonus

static func apply_weapon_bonuses(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool, profile: Dictionary) -> void:
	if not enabled(state):
		return
	if not profile.has("keywords"):
		profile["keywords"] = {}
	var keywords: Dictionary = profile.get("keywords", {})
	# Murderous Charge (Khorne Berzerkers): +1 Strength after a charge move.
	if melee and _charged(state, squad) and _squad_has_slug(state, squad, "khorne-berzerkers"):
		profile["strength"] = int(profile.get("strength", 0)) + 1
	# Rend and Tear (Exalted Eightbound): +1 Damage against MONSTER/VEHICLE.
	if melee and _squad_has_slug(state, squad, "exalted-eightbound"):
		if _squad_has_keyword(state, target_squad, "MONSTER") or _squad_has_keyword(state, target_squad, "VEHICLE"):
			if profile.get("damage") is int:
				profile["damage"] = int(profile.get("damage", 1)) + 1
	# Devoted to Destruction (Helbrute): +2 Attacks with two melee weapons.
	if melee and state.get("units", {}).has(model):
		var unit: Dictionary = state.units[model]
		if _slug(unit) == "helbrute" and _model_has_two_melee_weapons(unit):
			if profile.get("attacks") is int:
				profile["attacks"] = int(profile.get("attacks", 1)) + 2
	# Devastating Assault (Daemon Prince of Khorne): melee gains Devastating Wounds after charging.
	if melee and _charged(state, squad) and _squad_has_slug(state, squad, "daemon-prince-of-khorne"):
		keywords["devastating-wounds"] = true
	# Possessed Lord (Slaughterbound): +3 Attacks and Devastating Wounds while active.
	if melee and _possessed_lord_active(state, squad) and state.get("units", {}).has(model) and _slug(state.units[model]) == "slaughterbound":
		if profile.get("attacks") is int:
			profile["attacks"] = int(profile.get("attacks", 1)) + 3
		keywords["devastating-wounds"] = true
	# Rage Embodied (Skarbrand aura): +1 Attacks to friendly Blood Legions in melee.
	if melee and _within_aura(state, squad, "world-eaters-skarbrand", 6.0):
		if profile.get("attacks") is int:
			profile["attacks"] = int(profile.get("attacks", 1)) + 1
	profile["keywords"] = keywords

# ---------------------------------------------------------------------------
# Movement, charge and phase hooks
# ---------------------------------------------------------------------------

static func charge_modifier(state: Dictionary, squad: int) -> int:
	if not enabled(state):
		return 0
	var bonus := 0
	# Instrument of Chaos (Bloodletters/Bloodcrushers wargear).
	for unit: Dictionary in _units(state, squad, true):
		if bool(unit.get("we_instrument_of_chaos", false)) or bool(unit.get("we_daemonic_instrument", false)):
			bonus += 1
			break
	# The Scent of Blood (World Eaters Maulerfiend).
	if _squad_has_slug(state, squad, "world-eaters-maulerfiend"):
		var owner := _owner(state, squad)
		for squad_key: Variant in state.get("squads", {}):
			var other := int(squad_key)
			if int(state.squads[other].get("owner", -1)) == owner or _units(state, other, true).is_empty():
				continue
			if not _within_range(state, squad, other, 9.0):
				continue
			if _below_half_strength(state, other):
				bonus += 2
				break
			if _below_starting_strength(state, other):
				bonus += 1
	return bonus

static func can_reroll_advance(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Forwards, for Blood! (Master of Executions leading).
	return _leading(state, squad, "master-of-executions")

static func can_reroll_charge(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Bloody Fury (Chaos Terminators). The caller must still end engaged with the closest target.
	return _squad_has_slug(state, squad, "world-eaters-chaos-terminators")

static func charge_after_advance(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# To Slake its Rage (World Eaters Chaos Spawn) and Murderlust (Skarbrand).
	return _squad_has_slug(state, squad, "world-eaters-chaos-spawn") or _squad_has_slug(state, squad, "world-eaters-skarbrand")

static func move_bonus(state: Dictionary, squad: int) -> float:
	if not enabled(state):
		return 0.0
	# Aggressive Advance (Lord on Juggernaut leading): models are Move 10".
	if not _leading(state, squad, "lord-on-juggernaut"):
		return 0.0
	var current := 0.0
	for unit: Dictionary in _units(state, squad, true):
		current = maxf(current, float(unit.get("movement", 0)))
	return maxf(0.0, 10.0 - current)

static func move_penalty(_state: Dictionary, _squad: int) -> float:
	return 0.0

static func leadership_override(state: Dictionary, squad: int, base_ld: int) -> int:
	if not enabled(state):
		return base_ld
	# Daemonic Icon: bearer's unit has Leadership 6+.
	for unit: Dictionary in _units(state, squad, true):
		if bool(unit.get("we_daemonic_icon", false)):
			return mini(base_ld, 6)
	return base_ld

static func invulnerable_save_override(_state: Dictionary, _unit: Dictionary, _melee: bool) -> int:
	return 0

static func feels_no_pain_for_unit(state: Dictionary, unit: Dictionary) -> Array:
	var result: Array = []
	if not enabled(state):
		return result
	# Collar of Khorne: Feel No Pain 3+ against Psychic Attacks.
	if bool(unit.get("we_collar_of_khorne", false)) or _slug(unit) == "world-eaters-flesh-hounds":
		result.append({"target": 3, "against": "psychic"})
	return result

static func stratagem_cp_discount(state: Dictionary, player: int, squad: int, _stratagem_id: String = "") -> int:
	if not enabled(state):
		return 0
	# Direct the Slaughter (Daemon Prince of Khorne): once per battle round, -1 CP.
	if int(state.world_eaters.get("used_once", {}).get("direct-the-slaughter:%d:%d" % [player, int(state.get("battle_round", 1))], 0)) > 0:
		return 0
	for unit_key: Variant in state.get("units", {}):
		var source: Dictionary = state.units[unit_key]
		if int(source.get("owner", -2)) != player or int(source.get("wounds", 0)) <= 0:
			continue
		if _slug(source) != "daemon-prince-of-khorne":
			continue
		if _squad_has_keyword(state, squad, "WORLD EATERS") and _within_range(state, squad, int(source.get("squad", -1)), 12.0):
			return 1
		for member: Dictionary in _units(state, squad, true):
			if Geometry.edge(source, member) <= 12.001:
				return 1
	return 0

static func consume_stratagem_cp_discount(state: Dictionary, player: int, _squad: int, _stratagem_id: String = "") -> void:
	if not enabled(state):
		return
	state.world_eaters.used_once["direct-the-slaughter:%d:%d" % [player, int(state.get("battle_round", 1))]] = 1

# ---------------------------------------------------------------------------
# Datasheet helpers with interactive timing
# ---------------------------------------------------------------------------

static func _suppression_active(state: Dictionary, target_squad: int) -> bool:
	var record: Variant = state.world_eaters.get("suppressed", {}).get(target_squad, {})
	if not record is Dictionary:
		return false
	var mark_turn := int(record.get("turn", -1))
	return mark_turn >= 0 and int(state.get("turn", -2)) <= mark_turn + 1

static func apply_punishing_suppression(state: Dictionary, shooter_squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, shooter_squad, "chaos-predator-destructor"):
		return {"error": "Punishing Suppression requires a Chaos Predator Destructor."}
	if _squad_has_keyword(state, target_squad, "MONSTER") or _squad_has_keyword(state, target_squad, "VEHICLE"):
		return {"error": "Punishing Suppression cannot suppress MONSTER or VEHICLE units."}
	ensure_state(state)
	state.world_eaters.suppressed[target_squad] = {"turn": int(state.get("turn", 0)), "owner": _owner(state, shooter_squad)}
	return {"ok": true}

static func is_suppressed(state: Dictionary, target_squad: int) -> bool:
	return enabled(state) and _suppression_active(state, target_squad)

static func blood_surge_distance(roller: Callable) -> int:
	return clampi(int(roller.call()) if roller.is_valid() else 1, 1, 6) + 2

static func activate_blood_surge(state: Dictionary, squad: int, roller: Callable = Callable()) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "khorne-berzerkers"):
		return {"error": "Blood Surge requires Khorne Berzerkers."}
	var phase := str(state.get("phase", ""))
	if phase != "shooting":
		return {"error": "Blood Surge is used in your opponent's Shooting phase."}
	return {"ok": true, "distance": blood_surge_distance(roller)}

static func bloody_stampede_mortal_wounds(state: Dictionary, squad: int, roller: Callable) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "lord-invocatus"):
		return 0
	var roll := int(roller.call()) if roller.is_valid() else 1
	if roll <= 1:
		return 0
	if roll <= 3:
		return 1
	if roll <= 5:
		return 2
	return 4

static func brass_stampede_mortal_wounds(state: Dictionary, squad: int, d6_roller: Callable, d3_roller: Callable) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "world-eaters-bloodcrushers"):
		return 0
	var models := 0
	for unit: Dictionary in _units(state, squad, true):
		if _slug(unit) == "world-eaters-bloodcrushers":
			models += 1
	var mortals := 0
	for _i in range(models):
		if int(d6_roller.call()) >= 4:
			var d3 := int(d3_roller.call()) if d3_roller.is_valid() else 2
			mortals += clampi(d3, 1, 3)
	return mortals

static func relentless_carnage_mortal_wounds(state: Dictionary, squad: int, roller: Callable) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "world-eaters-bloodthirster"):
		return 0
	var mortals := 0
	for _i in range(8):
		if int(roller.call()) >= 4:
			mortals += 1
	return mortals

static func swooping_predator_mortal_wounds(_state: Dictionary, _squad: int, _moved_over_target: int, roller: Callable) -> int:
	var mortals := 0
	for _i in range(6):
		if int(roller.call()) >= 4:
			mortals += 1
	return mortals

static func add_bloodshed_points(state: Dictionary, owner: int, amount: int = 1) -> int:
	ensure_state(state)
	var points := int(state.world_eaters.bloodshed_points.get(owner, 0)) + maxi(0, amount)
	state.world_eaters.bloodshed_points[owner] = points
	return points

static func bloodshed_points(state: Dictionary, owner: int) -> int:
	return int(state.get("world_eaters", {}).get("bloodshed_points", {}).get(owner, 0))

static func blessing_extra_dice(state: Dictionary, owner: int) -> int:
	if not enabled(state):
		return 0
	var extra := bloodshed_points(state, owner)
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("owner", -2)) == owner and int(unit.get("wounds", 0)) > 0 and _slug(unit) == "khorne-lord-of-skulls":
			extra += 1
	return extra

static func consume_bloodshed_points(state: Dictionary, owner: int) -> int:
	var points := bloodshed_points(state, owner)
	state.world_eaters.bloodshed_points[owner] = 0
	return points

static func the_blood_gods_favour_reroll_dice(state: Dictionary) -> int:
	if not enabled(state):
		return 0
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("wounds", 0)) > 0 and _slug(unit) == "angron":
			return 6
	return 0

static func reborn_in_blood(state: Dictionary, owner: int, dice: Array) -> Dictionary:
	if not enabled(state):
		return {"error": "World Eaters rules are not enabled."}
	ensure_state(state)
	if int(state.world_eaters.used_once.get("reborn-in-blood", 0)) > 0:
		return {"error": "Reborn in Blood has already been used."}
	if not _has_triple_six(dice):
		return {"error": "Reborn in Blood requires a triple 6."}
	var angron: Dictionary = {}
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("owner", -2)) == owner and _slug(unit) == "angron":
			angron = unit
			break
	if angron.is_empty():
		return {"error": "Angron is not in this army."}
	if int(angron.get("wounds", 0)) > 0:
		return {"error": "Angron is not destroyed."}
	state.world_eaters.used_once["reborn-in-blood"] = 1
	return {"ok": true, "wounds": 8, "deep_strike": true}

static func _has_triple_six(dice: Array) -> bool:
	var sixes := 0
	for die: Variant in dice:
		if int(die) == 6:
			sixes += 1
	return sixes >= 3

static func set_wrathful_presence(state: Dictionary, squad: int, mode: String) -> Dictionary:
	if not enabled(state):
		return {"error": "World Eaters rules are not enabled."}
	ensure_state(state)
	if mode not in ["overwhelming-wrath", "driven-by-ultimate-rage"]:
		return {"error": "Unknown Wrathful Presence: %s" % mode}
	state.world_eaters.wrathful_presence[squad] = {"mode": mode, "battle_round": int(state.get("battle_round", 1))}
	return {"ok": true, "mode": mode}

static func wrathful_presence(state: Dictionary, squad: int) -> String:
	return str(state.get("world_eaters", {}).get("wrathful_presence", {}).get(squad, {}).get("mode", ""))

static func the_betrayer_resolve(state: Dictionary, squad: int, leadership_roll: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "kh-rn-the-betrayer"):
		return {"error": "The Betrayer requires Khârn the Betrayer."}
	if not _leading(state, squad, "kh-rn-the-betrayer"):
		return {"error": "Khârn must be leading a bodyguard unit."}
	if leadership_roll >= 8:
		return {"ok": true, "destroyed": false}
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("squad", -1)) == squad and int(unit.get("wounds", 0)) > 0 and str(unit.get("attachment_role", "")) == "bodyguard":
			unit.wounds = 0
			return {"ok": true, "destroyed": true}
	return {"ok": true, "destroyed": false}

static func berzerker_frenzy_available(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "kh-rn-the-betrayer") and not bool(state.world_eaters.berzerker_frenzy.get(squad, false))

static func berzerker_frenzy_return(state: Dictionary, squad: int, roller: Callable) -> Dictionary:
	if not berzerker_frenzy_available(state, squad):
		return {"error": "Berzerker Frenzy is not available."}
	ensure_state(state)
	var roll := int(roller.call()) if roller.is_valid() else 1
	state.world_eaters.berzerker_frenzy[squad] = true
	if roll < 2:
		return {"ok": true, "returned": false}
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("squad", -1)) == squad and _slug(unit) == "kh-rn-the-betrayer":
			unit.wounds = mini(3, int(unit.get("max_wounds", 3)))
			return {"ok": true, "returned": true}
	return {"ok": true, "returned": false}

static func rage_eternal_return_bodyguard(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _leading(state, squad, "slaughterbound"):
		return {"error": "Rage Eternal requires a Slaughterbound leading a unit."}
	ensure_state(state)
	var key := "rage-eternal:%d" % squad
	if int(state.world_eaters.used_once.get(key, 0)) > 0:
		return {"error": "Rage Eternal has already returned a bodyguard model."}
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("squad", -1)) != squad or int(unit.get("wounds", 0)) > 0:
			continue
		if str(unit.get("attachment_role", "")) != "bodyguard":
			continue
		unit.wounds = maxi(1, int(unit.get("max_wounds", 1)))
		state.world_eaters.used_once[key] = 1
		return {"ok": true, "returned": true}
	return {"error": "No destroyed bodyguard model to return."}

static func activate_possessed_lord(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "slaughterbound"):
		return {"error": "Possessed Lord requires a Slaughterbound."}
	if str(state.get("phase", "")) != "fight":
		return {"error": "Possessed Lord is used at the start of the Fight phase."}
	ensure_state(state)
	var key := "possessed-lord:%d" % squad
	if int(state.world_eaters.used_once.get(key, 0)) > 0:
		return {"error": "Possessed Lord has already been used this battle."}
	state.world_eaters.used_once[key] = 1
	state.world_eaters.possessed_lord[squad] = {"turn": int(state.get("turn", 0))}
	return {"ok": true}

static func activate_frenzy(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "helbrute"):
		return {"error": "Frenzy requires a Helbrute."}
	if str(state.get("phase", "")) != "fight":
		return {"error": "Frenzy is used in the Fight phase."}
	ensure_state(state)
	var key := "frenzy:%d:%d" % [squad, int(state.get("turn", 0))]
	if int(state.world_eaters.used_once.get(key, 0)) > 0:
		return {"error": "Frenzy has already been used this turn."}
	state.world_eaters.used_once[key] = 1
	state.world_eaters.frenzy[squad] = {"turn": int(state.get("turn", 0))}
	return {"ok": true}

static func frenzy_active(state: Dictionary, squad: int) -> bool:
	return _frenzy_active(state, squad)

static func loping_speed_distance(roller: Callable) -> int:
	return clampi(int(roller.call()) if roller.is_valid() else 1, 1, 6)

static func lord_of_murder_active(state: Dictionary, model_id: int) -> bool:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return false
	var dp: Dictionary = state.units[model_id]
	if _slug(dp) != "daemon-prince-of-khorne" or int(dp.get("wounds", 0)) <= 0:
		return false
	var owner := int(dp.get("owner", -1))
	for unit_key: Variant in state.get("units", {}):
		var other: Dictionary = state.units[unit_key]
		if int(unit_key) == model_id or int(other.get("owner", -2)) != owner or int(other.get("wounds", 0)) <= 0:
			continue
		if _has_keyword(other, "INFANTRY") and _has_keyword(other, "WORLD EATERS"):
			if Geometry.edge(dp, other) <= 3.001:
				return true
	return false

static func devastating_assault_active(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _charged(state, squad) and _squad_has_slug(state, squad, "daemon-prince-of-khorne")

static func overwhelming_wrath_applies(state: Dictionary, squad: int, enemy_squad: int) -> bool:
	if not enabled(state) or wrathful_presence(state, squad) != "overwhelming-wrath":
		return false
	return _within_range(state, squad, enemy_squad, 6.0)

static func fire_riders_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _leading(state, squad, "lord-invocatus")

static func assault_ramp_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "world-eaters-chaos-land-raider")

static func super_heavy_war_engine_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "khorne-lord-of-skulls")

static func scuttling_walker_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "world-eaters-defiler")

static func bloodied_terror_test_modifier(state: Dictionary, enemy_squad: int) -> int:
	if not enabled(state):
		return 0
	return -1 if _below_half_strength(state, enemy_squad) else 0

static func a_worthy_skull_cp(state: Dictionary, killer_squad: int, target_squad: int) -> int:
	if not enabled(state) or not _squad_has_slug(state, killer_squad, "master-of-executions"):
		return 0
	return 1 if _squad_has_keyword(state, target_squad, "CHARACTER") else 0

static func forwards_for_blood_blood_surge_reroll(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _leading(state, squad, "master-of-executions")

static func crush_eligibility_inches(state: Dictionary, squad: int) -> float:
	if not enabled(state) or not _leading(state, squad, "lord-on-juggernaut"):
		return 0.0
	return 3.0

static func meet_any_challenge_applies(state: Dictionary, rhino_squad: int, enemy_squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, rhino_squad, "world-eaters-chaos-rhino"):
		return false
	return _within_range(state, rhino_squad, enemy_squad, 8.0)

static func hunters_from_the_warp_available(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "world-eaters-flesh-hounds"):
		return false
	for unit: Dictionary in _units(state, squad, true):
		for enemy_key: Variant in state.get("squads", {}):
			var enemy := int(enemy_key)
			if int(state.squads[enemy].get("owner", -1)) == int(unit.get("owner", -2)):
				continue
			for other: Dictionary in _units(state, enemy, true):
				if Geometry.within_engagement(unit, other):
					return false
	return true

static func unleash_wrath_available(state: Dictionary, squad: int, enemy_squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "world-eaters-defiler"):
		return false
	return _within_range(state, squad, enemy_squad, 12.0)

static func bane_of_cowards_penalty(state: Dictionary, squad: int, enemy_squad: int) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "world-eaters-bloodletters"):
		return 0
	if bool(state.get("squads", {}).get(enemy_squad, {}).get("battle_shocked", false)):
		return -1
	return 0

static func lord_of_the_eightbound_applies(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	for unit: Dictionary in _units(state, squad, true):
		if _slug(unit) == "slaughterbound" and str(unit.get("attachment_role", "")) in ["leader", "support"]:
			return true
	return false

static func mark_objective_ravaged(state: Dictionary, squad: int, objective_id: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "jakhals"):
		return {"error": "Objective Ravaged requires Jakhals."}
	if str(state.get("phase", "")) != "command":
		return {"error": "Objective Ravaged is used at the end of your Command phase."}
	ensure_state(state)
	state.world_eaters.objective_ravaged[objective_id] = {"owner": _owner(state, squad), "squad": squad}
	return {"ok": true}

static func objective_is_ravaged(state: Dictionary, objective_id: int, owner: int) -> bool:
	var record: Variant = state.get("world_eaters", {}).get("objective_ravaged", {}).get(objective_id, {})
	return record is Dictionary and int(record.get("owner", -1)) == owner

# ---------------------------------------------------------------------------
# Round / turn lifecycle
# ---------------------------------------------------------------------------

static func start_battle_round(state: Dictionary) -> void:
	if not enabled(state):
		return
	ensure_state(state)
	state.world_eaters.suppressed = {}
	state.world_eaters.possessed_lord = {}
	state.world_eaters.frenzy = {}

static func end_turn(state: Dictionary) -> void:
	if not enabled(state):
		return
	ensure_state(state)
	state.world_eaters.possessed_lord = {}
	state.world_eaters.frenzy = {}
