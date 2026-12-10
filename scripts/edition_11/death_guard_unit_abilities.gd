extends RefCounted
## Death Guard datasheet unit abilities (Wahapedia 11e snapshot 20261031T053336Z).
## Bounded Track A layer: every standard datasheet ability is wired to a
## faction_registry hook or exposed as an explicit helper for its owning timing.
## Nurgle's Gift / Afflicted resolution is duplicated locally (range, objectives and
## persistent ability marks) so the rules module can preload this layer without a cycle.
const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const Objectives = preload("res://scripts/edition_11/objectives.gd")
const ID := "death-guard-11e-datasheet-abilities-v1"
const DEFINITION_PREFIX := "40kdc:11e:death-guard:"
const STATE_KEY := "death_guard_datasheets"
const BLOAT_DRONE_SLUGS: Array[String] = [
	"foetid-bloat-drone",
	"foetid-bloat-drone-with-heavy-blight-launcher",
]
const DAEMON_PRINCE_SLUGS: Array[String] = ["daemon-prince-of-nurgle"]
# --- Shared lookups ---
static func enabled(state: Dictionary) -> bool:
	return bool(state.get("death_guard", {}).get("enabled", false))
static func ensure_state(state: Dictionary) -> void:
	var bucket := _bucket(state)
	for key: String in [
		"afflicted", "used_once", "phase_marks", "unholy_resilience",
		"infected_outbreak", "extraction_of_fresh_disease", "pestilent_fallout",
		"nurgles_rot", "virulent_blessing", "blinding_spray", "inflamed_infections",
	]:
		if not bucket.has(key):
			bucket[key] = {}
static func _bucket(state: Dictionary) -> Dictionary:
	if not state.has(STATE_KEY):
		state[STATE_KEY] = {}
	return state[STATE_KEY]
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
static func _squad_is_death_guard(state: Dictionary, squad: int) -> bool:
	for unit: Dictionary in _units(state, squad, false):
		if str(unit.get("definition_id", "")).begins_with(DEFINITION_PREFIX):
			return true
		if _has_keyword(unit, "DEATH GUARD"):
			return true
	return false
static func _owner(state: Dictionary, squad: int) -> int:
	return int(state.get("squads", {}).get(squad, {}).get("owner", -1))
static func _charged(state: Dictionary, squad: int) -> bool:
	return bool(state.get("squads", {}).get(squad, {}).get("charged", false))
static func _leading(state: Dictionary, squad: int, slug: String) -> bool:
	var has_source := false
	var has_bodyguard := false
	var attached := bool(state.get("squads", {}).get(squad, {}).get("attached", false))
	for unit: Dictionary in _units(state, squad, false):
		var role := str(unit.get("attachment_role", ""))
		if _slug(unit) == slug:
			if int(unit.get("wounds", 0)) > 0 and (role in ["leader", "support"] or not attached):
				has_source = true
		elif role == "bodyguard" or (role not in ["leader", "support"]):
			has_bodyguard = true
	return has_source and has_bodyguard
static func _character_leading(state: Dictionary, squad: int) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		if str(unit.get("attachment_role", "")) in ["leader", "support"] and _has_keyword(unit, "CHARACTER"):
			return true
	return false
static func _starting_strength(state: Dictionary, squad: int) -> int:
	var all_units := _units(state, squad, false)
	var recorded := int(state.get("squads", {}).get(squad, {}).get("starting_strength", all_units.size()))
	return maxi(all_units.size(), recorded)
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
static func _within_enemy_aura(state: Dictionary, target_squad: int, source_slug: String, maximum: float) -> bool:
	var owner := _owner(state, target_squad)
	for unit_key: Variant in state.get("units", {}):
		var source: Dictionary = state.units[unit_key]
		if int(source.get("owner", -2)) == owner or int(source.get("wounds", 0)) <= 0:
			continue
		if _slug(source) != source_slug:
			continue
		for member: Dictionary in _units(state, target_squad, true):
			if Geometry.edge(source, member) <= maximum + 0.001:
				return true
	return false
static func _within_engagement_of_slug(state: Dictionary, squad: int, enemy_slug: String) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		for enemy_key: Variant in state.get("units", {}):
			var enemy: Dictionary = state.units[enemy_key]
			if int(enemy.get("owner", -2)) == int(unit.get("owner", -1)):
				continue
			if int(enemy.get("wounds", 0)) <= 0 or _slug(enemy) != enemy_slug:
				continue
			if Geometry.within_engagement(unit, enemy):
				return true
	return false
static func _model_has_two_melee_weapons(unit: Dictionary) -> bool:
	return unit.get("melee_weapons", []) is Array and (unit.get("melee_weapons", []) as Array).size() >= 2
static func _phase(state: Dictionary, name: String) -> bool:
	return str(state.get("phase", "")) == name
static func _marker_active(state: Dictionary, key: String, squad: int) -> bool:
	var record: Variant = state.get(STATE_KEY, {}).get(key, {}).get(squad, {})
	if not record is Dictionary:
		return false
	return int(record.get("turn", -1)) == int(state.get("turn", -2))
static func _set_marker(state: Dictionary, key: String, squad: int) -> void:
	var bucket := _bucket(state)
	if not bucket.has(key):
		bucket[key] = {}
	bucket[key][squad] = {"turn": int(state.get("turn", 0))}
static func _clear_marker(state: Dictionary, key: String) -> void:
	if state.get(STATE_KEY, {}).has(key):
		state[STATE_KEY][key] = {}
# --- Afflicted bookkeeping (shared with death_guard_rules.gd) ---
static func mark_afflicted(state: Dictionary, target_squad: int, until_turn: int = -1) -> void:
	var bucket := _bucket(state)
	if not bucket.has("afflicted"):
		bucket["afflicted"] = {}
	var expiry := until_turn
	if expiry < 0:
		expiry = int(state.get("turn", 0)) + 2
	bucket.afflicted[target_squad] = {"until_turn": expiry}
static func is_marked_afflicted(state: Dictionary, target_squad: int) -> bool:
	var record: Variant = state.get(STATE_KEY, {}).get("afflicted", {}).get(target_squad, {})
	if not record is Dictionary:
		return false
	return int(record.get("until_turn", -1)) >= int(state.get("turn", 0))
static func _afflicted(state: Dictionary, target_squad: int) -> bool:
	if is_marked_afflicted(state, target_squad):
		return true
	var target_owner := _owner(state, target_squad)
	var dg_owner := 2 if target_owner == 1 else 1
	var has_dg := false
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("owner", -2)) == dg_owner and int(unit.get("wounds", 0)) > 0 and _squad_is_death_guard(state, int(unit.get("squad", -1))):
			has_dg = true
			break
	if not has_dg:
		return false
	var round_num := int(state.get("round", 1))
	var rng := 3.0 if round_num <= 1 else (6.0 if round_num == 2 else 9.0)
	if bool(state.get("death_guard", {}).get("active_stratagems", {}).get("plaguesurge_%d" % dg_owner, false)):
		rng += 3.0
	rng = minf(12.0, rng + contagion_range_bonus(state, dg_owner))
	var targets := _units(state, target_squad, true)
	if targets.is_empty():
		return false
	for target: Dictionary in targets:
		for unit_key: Variant in state.get("units", {}):
			var unit: Dictionary = state.units[unit_key]
			if int(unit.get("owner", -1)) == dg_owner and int(unit.get("wounds", 0)) > 0 and _squad_is_death_guard(state, int(unit.get("squad", -1))):
				if Geometry.edge(target, unit) <= rng + 0.001:
					return true
		if str(state.get("death_guard", {}).get("detachments", {}).get(dg_owner, "virulent-vectorium")) == "virulent-vectorium":
			for objective: Variant in state.get("mission", {}).get("objectives", []):
				if objective is Dictionary and objective.has("kind") and int(objective.get("controller", -1)) == dg_owner and Objectives.in_range(target, objective):
					return true
	return false
# --- Combat hooks (consumed by faction_registry.gd) ---
static func hit_bonus(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool) -> int:
	if not enabled(state):
		return 0
	var modifier := 0
	# Tank Hunters (Myphitic Blight-hauler): ranged attacks vs MONSTER/VEHICLE.
	if state.get("units", {}).has(model) and _slug(state.units[model]) == "myphitic-blight-hauler":
		if not melee and _target_is_vehicle_or_monster(state, target_squad):
			modifier += 1
	# Mischief Makers (Nurglings): enemy in Engagement Range of Nurglings fights at -1 Hit.
	if melee and _within_engagement_of_slug(state, squad, "death-guard-nurglings"):
		modifier -= 1
	return modifier
static func defender_hit_modifier(state: Dictionary, target_squad: int, melee: bool) -> int:
	if not enabled(state):
		return 0
	# The Destroyer Hive (Typhus leading): melee attacks targeting his unit suffer -1 Hit.
	if melee and _leading(state, target_squad, "typhus"):
		return -1
	return 0
static func hit_reroll(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool, weapon_keywords: Dictionary = {}) -> String:
	if not enabled(state) or melee or not state.get("units", {}).has(model):
		return "none"
	if not _squad_is_death_guard(state, squad):
		return "none"
	# Blight Bombardment (Lord of Virulence): marked target, re-roll 1s; Blast weapons re-roll all.
	if _marker_active(state, "blight_bombardment_target", target_squad):
		if bool(weapon_keywords.get("blast", false)):
			return "all"
		return "ones"
	return "none"
static func wound_reroll(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool) -> String:
	if not enabled(state):
		return "none"
	# Virulent Aura (Lord of Virulence leading): ranged attacks re-roll the Wound roll.
	if not melee and _leading(state, squad, "lord-of-virulence"):
		return "all"
	# Fire Support (Chaos Rhino): units that disembarked this turn re-roll Wounds vs the marked unit.
	if _squad_disembarked_this_turn(state, squad) and _marker_active(state, "fire_support_target", target_squad):
		return "all"
	# Death's Heads (Plague Drones): Plague Legions attacks vs the marked unit re-roll the Wound roll.
	if state.get("units", {}).has(model) and _has_keyword(state.units[model], "PLAGUE LEGIONS"):
		if _marker_active(state, "deaths_heads_target", target_squad):
			return "all"
	return "none"
static func attacker_wound_modifier(state: Dictionary, _squad: int, model: int, target_squad: int, melee: bool) -> int:
	if not enabled(state) or not state.get("units", {}).has(model):
		return 0
	var unit: Dictionary = state.units[model]
	var slug := _slug(unit)
	var modifier := 0
	# Diseased Malice (Helbrute): +1 Wound against an Afflicted unit.
	if slug == "death-guard-helbrute" and _afflicted(state, target_squad):
		modifier += 1
	# Tank Hunters (Myphitic Blight-hauler): +1 Wound against MONSTER/VEHICLE in the Shooting phase.
	if not melee and slug == "myphitic-blight-hauler" and _target_is_vehicle_or_monster(state, target_squad):
		modifier += 1
	return modifier
static func free_damage_reroll(_state: Dictionary, _model: int, _target_squad: int, _melee: bool) -> bool:
	# No current Death Guard datasheet grants a free Damage re-roll.
	return false
static func apply_weapon_bonuses(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool, profile: Dictionary) -> void:
	if not enabled(state):
		return
	var keywords: Dictionary = profile.get("keywords", {}) if profile.get("keywords") is Dictionary else {}
	var unit: Dictionary = state.get("units", {}).get(model, {})
	var slug := _slug(unit)
	# Froth-spattered Frenzy (Helbrute): +2 Attacks with its two melee weapons.
	if melee and slug == "death-guard-helbrute" and _model_has_two_melee_weapons(unit):
		if profile.get("attacks") is int:
			profile["attacks"] = int(profile.get("attacks", 1)) + 2
	# Vector of Disease (Lord of Contagion leading): melee weapons gain Sustained Hits 1 and Lance.
	if melee and _leading(state, squad, "lord-of-contagion"):
		keywords["sustained-hits"] = maxi(int(keywords.get("sustained-hits", 0)), 1)
		keywords["lance"] = true
	# Gift of Contagion (Malignant Plaguecaster leading): attacks vs Afflicted gain Sustained Hits 1.
	if _leading(state, squad, "malignant-plaguecaster") and _afflicted(state, target_squad):
		keywords["sustained-hits"] = maxi(int(keywords.get("sustained-hits", 0)), 1)
	# Foul Infusion (Biologus Putrifier leading): weapons gain Lethal Hits.
	if _leading(state, squad, "biologus-putrifier"):
		keywords["lethal-hits"] = true
	# Blistering Fusillade (Blightlord Terminators at 5+ or led): +1 S/AP vs Afflicted.
	if not melee and slug == "blightlord-terminators" and _afflicted(state, target_squad):
		if _starting_strength(state, squad) >= 5 or _character_leading(state, squad):
			if profile.get("strength") is int:
				profile["strength"] = int(profile.get("strength", 1)) + 1
			profile["ap"] = int(profile.get("ap", 0)) - 1
	# Hail of Corrosive Disease (Chaos Predator Destructor): friendly Death Guard ranged attacks vs marked target, AP +1.
	if not melee and _marker_active(state, "hail_of_corrosive_disease_target", target_squad):
		if _squad_is_death_guard(state, squad):
			profile["ap"] = int(profile.get("ap", 0)) - 1
	# Virulent Blessing (Rotigus): Plague Legions attacks vs the marked unit gain +1 Damage.
	if _marker_active(state, "virulent_blessing_target", target_squad):
		if _has_keyword(unit, "PLAGUE LEGIONS") and profile.get("damage") is int:
			profile["damage"] = int(profile.get("damage", 1)) + 1
	profile["keywords"] = keywords
static func _target_is_vehicle_or_monster(state: Dictionary, target_squad: int) -> bool:
	return _squad_has_keyword(state, target_squad, "MONSTER") or _squad_has_keyword(state, target_squad, "VEHICLE")
# --- Movement, charge, cover and defence hooks ---
static func charge_modifier(state: Dictionary, squad: int) -> int:
	if not enabled(state):
		return 0
	# Instrument of Chaos: +1 to Charge rolls for the bearer's unit.
	for unit: Dictionary in _units(state, squad, true):
		if bool(unit.get("we_instrument_of_chaos", false)):
			return 1
	return 0
static func tocsin_of_misery_applies(state: Dictionary, target_squad: int) -> bool:
	if not enabled(state) or not _below_starting_strength(state, target_squad):
		return false
	return _within_enemy_aura(state, target_squad, "noxious-blightbringer", 9.0)
static func tocsin_of_misery_test_modifier(state: Dictionary, target_squad: int) -> int:
	if not tocsin_of_misery_applies(state, target_squad):
		return 0
	return -1 if _squad_has_keyword(state, target_squad, "PSYKER") else 0
static func can_reroll_advance(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _leading(state, squad, "noxious-blightbringer")
static func can_reroll_charge(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _leading(state, squad, "noxious-blightbringer")
static func charge_after_advance(_state: Dictionary, _squad: int) -> bool:
	# No current Death Guard datasheet grants Charge after Advance.
	return false
static func move_bonus(state: Dictionary, squad: int) -> float:
	if not enabled(state):
		return 0.0
	# Sickening Vitality (Noxious Blightbringer leading): +1 Move.
	if _leading(state, squad, "noxious-blightbringer"):
		return 1.0
	return 0.0
static func move_penalty(state: Dictionary, squad: int) -> float:
	if not enabled(state):
		return 0.0
	var penalty := 0.0
	# Pestilent Fallout (Malignant Plaguecaster): the enfeebled unit loses 2 Move.
	var fallout: Variant = state.get(STATE_KEY, {}).get("pestilent_fallout", {}).get(squad, {})
	if fallout is Dictionary and int(fallout.get("until_turn", -1)) >= int(state.get("turn", 0)):
		penalty += 2.0
	# Deluge of Nurgle (Rotigus aura): enemy units within 6 lose 2 Move.
	if _within_enemy_aura(state, squad, "death-guard-rotigus", 6.0):
		penalty += 2.0
	return penalty
static func unit_has_stealth(_state: Dictionary, _target_squad: int) -> bool:
	# No current Death Guard datasheet grants Stealth.
	return false
static func unit_has_cover(state: Dictionary, target_squad: int) -> bool:
	if not enabled(state):
		return false
	# Miasma of Pestilence (Daemon Prince of Nurgle): friendly Death Guard within 6 have Benefit of Cover.
	if _squad_is_death_guard(state, target_squad) and _within_aura(state, target_squad, "daemon-prince-of-nurgle", 6.0):
		return true
	# Diseased Cover (Miasmic Malignifier): the flow marks a model that is not fully visible because of the fortification.
	return bool(state.get("squads", {}).get(target_squad, {}).get("diseased_cover", false))
static func ignores_cover(state: Dictionary, _squad: int, target_squad: int, melee: bool) -> bool:
	if not enabled(state) or melee:
		return false
	# Barrage of Filth (Defiler): the marked unit cannot have Benefit of Cover.
	return _marker_active(state, "barrage_of_filth_target", target_squad)
static func leadership_override(state: Dictionary, squad: int, base_ld: int) -> int:
	if not enabled(state):
		return base_ld
	# Daemonic Icon: models in the bearer's unit have Leadership 6+.
	for unit: Dictionary in _units(state, squad, true):
		if bool(unit.get("we_daemonic_icon", false)) or bool(unit.get("has_daemonic_icon", false)):
			return mini(base_ld, 6)
	return base_ld
static func feels_no_pain_for_unit(state: Dictionary, unit: Dictionary) -> Array:
	var result: Array = []
	if not enabled(state):
		return result
	# Silent Bodyguard (Deathshroud Terminators): a leading CHARACTER has Feel No Pain 4+.
	if str(unit.get("attachment_role", "")) in ["leader", "support"] and _has_keyword(unit, "CHARACTER"):
		var squad := int(unit.get("squad", -1))
		if _squad_has_slug(state, squad, "deathshroud-terminators"):
			result.append({"target": 4, "against": "any"})
	return result
static func oc_bonus(state: Dictionary, model_id: int) -> int:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return 0
	var model: Dictionary = state.units[model_id]
	var squad := int(model.get("squad", -1))
	var bonus := 0
	# Unclean Icon (Icon Bearer leading): +1 OC to models in that unit.
	if _leading(state, squad, "icon-bearer"):
		bonus += 1
	# Extraction of Fresh Disease (Biologus Putrifier): +6 OC once its unit has destroyed an enemy in melee.
	if _slug(model) == "biologus-putrifier" and bool(state.get(STATE_KEY, {}).get("extraction_of_fresh_disease", {}).get(squad, false)):
		bonus += 6
	# Deluge of Nurgle (Rotigus aura): enemy models within 6 have -1 OC.
	if _within_enemy_aura(state, squad, "death-guard-rotigus", 6.0):
		bonus -= 1
	return bonus
static func ignores_bs_modifiers(state: Dictionary, squad: int, _melee: bool) -> bool:
	# Malicious Calculations (Tallyman leading): ignore BS/WS and Hit roll modifiers.
	return enabled(state) and _leading(state, squad, "tallyman")
static func shoot_after_fallback(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Hovering Death (Foetid Bloat-drone): shoot after Falling Back.
	for slug: String in BLOAT_DRONE_SLUGS:
		if _squad_has_slug(state, squad, slug):
			return true
	return false
static func charge_after_fallback(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	return shoot_after_fallback(state, squad)
static func target_blocked(state: Dictionary, squad: int, target_squad: int, melee: bool, phase: String) -> bool:
	if not enabled(state) or melee or phase != "shooting":
		return false
	# Shroud of Disease (Lord of Poxes leading): the unit cannot be targeted outside 18".
	if not _leading(state, target_squad, "lord-of-poxes"):
		return false
	return not _within_range(state, squad, target_squad, 18.0)
static func stratagem_cp_discount(state: Dictionary, player: int, squad: int, _stratagem_id: String = "") -> int:
	if not enabled(state):
		return 0
	# Fevered Strategist (Daemon Prince of Nurgle): once per battle round, -1 CP.
	var key := "fevered-strategist:%d:%d" % [player, int(state.get("battle_round", 1))]
	if int(state.get(STATE_KEY, {}).get("used_once", {}).get(key, 0)) > 0:
		return 0
	if not _squad_is_death_guard(state, squad):
		return 0
	if _within_aura(state, squad, "daemon-prince-of-nurgle", 12.0):
		return 1
	return 0
static func consume_stratagem_cp_discount(state: Dictionary, player: int, _squad: int, _stratagem_id: String = "") -> void:
	if not enabled(state):
		return
	var bucket := _bucket(state)
	if not bucket.has("used_once"):
		bucket["used_once"] = {}
	var key := "fevered-strategist:%d:%d" % [player, int(state.get("battle_round", 1))]
	bucket.used_once[key] = 1
static func _squad_disembarked_this_turn(state: Dictionary, squad: int) -> bool:
	var record: Dictionary = state.get("squads", {}).get(squad, {})
	if bool(record.get("disembarked_this_turn", false)):
		return true
	return record.has("disembarked_from")
# --- Datasheet helpers with interactive timing ---
static func mark_infused_blessings(state: Dictionary, shooter_squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, shooter_squad, "plague-marines"):
		return {"error": "Infused with the Blessings of Nurgle requires Plague Marines."}
	if not _phase(state, "shooting"):
		return {"error": "Infused with the Blessings of Nurgle is used after this unit has shot."}
	if not _squad_is_death_guard(state, shooter_squad):
		return {"error": "Infused with the Blessings of Nurgle requires a Death Guard unit."}
	mark_afflicted(state, target_squad)
	return {"ok": true, "afflicted": target_squad}
static func icon_of_despair_leadership_modifier(state: Dictionary, target_squad: int) -> int:
	if not enabled(state):
		return 0
	# Icon of Despair (Aura): enemy within 6" of a bearer has -1 Leadership.
	var owner := _owner(state, target_squad)
	for unit_key: Variant in state.get("units", {}):
		var bearer: Dictionary = state.units[unit_key]
		if int(bearer.get("owner", -2)) == owner or int(bearer.get("wounds", 0)) <= 0:
			continue
		if not (bool(bearer.get("we_icon_of_despair", false)) or bool(bearer.get("has_icon_of_despair", false))):
			continue
		for target: Dictionary in _units(state, target_squad, true):
			if Geometry.edge(bearer, target) <= 6.001:
				return -1
	return 0
static func mark_fire_support(state: Dictionary, rhino_squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, rhino_squad, "death-guard-chaos-rhino"):
		return {"error": "Fire Support requires a Chaos Rhino."}
	if not _phase(state, "shooting"):
		return {"error": "Fire Support is used after this model has shot."}
	_set_marker(state, "fire_support_target", target_squad)
	return {"ok": true, "target": target_squad}
static func lethal_ichor_mortal_wounds(state: Dictionary, squad: int, roller: Callable, maximum_dice: int = 6) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "death-guard-chaos-spawn"):
		return 0
	var mortals := 0
	for _i in range(clampi(maximum_dice, 0, 6)):
		if int(roller.call()) >= 4:
			mortals += 1
	return mortals
static func assault_ramp_allows_assault_disembark(state: Dictionary, transport_squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, transport_squad, "death-guard-chaos-land-raider"):
		return false
	return bool(state.get("squads", {}).get(transport_squad, {}).get("made_normal_move", false))
static func metalophagic_infection_mortal_wounds(state: Dictionary, shooter_squad: int, target_squad: int, d6_roller: Callable, d3_roller: Callable) -> int:
	if not enabled(state) or not _squad_has_slug(state, shooter_squad, "death-guard-chaos-predator-annihilator"):
		return 0
	if not _target_is_vehicle_or_monster(state, target_squad):
		return 0
	var roll := int(d6_roller.call()) + (1 if _afflicted(state, target_squad) else 0)
	if roll < 5:
		return 0
	return clampi(int(d3_roller.call()), 1, 3)
static func death_guard_defenders_active(state: Dictionary, model_id: int) -> bool:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return false
	var prince: Dictionary = state.units[model_id]
	if _slug(prince) != "daemon-prince-of-nurgle":
		return false
	if int(prince.get("wounds", 0)) <= 0:
		return false
	var owner := int(prince.get("owner", -1))
	for unit_key: Variant in state.get("units", {}):
		var other: Dictionary = state.units[unit_key]
		if int(unit_key) == model_id or int(other.get("owner", -2)) != owner or int(other.get("wounds", 0)) <= 0:
			continue
		if _squad_is_death_guard(state, int(other.get("squad", -1))) and _has_keyword(other, "INFANTRY"):
			if Geometry.edge(prince, other) <= 3.001:
				return true
	return false
static func eater_plague_mortal_wounds(state: Dictionary, typhus_squad: int, target_squad: int, roller: Callable, damage_roller: Callable = Callable()) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, typhus_squad, "typhus"):
		return {"error": "Eater Plague requires Typhus."}
	if not _phase(state, "shooting"):
		return {"error": "Eater Plague is used in your Shooting phase."}
	if not _within_range(state, typhus_squad, target_squad, 18.0):
		return {"error": "Eater Plague target must be within 18\"."}
	var roll := clampi(int(roller.call()) if roller.is_valid() else 1, 1, 6)
	var damage_die := clampi(int(damage_roller.call()) if damage_roller.is_valid() else 1, 1, 6)
	var d3 := clampi(int(ceil(damage_die / 2.0)), 1, 3)
	if roll == 1:
		return {"ok": true, "self_mortal_wounds": d3, "target_mortal_wounds": 0}
	if roll <= 5:
		return {"ok": true, "self_mortal_wounds": 0, "target_mortal_wounds": damage_die}
	return {"ok": true, "self_mortal_wounds": 0, "target_mortal_wounds": 3 + d3}
static func mark_pestilent_fallout(state: Dictionary, caster_squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, caster_squad, "malignant-plaguecaster"):
		return {"error": "Pestilent Fallout requires a Malignant Plaguecaster."}
	if not _squad_has_keyword(state, target_squad, "INFANTRY"):
		return {"error": "Pestilent Fallout can only enfeeble an INFANTRY unit."}
	var bucket := _bucket(state)
	if not bucket.has("pestilent_fallout"):
		bucket["pestilent_fallout"] = {}
	bucket.pestilent_fallout[target_squad] = {"until_turn": int(state.get("turn", 0)) + 2}
	return {"ok": true, "enfeebled": target_squad}
static func curse_of_the_walking_pox_return(state: Dictionary, squad: int, destroyed_enemy_models: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "poxwalkers"):
		return {"error": "Curse of the Walking Pox requires Poxwalkers."}
	if destroyed_enemy_models < 1:
		return {"error": "No eligible enemy model was destroyed."}
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("squad", -1)) != squad or int(unit.get("wounds", 0)) > 0:
			continue
		if _slug(unit) != "poxwalkers":
			continue
		unit.wounds = maxi(1, int(unit.get("max_wounds", 1)))
		return {"ok": true, "returned": true}
	return {"error": "No destroyed Poxwalker model to return."}
static func activate_blinding_spray(state: Dictionary, squad: int, model_id: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "foul-blightspawn"):
		return {"error": "Blinding Spray requires a Foul Blightspawn."}
	if not _phase(state, "fight"):
		return {"error": "Blinding Spray is used in the Fight phase."}
	var key := "blinding-spray:%d" % model_id
	var bucket := _bucket(state)
	if not bucket.has("used_once"):
		bucket["used_once"] = {}
	if int(bucket.used_once.get(key, 0)) > 0:
		return {"error": "Blinding Spray has already been used by this model."}
	bucket.used_once[key] = 1
	_set_marker(state, "blinding_spray", squad)
	return {"ok": true}
static func blinding_spray_fights_first(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _marker_active(state, "blinding_spray", squad)
static func putrefying_stink_blocks(state: Dictionary, enemy_squad: int, destination: Vector2, starting: bool) -> bool:
	if not enabled(state):
		return false
	var radius := 9.0
	for unit_key: Variant in state.get("units", {}):
		var source: Dictionary = state.units[unit_key]
		if _slug(source) != "foul-blightspawn" or int(source.get("wounds", 0)) <= 0:
			continue
		if int(source.get("owner", -2)) == _owner(state, enemy_squad):
			continue
		var distance: float = source.position.distance_to(destination)
		if distance <= radius + 0.001:
			return true
	if not starting:
		for unit: Dictionary in _units(state, enemy_squad, true):
			for source_key: Variant in state.get("units", {}):
				var source: Dictionary = state.units[source_key]
				if _slug(source) != "foul-blightspawn" or int(source.get("wounds", 0)) <= 0:
					continue
				if int(source.get("owner", -2)) == _owner(state, enemy_squad):
					continue
				if Geometry.edge(source, unit) <= radius + 0.001:
					return true
	return false
static func foul_infusion_critical_hit_threshold(state: Dictionary, squad: int) -> int:
	if not enabled(state) or not _leading(state, squad, "biologus-putrifier"):
		return 6
	return 5
static func record_extraction_of_fresh_disease(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "biologus-putrifier"):
		return {"error": "Extraction of Fresh Disease requires a Biologus Putrifier."}
	var bucket := _bucket(state)
	if not bucket.has("extraction_of_fresh_disease"):
		bucket["extraction_of_fresh_disease"] = {}
	bucket.extraction_of_fresh_disease[squad] = true
	return {"ok": true}
static func tainted_narthecium_return_bodyguard(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _leading(state, squad, "plague-surgeon"):
		return {"error": "Tainted Narthecium requires a Plague Surgeon leading a unit."}
	if not _phase(state, "command"):
		return {"error": "Tainted Narthecium is used in your Command phase."}
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("squad", -1)) != squad or int(unit.get("wounds", 0)) > 0:
			continue
		if str(unit.get("attachment_role", "")) != "bodyguard":
			continue
		unit.wounds = maxi(1, int(unit.get("max_wounds", 1)))
		return {"ok": true, "returned": true}
	return {"error": "No destroyed Bodyguard model to return."}
static func unholy_resilience_return(state: Dictionary, squad: int, model_id: int, roller: Callable) -> Dictionary:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return {"error": "Unholy Resilience requires a Lord of Contagion model."}
	var unit: Dictionary = state.units[model_id]
	if _slug(unit) != "lord-of-contagion" or int(unit.get("squad", -1)) != squad or int(unit.get("wounds", 0)) > 0:
		return {"error": "Unholy Resilience requires a destroyed Lord of Contagion."}
	var bucket := _bucket(state)
	if not bucket.has("unholy_resilience"):
		bucket["unholy_resilience"] = {}
	var key := "unholy-resilience:%d" % model_id
	if int(bucket.unholy_resilience.get(key, 0)) > 0:
		return {"error": "Unholy Resilience has already returned this model."}
	bucket.unholy_resilience[key] = 1
	if int(roller.call()) < 2:
		return {"ok": true, "returned": false}
	unit.wounds = mini(3, int(unit.get("max_wounds", 3)))
	return {"ok": true, "returned": true}
static func activate_inflamed_infections(state: Dictionary, squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "plague-surgeon"):
		return {"error": "Inflamed Infections requires a Plague Surgeon."}
	if not _phase(state, "fight"):
		return {"error": "Inflamed Infections is used at the start of the Fight phase."}
	if not _within_range(state, squad, target_squad, 2.0):
		return {"error": "Inflamed Infections target must be within Engagement Range."}
	_set_marker(state, "inflamed_infections", target_squad)
	return {"ok": true, "target": target_squad}
static func inflamed_infections_critical_hit_threshold(state: Dictionary, squad: int, target_squad: int) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "plague-surgeon"):
		return 6
	if not _marker_active(state, "inflamed_infections", target_squad):
		return 6
	return 4 if _below_half_strength(state, target_squad) else 5
static func malicious_calculations_active(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _leading(state, squad, "tallyman")
static func sevenfold_chant_cp(state: Dictionary, squad: int, dice: Array) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "tallyman"):
		return 0
	if not _phase(state, "command"):
		return 0
	var total := 0
	for die: Variant in dice:
		total += int(die)
	return 1 if total >= 7 else 0
static func death_approaches_min_distance(state: Dictionary, enemy_squad: int) -> float:
	if not enabled(state):
		return 0.0
	return 6.0 if _afflicted(state, enemy_squad) else 8.0
static func death_approaches_setup_allowed(state: Dictionary, squad: int, position: Vector2) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "deathshroud-terminators"):
		return false
	var owner := _owner(state, squad)
	for enemy_key: Variant in state.get("squads", {}):
		var enemy := int(enemy_key)
		if int(state.squads[enemy].get("owner", -1)) == owner:
			continue
		var minimum := death_approaches_min_distance(state, enemy)
		for unit: Dictionary in _units(state, enemy, true):
			if unit.position.distance_to(position) <= minimum + 0.001:
				return false
	return true
static func spore_laced_shock_waves(state: Dictionary, shooter_squad: int, target_squad: int, d6_roller: Callable, d3_roller: Callable) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, shooter_squad, "plagueburst-crawler"):
		return {"error": "Spore-laced Shock Waves requires a Plagueburst Crawler."}
	if not _phase(state, "shooting"):
		return {"error": "Spore-laced Shock Waves is used in your Shooting phase."}
	var struck: Array[int] = []
	var mortal_wounds: Dictionary = {}
	var owner := _owner(state, shooter_squad)
	for squad_key: Variant in state.get("squads", {}):
		var squad := int(squad_key)
		if int(state.squads[squad].get("owner", -1)) == owner:
			continue
		if _units(state, squad, true).is_empty():
			continue
		if squad != target_squad and not _within_range(state, target_squad, squad, 3.0):
			continue
		var roll := int(d6_roller.call()) + (1 if _afflicted(state, squad) else 0)
		if roll < 6:
			continue
		struck.append(squad)
		mortal_wounds[squad] = clampi(int(d3_roller.call()), 1, 3)
	return {"ok": true, "struck": struck, "mortal_wounds": mortal_wounds}
static func lord_of_the_death_guard_available(state: Dictionary) -> bool:
	if not enabled(state):
		return false
	var key := "lord-of-the-death-guard:%d" % int(state.get("turn", 0))
	return int(state.get(STATE_KEY, {}).get("used_once", {}).get(key, 0)) == 0
static func consume_lord_of_the_death_guard(state: Dictionary) -> void:
	var bucket := _bucket(state)
	if not bucket.has("used_once"):
		bucket["used_once"] = {}
	bucket.used_once["lord-of-the-death-guard:%d" % int(state.get("turn", 0))] = 1
static func host_of_plagues_mortal_wounds(state: Dictionary, mortarion_squad: int, d6_roller: Callable, d3_roller: Callable) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, mortarion_squad, "mortarion"):
		return {"error": "Host of Plagues requires Mortarion."}
	if not _phase(state, "movement"):
		return {"error": "Host of Plagues is used at the end of your Movement phase."}
	var damage: Dictionary = {}
	var owner := _owner(state, mortarion_squad)
	for squad_key: Variant in state.get("squads", {}):
		var squad := int(squad_key)
		if int(state.squads[squad].get("owner", -1)) == owner or _units(state, squad, true).is_empty():
			continue
		if not _within_range(state, mortarion_squad, squad, 6.0):
			continue
		var roll := int(d6_roller.call()) + (1 if _afflicted(state, squad) else 0)
		if roll >= 3:
			damage[squad] = clampi(int(d3_roller.call()), 1, 3)
	return {"ok": true, "mortal_wounds": damage}
static func diseased_influence_move_distance(state: Dictionary, mortarion_squad: int, death_guard_squad: int, enemy_squad: int) -> float:
	if not enabled(state) or not _squad_has_slug(state, mortarion_squad, "mortarion"):
		return 0.0
	if not _squad_is_death_guard(state, death_guard_squad):
		return 0.0
	if not _within_range(state, mortarion_squad, death_guard_squad, 6.0):
		return 0.0
	if not _within_range(state, death_guard_squad, enemy_squad, 8.0):
		return 0.0
	for unit: Dictionary in _units(state, death_guard_squad, true):
		for enemy_key: Variant in state.get("units", {}):
			var enemy: Dictionary = state.units[enemy_key]
			if int(enemy.get("owner", -2)) == int(unit.get("owner", -1)):
				continue
			if int(enemy.get("wounds", 0)) > 0 and Geometry.within_engagement(unit, enemy):
				return 0.0
	return 5.0
static func boon_of_death_trigger(state: Dictionary, model_id: int, roller: Callable) -> bool:
	if not enabled(state) or not state.get("units", {}).has(model_id) or not _phase(state, "fight"):
		return false
	var model: Dictionary = state.units[model_id]
	var squad := int(model.get("squad", -1))
	if not _squad_is_death_guard(state, squad) or int(model.get("wounds", 0)) > 0:
		return false
	if not _within_aura(state, squad, "mortarion", 6.0):
		return false
	if bool(state.get("squads", {}).get(squad, {}).get("fought", false)):
		return false
	return int(roller.call()) >= 2
static func inflamed_reprisal_allowed(state: Dictionary, death_guard_squad: int, enemy_squad: int) -> bool:
	if not enabled(state) or not _squad_is_death_guard(state, death_guard_squad):
		return false
	if not _phase(state, "shooting") or int(state.get("active", -1)) == _owner(state, death_guard_squad):
		return false
	if not _within_aura(state, death_guard_squad, "mortarion", 6.0):
		return false
	return _within_range(state, death_guard_squad, enemy_squad, 48.0)
static func inflamed_reprisal_bs_modifier(_state: Dictionary) -> int:
	return 1
static func supreme_commander_required(state: Dictionary, owner: int) -> bool:
	if not enabled(state):
		return false
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("owner", -1)) == owner and int(unit.get("wounds", 0)) > 0 and _slug(unit) == "mortarion":
			return true
	return false
static func activate_blight_bombardment(state: Dictionary, squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "lord-of-virulence"):
		return {"error": "Blight Bombardment requires a Lord of Virulence."}
	if not _phase(state, "shooting"):
		return {"error": "Blight Bombardment is used at the start of your Shooting phase."}
	if not _within_range(state, squad, target_squad, 30.0):
		return {"error": "Blight Bombardment target must be within 30\"."}
	_set_marker(state, "blight_bombardment_target", target_squad)
	return {"ok": true, "target": target_squad}
static func mark_hail_of_corrosive_disease(state: Dictionary, squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "death-guard-chaos-predator-destructor"):
		return {"error": "Hail of Corrosive Disease requires a Chaos Predator Destructor."}
	if _target_is_vehicle_or_monster(state, target_squad):
		return {"error": "Hail of Corrosive Disease cannot affect MONSTER or VEHICLE units."}
	_set_marker(state, "hail_of_corrosive_disease_target", target_squad)
	return {"ok": true, "target": target_squad}
static func putrescent_fog_blocks_setup(state: Dictionary, position: Vector2, enemy_owner: int = -1) -> bool:
	if not enabled(state):
		return false
	for unit_key: Variant in state.get("units", {}):
		var source: Dictionary = state.units[unit_key]
		if _slug(source) != "miasmic-malignifier" or int(source.get("wounds", 0)) <= 0:
			continue
		if int(source.get("owner", -2)) == enemy_owner:
			continue
		if source.position.distance_to(position) <= 12.001:
			return true
	return false
static func diseased_cover_marker(state: Dictionary, target_squad: int, has_cover: bool) -> void:
	if not state.get("squads", {}).has(target_squad):
		return
	state.squads[target_squad]["diseased_cover"] = has_cover
static func fortification_engagement_active(state: Dictionary, target_squad: int) -> bool:
	var owner := _owner(state, target_squad)
	var in_fortification_engagement := false
	for unit: Dictionary in _units(state, target_squad, true):
		for other_key: Variant in state.get("units", {}):
			var other: Dictionary = state.units[other_key]
			if int(other.get("owner", -2)) == owner or int(other.get("wounds", 0)) <= 0:
				continue
			if not Geometry.within_engagement(unit, other):
				continue
			if _has_keyword(other, "FORTIFICATION"):
				in_fortification_engagement = true
			else:
				return false
	return in_fortification_engagement
static func fortification_hit_modifier(state: Dictionary, target_squad: int, is_pistol: bool) -> int:
	if not enabled(state) or is_pistol:
		return 0
	return -1 if fortification_engagement_active(state, target_squad) else 0
static func fortification_desperate_escape_exempt(state: Dictionary, target_squad: int) -> bool:
	return enabled(state) and fortification_engagement_active(state, target_squad)
static func malignifier_deployment_valid(part_a: Vector2, part_b: Vector2) -> bool:
	return part_a.distance_to(part_b) <= 1.001
static func horrifying_visage_battle_shock_modifier(state: Dictionary, squad: int, target_squad: int) -> int:
	if not enabled(state) or not _charged(state, squad):
		return 0
	if not _squad_has_slug(state, squad, "daemon-prince-of-nurgle-with-wings"):
		return 0
	if not _within_range(state, squad, target_squad, 2.0):
		return 0
	return -1
static func enfeebling_miasma_applies(state: Dictionary, target_squad: int) -> bool:
	if not enabled(state):
		return false
	if _squad_has_keyword(state, target_squad, "MONSTER") or _squad_has_keyword(state, target_squad, "VEHICLE"):
		return false
	return _within_enemy_aura(state, target_squad, "daemon-prince-of-nurgle-with-wings", 6.0)
static func enfeebling_miasma_desperate_escape_modifier(state: Dictionary, target_squad: int) -> int:
	if not enfeebling_miasma_applies(state, target_squad):
		return 0
	return -1 if bool(state.get("squads", {}).get(target_squad, {}).get("battle_shocked", false)) else 0
static func blessed_icon_of_disease_clear(state: Dictionary, icon_squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, icon_squad, "icon-bearer"):
		return {"error": "Blessed Icon of Disease requires an Icon Bearer."}
	var key := "blessed-icon:%d" % icon_squad
	var bucket := _bucket(state)
	if not bucket.has("used_once"):
		bucket["used_once"] = {}
	if int(bucket.used_once.get(key, 0)) > 0:
		return {"error": "Blessed Icon of Disease has already been used."}
	if not _squad_is_death_guard(state, target_squad):
		return {"error": "Blessed Icon of Disease requires a friendly Death Guard unit."}
	if not bool(state.get("squads", {}).get(target_squad, {}).get("battle_shocked", false)):
		return {"error": "Blessed Icon of Disease requires a Battle-shocked unit."}
	if not _within_range(state, icon_squad, target_squad, 12.0):
		return {"error": "Blessed Icon of Disease target must be within 12\"."}
	bucket.used_once[key] = 1
	state.squads[target_squad]["battle_shocked"] = false
	return {"ok": true}
static func contagion_range_bonus(state: Dictionary, owner: int) -> float:
	if not enabled(state):
		return 0.0
	# Gift of Poxes (Lord of Poxes): add 3" to this model's Contagion Range.
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("owner", -2)) == owner and int(unit.get("wounds", 0)) > 0 and _slug(unit) == "lord-of-poxes":
			return 3.0
	return 0.0
static func explosive_blight_afflict(state: Dictionary, shooter_squad: int, destroyed_squad: int, roller: Callable) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, shooter_squad, "foetid-bloat-drone-with-heavy-blight-launcher"):
		return {"error": "Explosive Blight requires a Foetid Bloat-drone with Heavy Blight Launcher."}
	var roll := int(roller.call()) + (1 if _afflicted(state, destroyed_squad) else 0)
	if roll < 5:
		return {"ok": true, "afflicted": []}
	var afflicted: Array[int] = []
	var owner := _owner(state, shooter_squad)
	for unit_key: Variant in state.get("squads", {}):
		var squad := int(unit_key)
		if int(state.squads[squad].get("owner", -1)) == owner or _units(state, squad, true).is_empty():
			continue
		if _within_range(state, shooter_squad, squad, 6.0):
			mark_afflicted(state, squad)
			afflicted.append(squad)
	return {"ok": true, "afflicted": afflicted}
static func activate_virulent_blessing(state: Dictionary, squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "death-guard-rotigus"):
		return {"error": "Virulent Blessing requires Rotigus."}
	if not _phase(state, "fight"):
		return {"error": "Virulent Blessing is used at the start of the Fight phase."}
	if not _within_range(state, squad, target_squad, 24.0):
		return {"error": "Virulent Blessing target must be within 24\"."}
	_set_marker(state, "virulent_blessing_target", target_squad)
	return {"ok": true, "target": target_squad}
static func daemon_lord_of_nurgle_toughness_bonus(state: Dictionary, squad: int) -> int:
	if not enabled(state) or not _squad_has_keyword(state, squad, "PLAGUE LEGIONS"):
		return 0
	return 1 if _within_aura(state, squad, "death-guard-great-unclean-one", 6.0) else 0
static func nurgles_rot_toughness_modifier(state: Dictionary, target_squad: int) -> int:
	var record: Variant = state.get(STATE_KEY, {}).get("nurgles_rot", {}).get(target_squad, {})
	if not record is Dictionary:
		return 0
	return -1 if int(record.get("until_turn", -1)) >= int(state.get("turn", 0)) else 0
static func apply_nurgles_rot(state: Dictionary, caster_squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, caster_squad, "death-guard-great-unclean-one"):
		return {"error": "Nurgle's Rot requires a Great Unclean One."}
	if not _phase(state, "movement"):
		return {"error": "Nurgle's Rot is used at the end of your Movement phase."}
	if not _within_range(state, caster_squad, target_squad, 12.0):
		return {"error": "Nurgle's Rot target must be within 12\"."}
	var bucket := _bucket(state)
	if not bucket.has("nurgles_rot"):
		bucket["nurgles_rot"] = {}
	bucket.nurgles_rot[target_squad] = {"until_turn": int(state.get("turn", 0)) + 2}
	return {"ok": true, "rotted": target_squad}
static func reverberating_summons_return(state: Dictionary, bearer_squad: int, plaguebearer_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, bearer_squad, "death-guard-great-unclean-one"):
		return {"error": "Reverberating Summons requires a Great Unclean One."}
	if not _squad_has_slug(state, plaguebearer_squad, "death-guard-plaguebearers"):
		return {"error": "Reverberating Summons requires a friendly Plaguebearers unit."}
	if not _within_range(state, bearer_squad, plaguebearer_squad, 12.0):
		return {"error": "Reverberating Summons requires Plaguebearers within 12\"."}
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("squad", -1)) != plaguebearer_squad or int(unit.get("wounds", 0)) > 0:
			continue
		if _slug(unit) != "death-guard-plaguebearers":
			continue
		unit.wounds = maxi(1, int(unit.get("max_wounds", 1)))
		return {"ok": true, "returned": true}
	return {"error": "No destroyed Plaguebearer model to return."}
static func mark_infected_outbreak(state: Dictionary, squad: int, objective_id: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "death-guard-plaguebearers"):
		return {"error": "Infected Outbreak requires Plaguebearers."}
	if not _phase(state, "command"):
		return {"error": "Infected Outbreak is used at the end of your Command phase."}
	var owner := _owner(state, squad)
	for objective: Dictionary in state.get("mission", {}).get("objectives", []):
		if int(objective.get("id", -1)) != objective_id:
			continue
		if int(objective.get("controller", -1)) != owner:
			return {"error": "Infected Outbreak requires an objective you control."}
		for unit: Dictionary in _units(state, squad, true):
			if Objectives.in_range(unit, objective):
				objective["secured"] = owner
				objective["infected_outbreak"] = owner
				return {"ok": true, "objective": objective_id}
		return {"error": "Infected Outbreak unit is not within range of the objective."}
	return {"error": "Unknown objective."}
static func mark_deaths_heads(state: Dictionary, squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "death-guard-plague-drones"):
		return {"error": "Death's Heads requires Plague Drones."}
	if not _phase(state, "shooting"):
		return {"error": "Death's Heads is used after this unit has shot."}
	_set_marker(state, "deaths_heads_target", target_squad)
	return {"ok": true, "target": target_squad}
static func mark_barrage_of_filth(state: Dictionary, squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "death-guard-defiler"):
		return {"error": "Barrage of Filth requires a Defiler."}
	if not _phase(state, "shooting"):
		return {"error": "Barrage of Filth is used after this model has shot."}
	_set_marker(state, "barrage_of_filth_target", target_squad)
	return {"ok": true, "target": target_squad}
static func grotesque_regeneration(state: Dictionary, squad: int) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "death-guard-beasts-of-nurgle"):
		return 0
	var healed := 0
	for unit: Dictionary in _units(state, squad, true):
		if _slug(unit) != "death-guard-beasts-of-nurgle":
			continue
		var maximum := int(unit.get("max_wounds", unit.get("wounds", 0)))
		if int(unit.get("wounds", 0)) < maximum:
			unit.wounds = maximum
			healed += 1
	return healed
static func scuttling_walker_move_allowed(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "death-guard-defiler")
static func scuttling_walker_auto_passes_desperate_escape(state: Dictionary, squad: int) -> bool:
	return scuttling_walker_move_allowed(state, squad)
# --- Round / turn lifecycle ---
static func start_battle_round(state: Dictionary) -> void:
	if not enabled(state):
		return
	ensure_state(state)
	for key: String in [
		"fire_support_target", "deaths_heads_target", "blight_bombardment_target",
		"hail_of_corrosive_disease_target", "barrage_of_filth_target",
		"virulent_blessing_target", "inflamed_infections", "blinding_spray",
	]:
		_clear_marker(state, key)
static func start_command(state: Dictionary) -> void:
	if enabled(state):
		ensure_state(state)
static func end_command(state: Dictionary) -> void:
	if enabled(state):
		ensure_state(state)
static func end_turn(state: Dictionary) -> void:
	if not enabled(state):
		return
	ensure_state(state)
	for key: String in [
		"fire_support_target", "deaths_heads_target", "blight_bombardment_target",
		"hail_of_corrosive_disease_target", "barrage_of_filth_target",
		"virulent_blessing_target", "inflamed_infections", "blinding_spray",
	]:
		_clear_marker(state, key)
