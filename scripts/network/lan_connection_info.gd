extends RefCounted
## Discovers local LAN IPv4 addresses, validates endpoints, and formats direct-host NAT guidance.

const DEFAULT_PORT := 24560
const MIN_PORT := 1024
const MAX_PORT := 65535

static func local_lan_ipv4_addresses() -> Array[String]:
	var private_lan: Array[String] = []
	var other_ipv4: Array[String] = []
	for raw: Variant in IP.get_local_addresses():
		var ip := str(raw).strip_edges()
		if not _is_usable_lan_ipv4(ip):
			continue
		if _is_private_rfc1918(ip):
			if ip not in private_lan: private_lan.append(ip)
		elif ip not in other_ipv4:
			other_ipv4.append(ip)
	var ordered: Array[String] = []
	ordered.append_array(private_lan)
	ordered.append_array(other_ipv4)
	return ordered

static func primary_lan_address() -> String:
	var addresses := local_lan_ipv4_addresses()
	return addresses[0] if not addresses.is_empty() else "127.0.0.1"

static func format_endpoint(address: String, port: int = DEFAULT_PORT) -> String:
	var clean_address := address.strip_edges()
	if clean_address.is_empty(): clean_address = "127.0.0.1"
	if ":" in clean_address and not clean_address.begins_with("["):
		return "[%s]:%d" % [clean_address, port]
	return "%s:%d" % [clean_address, port]

static func validate_port(port: int) -> String:
	if port < MIN_PORT or port > MAX_PORT:
		return "Choose a UDP port between %d and %d." % [MIN_PORT, MAX_PORT]
	return ""

static func validate_host_address(address: String) -> String:
	var clean := address.strip_edges()
	if clean.is_empty():
		return "Enter the host's IP address or hostname."
	if clean.length() > 253:
		return "Host address is too long."
	for ch: String in [" ", "\t", "\n", "\r", "/", "\\"]:
		if ch in clean:
			return "Host address must be an IP or hostname without spaces or slashes."
	return ""

static func parse_address_input(raw: String, fallback_port: int = DEFAULT_PORT) -> Dictionary:
	var clean := raw.strip_edges()
	var address := clean
	var port := fallback_port
	if clean.begins_with("[") and "]" in clean:
		var closing := clean.find("]")
		address = clean.substr(1, closing - 1)
		var suffix := clean.substr(closing + 1)
		if suffix.begins_with(":"):
			var candidate := suffix.substr(1)
			if candidate.is_valid_int():
				port = clampi(int(candidate), MIN_PORT, MAX_PORT)
	elif clean.count(":") == 1:
		var parts := clean.split(":")
		if parts.size() == 2 and parts[1].is_valid_int():
			address = parts[0].strip_edges()
			port = clampi(int(parts[1]), MIN_PORT, MAX_PORT)
	return {"address": address, "port": port}

static func nat_guidance_text(port: int = DEFAULT_PORT) -> String:
	return (
		"Direct peer-to-peer ENet (no central server).\n"
		+ "• Same LAN: Host shares a LAN IPv4 above and UDP port %d. Allow inbound UDP %d in the host firewall.\n"
		+ "• Over the internet: Forward UDP port %d on the host router, or connect both PCs via a mesh VPN (e.g., Tailscale or ZeroTier) using the host's VPN IPv4.\n"
		+ "• Seat recovery: Joining saves a guest credential in user://matches/guest-seats.save on Player 2's computer."
	) % [port, port, port]

static func _is_usable_lan_ipv4(ip: String) -> bool:
	if ip.is_empty() or ":" in ip:
		return false
	var parts := ip.split(".")
	if parts.size() != 4:
		return false
	var octets: Array[int] = []
	for part: String in parts:
		if not part.is_valid_int():
			return false
		var octet := int(part)
		if octet < 0 or octet > 255:
			return false
		octets.append(octet)
	if octets[0] == 127 or octets[0] == 0:
		return false
	if octets[0] == 169 and octets[1] == 254:
		return false
	return true

static func _is_private_rfc1918(ip: String) -> bool:
	var parts := ip.split(".")
	var a := int(parts[0])
	var b := int(parts[1])
	return a == 10 or (a == 192 and b == 168) or (a == 172 and b >= 16 and b <= 31)
