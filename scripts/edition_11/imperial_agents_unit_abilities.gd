extends RefCounted
## Imperial Agents datasheet unit abilities (Wahapedia 11e snapshot 20261031T053336Z).
##
## Bounded Track A layer for all 29 Imperial Agents reference sheets. Combat,
## movement and defence effects are exposed through the FactionRegistry hooks and
## are consumed by imperial_agents_rules.gd. Effects whose timing window is not
## modelled by the engine (phase selections, once-per-battle tokens, redeploys,
## replacement rolls and Assigned Agents construction buckets) are explicit
## helpers owned by the flow that knows the window.
##
## Nothing here claims army legality or mission certification. Optional wargear
## is read from the unit dictionary so the saved-equipment layer remains the
## authority: `wargear` / `ia_wargear` lists, the saved equipment fields
## (`ia_inquisitor_*`, `ia_breacher_loadout`, `ia_arbites_loadout`,
## `ia_subductor_nuncio_aquila`, `ia_gk_terminator_loadout`,
## `ia_sanctifier_loadout`, `ia_sob_loadout`, `ia_aquila_loadout`, ...), the
## `saved_model_equipment` dictionary, or a boolean `ia_<normalised-id>` flag.
##
## This module must not preload imperial_agents_rules.gd (architecture gate);
## small lookups are duplicated locally on purpose.
const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const Objectives = preload("res://scripts/edition_11/objectives.gd")

const ID := "imperial-agents-11e-datasheet-abilities-v1"
const DEFINITION_PREFIX := "40kdc:11e:imperial-agents:"

## Every non-core datasheet ability implemented by this module. The subset that
## already exists as a supported capability_registry id is listed in
## imperial_agents_rules.gd DATASHEET_CAPABILITIES for runtime admission.
const IMPLEMENTED_SLUGS: Array[String] = [
	"deadshot", "shieldbreaker", "shadow-assignment", "acrobatic-escape", "reign-of-confusion",
	"frenzon", "overkill", "etheric-emergence", "abomination", "soulless-horror", "psychic-assassin",
	"authority-of-the-inquisition", "psyoculum", "no-mercy", "malefic-wardings", "spy-network",
	"glovodan-psyber-eagle", "power-of-the-rosette", "blessed-wardings", "psychic-gifts",
	"xenos-hunter", "psychic-veil", "masters-of-close-confines", "navy-bodyguard",
	"breaching-team", "gheistskull", "cat-unit", "endurant-shield", "one-shot",
	"merciless-judgement", "nuncio-aquila", "dedication-to-duty", "imperial-law",
	"arbites-medi-kit", "soulguilt-scanner", "backroom-deals", "warrant-of-trade",
	"healing-serum", "gaze-into-the-empyrean", "third-eye", "loyal-henchmen", "tome-skull",
	"inquisitorial-henchmen", "holy-hatred", "zealot", "hammerhand", "ancients-banner",
	"narthecium", "rites-of-teleportation", "tactical-instinct", "unstoppable-champion",
	"watch-master", "strategic-acumen", "purgatus-quarry", "death-to-the-alien",
	"astartes-shield", "blackstar-cluster-launcher", "auspex-array", "defenders-of-the-faith",
	"incensor-cherub", "simulacrum-imperialis", "purge-and-cleanse", "rapid-deployment",
	"self-repair", "ministorum-sermon", "cherub", "salvationist-medikit", "kill-team",
	"on-my-signal-fire", "tox-cycler", "attached-unit",
]

const ASSASSIN_SLUGS: Array[String] = [
	"vindicare-assassin", "callidus-assassin", "eversor-assassin", "culexus-assassin",
]
const INQUISITOR_SLUGS: Array[String] = [
	"inquisitor", "inquisitor-greyfax", "inquisitor-coteaz", "inquisitor-draxus", "inquisitor-kroyle",
]
const DEATH_TO_THE_ALIEN_SQUADS: Array[String] = ["deathwatch-kill-team", "aquila-kill-team"]
const COMMAND_REROLL_IDS: Array[String] = ["command-reroll", "command-reroll-stratagem"]
const DOCTRINES: Array[String] = ["devastator", "tactical", "assault"]

const STATE_KEYS: Array[String] = [
	"deadshot", "shieldbreaker", "reign_of_confusion", "overkill", "etheric_emergence",
	"soulless_horror", "glovodan", "psychic_veil", "cat_unit", "gheistskull", "nuncio_aquila",
	"imperial_law", "backroom_deals", "warrant_of_trade", "zealot", "strategic_acumen",
	"purgatus_quarry", "tox_cycler", "on_my_signal_fire", "purge_and_cleanse",
	"defenders_of_the_faith", "cherub", "one_shot", "used_once", "acrobatic_escape",
]

# ---------------------------------------------------------------------------
# State and shared lookups
# ---------------------------------------------------------------------------

static func enabled(state: Dictionary) -> bool:
	return bool(state.get("imperial_agents", {}).get("enabled", false))

static func ensure_state(state: Dictionary) -> void:
	if not state.has("imperial_agents") or not state.imperial_agents is Dictionary:
		state["imperial_agents"] = {"enabled": true}
	var bucket: Dictionary = state.imperial_agents
	if not bucket.has("datasheet_abilities") or not bucket.datasheet_abilities is Dictionary:
		bucket["datasheet_abilities"] = {}
	var db: Dictionary = bucket.datasheet_abilities
	for key: String in STATE_KEYS:
		if not db.has(key):
			db[key] = {}

static func _db(state: Dictionary) -> Dictionary:
	ensure_state(state)
	return state.imperial_agents.datasheet_abilities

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

static func _squad_led_by_any(state: Dictionary, squad: int, slugs: Array[String]) -> bool:
	for slug: String in slugs:
		if _leading(state, squad, slug):
			return true
	return false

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

static func _squad_engaged(state: Dictionary, squad: int) -> bool:
	var owner := _owner(state, squad)
	for unit: Dictionary in _units(state, squad, true):
		for enemy_key: Variant in state.get("squads", {}):
			var enemy := int(enemy_key)
			if int(state.squads[enemy].get("owner", -1)) == owner:
				continue
			for other: Dictionary in _units(state, enemy, true):
				if Geometry.within_engagement(unit, other):
					return true
	return false

static func _farther_than(state: Dictionary, squad: int, inches: float) -> bool:
	var owner := _owner(state, squad)
	for unit: Dictionary in _units(state, squad, true):
		for enemy_key: Variant in state.get("squads", {}):
			var enemy := int(enemy_key)
			if int(state.squads[enemy].get("owner", -1)) == owner:
				continue
			for other: Dictionary in _units(state, enemy, true):
				if Geometry.edge(unit, other) <= inches + 0.001:
					return false
	return true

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

static func _first_model(state: Dictionary, squad: int) -> int:
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("squad", -1)) == squad and int(unit.get("wounds", 0)) > 0:
			return int(unit_key)
	return -1

static func _has_wargear(unit: Dictionary, wargear_id: String) -> bool:
	var flag := "ia_" + wargear_id.replace("-", "_")
	if bool(unit.get(flag, false)):
		return true
	# Saved-equipment aliases that do not follow the ia_<id> pattern.
	if wargear_id == "nuncio-aquila" and bool(unit.get("ia_subductor_nuncio_aquila", false)):
		return true
	for list_key: String in ["wargear", "ia_wargear"]:
		if wargear_id in unit.get(list_key, []):
			return true
	for field: Variant in unit:
		var value: Variant = unit[field]
		if value is String and str(value) == wargear_id:
			return true
		if value is Dictionary and wargear_id in value.values():
			return true
	return false

static func _squad_has_wargear(state: Dictionary, squad: int, wargear_id: String) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		if _has_wargear(unit, wargear_id):
			return true
	return false

static func _loadout(unit: Dictionary, field: String) -> String:
	return str(unit.get(field, ""))

static func _objective_index(state: Dictionary, objective_id: Variant) -> int:
	var objectives: Array = state.get("mission", {}).get("objectives", [])
	if objectives.is_empty():
		return -1
	if typeof(objective_id) == TYPE_INT:
		var index := int(objective_id)
		return index if index >= 0 and index < objectives.size() else -1
	for index in range(objectives.size()):
		var objective: Variant = objectives[index]
		if not objective is Dictionary:
			continue
		if str(objective.get("id", objective.get("name", ""))) == str(objective_id):
			return index
	return -1

static func _objective_within(state: Dictionary, squad: int, objective: Dictionary, maximum: float) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		if Objectives.distance(unit, objective) <= maximum + 0.001:
			return true
	return false

static func _squad_within_any_objective(state: Dictionary, squad: int) -> bool:
	for objective: Variant in state.get("mission", {}).get("objectives", []):
		if objective is Dictionary:
			for unit: Dictionary in _units(state, squad, true):
				if Objectives.in_range(unit, objective):
					return true
	return false

static func _apply_mortal_wounds(state: Dictionary, squad: int, amount: int) -> int:
	var remaining := maxi(0, amount)
	var applied := 0
	for unit_key: Variant in state.get("units", {}):
		if remaining <= 0:
			break
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("squad", -1)) != squad or int(unit.get("wounds", 0)) <= 0:
			continue
		var dealt := mini(remaining, int(unit.get("wounds", 0)))
		unit["wounds"] = int(unit.get("wounds", 0)) - dealt
		remaining -= dealt
		applied += dealt
	return applied

static func _return_destroyed_models(state: Dictionary, squad: int, count: int, exclude_characters: bool) -> int:
	var returned := 0
	for unit_key: Variant in state.get("units", {}):
		if returned >= count:
			break
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("squad", -1)) != squad or int(unit.get("wounds", 0)) > 0:
			continue
		if exclude_characters and (_has_keyword(unit, "CHARACTER") or str(unit.get("attachment_role", "")) == "leader"):
			continue
		unit["wounds"] = maxi(1, int(unit.get("max_wounds", 1)))
		returned += 1
	return returned

static func _used(state: Dictionary, key: String) -> bool:
	return int(_db(state).used_once.get(key, 0)) > 0

static func _mark_used(state: Dictionary, key: String) -> void:
	_db(state).used_once[key] = 1

static func _turn(state: Dictionary) -> int:
	return int(state.get("turn", 0))

static func _phase(state: Dictionary) -> String:
	return str(state.get("phase", ""))

# ---------------------------------------------------------------------------
# Combat hooks
# ---------------------------------------------------------------------------

static func hit_bonus(state: Dictionary, squad: int, _model: int, target_squad: int, _melee: bool) -> int:
	if not enabled(state):
		return 0
	var modifier := 0
	# No Mercy (Inquisitor Greyfax leading): +1 Hit against Below Half-strength.
	if _leading(state, squad, "inquisitor-greyfax") and _below_half_strength(state, target_squad):
		modifier += 1
	# Xenos Hunter (Inquisitor Draxus leading): +1 Hit against non-IMPERIUM/CHAOS.
	if _leading(state, squad, "inquisitor-draxus"):
		if not _squad_has_keyword(state, target_squad, "IMPERIUM") and not _squad_has_keyword(state, target_squad, "CHAOS"):
			modifier += 1
	return modifier

static func hit_reroll(state: Dictionary, squad: int, model: int, target_squad: int, _melee: bool,
		_weapon_keywords: Dictionary = {}) -> String:
	if not enabled(state) or not state.get("units", {}).has(model):
		return "none"
	var slug := _slug(state.units[model])
	# Watch Master: this model's attacks against CHARACTER re-roll Hit rolls of 1.
	if slug == "imperial-agents-watch-master" and _squad_has_keyword(state, target_squad, "CHARACTER"):
		return "ones"
	# Death to the Alien (Deathwatch/Aquila Kill Team).
	if _squad_has_any_slug(state, squad, DEATH_TO_THE_ALIEN_SQUADS):
		if not _squad_has_keyword(state, target_squad, "IMPERIUM") and not _squad_has_keyword(state, target_squad, "CHAOS"):
			return "failed"
		return "ones"
	# On My Signal, Fire! (Inquisitor Kroyle): friendly Agents or Imperium Battleline re-roll Hit.
	if on_my_signal_fire_active(state, target_squad) and _on_my_signal_attacker(state, squad):
		return "failed"
	return "none"

static func wound_reroll(state: Dictionary, squad: int, model: int, target_squad: int, _melee: bool) -> String:
	if not enabled(state):
		return "none"
	# Watch Master: this model's attacks against CHARACTER re-roll Wound rolls of 1.
	if state.get("units", {}).has(model) and _slug(state.units[model]) == "imperial-agents-watch-master":
		if _squad_has_keyword(state, target_squad, "CHARACTER"):
			return "ones"
	# Purgatus Quarry (Watch Master): the unit's attacks re-roll Wound rolls of 1 against the hunted unit.
	if purgatus_quarry_target(state, squad) == target_squad:
		return "ones"
	# Breaching Team (Imperial Navy Breachers).
	if _squad_has_slug(state, squad, "imperial-navy-breachers"):
		if _squad_within_any_objective(state, target_squad):
			return "failed"
		return "ones"
	return "none"

static func attacker_wound_modifier(state: Dictionary, squad: int, _model: int, target_squad: int, melee: bool) -> int:
	if not enabled(state):
		return 0
	var modifier := 0
	# Merciless Judgement (Vigilant Squad): +1 Wound on ranged attacks against Below Half-strength.
	if not melee and _squad_has_slug(state, squad, "vigilant-squad") and _below_half_strength(state, target_squad):
		modifier += 1
	# Ministorum Sermon (Sanctifiers with a Ministorum Priest): +1 Wound on melee attacks.
	if melee and _squad_has_slug(state, squad, "sanctifiers") and _squad_has_ministorum_priest(state, squad):
		modifier += 1
	return mini(1, modifier)

static func defender_wound_modifier(state: Dictionary, target_squad: int, _strength: int, _toughness: int, _melee: bool) -> int:
	if not enabled(state):
		return 0
	# Loyal Henchmen (Inquisitorial Agents led by an Inquisitor): -1 Wound.
	if _squad_has_slug(state, target_squad, "inquisitorial-agents") and _squad_led_by_any(state, target_squad, INQUISITOR_SLUGS):
		return -1
	return 0

static func apply_weapon_bonuses(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool,
		profile: Dictionary) -> void:
	if not enabled(state):
		return
	if not profile.has("keywords"):
		profile["keywords"] = {}
	var keywords: Dictionary = profile.get("keywords", {})
	# Psyoculum (Inquisitor Greyfax leading): ranged weapons gain Anti-Psyker 4+.
	if not melee and _leading(state, squad, "inquisitor-greyfax"):
		keywords["anti-psyker"] = mini(4, int(keywords.get("anti-psyker", 4)))
	# Holy Hatred (Ministorum Priest leading): melee weapons gain Sustained Hits 1.
	if melee and _leading(state, squad, "ministorum-priest"):
		keywords["sustained-hits"] = maxi(1, int(keywords.get("sustained-hits", 0)))
	# Tactical Instinct (Watch Captain Artemis): this unit's attacks have Sustained Hits 1.
	if _squad_has_slug(state, squad, "imperial-agents-watch-captain-artemis"):
		keywords["sustained-hits"] = maxi(1, int(keywords.get("sustained-hits", 0)))
	# Hammerhand (Grey Knights Terminators after a Charge move): melee weapons gain Lethal Hits.
	if melee and _squad_has_slug(state, squad, "grey-knights-terminator-squad") and _charged(state, squad):
		keywords["lethal-hits"] = true
	# Masters of Close Confines (Voidsmen-at-arms, closest eligible ranged target): Lethal Hits.
	if not melee and _squad_has_slug(state, squad, "voidsmen-at-arms") and _is_closest_target(state, model, target_squad):
		keywords["lethal-hits"] = true
	# CAT Unit (Imperial Navy Breachers): ranged weapons gain Ignores Cover this phase.
	if not melee and cat_unit_active(state, squad):
		keywords["ignores-cover"] = true
	# Soulguilt Scanner (Exaction Squad): the bearer's unit ranged weapons ignore cover.
	if not melee and _squad_has_wargear(state, squad, "soulguilt-scanner"):
		keywords["ignores-cover"] = true
	# Auspex Array (Corvus Blackstar): ranged attacks ignore cover.
	if not melee and _squad_has_slug(state, squad, "imperial-agents-corvus-blackstar"):
		keywords["ignores-cover"] = true
	# Imperial Law (Exaction Squad): selected enemy is hit with Lethal Hits and Precision.
	if imperial_law_target(state, squad) == target_squad:
		keywords["lethal-hits"] = true
		keywords["precision"] = true
	# Overkill (Eversor Assassin): +3 Attacks with melee weapons until end of turn.
	if melee and state.get("units", {}).has(model) and _slug(state.units[model]) == "eversor-assassin":
		if overkill_active(state, squad) and profile.get("attacks") is int:
			profile["attacks"] = int(profile.get("attacks", 1)) + 3
	# Zealot (Ministorum Priest): +3 Strength and Attacks with this model's melee weapons.
	if melee and state.get("units", {}).has(model) and _slug(state.units[model]) == "ministorum-priest":
		if zealot_active(state, squad):
			profile["strength"] = int(profile.get("strength", 0)) + 3
			if profile.get("attacks") is int:
				profile["attacks"] = int(profile.get("attacks", 1)) + 3
	# Psychic Assassin (Culexus Assassin): Animus speculum attacks vs PSYKER become 6 Attacks.
	if not melee and state.get("units", {}).has(model) and _slug(state.units[model]) == "culexus-assassin":
		if _squad_has_keyword(state, target_squad, "PSYKER"):
			profile["attacks"] = 6
	# Tox-cycler (Inquisitor Kroyle): the named weapon gains +2 Strength and Damage (max 6).
	if not melee and state.get("units", {}).has(model) and _slug(state.units[model]) == "inquisitor-kroyle":
		if tox_cycler_active(state, squad) and "tox-cycler" in str(profile.get("name", "")).to_lower():
			profile["strength"] = int(profile.get("strength", 0)) + 2
			var damage := int(profile.get("damage", 0)) + 2
			profile["damage"] = mini(6, maxi(damage, 1))
	profile["keywords"] = keywords

static func invulnerable_save_override(state: Dictionary, unit: Dictionary, _melee: bool) -> int:
	if not enabled(state):
		return 0
	var squad := int(unit.get("squad", -1))
	var best := 0
	# Blessed Wardings (Inquisitor leading): 6+ invulnerable save.
	if _is_inquisitor_unit(unit) and not has_psychic_gifts(unit) and _leading(state, squad, _slug(unit)):
		best = _lower_save(best, 6)
	# Malefic Wardings (Inquisitor Coteaz leading): 6+ invulnerable save.
	if _slug(unit) == "inquisitor-coteaz" and _leading(state, squad, "inquisitor-coteaz"):
		best = _lower_save(best, 6)
	# Endurant Shield (Imperial Navy Breachers wargear): 4+ invulnerable save.
	if _has_wargear(unit, "endurant-shield"):
		best = _lower_save(best, 4)
	# Astartes Shield (Deathwatch/Aquila Kill Team wargear): 4+ invulnerable save.
	if _slug(unit) in DEATH_TO_THE_ALIEN_SQUADS and _has_astartes_shield(unit):
		best = _lower_save(best, 4)
	return best

static func oc_bonus(state: Dictionary, model_id: int) -> int:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return 0
	var unit: Dictionary = state.units[model_id]
	# Ancient's Banner (Grey Knights Terminators): +1 Objective Control to the bearer's unit.
	if _slug(unit) == "grey-knights-terminator-squad":
		if _squad_has_wargear(state, int(unit.get("squad", -1)), "ancients-banner"):
			return 1
	return 0

static func leadership_override(state: Dictionary, squad: int, base_ld: int) -> int:
	if not enabled(state):
		return base_ld
	# Simulacrum Imperialis: improve the bearer's unit Leadership by 1.
	if _squad_has_wargear(state, squad, "simulacrum-imperialis"):
		return maxi(1, base_ld - 1)
	return base_ld

static func feels_no_pain_for_unit(state: Dictionary, unit: Dictionary) -> Array:
	var result: Array = []
	if not enabled(state):
		return result
	# Abomination (Culexus Assassin): Feel No Pain 2+ against Psychic Attacks.
	if _slug(unit) == "culexus-assassin" or _has_wargear(unit, "abomination"):
		result.append({"target": 2, "against": "psychic"})
	return result

static func charge_modifier(_state: Dictionary, _squad: int) -> int:
	return 0

static func can_reroll_advance(_state: Dictionary, _squad: int) -> bool:
	return false

static func can_reroll_charge(_state: Dictionary, _squad: int) -> bool:
	return false

static func charge_after_advance(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Frenzon (Eversor Assassin): eligible to shoot and charge after Advancing.
	if _squad_has_slug(state, squad, "eversor-assassin"):
		return true
	# Strategic Acumen (Watch Master): Assault doctrine for this unit.
	return strategic_acumen_doctrine(state, squad) == "assault"

static func charge_after_fallback(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Strategic Acumen (Watch Master): Tactical doctrine for this unit.
	return strategic_acumen_doctrine(state, squad) == "tactical"

static func shoot_after_fallback(state: Dictionary, squad: int) -> bool:
	return charge_after_fallback(state, squad)

static func can_shoot_after_advance(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Frenzon (Eversor Assassin).
	if _squad_has_slug(state, squad, "eversor-assassin"):
		return true
	# Strategic Acumen (Watch Master): Devastator doctrine for this unit.
	return strategic_acumen_doctrine(state, squad) == "devastator"

static func move_bonus(state: Dictionary, squad: int) -> float:
	if not enabled(state):
		return 0.0
	# Overkill (Eversor Assassin): +6" Move until the end of the turn.
	return 6.0 if overkill_active(state, squad) else 0.0

static func charge_blocked(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Etheric Emergence (Culexus Assassin): cannot declare a charge until end of turn.
	return etheric_emergence_active(state, squad)

static func allows_first_turn_ingress(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Acrobatic Escape (Callidus Assassin): must ingress next Movement phase, including the first turn.
	return acrobatic_escape_pending(state, squad)

static func record_ingress_setup(state: Dictionary, squad: int) -> void:
	if enabled(state):
		_db(state).acrobatic_escape.erase(squad)

static func ignores_cover(state: Dictionary, _squad: int, target_squad: int, melee: bool) -> bool:
	if not enabled(state) or melee:
		return false
	# Glovodan Psyber-eagle and Purge and Cleanse remove the target's Benefit of Cover.
	return glovodan_blocks_cover(state, target_squad) or purge_and_cleanse_active(state, target_squad)

static func stratagem_cp_discount(state: Dictionary, _player: int, squad: int, stratagem_id: String = "") -> int:
	if not enabled(state):
		return 0
	# Incensor Cherub / Cherub: one Command Re-roll for 0CP, once per battle.
	if stratagem_id in COMMAND_REROLL_IDS and cherub_available(state, squad):
		return 1
	return 0

static func consume_stratagem_cp_discount(state: Dictionary, _player: int, squad: int, stratagem_id: String = "") -> void:
	if not enabled(state):
		return
	if stratagem_id in COMMAND_REROLL_IDS:
		_consume_cherub(state, squad)

static func _lower_save(current: int, candidate: int) -> int:
	return candidate if current == 0 else mini(current, candidate)

# ---------------------------------------------------------------------------
# Assassins
# ---------------------------------------------------------------------------

static func activate_deadshot(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "vindicare-assassin"):
		return {"error": "Deadshot requires a Vindicare Assassin."}
	_db(state).deadshot[squad] = {"turn": _turn(state), "phase": _phase(state)}
	return {"ok": true, "lone_operative_ignored": true, "detection_bonus_inches": 15}

static func deadshot_active(state: Dictionary, squad: int) -> bool:
	var record: Variant = _db(state).deadshot.get(squad, {})
	return record is Dictionary and int(record.get("turn", -1)) == _turn(state) \
		and str(record.get("phase", "")) == _phase(state)

static func deadshot_detection_bonus(state: Dictionary, squad: int) -> int:
	return 15 if deadshot_active(state, squad) else 0

static func consume_deadshot(state: Dictionary, squad: int) -> void:
	if enabled(state):
		_db(state).deadshot.erase(squad)

static func activate_shieldbreaker(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "vindicare-assassin"):
		return {"error": "Shieldbreaker requires a Vindicare Assassin."}
	var key := "shieldbreaker:%d" % squad
	if _used(state, key):
		return {"error": "Shieldbreaker has already been used."}
	_mark_used(state, key)
	_db(state).shieldbreaker[squad] = {"turn": _turn(state), "phase": _phase(state)}
	return {"ok": true, "wound_bonus": 1, "successful_wounds_are_critical": true}

static func shieldbreaker_active(state: Dictionary, squad: int) -> bool:
	var record: Variant = _db(state).shieldbreaker.get(squad, {})
	return record is Dictionary and int(record.get("turn", -1)) == _turn(state) \
		and str(record.get("phase", "")) == _phase(state)

static func shieldbreaker_wound_bonus(state: Dictionary, squad: int) -> int:
	return 1 if shieldbreaker_active(state, squad) else 0

static func shieldbreaker_successful_wounds_are_critical(state: Dictionary, squad: int) -> bool:
	return shieldbreaker_active(state, squad)

static func shadow_assignment_cannot_be_warlord(unit: Dictionary) -> bool:
	return _slug(unit) in ASSASSIN_SLUGS

static func shadow_assignment_replacement(state: Dictionary, owner: int, current_slug: String,
		replacement_slug: String, current_points: int, replacement_points: int) -> Dictionary:
	if not enabled(state):
		return {"error": "Imperial Agents rules are not enabled."}
	if current_slug not in ASSASSIN_SLUGS or replacement_slug not in ASSASSIN_SLUGS:
		return {"error": "Shadow Assignment replaces one OFFICIO ASSASSINORUM model with another."}
	if replacement_points > current_points:
		return {"error": "The replacement cannot cost more than the model it replaces."}
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("owner", -1)) == owner and _slug(unit) == replacement_slug:
			return {"error": "Your army already includes a %s." % replacement_slug}
	_db(state).used_once["shadow-assignment:%d:%s" % [owner, replacement_slug]] = 1
	return {"ok": true, "replacement": replacement_slug}

static func acrobatic_escape_fallback_distance(state: Dictionary, squad: int, roller: Callable) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "callidus-assassin"):
		return {"error": "Acrobatic Escape requires a Callidus Assassin."}
	if _phase(state) != "fight":
		return {"error": "Acrobatic Escape's fall-back move is made at the end of the Fight phase."}
	if not _squad_engaged(state, squad):
		return {"error": "Acrobatic Escape requires this unit to be engaged."}
	return {"ok": true, "distance": clampi(int(roller.call()) if roller.is_valid() else 1, 1, 6)}

static func acrobatic_escape_to_reserves(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "callidus-assassin"):
		return {"error": "Acrobatic Escape requires a Callidus Assassin."}
	if not _farther_than(state, squad, 3.0):
		return {"error": "Acrobatic Escape requires this unit to be more than 3\" from all enemy units."}
	_db(state).acrobatic_escape[squad] = {"turn": _turn(state), "must_ingress": true}
	return {"ok": true, "strategic_reserves": true, "must_ingress": true, "allows_first_turn_ingress": true}

static func acrobatic_escape_pending(state: Dictionary, squad: int) -> bool:
	var record: Variant = _db(state).acrobatic_escape.get(squad, {})
	return record is Dictionary and bool(record.get("must_ingress", false))

static func reign_of_confusion_available(state: Dictionary, model_id: int, enemy_squad: int) -> bool:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return false
	var model: Dictionary = state.units[model_id]
	if _slug(model) != "callidus-assassin" or int(model.get("wounds", 0)) <= 0:
		return false
	if int(_db(state).reign_of_confusion.get(model_id, -1)) == _turn(state):
		return false
	return Geometry.distance_to_target(state, model, enemy_squad) <= 12.001

static func reign_of_confusion(state: Dictionary, model_id: int, enemy_squad: int) -> Dictionary:
	if not reign_of_confusion_available(state, model_id, enemy_squad):
		return {"error": "Reign of Confusion is not available for that target."}
	_db(state).reign_of_confusion[model_id] = _turn(state)
	return {"ok": true, "cp_increase": 1}

static func activate_overkill(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "eversor-assassin"):
		return {"error": "Overkill requires an Eversor Assassin."}
	if _phase(state) != "movement":
		return {"error": "Overkill is used in your Movement phase before a Normal move."}
	var key := "overkill:%d" % squad
	if _used(state, key):
		return {"error": "Overkill has already been used."}
	_mark_used(state, key)
	_db(state).overkill[squad] = {"turn": _turn(state)}
	return {"ok": true, "move_bonus": 6, "melee_attacks": 3}

static func overkill_active(state: Dictionary, squad: int) -> bool:
	var record: Variant = _db(state).overkill.get(squad, {})
	return record is Dictionary and int(record.get("turn", -1)) == _turn(state)

static func etheric_emergence(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "culexus-assassin"):
		return {"error": "Etheric Emergence requires a Culexus Assassin."}
	if _phase(state) != "movement":
		return {"error": "Etheric Emergence is used when this model is set up with Deep Strike."}
	_db(state).etheric_emergence[squad] = {"turn": _turn(state)}
	return {"ok": true, "minimum_distance_inches": 6, "cannot_charge_until_end_of_turn": true}

static func etheric_emergence_active(state: Dictionary, squad: int) -> bool:
	var record: Variant = _db(state).etheric_emergence.get(squad, {})
	return record is Dictionary and int(record.get("turn", -1)) == _turn(state)

static func soulless_horror(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "culexus-assassin"):
		return {"error": "Soulless Horror requires a Culexus Assassin."}
	if _phase(state) != "command":
		return {"error": "Soulless Horror is used at the start of any Command phase."}
	var key := "soulless-horror:%d" % squad
	if _used(state, key):
		return {"error": "Soulless Horror has already been used."}
	_mark_used(state, key)
	var targets: Array[Dictionary] = []
	var owner := _owner(state, squad)
	for squad_key: Variant in state.get("squads", {}):
		var enemy := int(squad_key)
		if int(state.squads[enemy].get("owner", -1)) == owner or _units(state, enemy, true).is_empty():
			continue
		if not _within_range(state, squad, enemy, 9.0):
			continue
		targets.append({
			"squad": enemy,
			"modifier": -2 if _squad_has_keyword(state, enemy, "PSYKER") else -1,
		})
	return {"ok": true, "targets": targets, "battle_shock_test": true}

static func abomination_feel_no_pain(_state: Dictionary, unit: Dictionary) -> int:
	return 2 if _slug(unit) == "culexus-assassin" or _has_wargear(unit, "abomination") else 0

static func psychic_assassin_attacks(state: Dictionary, model_id: int, target_squad: int, melee: bool) -> int:
	if not enabled(state) or melee or not state.get("units", {}).has(model_id):
		return 0
	if _slug(state.units[model_id]) != "culexus-assassin":
		return 0
	return 6 if _squad_has_keyword(state, target_squad, "PSYKER") else 0

# ---------------------------------------------------------------------------
# Inquisition characters
# ---------------------------------------------------------------------------

static func _is_inquisitor_unit(unit: Dictionary) -> bool:
	return _slug(unit) in INQUISITOR_SLUGS or _has_keyword(unit, "INQUISITOR")

static func authority_of_the_inquisition(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	for unit: Dictionary in _units(state, squad, true):
		if _is_inquisitor_unit(unit) and _leading(state, squad, _slug(unit)):
			return true
	return false

static func authority_transport_embark_allowed(state: Dictionary, squad: int) -> bool:
	return authority_of_the_inquisition(state, squad)

static func no_mercy_hit_bonus(state: Dictionary, squad: int, target_squad: int) -> int:
	if not enabled(state) or not _leading(state, squad, "inquisitor-greyfax"):
		return 0
	return 1 if _below_half_strength(state, target_squad) else 0

static func psyoculum_applies(state: Dictionary, squad: int, melee: bool) -> bool:
	return enabled(state) and not melee and _leading(state, squad, "inquisitor-greyfax")

static func malefic_wardings_invulnerable(state: Dictionary, unit: Dictionary, damage_kind: String,
		attacker_is_daemon: bool) -> int:
	if not enabled(state) or _slug(unit) != "inquisitor-coteaz":
		return 0
	if not _leading(state, int(unit.get("squad", -1)), "inquisitor-coteaz"):
		return 0
	if damage_kind == "psychic" or attacker_is_daemon:
		return 4
	return 6

static func spy_network_cp(_state: Dictionary, _owner: int, roller: Callable) -> int:
	var roll := int(roller.call()) if roller.is_valid() else 1
	return 1 if roll >= 2 else 0

static func mark_glovodan(state: Dictionary, model_id: int, target_squad: int, visible: bool = true) -> Dictionary:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return {"error": "Glovodan Psyber-eagle requires an Inquisitor Coteaz model."}
	var model: Dictionary = state.units[model_id]
	if _slug(model) != "inquisitor-coteaz" or int(model.get("wounds", 0)) <= 0:
		return {"error": "Glovodan Psyber-eagle requires an Inquisitor Coteaz model."}
	if _phase(state) != "command":
		return {"error": "Glovodan Psyber-eagle is used in your Command phase."}
	if not visible or Geometry.distance_to_target(state, model, target_squad) > 18.001:
		return {"error": "Select an enemy unit within 18\" of the bearer."}
	if _used(state, "glovodan:%d:%d" % [model_id, _turn(state)]):
		return {"error": "Glovodan Psyber-eagle has already been used this turn."}
	_mark_used(state, "glovodan:%d:%d" % [model_id, _turn(state)])
	_db(state).glovodan[target_squad] = {"turn": _turn(state), "owner": _owner(state, int(model.get("squad", -1)))}
	return {"ok": true, "target": target_squad}

static func glovodan_blocks_cover(state: Dictionary, target_squad: int) -> bool:
	var record: Variant = _db(state).glovodan.get(target_squad, {})
	return enabled(state) and record is Dictionary

static func power_of_the_rosette_cp(_state: Dictionary, _model_id: int, roller: Callable) -> int:
	var roll := int(roller.call()) if roller.is_valid() else 1
	return 1 if roll >= 3 else 0

static func blessed_wardings_invulnerable(state: Dictionary, unit: Dictionary) -> int:
	if not enabled(state) or not _is_inquisitor_unit(unit):
		return 0
	if has_psychic_gifts(unit):
		return 0
	return 6 if _leading(state, int(unit.get("squad", -1)), _slug(unit)) else 0

static func has_psychic_gifts(unit: Dictionary) -> bool:
	if _slug(unit) == "inquisitor":
		return bool(unit.get("ia_inquisitor_psychic", false))
	return _has_wargear(unit, "psychic-gifts")

static func is_psyker(state: Dictionary, model_id: int) -> bool:
	if not state.get("units", {}).has(model_id):
		return false
	var unit: Dictionary = state.units[model_id]
	return _has_keyword(unit, "PSYKER") or has_psychic_gifts(unit)

static func xenos_hunter_hit_bonus(state: Dictionary, squad: int, target_squad: int) -> int:
	if not enabled(state) or not _leading(state, squad, "inquisitor-draxus"):
		return 0
	if _squad_has_keyword(state, target_squad, "IMPERIUM") or _squad_has_keyword(state, target_squad, "CHAOS"):
		return 0
	return 1

static func use_psychic_veil(state: Dictionary, squad: int, roller: Callable, d3_amount: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "inquisitor-draxus"):
		return {"error": "Psychic Veil requires Inquisitor Draxus."}
	if _phase(state) != "command":
		return {"error": "Psychic Veil is used in your Command phase."}
	var roll := int(roller.call()) if roller.is_valid() else 1
	if roll <= 1:
		var applied := _apply_mortal_wounds(state, squad, clampi(d3_amount, 1, 3))
		return {"ok": true, "mortal_wounds": applied, "restricted": false}
	_db(state).psychic_veil[squad] = {"turn": _turn(state), "owner": _owner(state, squad), "range_inches": 18}
	return {"ok": true, "mortal_wounds": 0, "restricted": true, "range_inches": 18}

static func psychic_veil_active(state: Dictionary, squad: int) -> bool:
	var record: Variant = _db(state).psychic_veil.get(squad, {})
	return record is Dictionary and int(record.get("turn", -1)) == _turn(state)

static func psychic_veil_range_inches(state: Dictionary, squad: int) -> float:
	return 18.0 if psychic_veil_active(state, squad) else 0.0

static func psychic_veil_target_allowed(state: Dictionary, squad: int, distance: float) -> bool:
	return not psychic_veil_active(state, squad) or distance <= 18.0 + 0.001

# ---------------------------------------------------------------------------
# Voidsmen, Breachers, Arbites and Rogue Traders
# ---------------------------------------------------------------------------

static func masters_of_close_confines_applies(state: Dictionary, squad: int, model_id: int, target_squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "voidsmen-at-arms") \
		and _is_closest_target(state, model_id, target_squad)

static func navy_bodyguard_allowance(state: Dictionary, owner: int) -> int:
	if not enabled(state):
		return 0
	var count := 0
	for squad_key: Variant in state.get("squads", {}):
		var squad := int(squad_key)
		if _owner(state, squad) != owner:
			continue
		for unit: Dictionary in _units(state, squad, true):
			if _has_keyword(unit, "VOIDFARERS") and _has_keyword(unit, "CHARACTER"):
				count += 1
				break
	return count

static func voidsmen_retinue_exempt(state: Dictionary, owner: int) -> bool:
	return navy_bodyguard_allowance(state, owner) > 0 and _army_has_slug(state, owner, "voidsmen-at-arms")

static func _army_has_slug(state: Dictionary, owner: int, slug: String) -> bool:
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("owner", -1)) == owner and int(unit.get("wounds", 0)) > 0 and _slug(unit) == slug:
			return true
	return false

static func gheistskull_available(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "imperial-navy-breachers") \
		and not _used(state, "gheistskull:%d" % squad)

static func gheistskull_range_inches(state: Dictionary, squad: int) -> float:
	return 18.0 if gheistskull_available(state, squad) else 8.0

static func consume_gheistskull(state: Dictionary, squad: int) -> void:
	if gheistskull_available(state, squad):
		_mark_used(state, "gheistskull:%d" % squad)

static func activate_cat_unit(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "imperial-navy-breachers"):
		return {"error": "CAT Unit requires Imperial Navy Breachers."}
	if _phase(state) != "shooting":
		return {"error": "CAT Unit is used when this unit is selected to shoot."}
	var key := "cat-unit:%d" % squad
	if _used(state, key):
		return {"error": "CAT Unit has already been used."}
	_mark_used(state, key)
	_db(state).cat_unit[squad] = {"turn": _turn(state), "phase": _phase(state)}
	return {"ok": true, "ignores_cover": true}

static func cat_unit_active(state: Dictionary, squad: int) -> bool:
	var record: Variant = _db(state).cat_unit.get(squad, {})
	return record is Dictionary and int(record.get("turn", -1)) == _turn(state) \
		and str(record.get("phase", "")) == _phase(state)

static func endurant_shield_save(unit: Dictionary) -> int:
	return 4 if _has_wargear(unit, "endurant-shield") else 0

static func nuncio_aquila_available(state: Dictionary, squad: int, objective_id: Variant) -> bool:
	if not enabled(state) or not _squad_has_wargear(state, squad, "nuncio-aquila"):
		return false
	if _used(state, "nuncio-aquila:%d" % squad):
		return false
	var index := _objective_index(state, objective_id)
	if index < 0:
		return false
	var objectives: Array = state.mission.objectives
	var objective: Dictionary = objectives[index]
	if not _nuncio_bearer_within(state, squad, objective):
		return false
	return int(_db(state).nuncio_aquila.get("objective:%d:%d" % [index, _turn(state)], -1)) < 0

static func _nuncio_bearer_within(state: Dictionary, squad: int, objective: Dictionary) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		if _has_wargear(unit, "nuncio-aquila") and Objectives.distance(unit, objective) <= 6.001:
			return true
	return false

static func use_nuncio_aquila(state: Dictionary, squad: int, objective_id: Variant) -> Dictionary:
	if not nuncio_aquila_available(state, squad, objective_id):
		return {"error": "Nuncio Aquila is not available for that objective."}
	if _phase(state) != "command":
		return {"error": "Nuncio Aquila is used at the start of any Command phase."}
	var index := _objective_index(state, objective_id)
	var objective: Dictionary = state.mission.objectives[index]
	_mark_used(state, "nuncio-aquila:%d" % squad)
	_db(state).nuncio_aquila["objective:%d:%d" % [index, _turn(state)]] = squad
	var targets: Array[Dictionary] = []
	var owner := _owner(state, squad)
	for squad_key: Variant in state.get("squads", {}):
		var enemy := int(squad_key)
		if int(state.squads[enemy].get("owner", -1)) == owner or _units(state, enemy, true).is_empty():
			continue
		if _squad_has_keyword(state, enemy, "MONSTER") or _squad_has_keyword(state, enemy, "VEHICLE"):
			continue
		if _objective_within(state, enemy, objective, 0.001):
			targets.append({"squad": enemy, "battle_shock_test": true})
	return {"ok": true, "objective": index, "targets": targets}

static func use_arbites_medi_kit(state: Dictionary, squad: int, d3_amount: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "exaction-squad"):
		return {"error": "Arbites Medi-kit requires an Exaction Squad."}
	if _phase(state) != "command":
		return {"error": "Arbites Medi-kit is used at the start of your Command phase."}
	if not _squad_has_wargear(state, squad, "medi-kit"):
		return {"error": "This Exaction Squad is not equipped with an Arbites Medi-kit."}
	if not _below_starting_strength(state, squad):
		return {"error": "Arbites Medi-kit requires the unit to be below Starting Strength."}
	var returned := _return_destroyed_models(state, squad, clampi(d3_amount, 1, 3), true)
	return {"ok": true, "returned": returned}

static func select_imperial_law_target(state: Dictionary, squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "exaction-squad"):
		return {"error": "Imperial Law requires an Exaction Squad."}
	if int(state.get("battle_round", 1)) != 1:
		return {"error": "Imperial Law is selected at the start of the battle."}
	if _units(state, target_squad, true).is_empty():
		return {"error": "Select a living enemy unit for Imperial Law."}
	_db(state).imperial_law[squad] = target_squad
	return {"ok": true, "target": target_squad}

static func imperial_law_target(state: Dictionary, squad: int) -> int:
	return int(_db(state).imperial_law.get(squad, -1))

static func soulguilt_scanner_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_wargear(state, squad, "soulguilt-scanner")

static func dedication_to_duty(state: Dictionary, squad: int, model_id: int, roller: Callable,
		fought_this_phase: bool = false) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "subductor-squad"):
		return {"error": "Dedication to Duty requires a Subductor Squad."}
	if _phase(state) != "fight":
		return {"error": "Dedication to Duty is used when a model is destroyed by a melee attack."}
	if fought_this_phase:
		return {"ok": true, "survives": false}
	var key := "dedication:%d:%d" % [model_id, _turn(state)]
	if _used(state, key):
		return {"ok": true, "survives": false}
	_mark_used(state, key)
	var roll := int(roller.call()) if roller.is_valid() else 1
	if roll < 4:
		return {"ok": true, "survives": false}
	if state.get("units", {}).has(model_id):
		state.units[model_id]["wounds"] = 1
	return {"ok": true, "survives": true, "can_fight": true, "remove_after_fighting": true}

static func select_backroom_deals(state: Dictionary, owner: int, squad: int) -> Dictionary:
	if not enabled(state):
		return {"error": "Imperial Agents rules are not enabled."}
	if _owner(state, squad) != owner or not _squad_has_slug(state, squad, "rogue-trader-entourage"):
		return {"error": "Backroom Deals requires a Rogue Trader Entourage unit."}
	_db(state).backroom_deals[owner] = squad
	return {"ok": true, "squad": squad}

static func backroom_deals_infiltrators(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "rogue-trader-entourage"):
		return false
	return int(_db(state).backroom_deals.get(_owner(state, squad), -1)) == squad \
		and _leading(state, squad, "rogue-trader-entourage")

static func warrant_of_trade(state: Dictionary, owner: int, squads: Array, strategic_reserves: bool = true) -> Dictionary:
	if not enabled(state):
		return {"error": "Imperial Agents rules are not enabled."}
	if not _army_has_slug(state, owner, "rogue-trader-entourage"):
		return {"error": "Warrant of Trade requires a Rogue Trader Entourage."}
	if squads.size() > 3:
		return {"error": "Warrant of Trade redeploys up to D3 units."}
	for squad: Variant in squads:
		var target := int(squad)
		if _owner(state, target) != owner or _units(state, target, true).is_empty():
			return {"error": "Warrant of Trade only redeploys friendly units."}
		if not _squad_has_keyword(state, target, "IMPERIUM") or not _squad_has_keyword(state, target, "BATTLELINE"):
			return {"error": "Warrant of Trade only redeploys IMPERIUM BATTLELINE units."}
	var chosen: Array[int] = []
	for squad: Variant in squads:
		chosen.append(int(squad))
	_db(state).warrant_of_trade[owner] = {"squads": chosen.duplicate(), "strategic_reserves": strategic_reserves}
	return {"ok": true, "count": chosen.size(), "squads": chosen, "strategic_reserves": strategic_reserves}

static func use_healing_serum(state: Dictionary, squad: int, d3_amount: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "rogue-trader-entourage"):
		return {"error": "Healing Serum requires a Rogue Trader Entourage."}
	if _phase(state) != "command":
		return {"error": "Healing Serum is used at the start of your Command phase."}
	if not _below_starting_strength(state, squad):
		return {"error": "Healing Serum requires the unit to be below Starting Strength."}
	var returned := _return_destroyed_models(state, squad, clampi(d3_amount, 1, 3), true)
	return {"ok": true, "returned": returned}

# ---------------------------------------------------------------------------
# Navigator, Inquisitorial Agents, Ministorum Priest and Grey Knights
# ---------------------------------------------------------------------------

static func gaze_into_the_empyrean_denial(state: Dictionary, model_id: int) -> float:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return 0.0
	var unit: Dictionary = state.units[model_id]
	if _slug(unit) != "navigator" or int(unit.get("wounds", 0)) <= 0:
		return 0.0
	return 12.0

static func use_third_eye(state: Dictionary, squad: int, target_squad: int, roll_total: int,
		leadership_target: int, visible: bool = true) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "navigator"):
		return {"error": "Third Eye requires a Navigator."}
	if _phase(state) != "shooting":
		return {"error": "Third Eye is used at the start of your Shooting phase."}
	if not visible or not _within_range(state, squad, target_squad, 12.0):
		return {"error": "Select a visible enemy unit within 12\" of this model."}
	var modifier := -2 if _squad_has_keyword(state, target_squad, "INFANTRY") else 0
	var failed := roll_total + modifier < leadership_target
	var applied := 0
	if failed:
		state.squads[target_squad]["battle_shocked"] = true
		applied = _apply_mortal_wounds(state, target_squad, 3)
	return {"ok": true, "modifier": modifier, "failed": failed, "mortal_wounds": applied}

static func loyal_henchmen_applies(state: Dictionary, target_squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, target_squad, "inquisitorial-agents") \
		and _squad_led_by_any(state, target_squad, INQUISITOR_SLUGS)

static func _tome_skull_count(state: Dictionary, squad: int) -> int:
	var count := 0
	for unit: Dictionary in _units(state, squad, true):
		if _slug(unit) != "inquisitorial-agents":
			continue
		if _loadout(unit, "ia_inquisitorial_agent_loadout") == "tome-skull":
			count += 1
		elif _has_wargear(unit, "tome-skull"):
			count += 1
	return count

static func tome_skull_available(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or _tome_skull_count(state, squad) <= 0:
		return false
	return int(_db(state).cherub.get("tome-skull:%d" % squad, 0)) < _tome_skull_count(state, squad)

static func use_tome_skull(state: Dictionary, squad: int, mode: String, target_squad: int) -> Dictionary:
	if not tome_skull_available(state, squad):
		return {"error": "This unit has no unused Tome-skull."}
	if mode == "friendly":
		if _owner(state, target_squad) != _owner(state, squad) or not _within_range(state, squad, target_squad, 6.0):
			return {"error": "Select a friendly AGENTS OF THE IMPERIUM unit within 6\"."}
		if not _squad_has_keyword(state, target_squad, "AGENTS OF THE IMPERIUM"):
			return {"error": "Select a friendly AGENTS OF THE IMPERIUM unit within 6\"."}
		state.squads[target_squad]["battle_shocked"] = false
	elif mode == "enemy":
		if _owner(state, target_squad) == _owner(state, squad) or not _within_range(state, squad, target_squad, 6.0):
			return {"error": "Select an enemy unit within 6\"."}
	else:
		return {"error": "Tome-skull mode must be 'friendly' or 'enemy'."}
	var used := int(_db(state).cherub.get("tome-skull:%d" % squad, 0)) + 1
	_db(state).cherub["tome-skull:%d" % squad] = used
	return {"ok": true, "mode": mode, "battle_shock_test": mode == "enemy"}

static func inquisitorial_henchmen_allowance(state: Dictionary, owner: int) -> int:
	if not enabled(state):
		return 0
	var count := 0
	for squad_key: Variant in state.get("squads", {}):
		var squad := int(squad_key)
		if _owner(state, squad) != owner:
			continue
		for unit: Dictionary in _units(state, squad, true):
			if _is_inquisitor_unit(unit):
				count += 1
				break
	return count

static func inquisitorial_agents_retinue_exempt(state: Dictionary, owner: int) -> bool:
	return inquisitorial_henchmen_allowance(state, owner) > 0 \
		and _army_has_slug(state, owner, "inquisitorial-agents")

static func _squad_has_ministorum_priest(state: Dictionary, squad: int) -> bool:
	return _squad_has_slug(state, squad, "ministorum-priest") or _squad_has_keyword(state, squad, "MINISTORUM PRIEST")

static func activate_zealot(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "ministorum-priest"):
		return {"error": "Zealot requires a Ministorum Priest."}
	if _phase(state) != "fight":
		return {"error": "Zealot is used in the Fight phase."}
	var key := "zealot:%d" % squad
	if _used(state, key):
		return {"error": "Zealot has already been used."}
	_mark_used(state, key)
	_db(state).zealot[squad] = {"turn": _turn(state), "phase": _phase(state)}
	return {"ok": true, "strength_bonus": 3, "attacks_bonus": 3}

static func zealot_active(state: Dictionary, squad: int) -> bool:
	var record: Variant = _db(state).zealot.get(squad, {})
	return record is Dictionary and int(record.get("turn", -1)) == _turn(state) \
		and str(record.get("phase", "")) == _phase(state)

static func hammerhand_applies(state: Dictionary, squad: int, melee: bool) -> bool:
	return enabled(state) and melee and _squad_has_slug(state, squad, "grey-knights-terminator-squad") \
		and _charged(state, squad)

static func use_narthecium(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "grey-knights-terminator-squad"):
		return {"error": "Narthecium requires a Grey Knights Terminator Squad."}
	if _phase(state) != "command":
		return {"error": "Narthecium is used in your Command phase."}
	if not _squad_has_wargear(state, squad, "narthecium"):
		return {"error": "This unit is not equipped with a Narthecium."}
	var key := "narthecium:%d" % squad
	if _used(state, key):
		return {"error": "Narthecium has already been used this Command phase."}
	_mark_used(state, key)
	var returned := _return_destroyed_models(state, squad, 1, true)
	return {"ok": true, "returned": returned}

static func rites_of_teleportation(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "grey-knights-terminator-squad"):
		return false
	for unit: Dictionary in _units(state, squad, true):
		if _is_inquisitor_unit(unit) and str(unit.get("attachment_role", "")) in ["leader", "support"]:
			return true
	return false

# ---------------------------------------------------------------------------
# Deathwatch, Watch Master, Corvus Blackstar and Inquisitor Kroyle
# ---------------------------------------------------------------------------

static func _has_astartes_shield(unit: Dictionary) -> bool:
	if _has_wargear(unit, "astartes-shield"):
		return true
	for field: String in ["ia_dw_kill_team_loadout", "ia_aquila_loadout"]:
		var value := _loadout(unit, field)
		if value in ["boltgun-shield", "power-weapon-shield"]:
			return true
	return false

static func astartes_shield_save(unit: Dictionary) -> int:
	return 4 if _has_astartes_shield(unit) else 0

static func unstoppable_champion_available(state: Dictionary, owner: int) -> bool:
	return enabled(state) and not _used(state, "unstoppable-champion:%d" % owner)

static func use_unstoppable_champion(state: Dictionary, owner: int, model_id: int, roller: Callable,
		position: Variant = null) -> Dictionary:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return {"error": "Unstoppable Champion requires a destroyed Watch Captain Artemis."}
	var unit: Dictionary = state.units[model_id]
	if _slug(unit) != "imperial-agents-watch-captain-artemis" or int(unit.get("owner", -1)) != owner:
		return {"error": "Unstoppable Champion requires a destroyed Watch Captain Artemis."}
	if int(unit.get("wounds", 0)) > 0:
		return {"error": "Unstoppable Champion is used at the end of the phase in which this model is destroyed."}
	if not unstoppable_champion_available(state, owner):
		return {"error": "Unstoppable Champion has already been used this battle."}
	_mark_used(state, "unstoppable-champion:%d" % owner)
	var roll := int(roller.call()) if roller.is_valid() else 1
	if roll < 2:
		return {"ok": true, "returned": false}
	unit["wounds"] = 3
	unit["max_wounds"] = maxi(3, int(unit.get("max_wounds", 3)))
	unit["on_battlefield"] = true
	if position is Vector2:
		unit["position"] = position
	return {"ok": true, "returned": true, "wounds": 3, "placement_required": position == null}

static func _on_my_signal_attacker(state: Dictionary, squad: int) -> bool:
	if _squad_has_keyword(state, squad, "AGENTS OF THE IMPERIUM"):
		return true
	return _squad_has_keyword(state, squad, "IMPERIUM") and _squad_has_keyword(state, squad, "INFANTRY") \
		and _squad_has_keyword(state, squad, "BATTLELINE")

static func mark_on_my_signal_fire(state: Dictionary, squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "inquisitor-kroyle"):
		return {"error": "On My Signal, Fire! requires Inquisitor Kroyle."}
	if _phase(state) != "shooting":
		return {"error": "On My Signal, Fire! is used after this unit has shot."}
	if _units(state, target_squad, true).is_empty():
		return {"error": "Select an enemy unit hit by those attacks."}
	_db(state).on_my_signal_fire[target_squad] = {"turn": _turn(state), "phase": _phase(state)}
	return {"ok": true, "target": target_squad}

static func on_my_signal_fire_active(state: Dictionary, target_squad: int) -> bool:
	var record: Variant = _db(state).on_my_signal_fire.get(target_squad, {})
	return record is Dictionary and int(record.get("turn", -1)) == _turn(state) \
		and str(record.get("phase", "")) == _phase(state)

static func apply_tox_cycler(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "inquisitor-kroyle"):
		return {"error": "Tox-cycler requires Inquisitor Kroyle."}
	if _phase(state) != "shooting":
		return {"error": "Tox-cycler is used after this unit has shot."}
	_db(state).tox_cycler[squad] = true
	return {"ok": true, "strength_bonus": 2, "damage_bonus": 2, "damage_max": 6}

static func tox_cycler_active(state: Dictionary, squad: int) -> bool:
	return bool(_db(state).tox_cycler.get(squad, false))

static func tox_cycler_bonus_applies(state: Dictionary, model_id: int, weapon_name: String) -> bool:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return false
	if _slug(state.units[model_id]) != "inquisitor-kroyle":
		return false
	return tox_cycler_active(state, int(state.units[model_id].get("squad", -1))) \
		and "tox-cycler" in weapon_name.to_lower()

static func set_strategic_acumen(state: Dictionary, squad: int, doctrine: String) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "imperial-agents-watch-master"):
		return {"error": "Strategic Acumen requires a Watch Master."}
	if doctrine not in DOCTRINES:
		return {"error": "Unknown combat doctrine: %s" % doctrine}
	if _phase(state) != "command":
		return {"error": "Strategic Acumen is used in your Command phase."}
	_db(state).strategic_acumen[squad] = {"doctrine": doctrine, "turn": _turn(state), "owner": _owner(state, squad)}
	return {"ok": true, "doctrine": doctrine}

static func strategic_acumen_doctrine(state: Dictionary, squad: int) -> String:
	var record: Variant = _db(state).strategic_acumen.get(squad, {})
	return str(record.get("doctrine", "")) if record is Dictionary else ""

static func set_purgatus_quarry(state: Dictionary, squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "imperial-agents-watch-master"):
		return {"error": "Purgatus Quarry requires a Watch Master."}
	_db(state).purgatus_quarry[squad] = target_squad
	return {"ok": true, "target": target_squad}

static func purgatus_quarry_target(state: Dictionary, squad: int) -> int:
	return int(_db(state).purgatus_quarry.get(squad, -1))

static func blackstar_cluster_launcher(state: Dictionary, squad: int, _target_squad: int, roller: Callable) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "imperial-agents-corvus-blackstar"):
		return 0
	var mortals := 0
	for _i in range(6):
		if int(roller.call()) >= 4:
			mortals += 1
	return mortals

static func auspex_array_applies(state: Dictionary, squad: int, melee: bool) -> bool:
	return enabled(state) and not melee and _squad_has_slug(state, squad, "imperial-agents-corvus-blackstar")

# ---------------------------------------------------------------------------
# Sisters of Battle, transports, Sanctifiers and Aquila Kill Team
# ---------------------------------------------------------------------------

static func mark_defenders_of_the_faith(state: Dictionary, squad: int, objective_id: Variant) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "sisters-of-battle-squad"):
		return {"error": "Defenders of the Faith requires a Sisters of Battle Squad."}
	if _phase(state) != "command":
		return {"error": "Defenders of the Faith is used at the end of your Command phase."}
	var index := _objective_index(state, objective_id)
	if index < 0:
		return {"error": "Unknown objective marker."}
	var objective: Dictionary = state.mission.objectives[index]
	var owner := _owner(state, squad)
	if int(objective.get("controller", -1)) != owner or not _objective_within(state, squad, objective, 0.001):
		return {"error": "This unit must be within range of an objective you control."}
	Objectives.secure(state, index, owner)
	_db(state).defenders_of_the_faith[index] = owner
	return {"ok": true, "objective": index, "owner": owner}

static func defenders_of_the_faith_owner(state: Dictionary, objective_id: Variant) -> int:
	var index := _objective_index(state, objective_id)
	return int(_db(state).defenders_of_the_faith.get(index, -1)) if index >= 0 else -1

static func _cherub_squad(state: Dictionary, squad: int) -> bool:
	return _squad_has_slug(state, squad, "sisters-of-battle-squad") or _squad_has_slug(state, squad, "sanctifiers")

static func cherub_available(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not _cherub_squad(state, squad):
		return false
	if _used(state, "cherub:%d" % squad):
		return false
	if _squad_has_slug(state, squad, "sanctifiers"):
		return _squad_has_wargear(state, squad, "cherub")
	return _squad_has_wargear(state, squad, "incensor-cherub")

static func use_incensor_cherub(state: Dictionary, squad: int) -> Dictionary:
	return _use_cherub(state, squad, "Incensor Cherub")

static func use_cherub(state: Dictionary, squad: int) -> Dictionary:
	return _use_cherub(state, squad, "Cherub")

static func _use_cherub(state: Dictionary, squad: int, label: String) -> Dictionary:
	if not cherub_available(state, squad):
		return {"error": "%s is not available for this unit." % label}
	_mark_used(state, "cherub:%d" % squad)
	return {"ok": true, "cp_cost": 0, "ignores_once_per_phase": true}

static func _consume_cherub(state: Dictionary, squad: int) -> void:
	if cherub_available(state, squad):
		_mark_used(state, "cherub:%d" % squad)

static func mark_purge_and_cleanse(state: Dictionary, squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "sisters-of-battle-immolator"):
		return {"error": "Purge and Cleanse requires a Sisters of Battle Immolator."}
	if _phase(state) != "shooting":
		return {"error": "Purge and Cleanse is used after this model has shot."}
	_db(state).purge_and_cleanse[target_squad] = {"turn": _turn(state), "phase": _phase(state)}
	return {"ok": true, "target": target_squad, "cannot_have_cover": true}

static func purge_and_cleanse_active(state: Dictionary, target_squad: int) -> bool:
	var record: Variant = _db(state).purge_and_cleanse.get(target_squad, {})
	return record is Dictionary and int(record.get("turn", -1)) == _turn(state) \
		and str(record.get("phase", "")) == _phase(state)

static func rapid_deployment_disembark_after_advance(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "inquisitorial-chimera")

static func rapid_deployment_shock_disembark(state: Dictionary, squad: int) -> bool:
	return rapid_deployment_disembark_after_advance(state, squad)

static func apply_self_repair(state: Dictionary, squad: int) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "imperial-rhino"):
		return 0
	var healed := 0
	for unit: Dictionary in _units(state, squad, true):
		if healed > 0:
			break
		var maximum := int(unit.get("max_wounds", unit.get("wounds", 0)))
		var missing := maximum - int(unit.get("wounds", 0))
		if missing > 0:
			unit["wounds"] = int(unit.get("wounds", 0)) + 1
			healed = 1
	return healed

static func sanctifiers_attached_unit_allowed(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "sanctifiers")

static func sanctifiers_attached_scouts(state: Dictionary, model_id: int) -> int:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return 0
	var unit: Dictionary = state.units[model_id]
	var squad := int(unit.get("squad", -1))
	if not _squad_has_slug(state, squad, "sanctifiers"):
		return 0
	if not (_is_inquisitor_unit(unit) or _slug(unit) == "ministorum-priest"):
		return 0
	if str(unit.get("attachment_role", "")) not in ["leader", "support"]:
		return 0
	return 6

static func use_salvationist_medikit(state: Dictionary, squad: int, d3_amount: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "sanctifiers"):
		return {"error": "Salvationist Medikit requires a Sanctifiers unit."}
	if _phase(state) != "command":
		return {"error": "Salvationist Medikit is used in your Command phase."}
	if not _squad_has_wargear(state, squad, "salvationist-medikit"):
		return {"error": "This unit is not equipped with a Salvationist Medikit."}
	var returned := _return_destroyed_models(state, squad, clampi(d3_amount, 1, 3), true)
	return {"ok": true, "returned": returned}

static func kill_team_toughness(state: Dictionary, squad: int) -> int:
	var counts := {}
	for unit: Dictionary in _units(state, squad, true):
		var toughness := int(unit.get("defense", {}).get("toughness", unit.get("toughness", 0)))
		if toughness <= 0:
			continue
		counts[toughness] = int(counts.get(toughness, 0)) + 1
	var best := 0
	var best_count := 0
	for toughness: Variant in counts:
		var value := int(toughness)
		var count := int(counts[toughness])
		if count > best_count or (count == best_count and value > best):
			best = value
			best_count = count
	return best

static func kill_team_transport_slots(unit: Dictionary) -> int:
	# Gravis Veterans take the space of 2 models in a Transport.
	if _has_keyword(unit, "GRAVIS") or _has_keyword(unit, "GRAVIS VETERAN"):
		return 2
	return 1

static func aquila_attached_unit_allowed(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "aquila-kill-team")

# ---------------------------------------------------------------------------
# One-shot wargear and capability admission support
# ---------------------------------------------------------------------------

static func one_shot_available(state: Dictionary, squad: int, weapon_id: String) -> bool:
	if not enabled(state):
		return false
	return not _used(state, "one-shot:%d:%s" % [squad, weapon_id])

static func consume_one_shot(state: Dictionary, squad: int, weapon_id: String) -> void:
	if one_shot_available(state, squad, weapon_id):
		_mark_used(state, "one-shot:%d:%s" % [squad, weapon_id])

static func squad_implements(state: Dictionary, squad: int, capability: String) -> bool:
	match capability:
		"narthecium":
			return _squad_has_slug(state, squad, "grey-knights-terminator-squad")
		"tactical-instinct", "unstoppable-champion":
			return _squad_has_slug(state, squad, "imperial-agents-watch-captain-artemis")
		"watch-master", "strategic-acumen", "purgatus-quarry":
			return _squad_has_slug(state, squad, "imperial-agents-watch-master")
		"death-to-the-alien":
			return _squad_has_any_slug(state, squad, DEATH_TO_THE_ALIEN_SQUADS)
		"rapid-deployment":
			return _squad_has_slug(state, squad, "inquisitorial-chimera")
		"self-repair":
			return _squad_has_slug(state, squad, "imperial-rhino")
		"attached-unit":
			return _squad_has_slug(state, squad, "sanctifiers") or _squad_has_slug(state, squad, "aquila-kill-team")
	return false

# ---------------------------------------------------------------------------
# Lifecycle
# ---------------------------------------------------------------------------

static func start_battle_round(state: Dictionary) -> void:
	if not enabled(state):
		return
	_db(state).reign_of_confusion = {}
	_db(state).cat_unit = {}
	_db(state).purge_and_cleanse = {}
	_db(state).on_my_signal_fire = {}

static func start_command(state: Dictionary) -> void:
	if not enabled(state):
		return
	var active := int(state.get("active", -1))
	# Glovodan, Psychic Veil and Strategic Acumen last until the owner's next Command phase.
	for target: Variant in _db(state).glovodan.keys():
		if int(_db(state).glovodan[target].get("owner", -1)) == active:
			_db(state).glovodan.erase(target)
	for squad: Variant in _db(state).psychic_veil.keys():
		if int(_db(state).psychic_veil[squad].get("owner", -1)) == active:
			_db(state).psychic_veil.erase(squad)
	# Self Repair (Imperial Rhino): start of the owner's Command phase.
	for squad_key: Variant in state.get("squads", {}):
		var squad := int(squad_key)
		if _owner(state, squad) == active and _squad_has_slug(state, squad, "imperial-rhino"):
			apply_self_repair(state, squad)

static func end_turn(state: Dictionary) -> void:
	if not enabled(state):
		return
	_db(state).deadshot = {}
	_db(state).shieldbreaker = {}
	_db(state).overkill = {}
	_db(state).etheric_emergence = {}
	_db(state).zealot = {}
	_db(state).cat_unit = {}
	_db(state).purge_and_cleanse = {}
	_db(state).on_my_signal_fire = {}
