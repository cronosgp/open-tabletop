class_name WeaponTable
extends VBoxContainer
## Tabletop-grade horizontal weapon profile table replacing 3x2 nested mini-grids.

const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiTheme = preload("res://scripts/ui/theme/ui_theme.gd")

const COLS := [
	{"key": "name", "label": "WEAPON", "weight": 2.4, "align": HORIZONTAL_ALIGNMENT_LEFT},
	{"key": "range", "label": "RNG", "weight": 0.7, "align": HORIZONTAL_ALIGNMENT_CENTER},
	{"key": "attacks", "label": "A", "weight": 0.55, "align": HORIZONTAL_ALIGNMENT_CENTER},
	{"key": "skill", "label": "BS/WS", "weight": 0.65, "align": HORIZONTAL_ALIGNMENT_CENTER},
	{"key": "strength", "label": "S", "weight": 0.5, "align": HORIZONTAL_ALIGNMENT_CENTER},
	{"key": "ap", "label": "AP", "weight": 0.55, "align": HORIZONTAL_ALIGNMENT_CENTER},
	{"key": "damage", "label": "D", "weight": 0.55, "align": HORIZONTAL_ALIGNMENT_CENTER},
]


func _init() -> void:
	add_theme_constant_override(&"separation", 2)


func set_weapons(section_title: String, weapons: Array) -> void:
	for child: Node in get_children():
		child.queue_free()
	if not section_title.is_empty():
		var sec := Label.new()
		sec.text = section_title.to_upper()
		UiTheme.apply_text_style(sec, UiTokens.TEXT_CAPTION, "semibold", UiTokens.INK_SECONDARY)
		add_child(sec)
	if weapons.is_empty():
		var empty := Label.new()
		empty.text = "None"
		UiTheme.apply_text_style(empty, UiTokens.TEXT_CAPTION, "regular", UiTokens.INK_MUTED)
		add_child(empty)
		return

	var hdr_panel := PanelContainer.new()
	hdr_panel.add_theme_stylebox_override(&"panel", UiTheme.make_box(UiTokens.SURFACE_WELL, UiTokens.BORDER_SUBTLE, UiTokens.RADIUS_SM, 1, 8.0, 5.0))
	add_child(hdr_panel)
	var hdr_row := HBoxContainer.new()
	hdr_row.add_theme_constant_override(&"separation", 4)
	hdr_panel.add_child(hdr_row)
	for col: Dictionary in COLS:
		var lbl := Label.new()
		lbl.text = str(col.label)
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.size_flags_stretch_ratio = float(col.weight)
		lbl.horizontal_alignment = int(col.align) as HorizontalAlignment
		UiTheme.apply_text_style(lbl, 11, "semibold", UiTokens.INK_MUTED)
		hdr_row.add_child(lbl)

	for i in range(weapons.size()):
		var w: Dictionary = weapons[i]
		var row_bg := UiTokens.SURFACE_RAISED if i % 2 == 0 else UiTokens.SURFACE_BASE_SOLID
		var row_panel := PanelContainer.new()
		row_panel.add_theme_stylebox_override(&"panel", UiTheme.make_box(row_bg, UiTokens.BORDER_SUBTLE, UiTokens.RADIUS_SM, 1, 8.0, 6.0))
		add_child(row_panel)

		var row_vbox := VBoxContainer.new()
		row_vbox.add_theme_constant_override(&"separation", 2)
		row_panel.add_child(row_vbox)

		var line := HBoxContainer.new()
		line.add_theme_constant_override(&"separation", 4)
		row_vbox.add_child(line)
		for col: Dictionary in COLS:
			var key := str(col.key)
			var val := str(w.get(key, "-"))
			var lbl := Label.new()
			lbl.text = val
			lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			lbl.size_flags_stretch_ratio = float(col.weight)
			lbl.horizontal_alignment = int(col.align) as HorizontalAlignment
			lbl.clip_text = key != "name"
			if key == "name":
				lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				UiTheme.apply_text_style(lbl, UiTokens.TEXT_CAPTION, "semibold", UiTokens.INK_PRIMARY)
			else:
				UiTheme.apply_text_style(lbl, UiTokens.TEXT_CAPTION, "medium", UiTokens.INK_PRIMARY if key != "ap" else UiTokens.INFO)
			line.add_child(lbl)

		var kw := str(w.get("keywords", w.get("abilities", ""))).strip_edges()
		if not kw.is_empty():
			var kw_lbl := Label.new()
			kw_lbl.text = kw
			kw_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			UiTheme.apply_text_style(kw_lbl, 11, "regular", UiTokens.GOLD_BRIGHT)
			row_vbox.add_child(kw_lbl)
