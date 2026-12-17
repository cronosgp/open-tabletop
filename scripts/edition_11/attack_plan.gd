extends RefCounted
const DetachmentStratagems = preload("res://scripts/edition_11/detachment_stratagems.gd")
const ChapterStratagems = preload("res://scripts/edition_11/marine_chapter_stratagems.gd")
const CoreReactions = preload("res://scripts/edition_11/core_reactions.gd")
const UnitAbilities = preload("res://scripts/edition_11/unit_abilities.gd")
const FortisDoctrines = preload("res://scripts/edition_11/fortis_doctrines.gd")
const Implacable = preload("res://scripts/edition_11/implacable_eradication.gd")
const Hail = preload("res://scripts/edition_11/hail_of_bolts.gd")
const Awakened = preload("res://scripts/edition_11/awakened_dynasty.gd")
const Doctrines = preload("res://scripts/edition_11/combat_doctrines.gd")
const Oath = preload("res://scripts/edition_11/oath_of_moment.gd")
const VowedTarget = preload("res://scripts/edition_11/vowed_target.gd")
const TemplarVows = preload("res://scripts/edition_11/templar_vows.gd")
const AncientFury = preload("res://scripts/edition_11/medusa_ancient_fury.gd")
const SilentKing = preload("res://scripts/edition_11/silent_king.gd")
## Owned weapons/profiles; target assignments freeze before dice/casualties.
const Attacks = preload("res://scripts/edition_11/attack_sequence.gd")
const Terrain = preload("res://scripts/edition_11/terrain.gd")
const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const Equipment = preload("res://scripts/edition_11/equipment.gd")
const Queue = preload("res://scripts/edition_11/fight_queue.gd")
const Traits = preload("res://scripts/edition_11/weapon_traits.gd")
const Fortifications = preload("res://scripts/edition_11/fortification_rules.gd")
const Groups = preload("res://scripts/edition_11/defender_groups.gd")
const Allocation = preload("res://scripts/edition_11/damage_allocation.gd")
const MarineEnhancements = preload("res://scripts/edition_11/stormlance_enhancements.gd")
const TargetAuguryWeb = preload("res://scripts/edition_11/target_augury_web.gd")
const NekrosorAmmentar = preload("res://scripts/edition_11/nekrosor_ammentar.gd")
const Morale = preload("res://scripts/edition_11/morale.gd")
const Capabilities = preload("res://scripts/edition_11/capabilities.gd")
const Incursors = preload("res://scripts/edition_11/incursors.gd")
const TransportRules = preload("res://scripts/edition_11/transport_rules.gd")
const FiringDeck = preload("res://scripts/edition_11/firing_deck.gd")
const RandomStat = preload("res://scripts/edition_11/random_characteristic.gd")
const WeaponCharacteristics = preload("res://scripts/edition_11/weapon_characteristics.gd")
const AircraftRules = preload("res://scripts/edition_11/aircraft_rules.gd")
const RazorbackFireSupport = preload("res://scripts/edition_11/razorback_fire_support.gd")
const CanoptekTombCrawlers = preload("res://scripts/edition_11/canoptek_tomb_crawlers.gd")
const NecronDoomScythe = preload("res://scripts/edition_11/necron_doom_scythe.gd")
const WarHorde = preload("res://scripts/edition_11/war_horde.gd")
const OrksBatch1 = preload("res://scripts/edition_11/orks_batch1_abilities.gd")
const OrksBatch2 = preload("res://scripts/edition_11/orks_batch2_abilities.gd")
const OrksBatch3 = preload("res://scripts/edition_11/orks_batch3_abilities.gd")
const OrksBatch4 = preload("res://scripts/edition_11/orks_batch4_abilities.gd")
const OrksBatch56 = preload("res://scripts/edition_11/orks_batch5_6_abilities.gd")
const NecronConvergence = preload("res://scripts/edition_11/necron_convergence_of_dominion.gd")
const NecronOphydian = preload("res://scripts/edition_11/necron_ophydian_destroyers.gd")
const NecronSkorpekh = preload("res://scripts/edition_11/necron_skorpekh_destroyers.gd")
const ChaosKnightsRules = preload("res://scripts/edition_11/chaos_knights_rules.gd")
const ImperialKnightsRules = preload("res://scripts/edition_11/imperial_knights_rules.gd")
const VotannRules = preload("res://scripts/edition_11/votann_rules.gd")
const DrukhariRules = preload("res://scripts/edition_11/drukhari_rules.gd")
const EmperorsChildrenRules = preload("res://scripts/edition_11/emperors_children_rules.gd")
const GenestealerCultsRules = preload("res://scripts/edition_11/genestealer_cults_rules.gd")
const TyranidsRules = preload("res://scripts/edition_11/tyranids_rules.gd")
const StratagemEffects = preload("res://scripts/edition_11/stratagem_effects.gd")
const GreyKnightsRules = preload("res://scripts/edition_11/grey_knights_rules.gd")
const AdeptusCustodesRules = preload("res://scripts/edition_11/adeptus_custodes_rules.gd")
const CanoptekCourt = preload("res://scripts/edition_11/canoptek_court.gd")
const GreenTide = preload("res://scripts/edition_11/green_tide.gd")
const SpearheadAtArms = preload("res://scripts/edition_11/spearhead_at_arms.gd")
const FactionRegistry = preload("res://scripts/edition_11/faction_registry.gd")
const ModifierPipeline = preload("res://scripts/edition_11/modifier_pipeline.gd")
const EffectDescriptorEngine = preload("res://scripts/edition_11/effect_descriptor_engine.gd")

## Process-local modifier-source telemetry for the soak heatmap: distinct
## ModifierPipeline source_ids seen in breakdowns built this process.
## Never written into match state, so saves/hashes are unaffected; the
## soak runner resets it per match and snapshots around determinism
## branches.
static var _modifier_sources_seen: Dictionary = {}


static func reset_modifier_source_telemetry() -> void:
	_modifier_sources_seen = {}


static func modifier_source_telemetry() -> Array:
	var out: Array = _modifier_sources_seen.keys()
	out.sort()
	return out


static func snapshot_modifier_source_telemetry() -> Dictionary:
	return _modifier_sources_seen.duplicate()


static func restore_modifier_source_telemetry(snapshot: Dictionary) -> void:
	_modifier_sources_seen = snapshot.duplicate()


static func _record_modifier_sources(pipes: Array) -> void:
	for pipe_var: Variant in pipes:
		if not pipe_var is Dictionary:
			continue
		var pipe: Dictionary = pipe_var
		for entry_var: Variant in pipe.get("entries", []):
			if entry_var is Dictionary:
				var source_id := str((entry_var as Dictionary).get("source_id", ""))
				if not source_id.is_empty():
					_modifier_sources_seen[source_id] = true

static func _combine_rerolls(current: String, additional: String) -> String:
	if current == "all" or additional == "all": return "all"
	if current == "failed" or additional == "failed": return "failed"
	if current == "ones" or additional == "ones": return "ones"
	return current

static func vanguard_wound_reroll(state: Dictionary, squad: int, melee: bool) -> String:
	if not Capabilities.supported("vanguard-ambushers"): return "none"
	return _vanguard_wound_reroll(state, squad, melee)

static func _vanguard_wound_reroll(state: Dictionary, squad: int, melee: bool) -> String:
	if str(state.get("phase", "")) != ("fight" if melee else "shooting"): return "none"
	var doctrines: Dictionary = state.get("combat_doctrines", {})
	var owner := int(state.get("squads", {}).get(squad, {}).get("owner", -1))
	var phobos_shock := owner in [1, 2] and Doctrines.enabled(state) and Doctrines.has_detachment(state, owner, "phobos-shock-force") if owner in [1, 2] else str(doctrines.get("detachment", "")) == "phobos-shock-force"
	if not phobos_shock: return "none"
	var ambush_marks: Dictionary = doctrines.get("vanguard_ambushers", {})
	return "ones" if int(ambush_marks.get(squad, -1)) == int(state.get("turn", -2)) else "none"

static func _snap_shooting_attacker(state: Dictionary, squad: int) -> bool:
	return CoreReactions.overwatch_shooter(state, squad) or DetachmentStratagems.medusa_power_snap_shooting(state, squad)

static func _combine_wound_rerolls(current: String, additional: String) -> String:
	if current == "all" or additional == "all": return "all"
	var natural_two := current in ["ones_twos", "ones_twos_or_failed"] or additional in ["ones_twos", "ones_twos_or_failed"]
	var failed := current in ["failed", "ones_twos_or_failed"] or additional in ["failed", "ones_twos_or_failed"]
	if natural_two: return "ones_twos_or_failed" if failed else "ones_twos"
	if failed: return "failed"
	if current == "ones" or additional == "ones": return "ones"
	return current

static func _int_like(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and float(value) == floorf(float(value))

static func _has_declarative_trigger(context: Dictionary, trigger_name: String) -> bool:
	var outcomes: Variant = context.get("declarative_effects", [])
	if not outcomes is Array:
		return false
	for outcome_value: Variant in outcomes:
		if outcome_value is Dictionary:
			var outcome_dict: Dictionary = outcome_value
			if str(outcome_dict.get("trigger", "")) == trigger_name:
				return true
	return false

static func _declarative_sum(context: Dictionary, trigger_name: String) -> int:
	var total := 0
	for outcome: Variant in context.get("declarative_effects", []):
		if outcome is Dictionary and str(outcome.get("trigger", "")) == trigger_name and outcome.get("value", null) is int:
			total += int(outcome["value"])
	return total

static func _fill_pipe(pipe: Dictionary, context: Dictionary, trigger_name: String, final_delta: int, engine_label: String) -> Dictionary:
	var declarative_total := 0
	for outcome_value: Variant in context.get("declarative_effects", []):
		if not outcome_value is Dictionary:
			continue
		var outcome: Dictionary = outcome_value
		if str(outcome.get("trigger", "")) != trigger_name:
			continue
		var emitted := false
		var entries_value: Variant = outcome.get("entries", [])
		if entries_value is Array:
			for entry_value: Variant in entries_value:
				if not entry_value is Dictionary:
					continue
				var entry: Dictionary = entry_value
				var layer := int(entry.get("layer", ModifierPipeline.LAYER_ADD))
				var value: Variant = entry.get("value", outcome.get("value", 0))
				ModifierPipeline.add_entry(
					pipe,
					str(entry.get("source_id", outcome.get("source_id", ""))),
					str(entry.get("label", outcome.get("label", ""))),
					layer,
					value,
					str(entry.get("note", ""))
				)
				emitted = true
				if layer == ModifierPipeline.LAYER_ADD and value is int:
					declarative_total += int(value)
		if not emitted:
			var fallback_layer := ModifierPipeline.LAYER_ADD
			var fallback_value: Variant = outcome.get("value", 0)
			ModifierPipeline.add_entry(pipe, str(outcome.get("source_id", "")), str(outcome.get("label", "")), fallback_layer, fallback_value)
			if fallback_value is int:
				declarative_total += int(fallback_value)
	var residual := final_delta - declarative_total
	if residual != 0:
		ModifierPipeline.add_entry(pipe, "engine", engine_label, ModifierPipeline.LAYER_ADD, residual)
	elif declarative_total == 0 and final_delta != 0:
		ModifierPipeline.add_entry(pipe, "engine", engine_label, ModifierPipeline.LAYER_ADD, final_delta)
	return ModifierPipeline.evaluate(pipe)

## Resolves a weapon skill characteristic through the ModifierPipeline so a
## stratagem Set (11e §04 Set stage) applies before Add/Sub skill modifiers.
## With no Set active this is numerically identical to the legacy additive
## path (clamped 2..6); torrent/unskilled (non-positive) skills pass through.
## Returns {"value": skill, "pipe": evaluate-result or {}} — the pipe is only
## populated when a Set actually fired, keeping breakdowns parity-identical
## otherwise.
static func _resolve_skill_with_set(state: Dictionary, squad: int, melee: bool, base_skill: Variant, skill_modifier: int, ignore_skill_modifiers: bool) -> Dictionary:
	if not base_skill is int or int(base_skill) <= 0:
		return {"value": base_skill, "pipe": {}}
	var set_skill := StratagemEffects.set_weapon_skill(state, squad, melee) if melee else StratagemEffects.set_ballistic_skill(state, squad, melee)
	if set_skill <= 0:
		return {"value": WeaponCharacteristics.apply_skill_modifier(base_skill, skill_modifier, ignore_skill_modifiers), "pipe": {}}
	var pipe := ModifierPipeline.skill_pipe(int(base_skill))
	if not ignore_skill_modifiers:
		ModifierPipeline.add_entry(pipe, "stratagem-effects:set-skill", "Set %s (stratagem)" % ("WS" if melee else "BS"), ModifierPipeline.LAYER_SET, set_skill)
		if skill_modifier != 0:
			ModifierPipeline.add_entry(pipe, "engine", "Engine skill modifiers", ModifierPipeline.LAYER_ADD, -skill_modifier)
	var result := ModifierPipeline.evaluate(pipe)
	return {"value": result.final, "pipe": result}

## Builds the structured modifier breakdown consumed by golden masters and the
## combat preview UI. Numeric finals always mirror the context/profile the
## engine resolved, so attribution can never change outcomes.
static func _modifier_breakdown(context: Dictionary, profile: Dictionary, defense: Dictionary, base_weapon: Dictionary) -> Dictionary:
	var hit_final := clampi(int(context.get("hit_modifier", 0)), -1, 1)
	var wound_final := clampi(int(context.get("wound_modifier", 0)), -1, 1)
	var hit_pipe := ModifierPipeline.hit_pipe()
	_fill_pipe(hit_pipe, context, "hit_modifier", hit_final, "Engine hit modifiers")
	var wound_pipe := ModifierPipeline.wound_pipe()
	_fill_pipe(wound_pipe, context, "wound_modifier", wound_final, "Engine wound modifiers")
	var base_ap := int(base_weapon.get("ap", profile.get("ap", 0))) if _int_like(base_weapon.get("ap", profile.get("ap", 0))) else int(profile.get("ap", 0))
	var final_ap := int(profile.get("ap", base_ap))
	var ap_pipe := ModifierPipeline.ap_pipe(base_ap)
	_fill_pipe(ap_pipe, context, "ap_modifier", final_ap - base_ap, "Engine AP modifiers")
	var base_str := int(base_weapon.get("strength", profile.get("strength", 1))) if _int_like(base_weapon.get("strength", profile.get("strength", 1))) else 1
	var final_str := int(profile.get("strength", base_str)) if _int_like(profile.get("strength", base_str)) else base_str
	var str_pipe := ModifierPipeline.strength_pipe(base_str)
	if final_str - base_str != 0 or _has_declarative_trigger(context, "strength_modifier"):
		_fill_pipe(str_pipe, context, "strength_modifier", final_str - base_str, "Engine Strength modifiers")
	var strength_result := ModifierPipeline.evaluate(str_pipe)
	var damage_result: Dictionary
	if _int_like(base_weapon.get("damage", 1)) and _int_like(profile.get("damage", 1)):
		var base_dmg := int(base_weapon.get("damage", 1))
		var final_dmg := int(profile.get("damage", base_dmg))
		var dmg_pipe := ModifierPipeline.damage_pipe(base_dmg)
		if final_dmg - base_dmg != 0 or _has_declarative_trigger(context, "damage_modifier"):
			_fill_pipe(dmg_pipe, context, "damage_modifier", final_dmg - base_dmg, "Engine Damage modifiers")
		damage_result = ModifierPipeline.evaluate(dmg_pipe)
	else:
		damage_result = {"stat": "damage", "base": 1, "raw_delta": 0, "clamped_delta": 0, "final": profile.get("damage", 1), "clamped": false, "ignored": false, "entries": []}
	var save_target := int(defense.get("save_target", 7)) if not defense.is_empty() and _int_like(defense.get("save_target", 7)) else 7
	var invuln := int(defense.get("invulnerable_target", 0)) if not defense.is_empty() and _int_like(defense.get("invulnerable_target", 0)) else 0
	var needed := clampi(save_target - final_ap, 2, 7)
	if invuln > 0:
		needed = mini(needed, invuln)
	var keywords: Array[String] = []
	var profile_keywords: Variant = profile.get("keywords", {})
	if profile_keywords is Dictionary:
		for key: Variant in profile_keywords:
			if _keyword_active(profile_keywords[key]):
				keywords.append(str(key))
	_record_modifier_sources([hit_pipe, wound_pipe, ap_pipe, strength_result, damage_result])
	var breakdown := {
		"hit": _pipe_result(hit_pipe, "hit_roll"),
		"wound": _pipe_result(wound_pipe, "wound_roll"),
		"ap": ModifierPipeline.evaluate(ap_pipe),
		"strength": strength_result,
		"damage": damage_result,
		"save": {"stat": "save", "save_target": save_target, "invulnerable_target": invuln, "effective_needed": needed, "ap": final_ap, "cover": bool(context.get("benefit_of_cover", false))},
		"keywords": keywords,
		"rerolls": {"hit_reroll": str(context.get("hit_reroll", "none")), "wound_reroll": str(context.get("wound_reroll", "none"))},
		"declarative_effects": context.get("declarative_effects", []).duplicate(true) if context.get("declarative_effects", null) is Array else [],
	}
	# Skill Set attribution is opt-in evidence only: the key appears solely
	# when a stratagem Set fired, so default breakdowns keep exact parity.
	var skill_pipe_value: Variant = context.get("skill_pipe", null)
	if skill_pipe_value is Dictionary:
		var skill_pipe: Dictionary = skill_pipe_value
		if not skill_pipe.is_empty():
			breakdown["skill"] = skill_pipe.duplicate(true)
			_record_modifier_sources([skill_pipe])
	# Structured Plunging Fire adjudication (applies plus why not when it does
	# not) drives the dedicated preview/receipt chip and tooltip explanation.
	var plunging_value: Variant = context.get("plunging_fire_details", null)
	if plunging_value is Dictionary:
		var plunging_details: Dictionary = plunging_value
		if not plunging_details.is_empty():
			breakdown["plunging_fire"] = plunging_details.duplicate(true)
	return breakdown

static func _keyword_active(val: Variant) -> bool:
	if val == null:
		return false
	if val is bool:
		return val
	if val is int or val is float:
		return val > 0
	if val is String:
		return not val.strip_edges().is_empty()
	if val is Dictionary:
		return not val.is_empty()
	if val is Array:
		return not val.is_empty()
	return true

static func _pipe_result(pipe: Dictionary, _stat: String) -> Dictionary:
	return ModifierPipeline.evaluate(pipe)

static func _face_success_probability(target: int, modifier: int) -> float:
	var successes := 0
	for face in range(1, 7):
		if Attacks.successful_roll(face, target, modifier):
			successes += 1
	return float(successes) / 6.0

static func _reroll_adjusted_probability(base_probability: float, target: int, modifier: int, mode: String, anti_threshold: int = 0) -> float:
	if mode.is_empty() or mode == "none":
		return base_probability
	if mode == "all":
		return base_probability
	var eligible := 0.0
	for face in range(1, 7):
		var success := Attacks.successful_roll(face, target, modifier) or (anti_threshold > 0 and face >= anti_threshold)
		if mode == "ones" and face == 1:
			eligible += 1.0 / 6.0
		elif mode == "failed" and not success:
			eligible += 1.0 / 6.0
		elif mode in ["ones_twos", "ones_twos_or_failed"] and (face <= 2 or (mode == "ones_twos_or_failed" and not success)):
			eligible += 1.0 / 6.0
	return clampf(base_probability + eligible * base_probability, 0.0, 1.0)

static func _anti_threshold(weapon: Dictionary, context: Dictionary) -> int:
	var best := 0
	var keywords: Dictionary = weapon.get("keywords", {})
	var targets: Array = context.get("target_keywords", [])
	for anti_keyword: String in Attacks.ANTI_KEYWORDS:
		var threshold := int(keywords.get(anti_keyword, 0)) if _int_like(keywords.get(anti_keyword, 0)) else 0
		if threshold <= 0:
			continue
		if anti_keyword == "anti-non-monster-vehicle":
			if "MONSTER" in targets or "VEHICLE" in targets:
				continue
		elif anti_keyword.trim_prefix("anti-").to_upper() not in targets:
			continue
		best = threshold if best == 0 else mini(best, threshold)
	return best

static func _expected_damage_value(damage: Variant) -> float:
	var spec := Attacks.RandomStat.spec(damage)
	if not spec.get("error", "bad").is_empty():
		return 1.0
	return float(int(spec.get("minimum", 1)) + int(spec.get("maximum", 1))) / 2.0

static func _fnp_target(defense: Dictionary) -> int:
	var best := 0
	var prevention: Variant = defense.get("prevention", [])
	if prevention is Array:
		for rules: Variant in prevention:
			if not rules is Array:
				continue
			for rule: Variant in rules:
				if rule is Dictionary and rule.has("target"):
					var t := int(rule["target"])
					if t >= 2 and t <= 6 and (best == 0 or t < best):
						best = t
	return best

## Exact analytical preview for one declared attack. Returns target thresholds,
## the live modifier breakdown, and expected hits/wounds/damage. Never mutates state.
static func preview_breakdown(state: Dictionary, squad: int, target_squad: int, weapon_id: String = "", melee: bool = false, lethal: bool = true) -> Dictionary:
	var breaks := state.duplicate(true)
	var entries: Array = single_target(breaks, squad, target_squad, melee)
	var filtered: Array = []
	for entry: Variant in entries:
		if not entry is Dictionary:
			continue
		if not weapon_id.is_empty() and entry.has("weapon") and str(entry["weapon"]) != weapon_id:
			continue
		if not weapon_id.is_empty() and not entry.has("weapon"):
			continue
		filtered.append(entry)
	if filtered.is_empty():
		return {"error": "No attacking model can target that unit with the selected weapon."}
	var prepared := prepare(breaks, squad, melee, filtered, lethal)
	if not str(prepared.get("error", "missing")).is_empty():
		return {"error": str(prepared.get("error", "Attack preparation failed."))}
	var batch: Dictionary = {}
	for candidate: Variant in prepared.get("batches", []):
		if candidate is Dictionary and int(candidate.get("target", -1)) == target_squad:
			batch = candidate
			break
	if batch.is_empty():
		return {"error": "No attack pool was prepared for that target."}
	return _preview_from_batch(breaks, batch, melee)


## Analytical preview from an already-prepared batch (no re-preparation, no
## state mutation). Used by the UI presenter which already called prepare().
static func preview_from_batch(state: Dictionary, batch: Dictionary, melee: bool) -> Dictionary:
	return _preview_from_batch(state, batch, melee)


static func _preview_from_batch(state: Dictionary, batch: Dictionary, melee: bool) -> Dictionary:
	var target_squad := int(batch.get("target", -1))
	var weapon: Dictionary = batch["weapon"]
	var context: Dictionary = batch["context"]
	var defense := defender(state, target_squad, melee)
	if not str(defense.get("error", "")).is_empty():
		return {"error": str(defense["error"])}
	var attacks := int(weapon.get("attacks", 0))
	var keywords: Dictionary = weapon.get("keywords", {})
	var torrent := bool(keywords.get("torrent", false))
	var skill := int(weapon.get("skill", 0)) if _int_like(weapon.get("skill", 0)) else 0
	var hit_modifier := clampi(int(context.get("hit_modifier", 0)), -1, 1)
	var wound_modifier := clampi(int(context.get("wound_modifier", 0)), -1, 1)
	var raw_wound_target := Attacks.wound_target(int(weapon.get("strength", 1)), int(defense.get("toughness", 1)))
	var anti := _anti_threshold(weapon, context)
	var crit_threshold := int(context.get("critical_hit_threshold", 6))
	if anti > 0:
		crit_threshold = mini(crit_threshold, anti)
	var snap := bool(context.get("snap_shooting", false))
	var hit_target := 0
	var p_hit := 1.0
	if not torrent and not snap:
		hit_target = clampi(skill - hit_modifier, 2, 6)
		p_hit = _face_success_probability(skill, hit_modifier)
		var hit_mode := str(context.get("hit_reroll", "none"))
		if not context.get("indirect_fire", false):
			p_hit = _reroll_adjusted_probability(p_hit, skill, hit_modifier, hit_mode)
	elif snap:
		hit_target = int(context.get("snap_hit_threshold", 6))
		p_hit = clampf(float(7 - hit_target) / 6.0, 0.0, 1.0)
		if bool(context.get("successful_hits_are_critical", false)):
			crit_threshold = 2
	var p_crit := 0.0
	if not torrent:
		var crit_faces := 0
		for face in range(1, 7):
			var hit_ok := snap and face >= hit_target or (not snap and Attacks.successful_roll(face, skill, hit_modifier))
			if hit_ok and face >= crit_threshold:
				crit_faces += 1
		p_crit = float(crit_faces) / 6.0
	var sustained_per_crit := 0.0
	if keywords.has("sustained-hits"):
		var sustained_spec := Attacks.RandomStat.spec(keywords["sustained-hits"])
		if sustained_spec.get("error", "bad").is_empty():
			sustained_per_crit = float(int(sustained_spec["maximum"]))
	var use_lethal := bool(keywords.get("lethal-hits", false)) and bool(context.get("use_lethal_hits", true))
	var auto_wounds := float(attacks) * p_crit if use_lethal and not torrent else 0.0
	var expected_hits := float(attacks) * p_hit + float(attacks) * p_crit * sustained_per_crit
	if use_lethal and not torrent:
		expected_hits -= auto_wounds
	var normal_hits := expected_hits - auto_wounds
	var wound_target := clampi(raw_wound_target - wound_modifier, 2, 6)
	var p_wound := _face_success_probability(raw_wound_target, wound_modifier)
	if anti > 0:
		var anti_faces := 0
		for face in range(1, 7):
			if Attacks.successful_roll(face, raw_wound_target, wound_modifier) or face >= anti:
				anti_faces += 1
		p_wound = float(anti_faces) / 6.0
	var wound_mode := str(context.get("wound_reroll", "none"))
	if bool(context.get("free_wound_reroll", false)):
		wound_mode = "failed"
	elif bool(keywords.get("twin-linked", false)) and bool(context.get("use_twin_linked", true)) and wound_mode == "none":
		wound_mode = "failed"
	p_wound = _reroll_adjusted_probability(p_wound, raw_wound_target, wound_modifier, wound_mode, anti)
	var p_crit_wound := 0.0
	for face in range(1, 7):
		var wound_ok := Attacks.successful_roll(face, raw_wound_target, wound_modifier) or (anti > 0 and face >= anti)
		if wound_ok and (face == 6 or (anti > 0 and face >= anti) or bool(context.get("successful_wounds_are_critical", false))):
			p_crit_wound += 1.0 / 6.0
	var devastating := bool(keywords.get("devastating-wounds", false))
	var expected_devastating := normal_hits * p_crit_wound if devastating else 0.0
	var expected_wounds := auto_wounds + normal_hits * p_wound
	var save_target := int(defense.get("save_target", 7))
	var invuln := int(defense.get("invulnerable_target", 0))
	var ap := int(weapon.get("ap", 0))
	var saved_faces := 0
	for face in range(1, 7):
		if face != 1 and ((invuln > 0 and face >= invuln) or face + ap >= save_target):
			saved_faces += 1
	var p_fail_save := 1.0 - float(saved_faces) / 6.0
	var damage_each := _expected_damage_value(weapon.get("damage", 1))
	var expected_damage := (expected_wounds - expected_devastating) * p_fail_save * damage_each + expected_devastating * damage_each
	var breakdown: Dictionary = context.get("modifier_breakdown", {})
	if breakdown.is_empty():
		breakdown = _modifier_breakdown(context, weapon, defense, weapon)
	return {
		"error": "",
		"attacks": attacks,
		"hit_target": hit_target,
		"wound_target": wound_target,
		"save_target": save_target,
		"invulnerable_target": invuln,
		"fnp_target": _fnp_target(defense),
		"torrent": torrent,
		"critical_hit_threshold": crit_threshold,
		"expected_hits": expected_hits,
		"expected_wounds": expected_wounds,
		"expected_damage": expected_damage,
		"expected_devastating_wounds": expected_devastating,
		"modifier_breakdown": breakdown,
		"weapon": weapon,
		"context": context,
	}

static func _enhancement_weapon(state: Dictionary, model: int, profile: Dictionary, melee: bool) -> Dictionary:
	var melee_strength_ap_enhancement := MarineEnhancements.melee_strength_ap_enhancement_bearer(state, model)
	var paragon := melee and MarineEnhancements.spearpoint_paragon_bearer(state, model)
	var ancient_weapons := melee and MarineEnhancements.ancient_weapons_bearer(state, model)
	var champion_first_company := melee and MarineEnhancements.champion_of_first_company_applies_to_unit(state, model)
	var incendiary_animus := melee and MarineEnhancements.incendiary_animus_active(state, int(state.units[model].squad))
	var attack_bonus := MarineEnhancements.standard_melee_attack_bonus(state, int(state.units[model].squad))
	var master_forged: bool = not melee and MarineEnhancements.master_forged_firearms_bearer(state, model) and not bool(profile.get("keywords", {}).get("psychic", false))
	var honour: bool = not melee and MarineEnhancements.honour_of_vigilance_active(state, int(state.units[model].squad))
	var hunters_eye: bool = not melee and MarineEnhancements.hunters_eye_active(state, int(state.units[model].squad))
	var gunnery: bool = not melee and MarineEnhancements.gunnery_honours_active(state, int(state.units[model].squad))
	var target_augury_web := TargetAuguryWeb.active(state, model)
	if (melee and not melee_strength_ap_enhancement and not paragon and not ancient_weapons and not champion_first_company and not incendiary_animus and attack_bonus == 0 and not target_augury_web) or (not melee and not master_forged and not honour and not hunters_eye and not gunnery and not target_augury_web): return profile
	var result := profile.duplicate(true)
	if melee and melee_strength_ap_enhancement:
		var bonus := 2 if Doctrines.has_doctrine(state, int(state.units[model].squad), "assault") else 1
		result.strength = int(result.strength) + bonus
		result.ap = int(result.ap) - bonus
	if melee and paragon:
		var bonus := 2 if state.squads[int(state.units[model].squad)].get("charged", false) else 1
		result.strength = int(result.strength) + bonus
		result.ap = int(result.ap) - bonus
	if ancient_weapons:
		result.strength = int(result.strength) + 2
		result.ap = int(result.ap) - 1
	if champion_first_company: result.keywords["lethal-hits"] = true
	if target_augury_web: result.keywords["lethal-hits"] = true
	if incendiary_animus: result.strength = int(result.strength) + 1
	if melee and attack_bonus > 0: result.attacks = RandomStat.add_bonus(result.attacks, attack_bonus)
	if master_forged:
		result.attacks = RandomStat.add_bonus(result.attacks, 1)
		result.strength = int(result.strength) + 1
		result.ap = int(result.ap) - 1
		result.damage = RandomStat.add_bonus(result.damage, 1)
	if honour: result.keywords["lethal-hits"] = true
	if hunters_eye:
		result.keywords["ignores-cover"] = true
		result.keywords["sustained-hits"] = maxi(int(result.keywords.get("sustained-hits", 0)), 1)
	if gunnery: result.keywords["heavy"] = true
	return result

static func _weapon_targets_one_unit(state: Dictionary, entries: Array, model: int, weapon_id: String, target: int, melee: bool) -> bool:
	for row: Variant in entries:
		if not row is Dictionary or row.get("model", -1) != model: continue
		var selected := Equipment.select(state, model, melee, str(row.get("weapon", "")), str(row.get("profile", "")))
		if selected.has("error") or selected.weapon != weapon_id: continue
		if row.get("target", -1) != target: return false
	return true

static func legal_targets(state: Dictionary, model: int, melee: bool, weapon_id: String = "", profile_id: String = "", indirect_shooting: bool = false, point_blank_preview: bool = false, only_target: int = -1) -> Array[int]:
	var result: Array[int] = []
	if not state.units.has(model) or state.units[model].wounds <= 0 or not state.units[model].get("on_battlefield", true): return result
	var unit: Dictionary = state.units[model]
	var choice := Equipment.select(state, model, melee, weapon_id, profile_id)
	if choice.has("error"): return result
	if choice.stats.get("keywords", {}).get("one-shot", false) and state.units[model].get("one_shot_weapons_used", {}).get(choice.weapon, false): return result
	var selected_weapon := _enhancement_weapon(state, model, Doctrines.weapon(state, unit.squad, choice.stats, melee), melee)
	var weapon: Dictionary = DetachmentStratagems.weapon(state, unit.squad, selected_weapon, selected_weapon, melee)
	var preview_point_blank := bool(state.get("_point_blank_legality_preview", false)) or point_blank_preview
	var siege_shield_profile := profile_id == "siege-shield-close-quarters"
	if not melee and preview_point_blank and not weapon.keywords.get("blast", false):
		weapon = weapon.duplicate(true)
		weapon.keywords["close-quarters"] = true
	var engaged_shooter := Queue.engaged(state, unit.squad)
	var heavy_model := Traits.heavy_model(unit)
	if siege_shield_profile and (melee or UnitAbilities.identity(unit) != "vindicator" or not UnitAbilities.has(state, int(unit.squad), "siege-shield") or not _is_owners_shooting_phase(state, int(unit.squad)) or not engaged_shooter): return result
	if not melee and engaged_shooter and (state.squads[unit.squad].advanced or (not heavy_model and not weapon.keywords.get("close-quarters", false))): return result
	var squads_map: Dictionary = state.squads
	var target_list: Array = [only_target] if only_target >= 0 else squads_map.keys()
	for target_value: Variant in target_list:
		var target := int(target_value)
		if not squads_map.has(target): continue
		if state.squads[target].owner == unit.owner or Geometry.alive(state, target).is_empty(): continue
		if not melee and EmperorsChildrenRules.thrill_seekers_target_blocked(state, unit.squad, target, state.phase): continue
		if GenestealerCultsRules.coordinated_trap_target_blocked(state, unit.squad, target): continue
		if FactionRegistry.hook_target_blocked(state, unit.squad, target, melee, str(state.get("phase", ""))): continue
		if melee and not AircraftRules.may_fight_in_melee(state, int(unit.squad), target): continue
		if _snap_shooting_attacker(state, unit.squad) and (MarineEnhancements.blocks_snap_shooting(state, target) or GenestealerCultsRules.blocks_snap_shooting(state, target)): continue
		var target_weapon := UnitAbilities.weapon(state, model, target, weapon, melee)
		if not melee and state.squads[unit.squad].advanced and not target_weapon.keywords.get("assault", false): continue
		if not Traits.hunter_error(weapon, Traits.target_keywords(state, target)).is_empty(): continue
		if melee:
			if within_engagement_of_squad(state, model, target): result.append(target)
		else:
			if not ranged_elevation_error(state, model, target).is_empty(): continue
			var target_engaged := Queue.engaged(state, target)
			var target_engaged_with_hammerfall := Fortifications.target_engaged_only_with_hammerfall_fortifications(state, target, int(unit.get("owner", -1)))
			var target_engaged_with_convergence := NecronConvergence.fortification_ranged_exception(state, target, int(unit.get("owner", -1)))
			if siege_shield_profile and _vindicator_target_engaged_by_other_friendly(state, int(unit.squad), target): continue
			if target_engaged and target_weapon.keywords.get("blast", false): continue
			if engaged_shooter:
				var engaged_with_target := engaged_with(state, unit.squad, target)
				var target_engaged_monster_vehicle := target_engaged and Traits.heavy_unit(state, target) and _is_owners_shooting_phase(state, unit.squad)
				if not engaged_with_target and (not heavy_model or (target_engaged and not target_engaged_monster_vehicle)): continue
			elif target_engaged and not target_engaged_with_hammerfall and not target_engaged_with_convergence and (not Traits.heavy_unit(state, target) or not _is_owners_shooting_phase(state, unit.squad)):
				continue
			var sight := Terrain.targeting(state, model, target)
			if (not sight.visible and not (indirect_shooting and target_weapon.keywords.get("indirect-fire", false))) or sight.distance > float(target_weapon.range_inches): continue
			var lone_operative_blocked := false
			for target_model: int in Geometry.alive(state, target):
				var lone_operative_range := UnitAbilities.lone_operative_range(state, target_model)
				if lone_operative_range > 0.0 and sight.distance > lone_operative_range + 0.001: lone_operative_blocked = true
			if lone_operative_blocked: continue
			var reactive_target := DetachmentStratagems.reactive_shooting_target(state, unit.squad)
			if reactive_target >= 0 and target != reactive_target: continue
			var hyperspace_window: Dictionary = state.get("unit_abilities", {}).get("window", {})
			if str(hyperspace_window.get("kind", "")) == "hyperspace-hunters" and int(hyperspace_window.get("active_squad", -1)) == int(unit.squad) and target != int(hyperspace_window.get("arrived_squad", -1)): continue
			if str(hyperspace_window.get("kind", "")) == "multi-threat-eliminator" and int(hyperspace_window.get("active_squad", -1)) == int(unit.squad) and target != int(hyperspace_window.get("attacker", -1)): continue
			if CoreReactions.overwatch_shooter(state, unit.squad) and sight.distance > 24.001: continue
			result.append(target)
	return result

static func _datasheet_weapon(state: Dictionary, model: int, target: int, weapon: Dictionary, melee: bool, weapon_id: String, profile_id: String, indirect_shooting: bool) -> Dictionary:
	var result := UnitAbilities.weapon(state, model, target, weapon, melee)
	if not state.get("units", {}).has(model) or UnitAbilities.identity(state.units[model]) != "indomitor-kill-team": return result
	var squad := int(state.units[model].get("squad", -1))
	if not UnitAbilities.has(state, squad, "indomitor-doctrines"): return result
	var bonus_applies := false
	if melee:
		bonus_applies = bool(state.get("squads", {}).get(squad, {}).get("charged", false))
	else:
		var eligible_targets := legal_targets(state, model, false, weapon_id, profile_id, indirect_shooting)
		if target not in eligible_targets: return result
		var closest_distance := INF
		for eligible_target: int in eligible_targets:
			closest_distance = minf(closest_distance, Geometry.distance_to_target(state, state.units[model], eligible_target))
		bonus_applies = Geometry.distance_to_target(state, state.units[model], target) <= closest_distance + Geometry.EPSILON
	if bonus_applies:
		result = result.duplicate(true)
		result.strength = int(result.strength) + 1
	return result

static func engaged_with(state: Dictionary, squad: int, target: int) -> bool:
	for model: int in Geometry.alive(state, squad):
		if within_engagement_of_squad(state, model, target): return true
	return false

static func _vindicator_target_engaged_by_other_friendly(state: Dictionary, squad: int, target: int) -> bool:
	if not state.get("squads", {}).has(squad) or not state.get("squads", {}).has(target): return false
	var owner := int(state.squads[squad].get("owner", -1))
	for other: int in state.squads:
		if other == squad or int(state.squads[other].get("owner", -2)) != owner: continue
		if engaged_with(state, other, target): return true
	return false

static func _is_owners_shooting_phase(state: Dictionary, squad: int) -> bool:
	if not state.get("squads", {}).has(squad): return false
	return str(state.get("phase", "")) == "shooting" and int(state.get("active", -1)) == int(state.squads[squad].get("owner", -2))

static func within_engagement_of_squad(state: Dictionary, model: int, target: int) -> bool:
	if not state.units.has(model): return false
	for enemy: int in Geometry.alive(state, target):
		if Geometry.within_engagement(state.units[model], state.units[enemy]): return true
	return false

static func ranged_elevation_error(state: Dictionary, model: int, target: int) -> String:
	if not state.units.has(model): return "Select a living attacking model."
	var firing_model: Dictionary = state.units[model]
	var firing_elevation := float(firing_model.get("elevation", 0.0))
	if absf(firing_elevation) > Terrain.EPSILON and Terrain.surface_at(state, firing_model, firing_model.position, firing_elevation).is_empty():
		return "Ranged attacks require the firing model to occupy a supported ground or terrain surface."
	for target_model: int in Geometry.alive(state, target):
		var target_unit: Dictionary = state.units[target_model]
		var target_elevation := float(target_unit.get("elevation", 0.0))
		if absf(target_elevation) > Terrain.EPSILON and Terrain.surface_at(state, target_unit, target_unit.position, target_elevation).is_empty():
			return "Ranged attacks require every elevated target model to occupy a supported ground or terrain surface."
	return ""

static func single_target(state: Dictionary, squad: int, target: int, melee: bool, point_blank_preview: bool = false) -> Array:
	var entries: Array = []
	for model: int in Geometry.alive(state, squad):
		if melee and Equipment.explicit_loadout(state, model, true):
			var ordinary := false
			var used: Array[String] = []
			for option: Dictionary in Equipment.choices(state, model, true):
				if option.weapon in used or target not in legal_targets(state, model, true, option.weapon, option.profile): continue
				var extra := Traits.extra(option.stats)
				if not extra and ordinary: continue
				used.append(option.weapon)
				if not extra: ordinary = true
				entries.append({"model": model, "target": target, "weapon": option.weapon, "profile": option.profile, "amount": UnitAbilities.melee_attack_count(state, model, option.stats)})
			continue
		if target in legal_targets(state, model, melee, "", "", false, point_blank_preview, target):
			var attacks: Variant = Equipment.select(state, model, melee).stats.attacks
			entries.append({"model": model, "target": target, "amount": UnitAbilities.melee_attack_count(state, model, Equipment.select(state, model, true).stats) if melee else 1})
	return entries

static func defender(state: Dictionary, target: int, melee: bool = false) -> Dictionary:
	return Groups.defender(state, target, melee)

static func _cached_defender(state: Dictionary, target: int, melee: bool, cache: Dictionary) -> Dictionary:
	var key := "%d:%s" % [target, melee]
	if not cache.has(key):
		cache[key] = defender(state, target, melee)
	return cache[key]

static func prepare(state: Dictionary, squad: int, melee: bool, entries: Array, lethal: bool, hail_target: int = -1, indirect_shooting: bool = false) -> Dictionary:
	var optics := UnitAbilities.Detection.selection(state)
	if not melee and not optics.is_empty() and optics.squad != squad: return {"error": "Finish the selected Eliminator shooting or cancel its selection first."}
	if not melee and _snap_shooting_attacker(state, squad):
		for row: Variant in entries:
			if row is Dictionary and row.get("target") is int and state.get("squads", {}).has(int(row.target)) and MarineEnhancements.blocks_snap_shooting(state, int(row.target)):
				return {"error": "%s prevents Snap Shooting against this unit." % MarineEnhancements.snap_shooting_block_name(state, int(row.target))}
	if MarineEnhancements.venator_omni_auspex_active(state, squad): return _prepare_equipped(state, squad, melee, entries, lethal, hail_target, indirect_shooting)
	if melee:
		for model: int in Geometry.alive(state, squad):
			if MarineEnhancements.melee_strength_ap_enhancement_bearer(state, model) or MarineEnhancements.spearpoint_paragon_bearer(state, model) or MarineEnhancements.incendiary_animus_active(state, squad) or MarineEnhancements.standard_melee_attack_bonus(state, squad) > 0: return _prepare_equipped(state, squad, melee, entries, lethal, hail_target, indirect_shooting)
	else:
		if MarineEnhancements.active(state, squad, MarineEnhancements.MASTER_FORGED_FIREARMS) or MarineEnhancements.honour_of_vigilance_active(state, squad) or MarineEnhancements.hunters_eye_active(state, squad) or MarineEnhancements.veteran_of_behemoth_active(state, squad): return _prepare_equipped(state, squad, melee, entries, lethal, hail_target, indirect_shooting)
	for model: int in Geometry.alive(state, squad):
		if TargetAuguryWeb.active(state, model): return _prepare_equipped(state, squad, melee, entries, lethal, hail_target, indirect_shooting)
	if UnitAbilities.enabled(state) or DrukhariRules.enabled(state) or EmperorsChildrenRules.enabled(state) or GenestealerCultsRules.enabled(state) or GreyKnightsRules.enabled(state) or AdeptusCustodesRules.enabled(state) or FactionRegistry.any_rules_module_enabled(state): return _prepare_equipped(state, squad, melee, entries, lethal, hail_target, indirect_shooting)
	if Doctrines.has_detachment(state, int(state.squads[squad].get("owner", -1)), "ironstorm-spearhead"): return _prepare_equipped(state, squad, melee, entries, lethal, hail_target, indirect_shooting)
	var ability_error := Hail.choice_error(state, squad, hail_target, melee)
	if not ability_error.is_empty(): return {"error": ability_error}
	if hail_target != -1:
		var prepared := _prepare_equipped(state, squad, melee, entries, lethal, hail_target, indirect_shooting)
		if prepared.error.is_empty(): prepared.hail_of_bolts = {"implementation": Hail.ID, "target": hail_target}
		return prepared
	if not melee:
		if Queue.engaged(state, squad): return _prepare_equipped(state, squad, false, entries, lethal)
		for row: Variant in entries:
			if row is Dictionary and row.get("target") is int and state.squads.has(row.target) and Queue.engaged(state, row.target): return _prepare_equipped(state, squad, false, entries, lethal)
	var primary: Dictionary = state.squads[squad].melee_weapon if melee else state.squads[squad].weapon
	if primary.keywords.get("precision", false): return _prepare_equipped(state, squad, melee, entries, lethal)
	if melee and primary.attacks is String: return _prepare_equipped(state, squad, melee, entries, lethal)
	if primary.keywords.has("hunter") or primary.keywords.get("extra-attacks", false): return _prepare_equipped(state, squad, melee, entries, lethal)
	if not melee and Attacks.RandomStat.random(state.squads[squad].weapon.attacks): return _prepare_equipped(state, squad, melee, entries, lethal)
	for model: int in Geometry.alive(state, squad):
		if Equipment.explicit_loadout(state, model, melee): return _prepare_equipped(state, squad, melee, entries, lethal)
	for entry: Variant in entries:
		if entry is Dictionary and entry.has("weapon"): return _prepare_equipped(state, squad, melee, entries, lethal)
	return _prepare_legacy(state, squad, melee, entries, lethal)

static func _prepare_equipped(state: Dictionary, squad: int, melee: bool, entries: Array, lethal: bool, hail_target: int = -1, indirect_shooting: bool = false) -> Dictionary:
	if entries.is_empty() or entries.size() > 256: return {"error": "Declare between 1 and 256 attack assignments."}
	if not melee:
		for model: int in Geometry.alive(state, squad):
			if FiringDeck.model_limit(state, model) <= 0: continue
			var firing_deck_error := FiringDeck.validate_assignments(state, model, entries)
			if not firing_deck_error.is_empty(): return {"error": firing_deck_error}
	if CoreReactions.overwatch_shooter(state, squad):
		if melee: return {"error": "Fire Overwatch is a ranged attack."}
		var seen: Dictionary = {}
		for row: Variant in entries:
			if row is Dictionary and row.get("target") is int: seen[row.target] = true
		if seen.size() != 1: return {"error": "Overwatch can target only one visible enemy unit."}
	if indirect_shooting and (melee or state.phase != "shooting" or CoreReactions.overwatch_shooter(state, squad) or Queue.engaged(state, squad) or state.squads[squad].advanced or not _has_indirect_fire(state, squad)):
		return {"error": "Indirect Shooting requires an unengaged unit that did not Advance and has an Indirect Fire weapon."}
	var selected: Dictionary = {}
	var totals: Dictionary = {}
	var pairs: Dictionary = {}
	var batches: Dictionary = {}
	var order: Array[int] = []
	var sidearms: Dictionary = {}
	var ordinary_weapons: Dictionary = {}
	var hazardous_slots: Dictionary = {}
	var indirect_assignments := 0
	var defender_cache: Dictionary = {}
	for row: Variant in entries:
		if not row is Dictionary or row.size() not in [3, 5]: return {"error": "Invalid equipped attack assignment."}
		for key in ["model", "target", "amount"]:
			if not row.get(key) is int: return {"error": "Attack IDs and amounts must be integers."}
		if row.size() == 5 and (not row.get("weapon") is String or not row.get("profile") is String or row.weapon.is_empty() or row.profile.is_empty()): return {"error": "Select weapon and profile IDs, not client weapon stats."}
		var model: int = row.model
		if not state.units.has(model) or state.units[model].wounds <= 0 or state.units[model].squad != squad: return {"error": "Assign only living models in this unit."}
		var walking_fortress := not melee and Doctrines.walking_fortress(state, squad)
		var choice := Equipment.select(state, model, melee, row.get("weapon", ""), row.get("profile", ""))
		if choice.has("error"): return choice
		var vindicator_siege_shield := not melee and UnitAbilities.has(state, squad, "siege-shield") and _is_owners_shooting_phase(state, squad) and Queue.engaged(state, squad) and engaged_with(state, squad, row.target)
		if choice.stats.get("keywords", {}).get("one-shot", false) and state.units[model].get("one_shot_weapons_used", {}).get(choice.weapon, false): return {"error": "This model has already fired that One Shot weapon this battle."}
		var weapon: Dictionary = _enhancement_weapon(state, model, Doctrines.weapon(state, squad, choice.stats, melee), melee)
		var sight: Dictionary = {}
		if not state.squads.has(row.target) or state.squads[row.target].owner == state.squads[squad].owner or Geometry.alive(state, row.target).is_empty(): return {"error": "Select a living enemy target unit."}
		if not melee:
			var elevation_error := ranged_elevation_error(state, model, row.target)
			if not elevation_error.is_empty(): return {"error": elevation_error}
			sight = Terrain.targeting(state, model, row.target)
		var raw_context := {"weapon_count": 1, "distance_inches": 0.0, "heavy_eligible": false, "target_model_count": Geometry.alive(state, row.target).size(), "target_engaged": Queue.engaged(state, row.target), "single_target_for_cleave": _weapon_targets_one_unit(state, entries, model, choice.weapon, row.target, melee)}
		var target_keywords: Array[String] = Traits.target_keywords(state, row.target)
		raw_context.target_keywords = target_keywords
		var raw_error := Attacks._validate(weapon, _cached_defender(state, row.target, melee, defender_cache), raw_context)
		if not raw_error.is_empty(): return {"error": raw_error}
		var random_melee: bool = melee and Attacks.RandomStat.random(weapon.attacks)
		if not melee and not Traits.heavy_model(state.units[model]):
			var sidearm: bool = weapon.keywords.get("close-quarters", false)
			if sidearms.has(model) and sidearms[model] != sidearm: return {"error": "Select Close-quarters weapons or other ranged weapons for this model, not both."}
			sidearms[model] = sidearm
		if not melee and Traits.extra(weapon): return {"error": "Extra Attacks is a melee weapon selection rule."}
		if melee and not Traits.extra(weapon):
			if ordinary_weapons.has(model) and ordinary_weapons[model] != choice.weapon: return {"error": "Select only one ordinary melee weapon for each model, plus its Extra Attacks weapons."}
			ordinary_weapons[model] = choice.weapon
		var slot := "%d:%s" % [model, choice.weapon]
		if selected.has(slot) and (selected[slot].weapon != choice.weapon or selected[slot].profile != choice.profile): return {"error": "Select only one profile for each weapon instance."}
		selected[slot] = choice
		if row.amount <= 0 or row.amount > 1000: return {"error": "Assign a positive attack amount."}
		var pair := "%s:%d" % [slot, row.target]
		if pairs.has(pair): return {"error": "Combine duplicate assignments."}
		pairs[pair] = true
		totals[slot] = int(totals.get(slot, 0)) + row.amount
		if random_melee and (row.amount != 1 or totals[slot] != 1): return {"error": "A random-A melee weapon currently assigns one whole weapon to one target; split declarations are unavailable."}
		if not melee and totals[slot] != 1: return {"error": "Each ranged weapon instance has one target."}
		if row.target not in legal_targets(state, model, melee, choice.weapon, choice.profile, indirect_shooting, false, row.target): return {"error": "Selected profile cannot target this unit (range, visibility, engagement or Advance)."}
		var context := {"weapon_count": 1, "use_lethal_hits": lethal, "benefit_of_cover": false, "hit_modifier": Awakened.hit_bonus(state, squad) + AncientFury.hit_bonus(state, squad), "attack_sources": [], "target_keywords": target_keywords.duplicate(), "target_model_count": raw_context.target_model_count, "target_engaged": raw_context.target_engaged, "target_visible": bool(sight.get("visible", false)) if not melee else true}
		context.martial_paragon = MarineEnhancements.martial_paragon_active(state, squad)
		var armoured_wrath := DetachmentStratagems.armoured_wrath_context(state, squad)
		if not armoured_wrath.is_empty():
			context.armoured_wrath = true
			context.armoured_wrath_full = bool(armoured_wrath.get("full_rerolls", false))
		context.nightforged_attack_count = UnitAbilities.enabled(state) and RandomStat.random(weapon.attacks) and MarineEnhancements.active(state, squad, MarineEnhancements.NIGHTFORGED_BATTERY)
		context.hit_modifier += DetachmentStratagems.suppression_hit_modifier(state, squad)
		context.hit_modifier += ChapterStratagems.hit_modifier(state, squad)
		context.hit_modifier += StratagemEffects.hit_modifier(state, squad, melee)
		context.hit_modifier += StratagemEffects.hit_modifier_against(state, row.target)
		context.merge(Oath.context(state, squad, row.target), true)
		if RazorbackFireSupport.applies_to_attack(state, squad, row.target):
			context.free_wound_reroll = true
			context.free_wound_reroll_source = "Fire Support"
		if not melee and TransportRules.datasheet_has_ability(state, model, "Power of the Machine Spirit"):
			context.machine_spirit_power = true
			context.machine_spirit_source = "Power of the Machine Spirit"
		elif not melee and Doctrines.ironstorm_auto_targeters(state, model):
			context.machine_spirit_power = true
			context.machine_spirit_source = "Ironstorm Auto-targeters"
		if not melee and UnitAbilities.has(state, squad, "executioner") and not Morale.below_half_strength(state, row.target): context.hit_modifier += 1
		if CoreReactions.overwatch_shooter(state, squad):
			context.snap_shooting = true
			context.hit_reroll = "none"
			if UnitAbilities.has(state, squad, "sentinel-protocols"):
				context.snap_hit_threshold = 4
			if UnitAbilities.has(state, squad, "sentinel-construct"):
				context.snap_hit_threshold = 5
			if UnitAbilities.has(state, squad, "inescapable-death"):
				context.snap_hit_threshold = 2
			var lov_overwatch := VotannRules.overwatch_hit_threshold(state, squad)
			if lov_overwatch > 0:
				context.snap_hit_threshold = lov_overwatch
		context.hit_modifier += UnitAbilities.hit_bonus(state, squad, row.target, melee, model, weapon)
		if melee:
			context.hit_modifier += OrksBatch1.melee_hit_bonus(state, squad)
		else:
			context.hit_modifier += OrksBatch1.ranged_hit_bonus(state, squad, model)
		context.hit_modifier += OrksBatch2.hit_bonus(state, squad, melee)
		context.hit_modifier += OrksBatch3.prophet_melee_bonus(state, squad, melee)
		context.hit_modifier += OrksBatch4.covered_in_squigs_penalty(state, squad)
		context.hit_modifier += OrksBatch4.spiteful_power_trip_hit_bonus(state, squad, row.target)
		context.hit_modifier += OrksBatch56.strafing_run_hit_bonus(state, squad, row.target, melee)
		var ork_reroll := OrksBatch56.hit_reroll_ones(state, squad, melee)
		if ork_reroll != "none" and not context.get("snap_shooting", false) and not context.get("indirect_fire", false):
			context.hit_reroll = _combine_rerolls(str(context.get("hit_reroll", "none")), ork_reroll)
		if OrksBatch3.super_runts_bonus(state, squad, str(weapon.get("name", ""))):
			context.hit_modifier += 1
		var big_dey_reroll := OrksBatch3.da_bigger_dey_iz_reroll(state, squad, row.target, melee)
		if big_dey_reroll != "none":
			context.wound_reroll = _combine_wound_rerolls(str(context.get("wound_reroll", "none")), big_dey_reroll)
		context.hit_modifier += ChaosKnightsRules.hit_bonus(state, squad, row.target)
		context.hit_modifier += ImperialKnightsRules.hit_bonus(state, squad, row.target, melee)
		context.hit_modifier += VotannRules.hit_bonus(state, squad, model, row.target, melee)
		context.hit_modifier += DrukhariRules.hit_bonus(state, squad, model, row.target, melee) + EmperorsChildrenRules.hit_bonus(state, squad, model, row.target, melee) + GenestealerCultsRules.hit_bonus(state, squad, model, row.target, melee) + GreyKnightsRules.hit_bonus(state, squad, model, row.target, melee) + GreyKnightsRules.defender_hit_modifier(state, row.target, melee) + AdeptusCustodesRules.defender_hit_modifier(state, row.target, melee) + FactionRegistry.hook_hit_bonus(state, squad, model, row.target, melee) + FactionRegistry.hook_defender_hit_modifier(state, row.target, melee)
		if not melee and (ChaosKnightsRules.unit_has_stealth(state, row.target) or ImperialKnightsRules.unit_has_stealth(state, row.target) or DrukhariRules.unit_has_stealth(state, row.target) or GreyKnightsRules.unit_has_stealth(state, row.target) or FactionRegistry.hook_unit_has_stealth(state, row.target)):
			context.hit_modifier -= 1
		if ChaosKnightsRules.hit_reroll_ones_from_aura(state, squad, melee) and not context.get("snap_shooting", false) and not context.get("indirect_fire", false):
			context.hit_reroll = _combine_rerolls(str(context.get("hit_reroll", "none")), "ones")
		var ik_hit_reroll := ImperialKnightsRules.hit_reroll(state, squad, melee)
		if ik_hit_reroll != "none" and not context.get("snap_shooting", false) and not context.get("indirect_fire", false):
			context.hit_reroll = _combine_rerolls(str(context.get("hit_reroll", "none")), ik_hit_reroll)
		if SpearheadAtArms.armiger_has_bonded_enhancement(state, squad, "mentors-pride") and not context.get("snap_shooting", false) and not context.get("indirect_fire", false):
			context.hit_reroll = _combine_rerolls(str(context.get("hit_reroll", "none")), "ones")
		var cc_hit_reroll := "" if EffectDescriptorEngine.is_authoritative("canoptek-hit-reroll") or EffectDescriptorEngine.is_authoritative("canoptek-hit-reroll-full") else CanoptekCourt.hit_reroll_mode(state, squad)
		if not cc_hit_reroll.is_empty() and not context.get("snap_shooting", false) and not context.get("indirect_fire", false):
			context.hit_reroll = _combine_rerolls(str(context.get("hit_reroll", "none")), cc_hit_reroll)
		var lov_hit_reroll := VotannRules.hit_reroll(state, squad, model, row.target, melee)
		if lov_hit_reroll != "none" and not context.get("snap_shooting", false) and not context.get("indirect_fire", false):
			context.hit_reroll = _combine_rerolls(str(context.get("hit_reroll", "none")), lov_hit_reroll)
		var dru_hit_reroll := DrukhariRules.hit_reroll(state, squad, model, row.target, melee, weapon.get("keywords", {}))
		var ec_hit_reroll := EmperorsChildrenRules.hit_reroll(state, squad, model, row.target, melee, weapon.get("keywords", {}))
		var gsc_hit_reroll := GenestealerCultsRules.hit_reroll(state, squad, model, row.target, melee, weapon.get("keywords", {}))
		var gk_hit_reroll := GreyKnightsRules.hit_reroll(state, squad, model, row.target, melee, weapon.get("keywords", {}))
		var ac_hit_reroll := AdeptusCustodesRules.hit_reroll(state, squad, model, row.target, melee, weapon.get("keywords", {}))
		var reg_hit_reroll := FactionRegistry.hook_hit_reroll(state, squad, model, row.target, melee, weapon.get("keywords", {}))
		var chapter_hit_reroll := ChapterStratagems.hit_reroll(state, squad)
		if chapter_hit_reroll != "none" and not context.get("snap_shooting", false) and not context.get("indirect_fire", false):
			context.hit_reroll = _combine_rerolls(str(context.get("hit_reroll", "none")), chapter_hit_reroll)
		if ec_hit_reroll != "none" and dru_hit_reroll == "none": dru_hit_reroll = ec_hit_reroll
		if gsc_hit_reroll != "none": dru_hit_reroll = _combine_rerolls(dru_hit_reroll, gsc_hit_reroll)
		if gk_hit_reroll != "none": dru_hit_reroll = _combine_rerolls(dru_hit_reroll, gk_hit_reroll)
		if ac_hit_reroll != "none": dru_hit_reroll = _combine_rerolls(dru_hit_reroll, ac_hit_reroll)
		if reg_hit_reroll != "none": dru_hit_reroll = _combine_rerolls(dru_hit_reroll, reg_hit_reroll)
		if dru_hit_reroll != "none" and not context.get("snap_shooting", false) and not context.get("indirect_fire", false):
			context.hit_reroll = _combine_rerolls(str(context.get("hit_reroll", "none")), dru_hit_reroll)
		var ck_wound_reroll := ChaosKnightsRules.wound_reroll(state, squad, row.target)
		if ck_wound_reroll != "none":
			context.wound_reroll = _combine_wound_rerolls(str(context.get("wound_reroll", "none")), ck_wound_reroll)
		var ik_wound_reroll := ImperialKnightsRules.wound_reroll(state, squad, row.target)
		if ik_wound_reroll != "none":
			context.wound_reroll = _combine_wound_rerolls(str(context.get("wound_reroll", "none")), ik_wound_reroll)
		if CanoptekCourt.hyperphasic_fulcrum_wound_reroll_ones(state, squad):
			context.wound_reroll = _combine_wound_rerolls(str(context.get("wound_reroll", "none")), "ones")
		var lov_wound_reroll := VotannRules.wound_reroll(state, squad, str(row.get("weapon", "")), melee, model, row.target)
		if lov_wound_reroll != "none":
			context.wound_reroll = _combine_wound_rerolls(str(context.get("wound_reroll", "none")), lov_wound_reroll)
		var dru_wound_reroll := DrukhariRules.wound_reroll(state, squad, model, row.target, melee)
		var ec_wound_reroll := EmperorsChildrenRules.wound_reroll(state, squad, model, row.target, melee)
		var gsc_wound_reroll := GenestealerCultsRules.wound_reroll(state, squad, model, row.target, melee)
		var gk_wound_reroll := GreyKnightsRules.wound_reroll(state, squad, model, row.target, melee)
		var ac_wound_reroll := AdeptusCustodesRules.wound_reroll(state, squad, model, row.target, melee)
		var reg_wound_reroll := FactionRegistry.hook_wound_reroll(state, squad, model, row.target, melee)
		var chapter_wound_reroll := ChapterStratagems.wound_reroll(state, squad)
		if chapter_wound_reroll != "none":
			context.wound_reroll = _combine_wound_rerolls(str(context.get("wound_reroll", "none")), chapter_wound_reroll)
		if ec_wound_reroll != "none" and dru_wound_reroll == "none": dru_wound_reroll = ec_wound_reroll
		if gsc_wound_reroll != "none": dru_wound_reroll = _combine_wound_rerolls(dru_wound_reroll, gsc_wound_reroll)
		if gk_wound_reroll != "none": dru_wound_reroll = _combine_wound_rerolls(dru_wound_reroll, gk_wound_reroll)
		if ac_wound_reroll != "none": dru_wound_reroll = _combine_wound_rerolls(dru_wound_reroll, ac_wound_reroll)
		if reg_wound_reroll != "none": dru_wound_reroll = _combine_wound_rerolls(dru_wound_reroll, reg_wound_reroll)
		if dru_wound_reroll != "none":
			context.wound_reroll = _combine_wound_rerolls(str(context.get("wound_reroll", "none")), dru_wound_reroll)
		if ImperialKnightsRules.martial_valour_active(state, model) and not context.get("machine_spirit_power", false):
			context.machine_spirit_power = true
			context.machine_spirit_source = "Code Chivalric: Martial Valour"
		if ImperialKnightsRules.titan_hunter_applies(state, model, row.target, melee):
			context.free_damage_reroll = true
			context.titan_hunter_damage_reroll = true
		if GreyKnightsRules.free_damage_reroll(state, model, row.target, melee):
			context.free_damage_reroll = true
		if AdeptusCustodesRules.free_damage_reroll(state, model, row.target, melee):
			if not context.get("machine_spirit_power", false):
				context.machine_spirit_power = true
				context.machine_spirit_source = "Advanced Firepower"
			context.free_damage_reroll = true
		if FactionRegistry.hook_free_damage_reroll(state, model, row.target, melee):
			context.free_damage_reroll = true
		if not melee and (ImperialKnightsRules.conversion_critical_applies(state, model, str(row.get("weapon", "")), float(sight.get("distance", 0.0)), melee) or VotannRules.conversion_critical_applies(state, str(row.get("weapon", "")), float(sight.get("distance", 0.0)), melee)):
			context.critical_hit_threshold = mini(int(context.get("critical_hit_threshold", 6)), 4)
		if not melee and NecronDoomScythe.stand_firm_active(state, row.target): context.critical_hit_threshold = 5
		if not melee and (UnitAbilities.leading(state, squad, "destroyer-cult") or UnitAbilities.leading(state, squad, "harbinger-of-destruction")):
			context.critical_hit_threshold = mini(int(context.get("critical_hit_threshold", 6)), 5)
		var gsc_crit := GenestealerCultsRules.critical_hit_target(state, squad)
		if gsc_crit < 6:
			context.critical_hit_threshold = mini(int(context.get("critical_hit_threshold", 6)), gsc_crit)
		if melee and TyranidsRules.adrenal_surge_active(state, squad):
			context.critical_hit_threshold = mini(int(context.get("critical_hit_threshold", 6)), 5)
		context.critical_hit_threshold = StratagemEffects.crit_threshold(state, squad, melee, int(context.get("critical_hit_threshold", 6)))
		if UnitAbilities.has(state, squad, "fortis-doctrines") and FortisDoctrines.target_strength_tier(state, row.target) > 0:
			context.hit_modifier += 1
		if not melee and DetachmentStratagems.hurtling_active(state, row.target): context.hit_modifier -= 1
		if not melee and DetachmentStratagems.umbral_evasion_active(state, row.target): context.hit_modifier -= 1
		context.hit_modifier += UnitAbilities.damaged_attack_penalty(state, model)
		var reroll_mode := UnitAbilities.implacable_mode(state, squad, row.target) if UnitAbilities.enabled(state) else Implacable.mode(state, squad, row.target)
		if reroll_mode == "failed":
			context.free_wound_reroll = true
			context.free_wound_reroll_source = "Implacable Eradication"
		elif reroll_mode != "none":
			context.wound_reroll = reroll_mode
		if UnitAbilities.Techmarine.judgement_applies(state, model, row.target): context.wound_reroll = _combine_wound_rerolls(str(context.get("wound_reroll", "none")), "all")
		var generic_hit_reroll := StratagemEffects.hit_reroll_mode(state, squad, melee)
		if generic_hit_reroll != "none": context.hit_reroll = _combine_rerolls(str(context.get("hit_reroll", "none")), generic_hit_reroll)
		var generic_wound_reroll := StratagemEffects.wound_reroll_mode(state, squad, melee)
		if generic_wound_reroll != "none": context.wound_reroll = _combine_wound_rerolls(str(context.get("wound_reroll", "none")), generic_wound_reroll)
		var ambush_reroll := vanguard_wound_reroll(state, squad, melee)
		if ambush_reroll != "none": context.wound_reroll = _combine_rerolls(str(context.get("wound_reroll", "none")), ambush_reroll)
		if UnitAbilities.identity(state.units[model]) == "kaius-konorius" and UnitAbilities.has(state, squad, "calgars-champion") and UnitAbilities.has_target_keyword(state, row.target, "CHARACTER"):
			context.hit_reroll = _combine_rerolls(str(context.get("hit_reroll", "none")), "ones")
			context.wound_reroll = _combine_rerolls(str(context.get("wound_reroll", "none")), "ones")
		if UnitAbilities.has(state, squad, "trophy-taker") and UnitAbilities.has_target_keyword(state, row.target, "CHARACTER"):
			if not context.get("snap_shooting", false) and not context.get("indirect_fire", false): context.hit_reroll = _combine_rerolls(str(context.get("hit_reroll", "none")), "ones")
			context.wound_reroll = _combine_rerolls(str(context.get("wound_reroll", "none")), "ones")
		if melee and UnitAbilities.has(state, squad, "flesh-hunger") and Morale.below_half_strength(state, row.target):
			context.successful_hits_are_critical = true
		if UnitAbilities.identity(state.units[model]) == "lokhust-lord" and UnitAbilities.has(state, squad, "driven-by-hatred") and Morale.below_half_strength(state, row.target):
			if not context.get("snap_shooting", false) and not context.get("indirect_fire", false):
				context.hit_reroll = _combine_rerolls(str(context.get("hit_reroll", "none")), "all")
			context.wound_reroll = _combine_wound_rerolls(str(context.get("wound_reroll", "none")), "all")
		if melee and UnitAbilities.the_stars_are_right_active(state, model) and (str(choice.weapon) == "staff-of-tomorrow" or str(weapon.get("name", "")) == "Staff of Tomorrow"):
			context.successful_wounds_are_critical = true
		if melee and UnitAbilities.has(state, squad, "exhortation-of-rage") and Morale.at_half_strength(state, squad):
			context.free_wound_reroll = true
			context.free_wound_reroll_source = "Exhortation of Rage"
		if not melee and UnitAbilities.has(state, squad, "aquilon-optics") and (UnitAbilities.has_target_keyword(state, row.target, "MONSTER") or UnitAbilities.has_target_keyword(state, row.target, "VEHICLE")):
			context.aquilon_optics = true
			context.free_hit_reroll = true
			context.free_wound_reroll = true
			context.free_wound_reroll_source = "Aquilon Optics"
			context.free_damage_reroll = true
		var datasheet_weapon := _datasheet_weapon(state, model, row.target, weapon, melee, str(row.get("weapon", "")), str(row.get("profile", "")), indirect_shooting)
		var effective := UnitAbilities.defend(state, squad, row.target, DetachmentStratagems.defend(state, squad, row.target, CoreReactions.weapon(state, model, DetachmentStratagems.weapon(state, squad, weapon, datasheet_weapon, melee, row.target), melee)))
		var expression: Variant = (int(row.amount) + int(effective.attacks) - int(weapon.attacks) - UnitAbilities.melee_bonus(state, squad)) if melee and not random_melee else effective.attacks
		var bonus := 0
		if melee and int(weapon.keywords.get("cleave", 0)) > 0 and raw_context.single_target_for_cleave:
			bonus += int(weapon.keywords.cleave) * floori(float(raw_context.target_model_count) / 5.0)
		if OrksBatch1.might_is_right_active(state, squad, model, melee):
			bonus += 3
		if OrksBatch2.rokkit_charge_active(state, squad, melee):
			bonus += 1
		if OrksBatch3.super_runts_bonus(state, squad, str(weapon.get("name", ""))):
			bonus += 1
		bonus += OrksBatch4.blitz_dem_gitz_bonus(state, squad, row.target, str(weapon.get("name", "")), melee)
		var attacks: int = Attacks.RandomStat.spec(expression).maximum
		var profile := UnitAbilities.defend(state, squad, row.target, DetachmentStratagems.defend(state, squad, row.target, CoreReactions.weapon(state, model, DetachmentStratagems.weapon(state, squad, weapon, datasheet_weapon, melee, row.target), melee)))
		ChapterStratagems.weapon_keywords(state, squad, profile)
		profile.ap = int(profile.ap) + ChapterStratagems.ap_modifier(state, squad)
		if UnitAbilities.headhunter_quarry(state, squad) == row.target:
			profile.keywords["devastating-wounds"] = true
			profile.keywords["precision"] = true
		if UnitAbilities.has(state, squad, "talonstrike-doctrines") and bool(state.squads[squad].get("set_up_this_turn", false)):
			profile.ap = int(profile.ap) - 1
			if melee: profile.keywords["lance"] = true
		if not melee and UnitAbilities.has(state, squad, "predator-destructor") and UnitAbilities.has_target_keyword(state, row.target, "INFANTRY"):
			profile.ap = int(profile.ap) - 1
		if UnitAbilities.has(state, squad, "an-honourable-death-in-combat"):
			var living_strength := Geometry.alive(state, squad).size()
			var starting_strength := int(state.squads[squad].get("starting_strength", 0))
			if starting_strength > 0 and living_strength < starting_strength:
				var sustained_hits := 2 if Morale.below_half_strength(state, squad) else 1
				profile.keywords["sustained-hits"] = maxi(int(profile.keywords.get("sustained-hits", 0)), sustained_hits)
		if not melee and MarineEnhancements.veteran_of_behemoth_active(state, squad):
			profile.keywords["sustained-hits"] = maxi(int(profile.keywords.get("sustained-hits", 0)), 1)
		if melee and MarineEnhancements.furious_assault_active(state, squad) and "MONSTER" not in raw_context.target_keywords and "VEHICLE" not in raw_context.target_keywords:
			profile.keywords["sustained-hits"] = int(profile.keywords.get("sustained-hits", 0)) + 1
		if MarineEnhancements.champion_of_the_deathwing_active(state, squad) and VowedTarget.target_in_vowed_range(state, int(state.squads[squad].get("owner", -1)), row.target):
			profile.keywords["sustained-hits"] = maxi(int(profile.keywords.get("sustained-hits", 0)), 1)
		if NekrosorAmmentar.infectious_murder_madness_in_aura(state, squad):
			var murder_madness := NekrosorAmmentar.model_has_keyword(state.units[model], "DESTROYER CULT")
			if not murder_madness:
				var eligible_targets := legal_targets(state, model, melee, str(row.get("weapon", "")), str(row.get("profile", "")), indirect_shooting)
				if row.target in eligible_targets:
					var closest_distance := INF
					for eligible_target: int in eligible_targets:
						closest_distance = minf(closest_distance, Geometry.distance_to_target(state, state.units[model], eligible_target))
					murder_madness = Geometry.distance_to_target(state, state.units[model], row.target) <= closest_distance + Geometry.EPSILON
			if murder_madness:
				profile.keywords["sustained-hits"] = maxi(int(profile.keywords.get("sustained-hits", 0)), 1)
		if walking_fortress:
			profile.keywords.erase("heavy")
			if not EffectDescriptorEngine.is_authoritative("gravis-hit"):
				context.hit_modifier += 1
		var target_defense := _cached_defender(state, row.target, melee, defender_cache)
		if not target_defense.error.is_empty(): return target_defense
		var defensive_modifier := UnitAbilities.defensive_wound_modifier(state, row.target, int(profile.strength), int(target_defense.toughness), melee)
		defensive_modifier += VotannRules.defender_wound_modifier(state, row.target, int(profile.strength), int(target_defense.toughness)) + EmperorsChildrenRules.defender_wound_modifier(state, row.target, int(profile.strength), int(target_defense.toughness), melee) + GenestealerCultsRules.defender_wound_modifier(state, row.target, int(profile.strength), int(target_defense.toughness), melee) + AdeptusCustodesRules.defender_wound_modifier(state, row.target, int(profile.strength), int(target_defense.toughness), melee) + FactionRegistry.hook_defender_wound_modifier(state, row.target, int(profile.strength), int(target_defense.toughness), melee)
		defensive_modifier += OrksBatch3.hardy_bioniks_wound_modifier(state, row.target, int(profile.strength), int(target_defense.toughness))
		var prophet_w_bonus := OrksBatch3.prophet_melee_bonus(state, squad, melee)
		if prophet_w_bonus > 0: context.wound_modifier = clampi(int(context.get("wound_modifier", 0)) + prophet_w_bonus, -1, 1)
		var wazbom_w_bonus := OrksBatch56.go_fer_da_weak_spot_wound_bonus(state, squad, row.target, melee)
		if wazbom_w_bonus > 0: context.wound_modifier = clampi(int(context.get("wound_modifier", 0)) + wazbom_w_bonus, -1, 1)
		var lov_w_bonus := VotannRules.attacker_wound_modifier(state, squad)
		if lov_w_bonus > 0: context.wound_modifier = clampi(int(context.get("wound_modifier", 0)) + lov_w_bonus, -1, 1)
		var dru_w_bonus := DrukhariRules.attacker_wound_modifier(state, squad, melee) + EmperorsChildrenRules.attacker_wound_modifier(state, squad, model, row.target, melee) + GenestealerCultsRules.attacker_wound_modifier(state, squad, model, row.target, melee) + AdeptusCustodesRules.attacker_wound_modifier(state, squad, model, row.target, melee) + FactionRegistry.hook_attacker_wound_modifier(state, squad, model, row.target, melee)
		if dru_w_bonus > 0: context.wound_modifier = clampi(int(context.get("wound_modifier", 0)) + dru_w_bonus, -1, 1)
		if defensive_modifier != 0: context.wound_modifier = clampi(int(context.get("wound_modifier", 0)) + defensive_modifier, -1, 1)
		var tactical_foresight_modifier := DetachmentStratagems.tactical_foresight_wound_modifier(state, squad, row.target, int(profile.strength), int(target_defense.toughness))
		if tactical_foresight_modifier != 0: context.wound_modifier = clampi(int(context.get("wound_modifier", 0)) + tactical_foresight_modifier, -1, 1)
		var angels_defiant_modifier := DetachmentStratagems.angels_defiant_wound_modifier(state, squad, row.target, int(profile.strength), int(target_defense.toughness))
		if angels_defiant_modifier != 0: context.wound_modifier = clampi(int(context.get("wound_modifier", 0)) + angels_defiant_modifier, -1, 1)
		if DetachmentStratagems.evasive_active(state, row.target): context.wound_modifier = clampi(int(context.get("wound_modifier", 0)) - 1, -1, 1)
		if TemplarVows.abhor_active(state, squad, row.target, melee):
			profile.keywords["precision"] = true
			profile.keywords["lance"] = true
		if melee and DetachmentStratagems.for_emperors_honour_active(state, squad): profile.keywords["precision"] = true
		if DetachmentStratagems.lance_wound(state, squad, profile) or (melee and DrukhariRules.rain_of_cruelty_active(state, squad) and bool(state.squads[squad].get("charged", false))): context.wound_modifier = clampi(int(context.get("wound_modifier", 0)) + 1, -1, 1)
		if not melee and UnitAbilities.aggressive_reconnaissance_active(state, squad, row.target): context.wound_modifier = clampi(int(context.get("wound_modifier", 0)) + 1, -1, 1)
		if not melee and UnitAbilities.has(state, squad, "thunderstrike") and (UnitAbilities.has_target_keyword(state, row.target, "MONSTER") or UnitAbilities.has_target_keyword(state, row.target, "VEHICLE")):
			context.wound_modifier = clampi(int(context.get("wound_modifier", 0)) + 1, -1, 1)
		var methodical_wound_bonus := DetachmentStratagems.methodical_brutality_wound_bonus(state, squad)
		if methodical_wound_bonus > 0: context.wound_modifier = clampi(int(context.get("wound_modifier", 0)) + methodical_wound_bonus, -1, 1)
		var chapter_wound_bonus := ChapterStratagems.wound_modifier(state, squad)
		if chapter_wound_bonus != 0: context.wound_modifier = clampi(int(context.get("wound_modifier", 0)) + chapter_wound_bonus, -1, 1)
		var generic_wound := StratagemEffects.wound_modifier(state, squad, melee) + StratagemEffects.wound_modifier_against(state, row.target)
		if generic_wound != 0: context.wound_modifier = clampi(int(context.get("wound_modifier", 0)) + generic_wound, -1, 1)
		var deadly_stalkers_bonus := UnitAbilities.deadly_stalkers_wound_bonus(state, squad, row.target)
		if deadly_stalkers_bonus > 0: context.wound_modifier = clampi(int(context.get("wound_modifier", 0)) + deadly_stalkers_bonus, -1, 1)
		var ck_wound_bonus := ChaosKnightsRules.wound_bonus(state, squad, row.target)
		if ck_wound_bonus > 0: context.wound_modifier = clampi(int(context.get("wound_modifier", 0)) + ck_wound_bonus, -1, 1)
		if VowedTarget.bonus(state, squad, row.target): context.wound_modifier = clampi(int(context.get("wound_modifier", 0)) + 1, -1, 1)
		if UnitAbilities.has(state, squad, "grand-master-of-the-deathwing") and UnitAbilities.has_target_keyword(state, row.target, "CHARACTER"):
			context.wound_modifier = clampi(int(context.get("wound_modifier", 0)) + 1, -1, 1)
		if UnitAbilities.has(state, squad, "fortis-doctrines") and FortisDoctrines.target_strength_tier(state, row.target) >= 2:
			context.wound_modifier = clampi(int(context.get("wound_modifier", 0)) + 1, -1, 1)
		if TemplarVows.challenge_active(state, squad, melee) and int(profile.strength) < int(target_defense.toughness): context.wound_modifier = clampi(int(context.get("wound_modifier", 0)) + 1, -1, 1)
		var slayer_oath_wound_bonus := UnitAbilities.slayer_oath_wound_bonus(state, squad, row.target, melee)
		if slayer_oath_wound_bonus > 0: context.wound_modifier = clampi(int(context.get("wound_modifier", 0)) + slayer_oath_wound_bonus, -1, 1)
		var rf_bonus_expr := ""
		if not melee:
			var hail_bonus := Hail.bonus(state, squad, row.target, hail_target, model, choice)
			bonus += hail_bonus
			if hail_bonus > 0: context.hail_of_bolts = {"target": hail_target, "bonus_per_weapon": hail_bonus}
			if sight.distance <= 12.0 and TransportRules.datasheet_has_ability(state, model, "Fury of the Machine Spirit"):
				profile.keywords["lethal-hits"] = true
			if sight.distance <= 12.0 and TransportRules.datasheet_has_ability(state, model, "Wrath of the Machine Spirit") and not UnitAbilities.has_target_keyword(state, row.target, "MONSTER") and not UnitAbilities.has_target_keyword(state, row.target, "VEHICLE"):
				profile.keywords["devastating-wounds"] = true
			if UnitAbilities.has(state, squad, "targeter-optics") and sight.visible: profile.keywords["ignores-cover"] = true
			var indirect_attack: bool = indirect_shooting and weapon.keywords.get("indirect-fire", false)
			if indirect_attack:
				indirect_assignments += 1
				context.benefit_of_cover = not profile.keywords.get("ignores-cover", false) and not UnitAbilities.cover_denial_mark_active(state, state.squads[squad].owner, row.target) and not VotannRules.ignores_cover_for_target(state, row.target) and not DrukhariRules.ignores_cover_for_target(state, row.target) and not DrukhariRules.rain_of_cruelty_active(state, squad) and not GenestealerCultsRules.ignores_cover(state, squad, row.target, melee) and not FactionRegistry.hook_ignores_cover(state, squad, row.target, melee)
				context.hit_reroll = "none"
				context.indirect_fire = true
				context.indirect_hit_cap = 3 if _stationary(state, squad) and _visible_to_friendly(state, squad, row.target) else 5
			if not melee and UnitAbilities.has(state, squad, "ballistus-strike") and sight.distance <= 24.0:
				profile.keywords["sustained-hits"] = int(profile.keywords.get("sustained-hits", 0)) + 1
			var policy := DetachmentStratagems.hit_policy(state, squad, sight.distance, float(weapon.range_inches))
			if not policy.is_empty() and not context.get("snap_shooting", false) and not indirect_attack: context.hit_reroll = policy
			if Incursors.scanned(state, state.squads[squad].owner, row.target) and not context.get("snap_shooting", false) and not indirect_attack: context.hit_reroll = _combine_rerolls(str(context.get("hit_reroll", "none")), "ones")
			if not indirect_attack: context.benefit_of_cover = (sight.cover or ChaosKnightsRules.infernal_aegis_cover(state, row.target) or ImperialKnightsRules.ion_aegis_or_selfless_cover(state, row.target) or DrukhariRules.unit_has_cover(state, row.target) or EmperorsChildrenRules.unit_has_cover(state, row.target) or GenestealerCultsRules.unit_has_cover(state, row.target) or FactionRegistry.hook_unit_has_cover(state, row.target)) and not profile.keywords.get("ignores-cover", false) and not ChaosKnightsRules.ignores_cover(state, squad, row.target, melee) and not ImperialKnightsRules.ignores_cover(state, squad, melee) and not UnitAbilities.cover_denial_mark_active(state, state.squads[squad].owner, row.target) and not VotannRules.ignores_cover_for_target(state, row.target) and not DrukhariRules.ignores_cover_for_target(state, row.target) and not DrukhariRules.rain_of_cruelty_active(state, squad) and not GenestealerCultsRules.ignores_cover(state, squad, row.target, melee) and not FactionRegistry.hook_ignores_cover(state, squad, row.target, melee)
			if Doctrines.rapid_fire_active(state, squad, profile, sight.distance):
				var rf_val: Variant = profile.keywords["rapid-fire"]
				if rf_val is int or (rf_val is float and rf_val == floor(rf_val)): bonus += int(rf_val)
				else: rf_bonus_expr = str(rf_val)
			if int(profile.keywords.get("melta", 0)) > 0 and sight.distance <= float(profile.range_inches) / 2.0 + Terrain.EPSILON: profile.damage = Attacks.RandomStat.add_bonus(profile.damage, int(profile.keywords.melta))
			if profile.keywords.get("blast", false): bonus += (1 if profile.keywords.blast is bool else int(profile.keywords.blast)) * floori(float(raw_context.target_model_count) / 5.0)
			var engaged_shooter := Queue.engaged(state, squad)
			var close_target: bool = weapon.keywords.get("close-quarters", false) and engaged_with(state, squad, row.target)
			if not melee and weapon.keywords.get("heavy", false) and UnitAbilities.has(state, squad, "powerful-volley") and _stationary(state, squad): profile.keywords["lethal-hits"] = true
			if not melee and UnitAbilities.identity(state.units[model]) == "cerberus" and str(row.get("weapon", "")) == "cerberus-neutron-pulse-array" and UnitAbilities.has(state, squad, "atomantic-arc-reactor") and _stationary(state, squad):
				profile.keywords["lethal-hits"] = true
			if not melee and str(row.get("weapon", "")).begins_with("doomsday-cannon") and UnitAbilities.has(state, squad, "overwhelming-obliteration") and str(state.squads[squad].get("move_type", "")) == "stationary":
				profile.keywords["devastating-wounds"] = true
			if engaged_shooter and Traits.heavy_model(state.units[model]) and not close_target: context.hit_modifier -= 1
			if Queue.engaged(state, row.target) and Traits.heavy_unit(state, row.target) and _is_owners_shooting_phase(state, squad) and not close_target: context.hit_modifier -= 1
			if Fortifications.target_engaged_only_with_hammerfall_fortifications(state, row.target, int(state.squads[squad].get("owner", -1))) and not weapon.keywords.get("close-quarters", false): context.hit_modifier -= 1
			if NecronConvergence.fortification_hit_penalty(state, row.target, int(state.squads[squad].get("owner", -1)), weapon): context.hit_modifier -= 1
			if weapon.keywords.get("heavy", false) and not walking_fortress and not engaged_shooter and not state.squads[squad].set_up_this_turn and state.squads[squad].moved_distance <= 3.0: context.hit_modifier += 1
			context.hit_modifier = clampi(context.hit_modifier, -1, 1)
		var weapon_sentinels := CanoptekTombCrawlers.weapon_sentinels_applies(state, model, row.target, melee)
		if UnitAbilities.slayer_oath_active(state, squad, row.target):
			var oathbound_bonus := UnitAbilities.slayer_oath_hit_bonus(state, squad, melee)
			context.hit_modifier = maxi(context.hit_modifier - oathbound_bonus, 0) + oathbound_bonus
		context.hit_modifier = clampi(context.hit_modifier, -1, 1)
		if DetachmentStratagems.spoor_of_the_unholy_active(state, squad): context.hit_modifier = 0
		if UnitAbilities.has(state, squad, "deathwing"): context.hit_modifier = 0
		if vindicator_siege_shield: context.hit_modifier = 0
		if DetachmentStratagems.unbowed_conviction_active(state, squad) or UnitAbilities.Techmarine.modifier_ignore_active(state, model):
			context.hit_modifier = 0
			context.wound_modifier = 0
		if weapon_sentinels:
			context.hit_modifier = 0
			context.wound_modifier = 0
		if ChaosKnightsRules.ignores_hit_wound_modifiers(state, squad, row.target, melee) or AdeptusCustodesRules.ignores_hit_wound_modifiers(state, squad, melee) or FactionRegistry.hook_ignores_hit_wound_modifiers(state, squad, melee):
			context.hit_modifier = 0
			context.wound_modifier = 0
		if VotannRules.ignores_hit_modifiers(state, squad, model, melee):
			context.hit_modifier = maxi(0, int(context.hit_modifier))
		if UnitAbilities.has(state, squad, "death-to-the-alien"):
			var deathwatch_target_has_exemption := UnitAbilities.has_target_keyword(state, row.target, "IMPERIUM") or UnitAbilities.has_target_keyword(state, row.target, "CHAOS")
			context.hit_reroll = _combine_rerolls(str(context.get("hit_reroll", "none")), "ones" if deathwatch_target_has_exemption else "all")
		if UnitAbilities.tempered_ferocity_target_active(state, squad, row.target) and not context.get("snap_shooting", false) and not context.get("indirect_fire", false):
			context.hit_reroll = _combine_rerolls(str(context.get("hit_reroll", "none")), "ones")
		if not melee and UnitAbilities.has(state, squad, "veteran-marksmen") and not context.get("snap_shooting", false) and not context.get("indirect_fire", false): context.hit_reroll = _combine_rerolls(str(context.get("hit_reroll", "none")), "ones")
		if not melee and UnitAbilities.has(state, squad, "decimator-protocols") and not context.get("snap_shooting", false) and not context.get("indirect_fire", false):
			var decimator_reroll := "all" if UnitAbilities.near_objective(state, row.target) else "ones"
			context.hit_reroll = _combine_rerolls(str(context.get("hit_reroll", "none")), decimator_reroll)
		if not melee and UnitAbilities.has(state, squad, "hard-wired-for-destruction") and not context.get("snap_shooting", false) and not context.get("indirect_fire", false):
			var hardwired_targets := legal_targets(state, model, false, str(row.get("weapon", "")), str(row.get("profile", "")), indirect_shooting)
			if row.target in hardwired_targets:
				var closest_hardwired := INF
				for eligible_target: int in hardwired_targets:
					closest_hardwired = minf(closest_hardwired, Geometry.distance_to_target(state, state.units[model], eligible_target))
				if Geometry.distance_to_target(state, state.units[model], row.target) <= closest_hardwired + Geometry.EPSILON:
					var hardwired_reroll := "all" if UnitAbilities.near_enemy_controlled_objective(state, int(state.squads[squad].owner), row.target) else "ones"
					context.hit_reroll = _combine_rerolls(str(context.get("hit_reroll", "none")), hardwired_reroll)
		if NekrosorAmmentar.prophet_wound_reroll_active(state, squad):
			context.wound_reroll = _combine_wound_rerolls(str(context.get("wound_reroll", "none")), "ones")
		if UnitAbilities.has(state, squad, "optimised-for-slaughter"):
			var weapon_name := str(weapon.get("name", "")).to_lower()
			var weapon_id := str(row.get("weapon", "")).to_lower()
			var monster_or_vehicle := UnitAbilities.has_target_keyword(state, row.target, "MONSTER") or UnitAbilities.has_target_keyword(state, row.target, "VEHICLE")
			if (weapon_id == "enmitic-exterminator" or weapon_name == "enmitic exterminator") and not monster_or_vehicle:
				context.wound_reroll = _combine_wound_rerolls(str(context.get("wound_reroll", "none")), "ones")
			elif (weapon_id == "gauss-destructor" or weapon_name == "gauss destructor") and monster_or_vehicle:
				context.wound_reroll = _combine_wound_rerolls(str(context.get("wound_reroll", "none")), "ones")
		if melee and UnitAbilities.has(state, squad, "plasmacyte") and NecronOphydian.plasmacyte_active(state, squad):
			profile.keywords["devastating-wounds"] = true
		if melee and UnitAbilities.has(state, squad, "whirling-onslaught"):
			context.hit_reroll = _combine_rerolls(str(context.get("hit_reroll", "none")), NecronSkorpekh.hit_reroll(state, squad))
		if UnitAbilities.hunted_target(state, squad) == row.target:
			context.wound_reroll = _combine_rerolls(str(context.get("wound_reroll", "none")), "ones")
		if UnitAbilities.enabled(state) and UnitAbilities.identity(state.units[model]) == "watch-master" and UnitAbilities.has_target_keyword(state, row.target, "CHARACTER"):
			context.hit_reroll = _combine_rerolls(str(context.get("hit_reroll", "none")), "ones")
			context.wound_reroll = _combine_rerolls(str(context.get("wound_reroll", "none")), "ones")
		if UnitAbilities.enabled(state) and UnitAbilities.identity(state.units[model]) == "arjac-rockfist" and UnitAbilities.has(state, squad, "champion-of-the-kingsguard") and UnitAbilities.has_target_keyword(state, row.target, "CHARACTER"):
			context.hit_reroll = _combine_rerolls(str(context.get("hit_reroll", "none")), "ones")
			context.wound_reroll = _combine_rerolls(str(context.get("wound_reroll", "none")), "ones")
		if melee and UnitAbilities.has(state, squad, "black-rage"):
			context.hit_reroll = _combine_rerolls(str(context.get("hit_reroll", "none")), "ones")
		if melee and UnitAbilities.wulfen_death_totem_active(state, squad):
			context.hit_reroll = _combine_rerolls(str(context.get("hit_reroll", "none")), "ones")
		if melee and UnitAbilities.has(state, squad, "unto-the-anvil"):
			context.wound_reroll = _combine_rerolls(str(context.get("wound_reroll", "none")), "failed" if Doctrines.has_doctrine(state, squad, "assault") else "ones")
		if melee and DetachmentStratagems.pious_enmity_active(state, squad):
			var pious_record := DetachmentStratagems.pious_enmity_record(state, squad)
			var pious_mode := str(pious_record.get("mode", ""))
			var pious_target := UnitAbilities.has_target_keyword(state, row.target, "MONSTER") or UnitAbilities.has_target_keyword(state, row.target, "VEHICLE")
			if pious_mode == "hit-ones" or (pious_mode == "monster-vehicle-ones" and pious_target):
				context.hit_reroll = _combine_rerolls(str(context.get("hit_reroll", "none")), "ones")
			if pious_mode == "monster-vehicle-ones" and pious_target:
				context.wound_reroll = _combine_wound_rerolls(str(context.get("wound_reroll", "none")), "ones")
		if not melee and UnitAbilities.has(state, squad, "total-obliteration"):
			context.free_damage_reroll = true
			context.total_obliteration_damage_reroll = true
		if not melee and UnitAbilities.has(state, squad, "predator-annihilator") and (UnitAbilities.has_target_keyword(state, row.target, "MONSTER") or UnitAbilities.has_target_keyword(state, row.target, "VEHICLE")):
			context.free_damage_reroll = true
			context.annihilator_damage_reroll = true
		if UnitAbilities.primarch_aura_active(state, squad):
			if not context.get("snap_shooting", false) and not context.get("indirect_fire", false): context.hit_reroll = _combine_rerolls(str(context.get("hit_reroll", "none")), "ones")
			context.wound_reroll = _combine_rerolls(str(context.get("wound_reroll", "none")), "ones")
		if melee and UnitAbilities.lion_aura_active(state, squad, "martial-exemplar"):
			context.hit_reroll = _combine_rerolls(str(context.get("hit_reroll", "none")), "ones")
			context.wound_reroll = _combine_rerolls(str(context.get("wound_reroll", "none")), "ones")
		if SilentKing.stars_aura_active(state, squad):
			if not context.get("snap_shooting", false) and not context.get("indirect_fire", false):
				context.hit_reroll = _combine_rerolls(str(context.get("hit_reroll", "none")), "ones")
			context.wound_reroll = _combine_wound_rerolls(str(context.get("wound_reroll", "none")), "ones")
		if melee and SilentKing.blades_aura_active(state, squad):
			profile.strength = int(profile.get("strength", 0)) + 1
		if not melee and UnitAbilities.identity(state.units[model]) == "the-silent-king" and str(state.units[model].get("silent_king_role", "")) == "szarekh" and SilentKing.is_damaged(state, squad):
			if not (weapon.attacks is String):
				context.weapon_count = maxi(1, ceili(float(int(weapon.attacks)) / 2.0))
		if MarineEnhancements.venator_omni_auspex_active(state, squad) and Terrain.unit_hidden(state, row.target):
			var venator_mode := "ones_twos" if Doctrines.has_doctrine(state, squad, "assault") else "ones"
			context.wound_reroll = _combine_wound_rerolls(str(context.get("wound_reroll", "none")), venator_mode)
			if venator_mode == "ones_twos" and not context.get("free_wound_reroll", false):
				context.free_wound_reroll = true
				context.free_wound_reroll_source = "Venator Omni-auspex"
				context.venator_successful_twos_choice = true
		if Doctrines.enduring_vengeance(state, squad) and not context.get("snap_shooting", false) \
				and not EffectDescriptorEngine.is_authoritative("ironclad-hit-reroll"):
			context.hit_reroll = _combine_rerolls(str(context.get("hit_reroll", "none")), "ones")
		if MarineEnhancements.venerable_hit_reroll(state, squad) and not context.get("snap_shooting", false) and not context.get("indirect_fire", false):
			context.hit_reroll = _combine_rerolls(str(context.get("hit_reroll", "none")), "ones")
		if UnitAbilities.wisdom_of_the_ancients_active(state, squad) and not context.get("snap_shooting", false) and not context.get("indirect_fire", false):
			context.hit_reroll = _combine_rerolls(str(context.get("hit_reroll", "none")), "ones")
		var vehement_aggression := UnitAbilities.vehement_aggression_result(state, squad) if melee else {}
		if not vehement_aggression.is_empty():
			context.hit_reroll = _combine_rerolls(str(context.get("hit_reroll", "none")), "ones")
			if bool(vehement_aggression.get("passed", false)):
				context.wound_reroll = _combine_wound_rerolls(str(context.get("wound_reroll", "none")), "ones")
		if melee and UnitAbilities.has(state, squad, "exemplar-of-hate"):
			context.hit_reroll = _combine_rerolls(str(context.get("hit_reroll", "none")), "all")
		if melee and UnitAbilities.has(state, squad, "litanies-of-the-devout"):
			context.hit_reroll = _combine_rerolls(str(context.get("hit_reroll", "none")), "all")
		if melee and UnitAbilities.leading(state, squad, "united-in-destruction"):
			profile.keywords["lethal-hits"] = true
		if melee:
			WarHorde.apply_melee_weapon_bonuses(state, squad, model, profile)
			var gt_sus := GreenTide.boyz_sustained_hits(state, squad, true)
			if gt_sus > 0:
				profile.keywords["sustained-hits"] = maxi(gt_sus, int(profile.keywords.get("sustained-hits", 0)))
			if GreenTide.infantry_charge_lethal_hits(state, squad, row.target, true):
				profile.keywords["lethal-hits"] = true
			if SpearheadAtArms.armiger_has_bonded_enhancement(state, squad, "fables-of-nightmare"):
				profile.keywords["precision"] = true
			var gt_atk := GreenTide.ferocious_show_off_attacks_bonus(state, model) + GreenTide.unbridled_carnage_attacks_bonus(state, squad, true)
			if gt_atk > 0 and profile.get("attacks") is int:
				profile.attacks = int(profile.attacks) + gt_atk
			if OrksBatch1.tide_of_muscle_active(state, squad, true):
				profile.keywords["lethal-hits"] = true
			if OrksBatch1.might_is_right_active(state, squad, model, true):
				profile.strength = int(profile.get("strength", 0)) + 2
			if OrksBatch2.rokkit_charge_active(state, squad, true):
				profile.strength = int(profile.get("strength", 0)) + 1
				profile.keywords["hazardous"] = true
		else:
			WarHorde.apply_ranged_weapon_bonuses(state, squad, profile)
			OrksBatch2.apply_ranged_traits(state, squad, profile)
			if OrksBatch4.even_more_dakka_active(state, squad, false):
				profile.keywords["sustained-hits"] = maxi(1, int(profile.keywords.get("sustained-hits", 0)))
			var fk_ap := OrksBatch2.finderz_keeperz_ap_bonus(state, squad, row.target, false)
			if fk_ap > 0:
				profile.ap = int(profile.get("ap", 0)) - fk_ap
		if OrksBatch4.is_busted_for(state, squad, row.target):
			profile.keywords["lethal-hits"] = true
		if OrksBatch4.high_speed_carnage_active(state, squad, melee):
			profile.strength = int(profile.get("strength", 0)) + 1
		if not melee and OrksBatch56.is_burna_bombed(state, row.target):
			profile.keywords["ignores-cover"] = true
		if ChaosKnightsRules.bloodlust_devastating_wounds(state, squad, melee) or CanoptekCourt.cynosure_devastating_wounds(state, squad):
			profile.keywords["devastating-wounds"] = true
		var ck_ap_bonus := ChaosKnightsRules.close_range_killers_ap_bonus(state, squad, row.target)
		if ck_ap_bonus > 0:
			profile.ap = int(profile.get("ap", 0)) - ck_ap_bonus
		ImperialKnightsRules.apply_weapon_bonuses(state, squad, model, row.target, melee, str(row.get("weapon", "")), str(row.get("profile", "")), profile)
		VotannRules.apply_weapon_bonuses(state, squad, model, row.target, melee, profile)
		StratagemEffects.apply_to_profile(state, squad, profile, melee, row.target)
		DrukhariRules.apply_weapon_bonuses(state, squad, model, row.target, melee, profile)
		EmperorsChildrenRules.apply_weapon_bonuses(state, squad, model, row.target, melee, profile)
		GenestealerCultsRules.apply_weapon_bonuses(state, squad, model, row.target, melee, profile)
		GreyKnightsRules.apply_weapon_bonuses(state, squad, model, row.target, melee, profile)
		AdeptusCustodesRules.apply_weapon_bonuses(state, squad, model, row.target, melee, profile)
		FactionRegistry.hook_apply_weapon_bonuses(state, squad, model, row.target, melee, profile)
		if not melee and profile.keywords.get("ignores-cover", false):
			context.benefit_of_cover = false
		if profile.keywords.get("hazardous", false):
			hazardous_slots[slot] = true
		profile.ap = OrksBatch1.arrogant_invulnerability_ap(state, row.target, int(profile.get("ap", 0)))
		profile.ap = AdeptusCustodesRules.defender_ap_adjustment(state, row.target, int(profile.get("ap", 0)))
		profile.ap = FactionRegistry.hook_defender_ap_adjustment(state, row.target, int(profile.get("ap", 0)))
		var target_is_infantry: bool = "INFANTRY" in raw_context.target_keywords
		var target_is_psyker: bool = "PSYKER" in raw_context.target_keywords
		var target_is_monster_or_vehicle: bool = "MONSTER" in raw_context.target_keywords or "VEHICLE" in raw_context.target_keywords
		if profile.keywords.get("devastating-wounds-infantry", false) and target_is_infantry:
			profile.keywords["devastating-wounds"] = true
		if profile.keywords.get("devastating-wounds-monster-vehicle", false) and target_is_monster_or_vehicle:
			profile.keywords["devastating-wounds"] = true
		if profile.keywords.get("devastating-wounds-psyker", false) and target_is_psyker:
			profile.keywords["devastating-wounds"] = true
		if profile.keywords.get("lethal-hits-non-monster-vehicle", false) and not target_is_monster_or_vehicle:
			profile.keywords["lethal-hits"] = true
		if profile.keywords.get("lethal-hits-monster-vehicle", false) and target_is_monster_or_vehicle:
			profile.keywords["lethal-hits"] = true
		if int(profile.keywords.get("sustained-hits-monster-vehicle", 0)) > 0 and target_is_monster_or_vehicle:
			profile.keywords["sustained-hits"] = maxi(int(profile.keywords.get("sustained-hits", 0)), int(profile.keywords["sustained-hits-monster-vehicle"]))
		if int(profile.keywords.get("sustained-hits-non-monster-vehicle", 0)) > 0 and not target_is_monster_or_vehicle:
			profile.keywords["sustained-hits"] = maxi(int(profile.keywords.get("sustained-hits", 0)), int(profile.keywords["sustained-hits-non-monster-vehicle"]))
		# Expand attack-count/eligibility mechanics before pooling identical attacks.
		for keyword in ["rapid-fire", "assault", "heavy", "ignores-cover", "blast", "hazardous", "close-quarters", "hunter", "extra-attacks", "lance", "cleave", "melta", "devastating-wounds-infantry", "devastating-wounds-monster-vehicle", "devastating-wounds-psyker", "lethal-hits-non-monster-vehicle", "lethal-hits-monster-vehicle", "sustained-hits-monster-vehicle", "sustained-hits-non-monster-vehicle"]: profile.keywords.erase(keyword)
		var dru_lethal := (DrukhariRules.enabled(state) and DrukhariRules.is_drukhari_model(state.units[model])) or (GenestealerCultsRules.enabled(state) and GenestealerCultsRules.is_genestealer_cults_model(state.units[model])) or (GreyKnightsRules.enabled(state) and GreyKnightsRules.is_grey_knights_model(state.units[model])) or (AdeptusCustodesRules.enabled(state) and AdeptusCustodesRules.is_adeptus_custodes_model(state.units[model])) or FactionRegistry.any_rules_module_enabled(state)
		if UnitAbilities.enabled(state) or dru_lethal: context.use_lethal_hits = true
		if not lethal and not UnitAbilities.enabled(state) and not dru_lethal: profile.keywords.erase("lethal-hits")
		var skill_characteristic := "WS" if melee else "BS"
		var ignore_skill_modifiers := DetachmentStratagems.might_ignore_active(state, squad) or DetachmentStratagems.unbowed_conviction_active(state, squad) or DetachmentStratagems.spoor_of_the_unholy_active(state, squad) or UnitAbilities.Techmarine.characteristic_modifier_ignore_active(state, model) or UnitAbilities.has(state, squad, "deathwing") or vindicator_siege_shield or weapon_sentinels or AdeptusCustodesRules.ignores_bs_modifiers(state, squad, melee) or FactionRegistry.hook_ignores_bs_modifiers(state, squad, melee)
		var skill_modifier := WeaponCharacteristics.modifier(state, squad, model, skill_characteristic)
		if UnitAbilities.slayer_oath_active(state, squad, row.target) or VotannRules.ignores_bs_modifiers(state, squad, melee): skill_modifier = maxi(0, skill_modifier)
		var plunging_details: Dictionary = {}
		var plunging_fire := false
		if not melee:
			plunging_details = Terrain.plunging_fire_details(state, model, row.target, sight)
			plunging_fire = bool(plunging_details.get("applies", false))
			context["plunging_fire_details"] = plunging_details
		if plunging_fire:
			skill_modifier += 1
			context.plunging_fire = true
		var skill_resolution := _resolve_skill_with_set(state, squad, melee, profile.skill, skill_modifier, ignore_skill_modifiers)
		profile.skill = skill_resolution.value
		var skill_pipe_value: Variant = skill_resolution.get("pipe", {})
		if skill_pipe_value is Dictionary:
			var skill_pipe: Dictionary = skill_pipe_value
			if not skill_pipe.is_empty(): context["skill_pipe"] = skill_pipe
		profile.attacks = 1
		# Authoritative descriptors always run; pilot descriptors remain behind
		# state["declarative_effects_enabled"] inside the engine.
		context["declarative_effects"] = EffectDescriptorEngine.apply_to_combat(state, squad, row.target, model, melee, context, profile)
		context["modifier_breakdown"] = _modifier_breakdown(context, profile, _cached_defender(state, row.target, melee, defender_cache), weapon)
		var signature := {"skill": profile.skill, "strength": profile.strength, "ap": profile.ap, "damage": profile.damage, "keywords": profile.keywords}
		var key := "%d:%s:%s:%d" % [row.target, var_to_str(signature), str(context.benefit_of_cover), context.hit_modifier]
		if plunging_fire: key += ":plunging-fire"
		if context.has("wound_reroll"): key += ":" + context.wound_reroll
		if context.get("machine_spirit_power", false): key += ":machine-spirit-power"
		if context.get("free_wound_reroll", false): key += ":free-wound-choice"
		if context.get("venator_successful_twos_choice", false): key += ":venator-successful-twos-choice"
		if context.get("free_damage_reroll", false): key += ":damage-reroll"
		if context.has("hail_of_bolts"): key += ":hail-of-bolts"
		if context.has("hit_reroll"): key += ":hit-reroll:" + str(context.hit_reroll)
		if context.has("critical_hit_threshold"): key += ":crit-hit-%d" % int(context.critical_hit_threshold)
		if context.has("wound_modifier"): key += ":wound-modifier:" + str(context.wound_modifier)
		if context.get("successful_hits_are_critical", false): key += ":critical-hits"
		if context.get("successful_wounds_are_critical", false): key += ":critical-wounds"
		if not batches.has(key): batches[key] = {"target": row.target, "weapon": profile, "context": context, "labels": [], "count": 0}
		batches[key].count += attacks + bonus + (Attacks.RandomStat.spec(rf_bonus_expr).maximum if not melee and not rf_bonus_expr.is_empty() else 0)
		var atk_source := {"model": model, "weapon": choice.weapon, "expression": expression, "bonus": bonus}
		if not melee and not rf_bonus_expr.is_empty(): atk_source.bonus_expression = rf_bonus_expr
		batches[key].context.attack_sources.append(atk_source)
		if choice.label not in batches[key].labels: batches[key].labels.append(choice.label)
		if row.target not in order: order.append(row.target)
	if indirect_shooting and indirect_assignments == 0: return {"error": "Indirect Shooting requires at least one assigned attack with an Indirect Fire weapon."}
	if melee:
		for slot: String in selected:
			var required: int = UnitAbilities.melee_attack_count(state, int(slot.get_slice(":", 0)), selected[slot].stats)
			if int(totals[slot]) != required: return {"error": "Allocate every attack from each selected melee weapon."}
		# Weapon-selection completeness applies only to models actually
		# making attacks in this declaration, against the targets they
		# declared. Models that cannot reach any declared target make no
		# attacks and must not block the unit's fight (match-0036: models
		# engaged with a different enemy squad made the whole Fight
		# declaration impossible against the selected target).
		var model_targets: Dictionary = {}
		for entry_row: Variant in entries:
			if entry_row is Dictionary:
				var entry_dict: Dictionary = entry_row
				if entry_dict.has("model") and entry_dict.has("target"):
					var entry_model := int(entry_dict.get("model", -1))
					if not model_targets.has(entry_model): model_targets[entry_model] = []
					var entry_target := int(entry_dict.get("target", -1))
					var target_list_for_model: Array = model_targets[entry_model]
					if entry_target not in target_list_for_model: target_list_for_model.append(entry_target)
		for model: int in Geometry.alive(state, squad):
			if not model_targets.has(model): continue
			var required := _melee_selection_error(state, model, selected, ordinary_weapons, model_targets[model])
			if not required.is_empty(): return {"error": required}
	var prepared: Array[Dictionary] = []
	for target: int in order:
		for batch: Dictionary in batches.values():
			if batch.target != target: continue
			batch.weapon.attacks = batch.count
			batch.weapon.name = ", ".join(batch.labels)
			var error := Attacks._validate(batch.weapon, _cached_defender(state, target, melee, defender_cache), batch.context)
			if not error.is_empty(): return {"error": error}
			prepared.append(batch)
	var hazardous := 0
	var hazard_modifiers: Array[int] = []
	for slot_key: String in selected:
		var choice: Dictionary = selected[slot_key]
		if choice.stats.keywords.get("hazardous", false) or bool(hazardous_slots.get(slot_key, false)):
			hazardous += 1
			hazard_modifiers.append(UnitAbilities.hazard_modifier(state, squad, choice.weapon, str(choice.get("profile", ""))))
	return {"error": "", "batches": prepared, "targets": order, "hazardous_count": hazardous, "hazard_modifiers": hazard_modifiers, "driven_from_cover": UnitAbilities.has(state, squad, "driven-from-cover"), "hailstrike": UnitAbilities.has(state, squad, "hailstrike"), "shattered_defences": UnitAbilities.has(state, squad, "shattered-defences"), "indirect_shooting": indirect_shooting}

static func _has_indirect_fire(state: Dictionary, squad: int) -> bool:
	for model: int in Geometry.alive(state, squad):
		for weapon: Dictionary in Equipment.inventory(state, model, false):
			for profile: Variant in weapon.get("profiles", {}).values():
				if profile.get("keywords", {}).get("indirect-fire", false): return true
	return false

static func _stationary(state: Dictionary, squad: int) -> bool:
	if state.squads[squad].set_up_this_turn or float(state.squads[squad].moved_distance) > 0.001 or state.squads[squad].advanced or state.squads[squad].fell_back: return false
	for model: int in state.units:
		if int(state.units[model].get("squad", -1)) == squad and bool(state.units[model].get("moved", false)): return false
	return true

static func _visible_to_friendly(state: Dictionary, squad: int, target: int) -> bool:
	for observer: int in state.units:
		if state.units[observer].owner != state.squads[squad].owner or state.units[observer].wounds <= 0 or not state.units[observer].get("on_battlefield", true): continue
		if Terrain.targeting(state, observer, target).visible: return true
	return false

static func _melee_selection_error(state: Dictionary, model: int, selected: Dictionary, ordinary: Dictionary, declared_targets: Array = []) -> String:
	var ordinary_available := false
	for instance: Dictionary in Equipment.inventory(state, model, true):
		var kind: Variant = null
		var available := false
		for profile: String in instance.profiles:
			var extra := Traits.extra(instance.profiles[profile])
			if kind != null and kind != extra: return "Profiles of one weapon must agree on Extra Attacks; unresolved equipment is blocked."
			kind = extra
			var legal: Array = legal_targets(state, model, true, instance.id, profile)
			if declared_targets.is_empty():
				if not legal.is_empty(): available = true
			else:
				for declared: Variant in declared_targets:
					if int(declared) in legal: available = true
		if not available: continue
		if kind == true:
			if not selected.has("%d:%s" % [model, instance.id]):
				var label := "Extra Attacks weapon"
				for option: Dictionary in Equipment.choices(state, model, true):
					if option.weapon == instance.id:
						label = option.label
						break
				return "Select every eligible Extra Attacks weapon for model %d: %s." % [model, label]
		else: ordinary_available = true
	if ordinary_available and not ordinary.has(model): return "Select one eligible ordinary melee weapon for model %d as well as its Extra Attacks weapons." % model
	return ""

static func _prepare_legacy(state: Dictionary, squad: int, melee: bool, entries: Array, lethal: bool) -> Dictionary:
	if entries.is_empty() or entries.size() > 256: return {"error": "Declare between 1 and 256 attack assignments."}
	var weapon: Dictionary = Doctrines.weapon(state, squad, state.squads[squad].melee_weapon if melee else state.squads[squad].weapon, melee)
	if melee and Attacks.RandomStat.random(weapon.attacks): return {"error": "Random melee A is not supported yet."}
	var totals: Dictionary = {}
	var pairs: Dictionary = {}
	var batches: Dictionary = {}
	var order: Array[int] = []
	for entry: Variant in entries:
		if not entry is Dictionary: return {"error": "Invalid attack assignment."}
		if entry.size() != 3: return {"error": "Each assignment needs only model, target and amount."}
		for key in ["model", "target", "amount"]:
			if not entry.get(key) is int: return {"error": "Attack assignment IDs and amounts must be integers."}
		var model: int = entry.model
		var target: int = entry.target
		if not state.units.has(model) or state.units[model].wounds <= 0 or state.units[model].squad != squad: return {"error": "Assign only living models in the selected unit."}
		if not state.squads.has(target) or state.squads[target].owner == state.squads[squad].owner or Geometry.alive(state, target).is_empty(): return {"error": "Select a living enemy target unit."}
		if not melee:
			var elevation_error := ranged_elevation_error(state, model, target)
			if not elevation_error.is_empty(): return {"error": elevation_error}
		if entry.amount <= 0 or entry.amount > 1000: return {"error": "Assign a positive number of attacks."}
		if target not in legal_targets(state, model, melee): return {"error": "Model %d cannot target unit %d." % [model, target]}
		var pair := "%d:%d" % [model, target]
		if pairs.has(pair): return {"error": "Combine duplicate model/target assignments into one row."}
		pairs[pair] = true
		totals[model] = int(totals.get(model, 0)) + entry.amount
		if not melee and totals[model] != 1: return {"error": "A ranged weapon must target one unit with all of its attacks."}
		if target not in order: order.append(target)
		var cover := false
		var rapid_fire_active := false
		var sight: Dictionary = {}
		if not melee:
			sight = Terrain.targeting(state, model, target)
			cover = sight.cover
			rapid_fire_active = Doctrines.rapid_fire_active(state, squad, weapon, sight.distance)
		var skill_characteristic := "WS" if melee else "BS"
		var ignore_skill_modifiers := DetachmentStratagems.might_ignore_active(state, squad) or DetachmentStratagems.unbowed_conviction_active(state, squad) or DetachmentStratagems.spoor_of_the_unholy_active(state, squad) or UnitAbilities.Techmarine.characteristic_modifier_ignore_active(state, model) or UnitAbilities.has(state, squad, "deathwing")
		var skill_modifier := WeaponCharacteristics.modifier(state, squad, model, skill_characteristic)
		var plunging_details: Dictionary = {}
		var plunging_fire := false
		if not melee:
			plunging_details = Terrain.plunging_fire_details(state, model, target, sight)
			plunging_fire = bool(plunging_details.get("applies", false))
		if plunging_fire: skill_modifier += 1
		if UnitAbilities.slayer_oath_active(state, squad, target): skill_modifier = maxi(0, skill_modifier)
		var skill_resolution := _resolve_skill_with_set(state, squad, melee, weapon.get("skill"), skill_modifier, ignore_skill_modifiers)
		var effective_skill: Variant = skill_resolution.value
		var judgement_applies := UnitAbilities.Techmarine.judgement_applies(state, model, target)
		var key := "%d:%s:%s:%s:%s:%s" % [target, str(cover), str(rapid_fire_active), str(effective_skill), str(plunging_fire), str(judgement_applies)]
		if not batches.has(key): batches[key] = {"target": target, "cover": cover, "rapid_fire_active": rapid_fire_active, "skill": effective_skill, "skill_pipe": skill_resolution.get("pipe", {}), "plunging_fire": plunging_fire, "plunging_details": plunging_details, "judgement_applies": judgement_applies, "target_visible": bool(sight.get("visible", false)) if not melee else true, "count": 0}
		batches[key].count += entry.amount
	if melee:
		for model: int in Geometry.alive(state, squad):
			if not legal_targets(state, model, true).is_empty() and int(totals.get(model, 0)) != int(weapon.attacks):
				return {"error": "Allocate all %d melee attacks for model %d before resolving." % [weapon.attacks, model]}
	var prepared: Array[Dictionary] = []
	for target: int in order:
		for key: String in batches:
			var batch: Dictionary = batches[key]
			if batch.target != target: continue
			var profile := weapon.duplicate(true)
			var context := {"weapon_count": batch.count, "use_lethal_hits": lethal, "hit_modifier": Awakened.hit_bonus(state, squad) + AncientFury.hit_bonus(state, squad) + DetachmentStratagems.suppression_hit_modifier(state, squad), "target_visible": bool(batch.get("target_visible", false))}
			context.hit_modifier += UnitAbilities.slayer_oath_hit_bonus(state, squad, melee)
			context.martial_paragon = MarineEnhancements.martial_paragon_active(state, squad)
			var walking_fortress := not melee and Doctrines.walking_fortress(state, squad)
			if walking_fortress:
				profile.keywords.erase("heavy")
				if not EffectDescriptorEngine.is_authoritative("gravis-hit"):
					context.hit_modifier += 1
			context.merge(Oath.context(state, squad, target), true)
			if UnitAbilities.slayer_oath_active(state, squad, target):
				var oathbound_bonus := UnitAbilities.slayer_oath_hit_bonus(state, squad, melee)
				context.hit_modifier = maxi(context.hit_modifier - oathbound_bonus, 0) + oathbound_bonus
				context.wound_modifier = UnitAbilities.slayer_oath_wound_bonus(state, squad, target, melee)
			if Doctrines.enduring_vengeance(state, squad) and not CoreReactions.overwatch_shooter(state, squad) \
					and not EffectDescriptorEngine.is_authoritative("ironclad-hit-reroll"): context.hit_reroll = "ones"
			if MarineEnhancements.venerable_hit_reroll(state, squad) and not CoreReactions.overwatch_shooter(state, squad): context.hit_reroll = _combine_rerolls(str(context.get("hit_reroll", "none")), "ones")
			if UnitAbilities.wisdom_of_the_ancients_active(state, squad) and not CoreReactions.overwatch_shooter(state, squad): context.hit_reroll = _combine_rerolls(str(context.get("hit_reroll", "none")), "ones")
			var reroll_mode := UnitAbilities.implacable_mode(state, squad, target) if UnitAbilities.enabled(state) else Implacable.mode(state, squad, target)
			if reroll_mode == "failed":
				context.free_wound_reroll = true
				context.free_wound_reroll_source = "Implacable Eradication"
			elif reroll_mode != "none":
				context.wound_reroll = reroll_mode
			if bool(batch.get("judgement_applies", false)): context.wound_reroll = _combine_wound_rerolls(str(context.get("wound_reroll", "none")), "all")
			context.target_model_count = Geometry.alive(state, target).size()
			context.target_engaged = Queue.engaged(state, target)
			if melee:
				var target_keywords := Traits.target_keywords(state, target)
				if MarineEnhancements.furious_assault_active(state, squad) and "MONSTER" not in target_keywords and "VEHICLE" not in target_keywords:
					profile.keywords["sustained-hits"] = int(profile.keywords.get("sustained-hits", 0)) + 1
			if MarineEnhancements.champion_of_the_deathwing_active(state, squad) and VowedTarget.target_in_vowed_range(state, int(state.squads[squad].get("owner", -1)), target):
				profile.keywords["sustained-hits"] = maxi(int(profile.keywords.get("sustained-hits", 0)), 1)
			if melee:
				profile.attacks = batch.count
				context.weapon_count = 1
			else:
				context.distance_inches = 0.0 if batch.rapid_fire_active else float(weapon.range_inches)
				context.rapid_fire_active = batch.rapid_fire_active
				context.benefit_of_cover = batch.cover
				context.heavy_eligible = not state.squads[squad].set_up_this_turn and state.squads[squad].moved_distance <= 3.0
				context.plunging_fire = bool(batch.get("plunging_fire", false))
				var plunging_details_value: Variant = batch.get("plunging_details", null)
				if plunging_details_value is Dictionary:
					var plunging_details: Dictionary = plunging_details_value
					context["plunging_fire_details"] = plunging_details.duplicate(true)
			profile.skill = batch.skill
			var batch_skill_pipe: Variant = batch.get("skill_pipe", null)
			if batch_skill_pipe is Dictionary:
				var skill_pipe: Dictionary = batch_skill_pipe
				if not skill_pipe.is_empty(): context["skill_pipe"] = skill_pipe
			if UnitAbilities.has(state, squad, "deathwing"): context.hit_modifier = 0
			var legacy_models := Geometry.alive(state, squad)
			var legacy_model := int(legacy_models[0]) if not legacy_models.is_empty() else -1
			context["declarative_effects"] = EffectDescriptorEngine.apply_to_combat(state, squad, target, legacy_model, melee, context, profile)
			context["modifier_breakdown"] = _modifier_breakdown(context, profile, defender(state, target, melee), weapon)
			var error := Attacks._validate(profile, defender(state, target, melee), context)
			if not error.is_empty(): return {"error": error}
			var count: int = profile.attacks * context.weapon_count
			if batch.rapid_fire_active and profile.keywords.has("rapid-fire"): count += Attacks.RandomStat.spec(profile.keywords["rapid-fire"]).maximum * context.weapon_count
			if count > 1000: return {"error": "Attack pool exceeds prototype limit."}
			prepared.append({"target": target, "weapon": profile, "context": context})
	return {"error": "", "batches": prepared, "targets": order, "hazardous_count": totals.size() if weapon.keywords.get("hazardous", false) else 0}

static func resolve(state: Dictionary, prepared: Dictionary, roller: Callable, melee: bool = false) -> Dictionary:
	var working := state.duplicate(true)
	Allocation.start(working, prepared, 0, 0, [], melee, true, false)
	var result := Allocation.pump(working, roller)
	if not result.error.is_empty(): return result
	var pending: Dictionary = working.pending_attack
	return {"error": "", "units": working.units, "pools": pending.pools, "damage": pending.damage, "killed": pending.killed}
