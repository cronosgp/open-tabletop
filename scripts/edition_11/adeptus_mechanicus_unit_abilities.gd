extends RefCounted
## Adeptus Mechanicus datasheet unit abilities (Wahapedia 11e snapshot 20261031T053336Z).
##
## Bounded Track A layer. Every standard Adeptus Mechanicus datasheet ability is
## either wired to a faction_registry hook consumed by the combat or phase flows,
## or exposed as an explicit stateful helper for the flow that owns its timing.
## Doctrina Imperatives remain in adeptus_mechanicus_rules.gd state; this module
## never preloads that rules script, so small lookups are duplicated locally.
## No helper claims army legality or full mission certification.
const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const Objectives = preload("res://scripts/edition_11/objectives.gd")

const ID := "adeptus-mechanicus-11e-datasheet-abilities-v1"
const DEFINITION_PREFIX := "40kdc:11e:adeptus-mechanicus:"
const STATE_KEY := "adeptus_mechanicus"

const CANTICLES: Array[String] = [
	"invocation-of-machine-vengeance",
	"mantra-of-discipline",
	"shroudpsalm",
]

const ICON_OF_WAR: Array[String] = [
	"fanatical-devotion",
	"adaptive-tactics",
	"the-fires-of-mars",
]

const KASTELAN_PROTOCOLS: Array[String] = ["protector", "conqueror", "aegis"]

const AIRCRAFT_SLUGS: Array[String] = [
	"archaeopter-fusilave",
	"archaeopter-stratoraptor",
	"archaeopter-transvector",
]

const BROAD_SPECTRUM_TETHER_SLUGS: Array[String] = [
	"ironstrider-ballistarii",
	"skorpius-dunerider",
	"skorpius-disintegrator",
	"sydonian-dragoons-with-radium-jezzails",
	"sydonian-dragoons-with-taser-lances",
]

const ATTACHED_UNIT_SLUGS: Array[String] = [
	"hastarii-exterminators",
	"hastarii-fusiliers",
	"servitor-battleclade",
]

# ---------------------------------------------------------------------------
# Shared lookups
# ---------------------------------------------------------------------------

static func enabled(state: Dictionary) -> bool:
	return bool(state.get(STATE_KEY, {}).get("enabled", false))

static func ensure_state(state: Dictionary) -> void:
	if not state.has(STATE_KEY):
		state[STATE_KEY] = {
			"enabled": true,
			"detachments": {1: "rad-zone-corps", 2: "rad-zone-corps"},
		}
	var bucket: Dictionary = state[STATE_KEY]
	for key: String in [
		"canticles", "icon_of_war", "shocked", "machine_vengeance", "focused_hunters",
		"fire_support_marks", "divine_work", "omnissiah_blessing", "kastelan_protocols",
		"vengeance", "used_once",
	]:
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

static func _unit_is_admech(unit: Dictionary) -> bool:
	return str(unit.get("definition_id", "")).begins_with(DEFINITION_PREFIX) \
		or _has_keyword(unit, "ADEPTUS MECHANICUS")

static func _squad_is_admech(state: Dictionary, squad: int) -> bool:
	for unit: Dictionary in _units(state, squad, false):
		if _unit_is_admech(unit):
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

static func _character_leading(state: Dictionary, squad: int) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		if str(unit.get("attachment_role", "")) in ["leader", "support"]:
			if _has_keyword(unit, "CHARACTER"):
				return true
	return false

static func _within_range(state: Dictionary, squad: int, target_squad: int, maximum: float) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		for target: Dictionary in _units(state, target_squad, true):
			if Geometry.edge(unit, target) <= maximum + 0.001:
				return true
	return false

static func _within_aura(state: Dictionary, squad: int, source_slug: String,
		maximum: float) -> bool:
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

static func _squad_wholly_within_aura(state: Dictionary, squad: int, source_slug: String,
		maximum: float) -> bool:
	var owner := _owner(state, squad)
	var living := _units(state, squad, true)
	if living.is_empty():
		return false
	for unit_key: Variant in state.get("units", {}):
		var source: Dictionary = state.units[unit_key]
		if int(source.get("owner", -2)) != owner or int(source.get("wounds", 0)) <= 0:
			continue
		if _slug(source) != source_slug:
			continue
		var all_inside := true
		for member: Dictionary in living:
			if Geometry.edge(source, member) > maximum + 0.001:
				all_inside = false
				break
		if all_inside:
			return true
	return false

static func _enemy_aura(state: Dictionary, squad: int, source_slug: String, maximum: float) -> bool:
	var owner := _owner(state, squad)
	for unit_key: Variant in state.get("units", {}):
		var source: Dictionary = state.units[unit_key]
		if int(source.get("owner", -2)) == owner or int(source.get("wounds", 0)) <= 0:
			continue
		if _slug(source) != source_slug:
			continue
		for member: Dictionary in _units(state, squad, true):
			if Geometry.edge(source, member) <= maximum + 0.001:
				return true
	return false

static func _squad_engaged(state: Dictionary, squad: int) -> bool:
	var owner := _owner(state, squad)
	for unit: Dictionary in _units(state, squad, true):
		for other_key: Variant in state.get("squads", {}):
			var other := int(other_key)
			if int(state.squads[other].get("owner", -1)) == owner:
				continue
			for enemy: Dictionary in _units(state, other, true):
				if Geometry.within_engagement(unit, enemy):
					return true
	return false

static func _unit_has_wargear(unit: Dictionary, wargear_id: String) -> bool:
	var gear: Variant = unit.get("wargear", [])
	if gear is Array and wargear_id in gear:
		return true
	for field: String in ["adm_loadout", "adm_primary", "adm_secondary", "adm_extra"]:
		if str(unit.get(field, "")) == wargear_id:
			return true
	for key: String in ["ranged_weapons", "melee_weapons"]:
		var weapons: Variant = unit.get(key, [])
		if weapons is Array:
			for weapon: Variant in weapons:
				if weapon is Dictionary and str(weapon.get("id", "")) == wargear_id:
					return true
	return false

static func _squad_has_wargear(state: Dictionary, squad: int, wargear_id: String) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		if _unit_has_wargear(unit, wargear_id):
			return true
	return false

static func _aircraft_system(state: Dictionary, squad: int) -> String:
	for unit: Dictionary in _units(state, squad, true):
		if _slug(unit) in AIRCRAFT_SLUGS:
			return str(unit.get("adm_extra", "command-uplink"))
	return ""

static func _squad_has_broad_spectrum_tether(state: Dictionary, squad: int) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		if _slug(unit) in BROAD_SPECTRUM_TETHER_SLUGS:
			return true
		if _slug(unit) == "onager-dunecrawler" and bool(unit.get("adm_extra", false)):
			return true
	return false

static func _unit_id(state: Dictionary, unit: Dictionary) -> int:
	for model: Variant in state.get("units", {}):
		if is_same(state.units[model], unit):
			return int(model)
	return -1

static func _used_once(state: Dictionary, key: String) -> bool:
	return int(state.get(STATE_KEY, {}).get("used_once", {}).get(key, 0)) > 0

static func _mark_once(state: Dictionary, key: String) -> void:
	ensure_state(state)
	state[STATE_KEY].used_once[key] = 1

static func _roll(roller: Callable) -> int:
	return int(roller.call()) if roller.is_valid() else 1

static func _same_phase(state: Dictionary, record: Variant) -> bool:
	if not record is Dictionary:
		return false
	if int(record.get("turn", -1)) != int(state.get("turn", -2)):
		return false
	return str(record.get("phase", "")) == str(state.get("phase", ""))

# ---------------------------------------------------------------------------
# Battleline / objective / datasheet helpers
# ---------------------------------------------------------------------------

static func _near_friendly_battleline(state: Dictionary, squad: int, maximum: float) -> bool:
	var owner := _owner(state, squad)
	for other_key: Variant in state.get("squads", {}):
		var other := int(other_key)
		if other == squad or int(state.squads[other].get("owner", -1)) != owner:
			continue
		var has_battleline := false
		for other_unit: Dictionary in _units(state, other, true):
			if unit_has_battleline(state, other_unit):
				has_battleline = true
				break
		if not has_battleline:
			continue
		if _within_range(state, squad, other, maximum):
			return true
	return false

static func unit_has_battleline(state: Dictionary, unit: Dictionary) -> bool:
	if _has_keyword(unit, "BATTLELINE"):
		return true
	# Mantra of Discipline (Belisarius Cawl): this model has the BATTLELINE keyword.
	if _slug(unit) == "belisarius-cawl":
		return canticle(state, int(unit.get("squad", -1))) == "mantra-of-discipline"
	return false

static func _squad_within_any_objective(state: Dictionary, squad: int) -> bool:
	for objective: Variant in state.get("mission", {}).get("objectives", []):
		if not objective is Dictionary:
			continue
		for unit: Dictionary in _units(state, squad, true):
			if Objectives.in_range(unit, objective):
				return true
	return false

# ---------------------------------------------------------------------------
# Combat hooks (consumed by faction_registry.gd)
# ---------------------------------------------------------------------------

static func hit_bonus(state: Dictionary, _squad: int, model: int, target_squad: int,
		melee: bool) -> int:
	if not enabled(state):
		return 0
	var modifier := 0
	# Strafing Run (Archaeopter Stratoraptor): +1 Hit against units that cannot FLY.
	if not melee and state.get("units", {}).has(model):
		if _slug(state.units[model]) == "archaeopter-stratoraptor":
			if not _squad_has_keyword(state, target_squad, "FLY"):
				modifier += 1
	return modifier

static func hit_reroll(state: Dictionary, squad: int, _model: int, target_squad: int,
		_melee: bool, _weapon_keywords: Dictionary = {}) -> String:
	if not enabled(state):
		return "none"
	# Invocation of Machine Vengeance (Belisarius Cawl canticle).
	if _machine_vengeance_applies(state, squad, target_squad):
		return "all"
	# Breaching Command (Kataphron Breachers).
	if _squad_has_slug(state, squad, "kataphron-breachers"):
		return "all" if _near_friendly_battleline(state, squad, 6.0) else "ones"
	# Control Edict (Skitarii Marshal leading).
	if _leading(state, squad, "skitarii-marshal"):
		return "all"
	# Focused Hunters (Sydonian Dragoons with Radium Jezzails).
	if _focused_hunter_applies(state, squad, target_squad):
		return "all"
	return "none"

static func wound_reroll(state: Dictionary, squad: int, _model: int, target_squad: int,
		_melee: bool) -> String:
	if not enabled(state):
		return "none"
	# Fire Support (Skorpius Dunerider): disembarked units re-roll the Wound roll.
	if _fire_support_applies(state, squad, target_squad):
		return "failed"
	return "none"

static func defender_wound_modifier(state: Dictionary, target_squad: int, _strength: int,
		_toughness: int, _melee: bool) -> int:
	if not enabled(state):
		return 0
	# Electro-infusion (Fulgurite Electro-priests led by a CHARACTER).
	if _squad_has_slug(state, target_squad, "fulgurite-electro-priests"):
		if _character_leading(state, target_squad):
			return -1
	return 0

static func melee_attack_bonus(_state: Dictionary, _model_id: int, _weapon: Variant) -> int:
	return 0

static func oc_bonus(state: Dictionary, model_id: int) -> int:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return 0
	var model: Dictionary = state.units[model_id]
	var squad := int(model.get("squad", -1))
	var bonus := 0
	# Seekers of Divine Arcana (Technoarcheologist leading).
	if _leading(state, squad, "technoarcheologist"):
		bonus += 1
	# Binharic Courage (Belisarius Cawl, Mantra of Discipline aura).
	if _has_keyword(model, "ADEPTUS MECHANICUS") and _cawl_canticle_aura(
			state, squad, "mantra-of-discipline", 6.0):
		bonus += 1
	# Rad-saturation (Skitarii Vanguard aura): -1 OC, excluding VEHICLE models.
	if not _has_keyword(model, "VEHICLE"):
		if _enemy_aura(state, squad, "skitarii-vanguard", 3.0):
			bonus -= 1
	return bonus

static func invulnerable_save_override(state: Dictionary, unit: Dictionary, melee: bool) -> int:
	if not enabled(state) or not unit is Dictionary:
		return 0
	var squad := int(unit.get("squad", -1))
	var best := 0
	# Defend the Divine Work (Tech-priest Manipulus): 4+ invulnerable save.
	if _divine_work_active(state, squad):
		best = 4
	# Emanatus Force Field (Onager Dunecrawler): ranged attacks only, BATTLELINE units.
	if not melee and _has_keyword(unit, "BATTLELINE") and _emanatus_applies(state, squad):
		best = 4 if best == 0 else mini(best, 4)
	return best

static func unit_has_stealth(state: Dictionary, target_squad: int) -> bool:
	if not enabled(state):
		return false
	# Shroudpsalm (Belisarius Cawl canticle aura).
	return _squad_is_admech(state, target_squad) \
		and _cawl_canticle_aura(state, target_squad, "shroudpsalm", 6.0)

static func feels_no_pain_for_unit(state: Dictionary, unit: Dictionary) -> Array:
	var result: Array = []
	if not enabled(state) or not unit is Dictionary:
		return result
	var squad := int(unit.get("squad", -1))
	# Lord of the Machine Cult (Tech-priest Dominus leading).
	if _leading(state, squad, "tech-priest-dominus"):
		var target := 4 if _squad_has_keyword(state, squad, "ELECTRO-PRIESTS") else 5
		result.append({"target": target, "against": "any"})
	# Robotic Bodyguard (Cybernetica Datasmith leading Kastelan Robots).
	if _slug(unit) == "cybernetica-datasmith":
		if _squad_has_slug(state, squad, "kastelan-robots") and _leading(state, squad,
				"cybernetica-datasmith"):
			result.append({"target": 4, "against": "any"})
	# Omnissiah's Blessing (Tech-priest Enginseer): selected VEHICLE model FNP 5+.
	var model := _unit_id(state, unit)
	if model >= 0 and _omnissiah_blessing_active(state, model):
		result.append({"target": 5, "against": "any"})
	return result

static func leadership_override(state: Dictionary, squad: int, base_ld: int) -> int:
	if not enabled(state):
		return base_ld
	# Binharic Courage (Belisarius Cawl, Mantra of Discipline aura): +1 to the test.
	if _squad_is_admech(state, squad):
		if _cawl_canticle_aura(state, squad, "mantra-of-discipline", 6.0):
			return maxi(1, base_ld - 1)
	return base_ld

static func ignores_cover(state: Dictionary, squad: int, _target_squad: int, melee: bool) -> bool:
	if not enabled(state) or melee:
		return false
	# Omnispex: ranged weapons equipped by models in the bearer's unit ignore cover.
	return _squad_has_wargear(state, squad, "omnispex")

static func apply_weapon_bonuses(state: Dictionary, squad: int, model: int, target_squad: int,
		melee: bool, profile: Dictionary) -> void:
	if not enabled(state):
		return
	if not profile.has("keywords"):
		profile["keywords"] = {}
	var keywords: Dictionary = profile.get("keywords", {})
	var text := (str(profile.get("name", "")) + " " + str(profile.get("id", ""))).to_lower()
	var unit: Dictionary = state.get("units", {}).get(model, {})
	# Galvanic Field (Tech-priest Manipulus leading): weapons have [LETHAL HITS].
	if _leading(state, squad, "tech-priest-manipulus"):
		keywords["lethal-hits"] = true
	# Broad-spectrum Targeting Augurs (Hastarii Exterminators).
	if not melee and "eradication caster" in text:
		if not _squad_has_keyword(state, target_squad, "MONSTER") \
				and not _squad_has_keyword(state, target_squad, "VEHICLE"):
			keywords["sustained-hits"] = maxi(1, int(keywords.get("sustained-hits", 0)))
	# Monocular Targeting Helms (Hastarii Fusiliers).
	if not melee and "neutron fusil" in text:
		if _squad_has_keyword(state, target_squad, "MONSTER") \
				or _squad_has_keyword(state, target_squad, "VEHICLE"):
			keywords["ignores-cover"] = true
	# Battle Protocols (Cybernetica Datasmith leading Kastelan Robots).
	if _squad_has_slug(state, squad, "kastelan-robots") and _is_kastelan_robot(unit):
		var protocol := kastelan_protocol(state, squad)
		if profile.get("attacks") is int:
			if protocol == "protector" and not melee:
				profile["attacks"] = int(profile.get("attacks", 1)) + 2
			elif protocol == "conqueror" and melee:
				profile["attacks"] = int(profile.get("attacks", 1)) + 2
	# Vengeance for the Omnissiah (Tech-priest Enginseer): Omnissian axe Attacks 6.
	if _slug(unit) == "tech-priest-enginseer":
		if "omnissian axe" in text and _vengeance_active(state, model):
			profile["attacks"] = 6
	profile["keywords"] = keywords

static func _is_kastelan_robot(unit: Dictionary) -> bool:
	return _has_keyword(unit, "KASTELAN ROBOTS") or _has_keyword(unit, "KASTELAN ROBOT")

# ---------------------------------------------------------------------------
# Movement and charge hooks
# ---------------------------------------------------------------------------

static func advance_bonus(state: Dictionary, squad: int) -> int:
	if not enabled(state):
		return 0
	var bonus := 0
	# Optimised Gait (Sicarian Ruststalkers).
	if _squad_has_slug(state, squad, "sicarian-ruststalkers"):
		bonus += 2 if _near_friendly_battleline(state, squad, 6.0) else 1
	# Electro-shock: -2 to Advance rolls.
	if is_shocked(state, squad):
		bonus -= 2
	return bonus

static func charge_modifier(state: Dictionary, squad: int) -> int:
	if not enabled(state):
		return 0
	var modifier := 0
	# Optimised Gait (Sicarian Ruststalkers).
	if _squad_has_slug(state, squad, "sicarian-ruststalkers"):
		modifier += 2 if _near_friendly_battleline(state, squad, 6.0) else 1
	# Electro-shock: -2 to Charge rolls.
	if is_shocked(state, squad):
		modifier -= 2
	return modifier

static func move_penalty(state: Dictionary, squad: int) -> float:
	if not enabled(state):
		return 0.0
	# Electro-shock: -2" Move.
	return -2.0 if is_shocked(state, squad) else 0.0

static func charge_after_advance(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Dynamic Efficiency (Sydonian Dragoons with Taser Lances).
	if _squad_has_slug(state, squad, "sydonian-dragoons-with-taser-lances"):
		return true
	# Fanatical Devotion (Thulia Ghuld, Icon of War).
	return _icon_of_war_applies(state, squad, "fanatical-devotion")

static func charge_after_fallback(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Dynamic Efficiency (Sydonian Dragoons with Taser Lances).
	if _squad_has_slug(state, squad, "sydonian-dragoons-with-taser-lances"):
		return true
	# Adaptive Tactics (Thulia Ghuld, Icon of War).
	return _icon_of_war_applies(state, squad, "adaptive-tactics")

static func shoot_after_fallback(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Elevated Strider (Ironstrider Ballistarii).
	if _squad_has_slug(state, squad, "ironstrider-ballistarii"):
		return true
	# Adaptive Tactics (Thulia Ghuld, Icon of War).
	return _icon_of_war_applies(state, squad, "adaptive-tactics")

static func shoot_after_advance(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Elevated Strider (Ironstrider Ballistarii).
	if _squad_has_slug(state, squad, "ironstrider-ballistarii"):
		return true
	# Fanatical Devotion (Thulia Ghuld, Icon of War).
	return _icon_of_war_applies(state, squad, "fanatical-devotion")

static func allows_first_turn_ingress(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Aerial Deployment (Archaeopter Transvector).
	return _squad_has_slug(state, squad, "archaeopter-transvector")

static func can_reroll_desperate_escape(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Elevated Strider and Dynamic Efficiency.
	return _squad_has_slug(state, squad, "ironstrider-ballistarii") \
		or _squad_has_slug(state, squad, "sydonian-dragoons-with-taser-lances")

# ---------------------------------------------------------------------------
# Canticles of the Omnissiah (Belisarius Cawl)
# ---------------------------------------------------------------------------

static func set_canticle(state: Dictionary, squad: int, choice: String) -> Dictionary:
	if not enabled(state):
		return {"error": "Adeptus Mechanicus rules are not enabled."}
	if choice not in CANTICLES:
		return {"error": "Unknown Canticle of the Omnissiah: %s" % choice}
	if not _squad_has_slug(state, squad, "belisarius-cawl"):
		return {"error": "Canticles of the Omnissiah require Belisarius Cawl."}
	if str(state.get("phase", "")) != "command":
		return {"error": "Canticles of the Omnissiah are selected in your Command phase."}
	ensure_state(state)
	state[STATE_KEY].canticles[squad] = choice
	return {"ok": true, "canticle": choice}

static func canticle(state: Dictionary, squad: int) -> String:
	return str(state.get(STATE_KEY, {}).get("canticles", {}).get(squad, ""))

static func _cawl_canticle_aura(state: Dictionary, squad: int, choice: String,
		maximum: float) -> bool:
	var owner := _owner(state, squad)
	for unit_key: Variant in state.get("units", {}):
		var source: Dictionary = state.units[unit_key]
		if int(source.get("owner", -2)) != owner or int(source.get("wounds", 0)) <= 0:
			continue
		if _slug(source) != "belisarius-cawl":
			continue
		if canticle(state, int(source.get("squad", -1))) != choice:
			continue
		for member: Dictionary in _units(state, squad, true):
			if Geometry.edge(source, member) <= maximum + 0.001:
				return true
	return false

static func set_machine_vengeance_target(state: Dictionary, squad: int,
		target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "belisarius-cawl"):
		return {"error": "Machine Vengeance requires Belisarius Cawl."}
	if canticle(state, squad) != "invocation-of-machine-vengeance":
		return {"error": "Invocation of Machine Vengeance is not the active canticle."}
	if str(state.get("phase", "")) != "command":
		return {"error": "Machine Vengeance is selected in your Command phase."}
	if not state.get("squads", {}).has(target_squad):
		return {"error": "Unknown Machine Vengeance target."}
	ensure_state(state)
	var owner := _owner(state, squad)
	state[STATE_KEY].machine_vengeance[owner] = {
		"target": target_squad,
		"battle_round": int(state.get("battle_round", 1)),
	}
	return {"ok": true, "target": target_squad}

static func _machine_vengeance_applies(state: Dictionary, squad: int,
		target_squad: int) -> bool:
	if not _squad_is_admech(state, squad):
		return false
	if _owner(state, squad) == _owner(state, target_squad):
		return false
	var owner := _owner(state, squad)
	var record: Variant = state.get(STATE_KEY, {}).get("machine_vengeance", {}).get(owner, {})
	if not record is Dictionary:
		return false
	if int(record.get("battle_round", -1)) != int(state.get("battle_round", -2)):
		return false
	if int(record.get("target", -1)) != target_squad:
		return false
	return _cawl_canticle_active_for_owner(state, owner, "invocation-of-machine-vengeance")

static func _cawl_canticle_active_for_owner(state: Dictionary, owner: int,
		choice: String) -> bool:
	for unit_key: Variant in state.get("units", {}):
		var source: Dictionary = state.units[unit_key]
		if int(source.get("owner", -2)) != owner or int(source.get("wounds", 0)) <= 0:
			continue
		if _slug(source) != "belisarius-cawl":
			continue
		if canticle(state, int(source.get("squad", -1))) == choice:
			return true
	return false

# ---------------------------------------------------------------------------
# Icon of War (Thulia Ghuld)
# ---------------------------------------------------------------------------

static func set_icon_of_war(state: Dictionary, squad: int, choice: String,
		target_squad: int = -1) -> Dictionary:
	if not enabled(state):
		return {"error": "Adeptus Mechanicus rules are not enabled."}
	if choice not in ICON_OF_WAR:
		return {"error": "Unknown Icon of War ability: %s" % choice}
	if not _squad_has_slug(state, squad, "thulia-ghuld"):
		return {"error": "Rod of the War Forge requires Thulia Ghuld."}
	if str(state.get("phase", "")) != "command":
		return {"error": "Rod of the War Forge is used in your Command phase."}
	if not state.get("squads", {}).has(target_squad):
		return {"error": "Rod of the War Forge requires a target unit."}
	if int(state.squads[target_squad].get("owner", -1)) != _owner(state, squad):
		return {"error": "Rod of the War Forge must target a friendly unit."}
	var is_target := _squad_has_keyword(state, target_squad, "SKITARII") \
		or _squad_has_slug(state, target_squad, "thulia-ghuld")
	if not is_target:
		return {"error": "Rod of the War Forge targets a Skitarii or Thulia Ghuld unit."}
	if not _within_range(state, squad, target_squad, 6.0):
		return {"error": "Rod of the War Forge target must be within 6\"."}
	ensure_state(state)
	state[STATE_KEY].icon_of_war[squad] = {
		"choice": choice,
		"target": target_squad,
		"battle_round": int(state.get("battle_round", 1)),
	}
	return {"ok": true, "choice": choice, "target": target_squad}

static func icon_of_war(state: Dictionary, squad: int) -> String:
	var record: Variant = state.get(STATE_KEY, {}).get("icon_of_war", {}).get(squad, {})
	if record is Dictionary:
		return str(record.get("choice", ""))
	return str(record)

static func icon_of_war_target(state: Dictionary, squad: int) -> int:
	var record: Variant = state.get(STATE_KEY, {}).get("icon_of_war", {}).get(squad, {})
	if record is Dictionary:
		return int(record.get("target", -1))
	return -1

static func _icon_of_war_for_target(state: Dictionary, target_squad: int) -> String:
	var owner := _owner(state, target_squad)
	for unit_key: Variant in state.get("units", {}):
		var source: Dictionary = state.units[unit_key]
		if int(source.get("owner", -2)) != owner or int(source.get("wounds", 0)) <= 0:
			continue
		if _slug(source) != "thulia-ghuld":
			continue
		var source_squad := int(source.get("squad", -1))
		var record: Variant = state.get(STATE_KEY, {}).get("icon_of_war", {}).get(source_squad, {})
		if not record is Dictionary:
			continue
		if int(record.get("target", -1)) != target_squad:
			continue
		if int(record.get("battle_round", -1)) != int(state.get("battle_round", -2)):
			continue
		return str(record.get("choice", ""))
	return ""

static func _icon_of_war_applies(state: Dictionary, squad: int, choice: String) -> bool:
	return _icon_of_war_for_target(state, squad) == choice

static func fires_of_mars_active(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# The Fires of Mars: both Doctrina Imperatives are active for that unit.
	return _icon_of_war_applies(state, squad, "the-fires-of-mars")

# ---------------------------------------------------------------------------
# Battle Protocols (Cybernetica Datasmith / Kastelan Robots)
# ---------------------------------------------------------------------------

static func set_kastelan_protocol(state: Dictionary, squad: int, protocol: String) -> Dictionary:
	if not enabled(state):
		return {"error": "Adeptus Mechanicus rules are not enabled."}
	if protocol not in KASTELAN_PROTOCOLS:
		return {"error": "Unknown Battle Protocol: %s" % protocol}
	if not _squad_has_slug(state, squad, "kastelan-robots"):
		return {"error": "Battle Protocols require a Kastelan Robots unit."}
	if not _leading(state, squad, "cybernetica-datasmith"):
		return {"error": "Battle Protocols require a Cybernetica Datasmith leading the unit."}
	if str(state.get("phase", "")) != "command":
		return {"error": "Battle Protocols are selected in your Command phase."}
	ensure_state(state)
	state[STATE_KEY].kastelan_protocols[squad] = protocol
	return {"ok": true, "protocol": protocol}

static func kastelan_protocol(state: Dictionary, squad: int) -> String:
	var stored := str(state.get(STATE_KEY, {}).get("kastelan_protocols", {}).get(squad, ""))
	if stored in KASTELAN_PROTOCOLS:
		return stored
	# At the start of the battle a led Kastelan Robots unit enters Aegis Protocols.
	if _squad_has_slug(state, squad, "kastelan-robots") \
			and _leading(state, squad, "cybernetica-datasmith"):
		return "aegis"
	return ""

static func kastelan_toughness_bonus(state: Dictionary, squad: int) -> int:
	return 1 if kastelan_protocol(state, squad) == "aegis" else 0

static func repulsor_grid_mortal_wounds(state: Dictionary, squad: int,
		save_rolls: Array) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "kastelan-robots"):
		return 0
	var mortals := 0
	for roll: Variant in save_rolls:
		if int(roll) == 6:
			mortals += 1
	return mortals

# ---------------------------------------------------------------------------
# Tech-priest datasheet helpers
# ---------------------------------------------------------------------------

static func self_repair_mechanisms(state: Dictionary, model_id: int, d3_amount: int) -> int:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return 0
	var model: Dictionary = state.units[model_id]
	if _slug(model) != "belisarius-cawl":
		return 0
	var maximum := int(model.get("max_wounds", model.get("wounds", 0)))
	var missing := maximum - int(model.get("wounds", 0))
	if missing <= 0:
		return 0
	var key := "self-repair:%d:%d" % [model_id, int(state.get("turn", 0))]
	if _used_once(state, key):
		return 0
	_mark_once(state, key)
	var healed := mini(clampi(d3_amount, 1, 3), missing)
	model.wounds = int(model.get("wounds", 0)) + healed
	return healed

static func mechanicus_bodyguard_active(state: Dictionary, model_id: int) -> bool:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return false
	var model: Dictionary = state.units[model_id]
	if _slug(model) not in ["belisarius-cawl", "thulia-ghuld"]:
		return false
	var owner := int(model.get("owner", -1))
	var own_squad := int(model.get("squad", -1))
	for unit_key: Variant in state.get("units", {}):
		var other: Dictionary = state.units[unit_key]
		if int(other.get("owner", -2)) != owner or int(other.get("wounds", 0)) <= 0:
			continue
		if int(other.get("squad", -2)) == own_squad or not _unit_is_admech(other):
			continue
		if Geometry.edge(model, other) <= 3.001:
			return true
	return false

static func enginseer_lone_operative(state: Dictionary, model_id: int) -> bool:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return false
	var model: Dictionary = state.units[model_id]
	if _slug(model) != "tech-priest-enginseer":
		return false
	var squad := int(model.get("squad", -1))
	var record: Dictionary = state.get("squads", {}).get(squad, {})
	if bool(record.get("attached", false)):
		return false
	if str(model.get("attachment_role", "")) in ["leader", "support"]:
		return false
	for member: Dictionary in _units(state, squad, true):
		if str(member.get("attachment_role", "")) in ["leader", "support"]:
			return false
	var owner := int(model.get("owner", -1))
	for unit_key: Variant in state.get("units", {}):
		var other: Dictionary = state.units[unit_key]
		if int(other.get("owner", -2)) != owner or int(other.get("wounds", 0)) <= 0:
			continue
		if int(other.get("squad", -2)) == squad:
			continue
		if not _unit_is_admech(other) or not _has_keyword(other, "VEHICLE"):
			continue
		if Geometry.edge(model, other) <= 3.001:
			return true
	return false

static func omnissiahs_blessing(state: Dictionary, enginseer_squad: int, target_model: int,
		d3_amount: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, enginseer_squad, "tech-priest-enginseer"):
		return {"error": "Omnissiah's Blessing requires a Tech-priest Enginseer."}
	if str(state.get("phase", "")) != "command":
		return {"error": "Omnissiah's Blessing is used in your Command phase."}
	if not state.get("units", {}).has(target_model):
		return {"error": "Unknown Omnissiah's Blessing target."}
	var target: Dictionary = state.units[target_model]
	if int(target.get("owner", -1)) != _owner(state, enginseer_squad):
		return {"error": "Omnissiah's Blessing must target a friendly model."}
	if not _unit_is_admech(target):
		return {"error": "Omnissiah's Blessing must target an Adeptus Mechanicus model."}
	var in_range := false
	for source: Dictionary in _units(state, enginseer_squad, true):
		if Geometry.edge(source, target) <= 3.001:
			in_range = true
			break
	if not in_range:
		return {"error": "Omnissiah's Blessing target must be within 3\"."}
	var key := "omnissiah:%d:%d" % [target_model, int(state.get("turn", 0))]
	if _used_once(state, key):
		return {"error": "Each model can only be selected once per Command phase."}
	_mark_once(state, key)
	var maximum := int(target.get("max_wounds", target.get("wounds", 0)))
	var missing := maximum - int(target.get("wounds", 0))
	var healed := mini(clampi(d3_amount, 1, 3), maxi(0, missing))
	target.wounds = int(target.get("wounds", 0)) + healed
	var feel_no_pain := 0
	if _has_keyword(target, "VEHICLE"):
		state[STATE_KEY].omnissiah_blessing[target_model] = {
			"battle_round": int(state.get("battle_round", 1)),
		}
		feel_no_pain = 5
	return {"ok": true, "healed": healed, "feel_no_pain": feel_no_pain}

static func _omnissiah_blessing_active(state: Dictionary, model_id: int) -> bool:
	var record: Variant = state.get(STATE_KEY, {}).get("omnissiah_blessing", {}).get(
		model_id, {})
	if not record is Dictionary:
		return false
	return int(record.get("battle_round", -1)) == int(state.get("battle_round", -2))

static func record_friendly_vehicle_destroyed(state: Dictionary, enginseer_model: int,
		destroyed_model: int) -> Dictionary:
	if not enabled(state) or not state.get("units", {}).has(enginseer_model):
		return {"error": "Vengeance for the Omnissiah requires a Tech-priest Enginseer."}
	if _slug(state.units[enginseer_model]) != "tech-priest-enginseer":
		return {"error": "Vengeance for the Omnissiah requires a Tech-priest Enginseer."}
	if not state.get("units", {}).has(destroyed_model):
		return {"error": "Unknown destroyed model."}
	var source: Dictionary = state.units[enginseer_model]
	var target: Dictionary = state.units[destroyed_model]
	if int(target.get("owner", -1)) != int(source.get("owner", -2)):
		return {"error": "Vengeance for the Omnissiah requires a friendly VEHICLE."}
	if not _unit_is_admech(target) or not _has_keyword(target, "VEHICLE"):
		return {"error": "Vengeance for the Omnissiah requires an Adeptus Mechanicus VEHICLE."}
	if Geometry.edge(source, target) > 12.001:
		return {"error": "The destroyed VEHICLE must be within 12\"."}
	ensure_state(state)
	state[STATE_KEY].vengeance[enginseer_model] = true
	return {"ok": true}

static func _vengeance_active(state: Dictionary, model_id: int) -> bool:
	return bool(state.get(STATE_KEY, {}).get("vengeance", {}).get(model_id, false))

static func activate_defend_the_divine_work(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "tech-priest-manipulus"):
		return {"error": "Defend the Divine Work requires a Tech-priest Manipulus."}
	var key := "divine-work:%d" % squad
	if _used_once(state, key):
		return {"error": "Defend the Divine Work is once per battle."}
	_mark_once(state, key)
	state[STATE_KEY].divine_work[squad] = {
		"turn": int(state.get("turn", 0)),
		"phase": str(state.get("phase", "")),
	}
	return {"ok": true, "invulnerable_save": 4}

static func _divine_work_active(state: Dictionary, squad: int) -> bool:
	var record: Variant = state.get(STATE_KEY, {}).get("divine_work", {}).get(squad, {})
	return _same_phase(state, record)

static func servo_skull_uplink(state: Dictionary, marshal_squad: int,
		target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, marshal_squad, "skitarii-marshal"):
		return {"error": "Servo-skull Uplink requires a Skitarii Marshal."}
	if not state.get("squads", {}).has(target_squad):
		return {"error": "Unknown Servo-skull Uplink target."}
	if int(state.squads[target_squad].get("owner", -1)) != _owner(state, marshal_squad):
		return {"error": "Servo-skull Uplink must target a friendly unit."}
	if not _squad_has_keyword(state, target_squad, "SKITARII"):
		return {"error": "Servo-skull Uplink must target a Skitarii unit."}
	if not bool(state.squads[target_squad].get("battle_shocked", false)):
		return {"error": "Servo-skull Uplink requires a Battle-shocked unit."}
	if not _within_range(state, marshal_squad, target_squad, 6.0):
		return {"error": "Servo-skull Uplink target must be within 6\"."}
	var key := "servo-skull:%d" % marshal_squad
	if _used_once(state, key):
		return {"error": "Servo-skull Uplink is once per battle."}
	_mark_once(state, key)
	state.squads[target_squad].battle_shocked = false
	return {"ok": true}

static func data_spike(state: Dictionary, squad: int, target_squad: int, roller: Callable,
		d6_roller: Callable) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "tech-priest-dominus"):
		return {"error": "Data-spike requires a Tech-priest Dominus."}
	if str(state.get("phase", "")) != "fight":
		return {"error": "Data-spike is used at the start of the Fight phase."}
	if not _squad_has_keyword(state, target_squad, "VEHICLE"):
		return {"error": "Data-spike requires an enemy VEHICLE unit."}
	var engaged := false
	for unit: Dictionary in _units(state, squad, true):
		for enemy: Dictionary in _units(state, target_squad, true):
			if Geometry.within_engagement(unit, enemy):
				engaged = true
				break
		if engaged:
			break
	if not engaged:
		return {"error": "Data-spike requires an enemy VEHICLE within Engagement Range."}
	var key := "data-spike:%d:%d" % [squad, int(state.get("turn", 0))]
	if _used_once(state, key):
		return {"error": "Data-spike has already been used this turn."}
	_mark_once(state, key)
	if _roll(roller) < 4:
		return {"ok": true, "mortal_wounds": 0, "weapon_skill_worsened": false}
	return {
		"ok": true,
		"mortal_wounds": clampi(_roll(d6_roller), 1, 6),
		"weapon_skill_worsened": true,
	}

static func secutor_of_olympus(state: Dictionary, squad: int, target_squad: int,
		roller: Callable, d3_roller: Callable) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "thulia-ghuld"):
		return {"error": "Secutor of Olympus requires Thulia Ghuld."}
	if str(state.get("phase", "")) != "shooting":
		return {"error": "Secutor of Olympus is used at the start of your Shooting phase."}
	if not _squad_has_keyword(state, target_squad, "VEHICLE"):
		return {"error": "Secutor of Olympus requires an enemy VEHICLE unit."}
	if not _within_range(state, squad, target_squad, 12.0):
		return {"error": "Secutor of Olympus target must be within 12\"."}
	var key := "secutor:%d:%d" % [squad, int(state.get("turn", 0))]
	if _used_once(state, key):
		return {"error": "Secutor of Olympus has already been used this turn."}
	_mark_once(state, key)
	if _roll(roller) < 2:
		return {"ok": true, "mortal_wounds": 0}
	return {"ok": true, "mortal_wounds": clampi(_roll(d3_roller), 1, 3) + 1}

static func sydonian_sentinel_warlord_allowed(state: Dictionary, model_id: int) -> bool:
	if not state.get("units", {}).has(model_id):
		return true
	return _slug(state.units[model_id]) != "sydonian-skatros"

# ---------------------------------------------------------------------------
# Sicarian / Skitarii / Pteraxii helpers
# ---------------------------------------------------------------------------

static func is_shocked(state: Dictionary, target_squad: int) -> bool:
	var record: Variant = state.get(STATE_KEY, {}).get("shocked", {}).get(target_squad, {})
	if not record is Dictionary:
		return false
	var mark_turn := int(record.get("turn", -1))
	return mark_turn >= 0 and int(state.get("turn", -2)) <= mark_turn + 1

static func apply_electro_shock(state: Dictionary, squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "corpuscarii-electro-priests"):
		return {"error": "Electro-shock requires Corpuscarii Electro-priests."}
	if str(state.get("phase", "")) != "shooting":
		return {"error": "Electro-shock is used after this unit has shot."}
	if _squad_has_keyword(state, target_squad, "MONSTER") \
			or _squad_has_keyword(state, target_squad, "VEHICLE"):
		return {"error": "Electro-shock cannot target MONSTER or VEHICLE units."}
	if _owner(state, squad) == _owner(state, target_squad):
		return {"error": "Electro-shock must target an enemy unit."}
	ensure_state(state)
	state[STATE_KEY].shocked[target_squad] = {"turn": int(state.get("turn", 0))}
	return {"ok": true, "move_penalty": -2, "advance_penalty": -2, "charge_penalty": -2}

static func voices_in_the_code_targets(state: Dictionary, squad: int) -> Array[int]:
	var targets: Array[int] = []
	if not enabled(state) or not _squad_has_slug(state, squad, "sicarian-infiltrators"):
		return targets
	if str(state.get("phase", "")) != "fight":
		return targets
	var owner := _owner(state, squad)
	for other_key: Variant in state.get("squads", {}):
		var other := int(other_key)
		if int(state.squads[other].get("owner", -1)) == owner:
			continue
		for unit: Dictionary in _units(state, squad, true):
			for enemy: Dictionary in _units(state, other, true):
				if Geometry.within_engagement(unit, enemy):
					if other not in targets:
						targets.append(other)
					break
			if other in targets:
				break
	targets.sort()
	return targets

static func neurostatic_interference(state: Dictionary, enemy_squad: int) -> int:
	if not enabled(state):
		return 0
	var owner := _owner(state, enemy_squad)
	for unit_key: Variant in state.get("units", {}):
		var source: Dictionary = state.units[unit_key]
		if int(source.get("owner", -2)) == owner or int(source.get("wounds", 0)) <= 0:
			continue
		if _slug(source) != "sicarian-infiltrators":
			continue
		var source_squad := int(source.get("squad", -1))
		var applies := false
		for member: Dictionary in _units(state, enemy_squad, true):
			if Geometry.edge(source, member) <= 6.001:
				applies = true
				break
		if not applies:
			continue
		return -2 if _near_friendly_battleline(state, source_squad, 6.0) else -1
	return 0

static func tactica_obliqua(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "serberys-raiders"):
		return {"error": "Tactica Obliqua requires Serberys Raiders."}
	if str(state.get("phase", "")) != "movement":
		return {"error": "Tactica Obliqua is used in your opponent's Movement phase."}
	if int(state.get("active", -1)) == _owner(state, squad):
		return {"error": "Tactica Obliqua triggers in your opponent's Movement phase."}
	if _squad_engaged(state, squad):
		return {"error": "Tactica Obliqua requires a unit not within Engagement Range."}
	return {
		"ok": true,
		"d6_move": 6,
		"battleline_move": 6,
		"battleline_applies": _near_friendly_battleline(state, squad, 6.0),
	}

static func ride_the_thermals(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "pteraxii-skystalkers"):
		return {"error": "Ride the Thermals requires Pteraxii Skystalkers."}
	if str(state.get("phase", "")) != "shooting":
		return {"error": "Ride the Thermals is used after this unit has shot."}
	if _squad_engaged(state, squad):
		return {"error": "Ride the Thermals requires a unit not within Engagement Range."}
	return {
		"ok": true,
		"normal_move": 6,
		"battleline_move": 12,
		"battleline_applies": _near_friendly_battleline(state, squad, 6.0),
		"cannot_charge": true,
	}

static func searing_conflagration_wound_reroll(state: Dictionary, squad: int,
		weapon_name: String, target_squad: int) -> String:
	if not enabled(state):
		return "none"
	if not _squad_has_slug(state, squad, "pteraxii-sterylizors"):
		return "none"
	if "phosphor torch" not in weapon_name.to_lower():
		return "none"
	if not _squad_within_any_objective(state, target_squad):
		return "none"
	if _near_friendly_battleline(state, squad, 6.0):
		return "all"
	return "ones"

static func blistering_salvoes_hit_bonus(state: Dictionary, squad: int, weapon_name: String,
		target_squad: int) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "skorpius-disintegrator"):
		return 0
	var lower := weapon_name.to_lower()
	if "belleros" in lower and _squad_has_keyword(state, target_squad, "INFANTRY"):
		return 1
	if "ferrumite" in lower:
		if _squad_has_keyword(state, target_squad, "MONSTER") \
				or _squad_has_keyword(state, target_squad, "VEHICLE"):
			return 1
	return 0

static func achillan_eye_wound_reroll(state: Dictionary, model: int, weapon_name: String,
		target_squad: int) -> String:
	if not enabled(state) or not state.get("units", {}).has(model):
		return "none"
	if _slug(state.units[model]) != "sydonian-skatros":
		return "none"
	var lower := weapon_name.to_lower()
	if "radium jezzail" in lower and _squad_has_keyword(state, target_squad, "INFANTRY"):
		return "failed"
	if "transuranic arquebus" in lower:
		if _squad_has_keyword(state, target_squad, "MONSTER") \
				or _squad_has_keyword(state, target_squad, "VEHICLE"):
			return "failed"
	return "none"

static func dread_snipers_requires_battle_shock(state: Dictionary, squad: int,
		target_squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "sydonian-skatros"):
		return false
	if str(state.get("phase", "")) != "shooting":
		return false
	return _owner(state, squad) != _owner(state, target_squad)

static func objective_scouted_secure(state: Dictionary, squad: int) -> String:
	if not enabled(state) or not _squad_has_slug(state, squad, "skitarii-rangers"):
		return ""
	if str(state.get("phase", "")) != "command":
		return ""
	var owner := _owner(state, squad)
	var secured: Array[String] = []
	var objectives: Array = state.get("mission", {}).get("objectives", [])
	for index in range(objectives.size()):
		var objective: Variant = objectives[index]
		if not objective is Dictionary:
			continue
		if int(objective.get("controller", -1)) != owner:
			continue
		var in_range := false
		for unit: Dictionary in _units(state, squad, true):
			if Objectives.in_range(unit, objective):
				in_range = true
				break
		if not in_range:
			continue
		if Objectives.secure(state, index, owner).is_empty():
			secured.append(str(objective.get("name", index)))
	if secured.is_empty():
		return ""
	return "Objective Scouted: " + ", ".join(secured)

# ---------------------------------------------------------------------------
# Skorpius / Serberys / Sydonian helpers
# ---------------------------------------------------------------------------

static func mark_fire_support(state: Dictionary, transport_squad: int,
		target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, transport_squad, "skorpius-dunerider"):
		return {"error": "Fire Support requires a Skorpius Dunerider."}
	if str(state.get("phase", "")) != "shooting":
		return {"error": "Fire Support is used after this model has shot."}
	if not state.get("squads", {}).has(target_squad):
		return {"error": "Unknown Fire Support target."}
	if _owner(state, transport_squad) == _owner(state, target_squad):
		return {"error": "Fire Support must target an enemy unit."}
	ensure_state(state)
	state[STATE_KEY].fire_support_marks[transport_squad] = {
		"target": target_squad,
		"turn": int(state.get("turn", 0)),
		"phase": str(state.get("phase", "")),
		"owner": _owner(state, transport_squad),
	}
	return {"ok": true, "target": target_squad}

static func _fire_support_applies(state: Dictionary, squad: int, target_squad: int) -> bool:
	if not state.get("squads", {}).has(squad):
		return false
	var record: Dictionary = state.squads[squad]
	var transport := int(record.get("disembarked_from_transport", -1))
	if transport < 0:
		return false
	if int(record.get("disembarked_turn", -2)) != int(state.get("turn", -1)):
		return false
	var mark: Variant = state.get(STATE_KEY, {}).get("fire_support_marks", {}).get(transport, {})
	if not _same_phase(state, mark):
		return false
	return int(mark.get("target", -1)) == target_squad

static func line_breakers_mortal_wounds(state: Dictionary, squad: int, target_squad: int,
		roller: Callable, started_charge_near_battleline: bool = false) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "serberys-sulphurhounds"):
		return 0
	if not _charged(state, squad):
		return 0
	var in_range := false
	for unit: Dictionary in _units(state, squad, true):
		for enemy: Dictionary in _units(state, target_squad, true):
			if Geometry.within_engagement(unit, enemy):
				in_range = true
				break
		if in_range:
			break
	if not in_range:
		return 0
	var bonus := 2 if started_charge_near_battleline else 0
	var mortals := 0
	for unit: Dictionary in _units(state, squad, true):
		var engaged := false
		for enemy: Dictionary in _units(state, target_squad, true):
			if Geometry.within_engagement(unit, enemy):
				engaged = true
				break
		if not engaged:
			continue
		if _roll(roller) + bonus >= 4:
			mortals += 1
	return mortals

static func set_focused_hunter_target(state: Dictionary, squad: int,
		target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad,
			"sydonian-dragoons-with-radium-jezzails"):
		return {"error": "Focused Hunters requires Sydonian Dragoons with Radium Jezzails."}
	if not state.get("squads", {}).has(target_squad):
		return {"error": "Unknown Focused Hunters target."}
	ensure_state(state)
	state[STATE_KEY].focused_hunters[squad] = target_squad
	return {"ok": true, "target": target_squad}

static func focused_hunter_target(state: Dictionary, squad: int) -> int:
	return int(state.get(STATE_KEY, {}).get("focused_hunters", {}).get(squad, -1))

static func _focused_hunter_applies(state: Dictionary, squad: int, target_squad: int) -> bool:
	return focused_hunter_target(state, squad) == target_squad

static func broad_spectrum_data_tether_cp_gain(state: Dictionary, squad: int,
		roller: Callable) -> int:
	if not enabled(state) or not _squad_has_broad_spectrum_tether(state, squad):
		return 0
	return 1 if _roll(roller) >= 5 else 0

static func enhanced_data_tether_cp_gain(state: Dictionary, squad: int,
		roller: Callable) -> int:
	if not enabled(state) or not _squad_has_wargear(state, squad, "data-tether"):
		return 0
	return 1 if _roll(roller) >= 5 else 0

static func command_uplink_cp_gain(state: Dictionary, squad: int, roller: Callable) -> int:
	if not enabled(state) or _aircraft_system(state, squad) != "command-uplink":
		return 0
	return 1 if _roll(roller) >= 5 else 0

static func sentinel_directives_hit_threshold(state: Dictionary, squad: int) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "kataphron-destroyers"):
		return 0
	# Sentinel Directives: Fire Overwatch hits score on unmodified 5+.
	return 5

static func overwatch_hit_threshold(state: Dictionary, squad: int) -> int:
	return sentinel_directives_hit_threshold(state, squad)

static func chaff_launcher_equipped(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	return _aircraft_system(state, squad) == "chaff-launcher"

static func unit_has_smoke(state: Dictionary, squad: int) -> bool:
	# Chaff Launcher grants SMOKE to the bearer; this module cannot mutate keywords.
	for unit: Dictionary in _units(state, squad, true):
		if _has_keyword(unit, "SMOKE"):
			return true
	return chaff_launcher_equipped(state, squad)

# ---------------------------------------------------------------------------
# Archaeopter / Dunecrawler / Aspirant helpers
# ---------------------------------------------------------------------------

static func bomb_rack_available(state: Dictionary, squad: int, target_squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "archaeopter-fusilave"):
		return false
	if str(state.get("phase", "")) != "fight":
		return false
	if _squad_has_keyword(state, target_squad, "LONE OPERATIVE"):
		return false
	return _within_range(state, squad, target_squad, 24.0)

static func bomb_rack_mortal_wounds(state: Dictionary, squad: int, target_squad: int,
		roller: Callable) -> int:
	if not bomb_rack_available(state, squad, target_squad):
		return 0
	var mortals := 0
	for _i in range(6):
		if _roll(roller) >= 4:
			mortals += 1
	return mortals

static func emanatus_force_field_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _emanatus_applies(state, squad)

static func _emanatus_applies(state: Dictionary, squad: int) -> bool:
	return _squad_has_keyword(state, squad, "BATTLELINE") \
		and _squad_wholly_within_aura(state, squad, "onager-dunecrawler", 6.0)

static func scuttling_walker_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "onager-dunecrawler")

static func scuttling_walker_max_height() -> float:
	return 4.0

static func elevated_strider_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "ironstrider-ballistarii")

static func dynamic_efficiency_applies(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state,
		squad, "sydonian-dragoons-with-taser-lances")

static func cogitative_instincts_blocks(state: Dictionary, technoarcheologist_model: int,
		setup_position: Vector2) -> bool:
	if not enabled(state) or not state.get("units", {}).has(technoarcheologist_model):
		return false
	var model: Dictionary = state.units[technoarcheologist_model]
	if _slug(model) != "technoarcheologist":
		return false
	var origin: Vector2 = model.get("position", Vector2.ZERO)
	return setup_position.distance_to(origin) <= 12.0

static func network_override_active(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "servitor-battleclade"):
		return false
	for unit: Dictionary in _units(state, squad, true):
		if _has_keyword(unit, "TECH-PRIEST"):
			return true
	return false

static func data_severed(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "cybernetica-datasmith"):
		return {"applies": false}
	var has_kastelan := false
	for unit: Dictionary in _units(state, squad, false):
		if _has_keyword(unit, "KASTELAN ROBOTS") or _has_keyword(unit, "KASTELAN ROBOT"):
			has_kastelan = true
			break
	if has_kastelan:
		return {"applies": false}
	return {"applies": true, "loses": ["VEHICLE"], "gains": ["INFANTRY"]}

static func attached_unit_applies(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	if not state.get("squads", {}).has(squad):
		return false
	if not bool(state.squads[squad].get("attached", false)):
		return false
	for unit: Dictionary in _units(state, squad, true):
		if _slug(unit) in ATTACHED_UNIT_SLUGS:
			return true
	return false

static func supreme_commander_required(state: Dictionary, owner: int) -> bool:
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("owner", -2)) != owner or int(unit.get("wounds", 0)) <= 0:
			continue
		if _slug(unit) in ["belisarius-cawl", "thulia-ghuld"]:
			return true
	return false

static func supreme_commander_error(state: Dictionary, owner: int) -> String:
	var present: Array[String] = []
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("owner", -2)) != owner or int(unit.get("wounds", 0)) <= 0:
			continue
		var slug := _slug(unit)
		if slug in ["belisarius-cawl", "thulia-ghuld"] and slug not in present:
			present.append(slug)
	if present.size() > 1:
		return "Supreme Commander: only one of Belisarius Cawl or Thulia Ghuld can be in an army."
	if present.size() == 1:
		return "Supreme Commander: %s must be your Warlord." % present[0]
	return ""

# ---------------------------------------------------------------------------
# Round / turn lifecycle
# ---------------------------------------------------------------------------

static func start_battle_round(state: Dictionary) -> void:
	if not enabled(state):
		return
	ensure_state(state)
	state[STATE_KEY].canticles = {}
	state[STATE_KEY].icon_of_war = {}
	state[STATE_KEY].machine_vengeance = {}
	state[STATE_KEY].divine_work = {}
	state[STATE_KEY].omnissiah_blessing = {}

static func end_turn(state: Dictionary) -> void:
	if not enabled(state):
		return
	ensure_state(state)
	state[STATE_KEY].fire_support_marks = {}
	state[STATE_KEY].divine_work = {}
