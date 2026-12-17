extends RefCounted
## Stateless UDP packet handshake compatible with netfox.noray's "$rwx" status
## exchange. Guest punches with a PacketPeerUDP before binding ENet to the same
## local port; Host punches through its active ENetConnection.socket_send.

const PACKET_MAX_BYTES := 64

static func encode_status(did_read: bool, did_write: bool, did_handshake: bool) -> PackedByteArray:
	var text := "$" + ("r" if did_read else "-") + ("w" if did_write else "-") + ("x" if did_handshake else "-")
	return text.to_ascii_buffer()

static func decode_status(packet: PackedByteArray) -> Dictionary:
	if packet.size() <= 0 or packet.size() > PACKET_MAX_BYTES:
		return {"did_read": false, "did_write": false, "did_handshake": false, "valid": false}
	var text := packet.get_string_from_ascii()
	if not text.begins_with("$"):
		return {"did_read": false, "did_write": false, "did_handshake": false, "valid": false}
	return {
		"did_read": text.contains("r"),
		"did_write": text.contains("w"),
		"did_handshake": text.contains("x"),
		"valid": true,
	}

static func ack_packet() -> PackedByteArray:
	return encode_status(true, true, true)

static func _is_cancelled(cancel_check: Callable) -> bool:
	if not cancel_check.is_valid():
		return false
	var value: Variant = cancel_check.call()
	return value is bool and bool(value)

func over_packet_peer(peer: PacketPeerUDP, timeout: float = 8.0, frequency: float = 0.1, cancel_check: Callable = Callable()) -> int:
	if peer == null:
		return ERR_INVALID_PARAMETER
	var result := ERR_TIMEOUT
	var did_read := false
	var did_write := true
	var did_handshake := false
	var elapsed := 0.0
	var step_seconds := maxf(frequency, 0.01)
	var loop: MainLoop = Engine.get_main_loop()
	var tree: SceneTree = null
	if loop is SceneTree:
		var scene_tree: SceneTree = loop
		tree = scene_tree
	while elapsed < timeout:
		if _is_cancelled(cancel_check):
			return ERR_CONNECTION_ERROR
		while peer.get_available_packet_count() > 0:
			var packet := peer.get_packet()
			var incoming := decode_status(packet)
			if bool(incoming.get("valid", false)):
				did_read = true
				if bool(incoming.get("did_read", false)):
					did_handshake = true
				if bool(incoming.get("did_handshake", false)) and did_handshake:
					result = OK
					elapsed = timeout
					break
		peer.put_packet(encode_status(did_read, did_write, did_handshake))
		if result == OK:
			break
		if tree != null:
			await tree.create_timer(step_seconds).timeout
		else:
			OS.delay_msec(int(step_seconds * 1000.0))
		elapsed += step_seconds
	if result != OK and did_read and did_write and not did_handshake:
		result = ERR_BUSY
	return result

func over_enet(connection: ENetConnection, address: String, port: int, timeout: float = 8.0, frequency: float = 0.1, cancel_check: Callable = Callable()) -> int:
	if connection == null or address.is_empty() or port < 1 or port > 65535:
		return ERR_INVALID_PARAMETER
	var ack := ack_packet()
	var elapsed := 0.0
	var step_seconds := maxf(frequency, 0.01)
	var loop: MainLoop = Engine.get_main_loop()
	var tree: SceneTree = null
	if loop is SceneTree:
		var scene_tree: SceneTree = loop
		tree = scene_tree
	while elapsed < timeout:
		if _is_cancelled(cancel_check):
			return ERR_CONNECTION_ERROR
		connection.socket_send(address, port, ack)
		if tree != null:
			await tree.create_timer(step_seconds).timeout
		else:
			OS.delay_msec(int(step_seconds * 1000.0))
		elapsed += step_seconds
	return OK

func over_enet_peer(peer: ENetMultiplayerPeer, address: String, port: int, timeout: float = 8.0, frequency: float = 0.1, cancel_check: Callable = Callable()) -> int:
	if peer == null:
		return ERR_INVALID_PARAMETER
	if peer.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED:
		return ERR_CONNECTION_ERROR
	var host_connection: ENetConnection = peer.host
	if host_connection == null:
		return ERR_UNCONFIGURED
	return await over_enet(host_connection, address, port, timeout, frequency, cancel_check)
