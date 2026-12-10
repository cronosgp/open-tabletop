extends SceneTree
## Focused checks for the three Imperial Agents secondary detachments.
const Rules = preload("res://scripts/edition_11/imperial_agents_rules.gd")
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
		"phase": "command",
		"battle_round": 1,
		"active": 1,
		"mission": {"objectives": []},
	}
	Rules.enable(state, {1: detachment, 2: detachment})
	return state

func _add(state: Dictionary, id: int, squad: int, owner: int, slug: String, position: Vector2, keywords: Array, enhancement: String = "") -> void:
	state.units[id] = {
		"definition_id": "40kdc:11e:imperial-agents:" + slug,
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
	var supported := DetachmentCatalog.supported_for_faction("Imperial Agents")
	check(supported.size() == 5, "All 5 Imperial Agents detachments are supported (got %d)" % supported.size())
	for detachment_id: String in ["ordo-xenos-alien-hunters", "ordo-hereticus-purgation-force", "veiled-blade-elimination-force"]:
		var found := false
		for entry: Dictionary in supported:
			if str(entry.id) == detachment_id and bool(entry.get("supported", false)):
				found = true
		check(found, "%s is supported in the catalog" % detachment_id)
	check(_count(Rules.ENHANCEMENTS, "ordo-xenos-alien-hunters") == 4, "Ordo Xenos has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "ordo-hereticus-purgation-force") == 4, "Ordo Hereticus has 4 Enhancements")
	check(_count(Rules.ENHANCEMENTS, "veiled-blade-elimination-force") == 4, "Veiled Blade has 4 Enhancements")
	check(_count(Rules.STRATAGEMS, "ordo-xenos-alien-hunters") == 6, "Ordo Xenos has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "ordo-hereticus-purgation-force") == 6, "Ordo Hereticus has 6 Stratagems")
	check(_count(Rules.STRATAGEMS, "veiled-blade-elimination-force") == 6, "Veiled Blade has 6 Stratagems")

	# Ordo Xenos: Deathwatch Mission Tactics.
	var state := _state("ordo-xenos-alien-hunters")
	_add(state, 1, 1, 1, "deathwatch-kill-team", Vector2.ZERO, ["AGENTS OF THE IMPERIUM", "DEATHWATCH", "INFANTRY"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	var furor := Rules.select_mission_tactic(state, 1, "furor")
	check(bool(furor.get("ok", false)), "Deathwatch Mission Tactics selects Furor")
	var furor_profile := {"strength": 4, "damage": 1, "ap": 0, "attacks": 2, "keywords": {}}
	Rules.apply_weapon_bonuses(state, 1, 1, 2, false, furor_profile)
	check(int(furor_profile.keywords.get("sustained-hits", 0)) >= 1, "Furor Tactics grants Sustained Hits 1 to Deathwatch weapons")
	check(not Rules.select_mission_tactic(state, 1, "furor").get("ok", false), "A Mission Tactic cannot be selected twice per battle")
	state.turn = 2
	state.phase = "command"
	check(bool(Rules.select_mission_tactic(state, 1, "malleus").get("ok", false)), "A second Mission Tactic can be selected in a later Command phase")
	var malleus_profile := {"strength": 4, "damage": 1, "ap": 0, "attacks": 2, "keywords": {}}
	Rules.apply_weapon_bonuses(state, 1, 1, 2, false, malleus_profile)
	check(bool(malleus_profile.keywords.get("lethal-hits", false)), "Malleus Tactics grants Lethal Hits to Deathwatch weapons")
	check(bool(Rules.set_adaptive_tactics(state, 1, "purgatus").get("ok", false)), "Adaptive Tactics overrides a Deathwatch unit's Mission Tactic")
	check(Rules.mission_tactic_for(state, 1) == "purgatus", "Adaptive Tactics override is active for that unit")

	# Ordo Hereticus: Root out Heresy and Ignis Judicium.
	state = _state("ordo-hereticus-purgation-force")
	_add(state, 1, 1, 1, "subductor-squad", Vector2.ZERO, ["AGENTS OF THE IMPERIUM", "ADEPTUS ARBITES", "INFANTRY"])
	for i in range(5):
		_add(state, 10 + i, 2, 2, "cultist-mob", Vector2(10 + i, 0), ["CHAOS", "INFANTRY"])
	state.squads[2]["starting_strength"] = 5
	check(Rules.ignores_cover(state, 1, 2, false), "Root out Heresy grants Ignores Cover to eligible Agents ranged weapons")
	var heresy_profile := {"strength": 4, "damage": 1, "ap": 0, "attacks": 2, "keywords": {}}
	Rules.apply_weapon_bonuses(state, 1, 1, 2, false, heresy_profile)
	check(int(heresy_profile.keywords.get("sustained-hits", 0)) >= 1, "Root out Heresy grants Sustained Hits 1 against a CHAOS unit with 5+ models")
	state.units[1].enhancement_id = "ignis-judicium"
	var ignis_profile := {"strength": 4, "damage": 1, "ap": 0, "attacks": 2, "keywords": {}}
	Rules.apply_weapon_bonuses(state, 1, 1, 2, false, ignis_profile)
	check(bool(ignis_profile.keywords.get("devastating-wounds", false)) and bool(ignis_profile.keywords.get("precision", false)) and int(ignis_profile.keywords.get("melta", 0)) == 1, "Ignis Judicium adds Devastating Wounds, Melta 1 and Precision")

	# Blackweave Shroud (Ordo Xenos enhancement).
	state = _state("ordo-xenos-alien-hunters")
	_add(state, 1, 1, 1, "inquisitor", Vector2.ZERO, ["AGENTS OF THE IMPERIUM", "INQUISITOR", "CHARACTER"], "blackweave-shroud")
	var fnp: Array = Rules.feels_no_pain_for_unit(state, state.units[1])
	check(fnp.any(func(entry: Variant) -> bool: return entry is Dictionary and int(entry.get("target", 0)) == 4), "Blackweave Shroud grants Feel No Pain 4+")

	# Veiled Blade: Extremis Sanction.
	state = _state("veiled-blade-elimination-force")
	_add(state, 1, 1, 1, "vindicare-assassin", Vector2.ZERO, ["AGENTS OF THE IMPERIUM", "OFFICIO ASSASSINORUM", "CHARACTER"], "micromelta-rounds")
	check(Rules.extremis_ability_available(state, 1, "shieldbreaker"), "Extremis Sanction makes Shieldbreaker available")
	check(bool(Rules.use_extremis_ability(state, 1, "shieldbreaker").get("ok", false)), "First Extremis use succeeds")
	check(not Rules.extremis_ability_available(state, 1, "shieldbreaker"), "An Extremis ability cannot be used twice in the same battle round")
	state.battle_round = 2
	check(Rules.extremis_ability_available(state, 1, "shieldbreaker"), "A second Extremis use is available in a later battle round")
	check(bool(Rules.use_extremis_ability(state, 1, "shieldbreaker").get("ok", false)), "Second Extremis use succeeds")
	state.battle_round = 3
	check(not Rules.extremis_ability_available(state, 1, "shieldbreaker"), "An Extremis ability is limited to twice per battle")
	check(Rules.extremis_points(state.units[1]) == 20, "Vindicare Micromelta Rounds add 20 points")

	# Enhancement target restrictions.
	check(Rules.enhancement_allowed_for_unit("amulet-of-auto-chastisement", "40kdc:11e:imperial-agents:imperial-agents-watch-master", ["AGENTS OF THE IMPERIUM", "CHARACTER"]), "Amulet of Auto-Chastisement is legal on a Watch Master")
	check(not Rules.enhancement_allowed_for_unit("amulet-of-auto-chastisement", "40kdc:11e:imperial-agents:inquisitor", ["AGENTS OF THE IMPERIUM", "CHARACTER"]), "Amulet of Auto-Chastisement is not legal on an Inquisitor")
	check(Rules.enhancement_allowed_for_unit("ignis-judicium", "40kdc:11e:imperial-agents:inquisitor", ["AGENTS OF THE IMPERIUM", "CHARACTER"]), "Ignis Judicium is legal on an Inquisitor")
	check(Rules.enhancement_allowed_for_unit("micromelta-rounds", "40kdc:11e:imperial-agents:vindicare-assassin", ["AGENTS OF THE IMPERIUM", "CHARACTER"]), "Micromelta Rounds is legal on a Vindicare Assassin")

	print("Imperial Agents secondary detachment checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)

func _count(table: Dictionary, detachment_id: String) -> int:
	var total := 0
	for key: Variant in table:
		if str(table[key].get("detachment", "")) == detachment_id:
			total += 1
	return total
