extends VBoxContainer
## Keyboard-accessible reference for the weapon abilities already defined by KeywordGlossary.

const KeywordGlossary = preload("res://scripts/edition_11/keyword_glossary.gd")
const WorkspaceTheme = preload("res://scripts/ui/workspace_theme.gd")
const UiText = preload("res://scripts/ui/ui_text.gd")

var _toggle: Button
var _content: RichTextLabel

func _ready() -> void:
	theme = WorkspaceTheme.create()
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_toggle = Button.new()
	_toggle.text = UiText.t("UI_GLOSSARY_SHOW", "Show weapon ability glossary")
	_toggle.tooltip_text = UiText.t("UI_GLOSSARY_TOOLTIP", "Browse Core Rules summaries for recognized weapon traits. Match support still determines which effects are resolved.")
	_toggle.toggle_mode = true
	_toggle.focus_mode = Control.FOCUS_ALL
	_toggle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_toggle.clip_text = false
	_toggle.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	_toggle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	WorkspaceTheme.decorate_button(_toggle, "guide")
	_toggle.toggled.connect(_set_expanded)
	add_child(_toggle)

	_content = RichTextLabel.new()
	_content.bbcode_enabled = false
	_content.fit_content = true
	_content.scroll_active = false
	_content.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_content.focus_mode = Control.FOCUS_ALL
	_content.selection_enabled = true
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_theme_stylebox_override("normal", WorkspaceTheme.box(WorkspaceTheme.ELEVATED, WorkspaceTheme.BORDER, 8, 1, 3))
	_content.add_theme_stylebox_override("focus", WorkspaceTheme.box(WorkspaceTheme.ELEVATED, WorkspaceTheme.GOLD_HIGHLIGHT, 8, 2, 3))
	_content.text = KeywordGlossary.describe_supported_weapon_glossary()
	_content.visible = false
	add_child(_content)

func _set_expanded(expanded: bool) -> void:
	_content.visible = expanded
	_toggle.text = UiText.t("UI_GLOSSARY_HIDE", "Hide weapon ability glossary") if expanded else UiText.t("UI_GLOSSARY_SHOW", "Show weapon ability glossary")

func apply_localization() -> void:
	if _toggle != null:
		_toggle.text = UiText.t("UI_GLOSSARY_HIDE", "Hide weapon ability glossary") if _content != null and _content.visible else UiText.t("UI_GLOSSARY_SHOW", "Show weapon ability glossary")
		_toggle.tooltip_text = UiText.t("UI_GLOSSARY_TOOLTIP", "Browse Core Rules summaries for recognized weapon traits. Match support still determines which effects are resolved.")
