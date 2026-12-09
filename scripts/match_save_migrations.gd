extends RefCounted
## Pure, deterministic save-schema migration chain (v -> v+1).
## Never mutates gameplay state, RNG state, or journal checkpoints.

const MIN_VERSION := 1
const CURRENT_VERSION := 2

const V1_TO_V2_CONFIG_BOOL_DEFAULTS := [
	"core_stratagems",
	"checked_rosters",
	"official_mission",
	"unit_abilities",
	"awakened_dynasty",
	"combat_doctrines",
	"reanimation_protocols",
	"oath_of_moment",
	"hail_of_bolts",
	"implacable_eradication",
	"objective_secured",
	"count_rerolls",
	"escape_rerolls",
	"hazard_rerolls",
	"damage_rerolls",
	"save_rerolls",
	"attack_rerolls",
	"movement_rerolls",
]

static func migrate(payload: Dictionary) -> Dictionary:
	var raw_version: Variant = payload.get("version", null)
	if not raw_version is int:
		return {"error": "Incompatible save version."}
	var version := int(raw_version)
	if version < MIN_VERSION or version > CURRENT_VERSION:
		return {"error": "Incompatible save version."}
	if version == CURRENT_VERSION:
		return {"error": "", "payload": payload}
	var migrated := payload.duplicate(true)
	var original_version := version
	var history: Array = []
	if migrated.get("schema_migrations", []) is Array:
		history = migrated.get("schema_migrations", []).duplicate()
	while version < CURRENT_VERSION:
		match version:
			1:
				migrated = _migrate_1_to_2(migrated)
			_:
				return {"error": "Incompatible save version."}
		history.append(version)
		version += 1
		migrated["version"] = version
	migrated["migrated_from_version"] = original_version
	migrated["schema_migrations"] = history
	return {"error": "", "payload": migrated}

static func _migrate_1_to_2(payload: Dictionary) -> Dictionary:
	var state_value: Variant = payload.get("state", {})
	var state: Dictionary = state_value if state_value is Dictionary else {}
	var stratagems_value: Variant = state.get("stratagems", {})
	var stratagems: Dictionary = stratagems_value if stratagems_value is Dictionary else {}
	var config_value: Variant = payload.get("config", {})
	if config_value is Dictionary and not config_value.is_empty():
		var config: Dictionary = config_value.duplicate(true)
		for key: String in V1_TO_V2_CONFIG_BOOL_DEFAULTS:
			if not config.has(key):
				if key == "core_stratagems":
					config[key] = state.has("stratagems")
				elif stratagems.has(key):
					config[key] = bool(stratagems.get(key, false))
				else:
					config[key] = false
		payload["config"] = config
	if not payload.has("session") or not payload.get("session") is Dictionary:
		payload["session"] = {}
	if not payload.has("journal") or not payload.get("journal") is Dictionary:
		payload["journal"] = {}
	return payload
