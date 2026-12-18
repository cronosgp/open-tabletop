extends RefCounted
## Versioned custom battlefield definition, compilation, and canonical rules hashing.
## Sits below terrain.gd in scripts/edition_11/ to keep the preload graph acyclic.

const Catalog = preload("res://scripts/edition_11/map_object_catalog.gd")
const DeploymentGeometry = preload("res://scripts/edition_11/deployment_geometry.gd")

const FORMAT_ID := "opentabletop-battlefield-map-v1"
const SCHEMA_VERSION := 1
const OFFICIAL_BOARDS_PATH := "res://data/battlefields/official_11e_boards.json"
const OFFICIAL_BOARDS_FORMAT := "opentabletop-official-boards-v1"
const MAX_FILE_BYTES := 512 * 1024
const MAX_OBJECTS := 64
const CUSTOM_LAYOUT_PREFIX := "custom:"
const VALID_SYMMETRY_MODES := ["none", "rotational_180", "mirror_x", "mirror_z"]
const VALID_VISUAL_STYLES := ["imperial_stone", "forged_iron", "ashen_ruin", "desert_sandstone", "tomb_world", "sector_mechanicus"]
const VALID_BOARD_THEMES := ["ferrocrete_ruins", "tactical_slate", "ash_wastes", "desert_outpost", "tomb_world"]
static var _official_cache: Dictionary = {}
static var _official_loaded := false
static var _disposition_matrix: Dictionary = {}

const DEPLOYMENT_SPECS := {
	"hammer-and-anvil": {
		"id": "hammer-and-anvil",
		"name": "Hammer and Anvil (60 x 44\")",
		"board_size": Vector2(60.0, 44.0),
		"attacker_zone": Rect2(-30.0, -22.0, 18.0, 44.0),
		"defender_zone": Rect2(12.0, -22.0, 18.0, 44.0),
		"territory_line": {"a": Vector2(0.0, -22.0), "b": Vector2(0.0, 22.0), "attacker_side": -1.0},
		"objective_points": [
			Vector2(-16.0, -12.0),
			Vector2(16.0, 12.0),
			Vector2(-6.0, 14.0),
			Vector2(6.0, -14.0),
			Vector2(0.0, 0.0),
			Vector2(0.0, -6.0),
			Vector2(0.0, 6.0),
		],
	},
	"dawn-of-war": {
		"id": "dawn-of-war",
		"name": "Dawn of War (60 x 44\")",
		"board_size": Vector2(60.0, 44.0),
		"attacker_zone": Rect2(-30.0, -22.0, 60.0, 12.0),
		"defender_zone": Rect2(-30.0, 10.0, 60.0, 12.0),
		"territory_line": {"a": Vector2(-30.0, 0.0), "b": Vector2(30.0, 0.0), "attacker_side": 1.0},
		"objective_points": [
			Vector2(0.0, -12.0),
			Vector2(0.0, 12.0),
			Vector2(-20.0, 3.0),
			Vector2(20.0, -3.0),
			Vector2(0.0, 0.0),
			Vector2(-6.0, 0.0),
			Vector2(6.0, 0.0),
		],
	},
	"search-and-destroy": {
		"id": "search-and-destroy",
		"name": "Search and Destroy (60 x 44\")",
		"board_size": Vector2(60.0, 44.0),
		"attacker_zone": {
			"kind": "polygon",
			"points": [Vector2(-30.0, -22.0), Vector2(0.0, -22.0), Vector2(0.0, 0.0), Vector2(-30.0, 0.0)],
			"exclude_circle": {"center": Vector2.ZERO, "radius": 9.0},
		},
		"defender_zone": {
			"kind": "polygon",
			"points": [Vector2(0.0, 0.0), Vector2(30.0, 0.0), Vector2(30.0, 22.0), Vector2(0.0, 22.0)],
			"exclude_circle": {"center": Vector2.ZERO, "radius": 9.0},
		},
		"territory_line": {"a": Vector2(-30.0, 22.0), "b": Vector2(30.0, -22.0), "attacker_side": 1.0},
		"objective_points": [
			Vector2(-16.0, -12.0),
			Vector2(16.0, 12.0),
			Vector2(-16.0, 12.0),
			Vector2(16.0, -12.0),
			Vector2(0.0, 0.0),
			Vector2(-6.0, 6.0),
			Vector2(6.0, -6.0),
		],
	},
	"crucible-of-battle": {
		"id": "crucible-of-battle",
		"name": "Crucible of Battle (60 x 44\")",
		"board_size": Vector2(60.0, 44.0),
		"attacker_zone": {
			"kind": "polygon",
			"points": [Vector2(-30.0, -22.0), Vector2(0.0, -22.0), Vector2(-30.0, 22.0)],
		},
		"defender_zone": {
			"kind": "polygon",
			"points": [Vector2(30.0, 22.0), Vector2(0.0, 22.0), Vector2(30.0, -22.0)],
		},
		"territory_line": {"a": Vector2(-15.0, 22.0), "b": Vector2(15.0, -22.0), "attacker_side": 1.0},
		"objective_points": [
			Vector2(-18.0, -12.0),
			Vector2(18.0, 12.0),
			Vector2(-15.0, 12.0),
			Vector2(15.0, -12.0),
			Vector2(0.0, 0.0),
			Vector2(-5.0, 5.0),
			Vector2(5.0, -5.0),
		],
	},
	"sweeping-engagement": {
		"id": "sweeping-engagement",
		"name": "Sweeping Engagement (60 x 44\")",
		"board_size": Vector2(60.0, 44.0),
		"attacker_zone": {
			"kind": "polygon",
			"points": [Vector2(-30.0, -22.0), Vector2(30.0, -22.0), Vector2(30.0, -14.0), Vector2(0.0, -14.0), Vector2(0.0, -8.0), Vector2(-30.0, -8.0)],
		},
		"defender_zone": {
			"kind": "polygon",
			"points": [Vector2(30.0, 22.0), Vector2(-30.0, 22.0), Vector2(-30.0, 14.0), Vector2(0.0, 14.0), Vector2(0.0, 8.0), Vector2(30.0, 8.0)],
		},
		"territory_line": {"a": Vector2(-30.0, 3.0), "b": Vector2(30.0, -3.0), "attacker_side": 1.0},
		"objective_points": [
			Vector2(-16.0, -12.0),
			Vector2(16.0, 12.0),
			Vector2(-20.0, 8.0),
			Vector2(20.0, -8.0),
			Vector2(0.0, 0.0),
			Vector2(-6.0, 0.0),
			Vector2(6.0, 0.0),
		],
	},
	"tipping-point": {
		"id": "tipping-point",
		"name": "Tipping Point (60 x 44\")",
		"board_size": Vector2(60.0, 44.0),
		"attacker_zone": {
			"kind": "polygon",
			"points": [Vector2(-30.0, -22.0), Vector2(-10.0, -22.0), Vector2(-10.0, 0.0), Vector2(-18.0, 0.0), Vector2(-18.0, 22.0), Vector2(-30.0, 22.0)],
		},
		"defender_zone": {
			"kind": "polygon",
			"points": [Vector2(30.0, 22.0), Vector2(10.0, 22.0), Vector2(10.0, 0.0), Vector2(18.0, 0.0), Vector2(18.0, -22.0), Vector2(30.0, -22.0)],
		},
		"territory_line": {"a": Vector2(-4.0, 22.0), "b": Vector2(4.0, -22.0), "attacker_side": 1.0},
		"objective_points": [
			Vector2(-16.0, -11.0),
			Vector2(16.0, 11.0),
			Vector2(-6.0, 16.0),
			Vector2(6.0, -16.0),
			Vector2(0.0, 0.0),
			Vector2(0.0, -6.0),
			Vector2(0.0, 6.0),
		],
	},
	"sandbox-incursion": {
		"id": "sandbox-incursion",
		"name": "Incursion Sandbox (43 x 43\")",
		"board_size": Vector2(43.0, 43.0),
		"attacker_zone": Rect2(-21.5, -21.5, 13.5, 43.0),
		"defender_zone": Rect2(8.0, -21.5, 13.5, 43.0),
		"objective_points": [],
	},
}

static func _ensure_official_boards() -> void:
	if _official_loaded:
		return
	_official_loaded = true
	var file := FileAccess.open(OFFICIAL_BOARDS_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed_value: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not parsed_value is Dictionary:
		return
	var parsed: Dictionary = parsed_value
	if str(parsed.get("format", "")) != OFFICIAL_BOARDS_FORMAT:
		return
	var boards_value: Variant = parsed.get("boards", [])
	if not boards_value is Array:
		return
	var boards: Array = boards_value
	var matrix_value: Variant = parsed.get("force_disposition_matrix", {})
	if matrix_value is Dictionary:
		var matrix_dict: Dictionary = matrix_value
		_disposition_matrix = matrix_dict.duplicate(true)
	for raw: Variant in boards:
		if not raw is Dictionary:
			continue
		var raw_dict: Dictionary = raw
		var board: Dictionary = raw_dict.duplicate(true)
		var board_id := str(board.get("id", "")).strip_edges()
		if board_id.is_empty() or _official_cache.has(board_id):
			continue
		_official_cache[board_id] = board

static func _normalize_disposition_id(raw_value: String) -> String:
	var cleaned := raw_value.strip_edges().to_lower().replace("_", "-").replace(" ", "-")
	match cleaned:
		"takeandhold", "take-and-hold": return "take-and-hold"
		"purgethefoe", "purge-the-foe": return "purge-the-foe"
		"reconnaissance": return "reconnaissance"
		"disruption": return "disruption"
		"priorityassets", "priority-assets": return "priority-assets"
		_: return cleaned

static func canonical_disposition_pair_key(fd1: String, fd2: String) -> String:
	var first := _normalize_disposition_id(fd1)
	var second := _normalize_disposition_id(fd2)
	if first > second:
		var temporary := first
		first = second
		second = temporary
	return "%s|%s" % [first, second]

static func recommended_layouts_for_dispositions(fd1: String, fd2: String) -> Array[Dictionary]:
	_ensure_official_boards()
	var layouts: Array[Dictionary] = []
	var pair_key := canonical_disposition_pair_key(fd1, fd2)
	var row_value: Variant = _disposition_matrix.get(pair_key, null)
	if not row_value is Dictionary:
		return layouts
	var row: Dictionary = row_value
	for slot: String in ["A", "B", "C"]:
		var entry_value: Variant = row.get(slot, null)
		if not entry_value is Dictionary:
			continue
		var entry_source: Dictionary = entry_value
		var entry: Dictionary = entry_source.duplicate(true)
		entry["slot"] = slot
		layouts.append(entry)
	return layouts

static func default_layout_for_dispositions(fd1: String, fd2: String, slot: String = "A") -> String:
	var wanted_slot := slot.strip_edges().to_upper()
	for entry: Dictionary in recommended_layouts_for_dispositions(fd1, fd2):
		if str(entry.get("slot", "")) == wanted_slot:
			return str(entry.get("board_id", ""))
	return ""

static func official_board_ids() -> Array[String]:
	_ensure_official_boards()
	var ids: Array[String] = []
	for key: Variant in _official_cache.keys():
		ids.append(str(key))
	return ids

static func is_official_board_id(board_id: String) -> bool:
	_ensure_official_boards()
	return _official_cache.has(board_id)

static func official_board(board_id: String) -> Dictionary:
	_ensure_official_boards()
	if not _official_cache.has(board_id):
		return {}
	var cached_board: Dictionary = _official_cache.get(board_id, {})
	return cached_board.duplicate(true)

static func official_board_cosmetics(board_id: String, deployment_map_id: String = "") -> Dictionary:
	var lower_id := board_id.to_lower()
	var theme := "ferrocrete_ruins"
	var style := "imperial_stone"
	if "purge-the-foe" in lower_id:
		theme = "ash_wastes"
		style = "ashen_ruin"
	elif "disruption" in lower_id:
		theme = "tactical_slate"
		style = "forged_iron"
	elif "reconnaissance" in lower_id:
		theme = "desert_outpost"
		style = "desert_sandstone"
	elif "priority-assets" in lower_id:
		theme = "tomb_world"
		style = "tomb_world"
	elif "take-and-hold" in lower_id or "skirmish" in lower_id:
		theme = "ferrocrete_ruins"
		style = "imperial_stone"
	elif not deployment_map_id.is_empty():
		match deployment_map_id:
			"search-and-destroy":
				theme = "ash_wastes"
				style = "ashen_ruin"
			"crucible-of-battle":
				theme = "desert_outpost"
				style = "desert_sandstone"
			"sweeping-engagement":
				theme = "tactical_slate"
				style = "forged_iron"
			"tipping-point":
				theme = "ferrocrete_ruins"
				style = "sector_mechanicus"
	return {"board_theme": theme, "visual_style": style}

static func official_board_map(board_id: String) -> Dictionary:
	var board := official_board(board_id)
	if board.is_empty():
		return {}
	var dep_id := str(board.get("deployment_map_id", "hammer-and-anvil"))
	var cosmetics := official_board_cosmetics(board_id, dep_id)
	var board_theme := str(board.get("board_theme", cosmetics.board_theme))
	if board_theme not in VALID_BOARD_THEMES:
		board_theme = str(cosmetics.board_theme)
	var default_style := str(cosmetics.visual_style)
	var styled_objects: Array = []
	for raw_obj: Variant in board.get("objects", []):
		if not raw_obj is Dictionary:
			continue
		var raw_dict: Dictionary = raw_obj
		var obj_copy: Dictionary = raw_dict.duplicate(true)
		var cur_style := str(obj_copy.get("visual_style", "")).strip_edges()
		if cur_style.is_empty() or (cur_style == "imperial_stone" and default_style != "imperial_stone"):
			obj_copy["visual_style"] = default_style
		styled_objects.append(obj_copy)
	var map := {
		"format": FORMAT_ID,
		"schema_version": SCHEMA_VERSION,
		"id": board_id,
		"name": str(board.get("name", board_id)),
		"author": str(board.get("author", "Event Companion 11e")),
		"description": str(board.get("description", "")),
		"board_size": board.get("board_size", [60.0, 44.0]),
		"deployment_map_id": dep_id,
		"symmetry_mode": str(board.get("symmetry_mode", "rotational_180")),
		"board_theme": board_theme,
		"objects": styled_objects,
	}
	return map

static func slugify(raw_name: String) -> String:
	var lowered := raw_name.strip_edges().to_lower()
	var out := ""
	var prev_dash := false
	for index in range(lowered.length()):
		var ch := lowered[index]
		var code := ch.unicode_at(0)
		var is_alnum := (code >= 97 and code <= 122) or (code >= 48 and code <= 57)
		if is_alnum:
			out += ch
			prev_dash = false
		elif not prev_dash and not out.is_empty():
			out += "-"
			prev_dash = true
	while out.ends_with("-"):
		out = out.substr(0, out.length() - 1)
	return "custom-battlefield" if out.is_empty() else out

static func is_custom_layout_id(layout_id: String) -> bool:
	return layout_id.begins_with(CUSTOM_LAYOUT_PREFIX)

static func layout_id_for_slug(slug: String) -> String:
	var clean := slugify(slug)
	return CUSTOM_LAYOUT_PREFIX + clean

static func slug_from_layout_id(layout_id: String) -> String:
	if not is_custom_layout_id(layout_id):
		return ""
	return layout_id.substr(CUSTOM_LAYOUT_PREFIX.length())

static func ca_deployment_map_ids() -> Array[String]:
	return ["hammer-and-anvil", "dawn-of-war", "search-and-destroy", "crucible-of-battle", "sweeping-engagement", "tipping-point"]

static func deployment_spec(deployment_map_id: String) -> Dictionary:
	return DEPLOYMENT_SPECS.get(deployment_map_id, DEPLOYMENT_SPECS["hammer-and-anvil"])

static func new_blank(map_name: String = "Custom Battlefield", deployment_map_id: String = "hammer-and-anvil", symmetry_mode: String = "rotational_180", board_theme: String = "ferrocrete_ruins") -> Dictionary:
	var resolved_dep := deployment_map_id if DEPLOYMENT_SPECS.has(deployment_map_id) else "hammer-and-anvil"
	var spec: Dictionary = DEPLOYMENT_SPECS[resolved_dep]
	var size: Vector2 = spec.board_size
	var resolved_sym := symmetry_mode if symmetry_mode in VALID_SYMMETRY_MODES else "rotational_180"
	var resolved_theme := board_theme if board_theme in VALID_BOARD_THEMES else "ferrocrete_ruins"
	var slug := slugify(map_name)
	return {
		"format": FORMAT_ID,
		"schema_version": SCHEMA_VERSION,
		"id": slug,
		"name": map_name.strip_edges() if not map_name.strip_edges().is_empty() else "Custom Battlefield",
		"author": "Local Commander",
		"description": "",
		"board_size": [size.x, size.y],
		"deployment_map_id": resolved_dep,
		"symmetry_mode": resolved_sym,
		"board_theme": resolved_theme,
		"objects": [],
	}

static func from_builtin_preset(preset_id: String, new_name: String = "") -> Dictionary:
	if is_official_board_id(preset_id):
		var source_map := official_board_map(preset_id)
		var copy_name := new_name.strip_edges()
		if copy_name.is_empty():
			copy_name = str(source_map.get("name", preset_id)) + " (Copy)"
		var copy := source_map.duplicate(true)
		copy["name"] = copy_name
		copy["id"] = slugify(copy_name)
		return copy
	var dep := "dawn-of-war" if preset_id == "ca-2026-27-dawn-of-war-a-v1" else "search-and-destroy" if preset_id == "ca-2026-27-search-and-destroy-a-v1" else "crucible-of-battle" if preset_id == "ca-2026-27-crucible-of-battle-a-v1" else "sweeping-engagement" if preset_id == "ca-2026-27-sweeping-engagement-a-v1" else "tipping-point" if preset_id == "ca-2026-27-tipping-point-a-v1" else "sandbox-incursion" if preset_id in ["terrain-11e-v1", "terrain-11e-multi-storey-practice-v1"] else "hammer-and-anvil"
	var display_name := new_name.strip_edges()
	var objects: Array[Dictionary] = []
	match preset_id:
		"ca-2026-27-take-and-hold-mirror-a-v1":
			if display_name.is_empty(): display_name = "Take and Hold Layout A (Copy)"
			objects = [
				_obj("obj-001", "ruin-l-medium", [-25.5, 18.5], 0, "Northwest ruin"),
				_obj("obj-002", "ruin-l-medium", [-25.5, -18.5], 180, "Southwest ruin"),
				_obj("obj-003", "ruin-l-medium", [25.5, 18.5], 90, "Northeast ruin"),
				_obj("obj-004", "ruin-l-medium", [25.5, -18.5], 270, "Southeast ruin"),
				_obj("obj-005", "barricade-long-6x2", [-26.0, -3.0], 0, "Northwest barricade"),
				_obj("obj-006", "barricade-long-6x2", [26.0, 3.0], 180, "Southeast barricade"),
			]
		"ca-2026-27-take-and-hold-mirror-b-v1":
			if display_name.is_empty(): display_name = "Take and Hold Layout B (Copy)"
			objects = [
				_obj("obj-001", "ruin-l-medium", [-25.5, 18.5], 90, "Northwest ruin"),
				_obj("obj-002", "ruin-l-medium", [-25.5, -18.5], 270, "Southwest ruin"),
				_obj("obj-003", "ruin-l-medium", [25.5, 18.5], 0, "Northeast ruin"),
				_obj("obj-004", "ruin-l-medium", [25.5, -18.5], 180, "Southeast ruin"),
				_obj("obj-005", "barricade-long-6x2", [-26.0, -2.0], 0, "West barricade"),
				_obj("obj-006", "barricade-long-6x2", [26.0, 6.0], 180, "East barricade"),
			]
		"ca-2026-27-take-and-hold-mirror-c-v1":
			if display_name.is_empty(): display_name = "Take and Hold Layout C (Copy)"
			objects = [
				_obj("obj-001", "ruin-l-medium", [-25.5, 18.5], 270, "Northwest ruin"),
				_obj("obj-002", "ruin-l-medium", [-25.5, -18.5], 180, "Southwest ruin"),
				_obj("obj-003", "ruin-l-medium", [25.5, 18.5], 90, "Northeast ruin"),
				_obj("obj-004", "ruin-l-medium", [25.5, -18.5], 0, "Southeast ruin"),
				_obj("obj-005", "barricade-long-6x2", [-26.0, -2.0], 0, "Northwest barricade"),
				_obj("obj-006", "barricade-long-6x2", [26.0, -2.0], 180, "Northeast barricade"),
			]
		"ca-2026-27-dawn-of-war-a-v1":
			if display_name.is_empty(): display_name = "Dawn of War Layout A (Copy)"
			objects = [
				_obj("obj-001", "ruin-central-hall", [-21.0, 7.0], 0, "Northwest flank ruin"),
				_obj("obj-002", "ruin-central-hall", [21.0, 7.0], 90, "Northeast flank ruin"),
				_obj("obj-003", "ruin-central-hall", [-21.0, -7.0], 270, "Southwest flank ruin"),
				_obj("obj-004", "ruin-central-hall", [21.0, -7.0], 180, "Southeast flank ruin"),
				_obj("obj-005", "barricade-low-4x2", [-10.0, -7.0], 0, "West corridor barricade"),
				_obj("obj-006", "barricade-low-4x2", [10.0, 7.0], 180, "East corridor barricade"),
			]
		"ca-2026-27-search-and-destroy-a-v1":
			if display_name.is_empty(): display_name = "Search and Destroy Layout A (Copy)"
			objects = [
				_obj("obj-001", "ruin-l-large", [-24.5, 18.0], 0, "Northwest ruin"),
				_obj("obj-002", "ruin-l-large", [24.5, -18.0], 180, "Southeast ruin"),
				_obj("obj-003", "ruin-l-large", [-24.5, -18.0], 0, "Southwest ruin"),
				_obj("obj-004", "ruin-l-large", [24.5, 18.0], 180, "Northeast ruin"),
				_obj("obj-005", "barricade-long-6x2", [-10.0, -4.0], 0, "West flank barricade"),
				_obj("obj-006", "barricade-long-6x2", [10.0, 4.0], 180, "East flank barricade"),
			]
		"ca-2026-27-crucible-of-battle-a-v1":
			if display_name.is_empty(): display_name = "Crucible of Battle Layout A (Copy)"
			objects = [
				_obj("obj-001", "ruin-l-large", [-24.0, 17.0], 0, "Northwest ruin"),
				_obj("obj-002", "ruin-l-large", [24.0, -17.0], 180, "Southeast ruin"),
				_obj("obj-003", "ruin-l-large", [-24.0, -17.0], 0, "Southwest ruin"),
				_obj("obj-004", "ruin-l-large", [24.0, 17.0], 180, "Northeast ruin"),
				_obj("obj-005", "barricade-long-6x2", [-10.0, -3.0], 0, "West corridor barricade"),
				_obj("obj-006", "barricade-long-6x2", [10.0, 3.0], 180, "East corridor barricade"),
			]
		"ca-2026-27-sweeping-engagement-a-v1":
			if display_name.is_empty(): display_name = "Sweeping Engagement Layout A (Copy)"
			objects = [
				_obj("obj-001", "ruin-l-large", [-24.0, 17.0], 0, "Northwest ruin"),
				_obj("obj-002", "ruin-l-large", [24.0, -17.0], 180, "Southeast ruin"),
				_obj("obj-003", "ruin-l-large", [-6.0, -17.0], 0, "South flank ruin"),
				_obj("obj-004", "ruin-l-large", [6.0, 17.0], 180, "North flank ruin"),
				_obj("obj-005", "barricade-long-6x2", [-10.0, 6.0], 0, "West flank barricade"),
				_obj("obj-006", "barricade-long-6x2", [10.0, -6.0], 180, "East flank barricade"),
			]
		"ca-2026-27-tipping-point-a-v1":
			if display_name.is_empty(): display_name = "Tipping Point Layout A (Copy)"
			objects = [
				_obj("obj-001", "ruin-l-large", [-24.0, 17.0], 0, "Northwest ruin"),
				_obj("obj-002", "ruin-l-large", [24.0, -17.0], 180, "Southeast ruin"),
				_obj("obj-003", "ruin-l-large", [-24.0, -4.0], 0, "West bastion ruin"),
				_obj("obj-004", "ruin-l-large", [24.0, 4.0], 180, "East bastion ruin"),
				_obj("obj-005", "barricade-long-6x2", [-10.0, -5.0], 0, "West corridor barricade"),
				_obj("obj-006", "barricade-long-6x2", [10.0, 5.0], 180, "East corridor barricade"),
			]
		"terrain-11e-multi-storey-practice-v1":
			if display_name.is_empty(): display_name = "Multi-Storey Practice (Copy)"
			objects = [
				_obj("obj-001", "ruin-l-large", [0.0, 0.0], 0, "Central ruin"),
				_obj("obj-002", "rubble-crater-4x2", [-9.0, 4.0], 0, "Rubble"),
				_obj("obj-003", "barricade-low-4x2", [9.0, -4.0], 0, "Barricade"),
			]
		_:
			if display_name.is_empty(): display_name = "Standard Practice (Copy)"
			objects = [
				_obj("obj-001", "ruin-central-hall", [0.0, 0.0], 0, "Central ruin"),
				_obj("obj-002", "rubble-crater-4x2", [-9.0, 4.0], 0, "Rubble"),
				_obj("obj-003", "barricade-low-4x2", [9.0, -4.0], 0, "Barricade"),
			]
	var sym_mode := "none" if preset_id.begins_with("ca-2026-27-take-and-hold-mirror-") else "rotational_180"
	var map := new_blank(display_name, dep, sym_mode)
	map["objects"] = objects
	return map

static func _obj(uid: String, catalog_id: String, pos: Array, rot: float, label: String, style: String = "imperial_stone") -> Dictionary:
	return {
		"uid": uid,
		"catalog_id": catalog_id,
		"position": [float(pos[0]), float(pos[1])],
		"rotation_deg": Catalog.normalize_rotation(rot),
		"label": label,
		"visual_style": style,
	}

static func symmetry_partner(position: Vector2, rotation_deg: float, symmetry_mode: String) -> Dictionary:
	var rot := Catalog.normalize_rotation(rotation_deg)
	match symmetry_mode:
		"rotational_180":
			return {"position": -position, "rotation_deg": Catalog.normalize_rotation(rot + 180.0)}
		"mirror_x":
			return {"position": Vector2(-position.x, position.y), "rotation_deg": Catalog.normalize_rotation(-rot)}
		"mirror_z":
			return {"position": Vector2(position.x, -position.y), "rotation_deg": Catalog.normalize_rotation(180.0 - rot)}
		_:
			return {}

static func normalize_map(raw: Variant) -> Dictionary:
	if not raw is Dictionary:
		return {"error": "Battlefield map must be a JSON object."}
	var raw_dict: Dictionary = raw
	if str(raw_dict.get("format", "")) != FORMAT_ID:
		return {"error": "Unsupported battlefield map format."}
	var raw_version: Variant = raw_dict.get("schema_version", null)
	if typeof(raw_version) not in [TYPE_INT, TYPE_FLOAT] or int(raw_version) != SCHEMA_VERSION or float(raw_version) != float(SCHEMA_VERSION):
		return {"error": "Unsupported battlefield map schema version."}
	var dep := str(raw_dict.get("deployment_map_id", "hammer-and-anvil")).strip_edges().to_lower()
	if not DEPLOYMENT_SPECS.has(dep):
		return {"error": "Unsupported deployment map '%s'." % dep}
	var spec: Dictionary = DEPLOYMENT_SPECS[dep]
	var raw_size: Variant = raw_dict.get("board_size", null)
	var board_size: Vector2 = spec.board_size
	if raw_size is Array:
		var raw_size_arr: Array = raw_size
		if raw_size_arr.size() == 2:
			if typeof(raw_size_arr[0]) not in [TYPE_INT, TYPE_FLOAT] or typeof(raw_size_arr[1]) not in [TYPE_INT, TYPE_FLOAT]:
				return {"error": "Board size entries must be numeric."}
			board_size = Vector2(float(raw_size_arr[0]), float(raw_size_arr[1]))
	if not board_size.is_finite() or board_size.x < 24.0 or board_size.y < 24.0 or board_size.x > 120.0 or board_size.y > 120.0:
		return {"error": "Board size must be between 24x24 and 120x120 inches."}
	var sym := str(raw_dict.get("symmetry_mode", "rotational_180")).strip_edges().to_lower()
	if sym not in VALID_SYMMETRY_MODES:
		sym = "none"
	var raw_objects_var: Variant = raw_dict.get("objects", [])
	if not raw_objects_var is Array:
		return {"error": "Battlefield map 'objects' must be a list."}
	var raw_objects: Array = raw_objects_var
	if raw_objects.size() > MAX_OBJECTS:
		return {"error": "Battlefield map exceeds the %d object limit." % MAX_OBJECTS}
	var objects: Array[Dictionary] = []
	for item: Variant in raw_objects:
		if not item is Dictionary:
			return {"error": "Each battlefield object entry must be an object."}
		var item_dict: Dictionary = item
		var pos_val: Variant = item_dict.get("position", null)
		if not pos_val is Array:
			return {"error": "Each object position must be a [x, z] pair."}
		var pos_arr: Array = pos_val
		if pos_arr.size() != 2 or typeof(pos_arr[0]) not in [TYPE_INT, TYPE_FLOAT] or typeof(pos_arr[1]) not in [TYPE_INT, TYPE_FLOAT]:
			return {"error": "Each object position must be a [x, z] pair."}
		var px := float(pos_arr[0])
		var pz := float(pos_arr[1])
		if not is_finite(px) or not is_finite(pz):
			return {"error": "Object coordinates must be finite."}
		var rot_val: Variant = item_dict.get("rotation_deg", 0)
		if typeof(rot_val) not in [TYPE_INT, TYPE_FLOAT] or not is_finite(float(rot_val)):
			return {"error": "Object rotation must be a finite angle in degrees."}
		var rot := Catalog.normalize_rotation(float(rot_val))
		var style := str(item_dict.get("visual_style", "imperial_stone")).strip_edges()
		if style not in VALID_VISUAL_STYLES:
			style = "imperial_stone"
		var surface_elevations: Array[float] = []
		var raw_elevations: Variant = item_dict.get("surface_elevations", null)
		if raw_elevations != null:
			if not raw_elevations is Array:
				return {"error": "Each object surface_elevations entry must be a list of heights."}
			var elev_arr: Array = raw_elevations
			for raw_elev: Variant in elev_arr:
				if typeof(raw_elev) not in [TYPE_INT, TYPE_FLOAT] or not is_finite(float(raw_elev)) or float(raw_elev) < 1.0 or float(raw_elev) > 12.0:
					return {"error": "Object surface elevations must be finite heights between 1 and 12 inches."}
				surface_elevations.append(snappedf(float(raw_elev), 0.001))
		var normalized_object := {
			"uid": str(item_dict.get("uid", "")).strip_edges(),
			"catalog_id": str(item_dict.get("catalog_id", "")).strip_edges(),
			"position": [snappedf(px, 0.01), snappedf(pz, 0.01)],
			"rotation_deg": rot,
			"label": str(item_dict.get("label", "")).strip_edges().left(64),
			"visual_style": style,
		}
		var raw_group: Variant = item_dict.get("area_group_id", null)
		if raw_group != null:
			var group_id := str(raw_group).strip_edges().left(64)
			if not group_id.is_empty():
				normalized_object["area_group_id"] = group_id
		if not surface_elevations.is_empty():
			normalized_object["surface_elevations"] = surface_elevations
		objects.append(normalized_object)
	var display_name := str(raw_dict.get("name", "Custom Battlefield")).strip_edges().left(64)
	if display_name.is_empty():
		display_name = "Custom Battlefield"
	var raw_id := str(raw_dict.get("id", "")).strip_edges()
	var slug := slugify(raw_id if not raw_id.is_empty() else display_name)
	var theme := str(raw_dict.get("board_theme", "ferrocrete_ruins")).strip_edges().to_lower()
	if theme not in VALID_BOARD_THEMES:
		theme = "ferrocrete_ruins"
	return {
		"format": FORMAT_ID,
		"schema_version": SCHEMA_VERSION,
		"id": slug,
		"name": display_name,
		"author": str(raw_dict.get("author", "Local Commander")).strip_edges().left(64),
		"description": str(raw_dict.get("description", "")).strip_edges().left(240),
		"board_size": [board_size.x, board_size.y],
		"deployment_map_id": dep,
		"symmetry_mode": sym,
		"board_theme": theme,
		"objects": objects,
	}

static func compile_terrain(raw: Variant) -> Dictionary:
	var map_data := normalize_map(raw)
	if map_data.has("error"):
		return map_data
	var areas: Array[Dictionary] = []
	var visual_props: Array[Dictionary] = []
	var area_styles: Dictionary = {}
	var seen_uids: Dictionary = {}
	var map_objects: Array = map_data.objects
	for index in range(map_objects.size()):
		var obj: Dictionary = map_objects[index]
		var uid := str(obj.get("uid", ""))
		if uid.is_empty():
			return {"error": "Object at index %d is missing a uid." % index}
		if seen_uids.has(uid):
			return {"error": "Duplicate object uid '%s'." % uid}
		seen_uids[uid] = true
		var compiled := Catalog.compile_placement(obj)
		if not str(compiled.get("error", "")).is_empty():
			return {"error": str(compiled.error)}
		var compiled_area: Dictionary = compiled.area
		if obj.has("area_group_id"):
			compiled_area["area_group_id"] = str(obj.get("area_group_id", "")).strip_edges()
		areas.append(compiled_area)
		area_styles[uid] = str(compiled.get("visual_style", "imperial_stone"))
		for prop: Dictionary in compiled.visual_props:
			visual_props.append(prop)
	var layout_id := layout_id_for_slug(str(map_data.id))
	var hash_value := rules_hash(map_data, areas)
	return {
		"id": layout_id,
		"source": "custom-battlefield-v1",
		"rules_hash": hash_value,
		"deployment_map_id": str(map_data.deployment_map_id),
		"board_size": Vector2(float(map_data.board_size[0]), float(map_data.board_size[1])),
		"board_theme": str(map_data.get("board_theme", "ferrocrete_ruins")),
		"areas": areas,
		"area_styles": area_styles,
		"visual_props": visual_props,
		"battlefield_map": map_data,
	}

## Canonical SHA-256 over rules-relevant battlefield state only.
## Intentionally excludes author, description, name, and cosmetic visual_style/visual_props.
static func rules_hash(map_data: Dictionary, compiled_areas: Array = []) -> String:
	var areas_to_hash := compiled_areas
	var raw_hash_objs: Variant = map_data.get("objects", [])
	var hash_objs: Array = raw_hash_objs if raw_hash_objs is Array else []
	if areas_to_hash.is_empty() and not hash_objs.is_empty():
		var compiled := compile_terrain(map_data)
		if compiled.has("error"):
			return ""
		areas_to_hash = compiled.areas
	var canonical_areas: Array = []
	for area: Dictionary in areas_to_hash:
		var bounds: Rect2 = area.bounds
		var feat_list: Array = []
		for f: Dictionary in area.get("features", []):
			var fb: Rect2 = f.bounds
			var feat_entry := {
				"bounds": [snappedf(fb.position.x, 0.001), snappedf(fb.position.y, 0.001), snappedf(fb.size.x, 0.001), snappedf(fb.size.y, 0.001)],
				"height": snappedf(float(f.get("height", 0.0)), 0.001),
				"blocks_end": bool(f.get("blocks_end", true)),
				"category": str(f.get("category", area.get("category", ""))),
			}
			if f.has("polygon"):
				var f_points: Array = []
				for fp: Vector2 in f.polygon:
					f_points.append([snappedf(fp.x, 0.001), snappedf(fp.y, 0.001)])
				feat_entry["polygon"] = f_points
			feat_list.append(feat_entry)
		var surf_list: Array = []
		for s: Dictionary in area.get("surfaces", []):
			var sb: Rect2 = s.bounds
			var surf_entry := {
				"bounds": [snappedf(sb.position.x, 0.001), snappedf(sb.position.y, 0.001), snappedf(sb.size.x, 0.001), snappedf(sb.size.y, 0.001)],
				"elevation": snappedf(float(s.get("elevation", 0.0)), 0.001),
				"access_features": s.get("access_features", []),
				"requires_keywords": s.get("requires_keywords", []),
			}
			if s.has("polygon"):
				var s_points: Array = []
				for sp: Vector2 in s.polygon:
					s_points.append([snappedf(sp.x, 0.001), snappedf(sp.y, 0.001)])
				surf_entry["polygon"] = s_points
			surf_list.append(surf_entry)
		var area_entry := {
			"category": str(area.get("category", "")),
			"bounds": [snappedf(bounds.position.x, 0.001), snappedf(bounds.position.y, 0.001), snappedf(bounds.size.x, 0.001), snappedf(bounds.size.y, 0.001)],
			"features": feat_list,
			"surfaces": surf_list,
		}
		if area.has("polygon"):
			var a_points: Array = []
			for ap: Vector2 in area.polygon:
				a_points.append([snappedf(ap.x, 0.001), snappedf(ap.y, 0.001)])
			area_entry["polygon"] = a_points
		var group_id := str(area.get("area_group_id", "")).strip_edges()
		if not group_id.is_empty():
			area_entry["area_group_id"] = group_id
		canonical_areas.append(area_entry)
	var canonical := {
		"schema_version": SCHEMA_VERSION,
		"board_size": [snappedf(float(map_data.board_size[0]), 0.001), snappedf(float(map_data.board_size[1]), 0.001)],
		"deployment_map_id": str(map_data.get("deployment_map_id", "hammer-and-anvil")),
		"areas": canonical_areas,
	}
	return JSON.stringify(canonical).sha256_text()

