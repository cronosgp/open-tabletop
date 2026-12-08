class_name SegmentedControl
extends PanelContainer
## Flush horizontal pill toggle bar replacing dense dropdowns and radio stacks.

signal selected_changed(id: String)

const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiTheme = preload("res://scripts/ui/theme/ui_theme.gd")

var _row: HBoxContainer
var _buttons: Array[Button] = []
var _ids: Array[String] = []
var _selected_id: String = ""
var _disabled_all: bool = false


func _init(items: Array[Dictionary] = [], initial_id: String = "") -> void:
	add_theme_stylebox_override(&"panel", UiTheme.make_box(UiTokens.SURFACE_WELL, UiTokens.BORDER_SUBTLE, UiTokens.RADIUS_MD, 1, 4.0, 4.0))
	_row = HBoxContainer.new()
	_row.add_theme_constant_override(&"separation", 4)
	add_child(_row)
	if not items.is_empty():
		set_items(items, initial_id)


func set_items(items: Array[Dictionary], selected_id: String = "") -> void:
	for child: Node in _row.get_children():
		child.queue_free()
	_buttons.clear()
	_ids.clear()
	_selected_id = selected_id
	if _selected_id.is_empty() and not items.is_empty():
		_selected_id = str(items[0].get("id", ""))
	for i in range(items.size()):
		var spec: Dictionary = items[i]
		var id := str(spec.get("id", ""))
		var btn := Button.new()
		btn.toggle_mode = true
		btn.text = str(spec.get("label", id))
		btn.tooltip_text = str(spec.get("tip", ""))
		btn.disabled = _disabled_all or bool(spec.get("disabled", false))
		btn.button_pressed = id == _selected_id
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(0, UiTokens.CONTROL_HEIGHT_SM)
		btn.focus_mode = Control.FOCUS_ALL
		UiTheme.apply_segmented(btn)
		btn.pressed.connect(func() -> void:
			_on_button_pressed(id)
		)
		_row.add_child(btn)
		_buttons.append(btn)
		_ids.append(id)
	_wire_neighbors()


func set_selected(id: String, emit: bool = false) -> void:
	_selected_id = id
	for i in range(_buttons.size()):
		_buttons[i].set_pressed_no_signal(_ids[i] == id)
	if emit:
		selected_changed.emit(id)


func selected_id() -> String:
	return _selected_id


func set_disabled_all(disabled: bool) -> void:
	_disabled_all = disabled
	for btn: Button in _buttons:
		btn.disabled = disabled


func set_item_disabled(id: String, disabled: bool, tip: String = "") -> void:
	for i in range(_ids.size()):
		if _ids[i] == id:
			_buttons[i].disabled = _disabled_all or disabled
			if not tip.is_empty():
				_buttons[i].tooltip_text = tip


func button_for(id: String) -> Button:
	var idx := _ids.find(id)
	return _buttons[idx] if idx >= 0 else null


func _on_button_pressed(id: String) -> void:
	set_selected(id, true)


func _wire_neighbors() -> void:
	for i in range(_buttons.size()):
		var prev_btn := _buttons[(i - 1 + _buttons.size()) % _buttons.size()]
		var next_btn := _buttons[(i + 1) % _buttons.size()]
		_buttons[i].focus_neighbor_left = _buttons[i].get_path_to(prev_btn)
		_buttons[i].focus_neighbor_right = _buttons[i].get_path_to(next_btn)
