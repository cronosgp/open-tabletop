extends RefCounted
## Astra Militarum datasheet unit abilities (Wahapedia 11e snapshot 20261031T053336Z).
##
## Bounded Track A layer for the 69 Astra Militarum datasheets. Core abilities
## (Leader, Deep Strike, Scouts, Stealth, Lone Operative, Deadly Demise, One Shot,
## ORDERS, EMBARKING, DEPLOYMENT, SUPREME COMMANDER, LONER) stay with the core
## catalogue, the attack engine and astra_militarum_rules.gd; this module owns the
## non-core Datasheet, Wargear and Special entries.
##
## Combat and movement effects are exposed through FactionRegistry hooks. Effects
## whose window the engine does not open (orders issued from a Transport, reactive
## disembarks, end-of-phase move triggers, once-per-battle tokens, reanimation,
## objective holds and target markers) are explicit helpers owned by the flow that
## knows the timing. No helper claims army legality or full mission certification.
##
## This module must not preload astra_militarum_rules.gd: Voice of Command state is
## read through `state.astra_militarum.orders` only, and order limits/ranges are
## returned as data for the caller. Fixed datasheet kit (Master Vox, Medi-pack,
## Regimental Standard, Vox-caster, Command Rod, mines, Alchemyk Counteragents,
## Servo-scribes, Ratling Battlemutt, Demolition Gear) is detected by datasheet
## slug because the saved-equipment layer does not model it as a choice. Optional
## wargear (Brute Shield, Slabshield) is read from the unit dictionary
## (`wargear`/`am_*` fields, `saved_model_equipment` or an `astra_<id>` boolean).
##
## `astra_militarum_rules.gd` admits every DATASHEET_CAPABILITIES slug through
## Capabilities.admit/admit_squad. The shared capability registry does not yet
## carry those entries (registry maintenance is out of this change's scope), so the
## admissions are recorded only once that registry update lands; the datasheet
## behaviour itself is available immediately through the faction module.
const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const Objectives = preload("res://scripts/edition_11/objectives.gd")

const ID := "astra-militarum-11e-datasheet-abilities-v1"
const DEFINITION_PREFIX := "40kdc:11e:astra-militarum:"
const AEGIS_SLUG := "aegis-defence-line"
const VOX_BEACON_INCHES := 6.0
const MOUNT_UP_INCHES := 6.0
const SCREENING_LINE_INCHES := 8.0
const SCREENING_MOVE_INCHES := 6.0
const SENTRY_DEEP_STRIKE_INCHES := 6.0
const VALID_ORDERS := [
	"move-move-move", "fix-bayonets", "take-aim",
	"first-rank-fire-second-rank-fire", "take-cover", "duty-and-honour",
]
## Datasheet-fixed kit that the saved-equipment layer does not expose as a choice.
const KIT_SLUGS := {
	"master-vox": [
		"militarum-tempestus-command-squad", "cadian-command-squad",
		"krieg-command-squad", "catachan-command-squad",
	],
	"medi-pack": [
		"militarum-tempestus-command-squad", "cadian-command-squad",
		"catachan-command-squad",
	],
	"regimental-standard": [
		"militarum-tempestus-command-squad", "cadian-command-squad",
		"krieg-command-squad", "catachan-command-squad",
	],
	"command-rod": ["militarum-tempestus-command-squad"],
	"vox-caster": [
		"cadian-shock-troops", "catachan-jungle-fighters", "kasrkin",
		"tempestus-scions", "cadian-recon-squad",
	],
	"melta-mine": ["kasrkin"],
	"remote-mine": ["krieg-combat-engineers"],
	"demolition-gear": ["ratlings"],
	"ratling-battlemutt": ["ratlings"],
	"alchemyk-counteragents": ["krieg-command-squad"],
	"servo-scribes": ["krieg-command-squad"],
	"vox-relay-beacon": ["cadian-recon-squad"],
}

# ---------------------------------------------------------------------------
# State
# ---------------------------------------------------------------------------

static func enabled(state: Dictionary) -> bool:
	return bool(state.get("astra_militarum", {}).get("enabled", false))

static func ensure_state(state: Dictionary) -> void:
	if not state.has("astra_militarum"):
		state["astra_militarum"] = {
			"enabled": true,
			"detachments": {1: "combined-arms", 2: "combined-arms"},
			"orders": {},
		}
	var bucket: Dictionary = state.astra_militarum
	if not bucket.has("orders"):
		bucket["orders"] = {}
	for key: String in [
		"suppressed", "scattered", "shaken", "staggered", "withering_hail", "daring_recon",
		"transport_support", "warrior_elite", "psychic_barrier", "deathstrike",
		"called_shots", "hero_of_hades_hive", "vengeance", "final_duty",
		"covert_stealth", "screening", "servo_sentry", "vox_beacons",
		"mechanised_spearhead", "no_charge", "ratling_battlemutt",
	]:
		if not bucket.has(key):
			bucket[key] = {}
	if not bucket.has("used_once"):
		bucket["used_once"] = {}
	if not bucket.get("vox_beacons") is Array:
		bucket["vox_beacons"] = []

# ---------------------------------------------------------------------------
# Shared lookups
# ---------------------------------------------------------------------------

static func _units(state: Dictionary, squad: int, living_only: bool = true) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("squad", -1)) != squad:
			continue
		if living_only and (int(unit.get("wounds", 0)) <= 0 or not unit.get("on_battlefield", true)):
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

static func _model_role(unit: Dictionary) -> String:
	for field: String in ["model_role", "model_name", "model_label", "name", "role"]:
		var value := str(unit.get(field, "")).strip_edges().to_lower()
		if not value.is_empty():
			return value
	return ""

static func _squad_has_model_role(state: Dictionary, squad: int, needle: String) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		if needle.strip_edges().to_lower() in _model_role(unit):
			return true
	return false

static func _owner(state: Dictionary, squad: int) -> int:
	return int(state.get("squads", {}).get(squad, {}).get("owner", -1))

static func _is_astra_militarum(unit: Dictionary) -> bool:
	if str(unit.get("definition_id", "")).begins_with(DEFINITION_PREFIX):
		return true
	return _has_keyword(unit, "ASTRA MILITARUM")

static func _squad_is_astra_militarum(state: Dictionary, squad: int) -> bool:
	for unit: Dictionary in _units(state, squad, false):
		if _is_astra_militarum(unit):
			return true
	return false

static func _squad_has_officer(state: Dictionary, squad: int) -> bool:
	return _squad_has_keyword(state, squad, "OFFICER")

static func _battle_shocked(state: Dictionary, squad: int) -> bool:
	return bool(state.get("squads", {}).get(squad, {}).get("battle_shocked", false))

static func _phase(state: Dictionary) -> String:
	return str(state.get("phase", ""))

static func _owner_is_active(state: Dictionary, owner: int) -> bool:
	return int(state.get("active", -1)) == owner

static func _opponent_active(state: Dictionary, owner: int) -> bool:
	var active := int(state.get("active", -1))
	return active in [1, 2] and active != owner

static func _charged(state: Dictionary, squad: int) -> bool:
	return bool(state.get("squads", {}).get(squad, {}).get("charged", false))

static func _was_charged(state: Dictionary, squad: int) -> bool:
	return bool(state.get("squads", {}).get(squad, {}).get("was_charged", false))

static func _stationary(state: Dictionary, squad: int) -> bool:
	return str(state.get("squads", {}).get(squad, {}).get("move_type", "")) == "stationary"

static func _disembarked_from(state: Dictionary, squad: int) -> int:
	var record: Dictionary = state.get("squads", {}).get(squad, {})
	if int(record.get("disembarked_turn", -1)) != int(state.get("turn", -2)):
		return -1
	return int(record.get("disembarked_from_transport", -1))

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

static func _engaged(state: Dictionary, squad: int) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		for enemy_key: Variant in state.get("squads", {}):
			var enemy := int(enemy_key)
			if int(state.squads[enemy].get("owner", -1)) == int(unit.get("owner", -2)):
				continue
			for other: Dictionary in _units(state, enemy, true):
				if Geometry.within_engagement(unit, other):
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

static func _objective_in_range(model: Dictionary, objective: Dictionary) -> bool:
	if int(model.get("wounds", 0)) <= 0 or not model.get("on_battlefield", true):
		return false
	if str(objective.get("kind", "")) == "terrain":
		return Objectives.in_range(model, objective)
	var centre := Vector2.ZERO
	var position: Variant = objective.get("position", null)
	var bounds: Variant = objective.get("bounds", null)
	if position is Vector2:
		centre = position
	elif bounds is Rect2:
		centre = (bounds as Rect2).get_center()
	var model_position: Variant = model.get("position", Vector2.ZERO)
	var distance := INF
	if model_position is Vector2:
		distance = (model_position as Vector2).distance_to(centre)
		distance = maxf(0.0, distance - Objectives.MARKER_RADIUS)
	return distance <= 3.0 + 0.001

static func _near_objective(state: Dictionary, squad: int, owner: int = -1) -> bool:
	for objective: Variant in state.get("mission", {}).get("objectives", []):
		if not objective is Dictionary:
			continue
		if owner >= 0 and int((objective as Dictionary).get("controller", -1)) != owner:
			continue
		for unit: Dictionary in _units(state, squad, true):
			if _objective_in_range(unit, objective):
				return true
	return false

static func _near_uncontrolled_objective(state: Dictionary, squad: int, owner: int) -> bool:
	for objective: Variant in state.get("mission", {}).get("objectives", []):
		if not objective is Dictionary or int((objective as Dictionary).get("controller", -1)) == owner:
			continue
		for unit: Dictionary in _units(state, squad, true):
			if _objective_in_range(unit, objective):
				return true
	return false

static func _army_has_slug(state: Dictionary, owner: int, slug: String) -> bool:
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("owner", -2)) != owner or int(unit.get("wounds", 0)) <= 0:
			continue
		if _slug(unit) == slug:
			return true
	return false

static func _wargear_ids(unit: Dictionary) -> Array[String]:
	var result: Array[String] = []
	for key: String in ["wargear", "am_loadout", "am_primary", "am_secondary"]:
		var value: Variant = unit.get(key, "")
		if value is String and not (value as String).is_empty() and value not in result:
			result.append(value)
	var saved: Variant = unit.get("saved_model_equipment", {})
	if saved is Dictionary:
		for value: Variant in (saved as Dictionary).values():
			if value is String and not (value as String).is_empty() and value not in result:
				result.append(value)
	return result

static func _has_wargear(unit: Dictionary, wargear_id: String) -> bool:
	if bool(unit.get("astra_" + wargear_id.replace("-", "_"), false)):
		return true
	return wargear_id in _wargear_ids(unit)

static func _has_kit(unit: Dictionary, kit_id: String) -> bool:
	if _has_wargear(unit, kit_id):
		return true
	return _slug(unit) in KIT_SLUGS.get(kit_id, [])

static func _squad_has_wargear(state: Dictionary, squad: int, wargear_id: String) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		if _has_wargear(unit, wargear_id):
			return true
	return false

static func _squad_has_kit(state: Dictionary, squad: int, kit_id: String) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		if _has_kit(unit, kit_id):
			return true
	return false

static func _record(state: Dictionary, key: String, index: int) -> Dictionary:
	var marks: Variant = state.get("astra_militarum", {}).get(key, {})
	if not marks is Dictionary:
		return {}
	var value: Variant = (marks as Dictionary).get(index, {})
	return value if value is Dictionary else {}

static func _mark_this_phase(state: Dictionary, key: String, index: int) -> bool:
	var record := _record(state, key, index)
	var same_turn := int(record.get("turn", -1)) == int(state.get("turn", -2))
	return same_turn and str(record.get("phase", "")) == _phase(state)

static func _roll(roller: Callable, fallback: int = 1) -> int:
	return int(roller.call()) if roller.is_valid() else fallback

static func _d3(roller: Callable) -> int:
	return clampi(_roll(roller, 1), 1, 3)

static func _d6(roller: Callable) -> int:
	return clampi(_roll(roller, 1), 1, 6)

static func _used(state: Dictionary, key: String) -> bool:
	return int(state.get("astra_militarum", {}).get("used_once", {}).get(key, 0)) > 0

static func _use(state: Dictionary, key: String) -> void:
	ensure_state(state)
	state.astra_militarum.used_once[key] = 1

static func _return_models(state: Dictionary, squad: int, count: int, keyword: String = "") -> int:
	var returned := 0
	for unit_key: Variant in state.get("units", {}):
		if returned >= count:
			break
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("squad", -1)) != squad or int(unit.get("wounds", 0)) > 0:
			continue
		if _has_keyword(unit, "CHARACTER"):
			continue
		if not keyword.is_empty() and not _has_keyword(unit, keyword):
			continue
		unit.wounds = maxi(1, int(unit.get("max_wounds", 1)))
		returned += 1
	return returned

static func _destroy_one_model(state: Dictionary, squad: int) -> int:
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("squad", -1)) == squad and int(unit.get("wounds", 0)) > 0:
			unit.wounds = 0
			return int(unit_key)
	return -1

# ---------------------------------------------------------------------------
# Combat hooks (consumed by faction_registry.gd)
# ---------------------------------------------------------------------------

static func defender_hit_modifier(state: Dictionary, target_squad: int, _melee: bool) -> int:
	if not enabled(state):
		return 0
	# Suppression Bombardment (Wyvern): suppressed units suffer -1 to Hit.
	return -1 if is_suppressed(state, target_squad) else 0

static func hit_reroll(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool, _weapon_keywords: Dictionary = {}) -> String:
	if not enabled(state) or not _squad_is_astra_militarum(state, squad):
		return "none"
	# Daring Recon (Scout Sentinels): friendly Astra Militarum re-roll Hit rolls of 1.
	var recon := _record(state, "daring_recon", _owner(state, squad))
	var recon_active := int(recon.get("turn", -1)) == int(state.get("turn", -2))
	if recon_active and int(recon.get("target", -1)) == target_squad:
		return "ones"
	# Transport Support (Taurox Prime): units that disembarked from it this turn.
	var support := _record(state, "transport_support", target_squad)
	if int(support.get("turn", -1)) == int(state.get("turn", -2)):
		var transport := int(support.get("transport", -1))
		if transport >= 0 and _disembarked_from(state, squad) == transport:
			return "failed"
	# Armoured Spearhead (Leman Russ Battle Tank): re-roll Hit rolls of 1, or the whole roll
	# when the target is within range of an objective you do not control.
	if _squad_has_slug(state, squad, "leman-russ-battle-tank"):
		var tank_owner := _owner(state, squad)
		return "failed" if _near_uncontrolled_objective(state, target_squad, tank_owner) else "ones"
	# Flak Battery (Hydra): re-roll Hit rolls against units that can FLY.
	if _squad_has_slug(state, squad, "hydra") and _squad_has_keyword(state, target_squad, "FLY"):
		return "failed"
	# Bring it Down! (Catachan Heavy Weapons Squad): re-roll Hit rolls of 1 vs MONSTER/VEHICLE.
	if _squad_has_slug(state, squad, "catachan-heavy-weapons-squad"):
		if _target_is_monster_or_vehicle(state, target_squad):
			return "ones"
	# Holy Piety (Ministorum Priest): re-roll the Hit roll in melee unless Battle-shocked.
	if melee and state.get("units", {}).has(model):
		if _slug(state.units[model]) == "astra-militarum-ministorum-priest":
			if not _battle_shocked(state, squad):
				return "failed"
	return "none"

static func wound_reroll(state: Dictionary, squad: int, _model: int, target_squad: int, _melee: bool) -> String:
	if not enabled(state) or not _squad_is_astra_militarum(state, squad):
		return "none"
	# Mobile Hunter-killers (Armoured Sentinels): re-roll the Wound roll vs MONSTER/VEHICLE.
	if _squad_has_slug(state, squad, "armoured-sentinels") and _target_is_monster_or_vehicle(state, target_squad):
		return "failed"
	# Bring it Down! (Catachan Heavy Weapons Squad): re-roll Wound rolls of 1 vs MONSTER/VEHICLE.
	if _squad_has_slug(state, squad, "catachan-heavy-weapons-squad") and _target_is_monster_or_vehicle(state, target_squad):
		return "ones"
	# Storm Troopers (Tempestus Scions): re-roll Wound rolls of 1; whole roll vs objective holders.
	if _squad_has_slug(state, squad, "tempestus-scions"):
		return "failed" if _near_objective(state, target_squad) else "ones"
	return "none"

static func attacker_wound_modifier(state: Dictionary, squad: int, _model: int, _target_squad: int, melee: bool) -> int:
	if not enabled(state) or not melee or not _squad_has_slug(state, squad, "catachan-jungle-fighters"):
		return 0
	# Jungle Fighters: +1 to Wound after a Charge move or when charged this turn.
	if _charged(state, squad) or _was_charged(state, squad):
		return 1
	return 0

static func apply_weapon_bonuses(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool, profile: Dictionary) -> void:
	if not enabled(state) or not _squad_is_astra_militarum(state, squad):
		return
	if not profile.has("keywords"):
		profile["keywords"] = {}
	var keywords: Dictionary = profile.get("keywords", {})
	var weapon_name := str(profile.get("name", "")).to_lower()
	# Senior Officer (Cadian Castellan leading): ranged weapons have Sustained Hits 1.
	if not melee and _leading(state, squad, "cadian-castellan"):
		keywords["sustained-hits"] = maxi(1, int(keywords.get("sustained-hits", 0)))
	# Tempestor Prime: ranged weapons in the unit have Sustained Hits 1.
	if not melee and _squad_has_slug(state, squad, "militarum-tempestus-command-squad"):
		keywords["sustained-hits"] = maxi(1, int(keywords.get("sustained-hits", 0)))
	# War Hymns (Ministorum Priest leading): melee weapons have Sustained Hits 1.
	if melee and _leading(state, squad, "astra-militarum-ministorum-priest"):
		keywords["sustained-hits"] = maxi(1, int(keywords.get("sustained-hits", 0)))
	# Leading the Charge (Lord Marshal Dreir): melee weapons have Devastating Wounds.
	if melee and _squad_has_slug(state, squad, "lord-marshal-dreir") and _charged(state, squad):
		keywords["devastating-wounds"] = true
	# Gung-ho Command (Catachan Command Squad with an Officer): ranged weapons have Assault.
	if not melee and _squad_has_slug(state, squad, "catachan-command-squad") and _squad_has_officer(state, squad):
		keywords["assault"] = true
	# Rearm, Reload, Fire (Field Ordnance Battery under an Order, stationary): Heavy gets Sustained Hits 1.
	if not melee and _squad_has_slug(state, squad, "field-ordnance-battery"):
		var ordered := not str(state.get("astra_militarum", {}).get("orders", {}).get(squad, "")).is_empty()
		if ordered and _stationary(state, squad) and bool(keywords.get("heavy", false)):
			keywords["sustained-hits"] = maxi(1, int(keywords.get("sustained-hits", 0)))
	# Ratling Battlemutt: ranged weapons have Lethal Hits while the token is spent.
	if not melee and _squad_has_kit(state, squad, "ratling-battlemutt"):
		if _mark_this_phase(state, "ratling_battlemutt", squad):
			keywords["lethal-hits"] = true
	# Titan-killer (Shadowsword volcano cannon) vs MONSTER/VEHICLE.
	if not melee and weapon_name.contains("volcano cannon"):
		if _target_is_monster_or_vehicle(state, target_squad):
			keywords["devastating-wounds"] = true
	# Mow Down the Enemy (Leman Russ Punisher gatling cannon) vs non-MONSTER/VEHICLE.
	if not melee and weapon_name.contains("punisher gatling cannon"):
		if not _target_is_monster_or_vehicle(state, target_squad):
			keywords["devastating-wounds"] = true
	# Withering Hail (Leman Russ Exterminator): friendly Astra Militarum attacks gain AP -1.
	var hail := _record(state, "withering_hail", target_squad)
	if int(hail.get("turn", -1)) == int(state.get("turn", -2)):
		profile["ap"] = int(profile.get("ap", 0)) - 1
	# Point-blank Barrage (Ogryn Squad): ranged attacks against the closest target gain AP -1.
	if not melee and _squad_has_slug(state, squad, "ogryn-squad"):
		if _is_closest_target(state, model, target_squad):
			profile["ap"] = int(profile.get("ap", 0)) - 1
	profile["keywords"] = keywords

static func free_damage_reroll(state: Dictionary, model: int, _target_squad: int, melee: bool) -> bool:
	if not enabled(state) or melee or not state.get("units", {}).has(model):
		return false
	# Called Shots (Rogal Dorn Commander): one Damage roll per shooting activation.
	if _slug(state.units[model]) != "rogal-dorn-commander":
		return false
	return _mark_this_phase(state, "called_shots", model)

static func damage_reduction(state: Dictionary, model_id: int, damage_kind: String) -> int:
	if not enabled(state) or damage_kind != "normal" or not state.get("units", {}).has(model_id):
		return 0
	var unit: Dictionary = state.units[model_id]
	# Wall of Muscle (Bullgryn Squad): subtract 1 from the Damage characteristic.
	if _slug(unit) == "bullgryn-squad":
		return 1
	# Urban Warfare (Leman Russ Eradicator) with the Benefit of Cover.
	if _slug(unit) == "leman-russ-eradicator" and bool(unit.get("astra_benefit_of_cover", false)):
		return 1
	return 0

static func invulnerable_save_override(state: Dictionary, unit: Dictionary, _melee: bool) -> int:
	if not enabled(state) or unit.is_empty():
		return 0
	var best := 0
	# Brute Shield: bearer has a 4+ invulnerable save.
	if _has_wargear(unit, "brute-shield"):
		best = 4
	# Psychic Barrier: 4+ invulnerable save until the end of the phase.
	var squad := int(unit.get("squad", -1))
	if _mark_this_phase(state, "psychic_barrier", squad):
		best = 4 if best == 0 else mini(best, 4)
	# Omnissiah's Blessing: selected Vehicle has a 4+ invulnerable save.
	if bool(unit.get("astra_omnissiah_blessing", false)):
		best = 4 if best == 0 else mini(best, 4)
	return best

static func feels_no_pain_for_unit(state: Dictionary, unit: Dictionary) -> Array:
	var result: Array = []
	if not enabled(state) or unit.is_empty():
		return result
	var squad := int(unit.get("squad", -1))
	# Malign Wardings (Primaris Psyker leading): 4+ Feel No Pain against Psychic Attacks.
	if _leading(state, squad, "primaris-psyker"):
		result.append({"target": 4, "against": "psychic"})
	# Alchemyk Counteragents: 6+ Feel No Pain against mortal wounds.
	if _has_kit(unit, "alchemyk-counteragents"):
		result.append({"target": 6, "against": "mortal"})
	# Ogryn Bodyguard: OFFICER models in the same unit have Feel No Pain 4+.
	if _has_keyword(unit, "OFFICER") and _squad_has_slug(state, squad, "ogryn-bodyguard"):
		result.append({"target": 4, "against": "any"})
	return result

static func oc_bonus(state: Dictionary, model_id: int) -> int:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return 0
	var unit: Dictionary = state.units[model_id]
	var squad := int(unit.get("squad", -1))
	var bonus := 0
	# Regimental Standard: +1 Objective Control for the bearer's unit.
	if _has_kit(unit, "regimental-standard"):
		bonus += 1
	# Rapid Strike Vehicle (Centaur RSV): +1 per 3 embarked models.
	if _slug(unit) == "centaur-rsv" and not _battle_shocked(state, squad):
		bonus += floori(float(_embarked_models(state, model_id)) / 3.0)
	return bonus

static func move_penalty(state: Dictionary, squad: int) -> float:
	if not enabled(state):
		return 0.0
	# Earthshaker Rounds (Basilisk): shaken units subtract 2" from Move.
	return -2.0 if bool(_record(state, "shaken", squad).get("active", false)) else 0.0

static func charge_modifier(state: Dictionary, squad: int) -> int:
	if not enabled(state):
		return 0
	# Earthshaker Rounds (Basilisk): shaken units subtract 2 from Charge rolls.
	return -2 if bool(_record(state, "shaken", squad).get("active", false)) else 0

static func shoot_after_fallback(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Get Back in the Fight (Cadian Castellan leading).
	if _leading(state, squad, "cadian-castellan"):
		return true
	# Horsemasters (Attilan Rough Riders) and Icon of Discipline (Commissar Graves on Foot).
	if _squad_has_slug(state, squad, "attilan-rough-riders"):
		return true
	return _squad_has_slug(state, squad, "commissar-graves-on-foot")

static func charge_after_fallback(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# Horsemasters (Attilan Rough Riders) and Icon of Discipline (Commissar Graves on Foot).
	if _squad_has_slug(state, squad, "attilan-rough-riders"):
		return true
	return _squad_has_slug(state, squad, "commissar-graves-on-foot")

static func charge_blocked(state: Dictionary, squad: int) -> bool:
	if not enabled(state):
		return false
	# After a datasheet move (Shoot Sharp and Scarper, Like Fighting a Shadow, Convoy Escort).
	var record := _record(state, "no_charge", squad)
	return int(record.get("turn", -1)) == int(state.get("turn", -2))

static func unit_has_cover(state: Dictionary, target_squad: int) -> bool:
	if not enabled(state):
		return false
	# Tanith Camo-cloaks (Gaunt's Ghosts): models in this unit have the Benefit of Cover.
	return _squad_has_slug(state, target_squad, "gaunts-ghosts")

static func slabshield_wounds(state: Dictionary, model_id: int) -> int:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return 0
	var unit: Dictionary = state.units[model_id]
	if not _has_wargear(unit, "slabshield"):
		return 0
	# Slabshield: the bearer's Wounds characteristic is 4 (Bullgryn) or 7 (Ogryn Bodyguard).
	if _slug(unit) == "bullgryn-squad":
		return 4
	if _slug(unit) == "ogryn-bodyguard":
		return 7
	return 0

static func demolition_gear_grants_grenades(state: Dictionary, squad: int) -> bool:
	# Demolition Gear: the bearer's unit has the Grenades keyword.
	return enabled(state) and _squad_has_kit(state, squad, "demolition-gear")

static func ratling_battlemutt(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_kit(state, squad, "ratling-battlemutt"):
		return {"error": "Ratling Battlemutt requires Ratlings."}
	if _phase(state) != "shooting" or not _owner_is_active(state, _owner(state, squad)):
		return {"error": "Ratling Battlemutt is used when the unit is selected to shoot."}
	if _used(state, "ratling-battlemutt:%d" % squad):
		return {"error": "This Ratling Battlemutt has already been used."}
	_use(state, "ratling-battlemutt:%d" % squad)
	ensure_state(state)
	state.astra_militarum.ratling_battlemutt[squad] = {
		"turn": int(state.get("turn", 0)), "phase": _phase(state),
	}
	return {"ok": true, "lethal_hits": true}

static func one_man_army(state: Dictionary, squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "sly-marbo"):
		return {"error": "One-man Army requires Sly Marbo."}
	if _phase(state) != "shooting" or not _opponent_active(state, _owner(state, squad)):
		return {"error": "One-man Army is used in your opponent's Shooting phase."}
	if not _squad_has_keyword(state, target_squad, "REGIMENT"):
		return {"error": "One-man Army requires a friendly Regiment unit within 3\"."}
	if not _within_range(state, squad, target_squad, 3.0):
		return {"error": "One-man Army requires a friendly Regiment unit within 3\"."}
	var token := "one-man-army:%d:%d" % [squad, int(state.get("turn", 0))]
	if _used(state, token):
		return {"error": "One-man Army has already been used this turn."}
	_use(state, token)
	return {"ok": true, "target_restriction": "attacking-unit"}

static func melee_attack_bonus(state: Dictionary, model: int, weapon: Variant) -> int:
	if not enabled(state) or not state.get("units", {}).has(model):
		return 0
	var unit: Dictionary = state.units[model]
	# Vengeance for the Omnissiah: Enginseer axe has 6 Attacks after a Vehicle is destroyed.
	if _slug(unit) != "astra-militarum-tech-priest-enginseer":
		return 0
	if not bool(_record(state, "vengeance", int(unit.get("squad", -1))).get("active", false)):
		return 0
	var attacks := 1
	if weapon is Dictionary:
		attacks = maxi(0, int((weapon as Dictionary).get("attacks", 1)))
	return maxi(0, 6 - attacks)

# ---------------------------------------------------------------------------
# Movement, phase and stratagem hooks
# ---------------------------------------------------------------------------

static func stratagem_cp_discount(state: Dictionary, player: int, squad: int, stratagem_id: String = "") -> int:
	if not enabled(state):
		return 0
	# Grenadiers (Krieg Combat Engineers): Explosives for 0CP once per turn.
	if stratagem_id == "explosives" and _squad_has_slug(state, squad, "krieg-combat-engineers"):
		if not _used(state, "grenadiers:%d:%d" % [player, int(state.get("turn", 0))]):
			return 1
		return 0
	# Tactical Genius (Ursula Creed): once per battle round, -1 CP for a Regiment unit.
	if _owner(state, squad) != player or not _squad_has_keyword(state, squad, "REGIMENT"):
		return 0
	if not tactical_genius(state, player, squad):
		return 0
	return 1

static func consume_stratagem_cp_discount(state: Dictionary, player: int, squad: int, stratagem_id: String = "") -> void:
	if not enabled(state):
		return
	if stratagem_id == "explosives" and _squad_has_slug(state, squad, "krieg-combat-engineers"):
		_use(state, "grenadiers:%d:%d" % [player, int(state.get("turn", 0))])
		return
	_use(state, "tactical-genius:%d:%d" % [player, int(state.get("battle_round", 1))])

# ---------------------------------------------------------------------------
# Lifecycle
# ---------------------------------------------------------------------------

static func start_battle_round(state: Dictionary) -> void:
	if not enabled(state):
		return
	ensure_state(state)

static func start_command(state: Dictionary) -> void:
	if not enabled(state):
		return
	ensure_state(state)
	# Omnissiah's Blessing lasts until the start of your next Command phase.
	var active := int(state.get("active", -1))
	for unit_key: Variant in state.get("units", {}):
		if int(state.units[unit_key].get("owner", -2)) == active:
			state.units[unit_key].erase("astra_omnissiah_blessing")
	# Warrior Elite lasts until the start of your next Command phase.
	for squad_key: Variant in state.astra_militarum.warrior_elite.keys().duplicate():
		if _owner(state, int(squad_key)) == active:
			state.astra_militarum.warrior_elite.erase(int(squad_key))

static func start_shooting_phase(state: Dictionary, owner: int) -> void:
	if not enabled(state):
		return
	ensure_state(state)
	# These marks last until the start of the owning player's next Shooting phase.
	for key: String in ["suppressed", "scattered", "shaken", "staggered"]:
		var marks: Dictionary = state.astra_militarum[key]
		for squad_key: Variant in marks.keys().duplicate():
			if int(marks[squad_key].get("owner", -1)) == owner:
				marks.erase(squad_key)

static func end_phase(state: Dictionary) -> void:
	if not enabled(state):
		return
	ensure_state(state)
	for key: String in [
		"withering_hail", "transport_support", "ratling_battlemutt",
		"daring_recon", "called_shots",
	]:
		state.astra_militarum[key] = {}
	remove_contested_vox_beacons(state)

static func remove_contested_vox_beacons(state: Dictionary) -> int:
	if not enabled(state):
		return 0
	ensure_state(state)
	var kept: Array = []
	var removed := 0
	for beacon: Variant in state.astra_militarum.vox_beacons:
		if not beacon is Dictionary:
			continue
		var position: Variant = (beacon as Dictionary).get("position", null)
		var owner := int((beacon as Dictionary).get("owner", -1))
		var contested := false
		if position is Vector2:
			for squad_key: Variant in state.get("squads", {}):
				if contested:
					break
				var squad := int(squad_key)
				if int(state.squads[squad].get("owner", -1)) == owner:
					continue
				for unit: Dictionary in _units(state, squad, true):
					var unit_position: Variant = unit.get("position", Vector2.ZERO)
					if not unit_position is Vector2:
						continue
					var radius := float(unit.get("base", {}).get("radius_inches", 0.0))
					var distance := (unit_position as Vector2).distance_to(position)
					if maxf(0.0, distance - radius) <= 1.0 + 0.001:
						contested = true
						break
		if contested:
			removed += 1
		else:
			kept.append(beacon)
	state.astra_militarum.vox_beacons = kept
	return removed

static func end_turn(state: Dictionary) -> void:
	if not enabled(state):
		return
	ensure_state(state)
	state.astra_militarum.called_shots = {}
	state.astra_militarum.no_charge = {}

# ---------------------------------------------------------------------------
# Voice of Command data (state only)
# ---------------------------------------------------------------------------

static func order_range_inches(state: Dictionary, officer_model_id: int) -> float:
	if not enabled(state) or not state.get("units", {}).has(officer_model_id):
		return 0.0
	var officer: Dictionary = state.units[officer_model_id]
	var squad := int(officer.get("squad", -1))
	# Master Vox: the Officer in the bearer's unit can issue Orders up to 24" away.
	if _squad_has_kit(state, squad, "master-vox"):
		return 24.0
	# Vox-net (Leman Russ Commander / Rogal Dorn Commander): up to 12" away.
	if _slug(officer) in ["leman-russ-commander", "rogal-dorn-commander"]:
		return 12.0
	return 0.0

static func order_limit(state: Dictionary, squad: int, base: int) -> int:
	if not enabled(state):
		return base
	var limit := base
	# Command Rod (Tempestus Command Squad): two different Orders while leading.
	if _squad_has_kit(state, squad, "command-rod"):
		limit = maxi(limit, 2)
	# Lord Castellan (Ursula Creed leading): two different Orders while leading.
	if _leading(state, squad, "ursula-creed"):
		limit = maxi(limit, 2)
	return limit

static func servo_scribes_available(state: Dictionary, squad: int) -> bool:
	# Servo-scribes: once per battle, issue one additional Order.
	if not enabled(state) or not _squad_has_kit(state, squad, "servo-scribes"):
		return false
	return not _used(state, "servo-scribes:%d" % squad)

static func servo_scribes_extra_order(state: Dictionary, squad: int) -> Dictionary:
	if not servo_scribes_available(state, squad):
		return {"error": "Servo-scribes is not available."}
	_use(state, "servo-scribes:%d" % squad)
	return {"ok": true, "extra_orders": 1}

static func independent_operatives(state: Dictionary, squad: int) -> bool:
	# Independent Operatives (Cadian Recon Squad): Orders persist until replaced.
	return enabled(state) and _squad_has_slug(state, squad, "cadian-recon-squad")

static func grim_determination(state: Dictionary, squad: int) -> bool:
	# Grim Determination (Krieg Command Squad with an Officer).
	if not enabled(state) or not _squad_has_slug(state, squad, "krieg-command-squad"):
		return false
	return _squad_has_officer(state, squad)

static func mobile_command_vehicle_source(state: Dictionary, transport_squad: int) -> Dictionary:
	# Mobile Command Vehicle (Chimera): an embarked Officer may issue Orders.
	if not enabled(state) or not _squad_has_slug(state, transport_squad, "chimera"):
		return {"error": "Mobile Command Vehicle requires a Chimera."}
	for unit: Dictionary in _units(state, transport_squad, true):
		if _has_keyword(unit, "OFFICER"):
			return {"ok": true, "origin_squad": transport_squad, "on_battlefield": false}
	return {"ok": true, "origin_squad": transport_squad, "embarked_only": true}

static func vox_relay_beacon_in_range(state: Dictionary, target_squad: int) -> bool:
	if not enabled(state):
		return false
	var beacons: Variant = state.get("astra_militarum", {}).get("vox_beacons", [])
	if not beacons is Array:
		return false
	for beacon: Variant in beacons:
		if not beacon is Dictionary:
			continue
		var position: Variant = (beacon as Dictionary).get("position", null)
		if not position is Vector2:
			continue
		for unit: Dictionary in _units(state, target_squad, true):
			var model_position: Variant = unit.get("position", Vector2.ZERO)
			if model_position is Vector2 and (model_position as Vector2).distance_to(position) <= VOX_BEACON_INCHES + 0.001:
				return true
	return false

static func set_up_vox_relay_beacon(state: Dictionary, squad: int, position: Vector2) -> Dictionary:
	if not enabled(state) or not _squad_has_kit(state, squad, "vox-relay-beacon"):
		return {"error": "Vox-relay Beacon requires a Cadian Recon Squad."}
	ensure_state(state)
	state.astra_militarum.vox_beacons.append({
		"position": position, "owner": _owner(state, squad), "squad": squad,
	})
	return {"ok": true}

# ---------------------------------------------------------------------------
# Leman Russ and Baneblade chassis
# ---------------------------------------------------------------------------

static func gung_ho_executioners_hit_bonus(state: Dictionary, model_id: int, target_squad: int, weapon_id: String) -> int:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return 0
	# Gung-ho Executioners: +1 Hit with the executioner plasma cannon vs Below Half-strength.
	if _slug(state.units[model_id]) != "leman-russ-executioner":
		return 0
	if not weapon_id.is_empty() and weapon_id != "executioner-plasma-cannon":
		return 0
	return 1 if _below_half_strength(state, target_squad) else 0

static func tank_killer_wound_reroll(state: Dictionary, model_id: int, target_squad: int, weapon_id: String) -> String:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return "none"
	# Tank-killer: Vanquisher battle cannon re-rolls the Wound roll vs MONSTER/VEHICLE.
	if _slug(state.units[model_id]) != "leman-russ-vanquisher":
		return "none"
	if not weapon_id.is_empty() and weapon_id != "vanquisher-battle-cannon":
		return "none"
	return "failed" if _target_is_monster_or_vehicle(state, target_squad) else "none"

static func line_breaker_allows_engaged_target(state: Dictionary, squad: int, target_squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "leman-russ-demolisher"):
		return false
	var owner := _owner(state, squad)
	var engaged := _within_range(state, squad, target_squad, 2.0)
	if not engaged:
		return false
	# Only when no other friendly unit is also within Engagement Range of that enemy unit.
	for squad_key: Variant in state.get("squads", {}):
		var other := int(squad_key)
		if other == squad or int(state.squads[other].get("owner", -1)) != owner:
			continue
		if _within_range(state, other, target_squad, 2.0):
			return false
	return true

static func line_breaker_ignores_engagement_hit_penalty(state: Dictionary, squad: int, melee: bool) -> bool:
	if not enabled(state) or melee:
		return false
	if _squad_has_slug(state, squad, "leman-russ-demolisher"):
		return true
	return _squad_has_slug(state, squad, "hellhammer")

static func close_range_titan_killer_half_range(state: Dictionary, model_id: int, target_squad: int, weapon_id: String) -> bool:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return false
	# Close-range Titan Killer (Doomhammer magma cannon): always within half range.
	if _slug(state.units[model_id]) != "doomhammer":
		return false
	if not weapon_id.is_empty() and weapon_id != "magma-cannon":
		return false
	return _target_is_monster_or_vehicle(state, target_squad)

static func rolling_fortress_cover(state: Dictionary, target_model_id: int, blocked_by_baneblade: bool) -> bool:
	if not enabled(state) or not blocked_by_baneblade or not state.get("units", {}).has(target_model_id):
		return false
	var model: Dictionary = state.units[target_model_id]
	if not _has_keyword(model, "ASTRA MILITARUM"):
		return false
	return _army_has_slug(state, int(model.get("owner", -1)), "baneblade")

static func armour_obliteration_deadly_demise_threshold(state: Dictionary, model_id: int) -> int:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return 6
	# Armour Obliteration (Banesword quake cannon): Deadly Demise inflicts mortal wounds on a 3+.
	return 3 if _slug(state.units[model_id]) == "banesword" else 6

static func ablative_plating_available(state: Dictionary, model_id: int) -> bool:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return false
	# Ablative Plating (Rogal Dorn Battle Tank): once per battle.
	if _slug(state.units[model_id]) != "rogal-dorn-battle-tank":
		return false
	return not _used(state, "ablative:%d" % model_id)

static func use_ablative_plating(state: Dictionary, model_id: int) -> Dictionary:
	if not ablative_plating_available(state, model_id):
		return {"error": "Ablative Plating is not available."}
	_use(state, "ablative:%d" % model_id)
	return {"ok": true, "damage": 0}

static func urban_warfare_damage_reduction(state: Dictionary, model_id: int, damage: int) -> int:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return damage
	var model: Dictionary = state.units[model_id]
	if _slug(model) != "leman-russ-eradicator" or not bool(model.get("astra_benefit_of_cover", false)):
		return damage
	return maxi(1, damage - 1)

static func tremor_quake_affected_squads(state: Dictionary, target_squad: int) -> Array[int]:
	var result: Array[int] = [target_squad]
	if not enabled(state):
		return result
	for squad_key: Variant in state.get("squads", {}):
		var squad := int(squad_key)
		if squad == target_squad:
			continue
		if int(state.squads[squad].get("owner", -1)) == _owner(state, target_squad):
			continue
		if not _squad_has_keyword(state, squad, "INFANTRY"):
			continue
		if _within_range(state, target_squad, squad, 3.0):
			result.append(squad)
	result.sort()
	return result

static func concussive_wave_affected_squads(state: Dictionary, target_squad: int) -> Array[int]:
	var result: Array[int] = [target_squad]
	if not enabled(state):
		return result
	for squad_key: Variant in state.get("squads", {}):
		var squad := int(squad_key)
		if squad == target_squad:
			continue
		if int(state.squads[squad].get("owner", -1)) == _owner(state, target_squad):
			continue
		if _within_range(state, target_squad, squad, 3.0):
			result.append(squad)
	result.sort()
	return result

static func concussive_wave_struck(roller: Callable) -> bool:
	return _d6(roller) >= 5

static func concussive_wave_mortal_wounds(roller: Callable) -> int:
	return _d3(roller)

static func mount_up_available(state: Dictionary, transport_squad: int, target_squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, transport_squad, "stormlord"):
		return false
	if _phase(state) != "movement" or not _opponent_active(state, _owner(state, transport_squad)):
		return false
	if not _embarked_squads(state, transport_squad).is_empty():
		return false
	if _engaged(state, target_squad):
		return false
	if not _squad_has_keyword(state, target_squad, "INFANTRY"):
		return false
	if not _squad_has_keyword(state, target_squad, "ASTRA MILITARUM"):
		return false
	if _squad_has_keyword(state, target_squad, "ARTILLERY"):
		return false
	for unit: Dictionary in _units(state, target_squad, true):
		for transport: Dictionary in _units(state, transport_squad, true):
			if Geometry.edge(unit, transport) > MOUNT_UP_INCHES + 0.001:
				return false
	return true

static func deathstrike_marker(state: Dictionary, model_id: int) -> Dictionary:
	var record := _record(state, "deathstrike", model_id)
	return record if record.has("position") else {}

static func designate_deathstrike_target(state: Dictionary, model_id: int, position: Vector2) -> Dictionary:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return {"error": "Deathstrike Missile requires a Deathstrike model."}
	if _slug(state.units[model_id]) != "deathstrike":
		return {"error": "Deathstrike Missile requires a Deathstrike model."}
	var squad := int(state.units[model_id].get("squad", -1))
	if _phase(state) != "shooting" or not _owner_is_active(state, _owner(state, squad)):
		return {"error": "Deathstrike Missile is used in your Shooting phase."}
	if _used_weapon(state, model_id, "deathstrike-missile"):
		return {"error": "This model has already shot its Deathstrike missile."}
	ensure_state(state)
	state.astra_militarum.deathstrike[model_id] = {
		"position": position, "turn": int(state.get("turn", 0)), "phase": _phase(state),
	}
	return {"ok": true, "position": position}

static func adjust_deathstrike_target(state: Dictionary, model_id: int, position: Vector2) -> Dictionary:
	if deathstrike_marker(state, model_id).is_empty():
		return {"error": "No Deathstrike Target marker to adjust."}
	return designate_deathstrike_target(state, model_id, position)

static func plasma_warhead_available(state: Dictionary, model_id: int) -> bool:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return false
	# Plasma Warhead: your Shooting phase, Remained Stationary, missile not yet fired this battle,
	# and no marker action this phase.
	var squad := int(state.units[model_id].get("squad", -1))
	if _phase(state) != "shooting" or not _owner_is_active(state, _owner(state, squad)):
		return false
	if not _stationary(state, squad) or _used_weapon(state, model_id, "plasma-warhead"):
		return false
	var marker := deathstrike_marker(state, model_id)
	if int(marker.get("turn", -1)) == int(state.get("turn", -2)):
		return str(marker.get("phase", "")) != _phase(state)
	return true

static func plasma_warhead_targets(state: Dictionary, model_id: int) -> Array[int]:
	var result: Array[int] = []
	if not plasma_warhead_available(state, model_id):
		return result
	var marker := deathstrike_marker(state, model_id)
	if marker.is_empty():
		return result
	var centre: Vector2 = marker.get("position", Vector2.ZERO)
	var owner := int(state.units[model_id].get("owner", -1))
	for squad_key: Variant in state.get("squads", {}):
		var squad := int(squad_key)
		if int(state.squads[squad].get("owner", -1)) == owner:
			continue
		for unit: Dictionary in _units(state, squad, true):
			var position: Variant = unit.get("position", Vector2.ZERO)
			if not position is Vector2:
				continue
			var distance := (position as Vector2).distance_to(centre)
			var radius := float(unit.get("base", {}).get("radius_inches", 0.0))
			if maxf(0.0, distance - radius) <= 6.0 + 0.001:
				result.append(squad)
				break
	result.sort()
	return result

static func _used_weapon(state: Dictionary, model_id: int, weapon_id: String) -> bool:
	if not state.get("units", {}).has(model_id):
		return false
	var used: Variant = state.units[model_id].get("one_shot_weapons_used", {})
	return used is Dictionary and bool((used as Dictionary).get(weapon_id, false))

# ---------------------------------------------------------------------------
# Artillery, suppression and target marks
# ---------------------------------------------------------------------------

static func flush_them_out(state: Dictionary, squad: int, target_squad: int, hit: bool = true) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "hellhound"):
		return {"error": "Flush Them Out requires a Hellhound."}
	if not hit:
		return {"ok": true, "scattered": false}
	ensure_state(state)
	state.astra_militarum.scattered[target_squad] = {
		"active": true, "turn": int(state.get("turn", 0)), "owner": _owner(state, squad),
	}
	return {"ok": true, "scattered": true}

static func is_scattered(state: Dictionary, target_squad: int) -> bool:
	return enabled(state) and bool(_record(state, "scattered", target_squad).get("active", false))

static func earthshaker_rounds(state: Dictionary, squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "basilisk"):
		return {"error": "Earthshaker Rounds requires a Basilisk."}
	if not _squad_has_keyword(state, target_squad, "INFANTRY"):
		return {"error": "Earthshaker Rounds only shakes INFANTRY."}
	ensure_state(state)
	state.astra_militarum.shaken[target_squad] = {
		"active": true, "turn": int(state.get("turn", 0)), "owner": _owner(state, squad),
	}
	return {"ok": true, "shaken": true}

static func is_shaken(state: Dictionary, target_squad: int) -> bool:
	return enabled(state) and bool(_record(state, "shaken", target_squad).get("active", false))

static func suppression_bombardment(state: Dictionary, squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "wyvern"):
		return {"error": "Suppression Bombardment requires a Wyvern."}
	if _target_is_monster_or_vehicle(state, target_squad):
		return {"error": "Suppression Bombardment cannot target MONSTER or VEHICLE units."}
	ensure_state(state)
	state.astra_militarum.suppressed[target_squad] = {
		"active": true, "turn": int(state.get("turn", 0)), "owner": _owner(state, squad),
	}
	return {"ok": true, "suppressed": true}

static func is_suppressed(state: Dictionary, target_squad: int) -> bool:
	return enabled(state) and bool(_record(state, "suppressed", target_squad).get("active", false))

static func furious_barrage(state: Dictionary, squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "manticore"):
		return {"error": "Furious Barrage requires a Manticore."}
	if _target_is_monster_or_vehicle(state, target_squad):
		return {"error": "Furious Barrage cannot target MONSTER or VEHICLE units."}
	ensure_state(state)
	state.astra_militarum.staggered[target_squad] = {
		"active": true, "turn": int(state.get("turn", 0)), "owner": _owner(state, squad),
	}
	return {"ok": true, "staggered": true}

static func is_staggered(state: Dictionary, target_squad: int) -> bool:
	return enabled(state) and bool(_record(state, "staggered", target_squad).get("active", false))

static func furious_barrage_objective_control(state: Dictionary, model_id: int, base: int) -> int:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return base
	var squad := int(state.units[model_id].get("squad", -1))
	# Staggered: subtract 1 from Objective Control to a minimum of 1.
	return maxi(1, base - 1) if is_staggered(state, squad) else base

static func remorseless_barrage(state: Dictionary, target_squad: int, infantry_rocket_hit: bool = false) -> int:
	if not enabled(state):
		return 0
	# Remorseless Barrage (Artillery Team): Battle-shock test, -1 for INFANTRY hit by rockets.
	if infantry_rocket_hit and _squad_has_keyword(state, target_squad, "INFANTRY"):
		return -1
	return 0

static func withering_hail(state: Dictionary, squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "leman-russ-exterminator"):
		return {"error": "Withering Hail requires a Leman Russ Exterminator."}
	ensure_state(state)
	state.astra_militarum.withering_hail[target_squad] = {
		"turn": int(state.get("turn", 0)), "owner": _owner(state, squad),
	}
	return {"ok": true}

static func _target_is_monster_or_vehicle(state: Dictionary, target_squad: int) -> bool:
	if _squad_has_keyword(state, target_squad, "MONSTER"):
		return true
	return _squad_has_keyword(state, target_squad, "VEHICLE")

static func _embarked_models(state: Dictionary, transport_model_id: int) -> int:
	var count := 0
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("embarked_transport", -1)) == transport_model_id and int(unit.get("wounds", 0)) > 0:
			count += 1
	return count

static func _embarked_squads(state: Dictionary, transport_squad: int) -> Array[int]:
	var result: Array[int] = []
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("embarked_transport", -1)) < 0 or int(unit.get("wounds", 0)) <= 0:
			continue
		var transport: Dictionary = state.units.get(int(unit.get("embarked_transport", -1)), {})
		if int(transport.get("squad", -1)) != transport_squad:
			continue
		var squad := int(unit.get("squad", -1))
		if squad not in result:
			result.append(squad)
	return result

# ---------------------------------------------------------------------------
# Transports, reserve windows and reactive moves
# ---------------------------------------------------------------------------

static func rapid_deployment_allows_disembark_after_advance(state: Dictionary, transport_squad: int) -> bool:
	# Rapid Deployment (Taurox): units can disembark after it Advanced (shock disembark).
	return enabled(state) and _squad_has_slug(state, transport_squad, "taurox")

static func airborne_insertion_available(state: Dictionary, transport_squad: int) -> bool:
	# Airborne Insertion (Valkyrie): end of the opponent's Movement phase.
	if not enabled(state) or not _squad_has_slug(state, transport_squad, "valkyrie"):
		return false
	return _phase(state) == "movement" and _opponent_active(state, _owner(state, transport_squad))

static func precision_drop(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "tempestus-aquilons"):
		return {"error": "Precision Drop requires Tempestus Aquilons."}
	ensure_state(state)
	return {"ok": true, "minimum_distance": SENTRY_DEEP_STRIKE_INCHES, "cannot_charge": true}

static func servo_sentry_available(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "tempestus-aquilons"):
		return {"error": "Servo-sentry requires Tempestus Aquilons."}
	ensure_state(state)
	state.astra_militarum.servo_sentry[squad] = {"turn": int(state.get("turn", 0))}
	return {
		"ok": true,
		"sentry_weapons": ["sentry-flamer", "sentry-grenade-launcher", "sentry-hot-shot-volley-gun"],
	}

static func covert_stealth_team(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "gaunts-ghosts"):
		return {"error": "Covert Stealth Team requires Gaunt's Ghosts."}
	if _engaged(state, squad):
		return {"error": "Covert Stealth Team requires an unengaged unit."}
	ensure_state(state)
	state.astra_militarum.covert_stealth[squad] = {
		"turn": int(state.get("turn", 0)), "deep_strike": true,
	}
	return {"ok": true, "strategic_reserves": true, "deep_strike": true, "ingress_required": true}

static func screening_line_available(state: Dictionary, squad: int, enemy_squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "death-riders"):
		return false
	if _phase(state) != "movement" or not _opponent_active(state, _owner(state, squad)):
		return false
	if _engaged(state, squad):
		return false
	return _within_range(state, squad, enemy_squad, SCREENING_LINE_INCHES)

static func screening_line_move(state: Dictionary, squad: int) -> Dictionary:
	var record := _record(state, "screening", squad)
	if int(record.get("turn", -1)) == int(state.get("turn", -2)):
		return {"error": "Screening Line has already moved this turn."}
	ensure_state(state)
	state.astra_militarum.screening[squad] = {"turn": int(state.get("turn", 0))}
	return {"ok": true, "distance": SCREENING_MOVE_INCHES, "move_type": "normal"}

static func shoot_sharp_and_scarper_move(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "ratlings"):
		return {"error": "Shoot Sharp and Scarper requires Ratlings."}
	if _phase(state) != "shooting" or not _owner_is_active(state, _owner(state, squad)):
		return {"error": "Shoot Sharp and Scarper is used after shooting in your Shooting phase."}
	if _engaged(state, squad):
		return {"error": "Shoot Sharp and Scarper requires an unengaged unit."}
	return _after_shoot_move(state, squad, "shoot-sharp-and-scarper")

static func like_fighting_a_shadow_move(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "sly-marbo"):
		return {"error": "Like Fighting a Shadow requires Sly Marbo."}
	if _phase(state) != "shooting" or not _owner_is_active(state, _owner(state, squad)):
		return {"error": "Like Fighting a Shadow is used after shooting in your Shooting phase."}
	if _engaged(state, squad):
		return {"error": "Like Fighting a Shadow requires an unengaged model."}
	return _after_shoot_move(state, squad, "like-fighting-a-shadow")

static func convoy_escort_vehicle_move(state: Dictionary, squad: int, roller: Callable) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "hippogriff-afv"):
		return {"error": "Convoy Escort Vehicle requires a Hippogriff AFV."}
	if _phase(state) != "shooting" or not _owner_is_active(state, _owner(state, squad)):
		return {"error": "Convoy Escort Vehicle is used after shooting in your Shooting phase."}
	return _after_shoot_move(state, squad, "convoy-escort-vehicle", float(_d6(roller)))

static func _after_shoot_move(state: Dictionary, squad: int, key: String, distance: float = -1.0) -> Dictionary:
	var token := "%s:%d:%d" % [key, squad, int(state.get("turn", 0))]
	if _used(state, token):
		return {"error": "That reactive move has already been used this turn."}
	_use(state, token)
	ensure_state(state)
	state.astra_militarum.no_charge[squad] = {"turn": int(state.get("turn", 0))}
	return {"ok": true, "move_type": "normal", "distance": distance, "cannot_charge": true}

# ---------------------------------------------------------------------------
# Objective, morale and reanimation helpers
# ---------------------------------------------------------------------------

static func cadia_stands(state: Dictionary, squad: int) -> bool:
	# Cadia Stands!: Officer present and the unit is within range of an objective.
	if not enabled(state) or not _squad_has_slug(state, squad, "cadian-command-squad"):
		return false
	if not _squad_has_officer(state, squad):
		return false
	return _near_objective(state, squad)

static func political_overwatch(state: Dictionary, squad: int) -> bool:
	# Political Overwatch: another Officer in the same unit.
	if not enabled(state) or not _squad_has_slug(state, squad, "commissar"):
		return false
	var officers := 0
	for unit: Dictionary in _units(state, squad, true):
		if _has_keyword(unit, "OFFICER"):
			officers += 1
	return officers >= 2

static func inspiring_hero(state: Dictionary, squad: int) -> bool:
	# Inspiring Hero (Aura): re-roll Battle-shock and Leadership tests within 6".
	return enabled(state) and _within_aura(state, squad, "commissar-yarrick", 6.0)

static func can_reroll_leadership(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or _battle_shocked(state, squad):
		return false
	if cadia_stands(state, squad) or political_overwatch(state, squad):
		return true
	return inspiring_hero(state, squad)

static func medi_pack_return(state: Dictionary, squad: int, amount: int, keyword: String = "") -> int:
	if not enabled(state) or not _squad_has_kit(state, squad, "medi-pack"):
		return 0
	return _return_models(state, squad, clampi(amount, 1, 3), keyword)

static func shock_troops_hold(state: Dictionary, squad: int, objective_index: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "cadian-shock-troops"):
		return {"error": "Shock Troops requires Cadian Shock Troops."}
	var objectives: Array = state.get("mission", {}).get("objectives", [])
	if objective_index < 0 or objective_index >= objectives.size():
		return {"error": "Unknown objective."}
	var objective: Dictionary = objectives[objective_index]
	var owner := _owner(state, squad)
	if int(objective.get("secured", 0)) != owner and int(objective.get("controller", -1)) != owner:
		return {"error": "Shock Troops requires a controlled objective."}
	objective["secured"] = owner
	return {"ok": true, "objective": objective_index}

static func vox_caster_cp_gain(state: Dictionary, squad: int, roller: Callable) -> int:
	if not enabled(state) or not _squad_has_kit(state, squad, "vox-caster"):
		return 0
	var bonus := 1 if _officer_within(state, squad, 6.0) else 0
	return 1 if _d6(roller) + bonus >= 5 else 0

static func _officer_within(state: Dictionary, squad: int, maximum: float) -> bool:
	var owner := _owner(state, squad)
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("owner", -2)) != owner or int(unit.get("wounds", 0)) <= 0:
			continue
		if not _has_keyword(unit, "OFFICER"):
			continue
		for member: Dictionary in _units(state, squad, true):
			if Geometry.edge(unit, member) <= maximum + 0.001:
				return true
	return false

static func final_duty(state: Dictionary, squad: int, destroyed_model_id: int, roller: Callable) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "krieg-heavy-weapons-squad"):
		return {"error": "Final Duty requires a Krieg Heavy Weapons Squad."}
	var coordinator := _squad_has_model_role(state, squad, "fire coordinator")
	if not coordinator and not bool(state.get("squads", {}).get(squad, {}).get("fire_coordinator", false)):
		if _units(state, squad, true).size() < 2:
			return {"error": "Final Duty requires the Fire Coordinator on the battlefield."}
	var token := "final-duty:%d:%d" % [squad, destroyed_model_id]
	if _used(state, token):
		return {"error": "Final Duty has already resolved for that model."}
	_use(state, token)
	if _d6(roller) >= 3:
		return {"ok": true, "shoot": true, "remove_after": true}
	return {"ok": true, "shoot": false, "remove_after": true}

static func tough_to_kill(state: Dictionary, model_id: int, roller: Callable, d3_roller: Callable) -> Dictionary:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return {"error": "Tough to Kill requires Lord Marshal Dreir."}
	if _slug(state.units[model_id]) != "lord-marshal-dreir":
		return {"error": "Tough to Kill requires Lord Marshal Dreir."}
	if _used(state, "tough-to-kill:%d" % model_id):
		return {"error": "Tough to Kill has already been used."}
	_use(state, "tough-to-kill:%d" % model_id)
	if _d6(roller) < 2:
		return {"ok": true, "returned": false}
	var wounds := _d3(d3_roller)
	state.units[model_id].wounds = wounds
	return {"ok": true, "returned": true, "wounds": wounds}

static func will_of_iron(state: Dictionary, model_id: int, roller: Callable) -> Dictionary:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return {"error": "Will of Iron requires Commissar Yarrick."}
	if _slug(state.units[model_id]) != "commissar-yarrick":
		return {"error": "Will of Iron requires Commissar Yarrick."}
	if _used(state, "will-of-iron:%d" % model_id):
		return {"error": "Will of Iron has already been used."}
	_use(state, "will-of-iron:%d" % model_id)
	if _d6(roller) < 2:
		return {"ok": true, "returned": false}
	state.units[model_id].wounds = 3
	return {"ok": true, "returned": true, "wounds": 3}

# ---------------------------------------------------------------------------
# Character and phase-bound datasheets
# ---------------------------------------------------------------------------

static func death_befitting_an_officer(state: Dictionary, squad: int, roller: Callable) -> Dictionary:
	if not enabled(state):
		return {"error": "Astra Militarum rules are not enabled."}
	if not _squad_has_slug(state, squad, "leman-russ-commander"):
		return {"error": "Death Befitting An Officer requires a Leman Russ Commander."}
	if _phase(state) != "shooting" or not _opponent_active(state, _owner(state, squad)):
		return {"error": "Death Befitting An Officer is used in the opponent's Shooting phase."}
	if not _units(state, squad, true).is_empty():
		return {"error": "The unit must have been destroyed."}
	var token := "death-befitting:%d:%d" % [squad, int(state.get("turn", 0))]
	if _used(state, token):
		return {"error": "Death Befitting An Officer has already resolved this turn."}
	_use(state, token)
	if _d6(roller) < 2:
		return {"ok": true, "shoot_back": false}
	return {"ok": true, "shoot_back": true, "target_restriction": "attacking-unit"}

static func covering_fire_hit_threshold(state: Dictionary, squad: int) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "cadian-heavy-weapons-squad"):
		return 0
	# Covering Fire: Fire Overwatch scores hits on 5+, or 4+ near a friendly Platoon unit.
	return 4 if _within_friendly_platoon(state, squad, 6.0) else 5

static func _within_friendly_platoon(state: Dictionary, squad: int, maximum: float) -> bool:
	var owner := _owner(state, squad)
	for squad_key: Variant in state.get("squads", {}):
		var other := int(squad_key)
		if other == squad or int(state.squads[other].get("owner", -1)) != owner:
			continue
		if not _squad_has_keyword(state, other, "PLATOON"):
			continue
		if _within_range(state, squad, other, maximum):
			return true
	return false

static func daring_recon_mark(state: Dictionary, squad: int, target_squad: int, visible: bool = true) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "scout-sentinels"):
		return {"error": "Daring Recon requires Scout Sentinels."}
	if _phase(state) != "shooting" or not _owner_is_active(state, _owner(state, squad)):
		return {"error": "Daring Recon is used at the start of your Shooting phase."}
	if not visible or not _within_range(state, squad, target_squad, 18.0):
		return {"error": "The target must be within 18\" and visible."}
	ensure_state(state)
	state.astra_militarum.daring_recon[_owner(state, squad)] = {
		"target": target_squad, "turn": int(state.get("turn", 0)),
	}
	return {"ok": true, "target": target_squad}

static func called_shots(state: Dictionary, model_id: int) -> Dictionary:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return {"error": "Called Shots requires a Rogal Dorn Commander."}
	var unit: Dictionary = state.units[model_id]
	if _slug(unit) != "rogal-dorn-commander":
		return {"error": "Called Shots requires a Rogal Dorn Commander."}
	if _phase(state) != "shooting" or not _owner_is_active(state, _owner(state, int(unit.get("squad", -1)))):
		return {"error": "Called Shots is used when selected to shoot."}
	ensure_state(state)
	state.astra_militarum.called_shots[model_id] = {
		"turn": int(state.get("turn", 0)), "phase": _phase(state),
	}
	return {"ok": true, "hit_rerolls": 1, "wound_rerolls": 1, "damage_rerolls": 1}

static func transport_support(state: Dictionary, transport_squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, transport_squad, "taurox-prime"):
		return {"error": "Transport Support requires a Taurox Prime."}
	ensure_state(state)
	state.astra_militarum.transport_support[target_squad] = {
		"transport": transport_squad, "turn": int(state.get("turn", 0)),
	}
	return {"ok": true}

static func summary_execution(state: Dictionary, squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "commissar"):
		return {"error": "Summary Execution requires a Commissar."}
	if not _battle_shocked(state, target_squad):
		return {"error": "Summary Execution requires a Battle-shocked unit."}
	if not _squad_has_keyword(state, target_squad, "INFANTRY"):
		return {"error": "Summary Execution requires an INFANTRY unit."}
	if not _squad_has_keyword(state, target_squad, "ASTRA MILITARUM"):
		return {"error": "Summary Execution requires an Astra Militarum unit."}
	if not _within_range(state, squad, target_squad, 12.0):
		return {"error": "The unit must be within 12\"."}
	var token := "summary-execution:%d:%d" % [_owner(state, squad), int(state.get("battle_round", 1))]
	if _used(state, token):
		return {"error": "Summary Execution has already been used this battle round."}
	_use(state, token)
	_destroy_one_model(state, target_squad)
	state.squads[target_squad].battle_shocked = false
	return {"ok": true, "battle_shocked": false}

static func psychic_barrier(state: Dictionary, squad: int, mortal_wounds_roller: Callable, roll: Callable) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "primaris-psyker"):
		return {"error": "Psychic Barrier requires a Primaris Psyker."}
	if _phase(state) != "shooting" or not _opponent_active(state, _owner(state, squad)):
		return {"error": "Psychic Barrier is used at the start of the opponent's Shooting phase."}
	var result := _d6(roll)
	if result == 1:
		return {"ok": true, "mortal_wounds": _d3(mortal_wounds_roller), "invulnerable": 0}
	ensure_state(state)
	state.astra_militarum.psychic_barrier[squad] = {
		"turn": int(state.get("turn", 0)), "phase": _phase(state),
	}
	return {"ok": true, "mortal_wounds": 0, "invulnerable": 4}

static func enginseer_lone_operative(state: Dictionary, model_id: int) -> bool:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return false
	var unit: Dictionary = state.units[model_id]
	if _slug(unit) != "astra-militarum-tech-priest-enginseer":
		return false
	# Enginseer: within 3" of a friendly Astra Militarum Vehicle.
	for other_key: Variant in state.get("units", {}):
		var other: Dictionary = state.units[other_key]
		if int(other_key) == model_id or int(other.get("owner", -2)) != int(unit.get("owner", -3)):
			continue
		if int(other.get("wounds", 0)) <= 0:
			continue
		if not _has_keyword(other, "ASTRA MILITARUM") or not _has_keyword(other, "VEHICLE"):
			continue
		if Geometry.edge(unit, other) <= 3.001:
			return true
	return false

static func omnissiahs_blessing(state: Dictionary, squad: int, target_model_id: int, roller: Callable) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "astra-militarum-tech-priest-enginseer"):
		return {"error": "Omnissiah's Blessing requires a Tech-Priest Enginseer."}
	if not state.get("units", {}).has(target_model_id):
		return {"error": "Unknown Vehicle model."}
	var target: Dictionary = state.units[target_model_id]
	if not _has_keyword(target, "ASTRA MILITARUM") or not _has_keyword(target, "VEHICLE"):
		return {"error": "Omnissiah's Blessing requires a friendly Astra Militarum Vehicle."}
	if not _within_range(state, squad, int(target.get("squad", -1)), 3.0):
		return {"error": "The Vehicle must be within 3\"."}
	var token := "omnissiah:%d:%d" % [target_model_id, int(state.get("turn", 0))]
	if _used(state, token):
		return {"error": "That Vehicle has already been selected this turn."}
	_use(state, token)
	var healed := mini(_d3(roller), int(target.get("max_wounds", 0)) - int(target.get("wounds", 0)))
	target.wounds = int(target.get("wounds", 0)) + maxi(0, healed)
	target["astra_omnissiah_blessing"] = true
	return {"ok": true, "healed": maxi(0, healed), "invulnerable": 4}

static func record_vehicle_destroyed(state: Dictionary, enginseer_squad: int, destroyed_model_id: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, enginseer_squad, "astra-militarum-tech-priest-enginseer"):
		return {"error": "Vengeance for the Omnissiah requires a Tech-Priest Enginseer."}
	if not state.get("units", {}).has(destroyed_model_id):
		return {"error": "Unknown model."}
	var destroyed: Dictionary = state.units[destroyed_model_id]
	if not _has_keyword(destroyed, "ASTRA MILITARUM") or not _has_keyword(destroyed, "VEHICLE"):
		return {"error": "Vengeance for the Omnissiah requires a destroyed Astra Militarum Vehicle."}
	var within := false
	for unit: Dictionary in _units(state, enginseer_squad, true):
		if Geometry.edge(unit, destroyed) <= 12.001:
			within = true
	if not within:
		return {"error": "The Vehicle must be within 12\"."}
	ensure_state(state)
	state.astra_militarum.vengeance[enginseer_squad] = {"active": true}
	return {"ok": true, "enginseer_axe_attacks": 6}

static func ogryn_bodyguard_transport_space() -> int:
	# Loyal Protector: the joined model takes up the space of 3 models.
	return 3

static func loyal_protector_join_required(state: Dictionary, model_id: int) -> bool:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return false
	return _slug(state.units[model_id]) in ["ogryn-bodyguard", "nork-deddog"]

static func loyal_protector_attached(state: Dictionary, squad: int) -> bool:
	if _squad_has_slug(state, squad, "ogryn-bodyguard"):
		return true
	return _squad_has_slug(state, squad, "nork-deddog")

static func supreme_commander_must_be_warlord(state: Dictionary, model_id: int) -> bool:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return false
	return _slug(state.units[model_id]) == "lord-solar-leontus"

static func loner_cannot_be_warlord(state: Dictionary, model_id: int) -> bool:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return false
	return _slug(state.units[model_id]) == "sly-marbo"

# ---------------------------------------------------------------------------
# Named-character and order-support datasheets
# ---------------------------------------------------------------------------

static func the_lord_solar_cp(state: Dictionary, owner: int) -> Dictionary:
	if not enabled(state):
		return {"error": "Astra Militarum rules are not enabled."}
	var token := "lord-solar:%d:%d" % [owner, int(state.get("battle_round", 1))]
	if _used(state, token):
		return {"error": "The Lord Solar has already generated CP this battle round."}
	if _phase(state) != "command" or not _owner_is_active(state, owner):
		return {"error": "The Lord Solar generates CP at the start of your Command phase."}
	if not _army_has_slug(state, owner, "lord-solar-leontus"):
		return {"error": "Lord Solar Leontus is not in this army."}
	_use(state, token)
	return {"ok": true, "cp": 1}

static func the_collegiate_astrolex_units() -> int:
	# The Collegiate Astrolex: redeploy up to three Astra Militarum units after deployment.
	return 3

static func tactical_genius(state: Dictionary, player: int, squad: int) -> bool:
	# Tactical Genius: once per battle round, a Regiment unit within 12" gets -1 CP.
	if not enabled(state) or _owner(state, squad) != player:
		return false
	if not _squad_has_keyword(state, squad, "REGIMENT"):
		return false
	if not _within_aura(state, squad, "ursula-creed", 12.0):
		return false
	return not _used(state, "tactical-genius:%d:%d" % [player, int(state.get("battle_round", 1))])

static func senior_officer(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _leading(state, squad, "cadian-castellan")

static func get_back_in_the_fight(state: Dictionary, squad: int) -> bool:
	return enabled(state) and _leading(state, squad, "cadian-castellan")

static func warrior_elite_available(state: Dictionary, squad: int) -> bool:
	# Warrior Elite (Kasrkin): once per battle round, at the start of any phase.
	if not enabled(state) or not _squad_has_slug(state, squad, "kasrkin"):
		return false
	return int(_record(state, "warrior_elite", squad).get("round", -1)) != int(state.get("battle_round", -2))

static func warrior_elite_order(state: Dictionary, squad: int, order: String) -> Dictionary:
	if not warrior_elite_available(state, squad):
		return {"error": "Warrior Elite is not available."}
	if order not in VALID_ORDERS:
		return {"error": "Unsupported Order: " + order}
	ensure_state(state)
	state.astra_militarum.warrior_elite[squad] = {
		"order": order, "round": int(state.get("battle_round", 1)),
	}
	return {"ok": true, "order": order}

static func warrior_elite_active_order(state: Dictionary, squad: int) -> String:
	return str(_record(state, "warrior_elite", squad).get("order", ""))

static func melta_mine(state: Dictionary, squad: int, target_squad: int, roller: Callable) -> Dictionary:
	if not enabled(state) or not _squad_has_kit(state, squad, "melta-mine"):
		return {"error": "Melta Mine requires a Kasrkin bearer."}
	if not _within_range(state, squad, target_squad, 3.0):
		return {"error": "The target must be within 3\"."}
	var token := "melta-mine:%d" % squad
	if _used(state, token):
		return {"error": "This Melta Mine has already been used."}
	_use(state, token)
	if _d6(roller) < 2:
		return {"ok": true, "mortal_wounds": 0}
	var mortals := _d3(roller)
	if _squad_has_keyword(state, target_squad, "VEHICLE"):
		mortals += _d3(roller)
	return {"ok": true, "mortal_wounds": mortals}

static func remote_mine(state: Dictionary, squad: int, target_squad: int, roller: Callable) -> Dictionary:
	if not enabled(state) or not _squad_has_kit(state, squad, "remote-mine"):
		return {"error": "Remote Mine requires a Krieg Combat Engineers bearer."}
	if _phase(state) != "shooting" or not _owner_is_active(state, _owner(state, squad)):
		return {"error": "Remote Mine is used at the start of your Shooting phase."}
	if not _within_range(state, squad, target_squad, 9.0):
		return {"error": "The target must be within 9\"."}
	var token := "remote-mine:%d" % squad
	if _used(state, token):
		return {"error": "This Remote Mine has already been used."}
	_use(state, token)
	if _d6(roller) < 3:
		return {"ok": true, "mortal_wounds": 0}
	var mortals := _d3(roller)
	var doubled := _squad_has_keyword(state, target_squad, "VEHICLE")
	if not doubled:
		doubled = _squad_has_keyword(state, target_squad, "FORTIFICATION")
	if doubled:
		mortals += _d3(roller)
	return {"ok": true, "mortal_wounds": mortals}

static func thunderous_head_butt(state: Dictionary, squad: int, target_squad: int, roller: Callable) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "nork-deddog"):
		return {"error": "Thunderous Head-butt requires Nork Deddog."}
	if not _within_range(state, squad, target_squad, 2.0):
		return {"error": "The target must be within Engagement Range."}
	var result := _d6(roller)
	if result < 2:
		return {"ok": true, "mortal_wounds": 0}
	if result == 6:
		return {"ok": true, "mortal_wounds": _d3(roller) + 3}
	return {"ok": true, "mortal_wounds": _d3(roller)}

static func aquiline_prow(state: Dictionary, squad: int, target_squad: int, roller: Callable) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "commissar-graves"):
		return {"error": "Aquiline Prow requires Commissar Graves."}
	if not _charged(state, squad) or not _within_range(state, squad, target_squad, 2.0):
		return {"error": "Aquiline Prow is used after ending a Charge move engaged with a unit."}
	var result := _d6(roller)
	if result < 2:
		return {"ok": true, "mortal_wounds": 0}
	if result <= 3:
		return {"ok": true, "mortal_wounds": _d3(roller)}
	if result <= 5:
		return {"ok": true, "mortal_wounds": 3}
	return {"ok": true, "mortal_wounds": _d3(roller) + 3}

static func brutal_disciplinarian(state: Dictionary, squad: int, target_squad: int) -> Dictionary:
	if not enabled(state):
		return {"error": "Astra Militarum rules are not enabled."}
	var radius := 0.0
	if _squad_has_slug(state, squad, "commissar-graves"):
		radius = 24.0
	elif _squad_has_slug(state, squad, "commissar-graves-on-foot"):
		radius = 12.0
	else:
		return {"error": "Brutal Disciplinarian requires Commissar Graves."}
	if _units(state, target_squad, true).size() <= 1:
		return {"error": "Brutal Disciplinarian excludes units that only contain one model."}
	if not _battle_shocked(state, target_squad) or not _squad_has_keyword(state, target_squad, "INFANTRY"):
		return {"error": "Brutal Disciplinarian requires a Battle-shocked Infantry unit."}
	if not _within_range(state, squad, target_squad, radius):
		return {"error": "The target is not within range."}
	var token := "brutal-disciplinarian:%d:%d" % [_owner(state, squad), int(state.get("turn", 0))]
	if _used(state, token):
		return {"error": "Brutal Disciplinarian has already been used this turn."}
	_use(state, token)
	_destroy_one_model(state, target_squad)
	state.squads[target_squad].battle_shocked = false
	return {"ok": true, "battle_shocked": false}

static func hero_of_hades_hive(state: Dictionary, squad: int, mode: String) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "commissar-yarrick"):
		return {"error": "Hero of Hades Hive requires Commissar Yarrick."}
	if mode not in ["counterstrategist", "decisive-command", "inspiring-hero"]:
		return {"error": "Unknown Hero of Hades Hive ability: " + mode}
	if _phase(state) != "command" or not _owner_is_active(state, _owner(state, squad)):
		return {"error": "Hero of Hades Hive is chosen in your Command phase."}
	ensure_state(state)
	state.astra_militarum.hero_of_hades_hive[squad] = {
		"mode": mode, "round": int(state.get("battle_round", 1)),
	}
	return {"ok": true, "mode": mode}

static func hero_of_hades_hive_mode(state: Dictionary, squad: int) -> String:
	var record := _record(state, "hero_of_hades_hive", squad)
	if int(record.get("round", -1)) != int(state.get("battle_round", -2)):
		return ""
	return str(record.get("mode", ""))

static func counterstrategist_available(state: Dictionary, squad: int, enemy_squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "commissar-yarrick"):
		return false
	if hero_of_hades_hive_mode(state, squad) != "counterstrategist":
		return false
	if _phase(state) != "movement" or not _opponent_active(state, _owner(state, squad)):
		return false
	return _within_range(state, squad, enemy_squad, 8.0)

static func decisive_command_available(state: Dictionary, squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "commissar-yarrick"):
		return false
	return hero_of_hades_hive_mode(state, squad) == "decisive-command"

static func decisive_command_chain(state: Dictionary, target_squad: int) -> Array[int]:
	var result: Array[int] = []
	if not enabled(state):
		return result
	var owner := _owner(state, target_squad)
	for squad_key: Variant in state.get("squads", {}):
		var squad := int(squad_key)
		if squad == target_squad or int(state.squads[squad].get("owner", -1)) != owner:
			continue
		if _within_range(state, target_squad, squad, 6.0):
			result.append(squad)
	result.sort()
	return result

static func mechanised_spearhead_available(state: Dictionary, graves_squad: int, regiment_squad: int) -> bool:
	if not enabled(state) or not _squad_has_slug(state, graves_squad, "commissar-graves"):
		return false
	if _phase(state) != "movement" or not _owner_is_active(state, _owner(state, graves_squad)):
		return false
	if _disembarked_from(state, regiment_squad) < 0:
		return false
	return _within_range(state, graves_squad, regiment_squad, 6.0)

static func mechanised_spearhead_order(state: Dictionary, graves_squad: int, regiment_squad: int, order: String) -> Dictionary:
	if not mechanised_spearhead_available(state, graves_squad, regiment_squad):
		return {"error": "Mechanised Spearhead is not available."}
	if order not in VALID_ORDERS:
		return {"error": "Unsupported Order: " + order}
	ensure_state(state)
	state.astra_militarum.mechanised_spearhead[regiment_squad] = {
		"order": order, "turn": int(state.get("turn", 0)),
	}
	return {"ok": true, "order": order, "ignores_order_limit": true}

# ---------------------------------------------------------------------------
# Aegis Defence Line
# ---------------------------------------------------------------------------

static func emplacement_platform_allows(state: Dictionary, model_id: int) -> bool:
	if not enabled(state) or not state.get("units", {}).has(model_id):
		return false
	var model: Dictionary = state.units[model_id]
	if not _has_keyword(model, "INFANTRY") or not _has_keyword(model, "ASTRA MILITARUM"):
		return false
	return _army_has_slug(state, int(model.get("owner", -1)), AEGIS_SLUG)

static func reinforced_cover_applies(state: Dictionary, model_id: int, cover_source: String) -> bool:
	# Reinforced Cover: cover because of this FORTIFICATION.
	return enabled(state) and cover_source == AEGIS_SLUG and emplacement_platform_allows(state, model_id)

static func defence_line_invulnerable_save(state: Dictionary, model_id: int, cover_source: String) -> int:
	# Defence Line: Astra Militarum Infantry with Aegis cover has a 4+ invulnerable save.
	if not reinforced_cover_applies(state, model_id, cover_source):
		return 0
	return 4

static func fortification_engagement_penalty(state: Dictionary, target_squad: int, melee: bool, pistol: bool) -> int:
	if not enabled(state) or melee or pistol:
		return 0
	# While an enemy unit is only within Engagement Range of Astra Militarum Fortifications.
	return -1 if _engaged_only_with_aegis(state, target_squad) else 0

static func fortification_desperate_escape_exempt(state: Dictionary, target_squad: int) -> bool:
	return enabled(state) and _engaged_only_with_aegis(state, target_squad)

static func _engaged_only_with_aegis(state: Dictionary, target_squad: int) -> bool:
	var engaged := false
	var owner := _owner(state, target_squad)
	for unit: Dictionary in _units(state, target_squad, true):
		for other_key: Variant in state.get("units", {}):
			var other: Dictionary = state.units[other_key]
			if int(other.get("owner", -2)) == owner or int(other.get("wounds", 0)) <= 0:
				continue
			if not Geometry.within_engagement(unit, other):
				continue
			engaged = true
			if _slug(other) != AEGIS_SLUG:
				return false
	return engaged

static func aegis_defence_line_deployment() -> Dictionary:
	# DEPLOYMENT: 1 platform section, up to 5 shield, up to 2 broken shield, up to 2 end.
	return {
		"platform_sections": 1, "shield_sections": 5, "broken_shield_sections": 2,
		"end_sections": 2, "single_model": true,
	}
