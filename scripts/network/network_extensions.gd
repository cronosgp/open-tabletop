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

const RpcProtocol = preload("res://scripts/network/rpc_protocol.gd")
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

func _ready() -> void:
	lan_discovery = LanDiscovery.new()
	lan_discovery.name = "LanDiscovery"
	add_child(lan_discovery)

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
		if host.has_method("receive_feedback"):
			host.receive_feedback.rpc_id(sender, str(inner.get("error", "Command failed.")))
		return
	if not bool(res.get("replayed", false)) and host.has_method("_commit_and_sync"):
		host._commit_and_sync(str(inner.get("message", "")))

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
