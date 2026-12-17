extends RefCounted
## Declarative rule trigger registry for phase, movement, and combat hooks.
## Zero edition_11 preloads so it sits at the base of the rules DAG.

static var _handlers: Dictionary = {}

static func _bucket(event_name: String) -> Array:
	var bucket_value: Variant = _handlers.get(event_name, [])
	if bucket_value is Array:
		var bucket: Array = bucket_value
		return bucket
	return []

static func register(event_name: String, handler_id: String, callback: Callable, priority: int = 100) -> void:
	if event_name.is_empty() or handler_id.is_empty() or not callback.is_valid():
		return
	var bucket: Array = _bucket(event_name)
	var updated: Array = []
	for entry_value: Variant in bucket:
		if entry_value is Dictionary:
			var entry: Dictionary = entry_value
			if str(entry.get("id", "")) == handler_id:
				continue
		updated.append(entry_value)
	updated.append({
		"id": handler_id,
		"priority": priority,
		"callback": callback,
	})
	updated.sort_custom(func(a_value: Dictionary, b_value: Dictionary) -> bool:
		var pa := int(a_value.get("priority", 100))
		var pb := int(b_value.get("priority", 100))
		if pa != pb:
			return pa < pb
		return str(a_value.get("id", "")) < str(b_value.get("id", ""))
	)
	_handlers[event_name] = updated

static func unregister(event_name: String, handler_id: String) -> void:
	if not _handlers.has(event_name):
		return
	var updated: Array = []
	for entry_value: Variant in _bucket(event_name):
		if entry_value is Dictionary:
			var entry: Dictionary = entry_value
			if str(entry.get("id", "")) == handler_id:
				continue
		updated.append(entry_value)
	if updated.is_empty():
		_handlers.erase(event_name)
	else:
		_handlers[event_name] = updated

static func clear_all() -> void:
	_handlers.clear()

static func registered_ids(event_name: String) -> Array[String]:
	var ids: Array[String] = []
	for entry_value: Variant in _bucket(event_name):
		if entry_value is Dictionary:
			var entry: Dictionary = entry_value
			ids.append(str(entry.get("id", "")))
	return ids

static func emit_phase_event(event_name: String, state: Dictionary) -> void:
	for entry_value: Variant in _bucket(event_name):
		if not entry_value is Dictionary:
			continue
		var entry: Dictionary = entry_value
		var cb_value: Variant = entry.get("callback", null)
		if cb_value is Callable:
			var cb: Callable = cb_value
			if cb.is_valid():
				cb.call(state)

static func collect_int_modifier(event_name: String, args: Array) -> int:
	var total := 0
	for entry_value: Variant in _bucket(event_name):
		if not entry_value is Dictionary:
			continue
		var entry: Dictionary = entry_value
		var cb_value: Variant = entry.get("callback", null)
		if cb_value is Callable:
			var cb: Callable = cb_value
			if cb.is_valid():
				total += int(cb.callv(args))
	return total

static func combine_reroll(event_name: String, base_mode: String, args: Array) -> String:
	var mode := base_mode
	for entry_value: Variant in _bucket(event_name):
		if not entry_value is Dictionary:
			continue
		var entry: Dictionary = entry_value
		var cb_value: Variant = entry.get("callback", null)
		if cb_value is Callable:
			var cb: Callable = cb_value
			if cb.is_valid():
				var incoming := str(cb.callv(args))
				if mode == "all" or incoming == "all":
					mode = "all"
				elif mode == "ones" or incoming == "ones":
					mode = "ones"
	return mode

static func apply_weapon_bonuses(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool, profile_dict: Dictionary) -> void:
	for entry_value: Variant in _bucket("weapon_bonuses"):
		if not entry_value is Dictionary:
			continue
		var entry: Dictionary = entry_value
		var cb_value: Variant = entry.get("callback", null)
		if cb_value is Callable:
			var cb: Callable = cb_value
			if cb.is_valid():
				cb.call(state, squad, model, target_squad, melee, profile_dict)
