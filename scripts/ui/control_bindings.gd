extends RefCounted
## Pure keyboard-binding helpers extracted from main.gd.
## InputMap mutation stays here; HUD notice/draft refresh stays in the main scene.

static func read_from_input_map(actions: Array[String], defaults: Dictionary) -> Dictionary:
	var bindings: Dictionary = {}
	for action: String in actions:
		var action_name := StringName(action)
		var keycode := int(defaults[action])
		for input_event: InputEvent in InputMap.action_get_events(action_name):
			if input_event is InputEventKey:
				var key_event := input_event as InputEventKey
				var mapped_key := int(key_event.physical_keycode)
				if mapped_key == 0: mapped_key = int(key_event.keycode)
				if mapped_key > 0:
					keycode = mapped_key
					break
		bindings[action] = keycode
	return bindings

static func key_label(keycode: int) -> String:
	var label := OS.get_keycode_string(keycode)
	return label if not label.is_empty() else str(keycode)

static func draft_action_for_key(draft: Dictionary, actions: Array[String], keycode: int, except_action: String) -> String:
	for other_action: String in actions:
		if other_action != except_action and int(draft.get(other_action, 0)) == keycode:
			return other_action
	return ""

static func is_supported_key(keycode: int) -> bool:
	if keycode <= 0:
		return false
	return keycode not in [KEY_ESCAPE, KEY_TAB, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT, KEY_SHIFT, KEY_CTRL, KEY_ALT, KEY_META]

static func validated(value: Variant, actions: Array[String]) -> Dictionary:
	if typeof(value) != TYPE_DICTIONARY:
		return {}
	var source: Dictionary = value
	var bindings: Dictionary = {}
	for action: String in actions:
		var key_value: Variant = source.get(action, null)
		if typeof(key_value) != TYPE_INT or not is_supported_key(int(key_value)):
			return {}
		var keycode := int(key_value)
		if keycode in bindings.values():
			return {}
		bindings[action] = keycode
	for action: String in actions:
		if not external_conflict(int(bindings[action]), actions).is_empty():
			return {}
	return bindings

static func external_conflict(keycode: int, actions: Array[String]) -> String:
	for mapped_action: StringName in InputMap.get_actions():
		var mapped_name := str(mapped_action)
		if mapped_name in actions:
			continue
		for input_event: InputEvent in InputMap.action_get_events(mapped_action):
			if not input_event is InputEventKey:
				continue
			var key_event := input_event as InputEventKey
			if key_event.shift_pressed or key_event.ctrl_pressed or key_event.alt_pressed or key_event.meta_pressed:
				continue
			if int(key_event.physical_keycode) == keycode or int(key_event.keycode) == keycode:
				return mapped_name
	return ""

static func apply(bindings: Dictionary, actions: Array[String], defaults: Dictionary) -> void:
	for action: String in actions:
		var action_name := StringName(action)
		for input_event: InputEvent in InputMap.action_get_events(action_name):
			if input_event is InputEventKey:
				InputMap.action_erase_event(action_name, input_event)
		var keycode := int(bindings.get(action, defaults[action]))
		var key_event := InputEventKey.new()
		key_event.device = -1
		key_event.physical_keycode = keycode
		key_event.keycode = keycode
		InputMap.action_add_event(action_name, key_event)
