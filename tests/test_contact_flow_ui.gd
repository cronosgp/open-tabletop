extends SceneTree

var failures := 0
func three() -> int: return 3
func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1
func _initialize() -> void: call_deferred("run")

func fixture(game) -> void:
	game.mode = "local"
	game._start_objectives()
	game._dismiss_home(1)
	if game.tactical_overlay_content != null: game._close_tactical_screen()
	for id: int in game.state.units:
		if id not in [100, 200]: game.state.units[id].wounds = 0
	game.state.phase = "charge"
	game.state.units[100].position = Vector2(-8, -8)
	game.state.units[200].position = Vector2(-3, -8)
	game.selected = -1
	game.state.revision += 1 # Direct fixture edits bypass commands; bump so picker caches rebuild.
	game._refresh()
	game._sync_gameplay_workspace() # Normally deferred to frame end; tests run synchronously.

func confirm_guided_melee(game, model: int, target_squad: int, defender: int) -> bool:
	game.selected = model
	game._refresh()
	game._begin_attack_plan()
	if game.attack_draft.is_empty() or not bool(game.attack_draft.get("melee", false)): return false
	if game.action_unit_picker.visible: return false
	for idx: int in range(game.plan_target.item_count):
		if game.plan_target.get_item_id(idx) == target_squad:
			game.plan_target.select(idx)
			break
	var melee_options: Array = game.Combat.AttackPlan.Equipment.choices(game.state, model, true)
	if not melee_options.is_empty():
		var attacks_value: Variant = melee_options[0].stats.get("attacks", 1)
		if attacks_value is int or attacks_value is float:
			if float(attacks_value) > 0.0: game.plan_amount.value = int(round(float(attacks_value)))
	game._assign_all_attack()
	if game.attack_draft.entries.is_empty() or game.plan_confirm.disabled: return false
	for entry: Dictionary in game.attack_draft.entries:
		if int(entry.get("target", -1)) != target_squad: return false
	game.rng.seed = 20261212
	var revision_before: int = game.state.revision
	game._confirm_attack_plan()
	if game.state.revision == revision_before: return false
	var guard := 0
	while not game.state.pending_attack.is_empty() and guard < 80:
		guard += 1
		var current: Dictionary = game.state.pending_attack.get("current", {})
		var victim_squad: int = int(current.get("target", target_squad))
		var victim := -1
		for mid: int in game.state.units:
			var unit: Dictionary = game.state.units[mid]
			if int(unit.squad) == victim_squad and int(unit.wounds) > 0 and bool(unit.get("on_battlefield", true)):
				victim = mid
				break
		if victim < 0: break
		var rev: int = game.state.revision
		game._apply_allocate_damage(defender, victim, rev)
		if game.state.revision == rev: break
	return game.attack_draft.is_empty()

func run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	fixture(game)
	check(game.action_unit_picker.visible and game.selected == 100 and not game.charge_button.disabled, "Charge preselects the first eligible unit so Roll charge is actionable")
	var before := var_to_str(game.state)
	game.action_unit_picker.item_selected.emit(1)
	check(game.selected == 100 and not game.charge_button.disabled and var_to_str(game.state) == before, "Charge unit selection neither rolls dice nor mutates state")
	game.state.units[200].position = Vector2(10, 8)
	game.state.revision += 1
	game._refresh()
	check(game.charge_button.disabled and "12 inches" in game.action_groups.contact.reason.text and game.action_unit_picker.is_item_disabled(1), "Out-of-range declaration uses the command's read-only eligibility")
	game.state.units[200].position = Vector2(-3, -8)
	game.state.revision += 1
	check(game.Combat.declare_charge(game.state, 1, 100, game.state.revision, three).error.is_empty(), "Open target selection after charge roll")
	game._refresh()
	check(game.charge_targets.visible and game.charge_target_buttons.has(2) and not game.charge_target_buttons[2].disabled, "Rolled charge exposes available enemy units")
	check(not game.action_groups.phase.container.visible and not game.action_unit_picker.visible and game.begin_contact_button.disabled, "Unresolved charge keeps target choice exclusive")
	before = var_to_str(game.state)
	game._refresh()
	check(var_to_str(game.state) == before and game.state.pending_charge.targets.is_empty(), "Refresh does not choose targets or alter dice")
	var rolls: Array = game.state.pending_charge.rolls.duplicate()
	game.charge_target_buttons[2].toggled.emit(true)
	check(game.state.pending_charge.targets == [2] and game.charge_target_buttons[2].button_pressed and not game.begin_contact_button.disabled, "Target toggle dispatches the existing selection command")
	game.charge_target_buttons[2].toggled.emit(false)
	check(game.state.pending_charge.targets.is_empty() and game.state.pending_charge.rolls == rolls, "Target can be removed without granting another roll")
	game.charge_target_buttons[2].toggled.emit(true)
	check(game.Combat.begin_contact_move(game.state, 1, 100, "charge", game.state.revision).is_empty(), "Begin charge placement")
	before = var_to_str(game.state)
	game._refresh()
	check(var_to_str(game.state) == before and game.confirm_contact_button.disabled and game.action_groups.contact.reason.visible, "Invalid preview reports the final validator reason without mutating state")
	check(not game.charge_targets.visible and not game.charge_button.visible and game.cancel_contact_button.visible, "Placement shows confirmation/cancel instead of target/roll controls")
	check(game.Combat.stage_contact_move(game.state, 1, 100, Vector2(-4.4, -8), game.state.revision).is_empty(), "Place model within rolled charge")
	game._refresh()
	check(not game.confirm_contact_button.disabled and "Preview valid" in game.contact_flow.instruction.text, "Legal preview enables confirmation")
	check(game.Combat.finish_contact_move(game.state, 1, game.state.revision).is_empty(), "Confirm charge")
	check(game.Combat.advance_phase(game.state, 1, game.state.revision).is_empty(), "Enter Fight")
	# Engagement-seeded melee loop: buff both duelists so neither dies to the
	# first exchange and the defender retaliation remains deterministic.
	for id: int in [100, 200]:
		game.state.units[id].max_wounds = 12
		game.state.units[id].wounds = 12
	game.state.revision += 1
	game._refresh()
	check(game.action_unit_picker.visible and not game.plan_begin.visible and "Pile-in" in game.contact_flow.labels[1].text, "Pile-in has a unit selector and hides premature attack planning")
	check(not game.begin_contact_button.disabled, "Pile-in can be begun from the contact controls")
	game.begin_contact_button.pressed.emit()
	check(str(game.state.pending_contact.get("kind", "")) == "pile_in", "Begin pile-in button opens placement")
	var pile_dest: Vector2 = game.state.units[100].position.move_toward(game.state.units[200].position, 0.5)
	game._apply_contact_move(1, 100, pile_dest, game.state.revision)
	game._refresh()
	check(not game.confirm_contact_button.disabled, "Legal pile-in preview enables confirmation")
	game.confirm_contact_button.pressed.emit()
	check(game.state.pending_contact.is_empty(), "Confirmed pile-in finishes placement")
	check(game.Combat.advance_phase(game.state, 2, game.state.revision).is_empty(), "Decline second optional pile-in")
	game._refresh()
	check(game.state.fight_step == "attacks" and game.plan_begin.visible and "Plan attacks" in game.contact_flow.instruction.text, "Fight attacks explicitly lead to the planner")
	check(not game.action_groups.phase.container.visible and not game.begin_contact_button.visible, "Required melee planning hides redundant progression and ineligible overrun controls")
	check(confirm_guided_melee(game, 100, 2, 2), "Guided melee plan assigns and declares through the planner")
	check(bool(game.state.squads[1].get("fought", false)) and "melee" in str(game.state.get("last_attack", {}).get("message", "")), "Charging unit completes a melee attack")
	game.attack_draft = {}
	check(confirm_guided_melee(game, 200, 1, 1), "Defender retaliates through the guided melee planner")
	check(bool(game.state.squads[2].get("fought", false)), "Defender completes a melee attack")
	game._refresh()
	check(game.state.fight_step == "consolidate", "Both melee attacks finish the attack step")
	game.selected = 100
	game._refresh()
	check(not game.begin_contact_button.disabled, "Consolidation can be begun from the contact controls")
	game.begin_contact_button.pressed.emit()
	check(str(game.state.pending_contact.get("kind", "")).begins_with("consolidate"), "Begin consolidation button opens placement")
	game._apply_contact_move(1, 100, game.state.units[100].position.move_toward(game.state.units[200].position, 0.5), game.state.revision)
	game._refresh()
	check(not game.confirm_contact_button.disabled, "Legal consolidation preview enables confirmation")
	game.confirm_contact_button.pressed.emit()
	check(game.state.pending_contact.is_empty(), "Confirmed consolidation finishes placement")
	check(game.Combat.advance_phase(game.state, 2, game.state.revision).is_empty(), "Decline second optional consolidation")
	check(game.state.fight_step == "complete", "Consolidation completes the Fight phase")
	fixture(game)
	game.state.squads[3] = game.state.squads[2].duplicate(true)
	game.state.units[201].squad = 3
	game.state.units[201].wounds = 1
	game.state.units[201].position = Vector2(-3, -6)
	game.selected = 100
	game.Combat.declare_charge(game.state, 1, 100, game.state.revision, three)
	game._refresh()
	game.charge_target_buttons[2].toggled.emit(true)
	game.charge_target_buttons[3].toggled.emit(true)
	check(game.state.pending_charge.targets == [2, 3] and game.charge_target_buttons[2].button_pressed and game.charge_target_buttons[3].button_pressed, "Target list preserves multiple simultaneous charge targets")
	game.charge_target_buttons[2].toggled.emit(false)
	check(game.state.pending_charge.targets == [3] and game.state.pending_charge.maximum == 6, "Removing one target preserves the other selection and original roll")
	fixture(game)
	game.selected = 100
	game.Combat.declare_charge(game.state, 1, 100, game.state.revision, three)
	game.mode = "client"
	game._refresh()
	before = var_to_str(game.state)
	game._request_charge_target(200)
	check(not game.charge_targets.visible and var_to_str(game.state) == before and "Resolving charge targets" in game.decision_label.text, "Inactive client cannot dispatch a target choice")
	fixture(game)
	game.selected = 100
	game.Combat.Stratagems.enable(game.state, true)
	game.state.cp = {1: 4, 2: 4}
	game.Combat.declare_charge(game.state, 1, 100, game.state.revision, three)
	game._refresh()
	check(not game.Combat.Stratagems.pending(game.state).is_empty() and game.action_groups.reaction.container.visible and not game.contact_flow.visible and not game.action_unit_picker.visible, "Charge dice reaction takes priority over ordinary contact flow")
	# Multi-model assign-all: every ready living model joins the draft, the
	# dead squadmate does not, and the authoritative validator accepts it.
	fixture(game)
	if game.state.units.has(101):
		game.state.units[101].wounds = int(game.state.units[101].max_wounds)
		game.state.units[101].position = Vector2(-4.2, -6.2)
	game.state.units[100].position = Vector2(-4.4, -8)
	game.state.phase = "fight"
	game.state.fight_step = "attacks"
	game.state.fight_actor = 1
	game.state.squads[1].fight_eligible = true
	game.state.revision += 1
	game.selected = 100
	game._refresh()
	game._begin_attack_plan()
	check(not game.attack_draft.is_empty() and bool(game.attack_draft.get("melee", false)), "Multi-model melee plan begins")
	for idx: int in range(game.plan_target.item_count):
		if game.plan_target.get_item_id(idx) == 2:
			game.plan_target.select(idx)
			break
	var opts: Array = game.Combat.AttackPlan.Equipment.choices(game.state, 100, true)
	if not opts.is_empty():
		var atk: Variant = opts[0].stats.get("attacks", 1)
		if atk is int or atk is float:
			game.plan_amount.value = int(round(float(atk)))
	game._assign_all_attack()
	check(game.attack_draft.entries.size() == 2 and not game.plan_confirm.disabled, "Assign-all delegates every ready living model to the target")
	game.rng.seed = 20261212
	game._confirm_attack_plan()
	var guard := 0
	while not game.state.pending_attack.is_empty() and guard < 80:
		guard += 1
		var victim := -1
		for mid: int in game.state.units:
			var unit: Dictionary = game.state.units[mid]
			if int(unit.squad) == 2 and int(unit.wounds) > 0 and bool(unit.get("on_battlefield", true)):
				victim = mid
				break
		if victim < 0: break
		var rev: int = game.state.revision
		game._apply_allocate_damage(2, victim, rev)
		if game.state.revision == rev: break
	check(bool(game.state.squads[1].get("fought", false)), "Assign-all declaration resolves through the validator")
	# Partial-eligibility assign-all: when one living model is out of reach/range,
	# Assign-all only counts/assigns ready models, hides once none remain, and
	# Declare owns the sticky decision footer once the plan is valid.
	fixture(game)
	if game.state.units.has(101):
		game.state.units[101].wounds = int(game.state.units[101].max_wounds)
		game.state.units[101].position = Vector2(-9.5, -8.0)
	game.state.units[100].position = Vector2(-4.4, -8.0)
	game.state.phase = "fight"
	game.state.fight_step = "attacks"
	game.state.fight_actor = 1
	game.state.squads[1].fight_eligible = true
	game.state.revision += 1
	game.selected = 100
	game._refresh()
	game._begin_attack_plan()
	for idx: int in range(game.plan_target.item_count):
		if game.plan_target.get_item_id(idx) == 2:
			game.plan_target.select(idx)
			break
	if not opts.is_empty():
		var atk2: Variant = opts[0].stats.get("attacks", 1)
		if atk2 is int or atk2 is float:
			game.plan_amount.value = int(round(float(atk2)))
	game._refresh()
	check(game.plan_assign_all.visible and "(1)" in game.plan_assign_all.text, "Partial-eligibility Assign-all counts only ready models")
	check(game.decision_footer.primary_slot.get_child_count() == 1 and game.decision_footer.primary_slot.get_child(0) == game.plan_assign_all, "Before assignments exist, Assign-all is promoted to the footer")
	check(game.decision_footer.reason.visible and "Cannot confirm" in game.decision_footer.reason.text, "Disabled Declare reason stays visible while Assign is the footer primary")
	game._assign_all_attack()
	check(game.attack_draft.entries.size() == 1 and not game.plan_assign_all.visible and not game.plan_confirm.disabled, "After assigning ready models, no-op Assign-all hides even when out-of-range squadmates remain")
	check(game.decision_footer.primary_slot.get_child_count() == 1 and game.decision_footer.primary_slot.get_child(0) == game.plan_confirm, "Once a valid plan exists, Declare owns the sticky decision footer")
	# Base-locked pile-in: a model already touching an enemy base cannot move,
	# so beginning pile-in auto-selects the first unlocked living squadmate and
	# re-selecting the locked model explains why it cannot be placed.
	fixture(game)
	if game.state.units.has(101):
		game.state.units[101].wounds = int(game.state.units[101].max_wounds)
		game.state.units[101].position = Vector2(-5.5, -8.0)
	var touch_dist := float(game.state.units[100].radius) + float(game.state.units[200].radius)
	game.state.units[100].position = Vector2(-3.0, -8.0) - Vector2(touch_dist, 0.0)
	game.state.units[200].position = Vector2(-3.0, -8.0)
	game.state.phase = "fight"
	game.state.fight_step = "pile_in"
	game.state.fight_actor = 1
	game.state.active = 1
	game.state.auto_advance_empty_phases = false
	game.state.squads[1].fight_eligible = true
	game.state.revision += 1
	game.selected = 100
	game._refresh()
	game._apply_begin_contact(1, 100, "pile_in", game.state.revision)
	check(str(game.state.pending_contact.get("kind", "")) == "pile_in" and game.state.pending_contact.get("locked", {}).has(100), "Pile-in opens with the touching model locked in base contact")
	check(game.selected == 101, "Beginning pile-in auto-selects the first unlocked living model")
	game.selected = 100
	game._refresh()
	check("locked in base contact" in game.contact_reference.text, "Selecting a locked model explains the blocked placement")
	print("Contact flow UI checks: %d failures" % failures)
	quit(0 if failures == 0 else 1)
