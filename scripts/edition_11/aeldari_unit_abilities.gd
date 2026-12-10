extends RefCounted
## Aeldari datasheet unit abilities (Wahapedia 11e snapshot 20261031T053336Z).
##
## Bounded Track A layer for the 74 standard Aeldari datasheets in
## data/edition_11/aeldari_reference_profiles.json. Every non-Core, non-Faction
## datasheet ability is either wired to a hook consumed by faction_registry.gd or
## exposed as an explicit helper owned by the interactive flow that knows its
## timing and windows. Battle Focus tokens and Agile Manoeuvres are read from
## state.aeldari only; aeldari_rules.gd is deliberately not preloaded to keep the
## rules-module dependency graph acyclic (tests/test_architecture.py).
##
## The helpers do not claim full army legality or mission certification. Visibility
## dependent selections (Doom/Guide/Misfortune/Spirit Mark) check range only and
## leave line-of-sight to the calling flow, and datasheet wargear abilities are
## granted only when the owning model records that wargear.
##
## Where the engine has no hook yet (Fights First ordering, Advance-roll override,
## vertical-distance-free moves, critical-hit thresholds, Damage halving, Pile-in
## distance, stratagem/charge windows), the exact rule is exposed as a named helper
## that the owning flow calls instead of a guessed approximation. Capability
## admission for the slugs below also depends on matching entries in
## data/edition_11/capability_registry.json; Capabilities.admit is a no-op until
## those registry entries exist.
const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const Objectives = preload("res://scripts/edition_11/objectives.gd")

const ID := "aeldari-11e-datasheet-abilities-v1"
const DEFINITION_PREFIX := "40kdc:11e:aeldari:"

const MARK_KEYS: Array[String] = [
	"doom", "guide", "misfortune", "spirit_mark", "target_acquisition",
	"crystalline_targeting", "whispering_web", "fury_of_the_void", "fire_support",
	"herald_of_ynnead", "face_of_death", "hallucinogen", "suppressed", "pinned",
	"snared", "ensnared",
]

const ACTIVE_KEYS: Array[String] = [
	"fated_hero", "dance_of_death", "cruel_amusement", "hand_of_asuryan", "blitz",
	"flickerjump", "cry_of_the_wind", "crystal_matrix", "tactical_acumen",
	"disembarked", "vibro_targets", "piratical_raiders", "shadow_field",
]

const FATED_HERO_KEYWORDS: Array[String] = ["INFANTRY", "MONSTER", "MOUNTED", "VEHICLE"]

const DANCE_OF_DEATH_MODES: Array[String] = [
	"heroes-prowess", "villains-doom", "tricksters-grace",
]

const CRUEL_AMUSEMENT_MODES: Array[String] = ["ignores-cover", "precision", "sustained-hits-3"]

const ASPECT_SHRINE_SLUGS: Array[String] = [
	"dire-avengers", "howling-banshees", "striking-scorpions", "fire-dragons",
	"swooping-hawks", "warp-spiders", "dark-reapers",
]

# ---------------------------------------------------------------------------
# Shared lookups
# ---------------------------------------------------------------------------

static func enabled(state: Dictionary) -> bool:
	return bool(state.get("aeldari", {}).get("enabled", false))

static func ensure_state(state: Dictionary) -> void:
	if not state.has("aeldari") or not state.aeldari is Dictionary:
		state["aeldari"] = {
			"enabled": true,
			"detachments": {1: "warhost", 2: "warhost"},
			"tokens": {},
			"manoeuvres": {},
		}
	var bucket: Dictionary = state.aeldari
	for key: String in ["tokens", "manoeuvres", "marks", "active", "used_once"]:
		if not bucket.has(key) or not bucket[key] is Dictionary:
			bucket[key] = {}
	for key: String in MARK_KEYS:
		var marks: Dictionary = bucket.marks
		if not marks.has(key) or not marks[key] is Dictionary:
			marks[key] = {}
	for key: String in ACTIVE_KEYS:
		var active: Dictionary = bucket.active
		if not active.has(key) or not active[key] is Dictionary:
			active[key] = {}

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

static func _model_ids(state: Dictionary, squad: int) -> Array[int]:
	var result: Array[int] = []
	for unit_key: Variant in state.get("units", {}):
		if int(state.units[unit_key].get("squad", -1)) == squad:
			result.append(int(unit_key))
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
	# An attached leader keeps its "while leading" abilities even after the last bodyguard model is destroyed.
	if bool(record.get("attached", false)):
		return has_source
	return has_source and has_bodyguard

static func _starting_strength(state: Dictionary, squad: int) -> int:
	var all_units := _units(state, squad, false)
	var record := int(state.get("squads", {}).get(squad, {}).get("starting_strength", all_units.size()))
	return maxi(all_units.size(), record)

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

static func _engaged_with_enemy(state: Dictionary, squad: int) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		for other: Dictionary in state.get("units", {}).values():
			if int(other.get("owner", -2)) == int(unit.get("owner", -3)):
				continue
			if int(other.get("wounds", 0)) <= 0:
				continue
			if Geometry.within_engagement(unit, other):
				return true
	return false

static func _aeldari_model(unit: Dictionary) -> bool:
	if str(unit.get("definition_id", "")).begins_with(DEFINITION_PREFIX):
		return true
	var kws := _keywords(unit)
	return "AELDARI" in kws or "ASURYANI" in kws or "YNNARI" in kws

static func _aeldari_squad(state: Dictionary, squad: int) -> bool:
	for unit: Dictionary in _units(state, squad, false):
		if _aeldari_model(unit):
			return true
	return false

static func _psyker_within(_state: Dictionary, source: Dictionary, target: Dictionary, maximum: float) -> bool:
	if int(source.get("wounds", 0)) <= 0 or not _has_keyword(source, "PSYKER") or not _aeldari_model(source):
		return false
	return Geometry.edge(source, target) <= maximum + 0.001

static func _friendly_psyker_within(state: Dictionary, squad: int, maximum: float) -> bool:
	var owner := _owner(state, squad)
	if owner < 0:
		return false
	for unit_key: Variant in state.get("units", {}):
		var source: Dictionary = state.units[unit_key]
		if int(source.get("owner", -2)) != owner:
			continue
		for member: Dictionary in _units(state, squad, true):
			if _psyker_within(state, source, member, maximum):
				return true
	return false

static func _friendly_psyker_within_model(state: Dictionary, model_id: int, maximum: float) -> bool:
	if not state.get("units", {}).has(model_id):
		return false
	var model: Dictionary = state.units[model_id]
	var owner := int(model.get("owner", -1))
	for unit_key: Variant in state.get("units", {}):
		var source: Dictionary = state.units[unit_key]
		if int(unit_key) == model_id or int(source.get("owner", -2)) != owner:
			continue
		if _psyker_within(state, source, model, maximum):
			return true
	return false

static func _other_psyker_models_within(state: Dictionary, model_id: int, maximum: float) -> int:
	if not state.get("units", {}).has(model_id):
		return 0
	var model: Dictionary = state.units[model_id]
	var owner := int(model.get("owner", -1))
	var count := 0
	for unit_key: Variant in state.get("units", {}):
		if int(unit_key) == model_id:
			continue
		var source: Dictionary = state.units[unit_key]
		if int(source.get("owner", -2)) != owner:
			continue
		if _psyker_within(state, source, model, maximum):
			count += 1
	return count

static func _near_objective(state: Dictionary, squad: int, controller: int = -1) -> bool:
	for objective: Variant in state.get("mission", {}).get("objectives", []):
		if not objective is Dictionary or not objective.has("kind"):
			continue
		if controller >= 0 and int(objective.get("controller", -1)) != controller:
			continue
		for unit: Dictionary in _units(state, squad, true):
			if Objectives.in_range(unit, objective):
				return true
	return false

static func _wargear_key(value: String) -> String:
	var text := value.replace("’", "'").replace("'", "").strip_edges().to_lower()
	text = text.replace("_", "-").replace(" ", "-")
	while text.contains("--"):
		text = text.replace("--", "-")
	return text

static func has_wargear(unit: Dictionary, wargear_id: String) -> bool:
	var wanted := _wargear_key(wargear_id)
	for field: String in ["wargear", "aeldari_wargear"]:
		var list: Variant = unit.get(field, [])
		if list is Array:
			for item: Variant in list:
				if _wargear_key(str(item)) == wanted:
					return true
	for field: String in ["ae_loadout", "ae_primary", "ae_secondary", "ae_extra"]:
		if _wargear_key(str(unit.get(field, ""))) == wanted:
			return true
	return bool(unit.get("aeldari_" + wanted.replace("-", "_"), false))

static func _squad_has_wargear(state: Dictionary, squad: int, wargear_id: String) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		if has_wargear(unit, wargear_id):
			return true
	return false

static func _profile_name(profile: Dictionary) -> String:
	return str(profile.get("name", profile.get("id", ""))).to_lower()

static func _within_half_range(state: Dictionary, squad: int, target_squad: int, profile: Dictionary) -> bool:
	var range_inches := float(profile.get("range_inches", 0.0))
	if range_inches <= 0.0:
		return false
	return _within_range(state, squad, target_squad, range_inches / 2.0)

static func _turn(state: Dictionary) -> int:
	return int(state.get("turn", 0))

static func _round(state: Dictionary) -> int:
	return int(state.get("battle_round", 1))

static func _phase(state: Dictionary) -> String:
	return str(state.get("phase", ""))

static func _phase_key(state: Dictionary) -> String:
	return "%d:%s" % [_turn(state), _phase(state)]

# ---------------------------------------------------------------------------
# Mark / active bookkeeping
# ---------------------------------------------------------------------------

static func _marks(state: Dictionary, key: String) -> Dictionary:
	ensure_state(state)
	var marks: Dictionary = state.aeldari.marks
	if not marks.has(key) or not marks[key] is Dictionary:
		marks[key] = {}
	return marks[key]

static func _active(state: Dictionary, key: String) -> Dictionary:
	ensure_state(state)
	var active: Dictionary = state.aeldari.active
	if not active.has(key) or not active[key] is Dictionary:
		active[key] = {}
	return active[key]

static func _record(state: Dictionary, key: String, squad: int) -> Dictionary:
	var record: Variant = _marks(state, key).get(squad, {})
	return record if record is Dictionary else {}

static func _set_mark(state: Dictionary, key: String, target_squad: int, extra: Dictionary = {}) -> void:
	ensure_state(state)
	var record := {
		"turn": _turn(state),
		"round": _round(state),
		"phase_key": _phase_key(state),
		"target_owner": _owner(state, target_squad),
	}
	for extra_key: Variant in extra:
		record[extra_key] = extra[extra_key]
	_marks(state, key)[target_squad] = record

static func _mark_for_phase(state: Dictionary, key: String, target_squad: int) -> bool:
	var record := _record(state, key, target_squad)
	return not record.is_empty() and str(record.get("phase_key", "")) == _phase_key(state)

static func _mark_for_turn(state: Dictionary, key: String, target_squad: int, span: int = 0) -> bool:
	var record := _record(state, key, target_squad)
	if record.is_empty():
		return false
	var marked := int(record.get("turn", -99))
	return _turn(state) >= marked and _turn(state) <= marked + span

static func _active_for_turn(state: Dictionary, key: String, squad: int, span: int = 0) -> bool:
	var record: Variant = _active(state, key).get(squad, {})
	if not record is Dictionary:
		return false
	var marked := int(record.get("turn", -99))
	if marked < 0:
		return false
	return _turn(state) >= marked and _turn(state) <= marked + span

static func _used_once(state: Dictionary, key: String) -> bool:
	return int(state.get("aeldari", {}).get("used_once", {}).get(key, 0)) > 0

static func _consume_once(state: Dictionary, key: String) -> bool:
	ensure_state(state)
	if _used_once(state, key):
		return false
	state.aeldari.used_once[key] = 1
	return true

static func _count_mark_for_phase(state: Dictionary, key: String) -> int:
	var count := 0
	for target: Variant in _marks(state, key):
		if _mark_for_phase(state, key, int(target)):
			count += 1
	return count

# ---------------------------------------------------------------------------
# Combat hooks (consumed by faction_registry.gd)
# ---------------------------------------------------------------------------

static func hit_bonus(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool) -> int:
	if not enabled(state):
		return 0
	var modifier := 0
	# Guide: friendly AELDARI attacks against the marked enemy add 1 to the Hit roll.
	var guide := _record(state, "guide", target_squad)
	if not guide.is_empty() and _mark_for_turn(state, "guide", target_squad, 1):
		if _aeldari_squad(state, squad) and int(guide.get("source_owner", -1)) == _owner(state, squad):
			modifier += 1
	# Psychic Guidance (Wraithguard/Wraithblades): +1 Hit within 12" of a friendly Aeldari Psyker.
	if _squad_has_slug(state, squad, "wraithguard") or _squad_has_slug(state, squad, "wraithblades"):
		if _friendly_psyker_within(state, squad, 12.0):
			modifier += 1
	# Skyhunter (Crimson Hunter): ranged attacks against FLY add 1 to the Hit roll.
	if not melee and state.get("units", {}).has(model):
		if _slug(state.units[model]) == "crimson-hunter" and _squad_has_keyword(state, target_squad, "FLY"):
			modifier += 1
	# Piratical Hero (Prince Yriel leading): attacks add 1 to the Hit roll.
	if _leading(state, squad, "prince-yriel"):
		modifier += 1
	# Harassment Fire: a suppressed unit subtracts 1 from its own Hit rolls.
	if _mark_for_turn(state, "suppressed", squad, 1):
		modifier -= 1
	return modifier

static func defender_hit_modifier(state: Dictionary, target_squad: int, melee: bool) -> int:
	if not enabled(state):
		return 0
	var modifier := 0
	# Acrobatic Grace (Skyweavers): melee attacks that target this unit have -1 to Hit.
	if melee and _squad_has_slug(state, target_squad, "skyweavers"):
		modifier -= 1
	# Dance of Death - Trickster's Grace (Troupe): -1 to Hit against the unit.
	if _squad_has_slug(state, target_squad, "troupe") and dance_of_death_mode(state, target_squad) == "tricksters-grace":
		modifier -= 1
	return modifier

static func hit_reroll(state: Dictionary, squad: int, model: int, target_squad: int, _melee: bool, _weapon_keywords: Dictionary = {}) -> String:
	if not enabled(state) or not state.get("units", {}).has(model):
		return "none"
	var unit: Dictionary = state.units[model]
	var slug := _slug(unit)
	# Swift Demise (Windriders): re-roll Hit rolls of 1, or the roll against the closest target.
	if slug == "windriders":
		return "failed" if _is_closest_target(state, model, target_squad) else "ones"
	# Reavers of the Void (Corsair Voidreavers): re-roll Hit rolls of 1, or the roll near an objective.
	if slug == "corsair-voidreavers":
		return "failed" if _near_objective(state, target_squad) else "ones"
	# Cegorach's Favour (Troupe Master): melee Hit rolls of 1.
	if _melee and slug == "troupe-master":
		return "ones"
	# Fated Hero (Wraithlord): re-roll a Hit roll of 1 against the selected keyword.
	if slug == "wraithlord" and _fated_hero_matches(state, model, target_squad):
		return "ones"
	# Assured Destruction (Fire Dragons): re-roll Hit/Wound/Damage against MONSTER/VEHICLE.
	if not _melee and slug == "fire-dragons":
		if _squad_has_keyword(state, target_squad, "MONSTER") or _squad_has_keyword(state, target_squad, "VEHICLE"):
			return "failed"
	# Dance of Death - Hero's Prowess (Troupe): re-roll Hit rolls of 1.
	if _squad_has_slug(state, squad, "troupe") and dance_of_death_mode(state, squad) == "heroes-prowess":
		return "ones"
	return "none"

static func wound_reroll(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool) -> String:
	if not enabled(state):
		return "none"
	if melee and state.get("units", {}).has(model):
		# Storm of Silence (Jain Zar): re-roll the Wound roll against a CHARACTER unit.
		if _slug(state.units[model]) == "jain-zar" and _squad_has_keyword(state, target_squad, "CHARACTER"):
			return "failed"
	# Assured Destruction (Fire Dragons): ranged attacks against MONSTER/VEHICLE.
	if not melee and _squad_has_slug(state, squad, "fire-dragons"):
		if _squad_has_keyword(state, target_squad, "MONSTER") or _squad_has_keyword(state, target_squad, "VEHICLE"):
			return "failed"
	# Fire Support (Falcon): friendly models that disembarked from the Falcon this turn.
	if _mark_for_turn(state, "fire_support", target_squad, 1):
		if _disembarked_from(state, squad) == _record(state, "fire_support", target_squad).get("source_squad", -1):
			return "failed"
	# Overlord (Ynnari Archon leading): Wound rolls of 1, or the roll below Starting Strength.
	if _leading(state, squad, "ynnari-archon"):
		return "failed" if _below_starting_strength(state, squad) else "ones"
	# Herald of Ynnead: friendly Aeldari attacks against the selected enemy in the Fight phase.
	if _phase(state) == "fight" and _mark_for_turn(state, "herald_of_ynnead", target_squad, 0):
		if _aeldari_squad(state, squad):
			return "ones"
	# Fated Hero (Wraithlord).
	if state.get("units", {}).has(model) and _slug(state.units[model]) == "wraithlord":
		if _fated_hero_matches(state, model, target_squad):
			return "ones"
	return "none"

static func attacker_wound_modifier(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool) -> int:
	if not enabled(state):
		return 0
	var modifier := 0
	# Doom: friendly AELDARI attacks against the marked enemy add 1 to the Wound roll.
	var doom := _record(state, "doom", target_squad)
	if not doom.is_empty() and _mark_for_turn(state, "doom", target_squad, 1):
		if _aeldari_squad(state, squad) and int(doom.get("source_owner", -1)) == _owner(state, squad):
			modifier += 1
	# Misfortune: the marked enemy's attacks subtract 1 from the Wound roll.
	if _mark_for_turn(state, "misfortune", squad, 1):
		modifier -= 1
	# Dance of Death - Villain's Doom (Troupe): attacks add 1 to the Wound roll.
	if _squad_has_slug(state, squad, "troupe") and dance_of_death_mode(state, squad) == "villains-doom":
		modifier += 1
	# Cegorach's Favour (Troupe Master): melee attacks add 1 to the Wound roll.
	if melee and state.get("units", {}).has(model) and _slug(state.units[model]) == "troupe-master":
		modifier += 1
	# Skyhunter (Crimson Hunter): ranged attacks against FLY add 1 to the Wound roll.
	if not melee and state.get("units", {}).has(model):
		if _slug(state.units[model]) == "crimson-hunter" and _squad_has_keyword(state, target_squad, "FLY"):
			modifier += 1
	return modifier

static func defender_wound_modifier(state: Dictionary, target_squad: int, strength: int, toughness: int, melee: bool) -> int:
	if not enabled(state):
		return 0
	# Protect (Warlock Conclave led by a Farseer): subtract 1 from the Wound roll.
	if _squad_has_slug(state, target_squad, "warlock-conclave") and _leading(state, target_squad, "farseer"):
		return -1
	# Wave Serpent Shield: ranged attacks with Strength greater than Toughness subtract 1.
	if not melee and _squad_has_slug(state, target_squad, "wave-serpent") and strength > toughness:
		return -1
	return 0

static func free_damage_reroll(state: Dictionary, model: int, target_squad: int, melee: bool) -> bool:
	if not enabled(state) or melee or not state.get("units", {}).has(model):
		return false
	# Assured Destruction (Fire Dragons): re-roll the Damage roll against MONSTER/VEHICLE.
	if _slug(state.units[model]) != "fire-dragons":
		return false
	return _squad_has_keyword(state, target_squad, "MONSTER") or _squad_has_keyword(state, target_squad, "VEHICLE")

static func apply_weapon_bonuses(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool, profile: Dictionary) -> void:
	if not enabled(state):
		return
	if not profile.has("keywords") or not profile.keywords is Dictionary:
		profile["keywords"] = {}
	var keywords: Dictionary = profile["keywords"]
	var weapon_name := _profile_name(profile)
	# Burning Lance (Fuegan leading): add 6" to the Range of Melta weapons.
	if not melee and _leading(state, squad, "fuegan") and int(keywords.get("melta", 0)) > 0:
		profile["range_inches"] = float(profile.get("range_inches", 0.0)) + 6.0
	# Bladestorm (Dire Avengers): ranged weapons have Sustained Hits 1 within half range.
	if not melee and _squad_has_slug(state, squad, "dire-avengers"):
		if _within_half_range(state, squad, target_squad, profile):
			keywords["sustained-hits"] = maxi(1, int(keywords.get("sustained-hits", 0)))
	# Runes of Battle (Warlock Skyrunners): weapons have Ignores Cover.
	if _squad_has_slug(state, squad, "warlock-skyrunners"):
		keywords["ignores-cover"] = true
	# Faolchú: ranged weapons of the bearer's unit have Ignores Cover.
	if not melee and _squad_has_slug(state, squad, "corsair-voidscarred"):
		if _squad_has_wargear(state, squad, "faolchú") or _squad_has_wargear(state, squad, "faolchu"):
			keywords["ignores-cover"] = true
	# Storm of Blades (Ynnari Succubus leading): melee weapons have Sustained Hits 1.
	if melee and _leading(state, squad, "ynnari-succubus"):
		keywords["sustained-hits"] = maxi(1, int(keywords.get("sustained-hits", 0)))
	# Blade of the Clans (Clanblade): melee attacks have Sustained Hits 1.
	if melee and _squad_has_slug(state, squad, "clanblade"):
		keywords["sustained-hits"] = maxi(1, int(keywords.get("sustained-hits", 0)))
	# Piratical Hero (Prince Yriel leading): attacks have Sustained Hits 1.
	if _leading(state, squad, "prince-yriel"):
		keywords["sustained-hits"] = maxi(1, int(keywords.get("sustained-hits", 0)))
	# Piratical Raiders (Corsair Voidscarred): Lethal Hits and Precision against the selected unit.
	if _squad_has_slug(state, squad, "corsair-voidscarred"):
		var chosen := int(_active(state, "piratical_raiders").get(squad, -1))
		if chosen == target_squad:
			keywords["lethal-hits"] = true
			keywords["precision"] = true
	# Grav-talon: the bearer's melee weapons have Lance.
	if melee and _squad_has_slug(state, squad, "ynnari-reavers"):
		if _squad_has_wargear(state, squad, "grav-talon"):
			keywords["lance"] = true
	# Spirit Mark: marked Wraith Construct weapons have Sustained Hits 1 against the selected enemy.
	var spirit := _record(state, "spirit_mark", target_squad)
	if not spirit.is_empty() and _mark_for_turn(state, "spirit_mark", target_squad, 1):
		if int(spirit.get("source_squad", -1)) == squad:
			keywords["sustained-hits"] = maxi(1, int(keywords.get("sustained-hits", 0)))
	# Fury of the Void: attacks against a riven unit add 1 to Strength.
	if _mark_for_turn(state, "fury_of_the_void", target_squad, 0) and _aeldari_squad(state, squad):
		profile["strength"] = int(profile.get("strength", 0)) + 1
	# Psychic Communion: Destructor attacks gain +1 A/S per other friendly Aeldari Psyker within 6".
	if "destructor" in weapon_name and state.get("units", {}).has(model):
		var psykers := mini(2, _other_psyker_models_within(state, model, 6.0))
		if psykers > 0:
			if profile.get("attacks") is int:
				profile["attacks"] = int(profile.get("attacks", 1)) + psykers
			profile["strength"] = int(profile.get("strength", 0)) + psykers
	# Cruel Amusement (Death Jester): selected keyword on the shrieker cannon for the phase.
	if _squad_has_slug(state, squad, "death-jester") and "shrieker" in weapon_name:
		var amusement := str(_active(state, "cruel_amusement").get(squad, ""))
		if _phase(state) == "shooting":
			if amusement == "ignores-cover":
				keywords["ignores-cover"] = true
			elif amusement == "precision":
				keywords["precision"] = true
			elif amusement == "sustained-hits-3":
				keywords["sustained-hits"] = maxi(3, int(keywords.get("sustained-hits", 0)))
	# Hand of Asuryan (Asurmen): Bloody Twins Damage 3, Anti-Infantry 5+, Devastating Wounds.
	if _squad_has_slug(state, squad, "asurmen") and "bloody twins" in weapon_name:
		if _active(state, "hand_of_asuryan").get(squad, false):
			profile["damage"] = 3
			keywords["anti-infantry"] = 5
			keywords["devastating-wounds"] = true
	# Blitz (Solitaire): add 3 to the Attacks of its weapons.
	if _squad_has_slug(state, squad, "solitaire") and _blitz_active(state, squad):
		if profile.get("attacks") is int:
			profile["attacks"] = int(profile.get("attacks", 1)) + 3
	# Sonic Destruction: Vibro Cannon attacks gain +1 S/AP/D per other platform targeting the unit.
	if "vibro cannon" in weapon_name:
		var others := vibro_cannon_others(state, squad, target_squad)
		if others > 0:
			profile["strength"] = int(profile.get("strength", 0)) + others
			profile["ap"] = int(profile.get("ap", 0)) - others
			if profile.get("damage") is int:
				profile["damage"] = int(profile.get("damage", 1)) + others
	# Psychic Guidance (Wraithlord): improve BS/WS by 1 within 12" of a friendly Aeldari Psyker.
	if state.get("units", {}).has(model) and _slug(state.units[model]) == "wraithlord":
		if _friendly_psyker_within_model(state, model, 12.0):
			profile["skill"] = maxi(2, int(profile.get("skill", 3)) - 1)
	profile["keywords"] = keywords

static func damage_reduction(state: Dictionary, model_id: int, _damage_kind: String) -> int:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return 0
	# Scattershield: subtract 1 from the Damage of attacks allocated to the bearer.
	if has_wargear(state.units[model_id], "scattershield"):
		return 1
	return 0

static func invulnerable_save_override(state: Dictionary, unit: Dictionary, _melee: bool) -> int:
	if not enabled(state):
		return 0
	var best := 0
	# Shimmershield / Forceshield / Mistshield: the bearer has a 4+ invulnerable save.
	for wargear: String in ["shimmershield", "forceshield", "mistshield"]:
		if has_wargear(unit, wargear):
			best = 4 if best == 0 else mini(best, 4)
	# Serpent Shield: models in the bearer's unit have a 5+ invulnerable save.
	if has_wargear(unit, "serpent-shield"):
		best = 5 if best == 0 else mini(best, 5)
	return best

static func feels_no_pain_for_unit(state: Dictionary, unit: Dictionary) -> Array:
	var result: Array = []
	if not enabled(state):
		return result
	# Yvraine's Champion (The Visarch leading): other attached Character models have FNP 4+.
	var squad := int(unit.get("squad", -1))
	if _leading(state, squad, "the-visarch"):
		if _has_keyword(unit, "CHARACTER") and _slug(unit) != "the-visarch":
			if str(unit.get("attachment_role", "")) in ["leader", "support"]:
				result.append({"target": 4, "against": "any"})
	return result

static func unit_has_stealth(state: Dictionary, target_squad: int) -> bool:
	if not enabled(state):
		return false
	# Acrobatic Grace (Skyweavers).
	if _squad_has_slug(state, target_squad, "skyweavers"):
		return true
	# Hallucinogen Grenades: selected Aeldari Infantry unit has Stealth until end of phase.
	var record := _record(state, "hallucinogen", target_squad)
	return not record.is_empty() and _mark_for_phase(state, "hallucinogen", target_squad)

static func ignores_cover(state: Dictionary, squad: int, target_squad: int, melee: bool) -> bool:
	if not enabled(state) or melee:
		return false
	# Target Acquisition (Shroud Runners): the marked enemy cannot have Benefit of Cover.
	if _mark_for_phase(state, "target_acquisition", target_squad):
		return _aeldari_squad(state, squad)
	return false

static func ignores_bs_modifiers(state: Dictionary, squad: int, melee: bool) -> bool:
	if not enabled(state) or melee:
		return false
	# Inescapable Accuracy (Dark Reapers): ignore BS and Hit roll modifiers.
	return _squad_has_slug(state, squad, "dark-reapers")

static func ignores_hit_roll_modifiers(state: Dictionary, squad: int, melee: bool) -> bool:
	if not enabled(state) or melee:
		return false
	# Inescapable Accuracy (Dark Reapers): ignore Hit roll modifiers.
	return _squad_has_slug(state, squad, "dark-reapers")

static func target_blocked(state: Dictionary, squad: int, target_squad: int, melee: bool, phase: String) -> bool:
	if not enabled(state) or melee or phase != "shooting":
		return false
	# Fog of Dreams (Shadowseer leading): only targetable within 18".
	if _leading(state, target_squad, "shadowseer"):
		return not _within_range(state, squad, target_squad, 18.0)
	# Polychromatic Camouflage (Voidweaver): only targetable within 18".
	if _squad_has_slug(state, target_squad, "voidweaver"):
		return not _within_range(state, squad, target_squad, 18.0)
	return false

static func defender_ap_adjustment(state: Dictionary, target_squad: int, ap: int) -> int:
	if not enabled(state):
		return ap
	# Crystalline Targeting: improve the AP of friendly Aeldari attacks against the marked unit.
	if _mark_for_phase(state, "crystalline_targeting", target_squad):
		return ap - 1
	return ap

static func stratagem_cp_discount(state: Dictionary, player: int, squad: int, _stratagem_id: String = "") -> int:
	if not enabled(state):
		return 0
	var key := "command-discount:%d:%d" % [player, _round(state)]
	if _used_once(state, key):
		return 0
	# Path of Command / Reborn Mastermind: one model with this ability, once per battle round.
	for unit: Dictionary in _units(state, squad, true):
		if _slug(unit) in ["autarch", "autarch-wayleaper", "ynnari-archon"]:
			return 1
	return 0

static func consume_stratagem_cp_discount(state: Dictionary, player: int, _squad: int, _stratagem_id: String = "") -> void:
	if not enabled(state):
		return
	state.aeldari.used_once["command-discount:%d:%d" % [player, _round(state)]] = 1

# ---------------------------------------------------------------------------
# Movement and charge hooks
# ---------------------------------------------------------------------------

static func charge_modifier(state: Dictionary, squad: int) -> int:
	if not enabled(state):
		return 0
	var modifier := 0
	# The Bloody-Handed: friendly AELDARI units within 6" add 1 to Charge rolls.
	if _aeldari_squad(state, squad) and _within_aura(state, squad, "avatar-of-khaine", 6.0):
		modifier += 1
	# Monofilament Web: a pinned unit subtracts 2 from Charge rolls.
	if _mark_for_turn(state, "pinned", squad, 1):
		modifier -= 2
	return modifier

static func advance_bonus(state: Dictionary, squad: int) -> int:
	if not enabled(state):
		return 0
	# The Bloody-Handed: friendly AELDARI units within 6" add 1 to Advance rolls.
	return 1 if _aeldari_squad(state, squad) and _within_aura(state, squad, "avatar-of-khaine", 6.0) else 0

static func advance_roll_override(state: Dictionary, squad: int) -> int:
	if not enabled(state):
		return 0
	# Whirling Death (Jain Zar leading): Advance roll is an automatic 6.
	if _leading(state, squad, "jain-zar"):
		return 6
	# Aethersails (Ynnari Raider): Advance roll is an automatic 6.
	if _squad_has_slug(state, squad, "ynnari-raider"):
		return 6
	return 0

static func can_reroll_advance(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Superlative Strategist (Autarch leading): re-roll Advance rolls.
	return _leading(state, squad, "autarch")

static func charge_blocked(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Tactical Acumen: the unit is not eligible to declare a charge until the end of the turn.
	if _active_for_turn(state, "tactical_acumen", squad):
		return true
	# Flickerjump: not eligible to declare a charge, unless Empyric Ambush applies.
	if _active_for_turn(state, "flickerjump", squad) and not _leading(state, squad, "lhykhis"):
		return true
	return false

static func charge_after_advance(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Acrobatic (Howling Banshees).
	if _squad_has_slug(state, squad, "howling-banshees"):
		return true
	# Blur of Movement (Solitaire).
	if _squad_has_slug(state, squad, "solitaire"):
		return true
	# Empyric Ambush (Lhykhis leading): may charge after using Flickerjump.
	if _leading(state, squad, "lhykhis") and _active_for_turn(state, "flickerjump", squad):
		return true
	return false

static func charge_after_fallback(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Acrobatic (Howling Banshees) and On the Hunt (Dragon Knights).
	return _squad_has_slug(state, squad, "howling-banshees") or _squad_has_slug(state, squad, "dragon-knights")

static func shoot_after_fallback(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# War Construct (Wraithguard) and On the Hunt (Dragon Knights).
	return _squad_has_slug(state, squad, "wraithguard") or _squad_has_slug(state, squad, "dragon-knights")

static func move_bonus(state: Dictionary, squad: int) -> float:
	if not enabled(state):
		return 0.0
	var bonus := 0.0
	# Flickerjump: models have a Move characteristic of 24".
	if _active_for_turn(state, "flickerjump", squad):
		var current := 0.0
		for unit: Dictionary in _units(state, squad, true):
			current = maxf(current, float(unit.get("movement", 0)))
		bonus = maxf(bonus, 24.0 - current)
	# Blitz (Solitaire): add the rolled 2D6" to the Move characteristic.
	var blitz: Variant = _active(state, "blitz").get(squad, {})
	if blitz is Dictionary and int(blitz.get("turn", -1)) == _turn(state):
		bonus += float(blitz.get("distance", 0))
	return bonus

static func move_penalty(state: Dictionary, squad: int) -> float:
	if not enabled(state):
		return 0.0
	# A snared or ensnared unit has -2" Move; ensnared units cannot be pinned.
	if _mark_for_turn(state, "ensnared", squad, 1) or _mark_for_turn(state, "snared", squad, 1):
		return -2.0
	# Monofilament Web: a pinned unit has -2" Move.
	if _mark_for_turn(state, "pinned", squad, 1):
		return -2.0
	return 0.0

static func ignores_vertical_distance(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Whirling Death (Jain Zar leading) and Extreme Mobility (Shining Spears).
	if _leading(state, squad, "jain-zar") or _squad_has_slug(state, squad, "shining-spears"):
		return true
	# Flip Belt (Troupe Master, Shadowseer, Troupe, Death Jester, Solitaire).
	for unit: Dictionary in _units(state, squad, true):
		if has_wargear(unit, "flip-belt"):
			return true
	return false

static func fights_first(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Aspect Training (Autarch leading Howling Banshees) and Way of the Blade (The Visarch leading).
	if _leading(state, squad, "autarch") and _squad_has_slug(state, squad, "howling-banshees"):
		return true
	if _leading(state, squad, "the-visarch"):
		return true
	# Empowered by Death (Ynnari Succubus leading, below Starting Strength).
	if _leading(state, squad, "ynnari-succubus") and _below_starting_strength(state, squad):
		return true
	return false

static func pile_in_distance(state: Dictionary, squad: int) -> float:
	if not enabled(state):
		return 3.0
	# Choreographer of War (Troupe Master leading): Pile-in and Consolidation moves of up to 6".
	return 6.0 if _leading(state, squad, "troupe-master") else 3.0

static func consolidation_ignores_closest(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Choreographer of War: need only end as close as possible to the closest enemy unit.
	return _leading(state, squad, "troupe-master")

static func aspect_training_fights_first(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Aspect Training (Autarch leading Howling Banshees): this model has Fights First.
	return _leading(state, squad, "autarch") and _squad_has_slug(state, squad, "howling-banshees")

static func aspect_training_infiltrators(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Aspect Training (Autarch leading Striking Scorpions).
	return _leading(state, squad, "autarch") and _squad_has_slug(state, squad, "striking-scorpions")

static func aspect_training_scout_distance(state: Dictionary, squad: int) -> float:
	if not enabled(state):
		return 0.0
	# Aspect Training: Scouts 7" while leading Striking Scorpions.
	return 7.0 if _leading(state, squad, "autarch") and _squad_has_slug(state, squad, "striking-scorpions") else 0.0

static func aspect_training_stealth(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Aspect Training: Stealth while leading Striking Scorpions.
	return _leading(state, squad, "autarch") and _squad_has_slug(state, squad, "striking-scorpions")

static func _is_crewed_platform(unit: Dictionary) -> bool:
	var role := str(unit.get("model_role", unit.get("model_name", ""))).to_lower()
	if "platform" in role:
		return true
	return _slug(unit) in ["heavy-weapon-platform", "serpents-scale-platform", "serpent-s-scale-platform"]

static func crewed_platform_models_destroyed(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Crewed Platform: the platform is removed when the last crew model is destroyed.
	var has_crew := false
	var crew_alive := false
	var has_platform := false
	for unit: Dictionary in _units(state, squad, false):
		if _is_crewed_platform(unit):
			has_platform = true
			continue
		has_crew = true
		if int(unit.get("wounds", 0)) > 0:
			crew_alive = true
	return has_platform and has_crew and not crew_alive

static func destroy_crewed_platforms(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not crewed_platform_models_destroyed(state, squad):
		return {"error": "Crewed Platform requires the last crew model to be destroyed."}
	var destroyed: Array[int] = []
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("squad", -1)) != squad or int(unit.get("wounds", 0)) <= 0:
			continue
		if not _is_crewed_platform(unit):
			continue
		unit.wounds = 0
		destroyed.append(int(unit_key))
	return {"ok": true, "destroyed": destroyed}

static func ethereal_form_heal(state: Dictionary, squad: int, d3_amount: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "the-yncarne"):
		return {"error": "Ethereal Form requires The Yncarne."}
	var healed := 0
	for unit: Dictionary in _units(state, squad, true):
		var maximum := int(unit.get("max_wounds", unit.get("wounds", 0)))
		var missing := maximum - int(unit.get("wounds", 0))
		if missing <= 0:
			continue
		var delta := mini(clampi(d3_amount, 1, 3), missing)
		unit.wounds = int(unit.get("wounds", 0)) + delta
		healed += delta
		break
	return {"ok": true, "healed": healed}

static func inevitable_death_available(state: Dictionary, squad: int, destroyed_squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "the-yncarne"):
		return false
	if destroyed_squad == squad or _owner(state, squad) != _owner(state, destroyed_squad):
		return false
	if _units(state, destroyed_squad, true).size() > 0:
		return false
	return not _used_once(state, "inevitable-death:%d:%d" % [squad, _round(state)])

static func activate_inevitable_death(state: Dictionary, squad: int, destroyed_squad: int) -> Dictionary:
	if not inevitable_death_available(state, squad, destroyed_squad):
		return {"error": "Inevitable Death is not available."}
	state.aeldari.used_once["inevitable-death:%d:%d" % [squad, _round(state)]] = 1
	return {"ok": true, "redeploy": true, "cannot_charge": false}

static func agile_reach_inches(state: Dictionary, squad: int) -> float:
	if not enabled(state):
		return 0.0
	# Agile Reach (Dragon Knights): unengaged models within 3" may target an engaged enemy.
	return 3.0 if _squad_has_slug(state, squad, "dragon-knights") else 0.0

static func leadership_override(state: Dictionary, squad: int, base_ld: int) -> int:
	if not enabled(state):
		return base_ld
	# Psychic Guidance: Leadership 6+ within 12" of a friendly Aeldari Psyker.
	if _squad_has_slug(state, squad, "wraithguard") or _squad_has_slug(state, squad, "wraithblades"):
		if _friendly_psyker_within(state, squad, 12.0):
			return mini(base_ld, 6)
	for model_id: int in _model_ids(state, squad):
		if _slug(state.units[model_id]) == "wraithlord":
			if _friendly_psyker_within_model(state, model_id, 12.0):
				return mini(base_ld, 6)
	return base_ld

# ---------------------------------------------------------------------------
# Command-phase abilities
# ---------------------------------------------------------------------------

static func diviner_of_futures_cp(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "eldrad-ulthran"):
		return {"error": "Diviner of Futures requires Eldrad Ulthran."}
	if _phase(state) != "command":
		return {"error": "Diviner of Futures is used at the start of your Command phase."}
	if _units(state, squad, true).is_empty():
		return {"error": "Eldrad Ulthran must be on the battlefield."}
	return {"ok": true, "cp": 1}

static func tears_of_isha(state: Dictionary, squad: int, d3_amount: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "spiritseer"):
		return {"error": "Tears of Isha requires a Spiritseer."}
	if _phase(state) != "command":
		return {"error": "Tears of Isha is used in your Command phase."}
	var wraith := _wraith_construct_squad_within(state, squad, 6.0, -1)
	if wraith < 0:
		return {"error": "Tears of Isha requires a friendly Wraith Construct unit within 6\"."}
	ensure_state(state)
	var key := "tears-of-isha:%d:%d" % [wraith, _turn(state)]
	if not _consume_once(state, key):
		return {"error": "Tears of Isha has already been used on that unit this turn."}
	if _return_unit_model(state, wraith):
		return {"ok": true, "returned": true, "healed": 0}
	var healed := _heal_wraith_construct(state, wraith, clampi(d3_amount, 1, 3))
	return {"ok": true, "returned": false, "healed": healed}

static func _return_unit_model(state: Dictionary, squad: int) -> bool:
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("squad", -1)) != squad or int(unit.get("wounds", 0)) > 0:
			continue
		unit.wounds = maxi(1, int(unit.get("max_wounds", 1)))
		return true
	return false

static func word_of_the_phoenix(state: Dictionary, squad: int, d6_roller: Callable, d3_roller: Callable) -> Dictionary:
	if not enabled(state) or not _leading(state, squad, "yvraine"):
		return {"error": "Word of the Phoenix requires Yvraine leading a unit."}
	if _phase(state) != "command":
		return {"error": "Word of the Phoenix is used in your Command phase."}
	var roll := int(d6_roller.call()) if d6_roller.is_valid() else 1
	if roll < 2:
		return {"ok": true, "returned": 0}
	var d3 := int(d3_roller.call()) if d3_roller.is_valid() else 1
	return {"ok": true, "returned": _return_bodyguards(state, squad, clampi(d3, 1, 3) + 1)}

static func stormblades_secure(state: Dictionary, squad: int, objective_index: int) -> Dictionary:
	# Stormblades (Storm Guardians): a controlled objective stays secured.
	if not enabled(state) or not _squad_has_slug(state, squad, "storm-guardians"):
		return {"error": "Stormblades requires Storm Guardians."}
	return _secure_sticky_objective(state, squad, objective_index)

static func sadistic_raiders_secure(state: Dictionary, squad: int, objective_index: int) -> Dictionary:
	# Sadistic Raiders (Ynnari Kabalite Warriors): a controlled objective stays secured.
	if not enabled(state) or not _squad_has_slug(state, squad, "ynnari-kabalite-warriors"):
		return {"error": "Sadistic Raiders requires Ynnari Kabalite Warriors."}
	return _secure_sticky_objective(state, squad, objective_index)

static func _secure_sticky_objective(state: Dictionary, squad: int, objective_index: int) -> Dictionary:
	if _phase(state) != "command":
		return {"error": "This ability is used at the end of your Command phase."}
	var objectives: Array = state.get("mission", {}).get("objectives", [])
	if objective_index < 0 or objective_index >= objectives.size():
		return {"error": "Unknown objective."}
	var owner := _owner(state, squad)
	if int(objectives[objective_index].get("controller", 0)) != owner:
		return {"error": "The unit must control the objective marker."}
	var error := Objectives.secure(state, objective_index, owner)
	if not error.is_empty():
		return {"error": error}
	return {"ok": true, "secured": owner}

static func _return_bodyguards(state: Dictionary, squad: int, count: int) -> int:
	var returned := 0
	for unit_key: Variant in state.get("units", {}):
		if returned >= count:
			break
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("squad", -1)) != squad or int(unit.get("wounds", 0)) > 0:
			continue
		if str(unit.get("attachment_role", "")) != "bodyguard":
			continue
		unit.wounds = maxi(1, int(unit.get("max_wounds", 1)))
		returned += 1
	return returned

static func _heal_wraith_construct(state: Dictionary, squad: int, amount: int) -> int:
	var healed := 0
	for unit: Dictionary in _units(state, squad, true):
		var maximum := int(unit.get("max_wounds", unit.get("wounds", 0)))
		var missing := maximum - int(unit.get("wounds", 0))
		if missing <= 0:
			continue
		var delta := mini(amount - healed, missing)
		unit.wounds = int(unit.get("wounds", 0)) + delta
		healed += delta
		if healed >= amount:
			break
	return healed

static func _wraith_construct_squad_within(state: Dictionary, squad: int, maximum: float, exclude: int) -> int:
	var owner := _owner(state, squad)
	for squad_key: Variant in state.get("squads", {}):
		var candidate := int(squad_key)
		if candidate == squad or candidate == exclude or _owner(state, candidate) != owner:
			continue
		var is_wraith := false
		for unit: Dictionary in _units(state, candidate, true):
			if "WRAITH CONSTRUCT" in _keywords(unit) or _slug(unit) in [
				"wraithguard", "wraithblades", "wraithlord", "wraithknight",
				"wraithknight-with-ghostglaive", "hemlock-wraithfighter",
			]:
				is_wraith = true
				break
		if not is_wraith:
			continue
		if _within_range(state, squad, candidate, maximum):
			return candidate
	return -1

# ---------------------------------------------------------------------------
# Movement-phase abilities
# ---------------------------------------------------------------------------

static func apply_doom(state: Dictionary, source_squad: int, target_squad: int) -> Dictionary:
	var is_seer := _squad_has_slug(state, source_squad, "farseer") or _squad_has_slug(state, source_squad, "eldrad-ulthran")
	if not enabled(state) or not is_seer:
		return {"error": "Doom requires a Farseer or Eldrad Ulthran."}
	if _phase(state) != "movement":
		return {"error": "Doom is used at the end of your Movement phase."}
	if not _within_range(state, source_squad, target_squad, 18.0):
		return {"error": "Doom requires an enemy unit within 18\"."}
	_set_mark(state, "doom", target_squad, {"source_owner": _owner(state, source_squad), "source_squad": source_squad})
	return {"ok": true, "target": target_squad}

static func apply_guide(state: Dictionary, source_squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, source_squad, "farseer"):
		return {"error": "Guide requires a Farseer."}
	if _phase(state) != "movement":
		return {"error": "Guide is used at the end of your Movement phase."}
	if not _within_range(state, source_squad, target_squad, 18.0):
		return {"error": "Guide requires an enemy unit within 18\"."}
	_set_mark(state, "guide", target_squad, {"source_owner": _owner(state, source_squad), "source_squad": source_squad})
	return {"ok": true, "target": target_squad}

static func apply_misfortune(state: Dictionary, source_squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, source_squad, "farseer-skyrunner"):
		return {"error": "Misfortune requires a Farseer Skyrunner."}
	if _phase(state) != "movement":
		return {"error": "Misfortune is used at the end of your Movement phase."}
	if not _within_range(state, source_squad, target_squad, 18.0):
		return {"error": "Misfortune requires an enemy unit within 18\"."}
	_set_mark(state, "misfortune", target_squad, {"source_owner": _owner(state, source_squad), "source_squad": source_squad})
	return {"ok": true, "target": target_squad}

static func apply_spirit_mark(state: Dictionary, source_squad: int, wraith_squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, source_squad, "spiritseer"):
		return {"error": "Spirit Mark requires a Spiritseer."}
	if _phase(state) != "movement":
		return {"error": "Spirit Mark is used in your Movement phase."}
	if not _within_range(state, source_squad, wraith_squad, 6.0):
		return {"error": "Spirit Mark requires a friendly Wraith Construct unit within 6\"."}
	if _squad_has_keyword(state, wraith_squad, "TITANIC"):
		return {"error": "Spirit Mark cannot select a TITANIC unit."}
	_set_mark(state, "spirit_mark", target_squad, {"source_squad": wraith_squad, "source_owner": _owner(state, source_squad)})
	return {"ok": true, "wraith_squad": wraith_squad, "target": target_squad}

static func activate_flickerjump(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "warp-spiders"):
		return {"error": "Flickerjump requires Warp Spiders."}
	if _phase(state) != "movement":
		return {"error": "Flickerjump is used in your Movement phase."}
	ensure_state(state)
	_active(state, "flickerjump")[squad] = {"turn": _turn(state)}
	return {"ok": true, "move": 24.0, "cannot_charge": not _leading(state, squad, "lhykhis")}

static func flickerjump_active(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _active_for_turn(state, "flickerjump", squad)

static func flickerjump_end_of_phase_mortal_wounds(state: Dictionary, squad: int, roller: Callable) -> Dictionary:
	if not flickerjump_active(state, squad):
		return {"error": "Flickerjump is not active."}
	var mortals := 0
	for _index: int in range(_units(state, squad, true).size()):
		if int(roller.call()) == 1:
			mortals += 1
	return {"ok": true, "mortal_wounds": mortals}

static func activate_blitz(state: Dictionary, squad: int, d6_roller: Callable) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "solitaire"):
		return {"error": "Blitz requires a Solitaire."}
	if _phase(state) != "movement":
		return {"error": "Blitz is used in your Movement phase."}
	var key := "blitz:%d" % squad
	if not _consume_once(state, key):
		return {"error": "Blitz has already been used this battle."}
	var first := int(d6_roller.call()) if d6_roller.is_valid() else 1
	var second := int(d6_roller.call()) if d6_roller.is_valid() else 1
	var distance := clampi(first, 1, 6) + clampi(second, 1, 6)
	ensure_state(state)
	_active(state, "blitz")[squad] = {"turn": _turn(state), "distance": distance}
	return {"ok": true, "distance": distance, "attacks": 3}

static func _blitz_active(state: Dictionary, squad: int) -> bool:
	var record: Variant = _active(state, "blitz").get(squad, {})
	return record is Dictionary and int(record.get("turn", -1)) == _turn(state)

static func tactical_acumen_available(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _phase(state) == "shooting" and _leading(state, squad, "asurmen")

static func apply_tactical_acumen(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _leading(state, squad, "asurmen"):
		return {"error": "Tactical Acumen requires Asurmen leading a unit."}
	if _phase(state) != "shooting":
		return {"error": "Tactical Acumen is used after that unit has shot."}
	ensure_state(state)
	_active(state, "tactical_acumen")[squad] = {"turn": _turn(state)}
	return {"ok": true, "max_move": 6.0, "no_charge": true}

static func apply_cloudstrider_to_reserves(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _leading(state, squad, "baharroth"):
		return {"error": "Cloudstrider requires Baharroth leading a unit."}
	if _engaged_with_enemy(state, squad):
		return {"error": "Cloudstrider requires the unit to be outside Engagement Range."}
	return {"ok": true, "strategic_reserves": true}

static func apply_cloudstrider_deep_strike(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _leading(state, squad, "baharroth"):
		return {"error": "Cloudstrider requires Baharroth leading a unit."}
	return {"ok": true, "minimum_distance": 6.0, "cannot_charge": true}

static func unquenchable_resolve_return(state: Dictionary, squad: int, model_id: int, roller: Callable) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "fuegan"):
		return {"error": "Unquenchable Resolve requires Fuegan."}
	if not state.get("units", {}).has(model_id):
		return {"error": "Unknown model."}
	var key := "unquenchable-resolve"
	if not _consume_once(state, key):
		return {"error": "Unquenchable Resolve has already been used."}
	var roll := int(roller.call()) if roller.is_valid() else 1
	if roll < 2:
		return {"ok": true, "returned": false}
	var unit: Dictionary = state.units[model_id]
	unit.wounds = maxi(1, int(unit.get("max_wounds", unit.get("wounds", 1))))
	return {"ok": true, "returned": true, "wounds": int(unit.wounds)}

static func mark_cry_of_the_wind(state: Dictionary, squad: int) -> void:
	if not enabled(state) or not _squad_has_slug(state, squad, "baharroth"):
		return
	ensure_state(state)
	_active(state, "cry_of_the_wind")[squad] = {"turn": _turn(state)}

static func cry_of_the_wind_active(state: Dictionary, squad: int) -> bool:
	var record: Variant = _active(state, "cry_of_the_wind").get(squad, {})
	return record is Dictionary and int(record.get("turn", -1)) == _turn(state)

static func successful_hits_are_critical(state: Dictionary, squad: int, model: int, melee: bool) -> bool:
	if not enabled(state) or melee:
		return false
	# Cry of the Wind (Baharroth): every successful Hit roll scores a Critical Hit.
	if not cry_of_the_wind_active(state, squad):
		return false
	return state.get("units", {}).has(model) and _slug(state.units[model]) == "baharroth"

static func path_of_the_outcast_available(state: Dictionary, squad: int, enemy_squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "rangers"):
		return false
	if _phase(state) != "movement":
		return false
	if _engaged_with_enemy(state, squad):
		return false
	# The enemy unit's move is reported by the calling flow; the end position is checked here.
	return _within_range(state, squad, enemy_squad, 8.0)

static func path_of_the_outcast_distance(roller: Callable) -> int:
	return clampi(int(roller.call()) if roller.is_valid() else 1, 1, 6)

# ---------------------------------------------------------------------------
# Shooting-phase abilities
# ---------------------------------------------------------------------------

static func activate_hand_of_asuryan(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "asurmen"):
		return {"error": "Hand of Asuryan requires Asurmen."}
	if _phase(state) != "shooting":
		return {"error": "Hand of Asuryan is used when Asurmen is selected to shoot."}
	var key := "hand-of-asuryan"
	if not _consume_once(state, key):
		return {"error": "Hand of Asuryan has already been used this battle."}
	ensure_state(state)
	_active(state, "hand_of_asuryan")[squad] = {"turn": _turn(state), "phase_key": _phase_key(state)}
	return {"ok": true, "damage": 3, "anti_infantry": 5, "devastating_wounds": true}

static func apply_harassment_fire(state: Dictionary, shooter_squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, shooter_squad, "vypers"):
		return {"error": "Harassment Fire requires Vypers."}
	if _phase(state) != "shooting":
		return {"error": "Harassment Fire is used after the unit has shot."}
	_set_mark(state, "suppressed", target_squad, {"source_owner": _owner(state, shooter_squad)})
	return {"ok": true, "suppressed": target_squad}

static func grenade_pack_flyover_mortal_wounds(state: Dictionary, squad: int, target_squad: int, roller: Callable) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "swooping-hawks"):
		return {"error": "Grenade Pack Flyover requires Swooping Hawks."}
	if _phase(state) != "movement":
		return {"error": "Grenade Pack Flyover is used in your Movement phase."}
	var key := "grenade-pack-flyover:%d:%d" % [squad, _turn(state)]
	if not _consume_once(state, key):
		return {"error": "Grenade Pack Flyover has already been used this turn."}
	if not _within_range(state, squad, target_squad, 8.0):
		return {"error": "Grenade Pack Flyover requires an enemy unit within 8\"."}
	var mortals := 0
	for _index: int in range(_units(state, squad, true).size()):
		if int(roller.call()) >= 4 and mortals < 6:
			mortals += 1
	return {"ok": true, "mortal_wounds": mortals, "explosives_stratagem_blocked": true}

static func is_suppressed(state: Dictionary, target_squad: int) -> bool:
	return enabled(state) and _mark_for_turn(state, "suppressed", target_squad, 1)

static func apply_monofilament_web(state: Dictionary, shooter_squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, shooter_squad, "night-spinner"):
		return {"error": "Monofilament Web requires a Night Spinner."}
	if _phase(state) != "shooting":
		return {"error": "Monofilament Web is used after the model has shot."}
	_set_mark(state, "pinned", target_squad, {"source_owner": _owner(state, shooter_squad)})
	return {"ok": true, "pinned": target_squad}

static func is_pinned(state: Dictionary, target_squad: int) -> bool:
	return enabled(state) and _mark_for_turn(state, "pinned", target_squad, 1)

static func apply_monofilament_snare(state: Dictionary, shooter_squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, shooter_squad, "shadow-weaver-platform"):
		return {"error": "Monofilament Snare requires a Shadow Weaver Platform."}
	if _phase(state) != "shooting":
		return {"error": "Monofilament Snare is used after the model has shot."}
	_set_mark(state, "snared", target_squad, {"source_owner": _owner(state, shooter_squad)})
	return {"ok": true, "snared": target_squad}

static func is_snared(state: Dictionary, target_squad: int) -> bool:
	return enabled(state) and _mark_for_turn(state, "snared", target_squad, 1)

static func snared_mortal_wounds(state: Dictionary, squad: int, roller: Callable) -> Dictionary:
	if not enabled(state) or not is_snared(state, squad):
		return {"error": "The unit is not snared."}
	var mortals := 0
	for _index: int in range(_units(state, squad, true).size()):
		if int(roller.call()) == 1:
			mortals += 1
	return {"ok": true, "mortal_wounds": mortals}

static func apply_crystalline_targeting(state: Dictionary, shooter_squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, shooter_squad, "war-walkers"):
		return {"error": "Crystalline Targeting requires War Walkers."}
	if _phase(state) != "shooting":
		return {"error": "Crystalline Targeting is used after the unit has shot."}
	var key := "crystalline:%d:%d" % [shooter_squad, _turn(state)]
	if not _consume_once(state, key):
		return {"error": "Crystalline Targeting has already been used this turn."}
	_set_mark(state, "crystalline_targeting", target_squad, {"source_owner": _owner(state, shooter_squad)})
	return {"ok": true, "target": target_squad}

static func apply_target_acquisition(state: Dictionary, shooter_squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, shooter_squad, "shroud-runners"):
		return {"error": "Target Acquisition requires Shroud Runners."}
	if _phase(state) != "shooting":
		return {"error": "Target Acquisition is used after the unit has shot."}
	_set_mark(state, "target_acquisition", target_squad, {"source_owner": _owner(state, shooter_squad)})
	return {"ok": true, "target": target_squad}

static func apply_whispering_web(state: Dictionary, model_squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, model_squad, "lhykhis"):
		return {"error": "Whispering Web requires Lhykhis."}
	if _phase(state) != "shooting":
		return {"error": "Whispering Web is used after Lhykhis has shot."}
	_set_mark(state, "whispering_web", target_squad, {"source_owner": _owner(state, model_squad)})
	return {"ok": true, "target": target_squad}

static func critical_hit_threshold(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool) -> int:
	if not enabled(state):
		return 6
	var threshold := 6
	# Mandiblasters (Striking Scorpions): 5+ Critical Hits in melee after a Charge move.
	if melee and _charged(state, squad) and _squad_has_slug(state, squad, "striking-scorpions"):
		threshold = 5
	# Whispering Web (Lhykhis): friendly Aeldari attacks against the marked unit crit on 5+.
	if not melee and _mark_for_turn(state, "whispering_web", target_squad, 0):
		if _aeldari_squad(state, squad):
			threshold = 5
	# Cry of the Wind (Baharroth): every successful Hit roll is a Critical Hit.
	if successful_hits_are_critical(state, squad, model, melee):
		threshold = 2
	return threshold

static func apply_harvester_of_souls(state: Dictionary, squad: int, target_squad: int, d6_roller: Callable, d3_roller: Callable) -> Dictionary:
	if not enabled(state) or not _leading(state, squad, "maugan-ra"):
		return {"error": "Harvester of Souls requires Maugan Ra leading a unit."}
	if _phase(state) != "shooting":
		return {"error": "Harvester of Souls is used after selecting targets."}
	var struck: Array[int] = []
	if int(d6_roller.call()) >= 5:
		struck.append(target_squad)
	for squad_key: Variant in state.get("squads", {}):
		var other := int(squad_key)
		if other == target_squad or _owner(state, other) == _owner(state, squad):
			continue
		if _units(state, other, true).is_empty():
			continue
		if not _within_range(state, target_squad, other, 3.0):
			continue
		if int(d6_roller.call()) >= 5:
			struck.append(other)
	var results: Array[Dictionary] = []
	for enemy: int in struck:
		var d3 := int(d3_roller.call()) if d3_roller.is_valid() else 1
		results.append({"target": enemy, "mortal_wounds": clampi(d3, 1, 3)})
	return {"ok": true, "struck": results}

static func apply_face_of_death(state: Dictionary, squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "maugan-ra"):
		return {"error": "Face of Death requires Maugan Ra."}
	if _phase(state) != "shooting":
		return {"error": "Face of Death is used after Maugan Ra has shot."}
	_set_mark(state, "face_of_death", target_squad, {"source_owner": _owner(state, squad)})
	return {"ok": true, "target": target_squad, "test_modifier": -1}

static func apply_death_is_not_enough(state: Dictionary, squad: int, target_squad: int, destroyed_model: bool) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "death-jester"):
		return {"error": "Death is Not Enough requires a Death Jester."}
	if _phase(state) != "shooting":
		return {"error": "Death is Not Enough is used after the model has shot."}
	if _squad_has_keyword(state, target_squad, "MONSTER") or _squad_has_keyword(state, target_squad, "VEHICLE"):
		return {"error": "Death is Not Enough excludes MONSTER and VEHICLE units."}
	return {"ok": true, "target": target_squad, "test_modifier": -1 if destroyed_model else 0}

static func apply_panicked_quarry(state: Dictionary, squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "leystalker"):
		return {"error": "Panicked Quarry requires a Leystalker."}
	if _phase(state) != "shooting":
		return {"error": "Panicked Quarry is used after the unit has shot."}
	if _squad_has_keyword(state, target_squad, "MONSTER") or _squad_has_keyword(state, target_squad, "VEHICLE"):
		return {"error": "Panicked Quarry excludes MONSTER and VEHICLE units."}
	return {"ok": true, "target": target_squad, "test_modifier": -1}

static func apply_fire_support(state: Dictionary, falcon_squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, falcon_squad, "falcon"):
		return {"error": "Fire Support requires a Falcon."}
	if _phase(state) != "shooting":
		return {"error": "Fire Support is used after the model has shot."}
	_set_mark(state, "fire_support", target_squad, {"source_squad": falcon_squad, "source_owner": _owner(state, falcon_squad)})
	return {"ok": true, "target": target_squad}

static func mark_disembarked(state: Dictionary, squad: int, transport_squad: int) -> void:
	if not enabled(state):
		return
	ensure_state(state)
	_active(state, "disembarked")[squad] = {"transport": transport_squad, "turn": _turn(state)}

static func _disembarked_from(state: Dictionary, squad: int) -> int:
	var record: Variant = _active(state, "disembarked").get(squad, {})
	if not record is Dictionary or int(record.get("turn", -1)) != _turn(state):
		return -1
	return int(record.get("transport", -1))

static func crystal_matrix_rerolls(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "fire-prism"):
		return {"error": "Crystal Matrix requires a Fire Prism."}
	if _phase(state) != "shooting":
		return {"error": "Crystal Matrix is used when the model is selected to shoot."}
	var key := "crystal-matrix:%d:%s" % [squad, _phase_key(state)]
	if not _consume_once(state, key):
		return {"error": "Crystal Matrix has already been used this phase."}
	return {"ok": true, "hit_rerolls": 1, "wound_rerolls": 1}

static func linked_fire_available(state: Dictionary, squad: int, _target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "fire-prism"):
		return {"error": "Linked Fire requires a Fire Prism."}
	var owner := _owner(state, squad)
	for unit_key: Variant in state.get("units", {}):
		var other: Dictionary = state.units[unit_key]
		if int(other.get("owner", -2)) != owner or int(other.get("wounds", 0)) <= 0:
			continue
		if _slug(other) != "fire-prism" or int(other.get("squad", -1)) == squad:
			continue
		# Visibility from the bearer to the spotter is resolved by the calling flow.
		return {"ok": true, "spotter": int(other.get("squad", -1)), "attacks": 1}
	return {"error": "Linked Fire requires another friendly FIRE PRISM model."}

static func point_blank_devastation_applies(state: Dictionary, model_id: int, target_squad: int, weapon_name: String) -> bool:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return false
	if _slug(state.units[model_id]) not in ["wraithknight", "wraithknight-with-ghostglaive"]:
		return false
	var name := weapon_name.to_lower()
	var half_range := 0.0
	if "heavy wraithcannon" in name:
		half_range = 18.0
	elif "suncannon" in name:
		half_range = 24.0
	if half_range <= 0.0:
		return false
	return _model_within(state, model_id, target_squad, half_range)

static func structural_collapse_damage_reroll(state: Dictionary, model_id: int, target_squad: int) -> String:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return "none"
	if _slug(state.units[model_id]) != "d-cannon-platform":
		return "none"
	# TITANIC targets allow re-rolling the Damage roll; otherwise only rolls of 1.
	if _squad_has_keyword(state, target_squad, "TITANIC"):
		return "all"
	return "ones"

static func apply_hallucinogen_grenades(state: Dictionary, squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "starfangs"):
		return {"error": "Hallucinogen Grenades requires Starfangs."}
	if _phase(state) != "shooting":
		return {"error": "Hallucinogen Grenades is used at the start of your opponent's Shooting phase."}
	if not _squad_has_keyword(state, target_squad, "INFANTRY") or not _aeldari_squad(state, target_squad):
		return {"error": "Hallucinogen Grenades requires a friendly Aeldari Infantry unit."}
	if not _within_range(state, squad, target_squad, 36.0):
		return {"error": "Hallucinogen Grenades requires a unit within 36\"."}
	_set_mark(state, "hallucinogen", target_squad, {"source_owner": _owner(state, squad)})
	return {"ok": true, "stealth": true}

# ---------------------------------------------------------------------------
# Fight-phase abilities
# ---------------------------------------------------------------------------

static func set_dance_of_death(state: Dictionary, squad: int, mode: String) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "troupe"):
		return {"error": "Dance of Death requires a Troupe."}
	if _phase(state) != "fight":
		return {"error": "Dance of Death is chosen at the start of the Fight phase."}
	if mode not in DANCE_OF_DEATH_MODES:
		return {"error": "Unknown Dance of Death mode: %s" % mode}
	ensure_state(state)
	_active(state, "dance_of_death")[squad] = {"mode": mode, "turn": _turn(state)}
	return {"ok": true, "mode": mode}

static func dance_of_death_mode(state: Dictionary, squad: int) -> String:
	var record: Variant = _active(state, "dance_of_death").get(squad, {})
	if not record is Dictionary or int(record.get("turn", -1)) != _turn(state):
		return ""
	return str(record.get("mode", ""))

static func set_cruel_amusement(state: Dictionary, squad: int, mode: String) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "death-jester"):
		return {"error": "Cruel Amusement requires a Death Jester."}
	if _phase(state) != "shooting":
		return {"error": "Cruel Amusement is chosen when the model is selected to shoot."}
	if mode not in CRUEL_AMUSEMENT_MODES:
		return {"error": "Unknown Cruel Amusement mode: %s" % mode}
	ensure_state(state)
	_active(state, "cruel_amusement")[squad] = {"mode": mode, "phase_key": _phase_key(state)}
	return {"ok": true, "mode": mode}

static func apply_herald_of_ynnead(state: Dictionary, squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "yvraine"):
		return {"error": "Herald of Ynnead requires Yvraine."}
	if _phase(state) != "fight":
		return {"error": "Herald of Ynnead is used at the start of the Fight phase."}
	var engaged := false
	for unit: Dictionary in _units(state, squad, true):
		for other: Dictionary in _units(state, target_squad, true):
			if Geometry.within_engagement(unit, other):
				engaged = true
				break
	if not engaged:
		return {"error": "Herald of Ynnead requires an enemy unit in Engagement Range."}
	_set_mark(state, "herald_of_ynnead", target_squad, {"source_owner": _owner(state, squad)})
	return {"ok": true, "target": target_squad}

static func malevolent_souls_fight_on_death(state: Dictionary, squad: int, roller: Callable) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "wraithblades"):
		return {"error": "Malevolent Souls requires Wraithblades."}
	if _phase(state) != "fight":
		return {"error": "Malevolent Souls applies during the Fight phase."}
	var roll := int(roller.call()) if roller.is_valid() else 1
	return {"ok": true, "fight": roll >= 3}

static func treacherous_illusion_active(state: Dictionary, target_squad: int) -> bool:
	if not enabled(state):
		return false
	# Treacherous Illusion (Shadowseer leading): enemy melee weapons are Hazardous.
	return _leading(state, target_squad, "shadowseer")

static func empowered_by_death_fights_first(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not _leading(state, squad, "ynnari-succubus"):
		return false
	if _phase(state) != "fight":
		return false
	return _below_starting_strength(state, squad)

static func no_escape_test_modifier(state: Dictionary, enemy_squad: int) -> int:
	if not enabled(state):
		return 0
	# No Escape (Ynnari Wyches): Battle-shocked units subtract 1 from Desperate Escape tests.
	return -1 if bool(state.get("squads", {}).get(enemy_squad, {}).get("battle_shocked", false)) else 0

static func no_escape_required(state: Dictionary, enemy_squad: int) -> bool:
	if not enabled(state):
		return false
	# No Escape: engaged non-MONSTER/VEHICLE units must use Desperate Escape when falling back.
	if _squad_has_keyword(state, enemy_squad, "MONSTER") or _squad_has_keyword(state, enemy_squad, "VEHICLE"):
		return false
	for unit: Dictionary in _units(state, enemy_squad, true):
		for other: Dictionary in state.get("units", {}).values():
			if int(other.get("owner", -2)) == int(unit.get("owner", -3)):
				continue
			if int(other.get("wounds", 0)) <= 0 or _slug(other) != "ynnari-wyches":
				continue
			if Geometry.within_engagement(unit, other):
				return true
	return false

static func cornered_prey_test_modifier(state: Dictionary, enemy_squad: int) -> int:
	if not enabled(state):
		return 0
	# Cornered Prey (Clanblade): Battle-shocked units subtract 1 from hazard rolls.
	return -1 if bool(state.get("squads", {}).get(enemy_squad, {}).get("battle_shocked", false)) else 0

static func cornered_prey_required(state: Dictionary, enemy_squad: int) -> bool:
	if not enabled(state):
		return false
	# Cornered Prey: an engaged enemy must use the desperate escape mode when falling back.
	for unit: Dictionary in _units(state, enemy_squad, true):
		for other: Dictionary in state.get("units", {}).values():
			if int(other.get("owner", -2)) == int(unit.get("owner", -3)):
				continue
			if int(other.get("wounds", 0)) <= 0 or _slug(other) != "clanblade":
				continue
			if Geometry.within_engagement(unit, other):
				return true
	return false

static func tormentors_required(state: Dictionary, enemy_squad: int) -> bool:
	if not enabled(state):
		return false
	# Tormentors (Ynnari Incubi): engaged enemy units must take a Battle-shock test.
	for unit: Dictionary in _units(state, enemy_squad, true):
		for other: Dictionary in state.get("units", {}).values():
			if int(other.get("owner", -2)) == int(unit.get("owner", -3)):
				continue
			if int(other.get("wounds", 0)) <= 0:
				continue
			if _slug(other) != "ynnari-incubi":
				continue
			if Geometry.within_engagement(unit, other):
				return true
	return false

static func eviscerating_fly_by_mortal_wounds(state: Dictionary, squad: int, target_squad: int, roller: Callable, reroll_roller: Callable = Callable()) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "ynnari-reavers"):
		return {"error": "Eviscerating Fly-by requires Ynnari Reavers."}
	if _squad_has_keyword(state, target_squad, "MONSTER") or _squad_has_keyword(state, target_squad, "VEHICLE"):
		return {"error": "Eviscerating Fly-by excludes MONSTER and VEHICLE units."}
	var caltrops := cluster_caltrops_rerolls(state, squad)
	var mortals := 0
	for _index: int in range(_units(state, squad, true).size()):
		var roll := int(roller.call()) if roller.is_valid() else 0
		if roll < 4 and caltrops > 0 and reroll_roller.is_valid():
			caltrops -= 1
			roll = int(reroll_roller.call())
		if roll >= 4:
			mortals += 1
	return {"ok": true, "mortal_wounds": mortals}

static func cluster_caltrops_rerolls(state: Dictionary, squad: int) -> int:
	if not enabled(state):
		return 0
	var count := 0
	for unit: Dictionary in _units(state, squad, true):
		if has_wargear(unit, "cluster-caltrops"):
			count += 1
	return count

static func drakolithe_tokens(state: Dictionary, squad: int) -> int:
	if not enabled(state):
		return 0
	var equipped := 0
	for unit: Dictionary in _units(state, squad, false):
		if has_wargear(unit, "drakolithe"):
			equipped += 1
	var spent := int(state.get("aeldari", {}).get("used_once", {}).get("drakolithe-spent:%d" % squad, 0))
	return maxi(0, equipped - spent)

static func drakolithe_mortal_wounds(state: Dictionary, squad: int, roller: Callable) -> Dictionary:
	if not enabled(state) or not (_squad_has_slug(state, squad, "dragon-knights") or _squad_has_slug(state, squad, "leystalker")):
		return {"error": "Drakolithe requires a unit equipped with Drakolithe."}
	if drakolithe_tokens(state, squad) <= 0:
		return {"error": "No Drakolithe tokens remain."}
	ensure_state(state)
	var key := "drakolithe-spent:%d" % squad
	state.aeldari.used_once[key] = int(state.aeldari.used_once.get(key, 0)) + 1
	var roll := int(roller.call()) if roller.is_valid() else 1
	return {"ok": true, "mortal_wounds": 1 if roll >= 3 else 0}

static func apply_elemental_ensnarement(state: Dictionary, squad: int, target_squad: int, roller: Callable) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "stonesinger"):
		return {"error": "Elemental Ensnarement requires a Stonesinger."}
	if _phase(state) != "fight":
		return {"error": "Elemental Ensnarement is used at the end of your Fight phase."}
	if bool(state.get("squads", {}).get(squad, {}).get("battle_shocked", false)):
		return {"error": "Elemental Ensnarement cannot be used while Battle-shocked."}
	var roll := int(roller.call()) if roller.is_valid() else 1
	if roll == 1:
		if state.get("squads", {}).has(squad):
			state.squads[squad].battle_shocked = true
		return {"ok": true, "self_battle_shocked": true, "ensnared": -1}
	if _squad_has_keyword(state, target_squad, "TITANIC"):
		return {"error": "Elemental Ensnarement excludes TITANIC units."}
	if not (_squad_has_keyword(state, target_squad, "MONSTER") or _squad_has_keyword(state, target_squad, "VEHICLE")):
		return {"error": "Elemental Ensnarement requires a MONSTER or VEHICLE unit."}
	if not _model_within(state, _first_model_id(state, squad), target_squad, 18.0):
		return {"error": "Elemental Ensnarement requires a visible enemy within 18\"."}
	_set_mark(state, "ensnared", target_squad, {"source_owner": _owner(state, squad)})
	return {"ok": true, "self_battle_shocked": false, "ensnared": target_squad}

static func is_ensnared(state: Dictionary, target_squad: int) -> bool:
	return enabled(state) and _mark_for_turn(state, "ensnared", target_squad, 1)

static func _first_model_id(state: Dictionary, squad: int) -> int:
	for unit_key: Variant in state.get("units", {}):
		if int(state.units[unit_key].get("squad", -1)) == squad:
			return int(unit_key)
	return -1

static func raid_and_run_distance(roller: Callable) -> int:
	return clampi(int(roller.call()) if roller.is_valid() else 1, 1, 3) + 3

# ---------------------------------------------------------------------------
# Faction-keyword / deployment helpers
# ---------------------------------------------------------------------------

static func set_fated_hero_keyword(state: Dictionary, model_id: int, keyword: String) -> Dictionary:
	if not enabled(state):
		return {"error": "Aeldari rules are not enabled."}
	if keyword.strip_edges().to_upper() not in FATED_HERO_KEYWORDS:
		return {"error": "Unknown Fated Hero keyword: %s" % keyword}
	if not state.get("units", {}).has(model_id):
		return {"error": "Unknown model."}
	if _slug(state.units[model_id]) != "wraithlord":
		return {"error": "Fated Hero requires a Wraithlord."}
	ensure_state(state)
	_active(state, "fated_hero")[model_id] = keyword.strip_edges().to_upper()
	return {"ok": true, "keyword": keyword.strip_edges().to_upper()}

static func _fated_hero_matches(state: Dictionary, model_id: int, target_squad: int) -> bool:
	var keyword := str(_active(state, "fated_hero").get(model_id, ""))
	if keyword.is_empty():
		return false
	return _squad_has_keyword(state, target_squad, keyword)

static func set_piratical_raiders_target(state: Dictionary, squad: int, enemy_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "corsair-voidscarred"):
		return {"error": "Piratical Raiders requires Corsair Voidscarred."}
	if _owner(state, squad) == _owner(state, enemy_squad):
		return {"error": "Piratical Raiders requires an enemy unit."}
	ensure_state(state)
	_active(state, "piratical_raiders")[squad] = enemy_squad
	return {"ok": true, "target": enemy_squad}

static func apply_phantasm_grenade_launcher(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state):
		return {"error": "Aeldari rules are not enabled."}
	if not _squad_has_slug(state, squad, "ynnari-kabalite-warriors"):
		return {"error": "Phantasm Grenade Launcher requires Ynnari Kabalite Warriors."}
	if not _squad_has_wargear(state, squad, "phantasm-grenade-launcher"):
		return {"error": "The bearer must be equipped with a Phantasm Grenade Launcher."}
	for unit: Dictionary in _units(state, squad, true):
		if "GRENADES" not in _keywords(unit):
			var kws: Array = unit.get("keywords", [])
			kws.append("GRENADES")
			unit.keywords = kws
	return {"ok": true, "keyword": "GRENADES"}

static func apply_raid_and_run(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "corsair-skyreavers"):
		return {"error": "Raid and Run requires Corsair Skyreavers."}
	if _phase(state) != "fight":
		return {"error": "Raid and Run is used at the end of the Fight phase."}
	var record: Dictionary = state.get("squads", {}).get(squad, {})
	if not bool(record.get("fought_this_phase", false)) and not bool(record.get("fought", false)):
		return {"error": "Raid and Run requires the unit to have been eligible to fight."}
	if _engaged_with_enemy(state, squad):
		return {"ok": true, "move": "fall-back", "distance": "D3+3"}
	return {"ok": true, "move": "normal", "distance": "D3+3"}

static func rapid_embarkation_available(state: Dictionary, transport_squad: int, unit_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, transport_squad, "starweaver"):
		return {"error": "Rapid Embarkation requires a Starweaver."}
	if _phase(state) != "fight":
		return {"error": "Rapid Embarkation is used at the end of the Fight phase."}
	if not _squad_has_keyword(state, unit_squad, "HARLEQUINS") or not _squad_has_keyword(state, unit_squad, "INFANTRY"):
		return {"error": "Rapid Embarkation requires a friendly Harlequins Infantry unit."}
	if _units(state, unit_squad, true).size() > 6:
		return {"error": "Rapid Embarkation requires a unit with 6 or fewer models."}
	if not _within_range(state, transport_squad, unit_squad, 6.0):
		return {"error": "Rapid Embarkation requires the unit to be wholly within 6\"."}
	return {"ok": true, "may_embark": true}

static func lithe_embarkation_available(state: Dictionary, transport_squad: int, unit_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, transport_squad, "ynnari-venom"):
		return {"error": "Lithe Embarkation requires a Ynnari Venom."}
	if _phase(state) != "fight":
		return {"error": "Lithe Embarkation is used at the end of the Fight phase."}
	if not _squad_has_keyword(state, unit_squad, "YNNARI") or not _squad_has_keyword(state, unit_squad, "INFANTRY"):
		return {"error": "Lithe Embarkation requires a friendly Ynnari Infantry unit."}
	if _units(state, unit_squad, true).size() > 6:
		return {"error": "Lithe Embarkation requires a unit with 6 or fewer models."}
	if not _within_range(state, transport_squad, unit_squad, 6.0):
		return {"error": "Lithe Embarkation requires the unit to be wholly within 6\"."}
	return {"ok": true, "may_embark": true}

static func prince_of_corsairs_available(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "prince-yriel")

static func apply_prince_of_corsairs_redeploy(state: Dictionary, squad: int, units: Array[int]) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "prince-yriel"):
		return {"error": "Prince of Corsairs requires Prince Yriel."}
	if units.size() > 3:
		return {"error": "Prince of Corsairs selects up to three AELDARI units."}
	var selected: Array[int] = []
	for unit_squad: int in units:
		if not _aeldari_squad(state, unit_squad):
			return {"error": "Prince of Corsairs only redeploys AELDARI units."}
		if unit_squad not in selected:
			selected.append(unit_squad)
	return {"ok": true, "units": selected, "strategic_reserves": true}

static func reserves_setup_blocked(state: Dictionary, aeldari_owner: int, position: Vector2) -> bool:
	if not enabled(state):
		return false
	# Aethersense (Kharseth): enemy units cannot be set up within 12" of this model.
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("owner", -2)) != aeldari_owner or int(unit.get("wounds", 0)) <= 0:
			continue
		if _slug(unit) != "kharseth":
			continue
		if not bool(unit.get("on_battlefield", true)):
			continue
		var here: Variant = unit.get("position", Vector2.ZERO)
		if here is Vector2 and here.distance_to(position) <= 12.0 + 0.001:
			return true
	return false

static func apply_fury_of_the_void(state: Dictionary, squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "kharseth"):
		return {"error": "Fury of the Void requires Kharseth."}
	if _phase(state) != "shooting":
		return {"error": "Fury of the Void is used after the unit has shot."}
	_set_mark(state, "fury_of_the_void", target_squad, {"source_owner": _owner(state, squad)})
	return {"ok": true, "riven": target_squad, "strength_bonus": 1}

static func spiritseer_lone_operative(state: Dictionary, model_id: int) -> bool:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return false
	var unit: Dictionary = state.units[model_id]
	if _slug(unit) != "spiritseer" or int(unit.get("wounds", 0)) <= 0:
		return false
	var owner := int(unit.get("owner", -1))
	for other_key: Variant in state.get("units", {}):
		var other: Dictionary = state.units[other_key]
		if int(other.get("owner", -2)) != owner or int(other.get("wounds", 0)) <= 0:
			continue
		if "WRAITH CONSTRUCT" not in _keywords(other):
			continue
		if Geometry.edge(unit, other) <= 3.001:
			return true
	return false

static func titanic_strides_allows(state: Dictionary, squad: int, terrain_height_inches: float) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "wraithknight"):
		return {"error": "Titanic Strides requires a Wraithknight."}
	if terrain_height_inches <= 4.0 + 0.001:
		return {"ok": true, "can_move_through": true, "battle_shock_roll": false}
	return {"ok": true, "can_move_through": true, "battle_shock_roll": true}

static func titanic_strides_battle_shock_roll(state: Dictionary, squad: int, terrain_height_inches: float, roller: Callable) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "wraithknight"):
		return {"error": "Titanic Strides requires a Wraithknight."}
	if terrain_height_inches <= 4.0 + 0.001:
		return {"ok": true, "battle_shocked": false}
	var roll := int(roller.call()) if roller.is_valid() else 1
	if roll == 1 and state.get("squads", {}).has(squad):
		state.squads[squad].battle_shocked = true
	return {"ok": true, "battle_shocked": roll == 1}

static func titanic_agility_allows(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _squad_has_slug(state, squad, "wraithknight-with-ghostglaive")

static func support_weapon_toughness(state: Dictionary, model_id: int, base_toughness: int) -> int:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return base_toughness
	var unit: Dictionary = state.units[model_id]
	if not _slug(unit).ends_with("-platform"):
		return base_toughness
	var squad := int(unit.get("squad", -1))
	# Support Weapon: Toughness 3 while its unit contains one or more other models.
	if _units(state, squad, true).size() > 1:
		return 3
	return base_toughness

static func sonic_vibro_targets(state: Dictionary, target_squad: int) -> int:
	return int(_active(state, "vibro_targets").get(target_squad, []).size())

static func mark_vibro_cannon_shot(state: Dictionary, squad: int, target_squad: int) -> void:
	if not enabled(state):
		return
	ensure_state(state)
	var record: Variant = _active(state, "vibro_targets").get(target_squad, [])
	var squads: Array = record if record is Array else []
	if squad not in squads:
		squads.append(squad)
	_active(state, "vibro_targets")[target_squad] = squads

static func vibro_cannon_others(state: Dictionary, squad: int, target_squad: int) -> int:
	var record: Variant = _active(state, "vibro_targets").get(target_squad, [])
	if not record is Array:
		return 0
	var others := 0
	for entry: Variant in record:
		if int(entry) != squad:
			others += 1
	return others

static func support_artillery_join(state: Dictionary, platform_squad: int, guardian_squad: int) -> Dictionary:
	if not enabled(state):
		return {"error": "Aeldari rules are not enabled."}
	if not _squad_has_slug(state, platform_squad, "d-cannon-platform") and not _squad_has_slug(state, platform_squad, "shadow-weaver-platform") and not _squad_has_slug(state, platform_squad, "vibro-cannon-platform"):
		return {"error": "Support Artillery requires a Support Weapon platform."}
	if not _squad_has_slug(state, guardian_squad, "guardian-defenders"):
		return {"error": "Support Artillery requires a Guardian Defenders unit."}
	for unit: Dictionary in _units(state, guardian_squad, false):
		if bool(unit.get("support_weapon_joined", false)):
			return {"error": "A Guardian Defenders unit can only have one Support Weapon joined."}
	for unit: Dictionary in _units(state, platform_squad, true):
		unit.support_weapon_joined = guardian_squad
	var record: Dictionary = state.squads.get(guardian_squad, {})
	var current := int(record.get("starting_strength", _units(state, guardian_squad, false).size()))
	record.starting_strength = current + _units(state, platform_squad, false).size()
	state.squads[guardian_squad] = record
	return {"ok": true, "joined": guardian_squad}

static func support_artillery_can_embark(_state: Dictionary, _platform_squad: int) -> bool:
	# Support Weapon models and any joined unit cannot embark within a Transport.
	return false

static func channeller_stones_available(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not _squad_has_wargear(state, squad, "channeller-stones"):
		return false
	return not _used_once(state, "channeller-stones:%d:%d" % [squad, _turn(state)])

static func apply_channeller_stones(state: Dictionary, squad: int) -> Dictionary:
	if not channeller_stones_available(state, squad):
		return {"error": "Channeller Stones is not available this turn."}
	_consume_once(state, "channeller-stones:%d:%d" % [squad, _turn(state)])
	return {"ok": true, "damage": 0}

static func shadow_field_invulnerable(state: Dictionary, model_id: int) -> bool:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return false
	if not has_wargear(state.units[model_id], "shadow-field"):
		return false
	return not _used_once(state, "shadow-field:%d" % model_id)

static func mark_shadow_field_failed(state: Dictionary, model_id: int) -> void:
	if not enabled(state):
		return
	_consume_once(state, "shadow-field:%d" % model_id)

static func incoming_damage(state: Dictionary, model_id: int, amount: int) -> int:
	if not enabled(state) or amount <= 0 or not state.get("units", {}).has(model_id):
		return amount
	var unit: Dictionary = state.units[model_id]
	# Molten Form (Avatar of Khaine): halve the Damage characteristic (round up).
	if _slug(unit) == "avatar-of-khaine":
		return maxi(1, int(ceil(float(amount) / 2.0)))
	return amount

static func aspect_shrine_tokens(state: Dictionary, squad: int, models: int = -1) -> int:
	if not enabled(state):
		return 0
	var is_aspect := false
	for unit: Dictionary in _units(state, squad, false):
		if _slug(unit) in ASPECT_SHRINE_SLUGS:
			is_aspect = true
			break
	if not is_aspect:
		return 0
	var count := models if models >= 0 else _units(state, squad, false).size()
	var granted := maxi(0, int(floor(float(count) / 5.0)))
	var used := int(state.get("aeldari", {}).get("used_once", {}).get("aspect-tokens:%d" % squad, 0))
	return maxi(0, granted - used)

static func use_aspect_shrine_token(state: Dictionary, squad: int, models: int = -1) -> Dictionary:
	if not enabled(state):
		return {"error": "Aeldari rules are not enabled."}
	if aspect_shrine_tokens(state, squad, models) <= 0:
		return {"error": "No Aspect Shrine tokens remain for this unit."}
	ensure_state(state)
	var key := "aspect-tokens:%d" % squad
	state.aeldari.used_once[key] = int(state.aeldari.used_once.get(key, 0)) + 1
	return {"ok": true, "value": 6}

static func use_branching_fates(state: Dictionary, squad: int) -> Dictionary:
	var is_farseer := _squad_has_slug(state, squad, "farseer") or _squad_has_slug(state, squad, "farseer-skyrunner")
	if not enabled(state) or not is_farseer or not _leading(state, squad, "farseer") and not _leading(state, squad, "farseer-skyrunner"):
		return {"error": "Branching Fates requires a Farseer leading a unit."}
	var key := "branching-fates:%d:%s" % [squad, _phase_key(state)]
	if not _consume_once(state, key):
		return {"error": "Branching Fates has already been used this phase."}
	return {"ok": true, "value": 6}

static func agile_manoeuvre_reroll(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Superlative Strategist: re-roll any rolls made while performing an Agile Manoeuvre.
	return _leading(state, squad, "autarch")

static func agile_manoeuvre_token_cost(state: Dictionary, squad: int, manoeuvre: String) -> int:
	if not enabled(state):
		return 1
	# Fleet of Foot (Guardian Defenders): Fade Back is free and does not block other units.
	if manoeuvre == "fade-back" and _squad_has_slug(state, squad, "guardian-defenders"):
		return 0
	return 1

static func indomitable_strength_of_will(state: Dictionary, squad: int, roller: Callable) -> Dictionary:
	if not enabled(state) or not _leading(state, squad, "autarch-wayleaper"):
		return {"error": "Indomitable Strength of Will requires an Autarch Wayleaper leading a unit."}
	var roll := int(roller.call()) if roller.is_valid() else 1
	if roll < 3:
		return {"ok": true, "gained": 0}
	ensure_state(state)
	var owner := _owner(state, squad)
	state.aeldari.tokens[owner] = int(state.aeldari.tokens.get(owner, 0)) + 1
	return {"ok": true, "gained": 1}

static func runes_of_fortune_charge_penalty(state: Dictionary, _charging_squad: int, target_squads: Array) -> int:
	if not enabled(state):
		return 0
	for target: Variant in target_squads:
		if _squad_has_slug(state, int(target), "warlock"):
			return -2
	return 0

# ---------------------------------------------------------------------------
# Battle-shock / Leadership helpers
# ---------------------------------------------------------------------------

static func leadership_test_modifier(state: Dictionary, squad: int) -> int:
	if not enabled(state):
		return 0
	# Mindshock Pod (Hemlock Wraithfighter): enemies within 9" subtract 1 from Leadership tests.
	var owner := _owner(state, squad)
	if owner < 0:
		return 0
	for unit_key: Variant in state.get("units", {}):
		var source: Dictionary = state.units[unit_key]
		if int(source.get("owner", -2)) == owner or int(source.get("wounds", 0)) <= 0:
			continue
		if _slug(source) != "hemlock-wraithfighter":
			continue
		if _within_range(state, int(source.get("squad", -1)), squad, 9.0):
			return -1
	return 0

static func battle_shock_test_modifier(state: Dictionary, squad: int) -> int:
	return leadership_test_modifier(state, squad)

static func face_of_death_test_modifier(state: Dictionary, target_squad: int) -> int:
	if not enabled(state):
		return 0
	# Face of Death: the selected enemy unit subtracts 1 from its Battle-shock test.
	return -1 if _mark_for_turn(state, "face_of_death", target_squad, 0) else 0

# ---------------------------------------------------------------------------
# Army restrictions
# ---------------------------------------------------------------------------

static func army_inclusion_error(state: Dictionary, owner: int, slug: String) -> String:
	if not enabled(state):
		return ""
	var counts := {}
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("owner", -2)) != owner:
			continue
		var unit_slug := _slug(unit)
		counts[unit_slug] = int(counts.get(unit_slug, 0)) + 1
	# Travelling Players: no more than one of this model in your army.
	if slug in ["troupe-master", "shadowseer", "death-jester", "solitaire"]:
		if int(counts.get(slug, 0)) > 1:
			return "Only one %s can be included in an army." % slug
	# Servant of the Whispering God / Avatar of the Whispering God:
	# Yvraine/The Visarch/The Yncarne exclude non-Ynnari Epic Heroes and vice versa.
	if slug in ["yvraine", "the-visarch", "the-yncarne"]:
		for unit_key: Variant in state.get("units", {}):
			var unit: Dictionary = state.units[unit_key]
			if int(unit.get("owner", -2)) != owner:
				continue
			if not _has_keyword(unit, "EPIC HERO"):
				continue
			if _has_keyword(unit, "YNNARI"):
				continue
			return "Ynnari Epic Heroes cannot be included with other Epic Hero units."
	# Path of Damnation: the Solitaire cannot be your Warlord.
	if slug == "path-of-damnation":
		var warlord_id := int(state.get("unit_abilities", {}).get("warlords", {}).get(owner, -1))
		if state.get("units", {}).has(warlord_id) and _slug(state.units[warlord_id]) == "solitaire":
			return "The Solitaire cannot be your Warlord."
	return ""

static func cannot_be_warlord(state: Dictionary, model_id: int) -> bool:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return false
	return _slug(state.units[model_id]) == "solitaire"

# ---------------------------------------------------------------------------
# Lifecycle
# ---------------------------------------------------------------------------

static func start_battle_round(state: Dictionary) -> void:
	if not enabled(state):
		return
	ensure_state(state)
	_clear_phase_actives(state)

static func start_command(state: Dictionary) -> void:
	if not enabled(state):
		return
	ensure_state(state)
	_clear_phase_actives(state)

static func end_command(state: Dictionary) -> void:
	if not enabled(state):
		return
	ensure_state(state)

static func end_movement(state: Dictionary) -> void:
	if not enabled(state):
		return
	ensure_state(state)

static func end_turn(state: Dictionary) -> void:
	if not enabled(state):
		return
	ensure_state(state)
	_clear_phase_actives(state)
	_active(state, "blitz").clear()
	_active(state, "flickerjump").clear()
	_active(state, "cry_of_the_wind").clear()
	_active(state, "tactical_acumen").clear()
	_active(state, "disembarked").clear()
	_active(state, "vibro_targets").clear()

static func _clear_phase_actives(state: Dictionary) -> void:
	ensure_state(state)
	_active(state, "dance_of_death").clear()
	_active(state, "cruel_amusement").clear()
	_active(state, "hand_of_asuryan").clear()
	_active(state, "crystal_matrix").clear()
