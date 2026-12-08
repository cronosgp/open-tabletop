class_name EmptyState
extends CenterContainer
## Clear, reassuring empty state card with optional quick CTA when a list has no items.

signal action_pressed

const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiTheme = preload("res://scripts/ui/theme/ui_theme.gd")

var _title: Label
var _message: Label
var _cta: Button


func _init(title_text: String = "Nothing here yet", message_text: String = "", cta_label: String = "") -> void:
	var box := PanelContainer.new()
	box.theme_type_variation = &"FlatPanel"
	box.custom_minimum_size = Vector2(280, 0)
	add_child(box)

	var col := VBoxContainer.new()
	col.add_theme_constant_override(&"separation", 8)
	box.add_child(col)

	_title = Label.new()
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.apply_text_style(_title, UiTokens.TEXT_H3, "semibold", UiTokens.INK_PRIMARY)
	col.add_child(_title)

	_message = Label.new()
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UiTheme.apply_text_style(_message, UiTokens.TEXT_CAPTION, "regular", UiTokens.INK_SECONDARY)
	col.add_child(_message)

	_cta = Button.new()
	_cta.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_cta.focus_mode = Control.FOCUS_ALL
	UiTheme.apply_action(_cta)
	_cta.pressed.connect(func() -> void: action_pressed.emit())
	col.add_child(_cta)

	configure(title_text, message_text, cta_label)


func configure(title_text: String, message_text: String = "", cta_label: String = "") -> void:
	_title.text = title_text
	_message.text = message_text
	_message.visible = not message_text.is_empty()
	_cta.text = cta_label
	_cta.visible = not cta_label.is_empty()
