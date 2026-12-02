extends SceneTree
## Exports one large static data table (a constant or a static function result) into JSON.
##
## Usage:
##   godot --headless --path . --script tools/export_reference_data.gd -- \
##     res://scripts/edition_11/current_reference_necron_remaining_profiles.gd \
##     SOURCE_PROFILE_DATA \
##     res://data/edition_11/necron_remaining_profile_data.json \
##     profiles source_book_id=000000029 source_snapshot_id=20261031T053336Z
##
## Optional trailing key=value pairs are written as string metadata next to the
## exported table so the runtime loader can check its provenance before using it.
##
## The JSON file becomes the runtime source of truth; the script keeps the
## loader and the provenance metadata. Re-run only when the local Wahapedia
## extraction is re-imported, and re-run the schema test afterwards.

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() < 3:
		push_error("Expected <script path> <constant name> <output json path> [table key] [metadata json]")
		quit(2)
		return
	var script_path: String = args[0]
	var constant_name: String = args[1]
	var output_path: String = args[2]
	var source = load(script_path)
	if source == null:
		push_error("Could not load " + script_path)
		quit(3)
		return
	var constants: Dictionary = source.get_script_constant_map()
	var value: Variant = null
	if constants.has(constant_name):
		value = constants[constant_name]
	elif source.has_method(constant_name):
		value = source.call(constant_name)
	else:
		push_error("Constant or static function not found: " + constant_name)
		quit(4)
		return
	if not value is Dictionary:
		push_error("Constant is not a Dictionary: " + constant_name)
		quit(5)
		return
	var encoded: Variant = _encode(value, constant_name)
	if encoded == null:
		quit(7)
		return
	if args.size() >= 4:
		var metadata: Dictionary = {}
		for index in range(4, args.size()):
			var pair: String = args[index]
			var split := pair.find("=")
			if split <= 0:
				push_error("Metadata must be key=value: " + pair)
				quit(8)
				return
			metadata[pair.substr(0, split)] = pair.substr(split + 1)
		metadata[args[3]] = encoded
		encoded = metadata
	var write_path := output_path
	if write_path.begins_with("res://"):
		write_path = ProjectSettings.globalize_path(write_path)
	var directory := write_path.get_base_dir()
	if not DirAccess.dir_exists_absolute(directory):
		DirAccess.make_dir_recursive_absolute(directory)
	var file := FileAccess.open(write_path, FileAccess.WRITE)
	if file == null:
		push_error("Could not write " + write_path)
		quit(6)
		return
	file.store_string(JSON.stringify(encoded, "\t", false, true))
	file.close()
	print("exported ", value.size(), " entries to ", write_path)
	quit(0)


## JSON only supports string keys, so non-string dictionary keys are tagged.
## "@int:3" becomes the integer key 3 again when ReferenceData.normalize runs.
static func _encode(value: Variant, path: String) -> Variant:
	if value == null or value is bool or value is int:
		return value
	if value is float:
		if not is_finite(value):
			push_error("Non-finite float at %s" % path)
			return null
		# JSON float parsing is not bit-exact in Godot, so floats travel as raw bytes.
		return "@bin:" + var_to_bytes(value).hex_encode()
	if value is String:
		return value if not value.begins_with("@") else "@str:" + value
	if value is StringName:
		return "@sn:" + str(value)
	if value is Array:
		var items: Array = []
		for index in value.size():
			var encoded_item: Variant = _encode(value[index], "%s[%d]" % [path, index])
			if encoded_item == null and value[index] != null:
				return null
			items.append(encoded_item)
		return items
	if value is Dictionary:
		var table: Dictionary = {}
		for key: Variant in value:
			var encoded_key: Variant = key
			if key is int:
				encoded_key = "@int:" + str(key)
			elif key is StringName:
				encoded_key = "@sn:" + str(key)
			elif key is String:
				encoded_key = key if not key.begins_with("@") else "@str:" + key
			else:
				push_error("Unsupported dictionary key type at %s: %s" % [path, typeof(key)])
				return null
			var encoded_value: Variant = _encode(value[key], "%s.%s" % [path, str(key)])
			if encoded_value == null and value[key] != null:
				return null
			table[encoded_key] = encoded_value
		return table
	push_error("Unsupported value type at %s: %s" % [path, typeof(value)])
	return null
