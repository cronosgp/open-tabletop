extends RefCounted
## Coordinates read-only 3D board replay playback without mutating live match state, saves, or RNG.

const MatchReplay = preload("res://scripts/match_replay.gd")

var active := false
var playing := false
var step_interval := 0.75
var _accumulator := 0.0
var replay = MatchReplay.new()
var _saved_context: Dictionary = {}

func open_bundle(host, path: String) -> String:
	var err := replay.load_bundle(path)
	if not err.is_empty():
		return err
	if not active:
		_saved_context = {
			"state": host.state.duplicate(true),
			"combat_enabled": host.combat_enabled,
			"selected": host.selected,
			"attack_draft": host.attack_draft.duplicate(true),
			"menu_visible": host.main_menu != null and host.main_menu.visible,
			"saved_army_mode": host.saved_army_mode,
			"prepared_match": host.prepared_match,
			"allocation_practice": host.allocation_practice,
		}
	active = true
	playing = false
	_accumulator = 0.0
	if host.main_menu != null:
		host.main_menu.visible = false
	if host.tactical_overlay_content != null:
		host._close_tactical_screen()
	if host.mode == "local":
		host.combat_enabled = true
	_apply_step(host, 0)
	return ""

func step_to(host, index: int) -> void:
	if not active or replay.count() == 0:
		return
	var clamped := clampi(index, 0, replay.count() - 1)
	if clamped >= replay.count() - 1:
		playing = false
	_apply_step(host, clamped)

func set_playing(host, should_play: bool) -> void:
	if not active:
		return
	playing = should_play
	_accumulator = 0.0
	if playing and replay.current_index >= replay.count() - 1:
		_apply_step(host, 0)
	else:
		_sync_bar(host)

func set_speed(seconds_per_step: float) -> void:
	step_interval = maxf(0.15, seconds_per_step)

func tick(host, delta: float) -> void:
	if not active or not playing:
		return
	_accumulator += delta
	if _accumulator >= step_interval:
		_accumulator = 0.0
		if replay.current_index + 1 < replay.count():
			_apply_step(host, replay.current_index + 1)
		else:
			playing = false
			_sync_bar(host)

func exit(host) -> void:
	if not active:
		return
	active = false
	playing = false
	_accumulator = 0.0
	if host.replay_controls_bar != null:
		host.replay_controls_bar.visible = false
	if not _saved_context.is_empty():
		host.state = _saved_context.get("state", host._initial_state())
		host.combat_enabled = bool(_saved_context.get("combat_enabled", false))
		host.selected = int(_saved_context.get("selected", -1))
		host.attack_draft = _saved_context.get("attack_draft", {})
		host.saved_army_mode = bool(_saved_context.get("saved_army_mode", false))
		host.prepared_match = bool(_saved_context.get("prepared_match", false))
		host.allocation_practice = bool(_saved_context.get("allocation_practice", false))
		if host.main_menu != null:
			host.main_menu.visible = bool(_saved_context.get("menu_visible", false))
		_saved_context.clear()
	host._spawn_pieces()
	host._refresh()
	host._layout_ui()

func _apply_step(host, index: int) -> void:
	replay.current_index = clampi(index, 0, maxi(0, replay.count() - 1))
	host.state = replay.state_at(replay.current_index)
	host.selected = -1
	host.attack_draft = {}
	host.combat_enabled = true
	host._spawn_pieces()
	host._refresh()
	_sync_bar(host)
	host._layout_ui()

func _sync_bar(host) -> void:
	if host.replay_controls_bar != null:
		host.replay_controls_bar.sync_view(replay.entry_metadata(replay.current_index), playing)
