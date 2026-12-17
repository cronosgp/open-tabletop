extends RefCounted
## Tracks the guest's last authoritative host endpoint for non-destructive mid-match reconnect.

var target: Dictionary = {}
var dismissed := false

func record_attempt(address: String, port: int, saved_army_mode: bool, connection_info: Dictionary = {}) -> void:
	var clean_address := address.strip_edges()
	if clean_address.is_empty():
		return
	target = {
		"address": clean_address,
		"port": port,
		"saved_army_mode": saved_army_mode,
		"connection_mode": "direct",
		"had_snapshot": false,
		"submitted_army": {},
		"submitted_army_declaration": {},
	}
	for key: Variant in connection_info:
		target[str(key)] = connection_info[key]
	dismissed = false

func mark_snapshot_received(submitted_army: Dictionary = {}, submitted_army_declaration: Dictionary = {}) -> void:
	if target.is_empty():
		return
	target.had_snapshot = true
	if not submitted_army.is_empty():
		target.submitted_army = submitted_army.duplicate(true)
	if not submitted_army_declaration.is_empty():
		target.submitted_army_declaration = submitted_army_declaration.duplicate(true)

func snapshot_target() -> Dictionary:
	return target.duplicate(true)

func restore_target(saved_target: Dictionary) -> void:
	target = saved_target.duplicate(true)
	dismissed = false

func has_target() -> bool:
	return not target.is_empty() and bool(target.get("had_snapshot", false)) and not dismissed

func endpoint_label() -> String:
	if target.is_empty():
		return ""
	if str(target.get("connection_mode", "direct")) == "noray":
		var room := str(target.get("host_oid", target.get("room_oid", "")))
		var server := str(target.get("noray_host", target.get("address", "")))
		return "Online room %s via %s:%d" % [room, server, int(target.get("noray_port", 8890))]
	return "%s:%d" % [str(target.get("address", "127.0.0.1")), int(target.get("port", 24560))]

func dismiss() -> void:
	dismissed = true

func clear() -> void:
	target.clear()
	dismissed = false
