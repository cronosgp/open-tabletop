extends SceneTree
## Focused checks for the Thousand Sons datasheet unit-ability layer.
const Abilities = preload("res://scripts/edition_11/thousand_sons_unit_abilities.gd")
const Rules = preload("res://scripts/edition_11/thousand_sons_rules.gd")

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _initialize() -> void:
	call_deferred("run")

func _state() -> Dictionary:
	return {
		"units": {},
		"squads": {},
		"turn": 1,
		"phase": "shooting",
		"battle_round": 1,
		"active": 1,
		"mission": {"objectives": []},
		"thousand_sons": {"enabled": true},
	}

func _add(state: Dictionary, id: int, squad: int, owner: int, slug: String, position: Vector2, keywords: Array, role: String = "") -> void:
	state.units[id] = {
		"definition_id": "40kdc:11e:thousand-sons:" + slug,
		"squad": squad,
		"owner": owner,
		"wounds": 1,
		"max_wounds": 1,
		"position": position,
		"base": {"radius_inches": 1.0},
		"keywords": keywords,
		"movement": 6,
		"attachment_role": role,
		"wargear": [],
	}
	if not state.squads.has(squad):
		state.squads[squad] = {"owner": owner, "starting_strength": 1, "attached": role != "", "name": slug}

func run() -> void:
	var state := _state()
	_add(state, 1, 1, 1, "rubric-marines", Vector2.ZERO, ["THOUSAND SONS", "INFANTRY", "PSYKER"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	check(Abilities.wound_reroll(state, 1, 1, 2, false) == "ones", "Bringers of Change re-rolls a ranged Wound roll of 1")
	state.mission.objectives = [{"kind": "marker", "position": Vector2(10, 0), "controller": 2}]
	check(Abilities.wound_reroll(state, 1, 1, 2, false) == "failed", "Bringers of Change re-rolls the Wound roll against an objective you do not control")

	state = _state()
	_add(state, 1, 1, 1, "scarab-occult-terminators", Vector2.ZERO, ["THOUSAND SONS", "INFANTRY", "PSYKER"])
	check(Abilities.defender_wound_modifier(state, 1, 4, 5, true) == -1, "Rites of Coalescence subtracts 1 from Wound rolls while a Psyker is present")

	state = _state()
	_add(state, 1, 1, 1, "sorcerer-in-terminator-armour", Vector2.ZERO, ["THOUSAND SONS", "CHARACTER", "PSYKER"], "leader")
	_add(state, 2, 1, 1, "rubric-marines", Vector2(1, 0), ["THOUSAND SONS", "INFANTRY"], "bodyguard")
	_add(state, 3, 3, 2, "intercessor-squad", Vector2(20, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	var mark := Abilities.mark_by_fate(state, 1, 3)
	check(bool(mark.get("ok", false)), "Marked by Fate accepts a visible enemy unit")
	check(Abilities.hit_bonus(state, 1, 2, 3, false) == 1, "Marked by Fate adds +1 Hit against the marked unit")

	state = _state()
	_add(state, 1, 1, 1, "thousand-sons-forgefiend", Vector2.ZERO, ["THOUSAND SONS", "VEHICLE"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	var suppressed := Abilities.apply_blazing_salvoes(state, 1, 2)
	check(bool(suppressed.get("ok", false)) and Abilities.is_suppressed(state, 2), "Blazing Salvoes suppresses a target")
	check(Abilities.defender_hit_modifier(state, 2, false) == -1, "Suppressed targets suffer -1 Hit")

	state = _state()
	_add(state, 1, 1, 1, "magnus-the-red", Vector2.ZERO, ["THOUSAND SONS", "MONSTER", "CHARACTER", "PSYKER"])
	_add(state, 2, 2, 1, "rubric-marines", Vector2(3, 0), ["THOUSAND SONS", "INFANTRY", "PSYKER"])
	check(is_equal_approx(Abilities.move_bonus(state, 2), 2.0), "Time Flux adds 2\" to friendly Thousand Sons Move")

	state = _state()
	_add(state, 1, 1, 1, "exalted-sorcerer-on-disc-of-tzeentch", Vector2.ZERO, ["THOUSAND SONS", "CHARACTER", "PSYKER"])
	_add(state, 2, 2, 2, "intercessor-squad", Vector2(10, 0), ["ADEPTUS ASTARTES", "INFANTRY"])
	var tendrils := Abilities.apply_binding_tendrils(state, 1, 2)
	check(bool(tendrils.get("ok", false)), "Binding Tendrils ensnares an INFANTRY unit")
	check(is_equal_approx(Abilities.move_penalty(state, 2), -2.0) and Abilities.charge_modifier(state, 2) == -2, "Ensnared units suffer -2\" Move and -2 Charge")

	state = _state()
	_add(state, 1, 1, 1, "rubric-marines", Vector2.ZERO, ["THOUSAND SONS", "INFANTRY", "PSYKER"])
	state.units[1].wargear = ["instrument-of-chaos"]
	check(Abilities.charge_modifier(state, 1) == 1, "Instrument of Chaos adds +1 to Charge rolls")

	state = _state()
	_add(state, 1, 1, 1, "exalted-sorcerer", Vector2.ZERO, ["THOUSAND SONS", "CHARACTER", "PSYKER"], "leader")
	_add(state, 2, 1, 1, "rubric-marines", Vector2(1, 0), ["THOUSAND SONS", "INFANTRY"], "bodyguard")
	check(Abilities.invulnerable_save_override(state, state.units[2], false) == 4, "Arcane Shield grants a 4+ invulnerable save while leading")

	state = _state()
	_add(state, 1, 1, 1, "exalted-sorcerer", Vector2.ZERO, ["THOUSAND SONS", "CHARACTER", "PSYKER"], "leader")
	_add(state, 2, 1, 1, "rubric-marines", Vector2(1, 0), ["THOUSAND SONS", "INFANTRY"], "bodyguard")
	var profile := {"strength": 4, "damage": 1, "ap": 0, "attacks": 2, "keywords": {}}
	Abilities.apply_weapon_bonuses(state, 1, 2, 3, false, profile)
	check(bool(profile.keywords.get("lethal-hits", false)), "Empyric Guidance grants Lethal Hits while leading")

	state = _state()
	_add(state, 1, 1, 1, "rubric-marines", Vector2.ZERO, ["THOUSAND SONS", "INFANTRY"])
	Rules.enable(state, {1: "grand-coven"})
	check(Abilities.enabled(state), "Thousand Sons datasheet layer initialises with faction rules")

	print("Thousand Sons datasheet ability checks completed: %d failures" % failures)
	quit(0 if failures == 0 else 1)
