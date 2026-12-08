class_name ConfirmModal
extends Control
## Centered elevated modal dialog for End-Phase confirmation, Quit, Overwrite, and Destructive actions.

signal confirmed(suppress_future: bool)
signal cancelled

const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiTheme = preload("res://scripts/ui/theme/ui_theme.gd")

var _backdrop: ColorRect
var _card: PanelContainer
var _title: Label
var _body: Label
var _suppress_check: CheckBox
var _cancel_button: Button
var _confirm_button: Button


func _init() -> void:
	visible = false
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 90

	_backdrop = ColorRect.new()
	_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_backdrop.color = UiTokens.BACKDROP_DIM
	add_child(_backdrop)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	_card = PanelContainer.new()
	_card.theme_type_variation = &"ElevatedPanel"
	_card.custom_minimum_size = Vector2(440, 0)
	center.add_child(_card)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override(&"separation", 12)
	_card.add_child(vbox)

	_title = Label.new()
	UiTheme.apply_display_font(_title, 22, true)
	vbox.add_child(_title)

	_body = Label.new()
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UiTheme.apply_text_style(_body, UiTokens.TEXT_BODY, "regular", UiTokens.INK_SECONDARY)
	vbox.add_child(_body)

	_suppress_check = CheckBox.new()
	_suppress_check.visible = false
	_suppress_check.text = "Don't ask again for unacted units"
	_suppress_check.focus_mode = Control.FOCUS_ALL
	vbox.add_child(_suppress_check)

	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_END
	footer.add_theme_constant_override(&"separation", 10)
	vbox.add_child(footer)

	_cancel_button = Button.new()
	_cancel_button.text = "Cancel"
	_cancel_button.custom_minimum_size = Vector2(110, UiTokens.CONTROL_HEIGHT)
	_cancel_button.focus_mode = Control.FOCUS_ALL
	UiTheme.apply_action(_cancel_button)
	_cancel_button.pressed.connect(_on_cancel)
	footer.add_child(_cancel_button)

	_confirm_button = Button.new()
	_confirm_button.text = "Confirm"
	_confirm_button.custom_minimum_size = Vector2(140, UiTokens.CONTROL_HEIGHT)
	_confirm_button.focus_mode = Control.FOCUS_ALL
	UiTheme.apply_primary(_confirm_button)
	_confirm_button.pressed.connect(_on_confirm)
	footer.add_child(_confirm_button)


func open_dialog(title_text: String, body_text: String, confirm_label: String = "Confirm", cancel_label: String = "Stay", danger: bool = false, suppress_label: String = "") -> void:
	_title.text = title_text
	_body.text = body_text
	_confirm_button.text = confirm_label
	_cancel_button.text = cancel_label
	if danger:
		UiTheme.apply_danger(_confirm_button)
	else:
		UiTheme.apply_primary(_confirm_button)
	_suppress_check.visible = not suppress_label.is_empty()
	if not suppress_label.is_empty():
		_suppress_check.text = suppress_label
	_suppress_check.set_pressed_no_signal(false)
	visible = true
	_cancel_button.grab_focus()


func close_dialog() -> void:
	visible = false


func _on_confirm() -> void:
	var suppress := _suppress_check.visible and _suppress_check.button_pressed
	visible = false
	confirmed.emit(suppress)


func _on_cancel() -> void:
	visible = false
	cancelled.emit()
