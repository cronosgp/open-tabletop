extends RefCounted
## Competitive per-player chess clock with automatic actor/reaction handoff (M11-A).

var enabled := false
var running := false
var paused := false
var active_player := 0
var remaining_seconds := {1: 1800.0, 2: 1800.0}
var initial_seconds := 1800.0
var increment_seconds := 0.0
var flagged_player := 0

func configure(minutes_per_player: float, increment_sec: float = 0.0, enable_clock: bool = true) -> void:
	enabled = enable_clock and minutes_per_player > 0.0
	initial_seconds = maxf(60.0, minutes_per_player * 60.0) if enabled else 0.0
	increment_seconds = maxf(0.0, increment_sec)
	reset()

func reset() -> void:
	running = false
	paused = false
	active_player = 0
	flagged_player = 0
	remaining_seconds = {1: initial_seconds, 2: initial_seconds}

func start(initial_actor: int = 1) -> void:
	if not enabled:
		return
	active_player = initial_actor if initial_actor in [1, 2] else 1
	running = true
	paused = false

func pause() -> void:
	if enabled and running:
		paused = true

func resume() -> void:
	if enabled and running and flagged_player == 0:
		paused = false

func sync_active_actor(actor: int) -> void:
	if not enabled or not running or paused or flagged_player != 0:
		return
	if actor not in [1, 2]:
		return
	if active_player in [1, 2] and actor != active_player and increment_seconds > 0.0:
		remaining_seconds[active_player] = float(remaining_seconds.get(active_player, 0.0)) + increment_seconds
	active_player = actor

func tick(delta: float) -> Dictionary:
	if not enabled or not running or paused or flagged_player != 0:
		return {"flagged": flagged_player, "active": active_player}
	if active_player not in [1, 2]:
		return {"flagged": 0, "active": 0}
	var next := maxf(0.0, float(remaining_seconds.get(active_player, 0.0)) - maxf(0.0, delta))
	remaining_seconds[active_player] = next
	if next <= 0.0:
		flagged_player = active_player
		running = false
	return {"flagged": flagged_player, "active": active_player, "remaining": next}

func formatted_time(player: int) -> String:
	if not enabled:
		return "--:--"
	var total := maxi(0, int(ceil(float(remaining_seconds.get(player, 0.0)))))
	var hours := total / 3600
	var mins := (total % 3600) / 60
	var secs := total % 60
	if hours > 0:
		return "%d:%02d:%02d" % [hours, mins, secs]
	return "%02d:%02d" % [mins, secs]

func snapshot() -> Dictionary:
	return {
		"enabled": enabled,
		"running": running,
		"paused": paused,
		"active_player": active_player,
		"remaining_seconds": remaining_seconds.duplicate(),
		"initial_seconds": initial_seconds,
		"increment_seconds": increment_seconds,
		"flagged_player": flagged_player,
	}

func restore(snap: Dictionary) -> void:
	if not snap is Dictionary or snap.is_empty():
		return
	enabled = bool(snap.get("enabled", false))
	running = bool(snap.get("running", false))
	paused = bool(snap.get("paused", false))
	active_player = int(snap.get("active_player", 0))
	initial_seconds = float(snap.get("initial_seconds", 1800.0))
	increment_seconds = float(snap.get("increment_seconds", 0.0))
	flagged_player = int(snap.get("flagged_player", 0))
	var rem: Variant = snap.get("remaining_seconds", {})
	remaining_seconds = {
		1: float(rem.get(1, rem.get("1", initial_seconds))) if rem is Dictionary else initial_seconds,
		2: float(rem.get(2, rem.get("2", initial_seconds))) if rem is Dictionary else initial_seconds,
	}
