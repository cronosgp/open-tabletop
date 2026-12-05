extends SceneTree

const CombatHud = preload("res://scripts/ui/combat_hud.gd")
const CombatTray = preload("res://scripts/ui/combat_tray.gd")
const MissionOverview = preload("res://scripts/ui/mission_overview.gd")
const WeaponKeywordHelp = preload("res://scripts/ui/weapon_keyword_help.gd")

var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _fits_in_width(control: Control, max_width: float) -> bool:
	return control.size.x <= max_width + 1.0 and control.size.x >= 0.0 and control.size.y >= 0.0

func _run() -> void:
	await _test_hud_focus_and_scales()
	await _test_mission_overview_focus_and_wrapping()
	await _test_combat_tray_focus_retention()
	await _test_weapon_glossary_keyboard_and_wrapping()
	await _test_live_match_overlay_and_cancel_focus()
	print("M5 accessibility UI checks: %d failures" % failures)
	quit(0 if failures == 0 else 1)

func _test_hud_focus_and_scales() -> void:
	var hud := CombatHud.new()
	root.add_child(hud)
	await process_frame
	hud.set_steps("shooting", 2, 1, 1)
	hud.set_score_text("P1 10 VP   P2 8 VP")
	check(hud.command_panel_button.focus_mode == Control.FOCUS_ALL, "HUD Actions button allows keyboard/controller focus")
	check(hud.tools_button.focus_mode == Control.FOCUS_ALL, "HUD Tools button allows keyboard/controller focus")
	check(hud.menu_button.focus_mode == Control.FOCUS_ALL, "HUD Menu button allows keyboard/controller focus")
	check(not hud.command_panel_button.focus_neighbor_right.is_empty(), "HUD Actions button has right focus neighbor")
	check(not hud.tools_button.focus_neighbor_left.is_empty() and not hud.tools_button.focus_neighbor_right.is_empty(), "HUD Tools button has left and right focus neighbors")
	check(not hud.menu_button.focus_neighbor_left.is_empty(), "HUD Menu button has left focus neighbor")

	for case_spec: Array in [
		[Vector2i(1280, 720), 1.0],
		[Vector2i(1280, 720), 1.2],
		[Vector2i(1600, 900), 1.1],
		[Vector2i(1920, 1080), 1.0],
		[Vector2i(2560, 1080), 1.2],
	]:
		var win_size: Vector2i = case_spec[0]
		var scale_factor: float = case_spec[1]
		root.size = win_size
		root.content_scale_factor = scale_factor
		await process_frame
		await process_frame
		var visible_rect := hud.get_viewport_rect()
		var header_rect := hud.header_panel.get_rect()
		check(header_rect.position.x >= 0.0 and header_rect.end.x <= visible_rect.size.x + 1.0, "HUD header fits horizontally at %s @ %.1fx" % [win_size, scale_factor])
		check(header_rect.end.y <= visible_rect.size.y * 0.4, "HUD header stays compact vertically at %s @ %.1fx" % [win_size, scale_factor])
		var actions_rect := hud.command_panel_button.get_global_rect()
		var tools_rect := hud.tools_button.get_global_rect()
		var menu_rect := hud.menu_button.get_global_rect()
		check(not actions_rect.intersects(tools_rect) and not tools_rect.intersects(menu_rect), "HUD utility buttons do not overlap at %s @ %.1fx" % [win_size, scale_factor])
	root.content_scale_factor = 1.0
	root.size = Vector2i(1280, 800)
	hud.queue_free()
	await process_frame

func _test_mission_overview_focus_and_wrapping() -> void:
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(720, 480)
	scroll.size = Vector2(720, 480)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var overview := MissionOverview.new()
	scroll.add_child(overview)
	root.add_child(scroll)
	await process_frame
	overview.present({
		"title": "Chapter Approved — Scorched Earth",
		"subtitle": "Round 2 · Player 1 turn",
		"show_scores": true,
		"scores": [
			{"label": "Player 1", "total": 15, "breakdown": "Primary 10 · Secondary 5", "details": []},
			{"label": "Player 2", "total": 10, "breakdown": "Primary 10 · Secondary 0", "details": []},
		],
		"details": ["Control and OC reflect the latest resolved boundary."],
		"objectives": [
			{"name": "Alpha Objective", "control": "Controlled by Player 1", "p1_oc": 6, "p2_oc": 0, "focus_available": true},
			{"name": "Beta Objective", "control": "Contested", "p1_oc": 4, "p2_oc": 4, "focus_available": true},
		],
		"history": ["Round 1: P1 scored +5 VP."],
	})
	await process_frame
	var focused := overview.focus_initial_control()
	check(focused != null and focused.has_focus(), "MissionOverview.focus_initial_control() focuses first objective button")
	check(overview.objective_cards.size() == 2, "MissionOverview renders two objective cards")
	var btn0: Button = overview.objective_cards[0].focus_button
	var btn1: Button = overview.objective_cards[1].focus_button
	check(btn0.get_node_or_null(btn0.focus_neighbor_bottom) == btn1, "Objective 1 bottom focus neighbor points to Objective 2")
	check(btn1.get_node_or_null(btn1.focus_neighbor_top) == btn0, "Objective 2 top focus neighbor points back to Objective 1")
	check(_fits_in_width(overview, 720.0), "MissionOverview stays within container width without horizontal overflow")

	overview.present({"title": "Training", "subtitle": "", "show_scores": false, "scores": [], "details": [], "objectives": [], "history": []})
	await process_frame
	check(overview.focus_initial_control() == null, "MissionOverview returns null when no objective focus buttons are visible")
	scroll.queue_free()
	await process_frame

func _test_combat_tray_focus_retention() -> void:
	var tray := CombatTray.new()
	tray.custom_minimum_size = Vector2(440, 260)
	tray.size = Vector2(440, 260)
	root.add_child(tray)
	await process_frame
	check(tray.expand_button.focus_mode == Control.FOCUS_ALL, "CombatTray expand_button supports FOCUS_ALL")
	check(tray.skip.focus_mode == Control.FOCUS_ALL, "CombatTray skip button supports FOCUS_ALL")
	check(tray.replay.focus_mode == Control.FOCUS_ALL, "CombatTray replay button supports FOCUS_ALL")
	check(tray.stages.focus_mode == Control.FOCUS_ALL, "CombatTray stages selector supports FOCUS_ALL")
	check(tray.speed.focus_mode == Control.FOCUS_ALL, "CombatTray speed selector supports FOCUS_ALL")

	var state := {
		"squads": {1: {"name": "Intercessor Squad"}, 2: {"name": "Necron Warriors"}},
		"units": {101: {"squad": 1}},
		"last_attack": {
			"revision": 4,
			"assignments": [{"model": 101, "target": 2}],
			"pools": [{
				"weapon_name": "Bolt Rifle",
				"target_squad": 2,
				"hit_rolls": [4, 5],
				"wound_rolls": [5],
				"save_rolls": [2],
				"saves_passed": 0,
				"unsaved": 1,
				"damage_applied": 1,
				"models_destroyed": 1,
			}],
		},
	}
	tray.sync(state, {}, true, true)
	tray.play(0, false)
	await process_frame
	tray.skip.grab_focus()
	check(tray.skip.has_focus(), "Skip button can receive focus during playback")
	tray.finish()
	await process_frame
	check(tray.replay.visible and tray.replay.has_focus(), "Finishing playback while skip has focus transfers focus to replay")

	tray._set_expanded(true)
	await process_frame
	tray.stages.grab_focus()
	check(tray.stages.has_focus(), "Stages dropdown can receive focus when expanded")
	tray._set_expanded(false)
	await process_frame
	check(tray.expand_button.has_focus(), "Collapsing dice tray transfers focus to expand_button")

	var restore_state := {"signaled": false}
	tray.focus_restore_requested.connect(func(): restore_state.signaled = true)
	tray.expand_button.grab_focus()
	await process_frame
	tray.reset()
	await process_frame
	check(restore_state.signaled, "Resetting/hiding tray while focused emits focus_restore_requested")
	tray.queue_free()
	await process_frame

func _test_weapon_glossary_keyboard_and_wrapping() -> void:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(460, 0)
	panel.size = Vector2(460, 0)
	var help := WeaponKeywordHelp.new()
	panel.add_child(help)
	root.add_child(panel)
	await process_frame
	check(help._toggle.focus_mode == Control.FOCUS_ALL, "Weapon glossary toggle accepts focus")
	check(help._content.focus_mode == Control.FOCUS_ALL, "Weapon glossary content accepts focus")
	check(help._toggle.autowrap_mode == TextServer.AUTOWRAP_WORD_SMART, "Weapon glossary toggle wraps cleanly")
	help._toggle.grab_focus()
	help._toggle.button_pressed = true
	await process_frame
	check(help._content.visible and "Hide weapon ability glossary" in help._toggle.text, "Toggling weapon glossary expands content")
	check(_fits_in_width(help, 460.0), "Expanded weapon glossary wraps cleanly within narrow rail width")
	panel.queue_free()
	await process_frame

func _test_live_match_overlay_and_cancel_focus() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game._start_guided_first_session()
	for _wait in range(300):
		if game.combat_enabled or game.local_visuals_ready_for_launch:
			break
		await process_frame
	if not game.combat_enabled and game.local_visual_preflight_pending:
		game.model_imports.automatic_finished.emit(0, 0, "Test baseline.")
		for _wait in range(180):
			if game.combat_enabled or game.local_visuals_ready_for_launch:
				break
			await process_frame
	if not game.combat_enabled and game.local_visuals_ready_for_launch:
		game._start_saved_match(true, true)
		for _wait in range(180):
			if game.combat_enabled:
				break
			await process_frame
	check(game.combat_enabled, "Live tactical match started for overlay focus verification")
	if game.combat_enabled:
		game.combat_hud.tools_button.grab_focus()
		await process_frame
		game._open_mission_overview()
		await process_frame
		await process_frame
		check(game.tactical_overlay.visible, "Mission overview opens inside tactical overlay")
		var owner_inside := root.gui_get_focus_owner()
		check(owner_inside != null and game.tactical_overlay.is_ancestor_of(owner_inside), "Opening Mission overview places focus inside the overlay")
		var cancel := InputEventAction.new()
		cancel.action = "ui_cancel"
		cancel.pressed = true
		game._unhandled_input(cancel)
		await process_frame
		await process_frame
		check(not game.tactical_overlay.visible, "ui_cancel closes Mission overview overlay")
		var restored := root.gui_get_focus_owner()
		check(restored == game.combat_hud.tools_button, "Closing tactical overlay via ui_cancel restores focus to the prior HUD control")
	if game.model_imports != null:
		var pending_worker: Variant = game.model_imports.preview_worker
		if pending_worker != null and pending_worker.is_started(): pending_worker.wait_to_finish()
		game.model_imports.preview_worker = null
		game.model_imports.visual_preparation_busy = false
		await process_frame
	game.free()
	await process_frame
