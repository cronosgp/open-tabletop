extends CanvasLayer
## Docked UI panel for the 3D Battlefield Editor (Top Toolbar, Object/Map Left Dock, Inspector/Validation Right Dock).
## Presentation & user-intent capture only; delegates all map mutations and validation to BattlefieldEditor.

const WorkspaceTheme = preload("res://scripts/ui/workspace_theme.gd")
const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiTheme = preload("res://scripts/ui/theme/ui_theme.gd")
const UiText = preload("res://scripts/ui/ui_text.gd")
const Catalog = preload("res://scripts/edition_11/map_object_catalog.gd")
const BattlefieldMap = preload("res://scripts/edition_11/battlefield_map.gd")

var editor: Node3D

var top_bar: PanelContainer
var _dock_row: HBoxContainer
var _center_spacer: Control
var name_edit: LineEdit
var deployment_picker: OptionButton
var board_theme_picker: OptionButton
var symmetry_picker: OptionButton
var snap_picker: OptionButton
var grid_button: Button
var undo_button: Button
var redo_button: Button
var geometry_overlay_toggle: Button
var decorations_toggle: Button
var save_button: Button
var export_button: Button
var import_button: Button
var close_button: Button
var status_label: Label

var left_dock: PanelContainer
var left_tabs: TabContainer
var group_picker: OptionButton
var catalog_list: ItemList
var placement_status_label: Label
var cancel_place_button: Button

var preset_picker: OptionButton
var clone_preset_button: Button
var new_blank_button: Button
var saved_maps_list: ItemList
var load_map_button: Button
var delete_map_button: Button

var right_dock: PanelContainer
var inspector_empty_label: Label
var inspector_box: VBoxContainer
var obj_label_edit: LineEdit
var obj_x_spin: SpinBox
var obj_z_spin: SpinBox
var obj_rot_spin: SpinBox
var rot_buttons: Dictionary = {}
var rules_summary_label: Label
var surface_height_rows: VBoxContainer
var visual_style_picker: OptionButton
var apply_style_all_button: Button
var duplicate_obj_button: Button
var delete_obj_button: Button

var validation_badge: Label
var hash_label: Label
var metrics_label: Label
var issues_list: ItemList

var _catalog_entries: Array[Dictionary] = []
var _saved_maps: Array[Dictionary] = []
var _current_issues: Array[Dictionary] = []
var _suppress_inspector_signals := false
var _suppress_top_signals := false

func build(host_editor: Node3D) -> void:
	editor = host_editor
	layer = 15
	var root_margin := MarginContainer.new()
	root_margin.name = "EditorUiRoot"
	root_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		root_margin.add_theme_constant_override("margin_" + side, 8)
	root_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_margin.theme = WorkspaceTheme.create()
	add_child(root_margin)

	var outer_vbox := VBoxContainer.new()
	outer_vbox.add_theme_constant_override("separation", 8)
	outer_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_margin.add_child(outer_vbox)

	_build_top_bar(outer_vbox)

	_dock_row = HBoxContainer.new()
	_dock_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_dock_row.add_theme_constant_override("separation", 8)
	_dock_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	outer_vbox.add_child(_dock_row)

	_build_left_dock(_dock_row)
	_center_spacer = Control.new()
	_center_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_center_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dock_row.add_child(_center_spacer)
	_build_right_dock(_dock_row)
	_refresh_catalog_list()

func _build_top_bar(parent: Control) -> void:
	top_bar = PanelContainer.new()
	top_bar.name = "EditorTopBar"
	top_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.add_theme_stylebox_override("panel", UiTheme.make_box(UiTokens.SURFACE_MODAL, UiTokens.border_default(), UiTokens.RADIUS_MD, 1, 12, 8, 6))
	parent.add_child(top_bar)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	top_bar.add_child(vbox)

	var row1 := HFlowContainer.new()
	row1.add_theme_constant_override("h_separation", 8)
	row1.add_theme_constant_override("v_separation", 4)
	vbox.add_child(row1)

	var title := Label.new()
	title.text = UiText.t("UI_EDITOR_TITLE", "BATTLEFIELD EDITOR")
	title.add_theme_font_size_override("font_size", 15)
	title.add_theme_color_override("font_color", WorkspaceTheme.GOLD_HIGHLIGHT)
	row1.add_child(title)

	name_edit = LineEdit.new()
	name_edit.name = "MapNameEdit"
	name_edit.placeholder_text = UiText.t("UI_EDITOR_NAME_PLACEHOLDER", "Battlefield name")
	name_edit.custom_minimum_size = Vector2(180, 32)
	name_edit.text_submitted.connect(func(new_text: String): editor.set_map_name(new_text))
	name_edit.focus_exited.connect(func(): editor.set_map_name(name_edit.text))
	row1.add_child(name_edit)

	deployment_picker = OptionButton.new()
	deployment_picker.name = "DeploymentMapPicker"
	deployment_picker.custom_minimum_size = Vector2(190, 32)
	for dep_id: String in ["hammer-and-anvil", "dawn-of-war", "search-and-destroy", "crucible-of-battle", "sweeping-engagement", "tipping-point", "sandbox-incursion"]:
		var spec := BattlefieldMap.deployment_spec(dep_id)
		deployment_picker.add_item(str(spec.name))
		deployment_picker.set_item_metadata(deployment_picker.item_count - 1, dep_id)
	deployment_picker.item_selected.connect(func(idx: int):
		if _suppress_top_signals: return
		editor.set_deployment_map(str(deployment_picker.get_item_metadata(idx)))
	)
	row1.add_child(deployment_picker)

	board_theme_picker = OptionButton.new()
	board_theme_picker.name = "BoardThemePicker"
	board_theme_picker.custom_minimum_size = Vector2(148, 32)
	board_theme_picker.tooltip_text = UiText.t("UI_EDITOR_BOARD_THEME_TIP", "Battle mat visual theme (cosmetic only — no rules effect).")
	for entry: Array in [
		["ferrocrete_ruins", "Mat: Ferrocrete Ruins"],
		["tactical_slate", "Mat: Tactical Slate"],
		["ash_wastes", "Mat: Ash Wastes"],
		["desert_outpost", "Mat: Desert Outpost"],
		["tomb_world", "Mat: Tomb World"],
	]:
		board_theme_picker.add_item(str(entry[1]))
		board_theme_picker.set_item_metadata(board_theme_picker.item_count - 1, str(entry[0]))
	board_theme_picker.item_selected.connect(func(idx: int) -> void:
		if _suppress_top_signals: return
		editor.call("set_board_theme", str(board_theme_picker.get_item_metadata(idx)))
	)
	row1.add_child(board_theme_picker)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row1.add_child(spacer)

	save_button = _compact_button(row1, UiText.t("UI_EDITOR_SAVE", "Save"), true)
	save_button.name = "SaveMapButton"
	save_button.pressed.connect(func(): editor.save_current_map())

	export_button = _compact_button(row1, UiText.t("UI_EDITOR_EXPORT", "Export .otmap"))
	export_button.name = "ExportMapButton"
	export_button.pressed.connect(func(): editor.prompt_export_otmap())

	import_button = _compact_button(row1, UiText.t("UI_EDITOR_IMPORT", "Import .otmap"))
	import_button.name = "ImportMapButton"
	import_button.pressed.connect(func(): editor.prompt_import_otmap())

	close_button = _compact_button(row1, UiText.t("UI_COMMON_CLOSE", "Close"))
	close_button.name = "CloseEditorButton"
	close_button.pressed.connect(func(): editor.request_close())

	var row2 := HFlowContainer.new()
	row2.add_theme_constant_override("h_separation", 8)
	row2.add_theme_constant_override("v_separation", 4)
	vbox.add_child(row2)

	var sym_lbl := Label.new()
	sym_lbl.text = UiText.t("UI_EDITOR_SYMMETRY", "Symmetry:")
	sym_lbl.add_theme_font_size_override("font_size", 13)
	sym_lbl.add_theme_color_override("font_color", WorkspaceTheme.MUTED)
	row2.add_child(sym_lbl)

	symmetry_picker = OptionButton.new()
	symmetry_picker.name = "SymmetryPicker"
	symmetry_picker.custom_minimum_size = Vector2(130, 28)
	for entry: Array in [["rotational_180", "180° Rotational"], ["mirror_x", "Mirror X"], ["mirror_z", "Mirror Z"], ["none", "Off"]]:
		symmetry_picker.add_item(str(entry[1]))
		symmetry_picker.set_item_metadata(symmetry_picker.item_count - 1, str(entry[0]))
	symmetry_picker.item_selected.connect(func(idx: int):
		if _suppress_top_signals: return
		editor.set_symmetry_mode(str(symmetry_picker.get_item_metadata(idx)))
	)
	row2.add_child(symmetry_picker)

	var snap_lbl := Label.new()
	snap_lbl.text = UiText.t("UI_EDITOR_SNAP", "Snap:")
	snap_lbl.add_theme_font_size_override("font_size", 13)
	snap_lbl.add_theme_color_override("font_color", WorkspaceTheme.MUTED)
	row2.add_child(snap_lbl)

	snap_picker = OptionButton.new()
	snap_picker.name = "SnapPicker"
	snap_picker.custom_minimum_size = Vector2(74, 28)
	for snap_val: float in [0.5, 1.0]:
		snap_picker.add_item("%.1f\"" % snap_val)
		snap_picker.set_item_metadata(snap_picker.item_count - 1, snap_val)
	snap_picker.item_selected.connect(func(idx: int):
		editor.set_snap_step(float(snap_picker.get_item_metadata(idx)))
	)
	row2.add_child(snap_picker)

	undo_button = _compact_button(row2, UiText.t("UI_EDITOR_UNDO", "Undo"))
	undo_button.name = "UndoButton"
	undo_button.pressed.connect(func(): editor.undo())

	redo_button = _compact_button(row2, UiText.t("UI_EDITOR_REDO", "Redo"))
	redo_button.name = "RedoButton"
	redo_button.pressed.connect(func(): editor.redo())

	geometry_overlay_toggle = _compact_button(row2, UiText.t("UI_EDITOR_RULES_OVERLAY", "Rules Overlay"))
	geometry_overlay_toggle.name = "RulesOverlayButton"
	geometry_overlay_toggle.toggle_mode = true
	geometry_overlay_toggle.toggled.connect(func(pressed: bool): editor.set_geometry_overlay(pressed))

	decorations_toggle = _compact_button(row2, UiText.t("UI_EDITOR_DECORATIONS", "Decorations"))
	decorations_toggle.name = "DecorationsToggleButton"
	decorations_toggle.toggle_mode = true
	decorations_toggle.button_pressed = true
	decorations_toggle.toggled.connect(func(pressed: bool): editor.set_show_decorations(pressed))

	grid_button = _compact_button(row2, UiText.t("UI_EDITOR_GRID", "Grid"))
	grid_button.name = "GridOpacityButton"
	grid_button.tooltip_text = UiText.t("UI_EDITOR_GRID_TIP", "Cycle battle mat grid visibility (Standard / Subtle / Off).")
	grid_button.pressed.connect(func() -> void: editor.call("cycle_grid_opacity"))

	status_label = Label.new()
	status_label.name = "EditorStatusLabel"
	status_label.add_theme_font_size_override("font_size", 13)
	status_label.add_theme_color_override("font_color", WorkspaceTheme.GOLD_HIGHLIGHT)
	status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.clip_text = false
	row2.add_child(status_label)

func _build_left_dock(parent: Control) -> void:
	left_dock = PanelContainer.new()
	left_dock.name = "EditorLeftDock"
	left_dock.custom_minimum_size = Vector2(290, 0)
	left_dock.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_dock.add_theme_stylebox_override("panel", UiTheme.make_box(UiTokens.SURFACE_BASE, UiTokens.border_default(), UiTokens.RADIUS_MD, 1, 12, 10, 6))
	parent.add_child(left_dock)

	left_tabs = TabContainer.new()
	left_tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_dock.add_child(left_tabs)

	var objects_tab := VBoxContainer.new()
	objects_tab.name = UiText.t("UI_EDITOR_TAB_OBJECTS", "Objects")
	objects_tab.add_theme_constant_override("separation", 6)
	left_tabs.add_child(objects_tab)

	group_picker = OptionButton.new()
	group_picker.name = "CatalogGroupPicker"
	for entry: Array in [["", "All Terrain"], ["armageddon", "Armageddon (11e Official)"], ["ruins", "Ruins (Dense)"], ["barricades", "Barricades (Light)"], ["wreckage", "Wreckage & Rubble"], ["objectives", "Objectives"]]:
		group_picker.add_item(str(entry[1]))
		group_picker.set_item_metadata(group_picker.item_count - 1, str(entry[0]))
	group_picker.item_selected.connect(func(_idx: int): _refresh_catalog_list())
	objects_tab.add_child(group_picker)

	catalog_list = ItemList.new()
	catalog_list.name = "CatalogObjectList"
	catalog_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	catalog_list.allow_reselect = true
	catalog_list.add_theme_font_size_override("font_size", 13)
	catalog_list.item_selected.connect(func(idx: int):
		if idx >= 0 and idx < _catalog_entries.size():
			editor.begin_place_object(str(_catalog_entries[idx].id))
	)
	objects_tab.add_child(catalog_list)

	placement_status_label = Label.new()
	placement_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	placement_status_label.add_theme_font_size_override("font_size", 12)
	placement_status_label.add_theme_color_override("font_color", WorkspaceTheme.MUTED)
	placement_status_label.text = UiText.t("UI_EDITOR_PLACE_HINT", "Select an object above, then click the board to place. Q/E rotates 15° (Shift+Q/E rotates 90°).")
	objects_tab.add_child(placement_status_label)

	cancel_place_button = _compact_button(objects_tab, UiText.t("UI_EDITOR_CANCEL_PLACE", "Cancel Placement"))
	cancel_place_button.visible = false
	cancel_place_button.pressed.connect(func(): editor.cancel_placement())

	var maps_tab := VBoxContainer.new()
	maps_tab.name = UiText.t("UI_EDITOR_TAB_MAPS", "My Maps")
	maps_tab.add_theme_constant_override("separation", 6)
	left_tabs.add_child(maps_tab)

	new_blank_button = _compact_button(maps_tab, UiText.t("UI_EDITOR_NEW_BLANK", "New Blank Battlefield"))
	new_blank_button.name = "NewBlankMapButton"
	new_blank_button.pressed.connect(func(): editor.create_blank_map())

	var preset_lbl := Label.new()
	preset_lbl.text = UiText.t("UI_EDITOR_CLONE_PRESET_LABEL", "Clone built-in preset:")
	preset_lbl.add_theme_font_size_override("font_size", 12)
	preset_lbl.add_theme_color_override("font_color", WorkspaceTheme.MUTED)
	maps_tab.add_child(preset_lbl)

	preset_picker = OptionButton.new()
	preset_picker.name = "PresetClonePicker"
	var editor_mirror: Array[Array] = []
	var editor_cross: Array[Array] = []
	var editor_single: Array[Array] = []
	for board_id: String in BattlefieldMap.official_board_ids():
		var board: Dictionary = BattlefieldMap.official_board(board_id)
		var label := "Official: %s" % str(board.get("name", board_id))
		if "-mirror-" in board_id:
			editor_mirror.append([board_id, label])
		elif "-vs-" in board_id:
			editor_cross.append([board_id, label])
		else:
			editor_single.append([board_id, label])
	var editor_legacy: Array[Array] = [
		["ca-2026-27-take-and-hold-mirror-a-v1", "Legacy Proxy: CA Take & Hold A"],
		["ca-2026-27-take-and-hold-mirror-b-v1", "Legacy Proxy: CA Take & Hold B"],
		["ca-2026-27-take-and-hold-mirror-c-v1", "Legacy Proxy: CA Take & Hold C"],
		["ca-2026-27-dawn-of-war-a-v1", "Legacy Proxy: CA Dawn of War A"],
		["ca-2026-27-search-and-destroy-a-v1", "Legacy Proxy: CA Search & Destroy A"],
		["ca-2026-27-crucible-of-battle-a-v1", "Legacy Proxy: CA Crucible of Battle A"],
		["ca-2026-27-sweeping-engagement-a-v1", "Legacy Proxy: CA Sweeping Engagement A"],
		["ca-2026-27-tipping-point-a-v1", "Legacy Proxy: CA Tipping Point A"],
		["terrain-11e-v1", "Standard Practice"],
		["terrain-11e-multi-storey-practice-v1", "Multi-Storey Practice"],
	]
	for group_pair: Array in [
		["Mirror Layouts (15)", editor_mirror],
		["Cross-Disposition Layouts (30)", editor_cross],
		["Single-Map & Skirmish (7)", editor_single],
		["Legacy Proxies & Practice", editor_legacy],
	]:
		var group_title := str(group_pair[0])
		var group_items: Array[Array] = group_pair[1]
		if group_items.is_empty():
			continue
		if preset_picker.item_count > 0:
			preset_picker.add_separator(group_title)
		for entry: Array in group_items:
			preset_picker.add_item(str(entry[1]))
			preset_picker.set_item_metadata(preset_picker.item_count - 1, str(entry[0]))
	maps_tab.add_child(preset_picker)

	clone_preset_button = _compact_button(maps_tab, UiText.t("UI_EDITOR_CLONE_PRESET", "Clone Selected Preset"))
	clone_preset_button.name = "ClonePresetButton"
	clone_preset_button.pressed.connect(func():
		var idx := preset_picker.selected
		if idx >= 0:
			editor.clone_builtin_preset(str(preset_picker.get_item_metadata(idx)))
	)

	var saved_lbl := Label.new()
	saved_lbl.text = UiText.t("UI_EDITOR_SAVED_MAPS", "Saved .otmap Library:")
	saved_lbl.add_theme_font_size_override("font_size", 12)
	saved_lbl.add_theme_color_override("font_color", WorkspaceTheme.MUTED)
	maps_tab.add_child(saved_lbl)

	saved_maps_list = ItemList.new()
	saved_maps_list.name = "SavedMapsList"
	saved_maps_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	maps_tab.add_child(saved_maps_list)

	var map_actions := HBoxContainer.new()
	map_actions.add_theme_constant_override("separation", 6)
	maps_tab.add_child(map_actions)
	load_map_button = _compact_button(map_actions, UiText.t("UI_EDITOR_LOAD", "Load"))
	load_map_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	load_map_button.pressed.connect(func():
		var sel := saved_maps_list.get_selected_items()
		if not sel.is_empty():
			editor.load_saved_map(str(_saved_maps[sel[0]].path))
	)
	delete_map_button = _compact_button(map_actions, UiText.t("UI_EDITOR_DELETE", "Delete"))
	delete_map_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	delete_map_button.pressed.connect(func():
		var sel := saved_maps_list.get_selected_items()
		if not sel.is_empty():
			editor.delete_saved_map(str(_saved_maps[sel[0]].id))
	)

func _build_right_dock(parent: Control) -> void:
	right_dock = PanelContainer.new()
	right_dock.name = "EditorRightDock"
	right_dock.custom_minimum_size = Vector2(290, 0)
	right_dock.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_dock.add_theme_stylebox_override("panel", UiTheme.make_box(UiTokens.SURFACE_BASE, UiTokens.border_default(), UiTokens.RADIUS_MD, 1, 12, 10, 6))
	parent.add_child(right_dock)

	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_dock.add_child(scroll)

	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 8)
	scroll.add_child(col)

	var insp_heading := Label.new()
	insp_heading.text = UiText.t("UI_EDITOR_INSPECTOR", "OBJECT INSPECTOR")
	insp_heading.add_theme_font_size_override("font_size", 14)
	insp_heading.add_theme_color_override("font_color", WorkspaceTheme.GOLD)
	col.add_child(insp_heading)

	inspector_empty_label = Label.new()
	inspector_empty_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inspector_empty_label.add_theme_font_size_override("font_size", 12)
	inspector_empty_label.add_theme_color_override("font_color", WorkspaceTheme.MUTED)
	inspector_empty_label.text = UiText.t("UI_EDITOR_NO_SELECTION", "Click an object on the 3D board to edit its position, rotation, or cosmetic style. Drag to reposition; Q/E rotates 15° (Shift+Q/E 90°); Delete removes.")
	col.add_child(inspector_empty_label)

	inspector_box = VBoxContainer.new()
	inspector_box.visible = false
	inspector_box.add_theme_constant_override("separation", 6)
	col.add_child(inspector_box)

	obj_label_edit = LineEdit.new()
	obj_label_edit.name = "SelectedObjectLabelEdit"
	obj_label_edit.placeholder_text = "Object label"
	obj_label_edit.text_submitted.connect(func(txt: String):
		if not _suppress_inspector_signals: editor.update_selected_label(txt)
	)
	obj_label_edit.focus_exited.connect(func():
		if not _suppress_inspector_signals: editor.update_selected_label(obj_label_edit.text)
	)
	inspector_box.add_child(obj_label_edit)

	var pos_row := HBoxContainer.new()
	pos_row.add_theme_constant_override("separation", 6)
	inspector_box.add_child(pos_row)
	obj_x_spin = SpinBox.new()
	obj_x_spin.focus_mode = Control.FOCUS_ALL
	obj_x_spin.prefix = "X "
	obj_x_spin.suffix = "\""
	obj_x_spin.min_value = -60.0
	obj_x_spin.max_value = 60.0
	obj_x_spin.step = 0.5
	obj_x_spin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	obj_x_spin.value_changed.connect(func(_val: float):
		if not _suppress_inspector_signals:
			editor.update_selected_position(Vector2(obj_x_spin.value, obj_z_spin.value))
	)
	pos_row.add_child(obj_x_spin)

	obj_z_spin = SpinBox.new()
	obj_z_spin.focus_mode = Control.FOCUS_ALL
	obj_z_spin.prefix = "Z "
	obj_z_spin.suffix = "\""
	obj_z_spin.min_value = -60.0
	obj_z_spin.max_value = 60.0
	obj_z_spin.step = 0.5
	obj_z_spin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	obj_z_spin.value_changed.connect(func(_val: float):
		if not _suppress_inspector_signals:
			editor.update_selected_position(Vector2(obj_x_spin.value, obj_z_spin.value))
	)
	pos_row.add_child(obj_z_spin)

	var rot_row := HBoxContainer.new()
	rot_row.add_theme_constant_override("separation", 4)
	inspector_box.add_child(rot_row)
	for deg: int in [0, 90, 180, 270]:
		var btn := _compact_button(rot_row, "%d°" % deg)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.pressed.connect(func(): editor.set_selected_rotation(float(deg)))
		rot_buttons[deg] = btn
	var rot_spin_row := HBoxContainer.new()
	rot_spin_row.add_theme_constant_override("separation", 6)
	inspector_box.add_child(rot_spin_row)
	var rot_label := Label.new()
	rot_label.text = "Rotation"
	rot_label.add_theme_font_size_override("font_size", 12)
	rot_label.add_theme_color_override("font_color", WorkspaceTheme.MUTED)
	rot_spin_row.add_child(rot_label)
	obj_rot_spin = SpinBox.new()
	obj_rot_spin.name = "SelectedObjectRotationSpin"
	obj_rot_spin.focus_mode = Control.FOCUS_ALL
	obj_rot_spin.min_value = 0.0
	obj_rot_spin.max_value = 359.0
	obj_rot_spin.step = 1.0
	obj_rot_spin.suffix = "°"
	obj_rot_spin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	obj_rot_spin.value_changed.connect(func(val: float):
		if not _suppress_inspector_signals: editor.set_selected_rotation(val)
	)
	rot_spin_row.add_child(obj_rot_spin)

	rules_summary_label = Label.new()
	rules_summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rules_summary_label.add_theme_font_size_override("font_size", 12)
	rules_summary_label.add_theme_color_override("font_color", Color("89d5b2"))
	inspector_box.add_child(rules_summary_label)

	surface_height_rows = VBoxContainer.new()
	surface_height_rows.name = "SurfaceHeightRows"
	surface_height_rows.add_theme_constant_override("separation", 3)
	inspector_box.add_child(surface_height_rows)

	var style_lbl := Label.new()
	style_lbl.text = UiText.t("UI_EDITOR_VISUAL_STYLE", "Visual style (cosmetic only — no rules effect):")
	style_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	style_lbl.add_theme_font_size_override("font_size", 12)
	style_lbl.add_theme_color_override("font_color", WorkspaceTheme.MUTED)
	inspector_box.add_child(style_lbl)

	var style_row := HBoxContainer.new()
	style_row.add_theme_constant_override("separation", 6)
	inspector_box.add_child(style_row)

	visual_style_picker = OptionButton.new()
	visual_style_picker.name = "VisualStylePicker"
	visual_style_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for entry: Array in [
		["imperial_stone", "Imperial Stone"],
		["forged_iron", "Forged Iron"],
		["ashen_ruin", "Ashen Ruin"],
		["desert_sandstone", "Desert Sandstone"],
		["tomb_world", "Tomb World"],
		["sector_mechanicus", "Sector Mechanicus"],
	]:
		visual_style_picker.add_item(str(entry[1]))
		visual_style_picker.set_item_metadata(visual_style_picker.item_count - 1, str(entry[0]))
	visual_style_picker.item_selected.connect(func(idx: int) -> void:
		if not _suppress_inspector_signals:
			editor.call("update_selected_visual_style", str(visual_style_picker.get_item_metadata(idx)))
	)
	style_row.add_child(visual_style_picker)

	apply_style_all_button = _compact_button(style_row, UiText.t("UI_EDITOR_APPLY_STYLE_ALL", "Apply All"))
	apply_style_all_button.name = "ApplyStyleAllButton"
	apply_style_all_button.tooltip_text = UiText.t("UI_EDITOR_APPLY_STYLE_ALL_TIP", "Apply this cosmetic visual style to every object on the board (rules hash unchanged).")
	apply_style_all_button.pressed.connect(func() -> void:
		if visual_style_picker.selected >= 0:
			editor.call("apply_visual_style_to_all", str(visual_style_picker.get_item_metadata(visual_style_picker.selected)))
	)

	var obj_actions := HBoxContainer.new()
	obj_actions.add_theme_constant_override("separation", 6)
	inspector_box.add_child(obj_actions)
	duplicate_obj_button = _compact_button(obj_actions, UiText.t("UI_EDITOR_DUPLICATE", "Duplicate"))
	duplicate_obj_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	duplicate_obj_button.pressed.connect(func(): editor.duplicate_selected())
	delete_obj_button = _compact_button(obj_actions, UiText.t("UI_EDITOR_REMOVE", "Remove"))
	delete_obj_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	delete_obj_button.pressed.connect(func(): editor.delete_selected())

	col.add_child(HSeparator.new())

	var val_heading := Label.new()
	val_heading.text = UiText.t("UI_EDITOR_VALIDATION", "RULES VALIDATION")
	val_heading.add_theme_font_size_override("font_size", 14)
	val_heading.add_theme_color_override("font_color", WorkspaceTheme.GOLD)
	col.add_child(val_heading)

	validation_badge = Label.new()
	validation_badge.name = "ValidationBadge"
	validation_badge.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	validation_badge.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	validation_badge.clip_text = false
	validation_badge.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	validation_badge.add_theme_font_size_override("font_size", 13)
	col.add_child(validation_badge)

	hash_label = Label.new()
	hash_label.add_theme_font_size_override("font_size", 11)
	hash_label.add_theme_color_override("font_color", WorkspaceTheme.MUTED)
	hash_label.clip_text = true
	col.add_child(hash_label)

	metrics_label = Label.new()
	metrics_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	metrics_label.add_theme_font_size_override("font_size", 12)
	metrics_label.add_theme_color_override("font_color", WorkspaceTheme.TEXT)
	col.add_child(metrics_label)

	issues_list = ItemList.new()
	issues_list.name = "ValidationIssuesList"
	issues_list.custom_minimum_size = Vector2(0, 140)
	issues_list.add_theme_font_size_override("font_size", 12)
	issues_list.item_selected.connect(func(idx: int):
		if idx >= 0 and idx < _current_issues.size():
			editor.focus_issue(_current_issues[idx])
	)
	col.add_child(issues_list)

func _compact_button(parent: Control, text: String, primary: bool = false) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(0, 30)
	if primary:
		WorkspaceTheme.apply_primary(btn)
	else:
		WorkspaceTheme.apply_action(btn)
	btn.add_theme_font_size_override("font_size", 13)
	parent.add_child(btn)
	return btn

func _refresh_catalog_list() -> void:
	if catalog_list == null: return
	catalog_list.clear()
	var group := ""
	if group_picker != null and group_picker.selected >= 0:
		group = str(group_picker.get_item_metadata(group_picker.selected))
	_catalog_entries = Catalog.entries_by_group(group)
	for item: Variant in _catalog_entries:
		if not item is Dictionary: continue
		var item_dict: Dictionary = item
		var fp_val: Variant = item_dict.get("footprint", [4, 2])
		var fp: Array = fp_val if fp_val is Array else [4, 2]
		var gp_val: Variant = item_dict.get("gameplay", {})
		var gp: Dictionary = gp_val if gp_val is Dictionary else {}
		var surf_val: Variant = gp.get("surfaces", [])
		var surf_arr: Array = surf_val if surf_val is Array else []
		var floors: int = surf_arr.size()
		var cat := "D" if str(item_dict.get("category", "")) == "dense" else ("L" if str(item_dict.get("category", "")) == "light" else "E")
		var floor_txt := " %dF" % floors if floors > 0 else ""
		catalog_list.add_item("%s · %dx%d\" %s%s" % [str(item_dict.name), int(fp[0]), int(fp[1]), cat, floor_txt])
		catalog_list.set_item_tooltip(catalog_list.item_count - 1, str(item_dict.get("description", "")))

func sync_saved_maps(maps: Array[Dictionary]) -> void:
	_saved_maps = maps
	if saved_maps_list == null: return
	saved_maps_list.clear()
	for entry: Dictionary in maps:
		var badge := "[OK]" if bool(entry.valid) else "[Blocked]"
		saved_maps_list.add_item("%s %s (%d)" % [badge, str(entry.name), int(entry.object_count)])

func sync_state(map_data: Dictionary, validation: Dictionary, selected_obj: Dictionary, placing_catalog_id: String, can_undo: bool, can_redo: bool, status_text: String = "") -> void:
	_suppress_top_signals = true
	if name_edit != null and not name_edit.has_focus():
		name_edit.text = str(map_data.get("name", "Custom Battlefield"))
	if deployment_picker != null:
		var dep := str(map_data.get("deployment_map_id", "hammer-and-anvil"))
		for i in range(deployment_picker.item_count):
			if str(deployment_picker.get_item_metadata(i)) == dep:
				deployment_picker.select(i)
				break
	if board_theme_picker != null:
		var theme_id := str(map_data.get("board_theme", "ferrocrete_ruins"))
		for i in range(board_theme_picker.item_count):
			if str(board_theme_picker.get_item_metadata(i)) == theme_id:
				board_theme_picker.select(i)
				break
	if symmetry_picker != null:
		var sym := str(map_data.get("symmetry_mode", "rotational_180"))
		for i in range(symmetry_picker.item_count):
			if str(symmetry_picker.get_item_metadata(i)) == sym:
				symmetry_picker.select(i)
				break
	_suppress_top_signals = false

	if undo_button != null: undo_button.disabled = not can_undo
	if redo_button != null: redo_button.disabled = not can_redo
	if grid_button != null and editor != null and editor.has_method("grid_opacity_mode_label"):
		grid_button.text = "%s: %s" % [UiText.t("UI_EDITOR_GRID", "Grid"), str(editor.call("grid_opacity_mode_label"))]
	if status_label != null and not status_text.is_empty():
		status_label.text = status_text

	if placement_status_label != null:
		if placing_catalog_id.is_empty():
			placement_status_label.text = UiText.t("UI_EDITOR_PLACE_HINT", "Select an object above, then click the board to place. Q/E rotates 15° (Shift+Q/E rotates 90°).")
			cancel_place_button.visible = false
		else:
			var spec := Catalog.entry(placing_catalog_id)
			placement_status_label.text = "Placing: %s (click board to place, Q/E rotates 15°, Shift+Q/E rotates 90°, Esc cancels)" % str(spec.get("name", placing_catalog_id))
			cancel_place_button.visible = true

	_sync_inspector(selected_obj)
	_sync_validation(validation)

func _sync_inspector(selected_obj: Dictionary) -> void:
	if inspector_box == null: return
	if selected_obj.is_empty():
		inspector_empty_label.visible = true
		inspector_box.visible = false
		return
	inspector_empty_label.visible = false
	inspector_box.visible = true
	_suppress_inspector_signals = true
	if not obj_label_edit.has_focus():
		obj_label_edit.text = str(selected_obj.get("label", ""))
	var pos: Array = selected_obj.get("position", [0.0, 0.0])
	obj_x_spin.value = float(pos[0])
	obj_z_spin.value = float(pos[1])
	var rot_float := Catalog.normalize_rotation(float(selected_obj.get("rotation_deg", 0.0)))
	var rot_deg := int(roundf(rot_float))
	for button_deg: int in rot_buttons:
		var button: Button = rot_buttons[button_deg]
		if button_deg == rot_deg:
			WorkspaceTheme.apply_primary(button)
		else:
			WorkspaceTheme.apply_action(button)
	if obj_rot_spin != null:
		obj_rot_spin.value = clampf(rot_float, 0.0, 359.0)
	var style := str(selected_obj.get("visual_style", "imperial_stone"))
	for i in range(visual_style_picker.item_count):
		if str(visual_style_picker.get_item_metadata(i)) == style:
			visual_style_picker.select(i)
			break
	var spec := Catalog.entry(str(selected_obj.get("catalog_id", "")))
	var gp: Dictionary = spec.get("gameplay", {})
	var fp: Array = spec.get("footprint", [0, 0])
	var feat_count: int = gp.get("features", []).size()
	var surf_defs: Array = gp.get("surfaces", [])
	var surf_count: int = surf_defs.size()
	rules_summary_label.text = "RULES GEOMETRY (LOCKED): %s · %dx%d\" · %d wall(s) · %d upper floor(s)" % [
		str(gp.get("category", "light")).capitalize(), int(fp[0]), int(fp[1]), feat_count, surf_count
	]
	_sync_surface_height_rows(selected_obj, surf_defs)
	_suppress_inspector_signals = false

func _sync_surface_height_rows(selected_obj: Dictionary, surf_defs: Array) -> void:
	if surface_height_rows == null: return
	for child: Node in surface_height_rows.get_children():
		surface_height_rows.remove_child(child)
		child.queue_free()
	if surf_defs.is_empty():
		surface_height_rows.visible = false
		return
	surface_height_rows.visible = true
	var heading := Label.new()
	heading.text = UiText.t("UI_EDITOR_FLOOR_HEIGHTS", "Platform heights (rules geometry):")
	heading.add_theme_font_size_override("font_size", 12)
	heading.add_theme_color_override("font_color", WorkspaceTheme.MUTED)
	surface_height_rows.add_child(heading)
	var overrides: Array = selected_obj.get("surface_elevations", []) if selected_obj.get("surface_elevations", []) is Array else []
	for index in range(surf_defs.size()):
		var surf: Dictionary = surf_defs[index]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 4)
		var label := Label.new()
		label.text = str(surf.get("name_suffix", "floor %d" % (index + 1))).capitalize()
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.add_theme_font_size_override("font_size", 12)
		row.add_child(label)
		var picker := OptionButton.new()
		picker.focus_mode = Control.FOCUS_ALL
		picker.name = "SurfaceHeightPicker%d" % index
		var current := float(surf.get("elevation", 3.0))
		if index < overrides.size() and (overrides[index] is int or overrides[index] is float):
			current = float(overrides[index])
		var options: Array = surf.get("elevation_options", [3.0, 6.0, 9.0])
		if options.is_empty(): options = [3.0, 6.0, 9.0]
		for option: Variant in options:
			var height := float(option)
			picker.add_item("%s in" % str(int(height) if absf(height - roundf(height)) <= 0.01 else "%.1f" % height))
			picker.set_item_metadata(picker.item_count - 1, height)
			if absf(height - current) <= 0.001: picker.select(picker.item_count - 1)
		var captured_index := index
		picker.item_selected.connect(func(selected_index: int):
			if not _suppress_inspector_signals:
				editor.update_selected_surface_elevation(captured_index, float(picker.get_item_metadata(selected_index)))
		)
		row.add_child(picker)
		surface_height_rows.add_child(row)

func _sync_validation(validation: Dictionary) -> void:
	if validation_badge == null: return
	var errs: Array = validation.get("errors", [])
	var warns: Array = validation.get("warnings", [])
	var valid := bool(validation.get("valid", false))
	if not valid:
		validation_badge.text = "BLOCKED (%d error(s), %d warning(s))" % [errs.size(), warns.size()]
		validation_badge.add_theme_color_override("font_color", UiTokens.DANGER)
	elif not warns.is_empty():
		validation_badge.text = "PLAYABLE WITH %d WARNING(S)" % warns.size()
		validation_badge.add_theme_color_override("font_color", UiTokens.WARN)
	else:
		validation_badge.text = "VALID FOR PLAY"
		validation_badge.add_theme_color_override("font_color", UiTokens.OK)

	var h := str(validation.get("rules_hash", ""))
	hash_label.text = "Rules hash: %s" % (h.substr(0, 12) if h.length() >= 12 else h)
	var m: Dictionary = validation.get("metrics", {})
	var corridor := float(m.get("min_corridor_inches", -1.0))
	var corridor_txt := "%.1f\"" % corridor if corridor >= 0.0 else "n/a"
	metrics_label.text = "Objects: %d  ·  Dense: %.1f%%  ·  Light: %.1f%%\nElevated floors: %d  ·  Min corridor: %s" % [
		int(m.get("object_count", 0)), float(m.get("dense_coverage_pct", 0.0)),
		float(m.get("light_coverage_pct", 0.0)), int(m.get("elevated_surface_count", 0)), corridor_txt
	]

	_current_issues.clear()
	issues_list.clear()
	for e: Dictionary in errs:
		_current_issues.append(e)
		issues_list.add_item("[ERR] " + str(e.get("message", "")))
	for w: Dictionary in warns:
		_current_issues.append(w)
		issues_list.add_item("[WARN] " + str(w.get("message", "")))
	if _current_issues.is_empty():
		issues_list.add_item("No errors or warnings.")
