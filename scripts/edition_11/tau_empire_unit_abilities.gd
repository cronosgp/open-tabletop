extends RefCounted
## T'au Empire datasheet unit abilities (Wahapedia 11e snapshot 20261031T053336Z).
##
## Bounded datasheet layer for the 39 self-faction T'au Empire datasheets. Core
## abilities (Leader, Deep Strike, Scouts, Infiltrators, Stealth, Lone Operative,
## Deadly Demise, One Shot) stay with the core catalogue and the attack engine;
## this module owns the non-core Datasheet, Wargear and Special entries.
##
## Combat and movement effects are exposed through the FactionRegistry hooks.
## Timing-bound effects (phase rolls, marks, once-per-battle tokens, redeploys and
## damage replacement) are explicit helpers owned by the flow that knows the
## timing. No helper claims army legality, full mission certification or that an
## optional wargear option is present: optional wargear is read from the unit
## dictionary so the saved-equipment layer decides it.
##
## Optional wargear detection order: `tau_wargear` / `wargear` lists, the saved
## equipment fields (`tau_loadout`, `tau_primary`, `tau_secondary`, `tau_drone`),
## then the boolean flag `tau_<normalised-id>` (for example
## `tau_battlesuit_support_system` or `tau_pechra`).
const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const Objectives = preload("res://scripts/edition_11/objectives.gd")
const RandomStat = preload("res://scripts/edition_11/random_characteristic.gd")
const ID := "tau-empire-11e-datasheet-abilities-v1"
const DEFINITION_PREFIX := "40kdc:11e:tau-empire:"
const JAMMER_ARRAY_INCHES := 12.0
# State
static func enabled(state: Dictionary) -> bool:
	return bool(state.get("tau_empire", {}).get("enabled", false))
static func ensure_state(state: Dictionary) -> void:
	if not state.has("tau_empire"):
		state["tau_empire"] = {"enabled": true, "detachments": {1: "kauyon", 2: "kauyon"}}
	var bucket: Dictionary = state.tau_empire
	for key: String in ["observers", "spotted", "suppressed"]:
		if not bucket.has(key):
			bucket[key] = {}
	for key: String in ["used_once", "nova_charge", "oversight_drone", "ds8_turret", "loping_pounce", "neocapacitor", "bounty_hunters", "advanced_scouting", "kroot_packmates", "stealth_drones", "fire_and_fade", "retro_thrusters", "fieldcraft", "rites_of_feasting"]:
		if not bucket.has(key):
			bucket[key] = {}
# Shared lookups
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
static func _at_starting_strength(state: Dictionary, squad: int) -> bool:
	var living := _units(state, squad, true)
	if living.is_empty():
		return false
	if living.size() != _starting_strength(state, squad):
		return false
	if living.size() == 1:
		return int(living[0].get("wounds", 0)) >= int(living[0].get("max_wounds", 0))
	return true
static func _engaged_with_enemy(state: Dictionary, squad: int) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		for other: Dictionary in state.get("units", {}).values():
			if int(other.get("owner", -2)) == int(unit.get("owner", -3)) or int(other.get("wounds", 0)) <= 0:
				continue
			if Geometry.within_engagement(unit, other):
				return true
	return false
static func _within_range(state: Dictionary, squad: int, target_squad: int, maximum: float) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		for target: Dictionary in _units(state, target_squad, true):
			if Geometry.edge(unit, target) <= maximum + 0.001:
				return true
	return false
static func _within_aura(state: Dictionary, squad: int, source_slug: String, maximum: float) -> bool:
	var owner := _owner(state, squad)
	if owner < 0:
		return false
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
static func _model_within(state: Dictionary, model_id: int, target_squad: int, maximum: float) -> bool:
	if not state.get("units", {}).has(model_id):
		return false
	return Geometry.distance_to_target(state, state.units[model_id], target_squad) <= maximum + 0.001
static func _target_has_any(state: Dictionary, target_squad: int, keywords: Array[String]) -> bool:
	for keyword: String in keywords:
		if _squad_has_keyword(state, target_squad, keyword):
			return true
	return false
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
	return Geometry.distance_to_target(state, model, target_squad) <= best + 0.001
static func _bucket(state: Dictionary, key: String) -> Dictionary:
	var value: Variant = state.get("tau_empire", {}).get(key, {})
	return value if value is Dictionary else {}
static func _phase_key(state: Dictionary) -> String:
	return "%d:%s" % [int(state.get("turn", 0)), str(state.get("phase", ""))]
static func _round(state: Dictionary) -> int:
	return int(state.get("battle_round", state.get("round", 1)))
# Wargear detection
static func _wargear_key(value: String) -> String:
	var text := value.replace("’", "'").replace("'", "").strip_edges().to_lower()
	text = text.replace("_", "-").replace(" ", "-")
	while text.contains("--"):
		text = text.replace("--", "-")
	return text
static func has_wargear(unit: Dictionary, wargear_id: String) -> bool:
	var wanted := _wargear_key(wargear_id)
	for field: String in ["tau_wargear", "wargear"]:
		var list: Variant = unit.get(field, [])
		if list is Array:
			for item: Variant in list:
				if _wargear_key(str(item)) == wanted:
					return true
	for field: String in ["tau_loadout", "tau_primary", "tau_secondary", "tau_drone"]:
		if _wargear_key(str(unit.get(field, ""))) == wanted:
			return true
	return bool(unit.get("tau_" + wanted.replace("-", "_"), false))
static func _squad_has_wargear(state: Dictionary, squad: int, wargear_id: String) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		if has_wargear(unit, wargear_id):
			return true
	return false
# Combat hooks (consumed by faction_registry.gd)
static func hit_bonus(state: Dictionary, squad: int, _model: int, target_squad: int, melee: bool) -> int:
	if not enabled(state):
		return 0
	var modifier := 0
	# Suppression Volley: a suppressed unit subtracts 1 from its own Hit rolls.
	if _suppressed(state, squad):
		modifier -= 1
	if melee:
		return modifier
	# Armour Hunter (Hammerhead Gunship): +1 Hit against MONSTER/VEHICLE.
	if _squad_has_slug(state, squad, "hammerhead-gunship"):
		if _target_has_any(state, target_squad, ["MONSTER", "VEHICLE"] as Array[String]):
			modifier += 1
	# Ground Strike Fighter (Razorshark): +1 Hit against units that cannot FLY.
	if _squad_has_slug(state, squad, "razorshark-strike-fighter"):
		if not _squad_has_keyword(state, target_squad, "FLY"):
			modifier += 1
	# Target Uploaded (Pathfinder Team): +1 BS against the unit it Spotted.
	if _squad_has_slug(state, squad, "pathfinder-team") and _own_spotted(state, squad, target_squad):
		modifier += 1
	return modifier
static func defender_hit_modifier(state: Dictionary, target_squad: int, melee: bool) -> int:
	if not enabled(state) or melee:
		return 0
	# Fortification: attacks against a unit engaged only with Fortifications suffer -1 Hit.
	return -1 if _only_engaged_with_fortifications(state, target_squad) else 0
static func hit_reroll(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool, _weapon_keywords: Dictionary = {}) -> String:
	if not enabled(state) or melee or not state.get("units", {}).has(model):
		return "none"
	var unit: Dictionary = state.units[model]
	var slug := _slug(unit)
	# Forward Observers (Stealth Battlesuits): Guided units re-roll Hit rolls of 1.
	if _forward_observers_observe(state, squad, target_squad):
		return "ones"
	# Hero of the Empire (Commander Shadowsun aura): re-roll ranged Hit rolls of 1.
	if _squad_has_keyword(state, squad, "T'AU EMPIRE") and _within_aura(state, squad, "commander-shadowsun", 6.0):
		return "ones"
	# Advanced Scouting (Kroot Lone-Spear): other Kroot models re-roll Hit rolls.
	if _advanced_scouting_marked(state, squad, target_squad):
		return "failed"
	# Precise Targeting (Firesight Team): re-roll the Hit roll against a Spotted unit.
	if slug == "firesight-team" and _target_is_spotted(state, squad, target_squad):
		return "failed"
	# Velocity Tracker (Sky Ray Gunship): re-roll the Hit roll against FLY.
	if slug == "sky-ray-gunship" and _squad_has_keyword(state, target_squad, "FLY"):
		return "failed"
	# Titan-killer (Stormsurge): re-roll the Hit roll against TITANIC/TOWERING.
	if slug == "stormsurge" and _target_has_any(state, target_squad, ["TITANIC", "TOWERING"] as Array[String]):
		return "failed"
	# Fireknife: re-roll Hit rolls of 1; all failed Hit rolls against a full-strength unit.
	if slug == "crisis-fireknife-battlesuits":
		return "failed" if _at_starting_strength(state, target_squad) else "ones"
	return "none"
static func wound_reroll(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool) -> String:
	if not enabled(state) or melee:
		return "none"
	var unit: Dictionary = state.units.get(model, {})
	var slug := _slug(unit)
	# Forward Observers (Stealth Battlesuits): Guided units re-roll Wound rolls of 1.
	if _forward_observers_observe(state, squad, target_squad):
		return "ones"
	# Breach and Clear (Breacher Team): re-roll the Wound roll against an objective holder.
	if slug == "breacher-team" and _target_in_objective_range(state, target_squad):
		return "failed"
	# Sunforge: re-roll the Wound roll against MONSTER/VEHICLE.
	if slug == "crisis-sunforge-battlesuits":
		if _target_has_any(state, target_squad, ["MONSTER", "VEHICLE"] as Array[String]):
			return "failed"
	return "none"
static func attacker_wound_modifier(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool) -> int:
	if not enabled(state):
		return 0
	var modifier := 0
	# Way of the Short Blade (Commander Farsight leading): +1 Wound within 9".
	if _leading(state, squad, "commander-farsight") and _model_within(state, model, target_squad, 9.0):
		modifier += 1
	# Structural Analyser (Darkstrider leading): +1 Wound for ranged attacks.
	if not melee and _leading(state, squad, "darkstrider"):
		modifier += 1
	return modifier
static func free_damage_reroll(state: Dictionary, model: int, target_squad: int, melee: bool) -> bool:
	if not enabled(state) or melee or not state.get("units", {}).has(model):
		return false
	# Sunforge: re-roll the Damage roll against MONSTER/VEHICLE.
	if _slug(state.units[model]) != "crisis-sunforge-battlesuits":
		return false
	return _target_has_any(state, target_squad, ["MONSTER", "VEHICLE"] as Array[String])
static func apply_weapon_bonuses(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool, profile: Dictionary) -> void:
	if not enabled(state):
		return
	if not profile.has("keywords") or not profile.get("keywords") is Dictionary:
		profile["keywords"] = {}
	var keywords: Dictionary = profile["keywords"]
	var unit: Dictionary = state.get("units", {}).get(model, {})
	var slug := _slug(unit)
	if melee:
		# Ritual Butchery (Kroot Flesh Shaper leading): melee weapons gain Sustained Hits 1.
		if _leading(state, squad, "kroot-flesh-shaper"):
			keywords["sustained-hits"] = maxi(int(keywords.get("sustained-hits", 0)), 1)
		profile["keywords"] = keywords
		return
	# Coldstar Commander: ranged weapons in the led unit gain [ASSAULT].
	if _leading(state, squad, "commander-in-coldstar-battlesuit"):
		keywords["assault"] = true
	# Volley Fire (Cadre Fireblade leading): +1 Attacks with ranged weapons.
	if _leading(state, squad, "cadre-fireblade"):
		profile["attacks"] = RandomStat.add_bonus(profile.get("attacks", 1), 1)
	# Starscythe: improve AP by 1 against non-MONSTER/VEHICLE targets.
	if slug == "crisis-starscythe-battlesuits":
		if not _target_has_any(state, target_squad, ["MONSTER", "VEHICLE"] as Array[String]):
			profile["ap"] = int(profile.get("ap", 0)) - 1
	# Exemplars of Mont'ka (The Twin Lance): Sustained Hits 1 and Ignores Cover vs closest.
	if slug == "the-twin-lance" and _is_closest_target(state, model, target_squad):
		keywords["sustained-hits"] = maxi(int(keywords.get("sustained-hits", 0)), 1)
		keywords["ignores-cover"] = true
	# Bounty Hunters (Kroot Farstalkers): chosen target gains Lethal Hits and Precision.
	if int(_bucket(state, "bounty_hunters").get(squad, -1)) == target_squad:
		keywords["lethal-hits"] = true
		keywords["precision"] = true
	# Nova Charge (Riptide Battlesuit): the chosen weapon gains Devastating Wounds.
	if slug == "riptide-battlesuit" and nova_charge_applies(state, squad, profile):
		keywords["devastating-wounds"] = true
	# Oversight Drone (Vespid Stingwings): ranged weapons gain Ignores Cover this phase.
	if _oversight_drone_active(state, squad):
		keywords["ignores-cover"] = true
	# Pulse Accelerator Drone: pulse carbines gain 6" of range.
	if _pulse_accelerator_applies(state, squad, profile):
		profile["range_inches"] = float(profile.get("range_inches", 0.0)) + 6.0
	profile["keywords"] = keywords
# Movement, charge and fall-back hooks
static func charge_modifier(state: Dictionary, squad: int) -> int:
	if not enabled(state):
		return 0
	var modifier := 0
	# Neocapacitor Shields (The Twin Lance): marked enemy subtracts 1 from Charge rolls.
	if _neocapacitor_marked(state, squad):
		modifier -= 1
	return modifier
static func can_reroll_advance(_state: Dictionary, _squad: int) -> bool:
	# No T'au datasheet ability grants an Advance re-roll.
	return false
static func can_reroll_charge(_state: Dictionary, _squad: int) -> bool:
	# No T'au datasheet ability grants a Charge re-roll.
	return false
static func charge_after_advance(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Loping Pounce (Kroot Hounds): activated at the start of the Command phase.
	return _loping_pounce_active(state, squad)
static func move_bonus(state: Dictionary, squad: int) -> float:
	if not enabled(state):
		return 0.0
	var current := 0.0
	for unit: Dictionary in _units(state, squad, true):
		current = maxf(current, float(unit.get("movement", 0.0)))
	var bonus := 0.0
	# Coldstar Commander: models in the led unit have Move 12".
	if _leading(state, squad, "commander-in-coldstar-battlesuit"):
		bonus = maxf(bonus, 12.0 - current)
	# Hover Drone (Ethereal): the bearer has Move 10" (single-model squad only).
	if _units(state, squad, true).size() == 1 and _hover_drone_applies(state, squad):
		bonus = maxf(bonus, 10.0 - current)
	return bonus
static func move_penalty(_state: Dictionary, _squad: int) -> float:
	return 0.0
static func shoot_after_fallback(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	var living := _units(state, squad, true)
	if living.is_empty():
		return false
	# Starscythe Battlesuit Support System: the whole unit is eligible.
	if _squad_has_slug(state, squad, "crisis-starscythe-battlesuits"):
		return true
	# Agile Combatant (Commander Shadowsun).
	if _squad_has_slug(state, squad, "commander-shadowsun"):
		return true
	# Fixed Battlesuit Support System on a single-model sheet.
	if living.size() == 1 and _battlesuit_support_system(living[0]):
		return true
	# Attached units: only the bearers may shoot, exposed through the helper.
	return false
static func ignores_bs_modifiers(state: Dictionary, squad: int, melee: bool) -> bool:
	if not enabled(state) or melee:
		return false
	# Weapon Support System / Support System: the bearer may ignore Hit modifiers.
	var living := _units(state, squad, true)
	if living.is_empty():
		return false
	for unit: Dictionary in living:
		if not _weapon_support_system(unit):
			return false
	return true
static func ignores_hit_wound_modifiers(_state: Dictionary, _squad: int, _melee: bool) -> bool:
	return false
# Defensive hooks
static func defender_wound_modifier(state: Dictionary, target_squad: int, _strength: int, _toughness: int, melee: bool) -> int:
	if not enabled(state) or melee:
		return 0
	# Advanced Guardian Drone (Commander Shadowsun): -1 to Wound against the bearer.
	var living := _units(state, target_squad, true)
	if living.size() == 1 and _slug(living[0]) == "commander-shadowsun":
		return -1
	return 0
static func defender_ap_adjustment(state: Dictionary, target_squad: int, ap: int) -> int:
	if not enabled(state):
		return ap
	# Enforcer Commander: worsen the AP of ranged attacks targeting the led unit by 1.
	if _leading(state, target_squad, "commander-in-enforcer-battlesuit"):
		return ap + 1
	return ap
static func feels_no_pain_for_unit(state: Dictionary, unit: Dictionary) -> Array:
	var result: Array = []
	if not enabled(state):
		return result
	var squad := int(unit.get("squad", -1))
	# Advanced Armour (Broadside Battlesuits): Feel No Pain 4+ against mortal wounds.
	if _slug(unit) == "broadside-battlesuits":
		result.append({"target": 4, "against": "mortal"})
	# Failure Is Not an Option (Ethereal leading): Feel No Pain 5+.
	if _leading(state, squad, "ethereal"):
		result.append({"target": 5, "against": "any"})
	# Rites of Feasting (Kroot Flesh Shaper leading): 6+, or 5+ after a Fight-phase kill.
	if _leading(state, squad, "kroot-flesh-shaper"):
		var target := 5 if bool(_bucket(state, "rites_of_feasting").get(squad, false)) else 6
		result.append({"target": target, "against": "any"})
	return result
static func unit_has_stealth(_state: Dictionary, _target_squad: int) -> bool:
	# Core Stealth (Stealth Battlesuits, Ghostkeel) belongs to the core ability layer.
	return false
static func unit_has_cover(_state: Dictionary, _target_squad: int) -> bool:
	# Tidewall Cover is resolved per allocated model; see tidewall_cover_applies().
	return false
static func ignores_cover(state: Dictionary, squad: int, target_squad: int, melee: bool) -> bool:
	if not enabled(state) or melee:
		return false
	# Pech'ra (Kroot Farstalkers wargear).
	if _squad_has_wargear(state, squad, "pechra") or _squad_has_wargear(state, squad, "pech-ra"):
		return true
	# Oversight Drone (Vespid Stingwings): activated until the end of the phase.
	if _oversight_drone_active(state, squad):
		return true
	# Target Uploaded (Pathfinder Team) against the unit it Spotted.
	if _squad_has_slug(state, squad, "pathfinder-team") and _own_spotted(state, squad, target_squad):
		return true
	# Exemplars of Mont'ka (The Twin Lance) against the closest eligible target.
	if _squad_has_slug(state, squad, "the-twin-lance"):
		if _twin_lance_closest_unit(state, squad, target_squad):
			return true
	return false
static func leadership_override(_state: Dictionary, _squad: int, base_ld: int) -> int:
	# No T'au datasheet ability alters Leadership; retained as a hook no-op.
	return base_ld
# Stratagem discount hooks
static func stratagem_cp_discount(state: Dictionary, player: int, squad: int, _stratagem_id: String = "") -> int:
	if not enabled(state):
		return 0
	# Puretide's Teachings (Commander Farsight): once per battle round.
	if _squad_has_slug(state, squad, "commander-farsight"):
		var key := "puretides:%d:%d" % [player, _round(state)]
		if int(_bucket(state, "used_once").get(key, 0)) <= 0:
			return 1
	# War Leader (Kroot War Shaper): once per battle round for the army.
	if _squad_has_slug(state, squad, "kroot-war-shaper"):
		var war_key := "war-leader:%d:%d" % [player, _round(state)]
		if int(_bucket(state, "used_once").get(war_key, 0)) <= 0:
			return 1
	return 0
static func consume_stratagem_cp_discount(state: Dictionary, player: int, squad: int, stratagem_id: String = "") -> void:
	if not enabled(state):
		return
	ensure_state(state)
	if _squad_has_slug(state, squad, "commander-farsight"):
		state.tau_empire.used_once["puretides:%d:%d" % [player, _round(state)]] = 1
		return
	if _squad_has_slug(state, squad, "kroot-war-shaper"):
		state.tau_empire.used_once["war-leader:%d:%d" % [player, _round(state)]] = 1
		return
	state.tau_empire.used_once["cp-discount:%d:%d:%s" % [player, _round(state), stratagem_id]] = 1
# Rapid Ingress (Homing Beacon)
static func rapid_ingress_cp_cost(state: Dictionary, owner: int, squad: int, base_cost: int = 1) -> int:
	if not enabled(state):
		return base_cost
	# Homing Beacon: the designated beneficiary arrives for 0CP once per battle.
	var pending := int(_bucket(state, "used_once").get("homing-beacon-target:%d" % owner, -1))
	if pending == squad:
		return 0
	return base_cost
static func consume_rapid_ingress_override(state: Dictionary, owner: int, squad: int) -> bool:
	if not enabled(state):
		return false
	var pending := int(_bucket(state, "used_once").get("homing-beacon-target:%d" % owner, -1))
	if pending != squad:
		return false
	ensure_state(state)
	state.tau_empire.used_once.erase("homing-beacon-target:%d" % owner)
	state.tau_empire.used_once["homing-beacon-used:%d" % owner] = 1
	return true
# Shared derived helpers
static func _suppressed(state: Dictionary, squad: int) -> bool:
	var record: Variant = state.get("tau_empire", {}).get("suppressed", {}).get(squad, {})
	if not record is Dictionary:
		return false
	var mark_turn := int(record.get("turn", -999))
	return int(state.get("turn", -1000)) <= mark_turn + 1
static func _neocapacitor_marked(state: Dictionary, squad: int) -> bool:
	var record: Variant = state.get("tau_empire", {}).get("neocapacitor", {}).get(squad, {})
	if not record is Dictionary:
		return false
	return int(record.get("turn", -1)) == int(state.get("turn", -2))
static func _loping_pounce_active(state: Dictionary, squad: int) -> bool:
	var record: Variant = state.get("tau_empire", {}).get("loping_pounce", {}).get(squad, {})
	if not record is Dictionary:
		return false
	return int(record.get("turn", -1)) == int(state.get("turn", -2))
static func _spotted_record(state: Dictionary, owner: int, target_squad: int) -> Dictionary:
	var record: Variant = state.get("tau_empire", {}).get("spotted", {}).get(owner, {}).get(target_squad, {})
	return record if record is Dictionary else {}
static func _target_is_spotted(state: Dictionary, squad: int, target_squad: int) -> bool:
	return not _spotted_record(state, _owner(state, squad), target_squad).is_empty()
static func _own_spotted(state: Dictionary, squad: int, target_squad: int) -> bool:
	var record := _spotted_record(state, _owner(state, squad), target_squad)
	return int(record.get("observer", -1)) == squad
static func _forward_observers_observe(state: Dictionary, squad: int, target_squad: int) -> bool:
	var record := _spotted_record(state, _owner(state, squad), target_squad)
	if record.is_empty():
		return false
	var observer := int(record.get("observer", -1))
	# A Guided unit is neither its own Observer nor another Observer unit this phase.
	if observer < 0 or observer == squad:
		return false
	if squad in state.get("tau_empire", {}).get("observers", {}).get(_owner(state, squad), []):
		return false
	return _squad_has_slug(state, observer, "stealth-battlesuits")
static func _target_in_objective_range(state: Dictionary, target_squad: int) -> bool:
	for objective: Variant in state.get("mission", {}).get("objectives", []):
		if not objective is Dictionary:
			continue
		for unit: Dictionary in _units(state, target_squad, true):
			if Objectives.in_range(unit, objective):
				return true
	return false
static func _only_engaged_with_fortifications(state: Dictionary, target_squad: int) -> bool:
	var owner := _owner(state, target_squad)
	if owner < 0:
		return false
	var engaged := false
	for unit: Dictionary in _units(state, target_squad, true):
		for squad_key: Variant in state.get("squads", {}):
			var other := int(squad_key)
			if other == target_squad or int(state.squads[other].get("owner", -1)) == owner:
				continue
			for enemy: Dictionary in _units(state, other, true):
				if not Geometry.within_engagement(unit, enemy):
					continue
				engaged = true
				if not _squad_has_keyword(state, other, "FORTIFICATION"):
					return false
	return engaged
static func _advanced_scouting_marked(state: Dictionary, squad: int, target_squad: int) -> bool:
	var record: Variant = state.get("tau_empire", {}).get("advanced_scouting", {}).get(target_squad, {})
	if not record is Dictionary:
		return false
	if int(record.get("turn", -1)) != int(state.get("turn", -2)):
		return false
	# Another Kroot model from the same army (not the Lone-Spear itself).
	return int(record.get("source", -1)) != squad and _squad_has_keyword(state, squad, "KROOT")
static func _twin_lance_closest_unit(state: Dictionary, squad: int, target_squad: int) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		var model_id := _model_id_for(state, unit)
		if model_id >= 0 and _is_closest_target(state, model_id, target_squad):
			return true
	return false
static func _model_id_for(state: Dictionary, unit: Dictionary) -> int:
	for unit_key: Variant in state.get("units", {}):
		if state.units[unit_key] == unit:
			return int(unit_key)
	return -1
static func _battlesuit_support_system(unit: Dictionary) -> bool:
	# Riptide Battlesuit has it printed as a datasheet ability; other sheets are optional.
	if _slug(unit) == "riptide-battlesuit":
		return true
	return has_wargear(unit, "battlesuit-support-system")
static func _weapon_support_system(unit: Dictionary) -> bool:
	# Riptide Battlesuit, Crisis Fireknife Battlesuits and Stormsurge have it printed.
	if _slug(unit) in ["riptide-battlesuit", "crisis-fireknife-battlesuits", "stormsurge"]:
		return true
	return has_wargear(unit, "weapon-support-system") or has_wargear(unit, "support-system")
static func _hover_drone_applies(state: Dictionary, squad: int) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		if _slug(unit) != "ethereal":
			continue
		if bool(unit.get("tau_primary", false)) or has_wargear(unit, "hover-drone"):
			return true
	return false
static func _pulse_accelerator_applies(state: Dictionary, squad: int, profile: Dictionary) -> bool:
	if not _squad_has_wargear(state, squad, "pulse-accelerator-drone"):
		return false
	var weapon := _wargear_key(str(profile.get("name", profile.get("id", ""))))
	return weapon == "pulse-carbine"
static func _nova_charge_record(state: Dictionary, squad: int) -> Dictionary:
	var record: Variant = state.get("tau_empire", {}).get("nova_charge", {}).get(squad, {})
	return record if record is Dictionary else {}
static func nova_charge_applies(state: Dictionary, squad: int, profile: Dictionary) -> bool:
	if not enabled(state):
		return false
	var record := _nova_charge_record(state, squad)
	if record.is_empty() or str(record.get("phase_key", "")) != _phase_key(state):
		return false
	return _weapon_matches(profile, str(record.get("weapon", "")))
static func _weapon_matches(profile: Dictionary, weapon_id: String) -> bool:
	if weapon_id.is_empty():
		return true
	var wanted := _wargear_key(weapon_id)
	for field: String in ["id", "name", "weapon", "profile_id"]:
		if _wargear_key(str(profile.get(field, ""))) == wanted:
			return true
	return false
static func _oversight_drone_active(state: Dictionary, squad: int) -> bool:
	var record: Variant = state.get("tau_empire", {}).get("oversight_drone", {}).get(squad, {})
	if not record is Dictionary:
		return false
	return str(record.get("phase_key", "")) == _phase_key(state)
# Timing helpers: characters and auras
static func coordinated_leadership_cp(state: Dictionary, squad: int, roller: Callable) -> Dictionary:
	if not enabled(state) or str(state.get("phase", "")) != "command":
		return {"error": "Coordinated Leadership is rolled at the end of your Command phase."}
	if not _squad_has_slug(state, squad, "ethereal"):
		return {"error": "Coordinated Leadership requires an Ethereal."}
	var roll := int(roller.call()) if roller.is_valid() else 1
	return {"ok": true, "roll": roll, "cp": 1 if roll >= 4 else 0}
static func crack_shot_ap(state: Dictionary, model_id: int) -> int:
	# Applies on a Critical Wound; the attack flow owns the wound result.
	var unit: Dictionary = state.get("units", {}).get(model_id, {})
	return -3 if enabled(state) and _slug(unit) == "cadre-fireblade" else 0
static func independent_power_error(state: Dictionary, owner: int) -> String:
	var farsight := false
	var ethereal := false
	for unit: Dictionary in state.get("units", {}).values():
		if int(unit.get("owner", -1)) != owner:
			continue
		farsight = farsight or _slug(unit) == "commander-farsight"
		ethereal = ethereal or _slug(unit) == "ethereal"
	if farsight and ethereal:
		return "Independent Power: an army cannot include both Commander Farsight and Ethereal units."
	return ""
static func supreme_commander_error(state: Dictionary, owner: int) -> String:
	for unit: Dictionary in state.get("units", {}).values():
		if int(unit.get("owner", -1)) == owner and _slug(unit) == "commander-shadowsun":
			if str(state.get("warlord", {}).get(owner, "")) != "commander-shadowsun":
				return "Supreme Commander: Commander Shadowsun must be your Warlord."
	return ""
static func resolve_command_link_drone(state: Dictionary, squad: int, roller: Callable) -> Dictionary:
	if not enabled(state) or not _within_aura(state, squad, "commander-shadowsun", 6.0):
		return {"error": "Command-link Drone requires a friendly unit within 6\" of Shadowsun."}
	var roll := int(roller.call()) if roller.is_valid() else 1
	return {"ok": true, "roll": roll, "cp": 1 if roll >= 5 else 0}
static func jammer_array_blocks_setup(state: Dictionary, owner: int, position: Vector2) -> bool:
	if not enabled(state):
		return false
	for unit: Dictionary in state.get("units", {}).values():
		if int(unit.get("owner", -2)) == owner or int(unit.get("wounds", 0)) <= 0:
			continue
		if _slug(unit) != "darkstrider":
			continue
		if Vector2(unit.get("position", Vector2.ZERO)).distance_to(position) <= JAMMER_ARRAY_INCHES + 0.001:
			return true
	return false
# Timing helpers: shooting marks and once-per-turn effects
static func apply_suppression_volley(state: Dictionary, shooter_squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, shooter_squad, "strike-team"):
		return {"error": "Suppression Volley requires a Strike Team."}
	if not _squad_has_keyword(state, target_squad, "INFANTRY"):
		return {"error": "Suppression Volley only suppresses INFANTRY."}
	ensure_state(state)
	state.tau_empire.suppressed[target_squad] = {"turn": int(state.get("turn", 0))}
	return {"ok": true}
static func is_suppressed(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _suppressed(state, squad)
static func activate_ds8_support_turret(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state):
		return {"error": "T'au Empire rules are not enabled."}
	if not _squad_has_slug(state, squad, "strike-team") and not _squad_has_slug(state, squad, "breacher-team"):
		return {"error": "DS8 Support Turret requires a Strike Team or Breacher Team."}
	if str(state.get("phase", "")) != "movement":
		return {"error": "DS8 Support Turret is declared in your Movement phase."}
	ensure_state(state)
	state.tau_empire.ds8_turret[squad] = {"turn": int(state.get("turn", 0))}
	return {"ok": true, "support_turret": true}
static func ds8_support_turret_active(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	var record: Variant = _bucket(state, "ds8_turret").get(squad, {})
	return record is Dictionary and int(record.get("turn", -9)) + 1 >= int(state.get("turn", 0))
static func apply_fieldcraft(state: Dictionary, squad: int, objective_index: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "kroot-carnivores"):
		return {"error": "Fieldcraft requires Kroot Carnivores."}
	var objectives: Array = state.get("mission", {}).get("objectives", [])
	if objective_index < 0 or objective_index >= objectives.size():
		return {"error": "Select a valid objective marker."}
	var owner := _owner(state, squad)
	var objective: Dictionary = objectives[objective_index]
	var in_range := false
	for unit: Dictionary in _units(state, squad, true):
		in_range = in_range or Objectives.in_range(unit, objective)
	if not in_range or int(objective.get("controller", 0)) != owner:
		return {"error": "Fieldcraft requires an objective you control within range."}
	var error := Objectives.secure(state, objective_index, owner)
	ensure_state(state)
	state.tau_empire.fieldcraft[objective_index] = {"owner": owner, "squad": squad}
	return {"ok": true} if error.is_empty() else {"error": error}
static func kroot_bodyguard_leader_limit(state: Dictionary, squad: int) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "kroot-carnivores"):
		return 0
	return 2 if _starting_strength(state, squad) >= 20 else 1
static func kroot_packmates_available(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "krootox-riders"):
		return false
	if str(state.get("phase", "")) != "shooting" or int(state.get("active", -1)) == _owner(state, squad):
		return false
	var key := "kroot-packmates:%d:%d" % [squad, int(state.get("turn", 0))]
	return int(_bucket(state, "used_once").get(key, 0)) <= 0
static func activate_kroot_packmates(state: Dictionary, squad: int, target_squad: int) -> Dictionary:
	if not kroot_packmates_available(state, squad):
		return {"error": "Kroot Packmates is not available."}
	ensure_state(state)
	state.tau_empire.used_once["kroot-packmates:%d:%d" % [squad, int(state.get("turn", 0))]] = 1
	return {"ok": true, "target": target_squad, "shoot_as_if_your_shooting_phase": true}
# Timing helpers: movement and charge
static func activate_loping_pounce(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "kroot-hounds"):
		return {"error": "Loping Pounce requires Kroot Hounds."}
	if str(state.get("phase", "")) != "command":
		return {"error": "Loping Pounce is declared at the start of your Command phase."}
	var near_kroot := false
	for unit: Dictionary in _units(state, squad, true):
		for other: Dictionary in state.get("units", {}).values():
			if int(other.get("owner", -2)) != int(unit.get("owner", -3)) or int(other.get("wounds", 0)) <= 0:
				continue
			if _has_keyword(other, "KROOT") and _has_keyword(other, "INFANTRY"):
				if Geometry.edge(unit, other) <= 6.001:
					near_kroot = true
	if not near_kroot:
		return {"error": "Loping Pounce requires a friendly Kroot Infantry unit within 6\"."}
	ensure_state(state)
	state.tau_empire.loping_pounce[squad] = {"turn": int(state.get("turn", 0))}
	return {"ok": true, "charge_after_advance": true}
static func loping_pounce_active(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _loping_pounce_active(state, squad)
static func hunting_hounds_applies(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "kroot-hounds"):
		return false
	var owner := _owner(state, squad)
	for unit: Dictionary in _units(state, squad, true):
		for other: Dictionary in state.get("units", {}).values():
			if int(other.get("owner", -2)) != owner or int(other.get("wounds", 0)) <= 0:
				continue
			if _has_keyword(other, "KROOT") and _has_keyword(other, "CHARACTER"):
				if Geometry.edge(unit, other) <= 12.001:
					return true
	return false
static func homing_beacon_available(state: Dictionary, owner: int) -> bool:
	if not enabled(state):
		return false
	if int(_bucket(state, "used_once").get("homing-beacon-used:%d" % owner, 0)) > 0:
		return false
	for unit: Dictionary in state.get("units", {}).values():
		if int(unit.get("owner", -2)) == owner and int(unit.get("wounds", 0)) > 0:
			if _squad_has_wargear(state, int(unit.get("squad", -1)), "homing-beacon"):
				return true
	return false
static func designate_homing_beacon_target(state: Dictionary, owner: int, bearer_squad: int, beneficiary_squad: int) -> Dictionary:
	if not homing_beacon_available(state, owner):
		return {"error": "No unused Homing Beacon is on the battlefield."}
	if not _squad_has_wargear(state, bearer_squad, "homing-beacon"):
		return {"error": "The Homing Beacon must be carried by the bearer's unit."}
	ensure_state(state)
	state.tau_empire.used_once["homing-beacon-target:%d" % owner] = beneficiary_squad
	return {"ok": true, "target": beneficiary_squad, "cp": 0, "maximum_distance_from_bearer": 3.0, "minimum_enemy_distance": 8.0}
static func consume_homing_beacon(state: Dictionary, owner: int) -> Dictionary:
	if not enabled(state):
		return {"error": "T'au Empire rules are not enabled."}
	ensure_state(state)
	state.tau_empire.used_once.erase("homing-beacon-target:%d" % owner)
	state.tau_empire.used_once["homing-beacon-used:%d" % owner] = 1
	return {"ok": true}
static func retro_thrusters_available(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "the-twin-lance"):
		return false
	if str(state.get("phase", "")) != "fight" or int(state.get("active", -1)) != _owner(state, squad):
		return false
	return bool(state.get("squads", {}).get(squad, {}).get("fought", true))
static func fire_and_fade_available(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "kroot-lone-spear"):
		return false
	if str(state.get("phase", "")) != "shooting" or int(state.get("active", -1)) != _owner(state, squad):
		return false
	return not bool(state.get("squads", {}).get(squad, {}).get("shot", false))
static func apply_fire_and_fade(state: Dictionary, squad: int, distance_inches: float) -> Dictionary:
	if not fire_and_fade_available(state, squad):
		return {"error": "Fire and Fade is not available."}
	if distance_inches < 0.0 or distance_inches > 6.0:
		return {"error": "Fire and Fade moves up to 6\"."}
	if _engaged_with_enemy(state, squad):
		return {"error": "Fire and Fade is unavailable within Engagement Range."}
	ensure_state(state)
	state.tau_empire.fire_and_fade[squad] = {"turn": int(state.get("turn", 0)), "distance": distance_inches}
	return {"ok": true, "distance": distance_inches, "cannot_charge": true}
static func heavy_walker_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "stormsurge")
static func heavy_walker_can_move_over(state: Dictionary, squad: int, height_inches: float) -> bool:
	return heavy_walker_applies(state, squad) and height_inches <= 4.0
static func rapid_deployment_allows_advance_disembark(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "devilfish")
# Timing helpers: defence, damage and battlefield state
static func stealth_drones_remaining(state: Dictionary, model_id: int) -> int:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return 0
	if _slug(state.units[model_id]) != "ghostkeel-battlesuit":
		return 0
	return int(_bucket(state, "stealth_drones").get(model_id, 2))
static func stealth_drone_zero_damage(state: Dictionary, model_id: int) -> Dictionary:
	var remaining := stealth_drones_remaining(state, model_id)
	if remaining <= 0:
		return {"error": "No Stealth Drone tokens remain."}
	ensure_state(state)
	state.tau_empire.stealth_drones[model_id] = remaining - 1
	return {"ok": true, "damage": 0, "remaining": remaining - 1}
static func activate_nova_charge(state: Dictionary, squad: int, weapon_id: String = "") -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "riptide-battlesuit"):
		return {"error": "Nova Charge requires a Riptide Battlesuit."}
	if str(state.get("phase", "")) != "shooting":
		return {"error": "Nova Charge is used when the unit is selected to shoot."}
	ensure_state(state)
	var key := "nova-charge:%d" % squad
	if int(state.tau_empire.used_once.get(key, 0)) > 0:
		return {"error": "Nova Charge has already been used this battle."}
	state.tau_empire.used_once[key] = 1
	state.tau_empire.nova_charge[squad] = {"weapon": weapon_id, "phase_key": _phase_key(state)}
	return {"ok": true, "weapon": weapon_id, "devastating_wounds": true}
static func grav_inhibitor_charge_penalty(state: Dictionary, target_squad: int) -> int:
	# -2 to a Charge roll made against the bearer's unit; the caller owns the roll.
	return -2 if enabled(state) and _squad_has_wargear(state, target_squad, "grav-inhibitor-drone") else 0
static func recon_drone_grants_infiltrators(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_wargear(state, squad, "recon-drone")
static func apply_drone_harassment(state: Dictionary, squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "piranhas"):
		return {"error": "Drone Harassment Tactics requires Piranhas."}
	if str(state.get("phase", "")) != "movement":
		return {"error": "Drone Harassment Tactics is used at the end of your Movement phase."}
	if not _within_range(state, squad, target_squad, 12.0):
		return {"error": "The target must be within 12\"."}
	return {"ok": true, "battle_shock_required": true, "target": target_squad}
static func airborne_agility_available(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "vespid-stingwings"):
		return false
	return not _engaged_with_enemy(state, squad)
static func activate_oversight_drone(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "vespid-stingwings"):
		return {"error": "Oversight Drone requires Vespid Stingwings."}
	if _units(state, squad, true).size() < 10:
		return {"error": "Oversight Drone requires a 10-model unit."}
	if str(state.get("phase", "")) != "shooting":
		return {"error": "Oversight Drone is used when the unit is selected to shoot."}
	ensure_state(state)
	var key := "oversight-drone:%d" % squad
	if int(state.tau_empire.used_once.get(key, 0)) > 0:
		return {"error": "The Oversight Drone has already been used."}
	state.tau_empire.used_once[key] = 1
	state.tau_empire.oversight_drone[squad] = {"phase_key": _phase_key(state)}
	return {"ok": true, "ignores_cover": true}
static func oversight_drone_active(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _oversight_drone_active(state, squad)
static func targeting_array_available(state: Dictionary, squad: int) -> bool:
	# One Hit or one Wound re-roll per shooting selection; the attack flow owns the die.
	if not enabled(state):
		return false
	return _squad_has_slug(state, squad, "sky-ray-gunship") or _squad_has_slug(state, squad, "hammerhead-gunship")
static func droneport_all_eligible_targets(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "tidewall-droneport")
static func fortification_engagement_penalty(state: Dictionary, squad: int, melee: bool, pistol: bool) -> int:
	if not enabled(state) or melee or pistol:
		return 0
	return -1 if _only_engaged_with_fortifications(state, squad) else 0
static func fortification_desperate_escape_exempt(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _only_engaged_with_fortifications(state, squad)
static func tidewall_cover_applies(_state: Dictionary, _target_model: Dictionary, not_fully_visible: bool) -> bool:
	# The caller owns visibility geometry; the Fortification only grants cover when it causes it.
	return not_fully_visible
static func tidewall_defence_platform_wounds(state: Dictionary, model_id: int) -> int:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return 0
	var unit: Dictionary = state.units[model_id]
	if _slug(unit) != "tidewall-shieldline":
		return 0
	return 15 if bool(unit.get("tau_primary", false)) else 0
static func battlesuit_support_system_shooters(state: Dictionary, squad: int) -> Array[int]:
	var result: Array[int] = []
	if not enabled(state):
		return result
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("squad", -1)) == squad and int(unit.get("wounds", 0)) > 0:
			if _battlesuit_support_system(unit):
				result.append(int(unit_key))
	return result
static func set_bounty_hunters_target(state: Dictionary, squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "kroot-farstalkers"):
		return {"error": "Bounty Hunters requires Kroot Farstalkers."}
	ensure_state(state)
	state.tau_empire.bounty_hunters[squad] = target_squad
	return {"ok": true, "target": target_squad}
static func trail_finding_distance(roller: Callable) -> int:
	return clampi(int(roller.call()) if roller.is_valid() else 1, 1, 6)
static func trail_finding_available(state: Dictionary, squad: int, enemy_squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "kroot-trail-shaper"):
		return false
	if str(state.get("phase", "")) != "movement" or int(state.get("active", -1)) == _owner(state, squad):
		return false
	if not _within_range(state, squad, enemy_squad, 8.0):
		return false
	return not _engaged_with_enemy(state, squad)
static func kroot_ambush_available(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "kroot-trail-shaper")
static func apply_kroot_ambush(state: Dictionary, squad: int, other_squad: int, place_in_reserves: bool) -> Dictionary:
	if not kroot_ambush_available(state, squad):
		return {"error": "Kroot Ambush requires a Kroot Trail Shaper."}
	if not _squad_has_keyword(state, other_squad, "KROOT"):
		return {"error": "Kroot Ambush can also redeploy one friendly Kroot unit."}
	ensure_state(state)
	state.tau_empire.used_once["kroot-ambush:%d" % squad] = 1
	return {"ok": true, "redeployed": [squad, other_squad], "strategic_reserves": place_in_reserves}
static func root_of_honour_available(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "kroot-war-shaper"):
		return false
	return int(_bucket(state, "used_once").get("root-of-honour:%d" % _owner(state, squad), 0)) <= 0
static func apply_root_of_honour(state: Dictionary, shaper_squad: int, kroot_squad: int) -> Dictionary:
	if not root_of_honour_available(state, shaper_squad):
		return {"error": "Root of Honour is not available."}
	if not _squad_has_keyword(state, kroot_squad, "KROOT") or not _within_range(state, shaper_squad, kroot_squad, 12.0):
		return {"error": "Root of Honour requires a friendly Kroot unit within 12\"."}
	if not bool(state.get("squads", {}).get(kroot_squad, {}).get("battle_shocked", false)):
		return {"error": "The selected unit is not Battle-shocked."}
	state.squads[kroot_squad].battle_shocked = false
	ensure_state(state)
	state.tau_empire.used_once["root-of-honour:%d" % _owner(state, shaper_squad)] = 1
	return {"ok": true}
static func mark_rites_of_feasting(state: Dictionary, squad: int) -> void:
	if enabled(state):
		ensure_state(state)
		state.tau_empire.rites_of_feasting[squad] = true
static func mark_advanced_scouting(state: Dictionary, squad: int, target_squad: int) -> void:
	if enabled(state):
		ensure_state(state)
		state.tau_empire.advanced_scouting[target_squad] = {"turn": int(state.get("turn", 0)), "source": squad}
static func kroot_linebreakers_mortal_wounds(state: Dictionary, squad: int, target_squad: int, d6_roller: Callable, d3_roller: Callable) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "krootox-rampagers"):
		return {"error": "Kroot Linebreakers requires Krootox Rampagers."}
	var engaged := 0
	for unit: Dictionary in _units(state, squad, true):
		for target: Dictionary in _units(state, target_squad, true):
			if Geometry.within_engagement(unit, target):
				engaged += 1
				break
	var mortals := 0
	for _i in range(engaged):
		if int(d6_roller.call()) >= 4:
			mortals += clampi(int(d3_roller.call()) if d3_roller.is_valid() else 1, 1, 3)
	return {"ok": true, "engaged_models": engaged, "mortal_wounds": mortals, "battle_shock_required": mortals > 0}
static func apply_neocapacitor_shields(state: Dictionary, squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "the-twin-lance"):
		return {"error": "Neocapacitor Shields requires The Twin Lance."}
	if str(state.get("phase", "")) != "charge":
		return {"error": "Neocapacitor Shields is used at the start of the opponent's Charge phase."}
	if _target_has_any(state, target_squad, ["MONSTER", "VEHICLE"] as Array[String]):
		return {"error": "Neocapacitor Shields cannot select MONSTER or VEHICLE units."}
	if not _within_range(state, squad, target_squad, 12.0):
		return {"error": "The target must be within 12\"."}
	ensure_state(state)
	state.tau_empire.neocapacitor[target_squad] = {"turn": int(state.get("turn", 0))}
	return {"ok": true, "battle_shock_required": true, "charge_roll_modifier": -1}
static func pulse_bombs_mortal_wounds(state: Dictionary, squad: int, target_squad: int, roller: Callable) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "sun-shark-bomber"):
		return 0
	if not _within_range(state, squad, target_squad, 24.0):
		return 0
	if _squad_has_keyword(state, target_squad, "LONE OPERATIVE"):
		return 0
	var mortals := 0
	for _i in range(6):
		if int(roller.call()) >= 4:
			mortals += 1
	return mortals
static func invulnerable_save_override(state: Dictionary, unit: Dictionary, melee: bool) -> int:
	if not enabled(state) or melee:
		return 0
	# Shield Generator: the bearer has a 4+ invulnerable save.
	return 4 if has_wargear(unit, "shield-generator") else 0
# Lifecycle
static func start_command(state: Dictionary) -> void:
	if not enabled(state):
		return
	ensure_state(state)
	# The support turret lasts until the start of its owner's next turn.
	var active := int(state.get("active", -1))
	for squad_key: Variant in state.tau_empire.ds8_turret.keys():
		if _owner(state, int(squad_key)) == active:
			state.tau_empire.ds8_turret.erase(squad_key)
static func end_turn(state: Dictionary) -> void:
	if not enabled(state):
		return
	ensure_state(state)
	state.tau_empire.nova_charge = {}
	state.tau_empire.oversight_drone = {}
	state.tau_empire.loping_pounce = {}
	state.tau_empire.neocapacitor = {}
	state.tau_empire.advanced_scouting = {}
	state.tau_empire.fire_and_fade = {}
