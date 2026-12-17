extends Node
## Versioned child RPC endpoint node for M11-A/M11-B (attached as "NetworkExtensions").
## Preserves all legacy root RPC paths while adding command envelopes, idempotency,
## spectator seats, chess clock sync, and social chat/3D board pings.

signal protocol_negotiated(peer_id: int, result: Dictionary)
signal social_chat_received(entry: Dictionary)
signal social_ping_received(ping: Dictionary)
signal social_history_received(messages: Array)
signal spectator_status_changed(admitted: bool, reason: String)
signal chess_clock_synced(snapshot: Dictionary)
signal online_status_changed(state: String, detail: String)
signal online_room_ready(oid: String)
signal online_transport_mode_changed(mode: String)
signal online_failed(reason: String)

const RpcProtocol = preload("res://scripts/network/rpc_protocol.gd")
const NorayClientScript = preload("res://scripts/network/noray_client.gd")
const PacketHandshakeScript = preload("res://scripts/network/packet_handshake.gd")
const CommandEnvelope = preload("res://scripts/network/command_envelope.gd")
const ChessClock = preload("res://scripts/network/chess_clock.gd")
const SocialChannel = preload("res://scripts/network/social_channel.gd")
const LanDiscovery = preload("res://scripts/network/lan_discovery.gd")

var envelope_ledger := CommandEnvelope.new()
var chess_clock := ChessClock.new()
var social_channel := SocialChannel.new()
var lan_discovery: LanDiscovery
var peer_manifests: Dictionary = {}
var spectator_mode := false

var noray_client: Node
var online_active := false
var online_role := ""
var online_room_oid := ""
var online_pending_oid := ""
var online_connected_mode := ""
var online_noray_host := ""
var online_noray_port := 0
var online_local_port := 0
var online_status := "idle"
var online_status_detail := ""
var online_generation := 0
var online_host_punch_duration := 1.5
var online_punch_interval := 0.05
var online_nat_timeout := 5.0
var online_relay_timeout := 8.0

func _ready() -> void:
	lan_discovery = LanDiscovery.new()
	lan_discovery.name = "LanDiscovery"
	add_child(lan_discovery)
	noray_client = NorayClientScript.new()
	noray_client.name = "NorayClient"
	add_child(noray_client)
	noray_client.status_changed.connect(_on_noray_status_changed)
	noray_client.registered.connect(_on_noray_registered)
	noray_client.remote_registered.connect(_on_noray_remote_registered)
	noray_client.nat_connect_received.connect(_on_noray_nat_connect)
	noray_client.relay_connect_received.connect(_on_noray_relay_connect)
	noray_client.failed.connect(_on_noray_failed)

func begin_online_host(server_address: String, server_port: int) -> String:
	cancel_online()
	online_role = "host"
	online_active = true
	online_room_oid = ""
	online_pending_oid = ""
	online_connected_mode = ""
	online_noray_host = server_address
	online_noray_port = server_port
	var error: String = noray_client.connect_to_host(server_address, server_port)
	if not error.is_empty():
		_fail_online(error)
	return error

func begin_online_join(server_address: String, server_port: int, room_oid: String, role: String) -> String:
	var clean_role := role if role in ["player", "spectator"] else "player"
	var clean_oid := room_oid.strip_edges()
	if clean_oid.is_empty():
		var missing_error := "Room code is required."
		online_status = "failed"
		online_status_detail = missing_error
		online_status_changed.emit("failed", missing_error)
		online_failed.emit(missing_error)
		return missing_error
	cancel_online()
	online_role = clean_role
	online_active = true
	online_room_oid = ""
	online_pending_oid = clean_oid
	online_connected_mode = ""
	online_noray_host = server_address
	online_noray_port = server_port
	var error: String = noray_client.connect_to_host(server_address, server_port)
	if not error.is_empty():
		_fail_online(error)
	return error

func cancel_online() -> void:
	online_generation += 1
	if noray_client != null:
		noray_client.cancel()
	online_active = false
	online_role = ""
	online_room_oid = ""
	online_pending_oid = ""
	online_connected_mode = ""
	online_local_port = 0
	online_status = "idle"
	online_status_detail = ""
	online_status_changed.emit("idle", "")

func online_endpoint_mode() -> String:
	return online_connected_mode

func _set_online_status(next_state: String, detail: String) -> void:
	online_status = next_state
	online_status_detail = detail
	online_status_changed.emit(next_state, detail)

func _fail_online(reason: String) -> void:
	online_active = false
	online_connected_mode = ""
	if noray_client != null:
		noray_client.disconnect_from_host()
	_set_online_status("failed", reason)
	online_failed.emit(reason)

func _on_noray_status_changed(state: String, detail: String) -> void:
	if not online_active:
		return
	match state:
		"retrying_relay":
			_set_online_status("retrying_relay", detail)
		"nat_ready", "relay_ready":
			pass
		_:
			if not detail.is_empty():
				_set_online_status(state, detail)

func _on_noray_failed(reason: String) -> void:
	if online_active:
		_fail_online(reason)

func _on_noray_registered(oid: String, _pid: String) -> void:
	if not online_active:
		return
	if online_role == "host":
		online_room_oid = oid
	else:
		online_room_oid = oid
	_set_online_status("registering_remote", "Registering UDP port with Noray…")
	var error: String = noray_client.register_remote(0)
	if not error.is_empty():
		_fail_online(error)

func _on_noray_remote_registered(local_port: int) -> void:
	if not online_active:
		return
	online_local_port = local_port
	var main: Node = get_parent()
	if online_role == "host":
		if main == null or not main.has_method("_start_online_host_transport"):
			_fail_online("Online host transport is unavailable.")
			return
		var host_error: String = str(main.call("_start_online_host_transport", local_port))
		if not host_error.is_empty():
			_fail_online(host_error)
			return
		online_connected_mode = ""
		_set_online_status("room_ready", "Room code ready: %s" % online_room_oid)
		online_room_ready.emit(online_room_oid)
		return
	if online_pending_oid.is_empty():
		_fail_online("Room code is required.")
		return
	_set_online_status("connecting_room", "Connecting via room code…")
	var error: String = noray_client.connect_nat(online_pending_oid)
	if not error.is_empty():
		_fail_online(error)

func _on_noray_nat_connect(address: String, port: int) -> void:
	if not online_active:
		return
	if online_role == "host":
		online_connected_mode = "direct"
		online_transport_mode_changed.emit("direct")
		_set_online_status("punching", "Direct P2P handshake with %s:%d…" % [address, port])
		_punch_host_async(online_generation, address, port)
		return
	_attempt_guest_transport(online_generation, address, port, false)

func _on_noray_relay_connect(address: String, port: int) -> void:
	if not online_active:
		return
	if online_role == "host":
		online_connected_mode = "relay"
		online_transport_mode_changed.emit("relay")
		_set_online_status("punching_relay", "UDP Relay handshake on port %d…" % port)
		_punch_host_async(online_generation, address, port)
		return
	_attempt_guest_transport(online_generation, address, port, true)

func _punch_host_async(punch_generation: int, address: String, port: int, duration: float = -1.0) -> void:
	var main: Node = get_parent()
	if main == null or not is_inside_tree():
		return
	var tree: SceneTree = get_tree()
	if tree == null:
		return
	var total := duration if duration > 0.0 else online_host_punch_duration
	var payload: PackedByteArray = PacketHandshakeScript.ack_packet()
	var elapsed := 0.0
	var interval := maxf(online_punch_interval, 0.01)
	while elapsed < total and punch_generation == online_generation and online_active and online_role == "host":
		if not is_instance_valid(main):
			return
		if main.session_transport != null:
			if main.session_transport.has_any_peer():
				break
			main.session_transport.send_punch_packet(address, port, payload)
		await tree.create_timer(interval).timeout
		elapsed += interval

func _attempt_guest_transport(attempt_generation: int, address: String, port: int, via_relay: bool) -> void:
	if attempt_generation != online_generation or not online_active:
		return
	if via_relay:
		_set_online_status("retrying_relay", "NAT punch failed — retrying via UDP Relay…")
	else:
		_set_online_status("nat_punch", "NAT punch to %s:%d…" % [address, port])
	var udp := PacketPeerUDP.new()
	var bind_error := udp.bind(online_local_port)
	if bind_error != OK:
		udp.close()
		if via_relay:
			_fail_online("Could not bind local UDP port for the relay connection.")
		else:
			_retry_via_relay(attempt_generation)
		return
	udp.set_dest_address(address, port)
	var handshake: RefCounted = PacketHandshakeScript.new()
	var timeout := online_relay_timeout if via_relay else online_nat_timeout
	var cancel_check := func() -> bool: return attempt_generation != online_generation or not online_active
	var result: int = await handshake.over_packet_peer(udp, timeout, 0.05, cancel_check)
	udp.close()
	if attempt_generation != online_generation or not online_active:
		return
	if result == OK or (via_relay and result == ERR_BUSY):
		online_connected_mode = "relay" if via_relay else "direct"
		online_transport_mode_changed.emit(online_connected_mode)
		_start_guest_transport(attempt_generation, address, port, online_connected_mode)
		return
	if via_relay:
		_fail_online("UDP relay connection failed. Use Direct LAN or a VPN if the relay is unavailable.")
		return
	_retry_via_relay(attempt_generation)

func _retry_via_relay(attempt_generation: int) -> void:
	if attempt_generation != online_generation or not online_active:
		return
	online_connected_mode = ""
	_set_online_status("retrying_relay", "NAT punch failed — retrying via UDP Relay…")
	if online_pending_oid.is_empty():
		_fail_online("Room code is required for UDP Relay.")
		return
	var error: String = noray_client.connect_relay(online_pending_oid)
	if not error.is_empty():
		_fail_online(error)

func _start_guest_transport(attempt_generation: int, address: String, port: int, mode: String) -> void:
	if attempt_generation != online_generation or not online_active:
		return
	var main: Node = get_parent()
	if main == null or not main.has_method("_start_online_client_transport"):
		_fail_online("Online client transport is unavailable.")
		return
	var error: String = str(main.call("_start_online_client_transport", address, port, online_local_port, mode))
	if not error.is_empty():
		_fail_online(error)
		return
	_set_online_status("connected_transport", "Connected via %s." % ("UDP Relay" if mode == "relay" else "Direct P2P"))

func reset_match_network_state() -> void:
	envelope_ledger.clear()
	social_channel.clear()
	chess_clock.reset()
	peer_manifests.clear()
	spectator_mode = false

func execute_host_envelope(host: Node, sender_peer: int, envelope: Dictionary) -> Dictionary:
	if not host.match_session.accepts_guest_command(sender_peer):
		return {"ok": false, "replayed": false, "error": "Peer %d is not the admitted Player 2 seat." % sender_peer}
	var outcome := envelope_ledger.admit_or_replay(envelope, func(env: Dictionary) -> Dictionary:
		var cmd: Dictionary = env.command.duplicate(true)
		if not cmd.has("revision"):
			cmd["revision"] = int(env.get("expected_revision", -1))
		return host.MatchCommandService.execute(host.state, 2, cmd, Callable(host, "_d6"))
	)
	return outcome

@rpc("any_peer", "call_remote", "reliable")
func request_protocol_manifest(client_manifest: Dictionary) -> void:
	if not multiplayer.is_server():
		return
	var sender := multiplayer.get_remote_sender_id()
	var res := RpcProtocol.negotiate(RpcProtocol.local_manifest(), client_manifest)
	peer_manifests[sender] = res
	protocol_negotiated.emit(sender, res)
	receive_protocol_manifest.rpc_id(sender, res)

@rpc("authority", "call_remote", "reliable")
func receive_protocol_manifest(result: Dictionary) -> void:
	peer_manifests[1] = result
	protocol_negotiated.emit(1, result)

@rpc("any_peer", "call_remote", "reliable")
func request_command_envelope(envelope: Dictionary) -> void:
	if not multiplayer.is_server():
		return
	var sender := multiplayer.get_remote_sender_id()
	var host := get_parent()
	if host == null:
		return
	var res := execute_host_envelope(host, sender, envelope)
	if not bool(res.get("ok", false)):
		if host.has_method("receive_feedback"):
			host.receive_feedback.rpc_id(sender, str(res.get("error", "Command rejected.")))
		return
	var inner: Dictionary = res.get("result", {})
	if not str(inner.get("error", "")).is_empty():
		if host.has_method("_feedback"):
			host._feedback(2, str(inner.get("error", "Command failed.")))
		elif host.has_method("receive_feedback"):
			host.receive_feedback.rpc_id(sender, str(inner.get("error", "Command failed.")))
		return
	if not bool(res.get("replayed", false)):
		if host.has_method("_present_match_command"):
			host._present_match_command(2, inner)
		elif host.has_method("_commit_and_sync"):
			host._commit_and_sync(str(inner.get("message", "")))
		elif host.has_method("_broadcast"):
			host._broadcast()

@rpc("any_peer", "call_remote", "reliable")
func request_spectator_seat() -> void:
	if not multiplayer.is_server():
		return
	var sender := multiplayer.get_remote_sender_id()
	var host := get_parent()
	if host == null:
		return
	var res: Dictionary = host.match_session.admit_spectator(sender)
	if not bool(res.get("ok", false)):
		receive_spectator_status.rpc_id(sender, false, str(res.get("error", "Spectator seat unavailable.")))
		return
	receive_spectator_status.rpc_id(sender, true, "Admitted as read-only Spectator.")
	if host.has_method("receive_state"):
		host.receive_state.rpc_id(sender, _spectator_snapshot(host))
	if chess_clock.enabled:
		receive_chess_clock.rpc_id(sender, chess_clock.snapshot())
	if not social_channel.messages().is_empty():
		receive_social_history.rpc_id(sender, social_channel.messages())

@rpc("authority", "call_remote", "reliable")
func receive_spectator_status(admitted: bool, reason: String) -> void:
	spectator_mode = admitted
	spectator_status_changed.emit(admitted, reason)

@rpc("authority", "call_remote", "reliable")
func receive_chess_clock(snap: Dictionary) -> void:
	if snap is Dictionary and not snap.is_empty():
		chess_clock.restore(snap)
		chess_clock_synced.emit(snap)

@rpc("authority", "call_remote", "reliable")
func receive_social_history(history: Array) -> void:
	if multiplayer.is_server() or not history is Array:
		return
	social_channel.clear()
	for entry_var: Variant in history:
		if entry_var is Dictionary:
			var entry: Dictionary = entry_var
			social_channel.post_chat(int(entry.get("seat", 1)), str(entry.get("label", "")), str(entry.get("text", "")))
	social_history_received.emit(social_channel.messages())

@rpc("any_peer", "call_remote", "reliable")
func request_social_event(payload: Dictionary) -> void:
	if not multiplayer.is_server():
		return
	var host := get_parent()
	if host == null or not payload is Dictionary:
		return
	var sender := multiplayer.get_remote_sender_id()
	var seat := -1
	if host.match_session.accepts_guest_command(sender):
		seat = 2
	elif host.match_session.is_spectator(sender):
		seat = 0
	else:
		return
	_dispatch_host_social_event(seat, payload)

func post_host_social_event(payload: Dictionary) -> Dictionary:
	if not payload is Dictionary:
		return {"ok": false, "error": "Invalid social payload."}
	return _dispatch_host_social_event(1, payload)

func _dispatch_host_social_event(seat: int, payload: Dictionary) -> Dictionary:
	var kind := str(payload.get("kind", "chat"))
	if kind == "ping":
		var pos_var: Variant = payload.get("pos", Vector3.ZERO)
		var world_pos: Vector3 = pos_var if pos_var is Vector3 else Vector3.ZERO
		var res := social_channel.post_ping(seat, world_pos, str(payload.get("ping_kind", "alert")), str(payload.get("caption", "")))
		if bool(res.get("ok", false)):
			var relay := {"kind": "ping", "ping": res.ping}
			if multiplayer.multiplayer_peer != null and multiplayer.is_server() and not multiplayer.get_peers().is_empty():
				receive_social_event.rpc(relay)
			social_ping_received.emit(res.ping)
		return res
	elif kind == "chat":
		var res := social_channel.post_chat(seat, str(payload.get("label", "")), str(payload.get("text", "")))
		if bool(res.get("ok", false)):
			var relay := {"kind": "chat", "entry": res.entry}
			if multiplayer.multiplayer_peer != null and multiplayer.is_server() and not multiplayer.get_peers().is_empty():
				receive_social_event.rpc(relay)
			social_chat_received.emit(res.entry)
		return res
	return {"ok": false, "error": "Unsupported social event kind."}

@rpc("authority", "call_remote", "reliable")
func receive_social_event(payload: Dictionary) -> void:
	if not payload is Dictionary:
		return
	if str(payload.get("kind", "")) == "ping" and payload.get("ping") is Dictionary:
		var ping: Dictionary = payload.ping
		if not multiplayer.is_server():
			var pos_var: Variant = ping.get("pos", Vector3.ZERO)
			var world_pos: Vector3 = pos_var if pos_var is Vector3 else Vector3.ZERO
			social_channel.post_ping(int(ping.get("seat", 1)), world_pos, str(ping.get("kind", "alert")), str(ping.get("caption", "")))
		social_ping_received.emit(ping)
	elif str(payload.get("kind", "")) == "chat" and payload.get("entry") is Dictionary:
		var entry: Dictionary = payload.entry
		if not multiplayer.is_server():
			social_channel.post_chat(int(entry.get("seat", 1)), str(entry.get("label", "")), str(entry.get("text", "")))
		social_chat_received.emit(entry)

func sync_clock_to_peers(host: Node) -> void:
	if host == null or not chess_clock.enabled:
		return
	if multiplayer.multiplayer_peer == null or not multiplayer.is_server():
		return
	var snap := chess_clock.snapshot()
	if host.guest_id != 0 and host.session_transport.has_peer(host.guest_id):
		receive_chess_clock.rpc_id(host.guest_id, snap)
	for spec_id: int in host.match_session.spectators():
		if host.session_transport.has_peer(spec_id):
			receive_chess_clock.rpc_id(spec_id, snap)

func _spectator_snapshot(host: Node) -> Dictionary:
	var public_snapshot: Dictionary = host.Combat.Mission.public_state(host.state, 0).duplicate()
	if public_snapshot.has("saved_army_setup"):
		public_snapshot.saved_army_setup = public_snapshot.saved_army_setup.duplicate()
		var armies: Dictionary = public_snapshot.saved_army_setup.get("armies", {}).duplicate()
		public_snapshot.saved_army_setup.armies = armies
		for owner: Variant in armies:
			armies[owner] = host._gameplay_roster(armies[owner])
	return public_snapshot

func broadcast_to_spectators(host: Node, _snapshot: Dictionary = {}) -> void:
	if host == null or multiplayer.multiplayer_peer == null or not multiplayer.is_server():
		return
	var spectators: Array[int] = host.match_session.spectators()
	if spectators.is_empty():
		return
	var snap := _spectator_snapshot(host)
	for spec_id: int in spectators:
		if host.session_transport.has_peer(spec_id):
			host.receive_state.rpc_id(spec_id, snap)
