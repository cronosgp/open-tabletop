extends Node
## UDP broadcast LAN host beacon advertiser and listener (M11-A).

signal hosts_changed(hosts: Array[Dictionary])

const DISCOVERY_PORT := 24562
const MAGIC := "OPENTABLETOP_LAN_V1"
const BEACON_INTERVAL_SEC := 1.5
const STALE_TTL_MSEC := 5000

var _broadcaster: PacketPeerUDP
var _listener: PacketPeerUDP
var _advertising := false
var _listening := false
var _beacon_info: Dictionary = {}
var _beacon_accum := 0.0
var _discovered: Dictionary = {}

static func encode_beacon(info: Dictionary) -> PackedByteArray:
	var payload := {
		"magic": MAGIC,
		"protocol_version": int(info.get("protocol_version", 2)),
		"port": clampi(int(info.get("port", 24560)), 1024, 65535),
		"host_name": str(info.get("host_name", "OpenTabletop Host")).strip_edges().substr(0, 48),
		"mission": str(info.get("mission", "Chapter Approved")).strip_edges().substr(0, 64),
		"players": clampi(int(info.get("players", 1)), 1, 2),
		"spectators": maxi(0, int(info.get("spectators", 0))),
		"allow_spectators": bool(info.get("allow_spectators", true)),
	}
	return JSON.stringify(payload).to_utf8_buffer()

static func decode_beacon(packet: PackedByteArray) -> Dictionary:
	if packet.is_empty() or packet.size() > 1024:
		return {}
	var parsed: Variant = JSON.parse_string(packet.get_string_from_utf8())
	if not parsed is Dictionary:
		return {}
	var data: Dictionary = parsed
	if str(data.get("magic", "")) != MAGIC:
		return {}
	var port := int(data.get("port", 0))
	if port < 1024 or port > 65535:
		return {}
	return {
		"protocol_version": int(data.get("protocol_version", 1)),
		"port": port,
		"host_name": str(data.get("host_name", "Host")),
		"mission": str(data.get("mission", "Match")),
		"players": clampi(int(data.get("players", 1)), 1, 2),
		"spectators": maxi(0, int(data.get("spectators", 0))),
		"allow_spectators": bool(data.get("allow_spectators", true)),
	}

func _process(delta: float) -> void:
	if _advertising:
		_beacon_accum += delta
		if _beacon_accum >= BEACON_INTERVAL_SEC:
			_beacon_accum = 0.0
			send_beacon_once()
	if _listening:
		poll()

func start_advertising(info: Dictionary) -> Error:
	stop_advertising()
	_beacon_info = info.duplicate(true)
	_broadcaster = PacketPeerUDP.new()
	_broadcaster.set_broadcast_enabled(true)
	var err := _broadcaster.set_dest_address("255.255.255.255", DISCOVERY_PORT)
	if err != OK:
		_broadcaster.close()
		_broadcaster = null
		return err
	_advertising = true
	_beacon_accum = 0.0
	return send_beacon_once()

func update_advertised_info(info: Dictionary) -> void:
	_beacon_info = info.duplicate(true)

func send_beacon_once() -> Error:
	if _broadcaster == null:
		return ERR_UNCONFIGURED
	return _broadcaster.put_packet(encode_beacon(_beacon_info))

func stop_advertising() -> void:
	_advertising = false
	if _broadcaster != null:
		_broadcaster.close()
		_broadcaster = null

func start_listening(port: int = DISCOVERY_PORT) -> Error:
	stop_listening()
	_listener = PacketPeerUDP.new()
	var err := _listener.bind(port, "*")
	if err != OK:
		_listener.close()
		_listener = null
		return err
	_listening = true
	return OK

func stop_listening() -> void:
	_listening = false
	if _listener != null:
		_listener.close()
		_listener = null

func poll(now_msec: int = -1) -> Array[Dictionary]:
	var now := Time.get_ticks_msec() if now_msec < 0 else now_msec
	var changed := false
	if _listener != null:
		while _listener.get_available_packet_count() > 0:
			var pkt := _listener.get_packet()
			var src_ip := _listener.get_packet_ip()
			var decoded := decode_beacon(pkt)
			if not decoded.is_empty():
				decoded["address"] = "127.0.0.1" if src_ip.is_empty() else src_ip
				decoded["last_seen_msec"] = now
				var key := "%s:%d" % [str(decoded.address), int(decoded.port)]
				_discovered[key] = decoded
				changed = true
	for key: Variant in _discovered.keys():
		var rec: Dictionary = _discovered[key]
		if now - int(rec.get("last_seen_msec", 0)) > STALE_TTL_MSEC:
			_discovered.erase(key)
			changed = true
	var out := discovered_hosts()
	if changed:
		hosts_changed.emit(out)
	return out

func inject_discovered_for_test(address: String, info: Dictionary, seen_msec: int) -> void:
	var rec := info.duplicate(true)
	rec["address"] = address
	rec["last_seen_msec"] = seen_msec
	_discovered["%s:%d" % [address, int(rec.get("port", 24560))]] = rec

func discovered_hosts() -> Array[Dictionary]:
	var keys := _discovered.keys()
	keys.sort()
	var out: Array[Dictionary] = []
	for k: Variant in keys:
		var entry: Variant = _discovered[k]
		if entry is Dictionary:
			var record: Dictionary = entry
			out.append(record.duplicate(true))
	return out

func _exit_tree() -> void:
	stop_advertising()
	stop_listening()
