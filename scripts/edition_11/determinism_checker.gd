extends RefCounted
## Mid-match save/load determinism checker for soak runs (Tool 3).
## Uses the real `MatchSave.write/read` binary round-trip (the project's
## authoritative serialization; there is no JSON serialize API) plus a
## canonical sorted-key SHA-256 hash of gameplay state.

const MatchSave = preload("res://scripts/match_save.gd")

const TEMP_PATH := "user://soak-determinism.save"


static func canonical_string(value: Variant, depth: int = 0) -> String:
	if depth > 64:
		return "<deep>"
	match typeof(value):
		TYPE_NIL:
			return "null"
		TYPE_BOOL:
			return "true" if value else "false"
		TYPE_INT:
			return str(value)
		TYPE_FLOAT:
			return str(float(value))
		TYPE_STRING, TYPE_STRING_NAME:
			return JSON.stringify(str(value))
		TYPE_VECTOR2:
			return "v2(%.6f,%.6f)" % [value.x, value.y]
		TYPE_VECTOR3:
			return "v3(%.6f,%.6f,%.6f)" % [value.x, value.y, value.z]
		TYPE_VECTOR2I:
			return "v2i(%d,%d)" % [value.x, value.y]
		TYPE_RECT2:
			return "r2(%s,%s)" % [canonical_string(value.position, depth + 1), canonical_string(value.size, depth + 1)]
		TYPE_COLOR:
			return "c(%.6f,%.6f,%.6f,%.6f)" % [value.r, value.g, value.b, value.a]
		TYPE_ARRAY:
			var parts: Array[String] = []
			for item: Variant in value:
				parts.append(canonical_string(item, depth + 1))
			return "[" + ",".join(parts) + "]"
		TYPE_DICTIONARY:
			var keys: Array = []
			for key: Variant in value:
				keys.append(key)
			keys.sort_custom(func(a: Variant, b: Variant) -> bool: return str(a) < str(b))
			var parts2: Array[String] = []
			for key2: Variant in keys:
				parts2.append(JSON.stringify(str(key2)) + ":" + canonical_string(value[key2], depth + 1))
			return "{" + ",".join(parts2) + "}"
		TYPE_PACKED_BYTE_ARRAY, TYPE_PACKED_STRING_ARRAY, TYPE_PACKED_INT32_ARRAY, TYPE_PACKED_INT64_ARRAY, TYPE_PACKED_FLOAT32_ARRAY, TYPE_PACKED_FLOAT64_ARRAY:
			return str(value)
		_:
			return str(value)


static func canonical_hash(state: Dictionary) -> String:
	return canonical_string(state).sha256_text()


## Serializes through MatchSave.write and parses back through MatchSave.read.
## Returns {"state": Dictionary, "error": String}.
static func roundtrip(state: Dictionary, rng_state: int = 0, attack_draft: Dictionary = {}) -> Dictionary:
	# Per-process temp file: parallel soak workers share one user:// dir and
	# must not overwrite each other's round-trip saves mid-check.
	var temp_path := "user://soak-determinism-%d.save" % OS.get_process_id()
	var error := MatchSave.write(state, {}, rng_state, attack_draft, temp_path)
	if not error.is_empty():
		return {"state": {}, "error": "MatchSave.write failed: " + error}
	var loaded := MatchSave.read(temp_path)
	if loaded.has("error"):
		return {"state": {}, "error": "MatchSave.read failed: " + str(loaded.error)}
	var restored: Variant = loaded.get("state", null)
	if not restored is Dictionary:
		return {"state": {}, "error": "MatchSave.read returned no state dictionary."}
	return {"state": restored, "error": ""}


## Returns "" when the two states are canonically equal, else the dotted path
## of the first diverging key (keys visited in sorted order).
static func first_divergence(a: Variant, b: Variant, path: String = "") -> String:
	if typeof(a) != typeof(b):
		# int/float whole numbers compare equal across the save boundary.
		if (typeof(a) == TYPE_INT and typeof(b) == TYPE_FLOAT) or (typeof(a) == TYPE_FLOAT and typeof(b) == TYPE_INT):
			if float(a) == float(b):
				return ""
		return path if not path.is_empty() else "<root>"
	match typeof(a):
		TYPE_DICTIONARY:
			var keys: Dictionary = {}
			for key: Variant in a:
				keys[str(key)] = key
			for key2: Variant in b:
				keys[str(key2)] = key2
			var ordered: Array = keys.values()
			ordered.sort_custom(func(x: Variant, y: Variant) -> bool: return str(x) < str(y))
			for key3: Variant in ordered:
				var child := str(key3) if path.is_empty() else path + "." + str(key3)
				if not a.has(key3) or not b.has(key3):
					return child
				var sub := first_divergence(a[key3], b[key3], child)
				if not sub.is_empty():
					return sub
			return ""
		TYPE_ARRAY:
			if a.size() != b.size():
				return path + "[size %d!=%d]" % [a.size(), b.size()]
			for index: int in range(a.size()):
				var sub2 := first_divergence(a[index], b[index], "%s[%d]" % [path, index])
				if not sub2.is_empty():
					return sub2
			return ""
		TYPE_FLOAT:
			return "" if is_equal_approx(float(a), float(b)) else (path if not path.is_empty() else "<root>")
		_:
			return "" if a == b else (path if not path.is_empty() else "<root>")


static func states_equal(a: Dictionary, b: Dictionary) -> bool:
	return canonical_hash(a) == canonical_hash(b)
