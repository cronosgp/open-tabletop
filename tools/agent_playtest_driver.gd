extends SceneTree
## Agent playtest driver: plays a full tactical-training match through the
## real rendered UI using only synthetic mouse/keyboard input events
## (Input.parse_input_event). It never calls game commands, never mutates
## match state, and never emits button signals programmatically. It reads
## visible control text/rectangles and board geometry only to decide where
## a player would click; every action is journaled as JSONL with §intent.
##
##   godot --path . --script res://tools/agent_playtest_driver.gd -- \
##       --out <abs-dir> --seed 20261211 --seconds 1500 --probe 0|1 [--melee-fixture 1]
##
## --melee-fixture 1 is the one documented exception to "never mutates
## state": before any play clicks it seeds an engagement-range duel
## (positions/phase only) and journals FIXTURE_SEED, so the real mouse
## path through Charge -> contact -> Fight can be exercised at all.
## Every subsequent action is still a synthetic click.

const Combat = preload("res://scripts/edition_11/combat_scenario.gd")
const DecisionCamera = preload("res://scripts/ui/decision_camera.gd")

var game: Node = null
var out_dir := ""
var journal: FileAccess = null
var seq := 0
var start_msec := 0
var deadline_sec := 1500
var probe := false
var ui_probe := false
var melee_fixture := false
var fixture_seeded := false
var fixture_newmatch_clicked := false
var rng_seed := 20261211

var last_phase_key := ""
var last_sig := ""
var last_sig_since := 0
var stuck_tries := 0
var click_count := 0
var board_click_count := 0
var handoff_count := 0
var shots_taken := 0
var moved_squads: Dictionary = {}  # "turn:squad" -> true
var failed_moves: Dictionary = {}  # "turn:squad" -> failed confirm attempts
var shot_squads: Dictionary = {}
var charged_squads: Dictionary = {}
var fought_squads: Dictionary = {}
var invalid_probe_done := false
var help_probe_done := false
var solo_seen := false
var last_attack_rev := -1
var ai_wait_logged_key := ""
var end_button_seen := {}
var blocked_texts: Dictionary = {}
var pending_click_text := ""
var pending_click_intent := ""
var pending_click_rev := -1
var prev_handoff_visible := false
var skip_logged: Dictionary = {}
var board_framed_key := ""
var ineffective_clicks: Dictionary = {}
var contact_attempts: Dictionary = {}
var camera_out_of_bounds_count := 0
var use_yield := false
var yield_toggled := false

func _initialize() -> void:
	call_deferred("run")

func _args() -> Dictionary:
	var out: Dictionary = {}
	var argv := OS.get_cmdline_user_args()
	var i := 0
	while i < argv.size():
		var a := str(argv[i])
		if a.begins_with("--") and i + 1 < argv.size():
			out[a.trim_prefix("--")] = str(argv[i + 1])
			i += 2
		else:
			i += 1
	return out

func _log(event: String, data: Dictionary = {}) -> void:
	var row: Dictionary = {"seq": seq, "t_ms": Time.get_ticks_msec() - start_msec, "event": event}
	for k: String in data:
		row[k] = data[k]
	if journal != null:
		journal.store_line(JSON.stringify(row))
		journal.flush()
	print("[agent] %s %s" % [event, JSON.stringify(data)])

func _ensure_out() -> bool:
	if out_dir.is_empty():
		push_error("agent driver: --out is required")
		return false
	if DirAccess.make_dir_recursive_absolute(out_dir) != OK:
		push_error("agent driver: cannot create out dir " + out_dir)
		return false
	journal = FileAccess.open(out_dir.path_join("journal.jsonl"), FileAccess.WRITE)
	return journal != null

# ---------------------------------------------------------------- UI scan

func _clipped_button_rect(ctrl: Control) -> Rect2:
	var rect := ctrl.get_global_rect()
	var p := ctrl.get_parent()
	while p != null and p != game:
		if p is Control:
			var cp := p as Control
			if cp.clip_contents:
				rect = rect.intersection(cp.get_global_rect())
				if rect.size.x <= 4.0 or rect.size.y <= 4.0:
					return Rect2()
		p = p.get_parent()
	var footer: Variant = game.get("decision_footer") if game != null else null
	if footer is Control and (footer as Control).is_visible_in_tree():
		var fc := footer as Control
		if ctrl != fc and not fc.is_ancestor_of(ctrl):
			var frect := fc.get_global_rect()
			if frect.intersects(rect):
				if rect.position.y >= frect.position.y - 4.0:
					return Rect2()
				rect.size.y = maxf(0.0, frect.position.y - rect.position.y)
				if rect.size.y <= 4.0:
					return Rect2()
	return rect

func _collect(node: Node, buttons: Array, labels: Array) -> void:
	if node is SpinBox:
		var sb := node as SpinBox
		if sb.is_visible_in_tree() and sb.size.x > 4.0 and sb.size.y > 4.0:
			var srect := _clipped_button_rect(sb)
			var scenter := [srect.position.x + srect.size.x * 0.5, srect.position.y + srect.size.y * 0.5] if srect.size.x > 4.0 and srect.size.y > 4.0 else []
			buttons.append({
				"text": "[spinbox:amount]", "disabled": not sb.editable,
				"center": [sb.global_position.x + sb.size.x * 0.5, sb.global_position.y + sb.size.y * 0.5],
				"clipped_center": scenter,
				"rect": [sb.global_position.x, sb.global_position.y, sb.size.x, sb.size.y],
				"kind": "spinbox", "value": sb.value, "min": sb.min_value, "max": sb.max_value,
			})
	if node is BaseButton:
		var b := node as BaseButton
		if b.is_visible_in_tree() and b.size.x > 4.0 and b.size.y > 4.0:
			var txt: String = str(b.get("text")).strip_edges()
			if txt.is_empty() and b is OptionButton:
				var ob := b as OptionButton
				if ob.selected >= 0 and ob.selected < ob.item_count:
					txt = "[option: %s]" % ob.get_item_text(ob.selected)
			if not txt.is_empty():
				var crect := _clipped_button_rect(b)
				var ccenter := [crect.position.x + crect.size.x * 0.5, crect.position.y + crect.size.y * 0.5] if crect.size.x > 4.0 and crect.size.y > 4.0 else []
				buttons.append({
					"text": txt, "disabled": b.disabled,
					"center": [b.global_position.x + b.size.x * 0.5, b.global_position.y + b.size.y * 0.5],
					"clipped_center": ccenter,
					"rect": [b.global_position.x, b.global_position.y, b.size.x, b.size.y],
					"pressed": b.button_pressed if b is CheckBox else false,
					"kind": "checkbox" if b is CheckBox else ("option" if b is OptionButton else "button"),
				})
	if node is Label:
		var l := node as Label
		if l.is_visible_in_tree() and not l.text.strip_edges().is_empty():
			labels.append(l.text.strip_edges())
	elif node is RichTextLabel:
		var r := node as RichTextLabel
		if r.is_visible_in_tree() and not r.get_parsed_text().strip_edges().is_empty():
			labels.append(r.get_parsed_text().strip_edges())
	for child: Node in node.get_children():
		_collect(child, buttons, labels)

func _scan() -> Dictionary:
	var buttons: Array = []
	var labels: Array = []
	if game != null:
		_collect(game, buttons, labels)
	# Dedupe/cap labels for the journal.
	var seen: Dictionary = {}
	var slim: Array = []
	for t: Variant in labels:
		var s := str(t)
		if s.length() > 280:
			s = s.substr(0, 280)
		if not seen.has(s):
			seen[s] = true
			slim.append(s)
		if slim.size() >= 40:
			break
	var status_text := ""
	var st: Variant = game.get("status") if game != null else null
	if st is Label:
		status_text = (st as Label).text
	return {"buttons": buttons, "labels": slim, "status": status_text}

func _find_button(scan: Dictionary, needles: Array, enabled_only: bool = true, allow_offscreen: bool = false) -> Dictionary:
	for b: Dictionary in scan["buttons"]:
		if enabled_only and bool(b.get("disabled", true)):
			continue
		var txt_raw := str(b.get("text", ""))
		if blocked_texts.has(txt_raw):
			continue
		if not allow_offscreen:
			var c: Array = b.get("clipped_center", [])
			if c.size() != 2 or float(c[0]) < 2.0 or float(c[1]) < 2.0 or float(c[0]) > float(root.size.x) - 2.0 or float(c[1]) > float(root.size.y) - 2.0:
				continue
		var txt := txt_raw.to_lower()
		for n: String in needles:
			if txt.contains(n.to_lower()):
				return b
	return {}

func _find_button_scrolled(scan: Dictionary, needles: Array) -> Dictionary:
	# Panel primary actions often sit below the fold: wheel the panel like a
	# player would, then rescan, before giving up on the button.
	var found := _find_button(scan, needles)
	if not found.is_empty():
		return found
	var below := _find_button(scan, needles, true, true)
	if below.is_empty():
		return {}
	await _wheel_over(Vector2(1080, 420), 4)
	await _wait(0.25)
	return _find_button(_scan(), needles)

func _button_texts(scan: Dictionary, cap: int = 60) -> Array:
	var out: Array = []
	for b: Dictionary in scan["buttons"]:
		out.append(("%s%s" % ["[disabled] " if bool(b.get("disabled")) else "", str(b.get("text", ""))]).substr(0, 90))
		if out.size() >= cap:
			break
	return out

# ---------------------------------------------------------------- input

func _mouse_at(pos: Vector2) -> void:
	var motion := InputEventMouseMotion.new()
	motion.position = pos
	motion.global_position = pos
	Input.parse_input_event(motion)

func _click_at(pos: Vector2, button_index: MouseButton) -> void:
	_mouse_at(pos)
	await create_timer(0.03).timeout
	var press := InputEventMouseButton.new()
	press.button_index = button_index
	press.position = pos
	press.global_position = pos
	press.pressed = true
	Input.parse_input_event(press)
	await create_timer(0.05).timeout
	var rel := InputEventMouseButton.new()
	rel.button_index = button_index
	rel.position = pos
	rel.global_position = pos
	rel.pressed = false
	Input.parse_input_event(rel)

## Press-drag-release with motion while held: the game's marquee path
## needs >6px of motion under a held left button before release picking.
func _drag_rect(from_pos: Vector2, to_pos: Vector2) -> void:
	_mouse_at(from_pos)
	await create_timer(0.03).timeout
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.position = from_pos
	press.global_position = from_pos
	press.pressed = true
	Input.parse_input_event(press)
	await create_timer(0.05).timeout
	for i: int in range(1, 7):
		_mouse_at(from_pos.lerp(to_pos, float(i) / 6.0))
		await create_timer(0.03).timeout
	var rel := InputEventMouseButton.new()
	rel.button_index = MOUSE_BUTTON_LEFT
	rel.position = to_pos
	rel.global_position = to_pos
	rel.pressed = false
	Input.parse_input_event(rel)
	await process_frame
	await process_frame


func _selected_models() -> Array:
	if game == null or not game.has_method("_normalized_selected_models"):
		return []
	var v: Variant = game.call("_normalized_selected_models")
	return v if v is Array else []


func _click_button(entry: Dictionary, intent: String) -> bool:
	if entry.is_empty():
		return false
	var c: Array = entry.get("clipped_center", [])
	if c.size() != 2:
		c = entry.get("center", [])
	if c.size() != 2:
		return false
	click_count += 1
	pending_click_text = str(entry.get("text", ""))
	pending_click_intent = intent
	pending_click_rev = int(game.state.get("revision", -1)) if bool(game.get("combat_enabled")) else -1
	_log("CLICK", {"intent": intent, "text": str(entry.get("text", "")), "at": [round(float(c[0])), round(float(c[1]))]})
	await _click_at(Vector2(float(c[0]), float(c[1])), MOUSE_BUTTON_LEFT)
	await process_frame
	await process_frame
	return true

func _wheel_over(pos: Vector2, ticks: int) -> void:
	_mouse_at(pos)
	await create_timer(0.03).timeout
	var direction: MouseButton = MOUSE_BUTTON_WHEEL_DOWN if ticks >= 0 else MOUSE_BUTTON_WHEEL_UP
	for i: int in range(absi(ticks)):
		var ev := InputEventMouseButton.new()
		ev.button_index = direction
		ev.position = pos
		ev.global_position = pos
		ev.pressed = true
		Input.parse_input_event(ev)
		await create_timer(0.05).timeout
		var rel := InputEventMouseButton.new()
		rel.button_index = direction
		rel.position = pos
		rel.global_position = pos
		rel.pressed = false
		Input.parse_input_event(rel)
		await create_timer(0.06).timeout

func _press_key(keycode: Key) -> void:
	var press := InputEventKey.new()
	press.keycode = keycode
	press.physical_keycode = keycode
	press.pressed = true
	Input.parse_input_event(press)
	await create_timer(0.04).timeout
	var rel := InputEventKey.new()
	rel.keycode = keycode
	rel.physical_keycode = keycode
	rel.pressed = false
	Input.parse_input_event(rel)
	await process_frame

func _shot(tag: String) -> String:
	for _f: int in range(2):
		await process_frame
	await RenderingServer.frame_post_draw
	var img: Image = root.get_texture().get_image()
	if img == null or img.is_empty():
		return ""
	shots_taken += 1
	var name := "%s_%03d_%s.png" % [tag, shots_taken, tag]
	var path := out_dir.path_join(name)
	if img.save_png(path) != OK:
		return ""
	return name

func _wait(sec: float) -> void:
	await create_timer(sec).timeout

# ---------------------------------------------------------------- board

func _board_area() -> Rect2:
	if game != null and game.has_method("_camera_board_area"):
		var a: Variant = game.call("_camera_board_area")
		if a is Rect2:
			return a
	return Rect2(Vector2.ZERO, Vector2(root.size))

func _screen_of_world(board_pos: Vector2) -> Vector2:
	var cam: Camera3D = game.get("camera")
	if cam == null:
		return Vector2(-9999, -9999)
	var world := Vector3(board_pos.x, 0.4, board_pos.y)
	if cam.is_position_behind(world):
		return Vector2(-9999, -9999)
	return cam.unproject_position(world)

func _screen_of_model(model_id: int) -> Vector2:
	var pieces: Dictionary = game.get("pieces")
	if not pieces.has(model_id):
		return Vector2(-9999, -9999)
	var cam: Camera3D = game.get("camera")
	if cam == null:
		return Vector2(-9999, -9999)
	var piece: Node3D = pieces[model_id]
	var world: Vector3 = piece.global_position + Vector3(0, 0.6, 0)
	if cam.is_position_behind(world):
		return Vector2(-9999, -9999)
	return cam.unproject_position(world)

func _model_pos(model_id: int) -> Vector2:
	var units: Dictionary = game.state.get("units", {})
	if not units.has(model_id):
		return Vector2(9999, 9999)
	var p: Variant = units[model_id].get("position", Vector2(9999, 9999))
	return p if p is Vector2 else Vector2(9999, 9999)

func _living_models(owner: int) -> Array:
	var out: Array = []
	var units: Dictionary = game.state.get("units", {})
	for mid: int in units:
		var u: Dictionary = units[mid]
		if int(u.get("owner", 0)) == owner and int(u.get("wounds", 0)) > 0 and bool(u.get("on_battlefield", true)):
			out.append(mid)
	out.sort()
	return out

func _nearest_enemy_model(model_id: int) -> int:
	var units: Dictionary = game.state.get("units", {})
	if not units.has(model_id):
		return -1
	var owner := int(units[model_id].get("owner", 0))
	var from := _model_pos(model_id)
	var best := -1
	var best_d := 1e9
	for en: int in _living_models(3 - owner):
		var d := from.distance_to(_model_pos(en))
		if d < best_d:
			best_d = d
			best = en
	return best

func _nearest_visible_enemy(model_id: int) -> int:
	var units: Dictionary = game.state.get("units", {})
	if not units.has(model_id):
		return -1
	var owner := int(units[model_id].get("owner", 0))
	var from := _model_pos(model_id)
	var area := _board_area()
	var best := -1
	var best_d := 1e9
	for en: int in _living_models(3 - owner):
		var p := _screen_of_model(en)
		if p.x < -9000 or not area.has_point(p):
			continue
		var d := from.distance_to(_model_pos(en))
		if d < best_d:
			best_d = d
			best = en
	return best

func _squad_of(model_id: int) -> int:
	var units: Dictionary = game.state.get("units", {})
	if units.has(model_id):
		return int(units[model_id].get("squad", -1))
	return -1

func _unit_moved(squad_id: int, turn: int) -> bool:
	var squads: Dictionary = game.state.get("squads", {})
	if squads.has(squad_id):
		var sq: Dictionary = squads[squad_id]
		if bool(sq.get("moved", false)) or int(sq.get("moved_turn", -99)) == turn:
			return true
	return moved_squads.has("%d:%d" % [turn, squad_id])

# ---------------------------------------------------------------- policy

func _phase_key() -> String:
	var st: Dictionary = game.state
	return "%d|%s|%d|%d" % [int(st.get("round", 0)), str(st.get("phase", "")), int(st.get("turn", 0)), int(Combat.actor(st))]

func _primary_for(scan: Dictionary) -> Dictionary:
	# Phase-advance / finish style buttons, most specific first.
	var needles := ["Continue to ", "End turn", "Finish turn", "Complete turn", "Finish movement phase",
		"Continue to Shooting", "Continue to Charge", "Continue to Fight", "Finish phase", "End phase"]
	for n: String in needles:
		var b := _find_button(scan, [n])
		if not b.is_empty():
			return b
	return {}

func _setup_click(scan: Dictionary) -> Dictionary:
	var needles := ["Confirm selected choice", "Confirm Warlord", "Deploy suggested", "Accept preview", "Confirm deployment", "Suggested positions",
		"Finish Player", "Finish army", "Finish setup", "Start battle",
		"Begin battle", "Attach", "Finish", "Continue", "Confirm"]
	for n: String in needles:
		var b := _find_button(scan, [n])
		if not b.is_empty():
			# Avoid generic Confirm that belongs to a destructive dialog.
			var t := str(b.get("text", "")).to_lower()
			if t.contains("delete") or t.contains("overwrite") or t.contains("forfeit"):
				continue
			return b
	return {}

func _decline_click(scan: Dictionary) -> Dictionary:
	var needles := ["Keep result", "Keep results", "Decline", "Continue without", "Pass", "No action", "Skip"]
	for n: String in needles:
		var b := _find_button(scan, [n])
		if not b.is_empty():
			return b
	return {}

func _fallback_click(scan: Dictionary) -> Dictionary:
	# Last resort: first enabled command-area button that is not destructive
	# and not window chrome (panel toggles, tools, menu, board-aid chips).
	var chrome := ["hide panel", "show panel", "tools", "menu", "tape", "threat", "los", "overview", "mission", "log", "chat", "guide", "exit", "settings", "?", "!", "help", "normal", "fast", "reduced motion", "replay dice", "skip animation", "hide dice", "show dice", "hide attack details", "show attack details", "animate dice reveals", "combat sound cues", "use adaptive strategy", "adaptive strategy", "devastator", "why unavailable", "details for this choice", "faction actions", "result details", "copy result", "save result", "export replay", "main menu", "rematch"]
	var best: Dictionary = {}
	for b: Dictionary in scan["buttons"]:
		if bool(b.get("disabled", true)):
			continue
		var txt_raw := str(b.get("text", ""))
		if blocked_texts.has(txt_raw):
			continue
		var t := txt_raw.to_lower()
		if t.contains("forfeit") or t.contains("end match") or t.contains("delete") or t.contains("overwrite") or t.contains("quit") or t.contains("faction actions"):
			continue
		var is_chrome := false
		for cname: String in chrome:
			if t == cname or t.begins_with(cname + " "):
				is_chrome = true
				break
		if is_chrome:
			continue
		if str(b.get("kind")) in ["checkbox", "option"]:
			continue
		var ctr: Array = b.get("clipped_center", [])
		if ctr.size() != 2 or float(ctr[0]) < 2.0 or float(ctr[1]) < 2.0 or float(ctr[0]) > float(root.size.x) - 2.0 or float(ctr[1]) > float(root.size.y) - 2.0:
			continue
		if float(ctr[0]) >= float(root.size.x) * 0.55:
			return b
		if best.is_empty():
			best = b
	return best

func _filmstrip(tag: String, frames_n: int, gap: float) -> void:
	for i: int in range(frames_n):
		await _shot("%s_f%d" % [tag, i])
		await _wait(gap)

func _camera_diag() -> Dictionary:
	# Read-only camera state snapshot for BOARD_SKIP rows (diagnostics).
	var aft: Variant = game.get("auto_frame_toggle") if game != null else null
	return {
		"subject_key": str(game._decision_camera_subject().get("key", "")) if game != null else "",
		"last_key": str(game.get("last_camera_key")) if game != null else "",
		"meta_phase": str(game.get_meta("_camera_phase_seen", "none")) if game != null else "",
		"manual": bool(game.get("camera_manual_override")) if game != null else false,
		"auto": bool(aft.get("button_pressed")) if aft != null else false,
		"zoom": float(game.get("zoom")) if game != null else -1.0,
		"max_zoom": DecisionCamera.max_zoom(game.state) if game != null else -1.0,
		"overlay": game.get("tactical_overlay_content") != null if game != null else false,
		"phase": str(game.state.get("phase", "")) if game != null else "",
		"selected": int(game.get("selected")) if game != null else -99,
	}

func _board_click_model(model_id: int, button_index: MouseButton, intent: String) -> bool:
	var pos := _screen_of_model(model_id)
	var area := _board_area()
	if pos.x < -9000 or not area.has_point(pos):
		# A decision-camera tween may still be in flight toward this model:
		# let it settle and recheck once before counting a skip.
		await _wait(0.35)
		pos = _screen_of_model(model_id)
		area = _board_area()
	if pos.x < -9000 or not area.has_point(pos):
		var skey := "%s|%s|%d" % [_phase_key(), intent, model_id]
		if not skip_logged.has(skey):
			skip_logged[skey] = true
			_log("BOARD_SKIP", {"intent": intent, "reason": "model off board area", "model": model_id, "screen": [pos.x, pos.y], "board_area": [area.position.x, area.position.y, area.size.x, area.size.y], "camera": _camera_diag()})
		await create_timer(0.05).timeout
		return false
	board_click_count += 1
	_log("BOARD_CLICK", {"intent": intent, "model": model_id, "button": str(button_index), "at": [round(pos.x), round(pos.y)]})
	await _click_at(pos, button_index)
	return true

func _board_click_point(board_pos: Vector2, button_index: MouseButton, intent: String) -> bool:
	var pos := _screen_of_world(board_pos)
	var area := _board_area()
	if pos.x < -9000 or not area.has_point(pos):
		await _wait(0.35)
		pos = _screen_of_world(board_pos)
		area = _board_area()
	if pos.x < -9000 or not area.has_point(pos):
		_log("BOARD_SKIP", {"intent": intent, "reason": "point off board area", "board": [board_pos.x, board_pos.y], "screen": [pos.x, pos.y], "camera": _camera_diag()})
		return false
	board_click_count += 1
	_log("BOARD_CLICK", {"intent": intent, "board": [board_pos.x, board_pos.y], "button": str(button_index), "at": [round(pos.x), round(pos.y)]})
	await _click_at(pos, button_index)
	return true

func _any_visible(owner: int) -> bool:
	var area := _board_area()
	for mid: int in _living_models(owner):
		var p := _screen_of_model(mid)
		if p.x > -9000 and area.has_point(p):
			return true
	return false

func _frame_board(owner: int = 0) -> void:
	# Player camera recovery with real keys/wheel only: zoom out one notch
	# at a time until the acting army and an enemy are on screen. (Never
	# Escape here: with no popup open it opens the match menu.)
	_log("CAMERA_AID", {"action": "zoom-until-visible", "owner": owner})
	for i: int in range(20):
		if owner == 0:
			return
		if _any_visible(owner) and _any_visible(3 - owner):
			return
		await _wheel_over(Vector2(450, 400), 1)
		await _wait(0.18)
	await _press_key(KEY_F)
	await _wait(0.35)

func _select_via_picker(needle: String = "[option:") -> bool:
	# Fallback unit selection when board clicks land on an overlapping enemy
	# piece: open the unit OptionButton and arrow-key to the first entry.
	var scan := _scan()
	var opt: Dictionary = {}
	for b: Dictionary in scan["buttons"]:
		if str(b.get("kind", "")) == "option" and str(b.get("text", "")).contains(needle):
			opt = b
			break
	if opt.is_empty():
		return false
	await _click_button(opt, "picker-select-unit")
	await _wait(0.3)
	await _press_key(KEY_DOWN)
	await _wait(0.15)
	await _press_key(KEY_ENTER)
	await _wait(0.3)
	return int(game.get("selected")) >= 0

func _try_allocate() -> bool:
	# Defender allocation window: pick an eligible model (right-panel card
	# button or picker), then the Allocate button (its label changes once a
	# model is selected: "Allocate attack to ..."). Returns false when no
	# allocation UI is present so normal phase play continues untouched.
	# Cards outside the command panel (army/inspect cards also mention
	# wounds) and OptionButton pseudo-entries are ignored.
	var acted_any := false
	var clicked_cards: Dictionary = {}
	for attempt: int in range(6):
		var scan := _scan()
		var alloc := _find_button(scan, ["Allocate", "Confirm allocation group"])
		if not alloc.is_empty():
			await _click_button(alloc, "allocate-damage")
			return true
		var card: Dictionary = {}
		var has_prompt := false
		for b: Dictionary in scan["buttons"]:
			var t := str(b.get("text", "")).to_lower()
			if "choose an eligible" in t:
				has_prompt = true
			if bool(b.get("disabled", true)):
				continue
			if str(b.get("kind", "")) == "option":
				continue
			if not "wounds" in t:
				continue
			var c: Array = b.get("center", [])
			if c.size() != 2 or float(c[0]) < float(root.size.x) * 0.55:
				continue
			if clicked_cards.has(str(b.get("text", ""))):
				continue
			if card.is_empty():
				card = b
		if card.is_empty() and not has_prompt:
			return acted_any
		if not card.is_empty():
			clicked_cards[str(card.get("text", ""))] = true
			await _click_button(card, "allocate-select-model")
			acted_any = true
			await _wait(0.25)
			continue
		if await _select_via_picker("Choose an eligible"):
			acted_any = true
			await _wait(0.25)
			continue
		return acted_any
	return acted_any

func _try_coherency_remove() -> bool:
	# End-of-turn coherency: select a model on the board, then the remove
	# button enables. Returns false when no coherency UI is present.
	var scan := _scan()
	var present := false
	for b: Dictionary in scan["buttons"]:
		if "remove selected model" in str(b.get("text", "")).to_lower():
			present = true
			break
	if not present:
		return false
	var btn := _find_button(scan, ["Remove selected model for coherency", "Remove selected model"])
	if not btn.is_empty():
		await _click_button(btn, "coherency-remove")
		return true
	var actor := int(Combat.actor(game.state))
	for mid: int in _living_models(actor):
		if await _board_click_model(mid, MOUSE_BUTTON_LEFT, "coherency-select"):
			await _wait(0.25)
			btn = _find_button(_scan(), ["Remove selected model for coherency", "Remove selected model"])
			if not btn.is_empty():
				await _click_button(btn, "coherency-remove")
				return true
	return false

func _select_first_living(owner: int, intent: String) -> int:
	for mid: int in _living_models(owner):
		if await _board_click_model(mid, MOUSE_BUTTON_LEFT, intent):
			await _wait(0.15)
			return mid
	return -1

func _destination_toward(model_id: int, dist: float) -> Vector2:
	var foe := _nearest_enemy_model(model_id)
	var from := _model_pos(model_id)
	if foe < 0:
		return from
	var to := _model_pos(foe)
	var dir := to - from
	if dir.length() < 0.01:
		return from
	dir = dir.normalized()
	var dest: Vector2 = from + dir * dist
	var half: Vector2 = game.Rules.half_board(game.state) if game.get("Rules") != null else Vector2(21, 21)
	dest.x = clampf(dest.x, -half.x + 1.0, half.x - 1.0)
	dest.y = clampf(dest.y, -half.y + 1.0, half.y - 1.0)
	return dest

func _contact_destination(model_id: int) -> Vector2:
	# Contact-legal staging point: just outside the enemy base, on the line
	# from this model through the nearest enemy (what a player eyeballs).
	var foe := _nearest_enemy_model(model_id)
	var from := _model_pos(model_id)
	if foe < 0:
		return from
	var st: Dictionary = game.state
	if not st.get("units", {}).has(model_id) or not st.get("units", {}).has(foe):
		return from
	var unit: Dictionary = st.units[model_id]
	var foe_unit: Dictionary = st.units[foe]
	var radii := float(unit.get("radius", 0.5)) + float(foe_unit.get("radius", 0.5))
	var to := _model_pos(foe)
	var dir := to - from
	if dir.length() < 0.01:
		return from
	dir = dir.normalized()
	var dest: Vector2 = to - dir * (radii + 0.05)
	if dest.distance_to(from) < 0.05:
		# Already at contact (consolidation): shuffle diagonally toward the
		# enemy flank instead of overlapping the base centre.
		var perp := Vector2(-dir.y, dir.x)
		dest = from + dir * 0.2 + perp * 0.25
	var half: Vector2 = game.Rules.half_board(st) if game.get("Rules") != null else Vector2(21, 21)
	dest.x = clampf(dest.x, -half.x + 1.0, half.x - 1.0)
	dest.y = clampf(dest.y, -half.y + 1.0, half.y - 1.0)
	return dest

func _shuffle_destination(model_id: int) -> Vector2:
	# Pile-in / consolidation: a short shuffle toward the nearest enemy that
	# closes half the base gap without crossing or overlapping the base.
	var foe := _nearest_enemy_model(model_id)
	var from := _model_pos(model_id)
	if foe < 0:
		return from
	var st: Dictionary = game.state
	if not st.get("units", {}).has(model_id) or not st.get("units", {}).has(foe):
		return from
	var unit: Dictionary = st.units[model_id]
	var foe_unit: Dictionary = st.units[foe]
	var radii := float(unit.get("radius", 0.5)) + float(foe_unit.get("radius", 0.5))
	var to := _model_pos(foe)
	var dir := to - from
	if dir.length() < 0.01:
		return from
	dir = dir.normalized()
	var gap := dir.length() - radii
	var dest: Vector2
	if gap <= 0.1:
		var perp := Vector2(-dir.y, dir.x)
		dest = from + dir * 0.05 + perp * 0.25
	else:
		dest = from + dir * clampf(gap * 0.5, 0.05, 0.3)
	var half: Vector2 = game.Rules.half_board(st) if game.get("Rules") != null else Vector2(21, 21)
	dest.x = clampf(dest.x, -half.x + 1.0, half.x - 1.0)
	dest.y = clampf(dest.y, -half.y + 1.0, half.y - 1.0)
	return dest

func _spin_amount_to(needed: int) -> bool:
	# Click the plan amount SpinBox's up arrow (right edge, top half) with
	# real mouse events until the shown value reaches the weapon's attacks.
	for attempt: int in range(16):
		var scan := _scan()
		var sb: Dictionary = {}
		for b: Dictionary in scan["buttons"]:
			if str(b.get("kind", "")) == "spinbox":
				sb = b
				break
		if sb.is_empty():
			return false
		if int(round(float(sb.get("value", 0.0)))) >= needed:
			return true
		var rect: Array = sb.get("rect", [])
		if rect.size() != 4:
			return false
		var up := Vector2(float(rect[0]) + float(rect[2]) - 10.0, float(rect[1]) + float(rect[3]) * 0.25)
		click_count += 1
		_log("CLICK", {"intent": "spinbox-up", "text": "[spinbox:amount]", "value": float(sb.get("value", 0.0)), "needed": needed, "at": [round(up.x), round(up.y)]})
		await _click_at(up, MOUSE_BUTTON_LEFT)
		await _wait(0.12)
	return false

func _try_melee_assign_all(model_id: int, phase: String) -> void:
	var st: Dictionary = game.state
	var needed := 1
	var options: Array = Combat.AttackPlan.Equipment.choices(st, model_id, true)
	if not options.is_empty():
		var atk: Variant = options[0].stats.get("attacks", 1)
		if atk is int or atk is float:
			needed = maxi(1, int(round(float(atk))))
	await _spin_amount_to(needed)
	var scan := _scan()
	var all_b := _find_button(scan, ["Assign all ready models"])
	if not all_b.is_empty():
		await _click_button(all_b, "assign-all-" + phase)
		await _wait(0.2)

func _try_move_for_squad(owner: int, turn: int) -> bool:
	var did := false
	for mid: int in _living_models(owner):
		var squad := _squad_of(mid)
		if squad < 0 or _unit_moved(squad, turn):
			continue
		if not await _board_click_model(mid, MOUSE_BUTTON_LEFT, "select-mover"):
			continue
		await _wait(0.2)
		# Whole-squad selection first (G shortcut, then marquee box-drag as
		# fallback) so multi-model squads move as formations through the
		# real batch-placement path instead of one model at a time.
		var squad_models: Array = []
		for other_mid: int in _living_models(owner):
			if _squad_of(other_mid) == squad:
				squad_models.append(other_mid)
		var batch_selected: Array = []
		if squad_models.size() > 1:
			await _press_key(KEY_G)
			await _wait(0.2)
			batch_selected = _selected_models()
			var via := "key_g"
			if batch_selected.size() <= 1:
				var area := _board_area()
				var lo := Vector2(INF, INF)
				var hi := Vector2(-INF, -INF)
				for other_mid2: int in squad_models:
					var sp: Vector2 = _screen_of_model(other_mid2)
					if sp.x < -9000 or not area.has_point(sp):
						continue
					lo = Vector2(minf(lo.x, sp.x), minf(lo.y, sp.y))
					hi = Vector2(maxf(hi.x, sp.x), maxf(hi.y, sp.y))
				if lo.x < hi.x:
					var from_pos := Vector2(clampf(lo.x - 40.0, area.position.x + 2.0, area.end.x - 2.0), clampf(lo.y - 40.0, area.position.y + 2.0, area.end.y - 2.0))
					var to_pos := Vector2(clampf(hi.x + 40.0, area.position.x + 2.0, area.end.x - 2.0), clampf(hi.y + 40.0, area.position.y + 2.0, area.end.y - 2.0))
					_log("BOARD_CLICK", {"intent": "marquee-drag", "model": mid, "button": str(MOUSE_BUTTON_LEFT), "at": [round(from_pos.x), round(from_pos.y)]})
					board_click_count += 1
					await _drag_rect(from_pos, to_pos)
					await _wait(0.25)
					batch_selected = _selected_models()
					via = "drag"
			if batch_selected.size() > 1:
				_log("MARQUEE_SELECT", {"squad": squad, "count": batch_selected.size(), "via": via})
		# Pick a normal-move style button if offered; otherwise right-clicking
		# the table is the documented move request.
		var scan := _scan()
		var mv := _find_button(scan, ["Normal Move", "Move"])
		if not mv.is_empty() and not str(mv.get("text", "")).to_lower().contains("remove"):
			await _click_button(mv, "choose-move-type")
			await _wait(0.15)
		var dest := _destination_toward(mid, 4.0)
		var rev_before_move := int(game.state.get("revision", -1))
		if await _board_click_point(dest, MOUSE_BUTTON_RIGHT, "move-destination"):
			did = true
			if batch_selected.size() > 1:
				_log("BATCH_MOVE", {"squad": squad, "count": batch_selected.size(), "dest": [round(dest.x * 10.0) / 10.0, round(dest.y * 10.0) / 10.0]})
			await _wait(0.25)
			await _shot("move_pending")
			var scan2 := _scan()
			var conf := _find_button(scan2, ["Confirm move", "Finish movement", "Complete move", "Confirm", "Finish"])
			if not conf.is_empty():
				await _click_button(conf, "confirm-move")
			await _wait(0.15)
			if int(game.state.get("revision", -1)) != rev_before_move or _unit_moved(squad, turn):
				moved_squads["%d:%d" % [turn, squad]] = true
			else:
				# Rejected/unconfirmed move: cancel any staged preview so the
				# camera/selection state stays honest for the next squad.
				var fkey := "%d:%d" % [turn, squad]
				failed_moves[fkey] = int(failed_moves.get(fkey, 0)) + 1
				var cancel_b := _find_button(_scan(), ["Cancel pending movement"])
				if not cancel_b.is_empty():
					await _click_button(cancel_b, "cancel-move")
				if int(failed_moves[fkey]) >= 2:
					moved_squads[fkey] = true
			break
	return did

# ---------------------------------------------------------------- main run

func _seed_melee_fixture() -> void:
	# Fixture setup ONLY (see header): two duelists in charge range, both
	# players to move through the seeded Charge phase by real clicks.
	var st: Dictionary = game.state
	for id: int in st.get("units", {}):
		if id not in [100, 200]:
			st.units[id].wounds = 0
	for id: int in [100, 200]:
		if st.get("units", {}).has(id):
			st.units[id].max_wounds = 12
			st.units[id].wounds = 12
	if st.get("units", {}).has(100):
		st.units[100].position = Vector2(-8, -8)
	if st.get("units", {}).has(200):
		st.units[200].position = Vector2(-3, -8)
	st.phase = "charge"
	st.active = 1
	st.revision = int(st.get("revision", 0)) + 1
	game.set("selected", -1)
	_log("FIXTURE_SEED", {"models": [100, 200], "positions": [[-8, -8], [-3, -8]], "phase": "charge"})
	game._refresh()

func _run_ui_probe() -> void:
	# Reachability probes by real clicks/keys only: dismiss overlays, open
	# Mission overview and Help mid-match, traverse keyboard focus, and save
	# the match through the menu slot picker. Comprehension stays human.
	for i: int in range(3):
		var ds := _scan()
		var db := _find_button(ds, ["Continue as Player", "Continue", "Close"])
		if db.is_empty():
			break
		await _click_button(db, "uiprobe-dismiss")
		await _wait(0.4)
	var mission_b := _find_button(_scan(), ["Mission"])
	if not mission_b.is_empty():
		await _click_button(mission_b, "probe-open-mission")
		await _wait(0.5)
		var mshot := await _shot("probe_mission")
		_log("PROBE", {"kind": "mission-open", "shot": mshot, "buttons": _button_texts(_scan(), 20)})
		await _press_key(KEY_ESCAPE)
		await _wait(0.4)
	var help_b := _find_button(_scan(), ["Help"])
	if not help_b.is_empty():
		await _click_button(help_b, "probe-open-help")
		await _wait(0.5)
		var hshot := await _shot("probe_help")
		_log("PROBE", {"kind": "help-open", "shot": hshot, "buttons": _button_texts(_scan(), 20)})
		await _press_key(KEY_ESCAPE)
		await _wait(0.4)
	for i: int in range(3):
		await _press_key(KEY_TAB)
		await _wait(0.2)
	var focus_owner: Variant = root.gui_get_focus_owner()
	var focus_text := ""
	if focus_owner != null:
		focus_text = str(focus_owner.get("text")) if focus_owner.get("text") != null else str(focus_owner.name)
	_log("PROBE", {"kind": "keyboard-focus", "owner": focus_text})
	var menu_b := _find_button(_scan(), ["Menu"])
	if not menu_b.is_empty():
		await _click_button(menu_b, "probe-open-menu")
		await _wait(0.5)
		var men_shot := await _shot("probe_menu")
		_log("PROBE", {"kind": "menu-open", "shot": men_shot, "buttons": _button_texts(_scan(), 24)})
		var save_b := _find_button(_scan(), ["Save match to slot", "Save match now", "Save match"])
		if not save_b.is_empty():
			await _click_button(save_b, "probe-save-match")
			await _wait(0.6)
			var slot_shot := await _shot("probe_save_slots")
			_log("PROBE", {"kind": "save-slots", "shot": slot_shot, "buttons": _button_texts(_scan(), 24)})
			var slot_b := _find_button(_scan(), ["Slot"])
			if not slot_b.is_empty():
				await _click_button(slot_b, "probe-save-slot")
				await _wait(0.8)
				var saved_shot := await _shot("probe_saved")
				_log("PROBE", {"kind": "saved", "shot": saved_shot, "status": _scan().get("status", ""), "buttons": _button_texts(_scan(), 24)})
		var ret_b := _find_button(_scan(), ["Return to current match"])
		if not ret_b.is_empty():
			await _click_button(ret_b, "probe-return-match")
			await _wait(0.4)
	scanshot_end("ui-probe-complete")

func run() -> void:
	var a := _args()
	out_dir = str(a.get("out", ""))
	probe = str(a.get("probe", "0")) == "1"
	ui_probe = str(a.get("ui-probe", "0")) == "1"
	melee_fixture = str(a.get("melee-fixture", "0")) == "1"
	use_yield = str(a.get("use-yield", "0")) == "1"
	deadline_sec = int(str(a.get("seconds", "1500")))
	rng_seed = int(str(a.get("seed", "20261211")))
	if not _ensure_out():
		quit(2)
		return
	start_msec = Time.get_ticks_msec()
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(1280, 800)

	game = load("res://scenes/main.tscn").instantiate()
	var run_id := str(Time.get_ticks_usec())
	game.set("ui_preferences_path", "user://agent-playtest/prefs-%s.cfg" % run_id)
	root.add_child(game)
	game.set("match_save_path", "user://agent-playtest/match-%s.save" % run_id)
	game.set("match_journal_directory", "user://agent-playtest/journals/%s" % run_id)
	var rng: Variant = game.get("rng")
	if rng != null:
		rng.seed = rng_seed
	await process_frame
	await process_frame
	await process_frame
	_log("START", {"probe": probe, "melee_fixture": melee_fixture, "seed": rng_seed, "window": [root.size.x, root.size.y]})

	# --- Title: dismiss first-run prompt, start tactical, wait out model prep.
	var prep_wait_logged := false
	for attempt: int in range(600):
		var scan := _scan()
		var cont := _find_button(scan, ["Continue without models"])
		if not cont.is_empty():
			_log("TITLE", {"step": "first-run prompt", "buttons": _button_texts(scan, 12)})
			await _shot("title_first_run")
			await _click_button(cont, "dismiss-model-prompt")
			await _wait(0.4)
			continue
		if bool(game.get("combat_enabled")):
			break
		var prep := _find_button(scan, ["Cancel model preparation", "Matching training miniatures", "Preparing selected models"], false)
		if not prep.is_empty():
			if not prep_wait_logged:
				prep_wait_logged = true
				_log("TITLE_WAIT", {"step": "model preparation", "buttons": _button_texts(scan, 8)})
				await _shot("title_preparing")
			await _wait(1.0)
			continue
		var start_b := _find_button(scan, ["Start tactical training", "Start Tactical Training"])
		if not start_b.is_empty() and not melee_fixture:
			_log("TITLE", {"step": "start tactical", "buttons": _button_texts(scan, 16), "solo_seen": solo_seen})
			await _shot("title")
			await _click_button(start_b, "start-tactical-training")
			await _wait(0.8)
			continue
		if melee_fixture:
			var obj_b := _find_button(scan, ["Objective training"])
			if not obj_b.is_empty():
				_log("TITLE", {"step": "fixture objectives", "buttons": _button_texts(scan, 16)})
				await _shot("title_fixture")
				await _click_button(obj_b, "fixture-start-objectives")
				await _wait(0.8)
				continue
			if not fixture_newmatch_clicked:
				var nm_b := _find_button(scan, ["New match"])
				if not nm_b.is_empty():
					fixture_newmatch_clicked = true
					await _click_button(nm_b, "fixture-open-new-match")
					await _wait(0.8)
					continue
		# Model-preparation confirmation dialogs.
		var prep2 := _find_button(scan, ["available models", "Continue with", "Start configured match"])
		if not prep2.is_empty():
			await _click_button(prep2, "confirm-preparation")
			await _wait(0.8)
			continue
		await _wait(0.5)
		if probe and attempt > 6 and prep_wait_logged:
			break

	await _shot("after_title_clicks")
	var scan0 := _scan()
	_log("AFTER_TITLE", {"combat_enabled": bool(game.get("combat_enabled")), "buttons": _button_texts(scan0, 40)})

	if probe:
		await _wait(1.5)
		scanshot_end("probe-complete")
		return

	if not bool(game.get("combat_enabled")):
		_log("ABORT", {"reason": "match did not start", "buttons": _button_texts(_scan(), 40)})
		scanshot_end("abort-no-match")
		return

	if ui_probe:
		await _run_ui_probe()
		return

	if melee_fixture and not fixture_seeded:
		fixture_seeded = true
		_seed_melee_fixture()
		await _wait(0.4)
		await _shot("fixture_seeded")

	# --- Full match loop.
	var iterations := 0
	while iterations < 30000:
		iterations += 1
		if (Time.get_ticks_msec() - start_msec) / 1000 > deadline_sec:
			_log("TIMEOUT", {"clicks": click_count, "board_clicks": board_click_count})
			break
		var st: Dictionary = game.state
		if int(st.get("test_winner", 0)) != 0:
			break
		var result_panel: Variant = game.get("match_result_panel")
		if result_panel != null and result_panel.visible:
			break
		if melee_fixture and fixture_seeded and ((str(st.get("phase", "")) == "end_turn" and int(st.get("turn", 0)) == 1) or int(st.get("turn", 0)) >= 2):
			_log("FIXTURE_COMPLETE", {"round": int(st.get("round", 0)), "squads_fought": [bool(st.get("squads", {}).get(1, {}).get("fought", false)), bool(st.get("squads", {}).get(2, {}).get("fought", false))]})
			break

		var phase_key := _phase_key()
		var scan := _scan()
		if phase_key != last_phase_key:
			last_phase_key = phase_key
			blocked_texts.clear()
			ineffective_clicks.clear()
			var shot := await _shot("phase")
			_log("PHASE", {"key": phase_key, "phase": str(st.get("phase", "")), "round": int(st.get("round", 0)),
				"turn": int(st.get("turn", 0)), "actor": int(Combat.actor(st)), "cp": st.get("cp", {}),
				"vp": st.get("vp", {}), "shot": shot, "buttons": _button_texts(scan, 40),
				"status": scan.get("status", ""), "labels": scan.get("labels", [])})
			last_sig = ""
			stuck_tries = 0
			# Decision-camera plans tween (~0.28s): let the framing settle
			# before judging/clicking model positions, like a player would.
			await _wait(0.35)
			# Optional Yield exercise: cycle Off -> Phase with the real Y key
			# once per match, then read the button text back as evidence.
			if use_yield and not yield_toggled and bool(game.get("combat_enabled")):
				yield_toggled = true
				var before_text := ""
				for b: Dictionary in scan.get("buttons", []):
					if str(b.get("text", "")).contains("Yield:"):
						before_text = str(b.get("text", ""))
						break
				await _press_key(KEY_Y)
				await _wait(0.3)
				var after_text := ""
				var scan_after := _scan()
				for b2: Dictionary in scan_after.get("buttons", []):
					if str(b2.get("text", "")).contains("Yield:"):
						after_text = str(b2.get("text", ""))
						break
				var auto_pass_seen := false
				for label_text: String in scan_after.get("labels", []):
					if label_text.to_lower().contains("auto-pass"):
						auto_pass_seen = true
						break
				_log("YIELD_TOGGLE", {"key": phase_key, "before": before_text, "after": after_text, "auto_pass_toast": auto_pass_seen})
			if bool(game.get("combat_enabled")):
				var z_now := float(game.get("zoom"))
				var z_cap := DecisionCamera.max_zoom(game.state)
				if z_now > z_cap + 0.05:
					camera_out_of_bounds_count += 1
					_log("CAMERA_OUT_OF_BOUNDS", {"phase_key": phase_key, "zoom": z_now, "max_zoom": z_cap, "camera": _camera_diag()})

		# Solo AI owns P2: wait and observe instead of clicking.
		var solo_on: bool = false
		var m11: Variant = game.get("m11_session")
		if m11 != null:
			solo_on = bool(m11.get("solo_ai_enabled"))
		var actor := int(Combat.actor(st))
		var rev := int(st.get("revision", -1))
		if pending_click_text != "":
			if pending_click_intent != "pass-the-table" and rev == pending_click_rev and pending_click_rev >= 0:
				ineffective_clicks[pending_click_text] = int(ineffective_clicks.get(pending_click_text, 0)) + 1
				if int(ineffective_clicks[pending_click_text]) >= 2:
					blocked_texts[pending_click_text] = true
					_log("BLOCKED_INERT", {"text": pending_click_text, "phase_key": phase_key})
			pending_click_text = ""
			pending_click_intent = ""
			pending_click_rev = -1
		if rev != last_attack_rev:
			if last_attack_rev >= 0 and actor == 2 and solo_on and not st.get("last_attack", {}).is_empty():
				await _filmstrip("ai_attack", 3, 0.25)
			last_attack_rev = rev

		# Handoff overlay (hot-seat): click through like a player passing the table.
		var handoff: Variant = game.get("local_player_handoff")
		var handoff_now: bool = handoff != null and handoff.visible
		if prev_handoff_visible and not handoff_now:
			blocked_texts.clear()
		prev_handoff_visible = handoff_now
		if handoff_now:
			handoff_count += 1
			var hb := _find_button(scan, ["Continue as Player"])
			_log("HANDOFF", {"count": handoff_count, "button": str(hb.get("text", ""))})
			if not hb.is_empty():
				await _shot("handoff")
				await _click_button(hb, "pass-the-table")
			await _wait(0.3)
			continue

		if solo_on and actor == 2:
			var wk := "%d:%s" % [int(st.get("turn", 0)), str(st.get("phase", ""))]
			if wk != ai_wait_logged_key:
				ai_wait_logged_key = wk
				_log("AI_TURN", {"phase": str(st.get("phase", "")), "turn": int(st.get("turn", 0))})
				await _shot("ai_turn")
			await _wait(0.25)
			continue

		# Match menu (Escape) traps board input: return to the match like a player would.
		var mm: Variant = game.get("main_menu")
		if mm != null and bool(mm.get("visible")) and bool(game.get("combat_enabled")):
			var rb := _find_button(scan, ["Return to current match"])
			if not rb.is_empty():
				await _click_button(rb, "close-match-menu")
			await _wait(0.3)
			continue

		# Tactical overlays (Help/datasheet/history) trap board input: close them like a player would.
		var overlay: Variant = game.get("tactical_overlay_content")
		if overlay != null and bool(overlay.get("visible")):
			var close_b := _find_button(scan, ["Close"])
			if not close_b.is_empty():
				await _click_button(close_b, "close-overlay")
			else:
				await _press_key(KEY_ESCAPE)
			await _wait(0.25)
			continue

		# If the phase's primary action exists only below the fold, scroll the panel and rescan.
		var primary_needles := ["Continue to ", "End turn", "Finish", "Confirm", "Deploy suggested", "Accept preview", "Keep result", "Decline", "Continue without"]
		if _find_button(scan, primary_needles).is_empty():
			var below := _find_button(scan, primary_needles, true, true)
			if not below.is_empty():
				await _wheel_over(Vector2(1080, 420), 4)
				await _wait(0.25)
				scan = _scan()

		# One-time experience probes (first P1 movement / command).
		var phase := str(st.get("phase", ""))
		var turn := int(st.get("turn", 1))
		if not help_probe_done and phase in ["command", "start_turn"] and actor == 1:
			help_probe_done = true
			var help_b := _find_button(scan, ["Help"])
			if not help_b.is_empty():
				await _click_button(help_b, "probe-open-help")
				await _wait(0.5)
				var hshot := await _shot("probe_help")
				_log("PROBE", {"kind": "help-open", "shot": hshot, "buttons": _button_texts(_scan(), 20)})
				await _press_key(KEY_ESCAPE)
				await _wait(0.3)
			continue

		if await _try_allocate():
			await _wait(0.15)
			continue
		if await _try_coherency_remove():
			await _wait(0.15)
			continue

		var acted := false
		match phase:
			"army_selection":
				var b := _setup_click(scan)
				if b.is_empty():
					b = _fallback_click(scan)
				acted = await _click_button(b, "setup-decision")
			"deployment":
				var sel: int = int(game.get("selected"))
				var sel_ok: bool = sel >= 0 and st.get("units", {}).has(sel) and int(st["units"][sel].get("owner", 0)) == actor
				if not sel_ok:
					var picked: int = await _select_first_living(actor, "select-setup-model")
					acted = picked >= 0
				var b2 := _setup_click(scan)
				if b2.is_empty():
					# Target may sit below the fold of the scrolling panel: wheel down over it.
					var below := _find_button(scan, ["Deploy suggested", "Accept preview", "Confirm deployment", "Attach", "Confirm selected choice"], true, true)
					if not below.is_empty():
						await _wheel_over(Vector2(1080, 420), 3)
						await _wait(0.25)
						b2 = _setup_click(_scan())
				if b2.is_empty():
					b2 = _decline_click(scan)
				if b2.is_empty():
					b2 = _primary_for(scan)
				if b2.is_empty():
					b2 = _fallback_click(scan)
				if acted:
					pass
				else:
					acted = await _click_button(b2, "deployment")
			"movement":
				var mdec := _decline_click(scan)
				if mdec.is_empty():
					mdec = _find_button(scan, ["Confirm reaction"])
				if not mdec.is_empty() and _reaction_window_open(scan):
					acted = await _click_button(mdec, "movement-resolve-window")
				if not invalid_probe_done and not st.get("pending_move", {}).is_empty() == false:
					pass
				if not invalid_probe_done:
					invalid_probe_done = true
					var first: int = await _select_first_living(actor, "probe-select")
					if first >= 0:
						var far := _destination_toward(first, 14.0)
						await _board_click_point(far, MOUSE_BUTTON_RIGHT, "probe-invalid-move")
						await _wait(0.4)
						var pshot := await _shot("probe_invalid_move")
						_log("PROBE", {"kind": "invalid-move", "shot": pshot, "status": _scan().get("status", ""), "labels": _scan().get("labels", [])})
						acted = true
				if not acted:
					acted = await _try_move_for_squad(actor, turn)
				if not acted:
					var b3 := _primary_for(scan)
					if not b3.is_empty():
						acted = await _click_button(b3, "advance-from-movement")
					else:
						var fb := _fallback_click(scan)
						acted = await _click_button(fb, "movement-fallback")
			"shooting":
				var dec2 := _decline_click(scan)
				if not dec2.is_empty():
					acted = await _click_button(dec2, "shooting-decline-optional")
				if not acted and _any_shooter(actor, turn):
					acted = await _try_shoot(actor, turn)
				if not acted:
					var b4 := _primary_for(scan)
					if b4.is_empty():
						b4 = _setup_click(scan)
					if b4.is_empty():
						b4 = _fallback_click(scan)
					acted = await _click_button(b4, "advance-from-shooting")
			"charge":
				if _reaction_window_open(scan):
					var cdec := _decline_click(scan)
					if cdec.is_empty():
						cdec = _find_button(scan, ["Confirm reaction"])
					if not cdec.is_empty():
						acted = await _click_button(cdec, "charge-resolve-window")
				if not acted:
					acted = await _try_contact_or_attack(actor, turn, "charge")
				if not acted:
					var b5 := _primary_for(scan)
					if b5.is_empty():
						b5 = _setup_click(scan)
					if b5.is_empty():
						b5 = _fallback_click(scan)
					acted = await _click_button(b5, "advance-from-charge")
			"fight":
				if _reaction_window_open(scan):
					var fdec := _decline_click(scan)
					if fdec.is_empty():
						fdec = _find_button(scan, ["Confirm reaction"])
					if not fdec.is_empty():
						acted = await _click_button(fdec, "fight-resolve-window")
				if not acted:
					acted = await _try_contact_or_attack(actor, turn, "fight")
				if not acted:
					var b6 := _primary_for(scan)
					if b6.is_empty():
						b6 = _setup_click(scan)
					if b6.is_empty():
						b6 = _fallback_click(scan)
					acted = await _click_button(b6, "advance-from-fight")
			"command", "start_turn":
				var dec := _decline_click(scan)
				if dec.is_empty():
					dec = _primary_for(scan)
				if dec.is_empty():
					dec = _setup_click(scan)
				if dec.is_empty():
					dec = _fallback_click(scan)
				acted = await _click_button(dec, "command-decision")
			"end_turn":
				var b7 := _primary_for(scan)
				if b7.is_empty():
					b7 = _fallback_click(scan)
				acted = await _click_button(b7, "end-turn")
			_:
				var b8 := _decline_click(scan)
				if b8.is_empty():
					b8 = _primary_for(scan)
				if b8.is_empty():
					b8 = _setup_click(scan)
				if b8.is_empty():
					b8 = _fallback_click(scan)
				acted = await _click_button(b8, "phase:%s" % phase)

		if not acted:
			var sig := "%s|%d|%s" % [phase_key, rev, ",".join(_button_texts(scan, 6))]
			if sig == last_sig:
				stuck_tries += 1
			else:
				last_sig = sig
				last_sig_since = Time.get_ticks_msec()
				stuck_tries = 0
			if stuck_tries > 25:
				var sshot := await _shot("stuck")
				_log("STUCK", {"key": phase_key, "shot": sshot, "buttons": _button_texts(scan, 40), "status": scan.get("status", "")})
				var fb2 := _fallback_click(scan)
				if not fb2.is_empty():
					await _click_button(fb2, "stuck-fallback")
				await _wait(0.25)
				stuck_tries = 0
				if iterations > 25000:
					break
			await _wait(0.2)
		else:
			await _wait(0.12)

	scanshot_end("match-loop-exit")

func hotseat_actor_blocks(_scan: Dictionary) -> bool:
	return false

func _reaction_window_open(scan: Dictionary) -> bool:
	for b: Dictionary in scan["buttons"]:
		var t := str(b.get("text", "")).to_lower()
		if t.contains("confirm reaction") or t.contains("decline reaction"):
			return true
	return false

func _any_shooter(owner: int, turn: int) -> bool:
	var squads: Dictionary = game.state.get("squads", {})
	for mid: int in _living_models(owner):
		var squad := _squad_of(mid)
		if squad < 0 or int(shot_squads.get("%d:%d" % [turn, squad], 0)) >= 2:
			continue
		if squads.has(squad) and bool(squads[squad].get("shot", false)):
			continue
		if _nearest_enemy_model(mid) >= 0:
			return true
	return false

func _find_declare(scan: Dictionary) -> Dictionary:
	# Prefer exact Declare/Confirm-attack buttons; weapon-profile buttons
	# (e.g. "Bolt Rifle - Focused Fire") must never match generic needles.
	var exact := _find_button(scan, ["Declare shooting", "Declare melee attacks", "Confirm attack", "Resolve attack", "Confirm charge", "Confirm contact"])
	if not exact.is_empty():
		return exact
	for b: Dictionary in scan["buttons"]:
		if bool(b.get("disabled", true)):
			continue
		var txt_raw := str(b.get("text", ""))
		if blocked_texts.has(txt_raw):
			continue
		var t := txt_raw.to_lower()
		if t.contains("focused fire") or t.contains("bolt rifle"):
			continue
		var c: Array = b.get("center", [])
		if c.size() != 2 or float(c[0]) < 2.0 or float(c[1]) < 2.0 or float(c[0]) > float(root.size.x) - 2.0 or float(c[1]) > float(root.size.y) - 2.0:
			continue
		if t.begins_with("confirm") or t.begins_with("resolve") or t == "fire":
			return b
	return {}

func _cancel_open_draft() -> bool:
	var draft: Variant = game.get("attack_draft")
	if draft is Dictionary and not (draft as Dictionary).is_empty():
		var b := _find_button(_scan(), ["Cancel plan"])
		if b.is_empty():
			for step: int in [4, -8, 16]:
				await _wheel_over(Vector2(1080, 420), step)
				await _wait(0.2)
				b = _find_button(_scan(), ["Cancel plan"])
				if not b.is_empty():
					break
		if not b.is_empty():
			await _click_button(b, "cancel-attack-plan")
			await _wait(0.2)
			return true
	return false

func _try_shoot(owner: int, turn: int) -> bool:
	var st: Dictionary = game.state
	var squads: Dictionary = st.get("squads", {})
	for pass_i: int in range(3):
		for mid: int in _living_models(owner):
			var squad := _squad_of(mid)
			if squad < 0 or int(shot_squads.get("%d:%d" % [turn, squad], 0)) >= 2:
				continue
			if squads.has(squad) and bool(squads[squad].get("shot", false)):
				continue
			var foe := _nearest_visible_enemy(mid)
			if foe < 0:
				foe = _nearest_enemy_model(mid)
			if foe < 0:
				continue
			var open_draft: Variant = game.get("attack_draft")
			if open_draft is Dictionary and not (open_draft as Dictionary).is_empty() and int((open_draft as Dictionary).get("squad", -1)) != squad:
				await _cancel_open_draft()
			if not await _board_click_model(mid, MOUSE_BUTTON_LEFT, "select-shooter"):
				continue
			await _wait(0.2)
			# Modern flow: select unit, then Plan attacks, then pick target on the table.
			var scan := _scan()
			var plan := _find_button(scan, ["Plan attacks", "Plan attack"])
			if not plan.is_empty():
				await _click_button(plan, "plan-attacks")
				await _wait(0.25)
			var rev_before := int(game.state.get("revision", -1))
			if not await _board_click_model(foe, MOUSE_BUTTON_RIGHT, "shoot-target"):
				_log("SHOOT_NO_TARGET", {"model": mid, "squad": squad, "target": foe})
				var skey := "%d:%d" % [turn, squad]
				shot_squads[skey] = int(shot_squads.get(skey, 0)) + 1
				await _cancel_open_draft()
				continue
			shot_squads["%d:%d" % [turn, squad]] = 2
			await _filmstrip("shooting_tray", 4, 0.3)
			var scan2 := _scan()
			var all_b := _find_button(scan2, ["Assign all ready models"])
			if not all_b.is_empty():
				await _click_button(all_b, "assign-all-shooting")
				await _wait(0.2)
				scan2 = _scan()
			var conf := _find_declare(scan2)
			if conf.is_empty():
				# Declare may sit below the fold of the scrolling panel.
				conf = await _find_button_scrolled(scan2, ["Declare shooting", "Declare melee attacks"])
			if conf.is_empty():
				# Plans with selectable weapon profiles stay invalid until a
				# profile is chosen: click the offered profile buttons, then
				# re-check Declare.
				for wb: Dictionary in scan2["buttons"]:
					if bool(wb.get("disabled", true)):
						continue
					var wt := str(wb.get("text", "")).to_lower()
					if not ("focused fire" in wt or "rapid fire" in wt or wt.begins_with("bolt rifle")):
						continue
					await _click_button(wb, "choose-weapon-profile")
					await _wait(0.2)
					scan2 = _scan()
					conf = _find_declare(scan2)
					if conf.is_empty():
						conf = await _find_button_scrolled(scan2, ["Declare shooting", "Declare melee attacks"])
					if not conf.is_empty():
						break
			var conf_clicked := false
			if not conf.is_empty():
				await _click_button(conf, "confirm-attack")
				conf_clicked = true
				await _filmstrip("shooting_confirm", 2, 0.3)
			if int(game.state.get("revision", -1)) == rev_before:
				if conf_clicked:
					_log("SHOOT_NO_EFFECT", {"model": mid, "squad": squad, "target": foe, "status": scan2.get("status", "")})
				else:
					_log("SHOOT_UNDECLARED", {"model": mid, "squad": squad, "target": foe, "status": scan2.get("status", "")})
				await _cancel_open_draft()
			return true
		if pass_i == 0 and board_framed_key != _phase_key():
			board_framed_key = _phase_key()
			await _frame_board(owner)
	return false

func _try_contact_or_attack(owner: int, turn: int, phase: String) -> bool:
	var st: Dictionary = game.state
	var firsts := _living_models(owner)
	if not firsts.is_empty() and board_framed_key != _phase_key():
		var p0 := _screen_of_model(int(firsts[0]))
		if p0.x < -9000 or not _board_area().has_point(p0):
			board_framed_key = _phase_key()
			await _frame_board(owner)
	if st.get("pending_contact", {}).is_empty():
		contact_attempts.clear()
	# Contact placement (charge into combat / pile-in / consolidate)?
	if not st.get("pending_contact", {}).is_empty():
		var foe := -1
		var sel_c: int = int(game.get("selected"))
		var order: Array = []
		if sel_c >= 0 and st.get("units", {}).has(sel_c):
			order.append(sel_c)
		for mid0: int in _living_models(owner):
			if not order.has(mid0):
				order.append(mid0)
		for mid: int in order:
			foe = _nearest_enemy_model(mid)
			if foe >= 0:
				var akey := "%s|%s|%d" % [_phase_key(), str(st.pending_contact.get("kind", "")), mid]
				if int(contact_attempts.get(akey, 0)) >= 4:
					_log("CONTACT_NO_EFFECT", {"phase": phase, "model": mid, "via": "repeat-stage", "status": _scan().get("status", "")})
					var psq := int(st.pending_contact.get("squad", -1))
					if psq >= 0:
						var td: Dictionary = charged_squads if phase == "charge" else fought_squads
						td["%d:%d:%s" % [turn, psq, str(st.get("fight_step", ""))]] = 3
					return false
				if int(game.get("selected")) != mid:
					await _board_click_model(mid, MOUSE_BUTTON_LEFT, phase + "-contact-select")
				var ckind := str(st.pending_contact.get("kind", ""))
				var dest := _contact_destination(mid) if ckind.begins_with("charge") else _shuffle_destination(mid)
				var cmax := float(st.pending_contact.get("maximum", 0.0))
				var from_pos := _model_pos(mid)
				if cmax > 0.3 and dest.distance_to(from_pos) > cmax * 0.8:
					# Path length includes pivot fees beyond the straight move.
					dest = from_pos + (dest - from_pos).normalized() * (cmax * 0.8)
				contact_attempts[akey] = int(contact_attempts.get(akey, 0)) + 1
				if await _board_click_point(dest, MOUSE_BUTTON_RIGHT, phase + "-contact-place"):
					await _wait(0.25)
					await _shot(phase + "_contact")
					var scan := _scan()
					var conf := await _find_button_scrolled(scan, ["Confirm contact", "Confirm", "Finish", "Complete"])
					if not conf.is_empty():
						await _click_button(conf, phase + "-contact-confirm")
						return true
					if ckind.begins_with("pile_in") or ckind.begins_with("consolidate"):
						# Optional step with an invalid preview: cancel the
						# placement and decline the step like a player would.
						var cancel_b := _find_button(_scan(), ["Cancel contact"])
						if not cancel_b.is_empty():
							await _click_button(cancel_b, phase + "-contact-cancel")
							await _wait(0.25)
						var dec_b := await _find_button_scrolled(_scan(), ["Decline optional", "Decline"])
						if not dec_b.is_empty():
							await _click_button(dec_b, phase + "-contact-decline")
						return true
					return true
		return false
	# Rolled charge with targets marked: begin placement; later iterations stage + confirm it.
	if phase == "charge" and not st.get("pending_charge", {}).is_empty() and not st.pending_charge.get("targets", []).is_empty():
		if int(charged_squads.get("%d:%d:%s" % [turn, int(st.pending_charge.get("squad", -1)), str(st.get("fight_step", ""))], 0)) >= 3:
			return false
		var scan_pc := _scan()
		var begin_b := await _find_button_scrolled(scan_pc, ["Begin charge placement", "Begin contact movement", "Begin placement"])
		if not begin_b.is_empty():
			await _click_button(begin_b, "charge-begin-placement")
			await _wait(0.25)
			return true
		return false
	var tried: Dictionary = charged_squads if phase == "charge" else fought_squads
	var gate := 12.0 if phase == "charge" else 4.5
	for mid: int in _living_models(owner):
		var squad := _squad_of(mid)
		if squad < 0:
			continue
		var tkey := "%d:%d:%s" % [turn, squad, str(st.get("fight_step", ""))]
		if int(tried.get(tkey, 0)) >= 3:
			continue
		var foe2 := _nearest_visible_enemy(mid)
		if foe2 < 0:
			foe2 = _nearest_enemy_model(mid)
		if foe2 < 0:
			continue
		if _model_pos(mid).distance_to(_model_pos(foe2)) > gate:
			continue
		if not await _board_click_model(mid, MOUSE_BUTTON_LEFT, "select-" + phase):
			tried[tkey] = int(tried.get(tkey, 0)) + 1
			continue
		await _wait(0.2)
		if int(game.get("selected")) != mid:
			await _select_via_picker()
			await _wait(0.2)
		var rev_before := int(game.state.get("revision", -1))
		# Charge flow: select unit, Roll charge (2D6), then choose the target.
		var scan_c := _scan()
		var roll_b := _find_button(scan_c, ["Roll charge"])
		if phase == "charge" and not roll_b.is_empty():
			await _click_button(roll_b, "roll-charge")
			await _wait(0.35)
			await _filmstrip("charge_roll", 3, 0.25)
		elif phase == "fight":
			var fight_b := _find_button(scan_c, ["Plan attacks", "Fight with"])
			if not fight_b.is_empty():
				await _click_button(fight_b, "plan-fight")
				await _wait(0.25)
		if phase == "charge" and not game.state.get("pending_charge", {}).is_empty():
			# Board clicks do not mark charge targets; the panel toggle does.
			var foe_squad := _squad_of(foe2)
			var foe_name := ""
			if foe_squad >= 0 and game.state.get("squads", {}).has(foe_squad):
				foe_name = str(game.state.squads[foe_squad].name)
			var tog: Dictionary = _find_button(_scan(), [foe_name]) if not foe_name.is_empty() else {}
			if not tog.is_empty():
				await _click_button(tog, "charge-target-toggle")
				await _wait(0.25)
				if not game.state.pending_charge.get("targets", []).is_empty():
					return true
				tried[tkey] = int(tried.get(tkey, 0)) + 1
				_log("CONTACT_NO_EFFECT", {"phase": phase, "model": mid, "target": foe2, "via": "toggle"})
				return true
		if await _board_click_model(foe2, MOUSE_BUTTON_RIGHT, phase + "-target"):
			await _filmstrip(phase + "_tray", 4, 0.3)
			if phase == "fight":
				await _try_melee_assign_all(mid, phase)
			# Charge target marked: placement begins on later iterations; don't consume attempts.
			if phase == "charge" and not game.state.get("pending_charge", {}).is_empty() and not game.state.pending_charge.get("targets", []).is_empty():
				return true
			var scan3 := _scan()
			var conf3 := _find_declare(scan3)
			if conf3.is_empty():
				conf3 = _find_button(scan3, ["Finish"])
			if not conf3.is_empty() and (phase == "fight" or not game.state.get("pending_contact", {}).is_empty()):
				await _click_button(conf3, phase + "-confirm")
			var progressed: bool = int(game.state.get("revision", -1)) != rev_before or not game.state.get("pending_contact", {}).is_empty() or not game.state.get("pending_attack", {}).is_empty()
			if progressed:
				tried[tkey] = 3
			else:
				tried[tkey] = int(tried.get(tkey, 0)) + 1
				_log("CONTACT_NO_EFFECT", {"phase": phase, "model": mid, "target": foe2, "status": scan3.get("status", "")})
				await _cancel_open_draft()
			return true
		tried[tkey] = int(tried.get(tkey, 0)) + 1
		_log("CONTACT_NO_TARGET", {"phase": phase, "model": mid, "target": foe2})
	return false

func scanshot_end(reason: String) -> void:
	var st: Dictionary = {}
	if game != null:
		st = game.state
	var shot := await _shot("end")
	_log("END", {"reason": reason, "round": int(st.get("round", 0)), "turn": int(st.get("turn", 0)),
		"phase": str(st.get("phase", "")), "winner": int(st.get("test_winner", 0)),
		"cp": st.get("cp", {}), "vp": st.get("vp", {}), "clicks": click_count,
		"board_clicks": board_click_count, "handoffs": handoff_count, "shots": shots_taken,
		"camera_out_of_bounds": camera_out_of_bounds_count,
		"elapsed_ms": Time.get_ticks_msec() - start_msec, "final_shot": shot,
		"buttons": _button_texts(_scan(), 30)})
	if journal != null:
		journal.flush()
		journal = null
	await process_frame
	quit(0 if reason != "abort-no-match" else 1)
