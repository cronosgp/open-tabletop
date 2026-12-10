extends RefCounted
## Adepta Sororitas datasheet unit abilities (Wahapedia 11e snapshot 20261031T053336Z).
##
## Bounded Track A layer for the 33 ratified Adepta Sororitas datasheets. It never
## preloads adepta_sororitas_rules.gd (the faction module preloads this file), and it
## reuses Miracle dice only through `state.adepta_sororitas`, so Acts of Faith keep a
## single authoritative pool. Combat and phase effects are exposed through the
## FactionRegistry hooks. Timing windows the engine does not own (start of a phase,
## after this unit has shot, a model being destroyed, end of a phase) are exposed as
## explicit helpers with their predicates instead of being approximated.
const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const Objectives = preload("res://scripts/edition_11/objectives.gd")

const ID := "adepta-sororitas-11e-datasheet-abilities-v1"
const DEFINITION_PREFIX := "40kdc:11e:adepta-sororitas:"
const SNAPSHOT_ID := "20261031T053336Z"
const SOURCE_BOOK_ID := "000000112"

## Relics of the Matriarchs (Triumph of Saint Katherine) selectable at the start of
## a battle round.
const RELICS: Array[String] = [
	"the-fiery-heart",
	"censer-of-the-sacred-rose",
	"simulacrum-of-the-ebon-chalice",
	"simulacrum-of-the-argent-shroud",
	"icon-of-the-valorous-heart",
	"petals-of-the-bloody-rose",
]

const CHERUB_SLUGS: Array[String] = [
	"battle-sisters-squad",
	"dominion-squad",
	"adepta-sororitas-sanctifiers",
	"retributor-squad",
]

# ---------------------------------------------------------------------------
# Shared lookups
# ---------------------------------------------------------------------------

static func enabled(state: Dictionary) -> bool:
	return bool(state.get("adepta_sororitas", {}).get("enabled", false))

static func ensure_state(state: Dictionary) -> void:
	if not state.has("adepta_sororitas"):
		state["adepta_sororitas"] = {
			"enabled": true,
			"detachments": {1: "hallowed-martyrs", 2: "hallowed-martyrs"},
			"miracle_dice": {1: [], 2: []},
			"acted_this_phase": {},
		}
	var bucket: Dictionary = state["adepta_sororitas"]
	for key: String in ["miracle_dice", "acted_this_phase", "used_once", "marks", "choices", "quarries", "cherub"]:
		if not bucket.has(key):
			bucket[key] = {}
	for owner: int in [1, 2]:
		if not bucket["miracle_dice"].has(owner):
			bucket["miracle_dice"][owner] = []

static func _bucket(state: Dictionary) -> Dictionary:
	ensure_state(state)
	return state["adepta_sororitas"]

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

static func _unit_is_sororitas(unit: Dictionary) -> bool:
	if str(unit.get("definition_id", "")).begins_with(DEFINITION_PREFIX):
		return true
	return "ADEPTA SORORITAS" in _keywords(unit)

static func _squad_has_keyword(state: Dictionary, squad: int, keyword: String) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		if _has_keyword(unit, keyword):
			return true
	return false

static func _squad_is_sororitas(state: Dictionary, squad: int) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		if _unit_is_sororitas(unit):
			return true
	return false

static func _squad_has_slug(state: Dictionary, squad: int, slug: String) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		if _slug(unit) == slug:
			return true
	return false

static func _squad_has_slug_any(state: Dictionary, squad: int, slug: String) -> bool:
	for unit: Dictionary in _units(state, squad, false):
		if _slug(unit) == slug:
			return true
	return false

static func _squad_has_any_slug(state: Dictionary, squad: int, slugs: Array[String]) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		if _slug(unit) in slugs:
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

static func _leading_sororitas_character(state: Dictionary, squad: int) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		if str(unit.get("attachment_role", "")) not in ["leader", "support"]:
			continue
		if _unit_is_sororitas(unit) and _has_keyword(unit, "CHARACTER"):
			return true
	return false

static func _model_role(unit: Dictionary) -> String:
	for field: String in ["model_role", "model_name", "model_label", "name", "role"]:
		var value := str(unit.get(field, "")).strip_edges().to_lower()
		if not value.is_empty():
			return value
	return ""

static func _squad_has_model_role(state: Dictionary, squad: int, needle: String, living_only: bool = true) -> bool:
	var lower := needle.strip_edges().to_lower()
	for unit: Dictionary in _units(state, squad, living_only):
		if lower in _model_role(unit):
			return true
	return false

static func _unit_has_model_role(unit: Dictionary, needle: String) -> bool:
	return needle.strip_edges().to_lower() in _model_role(unit)

static func _unit_has_wargear(unit: Dictionary, needles: Array[String]) -> bool:
	var wargear: Variant = unit.get("wargear", [])
	for needle: String in needles:
		if wargear is Array:
			for entry: Variant in wargear:
				if needle in str(entry).strip_edges().to_lower():
					return true
		if bool(unit.get("we_" + needle.replace("-", "_"), false)):
			return true
		for pool: Variant in [unit.get("ranged_weapons", []), unit.get("melee_weapons", [])]:
			if not pool is Array:
				continue
			for weapon: Variant in pool:
				if weapon is Dictionary and needle in str(weapon.get("id", "")).to_lower():
					return true
	return false

static func _squad_has_wargear(state: Dictionary, squad: int, needles: Array[String]) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		if _unit_has_wargear(unit, needles):
			return true
	var record: Dictionary = state.get("squads", {}).get(squad, {})
	if record.get("wargear", []) is Array:
		for entry: Variant in record.get("wargear", []):
			for needle: String in needles:
				if needle in str(entry).strip_edges().to_lower():
					return true
	for needle: String in needles:
		if bool(record.get("we_" + needle.replace("-", "_"), false)):
			return true
	return false

static func _squad_within(state: Dictionary, squad: int, other_squad: int, maximum: float, living_only: bool = true) -> bool:
	for unit: Dictionary in _units(state, squad, living_only):
		for other: Dictionary in _units(state, other_squad, living_only):
			if Geometry.edge(unit, other) <= maximum + 0.001:
				return true
	return false

static func _near_objective(state: Dictionary, squad: int) -> bool:
	for objective: Variant in state.get("mission", {}).get("objectives", []):
		if not objective is Dictionary:
			continue
		for unit: Dictionary in _units(state, squad, true):
			if Objectives.in_range(unit, objective):
				return true
	return false

static func _unit_engaged(state: Dictionary, unit: Dictionary) -> bool:
	for enemy_key: Variant in state.get("squads", {}):
		var enemy := int(enemy_key)
		if int(state.squads[enemy].get("owner", -1)) == int(unit.get("owner", -2)):
			continue
		for other: Dictionary in _units(state, enemy, true):
			if Geometry.within_engagement(unit, other):
				return true
	return false

static func _squad_engaged(state: Dictionary, squad: int) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		if _unit_engaged(state, unit):
			return true
	return false

static func _squad_on_battlefield(state: Dictionary, squad: int) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		if bool(unit.get("on_battlefield", true)):
			return true
	return false

# ---------------------------------------------------------------------------
# State bookkeeping
# ---------------------------------------------------------------------------

static func _used(state: Dictionary, key: String) -> int:
	return int(_bucket(state).get("used_once", {}).get(key, 0))

static func _mark_used(state: Dictionary, key: String) -> void:
	_bucket(state)["used_once"][key] = 1

static func _mark_set(state: Dictionary, key: String, value: Dictionary) -> void:
	_bucket(state)["marks"][key] = value

static func _mark_get(state: Dictionary, key: String) -> Variant:
	return _bucket(state).get("marks", {}).get(key)

static func _choice_set(state: Dictionary, key: String, value: Dictionary) -> void:
	_bucket(state)["choices"][key] = value

static func _choice_get(state: Dictionary, key: String) -> Variant:
	return _bucket(state).get("choices", {}).get(key)

static func _active_turn(state: Dictionary, record: Variant) -> bool:
	return record is Dictionary and int(record.get("turn", -2)) == int(state.get("turn", -1))

static func _active_phase(state: Dictionary, record: Variant) -> bool:
	return _active_turn(state, record) and str(record.get("phase", "")) == str(state.get("phase", ""))

static func _rate_key(state: Dictionary) -> String:
	return "%d:%s" % [int(state.get("turn", 0)), str(state.get("phase", ""))]

static func acts_of_faith_used_this_phase(state: Dictionary, squad: int) -> bool:
	return bool(state.get("adepta_sororitas", {}).get("acted_this_phase", {}).get("%s:%d" % [_rate_key(state), squad], false))

# ---------------------------------------------------------------------------
# Miracle dice helpers (state-only reuse, no rules-module preload)
# ---------------------------------------------------------------------------

static func _miracle_pool(state: Dictionary, owner: int) -> Array:
	var bucket := _bucket(state)
	if not bucket["miracle_dice"].has(owner):
		bucket["miracle_dice"][owner] = []
	return bucket["miracle_dice"][owner]

static func _add_miracle_die(state: Dictionary, owner: int, value: int) -> int:
	if value < 1 or value > 6:
		return 0
	_miracle_pool(state, owner).append(value)
	return value

static func discard_miracle_die(state: Dictionary, owner: int, index: int = 0) -> int:
	var pool := _miracle_pool(state, owner)
	if index < 0 or index >= pool.size():
		return 0
	return int(pool.pop_at(index))

static func miracle_dice_count(state: Dictionary, owner: int) -> int:
	return _miracle_pool(state, owner).size()

# ---------------------------------------------------------------------------
# Combat hooks (consumed by faction_registry.gd)
# ---------------------------------------------------------------------------

static func hit_bonus(state: Dictionary, squad: int, _model: int, target_squad: int, melee: bool) -> int:
	if not enabled(state):
		return 0
	var modifier := 0
	# Storm of Retribution (Retributor Squad): +1 Hit against a unit that has
	# destroyed one or more Adepta Sororitas units during the battle.
	if not melee and _squad_has_slug(state, squad, "retributor-squad") and _destroyed_sororitas(state, target_squad):
		modifier += 1
	# Righteous Paragons (Paragon Warsuits): +1 Hit against MONSTER/VEHICLE.
	if _squad_has_slug(state, squad, "paragon-warsuits"):
		if _squad_has_keyword(state, target_squad, "MONSTER") or _squad_has_keyword(state, target_squad, "VEHICLE"):
			modifier += 1
	return mini(1, modifier)

static func defender_hit_modifier(state: Dictionary, target_squad: int, melee: bool) -> int:
	if not enabled(state):
		return 0
	# The Pulpit of Saint Holline's Basilica (Junith Eruita): melee attacks that
	# target this unit have -1 to Hit.
	if melee and _squad_has_slug(state, target_squad, "junith-eruita"):
		return -1
	return 0

static func hit_reroll(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool, _weapon_keywords: Dictionary = {}) -> String:
	if not enabled(state) or not state.get("units", {}).has(model):
		return "none"
	var unit: Dictionary = state.units[model]
	if not _unit_is_sororitas(unit) and not _squad_is_sororitas(state, squad):
		return "none"
	var mode := "none"
	# Rod of Office: re-roll a Hit roll of 1 for the bearer's unit.
	if _squad_has_wargear(state, squad, ["rod-of-office"]):
		mode = "ones"
	# Overseer of Redemption (Repentia Squad): Sisters Repentia melee attacks can
	# re-roll the Hit roll while a Repentia Superior is present.
	if melee and _squad_has_slug(state, squad, "repentia-squad"):
		if _is_sisters_repentia(unit):
			if _squad_has_model_role(state, squad, "repentia superior"):
				mode = "failed"
	# Storm of Retribution (Retributor Squad): ranged attacks re-roll a Hit roll of 1.
	if not melee and _squad_has_slug(state, squad, "retributor-squad"):
		mode = "ones"
	# Impetuous Fervour (Sisters Novitiate Squad).
	if _squad_has_slug(state, squad, "sisters-novitiate-squad"):
		if _near_objective(state, target_squad):
			mode = "failed"
		elif mode == "none":
			mode = "ones"
	# Virtue of Intolerance (Celestian Insidiants): re-roll the Hit roll against the quarry.
	if int(_soul_quarry(state, squad)) == target_squad:
		mode = "failed"
	# Abbess Sanctorum (Morvenn Vahl leading): re-roll the Hit roll.
	if _leading(state, squad, "morvenn-vahl"):
		mode = "failed"
	return mode

static func wound_reroll(state: Dictionary, squad: int, model: int, _target_squad: int, melee: bool) -> String:
	if not enabled(state):
		return "none"
	var mode := "none"
	# Overseer of Redemption (Repentia Squad): re-roll the Wound roll.
	if melee and _squad_has_slug(state, squad, "repentia-squad") and state.get("units", {}).has(model):
		if _is_sisters_repentia(state.units[model]):
			if _squad_has_model_role(state, squad, "repentia superior"):
				mode = "failed"
	# Storm of Retribution (Retributor Squad): ranged attacks re-roll a Wound roll of 1.
	if not melee and _squad_has_slug(state, squad, "retributor-squad"):
		mode = "ones"
	# Abbess Sanctorum (Morvenn Vahl leading): re-roll the Wound roll.
	if _leading(state, squad, "morvenn-vahl"):
		mode = "failed"
	# Simulacrum of the Argent Shroud (Triumph relic aura): ranged attacks re-roll
	# a Wound roll of 1.
	if not melee and _relic_aura(state, squad, "simulacrum-of-the-argent-shroud", 6.0):
		if mode == "none":
			mode = "ones"
	return mode

static func attacker_wound_modifier(state: Dictionary, squad: int, _model: int, target_squad: int, melee: bool) -> int:
	if not enabled(state):
		return 0
	var modifier := 0
	# Righteous Smiting (Ministorum Priest leading): melee attacks +1 to Wound.
	if melee and _leading(state, squad, "adepta-sororitas-ministorum-priest"):
		modifier += 1
	# Righteous Paragons (Paragon Warsuits): +1 Wound against MONSTER/VEHICLE.
	if _squad_has_slug(state, squad, "paragon-warsuits"):
		if _squad_has_keyword(state, target_squad, "MONSTER") or _squad_has_keyword(state, target_squad, "VEHICLE"):
			modifier += 1
	# Storm of Retribution (Retributor Squad): +1 Wound against a unit that has
	# destroyed one or more Adepta Sororitas units.
	if not melee and _squad_has_slug(state, squad, "retributor-squad") and _destroyed_sororitas(state, target_squad):
		modifier += 1
	return mini(1, modifier)

static func defender_wound_modifier(state: Dictionary, target_squad: int, _strength: int, _toughness: int, _melee: bool) -> int:
	if not enabled(state):
		return 0
	# Sworn Protectors (Celestian Sacresants): while an Adepta Sororitas CHARACTER
	# leads this unit, attacks that target it have -1 to Wound.
	if _squad_has_slug(state, target_squad, "celestian-sacresants"):
		if _leading_sororitas_character(state, target_squad):
			return -1
	return 0

static func apply_weapon_bonuses(state: Dictionary, squad: int, _model: int, target_squad: int, melee: bool, profile: Dictionary) -> void:
	if not enabled(state):
		return
	if not profile.has("keywords"):
		profile["keywords"] = {}
	var keywords: Dictionary = profile.get("keywords", {})
	var weapon_name := str(profile.get("name", "")).strip_edges().to_lower()
	# Fury of the Righteous (Palatine leading): weapons have LETHAL HITS.
	if _leading(state, squad, "palatine"):
		keywords["lethal-hits"] = true
	# Auto-Tapestry of the Emperor's Judgement (Aestred Thurga leading): weapons
	# have DEVASTATING WOUNDS.
	if _leading(state, squad, "aestred-thurga-and-agathae-dolan"):
		if _squad_has_model_role(state, squad, "aestred"):
			keywords["devastating-wounds"] = true
	# Ministorum Sermon (Sanctifiers with a Ministorum Priest): melee weapons have
	# SUSTAINED HITS 1.
	if melee and _squad_has_keyword(state, squad, "MINISTORUM PRIEST"):
		keywords["sustained-hits"] = maxi(1, int(keywords.get("sustained-hits", 0)))
	# Extremis Trigger Word (Arco-flagellants): arco-flails have Attacks 6 and
	# [HAZARDOUS] until the end of the phase.
	if melee and _squad_has_slug(state, squad, "arco-flagellants"):
		if _active_phase(state, _choice_get(state, "extremis:%d" % squad)):
			if weapon_name.is_empty() or "arco-flail" in weapon_name:
				profile["attacks"] = 6
				keywords["hazardous"] = true
	# Embodied Prophecy (Zephyrim Squad).
	if melee and _squad_has_slug(state, squad, "zephyrim-squad"):
		_apply_embodied_prophecy(state, squad, keywords)
	# Divine Deliverance (Canoness with Jump Pack).
	if melee and _squad_has_slug(state, squad, "canoness-with-jump-pack"):
		if _active_phase(state, _choice_get(state, "divine-deliverance:%d" % squad)):
			if profile.get("attacks") is int:
				profile["attacks"] = int(profile.get("attacks", 1)) + 3
			keywords["devastating-wounds"] = true
	# Zealot (Ministorum Priest).
	if melee and _squad_has_slug(state, squad, "adepta-sororitas-ministorum-priest"):
		if _active_phase(state, _choice_get(state, "zealot:%d" % squad)):
			if profile.get("attacks") is int:
				profile["attacks"] = int(profile.get("attacks", 1)) + 3
			profile["strength"] = int(profile.get("strength", 0)) + 3
	# Petals of the Bloody Rose (Triumph relic aura): melee AP improved by 1.
	if melee and _relic_aura(state, squad, "petals-of-the-bloody-rose", 6.0):
		profile["ap"] = int(profile.get("ap", 0)) - 1
	# Rites of Castigation (Castigator): ranged attacks by friendly Adepta
	# Sororitas units targeting the marked unit improve AP by 1.
	if not melee and _squad_is_sororitas(state, squad) and _castigation_active(state, target_squad):
		profile["ap"] = int(profile.get("ap", 0)) - 1
	# Judged for Execution (Intranzia Fraye): friendly Adepta Sororitas attacks
	# targeting the marked unit have LETHAL HITS.
	if _squad_is_sororitas(state, squad) and _judged_active(state, target_squad):
		keywords["lethal-hits"] = true
	# Virtue of Intolerance (Celestian Insidiants): attacks against the quarry have
	# PRECISION as well as the Hit re-roll handled above.
	if int(_soul_quarry(state, squad)) == target_squad:
		keywords["precision"] = true
	# Righteous Repugnance (Morvenn Vahl): Fidelis and the Lance of Illumination
	# gain +3 Attacks.
	if _squad_has_slug(state, squad, "morvenn-vahl"):
		if _active_phase(state, _choice_get(state, "righteous-repugnance:%d" % squad)):
			if "fidelis" in weapon_name or "lance of illumination" in weapon_name:
				if profile.get("attacks") is int:
					profile["attacks"] = int(profile.get("attacks", 1)) + 3
	profile["keywords"] = keywords

static func feels_no_pain_for_unit(state: Dictionary, unit: Dictionary) -> Array:
	var result: Array = []
	if not enabled(state):
		return result
	var squad := int(unit.get("squad", -1))
	# Null Rod: bearer's unit has Feel No Pain 4+ against mortal wounds and
	# Psychic Attacks.
	if _unit_has_wargear(unit, ["null-rod"]) or _squad_has_wargear(state, squad, ["null-rod"]):
		result.append({"target": 4, "against": "mortal"})
		result.append({"target": 4, "against": "psychic"})
	# Medicus Ministorum (Hospitaller leading): Feel No Pain 5+.
	if _leading(state, squad, "hospitaller"):
		result.append({"target": 5, "against": "any"})
	# Lifewards (Saint Celestine with one or more Geminae Superia).
	if _slug(unit) == "saint-celestine" and _unit_is_celestine(unit):
		if _squad_has_model_role(state, squad, "geminae"):
			result.append({"target": 4, "against": "any"})
	# Icon of the Valorous Heart (Triumph relic aura): Feel No Pain 6+.
	if _relic_aura(state, squad, "icon-of-the-valorous-heart", 6.0):
		result.append({"target": 6, "against": "any"})
	# Rituale Nullificatus (Celestian Insidiants).
	if _slug(unit) == "celestian-insidiants":
		result.append({"target": 4, "against": "psychic"})
		result.append({"target": 4, "against": "mortal"})
	return result

static func invulnerable_save_override(state: Dictionary, unit: Dictionary, _melee: bool) -> int:
	if not enabled(state):
		return 0
	var squad := int(unit.get("squad", -1))
	var best := 0
	# Stanchion of Holy Martyrs (Imagifier leading): 4+ invulnerable save.
	if _leading(state, squad, "imagifier"):
		best = 4
	# The Emperor's Grace (Canoness): 2+ invulnerable save until the end of the phase.
	if _squad_has_slug(state, squad, "canoness"):
		if _active_phase(state, _choice_get(state, "emperors-grace:%d" % squad)):
			best = 2 if best == 0 else mini(best, 2)
	return best

static func leadership_override(_state: Dictionary, _squad: int, base_ld: int) -> int:
	return base_ld

static func oc_bonus(state: Dictionary, model_id: int) -> int:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return 0
	# Unflinching Determination (Dogmata leading): +1 Objective Control.
	if _leading(state, int(state.units[model_id].get("squad", -1)), "dogmata"):
		return 1
	return 0

static func unit_has_stealth(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# The Pulpit of Saint Holline's Basilica (Junith Eruita): this unit has Stealth.
	return _squad_has_slug(state, squad, "junith-eruita")

static func ignores_cover(state: Dictionary, _squad: int, target_squad: int, melee: bool) -> bool:
	if not enabled(state) or melee:
		return false
	# Purge and Cleanse (Immolator): the marked unit cannot have the Benefit of Cover.
	return _purge_active(state, target_squad)

# ---------------------------------------------------------------------------
# Movement / charge hooks
# ---------------------------------------------------------------------------

static func move_bonus(state: Dictionary, squad: int) -> float:
	if not enabled(state):
		return 0.0
	var bonus := 0.0
	# The Fiery Heart (Triumph relic aura): +2" Move.
	if _relic_aura(state, squad, "the-fiery-heart", 6.0):
		bonus += 2.0
	# Anchorite Sarcophagus: Move 7".
	if _squad_has_wargear(state, squad, ["anchorite-sarcophagus"]):
		var current := _squad_move(state, squad)
		bonus += maxf(0.0, 7.0 - current)
	return bonus

static func advance_bonus(state: Dictionary, squad: int) -> int:
	if not enabled(state):
		return 0
	# The Fiery Heart (Triumph relic aura): +1 to Advance rolls.
	return 1 if _relic_aura(state, squad, "the-fiery-heart", 6.0) else 0

static func charge_modifier(state: Dictionary, squad: int) -> int:
	if not enabled(state):
		return 0
	# The Fiery Heart (Triumph relic aura): +1 to Charge rolls.
	return 1 if _relic_aura(state, squad, "the-fiery-heart", 6.0) else 0

static func can_reroll_advance(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Sacred Banner: re-roll Advance rolls for the bearer's unit.
	return _squad_has_wargear(state, squad, ["sacred-banner"])

static func can_reroll_charge(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Sacred Banner: re-roll Charge rolls for the bearer's unit.
	return _squad_has_wargear(state, squad, ["sacred-banner"])

static func charge_after_advance(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Endless Suffering (Penitent Engines).
	return _squad_has_slug(state, squad, "penitent-engines")

# ---------------------------------------------------------------------------
# Stratagem interaction
# ---------------------------------------------------------------------------

static func stratagem_cp_discount(state: Dictionary, player: int, squad: int, stratagem_id: String = "") -> int:
	if not enabled(state):
		return 0
	# Mysterious Saviours (Daemonifuge): Heroic Intervention costs 1 less CP and
	# does not consume the army's use for other units.
	if _squad_has_slug(state, squad, "daemonifuge") and stratagem_id == "heroic-intervention":
		return 1
	if stratagem_id.is_empty():
		return 0
	# Sacred Command (Canoness / Canoness with Jump Pack): once per battle round,
	# one unit with this ability reduces the CP cost of a Stratagem by 1.
	if not _squad_has_any_slug(state, squad, ["canoness", "canoness-with-jump-pack"]):
		return 0
	if _owner(state, squad) != player:
		return 0
	var key := "sacred-command:%d:%d" % [player, int(state.get("battle_round", 1))]
	return 0 if _used(state, key) > 0 else 1

static func consume_stratagem_cp_discount(state: Dictionary, player: int, squad: int, stratagem_id: String = "") -> void:
	if not enabled(state):
		return
	if _squad_has_slug(state, squad, "daemonifuge") and stratagem_id == "heroic-intervention":
		return
	if _squad_has_any_slug(state, squad, ["canoness", "canoness-with-jump-pack"]):
		_mark_used(state, "sacred-command:%d:%d" % [player, int(state.get("battle_round", 1))])

static func mysterious_saviours_bypasses_limit(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# The Daemonifuge may be targeted regardless of other uses of Heroic
	# Intervention, and that use does not prevent other uses this phase.
	return _squad_has_slug(state, squad, "daemonifuge")

# ---------------------------------------------------------------------------
# Shared datasheet helpers
# ---------------------------------------------------------------------------

static func one_shot_available(state: Dictionary, model_id: int, weapon_id: String) -> bool:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return false
	return not bool(state.units[model_id].get("one_shot_weapons_used", {}).get(weapon_id, false))

static func consume_one_shot(state: Dictionary, model_id: int, weapon_id: String) -> void:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return
	var unit: Dictionary = state.units[model_id]
	if not unit.has("one_shot_weapons_used") or not unit.one_shot_weapons_used is Dictionary:
		unit["one_shot_weapons_used"] = {}
	unit.one_shot_weapons_used[weapon_id] = true

static func cherub_limit(state: Dictionary, squad: int) -> int:
	if not _squad_has_any_slug(state, squad, CHERUB_SLUGS):
		return 0
	# Retributor Squad: Cherubs (twice per battle). Other Cherub bearers: once.
	return 2 if _squad_has_slug(state, squad, "retributor-squad") else 1

static func cherub_available(state: Dictionary, squad: int) -> bool:
	var limit := cherub_limit(state, squad)
	return limit > 0 and int(_bucket(state).get("cherub", {}).get(squad, 0)) < limit

static func cherub_gain(state: Dictionary, squad: int, roller: Callable) -> Dictionary:
	if not enabled(state) or not cherub_available(state, squad):
		return {"error": "No Cherub use remains for this unit."}
	if not acts_of_faith_used_this_phase(state, squad):
		return {"error": "Cherub is used after this unit has performed an Act of Faith."}
	var roll := int(roller.call()) if roller.is_valid() else 1
	var value := clampi(roll, 1, 6)
	_bucket(state)["cherub"][squad] = int(_bucket(state)["cherub"].get(squad, 0)) + 1
	_add_miracle_die(state, _owner(state, squad), value)
	return {"ok": true, "value": value, "remaining": cherub_limit(state, squad) - int(_bucket(state)["cherub"][squad])}

static func simulacrum_command_dice(state: Dictionary, owner: int, roller: Callable) -> Dictionary:
	if not enabled(state):
		return {"error": "Adepta Sororitas rules are not enabled."}
	if str(state.get("phase", "")) != "command" or int(state.get("active", owner)) != owner:
		return {"error": "Simulacrum Imperialis is used at the end of your Command phase."}
	var gained: Array[int] = []
	for objective: Variant in state.get("mission", {}).get("objectives", []):
		if not objective is Dictionary or int(objective.get("controller", -1)) != owner:
			continue
		var present := false
		for squad_key: Variant in state.get("squads", {}):
			var squad := int(squad_key)
			if _owner(state, squad) != owner or not _squad_has_wargear(state, squad, ["simulacrum-imperialis"]):
				continue
			for unit: Dictionary in _units(state, squad, true):
				if Objectives.in_range(unit, objective):
					present = true
					break
			if present:
				break
		if not present:
			continue
		var roll := int(roller.call()) if roller.is_valid() else 1
		if roll >= 4:
			gained.append(_add_miracle_die(state, owner, clampi(roll, 1, 6)))
	return {"ok": true, "gained": gained}

static func defenders_of_the_faith(state: Dictionary, squad: int, objective_index: int) -> Dictionary:
	if not enabled(state) or not _squad_is_sororitas(state, squad):
		return {"error": "Defenders of the Faith requires an Adepta Sororitas unit."}
	if str(state.get("phase", "")) != "command" or int(state.get("active", -1)) != _owner(state, squad):
		return {"error": "Defenders of the Faith is used at the end of your Command phase."}
	var objectives: Array = state.get("mission", {}).get("objectives", [])
	if objective_index < 0 or objective_index >= objectives.size():
		return {"error": "Unknown objective marker."}
	var objective: Dictionary = objectives[objective_index]
	if int(objective.get("controller", -1)) != _owner(state, squad):
		return {"error": "Defenders of the Faith requires an objective you control."}
	var in_range := false
	for unit: Dictionary in _units(state, squad, true):
		if Objectives.in_range(unit, objective):
			in_range = true
			break
	if not in_range:
		return {"error": "This unit is not within range of that objective marker."}
	var error := Objectives.secure(state, objective_index, _owner(state, squad))
	if not error.is_empty():
		return {"error": error}
	return {"ok": true}

# ---------------------------------------------------------------------------
# Character and support datasheet helpers
# ---------------------------------------------------------------------------

static func activate_the_emperors_grace(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "canoness"):
		return {"error": "The Emperor's Grace requires a Canoness."}
	if _used(state, "the-emperors-grace:%d" % squad) > 0:
		return {"error": "The Emperor's Grace has already been used this battle."}
	_mark_used(state, "the-emperors-grace:%d" % squad)
	_choice_set(state, "emperors-grace:%d" % squad, {"turn": int(state.get("turn", 0)), "phase": str(state.get("phase", ""))})
	return {"ok": true, "invulnerable_target": 2}

static func litany_of_deeds_value(state: Dictionary, imagifier_squad: int, destroyed_squad: int, first_roll: int, second_roll: int) -> int:
	if not enabled(state) or not _squad_has_slug(state, imagifier_squad, "imagifier"):
		return first_roll
	# Re-roll only when the destroyed Adepta Sororitas unit or model was within 12".
	if _squad_within(state, imagifier_squad, destroyed_squad, 12.0, false):
		return second_roll
	return first_roll

static func stanchion_of_holy_martyrs_save(state: Dictionary, squad: int, base_save: int) -> int:
	if not enabled(state) or not _leading(state, squad, "imagifier"):
		return base_save
	return mini(2, base_save)

static func sacred_healing(state: Dictionary, squad: int, discard_miracle: bool, d3_roll: int = 1) -> Dictionary:
	if not enabled(state) or not _leading(state, squad, "hospitaller"):
		return {"error": "Sacred Healing requires a Hospitaller leading a unit."}
	if str(state.get("phase", "")) != "command":
		return {"error": "Sacred Healing is used in your Command phase."}
	var count := 1
	if discard_miracle:
		if discard_miracle_die_value(state, _owner(state, squad)) == 0:
			return {"error": "No Miracle dice to discard."}
		count = 1 + clampi(d3_roll, 1, 3)
	return {"ok": true, "returned": _return_destroyed_models(state, squad, count)}

static func discard_miracle_die_value(state: Dictionary, owner: int) -> int:
	return discard_miracle_die(state, owner, 0)

static func salvationist_medikit(state: Dictionary, squad: int, d3_roll: int) -> Dictionary:
	if not enabled(state) or not _squad_has_wargear(state, squad, ["salvationist-medikit"]):
		return {"error": "Salvationist Medikit requires its bearer."}
	if str(state.get("phase", "")) != "command":
		return {"error": "Salvationist Medikit is used in your Command phase."}
	return {"ok": true, "returned": _return_destroyed_models(state, squad, clampi(d3_roll, 1, 3))}

static func _return_destroyed_models(state: Dictionary, squad: int, count: int) -> int:
	var returned := 0
	for unit_key: Variant in state.get("units", {}):
		if returned >= count:
			break
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("squad", -1)) != squad or int(unit.get("wounds", 0)) > 0:
			continue
		if _has_keyword(unit, "CHARACTER"):
			continue
		unit.wounds = maxi(1, int(unit.get("max_wounds", 1)))
		returned += 1
	return returned

static func laud_hailer(state: Dictionary, dialogus_squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, dialogus_squad, "dialogus"):
		return {"error": "Laud Hailer requires a Dialogus."}
	if _used(state, "laud-hailer:%d" % dialogus_squad) > 0:
		return {"error": "Laud Hailer has already been used this battle."}
	if _owner(state, target_squad) != _owner(state, dialogus_squad):
		return {"error": "Laud Hailer targets a friendly unit."}
	if not bool(state.get("squads", {}).get(target_squad, {}).get("battle_shocked", false)):
		return {"error": "The selected unit is not Battle-shocked."}
	if not _squad_within(state, dialogus_squad, target_squad, 12.0):
		return {"error": "The selected unit is not within 12\" of the Dialogus."}
	state.squads[target_squad].battle_shocked = false
	_mark_used(state, "laud-hailer:%d" % dialogus_squad)
	return {"ok": true}

static func stirring_rhetoric_value(state: Dictionary, squad: int, value: int) -> int:
	if not enabled(state) or not _leading(state, squad, "dialogus"):
		return value
	return 6

static func healing_tears(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "saint-celestine"):
		return {"error": "Healing Tears requires Saint Celestine."}
	if not _squad_on_battlefield(state, squad):
		return {"error": "Healing Tears requires this unit on the battlefield."}
	if str(state.get("phase", "")) != "command" or int(state.get("active", -1)) != _owner(state, squad):
		return {"error": "Healing Tears is used in your Command phase."}
	if not _squad_has_model_role(state, squad, "celestine"):
		return {"error": "This unit does not contain a Celestine model."}
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("squad", -1)) != squad or int(unit.get("wounds", 0)) > 0:
			continue
		if _unit_has_model_role(unit, "geminae"):
			unit.wounds = maxi(1, int(unit.get("max_wounds", 1)))
			return {"ok": true, "returned": true}
	return {"error": "No destroyed Geminae Superia model to return."}

static func miraculous_intervention(state: Dictionary, squad: int, roller: Callable) -> Dictionary:
	if not enabled(state) or not _squad_has_slug_any(state, squad, "saint-celestine"):
		return {"error": "Miraculous Intervention requires Saint Celestine."}
	if _used(state, "miraculous-intervention:%d" % squad) > 0:
		return {"error": "Miraculous Intervention has already been used."}
	var celestine: Dictionary = {}
	for unit: Dictionary in _units(state, squad, false):
		if _unit_has_model_role(unit, "celestine"):
			celestine = unit
			break
	if celestine.is_empty():
		return {"error": "This unit does not contain a Celestine model."}
	if int(celestine.get("wounds", 0)) > 0:
		return {"error": "The Celestine model has not been destroyed."}
	var roll := int(roller.call()) if roller.is_valid() else 1
	_mark_used(state, "miraculous-intervention:%d" % squad)
	if roll < 2:
		return {"ok": true, "roll": roll, "restored": false}
	return {
		"ok": true,
		"roll": roll,
		"restored": true,
		"wounds": maxi(1, int(celestine.get("max_wounds", 1))),
		"must_place_outside_engagement_range": true,
	}

static func activate_extremis_trigger_word(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "arco-flagellants"):
		return {"error": "Extremis Trigger Word requires Arco-flagellants."}
	if str(state.get("phase", "")) != "fight":
		return {"error": "Extremis Trigger Word is used when the unit is selected to fight."}
	_choice_set(state, "extremis:%d" % squad, {"turn": int(state.get("turn", 0)), "phase": str(state.get("phase", ""))})
	return {"ok": true, "attacks": 6, "hazardous": true}

static func activate_zealot(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "adepta-sororitas-ministorum-priest"):
		return {"error": "Zealot requires a Ministorum Priest."}
	if str(state.get("phase", "")) != "fight":
		return {"error": "Zealot is used in the Fight phase."}
	if _used(state, "zealot:%d" % squad) > 0:
		return {"error": "Zealot has already been used this battle."}
	_mark_used(state, "zealot:%d" % squad)
	_choice_set(state, "zealot:%d" % squad, {"turn": int(state.get("turn", 0)), "phase": str(state.get("phase", ""))})
	return {"ok": true, "strength": 3, "attacks": 3}

static func holy_mission_ability(state: Dictionary, squad: int) -> String:
	if not enabled(state) or not _squad_has_slug(state, squad, "adepta-sororitas-ministorum-priest"):
		return ""
	var slug := ""
	for unit: Dictionary in _units(state, squad, true):
		var role := str(unit.get("attachment_role", ""))
		if role == "bodyguard":
			slug = _slug(unit)
			break
	if slug == "dominion-squad":
		return "scouts-6"
	if slug == "sisters-novitiate-squad":
		return "infiltrators"
	return ""

static func holy_vanguard_applies(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "dominion-squad"):
		return false
	var record: Dictionary = state.get("squads", {}).get(squad, {})
	if not bool(record.get("attached", false)):
		return false
	if bool(record.get("embarked", false)):
		return true
	for unit: Dictionary in _units(state, squad, true):
		if int(unit.get("embarked_transport", -1)) >= 0:
			return true
	return false

static func holy_vanguard_scouts_inches() -> int:
	return 6

static func attached_unit_substitute(character_slug: String, bodyguard_slug: String, can_lead_dominion: bool) -> bool:
	# Sanctifiers: a Ministorum Priest that can join a Battle Sisters Squad can
	# join this unit instead. Celestian Insidiants: any Character that can join a
	# Dominion Squad can join this unit instead.
	if bodyguard_slug == "adepta-sororitas-sanctifiers":
		return character_slug == "adepta-sororitas-ministorum-priest"
	if bodyguard_slug == "celestian-insidiants":
		return can_lead_dominion
	return false

static func sanctifiers_priest_scouts_inches(state: Dictionary, squad: int) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "adepta-sororitas-sanctifiers"):
		return 0
	return 6 if _squad_has_keyword(state, squad, "MINISTORUM PRIEST") else 0

static func self_repair(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "sororitas-rhino"):
		return {"error": "Self Repair requires a Sororitas Rhino."}
	if str(state.get("phase", "")) != "command":
		return {"error": "Self Repair is used at the start of your Command phase."}
	for unit: Dictionary in _units(state, squad, true):
		var missing := int(unit.get("max_wounds", unit.get("wounds", 0))) - int(unit.get("wounds", 0))
		if missing > 0:
			unit.wounds = int(unit.get("wounds", 0)) + 1
			return {"ok": true, "healed": 1}
	return {"ok": true, "healed": 0}

# ---------------------------------------------------------------------------
# Shooting-phase marks
# ---------------------------------------------------------------------------

static func purge_and_cleanse(state: Dictionary, shooter_squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, shooter_squad, "immolator"):
		return {"error": "Purge and Cleanse requires an Immolator."}
	if str(state.get("phase", "")) != "shooting":
		return {"error": "Purge and Cleanse is used after this model has shot."}
	_mark_set(state, "purge:%d" % target_squad, {"turn": int(state.get("turn", 0)), "phase": str(state.get("phase", ""))})
	return {"ok": true}

static func is_purged_and_cleansed(state: Dictionary, target_squad: int) -> bool:
	return _purge_active(state, target_squad)

static func _purge_active(state: Dictionary, target_squad: int) -> bool:
	return _active_phase(state, _mark_get(state, "purge:%d" % target_squad))

static func devastating_refrain(state: Dictionary, shooter_squad: int, target_squad: int, indirect_fire: bool) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, shooter_squad, "exorcist"):
		return {"error": "Devastating Refrain requires an Exorcist."}
	if str(state.get("phase", "")) != "shooting":
		return {"error": "Devastating Refrain is used after this model has shot."}
	if not indirect_fire:
		return {"error": "Devastating Refrain requires a hit from an Indirect Fire weapon."}
	_mark_set(state, "devastating-refrain:%d" % target_squad, {"turn": int(state.get("turn", 0)), "phase": str(state.get("phase", ""))})
	return {"ok": true, "battle_shock_required": true}

static func devastating_refrain_requires_battle_shock(state: Dictionary, target_squad: int) -> bool:
	return _active_phase(state, _mark_get(state, "devastating-refrain:%d" % target_squad))

static func devastating_refrain_deadly_demise(state: Dictionary, target_squad: int) -> int:
	# Deadly Demise inflicts mortal wounds on a D6 roll of 5+ instead of 6 while
	# the Devastating Refrain mark is active.
	return 5 if devastating_refrain_requires_battle_shock(state, target_squad) else 0

static func mark_rites_of_castigation(state: Dictionary, shooter_squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, shooter_squad, "castigator"):
		return {"error": "Rites of Castigation requires a Castigator."}
	if str(state.get("phase", "")) != "shooting":
		return {"error": "Rites of Castigation is used after this model has shot."}
	_mark_set(state, "castigation:%d" % target_squad, {"turn": int(state.get("turn", 0))})
	return {"ok": true, "through_end_of_turn": true}

static func rites_of_castigation_applies(state: Dictionary, target_squad: int) -> bool:
	return _castigation_active(state, target_squad)

static func _castigation_active(state: Dictionary, target_squad: int) -> bool:
	return _active_turn(state, _mark_get(state, "castigation:%d" % target_squad))

# ---------------------------------------------------------------------------
# Fight-phase / destruction helpers
# ---------------------------------------------------------------------------

static func set_embodied_prophecy(state: Dictionary, squad: int, choice: String) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "zephyrim-squad"):
		return {"error": "Embodied Prophecy requires a Zephyrim Squad."}
	if choice not in ["sustained-hits-1", "lethal-hits"]:
		return {"error": "Unknown Embodied Prophecy choice: %s" % choice}
	if str(state.get("phase", "")) != "fight":
		return {"error": "Embodied Prophecy is used when the unit is selected to fight."}
	_choice_set(state, "embodied-prophecy:%d" % squad, {"choice": choice, "turn": int(state.get("turn", 0)), "phase": str(state.get("phase", ""))})
	return {"ok": true, "choice": choice, "both": _charged(state, squad)}

static func _apply_embodied_prophecy(state: Dictionary, squad: int, keywords: Dictionary) -> void:
	var record: Variant = _choice_get(state, "embodied-prophecy:%d" % squad)
	if not _active_phase(state, record):
		return
	var choice := str(record.get("choice", "")) if record is Dictionary else ""
	if choice == "lethal-hits" and not _charged(state, squad):
		keywords["lethal-hits"] = true
	elif choice == "sustained-hits-1" and not _charged(state, squad):
		keywords["sustained-hits"] = maxi(1, int(keywords.get("sustained-hits", 0)))
	else:
		keywords["lethal-hits"] = true
		keywords["sustained-hits"] = maxi(1, int(keywords.get("sustained-hits", 0)))

static func anguish_of_the_unredeemed(state: Dictionary, squad: int, model_id: int, fought_this_phase: bool, roller: Callable) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "mortifiers"):
		return {"error": "Anguish of the Unredeemed requires Mortifiers."}
	if not state.get("units", {}).has(model_id) or int(state.units[model_id].get("wounds", 0)) > 0:
		return {"error": "The selected model is not destroyed."}
	if fought_this_phase:
		return {"error": "A model that has already fought cannot use Anguish of the Unredeemed."}
	var roll := int(roller.call()) if roller.is_valid() else 1
	if roll < 2:
		return {"ok": true, "roll": roll, "fights_after_attacks": false}
	return {"ok": true, "roll": roll, "fights_after_attacks": true, "then_removed": true}

static func anchorite_sarcophagus_save(state: Dictionary, squad: int, base_save: int) -> int:
	if not enabled(state) or not _squad_has_wargear(state, squad, ["anchorite-sarcophagus"]):
		return base_save
	return mini(3, base_save)

static func activate_divine_deliverance(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "canoness-with-jump-pack"):
		return {"error": "Divine Deliverance requires a Canoness with Jump Pack."}
	if str(state.get("phase", "")) != "fight":
		return {"error": "Divine Deliverance is used at the start of the Fight phase."}
	if _used(state, "divine-deliverance:%d" % squad) > 0:
		return {"error": "Divine Deliverance has already been used this battle."}
	_mark_used(state, "divine-deliverance:%d" % squad)
	_choice_set(state, "divine-deliverance:%d" % squad, {"turn": int(state.get("turn", 0)), "phase": str(state.get("phase", ""))})
	return {"ok": true, "attacks": 3, "devastating_wounds": true}

static func activate_rapturous_blows(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "palatine"):
		return {"error": "Rapturous Blows requires a Palatine."}
	if str(state.get("phase", "")) != "fight":
		return {"error": "Rapturous Blows is used when this unit is selected to fight."}
	if discard_miracle_die_value(state, _owner(state, squad)) == 0:
		return {"error": "Rapturous Blows needs a Miracle die to discard."}
	_choice_set(state, "rapturous-blows:%d" % squad, {"turn": int(state.get("turn", 0)), "phase": str(state.get("phase", ""))})
	return {"ok": true}

static func rapturous_blows_active(state: Dictionary, squad: int) -> bool:
	return _active_phase(state, _choice_get(state, "rapturous-blows:%d" % squad))

static func rapturous_blows_mortal_wounds(state: Dictionary, squad: int, wounds_scored: int) -> int:
	if not rapturous_blows_active(state, squad):
		return 0
	return maxi(0, wounds_scored)

static func activate_righteous_repugnance(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "morvenn-vahl"):
		return {"error": "Righteous Repugnance requires Morvenn Vahl."}
	if str(state.get("phase", "")) not in ["shooting", "fight"]:
		return {"error": "Righteous Repugnance is used when this unit is selected to shoot or fight."}
	if discard_miracle_die_value(state, _owner(state, squad)) == 0:
		return {"error": "Righteous Repugnance needs a Miracle die to discard."}
	_choice_set(state, "righteous-repugnance:%d" % squad, {"turn": int(state.get("turn", 0)), "phase": str(state.get("phase", ""))})
	return {"ok": true, "attacks": 3}

static func record_enemy_destroyed_by_morvenn(state: Dictionary, owner: int, roller: Callable) -> Dictionary:
	if not enabled(state):
		return {"error": "Adepta Sororitas rules are not enabled."}
	var roll := int(roller.call()) if roller.is_valid() else 1
	var value := _add_miracle_die(state, owner, clampi(roll, 1, 6))
	return {"ok": true, "value": value}

static func recount_deeds_on_destroy(state: Dictionary, squad: int, owner: int, roller: Callable) -> Dictionary:
	if not enabled(state) or not _leading(state, squad, "aestred-thurga-and-agathae-dolan"):
		return {"error": "Recount the Deeds of the Saints requires Aestred Thurga and Agathae Dolan leading."}
	if not _squad_has_model_role(state, squad, "agathae"):
		return {"error": "This unit does not contain Agathae Dolan."}
	var roll := int(roller.call()) if roller.is_valid() else 1
	var value := _add_miracle_die(state, owner, clampi(roll, 1, 6))
	return {"ok": true, "value": value}

static func recount_deeds_when_agathae_destroyed(state: Dictionary, squad: int, owner: int, d3_amount: int, roller: Callable) -> Dictionary:
	if not enabled(state) or not _squad_has_model_role(state, squad, "agathae", false):
		return {"error": "This unit does not contain Agathae Dolan."}
	var gained: Array[int] = []
	for _i in range(clampi(d3_amount, 1, 3)):
		var roll := int(roller.call()) if roller.is_valid() else 1
		gained.append(_add_miracle_die(state, owner, clampi(roll, 1, 6)))
	return {"ok": true, "values": gained}

# ---------------------------------------------------------------------------
# Relics of the Matriarchs
# ---------------------------------------------------------------------------

static func select_relics_of_the_matriarchs(state: Dictionary, squad: int, relics: Array[String]) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "triumph-of-saint-katherine"):
		return {"error": "Relics of the Matriarchs requires the Triumph of Saint Katherine."}
	if relics.size() > 2:
		return {"error": "Select at most two Relics of the Matriarchs."}
	var chosen: Array[String] = []
	for relic: String in relics:
		if relic not in RELICS or relic in chosen:
			return {"error": "Invalid or duplicate relic: %s" % relic}
		chosen.append(relic)
	_choice_set(state, "relics:%d" % squad, {"relics": chosen, "battle_round": int(state.get("battle_round", 1))})
	return {"ok": true, "relics": chosen}

static func active_relics(state: Dictionary, squad: int) -> Array[String]:
	var record: Variant = _choice_get(state, "relics:%d" % squad)
	var result: Array[String] = []
	if not record is Dictionary:
		return result
	if int(record.get("battle_round", -1)) != int(state.get("battle_round", -1)):
		return result
	for relic: Variant in record.get("relics", []):
		result.append(str(relic))
	return result

static func relic_active(state: Dictionary, squad: int, relic: String) -> bool:
	return relic in active_relics(state, squad)

static func _relic_aura(state: Dictionary, squad: int, relic: String, maximum: float) -> bool:
	if not enabled(state) or not _squad_is_sororitas(state, squad):
		return false
	var owner := _owner(state, squad)
	for unit_key: Variant in state.get("units", {}):
		var source: Dictionary = state.units[unit_key]
		if int(source.get("owner", -2)) != owner or int(source.get("wounds", 0)) <= 0:
			continue
		if not bool(source.get("on_battlefield", true)):
			continue
		if _slug(source) != "triumph-of-saint-katherine":
			continue
		if not relic_active(state, int(source.get("squad", -1)), relic):
			continue
		for member: Dictionary in _units(state, squad, true):
			if Geometry.edge(source, member) <= maximum + 0.001:
				return true
	return false

static func can_reroll_battle_shock(state: Dictionary, squad: int) -> bool:
	# Censer of the Sacred Rose (Triumph relic aura): re-roll Battle-shock tests.
	return enabled(state) and _relic_aura(state, squad, "censer-of-the-sacred-rose", 6.0)

static func acts_of_faith_per_phase(state: Dictionary, squad: int) -> int:
	if not enabled(state):
		return 1
	# Simulacrum of the Ebon Chalice (Triumph relic aura): up to two Acts of Faith
	# per phase instead of one.
	return 2 if _relic_aura(state, squad, "simulacrum-of-the-ebon-chalice", 6.0) else 1

static func solemn_procession_value(state: Dictionary, value: int, at_start_of_turn: bool) -> int:
	# Solemn Procession only replaces the roll for Miracle dice gained at the
	# start of your turn, so the caller must state that window explicitly.
	if not enabled(state) or not at_start_of_turn:
		return value
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("wounds", 0)) > 0 and bool(unit.get("on_battlefield", true)) and _slug(unit) == "triumph-of-saint-katherine":
			return 6
	return value

static func fiery_conviction(state: Dictionary, squad: int, mode: String, leadership_passed: bool = false) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "junith-eruita"):
		return {"error": "Fiery Conviction requires Junith Eruita."}
	if not _squad_on_battlefield(state, squad):
		return {"error": "Fiery Conviction requires Junith Eruita on the battlefield."}
	if str(state.get("phase", "")) != "command" or int(state.get("active", -1)) != _owner(state, squad):
		return {"error": "Fiery Conviction is used at the start of your Command phase."}
	if mode == "discard-miracle-die":
		if discard_miracle_die_value(state, _owner(state, squad)) == 0:
			return {"error": "No Miracle die to discard."}
	elif mode == "leadership-test":
		if not leadership_passed:
			return {"ok": true, "cp": 0}
	else:
		return {"error": "Unknown Fiery Conviction mode: %s" % mode}
	if state.has("cp") and _owner(state, squad) in [1, 2]:
		state.cp[_owner(state, squad)] = int(state.cp.get(_owner(state, squad), 0)) + 1
	return {"ok": true, "cp": 1}

# ---------------------------------------------------------------------------
# Enemy-facing / timing helpers
# ---------------------------------------------------------------------------

static func executioner_of_heretics_penalty(state: Dictionary, enemy_squad: int) -> int:
	if not enabled(state):
		return 0
	for unit_key: Variant in state.get("units", {}):
		var source: Dictionary = state.units[unit_key]
		if int(source.get("wounds", 0)) <= 0 or _slug(source) != "dogmata":
			continue
		for target: Dictionary in _units(state, enemy_squad, true):
			if Geometry.edge(source, target) <= 6.001:
				return -1
	return 0

static func holy_judgement_test_modifier(state: Dictionary, target_squad: int) -> int:
	if not enabled(state):
		return 0
	return -2 if _squad_has_keyword(state, target_squad, "CHAOS") else 0

static func holy_judgement(state: Dictionary, squad: int, target_squad: int, battle_shock_passed: bool, visible: bool = true) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "daemonifuge"):
		return {"error": "Holy Judgement requires the Daemonifuge."}
	if str(state.get("phase", "")) != "shooting" or int(state.get("active", -1)) != _owner(state, squad):
		return {"error": "Holy Judgement is used at the start of your Shooting phase."}
	if not _squad_within(state, squad, target_squad, 12.0):
		return {"error": "Holy Judgement requires a target within 12\"."}
	if not visible:
		return {"error": "Holy Judgement requires a visible target."}
	if battle_shock_passed:
		return {"ok": true, "mortal_wounds": 0}
	return {"ok": true, "mortal_wounds": 3}

static func righteous_denunciation_targets(state: Dictionary, squad: int) -> Array[int]:
	var result: Array[int] = []
	if not enabled(state) or not _squad_has_slug(state, squad, "intranzia-fraye"):
		return result
	if str(state.get("phase", "")) != "fight":
		return result
	var owner := _owner(state, squad)
	for squad_key: Variant in state.get("squads", {}):
		var enemy := int(squad_key)
		if int(state.squads[enemy].get("owner", -1)) == owner:
			continue
		if _squad_within(state, squad, enemy, 6.0):
			result.append(enemy)
	return result

static func righteous_denunciation_modifier() -> int:
	return -1

static func judged_for_execution(state: Dictionary, squad: int, target_squad: int, visible: bool = true) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "intranzia-fraye"):
		return {"error": "Judged for Execution requires Intranzia Fraye."}
	if str(state.get("phase", "")) != "movement" or int(state.get("active", -1)) != _owner(state, squad):
		return {"error": "Judged for Execution is used at the end of your Movement phase."}
	if not _squad_within(state, squad, target_squad, 18.0):
		return {"error": "Judged for Execution requires a target within 18\"."}
	if not visible:
		return {"error": "Judged for Execution requires a visible target."}
	_mark_set(state, "judged:%d" % target_squad, {"turn": int(state.get("turn", 0))})
	return {"ok": true, "until_next_command_phase": true}

static func judged_for_execution_active(state: Dictionary, target_squad: int) -> bool:
	return _judged_active(state, target_squad)

static func _judged_active(state: Dictionary, target_squad: int) -> bool:
	var record: Variant = _mark_get(state, "judged:%d" % target_squad)
	if not record is Dictionary:
		return false
	# Marked at the end of your Movement phase: it lasts through the opponent's
	# turn and expires when your next Command phase starts (turn + 2).
	return int(state.get("turn", -1)) <= int(record.get("turn", -1)) + 1

static func set_soul_quarry(state: Dictionary, squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "celestian-insidiants"):
		return {"error": "Virtue of Intolerance requires Celestian Insidiants."}
	if int(state.get("battle_round", 1)) > 1:
		return {"error": "The quarry is selected at the start of the battle."}
	_bucket(state)["quarries"][squad] = {"target": target_squad}
	return {"ok": true, "quarry": target_squad}

static func _soul_quarry(state: Dictionary, squad: int) -> int:
	return int(_bucket(state).get("quarries", {}).get(squad, {}).get("target", -1))

static func soul_quarry(state: Dictionary, squad: int) -> int:
	return _soul_quarry(state, squad)

static func denuncia_oratory(state: Dictionary, squad: int, new_quarry: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "celestian-insidiants"):
		return {"error": "Denuncia Oratory requires Celestian Insidiants."}
	if not _squad_has_wargear(state, squad, ["denuncia-oratory"]):
		return {"error": "Denuncia Oratory requires its bearer."}
	_bucket(state)["quarries"][squad] = {"target": new_quarry}
	return {"ok": true, "quarry": new_quarry}

static func record_sororitas_unit_destroyed(state: Dictionary, enemy_squad: int) -> void:
	if not enabled(state) or not state.get("squads", {}).has(enemy_squad):
		return
	state.squads[enemy_squad]["destroyed_adepta_sororitas"] = true

static func _destroyed_sororitas(state: Dictionary, squad: int) -> bool:
	return bool(state.get("squads", {}).get(squad, {}).get("destroyed_adepta_sororitas", false))

static func righteous_awareness_applies(state: Dictionary, squad: int, enemy_squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "dominion-squad"):
		return false
	if str(state.get("phase", "")) != "movement":
		return false
	if int(state.get("active", -1)) == _owner(state, squad):
		return false
	if _squad_engaged(state, squad):
		return false
	return _squad_within(state, squad, enemy_squad, 8.0)

static func righteous_awareness_distance(roller: Callable) -> int:
	return clampi(int(roller.call()) if roller.is_valid() else 1, 1, 6)

static func angelic_ascent(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "seraphim-squad"):
		return {"error": "Angelic Ascent requires a Seraphim Squad."}
	if str(state.get("phase", "")) != "shooting" or int(state.get("active", -1)) != _owner(state, squad):
		return {"error": "Angelic Ascent is used after this unit has shot in your Shooting phase."}
	if not bool(state.get("squads", {}).get(squad, {}).get("shot", false)):
		return {"error": "Angelic Ascent is used after this unit has shot."}
	if _squad_engaged(state, squad):
		return {"error": "Angelic Ascent requires the unit not to be within Engagement Range."}
	return {"ok": true, "distance": 6, "cannot_charge": true}

static func supreme_commander_applies(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	return _squad_has_slug(state, squad, "morvenn-vahl")

static func supreme_commander_warlord_required(state: Dictionary) -> bool:
	if not enabled(state):
		return false
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("wounds", 0)) > 0 and _slug(unit) == "morvenn-vahl":
			return true
	return false

# ---------------------------------------------------------------------------
# Lifecycle
# ---------------------------------------------------------------------------

static func start_battle_round(state: Dictionary) -> void:
	if not enabled(state):
		return
	ensure_state(state)
	_bucket(state)["marks"] = {}
	_bucket(state)["choices"] = {}

static func start_command(state: Dictionary) -> void:
	if not enabled(state):
		return
	ensure_state(state)
	# Self Repair (Sororitas Rhino): regain 1 lost wound at the start of your
	# Command phase.
	var active := int(state.get("active", -1))
	for squad_key: Variant in state.get("squads", {}):
		var squad := int(squad_key)
		if _owner(state, squad) != active:
			continue
		if not _squad_has_slug(state, squad, "sororitas-rhino"):
			continue
		for unit: Dictionary in _units(state, squad, true):
			var missing := int(unit.get("max_wounds", unit.get("wounds", 0))) - int(unit.get("wounds", 0))
			if missing > 0:
				unit.wounds = int(unit.get("wounds", 0)) + 1
				break

static func end_turn(state: Dictionary) -> void:
	if not enabled(state):
		return
	ensure_state(state)
	# Purge/Castigation/Devastating Refrain marks expire through their own
	# turn/phase predicates. Judged for Execution lasts until your next Command
	# phase, so it must survive the end of this turn.
	var marks: Dictionary = _bucket(state)["marks"]
	for key: Variant in marks.keys():
		if not str(key).begins_with("judged:"):
			marks.erase(key)

# ---------------------------------------------------------------------------
# Internal lookups
# ---------------------------------------------------------------------------

static func _is_sisters_repentia(unit: Dictionary) -> bool:
	if _unit_has_model_role(unit, "sisters repentia"):
		return true
	if _unit_has_model_role(unit, "repentia superior"):
		return false
	return _unit_has_model_role(unit, "repentia")

static func _unit_is_celestine(unit: Dictionary) -> bool:
	if _unit_has_model_role(unit, "geminae"):
		return false
	if _unit_has_model_role(unit, "celestine"):
		return true
	# Fallback for rosters that do not store model roles: Celestine is the only
	# CHARACTER model in her unit.
	return _has_keyword(unit, "CHARACTER")

static func _squad_move(state: Dictionary, squad: int) -> float:
	var current := 0.0
	for unit: Dictionary in _units(state, squad, true):
		current = maxf(current, float(unit.get("movement", 0)))
	var stats: Variant = state.get("squads", {}).get(squad, {}).get("stats", {})
	if stats is Dictionary:
		current = maxf(current, float(stats.get("movement_inches", 0)))
	return current
