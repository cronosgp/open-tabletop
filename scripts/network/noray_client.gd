extends Node
## Self-contained MIT-style client for the netfox.noray rendezvous protocol.
## Control traffic is newline-delimited commands over StreamPeerTCP; UDP
## remote-port registration sends the PID to Noray's UDP registrar.
##
## Noray is only a rendezvous/relay service. No rules, saves or assets are
## sent to it; match authority stays on the host desktop.

signal registered(oid: String, pid: String)
signal remote_registered(local_port: int)
signal nat_connect_received(address: String, port: int)
signal relay_connect_received(address: String, port: int)
signal status_changed(state: String, detail: String)
signal failed(reason: String)

const DEFAULT_PORT := 8890
const DEFAULT_REGISTRAR_PORT := 8809
const REGISTER_TIMEOUT := 8.0
const NAT_PUNCH_TIMEOUT := 5.0
const RELAY_TIMEOUT := 8.0
const REGISTER_INTERVAL := 0.1

enum State {
	IDLE,
	CONNECTING,
	CONNECTED,
	REGISTERING_HOST,
	REGISTERED,
	REGISTERING_REMOTE,
	REMOTE_REGISTERED,
	WAITING_CONNECT,
	FAILED,
}

var state: int = State.IDLE
var state_name := "idle"
var noray_host := ""
var noray_port := DEFAULT_PORT
var registrar_port := DEFAULT_REGISTRAR_PORT
var resolved_address := ""
var oid := ""
var pid := ""
var local_port := 0

var _peer: StreamPeerTCP = null
var _strbuf := ""
var _deadline_msec := 0
var _udp_register: PacketPeerUDP = null
var _register_accum := 0.0
var _register_waiting := false
var _registering_host := false
var _pending_command := ""
var _pending_deadline_msec := 0
var _disconnecting := false

static func validate_host(host: String) -> String:
	var clean := host.strip_edges()
	if clean.is_empty():
		return "Noray server host is required."
	if clean.contains(" ") or clean.contains("/") or clean.contains(":"):
		return "Enter the Noray server as host or host:port."
	if clean.is_valid_ip_address():
		return ""
	for character: String in clean:
		var code := character.unicode_at(0)
		var allowed := (code >= 48 and code <= 57) or (code >= 65 and code <= 90) or (code >= 97 and code <= 122) or code == 45 or code == 46 or code == 95
		if not allowed:
			return "Noray server host contains unsupported characters."
	if clean.begins_with("-") or clean.ends_with("-") or clean.contains(".."):
		return "Noray server hostname is invalid."
	return ""

static func parse_server_address(text: String, default_port: int = DEFAULT_PORT) -> Dictionary:
	var clean := text.strip_edges()
	if clean.is_empty():
		return {"address": "", "port": default_port, "error": "Noray server address is required."}
	var address := clean
	var port := default_port
	var colon := clean.rfind(":")
	if colon >= 0 and clean.count(":") == 1:
		address = clean.substr(0, colon).strip_edges()
		var port_text := clean.substr(colon + 1).strip_edges()
		if not port_text.is_valid_int():
			return {"address": address, "port": default_port, "error": "Noray server port must be a number."}
		port = int(port_text)
	if port < 1 or port > 65535:
		return {"address": address, "port": default_port, "error": "Noray server port must be between 1 and 65535."}
	var host_error := validate_host(address)
	if not host_error.is_empty():
		return {"address": address, "port": port, "error": host_error}
	return {"address": address, "port": port, "error": ""}

func connect_to_host(next_host: String, next_port: int = DEFAULT_PORT) -> String:
	disconnect_from_host()
	var host_error := validate_host(next_host)
	if not host_error.is_empty():
		_report_failed(host_error)
		return host_error
	if next_port < 1 or next_port > 65535:
		var port_error := "Noray server port must be between 1 and 65535."
		_report_failed(port_error)
		return port_error
	var resolved := IP.resolve_hostname(next_host.strip_edges(), IP.TYPE_IPV4)
	if resolved.is_empty() or resolved == "0.0.0.0":
		var resolve_error := "Could not resolve Noray server '%s'." % next_host.strip_edges()
		_report_failed(resolve_error)
		return resolve_error
	reset_transport_state()
	noray_host = next_host.strip_edges()
	noray_port = next_port
	resolved_address = resolved
	_peer = StreamPeerTCP.new()
	var error := _peer.connect_to_host(resolved, noray_port)
	if error != OK:
		var connect_error := "Cannot reach Noray server at %s:%d (%s)." % [noray_host, noray_port, error_string(error)]
		_report_failed(connect_error)
		return connect_error
	_peer.set_no_delay(true)
	_set_state(State.CONNECTING, "connecting", "Connecting to Noray at %s:%d…" % [noray_host, noray_port])
	_deadline_msec = Time.get_ticks_msec() + int(REGISTER_TIMEOUT * 1000.0)
	return ""

func register_host() -> String:
	if not _tcp_connected():
		return _not_connected_error()
	_registering_host = true
	oid = ""
	pid = ""
	_set_state(State.REGISTERING_HOST, "registering_host", "Registering host with Noray…")
	_deadline_msec = Time.get_ticks_msec() + int(REGISTER_TIMEOUT * 1000.0)
	return _put_command("register-host", "")

func register_remote(requested_local_port: int = 0) -> String:
	if not _tcp_connected():
		return _not_connected_error()
	if pid.is_empty():
		return "Register the host with Noray before registering the UDP port."
	if requested_local_port < 0 or requested_local_port > 65535:
		return "UDP port must be between 0 and 65535."
	_close_udp_registration()
	_udp_register = PacketPeerUDP.new()
	var bind_error := _udp_register.bind(requested_local_port)
	if bind_error != OK:
		_udp_register = null
		var bind_message := "Cannot bind local UDP port %d for Noray registration (%s)." % [requested_local_port, error_string(bind_error)]
		_report_failed(bind_message)
		return bind_message
	_udp_register.set_dest_address(resolved_address, registrar_port)
	_register_accum = 0.0
	_register_waiting = true
	_set_state(State.REGISTERING_REMOTE, "registering_remote", "Registering UDP port with Noray…")
	_deadline_msec = Time.get_ticks_msec() + int(REGISTER_TIMEOUT * 1000.0)
	return ""

func connect_nat(target_oid: String) -> String:
	if not _tcp_connected():
		return _not_connected_error()
	var clean_oid := target_oid.strip_edges()
	if clean_oid.is_empty():
		return "Room code is required."
	_pending_command = "connect"
	_pending_deadline_msec = Time.get_ticks_msec() + int(NAT_PUNCH_TIMEOUT * 1000.0)
	_set_state(State.WAITING_CONNECT, "connecting_nat", "Requesting direct P2P address for room %s…" % clean_oid)
	return _put_command("connect", clean_oid)

func connect_relay(target_oid: String) -> String:
	if not _tcp_connected():
		return _not_connected_error()
	var clean_oid := target_oid.strip_edges()
	if clean_oid.is_empty():
		return "Room code is required."
	_pending_command = "connect-relay"
	_pending_deadline_msec = Time.get_ticks_msec() + int(RELAY_TIMEOUT * 1000.0)
	_set_state(State.WAITING_CONNECT, "connecting_relay", "Requesting UDP relay for room %s…" % clean_oid)
	return _put_command("connect-relay", clean_oid)

func cancel() -> void:
	_close_udp_registration()
	_close_tcp()
	_registering_host = false
	_pending_command = ""
	_set_state(State.IDLE, "cancelled", "Online connection cancelled.")

func disconnect_from_host() -> void:
	_close_udp_registration()
	_close_tcp()
	_registering_host = false
	_pending_command = ""
	if not _disconnecting:
		_set_state(State.IDLE, "disconnected", "")

func is_connected_to_host() -> bool:
	return _tcp_connected()

func _not_connected_error() -> String:
	var message := "Not connected to a Noray server."
	failed.emit(message)
	return message

func _report_failed(reason: String) -> void:
	_close_udp_registration()
	_close_tcp()
	_registering_host = false
	_pending_command = ""
	_set_state(State.FAILED, "failed", reason)
	failed.emit(reason)

func _set_state(next_state: int, next_name: String, detail: String) -> void:
	state = next_state
	state_name = next_name
	status_changed.emit(next_name, detail)

func _tcp_connected() -> bool:
	return _peer != null and _peer.get_status() == StreamPeerTCP.STATUS_CONNECTED

func _put_command(command: String, data: String) -> String:
	if _peer == null:
		return _not_connected_error()
	var line := command if data.is_empty() else "%s %s" % [command, data]
	var error := _peer.put_data((line + "\n").to_utf8_buffer())
	if error != OK:
		var message := "Could not send Noray command '%s' (%s)." % [command, error_string(error)]
		_report_failed(message)
		return message
	return ""

func _close_udp_registration() -> void:
	_register_waiting = false
	if _udp_register != null:
		_udp_register.close()
		_udp_register = null

func _close_tcp() -> void:
	if _peer != null:
		_peer.disconnect_from_host()
		_peer = null
	_strbuf = ""
	registering_cleanup()

func registering_cleanup() -> void:
	_registering_host = false

func reset_transport_state() -> void:
	_close_udp_registration()
	if _peer != null:
		_peer.disconnect_from_host()
		_peer = null
	_strbuf = ""
	oid = ""
	pid = ""
	local_port = 0
	_registering_host = false
	_pending_command = ""

func _process(delta: float) -> void:
	if state == State.IDLE or state == State.FAILED:
		return
	var now := Time.get_ticks_msec()
	if state == State.CONNECTING:
		_poll_tcp_connect(now)
		return
	if not _tcp_connected():
		if _peer != null and _peer.get_status() == StreamPeerTCP.STATUS_ERROR:
			_report_failed("Noray server connection failed at %s:%d." % [noray_host, noray_port])
		return
	_poll_tcp_commands()
	if not _tcp_connected():
		return
	_poll_udp_registration(delta, now)
	if _registering_host and now >= _deadline_msec:
		_report_failed("Timed out waiting for Noray host registration.")
		return
	if not _pending_command.is_empty() and now >= _pending_deadline_msec:
		var command_name := _pending_command
		_pending_command = ""
		_report_failed("Timed out waiting for Noray response to '%s'." % command_name)

func _poll_tcp_connect(now: int) -> void:
	if _peer == null:
		return
	_peer.poll()
	var status := _peer.get_status()
	if status == StreamPeerTCP.STATUS_CONNECTED:
		_set_state(State.CONNECTED, "connected", "Connected to Noray at %s:%d." % [noray_host, noray_port])
		register_host()
		return
	if status == StreamPeerTCP.STATUS_ERROR or now >= _deadline_msec:
		_report_failed("Could not reach Noray server at %s:%d." % [noray_host, noray_port])

func _poll_tcp_commands() -> void:
	_peer.poll()
	var available := _peer.get_available_bytes()
	if available <= 0:
		return
	var data_value: Variant = _peer.get_utf8_string(available)
	var chunk := str(data_value)
	if chunk.is_empty():
		return
	_strbuf += chunk
	var newline_index := _strbuf.find("\n")
	while newline_index >= 0:
		var line := _strbuf.substr(0, newline_index).strip_edges()
		_strbuf = _strbuf.substr(newline_index + 1)
		if not line.is_empty():
			_handle_line(line)
		if not _tcp_connected():
			return
		newline_index = _strbuf.find("\n")

func _handle_line(line: String) -> void:
	var command := line
	var data := ""
	var space_index := line.find(" ")
	if space_index >= 0:
		command = line.substr(0, space_index)
		data = line.substr(space_index + 1).strip_edges()
	match command:
		"set-oid":
			oid = data
			_maybe_emit_registered()
		"set-pid":
			pid = data
			_maybe_emit_registered()
		"connect":
			_handle_connect_command(data)
		"connect-relay":
			_handle_relay_command(data)
		_:
			status_changed.emit("noray_message", "%s %s" % [command, data])

func _maybe_emit_registered() -> void:
	if oid.is_empty() or pid.is_empty():
		return
	if state != State.REGISTERED:
		_registering_host = false
		_set_state(State.REGISTERED, "registered", "Room code ready: %s" % oid)
		registered.emit(oid, pid)

func _handle_connect_command(data: String) -> void:
	_pending_command = ""
	var colon := data.rfind(":")
	if colon <= 0:
		_report_failed("Noray rejected the room connection: %s" % data)
		return
	var address := data.substr(0, colon).strip_edges()
	var port_text := data.substr(colon + 1).strip_edges()
	if not port_text.is_valid_int():
		_report_failed("Noray returned an invalid NAT address: %s" % data)
		return
	var port := int(port_text)
	if validate_host(address) != "" or port < 1 or port > 65535:
		_report_failed("Noray returned an invalid NAT address: %s" % data)
		return
	_set_state(State.WAITING_CONNECT, "nat_ready", "Direct address received: %s:%d" % [address, port])
	nat_connect_received.emit(address, port)

func _handle_relay_command(data: String) -> void:
	_pending_command = ""
	if not data.is_valid_int():
		_report_failed("Noray returned an invalid relay port: %s" % data)
		return
	var port := int(data)
	if port < 1 or port > 65535:
		_report_failed("Noray returned an invalid relay port: %s" % data)
		return
	_set_state(State.WAITING_CONNECT, "relay_ready", "UDP relay ready on port %d" % port)
	relay_connect_received.emit(resolved_address, port)

func _poll_udp_registration(delta: float, now: int) -> void:
	if not _register_waiting or _udp_register == null:
		return
	_register_accum += delta
	while _udp_register.get_available_packet_count() > 0:
		var packet := _udp_register.get_packet()
		var response := packet.get_string_from_utf8()
		if response == "OK":
			local_port = _udp_register.get_local_port()
			_close_udp_registration()
			if state != State.REMOTE_REGISTERED:
				_set_state(State.REMOTE_REGISTERED, "remote_registered", "UDP port %d registered." % local_port)
				remote_registered.emit(local_port)
			return
		_report_failed("Noray rejected UDP port registration: %s" % response)
		return
	if now >= _deadline_msec:
		_report_failed("Timed out registering UDP port with Noray.")
		return
	if _register_accum >= REGISTER_INTERVAL:
		_register_accum = 0.0
		var packet := pid.to_utf8_buffer()
		_udp_register.put_packet(packet)
