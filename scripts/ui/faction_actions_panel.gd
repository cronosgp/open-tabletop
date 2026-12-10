extends VBoxContainer
## Faction Actions tray section (Milestone B).
## Collapsible night-mode list of the active player's live detachment
## stratagems and interactive faction abilities, sourced from
## FactionInteractiveActions.available_actions(...). Buttons emit
## `action_requested(descriptor)`; submission goes through
## MatchCommandService.FACTION_INTERACTIVE_ACTION in the host flow.

signal action_requested(descriptor: Dictionary)

const FactionInteractiveActions = preload("res://scripts/edition_11/faction_interactive_actions.gd")
const UiText = preload("res://scripts/ui/ui_text.gd")

var _header: Button
var _body: VBoxContainer
var _buttons: Array[Button] = []
var _descriptors: Array[Dictionary] = []
var _open := true


func _ready() -> void:
	add_theme_constant_override("separation", 4)
	focus_mode = Control.FOCUS_NONE
	_header = Button.new()
	_header.text = "− " + UiText.t("UI_FACTION_ACTIONS_TITLE", "Faction actions")
	_header.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_header.toggle_mode = true
	_header.button_pressed = true
	_header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_header.toggled.connect(func(open: bool):
		_open = open
		_body.visible = open
		_header.text = ("− " if open else "+ ") + UiText.t("UI_FACTION_ACTIONS_TITLE", "Faction actions")
	)
	add_child(_header)
	_body = VBoxContainer.new()
	_body.add_theme_constant_override("separation", 3)
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(_body)


## Rebuild the action list for `player`. When `selected_squad` >= 0 only
## actions targeting that squad (or squad-agnostic actions) are shown.
func refresh_actions(state: Dictionary, player: int, selected_squad: int = -1) -> void:
	_clear_buttons()
	_descriptors.clear()
	if state.is_empty() or player not in [1, 2]:
		_show_empty()
		return
	var rows := FactionInteractiveActions.available_actions(state, player)
	for row: Dictionary in rows:
		var squad := int(row.get("squad", -1))
		if selected_squad >= 0 and squad >= 0 and squad != selected_squad:
			continue
		_descriptors.append(row)
	if _descriptors.is_empty():
		_show_empty()
		return
	var stratagems: Array[Dictionary] = []
	var abilities: Array[Dictionary] = []
	for descriptor: Dictionary in _descriptors:
		if str(descriptor.get("source_kind", "")) == FactionInteractiveActions.SOURCE_STRATAGEM:
			stratagems.append(descriptor)
		else:
			abilities.append(descriptor)
	if not stratagems.is_empty():
		_add_section(UiText.t("UI_FACTION_ACTIONS_STRATAGEMS", "Detachment stratagems"))
		for descriptor2: Dictionary in stratagems:
			_add_action_button(descriptor2)
	if not abilities.is_empty():
		_add_section(UiText.t("UI_FACTION_ACTIONS_ABILITIES", "Faction abilities"))
		for descriptor3: Dictionary in abilities:
			_add_action_button(descriptor3)


func _show_empty() -> void:
	var label := Label.new()
	label.text = UiText.t("UI_FACTION_ACTIONS_EMPTY", "No faction actions available in this phase.")
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.max_lines_visible = -1
	_body.add_child(label)


func _add_section(title_text: String) -> void:
	var label := Label.new()
	label.text = title_text
	label.add_theme_font_size_override("font_size", 12)
	_body.add_child(label)


func _add_action_button(descriptor: Dictionary) -> void:
	var button := Button.new()
	var cost := int(descriptor.get("cp_cost", 0))
	var cost_text := " [%d CP]" % cost if cost > 0 else ""
	button.text = str(descriptor.get("label", descriptor.get("action_id", ""))) + cost_text
	button.tooltip_text = str(descriptor.get("summary", ""))
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(func(): action_requested.emit(descriptor.duplicate(true)))
	_body.add_child(button)
	_buttons.append(button)


func _clear_buttons() -> void:
	for child: Node in _body.get_children():
		child.queue_free()
	_buttons.clear()


func action_count() -> int:
	var count := 0
	for descriptor: Dictionary in _descriptors:
		count += 1
	return count


func descriptor_at(index: int) -> Dictionary:
	return _descriptors[index] if index >= 0 and index < _descriptors.size() else {}
