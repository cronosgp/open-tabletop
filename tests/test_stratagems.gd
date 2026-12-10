extends SceneTree
const Prepared = preload("res://scripts/edition_11/prepared_training.gd")
const C = Prepared.Combat
const MatchSave = preload("res://scripts/match_save.gd")
const S = C.Stratagems
var rolls := 0
var failures := 0
const TEST_SAVE_ROOT := "user://test-isolated/stratagems"
func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1
func die() -> int:
	rolls += 1
	return 1
func fixture() -> Dictionary:
	var state := Prepared.initial_state({"core_stratagems": true})
	state.phase = "command"
	state.cp = {1: 2, 2: 2}
	for squad in [1, 3]:
		for model in C.living(state, squad).slice(2): state.units[model].wounds = 0
	return state
func _remove_tree(path: String) -> void:
	var dir := DirAccess.open(path)
	if dir == null: return
	dir.list_dir_begin()
	var entry := dir.get_next()
	while entry != "":
		var full := path.path_join(entry)
		if dir.current_is_dir(): _remove_tree(full)
		else: DirAccess.remove_absolute(full)
		entry = dir.get_next()
	dir.list_dir_end()
	DirAccess.remove_absolute(path)
func _cleanup_saves() -> void:
	MatchSave.clear_storage_dir_override()
	_remove_tree(ProjectSettings.globalize_path(TEST_SAVE_ROOT))
func _initialize() -> void: call_deferred("run")
func run() -> void:
	_cleanup_saves()
	MatchSave.set_storage_dir_override(TEST_SAVE_ROOT)
	check(not Prepared.initial_state().has("stratagems"), "stratagems:18")
	check(Prepared.initial_state().pack_hash != Prepared.initial_state({"core_stratagems": true}).pack_hash, "stratagems:19")
	check(Prepared.initial_state({"core_stratagems": 1}).has("error"), "stratagems:20")
	var roster = preload("res://scripts/edition_11/training_roster.gd")
	var marine: Dictionary = roster.inspect(roster.template("Space Marines", "training", 500).list).selection
	var necron: Dictionary = roster.inspect(roster.template("Necrons", "training", 500).list).selection
	var configured := Prepared.initial_state({"core_stratagems": true}, {1: marine, 2: necron})
	check(configured.saved_army_setup.options.core_stratagems and Prepared.from_setup(configured.saved_army_setup).pack_hash == configured.pack_hash, "stratagems:25")
	var state := fixture()
	check(C.advance_phase(state, 1, 0, die).is_empty(), "stratagems:27")
	check(state.phase == "command" and rolls == 0 and state.cp[1] == 2 and S.pending(state).remaining == [1, 3], "stratagems:28")
	var command_close_frame := C.ResolutionFrames.current(state)
	check(command_close_frame.get("kind", "") == "phase-close" and command_close_frame.get("action_id", "") == "phase-close:%d:command" % state.turn and command_close_frame.get("status", "") == "suspended", "stratagems:30")
	var reaction_decision := S.pending_decision(state)
	check(reaction_decision.get("resume_frame_id", "") == command_close_frame.get("frame_id", "") and reaction_decision.get("action_id", "") == command_close_frame.get("action_id", ""), "stratagems:32")
	var restored: Dictionary = bytes_to_var(var_to_bytes(state))
	var restored_decision := S.pending_decision(restored)
	check(C.ResolutionFrames.current(restored) == command_close_frame and not S.pending(restored).is_empty(), "stratagems:35")
	check(restored_decision.get("decision_id", "") == reaction_decision.get("decision_id", "") and restored_decision.get("legal_options", []) == reaction_decision.get("legal_options", []) and restored_decision.get("priority_player_id", -1) == reaction_decision.get("priority_player_id", -1) and restored_decision.get("resume_frame_id", "") == reaction_decision.get("resume_frame_id", ""), "stratagems:36")
	check(not C.PhaseCloseGate.close_request_error(restored, 1, restored.revision).is_empty(), "stratagems:37")
	check("pending decision" in C.PhaseCloseGate.close_request_error(state, 1, state.revision), "stratagems:38")
	var original := var_to_bytes(state)
	check(not C.advance_phase(state, 1, state.revision, die).is_empty(), "stratagems:40")
	check(not C.move(state, 1, 100, Vector2(-10, 0), state.revision).is_empty(), "stratagems:41")
	check(not C.resolve_command_reaction(state, 2, 1, "insane-bravery", state.revision, die).is_empty(), "stratagems:42")
	check(not C.resolve_command_reaction(state, 1, 2, "insane-bravery", state.revision, die).is_empty(), "stratagems:43")
	check(not C.resolve_command_reaction(state, 1, 1, "unknown", state.revision, die).is_empty(), "stratagems:44")
	check(not C.resolve_command_reaction(state, 1, 1, "insane-bravery", -1, die).is_empty(), "stratagems:45")
	check(var_to_bytes(state) == original and rolls == 0, "stratagems:46")
	state.cp[1] = 0
	check(not S.use_error(state, 1, 1, "insane-bravery", state.revision).is_empty(), "stratagems:48")
	state.cp[1] = 2
	state.squads[1].battle_shocked = true
	check(not S.use_error(state, 1, 1, "insane-bravery", state.revision).is_empty(), "stratagems:51")
	state.squads[1].battle_shocked = false
	state.squads[1].stats.leadership_target = null
	check(not C.resolve_command_reaction(state, 1, 1, "insane-bravery", state.revision, die).is_empty() and state.cp[1] == 2, "stratagems:54")
	state.squads[1].stats.leadership_target = 6
	check(C.resolve_command_reaction(state, 1, 3, "insane-bravery", state.revision, die).is_empty(), "stratagems:56")
	check(state.cp[1] == 1 and state.cp[2] == 2 and rolls == 0 and state.stratagems.uses.size() == 1, "stratagems:57")
	check(S.pending(state).remaining == [1] and state.last_morale[0].automatic, "stratagems:58")
	check(not S.use_error(state, 1, 1, "insane-bravery", state.revision).is_empty(), "stratagems:59")
	original = var_to_bytes(state)
	check(not C.resolve_command_reaction(state, 1, 1, "", state.revision, func(): return 0).is_empty(), "stratagems:61")
	check(var_to_bytes(state) == original, "stratagems:62")
	check(C.resolve_command_reaction(state, 1, 1, "", state.revision, die).is_empty(), "stratagems:63")
	check(state.phase == "movement" and rolls == 2 and state.squads[1].battle_shocked and state.last_morale.size() == 2 and C.ResolutionFrames.current(state).is_empty(), "stratagems:64")
	check(state.cp[1] == 1 and state.stratagems.uses.size() == 1, "stratagems:65")
	# The once-per-battle restriction survives a later Command phase.
	state.turn += 2
	state.phase = "command"
	state.cp[1] = 5
	check(C.advance_phase(state, 1, state.revision, die).is_empty(), "stratagems:70")
	check(not S.use_error(state, 1, 3, "insane-bravery", state.revision).is_empty(), "stratagems:71")
	# UI, save, pending-window restoration and no dice on automatic success.
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game.stratagem_choice.button_pressed = true
	game.match_save_path = MatchSave.current_path()
	game._start_prepared_match()
	game.state = fixture()
	game._reset_history()
	game._request_end()
	check(game.action_groups.reaction.container.visible and game.end_button.disabled and not game.reaction_use.disabled, "stratagems:80")
	var random_state: int = game.rng.state
	game._load_match()
	check(not S.pending(game.state).is_empty() and game.rng.state == random_state and game.core_stratagems, "stratagems:83")
	game._request_command_reaction("insane-bravery")
	check(game.rng.state == random_state and game.state.cp[1] == 1, "stratagems:85")
	game._load_match()
	check(game.state.get("stratagems", {}).get("uses", []).size() == 1 and game.state.cp[1] == 1, "stratagems:87")
	var config_before: Dictionary = game._save_config().duplicate(true)
	var state_before: Dictionary = game.state.duplicate(true)
	game._start_objectives(10)
	check(game._save_config() == config_before and game.state == state_before, "stratagems:91")
	# Explicit migration of pre-option saves keeps the old state/hash unchanged.
	game._start_objectives()
	var config: Dictionary = game._save_config()
	config.erase("core_stratagems")
	check(game.MatchSave.write(game.state, config, game.rng.state, {}).is_empty(), "stratagems:96")
	game._load_match()
	check(not game.core_stratagems and not game.state.has("stratagems"), "stratagems:98")
	game.saved_army_mode = true
	game.mode = "client"
	game.submitted_army = necron
	game.receive_state(configured)
	check(game.mode == "local" and not game.state.has("stratagems"), "stratagems:103")
	check("stratagem option" in game.status.text, "stratagems:104")
	print("STRATAGEM WINDOWS: %d failures" % failures)
	game.free()
	_cleanup_saves()
	quit(0 if failures == 0 else 1)

