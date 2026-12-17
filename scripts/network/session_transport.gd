extends Node
## ENet adapter for the one-player-hosted match transport.
## Match rules and seat authorization remain in the match/session layer.
signal peer_connected(peer_id: int)
signal peer_disconnected(peer_id: int)
signal connected_to_server
signal connection_failed
signal server_disconnected

var api: MultiplayerAPI

func bind(multiplayer_api: MultiplayerAPI) -> void:
	if api == multiplayer_api: return
	_unbind()
	api = multiplayer_api
	api.peer_connected.connect(_on_peer_connected)
	api.peer_disconnected.connect(_on_peer_disconnected)
	api.connected_to_server.connect(_on_connected_to_server)
	api.connection_failed.connect(_on_connection_failed)
	api.server_disconnected.connect(_on_server_disconnected)

func start_host(port: int, max_clients: int) -> String:
	if api == null: return "Multiplayer transport is not bound."
	var peer := ENetMultiplayerPeer.new()
	var error := peer.create_server(port, max_clients)
	if error != OK: return "Cannot host: " + error_string(error)
	api.multiplayer_peer = peer
	return ""

func start_client(address: String, port: int) -> String:
	if api == null: return "Multiplayer transport is not bound."
	var peer := ENetMultiplayerPeer.new()
	var error := peer.create_client(address, port)
	if error != OK: return "Cannot join: " + error_string(error)
	api.multiplayer_peer = peer
	return ""

## Direct/relay client bounded to the UDP local port registered with Noray.
func start_client_bound(address: String, port: int, local_port: int = 0) -> String:
	if api == null: return "Multiplayer transport is not bound."
	var peer := ENetMultiplayerPeer.new()
	var error := peer.create_client(address, port, 0, 0, 0, local_port)
	if error != OK: return "Cannot join: " + error_string(error)
	api.multiplayer_peer = peer
	return ""

## Punch a UDP handshake packet through the active ENet endpoint without
## restarting the bound host server or client connection.
func send_punch_packet(address: String, port: int, payload: PackedByteArray) -> Error:
	if api == null:
		return ERR_UNCONFIGURED
	var peer: MultiplayerPeer = api.multiplayer_peer
	if not peer is ENetMultiplayerPeer:
		return ERR_UNCONFIGURED
	var enet_peer: ENetMultiplayerPeer = peer
	if enet_peer.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED:
		return ERR_CONNECTION_ERROR
	var connection: ENetConnection = enet_peer.host
	if connection == null:
		return ERR_UNCONFIGURED
	connection.socket_send(address, port, payload)
	return OK

func reset() -> void:
	if api != null: api.multiplayer_peer = OfflineMultiplayerPeer.new()

func disconnect_peer(peer_id: int) -> void:
	if api != null: api.multiplayer_peer.disconnect_peer(peer_id)

func current_peer() -> MultiplayerPeer:
	return api.multiplayer_peer if api != null else null

func has_peer(peer_id: int) -> bool:
	return api != null and peer_id in api.get_peers()

func has_any_peer() -> bool:
	return api != null and not api.get_peers().is_empty()

func connected() -> bool:
	return api != null and api.multiplayer_peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED

func _unbind() -> void:
	if api == null: return
	if api.peer_connected.is_connected(_on_peer_connected): api.peer_connected.disconnect(_on_peer_connected)
	if api.peer_disconnected.is_connected(_on_peer_disconnected): api.peer_disconnected.disconnect(_on_peer_disconnected)
	if api.connected_to_server.is_connected(_on_connected_to_server): api.connected_to_server.disconnect(_on_connected_to_server)
	if api.connection_failed.is_connected(_on_connection_failed): api.connection_failed.disconnect(_on_connection_failed)
	if api.server_disconnected.is_connected(_on_server_disconnected): api.server_disconnected.disconnect(_on_server_disconnected)

func _on_peer_connected(peer_id: int) -> void:
	var peer := current_peer()
	if peer is ENetMultiplayerPeer and api != null and (api.is_server() or peer_id == 1):
		var packet_peer := (peer as ENetMultiplayerPeer).get_peer(peer_id)
		if packet_peer != null:
			# Prevent spurious ENet drops on low-RTT localhost/LAN during heavy 40-model snapshot/UI frames.
			packet_peer.set_timeout(32, 15000, 30000)
	peer_connected.emit(peer_id)

func _on_peer_disconnected(peer_id: int) -> void:
	peer_disconnected.emit(peer_id)

func _on_connected_to_server() -> void:
	connected_to_server.emit()

func _on_connection_failed() -> void:
	connection_failed.emit()

func _on_server_disconnected() -> void:
	server_disconnected.emit()
