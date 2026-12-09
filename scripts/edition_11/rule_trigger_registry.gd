extends RefCounted
## Declarative rule trigger registry for phase, movement, and combat hooks.
## Zero edition_11 preloads so it sits at the base of the rules DAG.

static var _handlers: Dictionary = {}

static func register(event_name: String, handler_id: String, callback: Callable, priority: int = 100) -> void:
	if event_name.is_empty() or handler_id.is_empty() or not callback.is_valid():
		return
	var bucket: Array = _handlers.get(event_name, [])
	var updated: Array = []
	for entry: Variant in bucket:
		if entry is Dictionary and str(entry.get("id", "")) == handler_id:
			continue
		updated.append(entry)
	updated.append({
		"id": handler_id,
		"priority": priority,
		"callback": callback,
	})
	updated.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var pa := int(a.get("priority", 100))
		var pb := int(b.get("priority", 100))
		if pa != pb:
			return pa < pb
		return str(a.get("id", "")) < str(b.get("id", ""))
	)
	_handlers[event_name] = updated

static func unregister(event_name: String, handler_id: String) -> void:
	if not _handlers.has(event_name):
		return
	var updated: Array = []
	for entry: Variant in _handlers[event_name]:
		if entry is Dictionary and str(entry.get("id", "")) != handler_id:
			updated.append(entry)
	if updated.is_empty():
		_handlers.erase(event_name)
	else:
		_handlers[event_name] = updated

static func clear_all() -> void:
	_handlers.clear()

static func registered_ids(event_name: String) -> Array[String]:
	var ids: Array[String] = []
	for entry: Variant in _handlers.get(event_name, []):
		if entry is Dictionary:
			ids.append(str(entry.get("id", "")))
	return ids

static func emit_phase_event(event_name: String, state: Dictionary) -> void:
	for entry: Variant in _handlers.get(event_name, []):
		if not entry is Dictionary:
			continue
		var cb: Variant = entry.get("callback", Callable())
		if cb is Callable and (cb as Callable).is_valid():
			(cb as Callable).call(state)

static func collect_int_modifier(event_name: String, args: Array) -> int:
	var total := 0
	for entry: Variant in _handlers.get(event_name, []):
		if not entry is Dictionary:
			continue
		var cb: Variant = entry.get("callback", Callable())
		if cb is Callable and (cb as Callable).is_valid():
			total += int((cb as Callable).callv(args))
	return total

static func combine_reroll(event_name: String, base_mode: String, args: Array) -> String:
	var mode := base_mode
	for entry: Variant in _handlers.get(event_name, []):
		if not entry is Dictionary:
			continue
		var cb: Variant = entry.get("callback", Callable())
		if cb is Callable and (cb as Callable).is_valid():
			var incoming := str((cb as Callable).callv(args))
			if mode == "all" or incoming == "all":
				mode = "all"
			elif mode == "ones" or incoming == "ones":
				mode = "ones"
	return mode

static func apply_weapon_bonuses(state: Dictionary, squad: int, model: int, target_squad: int, melee: bool, profile_dict: Dictionary) -> void:
	for entry: Variant in _handlers.get("weapon_bonuses", []):
		if not entry is Dictionary:
			continue
		var cb: Variant = entry.get("callback", Callable())
		if cb is Callable and (cb as Callable).is_valid():
			(cb as Callable).call(state, squad, model, target_squad, melee, profile_dict)
