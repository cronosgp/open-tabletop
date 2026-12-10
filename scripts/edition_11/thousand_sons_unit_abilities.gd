extends RefCounted
## Thousand Sons datasheet unit abilities (Wahapedia 11e snapshot 20261031T053336Z).
##
## Track A bounded layer. Combat/movement effects are exposed through the
## FactionRegistry hooks; phase-specific effects expose explicit helpers owned by
## the flow that knows the timing. No helper claims full army legality.
const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const Objectives = preload("res://scripts/edition_11/objectives.gd")

const ID := "thousand-sons-11e-datasheet-abilities-v1"
const DEFINITION_PREFIX := "40kdc:11e:thousand-sons:"

static func enabled(state: Dictionary) -> bool:
	return bool(state.get("thousand_sons", {}).get("enabled", false))

static func ensure_state(state: Dictionary) -> void:
	if not state.has("thousand_sons"):
		state["thousand_sons"] = {"enabled": true, "detachments": {1: "grand-coven", 2: "grand-coven"}}
	var bucket: Dictionary = state.thousand_sons
	for key: String in ["active_kindred", "used_kindred", "active_ritual_targets", "manifested_this_turn", "flow_of_magic_override"]:
		if not bucket.has(key):
			bucket[key] = {}
	for key: String in ["marked_by_fate", "sorcerous_support", "suppressed", "ensnared", "psychic_hits", "treason", "unearthly_power", "master_of_magicks", "used_once", "aetherstride", "sacrificial_blessing", "flame_wreathed", "binding_tendrils"]:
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

static func _near_objective(state: Dictionary, squad: int, controller: int) -> bool:
	for objective: Variant in state.get("mission", {}).get("objectives", []):
		if not objective is Dictionary or not objective.has("kind"):
			continue
		if controller >= 0 and int(objective.get("controller", -1)) != controller:
			continue
		for unit: Dictionary in _units(state, squad, true):
			if Objectives.in_range(unit, objective):
				return true
	return false

static func _near_uncontrolled_objective(state: Dictionary, squad: int, owner: int) -> bool:
	for objective: Variant in state.get("mission", {}).get("objectives", []):
		if not objective is Dictionary or not objective.has("kind") or int(objective.get("controller", -1)) == owner:
			continue
		for unit: Dictionary in _units(state, squad, true):
			if Objectives.in_range(unit, objective):
				return true
	return false

static func _has_psychic_weapon(state: Dictionary, model_id: int) -> bool:
	if not state.get("units", {}).has(model_id):
		return false
	var unit: Dictionary = state.units[model_id]
	if _has_keyword(unit, "PSYKER"):
		return true
	for weapon: Variant in unit.get("weapons", []):
		if weapon is Dictionary and bool(weapon.get("keywords", {}).get("psychic", false)):
			return true
	return false

static func _model_has_two_melee_weapons(unit: Dictionary) -> bool:
	var weapons: Variant = unit.get("melee_weapons", [])
	return weapons is Array and (weapons as Array).size() >= 2

static func _squad_has_wargear(state: Dictionary, squad: int, wargear_id: String) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		if wargear_id in unit.get("wargear", []):
			return true
		for weapon: Variant in unit.get("ranged_weapons", []):
			if weapon is Dictionary and str(weapon.get("id", "")) == wargear_id:
				return true
		for weapon: Variant in unit.get("melee_weapons", []):
			if weapon is Dictionary and str(weapon.get("id", "")) == wargear_id:
				return true
	return false

static func _friendly_engaged_psyker_within(state: Dictionary, squad: int, maximum: float) -> bool:
	var owner := _owner(state, squad)
	for candidate_key: Variant in state.get("squads", {}):
		var candidate := int(candidate_key)
		if candidate == squad or int(state.squads[candidate].get("owner", -1)) != owner:
			continue
		if not _squad_has_keyword(state, candidate, "PSYKER"):
			continue
		if not _within_range(state, squad, candidate, maximum):
			continue
		for unit: Dictionary in _units(state, candidate, true):
			for enemy_key: Variant in state.get("squads", {}):
				var enemy := int(enemy_key)
				if int(state.squads[enemy].get("owner", -1)) == owner:
					continue
				for other: Dictionary in _units(state, enemy, true):
					if Geometry.within_engagement(unit, other):
						return true
	return false

static func _squad_near_controlled_objective(state: Dictionary, squad: int) -> bool:
	return _near_objective(state, squad, _owner(state, squad))

# ---------------------------------------------------------------------------
# Combat hooks
# ---------------------------------------------------------------------------

static func hit_bonus(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool) -> int:
	if not enabled(state):
		return 0
	var modifier := 0
	# Bestial Prophet (Tzaangor Shaman leading): +1 Hit while leading.
	if _leading(state, squad, "tzaangor-shaman"):
		modifier += 1
	# Marked by Fate (Sorcerer in Terminator Armour): +1 Hit against the marked target this Shooting phase.
	var mark: Variant = state.get("thousand_sons", {}).get("marked_by_fate", {}).get(squad, {})
	if mark is Dictionary and int(mark.get("turn", -1)) == int(state.get("turn", -2)) and int(mark.get("target", -1)) == target_squad:
		modifier += 1
	# Sorcerous Support (Chaos Rhino): +1 Hit for disembarked friendly Psychic attacks.
	var support: Variant = state.get("thousand_sons", {}).get("sorcerous_support", {}).get(target_squad, {})
	if support is Dictionary and int(support.get("turn", -1)) == int(state.get("turn", -2)):
		if state.get("units", {}).has(model) and _has_psychic_weapon(state, model) and melee == false:
			modifier += 1
	# Blazing Salvoes (Forgefiend): suppressed targets suffer -1 Hit.
	if _suppression_active(state, target_squad):
		modifier -= 1
	return modifier

static func defender_hit_modifier(state: Dictionary, target_squad: int, _melee: bool) -> int:
	if not enabled(state):
		return 0
	return -1 if _suppression_active(state, target_squad) else 0

static func hit_reroll(state: Dictionary, _squad: int, model: int, target_squad: int, melee: bool, _weapon_keywords: Dictionary = {}) -> String:
	if not enabled(state) or not state.get("units", {}).has(model):
		return "none"
	var slug := _slug(state.units[model])
	# Hunter of Souls: Daemon Prince of Tzeentch with Wings against CHARACTER/PYSKER CHARACTER.
	if slug == "daemon-prince-of-tzeentch-with-wings":
		if _squad_has_keyword(state, target_squad, "CHARACTER"):
			if _squad_has_keyword(state, target_squad, "PSYKER"):
				return "all"
			return "ones"
	# Ensorcelled Annihilation (Predator Annihilator): ranged vs Monster/Vehicle hit by Psychic this phase.
	if not melee and slug == "thousand-sons-chaos-predator-annihilator" and _psychic_hit_this_phase(state, target_squad):
		if _squad_has_keyword(state, target_squad, "MONSTER") or _squad_has_keyword(state, target_squad, "VEHICLE"):
			return "all"
	return "none"

static func wound_reroll(state: Dictionary, squad: int, model: int, target_squad: int, _melee: bool) -> String:
	if not enabled(state):
		return "none"
	# Bringers of Change (Rubric Marines): ranged Wound rolls of 1, or the whole roll against an objective you do not control.
	if _squad_has_slug(state, squad, "rubric-marines"):
		if _near_uncontrolled_objective(state, target_squad, _owner(state, squad)):
			return "failed"
		return "ones"
	if state.get("units", {}).has(model) and _slug(state.units[model]) == "daemon-prince-of-tzeentch-with-wings":
		if _squad_has_keyword(state, target_squad, "CHARACTER"):
			if _squad_has_keyword(state, target_squad, "PSYKER"):
				return "all"
			return "ones"
	return "none"

static func defender_wound_modifier(state: Dictionary, target_squad: int, _strength: int, _toughness: int, _melee: bool) -> int:
	if not enabled(state):
		return 0
	# Rites of Coalescence (Scarab Occult Terminators): -1 Wound while the unit contains a Psyker.
	if _squad_has_slug(state, target_squad, "scarab-occult-terminators") and _squad_has_keyword(state, target_squad, "PSYKER"):
		return -1
	return 0

static func free_damage_reroll(state: Dictionary, model: int, target_squad: int, melee: bool) -> bool:
	if not enabled(state) or melee or not state.get("units", {}).has(model):
		return false
	if _slug(state.units[model]) != "thousand-sons-chaos-predator-annihilator":
		return false
	if not _psychic_hit_this_phase(state, target_squad):
		return false
	return _squad_has_keyword(state, target_squad, "MONSTER") or _squad_has_keyword(state, target_squad, "VEHICLE")

static func apply_weapon_bonuses(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool, profile: Dictionary) -> void:
	if not enabled(state):
		return
	if not profile.has("keywords"):
		profile["keywords"] = {}
	var keywords: Dictionary = profile.get("keywords", {})
	# Empyric Guidance (Exalted Sorcerer / Sorcerer leading): weapons have Lethal Hits.
	if _leading(state, squad, "exalted-sorcerer") or _leading(state, squad, "thousand-sons-sorcerer"):
		keywords["lethal-hits"] = true
	# Malefic Maelstrom (Infernal Master leading): weapons have Sustained Hits 1.
	if _leading(state, squad, "infernal-master"):
		keywords["sustained-hits"] = maxi(1, int(keywords.get("sustained-hits", 0)))
	# Icon of Flame (Rubric Marines): ranged weapons excluding Characters ignore cover.
	if not melee and _squad_has_slug(state, squad, "rubric-marines"):
		var has_icon := bool(state.get("squads", {}).get(squad, {}).get("ts_icon_of_flame", false)) or _squad_has_wargear(state, squad, "icon-of-flame")
		if has_icon:
			keywords["ignores-cover"] = true
	# Devoted to Destruction (Helbrute): +2 Attacks with two melee weapons.
	if melee and state.get("units", {}).has(model):
		var unit: Dictionary = state.units[model]
		if _slug(unit) == "thousand-sons-helbrute" and _model_has_two_melee_weapons(unit):
			if profile.get("attacks") is int:
				profile["attacks"] = int(profile.get("attacks", 1)) + 2
	# Ensorcelled Destruction (Predator Destructor): +1 S/AP vs non-Monster/Vehicle hit by Psychic this phase.
	if not melee and state.get("units", {}).has(model) and _slug(state.units[model]) == "thousand-sons-chaos-predator-destructor":
		if _psychic_hit_this_phase(state, target_squad) and not _squad_has_keyword(state, target_squad, "MONSTER") and not _squad_has_keyword(state, target_squad, "VEHICLE"):
			profile["strength"] = int(profile.get("strength", 0)) + 1
			profile["ap"] = int(profile.get("ap", 0)) - 1
	# Daemon Lord of Tzeentch (Lord of Change aura): friendly Scintillating Legions ranged +1 Strength.
	if not melee and _within_aura(state, squad, "thousand-sons-lord-of-change", 6.0):
		profile["strength"] = int(profile.get("strength", 0)) + 1
	# Master of Magicks (Lord of Change / Kairos choice): Bolt of Change keyword.
	var mode := str(state.get("thousand_sons", {}).get("master_of_magicks", {}).get(squad, ""))
	if not melee and not mode.is_empty():
		if mode == "ignores-cover":
			keywords["ignores-cover"] = true
		elif mode == "lethal-hits":
			keywords["lethal-hits"] = true
		elif mode == "sustained-hits-d3":
			keywords["sustained-hits-d3"] = true
	# Aetherstride (Daemon Prince with Wings): Dark Blessing has Sustained Hits D3 until end of turn.
	var aether: Variant = state.get("thousand_sons", {}).get("aetherstride", {}).get(squad, {})
	if aether is Dictionary and int(aether.get("turn", -1)) == int(state.get("turn", -2)):
		keywords["sustained-hits-d3"] = true
	# Sacrificial Blessing: Psychic weapons +D3 A/S for the phase.
	var blessing: Variant = state.get("thousand_sons", {}).get("sacrificial_blessing", {}).get(model, {})
	if blessing is Dictionary and int(blessing.get("turn", -1)) == int(state.get("turn", -2)):
		if bool(keywords.get("psychic", false)):
			var amount := int(blessing.get("amount", 1))
			if profile.get("attacks") is int:
				profile["attacks"] = int(profile.get("attacks", 1)) + amount
			profile["strength"] = int(profile.get("strength", 0)) + amount
	profile["keywords"] = keywords

static func damage_reduction(state: Dictionary, model_id: int, damage_kind: String) -> int:
	if not enabled(state) or damage_kind == "psychic" or not state.get("units", {}).has(model_id):
		return 0
	return 1 if _slug(state.units[model_id]) == "magnus-the-red" else 0

static func invulnerable_save_override(state: Dictionary, unit: Dictionary, _melee: bool) -> int:
	if not enabled(state):
		return 0
	var squad := int(unit.get("squad", -1))
	return 4 if _leading(state, squad, "exalted-sorcerer") else 0

static func unit_has_stealth(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Glamour of Tzeentch (Daemon Prince of Tzeentch aura): Thousand Sons Infantry within 6" have Stealth.
	return _within_aura(state, squad, "daemon-prince-of-tzeentch", 6.0) and _squad_has_keyword(state, squad, "INFANTRY")

static func leadership_override(state: Dictionary, squad: int, base_ld: int) -> int:
	if not enabled(state):
		return base_ld
	# Herd Banner: +1 Leadership while within range of a controlled objective.
	if bool(state.get("squads", {}).get(squad, {}).get("ts_herd_banner", false)):
		return maxi(1, base_ld - 1)
	# Daemonic Icon.
	if _squad_has_wargear(state, squad, "daemonic-icon") or _squad_has_wargear(state, squad, "daemonic-icon-tsons"):
		return mini(base_ld, 6)
	return base_ld

static func feels_no_pain_for_unit(_state: Dictionary, _unit: Dictionary) -> Array:
	return []

# ---------------------------------------------------------------------------
# Movement and charge hooks
# ---------------------------------------------------------------------------

static func charge_modifier(state: Dictionary, squad: int) -> int:
	if not enabled(state):
		return 0
	var modifier := 0
	if _squad_has_wargear(state, squad, "instrument-of-chaos") or _squad_has_wargear(state, squad, "instrument-of-chaos-tsons"):
		modifier += 1
	# Binding Tendrils: ensnared enemy suffers -2 to Charge rolls.
	if _ensnared(state, squad):
		modifier -= 2
	return modifier

static func can_reroll_advance(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Brayhorn (Tzaangors).
	if _squad_has_wargear(state, squad, "brayhorn"):
		return true
	return false

static func can_reroll_charge(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	if _squad_has_wargear(state, squad, "brayhorn"):
		return true
	# Snarling Protector (Maulerfiend): re-roll if a friendly engaged Psyker is within 12".
	if _squad_has_slug(state, squad, "thousand-sons-maulerfiend"):
		return _friendly_engaged_psyker_within(state, squad, 12.0)
	return false

static func move_bonus(state: Dictionary, squad: int) -> float:
	if not enabled(state):
		return 0.0
	# Time Flux (Magnus aura): +2" Move to friendly Thousand Sons within 6".
	return 2.0 if _within_aura(state, squad, "magnus-the-red", 6.0) else 0.0

static func move_penalty(state: Dictionary, squad: int) -> float:
	if not enabled(state):
		return 0.0
	# Binding Tendrils: ensnared enemy suffers -2" Move.
	return -2.0 if _ensnared(state, squad) else 0.0

static func shoot_after_fallback(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Bounding Leaps (Flamers).
	return _squad_has_slug(state, squad, "thousand-sons-flamers")

# ---------------------------------------------------------------------------
# Aura / stratagem helpers
# ---------------------------------------------------------------------------

static func stratagem_cp_discount(state: Dictionary, player: int, squad: int, stratagem_id: String = "") -> int:
	if not enabled(state):
		return 0
	var key := "cp-discount:%d:%d:%s" % [player, int(state.get("battle_round", 1)), stratagem_id]
	if int(state.get("thousand_sons", {}).get("used_once", {}).get(key, 0)) > 0:
		return 0
	# Prophetic Sentinels (Sekhetar Robots): Fire Overwatch / Heroic Intervention -1 CP, once per turn.
	if _squad_has_slug(state, squad, "sekhetar-robots"):
		if stratagem_id in ["fire-overwatch", "heroic-intervention"]:
			return 1
	# Snarling Protector (Maulerfiend): Heroic Intervention -1 CP.
	if _squad_has_slug(state, squad, "thousand-sons-maulerfiend") and stratagem_id == "heroic-intervention":
		return 1
	# Destroyer of Futures (Defiler): Counter-offensive -1 CP, once per phase.
	if _squad_has_slug(state, squad, "thousand-sons-defiler") and stratagem_id == "counteroffensive":
		return 1
	return 0

static func consume_stratagem_cp_discount(state: Dictionary, player: int, _squad: int, stratagem_id: String = "") -> void:
	if not enabled(state):
		return
	ensure_state(state)
	state.thousand_sons.used_once["cp-discount:%d:%d:%s" % [player, int(state.get("battle_round", 1)), stratagem_id]] = 1

static func enemy_leadership_penalty(state: Dictionary, enemy_squad: int) -> int:
	if not enabled(state):
		return 0
	# Sullen Malevolence (Blue Horrors aura).
	if _squad_has_keyword(state, enemy_squad, "PSYKER"):
		return 0
	return -1 if _within_aura(state, enemy_squad, "thousand-sons-pink-horrors", 6.0) else 0

# ---------------------------------------------------------------------------
# Suppression / marks
# ---------------------------------------------------------------------------

static func _suppression_active(state: Dictionary, target_squad: int) -> bool:
	var record: Variant = state.get("thousand_sons", {}).get("suppressed", {}).get(target_squad, {})
	if not record is Dictionary:
		return false
	return int(record.get("turn", -1)) == int(state.get("turn", -2))

static func apply_blazing_salvoes(state: Dictionary, shooter_squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, shooter_squad, "thousand-sons-forgefiend"):
		return {"error": "Blazing Salvoes requires a Forgefiend."}
	ensure_state(state)
	state.thousand_sons.suppressed[target_squad] = {"turn": int(state.get("turn", 0))}
	return {"ok": true}

static func is_suppressed(state: Dictionary, target_squad: int) -> bool:
	return enabled(state) and _suppression_active(state, target_squad)

static func mark_by_fate(state: Dictionary, squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "sorcerer-in-terminator-armour"):
		return {"error": "Marked by Fate requires a Sorcerer in Terminator Armour."}
	if str(state.get("phase", "")) != "shooting":
		return {"error": "Marked by Fate is chosen at the start of your Shooting phase."}
	ensure_state(state)
	state.thousand_sons.marked_by_fate[squad] = {"turn": int(state.get("turn", 0)), "target": target_squad}
	return {"ok": true}

static func sorcerous_support_mark(state: Dictionary, rhino_squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, rhino_squad, "thousand-sons-chaos-rhino"):
		return {"error": "Sorcerous Support requires a Thousand Sons Chaos Rhino."}
	ensure_state(state)
	state.thousand_sons.sorcerous_support[target_squad] = {"turn": int(state.get("turn", 0))}
	return {"ok": true}

static func mark_psychic_hit(state: Dictionary, target_squad: int) -> void:
	if enabled(state):
		ensure_state(state)
		state.thousand_sons.psychic_hits[target_squad] = {"turn": int(state.get("turn", -1)), "phase": str(state.get("phase", ""))}

static func _psychic_hit_this_phase(state: Dictionary, target_squad: int) -> bool:
	var record: Variant = state.get("thousand_sons", {}).get("psychic_hits", {}).get(target_squad, {})
	return record is Dictionary and int(record.get("turn", -1)) == int(state.get("turn", -2)) and str(record.get("phase", "")) == str(state.get("phase", ""))

static func apply_binding_tendrils(state: Dictionary, squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "exalted-sorcerer-on-disc-of-tzeentch"):
		return {"error": "Binding Tendrils requires an Exalted Sorcerer on Disc of Tzeentch."}
	if not _squad_has_keyword(state, target_squad, "INFANTRY"):
		return {"error": "Binding Tendrils only ensnares INFANTRY."}
	ensure_state(state)
	state.thousand_sons.ensnared[target_squad] = {"turn": int(state.get("turn", 0))}
	return {"ok": true}

static func _ensnared(state: Dictionary, squad: int) -> bool:
	var record: Variant = state.get("thousand_sons", {}).get("ensnared", {}).get(squad, {})
	if not record is Dictionary:
		return false
	return int(record.get("turn", -1)) >= int(state.get("turn", -2))

static func mark_flame_wreathed(state: Dictionary, squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "thousand-sons-heldrake"):
		return {"error": "Flame-wreathed requires a Heldrake."}
	ensure_state(state)
	state.thousand_sons.flame_wreathed[target_squad] = {"turn": int(state.get("turn", 0))}
	return {"ok": true}

static func ignores_cover(state: Dictionary, _squad: int, target_squad: int, melee: bool) -> bool:
	if not enabled(state) or melee:
		return false
	var record: Variant = state.get("thousand_sons", {}).get("flame_wreathed", {}).get(target_squad, {})
	return record is Dictionary and int(record.get("turn", -1)) == int(state.get("turn", -2))

# ---------------------------------------------------------------------------
# Character / phase helpers
# ---------------------------------------------------------------------------

static func set_unearthly_power(state: Dictionary, squad: int, power: String) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "magnus-the-red"):
		return {"error": "Unearthly Power requires Magnus the Red."}
	if power not in ["lord-of-the-planet-of-the-sorcerers", "impossible-form", "treason-of-tzeentch", "time-flux"]:
		return {"error": "Unknown Unearthly Power: %s" % power}
	ensure_state(state)
	state.thousand_sons.unearthly_power[squad] = {"power": power, "battle_round": int(state.get("battle_round", 1))}
	return {"ok": true, "power": power}

static func unearthly_power(state: Dictionary, squad: int) -> String:
	return str(state.get("thousand_sons", {}).get("unearthly_power", {}).get(squad, {}).get("power", ""))

static func lord_of_the_planet_rituals(state: Dictionary, squad: int) -> int:
	return 2 if unearthly_power(state, squad) == "lord-of-the-planet-of-the-sorcerers" or _squad_has_slug(state, squad, "magnus-the-red") else 1

static func ritual_test_bonus(state: Dictionary, squad: int) -> int:
	if not enabled(state):
		return 0
	var bonus := 0
	if _squad_has_slug(state, squad, "ahriman"):
		bonus += 1
	if unearthly_power(state, squad) == "lord-of-the-planet-of-the-sorcerers":
		bonus += 2
	if _within_aura(state, squad, "mutalith-vortex-beast", 6.0):
		bonus += 1
	return mini(3, bonus)

static func set_master_of_magicks(state: Dictionary, squad: int, keyword: String) -> Dictionary:
	if not enabled(state):
		return {"error": "Thousand Sons rules are not enabled."}
	if keyword not in ["ignores-cover", "lethal-hits", "sustained-hits-d3"]:
		return {"error": "Unknown Master of Magicks keyword: %s" % keyword}
	ensure_state(state)
	state.thousand_sons.master_of_magicks[squad] = keyword
	return {"ok": true, "keyword": keyword}

static func mark_treason_of_tzeentch(state: Dictionary, squad: int, enemy_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "magnus-the-red"):
		return {"error": "Treason of Tzeentch requires Magnus the Red."}
	if str(state.get("phase", "")) != "shooting":
		return {"error": "Treason of Tzeentch is chosen at the start of the opponent's Shooting phase."}
	ensure_state(state)
	state.thousand_sons.treason[enemy_squad] = {"turn": int(state.get("turn", 0))}
	return {"ok": true}

static func enemy_weapons_hazardous(state: Dictionary, enemy_squad: int) -> bool:
	var record: Variant = state.get("thousand_sons", {}).get("treason", {}).get(enemy_squad, {})
	return record is Dictionary and int(record.get("turn", -1)) == int(state.get("turn", -2))

static func rebind_rubricae(state: Dictionary, squad: int, roller: Callable) -> Dictionary:
	if not enabled(state) or not _leading(state, squad, "exalted-sorcerer"):
		return {"error": "Rebind Rubricae requires an Exalted Sorcerer leading a unit."}
	ensure_state(state)
	var roll := int(roller.call()) if roller.is_valid() else 1
	if roll == 1:
		for unit: Dictionary in _units(state, squad, true):
			unit.wounds = maxi(0, int(unit.get("wounds", 0)) - 1)
		return {"ok": true, "returned": 0, "mortal_wounds": 3}
	var count := 2 if roll == 6 else 1
	var returned := _return_bodyguards(state, squad, count)
	return {"ok": true, "returned": returned, "mortal_wounds": 0}

static func _return_bodyguards(state: Dictionary, squad: int, count: int) -> int:
	var returned := 0
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if returned >= count:
			break
		if int(unit.get("squad", -1)) != squad or int(unit.get("wounds", 0)) > 0:
			continue
		if str(unit.get("attachment_role", "")) != "bodyguard":
			continue
		unit.wounds = maxi(1, int(unit.get("max_wounds", 1)))
		returned += 1
	return returned

static func activate_sacrificial_blessing(state: Dictionary, squad: int, model_id: int, d3_amount: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "tzaangor-shaman"):
		return {"error": "Sacrificial Blessing requires a Tzaangor Shaman."}
	if str(state.get("phase", "")) not in ["shooting", "fight"]:
		return {"error": "Sacrificial Blessing is used when the unit is selected to shoot or fight."}
	var victim := -1
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("squad", -1)) == squad and int(unit.get("wounds", 0)) > 0:
			if str(unit.get("attachment_role", "")) == "bodyguard":
				victim = int(unit_key)
				break
	if victim < 0:
		return {"error": "Sacrificial Blessing needs a living Bodyguard model."}
	state.units[victim].wounds = 0
	ensure_state(state)
	state.thousand_sons.sacrificial_blessing[model_id] = {"turn": int(state.get("turn", 0)), "amount": clampi(d3_amount, 1, 3)}
	return {"ok": true, "amount": clampi(d3_amount, 1, 3), "sacrificed": victim}

static func prophesied_doom_mortal_wounds(state: Dictionary, squad: int, roller: Callable) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "tzaangor-enlightened"):
		return 0
	var models := _units(state, squad, true).size()
	var mortals := 0
	for _i in range(models):
		if int(roller.call()) >= 4:
			mortals += 1
	return mortals

static func mutating_vortex_mortal_wounds(_state: Dictionary, _squad: int, roller: Callable) -> int:
	var roll := int(roller.call()) if roller.is_valid() else 1
	if roll <= 1:
		return 0
	if roll <= 3:
		return 1
	if roll <= 5:
		return 2
	return 4

static func slashing_dive_mortal_wounds(state: Dictionary, squad: int, roller: Callable) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "thousand-sons-screamers"):
		return 0
	var models := _units(state, squad, true).size()
	var mortals := 0
	for _i in range(models):
		if int(roller.call()) >= 4:
			mortals += 1
	return mortals

static func exploding_horrors_mortal_wounds(state: Dictionary, squad: int, brimstone_models: int, roller: Callable) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "thousand-sons-blue-horrors"):
		return {"error": "Exploding Horrors requires Blue Horrors."}
	var mortals := 0
	var destroyed := 0
	for _i in range(maxi(0, brimstone_models)):
		if int(roller.call()) >= 4:
			destroyed += 1
			mortals += 1
	return {"ok": true, "destroyed": destroyed, "mortal_wounds": mortals}

static func split_horrors(state: Dictionary, squad: int, pink_destroyed: int, blue_destroyed: int, roller: Callable) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "thousand-sons-pink-horrors"):
		return {"error": "Split requires Horrors."}
	ensure_state(state)
	var adds := 0
	var blue := 0
	var brimstone := 0
	for _i in range(maxi(0, pink_destroyed)):
		if int(roller.call()) >= 4:
			blue += 2
	for _i in range(maxi(0, blue_destroyed)):
		if int(roller.call()) >= 4:
			brimstone += 1
	adds = blue + brimstone
	return {"ok": true, "blue": blue, "brimstone": brimstone, "models_added": adds}

static func horrors_are_blue(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	return str(state.get("squads", {}).get(squad, {}).get("ts_horrors_mode", "pink")) == "blue"

static func regenerating_monstrosities(state: Dictionary, squad: int) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "thousand-sons-chaos-spawn"):
		return 0
	var healed := 0
	for unit: Dictionary in _units(state, squad, true):
		var missing := int(unit.get("max_wounds", unit.get("wounds", 0))) - int(unit.get("wounds", 0))
		if missing > 0 and healed < 3:
			var delta := mini(3 - healed, missing)
			unit.wounds = int(unit.get("wounds", 0)) + delta
			healed += delta
	return healed

static func terrify_test_modifier(state: Dictionary, enemy_squad: int, squad: int) -> int:
	if not enabled(state):
		return 0
	for unit_key: Variant in state.get("units", {}):
		var source: Dictionary = state.units[unit_key]
		if int(source.get("owner", -2)) != _owner(state, squad) or int(source.get("wounds", 0)) <= 0:
			continue
		if _has_keyword(source, "PSYKER") and _within_range(state, int(source.get("squad", -1)), enemy_squad, 9.0):
			return -1
	return 0

static func scryer_redeploy_available(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "ahriman")

static func ambushing_hunters_available(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "tzaangors"):
		return false
	for unit: Dictionary in _units(state, squad, true):
		for enemy_key: Variant in state.get("squads", {}):
			var enemy := int(enemy_key)
			if int(state.squads[enemy].get("owner", -1)) == int(unit.get("owner", -2)):
				continue
			for other: Dictionary in _units(state, enemy, true):
				if Geometry.edge(unit, other) <= 6.001:
					return false
	return true

static func aetherstride(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "daemon-prince-of-tzeentch-with-wings"):
		return {"error": "Aetherstride requires a Daemon Prince of Tzeentch with Wings."}
	ensure_state(state)
	state.thousand_sons.aetherstride[squad] = {"turn": int(state.get("turn", 0))}
	return {"ok": true, "deep_strike_minimum": 6.0, "cannot_charge": true}

static func glimpse_of_eternity(state: Dictionary, model_id: int) -> Dictionary:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return {"error": "Glimpse of Eternity requires a Thousand Sons model."}
	if _slug(state.units[model_id]) != "magnus-the-red" and not bool(state.units[model_id].get("ts_glimpse_of_eternity", false)):
		return {"error": "Model does not have Glimpse of Eternity."}
	ensure_state(state)
	var key := "glimpse:%d:%d" % [model_id, int(state.get("turn", 0))]
	if int(state.get("thousand_sons", {}).get("used_once", {}).get(key, 0)) > 0:
		return {"error": "Glimpse of Eternity is once per turn."}
	state.thousand_sons.used_once[key] = 1
	return {"ok": true, "value": 6}

static func siege_shield_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "chaos-vindicator")

static func sorcerous_ritual_count(state: Dictionary, squad: int) -> int:
	return 2 if _squad_has_slug(state, squad, "magnus-the-red") else 1

static func flow_of_magic_state(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	return bool(state.thousand_sons.get("flow_of_magic_override", {}).get(squad, false))

# ---------------------------------------------------------------------------
# Lifecycle
# ---------------------------------------------------------------------------

static func start_battle_round(state: Dictionary) -> void:
	if not enabled(state):
		return
	ensure_state(state)
	state.thousand_sons.suppressed = {}
	state.thousand_sons.flame_wreathed = {}
	state.thousand_sons.binding_tendrils = {}
	state.thousand_sons.treason = {}

static func end_turn(state: Dictionary) -> void:
	if not enabled(state):
		return
	ensure_state(state)
	state.thousand_sons.marked_by_fate = {}
	state.thousand_sons.sorcerous_support = {}
	state.thousand_sons.psychic_hits = {}
	state.thousand_sons.sacrificial_blessing = {}
	state.thousand_sons.master_of_magicks = {}
