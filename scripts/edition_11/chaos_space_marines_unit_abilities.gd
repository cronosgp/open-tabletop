extends RefCounted
## Chaos Space Marines datasheet unit abilities (Wahapedia 11e 20261031T053336Z).
## Combat/movement/defensive effects are FactionRegistry hooks. Effects that need
## phase timing, attack allocation, line of sight or redeployment expose explicit
## helpers. Dark Pacts, detachments and stratagems stay in the rules module; this
## module only reads the pact recorded there.
const Geometry = preload("res://scripts/edition_11/contact_movement.gd")
const Objectives = preload("res://scripts/edition_11/objectives.gd")
const ID := "chaos-space-marines-11e-datasheet-abilities-v1"
## Complete non-core datasheet ability slugs in the local CSM reference profiles.
const ABILITY_SLUGS: Array[String] = [
	"agent-of-discord", "airborne-predator", "annihilator", "architect-of-ruin", "ascended-daemon",
	"assault-ramp", "attached-unit", "bestial-raiders", "brutal-example", "brutal-raider",
	"chance-for-glory", "chaos-familiar", "chaos-icon", "chirurgeon", "choice-samples",
	"chosen-marauders", "corrupt-machine-spirits", "cruel-hunter", "crushing-charge", "cursed-flames",
	"daemonforge", "daemonic-allegiance", "daemonic-destruction", "daemonic-ordnance", "daemonkin",
	"dark-ascension", "dark-blessing", "dark-destiny", "dark-ritual", "dark-zealotry",
	"death-hex", "demagogue", "despoilers", "destructor", "devoted-to-destruction",
	"enhanced-warriors", "enrage-machine-spirits", "faithful-flock", "fearsome", "fiery-faith",
	"fleet-command", "flying-horror", "for-the-dark-gods", "formidably-resilient", "fortification",
	"gift-of-chaos", "guns-blazing", "hamadryas-knowledge", "head-taker", "headlong-destruction",
	"herald-of-the-apocalypse", "howling-horde", "indentured-daemon-engines", "khorne", "lord-of-badab",
	"lord-of-chaos", "lord-of-the-traitor-legions", "malevolent-locus", "malign-cover", "malign-sacrifice",
	"mark-of-chaos-ascendant", "master-of-mechanisms", "mind-breaking-mutations", "mutated-bodyguard", "nurgle",
	"paragon-of-hatred", "plough-through-the-enemy", "plunder", "prescience", "raiders-due",
	"rapid-assault", "reorder-reality", "sacrificial-dagger", "scuttling-walker", "self-repair",
	"siege-crawler", "siege-shield", "slaanesh", "soul-eater", "spirit-thief",
	"stabilisation-talons", "supreme-commander", "surgeon-acolyte", "terrifying-assault", "the-warmaster",
	"trophy-taker", "trophy-takers", "twisted-defence-force", "tzeentch", "unholy-bloodshed",
	"unholy-mechanisms", "veterans-of-the-long-war", "visions-of-suffering", "voice-eater", "warp-rift-firepower",
	"warp-sighted-butcher", "warp-strike", "warpsmith", "warptime",
]
const LORD_OF_CHAOS_SLUGS: Array[String] = ["chaos-lord", "chaos-lord-in-terminator-armour", "chaos-lord-with-jump-pack"]

static func enabled(state: Dictionary) -> bool: return bool(state.get("chaos_space_marines", {}).get("enabled", false))

static func ensure_state(state: Dictionary) -> void:
	if not state.has("chaos_space_marines"):
		state["chaos_space_marines"] = {"enabled": true, "detachments": {1: "veterans-of-the-long-war", 2: "veterans-of-the-long-war"}}
	var bucket: Dictionary = state.chaos_space_marines
	for key: String in ["used_once", "used_turn", "warmaster_mode", "chance_for_glory", "unholy_bloodshed", "warp_rift_firepower", "daemonic_ordnance", "daemonic_allegiance", "master_of_mechanisms", "death_hex", "spirit_thief", "soul_eater", "dark_ritual", "objective_secured", "hated_foe", "malign_cover"]:
		if not bucket.has(key): bucket[key] = {}

# Shared lookups
static func _units(state: Dictionary, squad: int, living_only: bool = true) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("squad", -1)) != squad: continue
		if living_only and int(unit.get("wounds", 0)) <= 0: continue
		result.append(unit)
	return result
static func _slug(unit: Dictionary) -> String: return str(unit.get("definition_id", "")).get_slice(":", 3)
static func _keywords(unit: Dictionary) -> Array[String]:
	var result: Array[String] = []
	for keyword: Variant in unit.get("keywords", []):
		var norm := str(keyword).replace("’", "'").strip_edges().to_upper()
		if not norm.is_empty() and norm not in result: result.append(norm)
	return result
static func _has_keyword(unit: Dictionary, keyword: String) -> bool: return keyword.strip_edges().to_upper() in _keywords(unit)
static func _squad_has_keyword(state: Dictionary, squad: int, keyword: String) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		if _has_keyword(unit, keyword): return true
	return false
static func _squad_has_slug(state: Dictionary, squad: int, slug: String) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		if _slug(unit) == slug: return true
	return false
static func _owner(state: Dictionary, squad: int) -> int: return int(state.get("squads", {}).get(squad, {}).get("owner", -1))
static func _charged(state: Dictionary, squad: int) -> bool: return bool(state.get("squads", {}).get(squad, {}).get("charged", false))
static func _leading(state: Dictionary, squad: int, slug: String) -> bool:
	var record: Dictionary = state.get("squads", {}).get(squad, {})
	var has_source := false
	var has_bodyguard := false
	for unit: Dictionary in _units(state, squad, true):
		var role := str(unit.get("attachment_role", ""))
		if _slug(unit) == slug and (role in ["leader", "support"] or not record.get("attached", false)): has_source = true
		elif role == "bodyguard" or (not record.get("attached", false) and _slug(unit) != slug): has_bodyguard = true
	return has_source and has_bodyguard
static func _starting_strength(state: Dictionary, squad: int) -> int:
	var all_units := _units(state, squad, false)
	return maxi(all_units.size(), int(state.get("squads", {}).get(squad, {}).get("starting_strength", 0)))
static func _below_starting_strength(state: Dictionary, squad: int) -> bool:
	var living := _units(state, squad, true)
	if living.is_empty(): return false
	var starting := _starting_strength(state, squad)
	if starting <= 1 and living.size() == 1:
		var only: Dictionary = living[0]
		return int(only.get("wounds", 0)) < int(only.get("max_wounds", only.get("wounds", 0)))
	return living.size() < starting
static func _below_half_strength(state: Dictionary, squad: int) -> bool:
	var living := _units(state, squad, true)
	if living.is_empty(): return false
	var starting := _starting_strength(state, squad)
	if starting <= 1 and living.size() == 1:
		var only: Dictionary = living[0]
		return int(only.get("wounds", 0)) * 2 < maxi(1, int(only.get("max_wounds", only.get("wounds", 1))))
	return living.size() * 2 < starting
static func _within_range(state: Dictionary, squad: int, target_squad: int, maximum: float) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		for target: Dictionary in _units(state, target_squad, true):
			if Geometry.edge(unit, target) <= maximum + 0.001: return true
	return false
static func _within_aura(state: Dictionary, squad: int, source_slug: String, maximum: float) -> bool:
	var owner := _owner(state, squad)
	for unit_key: Variant in state.get("units", {}):
		var source: Dictionary = state.units[unit_key]
		if int(source.get("owner", -2)) != owner or int(source.get("wounds", 0)) <= 0: continue
		if _slug(source) != source_slug: continue
		for member: Dictionary in _units(state, squad, true):
			if Geometry.edge(source, member) <= maximum + 0.001: return true
	return false
static func _enemy_aura(state: Dictionary, squad: int, source_slug: String, maximum: float) -> bool:
	var owner := _owner(state, squad)
	for unit_key: Variant in state.get("units", {}):
		var source: Dictionary = state.units[unit_key]
		if int(source.get("owner", -2)) == owner or int(source.get("wounds", 0)) <= 0: continue
		if _slug(source) != source_slug: continue
		for member: Dictionary in _units(state, squad, true):
			if Geometry.edge(source, member) <= maximum + 0.001: return true
	return false
static func _squad_engaged(state: Dictionary, squad: int) -> bool:
	var owner := _owner(state, squad)
	for unit: Dictionary in _units(state, squad, true):
		for other_key: Variant in state.get("squads", {}):
			var other := int(other_key)
			if int(state.squads[other].get("owner", -1)) == owner: continue
			for enemy: Dictionary in _units(state, other, true):
				if Geometry.within_engagement(unit, enemy): return true
	return false
static func _squads_engaged(state: Dictionary, first: int, second: int) -> bool:
	for unit: Dictionary in _units(state, first, true):
		for other: Dictionary in _units(state, second, true):
			if Geometry.within_engagement(unit, other): return true
	return false
static func _squad_within_objective(state: Dictionary, squad: int) -> bool:
	for objective: Variant in state.get("mission", {}).get("objectives", []):
		if not objective is Dictionary: continue
		for unit: Dictionary in _units(state, squad, true):
			if Objectives.in_range(unit, objective): return true
	return false
static func _objective(state: Dictionary, index: int) -> Dictionary:
	var objectives: Array = state.get("mission", {}).get("objectives", [])
	if index < 0 or index >= objectives.size(): return {}
	var objective: Variant = objectives[index]
	return objective as Dictionary if objective is Dictionary else {}
static func _is_closest_target(state: Dictionary, model_id: int, target_squad: int) -> bool:
	if not state.get("units", {}).has(model_id): return false
	var model: Dictionary = state.units[model_id]
	var best := INF
	for squad_key: Variant in state.get("squads", {}):
		var squad := int(squad_key)
		if int(state.squads[squad].get("owner", -1)) == int(model.get("owner", -2)) or _units(state, squad, true).is_empty(): continue
		var distance := Geometry.distance_to_target(state, model, squad)
		if distance < best: best = distance
	if best == INF: return false
	return Geometry.distance_to_target(state, model, target_squad) <= best + 0.001
static func _dark_pact_for(state: Dictionary, squad: int) -> String:
	var owner := _owner(state, squad)
	return str(state.get("chaos_space_marines", {}).get("dark_pacts", {}).get(owner, {}).get(squad, ""))
static func _squad_is_heretic_astartes(state: Dictionary, squad: int) -> bool: return _squad_has_keyword(state, squad, "HERETIC ASTARTES")
static func _squad_is_damned(state: Dictionary, squad: int) -> bool: return _squad_has_keyword(state, squad, "DAMNED")
static func _unit_has_chaos_icon(unit: Dictionary) -> bool:
	if bool(unit.get("we_chaos_icon", false)) or bool(unit.get("chaos_icon", false)): return true
	return _slug(unit) == "possessed" and bool(unit.get("csm_extra", false))
static func _squad_has_chaos_icon(state: Dictionary, squad: int) -> bool:
	for unit: Dictionary in _units(state, squad, true):
		if _unit_has_chaos_icon(unit): return true
	return false
static func _is_bodyguard(state: Dictionary, squad: int, model: int) -> bool:
	if not state.get("units", {}).has(model): return false
	var role := str(state.units[model].get("attachment_role", ""))
	if role == "bodyguard": return true
	if role in ["leader", "support"]: return false
	return bool(state.get("squads", {}).get(squad, {}).get("attached", false))
static func _melee_weapons_beyond_close_combat(unit: Dictionary) -> int:
	var count := 0
	for weapon: Variant in unit.get("melee_weapons", []):
		if weapon is Dictionary and str(weapon.get("id", "")) != "close-combat-weapon": count += 1
	return count
static func _squad_has_model_role(state: Dictionary, squad: int, needle: String) -> bool:
	var target := needle.to_lower()
	for unit: Dictionary in _units(state, squad, true):
		for field: String in ["model_role", "model_name", "model_label", "name", "role"]:
			if target in str(unit.get(field, "")).to_lower(): return true
	return false
static func _same_turn(state: Dictionary, record: Variant) -> bool:
	if not record is Dictionary: return false
	return int(record.get("turn", -1)) == int(state.get("turn", -2))
static func _same_phase(state: Dictionary, record: Variant) -> bool:
	if not record is Dictionary: return false
	if int(record.get("turn", -1)) != int(state.get("turn", -2)): return false
	return str(record.get("phase", "")) == str(state.get("phase", ""))
static func _active_until_next_turn(state: Dictionary, record: Variant) -> bool:
	if not record is Dictionary: return false
	var mark_turn := int(record.get("turn", -1))
	return mark_turn >= 0 and int(state.get("turn", -2)) <= mark_turn + 1
static func _used_once(state: Dictionary, key: String) -> bool: return int(state.get("chaos_space_marines", {}).get("used_once", {}).get(key, 0)) > 0
static func _mark_once(state: Dictionary, key: String) -> void:
	ensure_state(state)
	state.chaos_space_marines.used_once[key] = 1
static func _used_turn(state: Dictionary, key: String) -> bool: return int(state.get("chaos_space_marines", {}).get("used_turn", {}).get(key, -1)) == int(state.get("turn", -2))
static func _mark_turn(state: Dictionary, key: String) -> void:
	ensure_state(state)
	state.chaos_space_marines.used_turn[key] = int(state.get("turn", 0))

# Combat hooks
static func hit_bonus(state: Dictionary, squad: int, model: int, target_squad: int, _melee: bool) -> int:
	if not enabled(state): return 0
	var modifier := 0
	if state.get("units", {}).has(model) and _slug(state.units[model]) == "chaos-space-marines-heldrake" and _squad_has_keyword(state, target_squad, "FLY"): modifier += 1
	if _squad_has_slug(state, squad, "nemesis-claw") and _below_starting_strength(state, target_squad): modifier += 1
	if _active_until_next_turn(state, state.get("chaos_space_marines", {}).get("master_of_mechanisms", {}).get(model, {})): modifier += 1
	if _same_turn(state, state.get("chaos_space_marines", {}).get("dark_ritual", {}).get(squad, {})): modifier += 1
	return modifier
static func defender_hit_modifier(state: Dictionary, target_squad: int, _melee: bool) -> int:
	if not enabled(state): return 0
	return -1 if _leading(state, target_squad, "chaos-space-marines-sorcerer") else 0
static func hit_reroll(state: Dictionary, squad: int, _model: int, target_squad: int, melee: bool, _weapon_keywords: Dictionary = {}) -> String:
	if not enabled(state): return "none"
	if _squad_has_slug(state, squad, "chaos-terminator-squad") and not _dark_pact_for(state, squad).is_empty(): return "all"
	if _warmaster_mode(state, squad) == "paragon-of-hatred" and _within_aura(state, squad, "abaddon-the-despoiler", 6.0):
		if _squad_is_heretic_astartes(state, squad) and not _squad_is_damned(state, squad): return "all"
	if melee and _leading(state, squad, "chaos-space-marines-master-of-executions") and _below_starting_strength(state, target_squad): return "failed"
	return "none"
static func wound_reroll(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool) -> String:
	if not enabled(state): return "none"
	if melee and _squad_has_slug(state, squad, "legionaries"): return "failed" if _squad_within_objective(state, target_squad) else "ones"
	if _squad_has_slug(state, squad, "chaos-space-marines-defiler") and not _dark_pact_for(state, squad).is_empty(): return "ones"
	if _same_phase(state, state.get("chaos_space_marines", {}).get("spirit_thief", {}).get(target_squad, {})) and _squad_is_heretic_astartes(state, squad): return "ones"
	if melee and _leading(state, squad, "chaos-space-marines-master-of-executions") and _below_half_strength(state, target_squad): return "failed"
	if state.get("units", {}).has(model) and _slug(state.units[model]) == "kravek-morne":
		if int(state.get("chaos_space_marines", {}).get("hated_foe", {}).get(model, -1)) == target_squad: return "failed"
	return "none"
static func attacker_wound_modifier(state: Dictionary, squad: int, _model: int, target_squad: int, melee: bool) -> int:
	if not enabled(state): return 0
	var modifier := 0
	if melee and _leading(state, squad, "dark-apostle"): modifier += 1
	if _squad_has_slug(state, squad, "nemesis-claw") and _below_half_strength(state, target_squad): modifier += 1
	if _same_turn(state, state.get("chaos_space_marines", {}).get("dark_ritual", {}).get(squad, {})): modifier += 1
	return mini(1, modifier)
static func free_damage_reroll(state: Dictionary, model: int, target_squad: int, melee: bool) -> bool:
	if not enabled(state) or melee or not state.get("units", {}).has(model): return false
	if _slug(state.units[model]) != "chaos-space-marines-chaos-predator-annihilator": return false
	return _squad_has_keyword(state, target_squad, "MONSTER") or _squad_has_keyword(state, target_squad, "VEHICLE")
static func apply_weapon_bonuses(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool, profile: Dictionary) -> void:
	if not enabled(state): return
	if not profile.has("keywords"): profile["keywords"] = {}
	var keywords: Dictionary = profile.get("keywords", {})
	var unit: Dictionary = state.get("units", {}).get(model, {})
	var unit_slug := _slug(unit)
	if melee and _same_phase(state, state.get("chaos_space_marines", {}).get("chance_for_glory", {}).get(squad, {})) and unit_slug in LORD_OF_CHAOS_SLUGS:
		profile["strength"] = int(profile.get("strength", 0)) + 1
		profile["ap"] = int(profile.get("ap", 0)) - 1
		if profile.get("attacks") is int: profile["attacks"] = int(profile.get("attacks", 1)) + 1
		if profile.get("damage") is int: profile["damage"] = int(profile.get("damage", 1)) + 1
	if melee and _is_bodyguard(state, squad, model) and _enhanced_warriors_active(state, squad): profile["strength"] = int(profile.get("strength", 0)) + 1
	if melee and _charged(state, squad) and _squad_has_slug(state, squad, "chaos-bikers"): profile["strength"] = int(profile.get("strength", 0)) + 1
	if not melee and unit_slug == "chaos-space-marines-chaos-predator-destructor" and _squad_has_keyword(state, target_squad, "INFANTRY"): profile["ap"] = int(profile.get("ap", 0)) - 1
	if not _dark_pact_for(state, squad).is_empty() and _within_aura(state, squad, "chaos-space-marines-helbrute", 6.0):
		keywords["lethal-hits"] = true
		keywords["sustained-hits"] = maxi(int(keywords.get("sustained-hits", 0)), 1)
	if melee and unit_slug == "chaos-space-marines-helbrute" and _melee_weapons_beyond_close_combat(unit) >= 2 and profile.get("attacks") is int: profile["attacks"] = int(profile.get("attacks", 1)) + 2
	if not melee and unit_slug == "chaos-space-marines-forgefiend" and _same_phase(state, state.get("chaos_space_marines", {}).get("daemonic_ordnance", {}).get(squad, {})):
		keywords["devastating-wounds"] = true
		keywords["hazardous"] = true
	if _same_phase(state, state.get("chaos_space_marines", {}).get("unholy_bloodshed", {}).get(squad, {})): keywords["devastating-wounds"] = true
	if not melee and _same_phase(state, state.get("chaos_space_marines", {}).get("warp_rift_firepower", {}).get(squad, {})): keywords["indirect-fire"] = true
	if melee and _charged(state, squad) and _squad_has_slug(state, squad, "red-corsairs-reave-captain"):
		profile["strength"] = int(profile.get("strength", 0)) + 1
		profile["ap"] = int(profile.get("ap", 0)) - 1
	if _squad_has_slug(state, squad, "kravek-morne") and _is_closest_target(state, model, target_squad): profile["ap"] = int(profile.get("ap", 0)) - 1
	if _active_until_next_turn(state, state.get("chaos_space_marines", {}).get("death_hex", {}).get(target_squad, {})): profile["ap"] = int(profile.get("ap", 0)) - 1
	var soul_eater := int(state.get("chaos_space_marines", {}).get("soul_eater", {}).get(squad, 0))
	if unit_slug == "venomcrawler" and soul_eater > 0 and profile.get("attacks") is int: profile["attacks"] = int(profile.get("attacks", 1)) + soul_eater
	if unit_slug in ["heretic-astartes-daemon-prince", "heretic-astartes-daemon-prince-with-wings"]:
		var allegiance := _daemonic_allegiance(state, squad)
		var weapon_name := str(profile.get("name", "")).to_lower()
		var weapon_id := str(profile.get("id", "")).to_lower()
		if allegiance == "khorne" and melee and ("hellforged" in weapon_name or "hellforged" in weapon_id): profile["strength"] = int(profile.get("strength", 0)) + 2
		if allegiance == "tzeentch" and not melee and ("infernal cannon" in weapon_name or "infernal-cannon" in weapon_id) and profile.get("attacks") is int: profile["attacks"] = int(profile.get("attacks", 1)) + 3
	if _squad_has_keyword(state, squad, "DAEMON") and _squad_has_keyword(state, squad, "VEHICLE") and _within_aura(state, squad, "vashtorr-the-arkifane", 6.0): profile["strength"] = int(profile.get("strength", 0)) + 2
	profile["keywords"] = keywords

# Defensive, movement and charge hooks
static func invulnerable_save_override(state: Dictionary, unit: Dictionary, _melee: bool) -> int:
	if not enabled(state): return 0
	var squad := int(unit.get("squad", -1))
	if _leading(state, squad, "dark-commune") and _squad_has_keyword(state, squad, "CULT DEMAGOGUE"): return 5
	if _warmaster_mode(state, squad) == "mark-of-chaos-ascendant" and _within_aura(state, squad, "abaddon-the-despoiler", 6.0):
		var eligible := _squad_has_keyword(state, squad, "INFANTRY") or _squad_has_keyword(state, squad, "MOUNTED")
		if eligible and _squad_is_heretic_astartes(state, squad) and not _squad_is_damned(state, squad): return 4
	return 0
static func oc_bonus(state: Dictionary, model_id: int) -> int:
	if not enabled(state) or not state.get("units", {}).has(model_id): return 0
	var squad := int(state.units[model_id].get("squad", -1))
	if bool(state.get("squads", {}).get(squad, {}).get("battle_shocked", false)): return 0
	var bonus := 0
	if _squad_has_keyword(state, squad, "INFANTRY") and _squad_is_heretic_astartes(state, squad) and not _squad_is_damned(state, squad) and _within_aura(state, squad, "huron-blackheart", 6.0): bonus += 1
	if _squad_has_slug(state, squad, "red-corsairs-raiders") and _used_once(state, "trophy-takers:%d" % squad): bonus += 1
	return bonus
static func leadership_override(state: Dictionary, squad: int, base_ld: int) -> int:
	if not enabled(state): return base_ld
	if _squad_is_heretic_astartes(state, squad) and _within_aura(state, squad, "noctilith-crown", 9.0): return maxi(1, base_ld - 1)
	return base_ld
static func feels_no_pain_for_unit(state: Dictionary, unit: Dictionary) -> Array:
	var result: Array = []
	if not enabled(state): return result
	if _has_keyword(unit, "CHARACTER") and _squad_has_model_role(state, int(unit.get("squad", -1)), "ogryn"): result.append({"target": 4, "against": "all"})
	return result
static func unit_has_stealth(_state: Dictionary, _squad: int) -> bool: return false
static func unit_has_cover(state: Dictionary, target_squad: int) -> bool:
	if not enabled(state): return false
	if _squad_has_keyword(state, target_squad, "INFANTRY") and _squad_is_heretic_astartes(state, target_squad) and _within_aura(state, target_squad, "heretic-astartes-daemon-prince", 6.0): return true
	return _same_turn(state, state.get("chaos_space_marines", {}).get("malign_cover", {}).get(target_squad, {}))
static func ignores_cover(_state: Dictionary, _squad: int, _target_squad: int, _melee: bool) -> bool: return false
static func charge_modifier(state: Dictionary, squad: int) -> int: return 1 if enabled(state) and _leading(state, squad, "master-of-possession") else 0
static func advance_bonus(state: Dictionary, squad: int) -> int: return 1 if enabled(state) and _leading(state, squad, "master-of-possession") else 0
static func can_reroll_advance(state: Dictionary, squad: int) -> bool: return enabled(state) and _leading(state, squad, "chaos-space-marines-sorcerer-in-terminator-armour")
static func can_reroll_charge(state: Dictionary, squad: int) -> bool:
	if not enabled(state): return false
	if _leading(state, squad, "chaos-space-marines-sorcerer-in-terminator-armour") or _squad_has_slug(state, squad, "mutilators"): return true
	return _raiders_due_available(state, squad)
static func charge_after_advance(state: Dictionary, squad: int) -> bool:
	if not enabled(state): return false
	return _squad_has_slug(state, squad, "chosen") or _same_turn(state, state.get("chaos_space_marines", {}).get("dark_ritual", {}).get(squad, {}))
static func charge_after_fallback(state: Dictionary, squad: int) -> bool: return enabled(state) and _squad_has_slug(state, squad, "chosen")
static func shoot_after_fallback(state: Dictionary, squad: int) -> bool: return enabled(state) and _squad_has_slug(state, squad, "chosen")
static func shoot_after_advance(state: Dictionary, squad: int) -> bool: return enabled(state) and _squad_has_slug(state, squad, "chosen")
static func move_bonus(state: Dictionary, squad: int) -> float:
	if not enabled(state): return 0.0
	return 2.0 if _daemonic_allegiance(state, squad) == "slaanesh" and _squad_has_daemon_prince(state, squad) else 0.0
static func move_penalty(_state: Dictionary, _squad: int) -> float: return 0.0
static func ignores_bs_modifiers(state: Dictionary, squad: int, melee: bool) -> bool: return enabled(state) and not melee and _squad_has_slug(state, squad, "havocs")
static func allows_first_turn_ingress(state: Dictionary, squad: int) -> bool: return enabled(state) and _squad_has_slug(state, squad, "fellgor-beastmen")

# Stratagem hooks
static func stratagem_cp_discount(state: Dictionary, player: int, squad: int, stratagem_id: String = "") -> int:
	if not enabled(state): return 0
	if (stratagem_id.is_empty() or stratagem_id == "fire-overwatch") and _leading(state, squad, "traitor-enforcer") and not _used_turn(state, "brutal-example:%d" % player): return 1
	var key := "lord-of-chaos:%d:%d" % [player, int(state.get("battle_round", 1))]
	for slug: String in LORD_OF_CHAOS_SLUGS:
		if _squad_has_slug(state, squad, slug): return 0 if _used_once(state, key) else 1
	return 0
static func consume_stratagem_cp_discount(state: Dictionary, player: int, squad: int, stratagem_id: String = "") -> void:
	if not enabled(state): return
	if (stratagem_id.is_empty() or stratagem_id == "fire-overwatch") and _leading(state, squad, "traitor-enforcer"):
		_mark_turn(state, "brutal-example:%d" % player)
		for unit: Dictionary in _units(state, squad, true):
			if str(unit.get("attachment_role", "")) == "bodyguard":
				unit.wounds = 0
				break
		return
	for slug: String in LORD_OF_CHAOS_SLUGS:
		if _squad_has_slug(state, squad, slug): _mark_once(state, "lord-of-chaos:%d:%d" % [player, int(state.get("battle_round", 1))]); return

# Abaddon the Despoiler
static func set_warmaster_mode(state: Dictionary, squad: int, mode: String) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "abaddon-the-despoiler"): return {"error": "The Warmaster requires Abaddon the Despoiler."}
	if str(state.get("phase", "")) != "command": return {"error": "The Warmaster is selected in your Command phase."}
	if mode not in ["paragon-of-hatred", "mark-of-chaos-ascendant", "lord-of-the-traitor-legions"]: return {"error": "Unknown Warmaster ability: %s" % mode}
	ensure_state(state)
	state.chaos_space_marines.warmaster_mode[squad] = {"mode": mode, "turn": int(state.get("turn", 0))}
	return {"ok": true, "mode": mode}
static func _warmaster_mode(state: Dictionary, squad: int) -> String:
	var owner := _owner(state, squad)
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("owner", -2)) != owner or int(unit.get("wounds", 0)) <= 0: continue
		if _slug(unit) != "abaddon-the-despoiler": continue
		var record: Variant = state.get("chaos_space_marines", {}).get("warmaster_mode", {}).get(int(unit.get("squad", -1)), {})
		if _active_until_next_turn(state, record): return str(record.get("mode", ""))
	return ""
static func dark_destiny_cp_gain(state: Dictionary, squad: int, leadership_roll: int, failed: bool = false) -> int:
	if not enabled(state) or failed or not _squad_has_slug(state, squad, "abaddon-the-despoiler"): return 0
	return 1 if leadership_roll >= 7 else 0
static func can_reroll_leadership(state: Dictionary, squad: int) -> bool:
	if not enabled(state): return false
	if _leading(state, squad, "cultist-firebrand"): return true
	if _warmaster_mode(state, squad) == "lord-of-the-traitor-legions" and _within_aura(state, squad, "abaddon-the-despoiler", 6.0): return _squad_is_heretic_astartes(state, squad) and not _squad_is_damned(state, squad)
	return false
static func supreme_commander_required(state: Dictionary, owner: int) -> bool:
	if not enabled(state): return false
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("owner", -2)) == owner and _slug(unit) == "abaddon-the-despoiler": return true
	return false

# Huron Blackheart
static func hamadryas_knowledge_distance(d3_roller: Callable = Callable()) -> int: return clampi(int(d3_roller.call()) if d3_roller.is_valid() else 1, 1, 3) + 3
static func use_hamadryas_knowledge(state: Dictionary, squad: int, enemy_squad: int, d3_roller: Callable = Callable()) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "huron-blackheart"): return {"error": "Hamadrya's Knowledge requires Huron Blackheart."}
	var key := "hamadryas:%d:%d" % [int(state.get("battle_round", 1)), _owner(state, squad)]
	if _used_once(state, key): return {"error": "Hamadrya's Knowledge is once per battle round."}
	if not _within_range(state, squad, enemy_squad, 8.0): return {"error": "The enemy unit did not end its move within 8\"."}
	if _squad_engaged(state, squad): return {"error": "Huron's unit is within Engagement Range."}
	_mark_once(state, key)
	return {"ok": true, "distance": hamadryas_knowledge_distance(d3_roller), "normal_move": true}

# Cypher
static func agent_of_discord_surcharge(state: Dictionary, player: int, target_squad: int) -> int:
	if not enabled(state) or _used_turn(state, "agent-of-discord:%d" % player): return 0
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("owner", -2)) != player or int(unit.get("wounds", 0)) <= 0 or _slug(unit) != "cypher": continue
		if _within_range(state, int(unit.get("squad", -1)), target_squad, 12.0): return 1
	return 0
static func consume_agent_of_discord(state: Dictionary, player: int) -> void: _mark_turn(state, "agent-of-discord:%d" % player)
static func guns_blazing_available(state: Dictionary, squad: int, enemy_squad: int) -> bool:
	if not enabled(state) or str(state.get("phase", "")) != "shooting": return false
	if not _squad_has_slug(state, squad, "cypher") or _used_turn(state, "guns-blazing:%d" % _owner(state, squad)): return false
	return not _units(state, enemy_squad, true).is_empty()
static func use_guns_blazing(state: Dictionary, squad: int) -> Dictionary:
	if not _squad_has_slug(state, squad, "cypher"): return {"error": "Guns Blazing requires Cypher."}
	_mark_turn(state, "guns-blazing:%d" % _owner(state, squad))
	return {"ok": true, "shoot_only_that_unit": true}

# Fabius Bile
static func _enhanced_warriors_active(state: Dictionary, squad: int) -> bool: return bool(state.get("squads", {}).get(squad, {}).get("attached", false)) and _squad_has_slug(state, squad, "fabius-bile")
static func enhanced_warriors_toughness_bonus(state: Dictionary, unit: Dictionary) -> int:
	var squad := int(unit.get("squad", -1))
	return 1 if _enhanced_warriors_active(state, squad) and _is_bodyguard(state, squad, int(unit.get("id", -1))) else 0
static func surgeon_acolyte_available(state: Dictionary, squad: int) -> bool: return enabled(state) and _squad_has_slug(state, squad, "fabius-bile") and not _used_turn(state, "surgeon-acolyte:%d" % squad)
static func use_surgeon_acolyte(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "fabius-bile"): return {"error": "Surgeon Acolyte requires Fabius Bile's unit."}
	if _used_turn(state, "surgeon-acolyte:%d" % squad): return {"error": "Surgeon Acolyte is once per turn."}
	_mark_turn(state, "surgeon-acolyte:%d" % squad)
	return {"ok": true, "damage": 0}
static func chirurgeon_return(state: Dictionary, squad: int, roller: Callable = Callable()) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "fabius-bile"): return {"error": "Chirurgeon requires Fabius Bile."}
	var key := "chirurgeon:%d" % squad
	if _used_once(state, key): return {"error": "Chirurgeon has already been used."}
	var fabius: Dictionary = {}
	for unit: Dictionary in _units(state, squad, false):
		if _slug(unit) == "fabius-bile": fabius = unit; break
	if fabius.is_empty() or int(fabius.get("wounds", 0)) > 0: return {"error": "Fabius Bile is not destroyed."}
	_mark_once(state, key)
	if clampi(int(roller.call()) if roller.is_valid() else 1, 1, 6) < 2: return {"ok": true, "returned": false}
	fabius.wounds = maxi(1, int(fabius.get("max_wounds", 1)))
	return {"ok": true, "returned": true}

# Chaos Lords and Daemon Prince
static func activate_chance_for_glory(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _has_lord_of_chaos(state, squad): return {"error": "Chance for Glory requires a Chaos Lord."}
	if str(state.get("phase", "")) != "fight": return {"error": "Chance for Glory is used at the start of the Fight phase."}
	var key := "chance-for-glory:%d" % squad
	if _used_once(state, key): return {"error": "Chance for Glory is once per battle."}
	_mark_once(state, key)
	ensure_state(state)
	state.chaos_space_marines.chance_for_glory[squad] = {"turn": int(state.get("turn", 0)), "phase": str(state.get("phase", ""))}
	return {"ok": true}
static func _has_lord_of_chaos(state: Dictionary, squad: int) -> bool:
	for slug: String in LORD_OF_CHAOS_SLUGS:
		if _squad_has_slug(state, squad, slug): return true
	return false
static func formidably_resilient_applies(state: Dictionary, model_id: int) -> bool: return enabled(state) and state.get("units", {}).has(model_id) and _slug(state.units[model_id]) == "chaos-lord-in-terminator-armour"
static func formidably_resilient_damage(state: Dictionary, model_id: int, damage: int) -> int: return maxi(1, int(ceil(float(damage) / 2.0))) if formidably_resilient_applies(state, model_id) else damage
static func cruel_hunter_distance(state: Dictionary, squad: int) -> float: return 6.0 if enabled(state) and _leading(state, squad, "chaos-lord-with-jump-pack") else 3.0
static func _near_friendly_keywords(state: Dictionary, squad: int, required: Array[String], maximum: float) -> bool:
	var owner := _owner(state, squad)
	for unit_key: Variant in state.get("units", {}):
		var other: Dictionary = state.units[unit_key]
		if int(other.get("owner", -2)) != owner or int(other.get("wounds", 0)) <= 0 or int(other.get("squad", -1)) == squad: continue
		var matches := true
		for keyword: String in required:
			if not _has_keyword(other, keyword): matches = false; break
		if not matches: continue
		for member: Dictionary in _units(state, squad, true):
			if Geometry.edge(member, other) <= maximum + 0.001: return true
	return false
static func has_lone_operative(state: Dictionary, squad: int) -> bool:
	if not enabled(state): return false
	if _squad_has_slug(state, squad, "heretic-astartes-daemon-prince"): return _near_friendly_keywords(state, squad, ["HERETIC ASTARTES", "INFANTRY"], 3.0)
	if _squad_has_slug(state, squad, "warpsmith"): return _near_friendly_keywords(state, squad, ["HERETIC ASTARTES", "VEHICLE"], 3.0)
	if _squad_has_slug(state, squad, "vashtorr-the-arkifane"): return _near_friendly_keywords(state, squad, ["DAEMON", "VEHICLE"], 3.0)
	return false

# Dark Apostle, Sorcerers and Warpsmith
static func use_demagogue(state: Dictionary, squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "dark-apostle"): return {"error": "Demagogue requires a Dark Apostle."}
	if _used_once(state, "demagogue:%d" % squad): return {"error": "Demagogue is once per battle."}
	if not _squad_is_heretic_astartes(state, target_squad): return {"error": "Demagogue targets a friendly Heretic Astartes unit."}
	if not bool(state.get("squads", {}).get(target_squad, {}).get("battle_shocked", false)): return {"error": "The target unit is not Battle-shocked."}
	if not _within_range(state, squad, target_squad, 12.0): return {"error": "The target unit is not within 12\"."}
	_mark_once(state, "demagogue:%d" % squad)
	state.squads[target_squad]["battle_shocked"] = false
	return {"ok": true, "battle_shocked": false}
static func malign_sacrifice(state: Dictionary, squad: int, enemy_squad: int, roller: Callable = Callable(), d3_roller: Callable = Callable()) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "dark-apostle"): return {"error": "Malign Sacrifice requires a Dark Apostle."}
	if str(state.get("phase", "")) != "fight": return {"error": "Malign Sacrifice is used at the start of the Fight phase."}
	if not _squad_has_model_role(state, squad, "disciple"): return {"error": "No Dark Disciple model is present."}
	if not _squads_engaged(state, squad, enemy_squad): return {"error": "The enemy unit is not within Engagement Range."}
	for unit: Dictionary in _units(state, squad, true):
		if "disciple" in str(unit.get("model_role", unit.get("model_name", unit.get("name", "")))).to_lower(): unit.wounds = 0; break
	var roll := clampi(int(roller.call()) if roller.is_valid() else 1, 1, 6)
	var mortals := 0
	if roll == 6: mortals = clampi(int(d3_roller.call()) if d3_roller.is_valid() else 2, 1, 3)
	elif roll >= 2: mortals = 1
	return {"ok": true, "roll": roll, "mortal_wounds": mortals, "disciple_destroyed": true}
static func ascended_daemon_reroll(state: Dictionary, squad: int) -> Dictionary:
	var source := enabled(state) and _squad_has_slug(state, squad, "heretic-astartes-daemon-prince")
	return {"hit": source, "wound": source, "one_each": true}
static func set_daemonic_allegiance(state: Dictionary, squad: int, god: String) -> Dictionary:
	if not enabled(state) or not _squad_has_daemon_prince(state, squad): return {"error": "Daemonic Allegiance requires a Daemon Prince."}
	if god not in ["khorne", "tzeentch", "nurgle", "slaanesh"]: return {"error": "Unknown Chaos god: %s" % god}
	ensure_state(state)
	state.chaos_space_marines.daemonic_allegiance[squad] = god
	return {"ok": true, "allegiance": god}
static func _daemonic_allegiance(state: Dictionary, squad: int) -> String: return str(state.get("chaos_space_marines", {}).get("daemonic_allegiance", {}).get(squad, ""))
static func _squad_has_daemon_prince(state: Dictionary, squad: int) -> bool: return _squad_has_slug(state, squad, "heretic-astartes-daemon-prince") or _squad_has_slug(state, squad, "heretic-astartes-daemon-prince-with-wings")
static func daemonic_allegiance_toughness_bonus(state: Dictionary, unit: Dictionary) -> int:
	var squad := int(unit.get("squad", -1))
	return 1 if _daemonic_allegiance(state, squad) == "nurgle" and _squad_has_daemon_prince(state, squad) else 0
static func gift_of_chaos_mortal_wounds(state: Dictionary, squad: int, target_squad: int, leadership_roll: int, d3_roller: Callable = Callable()) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "chaos-space-marines-sorcerer"): return {"error": "Gift of Chaos requires a Sorcerer."}
	if str(state.get("phase", "")) not in ["shooting", "fight"]: return {"error": "Gift of Chaos is used after the Sorcerer's attacks."}
	var target_ld := 6
	for unit: Dictionary in _units(state, target_squad, true): target_ld = mini(target_ld, int(unit.get("leadership", 6)))
	if leadership_roll >= target_ld: return {"ok": true, "passed": true, "mortal_wounds": 0}
	return {"ok": true, "passed": false, "mortal_wounds": clampi(int(d3_roller.call()) if d3_roller.is_valid() else 2, 1, 3)}
static func chaos_familiar_available(state: Dictionary, squad: int) -> bool: return enabled(state) and _squad_has_slug(state, squad, "chaos-space-marines-sorcerer-in-terminator-armour") and not _used_once(state, "chaos-familiar:%d" % squad)
static func use_chaos_familiar(state: Dictionary, squad: int) -> Dictionary:
	if not chaos_familiar_available(state, squad): return {"error": "Chaos Familiar is already used or missing."}
	_mark_once(state, "chaos-familiar:%d" % squad)
	return {"ok": true, "damage": 0}
static func death_hex_active(state: Dictionary, target_squad: int) -> bool: return _active_until_next_turn(state, state.get("chaos_space_marines", {}).get("death_hex", {}).get(target_squad, {}))
static func use_death_hex(state: Dictionary, squad: int, target_squad: int, roller: Callable = Callable(), d3_roller: Callable = Callable()) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "chaos-space-marines-sorcerer-in-terminator-armour"): return {"error": "Death Hex requires a Sorcerer in Terminator Armour."}
	if str(state.get("phase", "")) != "shooting": return {"error": "Death Hex is used at the start of your Shooting phase."}
	if not _within_range(state, squad, target_squad, 12.0): return {"error": "The target unit is not within 12\"."}
	var roll := clampi(int(roller.call()) if roller.is_valid() else 1, 1, 6)
	if roll == 1: return {"ok": true, "roll": roll, "self_mortal_wounds": clampi(int(d3_roller.call()) if d3_roller.is_valid() else 2, 1, 3)}
	ensure_state(state)
	state.chaos_space_marines.death_hex[target_squad] = {"turn": int(state.get("turn", 0))}
	return {"ok": true, "roll": roll, "ap_bonus": 1}
static func use_master_of_mechanisms(state: Dictionary, squad: int, target_model: int, d3_roller: Callable = Callable()) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "warpsmith"): return {"error": "Master of Mechanisms requires a Warpsmith."}
	if str(state.get("phase", "")) != "command": return {"error": "Master of Mechanisms is used in your Command phase."}
	if not state.get("units", {}).has(target_model): return {"error": "Unknown target model."}
	var target: Dictionary = state.units[target_model]
	if int(target.get("owner", -2)) != _owner(state, squad) or not _has_keyword(target, "VEHICLE") or not _has_keyword(target, "HERETIC ASTARTES"): return {"error": "Master of Mechanisms targets a friendly Heretic Astartes Vehicle."}
	var in_range := false
	for member: Dictionary in _units(state, squad, true):
		if Geometry.edge(member, target) <= 3.001: in_range = true; break
	if not in_range: return {"error": "The Vehicle is not within 3\"."}
	var key := "master-of-mechanisms:%d" % target_model
	if _used_turn(state, key): return {"error": "That model has already been selected this Command phase."}
	_mark_turn(state, key)
	var healed := mini(clampi(int(d3_roller.call()) if d3_roller.is_valid() else 1, 1, 3), maxi(0, int(target.get("max_wounds", 0)) - int(target.get("wounds", 0))))
	target.wounds = int(target.get("wounds", 0)) + healed
	ensure_state(state)
	state.chaos_space_marines.master_of_mechanisms[target_model] = {"turn": int(state.get("turn", 0))}
	return {"ok": true, "healed": healed}
static func use_enrage_machine_spirits(state: Dictionary, squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "warpsmith"): return {"error": "Enrage Machine Spirits requires a Warpsmith."}
	if str(state.get("phase", "")) != "movement": return {"error": "Enrage Machine Spirits is used at the end of your Movement phase."}
	if not _squad_has_keyword(state, target_squad, "VEHICLE") or not _within_range(state, squad, target_squad, 12.0): return {"error": "Enrage Machine Spirits targets an enemy Vehicle within 12\"."}
	return {"ok": true, "battle_shock": true, "target_squad": target_squad}

# Cultists, Terminators, Chosen, Possessed and Helbrute
static func for_the_dark_gods(state: Dictionary, squad: int, objective_index: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "cultist-mob"): return {"error": "For the Dark Gods requires a Cultist Mob."}
	if str(state.get("phase", "")) != "command": return {"error": "For the Dark Gods is used at the end of your Command phase."}
	var objective := _objective(state, objective_index)
	if objective.is_empty() or int(objective.get("controller", -1)) != _owner(state, squad): return {"error": "You do not control that objective."}
	var in_range := false
	for unit: Dictionary in _units(state, squad, true):
		if Objectives.in_range(unit, objective): in_range = true; break
	if not in_range: return {"error": "The Cultist Mob is not within range of that objective."}
	ensure_state(state)
	state.chaos_space_marines.objective_secured[objective_index] = _owner(state, squad)
	return {"ok": true, "objective_index": objective_index}
static func objective_secured_by_dark_gods(state: Dictionary, objective_index: int, owner: int) -> bool: return int(state.get("chaos_space_marines", {}).get("objective_secured", {}).get(objective_index, -1)) == owner
static func activate_unholy_bloodshed(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "possessed"): return {"error": "Unholy Bloodshed requires Possessed."}
	if _dark_pact_for(state, squad).is_empty(): return {"error": "Unholy Bloodshed is used when the unit makes a Dark Pact."}
	var key := "unholy-bloodshed:%d" % squad
	if _used_once(state, key): return {"error": "Unholy Bloodshed is once per battle."}
	_mark_once(state, key)
	ensure_state(state)
	state.chaos_space_marines.unholy_bloodshed[squad] = {"turn": int(state.get("turn", 0)), "phase": str(state.get("phase", ""))}
	return {"ok": true, "devastating_wounds": true}
static func chaos_icon_reroll_dark_pact(state: Dictionary, squad: int) -> bool: return enabled(state) and _squad_has_chaos_icon(state, squad)

# Vehicles and monsters
static func self_repair(state: Dictionary, model_id: int) -> Dictionary:
	var unit: Dictionary = state.get("units", {}).get(model_id, {})
	if not enabled(state) or unit.is_empty() or _slug(unit) != "chaos-space-marines-chaos-rhino": return {"error": "Self Repair requires a Chaos Rhino."}
	if str(state.get("phase", "")) != "command": return {"error": "Self Repair is used at the start of your Command phase."}
	var healed := mini(1, maxi(0, int(unit.get("max_wounds", 0)) - int(unit.get("wounds", 0))))
	unit.wounds = int(unit.get("wounds", 0)) + healed
	return {"ok": true, "healed": healed}
static func fearsome_leadership_penalty(state: Dictionary, enemy_squad: int) -> int: return -1 if enabled(state) and _enemy_aura(state, enemy_squad, "raptors", 6.0) else 0
static func terrifying_assault_targets(state: Dictionary, squad: int) -> Array[int]:
	var result: Array[int] = []
	if not enabled(state): return result
	var owner := _owner(state, squad)
	for squad_key: Variant in state.get("squads", {}):
		var other := int(squad_key)
		if int(state.squads[other].get("owner", -1)) != owner and _squads_engaged(state, squad, other): result.append(other)
	return result
static func warp_strike_available(state: Dictionary, squad: int, destroyed_enemy: bool) -> bool:
	if not enabled(state) or not _squad_has_slug(state, squad, "warp-talons"): return false
	return str(state.get("phase", "")) == "fight" and destroyed_enemy and not _squad_engaged(state, squad)
static func enemy_oc_modifier(state: Dictionary, enemy_squad: int) -> int: return -1 if enabled(state) and not _squad_has_keyword(state, enemy_squad, "VEHICLE") and _enemy_aura(state, enemy_squad, "chaos-space-marines-chaos-spawn", 3.0) else 0
static func assault_ramp_applies(state: Dictionary, squad: int) -> bool: return enabled(state) and _squad_has_slug(state, squad, "chaos-space-marines-chaos-land-raider")
static func siege_shield_applies(state: Dictionary, squad: int) -> bool: return enabled(state) and _squad_has_slug(state, squad, "chaos-space-marines-chaos-vindicator")
static func activate_warp_rift_firepower(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "obliterators"): return {"error": "Warp Rift Firepower requires Obliterators."}
	var key := "warp-rift-firepower:%d" % squad
	if _used_once(state, key): return {"error": "Warp Rift Firepower is once per battle."}
	_mark_once(state, key)
	ensure_state(state)
	state.chaos_space_marines.warp_rift_firepower[squad] = {"turn": int(state.get("turn", 0)), "phase": str(state.get("phase", ""))}
	return {"ok": true, "indirect_fire": true}
static func ignores_hit_modifiers(state: Dictionary, squad: int, melee: bool) -> bool: return enabled(state) and not melee and _squad_has_slug(state, squad, "havocs")
static func activate_daemonic_ordnance(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "chaos-space-marines-forgefiend"): return {"error": "Daemonic Ordnance requires a Forgefiend."}
	if str(state.get("phase", "")) != "shooting": return {"error": "Daemonic Ordnance is used when the Forgefiend is selected to shoot."}
	ensure_state(state)
	state.chaos_space_marines.daemonic_ordnance[squad] = {"turn": int(state.get("turn", 0)), "phase": str(state.get("phase", ""))}
	return {"ok": true, "devastating_wounds": true, "hazardous": true}
static func ignores_movement_modifiers(state: Dictionary, squad: int) -> bool: return enabled(state) and _squad_has_slug(state, squad, "chaos-space-marines-maulerfiend")
static func scuttling_walker_applies(state: Dictionary, squad: int) -> bool: return enabled(state) and _squad_has_slug(state, squad, "chaos-space-marines-defiler")
static func scuttling_walker_auto_passes_desperate_escape(state: Dictionary, squad: int) -> bool: return scuttling_walker_applies(state, squad)
static func plough_through_enemy_targets(state: Dictionary, squad: int) -> Array[int]:
	var result: Array[int] = []
	if not enabled(state) or not _squad_has_slug(state, squad, "chaos-space-marines-khorne-lord-of-skulls"): return result
	var owner := _owner(state, squad)
	for squad_key: Variant in state.get("squads", {}):
		var other := int(squad_key)
		if int(state.squads[other].get("owner", -1)) != owner and _within_range(state, squad, other, 6.0): result.append(other)
	return result

# Characters and stratagem interaction
static func _raiders_due_available(state: Dictionary, squad: int) -> bool:
	if not _squad_has_slug(state, squad, "red-corsairs-reave-captain"): return false
	for objective: Variant in state.get("mission", {}).get("objectives", []):
		if not objective is Dictionary: continue
		for unit: Dictionary in _units(state, squad, true):
			if not Objectives.in_range(unit, objective): continue
			for squad_key: Variant in state.get("squads", {}):
				var other := int(squad_key)
				if int(state.squads[other].get("owner", -1)) == _owner(state, squad): continue
				for enemy: Dictionary in _units(state, other, true):
					if Geometry.edge(unit, enemy) <= 12.001 and Objectives.in_range(enemy, objective): return true
	return false
static func head_taker_mortal_wounds(state: Dictionary, squad: int, enemy_squad: int, roller: Callable = Callable()) -> int:
	if not enabled(state) or not _leading(state, squad, "haarken-worldclaimer"): return 0
	if not _charged(state, squad) or not _squads_engaged(state, squad, enemy_squad): return 0
	var models := 0
	for unit: Dictionary in _units(state, squad, true):
		for enemy: Dictionary in _units(state, enemy_squad, true):
			if Geometry.within_engagement(unit, enemy): models += 1; break
	var mortals := 0
	for _i in range(models):
		if int(roller.call()) >= 4: mortals += 1
	return mortals
static func herald_of_the_apocalypse_targets(state: Dictionary, squad: int) -> Array[int]:
	var result: Array[int] = []
	if not enabled(state) or not _squad_has_slug(state, squad, "haarken-worldclaimer"): return result
	var owner := _owner(state, squad)
	for squad_key: Variant in state.get("squads", {}):
		var other := int(squad_key)
		if int(state.squads[other].get("owner", -1)) != owner and _within_range(state, squad, other, 6.0) and _below_starting_strength(state, other): result.append(other)
	return result
static func activate_sacrificial_dagger(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "master-of-possession"): return {"error": "Sacrificial Dagger requires a Master of Possession."}
	if str(state.get("phase", "")) not in ["shooting", "fight"]: return {"error": "Sacrificial Dagger is used when the model is selected to shoot or fight."}
	var key := "sacrificial-dagger:%d:%s" % [squad, str(state.get("phase", ""))]
	if _used_turn(state, key): return {"error": "Sacrificial Dagger is once per phase."}
	_mark_turn(state, key)
	for unit: Dictionary in _units(state, squad, true):
		unit.wounds = maxi(0, int(unit.get("wounds", 0)) - 1); break
	return {"ok": true, "mortal_wounds": 1, "psychic_hit_bonus": 1, "psychic_wound_bonus": 1}
static func sacrificial_dagger_psychic_bonus(state: Dictionary, squad: int) -> int: return 1 if _used_turn(state, "sacrificial-dagger:%d:%s" % [squad, str(state.get("phase", ""))]) and _squad_has_slug(state, squad, "master-of-possession") else 0
static func corrupt_machine_spirits_mortal_wounds(state: Dictionary, squad: int, target_squad: int, roller: Callable = Callable(), d3_roller: Callable = Callable()) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "lord-discordant-on-helstalker"): return {"error": "Corrupt Machine Spirits requires a Lord Discordant."}
	if str(state.get("phase", "")) != "shooting": return {"error": "Corrupt Machine Spirits is used at the start of your Shooting phase."}
	if not _squad_has_keyword(state, target_squad, "VEHICLE") or not _within_range(state, squad, target_squad, 12.0): return {"error": "Corrupt Machine Spirits targets an enemy Vehicle within 12\"."}
	var roll := clampi(int(roller.call()) if roller.is_valid() else 1, 1, 6)
	var d3 := clampi(int(d3_roller.call()) if d3_roller.is_valid() else 2, 1, 3)
	var mortals := 0
	if roll == 6: mortals = d3 + 3
	elif roll >= 4: mortals = 3
	elif roll >= 2: mortals = d3
	return {"ok": true, "roll": roll, "mortal_wounds": mortals}
static func use_spirit_thief(state: Dictionary, squad: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "lord-discordant-on-helstalker"): return {"error": "Spirit Thief requires a Lord Discordant."}
	if str(state.get("phase", "")) != "shooting": return {"error": "Spirit Thief is used at the start of your Shooting phase."}
	if not _squad_has_keyword(state, target_squad, "VEHICLE"): return {"error": "Spirit Thief targets an enemy Vehicle unit."}
	ensure_state(state)
	state.chaos_space_marines.spirit_thief[target_squad] = {"turn": int(state.get("turn", 0)), "phase": str(state.get("phase", ""))}
	return {"ok": true, "wound_reroll_ones": true}
static func trophy_taker_cp(state: Dictionary, model_id: int, target_squad: int) -> int:
	if not enabled(state) or not state.get("units", {}).has(model_id) or _slug(state.units[model_id]) != "chaos-space-marines-master-of-executions": return 0
	return 1 if _squad_has_keyword(state, target_squad, "CHARACTER") else 0
static func activate_soul_eater(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "venomcrawler"): return {"error": "Soul Eater requires a Venomcrawler."}
	if str(state.get("phase", "")) != "fight": return {"error": "Soul Eater is used at the end of the Fight phase."}
	var key := "soul-eater:%d" % squad
	if _used_turn(state, key): return {"error": "Soul Eater has already been used this turn."}
	_mark_turn(state, key)
	ensure_state(state)
	var stacks := int(state.chaos_space_marines.soul_eater.get(squad, 0)) + 1
	state.chaos_space_marines.soul_eater[squad] = stacks
	return {"ok": true, "attack_bonus": stacks}

# Noctilith Crown, Fellgor, Dark Commune and Legionaries
static func mark_malign_cover(state: Dictionary, target_squad: int) -> void:
	ensure_state(state)
	state.chaos_space_marines.malign_cover[target_squad] = {"turn": int(state.get("turn", 0))}
static func _only_engaged_with_fortification(state: Dictionary, target_squad: int) -> bool:
	var owner := _owner(state, target_squad)
	var engaged := false
	for unit: Dictionary in _units(state, target_squad, true):
		for squad_key: Variant in state.get("squads", {}):
			var other := int(squad_key)
			if int(state.squads[other].get("owner", -1)) == owner: continue
			for enemy: Dictionary in _units(state, other, true):
				if Geometry.within_engagement(unit, enemy):
					engaged = true
					if not _has_keyword(enemy, "FORTIFICATION"): return false
	return engaged
static func fortification_allows_ranged_target(state: Dictionary, target_squad: int) -> bool: return enabled(state) and _only_engaged_with_fortification(state, target_squad)
static func fortification_ignores_desperate_escape(state: Dictionary, target_squad: int) -> bool: return fortification_allows_ranged_target(state, target_squad)
static func fortification_hit_modifier(state: Dictionary, target_squad: int, pistol: bool, melee: bool) -> int: return -1 if enabled(state) and not melee and not pistol and _only_engaged_with_fortification(state, target_squad) else 0
static func strategic_reserve_round_bonus(state: Dictionary, squad: int) -> int: return 1 if allows_first_turn_ingress(state, squad) else 0
static func activate_dark_ritual(state: Dictionary, squad: int) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "dark-commune"): return {"error": "Dark Ritual requires a Dark Commune."}
	if not _squad_has_model_role(state, squad, "demagogue"): return {"error": "Dark Ritual needs a Cult Demagogue model."}
	if str(state.get("phase", "")) != "command": return {"error": "Dark Ritual is used in your Command phase."}
	var key := "dark-ritual:%d" % squad
	if _used_once(state, key): return {"error": "Dark Ritual is once per battle."}
	_mark_once(state, key)
	ensure_state(state)
	state.chaos_space_marines.dark_ritual[squad] = {"turn": int(state.get("turn", 0))}
	return {"ok": true, "charge_after_advance": true, "hit_bonus": 1, "wound_bonus": 1}
static func howling_horde_distance(roller: Callable = Callable()) -> int: return clampi(int(roller.call()) if roller.is_valid() else 1, 1, 6)
static func howling_horde_available(state: Dictionary, squad: int, destroyed_model: bool) -> bool: return enabled(state) and _squad_has_slug(state, squad, "accursed-cultists") and str(state.get("phase", "")) == "shooting" and destroyed_model and not _squad_engaged(state, squad)

# Traitor Enforcer, Traitor Guardsmen and Vashtorr
static func twisted_defence_save_bonus(state: Dictionary, squad: int, melee: bool) -> int: return 1 if enabled(state) and not melee and _squad_has_slug(state, squad, "traitor-guardsmen-squad") and _squad_within_objective(state, squad) else 0
static func reorder_reality_hit_modifier(state: Dictionary, vashtorr_squad: int, attacker_squad: int) -> int: return -1 if enabled(state) and _squad_has_slug(state, vashtorr_squad, "vashtorr-the-arkifane") and _within_range(state, vashtorr_squad, attacker_squad, 18.0) else 0
static func reorder_reality_applies(state: Dictionary, vashtorr_squad: int, attacker_squad: int) -> bool: return reorder_reality_hit_modifier(state, vashtorr_squad, attacker_squad) < 0

# Daemon Prince with Wings, Cultist Firebrand and Nemesis Claw
static func daemonic_destruction_mortal_wounds(state: Dictionary, squad: int, enemy_squad: int, roller: Callable = Callable()) -> int:
	if not enabled(state) or not _squad_has_slug(state, squad, "heretic-astartes-daemon-prince-with-wings"): return 0
	if not _charged(state, squad) or not _squads_engaged(state, squad, enemy_squad): return 0
	var wound_pool := 0
	for unit: Dictionary in _units(state, squad, true):
		if _slug(unit) == "heretic-astartes-daemon-prince-with-wings": wound_pool = int(unit.get("wounds", 0)); break
	var mortals := 0
	for _i in range(wound_pool):
		if mortals >= 6: break
		if int(roller.call()) >= 4: mortals += 1
	return mortals
static func flying_horror_applies(state: Dictionary, squad: int, moved_over_enemy: bool) -> bool: return enabled(state) and _squad_has_slug(state, squad, "heretic-astartes-daemon-prince-with-wings") and str(state.get("phase", "")) == "movement" and moved_over_enemy
static func cursed_flames_applies(state: Dictionary, target_squad: int) -> bool: return enabled(state) and str(state.get("phase", "")) == "shooting" and _squad_has_keyword(state, target_squad, "INFANTRY")
static func voice_eater_blocks_stratagem(state: Dictionary, target_squad: int) -> bool:
	if not enabled(state) or _squad_has_keyword(state, target_squad, "MONSTER") or _squad_has_keyword(state, target_squad, "VEHICLE"): return false
	var owner := _owner(state, target_squad)
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("owner", -2)) == owner or int(unit.get("wounds", 0)) <= 0 or _slug(unit) != "nemesis-claw": continue
		for target: Dictionary in _units(state, target_squad, true):
			if Geometry.within_engagement(unit, target): return true
	return false
static func attached_unit_host(host_slug: String) -> bool: return host_slug in ["nemesis-claw", "red-corsairs-raiders"]

# Masters of the Maelstrom, Red Corsairs and Kravek Morne
static func choice_samples(state: Dictionary, squad: int, mode: String, model_id: int = -1) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "masters-of-the-maelstrom"): return {"error": "Choice Samples requires Masters of the Maelstrom."}
	if str(state.get("phase", "")) != "command": return {"error": "Choice Samples is used in your Command phase."}
	if _used_turn(state, "choice-samples:%d" % squad): return {"error": "Choice Samples has already been used this Command phase."}
	if mode == "return":
		for unit: Dictionary in _units(state, squad, false):
			if int(unit.get("wounds", 0)) > 0 or _has_keyword(unit, "CHARACTER"): continue
			unit.wounds = maxi(1, int(unit.get("max_wounds", 1)))
			_mark_turn(state, "choice-samples:%d" % squad)
			return {"ok": true, "returned": true, "model_id": model_id}
		return {"error": "No destroyed non-Character model to return."}
	if mode == "cp":
		for unit_key: Variant in state.get("units", {}):
			var unit: Dictionary = state.units[unit_key]
			if int(unit.get("owner", -2)) != _owner(state, squad) or int(unit.get("wounds", 0)) <= 0: continue
			if not _has_keyword(unit, "HERETIC ASTARTES") or not _has_keyword(unit, "INFANTRY"): continue
			if int(unit.get("squad", -1)) == squad or not _below_starting_strength(state, int(unit.get("squad", -1))): continue
			if _within_range(state, squad, int(unit.get("squad", -1)), 3.0):
				_mark_turn(state, "choice-samples:%d" % squad)
				return {"ok": true, "cp": 1}
		return {"error": "No friendly Heretic Astartes Infantry below Starting Strength within 3\"."}
	return {"error": "Choice Samples mode must be 'return' or 'cp'."}
static func fleet_command_available(state: Dictionary, squad: int) -> bool: return enabled(state) and _squad_has_slug(state, squad, "masters-of-the-maelstrom")
static func fleet_command_redeploy(state: Dictionary, squad: int, unit_ids: Array) -> Dictionary:
	if not fleet_command_available(state, squad): return {"error": "Fleet Command requires Masters of the Maelstrom."}
	if unit_ids.size() > 3: return {"error": "Fleet Command redeploys up to three units."}
	return {"ok": true, "units": unit_ids, "strategic_reserves": true}
static func plunder_mortal_wounds(state: Dictionary, squad: int, target_squad: int, roller: Callable = Callable(), d3_roller: Callable = Callable()) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "masters-of-the-maelstrom"): return {"error": "Plunder requires Masters of the Maelstrom."}
	var key := "plunder:%d" % squad
	if _used_once(state, key): return {"error": "Plunder is once per battle."}
	if str(state.get("phase", "")) != "movement": return {"error": "Plunder is used after this unit ends a Normal move."}
	if not _within_range(state, squad, target_squad, 12.0): return {"error": "The target is not within 12\"."}
	var roll := clampi(int(roller.call()) if roller.is_valid() else 1, 1, 6)
	if roll < 2: return {"ok": true, "roll": roll, "mortal_wounds": 0, "used": false}
	_mark_once(state, key)
	return {"ok": true, "roll": roll, "mortal_wounds": clampi(int(d3_roller.call()) if d3_roller.is_valid() else 2, 1, 3) + 1, "used": true}
static func record_trophy_taker_kill(state: Dictionary, squad: int) -> void:
	if enabled(state) and _squad_has_slug(state, squad, "red-corsairs-raiders"): _mark_once(state, "trophy-takers:%d" % squad)
static func raiders_due_available(state: Dictionary, squad: int) -> bool: return enabled(state) and _raiders_due_available(state, squad)
static func set_hated_foe(state: Dictionary, model_id: int, target_squad: int) -> Dictionary:
	if not enabled(state) or not state.get("units", {}).has(model_id) or _slug(state.units[model_id]) != "kravek-morne": return {"error": "Architect of Ruin requires Kravek Morne."}
	ensure_state(state)
	state.chaos_space_marines.hated_foe[model_id] = target_squad
	return {"ok": true, "target_squad": target_squad}
static func crushing_charge_mortal_wounds(state: Dictionary, squad: int, enemy_squad: int, roller: Callable = Callable(), d3_roller: Callable = Callable()) -> Dictionary:
	if not enabled(state) or not _squad_has_slug(state, squad, "mutilators"): return {"error": "Crushing Charge requires Mutilators."}
	if not _charged(state, squad) or not _squads_engaged(state, squad, enemy_squad): return {"error": "Crushing Charge requires a Charge move into Engagement Range."}
	var models := 0
	for unit: Dictionary in _units(state, squad, true):
		for enemy: Dictionary in _units(state, enemy_squad, true):
			if Geometry.within_engagement(unit, enemy): models += 1; break
	var mortals := 0
	for _i in range(models):
		if int(roller.call()) >= 4: mortals += clampi(int(d3_roller.call()) if d3_roller.is_valid() else 2, 1, 3)
	return {"ok": true, "mortal_wounds": mortals}

# Lifecycle
static func start_battle_round(state: Dictionary) -> void:
	if not enabled(state): return
	ensure_state(state)
	state.chaos_space_marines.chance_for_glory = {}
	state.chaos_space_marines.unholy_bloodshed = {}
	state.chaos_space_marines.warp_rift_firepower = {}
	state.chaos_space_marines.daemonic_ordnance = {}
	state.chaos_space_marines.dark_ritual = {}
static func start_command(state: Dictionary) -> void:
	if not enabled(state): return
	ensure_state(state)
	var active := int(state.get("active", -1))
	for unit_key: Variant in state.get("units", {}):
		var unit: Dictionary = state.units[unit_key]
		if int(unit.get("owner", -2)) != active or int(unit.get("wounds", 0)) <= 0: continue
		if _slug(unit) != "chaos-space-marines-chaos-rhino": continue
		if int(unit.get("wounds", 0)) < int(unit.get("max_wounds", unit.get("wounds", 0))): unit.wounds = int(unit.get("wounds", 0)) + 1
static func end_turn(state: Dictionary) -> void:
	if not enabled(state): return
	ensure_state(state)
	state.chaos_space_marines.used_turn = {}
	state.chaos_space_marines.dark_ritual = {}
	state.chaos_space_marines.unholy_bloodshed = {}
	state.chaos_space_marines.warp_rift_firepower = {}
	state.chaos_space_marines.daemonic_ordnance = {}
	state.chaos_space_marines.spirit_thief = {}
	state.chaos_space_marines.malign_cover = {}
