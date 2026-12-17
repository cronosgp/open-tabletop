extends RefCounted
## Shared command envelope with validation and bounded idempotency replay ledger (M11-B).

const ENVELOPE_VERSION := 1
const MAX_TOKENS := 256

var _ledger: Dictionary = {}
var _order: Array[String] = []

static var _seq := 0

static func create(seat: int, expected_revision: int, command: Dictionary, token: String = "") -> Dictionary:
	_seq += 1
	var tok := token.strip_edges()
	if tok.is_empty():
		tok = "cmd-%d-%d-%d" % [seat, Time.get_ticks_msec(), _seq]
	return {
		"envelope_version": ENVELOPE_VERSION,
		"seat": seat,
		"expected_revision": expected_revision,
		"token": tok,
		"sent_at_msec": Time.get_ticks_msec(),
		"command": command.duplicate(true),
	}

static func validate(envelope: Variant) -> String:
	if not envelope is Dictionary:
		return "Command envelope must be a Dictionary."
	var env: Dictionary = envelope
	if int(env.get("envelope_version", 0)) != ENVELOPE_VERSION:
		return "Unsupported command envelope version."
	var seat := int(env.get("seat", -1))
	if seat not in [1, 2]:
		return "Command envelope requires seat 1 or 2."
	var token := str(env.get("token", "")).strip_edges()
	if token.is_empty() or token.length() > 96:
		return "Command envelope requires a non-empty idempotency token (<= 96 chars)."
	if int(env.get("expected_revision", -2)) < -1:
		return "Command envelope has invalid expected_revision."
	var cmd_value: Variant = env.get("command", null)
	if not cmd_value is Dictionary:
		return "Command envelope requires a command dictionary with kind."
	var cmd: Dictionary = cmd_value
	if str(cmd.get("kind", "")).strip_edges().is_empty():
		return "Command envelope requires a command dictionary with kind."
	return ""

func clear() -> void:
	_ledger.clear()
	_order.clear()

func size() -> int:
	return _order.size()

func has_token(seat: int, token: String) -> bool:
	return _ledger.has("%d:%s" % [seat, token.strip_edges()])

func admit_or_replay(envelope: Dictionary, executor: Callable) -> Dictionary:
	var err := validate(envelope)
	if not err.is_empty():
		return {"ok": false, "replayed": false, "error": err, "result": {}}
	var key := "%d:%s" % [int(envelope.seat), str(envelope.token).strip_edges()]
	if _ledger.has(key):
		var cached_value: Variant = _ledger[key]
		var cached: Dictionary = cached_value if cached_value is Dictionary else {}
		return {
			"ok": true,
			"replayed": true,
			"error": "",
			"result": cached.duplicate(true),
		}
	var outcome: Variant = executor.call(envelope)
	var result: Dictionary = {"ok": false, "error": "Command executor returned invalid result."}
	if outcome is Dictionary:
		var outcome_dict: Dictionary = outcome
		result = outcome_dict.duplicate(true)
	_ledger[key] = result.duplicate(true)
	_order.append(key)
	while _order.size() > MAX_TOKENS:
		var oldest := str(_order.pop_front())
		_ledger.erase(oldest)
	return {
		"ok": true,
		"replayed": false,
		"error": "",
		"result": result,
	}
