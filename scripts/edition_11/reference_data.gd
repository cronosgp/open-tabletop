extends RefCounted
## Helpers for the JSON-backed reference tables introduced by the M1-C static-data split.
##
## JSON has no integer type, so every number comes back as a float. The source tables were
## written with GDScript literals, where whole numbers were ints and only fractional values
## were floats. `normalize` restores that distinction recursively so string formatting,
## array indexing and dictionary equality keep behaving exactly as before the move.


static func load_dictionary(path: String) -> Dictionary:
	var resource: Variant = load(path)
	if not resource is JSON:
		push_error("Reference data is not a JSON resource: " + path)
		return {}
	var data: Variant = resource.data
	if not data is Dictionary:
		push_error("Reference data is not a dictionary: " + path)
		return {}
	return normalize(data)


static func normalize(value: Variant) -> Variant:
	if value is String:
		if value.begins_with("@bin:"):
			return bytes_to_var(value.substr(5).hex_decode())
		if value.begins_with("@sn:"):
			return StringName(value.substr(4))
		if value.begins_with("@str:"):
			return value.substr(5)
		return value
	if value is float:
		var rounded := roundf(value)
		if absf(value - rounded) < 0.000001 and absf(value) < 9.0e15:
			return int(rounded)
		return value
	if value is Array:
		var items: Array = []
		for item: Variant in value:
			items.append(normalize(item))
		return items
	if value is Dictionary:
		var table: Dictionary = {}
		for key: Variant in value:
			table[_decode_key(key)] = normalize(value[key])
		return table
	return value



static func _decode_key(key: Variant) -> Variant:
	if not key is String:
		return key
	if key.begins_with("@int:"):
		return int(key.substr(5))
	if key.begins_with("@str:"):
		return key.substr(5)
	if key.begins_with("@sn:"):
		return StringName(key.substr(4))
	return key
