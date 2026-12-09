extends RefCounted
## Versioned RPC endpoint manifest & capability negotiation for M11-B.

const PROTOCOL_VERSION := 2
const MIN_COMPATIBLE_VERSION := 1

const CAPABILITIES: Array[String] = [
	"command-envelope-v1",
	"idempotency-v1",
	"spectator-seat-v1",
	"chess-clock-v1",
	"social-chat-ping-v1",
	"lan-discovery-v1",
]

static func local_manifest() -> Dictionary:
	return {
		"protocol_version": PROTOCOL_VERSION,
		"min_version": MIN_COMPATIBLE_VERSION,
		"endpoints": {
			"command_envelope": "NetworkExtensions/request_command_envelope",
			"spectator_join": "NetworkExtensions/request_spectator_seat",
			"social_event": "NetworkExtensions/request_social_event",
		},
		"capabilities": CAPABILITIES.duplicate(),
	}

static func negotiate(host_manifest: Dictionary, peer_manifest: Dictionary) -> Dictionary:
	if not host_manifest is Dictionary or not peer_manifest is Dictionary:
		return {"ok": false, "version": 0, "capabilities": [], "error": "Invalid RPC manifest format."}
	var host_ver := int(host_manifest.get("protocol_version", 0))
	var host_min := int(host_manifest.get("min_version", host_ver))
	var peer_ver := int(peer_manifest.get("protocol_version", 0))
	var peer_min := int(peer_manifest.get("min_version", peer_ver))
	if host_ver <= 0 or peer_ver <= 0:
		return {"ok": false, "version": 0, "capabilities": [], "error": "Missing RPC protocol version."}
	var low := maxi(host_min, peer_min)
	var high := mini(host_ver, peer_ver)
	if low > high:
		return {
			"ok": false,
			"version": 0,
			"capabilities": [],
			"error": "Incompatible RPC protocol version (host %d..%d vs peer %d..%d)." % [host_min, host_ver, peer_min, peer_ver],
		}
	var host_caps: Array = host_manifest.get("capabilities", [])
	var peer_caps: Array = peer_manifest.get("capabilities", [])
	var common: Array[String] = []
	for cap_var: Variant in host_caps:
		var cap := str(cap_var)
		if cap in peer_caps and cap not in common:
			common.append(cap)
	return {
		"ok": true,
		"version": high,
		"capabilities": common,
		"error": "",
	}
