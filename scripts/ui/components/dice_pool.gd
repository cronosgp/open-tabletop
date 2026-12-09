class_name DicePool
extends HFlowContainer
## Elevated interactive dice display with color+glyph outcome framing and clear selection.

signal die_selected(index: int)

const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiTheme = preload("res://scripts/ui/theme/ui_theme.gd")

var buttons: Array[Button] = []


func _init() -> void:
	add_theme_constant_override(&"h_separation", 8)
	add_theme_constant_override(&"v_separation", 8)


func set_dice(dice: Array, selected_index: int = -1, interactive: bool = false, threshold: int = 0) -> void:
	for child: Node in get_children():
		child.queue_free()
	buttons.clear()
	for i in range(dice.size()):
		var entry: Variant = dice[i]
		var value := int(entry.get("value", entry)) if entry is Dictionary else int(entry)
		var crit := bool(entry.get("crit", false)) if entry is Dictionary else (value == 6)
		var passed := bool(entry.get("pass", threshold > 0 and value >= threshold)) if entry is Dictionary else (threshold > 0 and value >= threshold)
		var failed := bool(entry.get("fail", threshold > 0 and value < threshold)) if entry is Dictionary else (threshold > 0 and value < threshold)
		var is_sel := i == selected_index

		var btn := Button.new()
		btn.text = "%d" % value
		btn.custom_minimum_size = Vector2(52, 52)
		btn.toggle_mode = true
		btn.set_pressed_no_signal(is_sel)
		btn.disabled = not interactive
		btn.focus_mode = Control.FOCUS_ALL if interactive else Control.FOCUS_NONE
		UiTheme.apply_display_font(btn, 24, true)

		var accent := UiTokens.GOLD_BRIGHT if crit else (UiTokens.OK if passed else (UiTokens.DANGER if failed else UiTokens.BORDER_STRONG))
		var bg := UiTokens.SURFACE_ACTIVE if is_sel else (UiTokens.OK_BG if passed else (UiTokens.DANGER_BG if failed else UiTokens.SURFACE_RAISED))
		var border := UiTokens.GOLD_BRIGHT if is_sel else accent
		var box := UiTheme.make_box(bg, border, UiTokens.RADIUS_MD, 2 if is_sel or crit else 1, 6.0, 4.0)
		btn.add_theme_stylebox_override(&"normal", box)
		btn.add_theme_stylebox_override(&"disabled", box)
		btn.add_theme_stylebox_override(&"hover", UiTheme.make_box(UiTokens.SURFACE_CARD, UiTokens.GOLD_BRIGHT, UiTokens.RADIUS_MD, 2, 6.0, 4.0))
		btn.add_theme_stylebox_override(&"pressed", UiTheme.make_box(UiTokens.SURFACE_ACTIVE, UiTokens.GOLD_BRIGHT, UiTokens.RADIUS_MD, 2, 6.0, 4.0))
		btn.add_theme_color_override(&"font_color", UiTokens.GOLD_BRIGHT if crit else (UiTokens.OK if passed else (UiTokens.DANGER if failed else UiTokens.INK_PRIMARY)))
		btn.add_theme_color_override(&"font_disabled_color", UiTokens.GOLD_BRIGHT if crit else (UiTokens.OK if passed else (UiTokens.DANGER if failed else UiTokens.INK_PRIMARY)))
		btn.pressed.connect(func() -> void: die_selected.emit(i))
		add_child(btn)
		buttons.append(btn)
