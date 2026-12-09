extends SceneTree
const RuleTriggerRegistry = preload("res://scripts/edition_11/rule_trigger_registry.gd")
const FactionRegistry = preload("res://scripts/edition_11/faction_registry.gd")
const Doctrines = preload("res://scripts/edition_11/combat_doctrines.gd")
const AttackPlan = preload("res://scripts/edition_11/attack_plan.gd")
const Capabilities = preload("res://scripts/edition_11/capabilities.gd")

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _is_hidden_stub(state: Dictionary, model_id: int) -> bool:
	return bool(state.get("hidden_stub", {}).get(model_id, false))

func _initialize() -> void:
	# 1. RuleTriggerRegistry ordering, tie-breaking, unregister, clear_all
	RuleTriggerRegistry.clear_all()
	var call_log: Array[String] = []
	RuleTriggerRegistry.register("end_movement", "z_last_tie", func(_s: Dictionary) -> void: call_log.append("z_last_tie"), 10)
	RuleTriggerRegistry.register("end_movement", "a_first_tie", func(_s: Dictionary) -> void: call_log.append("a_first_tie"), 10)
	RuleTriggerRegistry.register("end_movement", "early_prio", func(_s: Dictionary) -> void: call_log.append("early_prio"), 5)
	var ids := RuleTriggerRegistry.registered_ids("end_movement")
	check(ids == ["early_prio", "a_first_tie", "z_last_tie"], "Priority and alphabetical tie-breaking order registered triggers cleanly")

	var stub_state := {"turn": 1, "active": 1, "phase": "movement", "squads": {}, "units": {}}
	FactionRegistry.hook_end_movement(stub_state)
	check(call_log == ["early_prio", "a_first_tie", "z_last_tie"], "FactionRegistry.hook_end_movement fires registered RuleTriggerRegistry handlers in order")

	RuleTriggerRegistry.unregister("end_movement", "a_first_tie")
	call_log.clear()
	FactionRegistry.hook_start_command(stub_state)
	check(call_log.is_empty(), "Unrelated event does not fire end_movement handlers")
	FactionRegistry.hook_end_movement(stub_state)
	check(call_log == ["early_prio", "z_last_tie"], "Unregistered handler no longer fires on hook_end_movement")

	# 2. collect_int_modifier through FactionRegistry.hook_attacker_wound_modifier
	RuleTriggerRegistry.register("attacker_wound_modifier", "mod_a", func(_s: Dictionary, _sq: int, _m: int, _t: int, _melee: bool) -> int: return 1, 10)
	RuleTriggerRegistry.register("attacker_wound_modifier", "mod_b", func(_s: Dictionary, _sq: int, _m: int, _t: int, _melee: bool) -> int: return -1, 20)
	var empty_combat_state := {"turn": 1, "phase": "shooting", "squads": {}, "units": {}}
	check(FactionRegistry.hook_attacker_wound_modifier(empty_combat_state, 1, 101, 2, false) == 0, "hook_attacker_wound_modifier sums all RuleTriggerRegistry integer modifiers")
	RuleTriggerRegistry.unregister("attacker_wound_modifier", "mod_b")
	check(FactionRegistry.hook_attacker_wound_modifier(empty_combat_state, 1, 101, 2, false) == 1, "hook_attacker_wound_modifier returns remaining modifier after unregister")

	# 3. combine_reroll progression & apply_weapon_bonuses
	RuleTriggerRegistry.register("test_reroll", "none_cb", func() -> String: return "none", 10)
	check(RuleTriggerRegistry.combine_reroll("test_reroll", "none", []) == "none", "combine_reroll preserves none")
	RuleTriggerRegistry.register("test_reroll", "ones_cb", func() -> String: return "ones", 20)
	check(RuleTriggerRegistry.combine_reroll("test_reroll", "none", []) == "ones", "combine_reroll upgrades none -> ones")
	RuleTriggerRegistry.register("test_reroll", "all_cb", func() -> String: return "all", 30)
	check(RuleTriggerRegistry.combine_reroll("test_reroll", "ones", []) == "all", "combine_reroll upgrades ones -> all")

	RuleTriggerRegistry.register("weapon_bonuses", "strength_bump", func(_s: Dictionary, _sq: int, _m: int, _tsq: int, _melee: bool, prof: Dictionary) -> void:
		prof["strength"] = int(prof.get("strength", 4)) + 2
	)
	var prof := {"strength": 4}
	RuleTriggerRegistry.apply_weapon_bonuses(stub_state, 1, 101, 2, false, prof)
	check(int(prof.get("strength", 0)) == 6, "apply_weapon_bonuses mutates weapon profile dictionary")
	RuleTriggerRegistry.clear_all()
	check(RuleTriggerRegistry.registered_ids("end_movement").is_empty(), "clear_all empties all registered handlers")

	# 4. Vanguard Ambushers end_movement marking & AttackPlan integration
	check(Capabilities.supported("vanguard-ambushers"), "vanguard-ambushers capability must be supported")
	var vstate := {
		"turn": 2,
		"active": 1,
		"phase": "movement",
		"hidden_stub": {101: true, 102: true, 103: false, 104: true},
		"squads": {
			1: {"owner": 1},
			2: {"owner": 1},
			3: {"owner": 1},
		},
		"units": {
			101: {"owner": 1, "squad": 1, "definition_id": "40kdc:11e:adeptus-astartes:infiltrator-squad", "wounds": 2, "on_battlefield": true, "keywords": ["ADEPTUS ASTARTES", "INFANTRY", "PHOBOS"]},
			102: {"owner": 1, "squad": 1, "definition_id": "40kdc:11e:adeptus-astartes:infiltrator-squad", "wounds": 2, "on_battlefield": true, "keywords": ["ADEPTUS ASTARTES", "INFANTRY", "PHOBOS"]},
			103: {"owner": 1, "squad": 2, "definition_id": "40kdc:11e:adeptus-astartes:infiltrator-squad", "wounds": 2, "on_battlefield": true, "keywords": ["ADEPTUS ASTARTES", "INFANTRY", "PHOBOS"]},
			104: {"owner": 1, "squad": 3, "definition_id": "40kdc:11e:adeptus-astartes:intercessor-squad", "wounds": 2, "on_battlefield": true, "keywords": ["ADEPTUS ASTARTES", "INFANTRY", "TACTICUS"]},
		},
	}
	Doctrines.enable(vstate, {1: "phobos-shock-force"})
	Doctrines.end_movement_vanguard_ambushers(vstate, Callable(self, "_is_hidden_stub"))

	vstate.phase = "shooting"
	check(AttackPlan.vanguard_wound_reroll(vstate, 1, false) == "ones", "Fully hidden Phobos unit gains Wound reroll of 1 in Shooting")
	check(AttackPlan.vanguard_wound_reroll(vstate, 2, false) == "none", "Unhidden Phobos unit gets no Vanguard Ambushers mark")
	check(AttackPlan.vanguard_wound_reroll(vstate, 3, false) == "none", "Hidden non-Phobos unit gets no Vanguard Ambushers mark")

	vstate.phase = "fight"
	check(AttackPlan.vanguard_wound_reroll(vstate, 1, true) == "ones", "Marked Phobos unit keeps Wound reroll of 1 in Fight phase of same turn")
	vstate.turn = 3
	check(AttackPlan.vanguard_wound_reroll(vstate, 1, true) == "none", "Vanguard Ambushers mark expires at the next turn")

	print("M9 trigger registry & vanguard ambushers checks: %d failures" % failures)
	quit(0 if failures == 0 else 1)
