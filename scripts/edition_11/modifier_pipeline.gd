extends RefCounted
## Layered 11e modifier pipeline (industry item #1).
## Zero edition_11 preloads: sits at the base of the rules DAG.
## Order: Base -> Set -> Multiply -> Divide -> Add/Sub -> Clamp (net cap, then stat bounds).
## Deterministic tie-break inside a layer: source_id, then label.

const LAYER_SET := 10
const LAYER_MULTIPLY := 20
const LAYER_DIVIDE := 30
const LAYER_ADD := 40

static func create(stat_name: String, base_value: int, min_val: int, max_val: int, net_cap: int = 0) -> Dictionary:
	return {
		"stat": stat_name,
		"base": base_value,
		"min_val": min_val,
		"max_val": max_val,
		"net_cap": net_cap,
		"entries": [],
	}

static func add_entry(pipe: Dictionary, source_id: String, label: String, layer: int, value: Variant, note: String = "") -> void:
	var entries: Array
	if not pipe.has("entries") or not pipe["entries"] is Array:
		entries = []
		pipe["entries"] = entries
	else:
		var existing: Variant = pipe["entries"]
		entries = existing
	entries.append({
		"source_id": source_id,
		"label": label,
		"layer": layer,
		"value": value,
		"note": note,
	})

static func _sorted_entries(entries: Array) -> Array:
	var ordered := entries.duplicate()
	ordered.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var la := int(a.get("layer", LAYER_ADD))
		var lb := int(b.get("layer", LAYER_ADD))
		if la != lb:
			return la < lb
		var sa := str(a.get("source_id", ""))
		var sb := str(b.get("source_id", ""))
		if sa != sb:
			return sa < sb
		return str(a.get("label", "")) < str(b.get("label", ""))
	)
	return ordered

static func evaluate(pipe: Dictionary, ignore_negative: bool = false, ignore_all: bool = false) -> Dictionary:
	var stat_name := str(pipe.get("stat", ""))
	var base_value := int(pipe.get("base", 0))
	var min_val := int(pipe.get("min_val", -1000000))
	var max_val := int(pipe.get("max_val", 1000000))
	var net_cap := int(pipe.get("net_cap", 0))
	var entries: Array = _sorted_entries(pipe.get("entries", []) if pipe.get("entries", []) is Array else [])
	if ignore_all:
		var ignored_final := clampi(base_value, min_val, max_val)
		return {
			"stat": stat_name,
			"base": base_value,
			"raw_delta": 0,
			"clamped_delta": 0,
			"final": ignored_final,
			"clamped": ignored_final != base_value,
			"ignored": true,
			"entries": entries,
		}
	var current: float = float(base_value)
	for entry_variant: Variant in entries:
		if not entry_variant is Dictionary:
			continue
		var entry: Dictionary = entry_variant
		var layer := int(entry.get("layer", LAYER_ADD))
		var raw_value: Variant = entry.get("value", 0)
		if not (raw_value is int or raw_value is float or raw_value is bool):
			continue
		var value: float = float(raw_value)
		if ignore_negative and layer == LAYER_ADD and value < 0.0:
			continue
		if ignore_negative and layer == LAYER_MULTIPLY and value < 1.0:
			continue
		match layer:
			LAYER_SET:
				current = value
			LAYER_MULTIPLY:
				current = current * value
			LAYER_DIVIDE:
				if value != 0.0:
					current = current / value
			_:
				current = current + value
	var unclamped: int = int(round(current))
	var raw_delta: int = unclamped - base_value
	var clamped_delta: int = raw_delta
	if net_cap > 0:
		clamped_delta = clampi(raw_delta, -net_cap, net_cap)
	var final_value: int = clampi(base_value + clamped_delta, min_val, max_val)
	var clamped: bool = clamped_delta != raw_delta or final_value != base_value + clamped_delta
	return {
		"stat": stat_name,
		"base": base_value,
		"raw_delta": raw_delta,
		"clamped_delta": clamped_delta,
		"final": final_value,
		"clamped": clamped,
		"ignored": false,
		"entries": entries,
	}

static func hit_pipe() -> Dictionary:
	return create("hit_roll", 0, -1, 1, 1)

static func wound_pipe() -> Dictionary:
	return create("wound_roll", 0, -1, 1, 1)

static func save_pipe(save_target: int) -> Dictionary:
	return create("save", save_target, 2, 7, 0)

static func ap_pipe(base_ap: int) -> Dictionary:
	return create("ap", base_ap, -6, 0, 0)

static func strength_pipe(base_strength: int) -> Dictionary:
	return create("strength", base_strength, 1, 1000000, 0)

static func damage_pipe(base_damage: int) -> Dictionary:
	return create("damage", base_damage, 1, 1000000, 0)

static func skill_pipe(base_skill: int) -> Dictionary:
	return create("skill", base_skill, 2, 6, 0)

static func chip_text(entry: Dictionary) -> String:
	var value: Variant = entry.get("value", 0)
	var label := str(entry.get("label", entry.get("source_id", "")))
	if value is int or value is float:
		var iv := int(value)
		if entry.get("layer", LAYER_ADD) == LAYER_ADD:
			return "%s %+d" % [label, iv]
		return "%s %s" % [label, str(value)]
	return "%s: %s" % [label, str(value)]
