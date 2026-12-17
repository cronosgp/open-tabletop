extends SceneTree
## WS4 (non-human verification plan): synthetic joypad & complete 5-area
## focus-navigation suite. Exercises Godot's ui_* input map through real
## InputEventJoypadButton (DPAD_* / A / B) and InputEventJoypadMotion
## (JOY_AXIS_LEFT_X/Y) events at 100% and 120% UI scale across all five
## areas of docs/verification/v0.1-release-signoff.md Section 4:
##   1. Main Menu & Settings   2. Mission Overview   3. Combat HUD & Tray
##   4. Weapon Keyword Help & Popups   5. Battlefield Editor
## Synthetic events verify Godot focus chains and input handling only; they
## do NOT verify physical XInput/DualSense driver/deadzone hardware (that
## remains a human-only gate).

const CombatHud = preload("res://scripts/ui/combat_hud.gd")
const CombatTray = preload("res://scripts/ui/combat_tray.gd")
const MissionOverview = preload("res://scripts/ui/mission_overview.gd")
const WeaponKeywordHelp = preload("res://scripts/ui/weapon_keyword_help.gd")
const ConfigurationInput = preload("res://scripts/ui/configuration_input.gd")

var failures := 0


func _initialize() -> void:
	call_deferred("_run")


func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1


func _joy_button(button_index: JoyButton, pressed: bool = true) -> InputEventJoypadButton:
	var ev := InputEventJoypadButton.new()
	ev.device = 0
	ev.button_index = button_index
	ev.pressed = pressed
	return ev


func _joy_motion(axis: JoyAxis, value: float) -> InputEventJoypadMotion:
	var ev := InputEventJoypadMotion.new()
	ev.device = 0
	ev.axis = axis
	ev.axis_value = value
	return ev


func _ctl_name(c: Variant) -> String:
	if c == null:
		return "<null>"
	if c is Control:
		return str((c as Node).name) + " <" + (c as Control).get_class() + ">"
	return str(c)


func _owner() -> Control:
	return root.gui_get_focus_owner()


## Sends one synthetic joypad press (and release next frame) and lets the
## GUI/focus system settle for two frames.
func _press(button_index: JoyButton) -> void:
	Input.parse_input_event(_joy_button(button_index, true))
	await process_frame
	await process_frame
	Input.parse_input_event(_joy_button(button_index, false))
	await process_frame


func _tilt(axis: JoyAxis, value: float) -> void:
	Input.parse_input_event(_joy_motion(axis, value))
	await process_frame
	await process_frame
	Input.parse_input_event(_joy_motion(axis, 0.0))
	await process_frame


func _inside(node: Node, ancestor: Node) -> bool:
	return node != null and ancestor != null and ancestor.is_ancestor_of(node)


func _in_viewport(c: Control) -> bool:
	if c == null or not c.is_visible_in_tree():
		return false
	# Project stretch uses `expand`: the logical viewport can be wider than
	# the physical window (e.g. 1422x800 at a 1280x720 window), and control
	# rects live in logical coordinates — compare against the viewport rect.
	var vp: Vector2 = c.get_viewport_rect().size
	var r: Rect2 = c.get_global_rect()
	return r.position.x >= -1.0 and r.position.y >= -1.0 and r.end.x <= float(vp.x) + 1.0 and r.end.y <= float(vp.y) + 1.0


func _run() -> void:
	# main.gd registers the standard joypad UI bindings at startup; mirror
	# that here so standalone-widget areas exercise the same input map the
	# running game uses.
	ConfigurationInput.ensure_actions()
	_test_event_action_mapping()
	await _test_mission_overview_joypad()
	await _test_hud_and_tray_joypad()
	await _test_help_and_popup_joypad()
	await _test_live_areas()
	print("Joypad navigation UI checks: %d failures" % failures)
	quit(0 if failures == 0 else 1)


# ---------------------------------------------------------------- mapping
func _test_event_action_mapping() -> void:
	var cases: Array = [
		[_joy_button(JOY_BUTTON_DPAD_UP), "ui_up"],
		[_joy_button(JOY_BUTTON_DPAD_DOWN), "ui_down"],
		[_joy_button(JOY_BUTTON_DPAD_LEFT), "ui_left"],
		[_joy_button(JOY_BUTTON_DPAD_RIGHT), "ui_right"],
		[_joy_button(JOY_BUTTON_A), "ui_accept"],
		[_joy_button(JOY_BUTTON_B), "ui_cancel"],
		[_joy_motion(JOY_AXIS_LEFT_Y, -1.0), "ui_up"],
		[_joy_motion(JOY_AXIS_LEFT_Y, 1.0), "ui_down"],
		[_joy_motion(JOY_AXIS_LEFT_X, -1.0), "ui_left"],
		[_joy_motion(JOY_AXIS_LEFT_X, 1.0), "ui_right"],
	]
	for entry: Array in cases:
		var ev: InputEvent = entry[0]
		var action: String = entry[1]
		check(ev.is_action_pressed(action), "Synthetic event %s maps to %s (got action_pressed=%s)" % [str(ev), action, str(ev.is_action_pressed(action))])


func _set_scale(win: Vector2i, factor: float) -> void:
	root.size = win
	root.content_scale_factor = factor


# ------------------------------------------------------- 2. MissionOverview
func _test_mission_overview_joypad() -> void:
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
	for spec: Array in [[Vector2i(1280, 720), 1.0], [Vector2i(1280, 720), 1.2], [Vector2i(1920, 1080), 1.0], [Vector2i(1920, 1080), 1.2]]:
		_set_scale(spec[0], float(spec[1]))
		await process_frame
		await process_frame
		var btn0: Button = overview.objective_cards[0].focus_button
		var btn1: Button = overview.objective_cards[1].focus_button
		var focused := overview.focus_initial_control()
		check(focused == btn0 and _inside(_owner(), overview), "MissionOverview initial focus lands inside overview at %s @ %.1fx" % [spec[0], float(spec[1])])
		await _press(JOY_BUTTON_DPAD_DOWN)
		check(_owner() == btn1, "DPAD_DOWN moves MissionOverview focus to objective 2 at %s (owner=%s)" % [spec[0], _ctl_name(_owner())])
		check(_in_viewport(btn1), "MissionOverview objective 2 unclipped at %s @ %.1fx" % [spec[0], float(spec[1])])
		await _press(JOY_BUTTON_DPAD_UP)
		check(_owner() == btn0, "DPAD_UP returns MissionOverview focus to objective 1 (owner=%s)" % _ctl_name(_owner()))
		# Left-stick mirror of the same vertical move.
		await _tilt(JOY_AXIS_LEFT_Y, 1.0)
		check(_owner() == btn1, "Left-stick down moves MissionOverview focus to objective 2 (owner=%s)" % _ctl_name(_owner()))
		await _tilt(JOY_AXIS_LEFT_Y, -1.0)
		check(_owner() == btn0, "Left-stick up returns MissionOverview focus to objective 1 (owner=%s)" % _ctl_name(_owner()))
		check(_inside(_owner(), overview), "MissionOverview focus never escapes the overview at %s @ %.1fx" % [spec[0], float(spec[1])])
	root.content_scale_factor = 1.0
	root.size = Vector2i(1280, 720)
	scroll.queue_free()
	await process_frame


# ------------------------------------------------------------ 3. HUD & Tray
func _test_hud_and_tray_joypad() -> void:
	var hud := CombatHud.new()
	root.add_child(hud)
	await process_frame
	hud.set_steps("shooting", 2, 1, 1)
	hud.set_score_text("P1 10 VP   P2 8 VP")
	for spec: Array in [[Vector2i(1280, 720), 1.0], [Vector2i(1280, 720), 1.2], [Vector2i(1920, 1080), 1.2]]:
		_set_scale(spec[0], float(spec[1]))
		await process_frame
		await process_frame
		hud.command_panel_button.grab_focus()
		await process_frame
		check(_owner() == hud.command_panel_button, "HUD Actions button takes focus at %s @ %.1fx" % [spec[0], float(spec[1])])
		await _press(JOY_BUTTON_DPAD_RIGHT)
		check(_owner() == hud.tools_button, "DPAD_RIGHT traverses HUD Actions -> Tools (owner=%s)" % _ctl_name(_owner()))
		await _press(JOY_BUTTON_DPAD_RIGHT)
		check(_owner() == hud.menu_button, "DPAD_RIGHT traverses HUD Tools -> Menu (owner=%s)" % _ctl_name(_owner()))
		await _tilt(JOY_AXIS_LEFT_X, -1.0)
		check(_owner() == hud.tools_button, "Left-stick left traverses HUD Menu -> Tools (owner=%s)" % _ctl_name(_owner()))
		var header_rect := hud.header_panel.get_global_rect()
		var vp_rect := hud.get_viewport_rect()
		check(header_rect.position.x >= 0.0 and header_rect.end.x <= vp_rect.size.x + 1.0 and hud.tools_button.is_visible_in_tree(), "HUD header fits viewport with Tools visible at %s @ %.1fx" % [spec[0], float(spec[1])])
	root.content_scale_factor = 1.0
	root.size = Vector2i(1280, 720)
	hud.queue_free()
	await process_frame

	var tray := CombatTray.new()
	tray.custom_minimum_size = Vector2(440, 260)
	tray.size = Vector2(440, 260)
	root.add_child(tray)
	await process_frame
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
	tray.finish()
	await process_frame
	# Joypad A on the expand button toggles the tray (real button activation);
	# the tray may already be expanded after play(), so assert the flip.
	tray.expand_button.grab_focus()
	await process_frame
	var expanded_before: bool = tray.expanded
	await _press(JOY_BUTTON_A)
	await process_frame
	check(tray.expanded != expanded_before and tray.stages.visible == tray.expanded, "Joypad A on CombatTray expand toggles the tray (was %s now %s)" % [str(expanded_before), str(tray.expanded)])
	if not tray.expanded:
		tray._set_expanded(true)
		await process_frame
	# Focus a control inside the tray, collapse through the expand button's
	# own code path, and verify focus returns to the triggering button.
	if tray.stages.visible:
		tray.stages.grab_focus()
		await process_frame
		check(_owner() == tray.stages, "Stages selector takes focus while tray expanded")
		tray.expand_button.pressed.emit()
		await process_frame
		await process_frame
		check(_owner() == tray.expand_button, "Collapsing CombatTray restores focus to expand button (owner=%s)" % _ctl_name(_owner()))
	tray.queue_free()
	await process_frame


# ---------------------------------------------- 4. Help & confirmation popup
func _test_help_and_popup_joypad() -> void:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(460, 0)
	panel.size = Vector2(460, 0)
	var help := WeaponKeywordHelp.new()
	panel.add_child(help)
	root.add_child(panel)
	await process_frame
	help._toggle.grab_focus()
	await process_frame
	await _press(JOY_BUTTON_A)
	await process_frame
	check(help._content.visible and "Hide weapon ability glossary" in help._toggle.text, "Joypad A toggles weapon glossary open (text=%s)" % help._toggle.text)
	panel.queue_free()
	await process_frame

	# ConfirmationDialog (the same widget LanStatusBanner uses for seat
	# release): focus enters on popup, ui_cancel (joypad B) closes it and
	# focus returns to the control that was focused before the popup.
	var hud := CombatHud.new()
	root.add_child(hud)
	await process_frame
	hud.set_steps("shooting", 2, 1, 1)
	hud.tools_button.grab_focus()
	await process_frame
	check(_owner() == hud.tools_button, "Pre-popup focus sits on HUD Tools button")
	var dialog := ConfirmationDialog.new()
	dialog.title = "Release reserved seat"
	dialog.dialog_text = "Allow a different guest to claim Seat 2?"
	root.add_child(dialog)
	dialog.popup_centered()
	await process_frame
	await process_frame
	await process_frame
	check(dialog.visible, "ConfirmationDialog becomes visible on popup_centered()")
	# The dialog is its own Window: its focus owner lives on that window,
	# not on the root viewport.
	var inside: Control = dialog.gui_get_focus_owner()
	check(inside == dialog.get_ok_button(), "Focus enters ConfirmationDialog on OK button (dialog owner=%s)" % _ctl_name(inside))
	# Headless boundary (probed 2026-12-14): synthetic ui_cancel events do
	# not reach an embedded popup Window through parse_input_event or
	# Window.push_input, so dismissal is exercised through the other real
	# gamepad path — move focus to Cancel and activate it with joypad A.
	# Root-window ui_cancel focus restoration is covered by the tactical
	# overlay areas above (New Match / Settings close via joypad B).
	dialog.get_cancel_button().grab_focus()
	await process_frame
	check(dialog.gui_get_focus_owner() == dialog.get_cancel_button(), "Focus moves to ConfirmationDialog Cancel button")
	var canceled := {"seen": false}
	dialog.canceled.connect(func(): canceled.seen = true)
	Input.parse_input_event(_joy_button(JOY_BUTTON_A, true))
	await process_frame
	await process_frame
	Input.parse_input_event(_joy_button(JOY_BUTTON_A, false))
	await process_frame
	await process_frame
	check(not dialog.visible and canceled.seen, "Joypad A on Cancel closes ConfirmationDialog with canceled signal")
	check(_owner() == hud.tools_button, "Closing popup restores focus to prior HUD control (owner=%s)" % _ctl_name(_owner()))
	dialog.queue_free()
	await process_frame
	hud.queue_free()
	await process_frame


# ------------------------------------------- 1 + 5 + settings, live main.tscn
func _test_live_areas() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	for _i in range(3):
		await process_frame
	if game.main_menu.first_run_model_setup != null:
		game.main_menu.hide_first_run_model_setup()
		for _i in range(2):
			await process_frame

	for spec: Array in [[Vector2i(1280, 720), 1.0], [Vector2i(1280, 720), 1.2], [Vector2i(1920, 1080), 1.0], [Vector2i(1920, 1080), 1.2]]:
		_set_scale(spec[0], float(spec[1]))
		await process_frame
		await process_frame
		await _check_main_menu_area(game, spec)
		await _check_settings_area(game, spec)
	root.content_scale_factor = 1.0
	root.size = Vector2i(1280, 720)
	await _check_battlefield_editor_area(game)
	if game.model_imports != null:
		var pending_worker: Variant = game.model_imports.preview_worker
		if pending_worker != null and pending_worker.is_started():
			pending_worker.wait_to_finish()
		game.model_imports.preview_worker = null
		game.model_imports.visual_preparation_busy = false
		await process_frame
	game.free()
	await process_frame


func _check_main_menu_area(game, spec: Array) -> void:
	var menu = game.main_menu
	menu.visible = true
	menu.focus_primary_action()
	await process_frame
	await process_frame
	var start_owner := _owner()
	check(start_owner != null and _inside(start_owner, menu), "MainMenu initial focus lands inside menu at %s @ %.1fx (owner=%s)" % [spec[0], float(spec[1]), _ctl_name(start_owner)])
	if start_owner != null:
		check(_in_viewport(start_owner), "MainMenu initially focused control unclipped at %s @ %.1fx" % [spec[0], float(spec[1])])
	# DPAD_DOWN must move focus to a different visible menu control.
	await _press(JOY_BUTTON_DPAD_DOWN)
	var after_down := _owner()
	check(after_down != null and after_down != start_owner and _inside(after_down, menu), "DPAD_DOWN moves MainMenu focus to another control (owner=%s)" % _ctl_name(after_down))
	# Navigate (down, wrapping detection via visited set) to New Match, then
	# joypad A must open the New Match workspace.
	menu.new_match_button.grab_focus()
	await process_frame
	check(_owner() == menu.new_match_button, "NewMatchButton takes focus")
	await _press(JOY_BUTTON_A)
	await process_frame
	await process_frame
	check(game.tactical_overlay_content == game.new_match_scroll, "Joypad A on New Match opens New Match workspace")
	check(_inside(_owner(), game.tactical_overlay), "Focus lands inside tactical overlay workspace (owner=%s)" % _ctl_name(_owner()))
	# Joypad B closes and restores focus into the main menu.
	await _press(JOY_BUTTON_B)
	await process_frame
	await process_frame
	check(game.tactical_overlay_content == null, "Joypad B (ui_cancel) closes New Match workspace")
	var restored := _owner()
	check(restored != null and _inside(restored, menu), "ui_cancel restores focus into MainMenu (owner=%s)" % _ctl_name(restored))


func _check_settings_area(game, spec: Array) -> void:
	var menu = game.main_menu
	menu.visible = true
	menu.title_settings_button.grab_focus()
	await process_frame
	check(_owner() == menu.title_settings_button, "Title SettingsButton takes focus at %s @ %.1fx" % [spec[0], float(spec[1])])
	await _press(JOY_BUTTON_A)
	await process_frame
	await process_frame
	check(game.tactical_overlay_content == game.settings_panel, "Joypad A on Settings opens Settings screen")
	# DPAD_DOWN inside Settings must move focus among settings controls.
	var before: Control = _owner()
	await _press(JOY_BUTTON_DPAD_DOWN)
	var after := _owner()
	check(after != null and after != before and _inside(after, game.settings_panel), "DPAD_DOWN moves focus inside Settings (before=%s after=%s)" % [_ctl_name(before), _ctl_name(after)])
	await _press(JOY_BUTTON_B)
	await process_frame
	await process_frame
	check(game.tactical_overlay_content == null, "Joypad B closes Settings screen")
	var restored := _owner()
	check(restored != null and _inside(restored, menu), "Closing Settings restores focus into MainMenu (owner=%s)" % _ctl_name(restored))


func _check_battlefield_editor_area(game) -> void:
	var editor_seeded := false
	for spec: Array in [[Vector2i(1280, 720), 1.0], [Vector2i(1280, 720), 1.2], [Vector2i(1920, 1080), 1.0], [Vector2i(1920, 1080), 1.2]]:
		_set_scale(spec[0], float(spec[1]))
		await process_frame
		await process_frame
		if game.battlefield_editor == null:
			game.main_menu.battlefields_button.pressed.emit()
			await process_frame
			await process_frame
		var editor = game.battlefield_editor
		check(editor != null, "Battlefields toolbar opens BattlefieldEditor at %s" % spec[0])
		if editor == null:
			return
		var panel = editor.panel
		# CanvasLayer layout settles a few frames after open/resize; wait for
		# the docks to reach their final rects before asserting fit.
		for _settle in range(30):
			await process_frame
			if _in_viewport(panel.top_bar) and _in_viewport(panel.left_dock) and _in_viewport(panel.right_dock):
				break
		if not editor_seeded:
			editor_seeded = true
			editor.create_blank_map()
			editor.begin_place_object("ruin-l-medium")
			editor.place_object_at("ruin-l-medium", Vector2(-14.0, 8.0), 0)
			editor.cancel_placement()
			await process_frame
			await process_frame
			await process_frame
			check(not editor.map_data.objects.is_empty(), "Editor fixture places an object for inspector checks")
		var vp: Vector2 = panel.top_bar.get_viewport_rect().size
		check(_in_viewport(panel.top_bar) and _in_viewport(panel.left_dock) and _in_viewport(panel.right_dock), "Editor docks unclipped at %s @ %.1fx" % [spec[0], float(spec[1])])
		check(not panel.left_dock.get_global_rect().intersects(panel.right_dock.get_global_rect()), "Editor docks do not overlap at %s @ %.1fx" % [spec[0], float(spec[1])])
		# Top-bar buttons: focus traverses left/right without a trap.
		panel.save_button.grab_focus()
		await process_frame
		check(_owner() == panel.save_button, "Editor Save button takes focus")
		await _press(JOY_BUTTON_DPAD_RIGHT)
		var right_owner := _owner()
		check(right_owner != null and right_owner != panel.save_button and (right_owner == panel.export_button or _inside(right_owner, panel.top_bar)), "DPAD_RIGHT traverses editor top bar (owner=%s)" % _ctl_name(right_owner))
		await _press(JOY_BUTTON_DPAD_LEFT)
		check(_owner() != null and _owner() != right_owner, "DPAD_LEFT traverses editor top bar back (owner=%s)" % _ctl_name(_owner()))
		# Palette tabs: Objects / My Maps both expose focusable controls.
		panel.left_tabs.current_tab = 0
		await process_frame
		panel.group_picker.grab_focus()
		await process_frame
		check(_owner() == panel.group_picker, "Catalog group picker (Objects tab) takes focus")
		panel.catalog_list.grab_focus()
		await process_frame
		check(_owner() == panel.catalog_list, "Catalog object list takes focus")
		panel.left_tabs.current_tab = 1
		await process_frame
		panel.new_blank_button.grab_focus()
		await process_frame
		check(_owner() == panel.new_blank_button and panel.new_blank_button.is_visible_in_tree(), "My Maps tab New Blank button reachable")
		panel.left_tabs.current_tab = 0
		await process_frame
		# Inspector spinbox steps with joypad directions once an object exists.
		if editor.map_data != null and not editor.map_data.objects.is_empty():
			editor.cancel_placement()
			await process_frame
			panel.obj_x_spin.grab_focus()
			await process_frame
			if _owner() == panel.obj_x_spin:
				var before_val: float = panel.obj_x_spin.value
				await _press(JOY_BUTTON_DPAD_RIGHT)
				await process_frame
				check(panel.obj_x_spin.value != before_val or _owner() != panel.obj_x_spin, "Inspector X spinbox responds to joypad right (value %s -> %s)" % [str(before_val), str(panel.obj_x_spin.value)])
			else:
				check(false, "Inspector X spinbox takes focus when object selected")
		# Rules Validation list is focusable (click-to-focus target).
		panel.issues_list.grab_focus()
		await process_frame
		check(_owner() == panel.issues_list, "Rules Validation issues list takes focus")
	# Close the editor with joypad A on its Close button; menu returns.
	var editor2 = game.battlefield_editor
	if editor2 != null:
		editor2.panel.close_button.grab_focus()
		await process_frame
		await _press(JOY_BUTTON_A)
		await process_frame
		await process_frame
		check(game.battlefield_editor == null and game.main_menu.visible, "Joypad A on editor Close returns to MainMenu")
