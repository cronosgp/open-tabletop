extends RefCounted
## Original implementation of the 11e identical-attack sequence, §§04.03–05.04.
## One homogeneous non-character allocation group; action eligibility is separate.
## Does not enable entire datasheets or faction rules by itself.

const RandomStat = preload("res://scripts/edition_11/random_characteristic.gd")
const Traits = preload("res://scripts/edition_11/weapon_traits.gd")
const Prevention = preload("res://scripts/edition_11/wound_prevention.gd")
const IMPLEMENTATION := "11e-identical-attacks-v11-anti-psyker"
const SUPPORTED_KEYWORDS := ["lethal-hits", "rapid-fire", "sustained-hits", "torrent", "heavy", "twin-linked", "assault", "ignores-cover", "blast", "hazardous", "close-quarters", "hunter", "extra-attacks", "devastating-wounds", "precision", "cleave", "melta", "psychic", "lance", "anti-fly", "anti-monster", "anti-vehicle", "anti-infantry", "anti-character", "anti-psyker", "anti-titanic", "anti-non-monster-vehicle", "indirect-fire", "one-shot", "devastating-wounds-infantry", "devastating-wounds-monster-vehicle", "devastating-wounds-psyker", "lethal-hits-non-monster-vehicle", "lethal-hits-monster-vehicle", "sustained-hits-monster-vehicle", "sustained-hits-non-monster-vehicle"]
const ANTI_KEYWORDS := ["anti-fly", "anti-monster", "anti-vehicle", "anti-infantry", "anti-character", "anti-psyker", "anti-titanic", "anti-non-monster-vehicle"]

class Dice:
	extends RefCounted
	var roller: Callable
	var error := ""
	var history: Array[int] = []
	func _init(callback: Callable) -> void:
		roller = callback
	func d6() -> int:
		var value: Variant = roller.call()
		if not value is int or value < 1 or value > 6:
			error = "Dice provider must return an integer from 1 to 6."
			return 1
		history.append(value)
		return value

static func wound_target(strength: int, toughness: int) -> int:
	if strength >= 2 * toughness: return 2
	if strength > toughness: return 3
	if strength == toughness: return 4
	if strength * 2 <= toughness: return 6
	return 5

static func sustained_hits_amount(value: Variant, dice: Dice) -> int:
	var definition := RandomStat.spec(value)
	if not definition.error.is_empty(): return 0
	var total := int(definition.bonus)
	for index in range(int(definition.count)):
		var roll := dice.d6()
		total += ceili(float(roll) / 2.0) if int(definition.sides) == 3 else roll
	return total

static func anti_critical(roll: int, weapon: Dictionary, context: Dictionary) -> bool:
	var keywords: Dictionary = weapon.get("keywords", {})
	var targets: Array = context.get("target_keywords", [])
	for anti_keyword: String in ANTI_KEYWORDS:
		var threshold := int(keywords.get(anti_keyword, 0))
		if anti_keyword == "anti-non-monster-vehicle":
			var excluded := "MONSTER" in targets or "VEHICLE" in targets
			if threshold > 0 and roll >= threshold and not excluded: return true
			continue
		var target_keyword := anti_keyword.trim_prefix("anti-").to_upper()
		if threshold > 0 and roll >= threshold and target_keyword in targets: return true
	return false

static func successful_roll(unmodified: int, target: int, modifier: int = 0) -> bool:
	# Natural 1 fails and natural 6 succeeds independently of modifiers.
	return unmodified == 6 or (unmodified != 1 and unmodified + modifier >= target)

static func _positive_integer(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(value) and value == floor(value) and value > 0 and value <= 10000

static func _validate(weapon: Dictionary, defender: Dictionary, context: Dictionary) -> String:
	if not defender.get("error", "").is_empty(): return defender.error
	var unskilled_torrent: bool = weapon.get("keywords", {}) is Dictionary and weapon.get("keywords", {}).get("torrent", false) == true and (weapon.get("skill") == null or (weapon.get("skill") is int and weapon.skill == 0))
	for key in ["skill", "strength"]:
		if not _positive_integer(weapon.get(key)) and not (key == "skill" and unskilled_torrent):
			return "Requires a positive fixed integer weapon stat: " + key
	for key in ["attacks", "damage"]:
		if not RandomStat.spec(weapon.get(key)).error.is_empty(): return "Invalid random/fixed characteristic: " + key
	if not unskilled_torrent and (weapon.skill < 2 or weapon.skill > 6): return "Skill must be 2–6, or 0 for a Torrent weapon with no BS."
	var ap: Variant = weapon.get("ap")
	if not (ap is int or ap is float) or not is_finite(ap) or ap != floor(ap) or ap > 0 or ap < -10:
		return "AP must be an integer from -10 to 0."
	if not weapon.get("keywords", {}) is Dictionary: return "Invalid weapon keywords."
	var keywords: Dictionary = weapon.get("keywords", {})
	for keyword: Variant in weapon.get("keywords", {}):
		if keyword not in SUPPORTED_KEYWORDS: return "Unsupported weapon mechanic: " + str(keyword)
		if keyword in ["cleave", "melta", "sustained-hits-monster-vehicle", "sustained-hits-non-monster-vehicle"] or keyword in ANTI_KEYWORDS:
			if not _positive_integer(weapon.keywords[keyword]): return "Keyword requires a positive integer: " + keyword
		if keyword in ["rapid-fire", "sustained-hits"] and not RandomStat.spec(weapon.keywords[keyword]).error.is_empty():
			return "Invalid %s characteristic." % ("Rapid Fire" if keyword == "rapid-fire" else "Sustained Hits")
		if keyword not in ["rapid-fire", "sustained-hits", "blast", "hunter", "cleave", "melta", "sustained-hits-monster-vehicle", "sustained-hits-non-monster-vehicle"] and keyword not in ANTI_KEYWORDS and not weapon.keywords[keyword] is bool:
			return "Keyword flag requires a boolean: " + keyword
	var hunter_error := Traits.hunter_error(weapon, context.get("target_keywords"))
	if not hunter_error.is_empty(): return hunter_error
	for keyword: String in ANTI_KEYWORDS:
		if keywords.has(keyword) and not context.get("target_keywords") is Array: return "Anti-target keywords require target keywords at declaration."
	if weapon.get("keywords", {}).has("blast") and not weapon.keywords.blast is bool and not _positive_integer(weapon.keywords.blast): return "Blast needs a boolean or positive integer."
	if weapon.get("keywords", {}).get("blast", false):
		if not context.get("target_model_count") is int or context.target_model_count < 0: return "Blast requires target size at selection."
		if context.get("target_engaged", false): return "Blast cannot target an engaged unit."
	if int(weapon.get("keywords", {}).get("cleave", 0)) > 0:
		if not context.get("target_model_count") is int or context.target_model_count < 0: return "Cleave requires target size at selection."
	for key in ["toughness", "save_target", "wounds_per_model"]:
		if not _positive_integer(defender.get(key)): return "Invalid defender stat: " + key
	if defender.save_target < 2 or defender.save_target > 7: return "Save must be 2–7."
	var invulnerable: Variant = defender.get("invulnerable_target", 0)
	if invulnerable != 0 and (not _positive_integer(invulnerable) or invulnerable < 2 or invulnerable > 6):
		return "Invulnerable save must be 0 or 2–6."
	if not defender.get("remaining_wounds") is Array or defender.remaining_wounds.is_empty():
		return "Requires remaining wounds for each defending model."
	var wounded := 0
	for wounds: Variant in defender.remaining_wounds:
		if not _positive_integer(wounds) or wounds > defender.wounds_per_model: return "Invalid remaining wounds."
		if wounds < defender.wounds_per_model: wounded += 1
	if wounded > 1 and not defender.get("mixed", false): return "This allocation group cannot contain multiple wounded models."
	var prevention: Variant = defender.get("prevention", [])
	if not prevention is Array or (not prevention.is_empty() and prevention.size() != defender.remaining_wounds.size()): return "Invalid defender prevention profiles."
	for rules: Variant in prevention:
		var prevention_error := Prevention.validate(rules)
		if not prevention_error.is_empty(): return prevention_error
	var shooters: Variant = context.get("weapon_count", 1)
	if not _positive_integer(shooters) or RandomStat.spec(weapon.attacks).maximum * shooters > 1000:
		return "Invalid or excessive identical weapon count."
	if not context.has("attack_sources"):
		var maximum: int = RandomStat.spec(weapon.attacks).maximum
		if weapon.get("keywords", {}).has("rapid-fire") and context.get("rapid_fire_active", context.get("distance_inches", INF) <= float(weapon.get("range_inches", 0)) / 2.0): maximum += RandomStat.spec(weapon.keywords["rapid-fire"]).maximum
		if weapon.get("keywords", {}).get("blast", false): maximum += (1 if weapon.keywords.blast is bool else int(weapon.keywords.blast)) * floori(float(context.target_model_count) / 5.0)
		if int(weapon.get("keywords", {}).get("cleave", 0)) > 0 and context.get("single_target_for_cleave", context.get("cleave_single_target", true)): maximum += int(weapon.keywords.cleave) * floori(float(context.target_model_count) / 5.0)
		if maximum * shooters > 1000: return "Attack generation exceeds prototype limit."
	if context.has("attack_sources"):
		if not context.attack_sources is Array or context.attack_sources.is_empty() or context.attack_sources.size() > 256: return "Invalid attack generation sources."
		var maximum := 0
		for source: Variant in context.attack_sources:
			if not source is Dictionary or not source.get("bonus") is int or source.bonus < 0: return "Invalid attack generation source."
			var definition := RandomStat.spec(source.get("expression"))
			if not definition.error.is_empty(): return definition.error
			var rf_max: int = int(RandomStat.spec(source.get("bonus_expression")).maximum) if source.has("bonus_expression") else 0
			maximum += definition.maximum + source.bonus + rf_max
		if maximum > 1000: return "Attack pool exceeds prototype limit."
	if not context.get("unresolved_effects", []) is Array or not context.get("unresolved_effects", []).is_empty():
		return "Unresolved effects must be implemented before resolving this attack."
	if context.get("wound_reroll", "none") not in ["none", "ones", "failed", "all", "ones_twos", "ones_twos_or_failed"]: return "Unsupported wound re-roll mode."
	if context.get("hit_reroll", "none") not in ["none", "failed", "ones", "all"]: return "Unsupported hit re-roll mode."
	if not context.get("indirect_fire", false) is bool: return "Indirect Fire context must be a boolean."
	if context.get("indirect_fire", false):
		if not keywords.get("indirect-fire", false): return "Indirect Fire context requires an Indirect Fire weapon."
		if context.get("hit_reroll", "none") != "none": return "Indirect Fire attacks cannot re-roll hit rolls."
		if context.get("indirect_hit_cap", 0) not in [3, 5]: return "Indirect Fire requires the applicable natural-hit failure threshold."
	elif context.has("indirect_hit_cap"):
		return "Natural-hit failure thresholds apply only to Indirect Fire attacks."
	for key in ["hit_modifier", "wound_modifier"]:
		var value: Variant = context.get(key, 0)
		if not (value is int or value is float) or not is_finite(value) or value != floor(value) or absf(value) > 1:
			return "Only final roll modifiers between -1 and +1 are accepted."
	if context.has("critical_hit_threshold"):
		var critical_threshold: Variant = context.critical_hit_threshold
		if not critical_threshold is int or critical_threshold < 2 or critical_threshold > 6:
			return "Critical Hit thresholds must be unmodified values from 2 to 6."
	if context.has("snap_hit_threshold"):
		var snap_threshold: Variant = context.snap_hit_threshold
		if not context.get("snap_shooting", false) or not snap_threshold is int or snap_threshold < 2 or snap_threshold > 6:
			return "Snap-shooting hit thresholds must be unmodified values from 2 to 6."
	if not context.get("benefit_of_cover", false) is bool: return "Benefit of cover must be a boolean computed by the match rules."
	if context.has("rapid_fire_active") and not context.rapid_fire_active is bool: return "Rapid Fire range state must be computed by the match rules."
	if keywords.has("rapid-fire"):
		var distance: Variant = context.get("distance_inches")
		var weapon_range: Variant = weapon.get("range_inches")
		if not (distance is int or distance is float) or not is_finite(distance) or distance < 0:
			return "Rapid Fire requires distance at target selection."
		if not (weapon_range is int or weapon_range is float) or not is_finite(weapon_range) or weapon_range <= 0:
			return "Rapid Fire requires a positive weapon range."
	if keywords.get("heavy", false) and not context.get("heavy_eligible") is bool:
		return "Heavy requires eligibility computed by the match rules."
	return ""

static func roll_pool(weapon: Dictionary, defender: Dictionary, context: Dictionary, roller: Callable) -> Dictionary:
	if defender.get("mixed", false) and not context.get("defer_saves", false): return {"error": "Mixed defenders require the unit allocation engine before saves."}
	var error := _validate(weapon, defender, context)
	if not error.is_empty(): return {"error": error}
	if not roller.is_valid(): return {"error": "Missing dice provider."}
	var dice := Dice.new(roller)
	var keywords: Dictionary = weapon.get("keywords", {})
	var generated := generate_attacks(weapon, context, roller)
	if not generated.error.is_empty(): return generated
	var count: int = generated.count
	dice.history.append_array(generated.rolls)
	var hit_modifier: int = 0 if context.get("snap_shooting", false) else int(context.get("hit_modifier", 0))
	var covered: bool = context.get("benefit_of_cover", false) and not keywords.get("ignores-cover", false)
	# Torrent weapons may carry no skill at all (null/0): they auto-hit, and
	# int(null) is a hard script error, so only numeric skills convert.
	var skill_raw: Variant = weapon.get("skill")
	var effective_skill := 0
	if skill_raw is int or skill_raw is float:
		effective_skill = mini(6, int(skill_raw) + (1 if covered else 0))
	elif skill_raw is Dictionary and (skill_raw as Dictionary).get("value") is int:
		effective_skill = mini(6, int((skill_raw as Dictionary).value) + (1 if covered else 0))
	if not context.get("snap_shooting", false) and keywords.get("heavy", false) and context.heavy_eligible:
		hit_modifier = clampi(hit_modifier + 1, -1, 1)
	var hit_rolls: Array[int] = []
	var wound_rolls: Array[int] = []
	var save_rolls: Array[int] = []
	var hit_outcomes: Array[Dictionary] = []
	var wound_outcomes: Array[Dictionary] = []
	var normal_hits := 0
	var automatic_wounds := 0
	var effective_hits: Array[int] = []
	if keywords.get("torrent", false): normal_hits = count
	else:
		for attack in range(count): effective_hits.append(dice.d6())
		hit_rolls.append_array(effective_hits)
		var replacements := reroll_hit_pool(effective_hits, effective_skill, hit_modifier, context, dice)
		for replacement: Dictionary in replacements: hit_rolls.append(replacement.replacement)
	for roll: int in effective_hits:
		if context.get("indirect_fire", false) and roll <= int(context.get("indirect_hit_cap", 5)):
			hit_outcomes.append({"roll": roll, "success": false, "critical": false})
			continue
		if context.get("snap_shooting", false):
			var snap_hit: bool = roll >= int(context.get("snap_hit_threshold", 6))
			var snap_critical := snap_hit and context.has("critical_hit_threshold") and roll >= int(context.critical_hit_threshold)
			hit_outcomes.append({"roll": roll, "success": snap_hit, "critical": snap_critical})
			if not snap_hit: continue
			normal_hits += 1
			continue
		var hit: bool = successful_roll(roll, effective_skill, hit_modifier)
		var critical_hit: bool = hit and (roll >= int(context.get("critical_hit_threshold", 6)) or bool(context.get("successful_hits_are_critical", false)))
		if not hit:
			hit_outcomes.append({"roll": roll, "success": false, "critical": false, "sustained_hits": 0})
			continue
		var sustained := sustained_hits_amount(keywords.get("sustained-hits", 0), dice) if critical_hit else 0
		hit_outcomes.append({"roll": roll, "success": true, "critical": critical_hit, "sustained_hits": sustained})
		if critical_hit and keywords.get("lethal-hits", false) and context.get("use_lethal_hits", true):
			automatic_wounds += 1
		else: normal_hits += 1
		if critical_hit: normal_hits += sustained
	if normal_hits + automatic_wounds > 10000:
		return {"error": "Hit pool exceeds prototype limit."}
	var wounds := automatic_wounds
	var critical_wounds := 0
	var target := wound_target(int(weapon.strength), int(defender.toughness))
	var wound_modifier: int = int(context.get("wound_modifier", 0))
	# Roll the original pool first, then replace eligible dice once.
	var effective: Array[int] = []
	for hit in range(normal_hits): effective.append(dice.d6())
	wound_rolls.append_array(effective)
	for index in range(effective.size()):
		if not reroll_wound(effective[index], target, wound_modifier, weapon, context): continue
		effective[index] = dice.d6()
		wound_rolls.append(effective[index])
	for roll: int in effective:
		var anti_critical_hit := anti_critical(roll, weapon, context)
		var wound: bool = successful_roll(roll, target, wound_modifier) or anti_critical_hit
		var critical_wound: bool = roll == 6 or anti_critical_hit or (wound and bool(context.get("successful_wounds_are_critical", false)))
		wound_outcomes.append({"roll": roll, "success": wound, "critical": critical_wound})
		if wound: wounds += 1
		if critical_wound: critical_wounds += 1
	var devastating := critical_wounds if keywords.get("devastating-wounds", false) else 0
	if not context.get("defer_saves", false):
		for wound in range(wounds - devastating): save_rolls.append(dice.d6())
	save_rolls.sort()
	if not dice.error.is_empty(): return {"error": dice.error}
	return {"error": "", "implementation": IMPLEMENTATION, "attacks": count,
		"benefit_of_cover": covered, "effective_skill": effective_skill,
		"plunging_fire": bool(context.get("plunging_fire", false)),
		"hit_modifier": hit_modifier, "wound_modifier": wound_modifier, "wound_target": target,
		"snap_shooting": context.get("snap_shooting", false),
		"snap_hit_threshold": int(context.get("snap_hit_threshold", 6)),
		"attack_generation": generated.records, "damage_rolls": [], "hits": normal_hits + automatic_wounds, "wounds": wounds,
		"critical_wounds": critical_wounds, "devastating_wounds": devastating, "devastating_attacks_resolved": 0,
		"save_count": wounds - devastating,
		"normal_damage_applied": 0, "mortal_damage_applied": 0,
		"prevented_wounds": 0, "prevention_rolls": [],
		"hit_rolls": hit_rolls, "wound_rolls": wound_rolls,
		"final_hit_rolls": effective_hits.duplicate(), "final_wound_rolls": effective.duplicate(),
		"hit_outcomes": hit_outcomes, "wound_outcomes": wound_outcomes, "save_rolls": save_rolls, "save_outcomes": [], "dice_history": dice.history}

static func allocation_steps(result: Dictionary, weapon: Dictionary, defender: Dictionary) -> Array[Dictionary]:
	var steps: Array[Dictionary] = []
	for roll: int in result.save_rolls:
		var invulnerable := int(defender.get("invulnerable_target", 0))
		var saved: bool = roll != 1 and ((invulnerable > 0 and roll >= invulnerable) or roll + int(weapon.ap) >= int(defender.save_target))
		if not saved: steps.append({"kind": "normal", "save_roll": roll})
	# Each critical wound is a separate mortal packet, after this pool's normal damage.
	for index in range(int(result.devastating_wounds)): steps.append({"kind": "devastating", "save_roll": 0})
	return steps

static func generate_attacks(weapon: Dictionary, context: Dictionary, roller: Callable) -> Dictionary:
	var sources: Array = context.get("attack_sources", [])
	if sources.is_empty():
		var bonus := 0
		var bonus_expr := ""
		if weapon.keywords.has("rapid-fire") and context.get("rapid_fire_active", context.distance_inches <= weapon.range_inches / 2.0):
			var rf_val: Variant = weapon.keywords["rapid-fire"]
			if rf_val is int or (rf_val is float and rf_val == floor(rf_val)): bonus += int(rf_val)
			else: bonus_expr = str(rf_val)
		if weapon.keywords.get("blast", false): bonus += (1 if weapon.keywords.blast is bool else int(weapon.keywords.blast)) * floori(float(context.target_model_count) / 5.0)
		if int(weapon.keywords.get("cleave", 0)) > 0 and context.get("single_target_for_cleave", context.get("cleave_single_target", true)): bonus += int(weapon.keywords.cleave) * floori(float(context.target_model_count) / 5.0)
		for index in range(int(context.get("weapon_count", 1))):
			var src := {"expression": weapon.attacks, "bonus": bonus}
			if not bonus_expr.is_empty(): src.bonus_expression = bonus_expr
			sources.append(src)
	var count := 0
	var rolls: Array[int] = []
	var records: Array[Dictionary] = []
	for source: Dictionary in sources:
		var generated := RandomStat.roll(source.expression, roller)
		if not generated.error.is_empty(): return generated
		var rf_roll := 0
		if source.has("bonus_expression"):
			var rolled_rf := RandomStat.roll(source.bonus_expression, roller)
			if not rolled_rf.error.is_empty(): return rolled_rf
			rf_roll = rolled_rf.value
		generated.bonus = int(source.get("bonus", 0)) + rf_roll
		generated.total = generated.value + generated.bonus
		generated.model = source.get("model", -1)
		generated.weapon = source.get("weapon", "default")
		count += generated.total
		if count > 1000: return {"error": "Attack pool exceeds prototype limit."}
		rolls.append_array(generated.rolls)
		records.append(generated)
	return {"error": "", "count": count, "rolls": rolls, "records": records}

static func resolve(weapon: Dictionary, defender: Dictionary, context: Dictionary, roller: Callable) -> Dictionary:
	if defender.get("mixed", false) or weapon.get("keywords", {}).get("precision", false): return {"error": "Use the unit allocation engine for mixed groups or Precision."}
	var result := roll_pool(weapon, defender, context, roller)
	if not result.error.is_empty(): return result
	var steps := allocation_steps(result, weapon, defender)
	var invulnerable := int(defender.get("invulnerable_target", 0))
	for value: int in result.save_rolls:
		var saved: bool = value != 1 and ((invulnerable > 0 and value >= invulnerable) or value + int(weapon.ap) >= int(defender.save_target))
		result.save_outcomes.append({"roll": value, "success": saved})
	# Record the already-resolved saves for presentation, including zero-damage attacks.
	result.saves_passed = result.save_rolls.size() - steps.filter(func(step: Dictionary) -> bool: return step.kind == "normal").size()
	var remaining: Array = defender.remaining_wounds.duplicate()
	var profiles: Array[Dictionary] = []
	for index in range(remaining.size()): profiles.append({"wounds": remaining[index], "index": index, "rules": defender.prevention[index] if not defender.get("prevention", []).is_empty() else []})
	profiles.sort_custom(func(a: Dictionary, b: Dictionary): return a.wounds < b.wounds if a.wounds != b.wounds else a.index < b.index)
	# Wounded model is selected first within the homogeneous group.
	remaining.sort()
	var unsaved := 0
	var applied_damage := 0
	var lost_damage := 0
	for step: Dictionary in steps:
		if remaining.is_empty(): break
		if step.kind == "normal": unsaved += 1
		else: result.devastating_attacks_resolved += 1
		var rolled_damage := RandomStat.roll(weapon.damage, roller)
		if not rolled_damage.error.is_empty(): return rolled_damage
		result.damage_rolls.append(rolled_damage)
		result.dice_history.append_array(rolled_damage.rolls)
		var damage: int = rolled_damage.value
		var special_kind := "psychic" if weapon.get("keywords", {}).get("psychic", false) else ""
		var prevented := Prevention.resolve(damage, int(remaining[0]), profiles[0].rules, "normal" if step.kind == "normal" else "mortal", roller, special_kind)
		if not prevented.error.is_empty(): return prevented
		result.prevention_rolls.append(prevented)
		result.prevented_wounds += prevented.prevented
		result.dice_history.append_array(prevented.rolls)
		var actual: int = prevented.lost
		applied_damage += actual
		if step.kind == "normal": result.normal_damage_applied += actual
		else: result.mortal_damage_applied += actual
		lost_damage += prevented.discarded
		remaining[0] -= actual
		if remaining[0] <= 0:
			remaining.pop_front()
			profiles.pop_front()
	result.unsaved = unsaved
	result.models_destroyed = defender.remaining_wounds.size() - remaining.size()
	result.damage_applied = applied_damage
	result.excess_damage_discarded = lost_damage
	result.remaining_wounds = remaining
	return result

static func reroll_wound(value: int, target: int, modifier: int, weapon: Dictionary, context: Dictionary) -> bool:
	# Generic rerolls preserve successful rolls; explicit natural-face effects may reroll a successful 2.
	var failed := not successful_roll(value, target, modifier) and not anti_critical(value, weapon, context)
	var mode: String = context.get("wound_reroll", "none")
	if mode == "all": return true
	var natural_face := (mode in ["ones", "ones_twos", "ones_twos_or_failed"] and value == 1) or (mode == "ones_twos" and value == 2 and failed)
	return natural_face or (failed and (mode in ["failed", "ones_twos_or_failed"] or (weapon.get("keywords", {}).get("twin-linked", false) and context.get("use_twin_linked", true))))

static func reroll_hit_pool(values: Array, skill: int, modifier: int, context: Dictionary, dice: Dice) -> Array:
	var changes: Array = []
	if context.get("snap_shooting", false): return changes
	var mode: String = context.get("hit_reroll", "none")
	if mode not in ["failed", "ones", "all"]: return changes
	# Replacement dice cannot be re-rolled again; an all-roll effect may replace successes.
	for index in range(values.size()):
		if mode == "ones" and values[index] != 1: continue
		if mode == "failed" and successful_roll(values[index], skill, modifier): continue
		var original: int = values[index]
		values[index] = dice.d6()
		changes.append({"phase": "hit", "index": index, "original": original, "replacement": values[index], "source": "hit-reroll"})
	return changes
