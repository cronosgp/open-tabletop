extends VBoxContainer
## Faction Actions tray section (Milestone B).
## Collapsible night-mode list of the active player's live detachment
## stratagems and interactive faction abilities, sourced from
## FactionInteractiveActions.available_actions(...). Buttons emit
## `action_requested(descriptor)`; submission goes through
## MatchCommandService.FACTION_INTERACTIVE_ACTION in the host flow.

signal action_requested(descriptor: Dictionary)
signal placement_requested(descriptor: Dictionary)
signal placement_auto_requested(descriptor: Dictionary)
signal placement_cancel_requested

const FactionInteractiveActions = preload("res://scripts/edition_11/faction_interactive_actions.gd")
const UiText = preload("res://scripts/ui/ui_text.gd")

var _header: Button
var _body: VBoxContainer
var _prompt: VBoxContainer
var _pending_descriptor: Dictionary = {}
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
	_prompt = VBoxContainer.new()
	_prompt.add_theme_constant_override("separation", 3)
	_prompt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_prompt.visible = false
	add_child(_prompt)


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
	var automated := bool(descriptor.get("automated_effect", true))
	var cost_text := " [%d CP]" % cost if cost > 0 else ""
	var log_tag := "" if automated else " · " + UiText.t("UI_FACTION_ACTION_LOG_ONLY_TAG", "Log only")
	button.text = str(descriptor.get("label", descriptor.get("action_id", ""))) + cost_text + log_tag
	var summary := str(descriptor.get("summary", ""))
	if not automated:
		var note := UiText.t(
			"UI_FACTION_ACTION_LOG_ONLY_TIP",
			"Spends CP and logs this activation in the match journal; apply its custom tabletop effect manually."
		)
		button.tooltip_text = note if summary.is_empty() else "%s\n\n%s" % [summary, note]
	else:
		button.tooltip_text = summary
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var captured := descriptor.duplicate(true)
	if not str(descriptor.get("placement_mode", "")).is_empty():
		button.pressed.connect(func(): placement_requested.emit(captured.duplicate(true)))
	else:
		button.pressed.connect(func(): action_requested.emit(captured.duplicate(true)))
	_body.add_child(button)
	_buttons.append(button)


func _clear_buttons() -> void:
	for child: Node in _body.get_children():
		child.queue_free()
	_buttons.clear()


## Inline prompt for human board placement of an immediate stratagem.
## Lives outside `_body` so refresh rebuilds never free it mid-placement.
func show_placement_prompt(descriptor: Dictionary) -> void:
	_pending_descriptor = descriptor.duplicate(true)
	_clear_prompt()
	var hint := Label.new()
	hint.text = UiText.t("UI_FACTION_PLACE_HINT", "Right-click board to place · Esc to cancel")
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.max_lines_visible = -1
	_prompt.add_child(hint)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	var auto_button := Button.new()
	auto_button.text = UiText.t("UI_FACTION_AUTO_PLACE", "Auto-place")
	auto_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	auto_button.pressed.connect(func(): placement_auto_requested.emit(_pending_descriptor.duplicate(true)))
	row.add_child(auto_button)
	var cancel_button := Button.new()
	cancel_button.text = UiText.t("UI_FACTION_CANCEL_PLACE", "Cancel")
	cancel_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cancel_button.pressed.connect(func(): placement_cancel_requested.emit())
	row.add_child(cancel_button)
	_prompt.add_child(row)
	_prompt.visible = true


func clear_placement_prompt() -> void:
	_pending_descriptor = {}
	_clear_prompt()
	_prompt.visible = false


func _clear_prompt() -> void:
	for child: Node in _prompt.get_children():
		child.queue_free()


func action_count() -> int:
	var count := 0
	for descriptor: Dictionary in _descriptors:
		count += 1
	return count


func descriptor_at(index: int) -> Dictionary:
	return _descriptors[index] if index >= 0 and index < _descriptors.size() else {}
