extends RefCounted
## Bounded in-match chat log and expiring 3D board pings (M11-A).

const MAX_MESSAGES := 100
const MAX_MESSAGE_LEN := 280
const MAX_ACTIVE_PINGS := 12
const PING_LIFETIME_SEC := 4.5
const PING_KINDS: Array[String] = ["alert", "target", "move", "defend"]

var _messages: Array[Dictionary] = []
var _pings: Array[Dictionary] = []
var _next_msg_id := 1
var _next_ping_id := 1

func clear() -> void:
	_messages.clear()
	_pings.clear()

func post_chat(sender_seat: int, sender_label: String, text: String) -> Dictionary:
	if sender_seat not in [0, 1, 2]:
		return {"ok": false, "error": "Invalid chat sender seat."}
	var clean := text.strip_edges().replace("\r", " ").replace("\n", " ")
	if clean.is_empty():
		return {"ok": false, "error": "Chat message cannot be empty."}
	if clean.length() > MAX_MESSAGE_LEN:
		clean = clean.substr(0, MAX_MESSAGE_LEN)
	var label := sender_label.strip_edges()
	if label.is_empty():
		label = "Spectator" if sender_seat == 0 else ("Player %d" % sender_seat)
	var entry := {
		"id": _next_msg_id,
		"seat": sender_seat,
		"label": label,
		"text": clean,
		"timestamp_msec": Time.get_ticks_msec(),
	}
	_next_msg_id += 1
	_messages.append(entry)
	while _messages.size() > MAX_MESSAGES:
		_messages.pop_front()
	return {"ok": true, "entry": entry.duplicate()}

func post_ping(sender_seat: int, world_pos: Vector3, kind: String = "alert", caption: String = "") -> Dictionary:
	if sender_seat not in [1, 2]:
		return {"ok": false, "error": "Only active players (seat 1 or 2) can place board pings."}
	var ping_kind := kind if kind in PING_KINDS else ""
	if ping_kind.is_empty():
		return {"ok": false, "error": "Unsupported board ping kind: %s" % kind}
	var ping := {
		"id": _next_ping_id,
		"seat": sender_seat,
		"pos": world_pos,
		"kind": ping_kind,
		"caption": caption.strip_edges().substr(0, 64),
		"remaining": PING_LIFETIME_SEC,
	}
	_next_ping_id += 1
	_pings.append(ping)
	while _pings.size() > MAX_ACTIVE_PINGS:
		_pings.pop_front()
	return {"ok": true, "ping": ping.duplicate()}

func tick_pings(delta: float) -> Array[Dictionary]:
	var dt := maxf(0.0, delta)
	var kept: Array[Dictionary] = []
	for ping: Dictionary in _pings:
		var rem := float(ping.get("remaining", 0.0)) - dt
		if rem > 0.0:
			ping["remaining"] = rem
			kept.append(ping)
	_pings = kept
	return active_pings()

func messages() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for m: Dictionary in _messages:
		out.append(m.duplicate())
	return out

func active_pings() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for p: Dictionary in _pings:
		out.append(p.duplicate())
	return out
