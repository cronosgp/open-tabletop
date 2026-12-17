extends SceneTree
## Focused checks for the five remaining T'au Empire secondary detachments.
const Rules = preload("res://scripts/edition_11/tau_empire_rules.gd")
const EffectDescriptorEngine = preload("res://scripts/edition_11/effect_descriptor_engine.gd")
const DetachmentCatalog = preload("res://scripts/edition_11/detachment_catalog.gd")

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func _state(detachment: String) -> Dictionary:
	var state := {
		"units": {},
		"squads": {},
		"turn": 1,
		"phase": "shooting",
		"battle_round": 1,
		"active": 1,
		"mission": {"objectives": []},
	}
	Rules.enable(state, {1: detachment, 2: detachment})
	return state

func _add(state: Dictionary, id: int, squad: int, owner: int, slug: String, position: Vector2, keywords: Array, enhancement: String = "") -> void:
	state.units[id] = {
		"definition_id": "40kdc:11e:tau-empire:" + slug,
		"squad": squad,
		"owner": owner,
		"wounds": 1,
		"max_wounds": 1,
		"position": position,
		"base": {"radius_inches": 1.0},
		"base_radius_inches": 1.0,
		"keywords": keywords,
		"movement": 6,
		"enhancement_id": enhancement,
		"melee_weapons": [{"id": "test-blade"}],
		"ranged_weapons": [{"id": "test-rifle"}],
	}
	if not state.squads.has(squad):
		state.squads[squad] = {"owner": owner, "starting_strength": 1, "attached": false, "name": slug}

func run() -> void:
	var supported := DetachmentCatalog.supported_for_faction("T'au Empire")
	check(supported.size() == 7, "All 7 T'au Empire detachments are supported (got %d)" % supported.size())
	for detachment_id: String in ["retaliation-cadre", "kroot-hunting-pack", "auxiliary-cadre", "experimental-prototype-cadre", "advanced-acquisition-cadre"]:
		var found := false
		for entry: Dictionary in supported:
			if str(entry.id) == detachment_id and bool(entry.get("supported", false)):
				found = true
		check(found, "%s is supported in the catalog" % detachment_id)
	check(_count(Rules.ENHANCEMENTS, "retaliation-cadre") == 4, "Retaliation Cadre has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "kroot-hunting-pack") == 4, "Kroot Hunting Pack has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "auxiliary-cadre") == 2, "Auxiliary Cadre has 2 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "experimental-prototype-cadre") == 3, "Experimental Prototype Cadre has 3 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "advanced-acquisition-cadre") == 2, "Advanced Acquisition Cadre has 2 Enhancements")
	check(_count(Rules.STRATAGEMS, "retaliation-cadre") == 6, "Retaliation Cadre has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "kroot-hunting-pack") == 6, "Kroot Hunting Pack has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "auxiliary-cadre") == 3, "Auxiliary Cadre has 3 Stratagems")
	check(_count(Rules.STRATAGEMS, "experimental-prototype-cadre") == 1, "Experimental Prototype Cadre has 1 Stratagem")
	check(_count(Rules.STRATAGEMS, "advanced-acquisition-cadre") == 3, "Advanced Acquisition Cadre has 3 Stratagems")

	# Retaliation Cadre: Bonded Heroes.
	var state := _state("retaliation-cadre")
	_add(state, 1, 1, 1, "crisis-battlesuits", Vector2.ZERO, ["T'AU EMPIRE", "BATTLESUIT", "INFANTRY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(7, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	var near_profile := {"strength": 4, "damage": 1, "ap": 0, "attacks": 2, "range_inches": 18.0, "keywords": {}}
	Rules.apply_weapon_bonuses(state, 1, 1, 2, false, near_profile)
	check(int(near_profile.strength) == 4 and int(near_profile.ap) == 0, "Bonded Heroes legacy weapon branch is guarded after promotion")
	var near_ctx := {}
	var near_fired := EffectDescriptorEngine.apply_to_combat(state, 1, 2, 1, false, near_ctx, near_profile)
	check(int(near_profile.strength) == 5 and int(near_profile.ap) == -1 and near_fired.any(func(row: Dictionary) -> bool: return str(row.get("id", "")) == "retaliation-strength") and near_fired.any(func(row: Dictionary) -> bool: return str(row.get("id", "")) == "retaliation-ap"), "Bonded Heroes authoritative descriptors grant +1 S and +1 AP within 8\" once")
	state.units[2].position = Vector2(11, 0)
	var mid_profile := {"strength": 4, "damage": 1, "ap": 0, "attacks": 2, "range_inches": 18.0, "keywords": {}}
	var mid_ctx := {}
	var mid_fired := EffectDescriptorEngine.apply_to_combat(state, 1, 2, 1, false, mid_ctx, mid_profile)
	check(int(mid_profile.strength) == 5 and int(mid_profile.ap) == 0 and mid_fired.any(func(row: Dictionary) -> bool: return str(row.get("id", "")) == "retaliation-strength") and not mid_fired.any(func(row: Dictionary) -> bool: return str(row.get("id", "")) == "retaliation-ap"), "Bonded Heroes authoritative descriptors grant only +1 S between 8\" and 12\"")

	# Kroot Hunting Pack: Hunter's Instincts and Skirmish Fighters.
	state = _state("kroot-hunting-pack")
	_add(state, 1, 1, 1, "kroot-carnivores", Vector2.ZERO, ["T'AU EMPIRE", "KROOT", "INFANTRY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	_add(state, 3, 2, 2, "intercessor-squad", Vector2(11, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	state.squads[2]["starting_strength"] = 2
	state.units[3].wounds = 0
	check(Rules.hit_bonus(state, 1, 1, 2, false) >= 1, "Hunter's Instincts adds +1 Hit below Starting Strength")
	state.squads[2]["starting_strength"] = 4
	check(Rules.attacker_wound_modifier(state, 1, 1, 2, false) >= 1, "Hunter's Instincts adds +1 Wound below Half-strength")
	check(Rules.invulnerable_save_override(state, state.units[1], true) == 6, "Skirmish Fighters grants a 6+ melee invulnerable save")
	check(Rules.invulnerable_save_override(state, state.units[1], false) == 5, "Skirmish Fighters grants a 5+ ranged invulnerable save")

	# Auxiliary Cadre: Integrated Command Structure.
	state = _state("auxiliary-cadre")
	state.phase = "shooting"
	_add(state, 1, 1, 1, "kroot-carnivores", Vector2.ZERO, ["T'AU EMPIRE", "KROOT", "INFANTRY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	_add(state, 3, 3, 1, "ghostkeel-battlesuit", Vector2(2, 0), ["T'AU EMPIRE", "BATTLESUIT", "VEHICLE"])
	var prey := Rules.mark_prey(state, 1, 2)
	check(bool(prey.get("ok", false)) and Rules.is_prey_marked(state, 2), "Harnessed Alien Instincts prey-marks an enemy")
	check(Rules.localised_stealth_projectors_applies(state, 3), "Localised Stealth Projectors applies near a Kroot unit")

	# Experimental Prototype Cadre: Superior Craftsmanship.
	state = _state("experimental-prototype-cadre")
	_add(state, 1, 1, 1, "crisis-commander", Vector2.ZERO, ["T'AU EMPIRE", "BATTLESUIT", "CHARACTER"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	var craft_profile := {"strength": 4, "damage": 1, "ap": 0, "attacks": 2, "range_inches": 18.0, "keywords": {}}
	Rules.apply_weapon_bonuses(state, 1, 1, 2, false, craft_profile)
	check(is_equal_approx(float(craft_profile.range_inches), 24.0), "Superior Craftsmanship adds 6\" to Battlesuit Character ranged weapons")

	# Advanced Acquisition Cadre: Expert Fieldcraft.
	state = _state("advanced-acquisition-cadre")
	_add(state, 1, 1, 1, "pathfinder-team", Vector2.ZERO, ["T'AU EMPIRE", "INFANTRY"])
	check(Rules.expert_fieldcraft_applies(state, 1), "Expert Fieldcraft applies to Pathfinder Teams")

	# Enhancement helpers.
	state = _state("retaliation-cadre")
	_add(state, 1, 1, 1, "crisis-battlesuits", Vector2.ZERO, ["T'AU EMPIRE", "BATTLESUIT"], "prototype-weapon-system")
	check(bool(Rules.set_prototype_weapon_mode(state, 1, "lethal-hits").get("ok", false)), "Prototype Weapon System records Lethal Hits")
	var proto_profile := {"strength": 4, "damage": 1, "ap": 0, "attacks": 2, "range_inches": 18.0, "keywords": {}}
	Rules.apply_weapon_bonuses(state, 1, 1, 2, false, proto_profile)
	check(bool(proto_profile.keywords.get("lethal-hits", false)), "Prototype Weapon System applies the chosen ability")
	state = _state("kroot-hunting-pack")
	_add(state, 1, 1, 1, "kroot-carnivores", Vector2.ZERO, ["T'AU EMPIRE", "KROOT"], "nomadic-hunter")
	check(is_equal_approx(Rules.move_bonus(state, 1), 3.0), "Nomadic Hunter adds 3\" Move")
	var nomadic_profile := {"strength": 4, "damage": 1, "ap": 0, "attacks": 2, "range_inches": 18.0, "keywords": {}}
	Rules.apply_weapon_bonuses(state, 1, 1, 2, false, nomadic_profile)
	check(bool(nomadic_profile.keywords.get("assault", false)), "Nomadic Hunter grants Assault")

	# Enhancement target restrictions.
	check(Rules.enhancement_allowed_for_unit("internal-grenade-racks", "40kdc:11e:tau-empire:crisis-battlesuits", ["T'AU EMPIRE", "BATTLESUIT", "CHARACTER"]), "Internal Grenade Racks is legal on a Battlesuit")
	check(Rules.enhancement_allowed_for_unit("student-of-kauyon", "40kdc:11e:tau-empire:kroot-trail-shaper", ["T'AU EMPIRE", "KROOT", "SHAPER", "CHARACTER"]), "Student of Kauyon is legal on a Kroot Shaper")
	check(Rules.enhancement_allowed_for_unit("negation-emitters", "40kdc:11e:tau-empire:stealth-battlesuits", ["T'AU EMPIRE", "BATTLESUIT"]), "Negation Emitters is legal on Stealth Battlesuits")
	check(not Rules.enhancement_allowed_for_unit("internal-grenade-racks", "40kdc:11e:tau-empire:fire-warriors", ["T'AU EMPIRE", "INFANTRY"]), "Internal Grenade Racks is not legal on Fire Warriors")

	print("T'au Empire secondary detachment checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)

func _count(table: Dictionary, detachment_id: String) -> int:
	var total := 0
	for key: Variant in table:
		if str(table[key].get("detachment", "")) == detachment_id:
			total += 1
	return total
