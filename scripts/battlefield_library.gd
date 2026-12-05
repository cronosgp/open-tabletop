extends RefCounted
## Local storage and .otmap import/export for custom battlefields under user://battlefields/.

const BattlefieldMap = preload("res://scripts/edition_11/battlefield_map.gd")
const BattlefieldValidator = preload("res://scripts/edition_11/battlefield_validator.gd")

const DEFAULT_DIR := "user://battlefields"
const FILE_EXT := ".otmap"

static func map_path(slug: String, directory: String = DEFAULT_DIR) -> String:
	return directory.path_join(BattlefieldMap.slugify(slug) + FILE_EXT)

static func list_maps(directory: String = DEFAULT_DIR) -> Array[Dictionary]:
	var results: Array[Dictionary] = []
	var abs_dir := ProjectSettings.globalize_path(directory)
	if not DirAccess.dir_exists_absolute(abs_dir):
		return results
	var dir := DirAccess.open(directory)
	if dir == null:
		return results
	dir.list_dir_begin()
	var file_name := dir.get_next()
	while not file_name.is_empty():
		if not dir.current_is_dir() and file_name.ends_with(FILE_EXT):
			var full_path := directory.path_join(file_name)
			var loaded := load_map(full_path)
			if loaded.get("error", "").is_empty():
				var map_data: Dictionary = loaded.map
				var validation: Dictionary = loaded.validation
				results.append({
					"id": str(map_data.id),
					"layout_id": BattlefieldMap.layout_id_for_slug(str(map_data.id)),
					"name": str(map_data.name),
					"deployment_map_id": str(map_data.deployment_map_id),
					"path": full_path,
					"valid": bool(validation.valid),
					"error_count": validation.errors.size(),
					"warning_count": validation.warnings.size(),
					"rules_hash": str(validation.rules_hash),
					"object_count": int(validation.metrics.object_count),
					"map": map_data,
					"validation": validation,
				})
		file_name = dir.get_next()
	dir.list_dir_end()
	results.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return str(a.name).nocasecmp_to(str(b.name)) < 0
	)
	return results

static func list_playable_maps(directory: String = DEFAULT_DIR) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for item: Dictionary in list_maps(directory):
		if bool(item.valid):
			out.append(item)
	return out

static func load_map(path_or_slug: String, directory: String = DEFAULT_DIR) -> Dictionary:
	var path := path_or_slug
	if not path_or_slug.ends_with(FILE_EXT) and not path_or_slug.contains("/") and not path_or_slug.contains("\\"):
		path = map_path(BattlefieldMap.slug_from_layout_id(path_or_slug) if BattlefieldMap.is_custom_layout_id(path_or_slug) else path_or_slug, directory)
	var read := _read_json_file(path)
	if not str(read.get("error", "")).is_empty() and FileAccess.file_exists(path + ".bak"):
		var backup_read := _read_json_file(path + ".bak")
		if str(backup_read.get("error", "")).is_empty():
			read = backup_read
			read["recovered_from_backup"] = true
	if not str(read.get("error", "")).is_empty():
		return read
	var normalized := BattlefieldMap.normalize_map(read.data)
	if normalized.has("error"):
		return {"error": str(normalized.error)}
	var validation := BattlefieldValidator.validate(normalized)
	return {
		"error": "",
		"path": path,
		"map": normalized,
		"validation": validation,
		"recovered_from_backup": bool(read.get("recovered_from_backup", false)),
	}

static func save_map(raw_map: Dictionary, directory: String = DEFAULT_DIR) -> Dictionary:
	var normalized := BattlefieldMap.normalize_map(raw_map)
	if normalized.has("error"):
		return {"error": str(normalized.error)}
	var validation := BattlefieldValidator.validate(normalized)
	var path := map_path(str(normalized.id), directory)
	var write_error := _write_atomic_json(path, normalized)
	if not write_error.is_empty():
		return {"error": write_error}
	return {
		"error": "",
		"path": path,
		"layout_id": BattlefieldMap.layout_id_for_slug(str(normalized.id)),
		"map": normalized,
		"validation": validation,
	}

static func delete_map(slug_or_id: String, directory: String = DEFAULT_DIR) -> Dictionary:
	var slug := BattlefieldMap.slug_from_layout_id(slug_or_id) if BattlefieldMap.is_custom_layout_id(slug_or_id) else slug_or_id
	var path := map_path(slug, directory)
	var removed := false
	for candidate: String in [path, path + ".bak", path + ".tmp"]:
		if FileAccess.file_exists(candidate):
			var err := DirAccess.remove_absolute(ProjectSettings.globalize_path(candidate))
			if err != OK:
				return {"error": "Could not delete map file: " + error_string(err)}
			removed = true
	if not removed:
		return {"error": "Map file was not found."}
	return {"error": ""}

static func export_otmap(raw_map: Dictionary, dest_path: String) -> Dictionary:
	var normalized := BattlefieldMap.normalize_map(raw_map)
	if normalized.has("error"):
		return {"error": str(normalized.error)}
	var validation := BattlefieldValidator.validate(normalized)
	if not bool(validation.valid):
		return {"error": "Fix validation errors before exporting a playable .otmap."}
	var write_error := _write_atomic_json(dest_path, normalized)
	if not write_error.is_empty():
		return {"error": write_error}
	return {"error": "", "path": dest_path, "rules_hash": str(validation.rules_hash)}

static func import_otmap(source_path: String, directory: String = DEFAULT_DIR) -> Dictionary:
	var read := _read_json_file(source_path)
	if not str(read.get("error", "")).is_empty():
		return read
	var normalized := BattlefieldMap.normalize_map(read.data)
	if normalized.has("error"):
		return {"error": str(normalized.error)}
	var validation := BattlefieldValidator.validate(normalized)
	if not validation.errors.is_empty() and str(validation.errors[0].code) in ["schema_invalid", "compile_error"]:
		return {"error": str(validation.errors[0].message)}
	var saved := save_map(normalized, directory)
	return saved

static func _read_json_file(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"error": "Battlefield file not found."}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {"error": "Could not open battlefield file: " + error_string(FileAccess.get_open_error())}
	if file.get_length() > BattlefieldMap.MAX_FILE_BYTES:
		file.close()
		return {"error": "Battlefield file exceeds the 512 KiB size limit."}
	var text := file.get_as_text()
	file.close()
	var parser := JSON.new()
	if parser.parse(text) != OK or not parser.data is Dictionary:
		return {"error": "Battlefield file is not valid JSON."}
	return {"error": "", "data": parser.data}

static func _write_atomic_json(path: String, data: Dictionary) -> String:
	var abs_dir := ProjectSettings.globalize_path(path.get_base_dir())
	var dir_err := DirAccess.make_dir_recursive_absolute(abs_dir)
	if dir_err != OK:
		return "Could not create battlefield directory: " + error_string(dir_err)
	var text := JSON.stringify(data, "  ") + "\n"
	if text.to_utf8_buffer().size() > BattlefieldMap.MAX_FILE_BYTES:
		return "Battlefield file exceeds the 512 KiB size limit."
	var tmp_path := path + ".tmp"
	var file := FileAccess.open(tmp_path, FileAccess.WRITE)
	if file == null:
		return "Could not write battlefield file: " + error_string(FileAccess.get_open_error())
	file.store_string(text)
	file.flush()
	var write_err := file.get_error()
	file.close()
	if write_err != OK:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_path))
		return "Failed to write battlefield file: " + error_string(write_err)
	var abs_path := ProjectSettings.globalize_path(path)
	var abs_tmp := ProjectSettings.globalize_path(tmp_path)
	if FileAccess.file_exists(path):
		var backup_err := DirAccess.copy_absolute(abs_path, abs_path + ".bak")
		if backup_err != OK:
			DirAccess.remove_absolute(abs_tmp)
			return "Could not update battlefield backup: " + error_string(backup_err)
	var rename_err := DirAccess.rename_absolute(abs_tmp, abs_path)
	if rename_err != OK:
		DirAccess.remove_absolute(abs_tmp)
		return "Could not finalize battlefield file: " + error_string(rename_err)
	return ""
